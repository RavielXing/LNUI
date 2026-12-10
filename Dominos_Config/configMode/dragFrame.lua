local _, Addon = ...
local DRAG_FRAME_STYLES = {
    Shown = {
        border = CreateColor(0.435, 0.639, 0.839, 1),
        dashed = false,
        fill = CreateColor(0, 0, 0, 0.5),
        highlightFill = CreateColor(0, 0, 0, 0.35),
        anchorFill = CreateColor(0.118, 0.353, 0.588, 0.45),
        anchorHighlightFill = CreateColor(0.118, 0.353, 0.588, 0.3),
        font = 'DominosConfigModeDragFrameFont',
        highlightFont = 'DominosConfigModeDragFrameHighlightFont',
        backed = true
    },
    Hidden = {
        border = CreateColor(0.604, 0.604, 0.604, 1),
        dashed = true,
        anchorFill = CreateColor(0.118, 0.353, 0.588, 0.2),
        anchorHighlightFill = CreateColor(0.118, 0.353, 0.588, 0.1),
        font = 'DominosConfigModeDragFrameHiddenFont',
        highlightFont = 'DominosConfigModeDragFrameHiddenHighlightFont',
        backed = false
    }
}
local FEEDBACK_FONT = 'DominosConfigModeFeedbackFont'
local BORDER_PIXELS = 1
local BORDER_GROUPED_PIXELS = 2
local BORDER_HIGHLIGHT_EXTRA_PIXELS = 1
local BORDER_HIGHLIGHT_COLOR = CreateColor(1, 1, 1, 1)
local SELECTED_BORDER_PIXELS = 2
local SELECTED_BORDER_COLOR = CreateColor(1, 0.82, 0, 1)
local DragFrameMixin = {}

function DragFrameMixin:OnLoad()
    self:SetFrameStrata(Addon.Style.STRATA)
    self.fill = Addon:CreateCrispTexture(self, 'BACKGROUND', 1)
    self.fill:SetAllPoints()
    self.border = CreateAndInitFromMixin(Addon.SpanBorderMixin, self)
    self.caption = CreateAndInitFromMixin(Addon.CaptionMixin, self)
end

function DragFrameMixin:SetBar(bar)

    if self.bar == bar then
        return
    end

    self.bar = bar
    self:Hide()
    self:ClearAllPoints()

    if bar then
        self:SetAllPoints(bar)
    end
end

local function getStyle(barSnapshot)

    if barSnapshot.shown then
        return DRAG_FRAME_STYLES.Shown
    end

    return DRAG_FRAME_STYLES.Hidden
end

function DragFrameMixin:Render(barSnapshot)
    local style = getStyle(barSnapshot)
    self:UpdateFrameLevel(barSnapshot)
    self:RenderBar(barSnapshot, style)
    self:RenderCaption(barSnapshot, style)
    self:Show()
end

function DragFrameMixin:RenderCaption(barSnapshot, style)
    local caption = self.caption

    if barSnapshot.feedbackText then
        caption:Paint(barSnapshot.feedbackText, nil, FEEDBACK_FONT, true, barSnapshot.width)
    elseif barSnapshot.selected or barSnapshot.dragged then
        caption:Clear()
    else
        local font = barSnapshot.focused and style.highlightFont or style.font
        caption:Paint(barSnapshot.name, barSnapshot.shortName, font, style.backed, barSnapshot.width)
    end
end

function DragFrameMixin:RenderBar(barSnapshot, style)
    local highlighted = barSnapshot.highlighted
    local pixels = barSnapshot.grouped and BORDER_GROUPED_PIXELS or BORDER_PIXELS
    local borderColor = style.border
    local fill = highlighted and style.highlightFill or style.fill

    if barSnapshot.isAnchor then
        fill = highlighted and style.anchorHighlightFill or style.anchorFill
    end

    if barSnapshot.selected then
        pixels = SELECTED_BORDER_PIXELS
        borderColor = SELECTED_BORDER_COLOR
        fill = nil
    elseif highlighted then
        pixels = pixels + BORDER_HIGHLIGHT_EXTRA_PIXELS
        borderColor = BORDER_HIGHLIGHT_COLOR
    end

    self.border:Paint(
        barSnapshot.width,
        barSnapshot.height,
        barSnapshot.covered,
        barSnapshot.seams,
        pixels,
        borderColor,
        style.dashed
    )

    if fill and not barSnapshot.preview then
        self.fill:SetColorTexture(fill:GetRGBA())
        self.fill:Show()
    else
        self.fill:Hide()
    end
end

function DragFrameMixin:UpdateFrameLevel(barSnapshot)

    if barSnapshot.focused or barSnapshot.selected then
        self:SetFrameLevel(Addon.Style.RAISED_LEVEL)
    else
        self:SetFrameLevel(Addon.Style:GetBaseFrameLevel(barSnapshot))
    end
end

Addon.DragFrameMixin = DragFrameMixin
DominosConfigModeDragFrameMixin = DragFrameMixin
