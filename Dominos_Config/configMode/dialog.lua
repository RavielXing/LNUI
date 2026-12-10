local _, Addon = ...
local ParentAddon = Addon:GetParent()
local L = Addon:GetLocale()
local GRID_SPACING_MINIMUM = ParentAddon.ALIGNMENT_GRID_MIN_SPACING
local GRID_SPACING_MAXIMUM = ParentAddon.ALIGNMENT_GRID_MAX_SPACING
local GRID_SPACING_STEP = ParentAddon.ALIGNMENT_GRID_SPACING_STEP
local CHECK_LABEL_GAP = 4
local SETTING_CALLBACKS = {
    'ALIGNMENT_GRID_ENABLED',
    'ALIGNMENT_GRID_SPACING_CHANGED'
}

local function showTooltip(owner, title, text)
    GameTooltip:SetOwner(owner, 'ANCHOR_RIGHT')
    GameTooltip_SetTitle(GameTooltip, title)
    GameTooltip_AddNormalLine(GameTooltip, text)
    GameTooltip:Show()
end

local function hideTooltip(owner)

    if GameTooltip:IsOwned(owner) then
        GameTooltip:Hide()
    end
end

local DialogMixin = {}

function DialogMixin:OnLoad()
    self.onCloseCallback = function()
        ParentAddon:SetLock(true)
    end

    self:LoadHeader()
    self:LoadCheck(self.GridRow.GridCheck, L.ShowAlignmentGrid, nil, function(enable)
        ParentAddon:SetAlignmentGridEnabled(enable)
    end)

    self:LoadGridSpacing()
    self:LoadCheck(self.StickyCheck, L.StickyBars, L.StickyBarsTooltip, function(enable)
        ParentAddon:SetSticky(enable)
    end)

    self:LoadCheck(self.LinkedOpacityCheck, L.LinkedOpacity, L.LinkedOpacityTooltip, function(enable)
        ParentAddon:SetLinkedOpacity(enable)
    end)
end

function DialogMixin:LoadHeader()
    local header = self.Header
    header:Setup(L.ConfigMode)
    header:EnableMouse(true)
    header:RegisterForDrag('LeftButton')
    header:SetScript('OnDragStart', function()
        self:StartMoving()
    end)

    header:SetScript('OnDragStop', function()
        self:StopMovingOrSizing()
    end)

    header:SetScript('OnEnter', function()
        showTooltip(header, L.ConfigMode, L.ConfigModeHelp)
    end)

    header:SetScript('OnLeave', hideTooltip)
end

function DialogMixin:LoadCheck(check, text, tooltipText, set)
    local label = check.Label
    label:SetText(text)
    check:SetHitRectInsets(0, -(label:GetStringWidth() + CHECK_LABEL_GAP), 0, 0)
    check:SetScript('OnClick', function()
        set(check:GetChecked() and true)
    end)

    if tooltipText then
        check:SetScript('OnEnter', function()
            showTooltip(check, text, tooltipText)
        end)

        check:SetScript('OnLeave', hideTooltip)
    end
end

function DialogMixin:LoadGridSpacing()
    local spacing = self.GridRow.GridSpacing
    local rightLabel = MinimalSliderWithSteppersMixin.Label.Right
    spacing:Init(
        ParentAddon:GetAlignmentGridSpacing(),
        GRID_SPACING_MINIMUM,
        GRID_SPACING_MAXIMUM,
        (GRID_SPACING_MAXIMUM - GRID_SPACING_MINIMUM) / GRID_SPACING_STEP,
        { [rightLabel] = CreateMinimalSliderFormatter(rightLabel) }
    )

    spacing:EnableMouseWheel(true)
    spacing:SetScript('OnMouseWheel', function(_, delta)
        local slider = spacing.Slider

        if slider:IsEnabled() then
            slider:SetValue(slider:GetValue() + delta * slider:GetValueStep())
        end
    end)

    spacing:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
        ParentAddon:SetAlignmentGridSpacing(value)
    end, spacing)

    local function showSpacingTooltip()
        showTooltip(spacing, L.AlignmentGridSpacing, L.AlignmentGridSpacingTooltip)
    end

    local function hideSpacingTooltip()
        hideTooltip(spacing)
    end

    for _, region in ipairs({ spacing, spacing.Slider, spacing.Back, spacing.Forward }) do
        region:HookScript('OnEnter', showSpacingTooltip)
        region:HookScript('OnLeave', hideSpacingTooltip)
    end
end

function DialogMixin:OnDialogShow()
    self:ResetPosition()
    self:Refresh()

    for _, callback in ipairs(SETTING_CALLBACKS) do
        ParentAddon.RegisterCallback(self, callback, 'Refresh')
    end
end

function DialogMixin:OnDialogHide()

    for _, callback in ipairs(SETTING_CALLBACKS) do
        ParentAddon.UnregisterCallback(self, callback)
    end
end

function DialogMixin:ResetPosition()
    self:ClearAllPoints()
    self:SetPoint('TOP', 0, -24)
end

function DialogMixin:Refresh()
    local row = self.GridRow
    local enabled = ParentAddon:GetAlignmentGridEnabled()
    row.GridCheck:SetChecked(enabled)
    row.GridSpacing:SetEnabled(enabled)
    row.GridSpacing:SetValue(ParentAddon:GetAlignmentGridSpacing())
    self.StickyCheck:SetChecked(ParentAddon:Sticky())
    self.LinkedOpacityCheck:SetChecked(ParentAddon:IsLinkedOpacityEnabled())
end

Addon.DialogMixin = DialogMixin
DominosConfigModeDialogMixin = DialogMixin
