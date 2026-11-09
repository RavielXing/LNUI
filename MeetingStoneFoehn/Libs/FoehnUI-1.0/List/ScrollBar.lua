local UI = LibStub('FoehnUI-1.0')
local ScrollBar = UI:NewClass('ListScrollBar', 'Slider.UIPanelScrollBarTemplate')

local floor = math.floor

local FIXED_WIDTH = 18

local function OnValueChanged(self, value)
    value = floor(value + 0.5)
    if value == self.current then
        return
    end
    self.current = value
    self:UpdateArrows()
    if not self.syncing then
        self.list:ScrollToRow(value)
    end
end

local function OnMinMaxChanged(self, low, high)
    self.low, self.high = low, high
    self:UpdateArrows()
    self:SetShown(low ~= high)
end

local function OnShownChanged(self)
    self.list:UpdateContentSize()
end

function ScrollBar:Constructor(list)
    self.list = list
    self.scrollStep = 1
    self.low, self.high, self.current = 1, 1, 1
    self:SetValueStep(1)
    self:SetStepsPerPage(1)
    self:SetScript('OnValueChanged', OnValueChanged)
    self:SetScript('OnMinMaxChanged', OnMinMaxChanged)
    self:Sync(1, 1, 1)
    self:Hide()
    self:SetScript('OnShow', OnShownChanged)
    self:SetScript('OnHide', OnShownChanged)
end

function ScrollBar:Sync(low, high, value)
    self.syncing = true
    self:SetMinMaxValues(low, high)
    self:SetValue(value)
    self.syncing = nil
    self.low, self.high, self.current = low, high, value
    self:UpdateArrows()
end

function ScrollBar:UpdateArrows()
    local up, down = self.ScrollUpButton, self.ScrollDownButton
    if up then
        up:SetEnabled(self.current ~= self.low)
    end
    if down then
        down:SetEnabled(self.current ~= self.high)
    end
end

function ScrollBar:SetScrollStep(step)
    self.scrollStep = step
    self:SetStepsPerPage(step)
end

function ScrollBar:GetFixedWidth()
    return FIXED_WIDTH
end
