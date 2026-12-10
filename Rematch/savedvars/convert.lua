local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.convert = {}
local conversionHappened

function rematch.convert:ConversionCheck()

    if RematchSaved and RematchSettings then
        Rematch4Saved = CopyTable(RematchSaved)
        Rematch4Settings = CopyTable(RematchSettings)
        RematchSaved = nil
        RematchSettings = nil
    end

    if rematch.utils:GetSize(Rematch5Settings)<=1 and Rematch4Settings then
        rematch.convert:ImportSettings()
        rematch.events:Register(self,"REMATCH_PETS_LOADED",function()
            rematch.convert:ImportTeams()
            rematch.convert:ImportQueue()
        end)
    end

    if Rematch4Settings and not settings.ShowNewGroupTabFix then
        settings.ShowNewGroupTab = true
        settings.ShowNewGroupTabFix = true
    end

    if Rematch4Settings and Rematch4Settings.FavoriteFilters and not next(settings.FavoriteFilters) then
        settings.FavoriteFilters = CopyTable(Rematch4Settings.FavoriteFilters)
    end

    if Rematch4Settings and Rematch4Settings.KeepSummoned and not settings.KeepCompanionFix then
        settings.KeepCompanion = true
        settings.KeepCompanionFix = true
        settings.KeepSummoned = nil
    end

    if Rematch4Settings and Rematch4Settings.NotesNoESC and not settings.NotesNoEscFix then
        settings.KeepNotesOnScreen = true
        settings.NotesNoEsc = true
        settings.NotesNoEscFix = true
        settings.NotesNoESC = nil
    end

    if settings.QueueRandomWhenEmpty and Rematch5Settings.QueueRandomMaxLevel==nil then
        settings.QueueRandomMaxLevel = true
    end
end

function rematch.convert:ImportSettings()

    if not Rematch4Settings then
        return
    end

    for k,v in pairs(Rematch4Settings) do
        if type(v)=="boolean" and type(settings[k])=="boolean" and v and k~="HideMenuHelp" and k~="HideOptionTooltips" then
            settings[k] = v
        end
    end

    settings.PetNotes = CopyTable(Rematch4Settings.PetNotes)

    if type(Rematch4Settings.ScriptFilters)=="table" and #Rematch4Settings.ScriptFilters>0 then
        settings.ScriptFilters = CopyTable(Rematch4Settings.ScriptFilters)
    end

    settings.FavoriteFilters = CopyTable(Rematch4Settings.FavoriteFilters)

    for i,favfilter in ipairs(settings.FavoriteFilters) do
        local filters = type(favfilter)=="table" and type(favfilter[2])=="table" and favfilter[2].Other

        if filters then
            local otherFilters = CopyTable(filters)
            wipe(filters)
            for old,new in pairs({
                Tradable = "Tradable", NotTradable = "Tradable", InTeam = "Team", NotInTeam = "Team",
                Qty1 = "Quantity", Qty2 = "Quantity", Qty3 = "Quantity", Leveling = "Leveling",
                NotLeveling = "Leveling", UniqueMoveset = "Moveset", SharedMoveset = "Moveset",
                Battle = "Battle", NotBattle = "Battle", CurrentZone = true, Hidden = true,
                HasNotes = true
            }) do
                if otherFilters[old] and type(new)=="string" then
                    filters[new] = old
                elseif otherFilters[old] and type(new)=="boolean" then
                    filters[old] = true
                end
            end
        end
    end

    if Rematch4Settings.AutoLoad then
        if Rematch4Settings.AutoLoadTargetOnly then
            settings.InteractOnTarget = C.INTERACT_AUTOLOAD
        else
            settings.InteractOnMouseover = C.INTERACT_AUTOLOAD
        end

        if Rematch4Settings.AutoLoadShow then
            settings.InteractShowAfterLoad = true
        end
    elseif Rematch4Settings.PromptToLoad then
        if Rematch4Settings.PromptWithMinimized then
            settings.InteractOnTarget = C.INTERACT_WINDOW
        else
            settings.InteractOnTarget = C.INTERACT_PROMPT
        end

        if Rematch4Settings.PromptAlways then
            settings.InteractAlways = true
        end
    end
end

local teamUpgradeMap = {}

local function upgradeTeam(key,team)
    local sideline = rematch.savedTeams.sideline
    rematch.savedTeams:Reset("sideline")

    if type(key)=="number" then
        sideline.targets = {key}
        sideline.name = rematch.savedTeams:GetUniqueName(team.teamName)
    else
        sideline.name = rematch.savedTeams:GetUniqueName(key)
    end

    for i=1,3 do
        local petID,ability1,ability2,ability3 = unpack(team[i])
        local petInfo = rematch.petInfo:Fetch(petID)

        if not petInfo.isValid then
            petID = team[i][5]
        end

        sideline.pets[i] = petID
        local tag = rematch.petTags:Create(petID,ability1,ability2,ability3)
        sideline.tags[i] = tag
    end

    if team.minHP or team.maxHP or team.minXP or team.maxXP then
        sideline.preferences = {
            minHP = team.minHP,
            maxHP = team.maxHP,
            minXP = team.minXP,
            maxXP = team.maxXP,
            allowMM = team.allowMM,
            expectedDD = team.expectedDD
        }
    end

    if team.wins or team.losses or team.draws then
        sideline.winrecord = {
            wins = team.wins,
            losses = team.losses,
            draws = team.draws,
            battles = (team.wins or 0)+(team.losses or 0)+(team.draws or 0)
        }
    end

    sideline.groupID = (team.tab and team.tab>1) and "group:"..(team.tab-1) or "group:none"

    if team.favorite then
        sideline.favorite = true
        sideline.homeID = sideline.groupID
        sideline.groupID = "group:favorites"
    end

    sideline.notes = team.notes
    local newTeam = rematch.savedTeams:Create(sideline)
    teamUpgradeMap[key] = newTeam.teamID
    settings.ConvertedTeams[key] = newTeam.teamID
end

function rematch.convert:ImportTeams()

    if not Rematch4Saved then
        return
    end

    wipe(Rematch5SavedGroups)
    wipe(Rematch5SavedTeams)
    wipe(Rematch5SavedTargets)
    wipe(settings.GroupOrder)
    wipe(settings.ExpandedGroups)
    rematch.savedGroups:Validate()
    settings.ConvertedTeams = {}

    for key,team in pairs(Rematch4Saved) do
        if type(key)=="number" then
            upgradeTeam(key,team)
        end
    end

    for key,team in pairs(Rematch4Saved) do
        if type(key)~="number" then
            upgradeTeam(key,team)
        end
    end

    rematch.savedGroups["group:favorites"].showTab = true

    for index,oldGroup in ipairs(Rematch4Settings.TeamGroups) do
        local group = rematch.savedGroups["group:none"]

        if index>1 then
            group = rematch.savedGroups:Create(oldGroup[1])
        end

        group.icon = oldGroup[2]
        group.sortMode = oldGroup[5] and C.GROUP_SORT_WINS or oldGroup[3] and C.GROUP_SORT_CUSTOM or C.GROUP_SORT_ALPHA

        if oldGroup[3] then
            for _,key in ipairs(oldGroup[3]) do
                if teamUpgradeMap[key] then
                    tinsert(group.teams,teamUpgradeMap[key])
                end
            end
        end

        if oldGroup[4] then
            group.preferences = CopyTable(oldGroup[4])
        end

        if rematch.savedGroups:GetNumTeamTabs() < C.MAX_TEAM_TABS then
            group.showTab = true
        end
    end

    wipe(teamUpgradeMap)
    rematch.savedTeams:TeamsChanged(true)
    rematch.events:Fire("REMATCH_TEAMS_CONVERTED",CopyTable(settings.ConvertedTeams))
    conversionHappened = true
    settings.BackupCount = rematch.utils:GetSize(Rematch5SavedTeams)
end

function rematch.convert:ImportQueue()

    if not Rematch4Settings then
        return
    end

    wipe(settings.LevelingQueue)

    for i,petID in ipairs(Rematch4Settings.LevelingQueue) do
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.isValid then
            tinsert(settings.LevelingQueue,{petID=petID,petTag=rematch.petTags:Create(petID,"Q"),added=rematch.utils:GetDateTime()})
        end
    end

    rematch.queue:Process()
end

function rematch.convert:GetConvertedTeams()
    return CopyTable(settings.ConvertedTeams),conversionHappened or false
end
