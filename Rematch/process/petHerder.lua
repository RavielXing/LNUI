local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.petHerder = {}

local actionID

local function updateDialogText()
    local canvas = rematch.dialog.Canvas
    local actionID = rematch.petHerder:GetActionID()
    if actionID then
        canvas.Text:SetText(rematch.utils:GetFormattedActionName(actionID))
        canvas.Text2:SetText(L["Now click on pets in the pet list to use this action on the pets"])
        canvas.Text2:SetTextColor(1,0.82,0)
        canvas.Help:SetTextColor(0.85,0.85,0.85)
    else
        canvas.Text:SetText(L["Pick an action to use on multiple pets"])
        canvas.Text2:SetText(L["Then click on pets in the pet list to use this action on the pets"])
        canvas.Text2:SetTextColor(0.5,0.5,0.5)
        canvas.Help:SetTextColor(0.5,0.5,0.5)
    end
end

rematch.events:Register(rematch.petHerder,"PLAYER_LOGIN",function(self)

	rematch.dialog:Register("PetHerder",{
		title = L["Pet Herder"],
		accept = L["Done"],
		layouts = {
			Default = {"Text","PetHerderPicker","Text2","Help"},
			Cage = {"Text","PetHerderPicker","Text2","CheckButton","Help"}
		},
		refreshFunc = function(self,info,subject,firstRun)
			if firstRun then
                ClearCursor()
                updateDialogText()
                rematch.petHerder:SetActionID(nil)
				self.PetHerderPicker:Update()
				self.CheckButton:SetText(L["Allow caging pets in a team"])
				self.Help:SetText(L["When the cursor changes to a \124TInterface\\Cursor\\Crosshairs:16\124t over a pet, click the pet to use the chosen action"])
			end
		end,
		changeFunc = function(self,info,subject)
            updateDialogText()
			local actionID = rematch.petHerder:GetActionID()
			local dialogLayout = rematch.dialog:GetOpenLayout()
			if actionID=="cage" and dialogLayout~="Cage" then
				rematch.dialog:ChangeLayout("Cage")
			elseif actionID~="cage" and dialogLayout~="Default" then
				rematch.dialog:ChangeLayout("Default")
			else 
				rematch.dialog:Resize()
                rematch.frame:Update() 
			end
		end,
	})

end)

function rematch.petHerder:SetActionID(newActionID)
    actionID = newActionID or nil
end

function rematch.petHerder:GetActionID()
    return actionID
end

function rematch.petHerder:IsTargeting()
    return self:GetActionID() and rematch.dialog:GetOpenDialog()=="PetHerder"
end

function rematch.petHerder:SetCursorForPetID(petID)
    local actionID = rematch.petHerder:GetActionID()
    local petInfo = rematch.petInfo:Fetch(petID)
    if not petID then
        SetCursor(nil)
    elseif (actionID=="leveling" and petInfo.isOwned and petInfo.canBattle and petInfo.level and petInfo.level<25) or (actionID=="cage" and petInfo.isOwned and petInfo.isTradable and not petInfo.isInjured and not petInfo.isSlotted and (not petInfo.inTeams or rematch.dialog.Canvas.CheckButton:GetChecked())) or (actionID=="favorite" and petInfo.idType=="pet") or (actionID=="marker:0" and petInfo.marker) or (actionID~="leveling" and actionID~="cage" and actionID~="favorite" and actionID~="marker:0") then
        SetCursor("Interface\\Cursor\\Crosshairs")
    else
        SetCursor("Interface\\Cursor\\UnableCrosshairs")
    end
end

function rematch.petHerder:HerdPetID(petID)
    local actionID = rematch.petHerder:GetActionID()
    local petInfo = rematch.petInfo:Fetch(petID)
    local speciesID = petInfo.speciesID

    if not actionID or not petInfo.isValid then
        return
    end

    local markerID = tonumber(actionID:match("marker:(%d+)"))

    local needsUpdate 
    local warning 

    if actionID=="cage" then
        if petInfo.idType~="pet" then
            warning = L["You don't own this pet"]
        elseif petInfo.isInjured then
            warning = L["Injured pets can't be caged"]
        elseif petInfo.isSlotted then
            warning = L["Slotted pets can't be caged"]
        elseif not petInfo.isTradable then
            warning = L["This pet is not tradable"]
        elseif petInfo.inTeams and not rematch.dialog.Canvas.CheckButton:GetChecked() then
            warning = L["This pet is in a team"]
        else
            C_PetJournal.CagePetByID(petID)
        end
    elseif actionID=="favorite" then
        if petInfo.idType~="pet" then
            warning = L["You don't own this pet"]
        else
            C_PetJournal.SetFavorite(petID,petInfo.isFavorite and 0 or 1)
            needsUpdate = true
        end
    elseif actionID=="leveling" then
        if petInfo.idType~="pet" then
            warning = L["You don't own this pet"]
        elseif not (petInfo.isOwned and petInfo.canBattle and petInfo.level and petInfo.level<25) then
            warning = L["This pet can't level"]
        elseif petInfo.isLeveling then
            rematch.queue:RemovePetID(petID)
            needsUpdate = true
        else
            rematch.queue:AddPetID(petID)
            needsUpdate = true
        end
    elseif actionID=="marker:0" and speciesID then
        if petInfo.marker then
            settings.PetMarkers[speciesID] = nil
            needsUpdate = true
        else
            warning = L["This pet has no pet tag"]
        end
    elseif markerID and markerID>=1 and markerID<=8 and speciesID then
        if petInfo.marker==markerID then
            settings.PetMarkers[speciesID] = nil
        else
            settings.PetMarkers[speciesID] = markerID
        end
        needsUpdate = true
    end

    if warning then
        rematch.tooltip:ShowSimpleTooltip(self,nil,warning,"cursor")            
    end
    if needsUpdate then
        rematch.filters:ForceUpdate()
        rematch.frame:Update()   
    end

end
