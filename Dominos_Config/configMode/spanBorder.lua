local AddonName, Addon = ...
local ParentAddon = Addon:GetParent()
local SpanBorderMixin = {}
local EDGES = {
    TOP = { point = 'TOPLEFT', horizontal = true },
    BOTTOM = { point = 'BOTTOMLEFT', horizontal = true },
    LEFT = { point = 'TOPLEFT', horizontal = false },
    RIGHT = { point = 'TOPRIGHT', horizontal = false }
}

local function subtractSpans(first, last, covered, visible)
    wipe(visible)
    local cursor = first

    for i = 1, #covered, 2 do
        if covered[i] > cursor then
            tinsert(visible, cursor)
            tinsert(visible, math.min(covered[i], last))
        end

        cursor = math.max(cursor, covered[i + 1])
    end

    if cursor < last then
        tinsert(visible, cursor)
        tinsert(visible, last)
    end

    return visible
end

function SpanBorderMixin:Init(parent)
    self.parent = parent
    self.segments = {}
    self.pixel = 0
    self.thickness = 0
    self.color = nil
    self.dashed = false
    self.count = 0
end

local SEAM_ALPHA = 0.2
local DASH_TEXTURE = ('Interface\\AddOns\\%s\\textures\\dash'):format(AddonName)
local DASH_PERIOD_PIXELS = 8
local DASH_ON_PIXELS = 4
local visibleSpans = {}

local function isCovered(spans, at)

    for i = 1, #spans, 2 do
        if spans[i] <= at and at <= spans[i + 1] then
            return true
        end
    end

    return false
end

local function getSideRange(covered, x, height, thickness)
    local first = thickness
    local last = height - thickness

    if isCovered(covered.TOP, x) then
        first = 0
    end

    if isCovered(covered.BOTTOM, x) then
        last = height
    end

    return first, last
end

local function extendIntoSteps(visible, first, last, thickness)

    for i = 1, #visible, 2 do
        if visible[i] > first then
            visible[i] = math.max(first, visible[i] - thickness)
        end

        if visible[i + 1] < last then
            visible[i + 1] = math.min(last, visible[i + 1] + thickness)
        end
    end
end

local function acquireSegment(border, index)
    local segment = border.segments[index]

    if not segment then
        segment = Addon:CreateCrispTexture(border.parent, 'BORDER')
        border.segments[index] = segment
    end

    return segment
end

local function placeSegment(segment, edge, from, to, thickness, pixel)
    segment:ClearAllPoints()

    if edge.horizontal then
        segment:SetPoint(edge.point, from * pixel, 0)
        segment:SetSize((to - from) * pixel, thickness * pixel)
    else
        segment:SetPoint(edge.point, 0, -from * pixel)
        segment:SetSize(thickness * pixel, (to - from) * pixel)
    end
end

local function paintDashes(segment, edge, from, to)
    local lengthPixels = to - from
    local first = 0
    local last = lengthPixels / DASH_PERIOD_PIXELS

    if lengthPixels > DASH_PERIOD_PIXELS then
        local repeats = Round((lengthPixels - DASH_ON_PIXELS) / DASH_PERIOD_PIXELS)
        last = repeats + DASH_ON_PIXELS / DASH_PERIOD_PIXELS
    end

    segment:SetTexture(DASH_TEXTURE, 'REPEAT', 'REPEAT', 'NEAREST')

    if edge.horizontal then
        segment:SetTexCoord(first, last, 0, 1)
    else
        segment:SetTexCoord(first, 0, last, 0, first, 1, last, 1)
    end
end

local function paintSegment(border, edge, from, to, alpha)
    border.count = border.count + 1
    local segment = acquireSegment(border, border.count)
    local r, g, b, a = border.color:GetRGBA()
    placeSegment(segment, edge, from, to, border.thickness, border.pixel)

    if border.dashed then
        paintDashes(segment, edge, from, to)
        segment:SetVertexColor(r, g, b, a * alpha)
    else
        segment:SetColorTexture(r, g, b, a * alpha)
        segment:ResetTexCoord()
        segment:SetVertexColor(1, 1, 1, 1)
    end

    segment:Show()
end

local function paintSpans(border, edge, first, last, spans, alpha)

    for i = 1, #spans, 2 do
        local from = Clamp(spans[i], first, last)
        local to = Clamp(spans[i + 1], first, last)

        if to > from then
            paintSegment(border, edge, from, to, alpha)
        end
    end
end

local function paintEdge(border, key, first, last, covered, seams)
    local edge = EDGES[key]
    local visible = subtractSpans(first, last, covered[key], visibleSpans)
    extendIntoSteps(visible, first, last, border.thickness)
    paintSpans(border, edge, first, last, visible, 1)
    paintSpans(border, edge, first, last, seams[key], SEAM_ALPHA)
end

function SpanBorderMixin:Paint(width, height, covered, seams, pixels, color, dashed)
    self.pixel = ParentAddon:PixelsToUI(self.parent, 1)
    self.thickness = pixels
    self.color = color
    self.dashed = dashed
    self.count = 0
    local leftFirst, leftLast = getSideRange(covered, pixels / 2, height, pixels)
    local rightFirst, rightLast = getSideRange(covered, width - pixels / 2, height, pixels)
    paintEdge(self, 'TOP', 0, width, covered, seams)
    paintEdge(self, 'BOTTOM', 0, width, covered, seams)
    paintEdge(self, 'LEFT', leftFirst, leftLast, covered, seams)
    paintEdge(self, 'RIGHT', rightFirst, rightLast, covered, seams)

    for i = self.count + 1, #self.segments do
        self.segments[i]:Hide()
    end
end

Addon.SpanBorderMixin = SpanBorderMixin
