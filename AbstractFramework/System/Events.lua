local AF = select(2, ...)

AF:RegisterEvent("PLAYER_LOGIN", AF.GetFireFunc("AF_PLAYER_LOGIN"))

local GetInstanceInfo = GetInstanceInfo
local IsInInstance = IsInInstance
local IsDelveInProgress = C_PartyInfo.IsDelveInProgress
local IsDelveComplete = C_PartyInfo.IsDelveComplete
local wasInInstance = nil


local instanceInfo = {}
setmetatable(instanceInfo, {
    __tostring = function(t)
        return AF.WrapTextInColor(t.name or _G.UNKNOWN, t.isIn and "green" or "red") .. "||" ..  (t.instanceType or "none")
    end
})

local function CheckInstanceStatus()
    local isIn, iType = IsInInstance()

    local name, instanceType, difficultyID, difficultyName, maxPlayers, dynamicDifficulty, isDynamic, instanceID, instanceGroupSize, LfgDungeonID = GetInstanceInfo()

    if difficultyID == 208 then 
        isIn = true
        iType = "delve"
    else
        isIn, iType = IsInInstance()
    end

    instanceInfo.isIn = isIn
    instanceInfo.wasIn = wasInInstance
    instanceInfo.name = name
    instanceInfo.instanceType = iType
    instanceInfo.difficultyID = difficultyID
    instanceInfo.difficultyName = difficultyName
    instanceInfo.maxPlayers = maxPlayers
    instanceInfo.dynamicDifficulty = dynamicDifficulty
    instanceInfo.isDynamic = isDynamic
    instanceInfo.instanceID = instanceID
    instanceInfo.instanceGroupSize = instanceGroupSizew
    instanceInfo.LfgDungeonID = LfgDungeonID

    if isIn ~= wasInInstance then
        AF.Fire("AF_INSTANCE_STATE_CHANGE", instanceInfo)
    end

    if isIn and not wasInInstance then
        AF.Fire("AF_INSTANCE_ENTER", instanceInfo)
    elseif not isIn and wasInInstance then
        AF.Fire("AF_INSTANCE_LEAVE", instanceInfo)
    end

    wasInInstance = isIn
end
AF:RegisterEvent("SCENARIO_UPDATE", AF.GetDelayedInvoker(1, CheckInstanceStatus))

local function AF_PLAYER_ENTERING_WORLD(_, _, isInitialLogin, isReloadingUi)
    AF.Fire("AF_PLAYER_ENTERING_WORLD_DELAYED", isInitialLogin, isReloadingUi)
    CheckInstanceStatus()
end
AF:RegisterEvent("PLAYER_ENTERING_WORLD", AF.GetDelayedInvoker(0.5, AF_PLAYER_ENTERING_WORLD))

function AF.IsInInstance()
    return instanceInfo.isIn
end

function AF.GetInstanceInfo()
    return instanceInfo.name, instanceInfo.instanceType, instanceInfo.difficultyID,
        instanceInfo.difficultyName, instanceInfo.maxPlayers, instanceInfo.dynamicDifficulty,
        instanceInfo.isDynamic, instanceInfo.instanceID, instanceInfo.instanceGroupSize,
        instanceInfo.LfgDungeonID
end

AF:RegisterEvent("PLAYER_REGEN_DISABLED", AF.GetFireFunc("AF_COMBAT_ENTER"))
AF:RegisterEvent("PLAYER_REGEN_ENABLED", AF.GetFireFunc("AF_COMBAT_LEAVE"))

local issecretvalue = issecretvalue or AF.noop_false
local IsInRaid = IsInRaid
local IsInGroup = IsInGroup
local GetNumGroupMembers = GetNumGroupMembers
local UnitIsGroupLeader = UnitIsGroupLeader
local UnitIsGroupAssistant = UnitIsGroupAssistant
local IterateGroupPlayers = AF.IterateGroupPlayers
local GetUnitName = GetUnitName
local wipe = wipe

local groupType, lastGroupType, groupSize, lastGroupSize
local groupPermission, lastGroupPermission, markerPermission, lastMarkerPermission

local nameToToken = {}

local function AF_GROUP_UPDATE(_, event)
    if event == "PLAYER_LOGIN" then
        AF:UnregisterEvent("PLAYER_LOGIN", AF_GROUP_UPDATE)
    end

    wipe(nameToToken)


    if IsInRaid() then
        groupType = "raid"
        groupPermission = (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")) and "raid" or false
        markerPermission = groupPermission
    elseif IsInGroup() then
        groupType = "party"
        groupPermission = UnitIsGroupLeader("player") and "party" or false
        markerPermission = "party"
    else
        groupType = "solo"
        groupPermission = false
        markerPermission = "solo"
    end

    groupSize = GetNumGroupMembers()

    for unit in IterateGroupPlayers() do
        local name = GetUnitName(unit, true)
        if not issecretvalue(name) and name then
            nameToToken[name] = unit
            if not name:match(".+-.+") then
                nameToToken[name .. "-" .. AF.player.normalizedRealm] = unit
            end
        end
    end

    if groupSize ~= lastGroupSize then
        AF.Fire("AF_GROUP_SIZE_CHANGED", groupSize, lastGroupSize)
    end

    if groupType ~= lastGroupType then
        AF.Fire("AF_GROUP_TYPE_CHANGED", groupType, lastGroupType)
    end

    if groupPermission ~= lastGroupPermission then
        AF.Fire("AF_GROUP_PERMISSION_CHANGED", groupPermission, lastGroupPermission)
    end

    if markerPermission ~= lastMarkerPermission then
        AF.Fire("AF_MARKER_PERMISSION_CHANGED", markerPermission, lastMarkerPermission)
    end

    AF.Fire("AF_GROUP_UPDATE", groupType, groupSize)

    lastGroupType = groupType
    lastGroupSize = groupSize
    lastGroupPermission = groupPermission
    lastMarkerPermission = markerPermission
end
AF:RegisterEvent("GROUP_ROSTER_UPDATE", AF.GetDelayedInvoker(1, AF_GROUP_UPDATE))
AF:RegisterEvent("PLAYER_LOGIN", AF_GROUP_UPDATE)

function AF.UnitTokenFromName(name)
    return name and nameToToken[name]
end