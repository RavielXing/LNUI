-- 主窗底下的页签：新版直接继承暴雪的PanelTabButtonTemplate（金属页签），
-- 只换外观；点击、选中、闪烁、宽度还是主窗这一套。
local UI = LibStub('FoehnUI-1.0')

local TabButtonNative = UI:NewClass('TabButtonNative', 'Button.FoehnUITabButtonNativeTemplate')

local TEXT_PADDING = 30
local FLASH_DURATION = 0.8
local BUTTON_HEIGHT = 32
local MASK_TEXTURE = [[Interface\Buttons\WHITE8X8]]

local function OnClick(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    if mouseButton == 'LeftButton' and not IsModifierKeyDown() and self.onPick then
        self.onPick(self.index)
    end
end

function TabButtonNative:Constructor()
    self:SetSize(10, BUTTON_HEIGHT)

    -- 选中态图集比按钮高, 多出来的底部(阴影/连接缺口)会垂到窗口外面。
    -- 蒙一块只覆盖按钮高度的遮罩把它切掉; 左右各多留12px, 别把两头的帽裁了。
    local mask = self:CreateMaskTexture()
    mask:SetTexture(MASK_TEXTURE)
    mask:SetPoint('TOPLEFT', self, 'TOPLEFT', -12, 0)
    mask:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 12, 0)
    self.ClipMask = mask
    for _, key in ipairs({ 'LeftActive', 'MiddleActive', 'RightActive' }) do
        local texture = self[key]
        if texture then
            texture:AddMaskTexture(mask)
        end
    end

    if self.Text then
        self:SetFontString(self.Text)
    end
    self:SetMotionScriptsWhileDisabled(true)
    self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
    self:SetScript('OnClick', OnClick)
    local parent = self:GetParent()
    if parent then
        parent.tabPadding = 10
    end
end

function TabButtonNative:Bind(index, onPick)
    self.index = index
    self.onPick = onPick
end

function TabButtonNative:SetActive(active)
    self.Left:SetShown(not active)
    self.Middle:SetShown(not active)
    self.Right:SetShown(not active)
    self.LeftActive:SetShown(active)
    self.MiddleActive:SetShown(active)
    self.RightActive:SetShown(active)
    self:SetEnabled(not active)
    self:GetFontString():SetPoint('CENTER', 0, active and -3 or 2)
    self:SetWidth(self:GetTextWidth() + TEXT_PADDING)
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
