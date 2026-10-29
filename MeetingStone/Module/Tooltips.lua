-- 活动、申请人、最近玩友三套tooltip和延迟隐藏。方法挂在MainPanel上，三套共用MainPanel.GameTooltip。
local pairs = pairs
local ipairs = ipairs
local type = type
local format = format

local C_Timer = C_Timer

BuildEnv(...)

--------------------------------------------------------------------------------
-- 公用
--------------------------------------------------------------------------------
-- 外层表复用，每次重建前清空（子表一起删掉，下次现建），结构是tooltipRoles[职责][职业代码] = { count, name, color }。
local tooltipRoles = {}

local function ClearTooltipCache()
    for k, v in pairs(tooltipRoles) do
        if type(v) == 'table' then
            for k2 in pairs(v) do v[k2] = nil end
        end
        tooltipRoles[k] = nil
    end
end

local FanList = Addon.FanList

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

-- 名字模式下团本那段：不聚合，每人一行，职责组按坦克、治疗、输出排，组内按成员本来的顺序（别用pairs，顺序会乱）。
-- 每组扫一遍整队，40人也就120次比较，比先分桶省掉一张表。
local MEMBER_NAME_ROLES = { 'TANK', 'HEALER', 'DAMAGER' }
local MEMBER_NAME_ROLE_FIXED = { TANK = true, HEALER = true, DAMAGER = true }

local function AddRoleNameLines(tooltip, rows, role)
    local header
    for i = 1, #rows do
        local m = rows[i]
        -- 受限环境里读不到的成员是false，跳过；跟聚合那条一样，没职业、没职责的不列。
        if m and m.class and m.role == role then
            if not header then
                header = true
                tooltip:AddLine((_G[role] or role) .. ': ')
            end
            -- 缩进跟聚合时只有一个人的那行一样。
            local text = '      ' .. (MemberDisplayName(m) or m.classLocalized or '?')
            if m.specLocalized then
                text = text .. '（' .. m.specLocalized .. '）'
            end
            local color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
            tooltip:AddLine(text, color.r, color.g, color.b)
        end
    end
end

local function AddMemberNameLines(tooltip, rows)
    for i = 1, #MEMBER_NAME_ROLES do
        AddRoleNameLines(tooltip, rows, MEMBER_NAME_ROLES[i])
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
                AddRoleNameLines(tooltip, rows, role)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- 活动
--------------------------------------------------------------------------------
function MainPanel:OpenActivityTooltip(activity, tooltip)
    if not tooltip then
        tooltip = self.GameTooltip
        HookTooltipHide(tooltip)
        -- 先作废排着的隐藏再看守卫：离开又回到同一行时守卫会直接返回，隐藏没作废的话到点就把它关了。
        self:CancelTooltipHide()
        -- 列表每轮重画都会给鼠标下那行发OnItemEnter，已经是这一条、数据也没刷过，且正显示着就不重建。
        -- 数据刷没刷看rosterVersion：这条结果每从暴雪重读成功一次就加1（整轮搜索、这一条的单条更新），
        -- 进人、换人、撤牌都在里面，悬停着也能跟上；年龄不推它，不会每秒重建。别用revision，年龄每秒都推它。
        -- 再比一下是不是同一个对象：活动对象换代后同一个编号的新对象rosterVersion从头数，单比版本号会撞上。
        local roster = activity:GetRosterVersion()
        if tooltip.__msId == activity:GetID() and tooltip.__msActivity == activity and tooltip.__msRoster == roster
            and tooltip:IsShown() then
            return
        end
        tooltip.__msId = activity:GetID()
        tooltip.__msActivity = activity
        tooltip.__msRoster = roster
        tooltip:SetOwner(self, 'ANCHOR_NONE')
        tooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 1, -10)
    end
    tooltip:AddHeader(activity:GetName(), 1, 1, 1)

    -- 这三个字段按有没有内容判，别按真假判：游戏风格没设时是0（在Lua里是真），说明没写时是空串。
    -- 文本为空时暴雪不会真加一行，包装层却按NumLines()染色，颜色会染到上一行（活动名变绿、队伍名变灰）。
    local playstyle = GEMERALPLAYSTYLE[activity:GetGeneralPlaystyle()]
    if playstyle then
        tooltip:AddLine(playstyle, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    local summary = activity:GetSummary()
    if not issecretvalue(summary) and summary and summary ~= '' then
        tooltip:AddLine(summary, 1, 1, 1, true)
    end

    local comment = activity:GetComment()
    if not issecretvalue(comment) and comment and comment ~= '' then
        tooltip:AddLine(comment, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
    end

    tooltip:AddSepatator()

    if activity:GetLeader() then
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_LEADER, activity:GetLeaderText()))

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

    -- 显示名字只认分类：地下城（2）、团本（3）各读自己的开关，别的分类两个都开着也不出名字。
    -- 下面照旧按显示类型分两支画，开关只管职业换不换成名字。每次悬停现读：改了下次悬停就换，不用重载。
    local category = activity:GetCategoryID()
    local showName = false
    if category == 2 then
        showName = Profile:GetMemberNameInTooltipDungeon()
    elseif category == 3 then
        showName = Profile:GetMemberNameInTooltipRaid()
    end
    if activity:GetDisplayType() == Enum.LFGListDisplayType.ClassEnumerate then
        tooltip:AddSepatator()
        tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_MEMBERS_SIMPLE, activity:GetNumMembers()))
        -- FanList.GetMembers有缓存，粉丝名单行也用这一份。
        local rows = FanList.GetMembers(activity)
        for i = 1, (rows and #rows or 0) do
            local m = rows[i]
            -- 受限环境里读不到的成员是false，跳过。
            if m then
                local classColor = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
                tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_CLASS_ROLE,
                    showName and MemberDisplayName(m) or m.classLocalized,
                    m.specLocalized or _G[m.role] or UNKNOWN),
                    classColor.r, classColor.g, classColor.b)
            end
        end
    else
        local rows = FanList.GetMembers(activity)
        if showName then
            if rows then
                AddMemberNameLines(tooltip, rows)
            end
        else
            -- 按职责、职业、专精统计，专精单独成行：两个圣骑士可能一个神圣一个惩戒，合成一条像是一个人有两个专精。
            ClearTooltipCache()
            for i = 1, (rows and #rows or 0) do
                local m = rows[i]
                if m and m.class and m.role then
                    local perRole = tooltipRoles[m.role]
                    if not perRole then
                        perRole = {}
                        tooltipRoles[m.role] = perRole
                    end
                    local key = m.class .. (m.specLocalized or '')
                    local entry = perRole[key]
                    if entry then
                        entry.count = entry.count + 1
                    else
                        perRole[key] = {
                            count = 1,
                            name = m.classLocalized or '?',
                            spec = m.specLocalized,
                            color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR,
                        }
                    end
                end
            end

            for role, classes in pairs(tooltipRoles) do
                tooltip:AddLine(_G[role] .. ': ')
                for _, entry in pairs(classes) do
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
                    -- 整行用职业色，不用内嵌颜色码，免得只有一半上色。
                    tooltip:AddLine(text, entry.color.r, entry.color.g, entry.color.b)
                end
            end
        end

        local memberCounts = C_LFGList.GetSearchResultMemberCounts(activity:GetID())
        if memberCounts then
            tooltip:AddSepatator()
            tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_MEMBERS, activity:GetNumMembers(), memberCounts.TANK,
                memberCounts.HEALER, memberCounts.DAMAGER))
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

    tooltip:Show()
end

local FACTION_STRINGS = { [0] = '|cff00ff00' .. FACTION_HORDE .. '|r', [1] = '|cff00ff00' .. FACTION_ALLIANCE .. '|r' }

--------------------------------------------------------------------------------
-- 申请人
--------------------------------------------------------------------------------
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
    GameTooltip:AddLine(string.format(LFG_LIST_ITEM_LEVEL_CURRENT, itemLevel), 1, 1, 1)
    if useHonorLevel then
        GameTooltip:AddLine(string.format(LFG_LIST_HONOR_LEVEL_CURRENT_PVP, applicant:GetHonorLevel()), 1, 1, 1)
    end

    if U1AddDonatorTitle then
        U1AddDonatorTitle(GameTooltip, name)
    end

    local score = applicant:GetDungeonScore() or 0
    if applicant:IsMythicPlusActivity() or score > 0 then
        local color = GetDungeonScoreRarityHex(score)
        GameTooltip:AddLine(format(L['大秘评分：%s'], WrapTextInColorCode(score, color)))
        local info = applicant:GetBestDungeonScore()
        if info and info.mapScore and info.mapScore > 0 then
            local color = GetSpecificDungeonOverallScoreRarityHex(info.mapScore)
            local levelText = format(info.finishedSuccess and L['|cff00ff00%d层|r'] or L['|cff7f7f7f%d层|r'],
                info.bestRunLevel or 0)
            GameTooltip:AddLine(format(L['当前副本: %s / %s'], WrapTextInColorCode(info.mapScore, color), levelText))
        else
            GameTooltip:AddLine(format(L['当前副本: |cff7f7f7f 无信息|r']))
        end
    end

    if comment and comment ~= '' then
        GameTooltip:AddLine(' ')
        GameTooltip:AddLine(comment, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    local stats = C_LFGList.GetApplicantMemberStats(applicant:GetID(), applicant:GetIndex()) or {}
    do
        for k, v in pairs(stats) do
            if v == 0 then
                stats[k] = nil
            end
        end
    end

    if next(stats) then
        GameTooltip:AddSepatator()
        GameTooltip:AddLine(LFG_LIST_PROVING_GROUND_TITLE)

        for _, _v in ipairs(PROVING_GROUND_DATA) do
            for i, v in ipairs(_v) do
                if stats[v.id] then
                    GameTooltip:AddLine(v.text)
                    break
                end
            end
        end
    end

    local activityID = applicant:GetActivityID()
    local progressions = RAID_PROGRESSION_LIST[activityID]
    local progressionValue = applicant:GetProgression()
    -- 活动可能已经解散或过期，拿不到就不显示副本经验。
    local activity = CurrentActivity:GetActive()
    if progressions and progressionValue and activity then
        GameTooltip:AddSepatator()
        GameTooltip:AddDoubleLine(L['副本经验：'], activity:GetName())
        for i, v in ipairs(progressions) do
            GameTooltip:AddDoubleLine(v.name, GetProgressionTex(progressionValue, i), 1, 1, 1)
        end
    end

    GameTooltip:Show()
end

-- 鼠标换行是先离开再进入，离开就立刻隐藏会闪一下。所以离开只排一个稍晚的隐藏，
-- 在那之前进入任何一行都会推进序号，旧的那次到点对不上就什么都不做。
local TOOLTIP_HIDE_DELAY = 0.1

--------------------------------------------------------------------------------
-- 关闭和延迟隐藏
--------------------------------------------------------------------------------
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

--------------------------------------------------------------------------------
-- 最近玩友
--------------------------------------------------------------------------------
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
