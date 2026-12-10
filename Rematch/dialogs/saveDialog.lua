local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.saveDialog = {}
rematch.events:Register(rematch.saveDialog,"PLAYER_LOGIN",function(self)
    rematch.dialog:Register("SaveTeam",{
        title = L["Save Team"],
        accept = SAVE,
        cancel = CANCEL,
        other = RESET,
        width = 290,
        minHeight = 264,
        stayOnOther = true,
        layouts = {
            Default = {"LayoutTabs","Text","ComboBox","GroupSelect","Spacer","TeamWithAbilities","Feedback"},
            GroupPick = {"LayoutTabs","GroupPicker"},
            Targets = {"LayoutTabs","TeamPicker"},
            Preferences = {"LayoutTabs","Text","Line","Preferences","Help"},
            WinRecord = {"LayoutTabs","Text","Line","WinRecord"},
        },
        refreshFunc = rematch.saveDialog.Refresh,
        changeFunc = rematch.saveDialog.OnChange,
        otherFunc = rematch.saveDialog.Reset,
        acceptFunc = rematch.saveDialog.Accept,
    })
    rematch.dialog:Register("NameConflict",{
        title = L["Overwrite Team"],
        accept = L["New Copy"],
        cancel = CANCEL,
        other = L["Overwrite"],
        layout = {"Text","SmallText","TeamWithAbilities","SmallText2","OtherTeamWithAbilities"},
        refreshFunc = function(self,info,subject,firstRun)
            self.Text:SetText(L["Another team already has this name. Overwrite it or create a new copy?"])
            self.SmallText:SetText(format(L["Old %s"],rematch.utils:GetFormattedTeamName(subject.overwriteID)))
            self.TeamWithAbilities:FillFromTeamID(subject.overwriteID)
            self.SmallText2:SetText(format(L["New %s"],rematch.utils:GetFormattedTeamName("sideline")))
            self.OtherTeamWithAbilities:FillFromTeamID("sideline")
        end,

        cancelFunc = rematch.saveDialog.NameConflictCancel,
        acceptFunc = rematch.saveDialog.NameConflictNewTeam,
        otherFunc = rematch.saveDialog.NameConflictOverwrite,
    })
    rematch.dialog:Register("SaveOverwrite",{
        title = L["Saving Loaded Team"],
        prompt = L["Save team?"],
        accept = YES,
        cancel = NO,
        layout = {"Text","SmallText","TeamWithAbilities","SmallText2","OtherTeamWithAbilities"},
        refreshFunc = function(self,info,subject,firstRun)
            rematch.dialog:SetTitle(rematch.utils:GetFormattedTeamName(subject))
            self.Text:SetText(L["Pets have changed. Confirm you want to update the team with these new pets."])
            self.SmallText:SetText(L["Update team from this:"])
            self.TeamWithAbilities:FillFromTeamID(subject)
            self.SmallText2:SetText(L["To this:"])
            self.OtherTeamWithAbilities:FillFromTeamID("sideline")
        end,

        acceptFunc = function(self,info,subject)
            rematch.savedTeams[subject] = rematch.savedTeams.sideline
            rematch.saveDialog:BlingLoadedTeam()
        end
    })
    rematch.dialog:Register("SendDialog",{
        title = L["Sending Team"],
        accept = OKAY,
        layout = {"Icon","Spacer","Text","Spacer2"},
        refreshFunc = function(self,info,subject,firstRun)
            self.Icon:SetTexture("Interface\\Icons\\spell_Mekkatorque_bot_redwrench")
            self.Icon:SetTexCoord(0.075,0.925,0.075,0.925)
            self.Text:SetText(L["Not yet implemented\n\nSending teams directly to other Rematch users will be added later in the beta."])
        end,
    })
end)

function rematch.saveDialog:BlingTeamIDOrGroupID(data)

    if rematch.layout:GetMode()~=0 then
        rematch.savedTeams:TeamsChanged(true)
        rematch.layout:SummonView("teams")
        rematch.teamsPanel.List:ScrollDataIntoView(data)
        rematch.teamsPanel.List:BlingData(data)
    end
end

function rematch.saveDialog:LoadAndBlingTeamID(subject)
    rematch.saveDialog:BlingTeamIDOrGroupID(subject.teamID)

    if subject.teamID~=settings.currentTeamID and subject.saveMode~=C.SAVE_MODE_EDIT then
        rematch.loadTeam:LoadTeamID(subject.teamID)
    elseif subject.teamID==settings.currentTeamID then
        rematch.saveDialog:BlingLoadedTeam()
    end
end

function rematch.saveDialog:BlingLoadedTeam()
    rematch.loadedTeamPanel:BlingTeam()

    if rematch.loadoutPanel:IsVisible() then
        rematch.loadoutPanel:BlingLoadouts()
    elseif rematch.miniLoadoutPanel:IsVisible() then
        rematch.miniLoadoutPanel:BlingLoadouts()
    end
end

function rematch.saveDialog:NameConflictCancel(info,subject)
    rematch.dialog:ShowDialog("SaveTeam",{saveMode=subject.saveMode, teamID=subject.teamID, fromOverwrite=true})
end

function rematch.saveDialog:NameConflictNewTeam(info,subject)
    rematch.savedTeams.sideline.name = rematch.savedTeams:GetUniqueName(rematch.savedTeams.sideline.name)
    local team = rematch.savedTeams:Create()
    subject.teamID = team.teamID
    rematch.saveDialog:LoadAndBlingTeamID(subject)
end

function rematch.saveDialog:NameConflictOverwrite(info,subject)
    rematch.events:Fire("REMATCH_TEAM_OVERWRITTEN",subject.overwriteID,subject.teamID,subject.saveMode)

    if subject.saveMode==C.SAVE_MODE_EDIT then
        rematch.savedTeams[subject.overwriteID] = nil
        rematch.savedTeams[subject.teamID] = rematch.savedTeams.sideline
    else
        rematch.savedTeams[subject.overwriteID] = rematch.savedTeams.sideline
        subject.teamID = subject.overwriteID
    end

    rematch.saveDialog:LoadAndBlingTeamID(subject)
end

function rematch.saveDialog:Accept(info,subject)

    if rematch.saveDialog:IsTeamNameUsed() then
        local overwriteID = rematch.savedTeams:GetTeamIDByName(rematch.savedTeams.sideline.name)
        C_Timer.After(0,function()
            rematch.dialog:ShowDialog("NameConflict",{saveMode=subject.saveMode, teamID=subject.teamID, overwriteID=overwriteID})
        end)

        return
    elseif subject.saveMode==C.SAVE_MODE_EDIT then
        assert(rematch.savedTeams:IsUserTeam(subject.teamID),"Editing an invalid teamID: "..(subject.teamID or "nil"))
        rematch.savedTeams[subject.teamID] = rematch.savedTeams.sideline
        rematch.savedTeams:TeamsChanged()
    elseif rematch.savedTeams:IsUserTeam(subject.teamID) and rematch.savedTeams.sideline.name:lower()==rematch.savedTeams.original.name:lower() then
        rematch.savedTeams[subject.teamID] = rematch.savedTeams.sideline
        rematch.savedTeams:TeamsChanged()
    else
        local team = rematch.savedTeams:Create()
        subject.teamID = team.teamID
    end

    rematch.saveDialog:LoadAndBlingTeamID(subject)
    rematch.queue:Process()
end

function rematch.saveDialog:IsTeamNameUsed()

    if rematch.savedTeams.sideline.name:lower()~=rematch.savedTeams.original.name:lower() and rematch.savedTeams:GetTeamIDByName(rematch.savedTeams.sideline.name) then
        return true
    else
        return false
    end
end

function rematch.saveDialog:Refresh(info,subject,firstRun)

    if firstRun then
        rematch.dialog.OtherButton:Disable()
        self.LayoutTabs:SetTabs({
            {L["Team"],"Default"},
            {L["Targets"],"Targets",function() return rematch.savedTeams.sideline.targets and true or false end, function() rematch.dialog.Canvas.TeamPicker:Clear() end},
            {L["Preferences"],"Preferences",function() return rematch.savedTeams.sideline.preferences and true or false end, function() rematch.dialog.Canvas.Preferences:Set() end},
            {L["Wins"],"WinRecord",function() return rematch.savedTeams.sideline.winrecord and true or false end, function() rematch.dialog.Canvas.WinRecord:Set() end}
        })
        self.CheckButton:SetText(L["Create a new copy of this team"])
        self.Feedback:Set("warning",L["Another team has this name."])
        self.Feedback:SetAlpha(0)

        if subject.saveMode==C.SAVE_MODE_EDIT then
            rematch.dialog:SetTitle(L["Edit Team"])
        elseif subject.saveMode==C.SAVE_MODE_SAVEAS then
            rematch.dialog:SetTitle(L["Save Team"])
        elseif subject.saveMode==C.SAVE_MODE_RECEIVE then
            rematch.dialog:SetTitle(L["Receiving Team"])
        end

        local team = rematch.savedTeams.sideline
        local groupID = team.groupID

        if not groupID or not rematch.savedGroups[groupID] then
            team.groupID = "group:none"
            groupID = "group:none"
        end

        self.ComboBox:SetLabel(L["Name:"])
        local names = {team.name}

        if team.targets then
            for _,npcID in ipairs(team.targets) do
                rematch.utils:TableInsertDistinct(names,rematch.targetInfo:GetNpcName(npcID),true)
                local questName = rematch.targetInfo:GetQuestName(npcID)

                if questName then
                    rematch.utils:TableInsertDistinct(names,questName,true)
                end
            end
        end

        for _,npcID in ipairs(rematch.targetInfo:GetTargetHistory()) do
            rematch.utils:TableInsertDistinct(names,rematch.targetInfo:GetNpcName(npcID),true)
        end

        rematch.utils:TableInsertDistinct(names,L["New Team"])
        self.ComboBox:SetList(names)

        if not subject.fromOverwrite then
            rematch.savedTeams.original = rematch.savedTeams.sideline
        end

        rematch.saveDialog:UpdateControls("sideline")
        self.Feedback:SetAlpha(rematch.saveDialog:IsTeamNameUsed() and 1 or 0)
        rematch.dialog.OtherButton:SetEnabled(not rematch.utils:AreSame(rematch.savedTeams.sideline,rematch.savedTeams.original,true))
        self.GroupPicker:SetReturn("Default")
    end

    local layout = rematch.dialog:GetOpenLayout()

    if layout=="Default" then
        self.Text:SetText(subject.saveMode==C.SAVE_MODE_RECEIVE and L["Someone sent you a group!"] or " ")
        self.GroupSelect:Fill(rematch.savedTeams.sideline.groupID)
        self.ComboBox:SetTextColor(rematch.utils:HexToRGB(settings.ColorTeamNames and rematch.savedGroups[rematch.savedTeams.sideline.groupID].color or "E8E8E8"))
    elseif layout=="Preferences" then
        self.Text:SetText(L["Leveling Preferences"])
        self.Help:SetText(L["Leveling preferences override which pets are picked first in the leveling queue. All criteria are optional."])
    elseif layout=="WinRecord" then
        self.Text:SetText(L["Battles Won By This Team"])
    end

    self.LayoutTabs:Update()
end

function rematch.saveDialog:UpdateControls(metaTeam)
    local team = rematch.savedTeams[metaTeam]
    local group = rematch.savedGroups[team.groupID]
    local canvas = rematch.dialog.Canvas
    canvas.TeamWithAbilities:FillFromTeamID(metaTeam)
    canvas.ComboBox:SetText(team.name)
    canvas.ComboBox:SetTextColor(rematch.utils:HexToRGB(settings.ColorTeamNames and group.color or "E8E8E8"))
    canvas.GroupSelect:Fill(team.groupID)
    canvas.Preferences:Set(team.preferences or {})
    canvas.WinRecord:Set(team.winrecord or {})
    local targetList = {}

    if team.targets then
        for _,npcID in ipairs(team.targets) do
            tinsert(targetList,"target:"..npcID)
        end
    end

    canvas.TeamPicker:SetList(C.LIST_TYPE_TARGET,targetList)
end

function rematch.saveDialog:Reset()
    rematch.savedTeams.sideline = rematch.savedTeams.original
    rematch.saveDialog:UpdateControls("original")
    rematch.dialog.Canvas.LayoutTabs:GoToTab("Default")
end

function rematch.saveDialog:OnChange(info,subject)
    local sideline = rematch.savedTeams.sideline
    sideline.name = self.ComboBox:GetText():trim()
    self.Feedback:SetAlpha(rematch.saveDialog:IsTeamNameUsed() and 1 or 0)
    local targetList = self.TeamPicker:GetList()

    if #targetList>0 then
        if not sideline.targets then
            sideline.targets = {}
        end

        wipe(sideline.targets)

        for _,targetID in ipairs(targetList) do
            local npcID = rematch.targetInfo:GetNpcID(targetID)

            if type(npcID)=="number" then
                tinsert(sideline.targets,npcID)
            end
        end
    else
        sideline.targets = nil
    end

    local preferences = self.Preferences:Get()

    if next(preferences) then
        if not sideline.preferences then
            sideline.preferences = {}
        end

        wipe(sideline.preferences)

        for k,v in pairs(preferences) do
            sideline.preferences[k] = v
        end
    else
        sideline.preferences = nil
    end

    self.WinRecord:Update()
    local winrecord = self.WinRecord:Get()

    if winrecord.battles>0 then
        if not sideline.winrecord then
            sideline.winrecord = {}
        end

        wipe(sideline.winrecord)

        for k,v in pairs(winrecord) do
            sideline.winrecord[k] = v
        end
    else
        sideline.winrecord = nil
    end

    self.LayoutTabs:Update()
    rematch.dialog.AcceptButton:SetEnabled((sideline.name or ""):trim():len()>0)
    rematch.dialog.OtherButton:SetEnabled(not rematch.utils:AreSame(rematch.savedTeams.sideline,rematch.savedTeams.original,true))
end

function rematch.saveDialog:SidelineLoadouts(newTeam)
    rematch.savedTeams:Reset("sideline")

    if settings.currentTeamID=="counter" then
        local npcID = rematch.savedTeams.counter.targets and rematch.savedTeams.counter.targets[1]
        local name = npcID and rematch.targetInfo:GetNpcName(npcID)

        if npcID then
            rematch.savedTeams.sideline.targets = {npcID}
            rematch.savedTeams.sideline.name = rematch.savedTeams:GetUniqueName(name)
        else
            rematch.savedTeams.sideline.name = rematch.savedTeams:GetUniqueName(L["New Team"])
        end

        rematch.savedTeams.sideline.groupID = "group:none"
    elseif not newTeam and rematch.savedTeams:IsUserTeam(settings.currentTeamID) then
        rematch.savedTeams.sideline = rematch.savedTeams[settings.currentTeamID]
    else
        rematch.savedTeams.sideline.name = rematch.savedTeams:GetUniqueName(L["New Team"])
        rematch.savedTeams.sideline.groupID = "group:none"
    end

    for slot=1,3 do
        local petID,ability1,ability2,ability3 = rematch.loadouts:GetSlotInfo(slot)
        rematch.savedTeams.sideline.pets[slot] = petID
        rematch.savedTeams.sideline.tags[slot] = rematch.petTags:Create(petID,ability1,ability2,ability3)
    end
end

function rematch.saveDialog:SidelineTeamID(teamID)
    assert(rematch.savedTeams:IsUserTeam(teamID),"Attempting to sideline invalid teamID "..(teamID or "nil"))
    rematch.savedTeams:Reset("sideline")
    rematch.savedTeams.sideline = rematch.savedTeams[teamID]
end

function rematch.saveDialog:SidelineString(teamString)
    rematch.savedTeams:Reset("sideline")
end
