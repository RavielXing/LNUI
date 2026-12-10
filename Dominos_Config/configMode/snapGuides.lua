local _, Addon = ...
local ParentAddon = Addon:GetParent()
local GUIDE_COLOR = CreateColor(1, 0, 0, 0.6)
local TARGET_BORDER_PIXELS = 2
local TARGET_BORDER_COLOR = CreateColor(1, 0, 0, 1)
local NO_SPANS = { TOP = {}, BOTTOM = {}, LEFT = {}, RIGHT = {} }
local FEEDBACK_FONT = 'DominosConfigModeFeedbackFont'
local SnapGuidesMixin = {}

function SnapGuidesMixin:OnLoad()
    self:SetFrameStrata(Addon.Style.STRATA)
    self:SetFrameLevel(Addon.Style.SNAP_LEVEL)
    self.verticalGuide = Addon:CreateCrispTexture(self, 'OVERLAY')
    self.verticalGuide:SetColorTexture(GUIDE_COLOR:GetRGBA())
    self.horizontalGuide = Addon:CreateCrispTexture(self, 'OVERLAY')
    self.horizontalGuide:SetColorTexture(GUIDE_COLOR:GetRGBA())
    self.targetBorder = CreateAndInitFromMixin(Addon.SpanBorderMixin, self.Target)
    self.feedbackCaption = CreateAndInitFromMixin(Addon.CaptionMixin, self.Feedback)
end

function SnapGuidesMixin:ShowDrag(dragged, snap, text)
    local feedback = self.Feedback
    feedback:ClearAllPoints()
    feedback:SetAllPoints(dragged.bar)
    self.feedbackCaption:Paint(text, nil, FEEDBACK_FONT, true, dragged.width)
    self:ShowSnap(snap)
    self:Show()
end

function SnapGuidesMixin:HideDrag()
    self:Hide()
end

function SnapGuidesMixin:ShowSnap(snap)

    if not snap then
        self.verticalGuide:Hide()
        self.horizontalGuide:Hide()
        self.Target:Hide()

        return
    end

    local pixel = ParentAddon:PixelsToUI(self, 1)
    local width, height = Addon:GetScreenPixelSize()

    if snap.x then
        Addon:PlacePixelLine(self.verticalGuide, self, true, Addon:KeepPixelLineOnScreen(snap.x, width), pixel, snap.xFrom, snap.xTo)
    end

    if snap.y then
        Addon:PlacePixelLine(self.horizontalGuide, self, false, Addon:KeepPixelLineOnScreen(snap.y, height), pixel, snap.yFrom, snap.yTo)
    end

    self.verticalGuide:SetShown(snap.x ~= nil)
    self.horizontalGuide:SetShown(snap.y ~= nil)
    self:ShowTarget(snap.relSnapshot)
end

function SnapGuidesMixin:ShowTarget(barSnapshot)
    local target = self.Target

    if not barSnapshot then
        target:Hide()

        return
    end

    self.targetBorder:Paint(
        barSnapshot.width,
        barSnapshot.height,
        NO_SPANS,
        NO_SPANS,
        TARGET_BORDER_PIXELS,
        TARGET_BORDER_COLOR,
        not barSnapshot.shown
    )

    target:ClearAllPoints()
    target:SetAllPoints(barSnapshot.bar)
    target:Show()
end

Addon.SnapGuidesMixin = SnapGuidesMixin
DominosConfigModeSnapGuidesMixin = SnapGuidesMixin
