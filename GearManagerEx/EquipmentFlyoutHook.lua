local _, addon = ...
local L = addon.L

if EquipmentFlyout_CreateButton then
    hooksecurefunc("EquipmentFlyout_CreateButton", function()
        for _, button in ipairs(EquipmentFlyoutFrame.buttons) do
            if not button:GetScript("PreClick") then
                button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                button:SetScript("PreClick", function(self, button)
                    if button ~= "RightButton" then return end
                    if ( self.location == EQUIPMENTFLYOUT_IGNORESLOT_LOCATION ) then
                        return
                    elseif ( self.location == EQUIPMENTFLYOUT_UNIGNORESLOT_LOCATION ) then
                        return
                    elseif ( self.location == EQUIPMENTFLYOUT_PLACEINBAGS_LOCATION ) then
                        return
                    else
                        local player, bank, bags, voidStorage, slot, bag = EquipmentManager_UnpackLocation(self.location);
                        if bank then
                            self.location = nil
                            if not bags then
                                ClearCursor();
                                PickupInventoryItem(slot)
                                if CursorHasItem() then
                                    for i = 0, NUM_BAG_SLOTS do
                                        local free = GetContainerNumFreeSlots(i)
                                        if free > 0 then
                                            if i == 0 then
                                                PutItemInBackpack()
                                            else
                                                PutItemInBag(ContainerIDToInventoryID(i))
                                            end
                                            break
                                        end
                                    end
                                    if CursorHasItem() then
                                        ClearCursor()
                                    end
                                end
                            else
                                UseContainerItem(bag, slot)
                            end
                        end
                    end
                end)

                local labelBank = button:CreateFontString(nil, "OVERLAY")
                button.labelBank = labelBank
                labelBank:SetPoint("BOTTOM", button, "BOTTOM", 0, 0)
                local font = ChatFontNormal:GetFont()
                labelBank:SetFont(font, 10, "OUTLINE")
                labelBank:SetText(L["bank"])
                labelBank:Hide()
            end
        end
    end)

    if EquipmentFlyout_UpdateItems then
        local function EquipmentFlyout_DisplayButton(button, paperDollItemSlot)
            button.labelBank:Hide()
            if type(button.location) == "table" then
                return
            end
            if ( button.location == EQUIPMENTFLYOUT_IGNORESLOT_LOCATION ) then
                return
            elseif ( button.location == EQUIPMENTFLYOUT_UNIGNORESLOT_LOCATION ) then
                return
            elseif ( button.location == EQUIPMENTFLYOUT_PLACEINBAGS_LOCATION ) then
                return
            elseif button.location then
                local player, bank, bags, voidStorage, slot, bag = EquipmentManager_UnpackLocation(button.location);
                if bank then
                    button.labelBank:Show()
                end
            end
        end

        hooksecurefunc("EquipmentFlyout_UpdateItems", function()
            local flyout = EquipmentFlyoutFrame;
            local buttons = flyout.buttons;
            for i, button in ipairs(buttons) do
                if button:IsShown() then
                    EquipmentFlyout_DisplayButton(button)
                end
            end
        end)
    end
end
