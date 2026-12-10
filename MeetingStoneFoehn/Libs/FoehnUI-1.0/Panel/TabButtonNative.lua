-- 主窗底下的页签：直接继承暴雪的PanelTabButtonTemplate（金属页签），
-- 只换外观；点击、选中、闪烁、宽度还是主窗这一套。
local UI = LibStub('FoehnUI-1.0')
local TabButtonNative = UI:NewClass('TabButtonNative', 'Button.FoehnUITabButtonNativeTemplate')
local TEXT_PADDING = 30
local FLASH_DURATION = 0.8
local BUTTON_HEIGHT = 32
local MASK_TEXTURE = [[Interface\Buttons\WHITE8X8]]
-- 暴雪页签模板的几块贴图。选中和未选中两套轮流显示，悬停高亮是另一套。
local IDLE_KEYS = { 'Left', 'Middle', 'Right' }
local ACTIVE_KEYS = { 'LeftActive', 'MiddleActive', 'RightActive' }
local HIGHLIGHT_KEYS = { 'LeftHighlight', 'MiddleHighlight', 'RightHighlight' }
-- 模板或它的图集缺了（Art.lua里兜底为tabNative的那些）时换的纯色：没选中的跟主窗纯色标题条一个色，
-- 选中的跟主窗纯色底一个色、往上多顶3像素连进窗口；悬停提一点亮。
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

-- 用暴雪模板的外观。
local function UseTemplateLook(self)
    -- 选中态图集比按钮高, 多出来的底部(阴影/连接缺口)会垂到窗口外面。
    -- 蒙一块只覆盖按钮高度的遮罩把它切掉; 左右各多留12px, 别把两头的帽裁了。
    local mask = self:CreateMaskTexture()
    mask:SetTexture(MASK_TEXTURE)
    mask:SetPoint('TOPLEFT', self, 'TOPLEFT', -12, 0)
    mask:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 12, 0)
    self.ClipMask = mask
    -- 选中和未选中的贴图都比按钮高：选中态底下是阴影，未选中的左右帽也会垂一小截，两套都要裁。
    -- 悬停高亮用的是未选中那套图集、同样大小，也一起裁。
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

-- 字少的页签（如“设置”）按字宽算会比左右两只帽加起来还窄，两帽叠在一起、中段宽度变负，
-- 底下就冒出一小块。暴雪自己的PanelTemplates_TabResize按“两帽宽之和”兜底，这里取两套帽里大的那个。
local function TemplateMinWidth(self)
    return math.max(self.Left:GetWidth() + self.Right:GetWidth(),
        self.LeftActive:GetWidth() + self.RightActive:GetWidth())
end

local function SolidTexture(self, layer, color)
    local texture = self:CreateTexture(nil, layer)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])

    return texture
end

-- 换纯色：模板的件（在的话）全藏，铺两块色当未选中、选中底；模板整个缺了时字也自己建。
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
        -- 模板OnShow/DISPLAY_SIZE_CHANGED会调PanelTemplates_TabResize读这个，两边按同一下限算宽。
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
