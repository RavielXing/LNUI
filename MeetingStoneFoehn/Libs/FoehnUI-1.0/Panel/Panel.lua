local UI = LibStub('FoehnUI-1.0')

local NATIVE_TEMPLATE = 'FoehnUIPanelNativeTemplate'
local PanelMixin = UI:NewMixin('PanelMethods')

local DEFAULT_TOP, DEFAULT_BOTTOM = 60, 26
local DEFAULT_PADDING = 10
local TAB_LEFT, TAB_DROP = 10, -30
local TITLE_Y = -4
local CLOSE_X = -1
local ROCK_SUBLEVEL = -6

local SOLID_FRAME = { 0.045, 0.04, 0.035, 1 }
local SOLID_TITLE = { 0.09, 0.085, 0.075, 1 }
local SOLID_EDGE = { 0.28, 0.24, 0.18, 1 }
local SOLID_INSET = { 0.02, 0.02, 0.025, 0.95 }
local FRAME_ART_KEYS = { 'Bg', 'TitleBg', 'TopTileStreaks', 'TopLeftCorner', 'TopRightCorner', 'TopBorder',
    'BotLeftCorner', 'BotRightCorner', 'BottomBorder', 'LeftBorder', 'RightBorder' }

local function OnShow(self)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
    if not self.selectedPage and self.pages[1] then
        self:SelectTab(1)
    else
        self:LayoutTabs()
    end
end

local function OnHide()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
end

local function CloseOnClick(button)
    button:GetParent():Hide()
end

local function Solid(frame, layer, color, sublevel)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])
    return texture
end

local function Edge(frame, point1, point2, x, y, vertical)
    local edge = Solid(frame, 'OVERLAY', SOLID_EDGE)
    edge:SetPoint(point1, x, y)
    edge:SetPoint(point2, x, y)
    if vertical then
        edge:SetWidth(1)
    else
        edge:SetHeight(1)
    end
end

local function UseSolidArt(self)
    for _, key in ipairs(FRAME_ART_KEYS) do
        local region = self[key]
        if region then
            region:Hide()
        end
    end
    local inset = self.Inset
    if inset.Bg then
        inset.Bg:Hide()
    end
    if inset.NineSlice then
        inset.NineSlice:Hide()
    end

    local bg = Solid(self, 'BACKGROUND', SOLID_FRAME, -8)
    bg:SetPoint('TOPLEFT', 2, -21)
    bg:SetPoint('BOTTOMRIGHT', -2, 2)
    local title = Solid(self, 'BACKGROUND', SOLID_TITLE, -7)
    title:SetPoint('TOPLEFT', 2, -1)
    title:SetPoint('TOPRIGHT', -2, -1)
    title:SetHeight(20)
    Edge(self, 'TOPLEFT', 'TOPRIGHT', 0, 0)
    Edge(self, 'BOTTOMLEFT', 'BOTTOMRIGHT', 0, 0)
    Edge(self, 'TOPLEFT', 'BOTTOMLEFT', 0, 0, true)
    Edge(self, 'TOPRIGHT', 'BOTTOMRIGHT', 0, 0, true)
    Solid(inset, 'BACKGROUND', SOLID_INSET, -4):SetAllPoints(inset)

    if not self.TitleText then
        self.TitleText = self:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
    end
    if not self.CloseButton then
        local close = CreateFrame('Button', nil, self)
        close:SetSize(24, 24)
        close:SetNormalFontObject('GameFontNormal')
        close:SetText('X')
        self.CloseButton = close
    end
end

function PanelMixin:Constructor()
    local native = self:GetInherit() == NATIVE_TEMPLATE
    self.nativeUI = native

    self:EnableMouse(true)
    self:SetToplevel(true)
    self:SetSize(338, 424)

    if not native and UI:IsArtMissing('panel') then
        UseSolidArt(self)
    else
        self.Bg:SetDrawLayer('BACKGROUND', ROCK_SUBLEVEL)
    end
    if native then
        self.titleText = self.TitleContainer.TitleText
    else
        self.titleText = self.TitleText
        self.TitleText:SetPoint('TOP', 0, TITLE_Y)
        self.CloseButton:SetPoint('TOPRIGHT', CLOSE_X, 0)
    end
    self.CloseButton:SetScript('OnClick', CloseOnClick)

    self:SetTopHeight(DEFAULT_TOP)
    self:SetBottomHeight(DEFAULT_BOTTOM)

    local tabRow = CreateFrame('Frame', nil, self)
    tabRow:SetSize(1, 1)
    tabRow:SetPoint('BOTTOMLEFT', self, 'BOTTOMLEFT', TAB_LEFT, TAB_DROP)
    self.tabRow = tabRow
    self.tabs = {}
    self.pages = {}
    self.onPickTab = function(index)
        self:SelectTab(index)
    end

    self:SetScript('OnShow', OnShow)
    self:SetScript('OnHide', OnHide)
end

function PanelMixin:SetText(text)
    self.titleText:SetText(text)
end

function PanelMixin:GetText()
    return self.titleText:GetText()
end

function PanelMixin:SetTopHeight(height)
    self.topHeight = height
    self.Inset:SetPoint('TOPLEFT', 4, -height)
end

function PanelMixin:SetBottomHeight(height)
    self.bottomHeight = height
    self.Inset:SetPoint('BOTTOMRIGHT', -6, height)
end

function PanelMixin:GetTopHeight()
    return self.topHeight
end

function PanelMixin:GetBottomHeight()
    return self.bottomHeight
end

function PanelMixin:SetTabStyle(style)
    if style ~= 'BOTTOM' then
        error(('FoehnUI Panel: unsupported tab style "%s"'):format(tostring(style)), 2)
    end
end

function PanelMixin:EnableUIPanel(flag)
    self:SetPoint('CENTER')
    self:Hide()
    flag = flag and true or false
    self:SetAttribute('UIPanelLayout-defined', flag)
    self:SetAttribute('UIPanelLayout-enabled', flag)
    self:SetAttribute('UIPanelLayout-whileDead', flag)
    self:SetAttribute('UIPanelLayout-area', flag and 'left' or nil)
    self:SetAttribute('UIPanelLayout-pushable', flag and 1 or nil)
end

local function FindPage(pages, key, field)
    for i = 1, #pages do
        if pages[i][field] == key then
            return i
        end
    end
end

function PanelMixin:RegisterPanel(name, panel, padding, topHeight, bottomHeight)
    local after
    if type(padding) == 'table' then
        local opts = padding
        padding, topHeight, bottomHeight, after = opts.padding, opts.topHeight, opts.bottomHeight, opts.after
    end
    local pages = self.pages
    if FindPage(pages, name, 'name') then
        error(('FoehnUI Panel: a page named "%s" is already registered'):format(tostring(name)), 2)
    end

    local page = {
        name = name,
        panel = panel,
        topHeight = topHeight or self:GetTopHeight(),
        bottomHeight = bottomHeight or self:GetBottomHeight(),
    }
    local at = after and FindPage(pages, after, 'name')
    tinsert(pages, at and at + 1 or #pages + 1, page)

    UI:Embed(panel, 'Owner')
    panel:SetOwner(self)
    panel:Hide()
    panel:SetParent(self.Inset)
    panel:ClearAllPoints()
    padding = padding or DEFAULT_PADDING
    panel:SetPoint('TOPLEFT', padding, -padding)
    panel:SetPoint('BOTTOMRIGHT', -padding, padding)
    panel:SetFrameLevel(self.Inset:GetFrameLevel() + 1)

    self:LayoutTabs()
    return page
end

function PanelMixin:GetTab(index)
    local tab = self.tabs[index]
    if not tab then
        local class = 'TabButton'
        if self.nativeUI and not UI:IsArtMissing('tabNative') then
            class = 'TabButtonNative'
        end
        tab = UI:GetClass(class):New(self.tabRow)
        tab:Bind(index, self.onPickTab)
        self.tabs[index] = tab
    end
    return tab
end

function PanelMixin:LayoutTabs()
    local pages, selected = self.pages, self.selectedPage
    local previous
    for i = 1, #pages do
        local tab = self:GetTab(i)
        tab:SetText(pages[i].name)
        tab:SetActive(pages[i] == selected)
        tab:ClearAllPoints()
        if previous then
            tab:SetPoint('BOTTOMLEFT', previous, 'BOTTOMRIGHT')
        else
            tab:SetPoint('BOTTOMLEFT', self.tabRow, 'BOTTOMLEFT')
        end
        tab:Show()
        previous = tab
    end
end

function PanelMixin:SelectTab(index)
    local pages = self.pages
    local target = pages[index]
    if not target then
        return
    end
    self.selectedPage = target
    for i = 1, #pages do
        local page = pages[i]
        if page == target then
            self.Inset:Show()
            self:SetTopHeight(page.topHeight)
            self:SetBottomHeight(page.bottomHeight)
            page.panel:Show()
        else
            page.panel:Hide()
        end
    end
    self:LayoutTabs()
end

function PanelMixin:SelectPanel(panel)
    local index = FindPage(self.pages, panel, 'panel')
    if index then
        self:SelectTab(index)
    end
end

function PanelMixin:GetSelectedPanel()
    return self.selectedPage and self.selectedPage.panel
end

function PanelMixin:FlashTabByPanel(panel, flag)
    local index = FindPage(self.pages, panel, 'panel')
    if index then
        self:GetTab(index):SetFlashing(flag and true or false)
    end
end

local SPECIAL_NAME = 'FoehnUISpecialFrames'
local specialPanels = {}

local Closer = {}

function Closer:IsShown()
    if UI.dialogOpen then
        return false
    end
    for frame in pairs(specialPanels) do
        if frame:IsShown() then
            return true
        end
    end
    return false
end

function Closer:Hide()
    for frame in pairs(specialPanels) do
        if frame:IsShown() then
            frame:Hide()
        end
    end
end

function UI:RegisterUIPanel(frame)
    if not _G[SPECIAL_NAME] then
        _G[SPECIAL_NAME] = Closer
        tinsert(UISpecialFrames, SPECIAL_NAME)
    end
    specialPanels[frame] = true
end

UI:NewClass('Panel', 'Frame.FoehnUIPanelTemplate', 'PanelMethods')
UI:NewClass('PanelNative', 'Frame.FoehnUIPanelNativeTemplate', 'PanelMethods')
