if C_AddOns.IsAddOnLoaded("ElvUI") then
    function ElvUI_CIMIUpdateIcon(self)
        if not self or not self:GetParent() then return end

        if not CIMI_CheckOverlayIconEnabled() then
            self.CIMIIconTexture:SetShown(false)
            self:SetScript("OnUpdate", nil)

            return
        end

        local slot, bag = self:GetParent():GetSlotAndBagID()
        CIMI_SetIcon(self, ElvUI_CIMIUpdateIcon, CanIMogIt:GetTooltipText(nil, bag, slot))
    end

    function CIMI_ElvUIAddFrame(event)
        if event ~= "PLAYER_LOGIN" and event ~= "BANKFRAME_OPENED" and not CanIMogIt.Events[event] then return end

        for i=0,NUM_CONTAINER_FRAMES do
            for j=1,CanIMogIt.MAX_CONTAINER_ITEMS do
                local frame = _G["ElvUI_ContainerFrameBag"..i.."Slot"..j]

                if frame then
                    CIMI_AddToFrame(frame, ElvUI_CIMIUpdateIcon)
                end
            end
        end

        local function AddToBankFrames()
        end

        C_Timer.After(.5, function() AddToBankFrames() end)
    end

    CanIMogIt.eventFrame:AddSmartEvent(CIMI_ElvUIAddFrame, {"PLAYER_LOGIN", "BANKFRAME_OPENED"})

    function CIMI_ElvUIUpdate()

        for i=0,NUM_CONTAINER_FRAMES do
            for j=1,CanIMogIt.MAX_CONTAINER_ITEMS do
                local frame = _G["ElvUI_ContainerFrameBag"..i.."Slot"..j]

                if frame then
                    ElvUI_CIMIUpdateIcon(frame.CanIMogItOverlay)
                end
            end
        end
    end

    function CIMI_ElvUIEvents(event)
        if not CanIMogIt.Events[event] then return end
        CIMI_ElvUIUpdate()
    end

    CanIMogIt.eventFrame:AddSmartEvent(CIMI_ElvUIEvents, CanIMogIt.EventsList)
end
