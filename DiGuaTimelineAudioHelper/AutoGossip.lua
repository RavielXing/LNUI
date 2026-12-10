local addonName, addonTable = ...
addonTable.AutoGossipInSeasonDungeons = true
local SEASON_FALLBACK_INSTANCE_IDS = {
    [1762] = "诸王之眠",
    [1877] = "塞塔里斯神庙",
    [2521] = "红玉新生法池",
    [2813] = "密谋小径",
    [2825] = "纳洛拉克的洞穴",
    [2859] = "夺目谷",
    [2923] = "虚空之痕竞技场",
    [2993] = "毒牙祭坛",
}
local seasonInstanceIDs = {}
local seasonSetReady = false

local function RebuildSeasonInstanceIDs()
    wipe(seasonInstanceIDs)
    seasonSetReady = false
    local cm = C_ChallengeMode
    if not (cm and cm.GetMapTable and cm.GetMapUIInfo) then return end
    local ok, maps = pcall(cm.GetMapTable)
    if not ok or type(maps) ~= "table" then return end

    for _, challengeMapID in ipairs(maps) do
        local infoOK, _, _, _, _, _, mapID = pcall(cm.GetMapUIInfo, challengeMapID)

        if infoOK and type(mapID) == "number" and mapID > 0 then
            seasonInstanceIDs[mapID] = true
            seasonSetReady = true
        end
    end
end

local function IsSeasonInstanceID(id)
    if type(id) ~= "number" then return false end

    return seasonInstanceIDs[id] == true or SEASON_FALLBACK_INSTANCE_IDS[id] ~= nil
end

local function IsSeasonDungeon()
    local _, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType ~= "party" then return false end
    if IsSeasonInstanceID(instanceID) then return true end
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")

    return IsSeasonInstanceID(mapID)
end

local function IsMythicPlusRun()
    if not (C_ChallengeMode and C_ChallengeMode.GetActiveKeystoneInfo) then return false end
    local keystoneLevel = C_ChallengeMode.GetActiveKeystoneInfo()
    if keystoneLevel == nil then return false end
    if issecretvalue and issecretvalue(keystoneLevel) then return false end

    return type(keystoneLevel) == "number" and keystoneLevel >= 2
end

local function IsSecret(v)
    return (issecretvalue ~= nil) and (issecretvalue(v) == true)
end

local function IsChallengeModeExpired()
    local cm = C_ChallengeMode
    if not (cm and cm.GetActiveChallengeMapID and cm.GetMapUIInfo) then return false end
    if type(GetWorldElapsedTimers) ~= "function" or type(GetWorldElapsedTime) ~= "function" then return false end
    local challengeType = Enum.WorldElapsedTimerTypes and Enum.WorldElapsedTimerTypes.ChallengeMode
    if challengeType == nil then return false end
    local timers = GetWorldElapsedTimers()
    if type(timers) ~= "table" then return false end
    local mapID = cm.GetActiveChallengeMapID()
    if mapID == nil then return false end
    local _, _, timeLimit = cm.GetMapUIInfo(mapID)
    if type(timeLimit) ~= "number" or timeLimit <= 0 or IsSecret(timeLimit) then return false end

    for _, timerID in ipairs(timers) do
        local ok, _, elapsed, timerType = pcall(GetWorldElapsedTime, timerID)
        if ok and not IsSecret(timerType) and timerType == challengeType
            and type(elapsed) == "number" and not IsSecret(elapsed) and elapsed > timeLimit then
            return true
        end
    end

    return false
end

local runCompleted = false
local SKIP_ALL_RESTRICTIONS = false

local function IsAutoGossipEnvironment()
    local db = DiGuaTimelineAudioHelper
    if db and db.autoGossipEnabled == false then return false end
    if addonTable.AutoGossipInSeasonDungeons == false then return false end
    if SKIP_ALL_RESTRICTIONS then return true end
    if not seasonSetReady then RebuildSeasonInstanceIDs() end
    if not IsSeasonDungeon() then return false end
    if not IsMythicPlusRun() then return false end
    if runCompleted then return false end
    if IsChallengeModeExpired() then return false end

    return true
end

local WATCH_INTERVAL = 0.2
local watchElapsed = 0
local DEBUG = false
local AVAILABLE = (Enum.GossipOptionStatus and Enum.GossipOptionStatus.Available) or 0
local MAX_SAME_PAGE_TRIES = 6
local CLICK_WINDOW = 30
local MAX_CLICKS_PER_WINDOW = 25
local pageSignature = nil
local samePageTries = 0
local clickLog = {}

local function PruneClickLog(now)

    while #clickLog > 0 and now - clickLog[1] > CLICK_WINDOW do
        table.remove(clickLog, 1)
    end
end

local function SafeStr(v)
    if v == nil then return "?" end
    if issecretvalue and issecretvalue(v) then return "#" end
    local t = type(v)
    if t == "string" then return v end
    if t == "number" or t == "boolean" then return tostring(v) end

    return "?"
end

local function BuildPageSignature(options)
    local parts = { "#" .. tostring(#options) }

    for i = 1, #options do
        local option = options[i]
        parts[#parts + 1] = SafeStr(option.orderIndex) .. "/" .. SafeStr(option.gossipOptionID) .. "/" .. SafeStr(option.name)
    end

    local text = C_GossipInfo.GetText and C_GossipInfo.GetText()
    parts[#parts + 1] = SafeStr(text)

    return table.concat(parts, "|")
end

local function IsOptionUsable(option)
    local status = option.status
    if status == nil then return true end
    if issecretvalue and issecretvalue(status) then return true end

    return status == AVAILABLE
end

local function ClickOption(option, attempt)
    local orderIndex = option.orderIndex
    local optionID = option.gossipOptionID
    local mode = attempt % 3

    if (mode == 1 or mode == 0) and orderIndex ~= nil then
        pcall(C_GossipInfo.SelectOptionByIndex, orderIndex)
    end

    if (mode == 2 or mode == 0) and optionID ~= nil then
        pcall(C_GossipInfo.SelectOption, optionID)
    end
end

local function TryClickCurrentPage(options)
    if #options > 1 then return false end
    local target = options[1]

    for i = 1, #options do
        if IsOptionUsable(options[i]) then
            target = options[i]
            break
        end
    end

    if not target then return false end
    local now = GetTime()
    PruneClickLog(now)
    if #clickLog >= MAX_CLICKS_PER_WINDOW then return end
    clickLog[#clickLog + 1] = now
    samePageTries = samePageTries + 1
    ClickOption(target, samePageTries)

    if DEBUG then
        print(("|cffffd100[DiGua AutoGossip]|r 第 %d 次点击 %s (orderIndex=%s, id=%s)"):format(
            samePageTries, SafeStr(target.name), SafeStr(target.orderIndex), SafeStr(target.gossipOptionID)))
    end

    return true
end

local function WatchGossip()
    if not (C_GossipInfo and C_GossipInfo.GetOptions) then return end
    local options = C_GossipInfo.GetOptions()

    if not options or #options == 0 then
        pageSignature = nil
        samePageTries = 0

        return
    end

    if not IsAutoGossipEnvironment() then return end
    local signature = BuildPageSignature(options)

    if signature ~= pageSignature then
        pageSignature = signature
        samePageTries = 0

        if DEBUG and #options > 1 then
            print(("|cffffd100[DiGua AutoGossip]|r 本页有 %d 个选项 → 不自动点（交给玩家自己选）"):format(#options))
        end
    end

    if samePageTries >= MAX_SAME_PAGE_TRIES then return end
    TryClickCurrentPage(options)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
frame:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_HIDE")
frame:RegisterEvent("GOSSIP_SHOW")
frame:RegisterEvent("GOSSIP_CLOSED")
frame:RegisterEvent("GOSSIP_OPTIONS_REFRESHED")
frame:RegisterEvent("GOSSIP_CONFIRM")
frame:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
frame:RegisterEvent("CHALLENGE_MODE_COMPLETED")
frame:RegisterEvent("CHALLENGE_MODE_START")
frame:RegisterEvent("CHALLENGE_MODE_RESET")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:Show()
frame:SetScript("OnUpdate", function(_, elapsed)
    watchElapsed = watchElapsed + (elapsed or 0)
    if watchElapsed < WATCH_INTERVAL then return end
    watchElapsed = 0
    WatchGossip()
end)

local function ResetPageMemory()
    pageSignature = nil
    samePageTries = 0
end

local ALLOW_COSTLY_CONFIRM = false

local function AutoConfirmGossipOption(optionID, text, cost)
    if optionID == nil then return end

    if cost ~= nil and not IsSecret(cost) and type(cost) == "number" and cost > 0 then
        if not ALLOW_COSTLY_CONFIRM then
            print(("|cffffd100[DiGua]|r 对话需要二次确认（花费 %d 铜）→ 已跳过自动确认，请手动点"):format(cost))

            return
        end
    end

    if not IsAutoGossipEnvironment() then return end
    local ok = pcall(C_GossipInfo.SelectOption, optionID, "", true)

    if DEBUG then
        print(("|cffffd100[DiGua AutoGossip]|r 自动确认弹窗 optionID=%s 文本=%s ok=%s"):format(
            SafeStr(optionID), SafeStr(text), tostring(ok)))
    end
end

frame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)

    if event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" then
        if arg1 ~= nil and arg1 ~= Enum.PlayerInteractionType.Gossip then return end
        ResetPageMemory()
        WatchGossip()
    elseif event == "GOSSIP_SHOW" then
        ResetPageMemory()
        WatchGossip()
    elseif event == "GOSSIP_OPTIONS_REFRESHED" then
        WatchGossip()
    elseif event == "GOSSIP_CONFIRM" then
        AutoConfirmGossipOption(arg1, arg2, arg3)
    elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
        if arg1 == nil or arg1 == Enum.PlayerInteractionType.Gossip then
            ResetPageMemory()
        end
    elseif event == "GOSSIP_CLOSED" then
        ResetPageMemory()
    elseif event == "CHALLENGE_MODE_MAPS_UPDATE" then
        seasonSetReady = false
    elseif event == "CHALLENGE_MODE_COMPLETED" then
        runCompleted = true
    elseif event == "CHALLENGE_MODE_START" or event == "CHALLENGE_MODE_RESET"
        or event == "PLAYER_ENTERING_WORLD" then
        runCompleted = false
    end
end)