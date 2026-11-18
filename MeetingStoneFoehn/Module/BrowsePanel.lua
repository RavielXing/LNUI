BuildEnv(...)

BrowsePanel = Addon:NewModule(CreateFrame('Frame'), 'BrowsePanel', 'AceEvent-3.0', 'AceTimer-3.0')

BrowsePanel.IgnoreWithTitle, BrowsePanel.IgnoreWithLeader, BrowsePanel.IgnoreLeaderOnly = Profile:GetBlockMaps()

local HIDDEN_TITLE_TEXT = rawget(_G, 'CENSORED_LFG_GROUP_NAME') or L['招募内容已隐藏']

local activityNameShortCache = NewBoundedCache(300)

local SHORT_NAME_BY_GROUP = {
    [280] = L['塔扎维什：天街'],
    [281] = L['塔扎维什：宏图'],
    [316] = L['陨落'],
    [317] = L['崛起'],
}

local function ShortenActivityName(activeName, groupID)
    local short = groupID and SHORT_NAME_BY_GROUP[groupID]
    if short then
        return short
    end
    if not activeName or activeName == '' then return activeName end
    local cached = activityNameShortCache[activeName]
    if cached then return cached end
    local result = activeName
    result = string.gsub(result, "塔扎维什：索·莉亚的宏图", "塔扎维什：宏图")
    result = string.gsub(result, "塔扎维什：琳彩天街", "塔扎维什：天街")
    result = string.gsub(result, "葛拉克朗殞命之地 - 恆龍黎明", "殞命")
    result = string.gsub(result, "姆多茲諾高地 - 恆龍黎明", "高地")
    result = string.gsub(result, "迦拉克隆的陨落 - 永恒黎明", "陨落")
    result = string.gsub(result, "姆诺兹多的崛起 - 永恒黎明", "崛起")
    activityNameShortCache[activeName] = result
    return result
end

local WAR_MODE_MARK = '|A:pvptalents-warmode-swords:14:14|a '

local LEAVER_MARK = '|A:groupfinder-icon-leaver:16:16|a'

local statusIconCache = setmetatable({}, {__mode = 'k'})

local function ComputeStatusIcon(activity)
    if activity:IsUnusable() then
        return
    elseif activity:IsSelf() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0.25, 0.375, 0, 1
    elseif activity:IsInActivity() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0.375, 0.5, 0, 1
    elseif activity:IsApplication() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0.5, 0.625, 0, 1
    elseif activity:IsGoldLeader() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\GlodLeaderIcon]], 0.0, 1.0, 0, 1
    elseif activity:IsSilverLeader() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\SilverLeaderIcon]], 0.0, 1.0, 0, 1
    elseif activity:IsAnyFriend() then
        return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0, 0.125, 0, 1
    end
end

local function GetStatusIcon(activity)
    if not activity.GetRevision then
        return ComputeStatusIcon(activity)
    end

    local revision = activity:GetRevision()
    local generation = LfgService.groupGeneration
    local cache = statusIconCache[activity]
    if cache and cache.revision == revision and cache.generation == generation then
        return cache.icon, cache.left, cache.right, cache.top, cache.bottom
    end

    local icon, left, right, top, bottom = ComputeStatusIcon(activity)
    if not cache then
        cache = {}
        statusIconCache[activity] = cache
    end
    cache.revision, cache.generation = revision, generation
    cache.icon, cache.left, cache.right, cache.top, cache.bottom = icon, left, right, top, bottom
    return icon, left, right, top, bottom
end

local function IsPinnedActivity(activity)
    return type(activity) == 'table' and activity.GetSortPin and activity:GetSortPin() == 0
end

function BrowsePanel:ApplyFrozenPin()
    local list = self.ActivityList
    if not list or not list.SetFrozenItemPredicate then
        return
    end
    if Profile:GetExtra('PIN_APPLIED_GROUP') then
        list:SetFrozenItemPredicate(IsPinnedActivity)
        if list.SetScrollDividerPredicate then
            list:SetScrollDividerPredicate(nil)
        end
    else
        list:SetFrozenItemPredicate(nil)
        if list.SetScrollDividerPredicate then
            list:SetScrollDividerPredicate(IsPinnedActivity)
        end
    end
end

local filterRound = 0
local roundValues = {}

function BrowsePanel:RoundValue(key, compute)
    local round = self.filterRound
    if not round then
        return compute()
    end
    local slot = roundValues[key]
    if not slot then
        slot = {}
        roundValues[key] = slot
    end
    if slot.round ~= round then
        slot.round, slot.value = round, compute()
    end
    return slot.value
end

local function ComputeOwnFaction()
    if not Profile:GetSetting('ONLY_SHOW_SELF_GROUP') then
        return false
    end
    return UnitFactionGroup('player') == 'Alliance' and 1 or 0
end

function BrowsePanel:SetQuickJoin(enabled)
    Private_EnableQuickJoin = enabled == true
    MEETINGSTONE_UI_E_POINTS.QuickJoin = Private_EnableQuickJoin
end

local function InitActivityColumns(ActivityList)
    ActivityList:InitHeader({
        {
            key = '@',
            text = '@',
            style = 'ICON:20:20',
            width = 30,
            enableMouse = true,
            iconHandler = GetStatusIcon,
            sortHandler = ActivityList:GetSortHandler(),
        }, {
        key = 'Title',
        text = L['活动标题'],
        style = 'LEFT',
        width = 180,
        showHandler = function(activity)
            if activity:IsTitleHidden() then
                return HIDDEN_TITLE_TEXT, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b
            elseif activity:IsUnusable() then
                return activity:GetSummary(), GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
            elseif activity:IsAnyFriend() then
                return activity:GetSummary(), BATTLENET_FONT_COLOR.r, BATTLENET_FONT_COLOR.g,
                    BATTLENET_FONT_COLOR.b
            else
                return activity:GetSummary(), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b
            end
        end,
    }, {
        key = 'ActivityName',
        text = L['活动类型'],
        style = 'LEFT',
        width = 190,
        showHandler = function(activity)
            local activeName = ShortenActivityName(activity:GetName(), activity:GetGroupID())
            if activeName and activity:ShowsWarMode() then
                activeName = WAR_MODE_MARK .. activeName
            end
            if activity:IsUnusable() then
                return activeName, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
            elseif activity:IsAnyFriend() then
                return activeName, BATTLENET_FONT_COLOR.r, BATTLENET_FONT_COLOR.g,
                    BATTLENET_FONT_COLOR.b
            else
                return activeName, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b
            end
        end,
        sortHandler = function(activity)
            return activity:GetTypeSortValue()
        end,
        formatHandler = function(grid, activity)
            if activity:IsDelisted() or activity:IsApplication() then
                grid:GetParent():SetSelectable(false)

                if activity == ActivityList:GetSelectedItem() then
                    ActivityList:SetSelected(nil)
                end
            else
                grid:GetParent():SetSelectable(true)
            end
        end,
    },
        {
            key = 'MemberRole',
            text = L['成员'],
            width = 135,
            class = Addon:GetClass('MemberDisplay'),
            formatHandler = function(grid, activity)
                grid:SetActivity(activity)
            end,
            sortHandler = function(activity)
                return activity:GetMaxMembers() - activity:GetNumMembers()
            end,
        },
        {
            key = 'ItemLeave',
            text = L['要求'],
            width = 85,
            textHandler = function(activity)
                local itemLevel = activity:GetItemLevel()
                local score = activity:GetRequiredScore()
                if issecretvalue(itemLevel) then itemLevel = 0 end
                if issecretvalue(score) then score = 0 end
                if itemLevel == 0 and score == 0 then
                    return NONE, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
                end
                local unusable = activity:IsUnusable()
                if issecretvalue(unusable) then unusable = false end
                local scoreText = score > 0 and format(L['%d分'], score) or nil
                if unusable then
                    local text = itemLevel > 0 and floor(itemLevel) or nil
                    text = scoreText and (text and text .. '/' .. scoreText or scoreText) or text
                    return text, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
                end
                local text
                if itemLevel > 0 then
                    local color = activity:IsItemLevelValid() and GREEN_FONT_COLOR or RED_FONT_COLOR
                    text = color:WrapTextInColorCode(floor(itemLevel))
                end
                if scoreText then
                    local color = activity:IsRequiredScoreValid() and GREEN_FONT_COLOR or RED_FONT_COLOR
                    scoreText = color:WrapTextInColorCode(scoreText)
                    text = text and text .. '/' .. scoreText or scoreText
                end
                return text
            end,
            sortHandler = function(activity)
                local itemLevel, score = activity:GetItemLevel(), activity:GetRequiredScore()
                if issecretvalue(itemLevel) then itemLevel = 0 end
                if issecretvalue(score) then score = 0 end
                return (0xFFFF - itemLevel) * 0x10000 + (0xFFFF - score)
            end,
        }, {
        key = 'Leader',
        text = L['团长'],
        style = 'LEFT',
        width = 100,
        showHandler = function(activity)
            local rstColor = HIGHLIGHT_FONT_COLOR
            local text = (activity:GetLeaderShort() or '')

            if activity:IsUnusable() then
                rstColor = GRAY_FONT_COLOR
                text = activity:GetLeaderShort()
            elseif Profile:GetEnableLeaderColor() then
                local class
                if activity.GetLeaderClass then class = activity:GetLeaderClass() end
                if class and RAID_CLASS_COLORS[class] then
                    rstColor = RAID_CLASS_COLORS[class]
                end
            end
            if text and FollowList.IsFollowed(activity:GetLeader()) then
                text = FollowList.MARK .. text
            end

            return text, rstColor.r, rstColor.g, rstColor.b
        end,
    }, {
        key = 'LeaderScore',
        text = L['分数'],
        width = 50,
        textHandler = function(activity)
            if activity:IsArenaActivity() then
                local pvpRating = activity:GetLeaderPvpRating()
                if issecretvalue(pvpRating) or pvpRating == 0 then
                    return NONE, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
                else
                    local unusable = activity:IsUnusable()
                    if issecretvalue(unusable) then unusable = false end
                    local color = unusable and GRAY_FONT_COLOR or activity:IsPvPRatingValid() and
                        GREEN_FONT_COLOR or RED_FONT_COLOR
                    return floor(pvpRating), color.r, color.g, color.b
                end
            else
                local score = activity:GetLeaderScore()
                if issecretvalue(score) or not score or score == 0 then
                    return NONE, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
                else
                    local r, g, b = GetDungeonScoreRarityRGB(score)
                    return score, r, g, b
                end
            end
        end,
        sortHandler = function(activity)
            if activity:IsArenaActivity() then
                local pvpRating = activity:GetLeaderPvpRating()
                if issecretvalue(pvpRating) then pvpRating = 0 end
                return 0xFFFF - pvpRating
            else
                local score = activity:GetLeaderScore()
                if issecretvalue(score) then score = 0 end
                return 0xFFFF - score
            end
        end,
    }, {
        key = 'Special',
        text = L['特殊'],
        width = 40,
        enableMouse = true,
        textHandler = function(activity)
            if activity:GetCategoryID() == 2 and activity:HasLeaver() then
                return LEAVER_MARK
            elseif activity:IsAutoAccept() then
                local unusable = activity:IsUnusable()
                if issecretvalue(unusable) then unusable = false end
                local color = unusable and GRAY_FONT_COLOR or LIGHTBLUE_FONT_COLOR
                return L['自动'], color.r, color.g, color.b
            end
            return ''
        end,
    }, {
        key = 'Summary',
        text = L['说明'],
        width = 224,
        class = Addon:GetClass('SummaryGrid'),
        formatHandler = function(grid, activity)
            grid:SetActivity(activity)
        end,
    },
    }, 'CENTER')
end

local function InitActivityListCallbacks(self, ActivityList)
    local defaultSortHandler = ActivityList:GetSortHandler()
    local function ResetSort()
        if ActivityList:GetSortHandler() ~= defaultSortHandler or ActivityList:GetSortDesc() then
            ActivityList:SetSortHandler(defaultSortHandler)
        end
    end
    for _, button in ipairs(ActivityList:GetHeaderButtons()) do
        local leftClick = button:GetScript('OnClick')
        button:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
        button:SetScript('OnClick', function(button, mouseButton, ...)
            if mouseButton == 'RightButton' then
                ResetSort()
            elseif leftClick then
                leftClick(button, mouseButton, ...)
            end
        end)
    end

    ActivityList:SetCallback('OnItemDecline', function(_, _, activity)
        C_LFGList.CancelApplication(activity:GetID())
    end)
    ActivityList:SetCallback('OnSelectChanged', function(_, _, activity)
        self:UpdateSignUpButton(activity)
    end)
    ActivityList:SetCallback('OnItemMouseDown', function(_, _, activity)
        self.pressedBefore = self.pressedLast
        self.pressedLast = activity or false
    end)
    ActivityList:SetCallback('OnItemDoubleClick', function(_, _, activity)
        if MEETINGSTONE_UI_DB.MODIFIER_BLOCK and (IsControlKeyDown() or IsShiftKeyDown()) then
            return
        end
        if not Private_EnableQuickJoin or not activity then
            return
        end
        if self.pressedBefore ~= activity or self.pressedLast ~= activity then
            Restriction:NotifyBlocked(L['列表刚刷新，这一行换了队伍，请重新双击'])
            return
        end
        self:QuickApply(activity)
    end)
    ActivityList:SetCallback('OnRefresh', function(ActivityList)
        local shownCount = ActivityList:GetShownCount()
        local frozenCount = ActivityList:GetFrozenItemCount()
        if shownCount > 0 then
            self.NoResultBlocker:SetPoint('TOP', ActivityList:GetButton(shownCount), 'BOTTOM')
        elseif frozenCount > 0 then
            self.NoResultBlocker:SetPoint('TOP', ActivityList:GetFrozenItemButton(frozenCount), 'BOTTOM')
        else
            self.NoResultBlocker:SetPoint('TOP')
        end
        self:UpdateActivityTotals()
        self:UpdateFilteredHint()
    end)
    ActivityList:SetCallback('OnItemEnter', function(_, button, activity)
        MainPanel:QueueActivityTooltip(button, activity)
    end)
    ActivityList:SetCallback('OnItemLeave', function()
        MainPanel:CloseTooltip()
    end)
    ActivityList:SetCallback('OnItemMenu', function(_, itemButton, activity)
        self:ToggleActivityMenu(itemButton, activity)
    end)
    ActivityList:SetCallback('OnGridEnter_@', function(_, button, activity)
        if not (activity:IsSelf() or
                activity:IsInActivity() or
                activity:IsApplication()) then
            if activity:IsGoldLeader() then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['金牌导师'], 1.0, 1.0, 1.0)
                GameTooltip:Show()
            elseif activity:IsSilverLeader() then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['银牌导师'], 1.0, 1.0, 1.0)
                GameTooltip:Show()
            end
        end
    end)
    ActivityList:SetCallback('OnGridLeave_@', GameTooltip_Hide)
    ActivityList:SetCallback('OnGridEnter_Special', function(_, cell, activity)
        if activity:GetCategoryID() == 2 and activity:HasLeaver() then
            MainPanel.leaverTooltipCell = cell
            MainPanel:CancelActivityTooltipQueue()
            MainPanel:CancelTooltipHide()
            GameTooltip_Hide()
            local tip = MainPanel.GameTooltip
            tip:SetOwner(cell, 'ANCHOR_RIGHT')
            tip:SetText(L['队伍包含逃兵'])
            tip:Show()
            tip.__msId, tip.__msActivity = nil, nil
        end
    end)
    ActivityList:SetCallback('OnGridLeave_Special', function(_, cell, activity)
        if activity:GetCategoryID() == 2 and activity:HasLeaver() then
            MainPanel.leaverTooltipCell = nil
            local tip = MainPanel.GameTooltip
            tip:Hide()
            tip.__msId, tip.__msActivity = nil, nil
            local row = cell:GetParent()
            if row and row.isEntered then
                MainPanel:QueueActivityTooltip(row, activity)
            end
        end
    end)
end

local function CreateActivityList(self)
    local ActivityList = UI:GetClass('DataGridView'):New(self)
    do
        ActivityList:SetAllPoints(self)
        ActivityList:SetItemHighlightWithoutChecked(true)
        ActivityList:SetItemHeight(32)
        ActivityList:SetItemSpacing(0)
        ActivityList:SetItemClass(Addon:GetClass('BrowseItem'))
        ActivityList:SetSelectMode('RADIO')
        ActivityList:SetScrollStep(9)
        ActivityList:SetItemList(LfgService:GetActivityList())
        ActivityList:SetSortHandler(function(activity)
            return activity:BaseSortHandler()
        end)
        ActivityList:RegisterFilter(function(activity, ...)
            local isFilteFaction = true
            local ownFaction = self:RoundValue('ownFaction', ComputeOwnFaction)
            if ownFaction then
                isFilteFaction = ownFaction == activity:GetLeaderFactionGroup()
            end
            return isFilteFaction and activity:Match(...)
        end)
        local baseUpdateFilter = ActivityList.UpdateFilter
        ActivityList.UpdateFilter = function(list, ...)
            filterRound = filterRound + 1
            self.filterRound = filterRound
            baseUpdateFilter(list, ...)
            self.filterRound = nil
        end
        InitActivityColumns(ActivityList)
        ActivityList:SetHeaderPoint('BOTTOMLEFT', ActivityList, 'TOPLEFT', -2, 2)

        InitActivityListCallbacks(self, ActivityList)
    end
    return ActivityList
end

local function CreateResultBlockers(self, ActivityList)
    local SearchingBlocker = CreateFrame('Frame', nil, self)
    do
        SearchingBlocker:Hide()
        SearchingBlocker:SetAllPoints(self)
        SearchingBlocker:SetScript('OnShow', function()
            ActivityList:GetScrollChild():Hide()
            self.FilteredBlocker:Hide()
        end)
        SearchingBlocker:SetScript('OnHide', function()
            ActivityList:GetScrollChild():Show()
        end)

        local Spinner = CreateFrame('Frame', nil, SearchingBlocker, 'LoadingSpinnerTemplate')
        do
            Spinner:SetPoint('CENTER')
            Spinner.Anim:Play()
        end

        local Label = SearchingBlocker:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
        do
            Label:SetPoint('BOTTOM', Spinner, 'TOP')
            Label:SetText(SEARCHING)
        end
    end

    local NoResultBlocker = CreateFrame('Frame', nil, self)
    do
        NoResultBlocker:SetPoint('BOTTOMLEFT')
        NoResultBlocker:SetPoint('BOTTOMRIGHT')
        NoResultBlocker:SetPoint('TOP')
        NoResultBlocker:Hide()

        local Label = NoResultBlocker:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
        do
            Label:SetPoint('CENTER', 0, 20)
        end

        local Button = CreateFrame('Button', nil, NoResultBlocker, 'UIPanelButtonTemplate')
        do
            Button:SetPoint('CENTER', 0, -20)
            Button:SetSize(120, 22)
            Button:SetText(L['创建活动'])
            Button:SetScript('OnClick', function()
                CreatePanel:OpenFor(self.ActivityDropdown:GetValue())
            end)
        end

        NoResultBlocker.Label = Label
        NoResultBlocker.Button = Button
    end

    local FilteredBlocker = CreateFrame('Frame', nil, self)
    do
        FilteredBlocker:SetAllPoints(self)
        FilteredBlocker:Hide()

        local Label = FilteredBlocker:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
        do
            Label:SetPoint('CENTER', 0, 20)
        end

        FilteredBlocker.Label = Label
    end
    return SearchingBlocker, NoResultBlocker, FilteredBlocker
end

local function CreateSignUpButtons(self)
    local SignUpButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        UI:Embed(SignUpButton, 'Tooltip')
        SignUpButton:SetTooltipAnchor('ANCHOR_TOP')
        SignUpButton:SetSize(120, 22)
        SignUpButton:SetPoint('BOTTOM', MainPanel, 'BOTTOM', 0, 4)
        SignUpButton:SetText(L['申请加入'])
        SignUpButton:Disable()
        SignUpButton:SetMotionScriptsWhileDisabled(true)
        SignUpButton:SetScript('OnClick', function()
            self:SignUp(self.ActivityList:GetSelectedItem())
        end)
        SignUpButton:SetScript('OnShow', function()
            self:UpdateSignUpButton(self.ActivityList:GetSelectedItem())
        end)
        MagicButton_OnLoad(SignUpButton)
    end

    local QuestCreateButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        QuestCreateButton:SetSize(120, 22)
        QuestCreateButton:SetPoint('BOTTOM', LFGListFrame.SearchPanel.SearchBox, 'TOP', 0, 6)
        QuestCreateButton:SetText(L['按任务建队'])
        QuestCreateButton:Hide()
        QuestCreateButton:SetScript('OnClick', function()
            local quest = self:GetQuestSearch()
            if quest then
                CreatePanel:OpenQuestCreate(quest)
            end
        end)
    end
    return SignUpButton, QuestCreateButton
end

local function CreateActivityDropdown(self)
    local ActivityLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    do
        ActivityLabel:SetPoint('TOPLEFT', MainPanel, 'TOPLEFT', 70, -30)
        ActivityLabel:SetText(L['活动类型'])
    end

    local ActivityDropdown = UI:GetClass('Dropdown'):New(self)
    do
        ActivityDropdown:SetPoint('TOPLEFT', ActivityLabel, 'BOTTOMLEFT', 0, -5)
        ActivityDropdown:SetSize(170, 26)
        ActivityDropdown:SetMaxItem(20)
        ActivityDropdown:SetDefaultValue(0)
        ActivityDropdown:SetDefaultText(L['请选择活动类型'])
        ActivityDropdown:SetCallback('OnSelectChanged', function(_, data, ...)
            self:SendMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED')
            if not self:InSet() then
                self:SetQuestSearch(nil)
                if data.value then
                    Profile:SetLastSearchCode(data.value)
                end
                if data.activityId then
                    C_LFGList.SetSearchToActivity(data.activityId)
                    self:StartSet()
                    self.ActivityDropdown:SetValue(data.value)
                    self:EndSet()
                else
                    C_LFGList.ClearSearchTextFields()
                    self:DoSearch()
                end
            end
        end)
    end
    return ActivityDropdown
end

local function CreateAdvFilterPanel(self, ActivityList)
    local AdvFilterPanel = CreateFrame('Frame', nil, self, 'SimplePanelTemplate')
    do
        UI:Embed(AdvFilterPanel, 'Refresh')
        AdvFilterPanel:SetSize(260, 400)
        AdvFilterPanel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', -2, -30)
        AdvFilterPanel:SetFrameLevel(ActivityList:GetFrameLevel() + 5)
        AdvFilterPanel:EnableMouse(true)
        AdvFilterPanel:Hide()

        local closeButton = CreateFrame('Button', nil, AdvFilterPanel, 'UIPanelCloseButton')
        do
            closeButton:SetPoint('TOPRIGHT', 0, -1)
        end

        local Label = AdvFilterPanel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
        do
            Label:SetPoint('TOPLEFT', 5, -10)
            Label:SetText(L['通用过滤'])
        end
    end

    local filters = {
        { key = 'ItemLevel',     text = L['要求装备等级'],         min = 0, max = 999,  step = 10 },
        { key = 'RequiredScore', text = L['要求分数'],             min = 0, max = 5000, step = 1 },
        { key = 'Age',           text = L['队伍创建时长（分钟）'], min = 0, max = 1440, step = 10 },
        { key = 'Members',       text = L['队伍总人数'],           min = 0, max = 40,   step = 1 },
    }

    local function RefreshFilter()
        local item = self.ActivityDropdown:GetItem()
        if not self.inUpdateFilters and item and item.categoryId then
            Profile:SetFilters(item.categoryId, self:GetFilters())
        end
    end

    for i, v in ipairs(filters) do
        local Box = Addon:GetClass('FilterBox'):New(AdvFilterPanel.Inset)
        Box.Check:SetText(v.text)
        Box.MinBox:SetMinMaxValues(v.min, v.max)
        Box.MaxBox:SetMinMaxValues(v.min, v.max)
        Box.MinBox:SetValueStep(v.step)
        Box.MaxBox:SetValueStep(v.step)
        Box.key = v.key
        Box:SetCallback('OnChanged', RefreshFilter)

        if i == 1 then
            Box:SetPoint('TOPLEFT', 10, -10)
            Box:SetPoint('TOPRIGHT', -10, -10)
        else
            Box:SetPoint('TOPLEFT', self.filters[i - 1], 'BOTTOMLEFT')
            Box:SetPoint('TOPRIGHT', self.filters[i - 1], 'BOTTOMRIGHT')
        end

        table.insert(self.filters, Box)
    end

    local declinedCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        declinedCheckBox:SetSize(24, 24)
        declinedCheckBox:SetPoint('TOPLEFT', self.filters[#self.filters], 'BOTTOMLEFT')
        declinedCheckBox:SetText(L['过滤已拒绝队伍'])
        UI:Embed(declinedCheckBox, 'Tooltip')
        declinedCheckBox:SetTooltip(L['过滤已拒绝队伍'], L['隐藏我申请过、被队长拒绝了的队伍，所有活动类型都生效。'])
        declinedCheckBox:SetTooltipAnchor('ANCHOR_RIGHT')
        declinedCheckBox:SetScript('OnClick', function()
            Profile:SetExtra('HIDE_DECLINED', declinedCheckBox:GetChecked() and true or false)
        end)
        AdvFilterPanel:HookScript('OnShow', function()
            declinedCheckBox:SetChecked(Profile:GetExtra('HIDE_DECLINED') == true)
        end)
    end

    local describedCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        describedCheckBox:SetSize(24, 24)
        describedCheckBox:SetPoint('TOPLEFT', declinedCheckBox, 'BOTTOMLEFT')
        describedCheckBox:SetText(L['过滤所有写了说明的队伍'])
        UI:Embed(describedCheckBox, 'Tooltip')
        describedCheckBox:SetTooltip(L['过滤所有写了说明的队伍'],
            L['所有写了说明的队伍都会被屏蔽，开启后可以过滤大量广告队，但是肯定会误伤部分正常队伍'])
        describedCheckBox:SetTooltipAnchor('ANCHOR_RIGHT')
        describedCheckBox:SetScript('OnClick', function()
            Profile:SetExtra('HIDE_DESCRIBED', describedCheckBox:GetChecked() and true or false)
        end)
        AdvFilterPanel:HookScript('OnShow', function()
            describedCheckBox:SetChecked(Profile:GetExtra('HIDE_DESCRIBED') == true)
        end)
    end

    local initialSpecCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        initialSpecCheckBox:SetSize(24, 24)
        initialSpecCheckBox:SetPoint('TOPLEFT', describedCheckBox, 'BOTTOMLEFT')
        initialSpecCheckBox:SetText(L['过滤所有包含初始职业的队伍'])
        UI:Embed(initialSpecCheckBox, 'Tooltip')
        initialSpecCheckBox:SetTooltip(L['过滤所有包含初始职业的队伍'],
            L['队伍里只要有人还没选专精（客户端显示“初始”）就隐藏这支队伍，所有活动类型都生效。'])
        initialSpecCheckBox:SetTooltipAnchor('ANCHOR_RIGHT')
        initialSpecCheckBox:SetScript('OnClick', function()
            Profile:SetExtra('HIDE_INITIAL_SPEC', initialSpecCheckBox:GetChecked() and true or false)
        end)
        AdvFilterPanel:HookScript('OnShow', function()
            initialSpecCheckBox:SetChecked(Profile:GetExtra('HIDE_INITIAL_SPEC') == true)
        end)
    end

    local showGroupCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        showGroupCheckBox:SetSize(24, 24)
        showGroupCheckBox:SetPoint('TOPLEFT', initialSpecCheckBox, 'BOTTOMLEFT')
        showGroupCheckBox:SetText(L['仅展示本阵营队伍'])
        showGroupCheckBox:SetChecked(not not Profile:GetSetting("ONLY_SHOW_SELF_GROUP"))
        showGroupCheckBox:SetScript("OnClick", function()
            Profile:SetSetting("ONLY_SHOW_SELF_GROUP", showGroupCheckBox:GetChecked())
            self:UpdateFilters()
        end)
    end

    local ResetFilterButton = CreateFrame('Button', nil, AdvFilterPanel, 'UIPanelButtonTemplate')
    do
        ResetFilterButton:SetSize(160, 22)
        ResetFilterButton:SetPoint('BOTTOM', AdvFilterPanel, 'BOTTOM', 0, 3)
        ResetFilterButton:SetText(RESET)
        ResetFilterButton:SetScript('OnClick', function()
            self:ResetFilters(RefreshFilter)
        end)
    end
    return AdvFilterPanel, ResetFilterButton
end

local function CreateToolbarButtons(self)
    local RefreshButton = Addon:GetClass('RefreshButton'):New(self)
    do
        RefreshButton:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -90, -38)
        RefreshButton:SetTooltip(LFG_LIST_SEARCH_AGAIN)
        RefreshButton:SetScript('OnClick', function()
            self:DoSearch()
        end)
        RefreshButton:HookScript('OnEnable', function(RefreshButton)
            RefreshButton:SetScript('OnUpdate', nil)
            RefreshButton:SetText(REFRESH)
            RefreshButton.shownSeconds = nil
        end)
        RefreshButton:HookScript('OnDisable', function(RefreshButton)
            RefreshButton.shownSeconds = nil
            RefreshButton:SetScript('OnUpdate', RefreshButton.OnUpdate)
        end)
        RefreshButton.OnUpdate = function(RefreshButton, elasped)
            local seconds = ceil(self:TimeLeft(self.disableRefreshTimer))
            if seconds ~= RefreshButton.shownSeconds then
                RefreshButton.shownSeconds = seconds
                RefreshButton:SetText(format(D_SECONDS, seconds))
            end
        end
    end

    local AdvButton = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate')
    do
        AdvButton:SetSize(83, 31)
        AdvButton:SetPoint('LEFT', RefreshButton, 'RIGHT', 0, 0)
        AdvButton:SetText(L['通用过滤'])
        AdvButton:SetNormalFontObject('GameFontNormal')
        AdvButton:SetHighlightFontObject('GameFontHighlight')
        AdvButton:SetDisabledFontObject('GameFontDisable')
        local text = AdvButton:GetFontString()
        if text then
            text:ClearAllPoints()
            text:SetPoint('CENTER', 0, 0)
        end
        AdvButton:SetScript('OnClick', function()
            self.AdvFilterPanel:SetShown(not self.AdvFilterPanel:IsShown())
        end)
    end
    return RefreshButton, AdvButton
end

local function CreateFooter(self)
    local ActivityTotals = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightRight')
    do
        ActivityTotals:SetPoint('BOTTOMRIGHT', MainPanel, -20, 7)
        ActivityTotals:SetFormattedText(L['活动总数：%d/%d'], 0, 0)
    end

    local IconSummary = CreateFrame('Button', nil, self)
    do
        IconSummary:SetSize(50, 20)
        IconSummary:SetPoint('BOTTOMLEFT', MainPanel, 10, 5)

        local icon = IconSummary:CreateTexture(nil, 'OVERLAY')
        do
            icon:SetSize(20, 20)
            icon:SetPoint('LEFT')
            icon:SetTexture([[Interface\AddOns\MeetingStoneFoehn\Media\Icons]])
            icon:SetTexCoord(0, 32 / 256, 0, 1)
        end

        local label = IconSummary:CreateFontString(nil, 'OVERLAY')
        do
            label:SetPoint('LEFT', icon, 'RIGHT', 2, 0)
        end

        IconSummary:SetFontString(label)
        IconSummary:SetNormalFontObject('GameFontHighlightSmall')
        IconSummary:SetHighlightFontObject('GameFontNormalSmall')
        IconSummary:SetText(L['图示'])
        IconSummary:SetScript('OnEnter', function(button)
            GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
            GameTooltip:SetText(L['图示'])
            GameTooltip:AddLine(
                format([[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:64:96:0:32|t %s]],
                    L['我的活动']), 1, 1, 1)
            GameTooltip:AddLine(format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:96:128:0:32|t %s]],
                L['已加入活动']), 1, 1, 1)
            GameTooltip:AddLine(format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:128:160:0:32|t %s]],
                L['申请中活动']), 1, 1, 1)
            local title = format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\GlodLeaderIcon:20:20:0:0:128:128:0:128:0:128|t %s]],
                L['金牌导师'])
            GameTooltip:AddLine(title, 1, 1, 1)
            GameTooltip:AddLine(format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\SilverLeaderIcon:20:20:0:0:128:128:0:128:0:128|t %s]],
                L['银牌导师']), 1, 1, 1)
            GameTooltip:AddLine(format([[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:0:32:0:32|t %s]],
                L['好友或公会成员参与的活动']), 1, 1, 1)
            if Addon.FanList.Enabled() then
                GameTooltip:AddLine(format([[|TInterface\AddOns\MeetingStoneFoehn\Media\laonong.tga:20:20:0:0:256:256:0:256:0:256|t %s]],
                    L['老农粉丝参与的活动']), 1, 1, 1)
            end
            GameTooltip:Show()
        end)
        IconSummary:SetScript('OnLeave', GameTooltip_Hide)
    end
    return ActivityTotals
end

local function RegisterListEvents(self)
    self:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED')

    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED')
    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_RESULT_UPDATED')
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED')
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')

    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED_packedPvp', 'LFG_LIST_AVAILABILITY_UPDATE')

    self:RegisterMessage('MEETINGSTONE_FILTERS_UPDATE', 'UpdateFilters')

    self:RegisterMessage('MEETINGSTONE_OPEN')

    self:RegisterMessage('MEETINGSTONE_FOLLOW_CHANGED', function()
        self.ActivityList:Refresh()
    end)
    self:RegisterMessage('MEETINGSTONE_BLOCK_CHANGED', function()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end)
    local LIST_EXTRA = {
        FILTER_TANK = true, FILTER_HEALTH = true, FILTER_DAMAGE = true, FILTER_JOB = true, FILTER_MULTY = true,
        SCORE = true, HIDE_DECLINED = true, HIDE_DESCRIBED = true, HIDE_INITIAL_SPEC = true,
    }
    self:RegisterMessage('MEETINGSTONE_EXTRA_CHANGED', function(_, key)
        if key == 'PIN_APPLIED_GROUP' then
            self:ApplyFrozenPin()
            return
        end
        if LIST_EXTRA[key] then
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
            self:ServerFilterChanged()
        end
    end)
end

function BrowsePanel:OnInitialize()
    MainPanel:RegisterPanel(L['查找活动'], self, 5, 100)

    self.filters = {}

    local ActivityList = CreateActivityList(self)
    local SearchingBlocker, NoResultBlocker, FilteredBlocker = CreateResultBlockers(self, ActivityList)
    local SignUpButton, QuestCreateButton = CreateSignUpButtons(self)
    local ActivityDropdown = CreateActivityDropdown(self)
    local AdvFilterPanel, ResetFilterButton = CreateAdvFilterPanel(self, ActivityList)
    local RefreshButton, AdvButton = CreateToolbarButtons(self)

    self:SetQuickJoin(Profile:GetGlobalOption('quickJoin') == true)
    self:InitAutoJoin()

    local ActivityTotals = CreateFooter(self)

    local SearchBox, AutoCompleteFrame, ChooseAutoCompleteItem = self:CreateSearchAutoComplete()

    self.AutoCompleteFrame = AutoCompleteFrame
    self.ActivityList = ActivityList
    self:ApplyFrozenPin()
    self.ActivityDropdown = ActivityDropdown
    self.SignUpButton = SignUpButton
    self.QuestCreateButton = QuestCreateButton
    self.SearchingBlocker = SearchingBlocker
    self.NoResultBlocker = NoResultBlocker
    self.FilteredBlocker = FilteredBlocker
    self.ActivityTotals = ActivityTotals
    self.RefreshButton = RefreshButton
    self.AdvFilterPanel = AdvFilterPanel
    self.AdvButton = AdvButton
    self.SearchBox = SearchBox
    self.ResetFilterButton = ResetFilterButton

    RegisterListEvents(self)

    self:SetScript('OnShow', self.OnShow)
    self:SetScript('OnHide', self.OnHide)

    self:HookSearchBoxScripts(SearchBox, ChooseAutoCompleteItem)
end

function BrowsePanel:OnShow()
    self:ReclaimSearchBox()
end

function BrowsePanel:OnHide()
    self:ReleaseSearchBox()
    MainPanel.leaverTooltipCell = nil
end

function BrowsePanel:OnEnable()
    if self.ActivityList and self.ActivityList.SetChangeTokenFunc then
        local panel = self
        self.ActivityList:SetChangeTokenFunc(function()
            return panel:GetListChangeToken()
        end)
    end
    self:UpdateFilters()
end

function BrowsePanel:MEETINGSTONE_LFG_DATALOCK_RELEASED()
    if not LfgService.skippedFullList then
        return
    end
    LfgService.skippedFullList = nil
    if MainPanel:IsVisible() then
        self.autoSearching = true
        self:Search()
        self.autoSearching = nil
    end
end

function BrowsePanel:LFG_LIST_AVAILABILITY_UPDATE()
    self.autoSearching = true
    self.ActivityDropdown:SetMenuTable(GetActivitesMenuTable(ACTIVITY_FILTER_BROWSE))
    self.ActivityDropdown:SetValue(Profile:GetLastSearchCode())
    if self.searchWanted and MainPanel:IsVisible() then
        self:DoSearch()
    end
    self.autoSearching = nil
end

local LIST_REFRESH_DELAY = 0.15

function BrowsePanel:MEETINGSTONE_ACTIVITIES_RESULT_UPDATED()
    if self.listRefreshTimer then
        return
    end
    self.listRefreshTimer = self:ScheduleTimer('RefreshActivityList', LIST_REFRESH_DELAY)
end

function BrowsePanel:RefreshActivityList()
    self.listRefreshTimer = nil
    local list = self.ActivityList
    local token = list:GetChangeToken()
    if token ~= nil and token == list:GetLastChangeToken() then
        return
    end
    self.ActivityList:Refresh()
end

local THROTTLE_COOLDOWNS = { 5, 10, 20, 40, 60 }
local THROTTLE_RESET_SECONDS = 15

function BrowsePanel:MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED(event, isFailed, reason)
    self.lastReceived = time()
    local throttled = isFailed and reason == 'throttled'
    if throttled then
        self:StartThrottleCooldown()
    elseif not isFailed then
        self.throttleCount = nil
        self.lastThrottleAt = nil
    end
    if self:ClearSearchInFlight() and self:DoSearch() then
        return
    end
    self.SearchingBlocker:Hide()

    local resultCount = LfgService:GetActivityCount()

    if Restriction:IsRestricted() and resultCount == 0 then
        self:ShowRestrictionBlocker()
    else
        self.restrictionBlockerShown = nil
        self.NoResultBlocker:SetShown(resultCount == 0)
        self.NoResultBlocker.Label:SetText(isFailed and [[|TInterface\DialogFrame\UI-Dialog-Icon-AlertNew:30|t  ]] ..
            (throttled and L['搜索过于频繁，请稍后再试'] or LFG_LIST_SEARCH_FAILED) or LFG_LIST_NO_RESULTS_FOUND)
        self.NoResultBlocker.Button:SetShown(not isFailed)
    end
    self.ActivityList:Refresh()
end

function BrowsePanel:MEETINGSTONE_OPEN()
    if not self.throttleCooldown then
        if self.disableRefreshTimer then
            self:CancelTimer(self.disableRefreshTimer)
            self.disableRefreshTimer = nil
        end
        self.RefreshButton:Enable()
    end
    if not self.ActivityDropdown:GetMenuTable() then
        C_LFGList.RequestAvailableActivities()
    end
    if not self.searchWanted and not LfgService:IsDirty() and self.lastReceived and time() - self.lastReceived < 300 then
        return
    end
    self.autoSearching = true
    self:DoSearch()
    self.autoSearching = nil
end

function BrowsePanel:UpdateActivityTotals()
    if Restriction:IsRestricted() then
        self.ActivityTotals:SetFormattedText(L['活动总数：%d/%d'] .. '  |cffffd200%s|r',
            self.ActivityList:GetItemCount(), LfgService:GetActivityCount(), L['受限·暂停'])
    else
        self.ActivityTotals:SetFormattedText(L['活动总数：%d/%d'],
            self.ActivityList:GetItemCount(), LfgService:GetActivityCount())
    end
end

function BrowsePanel:UpdateFilteredHint()
    local total = LfgService:GetActivityCount()
    local show = total > 0 and self.ActivityList:GetItemCount() == 0
        and not self.SearchingBlocker:IsShown() and not self.NoResultBlocker:IsShown()
        and not Restriction:IsRestricted()
    if show then
        self.FilteredBlocker.Label:SetFormattedText(L['当前过滤条件下没有队伍（%d支被过滤）'], total)
    end
    self.FilteredBlocker:SetShown(show)
end

function BrowsePanel:ShowRestrictionBlocker()
    self.restrictionBlockerShown = true
    self.FilteredBlocker:Hide()
    self.NoResultBlocker.Label:SetText([[|TInterface\DialogFrame\UI-Dialog-Icon-AlertNew:30|t  ]] ..
        L['当前场景游戏限制了插件读取队伍信息，暂时拿不到队伍列表'])
    self.NoResultBlocker.Button:Hide()
    self.NoResultBlocker:Show()
end

function BrowsePanel:UpdateRestrictionHint()
    self:UpdateActivityTotals()
    if self.ActivityList:GetItemCount() == 0 then
        self:ShowRestrictionBlocker()
    end
end

function BrowsePanel:MEETINGSTONE_RESTRICTION_CHANGED(_, restricted)
    if restricted then
        if self:ClearSearchInFlight() then
            self.searchWanted = true
        end
        self.SearchingBlocker:Hide()
        self:UpdateRestrictionHint()
    else
        if LfgService.skippedFullList then
            LfgService.skippedFullList = nil
            self.NoResultBlocker:Hide()
            self.NoResultBlocker.Button:Show()
            if MainPanel:IsVisible() then
                self:DoSearch()
            end
        end
        if self.searchWanted and MainPanel:IsVisible() then
            self:DoSearch()
        end
        if self.restrictionBlockerShown then
            self.restrictionBlockerShown = nil
            if self.NoResultBlocker:IsShown() then
                self.NoResultBlocker.Label:SetText(LFG_LIST_NO_RESULTS_FOUND)
                self.NoResultBlocker.Button:Show()
                self.NoResultBlocker:SetShown(self.lastReceived ~= nil and LfgService:GetActivityCount() == 0)
            end
        end
        self:UpdateActivityTotals()
    end
end

function BrowsePanel:CheckSignUpStatus(activity, noCheckActivity)
    local numApplications, numActiveApplications = C_LFGList.GetNumApplications()
    local messageApply = LFGListUtil_GetActiveQueueMessage(true)
    local availTank, availHealer, availDPS = C_LFGList.GetAvailableRoles()
    if messageApply then
        return false, messageApply
    elseif not LFGListUtil_IsAppEmpowered() then
        return false, LFG_LIST_APP_UNEMPOWERED
    elseif IsInGroup(LE_PARTY_CATEGORY_HOME) and C_LFGList.IsCurrentlyApplying() then
        return false, LFG_LIST_APP_CURRENTLY_APPLYING
    elseif numActiveApplications >= MAX_LFG_LIST_APPLICATIONS then
        local canReplace = GetNumGroupMembers(LE_PARTY_CATEGORY_HOME) <= MAX_PARTY_MEMBERS + 1
            and (availTank or availHealer or availDPS) and not GroupHasOfflineMember(LE_PARTY_CATEGORY_HOME)
        return false, string.format(LFG_LIST_HIT_MAX_APPLICATIONS, MAX_LFG_LIST_APPLICATIONS), canReplace and 'max' or nil
    elseif GetNumGroupMembers(LE_PARTY_CATEGORY_HOME) > MAX_PARTY_MEMBERS + 1 then
        return false, LFG_LIST_MAX_MEMBERS
    elseif not (availTank or availHealer or availDPS) then
        return false, LFG_LIST_MUST_CHOOSE_SPEC
    elseif GroupHasOfflineMember(LE_PARTY_CATEGORY_HOME) then
        return false, LFG_LIST_OFFLINE_MEMBER
    elseif activity or noCheckActivity then
        return true, nil
    else
        return false, LFG_LIST_SELECT_A_SEARCH_RESULT
    end
end

function BrowsePanel:UpdateSignUpButton(activity)
    local usable, reason = self:CheckSignUpStatus(activity)

    self.SignUpButton:SetEnabled(usable)
    self.SignUpButton:SetTooltip(reason)
end

function BrowsePanel:LFG_LIST_APPLICATION_STATUS_UPDATED()
    if self.replacingApplicationId then
        local _, status = C_LFGList.GetApplicationInfo(self.replacingApplicationId)
        if issecretvalue(status) or status ~= 'applied' then
            self.replacingApplicationId = nil
            self.replacingApplicationAt = nil
        end
    end
    if self.SignUpButton:IsVisible() then
        self:UpdateSignUpButton(self.ActivityList:GetSelectedItem())
    end
end

function BrowsePanel:SignUp(activity)
    if not activity then
        return
    end
    local id = activity:GetID()
    local info = C_LFGList.GetSearchResultInfo(id)
    local ids = info and not issecrettable(info) and info.activityIDs
    if type(ids) ~= 'table' or issecrettable(ids) or issecretvalue(ids[1]) then
        Restriction:NotifyBlocked(L['读不到这支队伍的信息，刷新一下再试'])
        return
    end
    LFGListApplicationDialog_Show(LFGListApplicationDialog, id)
end

local JOIN_SETTLE_TIME = 3

local inviteAcceptedAt
hooksecurefunc(C_LFGList, 'AcceptInvite', function()
    inviteAcceptedAt = GetTime()
end)

local function GetQuickApplyRoles()
    local availTank, availHealer, availDPS = C_LFGList.GetAvailableRoles()
    local spec = C_SpecializationInfo.GetSpecialization()
    local role = spec and select(5, C_SpecializationInfo.GetSpecializationInfo(spec))
    local tank = role == 'TANK' and availTank or false
    local healer = role == 'HEALER' and availHealer or false
    local dps = role == 'DAMAGER' and availDPS or false
    if tank or healer or dps then
        return tank, healer, dps
    end
    local _, lfgTank, lfgHealer, lfgDPS = GetLFGRoles()
    return (lfgTank and availTank) and true or false,
        (lfgHealer and availHealer) and true or false,
        (lfgDPS and availDPS) and true or false
end

function BrowsePanel:CheckQuickApplyTarget(activity)
    local id = activity:GetID()
    local info = C_LFGList.GetSearchResultInfo(id)
    if not info or issecrettable(info) then
        return false, L['读不到这支队伍的信息，刷新一下再试']
    end
    local delisted = info.isDelisted
    if issecretvalue(delisted) then
        return false, L['读不到这支队伍的信息，刷新一下再试']
    end
    if delisted then
        return false, L['这支队伍已经不在列表里了']
    end
    if activity:IsSelf() or activity:IsInActivity() then
        return false, L['你已经在这支队伍里了']
    end
    local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(id)
    if issecretvalue(appStatus) or issecretvalue(pendingStatus) or appStatus ~= 'none' or pendingStatus then
        return false, L['已经申请过这支队伍了']
    end
    local numMembers, maxMembers = info.numMembers, activity:GetMaxMembers()
    if not issecretvalue(numMembers) and type(numMembers) == 'number' and type(maxMembers) == 'number'
        and numMembers >= maxMembers then
        return false, L['这支队伍已经满了']
    end
    return true
end

function BrowsePanel:CheckQuickApplyState()
    if inviteAcceptedAt and GetTime() - inviteAcceptedAt < JOIN_SETTLE_TIME then
        return false, L['正在进组，稍后再申请']
    end
    if LFGListInviteDialog:IsShown() then
        return false, L['有队伍邀请还没处理，先处理邀请']
    end
    local roleCheck = C_LFGList.GetRoleCheckInfo()
    if issecretvalue(roleCheck) or roleCheck or LFDRoleCheckPopup:IsShown() then
        return false, L['正在职责确认，稍后再申请']
    end
    local apps = C_LFGList.GetApplications()
    if type(apps) ~= 'table' or issecrettable(apps) then
        return false, L['读不到申请状态，稍后再试']
    end
    for i = 1, #apps do
        local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(apps[i])
        if issecretvalue(appStatus) or issecretvalue(pendingStatus) then
            return false, L['读不到申请状态，稍后再试']
        end
        if appStatus == 'invited' or appStatus == 'inviteaccepted' then
            return false, L['有队伍邀请还没处理，先处理邀请']
        end
        if pendingStatus then
            return false, LFG_LIST_APP_CURRENTLY_APPLYING
        end
    end
    return true
end

local function ClearStaleApplicationNote(id)
    local info = C_LFGList.GetSearchResultInfo(id)
    local activityIDs = info and info.activityIDs
    if type(activityIDs) ~= 'table' or issecrettable(activityIDs) or issecretvalue(activityIDs[1]) then
        C_LFGList.ClearApplicationTextFields()
        return
    end
    if activityIDs[1] ~= LFGListApplicationDialog.activityID then
        C_LFGList.ClearApplicationTextFields()
    end
end

function BrowsePanel:SendQuickApply(activity, tank, healer, dps)
    local id = activity:GetID()
    ClearStaleApplicationNote(id)
    C_LFGList.ApplyToGroup(id, tank, healer, dps)
    self.quickApplySentAt = GetTime()
end

function BrowsePanel:QuickApply(activity)
    local usable, reason, code = self:CheckSignUpStatus(activity)
    if not usable then
        if code == 'max' then
            local tank, healer, dps = GetQuickApplyRoles()
            if not (tank or healer or dps) then
                Restriction:NotifyBlocked(LFG_LIST_MUST_SELECT_ROLE)
                return
            end
            self:OfferReplaceApplication(activity, reason)
        else
            Restriction:NotifyBlocked(reason)
        end
        return
    end
    usable, reason = self:CheckQuickApplyState()
    if not usable then
        Restriction:NotifyBlocked(reason)
        return
    end
    usable, reason = self:CheckQuickApplyTarget(activity)
    if not usable then
        Restriction:NotifyBlocked(reason)
        return
    end
    local tank, healer, dps = GetQuickApplyRoles()
    if not (tank or healer or dps) then
        Restriction:NotifyBlocked(LFG_LIST_MUST_SELECT_ROLE)
        return
    end
    self:SendQuickApply(activity, tank, healer, dps)
end

function BrowsePanel:DoSearch()
    local started, reason = self:Search()
    if not started then
        if reason == 'menu' or reason == 'hidden' then
            self.searchWanted = true
        end
        if not self.searchPending and not self.disableRefreshTimer then
            self.SearchingBlocker:Hide()
            self.RefreshButton:Enable()
        end
        return false
    end
    if self.searchPending then
        if not self.quietSearch then
            self.SearchingBlocker:Show()
        end
        self.NoResultBlocker:Hide()
    end
    self.RefreshButton:Disable()
    if not self.throttleCooldown then
        self:CancelTimer(self.disableRefreshTimer)
        self.disableRefreshTimer = self:ScheduleTimer('OnRefreshTimer', 2)
    end
    return true
end

local SEARCH_TIMEOUT = 10
local WIDEN_SEARCH_DELAY = 0.5

local function Skip(self, reason)
    self.lastSearchSkip = reason
    return false, reason
end

local function SearchSig(self, activityItem)
    local activityId = activityItem.activityId
    if self.SearchBox:GetText() ~= activityItem.fullName then
        activityId = nil
    end
    local sig = table.concat({ tostring(activityItem.categoryId), tostring(activityItem.baseFilter), tostring(activityId),
        tostring(activityItem.value), self.SearchBox:GetText(), tostring(MEETINGSTONE_UI_DB.SCORE) }, '|')
    return sig, activityId
end

function BrowsePanel:GetServerFilter(activityItem, activityId)
    local categoryId = activityItem.categoryId
    return ServerFilter.Build(categoryId, activityId, self.RaidFilter, self.SeasonFilter,
        MEETINGSTONE_UI_DB.SCORE, Profile:GetRoleFilters(), GroupFilter.GetRoleTakeover(categoryId))
end

function BrowsePanel:Search()
    if self:InSet() then
        return Skip(self, 'set')
    end
    if self.searchedInFrame then
        return Skip(self, 'frame')
    end
    if Restriction:IsRestricted() then
        self.SearchingBlocker:Hide()
        if not self.autoSearching and MainPanel:IsVisible() then
            Restriction:NotifyBlocked(L['当前场景游戏限制了插件读取队伍信息，暂时刷新不了'])
        end
        self:UpdateRestrictionHint()
        return Skip(self, 'restricted')
    end
    if self.throttleCooldown then
        return Skip(self, 'throttled')
    end
    local activityItem = self.ActivityDropdown:GetItem()
    if not activityItem then
        return Skip(self, 'menu')
    end

    local categoryId = activityItem.categoryId
    local baseFilter = activityItem.baseFilter
    local searchCode = activityItem.value

    if not categoryId then
        return Skip(self, 'menu')
    end
    if not MainPanel:IsVisible() then
        return Skip(self, 'hidden')
    end

    local sig, activityId = SearchSig(self, activityItem)
    local push = self:GetServerFilter(activityItem, activityId)
    local pushKey = ServerFilter.Key(push)
    if self.questSearch and sig ~= self.questSearch.sig then
        self:SetQuestSearch(nil)
    end
    if self.searchPending then
        self.searchQueued = (sig ~= self.lastSearchSig or pushKey ~= self.sentPushKey) or nil
        return Skip(self, 'queued')
    end
    self.searchQueued = nil
    self.lastSearchSig = sig
    self.sentPush = push
    self.shownPush = push
    self.sentPushKey = pushKey
    self.searchPending = true
    self:CancelTimer(self.searchWatchdog)
    self.searchWatchdog = self:ScheduleTimer('OnSearchTimeout', SEARCH_TIMEOUT)

    Profile:SetLastSearchCode(searchCode)
    Profile:SaveSearchHistory(searchCode)
    LfgService:Search(categoryId, baseFilter, activityId, ServerFilter.Args(push))
    self:UpdateFilters()

    self.searchedInFrame = true
    self.searchWanted = nil
    self.lastSearchSkip = nil

    C_Timer.After(0, function()
        self.searchedInFrame = nil
    end)
    return true
end

function BrowsePanel:AdoptExternalSearch(code, quest)
    local dropdown = self.ActivityDropdown
    if type(code) ~= 'string' or not dropdown:GetMenuTable() or Restriction:IsRestricted() then
        return false
    end
    self:StartSet()
    dropdown:SetValue(code)
    self.inSet = nil
    local item = dropdown:GetItem()
    if not item or item.value ~= code then
        return false
    end
    Profile:SetLastSearchCode(code)
    local sig, activityId = SearchSig(self, item)
    LfgService:AdoptSearch(activityId)
    self.lastSearchSig = sig
    self.sentPush = nil
    self.shownPush = nil
    self.sentPushKey = ServerFilter.Key(self:GetServerFilter(item, activityId))
    self.searchQueued = nil
    self.searchWanted = nil
    self:SetQuestSearch(quest and {
        questID = quest.questID,
        activityID = quest.activityID,
        categoryID = quest.categoryID,
        questName = quest.questName,
        sig = sig,
    } or nil)
    if LfgService:IsSearching() then
        self.searchPending = true
        self:CancelTimer(self.searchWatchdog)
        self.searchWatchdog = self:ScheduleTimer('OnSearchTimeout', SEARCH_TIMEOUT)
        self.SearchingBlocker:Show()
        self.NoResultBlocker:Hide()
    end
    self:UpdateFilters()
    return true
end

function BrowsePanel:SetQuestSearch(quest)
    if self.questSearch == quest then
        return
    end
    self.questSearch = quest
    self.QuestCreateButton:SetShown(quest ~= nil)
end

function BrowsePanel:GetQuestSearch()
    local quest = self.questSearch
    if not quest then
        return nil
    end
    local item = self.ActivityDropdown:GetItem()
    if not item or SearchSig(self, item) ~= quest.sig then
        self:SetQuestSearch(nil)
        return nil
    end
    return quest
end

function BrowsePanel:OnRefreshTimer()
    self.disableRefreshTimer = nil
    self.throttleCooldown = nil
    self.RefreshButton:Enable()
end

function BrowsePanel:StartThrottleCooldown()
    local now = GetTime()
    if self.lastThrottleAt and now - self.lastThrottleAt > THROTTLE_RESET_SECONDS then
        self.throttleCount = nil
    end
    self.lastThrottleAt = now
    local n = math.min((self.throttleCount or 0) + 1, #THROTTLE_COOLDOWNS)
    self.throttleCount = n
    self.throttleCooldown = true
    self.RefreshButton:Disable()
    self:CancelTimer(self.disableRefreshTimer)
    self.disableRefreshTimer = self:ScheduleTimer('OnRefreshTimer', THROTTLE_COOLDOWNS[n])
end

function BrowsePanel:ClearSearchInFlight()
    local queued = self.searchQueued
    self.searchPending = nil
    self.searchQueued = nil
    self:CancelTimer(self.searchWatchdog)
    self.searchWatchdog = nil
    return queued
end

function BrowsePanel:OnSearchTimeout()
    self.searchWatchdog = nil
    if not self.searchPending then
        return
    end
    LfgService:AbortSearch()
    if self:ClearSearchInFlight() and self:DoSearch() then
        return
    end
    self.SearchingBlocker:Hide()
    if not self.disableRefreshTimer then
        self.RefreshButton:Enable()
    end
end

function BrowsePanel:ServerFilterChanged()
    self:CancelTimer(self.widenTimer)
    local item = self.ActivityDropdown:GetItem()
    if not item or not item.categoryId then
        return
    end
    local _, activityId = SearchSig(self, item)
    local push = self:GetServerFilter(item, activityId)
    local wider = self.shownPush ~= nil and ServerFilter.IsWider(self.shownPush, push)
    self.shownPush = push
    if wider then
        self.widenTimer = self:ScheduleTimer('CheckWidenedFilter', WIDEN_SEARCH_DELAY)
    end
end

function BrowsePanel:CheckWidenedFilter()
    self.widenTimer = nil
    local item = self.ActivityDropdown:GetItem()
    if not item or not item.categoryId then
        return
    end
    self.autoSearching = true
    self.quietSearch = true
    self:DoSearch()
    self.quietSearch = nil
    self.autoSearching = nil
end

function BrowsePanel:GetCurrentActivity()
    return self.ActivityDropdown:GetItem()
end

function BrowsePanel:StartSet()
    self.inSet = true
end

function BrowsePanel:EndSet()
    self.inSet = nil
    self:DoSearch()
end

function BrowsePanel:InSet()
    return self.inSet
end

function BrowsePanel:GetListChangeToken()
    if not self.ActivityList then return -1 end
    return LfgService:GetListVersion()
end

function BrowsePanel:UpdateFilters()
    local item = self.ActivityDropdown:GetItem()
    if not item or not item.categoryId then
        return
    end

    self.inUpdateFilters = true

    local filters = Profile:GetFilters(item.categoryId)

    for _, box in ipairs(self.filters) do
        local key = box.key
        local filter = filters[key] or {}

        box.MinBox:SetText(filter.min or '')
        box.MaxBox:SetText(filter.max or '')
        box.Check:SetChecked(filter.enable)
    end

    self.ActivityList:SetFilterText(filters)

    C_Timer.After(0, function()
        self.inUpdateFilters = false
    end)
end

function BrowsePanel:ResetFilters(save)
    self.inUpdateFilters = true
    for _, box in ipairs(self.filters) do
        box:Clear()
    end
    self.inUpdateFilters = false
    save()
end

function BrowsePanel:GetFilters()
    local filters = {}
    for _, box in ipairs(self.filters) do
        filters[box.key] = {
            min = box.MinBox:GetNumber(),
            max = box.MaxBox:GetNumber(),
            enable = not not box.Check:GetChecked(),
        }
    end
    return filters
end

_G.MeetingStone_BrowsePanel = BrowsePanel
