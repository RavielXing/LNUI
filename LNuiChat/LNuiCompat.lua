-- LNuiCompat.lua —— 客户端检测与功能门控（集中管理，唯一入口）
--   LNuiChat 面向正式服 12.1.5 开发。无限服（WoW Forever）共享正式服主分支
local L = _G.LNuiL or function(key) return key end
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
local FOREVER_GLOBAL_FINGERPRINTS = {
    "WoWForever",
    "WoWForeverVersion",
    "FOREVER_CLIENT",
    "C_Forever",
}
local FOREVER_REALM_KEYWORDS = {
    "无限",
    "forever",
}
local FOREVER_BUILD_PREFIXES = {
    "1.60",
}
local detectValue = false
local detectFinal = false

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

local function DetectForever()
    local override = GetManualOverride()
    if override ~= nil then return override, true end

    for _, name in ipairs(FOREVER_GLOBAL_FINGERPRINTS) do
        if _G[name] ~= nil then return true, true end
    end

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

    local okBuild, buildText = pcall(GetBuildInfo)

    if okBuild and type(buildText) == "string" and buildText ~= "" then
        for _, prefix in ipairs(FOREVER_BUILD_PREFIXES) do
            if string_sub(buildText, 1, #prefix) == prefix then return true, true end
        end
    end

    if not realmReady then return false, false end

    return false, true
end

function Compat:IsForeverClient()
    if detectFinal then return detectValue end
    local value, final = DetectForever()

    if final then
        detectValue, detectFinal = value, true
    end

    return value
end

function Compat:GetClientName()
    return L(self:IsForeverClient() and "无限服" or "正式服")
end

-- 外部接管检测：Chattynator 这类重写聊天框架的插件会接管 ChatFrame1EditBox 的锚点与尺寸，
-- 此时由它负责输入框定位，本插件不再改写锚点，避免双方 ClearAllPoints 抢锚点导致输入框偏移（--lnui）
local EXTERNAL_CHAT_FRAME_ADDONS = { "Chattynator" }
local externalOwner = false

function Compat:IsChatFrameOwnedExternally()
    if externalOwner then return true end
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded

    for _, name in ipairs(EXTERNAL_CHAT_FRAME_ADDONS) do
        if _G[name] ~= nil then
            externalOwner = true

            return true
        end

        if isLoaded then
            local ok, loaded = pcall(isLoaded, name)

            if ok and loaded then
                externalOwner = true

                return true
            end
        end
    end

    return false
end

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

function Compat:IsFeatureAvailable(featureId)
    if not featureId then return true end
    if not self:IsForeverClient() then return true end
    local f = FEATURES[featureId]
    if not f then return true end

    return f.available == true
end

function Compat:GetFeatureReason(featureId)
    local f = featureId and FEATURES[featureId]
    if f and not f.available then return f.reason end

    return nil
end

function Compat:GetFeatureDesc(featureId)
    local f = featureId and FEATURES[featureId]

    return f and L(f.desc) or featureId
end

function Compat:CanReadValue(v)
    if v == nil then return true end
    local canAccess = _G.canaccessvalue

    if type(canAccess) == "function" then
        local ok, res = pcall(canAccess, v)
        if ok then return res and true or false end
    end

    if type(v) == "string" then
        local ok = pcall(string_sub, v, 1, 1)

        return ok and true or false
    end

    local ok = pcall(tostring, v)

    return ok and true or false
end

function Compat:IsOpaqueValue(v)
    return not self:CanReadValue(v)
end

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
        PrintMsg(string.format(L("客户端检测覆盖已设为 |cffffd700%s|r，输入 /reload 后生效。"), msg))

        return
    end

    local override = GetManualOverride()
    PrintMsg(string.format(L("当前客户端判定：|cffffd700%s|r"), Compat:GetClientName())
        .. (override ~= nil and L("（手动覆盖）") or L("（自动检测）")))
    local ids = {}
    for id in pairs(FEATURES) do ids[#ids + 1] = id end
    table_sort(ids)

    for _, id in ipairs(ids) do
        local ok = Compat:IsFeatureAvailable(id)
        PrintMsg(string.format(L("%s %s：%s"),
            ok and "|cff00ff00√|r" or "|cffff0000×|r",
            L(FEATURES[id].desc or id),
            ok and L("可用") or string.format(L("已关闭（%s）"), L(FEATURES[id].reason or ""))))
    end

    PrintMsg(L("用法：/lncompat forever|retail|auto 设置强制覆盖，/lncompat 查看状态。"))
end
