local _, addon = ...

local EXPANSION_ORDER = addon.CONSTANTS.EXPANSION_ORDER

addon.progressCache = {}

function addon:InvalidateProgressCache()
    wipe(self.progressCache)
end

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function()
    wipe(addon.progressCache)
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function()
    wipe(addon.progressCache)
end)

addon:RegisterInternalEvent("DATA_LOADED", function()
    wipe(addon.progressCache)
end)

function addon:GetProgressOverview()
    if self.progressCache.overview then
        return self.progressCache.overview
    end

    local collected = self:GetVisibleDecorCollectedCount()
    local total = self:GetVisibleDecorRecordCount()
    local percent = total > 0 and (collected / total * 100) or 0
    local remaining = total - collected

    local result = {
        collected = collected,
        total = total,
        percent = percent,
        remaining = remaining,
    }
    self.progressCache.overview = result
    return result
end

local function AddSourceRow(result, key, owned, total, targetTabKey)
    result[#result + 1] = {
        key = key,
        labelKey = addon.CONSTANTS.SOURCE_LABEL_KEYS[key],
        owned = owned,
        total = total,
        percent = total > 0 and (owned / total * 100) or 0,
        targetTabKey = targetTabKey or key,
    }
end

function addon:GetProgressBySourceType()
    if self.progressCache.bySource then
        return self.progressCache.bySource
    end

    local result = {}

    local overview = self:GetProgressOverview()
    AddSourceRow(result, "ALL_DECOR", overview.collected, overview.total, "DECOR")

    local vOwned, vTotal = self:GetVendorUniqueCollectionProgress()
    AddSourceRow(result, "VENDORS", vOwned, vTotal)

    if self.PromotionalDecorIds and next(self.PromotionalDecorIds) then
        local pOwned, pTotal = 0, 0
        for recordID in pairs(self.PromotionalDecorIds) do
            local record = self:GetRecord(recordID)
            if record and self:ShouldDisplayDecor(recordID, record) then
                pTotal = pTotal + 1
                if record.isCollected then pOwned = pOwned + 1 end
            end
        end
        if pTotal > 0 then
            AddSourceRow(result, "PROMOTIONAL", pOwned, pTotal, "DECOR_PROMO")
        end
    end

    local qOwned, qTotal = self:GetQuestUniqueCollectionProgress()
    AddSourceRow(result, "QUESTS", qOwned, qTotal)

    local rOwned, rTotal = 0, 0
    for _, expKey in ipairs(self:GetSortedRenownExpansions()) do
        local eOwned, eTotal = self:GetRenownExpansionProgress(expKey)
        rOwned = rOwned + eOwned
        rTotal = rTotal + eTotal
    end
    if rTotal > 0 then
        AddSourceRow(result, "RENOWN", rOwned, rTotal)
    end

    local aOwned, aTotal = self:GetAchievementUniqueCollectionProgress()
    AddSourceRow(result, "ACHIEVEMENTS", aOwned, aTotal)

    local dOwned, dTotal = self:GetDropUniqueCollectionProgress()
    if dTotal > 0 then
        AddSourceRow(result, "DROPS", dOwned, dTotal)
    end

    local pOwned, pTotal = 0, 0
    for _, row in ipairs(self:GetProgressByProfession()) do
        pOwned = pOwned + row.owned
        pTotal = pTotal + row.total
    end
    AddSourceRow(result, "PROFESSIONS", pOwned, pTotal)

    local pvpOwned, pvpTotal = self:GetPvPUniqueCollectionProgress()
    if pvpTotal > 0 then
        AddSourceRow(result, "PVP", pvpOwned, pvpTotal)
    end

    self.progressCache.bySource = result
    return result
end

function addon:GetProgressByExpansion(sourceKind)
    local cacheKey = "byExpansion_" .. (sourceKind or "")
    if self.progressCache[cacheKey] then
        return self.progressCache[cacheKey]
    end

    local hierarchy, progressFn
    if sourceKind == "QUESTS" then
        hierarchy = self.questHierarchy
        progressFn = self.GetExpansionCollectionProgress
    elseif sourceKind == "VENDORS" then
        hierarchy = self.vendorHierarchy
        progressFn = self.GetVendorExpansionCollectionProgress
    elseif sourceKind == "RENOWN" then
        hierarchy = self.renownHierarchy
        progressFn = self.GetRenownExpansionProgress
    else
        return {}
    end

    if not hierarchy then return {} end

    local result = {}
    for expansionKey in pairs(hierarchy) do
        local owned, total = progressFn(self, expansionKey)
        table.insert(result, {
            expansionKey = expansionKey,
            labelKey     = expansionKey,
            owned        = owned,
            total        = total,
            percent      = total > 0 and (owned / total * 100) or 0,
            sourceKind   = sourceKind,
        })
    end

    table.sort(result, function(a, b)
        local orderA = EXPANSION_ORDER[a.expansionKey] or 0
        local orderB = EXPANSION_ORDER[b.expansionKey] or 0
        return orderA > orderB
    end)

    self.progressCache[cacheKey] = result
    return result
end

function addon:GetProgressByPvPCategory()
    if self.progressCache.byPvPCategory then
        return self.progressCache.byPvPCategory
    end

    local result = {}
    for _, category in ipairs(self:GetSortedPvPCategories()) do
        local owned, total = self:GetPvPCategoryCollectionProgress(category)
        if total > 0 then
            local info = self:GetPvPSourceCategoryInfo(category)
            table.insert(result, {
                pvpCategory = category,
                labelKey    = info and info.labelKey or category,
                owned       = owned,
                total       = total,
                percent     = owned / total * 100,
                sourceKind  = "PVP",
            })
        end
    end

    self.progressCache.byPvPCategory = result
    return result
end

function addon:GetProgressByAchievementCategory()
    if self.progressCache.byAchievementCategory then
        return self.progressCache.byAchievementCategory
    end

    local result = {}
    for _, categoryId in ipairs(self:GetSortedAchievementCategories()) do
        local owned, total = self:GetCategoryCollectionProgress(categoryId)
        if total > 0 then
            table.insert(result, {
                categoryId = categoryId,
                owned      = owned,
                total      = total,
                percent    = owned / total * 100,
                sourceKind = "ACHIEVEMENTS",
            })
        end
    end

    self.progressCache.byAchievementCategory = result
    return result
end

function addon:GetProgressByDropCategory()
    if self.progressCache.byDropCategory then
        return self.progressCache.byDropCategory
    end

    local result = {}
    for _, category in ipairs(self:GetSortedDropCategories()) do
        local owned, total = self:GetDropCategoryCollectionProgress(category)
        if total > 0 then
            local categoryInfo = self:GetSourceCategoryInfo(category)
            table.insert(result, {
                category   = category,
                labelKey   = categoryInfo and categoryInfo.labelKey or category,
                owned      = owned,
                total      = total,
                percent    = owned / total * 100,
                sourceKind = "DROPS",
            })
        end
    end

    self.progressCache.byDropCategory = result
    return result
end

function addon:GetProgressByProfession()
    if self.progressCache.byProfession then
        return self.progressCache.byProfession
    end

    local result = {}
    for _, professionName in ipairs(self.craftingHierarchy) do
        local owned, total = self:GetCraftingProgress(professionName)
        if total > 0 then
            table.insert(result, {
                professionName = professionName,
                labelKey       = professionName,
                owned          = owned,
                total          = total,
                percent        = owned / total * 100,
            })
        end
    end

    self.progressCache.byProfession = result
    return result
end

function addon:GetAlmostThereRows(limit)
    limit = limit or 5

    local cacheKey = "almostThere_" .. limit
    if self.progressCache[cacheKey] then
        return self.progressCache[cacheKey]
    end

    local candidates = {}

    local function addIncomplete(sourceRows, sourceKind)
        for _, row in ipairs(sourceRows) do
            if row.total > 0 and row.owned > 0 and row.owned < row.total then
                local entry = {}
                for k, v in pairs(row) do entry[k] = v end
                entry.remaining = row.total - row.owned
                entry.sourceKind = sourceKind
                table.insert(candidates, entry)
            end
        end
    end

    addIncomplete(self:GetProgressByExpansion("QUESTS"), "QUESTS")
    addIncomplete(self:GetProgressByExpansion("VENDORS"), "VENDORS")
    addIncomplete(self:GetProgressByExpansion("RENOWN"), "RENOWN")

    addIncomplete(self:GetProgressByAchievementCategory(), "ACHIEVEMENTS")
    addIncomplete(self:GetProgressByDropCategory(), "DROPS")
    addIncomplete(self:GetProgressByPvPCategory(), "PVP")

    addIncomplete(self:GetProgressByProfession(), "PROFESSIONS")

    table.sort(candidates, function(a, b)
        if a.percent ~= b.percent then
            return a.percent > b.percent
        end
        return a.remaining < b.remaining
    end)

    local result = {}
    for i = 1, math.min(limit, #candidates) do
        result[i] = candidates[i]
    end

    self.progressCache[cacheKey] = result
    return result
end
