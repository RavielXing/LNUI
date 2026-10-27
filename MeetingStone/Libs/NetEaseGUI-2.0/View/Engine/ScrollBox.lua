-- 列表的ScrollBox引擎：内胆换成暴雪原生回收（WowScrollBoxList加DataProvider），门面认的方法跟槽位引擎一样，换引擎时外面一行都不用改。
-- 跟槽位引擎故意不同的三处：行由内胆造、回收、摆位置，所以PositionRow是空实现；内胆视口高等于列表区高，底部照样露出下一行的一条边；
-- 行对象还是门面的NetEase行控件，只是挂在内胆给的宿主frame里，列、皮肤、选中、tooltip都不动。
-- 内胆的习性：box:SetView(view)一条就够，不用ScrollUtil和暴雪的滚动条；ScrollToElementData(data, AlignBegin)顶对齐精确到行；
-- 复用行时会重跑初始化函数；遍历可见行只能靠ForEachFrame，这台客户端没有EnumerateActiveElements。

local GUI = LibStub('NetEaseGUI-2.0')
local ScrollBox = LibStub:NewLibrary('NetEaseGUI-2.0.Engine.ScrollBox', 1)
if not ScrollBox then
    return
end

ScrollBox.__index = ScrollBox

local floor = math.floor

function ScrollBox:New(view)
    return setmetatable({ view = view, hosts = {}, order = {} }, self)
end

function ScrollBox:Attach()
    if not (CreateScrollBoxListLinearView and CreateDataProvider and ScrollBoxConstants) then
        error('这台客户端没有暴雪原生列表接口, 用不了 scrollbox 引擎')
    end
    if self.box then
        self.box:Show()
        return
    end

    local view = self.view
    local child = view:GetScrollChild()
    local box = CreateFrame('Frame', nil, child, 'WowScrollBoxList')
    box:SetClipsChildren(true)
    -- 滚轮归我们那条滚动条管：内胆自带的滚轮会自己偷偷滚，滑块不动，门面的offset也跟实际位置脱钩。
    box:EnableMouseWheel(false)
    box:SetScript('OnMouseWheel', nil)
    box:SetPoint('TOPLEFT', child, 'TOPLEFT', 0, 0)
    box:SetPoint('TOPRIGHT', child, 'TOPRIGHT', 0, 0)
    box:SetHeight(child:GetHeight())

    local listView = CreateScrollBoxListLinearView(0, 0, 0, 0, view:GetItemSpacing())
    listView:SetElementExtent(view:GetItemHeight())
    listView:SetElementInitializer('Frame', function(host, item)
        self:InitializeRow(host, item)
    end)
    box:SetView(listView)

    self.box = box
    self.listView = listView
    self.extent, self.spacing = view:GetItemHeight(), view:GetItemSpacing()
end

function ScrollBox:Detach()
    -- 不销毁内胆（来回切引擎不该越切越多frame），藏起来就行。
    if self.box then
        self.box:Hide()
    end
end

function ScrollBox:Invalidate()
    self.capacity = nil
end

-- 跟槽位引擎同一个式子，保证GetMaxCount（也就是滚动条格数）一模一样。
function ScrollBox:GetCapacity()
    local capacity = self.capacity
    if not capacity then
        local view = self.view
        local spacing = view:GetItemSpacing()
        local height = view:GetScrollChild():GetHeight()
        capacity = floor((height + spacing) / (view:GetItemHeight() + spacing))
        self.capacity = capacity
    end
    return capacity
end

function ScrollBox:PositionRow(i)
    -- 位置归内胆管。
end

-- 内胆把一条数据绑到宿主frame上时走这里。只负责造行（列、皮肤、回调都挂在OnItemCreated上），不填内容：
-- 内胆只在绑定变化时才调这里，光靠它会漏刷，所以填内容由ApplyRows每轮对每个可见行做一遍。
function ScrollBox:InitializeRow(host, item)
    local view = self.view
    local row = host.row
    if not row then
        row = view:CreateItemButton(host)
        row:ClearAllPoints()
        row:SetAllPoints(host)
        host.row = row

        self.created = (self.created or 0) + 1
        view:Fire('OnItemCreated', row, self.created)
    end
end

-- 把一行刷成第index条数据的样子，跟槽位引擎UpdateItems里那几行一致。
-- 注意：别在这里跳过重画。只比版本号会撞号，行里留着上一条的文字；再加上比数据对象也不行：
-- ItemButton:OnClick是拿GetID()去SetSelected的，跳过一次SetID行号就停在旧值，点了会选错队伍。真嫌贵就省上面的刷新链。
function ScrollBox:RefreshRow(row, index)
    local view = self.view
    row:SetID(index)
    row:SetHeight(view:GetItemHeight())
    row:SetChecked(view:IsSelected(index))
    row:Show()
    row:FireFormat()
end

-- 数据没变就别重喂内胆，重喂会把内胆整个重置，滚动时也不例外。
function ScrollBox:SyncData(count)
    local view = self.view
    local list = self.providerList
    local changed = not list or #list ~= count
    if not changed then
        for i = 1, count do
            if list[i] ~= view:GetItem(i) then
                changed = true
                break
            end
        end
    end
    if not changed then
        return
    end

    if not list then
        list = {}
        self.providerList = list
    end
    for i = 1, count do
        list[i] = view:GetItem(i)
    end
    for i = count + 1, #list do
        list[i] = nil
    end

    local map = self.indexByItem
    if not map then
        map = {}
        self.indexByItem = map
    end
    wipe(map)
    for i = 1, count do
        map[list[i]] = i
    end

    self.provider = CreateDataProvider(list)
    self.box:SetDataProvider(self.provider, ScrollBoxConstants.RetainScrollPosition)
end

function ScrollBox:ApplyRows()
    local view = self.view
    local box = self.box
    if not box then
        return
    end
    if view:GetReverse() then
        error('scrollbox 引擎不支持反向列表(目前没有列表用它), 要反向请切回 slots 引擎')
    end

    local createdBefore = self.created

    local child = view:GetScrollChild()
    local width, height = child:GetSize()
    box:SetSize(width, height)

    -- 行高和间距门面随时能改，变了要告诉内胆。
    local extent, spacing = view:GetItemHeight(), view:GetItemSpacing()
    if extent ~= self.extent or spacing ~= self.spacing then
        self.extent, self.spacing = extent, spacing
        self.listView:SetElementExtent(extent)
        self.capacity = nil
    end

    local count = view:GetItemCount()
    self:SyncData(count)

    local buttons = view.buttons
    local rowCount = self.rowCount or 0
    for i = 1, rowCount do
        buttons[i] = nil
    end
    self.rowCount = 0

    if count == 0 then
        return
    end

    local offset = view:GetOffset()
    local item = self.providerList[offset]
    if item then
        -- 诊断计数：同一份provider、同一个offset重复对齐了几次，正式逻辑不读。
        -- 挂在view上，别用局部变量，命名空间会把读过的全局缓存住。
        if self.msLastProvider == self.provider and self.msLastOffset == offset then
            view.msDupScroll = (view.msDupScroll or 0) + 1
        end
        self.msLastProvider, self.msLastOffset = self.provider, offset
        view.msScrollCalls = (view.msScrollCalls or 0) + 1
        box:ScrollToElementData(item, ScrollBoxConstants.AlignBegin)
    end

    -- buttons以内胆真正造出来的行为准（按数据下标排好），这样滚动条压到底时不会比槽位引擎少一行。
    local hosts, order = self.hosts, self.order
    wipe(hosts)
    local n = 0
    box:ForEachFrame(function(host, data)
        local index = self.indexByItem[data]
        if index and not hosts[index] then
            hosts[index] = host
            n = n + 1
            order[n] = index
        end
    end)
    for i = n + 1, #order do
        order[i] = nil
    end
    table.sort(order)

    for i = 1, n do
        local index = order[i]
        local row = hosts[index] and hosts[index].row
        buttons[i] = row
        if row then
            -- 每轮都把可见行刷一遍，少刷一轮就会有状态留在上一轮（选中高亮、成员点位、图标texcoords都在FireFormat里画）。
            self:RefreshRow(row, index)
        end
    end
    self.rowCount = n

    -- 带分组或斑马纹的列表（申请人那套）每轮要给可见行发组边界通知。
    if view:GetGroupHandle() or view:GetSingularAdapter() then
        self:ApplyGroups(n, order, hosts, view:GetGroupHandle())
    end

    -- 刚造出来的行，内胆要等它自己那一拍才摆好宿主frame的尺寸位置，而有些格子（比如成员列那套暴雪模板）按格子矩形算布局，
    -- 拿没摆好的矩形算就会摆错（重载后第一屏是乱的，滚一下才正常）。所以下一帧再补刷一遍。
    if self.created ~= createdBefore and C_Timer and C_Timer.After and not self.pendingRefresh then
        self.pendingRefresh = true
        C_Timer.After(0, function()
            self.pendingRefresh = nil
            view:Refresh()
        end)
    end
end

-- 分组和斑马纹通知，语义跟槽位引擎（Slots.lua）一样，只是行集合换成这一轮造出来的可见行，组跨屏时endButton就是窗口里那一行。
-- singularLine必须从数据算（第奇数个组为true），不能靠遍历顺序：懒加载时第一行可能不是组首。
function ScrollBox:ApplyGroups(n, order, hosts, groupHandle)
    local view = self.view
    if n == 0 then
        return
    end

    if not groupHandle then
        -- 只开了singularAdapter：按窗口里的行号奇偶，跟槽位引擎一样。
        for i = 1, n do
            local host = hosts[order[i]]
            if host and host.row then
                host.row:Group(i % 2 == 0)
            end
        end
        return
    end

    local list = self.providerList or {}
    local groupIndexOf = self.groupIndexOf
    if not groupIndexOf then
        groupIndexOf = {}
        self.groupIndexOf = groupIndexOf
    end
    wipe(groupIndexOf)

    local groupIndex = 1
    local prevGroupData
    for i = 1, #list do
        local groupData = groupHandle(list[i])
        if i > 1 and groupData ~= prevGroupData then
            groupIndex = groupIndex + 1
        end
        prevGroupData = groupData
        groupIndexOf[i] = groupIndex
    end

    local startIndex, endIndex
    local function flushGroup()
        local startHost = startIndex and hosts[startIndex]
        local startRow = startHost and startHost.row
        if startRow then
            local endHost = endIndex and hosts[endIndex]
            startRow:Group(groupIndexOf[startIndex] % 2 == 1, endHost and endHost.row)
            startRow:FireFormat()
        end

        for k = (startIndex or 0) + 1, endIndex or 0 do
            local host = hosts[k]
            if host and host.row then
                host.row:Group(nil, nil, startRow)
                -- 组内其余行的格子按块底色显没显示决定画不画按钮（申请人操作列），而底色是Group刚改的，
                -- 上面RefreshRow画的时候读到的还是上一次绑定留下的底色，所以要再画一次。槽位引擎先Group后绘制，不需要这步。
                host.row:FireFormat()
            end
        end

        startIndex, endIndex = nil, nil
    end

    for i = 1, n do
        local index = order[i]
        if startIndex and groupIndexOf[index] ~= groupIndexOf[startIndex] then
            flushGroup()
        end
        startIndex = startIndex or index
        endIndex = index
    end
    flushGroup()
end

function ScrollBox:Recycle()
    local view = self.view
    local buttons = view.buttons
    for i = 1, self.rowCount or 0 do
        buttons[i] = nil
    end
    self.rowCount = 0
    self.providerList = nil
    self.indexByItem = nil
    self.provider = nil
    self.capacity = nil
end
