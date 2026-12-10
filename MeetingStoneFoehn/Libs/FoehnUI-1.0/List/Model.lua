-- 列表的数据这一半：数据源、过滤、排序、选中、变化令牌。不碰任何frame，摆行归Engine。
-- 热路径（每次刷新都跑的过滤和排序）不新建表、不拼字符串、不现做闭包：缓冲表在InitModel里一次建好，
-- 比较器是文件级函数，排序前把这一轮要比的东西放进文件级变量里。
local UI = LibStub('FoehnUI-1.0')
local Model = UI:NewMixin('ListModel')
local type, tostring, select, error, wipe, sort, format =
      type, tostring, select, error, wipe, table.sort, string.format
-- 过滤参数最多4个（业务最多传3个），存在固定字段里，不每次打包成表。
local MAX_FILTER_ARGS = 4

local function NewWeakKeyTable()
    return setmetatable({}, { __mode = 'k' })
end

function Model:InitModel()
    self.filterBuffer = {}
    self.filterBufferCount = 0
    -- 排序键分两列存：primary是当前列排序函数的返回值，secondary是条目自己的BaseSortHandler（第二排序键）。
    -- 不拼成一个串：比的时候先比primary，相等再比secondary，顺序跟拼串一样，但一个字节都不用新建。
    self.sortPrimary = NewWeakKeyTable()
    self.sortSecondary = NewWeakKeyTable()
    self.sortPin = NewWeakKeyTable()
    self.sortRevision = NewWeakKeyTable()
    self.selectMode = 'NONE'
    self.updateRuns, self.updateSkips = 0, 0
end

-- 数据源
function Model:SetItemList(list)
    self.itemList = list
    self:InvalidateSortKeys()
    self:Refresh()
end

function Model:GetItemList()
    return self.itemList
end

-- 有过滤结果时只查过滤结果：下标越界（数据变短、选中项还没清）时宁可给nil，也不拿原表里本该被过滤掉的那条。
function Model:GetItem(index)
    local filtered = self.filterList

    if filtered then
        return filtered[index]
    end

    local list = self.itemList

    return list and list[index]
end

function Model:GetItemCount()
    local filtered = self.filterList

    if filtered then
        return #filtered
    end

    local list = self.itemList

    return list and #list or 0
end

-- 清的是调用方的表本身（跟旧库一样）。
function Model:Clear()
    local list = self.itemList

    if not list then
        return
    end

    wipe(list)
    self:Refresh()
end

-- 过滤：单槽，结果不缓存（过滤器读的开关很多是直接写存档再Refresh的，没有可靠的失效点）
function Model:RegisterFilter(fn)

    if type(fn) == 'function' then
        self.filter = fn
    end
end

function Model:UnregisterFilter()
    self.filter = nil
end

-- 单槽，要叠加的调用方先取出原来那个，自己串起来。
function Model:GetFilter()
    return self.filter
end

function Model:SetFilterText(text, ...)

    if not text or text == '' or text == _G.SEARCH then
        text = nil
    end

    local count = select('#', ...)

    if count > MAX_FILTER_ARGS then
        error(('FoehnUI: SetFilterText takes at most %d extra arguments'):format(MAX_FILTER_ARGS), 2)
    end

    self.filterText = text
    self.filterArgCount = count
    self.filterArg1, self.filterArg2, self.filterArg3, self.filterArg4 = ...
    self:UpdateFilter()
    self:Refresh()
end

function Model:GetFilterText()
    return self.filterText
end

function Model:GetFilterArgs()
    local count = self.filterArgCount

    if not count or count == 0 then
        return
    elseif count == 1 then
        return self.filterArg1
    elseif count == 2 then
        return self.filterArg1, self.filterArg2
    elseif count == 3 then
        return self.filterArg1, self.filterArg2, self.filterArg3
    end

    return self.filterArg1, self.filterArg2, self.filterArg3, self.filterArg4
end

function Model:HasFilterArgs()
    return self.filterText or (self.filterArgCount and self.filterArgCount > 0)
end

-- 留着同名空方法：业务改完过滤开关都会调它；结果本来就不缓存，没什么要作废的。
function Model:InvalidateFilter()
end

-- 刷新时通过self:UpdateFilter()调（不直接调本函数），业务可以在实例上包一层（浏览页的过滤轮次）。
function Model:UpdateFilter()
    local filter, list = self.filter, self.itemList

    if not filter or not list or not self:HasFilterArgs() then
        self.filterList = nil

        return
    end

    local out = self.filterBuffer
    local text, argc = self.filterText, self.filterArgCount or 0
    local a1, a2, a3, a4 = self.filterArg1, self.filterArg2, self.filterArg3, self.filterArg4
    local n = 0

    for i = 1, #list do
        local item = list[i]
        local keep
        -- 参数个数照实传，过滤器里的select('#', ...)看到的跟调用方给的一样。
        if argc == 0 then
            keep = filter(item, text)
        elseif argc == 1 then
            keep = filter(item, text, a1)
        elseif argc == 2 then
            keep = filter(item, text, a1, a2)
        elseif argc == 3 then
            keep = filter(item, text, a1, a2, a3)
        else
            keep = filter(item, text, a1, a2, a3, a4)
        end

        if keep then
            n = n + 1
            out[n] = item
        end
    end

    for i = n + 1, self.filterBufferCount do
        out[i] = nil
    end

    self.filterBufferCount = n
    self.filterList = out
end

-- 排序：原地排调用方的表（浏览页排的就是LfgService的活动表本体）
-- 比较器要读的东西，排序前填好、排完清掉。排序不会重入（比较器里不调业务代码），所以文件级变量够用。
local cmpPrimary, cmpSecondary, cmpPin
-- 第二键只有一边有时，没有的那边算小：跟旧库拼串排序一致（没有第二键时旧库的键是有第二键那边的前缀，前缀小），
-- 也保证比较器是严格弱序（之前两边算“相等”，等价关系不传递，table.sort排出来的顺序不确定）。
local function LessThan(pa, pb, sa, sb)

    if pa ~= pb then
        return pa < pb
    end

    if sa == sb then
        return false
    end

    if sa == nil then
        return true
    end

    if sb == nil then
        return false
    end

    return sa < sb
end

local function CompareAsc(a, b)
    return LessThan(cmpPrimary[a], cmpPrimary[b], cmpSecondary[a], cmpSecondary[b])
end

local function CompareDesc(a, b)
    return LessThan(cmpPrimary[b], cmpPrimary[a], cmpSecondary[b], cmpSecondary[a])
end

-- 置顶档不进排序键：小的档永远在上，同档再按当前列和升降序。降序时不会把钉住的翻到底下。
local function ComparePinnedAsc(a, b)
    local pa, pb = cmpPin[a], cmpPin[b]

    if pa ~= pb then
        return pa < pb
    end

    return CompareAsc(a, b)
end

local function ComparePinnedDesc(a, b)
    local pa, pb = cmpPin[a], cmpPin[b]

    if pa ~= pb then
        return pa < pb
    end

    return CompareDesc(a, b)
end

local function ReadPin(item)
    local getter = type(item) == 'table' and item.GetSortPin
    local pin = getter and getter(item)

    return type(pin) == 'number' and pin or 1
end

-- 排序函数给的是数就按数比，是串就按串比；nil按'nil'这个串算（跟旧库把值tostring后再比一致）。
local function NormalizePrimary(value)

    if type(value) == 'number' or type(value) == 'string' then
        return value
    end

    return tostring(value)
end

function Model:SetSortHandler(handler, desc)

    if handler ~= self.sortHandler then
        self.sortDesc = desc
        self:InvalidateSortKeys()
    else
        self.sortDesc = not self.sortDesc
    end

    self.sortHandler = handler
    self:Refresh()
end

function Model:GetSortHandler()
    return self.sortHandler
end

function Model:GetSortDesc()
    return self.sortDesc
end

function Model:InvalidateSortKeys()
    wipe(self.sortPrimary)
    wipe(self.sortSecondary)
    wipe(self.sortPin)
    wipe(self.sortRevision)
end

function Model:Sort()
    local handler = self.sortHandler
    local list = self.itemList

    if not handler or type(list) ~= 'table' then
        return
    end

    local primary, secondary, pins, revisions = self.sortPrimary, self.sortSecondary, self.sortPin, self.sortRevision
    local firstPin, pinsDiffer
    local numbers, strings = false, false

    for i = 1, #list do
        local item = list[i]
        local isTable = type(item) == 'table'
        local getRevision = isTable and item.GetRevision
        local revision = getRevision and getRevision(item)
        -- 条目报了版本号且没变就沿用上次的键；没报版本号的每次都重算。
        if not revision or revisions[item] ~= revision then
            if revision then
                revisions[item] = revision
            end

            primary[item] = NormalizePrimary(handler(item))
            local base = isTable and item.BaseSortHandler
            secondary[item] = base and base(item) or nil
            pins[item] = ReadPin(item)
        end

        local key = primary[item]

        if type(key) == 'number' then
            numbers = true
        else
            strings = true
        end

        local pin = pins[item]

        if firstPin == nil then
            firstPin = pin
        elseif pin ~= firstPin then
            pinsDiffer = true
        end
    end

    -- 同一列有的给数有的给串时，数换成定宽串再一起按串比（跟旧库的拼串排序结果一致）。业务的列都不会这样，只是兜底。
    if numbers and strings then
        for i = 1, #list do
            local item = list[i]
            local key = primary[item]

            if type(key) == 'number' then
                primary[item] = format(key < 0 and '%044.4f' or '%045.4f', key)
                revisions[item] = nil
            end
        end
    end

    cmpPrimary, cmpSecondary, cmpPin = primary, secondary, pins
    local desc = self.sortDesc

    if pinsDiffer then
        sort(list, desc and ComparePinnedDesc or ComparePinnedAsc)
    else
        sort(list, desc and CompareDesc or CompareAsc)
    end

    cmpPrimary, cmpSecondary, cmpPin = nil, nil, nil
end

-- 选中：NONE（默认，全是空操作）和RADIO（单选）。方法在类上，不拷到实例上，实例上挂的钩子不会被冲掉。
function Model:SetSelectMode(mode)
    mode = type(mode) == 'string' and mode:upper() or mode

    if mode ~= 'NONE' and mode ~= 'RADIO' then
        error(('FoehnUI: select mode "%s" is not supported (NONE or RADIO)'):format(tostring(mode)), 2)
    end

    self.selectMode = mode
    self.selected = nil
end

function Model:GetSelectMode()
    return self.selectMode
end

function Model:SetSelected(index)

    if self.selectMode ~= 'RADIO' then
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

function Model:GetSelected()

    if self.selectMode == 'RADIO' then
        return self.selected
    end
end

function Model:IsSelected(index)

    if self.selectMode == 'RADIO' then
        return self.selected == index
    end
end

function Model:GetSelectedItem()

    if self.selectMode == 'RADIO' and self.selected then
        return self:GetItem(self.selected)
    end
end

function Model:SetSelectedItem(item)

    if self.selectMode ~= 'RADIO' then
        return
    end

    for i = 1, self:GetItemCount() do
        if self:GetItem(i) == item then
            self:SetSelected(i)

            return
        end
    end

    self:SetSelected(nil)
end

-- 排序、过滤让选中的条目换了下标：摆行之前把下标对上，摆行时SetChecked直接画对行。
-- 通知照发（跟SetSelected一样），但不Refresh：这一轮刷新本来就在跑。找不到就不动，留给刷新后的那一步清掉。
function Model:RelocateSelection()
    local item = self.selectedItem

    if self.selectMode ~= 'RADIO' or not item then
        return
    end

    if self:GetItem(self.selected) == item then
        return
    end

    for i = 1, self:GetItemCount() do
        if self:GetItem(i) == item then
            self.selected = i
            self:Fire('OnSelectChanged', i, item)

            return
        end
    end
end

-- 每轮刷新完：选中的条目还在就留着，不在了就清掉（走SetSelected，业务挂在它上面的钩子照样收到）。
function Model:ReselectAfterRefresh()

    if self.selectMode == 'RADIO' and self.selectedItem then
        self:SetSelectedItem(self.selectedItem)
    end
end

-- 变化令牌：令牌没变就整轮不跑。Refresh()会把记下的令牌作废，所以强制刷新拦不住。
function Model:SetChangeTokenFunc(fn)
    self.changeTokenFunc = fn
    self.lastChangeToken = nil
end

function Model:GetChangeToken()
    local fn = self.changeTokenFunc

    if type(fn) == 'function' then
        return fn(self)
    end

    return self:GetItemCount()
end

-- 上一轮真跑时记下的令牌。业务想自己先判一下"要不要Refresh"时读它，别读字段。
function Model:GetLastChangeToken()
    return self.lastChangeToken
end

function Model:GetUpdateStats()
    return self.updateRuns, self.updateSkips
end

-- 回调是单槽的（FoehnClass的SetCallback一个名字只存一个函数）。要叠加的调用方先取出原来那个，自己串起来。
function Model:GetCallback(name)
    local events = self.events

    return events and events[name]
end
