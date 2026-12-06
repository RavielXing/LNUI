




local _, addon = ...

addon.Filters = {}
local Filters = addon.Filters


Filters.showCollected = true
Filters.showUncollected = true
Filters.trackableState = "all"   
Filters.showWishlistOnly = false
Filters.showPlacedOnly = false
Filters.showPromoOnly = false
Filters.hideShopItems = false
Filters.currencyFilter = {}
Filters.addedPatchFilter = {}
Filters.initialized = false
Filters.decorCurrencyKeys = nil
Filters.currencyFilterKeys = nil
Filters.currencyFilterKeySet = nil
Filters.currencyLookupBuilt = false

local FILTER_CURRENCY_GOLD_KEY = addon.CONSTANTS.VENDOR_CURRENCY_GOLD_KEY


local TRACKABLE_STATES = { all = true, trackable = true, not_trackable = true }

function Filters:Initialize()
    if self.initialized then return end

    local filters = addon.db and addon.db.browser and addon.db.browser.filters
    if filters then
        
        if filters.showCollected ~= nil then
            self.showCollected = filters.showCollected
        end
        if filters.showUncollected ~= nil then
            self.showUncollected = filters.showUncollected
        end
        self.trackableState = filters.trackableState or "all"
        self.showWishlistOnly = filters.showWishlistOnly or false
        self.showPlacedOnly = filters.showPlacedOnly or false
        self.showPromoOnly = filters.showPromoOnly or false
        self.hideShopItems = filters.hideShopItems or false
        self.currencyFilter = type(filters.currencyFilter) == "table" and filters.currencyFilter or {}
    end

    self.initialized = true
    addon:Debug("Filters initialized, collected: " .. tostring(self.showCollected) .. ", uncollected: " .. tostring(self.showUncollected) .. ", trackable: " .. self.trackableState .. ", wishlist: " .. tostring(self.showWishlistOnly))
end






local function PersistFilter(key, value)
    if addon.db and addon.db.browser then
        addon.db.browser.filters = addon.db.browser.filters or {}
        addon.db.browser.filters[key] = value
    end
end


local function SetCollectionFlag(filterKey, value)
    Filters[filterKey] = value

    PersistFilter(filterKey, value)

    addon:Debug(filterKey .. " set to: " .. tostring(value))
end

function Filters:SetShowCollected(show)
    SetCollectionFlag("showCollected", show)
    self:ApplyCollectionFilter()
end

function Filters:SetShowUncollected(show)
    SetCollectionFlag("showUncollected", show)
    self:ApplyCollectionFilter()
end


function Filters:SetCollectionDirect(showCollected, showUncollected)
    SetCollectionFlag("showCollected", showCollected)
    SetCollectionFlag("showUncollected", showUncollected)

    
    if addon.catalogSearcher then
        addon.catalogSearcher:SetCollected(showCollected)
        addon.catalogSearcher:SetUncollected(showUncollected)
    end
end

function Filters:ApplyCollectionFilter()
    if not addon.catalogSearcher then
        addon:Debug("Filters: Searcher not available")
        return
    end

    addon.catalogSearcher:SetCollected(self.showCollected)
    addon.catalogSearcher:SetUncollected(self.showUncollected)
    addon:RequestSearch()
end





function Filters:SetTrackableState(state)
    if not TRACKABLE_STATES[state] then
        addon:Debug("Invalid trackable state: " .. tostring(state))
        return
    end

    self.trackableState = state

    
    PersistFilter("trackableState", state)

    
    addon:FireEvent("FILTER_CHANGED")

    addon:Debug("Trackable state set to: " .. state)
end

function Filters:PassesTrackableFilter(record)
    local state = self.trackableState
    if state == "all" then return true end
    if state == "trackable" then return record.isTrackable == true end
    return not record.isTrackable  
end





function Filters:SetWishlistOnly(enabled)
    self.showWishlistOnly = enabled

    
    PersistFilter("showWishlistOnly", enabled)

    
    addon:FireEvent("FILTER_CHANGED")

    addon:Debug("Wishlist-only filter set to: " .. tostring(enabled))
end

function Filters:PassesWishlistFilter(record)
    if not self.showWishlistOnly then return true end
    return addon:IsWishlisted(record.recordID)
end





function Filters:SetPlacedOnly(enabled)
    self.showPlacedOnly = enabled

    
    PersistFilter("showPlacedOnly", enabled)

    
    addon:FireEvent("FILTER_CHANGED")

    addon:Debug("Placed-only filter set to: " .. tostring(enabled))
end

function Filters:PassesPlacedFilter(record)
    if not self.showPlacedOnly then return true end
    return record.numPlaced and record.numPlaced > 0
end





function Filters:SetPromoOnly(enabled)
    self.showPromoOnly = enabled

    PersistFilter("showPromoOnly", enabled)

    addon:FireEvent("FILTER_CHANGED")

    addon:Debug("Promo-only filter set to: " .. tostring(enabled))
end

function Filters:PassesPromoFilter(record)
    if not self.showPromoOnly then return true end
    return record ~= nil and addon:IsPromoDecor(record.recordID)
end





function Filters:SetHideShopItems(enabled)
    local value = enabled == true
    if self.hideShopItems == value then return end

    self.hideShopItems = value

    PersistFilter("hideShopItems", value)

    addon:NotifyDecorVisibilityChanged(nil, "hide-shop-items")
    addon:Debug("Hide shop items filter set to: " .. tostring(value))
end





function Filters:GetCurrencyLabel(currencyKey)
    if currencyKey == FILTER_CURRENCY_GOLD_KEY then
        return addon.L["CURRENCY_GOLD"]
    end
    return addon:GetLocalizedCurrencyName(currencyKey)
end

function Filters:GetCurrencyFilter()
    if type(self.currencyFilter) ~= "table" then
        self.currencyFilter = {}
    end

    if addon.db and addon.db.browser then
        addon.db.browser.filters = addon.db.browser.filters or {}
        if type(addon.db.browser.filters.currencyFilter) ~= "table" then
            addon.db.browser.filters.currencyFilter = self.currencyFilter
        end
    end

    return self.currencyFilter
end

function Filters:GetActiveCurrencyFilterCount(skipEnsure)
    if not skipEnsure then
        self:EnsureCurrencyLookup()
    end

    local filters = self:GetCurrencyFilter()
    local count = 0
    for _, selected in pairs(filters) do
        if selected then
            count = count + 1
        end
    end
    return count
end

function Filters:HasActiveCurrencyFilter(skipEnsure)
    return self:GetActiveCurrencyFilterCount(skipEnsure) > 0
end

function Filters:IsCurrencyFilterSelected(currencyKey)
    local filters = self:GetCurrencyFilter()
    return currencyKey ~= nil and filters[currencyKey] == true
end

function Filters:SetCurrencyFilterEnabled(currencyKey, enabled, skipApply)
    if not currencyKey then return end

    local filters = self:GetCurrencyFilter()
    if enabled then
        filters[currencyKey] = true
    else
        filters[currencyKey] = nil
    end

    if addon.db and addon.db.browser and addon.db.browser.filters then
        addon.db.browser.filters.currencyFilter = filters
    end

    if not skipApply then
        addon:FireEvent("FILTER_CHANGED")
    end
end

function Filters:ClearCurrencyFilter(skipApply)
    wipe(self:GetCurrencyFilter())
    if not skipApply then
        addon:FireEvent("FILTER_CHANGED")
    end
end

function Filters:PruneUnknownCurrencyFilters()
    local validKeys = self.currencyFilterKeySet
    if not self.currencyLookupBuilt or not validKeys then return false end

    local filters = self:GetCurrencyFilter()
    local changed = false
    for currencyKey in pairs(filters) do
        if not validKeys[currencyKey] then
            filters[currencyKey] = nil
            changed = true
        end
    end

    if changed and addon.db and addon.db.browser and addon.db.browser.filters then
        addon.db.browser.filters.currencyFilter = filters
    end
    return changed
end

function Filters:EnsureCurrencyLookup()
    if self.currencyLookupBuilt then return true end

    if not addon.vendorIndexBuilt and addon.BuildVendorIndex then
        addon:BuildVendorIndex()
    end
    if not addon.vendorIndexBuilt then
        return false
    end

    local byDecorID = {}
    local seenCurrencies = {}
    local currencyKeys = {}

    for _, expansionData in pairs(addon.vendorHierarchy or {}) do
        for _, vendors in pairs(expansionData.zones or {}) do
            for _, vendorData in ipairs(vendors) do
                for _, decorId in ipairs(vendorData.decorIds or {}) do
                    byDecorID[decorId] = byDecorID[decorId] or {}
                    local decorKeys = byDecorID[decorId]
                    addon:AddVendorDecorCurrencyKeys(vendorData, decorId, decorKeys)
                    for currencyKey in pairs(decorKeys) do
                        if not seenCurrencies[currencyKey] then
                            seenCurrencies[currencyKey] = true
                            table.insert(currencyKeys, currencyKey)
                        end
                    end
                end
            end
        end
    end

    table.sort(currencyKeys, function(a, b)
        return strlower(a) < strlower(b)
    end)

    local currencyKeySet = {}
    for _, currencyKey in ipairs(currencyKeys) do
        currencyKeySet[currencyKey] = true
    end
    
    addon:RequestItemCostKeyNames(currencyKeySet)

    self.currencyFilterKeys = currencyKeys
    self.currencyFilterKeySet = currencyKeySet
    self.decorCurrencyKeys = byDecorID
    self.currencyLookupBuilt = true
    self:PruneUnknownCurrencyFilters()
    return true
end

function Filters:GetCurrencyFilterOptions()
    if not self:EnsureCurrencyLookup() then
        return {}
    end

    local options = {}
    for _, currencyKey in ipairs(self.currencyFilterKeys or {}) do
        table.insert(options, {
            key = currencyKey,
            label = self:GetCurrencyLabel(currencyKey),
        })
    end

    table.sort(options, function(a, b)
        return strlower(a.label) < strlower(b.label)
    end)
    return options
end

function Filters:PassesCurrencyFilter(record)
    if not self:EnsureCurrencyLookup() then return true end
    if not self:HasActiveCurrencyFilter(true) then return true end
    if not record or not record.recordID then return false end

    local currencies = self.decorCurrencyKeys and self.decorCurrencyKeys[record.recordID]
    if not currencies then return false end

    local selected = self:GetCurrencyFilter()
    for currencyKey in pairs(currencies) do
        if selected[currencyKey] == true then
            return true
        end
    end
    return false
end






function Filters:GetAddedPatchFilter()
    if type(self.addedPatchFilter) ~= "table" then
        self.addedPatchFilter = {}
    end
    return self.addedPatchFilter
end

function Filters:GetAddedPatchFilterOptions()
    local options = {}
    for _, patch in ipairs(addon.DecorAddedPatchVersions or {}) do
        table.insert(options, patch)
    end
    return options
end

function Filters:HasActiveAddedPatchFilter()
    for _, selected in pairs(self:GetAddedPatchFilter()) do
        if selected == false then
            return true
        end
    end
    return false
end

function Filters:IsAddedPatchSelected(patch)
    if not patch then return false end
    return self:GetAddedPatchFilter()[patch] ~= false
end

function Filters:HasSelectedAddedPatch()
    for _, patch in ipairs(addon.DecorAddedPatchVersions or {}) do
        if self:IsAddedPatchSelected(patch) then
            return true
        end
    end
    return false
end


function Filters:IsNoAddedPatchSelected()
    return not self:HasSelectedAddedPatch()
end

function Filters:SetAddedPatchEnabled(patch, enabled, skipApply)
    if not patch then return end

    local filters = self:GetAddedPatchFilter()
    if enabled then
        filters[patch] = nil
    else
        filters[patch] = false
    end

    if not skipApply then
        addon:FireEvent("FILTER_CHANGED")
    end
end

function Filters:SetAllAddedPatchesEnabled(enabled, skipApply)
    local filters = self:GetAddedPatchFilter()
    wipe(filters)
    if not enabled then
        for _, patch in ipairs(addon.DecorAddedPatchVersions or {}) do
            filters[patch] = false
        end
    end

    if not skipApply then
        addon:FireEvent("FILTER_CHANGED")
    end
end

function Filters:PassesAddedPatchFilter(record)
    if not self:HasActiveAddedPatchFilter() then return true end
    if not record then return false end
    if not record.addedPatch or record.addedPatch == "" then
        return self:IsNoAddedPatchSelected()
    end
    return self:IsAddedPatchSelected(record.addedPatch) == true
end


local function ContainsID(list, id)
    for _, v in ipairs(list) do
        if v == id then return true end
    end
    return false
end



function Filters:FilterBySearcherRules(recordIDs)
    local filtered = {}
    for _, id in ipairs(recordIDs) do
        local record = addon:GetRecord(id)
        if record and self:PassesSearcherFilters(record) then
            table.insert(filtered, id)
        end
    end
    return filtered
end


function Filters:PassesSearcherFilters(record)
    if not record then return false end

    
    
    local matchesCollection = (self.showCollected and record.isCollected)
                           or (self.showUncollected and not record.isCollected)
    if not matchesCollection then return false end

    local searcher = addon.catalogSearcher
    if searcher then
        
        
        
        local filteredCat = searcher.GetFilteredCategoryID and searcher:GetFilteredCategoryID()
        if filteredCat and record.categoryIDs and not ContainsID(record.categoryIDs, filteredCat) then
            return false
        end
        local filteredSub = searcher.GetFilteredSubcategoryID and searcher:GetFilteredSubcategoryID()
        if filteredSub and record.subcategoryIDs and not ContainsID(record.subcategoryIDs, filteredSub) then
            return false
        end

        
        local isIndoorOnly = record.isIndoors and not record.isOutdoors
        local isOutdoorOnly = record.isOutdoors and not record.isIndoors
        if not searcher:IsAllowedIndoorsActive() and isIndoorOnly then return false end
        if not searcher:IsAllowedOutdoorsActive() and isOutdoorOnly then return false end
        if searcher:IsCustomizableOnlyActive() and not record.canCustomize then return false end
    end

    return true
end


function Filters:AreAdvancedFiltersAtDefault(ignoreAddedPatchFilter)
    local searcher = addon.catalogSearcher
    if not searcher then return true end

    
    if searcher:IsFirstAcquisitionBonusOnlyActive() then return false end
    if not ignoreAddedPatchFilter and self:HasActiveAddedPatchFilter() then return false end

    
    if addon.FilterBar and addon.FilterBar.tagGroups then
        for _, group in ipairs(addon.FilterBar.tagGroups) do
            for _, tag in pairs(group.tags) do
                if not searcher:GetFilterTagStatus(group.groupID, tag.tagID) then
                    return false
                end
            end
        end
    end

    return true
end






function Filters:SaveState()
    if not addon.db or not addon.db.browser or not addon.db.browser.filters then return end

    local db = addon.db.browser.filters
    db.showCollected = self.showCollected
    db.showUncollected = self.showUncollected
    db.trackableState = self.trackableState
    db.showWishlistOnly = self.showWishlistOnly
    db.showPlacedOnly = self.showPlacedOnly
    db.showPromoOnly = self.showPromoOnly
    db.hideShopItems = self.hideShopItems
    db.currencyFilter = self:GetCurrencyFilter()

    
    local searcher = addon.catalogSearcher
    if searcher then
        db.indoors = searcher:IsAllowedIndoorsActive()
        db.outdoors = searcher:IsAllowedOutdoorsActive()
        db.dyeable = searcher:IsCustomizableOnlyActive()
        db.firstAcquisition = searcher:IsFirstAcquisitionBonusOnlyActive()

        
        if addon.FilterBar and addon.FilterBar.tagGroups then
            db.tagFilters = {}
            for _, group in ipairs(addon.FilterBar.tagGroups) do
                for _, tag in pairs(group.tags) do
                    local state = searcher:GetFilterTagStatus(group.groupID, tag.tagID)
                    if state == false then
                        db.tagFilters[group.groupID] = db.tagFilters[group.groupID] or {}
                        db.tagFilters[group.groupID][tag.tagID] = false
                    end
                end
            end
        end
    end

    addon:Debug("Filter state saved")
end


function Filters:RestoreState()
    if not addon.db or not addon.db.browser or not addon.db.browser.filters then return end

    local db = addon.db.browser.filters
    local searcher = addon.catalogSearcher
    local restoredHideShopItems = db.hideShopItems == true

    
    if addon.FilterBar then
        addon.FilterBar:Initialize()
    end

    addon:WithSearcherBatchUpdate("RestoreState", function()
        
        if db.showCollected ~= nil then
            self.showCollected = db.showCollected
        end
        if db.showUncollected ~= nil then
            self.showUncollected = db.showUncollected
        end

        
        if searcher then
            searcher:SetCollected(self.showCollected)
            searcher:SetUncollected(self.showUncollected)
        end

        
        self:SetTrackableState(db.trackableState or "all")

        
        self.showWishlistOnly = db.showWishlistOnly or false

        
        self.showPlacedOnly = db.showPlacedOnly or false

        
        self.showPromoOnly = db.showPromoOnly or false

        
        self.hideShopItems = restoredHideShopItems

        
        self.currencyFilter = type(db.currencyFilter) == "table" and db.currencyFilter or {}
        db.addedPatchFilter = nil
        self.addedPatchFilter = {}

        
        if searcher then
            
            local sortType = addon.db.browser.sortType or 0
            if sortType < addon.CONSTANTS.CUSTOM_SORT_THRESHOLD then
                searcher:SetSortType(sortType)
            end

            searcher:SetAllowedIndoors(db.indoors ~= false)
            searcher:SetAllowedOutdoors(db.outdoors ~= false)
            searcher:SetCustomizableOnly(db.dyeable or false)
            searcher:SetFirstAcquisitionBonusOnly(db.firstAcquisition or false)

            
            if db.tagFilters and addon.FilterBar and addon.FilterBar.tagGroups then
                for _, group in ipairs(addon.FilterBar.tagGroups) do
                    local savedGroup = db.tagFilters[group.groupID]
                    if savedGroup then
                        for _, tag in pairs(group.tags) do
                            local savedState = savedGroup[tag.tagID]
                            
                            if savedState ~= nil then
                                searcher:SetFilterTagStatus(group.groupID, tag.tagID, savedState)
                            end
                        end
                    end
                end
            end
        end
    end)

    
    
    
    if restoredHideShopItems then
        addon:NotifyDecorVisibilityChanged(nil, "restore-hide-shop-items")
    end

    addon:Debug("Filter state restored")
end






function Filters:ResetAllFilters(options)
    options = options or {}
    addon:WithSearcherBatchUpdate("ResetAllFilters", function()
        
        if addon.SearchBox then
            addon.SearchBox:Clear()
            if addon.catalogSearcher then
                addon.catalogSearcher:SetSearchText(nil)
            end
        end

        
        self:SetPlacedOnly(false)

        
        if addon.Categories then
            addon.Categories:ClearFocusOnly()
        end
        if addon.catalogSearcher then
            addon.catalogSearcher:SetFilteredCategoryID(nil)
            addon.catalogSearcher:SetFilteredSubcategoryID(nil)
        end

        
        
        if addon.FilterBar and addon.catalogSearcher then
            addon.FilterBar:ResetToDefault(options)
        else
            self:SetCollectionDirect(true, true)
            self:SetTrackableState("all")
            self:SetWishlistOnly(false)
            self:SetPromoOnly(false)
            if not options.preserveGlobalVisibility then
                self:SetHideShopItems(false)
            end
            self:ClearCurrencyFilter(true)
            self:SetAllAddedPatchesEnabled(true, true)

            if addon.catalogSearcher then
                addon.catalogSearcher:SetCustomizableOnly(false)
                addon.catalogSearcher:SetAllowedIndoors(true)
                addon.catalogSearcher:SetAllowedOutdoors(true)
                addon.catalogSearcher:SetFirstAcquisitionBonusOnly(false)
            end
        end
    end)

    
    self:SaveState()

    
    
    
    if not addon.catalogSearcher and addon.db and addon.db.browser and addon.db.browser.filters then
        local db = addon.db.browser.filters
        db.indoors = true
        db.outdoors = true
        db.dyeable = false
        db.firstAcquisition = false
        db.tagFilters = {}
    end

    addon:Debug("All filters reset to defaults")
end


addon:RegisterInternalEvent("DATA_LOADED", function()
    Filters:Initialize()
    
    Filters:RestoreState()
end)
