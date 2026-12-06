local AddonName, KeystoneLoot = ...;


KeystoneLoot.API              = {};
KeystoneLoot.APIInternal      = {};

local API                     = KeystoneLoot.API;
local Internal                = KeystoneLoot.APIInternal;

local Character               = KeystoneLoot.Character;
local DB                      = KeystoneLoot.DB;
local Favorites               = KeystoneLoot.Favorites;
local Query                   = KeystoneLoot.Query;

local API_VERSION             = 2;

local isReady                 = false;
local isRefreshPending        = false;
local callbacks               = {};

API.Tier                      = {
    NICE     = Favorites.TIER_NICE,
    MUST     = Favorites.TIER_MUST,
    BIS      = Favorites.TIER_BIS,
    TRANSMOG = Favorites.TIER_TRANSMOG,
    CATALYST = Favorites.TIER_CATALYST,
};

API.Event                     = {
    READY                 = "READY",
    FAVORITE_ADDED        = "FAVORITE_ADDED",
    FAVORITE_REMOVED      = "FAVORITE_REMOVED",
    FAVORITE_TIER_CHANGED = "FAVORITE_TIER_CHANGED",
    FAVORITES_IMPORTED    = "FAVORITES_IMPORTED",
    FAVORITES_CHANGED     = "FAVORITES_CHANGED",
};

local MUTATION_EVENTS         = {
    [API.Event.FAVORITE_ADDED]        = true,
    [API.Event.FAVORITE_REMOVED]      = true,
    [API.Event.FAVORITE_TIER_CHANGED] = true,
    [API.Event.FAVORITES_IMPORTED]    = true,
};

local function Dispatch(event, ...)
    local handlers = callbacks[event];
    if (not handlers) then
        return;
    end

    local snapshot = {};
    for _, callback in pairs(handlers) do
        table.insert(snapshot, callback);
    end

    for _, callback in ipairs(snapshot) do
        securecallfunction(callback, event, ...);
    end
end

local function RefreshUI()
    if (isRefreshPending or not isReady) then
        return;
    end

    isRefreshPending = true;

    C_Timer.After(0, function()
        isRefreshPending = false;

        local Frame = KeystoneLootFrame;
        if (not Frame) then
            return;
        end

        if (Frame.DungeonsFrame and Frame.DungeonsFrame:IsShown()) then
            Frame.DungeonsFrame:Refresh();
        end

        if (Frame.RaidsFrame and Frame.RaidsFrame:IsShown()) then
            Frame.RaidsFrame:Refresh();
        end

        if (Frame.CatalystFrame) then
            Frame.CatalystFrame:Refresh();
        end

        if (Frame.CustomItemFrame) then
            Frame.CustomItemFrame:Refresh();
        end
    end);
end

local function ToItemId(itemId)
    itemId = tonumber(itemId);

    if (not itemId or itemId <= 0) then
        return nil;
    end

    return itemId;
end

local function ToSpecId(specId, allowAll)
    specId = tonumber(specId);

    if (not specId or specId < 0) then
        return nil;
    end

    if (specId == 0 and not allowAll) then
        return nil;
    end

    return specId;
end

local function ToTier(tier)
    tier = tonumber(tier);

    if (not tier or not Favorites:GetTierName(tier)) then
        return nil;
    end

    return tier;
end

local function ToCharacterKey(characterKey)
    if (characterKey == nil) then
        return Character:GetSelectedKey();
    end

    if (type(characterKey) ~= "string" or not Character:ParseKey(characterKey)) then
        return nil;
    end

    return characterKey;
end

local function GetCharacterFavorites(characterKey)
    local favorites = DB:Get("favorites");

    if (type(favorites) ~= "table") then
        return nil;
    end

    return favorites[characterKey];
end

local function BuildEntry(sourceId, specId, itemId, itemInfo)
    local tier = itemInfo.tier or Favorites.TIER_MUST;

    return {
        itemId   = itemId,
        specId   = specId,
        sourceId = sourceId,
        tier     = tier,
        tierName = Favorites:GetTierName(tier),
        bonusIds = CopyTableSafe(itemInfo.bonusIds, true),
        gems     = CopyTableSafe(itemInfo.gems, true),
        enchant  = itemInfo.enchant,
    };
end

local function SortEntries(a, b)
    if (a.specId ~= b.specId) then
        return a.specId < b.specId;
    end

    return a.itemId < b.itemId;
end

function Internal.SetReady()
    if (isReady) then
        return;
    end

    isReady = true;
    Dispatch(API.Event.READY);
end

function Internal.RefreshUI()
    RefreshUI();
end

function Internal.Fire(event, ...)
    Dispatch(event, ...);

    if (MUTATION_EVENTS[event]) then
        local characterKey = ...;
        Dispatch(API.Event.FAVORITES_CHANGED, characterKey);
    end
end


function API:GetVersion()
    return API_VERSION, C_AddOns.GetAddOnMetadata(AddonName, "Version");
end


function API:IsReady()
    return isReady;
end


function API:GetTierName(tier)
    tier = ToTier(tier);

    if (not tier) then
        return nil;
    end

    return Favorites:GetTierName(tier);
end


function API:GetTierTexture(tier)
    tier = ToTier(tier);

    if (not tier) then
        return nil;
    end

    return Favorites:GetTierIcon(tier);
end


function API:IsTierValidForItem(tier, itemId)
    tier = ToTier(tier);
    itemId = ToItemId(itemId);

    if (not tier or not itemId) then
        return false;
    end

    return Favorites:IsTierAllowedForItem(tier, itemId);
end



function API:GetTiers(itemId)
    if (itemId ~= nil) then
        itemId = ToItemId(itemId);

        if (not itemId) then
            return {};
        end
    end

    local tiers = {};

    for _, tier in ipairs(Favorites:GetTiers(itemId)) do
        table.insert(tiers, {
            tier    = tier,
            name    = Favorites:GetTierName(tier),
            texture = Favorites:GetTierIcon(tier),
        });
    end

    return tiers;
end


function API:GetCurrentCharacterKey()
    return Character:GetKey();
end


function API:GetSelectedCharacterKey()
    if (not isReady) then
        return nil;
    end

    return Character:GetSelectedKey();
end


function API:GetCharacters(includeHidden)
    if (not isReady) then
        return {};
    end

    return Character:GetAllCharacters(includeHidden);
end


function API:ParseCharacterKey(characterKey)
    if (type(characterKey) ~= "string") then
        return nil;
    end

    return Character:ParseKey(characterKey);
end


function API:GetFavorites(characterKey)
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not characterKey) then
        return {};
    end

    local characterFavorites = GetCharacterFavorites(characterKey);
    if (not characterFavorites) then
        return {};
    end

    local entries = {};

    for sourceId, sourceData in pairs(characterFavorites) do
        for specId, specData in pairs(sourceData) do
            for itemId, itemInfo in pairs(specData) do
                table.insert(entries, BuildEntry(sourceId, specId, itemId, itemInfo));
            end
        end
    end

    table.sort(entries, SortEntries);

    return entries;
end


function API:GetFavoritesBySpec(specId, characterKey)
    specId = ToSpecId(specId);
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not specId or not characterKey) then
        return {};
    end

    local characterFavorites = GetCharacterFavorites(characterKey);
    if (not characterFavorites) then
        return {};
    end

    local entries = {};

    for sourceId, sourceData in pairs(characterFavorites) do
        if (sourceData[specId]) then
            for itemId, itemInfo in pairs(sourceData[specId]) do
                table.insert(entries, BuildEntry(sourceId, specId, itemId, itemInfo));
            end
        end
    end

    table.sort(entries, SortEntries);

    return entries;
end


function API:GetFavorite(itemId, specId, characterKey)
    itemId = ToItemId(itemId);
    specId = ToSpecId(specId or 0, true);
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not itemId or not specId or not characterKey) then
        return nil;
    end

    local characterFavorites = GetCharacterFavorites(characterKey);
    if (not characterFavorites) then
        return nil;
    end

    local bestEntry = nil;

    for sourceId, sourceData in pairs(characterFavorites) do
        for currentSpecId, specData in pairs(sourceData) do
            if ((specId == 0 or currentSpecId == specId) and specData[itemId]) then
                local entry = BuildEntry(sourceId, currentSpecId, itemId, specData[itemId]);

                if (specId ~= 0) then
                    return entry;
                end

                if (not bestEntry or entry.tier > bestEntry.tier) then
                    bestEntry = entry;
                end
            end
        end
    end

    return bestEntry;
end


function API:IsFavorite(itemId, specId, characterKey)
    return self:GetFavorite(itemId, specId, characterKey) ~= nil;
end


function API:GetTier(itemId, specId, characterKey)
    local entry = self:GetFavorite(itemId, specId, characterKey);

    return entry and entry.tier or 0;
end


function API:GetItemSpecs(itemId, characterKey)
    itemId = ToItemId(itemId);
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not itemId or not characterKey) then
        return {};
    end

    local characterFavorites = GetCharacterFavorites(characterKey);
    if (not characterFavorites) then
        return {};
    end

    local seen = {};
    local specs = {};

    for _, sourceData in pairs(characterFavorites) do
        for specId, specData in pairs(sourceData) do
            if (specData[itemId] and not seen[specId]) then
                seen[specId] = true;
                table.insert(specs, specId);
            end
        end
    end

    table.sort(specs);

    return specs;
end


function API:GetItemSource(itemId)
    itemId = ToItemId(itemId);

    if (not itemId) then
        return nil;
    end

    return Query:GetItemSource(itemId);
end


function API:GetSourceInfo(sourceId)
    if (sourceId == "catalyst" or sourceId == "custom") then
        return { type = sourceId };
    end

    sourceId = tonumber(sourceId);
    if (not sourceId) then
        return nil;
    end

    for _, dungeon in ipairs(Query:GetDungeons()) do
        if (dungeon.challengeModeId == sourceId) then
            return {
                type            = "dungeon",
                name            = C_ChallengeMode.GetMapUIInfo(dungeon.challengeModeId),
                challengeModeId = dungeon.challengeModeId,
                instanceId      = dungeon.instanceId,
            };
        end
    end

    for _, raid in ipairs(Query:GetRaids()) do
        for _, boss in ipairs(raid.bossList) do
            if (boss.bossId == sourceId) then
                return {
                    type              = "raid",
                    name              = EJ_GetEncounterInfo(boss.bossId),
                    bossId            = boss.bossId,
                    raidName          = EJ_GetInstanceInfo(raid.journalInstanceId),
                    journalInstanceId = raid.journalInstanceId,
                    instanceId        = raid.instanceId,
                };
            end
        end
    end

    return nil;
end



function API:GetItemInfo(itemId)
    itemId = ToItemId(itemId);

    if (not itemId) then
        return nil;
    end

    local catalystItem = KeystoneLoot.CatalystDatabase[itemId];
    if (catalystItem) then
        local specIds = {};
        for _, spec in ipairs(Character:GetAllSpecs(catalystItem.classId)) do
            table.insert(specIds, spec.specId);
        end

        return {
            itemId     = itemId,
            slotId     = catalystItem.slotId,
            icon       = Query:GetItemIcon(itemId),
            isCatalyst = true,
            isCustom   = false,
            classes    = { [catalystItem.classId] = specIds },
        };
    end

    local icon = Query:GetItemIcon(itemId);
    local item = Query:GetItemInfo(itemId);

    if (not item) then
        if (not icon) then
            return nil;
        end

        return {
            itemId     = itemId,
            icon       = icon,
            isCatalyst = false,
            isCustom   = true,
        };
    end

    return {
        itemId     = itemId,
        slotId     = item.slotId,
        icon       = icon,
        isCatalyst = false,
        isCustom   = false,
        classes    = CopyTable(item.classes),
    };
end



function API:AddFavorite(itemId, specId, tier, options)
    itemId = ToItemId(itemId);
    specId = ToSpecId(specId, true);
    tier = ToTier(tier or Favorites.TIER_MUST);

    if (options ~= nil and type(options) ~= "table") then
        return false;
    end

    options = options or {};

    if ((options.bonusIds ~= nil and type(options.bonusIds) ~= "table")
            or (options.gems ~= nil and type(options.gems) ~= "table")) then
        return false;
    end

    local characterKey = ToCharacterKey(options.characterKey);

    if (not isReady or not itemId or not specId or not tier or not characterKey) then
        return false;
    end

    local info = Character:ParseKey(characterKey);
    if (not info) then
        return false;
    end

    local isValid, sourceId = Favorites:IsValidForSpec(itemId, specId, info.classId);
    if (not sourceId) then
        return false;
    end

    
    if (specId ~= 0 and not isValid) then
        return false;
    end

    local success = Favorites:Add(sourceId, specId, itemId, tier, CopyTableSafe(options.bonusIds, true),
        CopyTableSafe(options.gems, true), tonumber(options.enchant), characterKey);

    if (success) then
        RefreshUI();
    end

    return success;
end


function API:RemoveFavorite(itemId, specId, characterKey)
    itemId = ToItemId(itemId);
    specId = ToSpecId(specId or 0, true);
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not itemId or not specId or not characterKey) then
        return false;
    end

    local success = Favorites:Remove(itemId, specId, characterKey);

    if (success) then
        RefreshUI();
    end

    return success;
end


function API:SetTier(itemId, specId, tier, characterKey)
    itemId = ToItemId(itemId);
    specId = ToSpecId(specId or 0, true);
    tier = ToTier(tier);
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not itemId or not specId or not tier or not characterKey) then
        return false;
    end

    local success = Favorites:SetTier(itemId, specId, tier, characterKey);

    if (success) then
        RefreshUI();
    end

    return success;
end


function API:Export(characterKey)
    characterKey = ToCharacterKey(characterKey);

    if (not isReady or not characterKey) then
        return nil;
    end

    local exportString = Favorites:Export(characterKey);

    
    if (type(exportString) ~= "string" or not string.match(exportString, "^KeystoneLoot:v%d+,")) then
        return nil;
    end

    return exportString;
end


function API:Import(importString, overwrite, characterKey)
    characterKey = ToCharacterKey(characterKey);

    if (type(importString) ~= "string") then
        return false, "Invalid import string.", false;
    end

    if (not isReady or not characterKey) then
        return false, "KeystoneLoot is not ready yet.", false;
    end

    local success, result, skippedSpecs, importedSpecId = Favorites:Import(importString, overwrite and true or false, characterKey);

    if (success) then
        RefreshUI();
    end

    return success, result, skippedSpecs, importedSpecId;
end


function API:RegisterCallback(event, callback, owner)
    if (type(event) ~= "string" or not API.Event[event]) then
        return false;
    end

    if (type(callback) ~= "function") then
        return false;
    end

    owner = owner or callback;

    if (not callbacks[event]) then
        callbacks[event] = {};
    end

    callbacks[event][owner] = callback;

    if (event == API.Event.READY and isReady) then
        securecallfunction(callback, API.Event.READY);
    end

    return true;
end

function API:UnregisterCallback(event, owner)
    if (type(event) ~= "string" or owner == nil or not callbacks[event]) then
        return false;
    end

    if (callbacks[event][owner] == nil) then
        return false;
    end

    callbacks[event][owner] = nil;

    return true;
end

_G.KeystoneLootAPI = API;
