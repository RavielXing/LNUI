-- 列表的槽位引擎，就是网易那套：屏幕上固定一排按钮，滚动时反复换数据换标签。
-- 门面（ListView）只通过Attach、Detach、Invalidate、GetCapacity、ApplyRows、PositionRow、Recycle跟引擎打交道，换引擎时外面一行都不用改。
-- ApplyRows按当前数据、尺寸和offset摆好行，并写好view.buttons；GetCapacity给门面的GetMaxCount用；Recycle只在换引擎时调。
-- 行对象还是门面造的（itemClass、SetOwner、OnItemCreated），引擎只管摆哪一行、摆在哪、填什么。

local GUI = LibStub('NetEaseGUI-2.0')
local Slots = LibStub:NewLibrary('NetEaseGUI-2.0.Engine.Slots', 1)
if not Slots then
    return
end

-- 实例拿这张表当metatable，所以得指向自己，不然实例上取不到方法。
Slots.__index = Slots

local floor = math.floor

function Slots:New(view)
    return setmetatable({ view = view }, self)
end

function Slots:Attach()
end

function Slots:Detach()
end

function Slots:Invalidate()
    self.capacity = nil
end

-- 可见行数：(高+间距)/(行高+间距)向下取整。
function Slots:GetCapacity()
    local capacity = self.capacity
    if not capacity then
        local view = self.view
        local itemHeight = view:GetItemHeight()
        local itemSpacing = view:GetItemSpacing()
        local height = view:GetScrollChild():GetHeight()
        capacity = floor((height + itemSpacing) / (itemHeight + itemSpacing))
        self.capacity = capacity
    end
    return capacity
end

function Slots:PositionRow(i)
    local view = self.view
    local button = view:GetButton(i)
    button:ClearAllPoints()
    local itemSpacing = view:GetItemSpacing()

    if view:GetReverse() then
        if i == 1 then
            button:SetPoint('BOTTOMLEFT')
            button:SetPoint('BOTTOMRIGHT')
        else
            button:SetPoint('BOTTOMLEFT', view:GetButton(i-1), 'TOPLEFT', 0, itemSpacing)
            button:SetPoint('BOTTOMRIGHT', view:GetButton(i-1), 'TOPRIGHT', 0, itemSpacing)
        end
    else
        if i == 1 then
            button:SetPoint('TOPLEFT')
            button:SetPoint('TOPRIGHT')
        else
            button:SetPoint('TOPLEFT', view:GetButton(i-1), 'BOTTOMLEFT', 0, -itemSpacing)
            button:SetPoint('TOPRIGHT', view:GetButton(i-1), 'BOTTOMRIGHT', 0, -itemSpacing)
        end
    end
end

function Slots:ApplyRows()
    if self.view.itemBoundRows then
        return self:ApplyBoundRows()
    end

    local view = self.view
    local offset = view:GetOffset()
    local itemCount = view:GetItemCount()
    local maxCount = self:GetCapacity()
    local itemHeight = view:GetItemHeight()
    local realCount

    if itemCount > maxCount then
        if view:GetReverse() then
            if not view:AtTop() then
                offset = offset - 1
            end
        else
            if view:AtBottom() then
                offset = offset - 1
            end
        end
        realCount = maxCount + 1
    else
        realCount = itemCount
    end

    local isSingularAdapter = view:GetSingularAdapter()
    local groupHandle = view:GetGroupHandle()
    local prevItemGroupData, startButton, endButton
    local singularLine = true

    for i = 1, realCount do
        local index = view:GetReverse() and offset + realCount - i or offset + i - 1
        local button = view:GetButton(i)
        button:SetID(index)
        button:SetHeight(itemHeight)
        button:SetChecked(view:IsSelected(index))
        button:Show()

        if groupHandle then
            local item = view:GetItem(index)
            local itemGroupData = groupHandle(item)

            startButton = startButton or button
            endButton = endButton or button
            prevItemGroupData = prevItemGroupData or itemGroupData

            if itemGroupData == prevItemGroupData then
                button:Group(nil, nil, startButton)
                endButton = button
            else
                startButton:Group(singularLine, endButton)
                startButton:FireFormat()

                startButton = button
                endButton = button
                singularLine = not singularLine
            end

            prevItemGroupData = itemGroupData

            if i == realCount then
                startButton:Group(singularLine, endButton)
                startButton:FireFormat()
            end
        elseif isSingularAdapter then
            button:Group(i % 2 == 0)
        end

        button:FireFormat()
    end

    for i = realCount + 1, #view.buttons do
        view:GetButton(i):Hide()
    end
end

function Slots:Recycle()
    local view = self.view
    for i = 1, #view.buttons do
        local row = view.buttons[i]
        if row then
            row:Hide()
        end
    end
    local pool = self.rowPool
    if pool then
        for i = 1, #pool do
            pool[i]:Hide()
        end
    end
end

---- 下面这套给行跟着数据走（itemBoundRows）用，只被ApplyRows调。

-- 拿一条数据对应的行：有就复用，没有就从空转的行里挑一个，实在没有才新建。
function Slots:AcquireBoundRow(item)
    local view = self.view
    local map = self.rowMap
    if not map then
        map = setmetatable({}, {__mode = 'k'})
        self.rowMap = map
    end

    local row = map[item]
    if row then
        return row
    end

    local pool = self.rowPool
    if not pool then
        pool = {}
        self.rowPool = pool
    end

    for i = 1, #pool do
        local spare = pool[i]
        if not spare.boundItem then
            spare.boundItem = item
            spare.boundRevision = nil
            map[item] = spare
            return spare
        end
    end

    local parent = view:GetScrollChild()
    row = view:CreateItemButton(parent)
    row.boundItem = item
    pool[#pool + 1] = row
    map[item] = row
    view:Fire('OnItemCreated', row, #pool)
    return row
end

-- 行离开视野：解开绑定当备用，免得池子随着滚动越涨越大。
function Slots:ReleaseBoundRow(row)
    local item = row.boundItem
    if item then
        self.rowMap[item] = nil
        row.boundItem = nil
        row.boundRevision = nil
    end
    row:Hide()
end

function Slots:ApplyBoundRows()
    local view = self.view
    local offset = view:GetOffset()
    local itemCount = view:GetItemCount()
    local maxCount = self:GetCapacity()
    local itemHeight = view:GetItemHeight()
    local itemSpacing = view:GetItemSpacing()
    local realCount

    if itemCount > maxCount then
        if view:GetReverse() then
            if not view:AtTop() then
                offset = offset - 1
            end
        else
            if view:AtBottom() then
                offset = offset - 1
            end
        end
        realCount = maxCount + 1
    else
        realCount = itemCount
    end

    local child = view:GetScrollChild()
    local step = itemHeight + itemSpacing
    local buttons = view.buttons
    local frameId = (self.frameId or 0) + 1
    self.frameId = frameId

    for i = 1, realCount do
        local index = view:GetReverse() and offset + realCount - i or offset + i - 1
        local item = view:GetItem(index)
        if item then
            local row = self:AcquireBoundRow(item)
            row.boundFrame = frameId
            buttons[i] = row
            row:SetID(index)
            row:SetHeight(itemHeight)
            row:SetChecked(view:IsSelected(index))

            row:ClearAllPoints()
            row:SetPoint('TOPLEFT', child, 'TOPLEFT', 0, -(i - 1) * step)
            row:SetPoint('TOPRIGHT', child, 'TOPRIGHT', 0, -(i - 1) * step)
            row:Show()

            local getter = item.GetRevision
            local revision = getter and getter(item)
            if row.boundRevision ~= revision or row.boundIndex ~= index then
                row.boundRevision = revision
                row.boundIndex = index
                row:FireFormat()
            end
        else
            buttons[i] = nil
        end
    end

    for i = realCount + 1, #buttons do
        buttons[i] = nil
    end

    -- 本轮没进窗口的行放回池子。
    local pool = self.rowPool
    if pool then
        for i = 1, #pool do
            local row = pool[i]
            if row.boundItem and row.boundFrame ~= frameId then
                self:ReleaseBoundRow(row)
            end
        end
    end
end
