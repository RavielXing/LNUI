local _, addon = ...

local FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local FALLBACK_ICON_FILE_ID = GetFileIDFromPath(FALLBACK_ICON)
local ALL_CATEGORY_ATLAS = "category-icons_all_inactive"

local TRACKING_TYPE_DECOR = addon.CONSTANTS.TRACKING_TYPE_DECOR

local MAX_RETRIES = 5
local RETRY_DELAYS = { 0.5, 1, 2, 4, 8 }
local CATALOG_BUILD_BATCH_SIZE = 250
local MAX_SKIPPED_LOOKUP_ERRORS = 25
local lookupErrorReported = false

addon.catalogSearcher = nil
local activeSearcher = nil
addon.loadRetryCount = 0
addon.loadAttemptReasons = {}
addon.freshSearchTried = false
addon.loadingInProgress = false
addon.initialBuildInProgress = false
addon.loadStartTime = 0
addon.searcherGeneration = 0
addon.categoryCache = {}
addon.subcategoryCache = {}
addon.fallbackRecords = {}

local function IsCurrentSearcher(self, searcher, generation)
    return searcher and activeSearcher == searcher and self.searcherGeneration == generation
end

local function IsValidFileID(id)
    return type(id) == "number" and id > 0
end

local function IsValidTexturePath(path)
    return type(path) == "string" and path ~= ""
end

local function IsUsableDecorTexture(icon)
    if icon == FALLBACK_ICON_FILE_ID or icon == FALLBACK_ICON then return false end
    return IsValidFileID(icon) or IsValidTexturePath(icon)
end

local function IsValidAtlas(atlas)
    return type(atlas) == "string" and atlas ~= ""
end

local function IsSecretValue(value)
    return value ~= nil and type(issecretvalue) == "function" and issecretvalue(value)
end

local DECOR_ENTRY_TYPE = addon.CONSTANTS.DECOR_ENTRY_TYPE
local ROOM_ENTRY_TYPE = addon.CONSTANTS.ROOM_ENTRY_TYPE

local function HasValidCatalogRecordLookupArgs(entryType, recordID)
    if IsSecretValue(entryType) or IsSecretValue(recordID) then return false end
    if type(recordID) ~= "number" then return false end
    return entryType == DECOR_ENTRY_TYPE or entryType == ROOM_ENTRY_TYPE
end

local function GetCatalogRowSkipReason(entryType, recordID)
    if IsSecretValue(entryType) or IsSecretValue(recordID) then return "secret" end
    if type(recordID) ~= "number" then return "recordID:" .. type(recordID) end
    if type(entryType) == "number" then return "entryType:" .. entryType end
    return "entryType:" .. type(entryType)
end

local function ReportLookupError(message)
    if lookupErrorReported then return end
    lookupErrorReported = true
    CallErrorHandler("Catalog lookup failed: " .. message)
end

local function GetCatalogEntryInfoByRecordID(entryType, recordID)
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogEntryInfoByRecordID then
        return nil
    end
    if not HasValidCatalogRecordLookupArgs(entryType, recordID) then
        return nil
    end
    local ok, result = pcall(C_HousingCatalog.GetCatalogEntryInfoByRecordID, entryType, recordID)
    if ok then return result end
    local message = string.format("%s (entryType %d, recordID %d)", tostring(result), entryType, recordID)
    ReportLookupError(message)
    return nil, message
end
addon.GetCatalogEntryInfoByRecordID = GetCatalogEntryInfoByRecordID

local function GetCatalogEntryInfoByItem(itemID)
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogEntryInfoByItem then
        return nil
    end
    if not itemID or IsSecretValue(itemID) then
        return nil
    end
    local ok, result = pcall(C_HousingCatalog.GetCatalogEntryInfoByItem, itemID)
    if ok then return result end
    local message = string.format("%s (itemID %s)", tostring(result), tostring(itemID))
    ReportLookupError(message)
    return nil, message
end

local function GetDropItemID(recordID)
    return addon.DropDecorItemIDs and addon.DropDecorItemIDs[recordID]
end

local function GetHiddenDecorInfoByItem(recordID)
    local info, lookupError = GetCatalogEntryInfoByItem(GetDropItemID(recordID))
    if info and info.recordID and info.recordID ~= recordID then
        info = nil
    end
    return info, lookupError
end

local function CalculateTotalOwned(info)
    return (info.totalNumPlaced or 0) + (info.totalNumStored or 0) + (info.remainingRedeemable or 0)
end

local function IsInfoCollected(info)
    if type(info) ~= "table" then return false end
    return CalculateTotalOwned(info) > 0
end
addon.IsInfoCollected = IsInfoCollected

local IsRoomRecord = addon.IsRoomRecord

local function RefreshRecordOwnership(record, info)
    record.quantity = info.totalNumStored or 0
    record.numPlaced = info.totalNumPlaced or 0
    record.remainingRedeemable = info.remainingRedeemable or 0
    record.totalOwned = CalculateTotalOwned(info)
    record.isCollected = IsInfoCollected(info)
    if addon.CONSTANTS.IS_PATCH_12_2 then
        record.firstCollectedAt = nil
        if record.isCollected then record.firstCollectedAt = info.earliestAcquiredDateTime end
    end
end

local function InvalidateFallbackRecordCaches(self)
    self.cachedAllRecordIDs = nil
    self.byWordIndexBuilt = false
end

local function CacheFallbackRecord(self, recordID, record)
    self.fallbackRecords[recordID] = record
    InvalidateFallbackRecordCaches(self)
end

local function CacheFallbackMiss(self, recordID)
    if self.dataLoaded then
        self.fallbackRecords[recordID] = false
    end
end

local raisedFallbackLookups = {}

local function ClearFallbackMisses(self)
    for recordID, cached in pairs(self.fallbackRecords) do
        if cached == false then
            self.fallbackRecords[recordID] = nil
        end
    end
    wipe(raisedFallbackLookups)
end

local function ResetFallbackRecords(self)
    wipe(self.fallbackRecords)
    wipe(raisedFallbackLookups)
    InvalidateFallbackRecordCaches(self)
end

local staleOwnershipRecords = {}
local pendingOwnershipRecoveries = {}

local function WipeStaleOwnership()
    wipe(staleOwnershipRecords)
    wipe(pendingOwnershipRecoveries)
end

local function NoteOwnershipLookup(recordID, record, info, lookupError, deferClear)
    if IsRoomRecord(record) then return end
    if lookupError then
        staleOwnershipRecords[recordID] = true
        pendingOwnershipRecoveries[recordID] = nil
    elseif info and staleOwnershipRecords[recordID] then
        if deferClear then
            pendingOwnershipRecoveries[recordID] = true
        else
            staleOwnershipRecords[recordID] = nil
            pendingOwnershipRecoveries[recordID] = nil
        end
    end
end

local resyncRecordID = nil

function addon:IsOwnershipResync(recordID)
    return recordID ~= nil and recordID == resyncRecordID
end

local function ApplyOwnershipRecoveries()
    for recordID in pairs(pendingOwnershipRecoveries) do
        staleOwnershipRecords[recordID] = nil
    end
    wipe(pendingOwnershipRecoveries)
end

local function CountStaleOwnershipRecords()
    local count = 0
    for _ in pairs(staleOwnershipRecords) do count = count + 1 end
    return count
end

local function GetEntryIcon(info)
    local iconTex = info.iconTexture
    if iconTex and IsUsableDecorTexture(iconTex) then
        return iconTex, "texture"
    end

    local iconAtlas = info.iconAtlas
    if iconAtlas and IsValidAtlas(iconAtlas) then
        return iconAtlas, "atlas"
    end

    if info.categoryIDs and addon.GetCategoryInfo then
        for _, catID in ipairs(info.categoryIDs) do
            local catInfo = addon:GetCategoryInfo(catID)
            if catInfo and catInfo.icon and IsValidAtlas(catInfo.icon) then
                return catInfo.icon, "atlas", true
            end
        end
    end
    if info.subcategoryIDs and addon.GetSubcategoryInfo then
        for _, subID in ipairs(info.subcategoryIDs) do
            local subInfo = addon:GetSubcategoryInfo(subID)
            if subInfo and subInfo.icon and IsValidAtlas(subInfo.icon) then
                return subInfo.icon, "atlas", true
            end
        end
    end

    if IsValidAtlas(ALL_CATEGORY_ATLAS) then
        return ALL_CATEGORY_ATLAS, "atlas", true
    end

    return FALLBACK_ICON, "texture", true
end

local function BuildRecordFields(recordID, entryType, info, options)
    local icon, iconType, isModelOnly = GetEntryIcon(info)
    local itemID = info.itemID
    local addedPatch = recordID and addon.DecorAddedPatchByRecordID and addon.DecorAddedPatchByRecordID[recordID]

    local isTrackable, isTracking = false, false
    if options and options.resolveTracking then
        local ct = C_ContentTracking
        isTrackable = ct and TRACKING_TYPE_DECOR and ct.IsTrackable and ct.IsTrackable(TRACKING_TYPE_DECOR, recordID) or false
        isTracking  = ct and TRACKING_TYPE_DECOR and ct.IsTracking  and ct.IsTracking(TRACKING_TYPE_DECOR, recordID)  or false
    end

    local record = {
        recordID = recordID,
        entryType = entryType,
        name = info.name or "",
        icon = icon,
        iconType = iconType,
        isModelOnly = isModelOnly or false,
        categoryIDs = info.categoryIDs or {},
        subcategoryIDs = info.subcategoryIDs or {},
        size = info.size or 0,
        sizeKey = addon.CONSTANTS.HOUSING_SIZE_KEYS[info.size],
        isIndoors = info.isAllowedIndoors or false,
        isOutdoors = info.isAllowedOutdoors or false,
        canCustomize = info.canCustomize or false,
        modelAsset = info.asset,
        modelSceneID = info.uiModelSceneID,
        itemID = itemID,
        addedPatch = addedPatch,
        sourceText = info.sourceText or "",
        isTrackable = isTrackable,
        isTracking = isTracking,
    }
    RefreshRecordOwnership(record, info)
    return record
end

local function ResetRetryCycle(self)
    self.loadRetryCount = 0
    self.lastLoadFailureReason = nil
    self.loadAttemptReasons = {}
    self.freshSearchTried = false
    self.firstSearchState = nil
    self.catalogBuildStats = nil
    WipeStaleOwnership()
end

local function RetireSearcher(self)
    self.searcherGeneration = (self.searcherGeneration or 0) + 1
    activeSearcher = nil
    self.catalogSearcher = nil
end

local function ReadForDiagnostics(fn)
    local ok, value = pcall(fn)
    return ok and tostring(value) or "error"
end

local function DescribeSearcher(searcher)
    if not searcher then return "none" end
    return string.format("running=%s items=%s results=%s",
        ReadForDiagnostics(function() return searcher:IsSearchInProgress() end),
        ReadForDiagnostics(function() return searcher:GetNumSearchItems() end),
        ReadForDiagnostics(function() return #searcher:GetCatalogSearchResults() end))
end

local function SummarizeAttemptReasons(reasons)
    local parts = {}
    local previous, count = nil, 0
    local function flush()
        if previous then
            parts[#parts + 1] = previous:gsub("^LOAD_REASON_", "") .. " x" .. count
        end
    end
    for _, reason in ipairs(reasons) do
        if reason == previous then
            count = count + 1
        else
            flush()
            previous, count = reason, 1
        end
    end
    flush()
    return table.concat(parts, ", ")
end

local function FormatSkipReasons(skippedByReason)
    local parts = {}
    for reason, count in pairs(skippedByReason) do
        parts[#parts + 1] = string.format("%s=%d", reason, count)
    end
    table.sort(parts)
    return table.concat(parts, ", ")
end

local function DescribeCatalogBuild(stats)
    if not stats then return "none" end
    local skipped = tostring(stats.skippedRows)
    if stats.skippedRows > 0 then
        skipped = skipped .. "(" .. FormatSkipReasons(stats.skippedByReason) .. ")"
    end
    return string.format("rows=%d records=%d skipped=%s lookupErrors=%d missingDecor=%d%s",
        stats.rows, stats.records, skipped, stats.lookupErrors, stats.missingDecorRecords,
        stats.aborted and " aborted" or "")
end

function addon:GetLoadDiagnosticsText()
    local staleCount = CountStaleOwnershipRecords()
    return string.format("first[%s] last[%s] service=%s timerunning=%s npe=%s attempts[%s] build[%s]%s",
        self.firstSearchState or "none",
        DescribeSearcher(activeSearcher),
        ReadForDiagnostics(function() return C_Housing.IsHousingServiceEnabled() end),
        ReadForDiagnostics(function() return PlayerIsTimerunning() end),
        ReadForDiagnostics(function() return C_PlayerInfo.IsPlayerNPERestricted() end),
        SummarizeAttemptReasons(self.loadAttemptReasons),
        DescribeCatalogBuild(self.catalogBuildStats),
        staleCount > 0 and (" staleOwnership=" .. staleCount) or "")
end

function addon:HasCatalogBuildSkips()
    local stats = self.catalogBuildStats
    return stats ~= nil and (stats.skippedRows > 0 or stats.lookupErrors > 0)
end

function addon:HasCatalogLookupErrors()
    local stats = self.catalogBuildStats
    return (stats ~= nil and stats.lookupErrors > 0) or next(staleOwnershipRecords) ~= nil
end

function addon:HasIncompleteCatalog()
    if next(staleOwnershipRecords) ~= nil then return true end
    local stats = self.catalogBuildStats
    return stats ~= nil and stats.missingDecorRecords > 0
end

function addon:ScheduleRetry(reasonKey)
    if self.retryTimer or self.dataLoadFailed then
        self:Debug(string.format("Attempt already accounted for, ignoring duplicate: %s", reasonKey or "unknown"))
        return
    end

    self.loadingInProgress = false
    self.loadRetryCount = self.loadRetryCount + 1
    self.lastLoadFailureReason = reasonKey
    self.loadAttemptReasons[#self.loadAttemptReasons + 1] = reasonKey or "unknown"

    if self.loadRetryCount > MAX_RETRIES then
        if reasonKey ~= "LOAD_REASON_SEARCH_TIMEOUT" or self.freshSearchTried then
            self:Debug("Max retries reached, giving up: " .. (reasonKey or "unknown"))
            self.dataLoadFailed = true
            self:FireEvent(self.Events.DATA_LOAD_FAILED)
            self:Print(self.L["ERROR_LOAD_FAILED"])
            local reasonText = self:GetLoadFailureReasonText()
            if reasonText then
                self:Print(reasonText)
            end
            if reasonKey ~= "LOAD_REASON_SERVICE_DISABLED" then
                self:Print(string.format(self.L["LOAD_DIAGNOSTICS"], self:GetLoadDiagnosticsText()))
            end
            return
        end

        self.freshSearchTried = true
        self.firstSearchState = DescribeSearcher(activeSearcher)
        RetireSearcher(self)
    end

    local delay = RETRY_DELAYS[self.loadRetryCount] or 8
    self:Debug(string.format("Retry %d/%d in %.1fs: %s", self.loadRetryCount, MAX_RETRIES, delay, reasonKey or "unknown"))

    self.retryTimer = C_Timer.NewTimer(delay, function()
        self.retryTimer = nil
        self:LoadData()
    end)
end

function addon:GetLoadFailureReasonText()
    local reasonKey = self.lastLoadFailureReason
    if not reasonKey then return nil end
    return string.format(self.L["ERROR_LOAD_FAILED_REASON"], self.L[reasonKey])
end

function addon:LoadData()
    if self.dataLoaded then
        self:Debug("Data already loaded, skipping")
        return
    end

    if self.loadingInProgress then
        self:Debug("Load already in progress, skipping")
        return
    end

    if self.retryTimer then
        self:Debug("Retry already pending, skipping")
        return
    end

    if self.dataLoadFailed then
        ResetRetryCycle(self)
        RetireSearcher(self)
    end
    self.dataLoadFailed = false
    self:FireEvent(self.Events.DATA_LOAD_STARTED)

    self.loadStartTime = debugprofilestop()

    if not C_HousingCatalog or not C_HousingCatalog.CreateCatalogSearcher then
        self:ScheduleRetry("ERROR_API_UNAVAILABLE")
        return
    end

    local serviceCheck = C_Housing and C_Housing.IsHousingServiceEnabled
    if serviceCheck and not serviceCheck() then
        self:ScheduleRetry("LOAD_REASON_SERVICE_DISABLED")
        return
    end

    local searcher = activeSearcher
    local searcherGeneration = self.searcherGeneration

    if searcher then
        self.loadingInProgress = true
        if searcher.IsSearchInProgress and searcher:IsSearchInProgress() then
            self:Debug("Catalog search still running, waiting for it")
        else
            self:Debug("Re-running catalog search...")
            searcher:RunSearch()
        end
    else
        self.searcherGeneration = (self.searcherGeneration or 0) + 1
        searcherGeneration = self.searcherGeneration

        searcher = C_HousingCatalog.CreateCatalogSearcher()
        if not searcher then
            self:ScheduleRetry("LOAD_REASON_SEARCHER_UNAVAILABLE")
            return
        end

        activeSearcher = searcher
        self.loadingInProgress = true

        searcher:SetResultsUpdatedCallback(function()
            if not IsCurrentSearcher(self, searcher, searcherGeneration) then
                return
            end
            if self.searchTimeoutTimer then
                self.searchTimeoutTimer:Cancel()
                self.searchTimeoutTimer = nil
            end
            self:ProcessSearchResults(searcher, searcherGeneration)
        end)
        searcher:SetAutoUpdateOnParamChanges(false)

        searcher:SetStoredOnly(false)
        searcher:SetBaseVariantOnly(true)
        searcher:SetCollected(true)
        searcher:SetUncollected(true)
        searcher:SetCustomizableOnly(false)
        searcher:SetAllowedIndoors(true)
        searcher:SetAllowedOutdoors(true)
        searcher:SetFirstAcquisitionBonusOnly(false)
        if addon:SupportsBuyableFilter(searcher) then searcher:SetBuyFromUIOnly(false) end

        searcher:SetEditorModeContext(nil)

        self:Debug("Running catalog search...")
        searcher:RunSearch()
    end

    if self.searchTimeoutTimer then
        self.searchTimeoutTimer:Cancel()
        self.searchTimeoutTimer = nil
    end
    if self.dataLoaded or self.initialBuildInProgress or not self.loadingInProgress then
        return
    end
    local timeoutTimer
    timeoutTimer = C_Timer.NewTimer(5, function()
        if self.searchTimeoutTimer ~= timeoutTimer
            or not IsCurrentSearcher(self, searcher, searcherGeneration)
        then
            return
        end
        self.searchTimeoutTimer = nil
        if self.loadingInProgress and not self.dataLoaded then
            self:Debug("Search callback timeout")
            local ok, results = xpcall(searcher.GetCatalogSearchResults, CallErrorHandler, searcher)
            if ok and results and #results > 0 then
                self:Debug("Timeout fallback: found " .. #results .. " results")
                self:ProcessSearchResults(searcher, searcherGeneration)
            else
                self:ScheduleRetry("LOAD_REASON_SEARCH_TIMEOUT")
            end
        end
    end)
    self.searchTimeoutTimer = timeoutTimer
end

function addon:ProcessSearchResults(searcher, generation)
    searcher = searcher or activeSearcher
    if generation and not IsCurrentSearcher(self, searcher, generation) then
        return
    end

    if self.initialBuildInProgress then
        self:Debug("Initial build already in progress, ignoring duplicate results")
        return
    end

    self.loadingInProgress = false

    local entryVariantIDs = searcher:GetCatalogSearchResults()

    if self.dataLoaded then
        self:OnSearchResultsUpdated(entryVariantIDs)
        return
    end

    if not entryVariantIDs or #entryVariantIDs == 0 then
        self:ScheduleRetry("LOAD_REASON_NO_ENTRIES")
        return
    end

    if self.dataLoadFailed then
        self.dataLoadFailed = false
        ResetRetryCycle(self)
        self:FireEvent(self.Events.DATA_LOAD_STARTED)
    end

    self:Debug("Processing " .. #entryVariantIDs .. " catalog entries")

    self.loadingInProgress = true
    self.initialBuildInProgress = true
    local records = {}
    local recordCount = 0
    local index = 1
    local total = #entryVariantIDs
    local lookupErrors = 0
    local failedLookups = {}
    local skippedRows = 0
    local skippedByReason = {}

    local function RecordBuildStats(aborted)
        local missingDecorRecords = 0
        for recordID, entryType in pairs(failedLookups) do
            if entryType == DECOR_ENTRY_TYPE and not records[recordID] then
                missingDecorRecords = missingDecorRecords + 1
            end
        end
        self.catalogBuildStats = {
            rows = total,
            records = recordCount,
            skippedRows = skippedRows,
            skippedByReason = skippedByReason,
            lookupErrors = lookupErrors,
            missingDecorRecords = missingDecorRecords,
            aborted = aborted or nil,
        }
    end

    local function FinishInitialLoad()
        self.loadingInProgress = false
        self.initialBuildInProgress = false
        self.decorRecords = records
        self.cachedAllRecordIDs = nil
        WipeStaleOwnership()
        RecordBuildStats()

        self.dataLoaded = true
        self.dataLoadFailed = false

        self.catalogSearcher = searcher
        self:SetSearcherVisible(self.MainFrame and self.MainFrame:IsShown() or false)

        local elapsedMs = math.floor(debugprofilestop() - (self.loadStartTime or 0))
        self:Debug(string.format("Loaded %d records in %d ms", recordCount, elapsedMs))
        if skippedRows > 0 then
            self:Debug(string.format("Skipped %d unsupported catalog rows: %s",
                skippedRows, FormatSkipReasons(skippedByReason)))
        end
        if lookupErrors > 0 then
            self:Debug(string.format("Skipped %d records whose catalog lookup failed", lookupErrors))
        end

        self:FireEvent(self.Events.DATA_LOADED, recordCount)

        local decorTotal = self:GetVisibleDecorRecordCount()
        local decorCollected = self:GetVisibleDecorCollectedCount()
        local collectedPct = decorTotal > 0 and (decorCollected / decorTotal * 100) or 0
        -- self:Print(string.format(self.L["LOADED_MESSAGE"], collectedPct))--lnui

        C_Timer.After(0, function()
            if self.dataLoaded then
                self:UpdateAllTrackingStatus()
            end
        end)
    end

    local RunBatch

    local function ProcessBatch()
        if generation and not IsCurrentSearcher(self, searcher, generation) then
            return
        end

        local batchEnd = math.min(index + CATALOG_BUILD_BATCH_SIZE - 1, total)
        while index <= batchEnd do
            local entryVariantID = entryVariantIDs[index]
            local entryType = entryVariantID.entryType
            local recordID = entryVariantID.recordID
            if not HasValidCatalogRecordLookupArgs(entryType, recordID) then
                skippedRows = skippedRows + 1
                local reason = GetCatalogRowSkipReason(entryType, recordID)
                skippedByReason[reason] = (skippedByReason[reason] or 0) + 1
            elseif not records[recordID] then
                local info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
                if lookupError and not failedLookups[recordID] then
                    failedLookups[recordID] = entryType
                    lookupErrors = lookupErrors + 1
                    if lookupErrors > MAX_SKIPPED_LOOKUP_ERRORS then
                        RecordBuildStats(true)
                        error(string.format("%d catalog lookups failed; last: %s", lookupErrors, lookupError), 0)
                    end
                end
                if info and not info.isPrefab then
                    local record = BuildRecordFields(entryVariantID.recordID, entryVariantID.entryType, info)
                    if record then
                        records[recordID] = record
                        recordCount = recordCount + 1
                    end
                end
            end
            index = index + 1
        end

        if index <= total then
            C_Timer.After(0, RunBatch)
        else
            FinishInitialLoad()
        end
    end

    RunBatch = function()
        if xpcall(ProcessBatch, CallErrorHandler) then return end
        if self.dataLoaded or (generation and not IsCurrentSearcher(self, searcher, generation)) then
            return
        end
        self.loadingInProgress = false
        self.initialBuildInProgress = false
        self:ScheduleRetry("LOAD_REASON_BUILD_ERROR")
    end

    RunBatch()
end

function addon:OnSearchResultsUpdated(entryVariantIDs)
    local recordIDs = {}
    local seen = {}
    for _, entryVariantID in ipairs(entryVariantIDs or {}) do
        local recordID = entryVariantID.recordID
        local record = self.decorRecords[recordID]
        if record and not seen[recordID] then
            seen[recordID] = true
            table.insert(recordIDs, recordID)
        end
    end

    self:Debug("Search results updated: " .. #recordIDs .. " items")
    self:FireEvent("SEARCH_RESULTS_UPDATED", recordIDs)
end

function addon:GetCategoryInfo(categoryID)
    local cached = self.categoryCache[categoryID]
    if cached then return cached end
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogCategoryInfo then return nil end

    local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
    if info then
        self.categoryCache[categoryID] = info
    end
    return info
end

function addon:GetSubcategoryInfo(subcategoryID)
    local cached = self.subcategoryCache[subcategoryID]
    if cached then return cached end
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogSubcategoryInfo then return nil end

    local info = C_HousingCatalog.GetCatalogSubcategoryInfo(subcategoryID)
    if info then
        self.subcategoryCache[subcategoryID] = info
    end
    return info
end

function addon:GetRecord(recordID)
    local record = self.decorRecords[recordID] or self.fallbackRecords[recordID]
    return record ~= false and record or nil
end

function addon:EnrichRecordsSourceText(sourceTextByDecorId)
    if not sourceTextByDecorId then return 0 end

    local enriched = 0
    for decorId, sourceText in pairs(sourceTextByDecorId) do
        local primary = self.decorRecords and self.decorRecords[decorId]
        if primary and (not primary.sourceText or primary.sourceText == "") then
            primary.sourceText = sourceText
            enriched = enriched + 1
        end
        local fallback = self.fallbackRecords and self.fallbackRecords[decorId]
        if fallback and fallback ~= false and (not fallback.sourceText or fallback.sourceText == "") then
            fallback.sourceText = sourceText
            enriched = enriched + 1
        end
    end

    if enriched > 0 then
        self.byWordIndexBuilt = false
    end

    return enriched
end

function addon:ResolveDecorName(decorId, record)
    if record and record.name and record.name ~= "" then return record.name end
    if C_HousingDecor and C_HousingDecor.GetDecorName and decorId and not IsSecretValue(decorId) then
        local name = C_HousingDecor.GetDecorName(decorId)
        if name then return name end
    end
    local vendorFallback = self.VendorItemFallback and self.VendorItemFallback[decorId]
    if vendorFallback and vendorFallback.name then return vendorFallback.name end
    local scraped = self.DropDecorNames and self.DropDecorNames[decorId]
    return scraped or string.format(self.L["DROPS_DECOR_ID"], decorId)
end

function addon:ResolveDecorIcon(decorId)
    if C_HousingDecor and C_HousingDecor.GetDecorIcon and decorId and not IsSecretValue(decorId) then
        local icon = C_HousingDecor.GetDecorIcon(decorId)
        if IsUsableDecorTexture(icon) then return icon, "texture" end
    end
    local itemID = self.DropDecorItemIDs and self.DropDecorItemIDs[decorId]
    if C_Item and C_Item.GetItemIconByID and itemID and not IsSecretValue(itemID) then
        local icon = C_Item.GetItemIconByID(itemID)
        if IsUsableDecorTexture(icon) then return icon, "texture" end
    end
    return ALL_CATEGORY_ATLAS, "atlas"
end

function addon:ResolveRecord(recordID)
    if not recordID or IsSecretValue(recordID) then return nil end

    local record = self.decorRecords[recordID]
    if record then return record end

    local cached = self.fallbackRecords[recordID]
    if cached ~= nil then return cached ~= false and cached or nil end

    local entryType = DECOR_ENTRY_TYPE
    if not HasValidCatalogRecordLookupArgs(entryType, recordID)
        or not C_HousingCatalog
        or not C_HousingCatalog.GetCatalogEntryInfoByRecordID
    then
        return nil
    end

    local info, itemLookupError
    if not raisedFallbackLookups[recordID] then
        local lookupError
        info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
        if lookupError then raisedFallbackLookups[recordID] = true end
    end
    if not info then
        info, itemLookupError = GetHiddenDecorInfoByItem(recordID)
    end
    if not info then
        if not raisedFallbackLookups[recordID] and not itemLookupError then
            CacheFallbackMiss(self, recordID)
        end
        return nil
    end

    record = BuildRecordFields(
        info.recordID or recordID,
        info.entryType or entryType,
        info,
        { resolveTracking = true })
    record.itemID = record.itemID or GetDropItemID(recordID)

    if not record.sourceText or record.sourceText == "" then
        local dropSource = self:GetDropSourceText(recordID)
        if dropSource then record.sourceText = dropSource end
    end
    if not record.sourceText or record.sourceText == "" then
        local vendorSource = self.GetVendorSourceText and self:GetVendorSourceText(recordID)
        if vendorSource then record.sourceText = vendorSource end
    end

    CacheFallbackRecord(self, recordID, record)
    self:Debug("Resolved hidden catalog item: " .. (info.name or recordID))
    return record
end

addon:RegisterInternalEvent("DATA_LOADED", function()
    ClearFallbackMisses(addon)
end)

addon.countCache = {}

local function IterateCollected(decorRecords, collected, isRoom, fn)
    for recordID in pairs(collected) do
        local record = decorRecords[recordID]
        if record and IsRoomRecord(record) == isRoom then
            fn(record)
        end
    end
end

function addon:GetDecorCollectedCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.decorCollected ~= nil then return self.countCache.decorCollected end
    local count = 0
    IterateCollected(self.decorRecords, self.indexes.collected, false, function() count = count + 1 end)
    self.countCache.decorCollected = count
    return count
end

function addon:GetRoomCollectedCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.roomCollected ~= nil then return self.countCache.roomCollected end
    local count = 0
    IterateCollected(self.decorRecords, self.indexes.collected, true, function() count = count + 1 end)
    self.countCache.roomCollected = count
    return count
end

local function CountRecordsByRoom(decorRecords, isRoom)
    local count = 0
    for _, record in pairs(decorRecords) do
        if IsRoomRecord(record) == isRoom then
            count = count + 1
        end
    end
    return count
end

function addon:GetRoomRecordCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.roomRecordCount ~= nil then return self.countCache.roomRecordCount end
    self.countCache.roomRecordCount = CountRecordsByRoom(self.decorRecords, true)
    return self.countCache.roomRecordCount
end

function addon:GetAllRecordIDs()
    if self.cachedAllRecordIDs then return self.cachedAllRecordIDs end
    local ids = {}
    local seen = {}
    for recordID in pairs(self.decorRecords) do
        ids[#ids + 1] = recordID
        seen[recordID] = true
    end
    for recordID, record in pairs(self.fallbackRecords) do
        if record ~= false and not seen[recordID] then
            ids[#ids + 1] = recordID
        end
    end
    self.cachedAllRecordIDs = ids
    return ids
end

function addon:UpdateAllTrackingStatus()
    if not C_ContentTracking or not TRACKING_TYPE_DECOR then return end

    local IsTrackable = C_ContentTracking.IsTrackable
    local IsTracking = C_ContentTracking.IsTracking
    if not IsTrackable and not IsTracking then return end

    local trackableCount = 0
    local trackingCount = 0

    local function UpdateRecordTrackingFlags(recordID, record)
        if IsTrackable then
            record.isTrackable = IsTrackable(TRACKING_TYPE_DECOR, recordID)
            if record.isTrackable then
                trackableCount = trackableCount + 1
            end
        end

        if IsTracking then
            record.isTracking = IsTracking(TRACKING_TYPE_DECOR, recordID)
            if record.isTracking then
                trackingCount = trackingCount + 1
            end
        end
    end

    for recordID, record in pairs(self.decorRecords) do
        UpdateRecordTrackingFlags(recordID, record)
    end

    for recordID, record in pairs(self.fallbackRecords) do
        if record then
            UpdateRecordTrackingFlags(recordID, record)
        end
    end

    self:Debug(string.format("Tracking status: %d trackable, %d tracking", trackableCount, trackingCount))
end

function addon:UpdateRecordTrackingStatus(recordID, isTrackedHint)
    local record = self:GetRecord(recordID)
    if not record or not C_ContentTracking or not TRACKING_TYPE_DECOR then return end

    local wasTracking = record.isTracking

    if C_ContentTracking.IsTrackable then
        record.isTrackable = C_ContentTracking.IsTrackable(TRACKING_TYPE_DECOR, recordID)
    end

    if isTrackedHint ~= nil then
        record.isTracking = isTrackedHint
    elseif C_ContentTracking.IsTracking then
        record.isTracking = C_ContentTracking.IsTracking(TRACKING_TYPE_DECOR, recordID)
    end

    if wasTracking ~= record.isTracking then
        self:FireEvent("TRACKING_CHANGED", recordID, record.isTracking)
    end
end

function addon:IsRecordTracked(recordID)
    return C_ContentTracking
        and C_ContentTracking.IsTracking
        and TRACKING_TYPE_DECOR
        and C_ContentTracking.IsTracking(TRACKING_TYPE_DECOR, recordID)
        or false
end

local function SetSuperTracking(recordID)
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedContent and TRACKING_TYPE_DECOR then
        C_SuperTrack.SetSuperTrackedContent(TRACKING_TYPE_DECOR, recordID)
    end
end

local TRACKING_ERROR_MESSAGES = {}
if addon.CONSTANTS.TRACKING_ERROR_MAX then
    TRACKING_ERROR_MESSAGES[addon.CONSTANTS.TRACKING_ERROR_MAX] = "TRACKING_ERROR_MAX"
end
if addon.CONSTANTS.TRACKING_ERROR_UNTRACKABLE then
    TRACKING_ERROR_MESSAGES[addon.CONSTANTS.TRACKING_ERROR_UNTRACKABLE] = "TRACKING_ERROR_UNTRACKABLE"
end

function addon:ToggleTracking(recordID)
    local record = recordID and self:GetRecord(recordID)
    if not record or not record.isTrackable then return end

    if not C_ContentTracking or not TRACKING_TYPE_DECOR then
        self:Print(self.L["ERROR_API_UNAVAILABLE"])
        return
    end

    local coloredName = "|cFF82C5FF" .. record.name .. "|r"

    if self:IsRecordTracked(recordID) then
        if not C_ContentTracking.StopTracking or not self.CONSTANTS.TRACKING_STOP_MANUAL then
            self:Print(self.L["ERROR_API_UNAVAILABLE"])
            return
        end
        C_ContentTracking.StopTracking(TRACKING_TYPE_DECOR, recordID, self.CONSTANTS.TRACKING_STOP_MANUAL)
        self:Print(string.format(self.L["TRACKING_STOPPED"], coloredName))
        self:FireEvent("TRACKING_CHANGED", recordID)
        return
    end

    if not C_ContentTracking.StartTracking then
        self:Print(self.L["ERROR_API_UNAVAILABLE"])
        return
    end
    local err = C_ContentTracking.StartTracking(TRACKING_TYPE_DECOR, recordID)

    if not err or (self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED and err == self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED) then
        SetSuperTracking(recordID)
        if not err then
            self:Print(string.format(self.L["TRACKING_STARTED"], coloredName))
        end
    else
        local errorKey = TRACKING_ERROR_MESSAGES[err]
        self:Print(errorKey and self.L[errorKey] or self.L["TRACKING_ERROR_GENERIC"])
    end

    self:FireEvent("TRACKING_CHANGED", recordID)
end

addon:RegisterWoWEvent("CONTENT_TRACKING_UPDATE", function(trackingType, id, isTracked)
    if trackingType == TRACKING_TYPE_DECOR then
        addon:UpdateRecordTrackingStatus(id, isTracked)
    end
end)

addon:RegisterWoWEvent("TRACKABLE_INFO_UPDATE", function(trackingType, id)
    if trackingType == TRACKING_TYPE_DECOR then
        addon:UpdateRecordTrackingStatus(id)
    end
end)

local pendingSearchTimer = nil

function addon:RequestSearch()
    if pendingSearchTimer then return end
    if not self.catalogSearcher then return end

    pendingSearchTimer = C_Timer.NewTimer(0.05, function()
        pendingSearchTimer = nil
        if self.catalogSearcher then
            self:CountDebug("search", "debounced")
            self.catalogSearcher:RunSearch()
        end
    end)
end

function addon:CancelPendingSearch()
    if pendingSearchTimer then
        pendingSearchTimer:Cancel()
        pendingSearchTimer = nil
    end
end

function addon:IsSearchPending()
    local searcher = self.catalogSearcher
    return pendingSearchTimer ~= nil
        or (searcher and searcher:IsSearchInProgress())
        or false
end

function addon:RunSearchNow(reason)
    self:CancelPendingSearch()
    if self.catalogSearcher then
        self:CountDebug("search", reason or "unknown")
        self.catalogSearcher:RunSearch()
    end
end

function addon:SetSearcherVisible(isVisible)
    if self.catalogSearcher then
        self.catalogSearcher:SetAutoUpdateOnParamChanges(isVisible)
    end
end

local batchDepth = 0

function addon:WithSearcherBatchUpdate(reason, fn)
    batchDepth = batchDepth + 1
    if batchDepth == 1 then
        self:SetSearcherVisible(false)
    end

    local ok = xpcall(fn, CallErrorHandler)

    batchDepth = math.max(0, batchDepth - 1)
    if batchDepth == 0 then
        self:SetSearcherVisible(self.MainFrame and self.MainFrame:IsShown() or false)
        if ok then
            self:RunSearchNow(reason)
        end
    end
end

local storageUpdatePendingDuringLoad = false

addon:RegisterWoWEvent("HOUSING_STORAGE_ENTRY_UPDATED", function(entryVariantID)
    if not addon.dataLoaded then
        if addon.loadingInProgress then storageUpdatePendingDuringLoad = true end
        return
    end
    if not entryVariantID then return end

    local entryType = entryVariantID.entryType
    local recordID = entryVariantID.recordID
    if not HasValidCatalogRecordLookupArgs(entryType, recordID) then return end

    local record = addon.decorRecords[recordID]
    local isFallback = false

    if not record then
        record = addon.fallbackRecords[recordID]
        if not record then return end
        isFallback = true
    end

    local info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
    local wasStale = not isFallback and staleOwnershipRecords[recordID] == true
    if not isFallback then
        NoteOwnershipLookup(recordID, record, info, lookupError)
    elseif not info and not lookupError then
        info = GetHiddenDecorInfoByItem(recordID)
    end
    if not info then
        if lookupError then
            addon:Debug("Storage entry lookup failed, ownership kept: " .. tostring(recordID))
        end
        return
    end

    addon:Debug("Storage entry updated" .. (isFallback and " (fallback)" or "") .. ": " .. tostring(recordID))
    addon:CountDebug("ownership", "targeted")

    local wasCollected = record.isCollected
    RefreshRecordOwnership(record, info)
    local collectionStateChanged = (record.isCollected ~= wasCollected)

    if not isFallback then
        if addon.indexesBuilt and addon.indexes and addon.indexes.collected and collectionStateChanged then
            if record.isCollected then
                addon.indexes.collected[recordID] = true
            else
                addon.indexes.collected[recordID] = nil
            end
        end

        wipe(addon.countCache)
    end

    resyncRecordID = wasStale and recordID or nil
    addon:FireEvent("RECORD_OWNERSHIP_UPDATED", recordID, collectionStateChanged, "targeted")
    resyncRecordID = nil
    if collectionStateChanged and addon.MainFrame and addon.MainFrame:IsShown() then
        addon:RunSearchNow("ownership changed")
    end
end)

local storageUpdateTimer = nil
local storageUpdateGeneration = 0

local function RefreshHiddenRecord(recordID)
    local known = addon.fallbackRecords[recordID]
    addon.fallbackRecords[recordID] = nil
    local record = addon:ResolveRecord(recordID)
    if not record or raisedFallbackLookups[recordID] then
        addon.fallbackRecords[recordID] = known
    else
        record.itemID = record.itemID or known.itemID
    end
end

local function ProcessStorageUpdate(generation)
    storageUpdateTimer = nil
    if not addon.dataLoaded or generation ~= storageUpdateGeneration then return end
    addon:CountDebug("ownership", "bulk")

    ClearFallbackMisses(addon)
    addon.craftingIndexBuilt = false

    local records = addon.decorRecords
    local recordID = nil
    local hiddenIDs = {}
    for hiddenID in pairs(addon.fallbackRecords) do
        hiddenIDs[#hiddenIDs + 1] = hiddenID
    end
    local hiddenIndex = 0

    local function FinishStorageUpdate()
        if generation ~= storageUpdateGeneration or records ~= addon.decorRecords then return end

        addon:BuildCollectedIndex()

        ApplyOwnershipRecoveries()
        local staleCount = CountStaleOwnershipRecords()
        if staleCount > 0 then
            addon:Debug(string.format("Ownership lookups failed for %d decor records; collected count untrusted", staleCount))
        end

        addon.craftingIndexBuilt = false
        addon:BuildCraftingIndex()

        addon:FireEvent("RECORD_OWNERSHIP_UPDATED", nil, true, "bulk")

        if addon.MainFrame and addon.MainFrame:IsShown() then
            addon:Debug("Storage updated (visible), re-running search")
            addon:RunSearchNow("storage updated")
        else
            addon:Debug("Storage updated (hidden), deferring search")
            addon.needsFullRefresh = true
        end
    end

    local function ProcessBatch()
        if generation ~= storageUpdateGeneration or records ~= addon.decorRecords or not addon.dataLoaded then
            return
        end

        local processed = 0
        while processed < CATALOG_BUILD_BATCH_SIZE do
            local record
            if hiddenIndex == 0 then
                recordID, record = next(records, recordID)
            end
            if recordID ~= nil then
                local info, lookupError = GetCatalogEntryInfoByRecordID(record.entryType, record.recordID)
                NoteOwnershipLookup(recordID, record, info, lookupError, true)
                if info then
                    RefreshRecordOwnership(record, info)
                end
            else
                hiddenIndex = hiddenIndex + 1
                local hiddenID = hiddenIDs[hiddenIndex]
                if not hiddenID then
                    FinishStorageUpdate()
                    return
                end
                RefreshHiddenRecord(hiddenID)
            end
            processed = processed + 1
        end

        C_Timer.After(0, ProcessBatch)
    end

    ProcessBatch()
end

local function ScheduleStorageUpdate()
    storageUpdateGeneration = storageUpdateGeneration + 1
    local generation = storageUpdateGeneration
    if storageUpdateTimer then
        storageUpdateTimer:Cancel()
    end
    storageUpdateTimer = C_Timer.NewTimer(addon.CONSTANTS.TIMER.STORAGE_UPDATE_DEBOUNCE, function()
        ProcessStorageUpdate(generation)
    end)
end

addon:RegisterWoWEvent("HOUSING_STORAGE_UPDATED", function()
    if not addon.dataLoaded then
        if addon.loadingInProgress then storageUpdatePendingDuringLoad = true end
        return
    end
    ScheduleStorageUpdate()
end)

addon:RegisterInternalEvent("DATA_LOADED", function()
    if not storageUpdatePendingDuringLoad then return end
    storageUpdatePendingDuringLoad = false
    ScheduleStorageUpdate()
end)

function addon:ResetLoadState()
    RetireSearcher(self)
    storageUpdateGeneration = storageUpdateGeneration + 1
    storageUpdatePendingDuringLoad = false
    ResetRetryCycle(self)
    self.dataLoadFailed = false
    if self.searchTimeoutTimer then
        self.searchTimeoutTimer:Cancel()
        self.searchTimeoutTimer = nil
    end
    if self.retryTimer then
        self.retryTimer:Cancel()
        self.retryTimer = nil
    end
    if storageUpdateTimer then
        storageUpdateTimer:Cancel()
        storageUpdateTimer = nil
    end
    if self.CancelPendingSearch then
        self:CancelPendingSearch()
    end
    self.loadingInProgress = false
    self.initialBuildInProgress = false
    ResetFallbackRecords(self)
    self:Debug("Load state reset for retry")
end

addon:RegisterWoWEvent("HOUSING_SERVICES_AVAILABILITY_UPDATED", function()
    if addon.dataLoaded or not addon.dataLoadFailed then return end
    local serviceCheck = C_Housing and C_Housing.IsHousingServiceEnabled
    if serviceCheck and not serviceCheck() then return end
    addon:Debug("Housing service available again, restarting data load")
    addon:LoadData()
end)

addon:RegisterInternalEvent("CATEGORY_CACHE_INVALIDATED", function(categoryID)
    if addon.categoryCache and categoryID then
        addon.categoryCache[categoryID] = nil
        addon:Debug("Category cache invalidated: " .. tostring(categoryID))
    end
end)

addon:RegisterInternalEvent("SUBCATEGORY_CACHE_INVALIDATED", function(subcategoryID)
    if addon.subcategoryCache and subcategoryID then
        addon.subcategoryCache[subcategoryID] = nil
        addon:Debug("Subcategory cache invalidated: " .. tostring(subcategoryID))
    end
end)
