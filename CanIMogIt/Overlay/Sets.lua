



function CIMI_AddToFrameSets(parentFrame, funcUpdateText)
    if parentFrame and not parentFrame.CanIMogItOverlay then
        local frame = CreateFrame("Frame", "CIMIOverlayFrame_"..tostring(parentFrame:GetName()), parentFrame)
        parentFrame.CanIMogItOverlay = frame
        frame:SetAllPoints()

        frame.CanIMogItSetText = frame:CreateFontString("CIMIOverlayFrame_"..tostring(parentFrame:GetName()), "OVERLAY", "GameFontNormalSmall")
        frame.CanIMogItSetText:SetPoint("BOTTOMRIGHT", -2, 3)
        frame.CanIMogItSetText:SetJustifyH("RIGHT")

        frame.UpdateText = funcUpdateText or function ()
                if CanIMogItOptions["showSetInfo"] then
                    frame.CanIMogItSetText:SetText(CanIMogIt:GetSetsVariantText(parentFrame.setID) or "")
                else
                    frame.CanIMogItSetText:SetText("")
                end
        end
    end
end




function WardrobeCollectionFrame_CIMIOnValueChanged(_, elapsed)
    if _G["WardrobeCollectionFrame"] == nil then return end
    if not CanIMogIt.FrameShouldUpdate("WardrobeSets", elapsed or 1) then return end
    local wardrobeSetsScrollFrame = _G["WardrobeCollectionFrame"].SetsCollectionFrame.ListContainer.ScrollBox
    local setFrames = wardrobeSetsScrollFrame:GetFrames()
    for i = 1, #setFrames do
        local frame = setFrames[i]
        if frame then
            CIMI_AddToFrameSets(frame)
        end
        if frame and frame.CanIMogItOverlay then
            frame.CanIMogItOverlay:UpdateText()
        end
    end
end






CanIMogIt.eventFrame:HookScript("OnEvent", function (self, event, addonName)
    if event == "ADDON_LOADED" and addonName == "Blizzard_Collections" then
        _G["WardrobeCollectionFrame"].SetsCollectionFrame.ListContainer:HookScript("OnUpdate", WardrobeCollectionFrame_CIMIOnValueChanged)
        _G["WardrobeCollectionFrameTab2"]:HookScript("OnClick", WardrobeCollectionFrame_CIMIOnValueChanged)

        CanIMogIt:RegisterMessage("OptionUpdate", function () C_Timer.After(.25, WardrobeCollectionFrame_CIMIOnValueChanged) end)
    end
    if event == "TRANSMOG_SEARCH_UPDATED" then
        C_Timer.After(.25, WardrobeCollectionFrame_CIMIOnValueChanged)
    end
end)
