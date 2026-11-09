

local function GetItemLinkForQuests(rewardType, id)
    local questInfoFrame = _G["QuestInfoFrame"]
    if questInfoFrame.questLog then
        return GetQuestLogItemLink(rewardType, id)
    else
        return GetQuestItemLink(rewardType, id)
    end
end


local function GetRewardButtons()
    local questInfoFrame = _G["QuestInfoFrame"]
    if questInfoFrame and questInfoFrame.rewardsFrame then
        return questInfoFrame.rewardsFrame.RewardButtons
    end
end



local function QuestFrameUpdateIcon(self)
    if not self then return end
    if not CIMI_CheckOverlayIconEnabled() then
        self.CIMIIconTexture:SetShown(false)
        self:SetScript("OnUpdate", nil)
        return
    end

    if not self.rewardType
       or not self.id
       or self.objectType ~= "item" then
        return
    end
    local itemLink = GetItemLinkForQuests(self.rewardType, self.id)
    self.itemLink = itemLink
    if itemLink == nil then
        CIMI_SetIcon(self, QuestFrameUpdateIcon, nil)
    else
        CIMI_SetIcon(self, QuestFrameUpdateIcon, CanIMogIt:GetTooltipText(itemLink))
    end
end






local function AddIndexInfoToCIMIFrame(cimiFrame, rewardButton)
    cimiFrame.id = rewardButton:GetID()
    cimiFrame.rewardType = rewardButton.type
    cimiFrame.objectType = rewardButton.objectType
    return index
end


local function AddAndUpdateQuestFrames()
    local rewardButtons = GetRewardButtons()
    if rewardButtons then
        for _, rewardButton in ipairs(rewardButtons) do
            if rewardButton then
                local cimiFrame = CIMI_AddToFrame(rewardButton, QuestFrameUpdateIcon, nil, "TOPRIGHT")
                if rewardButton.CanIMogItOverlay then
                    AddIndexInfoToCIMIFrame(rewardButton.CanIMogItOverlay, rewardButton)
                    QuestFrameUpdateIcon(rewardButton.CanIMogItOverlay)
                end
            end
        end
    end
end


local function HookOverlayQuest(event)
    if event ~= "PLAYER_LOGIN" then return end

    if _G["QuestInfoRewardsFrame"] then
        _G["QuestInfoRewardsFrame"]:HookScript("OnShow",
            function () AddAndUpdateQuestFrames() end)
    end
    if _G["MapQuestInfoRewardsFrame"] then
        _G["MapQuestInfoRewardsFrame"]:HookScript("OnShow",
            function () AddAndUpdateQuestFrames() end)
    end
end

CanIMogIt.eventFrame:AddSmartEvent(HookOverlayQuest, {"PLAYER_LOGIN"})



local function QuestOverlayEvents(event, ...)
    local rewardButtons = GetRewardButtons()
    if rewardButtons then
        for _, rewardButton in ipairs(rewardButtons) do
            if rewardButton then
                QuestFrameUpdateIcon(rewardButton.CanIMogItOverlay)
            end
        end
    end
end


