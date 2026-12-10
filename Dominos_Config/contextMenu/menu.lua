local AddonName, Addon = ...
local ParentAddon = Addon:GetParent()
local ConfigLocale = Addon:GetLocale()
local CONTENT_WIDTH = 280
local CONTENT_HEIGHT = 410
local SECTION_PADDING = 8
local menus = {}
local open = {}
local Manager = {}
Addon.ContextMenus = Manager
local MenuMixin = {}
MenuMixin.minimumWidth = 320
MenuMixin.topPadding = 30
MenuMixin.bottomPadding = 12
MenuMixin.leftPadding = 12
MenuMixin.rightPadding = 12
MenuMixin.spacing = 0

local function isDescendantOf(region, ancestor)

    while region do
        if region == ancestor then
            return true
        end

        region = region:GetParent()
    end

    return false
end

local function lookup(locale, text)
    local value = locale and rawget(locale, text)

    if value == true then
        return text
    end

    return value
end

function MenuMixin:Resolve(value)
    local owner = self.owner

    if type(value) == 'string' then
        local method = owner[value]

        if type(method) ~= 'function' then
            error(('Context menu refers to %q, which %s does not have'):format(value, tostring(owner.id or owner)), 2)
        end

        return method(owner)
    elseif type(value) == 'function' then
        return value(owner)
    end

    return value
end

function MenuMixin:GetValue(def)
    return self:Resolve(def.get)
end

function MenuMixin:SetValue(def, value)
    local owner = self.owner
    local set = def.set

    if type(set) == 'string' then
        local method = owner[set]

        if type(method) ~= 'function' then
            error(('Context menu refers to %q, which %s does not have'):format(set, tostring(owner.id or owner)), 2)
        end

        method(owner, value)
    else
        set(owner, value)
    end

    Manager:MarkDirty()
end

function MenuMixin:Localize(text, locale)

    if type(text) ~= 'string' then
        return text
    end

    if locale then
        local L = LibStub('AceLocale-3.0'):GetLocale(locale, true)
        local value = lookup(L, text)

        if value then
            return value
        end
    end

    return lookup(ConfigLocale, text) or text
end

function MenuMixin:CommitEdits()
    local focus = GetCurrentKeyBoardFocus()

    if focus and isDescendantOf(focus, self) then
        focus:ClearFocus()
    end
end

function MenuMixin:ScrollIntoView(control)
    local scroll = self.Settings
    local top = scroll:GetTop()
    local bottom = scroll:GetBottom()
    local controlTop = control:GetTop()
    local controlBottom = control:GetBottom()

    if not (top and bottom and controlTop and controlBottom) then
        return
    end

    local offset = scroll:GetVerticalScroll()

    if controlTop > top then
        scroll:SetVerticalScroll(math.max(0, offset - (controlTop - top)))
    elseif controlBottom < bottom then
        scroll:SetVerticalScroll(math.min(scroll:GetVerticalScrollRange(), offset + (bottom - controlBottom)))
    end
end

function MenuMixin:FocusNextEditBox(current, backwards)
    local typing = {}
    local index

    for _, control in ipairs(self.controls) do
        if Addon:GetControlEditBox(control) then
            typing[#typing + 1] = control

            if control == current then
                index = #typing
            end
        end
    end

    if index and #typing > 1 then
        local nextControl = typing[(index - 1 + (backwards and -1 or 1)) % #typing + 1]
        self:ScrollIntoView(nextControl)
        Addon:GetControlEditBox(nextControl):SetFocus()
    end
end

function MenuMixin:ReleaseControls()
    local controls = self.controls

    for i = #controls, 1, -1 do
        Addon:ReleaseControl(controls[i])
        controls[i] = nil
    end
end

function MenuMixin:GetPanel(id)

    for _, panel in ipairs(self.contextMenu) do
        if panel.id == id then
            return panel
        end
    end
end

function MenuMixin:BuildPanel(id)
    self:CommitEdits()
    self:ReleaseControls()
    local panel = self:GetPanel(id)

    if panel then
        for index, def in ipairs(Addon:GetPanelControls(panel, self)) do
            local control = Addon:AcquireControl(def, self.Content, self)
            control.layoutIndex = index

            if def.type == 'header' and index > 1 then
                control.topPadding = SECTION_PADDING
            end

            self.controls[index] = control
        end
    end

    self.Content:MarkDirty()
    self.Settings:SetContent(self.Content)
end

function MenuMixin:RefreshControls()

    for _, control in ipairs(self.controls) do
        Addon:RefreshControl(control)
    end
end

function MenuMixin:Rebuild()
    local id = self.Selector.currentPanelID

    if id then
        self:BuildPanel(id)
    end
end

function MenuMixin:NeedsRebuild()
    local panel = self:GetPanel(self.Selector.currentPanelID)

    if not panel then
        return false
    end

    local defs = Addon:GetPanelControls(panel, self)
    local controls = self.controls

    if #defs ~= #controls then
        return true
    end

    for index, def in ipairs(defs) do
        if controls[index].def.name ~= def.name then
            return true
        end
    end

    return false
end

local MENU_GAP = 4

local function placeBeside(left, right, top, bottom, width, height, gap, screenWidth, screenHeight)
    local alignedTop = Clamp(top, height, screenHeight)
    local alignedLeft = Clamp(left, 0, screenWidth - width)
    local sides = {
        { room = left - gap, needed = width, x = left - gap - width, y = alignedTop },
        { room = screenWidth - right - gap, needed = width, x = right + gap, y = alignedTop },
        { room = bottom - gap, needed = height, x = alignedLeft, y = bottom - gap },
        { room = screenHeight - top - gap, needed = height, x = alignedLeft, y = top + gap + height }
    }
    local best = sides[1]

    for _, side in ipairs(sides) do
        if side.room >= side.needed then
            best = side
            break
        end

        if side.room - side.needed > best.room - best.needed then
            best = side
        end
    end

    return best.x, best.y
end

function MenuMixin:Anchor()
    self:Layout()
    local bar = self.owner
    local ratio = bar:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left = bar:GetLeft() * ratio
    local right = bar:GetRight() * ratio
    local top = bar:GetTop() * ratio
    local bottom = bar:GetBottom() * ratio
    local x, y = placeBeside(
        left, right, top, bottom,
        self:GetWidth(), self:GetHeight(), MENU_GAP,
        UIParent:GetWidth(), UIParent:GetHeight()
    )

    self:ClearAllPoints()
    self:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', x, y)
end

function MenuMixin:Open()
    self:Hide()
    self.TitleBar:Setup(self.owner:GetDisplayName())
    self:Anchor()
    self.Selector.currentPanelID = nil
    self:Show()
    self:Raise()
    self.Selector:Select(self.contextMenu[1].id)
end

function MenuMixin:OnShowMenu()
    open[self] = true

    if self.owner.OnMenuShown then
        self.owner:OnMenuShown()
    end

    ParentAddon.callbacks:Fire('CONTEXT_MENU_SHOWN', self.owner)
end

function MenuMixin:OnHideMenu()
    self:CommitEdits()
    self:ReleaseControls()
    open[self] = nil

    if self.owner.OnMenuHidden then
        self.owner:OnMenuHidden()
    end

    ParentAddon.callbacks:Fire('CONTEXT_MENU_HIDDEN', self.owner)
end

function MenuMixin:Initialize(owner)
    self.owner = owner
    self.contextMenu = owner.contextMenu
    self.controls = {}
    self:EnableKeyboard(false)
    self:EnableMouse(true)
    self:SetClampedToScreen(true)
    self:SetFrameStrata('DIALOG')
    self:SetMovable(true)
    self:SetToplevel(true)
    self.TitleBar = CreateFrame('Frame', nil, self, 'DialogHeaderTemplate, TitleDragAreaTemplate')
    self.TitleBar.ignoreInLayout = true
    self.Border = CreateFrame('Frame', nil, self, 'DialogBorderTranslucentTemplate')
    self.Border:SetFrameLevel(self.TitleBar:GetFrameLevel() + 1)
    self.Border.ignoreInLayout = true
    self.CloseButton = CreateFrame('Button', nil, self, 'UIPanelCloseButton')
    local closeOffset = Addon:IsGameType('vanilla') and 8 or 2
    self.CloseButton:SetPoint('TOPRIGHT', closeOffset, closeOffset)
    self.CloseButton:SetFrameLevel(self.TitleBar:GetFrameLevel() + 10)
    self.CloseButton.ignoreInLayout = true
    local selector = Addon:CreatePanelSelector(self)
    selector.OnSelect = function(_, id) self:BuildPanel(id) end
    selector:SetFixedHeight(CONTENT_HEIGHT)
    selector.layoutIndex = 1
    self.Selector = selector

    for _, panel in ipairs(self.contextMenu) do
        selector:AddPanel(panel.id, self:Localize(panel.name, panel.locale))
    end

    local settings = Addon:CreateScrollableContainer(self)
    settings:SetFixedSize(CONTENT_WIDTH, CONTENT_HEIGHT)
    settings.layoutIndex = 2
    self.Settings = settings
    local content = CreateFrame('Frame', nil, settings, 'VerticalLayoutFrame')
    content.spacing = 8
    content.topPadding = 8
    content.bottomPadding = 4
    content.leftPadding = 4
    content.rightPadding = 4
    content.fixedWidth = settings.fixedWidth
    self.Content = content
    self:Hide()
    self:HookScript('OnShow', self.OnShowMenu)
    self:HookScript('OnHide', self.OnHideMenu)
    self:MarkDirty()
end

local createMenu
do
    local numMenus = 0
    createMenu = function(owner)
        numMenus = numMenus + 1
        local name = ('%sContextMenu%d'):format(AddonName, numMenus)
        local menu = CreateFrame('Frame', name, UIParent, 'HorizontalLayoutFrame')
        Mixin(menu, MenuMixin)
        menu:Initialize(owner)

        return menu
    end
end

function Manager:Open(owner)
    assert(owner.contextMenu, ('%s has no context menu'):format(tostring(owner.id or owner)))
    local menu = menus[owner]

    if not menu then
        menu = createMenu(owner)
        menus[owner] = menu
    end

    menu:Open()
end

function Manager:Close(owner)
    local menu = menus[owner]

    if menu then
        menu:Hide()
    end
end

local refresher = CreateFrame('Frame')
refresher:Hide()
refresher:SetScript('OnUpdate', function(self)
    self:Hide()

    for menu in pairs(open) do
        menu:RefreshControls()

        if menu:NeedsRebuild() then
            local focus = GetCurrentKeyBoardFocus()

            if IsMouseButtonDown('LeftButton') or (focus and isDescendantOf(focus, menu)) then
                self:Show()
            else
                menu:Rebuild()
            end
        end
    end
end)

function Manager:MarkDirty()
    refresher:Show()
end

function Manager:CloseAll()

    for menu in pairs(open) do
        menu:Hide()
    end
end

function Manager:CloseFreed()

    for menu in pairs(open) do
        local owner = menu.owner

        if ParentAddon.Frame:Get(owner.id) ~= owner then
            menu:Hide()
        end
    end
end

function Manager:ACTIONBAR_COUNT_UPDATED()
    C_Timer.After(0, function()
        self:CloseFreed()

        for menu in pairs(open) do
            menu:Rebuild()
        end
    end)
end

function Manager:MarkBarMenuDirty(_, bar)
    local menu = menus[bar]

    if menu and open[menu] then
        self:MarkDirty()
    end
end

function Manager:CONFIG_MODE_DISABLED()
    self:CloseAll()
end

function Manager:LAYOUT_UNLOADING()
    self:CloseAll()
end

ParentAddon.RegisterCallback(Manager, 'ACTIONBAR_COUNT_UPDATED')
ParentAddon.RegisterCallback(Manager, 'CONFIG_MODE_DISABLED')
ParentAddon.RegisterCallback(Manager, 'LAYOUT_UNLOADING')
local BAR_UPDATE_CALLBACKS = {
    'BAR_ALPHA_UPDATED',
    'BAR_DISPLAY_LAYER_UPDATED',
    'BAR_DISPLAY_LEVEL_UPDATED',
    'BAR_PLACEMENT_UPDATED',
    'BAR_VISIBILITY_UPDATED'
}

for _, callback in ipairs(BAR_UPDATE_CALLBACKS) do
    ParentAddon.RegisterCallback(Manager, callback, 'MarkBarMenuDirty')
end
