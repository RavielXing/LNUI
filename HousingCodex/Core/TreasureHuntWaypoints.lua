







local _, addon = ...

addon.TreasureHuntWaypoints = {}

local WAYPOINT_OWNER_TREASURE_HUNT = addon.CONSTANTS.WAYPOINT_OWNER_TREASURE_HUNT


local activeQuestId = nil
local eventsRegistered = false
local pendingCombatQuestId = nil
local combatRegenCallback = nil


local HOUSING_ZONES = {
    [2352] = true,  
    [2351] = true,  
}

local function IsInHousingZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    return mapID and HOUSING_ZONES[mapID]
end

local function IsTreasureHuntWaypointEnabled()
    return addon.db and addon.db.settings and addon.db.settings.treasureHuntWaypoints
end

local function ClearPendingCombatWaypoint()
    if combatRegenCallback then
        addon:UnregisterWoWEvent("PLAYER_REGEN_ENABLED", combatRegenCallback)
        combatRegenCallback = nil
    end
    pendingCombatQuestId = nil
end




local function SetWaypoint(questId)
    if not IsTreasureHuntWaypointEnabled() then
        ClearPendingCombatWaypoint()
        return
    end

    local loc = addon.TreasureHuntLocations[questId]
    if not loc then
        addon:Debug("Treasure Hunt: No location data for quest " .. tostring(questId))
        return
    end

    
    if UnitAffectingCombat("player") then
        pendingCombatQuestId = questId
        if not combatRegenCallback then
            combatRegenCallback = function()
                addon:UnregisterWoWEvent("PLAYER_REGEN_ENABLED", combatRegenCallback)
                combatRegenCallback = nil
                local qid = pendingCombatQuestId
                pendingCombatQuestId = nil
                if qid and IsTreasureHuntWaypointEnabled() and C_QuestLog.IsOnQuest(qid) then
                    SetWaypoint(qid)
                end
            end
            addon:RegisterWoWEvent("PLAYER_REGEN_ENABLED", combatRegenCallback)
        end
        addon:Debug("Treasure Hunt: Deferring waypoint until combat ends (quest " .. tostring(questId) .. ")")
        return
    end

    ClearPendingCombatWaypoint()

    if not addon.Waypoints:Set(loc.mapID, loc.x, loc.y, addon.L["TREASURE_HUNT_WAYPOINT_TITLE"], {
        owner = WAYPOINT_OWNER_TREASURE_HUNT,
    }) then
        if not addon.Waypoints:GetActive() then
            activeQuestId = nil
        end
        addon:Debug(string.format("Treasure Hunt: Cannot set waypoint on map %d", loc.mapID))
        return
    end

    activeQuestId = questId

    
    local hyperlink = addon.Waypoints:GetHyperlink()
    if hyperlink then
        addon:Print(addon.L["TREASURE_HUNT_WAYPOINT_SET"] .. " " .. hyperlink)
    end

    addon:Debug(string.format("Treasure Hunt waypoint set: quest %d at map %d (%.4f, %.4f)",
        questId, loc.mapID, loc.x, loc.y))
end

local function ClearWaypoint()
    if activeQuestId then
        addon.Waypoints:Clear({ owner = WAYPOINT_OWNER_TREASURE_HUNT })
        addon:Debug("Treasure Hunt waypoint cleared")
        activeQuestId = nil
    end
end

local function OnWaypointChanged(action, owner)
    if owner == WAYPOINT_OWNER_TREASURE_HUNT then return end
    if activeQuestId then
        addon:Debug("Treasure Hunt waypoint ownership replaced by " .. tostring(owner or "unknown"))
        activeQuestId = nil
    end
end


local function Reconcile()
    if not IsTreasureHuntWaypointEnabled() then return end
    if not IsInHousingZone() then return end

    
    for questId in pairs(addon.TreasureHuntLocations) do
        if C_QuestLog.IsOnQuest(questId) then
            if questId ~= activeQuestId then SetWaypoint(questId) end
            return
        end
    end

    
    ClearWaypoint()
end

function addon.TreasureHuntWaypoints.UpdateListenerState()
    if not addon.db or not addon.db.settings then
        return
    end

    
    
    if not addon.db.settings.treasureHuntWaypoints then
        ClearPendingCombatWaypoint()
        ClearWaypoint()
        return
    end

    
    Reconcile()
end




local function OnQuestAccepted(questId)
    if not IsInHousingZone() then return end
    if not IsTreasureHuntWaypointEnabled() then return end
    if not questId or not addon.TreasureHuntLocations[questId] then return end

    addon:Debug("Treasure hunt quest accepted: " .. questId)

    
    C_Timer.After(0, function()
        if IsTreasureHuntWaypointEnabled() then
            SetWaypoint(questId)
        end
    end)
end

local function OnQuestEnded(questId)
    if questId == pendingCombatQuestId then
        ClearPendingCombatWaypoint()
    end
    if questId == activeQuestId then
        ClearWaypoint()
    end
end




local function Initialize()
    if eventsRegistered then return end
    eventsRegistered = true

    addon:RegisterWoWEvent("QUEST_ACCEPTED", OnQuestAccepted)
    addon:RegisterWoWEvent("QUEST_TURNED_IN", OnQuestEnded)
    addon:RegisterWoWEvent("QUEST_REMOVED", OnQuestEnded)
    addon:RegisterInternalEvent(addon.Events.WAYPOINT_CHANGED, OnWaypointChanged)

    
    addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
        C_Timer.After(0, Reconcile)
    end)

    
    C_Timer.After(0, Reconcile)

    addon:Debug("TreasureHunt: Ready")
end

addon:RegisterInternalEvent("DATA_LOADED", Initialize)
