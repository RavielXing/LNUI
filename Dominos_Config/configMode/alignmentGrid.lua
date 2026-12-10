local _, Addon = ...
local ParentAddon = Addon:GetParent()
local AlignmentGrid = {}

function AlignmentGrid:GetScreenLines(width, height)
    return {
        xs = { math.floor(width / 2), 0, Round(width) },
        ys = { math.floor(height / 2), 0, Round(height) }
    }
end

function AlignmentGrid:GetGridLines(width, height, spacing)
    local cx = math.floor(width / 2)
    local cy = math.floor(height / 2)
    local xs = { cx }
    local ys = { cy }

    for x = spacing, cx, spacing do
        tinsert(xs, cx + x)
        tinsert(xs, cx - x)
    end

    for y = spacing, cy, spacing do
        tinsert(ys, cy + y)
        tinsert(ys, cy - y)
    end

    return { xs = xs, ys = ys }
end

local AlignmentGridMixin = {}

function AlignmentGridMixin:OnLoad()
    self.screenLinePool = self:CreateLinePool(EDIT_MODE_GRID_CENTER_LINE_COLOR)
    self.gridLinePool = self:CreateLinePool(EDIT_MODE_GRID_LINE_COLOR)
end

function AlignmentGridMixin:CreateLinePool(color)
    return CreateUnsecuredObjectPool(
        function()
            local line = Addon:CreateCrispTexture(self, 'ARTWORK')
            line:SetColorTexture(color:GetRGBA())

            return line
        end,

        Pool_HideAndClearAnchors
    )
end

function AlignmentGridMixin:OnShow()
    self:RegisterEvent('UI_SCALE_CHANGED')
    self:RegisterEvent('DISPLAY_SIZE_CHANGED')
    ParentAddon.RegisterCallback(self, 'ALIGNMENT_GRID_ENABLED', 'UpdateLines')
    ParentAddon.RegisterCallback(self, 'ALIGNMENT_GRID_SPACING_CHANGED', 'UpdateLines')
    self:UpdateLines()
end

function AlignmentGridMixin:OnHide()
    self:UnregisterEvent('UI_SCALE_CHANGED')
    self:UnregisterEvent('DISPLAY_SIZE_CHANGED')
    ParentAddon.UnregisterCallback(self, 'ALIGNMENT_GRID_ENABLED')
    ParentAddon.UnregisterCallback(self, 'ALIGNMENT_GRID_SPACING_CHANGED')
    self:ClearLines()
end

function AlignmentGridMixin:UpdateLines()

    if not self:IsVisible() then
        return
    end

    if ParentAddon:GetAlignmentGridEnabled() then
        self:PaintLines()
    else
        self:ClearLines()
    end
end

function AlignmentGridMixin:PaintLines()
    local pixel = ParentAddon:PixelsToUI(self, 1)
    local width, height = Addon:GetScreenPixelSize()
    local screenLines = AlignmentGrid:GetScreenLines(width, height)
    local gridLines = AlignmentGrid:GetGridLines(width, height, ParentAddon:GetAlignmentGridSpacing())
    self:ClearLines()

    for _, x in ipairs(screenLines.xs) do
        self:PaintLine(self.screenLinePool, true, Addon:KeepPixelLineOnScreen(x, width), pixel)
    end

    for _, y in ipairs(screenLines.ys) do
        self:PaintLine(self.screenLinePool, false, Addon:KeepPixelLineOnScreen(y, height), pixel)
    end

    for _, x in ipairs(gridLines.xs) do
        if not tContains(screenLines.xs, x) then
            self:PaintLine(self.gridLinePool, true, x, pixel)
        end
    end

    for _, y in ipairs(gridLines.ys) do
        if not tContains(screenLines.ys, y) then
            self:PaintLine(self.gridLinePool, false, y, pixel)
        end
    end
end

function AlignmentGridMixin:PaintLine(pool, vertical, at, pixel)
    local line = pool:Acquire()
    Addon:PlacePixelLine(line, self, vertical, at, pixel)
    line:Show()
end

function AlignmentGridMixin:ClearLines()
    self.screenLinePool:ReleaseAll()
    self.gridLinePool:ReleaseAll()
end

Addon.AlignmentGrid = AlignmentGrid
Addon.AlignmentGridMixin = AlignmentGridMixin
DominosConfigModeAlignmentGridMixin = AlignmentGridMixin
