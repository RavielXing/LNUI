-- 下拉框：显示当前选中项的字，点了开菜单（所有下拉框共用一个菜单），选了发OnSelectChanged(条目)。
-- 值按菜单表里条目的value找（含二级菜单），找不到就不变。
-- 另有UI:ToggleMenu(主人, 菜单表, ...)：右键菜单用的公共菜单，参数同DropMenu:Toggle。
local UI = LibStub('FoehnUI-1.0')

local Dropdown = UI:NewClass('Dropdown', 'Button')

local FRAME = [[Interface\Glues\CharacterCreate\CharacterCreate-LabelFrame]]
local CAP_WIDTH, FRAME_HEIGHT = 25, 64
-- 左右端头比按钮各伸出去16。
local CAP_OUTSET = 16
local CAP_RATIO = 0.1953125
local BUTTON_SIZE = 24
local TEXT_LEFT = 10

local function MenuButtonOnClick(button)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    local owner = button.dropdown or button:GetParent()
    owner:ToggleMenu()
end

-- 新UI的小三角：平时的颜色和悬停时提亮的颜色。
local CHEVRON_COLOR = { 0.85, 0.7, 0.3 }
local CHEVRON_HOVER_COLOR = { 1, 0.9, 0.5 }

local function ChevronOnEnter(button)
    if button:IsEnabled() then
        button.Chevron:SetTextColor(CHEVRON_HOVER_COLOR[1], CHEVRON_HOVER_COLOR[2], CHEVRON_HOVER_COLOR[3])
    end
end

local function ChevronOnLeave(button)
    button.Chevron:SetTextColor(CHEVRON_COLOR[1], CHEVRON_COLOR[2], CHEVRON_COLOR[3])
end

-- 新UI的字：可用白、禁用灰。新UI的字串没交给按钮（SetFontString），按钮的禁用字体管不到它，得自己设色。
local TEXT_COLOR = { 1, 1, 1, 1 }
local TEXT_DISABLED_COLOR = { 0.5, 0.5, 0.5, 1 }

-- 小箭头和新UI的字跟着下拉框一起亮/灰，OnEnable/OnDisable和构造时都走这一个函数。新UI的三角在悬停时被禁用的话，退回原色。
-- 字色在SyncMenuButton里按启用/禁用统一设；OnEnable/OnDisable只挂这个脚本，别再另外HookScript，钩子会被后来的SetScript冲掉。
local function SyncMenuButton(self)
    local enabled = self:IsEnabled()
    self.MenuButton:SetEnabled(enabled)
    if not enabled and self.MenuButton.Chevron then
        ChevronOnLeave(self.MenuButton)
    end
    if self.nativeText then
        local color = enabled and TEXT_COLOR or TEXT_DISABLED_COLOR
        self.Text:SetTextColor(color[1], color[2], color[3], color[4])
    end
end

local function FramePiece(self, left, right)
    local texture = self:CreateTexture(nil, 'BACKGROUND')
    texture:SetTexture(FRAME)
    texture:SetTexCoord(left, right, 0, 1)
    return texture
end

function Dropdown:Constructor()
    -- 新UI下拉框不用清单里的贴图，没有缺件可回退。
    local native = UI.native
    local skin, overlay

    if native then
        skin = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate')
        skin:SetAllPoints(self)
        skin:EnableMouse(false)
        skin:SetText('')
        local skinText = skin:GetFontString()
        if skinText then
            skinText:Hide()
        end

        overlay = CreateFrame('Frame', nil, self)
        overlay:SetAllPoints(self)
        overlay:SetFrameStrata(skin:GetFrameStrata())
        overlay:SetFrameLevel(skin:GetFrameLevel() + 10)
        overlay:EnableMouse(false)
    else
        local capLeft = FramePiece(self, 0, CAP_RATIO)
        capLeft:SetSize(CAP_WIDTH, FRAME_HEIGHT)
        capLeft:SetPoint('LEFT', -CAP_OUTSET, 0)
        local capRight = FramePiece(self, 1 - CAP_RATIO, 1)
        capRight:SetSize(CAP_WIDTH, FRAME_HEIGHT)
        capRight:SetPoint('RIGHT', CAP_OUTSET, 0)
        local middle = FramePiece(self, CAP_RATIO, 1 - CAP_RATIO)
        middle:SetPoint('TOPLEFT', capLeft, 'TOPRIGHT')
        middle:SetPoint('BOTTOMRIGHT', capRight, 'BOTTOMLEFT')
    end

    local button = CreateFrame('Button', nil, overlay or skin or self)
    button.dropdown = self
    button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    button:SetPoint('RIGHT', 0, 1)
    if native then
        local chevron = button:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        chevron:SetPoint('CENTER')
        chevron:SetText('▼')
        chevron:SetTextColor(CHEVRON_COLOR[1], CHEVRON_COLOR[2], CHEVRON_COLOR[3])
        -- 悬停只把三角本身提亮，不给按钮设高亮贴图：高亮贴图铺满24×24，指上去亮的是个方块。
        -- 点击范围还是整个按钮。灰着的时候不亮；离开、藏起来都退回原色。
        button.Chevron = chevron
        button:SetScript('OnEnter', ChevronOnEnter)
        button:SetScript('OnLeave', ChevronOnLeave)
        button:SetScript('OnHide', ChevronOnLeave)
    else
        button:SetNormalTexture([[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Up]])
        button:SetPushedTexture([[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Down]])
        button:SetDisabledTexture([[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Disabled]])
        button:SetHighlightTexture([[Interface\Buttons\UI-Common-MouseHilight]], 'ADD')
    end
    button:SetScript('OnClick', MenuButtonOnClick)

    local textFont = 'GameFontHighlightSmallLeft'
    local text = (overlay or skin or self):CreateFontString(nil, 'OVERLAY', textFont)
    text:SetPoint('LEFT', TEXT_LEFT, 0)
    text:SetPoint('RIGHT', button, 'LEFT')
    text:SetWordWrap(false)
    if not native then
        self:SetFontString(text)
    end
    UI:SetButtonFonts(self, textFont, nil, 'GameFontDisableSmallLeft')
    if native and text.SetDrawLayer then
        text:SetDrawLayer('OVERLAY', 7)
    end

    self.Text = text
    self.MenuButton = button
    self.nativeText = native or nil

    -- 点框身不放音效，点右边的小箭头才放（一直是这样）。
    self:SetScript('OnClick', self.ToggleMenu)
    self:SetScript('OnEnable', SyncMenuButton)
    self:SetScript('OnDisable', SyncMenuButton)
    SyncMenuButton(self)
end

-- 字只写在自己的字串上。
function Dropdown:GetText()
    return (self.Text:GetText())
end

function Dropdown:SetText(text)
    self.Text:SetText(text)
end

-- 菜单表：业务每次重建菜单都会重新设。
function Dropdown:GetMenuTable()
    return self.menuTable
end

function Dropdown:SetMenuTable(menuTable)
    self.menuTable = menuTable
end

-- 没选过就是默认值。
function Dropdown:GetValue()
    return self.value or self.defaultValue
end

local function FindItem(menuTable, value)
    for _, item in ipairs(menuTable) do
        if item.value == value then
            return item
        end
        local sub = item.menuTable
        if sub then
            local found = FindItem(sub, value)
            if found then
                return found
            end
        end
    end
end

-- nil按默认值；默认值也没有就清空成默认文字。
function Dropdown:SetValue(value)
    value = value or self.defaultValue
    if value then
        local item = self.menuTable and FindItem(self.menuTable, value)
        if item then
            self:SetItem(item)
        end
        return
    end
    self.value, self.item = nil, nil
    self:SetText(self.defaultText)
end

function Dropdown:SetMaxItem(count)
    self.maxItem = count
end

function Dropdown:GetMaxItem()
    return self.maxItem
end

-- 没选值时显示的字和默认的值。
function Dropdown:SetDefaultValue(value)
    self.defaultValue = value
end

function Dropdown:SetDefaultText(text)
    self.defaultText = text
    self:SetText(text)
end

-- 所有下拉框共用一个菜单，第一次打开时建。
local sharedMenu

function Dropdown:ToggleMenu()
    local menuTable = self.menuTable
    if not menuTable or #menuTable == 0 then
        return
    end
    if not sharedMenu then
        sharedMenu = UI:GetClass('DropMenu'):New(UIParent)
    end
    sharedMenu:Toggle(1, menuTable, self, self.maxItem, 'TOPLEFT', self, 'BOTTOMLEFT')
end

-- 选中一项。值没变不发通知（菜单里点当前项、代码重复设同一个值）。
-- 菜单正开着、而且是这个下拉框开的，顺手收起；别的下拉框的菜单不动。
function Dropdown:SetItem(item)
    local changed = self.value ~= item.value
    self.value = item.value
    self.item = item
    self:SetText(item.full or item.text)
    if sharedMenu and sharedMenu:GetOwner() == self then
        sharedMenu:Close()
    end
    if changed then
        self:Fire('OnSelectChanged', item)
    end
end

function Dropdown:GetItem()
    return self.item
end

-- 右键菜单

local publicMenu

function UI:ToggleMenu(owner, menuTable, ...)
    if not publicMenu then
        -- 父级要是UIParent：菜单的缩放才跟面板走同一条链（UIParent缩放×插件缩放）。
        publicMenu = UI:GetClass('DropMenu'):New(UIParent, 'MENU')
    end
    publicMenu:Toggle(1, menuTable, owner, ...)
end
