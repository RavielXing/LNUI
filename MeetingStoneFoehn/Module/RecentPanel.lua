-- 最近玩友面板：玩家列表，上面是职业、职责、搜索筛选。
BuildEnv(...)

RecentPanel = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'RecentPanel', 'AceEvent-3.0')

function RecentPanel:OnInitialize()
    UI:Embed(self, 'Refresh')

    MainPanel:RegisterPanel(L['最近玩友'], self, 5, 100, 5)
    local function UpdateFilter()
        local class  = self.ClassDropdown:GetValue()
        local role   = self.RoleDropdown:GetValue()
        local search = self.SearchInput:GetText()

        self.MemberList:SetFilterText(search, class, role)
        self.MemberList:Refresh()
    end

    local ActivityLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        ActivityLabel:SetPoint('TOPLEFT', MainPanel, 'TOPLEFT', 70, -30)
        ActivityLabel:SetText(L['活动类型'])
    end

    local ActivityDropdown = UI:GetClass('Dropdown'):New(self) do
        ActivityDropdown:SetPoint('TOPLEFT', ActivityLabel, 'BOTTOMLEFT', 0, -5)
        ActivityDropdown:SetSize(180, 26)
        ActivityDropdown:SetMaxItem(20)
        ActivityDropdown:SetDefaultValue(0)
        ActivityDropdown:SetDefaultText(L['请选择活动类型'])
        ActivityDropdown:SetCallback('OnSelectChanged', function(_, data)
            self:SetActivity(data.value)
        end)
    end

    local ClassLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        ClassLabel:SetPoint('LEFT', ActivityLabel, 'LEFT', ActivityDropdown:GetWidth() + 10, 0)
        ClassLabel:SetText(L['职业'])
    end

    local ClassDropdown = UI:GetClass('Dropdown'):New(self) do
        ClassDropdown:SetPoint('TOPLEFT', ClassLabel, 'BOTTOMLEFT', 0, -5)
        ClassDropdown:SetSize(100, 26)
        ClassDropdown:SetDefaultValue(0)
        ClassDropdown:SetDefaultText(L['全部'])

        local list = {} do
            local function checked(item, owner)
                return owner:GetValue() == item.value
            end

            tinsert(list, {
                text      = L['全部'],
                value     = 0,
                checkable = true,
                checked   = checked,
            })
            tinsert(list, { isSeparator = true })

            for i = 1, GetNumClasses() do
                local text, _, id = GetClassInfo(i)

                tinsert(list, {
                    text      = WrapTextInColorCode(text, RAID_CLASS_COLORS[id].colorStr),
                    value     = id,
                    checkable = true,
                    checked   = checked,
                })
            end
        end

        ClassDropdown:SetMenuTable(list)
        ClassDropdown:SetCallback('OnSelectChanged', UpdateFilter)
    end

    local RoleLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        RoleLabel:SetPoint('LEFT', ClassLabel, 'LEFT', ClassDropdown:GetWidth() + 10, 0)
        RoleLabel:SetText(L['职责'])
    end

    local RoleDropdown = UI:GetClass('Dropdown'):New(self) do
        RoleDropdown:SetPoint('TOPLEFT', RoleLabel, 'BOTTOMLEFT', 0, -5)
        RoleDropdown:SetSize(100, 26)
        RoleDropdown:SetDefaultValue(0)
        RoleDropdown:SetDefaultText(L['全部'])

        local function checked(item, owner)
            return owner:GetValue() == item.value
        end

        RoleDropdown:SetCallback('OnSelectChanged', UpdateFilter)
        RoleDropdown:SetMenuTable({
            {
                text      = L['全部'],
                value     = 0,
                checkable = true,
                checked   = checked,
            },
            {
                isSeparator = true,
            },
            {
                text      = TANK,
                value     = 'TANK',
                checkable = true,
                checked   = checked,
            },
            {
                text      = HEALER,
                value     = 'HEALER',
                checkable = true,
                checked   = checked,
            },
            {
                text      = DAMAGER,
                value     = 'DAMAGER',
                checkable = true,
                checked   = checked,
            },
            {
                text      = NONE,
                value     = 'NONE',
                checkable = true,
                checked   = checked,
            },
        })
    end

    local SearchLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        SearchLabel:SetPoint('LEFT', RoleLabel, 'LEFT', RoleDropdown:GetWidth() + 10, 0)
        SearchLabel:SetText(L['搜索'])
    end

    local SearchInput
    if UI.native then
        SearchInput = UI:CreateNativeSearchBox(self)
        SearchInput:SetSize(220, 26)
        SearchInput:HookScript('OnTextChanged', UpdateFilter)
    else
        SearchInput = UI:GetClass('SearchBox'):New(self)
        SearchInput:SetSize(150, 15)
        SearchInput:SetCallback('OnTextChanged', UpdateFilter)
    end
    SearchInput:SetPoint('TOPLEFT', SearchLabel, 'BOTTOMLEFT', 0, -5)

    local BatchDeleteButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        BatchDeleteButton:SetPoint('BOTTOMRIGHT', self, 'TOPRIGHT', 0, 30)
        BatchDeleteButton:SetSize(80, 22)
        BatchDeleteButton:SetText(L['批量删除'])
        BatchDeleteButton:Disable()
        BatchDeleteButton:SetScript('OnClick', function()
            UI:CallMessageDialog(L['你确定要删除当前列表里的全部玩友吗？'], function(result)
                if result then
                    self:BatchDelete()
                    self:Refresh()
                end
            end)
        end)
    end

    local MemberList = UI:GetClass('DataGridView'):New(self) do
        MemberList:SetAllPoints(self)
        MemberList:SetItemHeight(32)
        -- 行与行之间不留缝。
        MemberList:SetItemSpacing(0)
        MemberList:SetScrollStep(9)
        MemberList:SetItemClass(Addon:GetClass('RecentItem'))
        MemberList:SetSortHandler(function(player)
            return player:BaseSortHandler()
        end)
        -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
        MemberList:InitHeader({
            {
                key         = 'Flag',
                text        = '@',
                width       = 30,
                style       = 'ICON',
                iconHandler = function(player)
                    return player:IsLeader() and [[Interface\GROUPFRAME\UI-Group-LeaderIcon]] or nil
                end,
                sortHandler = function(player)
                    return player:IsLeader() and 1 or 2
                end
            },
            {
                key         = 'Name',
                text        = L['角色'],
                width       = 180,
                style       = 'LEFT',
                textHandler = function(player)
                    return ' ' .. player:GetNameText()
                end,
                sortHandler = function(player)
                    return player:GetName()
                end
            },
            {
                key         = 'Class',
                text        = L['职业'],
                width       = 50,
                style       = 'ICON',
                iconHandler = function(player)
                    return [[INTERFACE\GLUES\CHARACTERCREATE\UI-CHARACTERCREATE-CLASSES]], CLASS_ICON_TCOORDS[player:GetClass()]
                end,
                sortHandler = function(player)
                    return player:GetClass()
                end
            },
            {
                key         = 'Role',
                text        = L['职责'],
                width       = 50,
                style       = 'ICON',
                showHandler = function(player)
                    -- 没分职责（NONE或nil）时这个函数什么都不返回也不报错，pcall判不出来，
                    -- 坐标全是nil会把整张职责图集压成一格显示。
                    local l, r, t, b = GetTexCoordsForRoleSmallCircle(player:GetRole())
                    if not l then
                        return NONE
                    end
                    return '', 1, 1, 1, [[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]], l, r, t, b
                end,
                sortHandler = function(player)
                    return player:GetRole()
                end,
            },
            {
                key         = 'ItemLevel',
                text        = L['装等'],
                width       = 50,
                textHandler = function(player)
                    return player:GetItemLevel()
                end,
                sortHandler = function(player)
                    return 9999 - (player:GetItemLevel() or 0)
                end
            },
            {
                key = 'Activity',
                text = L['活动'],
                width = 230,
                style = 'LEFT',
                textHandler = function(player)
                    return player:GetManager():GetName(), NORMAL_FONT_COLOR:GetRGB()
                end,
                sortHandler = function(player)
                    return player:GetManager():GetCode()
                end
            },
            {
                key         = 'Time',
                text        = L['时间'],
                width       = 150,
                textHandler = function(player)
                    return player:GetTimeText()
                end,
                sortHandler = MemberList:GetSortHandler(),
            },
            {
                key         = 'Notes',
                text        = L['备注'],
                width       = 293,
                style       = 'LEFT',
                enableMouse = true,
                textHandler = function(player)
                    local notes = player:GetNotes()
                    if notes then
                        return notes, HIGHLIGHT_FONT_COLOR:GetRGB()
                    else
                        return L['点击添加备注'], GRAY_FONT_COLOR:GetRGB()
                    end
                end
            },
        }, 'CENTER')
        MemberList:SetHeaderPoint('BOTTOMLEFT', MemberList, 'TOPLEFT', -2, 2)
        MemberList:SetCallback('OnItemMenu', function(_, anchor, player)
            self:ToggleUnitMenu(anchor, player)
        end)
        MemberList:SetCallback('OnRefresh', function(MemberList)
            return self.BatchDeleteButton:SetEnabled(MemberList:GetItemCount() > 0)
        end)
        MemberList:SetCallback('OnGridClick_Notes', function(_, _, player)
            UI:CallInputDialog(L['修改备注'], function(result, text)
                if result then
                    self:SetPlayerNotes(player, text)
                end
            end, 'Notes', player:GetNotes(), 64, 260)
        end)
        MemberList:SetCallback('OnItemEnter', function(_, _, player)
            MainPanel:OpenRecentPlayerTooltip(player)
        end)
        MemberList:SetCallback('OnItemLeave', function()
            MainPanel:CloseTooltip()
        end)
        MemberList:RegisterFilter(function(player, ...)
            return player:Match(...)
        end)

        MemberList:Refresh()
    end

    self.ActivityDropdown  = ActivityDropdown
    self.MemberList        = MemberList
    self.BatchDeleteButton = BatchDeleteButton
    self.SearchInput       = SearchInput
    self.ClassDropdown     = ClassDropdown
    self.RoleDropdown      = RoleDropdown

    self:SetScript('OnShow', self.Refresh)
end

function RecentPanel:OnEnable()
    self:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED_packedPvp', 'LFG_LIST_AVAILABILITY_UPDATE')
end

function RecentPanel:Update()
    if not self.code then
        return
    end

    self.MemberList:SetItemList(Recent:GetRecentList(self.code))
    self.MemberList:Refresh()
end

function RecentPanel:SetActivity(code)
    self.code = code
    self:Refresh()
end

function RecentPanel:SetPlayerNotes(player, notes)
    notes = notes:trim()
    if notes == '' then
        notes = nil
    end

    player:SetNotes(notes)
    self:Refresh()
end

function RecentPanel:LFG_LIST_AVAILABILITY_UPDATE()
    self.ActivityDropdown:SetMenuTable(GetActivitesMenuTable(ACTIVITY_FILTER_OTHER))
end

function RecentPanel:BatchDelete()
    for i = 1, self.MemberList:GetItemCount() do
        local player = self.MemberList:GetItem(i)
        if player then
            player:GetManager():RemoveUnit(player)
        end
    end
end


StaticPopupDialogs['MEETINGSTONEFOEHN_COPY_USERNAME'] = {
    text = L['请按<|cff00ff00Ctrl+C|r>复制角色名称'],
    button1 = OKAY,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
    hideOnEscape = 1,
    hasEditBox = true,
    editBoxWidth = 260,
    -- 0是不限字数。弹窗框是共用的，12.1只在定义里带maxLetters时才设上限，不写就沿用上一个弹窗留下的。
    maxLetters = 0,
    -- 12.1的弹窗显示时不写输入框，得在这里按当前数据填，不然第一次打开是空框，之后显示的都是上一次的内容。
    OnShow = function(dialog, url)
        local editBox = dialog:GetEditBox()
        editBox:SetText(url)
        editBox:HighlightText()
        editBox:SetCursorPosition(0)
        editBox:SetFocus()
    end,
    EditBoxOnTextChanged = function(editBox, url)
        -- 关弹窗时暴雪会清空输入框（StaticPopup_OnHide），也会进这里，框已经不显示了，别再写回去抢焦点。
        if not editBox:IsVisible() then
            return
        end
        if editBox:GetText() ~= url then
            -- 上限靠maxLetters = 0放开，别在这里SetMaxBytes(nil)或SetMaxLetters(nil)，12.1不许传nil。
            editBox:SetText(url)
            editBox:HighlightText()
            editBox:SetCursorPosition(0)
            editBox:SetFocus()
        end
    end
}

function RecentPanel:ToggleUnitMenu(anchor, player)
    UI:ToggleMenu(anchor, {
        {
            isTitle = true,
            text = player:GetNameText(),
        },
        {
            text            = L['修改备注'],
            confirm         = L['修改备注'],
            confirmMaxBytes = 64,
            confirmInput    = 260,
            confirmDefault  = player:GetNotes(),
            func            = function(result, text)
                if result then
                    self:SetPlayerNotes(player, text)
                end
            end,
        },
        {
            text = L['复制角色名称'],
            func = function()
                if UI.native then
                    UI:CallUrlDialog(player:GetName(), L['请按<|cff00ff00Ctrl+C|r>复制角色名称'])
                else
                    StaticPopup_Show('MEETINGSTONEFOEHN_COPY_USERNAME', nil, nil, player:GetName())
                end
            end
        },
        {
            text = L['加入屏蔽'],
            -- 不看浏览页的过滤装没装好：存档照写，内存表由Profile:Block自己补建。
            func = function()
                Profile:Block(player:GetName(), Profile.BLOCK_RECENT, L['玩家'])
            end,
        },
        {
            text = L['添加好友'],
            func = function(result)
                BNSendFriendInvite(player:GetBattleTag())
            end,
            disabled = not player:GetBattleTag(),
        },
        {
            text = DELETE,
            confirm = L['你确定要删除这条记录吗？'],
            func = function(result)
                if result then
                    player:GetManager():RemoveUnit(player)
                    self:Refresh()
                end
            end
        },
        {
            text = CANCEL,
        }
    }, 'cursor')
end
