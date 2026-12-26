-- 黑/白名单页：左上角下拉切换黑名单（屏蔽列表）和白名单（白名单队长，FollowList.lua），各自查看、勾选移除、写备注；
-- 加上列表行的修饰键屏蔽快捷键。
BuildEnv(...)

local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

-- 名单面板
local BlockList = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'BlockList', 'AceEvent-3.0')

-- 皮肤文件按IgnoreListPanel这个名字找面板，别删这个别名。
IgnoreListPanel = BlockList

-- 两张名单的备注各走各的存取（黑名单Profile:Get/SetBlockNote，白名单FollowList.GetNote/SetNote），行上的follow分开。
local function GetRowNote(row)
    if row.follow then
        return FollowList.GetNote(row.leader)
    end
    return Profile:GetBlockNote(row.leader)
end

-- 用户备注那一格：点了弹输入框改备注，指着显示完整备注。整格自己接鼠标，不转给行：
-- 默认的格子点一下会先点行（FoehnUI列表Cell.lua的Cell:OnClick → 行选中），这一格不该动行的选中和勾选。
-- 高亮照默认格子的做法（指着时行亮），行上的“这是哪个人”从grid.blockRow取，每次画行时记上（formatHandler）。
local function NoteGridOnClick(grid, button)
    local row = grid.blockRow
    if button ~= 'LeftButton' or not row then
        return
    end
    local leader = row.leader
    local maxBytes = row.follow and FollowList.NOTE_MAX_BYTES or Profile.BLOCK_NOTE_MAX_BYTES
    UI:CallInputDialog(L['修改备注'] .. '\n' .. leader, function(result, text)
        if not result then
            return
        end
        local ok, truncated
        if row.follow then
            ok, truncated = FollowList.SetNote(leader, text or '')
        else
            ok, truncated = Profile:SetBlockNote(leader, text or '')
        end
        if ok and truncated then
            System:Log(format(L['备注太长，只保存了前%d字节'], maxBytes))
        end
        BlockList:GetCurrentList():Refresh()
    end, 'BlockNote', GetRowNote(row), maxBytes, 260)
end

local function NoteGridOnEnter(grid)
    local parent = grid:GetParent()
    if parent:IsEnabled() then
        parent:LockHighlight()
    end
    local row = grid.blockRow
    if not row then
        return
    end
    local note = GetRowNote(row)
    GameTooltip:SetOwner(grid, 'ANCHOR_RIGHT')
    if note ~= '' then
        GameTooltip:SetText(L['用户备注'])
        GameTooltip:AddLine(note, 1, 1, 1, true)
    else
        GameTooltip:SetText(L['点击添加备注'], 1, 1, 1)
    end
    GameTooltip:Show()
end

local function NoteGridOnLeave(grid)
    grid:GetParent():UnlockHighlight()
    GameTooltip:Hide()
end

-- 勾选格的回调在建格子时挂一次，勾的是哪一行从grid.checkRow取（每次画行时记上，见CheckFormat）。
local function CheckOnChanged(grid)
    local row = grid.checkRow
    if row then
        row.selected = grid.Check:GetChecked()
    end
end

-- 两张名单共用的列表设置（行高、选择方式、内胆），表头各自给。
local function NewList(parent)
    local list = UI:GetClass('DataGridView'):New(parent)

    -- 右缘收进来：行、表头、滑条和箭头跟着窄。SetAllPoints不会被子点覆盖，先清掉再锚四个角。
    list:ClearAllPoints()
    list:SetPoint('TOPLEFT', parent, 'TOPLEFT', 0, 0)
    list:SetPoint('BOTTOMLEFT', parent, 'BOTTOMLEFT', 0, 0)
    list:SetPoint('TOPRIGHT', parent, 'TOPRIGHT', -6, 0)
    list:SetPoint('BOTTOMRIGHT', parent, 'BOTTOMRIGHT', -6, 0)
    list:SetItemHighlightWithoutChecked(true)
    list:SetItemHeight(32)
    -- 行与行之间不留缝。
    list:SetItemSpacing(0)
    list:SetItemClass(Addon:GetClass('BrowseItem'))
    list:SetSelectMode('RADIO')
    list:SetScrollStep(9)
    list:SetCallback('OnGridCreated', function(_, grid, key)
        if key == 'Note' then
            grid:SetScript('OnClick', NoteGridOnClick)
            grid:SetScript('OnEnter', NoteGridOnEnter)
            grid:SetScript('OnLeave', NoteGridOnLeave)
        elseif key == '@' then
            grid:SetCallback('OnChanged', CheckOnChanged)
        end
    end)
    return list
end

-- 勾选那一列的画法，两张名单一样：勾选记在行上（行是临时的，不进存档）。
local function CheckFormat(grid, activity)
    grid:SetHeight(30)
    grid.Check:SetSize(32, 32)
    grid.Check:SetPoint('CENTER')
    grid.Check:SetChecked(activity.selected)
    grid.checkRow = activity
end

-- 用户备注那一列，两张名单一样（点了改、指着看，见上面三个格子脚本）。列宽各写各的，表头表里照旧是字面数。
local function NoteShow(activity)
    return GetRowNote(activity)
end

local function NoteFormat(grid, activity)
    grid.blockRow = activity
end

-- 左上角那个下拉的两项。只在这次会话里记着选的是哪张，每次登录从黑名单开始。
local MODE_BLACK, MODE_WHITE = 'black', 'white'

function BlockList:OnInitialize()
    UI:Embed(self, 'Tab')
    -- 这一页不要内边距：表和表头直接铺满面板内胆，表头才跟黑底同宽、不缩进去。
    local page = MainPanel:RegisterPanel(L['黑/白名单'], self, {after = L['设置'], padding = 0})
    -- 整块（黑底和列表）往下让半个表头高（19取9），跟上面的名单下拉拉开；表头挂在列表顶上，跟着一起下。
    -- 改的是这一页的顶栏高度：切到这一页时内胆顶边往下挪，切走时别的页按自己的高度复位。
    page.topHeight = page.topHeight + 9

    -- 黑名单（原屏蔽名单），皮肤文件按IgnoreListPanel.list找它，别改名。
    local list = NewList(self)
    -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
    -- 列宽：五列合计1020是基准，表头按列表整宽缩放（含滚动条那条），跟列表右边界对齐；
    -- 行里最后一列拉到行右边。
    list:InitHeader({
        {
            key = '@',
            text = '@',
            width = 30,
            enableMouse = true,
            class = Addon:GetClass('CheckBox'),
            formatHandler = CheckFormat,
        }, {
            key = 'Leader',
            text = L['屏蔽的队长'],
            style = 'LEFT',
            width = 250,
            showHandler = function(activity)
                return activity.leader, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b
            end,
        },
        {
            key = 'Time',
            text = L['屏蔽时间'],
            width = 150,
            showHandler = function(activity)
                return activity.time
            end,
        },
        {
            key = 'Dep',
            text = L['屏蔽来源'],
            width = 240,
            showHandler = function(activity)
                -- 存档里存的是中文原文（还拿来反查屏蔽类型），显示时才翻，没有译文就显示原文。
                return L[activity.dep] or activity.dep
            end,
        },
        {
            key = 'Note',
            text = L['用户备注'],
            style = 'LEFT',
            width = 350,
            enableMouse = true,
            showHandler = NoteShow,
            formatHandler = NoteFormat,
        },
    }, 'CENTER')
    list:SetHeaderPoint('BOTTOMLEFT', list, 'TOPLEFT', 0, -2)
    -- 表头右缘、滑条上端/右边的偏移按这一页的实测值调。
    list:SetHeaderRightExtra(2)
    -- 无滑条时右缘的补偿，左缘再往里收。
    list:SetHeaderRightExtraNoBar(8)
    list:SetHeaderLeftExtraNoBar(2)
    list:SetHeaderLeftExtraBar(-3)
    list:SetScrollBarTopInset(1)
    list:SetScrollBarRightOffset(1)
    self.list = list

    -- 白名单：队长名、服务器分两列，再是加入白名单时间、用户备注。宽度照黑名单那套算法：五列合计1020正好铺满，
    -- 最后一列在行里拉到行右边。
    local followList = NewList(self)
    followList:InitHeader({
        {
            key = '@',
            text = '@',
            width = 30,
            enableMouse = true,
            class = Addon:GetClass('CheckBox'),
            formatHandler = CheckFormat,
        }, {
            key = 'Name',
            text = L['白名单队长'],
            style = 'LEFT',
            width = 220,
            showHandler = function(row)
                return row.name, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b
            end,
        }, {
            key = 'Realm',
            text = L['服务器'],
            width = 180,
            showHandler = function(row)
                return row.realm
            end,
        }, {
            key = 'Time',
            text = L['加入白名单时间'],
            width = 150,
            showHandler = function(row)
                return row.time
            end,
        },
        {
            key = 'Note',
            text = L['用户备注'],
            style = 'LEFT',
            width = 440,
            enableMouse = true,
            showHandler = NoteShow,
            formatHandler = NoteFormat,
        },
    }, 'CENTER')
    followList:SetHeaderPoint('BOTTOMLEFT', followList, 'TOPLEFT', 0, -2)
    followList:SetHeaderRightExtra(2)
    followList:SetHeaderRightExtraNoBar(8)
    followList:SetHeaderLeftExtraNoBar(2)
    followList:SetHeaderLeftExtraBar(-3)
    followList:SetScrollBarTopInset(1)
    followList:SetScrollBarRightOffset(1)
    followList:Hide()
    self.followList = followList

    -- 有滑条时列表左缘5，没滑条贴0；表头跟着列表左缘走。
    local function SyncListLeft(target)
        local bar = target.ScrollBar
        local left = bar and bar:IsShown() and 5 or 0
        target:SetPoint('TOPLEFT', self, 'TOPLEFT', left, 0)
        target:SetPoint('BOTTOMLEFT', self, 'BOTTOMLEFT', left, 0)
    end
    list.OnScrollBarShownChanged = SyncListLeft
    followList.OnScrollBarShownChanged = SyncListLeft

    -- 行是临时的，勾选状态不进存档。两张名单各一套。
    self.rows = {}
    self.rowByName = {}
    self.revision = -1
    self.followRows = {}
    self.followRowByName = {}
    self.followRevision = -1

    -- 左上角：切黑名单/白名单。“名单”和下拉排一行（字在左、下拉跟在右边，竖直居中），别照别的页那样下拉放在字下面：
    -- 这一页的顶栏比别的页矮，放字下面会压住表头。
    local ModeLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    ModeLabel:SetPoint('LEFT', MainPanel, 'TOPLEFT', 70, -49)
    ModeLabel:SetText(L['名单'])
    local ModeDropdown = UI:GetClass('Dropdown'):New(self)
    ModeDropdown:SetPoint('LEFT', ModeLabel, 'RIGHT', 8, 0)
    ModeDropdown:SetSize(180, 26)
    local function checked(item, owner)
        return owner:GetValue() == item.value
    end
    ModeDropdown:SetMenuTable({
        { text = L['黑名单（屏蔽列表）'], value = MODE_BLACK, checkable = true, checked = checked },
        { text = L['白名单（关注的队长）'], value = MODE_WHITE, checkable = true, checked = checked },
    })
    ModeDropdown:SetValue(MODE_BLACK)
    ModeDropdown:SetCallback('OnSelectChanged', function(_, data)
        self:SetListMode(data and data.value)
    end)
    self.ModeDropdown = ModeDropdown
    self.mode = MODE_BLACK

    local search = UI:CreateNativeSearchBox(self)
    search:SetSize(220, 26)
    search:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -20, -36)
    search:HookScript('OnTextChanged', function()
        self.searchText = search:GetQuery()
        self:ApplySearch(true)
    end)
    self.SearchBox = search

    local RemoveIgnore = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        RemoveIgnore:SetSize(120, 22)
        RemoveIgnore:SetPoint('BOTTOM', MainPanel, 'BOTTOM', 0, 4)
        RemoveIgnore:SetText(L['移除勾选玩家'])
        -- 只删看得见的：搜索时被筛掉的行就算以前勾过也不删（名单删了没法撤销）。
        RemoveIgnore:SetScript('OnClick', function()
            local rows = self:GetShownRows()
            local del = {}
            for i = 1, #rows do
                local row = rows[i]
                if row.selected then
                    del[row.leader] = true
                end
            end
            if not next(del) then
                return
            end

            if self.mode == MODE_WHITE then
                -- 取消关注：名单变了FollowList发消息，浏览列表的标记和这一页各自刷。
                FollowList.Unfollow(del)
                self:UpdateFollowRows()
                return
            end
            -- 存档和过滤器读的内存表一起删（不同步内存表的话，解除的人要/reload才会重新出现），浏览列表收到消息自己刷。
            Profile:Unblock(del)
            self:UpdateRows()
        end)
    end

    -- 底部左边两个按钮跟中间的“移除勾选玩家”一样用红底按钮模板，宽度按字算：字宽+模板左右边距，不截字。
    -- 中间按钮120宽居中；英文两句加起来最长，左边两个的右端仍在它左边。
    local function FitWidth(button)
        button:SetWidth(math.max(80, math.ceil(button:GetFontString():GetStringWidth()) + 30))
    end

    local ClearIgnore
    ClearIgnore = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        ClearIgnore:SetHeight(22)
        ClearIgnore:SetPoint('BOTTOMLEFT', MainPanel, 30, 4)
        ClearIgnore:SetText(L['全选/取消全选'])
        FitWidth(ClearIgnore)
        ClearIgnore:RegisterForClicks('anyUp')
        -- 别做成逐行反选：先勾了几个再点，会变成除了那几个全勾上，接着点移除就删错一大片，名单没法撤销。
        -- 也只管看得见的行：搜索时全选不能把筛掉的行一起勾上，不然接着点移除会删掉看不见的人。
        ClearIgnore:SetScript('OnClick', function()
            local rows = self:GetShownRows()
            local allSelected = true
            for i = 1, #rows do
                if not rows[i].selected then
                    allSelected = false
                    break
                end
            end
            for i = 1, #rows do
                rows[i].selected = not allSelected
            end
            self:GetCurrentList():Refresh()
        end)
    end

    -- Shift+左键屏蔽同标题只写内存表，不进存档，这个按钮是唯一的撤销办法。没有标题屏蔽时不显示。
    -- 清的是本次登录内存里的标题屏蔽（/reload后本来就没了），所以叫“清空本次标题屏蔽”。
    local ClearTitle = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        ClearTitle:SetHeight(22)
        -- 接在“全选/取消全选”右边，左边按钮按字变宽，这个跟着往右挪。
        ClearTitle:SetPoint('LEFT', ClearIgnore, 'RIGHT', 4, 0)
        ClearTitle:SetText(L['清空本次标题屏蔽'])
        FitWidth(ClearTitle)
        ClearTitle:Hide()
        ClearTitle:SetScript('OnClick', function()
            Profile:ClearBlockTitles()
            self:UpdateTitleClearButton()
        end)
    end
    self.ClearTitleButton = ClearTitle

    -- 关注名单在别处改了（浏览页右键关注/取消关注），这一页开着就跟着刷；关着的话下次打开（OnShow）再刷。
    self:RegisterMessage('MEETINGSTONE_FOLLOW_CHANGED', function()
        if self:IsVisible() then
            self:UpdateFollowRows()
        end
    end)

    self:SetScript('OnShow', self.OnShow)
    self:UpdateRows()
end

-- 换名单：两张列表只显示一张；“清空本次标题屏蔽”只属于黑名单。
function BlockList:SetListMode(mode)
    if mode ~= MODE_WHITE then
        mode = MODE_BLACK
    end
    self.mode = mode
    self.list:SetShown(mode == MODE_BLACK)
    self.followList:SetShown(mode == MODE_WHITE)
    if mode == MODE_WHITE then
        self:UpdateFollowRows()
    else
        self:UpdateRows()
    end
    -- 搜索框在OnInitialize里建，建好之前不用刷。
    if self.SearchBox then
        self:ApplySearch(true)
    end
    self:UpdateTitleClearButton()
end

function BlockList:GetCurrentList()
    return self.mode == MODE_WHITE and self.followList or self.list
end

function BlockList:GetCurrentRows()
    return self.mode == MODE_WHITE and self.followRows or self.rows
end

-- 现在列表上显示的那些行：搜索时是命中的行，没搜索时是当前名单全部。全选、移除只动这些。
function BlockList:GetShownRows()
    if self.searchText and self.searchText ~= '' and self.filteredRows then
        return self.filteredRows
    end
    return self:GetCurrentRows()
end

-- 搜索只改列表显示：命中多少行就显示多少行，清空恢复当前名单全部。
-- resetScroll：搜索词变了、换了名单才滚回顶上；名单数据刷新（别处屏蔽/关注了人）不动滚动位置。
function BlockList:ApplySearch(resetScroll)
    local list = self:GetCurrentList()
    local rows = self:GetCurrentRows()
    local query = self.searchText
    if not query or query == '' then
        self.filteredRows = nil
        list:SetItemList(rows)
        return
    end

    local filtered = {}
    for i = 1, #rows do
        local row = rows[i]
        local name = row.leader or row.name or ''
        local note = GetRowNote(row) or ''
        if name:lower():find(query, 1, true) or note:lower():find(query, 1, true) then
            filtered[#filtered + 1] = row
        end
    end
    self.filteredRows = filtered
    list:SetItemList(filtered)
    if resetScroll and filtered[1] then
        list:ScrollToRow(1)
    end
end

function BlockList:UpdateTitleClearButton()
    if not self.ClearTitleButton then
        return
    end
    self.ClearTitleButton:SetShown(self.mode ~= MODE_WHITE and Profile:HasBlockTitles())
end

-- 名单没变就别重造行，勾选还能留着。
function BlockList:UpdateRows()
    local revision = Profile:GetBlockRevision()
    if self.revision == revision then
        return
    end
    self.revision = revision

    local old = self.rowByName
    local rows, rowByName = {}, {}
    for i = 1, Profile:GetBlockNum() do
        local leader = Profile:GetBlockLeader(i)
        -- 名字不对的条目跳过，不然建行时会拿nil当表键。归一那步会清掉，这里是最后一道挡。
        if type(leader) == 'string' and leader ~= '' then
            local row = old[leader]
            if row then
                row.time = Profile:GetBlockTimeText(i)
                row.dep = Profile:GetBlockDep(i)
            else
                row = {
                    leader = leader,
                    time = Profile:GetBlockTimeText(i),
                    dep = Profile:GetBlockDep(i),
                }
            end
            rows[#rows + 1] = row
            rowByName[leader] = row
        end
    end

    self.rows = rows
    self.rowByName = rowByName
    self.list:SetItemList(rows)
    -- 搜索中、正看着黑名单才重新筛；看着白名单时等切回来（SetListMode）再筛。
    if self.searchText and self.searchText ~= '' and self.mode ~= MODE_WHITE then
        self:ApplySearch()
    end
    self:UpdateTitleClearButton()
end

-- 白名单的行：名单没变就别重造，勾选还能留着（跟黑名单一样）。
function BlockList:UpdateFollowRows()
    local revision = FollowList.GetRevision()
    if self.followRevision == revision then
        return
    end
    self.followRevision = revision

    local old = self.followRowByName
    local rows, rowByName = {}, {}
    for i = 1, FollowList.GetNum() do
        local leader, timeText = FollowList.GetEntry(i)
        if type(leader) == 'string' and leader ~= '' and not rowByName[leader] then
            local row = old[leader] or { leader = leader, follow = true }
            row.name, row.realm = FollowList.SplitName(leader)
            row.time = timeText
            rows[#rows + 1] = row
            rowByName[leader] = row
        end
    end

    self.followRows = rows
    self.followRowByName = rowByName
    self.followList:SetItemList(rows)
    if self.searchText and self.searchText ~= '' and self.mode == MODE_WHITE then
        self:ApplySearch()
    end
end

function BlockList:OnShow()
    self:UpdateRows()
    self:UpdateFollowRows()
    if self.SearchBox then
        self:ApplySearch()
    end
end

-- 屏蔽快捷键
-- Ctrl+左键屏蔽队长，Shift+左键屏蔽同标题。
-- 开关是存档里的MODIFIER_BLOCK，默认值在Main.lua的DEFAULT_CONFIG.extra里。

local function Run()
    local BrowsePanel = Addon:GetModule('BrowsePanel')
    local Profile = Addon:GetModule('Profile')

    local BrowseItemBtn = Addon:GetClass("BrowseItem")
    local origBrowseConstructor = BrowseItemBtn.Constructor
    BrowseItemBtn.Constructor = function(self, ...)
        origBrowseConstructor(self, ...)
        local origOnClick = self.OnClick
        self:SetScript("OnClick", function(btn, mouseButton)
            if mouseButton == "LeftButton" then
                local owner = btn:GetOwner()
                -- 只管浏览列表：黑白名单的列表也是BrowseItem，那边照常走行的点击（带Ctrl/Shift不改选中）。
                if owner == BrowsePanel.ActivityList and MEETINGSTONE_UI_DB.MODIFIER_BLOCK and (IsControlKeyDown() or IsShiftKeyDown()) then
                    owner._modClick = true; owner:SetSelected(btn:GetID())
                    return
                end
            end
            return origOnClick(btn, mouseButton)
        end)
    end

    hooksecurefunc(BrowsePanel.ActivityList, "SetSelected", function(self, index)
        if not self._modClick or not MEETINGSTONE_UI_DB.MODIFIER_BLOCK then return end; self._modClick = nil
        local activity = self.selectedItem or self:GetItem(index)
        if not activity then return end
        if IsControlKeyDown() then
            Profile:Block(activity:GetLeader(), Profile.BLOCK_LEADER, L['队长'])
        elseif IsShiftKeyDown() then
            -- 标题被暴雪隐藏时不按标题屏蔽，跟右键菜单那项一样灰着；也免得把藏起来的原文打到聊天框。
            local title = not activity:IsTitleHidden() and activity:GetSummary()
            if title and title ~= '' then
                -- 跟右键「屏蔽同标题玩家」同一件事，提示也一样，受“显示屏蔽提示”管。
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(L['添加过滤:'], title)
                end
                Profile:BlockTitle(title)
            end
        end
        -- 只能走Refresh()：屏蔽名单不算在列表版本号里，直接UpdateFilter()加Update()会被挡住，
        -- 被屏蔽的队伍还留在列表上，下面每行都错位一条，悬停、双击、申请全落到别的队伍上。
        self:Refresh()
    end)
end

-- 跟BrowseFilter一样，要等存档加载完、BrowsePanel.ActivityList建好，见Main.lua的Addon:OnLoadedReady。
Addon:OnLoadedReady(Run)
