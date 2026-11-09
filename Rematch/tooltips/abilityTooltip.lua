local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.abilityTooltip = RematchAbilityTooltip

rematch.events:Register(rematch.abilityTooltip,"PLAYER_LOGIN",function(self)
	local font,size,flag = self.Top.Name:GetFont()
	self.Top.Name:SetFont(font,size+2,flag)

    self.Hints.StrongVs:SetText(L["Vs"])
    self.Hints.WeakVs:SetText(L["Vs"])

    rematch.tooltipManager:AddBehavior(self) 
end)

function rematch.abilityTooltip:Update(petID,abilityID)
    local petInfo = rematch.petInfo:Fetch(petID)
    if petInfo.isSpecialType or not petInfo.abilityList or #petInfo.abilityList==0 or not abilityID then
        return 
    end
    local _,name,icon,maxCooldown,unparsedDescription,numTurns,petType,noHints = C_PetBattles.GetAbilityInfoByID(abilityID)
    local suffix = PET_TYPE_SUFFIX[petType]
    if not suffix then
        return 
    end
    local tooltip = FloatingPetBattleAbilityTooltip
    local maxHealth,power,speed = petInfo.maxHealth or 100, petInfo.power or 0, petInfo.speed or 0
    FloatingPetBattleAbility_Show(abilityID,maxHealth,power,speed)


    self.Top.Name:SetText(name)
    self.Top.AbilityIcon:SetTexture(icon)
    self.Top.TypeIcon:SetTexture("Interface\\Icons\\Icon_PetFamily_"..suffix)

    local yoff = -C.ABILITY_TOOLTIP_OUTER_PADDING

    local hasDuration = tooltip.Duration:IsVisible()
    if hasDuration then
        self.Details.Duration:SetText(tooltip.Duration:GetText())
        self.Details.Duration:SetPoint("TOP",0,yoff)
        self.Details.Duration:Show()
        yoff = yoff - self.Details.Duration:GetStringHeight() - C.ABILITY_TOOLTIP_INNER_PADDING
    else
        self.Details.Duration:Hide()
    end

    local hasCooldown = tooltip.MaxCooldown:IsVisible()
    if hasCooldown then
        self.Details.Cooldown:SetText(tooltip.MaxCooldown:GetText())
        self.Details.Cooldown:SetPoint("TOP",0,yoff)
        self.Details.Cooldown:Show()
        yoff = yoff - self.Details.Cooldown:GetStringHeight() - C.ABILITY_TOOLTIP_INNER_PADDING
    else
        self.Details.Cooldown:Hide()
    end

    local hasDescription = tooltip.Description:GetText()
    if hasDescription then
        self.Details.Description:SetText(tooltip.Description:GetText())
        self.Details.Description:SetPoint("TOP",0,yoff)
        self.Details.Description:Show()
        yoff = yoff - self.Details.Description:GetStringHeight() - C.ABILITY_TOOLTIP_INNER_PADDING
    else
        self.Details.Description:Hide()
    end

    if settings.ShowAbilityID then
        self.Details.AbilityID:SetText(format(L["\124TInterface\\WorldMap\\Gear_64Grey:16:16:0:0:64:64:8:56:6:57\124t %sAbility ID: %d"],C.HEX_GREY,abilityID))
        self.Details.AbilityID:SetPoint("TOP",0,yoff-2)
        self.Details.AbilityID:Show()
        yoff = yoff - self.Details.AbilityID:GetStringHeight() - C.ABILITY_TOOLTIP_INNER_PADDING
    else
        self.Details.AbilityID:Hide()
    end

    local backHeight = -yoff + C.ABILITY_TOOLTIP_OUTER_PADDING
    local backSize = min(self:GetWidth()-8,backHeight-8)

    if settings.AbilityBackground=="Icon" and backSize>32 then
        self.Details.IconBackground:SetTexture(icon)
        self.Details.FadeMask:SetSize(backSize,backSize)
        self.Details.IconBackground:SetSize(backSize,backSize)
        self.Details.IconBackground:Show()
    else
        self.Details.IconBackground:Hide()
    end

    if settings.AbilityBackground=="Type" and backSize>32 then
        self.Details.TypeBackground:SetTexture("Interface\\PetBattles\\PetIcon-"..suffix)
        self.Details.TypeBackground:SetSize(backSize,backSize)
        self.Details.TypeBackground:Show()
    else
        self.Details.TypeBackground:Hide()
    end

    if noHints then 
        self.Hints:Hide()
        self.Details:SetPoint("BOTTOM",0,4)
    else
        self.Hints:Show()
        self.Details:SetPoint("BOTTOM",self.Hints,"TOP")
        self.Hints.StrongType:SetTexture(tooltip.StrongAgainstType1:GetTexture())
        self.Hints.WeakType:SetTexture(tooltip.WeakAgainstType1:GetTexture())
    end

    tooltip:Hide() 

    height = self.Top:GetHeight() + -yoff + C.ABILITY_TOOLTIP_OUTER_PADDING + (noHints and 0 or self.Hints:GetHeight()) + 2
    self:SetHeight(height)

    return true 
end

function rematch.abilityTooltip:ShowTooltip(anchorTo,petID,abilityID,reference)
    if not reference then
        reference = UIParent
    end
    if rematch.abilityTooltip:Update(petID,abilityID) then
        local corner,opposite = rematch.utils:GetCorner(rematch.utils:GetFrameForReference(reference),UIParent)
        rematch.abilityTooltip:ClearAllPoints()
        rematch.abilityTooltip:SetPoint(corner,anchorTo,opposite)
        rematch.abilityTooltip:Show()
    end
end
