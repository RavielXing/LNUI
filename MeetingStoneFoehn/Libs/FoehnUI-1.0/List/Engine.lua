-- 列表的摆行这一半：定高行的虚拟化。行池按"屏上最多同时露出几行"建，按环用：
-- 第i个可滚行固定由池里第(i-1)%池大小+1个行来画，行挂在行摞上第i行的位置，滚动时整摞一起挪。
-- 往下滚一行，顶上那行出去、底下进来一行，进来的正好接上出去那行的槽位：只给它挂新位置、画一遍，
-- 还露着的行内容和位置都不用动。
-- 两条路：
--   数据刷新（Refresh）：推迟到下一帧，判令牌→排序→过滤→对选中→量尺寸和滚动范围→摆行；
--   滚动（滚轮、拖滑块、SetOffset）：推迟到下一帧，只摆行，不排序、不过滤、不重算滚动范围。
-- 两条路都推迟到同一个OnUpdate里跑，同一帧里有数据刷新就只跑数据刷新（它本身也摆行）。
-- 位置按像素算（top：滚动区顶边对着数据第几个像素）。对外仍是行号：offset是"顶上那一整行"，
-- 业务调ScrollToRow/SetOffset、点箭头、滚轮都落在整行上；只有拖滚动条按像素停在哪算哪（pixelTop）。
-- 滚轮、点箭头、点滑槽都不一帧跳到位：drawTop是正在画的位置，每帧往目标挪一截（UI:Glide），这期间只挪行摞、
-- 同步滑块，有行进出才补画进来的那几行。只有拖滑块是跟手的，不然滑块会落在光标后面。
-- 一行换画另一条时，SetID、SetHeight、SetChecked、Show、FireFormat一个都不能省：
-- 行的点击、提示框、双击报名都是拿GetID()去取数据的，省掉一次行号就停在上一条上。
-- 量过数据（数据刷新、改尺寸）以后所有露着的行都重画，跟以前一样；分组列表有行进出时，
-- ApplyGroups照旧把整屏的行重发分组、重画（组首组尾跟着这一屏变）。
local UI = LibStub('FoehnUI-1.0')
local Engine = UI:NewMixin('ListEngine')

local floor = math.floor
local type, error = type, error

-- 冻结条底部那条线、滚动分割线的高度和颜色（同一种线）。
local DIVIDER_HEIGHT = 2
local DIVIDER_R, DIVIDER_G, DIVIDER_B, DIVIDER_A = 1, 0.82, 0, 0.45
-- 冻结条的不透明底色：把置顶块从滚动区里衬出来。
local STRIP_R, STRIP_G, STRIP_B, STRIP_A = 0.03, 0.03, 0.05, 1
-- 滚动条在列表右边，上下各让出箭头的高度。
local SCROLLBAR_INSET = 16
-- 冻结条压在滚动区上面几层。
local STRIP_LEVEL_GAP = 5

local function Round(v)
    return floor(v + 0.5)
end

-- 框架脚本（文件级函数，不现做闭包）
-- 唯一的每帧回调：挂上就跑一次，进来先摘掉。跑的过程中有人再Refresh，会重新挂上，下一帧再跑。
-- 三种活由重到轻：数据刷新包含重量，重量包含摆行，同一帧只跑最重的那一种。
local TargetTop

local function OnFrame(self, elapsed)
    local gliding = self.drawTop
    if gliding then
        local top, done = UI:Glide(gliding, TargetTop(self), elapsed)
        self.drawTop = not done and top or nil
        if self.ScrollBar then
            self.ScrollBar:SyncValue(Round(top))
        end
    end
    if not self.drawTop then
        self:SetScript('OnUpdate', nil)
    end
    local serial = self.layoutSerial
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
    if gliding and serial == self.layoutSerial then
        self:LayoutRows()
    end
    if gliding and not self.drawTop then
        self:FinishGlide()
    end
end

-- 滑行停下：途中鼠标下那一行没建提示框，这里补一次（U-1 c）。
-- 冻结条的行也要补：它们不随滑行动，但Row:OnEnter/FireFormat按同一个drawTop压住了提示框。
local function FireEnteredRows(rows)
    for i = 1, #rows do
        local row = rows[i]
        if row.isEntered and row:IsVisible() then
            row:FireHandler('OnItemEnter')
        end
    end
end

function Engine:FinishGlide()
    FireEnteredRows(self.rows)
    FireEnteredRows(self.frozenRows)
end

-- 尺寸变了只要重量：数据没变，不用排序、过滤。
local function Remeasure(self)
    self.pendingMeasure = true
    self:SetScript('OnUpdate', OnFrame)
end

-- 玩家拖主窗时每帧都来：只挪几何（列表区宽度、列宽），可见行数和冻结条等松手再量。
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

-- 藏起来时OnUpdate不跑，没滑完的那段别等再打开接着滑：直接到位。
local function OnShow(self)
    self.drawTop = nil
    self:Refresh()
end

-- 目标位置（像素）：拖过滚动条就是拖到的那个像素，否则是offset那一行的上沿；夹在[0, 滚动范围]里。
function TargetTop(self)
    local range = self.scrollRange
    if range <= 0 then
        return 0
    end
    local top = self.pixelTop
    if not top then
        local offset = self.offset
        if offset > self.maxOffset then
            offset = self.maxOffset
        end
        top = (offset - 1) * self.rowStep
    end
    if top > range then
        return range
    elseif top < 0 then
        return 0
    end
    return top
end

-- 像素折回行号：贴底就是最后一档；没贴底取最近的整行，但不报最后一档。
local function RowOfTop(self, top)
    local maxOffset = self.maxOffset
    if top >= self.scrollRange then
        return maxOffset
    end
    local row = 1 + floor(top / self.rowStep + 0.5)
    if row >= maxOffset then
        row = maxOffset - 1
    end
    return row < 1 and 1 or row
end

-- 滚动条的翻页量（像素）：滚动步长那么多行。
local function PageStep(self)
    return self:GetScrollStep() * (self:GetItemHeight() + self:GetItemSpacing())
end

-- 从当前实际停的位置滚（SetOffset给过超出范围的值时，按夹过的位置算，不然要白滚几下才动）。
-- 连着滚时目标一格一格往前加，画面追着最新的目标走，不排队。
-- 往第row行滑过去：从正在画的位置起滑，滑的途中再来一下就接着往新目标滑。
local function GlideToRow(self, row)
    if row < 1 then
        row = 1
    end
    if row == self.offset and not self.pixelTop then
        return
    end
    local from = self.drawTop or self.layoutTop
    self.offset = row
    self.pixelTop = nil
    if TargetTop(self) ~= from then
        self.drawTop = from
    else
        self.pendingScroll = true
    end
    self:SetScript('OnUpdate', OnFrame)
end

local function OnMouseWheel(self, delta)
    local current = self.offset
    if current > self.maxOffset then
        current = self.maxOffset
    end
    GlideToRow(self, Round(current - delta * self:GetScrollStep()))
end

-- 上下箭头：按行步进，跟滚轮一样滑过去（暴雪模板的箭头按滑块值加减，滑块现在是像素，就不用它的了）。
local function OnArrowClick(button)
    local bar = button:GetParent()
    local list = bar.list
    local current = list.offset
    if current > list.maxOffset then
        current = list.maxOffset
    end
    local step = list:GetScrollStep()
    local row = button == bar.ScrollUpButton and current - step or current + step
    if row > list.maxOffset then
        row = list.maxOffset
    end
    GlideToRow(list, row)
    PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
end

-- 冻结行不能选中：先照常走它原来的点击脚本（业务可能在行的构造里包过一层，比如屏蔽快捷键），
-- 走完把左键切出来的勾选色和悬停高亮清掉。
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

-- 初始化
function Engine:InitEngine()
    self.buttons = {}            -- 这一轮露在滚动区里的行，按数据下标排好（不含冻结行）
    self.rows = {}               -- 滚动区的行池，第k个就是第k个槽位
    self.frozenRows = {}         -- 冻结条的行池
    self.frozenClicks = {}       -- 冻结行原来的点击脚本
    self.rowDividers = {}        -- 行 → 分割线纹理（用到才建）
    self.shadow = {}             -- 上一轮滚动区里的数据，判"数据变没变"用
    self.shadowCount = 0
    self.groupIndexOf = {}       -- 滚动区第i条属于第几组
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
    self.scrollRange = 0         -- 能滚多少像素（0=一屏放得下）
    self.pixelTop = nil          -- 拖滚动条停下的像素；nil时按offset对整行
    self.drawTop = nil           -- 滚轮平滑途中正在画的像素；nil=不在滑
    self.layoutTop = 0           -- 上次摆行实际画的像素
    self.layoutFirst = nil       -- 上次摆行顶上那一行
    self.layoutClean = nil       -- 上次摆行之后数据没量过：顶上那一行没换就只挪行摞，换了只补画进来的行
    self.drawnAt = {}            -- 池里第s个行现在画着第几个可滚行（位置、内容都对）；nil=要重画
    self.stackTop = nil          -- 行摞现在挂在第几个像素
    self.layoutSerial = 0
    self.scrollVersion = 0
    self.msScrollCalls, self.msDupScroll = 0, 0

    -- 滚动子体：列表区本体，宽度让出滚动条。搜索中遮罩会把它整个藏掉。
    local content = CreateFrame('Frame', nil, self)
    content:SetPoint('TOPLEFT', self, 'TOPLEFT', 0, 0)
    content:SetClipsChildren(true)
    self.content = content

    -- 滚动区：冻结条下面那一块，裁掉露出去的半行，所以顶上的半行不会叠到冻结条上。
    local area = CreateFrame('Frame', nil, content)
    area:SetClipsChildren(true)
    self.scrollArea = area
    self.scrollAreaTop = nil

    -- 行摞：第i个可滚行挂在它上面(i-1)*行距的位置，滚动时整摞往上挪top个像素。
    local stack = CreateFrame('Frame', nil, area)
    stack:SetHeight(1)
    self.rowStack = stack

    -- 冻结条挂在列表本体上，不挂滚动子体：跟滚动区完全脱钩，永远钉在列表顶部。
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

-- 配置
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

-- 只影响之后新建的行（行在构造时拿走这个值）。
function Engine:SetItemHighlightWithoutChecked(flag)
    self.highlightWithoutChecked = flag or nil
end

function Engine:SetGroupHandle(handle)
    if type(handle) == 'function' then
        self.groupHandle = handle
    end
end

function Engine:GetScrollChild()
    return self.content
end

-- 置顶冻结：列表最前面连续满足判定的那几行画在顶部的冻结条里，不跟着滚。
function Engine:SetFrozenItemPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.frozenPredicate then
        self.frozenPredicate = predicate
        self:Refresh()
    end
end

-- 滚动分割线：最前面连续满足判定的那几行照常滚，只在这块末尾画一条线。开着冻结时不画（冻结条自带一条）。
function Engine:SetScrollDividerPredicate(predicate)
    if type(predicate) ~= 'function' then
        predicate = nil
    end
    if predicate ~= self.scrollDividerPredicate then
        self.scrollDividerPredicate = predicate
        self:Refresh()
    end
end

-- 刷新与滚动
-- 推迟到下一帧，并作废令牌：调Refresh多半是因为发生了令牌看不见的事（选中变了、数据被就地改了）。
-- 推迟还有一个用处：摆行时业务的格子处理器会调SetSelected（它又调Refresh），当场重入就乱了。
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
    -- 走self:，业务可以在实例上包UpdateFilter。
    self:UpdateFilter()
    self:RelocateSelection()
    self:MeasureData()
    self:LayoutRows()
end

function Engine:SetScrollStep(step)
    self.scrollStep = step
    if self.ScrollBar then
        self.ScrollBar:SetScrollStep(PageStep(self))
    end
end

function Engine:GetScrollStep()
    return self.scrollStep or 1
end

-- 滚动条右边的偏移（各页自己定，默认0）：页面要单独挪滑条时用。
function Engine:SetScrollBarRightOffset(offset)
    self.scrollBarRightOffset = offset
    local bar = self.ScrollBar
    if bar then
        bar:SetPoint('TOPRIGHT', self, 'TOPRIGHT', offset, -(self.scrollBarTopInset or SCROLLBAR_INSET))
        bar:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', offset, SCROLLBAR_INSET)
    end
end

-- 滚动条上端让出的高度：默认16，页面可以改（查找队伍页按表头顶对齐）。
function Engine:SetScrollBarTopInset(inset)
    self.scrollBarTopInset = inset
    local bar = self.ScrollBar
    if bar then
        bar:SetPoint('TOPRIGHT', self, 'TOPRIGHT', 0, -inset)
    end
end

-- 第一次需要滚动时才建滚动条；建了以后滚轮归列表。
function Engine:GetScrollBar()
    local bar = self.ScrollBar
    if not bar then
        bar = UI:GetClass('ListScrollBar'):New(self)
        local rightOffset = self.scrollBarRightOffset or 0
        bar:SetPoint('TOPRIGHT', self, 'TOPRIGHT', rightOffset, -(self.scrollBarTopInset or SCROLLBAR_INSET))
        bar:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', rightOffset, SCROLLBAR_INSET)
        bar:SetScrollStep(PageStep(self))
        bar.ScrollUpButton:SetScript('OnClick', OnArrowClick)
        bar.ScrollDownButton:SetScript('OnClick', OnArrowClick)
        self.ScrollBar = bar
        self:EnableMouseWheel(true)
        self:SetScript('OnMouseWheel', OnMouseWheel)
    end
    return bar
end

function Engine:GetOffset()
    return self.offset
end

-- 滚到第row个可滚行（从1数，冻结行不算）。只记位置、同步滑块、等下一帧摆行，不重跑过滤和排序。
-- 超出当前范围的值先原样记着（摆行时按范围夹；下一轮数据刷新时再夹回范围内）：数据刷新和SetOffset在同一帧里时，
-- 按刷新后的范围算，"SetOffset(很大)"就是滚到底。当场到位：滚轮没滑完的那段也停掉。
-- 同步滑块那一步滑块不会再回调，没有重入。
function Engine:ScrollToRow(row)
    row = Round(row)
    if row < 1 then
        row = 1
    end
    if row == self.offset and not self.pixelTop and not self.drawTop then
        return
    end
    self.offset = row
    self.pixelTop = nil
    self.drawTop = nil
    local bar = self.ScrollBar
    if bar then
        bar:SyncValue(Round(TargetTop(self)))
    end
    self.pendingScroll = true
    self:SetScript('OnUpdate', OnFrame)
end

-- 滑块的值被玩家改了：停在那个像素，不对整行；offset跟着折回最近的整行。
-- 拖滑块当场跟手；点滑槽翻页是从正在画的位置滑过去，滑块先放回内容所在处，再跟着内容一起走。
function Engine:OnScrollBarValue(top)
    local bar = self.ScrollBar
    if bar and not bar:IsDraggingThumb() then
        local from = self.drawTop or self.layoutTop
        self.pixelTop = top
        self.offset = RowOfTop(self, top)
        if TargetTop(self) ~= from then
            self.drawTop = from
            bar:SyncValue(Round(from))
        else
            self.drawTop = nil
            self.pendingScroll = true
        end
        self:SetScript('OnUpdate', OnFrame)
        return
    end
    self.drawTop = nil
    self.pixelTop = top
    self.offset = RowOfTop(self, top)
    self.pendingScroll = true
    self:SetScript('OnUpdate', OnFrame)
end

function Engine:SetOffset(offset)
    self:ScrollToRow(offset)
end

-- 滚动区一屏放得下几整行（滚动条的格数）。开着冻结时减掉冻结条。
function Engine:GetMaxCount()
    local spacing = self:GetItemSpacing()
    local height = self:GetHeight() - self.frozenHeight
    if height < 0 then
        height = 0
    end
    return floor((height + spacing) / (self:GetItemHeight() + spacing))
end

-- 列表区宽度让出滚动条，高度跟列表一样。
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

-- 量数据：冻结几行、分割线在哪、能滚多少（只在数据刷新时跑）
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

    -- 冻结：每轮现数（"在不在申请"会变，数据对象却没换）。最多占到整屏减一行，给滚动区至少留一行。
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

    -- 分割线画在"已申请块"最后一行下面；块是0行或整个列表都是（没有分界）时不画；开着冻结不画。
    local divider = 0
    local dividerPredicate = self.scrollDividerPredicate
    if not predicate and dividerPredicate and count > 0 then
        divider = CountLeading(self, dividerPredicate)
        if divider >= count then
            divider = 0
        end
    end
    self.dividerIndex = divider

    -- 滚动区挪到冻结条下面，可视高减掉冻结条。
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

    -- 滚动范围：offset是"顶上那一整行是第几个可滚行"，最大值让最后一屏刚好放满；
    -- 像素范围是最后一行贴着滚动区底边时顶上滚过去多少（滚动条按它走）。
    local scrollCount = count - frozen
    self.scrollCount = scrollCount
    local capacity = floor((areaHeight + spacing) / step)
    local maxOffset = scrollCount <= capacity and 1 or (scrollCount - capacity + 1)
    self.maxOffset = maxOffset
    local range = 0
    if maxOffset > 1 then
        range = scrollCount * step - spacing - Round(areaHeight)
        if range < 1 then
            range = 1
        end
    end
    self.scrollRange = range
    local offset = self.offset
    if offset > maxOffset then
        offset = maxOffset
    end
    if offset < 1 then
        offset = 1
    end
    -- 拖停在半行上的，数据变了还停在那个像素（夹进新范围）。
    local pixelTop = self.pixelTop
    if pixelTop then
        if range == 0 then
            self.pixelTop = nil
        else
            if pixelTop > range then
                pixelTop = range
                self.pixelTop = range
            end
            offset = RowOfTop(self, pixelTop)
        end
    end
    self.offset = offset
    if range == 0 then
        self.drawTop = nil
    end
    if maxOffset > 1 or self.ScrollBar then
        self:GetScrollBar():Sync(0, range, Round(self.drawTop or TargetTop(self)))
    end
    self.layoutClean = nil

    self:ApplyFrozenRows(frozen, itemHeight, frozenHeight)

    -- 滚动区的数据跟上一轮比（不分配）：变了才换版本号。重复摆行的计数（msDupScroll）按它判。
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

    -- 分组：滚动区每条属于第几组（相邻两条组数据不同就换组）。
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

-- 行
-- 造一行：认主人、藏好，由调用方挂位置，挂好以后发OnItemCreated（表格靠它建各列的格子）。
function Engine:CreateRow(parent)
    local class = self:GetItemClass()
    local new = class.Create or class.New
    local row = new(class, parent, self.highlightWithoutChecked)
    row:Hide()
    row:SetOwner(self)
    row:SetFrameLevel(parent:GetFrameLevel() + 1)
    self.createdRows = self.createdRows + 1
    -- 刚造出来的行，有些格子（成员列）按自己的矩形排版，第一帧矩形还没算好，下一帧再整轮刷一次。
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
    if self.ScrollBar then
        self.ScrollBar:SetScrollStep(PageStep(self))
    end
    -- 滚动区的行不在这里挂：它们按画的是第几行挂位置，量完数据那次摆行整轮重画时按新行距重挂。
    local frozenRows, strip = self.frozenRows, self.strip
    for k = 1, #frozenRows do
        AnchorRow(frozenRows[k], strip, -(k - 1) * step)
    end
end

-- 新行先不挂位置：摆行时按它要画第几行挂。
function Engine:AcquireRow(k)
    local row = self.rows[k]
    if not row then
        row = self:CreateRow(self.rowStack)
        self.rows[k] = row
        self:Fire('OnItemCreated', row, self.createdRows)
        UI:ApplyFont(row)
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

-- 冻结条：列表最前面frozen行，每次数据刷新都整轮重画；没有冻结行时整条藏掉。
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
            UI:ApplyFont(row)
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

-- 摆滚动区的行。位置算法跟暴雪定高列表一样：顶上那一行按滚动条的值对齐，
-- 滚到最后时整体贴底（最后一行贴着滚动区底边，顶上那行可能只露一部分）。
function Engine:LayoutRows()
    self.layoutSerial = self.layoutSerial + 1
    local buttons, rows = self.buttons, self.rows
    local count = self.scrollCount
    local frozen = self.frozenItemCount
    local shown = 0
    local first = 1
    local visible = Round(self.scrollAreaHeight or 0)

    if count > 0 and visible > 0 then
        local itemHeight, spacing = self:GetItemHeight(), self:GetItemSpacing()
        local step = self.rowStep
        local range = self.scrollRange
        local top = self.drawTop or TargetTop(self)
        if top > range then
            top = range
        elseif top < 0 then
            top = 0
        end
        top = Round(top)
        self.layoutTop = top

        first = 1 + floor(top / step)
        local bottom = first * step
        -- 顶上那一行只剩间距露在外面时不算它。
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

        -- 行摞跟着top走（行挂在它上面固定的位置）。
        if top ~= self.stackTop then
            local stack = self.rowStack
            stack:ClearAllPoints()
            stack:SetPoint('TOPLEFT', self.scrollArea, 'TOPLEFT', 0, top)
            stack:SetPoint('TOPRIGHT', self.scrollArea, 'TOPRIGHT', 0, top)
            self.stackTop = top
        end

        -- 平滑、拖动的大多数帧：数据没量过、顶上还是那一行、露出的行数也没变，各行内容不用动。
        if self.layoutClean and first == self.layoutFirst and shown == self.shownRows then
            return
        end

        for k = #rows + 1, shown do
            self:AcquireRow(k)
        end
        -- 池变大以后槽位跟着换了算法，不用另外作废：还画着同一行的槽位照用，其余的下面重画或藏掉。
        local pool = #rows
        local drawnAt = self.drawnAt
        -- 量过数据（数据、选中、行距、冻结、分割线都可能变了）：露着的行全部重画。
        if not self.layoutClean then
            for s = 1, pool do
                drawnAt[s] = nil
            end
        end

        local stack = self.rowStack
        local divider = self.dividerIndex
        local drawn = 0
        for k = 1, shown do
            local i = first + k - 1
            local s = (i - 1) % pool + 1
            local row = rows[s]
            if drawnAt[s] ~= i then
                local index = i + frozen
                AnchorRow(row, stack, -(i - 1) * step)
                row:SetID(index)
                row:SetHeight(itemHeight)
                row:SetChecked(self:IsSelected(index))
                row:Show()
                self:ApplyRowDivider(row, index == divider)
                row:FireFormat()
                drawnAt[s] = i
                drawn = drawn + 1
            end
            buttons[k] = row
        end
        -- 池里这一屏用不上的行藏掉，并作废：业务只重画露着的行（GetButton），藏着的行内容会旧，再露出来要重画。
        for s = 1, pool do
            if (s - first) % pool >= shown then
                drawnAt[s] = nil
                local row = rows[s]
                if row:IsShown() then
                    row:Hide()
                end
            end
        end

        if drawn > 0 then
            -- 计数：同一份数据、同一个位置又摆了一次就是重复摆行。正式逻辑不读。
            if self.msLastVersion == self.scrollVersion and self.msLastTop == top then
                self.msDupScroll = self.msDupScroll + 1
            end
            self.msLastVersion, self.msLastTop = self.scrollVersion, top
            self.msScrollCalls = self.msScrollCalls + 1
        end
    else
        for s = 1, #rows do
            self.drawnAt[s] = nil
            rows[s]:Hide()
        end
    end

    for k = shown + 1, self.shownRows do
        buttons[k] = nil
    end
    self.shownRows = shown
    self.layoutFirst = first
    self.layoutClean = true

    if self.groupHandle and shown > 0 then
        self:ApplyGroups(first, shown)
    end

    if self.rowsAdded then
        self.rowsAdded = nil
        self:Refresh()
    end
end

-- 组通知（申请人列表用）：每段同组的可见行里，段首收(第奇数组?, 段尾行)，其余收(nil, nil, 段首行)；
-- 组跨屏时段首、段尾就是窗口里的那一行。通知完各行再画一次：格子按块底色决定画不画按钮，底色是Group刚改的。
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

-- 可见行（皮肤、"无结果"遮罩定位、外部脚本都读这些）
function Engine:GetShownCount()
    local buttons = self.buttons
    for i = #buttons, 1, -1 do
        if buttons[i]:IsShown() then
            return i
        end
    end
    return 0
end

-- 第i个可见的滚动行；超出可见范围给nil（不会现造一行）。
function Engine:GetButton(i)
    return self.buttons[i]
end

function Engine:GetFrozenItemCount()
    return self.frozenItemCount
end

function Engine:GetFrozenItemButton(index)
    return self.frozenRows[index]
end
