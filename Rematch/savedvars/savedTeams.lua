local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.savedTeams = {}


Rematch5SavedTeams = {} 

local metaTeams = {
    empty = {teamID="empty",name="",pets={},tags={}}, 
    sideline = {teamID="sideline",name="",pets={},tags={}}, 
    loadonly = {teamID="loadonly",name=BATTLE_PET_SLOTS,pets={},tags={}}, 
    temporary = {teamID="temporary",name="",pets={},tags={}}, 
    original = {teamID="original",name="",pets={},tags={}}, 
    counter = {teamID="counter",name=C.COUNTER_TEAM_NAME,pets={},tags={}}, 
}

local numPetsByTeamID = {}
local teamIDsByName = {}
local numTeams = 0

dispatch = {}


local function validateTeamStructure(team)
    if not team or type(team)~="table" then 
        return false
    elseif not team.teamID then 
        return false
    elseif not team.name then 
        return false
    elseif type(team.pets)~="table" then 
        return false
    elseif type(team.tags)~="table" then 
        return false
    end
    return true 
end

local function copyTeam(source,dest)
    assert(type(dest)=="table" and dest.teamID,"Attempt to copy to a malformed team: "..(source.teamID or "nil").." to "..(type(dest)=="table" and "nil" or "non-tabnle"))
    assert(validateTeamStructure(source),"Attempt to copy from a malformed team: "..(source.teamID or "nil").." to "..(dest.teamID or "nil"))
    source.name = source.name:trim()
    for k,v in pairs(dest) do
        if k=="teamID" then
        elseif k=="pets" or k=="tags" then
            wipe(v) 
        else
            dest[k] = nil 
        end
    end
    for k,v in pairs(source) do
        if k=="teamID" then
        elseif type(v)=="table" then 
            dest[k] = CopyTable(v)
        else
            dest[k] = v
        end
    end
    if not dest.groupID and not metaTeams[dest.teamID] then
        dest.groupID = "group:none"
    end
end

local function getNewUniqueTeamID()
    local teamID = 1
    while Rematch5SavedTeams["team:"..teamID] do
        teamID = teamID + 1
    end
    return "team:"..teamID
end

local function getter(self,key)
    if metaTeams[key] then
        return metaTeams[key]
    else 
        return Rematch5SavedTeams[key] 
    end
end

local function setter(self,key,value)
    if key=="empty" then
        return 
    elseif value==nil then 
        if metaTeams[key] then 
            copyTeam(metaTeams.empty,metaTeams[key])
        else 
            Rematch5SavedTeams[key] = nil
            tinsert(dispatch,{"REMATCH_TEAM_DELETED",key})
            rematch.savedTeams:TeamsChanged()
        end
    elseif validateTeamStructure(value) then 
        value.name = value.name:trim()
        if metaTeams[key] then 
            copyTeam(value,metaTeams[key])
        elseif Rematch5SavedTeams[key] then 
            copyTeam(value,Rematch5SavedTeams[key])
            tinsert(dispatch,{"REMATCH_TEAM_UPDATED",key})
            rematch.savedTeams:TeamsChanged()
        end
    end
end

local function updatePets()
    local pets = numPetsByTeamID
    wipe(pets)
    numTeams = 0
    for teamID,team in rematch.savedTeams:AllTeams() do
        numTeams = numTeams + 1
        for i=1,3 do
            local petID = team.pets[i]
            if petID then
                if type(petID)=="number" and ((i==2 and petID==team.pets[1]) or (i==3 and (petID==team.pets[1] or petID==team.pets[2]))) then
                elseif not pets[petID] then
                    pets[petID] = 1 
                else
                    pets[petID] = pets[petID] + 1 
                end
            end
        end
    end
end

local function updateNames()
    wipe(teamIDsByName)
    for teamID,team in rematch.savedTeams:AllTeams() do
        teamIDsByName[team.name:lower()] = teamID
    end
end

local function afterTeamsChanged()
    rematch.savedTargets:Update() 
    rematch.savedGroups:Update() 
    updatePets()
    updateNames()
    if #dispatch>0 then
        for _,info in ipairs(dispatch) do
            rematch.events:Fire(info[1],info[2],info[3],info[4])
        end
        wipe(dispatch)
    end
    rematch.events:Fire("REMATCH_TEAMS_CHANGED")
    if rematch.frame:IsVisible() then
        rematch.frame:Update()
    end
end


function rematch.savedTeams:AllTeams()
    return next, Rematch5SavedTeams, nil
end

function rematch.savedTeams:Reset(teamID)
    assert(metaTeams[teamID],"Reset must be a named metaTeam such as \"sideline\" or \"temporary\"")
    copyTeam(metaTeams.empty,metaTeams[teamID])
end

function rematch.savedTeams:Create()
    local sideline = metaTeams.sideline
    assert(sideline,"Sideline team is malformed. Can't create a new team.")
    if not sideline.name or sideline.name:len()==0 then
        sideline.name = L["New Team"]
    end
    local team = CopyTable(sideline)
    team.name = rematch.savedTeams:GetUniqueName(team.name:trim())
    team.teamID = getNewUniqueTeamID()
    if not team.groupID then
        team.groupID = "group:none"
    end
    Rematch5SavedTeams[team.teamID] = team
    tinsert(dispatch,{"REMATCH_TEAM_CREATED",team.teamID})
    rematch.savedTeams:TeamsChanged()
    return team
end

function rematch.savedTeams:DeleteTeam(teamID)
    if teamID and rematch.savedTeams[teamID] then
        rematch.savedTeams[teamID] = nil
        rematch.savedTeams:TeamsChanged()
    end
end

function rematch.savedTeams:MoveTeam(teamID,groupID)
    local moved = false
    if rematch.savedTeams:IsUserTeam(teamID) and groupID and rematch.savedGroups[groupID] then
        local team = rematch.savedTeams[teamID]
        if groupID=="group:favorites" and groupID~=team.groupID then 
            team.homeID = team.groupID
            team.favorite = true
            team.groupID = groupID
            moved = true
        elseif team.groupID=="group:favorites" and groupID~=team.groupID then 
            team.homeID = nil
            team.favorite = nil
            team.groupID = groupID
            moved = true
        end
    end
    if moved then 
        rematch.savedTeams:TeamsChanged()
    end
    return moved
end

function rematch.savedTeams:GetUniqueName(name)
    updateNames()
    name = (name or L["New Team"]):trim()
    if not teamIDsByName[tostring(name):lower()] then
        return name 
    end
    name = name:trim():gsub(" %(%d+%)$","") 
    local num = 1 
    local newName
    repeat
        num = num + 1
        newName = format("%s (%d)",name,num)
    until newName and not teamIDsByName[newName:lower()]
    return newName
end

function rematch.savedTeams:GetNumTeamsWithPet(petID)
    return petID and numPetsByTeamID[petID] or 0
end

function rematch.savedTeams:GetTeamIDByName(name)
    return name and teamIDsByName[name:lower()]
end

function rematch.savedTeams:IsUserTeam(teamID)
    return (teamID and not metaTeams[teamID] and rematch.savedTeams[teamID]) and true or false
end

function rematch.savedTeams:GetNumTeams()
    return numTeams
end

function rematch.savedTeams:Wipe()
    Rematch5SavedTeams = {}
    tinsert(dispatch,{"REMATCH_TEAMS_WIPED"})
    rematch.savedTeams:TeamsChanged()
end

function rematch.savedTeams:TeamsChanged(now)
    if now then
        afterTeamsChanged() 
    else
        rematch.timer:Start(0,afterTeamsChanged)
    end
end

setmetatable(rematch.savedTeams,{__index=getter,__newindex=setter})

rematch.events:Register(rematch.savedTeams,"REMATCH_PETS_LOADED",function()
    tinsert(dispatch,{"REMATCH_TEAMS_READY"})
    rematch.savedTeams:TeamsChanged()
end)
