function u1copy(fromTable, toTable)
    toTable = toTable or {}
    if not fromTable then return end

    for k,v in pairs(fromTable) do
        toTable[k] = v;
    end

    return toTable;
end

copy = copy or u1copy
local slotWeight = {
    ["INVTYPE_RELIC"] = 0.3164,
    ["INVTYPE_TRINKET"] = 0.5625,
    ["INVTYPE_2HWEAPON"] = 2.000,
    ["INVTYPE_WEAPONMAINHAND"] = 1.0000,
    ["INVTYPE_WEAPONOFFHAND"] = 1.0000,
    ["INVTYPE_RANGED"] = 2,
    ["INVTYPE_THROWN"] = 0,
    ["INVTYPE_RANGEDRIGHT"] = 2,
    ["INVTYPE_SHIELD"] = 1.0000,
    ["INVTYPE_WEAPON"] = 1.0000,
    ["INVTYPE_HOLDABLE"] = 1.0000,
    ["INVTYPE_HEAD"] = 1.0000,
    ["INVTYPE_NECK"] = 0.5625,
    ["INVTYPE_SHOULDER"] = 0.7500,
    ["INVTYPE_CHEST"] = 1.0000,
    ["INVTYPE_ROBE"] = 1.0000,
    ["INVTYPE_WAIST"] = 0.7500,
    ["INVTYPE_LEGS"] = 1.0000,
    ["INVTYPE_FEET"] = 0.75,
    ["INVTYPE_WRIST"] = 0.5625,
    ["INVTYPE_HAND"] = 0.7500,
    ["INVTYPE_FINGER"] = 0.5625,
    ["INVTYPE_CLOAK"] = 0.5625,
}
local TYPE_WAND = "Wand"
local TYPE_WANDS = "Wands"
if(GetLocale()=="zhCN" or GetLocale()=="zhTW") then TYPE_WAND="魔杖" TYPE_WANDS="魔杖" end
local ItemUpgradeInfo = LibStub("LibItemUpgradeInfo-1.0")
local pattern = ITEM_LEVEL:gsub("%%d", "(%%d+)")
local extractLink = "\124c([0-9a-zA-Z:]+)\124H(item:.-)\124h.-\124h"
local cache = {}
local color2quality = {}
for i=1, 7 do color2quality[select(4, C_Item.GetItemQualityColor(i))] = i end

function U1GetItemLevelByScanTooltip(itemLink, slot)
    local name, _, quality, ilevel, colorcode, extract

    if slot then
        itemLink = GetInventoryItemLink(itemLink, slot)
    else
        _ ,_ , colorcode, extract = itemLink:find(extractLink)
        if not extract then return nil end
        if cache[extract] then return cache[extract], color2quality[colorcode] end
        name, _, quality, ilevel = C_Item.GetItemInfo(itemLink)
        if quality == nil then quality = color2quality[colorcode] end
    end

    if not itemLink then return end
    local tData

    if slot then
        tData = C_TooltipInfo.GetInventoryItem(itemLink, slot)
    else
        tData = C_TooltipInfo.GetHyperlink(itemLink)
    end

	for i = 2, 4 do
        local line = tData.lines and tData.lines[i]

        if line then
            local text = line.leftText

            if text then
                local _, _, v = text:find(pattern)

                if v then
                    v = tonumber(v)
                    if quality ~= 6 and extract then cache[extract] = v end

                    return v
                end
            end
        end
    end

    return ItemUpgradeInfo:GetUpgradedItemLevel(itemLink) or ilevel, quality
end

function U1GetRealItemLevel(link, unit, slot)
    return U1GetItemLevelByScanTooltip(link)
end

local function GetRealInventoryType(link)
    local _, _, quality, _, _, _, typeName, _, invType = C_Item.GetItemInfo(link)

    if invType == "INVTYPE_RANGEDRIGHT" and (typeName==TYPE_WAND or typeName==TYPE_WANDS) then
        invType = "INVTYPE_WEAPON"
    end

    return invType
end

local function GetItemScore(link, blizzard, unit, slot)
    if not (link) then return end
    local ilevel = U1GetRealItemLevel(link, unit, slot)
    local invType = GetRealInventoryType(link)

    return ilevel, invType, blizzard and 1 or slotWeight[invType];
end

function U1GetInventoryLevelColor(avgLevel, quality)
    local STEP1, STEP2, STEP3, STEP4, STEP5, STEP6 = 597, 623, 636, 649, 662, 675

    if quality and (quality < 3 or quality > 4) then
        local r,g,b = C_Item.GetItemQualityColor(quality)

        return r,g,b
    end

    if not avgLevel or avgLevel<=0 then return .5, .5, .5 end

    if avgLevel < STEP6 then
        return 1, 0.82, 0
    else
        return 1, 0.82, 0
    end
end

local itemLinks = {}
local ItemStats = {}

function U1GetInventoryLevel(unit, blizzard)
    if not UnitIsPlayer(unit) then return end
    if(blizzard==nil) then blizzard = select(4,GetBuildInfo())>40200 end
    table.wipe(itemLinks)

    for i = 1, 17 do
        if i ~= 4 and GetInventoryItemTexture(unit, i) then
            itemLinks[i] = GetInventoryItemLink(unit, i)
            if not itemLinks[i] then return end
        end
    end

    local _, class = UnitClass(unit);
    local invType16, quality16, iLevel16, _
    if itemLinks[16] then _, _, quality16, _, _, _, _, _, invType16 = C_Item.GetItemInfo(itemLinks[16]) end
    local warriorTitan = not blizzard and (class=="WARRIOR") and itemLinks[16] and itemLinks[17] and (invType16 == "INVTYPE_2HWEAPON")
    local count, totalScore, totalLevel, totalMod, totalPVP = 0, 0, 0, 0, 0

    for i = 1, 17 do
        local link = itemLinks[i]

        if (link) then
            local ilevel, invType, mod = GetItemScore(link, blizzard, unit, i);
            if i == 16 then iLevel16 = ilevel end

            if mod and ilevel then
                if not blizzard then
                    if warriorTitan and (i == 16 or i == 17) then
                        mod = mod * 0.5
                    end

                    totalScore = totalScore + ilevel * mod
                    totalMod = totalMod + mod
                end

                count = count + 1
                totalLevel = totalLevel + ilevel
            end
        end
    end

    local avgLevel, avgLevelEquiped
    local slotCount = 16

    if blizzard then
        if iLevel16 and not itemLinks[17] and (invType16 == "INVTYPE_2HWEAPON" or invType16 == "INVTYPE_RANGEDRIGHT" or invType16 == "INVTYPE_RANGED" or quality16 == 6) then
            totalLevel = totalLevel + iLevel16
            count = count + 1
        end

        avgLevel = totalLevel / slotCount;
    else
        avgLevel = totalMod > 0 and totalScore / totalMod or 0;
    end

    local r, g, b = U1GetInventoryLevelColor(avgLevel)
    local color = string.format("%02x%02x%02x", r * 255, g * 255, b * 255)
    local precise = avgLevel
    avgLevel = avgLevel > 0 and tonumber(string.format("%.1f", avgLevel)) or 0

    return avgLevel, color, totalPVP, totalLevel, count, slotCount, itemLinks, string.format("%0.3f", precise)
end
do
    local enchantables = {
        Finger0Slot = "戒",
        Finger1Slot = "戒",
        MainHandSlot = "武",
        BackSlot = "披",
        ChestSlot = "胸",
        WristSlot = "腕",
        FeetSlot = "脚",
        LegsSlot = "腿",
    }

    function U1GetUnitEnchantInfo(unit, waist_extra_slot)
        local total, hasenchant = 0, 0
        local missing = ""

        for slot, shortname in next, enchantables do
            local link = GetInventoryItemLink(unit, GetInventorySlotInfo(slot))

            if(link) then
                local enchantid = link:match'item:%d+:(%d+):'
                enchantid = enchantid and tonumber(enchantid)
                total = total + 1

                if(enchantid and enchantid > 0) then
                    hasenchant = hasenchant + 1
                else
                    if(slot == 'WaistSlot' and waist_extra_slot) then
                        hasenchant = hasenchant + 1
                    elseif #missing<12 then
                        missing = missing..shortname
                    end
                end
            end
        end

        return total, hasenchant, missing
    end
end

local slots = { "Head", "Neck", "Shoulder", "Shirt", "Chest", "Waist", "Legs", "Feet", "Wrist", "Hands", "Finger0", "Finger1", "Trinket0", "Trinket1", "Back", "MainHand", "SecondaryHand", }
do
    local fmt = string.format
    local gem_slots = {
        EMPTY_SOCKET = true,
        EMPTY_SOCKET_BLUE = true,
        EMPTY_SOCKET_COGWHEEL = true,
        EMPTY_SOCKET_HYDRAULIC = true,
        EMPTY_SOCKET_META = true,
        EMPTY_SOCKET_NO_COLOR = true,
        EMPTY_SOCKET_PRISMATIC = true,
        EMPTY_SOCKET_RED = true,
        EMPTY_SOCKET_YELLOW = true,
        EMPTY_SOCKET_PUNCHCARDYELLOW = false,
        EMPTY_SOCKET_PUNCHCARDRED = false,
        EMPTY_SOCKET_PUNCHCARDBLUE = false,
        EMPTY_SOCKET_DOMINATION = false,
    }
    local _item_stat_tbl = {}
    local get_item_stats = function(item)
        wipe(_item_stat_tbl)

        return C_Item.GetItemStats(item)
    end

    function U1GetUnitGemInfo(unit)
        local gem_s = 0
        local slot_s = 0
        local top_s, sec_s, oth_s = 0, 0, 0
        local waist_extra_slot = false

        for id, slot in next, slots do
            local link = GetInventoryItemLink(unit, id)

            if(link) then
                local i_slot, i_gem = 0, 0
                local stats = get_item_stats(link)
                if stats==nil then return UNKNOWN end

                for k, v in next, stats do
                    if(gem_slots[k]) then
                        i_slot = i_slot + v
                    end
                end

                slot_s = slot_s + i_slot

                if i_slot > 0 then
                    for i = 1, 3 do
                        local gemname, gemlink = C_Item.GetItemGem(link, i)

                        if(gemlink) then
                            local name, link, quality, iLevel, reqLevel, itype, subType = C_Item.GetItemInfo(gemlink)
                            gem_s = gem_s + 1

                            if(quality >= 3) then
                                sec_s = sec_s + 1
                            else
                                oth_s = oth_s + 1
                            end

                            i_gem = i_gem + 1
                        end
                    end
                end
            end
        end

        slot_s = math.max(slot_s, gem_s)
        local fc = NORMAL_FONT_COLOR_CODE
        local res

        if slot_s == 0 or gem_s == 0 then
            res ="0"
        else
            res = fmt('%d/%d', gem_s, slot_s)
        end

        return res, waist_extra_slot, gem_s, slot_s
    end
end

local function GetItemIDFromLink(link)

	if not link then
		return
	end

	local found, _, str = link:find("^|c%x+|H(.+)|h%[.+%]")

	if not found then
		return
	end

	local _, ID = (":"):split(str)

	return tonumber(ID)
end

local pattern = "^%+([0-9,]+) ([^ ]+)$"
local patternDual = "^%+([0-9,]+) ([^ ]+) 和 %+([0-9,]+) ([^ ]+)$"
local patternDual2 = "^%+([0-9,]+) ([^ ]+)，%+([0-9,]+) ([^ ]+)$"
local patternMore = "%+([0-9,]+) ([^ ]-)\124?r?$"
local ALL_PRIMARY_STATS = 99
local ATTRS = {
    [STAT_CRITICAL_STRIKE]  = 1,
    [STAT_HASTE]            = 2,
    [STAT_VERSATILITY]      = 3,
    [STAT_MASTERY]          = 4,
    [ITEM_MOD_STRENGTH_SHORT] = 5,
    [ITEM_MOD_AGILITY_SHORT] = 6,
    [ITEM_MOD_INTELLECT_SHORT] = 8,
    [STAT_LIFESTEAL] = 11,
    [STAT_AVOIDANCE] = 12,
    [STAT_SPEED] = 13,
    ["主属性"] = ALL_PRIMARY_STATS,
}
U1ATTRSNAME = {} for k,v in pairs(ATTRS) do U1ATTRSNAME[v] = k end
local cache, primary_stats = {}, {}

function U1GetItemStats(link, slot, tbl, includeGemEnchant, classID, specID)
    local stats
    if tbl then wipe(tbl) stats = tbl end

    if slot == nil and includeGemEnchant and cache[link] and (not specID or primary_stats[specID]) then
        tbl = u1copy(cache[link], tbl)

        if specID and primary_stats[specID] then
            for i=5, 8 do if i~=primary_stats[specID]+4 then tbl[i] = nil end end
        end

        return tbl
    end

    local tData

    if slot == nil then
        tData = C_TooltipInfo.GetHyperlink(link, classID, specID)
    else
        tData = C_TooltipInfo.GetInventoryItem(link, slot)
    end

    local line2 = tData.lines and tData.lines[2]

    if line2 then
        line2 = line2.leftText
    end

    for i = 5, #tData.lines, 1 do
        local line = tData.lines[i]
        local txt = line.leftText

        if txt then
            txt = txt:gsub(" \124A.-\124a", "")
            txt = txt:gsub("\124c%x%x%x%x%x%x%x%x", ""):gsub("\124r", "")
            local _, _, value1, attr1, value2, attr2 = txt:find(patternDual)

            if not value1 then
                _, _, value1, attr1, value2, attr2 = txt:find(patternDual2)
            end

            if attr1 and attr2 then
                stats = stats or {}

                if ATTRS[attr1] then
                    value1 = tonumber((value1:gsub(",", "")))
                    stats[ATTRS[attr1]] = math.abs(stats[ATTRS[attr1]] or 0) + value1
                end

                if ATTRS[attr2] then
                    value2 = tonumber((value2:gsub(",", "")))
                    stats[ATTRS[attr2]] = math.abs(stats[ATTRS[attr2]] or 0) + value2
                end
            else
                local _, _, value, attr = txt:find(pattern)

                if attr and ATTRS[attr] then
                    value = tonumber((value:gsub(",", "")))
                    stats = stats or {}
                    stats[ATTRS[attr]] = math.abs(stats[ATTRS[attr]] or 0) + value

                    if specID and specID > 0 and ATTRS[attr] > 4 then
                        local lc = line.leftColor

                        if lc.r > 0.99 then
                            primary_stats[specID] = ATTRS[attr] - 4
                        end
                    end
                elseif not attr and includeGemEnchant then
                    txt = txt:gsub("，%+2%% (.*)$", "")
                    txt = txt:gsub(" \124A.-\124a", "")
                    _, _, value, attr = txt:find(patternMore)

                    if attr and ATTRS[attr] then
                        value = tonumber((value:gsub(",", "")))
                        stats = stats or {}
                        local old = stats[ATTRS[attr]] or 0
                        if old > 0 then stats[ATTRS[attr]] = old + value else stats[ATTRS[attr]] = old - value end
                    end
                end
            end
        end
    end

    if stats and stats[ALL_PRIMARY_STATS] then
        for i=5,8 do stats[i] = (stats[i] or 0) + stats[ALL_PRIMARY_STATS] end
        stats[ALL_PRIMARY_STATS] = nil
    end

    if slot == nil and includeGemEnchant and stats then
        cache[link] = copy(stats, cache[link])

        if specID and primary_stats[specID] then
            for i=5, 8 do if i~=primary_stats[specID]+4 then stats[i] = nil end end
        end
    end

    return stats or 1
end
