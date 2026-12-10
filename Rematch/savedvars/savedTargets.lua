local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.savedTargets = {}
Rematch5SavedTargets = {}

function rematch.savedTargets:AllTargets()
    return next, Rematch5SavedTargets, nil
end

local targetsInTeams = {}

function rematch.savedTargets:Update()

    for targetID,teams in pairs(targetsInTeams) do
        wipe(targetsInTeams[targetID])
    end

    for teamID,team in rematch.savedTeams:AllTeams() do
        if team.targets then
            for _,targetID in ipairs(team.targets) do
                if not targetsInTeams[targetID] then
                    targetsInTeams[targetID] = {}
                end

                targetsInTeams[targetID][teamID] = true
            end
        end
    end

    for targetID in pairs(targetsInTeams) do
        if not next(targetsInTeams[targetID]) then
            targetsInTeams[targetID] = nil
            rematch.savedTargets[targetID] = nil
        end
    end

    for targetID,teams in rematch.savedTargets:AllTargets() do
        for i=#teams,1,-1 do
            if not targetsInTeams[targetID] or not targetsInTeams[targetID][teams[i]] then
                tremove(teams,i)
            end
        end

        if #teams==0 then
            rematch.savedTargets[targetID] = nil
        end
    end

    for targetID in pairs(targetsInTeams) do
        if not rematch.savedTargets[targetID] then
            rematch.savedTargets[targetID] = {}
        end

        for teamID in pairs(targetsInTeams[targetID]) do
            rematch.utils:TableInsertDistinct(rematch.savedTargets[targetID],teamID)
        end
    end
end

function rematch.savedTargets:Set(targetID,newTeams)

    if type(targetID)=="string" then
        targetID = rematch.targetInfo:GetNpcID(targetID)
    end

    local oldTeams = rematch.savedTargets[targetID] or {}

    for _,teamID in ipairs(oldTeams) do
        if not tContains(newTeams,targetID) then
            local team = rematch.savedTeams[teamID]

            if team and team.targets then
                rematch.utils:TableRemoveByValue(team.targets,targetID)
            end

            if #team.targets==0 then
                team.targets = nil
            end
        end
    end

    for _,teamID in ipairs(newTeams) do
        if not tContains(oldTeams,targetID) then
            local team = rematch.savedTeams[teamID]

            if team then
                if not team.targets then
                    team.targets = {}
                end

                tinsert(team.targets,targetID)
            end
        end
    end

    if #newTeams==0 then
        Rematch5SavedTargets[targetID] = nil
    else
        if not Rematch5SavedTargets[targetID] then
            Rematch5SavedTargets[targetID] = {}
        end

        wipe(Rematch5SavedTargets[targetID])

        for _,teamID in ipairs(newTeams) do
            tinsert(Rematch5SavedTargets[targetID],teamID)
        end
    end

    rematch.savedTeams:TeamsChanged()
end

function rematch.savedTargets:GetTeams(targetID)

    if type(targetID)=="string" then
        targetID = rematch.targetInfo:GetNpcID(targetID)
    end

    local teams = targetID and Rematch5SavedTargets[targetID]

    if not teams then
        return nil
    elseif (#teams==1 or not settings.InteractPreferUninjured) and teams[1] and rematch.savedTeams[teams[1]] then
        return teams,1
    else
        local validIndex

        for i=1,#teams do
            local team = rematch.savedTeams[teams[i]]

            if team then
                local anyInjured = false

                for j=1,3 do
                    anyInjured = anyInjured or rematch.petInfo:Fetch(team.pets[j]).isInjured
                end

                if not validIndex then
                    validIndex = i
                end

                if not anyInjured then
                    return teams,i
                end
            end
        end

        if validIndex then
            return teams,validIndex
        else
            return nil
        end
    end
end

local function getter(self,targetID)

    if type(targetID)=="string" then
        local npcID = tonumber(targetID:match("target:(.+)"))

        if npcID then
            targetID = npcID
        end
    end

    if Rematch5SavedTargets[targetID] then
        return Rematch5SavedTargets[targetID]
    else
        return rawget(self,targetID)
    end
end

local function setter(self,targetID,value)

    if not value or (type(value)=="table" and not next(value)) then
        Rematch5SavedTargets[targetID] = value
    end
end

rematch.savedTargets = setmetatable(rematch.savedTargets,{__index = getter, __newindex = setter})
