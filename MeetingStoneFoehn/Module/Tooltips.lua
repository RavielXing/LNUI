-- 活动、申请人、最近玩友三套tooltip和延迟隐藏。方法挂在MainPanel上，三套共用MainPanel.GameTooltip。
local pairs = pairs
local ipairs = ipairs
local type = type
local format = format
local C_Timer = C_Timer
BuildEnv(...)
-- 被暴雪隐藏的标题/说明占位。暴雪全局有就用它，没有就用本地化兜底；文件加载时取一次。
local HIDDEN_TITLE_TEXT = rawget(_G, 'CENSORED_LFG_GROUP_NAME') or L['招募内容已隐藏']
local HIDDEN_COMMENT_TEXT = rawget(_G, 'CENSORED_LFG_COMMENT') or L['说明已被隐藏']
-- 公用
-- 聚合模式用的三张表，外层表复用，每次重建前清空（里面的数组和条目直接丢掉，下次现建）：
--   tooltipRoles[职责] = { 条目, 条目, ... }，条目是 { class, count, name, spec, leaver, color }。数组有序：
--     职业按成员表里第一次出现排，同一个职业的几条（不同专精、逃跑者单列的）挨在一起，职业里也按第一次出现排。
--     别改回按职业代码当键、pairs遍历：那样每次悬停顺序都可能变，同职业的两行还会被别的职业隔开。
--   tooltipRoleEntry[职责|职业|专精(|leaver)] = 条目：合并同职业同专精时查它，不用在数组里找。
--   tooltipExtraRoles：不是坦克/治疗/输出的职责，按第一次出现排，接在三种后面画。
local tooltipRoles = {}
local tooltipRoleEntry = {}
local tooltipExtraRoles = {}

local function ClearTooltipCache()

    for k in pairs(tooltipRoles) do
        tooltipRoles[k] = nil
    end

    for k in pairs(tooltipRoleEntry) do
        tooltipRoleEntry[k] = nil
    end

    for i = #tooltipExtraRoles, 1, -1 do
        tooltipExtraRoles[i] = nil
    end
end

local FanList = Addon.FanList
-- 逃跑者（暴雪叫“钥石逃亡者”）那个图标，接在成员行末尾，跟暴雪自己的搜索结果提示框一样（LFGList.lua）。
-- 用转义串不用CreateAtlasMarkup：这里每画一行都要拼一次，不用每次调函数。
local LEAVER_ICON = '|A:groupfinder-icon-leaver:12:12|a'
local LEAVER_MARK = ' ' .. LEAVER_ICON
-- 整队有没有逃跑者：提示框末尾那行看它。读不到的成员（false）不算。
local function HasLeaver(rows)

    for i = 1, (rows and #rows or 0) do
        local m = rows[i]

        if m and m.isLeaver then
            return true
        end
    end

    return false
end

-- 有没有能列出来的成员：成员块前那条分隔线看它，一个都列不出时别留一条孤零零的线。
-- 读不到的成员（false）不算；needRole时还要读得到职业和职责（名字模式只列这种，跟AddRoleNameLines同一判断）。
local function HasListedMember(rows, needRole)

    for i = 1, (rows and #rows or 0) do
        local m = rows[i]

        if m and (not needRole or (m.class and m.role)) then
            return true
        end
    end

    return false
end

-- 专精名（按自己的性别取，暴雪的专精名分男女）。只有申请人tooltip用；local要写在用它的函数前面。
local function GetSpecNameBySpecID(specID)
    return select(2, GetSpecializationInfoByID(specID, UnitSex('player')))
end

-- 隐藏时清掉上次画的是哪一条，不然再悬停同一条会被当成还显示着，不重建。
local function HookTooltipHide(tooltip)
    if not tooltip or tooltip.__msHideHooked then return end
    tooltip.__msHideHooked = true
    tooltip:HookScript('OnHide', function(self)
        self.__msId = nil
        -- 对象引用也放掉，别让一个已经出池的活动对象挂在tooltip上。
        self.__msActivity = nil
    end)
end

-- 活动提示框是不是正显示着这一条、数据也没刷过（判据的说明见OpenActivityTooltip）。建框和进入延迟两处共用这一个判断。
local function IsShowingActivity(tooltip, activity)
    return tooltip.__msId == activity:GetID() and tooltip.__msActivity == activity
        and tooltip.__msRoster == activity:GetRosterVersion() and tooltip.__msRev == activity:GetRevision()
        and tooltip:IsShown()
end

-- 底部“粉丝：xxx”那行
local function GetLaonongFanNames(activity)
    return FanList.GetFanNamesText(activity)
end

-- 队员行显示名字（设置里“地下城/团本提示框显示队员名字”）。去掉“-服务器”只为显示，row.name别改：粉丝判定、屏蔽要原名。
-- 读不到（nil、空串、secret）给nil，调用方退回职业名。LfgService出口已经把secret清成nil了，这里只是兜底。
local function MemberDisplayName(m)
    local name = m.name

    if issecretvalue(name) or type(name) ~= 'string' then
        return nil
    end

    local dash = name:find('-', 1, true)

    if dash then
        name = name:sub(1, dash - 1)
    end

    if name == '' then
        return nil
    end

    return name
end

-- 提示框末尾那行的逃跑者名字：“名字1、名字2”，每个名字按职业上色（内嵌颜色码，“逃兵：”照旧红字）。
-- 名字读不到的跳过；一个都没读到给nil，调用方退回暴雪那句整队警告。
local function LeaverNamesText(rows)
    local text

    for i = 1, (rows and #rows or 0) do
        local m = rows[i]
        local name = m and m.isLeaver and MemberDisplayName(m)

        if name then
            local color = RAID_CLASS_COLORS[m.class]

            if color then
                name = color:WrapTextInColorCode(name)
            end

            text = text and (text .. L['、'] .. name) or name
        end
    end

    return text
end

-- 名字模式：不聚合，每人一行，职责组按坦克、治疗、输出排（别用pairs，顺序会乱）。
-- 组内同职业挨着：职业按成员表里第一次出现排，同职业的人按成员本来的顺序。
local MEMBER_NAME_ROLES = { 'TANK', 'HEALER', 'DAMAGER' }
local MEMBER_NAME_ROLE_FIXED = { TANK = true, HEALER = true, DAMAGER = true }
-- 名单标记/备注：只在提示框里显示，不藏队、不进过滤。
local LIST_BLOCK_MARK = ' |cffff2020×|r'

local function IsBlockedName(name)

    if type(name) ~= 'string' or issecretvalue(name) then
        return false
    end

    local key = Profile:BlockKey(name)

    if not key then
        return false
    end

    local _, withLeader, leaderOnly = Profile:GetBlockMaps()

    return leaderOnly[key] == true or withLeader[key] == true
end

-- 返回：备注（没有就是nil）、是不是白名单。
-- 备注按名单里存的名字记（白名单是BlockKey，黑名单可能是老的本服裸名），暴雪给的名字同服时不带服务器，
-- 不能拿来直接查：白名单先换成BlockKey，黑名单照FollowList.Follow的办法把对得上的几条都看一遍。
local function ListNote(name)

    if type(name) ~= 'string' or issecretvalue(name) then
        return nil, false
    end

    if FollowList.IsFollowed(name) then
        local note = FollowList.GetNote(Profile:BlockKey(name))

        return note ~= '' and note or nil, true
    end

    if IsBlockedName(name) then
        local stored = Profile:BlockedNames(name)

        if stored then
            for n in pairs(stored) do
                local note = Profile:GetBlockNote(n)

                if note ~= '' then
                    return note, false
                end
            end
        end
    end

    return nil, false
end

-- 名字模式一个人那行。
local function AddMemberNameLine(tooltip, m, showLeaver)
    -- 缩进跟聚合时只有一个人的那行一样。
    local text = '      ' .. (MemberDisplayName(m) or m.classLocalized or '?')

    if m.specLocalized then
        text = text .. '（' .. m.specLocalized .. '）'
    end

    local memberName = m.name

    if type(memberName) == 'string' and not issecretvalue(memberName) then
        if FollowList.IsFollowed(memberName) then
            text = text .. ' ' .. FollowList.MARK
        elseif IsBlockedName(memberName) then
            text = text .. LIST_BLOCK_MARK
        end
    end

    if showLeaver and m.isLeaver then
        text = text .. LEAVER_MARK
    end

    local color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
    tooltip:AddLine(text, color.r, color.g, color.b)
end

-- 名字模式本职责里已经画过的职业/专精。文件级复用，每个职责、每个职业开头各清一次：
-- 同一个职业可能在几个职责里都有人，同一个职业也可能有几种专精。
local nameDrawnClass = {}
local nameDrawnSpec = {}

local function ClearDrawn(t)

    for k in pairs(t) do
        t[k] = nil
    end
end

local function AddRoleNameLines(tooltip, rows, role, showLeaver)
    ClearDrawn(nameDrawnClass)
    local count = 0

    for i = 1, #rows do
        local m = rows[i]

        if m and m.class and m.role == role then
            count = count + 1
        end
    end

    if count == 0 then
        return
    end

    tooltip:AddLine(format(L['%s（%d）：'], _G[role] or role, count))

    for i = 1, #rows do
        local m = rows[i]
        -- 受限环境里读不到的成员是false，跳过；跟聚合那条一样，没职业、没职责的不列。
        -- 碰到一个职业第一次出现，就把这个职业的人按专精第一次出现分组、逐组画完；后面再碰到这个职业跳过。
        -- 不排序、不分桶：40人一个职责最多13个职业×4种专精×40次比较，不建表。
        if m and m.class and m.role == role and not nameDrawnClass[m.class] then
            local class = m.class
            nameDrawnClass[class] = true
            ClearDrawn(nameDrawnSpec)

            for j = i, #rows do
                local n = rows[j]

                if n and n.class == class and n.role == role then
                    local spec = n.specLocalized or ''

                    if not nameDrawnSpec[spec] then
                        nameDrawnSpec[spec] = true

                        for k = j, #rows do
                            local x = rows[k]

                            if x and x.class == class and x.role == role and (x.specLocalized or '') == spec then
                                AddMemberNameLine(tooltip, x, showLeaver)
                            end
                        end
                    end
                end
            end
        end
    end
end

local function AddMemberNameLines(tooltip, rows, showLeaver)

    for i = 1, #MEMBER_NAME_ROLES do
        AddRoleNameLines(tooltip, rows, MEMBER_NAME_ROLES[i], showLeaver)
    end

    -- 职责不是这三种的（进组没选职责之类）聚合那条也会列，这里别丢，按第一次出现的顺序接在后面。
    for i = 1, #rows do
        local m = rows[i]
        local role = m and m.class and m.role

        if role and not MEMBER_NAME_ROLE_FIXED[role] then
            local first = true

            for j = 1, i - 1 do
                local prev = rows[j]

                if prev and prev.class and prev.role == role then
                    first = false
                    break
                end
            end

            if first then
                AddRoleNameLines(tooltip, rows, role, showLeaver)
            end
        end
    end
end

-- 聚合模式的职责块：头一行是“职责（人数）：”，下面按职业/专精逐行。
-- 顺序固定坦克→治疗→输出，别再按pairs转（那样每次悬停顺序都可能变）。
local function AddRoleClassBlock(tooltip, role)
    local entries = tooltipRoles[role]

    if not entries then
        return
    end

    local count = 0

    for i = 1, #entries do
        count = count + entries[i].count
    end

    tooltip:AddLine(format(L['%s（%d）：'], _G[role] or role, count))
    -- 按数组顺序画：同职业挨着，顺序跟成员表第一次出现一致（见文件头tooltipRoles的注释）。
    for i = 1, #entries do
        local entry = entries[i]
        local text = '   '

        if entry.count > 1 then
            text = text .. entry.count .. ' '
        else
            text = text .. '   '
        end

        text = text .. entry.name

        if entry.spec then
            -- 括号用全角，跟界面其它地方一致。
            text = text .. '（' .. entry.spec .. '）'
        end

        if entry.leaver then
            text = text .. LEAVER_MARK
        end

        -- 整行用职业色，不用内嵌颜色码，免得只有一半上色。
        tooltip:AddLine(text, entry.color.r, entry.color.g, entry.color.b)
    end
end

-- 战争模式的图标（暴雪PvP天赋页战争模式开关上那对剑，图集名pvptalents-warmode-swords）。浏览页“活动类型”列也挂同一个。
local WAR_MODE_MARK = '|A:pvptalents-warmode-swords:14:14|a'
-- 活动
function MainPanel:OpenActivityTooltip(activity, tooltip)

    if not tooltip then
        tooltip = self.GameTooltip
        HookTooltipHide(tooltip)
        -- 先作废排着的隐藏再看守卫：离开又回到同一行时守卫会直接返回，隐藏没作废的话到点就把它关了。
        self:CancelTooltipHide()
        -- 列表每轮重画都会给鼠标下那行发OnItemEnter，已经是这一条、数据也没变，且正显示着就不重建。
        -- 数据变没变两个号一起看：rosterVersion管成员（进人、换人、换队长），revision管标题、说明、评分、申请状态这些；
        -- 只比一个的话另一类变了悬停着跟不上。两个都不跟年龄走，不会每秒重建。
        -- 再比一下是不是同一个对象：活动对象换代后同一个编号的新对象rosterVersion从头数，单比版本号会撞上。
        if IsShowingActivity(tooltip, activity) then
            return
        end

        tooltip.__msId = activity:GetID()
        tooltip.__msActivity = activity
        tooltip.__msRoster = activity:GetRosterVersion()
        tooltip.__msRev = activity:GetRevision()
        tooltip:SetOwner(self, 'ANCHOR_NONE')
        tooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 1, -10)
    end

    tooltip:AddHeader(activity:GetName(), 1, 1, 1)
    -- 过期留着的行（保留过期队伍）：只写“已过期”，人数、标题、说明这些会变的都不显示（存的是最后一次看到的，已经不准了）。
    if activity:IsExpired() then
        tooltip:AddLine(L['已过期'], GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
        tooltip:Show()

        return
    end

    -- 这三个字段按有没有内容判，别按真假判：游戏风格没设时是0（在Lua里是真），说明没写时是空串。
    -- 文本为空时暴雪不会真加一行，包装层却按NumLines()染色，颜色会染到上一行（活动名变绿、队伍名变灰）。
    local playstyle = GEMERALPLAYSTYLE[activity:GetGeneralPlaystyle()]

    if playstyle then
        tooltip:AddLine(playstyle, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    if activity:IsTitleHidden() then
        -- 暴雪替玩家藏起来的标题和说明，别在提示框里露原文。
        tooltip:AddLine(HIDDEN_TITLE_TEXT, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
        tooltip:AddLine(HIDDEN_COMMENT_TEXT, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
    else
        local summary = activity:GetSummary()

        if not issecretvalue(summary) and summary and summary ~= '' then
            tooltip:AddLine(summary, 1, 1, 1, true)
        end

        local comment = activity:GetComment()

        if not issecretvalue(comment) and comment and comment ~= '' then
            tooltip:AddLine(comment, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
        end
    end

    -- 战争模式、即时加入（暴雪的字：PVP_LABEL_WAR_MODE“战争模式”、LFG_LIST_TOOLTIP_AUTO_ACCEPT“自动接受”）。
    -- 战争模式跟自己不一致会进不同相位，做任务时要看；即时加入是申请了不用等队长点就进组。
    -- 战争模式那行在地下堡/地下城/团本里不加（Activity:ShowsWarMode，跟“活动类型”列同一个判断）。
    if activity:ShowsWarMode() then
        tooltip:AddLine(WAR_MODE_MARK .. ' ' .. PVP_LABEL_WAR_MODE, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end

    if activity:IsAutoAccept() then
        tooltip:AddLine(LFG_LIST_TOOLTIP_AUTO_ACCEPT, LIGHTBLUE_FONT_COLOR.r, LIGHTBLUE_FONT_COLOR.g, LIGHTBLUE_FONT_COLOR.b)
    end

    tooltip:AddSepatator()

    if activity:GetLeader() then
        -- 白名单队长名字后面只挂星（FollowList）。
        local leaderText = activity:GetLeaderText()

        if FollowList.IsFollowed(activity:GetLeader()) then
            leaderText = leaderText .. ' ' .. FollowList.MARK
        end

        tooltip:AddLine(format(LFG_LIST_TOOLTIP_LEADER, leaderText))
        local note = ListNote(activity:GetLeader())

        if note then
            tooltip:AddLine(format(L['名单备注：%s'], note),
                GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
        end

        local pvpRating = activity:GetLeaderPvpRating()
        if issecretvalue(pvpRating) then pvpRating = 0 end

        if pvpRating > 0 then
            tooltip:AddLine(format(L['队长PvP 等级：|cffffffff%s|r'], pvpRating))
        end

        local score = activity:GetLeaderScore() or 0

        if activity:IsMythicPlusActivity() or score > 0 then
            local color = GetDungeonScoreRarityHex(score)
            tooltip:AddLine(format(L['队长大秘评分：%s'], WrapTextInColorCode(score, color)))
            local info = activity:GetLeaderScoreInfo()

            if info and info.mapScore and info.mapScore > 0 then
                local color = GetSpecificDungeonOverallScoreRarityHex(info.mapScore)
                local levelText = format(info.finishedSuccess and L['|cff00ff00%d层|r'] or L['|cff7f7f7f%d层|r'],
                    info.bestRunLevel or 0)
                tooltip:AddLine(format(L['队长当前副本: %s / %s'], WrapTextInColorCode(info.mapScore, color), levelText))
            else
                tooltip:AddLine(format(L['队长当前副本: |cff7f7f7f 无信息|r']))
            end
        end

        tooltip:AddSepatator()
    end

    -- 分数要求排在装等前面，跟暴雪自己的搜索结果提示一样。
    local requiredScore = activity:GetMythicPlusRating() or 0

    if requiredScore > 0 then
        tooltip:AddLine(format(GROUP_FINDER_MYTHIC_RATING_REQ_TOOLTIP, requiredScore))
    end

    if activity:GetItemLevel() > 0 then
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_ILVL, activity:GetItemLevel()))
    end

    if activity:IsUseHonorLevel() and activity:GetHonorLevel() > 0 then
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_HONOR_LEVEL, activity:GetHonorLevel()))
    end

    if activity:GetVoiceChat() then
        tooltip:AddLine(format(L['语音聊天：|cffffffff%s|r'], activity:GetVoiceChat()), nil, nil, nil, true)
    end

    if activity:GetAge() > 0 then
        tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_AGE, SecondsToTime(activity:GetAge(), false, false, 1, false)))
    end

    -- 成员数挪到基本信息里，只报总数：职责分段各自带人数，这条不再拆“坦克/治疗/输出”。
    -- 团本那种一人一行的显示也用它，省得同一个数出现两次。数字用白色，跟上面的“需要物品等级”一样。
    local numMembers = activity:GetNumMembers()

    if numMembers and numMembers > 0 then
        tooltip:AddLine(format(L['成员：%s'], '|cffffffff' .. numMembers .. '|r'))
    end

    -- 显示名字只认分类：地下城（2）、团本（3）各读自己的开关，别的分类两个都开着也不出名字。
    -- 下面照旧按显示类型分两支画，开关只管职业换不换成名字。每次悬停现读：改了下次悬停就换，不用重载。
    local category = activity:GetCategoryID()
    local showName = false

    if category == 2 then
        showName = Profile:GetMemberNameInTooltipDungeon()
    elseif category == 3 then
        showName = Profile:GetMemberNameInTooltipRaid()
    end

    -- 逃跑者标记只在地下城（2，含大秘境/普通/英雄）出：成员行的图标、末尾那行名字都看它。团本、PvP、地下堡、野外都不标。
    local showLeaver = category == 2
    -- 成员表两支都要读（FanList.GetMembers有缓存，粉丝名单行也用这一份），末尾的逃跑者那行也看它。
    local rows = FanList.GetMembers(activity)

    if activity:GetDisplayType() == Enum.LFGListDisplayType.ClassEnumerate then
        -- 成员总数已挪到上面，这条线下面只剩成员行；受限时一个都读不到就别画线。
        if HasListedMember(rows) then
            tooltip:AddSepatator()
        end

        for i = 1, (rows and #rows or 0) do
            local m = rows[i]
            -- 受限环境里读不到的成员是false，跳过。
            if m then
                local classColor = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
                tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_CLASS_ROLE,
                    showName and MemberDisplayName(m) or m.classLocalized,
                    m.specLocalized or _G[m.role] or UNKNOWN) .. (showLeaver and m.isLeaver and LEAVER_MARK or ''),
                    classColor.r, classColor.g, classColor.b)
            end
        end
    else
        if showName then
            -- rows不会是nil（GetMembers至少给空表），受限时是一串false：按列不列得出来判，别按有没有表判。
            if HasListedMember(rows, true) then
                tooltip:AddSepatator()
                AddMemberNameLines(tooltip, rows, showLeaver)
            end
        else
            -- 按职责、职业、专精统计，专精单独成行：两个圣骑士可能一个神圣一个惩戒，合成一条像是一个人有两个专精。
            ClearTooltipCache()

            for i = 1, (rows and #rows or 0) do
                local m = rows[i]

                if m and m.class and m.role then
                    local entries = tooltipRoles[m.role]

                    if not entries then
                        entries = {}
                        tooltipRoles[m.role] = entries

                        if not MEMBER_NAME_ROLE_FIXED[m.role] then
                            tooltipExtraRoles[#tooltipExtraRoles + 1] = m.role
                        end
                    end

                    -- 逃跑者单独成行：跟别人并成一条的话，图标认不出是这几个里的哪个。
                    local leaver = showLeaver and m.isLeaver
                    local key = m.role .. '|' .. m.class .. '|' .. (m.specLocalized or '') .. (leaver and '|leaver' or '')
                    local entry = tooltipRoleEntry[key]

                    if entry then
                        entry.count = entry.count + 1
                    else
                        entry = {
                            class = m.class,
                            count = 1,
                            name = m.classLocalized or '?',
                            spec = m.specLocalized,
                            leaver = leaver,
                            color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR,
                        }
                        tooltipRoleEntry[key] = entry
                        -- 插到同职业最后一条后面；这个职业头一回出现就接在末尾。职责内最多十来条，倒着扫一遍就够，不排序。
                        local pos = #entries + 1

                        for j = #entries, 1, -1 do
                            if entries[j].class == m.class then
                                pos = j + 1
                                break
                            end
                        end

                        table.insert(entries, pos, entry)
                    end
                end
            end

            -- 有内容才画那条分隔线：读不到成员时别留一条孤零零的线。
            if next(tooltipRoles) then
                tooltip:AddSepatator()
            end

            for i = 1, #MEMBER_NAME_ROLES do
                AddRoleClassBlock(tooltip, MEMBER_NAME_ROLES[i])
            end

            -- 职责不是这三种的（进组没选职责之类）也别丢，按第一次出现的顺序接在后面（跟名字模式一样）。
            for i = 1, #tooltipExtraRoles do
                AddRoleClassBlock(tooltip, tooltipExtraRoles[i])
            end
        end
    end

    if activity:IsAnyFriend() and activity:GetNumMembers() ~= 0 then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_TOOLTIP_FRIENDS_IN_GROUP)
        -- 暴雪的LFGListSearchEntryUtil_GetFriendList不判空就取#bNetFriends，而GetSearchResultFriends可能什么都不返回，
        -- 我们的IsAnyFriend又会因自己的好友缓存置真，所以先判类型再调，不然LFGList.lua报错。队长是好友的情况下面补。
        local bNetFriends, charFriends, guildMates = C_LFGList.GetSearchResultFriends(activity:GetID())
        local friendText = ''
        if type(bNetFriends) == 'table' and type(charFriends) == 'table'
            and type(guildMates) == 'table' then
            friendText = LFGListSearchEntryUtil_GetFriendList(activity:GetID()) or ''
        end

        local leader = activity:GetLeader()
        local leaderShort = activity:GetLeaderShort()
        if leader and leaderShort and not friendText:find(leaderShort, 1, true)
            and IsFriendOfLeader(leader) then
            friendText = friendText ~= '' and (friendText .. ', ' .. leaderShort) or leaderShort
        end

        tooltip:AddLine(friendText, 1, 1, 1, true)
    end

    local laonongText = GetLaonongFanNames(activity)

    if laonongText then
        tooltip:AddSepatator()
        tooltip:AddLine(L['|TInterface/AddOns/!!!163UI!!!/Textures/UI2-icon.blp:20:20:0:0|t |cff19CCF9老农粉丝：|r'] .. laonongText,
            1, 0.82, 0, true)
    end

    local completedEncounters = C_LFGList.GetSearchResultEncounterInfo(activity:GetID())

    if completedEncounters and #completedEncounters > 0 then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_BOSSES_DEFEATED)

        for i = 1, #completedEncounters do
            tooltip:AddLine(completedEncounters[i], RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        end
    end

    if activity:IsDelisted() then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_ENTRY_DELISTED, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
    end

    -- 地下城队里有逃跑者：末尾分隔线下面列出逃跑者名字（职业色）；名字一个都读不到才退回暴雪那句整队警告
    -- （MYTHIC_PLUS_DESERTER_GROUP_WARNING，暴雪的搜索结果提示框就是这句）。
    if showLeaver and HasLeaver(rows) then
        tooltip:AddSepatator()
        local names = LeaverNamesText(rows)
        tooltip:AddLine(names and format(L['逃兵：%s'], names) or MYTHIC_PLUS_DESERTER_GROUP_WARNING,
            RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
    end

    tooltip:Show()
end

-- 申请人
function MainPanel:OpenApplicantTooltip(applicant)
    local GameTooltip = self.GameTooltip
    -- 三套tooltip共用一个框，画别的之前清掉活动的记号，不然回到活动列表时守卫会认错。
    self:CancelTooltipHide()
    GameTooltip.__msId = nil
    local name = applicant:GetName()
    local class = applicant:GetClass()
    local level = applicant:GetLevel()
    local localizedClass = applicant:GetLocalizedClass()
    local itemLevel = applicant:GetItemLevel()
    local comment = applicant:GetMsg()
    local useHonorLevel = applicant:IsUseHonorLevel()
    local specId = applicant:GetSpecID()
    GameTooltip:SetOwner(self, 'ANCHOR_NONE')
    GameTooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 0, 0)
    -- secret清洗在Applicant:Constructor里做，这里只是再挡一次漏网的。得在判真假之前挡，对secret判真假本身就报错。
    if issecretvalue(name) then name = '?' end
    if issecretvalue(class) then class = nil end
    if issecretvalue(specId) then specId = nil end

    if name then
        local classTextColor = class and RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
        GameTooltip:AddHeader(name, classTextColor.r, classTextColor.g, classTextColor.b)
        local classSpecializationName = localizedClass

        if specId then
            local specName = GetSpecNameBySpecID(specId)

            if specName then
                classSpecializationName = CLUB_FINDER_LOOKING_FOR_CLASS_SPEC:format(specName, classSpecializationName)
            end
        end

        GameTooltip:AddLine(string.format(UNIT_TYPE_LEVEL_TEMPLATE, level, classSpecializationName), 1, 1, 1)
    else
        GameTooltip:AddHeader(UnitName('none'), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    end

    -- 名单状态和备注就地显示：白名单挂星，屏蔽名单写一行，备注附在后面。
    local listNote, followed = ListNote(name)

    if followed then
        local line = FollowList.MARK

        if listNote then
            line = line .. ' ' .. format(L['名单备注：%s'], listNote)
        end

        GameTooltip:AddLine(line, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
    elseif IsBlockedName(name) then
        local line = L['在你的屏蔽名单里']

        if listNote then
            line = line .. ' ' .. format(L['名单备注：%s'], listNote)
        end

        GameTooltip:AddLine(line, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end

    GameTooltip:AddLine(string.format(LFG_LIST_ITEM_LEVEL_CURRENT, itemLevel), 1, 1, 1)

    if useHonorLevel then
        GameTooltip:AddLine(string.format(LFG_LIST_HONOR_LEVEL_CURRENT_PVP, applicant:GetHonorLevel()), 1, 1, 1)
    end

    -- 逃跑者：暴雪申请人提示框在装等/荣誉等级后面加这一行（MYTHIC_PLUS_DESERTER，带图标）。只在挂的是地下城时标。
    if applicant:IsLeaverShown() then
        GameTooltip:AddLine(LEAVER_ICON .. ' ' .. MYTHIC_PLUS_DESERTER, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end

    if U1AddDonatorTitle then
        U1AddDonatorTitle(GameTooltip, name)
    end

    local score = applicant:GetDungeonScore() or 0

    if applicant:IsMythicPlusActivity() or score > 0 then
        local color = GetDungeonScoreRarityHex(score)
        GameTooltip:AddLine(format(L['大秘评分：%s'], WrapTextInColorCode(score, color)))
        -- 本副本那份（GetApplicantDungeonScoreForListing）构造时原样存的，受限时整张表或里面的数会是secret：
        -- 跟申请人列表分数列一样逐个挡，secret的按没有算（mapScore 0、没限时、0层）。
        local info = applicant:GetBestDungeonScore()
        if type(info) ~= 'table' or issecrettable(info) then info = nil end
        local mapScore = info and info.mapScore
        if issecretvalue(mapScore) or type(mapScore) ~= 'number' then mapScore = 0 end
        local finishedSuccess = info and info.finishedSuccess
        if issecretvalue(finishedSuccess) then finishedSuccess = false end
        local bestRunLevel = info and info.bestRunLevel
        if issecretvalue(bestRunLevel) or type(bestRunLevel) ~= 'number' then bestRunLevel = 0 end

        if mapScore > 0 then
            local color = GetSpecificDungeonOverallScoreRarityHex(mapScore)
            local levelText = format(finishedSuccess and L['|cff00ff00%d层|r'] or L['|cff7f7f7f%d层|r'], bestRunLevel)
            GameTooltip:AddLine(format(L['当前副本: %s / %s'], WrapTextInColorCode(mapScore, color), levelText))
        else
            GameTooltip:AddLine(format(L['当前副本: |cff7f7f7f 无信息|r']))
        end
    end

    if comment and comment ~= '' then
        GameTooltip:AddLine(' ')
        GameTooltip:AddLine(comment, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    GameTooltip:Show()
end

-- 鼠标换行是先离开再进入，离开就立刻隐藏会闪一下。所以离开只排一个稍晚的隐藏，
-- 在那之前进入任何一行都会推进序号，旧的那次到点对不上就什么都不做。
local TOOLTIP_HIDE_DELAY = 0.1
-- 关闭和延迟隐藏
function MainPanel:CancelTooltipHide()
    self.tooltipHideSerial = (self.tooltipHideSerial or 0) + 1
end

function MainPanel:CloseTooltip()
    self:CancelTooltipHide()
    local serial = self.tooltipHideSerial
    C_Timer.After(TOOLTIP_HIDE_DELAY, function()

        if self.tooltipHideSerial ~= serial then
            return
        end

        self.GameTooltip:Hide()
        -- 清掉记号，免得下次悬停同一条时被当成还显示着而跳过重建。
        self.GameTooltip.__msId = nil
    end)
end

-- 活动行的进入延迟
-- 鼠标进活动行先等一小会儿再建提示框。团本一个框几十行，快速扫过一串行会连着建，卡。
-- 停住满这么久才建，扫过去的行一个都不建。必须比上面的隐藏延迟短：换到相邻行时新框先建好，
-- 建的时候把旧框排着的隐藏作废，不会闪一下（等于或长于隐藏延迟就会先藏后建，闪）。
local TOOLTIP_ENTER_DELAY = 0.05

function MainPanel:CancelActivityTooltipQueue()
    self.tooltipQueueSerial = (self.tooltipQueueSerial or 0) + 1
    self.tooltipQueueActivity, self.tooltipQueueRow = nil, nil
end

-- 浏览页活动行的OnItemEnter走这里（列表重画给鼠标下那行补发的进入也走这里），到点再调OpenActivityTooltip。
-- 离开不撤这个计时：鼠标在一行里换格子也是先离开再进入，到点看这一行还是不是鼠标所在的那行。
function MainPanel:QueueActivityTooltip(row, activity)
    -- 鼠标在逃兵图标上时不排整行提示：那个格子的提示框先出来，行自己的进入事件可能后到，光取消一次不够。
    local leaverCell = self.leaverTooltipCell

    if leaverCell and leaverCell:GetParent() == row then
        return
    end

    -- 已经显示着这一条（行里换格子、重画补发）：照旧作废排着的隐藏；排着的别的行也作废，不然到点会把框换掉。
    if IsShowingActivity(self.GameTooltip, activity) then
        self:CancelTooltipHide()
        self:CancelActivityTooltipQueue()

        return
    end

    -- 同一行同一条已经在等：在行里换格子别把等的时间从头算。
    if self.tooltipQueueActivity == activity and self.tooltipQueueRow == row then
        return
    end

    self:CancelActivityTooltipQueue()
    local serial = self.tooltipQueueSerial
    self.tooltipQueueActivity, self.tooltipQueueRow = activity, row
    C_Timer.After(TOOLTIP_ENTER_DELAY, function()

        if self.tooltipQueueSerial ~= serial then
            return
        end

        self.tooltipQueueActivity, self.tooltipQueueRow = nil, nil
        -- 鼠标已经离开这一行（扫过去了、出了列表、面板关了）就不建；isEntered是行自己在OnEnter/OnLeave里记的。
        if not row.isEntered or not row:IsVisible() then
            return
        end

        self:OpenActivityTooltip(activity)
    end)
end

-- 最近玩友
function MainPanel:OpenRecentPlayerTooltip(player)
    local manager = player:GetManager()
    local tooltip = self.GameTooltip
    self:CancelTooltipHide()
    tooltip.__msId = nil
    tooltip:SetOwner(self, 'ANCHOR_NONE')
    tooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 1, -10)
    tooltip:SetText(manager:GetName())
    tooltip:AddLine(player:GetNameText())
    tooltip:AddLine(player:GetNotes(), 1, 1, 1, true)
    tooltip:Show()
end
