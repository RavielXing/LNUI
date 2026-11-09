
local addonName, T = ...;
if not T._FatalError then
    StaticPopupDialogs["DECURSIVE_ERROR_FRAME"] = {
        text = "|cFFFF0000Decursive Error:|r\n%s",
        button1 = "OK",
        OnAccept = function()
            return false;
        end,
        timeout = 0,
        whileDead = 1,
        hideOnEscape = 1,
        showAlert = 1,
        preferredIndex = 3,
    }; 
    T._FatalError = function (TheError)
        T._StaticPopupDialogsWasShown = true
        StaticPopup_Show ("DECURSIVE_ERROR_FRAME", TheError);
    end
end
if not T._LoadedFiles or not T._LoadedFiles["enUS.lua"] then
    if not DecursiveInstallCorrupted then T._FatalError("Decursive installation is corrupted! (enUS.lua not loaded)"); end;
    DecursiveInstallCorrupted = true;
    return;
end
T._LoadedFiles["DCR_init.lua"] = false;

local D;
local _G                    = _G;
local select                = _G.select;
local GetSpellInfo          = _G.C_Spell and _G.C_Spell.GetSpellInfo or _G.GetSpellInfo;
local GetSpellName          = _G.C_Spell and _G.C_Spell.GetSpellName or function (spellId) return (GetSpellInfo(spellId)) end;
local IsSpellKnown          = nil; 
local GetSpecialization     = _G.GetSpecialization;
local IsPlayerSpell         = _G.IsPlayerSpell;
local GetAddOnMetadata      = _G.C_AddOns and _G.C_AddOns.GetAddOnMetadata or _G.GetAddOnMetadata;
local GetItemInfo           = _G.C_Item and _G.C_Item.GetItemInfo or _G.GetItemInfo;

local function RegisterDecursive_Once() 

    T.Dcr = LibStub("AceAddon-3.0"):NewAddon("Decursive", "AceConsole-3.0", "AceEvent-3.0", "AceTimer-3.0", "AceHook-3.0"); 
    D     = T.Dcr;


    D.name = LOCALE_zhCN and "一键驱散" or "一鍵驅散";  --LNui
    D.version = "2.9.0-RC4";
    D.author = "John Wellesz";

    D.DcrFullyInitialized = false;

    RegisterDecursive_Once = nil;

end 

local function RegisterLocals_Once() 

    D.L         = LibStub("AceLocale-3.0"):GetLocale("Decursive", true);

    RegisterLocals_Once = nil;
end 

local function SetBasicConstants_Once() 

    BINDING_HEADER_DECURSIVE = "Decursive";

    local DC = T._C;

    DC.IconON = "Interface\\AddOns\\Decursive\\iconON.tga";
    DC.IconOFF = "Interface\\AddOns\\Decursive\\iconOFF.tga";

    DC.MFSIZE = 20;

    DC.UNKNOWN = UNKNOWNOBJECT;

    DC.PET = SPELL_TARGET_TYPE8_DESC;

    DC.DevVersionExpired = false; 

    DC.MAGIC        = 1;
    DC.ENEMYMAGIC   = 2;
    DC.CURSE        = 4;
    DC.POISON       = 8;
    DC.DISEASE      = 16;
    DC.CHARMED      = 32;
    DC.BLEED        = 64;
    DC.NOTYPE       = 128;

    DC.DTtoBT = {
        [DC.NOTYPE]  = 0,
        [DC.CHARMED]  = 0,
        [DC.MAGIC]   = 1,
        [DC.ENEMYMAGIC]   = 1,
        [DC.CURSE]   = 2,
        [DC.DISEASE] = 3,
        [DC.POISON]  = 4,
        [DC.BLEED]   = 11,
    }

    DC.BTtoDT = {
        [0] = DC.NOTYPE,
        [1] = DC.MAGIC,
        [2] = DC.CURSE,
        [3] = DC.DISEASE,
        [4] = DC.POISON,
        [9] = DC.BLEED,
        [11] = DC.BLEED,
    }

    DC.CLASS_DRUID       = 'DRUID';
    DC.CLASS_HUNTER      = 'HUNTER';
    DC.CLASS_MAGE        = 'MAGE';
    DC.CLASS_PALADIN     = 'PALADIN';
    DC.CLASS_PRIEST      = 'PRIEST';
    DC.CLASS_ROGUE       = 'ROGUE';
    DC.CLASS_SHAMAN      = 'SHAMAN';
    DC.CLASS_WARLOCK     = 'WARLOCK';
    DC.CLASS_WARRIOR     = 'WARRIOR';
    DC.CLASS_DEATHKNIGHT = 'DEATHKNIGHT';
    DC.CLASS_MONK        = 'MONK';
    DC.CLASS_DEMONHUNTER = 'DEMONHUNTER';
    DC.CLASS_EVOKER      = 'EVOKER';

    DC.MyClass = "NOCLASS";
    DC.MyName = "NONAME";
    DC.MyGUID = "NONE";

    DC.NORMAL                   = 8;
    DC.ABSENT                   = 16;
    DC.FAR                      = 32;
    DC.STEALTHED                = 64;
    DC.BLACKLISTED              = 128;
    DC.AFFLICTED                = 256;
    DC.AFFLICTED_NIR            = 512;
    DC.CHARMED_STATUS           = 1024;
    DC.AFFLICTED_AND_CHARMED    = bit.bor(DC.AFFLICTED, DC.CHARMED_STATUS);

    DC.AfflictionSound = "Interface\\AddOns\\Decursive\\Sounds\\AfflictionAlert.ogg";
    DC.FailedSound = "Interface\\AddOns\\Decursive\\Sounds\\FailedSpell.ogg";
    DC.DeadlyDebuffAlert = "Interface\\AddOns\\Decursive\\Sounds\\G_NecropolisWound-fast.ogg";

    DC.EMPTY_TABLE = {};


    SetBasicConstants_Once = nil;
end 

local function SetRuntimeConstants_Once () 

    D.CONF = {}; 
    D.CONF.TEXT_LIFETIME = 4.0;
    D.CONF.MAX_LIVE_SLOTS = 10;
    D.CONF.MACRONAME = "Decursive";
    D.CONF.MACROCOMMAND = "MACRO " .. D.CONF.MACRONAME;

    local DC = T._C;

    DC.DebuffHistoryLength = 40; 

    DC.NumberFontFileName = _G.NumberFont_Shadow_Small:GetFont(); 

    DC.RAID_ICON_LIST = _G.ICON_LIST;
    if not DC.RAID_ICON_LIST then
        T._AddDebugText("DCR_init.lua: Couldn't get Raid Target Icon List!");
        DC.RAID_ICON_LIST = {};
    end

    DC.RAID_ICON_TEXTURE_LIST = {};

    for i,v in ipairs(DC.RAID_ICON_LIST) do
        DC.RAID_ICON_TEXTURE_LIST[i] = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. i;
    end

    DC.TypeNames = {
        [DC.MAGIC]      = "Magic",
        [DC.ENEMYMAGIC] = "Magic",
        [DC.CURSE]      = "Curse",
        [DC.POISON]     = "Poison",
        [DC.DISEASE]    = "Disease",
        [DC.CHARMED]    = "Charm",
        [DC.BLEED]      = "Bleed",
    }

    DC.NameToTypes = D:tReverse(DC.TypeNames);
    DC.NameToTypes["Magic"] = DC.MAGIC; 

    DC.TypeToLocalizableTypeNames = {
        [DC.MAGIC]      = "MAGIC",
        [DC.ENEMYMAGIC] = "MAGICCHARMED",
        [DC.CURSE]      = "CURSE",
        [DC.POISON]     = "POISON",
        [DC.DISEASE]    = "DISEASE",
        [DC.CHARMED]    = "CHARM",
        [DC.BLEED]      = "BLEED",
    }
    DC.LocalizableTypeNamesToTypes = D:tReverse(DC.TypeToLocalizableTypeNames);


    local DS = T._C.DS;
    local DSI = T._C.DSI;


    if not DC.WOWC then
        local stealthAuras = {"Prowl", "Stealth", "Shadowmeld",  "Invisibility", "Lesser Invisibility", 'Greater Invisibility'}

        DC.IS_STEALTH_BUFF = D:tReverse(D:tMap(stealthAuras, function(auraName) return DS[auraName] end));
        DC.RESTRICTED_AURAS_STEALTH_BUFFS = D:tReverse(D:tMap(stealthAuras, function(auraName) return DSI[auraName] end));

        DC.IS_HARMFULL_DEBUFF = D:tReverse({DC.DS["Unstable Affliction"], DC.DS["Vampiric Touch"], DC.DS["MUTATINGINJECTION"]}); 
        DC.IS_DEADLY_DEBUFF   = D:tReverse({DC.DSI["Fluidity"]});

        DC.IS_OMNI_DEBUFF     = D:tReverse({DC.DSI["DEBUFF_VOID_RIFT"]});

        DC.SpellsToUse = {
            [DSI["SPELL_CYCLONE"]] = {
                Types = {DC.CHARMED},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_REMOVE_CURSE_MAGE"]] = {
                Types = {DC.CURSE},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_HEX"]] = {
                Types = {DC.CHARMED},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_PURGE"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_MENDINGBANDAGE"]] = { 
                Types = {DC.DISEASE, DC.POISON},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_DETOX_1"]] = {
                Types = {DC.MAGIC},
                Better = 3,
                Pet = false,
                EnhancedBy = 'talent',
                EnhancedByCheck = function ()
                    return (IsPlayerSpell(DSI["SPELL_IMPROVED_DETOX"]));
                end,
                Enhancements = {
                    Types = {DC.MAGIC, DC.DISEASE, DC.POISON},
                }
            },
            [DSI["SPELL_DETOX_2"]] = {
                Types = {DC.DISEASE, DC.POISON},
                Better = 2,
                Pet = false,

            },
            [DSI["SPELL_DIFFUSEMAGIC"]] = {
                Types = {DC.MAGIC},
                Better = 0,
                Pet = false,
                UnitFiltering = {
                    [DC.MAGIC]  = 1,
                },
            },
            [DSI["SPELL_CLEANSE_TOXINS"]] = {
                Types = {DC.DISEASE, DC.POISON},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_CLEANSE"]] = {
                Types = {DC.MAGIC, DC.DISEASE, DC.POISON},
                Better = 2,
                Pet = false,
            },
            [DSI["CLEANSE_SPIRIT"]] = { 
                Types = {DC.CURSE},
                Better = 3,
                Pet = false,
                EnhancedBy = 'resto',
                EnhancedByCheck = function ()
                    return (GetSpecialization() == 3) and true or false; 
                end,
                Enhancements = {
                    Types = {DC.CURSE, DC.MAGIC}, 
                }
            },


            [DSI["PURIFY_SPIRIT"]] = { 
                Types = {DC.MAGIC},
                Better = 4,
                Pet = false,
                EnhancedBy = 'talent',
                EnhancedByCheck = function ()
                    return (IsPlayerSpell(DSI["IMPROVED_PURIFY_SPIRIT"]));
                end,
                Enhancements = {
                    Types = {DC.CURSE, DC.MAGIC}, 
                }
            },
            [DSI["PET_SINGE_MAGIC"]] = {
                Types = {DC.MAGIC},
                Better = 0,
                Pet = true,
            },
            [DSI["PET_SINGE_MAGIC_PVP"]] = { 
                Types = {DC.MAGIC},
                Better = 0,
                Pet = true,
            },
            [DSI["PET_SEAR_MAGIC"]] = {
                Types = {DC.MAGIC},
                Better = 0,
                Pet = true,
            },
            [DSI["SPELL_COMMAND_DEMON"]] = {
                Types = {}, 
                Better = 1, 
                Pet = false,

                EnhancedBy = true,
                EnhancedByCheck = function ()
                    return (GetSpellName(DS["SPELL_COMMAND_DEMON"])) == DS["PET_SINGE_MAGIC"] or (GetSpellName(DS["SPELL_COMMAND_DEMON"])) == DS["PET_SEAR_MAGIC"];
                end,
                Enhancements = {
                    Types = {DC.MAGIC},
                }
            },
            [DSI["SPELL_FEAR"]] = {
                Types = {DC.CHARMED},
                Better = 1,
                Pet = false,
                UnitFiltering = {
                    [DC.CHARMED]  = 2,
                },
            },
            [DSI["PET_TORCH_MAGIC"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 0,
                Pet = true,
            },
            [DSI["PET_DEVOUR_MAGIC"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 0,
                Pet = true,
            },
            [DSI["SPELL_POLYMORPH"]] = {
                Types = {DC.CHARMED},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_REMOVE_CORRUPTION"]] = {
                Types = {DC.POISON, DC.CURSE},
                Better = 0,
                Pet = false,

            },
            [DSI["SPELL_POISON_CLEANSING_TOTEM"]] = {
                Types = {DC.POISON},
                Better = 1,
                Pet = false,

            },
            [DSI["SPELL_NATURES_CURE"]] = {
                Types = {DC.MAGIC, DC.POISON, DC.CURSE},
                Better = 3,
                Pet = false,
            },
            [DSI["SPELL_DISPELL_MAGIC"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_CONSUME_MAGIC"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_SPELLSTEAL"]] = {
                Types = {DC.ENEMYMAGIC},
                Better = 1,
                Pet = false,
            },
            [DSI["SPELL_PURIFY"]] = {
                Types = {DC.MAGIC},
                Better = 1,
                Pet = false,
                EnhancedBy = 'talent',
                EnhancedByCheck = function ()
                    return (IsPlayerSpell(DSI["IMPROVED_PURIFY"]));
                end,
                Enhancements = {
                    Types = {DC.MAGIC, DC.DISEASE},
                }
            },
            [DSI["SPELL_PURIFY_DISEASE"]] = {
                Types = {DC.DISEASE},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_REVERSEMAGIC"]] = { 
                Types = {DC.MAGIC},
                Better = 1,
                Pet = false,
            },
            [DSI["SPELL_EXPUNGE"]] = {
                Types = {DC.POISON},
                Better = 1,
                Pet = false,
            },
            [DSI["SPELL_CAUTERIZING_FLAME"]] = {
                Types = {DC.POISON, DC.CURSE, DC.DISEASE, DC.BLEED},
                Better = 0,
                Pet = false,
            },
            [DSI["SPELL_NATURALIZE"]] = {
                Types = {DC.POISON, DC.MAGIC},
                Better = 2,
                Pet = false,
            },
            [DSI["SPELL_WILL_OF_THE_FORSAKEN"]] = {
                Types = {DC.CHARMED},
                Better = 0,
                Pet = false,
                UnitFiltering = {
                    [DC.CHARMED] = 1, 
                },
            }
        };

    else 
        if not DC.CATACLYSM then
            local stealthAuras = {"Prowl", "Stealth", "Shadowmeld", "Lesser Invisibility"}

            DC.IS_STEALTH_BUFF = D:tReverse(D:tMap(stealthAuras, function(auraName) return DS[auraName] end));
            DC.RESTRICTED_AURAS_STEALTH_BUFFS = D:tReverse(D:tMap(stealthAuras, function(auraName) return DSI[auraName] end));

            DC.IS_HARMFULL_DEBUFF = D:tReverse({DC.DS["MUTATINGINJECTION"]}); 
            DC.IS_DEADLY_DEBUFF   = D:tReverse({});
            DC.IS_OMNI_DEBUFF     = D:tReverse({});

            DC.SpellsToUse = {
                [DSI["SPELL_REMOVE_CURSE_DRUID"]] = { 
                    Types = {DC.CURSE},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_REMOVE_CURSE_MAGE"]] = { 
                    Types = {DC.CURSE},
                    Better = 0,
                    Pet = false,
                },
                [not DC.BCC and not DC.WOTLK and DSI["SPELL_REMOVE_GREATER_CURSE"]] = { 
                    Types = {DC.CURSE, DC.MAGIC},
                    Better = 1,
                    Pet = false,
                },
                [DSI["SPELL_PURGE"]] = { 
                    Types = {DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_CLEANSE"]] = { 
                    Types =  {DC.MAGIC, DC.DISEASE, DC.POISON},
                    Better = 2,
                    Pet = false,

                },
                [DSI["SPELL_FEAR"]] = { 
                    Types = {DC.CHARMED},
                    Better = 1,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED]  = 2,
                    },
                },
                [DSI["SPELL_POLYMORPH"]] = { 
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED]  = 2,
                    },
                },
                [DSI["SPELL_DISPELL_MAGIC"]] = { 
                    Types = {DC.MAGIC, DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_DISPELL_MAGIC_PRIEST_R2"]] = { 
                    Types = {DC.MAGIC, DC.ENEMYMAGIC},
                    Better = 1,
                    Pet = false,
                },
                [DSI["SPELL_PURIFY"]] = { 
                    Types = {DC.POISON, DC.DISEASE},
                    Better = 1,
                    Pet = false,
                },
                [DSI["SPELL_ABOLISH_DISEASE"]] = { 
                    Types = {DC.DISEASE},
                    Better = 2,
                    Pet = false,
                },
                [DSI["SPELL_CURE_DISEASE_PRIEST"]] = { 
                    Types = {DC.DISEASE},
                    Better = 0,
                    Pet = false,
                },
                [not DC.WOTLK and DSI["SPELL_CURE_DISEASE_SHAMAN"]] = { 
                    Types = {DC.DISEASE},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_ABOLISH_POISON"]] = { 
                    Types = {DC.POISON},
                    Better = 2,
                    Pet = false,
                },
                [DSI["SPELL_CURE_POISON_SHAMAN"]] = { 
                    Types = DC.WOTLK and {DC.POISON, DC.DISEASE} or {DC.POISON},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_CURE_POISON_DRUID"]] = { 
                    Types = {DC.POISON},
                    Better = 0,
                    Pet = false,
                },
                [DSI["PET_DEVOUR_MAGIC"]] = { 
                    Types = {DC.MAGIC, DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = true,
                },
                [DSI["SPELL_WILL_OF_THE_FORSAKEN"]] = {
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED] = 1, 
                    },
                },
            }
        else 
            DC.IS_STEALTH_BUFF = D:tReverse({DS["Prowl"], DS["Stealth"], DS["Shadowmeld"],  DS["Invisibility"], DS["Lesser Invisibility"], DS["Camouflage"], DS["SHROUD_OF_CONCEALMENT"], DS['Greater Invisibility']});

            DC.IS_HARMFULL_DEBUFF = D:tReverse({DC.DS["Unstable Affliction"], DC.DS["Vampiric Touch"]}); 
            DC.IS_DEADLY_DEBUFF   = D:tReverse({DC.DSI["Fluidity"]});
            DC.IS_OMNI_DEBUFF     = D:tReverse({});

            local SymbiosisNamesToIDs = {
                [DS["SPELL_CYCLONE_FROM_SYMBIOSIS"]]    =  DSI["SPELL_CYCLONE_FROM_SYMBIOSIS"],
                [DS["SPELL_PURGE_FROM_SYMBIOSIS"]]      =  DSI["SPELL_PURGE_FROM_SYMBIOSIS"],
                [DS["SPELL_CLEANSE_FROM_SYMBIOSIS"]]    =  DSI["SPELL_CLEANSE_FROM_SYMBIOSIS"],
            }
            local SymbiosisEnhancement_mt = {
                __index = function (self, key)
                    if key == 'Types' and SymbiosisNamesToIDs[GetSpellInfo(DS["SPELL_SYMBIOSIS"])] then
                        return DC.SpellsToUse[SymbiosisNamesToIDs[GetSpellInfo(DS["SPELL_SYMBIOSIS"])]].Types;
                    else
                        return {};
                    end
                end
            }

            DC.SpellsToUse = {
                [DSI["SPELL_CYCLONE"]] = {
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_CYCLONE_FROM_SYMBIOSIS"]] = {
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_REMOVE_CURSE"]] = { 
                    Types = {DC.CURSE},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_HEX"]] = {
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_PURGE"]] = { 
                    Types = {DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_TRANQUILIZING_SHOT"]]    = {
                    Types = {DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_DETOX"]] = {
                    Types = {DC.DISEASE, DC.POISON},
                    Better = 2,
                    Pet = false,

                    EnhancedBy = DS["PASSIVE_INTERNAL_MEDICINE"],
                    EnhancedByCheck = function ()
                        return IsPlayerSpell(DSI["PASSIVE_INTERNAL_MEDICINE"]);
                    end,
                    Enhancements = {
                        Types = {DC.MAGIC, DC.DISEASE, DC.POISON},
                    }
                },
                [DSI["SPELL_DIFFUSEMAGIC"]] = {
                    Types = {DC.MAGIC},
                    Better = 0,
                    Pet = false,
                    UnitFiltering = {
                        [DC.MAGIC]  = 1,
                    },
                },
                [DSI["SPELL_CLEANSE"]] = { 
                    Types =  {DC.DISEASE, DC.POISON},
                    Better = 2,
                    Pet = false,
                    EnhancedBy =DS["PASSIVE_SACRED_CLEANSING"] ~= nil,
                    EnhancedByCheck = function ()
                        return IsPlayerSpell(DSI["PASSIVE_SACRED_CLEANSING"])
                    end,
                    Enhancements = {
                        Types = {DC.MAGIC, DC.DISEASE, DC.POISON},
                    }
                },
                [DSI["SPELL_HAND_OF_SACRIFICE"]] = {
                    Types = {},
                    Better = 1,
                    Pet = false,

                    EnhancedBy = DS["PASSIVE_ABSOLVE"], 
                    EnhancedByCheck = function ()
                        return IsPlayerSpell(DSI["PASSIVE_ABSOLVE"]);
                    end,
                    Enhancements = {
                        Types = {DC.MAGIC},
                        UnitFiltering = {
                            [DC.MAGIC]  = 2, 
                        },
                    }

                },
                [DSI["SPELL_CLEANSE_FROM_SYMBIOSIS"]] = {
                    Types = {DC.DISEASE, DC.POISON},
                    Better = 2,
                    Pet = false,
                },
                [DSI["SPELL_PURGE_FROM_SYMBIOSIS"]] = {
                    Types = {DC.ENEMYMAGIC},
                    Better = 2,
                    Pet = false,
                },
                [DSI["CLEANSE_SPIRIT"]] = { 
                    Types = {DC.CURSE},
                    Better = 3,
                    Pet = false,
                    EnhancedBy = DS["PURIFY_SPIRIT"] ~= nil,
                    EnhancedByCheck = function ()
                        return IsPlayerSpell(DSI["PURIFY_SPIRIT"])
                    end,
                    Enhancements = {
                        Types = {DC.MAGIC, DC.CURSE},
                    }
                },
                [DSI["PURIFY_SPIRIT"]] = { 
                    Types = {DC.CURSE, DC.MAGIC},
                    Better = 4,
                    Pet = false,
                },
                [DSI["SPELL_SINGE_MAGIC"]] = {
                    Types = {DC.MAGIC},
                    Better = 0,
                    Pet = true,
                },
                [DSI["SPELL_COMMAND_DEMON"]] = {
                    Types = {}, 
                    Better = 1, 
                    Pet = false,

                    EnhancedBy = true,
                    EnhancedByCheck = function ()
                        return (GetSpellInfo(DS["SPELL_COMMAND_DEMON"]) == DS["SPELL_SINGE_MAGIC"]);
                    end,
                    Enhancements = {
                        Types = {DC.MAGIC},
                    }
                },
                [DSI["SPELL_SYMBIOSIS"]] = {
                    Types = {}, 
                    Better = 1,
                    Pet = false,

                    EnhancedBy = true,
                    EnhancedByCheck = function ()
                        if (GetSpellInfo(DS["SPELL_SYMBIOSIS"])) ~= DS["SPELL_SYMBIOSIS"] and SymbiosisNamesToIDs[GetSpellInfo(DS["SPELL_SYMBIOSIS"])] then
                            return true;
                        else
                            return false;
                        end
                    end,
                    Enhancements = {}, 
                },
                [DSI["SPELL_FEAR"]] = { 
                    Types = {DC.CHARMED},
                    Better = 1,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED]  = 2,
                    },
                },
                [DSI["PET_FEL_CAST"]] = {
                    Types = {DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = true,
                },
                [DSI["SPELL_POLYMORPH"]] = { 
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED]  = 2,
                    },
                },
                [DSI["SPELL_REMOVE_CORRUPTION"]] = {
                    Types = {DC.POISON, DC.CURSE},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_NATURES_CURE"]] = {
                    Types = {DC.MAGIC, DC.POISON, DC.CURSE},
                    Better = 3,
                    Pet = false,
                },
                [DSI["SPELL_DISPELL_MAGIC"]] = { 
                    Types ={DC.ENEMYMAGIC},
                    Better = 0,
                    Pet = false,
                },

                [DSI["SPELL_PURIFY"]] = { 
                    Types = {DC.MAGIC, DC.DISEASE},
                    Better = 0,
                    Pet = false,
                },
                [DSI["SPELL_WILL_OF_THE_FORSAKEN"]] = {
                    Types = {DC.CHARMED},
                    Better = 0,
                    Pet = false,
                    UnitFiltering = {
                        [DC.CHARMED] = 1, 
                    },
                },
                [DSI["SPELL_ICY_TOUCH"]] = {
                    Types = {},
                    Better = 1,
                    Pet = false,

                    EnhancedBy = DS["GLYPH_OF_ICY_TOUCH"],
                    EnhancedByCheck = function ()
                        return (IsPlayerSpell(DSI["GLYPH_OF_ICY_TOUCH"])) and true or false;
                    end,
                    Enhancements = {
                        Types = {DC.ENEMYMAGIC},
                    }

                },
            }

            DC.SpellsToUse[DSI["SPELL_SYMBIOSIS"]].Enhancements = setmetatable({}, SymbiosisEnhancement_mt);
            DC.SpellsToUse[DSI["SPELL_SYMBIOSIS_PRIEST"]] = DC.SpellsToUse[DSI["SPELL_SYMBIOSIS"]];
        end
        DC.SpellsToUse[false] = nil; 
    end
    D:CreateClassColorTables();

    SetRuntimeConstants_Once = nil;

end 

local function InitVariables_Once() 


    D.MFContainer = false;
    D.LLContainer = false;

    D.Status = {}; 


    local DC = T._C;



    D.ManagedDebuffUnitCache = {};
    D.UnitDebuffed = {};

    D.Revision = "2b5f27f"; 
    D.date = "2026-11-04T10:39:31Z";
    D.version = "2.9.0-RC4";

    if D.date ~= "@project".."-date-iso@" then


        local year, month, day, hour, min, sec = string.match( D.date, "(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)");
        local projectDate = {["year"] = year, ["month"] = month, ["day"] = day, ["hour"] = hour, ["min"] = min, ["sec"] = sec, ["isdst"] = false };

        D.VersionTimeStamp = time(projectDate);
    else
        D.VersionTimeStamp = 0;
    end

    InitVariables_Once = nil;
end 

T._CatchAllErrors = "RegisterDecursive_Once";   RegisterDecursive_Once();
T._CatchAllErrors = "RegisterLocals_Once";      RegisterLocals_Once();

T._CatchAllErrors = "SetBasicConstants_Once";   SetBasicConstants_Once();
T._CatchAllErrors = "InitVariables_Once";       InitVariables_Once();

local L  = D.L;
local LC = D.LC;
local DC = T._C;

local select            = _G.select;
local pairs             = _G.pairs;
local ipairs            = _G.ipairs;
local next              = _G.next;
local InCombatLockdown  = _G.InCombatLockdown;
local UnitClass         = _G.UnitClass;
local time              = _G.time;

function D:AddDebugText(a1, ...)
    T._AddDebugText(a1, ...);
end

function D:VersionWarnings(forceDisplay) 

    local alpha = false;
    local debug = false;
    local fromCheckOut = false;


    local DcrMaxTOC = tonumber(GetAddOnMetadata("Decursive", "X-Max-Interface") or math.huge); 
    if DcrMaxTOC < T._tocversion then

        if not self.db.global.TocExpiredDetection then
            self.db.global.TocExpiredDetection = time();

        elseif time() - self.db.global.TocExpiredDetection > 3600 * 24 * 40 or debug then 

            DC.DevVersionExpired = true; 

            if time() - self.db.global.LastExpirationAlert > 48 * 3600 or forceDisplay or debug then

                -- T._ShowNotice ("|cff00ff00Decursive version: 2.8.0-RC5|r\n\n" .. "|cFFFFAA66" .. L["TOC_VERSION_EXPIRED"] .. "|r");--lnui

                self.db.global.LastExpirationAlert = time();
            end
        end
    else
        self.db.global.TocExpiredDetection = false;
    end

    if (("2.9.0-RC4"):lower()):find("beta") or ("2.9.0-RC4"):find("RC") or ("2.9.0-RC4"):find("Candidate") or alpha then

        D.RunningADevVersion = true;

        if D.VersionTimeStamp ~= 0 then

            local VersionLifeTime  = 3600 * 24 * 30; 

            if time() > D.VersionTimeStamp + VersionLifeTime then
                DC.DevVersionExpired = true;
                if time() - self.db.global.LastExpirationAlert > 48 * 3600 or forceDisplay then
                    -- T._ShowNotice ("|cff00ff00Decursive version: 2.9.0-RC3|r\n\n" .. "|cFFFFAA66" .. L["DEV_VERSION_EXPIRED"] .. "|r");--lnui

                    self.db.global.LastExpirationAlert = time();
                end

                return;
            end

        end

        if self.db.global.NonRelease ~= "2.9.0-RC4" then
            self.db.global.NonRelease = "2.9.0-RC4";
            -- T._ShowNotice ("|cff00ff00Decursive version: 2.9.0-RC3|r\n\n" .. "|cFFFFAA66" .. (("2.9.0-RC3"):find("RC") and L["ER_VERSION_NOTICE"] or L["DEV_VERSION_ALERT"]) .. "|r");--lnui
        end
    end


    if D.db.global.NewVersionsBugMeNot and D.db.global.NewVersionsBugMeNot < D.VersionTimeStamp then
        D.db.global.NewVersionsBugMeNot = false;
    end


    if D.db.global.NewerVersionDetected > time() or D.db.global.NewerVersionName ~= false and D.db.global.NewerVersionName:match("^%d%d") then
        D.db.global.NewerVersionDetected = D.VersionTimeStamp;
        D.db.global.NewerVersionName = false;
        D.db.global.NewerVersionAlert = 0;
        D:Debug("|cFFFF0000Ivalid new version in db!|r");
    end

    if D.db.global.NewerVersionName then 
        if D.db.global.NewerVersionDetected > D.VersionTimeStamp and D.db.global.NewerVersionName ~= D.version then 
            if time() - D.db.global.NewerVersionAlert > 3600 * 24 * 4 then 
                if not D.db.global.NewVersionsBugMeNot then 
                    -- T._ShowNotice ("|cff55ff55Decursive version: 2.8.0-RC5|r\n\n" .. "|cFF55FFFF" .. (L["NEW_VERSION_ALERT"]):format(D.db.global.NewerVersionName or "none", date("%Y-%m-%d", D.db.global.NewerVersionDetected)) .. "|r");--lnui
                    D.db.global.NewerVersionAlert = time();
                end
            end
        else
            D.db.global.NewerVersionDetected = D.VersionTimeStamp;
            D.db.global.NewerVersionName = false;
        end
    end

end 


function D:OnInitialize() 

    if T._SelfDiagnostic() == 2 then
        return false;
    end

    T._CatchAllErrors = "OnInitialize"; 

    D:LocalizeBindings ();

    D:SetSpellsTranslations(false); 

    D.defaults = D:GetDefaultsSettings();

    self.db = LibStub("AceDB-3.0"):New("DecursiveDB", D.defaults, true);



    self:RegisterChatCommand("dcrdiag"      ,function() T._SelfDiagnostic(true, true)             end );
    self:RegisterChatCommand("dcrEnable121" ,function() D.db.global.debug = true; D:Enable()      end );

    self:RegisterChatCommand("decursive"    ,function() LibStub("AceConfigDialog-3.0"):Open(D.name) end, false  );
    self:RegisterChatCommand("dcrpradd"     ,function() D:AddTargetToPriorityList()                 end, false  );
    self:RegisterChatCommand("dcrprclear"   ,function() D:ClearPriorityList()                       end, false  );
    self:RegisterChatCommand("dcrprshow"    ,function() D:ShowHidePriorityListUI()                  end, false  );
    self:RegisterChatCommand("dcrskadd"     ,function() D:AddTargetToSkipList()                     end, false  );
    self:RegisterChatCommand("dcrskclear"   ,function() D:ClearSkipList()                           end, false  );
    self:RegisterChatCommand("dcrskshow"    ,function() D:ShowHideSkipListUI()                      end, false  );
    self:RegisterChatCommand("dcrreset"     ,function() D:ResetWindow()                             end, false  );
    self:RegisterChatCommand("dcrshow"      ,function() D:HideBar(0)                                end, false  );
    self:RegisterChatCommand("dcrhide"      ,function() D:HideBar(1)                                end, false  );
    self:RegisterChatCommand("dcrshoworder" ,function() D:Show_Cure_Order()                         end, false  );
    self:RegisterChatCommand("dcrreport"    ,function() T._ShowDebugReport()                        end, false  );


    D.MFContainer       = DcrMUFsContainer;
    D.MFContainerHandle = DcrMUFsContainerDragButton;
    D.MicroUnitF.Frame  = D.MFContainer;
    D.LLContainer       = DcrLiveList;
    D.LiveList.Frame    = DcrLiveList;

    D.DebuffHistory = {};

    SetRuntimeConstants_Once();

    LibStub("AceComm-3.0"):RegisterComm("DecursiveVersion", D.OnCommReceived);

    D.eventFrame = CreateFrame("Frame");
    D.eventFrame:Hide();


    D:updateBleedEffectSoundRegistrations()

    D:registerHistoryDebuffForSound()

    T._CatchAllErrors = false;

end 

local FirstEnable = true;


function D:OnEnable() 

    if T._SelfDiagnostic() == 2 then
        return false;
    end

    D.debug = D.db.global.debug;

    T._CatchAllErrors = "OnEnable"; 


    if (FirstEnable) then
        D:ExportOptions ();
        DecursiveTextFrame:SetFading(true);
        DecursiveTextFrame:SetFadeDuration(D.CONF.TEXT_LIFETIME / 3);
        DecursiveTextFrame:SetTimeVisible(D.CONF.TEXT_LIFETIME);

        self.db.RegisterCallback(self, "OnProfileChanged", "SetConfiguration")
        self.db.RegisterCallback(self, "OnProfileCopied", "SetConfiguration")
        self.db.RegisterCallback(self, "OnProfileReset", "SetConfiguration")
    end

    D:SecureHook("ShowMacroFrame", function ()
        if not D:IsHooked(MacroPopupFrame, "Hide") then
            D:Debug("Hooking MacroPopupFrame:Hide()");
            D:SecureHook(MacroPopupFrame, "Hide", function () D:UpdateMacro(); end);
        end
    end); 

    D:SecureHook("CastSpellByName", "HOOK_CastSpellByName");
    D:SecureHook(C_Item, "UseItemByName",   "HOOK_UseItemByName");


    D.eventFrame:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE");
    D.eventFrame:RegisterEvent("SPELLS_CHANGED");
    D.eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED");
    D.eventFrame:RegisterEvent("BAG_UPDATE_DELAYED");
    D.eventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED");
    if not DC.WOWC or DC.CATACLYSM then
        D.eventFrame:RegisterEvent("PLAYER_TALENT_UPDATE");
    end
    D.eventFrame:RegisterEvent("PLAYER_ALIVE"); 
    D.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
    D.eventFrame:RegisterEvent("PLAYER_LEAVING_WORLD");

    D.eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED");
    D.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED");

    D.eventFrame:RegisterEvent("PARTY_LEADER_CHANGED");

    D.eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE");

    if not DC.WOWC or DC.CATACLYSM then
        D.eventFrame:RegisterEvent("PLAYER_FOCUS_CHANGED");
    end

    D.eventFrame:RegisterEvent("UNIT_PET");

    D.eventFrame:RegisterEvent("UNIT_AURA");

    D.eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED");

    D.eventFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT");

    if not DC.RESTRICTED_AURAS then
        D.eventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
    else
        D.eventFrame:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    end

    D.eventFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN");

    self:RegisterMessage("DECURSIVE_TALENTS_AVAILABLE");

    D:ScheduleRepeatedCall("ScheduledTasks", D.ScheduledTasks, 0.3, D);

    D:SetConfiguration();

    if FirstEnable and not D.db.global.NoStartMessages then
        -- D:ColorPrint(0.3, 0.5, 1, L["IS_HERE_MSG"]);  --lnui
    end

    FirstEnable = false;

    D:StartTalentAvaibilityPolling();

    D.eventFrame:SetScript("OnEvent", D.OnEvent);

    T._CatchAllErrors = false;

end 

function D:SetConfiguration() 

    if T._SelfDiagnostic() == 2 or not D:IsEnabled() then
        return false;
    end
    local prev_CatchAllErrors = T._CatchAllErrors
    T._CatchAllErrors = "SetConfiguration"; 

    D.DcrFullyInitialized = false;
    D:CancelDelayedCall("Dcr_LLupdate");
    D:CancelDelayedCall("Dcr_MUFupdate");
    D:CancelDelayedCall("Dcr_ScanEverybody");

    D.Groups_datas_are_invalid = true;
    D.Status = {};
    D.Status.FoundSpells = {};
    D.Status.UnitFilteringTypes = {};
    D.Status.CuringSpells = {};
    D.Status.CuringSpellsPrio = {};
    D.Status.Blacklisted_Array = {};
    D.Status.UnitNum = 0;
    D.Status.DelayedFunctionCalls = {};
    D.Status.DelayedFunctionCallsCount = 0;
    D.Status.MaxConcurentUpdateDebuff = 0;
    D.Status.PrioChanged = true;
    D.Status.last_focus_GUID = false;
    D.Status.GroupUpdatedOn = 0;
    D.Status.GroupUpdateEvent = 0;
    D.Status.UpdateCooldown = 0;
    D.Status.MouseOveringMUF = false;
    D.Status.TestLayout = false;
    D.Status.TestLayoutUNum = 25;
    D.Status.Unit_Array_GUIDToUnit = {};
    D.Status.Unit_Array_UnitToGUID = {};
    D.Status.Unit_Array = {};
    D.Status.InternalPrioList = {};
    D.Status.InternalSkipList = {};
    D.Status.WaitingForSpellInfo = false;
    D.Status.t_CheckBleedDebuffsActiveIDs = {};
    D.Status.delayedDebuffReportDisabled = true; 
    D.Status.delayedDebuffOccurences = 0;
    D.Status.delayedUnDebuffOccurences = 0;
    D.Status.prio_macro = {};
    D.Status.excludedSpellIDsByClass = {}

    D.Stealthed_Units = {};

    if InCombatLockdown() then
        D.Status.Combat = true;
    end

    D.profile = D.db.profile; 
    D.classprofile = D.db.class; 

    D:reset_t_CheckBleedDebuffsActiveIDs();


    if D.db.locale.BleedEffectsKeywords:trim() ~= "" then
        D.Status.P_BleedEffectsKeywords_noCase = D:makeNoCasePattern(D.db.locale.BleedEffectsKeywords);
    else
        D.Status.P_BleedEffectsKeywords_noCase = false;
    end

    for spell, spellData in pairs(D.classprofile.UserSpells) do
        if type(spell) == 'string' then

            if not D.classprofile.oldUserSpells then
                D.classprofile.oldUserSpells = {};
            end

            D.classprofile.oldUserSpells[spell] = spellData;

            D.classprofile.UserSpells[spell] = nil;
        end
    end

    if D.classprofile.oldUserSpells then
        local itemNum = 0;

        for spell, spellData in pairs(D.classprofile.oldUserSpells) do

            itemNum = itemNum + 1;

            if type(spell) == 'string' and tonumber(spell) then
                D.classprofile.oldUserSpells[spell] = nil;

                if tonumber(spell) ~= 2139 and not D.classprofile.UserSpells[tonumber(spell)] then
                    D.classprofile.UserSpells[tonumber(spell)] = spellData;
                end

            elseif type(spell) == 'string' then 

                local spellId = D:GetSpellUsefulInfoIfKnown(spell); 

                if spellId then 

                    if not D.classprofile.UserSpells[spellId] then
                        D.classprofile.UserSpells[spellId] = spellData;
                    else
                        D.classprofile.oldUserSpells[spell] = nil; 
                    end
                end
            else
                D.classprofile.oldUserSpells[spell] = nil; 
            end

        end

        if itemNum == 0 then
            D.classprofile.oldUserSpells = nil;
        end

    end

    for spellOrItemID, spellData in pairs(D.classprofile.UserSpells) do
        if not (pcall(
            function ()
                return spellData.IsItem and (GetItemInfo(spellOrItemID * -1)) or (GetSpellName(spellOrItemID))
            end)) then
            D.classprofile.UserSpells[spellOrItemID] = nil;
        end
    end


    local oldDebuffsSkipList = {};
    D:tcopy(oldDebuffsSkipList, D.profile.DebuffsSkipList);
    for key, debuffName in pairs(oldDebuffsSkipList) do
        if type(key) == 'number' then
            if not D.defaults.profile.DebuffsSkipList[debuffName] then
                D.profile.DebuffsSkipList[debuffName] = 0;
            end
            D.profile.DebuffsSkipList[key] = nil;
        end
    end
    oldDebuffsSkipList = nil;


    if type (D.profile.OutputWindow) == "string" then
        D.Status.OutputWindow = _G[D.profile.OutputWindow];
    end


    D:Debug("Loading profile datas...");

    D:Init(); 

    D.MicroUnitF.MaxUnit = D.profile.DebuffsFrameMaxCount;

    if D.profile.MF_colors['Chronometers'] then
        D.profile.MF_colors[ "COLORCHRONOS"] = D.profile.MF_colors['Chronometers'];
        D.profile.MF_colors['Chronometers'] = nil;
    end

    D.MicroUnitF:RegisterMUFcolors(D.profile.MF_colors); 

    D.Status.Enabled = true;

    if not D.Status.HasSpell or D.profile.HideLiveList and not D.profile.ShowDebuffsFrame then
        D:SetIcon(DC.IconOFF);
    else
        D:SetIcon(DC.IconON);
    end

    if not D.profile.HideLiveList then
        self:ScheduleRepeatedCall("Dcr_LLupdate", D.LiveList.Update_Display, D.profile.ScanTime, D.LiveList);
    end

    if D.profile.ShowDebuffsFrame then
        self:ScheduleRepeatedCall("Dcr_MUFupdate", self.DebuffsFrame_Update, self.db.global.DebuffsFrameRefreshRate, self);

        if self.db.global.MFScanEverybodyTimer > 0 then
            self:ScheduleRepeatedCall("Dcr_ScanEverybody", self.ScanEveryBody, self.db.global.MFScanEverybodyTimer, self, self.db.global.ScanEverybodyReport);
        end
    end

    D.DcrFullyInitialized = true; 
    D:ShowHideButtons(true);
    D:AutoHideShowMUFs();


    D.MicroUnitF:Delayed_Force_FullUpdate(); 

    D:SetMinimapIcon();

    if     ((not next(D.profile.PrioGUIDtoNAME)) and #D.profile.PriorityList ~= 0)
        or ((not next(D.profile.SkipGUIDtoNAME)) and #D.profile.SkipList ~= 0) then
        D:ClearPriorityList();
        D:ClearSkipList();
    end


    T._CatchAllErrors = prev_CatchAllErrors; 
    D:VersionWarnings();
end 

function D:OnDisable() 
    D.Status.Enabled = false;
    D.DcrFullyInitialized = false;

    D:SetIcon("Interface\\AddOns\\Decursive\\iconOFF.tga");

    if (D.profile and D.profile.ShowDebuffsFrame) then
        D.MFContainer:Hide();
    end

    D:CancelAllTimedCalls();
    D:Debug(D:GetTimersInfo());



    LibStub("AceConfigRegistry-3.0"):NotifyChange(D.name);
    D.eventFrame:SetScript("OnEvent", nil);

    StaticPopupDialogs["Decursive_OnDisableWarning"] = {
        text = L["DISABLEWARNING"],
        button1 = "OK",
        OnAccept = function()
            return false;
        end,
        timeout = 0,
        whileDead = 1,
        hideOnEscape = false,
        showAlert = 1,
        preferredIndex = 3,
    }; 
    T._StaticPopupDialogsWasShown = true
    StaticPopup_Show("Decursive_OnDisableWarning");
end 

function D:Init() 

    if (D.profile.OutputWindow == nil or not D.profile.OutputWindow) then
        D.Status.OutputWindow = DEFAULT_CHAT_FRAME;
        D.profile.OutputWindow =  "DEFAULT_CHAT_FRAME";
    end

    if not D.db.global.NoStartMessages then
        -- D:Println("%s %s by %s", D.name, D.version, D.author);--lnui
    end

    D:Debug( "Decursive Initialization started!");

    if DC.RESTRICTED_AURAS then
        local dsCurve = C_CurveUtil.CreateColorCurve()
        dsCurve:SetType(Enum.LuaCurveType.Step)
        D.Status.dsCurve = dsCurve;

        local stealthCurve = C_CurveUtil.CreateColorCurve()
        stealthCurve:SetType(Enum.LuaCurveType.Step)
        D.Status.stealthCurve = stealthCurve
    end

    if D.profile.ShowDebuffsFrame then
        D.MicroUnitF:Show();
    else
        D.MFContainer:Hide();
    end
    D.MFContainerHandle:EnableMouse(not D.profile.HideMUFsHandle);




    DecursiveMainBar:SetScale(D.profile.LiveListScale);
    DecursiveMainBar:Show();


    DcrLiveList:SetScale(D.profile.LiveListScale);
    DcrLiveList:Show();
    D:PlaceLL();

    if D.profile.BarHidden then
        DecursiveMainBar:Hide();
    else
        DecursiveMainBar:Show();
    end

    if (D.profile.HideLiveList) then
        DcrLiveList:Hide();
    else
        DcrLiveList:ClearAllPoints();
        DcrLiveList:SetPoint("TOPLEFT", "DecursiveMainBar", "BOTTOMLEFT");
        DcrLiveList:Show();
    end

    DecursiveMainBar:SetAlpha(D.profile.LiveListAlpha);

    if (D.db.global.MacroBind == "NONE") then
        D.db.global.MacroBind = false;
    end


    D:ChangeTextFrameDirection(D.profile.CustomeFrameInsertBottom);


    D:Configure();

end 

local function SpellIterator() 
    local currentSpellTable = DC.SpellsToUse;
    local currentKey = nil;
    local iter

    iter = function()
        local ST

        currentKey, ST = next(currentSpellTable, currentKey);

        if currentKey == nil and currentSpellTable == DC.SpellsToUse then
            currentSpellTable = D.classprofile.UserSpells;
            return iter(); 
        elseif currentSpellTable == DC.SpellsToUse and D.classprofile.UserSpells[currentKey] and not D.classprofile.UserSpells[currentKey].Hidden and not D.classprofile.UserSpells[currentKey].Disabled and currentSpellTable[currentKey].MacroText then
            return iter(); 
        end

        if ST and (currentSpellTable ~= DC.SpellsToUse and (DC.SpellsToUse[currentKey] and not currentSpellTable[currentKey].MacroText or currentSpellTable[currentKey].Hidden)) then

            return iter(); 
        end

        return currentKey, ST;
    end;

    return iter;
end 

function D:ReConfigure() 

    D:Debug("|cFFFF0000D:ReConfigure was called!|r");
    if not D.DcrFullyInitialized then
        D:Debug("|cFFFF0000D:ReConfigure aborted, init incomplete!|r");
        return false;
    end

    if InCombatLockdown() then
        D:Debug("|cFFFF0000D:ReConfigure postponed, in combat!|r");
        D:AddDelayedFunctionCall (
        "Configure", self.ReConfigure,
        self);
        return false;
    end

    local SpellName = "";

    local Reconfigure = false;
    for spellID, spell in SpellIterator() do repeat

        SpellName = D.GetSpellOrItemInfo(spellID);

        spell.IsItem = (spellID < 0); 

        if spell.IsItem and not SpellName then
            self.Status.WaitingForSpellInfo = -1 * spellID;
            self:Debug("Item name not available yet");
            break;
        end

        if not spell.IsItem and D:isSpellReady(spellID, spell.Pet)
            or spell.IsItem and D:isItemUsable(-1 * spellID) then

            if spell.Disabled and D.Status.FoundSpells[SpellName] then
                D:Debug("D:ReConfigure:", SpellName, 'has been disabled');
                Reconfigure = true;
                break;
            elseif not spell.Disabled and not D.Status.FoundSpells[SpellName] then 
                D:Debug("D:ReConfigure:", SpellName, 'is new');
                Reconfigure = true;
                break;
            elseif spell.EnhancedBy then 

                if not spell.EnhancedByCheck and D.classprofile.UserSpells[spellID] then
                    spell.EnhancedByCheck = DC.SpellsToUse[spellID].EnhancedByCheck;
                    D.classprofile.UserSpells[spellID].EnhancedByCheck = spell.EnhancedByCheck;
                end

                if spell.EnhancedByCheck() then 
                    if not D.Status.FoundSpells[SpellName][3] then 
                        D:Debug("D:ReConfigure:", SpellName, 'has an enhancement that was not available b4');
                        Reconfigure = true;
                        break;
                    end
                else 
                    if D.Status.FoundSpells[SpellName][3] then 
                        D:Debug("D:ReConfigure:", SpellName, 'had an enhancement that is no longer available');
                        Reconfigure = true;
                        break;
                    end
                end
            end

        elseif D.Status.FoundSpells[SpellName] then 
            D:Debug("D:ReConfigure:", SpellName, 'is no longer available', spellID);
            Reconfigure = true;
            break;
        end
    break until true if Reconfigure then break end end 

    if Reconfigure == true then
        D:Debug("D:ReConfigure RECONFIGURATION!");
        D:Configure();
        return true;
    end
    D:Debug("D:ReConfigure No reconfiguration required!");

end 



function D:Configure() 


    if InCombatLockdown() then
        D:Debug("|cFFFF0000D:Configure postponed, in combat!|r");
        D:AddDelayedFunctionCall (
        "Configure", self.Configure,
        self);
        return false;
    end

    self.Status.HasSpell = false;
    self.Status.FoundSpells = {};
    self.Status.delayedDebuffReportDisabled = true;


    local CuringSpells = self.Status.CuringSpells;

    CuringSpells[DC.MAGIC]      = false;
    CuringSpells[DC.ENEMYMAGIC] = false;
    CuringSpells[DC.CURSE]      = false;
    CuringSpells[DC.POISON]     = false;
    CuringSpells[DC.DISEASE]    = false;
    CuringSpells[DC.CHARMED]    = false;
    CuringSpells[DC.BLEED]      = false;

    local Type, _;
    local IsSpellKnown = nil; 
    local Types = {};
    local UnitFiltering = false;
    local ActualUnitFiltering = false;
    local PermanentUnitFiltering = false;
    local IsEnhanced = false;
    local SpellName = "";

    self:Debug("Configuring Decursive...");

    for spellID, spell in SpellIterator() do repeat
        if not spell.Disabled then

            spell.IsItem = (spellID < 0); 

            if not spell.IsItem and D:isSpellReady(spellID, spell.Pet)
                or spell.IsItem and D:isItemUsable(-1 * spellID) then

                SpellName = D.GetSpellOrItemInfo(spellID);

                if spell.IsItem and not SpellName then
                    self.Status.WaitingForSpellInfo = -1 * spellID;
                    self:Debug("Item name not available yet");
                    break;
                end

                Types = spell.Types;
                UnitFiltering = false;
                ActualUnitFiltering = false;
                IsEnhanced = false;

                if spell.UnitFiltering then
                    UnitFiltering = spell.UnitFiltering;
                end

                if spell.EnhancedBy then

                    if not spell.EnhancedByCheck and D.classprofile.UserSpells[spellID] and DC.SpellsToUse[spellID] then 
                        spell.EnhancedByCheck = DC.SpellsToUse[spellID].EnhancedByCheck;
                        D.classprofile.UserSpells[spellID].EnhancedByCheck = spell.EnhancedByCheck;
                    end

                    if spell.EnhancedByCheck and spell.EnhancedByCheck() then 
                        IsEnhanced = true;

                        Types = spell.Enhancements.Types; 

                        if spell.Enhancements.UnitFiltering then 
                            UnitFiltering = spell.Enhancements.UnitFiltering;
                        end
                    end
                end

                self.Status.FoundSpells[SpellName] = {spell.Pet, spellID, IsEnhanced, spell.Better, spell.MacroText, nil};
                for _, Type in ipairs (Types) do

                    if not CuringSpells[Type]
                        or spell.Better > self.Status.FoundSpells[CuringSpells[Type]][4]
                        or not spell.UnitFiltering and self.Status.FoundSpells[CuringSpells[Type]][6] then

                        CuringSpells[Type] = SpellName;

                        if UnitFiltering and UnitFiltering[Type] then
                            self:Debug("Spell with unit filtering added :", Type, UnitFiltering[Type]);
                            self.Status.UnitFilteringTypes[Type] = UnitFiltering[Type];

                            if not ActualUnitFiltering then
                                ActualUnitFiltering = {};
                            end

                            ActualUnitFiltering[Type] = UnitFiltering[Type];
                        else
                            self.Status.UnitFilteringTypes[Type] = false;
                        end

                        self:Debug("Spell \"%s\" (%s) registered for type %d ( %s ), PetSpell: ", SpellName, D.Status.FoundSpells[SpellName][2], Type, DC.TypeNames[Type], D.Status.FoundSpells[SpellName][1]);
                        self.Status.HasSpell = true;
                    end
                end

                if ActualUnitFiltering then
                    local filteredTypeCount = 0;
                    local lastfilter = false;
                    for Type, filter in pairs(ActualUnitFiltering) do

                        if not lastfilter then
                            lastfilter = filter;
                        elseif lastfilter ~= filter then
                            lastfilter = false;
                            break;
                        end

                        filteredTypeCount = filteredTypeCount + 1;
                    end

                    if lastfilter and filteredTypeCount == #Types then 
                        D.Status.FoundSpells[SpellName][6] = lastfilter;
                    end

                end

            end
        end
    break until true end

    self:CheckCureOrder ();
    self:SetCureOrder ();

    LibStub("AceConfigRegistry-3.0"):NotifyChange(D.name);

    return true;

end 

function D:SetSpellsTranslations(FromDIAG) 

    if not T._C.DS then
        T._C.DS = {};
        T._C.EXPECTED_DUPLICATES = {};

        T._C.DSI = { 
            ["SPELL_POLYMORPH"]             =  118,
            ["SPELL_COUNTERSPELL"]          =  2139,
            ["SPELL_CYCLONE"]               =  33786,
            ["SPELL_REMOVE_CURSE_MAGE"]     =  475,
            ["SPELL_CONSUME_MAGIC"]         =  278326,
            ["SPELL_SPELLSTEAL"]            =  30449, 
            ["SPELL_CLEANSE"]               =  4987,
            ["SPELL_CLEANSE_TOXINS"]        =  213644,
            ['SPELL_HEX']                   =  51514, 
            ["CLEANSE_SPIRIT"]              =  51886,
            ["SPELL_PURGE"]                 =  370,
            ["PET_TORCH_MAGIC"]             =  171021,
            ["PET_DEVOUR_MAGIC"]            =  19505,
            ["SPELL_FEAR"]                  =  5782,
            ["DCR_LOC_SILENCE"]             =  15487,
            ["DCR_LOC_MINDVISION"]          =  2096,
            ["DREAMLESSSLEEP"]              =  15822,
            ["GDREAMLESSSLEEP"]             =  24360,
            ["MDREAMLESSSLEEP"]             =  28504,
            ["ANCIENTHYSTERIA"]             =  19372,
            ["IGNITE"]                      =  19659,
            ["TAINTEDMIND"]                 =  16567,
            ["MAGMASHAKLES"]                =  19496,
            ["CRIPLES"]                     =  33787,
            ["DUSTCLOUD"]                   =  26072,
            ["WIDOWSEMBRACE"]               =  28732,
            ["SONICBURST"]                  =  39052,
            ["DELUSIONOFJINDO"]             =  24306,
            ["MUTATINGINJECTION"]           =  28169,
            ['Banish']                      =  710,
            ['Frost Trap Aura']             =  13810,
            ['Arcane Blast']                =  30451,
            ['Prowl']                       =  5215,
            ['Stealth']                     =  1784,
            ['Shadowmeld']                  =  58984,
            ['Invisibility']                =  66,
            ['Lesser Invisibility']         =  7870,
            ['Unstable Affliction']         =  30108,
            ['Fluidity']                    =  138002,
            ['Vampiric Touch']              =  34914,
            ["SPELL_REMOVE_CORRUPTION"]     =  2782,
            ["PET_SINGE_MAGIC"]             =  89808, 
            ["PET_SINGE_MAGIC_PVP"]         =  212623, 
            ["PET_SEAR_MAGIC"]              =  115276, 
            ["SPELL_PURIFY"]                =  527,
            ["SPELL_PURIFY_DISEASE"]        =  213634,
            ["IMPROVED_PURIFY"]             =  390632,
            ["SPELL_DISPELL_MAGIC"]         =  528,
            ["PURIFY_SPIRIT"]               =  77130, 
            ["IMPROVED_PURIFY_SPIRIT"]      =  383016, 
            ["SPELL_NATURES_CURE"]          =  88423,
            ["SPELL_DETOX_1"]               =  115450, 
            ["SPELL_DETOX_2"]               =  218164, 
            ["SPELL_IMPROVED_DETOX"]        =  388874, 
            ["SPELL_DIFFUSEMAGIC"]          =  122783, 
            ["SPELL_COMMAND_DEMON"]         =  119898, 
            ['Greater Invisibility']        =  110959,
            ['SPELL_MENDINGBANDAGE']        =  212640,
            ['SPELL_REVERSEMAGIC']          =  205604,
            ['SPELL_WILL_OF_THE_FORSAKEN']  =  7744,
            ['SPELL_EXPUNGE']               =  365585,
            ['SPELL_NATURALIZE']            =  360823,
            ['SPELL_CAUTERIZING_FLAME']     =  374251,
            ['SPELL_POISON_CLEANSING_TOTEM']=  383013, 
            ['DEBUFF_VOID_RIFT']            =  440313, 
        }; 

        T._C.EXPECTED_DUPLICATES = {
            {"SPELL_DETOX_1", "SPELL_DETOX_2"},
            {"PET_SINGE_MAGIC", "PET_SINGE_MAGIC_PVP"},
        }

        if DC.WOWC then
            if not DC.CATACLYSM then
                local DSI_REMOVED_OR_CHANGED_IN_CLASSIC = { 
                    ['Invisibility']            = 66,
                    ['Shadowmeld']              = 58984,
                    ["SPELL_DISPELL_MAGIC"]     = 528,
                    ["SPELL_PURIFY"]            = 527,
                    ["Fluidity"]	            = 138002,
                    ["SPELL_SPELLSTEAL"]	    = 30449,
                    ["SPELL_CONSUME_MAGIC"]	    = 278326,
                    ["PET_TORCH_MAGIC"]	        = 171021,
                    ["SPELL_HEX"]	            = 51514,
                    ["SPELL_CYCLONE"]	        = 33786,
                    ["SPELL_DETOX_1"]	        = 115450,
                    ["Unstable Affliction"]	    = 30108,
                    ["SPELL_REVERSEMAGIC"]	    = 205604,
                    ["PET_SEAR_MAGIC"]	        = 115276,
                    ["SPELL_COMMAND_DEMON"]	    = 119898,
                    ["Greater Invisibility"]    = 110959,
                    ["SPELL_MENDINGBANDAGE"]    = 212640,
                    ["CRIPLES"]	                = 33787,
                    ["Arcane Blast"]	        = 30451,
                    ["SPELL_DETOX_2"]	        = 218164,
                    ["SPELL_IMPROVED_DETOX"]    = 388874,
                    ["MDREAMLESSSLEEP"]	        = 28504,
                    ["PURIFY_SPIRIT"]	        = 77130,
                    ["SONICBURST"]	            = 39052,
                    ["SPELL_PURIFY_DISEASE"]    = 213634,
                    ["IMPROVED_PURIFY"]         = 390632,
                    ["Vampiric Touch"]	        = 34914,
                    ["CLEANSE_SPIRIT"]	        = 51886,
                    ["SPELL_NATURES_CURE"]	    = 88423,
                    ["PET_SINGE_MAGIC"]	        = 89808,
                    ["PET_SINGE_MAGIC_PVP"]	    = 212623,
                    ["SPELL_CLEANSE_TOXINS"]    = 213644,
                    ["SPELL_DIFFUSEMAGIC"]	    = 122783,
                    ["SPELL_REMOVE_CORRUPTION"] = 2782,
                    ['SPELL_EXPUNGE']           = 365585,
                    ['SPELL_NATURALIZE']        = 360823,
                    ['SPELL_CAUTERIZING_FLAME'] = 374251,
                    ["IMPROVED_PURIFY_SPIRIT"]  = 383016, 
                    ['SPELL_POISON_CLEANSING_TOTEM']= 383013, 
                    ['DEBUFF_VOID_RIFT']            =  440313, 
                } 

                for name, sid in pairs(DSI_REMOVED_OR_CHANGED_IN_CLASSIC) do
                    T._C.DSI[name] = nil;
                end

                T._C.DSI["SPELL_REMOVE_CURSE_DRUID"]  = 2782;
                T._C.DSI["SPELL_REMOVE_CURSE_MAGE"]   = 475;
                if not DC.BCC and not DC.WOTLK then
                    T._C.DSI["SPELL_REMOVE_GREATER_CURSE"]= 412113; 
                end
                T._C.DSI["SPELL_PURGE"]               = 370;
                T._C.DSI["SPELL_CLEANSE"]             = 4987;
                T._C.DSI["SPELL_FEAR"]                = 5782;
                T._C.DSI["SPELL_POLYMORPH"]           = 118;
                T._C.DSI["SPELL_DISPELL_MAGIC"]       = 527;
                T._C.DSI["SPELL_PURIFY"]              = 1152;
                T._C.DSI["SPELL_ABOLISH_DISEASE"]     = 552;
                T._C.DSI["SPELL_ABOLISH_POISON"]      = 2893;
                T._C.DSI["SPELL_CURE_DISEASE_PRIEST"] = 528;
                if not DC.WOTLK then 
                    T._C.DSI["SPELL_CURE_DISEASE_SHAMAN"] = 2870;
                end
                T._C.DSI["SPELL_CURE_POISON_SHAMAN"]  = 526;
                T._C.DSI["SPELL_CURE_POISON_DRUID"]   = 8946;
                T._C.DSI["PET_DEVOUR_MAGIC"]          = 19505;
                T._C.DSI["SONICBURST"]                = 8281;
                T._C.DSI["CRIPLES"]                   = 11443;
                T._C.DSI["Shadowmeld"]                = DC.WOTLK and 58984 or 20580;
                T._C.DSI["SPELL_DISPELL_MAGIC_PRIEST_R2"] = 988;

                T._C.EXPECTED_DUPLICATES = {
                    {"SPELL_DISPELL_MAGIC", "SPELL_DISPELL_MAGIC_PRIEST_R2"},
                }

                if not DC.WOTLK then
                    table.insert(T._C.EXPECTED_DUPLICATES, {"SPELL_CURE_DISEASE_PRIEST", "SPELL_CURE_DISEASE_SHAMAN"});
                    table.insert(T._C.EXPECTED_DUPLICATES, {"SPELL_CURE_POISON_SHAMAN", "SPELL_CURE_POISON_DRUID"});
                end

            else
                T._C.DSI = {
                    ["SPELL_POLYMORPH"]             =  118,
                    ["SPELL_COUNTERSPELL"]          =  2139,
                    ["SPELL_CYCLONE"]               =  33786,
                    ["SPELL_CLEANSE"]               =  4987,
                    ["SPELL_HAND_OF_SACRIFICE"]     =  6940,
                    ["PASSIVE_ABSOLVE"]             =  140333,
                    ["SPELL_CLEANSE_FROM_SYMBIOSIS"]=  122288,
                    ["SPELL_PURGE_FROM_SYMBIOSIS"]  =  110802,
                    ["SPELL_CYCLONE_FROM_SYMBIOSIS"]=  113506,
                    ['SPELL_TRANQUILIZING_SHOT']    =  19801,
                    ['SPELL_HEX']                   =  51514, 
                    ["CLEANSE_SPIRIT"]              =  51886,
                    ["SPELL_PURGE"]                 =  370,
                    ["PET_FEL_CAST"]                =  19505,
                    ["SPELL_FEAR"]                  =  5782,
                    ["DCR_LOC_SILENCE"]             =  15487,
                    ["DCR_LOC_MINDVISION"]          =  2096,
                    ["DREAMLESSSLEEP"]              =  15822,
                    ["GDREAMLESSSLEEP"]             =  24360,
                    ["MDREAMLESSSLEEP"]             =  28504,
                    ["ANCIENTHYSTERIA"]             =  19372,
                    ["IGNITE"]                      =  19659,
                    ["TAINTEDMIND"]                 =  16567,
                    ["MAGMASHAKLES"]                =  19496,
                    ["CRIPLES"]                     =  33787,
                    ["DUSTCLOUD"]                   =  26072,
                    ["WIDOWSEMBRACE"]               =  28732,
                    ["SONICBURST"]                  =  39052,
                    ["DELUSIONOFJINDO"]             =  24306,
                    ["MUTATINGINJECTION"]           =  28169,
                    ['Banish']                      =  710,
                    ['Frost Trap Aura']             =  13810,
                    ['Arcane Blast']                =  30451,
                    ['Prowl']                       =  5215,
                    ['Stealth']                     =  1784,
                    ['Camouflage']                  =  51755,
                    ['Shadowmeld']                  =  58984,
                    ['Invisibility']                =  66,
                    ['Lesser Invisibility']         =  7870,
                    ['Ice Armor']                   =  7302,
                    ['Unstable Affliction']         =  30108,
                    ['Fluidity']                    =  138002,
                    ['Vampiric Touch']              =  34914,
                    ['Flame Shock']                 =  8050,
                    ["SPELL_REMOVE_CURSE"]          =  475, 
                    ["SPELL_REMOVE_CORRUPTION"]     =  2782,
                    ["SPELL_SINGE_MAGIC"]           =  89808, 
                    ["SPELL_PURIFY"]                =  527,
                    ["SPELL_DISPELL_MAGIC"]         =  528,
                    ["PURIFY_SPIRIT"]               =  77130, 
                    ["PASSIVE_SACRED_CLEANSING"]    =  53551,
                    ["PASSIVE_INTERNAL_MEDICINE"]   =  115451,
                    ["SPELL_NATURES_CURE"]          =  88423,
                    ["SHROUD_OF_CONCEALMENT"]       =  115834, 
                    ["SPELL_DETOX"]                 =  115450, 
                    ["SPELL_DIFFUSEMAGIC"]          =  122783, 
                    ["SPELL_COMMAND_DEMON"]         =  119898, 
                    ["SPELL_SYMBIOSIS"]             =  110309, 
                    ["SPELL_SYMBIOSIS_PRIEST"]      =  110502, 
                    ['Greater Invisibility']        =  110959,
                    ['GLYPH_OF_ICY_TOUCH']          =  58631, 
                    ['SPELL_ICY_TOUCH']             =  45477, 
                    ['SPELL_WILL_OF_THE_FORSAKEN']  =  7744,
                }

                T._C.EXPECTED_DUPLICATES = {
                     {"SPELL_CYCLONE", "SPELL_CYCLONE_FROM_SYMBIOSIS"},
                     {"SPELL_PURGE", "SPELL_PURGE_FROM_SYMBIOSIS"},
                     {"SPELL_CLEANSE", "SPELL_CLEANSE_FROM_SYMBIOSIS"},
                     {"SPELL_SYMBIOSIS", "SPELL_SYMBIOSIS_PRIEST"},
                }
            end

        end
    end

    local DS  = T._C.DS;
    local DSI = T._C.DSI;



    local duplicates = {};
    local alpha = false;
    local Sname, Sids, Sid, _, ok;
    ok = true;
    for Sname, Sid in pairs(DSI) do

        DS[Sname] = (GetSpellName(Sid));

        if FromDIAG and DS[Sname] then
            if not duplicates[DS[Sname]] then
                duplicates[DS[Sname]] = {Sname};
            else
                duplicates[DS[Sname]][#duplicates[DS[Sname]] + 1] = Sname;
            end

        end

        if not DS[Sname] then
            if random (1, 15000) == 2323 or FromDIAG then
                D:AddDebugText("SpellID:|cffff0000", Sid, "no longer exists.|r This was supposed to represent the spell", Sname);
                D:errln("SpellID:", Sid, "no longer exists. This was supposed to represent the spell", Sname);
            end
            DS[Sname] = "_LOST SPELL_";
        end
    end

    if FromDIAG then
        local compareDuplicates = function (d1, d2)
            if #d1 ~= #d2 then
                return false;
            end
            table.sort(d1);
            table.sort(d2);

            for i, _ in ipairs(d1) do
                if d1[i] ~= d2[i] then
                    return false;
                end
            end

            return true;
        end
        for _, Snames in ipairs(T._C.EXPECTED_DUPLICATES) do
            if DS[Snames[1]] and duplicates[DS[Snames[1]]] then
                if compareDuplicates(Snames, duplicates[DS[Snames[1]]]) then
                    duplicates[DS[Snames[1]]] = nil;
                else
                    D:AddDebugText("Expected duplicates diverges for", Snames[1]);
                end
            else
                D:AddDebugText("Expected duplicates not found for", Snames[1]);
            end
        end 
        for spell, ids in pairs(duplicates) do
            if #ids > 1 then
                local dub = "";

                for _, id in ipairs(ids) do
                    dub = dub .. ", " .. id;
                end
                D:AddDebugText("|cffffAA22Unexpected duplicates found for", spell, ':|r ', dub);
            end
        end
    end

    return ok;

end 



do

    local BlizzardIsAnnoyingComment = "# Ask Blizzard to re-add support for macrotext attribute dropped in wow 11 if you do not want to see this macro...\n"

    local function updateMacroByName(macroName, icon, macroText, notEditable) 
        if not D.Status.createdMacros then
            D.Status.createdMacros = {};
        end

        local createdMacros = D.Status.createdMacros

        local updatedMacroText = notEditable and BlizzardIsAnnoyingComment..macroText or macroText

        if (updatedMacroText:len() > 256) then
            updatedMacroText = macroText
        end

        local catchAllErrorBackup = T._CatchAllErrors;
        T._CatchAllErrors = false; 

        if GetMacroIndexByName(macroName) ~= 0 then
            if notEditable or not D.profile.AllowMacroEdit then
                EditMacro(GetMacroIndexByName(macroName), macroName, icon, updatedMacroText);
                if notEditable then
                    createdMacros[macroName] = true
                end
                D:Debug(("Macro '%s' updated"):format(macroName));
            else
                D:Debug(("Macro '%s' not updated due to AllowMacroEdit"):format(macroName));
            end
        else
            local success, err = pcall(CreateMacro, macroName, icon, updatedMacroText) 

            if success then
                D:Debug(("Macro '%s' created"):format(macroName))
                if notEditable then
                    createdMacros[macroName] = true
                end
            else
                D:errln(("Too many macros exist, Decursive cannot create its '%s' macro"):format(macroName));
                T._CatchAllErrors = catchAllErrorBackup;
                return false;
            end
        end

        T._CatchAllErrors = catchAllErrorBackup;

        return true;
    end 

    function D:SetMacrosPerPrioTable(unit)
        local prio_macro = D.Status.prio_macro;
        local tmp;

        for Spell, Prio in pairs(D.Status.CuringSpellsPrio) do

            if not D.Status.FoundSpells[Spell][5] then 

                    prio_macro[Prio] = {
                        macroText = ("%s/%s [@%s, help][@%s, harm] %s"):format(
                          not D.Status.FoundSpells[Spell][1] and "/stopcasting\n" or "", 
                          D.Status.FoundSpells[Spell][2] > 0 and "cast" or "use", 
                          unit, unit,
                          Spell
                        ),
                        unitFiltering = D.Status.FoundSpells[Spell][6]
                    }
            else
                tmp = D.Status.FoundSpells[Spell][5];
                tmp = tmp:gsub("UNITID", unit);
                if tmp:len() < 256 then 
                    prio_macro[Prio] = {
                        macroText = tmp,
                        unitFiltering = D.Status.FoundSpells[Spell][6]
                    }
                else
                    D:errln("Macro too long for prio", Prio);
                end
            end

        end

    end

    function D:UpdateMacro () 


        if D.profile.DisableMacroCreation then
            return false;
        end

        if InCombatLockdown() then
            D:AddDelayedFunctionCall (
            "UpdateMacro", self.UpdateMacro,
            self);
            return false;
        end
        D:Debug("UpdateMacro called");

        local CuringSpellsPrio  = D.Status.CuringSpellsPrio;
        local ReversedCureOrder = D.Status.ReversedCureOrder;
        local CuringSpells      = D.Status.CuringSpells;


        local Spells = {};
        for Spell, Prio in pairs(D.Status.CuringSpellsPrio) do 
            Spells[Prio] = Spell;
        end

        if (next (Spells)) then
            for i=1,4 do
                if (not Spells[i]) then
                    table.insert (Spells, CuringSpells[ReversedCureOrder[1] ]);
                end
            end
        end

        local MacroParameters = {
            D.CONF.MACRONAME,
            "INV_MISC_QUESTIONMARK", 
            next(Spells) and string.format("/stopcasting\n/cast [@mouseover,nomod,exists] %s;  [@mouseover,exists,mod:ctrl] %s; [@mouseover,exists,mod:shift] %s", unpack(Spells)) or "/script DecursiveRootTable.Dcr:Println('"..L["NOSPELL"].."')",
        };

        local catchAllErrorBackup = T._CatchAllErrors;
        T._CatchAllErrors = false; 

        updateMacroByName(unpack(MacroParameters));

        D:SetMacroKey(D.db.global.MacroBind);

        T._CatchAllErrors = catchAllErrorBackup;
        return true;

    end 
end




function D:LocalizeBindings () 

    BINDING_NAME_DCRSHOW    = L["BINDING_NAME_DCRSHOW"];
    BINDING_NAME_DCRMUFSHOWHIDE = L["BINDING_NAME_DCRMUFSHOWHIDE"];
    BINDING_NAME_DCRPRADD     = L["BINDING_NAME_DCRPRADD"];
    BINDING_NAME_DCRPRCLEAR   = L["BINDING_NAME_DCRPRCLEAR"];
    BINDING_NAME_DCRPRLIST    = L["BINDING_NAME_DCRPRLIST"];
    BINDING_NAME_DCRPRSHOW    = L["BINDING_NAME_DCRPRSHOW"];
    BINDING_NAME_DCRSKADD   = L["BINDING_NAME_DCRSKADD"];
    BINDING_NAME_DCRSKCLEAR = L["BINDING_NAME_DCRSKCLEAR"];
    BINDING_NAME_DCRSKLIST  = L["BINDING_NAME_DCRSKLIST"];
    BINDING_NAME_DCRSKSHOW  = L["BINDING_NAME_DCRSKSHOW"];
    BINDING_NAME_DCRSHOWOPTION = L["BINDING_NAME_DCRSHOWOPTION"];

end 



T._LoadedFiles["DCR_init.lua"] = "2.9.0-RC4";


