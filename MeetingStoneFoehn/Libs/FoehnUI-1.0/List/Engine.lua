local UI = LibStub('FoehnUI-1.0')
local Engine = UI:NewMixin('ListEngine')

local floor = math.floor
local type, error = type, error

local DIVIDER_HEIGHT = 2
local DIVIDER_R, DIVIDER_G, DIVIDER_B, DIVIDER_A = 1, 0.82, 0, 0.45
local STRIP_R, STRIP_G, STRIP_B, STRIP_A = 0.03, 0.03, 0.05, 1
local SCROLLBAR_INSET = 16
local STRIP_LEVEL_GAP = 5

local function Round(v)
    return floor(v + 0.5)
end

local function OnFrame(self)
    self:SetScript('OnUpdate', nil)
    if self.pendingData then
        self.pendingData = nil
        self.pendingMeasure = nil
        self.pendingScroll = nil
        self:Update()
        self:Fire('OnRefresh')
        self:ReselectAfterRefresh()
    elseif self.pendingMeasure then
        self.pendingMeasure = nil
        self.pendingScroll = nil
        self:MeasureData()
        self:LayoutRows()
    elseif self.pendingScroll then
        self.pendingScroll = nil
        self:LayoutRows()
    end
end

local function Remeasure(self)
    self.pendingMeasure = true
    self:SetScript('OnUpdate', OnFrame)
end

local function OnSizeChanged(self)
    self:UpdateContentSize()
    if self.ApplyColumnWidths then
        self:ApplyColumnWidths()
    end
    if UI:IsSizing() then
        UI:DeferUntilSized(self, Remeasure)
    else
        self:Refresh()
    end
end

local function OnShow(self)
    self:Refresh()
end

local function OnMouseWheel(self, delta)
    local current = self.offset
    if current > self.maxOffset then
        current = self.maxOffset
    end
    self:ScrollToRow(current - delta * self:GetScrollStep())
end

local function FrozenRowOnClick(row, button, ...)
    local list = row:GetOwner()
    local original = list and list.frozenClicks[row]
    if original then
        original(row, button, ...)
    end
    if button == 'LeftButton' then
        row:SetChecked(false)
        local highlight = row:GetHighlightTexture()
        if highlight then
            highlight:Hide()
        end
        row:UnlockHighlight()
    end
end

function Engine:InitEngine()
    self.buttons = {}
    self.rows = {}
    self.frozenRows = {}
    self.frozenClicks = {}
    self.rowDividers = {}
    self.shadow = {}
    self.shadowCount = 0
    self.groupIndexOf = {}
    self.groupCount = 0

    self.offset = 1
    self.maxOffset = 1
    self.shownRows = 0
    self.scrollCount = 0
    self.frozenItemCount = 0
    self.frozenHeight = 0
    self.dividerIndex = 0
    self.createdRows = 0
    self.rowStep = 0
    self.scrollVersion = 0
    self.msScrollCalls, self.msDupScroll = 0, 0

    local content = CreateFrame('Frame', nil, self)
    content:SetPoint('TOPLEFT', self, 'TOPLEFT', 0, 0)
    content:SetClipsChildren(true)
    self.content = content

    local area = CreateFrame('Frame', nil, content)
    area:SetClipsChildren(true)
    self.scrollArea = area
    self.scrollAreaTop = nil

    local stack = CreateFrame('Frame', nil, area)
    stack:SetHeight(1)
    self.rowStack = stack
    self.stackShift = nil

    local strip = CreateFrame('Frame', nil, self)
    strip:SetPoint('TOPLEFT', self, 'TOPLEFT', 0, 0)
    strip:SetClipsChildren(true)
    strip:SetFrameLevel(content:GetFrameLevel() + STRIP_LEVEL_GAP)
    local background = strip:CreateTexture(nil, 'BACKGROUND')
    background:SetAllPoints(strip)
    background:SetColorTexture(STRIP_R, STRIP_G, STRIP_B, STRIP_A)
    local line = strip:CreateTexture(nil, 'ARTWORK')
    line:SetPoint('BOTTOMLEFT', strip, 'BOTTOMLEFT', 0, 0)
    line:SetPoint('BOTTOMRIGHT', strip, 'BOTTOMRIGHT', 0, 0)
    line:SetHeight(DIVIDER_HEIGHT)
    line:SetColorTexture(DIVIDER_R, DIVIDER_G, DIVIDER_B, DIVIDER_A)
    strip:SetHeight(1)
    strip:Hide()
    self.strip = strip

    self:SetScript('OnSizeChanged', OnSizeChanged)
    self:SetScript('OnShow', OnShow)
end

function Engine:SetItemClass(class)
    self.itemClass = class
end

function Engine:GetItemClass()
    local class = self.itemClass
    if not class then
        error('FoehnUI: call SetItemClass before the list shows any row', 2)
    end
    return class
end

function Engine:SetItemHeight(height)
    self.itemHeight = height
end

function Engine:GetItemHeight()
    return self.itemHeight or 20
end

function Engine:SetItemSpacing(spacing)
    self.itemSpacing = spacing
end

function Engine:GetItemSpacing()
    return self.itemSpacing or 0
end

function Engine:SetItemHighlightWithoutChecked(flag)
    self.highlightWithoutChecked = flag or nil
end

function Engine:SetGroupHandle(handle)
    if type(handle) == 'function' then
        self.groupHandle = handle
    end
end

function Engine:GetGroupHandle()
    return self.groupHandle
end

function Engine:SetSingularAdapter(flag)
    self.singularAdapter = flag
end

function Engine:GetSingularAdapter()
    return self.singularAdapter
end

function Engine:SetEngine()
end

function Engine:GetEngine()
    return self
end

function Engine:GetEngineName()
    return 'foehn'
end

function Engine:SetItemBoundRows()
end

function Engine:SetReverse(reverse)
    if reverse then
        error('FoehnUI: reversed lists are not supported', 2)
    end
end

function Engine:GetReverse()
    return nil
end

function Engine:GetScrollChild()
    return self.content
end

function Engine:SetFrozenItemPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.frozenPredicate then
        self.frozenPredicate = predicate
        self:Refresh()
    end
end

function Engine:SetScrollDividerPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.scrollDividerPredicate then
        self.scrollDividerPredicate = predicate
        self:Refresh()
    end
end

function Engine:Refresh()
    self.lastChangeToken = nil
    self.pendingData = true
    self:SetScript('OnUpdate', OnFrame)
end

function Engine:Update()
    local token = self:GetChangeToken()
    if token ~= nil and token == self.lastChangeToken then
        self.updateSkips = self.updateSkips + 1
        return
    end
    self.lastChangeToken = token
    self.updateRuns = self.updateRuns + 1

    self:UpdateSortArrows()
    self:Sort()
    self:UpdateFilter()
    self:RelocateSelection()
    self:MeasureData()
    self:LayoutRows()
end

function Engine:SetScrollStep(step)
    self.scrollStep = step
    if self.ScrollBar then
        self.ScrollBar:SetScrollStep(step)
    end
end

function Engine:GetScrollStep()
    return self.scrollStep or 1
end

function Engine:GetScrollBar()
    local bar = self.ScrollBar
    if not bar then
        bar = UI:GetClass('ListScrollBar'):New(self)
        bar:SetPoint('TOPRIGHT', self, 'TOPRIGHT', 0, -SCROLLBAR_INSET)
        bar:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 0, SCROLLBAR_INSET)
        bar:SetScrollStep(self:GetScrollStep())
        self.ScrollBar = bar
        self:EnableMouseWheel(true)
        self:SetScript('OnMouseWheel', OnMouseWheel)
    end
    return bar
end

function Engine:GetOffset()
    return self.offset
end

function Engine:ScrollToRow(row)
    row = Round(row)
    if row < 1 then
        row = 1
    end
    if row == self.offset then
        return
    end
    self.offset = row
    local bar = self.ScrollBar
    if bar then
        local maxOffset = self.maxOffset
        bar:Sync(1, maxOffset, row > maxOffset and maxOffset or row)
    end
    self.pendingScroll = true
    self:SetScript('OnUpdate', OnFrame)
end

function Engine:SetOffset(offset)
    self:ScrollToRow(offset)
end

function Engine:ScrollToTop()
    self.offset = 1
    self:Refresh()
end

function Engine:ScrollToBottom()
    self.offset = self.maxOffset
    self:Refresh()
end

function Engine:AtTop()
    return not self.ScrollBar or self.offset <= 1
end

function Engine:AtBottom()
    return not self.ScrollBar or self.offset >= self.maxOffset
end

function Engine:GetMaxCount()
    local spacing = self:GetItemSpacing()
    local height = self:GetHeight() - self.frozenHeight
    if height < 0 then
        height = 0
    end
    return floor((height + spacing) / (self:GetItemHeight() + spacing))
end

function Engine:UpdateContentSize()
    local width, height = self:GetWidth(), self:GetHeight()
    local bar = self.ScrollBar
    if bar and bar:IsShown() then
        width = width - bar:GetFixedWidth()
    end
    if width ~= self.contentWidth or height ~= self.contentHeight then
        self.contentWidth, self.contentHeight = width, height
        self.content:SetSize(width, height)
        self.strip:SetWidth(width)
    end
end

local function CountLeading(list, predicate)
    local n = 0
    while true do
        local item = list:GetItem(n + 1)
        if not item or not predicate(item) then
            return n
        end
        n = n + 1
    end
end

function Engine:MeasureData()
    self:UpdateContentSize()

    local count = self:GetItemCount()
    local height = self:GetHeight()
    local itemHeight, spacing = self:GetItemHeight(), self:GetItemSpacing()
    local step = itemHeight + spacing
    if step ~= self.rowStep then
        self:ReanchorRows(step)
    end

    local frozen = 0
    local predicate = self.frozenPredicate
    if predicate and count > 0 then
        frozen = CountLeading(self, predicate)
        local limit = floor((height + spacing) / step) - 1
        if limit < 0 then
            limit = 0
        end
        if frozen > limit then
            frozen = limit
        end
    end
    local frozenHeight = frozen > 0 and (frozen * step - spacing + DIVIDER_HEIGHT) or 0
    self.frozenItemCount = frozen
    self.frozenHeight = frozenHeight

    local divider = 0
    local dividerPredicate = self.scrollDividerPredicate
    if not predicate and dividerPredicate and count > 0 then
        divider = CountLeading(self, dividerPredicate)
        if divider >= count then
            divider = 0
        end
    end
    self.dividerIndex = divider

    local areaHeight = height - frozenHeight
    if areaHeight < 0 then
        areaHeight = 0
    end
    if self.scrollAreaTop ~= frozenHeight or self.scrollAreaHeight ~= areaHeight then
        local area = self.scrollArea
        area:ClearAllPoints()
        area:SetPoint('TOPLEFT', self.content, 'TOPLEFT', 0, -frozenHeight)
        area:SetPoint('TOPRIGHT', self.content, 'TOPRIGHT', 0, -frozenHeight)
        area:SetHeight(areaHeight)
        self.scrollAreaTop, self.scrollAreaHeight = frozenHeight, areaHeight
    end

    local scrollCount = count - frozen
    self.scrollCount = scrollCount
    local capacity = floor((areaHeight + spacing) / step)
    local maxOffset = scrollCount <= capacity and 1 or (scrollCount - capacity + 1)
    self.maxOffset = maxOffset
    local offset = self.offset
    if offset > maxOffset then
        offset = maxOffset
    end
    if offset < 1 then
        offset = 1
    end
    self.offset = offset
    if maxOffset > 1 or self.ScrollBar then
        self:GetScrollBar():Sync(1, maxOffset, offset)
    end

    self:ApplyFrozenRows(frozen, itemHeight, frozenHeight)

    local shadow = self.shadow
    local changed = scrollCount ~= self.shadowCount
    for i = 1, scrollCount do
        local item = self:GetItem(i + frozen)
        if shadow[i] ~= item then
            shadow[i] = item
            changed = true
        end
    end
    for i = scrollCount + 1, self.shadowCount do
        shadow[i] = nil
    end
    self.shadowCount = scrollCount
    if changed then
        self.scrollVersion = self.scrollVersion + 1
    end

    local handle = self.groupHandle
    if handle then
        local groupIndexOf = self.groupIndexOf
        local group, previous = 0, nil
        for i = 1, scrollCount do
            local data = handle(shadow[i])
            if i == 1 or data ~= previous then
                group = group + 1
            end
            previous = data
            groupIndexOf[i] = group
        end
        for i = scrollCount + 1, self.groupCount do
            groupIndexOf[i] = nil
        end
        self.groupCount = scrollCount
    end
end

function Engine:CreateRow(parent)
    local class = self:GetItemClass()
    local new = class.Create or class.New
    local row = new(class, parent, self.highlightWithoutChecked)
    row:Hide()
    row:SetOwner(self)
    row:SetFrameLevel(parent:GetFrameLevel() + 1)
    self.createdRows = self.createdRows + 1
    self.rowsAdded = true
    return row
end

local function AnchorRow(row, parent, y)
    row:ClearAllPoints()
    row:SetPoint('TOPLEFT', parent, 'TOPLEFT', 0, y)
    row:SetPoint('TOPRIGHT', parent, 'TOPRIGHT', 0, y)
end

function Engine:ReanchorRows(step)
    self.rowStep = step
    local rows, stack = self.rows, self.rowStack
    for k = 1, #rows do
        AnchorRow(rows[k], stack, -(k - 1) * step)
    end
    local frozenRows, strip = self.frozenRows, self.strip
    for k = 1, #frozenRows do
        AnchorRow(frozenRows[k], strip, -(k - 1) * step)
    end
end

function Engine:AcquireRow(k)
    local row = self.rows[k]
    if not row then
        row = self:CreateRow(self.rowStack)
        AnchorRow(row, self.rowStack, -(k - 1) * self.rowStep)
        self.rows[k] = row
        self:Fire('OnItemCreated', row, self.createdRows)
    end
    return row
end

function Engine:ApplyRowDivider(row, shown)
    local texture = self.rowDividers[row]
    if not shown then
        if texture then
            texture:Hide()
        end
        return
    end
    if not texture then
        texture = row:CreateTexture(nil, 'OVERLAY')
        texture:SetHeight(DIVIDER_HEIGHT)
        texture:SetPoint('BOTTOMLEFT', row, 'BOTTOMLEFT', 0, 0)
        texture:SetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, 0)
        texture:SetColorTexture(DIVIDER_R, DIVIDER_G, DIVIDER_B, DIVIDER_A)
        self.rowDividers[row] = texture
    end
    texture:Show()
end

function Engine:ApplyFrozenRows(frozen, itemHeight, frozenHeight)
    local strip = self.strip
    if frozen == 0 then
        strip:Hide()
        return
    end
    strip:SetHeight(frozenHeight)
    strip:Show()

    local rows = self.frozenRows
    local step = self.rowStep
    for i = 1, frozen do
        local row = rows[i]
        if not row then
            row = self:CreateRow(strip)
            AnchorRow(row, strip, -(i - 1) * step)
            rows[i] = row
            self:Fire('OnItemCreated', row, self.createdRows)
            self.frozenClicks[row] = row:GetScript('OnClick')
            row:SetSelectable(false)
            row:SetScript('OnClick', FrozenRowOnClick)
        end
        row:SetHeight(itemHeight)
        row:SetID(i)
        row:SetChecked(self:IsSelected(i))
        row:Show()
        row:FireFormat()
    end
    for i = frozen + 1, #rows do
        rows[i]:Hide()
    end
end

function Engine:LayoutRows()
    local buttons, rows = self.buttons, self.rows
    local count = self.scrollCount
    local frozen = self.frozenItemCount
    local shown = 0
    local first = 1
    local visible = Round(self.scrollAreaHeight or 0)

    if count > 0 and visible > 0 then
        local itemHeight, spacing = self:GetItemHeight(), self:GetItemSpacing()
        local step = self.rowStep
        local range = count * step - spacing - visible
        local top = 0
        if range > 0 then
            local offset = self.offset
            if offset > self.maxOffset then
                offset = self.maxOffset
            end
            top = (offset - 1) * step
            if top > range then
                top = range
            end
        end
        top = Round(top)

        first = 1 + floor(top / step)
        local bottom = first * step
        if spacing > 0 and bottom - spacing < top then
            first = first + 1
            bottom = bottom + step
        end
        local last = first
        local limit = top + visible
        while last < count and bottom < limit do
            last = last + 1
            bottom = bottom + step
        end
        if first <= count then
            shown = last - first + 1
        end

        local shift = top - (first - 1) * step
        if shift ~= self.stackShift then
            local stack = self.rowStack
            stack:ClearAllPoints()
            stack:SetPoint('TOPLEFT', self.scrollArea, 'TOPLEFT', 0, shift)
            stack:SetPoint('TOPRIGHT', self.scrollArea, 'TOPRIGHT', 0, shift)
            self.stackShift = shift
        end

        local divider = self.dividerIndex
        for k = 1, shown do
            local row = self:AcquireRow(k)
            local index = first + k - 1 + frozen
            row:SetID(index)
            row:SetHeight(itemHeight)
            row:SetChecked(self:IsSelected(index))
            row:Show()
            self:ApplyRowDivider(row, index == divider)
            row:FireFormat()
            buttons[k] = row
        end

        if shown > 0 then
            if self.msLastVersion == self.scrollVersion and self.msLastOffset == self.offset then
                self.msDupScroll = self.msDupScroll + 1
            end
            self.msLastVersion, self.msLastOffset = self.scrollVersion, self.offset
            self.msScrollCalls = self.msScrollCalls + 1
        end
    end

    for k = shown + 1, self.shownRows do
        buttons[k] = nil
        local row = rows[k]
        if row then
            row:Hide()
        end
    end
    self.shownRows = shown

    if self.groupHandle and shown > 0 then
        self:ApplyGroups(first, shown)
    end

    if self.rowsAdded then
        self.rowsAdded = nil
        self:Refresh()
    end
end

function Engine:ApplyGroups(first, shown)
    local buttons, groupIndexOf = self.buttons, self.groupIndexOf
    local startK = 1
    for k = 2, shown + 1 do
        if k > shown or groupIndexOf[first + k - 1] ~= groupIndexOf[first + startK - 1] then
            local head = buttons[startK]
            head:Group(groupIndexOf[first + startK - 1] % 2 == 1, buttons[k - 1])
            head:FireFormat()
            for j = startK + 1, k - 1 do
                local row = buttons[j]
                row:Group(nil, nil, head)
                row:FireFormat()
            end
            startK = k
        end
    end
end

function Engine:GetShownCount()
    local buttons = self.buttons
    for i = #buttons, 1, -1 do
        if buttons[i]:IsShown() then
            return i
        end
    end
    return 0
end

function Engine:GetButton(i)
    return self.buttons[i]
end

function Engine:GetFrozenItemCount()
    return self.frozenItemCount
end

function Engine:GetFrozenItemButton(index)
    return self.frozenRows[index]
end
