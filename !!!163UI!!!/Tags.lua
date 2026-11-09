local _, U1 = ...;
local L = U1.L

function U1IsAbyUIVendor(name)
    local reg, vendor = U1IsAddonRegistered(name)
    if U1AddonHasTag(name, "BETA") then return nil end
    if not UI163_USER_MODE then
        return reg and vendor and true
    else
        return reg and true
    end
end

local function loadedFilter(name)
    local info = U1GetAddonInfo(name);
    return (not U1DB or not U1DB.selectedTag or U1AddonHasTag(name, U1DB.selectedTag)) and U1IsAddonEnabled(name)
end
local function notLoadedFilter(name)
    local info = U1GetAddonInfo(name);
    return (not U1DB or not U1DB.selectedTag or U1AddonHasTag(name, U1DB.selectedTag)) and not U1IsAddonEnabled(name)
end

local hide = {hide = 1,}
U1.TAGS = {
    ALL = {
        text = L["全部插件"],
        order = 1,
        hide = 1,
        filter = function(name) return true end,
    },

    GOOD = {
        text = L["精新推荐"],
        order = 2,
    },

    ABYUI = { text = LOCALE_zhCN and "老农整合" or "老農整合", hide = 1, filter = U1IsAbyUIVendor, },

    SINGLE = {
        order = 6,
        filter = function(name) return not U1AddonHasTag(name, "BETA") and not U1IsAbyUIVendor(name) end,
        hide = 1,
    },
	
    NOTAGS = {
        order = -1,
        filter = function(name)
            local info = U1GetAddonInfo(name)
            return (not info.registered or UI163_USER_MODE) and #info.tags == 0
        end,
        hide = 1,
    },

    CLASS = {
        order = 15,
        text = UnitClass("player")..L["专用"],
        filter = function(name)
            return U1AddonHasTag(name, "CLASS") and U1AddonHasTag(name, U1PlayerClass);
        end
    },

    LOADED = { filter = loadedFilter, hide = 1, },
    NLOADED = { filter = notLoadedFilter, hide = 1, },

    RAID = 1,
    BIG = 1,
    TRADING = 1,
    INTERFACE = 1,
    CHAT = 1,
    PVP = 1,
    COMBATINFO = 1,
    MAPQUEST = 1,
    GARRISON = 1,
    MANAGEMENT = 1,
    ITEM = 1,
    DATA = 1,
    DEV = DEBUG_MODE and {order=0} or hide,
    BETA = DEBUG_MODE and {order=0} or hide,

    HUNTER = hide, WARLOCK = hide, PRIEST = hide, PALADIN = hide, MAGE = hide, ROGUE = hide, DRUID = hide, SHAMAN = hide, WARRIOR = hide, DEATHKNIGHT = hide, MONK = hide, DEMONHUNTER = hide, EVOKER = hide,
}


TAG_BETA = "BETA"
TAG_TRADING = "TRADING"
TAG_ITEM = "ITEM"
TAG_DATA = "DATA"
TAG_RAID = "RAID"
TAG_COMBATINFO = "COMBATINFO"
TAG_PVP = "PVP"
TAG_INTERFACE = "INTERFACE"
TAG_CHAT = "CHAT"
TAG_BIG = "BIG"
TAG_MAPQUEST = "MAPQUEST"
TAG_GARRISON = "GARRISON"
TAG_MANAGEMENT = "MANAGEMENT"
TAG_GOOD = "GOOD"
TAG_DEV = "DEV"

TAG_CLASS = "CLASS"

for i=1, GetNumClasses() do
    local loc, eng, id = GetClassInfo(i)
    _G['TAG_'..eng] = eng
end