local UI = LibStub('FoehnUI-1.0')

local TabButtonNative = UI:NewClass('TabButtonNative', 'Button.FoehnUITabButtonNativeTemplate')

local TEXT_PADDING = 30
local FLASH_DURATION = 0.8

local function OnClick(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    if mouseButton == 'LeftButton' and not IsModifierKeyDown() and self.onPick then
        self.onPick(self.index)
    end
end

function TabButtonNative:Constructor()
    self:SetSize(10, 32)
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
