local _, Addon = ...
local BarSnapshots = {}
local TOLERANCE_PIXELS = 1

local function createSpans()
    return { TOP = {}, BOTTOM = {}, LEFT = {}, RIGHT = {} }
end

local function wipeSpans(spans)

    for _, list in pairs(spans) do
        wipe(list)
    end
end

local function insertSpan(list, first, last)
    local index = #list + 1

    while index > 1 and list[index - 2] > first do
        list[index] = list[index - 2]
        list[index + 1] = list[index - 1]
        index = index - 2
    end

    list[index] = first
    list[index + 1] = last
end

local function hasRect(barSnapshot)
    return barSnapshot.width > 0 and barSnapshot.height > 0
end

local function getSides(barSnapshot)

    if hasRect(barSnapshot) then
        local left = barSnapshot.left
        local bottom = barSnapshot.bottom

        return left, left + barSnapshot.width, bottom, bottom + barSnapshot.height
    end
end

local function addTouchingSpans(spans, barSnapshot, other)
    local left, right, bottom, top = getSides(barSnapshot)
    local otherLeft, otherRight, otherBottom, otherTop = getSides(other)

    if not (left and otherLeft) then
        return
    end

    local overlapLeft = math.max(left, otherLeft)
    local overlapRight = math.min(right, otherRight)
    local overlapTop = math.min(top, otherTop)
    local overlapBottom = math.max(bottom, otherBottom)

    if overlapRight > overlapLeft then
        if ApproximatelyEqual(otherBottom, top, TOLERANCE_PIXELS) then
            insertSpan(spans.TOP, overlapLeft - left, overlapRight - left)
        elseif ApproximatelyEqual(otherTop, bottom, TOLERANCE_PIXELS) then
            insertSpan(spans.BOTTOM, overlapLeft - left, overlapRight - left)
        end
    end

    if overlapTop > overlapBottom then
        if ApproximatelyEqual(otherRight, left, TOLERANCE_PIXELS) then
            insertSpan(spans.LEFT, top - overlapTop, top - overlapBottom)
        elseif ApproximatelyEqual(otherLeft, right, TOLERANCE_PIXELS) then
            insertSpan(spans.RIGHT, top - overlapTop, top - overlapBottom)
        end
    end
end

local function createBarSnapshot(bar, name)
    return {
        bar = bar,
        name = name,
        shortName = nil,
        left = 0,
        bottom = 0,
        width = 0,
        height = 0,
        shown = true,
        strata = 'LOW',
        level = 1,
        host = nil,
        focused = false,
        selected = false,
        feedbackText = nil,
        preview = false,
        dragged = false,
        highlighted = false,
        grouped = false,
        isAnchor = false,
        covered = createSpans(),
        seams = createSpans()
    }
end

local function compareBarIds(a, b)
    local aId = a.bar.id
    local bId = b.bar.id
    local aNumbered = type(aId) == 'number'

    if aNumbered ~= (type(bId) == 'number') then
        return aNumbered
    end

    if aNumbered then
        return aId < bId
    end

    return tostring(aId) < tostring(bId)
end

function BarSnapshots:CreateAll(bars)
    local barSnapshots = {}
    local names = {}

    for _, bar in ipairs(bars) do
        local name = bar:GetDisplayName()
        tinsert(barSnapshots, createBarSnapshot(bar, name))
        tinsert(names, name)
    end

    table.sort(barSnapshots, compareBarIds)
    local shortNames = Addon.ShortNames:Get(names)

    for _, barSnapshot in ipairs(barSnapshots) do
        barSnapshot.shortName = shortNames[barSnapshot.name]
    end

    return barSnapshots
end

local function isDockedUnder(barSnapshot, other)
    local host = barSnapshot.host

    while host do
        if host == other then
            return true
        end

        host = host.host
    end

    return false
end

function BarSnapshots:GetDragTargets(barSnapshots, dragged)
    local targets = {}

    for _, barSnapshot in ipairs(barSnapshots) do
        if barSnapshot ~= dragged and hasRect(barSnapshot) and not isDockedUnder(barSnapshot, dragged) then
            tinsert(targets, barSnapshot)
        end
    end

    return targets
end

local mergeRoots = {}

local function mergesWithHost(barSnapshot)
    local host = barSnapshot.host

    return host ~= nil and host.shown == barSnapshot.shown
end

local function findMergeRoot(barSnapshot)
    local root = mergeRoots[barSnapshot]

    if not root then
        root = mergesWithHost(barSnapshot) and findMergeRoot(barSnapshot.host) or barSnapshot
        mergeRoots[barSnapshot] = root
    end

    return root
end

local function outlinesMerge(barSnapshot, other)
    return not (barSnapshot.selected or other.selected)
        and barSnapshot.highlighted == other.highlighted
        and findMergeRoot(barSnapshot) == findMergeRoot(other)
end

function BarSnapshots:Build(barSnapshots)
    local focused
    wipe(mergeRoots)

    for _, barSnapshot in ipairs(barSnapshots) do
        if barSnapshot.focused then
            focused = barSnapshot
        end

        barSnapshot.grouped = false
        wipeSpans(barSnapshot.covered)
        wipeSpans(barSnapshot.seams)
    end

    for _, barSnapshot in ipairs(barSnapshots) do
        local host = barSnapshot.host

        if host then
            barSnapshot.grouped = true
            host.grouped = true
        end

        barSnapshot.highlighted = focused ~= nil and (barSnapshot == focused or isDockedUnder(barSnapshot, focused))
    end

    for i, barSnapshot in ipairs(barSnapshots) do
        barSnapshot.isAnchor = barSnapshot.grouped and barSnapshot.host == nil

        for j = 1, i - 1 do
            local other = barSnapshots[j]

            if outlinesMerge(barSnapshot, other) then
                addTouchingSpans(barSnapshot.covered, barSnapshot, other)
                addTouchingSpans(other.covered, other, barSnapshot)
                addTouchingSpans(barSnapshot.seams, barSnapshot, other)
            end
        end
    end
end

Addon.BarSnapshots = BarSnapshots
