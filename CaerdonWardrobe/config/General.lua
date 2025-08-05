local CaerdonWardrobeConfigGeneral = CreateFromMixins(CaerdonWardrobeConfigPanelMixin)

local ADDON_NAME, NS = ...
local L = NS.L

function CaerdonWardrobeConfigGeneral:GetTitle()
    return "常规"
end

function CaerdonWardrobeConfigGeneral:Register()
    self:Init()

	self.options = {
        enableDebug = { key = "enableDebug", text = "启用侦错", tooltip = "Enables debugging info in tooltips", configSection="Debug", configSubsection=nil, configValue="Enabled" },
        enableIconAnimation = { key = "enableIconAnimation", text = "显示图示动画", tooltip = "Turns icon animation on / off (largely in unlearned and openable items)", configSection="Icon", configValue="EnableAnimation"},
        iconPosition = { key = "iconPosition", text = "选择图示位置", tooltip = "Configures placement of the primary collectible icon", configSection="Icon", configValue="Position"},
        sameLookDifferentItem = { key = "sameLookDifferentItem", text = "包含不同物品 有/ 相同外观 (你完美主义者, 你)", tooltip = "Ensures that you learn every single item that provides the same exact appearance for no other reason than you know you don't have that one.",  configSection="Icon", configSubsection="ShowLearnable", configValue="SameLookDifferentItem"},
        sameLookDifferentLevel = { key = "sameLookDifferentLevel", text = "包含相同物品 有/ 更低等级", tooltip = "Enable this to ensure that an item will show as learnable if the item's level would allow a lower level toon to use it for transmog than the one you already know.", configSection="Icon", configSubsection="ShowLearnable", configValue="SameLookDifferentLevel", dependsOn="sameLookDifferentItem"},
        showOldExpansionReagents = { key = "showOldExpansionReagents", text = "材料", tooltip = "Add an icon to reagents from older expansions", configSection="Icon", configSubsection="ShowOldExpansion", configValue="Reagents", dependsOn="OldExpansionSection"},
        showOldExpansionUsable = { key = "showOldExpansionUsable", text = "可用物品", tooltip = "Add an icon to usable items from older expansions", configSection="Icon", configSubsection="ShowOldExpansion", configValue="Usable", dependsOn="OldExpansionSection"},
        showOldExpansionOther = { key = "showOldExpansionOther", text = "其他物品", tooltip = "Add an icon to any other items from older expansions", configSection="Icon", configSubsection="ShowOldExpansion", configValue="Other", dependsOn="OldExpansionSection"},
        showOldExpansionUnknown = { key = "showOldExpansionUnknown", text = "未知资料片", tooltip = "Add an icon to items that didn't indicate what expansion they were from.  This happens more often than I'd like to see, and it's probably not a super useful option (other than maybe for WoW devs that need to fix this.)", configSection="Icon", configSubsection="ShowOldExpansion", configValue="Unknown", dependsOn="OldExpansionSection"},
        showQuestItems = { key = "showQuestItems", text = "显示任务物品", tooltip = "Adds an icon to any items that are tied to a quest", configSection="Icon", configValue="ShowQuestItems"},
        showGearSetsAsIcon = { key = "showGearSetsAsIcon", text = "显示套装设置图示", tooltip = "Show an icon on items associated with a gear set", configSection="Binding", configValue="ShowGearSetsAsIcon"},
        showBoA = { key = "showBoA", text = "显示帐号绑定", tooltip = "显示帐号绑定为帐绑在物品上", configSection="Binding", configValue="ShowBoA"},
        showBoE = { key = "showBoE", text = "显示装备绑定", tooltip = "显示装备绑定为装绑在物品上", configSection="Binding", configValue="ShowBoE"},
        showGearSets = { key = "showGearSets", text = "显示套装设置", tooltip = "显示套装设置的物品的套装名称", configSection="Binding", configValue="ShowGearSets"},
        bindingPosition = { key = "bindingPosition", text = "选择绑定文字位置", tooltip = "Configures placement of the binding text", configSection="Binding", configValue="Position"},
	}

    self:ConfigureSection(self:GetTitle(), "GeneralSection")

    self:ConfigureCheckboxNew(self.options["enableDebug"])
    self:ConfigureCheckboxNew(self.options["enableIconAnimation"])
    self:ConfigureDropdownNew(self.options["iconPosition"], { 
        { title = "左上", value = "TOPLEFT", tooltip = "Show the primary icon in the top left" },
        { title = "右上", value = "TOPRIGHT", tooltip = "Show the primary icon in the top right" },
        { title = "左下", value = "BOTTOMLEFT", tooltip = "Show the primary icon in the bottom left" },
        { title = "右下", value = "BOTTOMRIGHT", tooltip = "Show the primary icon in the bottom right" }
    })
    self:ConfigureCheckboxNew(self.options["sameLookDifferentItem"])
    self:ConfigureCheckboxNew(self.options["sameLookDifferentLevel"])

    self:ConfigureSection(L["Show Old Expansion Items"], "OldExpansionSection")
    self:ConfigureCheckboxNew(self.options["showOldExpansionReagents"])
    self:ConfigureCheckboxNew(self.options["showOldExpansionUsable"])
    self:ConfigureCheckboxNew(self.options["showOldExpansionOther"])
    self:ConfigureCheckboxNew(self.options["showOldExpansionUnknown"])
    self:ConfigureCheckboxNew(self.options["showQuestItems"])
    self:ConfigureCheckboxNew(self.options["showGearSetsAsIcon"])
    self:ConfigureCheckboxNew(self.options["showBoA"])
    self:ConfigureCheckboxNew(self.options["showBoE"])
    self:ConfigureCheckboxNew(self.options["showGearSets"])
    self:ConfigureDropdownNew(self.options["bindingPosition"], { 
        { title = "顶部", value = "TOP", tooltip = "Show the binding text on the top of the item" },
        { title = "中央", value = "CENTER", tooltip = "Show the binding text on the center of the item" },
        { title = "底部", value = "BOTTOM", tooltip = "Show the binding text on the bottom of the item" }
    })

    -- local footer = scrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- footer:SetPoint("TOP", 0, -5000)
    -- footer:SetText("This is 5000 below the top, so the scrollChild automatically expanded.")
    
end

SettingsRegistrar:AddRegistrant(function () CaerdonWardrobeConfigGeneral:Register() end)