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

-- 冻结条底部的分隔线高度（像素），把置顶块和下面的滚动区分开。
local FROZEN_DIVIDER_HEIGHT = 2

function ScrollBox:New(view)
    return setmetatable({
        view = view,
        hosts = {},
        order = {},
        -- 滚动分割线纹理按行缓存，行被回收复用后由RefreshRow按新下标重判显隐。
        rowDividers = setmetatable({}, {__mode = 'k'}),
    }, self)
end

function ScrollBox:Attach()
    if not (CreateScrollBoxListLinearView and CreateDataProvider and ScrollBoxConstants) then
        error('这台客户端没有暴雪原生列表接口, 用不了 scrollbox 引擎')
    end
    local view = self.view
    -- 冻结行数问引擎要：滚动条在摆行之前就要用，读上一轮写下的字段会差一拍。
    view.frozenCountProvider = function() return self:GetFrozenCount() end
    if self.box then
        self.box:Show()
        return
    end

    local child = view:GetScrollChild()
    -- 列表区整体裁剪：内胆内容万一超出自己的可视框，也不会漏到置顶区或列表区外面。
    child:SetClipsChildren(true)
    local box = CreateFrame('Frame', nil, child, 'WowScrollBoxList')
    box:SetClipsChildren(true)
    -- 滚轮归我们那条滚动条管：内胆自带的滚轮会自己偷偷滚，滑块不动，门面的offset也跟实际位置脱钩。
    box:EnableMouseWheel(false)
    box:SetScript('OnMouseWheel', nil)
    box:SetPoint('TOPLEFT', child, 'TOPLEFT', 0, 0)
    box:SetPoint('TOPRIGHT', child, 'TOPRIGHT', 0, 0)
    box:SetHeight(child:GetHeight())

    -- 置顶冻结条：开着冻结时列表最前面那几行（在申请的队伍）画在条里，永远贴在列表区顶部，滚动不跟着走。
    -- 没开冻结或没有置顶行时整条藏掉，行为和以前一模一样。条不接鼠标，滚轮照样从它上面滚到列表。
    -- 条直接挂在列表门面frame上，不挂滚动子体：滚动子体是原生ScrollFrame的滚动对象，任何原生滚动位移都会
    -- 带动挂在它上面的frame；挂门面后置顶行跟滚动子体彻底解耦，任何情况下都钉死在列表顶部。
    -- 存在门面上反复用：换引擎会新建一个引擎对象，条和行要是跟着引擎走，旧的就留在门面底下越积越多。
    local strip = view.__msFrozenStrip
    if not strip then
        strip = CreateFrame('Frame', nil, view)
        view.__msFrozenStrip = strip
    end
    -- 压过内胆一层：拉到最底部时内胆视口顶部会露一条被裁掉一半的行边，提层保证它叠不到置顶区上。
    strip:SetClipsChildren(true)
    strip:SetFrameLevel(box:GetFrameLevel() + 5)
    strip:ClearAllPoints()
    strip:SetPoint('TOPLEFT', view, 'TOPLEFT', 0, 0)
    strip:SetHeight(0)
    strip:Hide()

    -- 冻结条底色：不透明暗色把置顶块从滚动区里衬出来，同时盖住底下任何漏绘的行边；底部一条金色分隔线标出分界。
    if not strip.__msBg then
        local stripBg = strip:CreateTexture(nil, 'BACKGROUND')
        stripBg:SetAllPoints(strip)
        stripBg:SetColorTexture(0.03, 0.03, 0.05, 1)
        strip.__msBg = stripBg
        local stripLine = strip:CreateTexture(nil, 'ARTWORK')
        stripLine:SetPoint('BOTTOMLEFT', strip, 'BOTTOMLEFT', 0, 0)
        stripLine:SetPoint('BOTTOMRIGHT', strip, 'BOTTOMRIGHT', 0, 0)
        stripLine:SetHeight(FROZEN_DIVIDER_HEIGHT)
        stripLine:SetColorTexture(1, 0.82, 0, 0.45)
        strip.__msLine = stripLine
    end

    local listView = CreateScrollBoxListLinearView(0, 0, 0, 0, view:GetItemSpacing())
    listView:SetElementExtent(view:GetItemHeight())
    listView:SetElementInitializer('Frame', function(host, item)
        -- 行内容别漏出宿主：内胆滚到最底部时顶上那半行会画到盒子外、叠进置顶区。
        -- 标了rowOverflow的列表（申请人列表，多人按钮要跨行）且没开置顶冻结时不裁；视口外照样由内胆和列表区裁。
        host:SetClipsChildren(not (view.rowOverflow and not view.frozenPredicate))
        self:InitializeRow(host, item)
    end)
    box:SetView(listView)

    self.box = box
    self.listView = listView
    self.strip = strip
    self.frozenRows = view.__msFrozenRows
    if not self.frozenRows then
        self.frozenRows = {}
        view.__msFrozenRows = self.frozenRows
    end
    self.extent, self.spacing = view:GetItemHeight(), view:GetItemSpacing()
end

function ScrollBox:Detach()
    -- 不销毁内胆（来回切引擎不该越切越多frame），藏起来就行。
    if self.box then
        self.box:Hide()
    end
    if self.strip then
        self.strip:Hide()
    end
    -- 引擎不在了，冻结行数没人维护，别让滚动条/遮罩读到上一轮的数。
    local view = self.view
    view.frozenCountProvider = nil
    view.frozenItemCount = 0
    view.frozenItemButtons = nil
end

function ScrollBox:Invalidate()
    self.capacity = nil
end

-- 跟槽位引擎同一个式子，保证GetMaxCount（也就是滚动条格数）一模一样。
-- 开着置顶冻结时可视高要减去冻结条，而且置顶数量会随数据变，别缓存，免得滚动范围错一轮。
function ScrollBox:GetCapacity()
    local view = self.view
    local spacing = view:GetItemSpacing()
    if view.frozenPredicate then
        local height = view:GetScrollChild():GetHeight() - self:GetFrozenHeight()
        if height < 0 then
            height = 0
        end
        return floor((height + spacing) / (view:GetItemHeight() + spacing))
    end
    local capacity = self.capacity
    if not capacity then
        local height = view:GetScrollChild():GetHeight()
        capacity = floor((height + spacing) / (view:GetItemHeight() + spacing))
        self.capacity = capacity
    end
    return capacity
end

-- 数列表最前面连续满足判定的行数。判定没开是0。每轮现算不缓存：是否在申请会变，但数据对象没换，缓存会读到旧的。
local function CountTopRows(view, predicate)
    if not predicate then
        return 0
    end
    local n = 0
    while true do
        local item = view:GetItem(n + 1)
        if not item or not predicate(item) then
            break
        end
        n = n + 1
    end
    return n
end

-- 置顶冻结条放几行：列表最前面连续满足冻结判定的行数。判定没开时是0，行为跟以前一样。
-- 最多占到“整屏放得下的行数减一”，给滚动区至少留一行；否则申请多了冻结条会把列表压没、还会溢出到列表下面。
function ScrollBox:GetFrozenCount()
    local view = self.view
    local n = CountTopRows(view, view.frozenPredicate)
    if n == 0 then
        return 0
    end
    local spacing = view:GetItemSpacing()
    local maxRows = floor((view:GetScrollChild():GetHeight() + spacing) / (view:GetItemHeight() + spacing)) - 1
    if maxRows < 0 then
        maxRows = 0
    end
    if n > maxRows then
        n = maxRows
    end
    return n
end

-- 非冻结模式（置顶悬浮关掉）下“已申请块”的行数：已申请的队伍靠排序置顶档排在最上面，
-- 判定跟冻结同源（GetSortPin==0），只是不冻结、跟着列表滚。
function ScrollBox:GetDividerCount()
    return CountTopRows(self.view, self.view.scrollDividerPredicate)
end

-- 分割线画在哪一行下面：就是已申请块的行数。没有已申请、或者整屏都是已申请（没有分界）时是0；
-- 冻结模式不画，冻结条自己带一条。
function ScrollBox:GetDividerIndex(count, frozen)
    if frozen then
        return 0
    end
    local n = self:GetDividerCount()
    if n <= 0 or n >= count then
        return 0
    end
    return n
end

-- 置顶条占多高：n行×(行高+间距)，再减去末尾那一小段间距，最后加上底部分隔线。
function ScrollBox:GetFrozenHeight()
    local n = self:GetFrozenCount()
    if n == 0 then
        return 0
    end
    local view = self.view
    local step = view:GetItemHeight() + view:GetItemSpacing()
    return n * step - view:GetItemSpacing() + FROZEN_DIVIDER_HEIGHT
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
    -- 行会被回收复用，分割线按这一轮的下标重判，不会残留上一次的显隐。
    self:ApplyRowDivider(row, index == self.dividerIndex)
    row:FireFormat()
end

-- 滚动分割线：跟冻结条底部那条同色同高，挂在已申请块最后一行的下边，随内容一起滚。
function ScrollBox:ApplyRowDivider(row, shown)
    local tex = self.rowDividers[row]
    if not shown then
        if tex then
            tex:Hide()
        end
        return
    end
    if not tex then
        tex = row:CreateTexture(nil, 'OVERLAY')
        tex:SetHeight(FROZEN_DIVIDER_HEIGHT)
        tex:SetPoint('BOTTOMLEFT', row, 'BOTTOMLEFT', 0, 0)
        tex:SetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, 0)
        tex:SetColorTexture(1, 0.82, 0, 0.45)
        self.rowDividers[row] = tex
    end
    tex:Show()
end

-- 数据没变就别重喂内胆，重喂会把内胆整个重置，滚动时也不例外。
-- frozenCount>0时内胆只装置顶条下面的那部分数据（置顶行画在冻结条里），喂进去的下标按列表真实下标换算。
function ScrollBox:SyncData(count, frozenCount)
    local view = self.view
    local list = self.providerList
    local scrollCount = count - (frozenCount or 0)
    local changed = not list or #list ~= scrollCount
    if not changed then
        for i = 1, scrollCount do
            if list[i] ~= view:GetItem(i + frozenCount) then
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
    for i = 1, scrollCount do
        list[i] = view:GetItem(i + frozenCount)
    end
    for i = scrollCount + 1, #list do
        list[i] = nil
    end

    local map = self.indexByItem
    if not map then
        map = {}
        self.indexByItem = map
    end
    wipe(map)
    for i = 1, scrollCount do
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

    -- 行高和间距门面随时能改，变了要告诉内胆。
    local extent, spacing = view:GetItemHeight(), view:GetItemSpacing()
    if extent ~= self.extent or spacing ~= self.spacing then
        self.extent, self.spacing = extent, spacing
        self.listView:SetElementExtent(extent)
        self.capacity = nil
    end

    local count = view:GetItemCount()

    -- 置顶冻结：列表最前面那几条（在申请的队伍）画进冻结条，永远贴在列表区顶部；
    -- 内胆只装剩下的部分，滚动范围跟着缩短。没开冻结时frozenCount是0，整条链路跟以前一样。
    local frozenCount = 0
    if view.frozenPredicate and count > 0 then
        frozenCount = self:GetFrozenCount()
    end
    -- 非冻结时的滚动分割线：置顶悬浮关掉后，已申请的队伍仍靠排序置顶档排在最上面、跟着列表滚，
    -- 在已申请块末尾那行下面画一条跟冻结条一样的线。开冻结时条自带线，不重复画。
    local dividerIndex = 0
    if count > 0 then
        dividerIndex = self:GetDividerIndex(count, view.frozenPredicate)
    end
    self.dividerIndex = dividerIndex
    local frozenHeight = self:GetFrozenHeight()
    if frozenHeight ~= self.frozenHeight then
        self.frozenHeight = frozenHeight
        self.capacity = nil
    end
    self:ApplyFrozenRows(frozenCount, extent, frozenHeight)

    -- 内胆从冻结条下面开始，可视高减去冻结条。
    local boxTop = -frozenHeight
    if self.boxTop ~= boxTop then
        self.boxTop = boxTop
        box:ClearAllPoints()
        box:SetPoint('TOPLEFT', child, 'TOPLEFT', 0, boxTop)
        box:SetPoint('TOPRIGHT', child, 'TOPRIGHT', 0, boxTop)
    end
    local boxHeight = height - frozenHeight
    if boxHeight < 0 then
        boxHeight = 0
    end
    if frozenHeight > 0 then
        -- 内胆可视高取整到整行：原生内胆滚到底部时会贴底对齐，可视高不是整行的话，视口顶部会露一条
        -- 被裁掉一半的行，那半条会漏到置顶区上方（穿模）。取整到整行后行边界永远对齐，顶部不再出半行；
        -- 取整多出来的高度让它伸到列表区底下，由列表区整体裁掉，正好保留"底部露出下一行一条边"的老样子。
        local capacity = floor((boxHeight + spacing) / (extent + spacing))
        boxHeight = (capacity + 1) * (extent + spacing) - spacing
    end
    box:SetSize(width, boxHeight)

    self:SyncData(count, frozenCount)

    local buttons = view.buttons
    local rowCount = self.rowCount or 0
    for i = 1, rowCount do
        buttons[i] = nil
    end
    self.rowCount = 0

    if count == 0 then
        return
    end

    -- 滚动条的offset已经是“可滚行”的下标（冻结行不占滚动条），直接拿来对齐内胆；列表下标再加上冻结行数。
    local offset = view:GetOffset()
    local boxIndex = offset
    if boxIndex < 1 then
        boxIndex = 1
    end
    if boxIndex > #self.providerList then
        boxIndex = #self.providerList
    end
    local item = self.providerList[boxIndex]
    if item then
        -- 诊断计数：同一份provider、同一个offset重复对齐了几次，正式逻辑不读。
        -- 挂在view上，别用局部变量，命名空间会把读过的全局缓存住。
        if self.msLastProvider == self.provider and self.msLastOffset == boxIndex then
            view.msDupScroll = (view.msDupScroll or 0) + 1
        end
        self.msLastProvider, self.msLastOffset = self.provider, boxIndex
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
            -- 内胆下标转回列表下标（加上冻结行数），画出来的行号、选中态都对得上列表。
            self:RefreshRow(row, index + frozenCount)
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

-- 把列表最前面frozenCount行画进冻结条，随数据逐轮重刷；没开或没有置顶行时把条整个藏掉。
-- 行用跟内胆同一个路子造（CreateItemButton），列、皮肤、tooltip、回调都跟普通行一致，只是位置由条管。
function ScrollBox:ApplyFrozenRows(frozenCount, extent, frozenHeight)
    local view = self.view
    local strip = self.strip
    if not strip then
        return
    end

    if frozenCount == 0 then
        strip:Hide()
        view.frozenItemCount = 0
        return
    end

    local spacing = self.spacing
    local step = extent + spacing
    strip:Show()
    -- 条挂在门面上、没有横向锚点，宽度每轮按滚动子体实际宽度（减去滚动条那一段）显式设，别盖到滚动条。
    strip:SetSize(view:GetScrollChild():GetWidth(), frozenHeight)

    local rows = self.frozenRows
    for i = 1, frozenCount do
        local row = rows[i]
        if not row then
            row = view:CreateItemButton(strip)
            row:ClearAllPoints()
            row:SetPoint('TOPLEFT', strip, 'TOPLEFT', 0, -(i - 1) * step)
            row:SetPoint('TOPRIGHT', strip, 'TOPRIGHT', 0, -(i - 1) * step)
            rows[i] = row

            -- 跟内胆造行同一个路子：造完发OnItemCreated，DataGridView靠它把各列格子建出来。
            -- 不发的话行上只有背景，列文字和图标一个都没有（固定队伍看着就是空行）。
            self.created = (self.created or 0) + 1
            view:Fire('OnItemCreated', row, self.created)

            -- 置顶行不能选中（左键会先切换选中色，点到置顶行就留一条黄条）。
            -- 但原脚本不能丢：屏蔽快捷键的钩子挂在它上面（BlockList包了OnClick），丢了快捷键就没反应。
            -- 所以照常走原脚本，走完再把选中色和悬停高亮清掉；行本身设成不可选中，点它不会改选中项。
            local origClick = row:GetScript('OnClick')
            row:SetSelectable(false)
            row:SetScript('OnClick', function(btn, button, ...)
                origClick(btn, button, ...)
                if button == 'LeftButton' then
                    btn:SetChecked(false)
                    if btn.GetHighlightTexture and btn:GetHighlightTexture() then
                        btn:GetHighlightTexture():Hide()
                    end
                    btn:UnlockHighlight()
                end
            end)
        end
        row:SetHeight(extent)
        row:SetID(i)
        row:SetChecked(view:IsSelected(i))
        row:Show()
        row:FireFormat()
    end
    for i = frozenCount + 1, #rows do
        rows[i]:Hide()
    end
    -- 门面上记一份：GetShownCount/GetButton都只认滚动行，全冻结时“无结果”遮罩要靠这俩找最后一行。
    view.frozenItemCount = frozenCount
    view.frozenItemButtons = rows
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
    self.frozenHeight = nil
    self.dividerIndex = 0
    if self.strip then
        self.strip:Hide()
    end
    if self.frozenRows then
        for i = 1, #self.frozenRows do
            self.frozenRows[i]:Hide()
        end
    end
    -- 回收以后没人维护冻结行了：滚动条和遮罩别再读上一轮的数。
    view.frozenCountProvider = nil
    view.frozenItemCount = 0
    view.frozenItemButtons = nil
end
