-- 弹出菜单（下拉框的菜单、右键菜单）。一级菜单带着自己的各级子菜单（chain[1]是自己，chain[n]是第n级），
-- 子菜单第一次用到时才建。样式两种：'MENU'是提示框那种细边（右键菜单），不写是对话框那种粗边（下拉框）。
-- 菜单表每一项的字段（都可选）：
--   text、value、checkable、isNotRadio、checked、disabled、isTitle、isSeparator、hidden、fontObject
--   hasArrow + menuTable：二级菜单（悬停展开）
--   func(主人, 这一项, 菜单, 勾选态)：点了调；带confirm就先弹询问框（confirmInput给输入框宽度时弹输入框），
--     确认后按弹窗的回调格式调func(是否确定, 输入的字, 主人, 这一项)；confirmKey、confirmDefault、confirmMaxBytes照传给弹窗
--   notClickable：点了什么都不做；keepShownOnClick：点了不收起；refreshParentOnClick：点了刷新上一级
--   actionOnly：只是动作，不当成选中值：不交给有SetItem的主人，点了把整条菜单收起
--   tooltipTitle、tooltipText、tooltipMore(提示框, 这一项)、tooltipOnButton、tooltipWhileDisabled：悬停提示
-- checked、disabled、hidden、fontObject可以是函数，调用时传(这一项, 主人)；text是函数时传(主人)。
-- 主人有SetItem方法（下拉框）的话，点了把这一项交给它。
local UI = LibStub('FoehnUI-1.0')

local type, select, max, tremove = type, select, math.max, table.remove

local DropMenu = UI:NewClass('DropMenu', UI:GetClass('MenuList'))

-- 菜单项高：比暴雪默认的16高两成（252口径），只管菜单。
local ITEM_HEIGHT = 19.2
local MENU_PADDING = 15
local LIST_PADDING_X, LIST_PADDING_Y = 18, 15
local SUBMENU_Y = 10
local SUBMENU_LEVEL_GAP = 5
-- 跟着鼠标打开时，菜单左上角相对鼠标的偏移。
local CURSOR_X, CURSOR_Y = 20, -2
local DEFAULT_SCALE = 1

local MENU_BACKDROP = {
    bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
    edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
    edgeSize = 16, tileSize = 16, tile = true,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
}
local LIST_BACKDROP = {
    bgFile = [[Interface\DialogFrame\UI-DialogBox-Background-Dark]],
    edgeFile = [[Interface\DialogFrame\UI-DialogBox-Border]],
    edgeSize = 32, tileSize = 32, tile = true,
    insets = { left = 11, right = 12, top = 12, bottom = 9 },
}

-- 所有一级菜单。开一个就把别的收掉。
local topMenus = {}

-- 展开/收起的过渡（Tween.lua）：淡入加一小段位移，收起反向；动画关着时当场到位。
-- 位移按菜单往哪边开：往下开的从上面落下来，往上开的从下面升上来，子菜单从上一级那边滑出来。
local FADE_SHIFT = 6
local FADE_OPEN_TIME = 0.18
local FADE_CLOSE_TIME = 0.12

-- 菜单缩放跟主面板一致，由插件告诉本库怎么取（本库不读插件的设置）。没告诉就是1。
local scaleSource

function UI:SetMenuScaleSource(source)
    scaleSource = source
end

local function Resolve(value, item, owner)
    if type(value) == 'function' then
        return value(item, owner)
    end
    return value
end

-- 屏幕宽高换成这个框自己的坐标单位：菜单、主人都可能带着插件的缩放，GetScreenWidth给的是UIParent的单位。
local function ScreenSize(frame)
    local ratio = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
    return GetScreenWidth() * ratio, GetScreenHeight() * ratio
end

-- 菜单表可以直接给，也可以给一个现生成的函数。
local function MenuTableOf(source)
    if type(source) == 'function' then
        source = source()
    end
    return type(source) == 'table' and source or nil
end

local function DropHidden(menuTable, owner)
    local i = #menuTable
    while i > 0 do
        local item = menuTable[i]
        if Resolve(item.hidden, item, owner) then
            tremove(menuTable, i)
        end
        i = i - 1
    end
end

-- 一级菜单的“鼠标在不在菜单上”要看整条链：指着子菜单时一级菜单不能收。
local function ChainMouseOver(controller)
    for _, menu in ipairs(controller:GetParent().chain) do
        if menu:IsMouseOver() then
            return true
        end
    end
    return false
end

-- 暴雪自己的老式下拉菜单开着时收掉我们的，两个菜单别叠在一起。
local function BlizzardMenuShown()
    return DropDownList1 and DropDownList1:IsVisible()
end

function DropMenu:Constructor(_, style, withOtherMenu, chain, level)
    level = level or 1
    self.level = level
    self.style = style
    self.withOtherMenu = withOtherMenu
    self.chain = chain or { self }

    local native = not UI:IsArtMissing('boxNative')
    if native then
        local art = CreateFrame('Frame', nil, self, 'TooltipBackdropTemplate')
        art:SetAllPoints()
        art:SetFrameLevel(self:GetFrameLevel())
        art:EnableMouse(false)
        UI:ApplyDarkTooltipStyle(art)
        self.NativeBackdrop = art
        self:SetBackdrop(nil)
    end

    if style == 'MENU' then
        self:SetPadding(MENU_PADDING)
        if not native then
            self:SetBackdrop(MENU_BACKDROP)
            self:SetBackdropBorderColor(TOOLTIP_DEFAULT_COLOR.r, TOOLTIP_DEFAULT_COLOR.g, TOOLTIP_DEFAULT_COLOR.b)
            self:SetBackdropColor(TOOLTIP_DEFAULT_BACKGROUND_COLOR.r, TOOLTIP_DEFAULT_BACKGROUND_COLOR.g, TOOLTIP_DEFAULT_BACKGROUND_COLOR.b)
        end
    else
        self:SetPadding(LIST_PADDING_X, LIST_PADDING_X, LIST_PADDING_Y, LIST_PADDING_Y)
        if not native then
            self:SetBackdrop(LIST_BACKDROP)
        end
    end

    self:Hide()
    self:SetSize(100, 100)
    self:SetItemClass(UI:GetClass('DropMenuItem'))
    self:SetItemHeight(ITEM_HEIGHT)
    self:SetAutoSize(true)
    self:SetClampedToScreen(true)
    self:SetFrameStrata('FULLSCREEN_DIALOG')
    self:EnableMouse(true)
    self:SetCallback('OnItemFormatted', self.OnItemFormatted)
    self:SetCallback('OnItemClick', self.OnItemClick)
    self:SetCallback('OnItemEnter', self.OnItemEnter)
    self:SetCallback('OnItemLeave', self.OnItemLeave)
    self:SetScript('OnShow', self.OnShow)
    self:SetScript('OnHide', self.OnHide)

    if level == 1 then
        topMenus[#topMenus + 1] = self
        local controller = UI:GetClass('AutoHideController'):New(self)
        controller.IsMenuOver = ChainMouseOver
        if not withOtherMenu then
            controller:SetCallback('OnUpdateCheck', BlizzardMenuShown)
        end
        self.AutoHide = controller
    else
        self:SetCallback('OnRefresh', self.PlaceSubMenu)
        self:SetFrameLevel(self.chain[level - 1]:GetFrameLevel() + SUBMENU_LEVEL_GAP)
    end
    UI:ApplyFont(self, true)
end

function DropMenu:GetLevel()
    return self.level
end

-- 按进度摆：透明度，锚点按记下的原锚点加偏移重挂（到1就是原锚点，可点区域跟看到的一致）。
local function StepFade(menu, value)
    menu:SetAlpha(value)
    local point = menu.anchorPoint
    if point then
        local left = 1 - value
        menu:ClearAllPoints()
        menu:SetPoint(point, menu.anchorTo, menu.anchorToPoint,
            menu.anchorX + menu.shiftX * left, menu.anchorY + menu.shiftY * left)
    end
end

local function DoneFade(menu, value)
    if value <= 0 then
        menu:Hide()
        menu.closing = nil
    end
end

function DropMenu:GetFadeTween()
    local tween = self.fadeTween
    if not tween then
        tween = UI:NewTween(self, self, StepFade, DoneFade, self:IsShown() and 1 or 0)
        self.fadeTween = tween
    end
    return tween
end

-- 菜单挂锚点都走这里（参数同SetPoint）：记下原锚点和位移方向，按当前进度挂上去。
function DropMenu:SetAnchor(point, relativeTo, relativePoint, x, y)
    if type(relativeTo) == 'number' then
        relativeTo, relativePoint, x, y = nil, nil, relativeTo, relativePoint
    end
    self.anchorPoint, self.anchorTo, self.anchorToPoint = point, relativeTo, relativePoint or point
    self.anchorX, self.anchorY = x or 0, y or 0
    if self.level > 1 then
        self.shiftX, self.shiftY = point == 'TOPRIGHT' and FADE_SHIFT or -FADE_SHIFT, 0
    elseif point == 'BOTTOMLEFT' or point == 'BOTTOM' or point == 'BOTTOMRIGHT' then
        self.shiftX, self.shiftY = 0, -FADE_SHIFT
    else
        self.shiftX, self.shiftY = 0, FADE_SHIFT
    end
    StepFade(self, self:GetFadeTween():GetValue())
end

-- 开着：显示着而且不是正在收。
function DropMenu:IsOpen()
    return self:IsShown() and not self.closing
end

-- 这一级（连同下面各级）收起来。点选、点主人、自动收、Esc、开别的菜单、上一级收起，全走这里。
-- instant：当场收，不过渡（换主人重开、上一级已经藏了）。
function DropMenu:Collapse(instant)
    if not self:IsShown() then
        return
    end
    local chain = self.chain
    for i = self.level + 1, #chain do
        chain[i]:Collapse(instant)
    end
    local tween = self:GetFadeTween()
    self.closing = true
    if instant then
        tween:Jump(0)
    else
        tween:Run(0, FADE_CLOSE_TIME)
    end
end

function DropMenu:GetLevelMenu(level)
    local chain = self.chain
    local menu = chain[level]
    if not menu then
        menu = DropMenu:New(UIParent, self.style, self.withOtherMenu, chain, level)
        chain[level] = menu
    end
    return menu
end

function DropMenu:OnShow()
    self:Refresh()
    if self.level == 1 and not self.withOtherMenu then
        self:CloseOtherMenu()
    end
end

-- 收起时子菜单跟着收（这一级已经藏了，子菜单也当场收）。
function DropMenu:OnHide()
    self:Close(self.level + 1, true)
end

-- 打开第level级。第四个参数起：可选的最多显示几项（数字或nil），然后是锚点（同SetPoint的参数），
-- 锚点写'cursor'就开在鼠标处，不写就按主人在屏幕上半还是下半往下或往上开。
-- 菜单表里hidden为真的项会被直接从表里删掉。
function DropMenu:Open(level, menuTable, owner, ...)
    menuTable = MenuTableOf(menuTable)
    if not menuTable then
        return self:Close()
    end
    DropHidden(menuTable, owner)

    level = level or 1
    local chain = self.chain
    for i = level + 1, #chain do
        chain[i]:Collapse()
    end
    if not self.withOtherMenu then
        CloseDropDownMenus(1)
    end

    local hasMaxItem, maxItem = false, nil
    if select('#', ...) > 0 then
        local first = ...
        if first == nil or type(first) == 'number' then
            hasMaxItem, maxItem = true, first
        end
    end

    local menu = self:GetLevelMenu(level)
    local tween = menu:GetFadeTween()
    -- 收着的从“收着”的样子开（全透明、偏一点）；正在收的从当前样子掉头。
    if not menu:IsShown() then
        tween:Set(0)
    end
    menu.closing = nil
    menu:SetOwner(owner)
    menu:ResetAutoWidth()
    -- 换了菜单表才回到第一项；同一张表再开时留在上次滚到的位置。
    if menu:GetItemList() ~= menuTable then
        menu:SetItemList(menuTable)
        menu:SetOffset(1)
    end
    -- 二级菜单沿用这个上限（OnItemEnter里传下去）。
    menu.maxItem = maxItem
    menu:SetRowCount(maxItem)
    menu:SetScrollStep(max((maxItem or 0) - 1, 1))
    if hasMaxItem then
        menu:SetAnchor(self:GetOpenPosition(owner, select(2, ...)))
    else
        menu:SetAnchor(self:GetOpenPosition(owner, ...))
    end
    menu:Show()
    menu:Refresh()
    -- 菜单的父级都是UIParent，再乘一个跟主面板一样的缩放，大小就跟面板一致。
    menu:SetScale(scaleSource and scaleSource() or DEFAULT_SCALE)
    tween:Run(1, FADE_OPEN_TIME)
end

-- 同一个主人再点一次是收起；正在收的再点是掉头重新开。换了主人：原来那个当场收掉，按新主人开。
function DropMenu:Toggle(level, menuTable, owner, ...)
    local menu = self:GetLevelMenu(level or 1)
    local sameOwner = menu:GetOwner() == owner
    if sameOwner and menu:IsOpen() then
        return menu:Collapse()
    end
    if not sameOwner then
        menu:Collapse(true)
    end
    self:Open(level, menuTable, owner, ...)
end

-- 一级菜单开着时按新的菜单表重画：滚动位置不动。还是同一张表（只改了里面的项）时子菜单留着一起重画，换了表就收掉。
function DropMenu:Reload(menuTable)
    menuTable = MenuTableOf(menuTable)
    if not menuTable or #menuTable == 0 then
        return self:Close()
    end
    DropHidden(menuTable, self:GetOwner())
    if self:GetItemList() ~= menuTable then
        self:Close(self.level + 1)
        self:SetItemList(menuTable)
    end
    self:ResetAutoWidth()
    for _, menu in ipairs(self.chain) do
        if menu:IsOpen() then
            menu:Refresh()
        end
    end
end

function DropMenu:RefreshMenu(level)
    local menu = self.chain[level or 1]
    if menu then
        menu:Refresh()
    end
end

function DropMenu:Close(level, instant)
    local menu = self.chain[level or 1]
    if menu then
        menu:Collapse(instant)
    end
end

function DropMenu:CloseOtherMenu()
    for _, menu in ipairs(topMenus) do
        if menu ~= self then
            menu:Close(1)
        end
    end
end

function DropMenu:GetOpenPosition(owner, point, ...)
    if point and point ~= 'cursor' then
        return point, ...
    end
    if point == 'cursor' then
        local x, y = GetCursorPosition()
        local scale = owner:GetEffectiveScale()
        return 'TOPLEFT', owner, 'TOPLEFT', x / scale - owner:GetLeft() + CURSOR_X, y / scale - owner:GetTop() + CURSOR_Y
    end
    -- 主人下面的空不比上面少就往下开，否则往上开。
    local _, screenHeight = ScreenSize(owner)
    local roomBelow, roomAbove = owner:GetBottom(), screenHeight - owner:GetTop()
    if roomBelow < roomAbove then
        return 'BOTTOMLEFT', owner, 'TOPLEFT'
    end
    return 'TOPLEFT', owner, 'BOTTOMLEFT'
end

-- 子菜单定好宽以后再定位：右边放不下就开在上一级的左边。
function DropMenu:PlaceSubMenu()
    local anchor = self.anchorTo
    if not anchor then
        return
    end
    local above = self.chain[self.level - 1]
    if self:GetWidth() > ScreenSize(above) - above:GetRight() then
        self:SetAnchor('TOPRIGHT', anchor, 'TOPLEFT', 0, SUBMENU_Y)
    else
        self:SetAnchor('TOPLEFT', anchor, 'TOPRIGHT', 0, SUBMENU_Y)
    end
end

-- 分隔线项：只画一条线，不能点、不留勾选位和箭头。
local function FormatSeparator(button)
    button:SetSeparator(true)
    button:SetText()
    button:SetHasArrow()
    button:SetCheckState()
    button:Disable()
end

-- 灰掉的项灰字，标题项金字，两种都点不了。
local DISABLED_FONT, TITLE_FONT = 'GameFontDisableSmallLeft', 'GameFontNormalSmallLeft'

function DropMenu:OnItemFormatted(button, item)
    local paddingLeft, paddingRight = self:GetPadding()
    button:FitArt(paddingLeft, paddingRight, self.ScrollBar ~= nil and self.ScrollBar:IsShown())
    if item.isSeparator then
        FormatSeparator(button)
    else
        local owner = self:GetOwner()
        button:SetSeparator()
        button:SetText(Resolve(item.text, owner))
        button:SetFontObject(Resolve(item.fontObject, item, owner))
        button:SetHasArrow(item.hasArrow)
        button:SetCheckState(item.checkable, item.isNotRadio, Resolve(item.checked, item, owner))
        local disabled = Resolve(item.disabled, item, owner)
        if disabled or item.isTitle then
            button:SetDisabledFontObject(disabled and DISABLED_FONT or TITLE_FONT)
            button:Disable()
        else
            button:Enable()
        end
    end
    button:RefreshHover()
    button:SetWidth(button:GetAutoWidth())
end

function DropMenu:OnItemClick(button, item)
    local owner, keepShown = self:GetOwner(), item.keepShownOnClick
    -- 正在收的菜单上点到的不算（淡出那一下手快又点了一次）。
    if item.notClickable or self.closing then
        return
    elseif item.actionOnly then
        self.chain[1]:Collapse()
    elseif not keepShown then
        self:Collapse()
    end

    local func = item.func
    if type(func) == 'function' then
        if not item.confirm then
            func(owner, item, self, button:GetChecked())
        elseif item.confirmInput then
            UI:CallInputDialog(item.confirm, func, item.confirmKey, item.confirmDefault, item.confirmMaxBytes, item.confirmInput, owner, item)
        else
            UI:CallMessageDialog(item.confirm, func, item.confirmKey, owner, item)
        end
    end
    if owner and type(owner.SetItem) == 'function' and not item.actionOnly then
        owner:SetItem(item)
    end

    if keepShown then
        self:Refresh()
    end
    if item.refreshParentOnClick and self.level > 1 then
        self:RefreshMenu(self.level - 1)
    end
end

-- 菜单项的悬停提示：标题白字、正文金黄自动换行、tooltipMore自己往里加。灰掉的项默认不提示。
-- tooltipOnButton挂在这一项旁边（按钮在屏幕左半往右开，右半往左开），否则放游戏默认位置。
local function ShowItemTooltip(button, item)
    local title, body, more = item.tooltipTitle, item.tooltipText, item.tooltipMore
    local wanted = title or body or more
    if not wanted or not (item.tooltipWhileDisabled or button:IsEnabled()) then
        return
    end
    local tip = UI:GetClass('Tooltip'):GetGlobalTooltip()
    if not item.tooltipOnButton then
        GameTooltip_SetDefaultAnchor(tip, button)
    else
        local onLeftHalf = button:GetLeft() < ScreenSize(button) / 2
        tip:SetOwner(button, onLeftHalf and 'ANCHOR_RIGHT' or 'ANCHOR_LEFT')
    end
    if title then
        tip:SetText(title, 1, 1, 1)
    end
    if body then
        tip:AddLine(body, nil, nil, nil, true)
    end
    if type(more) == 'function' then
        more(tip, item)
    end
    tip:Show()
end

function DropMenu:OnItemEnter(button, item)
    if self.closing then
        return
    end
    if item.hasArrow then
        self:Open(self.level + 1, item.menuTable, self:GetOwner(), self.maxItem, 'TOPLEFT', button, 'TOPRIGHT', 0, SUBMENU_Y)
    else
        self:Close(self.level + 1)
    end

    ShowItemTooltip(button, item)
end

function DropMenu:OnItemLeave()
    UI:GetClass('Tooltip'):GetGlobalTooltip():Hide()
end
