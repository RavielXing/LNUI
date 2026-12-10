local _, Addon = ...
local ParentAddon = Addon:GetParent()
local L = Addon:GetLocale()
local DRAG_FRAME_SCRIPT_METHODS = {
    OnClick = 'OnDragFrameClick',
    OnEnter = 'OnDragFrameEnter',
    OnLeave = 'OnDragFrameLeave',
    OnMouseDown = 'OnDragFrameMouseDown',
    OnMouseUp = 'OnDragFrameMouseUp',
    OnMouseWheel = 'OnDragFrameMouseWheel'
}
local FIXED_NUDGE_DIRECTIONS = {
    UP = { 0, 1 },
    DOWN = { 0, -1 },
    LEFT = { -1, 0 },
    RIGHT = { 1, 0 }
}
local BOUND_NUDGE_DIRECTIONS = {
    { 'MOVEFORWARD', 0, 1 },
    { 'MOVEBACKWARD', 0, -1 },
    { 'STRAFELEFT', -1, 0 },
    { 'TURNLEFT', -1, 0 },
    { 'STRAFERIGHT', 1, 0 },
    { 'TURNRIGHT', 1, 0 }
}

local function isKeyBoundTo(key, ...)

    for i = 1, select('#', ...) do
        if key == select(i, ...) then
            return true
        end
    end

    return false
end

local function getNudgeDirection(key)
    local fixed = FIXED_NUDGE_DIRECTIONS[key]

    if fixed then
        return fixed[1], fixed[2]
    end

    for _, binding in ipairs(BOUND_NUDGE_DIRECTIONS) do
        if isKeyBoundTo(key, GetBindingKey(binding[1])) then
            return binding[2], binding[3]
        end
    end
end

local InputHandlerMixin = {}
InputHandlerMixin.SKIP_SNAP_CLICK = 'DOMINOS_IGNORE_STICKY_FRAMES'

function InputHandlerMixin:OnLoad()
    self:SetFrameStrata(Addon.Style.STRATA)
    self:SetFrameLevel(Addon.Style.RAISED_LEVEL)
    self:SetPropagateKeyboardInput(true)
end

function InputHandlerMixin:Init(shell)
    self.shell = shell
    self.dragFrameScripts = {}

    for script, method in pairs(DRAG_FRAME_SCRIPT_METHODS) do
        self.dragFrameScripts[script] = function(dragFrame, ...)
            self[method](self, dragFrame, ...)
        end
    end

    self.updateDragFrameTooltip = function(dragFrame)
        self:UpdateTooltip(dragFrame)
    end
end

function InputHandlerMixin:BindDragFrame(dragFrame)
    dragFrame:RegisterForClicks('AnyUp')

    for script, handler in pairs(self.dragFrameScripts) do
        dragFrame:SetScript(script, handler)
    end

    dragFrame.UpdateTooltip = self.updateDragFrameTooltip
end

function InputHandlerMixin:OnKeyDown(key)
    local used = false
    local dx, dy = getNudgeDirection(key)

    if dx then
        used = self.shell:HoldNudge(key, dx, dy)
    elseif key == 'ESCAPE' then
        self.shell:CloseTopLayer()
        used = true
    end

    self:SetPropagateKeyboardInput(not used)
end

function InputHandlerMixin:OnKeyUp(key)
    self:SetPropagateKeyboardInput(true)
    self.shell:ReleaseNudge(key)
end

function InputHandlerMixin:IsSkipSnapHeld()
    return IsModifiedClick(self.SKIP_SNAP_CLICK)
end

function InputHandlerMixin:IsMenuClick()
    return IsModifierKeyDown() and not self:IsSkipSnapHeld()
end

function InputHandlerMixin:OnDragFrameClick(dragFrame, button)
    local shell = self.shell
    local bar = dragFrame.bar

    if button == 'RightButton' then
        if IsModifierKeyDown() then
            shell:ToggleBarShown(bar)
        else
            shell:OpenBarMenu(bar)
        end
    elseif button == 'LeftButton' then
        if self:IsMenuClick() then
            shell:OpenBarMenu(bar)
        end
    elseif button == 'MiddleButton' then
        shell:ToggleBarShown(bar)
    end
end

function InputHandlerMixin:OnDragFrameEnter(dragFrame)
    self.shell:SetHovered(dragFrame.bar)
    GameTooltip:SetOwner(dragFrame, 'ANCHOR_LEFT')
    self:UpdateTooltip(dragFrame)
end

function InputHandlerMixin:OnDragFrameLeave(dragFrame)

    if GameTooltip:IsOwned(dragFrame) then
        GameTooltip:Hide()
    end

    self.shell:ClearHovered(dragFrame.bar)
end

function InputHandlerMixin:OnDragFrameMouseDown(dragFrame, button)

    if button == 'LeftButton' and not self:IsMenuClick() then
        self.shell:StartDrag(dragFrame.bar)
    end
end

function InputHandlerMixin:OnDragFrameMouseUp(_, button)

    if button == 'LeftButton' then
        self.shell:StopDrag()
    end
end

function InputHandlerMixin:OnDragFrameMouseWheel(dragFrame, delta)

    if IsShiftKeyDown() then
        self.shell:CycleBarsUnderCursor(delta)
    else
        self.shell:StepBarOpacity(dragFrame.bar, delta)
    end
end

function InputHandlerMixin:UpdateTooltip(dragFrame)
    local tooltip = GameTooltip
    local bar = dragFrame.bar
    local id = NORMAL_FONT_COLOR:WrapTextInColorCode(('(%s)'):format(bar.id))
    GameTooltip_SetTitle(tooltip, ('%s %s'):format(bar:GetDisplayName(), id))
    local description = bar:GetDescription()

    if description then
        GameTooltip_AddNormalLine(tooltip, description)
    end

    GameTooltip_AddBlankLinesToTooltip(tooltip, 1)
    GameTooltip_AddInstructionLine(tooltip, L.ShowConfig)

    if bar:FrameIsShown() then
        GameTooltip_AddInstructionLine(tooltip, L.HideBar)
    else
        GameTooltip_AddInstructionLine(tooltip, L.ShowBar)
    end

    GameTooltip_AddInstructionLine(tooltip, L.SetAlpha:format(Round(bar:GetFrameAlpha() * 100)))
    GameTooltip_AddInstructionLine(tooltip, L.KeyboardMovementTip)

    if self.shell:CountBarsUnderCursor() > 1 then
        GameTooltip_AddInstructionLine(tooltip, L.CycleBarsTip)
    end

    local skipModifier = GetModifiedClick(self.SKIP_SNAP_CLICK)

    if ParentAddon:Sticky() and skipModifier ~= 'NONE' then
        GameTooltip_AddInstructionLine(tooltip, L.SkipSnapTip:format(_G[skipModifier .. '_KEY_TEXT'] or skipModifier))
    end

    tooltip:Show()
end

Addon.InputHandlerMixin = InputHandlerMixin
DominosConfigModeInputHandlerMixin = InputHandlerMixin
