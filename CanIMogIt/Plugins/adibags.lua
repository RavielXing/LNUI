

if C_AddOns.IsAddOnLoaded("AdiBags") then




    function AdiBagsItemButton_CIMIUpdateIcon(self)
        if not self or not self:GetParent() then return end
        if not CIMI_CheckOverlayIconEnabled() then
            self.CIMIIconTexture:SetShown(false)
            self:SetScript("OnUpdate", nil)
            return
        end
        local bag, slot = self:GetParent().bag, self:GetParent().slot
        CIMI_SetIcon(self, AdiBagsItemButton_CIMIUpdateIcon, CanIMogIt:GetTooltipText(nil, bag, slot))
    end




    function CIMI_AdiBagsAddFrame(event, addonName)
        if event ~= "PLAYER_LOGIN" and event ~= "BANKFRAME_OPENED" and not CanIMogIt.Events[event] then return end
        for i=1,600 do
            local frame = _G["AdiBagsItemButton"..i]
            if frame then
                C_Timer.After(.5, function() CIMI_AddToFrame(frame, AdiBagsItemButton_CIMIUpdateIcon) end)
            end
        end
    end
    CanIMogIt.eventFrame:AddSmartEvent(CIMI_AdiBagsAddFrame, {"PLAYER_LOGIN", "BANKFRAME_OPENED"})




    function CIMI_AdiBagsEvents(self, event, ...)
        if not CanIMogIt.Events[event] then return end
        for i=1,600 do
            local frame = _G["AdiBagsItemButton"..i]
            if frame then
                C_Timer.After(.5, function() AdiBagsItemButton_CIMIUpdateIcon(frame.CanIMogItOverlay) end)
            end
        end
    end
    hooksecurefunc(CanIMogIt.eventFrame, "ItemOverlayEvents", CIMI_AdiBagsEvents)

    function AdiBags_UpdateAfter()
        C_Timer.After(.5, function() CIMI_AdiBagsAddFrame(nil, "PLAYER_LOGIN") end)
        C_Timer.After(.5, function() CanIMogIt.eventFrame:ItemOverlayEvents("BAG_UPDATE_DELAYED") end)
    end
    LibStub('ABEvent-1.0').RegisterMessage("CanIMogIt", "AdiBags_BagOpened", AdiBags_UpdateAfter)
    LibStub('ABEvent-1.0').RegisterMessage("CanIMogIt", "AdiBags_ForceFullLayout", AdiBags_UpdateAfter)
end
