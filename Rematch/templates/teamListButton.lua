local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
RematchHeaderTeamListButtonMixin = {}

function RematchHeaderTeamListButtonMixin:OnEnter()
    local list = self:GetParent():GetParent():GetParent()

    if not list:IsHeadersLocked() then
        rematch.textureHighlight:Show(self.Back,self.ExpandIcon)
    end

    if list.HeaderOnEnter then
        list.HeaderOnEnter(self)
    end
end

function RematchHeaderTeamListButtonMixin:OnLeave()
    local list = self:GetParent():GetParent():GetParent()
    rematch.textureHighlight:Hide()

    if list.HeaderOnLeave then
        list.HeaderOnLeave(self)
    end
end

function RematchHeaderTeamListButtonMixin:OnMouseDown()
    local list = self:GetParent():GetParent():GetParent()
    rematch.textureHighlight:Hide()

    if list.HeaderOnMouseDown then
        list.HeaderOnMouseDown(self)
    end
end

function RematchHeaderTeamListButtonMixin:OnMouseUp()
    local list = self:GetParent():GetParent():GetParent()

    if self:IsMouseMotionFocus() and not list:IsHeadersLocked() then
        rematch.textureHighlight:Show(self.Back,self.ExpandIcon)
    end

    if list.HeaderOnMouseUp then
        list.HeaderOnMouseUp(self)
    end
end

function RematchHeaderTeamListButtonMixin:OnClick(button)
    local list = self:GetParent():GetParent():GetParent()

    if list.HeaderOnClick then
        list.HeaderOnClick(self,button)
    end
end

function RematchHeaderTeamListButtonMixin:OnDragStart()
    local list = self:GetParent():GetParent():GetParent()

    if list.HeaderOnDragStart then
        list.HeaderOnDragStart(self)
    end
end

function RematchHeaderTeamListButtonMixin:Fill(id)
    local idType = rematch.utils:GetIDType(id)

    if idType=="group" then
        self:FillGroup(id)
    elseif idType=="header" then
        self:FillHeader(id)
    end
end

function RematchHeaderTeamListButtonMixin:FillGroup(groupID)
    self.groupID = groupID
    self.headerID = nil
    self:SetBack()
    local group = groupID and rematch.savedGroups[groupID]

    if not group then
        return
    end

    if self.ExpandIcon then
        local list = self:GetParent():GetParent():GetParent()
        self:SetExpanded(list:IsHeaderExpanded(self.groupID),list:IsSearching() or list:IsHeadersLocked())
    end

    self.Text:SetText(rematch.utils:GetFormattedGroupName(groupID))
    local xoff = -4

    if group.icon then
        self.Icon:SetTexture(group.icon)
        self.Icon:Show()
        self.Border:Show()
        xoff = xoff - 18 - 1
    else
        self.Icon:Hide()
        self.Border:Hide()
    end

    local badgesWidth = rematch.badges:AddBadges(self.Badges,"groups",groupID,"RIGHT",self.Icon,"LEFT",-2,0,-1)
    xoff = xoff - badgesWidth
    self.Text:SetPoint("BOTTOMRIGHT",xoff,2)
end

function RematchHeaderTeamListButtonMixin:FillHeader(headerID)
    self.headerID = headerID
    self.groupID = nil
    self:SetBack()
    local list = self:GetParent():GetParent():GetParent()
    self:SetExpanded(list:IsHeaderExpanded(self.headerID),list:IsSearching() or list:IsHeadersLocked())
    self.Text:SetText(rematch.utils:GetFormattedHeaderName(headerID))
    rematch.badges:ClearBadges(self.Badges)
    self.Icon:Hide()
    self.Border:Hide()
end

RematchCommonTeamListButtonMixin = {}

function RematchCommonTeamListButtonMixin:OnEnter()
    local list = self:GetParent():GetParent():GetParent()
    rematch.textureHighlight:Show(self.Back)

    if list.TeamOnEnter then
        list.TeamOnEnter(self)
    end

    if rematch.dialog:GetOpenLayout()=="Herding" then
        SetCursor("Interface\\Cursor\\Crosshairs")
    end

    if not settings.HideTruncatedTooltips and self.Name:IsTruncated() then
        rematch.tooltip:ShowSimpleTooltip(self,nil,self.Name:GetText() or "","BOTTOM",self.Name,"TOP",0,5,true)
    end
end

function RematchCommonTeamListButtonMixin:OnLeave()
    local list = self:GetParent():GetParent():GetParent()
    rematch.textureHighlight:Hide()

    if list.TeamOnLeave then
        list.TeamOnLeave(self)
    end

    SetCursor(nil)
    rematch.tooltip:Hide()
end

function RematchCommonTeamListButtonMixin:OnMouseDown()
    local list = self:GetParent():GetParent():GetParent()
    rematch.textureHighlight:Hide()

    if list.TeamOnMouseDown then
        list.TeamOnMouseDown(self)
    end
end

function RematchCommonTeamListButtonMixin:OnMouseUp()
    local list = self:GetParent():GetParent():GetParent()

    if self:IsMouseMotionFocus() then
        rematch.textureHighlight:Show(self.Back)
    end

    if list.TeamOnMouseUp then
        list.TeamOnMouseUp(self)
    end
end

function RematchCommonTeamListButtonMixin:OnClick(button)

    if rematch.dialog:GetOpenLayout()=="Herding" then
        rematch.dragFrame:ReceiveTeamToGroup(self.teamID,settings.LastSelectedGroup,true)

        return
    end

    local list = self:GetParent():GetParent():GetParent()

    if list.TeamOnClick then
        list.TeamOnClick(self,button)
    end
end

function RematchCommonTeamListButtonMixin:OnDragStart()
    local list = self:GetParent():GetParent():GetParent()

    if list.TeamOnDragStart then
        list.TeamOnDragStart(self)
    end
end

RematchNormalTeamListButtonMixin = {}

function RematchNormalTeamListButtonMixin:Fill(id)
    local idType = rematch.utils:GetIDType(id)

    if idType=="team" and rematch.savedTeams[id] then
        self:FillTeam(id)
    elseif idType=="target" then
        self:FillTarget(id)
    end
end

function RematchNormalTeamListButtonMixin:FillTeam(teamID)
    local left = 0
    local right = -C.TEAM_LIST_RIGHT_PADDING
    local row1Right = right
    local row2Right = right
    self.targetID = nil
    local team = rematch.savedTeams[teamID]

    if not team then
        self.teamID = nil

        return
    else
        self.teamID = teamID
    end

    rematch.rebuild:ValidateTeamID(teamID)
    self.Border:ClearAllPoints()
    self.Border:SetPoint("LEFT")
    local coords = C.PET_BORDER_TEXCOORDS[C.TEAM_SIZE_NORMAL][3]
    self.Border:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
    self.Border:SetWidth(coords[5])
    self.Border:Show()

    for i=1,3 do
        local petInfo = rematch.petInfo:Fetch(team.pets[i])
        self.Pets[i]:ClearAllPoints()
        self.Pets[i]:SetPoint("TOPLEFT",(i-1)*29+2,-2)
        self.Pets[i].petID = team.pets[i]
        self.Pets[i]:SetTexture(petInfo.icon)
        self.Pets[i]:SetDesaturated(petInfo.idType=="species" or not petInfo.isValid)
        self.Pets[i]:Show()
    end

    left = left + coords[5] + 1
    self.Back:SetPoint("TOPLEFT",left,-1)
    self.Back:SetPoint("BOTTOMRIGHT")
    self.Favorite:SetShown(team.favorite and true or false)

    if not settings.HideNotesBadges and team.notes then
        self.NotesButton:SetPoint("RIGHT",row1Right,0)
        self.NotesButton:Show()
        row1Right = row1Right - 21
    else
        self.NotesButton:Hide()
    end

    local badgesWidth = rematch.badges:AddBadges(self.Badges,"teams",teamID,"TOPRIGHT",self,"TOPRIGHT",row1Right,-8,-1)
    row1Right = row1Right - badgesWidth

    if settings.HideWinRecord or not team.winrecord or (team.winrecord.battles or 0)==0 then
        self.Wins:Hide()
    else
        local percent = floor(0.5+(team.winrecord.wins or 0)*100/(team.winrecord.battles or 0.1))
        self.Wins:SetText(settings.AlternateWinRecord and format("%d-%d",(team.winrecord.wins or 0),(team.winrecord.losses or 0)) or format("%d%%",percent))

        if percent >= 60 then
            self.Wins:SetTextColor(0.25,0.75,0.25)
        elseif percent <= 40 then
            self.Wins:SetTextColor(1,0.25,0.25)
        else
            self.Wins:SetTextColor(1,0.82,0)
        end

        self.Wins:Show()
        row2Right = row2Right - self.Wins:GetStringWidth() - 2
    end

    right = min(row1Right,row2Right) - 1
    left = left + 4
    local name = rematch.utils:GetFormattedTeamName(teamID)
    local subName = team.targets and team.targets[1] and rematch.targetInfo:GetNpcName(team.targets[1])

    if subName and (subName==team.name or subName==C.CACHE_RETRIEVING)then
        subName = nil
    end

    self:FillNames(name,subName,left,right)
end

function RematchNormalTeamListButtonMixin:FillTarget(targetID)
    local left = C.TEAM_LIST_LEFT_PADDING
    local right = 0
    local npcID = rematch.targetInfo:GetNpcID(targetID)
    local pets = rematch.targetInfo:GetNpcPets(npcID)
    local numPets = max(1,rematch.targetInfo:GetNumPets(npcID))
    self.targetID = targetID
    self.teamID = nil
    self.Border:ClearAllPoints()
    self.Border:SetPoint("RIGHT")
    local coords = C.PET_BORDER_TEXCOORDS[C.TEAM_SIZE_NORMAL][numPets]

    if coords then
        self.Border:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
        self.Border:SetWidth(coords[5])
        self.Border:Show()

        for i=1,numPets do
            local petInfo = rematch.petInfo:Fetch(pets[i])
            self.Pets[i]:ClearAllPoints()
            self.Pets[i]:SetPoint("TOPRIGHT",-(numPets-i)*29-2,-2)
            self.Pets[i].petID = pets[i]
            self.Pets[i]:SetTexture(petInfo.icon)

            if petInfo.idType=="unnotable" then
                local displayID = rematch.targetInfo:GetNpcDisplayID(npcID)

                if displayID then
                    SetPortraitTextureFromCreatureDisplayID(self.Pets[i],displayID)
                end
            end

            self.Pets[i]:Show()
        end

        for i=numPets+1,3 do
            self.Pets[i]:Hide()
        end

        right = right - coords[5] - 1
    else
        self.Border:Hide()

        for i=1,3 do
            self.Pets[i]:Hide()
        end
    end

    self.Back:SetPoint("TOPLEFT",0,-1)
    self.Back:SetPoint("BOTTOMRIGHT",right,0)
    local badgesWidth = rematch.badges:AddBadges(self.Badges,"targets",npcID,"TOPRIGHT",self,"TOPRIGHT",right,-8,-1)
    right = right - badgesWidth
    local name = rematch.utils:GetFormattedTargetName(targetID)
    local subName = rematch.targetInfo:GetQuestName(npcID)

    if subName and (subName==rematch.targetInfo:GetNpcName(npcID) or subName==C.CACHE_RETRIEVING) then
        subName = nil
    end

    self:FillNames(name,subName,left,right)
    self.Favorite:Hide()
    self.NotesButton:Hide()
    self.Wins:Hide()
end

function RematchNormalTeamListButtonMixin:FillNames(name,subName,left,right)
    self.Name:SetHeight(0)
    self.Name:SetPoint("TOPLEFT",left,0)
    self.Name:SetPoint("TOPRIGHT",right,0)
    self.SubName:Hide()
    self.Name:SetText(name)
    local nameHeight = self.Name:GetStringHeight()
    local subNameHeight = 0

    if nameHeight > C.LIST_BUTTON_NORMAL_HEIGHT then
        self.Name:SetHeight(C.LIST_BUTTON_NORMAL_HEIGHT)
    else
        if subName then
            self.SubName:SetHeight(0)
            self.SubName:SetText(subName)
            subNameHeight = self.SubName:GetStringHeight()

            if nameHeight+subNameHeight+1 <= C.LIST_BUTTON_NORMAL_HEIGHT then
                self.SubName:Show()
                nameHeight = nameHeight+subNameHeight+1
            elseif nameHeight+12+1 <= C.LIST_BUTTON_NORMAL_HEIGHT then
                self.SubName:SetHeight(12)
                self.SubName:Show()
                nameHeight = nameHeight+12+1
            end
        end

        self.Name:SetPoint("TOPLEFT",left,-((44-nameHeight)/2))
        self.Name:SetPoint("TOPRIGHT",right,-((44-nameHeight)/2))
    end
end

RematchCompactTeamListButtonMixin = {}

function RematchCompactTeamListButtonMixin:Fill(id)
    local idType = rematch.utils:GetIDType(id)

    if idType=="team" and rematch.savedTeams[id] then
        self:FillTeam(id)
    elseif idType=="target" then
        self:FillTarget(id)
    end
end

function RematchCompactTeamListButtonMixin:FillTeam(teamID)
    local left = 0
    local right = -C.TEAM_LIST_RIGHT_PADDING
    self.targetID = nil
    local team = rematch.savedTeams[teamID]

    if not team then
        self.teamID = nil

        return
    else
        self.teamID = teamID
    end

    rematch.rebuild:ValidateTeamID(teamID)
    self.Border:ClearAllPoints()
    self.Border:SetPoint("LEFT")
    local coords = C.PET_BORDER_TEXCOORDS[C.TEAM_SIZE_COMPACT][3]
    self.Border:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
    self.Border:SetWidth(coords[5])
    self.Border:Show()

    for i=1,3 do
        local petInfo = rematch.petInfo:Fetch(team.pets[i])
        self.Pets[i]:ClearAllPoints()
        self.Pets[i]:SetPoint("LEFT",(i-1)*23+2,0)
        self.Pets[i].petID = team.pets[i]
        self.Pets[i]:SetTexture(petInfo.icon)
        self.Pets[i]:SetDesaturated(petInfo.idType=="species" or not petInfo.isValid)
        self.Pets[i]:Show()
    end

    left = left + coords[5] + 1
    self.Back:SetPoint("TOPLEFT",left,-1)
    self.Back:SetPoint("BOTTOMRIGHT")
    self.Favorite:SetShown(team.favorite and true or false)

    if settings.HideWinRecord or not team.winrecord or (team.winrecord.battles or 0)==0 then
        self.Wins:Hide()
    else
        local percent = floor(0.5+(team.winrecord.wins or 0)*100/(team.winrecord.battles or 0.1))
        self.Wins:SetText(settings.AlternateWinRecord and format("%d-%d",(team.winrecord.wins or 0),(team.winrecord.losses or 0)) or format("%d%%",percent))

        if percent >= 60 then
            self.Wins:SetTextColor(0.25,0.75,0.25)
        elseif percent <= 40 then
            self.Wins:SetTextColor(1,0.25,0.25)
        else
            self.Wins:SetTextColor(1,0.82,0)
        end

        self.Wins:Show()
        right = right - self.Wins:GetStringWidth() - 1
    end

    if not settings.HideNotesBadges and team.notes then
        self.NotesButton:SetPoint("RIGHT",right,0)
        self.NotesButton:Show()
        right = right - 21
    else
        self.NotesButton:Hide()
    end

    local badgesWidth = rematch.badges:AddBadges(self.Badges,"teams",teamID,"RIGHT",self,"RIGHT",right,0,-1)
    right = right - badgesWidth
    left = left + 4
    self.Name:SetPoint("LEFT",left,0)
    self.Name:SetPoint("RIGHT",right,0)
    self.Name:SetText(rematch.utils:GetFormattedTeamName(teamID))
end

function RematchCompactTeamListButtonMixin:FillTarget(targetID)
    local left = C.TEAM_LIST_LEFT_PADDING
    local right = 0
    local npcID = rematch.targetInfo:GetNpcID(targetID)
    local pets = rematch.targetInfo:GetNpcPets(npcID)
    local numPets = max(1,rematch.targetInfo:GetNumPets(npcID))
    self.targetID = targetID
    self.teamID = nil
    self.Border:ClearAllPoints()
    self.Border:SetPoint("RIGHT")
    local coords = C.PET_BORDER_TEXCOORDS[C.TEAM_SIZE_COMPACT][numPets]

    if coords then
        self.Border:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
        self.Border:SetWidth(coords[5])
        self.Border:Show()

        for i=1,numPets do
            local petInfo = rematch.petInfo:Fetch(pets[i])
            self.Pets[i]:ClearAllPoints()
            self.Pets[i]:SetPoint("RIGHT",-(numPets-i)*23-2,0)
            self.Pets[i].petID = pets[i]
            self.Pets[i]:SetTexture(petInfo.icon)

            if petInfo.idType=="unnotable" then
                local displayID = rematch.targetInfo:GetNpcDisplayID(npcID)

                if displayID then
                    SetPortraitTextureFromCreatureDisplayID(self.Pets[i],displayID)
                end
            end

            self.Pets[i]:Show()
        end

        for i=numPets+1,3 do
            self.Pets[i]:Hide()
        end

        right = right - coords[5] - 1
    else
        self.Border:Hide()

        for i=1,3 do
            self.Pets[i]:Hide()
        end
    end

    self.Back:SetPoint("TOPLEFT",0,-1)
    self.Back:SetPoint("BOTTOMRIGHT",right,0)
    local badgesWidth = rematch.badges:AddBadges(self.Badges,"targets",npcID,"RIGHT",self,"RIGHT",right,0,-1)
    right = right - badgesWidth
    self.Name:SetPoint("LEFT",left,0)
    self.Name:SetPoint("RIGHT",right,0)
    self.Name:SetText(rematch.utils:GetFormattedTargetName(targetID))
    self.Favorite:Hide()
    self.NotesButton:Hide()
    self.Wins:Hide()
end

RematchTeamListPetButtonMixin = {}

function RematchTeamListPetButtonMixin:OnEnter()
    rematch.textureHighlight:Show(self,self:GetParent().Back)
    rematch.cardManager:OnEnter(rematch.petCard,self:GetParent(),self.petID)
end

function RematchTeamListPetButtonMixin:OnLeave()
    rematch.textureHighlight:Hide()
    rematch.cardManager:OnLeave(rematch.petCard,self:GetParent(),self.petID)
end

function RematchTeamListPetButtonMixin:OnMouseDown()
    rematch.textureHighlight:Hide()
end

function RematchTeamListPetButtonMixin:OnMouseUp()

    if self:IsMouseMotionFocus() then
        rematch.textureHighlight:Show(self,self:GetParent().Back)
        rematch.cardManager:OnClick(rematch.petCard,self:GetParent(),self.petID)
    end
end
