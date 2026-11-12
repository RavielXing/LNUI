-- ==========================================================================
-- LNuiCompat.lua —— 客户端检测与功能门控（集中管理，唯一入口）
--
-- 背景：
--   LNuiChat 面向正式服 12.1.5 开发。无限服（WoW Forever）共享正式服主分支
--   UI 架构与 12.1.5 的绝大部分 API，但继承了“至暗之夜”引入的插件限制
--   （secret values、光环容器变更等），且其 WOW_PROJECT_ID 仍返回
--   WOW_PROJECT_MAINLINE，无法用项目 ID 区分二者的运行环境。
--
-- 设计原则：
--   1. 客户端检测集中在本文件，各功能文件不得自行判断客户端类型；
--   2. 功能开关集中在本文件 FEATURES 注册表，各功能文件只在“入口处”
--      调用一次 IsFeatureAvailable() 查询，不散落 if IsForever() 判断；
--   3. 正式服上所有查询恒返回“可用”，保证正式服行为与改造前完全一致；
--   4. 检测信号未命中时一律按正式服处理（宁可漏判，不误伤正式服）。
--
-- 手动覆盖（自动检测失灵时的保底手段，写入 SavedVariables 持久化）：
--     /lncompat forever  —— 强制按无限服处理
--     /lncompat retail   —— 强制按正式服处理
--     /lncompat auto     —— 恢复自动检测
--     /lncompat          —— 查看当前检测结果与各功能开关状态
-- ==========================================================================

local print = print
local type, ipairs, pairs, tostring = type, ipairs, pairs, tostring
local pcall = pcall
local string_lower = string.lower
local string_find = string.find
local string_sub = string.sub
local table_sort = table.sort
local GetRealmName = GetRealmName
local GetBuildInfo = GetBuildInfo

local ICON = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r "

local Compat = _G.LNuiChatCompat or {}
_G.LNuiChatCompat = Compat

-- ==========================================================
-- 一、检测信号配置
-- 无限服客户端更新导致检测失灵时，只需维护下面三张表，
-- 或让玩家用 /lncompat forever 手动指定，无需改动其它文件。
-- ==========================================================

-- 信号 1：无限服客户端注入到全局表的专有标识（最可靠、优先级最高）。
-- 请按无限服客户端实际注入的全局名增删；列了不存在的名字不会有任何副作用。
local FOREVER_GLOBAL_FINGERPRINTS = {
    "WoWForever",
    "WoWForeverVersion",
    "FOREVER_CLIENT",
    "C_Forever",
}

-- 信号 2：无限服服务器名关键词（与服务器名的小写形式做纯文本匹配）。
local FOREVER_REALM_KEYWORDS = {
    "无限",
    "forever",
}

-- 信号 3：无限服专属版本号（GetBuildInfo 第 1 返回值，如 "1.60.1.61234"）。
-- 无限服（WoW Forever）基于 1.60.x（Interface 16001），正式服为 12.x，前缀互不重叠。
local FOREVER_BUILD_PREFIXES = {
    "1.60",
}

-- ==========================================================
-- 二、客户端检测
-- ==========================================================
local detectValue = false   -- 当前判定：true=无限服
local detectFinal = false   -- 是否已得出最终结论（得出后不再复检）

-- 读取手动覆盖：true=强制按无限服  false=强制按正式服  nil=自动检测
local function GetManualOverride()
    local db = _G.LNuiChatDB
    local compatDB = db and db.compat
    if not compatDB then return nil end
    local override = compatDB.forceForeverClient
    if override == true or override == false then return override end
    return nil
end

local function SafeLower(v)
    if type(v) ~= "string" then return nil end
    local ok, s = pcall(string_lower, v)
    return ok and s or nil
end

-- 返回：判定值, 是否最终结论
local function DetectForever()
    -- 0) 手动覆盖最高优先
    local override = GetManualOverride()
    if override ~= nil then return override, true end

    -- 1) 专有全局指纹（文件加载期即可用，最可靠）
    for _, name in ipairs(FOREVER_GLOBAL_FINGERPRINTS) do
        if _G[name] ~= nil then return true, true end
    end

    -- 2) 服务器名关键词
    local okRealm, realm = pcall(GetRealmName)
    local realmReady = okRealm and type(realm) == "string" and realm ~= ""
    if realmReady then
        local lower = SafeLower(realm)
        if lower then
            for _, kw in ipairs(FOREVER_REALM_KEYWORDS) do
                local okFind, found = pcall(string_find, lower, SafeLower(kw) or string_lower(kw), 1, true)
                if okFind and found then return true, true end
            end
        end
    end

    -- 3) build 指纹（按版本前缀匹配，如 "1.60.1.xxxxx"）
    local okBuild, buildText = pcall(GetBuildInfo)
    if okBuild and type(buildText) == "string" and buildText ~= "" then
        for _, prefix in ipairs(FOREVER_BUILD_PREFIXES) do
            if string_sub(buildText, 1, #prefix) == prefix then return true, true end
        end
    end

    -- 信号 2/3 依赖登录进度：还没读到服务器名时不做最终结论，
    -- 先按正式服处理，待事件阶段复检定案。
    if not realmReady then return false, false end

    -- 未命中任何信号：按正式服处理（宁可漏判，不误伤正式服）
    return false, true
end

--- 判断当前是否运行在无限服上
function Compat:IsForeverClient()
    if detectFinal then return detectValue end
    local value, final = DetectForever()
    if final then
        detectValue, detectFinal = value, true
    end
    return value
end

--- 当前客户端显示名（用于提示与诊断输出）
function Compat:GetClientName()
    return self:IsForeverClient() and "无限服" or "正式服"
end

-- ==========================================================
-- 三、功能门控注册表（集中一处）
-- available：该功能在无限服上是否可用；正式服恒可用，不受此表影响。
-- reason：  不可用原因，用于设置界面与 /lncompat 状态查询。
-- 如实测某功能在无限服上其实可用，把 available 改回 true 即可。
-- ==========================================================
local FEATURES = {
    TimestampCopy = {
        available = false,
        desc = "时间戳点击复制",
        reason = "无限服继承至暗之夜限制，showTimestamps 为受保护 CVar，无法注入自定义复制链接",
    },
    StatsReport = {
        available = false,
        desc = "属性通报",
        reason = "无限服下战斗数值接口受限（secret values），无法可靠读取属性数据",
    },
    CommunityButtons = {
        available = false,
        desc = "社区频道快捷按钮",
        reason = "无限服不存在社区（C_Club）体系",
    },
}

--- 查询某功能在当前客户端是否可用（未知 ID 一律视为可用）
function Compat:IsFeatureAvailable(featureId)
    if not featureId then return true end
    if not self:IsForeverClient() then return true end
    local f = FEATURES[featureId]
    if not f then return true end
    return f.available == true
end

--- 取功能不可用原因（可用时返回 nil）
function Compat:GetFeatureReason(featureId)
    local f = featureId and FEATURES[featureId]
    if f and not f.available then return f.reason end
    return nil
end

--- 取功能显示名
function Compat:GetFeatureDesc(featureId)
    local f = featureId and FEATURES[featureId]
    return f and f.desc or featureId
end

-- ==========================================================
-- 四、/lncompat 命令（登录时不做任何提示输出）
-- ==========================================================
local function PrintMsg(msg)
    print(ICON .. msg)
end

SLASH_LNUICHATCOMPAT1 = "/lncompat"
SlashCmdList.LNUICHATCOMPAT = function(msg)
    msg = string_lower(tostring(msg or ""))
    msg = msg:gsub("^%s+", ""):gsub("%s+$", "")

    if msg == "forever" or msg == "retail" or msg == "auto" then
        _G.LNuiChatDB = _G.LNuiChatDB or {}
        _G.LNuiChatDB.compat = _G.LNuiChatDB.compat or {}
        local value = nil
        if msg == "forever" then value = true
        elseif msg == "retail" then value = false end
        _G.LNuiChatDB.compat.forceForeverClient = value
        PrintMsg("客户端检测覆盖已设为 |cffffd700" .. msg .. "|r，输入 /reload 后生效。")
        return
    end

    local override = GetManualOverride()
    PrintMsg("当前客户端判定：|cffffd700" .. Compat:GetClientName() .. "|r"
        .. (override ~= nil and "（手动覆盖）" or "（自动检测）"))
    local ids = {}
    for id in pairs(FEATURES) do ids[#ids + 1] = id end
    table_sort(ids)
    for _, id in ipairs(ids) do
        local ok = Compat:IsFeatureAvailable(id)
        PrintMsg(string.format("%s %s：%s",
            ok and "|cff00ff00√|r" or "|cffff0000×|r",
            FEATURES[id].desc or id,
            ok and "可用" or "已关闭（" .. (FEATURES[id].reason or "") .. "）"))
    end
    PrintMsg("用法：/lncompat forever|retail|auto 设置强制覆盖，/lncompat 查看状态。")
end
