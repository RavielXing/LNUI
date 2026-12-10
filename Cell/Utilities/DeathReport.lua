local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local UnitIsFeignDeath = UnitIsFeignDeath
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitName = UnitName
local IsInGroup = IsInGroup
local IsEncounterInProgress = IsEncounterInProgress
local init, instanceType, inInstance
local limit, count

local function Send(msg)

    if Cell.hasHighestPriority then
        if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
            SendChatMessage(strupper(ACTION_UNIT_DIED)..": "..msg, "INSTANCE_CHAT")
        else
            SendChatMessage(strupper(ACTION_UNIT_DIED)..": "..msg, IsInRaid() and "RAID" or "PARTY")
        end
    end
end

local function CheckSendLimit()

    if instanceType == "raid" and IsEncounterInProgress() then
        count = count + 1

        if count > limit then
            return false
        end
    end

    return true
end

local frame = CreateFrame("Frame")
local reportedDead = {}

local function IsRosterToken(unit)
    if F.IsSecretValue and F.IsSecretValue(unit) then return false end
    if type(unit) ~= "string" then return false end

    return unit == "player" or unit:match("^party%d+$") ~= nil or unit:match("^raid%d+$") ~= nil
end

local function OnUnitHealth(unit)
    if not unit then return end
    if not IsRosterToken(unit) then return end
    local guid = UnitGUID(unit)
    if F.IsSecretValue and F.IsSecretValue(guid) then return end

    if UnitIsDeadOrGhost(unit) and not UnitIsFeignDeath(unit) then
        if guid and not reportedDead[guid] then
            reportedDead[guid] = true
            if not CheckSendLimit() then return end
            local name = UnitName(unit) or unit
            Send(name)
        end
    else
        if guid then
            reportedDead[guid] = nil
        end
    end
end

frame:SetScript("OnEvent", function(self, event, ...)

    if event == "UNIT_HEALTH" then
        OnUnitHealth(...)
    elseif self[event] then
        self[event](self, ...)
    end
end)

function frame:PLAYER_ENTERING_WORLD()
    local isIn, iType = IsInInstance()
    instanceType = iType

    if instanceType == "pvp" or instanceType == "arena" then
        frame:UnregisterEvent("ENCOUNTER_START")
        frame:UnregisterEvent("ENCOUNTER_END")
        frame:UnregisterEvent("GROUP_ROSTER_UPDATE")

        return
    else
        frame:RegisterEvent("GROUP_ROSTER_UPDATE")
    end

    if not init then frame:GROUP_ROSTER_UPDATE() end

    if isIn then
        inInstance = true

        if instanceType == "raid" then
            frame:RegisterEvent("ENCOUNTER_START")
            count = 0
        else
            frame:UnregisterEvent("ENCOUNTER_START")
        end
    elseif inInstance then
        inInstance = false
        frame:UnregisterEvent("ENCOUNTER_START")
    end
end

local timer

function frame:GROUP_ROSTER_UPDATE()

    if IsInGroup() then
        if IsEncounterInProgress() then
            frame:RegisterEvent("ENCOUNTER_END")
        else
            if timer then timer:Cancel() end
            timer = C_Timer.NewTimer(7, function()
                F.CheckPriority()
            end)
        end
    else
    end

    init = true
end

function frame:ENCOUNTER_END()
    frame:UnregisterEvent("ENCOUNTER_END")
    frame:GROUP_ROSTER_UPDATE()
end

function frame:ENCOUNTER_START()
    count = 0
end

local enabled

local function UpdateTools(which)

    if not which or which == "deathReport" then
        if CellDB["tools"]["deathReport"][1] then
            frame:RegisterEvent("PLAYER_ENTERING_WORLD")
            frame:RegisterEvent("GROUP_ROSTER_UPDATE")
            frame:RegisterEvent("UNIT_HEALTH")
            limit = CellDB["tools"]["deathReport"][2]
            count = 0

            if not enabled and which == "deathReport" then 
                frame:PLAYER_ENTERING_WORLD()
            end

            enabled = true
        else
            frame:UnregisterAllEvents()
            enabled = false
        end
    end
end

Cell.RegisterCallback("UpdateTools", "DeathReport_UpdateTools", UpdateTools)