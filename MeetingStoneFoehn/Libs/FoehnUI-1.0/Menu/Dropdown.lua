local UI = LibStub('FoehnUI-1.0')

local Dropdown = UI:NewClass('Dropdown', 'Button')

local FRAME = [[Interface\Glues\CharacterCreate\CharacterCreate-LabelFrame]]
local WHITE8X8 = [[Interface\Buttons\WHITE8X8]]
local CAP_WIDTH, FRAME_HEIGHT = 25, 64
local CAP_OUTSET = 16
local CAP_RATIO = 0.1953125
local BUTTON_SIZE = 24
local TEXT_LEFT = 10

local function MenuButtonOnClick(button)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    local owner = button.dropdown or button:GetParent()
    owner:ToggleMenu()
end

local function SyncMenuButton(self)
    self.MenuButton:SetEnabled(self:IsEnabled())
end

local function FramePiece(self, left, right)
    local texture = self:CreateTexture(nil, 'BACKGROUND')
    texture:SetTexture(FRAME)
    texture:SetTexCoord(left, right, 0, 1)
    return texture
end

function Dropdown:Constructor()
    local native = UI.native and not UI:IsArtMissing('dropNative')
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
        chevron:SetTextColor(0.85, 0.7, 0.3)
        button:SetHighlightTexture(WHITE8X8, 'ADD')
        local highlight = button:GetHighlightTexture()
        highlight:SetVertexColor(1, 1, 1, 0.08)
        highlight:SetAllPoints(button)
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
    if native then
        if text.SetDrawLayer then
            text:SetDrawLayer('OVERLAY', 7)
        end
        local function SyncTextColor()
            if self:IsEnabled() then
                text:SetTextColor(1, 1, 1, 1)
            else
                text:SetTextColor(0.5, 0.5, 0.5, 1)
            end
        end
        self:HookScript('OnEnable', SyncTextColor)
        self:HookScript('OnDisable', SyncTextColor)
        SyncTextColor()
    end

    self.Text = text
    self.MenuButton = button

    self:SetScript('OnClick', self.ToggleMenu)
    self:SetScript('OnEnable', SyncMenuButton)
    self:SetScript('OnDisable', SyncMenuButton)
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
