local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS
local BUTTON_HEIGHT = CONSTS.CATEGORY_BUTTON_HEIGHT
local PADDING = CONSTS.CATEGORY_PADDING
local ICON_SIZE = 30

local COLOR_BG_NORMAL = COLORS.ROW_BG_SOLID
local COLOR_BG_HOVER = { 0.12, 0.12, 0.15, 1 }
local COLOR_BG_SELECTED = { 0.10, 0.10, 0.13, 1 }
local COLOR_GOLD_BORDER = COLORS.GOLD

local BUTTON_SPACING = BUTTON_HEIGHT + 2

addon.Categories = {}
local Categories = addon.Categories

Categories.container = nil
Categories.resultCountText = nil
Categories.resultOverlay = nil
Categories.buttonPool = nil
Categories.categories = {}
Categories.subcategories = {}
Categories.focusedCategoryID = nil
Categories.focusedSubcategoryID = nil
Categories.selectedCategoryID = nil

function Categories:Initialize(sidebar)
    if self.container then return end

    local container = CreateFrame("Frame", nil, sidebar)
    container:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 0, 0)
    container:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", 0, 24)
    self.container = container

    self.buttonPool = CreateFramePool("Button", container, nil, function(pool, button)
        button:Hide()
        button:ClearAllPoints()
        button.categoryID = nil
        button.subcategoryID = nil
        button.isSelected = false
    end)

    local resultText = addon:CreateFontString(sidebar, "OVERLAY", "GameFontHighlight")
    resultText:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMLEFT", PADDING, 6)
    resultText:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -PADDING, 6)
    resultText:SetTextColor(0.7, 0.7, 0.7, 1)
    resultText:SetJustifyH("LEFT")
    self.resultCountText = resultText

    local resultOverlay = CreateFrame("Frame", nil, sidebar)
    resultOverlay:SetAllPoints(resultText)
    resultOverlay:EnableMouse(true)
    resultOverlay:SetScript("OnEnter", function(frame)
        if not addon.indexesBuilt then return end
        local L = addon.L

        local decorCollected = addon:GetVisibleDecorCollectedCount()
        local decorTotal = addon:GetVisibleDecorRecordCount()
        local roomsCollected = addon:GetRoomCollectedCount()
        local roomsTotal = addon:GetRoomRecordCount()

        GameTooltip:SetOwner(frame, "ANCHOR_TOPLEFT", 0, 4)
        GameTooltip:AddLine(L["LDB_TOOLTIP_DECOR_HEADER"], 1, 0.82, 0)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_UNIQUE"], decorCollected, decorTotal, decorTotal > 0 and (decorCollected / decorTotal * 100) or 0), 0.78, 0.95, 0.78)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_ROOMS"], roomsCollected, roomsTotal), 0.78, 0.88, 1.0)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_OWNED"], addon:GetVisibleTotalDecorOwnedCount()), 1.0, 0.9, 0.72)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_TOTAL"], decorTotal + roomsTotal, decorTotal, roomsTotal), 0.75, 0.75, 0.75)
        GameTooltip:Show()
    end)
    resultOverlay:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    self.resultOverlay = resultOverlay

    if addon.dataLoaded then
        self:LoadCategories()
    end

    self.focusedCategoryID = nil
    self.focusedSubcategoryID = nil

    self:BuildDisplay()

    local currentTab = addon.Tabs and addon.Tabs:GetCurrentTab()
    if currentTab and currentTab ~= "DECOR" then
        self:Hide()
    end

    addon:Debug("Categories initialized")
end

function Categories:LoadCategories()
    self.categories = {}
    self.subcategories = {}

    if not C_HousingCatalog or not C_HousingCatalog.SearchCatalogCategories then
        return
    end

    local categoryIDs = C_HousingCatalog.SearchCatalogCategories({
        withStoredEntriesOnly = false,
    })
    if not categoryIDs then return end

    for _, categoryID in ipairs(categoryIDs) do
        local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
        if info then
            self.categories[categoryID] = info

            if info.subcategoryIDs then
                for _, subcatID in ipairs(info.subcategoryIDs) do
                    local subInfo = C_HousingCatalog.GetCatalogSubcategoryInfo(subcatID)
                    if subInfo then
                        self.subcategories[subcatID] = subInfo
                    end
                end
            end
        end
    end

    addon:Debug("Loaded " .. #categoryIDs .. " categories")
end

local function ClearSearchText()
    if addon.SearchBox and addon.SearchBox.Clear then
        addon.SearchBox:Clear()
    end
    if addon.catalogSearcher then
        addon.catalogSearcher:SetSearchText(nil)
    end
end

function Categories:SetFocus(categoryID, subcategoryID)
    self.focusedCategoryID = categoryID
    self.focusedSubcategoryID = subcategoryID
    self.selectedCategoryID = nil

    if categoryID ~= nil then
        ClearSearchText()
    end

    self:ApplyFilter()
    self:BuildDisplay()
end

function Categories:ClearFocusOnly()
    if not self.focusedCategoryID and not self.focusedSubcategoryID and not self.selectedCategoryID then
        return
    end

    self.focusedCategoryID = nil
    self.focusedSubcategoryID = nil
    self.selectedCategoryID = nil

    self:BuildDisplay()
end

function Categories:ApplyFilter()
    if not addon.catalogSearcher then return end

    local effectiveCat = self.focusedCategoryID or self.selectedCategoryID
    addon.catalogSearcher:SetFilteredCategoryID(effectiveCat)
    addon.catalogSearcher:SetFilteredSubcategoryID(self.focusedSubcategoryID)
    addon:RequestSearch()
end

function Categories:BuildDisplay()
    if not self.container or not self.buttonPool then return end

    addon:CancelSelectionBarStretch(self.container)
    self.buttonPool:ReleaseAll()

    if self.focusedCategoryID then
        self:BuildSubcategoryView()
    else
        self:BuildCategoryView()
    end
end

function Categories:PositionButton(btn, yOffset)
    btn:SetPoint("TOPLEFT", self.container, "TOPLEFT", PADDING, yOffset)
    btn:SetPoint("TOPRIGHT", self.container, "TOPRIGHT", -PADDING, yOffset)
    btn.layoutTop = -yOffset
end

function Categories:BuildCategoryView()
    local L = addon.L
    local yOffset = -PADDING

    local allBtn = self:CreateCategoryButton(L["CATEGORY_ALL"], nil)
    self:PositionButton(allBtn, yOffset)
    allBtn:SetScript("OnClick", function()
        self:SetFocus(nil, nil)
    end)

    if not self.focusedCategoryID and not self.selectedCategoryID then
        self:SetButtonSelected(allBtn, true)
    end

    yOffset = yOffset - BUTTON_SPACING

    local sortedCategories = {}
    local builtinAllID = CONSTS.BUILTIN_ALL_CATEGORY_ID
    for _, info in pairs(self.categories) do
        if info.ID ~= builtinAllID then
            table.insert(sortedCategories, info)
        end
    end
    table.sort(sortedCategories, function(a, b) return a.orderIndex < b.orderIndex end)

    for _, info in ipairs(sortedCategories) do
        local btn = self:CreateCategoryButton(info.name, info.icon)
        self:PositionButton(btn, yOffset)
        btn.categoryID = info.ID

        btn:SetScript("OnClick", function()
            self:OnCategoryClick(info)
        end)

        if self.selectedCategoryID == info.ID then
            self:SetButtonSelected(btn, true)
        end

        yOffset = yOffset - BUTTON_SPACING
    end
end

function Categories:BuildSubcategoryView()
    local L = addon.L
    local yOffset = -PADDING

    local categoryInfo = self.categories[self.focusedCategoryID]
    if not categoryInfo then
        self:SetFocus(nil, nil)
        return
    end

    local backBtn = self:CreateCategoryButton(L["CATEGORY_BACK"], nil)
    self:ShowBackArrow(backBtn)
    self:PositionButton(backBtn, yOffset)
    backBtn:SetScript("OnClick", function()
        self:SetFocus(nil, nil)
    end)

    yOffset = yOffset - BUTTON_SPACING

    local allLabel = string.format(L["CATEGORY_ALL_IN"], categoryInfo.name or "")
    local allBtn = self:CreateCategoryButton(allLabel, categoryInfo.icon)
    self:PositionButton(allBtn, yOffset)
    allBtn.categoryID = self.focusedCategoryID
    allBtn:SetScript("OnClick", function()
        self:SetFocus(self.focusedCategoryID, nil)
    end)

    if not self.focusedSubcategoryID then
        self:SetButtonSelected(allBtn, true)
    end

    yOffset = yOffset - BUTTON_SPACING

    local sortedSubcats = {}
    if categoryInfo.subcategoryIDs then
        for _, subcatID in ipairs(categoryInfo.subcategoryIDs) do
            local subInfo = self.subcategories[subcatID]
            if subInfo then
                table.insert(sortedSubcats, subInfo)
            end
        end
    end
    table.sort(sortedSubcats, function(a, b) return a.orderIndex < b.orderIndex end)

    for _, subInfo in ipairs(sortedSubcats) do
        local btn = self:CreateCategoryButton(subInfo.name, subInfo.icon)
        self:PositionButton(btn, yOffset)
        btn.subcategoryID = subInfo.ID

        btn:SetScript("OnClick", function()
            self:SetFocus(self.focusedCategoryID, subInfo.ID)
        end)

        if self.focusedSubcategoryID == subInfo.ID then
            self:SetButtonSelected(btn, true)
        end

        yOffset = yOffset - BUTTON_SPACING
    end
end

function Categories:OnCategoryClick(categoryInfo)
    local subcatCount = categoryInfo.subcategoryIDs and #categoryInfo.subcategoryIDs or 0
    if subcatCount > 1 then
        self:SetFocus(categoryInfo.ID, nil)
        return
    end

    self.selectedCategoryID = categoryInfo.ID
    ClearSearchText()

    if addon.catalogSearcher then
        addon.catalogSearcher:SetFilteredCategoryID(categoryInfo.ID)
        addon.catalogSearcher:SetFilteredSubcategoryID(nil)
        addon:RequestSearch()
    end
    self:BuildDisplay()
end

local function ApplyIconState(btn, selected)
    local icon = btn.icon
    if not icon or not icon:IsShown() then return end
    if selected then
        local tint = CONSTS.CATEGORY_ICON_SELECTED_TINT
        icon:SetVertexColor(tint[1], tint[2], tint[3])
        icon:SetAlpha(CONSTS.CATEGORY_ICON_SELECTED_ALPHA)
    else
        icon:SetVertexColor(1, 1, 1)
        icon:SetAlpha(CONSTS.CATEGORY_ICON_UNSELECTED_ALPHA)
    end
end

function Categories:ShowBackArrow(btn)
    local chevron = CONSTS.EXPAND_CHEVRON
    if not btn.backArrow then
        local arrow = btn:CreateTexture(nil, "ARTWORK")
        arrow:SetAtlas(chevron.ATLAS_COLLAPSED, false)
        arrow:SetSize(chevron.SIZE, chevron.SIZE)
        arrow:SetPoint("LEFT", PADDING, 0)
        arrow:SetRotation(math.pi)
        arrow:SetVertexColor(0.6, 0.6, 0.6, 1)
        btn.backArrow = arrow
    end
    btn.backArrow:Show()
    btn.label:ClearAllPoints()
    btn.label:SetPoint("LEFT", PADDING + chevron.SIZE + 6, 0)
    btn.label:SetPoint("RIGHT", -PADDING, 0)
end

function Categories:CreateCategoryButton(label, iconAtlas)
    local btn = self.buttonPool:Acquire()
    btn:SetHeight(BUTTON_HEIGHT)

    if not btn.bg then
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        btn.bg = bg
    else
        btn.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
    end

    if not btn.selectionBorder then
        local border = btn:CreateTexture(nil, "ARTWORK")
        border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
        border:SetPoint("TOPLEFT", 0, 0)
        border:SetPoint("BOTTOMLEFT", 0, 0)
        border:SetColorTexture(unpack(COLOR_GOLD_BORDER))
        border:Hide()
        btn.selectionBorder = border
    else
        btn.selectionBorder:Hide()
    end

    local iconOffset = PADDING
    if iconAtlas then
        if not btn.icon then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(ICON_SIZE, ICON_SIZE)
            icon:SetPoint("LEFT", PADDING, 0)
            btn.icon = icon
        else
            btn.icon:SetSize(ICON_SIZE, ICON_SIZE)
        end
        btn.icon:SetAtlas(iconAtlas)
        btn.icon:Show()
        ApplyIconState(btn, false)
        iconOffset = PADDING + ICON_SIZE + 6
    elseif btn.icon then
        btn.icon:Hide()
    end
    if btn.backArrow then btn.backArrow:Hide() end

    if not btn.label then
        local text = addon:CreateFontString(btn, "OVERLAY", "GameFontNormal")
        text:SetJustifyH("LEFT")
        btn.label = text
    end
    btn.label:ClearAllPoints()
    btn.label:SetPoint("LEFT", iconOffset, 0)
    btn.label:SetPoint("RIGHT", -PADDING, 0)
    btn.label:SetText(label or "")
    btn.label:SetTextColor(0.6, 0.6, 0.6, 1)

    btn:SetScript("OnEnter", function(b)
        if not b.isSelected then
            b.bg:SetColorTexture(unpack(COLOR_BG_HOVER))
        end
    end)

    btn:SetScript("OnLeave", function(b)
        if not b.isSelected then
            b.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        end
    end)

    btn:Show()
    return btn
end

function Categories:SetButtonSelected(btn, selected)
    btn.isSelected = selected
    if selected then
        btn.bg:SetColorTexture(unpack(COLOR_BG_SELECTED))
        btn.selectionBorder:Show()
        btn.label:SetTextColor(1, 1, 1, 1)
        ApplyIconState(btn, true)
        self:AnimateSelectionBar(btn)
    else
        btn.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        btn.selectionBorder:Hide()
        btn.label:SetTextColor(0.6, 0.6, 0.6, 1)
        ApplyIconState(btn, false)
    end
end

function Categories:AnimateSelectionBar(btn)
    local newTop = btn.layoutTop
    if not newTop then return end

    local viewKey = self.focusedCategoryID or "root"
    local prev = self.lastSelectionRect
    self.lastSelectionRect = { top = newTop, height = BUTTON_HEIGHT, viewKey = viewKey }

    if not prev or prev.viewKey ~= viewKey or prev.top == newTop then return end

    btn.selectionBorder:Hide()
    addon:PlaySelectionBarStretch(self.container, PADDING,
        prev.top, prev.height, newTop, BUTTON_HEIGHT,
        function()
            for activeBtn in self.buttonPool:EnumerateActive() do
                if activeBtn.isSelected then
                    activeBtn.selectionBorder:Show()
                end
            end
        end)
end

function Categories:UpdateResultCount(shown, total)
    if not self.resultCountText then return end

    local L = addon.L

    if not addon.dataLoaded then
        self.resultCountText:SetText("")
    elseif shown == total then
        self.resultCountText:SetText(string.format(L["RESULT_COUNT_ALL"], total))
    else
        self.resultCountText:SetText(string.format(L["RESULT_COUNT_FILTERED"], shown, total))
    end
end

function Categories:Show()
    if self.container then self.container:Show() end
    if self.resultCountText then self.resultCountText:Show() end
    if self.resultOverlay then self.resultOverlay:Show() end
end

function Categories:Hide()
    if self.container then self.container:Hide() end
    if self.resultCountText then self.resultCountText:Hide() end
    if self.resultOverlay then self.resultOverlay:Hide() end
end

addon:RegisterInternalEvent("TAB_CHANGED", function(tabKey)
    if tabKey == "DECOR" then
        Categories:Show()
    else
        Categories:Hide()
    end
end)

addon:RegisterInternalEvent("DATA_LOADED", function()
    if not Categories.container then return end

    if not next(Categories.categories) then
        Categories:LoadCategories()
        Categories:BuildDisplay()
    end

    local searchText = addon.SearchBox and addon.SearchBox:GetText()
    local hasSearchText = searchText and searchText:match("%S")
    if not hasSearchText then
        Categories:ApplyFilter()
    end
end)

addon:RegisterInternalEvent("CATEGORY_CACHE_INVALIDATED", function(categoryID)
    if not Categories.categories or not categoryID then return end

    Categories.categories[categoryID] = nil
    local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
    if info then
        Categories.categories[categoryID] = info
        if info.subcategoryIDs then
            for _, subID in ipairs(info.subcategoryIDs) do
                local subInfo = C_HousingCatalog.GetCatalogSubcategoryInfo(subID)
                if subInfo then
                    Categories.subcategories[subID] = subInfo
                end
            end
        end
    end

    if Categories.focusedCategoryID and not Categories.categories[Categories.focusedCategoryID] then
        Categories.focusedCategoryID = nil
        Categories.focusedSubcategoryID = nil
    end
    if Categories.selectedCategoryID and not Categories.categories[Categories.selectedCategoryID] then
        Categories.selectedCategoryID = nil
    end
    if Categories.focusedSubcategoryID then
        local invalid = false
        if not Categories.subcategories[Categories.focusedSubcategoryID] then
            invalid = true
        elseif Categories.focusedCategoryID == categoryID and info and info.subcategoryIDs then
            invalid = true
            for _, subID in ipairs(info.subcategoryIDs) do
                if subID == Categories.focusedSubcategoryID then
                    invalid = false
                    break
                end
            end
        end
        if invalid then
            Categories.focusedSubcategoryID = nil
        end
    end

    Categories:ApplyFilter()
    Categories:BuildDisplay()
end)

addon:RegisterInternalEvent("SUBCATEGORY_CACHE_INVALIDATED", function(subcategoryID)
    if not Categories.subcategories or not subcategoryID then return end

    Categories.subcategories[subcategoryID] = nil
    local info = C_HousingCatalog.GetCatalogSubcategoryInfo(subcategoryID)
    if info then
        Categories.subcategories[subcategoryID] = info
    end

    if Categories.focusedSubcategoryID then
        if not Categories.subcategories[Categories.focusedSubcategoryID] then
            Categories.focusedSubcategoryID = nil
        elseif Categories.focusedSubcategoryID == subcategoryID
               and info
               and Categories.focusedCategoryID
               and info.parentCategoryID ~= Categories.focusedCategoryID then
            Categories.focusedSubcategoryID = nil
        end
    end

    Categories:ApplyFilter()
    Categories:BuildDisplay()
end)
