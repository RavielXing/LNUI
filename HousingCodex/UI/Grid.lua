local _, addon = ...

local CONSTS = addon.CONSTANTS
local GRID_OUTER_PAD = CONSTS.GRID_OUTER_PAD
local GRID_CELL_GAP = CONSTS.GRID_CELL_GAP
local DEFAULT_TILE_SIZE = CONSTS.DEFAULT_TILE_SIZE
local MIN_TILE_SIZE = CONSTS.MIN_TILE_SIZE
local MAX_TILE_SIZE = CONSTS.MAX_TILE_SIZE

local TOOLBAR_HEIGHT = 32

local SORT_OPTIONS = {
    { value = CONSTS.SORT_NATIVE_NEWEST },
    { value = CONSTS.SORT_NATIVE_ALPHA },
    { value = CONSTS.SORT_NATIVE_COLLECTED },
    { value = CONSTS.SORT_NATIVE_EXPANSION },
    { value = CONSTS.SORT_NATIVE_BUDGET },
    { value = CONSTS.SORT_CLIENT_SIZE },
    { value = CONSTS.SORT_CLIENT_QUANTITY },
    { value = CONSTS.SORT_CLIENT_PLACED },
}

local SORT_LABELS = {
    [CONSTS.SORT_NATIVE_NEWEST] = "SORT_NEWEST",
    [CONSTS.SORT_NATIVE_ALPHA] = "SORT_ALPHABETICAL",
    [CONSTS.SORT_NATIVE_COLLECTED] = "SORT_COLLECTED",
    [CONSTS.SORT_NATIVE_EXPANSION] = "SORT_EXPANSION",
    [CONSTS.SORT_NATIVE_BUDGET] = "SORT_BUDGET",
    [CONSTS.SORT_CLIENT_SIZE] = "SORT_SIZE",
    [CONSTS.SORT_CLIENT_QUANTITY] = "SORT_QUANTITY",
    [CONSTS.SORT_CLIENT_PLACED] = "SORT_PLACED",
}

local SORT_TOOLTIPS = {
    [CONSTS.SORT_NATIVE_NEWEST] = "SORT_NEWEST_TIP",
    [CONSTS.SORT_NATIVE_ALPHA] = "SORT_ALPHABETICAL_TIP",
    [CONSTS.SORT_NATIVE_COLLECTED] = "SORT_COLLECTED_TIP",
    [CONSTS.SORT_NATIVE_EXPANSION] = "SORT_EXPANSION_TIP",
    [CONSTS.SORT_NATIVE_BUDGET] = "SORT_BUDGET_TIP",
    [CONSTS.SORT_CLIENT_SIZE] = "SORT_SIZE_TIP",
    [CONSTS.SORT_CLIENT_QUANTITY] = "SORT_QUANTITY_TIP",
    [CONSTS.SORT_CLIENT_PLACED] = "SORT_PLACED_TIP",
}

local CLIENT_SORT_FIELDS = {
    [CONSTS.SORT_CLIENT_SIZE] = "size",
    [CONSTS.SORT_CLIENT_QUANTITY] = "totalOwned",
    [CONSTS.SORT_CLIENT_PLACED] = "numPlaced",
}

local CAMERA_MAINTAIN = CONSTS.CAMERA.MODIFICATION_MAINTAIN

local COLOR_BG_NORMAL = { 0.06, 0.06, 0.08, 1 }
local COLOR_BG_HOVER = { 0.1, 0.1, 0.12, 1 }
local COLOR_COLLECTED = { 0.2, 0.8, 0.2 }

addon.Grid = {}
local Grid = addon.Grid

Grid.scrollBox = nil
Grid.scrollBar = nil
Grid.dataProvider = nil
Grid.currentRecordIDs = {}
Grid.selectedRecordID = nil
Grid.tileSize = DEFAULT_TILE_SIZE
Grid.toolbar = nil
Grid.container = nil
Grid.sortDropdown = nil
Grid.emptyState = nil

Grid.toolbarLayout = nil
Grid.toolbarElements = {}

local function SetupTileFrame(tile, tileSize)
    addon:SetupTileFrame(tile, tileSize, function(t)
        t:SetBackdropColor(unpack(COLOR_BG_NORMAL))
        GameTooltip:Hide()
    end)
end

local function TileOnMouseDown(self, button)
    if button == "RightButton" then
        addon.ContextMenu:ShowForDecor(self, self.recordID)
        return
    end
    if button == "LeftButton" and IsShiftKeyDown() then
        addon:ToggleTracking(self.recordID)
        return
    end
    Grid:SelectRecord(self.recordID)
end

local function TileOnEnter(self)
    self:SetBackdropColor(unpack(COLOR_BG_HOVER))
    addon:StartTileIconZoom(self)
    local rec = addon:GetRecord(self.recordID)
    if not rec then return end

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(rec.name or addon.L["UNKNOWN"], 1, 1, 1)
    local sourceText = addon:WithDropPrice(rec.recordID, rec.sourceText)
    if sourceText and sourceText ~= "" then
        GameTooltip:AddLine(sourceText, 0.8, 0.8, 0.8, true)
    end
    if addon:IsPromoDecor(self.recordID) then
        GameTooltip:AddLine(addon.L["TOOLTIP_PROMO_DECOR"], 1.0, 0.6, 0.2)
    end
    if rec.totalOwned and rec.totalOwned > 0 then
        GameTooltip:AddLine(string.format(addon.L["DETAILS_OWNED"], rec.totalOwned), unpack(COLOR_COLLECTED))
    end
    if rec.numPlaced and rec.numPlaced > 0 then
        GameTooltip:AddLine(string.format(addon.L["DETAILS_PLACED"], rec.numPlaced), 0.4, 0.8, 0.4)
    end
    if rec.isTrackable then
        local isTracked = addon:IsRecordTracked(self.recordID)
        local hint = isTracked and addon.L["TOOLTIP_SHIFT_CLICK_UNTRACK"] or addon.L["TOOLTIP_SHIFT_CLICK_TRACK"]
        GameTooltip:AddLine(hint, 0.5, 0.5, 0.5)
    end
    GameTooltip:Show()
end

function Grid:CreateToolbar(parent)
    if self.toolbar then return self.toolbar end

    local toolbar = CreateFrame("Frame", nil, parent)
    toolbar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    toolbar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    toolbar:SetHeight(TOOLBAR_HEIGHT)
    self.toolbar = toolbar

    local bg = toolbar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)

    local L = addon.L

    local sortDropdown = self:CreateSortDropdown(toolbar)
    sortDropdown:SetPoint("RIGHT", toolbar, "RIGHT", -GRID_OUTER_PAD, 0)
    self.sortDropdown = sortDropdown

    local sortLabel = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    sortLabel:SetPoint("RIGHT", sortDropdown, "LEFT", -6, 0)
    sortLabel:SetText(L["SORT_BY_LABEL"])
    sortLabel:SetTextColor(0.8, 0.8, 0.8, 1)

    local filterDropdown = addon.FilterBar:CreateDropdown(toolbar)
    filterDropdown:SetPoint("RIGHT", sortLabel, "LEFT", -8, 0)

    local valueText = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    valueText:SetTextColor(1, 0.82, 0, 1)
    valueText:SetText(tostring(self.tileSize))
    self.tileSizeValueText = valueText

    local slider = CreateFrame("Slider", nil, toolbar, "MinimalSliderTemplate")
    slider:SetPoint("RIGHT", filterDropdown, "LEFT", -8, 0)
    slider:SetSize(75, 16)
    slider:SetMinMaxValues(MIN_TILE_SIZE, MAX_TILE_SIZE)
    slider:SetValueStep(8)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(self.tileSize)
    self.tileSizeSlider = slider

    valueText:SetPoint("RIGHT", slider, "LEFT", -6, 0)

    addon:AttachTileSizeSlider(slider, valueText, Grid)

    local label = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("RIGHT", valueText, "LEFT", -6, 0)
    label:SetText(L["SIZE_LABEL"])
    label:SetTextColor(0.8, 0.8, 0.8, 1)

    local searchBox = addon.SearchBox:Create(toolbar)
    searchBox:SetPoint("LEFT", toolbar, "LEFT", GRID_OUTER_PAD, 0)
    searchBox:SetPoint("RIGHT", label, "LEFT", -8, 0)

    self.toolbarElements = {
        sizeLabel = label,
        sizeValue = valueText,
        sizeSlider = slider,
        filterDropdown = filterDropdown,
        searchBox = searchBox,
        sortLabel = sortLabel,
    }

    toolbar:SetScript("OnSizeChanged", function(_, width)
        self:UpdateToolbarLayout(width)
    end)

    return toolbar
end

function Grid:UpdateToolbarLayout(toolbarWidth)
    local newLayout
    if toolbarWidth >= 450 then
        newLayout = "full"
    elseif toolbarWidth >= 350 then
        newLayout = "noSlider"
    elseif toolbarWidth >= 250 then
        newLayout = "noFilter"
    else
        newLayout = "minimal"
    end

    if self.toolbarLayout == newLayout then return end
    self.toolbarLayout = newLayout

    local elems = self.toolbarElements
    if not elems or not elems.sizeLabel then return end

    local showSlider = (newLayout == "full")
    local showFilter = (newLayout == "full" or newLayout == "noSlider")
    local showSearch = (newLayout ~= "minimal")

    elems.sizeLabel:SetShown(showSlider)
    elems.sizeValue:SetShown(showSlider)
    elems.sizeSlider:SetShown(showSlider)
    elems.filterDropdown:SetShown(showFilter)
    elems.searchBox:SetShown(showSearch)

    elems.searchBox:ClearAllPoints()
    if showSearch then
        elems.searchBox:SetPoint("LEFT", self.toolbar, "LEFT", GRID_OUTER_PAD, 0)
        if showSlider then
            elems.searchBox:SetPoint("RIGHT", elems.sizeLabel, "LEFT", -8, 0)
        elseif showFilter then
            elems.searchBox:SetPoint("RIGHT", elems.filterDropdown, "LEFT", -8, 0)
        else
            elems.searchBox:SetPoint("RIGHT", elems.sortLabel, "LEFT", -8, 0)
        end
    end

    addon:Debug("Toolbar layout: " .. newLayout .. " (width: " .. math.floor(toolbarWidth) .. ")")
end

local function GetSortLabel(sortType)
    local key = SORT_LABELS[sortType] or "SORT_NEWEST"
    return addon.L[key]
end

function Grid:CreateSortDropdown(parent)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetSize(100, 22)
    if dropdown.Text then
        dropdown.Text:ClearAllPoints()
        dropdown.Text:SetPoint("LEFT", 8, 1)
        dropdown.Text:SetPoint("RIGHT", -28, 1)
        dropdown.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
        addon:RegisterFontString(dropdown.Text, "GameFontNormalSmall")
    end

    dropdown:SetupMenu(function(dropdownFrame, rootDescription)
        for _, opt in ipairs(SORT_OPTIONS) do
            if addon:IsSortTypeSupported(opt.value) then
                local radio = rootDescription:CreateRadio(
                    GetSortLabel(opt.value),
                    function() return addon:GetSortType() == opt.value end,
                    function()
                        Grid:SetSortType(opt.value)
                    end,
                    opt.value
                )

                local tipKey = SORT_TOOLTIPS[opt.value]
                if tipKey then
                    radio:SetTooltip(function(tooltip, elementDescription)
                        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription))
                        GameTooltip_AddNormalLine(tooltip, addon.L[tipKey])
                    end)
                end
            end
        end
    end)

    self:UpdateSortDropdownText(dropdown)

    return dropdown
end

function Grid:SetSortType(sortType)
    if not addon.db or not addon.db.browser or not addon:IsSortTypeSupported(sortType) then return end

    addon.db.browser.sortType = sortType

    local isNative = sortType < CONSTS.CUSTOM_SORT_THRESHOLD

    if isNative then
        if addon:ApplyNativeSortType(addon.catalogSearcher, sortType) then
            addon:RequestSearch()
        end
    else
        self:ReapplyFilters()
    end

    self:UpdateSortDropdownText(self.sortDropdown)
    addon:Debug("Sort type set to: " .. tostring(sortType) .. " (native: " .. tostring(isNative) .. ")")
end

function Grid:UpdateSortDropdownText(dropdown)
    if not dropdown then return end

    dropdown:SetDefaultText(GetSortLabel(addon:GetSortType()))
end

local function UpdateTileOwnershipDisplay(tile, record)
    local showIndicators = addon.db and addon.db.settings and addon.db.settings.showCollectedIndicator
    if showIndicators and record and record.numPlaced and record.numPlaced > 0 then
        tile.placed:SetText(record.numPlaced)
        tile.placed:Show()
        tile.quantity:ClearAllPoints()
        tile.quantity:SetPoint("RIGHT", tile.placed, "LEFT", -5, 0)
    else
        tile.placed:Hide()
        tile.quantity:ClearAllPoints()
        tile.quantity:SetPoint("BOTTOMRIGHT", -4, 3)
    end
    if showIndicators and record and record.totalOwned and record.totalOwned > 0 then
        tile.quantity:SetText(record.totalOwned)
        tile.quantity:Show()
    else
        tile.quantity:Hide()
    end
end

function Grid:CreateScrollBox(parent, tileSize)
    local container = CreateFrame("Frame", nil, parent)
    container:SetPoint("TOPLEFT", self.toolbar, "BOTTOMLEFT", GRID_OUTER_PAD, 0)
    container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -GRID_OUTER_PAD - 20, GRID_OUTER_PAD)
    self.container = container

    local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT")
    scrollBox:SetPoint("BOTTOMRIGHT")
    self.scrollBox = scrollBox

    local scrollBar = CreateFrame("EventFrame", nil, parent, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", container, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", container, "BOTTOMRIGHT", 4, 0)
    self.scrollBar = scrollBar

    addon:AttachGridResizeHandler(container, self)

    local containerWidth = container:GetWidth()
    if containerWidth <= 0 then containerWidth = 800 end
    local columns = math.max(1, math.floor((containerWidth + GRID_CELL_GAP) / (tileSize + GRID_CELL_GAP)))
    local view = CreateScrollBoxListGridView(
        columns,
        1,
        GRID_OUTER_PAD,
        GRID_OUTER_PAD,
        GRID_OUTER_PAD,
        GRID_CELL_GAP,
        GRID_CELL_GAP
    )

    view:SetElementSize(tileSize, tileSize)
    view:SetStrideExtent(tileSize)

    view:SetElementResetter(function(tile)
        if tile.icon then
            tile.icon:SetTexture(nil)
            tile.icon:ResetTexCoord()
            tile.icon:Show()
        end
        if tile.modelScene then
            local actor = tile.modelScene:GetActorByTag("decor")
            if actor then
                actor:ClearModel()
            end
            tile.modelScene:Hide()
        end
        if tile.placed then tile.placed:Hide() end
        if tile.quantity then
            tile.quantity:ClearAllPoints()
            tile.quantity:SetPoint("BOTTOMRIGHT", -4, 3)
            tile.quantity:Hide()
        end
        if tile.wishlistStar then tile.wishlistStar:Hide() end
        addon:ResetTileIconZoom(tile)
        addon:StopStarTwinkle(tile)
        addon:SetTileSelected(tile, false)
        tile:SetBackdropColor(unpack(COLOR_BG_NORMAL))
        tile:SetScript("OnMouseDown", nil)
        tile:SetScript("OnEnter", nil)
        tile.recordID = nil
    end)

    view:SetElementInitializer("BackdropTemplate", function(tile, elementData)
        if not tile.icon then
            SetupTileFrame(tile, self.tileSize)
        else
            tile:SetSize(self.tileSize, self.tileSize)
        end

        local recordID = elementData.recordID
        local record = addon:GetRecord(recordID)
        tile.recordID = recordID

        addon:SetupTileDisplay(tile, record, CAMERA_MAINTAIN)

        UpdateTileOwnershipDisplay(tile, record)

        if tile.wishlistStar then
            tile.wishlistStar:SetShown(addon:IsWishlisted(recordID))
        end

        if tile.promoBadge then
            tile.promoBadge:SetShown(addon:IsPromoDecor(recordID))
        end

        addon:SetTileSelected(tile, recordID ~= nil and Grid.selectedRecordID == recordID)

        tile:SetScript("OnMouseDown", TileOnMouseDown)
        tile:SetScript("OnEnter", TileOnEnter)
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
    self.view = view

    self.dataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.dataProvider)

    addon:Debug("Grid created with " .. columns .. " columns, tile size " .. tileSize)
end

local function RunDecorSearch(reason)
    if addon.catalogSearcher then
        addon:RunSearchNow(reason)
    else
        Grid:SetData(addon:GetAllRecordIDs())
    end
end

function Grid:Create(parent)
    if self.toolbar and self.scrollBox then return end

    local savedSize = addon.db and addon.db.browser and addon.db.browser.tileSize
    local isValidSize = savedSize and savedSize >= MIN_TILE_SIZE and savedSize <= MAX_TILE_SIZE
    self.tileSize = isValidSize and savedSize or DEFAULT_TILE_SIZE

    self:CreateToolbar(parent)
    self:CreateScrollBox(parent, self.tileSize)
    self:CreateEmptyState(parent)

    addon:ApplyNativeSortType(addon.catalogSearcher, addon:GetSortType())

    addon:Debug("Grid created with tile size: " .. self.tileSize)

    if addon.dataLoaded and addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        RunDecorSearch("Grid:Create initial")
    end
end

function Grid:UpdateResultCount()
    if addon.Categories then
        addon.Categories:UpdateResultCount(#self.currentRecordIDs, self.candidateCount)
    end
end

function Grid:CreateEmptyState(parent)
    local frame = CreateFrame("Frame", nil, self.container)
    frame:SetAllPoints(self.container)
    frame:SetFrameLevel(self.container:GetFrameLevel() + 5)
    frame:Hide()
    self.emptyState = frame

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 0.9)

    local msg = addon:CreateFontString(frame, "OVERLAY", "GameFontNormalLarge")
    msg:SetPoint("CENTER", frame, "CENTER", 0, 20)
    msg:SetText(addon.L["EMPTY_STATE_MESSAGE"])
    msg:SetTextColor(0.6, 0.6, 0.6, 1)

    local btn = addon:CreateActionButton(frame, addon.L["RESET_FILTERS"], function()
        addon.Filters:ResetAllFilters()
    end)
    btn:SetFixedSize(120, 26)
    btn:SetPoint("TOP", msg, "BOTTOM", 0, -16)
end

function Grid:UpdateEmptyState()
    if not self.emptyState then return end

    local count = #self.currentRecordIDs
    local showEmpty = count == 0 and addon.dataLoaded
    self.emptyState:SetShown(showEmpty)

    if self.scrollBox then
        self.scrollBox:SetShown(not showEmpty)
    end
    if self.scrollBar then
        self.scrollBar:SetShown(not showEmpty)
    end
end

function Grid:SetTileSize(newSize)
    newSize = math.max(MIN_TILE_SIZE, math.min(MAX_TILE_SIZE, newSize))
    if newSize == self.tileSize then return end

    self.tileSize = newSize

    if addon.db and addon.db.browser then
        addon.db.browser.tileSize = newSize
    end

    addon:ApplyTileSizeToView(self)
end

Grid.unfilteredRecordIDs = {}

local function PassesAllPostSearchFilters(recordID, record)
    return record
        and addon:ShouldDisplayDecor(recordID, record)
        and addon.Filters:PassesTrackableFilter(record)
        and addon.Filters:PassesWishlistFilter(record)
        and addon.Filters:PassesPlacedFilter(record)
        and addon.Filters:PassesPromoFilter(record)
        and addon.Filters:PassesCurrencyFilter(record)
        and addon.Filters:PassesAddedPatchFilter(record)
end

function Grid:ApplyPostSearchFilters(recordIDs)
    local filtered = {}
    for _, recordID in ipairs(recordIDs) do
        local record = addon:GetRecord(recordID)
        if PassesAllPostSearchFilters(recordID, record) then
            table.insert(filtered, recordID)
        end
    end
    return filtered
end

local function SortByField(recordIDs, fieldName)
    local valueByID = {}
    for _, recordID in ipairs(recordIDs) do
        local rec = addon:GetRecord(recordID)
        valueByID[recordID] = rec and rec[fieldName] or 0
    end

    table.sort(recordIDs, function(a, b)
        return valueByID[a] > valueByID[b]
    end)
end

function Grid:ApplyClientSideSort(recordIDs, sortType)
    if not recordIDs or #recordIDs == 0 then return recordIDs end

    local fieldName = CLIENT_SORT_FIELDS[sortType]
    if fieldName then
        SortByField(recordIDs, fieldName)
    end

    return recordIDs
end

local function MergeCandidates(candidates, source, include, sourceIsMap)
    local seen, merged = {}, {}
    for _, id in ipairs(candidates) do
        seen[id] = true
        merged[#merged + 1] = id
    end

    local function AddUnseen(id, value)
        if not seen[id] and (not include or include(id, value)) then
            seen[id] = true
            merged[#merged + 1] = id
        end
    end

    if sourceIsMap then
        for id, value in pairs(source) do AddUnseen(id, value) end
    else
        for _, id in ipairs(source or {}) do AddUnseen(id, id) end
    end
    return merged
end

local function PassesCachedRecordFilters(recordID)
    local record = addon:GetRecord(recordID)
    return record and addon.Filters:PassesSearcherFilters(record)
end

function Grid:SetData(recordIDs)
    if not self.scrollBox or not self.dataProvider then return end

    self.unfilteredRecordIDs = recordIDs or {}

    local candidates = self.unfilteredRecordIDs
    local searchText = addon:NormalizeSearchText(addon.SearchBox and addon.SearchBox:GetText() or "")
    if addon.Filters.showPromoOnly and addon.PromotionalDecorIds and searchText == ""
       and addon.Filters:AreAdvancedFiltersAtDefault() then
        candidates = MergeCandidates(candidates, addon.PromotionalDecorIds, PassesCachedRecordFilters, true)
    end

    local talebound = addon.DropSourceData and addon.DropSourceData.talebound
    if searchText == "" and talebound then
        for _, source in ipairs(talebound) do
            if addon.Filters:IsCurrencyFilterSelected(source.currencyName)
               and addon.Filters:AreAdvancedFiltersAtDefault() then
                candidates = MergeCandidates(candidates, source.decorIds, PassesCachedRecordFilters)
            end
        end
    end

    if addon.Filters:HasActiveAddedPatchFilter() and searchText == ""
       and addon.Filters:AreAdvancedFiltersAtDefault(true) then
        if addon.Filters:HasSelectedAddedPatch() and addon.DecorAddedPatchByRecordID then
            candidates = MergeCandidates(candidates, addon.DecorAddedPatchByRecordID, function(patchId, patch)
                if not addon.Filters:IsAddedPatchSelected(patch) then return false end
                local record = addon:ResolveRecord(patchId)
                return record and addon.Filters:PassesSearcherFilters(record)
            end, true)
        end
        if addon.Filters:IsNoAddedPatchSelected() then
            candidates = MergeCandidates(candidates, addon:GetAllRecordIDs(), function(recordID)
                local record = addon:GetRecord(recordID)
                return record and (not record.addedPatch or record.addedPatch == "")
                    and addon.Filters:PassesSearcherFilters(record)
            end)
        end
    end
    self.candidateCount = #candidates

    local sortType = addon:GetSortType()
    local needsSort = sortType >= CONSTS.CUSTOM_SORT_THRESHOLD

    local filteredIDs, elements

    if needsSort then
        filteredIDs = self:ApplyPostSearchFilters(candidates)
        filteredIDs = self:ApplyClientSideSort(filteredIDs, sortType)
        elements = {}
        for _, recordID in ipairs(filteredIDs) do
            elements[#elements + 1] = { recordID = recordID }
        end
    else
        filteredIDs = {}
        elements = {}
        for _, recordID in ipairs(candidates) do
            local record = addon:GetRecord(recordID)
            if PassesAllPostSearchFilters(recordID, record) then
                filteredIDs[#filteredIDs + 1] = recordID
                elements[#elements + 1] = { recordID = recordID }
            end
        end
    end

    self.currentRecordIDs = filteredIDs

    self.dataProvider:Flush()
    if #elements > 0 then
        self.dataProvider:InsertTable(elements)
    end

    self:UpdateResultCount()
    self:UpdateEmptyState()

    addon:Debug("Grid populated with " .. #filteredIDs .. " items (from " .. #candidates .. " candidates)")
end

function Grid:ReapplyFilters()
    self:SetData(self.unfilteredRecordIDs or {})
end

function Grid:SelectRecord(recordID)
    self.selectedRecordID = recordID

    if self.scrollBox and self.view then
        self.scrollBox:ForEachFrame(function(tile)
            if not tile.recordID then return end
            addon:SetTileSelected(tile, tile.recordID == recordID)
        end)
    end

    addon:FireEvent("RECORD_SELECTED", recordID)
    addon:Debug("Selected record: " .. tostring(recordID))
end

function Grid:ClearSelection()
    if not self.selectedRecordID then return end

    local prevSelected = self.selectedRecordID
    self.selectedRecordID = nil

    if self.scrollBox and self.view then
        self.scrollBox:ForEachFrame(function(tile)
            if tile.recordID == prevSelected then
                addon:SetTileSelected(tile, false)
            end
        end)
    end

    addon:FireEvent("RECORD_SELECTED", nil)
end

function Grid:Refresh()
    if self.scrollBox and self.view then
        self.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
    end
end

Grid.refreshDebounceTimer = nil

function Grid:DebouncedRefresh()
    if self.refreshDebounceTimer then return end

    self.refreshDebounceTimer = C_Timer.NewTimer(0.05, function()
        self.refreshDebounceTimer = nil
        addon:CountDebug("rebuild", "Grid")
        self:Refresh()
    end)
end

function Grid:Show()
    if self.toolbar then self.toolbar:Show() end
    if self.container then self.container:Show() end
    if self.scrollBar then self.scrollBar:Show() end
    self:UpdateEmptyState()
end

function Grid:Hide()
    GameTooltip:Hide()
    if self.toolbar then self.toolbar:Hide() end
    if self.container then self.container:Hide() end
    if self.scrollBar then self.scrollBar:Hide() end
    if self.emptyState then self.emptyState:Hide() end

    self:CancelTimers()
end

function Grid:CancelTimers()
    if self.tileSizeSlider and self.tileSizeSlider.debounceTimer then
        self.tileSizeSlider.debounceTimer:Cancel()
        self.tileSizeSlider.debounceTimer = nil
    end
    if self.refreshDebounceTimer then
        self.refreshDebounceTimer:Cancel()
        self.refreshDebounceTimer = nil
    end
    if self.resizeTimer then
        self.resizeTimer:Cancel()
        self.resizeTimer = nil
    end
end

addon:RegisterInternalEvent("DATA_LOADED", function(recordCount)
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        RunDecorSearch("DATA_LOADED")
    end
end)

local function GetSearchText()
    return addon:NormalizeSearchText(addon.SearchBox and addon.SearchBox:GetText() or "")
end

local function AddClientMatches(recordIDs, searchText)
    if not addon.indexesBuilt or not addon.Filters:AreAdvancedFiltersAtDefault(true) then return nil end
    if string.find(" " .. searchText, "%s%-%S") then return nil end
    if string.find(searchText, "|", 1, true) then return nil end

    local clientIDs
    if addon:IsPatchVersionQuery(searchText) then
        clientIDs = addon:SearchByText(searchText)
    else
        local minCharacters = string.find(searchText, "[\224-\244]") and 2 or 3
        if #addon.SplitUTF8Chars(searchText) < minCharacters then return nil end
        if not addon.byWordIndexBuilt then
            addon:BuildWordIndex()
        end
        clientIDs = addon:SearchByText(searchText)
        addon:RetryVendorNames()
    end
    return MergeCandidates(recordIDs, addon.Filters:FilterBySearcherRules(clientIDs))
end

local shownSearch = nil

addon:RegisterInternalEvent("SEARCH_RESULTS_UPDATED", function(recordIDs)
    if not addon.MainFrame or not addon.MainFrame:IsShown() then
        addon.needsGridRefresh = true
        return
    end
    if not addon.Tabs or addon.Tabs:GetCurrentTab() ~= "DECOR" then return end
    addon.needsGridRefresh = false

    Grid:ClearSelection()

    local searchText = GetSearchText()
    shownSearch = { recordIDs = recordIDs, text = searchText, generation = addon.searcherGeneration }
    Grid:SetData(AddClientMatches(recordIDs, searchText) or recordIDs)
end)

local function HasSameRecords(listA, listB)
    if #listA ~= #listB then return false end
    local inA = {}
    for _, recordID in ipairs(listA) do inA[recordID] = true end
    for _, recordID in ipairs(listB) do
        if not inA[recordID] then return false end
    end
    return true
end

local function AddLateNameMatches()
    if not shownSearch then return end
    if not addon.Tabs or addon.Tabs:GetCurrentTab() ~= "DECOR" then return end
    if addon:IsSearchPending() or shownSearch.text ~= GetSearchText()
        or shownSearch.generation ~= addon.searcherGeneration then
        return
    end
    local recordIDs = AddClientMatches(shownSearch.recordIDs, shownSearch.text)
    if not recordIDs or HasSameRecords(recordIDs, Grid.unfilteredRecordIDs) then return end

    local scrollOffset = Grid.scrollBox and Grid.scrollBox:GetDerivedScrollOffset() or 0
    Grid:SetData(recordIDs)
    if scrollOffset > 0 then
        Grid.scrollBox:ScrollToOffset(scrollOffset, ScrollBoxConstants.NoScrollInterpolation)
    end
    if Grid.selectedRecordID and not tContains(Grid.currentRecordIDs, Grid.selectedRecordID) then
        Grid:ClearSelection()
    end
end

addon:RegisterInternalEvent(addon.Events.FACTION_STANDING_CHANGED, function(namesChanged)
    if namesChanged then AddLateNameMatches() end
end)
addon:RegisterInternalEvent(addon.Events.VENDOR_NAMES_LOADED, AddLateNameMatches)

addon:RegisterInternalEvent("TAB_CHANGED", function(tabKey)
    if tabKey == "DECOR" then
        Grid:Show()
        if addon.dataLoaded then
            RunDecorSearch("TAB_CHANGED")
        end
    else
        Grid:Hide()
    end
end)

addon:RegisterInternalEvent("FILTER_CHANGED", function()
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        Grid:ClearSelection()
        Grid:ReapplyFilters()
    end
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function()
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        Grid:ClearSelection()
        Grid:ReapplyFilters()
    else
        addon.needsGridRefresh = true
    end
end)

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged, updateKind)
    if not addon.MainFrame or not addon.MainFrame:IsShown() then
        addon.needsGridRefresh = true
        return
    end
    if not addon.Tabs or addon.Tabs:GetCurrentTab() ~= "DECOR" then return end

    if updateKind == "targeted" then
        if collectionStateChanged then
            return
        end
        if Grid.scrollBox and Grid.view and recordID then
            Grid.scrollBox:ForEachFrame(function(tile)
                if not tile.recordID then return end
                if tile.recordID == recordID then
                    local record = addon:GetRecord(recordID)
                    if record then
                        UpdateTileOwnershipDisplay(tile, record)
                    end
                end
            end)
        end
    else
        Grid:DebouncedRefresh()
    end
end)

addon:RegisterInternalEvent("WISHLIST_CHANGED", function(recordID, isWishlisted)
    if Grid.scrollBox and Grid.view then
        Grid.scrollBox:ForEachFrame(function(tile)
            if tile.recordID == recordID and tile.wishlistStar then
                tile.wishlistStar:SetShown(isWishlisted)
                if isWishlisted then
                    addon:PlayStarTwinkle(tile.wishlistStar, tile)
                end
            end
        end)
    end

    if addon.Filters and addon.Filters.showWishlistOnly and addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        Grid:ReapplyFilters()
    end
end)

addon.MainFrame:RegisterContentAreaInitializer("Grid", "DECOR", function(contentArea)
    Grid:Create(contentArea)
end)
