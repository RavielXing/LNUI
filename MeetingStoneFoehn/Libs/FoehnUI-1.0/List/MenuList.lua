-- 弹出式的短列表：搜索候选、下拉菜单都是它。一列、定高行，行数有上限（超了出滚动条、滚轮翻），框高按行数撑，
-- 打开自动尺寸后框宽也按最宽的那一行撑（菜单用；候选框两边都锚住了，宽度由锚点定）。
-- 条目少（几十条），每次刷新把露出来的几行全重画，不做浏览页那种按需摆行。刷新推到下一帧、同一帧里多次只跑一次。
-- 行用ListRow的子类：点击、悬停转成列表的OnItemClick/OnItemEnter/OnItemLeave，画行发OnItemFormatted(行, 条目)。
-- 选中只有两种：NONE（菜单）和RADIO（候选框）。RADIO记着选中的下标和条目（.selectedItem，业务换列表前会读它）。
local UI = LibStub('FoehnUI-1.0')

local floor, max, min = math.floor, math.max, math.min

local MenuList = UI:NewClass('MenuList', 'Frame.BackdropTemplate')

local DEFAULT_ITEM_HEIGHT = 20
-- 自动宽度时内容区最窄这么宽。
local MIN_AUTO_WIDTH = 20
-- 滚动条上下各让出一个箭头的高。
local SCROLLBAR_ARROW = 16

function MenuList:Constructor()
    self.rows = {}
    self.itemHeight = DEFAULT_ITEM_HEIGHT
    self.offset = 1
    self.scrollStep = 1
    self.paddingLeft, self.paddingRight, self.paddingTop, self.paddingBottom = 0, 0, 0, 0
    self:SetScript('OnShow', self.Refresh)
end

-- 数据和尺寸

function MenuList:SetItemList(list)
    self:StopGlide()
    self.itemList = list
end

function MenuList:GetItemList()
    return self.itemList
end

function MenuList:GetItem(index)
    local list = self.itemList
    return list and index and list[index]
end

function MenuList:GetItemCount()
    local list = self.itemList
    return list and #list or 0
end

function MenuList:SetItemClass(class)
    self.itemClass = class
end

function MenuList:SetItemHeight(height)
    self.itemHeight = height
    self:UpdateContentSize()
end

function MenuList:GetItemHeight()
    return self.itemHeight
end

-- 跟旧写法一样：只给一个数就是四边一样，只给左右就是上下跟左边一样。
function MenuList:SetPadding(left, right, top, bottom)
    left = left or 0
    self.paddingLeft = left
    self.paddingRight = right or left
    self.paddingTop = top or left
    self.paddingBottom = bottom or left
    self:UpdateContentSize()
end

function MenuList:GetPadding()
    return self.paddingLeft, self.paddingRight, self.paddingTop, self.paddingBottom
end

-- 只支持一列。旧接口设列数时顺手把滚动步长设成列数（一行），照旧。
function MenuList:SetColumnCount(count)
    self:SetScrollStep(count)
end

-- 最多露几行；不设就是有多少露多少。
function MenuList:SetRowCount(count)
    self.rowCount = count
end

function MenuList:GetRowCount()
    return self.rowCount or self:GetItemCount()
end

function MenuList:GetMaxCount()
    return self:GetRowCount()
end

function MenuList:SetAutoSize(flag)
    self.autoSize = flag
end

-- 自动宽度只看露出来的几行，滚动时记着最宽的那次，不让菜单忽宽忽窄；重新打开时从头量。
function MenuList:ResetAutoWidth()
    self.autoWidth = nil
end

-- 滚动

function MenuList:SetScrollStep(step)
    self.scrollStep = step
    if self.ScrollBar then
        self.ScrollBar:SetScrollStep(step)
    end
end

function MenuList:GetScrollStep()
    return self.scrollStep
end

local function MaxOffset(self)
    return max(1, self:GetItemCount() - min(self:GetRowCount(), self:GetItemCount()) + 1)
end

-- 第一行显示第几条。超出范围夹到边上。
function MenuList:SetOffset(offset)
    self.offset = min(max(floor(offset + 0.5), 1), MaxOffset(self))
    self:Refresh()
end

function MenuList:GetOffset()
    return self.offset
end

function MenuList:ScrollToRow(row)
    self:StopGlide()
    self:SetOffset(row)
end

-- 拖滑块、点滑槽时调。拖滑块时直接跟手，不然滑块会在光标和滑到的位置之间来回跳；点滑槽照样平滑。
function MenuList:OnScrollBarValue(row)
    local bar = self.ScrollBar
    if bar and bar:IsDraggingThumb() then
        self:StopGlide()
        self:SetOffset(row)
        return
    end
    self:ScrollSmooth(row)
end

-- 菜单滚动始终平滑（跟浏览列表一致），不受“平滑动画效果”开关影响。
-- glidePos是滑到的位置（带小数），offset只放取整后的行。要是每帧从取整后的offset起算，
-- 剩一行时一帧挪不到半行，取整又回原地，就永远停在差一行的地方。
function MenuList:ScrollSmooth(row)
    row = min(max(floor(row + 0.5), 1), MaxOffset(self))
    if row == self.offset and not self.glideTarget then
        self:SetOffset(row)
        return
    end
    if not self.glideFrame then
        local frame = CreateFrame('Frame', nil, self)
        frame:Hide()
        frame:SetScript('OnUpdate', function(_, elapsed)
            self:StepGlide(elapsed)
        end)
        -- 菜单一关（滑框跟着藏）就忘掉没滑完的目标，免得下次打开、换了表又往旧位置滑。
        -- 挂在滑框自己身上：菜单的OnHide子类会用SetScript整个换掉。建好先藏、再挂，免得这一下把目标清掉。
        frame:SetScript('OnHide', function()
            self.glideTarget, self.glidePos = nil, nil
        end)
        self.glideFrame = frame
    end
    self.glidePos = self.glidePos or self.offset
    self.glideTarget = row
    self.glideFrame:Show()
end

function MenuList:StopGlide()
    self.glideTarget, self.glidePos = nil, nil
    if self.glideFrame then
        self.glideFrame:Hide()
    end
end

function MenuList:StepGlide(elapsed)
    local target = self.glideTarget
    if not target then
        self:StopGlide()
        return
    end
    local value, done = UI:Glide(self.glidePos or self.offset, target, elapsed)
    self.glidePos = value
    local row = floor(value + 0.5)
    if row ~= self.offset then
        self:SetOffset(row)
    end
    if done then
        self:StopGlide()
    end
end

-- 连着滚几格从还没滑到的目标接着算，不然滑的途中再滚会少走几行。
local function OnMouseWheel(self, delta)
    self:ScrollSmooth((self.glideTarget or self.offset) - delta * self.scrollStep)
end

-- 上下箭头跟滚轮一样按步长滑，也从还没滑到的目标接着算（暴雪模板的箭头按滑块当时的值加减，连点会少走）。
local function OnArrowClick(button)
    local bar = button:GetParent()
    OnMouseWheel(bar.list, button == bar.ScrollUpButton and 1 or -1)
    PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
end

-- 第一次需要滚的时候才建滚动条、才接滚轮；不需要滚时滚轮留给底下的框。
local function GetScrollBar(self)
    local bar = self.ScrollBar
    if not bar then
        bar = UI:GetClass('ListScrollBar'):New(self)
        bar:SetPoint('TOPRIGHT', -self.paddingRight, -(SCROLLBAR_ARROW + self.paddingTop))
        bar:SetPoint('BOTTOMRIGHT', -self.paddingRight, SCROLLBAR_ARROW + self.paddingBottom)
        bar:SetScrollStep(self.scrollStep)
        bar.ScrollUpButton:SetScript('OnClick', OnArrowClick)
        bar.ScrollDownButton:SetScript('OnClick', OnArrowClick)
        self.ScrollBar = bar
        self:SetScript('OnMouseWheel', OnMouseWheel)
    end
    return bar
end

local function ScrollBarWidth(self)
    local bar = self.ScrollBar
    return bar and bar:IsShown() and bar:GetFixedWidth() or 0
end

-- 选中

function MenuList:SetSelectMode(mode)
    self.radio = mode:upper() == 'RADIO' or nil
    self.selected = nil
    self.selectedItem = nil
end

function MenuList:SetSelected(index)
    if not self.radio then
        return
    end
    local item = self:GetItem(index)
    if index ~= self.selected or item ~= self.selectedItem then
        self.selected = index
        self.selectedItem = item
        self:Refresh()
        self:Fire('OnSelectChanged', index, item)
    end
end

function MenuList:GetSelected()
    return self.selected
end

function MenuList:IsSelected(index)
    return self.selected ~= nil and self.selected == index
end

function MenuList:GetSelectedItem()
    return self:GetItem(self.selected)
end

-- 按条目找回下标（换过列表、条目挪了位置），找不到就清掉选中。
function MenuList:SetSelectedItem(item)
    if not self.radio then
        return
    end
    for i = 1, self:GetItemCount() do
        if self.itemList[i] == item then
            return self:SetSelected(i)
        end
    end
    self:SetSelected(nil)
end

-- 行

function MenuList:SetOwner(owner)
    self.owner = owner
end

function MenuList:GetOwner()
    return self.owner
end

local function PlaceRow(self, row, i)
    local y = -self.paddingTop - (i - 1) * self.itemHeight
    row:ClearAllPoints()
    row:SetHeight(self.itemHeight)
    row:SetPoint('TOPLEFT', self.paddingLeft, y)
    row:SetPoint('TOPRIGHT', -(self.paddingRight + ScrollBarWidth(self)), y)
end

local function GetRow(self, i)
    local row = self.rows[i]
    if not row then
        row = self.itemClass:New(self)
        row:Hide()
        row:SetOwner(self)
        row:SetFrameLevel(self:GetFrameLevel() + 1)
        self.rows[i] = row
        PlaceRow(self, row, i)
        UI:ApplyFont(row)
    end
    return row
end

-- 行高、边距变了，或者滚动条出现/消失（右边让不让位），重新摆一遍已有的行。
function MenuList:UpdateContentSize()
    for i, row in ipairs(self.rows) do
        PlaceRow(self, row, i)
    end
end

-- 刷新

local function OnFrame(self)
    self:SetScript('OnUpdate', nil)
    self:Update()
end

function MenuList:Refresh()
    self:SetScript('OnUpdate', OnFrame)
end

function MenuList:Update()
    self:SetScript('OnUpdate', nil)
    local count = self:GetItemCount()
    local shown = min(self:GetRowCount(), count)
    local maxOffset = max(1, count - shown + 1)
    local offset = min(self.offset, maxOffset)
    self.offset = offset

    if maxOffset > 1 or self.ScrollBar then
        GetScrollBar(self):Sync(1, maxOffset, offset)
    end

    local autoSize = self.autoSize
    local width = self.autoWidth or MIN_AUTO_WIDTH
    for i = 1, shown do
        local row = GetRow(self, i)
        local index = offset + i - 1
        row:Enable()
        row:SetID(index)
        row:SetChecked(self:IsSelected(index))
        row:Show()
        row:FireFormat()
        if autoSize and row.GetAutoWidth then
            width = max(width, row:GetAutoWidth())
        end
    end
    for i = shown + 1, #self.rows do
        self.rows[i]:Hide()
    end

    if autoSize and shown > 0 then
        self.autoWidth = width
        self:SetSize(ScrollBarWidth(self) + width + self.paddingLeft + self.paddingRight,
            self.paddingTop + shown * self.itemHeight + self.paddingBottom)
    end

    self:Fire('OnRefresh')
    -- 列表换过了，按条目把选中找回来。
    if self.selectedItem then
        self:SetSelectedItem(self.selectedItem)
    end
end
