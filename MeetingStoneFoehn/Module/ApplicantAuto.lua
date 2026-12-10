-- 申请人的自动邀请、自动拒绝：两本邀请账（在途、试过）、拒过的账、到期补跑和排队的定时器、被暴雪拦下时停。
-- 列表（ApplicantPanel）只管显示；这里要发邀请、发拒绝、读创建面板的勾选（自动邀请经存档，停止人数经CreatePanel:GetAutoInviteStopAt），所以放在Module。
-- 成员取法跟列表共用ApplicantPanel:ReadMembers（同一个GetMembers和只读缓存），不另抄一份。
-- 什么时候重判：
--   ApplicantPanel重建完列表后发MEETINGSTONE_APPLICANTS_SETTLED（名单事件、受限解除、数据锁解除、过滤条件改了），这里收到再判；
--   先后由列表重建的代码顺序定，不靠两边注册事件的先后；锁解除时先重建列表，再重判自动邀请、自动拒绝；
--   组队变化由ManagerPanel:OnRosterChanged直接叫（转团后也靠这条：谁拉进来的都一样），创建面板的勾选由它们的OnClick直接叫；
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
            self.autoConvertChecks = nil
            self.nativeAutoAcceptNotified = nil
            self.nativeTakeoverAt = nil
            self:CancelAutoInviteExpiry()
            self:CancelAutoConvertCheck()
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

-- 自动邀请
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

-- 挂牌人数上限。任务挂牌要带questID查：暴雪申请人页（LFGList.lua LFGListApplicationViewer_UpdateInviteState）
-- 也是GetActivityInfoTable(活动, 任务)，同一个活动带不带任务给的上限可能不一样。
-- 拿不到活动返回nil（活动解散/过期，当这次不能邀）；secret或0（不限）按团队上限算。
local function ListingMaxPlayers(activity)
    local activityID = activity and activity:GetActivityID()
    local info = activityID and GetActivityInfo(activityID)

    if not info then
        return
    end

    local questID = activity.GetQuestID and activity:GetQuestID()

    if questID then
        local questInfo = C_LFGList.GetActivityInfoTable(activityID, questID)

        if questInfo and (type(canaccesstable) ~= 'function' or canaccesstable(questInfo)) then
            info = questInfo
        end
    end

    local numAllowed = info.maxNumPlayers

    if issecretvalue(numAllowed) or type(numAllowed) ~= 'number' or numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    return numAllowed
end

-- “任务”分类（GROUP_FINDER_CATEGORY 1，创建页选具体任务活动就在这个分类下）。
local QUEST_CATEGORY = 1
-- 是不是任务挂牌：带questID的（任务追踪栏找组、浏览页“按任务建队”），或者活动本身在“任务”分类里
-- （创建页手动选的具体任务活动，挂牌不带questID）。两种挂牌的上限都是40，但队伍还是小队时，
-- 小队占满5人那一下服务端就按“人数到上限”撤牌（351.回复 §1），所以都要在小队满5之前转团。
-- 读到secret按不是算（不比较）。
local function IsQuestListing(activity)

    if not activity then
        return false
    end

    if activity.GetQuestID and activity:GetQuestID() ~= nil then
        return true
    end

    local activityID = activity:GetActivityID()

    if not activityID or issecretvalue(activityID) then
        return false
    end

    local info = GetActivityInfo(activityID)

    if not info or (type(canaccesstable) == 'function' and not canaccesstable(info)) then
        return false
    end

    local category = info.categoryID

    return not issecretvalue(category) and category == QUEST_CATEGORY
end

-- 任务挂牌（上限大于5）、还在小队里：占位最多到几人就得先转团。普通挂牌小队能满5，任务挂牌只能到4
-- （第5个的邀请要等转好团再发）。不是任务挂牌、已经是团队、眼下转不了团（单人、受限、任务同步、官方不允许）返回nil：
-- 转不了就照普通队伍走，压着第5个也没用。战斗不算“转不了”：压着，脱战再转。
-- 手动邀请（ApplicantPanel:Invite）、自动邀请、创建面板（重挂前转团）都用它，判据只放这一处。
function ApplicantAuto:QuestPartyLimit(activity)
    activity = activity or CurrentActivity:GetActive()

    if self:PartyConvertible(true) and self:IsBigQuestListing(activity) then
        return MAX_PARTY_MEMBERS
    end
end

-- 任务挂牌且上限大于5（小队装不下，得是团队才能到上限）。activity可以是当前挂牌，也可以是创建面板正要挂的那份。
function ApplicantAuto:IsBigQuestListing(activity)

    if not IsQuestListing(activity) then
        return false
    end

    local numAllowed = ListingMaxPlayers(activity)

    return numAllowed ~= nil and numAllowed > MAX_PARTY_MEMBERS + 1
end

-- 挂牌开着暴雪自己的“自动接受”（服务端有人申请就直接拉进队）。读不到（secret）按没开算。
local function NativeAutoAccept()
    local entry = C_LFGList.GetActiveEntryInfo()

    if not entry or (issecrettable and issecrettable(entry)) then
        return false
    end

    local autoAccept = entry.autoAccept

    return not issecretvalue(autoAccept) and autoAccept == true
end

-- 暴雪那边已经替我们拉、还在路上的人数（暴雪自动接受转团提示也算这个，LFGList.lua LFG_LIST_APPLICANT_LIST_UPDATED）。
local function NativePendingMembers()
    local n = C_LFGList.GetNumPendingApplicantMembers and C_LFGList.GetNumPendingApplicantMembers()

    if issecretvalue(n) or type(n) ~= 'number' then
        return 0
    end

    return n
end

-- 刚在一次点击里提交了“关掉自动接受”（CreatePanel:TakeOverNativeAutoAccept），挂牌事件回来前这么久不提示。
local NATIVE_TAKEOVER_GRACE = 5

function ApplicantAuto:MarkNativeTakeover()
    self.nativeTakeoverAt = GetTime()
end

-- 每次挂牌只提示一次怎么接管。
function ApplicantAuto:NotifyNativeAutoAccept()

    if self.nativeAutoAcceptNotified then
        return
    end

    if self.nativeTakeoverAt and GetTime() - self.nativeTakeoverAt < NATIVE_TAKEOVER_GRACE then
        return
    end

    self.nativeAutoAcceptNotified = true
    System:Log(L['当前队伍开着暴雪的“自动接受”，申请人会由暴雪直接拉进队，集合石的自动邀请、人数停止和过滤管不到。点一下“更新队伍”或重新勾选“自动邀请”即可由集合石接管。'])
end

function ApplicantAuto:UpdateAutoInvite()
    -- 管理权跟管理页、自动拒绝、提示音同一套（CanManageApplicants），自动邀请只取其中队长那一半：
    -- IsGroupLeader＝单人挂牌的自己，或组队时UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME)。助理不自动邀。
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) then
        -- 关了开关或不再是队长：账目作废，别把这次的状态带到下一次挂牌。
        wipe(self.autoInvitePending)
        wipe(self.autoInviteTried)
        self.raidConvertAt = nil
        self.autoConvertChecks = nil
        self:CancelAutoInviteExpiry()
        self:CancelAutoConvertCheck()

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
    local numAllowed = ListingMaxPlayers(activity)

    if not numAllowed then
        return
    end

    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()

    if issecretvalue(numInvited) then
        numInvited = 0
    end

    local pendingCount = 0

    for _, rec in pairs(self.autoInvitePending) do
        pendingCount = pendingCount + rec.n
    end

    -- “[N]人停止”（创建面板顶栏，勾着且人数有效才有值）。设成5或更少＝不打算组团，就不自动转团。
    -- 手动邀第6个（ConvertForInvite）是用户自己点的，不受这条管。
    local stopAt = CreatePanel:GetAutoInviteStopAt()
    local keepParty = stopAt and stopAt <= MAX_PARTY_MEMBERS + 1
    -- 挂牌开着暴雪“自动接受”：服务端自己拉人，集合石再邀就是两边一起拉，[N]人停止、过滤、任务队先转团再邀都管不住。
    -- 这时集合石不发邀请，只按5人规则帮着转团（占位把暴雪在路上的人也算上），并提示用户点一下就能接管；
    -- 接管＝创建/更新活动、勾“自动邀请”时把自动接受关掉（CreatePanel），改挂牌是受限操作，只能在点击里做。
    -- 任务挂牌占位到4就转（服务端拉的人不归我们压，只能更早转），普通挂牌到5。
    if NativeAutoAccept() then
        self:NotifyNativeAutoAccept()
        local partyCap = self:QuestPartyLimit(activity) or MAX_PARTY_MEMBERS + 1
        if not keepParty and not IsInRaid(LE_PARTY_CATEGORY_HOME) and numAllowed > MAX_PARTY_MEMBERS + 1
            and ApplicantPanel:GroupSize() + numInvited + NativePendingMembers() >= partyCap then
            self:ConvertToRaid()
        end

        return
    end

    local free = numAllowed - ApplicantPanel:GroupSize() - numInvited - pendingCount
    -- “[N]人停止”：团队占位（成员＋C侧已邀＋在途）到N就不发新的，回落了下一轮照常发。只少发，不动勾选、不撤牌、不提示。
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
    -- 任务挂牌（带questID的、或“任务”分类里的活动）：会让小队占满5人的邀请先压着，先转团再邀；
    -- 占位到4就转（队里有人用聊天邀人、暴雪拉人也来不及填满小队）。普通队伍仍按第5个人填满后转团。
    -- 战斗里忽略“战斗”这一条，仍然压着第5个，脱战后补转；转不了（任务同步等）就照普通队伍邀。
    local questGroup = not keepParty and self:QuestPartyLimit(activity) ~= nil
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
            local questFill = questGroup and partyFree > 0 and numMembers >= partyFree

            if numMembers <= free and (numMembers > partyFree or questFill) then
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

    -- 小队满5就转团；任务挂牌占位到4就转（partyFree只剩1）。
    -- 牌子上限不超过5人（地下城等）的不转，那种牌子占位到5时上面已经因为没空位返回了。
    if not keepParty and inParty and numAllowed > MAX_PARTY_MEMBERS + 1
        and (wantRaid or partyFree <= 0 or (questGroup and partyFree <= 1)) then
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
-- 真没转成（被拦、服务端不认）的话，隔这么久以后下一次被叫起时再试；不提示。
local AUTO_CONVERT_RETRY = 5
-- 转团是发出去就返回，失败也没有事件。真发出转团后按这个间隔回来看一眼：还是小队且还有人要进就再试。
-- 只在真要转的时候计时，平时不跑。
local AUTO_CONVERT_CHECK = AUTO_CONVERT_RETRY + 0.5
-- 兜底计时连着追几次。满5就转以后，服务端一直不认的话兜底会整场挂牌每5.5秒发一次；
-- 追够了就只靠名单/组队事件再试。转成了、离队、挂牌结束、关自动邀请时清零。
local AUTO_CONVERT_CHECK_MAX = 3
-- 地下城（2，含大秘境）、地下堡（121）不自动转团。
local NO_AUTO_CONVERT_CATEGORY = { [2] = true, [121] = true }
-- 插件能不能直接转团：在小队里（单人挂牌没有队伍可转，等第一个人进队的组队事件）、不在受限场景。
-- 任务同步（PartySync）开着时ConvertToRaid会让暴雪弹确认框，那时不转。
-- 战斗中不调：ConvertToRaid是受保护接口，pcall也挡不住客户端报“界面行为失效”；等PLAYER_REGEN_ENABLED再补。
function ApplicantAuto:CanConvertToRaid(ignoreCombat)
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

    -- 读不到类别就不转：宁可让玩家手动点，也别把地下城/地下堡误转。
    if not category or NO_AUTO_CONVERT_CATEGORY[category] then
        return false
    end

    return self:PartyConvertible(ignoreCombat)
end

-- 不看挂牌，只看队伍眼下能不能转成团队：在小队里、不受限、官方允许、没开任务同步；ignoreCombat为假时战斗中也算不能。
-- 创建面板重挂前转团时还没有挂牌，用的就是这一半。
function ApplicantAuto:PartyConvertible(ignoreCombat)

    if not ignoreCombat and InCombatLockdown and InCombatLockdown() then
        return false
    end

    return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
        and not Restriction:IsRestricted()
        and C_PartyInfo.AllowedToDoPartyConversion and C_PartyInfo.AllowedToDoPartyConversion(true)
        and not (C_QuestSession and C_QuestSession.Exists())
        and true or false
end

-- 小队满5或有人塞不进小队时转团。不弹框、不提示，转不成就等下一次。
function ApplicantAuto:ConvertToRaid()
    local now = GetTime()

    if self.raidConvertAt and now - self.raidConvertAt < AUTO_CONVERT_RETRY then
        return
    end

    if not self:CanConvertToRaid() then
        return
    end

    self.raidConvertAt = now
    local ok = pcall(C_PartyInfo.ConvertToRaid)

    if ok then
        self:CancelAutoConvertCheck()
        self.autoConvertTimer = self:ScheduleTimer('OnAutoConvertCheck', AUTO_CONVERT_CHECK)
    end
end

-- 转团兜底：转团成功就不用再管；还在小队且没离队，就跑一轮自动邀请（有人要进会再转一次）。
function ApplicantAuto:OnAutoConvertCheck()
    self.autoConvertTimer = nil

    if IsInRaid(LE_PARTY_CATEGORY_HOME) or not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        self.autoConvertChecks = nil

        return
    end

    local n = (self.autoConvertChecks or 0) + 1
    self.autoConvertChecks = n

    if n > AUTO_CONVERT_CHECK_MAX then
        return
    end

    self:UpdateAutoInvite()
end

function ApplicantAuto:CancelAutoConvertCheck()

    if self.autoConvertTimer then
        self:CancelTimer(self.autoConvertTimer)
        self.autoConvertTimer = nil
    end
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
    local numAllowed = ListingMaxPlayers(CurrentActivity:GetActive())

    if not numAllowed then
        return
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

-- 自动拒绝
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
