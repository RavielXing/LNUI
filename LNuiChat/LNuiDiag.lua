local L = _G.LNuiL or function(key) return key end

-- LNuiDiag.lua —— 诊断与维护命令（/lndiag）

local print = print
local type, pairs, tostring = type, pairs, tostring
local pcall = pcall
local string_format = string.format
local string_find = string.find
local string_sub = string.sub
local string_lower = string.lower
local string_gsub = string.gsub
local string_match = string.match
local table_concat = table.concat
local GetCVar = GetCVar
local GetBuildInfo = GetBuildInfo
local GetChannelName = GetChannelName
local GetNumDisplayChannels = GetNumDisplayChannels
local UnitName, GetRealmName = UnitName, GetRealmName
local C_AddOns = C_AddOns
local date = date

local ICON = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r "

local KEY_CHANNELS = {
    { label = "综合",     keyword = "综合" },
    { label = "交易",     keyword = "交易" },
    { label = "寻求组队", keyword = "寻求组队" },
    { label = "新手聊天", keyword = "新手聊天" },
    { label = "大脚世界", keyword = "大脚世界频道" },
}

local CONFLICT_ADDONS = { "QCB", "ChannelTab", "ChatBar", "ElvUI" }

local NON_CHAR_KEYS = {
    global = true,
    Memo = true,
    compat = true,
    buttonOrder = true,
}

local function Out(msg)
    print(ICON .. msg)
end

local function Section(title)
    print(ICON .. "|cffffd700" .. title .. "|r")
end

local function YesNo(flag)
    if flag then return "|cff00ff00√|r" end
    return "|cffff0000×|r"
end

local function GetVersion()
    local version
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        local ok, v = pcall(C_AddOns.GetAddOnMetadata, "LNuiChat", "Version")
        if ok then version = v end
    end
    if not version and _G.GetAddOnMetadata then
        local ok, v = pcall(_G.GetAddOnMetadata, "LNuiChat", "Version")
        if ok then version = v end
    end
    return tostring(version or "?")
end

local function GetCharKey()
    return tostring(UnitName("player") or "?") .. "-" .. tostring(GetRealmName() or "?")
end

local function IsLogTabKey(key)
    return type(key) == "string" and string_match(key, "^ChatFrame%d+$") ~= nil
end

local function CountCharLogs(charDB)
    local tabs, entries = 0, 0
    if type(charDB) ~= "table" then return tabs, entries end
    for key, value in pairs(charDB) do
        if IsLogTabKey(key) and type(value) == "table" then
            tabs = tabs + 1
            entries = entries + #value
        end
    end
    return tabs, entries
end

local function CountAllLogs()
    local db = _G.LNuiChatDB
    if type(db) ~= "table" then return 0, 0, 0 end
    local chars, totalTabs, totalEntries = 0, 0, 0
    for key, value in pairs(db) do
        if type(key) == "string" and not NON_CHAR_KEYS[key] and type(value) == "table" then
            local tabs, entries = CountCharLogs(value)
            if tabs > 0 then
                chars = chars + 1
                totalTabs = totalTabs + tabs
                totalEntries = totalEntries + entries
            end
        end
    end
    return chars, totalTabs, totalEntries
end

local function CountMemoChars()
    local memo = _G.LNuiChatDB and _G.LNuiChatDB.Memo
    local texts = type(memo) == "table" and memo.tabTexts
    if type(texts) ~= "table" then return 0 end
    local total = 0
    for _, text in pairs(texts) do
        if type(text) == "string" then total = total + #text end
    end
    return total
end

local function DiagBasic()
    Section(L("基本"))
    local _, build, _, tocVersion = GetBuildInfo()
    local compat = _G.LNuiChatCompat
    local clientName = "未知"
    if compat and compat.GetClientName then
        local ok, name = pcall(compat.GetClientName, compat)
        if ok and name then clientName = tostring(name) end
    end
    Out(string_format("版本 %s ｜ 客户端 %s ｜ 构建 %s ｜ 界面 %s ｜ %s",
        GetVersion(), clientName, tostring(build or "?"), tostring(tocVersion or "?"), date("%Y-%m-%d %H:%M")))
end

local function DiagBar()
    Section(L("聊天条"))
    local bar = _G.ChannelBar
    if type(bar) ~= "table" then
        Out(L("|cffff0000未创建（找不到 ChannelBar）|r"))
        return
    end

    local total, community = 0, 0
    local list = bar.activeButtons
    if type(list) == "table" then
        total = #list
        for _, btn in pairs(list) do
            local cfg = btn and btn.cfg
            if cfg and cfg.isCommunity then community = community + 1 end
        end
    end

    local layout = (bar.GetLayout and bar:GetLayout()) or "horizontal"
    local skin = (bar.GetSkinStyle and bar:GetSkinStyle()) or "?"
    local iconMode = bar.GetIconMode and bar:GetIconMode()
    local scale = (bar.GetBarScale and bar:GetBarScale()) or 1

    Out(string_format("按钮 %d 个（社区 %d）｜%s ｜ 皮肤 %s ｜ 图标 %s ｜ 缩放 %.2f ｜ %s",
        total, community,
        (layout == "vertical") and "竖排" or "横排",
        tostring(skin),
        iconMode and "开" or "关",
        tonumber(scale) or 1,
        bar:IsShown() and "已显示" or "已隐藏"))
end

local function DiagChannels()
    Section(L("频道"))
    local n = GetNumDisplayChannels and GetNumDisplayChannels() or 0
    if n < 20 then n = 20 end

    local joined = 0
    for i = 1, n do
        local ok, id = pcall(GetChannelName, i)
        if ok and id and id > 0 then joined = joined + 1 end
    end

    local parts = {}
    for _, info in pairs(KEY_CHANNELS) do
        local found
        for i = 1, n do
            local ok, id, name = pcall(GetChannelName, i)
            if ok and type(name) == "string" and string_find(name, info.keyword, 1, true) then
                found = id
                break
            end
        end
        parts[#parts + 1] = info.label .. (found and ("|cff00ff00" .. tostring(found) .. "|r") or "|cffff0000×|r")
    end

    Out(string_format("已加入频道 %d 个 ｜ %s", joined, table_concat(parts, " ｜ ")))
end

local function DiagChatInput()
    Section(L("输入框 / Tab"))

    local rt = _G.LNuiRT
    local ours = _G.LNuiChat_CustomTabPressed
    local installed = rawget(_G, "ChatEdit_CustomTabPressed")
    local state
    if not installed then
        state = "|cffff0000未安装|r"
    elseif ours and installed == ours then
        state = "|cff00ff00已接管|r"
    else
        state = "|cffffd700被其他插件包装或替换|r"
    end

    local hooked = (rt and rt.tabSwitchHooked) and "装过" or "未装"
    Out("Ctrl+Tab 接管：" .. state .. " ｜ 钩子 " .. hooked)

    local ok, cv = pcall(GetCVar, "showTimestamps")
    local cvText = "|cffff0000读取失败|r"
    if ok and cv ~= nil then
        local compat = _G.LNuiChatCompat
        if compat and compat.IsOpaqueValue and compat:IsOpaqueValue(cv) then
            cvText = "秘密值（受保护，无法改写）"
        else
            cvText = tostring(cv)
            if #cvText > 40 then cvText = string_sub(cvText, 1, 40) .. "…" end
            if string_find(cvText, "chattscopy", 1, true) then
                cvText = YesNo(true) .. " 含复制链接 ｜ " .. cvText
            else
                cvText = YesNo(false) .. " 未注入 ｜ " .. cvText
            end
        end
    end
    Out("时间戳 CVar：" .. cvText)
end

local function DiagStorage()
    Section(L("存档"))
    local db = _G.LNuiChatDB or {}
    local ownTabs, ownEntries = CountCharLogs(db[GetCharKey()])
    local chars, tabs, entries = CountAllLogs()
    local cfg = _G.LNuiChat_CL_Config or {}

    Out(string_format("当前角色 %d 窗口 / %d 条 ｜ 合计 %d 角色 / %d 窗口 / %d 条（约 %.1f KB）",
        ownTabs, ownEntries, chars, tabs, entries, entries * 100 / 1024))
    Out(string_format("保留 %s 天 ｜ 其他角色每窗口上限 %s 条 ｜ 备忘 %d 字",
        tostring(cfg.LogKeepDays or "?"), tostring(cfg.OtherCharTabEntries or "?"), CountMemoChars()))
end

local function DiagConflicts()
    Section(L("冲突检测"))
    local loaded = {}
    for _, name in pairs(CONFLICT_ADDONS) do
        local ok, isLoaded
        if C_AddOns and C_AddOns.IsAddOnLoaded then
            ok, isLoaded = pcall(C_AddOns.IsAddOnLoaded, name)
        end
        if not ok and _G.IsAddOnLoaded then
            ok, isLoaded = pcall(_G.IsAddOnLoaded, name)
        end
        if ok and isLoaded then loaded[#loaded + 1] = name end
    end

    if #loaded == 0 then
        Out(L("未发现同类聊天条插件"))
    else
        Out("同时加载：" .. table_concat(loaded, ", ") .. "（功能有重叠，注意快捷键与频道按钮可能冲突）")
    end
end

local function RunDiag()
    Out(L("开始诊断，以下整段复制给作者即可定位问题"))
    local ok, err = pcall(function()
        DiagBasic()
        DiagBar()
        DiagChannels()
        DiagChatInput()
        DiagStorage()
        DiagConflicts()
    end)
    if not ok then Out("|cffff0000诊断中断：" .. tostring(err) .. "|r") end
    Out(L("也可在设置面板「16、诊断与维护」点按钮输出；命令行：/lndiag ｜ /lndiag clean"))
end

local function DoClean()
    local fn = _G.LNuiChat_CL_MaintainLogs
    if type(fn) ~= "function" then
        Out(L("|cffff0000清理函数未就绪（BDChatLog 未加载）|r"))
        return
    end

    local _, _, before = CountAllLogs()
    local ok, err = pcall(fn, GetCharKey())
    if not ok then
        Out("|cffff0000清理失败：" .. tostring(err) .. "|r")
        return
    end

    local _, _, after = CountAllLogs()
    Out(string_format("清理完成：%d → %d 条，释放 %d 条（约 %.1f KB）",
        before, after, before - after, (before - after) * 100 / 1024))
    if after == before then
        Out(L("当前没有可清理的记录（未超天数、未超其他角色上限）"))
    end
end

local function OnSlash(msg)
    msg = string_lower(tostring(msg or ""))
    msg = string_gsub(msg, "^%s+", "")
    msg = string_gsub(msg, "%s+$", "")
    if msg == "clean" or msg == "清理" then
        DoClean()
        return
    end
    RunDiag()
end

_G.LNuiChat_Diag = { Run = RunDiag, Clean = DoClean }

SLASH_LNUIDIAG1 = "/lndiag"
SLASH_LNUIDIAG2 = "/lnd"
SlashCmdList.LNUIDIAG = OnSlash
