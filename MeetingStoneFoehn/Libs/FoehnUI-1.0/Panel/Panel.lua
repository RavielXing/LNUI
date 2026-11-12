-- 主窗：外框用暴雪的窗口模板（见Panel.xml），老UI是BasicFrameTemplate，新UI是PortraitFrameTemplate；
-- 中间一块内嵌底（Inset），底下一排页签。两个类共用下面这套方法。
-- 各页面用RegisterPanel登记进来，点页签切换；每页可以有自己的上下留白（内嵌底跟着挪）。
-- 只服务集合石：页签只有窗口底下这一种，页面登记只认业务用到的几种参数。
local UI = LibStub('FoehnUI-1.0')

local NATIVE_TEMPLATE = 'FoehnUIPanelNativeTemplate'
local PanelMixin = UI:NewMixin('PanelMethods')

local DEFAULT_TOP, DEFAULT_BOTTOM = 60, 26
local DEFAULT_PADDING = 10
-- 页签排在窗口底边下面：第一颗的左下角离窗口左下角(10, -30)。
local TAB_LEFT, TAB_DROP = 10, -30
-- 标题字和关闭钮的位置按集合石一直以来的样子摆（暴雪模板里标题偏左6、关闭钮偏右2）。
local TITLE_Y = -4
local CLOSE_X = -1
-- 暴雪模板把石头底放在BACKGROUND子层-1，比内嵌底的大理石底（-5）高，会把它盖住；压到-6，跟暴雪带内嵌底的窗口一样。
local ROCK_SUBLEVEL = -6

-- 主窗靠的暴雪件（Art.lua里兜底为panel的那些）缺了时，整窗换成纯色：窗口底、标题条、1像素边、内嵌底。
-- 缺件时铺一层纯色；平时一张纹理都不多。
local SOLID_FRAME = { 0.045, 0.04, 0.035, 1 }
local SOLID_TITLE = { 0.09, 0.085, 0.075, 1 }
local SOLID_EDGE = { 0.28, 0.24, 0.18, 1 }
local SOLID_INSET = { 0.02, 0.02, 0.025, 0.95 }
-- 要藏掉的暴雪件（BasicFrameTemplate里的子键）
local FRAME_ART_KEYS = { 'Bg', 'TitleBg', 'TopTileStreaks', 'TopLeftCorner', 'TopRightCorner', 'TopBorder',
    'BotLeftCorner', 'BotRightCorner', 'BottomBorder', 'LeftBorder', 'RightBorder' }

local function OnShow(self)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
    -- 头一回打开时还没选过页，默认第一页；开着的时候用代码选过的，保持那一页。
    if not self.selectedPage and self.pages[1] then
        self:SelectTab(1)
    else
        self:LayoutTabs()
    end
end

local function OnHide()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
end

-- 关闭钮只藏自己这个窗口，不走暴雪的HideUIPanel（窗口没进暴雪的面板管理，战斗里调它还会被拦）。
local function CloseOnClick(button)
    button:GetParent():Hide()
end

local function Solid(frame, layer, color, sublevel)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])
    return texture
end

-- 一条1像素的边：贴着窗口的哪条边（point1、point2）、往外挪多少。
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

-- 换纯色：藏掉暴雪的件，铺自己的色块。模板整个缺了时连标题字和关闭钮都没有，补两个最简单的。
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
        -- PortraitFrameTemplate把标题放在TitleContainer里，位置由暴雪摆好，别再动。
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

-- 内嵌底离窗口上下边的距离。切页时按那一页登记的值重设。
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

-- 只有'BOTTOM'一种（页签挂在窗口底下）；留着这个方法是业务建窗时会调。
function PanelMixin:SetTabStyle(style)
    if style ~= 'BOTTOM' then
        error(('FoehnUI Panel: unsupported tab style "%s"'):format(tostring(style)), 2)
    end
end

-- 居中、先藏起来，按flag打开或关掉暴雪UI面板布局那几个属性（ShowUIPanel会看）。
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

-- 两种写法：
--   RegisterPanel(名字, 页面, 内边距, 上留白, 下留白)，后三个可省；
--   RegisterPanel(名字, 页面, {after = 另一页的名字, padding=, topHeight=, bottomHeight=})。
-- 省掉的上下留白取登记那一刻窗口的值；内边距默认10。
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

-- 按登记顺序从左往右排，每颗按字宽定宽。选中哪页按页记，中间插进来新页也不会跑偏。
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

-- 切到第index页：内嵌底按这页的留白挪好，这页显示、别的页藏起来。重复选同一页也照走一遍。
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

-- Esc关窗：暴雪按名字遍历UISpecialFrames，挨个问IsShown、是就Hide。
-- 往里放一个假的“窗口”代表所有登记过的面板，问它时看有没有开着的，叫它藏时把开着的都藏掉。
-- 面板本身不用起全局名字。
local SPECIAL_NAME = 'FoehnUISpecialFrames'
local specialPanels = {}

local Closer = {}

function Closer:IsShown()
    -- 对话框开着时Esc只关对话框；CloseSpecialWindows会把所有special frame都藏掉，这里让主窗让位。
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

-- 两个类只差外框模板，方法都在PanelMethods里；建窗时按设置选一个。
UI:NewClass('Panel', 'Frame.FoehnUIPanelTemplate', 'PanelMethods')
UI:NewClass('PanelNative', 'Frame.FoehnUIPanelNativeTemplate', 'PanelMethods')
