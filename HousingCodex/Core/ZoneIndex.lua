local _, addon = ...

addon.ZONE_TO_EXPANSION = {
    ["Blackrock Depths"] = "EXPANSION_CLASSIC",
    ["Azshara"] = "EXPANSION_CLASSIC",
    ["Blasted Lands"] = "EXPANSION_CLASSIC",
    ["Burning Steppes"] = "EXPANSION_CLASSIC",
    ["Darnassus"] = "EXPANSION_CLASSIC",
    ["Deeprun Tram"] = "EXPANSION_CLASSIC",
    ["Dun Morogh"] = "EXPANSION_CLASSIC",
    ["Durotar"] = "EXPANSION_CLASSIC",
    ["Duskwood"] = "EXPANSION_CLASSIC",
    ["Dustwallow Marsh"] = "EXPANSION_CLASSIC",
    ["Eastern Plaguelands"] = "EXPANSION_CLASSIC",
    ["Elwynn Forest"] = "EXPANSION_CLASSIC",
    ["Felwood"] = "EXPANSION_CLASSIC",
    ["Hillsbrad Foothills"] = "EXPANSION_CLASSIC",
    ["Ironforge"] = "EXPANSION_CLASSIC",
    ["Light's Hope Chapel"] = "EXPANSION_CLASSIC",
    ["Loch Modan"] = "EXPANSION_CLASSIC",
    ["Mudsprocket, Dustwallow Marsh"] = "EXPANSION_CLASSIC",
    ["Mulgore"] = "EXPANSION_CLASSIC",
    ["Northern Stranglethorn"] = "EXPANSION_CLASSIC",
    ["Northshire"] = "EXPANSION_CLASSIC",
    ["Orgrimmar"] = "EXPANSION_CLASSIC",
    ["Searing Gorge"] = "EXPANSION_CLASSIC",
    ["Silverpine Forest"] = "EXPANSION_CLASSIC",
    ["Stormwind City"] = "EXPANSION_CLASSIC",
    ["Stranglethorn Vale"] = "EXPANSION_CLASSIC",
    ["Surwich, Blasted Lands"] = "EXPANSION_CLASSIC",
    ["Teldrassil"] = "EXPANSION_CLASSIC",
    ["The Cape of Stranglethorn"] = "EXPANSION_CLASSIC",
    ["The Library, Ironforge"] = "EXPANSION_CLASSIC",
    ["Thelsamar, Loch Modan"] = "EXPANSION_CLASSIC",
    ["Thunder Bluff"] = "EXPANSION_CLASSIC",
    ["Tirisfal Glades"] = "EXPANSION_CLASSIC",
    ["Trade District, Stormwind"] = "EXPANSION_CLASSIC",
    ["Undercity"] = "EXPANSION_CLASSIC",
    ["Undercity, Orgrimmar"] = "EXPANSION_CLASSIC",
    ["Westfall"] = "EXPANSION_CLASSIC",
    ["Wetlands"] = "EXPANSION_CLASSIC",
    ["Winterspring"] = "EXPANSION_CLASSIC",

    ["Azuremyst Isle"] = "EXPANSION_TBC",
    ["Exile's Reach"] = "EXPANSION_TBC",
    ["Ghostlands"] = "EXPANSION_TBC",
    ["Isle of Quel'Danas"] = "EXPANSION_TBC",
    ["Shattrath City"] = "EXPANSION_TBC",
    ["The Exodar"] = "EXPANSION_TBC",

    ["Borean Tundra"] = "EXPANSION_WRATH",
    ["Dalaran"] = "EXPANSION_WRATH",
    ["Grizzly Hills"] = "EXPANSION_WRATH",
    ["Sholazar Basin"] = "EXPANSION_WRATH",
    ["Storm Peaks"] = "EXPANSION_WRATH",

    ["Gilneas"] = "EXPANSION_CATA",
    ["Mount Hyjal"] = "EXPANSION_CATA",
    ["Ruins of Gilneas"] = "EXPANSION_CATA",
    ["Stormglen Village, Gilneas"] = "EXPANSION_CATA",
    ["The Maelstrom"] = "EXPANSION_CATA",
    ["Twilight Highlands"] = "EXPANSION_CATA",

    ["Bizmo's Brawlpub"] = "EXPANSION_MOP",
    ["Brawl'gar Arena"] = "EXPANSION_MOP",
    ["Either Shrine in Vale of Eternal Blossoms"] = "EXPANSION_MOP",
    ["Kun-Lai Summit"] = "EXPANSION_MOP",
    ["Shrine of Seven Stars"] = "EXPANSION_MOP",
    ["Shrine of Two Moons"] = "EXPANSION_MOP",
    ["Shrine of Two Moons, Vale of Eternal Blossoms"] = "EXPANSION_MOP",
    ["The Jade Forest"] = "EXPANSION_MOP",
    ["The Veiled Stair"] = "EXPANSION_MOP",
    ["Timeless Isle"] = "EXPANSION_MOP",
    ["Vale of Eternal Blossoms"] = "EXPANSION_MOP",
    ["Valley of the Four Winds"] = "EXPANSION_MOP",

    ["Ashran"] = "EXPANSION_WOD",
    ["Frostfire Ridge"] = "EXPANSION_WOD",
    ["Frostwall"] = "EXPANSION_WOD",
    ["Lunarfall"] = "EXPANSION_WOD",
    ["Nagrand"] = "EXPANSION_WOD",
    ["Shadowmoon Valley"] = "EXPANSION_WOD",
    ["Shadowmoon Valley (Draenor)"] = "EXPANSION_WOD",
    ["Spires of Arak"] = "EXPANSION_WOD",
    ["Stormshield"] = "EXPANSION_WOD",
    ["Stormshield, Ashran"] = "EXPANSION_WOD",
    ["Talador"] = "EXPANSION_WOD",
    ["Tanaan Jungle"] = "EXPANSION_WOD",
    ["Warspear"] = "EXPANSION_WOD",

    ["Acherus: The Ebon Hold"] = "EXPANSION_LEGION",
    ["Acherus: Ebon Hold"] = "EXPANSION_LEGION",
    ["Azsuna"] = "EXPANSION_LEGION",
    ["Broken Isles"] = "EXPANSION_LEGION",
    ["Broken Shore"] = "EXPANSION_LEGION",
    ["Deadwind Pass"] = "EXPANSION_LEGION",
    ["Dreadscar Rift"] = "EXPANSION_LEGION",
    ["Eredath"] = "EXPANSION_LEGION",
    ["Hall of the Guardian"] = "EXPANSION_LEGION",
    ["Highmountain"] = "EXPANSION_LEGION",
    ["Krokuun"] = "EXPANSION_LEGION",
    ["Mandori Village"] = "EXPANSION_LEGION",
    ["Mardum, the Shattered Abyss"] = "EXPANSION_LEGION",
    ["Netherlight Temple"] = "EXPANSION_LEGION",
    ["Niskara"] = "EXPANSION_LEGION",
    ["Sanctum of Light"] = "EXPANSION_LEGION",
    ["Skyhold"] = "EXPANSION_LEGION",
    ["Stormheim"] = "EXPANSION_LEGION",
    ["Suramar"] = "EXPANSION_LEGION",
    ["The Dreamgrove"] = "EXPANSION_LEGION",
    ["The Fel Hammer"] = "EXPANSION_LEGION",
    ["The Hall of Shadows"] = "EXPANSION_LEGION",
    ["The Heart of Azeroth"] = "EXPANSION_LEGION",
    ["The Vindicaar"] = "EXPANSION_LEGION",
    ["The Wandering Isle"] = "EXPANSION_LEGION",
    ["Thunder Totem, Highmountain"] = "EXPANSION_LEGION",
    ["Thunder Totem"] = "EXPANSION_LEGION",
    ["Trueshot Lodge"] = "EXPANSION_LEGION",
    ["Val'sharah"] = "EXPANSION_LEGION",

    ["Boralus"] = "EXPANSION_BFA",
    ["Boralus Harbor"] = "EXPANSION_BFA",
    ["Chamber of Heart"] = "EXPANSION_BFA",
    ["Dazar'alor"] = "EXPANSION_BFA",
    ["Drustvar"] = "EXPANSION_BFA",
    ["Mechagon"] = "EXPANSION_BFA",
    ["Mechagon Island"] = "EXPANSION_BFA",
    ["Nazmir"] = "EXPANSION_BFA",
    ["Port of Zandalar, Dazar'alor"] = "EXPANSION_BFA",
    ["Stormsong Valley"] = "EXPANSION_BFA",
    ["The Great Sea"] = "EXPANSION_BFA",
    ["Tiragarde Sound"] = "EXPANSION_BFA",
    ["Vol'dun"] = "EXPANSION_BFA",
    ["Zuldazar"] = "EXPANSION_BFA",
    ["Zuldazar, Dazar'alor"] = "EXPANSION_BFA",

    ["Ardenweald"] = "EXPANSION_SL",
    ["Bastion"] = "EXPANSION_SL",
    ["Maldraxxus"] = "EXPANSION_SL",
    ["Oribos"] = "EXPANSION_SL",
    ["Revendreth"] = "EXPANSION_SL",
    ["Sinfall"] = "EXPANSION_SL",
    ["Tazavesh"] = "EXPANSION_SL",
    ["Tazavesh, the Veiled Market"] = "EXPANSION_SL",
    ["The Maw"] = "EXPANSION_SL",
    ["Zereth Mortis"] = "EXPANSION_SL",

    ["All Dragonflight Zones, moves with the Dreamsurge Event"] = "EXPANSION_DF",
    ["Amirdrassil"] = "EXPANSION_DF",
    ["Dragonscale Basecamp"] = "EXPANSION_DF",
    ["Emerald Dream"] = "EXPANSION_DF",
    ["Eon's Fringe, Thaldraszus"] = "EXPANSION_DF",
    ["Iskaara"] = "EXPANSION_DF",
    ["Ohn'ahran Plains"] = "EXPANSION_DF",
    ["Thaldraszus"] = "EXPANSION_DF",
    ["The Azure Span"] = "EXPANSION_DF",
    ["The Forbidden Reach"] = "EXPANSION_DF",
    ["The Waking Shores"] = "EXPANSION_DF",
    ["Valdrakken"] = "EXPANSION_DF",
    ["Zaralek Cavern"] = "EXPANSION_DF",

    ["Azj-Kahet"] = "EXPANSION_TWW",
    ["City of Threads"] = "EXPANSION_TWW",
    ["Dornogal"] = "EXPANSION_TWW",
    ["Freywold Village, Isle of Dorn"] = "EXPANSION_TWW",
    ["Gundargaz, Ringing Deeps"] = "EXPANSION_TWW",
    ["Hallowfall"] = "EXPANSION_TWW",
    ["Isle of Dorn"] = "EXPANSION_TWW",
    ["K'aresh"] = "EXPANSION_TWW",
    ["Liberation of Undermine"] = "EXPANSION_TWW",
    ["Manaforge Omega"] = "EXPANSION_TWW",
    ["Tazavesh, the Veiled Market, K'aresh"] = "EXPANSION_TWW",
    ["The Ringing Deeps"] = "EXPANSION_TWW",
    ["Undermine"] = "EXPANSION_TWW",

    ["Arcantina"] = "EXPANSION_MIDNIGHT",
    ["Atal'Aman"] = "EXPANSION_MIDNIGHT",
    ["Eversong Woods"] = "EXPANSION_MIDNIGHT",
    ["Founder's Point"] = "EXPANSION_MIDNIGHT",
    ["Harandar"] = "EXPANSION_MIDNIGHT",
    ["Masters' Perch"] = "EXPANSION_MIDNIGHT",
    ["Naigtal"] = "EXPANSION_MIDNIGHT",
    ["Razorwind Shores"] = "EXPANSION_MIDNIGHT",
    ["Satheril's Haven, Eversong Woods"] = "EXPANSION_MIDNIGHT",
    ["Silvermoon City"] = "EXPANSION_MIDNIGHT",
    ["The Bazaar, Silvermoon City"] = "EXPANSION_MIDNIGHT",
    ["The Coiled Isle"] = "EXPANSION_MIDNIGHT",
    ["The Den"] = "EXPANSION_MIDNIGHT",
    ["Uldaman"] = "EXPANSION_MIDNIGHT",
    ["Val"] = "EXPANSION_MIDNIGHT",
    ["Vault of Memory"] = "EXPANSION_MIDNIGHT",
    ["Vaults of Atal'Utek"] = "EXPANSION_MIDNIGHT",
    ["Voidstorm"] = "EXPANSION_MIDNIGHT",
    ["Zul'Aman"] = "EXPANSION_MIDNIGHT",
}

local ZONE_NAME_ALIASES = {
    ["Boralus"] = "Boralus Harbor",
    ["Mechagon Island"] = "Mechagon",
    ["Gilneas City"] = "Gilneas",
}

local OUTLAND_NAMESAKE_MAPS = {
    [104] = true,
    [107] = true,
}

local questsByZoneName = {}
local questsByMapID = {}
local localizedQuestZoneNames = {}
local treasureHuntQuestSet = {}
local zoneDecorCache = {}
local zoneProgressCache = {}
local zoneDecorCacheRecency = {}
local zoneDecorCacheSize = 0
local zoneDecorCacheClock = 0
local MAX_ZONE_DECOR_CACHE_ENTRIES = 8
local ZONE_RESULT_SOURCE_KEYS = { "vendors", "quests", "treasures" }
local indexBuilt = false

local function TouchZoneDecorCache(mapID)
    zoneDecorCacheClock = zoneDecorCacheClock + 1
    zoneDecorCacheRecency[mapID] = zoneDecorCacheClock
end

local function RemoveZoneDecorCacheEntry(mapID)
    zoneDecorCache[mapID] = nil
    zoneProgressCache[mapID] = nil
    zoneDecorCacheRecency[mapID] = nil
    zoneDecorCacheSize = zoneDecorCacheSize - 1
end

local function EvictOldestZoneDecorCacheEntry()
    local oldestMapID, oldestAccess
    for cachedMapID, access in pairs(zoneDecorCacheRecency) do
        if not oldestAccess or access < oldestAccess then
            oldestMapID = cachedMapID
            oldestAccess = access
        end
    end
    if not oldestMapID then return end

    RemoveZoneDecorCacheEntry(oldestMapID)
end

local function CacheZoneDecorResult(mapID, result)
    if not zoneDecorCache[mapID] then
        zoneDecorCacheSize = zoneDecorCacheSize + 1
    end
    zoneDecorCache[mapID] = result
    TouchZoneDecorCache(mapID)
    while zoneDecorCacheSize > MAX_ZONE_DECOR_CACHE_ENTRIES do
        EvictOldestZoneDecorCacheEntry()
    end
end

local function SortByName(items)
    addon:SortByName(items,
        function(item) return item.decorName end,
        function(item) return item.recordID end)
end

local mapNameCache = {}

local function GetScraperZoneName(mapID)
    if not mapID then return nil end

    local cached = mapNameCache[mapID]
    if cached ~= nil then
        return cached or nil
    end

    local mapInfo = C_Map.GetMapInfo(mapID)
    if not mapInfo or not mapInfo.name then
        mapNameCache[mapID] = false
        return nil
    end

    local mapName = mapInfo.name

    if questsByZoneName[mapName] then
        mapNameCache[mapID] = mapName
        return mapName
    end

    local aliased = ZONE_NAME_ALIASES[mapName]
    if aliased and questsByZoneName[aliased] then
        mapNameCache[mapID] = aliased
        return aliased
    end

    local localized = localizedQuestZoneNames[mapName]
    if localized and questsByZoneName[localized] then
        mapNameCache[mapID] = localized
        return localized
    end

    mapNameCache[mapID] = false
    return nil
end

local function BuildIndex()
    if indexBuilt then return end

    if not addon.questIndexBuilt and addon.BuildQuestIndex then
        addon:BuildQuestIndex()
        addon:BuildQuestHierarchy()
    end
    if not addon.vendorIndexBuilt and addon.BuildVendorIndex then
        addon:BuildVendorIndex()
    end

    local startTime = debugprofilestop()

    wipe(treasureHuntQuestSet)
    if addon.TreasureHuntLocations then
        for questID in pairs(addon.TreasureHuntLocations) do
            treasureHuntQuestSet[questID] = true
        end
    end

    wipe(questsByZoneName)
    wipe(questsByMapID)
    wipe(localizedQuestZoneNames)
    if addon.questAllZones then
        for questKey, zones in pairs(addon.questAllZones) do
            for _, zoneEntry in ipairs(zones) do
                local zoneName = zoneEntry.zoneName
                if zoneName then
                    if not questsByZoneName[zoneName] then
                        questsByZoneName[zoneName] = {}
                    end
                    table.insert(questsByZoneName[zoneName], questKey)
                end
            end
        end
    end

    for zoneName, questKeys in pairs(questsByZoneName) do
        local mapID = addon:GetMapIdForZone(zoneName)
        if mapID then
            questsByMapID[mapID] = questsByMapID[mapID] or {}
            for _, questKey in ipairs(questKeys) do
                table.insert(questsByMapID[mapID], questKey)
            end
        end

        local localizedName = addon:GetLocalizedZoneName(zoneName)
        if localizedName then
            local existing = localizedQuestZoneNames[localizedName]
            localizedQuestZoneNames[localizedName] = existing and existing ~= zoneName and false or zoneName
        end
    end

    indexBuilt = true

    addon:Debug(string.format("Built zone decor index in %d ms", math.floor(debugprofilestop() - startTime)))
end

function addon:GetZoneDecorItems(mapID)
    if not mapID or not self.dataLoaded then return nil end

    local zoneMapID = self:GetZoneRootMapID(mapID)
    if not zoneMapID then return nil end

    local mapInfo = C_Map.GetMapInfo(zoneMapID)
    if not mapInfo then return nil end
    local mt = mapInfo.mapType
    if not mt or mt == Enum.UIMapType.Cosmic or mt == Enum.UIMapType.World or mt == Enum.UIMapType.Continent then
        return nil
    end

    local cached = zoneDecorCache[zoneMapID]
    if cached then
        TouchZoneDecorCache(zoneMapID)
        return cached
    end

    BuildIndex()

    local result = { vendors = {}, quests = {}, treasures = {} }
    local seenRecords = {}

    local function AddItem(targetList, recordID, sourceName, sourceId, cityName)
        if seenRecords[recordID] then return end
        seenRecords[recordID] = true
        local record = self:ResolveRecord(recordID)
        if not self:ShouldDisplayDecor(recordID, record) then return end
        table.insert(targetList, {
            recordID = recordID,
            decorName = self:ResolveDecorName(recordID, record),
            sourceName = sourceName,
            sourceId = sourceId,
            isCollected = record and record.isCollected or false,
            cityName = cityName,
        })
    end

    local vendorsByMapID = self:GetAllVendorMapVendors()

    local function CollectVendors(targetMapID, cityName)
        local mapVendors = vendorsByMapID and vendorsByMapID[targetMapID]
        if not mapVendors then return end
        for _, vendorPin in ipairs(mapVendors) do
            local vendor = self.vendorIndex and self.vendorIndex[vendorPin.npcId]
            if vendor and vendor.decorIds and not self:IsOtherFactionVendor(vendorPin.faction) then
                local mainNpcId = self:GetMainVendorNPCID(vendorPin.npcId)
                for _, decorId in ipairs(vendor.decorIds) do
                    AddItem(result.vendors, decorId, vendorPin.npcName, mainNpcId, cityName)
                end
            end
        end
    end

    local function CollectQuestsAndTreasures(targetMapID)
        local zoneQuests = questsByMapID[targetMapID]
        if not zoneQuests and not OUTLAND_NAMESAKE_MAPS[targetMapID] then
            local zoneName = GetScraperZoneName(targetMapID)
            if zoneName and zoneName ~= "Uldaman" then
                zoneQuests = questsByZoneName[zoneName]
            end
        end
        if zoneQuests then
            for _, questKey in ipairs(zoneQuests) do
                local questRecords = self.questIndex and self.questIndex[questKey]
                if questRecords then
                    local isTreasureHunt = type(questKey) == "number" and treasureHuntQuestSet[questKey]
                    local targetList = isTreasureHunt and result.treasures or result.quests
                    local questTitle = self:GetQuestTitle(questKey)

                    for recordID in pairs(questRecords) do
                        local questData = self.DecorToQuestLookup and self.DecorToQuestLookup[recordID]
                        if not self:IsOtherFactionVendor(questData and questData.faction) then
                            AddItem(targetList, recordID, questTitle, questKey)
                        end
                    end
                end
            end
        end

        if addon.TreasureHuntLocations then
            for questID, locData in pairs(addon.TreasureHuntLocations) do
                if locData.mapID == targetMapID then
                    local questRecords = self.questIndex and self.questIndex[questID]
                    if questRecords then
                        local questTitle = self:GetQuestTitle(questID)
                        for recordID in pairs(questRecords) do
                            AddItem(result.treasures, recordID, questTitle, questID)
                        end
                    end
                end
            end
        end
    end

    local cityChildren = addon:GetCityChildMapIDs(zoneMapID)
    if cityChildren then
        for _, cityMapID in ipairs(cityChildren) do
            local cityInfo = C_Map.GetMapInfo(cityMapID)
            local cityName = cityInfo and cityInfo.name
            CollectVendors(cityMapID, cityName)
            CollectQuestsAndTreasures(cityMapID)
        end
    end

    CollectVendors(zoneMapID)
    CollectQuestsAndTreasures(zoneMapID)

    SortByName(result.vendors)
    SortByName(result.quests)
    SortByName(result.treasures)

    CacheZoneDecorResult(zoneMapID, result)
    return result
end

function addon:GetZoneDecorProgress(mapID)
    if not mapID then return 0, 0 end

    local zoneMapID = self:GetZoneRootMapID(mapID)
    if not zoneMapID then return 0, 0 end

    local cached = zoneProgressCache[zoneMapID]
    if cached then return cached.uncollected, cached.total end

    local items = self:GetZoneDecorItems(zoneMapID)
    if not items then return 0, 0 end

    local total = #items.vendors + #items.quests + #items.treasures
    local uncollected = 0
    for _, item in ipairs(items.vendors) do
        if not item.isCollected then uncollected = uncollected + 1 end
    end
    for _, item in ipairs(items.quests) do
        if not item.isCollected then uncollected = uncollected + 1 end
    end
    for _, item in ipairs(items.treasures) do
        if not item.isCollected then uncollected = uncollected + 1 end
    end

    zoneProgressCache[zoneMapID] = { uncollected = uncollected, total = total }
    return uncollected, total
end

function addon:InvalidateZoneDecorCache(recordID)
    if recordID then
        for mapID, result in pairs(zoneDecorCache) do
            local found = false
            for _, sourceKey in ipairs(ZONE_RESULT_SOURCE_KEYS) do
                for _, item in ipairs(result[sourceKey] or {}) do
                    if item.recordID == recordID then
                        found = true
                        break
                    end
                end
                if found then break end
            end
            if found then
                RemoveZoneDecorCacheEntry(mapID)
            end
        end
        return
    end

    wipe(zoneDecorCache)
    wipe(zoneProgressCache)
    wipe(zoneDecorCacheRecency)
    zoneDecorCacheSize = 0
    zoneDecorCacheClock = 0
end

function addon:ResetZoneIndex()
    wipe(questsByZoneName)
    wipe(questsByMapID)
    wipe(localizedQuestZoneNames)
    wipe(mapNameCache)
    indexBuilt = false
    self:InvalidateZoneDecorCache()
    self:FireEvent("ZONE_DECOR_CACHE_INVALIDATED")
end

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged)
    if not collectionStateChanged then return end
    addon:InvalidateZoneDecorCache(recordID)
    addon:FireEvent("ZONE_DECOR_CACHE_INVALIDATED")
end)

addon:RegisterWoWEvent("NEUTRAL_FACTION_SELECT_RESULT", function(success)
    if success == false then return end
    addon:InvalidateZoneDecorCache()
    addon:FireEvent("ZONE_DECOR_CACHE_INVALIDATED")
end)

addon:RegisterInternalEvent("QUEST_ALL_TITLES_LOADED", function()
    addon:InvalidateZoneDecorCache()
    addon:FireEvent("ZONE_DECOR_CACHE_INVALIDATED")
end)
