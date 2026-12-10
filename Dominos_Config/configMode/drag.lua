local _, Addon = ...
local ParentAddon = Addon:GetParent()
local DragMixin = {}
DragMixin.isDrag = true

function DragMixin:Init(barSnapshot, barSnapshots, snapGuides, shell)
    local bar = barSnapshot.bar
    self.bar = bar
    self.barSnapshot = barSnapshot
    self.snapGuides = snapGuides
    self.shell = shell
    self.startLeft = bar:GetLeft()
    self.startBottom = bar:GetBottom()
    self.moved = false
    self.cursorX = nil
    self.cursorY = nil
    self.skipSnap = nil
    self.targets = Addon.BarSnapshots:GetDragTargets(barSnapshots, barSnapshot)
    self:LoadSnapLines()
    self.rect = {}
    self.snap = {}
    bar:StartMoving()
end

function DragMixin:Update()
    local x, y = GetCursorPosition()
    local skipSnap = Addon.InputHandlerMixin:IsSkipSnapHeld()

    if x == self.cursorX and y == self.cursorY and skipSnap == self.skipSnap then
        return
    end

    self.cursorX = x
    self.cursorY = y
    self.skipSnap = skipSnap

    if not self.moved then
        if not self:HasMoved() then
            return
        end

        self.moved = true
        self.shell:MarkDirty()
    end

    local snap = self:GetSnap()
    self.snapGuides:ShowDrag(self.barSnapshot, snap, self:GetPositionText(snap))
end

function DragMixin:Finish()
    local bar = self.bar
    self.snapGuides:HideDrag()
    bar:StopMovingOrSizing()

    if self:HasMoved() then
        bar:Place(self:GetSnap())
        self.shell:ShowFeedback(bar, Addon:GetBarPositionText(bar))
    else
        bar:RestorePlacement()
    end

    self.shell:OnGestureEnded(self)
end

function DragMixin:HasMoved()
    local bar = self.bar

    return bar:GetLeft() ~= self.startLeft or bar:GetBottom() ~= self.startBottom
end

function DragMixin:LoadSnapLines()
    local width, height = Addon:GetScreenPixelSize()
    self.screenLines = Addon.AlignmentGrid:GetScreenLines(width, height)

    if ParentAddon:GetAlignmentGridEnabled() then
        self.gridLines = Addon.AlignmentGrid:GetGridLines(width, height, ParentAddon:GetAlignmentGridSpacing())
    else
        self.gridLines = nil
    end
end

function DragMixin:GetSnap()

    if not ParentAddon:Sticky() or Addon.InputHandlerMixin:IsSkipSnapHeld() then
        return
    end

    local left, bottom, width, height = self.bar:GetPixelRect()

    if not left then
        return
    end

    local rect = self.rect
    rect.left = left
    rect.bottom = bottom
    rect.width = width
    rect.height = height

    return Addon.Snap:Solve(
        rect,
        self.targets,
        self.screenLines,
        self.gridLines,
        Addon.Snap.TOLERANCE_PIXELS,
        self.snap
    )
end

function DragMixin:GetPositionText(snap)
    local bar = self.bar

    if not snap then
        return Addon:GetBarPositionText(bar)
    end

    local _, parentHeight = bar:GetParentPixelSize()

    return Addon:FormatPositionText(Round(snap.left), Round(parentHeight - (snap.bottom + self.rect.height)))
end

Addon.DragMixin = DragMixin
