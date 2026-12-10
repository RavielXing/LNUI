local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.teamStrings = {}

function rematch.teamStrings:ExportPreferences(preferences)

    if type(preferences)=="table" and settings.ExportIncludePreferences then
        return format("P:%s:%s:%s:%s:%s:%s:",preferences.minHP or "",preferences.allowMM and "1" or "",preferences.expectedDD or "",preferences.maxHP or "",preferences.minXP or "",preferences.maxXP or "")
    else
        return ""
    end
end

function rematch.teamStrings:ExportTeam(teamID)
    local team = teamID and rematch.savedTeams[teamID]

    if not team then
        return
    end

    local npcIDs = ""

    if team.targets then
        local targets = {}

        for _,npcID in ipairs(team.targets) do
            tinsert(targets,rematch.utils:ToBase32(npcID))
        end

        npcIDs = table.concat(targets,",")
    end

    local result = format("%s:%s:%s:%s:%s:",team.name,npcIDs,team.tags[1] or "",team.tags[2] or "",team.tags[3] or "")
    result = result..rematch.teamStrings:ExportPreferences(rematch.preferences:GetTeamPreferences(teamID))

    if team.notes and team.notes:trim():len()>0 and settings.ExportIncludeNotes then
        result = result..format("N:%s",team.notes:trim():gsub("\n","\\n"))
    end

    return result
end

function rematch.teamStrings:ExportPlainTextTeam(teamID)
    local team = teamID and rematch.savedTeams[teamID]

    if not team then
        return
    end

    local result = team.name.."\n"

    if team.targets then
        local targets = {}

        for _,npcID in ipairs(team.targets) do
            local name = rematch.targetInfo:GetNpcName(npcID)

            if name and name~=team.name and name~=C.CACHE_RETRIEVING then
                tinsert(targets,name)
            end
        end

        if #targets>0 then
            result = result.."("..table.concat(targets,", ")..")\n"
        end
    end

    result = result..string.rep("-",team.name:len()).."\n"

    for i=1,3 do
        local petID = team.pets[i]
        local petTag = team.tags[i]
        local petInfo = rematch.petInfo:Fetch(petID)
        local name = petInfo.speciesName or petInfo.name or UNKNOWN
        local abilities = petTag and petTag:match("^([012][012][012])")

        if abilities and abilities~="000" then
            name = name.." ("

            for j=1,3 do
                local ability = string.sub(abilities,j,j)
                name = name..(ability=="0" and L["any"] or ability)..(j<3 and "," or "")
            end

            name = name..")"
        end

        result = result..name.."\n"
    end

    local preferences = type(team.preferences)=="table" and team.preferences

    if settings.ExportIncludePreferences and preferences and rematch.utils:GetSize(preferences)>0 then
        result = result..string.rep("-",team.name:len()).."\n".."Leveling preferences: "
        local list = {}

        if preferences.minHP then
            tinsert(list,format(L["at least %d health"],preferences.minHP))
        end

        if preferences.allowMM then
            tinsert(list,L["allow low-level Magic or Mechanical pets"])
        end

        if preferences.expectedDD then
            tinsert(list,format(L["expect %s damage"],_G["BATTLE_PET_NAME_"..preferences.expectedDD] or UNKNOWN))
        end

        if preferences.maxHP then
            tinsert(list,format(L["at most %d health"],preferences.maxHP))
        end

        if preferences.minXP then
            tinsert(list,format(L["at least level %.f"],preferences.minXP))
        end

        if preferences.maxXP then
            tinsert(list,format(L["at most level %.f"],preferences.maxXP))
        end

        if #list>0 then
            result = result..table.concat(list,", ").."\n"
        end
    end

    if settings.ExportIncludeNotes and team.notes then
        result = result..string.rep("-",team.name:len()).."\n"..team.notes
    end

    return result:trim()
end

function rematch.teamStrings:ExportHeader(groupID)
    local group = groupID and rematch.savedGroups[groupID]

    if group and group.name then
        return format("__ %s:%s:%s:%s:%s:%s __",
            group.name:trim(),
            group.sortMode or "",
            rematch.utils:ToBase32(type(group.icon)=="number" and group.icon or GetFileIDFromPath(group.icon or "")) or "",
            group.color or "",
            group.showTab and "1" or "",
            rematch.teamStrings:ExportPreferences(group.preferences)
        )
    end
end

function rematch.teamStrings:ExportGroup(groupID)
    local results = {}
    local header = rematch.teamStrings:ExportHeader(groupID)

    if header then
        tinsert(results,header)
        tinsert(results,"")

        for _,teamID in ipairs(rematch.savedGroups[groupID].teams) do
            local team = rematch.teamStrings:ExportTeam(teamID)

            if team then
                tinsert(results,team)
            end
        end
    end

    return results
end

function rematch.teamStrings:ExportAll()
    local results = {}

    for _,groupID in ipairs(settings.GroupOrder) do
        for _,teamString in pairs(rematch.teamStrings:ExportGroup(groupID)) do
            tinsert(results,teamString)
        end

        tinsert(results,"")
    end

    if #results>1 then
        tremove(results,#results)
    end

    return results
end

function rematch.teamStrings:AnalyzeImport(import)
    local numGroups = 0
    local numTeams = 0
    local numConflicts = 0
    local numBad = 0
    local foundFirst

    for line in ((import or "").."\n"):gmatch("(.-)\n") do
        local test = line:trim()
        local groupName = test:match("^__ (.-):*.* __$")

        if groupName then
            numGroups = numGroups + 1
            local existingGroupID = rematch.savedGroups:GetGroupIDByName(groupName)

            if existingGroupID and existingGroupID~="group:favorites" and existingGroupID~="group:none" then
                numConflicts = numConflicts + 1
            end

            if not foundFirst then
                foundFirst = "group"
            end
        else
            local teamName = test:match("^([^\n]-):[%w,]*:%w*:%w*:%w*:")

            if teamName then
                numTeams = numTeams + 1

                if rematch.savedTeams:GetTeamIDByName(teamName) then
                    numConflicts = numConflicts + 1
                end

                if not foundFirst then
                    foundFirst = "team"
                end
            elseif test:len()>0 then
                numBad = numBad + 1
            end
        end
    end

    if foundFirst=="team" then
        numGroups = 0
    end

    return numGroups,numTeams,numConflicts,numBad
end

function rematch.teamStrings:LoadOnly(import)

    if type(import)~="string" then
        return
    end

    local numGroups,numTeams = self:AnalyzeImport(import)

    if not numGroups or (numGroups>0 and numTeams~=1) then
        return
    end

    self:ImportTeam(import:trim(),"group:none",true)
    rematch.loadTeam:LoadTeamID("loadonly")
end

function rematch.teamStrings:Import(import)

    if type(import)~="string" then
        return
    end

    local numGroups,numTeams = self:AnalyzeImport(import)

    if not settings.LastSelectedGroup or not rematch.savedGroups[settings.LastSelectedGroup] then
        settings.LastSelectedGroup = "group:none"
    end

    local overwrite = settings.ImportConflictOverwrite
    local groupID = settings.LastSelectedGroup
    local firstGroupID

    for line in ((import or "").."\n"):gmatch("(.-)\n") do
        local test = line:trim()
        local groupLine = test:match("^(__ .+ __)$")
        local teamLine = test:match("^([^\n]-:[%w,]*:%w*:%w*:%w*:.*)$")

        if numGroups>0 then
            if groupLine then
                groupID = self:ImportGroup(groupLine:trim())

                if not firstGroupID then
                    firstGroupID = groupID
                end

                settings.ExpandedGroups[groupID] = true
            elseif teamLine then
                self:ImportTeam(teamLine:trim(),groupID)
            end
        end

        if numGroups==0 then
            if teamLine then
                local teamID = self:ImportTeam(teamLine:trim(),groupID)
                rematch.savedTeams:TeamsChanged(true)

                if numTeams==1 then
                    rematch.layout:SummonView("teams")
                    rematch.saveDialog:LoadAndBlingTeamID({teamID=teamID})
                end
            end
        end
    end

    if numTeams>1 or numGroups>0 then
        rematch.layout:SummonView("teams")
        rematch.saveDialog:BlingTeamIDOrGroupID(firstGroupID or groupID)
    end
end

local function findPetID(tag,excludePetIDs)
    local petID = rematch.petTags:FindPetID(tag,excludePetIDs)

    if type(petID)=="string" and petID:match("^BattlePet") then
        excludePetIDs[petID] = true
    end

    return petID
end

local function parseExtras(extras)
    local preferences
    local minHP,allowMM,expectedDD,maxHP,minXP,maxXP,notes = extras:match("^P:(%d*):(%d*):(%d*):(%d*):([%d%.]*):([%d%.]*):N:(.+)$")

    if not minHP then
        minHP,allowMM,expectedDD,maxHP,minXP,maxXP = extras:match("^P:(%d*):(%d*):(%d*):(%d*):([%d%.]*):([%d%.]*):$")
    end

    if not minHP then
        notes = extras:match("^N:(.+)$")
    end

    if minHP then
        preferences = {}
        preferences.minHP = tonumber(minHP)
        preferences.allowMM = tonumber(allowMM)==1 and true or nil
        preferences.expectedDD = tonumber(expectedDD)
        preferences.maxHP = tonumber(maxHP)
        preferences.minXP = tonumber(minXP)
        preferences.maxXP = tonumber(maxXP)
    end

    return preferences,notes
end

function rematch.teamStrings:SidelineTeamString(import,groupID)
    local teamString,extras = import:match("^([^\n]-:[%w,]*:%w*:%w*:%w*:)(.+)$")

    if not teamString then
        teamString = import:match("^([^\n]-:[%w,]*:%w*:%w*:%w*:)$")
    end

    if not teamString then
        return
    end

    local name,npcIDs,pet1,pet2,pet3 = teamString:match("([^\n]-):([%w,]*):(%w*):(%w*):(%w*):$")
    name=name:trim()
    rematch.savedTeams:Reset("sideline")
    rematch.savedTeams.sideline.name = name
    rematch.savedTeams.sideline.tags[1] = pet1
    rematch.savedTeams.sideline.tags[2] = pet2
    rematch.savedTeams.sideline.tags[3] = pet3
    rematch.savedTeams.sideline.groupID = groupID or "group:none"

    if groupID=="group:favorites" then
        rematch.savedTeams.sideline.homeID = "group:none"
        rematch.savedTeams.sideline.favorite = true
    end

    local excludePetIDs = {}
    rematch.savedTeams.sideline.pets[1] = findPetID(pet1,excludePetIDs)
    rematch.savedTeams.sideline.pets[2] = findPetID(pet2,excludePetIDs)
    rematch.savedTeams.sideline.pets[3] = findPetID(pet3,excludePetIDs)

    if npcIDs:len()>0 then
        rematch.savedTeams.sideline.targets = {}

        for npcID in npcIDs:gmatch("[^,]+") do
            local target = tonumber(npcID,32)

            if target then
                tinsert(rematch.savedTeams.sideline.targets,target)
            end
        end
    end

    if extras then
        local preferences,notes = parseExtras(extras)

        if preferences then
            rematch.savedTeams.sideline.preferences = CopyTable(preferences)
        end

        if notes then
            rematch.savedTeams.sideline.notes = notes:gsub("\\n","\n")
        else
            rematch.savedTeams.sideline.notes = nil
        end
    end
end

function rematch.teamStrings:ImportTeam(import,groupID,loadOnly)
    rematch.teamStrings:SidelineTeamString(import,groupID)
    local existingTeamID = rematch.savedTeams:GetTeamIDByName(rematch.savedTeams.sideline.name)
    local newTeamID

    if loadOnly then
        rematch.savedTeams.loadonly = rematch.savedTeams.sideline
        newTeamID = "loadonly"
    elseif existingTeamID then
        if settings.ImportConflictOverwrite then
            rematch.events:Fire("REMATCH_TEAM_OVERWRITTEN",existingTeamID)
            rematch.savedTeams[existingTeamID] = rematch.savedTeams.sideline
            newTeamID = existingTeamID
            rematch.savedTeams:TeamsChanged()
        else
            rematch.savedTeams.sideline.name = rematch.savedTeams:GetUniqueName(rematch.savedTeams.sideline.name)
            newTeamID = rematch.savedTeams:Create().teamID
        end
    else
        newTeamID = rematch.savedTeams:Create().teamID
    end

    if settings.QueueAutoImport then
        for i=1,3 do
            local petID = rematch.savedTeams.sideline.pets[i]
            local petInfo = rematch.petInfo:Fetch(petID)

            if rematch.queue:PetIDCanLevel(petID) then
                local inQueue

                for _,info in ipairs(settings.LevelingQueue) do
                    if info.petID==petID then
                        inQueue = true
                        break
                    end
                end

                if not inQueue then
                    rematch.queue:AddPetID(petID)
                    rematch.utils:WriteSystem(format(L["%s has been added to your leveling queue!"],petInfo.formattedName))
                end
            end
        end
    end

    return newTeamID
end

function rematch.teamStrings:ImportGroup(import)
    local groupName,sort,icon,color,showTab,extras = import:match("^__ ([^\n]-):(%d*):(%w*):(%w*):(%w*):(.+) __$")

    if not groupName then
        groupName,sort,icon,color,showTab = import:match("^__ ([^\n]-):(%d*):(%w*):(%w*):(%w*): __$")
    end

    if not groupName then
        groupName = import:match("^__ (.+) __$")
    end

    if not groupName then
        return
    end

    groupName = groupName:trim()

    if groupName:len()>0 then
        local group
        local existingGroupID = rematch.savedGroups:GetGroupIDByName(groupName)

        if existingGroupID=="group:favorites" or existingGroupID=="group:none" then
            group = rematch.savedGroups[existingGroupID]
        elseif existingGroupID and settings.ImportConflictOverwrite then
            group = rematch.savedGroups[existingGroupID]
        else
            group = rematch.savedGroups:Create(groupName)
        end

        group.sortMode = tonumber(sort) or C.GROUP_SORT_ALPHA
        group.icon = tonumber((icon or ""),32) or C.REMATCH_ICON
        group.color = tonumber((color or ""),16) and color:trim() or nil
        group.showTab = showTab~="" and true or nil

        if extras then
            group.preferences = parseExtras(extras:trim())
        end

        rematch.savedTeams:TeamsChanged()

        return group.groupID
    end
end

function rematch.teamStrings:SplitTeamStrings(teamID)
    local teamString = self:ExportTeam(teamID)

    if not teamString then
        return
    end

    local results = {}
    local oldIncludePreferences = settings.ExportIncludePreferences
    local oldIncludeNotes = settings.ExportIncludeNotes

    repeat
        tinsert(results,teamString:sub(1,253))
        teamString = teamString:sub(254)
    until teamString:len()==0

    if #results>1 then
        for i=1,#results-1 do
            results[i] = results[i].."\003"
        end

        for i=2,#results do
            results[i] = "\002"..results[i]
        end
    end

    return results
end

function rematch.teamStrings:CheckForBackup()

    if not settings.NoBackupReminder and not C_PetBattles.IsInBattle() and not InCombatLockdown() and not C_PetBattles.GetPVPMatchmakingInfo() then
        local numTeams = rematch.savedTeams:GetNumTeams()

        if type(settings.BackupCount)~="number" or settings.BackupCount==0 then
            settings.BackupCount = numTeams
        elseif numTeams > (settings.BackupCount+C.BACKUP_INTERVAL) then
            settings.BackupCount = numTeams
            rematch.dialog:Register("BackupTeams",{
                title = L["Backup Teams"],
                accept = YES,
                cancel = NO,
                layout = {"Text","SmallText","CheckButton"},
                refreshFunc = function(self,info,subject,firstRun)
                    self.Text:SetText(format(L["You have %s%d\124r Rematch teams.\n\nWould you like to back them up now?"],C.HEX_WHITE,numTeams))
                    self.SmallText:SetText(L["Choosing Yes will export all teams to copy and paste in an email to yourself or someplace safe.\n\nYou can also do this at any time from the Teams button at the top of the Teams panel of Rematch."])
                    self.CheckButton:SetText(L["Don't Remind About Backups"])
                    self.CheckButton:SetChecked(settings.NoBackupReminder)
                end,

                changeFunc = function(self,info,subject,firstRun)
                    settings.NoBackupReminder = self.CheckButton:GetChecked()
                end,

                acceptFunc = function(self,info,subject)
                    rematch.timer:Start(0.1,function()
                        rematch.dialog:ShowDialog("ExportMultipleTeams")
                    end)
                end,
            })
            rematch.dialog:Hide()
            rematch.dialog:ShowDialog("BackupTeams")
        end
    end
end
