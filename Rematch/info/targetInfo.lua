local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.targetInfo = {}
local targetIndexes = {}
local targetNameCache = {}
local targetsToCache = {}
local reusedPets = {}
local targetHistory = {}
local targetHistoryLookup = {}
local wildPets = {}
local testModel = CreateFrame("PlayerModel")
testModel:Hide()
rematch.targetInfo.recentTarget = nil
rematch.targetInfo.currentTarget = nil
rematch.events:Register(rematch.targetInfo,"PLAYER_LOGIN",function(self)

    for index,info in ipairs(rematch.targetData.notableTargets) do
        targetIndexes[info[2]] = index
    end

    if UnitExists("target") then
        self:PLAYER_TARGET_CHANGED()
    end
end)

local function cleanupTargetHistory()
    wipe(targetHistoryLookup)

    for i=#targetHistory,1,-1 do
        local npcID = targetHistory[i]

        if targetHistoryLookup[npcID] then
            tremove(targetHistory,i)
        else
            targetHistoryLookup[npcID] = true
        end
    end

    for i=1,(#targetHistory-C.TARGET_HISTORY_SIZE) do
        tremove(targetHistory,1)
    end
end

function rematch.targetInfo:PLAYER_TARGET_CHANGED()

    if UnitExists("target") then
        local npcID = rematch.targetInfo:GetUnitNpcID("target")

        if npcID then
            self.recentTarget = npcID
            rematch.loadedTargetPanel.teamMode = C.ENEMY_TEAM
            tinsert(targetHistory,npcID)
            rematch.timer:Start(30,cleanupTargetHistory)

            if not wildPets[npcID] and UnitIsWildBattlePet("target") then
                wildPets[npcID] = UnitBattlePetSpeciesID("target")
            end
        end

        self.currentTarget = npcID
    else
        self.currentTarget = nil
    end

    rematch.events:Fire("REMATCH_TARGET_CHANGED")
end

rematch.events:Register(rematch.targetInfo,"PLAYER_TARGET_CHANGED",rematch.targetInfo.PLAYER_TARGET_CHANGED)

function rematch.targetInfo:SetRecentTarget(npcID)

    if not npcID then
        self.recentTarget = nil
    else
        if type(npcID)=="string" then
            npcID = rematch.targetInfo:GetNpcID(npcID)
        end

        if type(npcID)=="number" then
            self.recentTarget = npcID
            tinsert(targetHistory,npcID)
        end
    end
end

function rematch.targetInfo:GetTargetHistory()
    cleanupTargetHistory()

    return targetHistory
end

function rematch.targetInfo:GetUnitNpcID(unit)

	if UnitExists(unit) then
        local guid = UnitGUID(unit) or ""

        if not issecretvalue(guid) then
            local npcID = tonumber((UnitGUID(unit) or ""):match(".-%-%d+%-%d+%-%d+%-%d+%-(%d+)"))

            if npcID and npcID~=0 then
                if rematch.targetData.redirects[npcID] then
                    return rematch.targetData.redirects[npcID]
                else
                    return npcID
                end
            end
        end
	end
end

function rematch.targetInfo:GetNpcName(npcID,noDisplay)

    if type(npcID)=="string" then
        npcID = tonumber(npcID:match("target:(%d+)"))
    end

    local subname = ""

    if rematch.targetData.subnames[npcID] then
        subname = format(" (%s)",rematch.targetData.subnames[npcID])
    end

    if type(npcID)~="number" then
        return L["No Target"]
    elseif targetNameCache[npcID] then
        return targetNameCache[npcID]..subname
    else
        local tooltip = RematchTooltipScan or CreateFrame("GameTooltip","RematchTooltipScan",nil,"GameTooltipTemplate")
        tooltip:SetOwner(UIParent,"ANCHOR_NONE")
        tooltip:SetHyperlink(format("unit:Creature-0-0-0-0-%d-0000000000",npcID))

        if tooltip:NumLines()>0 then
            local name = RematchTooltipScanTextLeft1:GetText()

            if name and name:len()>0 then
                targetNameCache[npcID] = name
                targetsToCache[npcID] = nil

                return name..subname
            end
        end

        if not targetsToCache[npcID] then
            targetsToCache[npcID] = GetTime()
        end

        if GetTime()-targetsToCache[npcID] < C.CACHE_TIMEOUT then
            if not noDisplay then
                rematch.timer:Start(C.CACHE_WAIT,rematch.frame.Update)
            end

            return C.CACHE_RETRIEVING
        else
            local name = format(L["%s (npc id %d)"],UNKNOWN,npcID)
            targetNameCache[npcID] = name
            targetsToCache[npcID] = nil

            return name..subname
        end
    end
end

function rematch.targetInfo:GetNpcDisplayID(npcID)

    if type(npcID)=="number" then
        testModel:SetCreature(npcID)

        return testModel:GetDisplayInfo()
    end
end

function rematch.targetInfo:AllTargets()
    local i = 0

    return function()
        local targetData = rematch.targetData.notableTargets
        i = i + 1

        if i <= #targetData then
            return targetData[i][2]
        end
    end
end

function rematch.targetInfo:IsNotable(npcID)
    return rematch.targetInfo:GetNpcInfo(npcID) and true
end

function rematch.targetInfo:IsWildPet(npcID)
    return wildPets[npcID] and true or false
end

function rematch.targetInfo:GetNpcInfo(npcID)

    if type(npcID)=="string" then
        npcID = tonumber(npcID:match("target:(%d+)"))
    end

    if not npcID then
        return
    end

    if rematch.targetData.redirects[npcID] then
        npcID = rematch.targetData.redirects[npcID]
    end

    if targetIndexes[npcID] then
        local info = rematch.targetData.notableTargets[targetIndexes[npcID]]

        return "header:"..info[1],info[3],info[4],info[5]
    end
end

function rematch.targetInfo:GetNpcID(targetID)
    return type(targetID)=="string" and tonumber(targetID:match("target:(.+)")) or targetID
end

function rematch.targetInfo:GetNpcPets(npcID,numSlots)

    if type(npcID)=="string" then
        npcID = tonumber(npcID:match("target:(%d+)"))
    end

    if not npcID then
        return
    end

    if rematch.targetData.redirects[npcID] then
        npcID = rematch.targetData.redirects[npcID]
    end

    wipe(reusedPets)

    if targetIndexes[npcID] then
        local info = rematch.targetData.notableTargets[targetIndexes[npcID]]

        for i=6,8 do
            if info[i] then
                tinsert(reusedPets,info[i])
            end
        end
    elseif wildPets[npcID] then
        tinsert(reusedPets,wildPets[npcID])
    else
        tinsert(reusedPets,"unnotable:"..npcID)
    end

    if numSlots then
        for i=#reusedPets+1,(numSlots or 3) do
            tinsert(reusedPets,1,"empty")
        end
    end

    return reusedPets
end

function rematch.targetInfo:GetNumPets(npcID)

    if type(npcID)=="string" then
        npcID = tonumber(npcID:match("target:(%d+)"))
    end

    if not npcID then
        return 0
    end

    if rematch.targetData.redirects[npcID] then
        npcID = rematch.targetData.redirects[npcID]
    end

    if targetIndexes[npcID] then
        return #rematch.targetData.notableTargets[targetIndexes[npcID]]-5
    elseif wildPets[npcID] then
        return 1
    else
        return 0
    end
end

function rematch.targetInfo:GetHeaderID(npcID)
    return rematch.targetInfo:GetNpcInfo(npcID)
end

function rematch.targetInfo:GetHeaderName(headerID)
    local name = headerID:match("header:(.+)")
    local mapID = tonumber(name)

    if mapID then
        local mapInfo = C_Map.GetMapInfo(mapID)

        return mapInfo and mapInfo.name or UNKNOWN
    else
        return L[name]
    end
end

function rematch.targetInfo:GetHeaderExpansionID(headerID)
    return headerID and rematch.targetData.headerExpansions[headerID]
end

function rematch.targetInfo:GetExpansionName(npcID)
    local _,_,expansionID = rematch.targetInfo:GetNpcInfo(npcID)

    return _G["EXPANSION_NAME"..expansionID]
end

function rematch.targetInfo:GetQuestName(npcID)
    local _,_,_,questID = rematch.targetInfo:GetNpcInfo(npcID)

    if questID then
        local name = C_TaskQuest.GetQuestInfoByQuestID(questID) or C_QuestLog.GetTitleForQuestID(questID)

        return name
    end
end

function rematch.targetInfo:GetExpansionID(npcID)
    local _,_,expansionID = rematch.targetInfo:GetNpcInfo(npcID)

    return expansionID
end

local exploredIDs = {}

local function exploreMapID(mapID)
    local mapInfo = C_Map.GetMapInfo(mapID)

    if mapInfo and mapInfo.name and mapID~=946 and mapID~=947 then
        local prefix = #exploredIDs>0 and "\124cffa0a0a0" or ""
        tinsert(exploredIDs,prefix..mapInfo.name)
        exploreMapID(mapInfo.parentMapID)
    end
end

function rematch.targetInfo:GetLocations(npcID)
    local _,mapID = rematch.targetInfo:GetNpcInfo(npcID)
    wipe(exploredIDs)
    exploreMapID(mapID)

    if #exploredIDs>0 then
        return table.concat(exploredIDs,"\n")
    else
        return UNKNOWN
    end
end
