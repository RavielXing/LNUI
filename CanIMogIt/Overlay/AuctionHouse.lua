


local function GetAuctionHouseItemLink(auctionHouseButton)
    local rowData = auctionHouseButton.rowData
    if rowData then
        if rowData.appearanceLink then
            local sourceID = string.match(rowData.appearanceLink, ".*transmogappearance:?(%d*)|.*")
            if sourceID then
                return CanIMogIt:GetItemLinkFromSourceID(sourceID)
            else
                return
            end
        elseif rowData.itemKey.battlePetSpeciesID ~= 0 then
            local name = C_PetJournal.GetPetInfoBySpeciesID(rowData.itemKey.battlePetSpeciesID)
            if name == nil then return end
            local petID = C_PetJournal.FindPetIDByName(name)
            if petID == nil then return end
            return "|Hbattlepet:".. petID .."|h"
        else
            local itemKey = rowData.itemKey
            return "|Hitem:".. itemKey.itemID .."|h"
        end
    else
        return
    end
end


function AuctionHouseFrame_CIMIUpdateIcon(self)
    if not self then return end
    if not CIMI_CheckOverlayIconEnabled() then
        self.CIMIIconTexture:SetShown(false)
        self:SetScript("OnUpdate", nil)
        return
    end

    local button = self:GetParent()
    local itemLink = GetAuctionHouseItemLink(button)

    if itemLink == nil then
        CIMI_SetIcon(self, AuctionHouseFrame_CIMIUpdateIcon, CanIMogIt.CANNOT_DETERMINE, CanIMogIt.CANNOT_DETERMINE)
    else
        CIMI_SetIcon(self, AuctionHouseFrame_CIMIUpdateIcon, CanIMogIt:GetTooltipText(itemLink))
    end
end


function AuctionHouseFrame_CIMIOnValueChanged(_, elapsed)
    if not CanIMogIt.FrameShouldUpdate("AuctionHouseOverlay", elapsed or 1) then return end
    local scrollBox = _G["AuctionHouseFrame"].BrowseResultsFrame.ItemList.ScrollBox
    local buttons = scrollBox:GetFrames()
    if buttons == nil then
        return
    end

    for i, button in pairs(buttons) do
        local frame = button
        frame.CIMI_index = i
        if frame then
            CIMI_AddToFrame(frame, AuctionHouseFrame_CIMIUpdateIcon, "AuctionHouse"..i, "AUCTION_HOUSE")
            AuctionHouseFrame_CIMIUpdateIcon(button.CanIMogItOverlay)
        end
    end
end



local function HookOverlayAuctionHouse(event)
    if event ~= "AUCTION_HOUSE_SHOW" then return end
    if (IsRestrictedAccount() or IsTrialAccount() or IsVeteranTrialAccount()) then return end

    local itemList = _G["AuctionHouseFrame"].BrowseResultsFrame.ItemList
    itemList:HookScript("OnUpdate", AuctionHouseFrame_CIMIOnValueChanged)
end

CanIMogIt.eventFrame:AddSmartEvent(HookOverlayAuctionHouse, {"AUCTION_HOUSE_SHOW"})


local function AuctionHouseUpdateEvents(event, ...)
    if event ~= "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then return end
    C_Timer.After(.1, AuctionHouseFrame_CIMIOnValueChanged)
end

CanIMogIt.eventFrame:AddSmartEvent(AuctionHouseUpdateEvents, {"AUCTION_HOUSE_BROWSE_RESULTS_UPDATED"})

CanIMogIt:RegisterMessage("OptionUpdate", AuctionHouseUpdateEvents)
