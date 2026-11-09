local UI = LibStub('FoehnUI-1.0')

local type, select, max, tremove = type, select, math.max, table.remove

local DropMenu = UI:NewClass('DropMenu', UI:GetClass('MenuList'))

local ITEM_HEIGHT = 19.2
local MENU_PADDING = 15
local LIST_PADDING_X, LIST_PADDING_Y = 18, 15
local SUBMENU_Y = 10
local SUBMENU_LEVEL_GAP = 5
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

local topMenus = {}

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

local function ChainMouseOver(controller)
    for _, menu in ipairs(controller:GetParent().chain) do
        if menu:IsMouseOver() then
            return true
        end
    end
    return false
end

local function BlizzardMenuShown()
    return DropDownList1 and DropDownList1:IsVisible()
end

function DropMenu:Constructor(_, style, withOtherMenu, chain, level)
    level = level or 1
    self.level = level
    self.style = style
    self.withOtherMenu = withOtherMenu
    self.chain = chain or { self }

    local native = UI.native and not UI:IsArtMissing('boxNative')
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
end

function DropMenu:GetLevel()
    return self.level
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

function DropMenu:OnHide()
    self:Close(self.level + 1)
end

function DropMenu:Open(level, menuTable, owner, ...)
    menuTable = MenuTableOf(menuTable)
    if not menuTable then
        return self:Close()
    end
    DropHidden(menuTable, owner)

    level = level or 1
    local chain = self.chain
    for i = level + 1, #chain do
        chain[i]:Hide()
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
    menu:SetOwner(owner)
    if menu:GetItemList() ~= menuTable then
        menu:SetItemList(menuTable)
        menu:SetOffset(1)
    end
    menu.maxItem = maxItem
    menu:SetRowCount(maxItem)
    menu:SetScrollStep(max((maxItem or 0) - 1, 1))
    menu:ClearAllPoints()
    if hasMaxItem then
        menu:SetPoint(self:GetOpenPosition(owner, select(2, ...)))
    else
        menu:SetPoint(self:GetOpenPosition(owner, ...))
    end
    menu:Show()
    menu:Refresh()
    menu:SetScale(scaleSource and scaleSource() or DEFAULT_SCALE)
end

function DropMenu:Toggle(level, menuTable, owner, ...)
    local menu = self:GetLevelMenu(level or 1)
    local sameOwnerShown = menu:IsShown() and menu:GetOwner() == owner
    menu:Hide()
    if not sameOwnerShown then
        self:Open(level, menuTable, owner, ...)
    end
end

function DropMenu:RefreshMenu(level)
    local menu = self.chain[level or 1]
    if menu then
        menu:Refresh()
    end
end

function DropMenu:Close(level)
    local menu = self.chain[level or 1]
    if menu then
        menu:Hide()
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
    local roomBelow, roomAbove = owner:GetBottom(), GetScreenHeight() - owner:GetTop()
    if roomBelow < roomAbove then
        return 'BOTTOMLEFT', owner, 'TOPLEFT'
    end
    return 'TOPLEFT', owner, 'BOTTOMLEFT'
end

function DropMenu:PlaceSubMenu()
    local _, anchor = self:GetPoint(1)
    if not anchor then
        return
    end
    local above = self.chain[self.level - 1]
    self:ClearAllPoints()
    if self:GetWidth() > GetScreenWidth() - above:GetRight() then
        self:SetPoint('TOPRIGHT', anchor, 'TOPLEFT', 0, SUBMENU_Y)
    else
        self:SetPoint('TOPLEFT', anchor, 'TOPRIGHT', 0, SUBMENU_Y)
    end
end

local function FormatSeparator(button)
    button:SetSeparator(true)
    button:SetText()
    button:SetHasArrow()
    button:SetCheckState()
    button:Disable()
end

local DISABLED_FONT, TITLE_FONT = 'GameFontDisableSmallLeft', 'GameFontNormalSmallLeft'

function DropMenu:OnItemFormatted(button, item)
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
    button:SetWidth(button:GetAutoWidth())
end

function DropMenu:OnItemClick(button, item)
    local owner, keepShown = self:GetOwner(), item.keepShownOnClick
    if item.notClickable then
        return
    elseif not keepShown then
        self:Hide()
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
    if owner and type(owner.SetItem) == 'function' then
        owner:SetItem(item)
    end

    if keepShown then
        self:Refresh()
    end
    if item.refreshParentOnClick and self.level > 1 then
        self:RefreshMenu(self.level - 1)
    end
end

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
        local onLeftHalf = button:GetLeft() < GetScreenWidth() / 2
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
