CaerdonWardrobeConfigBankAndBagsMixin = CreateFromMixins(CaerdonWardrobeConfigPanelMixin)

local ADDON_NAME, NS = ...
local L = NS.L

function CaerdonWardrobeConfigBankAndBagsMixin:GetTitle()
    return "银行和背包"
end

function CaerdonWardrobeConfigBankAndBagsMixin:Register()
    self:Init()

    self.options = {
        showLearnable = { key = "showLearnable", text = "显示当前角色可学习的物品", tooltip = "Highlights items that can be learned and used for transmog by your current toon.", configSection="Icon", configSubsection="ShowLearnable", configValue="BankAndBags" },
        showLearnableByOther = { key = "showLearnableByOther", text = "显示不同角色可学习的物品", tooltip = "Highlights items that can be learned and used for transmog but not by your current toon.", configSection="Icon", configSubsection="ShowLearnableByOther", configValue="BankAndBags" },
        showSellable = { key = "showSellable", text = "显示可以被出售的物品", tooltip = "Highlights items that are bound to you but not usable and can probably be sold.", configSection="Icon", configSubsection="ShowSellable", configValue="BankAndBags" },
        showBindingText = { key = "showBindingText", text = "显示绑定文字", tooltip = "Show binding text on items based on General configuration.", configSection="Binding", configSubsection="ShowStatus", configValue="BankAndBags" },
        shownPawnUpgrade = { key = "showPawnUpgrade", text = "显示Pawn升级标识", tooltip = "Show upgrade arrow on items (requires Pawn addon).", configSection="Icon", configSubsection="ShowUpgrades", configValue="BankAndBags" },
	}

    self:ConfigureSection(self:GetTitle(), "BankAndBagsSection")

    self:ConfigureCheckboxNew(self.options["showLearnable"])
    self:ConfigureCheckboxNew(self.options["showLearnableByOther"])
    self:ConfigureCheckboxNew(self.options["showSellable"])
    self:ConfigureCheckboxNew(self.options["showBindingText"])
    self:ConfigureCheckboxNew(self.options["shownPawnUpgrade"])
end

SettingsRegistrar:AddRegistrant(function () CaerdonWardrobeConfigBankAndBagsMixin:Register() end)