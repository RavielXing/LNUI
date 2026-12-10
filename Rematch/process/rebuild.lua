local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.rebuild = {}
rematch.rebuild.petInfo = rematch.petInfo:Create()
local rebuildQueue = {}
local excludePetIDs = {}

local function rebuildTeamID(teamID)
    local teamChanged = false
    local team = rematch.savedTeams[teamID]

    if not team then
        return
    end

    wipe(excludePetIDs)

    for i=1,3 do
        local petID = team.pets[i]

        if petID then
            excludePetIDs[petID] = true
        end
    end

    for i=1,3 do
        local petID = team.pets[i]
        local petInfo = rematch.rebuild.petInfo:Fetch(petID)

        if team.tags[i] and ((petInfo.idType=="species" and petInfo.count>0) or (petInfo.idType=="pet" and not petInfo.isValid)) then
            local newPetID = rematch.petTags:FindPetID(team.tags[i],excludePetIDs)

            if newPetID then
                team.pets[i] = newPetID
                excludePetIDs[newPetID] = true
            else
                local speciesID = rematch.petTags:GetSpecies(team.tags[i])

                if speciesID then
                    team.tags[i] = speciesID
                else
                    team.pets[i] = nil
                end
            end

            teamChanged = true
        end
    end

    if teamChanged then
        rematch.savedTeams:TeamsChanged()
    end
end

local function rebuildAllTeams()

    for teamID in pairs(rebuildQueue) do
        rebuildTeamID(teamID)
    end

    wipe(rebuildQueue)
end

local function rebuildTeam(teamID,now)

    if now then
        rebuildTeamID(teamID)
    else
        rebuildQueue[teamID] = teamID
        rematch.timer:Start(0,rebuildAllTeams)
    end
end

function rematch.rebuild:ValidateTeamID(teamID,now)
    local team = teamID and rematch.savedTeams[teamID]

    if not team then
        return false
    end

    for i=1,3 do
        local petID = team.pets[i]
        local petInfo = rematch.rebuild.petInfo:Fetch(petID)

        if petInfo.idType=="species" then
            if petInfo.count>0 then
                rebuildTeam(teamID,now)

                return false
            end
        elseif petInfo.idType=="pet" and not petInfo.isValid then
            rebuildTeam(teamID,now)

            return false
        end
    end

    return true
end
