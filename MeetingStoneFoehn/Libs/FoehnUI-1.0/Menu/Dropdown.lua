local UI = LibStub('FoehnUI-1.0')

local Dropdown = UI:NewClass('Dropdown', 'Button')

local BUTTON_SIZE = 24
local TEXT_LEFT = 10

local function MenuButtonOnClick(button)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    local owner = button.dropdown or button:GetParent()
    owner:ToggleMenu()
end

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

local TEXT_COLOR = { 1, 1, 1, 1 }
local TEXT_DISABLED_COLOR = { 0.5, 0.5, 0.5, 1 }

local function SyncMenuButton(self)
    local enabled = self:IsEnabled()
    self.MenuButton:SetEnabled(enabled)
    if not enabled then
        ChevronOnLeave(self.MenuButton)
    end
    local color = enabled and TEXT_COLOR or TEXT_DISABLED_COLOR
    self.Text:SetTextColor(color[1], color[2], color[3], color[4])
end

function Dropdown:Constructor()
    local skin = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate')
    skin:SetAllPoints(self)
    skin:EnableMouse(false)
    skin:SetText('')
    local skinText = skin:GetFontString()
    if skinText then
        skinText:Hide()
    end

    local overlay = CreateFrame('Frame', nil, self)
    overlay:SetAllPoints(self)
    overlay:SetFrameStrata(skin:GetFrameStrata())
    overlay:SetFrameLevel(skin:GetFrameLevel() + 10)
    overlay:EnableMouse(false)

    local button = CreateFrame('Button', nil, overlay)
    button.dropdown = self
    button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    button:SetPoint('RIGHT', 0, 1)
    local chevron = button:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
    chevron:SetPoint('CENTER')
    chevron:SetText('▼')
    chevron:SetTextColor(CHEVRON_COLOR[1], CHEVRON_COLOR[2], CHEVRON_COLOR[3])
    button.Chevron = chevron
    button:SetScript('OnEnter', ChevronOnEnter)
    button:SetScript('OnLeave', ChevronOnLeave)
    button:SetScript('OnHide', ChevronOnLeave)
    button:SetScript('OnClick', MenuButtonOnClick)

    local textFont = 'GameFontHighlightSmallLeft'
    local text = overlay:CreateFontString(nil, 'OVERLAY', textFont)
    text:SetPoint('LEFT', TEXT_LEFT, 0)
    text:SetPoint('RIGHT', button, 'LEFT')
    text:SetWordWrap(false)
    UI:SetButtonFonts(self, textFont, nil, 'GameFontDisableSmallLeft')
    if text.SetDrawLayer then
        text:SetDrawLayer('OVERLAY', 7)
    end

    self.Text = text
    self.MenuButton = button

    self:SetScript('OnClick', self.ToggleMenu)
    self:SetScript('OnEnable', SyncMenuButton)
    self:SetScript('OnDisable', SyncMenuButton)
    SyncMenuButton(self)
end

function Dropdown:GetText()
    return (self.Text:GetText())
end

function Dropdown:SetText(text)
    self.Text:SetText(text)
end

function Dropdown:GetMenuTable()
    return self.menuTable
end

function Dropdown:SetMenuTable(menuTable)
    self.menuTable = menuTable
end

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

function Dropdown:SetDefaultValue(value)
    self.defaultValue = value
end

function Dropdown:SetDefaultText(text)
    self.defaultText = text
    self:SetText(text)
end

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

local publicMenu

function UI:ToggleMenu(owner, menuTable, ...)
    if not publicMenu then
        publicMenu = UI:GetClass('DropMenu'):New(UIParent, 'MENU')
    end
    publicMenu:Toggle(1, menuTable, owner, ...)
end
