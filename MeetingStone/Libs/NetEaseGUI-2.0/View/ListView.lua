
local WIDGET, VERSION = 'ListView', 4

local GUI = LibStub('NetEaseGUI-2.0')
local ListView = GUI:NewClass(WIDGET, 'ScrollFrame', VERSION, 'Refresh', 'View', 'Scroll', 'Select', 'Filter')
if not ListView then
    return
end

local floor, max, min = math.floor, math.max, math.min

-- 引擎id对应的LibStub库名。LibStub认大小写，所以逐个写出来，别靠拼字符串。
local ENGINE_LIBS = {
    slots = 'NetEaseGUI-2.0.Engine.Slots',
    scrollbox = 'NetEaseGUI-2.0.Engine.ScrollBox',
}

-- 默认引擎。'slots'是网易的固定槽位换标签，'scrollbox'是暴雪原生回收（见View\Engine\），没显式指定的列表都用它。
-- 引擎报错时会自动退到另一个（见CallEngine）。
ListView.defaultEngine = 'scrollbox'

-- 活着的列表（弱引用），给全局换引擎和排查用。
ListView.instances = setmetatable({}, {__mode = 'k'})

-- 只在这两个引擎之间换，引擎报错时的退路也照这个走。
local FALLBACK = {slots = 'scrollbox', scrollbox = 'slots'}

-- 类方法：改默认引擎，并且把已经建出来的列表也切过去。
function ListView:SetDefaultEngine(name)
    ListView.defaultEngine = name
    local n = 0
    for view in pairs(ListView.instances) do
        if view.engineName ~= name then
            view:SetEngine(name)
            n = n + 1
        end
    end
    return n
end

-- 引擎里报错不许把界面带崩：打印原因，当场退回另一个引擎，同一次调用只退一次。两个引擎都走这里。
function ListView:CallEngine(method, ...)
    local engine = self.engine
    if not engine then
        return
    end
    local ok, a, b, c = pcall(engine[method], engine, ...)
    if ok then
        return a, b, c
    end
    return self:EngineFailed(method, a)
end

function ListView:EngineFailed(method, err)
    local to = FALLBACK[self.engineName]
    print(('|cffff5555集合石: 列表引擎 %s 在 %s 里报错, 已切回 %s|r %s')
        :format(tostring(self.engineName), tostring(method), tostring(to), tostring(err)))
    if not to or self.fallbackBusy then
        return
    end

    self.fallbackBusy = true
    self.engine, self.engineName = nil, nil
    wipe(self.buttons)
    self:SetEngine(to, true)
    local a, b, c = self:CallEngine(method)
    self.fallbackBusy = nil
    return a, b, c
end

function ListView:Constructor()
    self.buttons = {}
    self:SetScrollChild(CreateFrame('Frame', nil, self))

    self:SetScript('OnSizeChanged', self.OnSizeChanged)
    self:SetScript('OnScrollRangeChanged', self.Refresh)
    self:SetScript('OnShow', self.Refresh)

    self:SetSelectMode('NONE')

    self:SetEngine(ListView.defaultEngine, true)
    ListView.instances[self] = true
end

-- 换引擎。怎么摆行全归引擎管，门面自己的东西（数据、过滤、选中、排序、滚动条）一概不动。
-- silent是构造期用的：那会儿还没数据，不该触发刷新。
function ListView:SetEngine(name, silent)
    name = name or ListView.defaultEngine
    if self.engine and self.engineName == name then
        return self.engine
    end

    local libname = ENGINE_LIBS[name]
    local engine = libname and LibStub(libname, true)
    if not engine then
        error(('没有这个列表引擎: %s (引擎文件要先加进 NetEaseGUI-2.0.xml, 并在 ENGINE_LIBS 里挂上库名)'):format(tostring(name)), 2)
    end

    if self.engine then
        self.engine:Recycle()
        self.engine:Detach()
        wipe(self.buttons)
    end

    self.engineName = name
    self.engine = engine:New(self)
    self:CallEngine('Attach')

    if not silent then
        self:Refresh()
    end
    return self.engine
end

function ListView:GetEngine()
    return self.engine
end

function ListView:GetEngineName()
    return self.engineName
end

function ListView:OnSizeChanged()
    self:CallEngine('Invalidate')
    self:UpdateLayout()
    self:Refresh()
end

-- 变了才刷：列表每150毫秒被无条件刷一轮，绝大多数轮次里数据、过滤、选中都没变，不拦的话整条链白跑，
-- 是插件最大的一块开销（约1MB/秒的垃圾，每秒诱发一次10~30毫秒的GC停顿）。令牌由数据层给（LfgService:BumpListVersion），
-- 面板可以覆写GetChangeToken把自己的开关也算进去；想强制刷一次就调Refresh()，它会把令牌作废。
function ListView:GetChangeToken()
    if type(self.changeTokenFunc) == 'function' then
        return self.changeTokenFunc(self)
    end
    return self:GetItemCount()
end

function ListView:SetChangeTokenFunc(fn)
    self.changeTokenFunc = fn
    self.lastChangeToken = nil
end

function ListView:GetUpdateStats()
    return self.updateRuns or 0, self.updateSkips or 0
end

function ListView:Update()
    local token = self:GetChangeToken()
    if token ~= nil and token == self.lastChangeToken then
        self.updateSkips = (self.updateSkips or 0) + 1
        return
    end
    self.lastChangeToken = token
    self.updateRuns = (self.updateRuns or 0) + 1

    self:UpdateFilter()
    -- 过滤和数据重排会让选中的队伍换位置，摆行前先把选中下标对上，SetChecked就直接画对地方（见Select.lua）。
    -- 先判一下：没设过选择模式的视图不一定混入了Select的方法。
    if type(self._Select_Relocate) == 'function' then
        self:_Select_Relocate()
    end
    self:UpdateScrollBar()
    self:UpdateItems()
    self:UpdateScrollRange()
end

function ListView:UpdateScrollRange()
    local range = self:GetVerticalScrollRange()
    self:SetVerticalScroll(0)
    if self:GetReverse() then
        self:SetVerticalScroll(self:AtTop() and -range or 0)
    else
        self:SetVerticalScroll(self:AtBottom() and range or 0)
    end
end

function ListView:UpdateLayout()
    local child = self:GetScrollChild()
    local width, height = self:GetSize()

    child:ClearAllPoints()
    child:SetPoint('TOPLEFT')
    child:SetSize(width - self:GetScrollBarFixedWidth(), height)
end

-- 摆行归引擎管，摆完self.buttons就是当前可见的那几行（皮肤和GetShownCount都读它）。
function ListView:UpdateItems()
    return self:CallEngine('ApplyRows')
end

function ListView:UpdateItemPosition(i)
    self:CallEngine('PositionRow', i)
end

-- 只负责建出来、藏好、认主人，不进buttons也不定位，谁用谁负责。
-- ScrollBox引擎的行是内胆回收复用的，每次绑定都要重新认一遍主人。
function ListView:CreateItemButton(parent)
    parent = parent or self:GetScrollChild()

    local itemClass = self:GetItemClass()
    local itemNew = itemClass.Create or itemClass.New
    local row = itemNew(itemClass, parent, self.highlightWithoutChecked)

    row:Hide()
    row:SetOwner(self)
    row:SetFrameLevel(parent:GetFrameLevel() + 1)
    return row
end

-- 只设标志再刷新：刷新本来就会让引擎按新方向把可见行重摆一遍。
-- 别单独做只挪行不重画的入口，那样会少更新一次滚动条范围，反而容易出错。
function ListView:SetReverse(reverse)
    self.reverse = reverse
    self:Refresh()
end

function ListView:GetReverse()
    return self.reverse
end

function ListView:GetMaxCount()
    return self:CallEngine('GetCapacity')
end

function ListView:Clear()
    local list = self:GetItemList()
    if not list then
        return
    end
    wipe(list)

    self:Refresh()
end

-- 行跟着数据走（滚动时只有新进视野的行需要重画）。只有槽位引擎认这个开关，ScrollBox引擎天生就这样。
-- 只支持没设groupHandle、singularAdapter的列表，带分组的还要处理组边界，先不掺和。
function ListView:SetItemBoundRows(flag)
    if flag and (self:GetGroupHandle() or self:GetSingularAdapter()) then
        return
    end
    self.itemBoundRows = flag or nil
end

function ListView:IsItemBoundRows()
    return self.itemBoundRows
end

-- 置顶冻结行：predicate返回true的、排在列表最前面的那几行，永远画在列表区顶部，滚动时不跟着走。
-- 目前只有scrollbox引擎认这个开关（slots引擎不读），别的列表不调就完全没影响。
function ListView:SetFrozenItemPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.frozenPredicate then
        self.frozenPredicate = predicate
        self:Refresh()
    end
end

-- 冻结行的数量和按钮：门面自己的buttons只有滚动行，全冻结时靠这两个找最后一行（“无结果”遮罩定位用）。
-- 数量优先问引擎：滚动条在摆行之前就要用它，读上一轮写下的字段会差一拍。
function ListView:GetFrozenItemCount()
    local provider = self.frozenCountProvider
    if provider then
        return provider()
    end
    return self.frozenItemCount or 0
end

function ListView:GetFrozenItemButton(index)
    local rows = self.frozenItemButtons
    return rows and rows[index]
end

-- 滚动分割线：predicate返回true、排在列表最前面的那几行照常跟着列表滚（不冻结），
-- 只在这块和其余行之间画一条跟冻结条一样的线。置顶悬浮关掉时用，跟冻结互斥；目前只有scrollbox引擎认。
function ListView:SetScrollDividerPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.scrollDividerPredicate then
        self.scrollDividerPredicate = predicate
        self:Refresh()
    end
end
