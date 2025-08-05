CaerdonWardrobeConfigGuildBankMixin = CreateFromMixins(CaerdonWardrobeConfigPanelMixin)

local ADDON_NAME, NS = ...
local L = NS.L

function CaerdonWardrobeConfigGuildBankMixin:GetTitle()
    return "公会银行"
end

function CaerdonWardrobeConfigGuildBankMixin:Register()
    self:Init()

    self.options = {
        showLearnable = { key = "guildShowLearnable", text = "显示当前角色可学习的物品", tooltip = "Highlights items that can be learned and used for transmog by your current toon.", configSection="Icon", configSubsection="ShowLearnable", configValue="GuildBank" },
        showLearnableByOther = { key = "guildShowLearnableByOther", text = "显示不同角色可学习的物品", tooltip = "Highlights items that can be learned and used for transmog but not by your current toon.", configSection="Icon", configSubsection="ShowLearnableByOther", configValue="GuildBank" },
        showSellable = { key = "guildShowSellable", text = "显示可以被出售的物品", tooltip = "Highlights items that are bound to you but not usable and can probably be sold.", configSection="Icon", configSubsection="ShowSellable", configValue="GuildBank" },
        showBindingText = { key = "guildShowBindingText", text = "显示绑定文字", tooltip = "Show binding text on items based on General configuration.", configSection="Binding", configSubsection="ShowStatus", configValue="GuildBank" },
	}

    self:ConfigureSection(self:GetTitle(), "GuildBankSection")

    self:ConfigureCheckboxNew(self.options["showLearnable"])
    self:ConfigureCheckboxNew(self.options["showLearnableByOther"])
    self:ConfigureCheckboxNew(self.options["showSellable"])
    self:ConfigureCheckboxNew(self.options["showBindingText"])
end

SettingsRegistrar:AddRegistrant(function () CaerdonWardrobeConfigGuildBankMixin:Register() end)