local AddOnFolderName = ... 
local private = select(2, ...)

private.currencyInfo = {}

private.currencyIds = {}

private.currencyIndexes = {}

private.upgradeHandlers = {}

private.mythicPlusInfo = {}

local L = LibStub("AceLocale-3.0"):GetLocale(AddOnFolderName)

for key, value in pairs(L) do
    _G["ITEMUPGRADETIP_L_" .. key] = value
end

local metaVersion = C_AddOns.GetAddOnMetadata(AddOnFolderName, "Version")
local isDevelopmentVersion = metaVersion == "v4.3.2"

local buildVersion = isDevelopmentVersion and "Development Version" or metaVersion

local Options

local defaultValues = {
    CompactTooltips = false,--lnui
    ModifierKey = "NONE",

    DisabledIntegrations = {},
}

local Preferences = {
    DisabledIntegrations = {},
    DefaultValues = {
        profile = defaultValues,
    },
    GetOptions = function()
        if not Options then
            local DB = private.DB.profile or {}

            local count = 1
            local function increment() count = count + 1; return count end;

            Options = {
                type = "group",
                name = ("%s - %s"):format(AddOnFolderName, buildVersion),
                childGroups = "tab",
                args = {
                    general = {
                        order = increment(),
                        type = "group",
                        name = L["GENERAL"],
                        args = {
                            compactTooltips = {
                                order = increment(),
                                type = "toggle",
                                name = L["COMPACT_TOOLTIPS"],
                                desc = L["COMPACT_TOOLTIPS_DESC"],
                                width = "double",
                                get = function()
                                    return DB.CompactTooltips
                                end,
                                set = function(arg1, value)
                                    DB.CompactTooltips = value
                                end,
                                defaultValue = function()
                                    return defaultValues.CompactTooltips
                                end
                            },

                            modifierKey = {
                                order = increment(),
                                type = "select",
                                name = L["MODIFIER_KEY"],
                                desc = L["MODIFIER_KEY_DESC"],
                                values = {
                                    NONE = NONE_KEY,
                                    ALT = ALT_KEY,
                                    CTRL = CTRL_KEY,
                                    SHIFT = SHIFT_KEY
                                },
                                width = "double",
                                get = function()
                                    return DB.ModifierKey
                                end,
                                set = function(_, value)
                                    DB.ModifierKey = value
                                end,
                                defaultValue = function()
                                    return defaultValues.ModifierKey
                                end
                            },

                            separatorIntegrations = {
                                order = increment(),
                                type = "header",
                                name = L["DISABLED_INTEGRATIONS"],
                            },

                            disabledIntegrationsHelp = {
                                order = increment(),
                                type = "description",
                                name = L["DISABLED_INTEGRATIONS_DESC"],
                            },
                        }
                    }
                },
            }

            for upgradeHandler, optionTable in pairs(private.Preferences.DisabledIntegrations) do
                optionTable.get = function()
                    return DB.DisabledIntegrations[upgradeHandler]
                end

                optionTable.set = function(_, value)
                    DB.DisabledIntegrations[upgradeHandler] = value
                end

                optionTable.defaultValue = function()
                    return defaultValues.DisabledIntegrations[upgradeHandler]
                end

                Options.args.general.args["disabledIntegrations_" .. upgradeHandler] = optionTable
            end

        end

        return Options
    end,
    InitializeDatabase = function(self)
        return LibStub("AceDB-3.0"):New(AddOnFolderName .. "DB", self.DefaultValues, true)
    end,
    SetupOptions = function(self)
        LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable(AddOnFolderName, self.GetOptions, true)
        self.OptionsFrame = LibStub("BlizzConfigDialog-1.0"):AddToBlizOptions(AddOnFolderName)
    end,
}

private.Preferences = Preferences
