local _, addon = ...

addon.TabBaseMixin = {}
local TabBaseMixin = addon.TabBaseMixin

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS

function TabBaseMixin:CreateItemSearchMatchIndicator(row)
    local style = CONSTS.ITEM_SEARCH_MATCH
    local indicator = row:CreateTexture(nil, "OVERLAY")
    indicator:SetAtlas(style.ATLAS)
    indicator:SetSize(style.SIZE, style.SIZE)
    indicator:SetPoint("LEFT", row, "LEFT", 4, 0)
    indicator:SetVertexColor(unpack(style.COLOR))
    indicator:Hide()
    row.searchMatchIndicator = indicator
end

function TabBaseMixin:UpdateWishlistStar(frame, isWishlisted)
    if not frame or not frame.wishlistStar or not frame.label then return end
    addon:StopStarTwinkle(frame)
    frame.wishlistStar:SetShown(isWishlisted)
    if isWishlisted then
        frame.wishlistStar:ClearAllPoints()
        frame.wishlistStar:SetPoint("LEFT", frame.label, "LEFT", frame.label:GetStringWidth() + 4, 0)
    end
end

function TabBaseMixin:GetProgressColor(percent, useAltDim)
    if percent == 100 then
        return COLORS.PROGRESS_COMPLETE
    elseif percent >= 91 then
        return COLORS.PROGRESS_NEAR_COMPLETE
    elseif percent >= 66 then
        return COLORS.GOLD
    elseif percent >= 34 then
        return COLORS.PROGRESS_MID
    else
        return useAltDim and COLORS.PROGRESS_LOW_DIM or COLORS.TEXT_TERTIARY
    end
end

function TabBaseMixin:CreateHierarchyPanel(parent, config)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", self.toolbar, "BOTTOMLEFT", -CONSTS.SIDEBAR_WIDTH, 0)
    panel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", -CONSTS.SIDEBAR_WIDTH, 0)
    panel:SetWidth(config.width or CONSTS.HIERARCHY_PANEL_WIDTH)
    self[config.panelKey] = panel

    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.04, 0.06, 0.98)

    local border = panel:CreateTexture(nil, "ARTWORK")
    border:SetWidth(1)
    border:SetPoint("TOPRIGHT", 0, 0)
    border:SetPoint("BOTTOMRIGHT", 0, 0)
    border:SetColorTexture(0.2, 0.2, 0.25, 1)

    local pad = CONSTS.HIERARCHY_PADDING
    local scrollContainer = CreateFrame("Frame", nil, panel)
    scrollContainer:SetPoint("TOPLEFT", pad, -pad)
    scrollContainer:SetPoint("BOTTOMRIGHT", -pad, pad)

    local scrollBox = CreateFrame("Frame", nil, scrollContainer, "WowScrollBoxList")
    scrollBox:SetAllPoints()
    self[config.scrollBoxKey] = scrollBox

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(config.elementExtent or CONSTS.HIERARCHY_HEADER_HEIGHT)
    view:SetPadding(0, 0, 0, 0, 4)
    view:SetElementInitializer("Button", config.setupFn)

    scrollBox:Init(view)
    self[config.dataProviderKey] = CreateDataProvider()
    scrollBox:SetDataProvider(self[config.dataProviderKey])

    return panel
end

function TabBaseMixin:ApplySelectionButtonState(frame, isSelected)
    if isSelected then
        frame.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER))
        frame.selectionBorder:Show()
        frame.label:SetTextColor(unpack(COLORS.GOLD))
    else
        frame.bg:SetColorTexture(unpack(COLORS.PANEL_NORMAL))
        frame.selectionBorder:Hide()
        frame.label:SetTextColor(unpack(COLORS.TEXT_SECONDARY))
    end
end

function TabBaseMixin:UpdateHierarchySelection(scrollBox, keyField, prevKey, newKey, getSelectedKey)
    if not scrollBox then return end

    local prevFrame, newFrame
    scrollBox:ForEachFrame(function(frame)
        local key = frame[keyField]
        if key ~= nil then
            self:ApplySelectionButtonState(frame, key == newKey)
            if key == newKey then newFrame = frame end
            if key == prevKey then prevFrame = frame end
        end
    end)

    if prevKey == nil or prevKey == newKey or not prevFrame or not newFrame then return end

    local target = newFrame:GetParent()
    if not target then return end
    local targetTop = target:GetTop()
    local prevTop, prevBottom = prevFrame:GetTop(), prevFrame:GetBottom()
    local newTop, newBottom = newFrame:GetTop(), newFrame:GetBottom()
    if not (addon:IsUsableUINumber(targetTop) and addon:IsUsableUINumber(prevTop)
        and addon:IsUsableUINumber(prevBottom) and addon:IsUsableUINumber(newTop)
        and addon:IsUsableUINumber(newBottom)) then
        return
    end

    if newFrame.selectionBorder then
        newFrame.selectionBorder:Hide()
    end

    addon:PlaySelectionBarStretch(target, 0,
        targetTop - prevTop, prevTop - prevBottom,
        targetTop - newTop, newTop - newBottom,
        function()
            local current = getSelectedKey()
            scrollBox:ForEachFrame(function(frame)
                if frame[keyField] ~= nil then
                    self:ApplySelectionButtonState(frame, frame[keyField] == current)
                end
            end)
        end)
end

function TabBaseMixin:CreateStandardToolbar(parent, config)
    local L = addon.L

    local toolbar = CreateFrame("Frame", nil, parent)
    toolbar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    toolbar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    toolbar:SetHeight(CONSTS.HEADER_HEIGHT)
    toolbar:SetClipsChildren(true)
    self.toolbar = toolbar

    local bg = toolbar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)

    local searchBox = addon:CreateSearchBox(toolbar)
    searchBox:SetPoint("LEFT", toolbar, "LEFT", CONSTS.GRID_OUTER_PAD + 40, 0)
    searchBox:SetWidth(250)
    searchBox.Instructions:SetText(L[config.searchPlaceholderKey])
    self.searchBox = searchBox

    self:WireSearchBox(searchBox)

    local filterContainer = CreateFrame("Frame", nil, toolbar)
    filterContainer:SetPoint("LEFT", searchBox, "RIGHT", 16, 0)
    filterContainer:SetHeight(22)
    self.filterContainer = filterContainer

    local prefix = config.filterPrefix
    local filters = {
        { key = "all", label = L[prefix .. "_FILTER_ALL"] },
        { key = "incomplete", label = L[prefix .. "_FILTER_INCOMPLETE"] },
        { key = "complete", label = L[prefix .. "_FILTER_COMPLETE"] },
    }

    local xOffset = 0
    for _, filterInfo in ipairs(filters) do
        local btn = addon:CreateActionButton(filterContainer, filterInfo.label, function()
            self:SetCompletionFilter(filterInfo.key)
        end)
        btn:SetPoint("LEFT", filterContainer, "LEFT", xOffset, 0)
        btn.filterKey = filterInfo.key
        self.filterButtons[filterInfo.key] = btn
        xOffset = xOffset + btn:GetWidth() + 4
    end

    filterContainer:SetWidth(xOffset - 4)
    self.filterButtons.all:SetActive(true)

    toolbar:SetScript("OnSizeChanged", function(_, width)
        self:UpdateToolbarLayout(width)
    end)
end

function TabBaseMixin:UpdateToolbarLayout(toolbarWidth)
    local newLayout = addon:UpdateSimpleToolbarLayout(
        self.toolbarLayout, toolbarWidth, self.searchBox, self.filterContainer
    )
    if newLayout then
        self.toolbarLayout = newLayout
        addon:Debug((self.tabName or "Tab") .. " toolbar layout: " .. newLayout .. " (width: " .. math.floor(toolbarWidth) .. ")")
    end
end

function TabBaseMixin:WireSearchBox(searchBox)
    local searchDebounceTimer
    searchBox:HookScript("OnTextChanged", function(box, userInput)
        if userInput then
            if searchDebounceTimer then searchDebounceTimer:Cancel() end
            local text = box:GetText()
            searchDebounceTimer = C_Timer.NewTimer(CONSTS.TIMER.INPUT_DEBOUNCE, function()
                searchDebounceTimer = nil
                if self:IsShown() then
                    self:OnSearchTextChanged(text)
                end
            end)
        end
    end)

    if searchBox.clearButton then
        searchBox.clearButton:HookScript("OnClick", function()
            if searchDebounceTimer then searchDebounceTimer:Cancel(); searchDebounceTimer = nil end
            self:OnSearchTextChanged("")
        end)
    end

    searchBox:SetScript("OnEnterPressed", function(box) box:ClearFocus() end)
    searchBox:SetScript("OnEscapePressed", function(box) box:ClearFocus() end)
end

function TabBaseMixin:RegisterOwnershipRefresh(refreshFn)
    local ownershipRefreshTimer = nil
    self.ownershipRefreshFn = refreshFn

    addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged, updateKind)
        if collectionStateChanged == false then return end
        if not self:IsShown() then self.ownershipDirty = true; return end

        if updateKind == "targeted" then
            if ownershipRefreshTimer then ownershipRefreshTimer:Cancel() end
            ownershipRefreshTimer = C_Timer.NewTimer(CONSTS.TIMER.OWNERSHIP_REFRESH_DEBOUNCE, function()
                ownershipRefreshTimer = nil
                if self:IsShown() then
                    refreshFn()
                end
            end)
        else
            if ownershipRefreshTimer then
                ownershipRefreshTimer:Cancel()
                ownershipRefreshTimer = nil
            end
            refreshFn()
        end
    end)
end

function TabBaseMixin:RegisterTabVisibility(tabKey)
    addon:RegisterInternalEvent("TAB_CHANGED", function(activeKey)
        if activeKey == tabKey then
            local refreshAfterShow = self.ownershipDirty and self.ownershipRefreshFn
            if refreshAfterShow then
                self.ownershipDirty = nil
                self.ownershipRefreshedThisShow = true
            end
            self:Show()
            if refreshAfterShow then
                refreshAfterShow()
            end
        else
            self:Hide()
        end
    end)
end

function TabBaseMixin:SuppressPreviewWhileEmpty(hasRestorable)
    if hasRestorable then
        self.selectionPreviewSuppressed = true
    end
    addon:FireEvent("RECORD_SELECTED", nil)
end

function TabBaseMixin:RestoreSuppressedPreview(hasElements, recordID)
    if not self.selectionPreviewSuppressed or not hasElements then return end
    self.selectionPreviewSuppressed = nil

    if recordID then
        addon:FireEvent("RECORD_SELECTED", recordID)
    end
end

function TabBaseMixin:SetSearchGroups(searchText, elements, keyField, includeAllGroups)
    self.searchGroups = nil
    self.groupSearchText = searchText
    if searchText == "" and not includeAllGroups then return end
    local keys = {}
    for i, element in ipairs(elements) do
        keys[i] = element[keyField]
    end
    self.searchGroups = keys
end

function TabBaseMixin:SearchResultLabel(groupName, name)
    if not groupName then return name end
    return groupName .. "  —  " .. name
end

function TabBaseMixin:JumpToSearchGroup(scrollBox, key)
    local provider = scrollBox and scrollBox:GetDataProvider()
    if not self.searchGroups or not provider then return end
    local function inGroup(row)
        return (row.searchGroupKey or row.sourceCategory) == key
    end
    local result = provider:FindElementDataByPredicate(function(row)
        return inGroup(row) and not row.isZoneHeader and not row.isZone
    end)
    if not result then return end
    scrollBox:ScrollToElementDataByPredicate(inGroup, ScrollBoxConstants.AlignBegin, nil,
        ScrollBoxConstants.NoScrollInterpolation)
    self.selectionPreviewSuppressed = nil
    return result
end

function TabBaseMixin:FirstSearchDecor(decorIds, matchesName)
    for _, decorId in ipairs(decorIds) do
        if matchesName(decorId, self.groupSearchText) then return decorId end
    end
    return decorIds[1]
end

local SOURCE_ROW_BASE_HEIGHT = CONSTS.SOURCE_ROW_BASE_HEIGHT
local DECOR_ROW_HEIGHT = CONSTS.DECOR_ROW_HEIGHT
local DECOR_ICON_SIZE = 22
local CATEGORY_ICON_SIZE = 20
local ICON_CROP_COORDS = CONSTS.ICON_CROP_COORDS
local VALID_FILTERS = { all = true, incomplete = true, complete = true }

function TabBaseMixin:GetDB()
    return addon.db and addon.db.browser and addon.db.browser[self.cfg.dbKey]
end

function TabBaseMixin:Create(parent)
    if self.frame then return end

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame:Hide()
    self.frame = frame

    self:CreateToolbar(frame)
    self:CreateCategoryPanel(frame)
    self:CreateSourcePanel(frame)
    self:CreateEmptyStates()

    addon:Debug(self.cfg.tabDebugLabel)
end

function TabBaseMixin:Show()
    if not self.frame then return end

    local skipRefresh = self.ownershipRefreshedThisShow
    self.ownershipRefreshedThisShow = nil

    local flag = self.cfg.indexBuiltFlag
    if not addon[flag] then
        addon[self.cfg.buildIndexFn](addon)
    end

    self.frame:Show()

    if self.pendingNavigation then
        self.pendingNavigation = nil
        return
    end

    local saved = self:GetDB()
    if saved then
        self.selectedCategory = saved.selectedCategory
        self:SetCompletionFilter(saved.completionFilter or "all", skipRefresh)
    end

    self:UpdateEmptyStates()
end

function TabBaseMixin:Hide()
    if self.frame then
        self.frame:Hide()
    end
end

function TabBaseMixin:IsShown()
    return self.frame and self.frame:IsShown()
end

function TabBaseMixin:CreateToolbar(parent)
    self:CreateStandardToolbar(parent, {
        searchPlaceholderKey = self.cfg.searchPlaceholderKey,
        filterPrefix = self.cfg.filterPrefix,
    })
end

function TabBaseMixin:SetCompletionFilter(filterKey, skipRefresh)
    if not VALID_FILTERS[filterKey] then filterKey = "all" end
    for key, btn in pairs(self.filterButtons) do
        btn:SetActive(key == filterKey)
    end
    local db = self:GetDB()
    if db then db.completionFilter = filterKey end
    if not skipRefresh then
        self:RefreshDisplay()
    end
end

function TabBaseMixin:GetCompletionFilter()
    local db = self:GetDB()
    return db and db.completionFilter or "all"
end

function TabBaseMixin:NavigateFromProgress(category, filter)
    if self.searchBox then
        self.searchBox:SetText("")
    end
    self:SetCompletionFilter(filter or "all", true)
    if not self:BuildCategoryDisplay() then
        self:BuildSourceDisplay()
    end
    if category then
        self:SelectCategory(category)
    end
end

function TabBaseMixin:OnSearchTextChanged(_)
    self:RefreshDisplay()
end

function TabBaseMixin:CreateCategoryPanel(parent)
    self:CreateHierarchyPanel(parent, {
        panelKey        = "categoryPanel",
        scrollBoxKey    = "categoryScrollBox",
        dataProviderKey = "categoryDataProvider",
        elementExtent   = CONSTS.HIERARCHY_HEADER_HEIGHT,
        setupFn         = function(frame, elementData)
            self:SetupCategoryButton(frame, elementData)
        end,
    })
end

function TabBaseMixin:SetupCategoryButton(frame, elementData)
    local L = addon.L

    if not frame.bg then
        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        frame.bg = bg

        local border = frame:CreateTexture(nil, "ARTWORK")
        border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
        border:SetPoint("TOPLEFT", 0, 0)
        border:SetPoint("BOTTOMLEFT", 0, 0)
        border:SetColorTexture(unpack(COLORS.GOLD))
        border:Hide()
        frame.selectionBorder = border

        local catIcon = frame:CreateTexture(nil, "ARTWORK")
        catIcon:SetSize(CATEGORY_ICON_SIZE, CATEGORY_ICON_SIZE)
        catIcon:SetPoint("LEFT", 8, 0)
        frame.catIcon = catIcon

        local pct = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
        pct:SetPoint("RIGHT", -8, 0)
        pct:SetJustifyH("RIGHT")
        frame.percentLabel = pct

        local label = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
        label:SetPoint("LEFT", catIcon, "RIGHT", 6, 0)
        label:SetPoint("RIGHT", pct, "LEFT", -4, 0)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(false)
        frame.label = label

        frame:EnableMouse(true)
        frame:SetScript("OnClick", function(f)
            if self.searchGroups then
                self:SelectSearchSource(f.category)
            else
                self:SelectCategory(f.category)
            end
        end)
        frame:SetScript("OnEnter", function(f)
            if self.selectedCategory ~= f.category then
                f.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER))
            end
        end)
        frame:SetScript("OnLeave", function(f)
            self:ApplySelectionButtonState(f, self.selectedCategory == f.category)
        end)
    end

    frame.category = elementData.category

    local isSelected = self.selectedCategory == elementData.category
    self:ApplySelectionButtonState(frame, isSelected)

    local catInfo = self.cfg.getCategoryInfo(elementData.category)
    if catInfo then
        if catInfo.atlas then
            frame.catIcon:SetAtlas(catInfo.atlas, false, nil, true)
        else
            frame.catIcon:SetTexture(catInfo.icon)
            frame.catIcon:SetTexCoord(unpack(ICON_CROP_COORDS))
        end
        frame.label:SetText(L[catInfo.labelKey] or elementData.category)
    else
        local fallbackIcon = "Interface\\Icons\\INV_Misc_QuestionMark"
        frame.catIcon:SetTexture(fallbackIcon)
        frame.catIcon:SetTexCoord(unpack(ICON_CROP_COORDS))
        frame.label:SetText(elementData.category)
    end
    addon:SetFontSize(frame.label, 13, "")

    local owned, total = self.cfg.getCategoryProgress(elementData.category)
    local pctValue = total > 0 and (owned / total * 100) or 0
    frame.percentLabel:SetText(string.format("%.0f%%", pctValue))
    frame.percentLabel:SetTextColor(addon:GetCompletionProgressColor(pctValue))
    addon:SetFontSize(frame.percentLabel, 11, "")
end

function TabBaseMixin:SetCommittedCategory(category, selectingSource)
    local prevSelected = self.selectedCategory
    local categoryChanged = prevSelected ~= category

    if categoryChanged and not selectingSource then
        self.selectedSourceName = nil
        self.selectedDecorId = nil
        addon:FireEvent("RECORD_SELECTED", nil)
    end

    self.selectedCategory = category

    local db = self:GetDB()
    if db then db.selectedCategory = category end

    self:UpdateHierarchySelection(self.categoryScrollBox, "category", prevSelected, category,
        function() return self.selectedCategory end)
end

local function DecorMatchesSearch(decorId, searchText)
    local name = addon:ResolveDecorName(decorId, addon:GetRecord(decorId))
    return name and addon:NormalizeSearchText(name):find(searchText, 1, true)
end

function TabBaseMixin:SelectSearchSource(category)
    local source = self:JumpToSearchGroup(self.sourceScrollBox, category)
    if not source then return end
    self:HandleItemSelection({
        fromGroup = true,
        sourceCategoryKey = category,
        sourceNameKey = source.sourceName,
        decorId = self:FirstSearchDecor(source.decorIds, DecorMatchesSearch),
    })
end

function TabBaseMixin:GroupSourceLabel(category, name)
    if not self.searchGroups then return name end
    local info = self.cfg.getCategoryInfo(category)
    return self:SearchResultLabel(info and addon.L[info.labelKey] or category, name)
end

function TabBaseMixin:SelectCategory(category)
    self:SetCommittedCategory(category)

    self:BuildSourceDisplay()

    self:UpdateEmptyStates()
end

function TabBaseMixin:CreateSourcePanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", self.categoryPanel, "TOPRIGHT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    self.sourcePanel = panel

    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.04, 0.06, 0.98)

    local pad = CONSTS.HIERARCHY_PADDING
    local scrollContainer = CreateFrame("Frame", nil, panel)
    scrollContainer:SetPoint("TOPLEFT", pad, -pad)
    scrollContainer:SetPoint("BOTTOMRIGHT", -pad - 16, pad)

    local scrollBox = CreateFrame("Frame", nil, scrollContainer, "WowScrollBoxList")
    scrollBox:SetAllPoints()
    self.sourceScrollBox = scrollBox

    local scrollBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollContainer, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollContainer, "BOTTOMRIGHT", 4, 0)
    self.sourceScrollBar = scrollBar

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtentCalculator(function(_, elementData)
        local decorCount = elementData.decorIds and #elementData.decorIds or 0
        return SOURCE_ROW_BASE_HEIGHT + (decorCount * DECOR_ROW_HEIGHT)
    end)
    view:SetElementInitializer("Button", function(frame, elementData)
        self:SetupSourceButton(frame, elementData)
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
    self.sourceView = view

    self.sourceDataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.sourceDataProvider)
end

function TabBaseMixin:SetupSourceButton(frame, elementData)
    if not frame.initialized then
        self:InitializeSourceFrame(frame)
        frame.initialized = true
    end
    self:ResetSourceFrame(frame)
    self:SetupSourceRow(frame, elementData)
end

function TabBaseMixin:InitializeSourceFrame(frame)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    frame.bg = bg

    local border = frame:CreateTexture(nil, "ARTWORK")
    border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetPoint("BOTTOMLEFT", 0, 0)
    border:SetColorTexture(unpack(COLORS.GOLD))
    border:Hide()
    frame.selectionBorder = border

    local sourceContainer = CreateFrame("Frame", nil, frame)
    sourceContainer:SetPoint("TOPLEFT", 8, 0)
    sourceContainer:SetPoint("TOPRIGHT", -8, 0)
    sourceContainer:SetHeight(SOURCE_ROW_BASE_HEIGHT)
    frame.sourceContainer = sourceContainer

    local sourceName = addon:CreateFontString(sourceContainer, "OVERLAY", "GameFontNormal")
    sourceName:SetPoint("TOPLEFT", 4, -8)
    sourceName:SetJustifyH("LEFT")
    sourceName:SetPoint("RIGHT", -60, 0)
    sourceName:SetWordWrap(false)
    frame.sourceName = sourceName

    local sourceProgress = addon:CreateFontString(sourceContainer, "OVERLAY", "GameFontNormal")
    sourceProgress:SetPoint("TOPRIGHT", -4, -8)
    sourceProgress:SetJustifyH("RIGHT")
    frame.sourceProgress = sourceProgress

    local decorContainer = CreateFrame("Frame", nil, frame)
    decorContainer:SetPoint("TOPLEFT", sourceContainer, "BOTTOMLEFT", 0, 0)
    decorContainer:SetPoint("TOPRIGHT", sourceContainer, "BOTTOMRIGHT", 0, 0)
    frame.decorContainer = decorContainer

    frame.decorRows = {}
    frame:EnableMouse(true)

    frame:SetScript("OnClick", function(f, button)
        if button == "RightButton" then return end
        local decorIds = f.decorIds
        if not decorIds or #decorIds == 0 then return end
        self:HandleItemSelection({
            decorId = decorIds[1],
            sourceNameKey = f.sourceNameKey,
            sourceCategoryKey = f.sourceCategoryKey,
        })
    end)
    frame:SetScript("OnEnter", function(f)
        if self.selectedCategory ~= f.sourceCategoryKey or self.selectedSourceName ~= f.sourceNameKey then
            f.bg:SetColorTexture(0.12, 0.12, 0.14, 1)
        end
        local decorIds = f.decorIds
        if decorIds and #decorIds > 0 then
            addon:FireEvent("RECORD_SELECTED", decorIds[1])
        end
    end)
    frame:SetScript("OnLeave", function(f)
        if self.selectedCategory ~= f.sourceCategoryKey or self.selectedSourceName ~= f.sourceNameKey then
            f.bg:SetColorTexture(unpack(COLORS.ROW_BG))
        end
        self:RestoreSelectionOnLeave()
    end)
end

function TabBaseMixin:ResetSourceFrame(frame)
    frame.selectionBorder:Hide()
    frame.sourceContainer:Hide()
    frame.decorContainer:Hide()
    frame.sourceNameKey = nil
    frame.sourceCategoryKey = nil
    frame.sourceTooltipHint = nil
    frame.decorIds = nil

    for _, row in ipairs(frame.decorRows) do
        row:Hide()
        if row.selectionHighlight then
            row.selectionHighlight:Hide()
        end
    end
end

function TabBaseMixin:UpdateSourceSelectionVisual(frame, isSelected)
    if not frame then return end
    if isSelected then
        frame.selectionBorder:Show()
        frame.bg:SetColorTexture(0.12, 0.12, 0.14, 1)
    else
        frame.selectionBorder:Hide()
        frame.bg:SetColorTexture(unpack(COLORS.ROW_BG))
    end
end

function TabBaseMixin:UpdateDecorSelectionVisual(row, isSelected, textBrightness)
    if not row then return end
    if row.selectionHighlight then
        row.selectionHighlight:SetShown(isSelected)
    end
    if isSelected then
        row.name:SetTextColor(unpack(COLORS.GOLD))
    else
        row.name:SetTextColor(textBrightness, textBrightness, textBrightness, 1)
    end
end

function TabBaseMixin:RefreshNestedSelection(scrollBox, matchesSource, updateSource)
    scrollBox:ForEachFrame(function(frame)
        if frame.isZoneHeader then return end
        local selected = matchesSource(self, frame)
        updateSource(self, frame, selected)
        for i, row in ipairs(frame.decorRows or {}) do
            if frame.decorIds and i > #frame.decorIds then break end
            self:UpdateDecorSelectionVisual(row, selected and row.decorId == self.selectedDecorId,
                row.textBrightness or 0.7)
        end
    end)
end

function TabBaseMixin:IsSelectedSource(row)
    return self.selectedCategory == row.sourceCategoryKey and self.selectedSourceName == row.sourceNameKey
end

function TabBaseMixin:HandleItemSelection(params)
    local deselect = not params.fromGroup and self:IsSelectedSource(params)
        and self.selectedDecorId == params.decorId
    if self.selectedCategory ~= params.sourceCategoryKey then
        self:SetCommittedCategory(params.sourceCategoryKey, true)
    end
    if deselect then
        self.selectedSourceName = nil
        self.selectedDecorId = nil
    else
        self.selectedSourceName = params.sourceNameKey
        self.selectedDecorId = params.decorId
    end
    self:RefreshNestedSelection(self.sourceScrollBox, self.IsSelectedSource, self.UpdateSourceSelectionVisual)
    addon:FireEvent("RECORD_SELECTED", self.selectedDecorId)
end

function TabBaseMixin:RestoreSelectionOnLeave()
    if self.selectionPreviewSuppressed then return end
    addon:FireEvent("RECORD_SELECTED", self.selectedDecorId)
end

function TabBaseMixin:SetupDecorRows(frame, decorIds)
    for i, decorId in ipairs(decorIds) do
        local row = frame.decorRows[i]
        if not row then
            row = CreateFrame("Button", nil, frame.decorContainer)
            row:SetHeight(DECOR_ROW_HEIGHT)

            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(DECOR_ICON_SIZE, DECOR_ICON_SIZE)
            icon:SetPoint("LEFT", 20, 0)
            row.icon = icon

            local checkIcon = row:CreateTexture(nil, "OVERLAY")
            checkIcon:SetSize(14, 14)
            checkIcon:SetPoint("LEFT", 4, 0)
            checkIcon:SetAtlas("common-icon-checkmark")
            checkIcon:SetVertexColor(0.4, 0.9, 0.4, 1)
            checkIcon:Hide()
            row.checkIcon = checkIcon

            local name = addon:CreateFontString(row, "OVERLAY", "GameFontNormal")
            name:SetPoint("LEFT", icon, "RIGHT", 6, 0)
            name:SetPoint("RIGHT", -60, 0)
            name:SetJustifyH("LEFT")
            name:SetWordWrap(false)
            row.name = name

            local selHighlight = row:CreateTexture(nil, "BACKGROUND")
            selHighlight:SetWidth(2)
            selHighlight:SetPoint("TOPLEFT", 0, 0)
            selHighlight:SetPoint("BOTTOMLEFT", 0, 0)
            selHighlight:SetColorTexture(unpack(COLORS.GOLD))
            selHighlight:Hide()
            row.selectionHighlight = selHighlight

            row:EnableMouse(true)
            row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            row:SetScript("OnClick", function(r, button)
                local did = r.decorId
                if button == "RightButton" then
                    addon.ContextMenu:ShowForDecor(r, did)
                    return
                end
                if IsShiftKeyDown() then
                    addon:ToggleTracking(did)
                    return
                end
                self:HandleItemSelection({
                    decorId = did,
                    sourceNameKey = r.sourceNameKey,
                    sourceCategoryKey = r.sourceCategoryKey,
                })
            end)
            row:SetScript("OnEnter", function(r)
                local did = r.decorId
                if not (self.selectedCategory == r.sourceCategoryKey
                    and self.selectedSourceName == r.sourceNameKey
                    and self.selectedDecorId == did) then
                    r.name:SetTextColor(1, 1, 1, 1)
                end
                addon:FireEvent("RECORD_SELECTED", did)

                addon:AnchorTooltipToCursor(r)
                GameTooltip:SetText(addon:ResolveDecorName(did, r.record), 1, 1, 1)
                if r.isCollected then
                    GameTooltip:AddLine(addon.L["FILTER_COLLECTED"], 0.4, 0.9, 0.4)
                end
                local hint = r.sourceTooltipHint
                if hint and hint ~= "" and (not r.record or hint:find("\n", 1, true)) then
                    GameTooltip:AddLine(hint, 0.7, 0.7, 0.7, true)
                end
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function(r)
                local did = r.decorId
                if not (self.selectedCategory == r.sourceCategoryKey
                    and self.selectedSourceName == r.sourceNameKey
                    and self.selectedDecorId == did) then
                    r.name:SetTextColor(r.textBrightness, r.textBrightness, r.textBrightness, 1)
                end
                GameTooltip:Hide()
                self:RestoreSelectionOnLeave()
            end)
            frame.decorRows[i] = row
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame.decorContainer, "TOPLEFT", 0, -((i - 1) * DECOR_ROW_HEIGHT))
        row:SetPoint("RIGHT", frame.decorContainer, "RIGHT", 0, 0)
        row:Show()

        local record = addon:ResolveRecord(decorId)

        row.decorId = decorId
        row.record = record
        row.isCollected = record and record.isCollected
        row.sourceNameKey = frame.sourceNameKey
        row.sourceCategoryKey = frame.sourceCategoryKey
        row.sourceTooltipHint = frame.sourceTooltipHint

        if record then
            if record.iconType == "atlas" then
                row.icon:SetAtlas(record.icon)
            else
                row.icon:SetTexture(record.icon)
            end
        else
            local fallbackIcon, fallbackIconType = addon:ResolveDecorIcon(decorId)
            addon:SetIcon(row.icon, fallbackIcon, fallbackIconType)
        end

        row.checkIcon:SetShown(row.isCollected)

        local textBrightness = row.isCollected and 0.4 or 0.7
        row.textBrightness = textBrightness
        local displayName = addon:ResolveDecorName(decorId, record)
        row.name:SetText(addon:HighlightSearchMatch(displayName, self.displayedSearchText))
        addon:SetFontSize(row.name, 13, "")

        local isItemSelected = self.selectedCategory == frame.sourceCategoryKey
            and self.selectedSourceName == frame.sourceNameKey
            and self.selectedDecorId == decorId
        self:UpdateDecorSelectionVisual(row, isItemSelected, textBrightness)
    end
end

function TabBaseMixin:SourceMatchesSearch(sourceData, searchText, category)
    if searchText == "" then return true end

    if sourceData.sourceName and addon:NormalizeSearchText(sourceData.sourceName):find(searchText, 1, true) then
        return true
    end

    local localizedName = addon:GetLocalizedSourceName(sourceData.sourceName)
    if localizedName and localizedName ~= sourceData.sourceName
        and addon:NormalizeSearchText(localizedName):find(searchText, 1, true) then
        return true
    end

    local catInfo = self.cfg.getCategoryInfo(category)
    if catInfo and addon:LabelMatchesSearch(catInfo.labelKey, searchText) then return true end

    for _, decorId in ipairs(sourceData.decorIds or {}) do
        if DecorMatchesSearch(decorId, searchText) then
            return true
        end
    end

    return false
end

function TabBaseMixin:GetVisibleSourceData(sourceData)
    local visibleDecorIds = addon:FilterVisibleDecorIds(sourceData.decorIds)
    if #visibleDecorIds == 0 then return nil end
    if #visibleDecorIds == #(sourceData.decorIds or {}) then
        return sourceData
    end

    local copy = {}
    for key, value in pairs(sourceData) do
        copy[key] = value
    end
    copy.decorIds = visibleDecorIds
    return copy
end

function TabBaseMixin:SourcePassesCompletionFilter(sourceData, filter)
    if filter == "all" then return true end

    local getProgress = self.cfg.getSourceProgress
    local owned, total
    if getProgress then
        owned, total = getProgress(sourceData)
    else
        owned, total = self:GetVisibleSourceCollectionProgress(sourceData)
    end

    local isComplete = total > 0 and owned == total
    if filter == "complete" then return isComplete end
    if filter == "incomplete" then return not isComplete end
end

function TabBaseMixin:GetVisibleSourceCollectionProgress(sourceData)
    local decorIds = sourceData and sourceData.decorIds or {}
    local owned = 0
    for _, decorId in ipairs(decorIds) do
        if addon:IsDecorCollected(decorId) then owned = owned + 1 end
    end
    return owned, #decorIds
end

function TabBaseMixin:BuildSourceVisibilityCache(filter, searchText)
    local cache = {}
    for _, category in ipairs(self.cfg.getSortedCategories()) do
        for _, sourceData in ipairs(self.cfg.getSourcesForCategory(category)) do
            local visibleSourceData = self:GetVisibleSourceElement(sourceData, category, filter, searchText)
            if visibleSourceData then
                cache[category .. "\0" .. sourceData.sourceName] = visibleSourceData
            end
        end
    end
    return cache
end

function TabBaseMixin:GetVisibleSourceElement(sourceData, category, filter, searchText, visCache)
    if visCache then
        return visCache[category .. "\0" .. sourceData.sourceName]
    end
    local visibleSourceData = self:GetVisibleSourceData(sourceData)
    if visibleSourceData
        and self:SourcePassesCompletionFilter(visibleSourceData, filter)
        and self:SourceMatchesSearch(visibleSourceData, searchText, category) then
        return visibleSourceData
    end
    return nil
end

function TabBaseMixin:BuildCategoryDisplay(visCache)
    if not self.categoryScrollBox or not self.categoryDataProvider then return false end

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()

    for _, category in ipairs(self.cfg.getSortedCategories()) do
        local hasVisibleContent = false
        for _, sourceData in ipairs(self.cfg.getSourcesForCategory(category)) do
            if self:GetVisibleSourceElement(sourceData, category, filter, searchText, visCache) then
                hasVisibleContent = true
                break
            end
        end
        if hasVisibleContent then
            table.insert(elements, { category = category })
        end
    end

    self:SetSearchGroups(searchText, elements, "category")
    self.categoryDataProvider:Flush()
    if #elements > 0 then
        self.categoryDataProvider:InsertTable(elements)
    end

    if not self.searchGroups and #elements > 0 and self.selectedCategory == nil then
        self:SelectCategory(elements[1].category)
        return true
    end
    return false
end

function TabBaseMixin:BuildSourceDisplay(visCache)
    if not self.sourceScrollBox or not self.sourceDataProvider then return end

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()
    for _, category in ipairs(self.searchGroups or { self.selectedCategory }) do
        for _, sourceData in ipairs(self.cfg.getSourcesForCategory(category)) do
            local visibleSourceData = self:GetVisibleSourceElement(sourceData, category, filter, searchText, visCache)
            if visibleSourceData then
                table.insert(elements, visibleSourceData)
            end
        end
    end

    self.displayedSearchText = searchText
    self.sourceDataProvider:Flush()
    if #elements > 0 then
        self.sourceDataProvider:InsertTable(elements)
    end
    self:RestoreSuppressedPreview(#elements > 0, self.selectedDecorId)
    self:UpdateEmptyStates()
end

function TabBaseMixin:RefreshDisplay()
    addon:CountDebug("rebuild", self.cfg.countDebugLabel)

    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()
    local visCache = self:BuildSourceVisibilityCache(filter, searchText)

    local rebuilt = self:BuildCategoryDisplay(visCache)
    if not rebuilt then self:BuildSourceDisplay(visCache) end
end

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function()
    for _, tab in ipairs({ addon.DropsTab, addon.PvPTab }) do
        if tab and tab.IsShown and tab:IsShown() then
            tab:RefreshDisplay()
        end
    end
end)

function TabBaseMixin:GetActiveSearchText()
    return addon:NormalizeSearchText(self.searchBox and self.searchBox:GetText() or "")
end

function TabBaseMixin:CreateEmptyStates()
    local cfg = self.cfg
    self.emptyState = addon:CreateEmptyStateFrame(
        self.categoryPanel,
        cfg.emptyNoSourcesKey,
        cfg.emptyNoSourcesDescKey,
        CONSTS.HIERARCHY_PANEL_WIDTH - 16
    )
    self.noCategoryState = addon:CreateEmptyStateFrame(self.sourcePanel, cfg.emptySelectCategoryKey)
    self.noResultsState = addon:CreateEmptyStateFrame(self.sourcePanel, cfg.emptyNoResultsKey)
end

function TabBaseMixin:UpdateEmptyStates()
    local hasSources = self.cfg.getSourceCount() > 0
    local hasSelection = self.selectedCategory ~= nil
    local categoryDataProvider = self.categoryScrollBox and self.categoryScrollBox:GetDataProvider()
    local categoryResults = categoryDataProvider and categoryDataProvider:GetSize() or 0
    local hasVisibleCategories = categoryResults > 0
    local dataProvider = self.sourceScrollBox and self.sourceScrollBox:GetDataProvider()
    local sourceResults = dataProvider and dataProvider:GetSize() or 0
    local hasResults = sourceResults > 0
    local searchText = self:GetActiveSearchText()
    local hasActiveFilter = (searchText ~= "") or (self:GetCompletionFilter() ~= "all")
    local showSourceList = hasSources and (hasSelection or searchText ~= "") and hasResults
    local showNoResults = hasSources and not hasResults
        and (hasSelection or hasActiveFilter or not hasVisibleCategories)
    local showNoCategory = hasSources and hasVisibleCategories and not hasSelection and not hasActiveFilter

    if not hasResults then
        self:SuppressPreviewWhileEmpty(self.selectedDecorId ~= nil)
    end

    if self.emptyState then self.emptyState:SetShown(not hasSources) end
    if self.noCategoryState then self.noCategoryState:SetShown(showNoCategory) end
    if self.noResultsState then self.noResultsState:SetShown(showNoResults) end
    if self.categoryScrollBox then self.categoryScrollBox:SetShown(hasSources and hasVisibleCategories) end
    if self.sourceScrollBox then self.sourceScrollBox:SetShown(showSourceList) end
    if self.sourceScrollBar then self.sourceScrollBar:SetShown(showSourceList) end
end
