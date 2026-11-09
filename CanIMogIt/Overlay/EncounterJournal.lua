



function EncounterJournalFrame_CIMIUpdateIcon(self)
    if not self then return end
    if not CIMI_CheckOverlayIconEnabled() then
        self.CIMIIconTexture:SetShown(false)
        self:SetScript("OnUpdate", nil)
        return
    end

    local itemLink = self:GetParent().link
    CIMI_SetIcon(self, EncounterJournalFrame_CIMIUpdateIcon, CanIMogIt:GetTooltipText(itemLink))
end




function EncounterJournalFrame_CIMIOnValueChanged(_, elapsed)
    if not CanIMogIt.FrameShouldUpdate("EncounterJournal", elapsed or 1) then return end
    local encounterJournalScrollFrame = _G["EncounterJournalEncounterFrameInfo"].LootContainer.ScrollBox
    local lootItemFrames = encounterJournalScrollFrame:GetFrames()
    for i = 1, #lootItemFrames do
        local frame = lootItemFrames[i]
        if frame then
            CIMI_AddToFrame(frame, EncounterJournalFrame_CIMIUpdateIcon, "EncounterJournal"..i, "TOPRIGHT")
            EncounterJournalFrame_CIMIUpdateIcon(frame.CanIMogItOverlay)
        end
    end
end




local encounterJournalLoaded = false

local function SetupEncounterJournalHooks()
    if encounterJournalLoaded then return end
    encounterJournalLoaded = true

    local encounterJournalLootFrame = _G["EncounterJournalEncounterFrameInfo"].LootContainer
    encounterJournalLootFrame:HookScript("OnUpdate", EncounterJournalFrame_CIMIOnValueChanged)
end

local function OnEncounterJournalLoaded(event, addonName, ...)
    if event ~= "ADDON_LOADED" then return end
    if addonName ~= "Blizzard_EncounterJournal" then return end
    SetupEncounterJournalHooks()
end

CanIMogIt.eventFrame:AddSmartEvent(OnEncounterJournalLoaded, {"ADDON_LOADED"})

C_Timer.After(1, function()
    local _, loaded = C_AddOns.IsAddOnLoaded("Blizzard_EncounterJournal")
    if loaded and not encounterJournalLoaded then
        SetupEncounterJournalHooks()
    end
end)

C_Timer.After(5, function()
    local _, loaded = C_AddOns.IsAddOnLoaded("Blizzard_EncounterJournal")
    if loaded and not encounterJournalLoaded then
        SetupEncounterJournalHooks()
    end
end)




local function EncounterJournalOverlayEvents(event, ...)
    local _, loaded = C_AddOns.IsAddOnLoaded("Blizzard_EncounterJournal")
    if loaded and not encounterJournalLoaded then
        SetupEncounterJournalHooks()
    end

    if encounterJournalLoaded then
        EncounterJournalFrame_CIMIOnValueChanged()
    end
end

CanIMogIt.eventFrame:AddSmartEvent(EncounterJournalOverlayEvents, {"PLAYER_LOGIN"})
CanIMogIt:RegisterMessage("OptionUpdate", EncounterJournalOverlayEvents)
