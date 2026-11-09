BuildEnv(...)

local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

local BlockList = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'BlockList', 'AceEvent-3.0')

IgnoreListPanel = BlockList

local function GetRowNote(row)
    if row.follow then
        return FollowList.GetNote(row.leader)
    end
    return Profile:GetBlockNote(row.leader)
end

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

local function CheckOnChanged(grid)
    local row = grid.checkRow
    if row then
        row.selected = grid.Check:GetChecked()
    end
end

local function NewList(parent)
    local list = UI:GetClass('DataGridView'):New(parent)

    list:SetAllPoints(parent)
    list:SetItemHighlightWithoutChecked(true)
    list:SetItemHeight(32)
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

local function CheckFormat(grid, activity)
    grid:SetHeight(30)
    grid.Check:SetSize(32, 32)
    grid.Check:SetPoint('CENTER')
    grid.Check:SetChecked(activity.selected)
    grid.checkRow = activity
end

local function NoteShow(activity)
    return GetRowNote(activity)
end

local function NoteFormat(grid, activity)
    grid.blockRow = activity
end

local MODE_BLACK, MODE_WHITE = 'black', 'white'

function BlockList:OnInitialize()
    UI:Embed(self, 'Tab')
    MainPanel:RegisterPanel(L['黑/白名单'], self, {after = L['设置']})

    local list = NewList(self)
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
    list:SetHeaderPoint('BOTTOMLEFT', list, 'TOPLEFT', -2, 2)
    self.list = list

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
    followList:SetHeaderPoint('BOTTOMLEFT', followList, 'TOPLEFT', -2, 2)
    followList:Hide()
    self.followList = followList

    self.rows = {}
    self.rowByName = {}
    self.revision = -1
    self.followRows = {}
    self.followRowByName = {}
    self.followRevision = -1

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

    if UI.native then
        local search = UI:CreateNativeSearchBox(self)
        search:SetSize(220, 26)
        search:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -20, -36)
        search:HookScript('OnTextChanged', function()
            self.searchText = search:GetQuery()
            self:ApplySearch(true)
        end)
        self.SearchBox = search
    end

    local RemoveIgnore = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        RemoveIgnore:SetSize(120, 22)
        RemoveIgnore:SetPoint('BOTTOM', MainPanel, 'BOTTOM', 0, 4)
        RemoveIgnore:SetText(L['移除勾选玩家'])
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
                FollowList.Unfollow(del)
                self:UpdateFollowRows()
                return
            end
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

    local ClearTitle = CreateFrame('Button', nil, self) do
        ClearTitle:SetNormalFontObject('GameFontNormalSmall')
        ClearTitle:SetHighlightFontObject('GameFontHighlightSmall')
        ClearTitle:SetSize(90, 22)
        ClearIgnore:SetWidth(math.max(70, math.ceil(ClearIgnore:GetTextWidth()) + 4))
        ClearTitle:SetPoint('LEFT', ClearIgnore, 'RIGHT', 4, 0)
        ClearTitle:SetText(L['清空标题屏蔽'])
        ClearTitle:Hide()
        ClearTitle:SetScript('OnClick', function()
            Profile:ClearBlockTitles()
            self:UpdateTitleClearButton()
        end)
    end
    self.ClearTitleButton = ClearTitle

    self:RegisterMessage('MEETINGSTONE_FOLLOW_CHANGED', function()
        if self:IsVisible() then
            self:UpdateFollowRows()
        end
    end)

    self:SetScript('OnShow', self.OnShow)
    self:UpdateRows()
end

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

function BlockList:GetShownRows()
    if self.searchText and self.searchText ~= '' and self.filteredRows then
        return self.filteredRows
    end
    return self:GetCurrentRows()
end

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
    if self.searchText and self.searchText ~= '' and self.mode ~= MODE_WHITE then
        self:ApplySearch()
    end
    self:UpdateTitleClearButton()
end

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
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(L['添加过滤：'], title)
                end
                Profile:BlockTitle(title)
            end
        end
        self:Refresh()
    end)
end

Addon:OnLoadedReady(Run)
