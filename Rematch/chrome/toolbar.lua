local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.toolbar = rematch.frame.ToolBar
rematch.frame:Register("toolbar")
local toolbarLayouts = {
    [0] = {"HealButton","BandageButton","SafariHatButton",1,2,"PetSatchelButton","SummonPetButton","FindBattleButton"},
    [1] = {"HealButton","BandageButton","SafariHatButton",1,2,"PetSatchelButton","SummonPetButton"},
    [2] = {"HealButton","BandageButton","SafariHatButton","LesserPetTreatButton","PetTreatButton","LevelingStoneButton","RarityStoneButton","ImportTeamButton","ExportTeamButton","RandomTeamButton","SummonPetButton"},
    [3] = {"HealButton","BandageButton","SafariHatButton","LesserPetTreatButton","PetTreatButton","LevelingStoneButton","RarityStoneButton","ImportTeamButton","ExportTeamButton","RandomTeamButton","SummonPetButton"}
}
local displayLayout = {}
rematch.toolbar.petSatchelButtons = {
    {"LesserPetTreatButton","PetTreatButton"},
    {"LevelingStoneButton","RarityStoneButton"},
    {"ImportTeamButton","ExportTeamButton"},
    {"RandomTeamButton","SaveAsButton"},
}
rematch.events:Register(rematch.toolbar,"PLAYER_LOGIN",function(self)
    rematch.frame.TopTileStreaks:SetParent(rematch.toolbar)
    rematch.frame.TopTileStreaks:SetPoint("TOPLEFT")
    rematch.frame.TopTileStreaks:SetPoint("TOPRIGHT")
    rematch.events:Register(self,"REMATCH_TEAM_LOADED",self.REMATCH_TEAM_LOADED)
    rematch.timer:Start(0.1,rematch.toolbar.CacheSafariHat)
end)

function rematch.toolbar:Configure()
    local layout = self:GetToolbarLayout()
    local mode = rematch.layout:GetMode(C.CURRENT)
    local leftMostButton

    for _,button in ipairs(rematch.toolbar.Buttons) do
        button:Hide()
    end

    local from,to,step = 1,#layout,1

    if settings.ReverseToolbar then
        from,to,step = #layout,1,-1
    end

    if layout then
        local xoff = -2

        for i=from,to,step do
            local button = rematch.toolbar[layout[i]]
            button:SetPoint("RIGHT",xoff,0)
            button:Show()
            button.Border:SetShown(i~=to or mode~=0)
            xoff = xoff - C.TOOLBAR_BUTTON_SIZE
            leftMostButton = button
        end
    end

    self.TotalsButton:SetShown(mode~=0)
    self.TotalsButton.Border:SetShown(mode>1)
    self.TotalsButton:SetPoint("LEFT",rematch.journal:IsActive() and 56 or 3,0)
    self.AchievementTotal:SetShown(mode>1)
    self.AchievementTotal:SetPoint("LEFT",self.TotalsButton,"RIGHT",2,0)
    self.AchievementTotal:SetPoint("RIGHT",leftMostButton,"LEFT",-2,0)
    local showFlair = mode==3 or (settings.AlwaysUsePetSatchel and mode==2)
    self.AchievementTotal.LeftFlair:SetShown(showFlair)
    self.AchievementTotal.RightFlair:SetShown(showFlair)
end

function rematch.toolbar:Update(fromEvent)
    local layout = self:GetToolbarLayout()

    for _,buttonName in ipairs(layout) do
        local button = rematch.toolbar[buttonName]

        if button and button.Update then
            button:Update(fromEvent)
        end

        if button:IsMouseMotionFocus() then
            button:GetScript("OnEnter")(button)
        end
    end

    if settings.DisplayUniqueTotal then
        self.TotalsButton.Text:SetText(format("%s \124cffffffff%d",L["UNIQUE_PETS"],rematch.roster:GetNumUniqueOwned()))
    else
        self.TotalsButton.Text:SetText(format("%s \124cffffffff%d",L["TOTAL_PETS"],(select(2,C_PetJournal.GetNumPets()))))
    end

    self.AchievementTotal.Text:SetText(GetCategoryAchievementPoints(C.PET_ACHIEVEMENT_CATEGORY,true))
end

function rematch.toolbar:GetToolbarLayout()
    wipe(displayLayout)
    local mode = rematch.layout:GetMode(C.CURRENT)

    if mode>1 and settings.AlwaysUsePetSatchel then
        mode=1
    end

    local layout = mode and toolbarLayouts[mode]
    assert(layout,"No toolbar layout for mode "..(mode or "nil"))

    for i=#layout,1,-1 do
        if type(layout[i])=="string" then
            tinsert(displayLayout,layout[i])
        elseif type(layout[i])=="number" then
            local satchelIndex = settings.PetSatchelIndex

            if not satchelIndex or satchelIndex<1 or satchelIndex > #rematch.toolbar.petSatchelButtons then
                satchelIndex = 1
                settings.PetSatchelIndex = 1
            end

            tinsert(displayLayout,rematch.toolbar.petSatchelButtons[satchelIndex][layout[i]])
        end
    end

    return displayLayout
end

function rematch.toolbar:OnShow()
    rematch.events:Register(self,"COMPANION_UPDATE",self.COMPANION_UPDATE)
    rematch.events:Register(self,"SPELL_UPDATE_COOLDOWN",self.SPELL_UPDATE_COOLDOWN)
    rematch.events:Register(self,"UNIT_AURA",self.UNIT_AURA)
    rematch.events:Register(self,"BAG_UPDATE_DELAYED",self.BAG_UPDATE_DELAYED)
    rematch.events:Register(self,"PET_BATTLE_QUEUE_STATUS",self.PET_BATTLE_QUEUE_STATUS)
    rematch.events:Register(self,"REMATCH_LOADOUTS_CHANGED",self.REMATCH_LOADOUTS_CHANGED)
    rematch.events:Unregister(self,"REMATCH_TEAM_LOADED")
    rematch.toolbar:SPELL_UPDATE_COOLDOWN()
end

function rematch.toolbar:OnHide()
    rematch.events:Unregister(self,"COMPANION_UPDATE")
    rematch.events:Unregister(self,"SPELL_UPDATE_COOLDOWN")
    rematch.events:Unregister(self,"UNIT_AURA")
    rematch.events:Unregister(self,"BAG_UPDATE_DELAYED")
    rematch.events:Unregister(self,"PET_BATTLE_QUEUE_STATUS")
    rematch.events:Unregister(self,"REMATCH_LOADOUTS_CHANGED")
    rematch.events:Register(self,"REMATCH_TEAM_LOADED",self.REMATCH_TEAM_LOADED)
end

function rematch.toolbar:CacheSafariHat()

    if not C_Item.GetItemInfo(C.SAFARI_HAT_ITEM_ID) then
        rematch.timer:Start(0.1,rematch.toolbar.CacheSafariHat)
    end
end

function rematch.toolbar:SPELL_UPDATE_COOLDOWN()
    self:SetCooldown(self.HealButton.Cooldown,"spell",C.REVIVE_SPELL_ID)
    self:SetCooldown(self.SummonPetButton.Cooldown,"spell",C.GCD_SPELL_ID)
    self:SetCooldown(self.SafariHatButton.Cooldown,"item",C.SAFARI_HAT_ITEM_ID)
    self:SetCooldown(self.BandageButton.Cooldown,C.BANDAGE_ITEM_ID)

    if self.LevelingStoneButton:IsVisible() then
        self:SetCooldown(self.LevelingStoneButton.Cooldown,"item",self.LevelingStoneButton:GetAttribute("item"))
        self:SetCooldown(self.RarityStoneButton.Cooldown,"item",self.RarityStoneButton:GetAttribute("item"))
    end
end

function rematch.toolbar:COMPANION_UPDATE()
    self.SummonPetButton.needsUpdate = true
    self.LevelingStoneButton.needsUpdate = true
    self.RarityStoneButton.needsUpdate = true
    self:Update(true)
end

function rematch.toolbar:UNIT_AURA(unit)

    if unit=="player" then
        self.SafariHatButton.needsUpdate = true
        self.LesserPetTreatButton.needsUpdate = true
        self.PetTreatButton.needsUpdate = true
        self:Update(true)
    end
end

function rematch.toolbar:BAG_UPDATE_DELAYED()
    self.BandageButton.needsUpdate = true
    self.LesserPetTreatButton.needsUpdate = true
    self.PetTreatButton.needsUpdate = true
    self.LevelingStoneButton.needsUpdate = true
    self.RarityStoneButton.needsUpdate = true
    self:Update(true)
end

function rematch.toolbar:PET_BATTLE_QUEUE_STATUS()
    self.FindBattleButton.needsUpdate = true
    rematch.frame:Update()
    self:Update(true)
end

function rematch.toolbar:REMATCH_LOADOUTS_CHANGED()
    self.SafariHatButton.needsUpdate = true
    self:Update()
end

function rematch.toolbar:REMATCH_TEAM_LOADED()

    if settings.SafariHatShine and not rematch.frame:IsVisible() and not rematch.utils:GetItemBuff(C.SAFARI_HAT_ITEM_ID) and PlayerHasToy(C.SAFARI_HAT_ITEM_ID) and rematch.loadouts:NotAllMaxLevel() then
        rematch.frame:Toggle(true)
    end
end

function rematch.toolbar:PickBestStone(stoneList,defaultStone)
    local petID = C_PetJournal.GetSummonedPetGUID()
    local petInfo = rematch.petInfo:Fetch(petID)
    local numTypes = C_PetJournal.GetNumPetTypes()

    if petInfo.isValid then
        local itemID = stoneList[petInfo.petType]

        if itemID and C_Item.GetItemCount(itemID)>0 then
            return itemID
        end
    end

    for i=numTypes+1,#stoneList do
        local itemID = stoneList[i]

        if C_Item.GetItemCount(itemID)>0 then
            return itemID
        end
    end

    return defaultStone
end

function rematch.toolbar:SetCooldown(cooldown,cooldownType,id)

    if cooldownType=="spell" then
        local info = C_Spell.GetSpellCooldown(id)

        if info then
            cooldown:SetCooldown(info.startTime,info.duration,info.modRate)
        end
    elseif cooldownType=="item" then
        local startTime,duration = C_Item.GetItemCooldown(id)
        cooldown:SetCooldown(startTime,duration)
    end
end

function rematch.toolbar.AchievementTotal:OnClick()
    ToggleAchievementFrame()

    if AchievementFrame:IsVisible() then
        if not AchievementFrameCategories.ScrollBox:HasDataProvider() then
            AchievementFrameCategories_UpdateDataProvider()
        end

        local categoryIndex

        for index,info in AchievementFrameCategories.ScrollBox:GetDataProvider():Enumerate() do
            if info.id==C.PET_ACHIEVEMENT_CATEGORY then
                categoryIndex = index
            end
        end

        if categoryIndex then
            local elementData = AchievementFrameCategories.ScrollBox:ScrollToElementDataIndex(categoryIndex, ScrollBoxConstants.AlignCenter);

            if elementData then
                AchievementFrameCategories_SelectElementData(elementData)
            end
        end
    end
end

function rematch.toolbar.TotalsButton:OnEnter()
    self.Highlight:Show()
    local stats = rematch.collectionInfo:GetCollectionStats()
    local tooltipBody = format(L["Unique Pets: %s%d\124r\nTotal Pets: %s%d\124r\nUncollected Pets: %s%d\124r\nAverage Level: %s%.1f\124r%s"],C.HEX_WHITE,stats.numCollectedUnique,C.HEX_WHITE,stats.numCollectedTotal,C.HEX_WHITE,stats.numUncollected,C.HEX_WHITE,stats.averageLevel,settings.HideMenuHelp and "" or format(L["\n\n%s Click for details"],C.LMB_TEXT_ICON))
    rematch.tooltip:ShowSimpleTooltip(self,nil,tooltipBody)
end

function rematch.toolbar.TotalsButton:OnLeave()
    self.Highlight:Hide()
    rematch.tooltip:Hide()
end

function rematch.toolbar.TotalsButton:OnMouseDown()
    self.Back:SetTexCoord(0,0.421875,0.125,0.234375)
    self.Text:SetPoint("CENTER",-1,-2)
end

function rematch.toolbar.TotalsButton:OnMouseUp()

    if self:IsMouseMotionFocus() then
        self.Highlight:Show()
    end

    self.Back:SetTexCoord(0,0.421875,0,0.109375)
    self.Text:SetPoint("CENTER")
end

function rematch.toolbar.TotalsButton:OnClick()
    rematch.dialog:ToggleDialog(settings.MinimizePetSummary and "PetSummaryMinimized" or "PetSummary")
end
