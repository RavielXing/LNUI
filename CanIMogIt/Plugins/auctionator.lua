

if C_AddOns.IsAddOnLoaded("Auctionator") then



    CanIMogIt.ICON_LOCATIONS["AUCTIONATOR"] = {"LEFT", 0, 0}


    local function GetAuctionatorItemLink(auctionatorButton)
        local rowData = auctionatorButton.rowData
        if rowData then
            if rowData.appearanceLink then
                local sourceID = string.match(rowData.appearanceLink, ".*transmogappearance:?(%d*)|.*")
                if sourceID then
                    return CanIMogIt:GetItemLinkFromSourceID(sourceID)
                else
                    return
                end
            else
                local itemKey = rowData.itemKey
                return "|Hitem:".. itemKey.itemID .."|h"
            end
        else
            return
        end
    end


    function AuctionatorFrame_CIMIUpdateIcon(self)
        if not self then return end
        if not CIMI_CheckOverlayIconEnabled() then
            self.CIMIIconTexture:SetShown(false)
            self:SetScript("OnUpdate", nil)
            return
        end

        local button = self:GetParent()
        local itemLink = GetAuctionatorItemLink(button)

        if itemLink == nil then
            CIMI_SetIcon(self, AuctionatorFrame_CIMIUpdateIcon, CanIMogIt.CANNOT_DETERMINE, CanIMogIt.CANNOT_DETERMINE)
        else
            CIMI_SetIcon(self, AuctionatorFrame_CIMIUpdateIcon, CanIMogIt:GetTooltipText(itemLink))
        end
    end


    function AuctionatorFrame_CIMIOnValueChanged(_, elapsed)
        if _G["AuctionatorShoppingFrame"] == nil then return end
        if not CanIMogIt.FrameShouldUpdate("AuctionatorShopping", elapsed or 1) then return end
        local buttons = _G["AuctionatorShoppingFrame"].ResultsListing.ScrollArea.ScrollBox:GetFrames()
        if buttons == nil then
            return
        end
        for i, button in pairs(buttons) do
            if button then
                button.CIMI_index = i
                CIMI_AddToFrame(button, AuctionatorFrame_CIMIUpdateIcon, "AuctionatorShoppingList"..i, "AUCTIONATOR")
                AuctionatorFrame_CIMIUpdateIcon(button.CanIMogItOverlay)
            end
        end
    end



    local function HookOverlay()
        if _G["AuctionatorShoppingFrame"] == nil then return end

        local scrollArea = _G["AuctionatorShoppingFrame"].ResultsListing.ScrollArea
        scrollArea:HookScript("OnUpdate", AuctionatorFrame_CIMIOnValueChanged)

        local headers = {AuctionatorShoppingFrame.ResultsListing.HeaderContainer:GetChildren()}
        for i, header in ipairs(headers) do
            header:HookScript("OnClick", AuctionatorFrame_CIMIOnValueChanged)
        end
    end

    local function HookOverlayAuctionator(event)
        if event ~= "AUCTION_HOUSE_SHOW" then return end
        C_Timer.After(.1, function () HookOverlay() end)
    end

    CanIMogIt.eventFrame:AddSmartEvent(HookOverlayAuctionator, {"AUCTION_HOUSE_SHOW"})


    local function AuctionatorUpdateEvents(event, ...)
        if event ~= "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then return end
        C_Timer.After(.1, AuctionatorFrame_CIMIOnValueChanged)
    end

    CanIMogIt.eventFrame:AddSmartEvent(AuctionatorUpdateEvents, {"AUCTION_HOUSE_BROWSE_RESULTS_UPDATED"})

end
