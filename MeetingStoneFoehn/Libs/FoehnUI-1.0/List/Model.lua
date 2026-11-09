local UI = LibStub('FoehnUI-1.0')
local Model = UI:NewMixin('ListModel')

local type, tostring, select, error, wipe, sort, format =
      type, tostring, select, error, wipe, table.sort, string.format

local MAX_FILTER_ARGS = 4

local function NewWeakKeyTable()
    return setmetatable({}, { __mode = 'k' })
end

function Model:InitModel()
    self.filterBuffer = {}
    self.filterBufferCount = 0
    self.sortPrimary = NewWeakKeyTable()
    self.sortSecondary = NewWeakKeyTable()
    self.sortPin = NewWeakKeyTable()
    self.sortRevision = NewWeakKeyTable()
    self.selectMode = 'NONE'
    self.updateRuns, self.updateSkips = 0, 0
end

function Model:SetItemList(list)
    self.itemList = list
    self:InvalidateSortKeys()
    self:Refresh()
end

function Model:GetItemList()
    return self.itemList
end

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

function Model:Clear()
    local list = self.itemList
    if not list then
        return
    end
    wipe(list)
    self:Refresh()
end

function Model:RegisterFilter(fn)
    if type(fn) == 'function' then
        self.filter = fn
    end
end

function Model:UnregisterFilter()
    self.filter = nil
end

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

function Model:InvalidateFilter()
end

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

local cmpPrimary, cmpSecondary, cmpPin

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

function Model:ReselectAfterRefresh()
    if self.selectMode == 'RADIO' and self.selectedItem then
        self:SetSelectedItem(self.selectedItem)
    end
end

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

function Model:GetLastChangeToken()
    return self.lastChangeToken
end

function Model:GetUpdateStats()
    return self.updateRuns, self.updateSkips
end

function Model:GetCallback(name)
    local events = self.events
    return events and events[name]
end
