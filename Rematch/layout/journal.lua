local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.journal = {}
local enteringCombat = false
rematch.events:Register(rematch.journal,"PLAYER_LOGIN",function(self)

    if not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
        rematch.events:Register(rematch.journal,"ADDON_LOADED",rematch.journal.ADDON_LOADED)
    else
        rematch.journal:ADDON_LOADED("Blizzard_Collections")
    end

    rematch.events:Register(rematch.journal,"PLAYER_REGEN_DISABLED",rematch.journal.PLAYER_REGEN_DISABLED)
    rematch.events:Register(rematch.journal,"PLAYER_REGEN_ENABLED",rematch.journal.PLAYER_REGEN_ENABLED)
    FloatingBattlePetTooltip.JournalClick:HookScript("OnClick",function(self)

        if rematch.journal:IsActive() then
            local speciesName = rematch.petInfo:Fetch(self:GetParent().speciesID).speciesName

            if speciesName then
                speciesName = format("\"%s\"",speciesName)
                rematch.petsPanel.Top.SearchBox:SetText(speciesName)
                rematch.filters:SetSearch(speciesName)
                rematch.petsPanel:Update()
            end
        end
    end)
end)

function rematch.journal:PLAYER_REGEN_DISABLED()

    if rematch.journal:IsActive() then
        enteringCombat = true
        rematch.frame:Hide()
        rematch.frame:SetParent(UIParent)
        PetJournal:Show()
        enteringCombat = false
    end

    if PetJournal and PetJournal:IsVisible() then
        rematch.journal.UseRematchCheckButton:Disable()
    end
end

function rematch.journal:PLAYER_REGEN_ENABLED()

    if PetJournal and PetJournal:IsVisible() then
        rematch.journal.UseRematchCheckButton:Enable()
        rematch.journal:PetJournalOnShow()
    end
end

function rematch.journal:ADDON_LOADED(addon)

    if addon=="Blizzard_Collections" then
        rematch.events:Unregister(rematch.journal,"ADDON_LOADED")
        hooksecurefunc(PetJournal,"Show",rematch.journal.PetJournalOnShow)
        hooksecurefunc(PetJournal,"Hide",rematch.journal.PetJournalOnHide)
        hooksecurefunc(PetJournal,"SetShown",rematch.journal.PetJournalOnSetShown)
        CollectionsJournal:HookScript("OnHide",rematch.journal.PetJournalOnHide)
        hooksecurefunc("PetJournal_SelectPet",function(self,petID)

            if rematch.journal:IsActive() then
                if not rematch.filters:IsAllClear() or not rematch.filters:IsClear("Search") then
                    rematch.filters:ClearAll()
                    local speciesName = rematch.petInfo:Fetch(petID).speciesName
                    local exactSearch = speciesName and '"'..speciesName..'"' or ""
                    rematch.filters:SetSearch(exactSearch)
                    rematch.petsPanel.Top.SearchBox:SetText(exactSearch)
                    rematch.petsPanel:Update()
                end

                rematch.petsPanel.List:ScrollDataIntoView(petID)
                local frame = rematch.petsPanel.List:GetDataFrame(petID)

                if frame then
                    rematch.cardManager:HideCard(rematch.petCard)
                    rematch.cardManager:OnEnter(rematch.petCard,frame,petID)
                    rematch.cardManager:OnClick(rematch.petCard,frame,petID)
                    rematch.petsPanel.List:Select("PetCard",petID)
                end
            end
        end)

        rematch.journal:DisablePriorUseRematchCheckButtons()
        rematch.journal.UseRematchCheckButton = CreateFrame("CheckButton",nil,PetJournal,"RematchCheckButtonTemplate,RematchTooltipScripts")
        local button = rematch.journal.UseRematchCheckButton
        button:SetText(L["Rematch"])
        button:SetPoint("LEFT",PetJournalSummonButton,"RIGHT",0,-1)
        button:SetScript("OnClick",function(self)
            self:SetChecked(false)
            rematch.settings.UseDefaultJournal = false
            rematch.journal.PetJournalOnShow(rematch.journal)
        end)

        button.tooltipTitle = L["Use Rematch In Journal"]
        button.tooltipBody = L["Check this to restore Rematch to the journal.\n\nYou can always use Rematch in its standalone window, accessed via key binding, /rematch command or from the Minimap button if enabled in options."]
    end
end

function rematch.journal:PetJournalOnShow()
    rematch.journal:DisablePriorUseRematchCheckButtons()

    if not settings.UseDefaultJournal and not InCombatLockdown() and not enteringCombat then
        PetJournal:Hide()
        rematch.frame:SetParent(CollectionsJournal)
        rematch.frame:SetFrameLevel(CollectionsJournal:GetFrameLevel()+600)
        rematch.frame:Configure(C.JOURNAL)
        rematch.journal.UseRematchCheckButton:Enable()
        rematch.frame:Show()
    elseif InCombatLockdown() or enteringCombat then
        rematch.journal.UseRematchCheckButton:Disable()
    end
end

function rematch.journal:PetJournalOnHide()

    if rematch.journal:IsActive() then
        rematch.frame:Hide()
        rematch.frame:SetParent(UIParent)
    end
end

function rematch.journal:PetJournalOnSetShown(shown)
    rematch.journal[shown and "PetJournalOnShow" or "PetJournalOnHide"](rematch.journal)
end

function rematch.journal:IsActive()
    return CollectionsJournal and rematch.frame:GetParent()==CollectionsJournal
end

function rematch.journal:DisablePriorUseRematchCheckButtons()

    if UseRematchButton and not UseRematchButton.overriden then
        UseRematchButton:Hide()
        UseRematchButton:HookScript("OnShow",function(self) self:Hide() end)
        UseRematchButton.overriden = true
    end
end
