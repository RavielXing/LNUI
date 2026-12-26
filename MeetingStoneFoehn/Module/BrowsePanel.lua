BuildEnv(...)

BrowsePanel = Addon:NewModule(CreateFrame('Frame'), 'BrowsePanel', 'AceEvent-3.0', 'AceTimer-3.0')

-- 屏蔽名单的三张内存表在Logic\BlockMeta.lua里建、在那儿写（Profile:Block等），这三个名字只是别名，外部皮肤也按这个名字拿。
-- 从加载起就是表，不用等BrowseFilter先跑。
BrowsePanel.IgnoreWithTitle, BrowsePanel.IgnoreWithLeader, BrowsePanel.IgnoreLeaderOnly = Profile:GetBlockMaps()

-- 右上角那排按钮（队伍钥石、大秘境/团队副本/PvP、通用过滤），见LayoutToolbar。
-- 最右边的通用过滤离主窗右边多远。
local TOOLBAR_RIGHT = 7
-- 银框按钮贴图（UI-Silver-Button-Up）最下面2个单位是投影，银线在投影上面：按钮框要比搜索框底边多伸下去这么多，
-- 看到的银线才和搜索框底边一样高。活动下拉框用的是同一张贴图，想改成和下拉框的银线对齐就填0。
local TOOLBAR_BUTTON_SHADOW = 2

-- 被暴雪隐藏的标题占位。暴雪全局有就用它，没有就用本地化兜底；加载时取一次，热路径不拼串。
local HIDDEN_TITLE_TEXT = rawget(_G, 'CENSORED_LFG_GROUP_NAME') or L['招募内容已隐藏']

-- 活动简称
-- 活动短名缓存，同一个名字只跑一次那串gsub。键是字符串，所以用有上限的NewBoundedCache（Data.lua），
-- 弱键表对字符串键不生效。活动类型本来就不多，上限几百够用。
local activityNameShortCache = NewBoundedCache(300)

-- 这几个活动按groupID直接给短名：活动名是客户端给的，各语言写法不同，按名字匹配在英文和繁中会漏。
local SHORT_NAME_BY_GROUP = {
    [280] = L['塔扎维什:天街'],  -- 塔扎维什：琳彩天街
    [281] = L['塔扎维什:宏图'],  -- 塔扎维什：索·莉亚的宏图
    [316] = L['陨落'],            -- 迦拉克隆的陨落（永恒黎明）
    [317] = L['崛起'],            -- 姆诺兹多的崛起（永恒黎明）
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
    result = string.gsub(result, "塔扎维什：索·莉亚的宏图", "塔扎维什:宏图")
    result = string.gsub(result, "塔扎维什：琳彩天街", "塔扎维什:天街")
    result = string.gsub(result, "葛拉克朗殞命之地 - 恆龍黎明", "殞命")
    result = string.gsub(result, "姆多茲諾高地 - 恆龍黎明", "高地")
    result = string.gsub(result, "迦拉克隆的陨落 - 永恒黎明", "陨落")
    result = string.gsub(result, "姆诺兹多的崛起 - 永恒黎明", "崛起")
    activityNameShortCache[activeName] = result
    return result
end

-- 战争模式的图标（暴雪PvP天赋页战争模式开关上那对剑），挂在“活动类型”列名字后面，提示框那行也是它（Tooltips.lua）。
-- 前面带一个空格，跟名字隔开。
local WAR_MODE_MARK = ' |A:pvptalents-warmode-swords:14:14|a'

-- 名字+图标拼好的串按名字记一份，每行每次重画不用再拼。活动名就那么些，上限给够。
local warModeNameCache = NewBoundedCache(300)

local function WithWarModeMark(activeName)
    local text = warModeNameCache[activeName]
    if not text then
        text = activeName .. WAR_MODE_MARK
        warModeNameCache[activeName] = text
    end
    return text
end

-- 逃跑者（暴雪叫“钥石逃亡者”）的图标，“特殊”列用，跟提示框成员行、申请人列表同一个图集。
-- 12×12放大到16×16，列宽40放得下。
local LEAVER_MARK = '|A:groupfinder-icon-leaver:16:16|a'

-- 状态图标列
-- 状态图标要问好几个暴雪接口（自己、同队、在申请、好友），每帧每行都问一遍太亏。
-- 队伍自身没变（revision）且组队和好友状态没变（generation）就直接用上次的结果。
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

-- 置顶悬浮申请队伍（设置页开关，默认开）
-- 已申请的队伍（等待回复、待处理、已邀请未接受）按GetSortPin==0钉在列表最上面一块，下拉时不滚出视野。
-- 判定和插件自身的排序置顶档同源（Cache\Activity.lua的UpdateSortValue）。开关关掉时不冻结，但仍然排在最上面，
-- 靠滚动分割线跟后面的队伍分开。
local function IsPinnedActivity(activity)
    return type(activity) == 'table' and activity.GetSortPin and activity:GetSortPin() == 0
end

-- 按设置页开关（MEETINGSTONE_UI_DB.PIN_APPLIED_GROUP）切冻结判定。SetFrozenItemPredicate传同一个函数引用时
-- 不会触发重复刷新；开关真变了它自己会Refresh，所以这里不用再刷列表。
-- 关掉时改走滚动分割线：已申请块跟列表一起滚，末尾画一条跟冻结条一样的金色线。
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

-- 过滤轮次
-- 列表每跑一轮UpdateFilter换一个号（只增不复用），跑完清成nil。过滤器对每支队伍都要读、一轮之内又不会变的输入
-- （阵营开关和自己阵营、下拉框选中项、同职过滤要的自己职业和职责）按号记一份，一轮只取一次（RoundValue）。
-- 下一轮号一定不同，开关改了下一轮就按新值判；轮外（号为nil）调过滤器就现取、不记。
-- 取值函数只传文件里定义好的那几个，别每次现写一个闭包：那样每支队伍都要新建一个函数，省下的C调用又赔回去了。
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

-- 只看本阵营队伍开着时是自己阵营（联盟1、部落0，跟队长阵营同一套数），关着是false。
local function ComputeOwnFaction()
    if not Profile:GetSetting('ONLY_SHOW_SELF_GROUP') then
        return false
    end
    return UnitFactionGroup('player') == 'Alliance' and 1 or 0
end

-- 双击申请开关的当前值。文件局部：只有本文件读写，别写进共享命名空间。
local Private_EnableQuickJoin

-- 设置页的双击申请开关：立刻生效，并把旧存档键同步过去（别的分叉还在读MEETINGSTONE_UI_E_POINTS.QuickJoin）。
function BrowsePanel:SetQuickJoin(enabled)
    Private_EnableQuickJoin = enabled == true
    MEETINGSTONE_UI_E_POINTS.QuickJoin = Private_EnableQuickJoin
end

-- 建面板
-- 列表的列：表头名、宽度、排序键、每格怎么画。整张是传给InitHeader的一份数据。
local function InitActivityColumns(ActivityList)
    -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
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
        text = L['队伍标题'],
        style = 'LEFT',
        width = 180,
        showHandler = function(activity)
            if activity:IsTitleHidden() then
                -- 暴雪替玩家藏起来的标题，别在列表里露原文。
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
        text = L['队伍类型'],
        style = 'LEFT',
        width = 190,
        showHandler = function(activity)
            local activeName = ShortenActivityName(activity:GetName(), activity:GetGroupID())
            -- 战争模式队伍在名字后挂一对剑（跟提示框那行同一个图标）：暴雪的完整活动名对战争模式也是另给一个名字。
            -- 只有任务/自定义挂（Activity:ShowsWarMode，跟提示框同一个判断）。
            if activeName and activity:ShowsWarMode() then
                activeName = WithWarModeMark(activeName)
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
            -- 过期留着的行（保留过期队伍）也不能选中。
            if activity:IsDelisted() or activity:IsApplication() or activity:IsExpired() then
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
            -- 装等和分数要求写成“690/2500分”，两段各按自己够不够上色；只有一样就只写一样，都没有是灰的NONE。
            -- 分数是挂牌要求：PvP活动是PvP评分要求，其它是大秘境分数要求（Activity:GetRequiredScore）。队长的分在“分数”列。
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
            -- 装等优先，同装等按分数。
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
                -- 用活动自己缓存的队长职业，别每轮每个可见行都去读一次成员表。
                local class
                if activity.GetLeaderClass then class = activity:GetLeaderClass() end
                if class and RAID_CLASS_COLORS[class] then
                    rstColor = RAID_CLASS_COLORS[class]
                end
            end
            -- 关注的队长名字前挂个星（FollowList.MARK，名单在黑/白名单页的白名单里），不进“特殊”列。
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
                    -- 分数到颜色是按分数缓存的，每行每轮都问也不会新建颜色对象。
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
        -- “特殊”列：地下城队里有逃跑者挂暴雪那个图标；否则即时加入（暴雪提示框叫“自动接受”）写“自动”；两样都有图标优先，都没有空着。
        -- 逃跑者只认地下城分类（categoryID 2，含大秘境/普通/英雄），即时加入不分分类。只标记，不排序、不过滤。
        -- 宽度按两个汉字，再放得下英文表头Special；主面板为这一列加宽了40，“说明”列不再让宽度。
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

-- 列表的回调：表头右键回默认排序、拒绝/选中/双击报名、刷新、悬停提示、右键菜单、图标列和特殊列的提示。
local function InitActivityListCallbacks(self, ActivityList)
    -- 右键任意一列表头：回到刚打开面板时的默认排序（上面SetSortHandler设的那个，升序）。左键照旧：
    -- 点同一列翻转升降序，点别的列换成那一列。只用列表的公开方法，不改列表框架（别的整合包可能带着它的同名库）。
    -- 当前已经是默认那个时，再设一次同一个就是翻转，所以只在它是降序时才设。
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
    -- 双击报名只报“两下按下去时这一行都是它、现在还是它”的那支队伍。单条更新一批处理完列表就会重排，置顶块、单条更新都会挪行，
    -- 两下之间、或者按住还没抬起时这一行换了队伍，直接报就报错了队。
    -- 记在按下（OnItemMouseDown）上，不记在OnItemClick上：
    -- OnItemClick是抬起才发，按住那一下列表刷了，记下的就不是用户按下去时看到的那支；
    -- 第二下会不会也发一次OnClick，暴雪没写明，记在OnItemClick上的话它一发，第一下就被第二下盖掉了。
    -- 双击的第二下一定是最近一次按下，第一下就是再前一次，三处对上了才报；对不上就给提示，免得用户以为没点到再点一次。
    -- 按下记录只是普通赋值，不加定时器、不碰刷新。
    ActivityList:SetCallback('OnItemMouseDown', function(_, _, activity)
        self.pressedBefore = self.pressedLast
        self.pressedLast = activity or false
    end)
    ActivityList:SetCallback('OnItemDoubleClick', function(_, _, activity)
        -- 开着屏蔽快捷键时Ctrl/Shift双击：第一下就是屏蔽，第二下不报，也不提示。
        if MEETINGSTONE_UI_DB.MODIFIER_BLOCK and (IsControlKeyDown() or IsShiftKeyDown()) then
            return
        end
        if not Private_EnableQuickJoin or not activity then
            return
        end
        -- 过期留着的行双击什么都不做（行是灰的、提示框写着已过期）。
        if activity:IsExpired() then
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
            -- 全被冻结行占满、没有滚动行时，遮罩挂在最后一条冻结行下面。
            self.NoResultBlocker:SetPoint('TOP', ActivityList:GetFrozenItemButton(frozenCount), 'BOTTOM')
        else
            self.NoResultBlocker:SetPoint('TOP')
        end
        self:UpdateActivityTotals()
        self:UpdateFilteredHint()
    end)
    -- 不当场建提示框：先等一小会儿，快速扫过的行不建（见Tooltips.lua的QueueActivityTooltip）。
    ActivityList:SetCallback('OnItemEnter', function(_, button, activity)
        MainPanel:QueueActivityTooltip(button, activity)
    end)
    ActivityList:SetCallback('OnItemLeave', function()
        MainPanel:CloseTooltip()
    end)
    ActivityList:SetCallback('OnItemMenu', function(_, itemButton, activity)
        -- 过期留着的行没有右键菜单。
        if activity and activity:IsExpired() then
            return
        end
        self:ToggleActivityMenu(itemButton, activity)
    end)
    -- 图标列自己不弹提示；老农粉丝那行提示由BrowseFanIcon挂OnGridEnter_@，离开时这里统一收。
    ActivityList:SetCallback('OnGridLeave_@', GameTooltip_Hide)
    -- 逃兵图标单独给一行提示；指着特殊列时先压掉整行提示框，离开这一格再排回去。
    ActivityList:SetCallback('OnGridEnter_Special', function(_, cell, activity)
        if activity:GetCategoryID() == 2 and activity:HasLeaver() then
            -- 整行提示框先压掉；用同一个提示框对象显示，避免两个框叠在一起。
            MainPanel.leaverTooltipCell = cell
            MainPanel:CancelActivityTooltipQueue()
            MainPanel:CancelTooltipHide()
            GameTooltip_Hide()
            local tip = MainPanel.GameTooltip
            tip:SetOwner(cell, 'ANCHOR_RIGHT')
            tip:SetText(L['队伍包含逃兵'])
            tip:Show()
            -- 这框现在不是活动提示，清掉记号，离开时才能按活动重新排队。
            tip.__msId, tip.__msActivity = nil, nil
        end
    end)
    -- 按格子认、不看这一行现在是哪支队伍：指着的时候列表可能刷新过，行已经换了队伍，或者没了（activity是nil）。
    ActivityList:SetCallback('OnGridLeave_Special', function(_, cell, activity)
        if MainPanel.leaverTooltipCell ~= cell then
            return
        end
        MainPanel.leaverTooltipCell = nil
        local tip = MainPanel.GameTooltip
        tip:Hide()
        tip.__msId, tip.__msActivity = nil, nil
        local row = cell:GetParent()
        if activity and row and row.isEntered then
            MainPanel:QueueActivityTooltip(row, activity)
        end
    end)
end

local function CreateActivityList(self)
    -- 列表和列
    local ActivityList = UI:GetClass('DataGridView'):New(self)
    do
        ActivityList:SetAllPoints(self)
        ActivityList:SetItemHighlightWithoutChecked(true)
        ActivityList:SetItemHeight(32)
        -- 行与行之间不留缝。
        ActivityList:SetItemSpacing(0)
        ActivityList:SetItemClass(Addon:GetClass('BrowseItem'))
        ActivityList:SetSelectMode('RADIO')
        ActivityList:SetScrollStep(9)
        -- 已申请的队伍（等待回复、待处理、已邀请未接受）按GetSortPin==0钉在列表最上面一块。
        -- 开着置顶冻结时下拉也留在顶上，关了会跟着滚走。冻结在面板建好（self.ActivityList赋值）后统一开（ApplyFrozenPin），开关在设置页，默认开，这里不再硬编码。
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
        -- 过滤器只在UpdateFilter里跑：包一层，每轮开头换号、跑完清掉（见上面“过滤轮次”）。
        local baseUpdateFilter = ActivityList.UpdateFilter
        ActivityList.UpdateFilter = function(list, ...)
            filterRound = filterRound + 1
            self.filterRound = filterRound
            baseUpdateFilter(list, ...)
            self.filterRound = nil
        end
        InitActivityColumns(ActivityList)
        ActivityList:SetHeaderPoint('BOTTOMLEFT', ActivityList, 'TOPLEFT', -3, 2)
        -- 箭头顶跟表头顶齐。
        ActivityList:SetScrollBarTopInset(-4)
        -- 表头右缘往箭头那边多伸5px。
        ActivityList:SetHeaderRightExtra(5)
        -- 没有滚动条时表头右缘再多伸10px。
        ActivityList:SetHeaderRightExtraNoBar(10)
        InitActivityListCallbacks(self, ActivityList)
    end
    return ActivityList
end

local function CreateResultBlockers(self, ActivityList)
    -- 搜索中和无结果提示层
    local SearchingBlocker = CreateFrame('Frame', nil, self)
    do
        SearchingBlocker:Hide()
        SearchingBlocker:SetAllPoints(self)
        SearchingBlocker:SetScript('OnShow', function()
            ActivityList:GetScrollChild():Hide()
            -- “被过滤光了”的说明只对上一轮结果有效，搜索一开始就藏掉，结果回来列表刷新时再判。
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
            Button:SetText(L['创建队伍'])
            Button:SetScript('OnClick', function()
                CreatePanel:OpenFor(self.ActivityDropdown:GetValue())
            end)
        end

        NoResultBlocker.Label = Label
        NoResultBlocker.Button = Button
    end

    -- 搜到了、但过滤后一条不剩时的说明（见UpdateFilteredHint）。跟NoResultBlocker分开：那个框好几处在写字和按钮，
    -- 混用的话每一处都得记得切回去。不接鼠标，不挡列表。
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
    -- 报名按钮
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

    -- 按任务建队：只在接过来的任务搜索里出（见AdoptExternalSearch、SetQuestSearch），普通搜索不出。
    -- 点了进创建页的任务模式（CreatePanel:OpenQuestCreate）；点的时候再核一次还是不是那次任务搜索。
    local QuestCreateButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    do
        QuestCreateButton:SetSize(120, 22)
        -- 放搜索框上面：底栏“申请加入”右边已经没有位置，和它并排会压住活动总数/底栏控件。
        QuestCreateButton:SetPoint('BOTTOM', LFGListFrame.SearchPanel.SearchBox, 'TOP', 0, 2)
        QuestCreateButton:SetText(L['按任务建队'])
        QuestCreateButton:Hide()
        -- 金边呼吸光，跟刷新按钮同一张贴图、同一个颜色和节奏。
        -- 图边上有透明边：横向让7、纵向让3，亮边正好贴在这颗120×22的按钮边上。
        local glow = UI:GetClass('AlphaFlash'):New(QuestCreateButton)
        glow:EnableMouse(false)
        glow:SetFrameLevel(QuestCreateButton:GetFrameLevel() + 1)
        glow:SetPoint('TOPLEFT', QuestCreateButton, 'TOPLEFT', -7, 3)
        glow:SetPoint('BOTTOMRIGHT', QuestCreateButton, 'BOTTOMRIGHT', 7, -3)
        glow:SetTexture([[Interface\AddOns\MeetingStoneFoehn\Media\RefreshGlow.tga]])
        glow:SetBlendMode('ADD')
        glow:SetVertexColor(1, 0.82, 0)
        glow:SetDuration(1.2)
        glow:SetFromAlpha(0.55)
        glow:SetToAlpha(1)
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
    -- 活动类型下拉
    local ActivityLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    do
        ActivityLabel:SetPoint('TOPLEFT', MainPanel, 'TOPLEFT', 70, -30)
        ActivityLabel:SetText(L['队伍类型'])
    end

    local ActivityDropdown = UI:GetClass('Dropdown'):New(self)
    do
        ActivityDropdown:SetPoint('TOPLEFT', ActivityLabel, 'BOTTOMLEFT', 0, -5)
        ActivityDropdown:SetSize(170, 26)
        ActivityDropdown:SetMaxItem(20)
        ActivityDropdown:SetDefaultValue(0)
        ActivityDropdown:SetDefaultText(L['请选择队伍类型'])
        ActivityDropdown:SetCallback('OnSelectChanged', function(_, data, ...)
            -- 跟着活动类型变的功能（过滤面板换模式、队伍钥石按钮显隐）各自收这条消息，浏览页不用知道有哪些。
            -- 放在InSet()外面：SetValue重入那次data不全，但GetItem()已经是新的。收消息的那边还没装上时（登录前恢复上次搜索）没人收。
            self:SendMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED')
            -- 下面SetValue会再发一次OnSelectChanged，那次的data不全，靠InSet()挡掉。
            if not self:InSet() then
                -- 玩家自己换了活动类型，接过来的任务搜索就不算了，“按任务建队”跟着收起。
                self:SetQuestSearch(nil)
                -- 选中就记“上次选择”：冷却、受限时这次搜不出去，活动菜单一刷新会按它把下拉框选回去，
                -- 只在真搜出去时才记的话，就被打回上次搜过的分类了。搜索历史仍在真发出时记（Search）。
                if data.value then
                    Profile:SetLastSearchCode(data.value)
                end
                if data.activityId then
                    C_LFGList.SetSearchToActivity(data.activityId)
                    self:StartSet()
                    self.ActivityDropdown:SetValue(data.value)
                    self:EndSet()
                else
                    -- 选的是分类那一级（地下城、团本、自定义等），没有具体活动可锁，清掉搜索框后照样按分类搜一次。
                    -- 只清不搜的话，列表停在上次的结果，下次数据推送时被分类过滤整片藏掉，又不出“没有找到”。
                    C_LFGList.ClearSearchTextFields()
                    self:DoSearch()
                end
            end
        end)
    end
    return ActivityDropdown
end

local function CreateAdvFilterPanel(self, ActivityList)
    -- 高级过滤面板（右侧小面板）
    local AdvFilterPanel = CreateFrame('Frame', nil, self, 'SimplePanelTemplate')
    do
        UI:Embed(AdvFilterPanel, 'Refresh')
        -- 高度400=标题26+首个过滤框上边距10+过滤框4*60+“过滤已拒绝队伍”“过滤所有写了说明的队伍”“过滤所有包含初始职业的队伍”
        -- “仅展示本阵营队伍”四行各24+底部按钮带26+2。
        -- 宽度260：最长那行“过滤所有包含初始职业的队伍”13个字，按一字15~16像素是195~208，字从勾选框右边24处起，
        -- 前面还有Inset比面板窄的10、框离Inset左边的10，240宽会截字。右边锚点不用动，过滤框跟着Inset变宽。
        AdvFilterPanel:SetSize(260, 400)
        -- 上沿跟主窗上边框齐，跟另外几个右侧面板一样补3；左沿也跟它们一样贴着主窗右边，不压主窗边框。
        AdvFilterPanel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, 3)
        AdvFilterPanel:SetFrameLevel(ActivityList:GetFrameLevel() + 5)
        AdvFilterPanel:EnableMouse(true)
        AdvFilterPanel:Hide()
        -- 开关走UI:SetSlideShown（滑出淡入），点叉也是。
        UI:EnableSlide(AdvFilterPanel)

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

    -- Boss击杀数和队长评分由各自面板（GroupFilter.lua）管，这里不设这两项。
    -- 要求分数筛的是挂牌要求（PvP活动按PvP评分要求，其它按大秘境分数要求），只在客户端判，服务端没有这个参数。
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

    -- 过滤已拒绝队伍：接在过滤框链尾。上面几个框按活动类型各存一份，这个开关全账号一个（MEETINGSTONE_UI_DB.HIDE_DECLINED），
    -- 所有活动类型都生效，判定在GroupFilter.IsDeclinedHidden。存档全局要等加载完才有，勾没勾每次面板显示时再对一遍。
    local declinedCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        declinedCheckBox:SetSize(24, 24)
        declinedCheckBox:SetPoint('TOPLEFT', self.filters[#self.filters], 'BOTTOMLEFT')
        declinedCheckBox:SetText(L['过滤已拒绝队伍'])
        UI:Embed(declinedCheckBox, 'Tooltip')
        declinedCheckBox:SetTooltip(L['过滤已拒绝队伍'], L['隐藏我申请过、被队长拒绝了的队伍，所有队伍类型都生效。'])
        declinedCheckBox:SetTooltipAnchor('ANCHOR_RIGHT')
        declinedCheckBox:SetScript('OnClick', function()
            Profile:SetExtra('HIDE_DECLINED', declinedCheckBox:GetChecked() and true or false)
        end)
        AdvFilterPanel:HookScript('OnShow', function()
            declinedCheckBox:SetChecked(Profile:GetExtra('HIDE_DECLINED') == true)
        end)
    end

    -- 过滤所有写了说明的队伍：接在“过滤已拒绝队伍”底下。跟它一样全账号一个（MEETINGSTONE_UI_DB.HIDE_DESCRIBED）、所有活动类型都生效，
    -- 判定在GroupFilter.IsDescribedHidden；勾没勾每次面板显示时再对一遍。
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

    -- 过滤所有包含初始职业的队伍：接在“过滤所有写了说明的队伍”底下。同样全账号一个（MEETINGSTONE_UI_DB.HIDE_INITIAL_SPEC，默认开）、
    -- 所有活动类型都生效，团本也判；判定在GroupFilter.IsInitialSpecHidden，勾没勾每次面板显示时再对一遍。
    local initialSpecCheckBox = UI:GetClass('CheckBox'):New(AdvFilterPanel.Inset)
    do
        initialSpecCheckBox:SetSize(24, 24)
        initialSpecCheckBox:SetPoint('TOPLEFT', describedCheckBox, 'BOTTOMLEFT')
        initialSpecCheckBox:SetText(L['过滤所有包含初始职业的队伍'])
        UI:Embed(initialSpecCheckBox, 'Tooltip')
        initialSpecCheckBox:SetTooltip(L['过滤所有包含初始职业的队伍'],
            L['队伍里只要有人还没选专精（客户端显示“初始”）就隐藏这支队伍，所有队伍类型都生效。'])
        initialSpecCheckBox:SetTooltipAnchor('ANCHOR_RIGHT')
        initialSpecCheckBox:SetScript('OnClick', function()
            Profile:SetExtra('HIDE_INITIAL_SPEC', initialSpecCheckBox:GetChecked() and true or false)
        end)
        AdvFilterPanel:HookScript('OnShow', function()
            initialSpecCheckBox:SetChecked(Profile:GetExtra('HIDE_INITIAL_SPEC') == true)
        end)
    end

    -- 仅展示本阵营队伍：接在“过滤所有包含初始职业的队伍”底下，左边对齐，跟着高级过滤面板一起显示隐藏。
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

    -- 底栏只剩重置，居中，跟大秘境面板的重置一样宽。刷新用浏览页顶上那个。
    -- 重置只清上面几个按活动类型存的框；“过滤已拒绝队伍”“过滤所有写了说明的队伍”“过滤所有包含初始职业的队伍”“仅展示本阵营队伍”
    -- 是全账号、全角色的开关，不归它管。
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

-- 搜索框右边的刷新按钮有两颗：方形的和文字版的（设置页“使用文字版刷新按钮”），self.RefreshButton是正在用的那颗，见ApplyRefreshStyle。
-- 两颗的点击、提示、冷却倒计时都在这里接，只有秒数画在哪不一样：showSeconds(按钮, 秒数)，秒数是nil表示能点了、把秒数收掉。
local function SetupRefreshButton(self, button, showSeconds)
    button:SetScript('OnClick', function()
        self:DoSearch()
    end)
    -- 冷却时按钮是灰的，指上去照样出提示。
    button:SetMotionScriptsWhileDisabled(true)
    button:SetScript('OnEnter', function()
        GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
        GameTooltip:SetText(LFG_LIST_SEARCH_AGAIN, 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript('OnLeave', GameTooltip_Hide)

    local function OnUpdate()
        -- 冷却期间每帧都会走这里，但显示的秒数一秒才变一次，只在那时改字。
        local seconds = ceil(self:TimeLeft(self.disableRefreshTimer))
        if seconds ~= button.shownSeconds then
            button.shownSeconds = seconds
            showSeconds(button, seconds)
        end
    end
    button:HookScript('OnEnable', function()
        button:SetScript('OnUpdate', nil)
        button.shownSeconds = nil
        showSeconds(button, nil)
    end)
    button:HookScript('OnDisable', function()
        button.shownSeconds = nil
        button:SetScript('OnUpdate', OnUpdate)
    end)
end

-- 文字版：冷却时字换成秒数。
local function ShowTextSeconds(button, seconds)
    button:SetText(seconds and seconds > 0 and format(D_SECONDS, seconds) or REFRESH)
end

-- 文字版刷新按钮：高25，简中宽48（最长字27，左右各10.5）。
local TEXT_REFRESH_HEIGHT = 25
local TEXT_REFRESH_PAD = 10.5

-- 宽度按会出现的最宽的字定，变成秒数时按钮不跟着变宽变窄。秒数按两位数留（冷却最长60秒，见THROTTLE_COOLDOWNS）。换了字体要重算。
local function FitTextRefreshButton(button)
    local label, shown = button:GetFontString(), button:GetText()
    local width = 0
    for _, text in ipairs({ REFRESH, format(D_SECONDS, 60) }) do
        button:SetText(text)
        width = math.max(width, label:GetStringWidth())
    end
    button:SetText(shown)
    button:SetWidth(ceil(width) + TEXT_REFRESH_PAD * 2)
end

local function CreateTextRefreshButton(self)
    local button = UI:CreatePressButton(self)
    button:Hide()
    button:SetHeight(TEXT_REFRESH_HEIGHT)
    button:SetNormalFontObject('GameFontNormal')
    button:SetHighlightFontObject('GameFontHighlight')
    button:SetDisabledFontObject('GameFontDisable')
    button:SetText(REFRESH)
    local label = button:GetFontString()
    label:ClearAllPoints()
    label:SetPoint('CENTER', 0, 0)
    -- 该点一下时闪管理页刷新按钮那圈金边（Widget/RefreshButton.lua）。
    local class = Addon:GetClass('RefreshButton')
    button.SetFlashing, button.IsFlashing = class.SetFlashing, class.IsFlashing
    -- 方形那颗的图四周留白，看着不贴搜索框；这颗的银框到边，隔开一点，闪的金边也不压到搜索框。
    button.leftGap = 4
    SetupRefreshButton(self, button, ShowTextSeconds)
    UI:ApplyFont(button)
    FitTextRefreshButton(button)
    return button
end

local function CreateToolbarButtons(self)
    -- 刷新按钮：暴雪找队伍页那颗方形刷新（RefreshButtonTemplate），贴在搜索框右边，位置在LayoutToolbar里定。
    local RefreshButton = CreateFrame('Button', nil, self, 'RefreshButtonTemplate')
    do
        -- 该点一下时亮技能触发那圈流光（Widget/RefreshButton.lua）。
        local class = Addon:GetClass('RefreshButton')
        RefreshButton.SetFlashing = class.SetProcFlashing
        RefreshButton.IsFlashing = class.IsFlashing

        -- 冷却秒数压在变灰的图标上，冷却完就收。
        local Countdown = RefreshButton:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
        Countdown:SetPoint('CENTER', -1, 0)
        Countdown:Hide()
        RefreshButton.Countdown = Countdown

        SetupRefreshButton(self, RefreshButton, function(_, seconds)
            Countdown:SetText(seconds and seconds > 0 and seconds or '')
            Countdown:SetShown(seconds ~= nil)
        end)
        RefreshButton:HookScript('OnEnable', function(RefreshButton)
            RefreshButton.Icon:SetDesaturated(false)
            RefreshButton.Icon:SetAlpha(1)
        end)
        RefreshButton:HookScript('OnDisable', function(RefreshButton)
            RefreshButton.Icon:SetDesaturated(true)
            RefreshButton.Icon:SetAlpha(0.35)
        end)
    end

    local AdvButton = UI:CreatePressButton(self)
    do
        AdvButton:SetSize(83, 31)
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
            self:SwitchPanel(self.AdvFilterPanel)
        end)
    end
    return RefreshButton, AdvButton
end

local function CreateFooter(self)
    -- 活动总数
    local ActivityTotals = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightRight')
    do
        -- 右下角让出拉伸把手（14宽，见FoehnUI的ResizeGrip.lua），只往左挪，高度不动。
        ActivityTotals:SetPoint('BOTTOMRIGHT', MainPanel, -20, 7)
        ActivityTotals:SetFormattedText(L['总数:%d/%d'], 0, 0)
    end

    -- 图例（左下角“图示”，悬停列出各状态图标）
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
                    L['我的队伍']), 1, 1, 1)
            GameTooltip:AddLine(format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:96:128:0:32|t %s]],
                L['已加入队伍']), 1, 1, 1)
            GameTooltip:AddLine(format(
                [[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:128:160:0:32|t %s]],
                L['申请中队伍']), 1, 1, 1)
            GameTooltip:AddLine(format([[|TInterface\AddOns\MeetingStoneFoehn\Media\Icons:20:20:0:0:256:32:0:32:0:32|t %s]],
                L['好友或公会成员参与的队伍']), 1, 1, 1)
            -- 没装整合包时粉丝整套关着（FanList.Enabled），这行也不列。
            if Addon.FanList.Enabled() then
                GameTooltip:AddLine(format([[|TInterface\AddOns\MeetingStoneFoehn\Media\laonong.tga:20:20:0:0:256:256:0:256:0:256|t %s]],
                    L['老农粉丝参与的队伍']), 1, 1, 1)
            end
            GameTooltip:Show()
        end)
        IconSummary:SetScript('OnLeave', GameTooltip_Hide)
    end
    return ActivityTotals
end

-- 面板收的事件和消息。
local function RegisterListEvents(self)
    self:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED')

    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED')
    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_RESULT_UPDATED')
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED')
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')

    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED_packedPvp', 'OnPackedPvpChanged')

    self:RegisterMessage('MEETINGSTONE_FILTERS_UPDATE', 'UpdateFilters')

    self:RegisterMessage('MEETINGSTONE_OPEN')

    -- 关注名单改了（FollowList发的）：只是队长列的星变了，跟屏蔽名单一样走Refresh()重画。
    self:RegisterMessage('MEETINGSTONE_FOLLOW_CHANGED', function()
        self.ActivityList:Refresh()
    end)
    -- 屏蔽名单、标题屏蔽改了（Profile:Block等发的）：过滤器读的内存表已经改好，刷一下列表就行。
    -- 只能走Refresh()：屏蔽名单不算在列表版本号里，直接UpdateFilter()加Update()会被挡住。
    self:RegisterMessage('MEETINGSTONE_BLOCK_CHANGED', function()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end)
    -- 存档根上影响列表的开关改了（Profile:SetExtra发的）也一样刷。屏蔽提示、快捷键、登录拒邀请这几个不影响列表，不刷。
    local LIST_EXTRA = {
        FILTER_TANK = true, FILTER_HEALTH = true, FILTER_DAMAGE = true, FILTER_JOB = true, FILTER_MULTY = true,
        SCORE = true, HIDE_DECLINED = true, HIDE_DESCRIBED = true, HIDE_INITIAL_SPEC = true,
    }
    self:RegisterMessage('MEETINGSTONE_EXTRA_CHANGED', function(_, key)
        if key == 'PIN_APPLIED_GROUP' then
            -- 置顶悬浮开关：切冻结判定，SetFrozenItemPredicate内部会刷新列表，实时生效不用重载。
            self:ApplyFrozenPin()
            return
        end
        if key == 'TEXT_REFRESH_BUTTON' then
            self:ApplyRefreshStyle()
            return
        end
        if LIST_EXTRA[key] then
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
            self:ServerFilterChanged()
        end
    end)
    -- 自定义字体换了（Fonts发的）：文字版刷新按钮的宽度是按字量的，重算。
    self:RegisterMessage('MEETINGSTONE_FONT_CHANGED', function()
        if self.TextRefreshButton then
            FitTextRefreshButton(self.TextRefreshButton)
        end
    end)
end

function BrowsePanel:OnInitialize()
    -- 语言筛选归玩家自己管：暴雪预创建队伍搜索页的筛选菜单自带语言勾选（LFGListSearchPanel_SetupLanguageFilter），
    -- 存的就是我们搜索时读的那份（C_LFGList.GetLanguageSearchFilter），这里不替玩家改。
    MainPanel:RegisterPanel(L['查找队伍'], self, 5, 100)

    self.filters = {}

    local ActivityList = CreateActivityList(self)
    local SearchingBlocker, NoResultBlocker, FilteredBlocker = CreateResultBlockers(self, ActivityList)
    local SignUpButton, QuestCreateButton = CreateSignUpButtons(self)
    local ActivityDropdown = CreateActivityDropdown(self)
    local AdvFilterPanel, ResetFilterButton = CreateAdvFilterPanel(self, ActivityList)
    local RefreshButton, AdvButton = CreateToolbarButtons(self)

    -- 双击加入的开关在设置页“其他”，账号存档；这里只把值读进内存，并同步旧存档键（别的分叉还在读MEETINGSTONE_UI_E_POINTS.QuickJoin）。
    self:SetQuickJoin(Profile:GetGlobalOption('quickJoin') == true)
    self:InitAutoJoin()

    local ActivityTotals = CreateFooter(self)

    local SearchBox, AutoCompleteFrame, ChooseAutoCompleteItem = self:CreateSearchAutoComplete()

    -- 挂到面板上的字段和事件订阅，最后接管借来的搜索框脚本
    self.AutoCompleteFrame = AutoCompleteFrame
    self.ActivityList = ActivityList
    -- 列表建好就能开置顶冻结了：按设置页开关，默认开。
    self:ApplyFrozenPin()
    self.ActivityDropdown = ActivityDropdown
    self.SignUpButton = SignUpButton
    self.QuestCreateButton = QuestCreateButton
    self.SearchingBlocker = SearchingBlocker
    self.NoResultBlocker = NoResultBlocker
    self.FilteredBlocker = FilteredBlocker
    self.ActivityTotals = ActivityTotals
    self.RefreshButton = RefreshButton
    self.SquareRefreshButton = RefreshButton
    self.AdvFilterPanel = AdvFilterPanel
    self.AdvButton = AdvButton
    self.SearchBox = SearchBox
    self.ResetFilterButton = ResetFilterButton
    self:LayoutToolbar()
    self:ApplyRefreshStyle()
    -- 要拿self.ActivityList的层级，等上面这些字段都挂好了再建。
    self:InitRolePanel()

    RegisterListEvents(self)

    self:SetScript('OnShow', self.OnShow)
    self:SetScript('OnHide', self.OnHide)

    self:HookSearchBoxScripts(SearchBox, ChooseAutoCompleteItem)
end

-- 刷新按钮贴在搜索框右边，跟暴雪找队伍页一样。搜索框是借暴雪的，面板藏起来会还回去，刷新按钮是面板的子框，那时跟着藏，不碍事。
-- 右上角那排从右往左：通用过滤、大秘境（赛季按钮，过滤面板装上以后才有）、队伍钥石（开关开着才有），哪个没有就往右收一格。
-- 底边跟搜索框底边一样高。搜索框不能当这排的锚点（它会还回去）；它贴在活动下拉框右边、跟下拉框一样高（ReclaimSearchBox），
-- 两个底边是同一条线，所以量的是下拉框。中间隔一个看不见的框：左下角钉在下拉框底边，右上角钉在主窗右上，
-- 它的右下角就是“横向看主窗、竖向看搜索框”的那个点。字体、缩放、窗口大小变了都是锚点自己跟，不用重算。
-- 赛季按钮、队伍钥石按钮建好时各自再调一次。
function BrowsePanel:LayoutToolbar()
    local rail = self.ToolbarRail
    if not rail then
        rail = CreateFrame('Frame', nil, self)
        rail:SetPoint('BOTTOMLEFT', self.ActivityDropdown, 'BOTTOMLEFT', 0, -TOOLBAR_BUTTON_SHADOW)
        rail:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -TOOLBAR_RIGHT, 0)
        self.ToolbarRail = rail
    end
    if self.SearchBox then
        self.RefreshButton:ClearAllPoints()
        self.RefreshButton:SetPoint('LEFT', self.SearchBox, 'RIGHT', self.RefreshButton.leftGap or 0, 0)
    end
    self.AdvButton:ClearAllPoints()
    self.AdvButton:SetPoint('BOTTOMRIGHT', rail, 'BOTTOMRIGHT', 0, 0)
    local left = self.AdvButton
    if self.SeasonFilterButton then
        self.SeasonFilterButton:ClearAllPoints()
        self.SeasonFilterButton:SetPoint('RIGHT', left, 'LEFT', 0, 0)
        left = self.SeasonFilterButton
    end
    if self.PartyKeystoneButton then
        self.PartyKeystoneButton:ClearAllPoints()
        self.PartyKeystoneButton:SetPoint('RIGHT', left, 'LEFT', 0, 0)
    end
end

-- 按设置页“使用文字版刷新按钮”（TEXT_REFRESH_BUTTON）换搜索框右边那颗刷新按钮，灰没灰、闪没闪都搬过去。
-- 冷却秒数每帧现读计时器，换过去接着走。文字版第一次用到才建。
function BrowsePanel:ApplyRefreshStyle()
    local old, button = self.RefreshButton, self.SquareRefreshButton
    if Profile:GetExtra('TEXT_REFRESH_BUTTON') then
        self.TextRefreshButton = self.TextRefreshButton or CreateTextRefreshButton(self)
        button = self.TextRefreshButton
    end
    if button == old then
        return
    end
    button:SetEnabled(old:IsEnabled())
    button:SetFlashing(old:IsFlashing())
    old:SetFlashing(false)
    old:Hide()
    button:Show()
    self.RefreshButton = button
    self:LayoutToolbar()
end

-- 显示和隐藏
function BrowsePanel:OnShow()
    self:ReclaimSearchBox()
end

function BrowsePanel:OnHide()
    self:ReleaseSearchBox()
    MainPanel.leaverTooltipCell = nil
    -- 退避期间改过过滤的那笔（见OnRefreshTimer）不留到下次打开：面板关着时冷却结束不闪，重开也不补。
    self.throttleFilterHint = nil
end

-- 事件
function BrowsePanel:OnEnable()
    -- 列表拿数据版本号当变化令牌（过滤条件变化走Refresh()，不进令牌），版本号没变就不跑整条刷新链。
    -- 必须用闭包：框架调它时self传的是列表本身，直接挂面板方法的话里面self.ActivityList是nil。
    if self.ActivityList and self.ActivityList.SetChangeTokenFunc then
        local panel = self
        self.ActivityList:SetChangeTokenFunc(function()
            return panel:GetListChangeToken()
        end)
    end
    self:UpdateFilters()
end

-- 首领战/PvP对局里到的整轮结果被LfgService跳过了（记了skippedFullList，列表冻在锁前），聊天锁解除时要按当前选择补搜一次。
-- 这是事件回调，不能当场搜（见Search），面板开着就记成想搜、让刷新按钮闪；面板关着LfgService已经记脏，下次打开时重搜。
-- 锁里没搜过就什么都不做；大秘境解除那条消息已经处理过的，标记也清了，这里不会再触发第二次。
function BrowsePanel:MEETINGSTONE_LFG_DATALOCK_RELEASED()
    if not LfgService.skippedFullList then
        return
    end
    LfgService.skippedFullList = nil
    -- 锁里挂上的“游戏限制了”那句要摘掉，不然补搜出结果了提示还盖在列表上。
    if self.restrictionBlockerShown then
        self.restrictionBlockerShown = nil
        self.NoResultBlocker:Hide()
        self.NoResultBlocker.Button:Show()
        self.NoResultBlocker.Label:SetText(LFG_LIST_NO_RESULTS_FOUND)
    end
    if MainPanel:IsVisible() then
        self:DoSearchOutsideInput()
    end
end

-- 活动菜单重拿一遍，下拉框按上次选择选回去。重拿过程中SetValue引起的搜索不弹受限红字（autoSearching，见Search）。
-- SetValue换了选中项会经OnSelectChanged走一次DoSearch，同样在这个范围里。
-- outsideInput：是不是从事件回调来的。是的话不能当场搜（见Search），面板开着就让刷新按钮闪。
local function ReloadActivityMenu(self, outsideInput)
    self.autoSearching = true
    self.outsideInput = outsideInput
    local dropdown = self.ActivityDropdown
    dropdown:SetMenuTable(GetActivitesMenuTable(ACTIVITY_FILTER_BROWSE))
    local before = dropdown:GetValue()
    dropdown:SetValue(Profile:GetLastSearchCode())
    -- 菜单没到时想搜的那次（第一次打开面板时菜单还没到），面板开着就补上；关着的话searchWanted留着，下次打开时搜。
    -- 上面换了选中项的话已经走过一次DoSearch（搜出去了、让按钮闪了，或者这会儿搜不了），再走一遍结果一样，不走。
    if self.searchWanted and MainPanel:IsVisible() and dropdown:GetValue() == before then
        self:DoSearch()
    end
    self.outsideInput = nil
    self.autoSearching = nil
end

function BrowsePanel:LFG_LIST_AVAILABILITY_UPDATE()
    ReloadActivityMenu(self, true)
end

-- 设置页“队伍类型过滤器整合PvP队伍”的开关：菜单的分法变了，重拿一遍。这是玩家点出来的，还在那次点击里，
-- 选中项跟着变了的话照常当场搜，不用再去点一次刷新。
function BrowsePanel:OnPackedPvpChanged()
    ReloadActivityMenu(self)
end

-- 搜索结果是逐条推过来的，每条都重排重画会把帧时间吃光，攒够一个短窗口再刷一次。
local LIST_REFRESH_DELAY = 0.15

function BrowsePanel:MEETINGSTONE_ACTIVITIES_RESULT_UPDATED()
    if self.listRefreshTimer then
        return
    end
    self.listRefreshTimer = self:ScheduleTimer('RefreshActivityList', LIST_REFRESH_DELAY)
end

-- 只由MEETINGSTONE_ACTIVITIES_RESULT_UPDATED排的那个0.15秒定时器调（不是轮询）。LfgService只在版本号变了时才发这条消息，
-- 所以这里的令牌比较一般拦不下什么，留着兜底：整条刷新链是插件最大的一块开销，令牌没变就别跑。
-- 要强制刷就显式调ActivityList:Refresh()（它会清掉令牌），别从这里绕。
function BrowsePanel:RefreshActivityList()
    self.listRefreshTimer = nil
    local list = self.ActivityList
    local token = list:GetChangeToken()
    if token ~= nil and token == list:GetLastChangeToken() then
        return
    end
    self.ActivityList:Refresh()
end

-- 被服务端节流（失败原因throttled）后刷新按钮的冷却秒数：连着被节流一次比一次长；搜成功一次、或离上次节流超过THROTTLE_RESET_SECONDS都从头算。
-- 自己点出来的搜索最多到20秒（冷却期间不发搜索，两次节流至少隔一档冷却）；40、60只有冷却期间暴雪或别的插件发的搜索也被节流时才会走到。
-- 冷却完不自动续搜，按钮亮起来由玩家自己点。别的失败原因（超时、没给原因）照旧只走2秒冷却。
local THROTTLE_COOLDOWNS = { 5, 10, 20, 40, 60 }
-- 两次节流隔这么久就算新的一轮：上一档最多20秒，停过15秒以上再点不该继续按连点涨到40。
local THROTTLE_RESET_SECONDS = 15

function BrowsePanel:MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED(event, isFailed, reason)
    self.lastReceived = time()
    self.lastSearchFailed = isFailed and true or false
    local throttled = isFailed and reason == 'throttled'
    if throttled then
        self:StartThrottleCooldown()
    elseif not isFailed then
        self.throttleCount = nil
        self.lastThrottleAt = nil
    end
    -- 结果回来了（不管成功失败），上一次搜索就不算还在路上了。
    local queued = self:ClearSearchInFlight()
    self.SearchingBlocker:Hide()

    local resultCount = LfgService:GetActivityCount()

    if (Restriction:IsRestricted() or Restriction:IsDataLocked()) and resultCount == 0 then
        -- 受限/首领战锁里整轮结果被跳过，这时候说“没有找到队伍”是误导。
        self:ShowRestrictionBlocker()
    else
        self.restrictionBlockerShown = nil
        self.NoResultBlocker:SetShown(resultCount == 0)
        self.NoResultBlocker.Label:SetText(isFailed and [[|TInterface\DialogFrame\UI-Dialog-Icon-AlertNew:30|t  ]] ..
            (throttled and L['搜索过于频繁，请稍后再试'] or LFG_LIST_SEARCH_FAILED) or LFG_LIST_NO_RESULTS_FOUND)
        self.NoResultBlocker.Button:SetShown(not isFailed)
    end
    self.ActivityList:Refresh()
    -- 在路上时用户又换了别的：这是事件回调，不能接着发最新那次（见Search），旧条件的结果照常摆出来，记成想搜、刷新按钮闪。
    -- 放在摆结果之后：列表空着时先让玩家看到这是旧条件的结果，再让按钮闪。
    -- 被节流时排着的那次也发不出去（上面刚挂了退避冷却，Search会挡），冷却完玩家点刷新时按当时的选择搜。
    if queued then
        self:DoSearchOutsideInput()
    end
end

function BrowsePanel:MEETINGSTONE_OPEN()
    -- 打开面板是玩家点的（见MainPanel的OnShow）。哪个事件回调中途出错、把“不在点击里”的标记留住了的话，这里清掉，
    -- 不然之后的搜索全被当成不能发。
    self.outsideInput = nil
    self.filterHinting = nil
    -- 2秒冷却的计时器万一因为什么原因没回来，重开面板就强制解锁。
    -- 被节流的退避冷却不解：关开一次面板就解锁等于绕过退避，它最长60秒（一般到不了，见THROTTLE_COOLDOWNS），会按时回来。
    if not self.throttleCooldown then
        if self.disableRefreshTimer then
            self:CancelTimer(self.disableRefreshTimer)
            self.disableRefreshTimer = nil
        end
        self.RefreshButton:Enable()
    end
    -- 活动菜单还没到就再要一次（暴雪的组队窗口每次打开都要）。到了以后LFG_LIST_AVAILABILITY_UPDATE补搜。
    if not self.ActivityDropdown:GetMenuTable() then
        C_LFGList.RequestAvailableActivities()
    end
    -- 上次没搜成的不算“刚搜过”：重开面板再搜一次，还在退避冷却里的由Search挡。
    if not self.searchWanted and not LfgService:IsDirty() and not self.lastSearchFailed and self.lastReceived and time() - self.lastReceived < 300 then
        return
    end
    -- 打开面板那次自动搜，受限时不弹红字（见Search）。
    self.autoSearching = true
    self:DoSearch()
    self.autoSearching = nil
end

-- 活动总数和受限提示

-- 右下角活动总数那行：受限时在后面挂一句黄字，不另加控件、不动布局。用短文案，分数过滤挪到底栏后空间不够。
function BrowsePanel:UpdateActivityTotals()
    if Restriction:IsRestricted() then
        self.ActivityTotals:SetFormattedText(L['总数:%d/%d'] .. '  |cffffd200%s|r',
            self.ActivityList:GetItemCount(), LfgService:GetActivityCount(), L['受限·暂停'])
    else
        self.ActivityTotals:SetFormattedText(L['总数:%d/%d'],
            self.ActivityList:GetItemCount(), LfgService:GetActivityCount())
    end
end

-- 搜到了队伍、过滤后一条不剩时，列表空白一片，看不出是过滤藏光了：摆一句说明和被藏的条数。
-- 不给“恢复过滤”按钮：能藏队伍的过滤散在好几处（通用过滤、大秘境/团本/PvP面板、职业、分数、职责勾选、
-- 隐藏已拒绝、屏蔽名单），一个按钮清不全，清全了又是一次改掉玩家存着的好几样设置。
-- 优先级：搜索中遮罩、受限提示、收到结果时的“没有找到/搜索失败”在显示时它都不出来。
-- 聊天锁里搜的那轮没收（skippedFullList），列表还是锁前的：换了分类会一条不剩，那不是过滤藏的，改说受限。
function BrowsePanel:UpdateFilteredHint()
    local total = LfgService:GetActivityCount()
    local empty = total > 0 and self.ActivityList:GetItemCount() == 0
    local covered = self.SearchingBlocker:IsShown() or self.NoResultBlocker:IsShown()
    local skipped = LfgService.skippedFullList
    if empty and not covered and skipped and Restriction:IsDataLocked() then
        self:ShowRestrictionBlocker()
        return
    end
    local show = empty and not covered and not Restriction:IsRestricted()
    if show then
        self.FilteredBlocker.Label:SetFormattedText(L['当前过滤条件下没有队伍（%d支被过滤）'], total)
    end
    self.FilteredBlocker:SetShown(show)
end

-- 记成想搜（searchWanted）。这一下是过滤提示（FilterHint）记上的、之前没别人记过，另记归属filterWanted，
-- 改回已搜的那份时只撤这一份（UndoFilterHint）；别的来源（菜单没到、面板没开、受限、在途排着、超时）一记就归它们，过滤撤不掉。
function BrowsePanel:MarkSearchWanted()
    if not self.filterHinting then
        self.filterWanted = nil
    elseif not self.searchWanted then
        self.filterWanted = true
    end
    self.searchWanted = true
end

-- 想搜但这次发不出去（不在点击/按键里，或客户端拦下了）：记成想搜，刷新按钮闪起来，不弹字。
-- 玩家点刷新、换分类、回车、重开面板时照常搜，搜出去就停（Search）。
-- 闪的归属跟想搜一样分开记（filterFlash）：过滤提示点亮的才归过滤，按钮已经在为别的原因闪就不归。
function BrowsePanel:NeedSearchInput()
    if not self.filterHinting then
        self.filterFlash = nil
    elseif not self.searchNeedsInput then
        self.filterFlash = true
    end
    self:MarkSearchWanted()
    self.searchNeedsInput = true
    self.RefreshButton:SetFlashing(true)
end

-- 列表空着时，用现成的无结果提示框把原因直接摆在列表上。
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
        -- 受限期间整轮结果被LfgService跳过、不发消息，在途的那次等不到结果了，不清的话之后的搜索全排在它后面发不出去。
        -- 结果被跳过时LfgService记了skippedFullList，离开受限会按当前选择补搜（下面else那段）；
        -- 排着的那次再记成searchWanted，结果连跳过都没等到的话，下次打开面板时补。
        if self:ClearSearchInFlight() then
            self:MarkSearchWanted()
        end
        -- 受限时冷却结束也不闪（见OnRefreshTimer），退避期间记的那笔直接作废。
        self.throttleFilterHint = nil
        self.SearchingBlocker:Hide()
        self:UpdateRestrictionHint()
    else
        -- 受限期间跳过的整轮结果得补回来，否则列表会一直停在旧数据。
        local resend = LfgService.skippedFullList
        if resend then
            LfgService.skippedFullList = nil
            self.NoResultBlocker:Hide()
            self.NoResultBlocker.Button:Show()
        end
        -- 受限时挂上的“游戏限制了”那句，离开受限要摘掉（上面要补搜时已经藏了的不再动）。
        -- 搜过且确实没结果就换回“没有找到”（跟收到结果时同一个判据），没搜过就整个藏起来。
        if self.restrictionBlockerShown then
            self.restrictionBlockerShown = nil
            if self.NoResultBlocker:IsShown() then
                self.NoResultBlocker.Label:SetText(LFG_LIST_NO_RESULTS_FOUND)
                self.NoResultBlocker.Button:Show()
                self.NoResultBlocker:SetShown(self.lastReceived ~= nil and LfgService:GetActivityCount() == 0)
            end
        end
        self:UpdateActivityTotals()
        -- 跳过的那轮、进受限时排着的那次（searchWanted）都要补搜，不然下拉框是新选的、列表还是旧条件的结果。
        -- 这是事件回调，不能当场搜（见Search）：面板开着就记成想搜、刷新按钮闪；关着的话下次打开面板时搜（记了脏或searchWanted）。
        -- 放在摘提示之后，先把受限提示换回正常状态。
        if (resend or self.searchWanted) and MainPanel:IsVisible() then
            self:DoSearchOutsideInput()
        end
    end
end

-- 报名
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
    elseif issecretvalue(numActiveApplications) then
        -- 读不到就不比，按申请状态未知处理（跟满额替换、建队失败原因两处读同一个数时一致）。
        return false, L['读不到申请状态，稍后再试']
    elseif numActiveApplications >= MAX_LFG_LIST_APPLICATIONS then
        -- 第三个返回值让双击走“替换最早申请”，别处只认前两个。
        -- 下面几项有一项不过的话，取消一条也还是申请不了，不给这个码，免得玩家白取消一条。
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

-- 申请状态变了（取消、被拒、超时、强制清空）按当前选中的重判一次申请按钮：
-- 申请满5条时它是灰的，少了一条得能亮回来。按钮没露出来就不管，露出来时OnShow会判。
function BrowsePanel:LFG_LIST_APPLICATION_STATUS_UPDATED()
    -- 替换申请取消后名额释放不一定马上来事件；这里顺手清掉防连点的记录。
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

-- 暴雪的LFGListApplicationDialog_Show一上来就拿GetSearchResultInfo(id).activityIDs[1]去比较：
-- 表没了（队伍撤了）或受限场景里是secret，由插件调起的这段执行就报错、申请框打不开。先自己读一遍，读不到就提示，不调它。
function BrowsePanel:SignUp(activity)
    if not activity or activity:IsExpired() then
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

-- 双击申请
-- 接受邀请后到真正进组前的这几秒不发申请（秒）。
local JOIN_SETTLE_TIME = 3

-- 接受邀请走的是C_LFGList.AcceptInvite，自动进组点的、玩家自己点的都经过它，在这里记时间。
local inviteAcceptedAt
hooksecurefunc(C_LFGList, 'AcceptInvite', function()
    inviteAcceptedAt = GetTime()
end)

-- 双击申请报的职责就是申请框/职责小窗里勾的那三个；只认GetAvailableRoles放行的，返回三个布尔。
local function GetQuickApplyRoles()
    local availTank, availHealer, availDPS = C_LFGList.GetAvailableRoles()
    local _, lfgTank, lfgHealer, lfgDPS = GetLFGRoles()
    return (lfgTank and availTank) and true or false,
        (lfgHealer and availHealer) and true or false,
        (lfgDPS and availDPS) and true or false
end
-- 满额替换（BrowseApply.lua）点确定时也按这一刻的职责发。
BrowsePanel.GetQuickApplyRoles = GetQuickApplyRoles

-- 这一条队伍本身能不能申请。读的是当下的搜索结果，不是列表里那份可能过期的缓存。
-- 读不到（撤牌、受限）就当不能申请：宁可让用户再点一次，也别把申请发到一个看不清的队伍上。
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

-- 自己身上的申请处在中间态时不发：有邀请没回、刚接受邀请还没进组、职责确认没结束、队伍申请还在等确认。
-- 这时候再发一个申请，服务端处理完进组以后客户端会留下一条它已经不认的申请，本次登录一直算“正在申请”，
-- 申请和建队都被挡，只有重登能清。暴雪的申请按钮不查这些，因为它要开框、勾职责、点确定，碰不上这几帧；
-- 双击是一下就发，正好会撞上（尤其开着自动进组，邀请一到当帧就接受了）。
-- 读不到（secret）也按不能发算。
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

-- 申请框里的备注存在C侧，ApplyToGroup会把它一起发出去。暴雪自己的申请框换了活动就清掉它；
-- 双击不走申请框，这里照它的规矩清，免得给A本写的话发到B本的队长那。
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
    -- 自动进组看它：刚发出申请时邀请先等一下再接受（见AutoJoin.lua）。
    self.quickApplySentAt = GetTime()
end

-- 先过跟申请按钮一样的那串检查，再看自己的申请是不是在中间态，再查这条队伍本身，都过了才发。
-- 哪一步不过就在屏幕中间给原因，不然申请发没发出去全靠猜。
function BrowsePanel:QuickApply(activity)
    local usable, reason, code = self:CheckSignUpStatus(activity)
    if not usable then
        if code == 'max' then
            -- 双击还要勾过职责才发；没勾的话先说这个，别让玩家取消了一条才发现发不出去。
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

-- 搜索
-- 搜出去以后刷新按钮灰多少秒（本地冷却，下面说的“2秒冷却”就是它）。
local REFRESH_COOLDOWN = 2

function BrowsePanel:DoSearch()
    -- 先别急着显示“搜索中”：Search()有几条提前返回的路径（在集合里、本帧搜过、下拉框没选、面板不可见），
    -- 不会真的发起搜索，也就收不到结果事件，遮罩会一直挂着转圈。所以让它返回有没有发起，发起了才显示。
    local started, reason = self:Search()
    if not started then
        -- 菜单还没到、面板没开着，这两种是这次想搜却发不出去：记下来，菜单到了或面板打开时补一次。
        -- 别的原因不记：在集合里和本帧搜过，马上或刚刚就有一次真搜索；受限时补了也是白搜。
        if reason == 'menu' or reason == 'hidden' then
            self:MarkSearchWanted()
        end
        -- 这次没发起，但上一次可能还在路上，那样遮罩得留着、按钮也别放开，不然结果没回来遮罩就没了，刷新按钮也能连点。
        -- 判据只认“上一次真发起过且还没收到结果”：提前返回的路径不产生结果事件，靠事件清标志会永远等不到。
        if not self.searchPending and not self.disableRefreshTimer then
            self.SearchingBlocker:Hide()
            self.RefreshButton:Enable()
        end
        return false
    end
    -- 在途标记在Search里发请求之前就置上了。失败事件是同步派发的，可能在发的那一下就回来、把标记清掉，
    -- 那时结果提示已经摆好，遮罩别再挂上去（挂上就一直转圈）。
    if self.searchPending then
        self.SearchingBlocker:Show()
        self.NoResultBlocker:Hide()
    end
    self.RefreshButton:Disable()
    -- 本地2秒冷却：刷新按钮按太快会把搜索打成串，客户端那边节流后就一段时间搜不出东西。
    -- 计时器万一卡住，关集合石面板再打开会强制点亮（见MEETINGSTONE_OPEN）。
    -- 被节流的失败事件也是同步派发的，可能在发的那一下就回来、已经挂上了退避冷却，别拿2秒盖掉它。
    if not self.throttleCooldown then
        self:CancelTimer(self.disableRefreshTimer)
        self.disableRefreshTimer = self:ScheduleTimer('OnRefreshTimer', REFRESH_COOLDOWN)
    end
    return true
end

-- 事件回调、定时器里想搜一次用这个，别直接调DoSearch：照样过一遍Search的门槛（受限、冷却、菜单、面板开没开、在途），
-- 但不调C_LFGList.Search，只记成想搜、刷新按钮闪（见Search里outsideInput那段）。
-- 这条路上的都不是玩家自己搜的，受限时不弹红字（autoSearching，见Search）。
function BrowsePanel:DoSearchOutsideInput()
    self.autoSearching = true
    self.outsideInput = true
    self:DoSearch()
    self.outsideInput = nil
    self.autoSearching = nil
end

-- 发出搜索后等结果的最长时间，见OnSearchTimeout。
local SEARCH_TIMEOUT = 10
-- 过滤条件变了以后多少秒里不再动作：连着勾选、取消，只在头一下和停手后各看一次，中间只做本地过滤。
local FILTER_COOLDOWN = 1

-- 返回true表示这次真的发起了搜索，调用方靠它决定要不要显示“搜索中”。没发起时第二个返回值是原因：
-- set（在集合里）、frame（本帧搜过）、restricted（受限）、throttled（被节流后的冷却还没完）、
-- menu（活动菜单还没到或没选中）、hidden（面板没开着）、
-- queued（上一次还在路上，这次记下来等它回来再发，或者跟在途那次一样不用再发）、
-- input（不在点击/按键里，没调，等玩家点）、blocked（调了，被客户端拦下）。
-- 原因也记在lastSearchSkip上，排查“打开了不自动搜”时/dump MeetingStone_BrowsePanel.lastSearchSkip看。
local function Skip(self, reason)
    self.lastSearchSkip = reason
    return false, reason
end

-- 一次搜索的签名：下拉框选中项加搜索框里的字。搜索框不是这个活动的全名时（自己打了字、暴雪写进了任务名）不按活动搜，
-- 第二个返回值就是nil。Search用它认“跟在途那次一样不用再发”，AdoptExternalSearch用它把暴雪发出去的那次记成在途的，两边必须是同一个算法。
local function SearchSig(self, activityItem)
    local activityId = activityItem.activityId
    if self.SearchBox:GetText() ~= activityItem.fullName then
        activityId = nil
    end
    local sig = table.concat({ tostring(activityItem.categoryId), tostring(activityItem.baseFilter), tostring(activityId),
        tostring(activityItem.value), self.SearchBox:GetText(), tostring(MEETINGSTONE_UI_DB.SCORE) }, '|')
    return sig, activityId
end

-- 这次搜索让服务端先筛的参数（ServerFilter.lua）。跟签名分开记：签名还管“是不是那次任务搜索”，
-- 勾一下过滤不该把任务搜索作废。
function BrowsePanel:GetServerFilter(activityItem, activityId)
    local categoryId = activityItem.categoryId
    local score = MEETINGSTONE_UI_DB.SCORE
    score = math.max(type(score) == 'number' and score or 0, GroupFilter.GetScoreFloor())
    return ServerFilter.Build(categoryId, activityId, self.RaidFilter, self.SeasonFilter, self.SeasonFilterExclude,
        score, Profile:GetRoleFilters(), GroupFilter.GetRoleTakeover(categoryId))
end

function BrowsePanel:Search()
    if self:InSet() then
        return Skip(self, 'set')
    end
    if self.searchedInFrame then
        return Skip(self, 'frame')
    end
    -- 大秘境里搜了也收不到结果（见Restriction.lua），别静默失败，把原因说清楚。
    -- 红字只在面板开着、玩家自己点的时候弹（刷新、换分类、回车）：面板没开（加载时菜单到了自动搜）、
    -- 打开面板那次自动搜都不弹，面板里那行受限提示已经说了。
    if Restriction:IsRestricted() then
        self.SearchingBlocker:Hide()
        if not self.autoSearching and MainPanel:IsVisible() then
            Restriction:NotifyBlocked(L['当前场景游戏限制了插件读取队伍信息，暂时刷新不了'])
        end
        self:UpdateRestrictionHint()
        return Skip(self, 'restricted')
    end
    -- 被节流后的冷却期里谁来搜都不发（换分类、回车、重开面板），发了只会接着被节流、冷却越拉越长。
    -- 不记成想搜、当场也不闪（按钮灰着）：冷却完不自动续搜，刷新按钮亮了玩家自己点。
    -- 这期间改过过滤的，ServerFilterChanged另记一笔，冷却结束时只让按钮闪一下（见OnRefreshTimer）。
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

    -- 同一时刻只留一个搜索在路上：上一次还没回来时，跟它一样的请求不再发，不一样的记一笔，结果回来再发最新那次。
    -- 只记“要不要再搜”，不记要搜什么：补搜时照样从下拉框和搜索框现读，读到的就是最后一次的选择。
    -- 最后一次又选回在途那次的话，这笔就该销掉，所以每次都按签名和下推参数重新定，不是只置不清。
    local sig, activityId = SearchSig(self, activityItem)
    local push = self:GetServerFilter(activityItem, activityId)
    local pushKey = ServerFilter.Key(push)
    -- 搜的已经不是接过来的那次任务（改了搜索框、换了分类、清了字）：任务搜索作废，“按任务建队”收起。同一次的刷新不算。
    if self.questSearch and sig ~= self.questSearch.sig then
        self:SetQuestSearch(nil)
    end
    if self.searchPending then
        self.searchQueued = (sig ~= self.lastSearchSig or pushKey ~= self.sentPushKey) or nil
        return Skip(self, 'queued')
    end
    -- 不在玩家点击/按键里（事件回调、定时器，见DoSearchOutsideInput）：C_LFGList.Search只能在硬件事件里调，
    -- 调了也是被客户端拦下、什么都不搜，还记一条“插件导致界面行为失效”。不调，记成想搜、刷新按钮闪。
    if self.outsideInput then
        self:NeedSearchInput()
        return Skip(self, 'input')
    end
    self.searchQueued = nil
    -- 被拦时要退回去的“最后一次真搜”（见LfgService:Search返回false那段）。
    local prevSig, prevPush, prevPushKey = self.lastSearchSig, self.sentPush, self.sentPushKey
    self.lastSearchSig = sig
    self.sentPush = push
    self.shownPush = push
    self.sentPushKey = pushKey
    self.searchPending = true
    -- 结果和失败事件都没等到时（事件丢了、被别的路吞了），10秒后自己解锁，不然排着的那次永远发不出去。
    self:CancelTimer(self.searchWatchdog)
    self.searchWatchdog = self:ScheduleTimer('OnSearchTimeout', SEARCH_TIMEOUT)

    Profile:SetLastSearchCode(searchCode)
    if not LfgService:Search(categoryId, baseFilter, activityId, ServerFilter.Args(push)) then
        -- 客户端拦下了，这次没发出去，也不会有结果事件：在途的账当场撤掉，遮罩不挂、刷新按钮不用等10秒看门狗。
        -- “最后一次真搜”退回上一次（改回已搜那份撤闪按它认，见IsAtSentPush）；shownPush不退，它记的是当前过滤，本来就是这份。
        self.lastSearchSig, self.sentPush, self.sentPushKey = prevSig, prevPush, prevPushKey
        self:ClearSearchInFlight()
        self:NeedSearchInput()
        return Skip(self, 'blocked')
    end
    -- 搜索历史只记真发出去的。
    Profile:SaveSearchHistory(searchCode)
    -- 真搜出去了，退避期间改过过滤的那笔不用再提示。
    self.throttleFilterHint = nil
    -- 过滤冷却里真搜过一次：到点该跟这次比，不然刚按新条件搜完又闪。
    if self.filterCooldownTimer then
        self.filterCooldownBase = push
    end
    if self.searchNeedsInput then
        self.searchNeedsInput = nil
        self.RefreshButton:SetFlashing(false)
    end
    self.filterFlash = nil
    self.filterWanted = nil
    self:UpdateFilters()

    self.searchedInFrame = true
    -- 想搜的那次已经发出去了，不管是从哪条路发的。
    self.searchWanted = nil
    self.lastSearchSkip = nil

    C_Timer.After(0, function()
        self.searchedInFrame = nil
    end)
    return true
end

-- 任务追踪栏“找组”（QuestFindGroup.lua）：暴雪已经按任务发出了一次搜索（C_LFGList.SetSearchToQuestID把搜索框写成了那个任务），
-- 浏览页把下拉框选到那个分类（code），再把这次搜索记成自己发的：还在路上就照常挂遮罩和看门狗，结果回来照常摆，
-- 屏蔽名单、过滤、排序都走原来那条路。打开面板那次自动搜、之后选回同一个，签名一样，Search按“跟在途那次一样”跳过，
-- 不另发（连着再搜一次会被服务端节流）。
-- 下拉框选不到这个分类（菜单还没到、浏览菜单里没有）或者受限，就不接，返回false，窗口留给暴雪；这时下拉框和在途状态都不动。
-- quest是这次搜的任务（questID、activityID、categoryID、questName），接过来就记下，浏览页底部出“按任务建队”。
function BrowsePanel:AdoptExternalSearch(code, quest)
    local dropdown = self.ActivityDropdown
    if type(code) ~= 'string' or not dropdown:GetMenuTable() or Restriction:IsRestricted() then
        return false
    end
    -- 换选中项会发OnSelectChanged：在集合里只发“活动类型变了”的消息，不清搜索框、不搜（EndSet会搜，这里不调它）。
    -- 菜单里没有这一项时SetValue什么都不做，选中项不变。
    self:StartSet()
    dropdown:SetValue(code)
    self.inSet = nil
    local item = dropdown:GetItem()
    if not item or item.value ~= code then
        return false
    end
    -- 跟玩家自己在下拉框里选一样记“上次选择”（见OnSelectChanged）：不记的话活动菜单一刷新，下拉框会被选回上一次的分类。
    Profile:SetLastSearchCode(code)
    local sig, activityId = SearchSig(self, item)
    LfgService:AdoptSearch(activityId)
    self.lastSearchSig = sig
    -- 暴雪那次没带我们的下推参数：去重照当前参数记（选回同一个不另发），比宽窄时当成什么都没筛。
    self.sentPush = nil
    self.shownPush = nil
    self.sentPushKey = ServerFilter.Key(self:GetServerFilter(item, activityId))
    self.searchQueued = nil
    self.searchWanted = nil
    if self.searchNeedsInput then
        self.searchNeedsInput = nil
        self.RefreshButton:SetFlashing(false)
    end
    self.filterFlash = nil
    self.filterWanted = nil
    -- 任务只记在内存里（不进存档）；签名跟着记，之后选择一变就作废（见GetQuestSearch、Search）。
    self:SetQuestSearch(quest and {
        questID = quest.questID,
        activityID = quest.activityID,
        categoryID = quest.categoryID,
        questName = quest.questName,
        sig = sig,
    } or nil)
    -- 失败事件可能在暴雪发的那一下就同步回来了（被节流），那时结果提示已经摆好，不再挂遮罩、不当在途（挂上就转圈到看门狗）。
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

-- 接过来的任务搜索（AdoptExternalSearch记的）。给nil就是清掉；“按任务建队”按钮跟着显隐。
-- 清的地方：玩家换了活动类型、搜了别的（Search）、按任务挂上了（CreatePanel）。
function BrowsePanel:SetQuestSearch(quest)
    if self.questSearch == quest then
        return
    end
    self.questSearch = quest
    self.QuestCreateButton:SetShown(quest ~= nil)
end

-- 浏览页现在还是不是那次任务搜索：下拉框加搜索框的签名对不上（改了搜索框还没搜、选项变了）就清掉，返回nil。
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

-- 2秒本地冷却和被节流的退避冷却共用这个定时器。
-- 退避期间改过过滤（throttleFilterHint，ServerFilterChanged记的）：冷却结束时现在的下推跟最后一次真搜的那份不一样，
-- 面板开着、不受限，就让刷新按钮闪一下。只闪：定时器里不能搜（见Search），也不记成想搜，玩家点了刷新才按新条件搜。
-- 改回了已搜的那份、面板关着、受限都不闪；这笔不管闪没闪都在这里清掉，一个退避期最多闪一次。
-- 这一闪算过滤引起的（filterFlash），之后改回已搜的那份照样撤（UndoFilterHint）；按钮本来就在为别的原因闪就不归过滤。
function BrowsePanel:OnRefreshTimer()
    local hint = self.throttleCooldown and self.throttleFilterHint
    self.disableRefreshTimer = nil
    self.throttleCooldown = nil
    self.throttleFilterHint = nil
    self.RefreshButton:Enable()
    if not hint or not MainPanel:IsVisible() or Restriction:IsRestricted() then
        return
    end
    local push = self:GetCurrentPush()
    if push and not self:IsAtSentPush(push) then
        -- 记searchNeedsInput只为了真搜出去时把闪停掉（见Search），不记searchWanted：不会因为这一闪去自动搜。
        if not self.searchNeedsInput then
            self.filterFlash = true
        end
        self.searchNeedsInput = true
        self.RefreshButton:SetFlashing(true)
    end
end

-- 被节流了：按连着被节流的次数挂退避冷却，借用2秒冷却那个计时器，刷新按钮上的倒计时照样读它。
function BrowsePanel:StartThrottleCooldown()
    -- 距上次节流超过阈值就当新的一轮，别把很久以前那几次也算成连点。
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

-- 在途的搜索不算数了（结果回来、受限、超时）：只清在途的账，遮罩和按钮由调用方管。返回原来有没有排着的，发不发由调用方定。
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
    -- 等不到结果了，LfgService那边也别再当“搜索中”，不然逐条更新一直被丢，列表停着不动。
    LfgService:AbortSearch()
    -- 排着的那次：这是定时器，不能当场搜（见Search），记成想搜、刷新按钮闪。
    if self:ClearSearchInFlight() then
        self:DoSearchOutsideInput()
    end
    self.SearchingBlocker:Hide()
    -- 列表本来就空着的话，转圈一收就是一片空白：照搜索失败写一句。
    if LfgService:GetActivityCount() == 0 and not self.NoResultBlocker:IsShown() then
        self.lastSearchFailed = true
        self.NoResultBlocker.Label:SetText([[|TInterface\DialogFrame\UI-Dialog-Icon-AlertNew:30|t  ]] .. LFG_LIST_SEARCH_FAILED)
        self.NoResultBlocker.Button:Hide()
        self.NoResultBlocker:Show()
    end
    if not self.disableRefreshTimer then
        self.RefreshButton:Enable()
    end
end

-- 按下拉框和搜索框现在的选择算出的下推参数；下拉框还没选上（菜单没到）返回nil。
function BrowsePanel:GetCurrentPush()
    local item = self.ActivityDropdown:GetItem()
    if not item or not item.categoryId then
        return nil
    end
    local _, activityId = SearchSig(self, item)
    return self:GetServerFilter(item, activityId)
end

-- 这组下推是不是跟最后一次真搜出去的那份（sentPush，在途的也算）完全一样：按ServerFilter.Key比，含分类。
-- 没有sentPush（还没搜过、接过来的是暴雪那次不带下推参数的任务搜索）一律算不一样。
function BrowsePanel:IsAtSentPush(push)
    return self.sentPush ~= nil and ServerFilter.Key(push) == self.sentPushKey
end

-- 过滤变化的提示：跟DoSearchOutsideInput一样（不真搜，只记想搜、刷新按钮闪），这一下记上的闪和想搜归到过滤名下（见NeedSearchInput）。
function BrowsePanel:FilterHint()
    self.filterHinting = true
    self:DoSearchOutsideInput()
    self.filterHinting = nil
end

-- 过滤改回了最后一次真搜的那份（IsAtSentPush）：撤掉过滤引起的提示，返回true；不是就什么都不动，返回false。
-- 只撤归过滤的那几样：闪（filterFlash）、想搜（filterWanted）、退避期间那笔（throttleFilterHint）；别的来源记的闪和想搜不动。
-- 在途的就是这份时，过滤变化排上的“回来再搜”也销掉（跟Search里排队的判据一样）。不取消在途搜索，不动sentPush/shownPush。
function BrowsePanel:UndoFilterHint(push)
    if not self:IsAtSentPush(push) then
        return false
    end
    self.throttleFilterHint = nil
    if self.filterFlash then
        self.filterFlash = nil
        self.searchNeedsInput = nil
        self.RefreshButton:SetFlashing(false)
    end
    if self.filterWanted then
        self.filterWanted = nil
        self.searchWanted = nil
    end
    if self.searchPending and self.searchQueued then
        local item = self.ActivityDropdown:GetItem()
        if item and SearchSig(self, item) == self.lastSearchSig then
            self.searchQueued = nil
        end
    end
    return true
end

-- 两次下推是不是筛的不一样了：放宽、收窄、有宽有窄都算；同一组参数、换了分类不算（换分类的地方自己会搜）。
local function PushChanged(old, new)
    return ServerFilter.IsWider(old, new) or ServerFilter.IsWider(new, old)
end

-- 过滤条件变了（勾选、开关、面板重置），调用方已经让本地过滤刷过，列表马上就是新条件的样子；这里只管提示刷新。
-- 放宽了，服务端那份旧结果补不回被砍掉的队伍；收窄了，旧结果是超集、列表没错，但不是按新条件搜的那份。
-- 两种都走DoSearchOutsideInput：这条路从不真搜，只记成想搜、刷新按钮闪，玩家点了刷新才按新条件搜。
-- 比的是“上一次过滤生效时的参数”（shownPush），不是最后一次真发出的搜：收窄那次没搜时sentPush还是更宽的旧参数，
-- 拿它比会把“从英雄放宽到英雄+普通”当成没变，放宽就永远不提示。
-- 头一下有变化就提示并开FILTER_COOLDOWN秒冷却，基准另记一份（filterCooldownBase）；冷却里只记shownPush、不再提示，
-- 到点再比一次（OnFilterCooldown）。参数没变的不提示也不开冷却；没有shownPush（还没搜过、刚接过任务搜索）时这一下只记基准，从下一次变化起才比。
-- 被节流的退避冷却里（throttleCooldown）这一下搜不出去、按钮灰着也不闪（见Search）：参数变了就记一笔throttleFilterHint，
-- 冷却结束时再看要不要闪（OnRefreshTimer）。
-- 改回了最后一次真搜的那份（sentPush）：撤掉过滤引起的闪和想搜、退避期间那笔（UndoFilterHint），不再提示也不开冷却。
function BrowsePanel:ServerFilterChanged()
    local push = self:GetCurrentPush()
    if not push then
        return
    end
    local shown = self.shownPush
    self.shownPush = push
    if self:UndoFilterHint(push) then
        return
    end
    if self.throttleCooldown and shown and PushChanged(shown, push) then
        self.throttleFilterHint = true
    end
    if self.filterCooldownTimer or not shown or not PushChanged(shown, push) then
        return
    end
    self.filterCooldownBase = push
    self.filterCooldownTimer = self:ScheduleTimer('OnFilterCooldown', FILTER_COOLDOWN)
    self:FilterHint()
end

-- 冷却到点：现在的参数跟冷却开始时（冷却里真搜过就是搜的那次）比，宽了、窄了都再提示一次，没变或换了分类不动。
-- 已经改回最后一次真搜的那份就不提示（冷却里来回一次，到点不再闪）。
-- 定时器里不能当场搜（见Search），FilterHint只记想搜、刷新按钮闪。
function BrowsePanel:OnFilterCooldown()
    local base = self.filterCooldownBase
    self.filterCooldownTimer = nil
    self.filterCooldownBase = nil
    local push = self.shownPush
    if not push or self:UndoFilterHint(push) then
        return
    end
    if base and PushChanged(base, push) then
        self:FilterHint()
    end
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

-- 过滤
-- 列表变了没有的令牌：只认数据版本。过滤条件变化走SetFilterText -> Refresh()，Refresh会作废上次令牌，
-- 所以不拼过滤条件也不会漏刷。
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

-- 清第一个框就会存一次过滤、回填所有框并把inUpdateFilters挂到下一帧，后面几个框的清空全被挡掉。
-- 所以先关掉逐框保存，全清完再存一次。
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

-- 对外接口
-- 给外部（整合包这类宿主、皮肤、排障脚本）直接拿模块用。这个接口一直有，算对外接口，别删。
_G.MeetingStone_BrowsePanel = BrowsePanel
