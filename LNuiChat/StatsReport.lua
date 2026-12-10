local L = _G.LNuiL or function(key) return key end
local addonName = ...
local _, classFile = UnitClass("player")
-- 功能门控：客户端检测与开关集中由 LNuiCompat 管理（详见 LNuiCompat.lua），
local Compat = _G.LNuiChatCompat

local function FeatureAvailable()
    return not Compat or Compat:IsFeatureAvailable("StatsReport")
end

local function PrintUnavailable()
    local reason = Compat and Compat.GetFeatureReason and Compat:GetFeatureReason("StatsReport")
    print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r |cffff7d7d属性通报功能在当前客户端不可用|r"
        .. (reason and ("（" .. reason .. "）") or ""))
end

local STATS_CONFIG = {
    PRIMARY_STAT_INDEX = {
        ["WARRIOR"]     = 1,
        ["PALADIN"]     = 1,
        ["HUNTER"]      = 2,
        ["ROGUE"]       = 2,
        ["PRIEST"]      = 4,
        ["DEATHKNIGHT"] = 1,
        ["SHAMAN"]      = 2,
        ["MAGE"]        = 4,
        ["WARLOCK"]     = 4,
        ["MONK"]        = 2,
        ["DRUID"]       = 2,
        ["DEMONHUNTER"] = 2,
        ["EVOKER"]      = 4,
    },
    PRIMARY_STAT_NAME = {
        [1] = "力量",
        [2] = "敏捷",
        [4] = "智力",
    },
}
local format = string.format
local UnitName = UnitName
local UnitStat = UnitStat
local UnitHealthMax = UnitHealthMax
local GetAverageItemLevel = GetAverageItemLevel
local GetCritChance = GetCritChance
local GetHaste = GetHaste
local GetMasteryEffect = GetMasteryEffect
local GetCombatRatingBonus = GetCombatRatingBonus
local GetVersatilityBonus = GetVersatilityBonus
local GetSpecialization = GetSpecialization
local C_PlayerInfo_GetPlayerMythicPlusRatingSummary = C_PlayerInfo and C_PlayerInfo.GetPlayerMythicPlusRatingSummary
local SendChatMessage = SendChatMessage
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsInGuild = IsInGuild
local GetChannelName = GetChannelName
local UnitIsPlayer = UnitIsPlayer
local LE_PARTY_CATEGORY_INSTANCE = LE_PARTY_CATEGORY_INSTANCE
local UnitAffectingCombat = UnitAffectingCombat
local C_ChallengeMode = C_ChallengeMode
local ChatEdit_GetActiveWindow = ChatEdit_GetActiveWindow
local ChatEdit_ActivateChat = ChatEdit_ActivateChat
local ChatFrame_OpenChat = ChatFrame_OpenChat
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local C_Timer = C_Timer

local function SafeChatFrameOpenChat(text)

    if ChatFrame_OpenChat then
        C_Timer.After(0, function()
            ChatFrame_OpenChat(text)
        end)
    end
end

local function SafeChatEditActivateChat(editBox)

    if ChatEdit_ActivateChat then
        securecall(ChatEdit_ActivateChat, editBox)
    end
end

local function Print(msg, color)
    color = color or "19CCF9"
    print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff" .. color .. "[老农聊天条]:|r " .. msg)
end

local function FormatNum(num)
    if not num then return "0" end

    return format("%.1f", num)
end

local function FormatInt(num)
    if not num then return "0" end

    return format("%.0f", num)
end

local function GetPrimaryStatIndex()
    local specIndex = GetSpecialization and GetSpecialization()

    if classFile == "MONK" then
        return (specIndex == 2) and 4 or 2
    elseif classFile == "DRUID" then
        return (specIndex == 1 or specIndex == 4) and 4 or 2
    elseif classFile == "SHAMAN" then
        return (specIndex == 2) and 2 or 4
    elseif classFile == "PALADIN" then
        return (specIndex == 1) and 4 or 1
    else
        return STATS_CONFIG.PRIMARY_STAT_INDEX[classFile] or 1
    end
end

local function GetItemLevel()
    local avgItemLevel, avgItemLevelEquipped = GetAverageItemLevel()

    return FormatNum(avgItemLevelEquipped or avgItemLevel or 0)
end

local function GetMythicPlusScore()

    if C_PlayerInfo_GetPlayerMythicPlusRatingSummary then
        local summary = C_PlayerInfo_GetPlayerMythicPlusRatingSummary("player")

        if summary and summary.currentSeasonScore then
            return FormatInt(summary.currentSeasonScore)
        end
    end

    return "0"
end

local function GetHealth()
    return FormatInt(UnitHealthMax("player") or 0)
end

local function GetPrimaryStat()
    local statIndex = GetPrimaryStatIndex()
    local statName = STATS_CONFIG.PRIMARY_STAT_NAME[statIndex] or "力量"
    local base, stat, posBuff, negBuff = UnitStat("player", statIndex)
    local total = stat or 0

    return statName, FormatInt(total)
end

local function GetStamina()
    local base, stat, posBuff, negBuff = UnitStat("player", 3)
    local total = stat or 0

    return FormatInt(total)
end

local cachedSecondaryStats = nil
local cachedSecondaryTime = 0
local SECONDARY_CACHE_TTL = 0.5

local function GetSecondaryStats()
    local now = GetTime()

    if cachedSecondaryStats and (now - cachedSecondaryTime) < SECONDARY_CACHE_TTL then
        return cachedSecondaryStats
    end

    local crit = GetCritChance() or 0
    local haste = GetHaste() or 0
    local mastery = select(1, GetMasteryEffect()) or 0
    local versa = (GetCombatRatingBonus(29) or 0) + (GetVersatilityBonus(29) or 0)
    cachedSecondaryStats = {
        crit    = FormatInt(crit),
        haste   = FormatInt(haste),
        mastery = FormatInt(mastery),
        versa   = FormatInt(versa),
    }
    cachedSecondaryTime = now

    return cachedSecondaryStats
end

local function IsRestrictedEnvironment()
    if UnitAffectingCombat("player") then return true, "战斗中" end

    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true, "大秘境中"
    end

    return false, nil
end

local reportBuilder = {}

local function BuildStatsReport()
    local itemLevel = GetItemLevel()
    local mplusScore = GetMythicPlusScore()
    local health = GetHealth()
    local primaryName, primaryValue = GetPrimaryStat()
    local stamina = GetStamina()
    local secondary = GetSecondaryStats()
    reportBuilder[1] = UnitName("player")
    reportBuilder[2] = "：装等"
    reportBuilder[3] = itemLevel
    reportBuilder[4] = " / 史诗钥石评分"
    reportBuilder[5] = mplusScore
    reportBuilder[6] = " / 血量"
    reportBuilder[7] = health
    reportBuilder[8] = " / "
    reportBuilder[9] = primaryName
    reportBuilder[10] = primaryValue
    reportBuilder[11] = " / 耐力"
    reportBuilder[12] = stamina
    reportBuilder[13] = " / 暴击"
    reportBuilder[14] = secondary.crit
    reportBuilder[15] = "% / 急速"
    reportBuilder[16] = secondary.haste
    reportBuilder[17] = "% / 精通"
    reportBuilder[18] = secondary.mastery
    reportBuilder[19] = "% / 全能"
    reportBuilder[20] = secondary.versa
    reportBuilder[21] = "%"

    return table.concat(reportBuilder, "", 1, 21)
end

local function InsertToCurrentChat()
    local restricted, reason = IsRestrictedEnvironment()

    if restricted then
        Print(reason .. "无法获取属性数据，请脱战或离开大秘境后再试！", "ff0000")

        return
    end

    local report = BuildStatsReport()

    if not report or report == "" then
        Print(L("属性获取失败，请重试！"), "ff0000")

        return
    end

    if report:find(string.char(124), 1, true) then
        Print(L("通报内容包含非法字符，已取消插入！"), "ff0000")

        return
    end

    local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()

    if not editBox and DEFAULT_CHAT_FRAME then
        editBox = DEFAULT_CHAT_FRAME.editBox
    end

    if editBox and editBox:IsVisible() then
        local currentText = editBox:GetText() or ""

        if currentText ~= "" and currentText:sub(-1) ~= " " then
            currentText = currentText .. " "
        end

        local newText = currentText .. report
        editBox:SetText(newText)
        editBox:SetCursorPosition(#newText)
        pcall(function()
            editBox:SetFocus()
            SafeChatEditActivateChat(editBox)
        end)
    else
        SafeChatFrameOpenChat(report)
    end
end

local function SendStatsReport(channel)
    local restricted, reason = IsRestrictedEnvironment()

    if restricted then
        Print(reason .. "无法获取属性数据，请脱战或离开大秘境后再试！", "ff0000")

        return
    end

    local report = BuildStatsReport()

    if not report or report == "" then
        Print(L("属性获取失败，请重试！"), "ff0000")

        return
    end

    if report:find(string.char(124), 1, true) then
        Print(L("通报内容包含非法字符，已取消发送！"), "ff0000")

        return
    end

    if channel == "SAY" then
        SendChatMessage(report, "SAY")
    elseif channel == "PARTY" then
        if IsInGroup() then SendChatMessage(report, "PARTY")
        else Print(L("不在队伍中！"), "ff0000"); return end
    elseif channel == "RAID" then
        if IsInRaid() then SendChatMessage(report, "RAID")
        else Print(L("不在团队中！"), "ff0000"); return end
    elseif channel == "GUILD" then
        if IsInGuild() then SendChatMessage(report, "GUILD")
        else Print(L("不在公会中！"), "ff0000"); return end
    elseif channel == "INSTANCE" then
        if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then SendChatMessage(report, "INSTANCE_CHAT")
        else Print(L("不在副本队伍中！"), "ff0000"); return end
    elseif channel == "WHISPER" then
        local target = UnitName("target")

        if target and UnitIsPlayer("target") then
            SendChatMessage(report, "WHISPER", nil, target)
        else Print(L("请先选中一个玩家目标！"), "ff0000"); return end
    elseif channel == "CHANNEL" then
        local channelNum = GetChannelName("大脚世界频道")

        if channelNum and channelNum > 0 then
            SendChatMessage(report, "CHANNEL", nil, channelNum)
        else Print(L("未加入大脚世界频道！"), "ff0000"); return end
    else
        SendChatMessage(report, "SAY")
    end
end

_G.LNuiChat_StatsReport = {
    Report = function(channel)
        if not FeatureAvailable() then PrintUnavailable() return end
        SendStatsReport(channel or "SAY")
    end,

    GetReportString = function()
        if not FeatureAvailable() then return nil end

        return BuildStatsReport()
    end,

    InsertToCurrentChat = function()
        if not FeatureAvailable() then PrintUnavailable() return end
        InsertToCurrentChat()
    end,
}
