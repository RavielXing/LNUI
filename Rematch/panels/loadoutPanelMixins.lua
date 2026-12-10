local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
RematchAbilityBarButtonMixin = {}

function RematchAbilityBarButtonMixin:OnEnter()

    if not self.isFlyoutAbility and not self.noClick and rematch.utils:IsJournalUnlocked() then
        local arrow = self:GetParent():GetParent():GetParent().FlyoutArrow
        arrow:SetParent(self)

        if arrow.direction=="LEFT" then
            arrow:SetPoint("CENTER",self,"LEFT",-3,1)
        elseif arrow.direction=="BOTTOM" then
            arrow:SetPoint("CENTER",self,"BOTTOM",2,-4)
        end

        arrow:Show()
    end

    rematch.textureHighlight:Show(self.Icon)
    rematch.abilityTooltip:ShowTooltip(self,self.petID,self.abilityID,rematch.frame)
end

function RematchAbilityBarButtonMixin:OnLeave()

    if not self.isFlyoutAbility and not self.noClick then
        local arrow = self:GetParent():GetParent():GetParent().FlyoutArrow
        arrow:Hide()
    end

    rematch.textureHighlight:Hide()
    rematch.abilityTooltip:Hide()
end

function RematchAbilityBarButtonMixin:OnMouseDown()

    if rematch.utils:IsJournalUnlocked() then
        rematch.textureHighlight:Hide()
    end
end

function RematchAbilityBarButtonMixin:OnMouseUp()

    if self:IsMouseMotionFocus() and rematch.utils:IsJournalUnlocked() then
        rematch.textureHighlight:Show(self.Icon)
    end
end

function RematchAbilityBarButtonMixin:OnClick(button)

    if self.noClick or rematch.utils:IsJournalLocked() then
        return
    elseif rematch.utils:HandleSpecialAbilityClicks(self.abilityID,self:GetParent().petID) then
        return
    elseif button=="RightButton" then
        rematch.menus:Show("AbilityMenu",self,self.abilityID,"cursor")

        return
    elseif self.isFlyoutAbility then
        local flyout = self:GetParent()

        if self.isUsable and self.abilityID then
            local flyout = self:GetParent()
            C_PetJournal.SetAbility(flyout.petSlot,flyout.abilitySlot,self.abilityID)
            flyout:Hide()
        end
    else
        local abilityBar = self:GetParent()
        local loadout = abilityBar:GetParent()
        local panel = loadout:GetParent()
        local flyout = panel.AbilityFlyout
        local petSlot = loadout:GetID()
        local petID = loadout.petID

        if flyout.petSlot==petSlot and flyout.abilitySlot==self:GetID() and flyout:IsVisible() then
            flyout:Hide()
        else
            flyout.petSlot = petSlot
            flyout.abilitySlot = self:GetID()
            flyout.anchoredTo = self
            flyout:SetParent(abilityBar)

            if flyout.horizontal then
                flyout:SetPoint("TOP",self,"BOTTOM",0,-3)
            else
                flyout:SetPoint("RIGHT",self,"LEFT",-1,0)
            end

            flyout:FillAbilityFlyout(petSlot,self:GetID())
            flyout:Show()
        end
    end
end
