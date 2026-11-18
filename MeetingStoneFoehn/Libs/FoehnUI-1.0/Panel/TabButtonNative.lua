local UI = LibStub('FoehnUI-1.0')

local TabButtonNative = UI:NewClass('TabButtonNative', 'Button.FoehnUITabButtonNativeTemplate')

local TEXT_PADDING = 30
local FLASH_DURATION = 0.8
local BUTTON_HEIGHT = 32
local MASK_TEXTURE = [[Interface\Buttons\WHITE8X8]]
local IDLE_KEYS = { 'Left', 'Middle', 'Right' }
local ACTIVE_KEYS = { 'LeftActive', 'MiddleActive', 'RightActive' }
local HIGHLIGHT_KEYS = { 'LeftHighlight', 'MiddleHighlight', 'RightHighlight' }

local SOLID_IDLE = { 0.09, 0.085, 0.075, 1 }
local SOLID_ACTIVE = { 0.045, 0.04, 0.035, 1 }
local SOLID_HIGHLIGHT = { 1, 1, 1, 0.08 }
local SOLID_ACTIVE_RISE = 3

local function OnClick(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    if mouseButton == 'LeftButton' and not IsModifierKeyDown() and self.onPick then
        self.onPick(self.index)
    end
end

local function Collect(self, keys)
    local look = {}
    for i = 1, #keys do
        look[i] = self[keys[i]]
    end
    return look
end

local function ShowLook(look, shown)
    for i = 1, #look do
        look[i]:SetShown(shown)
    end
end

local function UseTemplateLook(self)
    local mask = self:CreateMaskTexture()
    mask:SetTexture(MASK_TEXTURE)
    mask:SetPoint('TOPLEFT', self, 'TOPLEFT', -12, 0)
    mask:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 12, 0)
    self.ClipMask = mask
    for _, keys in ipairs({ IDLE_KEYS, ACTIVE_KEYS, HIGHLIGHT_KEYS }) do
        for _, key in ipairs(keys) do
            local texture = self[key]
            if texture then
                texture:AddMaskTexture(mask)
            end
        end
    end

    if self.Text then
        self:SetFontString(self.Text)
    end
    self.idleLook = Collect(self, IDLE_KEYS)
    self.activeLook = Collect(self, ACTIVE_KEYS)
end

local function TemplateMinWidth(self)
    return math.max(self.Left:GetWidth() + self.Right:GetWidth(),
        self.LeftActive:GetWidth() + self.RightActive:GetWidth())
end

local function SolidTexture(self, layer, color)
    local texture = self:CreateTexture(nil, layer)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])
    return texture
end

local function UseSolidLook(self)
    for _, keys in ipairs({ IDLE_KEYS, ACTIVE_KEYS, HIGHLIGHT_KEYS }) do
        for _, key in ipairs(keys) do
            local texture = self[key]
            if texture then
                texture:Hide()
            end
        end
    end

    local idle = SolidTexture(self, 'BACKGROUND', SOLID_IDLE)
    idle:SetAllPoints()
    local active = SolidTexture(self, 'BACKGROUND', SOLID_ACTIVE)
    active:SetPoint('TOPLEFT', 0, SOLID_ACTIVE_RISE)
    active:SetPoint('BOTTOMRIGHT')
    SolidTexture(self, 'HIGHLIGHT', SOLID_HIGHLIGHT):SetAllPoints()

    local text = self.Text
    if not text then
        text = self:CreateFontString(nil, 'OVERLAY')
        self.Text = text
    end
    self:SetFontString(text)
    UI:SetButtonFonts(self, 'GameFontNormalSmall', 'GameFontHighlightSmall', 'GameFontHighlightSmall')
    self.idleLook = { idle }
    self.activeLook = { active }
end

function TabButtonNative:Constructor()
    self:SetSize(10, BUTTON_HEIGHT)

    local solid = UI:IsArtMissing('tabNative')
    if solid then
        UseSolidLook(self)
    else
        UseTemplateLook(self)
    end
    self:SetMotionScriptsWhileDisabled(true)
    self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
    self:SetScript('OnClick', OnClick)
    self.minWidth = solid and 0 or TemplateMinWidth(self)
    local parent = self:GetParent()
    if parent then
        parent.tabPadding = 10
        parent.minTabWidth = math.max(parent.minTabWidth or 0, self.minWidth)
    end
end

function TabButtonNative:Bind(index, onPick)
    self.index = index
    self.onPick = onPick
end

function TabButtonNative:SetActive(active)
    ShowLook(self.idleLook, not active)
    ShowLook(self.activeLook, active)
    self:SetEnabled(not active)
    self:GetFontString():SetPoint('CENTER', 0, active and -3 or 2)
    self:SetWidth(math.max(self:GetTextWidth() + TEXT_PADDING, self.minWidth))
end

function TabButtonNative:SetFlashing(flashing)
    local flash = self.Flash
    if not flash then
        if not flashing then
            return
        end
        flash = UI:GetClass('AlphaFlash'):New(self)
        flash:Hide()
        flash:SetPoint('TOPLEFT', 2, 4)
        flash:SetPoint('BOTTOMRIGHT', -2, 0)
        flash:SetColorTexture(1, 1, 1, 0.2)
        flash:SetBlendMode('ADD')
        flash:SetDuration(FLASH_DURATION)
        self.Flash = flash
    end
    flash:SetShown(flashing)
end
