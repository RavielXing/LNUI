




local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS
local GRID_OUTER_PAD = CONSTS.GRID_OUTER_PAD
local GRID_CELL_GAP = CONSTS.GRID_CELL_GAP
local DEFAULT_TILE_SIZE = CONSTS.DEFAULT_TILE_SIZE
local MIN_TILE_SIZE = CONSTS.MIN_TILE_SIZE
local MAX_TILE_SIZE = CONSTS.MAX_TILE_SIZE


local MIN_WIDTH = 600
local MIN_HEIGHT = 400
local DEFAULT_WIDTH = 1200
local DEFAULT_HEIGHT = 940


local MODEL_VIEWPORT_WIDTH = 364   
local MODEL_VIEWPORT_HEIGHT = 450  


local HEADER_HEIGHT = 32
local TOOLBAR_HEIGHT = 32
local PREVIEW_WIDTH = 380  
local DETAILS_MIN_HEIGHT = 60  
local DETAILS_PADDING = 8
local DETAILS_SPACING = 4
local GROUP_HEADER_BOTTOM_PAD = 3


local COLOR_BG_NORMAL = { 0.06, 0.06, 0.08, 1 }
local COLOR_BG_HOVER = { 0.1, 0.1, 0.12, 1 }
local COLOR_BORDER_NORMAL = COLORS.BORDER
local COLOR_COLLECTED = { 0.2, 0.8, 0.2 }


local CAMERA_IMMEDIATE = CONSTS.CAMERA.TRANSITION_IMMEDIATE
local CAMERA_DISCARD = CONSTS.CAMERA.MODIFICATION_DISCARD
local SCENE_PRESETS = CONSTS.SCENE_PRESETS
local DEFAULT_SCENE_ID = CONSTS.DEFAULT_SCENE_ID
local ZOOM_STEP = CONSTS.CAMERA.ZOOM_STEP

local MAIN_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tileSize = 16,
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
}

addon.WishlistFrame = {}
local WishlistFrame = addon.WishlistFrame


WishlistFrame.frame = nil
WishlistFrame.titleBar = nil
WishlistFrame.toolbar = nil
WishlistFrame.gridContainer = nil
WishlistFrame.scrollBox = nil
WishlistFrame.scrollBar = nil
WishlistFrame.previewPanel = nil
WishlistFrame.emptyState = nil
WishlistFrame.emptyStateMsg = nil
WishlistFrame.emptyStateDesc = nil


WishlistFrame.tileSize = DEFAULT_TILE_SIZE
WishlistFrame.selectedRecordID = nil
WishlistFrame.searchText = nil


local function GetWishlistDB()
    return addon.db and addon.db.wishlistUI
end





function WishlistFrame:Create()
    if self.frame then return self.frame end

    
    local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
    local initialWidth = math.min(DEFAULT_WIDTH, screenWidth)
    local initialHeight = math.min(DEFAULT_HEIGHT, screenHeight)

    local frame = CreateFrame("Frame", "HousingCodexWishlistFrame", UIParent, "BackdropTemplate")
    frame:SetSize(initialWidth, initialHeight)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:SetResizeBounds(MIN_WIDTH, MIN_HEIGHT, screenWidth, screenHeight)
    frame:EnableMouse(true)
    frame:Hide()

    self.frame = frame

    
    frame:SetBackdrop(MAIN_BACKDROP)
    frame:SetBackdropColor(0, 0, 0, 0.95)
    frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)

    
    self:CreateTitleBar()
    self:CreateToolbar()
    self:CreatePreviewPanel()
    self:CreateGrid()
    self:CreateEmptyState()
    self:CreateResizeHandle()
    self:SetupESCHandling()

    
    self:RestoreLayout()

    
    tinsert(UISpecialFrames, "HousingCodexWishlistFrame")

    addon:Debug("WishlistFrame created")
    return frame
end

function WishlistFrame:CreateTitleBar()
    local frame = self.frame
    local L = addon.L

    
    local titleBar = CreateFrame("Frame", nil, frame)
    titleBar:SetPoint("TOPLEFT", 3, -3)
    titleBar:SetPoint("TOPRIGHT", -3, -3)
    titleBar:SetHeight(HEADER_HEIGHT)
    self.titleBar = titleBar

    
    local titleBg = titleBar:CreateTexture(nil, "BACKGROUND")
    titleBg:SetAllPoints()
    titleBg:SetColorTexture(0.08, 0.08, 0.1, 0.95)

    
    local starIcon = titleBar:CreateTexture(nil, "ARTWORK")
    starIcon:SetSize(20, 20)
    starIcon:SetPoint("LEFT", titleBar, "LEFT", 12, 0)
    starIcon:SetAtlas("PetJournal-FavoritesIcon")
    starIcon:SetVertexColor(unpack(COLORS.GOLD))

    
    local title = addon:CreateFontString(titleBar, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", starIcon, "RIGHT", 8, 0)
    title:SetText(L["WISHLIST_TITLE"])
    title:SetTextColor(unpack(COLORS.TITLE))
    self.titleText = title

    
    local closeBtn = CreateFrame("Button", nil, titleBar, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", titleBar, "TOPRIGHT", 0, 0)
    closeBtn:SetScript("OnClick", function()
        WishlistFrame:Hide()
    end)
    self.closeButton = closeBtn

    
    self:CreateCodexButton(titleBar)

    
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function()
        frame:StartMoving()
    end)
    titleBar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        WishlistFrame:SaveLayout()
    end)
end

function WishlistFrame:CreateCodexButton(titleBar)
    local AB = addon.CONSTANTS.ACTION_BUTTON
    local L = addon.L

    local btn = CreateFrame("Button", nil, titleBar, "BackdropTemplate")
    btn:SetBackdrop(addon.CONSTANTS.TOGGLE_BUTTON_BACKDROP)
    btn:SetBackdropColor(unpack(AB.COLOR_NORMAL))
    btn:SetBackdropBorderColor(unpack(AB.COLOR_BORDER_NORMAL))

    
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetPoint("LEFT", 8, 0)
    icon:SetTexture("Interface\\AddOns\\HousingCodex\\HC64")

    
    local label = addon:CreateFontString(btn, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    label:SetText(L["CODEX_BUTTON"])
    label:SetTextColor(unpack(COLORS.GOLD))

    
    local btnWidth = 8 + 19 + 4 + label:GetStringWidth() + 8
    btn:SetSize(btnWidth, 24)

    
    btn:SetPoint("RIGHT", self.closeButton, "LEFT", -8, -3)

    btn:SetScript("OnEnter", function(b)
        b:SetBackdropColor(unpack(AB.COLOR_HOVER))
        b:SetBackdropBorderColor(0.6, 0.5, 0.1, 1)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L["CODEX_BUTTON_TOOLTIP"])
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function(b)
        b:SetBackdropColor(unpack(AB.COLOR_NORMAL))
        b:SetBackdropBorderColor(unpack(AB.COLOR_BORDER_NORMAL))
        GameTooltip:Hide()
    end)

    btn:SetScript("OnClick", function()
        if InCombatLockdown() then
            addon:Print(L["COMBAT_LOCKDOWN_MESSAGE"])
            return
        end
        WishlistFrame:Hide()
        if addon.MainFrame then
            addon.MainFrame:Show()
        end
    end)

    self.codexButton = btn
end

function WishlistFrame:CreateToolbar()
    local L = addon.L

    local toolbar = CreateFrame("Frame", nil, self.frame)
    toolbar:SetPoint("TOPLEFT", self.titleBar, "BOTTOMLEFT", 0, 0)
    toolbar:SetPoint("TOPRIGHT", self.titleBar, "BOTTOMRIGHT", 0, 0)
    toolbar:SetHeight(TOOLBAR_HEIGHT)
    self.toolbar = toolbar

    
    local bg = toolbar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)

    
    local label = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", toolbar, "LEFT", GRID_OUTER_PAD, 0)
    label:SetText(L["SIZE_LABEL"])
    label:SetTextColor(0.8, 0.8, 0.8, 1)

    
    local valueText = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormal")
    valueText:SetPoint("LEFT", label, "RIGHT", 6, 0)
    valueText:SetTextColor(unpack(COLORS.GOLD))
    self.tileSizeValueText = valueText

    
    local slider = CreateFrame("Slider", nil, toolbar, "MinimalSliderTemplate")
    slider:SetPoint("LEFT", valueText, "RIGHT", 12, 0)
    slider:SetSize(100, 16)
    slider:SetMinMaxValues(MIN_TILE_SIZE, MAX_TILE_SIZE)
    slider:SetValueStep(8)
    slider:SetObeyStepOnDrag(true)
    self.tileSizeSlider = slider

    addon:AttachTileSizeSlider(slider, valueText, WishlistFrame)

    
    local searchBox = CreateFrame("EditBox", nil, toolbar, "SearchBoxTemplate")
    searchBox:SetPoint("LEFT", slider, "RIGHT", 16, 0)
    searchBox:SetSize(150, 22)
    searchBox:SetAutoFocus(false)
    if searchBox.Instructions then
        searchBox.Instructions:SetText(L["WISHLIST_SEARCH_PLACEHOLDER"])
        searchBox.Instructions:SetWordWrap(false)
    end
    self.searchBox = searchBox

    searchBox:HookScript("OnTextChanged", function(editBox, userInput)
        if userInput then
            self:OnSearchTextChanged(editBox:GetText())
        end
    end)
    if searchBox.clearButton then
        searchBox.clearButton:HookScript("OnClick", function()
            self:CancelSearchDebounce()
            self:ApplySearch(nil)
        end)
    end
    searchBox:SetScript("OnEnterPressed", function(editBox)
        self:CancelSearchDebounce()
        self:ApplySearch(editBox:GetText())
        editBox:ClearFocus()
    end)
    searchBox:SetScript("OnEscapePressed", function(editBox)
        self:CancelSearchDebounce()
        editBox:SetText("")
        self:ApplySearch(nil)
        editBox:ClearFocus()
    end)
    searchBox:HookScript("OnHide", function()
        self:CancelSearchDebounce()
    end)

    local groupCheck = CreateFrame("CheckButton", nil, toolbar, "UICheckButtonTemplate")
    groupCheck:SetPoint("LEFT", searchBox, "RIGHT", 10, 0)
    groupCheck:SetSize(22, 22)
    groupCheck.Text:SetText(L["WISHLIST_GROUP_BY_SOURCE"])
    groupCheck.Text:SetFontObject(addon:GetFontObject("GameFontHighlightSmall"))
    addon:RegisterFontString(groupCheck.Text, "GameFontHighlightSmall")
    groupCheck:SetScript("OnClick", function(check)
        local db = GetWishlistDB()
        if db then db.groupBySource = check:GetChecked() == true end
        self:RefreshData()
    end)
    self.groupBySourceCheck = groupCheck

    self.frame:SetScript("OnMouseDown", function()
        if self.searchBox then self.searchBox:ClearFocus() end
    end)

    
    local countText = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormal")
    countText:SetPoint("RIGHT", toolbar, "RIGHT", -GRID_OUTER_PAD, 0)
    countText:SetTextColor(0.7, 0.7, 0.7, 1)
    self.itemCountText = countText
end

local function NormalizeWishlistSearch(text)
    local normalized = addon:NormalizeSearchText(text)
    if normalized == "" then return nil end
    return normalized
end

local function GetColumnCount(container, tileSize)
    local width = container and container:GetWidth() or 0
    if width <= 0 then width = DEFAULT_WIDTH - PREVIEW_WIDTH - GRID_OUTER_PAD * 2 - 20 end
    return math.max(1, math.floor((width + GRID_CELL_GAP) / (tileSize + GRID_CELL_GAP)))
end

local SOURCE_ORDER = { "VENDORS", "QUESTS", "ACHIEVEMENTS", "DROPS", "PROFESSIONS", "OTHER" }
local SOURCE_LABEL_KEYS = {
    VENDORS = "PROGRESS_SOURCE_VENDORS",
    QUESTS = "PROGRESS_SOURCE_QUESTS",
    ACHIEVEMENTS = "PROGRESS_SOURCE_ACHIEVEMENTS",
    DROPS = "PROGRESS_SOURCE_DROPS",
    PROFESSIONS = "PROGRESS_SOURCE_PROFESSIONS",
    OTHER = "WISHLIST_GROUP_OTHER",
}

function WishlistFrame:OnSearchTextChanged(text)
    self:CancelSearchDebounce()
    self.searchDebounceTimer = C_Timer.NewTimer(CONSTS.TIMER.SEARCH_DEBOUNCE, function()
        self.searchDebounceTimer = nil
        self:ApplySearch(text)
    end)
end

function WishlistFrame:CancelSearchDebounce()
    if self.searchDebounceTimer then
        self.searchDebounceTimer:Cancel()
        self.searchDebounceTimer = nil
    end
end

function WishlistFrame:ApplySearch(text)
    self.searchText = NormalizeWishlistSearch(text)
    self:RefreshData()
end

function WishlistFrame:CreateGrid()
    local L = addon.L
    local db = GetWishlistDB()
    local savedSize = db and db.tileSize
    local isValidSize = savedSize and savedSize >= MIN_TILE_SIZE and savedSize <= MAX_TILE_SIZE
    self.tileSize = isValidSize and savedSize or DEFAULT_TILE_SIZE

    
    if self.tileSizeSlider then
        self.tileSizeSlider:SetValue(self.tileSize)
        self.tileSizeValueText:SetText(tostring(self.tileSize))
    end
    if self.groupBySourceCheck then
        self.groupBySourceCheck:SetChecked(db and db.groupBySource == true)
    end

    
    local container = CreateFrame("Frame", nil, self.frame)
    container:SetPoint("TOPLEFT", self.toolbar, "BOTTOMLEFT", GRID_OUTER_PAD, 0)
    container:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -3 - PREVIEW_WIDTH - GRID_OUTER_PAD, 3 + GRID_OUTER_PAD)
    self.gridContainer = container

    local containerBg = container:CreateTexture(nil, "BACKGROUND")
    containerBg:SetPoint("TOPLEFT", -7, 7)
    containerBg:SetPoint("BOTTOMRIGHT", 7, -7)
    containerBg:SetColorTexture(0.02, 0.02, 0.04, 0.75)

    local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT")
    scrollBox:SetPoint("BOTTOMRIGHT", -20, 0)
    self.scrollBox = scrollBox

    local scrollBar = CreateFrame("EventFrame", nil, container, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 4, 0)
    self.scrollBar = scrollBar

    addon:AttachGridResizeHandler(container, self)

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtentCalculator(function(_, elementData)
        return elementData.kind == "header" and (CONSTS.WISHLIST_GROUP_HEADER_H + GROUP_HEADER_BOTTOM_PAD) or (self.tileSize + GRID_CELL_GAP)
    end)

    view:SetElementInitializer("Frame", function(row, elementData)
        if not row.initialized then
            row.initialized = true
            row.tiles = {}

            local headerName = addon:CreateFontString(row, "OVERLAY", "GameFontNormal")
            headerName:SetPoint("LEFT", row, "LEFT", 4, 0)
            headerName:SetTextColor(unpack(COLORS.GOLD))
            addon:SetFontSize(headerName, 12, "")
            row.headerName = headerName

            local headerCount = addon:CreateFontString(row, "OVERLAY", "GameFontNormal")
            headerCount:SetPoint("RIGHT", row, "RIGHT", -6, 0)
            headerCount:SetTextColor(unpack(COLORS.TEXT_TERTIARY))
            addon:SetFontSize(headerCount, 11, "")
            row.headerCount = headerCount

            local divider = row:CreateTexture(nil, "ARTWORK")
            divider:SetPoint("BOTTOMLEFT", 4, GROUP_HEADER_BOTTOM_PAD)
            divider:SetPoint("BOTTOMRIGHT", -4, GROUP_HEADER_BOTTOM_PAD)
            divider:SetHeight(1)
            divider:SetColorTexture(0.25, 0.25, 0.28, 0.8)
            row.headerDivider = divider
        end

        local isHeader = elementData.kind == "header"
        row.headerName:SetShown(isHeader)
        row.headerCount:SetShown(isHeader)
        row.headerDivider:SetShown(isHeader)

        if isHeader then
            for _, tile in ipairs(row.tiles) do tile:Hide() end
            row.headerName:SetText(elementData.name or "")
            row.headerCount:SetText(string.format(L["WISHLIST_GROUP_HEADER_COUNT"], elementData.total or 0, elementData.owned or 0))
            return
        end

        local columns = #elementData.recordIDs
        for i = 1, columns do
            local tile = row.tiles[i]
            if not tile then
                tile = CreateFrame("Frame", nil, row, "BackdropTemplate")
                self:SetupTileFrame(tile, self.tileSize)
                row.tiles[i] = tile
            end
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1) * (self.tileSize + GRID_CELL_GAP), 0)
            tile:SetSize(self.tileSize, self.tileSize)

            self:BindTile(tile, elementData.recordIDs[i])
            tile:Show()
        end
        for i = columns + 1, #row.tiles do
            self:ResetTile(row.tiles[i])
            row.tiles[i]:Hide()
        end
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
    self.view = view

    self.dataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.dataProvider)

    addon:Debug("WishlistFrame row view created")
end

function WishlistFrame:ResetTile(tile)
    if tile.icon then
        tile.icon:SetTexture(nil)
        tile.icon:Show()
    end
    if tile.modelScene then
        local actor = tile.modelScene:GetActorByTag("decor")
        if actor then actor:ClearModel() end
        tile.modelScene:Hide()
    end
    if tile.placed then tile.placed:Hide() end
    if tile.quantity then
        tile.quantity:ClearAllPoints()
        tile.quantity:SetPoint("BOTTOMRIGHT", -4, 3)
        tile.quantity:Hide()
    end
    if tile.wishlistStar then tile.wishlistStar:Hide() end
    if tile.promoBadge then tile.promoBadge:Hide() end
    addon:ResetTileIconZoom(tile)
    addon:StopStarTwinkle(tile)
    tile:SetBackdropBorderColor(unpack(COLOR_BORDER_NORMAL))
    tile:SetBackdropColor(unpack(COLOR_BG_NORMAL))
    tile:SetScript("OnMouseDown", nil)
    tile:SetScript("OnEnter", nil)
    tile.recordID = nil
end

function WishlistFrame:BindTile(tile, recordID)
    self:ResetTile(tile)

    local record = addon:GetRecord(recordID)
    tile.recordID = recordID

    addon:SetupTileDisplay(tile, record, CAMERA_DISCARD)

    local showIndicators = addon.db and addon.db.settings.showCollectedIndicator
    if showIndicators and record and record.numPlaced and record.numPlaced > 0 then
        tile.placed:SetText(record.numPlaced)
        tile.placed:Show()
        tile.quantity:ClearAllPoints()
        tile.quantity:SetPoint("RIGHT", tile.placed, "LEFT", -5, 0)
    end

    if showIndicators and record and record.totalOwned and record.totalOwned > 0 then
        tile.quantity:SetText(record.totalOwned)
        tile.quantity:Show()
    end

    if tile.wishlistStar then tile.wishlistStar:Show() end
    if tile.promoBadge then tile.promoBadge:SetShown(addon:IsPromoDecor(recordID)) end

    if self.selectedRecordID == recordID then
        tile:SetBackdropBorderColor(unpack(COLORS.GOLD))
    end

    tile:SetScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            addon.ContextMenu:ShowForDecor(tile, recordID)
            return
        end
        if button == "LeftButton" and IsShiftKeyDown() then
            addon:SetWishlisted(recordID, false)
            addon:GetDecorLink(recordID, function(link)
                addon:Print(string.format(addon.L["WISHLIST_REMOVED"], link))
            end)
            return
        end
        self:SelectRecord(recordID)
    end)

    tile:SetScript("OnEnter", function(t)
        t:SetBackdropColor(unpack(COLOR_BG_HOVER))
        addon:StartTileIconZoom(t)
        local rec = addon:GetRecord(t.recordID)
        if not rec then return end

        self:ShowPreview(t.recordID)

        GameTooltip:SetOwner(t, "ANCHOR_RIGHT")
        GameTooltip:SetText(rec.name or addon.L["UNKNOWN"], 1, 1, 1)
        if rec.sourceText and rec.sourceText ~= "" then
            GameTooltip:AddLine(rec.sourceText, 0.8, 0.8, 0.8, true)
        end
        if rec.totalOwned and rec.totalOwned > 0 then
            GameTooltip:AddLine(string.format(addon.L["DETAILS_OWNED"], rec.totalOwned), unpack(COLOR_COLLECTED))
        end
        if rec.numPlaced and rec.numPlaced > 0 then
            GameTooltip:AddLine(string.format(addon.L["DETAILS_PLACED"], rec.numPlaced), 0.4, 0.8, 0.4)
        end
        GameTooltip:AddLine(addon.L["WISHLIST_SHIFT_CLICK"], 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
end

function WishlistFrame:SetupTileFrame(tile, tileSize)
    addon:SetupTileFrame(tile, tileSize, function(t)
        t:SetBackdropColor(unpack(COLOR_BG_NORMAL))
        GameTooltip:Hide()

        
        if WishlistFrame.selectedRecordID then
            WishlistFrame:ShowPreview(WishlistFrame.selectedRecordID)
        else
            WishlistFrame:ClearPreview()
        end
    end)
end

function WishlistFrame:CreatePreviewPanel()
    local L = addon.L

    
    local panel = CreateFrame("Frame", nil, self.frame)
    panel:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", -3, -3 - HEADER_HEIGHT - TOOLBAR_HEIGHT)
    panel:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -3, 3)
    panel:SetWidth(PREVIEW_WIDTH)
    self.previewPanel = panel

    
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 1)

    
    local divider = panel:CreateTexture(nil, "ARTWORK")
    divider:SetWidth(1)
    divider:SetPoint("TOPLEFT", 0, 0)
    divider:SetPoint("BOTTOMLEFT", 0, 0)
    divider:SetColorTexture(0.2, 0.2, 0.25, 1)

    
    local detailsArea = CreateFrame("Frame", nil, panel)
    detailsArea:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8)
    detailsArea:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -8)
    detailsArea:SetHeight(DETAILS_MIN_HEIGHT)  
    self.detailsArea = detailsArea

    
    local name = addon:CreateFontString(detailsArea, "OVERLAY", "GameFontNormalLarge")
    name:SetPoint("TOPLEFT", 0, 0)
    name:SetPoint("RIGHT", 0, 0)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(true)
    name:SetMaxLines(2)
    name:SetTextColor(1, 1, 1)
    self.detailsName = name

    
    local owned = addon:CreateFontString(detailsArea, "OVERLAY", "GameFontHighlight")
    owned:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -4)
    owned:SetTextColor(0.7, 0.7, 0.7)
    self.detailsOwned = owned

    
    local placed = addon:CreateFontString(detailsArea, "OVERLAY", "GameFontHighlight")
    placed:SetPoint("LEFT", owned, "RIGHT", 8, 0)
    placed:SetTextColor(0.4, 0.8, 0.4)
    self.detailsPlaced = placed

    
    local source = addon:CreateFontString(detailsArea, "OVERLAY", "GameFontHighlight")
    source:SetPoint("TOPLEFT", owned, "BOTTOMLEFT", 0, -8)
    source:SetPoint("RIGHT", detailsArea, "RIGHT", 0, 0)
    source:SetJustifyH("LEFT")
    source:SetWordWrap(true)
    source:SetTextColor(0.8, 0.8, 0.8)
    self.detailsSource = source

    
    self:CreateActionsRow(detailsArea, source)

    
    local placeholder = addon:CreateFontString(detailsArea, "OVERLAY", "GameFontNormal")
    placeholder:SetPoint("CENTER", detailsArea, "CENTER", 0, 0)
    placeholder:SetText(L["DETAILS_NO_SELECTION"])
    placeholder:SetTextColor(0.5, 0.5, 0.5)
    self.detailsPlaceholder = placeholder

    
    local modelArea = CreateFrame("Frame", nil, panel)
    modelArea:SetPoint("TOPLEFT", detailsArea, "BOTTOMLEFT", 0, -8)
    modelArea:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -8, 8)
    self.modelArea = modelArea

    
    local modelBg = modelArea:CreateTexture(nil, "BACKGROUND")
    modelBg:SetAllPoints()
    modelBg:SetColorTexture(0, 0, 0, 1)

    
    local modelScene = CreateFrame("ModelScene", nil, modelArea, "ModelSceneMixinTemplate")
    modelScene:SetPoint("TOP", modelArea, "TOP", 0, 0)
    modelScene:SetSize(MODEL_VIEWPORT_WIDTH, MODEL_VIEWPORT_HEIGHT)  
    modelScene:TransitionToModelSceneID(DEFAULT_SCENE_ID, CAMERA_IMMEDIATE, CAMERA_DISCARD, true)
    self.modelScene = modelScene

    
    
    modelArea:SetScript("OnSizeChanged", function(_, areaWidth, areaHeight)
        modelScene:SetSize(
            math.min(areaWidth, MODEL_VIEWPORT_WIDTH),
            math.min(areaHeight, MODEL_VIEWPORT_HEIGHT)
        )
    end)

    
    modelScene:EnableMouse(true)
    modelScene:EnableMouseWheel(true)
    modelScene:SetScript("OnMouseWheel", function(_, delta)
        local camera = modelScene:GetActiveCamera()
        if not camera or not camera.ZoomByPercent then return end
        camera:ZoomByPercent(delta * ZOOM_STEP)
    end)

    
    addon.Preview:CreateCameraUpdateDriver(modelScene)

    
    local fallback = CreateFrame("Frame", nil, modelArea)
    fallback:SetAllPoints()
    fallback:Hide()
    self.fallbackContainer = fallback

    local fallbackIcon = fallback:CreateTexture(nil, "ARTWORK")
    fallbackIcon:SetSize(64, 64)
    fallbackIcon:SetPoint("CENTER", 0, 20)
    self.fallbackIcon = fallbackIcon

    local fallbackMsg = addon:CreateFontString(fallback, "OVERLAY", "GameFontNormal")
    fallbackMsg:SetPoint("TOP", fallbackIcon, "BOTTOM", 0, -12)
    fallbackMsg:SetTextColor(0.5, 0.5, 0.5)
    self.fallbackMessage = fallbackMsg

    
    self:ClearPreview()
end

function WishlistFrame:CreateEmptyState()
    local L = addon.L

    local frame = CreateFrame("Frame", nil, self.gridContainer)
    frame:SetAllPoints()
    frame:SetFrameLevel(self.gridContainer:GetFrameLevel() + 5)
    frame:Hide()
    self.emptyState = frame

    
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 0.95)

    
    local msg = addon:CreateFontString(frame, "OVERLAY", "GameFontNormalLarge")
    msg:SetPoint("CENTER", 0, 20)
    msg:SetText(L["WISHLIST_EMPTY"])
    msg:SetTextColor(0.6, 0.6, 0.6, 1)
    self.emptyStateMsg = msg

    
    local desc = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    desc:SetPoint("TOP", msg, "BOTTOM", 0, -12)
    desc:SetText(L["WISHLIST_EMPTY_DESC"])
    desc:SetTextColor(0.5, 0.5, 0.5, 1)
    desc:SetWidth(300)
    self.emptyStateDesc = desc
end

function WishlistFrame:CreateResizeHandle()
    local GRIP_SIZE = 16
    local GRIP_FRAME_LEVEL_OFFSET = 20

    local grip = CreateFrame("Frame", nil, self.frame)
    grip:SetSize(GRIP_SIZE, GRIP_SIZE)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(self.frame:GetFrameLevel() + GRIP_FRAME_LEVEL_OFFSET)
    grip:EnableMouse(true)
    self.resizeGrip = grip

    local gripTex = grip:CreateTexture(nil, "OVERLAY")
    gripTex:SetAllPoints()
    gripTex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")

    grip:SetScript("OnEnter", function()
        gripTex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    end)

    grip:SetScript("OnLeave", function()
        gripTex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    end)

    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            self.frame:StartSizing("BOTTOMRIGHT", true)
        end
    end)

    grip:SetScript("OnMouseUp", function()
        self.frame:StopMovingOrSizing()
        self:SaveLayout()
    end)
end

function WishlistFrame:SetupESCHandling()
    local frame = self.frame

    frame:SetScript("OnKeyDown", function(f, key)
        if key == "ESCAPE" then
            f:SetPropagateKeyboardInput(false)
            WishlistFrame:Hide()
        else
            f:SetPropagateKeyboardInput(true)
        end
    end)
    frame:EnableKeyboard(true)
end





function WishlistFrame:CreateActionsRow(detailsArea, anchorElement)
    addon:CreateActionsRow(self, detailsArea, anchorElement, 8, 8)
end

function WishlistFrame:UpdateWishlistButton()
    if not self.wishlistButton then return end
    self.wishlistButton:UpdateState(self.currentRecordID)
end

function WishlistFrame:UpdateActionButtons(record)
    if not self.trackButton or not self.linkButton then return end

    self:UpdateWishlistButton()

    local canTrack = record and record.isTrackable
    addon:ApplyTrackButtonState(self.trackButton, canTrack, canTrack and addon:IsRecordTracked(record.recordID), false)

    self.linkButton:SetEnabled(record ~= nil)
end

function WishlistFrame:OnTrackButtonClick()
    local recordID = self.currentRecordID
    addon:ToggleTracking(recordID)

    
    local record = recordID and addon:GetRecord(recordID)
    if record then
        self:UpdateActionButtons(record)
    end
end

function WishlistFrame:OnLinkButtonClick()
    addon:InsertItemChatLink(self.currentRecordID)
end

function WishlistFrame:OnLinkButtonRightClick()
    addon:OpenItemWowheadURL(self.currentRecordID, self.linkButton)
end

function WishlistFrame:ShowTrackButtonTooltip(btn)
    local recordID = self.currentRecordID
    local record = recordID and addon:GetRecord(recordID)
    local L = addon.L

    if not record or not record.isTrackable then
        addon:ShowTrackTooltip(btn, L["ACTION_TRACK"], L["ACTION_TRACK_DISABLED_TOOLTIP"], 1, 0.5, 0.5)
    elseif addon:IsRecordTracked(recordID) then
        addon:ShowTrackTooltip(btn, L["ACTION_UNTRACK"], L["ACTION_UNTRACK_TOOLTIP"], 1, 1, 1)
    else
        addon:ShowTrackTooltip(btn, L["ACTION_TRACK"], L["ACTION_TRACK_TOOLTIP"], 1, 1, 1)
    end
end

function WishlistFrame:ShowLinkButtonTooltip(btn)
    addon:ShowActionLinkTooltip(btn)
end





local function AppendRows(elements, ids, columns)
    for i = 1, #ids, columns do
        local row = { kind = "row", recordIDs = {} }
        for col = 1, columns do
            row.recordIDs[col] = ids[i + col - 1]
        end
        elements[#elements + 1] = row
    end
end

function WishlistFrame:BuildWishlistElements(recordIDs)
    local L = addon.L
    local elements = {}
    local columns = GetColumnCount(self.gridContainer, self.tileSize)
    local db = GetWishlistDB()
    local grouped = db and db.groupBySource == true

    if not grouped then
        AppendRows(elements, recordIDs, columns)
        return elements
    end

    local groups = {}
    for _, key in ipairs(SOURCE_ORDER) do
        groups[key] = { ids = {}, owned = 0 }
    end

    for _, recordID in ipairs(recordIDs) do
        local sourceKind = addon:GetRecordSourceKind(recordID) or "OTHER"
        local group = groups[sourceKind] or groups.OTHER
        group.ids[#group.ids + 1] = recordID
        local record = addon:GetRecord(recordID)
        if record and record.isCollected then
            group.owned = group.owned + 1
        end
    end

    for _, key in ipairs(SOURCE_ORDER) do
        local group = groups[key]
        if group and #group.ids > 0 then
            local labelKey = SOURCE_LABEL_KEYS[key]
            elements[#elements + 1] = {
                kind = "header",
                name = L[labelKey] or labelKey,
                total = #group.ids,
                owned = group.owned,
            }
            AppendRows(elements, group.ids, columns)
        end
    end

    return elements
end

function WishlistFrame:RefreshData()
    if not self.scrollBox or not self.dataProvider then return end

    local L = addon.L
    local totalWishlist = addon:GetWishlistCount()
    local recordIDs = {}
    if addon.db and addon.db.wishlist then
        for recordID, isWishlisted in pairs(addon.db.wishlist) do
            local record = addon:ResolveRecord(recordID)
            if isWishlisted and record and addon:ShouldDisplayDecor(recordID, record) then
                local matchesSearch = true
                if self.searchText then
                    matchesSearch = record.name and strfind(addon:NormalizeSearchText(record.name), self.searchText, 1, true) ~= nil
                end
                if matchesSearch then
                    table.insert(recordIDs, recordID)
                end
            end
        end
    end

    table.sort(recordIDs, function(a, b)
        local recA = addon:GetRecord(a)
        local recB = addon:GetRecord(b)
        local nameA = recA and recA.name or ""
        local nameB = recB and recB.name or ""
        return nameA < nameB
    end)

    local isEmpty = #recordIDs == 0
    if self.emptyState then
        self.emptyState:SetShown(isEmpty)
        if self.emptyStateMsg and self.emptyStateDesc then
            if totalWishlist > 0 and self.searchText then
                self.emptyStateMsg:SetText(L["WISHLIST_NO_SEARCH_RESULTS"])
                self.emptyStateDesc:SetText(L["WISHLIST_NO_SEARCH_RESULTS_DESC"])
            else
                self.emptyStateMsg:SetText(L["WISHLIST_EMPTY"])
                self.emptyStateDesc:SetText(L["WISHLIST_EMPTY_DESC"])
            end
        end
    end
    if self.scrollBox then self.scrollBox:SetShown(not isEmpty) end
    if self.scrollBar then self.scrollBar:SetShown(not isEmpty) end

    if self.itemCountText then
        self.itemCountText:SetText(string.format(L["RESULT_COUNT_ALL"], #recordIDs))
    end

    local elements = self:BuildWishlistElements(recordIDs)
    self.dataProvider:Flush()
    if #elements > 0 then
        self.dataProvider:InsertTable(elements)
    end

    addon:Debug("WishlistFrame refreshed with " .. #recordIDs .. " items")
end
function WishlistFrame:SetTileSize(newSize)
    newSize = math.max(MIN_TILE_SIZE, math.min(MAX_TILE_SIZE, newSize))
    if newSize == self.tileSize then return end

    self.tileSize = newSize

    
    local db = GetWishlistDB()
    if db then
        db.tileSize = newSize
    end

    if self.resizeTimer then
        self.resizeTimer:Cancel()
        self.resizeTimer = nil
    end

    self:RefreshData()
    if self.scrollBox then
        self.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
    end
end

function WishlistFrame:SelectRecord(recordID)
    local prevSelected = self.selectedRecordID
    self.selectedRecordID = recordID
    self.currentRecordID = recordID  

    
    if self.scrollBox and self.view then
        self.scrollBox:ForEachFrame(function(row)
            if not row.tiles then return end

            for _, tile in ipairs(row.tiles) do
                if tile.recordID == recordID then
                    tile:SetBackdropBorderColor(unpack(COLORS.GOLD))
                elseif tile.recordID == prevSelected then
                    tile:SetBackdropBorderColor(unpack(COLOR_BORDER_NORMAL))
                end
            end
        end)
    end

    
    self:ShowPreview(recordID)
end





function WishlistFrame:RecalculateDetailsHeight()
    if not self.detailsArea then return end

    local AB = CONSTS.ACTION_BUTTON
    local height = DETAILS_PADDING  

    
    if self.detailsName:IsShown() then
        height = height + self.detailsName:GetStringHeight() + DETAILS_SPACING
    end

    
    if self.detailsOwned:IsShown() then
        height = height + self.detailsOwned:GetStringHeight() + DETAILS_PADDING
    end

    
    local sourceText = self.detailsSource:GetText()
    if self.detailsSource:IsShown() and sourceText and sourceText ~= "" then
        height = height + self.detailsSource:GetStringHeight() + DETAILS_PADDING
    end

    
    height = height + AB.HEIGHT + 4 + DETAILS_PADDING

    self.detailsArea:SetHeight(math.max(DETAILS_MIN_HEIGHT, height))
end


function WishlistFrame:ApplyOwnedPlacedCounts(record)
    local L = addon.L

    
    if record.totalOwned and record.totalOwned > 0 then
        self.detailsOwned:SetText(string.format(L["DETAILS_OWNED"], record.totalOwned))
        self.detailsOwned:SetTextColor(0.2, 0.8, 0.2)
    else
        self.detailsOwned:SetText(L["DETAILS_NOT_OWNED"])
        self.detailsOwned:SetTextColor(0.6, 0.6, 0.6)
    end
    self.detailsOwned:Show()

    
    if record.numPlaced and record.numPlaced > 0 then
        self.detailsPlaced:SetText(string.format(L["DETAILS_PLACED"], record.numPlaced))
        self.detailsPlaced:Show()
    else
        self.detailsPlaced:Hide()
    end
end

function WishlistFrame:UpdateOwnershipDetails(record)
    self:ApplyOwnedPlacedCounts(record)

    
    self:UpdateActionButtons(record)

    
    self:RecalculateDetailsHeight()
end



local function RefreshPreviewForNativeSourceItem(itemID)
    if WishlistFrame.pendingNativeSourceItemID ~= itemID then return end
    local currentRecordID = WishlistFrame.currentRecordID
    if not currentRecordID then return end

    if WishlistFrame.frame and WishlistFrame.frame:IsShown() then
        WishlistFrame:ShowPreview(currentRecordID)
    else
        
        WishlistFrame.previewNameArrivedWhileHidden = true
    end
end

function WishlistFrame:ShowPreview(recordID)
    
    if not self.frame or not self.frame:IsShown() then return end

    local L = addon.L
    local record = addon:GetRecord(recordID)

    if not record then
        self:ClearPreview()
        return
    end

    
    self.currentRecordID = recordID

    
    self.detailsPlaceholder:Hide()

    
    self.detailsName:SetText(record.name or L["UNKNOWN"])
    self.detailsName:Show()

    self:ApplyOwnedPlacedCounts(record)

    
    self.pendingNativeSourceItemID = nil
    if record.sourceText and record.sourceText ~= "" then
        local sourceText, pendingItemID = addon:FormatNativeSourceText(record)
        self.detailsSource:SetText(sourceText)
        self.pendingNativeSourceItemID = pendingItemID
        if pendingItemID then
            addon:RequestNativeSourceItemCostName(pendingItemID, RefreshPreviewForNativeSourceItem)
        end
    else
        self.detailsSource:SetText(L["DETAILS_SOURCE_UNKNOWN"])
    end
    self.detailsSource:Show()

    
    self:UpdateActionButtons(record)

    
    self:RecalculateDetailsHeight()

    
    if not record.modelAsset then
        self:ShowFallback(L["PREVIEW_NO_MODEL"], record.icon, record.iconType)
        return
    end

    
    local sceneID = record.modelSceneID or SCENE_PRESETS[record.size] or DEFAULT_SCENE_ID
    self.modelScene:TransitionToModelSceneID(sceneID, CAMERA_IMMEDIATE, CAMERA_DISCARD, true)

    
    local camera = self.modelScene:GetActiveCamera()
    if camera then
        addon.Preview:ConfigureOrbitCameraControls(camera)
    end

    local actor = self.modelScene:GetActorByTag("decor") or self.modelScene:GetActorByTag("item")
    if not actor then
        self:ShowFallback(L["PREVIEW_ERROR"], record.icon, record.iconType)
        return
    end

    actor:SetPreferModelCollisionBounds(true)
    actor:SetModelByFileID(record.modelAsset)

    self.fallbackContainer:Hide()
    self.modelScene:Show()
end

function WishlistFrame:ShowFallback(message, icon, iconType)
    if self.modelScene then self.modelScene:Hide() end

    if icon then
        addon:SetIcon(self.fallbackIcon, icon, iconType)
    end
    self.fallbackIcon:SetShown(icon ~= nil)

    self.fallbackMessage:SetText(message or "")
    self.fallbackContainer:Show()
end

function WishlistFrame:ClearPreview()
    
    self.currentRecordID = nil

    
    self.detailsPlaceholder:Show()
    self.detailsName:Hide()
    self.detailsOwned:Hide()
    self.detailsPlaced:Hide()
    self.detailsSource:Hide()

    
    self:UpdateWishlistButton()
    addon:ApplyTrackButtonState(self.trackButton, false, false, false)
    self.linkButton:SetEnabled(false)

    
    if self.modelScene then
        local actor = self.modelScene:GetActorByTag("decor") or self.modelScene:GetActorByTag("item")
        if actor then actor:ClearModel() end
        self.modelScene:Hide()
    end
    self.fallbackContainer:Hide()

    
    self.detailsArea:SetHeight(DETAILS_MIN_HEIGHT)
end





function WishlistFrame:Show()
    if InCombatLockdown() then
        addon:Print(addon.L["COMBAT_LOCKDOWN_MESSAGE"])
        return false
    end

    if not self.frame then
        self:Create()
    end

    self:RefreshData()

    
    if self.selectedRecordID and not addon:IsWishlisted(self.selectedRecordID) then
        self.selectedRecordID = nil
        self:ClearPreview()
    end

    self.frame:Show()
    self.frame:Raise()

    
    if self.previewNameArrivedWhileHidden then
        self.previewNameArrivedWhileHidden = nil
        if self.currentRecordID then
            self:ShowPreview(self.currentRecordID)
        end
    end

    return true
end

function WishlistFrame:Hide()
    if not self.frame then return end

    
    self:CancelTimers()
    self.frame:Hide()
end

function WishlistFrame:CancelTimers()
    if self.tileSizeSlider and self.tileSizeSlider.debounceTimer then
        self.tileSizeSlider.debounceTimer:Cancel()
        self.tileSizeSlider.debounceTimer = nil
    end
    self:CancelSearchDebounce()
    if self.resizeTimer then
        self.resizeTimer:Cancel()
        self.resizeTimer = nil
    end
end

function WishlistFrame:Toggle()
    if self.frame and self.frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function WishlistFrame:IsShown()
    return self.frame and self.frame:IsShown()
end

function WishlistFrame:SaveLayout()
    local db = GetWishlistDB()
    if not db or not self.frame then return end

    
    addon:SaveFramePosition(self.frame, "wishlistUI")

    
    local width, height = self.frame:GetSize()
    if width and height then
        db.size = { width = width, height = height }
    end
end

function WishlistFrame:RestoreLayout()
    local db = GetWishlistDB()
    if not db or not self.frame then return end

    local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()

    
    if db.position then
        local pos = db.position
        self.frame:ClearAllPoints()
        self.frame:SetPoint(pos.point, UIParent, pos.relativePoint or "CENTER", pos.xOfs or 0, pos.yOfs or 0)
    end

    
    local size = db.size or {}
    local w = math.min(math.max(size.width or DEFAULT_WIDTH, MIN_WIDTH), screenWidth)
    local h = math.min(math.max(size.height or DEFAULT_HEIGHT, MIN_HEIGHT), screenHeight)
    self.frame:SetSize(w, h)
    self.frame:SetResizeBounds(MIN_WIDTH, MIN_HEIGHT, screenWidth, screenHeight)
end






local function RefreshCurrentActionButtons()
    if not WishlistFrame:IsShown() or not WishlistFrame.currentRecordID then return end
    local record = addon:GetRecord(WishlistFrame.currentRecordID)
    if record then
        WishlistFrame:UpdateActionButtons(record)
    end
end


addon:RegisterInternalEvent("WISHLIST_CHANGED", function(recordID, isWishlisted)
    if WishlistFrame:IsShown() then
        WishlistFrame:RefreshData()

        local removedSelectedRecord = not isWishlisted and WishlistFrame.selectedRecordID == recordID
        local removedCurrentPreview = not isWishlisted and WishlistFrame.currentRecordID == recordID

        if removedSelectedRecord or removedCurrentPreview then
            WishlistFrame.selectedRecordID = nil
            WishlistFrame:ClearPreview()
        elseif WishlistFrame.currentRecordID == recordID then
            
            WishlistFrame:UpdateWishlistButton()
        end
    end
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function(recordID)
    if WishlistFrame:IsShown() then
        WishlistFrame:RefreshData()
        if WishlistFrame.currentRecordID
            and (not recordID or WishlistFrame.currentRecordID == recordID)
            and not addon:ShouldDisplayDecor(WishlistFrame.currentRecordID) then
            WishlistFrame:SelectRecord(nil)
        end
    end
end)


addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID)
    if not WishlistFrame:IsShown() then return end

    
    local db = GetWishlistDB()
    if db and db.groupBySource == true then
        WishlistFrame:RefreshData()
    elseif WishlistFrame.scrollBox and WishlistFrame.view then
        WishlistFrame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
    end

    
    if WishlistFrame.currentRecordID then
        if recordID ~= nil and recordID ~= WishlistFrame.currentRecordID then return end
        local record = addon:GetRecord(WishlistFrame.currentRecordID)
        if record then
            WishlistFrame:UpdateOwnershipDetails(record)
        end
    end
end)


addon:RegisterInternalEvent("TRACKING_CHANGED", function(recordID)
    if WishlistFrame.currentRecordID == recordID then
        RefreshCurrentActionButtons()
    end
end)
