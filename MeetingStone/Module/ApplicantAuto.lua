-- 申请人的自动邀请、自动拒绝：两本邀请账（在途、试过）、拒过的账、到期补跑和排队的定时器、被暴雪拦下时停。
-- 列表（ApplicantPanel）只管显示；这里要发邀请、发拒绝、读创建面板的勾选（自动邀请经存档，停止人数经CreatePanel:GetAutoInviteStopAt），所以放在Module。
-- 成员取法跟列表共用ApplicantPanel:ReadMembers（同一个GetMembers和只读缓存），不另抄一份。
--
-- 什么时候重判：
--   ApplicantPanel重建完列表后发MEETINGSTONE_APPLICANTS_SETTLED（名单事件、受限解除、数据锁解除、过滤条件改了），这里收到再判；
--   先后由列表重建的代码顺序定，不靠两边注册事件的先后；锁解除时先重建列表，再重判自动邀请、自动拒绝；
--   组队变化由ManagerPanel:OnRosterChanged直接叫（满5人自动转团也靠这条：谁拉进来的都一样），创建面板的勾选由它们的OnClick直接叫；
--   在途邀请到期、还有空位的下一轮、拒完一个的下一个，由这里自己的定时器叫。
BuildEnv(...)

ApplicantAuto = Addon:NewModule('ApplicantAuto', 'AceEvent-3.0', 'AceTimer-3.0')

function ApplicantAuto:OnInitialize()
    -- 自动邀请的两本账：在途（已发出、C侧还没计上）和本次挂牌期间试过的。
    self.autoInvitePending = {}
    self.autoInviteTried = {}
    -- 本次挂牌自动拒过的申请（只拒一次），和两处判定各自的成员暂存表。
    self.autoDeclined = {}
    self.declineMembers = {}
    self.inviteMembers = {}

    -- 挂牌撤了，自动拒绝、自动邀请的账都作废：申请人编号在不同挂牌之间可能重复用。
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', function()
        if not C_LFGList.HasActiveEntryInfo() then
            wipe(self.autoDeclined)
            self.autoDeclineStopped = nil
            wipe(self.autoInvitePending)
            wipe(self.autoInviteTried)
            self.raidConvertAt = nil
            self:CancelAutoInviteExpiry()
        end
    end)
    -- 列表那边处理完一轮申请人（见文件头）：自动邀请、自动拒绝各按新数据判一次，判据都在它们自己里面。
    self:RegisterMessage('MEETINGSTONE_APPLICANTS_SETTLED', function()
        self:UpdateAutoInvite()
        self:QueueAutoDecline()
    end)
    -- 自动拒绝要是被暴雪拦了（要求硬件事件），不会报Lua错，只发这两个事件。收到就停这次挂牌的自动拒。
    self:RegisterEvent('ADDON_ACTION_BLOCKED', 'OnAutoDeclineBlocked')
    self:RegisterEvent('ADDON_ACTION_FORBIDDEN', 'OnAutoDeclineBlocked')
    -- 战斗中转不了团时，脱战后补一次；UpdateAutoInvite自己会查开关、队伍和空位。
    self:RegisterEvent('PLAYER_REGEN_ENABLED', 'OnRegenEnabled')
end

--------------------------------------------------------------------------------
-- 自动邀请
--------------------------------------------------------------------------------
-- 单轮最多邀几个、还有空位时下一轮的间隔、在途邀请多久没结果就算没成。
local AUTO_INVITE_PER_PASS = 3
local AUTO_INVITE_GAP = 0.3
local AUTO_INVITE_TIMEOUT = 8

-- 摘掉不用再等的在途邀请：拿到结果的、离开名单的、等太久的。
-- 顺带把“试过”里已经离开名单的清掉，他撤了再申请还能被邀。
function ApplicantAuto:SettleAutoInvite(applicants)
    local now = GetTime()
    local pending = self.autoInvitePending
    local tried = self.autoInviteTried
    local seen = {}
    for _, id in ipairs(applicants) do
        seen[id] = true
    end

    for id, rec in pairs(pending) do
        if not seen[id] then
            pending[id] = nil
        else
            local info = C_LFGList.GetApplicantInfo(id)
            -- 受限场景里整张表可能是secret（同文件CheckCanInvite一样先挡），按读不到算：等超时。
            local status
            if info and not issecrettable(info) then
                status = info.applicationStatus
            end
            if issecretvalue(status) then
                status = nil
            end
            if status and status ~= 'applied' then
                -- C侧已经受理（invited等）或已经给了结果。
                pending[id] = nil
            elseif now - rec.t > AUTO_INVITE_TIMEOUT then
                -- 等这么久还没消息就当没成，记进“试过”，不再对同一条反复发。
                pending[id] = nil
                tried[id] = true
            end
        end
    end

    for id in pairs(tried) do
        if not seen[id] then
            tried[id] = nil
        end
    end
end

function ApplicantAuto:UpdateAutoInvite()
    -- 管理权跟管理页、自动拒绝、提示音同一套（CanManageApplicants），自动邀请只取其中队长那一半：
    -- IsGroupLeader＝单人挂牌的自己，或组队时UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME)。助理不自动邀。
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) then
        -- 关了开关或不再是队长：账目作废，别把这次的状态带到下一次挂牌。
        wipe(self.autoInvitePending)
        wipe(self.autoInviteTried)
        self.raidConvertAt = nil
        self:CancelAutoInviteExpiry()
        return
    end
    -- 受限场景里申请人信息是secret，不发邀请；解除时ApplicantPanel重建完列表发MEETINGSTONE_APPLICANTS_SETTLED补一轮。
    if Restriction:IsRestricted() then
        return
    end

    local applicants = C_LFGList.GetApplicants() or {}
    self:SettleAutoInvite(applicants)
    -- 下面几条提前返回（空位不够、拿不到活动）也得有人在在途到期时叫醒，所以结账后先排。
    self:ScheduleAutoInviteExpiry()

    -- 可邀空位＝人数上限－当前队伍人数－C侧已邀－在途（刚发出、C侧还没计上的）。
    local activity = CurrentActivity:GetActive()
    local activityInfo = activity and GetActivityInfo(activity:GetActivityID())
    if not activityInfo then
        return
    end
    local numAllowed = activityInfo.maxNumPlayers
    if issecretvalue(numAllowed) then
        numAllowed = 0
    end
    if numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then
        numInvited = 0
    end
    local pendingCount = 0
    for _, rec in pairs(self.autoInvitePending) do
        pendingCount = pendingCount + rec.n
    end

    local free = numAllowed - ApplicantPanel:GroupSize() - numInvited - pendingCount
    -- “[N]人停止”（创建面板顶栏，勾着且人数有效才有值）：团队占位（成员＋C侧已邀＋在途）到N就不发新的，
    -- 回落了下一轮照常发。只少发，不动勾选、不撤牌、不提示。
    local stopAt = CreatePanel:GetAutoInviteStopAt()
    if stopAt then
        free = math.min(free, stopAt - ApplicantPanel:GroupSize() - numInvited - pendingCount)
    end
    if free <= 0 then
        return
    end
    -- 团本挂牌、队伍还是小队时，小队最多5人，超出的邀请发不出去。塞不进小队的先跳过、不记“试过”，
    -- 记下要转团；转好了组队事件会再叫这里，那时再邀。
    local inParty = not IsInRaid(LE_PARTY_CATEGORY_HOME)
    local partyFree = free
    if inParty then
        partyFree = MAX_PARTY_MEMBERS + 1 - ApplicantPanel:GroupSize() - numInvited - pendingCount
    end
    local wantRaid = false

    local sent = 0
    for _, id in ipairs(applicants) do
        if sent >= AUTO_INVITE_PER_PASS or free <= 0 then
            break
        end
        if not self.autoInvitePending[id] and not self.autoInviteTried[id] and self:CheckCanInvite(id)
            and self:PassesApplicantFilter(id) then
            local info = C_LFGList.GetApplicantInfo(id)
            local numMembers = info and info.numMembers
            if issecretvalue(numMembers) or type(numMembers) ~= 'number' or numMembers < 1 then
                numMembers = 1
            end
            -- 整组塞得下才邀：只剩一个空位时邀双人组就超员了。塞不下的不记“试过”，等有空位再说。
            if numMembers <= free and numMembers > partyFree then
                wantRaid = true
            elseif numMembers <= free then
                -- 先记账再邀：同一轮后面几个用的是准数，不会超员；失败也不重试。
                self.autoInvitePending[id] = { n = numMembers, t = GetTime() }
                self.autoInviteTried[id] = true
                C_LFGList.InviteApplicant(id)
                free = free - numMembers
                partyFree = partyFree - numMembers
                sent = sent + 1
            end
        end
    end

    -- 满5人自动转团：小队占位（含这一轮刚发的）到5，或者有一组塞不进小队。只看人数，不管人是怎么来的。
    -- 牌子上限不超过5人（地下城）的不转，那种牌子占位到5时上面已经因为没空位返回了。
    if inParty and numAllowed > MAX_PARTY_MEMBERS + 1 and (wantRaid or partyFree <= 0) then
        self:ConvertToRaid()
    end

    -- 还有空位就过一小会儿再来一轮。这不是固定节流，是等C侧把已邀人数更新上来。
    if sent > 0 and free > 0 then
        self:ScheduleTimer('UpdateAutoInvite', AUTO_INVITE_GAP)
    end
    -- 这一轮新发的也是在途，前面没排过的话现在排。
    self:ScheduleAutoInviteExpiry()
end

-- 在途邀请到期后补跑一轮。邀请被服务端悄悄吞掉时（对方状态一直是applied，不来事件），它占着的空位要等结账才放出来，
-- 而结账只在UpdateAutoInvite里做、UpdateAutoInvite只由事件叫，没有新事件后面的申请人就一直等着。
-- 所以有在途时按最早那条到期的时刻排一次，到点先结账再照常判空位；已经排着就不重排，没有在途不排。
-- 到期判的是“超过”AUTO_INVITE_TIMEOUT，排的时候多留一点余量，免得到点那一下正好差一丁点没过期。
local AUTO_INVITE_EXPIRY_SLACK = 0.1

function ApplicantAuto:ScheduleAutoInviteExpiry()
    if self.autoInviteExpiryTimer then
        return
    end
    local earliest
    for _, rec in pairs(self.autoInvitePending) do
        if not earliest or rec.t < earliest then
            earliest = rec.t
        end
    end
    if not earliest then
        return
    end
    local delay = earliest + AUTO_INVITE_TIMEOUT - GetTime() + AUTO_INVITE_EXPIRY_SLACK
    if delay < AUTO_INVITE_EXPIRY_SLACK then
        delay = AUTO_INVITE_EXPIRY_SLACK
    end
    self.autoInviteExpiryTimer = self:ScheduleTimer('OnAutoInviteExpiry', delay)
end

function ApplicantAuto:CancelAutoInviteExpiry()
    if self.autoInviteExpiryTimer then
        self:CancelTimer(self.autoInviteExpiryTimer)
        self.autoInviteExpiryTimer = nil
    end
end

function ApplicantAuto:OnAutoInviteExpiry()
    self.autoInviteExpiryTimer = nil
    self:UpdateAutoInvite()
end

function ApplicantAuto:OnRegenEnabled()
    self:UpdateAutoInvite()
end

-- 转团是异步的：发出去以后要等组队事件回来IsInRaid才变，这期间名单事件、定时器还会把这里叫起好几次，只发一次。
-- 真没转成（被拦、服务端不认）的话，隔这么久以后下一次被叫起时再试；不另排定时器，也不提示。
local AUTO_CONVERT_RETRY = 5

-- 地下城（2，含大秘境）、地下堡（121）不自动转团。
local NO_AUTO_CONVERT_CATEGORY = { [2] = true, [121] = true }

-- 插件能不能直接转团：在小队里（单人挂牌没有队伍可转，等第一个人进队的组队事件）、不在受限场景。
-- 任务同步（PartySync）开着时ConvertToRaid会让暴雪弹确认框，那时不转。
-- 战斗不在这里挡：能不能转问暴雪的AllowedToDoPartyConversion，允许就转，不允许等脱战补。
function ApplicantAuto:CanConvertToRaid()
    local activity = CurrentActivity:GetActive()
    if not activity then
        return false
    end
    local activityID = activity:GetActivityID()
    local category
    if activityID and not issecretvalue(activityID) then
        local info = GetActivityInfo(activityID)
        if info and (type(canaccesstable) ~= 'function' or canaccesstable(info)) then
            category = info.categoryID
        end
        if issecretvalue(category) then
            category = nil
        end
    end
    if category and NO_AUTO_CONVERT_CATEGORY[category] then
        return false
    end
    return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
        and not Restriction:IsRestricted()
        and C_PartyInfo.AllowedToDoPartyConversion and C_PartyInfo.AllowedToDoPartyConversion(true)
        and not (C_QuestSession and C_QuestSession.Exists())
end

-- 满5人自动转团。不弹框、不提示，转不成就等下一次。
function ApplicantAuto:ConvertToRaid()
    local now = GetTime()
    if self.raidConvertAt and now - self.raidConvertAt < AUTO_CONVERT_RETRY then
        return
    end
    if not self:CanConvertToRaid() then
        return
    end
    self.raidConvertAt = now
    pcall(C_PartyInfo.ConvertToRaid)
end

-- 手动邀请会超出小队时（ApplicantPanel:Invite）：自动邀请开着（勾着、自己是队长）就直接转团，调用方接着邀，
-- 跟暴雪转团框点“邀请”一样先转后邀。返回假时调用方照旧弹暴雪的转团框：自动邀请关着、单人、地下城/地下堡、受限、任务同步、官方不允许。
function ApplicantAuto:ConvertForInvite()
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) or not self:CanConvertToRaid() then
        return false
    end
    self.raidConvertAt = GetTime()
    return (pcall(C_PartyInfo.ConvertToRaid))
end

function ApplicantAuto:CheckCanInvite(id)
    local applicantInfo = C_LFGList.GetApplicantInfo(id)
    -- 申请人刚撤回时可能已经拿不到信息；受限场景里整张表可能是secret。
    if not applicantInfo or issecrettable(applicantInfo) then
        return
    end
    local status = applicantInfo.applicationStatus
    local numMembers = applicantInfo.numMembers
    if issecretvalue(numMembers) then numMembers = 1 end
    if issecretvalue(status) then status = "" end
    
    -- 活动可能已经解散或过期，拿不到人数上限就当这次不能邀请。
    local activity = CurrentActivity:GetActive()
    local activityInfo = activity and GetActivityInfo(activity:GetActivityID())
    if not activityInfo then
        return
    end
    local numAllowed = activityInfo.maxNumPlayers;
    if issecretvalue(numAllowed) then numAllowed = 0 end
    
    if numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    local currentCount = ApplicantPanel:GroupSize()
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    if numMembers + currentCount + numInvited > numAllowed then
        return
    elseif status == 'applied' then
        return true
    end
end

-- 申请人过滤开着时，自动邀请只邀判成放行的：命中的不邀（刚藏掉又被邀进来，或者跟自动拒绝抢同一个人），
-- 判不了的也不邀，自动的事宁可少做。没开过滤就不拦。
function ApplicantAuto:PassesApplicantFilter(id)
    local config = ApplicantFilter.GetConfig()
    if not ApplicantFilter.IsActive(config) then
        return true
    end
    local entry = C_LFGList.GetActiveEntryInfo()
    local info = C_LFGList.GetApplicantInfo(id)
    if not entry or not info or issecrettable(info) then
        return false
    end
    ApplicantPanel:ReadMembers(self.inviteMembers, id, info, entry)
    return ApplicantFilter.Judge(self.inviteMembers, config) == ApplicantFilter.PASS
end

--------------------------------------------------------------------------------
-- 自动拒绝
--------------------------------------------------------------------------------
-- 一次拒一个，拒完隔这么久再看下一个。
local AUTO_DECLINE_GAP = 0.2

-- 事件回调里只排队，真拒在定时器里。面板关着也照样跑：列表刷新那条链面板不可见时直接返回，这里不受它管。
function ApplicantAuto:QueueAutoDecline()
    -- 面板开着正在改条件时先停，关面板时会再发一次变更消息把这里叫起来。
    if self.autoDeclineTimer or self.autoDeclineStopped or ApplicantFilterPanel:IsHoldingAutoDecline() then
        return
    end
    local config = ApplicantFilter.GetConfig()
    if not config.autoDecline or not ApplicantFilter.IsActive(config) then
        return
    end
    self.autoDeclineTimer = self:ScheduleTimer('RunAutoDecline', AUTO_DECLINE_GAP)
end

-- 挑出现在该自动拒绝的申请：还在等回复（applied、没有待定状态）、判成命中、成员里没有好友或公会、这次挂牌没拒过。
-- 状态每次现读，不用缓存里的对象（可能停在面板上次刷新时）；读到secret一律跳过。
-- first为真时返回第一个的编号和成员；否则返回一共多少人（打开自动拒绝前的确认框要显示）。
function ApplicantAuto:FindDeclineTargets(first)
    -- 受限时挂牌信息也可能是secret，确认框那条路不经过RunAutoDecline的检查，这里自己挡。
    local entry = not Restriction:IsRestricted() and C_LFGList.HasActiveEntryInfo() and C_LFGList.GetActiveEntryInfo()
    if not entry then
        return not first and 0 or nil
    end
    local config = ApplicantFilter.GetConfig()
    local members = self.declineMembers
    local total = 0
    for _, id in ipairs(C_LFGList.GetApplicants() or {}) do
        local info = not self.autoDeclined[id] and C_LFGList.GetApplicantInfo(id)
        if info and not issecrettable(info) then
            local status, pending, numMembers = info.applicationStatus, info.pendingApplicationStatus, info.numMembers
            if not issecretvalue(status) and not issecretvalue(pending) and not issecretvalue(numMembers)
                and status == 'applied' and pending == nil and type(numMembers) == 'number' then
                ApplicantPanel:ReadMembers(members, id, info, entry)
                if ApplicantFilter.Judge(members, config) == ApplicantFilter.HIT and not ApplicantFilter.HasRelation(members) then
                    if first then
                        return id, members
                    end
                    total = total + numMembers
                end
            end
        end
    end
    if not first then
        return total
    end
end

function ApplicantAuto:RunAutoDecline()
    -- 定时器句柄留到最后才清：拒绝时暴雪可能当场发名单事件，那次排队看到句柄还在，就不会再排出第二个。
    local declined = false
    local config = ApplicantFilter.GetConfig()
    if config.autoDecline and ApplicantFilter.IsActive(config) and not self.autoDeclineStopped
        and not ApplicantFilterPanel:IsHoldingAutoDecline() and not Restriction:IsRestricted() and CanManageApplicants() then
        local id, members = self:FindDeclineTargets(true)
        if id then
            local name = members[1] and members[1]:GetName()
            -- 先记账再拒：同一条申请只拒一次，出错也不重试。
            self.autoDeclined[id] = true
            self.autoDeclining = true
            local ok = pcall(C_LFGList.DeclineApplicant, id)
            self.autoDeclining = nil
            if ok and not self.autoDeclineStopped then
                declined = true
                if config.declineLog and name then
                    System:Log(format(L['已自动拒绝申请人：%s'], name))
                end
            elseif not self.autoDeclineStopped then
                self:StopAutoDecline()
            end
        end
    end
    self.autoDeclineTimer = nil
    if declined then
        self:QueueAutoDecline()
    end
end

function ApplicantAuto:StopAutoDecline()
    self.autoDeclineStopped = true
    System:Log(L['自动拒绝没能执行，这次挂牌不再自动拒绝'])
end

-- 事件当场发的话，autoDeclining还是真；万一晚一拍才到，就按被拦的函数名认。
function ApplicantAuto:OnAutoDeclineBlocked(_, _, func)
    if self.autoDeclineStopped then
        return
    end
    if self.autoDeclining or (type(func) == 'string' and func:find('DeclineApplicant', 1, true)) then
        self:StopAutoDecline()
    end
end
