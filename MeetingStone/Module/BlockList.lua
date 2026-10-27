-- 屏蔽名单：名单面板（查看、移除），加上列表行的修饰键屏蔽快捷键。
BuildEnv(...)

local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

--------------------------------------------------------------------------------
-- 名单面板
--------------------------------------------------------------------------------
local BlockList = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'BlockList', 'AceEvent-3.0')

-- 皮肤文件按IgnoreListPanel这个名字找面板，别删这个别名。
IgnoreListPanel = BlockList

-- 用户备注那一格：点了弹输入框改备注，指着显示完整备注。整格自己接鼠标，不转给行：
-- 默认的格子点一下会先点行（DataGridViewGridItem:OnClick → 行选中），这一格不该动行的选中和勾选。
-- 高亮照默认格子的做法（指着时行亮），行上的“这是哪个人”从grid.blockRow取，每次画行时记上（formatHandler）。
local function NoteGridOnClick(grid, button)
    local row = grid.blockRow
    if button ~= 'LeftButton' or not row then
        return
    end
    local leader = row.leader
    GUI:CallInputDialog(L['修改备注'] .. '\n' .. leader, function(result, text)
        if not result then
            return
        end
        local ok, truncated = Profile:SetBlockNote(leader, text or '')
        if ok and truncated then
            System:Log(format(L['备注太长，只保存了前%d字节'], Profile.BLOCK_NOTE_MAX_BYTES))
        end
        BlockList.list:Refresh()
    end, 'BlockNote', Profile:GetBlockNote(leader), Profile.BLOCK_NOTE_MAX_BYTES, 260)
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
    local note = Profile:GetBlockNote(row.leader)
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

function BlockList:OnInitialize()
    GUI:Embed(self, 'Tab')
    MainPanel:RegisterPanel(L['屏蔽玩家列表'], self, {after = L['设置']})

    local list = GUI:GetClass('DataGridView'):New(self)

    list:SetAllPoints(self)
    list:SetItemHighlightWithoutChecked(true)
    list:SetItemHeight(32)
    list:SetItemSpacing(1)
    list:SetItemClass(Addon:GetClass('BrowseItem'))
    list:SetSelectMode('RADIO')
    list:SetScrollStep(9)
    list:SetEngine('scrollbox')
    -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
    -- 列宽：列表宽972（主面板1002 − Inset左右10 − 页签padding10×2），表头每列往左叠1、整体左移2，
    -- 五列合计980正好铺满。行里最后一列拉到行右边：有滚动条时行宽954，用户备注实宽954−666=288。
    list:InitHeader({
        {
            key = '@',
            text = '@',
            width = 30,
            enableMouse = true,
            class = Addon:GetClass('CheckBox'),
            formatHandler = function(grid, activity)
                grid:SetHeight(30)
                grid.Check:SetSize(32, 32)
                grid.Check:SetPoint('CENTER')
                grid.Check:SetChecked(activity.selected)
                grid:SetCallback('OnChanged', function ( data )
                    if activity then
                        activity.selected = data.Check:GetChecked()
                    end
                end)
            end,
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
            width = 310,
            enableMouse = true,
            showHandler = function(activity)
                return Profile:GetBlockNote(activity.leader)
            end,
            formatHandler = function(grid, activity)
                grid.blockRow = activity
            end,
        },
    }, 'CENTER')
    list:SetHeaderPoint('BOTTOMLEFT', list, 'TOPLEFT', -2, 2)
    list:SetCallback('OnGridCreated', function(_, grid, key)
        if key == 'Note' then
            grid:SetScript('OnClick', NoteGridOnClick)
            grid:SetScript('OnEnter', NoteGridOnEnter)
            grid:SetScript('OnLeave', NoteGridOnLeave)
        end
    end)
    self.list = list

    -- 行是临时的，勾选状态不进存档。
    self.rows = {}
    self.rowByName = {}
    self.revision = -1

    local RemoveIgnore = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        RemoveIgnore:SetSize(120, 22)
        RemoveIgnore:SetPoint('BOTTOM', MainPanel, 'BOTTOM', 0, 4)
        RemoveIgnore:SetText(L['移除勾选玩家'])
        RemoveIgnore:SetScript('OnClick', function()
            local del = {}
            for i = 1, #self.rows do
                local row = self.rows[i]
                if row.selected then
                    del[row.leader] = true
                end
            end
            if not next(del) then
                return
            end

            -- 存档和过滤器读的内存表一起删（不同步内存表的话，解除的人要/reload才会重新出现），浏览列表收到消息自己刷。
            Profile:Unblock(del)
            self:UpdateRows()
        end)
    end

    local ClearIgnore
    ClearIgnore = CreateFrame('Button', nil, self) do
        ClearIgnore:SetNormalFontObject('GameFontNormalSmall')
        ClearIgnore:SetHighlightFontObject('GameFontHighlightSmall')
        ClearIgnore:SetSize(70, 22)
        ClearIgnore:SetPoint('BOTTOMLEFT', MainPanel, 30, 3)
        ClearIgnore:SetText(L['全选/取消全选'])
        ClearIgnore:RegisterForClicks('anyUp')
        -- 别做成逐行反选：先勾了几个再点，会变成除了那几个全勾上，接着点移除就删错一大片，名单没法撤销。
        ClearIgnore:SetScript('OnClick', function()
            local allSelected = true
            for i = 1, #self.rows do
                if not self.rows[i].selected then
                    allSelected = false
                    break
                end
            end
            for i = 1, #self.rows do
                self.rows[i].selected = not allSelected
            end
            self.list:Refresh()
        end)
    end

    -- Shift+左键屏蔽同标题只写内存表，不进存档，这个按钮是唯一的撤销办法。没有标题屏蔽时不显示。
    local ClearTitle = CreateFrame('Button', nil, self) do
        ClearTitle:SetNormalFontObject('GameFontNormalSmall')
        ClearTitle:SetHighlightFontObject('GameFontHighlightSmall')
        ClearTitle:SetSize(90, 22)
        ClearTitle:SetPoint('BOTTOMLEFT', MainPanel, 104, 3)
        ClearTitle:SetText(L['清空标题屏蔽'])
        ClearTitle:Hide()
        ClearTitle:SetScript('OnClick', function()
            Profile:ClearBlockTitles()
            self:UpdateTitleClearButton()
        end)
    end
    self.ClearTitleButton = ClearTitle

    self:SetScript('OnShow', self.OnShow)
    self:UpdateRows()
end

function BlockList:UpdateTitleClearButton()
    if not self.ClearTitleButton then
        return
    end
    self.ClearTitleButton:SetShown(Profile:HasBlockTitles())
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
    self:UpdateTitleClearButton()
end

function BlockList:OnShow()
    self:UpdateRows()
end

--------------------------------------------------------------------------------
-- 屏蔽快捷键
--------------------------------------------------------------------------------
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
                -- 只管浏览列表：屏蔽名单面板自己的列表也是BrowseItem，那边Ctrl/Shift点照常选中。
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
            local title = activity:GetSummary()
            if title and title ~= '' then
                -- 跟右键「屏蔽同标题玩家」同一件事，提示也一样，受“显示屏蔽提示”管。
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(L['添加过滤：'], title)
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
