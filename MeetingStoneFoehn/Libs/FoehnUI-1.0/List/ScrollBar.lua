-- 列表的竖滚动条。方向只有一个：玩家拖滑块、点上下箭头让值变了，告诉列表（list:OnScrollBarValue）。
-- 值的单位由列表定：浏览页那种表格按像素（拖动时内容连续跟手），短列表按行。
-- 列表要改滚动条（数据变了、范围变了、滚轮滚了）只走Sync，Sync期间值变了也不回调列表，所以不会出现
-- "列表设滚动条→滚动条回调列表→列表再刷新"这种重入。
local UI = LibStub('FoehnUI-1.0')
local ScrollBar = UI:NewClass('ListScrollBar', 'Slider.UIPanelScrollBarTemplate')

local floor = math.floor

-- 列表区给滚动条让出的宽度（模板的滑块16宽，两边各留1）。
local FIXED_WIDTH = 18

local function OnValueChanged(self, value)
    value = floor(value + 0.5)
    if value == self.current then
        return
    end
    self.current = value
    self:UpdateArrows()
    if not self.syncing then
        self.list:OnScrollBarValue(value)
    end
end

local function OnMinMaxChanged(self, low, high)
    self.low, self.high = low, high
    self:UpdateArrows()
    self:SetShown(low ~= high)
end

-- 滚动条出现或消失，列表区宽度跟着变，表头宽度也要跟着重算。
local function OnShownChanged(self)
    if self.list.OnScrollBarShownChanged then
        self.list.OnScrollBarShownChanged(self.list)
    end
    self.list:UpdateContentSize()
    if self.list.ApplyColumnWidths then
        self.list:ApplyColumnWidths()
    end
end

function ScrollBar:Constructor(list)
    self.list = list
    -- 模板里上下箭头的点击按self.scrollStep步进（暴雪UIPanelScrollBarScrollUpButton_OnClick）。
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

-- 列表单向推过来：范围和当前值。期间滑块自己发的OnValueChanged只记值、不回调列表。
function ScrollBar:Sync(low, high, value)
    self.syncing = true
    self:SetMinMaxValues(low, high)
    self:SetValue(value)
    self.syncing = nil
    -- 值没变时滑块不发OnValueChanged，记下的值和箭头状态在这里补齐。
    self.low, self.high, self.current = low, high, value
    self:UpdateArrows()
end

-- 只挪滑块（平滑滚动时每帧跟着内容走）：范围没变，不重设。
function ScrollBar:SyncValue(value)
    if value == self.current then
        return
    end
    self.syncing = true
    self:SetValue(value)
    self.syncing = nil
    self.current = value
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
