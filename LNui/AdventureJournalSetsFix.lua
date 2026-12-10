local setsFixHooked = false

local function FixEncounterJournal()

    if not EncounterJournal then
        return
    end

    if setsFixHooked then
        return
    end

    setsFixHooked = true
    EncounterJournal:HookScript("OnShow", function(self)

        if self.Tabs then
            PanelTemplates_SetAllTabsShown(self, true)
            PanelTemplates_SetNumTabs(self, #self.Tabs)
        end
    end)
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_EncounterJournal", FixEncounterJournal)
