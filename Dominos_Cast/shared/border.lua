
local _, Addon = ...
local LSM = LibStub('LibSharedMedia-3.0')

local TimerBorder = {}

local FLAT_BORDER_FILE = [[Interface\Buttons\WHITE8X8]]

local FLAT_BORDER_COLOR = CreateColor(0, 0, 0, 1)
local ART_BORDER_COLOR = CreateColor(1, 1, 1, 1)

local BORDER_OUTSET_RATIO = 5 / 16

local function getEdgeFile(borderID)
    if borderID == nil or borderID == 'None' then
        return
    end

    local edgeFile = LSM:Fetch(LSM.MediaType.BORDER, borderID)

    if edgeFile and edgeFile ~= '' then
        return edgeFile
    end
end

function TimerBorder:GetOutset(borderID, size)

    if not getEdgeFile(borderID) then
        return size
    end

    return size * BORDER_OUTSET_RATIO
end

function TimerBorder:GetStockColor(borderID)
    if getEdgeFile(borderID) then
        return ART_BORDER_COLOR
    end

    return FLAT_BORDER_COLOR
end

function TimerBorder:Apply(edgeFrame, region, shown, borderID, size, color)
    if not shown then
        edgeFrame:Hide()
        return
    end

    local edgeFile = getEdgeFile(borderID)
    local outset = self:GetOutset(borderID, size)

    edgeFrame:ClearAllPoints()
    edgeFrame:SetPoint('TOPLEFT', region, -outset, outset)
    edgeFrame:SetPoint('BOTTOMRIGHT', region, outset, -outset)
    edgeFrame:SetBackdrop({ edgeFile = edgeFile or FLAT_BORDER_FILE, edgeSize = size })

    edgeFrame:SetBackdropBorderColor((color or self:GetStockColor(borderID)):GetRGBA())

    edgeFrame:Show()
end

Addon.TimerBorder = TimerBorder
