
local WIDGET, VERSION = 'DataGridView', 2

local GUI = LibStub('NetEaseGUI-2.0')
local DataGridView = GUI:NewClass(WIDGET, GUI:GetClass('ListView'), VERSION)
if not DataGridView then
    return
end

function DataGridView:Constructor()
    self.sortButtons = {}
    self.sortCache = setmetatable({}, {
        __mode = 'k',
        __index = function(o, k)
            local value = self:MakeSortValue(k)
            o[k] = value
            return value
        end,
    })
    -- 排序键的版本号：条目自己报了版本号且没变，这次排序就不用重算它的键。
    self.sortRevCache = setmetatable({}, {__mode = 'k'})
    -- 置顶档，跟排序键同一个版本号失效，见MakeSortPin。
    self.sortPinCache = setmetatable({}, {__mode = 'k'})
    self:SetCallback('OnItemCreated', self.OnItemCreated)
    self:SetCallback('OnItemFormatted', self.OnItemFormatted)
end

function DataGridView:InvalidateSortKeys()
    wipe(self.sortCache)
    wipe(self.sortRevCache)
    wipe(self.sortPinCache)
end

-- 置顶档：条目实现了GetSortPin就按它分块，数小的块排在上面；没实现的、返回的不是数字的一律当1。
-- 分块不进排序键：sortDesc会把整个键反转，写进键里的话一降序钉住的就翻到最底下去了。
function DataGridView:MakeSortPin(object)
    local getter = type(object) == 'table' and object.GetSortPin
    local pin = getter and getter(object)
    return type(pin) == 'number' and pin or 1
end

function DataGridView:MakeSortValue(object)
    local value, base
    if type(object) == 'table' and object.BaseSortHandler then
        base = object:BaseSortHandler()
    end
    if self.sortHandler then
        value = self.sortHandler(object)
    end
    if not base then
        return value
    else
        if type(value) == 'number' then
            if value < 0 then
                return format('%044.4f', value) .. base
            else
                return format('%045.4f', value) .. base
            end
        else
            value = strsub(tostring(value), 1, 50)
            -- 主排序值用空格补到定宽，再接第二排序键兜底。
            return value .. strrep(' ', 50 - #value) .. base
        end
    end
end

function DataGridView:OnItemCreated(button)
    local x = 0
    for i, v in ipairs(self.sortButtons) do
        local Grid
        if v.class then
            Grid = v.class:New(button)
        else
            Grid = GUI:GetClass('DataGridViewGridItem'):New(button, v.style)
        end

        Grid:EnableMouse(v.enableMouse)
        Grid:SetPoint('TOPLEFT', x, 0)
        Grid:SetPoint('BOTTOMLEFT', x, 0)
        Grid:SetFrameLevel(button:GetFrameLevel()+1)
        Grid.key = v.key

        if i == #self.sortButtons then
            Grid:SetPoint('TOPRIGHT')
        else
            Grid:SetWidth(v.width)
        end
        x = v.width + x - 1

        button[v.key] = Grid

        self:Fire('OnGridCreated', Grid, v.key)
    end
end

function DataGridView:OnItemFormatted(button, data)
    for i, v in ipairs(self.sortButtons) do
        local grid = button[v.key]
        if grid and data then
            if v.showHandler then
                local text, r, g, b, icon, left, right, top, bottom, width, height = v.showHandler(data)

                grid:SetText(text)
                grid:GetFontString():SetTextColor(r or 1, g or 1, b or 1)
                grid:SetIcon(icon, left, right, top, bottom, width, height)
            end
            if v.textHandler then
                local text, r, g, b = v.textHandler(data)
                grid:SetText(text)
                grid:GetFontString():SetTextColor(r or 1, g or 1, b or 1)
            end
            if v.iconHandler then
                grid:SetIcon(v.iconHandler(data))
            end
            if  v.formatHandler then
                v.formatHandler(grid, data)
            end
        end
    end
end

function DataGridView:SetHeaderPoint(...)
    if not self.sortButtons[1] then
        error('message', 2)
    end
    self.sortButtons[1]:SetPoint(...)
end

-- headerStyle只管表头字的对齐（SortButton:SetTextAlign），数据格的对齐仍由style管，两边互不影响。
-- 列定义里的headerStyle优先，没写就用InitHeader第二个参数给的整张表默认值。
function DataGridView:AddHeader(args, headerStyle)
    -- if type(key) ~= 'string' then
    --     error(([[bad argument #1 to 'AddHeader' (string expected, got %s)]]):format(type(key)), 2)
    -- end
    -- if type(text) ~= 'string' then
    --     error(([[bad argument #2 to 'AddHeader' (string expected, got %s)]]):format(type(text)), 2)
    -- end
    -- if type(width) ~= 'number' then
    --     error(([[bad argument #3 to 'AddHeader' (number expected, got %s)]]):format(type(width)), 2)
    -- end
    -- if not (type(showHandler) == 'function' or type(showHandler) == 'nil') then
    --     error(([[bad argument #5 to 'AddHeader' (function/nil expected, got %s)]]):format(type(showHandler)), 2)
    -- end
    -- if not (type(formatHandler) == 'function' or type(formatHandler) == 'nil') then
    --     error(([[bad argument #6 to 'AddHeader' (function/nil expected, got %s)]]):format(type(formatHandler)), 2)
    -- end
    -- if not (type(textHandler) == 'function' or type(textHandler) == 'nil') then
    --     error(([[bad argument #6 to 'AddHeader' (function/nil expected, got %s)]]):format(type(textHandler)), 2)
    -- end
    -- if not (type(iconHandler) == 'function' or type(iconHandler) == 'nil') then
    --     error(([[bad argument #6 to 'AddHeader' (function/nil expected, got %s)]]):format(type(iconHandler)), 2)
    -- end
    -- if not (type(atlasHandler) == 'function' or type(atlasHandler) == 'nil') then
    --     error(([[bad argument #6 to 'AddHeader' (function/nil expected, got %s)]]):format(type(atlasHandler)), 2)
    -- end
    
    local Button = GUI:GetClass('SortButton'):New(self)
    Button:SetSize(args.width, 19)
    Button:SetText(args.text)
    Button.key = args.key
    Button.width = args.width
    Button.style = args.style
    Button.class = args.class
    Button.enableMouse = args.enableMouse
    Button.sortHandler = args.sortHandler
    Button.showHandler = args.showHandler
    Button.formatHandler = args.formatHandler
    Button.textHandler = args.textHandler
    Button.iconHandler = args.iconHandler
    local align = args.headerStyle or headerStyle
    if align then
        Button:SetTextAlign(align)
    end

    if #self.sortButtons > 0 then
        Button:SetPoint('LEFT', self.sortButtons[#self.sortButtons], 'RIGHT', -1, 0)
    end
    tinsert(self.sortButtons, Button)
end

function DataGridView:InitHeader(data, headerStyle)
    for i, v in ipairs(data) do
        self:AddHeader(v, headerStyle)
    end
end

function DataGridView:SetSortHandler(sortHandler, desc)
    if sortHandler ~= self.sortHandler then
        self.sortDesc = desc
        self:InvalidateSortKeys()
    else
        self.sortDesc = not self.sortDesc
    end
    self.sortHandler = sortHandler
    self:Refresh()
end

function DataGridView:GetSortHandler()
    return self.sortHandler
end

function DataGridView:GetSortDesc()
    return self.sortDesc
end

-- 令牌判断要放在最前面：Sort()是原地改LfgService.activityList的，要是先排序再判令牌，
-- 令牌没变时会短路掉后面的重画，数据重排了行却没重画，行的ID就指到别的队伍去了。
function DataGridView:Update()
    if self.GetChangeToken then
        local token = self:GetChangeToken()
        if token ~= nil and token == self.lastChangeToken then
            self.updateSkips = (self.updateSkips or 0) + 1
            return
        end
        -- 真正的记账交给ListView:Update（它会再取一次令牌，结果一样）。
    end
    for i, button in ipairs(self.sortButtons) do
        if button.sortHandler and button.sortHandler == self.sortHandler then
            button:SetArrowStyle(self.sortDesc and 'UP' or 'DOWN')
        else
            button:SetArrowStyle('NONE')
        end
    end
    self:Sort()
    self:SuperCall('Update')
end

function DataGridView:Sort()
    if not self.sortHandler then
        return
    end

    local itemList = self:GetItemList()
    if type(itemList) ~= 'table' then
        return
    end

    -- 重算排序键和置顶档：报了版本号且没变的条目跳过，没版本号的照旧每次都算。
    local cache, revCache, pins = self.sortCache, self.sortRevCache, self.sortPinCache
    local firstPin, mixed
    for i = 1, #itemList do
        local item = itemList[i]
        local getter = type(item) == 'table' and item.GetRevision
        local revision = getter and getter(item)
        if revision then
            if revCache[item] ~= revision then
                revCache[item] = revision
                cache[item] = self:MakeSortValue(item)
                pins[item] = self:MakeSortPin(item)
            end
        else
            cache[item] = self:MakeSortValue(item)
            pins[item] = self:MakeSortPin(item)
        end
        local pin = pins[item]
        if firstPin == nil then
            firstPin = pin
        elseif pin ~= firstPin then
            mixed = true
        end
    end

    -- 大家同一档（没有钉住的，或者列表根本不报置顶）就照原来那样排，一点不变。
    -- 有不同档时先比档（永远小的在上），同档再按当前列和升降序比。
    if mixed then
        local desc = self.sortDesc
        sort(itemList, function(a, b)
            local pa, pb = pins[a], pins[b]
            if pa ~= pb then
                return pa < pb
            end
            if desc then
                return cache[a] > cache[b]
            end
            return cache[a] < cache[b]
        end)
    elseif self.sortDesc then
        sort(itemList, function(a, b)
            return cache[a] > cache[b]
        end)
    else
        sort(itemList, function(a, b)
            return cache[a] < cache[b]
        end)
    end
end

function DataGridView:SetItemList(itemList)
    self:SuperCall('SetItemList', itemList)
    self:InvalidateSortKeys()
    self:Refresh()
end
