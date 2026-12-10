local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.dragFrame = RematchDragFrame
rematch.events:Register(rematch.dragFrame,"PLAYER_LOGIN",function(self)
    rematch.dialog:Register("CombineGroups",{
        title = L["Combine Groups"],
        accept = YES,
        cancel = NO,
        prompt = L["Combine team groups?"],
        layout = {"Text","CheckButton","Help"},
        refreshFunc = function(self,info,subject,firstRun)
            local cantDelete = subject.fromID=="group:favorites" or subject.fromID=="group:none"
            local instructions = cantDelete and L["This will move all teams from %s to %s, leaving the %s group empty."] or L["This will move all teams from %s to %s and then delete the emptied %s group afterwards."]
            local fromName = rematch.utils:GetFormattedGroupName(subject.fromID)
            local toName = rematch.utils:GetFormattedGroupName(subject.toID)
            self.Text:SetText(format(instructions,fromName,toName,fromName))
            self.CheckButton:SetText(L["Don't Delete Empty Group"])
            self.Help:SetText(L["You can also selectively move many teams with the Team Herder tool from the Teams button"])
            self.CheckButton:SetChecked(settings.DontDeleteOnCombine or cantDelete)
            self.CheckButton:SetEnabled(not cantDelete)
        end,

        changeFunc = function(self,info,subject)
            settings.DontDeleteOnCombine = self.CheckButton:GetChecked()
        end,

        acceptFunc = function(self,info,subject)

            if subject.fromID~=subject.toID and rematch.savedGroups[subject.fromID] and rematch.savedGroups[subject.toID] then
                for teamID,team in rematch.savedTeams:AllTeams() do
                    if team.groupID==subject.fromID then
                        if subject.toID=="group:favorites" then
                            team.homeID = team.groupID
                            team.favorite = true
                        elseif team.groupID=="group:favorites" then
                            team.homeID = nil
                            team.favorite = nil
                        end

                        team.groupID = subject.toID

                        if settings.EchoTeamDrag then
                            rematch.utils:Write(rematch.utils:GetFormattedTeamName(teamID),"moved to",rematch.utils:GetFormattedGroupName(subject.toID))
                        end
                    end
                end

                if not settings.DontDeleteOnCombine and subject.fromID~="group:favorites" and subject.fromID~="group:none" then
                    rematch.savedGroups:Delete(subject.fromID)
                end

                rematch.savedTeams:TeamsChanged(true)
                rematch.teamsPanel.List:BlingData(subject.toID)
            end
        end
    })
end)

function rematch.dragFrame:GetCursorInfo()
    return self.cursorType,self.cursorID
end

function rematch.dragFrame:GetCursorDirection()

    if self.GlowFrame.GlowLine:IsVisible() then
        return self.GlowFrame.GlowLine.direction
    end
end

function rematch.dragFrame:OnShow()
    SetCursor("ITEM_CURSOR")
end

function rematch.dragFrame:OnHide()
    self.cursorType = nil
    self.cursorID = nil
    SetCursor(nil)
    self.GlowFrame:Hide()
    rematch.teamsPanel.List:UnlockHeaders()
    rematch.teamsPanel.List:Select("Moving")
    rematch.teamsPanel.List.needsRefresh = true
    rematch.events:Unregister(self,"GLOBAL_MOUSE_UP")
end

function rematch.dragFrame:OnUpdate(elapsed)

    if GetCursorInfo() then
        self:Hide()
    elseif self:GetCursorInfo() then
        if not rematch.teamsPanel:IsVisible() then
            self:ClearCursor()
        else
            local x,y = GetCursorPosition()
            local scale = UIParent:GetEffectiveScale()
            self[self.cursorType==C.CURSOR_TYPE_GROUP and "Group" or "Team"]:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x/scale,y/scale)
            SetCursor("ITEM_CURSOR")
        end
    end
end

function rematch.dragFrame:OnClick(button)
    self:ClearCursor()
end

function rematch.dragFrame:GLOBAL_MOUSE_UP()
    local focus = GetMouseFoci()[1]

    if focus then
        if MouseIsOver(self.GlowFrame) and rematch.teamsPanel:IsVisible() and (focus.groupID or focus.teamID or focus==rematch.teamsPanel.List.CaptureButton) then
            self:HandleReceiveDrag(focus)
        end

        if MouseIsOver(rematch.teamTabs) and rematch.teamTabs:IsVisible() and focus.groupID and self:GetCursorInfo()==C.CURSOR_TYPE_TEAM then
            self:HandleReceiveDrag(focus)
        end
    end

    rematch.events:Unregister(self,"GLOBAL_MOUSE_UP")
end

function rematch.dragFrame:ClearCursor()
    self:Hide()
    rematch.teamsPanel.List:Select("Moving")
end

function rematch.dragFrame:PickupGroup(groupID,fromDrag)
    ClearCursor()

    if rematch.savedGroups[groupID] then
        rematch.utils:HideWidgets()
        rematch.dialog:Hide()
        self.cursorType = C.CURSOR_TYPE_GROUP
        self.cursorID = groupID
        self.Group.Name:SetWidth(0)
        self.Group.Name:SetText(rematch.utils:GetFormattedGroupName(groupID))
        local nameWidth = self.Group.Name:GetStringWidth()

        if nameWidth > 120 then
            self.Group.Name:SetWidth(120)
            nameWidth = 120
        end

        self.Group:SetWidth(nameWidth+6+4+18+4)
        self.Group.Icon:SetTexture(rematch.savedGroups[groupID].icon or C.EMPTY_ICON)
        self.Team:Hide()
        self.Group:Show()

        if rematch.layout:GetMode()~=0 and rematch.layout:GetView()~="teams" then
            rematch.layout:ChangeView("teams")
        end

        if rematch.teamsPanel.List:IsSearching() then
            rematch.teamsPanel.Top.SearchBox.Clear:Click()
        end

        rematch.teamsPanel.List:CollapseAllHeaders()
        rematch.teamsPanel.List:LockHeaders()
        self:Show()
        self:ShowGlowFrame(rematch.teamsPanel.List)
        PlaySound(C.SOUND_DRAG_START)

        if fromDrag and not settings.ClickToDrag then
            rematch.events:Register(self,"GLOBAL_MOUSE_UP",self.GLOBAL_MOUSE_UP)
        end

        rematch.teamsPanel.List:Select("Moving",groupID)
    end
end

function rematch.dragFrame:PickupTeam(teamID,fromDrag)
    ClearCursor()

    if rematch.savedTeams[teamID] then
        rematch.utils:HideWidgets()
        rematch.dialog:Hide()
        self.cursorType = C.CURSOR_TYPE_TEAM
        self.cursorID = teamID

        for i=1,3 do
            local petID = rematch.savedTeams[teamID].pets[i]
            local petInfo = rematch.petInfo:Fetch(petID)
            self.Team.Pets[i]:SetTexture(petInfo.icon)
            self.Team.Pets[i]:SetDesaturated(petInfo.idType=="species")
        end

        self.Group:Hide()
        self.Team:Show()

        if rematch.teamsPanel.List:IsSearching() then
            rematch.teamsPanel.Top.SearchBox.Clear:Click()
            rematch.teamsPanel.List:CollapseAllHeaders()
        else
            rematch.teamsPanel.List:CollapseAllButData(teamID)
        end

        rematch.teamsPanel.List:LockHeaders()
        self:Show()
        self:ShowGlowFrame(rematch.teamsPanel.List)
        PlaySound(C.SOUND_DRAG_START)

        if fromDrag and not settings.ClickToDrag then
            rematch.events:Register(self,"GLOBAL_MOUSE_UP",self.GLOBAL_MOUSE_UP)
        end

        rematch.teamsPanel.List:Select("Moving",teamID)
    end
end

function rematch.dragFrame:ShowGlowFrame(parent)
    self.GlowFrame:SetPoint("TOPLEFT",parent,"TOPLEFT")
    self.GlowFrame:SetPoint("BOTTOMRIGHT",parent,"BOTTOMRIGHT")
    self.GlowFrame.GlowLine:Hide()

    if rematch.layout:GetMode()==1 then
        self.GlowFrame.GlowLine:SetWidth(C.LIST_BUTTON_WIDE_WIDTH-2)
    else
        self.GlowFrame.GlowLine:SetWidth(C.LIST_BUTTON_NORMAL_WIDTH-2)
    end

    self.GlowFrame.GlowLine.Animation:Play()
    self.GlowFrame.GlowArea.Animation:Play()
    self.GlowFrame:SetScript("OnUpdate",self.GlowFrame.OnUpdate)
    self.GlowFrame:Show()
end

function rematch.dragFrame.GlowFrame:OnUpdate(elapsed)
    local cursorType,cursorID = rematch.dragFrame:GetCursorInfo()
    local focus = GetMouseFoci()[1]

    if not focus then
        return
    end

    local cursorX,cursorY = GetCursorPosition()
    local scale = focus:GetEffectiveScale()
    local centerX,centerY = focus:GetCenter()
    local showGlowLine = false
    local showGlowArea = false
    local isMouseOver = MouseIsOver(self)
    self.GlowLine.direction = nil

    if cursorType==C.CURSOR_TYPE_GROUP and isMouseOver then
        if focus and focus.groupID then
            if rematch.dragFrame:IsCombineGroupKeyUsed() then
                self.GlowArea:SetPoint("TOPLEFT",focus,"TOPLEFT")
                self.GlowArea:SetPoint("BOTTOMRIGHT",focus,"BOTTOMRIGHT")
                showGlowArea = true
            else
                if (cursorY/scale)>centerY then
                    self.GlowLine:SetPoint("CENTER",focus,"TOP")
                    self.GlowLine.direction = C.DRAG_DIRECTION_PREV
                else
                    self.GlowLine:SetPoint("CENTER",focus,"BOTTOM")
                    self.GlowLine.direction = C.DRAG_DIRECTION_NEXT
                end

                showGlowLine = true
            end
        elseif focus==rematch.teamsPanel.List.CaptureButton then
            if not rematch.dragFrame:IsCombineGroupKeyUsed() then
                local lastListButton = rematch.teamsPanel.List:GetLastListButton()

                if lastListButton and lastListButton.groupID then
                    self.GlowLine:SetPoint("CENTER",lastListButton,"BOTTOM")
                else
                    self.GlowLine:SetPoint("CENTER",self,"TOP")
                end

                self.GlowLine.direction = C.DRAG_DIRECTION_END
                showGlowLine = true
            end
        end
    elseif cursorType==C.CURSOR_TYPE_TEAM and isMouseOver then
        if focus and focus.teamID then
            if (cursorY/scale)>centerY then
                self.GlowLine:SetPoint("CENTER",focus,"TOP")
                self.GlowLine.direction = C.DRAG_DIRECTION_PREV
            else
                self.GlowLine:SetPoint("CENTER",focus,"BOTTOM")
                self.GlowLine.direction = C.DRAG_DIRECTION_NEXT
            end

            showGlowLine = true
        elseif focus and focus.groupID then
            self.GlowArea:SetPoint("TOPLEFT",focus,"TOPLEFT")
            self.GlowArea:SetPoint("BOTTOMRIGHT",focus,"BOTTOMRIGHT")
            showGlowArea = true
        end
    end

    self.GlowLine:SetShown(showGlowLine)
    self.GlowArea:SetShown(showGlowArea)
end

function rematch.dragFrame:HandleReceiveDrag(button,mouseButton)
    local cursorType,cursorID = self:GetCursorInfo()

    if not cursorType then
        return false
    end

    if mouseButton=="RightButton" then
        self:ClearCursor()

        return true
    end

    local direction = self:GetCursorDirection()

    if cursorType==C.CURSOR_TYPE_GROUP then
        if button.groupID then
            PlaySound(C.SOUND_DRAG_STOP)
            rematch.dragFrame:ReceiveGroupToGroup(cursorID,button.groupID,direction)

            return true
        elseif direction==C.DRAG_DIRECTION_END then
            PlaySound(C.SOUND_DRAG_STOP)
            rematch.dragFrame:ReceiveGroupToCapture(cursorID)

            return true
        end
    elseif cursorType==C.CURSOR_TYPE_TEAM then
        if button.groupID then
            PlaySound(C.SOUND_DRAG_STOP)
            rematch.dragFrame:ReceiveTeamToGroup(cursorID,button.groupID)

            return true
        elseif button.teamID then
            PlaySound(C.SOUND_DRAG_STOP)
            rematch.dragFrame:ReceiveTeamToTeam(cursorID,button.teamID,direction)

            return true
        end
    end

    return false
end

function rematch.dragFrame:ReceiveGroupToGroup(cursorID,groupID,direction)

    if cursorID==groupID then
        rematch.dragFrame:ClearCursor()
        rematch.teamsPanel.List:BlingData(cursorID)
    elseif rematch.dragFrame:IsCombineGroupKeyUsed() then
        rematch.dialog:ShowDialog("CombineGroups",{fromID=cursorID,toID=groupID})
        rematch.dragFrame:ClearCursor()
    elseif direction then
        rematch.utils:TableRemoveByValue(settings.GroupOrder,cursorID)

        if groupID then
            for i=1,#settings.GroupOrder do
                if settings.GroupOrder[i]==groupID then
                    if direction==C.DRAG_DIRECTION_PREV then
                        tinsert(settings.GroupOrder,i,cursorID)
                    elseif direction==C.DRAG_DIRECTION_NEXT then
                        tinsert(settings.GroupOrder,i+1,cursorID)
                    end

                    break
                end
            end
        end

        if not groupID or direction==C.DRAG_DIRECTION_END then
            tinsert(settings.GroupOrder,cursorID)
        end

        rematch.dragFrame:ClearCursor()
        rematch.teamsPanel:Update()
        rematch.teamTabs:Update()
        rematch.teamsPanel.List:BlingData(cursorID)
    end
end

function rematch.dragFrame:ReceiveGroupToCapture(cursorID)
    self:ReceiveGroupToGroup(cursorID,nil,C.DRAG_DIRECTION_END)
end

function rematch.dragFrame:ReceiveTeamToGroup(cursorID,groupID,noBling)
    local teamName = rematch.utils:GetFormattedTeamName(cursorID)
    local team = rematch.savedTeams[cursorID]
    local teamMoved = false

    if team and team.groupID==groupID then
        rematch.dragFrame:ClearCursor()
    elseif team then
        if groupID=="group:favorites" then
            team.homeID = team.groupID
            team.favorite = true
        elseif team.groupID=="group:favorites" then
            team.homeID = nil
            team.favorite = nil
        end

        team.groupID = groupID
        rematch.dragFrame:ClearCursor()
        rematch.savedTeams:TeamsChanged(true)
        teamMoved = true
    end

    if not noBling then
        rematch.teamsPanel.List:BlingData(groupID)
    end

    if settings.EchoTeamDrag and teamMoved then
        rematch.utils:Write(teamName,"moved to",rematch.utils:GetFormattedGroupName(groupID))
    end
end

function rematch.dragFrame:ReceiveTeamToTeam(cursorID,teamID,direction)
    local team = rematch.savedTeams[cursorID]
    local group = rematch.savedGroups[team.groupID]

    if cursorID==teamID then
        rematch.dragFrame:ClearCursor()
    else
        if group.sortMode==C.GROUP_SORT_ALPHA or group.sortMode==C.GROUP_SORT_WINS then
            group.sortMode = C.GROUP_SORT_CUSTOM
        end

        rematch.utils:TableRemoveByValue(group.teams,cursorID)

        if teamID then
            for i=1,#group.teams do
                if group.teams[i]==teamID then
                    if direction==C.DRAG_DIRECTION_PREV then
                        tinsert(group.teams,i,cursorID)
                    elseif direction==C.DRAG_DIRECTION_NEXT then
                        tinsert(group.teams,i+1,cursorID)
                    end

                    break
                end
            end

            rematch.dragFrame:ClearCursor()
            rematch.teamsPanel:Update()
        end
    end

    rematch.teamsPanel.List:BlingData(cursorID)
end

function rematch.dragFrame:IsCombineGroupKeyUsed(key)
    local combineKey = settings.CombineGroupKey

    if not key then
        key = (IsAltKeyDown() and "ALT") or (IsShiftKeyDown() and "SHIFT") or (IsControlKeyDown() and "CTRL")
    end

    if combineKey=="None" then
        return false
    elseif combineKey=="Alt" then
        return key=="LALT" or key=="RALT" or key=="ALT"
    elseif combineKey=="Shift" then
        return key=="LSHIFT" or key=="RSHIFT" or key=="SHIFT"
    elseif combineKey=="Ctrl" then
        return key=="LCTRL" or key=="RCTRL" or key=="CTRL"
    end
end
