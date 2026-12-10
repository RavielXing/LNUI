local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.preferences = {}
local currentPreferences = {}

local function isPreferenceUsed(preference)
    return (preference and next(preference)) and true or false
end

rematch.events:Register(rematch.preferences,"PLAYER_LOGIN",function(self)
    rematch.dialog:Register("CurrentPreferences",{
        title = L["Current Leveling Preferences"],
        accept = SAVE,
        cancel = CANCEL,
        layouts = {
            Default = {"LayoutTabs","Text","SmallText","Line","PreferencesReadOnly","Help"},
            Global = {"LayoutTabs","Text","SmallText","Line","Preferences","Help"},
            Group = {"LayoutTabs","Text","SmallText","Line","Preferences","Help"},
            Team = {"LayoutTabs","Text","SmallText","Line","Preferences","Help"}
        },
        refreshFunc = function(self,info,subject,firstRun)

            if firstRun then
                self.Preferences.currentPreferences = CopyTable(rematch.preferences:GetCurrentPreferences() or {})
                self.Preferences.groupPreferences = CopyTable(rematch.preferences:GetGroupPreferences(subject.groupID) or {})
                self.Preferences.teamPreferences = CopyTable(rematch.preferences:GetTeamPreferences(subject.teamID) or {})
                self.Preferences.defaultPreferences = CopyTable(settings.DefaultPreferences)
                self.LayoutTabs:SetTabs({
                    {L["Current"],"Default"},
                    {L["Team"],"Team",function() return isPreferenceUsed(self.Preferences.teamPreferences) end,function() wipe(self.Preferences.teamPreferences) rematch.dialog:Refresh() end},
                    {L["Group"],"Group",function() return isPreferenceUsed(self.Preferences.groupPreferences) end,function() wipe(self.Preferences.groupPreferences) rematch.dialog:Refresh() end},
                    {L["Default"],"Global",function() return isPreferenceUsed(self.Preferences.defaultPreferences) end,function() wipe(self.Preferences.defaultPreferences) rematch.dialog:Refresh() end}
                })
            end

            local openLayout = rematch.dialog:GetOpenLayout()
            local isUserTeam = rematch.savedTeams:IsUserTeam(subject.teamID)
            local textColor = ((openLayout=="Group" or openLayout=="Team") and not isUserTeam) and C.HEX_GREY or C.HEX_GOLD

            if openLayout=="Default" then
                self.Text:SetText(L["Current Leveling Preferences"])
                self.SmallText:SetText(L["Combined team, group and default preferences"])
                rematch.preferences:CombinePreferences(self.Preferences.currentPreferences,self.Preferences.teamPreferences,self.Preferences.groupPreferences,self.Preferences.defaultPreferences)
                self.PreferencesReadOnly:Set(self.Preferences.currentPreferences)
                self.Help:SetText(L["Leveling preferences choose which pets are picked first in the leveling queue. All criteria are optional."])
            elseif openLayout=="Group" then
                self.Text:SetText(format("%s%s",textColor,L["Loaded Team's Group Preferences"]))
                self.SmallText:SetText(isUserTeam and rematch.utils:GetFormattedGroupName(subject.groupID) or format("%s%s",C.HEX_RED,L["No saved team loaded"]))
                self.Preferences:Set(self.Preferences.groupPreferences)
                self.Preferences:SetEnabled(isUserTeam)
                self.Help:SetText(L["Group preferences are saved to the loaded team's group and override default preferences."])
            elseif openLayout=="Team" then
                self.Text:SetText(format("%s%s",textColor,L["Loaded Team Preferences"]))
                self.SmallText:SetText(isUserTeam and rematch.utils:GetFormattedTeamName(subject.teamID) or format("%s%s",C.HEX_RED,L["No saved team loaded"]))
                self.Preferences:Set(self.Preferences.teamPreferences)
                self.Preferences:SetEnabled(isUserTeam)
                self.Help:SetText(L["Team preferences are saved to the loaded team and override default and group preferences."])
            elseif openLayout=="Global" then
                self.Text:SetText(L["Default Preferences"])
                self.SmallText:SetText(L["Base preferences regardless of team loaded"])
                self.Preferences:Set(self.Preferences.defaultPreferences)
                self.Preferences:SetEnabled(true)
                self.Help:SetText(L["Default preferences are always active (unless paused) regardless of team loaded."])
            end

            self.LayoutTabs:Update()
        end,

        changeFunc = function(self,info,subject)
            local openLayout = rematch.dialog:GetOpenLayout()

            if openLayout=="Group" then
                self.Preferences:Get(self.Preferences.groupPreferences)
            elseif openLayout=="Team" then
                self.Preferences:Get(self.Preferences.teamPreferences)
            elseif openLayout=="Global" then
                self.Preferences:Get(self.Preferences.defaultPreferences)
            end

            self.LayoutTabs:Update()
        end,

        acceptFunc = function(self,info,subject)
            local team = subject.teamID and rematch.savedTeams[subject.teamID]

            if team then
                if isPreferenceUsed(self.Preferences.teamPreferences) then
                    team.preferences = CopyTable(self.Preferences.teamPreferences)
                else
                    team.preferences = nil
                end
            end

            local group = subject.groupID and rematch.savedGroups[subject.groupID]

            if group then
                if isPreferenceUsed(self.Preferences.groupPreferences) then
                    group.preferences = CopyTable(self.Preferences.groupPreferences)
                else
                    group.preferences = nil
                end
            end

            settings.DefaultPreferences = CopyTable(self.Preferences.defaultPreferences)
            rematch.timer:Start(0,rematch.frame.Update,rematch.frame)
            rematch.queue:Process()
        end
    })
    rematch.events:Register(self,"REMATCH_TEAM_LOADED",function(self,event,...)

        if rematch.dialog:GetOpenDialog()=="CurrentPreferences" then
            rematch.dialog:HideDialog()
        end
    end)
end)

function rematch.preferences:GetCurrentPreferences(teamID)
    wipe(currentPreferences)

    if not teamID then
        teamID = settings.currentTeamID
    end

    if isPreferenceUsed(settings.DefaultPreferences) then
        for k,v in pairs(settings.DefaultPreferences) do
            currentPreferences[k] = v
        end
    end

    local teamPreferences = rematch.preferences:GetTeamPreferences(teamID)

    if isPreferenceUsed(teamPreferences) then
        for k,v in pairs(teamPreferences) do
            currentPreferences[k] = v
        end
    end

    local groupPreferences = rematch.preferences:GetGroupPreferences(teamID and rematch.savedTeams[teamID] and rematch.savedTeams[teamID].groupID)

    if isPreferenceUsed(groupPreferences) then
        for k,v in pairs(groupPreferences) do
            currentPreferences[k] = v
        end
    end

    return currentPreferences
end

function rematch.preferences:CombinePreferences(combinedPreferences,teamPreferences,groupPreferences,defaultPreferences)
    assert(type(combinedPreferences)=="table" and type(teamPreferences)=="table" and type(groupPreferences)=="table" and type(defaultPreferences)=="table","Can't combine preferences without all preference tables.")
    wipe(combinedPreferences)

    for k,v in pairs(defaultPreferences) do
        combinedPreferences[k] = v
    end

    for k,v in pairs(groupPreferences) do
        combinedPreferences[k] = v
    end

    for k,v in pairs(teamPreferences) do
        combinedPreferences[k] = v
    end
end

function rematch.preferences:HasCurrentPreferences()

    if isPreferenceUsed(settings.DefaultPreferences) then
        return true
    end

    if isPreferenceUsed(rematch.preferences:GetTeamPreferences(settings.currentTeamID)) then
        return true
    end

    if isPreferenceUsed(rematch.preferences:GetGroupPreferences(settings.currentTeamID and rematch.savedTeams[settings.currentTeamID] and rematch.savedTeams[settings.currentTeamID].groupID)) then
        return true
    end

    return false
end

function rematch.preferences:GetTeamPreferences(teamID)

    if teamID and rematch.savedTeams[teamID] then
        return rematch.savedTeams[teamID].preferences
    end
end

function rematch.preferences:GetGroupPreferences(groupID)

    if groupID and rematch.savedGroups[groupID] then
        return rematch.savedGroups[groupID].preferences
    end
end

function rematch.preferences:GetTooltipBody()
    local preferences = self:GetCurrentPreferences()
    local anyUsed = false
    local body

    if not settings.HideMenuHelp then
        body = L["Leveling preferences choose which pets are picked first in the leveling queue.\n\n"]
    else
        body = "\n"
    end

    body = body..format("%s%s\124r\n",C.HEX_WHITE,L["Current Preferences:"])

    if preferences.minXP then
        body = body..format("%s: %s%s\124r\n",L["Minimum level"],C.HEX_WHITE,preferences.minXP)
    end

    if preferences.maxXP then
        body = body..format("%s: %s%s\124r\n",L["Maximum level"],C.HEX_WHITE,preferences.maxXP)
    end

    if preferences.minHP then
        body = body..format("%s: %s%s\124r\n",L["Minimum health"],C.HEX_WHITE,preferences.minHP)

        if preferences.allowMM then
            body = body..format(format(L["  Allow any %s or %s\n"],rematch.utils:PetTypeAsText(6,16),rematch.utils:PetTypeAsText(10,16)))
        end

        if preferences.expectedDD then
            body = body..format(format(L["  Expected damage taken: %s\n"],rematch.utils:PetTypeAsText(preferences.expectedDD,16)))
        end
    end

    if preferences.maxHP then
        body = body..format("%s: %s%s\124r\n",L["Maximum health"],C.HEX_WHITE,preferences.maxHP)
    end

    if not rematch.preferences:HasCurrentPreferences() then
        body = body..L["None\n"]
    end

    local verb = L["Pause"]

    if settings.PreferencesPaused then
        body = body..format(L["\n%sPreferences are currently paused. \124rRight-click this button to resume preferences.\n"],C.HEX_RED)
        verb = L["Resume"]
    end

    body = body..format(L["\n%s %sEdit Preferences\n%s %s Preferences"],C.LMB_TEXT_ICON,C.HEX_BLUE,C.RMB_TEXT_ICON,verb)

    return body
end

function rematch.preferences:SetPaused(paused)
    settings.PreferencesPaused = paused and true or false

    if rematch.queuePanel:IsVisible() then
        rematch.queuePanel:Update()
    end

    if settings.ShowLoadedTeamPreferences and rematch.loadedTeamPanel:IsVisible() then
        rematch.loadedTeamPanel:Update()
    end
end

function rematch.preferences:TogglePause()
    rematch.preferences:SetPaused(not settings.PreferencesPaused)

    if rematch.menus:IsMenuOpen("QueueMenu") then
        rematch.menus:RefreshMenus()
    end

    rematch.queue:Process()
    local focus = GetMouseFoci()[1]

    if focus and focus.isPreferencesButton then
        focus:OnEnter()
    end
end

function rematch.preferences:IsPetPreferred(petID,preferences)

    if not preferences then
        preferences = self:GetCurrentPreferences()
    end

    local petInfo = rematch.altInfo:Fetch(petID)
    local preferred = petInfo.level and petInfo.isOwned and petInfo.isSummonable

    if settings.PreferencesPaused then
        return preferred
    end

    if settings.QueueSkipDead then
        if petInfo.isDead then
            preferred = false
        elseif settings.QueuePreferFullHP and petInfo.isInjured then
            preferred = false
        end
    end

    if preferred then
        if preferences.minHP then
            if preferences.allowMM and (petInfo.petType==6 or petInfo.petType==10) then
            else
                local health = petInfo.maxHealth

                if preferences.expectedDD then
                    if C.HINTS_OFFENSE[preferences.expectedDD][1]==petInfo.petType then
                        health = health * 1.5
                    elseif C.HINTS_OFFENSE[preferences.expectedDD][2]==petInfo.petType then
                        health = health * 2/3
                    end
                end

                if petInfo.maxHealth < preferences.minHP then
                    preferred = false
                end
            end
        end

        if preferences.maxHP and petInfo.maxHealth > preferences.maxHP then
            preferred = false
        end

        if preferences.minXP and petInfo.fullLevel < preferences.minXP then
            if not (preferences.allowMM and (petInfo.petType==6 or petInfo.petType==10)) then
                preferred = false
            end
        end

        if preferences.maxXP then
            local level = petInfo.fullLevel

            if preferences.maxXP == floor(preferences.maxXP) then
                level = floor(level)
            end

            if level > preferences.maxXP then
                preferred = false
            end
        end
    end

    return preferred
end
