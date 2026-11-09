
if C_AddOns.IsAddOnLoaded("cargBags_Nivaya") then




    function CargBagsNivaya_CIMIUpdateIcon(self)
        if not self or not self:GetParent() then return end
        if not CIMI_CheckOverlayIconEnabled() then
            self.CIMIIconTexture:SetShown(false)
            self:SetScript("OnUpdate", nil)
            return
        end
        local bag, slot = self:GetParent().bagID, self:GetParent().slotID
        CIMI_SetIcon(self, CargBagsNivaya_CIMIUpdateIcon, CanIMogIt:GetTooltipText(nil, bag, slot))
    end




    function CIMI_CargBagsNivayaAddFrame(event, addonName)
        local function LoadFrames()
            for i=0,NUM_CONTAINER_FRAMES do
                for j=1,CanIMogIt.MAX_CONTAINER_ITEMS do
                    local frame = _G["NivayaSlot"..(i*CanIMogIt.MAX_CONTAINER_ITEMS+j)]
                    if frame then
                        CIMI_AddToFrame(frame, CargBagsNivaya_CIMIUpdateIcon)
                    end
                end
            end
        end

        C_Timer.After(.5, function() LoadFrames() end)

    end

    CanIMogIt.eventFrame:AddSmartEvent(CIMI_CargBagsNivayaAddFrame, CanIMogIt.EventsList)




    function CIMI_CargBagsNivayaUpdate(self, event, ...)
        for i=0,NUM_CONTAINER_FRAMES do
            for j=1,CanIMogIt.MAX_CONTAINER_ITEMS do
                local frame = _G["NivayaSlot"..(i*CanIMogIt.MAX_CONTAINER_ITEMS+j)]
                if frame then
                    C_Timer.After(.1, function() CargBagsNivaya_CIMIUpdateIcon(frame.CanIMogItOverlay) end)
                end
            end
        end
    end


    function CIMI_CargBagsNivayaEvents(event)
        if not CanIMogIt.Events[event] then return end
        CIMI_CargBagsNivayaUpdate()
    end
    CanIMogIt.eventFrame:AddSmartEvent(CIMI_CargBagsNivayaUpdate, CanIMogIt.EventsList)
end
