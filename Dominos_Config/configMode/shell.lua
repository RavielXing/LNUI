local _, Addon = ...
local ParentAddon = Addon:GetParent()
local L = Addon:GetLocale()
local RECT_RETRY_SECONDS = 0.5
local OPACITY_STEP = 0.05
local FEEDBACK_SECONDS = 0.5
local BAR_CALLBACK_METHODS = {
    BAR_ACQUIRED = 'MarkBarsChanged',
    BAR_RELEASED = 'MarkBarsChanged',
    BAR_DISPLAY_LAYER_UPDATED = 'MarkDirty',
    BAR_DISPLAY_LEVEL_UPDATED = 'MarkDirty',
    BAR_PLACEMENT_UPDATED = 'MarkDirty',
    BAR_VISIBILITY_UPDATED = 'MarkDirty'
}
local PIXEL_SIZE_EVENTS = {
    'UI_SCALE_CHANGED',
    'DISPLAY_SIZE_CHANGED'
}
local ShellMixin = {}

function ShellMixin:OnLoad()
    self.state = {
        hovered = nil,
        selected = {},
        feedback = { bar = nil, text = nil, preview = false, endTime = 0 },
        gesture = nil
    }
    self.barSnapshots = {}
    self.barSnapshotsByBar = {}
    self.dragFramesByBar = {}
    self.layoutLoaded = true
    self.menuOpenCount = 0
    self.inputHandler = self.Overlay.InputHandler
    self.inputHandler:Init(self)
    self.dragFramePool = CreateUnsecuredFramePool(
        'Button',
        self.Overlay,
        'DominosConfigModeDragFrameTemplate',
        function(_, dragFrame)
            dragFrame:SetBar(nil)
        end
    )

    self.onRefreshDue = function()
        self:Refresh()
    end

    self.onDragFrameSizeChanged = function()
        self:MarkDirty()
    end

    self:RegisterEvent('PLAYER_REGEN_DISABLED')
    ParentAddon.RegisterCallback(self, 'CONFIG_MODE_ENABLED', 'UpdateShown')
    ParentAddon.RegisterCallback(self, 'CONFIG_MODE_DISABLED', 'UpdateShown')
    ParentAddon.RegisterCallback(self, 'LAYOUT_LOADED')
    ParentAddon.RegisterCallback(self, 'LAYOUT_UNLOADED')
    ParentAddon.RegisterCallback(self, 'CONTEXT_MENU_SHOWN')
    ParentAddon.RegisterCallback(self, 'CONTEXT_MENU_HIDDEN')
    self:UpdateShown()
end

function ShellMixin:OnEvent(event, ...)
    self[event](self, event, ...)
end

function ShellMixin:OnOverlayShow()

    for callback, method in pairs(BAR_CALLBACK_METHODS) do
        ParentAddon.RegisterCallback(self, callback, method)
    end

    for _, event in ipairs(PIXEL_SIZE_EVENTS) do
        self:RegisterEvent(event)
    end

    self.retryUntil = nil
    self:AcquireDragFrames()
    self:MarkDirty()
end

function ShellMixin:OnOverlayHide()
    self:StopInteractions()
    self:ReleaseDragFrames()

    for callback in pairs(BAR_CALLBACK_METHODS) do
        ParentAddon.UnregisterCallback(self, callback)
    end

    for _, event in ipairs(PIXEL_SIZE_EVENTS) do
        self:UnregisterEvent(event)
    end
end

function ShellMixin:OnOverlayUpdate()
    local state = self.state
    local now = GetTime()

    if state.feedback.bar and now >= state.feedback.endTime then
        self:HideFeedback()
    end

    if self.barsChanged then
        self:RebuildDragFrames()
    end

    local gesture = state.gesture

    if gesture then
        gesture:Update(now)
    end
end

function ShellMixin:UI_SCALE_CHANGED()
    self:MarkDirty()
end

function ShellMixin:DISPLAY_SIZE_CHANGED()
    self:MarkDirty()
end

function ShellMixin:CONTEXT_MENU_SHOWN(_, bar)
    self:SetSelected(bar, true)
end

function ShellMixin:CONTEXT_MENU_HIDDEN(_, bar)
    self:SetSelected(bar, false)
end

function ShellMixin:PLAYER_REGEN_DISABLED()
    ParentAddon:SetLock(true)
end

function ShellMixin:LAYOUT_LOADED()
    self.layoutLoaded = true
    self:UpdateShown()
end

function ShellMixin:LAYOUT_UNLOADED()
    self.layoutLoaded = false
    self:UpdateShown()
end

function ShellMixin:UpdateShown()
    local active = not (ParentAddon:Locked() or InCombatLockdown())
    self.Overlay:SetShown(active and self.layoutLoaded)

    if active then
        self.Backdrop:FadeIn()
    else
        self.Backdrop:FadeOut()
    end
end

function ShellMixin:GetFocusedBar()
    local state = self.state
    local gesture = state.gesture

    return gesture and gesture.bar or state.hovered
end

function ShellMixin:SetHovered(bar)

    if self.state.hovered == bar then
        return
    end

    self.state.hovered = bar
    self:MarkDirty()
end

function ShellMixin:ClearHovered(bar)

    if self.state.hovered == bar then
        self:SetHovered(nil)
    end
end

function ShellMixin:SetSelected(bar, selected)

    if selected then
        self.menuOpenCount = self.menuOpenCount + 1
        self.state.selected[bar] = self.menuOpenCount
    else
        self.state.selected[bar] = nil
    end

    self:MarkDirty()
end

function ShellMixin:ShowFeedback(bar, text, preview)
    local feedback = self.state.feedback
    feedback.bar = bar
    feedback.text = text
    feedback.preview = preview or false
    feedback.endTime = GetTime() + FEEDBACK_SECONDS
    self:MarkDirty()
end

function ShellMixin:HideFeedback()
    local feedback = self.state.feedback

    if feedback.bar then
        feedback.bar = nil
        feedback.text = nil
        self:MarkDirty()
    end
end

function ShellMixin:StopInteractions()
    local gesture = self.state.gesture

    if gesture then
        gesture:Finish()
    end

    self:HideFeedback()
    self:SetHovered(nil)
end

function ShellMixin:StartGesture(gesture)
    local going = self.state.gesture

    if going then
        going:Finish()
    end

    self.state.gesture = gesture
    self:MarkDirty()
end

function ShellMixin:OnGestureEnded(gesture)

    if self.state.gesture == gesture then
        self.state.gesture = nil
    end

    self:MarkDirty()
end

function ShellMixin:IsDragging()
    local gesture = self.state.gesture

    return gesture ~= nil and gesture.isDrag == true
end

function ShellMixin:StartDrag(bar)

    if self:IsDragging() then
        return
    end

    self:ReadBarSnapshots()
    local drag = CreateAndInitFromMixin(
        Addon.DragMixin,
        self:GetBarSnapshot(bar),
        self.barSnapshots,
        self.Overlay.SnapGuides,
        self
    )

    self:StartGesture(drag)
end

function ShellMixin:StopDrag()

    if self:IsDragging() then
        self.state.gesture:Finish()
    end
end

function ShellMixin:HoldNudge(key, dx, dy)

    if self:IsDragging() then
        return true
    end

    local state = self.state
    local nudge = state.gesture

    if not nudge then
        if not state.hovered then
            return false
        end

        nudge = CreateAndInitFromMixin(Addon.NudgeMixin, state.hovered, self)
        self:StartGesture(nudge)
    end

    nudge:Hold(key, dx, dy)

    return true
end

function ShellMixin:ReleaseNudge(key)
    local gesture = self.state.gesture

    if gesture and not self:IsDragging() then
        gesture:Release(key)
    end
end

function ShellMixin:CloseTopLayer()
    local topBar
    local topOrder = 0

    for bar, order in pairs(self.state.selected) do
        if order > topOrder then
            topBar = bar
            topOrder = order
        end
    end

    if topBar then
        topBar:HideMenu()
    else
        ParentAddon:SetLock(true)
    end
end

function ShellMixin:ToggleBarShown(bar)

    if bar:FrameIsShown() then
        bar:HideFrame()
        self:ShowFeedback(bar, L.Hidden)
    else
        bar:ShowFrame()
        self:ShowFeedback(bar, L.Shown)
    end
end

function ShellMixin:StepBarOpacity(bar, direction)
    local opacity = Clamp(bar:GetFrameAlpha() + OPACITY_STEP * direction, 0, 1)
    bar:SetFrameAlpha(opacity)
    self:ShowFeedback(bar, ('%s %s'):format(FormatPercentage(opacity, true), OPACITY), true)
end

function ShellMixin:OpenBarMenu(bar)
    bar:ShowMenu()
end

function ShellMixin:MarkDirty()

    if self.dirty then
        return
    end

    self.dirty = true
    RunNextFrame(self.onRefreshDue)
end

function ShellMixin:MarkBarsChanged()
    self.barsChanged = true
end

local function readBarSnapshot(barSnapshot)
    local left, bottom, width, height = barSnapshot.bar:GetPixelRect()
    local hasRect = left ~= nil and width > 0 and height > 0

    if hasRect then
        barSnapshot.left = left
        barSnapshot.bottom = bottom
        barSnapshot.width = width
        barSnapshot.height = height
    end

    return hasRect
end

function ShellMixin:Refresh()
    self.dirty = false

    if not self.Overlay:IsShown() then
        return
    end

    local allHaveRects = self:ReadBarSnapshots()
    Addon.BarSnapshots:Build(self.barSnapshots)

    for _, barSnapshot in ipairs(self.barSnapshots) do
        self.dragFramesByBar[barSnapshot.bar]:Render(barSnapshot)
    end

    self:RetryIfMissingRects(allHaveRects)
end

function ShellMixin:ReadBarSnapshots()
    local barSnapshots = self.barSnapshots
    local state = self.state
    local feedback = state.feedback
    local focused = self:GetFocusedBar()
    local dragged = state.gesture and state.gesture.moved and state.gesture.bar
    local allHaveRects = true

    for _, barSnapshot in ipairs(barSnapshots) do
        local bar = barSnapshot.bar
        local hasFeedback = feedback.bar == bar

        if not readBarSnapshot(barSnapshot) then
            allHaveRects = false
        end

        barSnapshot.shown = bar:FrameIsShown()
        barSnapshot.strata = bar:GetDisplayLayer()
        barSnapshot.level = bar:GetDisplayLevel()
        barSnapshot.focused = focused == bar
        barSnapshot.selected = state.selected[bar] ~= nil
        barSnapshot.feedbackText = hasFeedback and feedback.text or nil
        barSnapshot.preview = hasFeedback and feedback.preview
        barSnapshot.dragged = dragged == bar
    end

    for _, barSnapshot in ipairs(barSnapshots) do
        barSnapshot.host = self:GetBarSnapshot(barSnapshot.bar:GetDockHost())
    end

    if dragged then
        self:GetBarSnapshot(dragged).host = nil
    end

    return allHaveRects
end

function ShellMixin:RetryIfMissingRects(allHaveRects)

    if allHaveRects then
        self.retryUntil = nil

        return
    end

    local now = GetTime()

    if not self.retryUntil then
        self.retryUntil = now + RECT_RETRY_SECONDS
    end

    if now < self.retryUntil then
        self:MarkDirty()
    end
end

local stack = {}

local function compareLevels(a, b)
    return Addon.Style:GetBaseFrameLevel(a) > Addon.Style:GetBaseFrameLevel(b)
end

function ShellMixin:IsBarUnderCursor(bar)
    local dragFrame = self.dragFramesByBar[bar]

    return dragFrame:IsShown() and dragFrame:IsMouseOver()
end

function ShellMixin:GetBarSnapshotsUnderCursor()
    wipe(stack)

    for _, barSnapshot in ipairs(self.barSnapshots) do
        if self:IsBarUnderCursor(barSnapshot.bar) then
            tinsert(stack, barSnapshot)
        end
    end

    return stack
end

function ShellMixin:CountBarsUnderCursor()
    return #self:GetBarSnapshotsUnderCursor()
end

function ShellMixin:CycleBarsUnderCursor(delta)

    if self:IsDragging() then
        return
    end

    local barSnapshots = self:GetBarSnapshotsUnderCursor()
    local count = #barSnapshots
    table.sort(barSnapshots, compareLevels)

    if count < 2 then
        return
    end

    local focused = self:GetFocusedBar()
    local index = 1

    for i, barSnapshot in ipairs(barSnapshots) do
        if barSnapshot.bar == focused then
            index = i
            break
        end
    end

    local step = delta < 0 and 1 or -1
    local nextBar = barSnapshots[(index - 1 + step) % count + 1].bar
    local gesture = self.state.gesture

    if gesture then
        gesture:Finish()
    end

    self:SetHovered(nextBar)
end

function ShellMixin:AcquireDragFrames()
    local bars = {}

    for _, bar in ParentAddon.Frame:GetAll() do
        tinsert(bars, bar)
    end

    self.barSnapshots = Addon.BarSnapshots:CreateAll(bars)

    for _, barSnapshot in ipairs(self.barSnapshots) do
        local bar = barSnapshot.bar
        local dragFrame, new = self.dragFramePool:Acquire()

        if new then
            dragFrame:SetScript('OnSizeChanged', self.onDragFrameSizeChanged)
            self.inputHandler:BindDragFrame(dragFrame)
        end

        dragFrame:SetBar(bar)
        self.barSnapshotsByBar[bar] = barSnapshot
        self.dragFramesByBar[bar] = dragFrame
    end

    self.barsChanged = false
end

function ShellMixin:ReleaseDragFrames()
    self.dragFramePool:ReleaseAll()
    self.barSnapshots = {}
    wipe(self.barSnapshotsByBar)
    wipe(self.dragFramesByBar)
end

function ShellMixin:RebuildDragFrames()
    self:StopInteractions()
    self:ReleaseDragFrames()
    self:AcquireDragFrames()
    self:MarkDirty()
end

function ShellMixin:GetBarSnapshot(bar)
    return self.barSnapshotsByBar[bar]
end

Addon.ShellMixin = ShellMixin
DominosConfigModeShellMixin = ShellMixin
