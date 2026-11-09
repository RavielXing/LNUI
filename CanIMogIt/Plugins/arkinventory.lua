
local function AddArkInventoryHooks()
    local ArkInventory = _G["ArkInventory"]




    function ArkInventoryItemButton_CIMIUpdateIcon(self)
        if not self or not self:GetParent() then return end
        local frame = self:GetParent()
        if not frame.ARK_Data then return end
        if not CIMI_CheckOverlayIconEnabled() then
            self.CIMIIconTexture:SetShown(false)
            self:SetScript("OnUpdate", nil)
            return
        end
        local itemLink = nil
        local bag = frame.ARK_Data.blizzard_id
        local slot = frame.ARK_Data.slot_id
        if ArkInventory.API.LocationIsOffline( loc_id ) or not ( loc_id == ArkInventory.Const.Location.Bag or loc_id == ArkInventory.Const.Location.Bank ) then
            local i = ArkInventory.API.ItemFrameItemTableGet( frame )
            if i and i.h then
                itemLink = i.h
            end
            bag = nil
            slot = nil
        end
        CIMI_SetIcon(self, ArkInventoryItemButton_CIMIUpdateIcon, CanIMogIt:GetTooltipText(itemLink, bag, slot))
    end




    function CIMI_ArkInventoryAddFrame(frame,loc_id)
        C_Timer.After(.1, function() CIMI_AddToFrame(frame, ArkInventoryItemButton_CIMIUpdateIcon) end)
    end

    hooksecurefunc( ArkInventory.API, "ItemFrameLoaded", CIMI_ArkInventoryAddFrame )

    for framename, frame in ArkInventory.API.ItemFrameLoadedIterate( ) do
        CIMI_ArkInventoryAddFrame(frame)
    end




    function CIMI_ArkInventoryUpdate()
        for framename, frame, loc_id in ArkInventory.API.ItemFrameLoadedIterate( ) do
            if loc_id == ArkInventory.Const.Location.Bank then
                C_Timer.After(.1, function() ArkInventoryItemButton_CIMIUpdateIcon(frame.CanIMogItOverlay) end)
            elseif loc_id == ArkInventory.Const.Location.Vault then
                C_Timer.After(.2, function() ArkInventoryItemButton_CIMIUpdateIcon(frame.CanIMogItOverlay) end)
            else
                ArkInventoryItemButton_CIMIUpdateIcon(frame.CanIMogItOverlay)
            end
        end
    end

    function CIMI_ArkInventoryUpdateSingle(frame)
        ArkInventoryItemButton_CIMIUpdateIcon(frame.CanIMogItOverlay)
    end

    hooksecurefunc( ArkInventory.API, "ItemFrameUpdated", CIMI_ArkInventoryUpdateSingle )

    CanIMogIt:RegisterMessage("ResetCache", CIMI_ArkInventoryUpdate)

    function CIMI_ArkInventoryEvents(self, event)
        if not CanIMogIt.Events[event] then return end
        CIMI_ArkInventoryUpdate()
    end
    hooksecurefunc(CanIMogIt.eventFrame, "ItemOverlayEvents", CIMI_ArkInventoryEvents)
end


local function CheckAndLoadArkInventory()
    local _, _, _, loadable, _ = C_AddOns.GetAddOnInfo("ArkInventory")
    if not loadable then return end

    local _, loaded = C_AddOns.IsAddOnLoaded("ArkInventory")
    if loaded then
        AddArkInventoryHooks()
        return
    end

    local function ArkInventoryLoader(event, addonName)
        if event ~= "ADDON_LOADED" or addonName ~= "ArkInventory" then return end

        CanIMogIt:UnregisterEvent("ADDON_LOADED", ArkInventoryLoader)

        AddArkInventoryHooks()
    end

    CanIMogIt:RegisterEvent("ADDON_LOADED", ArkInventoryLoader)
end

CheckAndLoadArkInventory()
