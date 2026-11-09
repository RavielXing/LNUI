local ADDON_NAME, ItemInfoOverlay = ...

local Module = ItemInfoOverlay:NewModule("settings")
local L = ItemInfoOverlay.Locale

local LibSharedMedia = LibStub("LibSharedMedia-3.0")
local LibBlzSettings = LibStub("LibBlzSettings-1.0")

local CONTROL_TYPE = LibBlzSettings.CONTROL_TYPE
local SETTING_TYPE = LibBlzSettings.SETTING_TYPE

local POINTS = {
    "TOPLEFT",
    "TOP",
    "TOPRIGHT",
    "LEFT",
    "CENTER",
    "RIGHT",
    "BOTTOMLEFT",
    "BOTTOM",
    "BOTTOMRIGHT"
}

local category, layout
local characterFrameSelector
local ItemInfoOverlaySelector

local settings = {
    name = L["addon.name"],
    database = "ItemInfoOverlayDB",
    settings = {
        {
            controlType = CONTROL_TYPE.CUSTOM_FRAME,
            name = PREVIEW,
            template = "IIOItemInfoOverlaySettingPreviewTemplate"
        },
        {
            controlType = CONTROL_TYPE.BUTTON,
            buttonText = L["itemInfoOverlay.editButton"],
            execute = function()
                LibBlzSettings:OpenToCategory(ADDON_NAME, L["itemInfoOverlay.title"])
            end
        },
        {
            controlType = CONTROL_TYPE.CUSTOM_FRAME,
            name = PREVIEW,
            template = "IIOCharacterFrameItemInfoOverlaySettingPreviewTemplate"
        },
        {
            controlType = CONTROL_TYPE.BUTTON,
            buttonText = L["characterFrame.editButton"],
            execute = function()
                LibBlzSettings:OpenToCategory(ADDON_NAME, L["characterFrame.title"])
            end
        },
        {
            controlType = CONTROL_TYPE.SECTION_HEADER,
            name = L["other.title"]
        },
        {
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["tooltip.itemLevel.title"],
            tooltip = L["tooltip.itemLevel.tooltip"],
            key = "tooltip.itemLevel.enable",
            default = false,--lnui
        },
        {
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["chatLink.hyperlinkEnhance.title"],
            tooltip = L["chatLink.hyperlinkEnhance.tooltip"]..L["addon.sanluliUtils.tooltip"],
            key = "chatLink.hyperlinkEnhance.enable",
            default = true,
            isModifiable = function ()
                return not SanluliUtils
            end,
            subSettings = {
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["chatLink.hyperlinkEnhance.displayIcon.title"],
                    tooltip = L["chatLink.hyperlinkEnhance.displayIcon.tooltip"],
                    key = "chatLink.hyperlinkEnhance.displayIcon",
                    default = true,
                    isVisible = function ()
                        return not C_AddOns.IsAddOnLoaded("SanluliUtils")
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["chatLink.hyperlinkEnhance.displayItemLevel.title"],
                    tooltip = L["chatLink.hyperlinkEnhance.displayItemLevel.tooltip"],
                    key = "chatLink.hyperlinkEnhance.displayItemLevel",
                    default = true,
                    isVisible = function ()
                        return not C_AddOns.IsAddOnLoaded("SanluliUtils")
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["chatLink.hyperlinkEnhance.displayItemType.title"],
                    tooltip = L["chatLink.hyperlinkEnhance.displayItemType.tooltip"],
                    key = "chatLink.hyperlinkEnhance.displayItemType",
                    default = true,
                    isVisible = function ()
                        return not C_AddOns.IsAddOnLoaded("SanluliUtils")
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["chatLink.hyperlinkEnhance.displaySockets.title"],
                    tooltip = L["chatLink.hyperlinkEnhance.displaySockets.tooltip"],
                    key = "chatLink.hyperlinkEnhance.displaySockets",
                    default = false,
                    isVisible = function ()
                        return not C_AddOns.IsAddOnLoaded("SanluliUtils")
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["chatLink.hyperlinkEnhance.applyToGuildNews.title"],
                    tooltip = L["chatLink.hyperlinkEnhance.applyToGuildNews.tooltip"],
                    key = "chatLink.hyperlinkEnhance.applyToGuildNews",
                    default = true,
                    isVisible = function ()
                        return not C_AddOns.IsAddOnLoaded("SanluliUtils")
                    end
                }
            }
        },
        {
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["weeklyRewards.obstruction.title"],
            tooltip = L["weeklyRewards.obstruction.tooltip"],
            key = "weeklyRewards.obstruction.enable",
            default = false
        }
    },
    subCategorys = {
        {
            name = L["itemInfoOverlay.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.CUSTOM_FRAME,
                    name = PREVIEW,
                    template = "IIOItemInfoOverlaySettingPreviewTemplate"
                },
                {
                    controlType = CONTROL_TYPE.DROPDOWN,
                    settingType = SETTING_TYPE.PROXY,
                    name = "|cffffffff"..L["selector.title"].."|r",
                    key = "itemInfoOverlay.selector",
                    options = {
                        { value = "itemLevel", name = L["selector.itemLevel"] },
                        { value = "type", name = L["selector.type"] },
                        { value = "other", name = L["selector.other"] },
                    },
                    getValue = function ()
                        return ItemInfoOverlaySelector or "itemLevel"
                    end,
                    setValue = function (value)
                        ItemInfoOverlaySelector = value
                    end,
                    canSearch = false,
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.itemLevel.title"],
                    tooltip = L["itemInfoOverlay.itemLevel.tooltip"],
                    key = "itemInfoOverlay.itemLevel.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                    end,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "itemInfoOverlay.itemLevel.point",
                        default = 3,--lnui
                        options = POINTS,
                        onValueChanged = function(value)
                            ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                        end
                    },
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "itemInfoOverlay.itemLevel.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "itemInfoOverlay.itemLevel.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.itemLevel.font"],
                            key = "itemInfoOverlay.itemLevel.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.itemLevel.fontSize"],
                            key = "itemInfoOverlay.itemLevel.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 14,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.itemType.title"],
                    tooltip = L["itemInfoOverlay.itemType.tooltip"],
                    key = "itemInfoOverlay.itemType.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                    end,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "itemInfoOverlay.itemType.point",
                        default = 8,
                        options = POINTS,
                        onValueChanged = function(value)
                            ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                        end
                    },
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "type" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "itemInfoOverlay.itemType.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "type" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "itemInfoOverlay.itemType.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "type" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.itemType.font"],
                            key = "itemInfoOverlay.itemType.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "type" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.itemType.fontSize"],
                            key = "itemInfoOverlay.itemType.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 12,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "type" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.extraInfo.title"],
                    tooltip = L["itemInfoOverlay.extraInfo.tooltip"],
                    key = "itemInfoOverlay.extraInfo.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.extraInfo.bondingType"],
                            tooltip = L["itemInfoOverlay.extraInfo.bondingType.tooltip"],
                            key = "itemInfoOverlay.extraInfo.bondingType",
                            default = true,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.extraInfo.pvpItemLevel"],
                            key = "itemInfoOverlay.extraInfo.pvpItemLevel",
                            default = true,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.customAnchor"],
                            key = "itemInfoOverlay.extraInfo.customAnchor",
                            default = true,--lnui
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end,
                            dropdown = {
                                settingType = SETTING_TYPE.ADDON_VARIABLE,
                                key = "itemInfoOverlay.extraInfo.point",
                                default = 5,--lnui
                                options = POINTS,
                                onValueChanged = function(value)
                                    ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                end
                            }
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "itemInfoOverlay.extraInfo.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "itemInfoOverlay.extraInfo.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.extraInfo.font"],
                            key = "itemInfoOverlay.extraInfo.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.extraInfo.fontSize"],
                            key = "itemInfoOverlay.extraInfo.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 12,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.itemInfoOverlay.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                }
            }
        },
        {   
            name = L["characterFrame.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.CUSTOM_FRAME,
                    name = PREVIEW,
                    template = "IIOCharacterFrameItemInfoOverlaySettingPreviewTemplate"
                },
                {
                    controlType = CONTROL_TYPE.DROPDOWN,
                    settingType = SETTING_TYPE.PROXY,
                    name = "|cffffffff"..L["selector.title"].."|r",
                    key = "characterFrame.selector",
                    options = {
                        { value = "itemLevel", name = L["selector.itemLevel"] },
                        { value = "enchantAndSockets", name = L["selector.enchantAndSockets"] },
                        { value = "other", name = L["selector.other"] },
                    },
                    getValue = function ()
                        return characterFrameSelector or "itemLevel"
                    end,
                    setValue = function (value)
                        characterFrameSelector = value
                    end,
                    canSearch = false
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["characterFrame.itemLevel.title"],
                    tooltip = L["characterFrame.itemLevel.tooltip"],
                    key = "characterFrame.itemLevel.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.itemLevel.anchorToIcon"],
                            key = "characterFrame.itemLevel.anchorToIcon",
                            default = true,--lnui
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            dropdown = {
                                settingType = SETTING_TYPE.ADDON_VARIABLE,
                                key = "characterFrame.itemLevel.point",
                                default = 3,--lnui
                                options = POINTS,
                                onValueChanged = function(value)
                                    ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                                end
                            },
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "characterFrame.itemLevel.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "characterFrame.itemLevel.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.itemLevel.font"],
                            key = "characterFrame.itemLevel.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.itemLevel.fontSize"],
                            key = "characterFrame.itemLevel.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 14,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["characterFrame.pvpItemLevel.title"],
                    tooltip = L["characterFrame.pvpItemLevel.tooltip"],
                    key = "characterFrame.pvpItemLevel.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["itemInfoOverlay.customAnchor"],
                            key = "characterFrame.pvpItemLevel.customAnchor",
                            default = false,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            dropdown = {
                                settingType = SETTING_TYPE.ADDON_VARIABLE,
                                key = "characterFrame.pvpItemLevel.point",
                                default = 2,
                                options = POINTS,
                                onValueChanged = function(value)
                                    ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                                end
                            },
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "characterFrame.pvpItemLevel.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "characterFrame.pvpItemLevel.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.pvpItemLevel.font"],
                            key = "characterFrame.pvpItemLevel.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.pvpItemLevel.fontSize"],
                            key = "characterFrame.pvpItemLevel.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 12,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "itemLevel" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["characterFrame.enchant.title"],
                    tooltip = L["characterFrame.enchant.tooltip"],
                    key = "characterFrame.enchant.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.enchant.displayMissing"],
                            key = "characterFrame.enchant.displayMissing",
                            default = true,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "characterFrame.enchant.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.enchant.font"],
                            key = "characterFrame.enchant.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.enchant.fontSize"],
                            key = "characterFrame.enchant.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 12,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["characterFrame.socket.title"],
                    tooltip = L["characterFrame.socket.tooltip"],
                    key = "characterFrame.socket.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.socket.displayMaxSockets"],
                            key = "characterFrame.socket.displayMaxSockets",
                            default = false,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "characterFrame.socket.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.socket.iconSize"],
                            key = "characterFrame.socket.iconSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 14,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "enchantAndSockets" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["characterFrame.durability.title"],
                    tooltip = L["characterFrame.durability.tooltip"],
                    key = "characterFrame.durability.enable",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    isVisible = function ()
                        return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                    end,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "characterFrame.durability.point",
                        default = 8,
                        options = POINTS,
                        onValueChanged = function(value)
                            ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                        end
                    },
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            key = "characterFrame.durability.offsetX",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            key = "characterFrame.durability.offsetY",
                            minValue = -20,
                            maxValue = 20,
                            step = 1,
                            default = 0,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.durability.font"],
                            key = "characterFrame.durability.font",
                            mediaType = LibSharedMedia.MediaType.FONT,
                            default = LibSharedMedia:Fetch(LibSharedMedia.MediaType.FONT, LibSharedMedia:GetDefault(LibSharedMedia.MediaType.FONT)),
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["characterFrame.durability.fontSize"],
                            key = "characterFrame.durability.fontSize",
                            minValue = 5,
                            maxValue = 20,
                            step = 1,
                            default = 12,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.characterFrame.selector"):GetValue() == "other" or SettingsPanel.SearchBox:GetText() ~= ""
                            end
                        }
                    }
                }
            }
        },
        {   
            name = L["equipmentSummary.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.player.title"],
                    tooltip = L["equipmentSummary.player.tooltip"],
                    key = "equipmentSummary.player.enable",
                    default = true
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.inspect.title"],
                    tooltip = L["equipmentSummary.inspect.tooltip"],
                    key = "equipmentSummary.inspect.enable",
                    default = true
                },
                {
                    controlType = CONTROL_TYPE.DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.style.title"],
                    tooltip = L["equipmentSummary.style.tooltip"],
                    key = "equipmentSummary.style",
                    default = "Auto",
                    options = {
                        {
                            "Auto",
                            L["equipmentSummary.style.auto"],
                            ""
                        },
                        {
                            "Blizzard",
                            L["equipmentSummary.style.blizzard"],
                            ""
                        },
                        {
                            "NoBorder",
                            L["equipmentSummary.style.noBorder"],
                            ""
                        },
                        {
                            "Transparent",
                            L["equipmentSummary.style.transparent"],
                            ""
                        }
                    },
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.SLIDER,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.backdrop.alpha"],
                    key = "equipmentSummary.backdrop.alpha",
                    minValue = 1,
                    maxValue = 100,
                    step = 1,
                    default = 60,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.title.font"],
                    key = "equipmentSummary.title.font",
                    mediaType = LibSharedMedia.MediaType.FONT,
                    default = select(1, GameTooltipHeaderText:GetFont()),
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.SLIDER,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.title.fontSize"],
                    key = "equipmentSummary.title.fontSize",
                    minValue = 5,
                    maxValue = 20,
                    step = 1,
                    default = 16,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.LIB_SHARED_MEDIA_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.font"],
                    key = "equipmentSummary.font",
                    mediaType = LibSharedMedia.MediaType.FONT,
                    default = select(1, GameTooltipText:GetFont()),
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.SLIDER,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.fontSize"],
                    key = "equipmentSummary.fontSize",
                    minValue = 5,
                    maxValue = 20,
                    step = 1,
                    default = 13,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.slotName.title"],
                    tooltip = L["equipmentSummary.slotName.tooltip"],
                    key = "equipmentSummary.slotName.enable",
                    default = true,--lnui 
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.statIcon.title"],
                    tooltip = L["equipmentSummary.statIcon.tooltip"],
                    key = "equipmentSummary.statIcon.enable",
                    default = false,--lnui
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "equipmentSummary.statIcon.style",
                        default = "GearStatSummary",--lnui
                        options = {
                            {
                                "Armory",
                                L["equipmentSummary.statIcon.style.armory.title"].."  "..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\crit.png:12|t"..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\haste.png:12|t"..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\mastery.png:12|t"..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\versatility.png:12|t",
                                "\n|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\crit.png:12|t"..ITEM_MOD_CRIT_RATING_SHORT.." / "..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\haste.png:12|t"..ITEM_MOD_HASTE_RATING_SHORT.." / "..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\mastery.png:12|t"..ITEM_MOD_MASTERY_RATING_SHORT.." / "..
                                "|TInterface\\AddOns\\ItemInfoOverlay\\Media\\icon\\stats_Armory\\versatility.png:12|t"..ITEM_MOD_VERSATILITY
                            },
                            {
                                "GearStatSummary",
                                L["equipmentSummary.statIcon.style.gearStatSummary.title"].."  |cffff683f爆|cfffcff17急|cffc617ff精|cff1753bf全|r",
                                "\n|cffff683f爆|r击 / |cfffcff17急|r速 / |cffc617ff精|r通 / |cff1753bf全|r能"
                            },
                            {
                                "GearStatSummaryNoBorder",
                                L["equipmentSummary.statIcon.style.gearStatSummary.title"].." ("..L["equipmentSummary.style.noBorder"]..") ".."  |cffff683f爆|cfffcff17急|cffc617ff精|cff1753bf全|r",
                                "\n|cffff683f爆|r击 / |cfffcff17急|r速 / |cffc617ff精|r通 / |cff1753bf全|r能"
                            },
                            {
                                "GearStatSummaryEn",
                                L["equipmentSummary.statIcon.style.gearStatSummary.title"].."  |cffff683fC|cfffcff17H|cffc617ffM|cff1753bfV|r",
                                "\n|cffff683fC|rrit / |cfffcff17H|raste / |cffc617ffM|rastery / |cff1753bfV|rersatility"
                            },
                            {
                                "GearStatSummaryEnNoBorder",
                                L["equipmentSummary.statIcon.style.gearStatSummary.title"].." ("..L["equipmentSummary.style.noBorder"]..") ".."  |cffff683fC|cfffcff17H|cffc617ffM|cff1753bfV|r",
                                "\n|cffff683fC|rrit / |cfffcff17H|raste / |cffc617ffM|rastery / |cff1753bfV|rersatility"
                            }
                        },
                        onValueChanged = function(value)
                            IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                            IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                        end
                    },
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetX"],
                            tooltip = L["equipmentSummary.statIcon.offset.tooltip"],
                            key = "equipmentSummary.statIcon.text.offsetX",
                            minValue = -10,
                            maxValue = 10,
                            step = 0.5,
                            default = 0,
                            onValueChanged = function(value)
                                IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                                IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.enable"):GetValue()
                                and (Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.style"):GetValue() == "GearStatSummary"
                                or Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.style"):GetValue() == "GearStatSummaryEn")
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["point.offsetY"],
                            tooltip = L["equipmentSummary.statIcon.offset.tooltip"],
                            key = "equipmentSummary.statIcon.text.offsetY",
                            minValue = -10,
                            maxValue = 10,
                            step = 0.5,
                            default = 0,
                            onValueChanged = function(value)
                                IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                                IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                            end,
                            isVisible = function ()
                                return Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.enable"):GetValue()
                                and (Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.style"):GetValue() == "GearStatSummary"
                                or Settings.GetSetting("ItemInfoOverlay.equipmentSummary.statIcon.style"):GetValue() == "GearStatSummaryEn")
                            end
                        },
                    }
                },
                {
                    controlType = CONTROL_TYPE.DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.itemLevel.style.title"],
                    tooltip = L["equipmentSummary.itemLevel.style.tooltip"],
                    key = "equipmentSummary.itemLevel.style",
                    default = 1,
                    options = {
                        { L["equipmentSummary.itemLevel.style.dynamic"], L["equipmentSummary.itemLevel.style.dynamic.tooltip"] },
                        { L["equipmentSummary.itemLevel.style.pvp"], L["equipmentSummary.itemLevel.style.pvp.tooltip"] },
                        { L["equipmentSummary.itemLevel.style.normal"], L["equipmentSummary.itemLevel.style.normal.tooltip"] }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CUSTOM_FRAME,
                    name = PREVIEW,
                    template = "IIOEquipmentSummarySettingPreviewTemplate"
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["color.itemLevel.title"],
                    key = "equipmentSummary.itemLevel.color",
                    default = true,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.itemUpgradeTrack.title"],
                    tooltip = L["equipmentSummary.itemUpgradeTrack.tooltip"],
                    key = "equipmentSummary.itemUpgradeTrack.enable",
                    default = true,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                        IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                    end,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "equipmentSummary.itemUpgradeTrack.style",
                        default = 1,
                        options = {
                            { L["color.itemLevel.itemUpgrade.myth"].." 1/6" },
                            { L["color.itemLevel.itemUpgrade.myth"] },
                            { "1/6" }
                        },
                        onValueChanged = function(value)
                            IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                            IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                        end
                    },
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["equipmentSummary.itemUpgradeTrack.removeBrackets"],
                            tooltip = L["equipmentSummary.itemUpgradeTrack.removeBrackets.tooltip"],
                            key = "equipmentSummary.itemUpgradeTrack.removeBrackets",
                            default = false,
                            onValueChanged = function(value)
                                IIOEquipmentSummaryPlayerFrame:UpdateAppearance()
                                IIOEquipmentSummaryInspectFrame:UpdateAppearance()
                            end
                        },
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.enchantAndSockets.title"],
                    tooltip = L["equipmentSummary.enchantAndSockets.tooltip"],
                    key = "equipmentSummary.enchantAndSockets.enable",
                    default = true,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:Refresh()
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.itemSets.title"],
                    tooltip = L["equipmentSummary.itemSets.tooltip"],
                    key = "equipmentSummary.itemSets.enable",
                    default = true,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:Refresh()
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["equipmentSummary.itemSets.unique.title"],
                            tooltip = L["equipmentSummary.itemSets.unique.tooltip"],
                            key = "equipmentSummary.itemSets.unique",
                            default = true,
                            onValueChanged = function(value)
                                IIOEquipmentSummaryPlayerFrame:Refresh()
                            end
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["equipmentSummary.itemStats.title"],
                    tooltip = L["equipmentSummary.itemStats.tooltip"],
                    key = "equipmentSummary.itemStats.enable",
                    default = true,
                    onValueChanged = function(value)
                        IIOEquipmentSummaryPlayerFrame:Refresh()
                    end
                }
            }
        },
        {   
            name = L["color.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["color.itemLevel.title"],
                    tooltip = L["color.itemLevel.tooltip"],
                    key = "color.itemLevel",
                    default = 2,
                    options = {
                        { L["color.itemLevel.customColor"], L["color.itemLevel.customColor.tooltip"] },
                        { L["color.itemLevel.itemQuality"], L["color.itemLevel.itemQuality.tooltip"] }
                    },
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.custom.title"],
                            key = "color.itemLevel.custom",
                            default = "#ffd100",--lnui
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["color.itemLevel.itemUpgrade.title"],
                    tooltip = L["color.itemLevel.itemUpgrade.tooltip"],
                    key = "color.itemLevel.itemUpgrade",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.ignoreLegacy.title"],
                            tooltip = L["color.itemLevel.itemUpgrade.ignoreLegacy.tooltip"],
                            key = "color.itemLevel.itemUpgrade.ignoreLegacy",
                            default = true,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.myth"],
                            tooltip = L["color.itemLevel.itemUpgrade.myth.tooltip"],
                            key = "color.itemLevel.itemUpgrade.myth",
                            default = "#ff7d00",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.hero"],
                            tooltip = L["color.itemLevel.itemUpgrade.hero.tooltip"],
                            key = "color.itemLevel.itemUpgrade.hero",
                            default = "#a335ee",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.champion"],
                            tooltip = L["color.itemLevel.itemUpgrade.champion.tooltip"],
                            key = "color.itemLevel.itemUpgrade.champion",
                            default = "#0070dd",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.veteran"],
                            key = "color.itemLevel.itemUpgrade.veteran",
                            default = "#1eff00",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.itemUpgrade.explorerAndAdventurer"],
                            key = "color.itemLevel.itemUpgrade.explorer",
                            default = "#ffffff",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                                ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        }
                    }
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["color.itemLevel.lowLevel.title"],
                    tooltip = L["color.itemLevel.lowLevel.tooltip"],
                    key = "color.itemLevel.lowLevel",
                    default = true,
                    onValueChanged = function(value)
                        ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                        ItemInfoOverlay.Modules.characterFrame:UpdateAllAppearance()
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.SLIDER,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.lowLevel.threshold.title"],
                            tooltip = L["color.itemLevel.lowLevel.threshold.tooltip"],
                            key = "color.itemLevel.lowLevel.threshold",
                            minValue = 1,
                            maxValue = 100,
                            step = 1,
                            default = 55,
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        },
                        {
                            controlType = CONTROL_TYPE.COLOR,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["color.itemLevel.lowLevel.color.title"],
                            key = "color.itemLevel.lowLevel.color",
                            default = "#7f7f7f",
                            onValueChanged = function(value)
                                ItemInfoOverlay.Modules.itemInfoOverlay:UpdateAllAppearance()
                            end,
                            template = "IIOSettingsColorControlTemplate"
                        }
                    }
                }
            }
        },
        {
            name = L["itemInfoOverlay.frames.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.SECTION_HEADER,
                    name = L["itemInfoOverlay.frames.blizzard.title"]
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.frames.blizzard.container.title"],
                    tooltip = L["itemInfoOverlay.frames.blizzard.container.tooltip"],
                    key = "itemInfoOverlay.frames.blizzard.container",
                    default = true,
                    onValueChanged = function(value)
                        if not value then
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("Container")
                        end
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.frames.blizzard.bank.title"],
                    tooltip = L["itemInfoOverlay.frames.blizzard.bank.tooltip"],
                    key = "itemInfoOverlay.frames.blizzard.bank",
                    default = true,
                    onValueChanged = function(value)
                        if not value then
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("Bank")
                        end
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.frames.blizzard.equipmentFlyout.title"],
                    tooltip = L["itemInfoOverlay.frames.blizzard.equipmentFlyout.tooltip"],
                    key = "itemInfoOverlay.frames.blizzard.equipmentFlyout",
                    default = true,
                    onValueChanged = function(value)
                        if not value then
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("EquipmentFlyout")
                        end
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.frames.blizzard.merchant.title"],
                    tooltip = L["itemInfoOverlay.frames.blizzard.merchant.tooltip"],
                    key = "itemInfoOverlay.frames.blizzard.merchant",
                    default = true,
                    onValueChanged = function(value)
                        if not value then
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("Merchant")
                        end
                    end
                },
                {
                    controlType = CONTROL_TYPE.SECTION_HEADER,
                    name = ADDONS,
                    require = function()
                        return (NDui or NDui_Bags) or Baganator
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = "NDui",
                    key = "itemInfoOverlay.frames.addons.ndui",
                    default = true,
                    onValueChanged = function(value)
                        if not value then
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("NDui")
                        end
                    end,
                    require = function()
                        return NDui or NDui_Bags
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = "Baganator",
                    key = "itemInfoOverlay.frames.addons.baganator",
                    default = true,
                    onValueChanged = function(value)
                        if value then
                            ItemInfoOverlay:Print(L["itemInfoOverlay.frames.addons.baganator.message"])
                        else
                            ItemInfoOverlay:GetModule("itemInfoOverlay"):DisableItemInfoOverlayByType("Baganator")
                        end
                    end,
                    require = function()
                        return Baganator
                    end
                },
                {
                    controlType = CONTROL_TYPE.SECTION_HEADER,
                    name = L["itemInfoOverlay.frames.other.title"]
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["itemInfoOverlay.frames.other.title"],
                    tooltip = L["itemInfoOverlay.frames.other.tooltip"],
                    key = "itemInfoOverlay.frames.other",
                    default = true
                }
            }
        }
    }
}

local function Register()--lnui设置命令
    local category, layout = LibBlzSettings:RegisterVerticalSettingsTable(ADDON_NAME, settings, nil, true)
	_G.SLASH_COOLDOWNDONE1 = "/iio";
	SlashCmdList["ITEMINFOOVERLAY"] = function()
		Settings.OpenToCategory(category.ID)
	end
end

function Module:OnLogin()
    Register()
end
