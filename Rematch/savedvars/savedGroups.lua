local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.savedGroups = {}
Rematch5SavedGroups = {}

local function getNewUniqueGroupID()
    local groupID = 1

    while rematch.savedGroups["group:"..groupID] do
        groupID = groupID + 1
    end

    return "group:"..groupID
end

local function getter(self,groupID)

    if groupID then
        return Rematch5SavedGroups[groupID]
    end
end

local function setter(self,groupID,value)

    if groupID=="group:favorites" or groupID=="group:none" then
    elseif groupID and type(value)=="nil" then
        Rematch5SavedGroups[groupID] = nil
    elseif groupID and type(groupID)=="string" and type(value)=="table" and value.groupID==groupID then
        Rematch5SavedGroups[groupID] = CopyTable(value)
    end
end

local function teamAlphaSort(e1,e2)

    if e1 and not e2 then
        return true
    elseif not e1 and e2 then
        return false
    end

    local team1 = rematch.savedTeams[e1]
    local team2 = rematch.savedTeams[e2]

    if team1 and not team2 then
        return true
    elseif not team1 and team2 then
        return false
    end

    local favorite1 = team1.favorite
    local favorite2 = team2.favorite

    if favorite1 and not favorite2 then
        return true
    elseif not favorite1 and favorite2 then
        return false
    end

    local name1 = (team1.name or ""):lower()
    local name2 = (team2.name or ""):lower()

    if name1~=name2 then
        return name1<name2
    else
        return e1<e2
    end
end

local function teamWinSort(e1,e2)

    if e1 and not e2 then
        return true
    elseif not e1 and e2 then
        return false
    end

    local team1 = rematch.savedTeams[e1]
    local team2 = rematch.savedTeams[e2]

    if team1 and not team2 then
        return true
    elseif not team1 and team2 then
        return false
    end

    local favorite1 = team1.favorite
    local favorite2 = team2.favorite

    if favorite1 and not favorite2 then
        return true
    elseif not favorite1 and favorite2 then
        return false
    elseif team1.winrecord and not team2.winrecord then
        return true
    elseif not team1.winrecord and team2.winrecord then
        return false
    elseif team1.winrecord and team2.winrecord then
        local wins1 = team1.winrecord.wins or 0
        local wins2 = team2.winrecord.wins or 0

        if settings.AlternateWinRecord then
            if wins1~=wins2 then
                return wins1>wins2
            end
        else
            local percent1 = wins1/team1.winrecord.battles
            local percent2 = wins2/team2.winrecord.battles

            if percent1~=percent2 then
                return percent1>percent2
            end
        end
    end

    if team1.name~=team2.name then
        return team1.name<team2.name
    else
        return e1<e2
    end
end

function rematch.savedGroups:AllGroups()
    return next, Rematch5SavedGroups, nil
end

function rematch.savedGroups:Create(name)
    name = name:trim()
    assert(type(name)=="string" and name:len()>0,"Created group must have a name.")
    local groupID = getNewUniqueGroupID()
    local group = {name=name, groupID=groupID, teams={}, sortMode=C.GROUP_SORT_ALPHA, isExpanded=true}
    rematch.savedGroups[groupID] = group
    tinsert(settings.GroupOrder,groupID)

    return rematch.savedGroups[groupID]
end

function rematch.savedGroups:Delete(groupID,andTeams)

    if groupID and groupID~="group:favorites" and groupID~="group:none" then
        for teamID,team in rematch.savedTeams:AllTeams() do
            if team.groupID==groupID then
                if andTeams then
                    rematch.savedTeams[teamID] = nil
                else
                    team.groupID = C.UNGROUPED_TEAMS_GROUPID
                end
            end
        end

        rematch.utils:TableRemoveByValue(settings.GroupOrder,groupID)
        rematch.savedGroups[groupID] = nil
        rematch.savedTeams:TeamsChanged()
    end
end

function rematch.savedGroups:GetGroupIDByName(name)

    for groupID,group in rematch.savedGroups:AllGroups() do
        if name:lower()==group.name:lower() then
            return groupID
        end
    end
end

function rematch.savedGroups:Validate()
    local savedvar = Rematch5SavedGroups

    if type(savedvar)~="table" then
        Rematch5SavedGroups = {}
        savedvar = Rematch5SavedGroups
    end

    local group = savedvar["group:favorites"]

    if not group or group.groupID~="group:favorites" or group.name~=L["Favorite Teams"] then
        savedvar["group:favorites"] = {groupID="group:favorites", name=L["Favorite Teams"], teams={}, icon="Interface\\Icons\\ACHIEVEMENT_GUILDPERK_MRPOPULARITY_RANK2", sortMode=C.GROUP_SORT_ALPHA, isExpanded=true, meta=true}
    end

    local group = savedvar["group:none"]

    if not group or group.groupID~="group:none" then
        savedvar["group:none"] = {groupID="group:none", name=L["Ungrouped Teams"], teams={}, icon="Interface\\Icons\\INV_Pet_BattlePetTraining", sortMode=C.GROUP_SORT_ALPHA, isExpanded=true, meta=true}
    end

    if type(settings.GroupOrder)~="table" then
        settings.GroupOrder = {}
    end

    if not tContains(settings.GroupOrder,"group:favorites") then
        tinsert(settings.GroupOrder,1,"group:favorites")
    end

    if not tContains(settings.GroupOrder,"group:none") then
        tinsert(settings.GroupOrder,2,"group:none")
    end
end

local teamsInGroups = {}

function rematch.savedGroups:Update()

    for groupID,group in rematch.savedGroups:AllGroups() do
        if not teamsInGroups[groupID] then
            teamsInGroups[groupID] = {}
        else
            wipe(teamsInGroups[groupID])
        end

        if not group.teams then
            group.teams = {}
        end

        for _,teamID in ipairs(group.teams) do
            teamsInGroups[groupID][teamID] = true
        end
    end

    for teamID,team in rematch.savedTeams:AllTeams() do
        local groupID = team.groupID

        if not groupID or not rematch.savedGroups[groupID] then
            team.groupID = "group:none"
            groupID = "group:none"
        end

        if not teamsInGroups[groupID][teamID] then
            tinsert(rematch.savedGroups[groupID].teams,teamID)
            teamsInGroups[groupID][teamID] = true
        end
    end

    for groupID,group in rematch.savedGroups:AllGroups() do
        for i=#group.teams,1,-1 do
            local team = rematch.savedTeams[group.teams[i]]

            if not team or team.groupID~=groupID then
                tremove(group.teams,i)
            end
        end
    end

    for groupID,group in rematch.savedGroups:AllGroups() do
        rematch.savedGroups:Sort(groupID)
    end

    local numShownTabs = 0

    for _,groupID in ipairs(settings.GroupOrder) do
        local group = rematch.savedGroups[groupID]

        if group then
            if group.showTab and numShownTabs < C.MAX_TEAM_TABS then
                numShownTabs = numShownTabs + 1
            elseif group.showTab then
                group.showTab = nil
            end
        end
    end
end

function rematch.savedGroups:Sort(groupID)
    local group = groupID and rematch.savedGroups[groupID]

    if group then
        if group.sortMode==C.GROUP_SORT_ALPHA then
            table.sort(group.teams,teamAlphaSort)
        elseif group.sortMode==C.GROUP_SORT_WINS then
            table.sort(group.teams,teamWinSort)
        elseif group.sortMode==C.GROUP_SORT_CUSTOM then
        end
    end
end

function rematch.savedGroups:GetNumTeamTabs()
    local count = 0

    for groupID,group in self:AllGroups() do
        if group.showTab then
            count = count + 1
        end
    end

    return count
end

function rematch.savedGroups:Wipe()
    Rematch5SavedGroups = {}
    wipe(settings.GroupOrder)
    wipe(settings.ExpandedGroups)
    rematch.savedGroups:Validate()
    rematch.savedTeams:TeamsChanged()
end

setmetatable(rematch.savedGroups,{__index=getter,__newindex=setter})
rematch.events:Register(rematch.savedGroups,"PLAYER_LOGIN",function(self)
    rematch.savedGroups:Validate()
end)
