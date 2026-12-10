-- 最近玩友：记录一起打过的队和人，顺便补上队友装等（邀请时从申请列表抄，或者inspect）。
BuildEnv(...)
Recent = Addon:NewModule('Recent', 'AceTimer-3.0', 'AceBucket-3.0', 'AceEvent-3.0')

function Recent:OnInitialize()
    self.managers = {}
    -- 刚邀请过的人，名字对应{itemLevel, time}。
    self.invitedItemLevels = {}
    -- 等着inspect补装等的队友
    self.inspectQueue = {}
    self.inspectQueued = {}
    self.groupManagers = setmetatable({}, {
        __index = function(t, k)
            t[k] = {}

            return t[k]
        end
    })
    self:InitRecentManagers()
    self:RegisterBucketEvent('GROUP_ROSTER_UPDATE', 1)
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE')
    self:RegisterEvent('LFG_LIST_APPLICANT_UPDATED', 'RememberInvitedItemLevel')
    self:RegisterEvent('INSPECT_READY')
    self:RegisterMessage('MEETINGSTONE_DB_SHUTDOWN')
    self:RegisterMessage('MEETINGSTONE_GROUP_CLOSED')
    self:RegisterBucketMessage('MEETINGSTONE_MEMBER_UPDATE', 2, 'CacheRecent')
end

function Recent:OnEnable()
    self:LFG_LIST_ACTIVE_ENTRY_UPDATE()
    self:GROUP_ROSTER_UPDATE()
end

function Recent:InitRecentManagers()

    for activityCode in Profile:IterateRecentDB() do
        self:NewRecentManager(activityCode)
    end
end

function Recent:NewRecentManager(activityCode)
    local manager                                          = RecentManager:New(activityCode)
    self.managers[activityCode]                            = manager
    self.groupManagers[manager:GetCategoryCode()][manager] = true
    self.groupManagers[manager:GetGroupCode()][manager]    = true
    self.groupManagers[manager:GetActivityCode()][manager] = true

    return manager
end

function Recent:GetRecentManager(activityCode)
    return self.managers[activityCode] or self:NewRecentManager(activityCode)
end

function Recent:MEETINGSTONE_DB_SHUTDOWN()

    for activityCode, manager in pairs(self.managers) do
        Profile:SetRecentDB(activityCode, manager:ToDB())
    end
end

function Recent:GetCurrentActivity()
    return self.activity
end

-- inspect补装等：只给记录里还没有装等的人排，一次一个慢慢来。
-- 这个数只是记录，没人盯着看，所以间隔给得宽，也不回头重复观察同一个人。
local INSPECT_INTERVAL = 1    -- 两次观察之间的间隔
local INSPECT_CHECK = 0.3     -- 发出观察后隔多久看一次结果
local INSPECT_CHECKS = 5      -- 看几眼还没结果就算这一轮失败
local INSPECT_ATTEMPTS = 3    -- 一个人最多来几轮，观察槽只有一个，被别的插件抢了就得重来
-- 排队时存名字，轮到他再找单位，中间队伍可能已经变了。
local function FindUnitByName(name)

    for _, unit in IterateGroupUnits() do
        -- 先判原始名字：GetUnitFullName（API.lua）里会对名字做字符串处理，secret名字到那一步就报错了。
        local raw = UnitName(unit)

        if raw and not issecretvalue(raw) then
            local unitName = GetUnitFullName(unit)

            if not issecretvalue(unitName) and unitName == name then
                return unit
            end
        end
    end
end

function Recent:QueueInspect(name, player)

    if not name then
        return
    end

    if not self.inspectQueued[name] then
        self.inspectQueued[name] = true
        tinsert(self.inspectQueue, { name = name, player = player })
    end

    -- 队列里可能还压着上一场没做完的，顺手启动。
    if not self.inspecting and not self.inspectTimer then
        self:NextInspect()
    end
end

-- 玩家自己正开着观察窗口（装备页InspectFrame，或天赋页的观察模式）：ClearInspectPlayer/NotifyInspect会把他正看的人换掉。
local function IsPlayerInspecting()

    if InspectFrame and InspectFrame:IsShown() then
        return true
    end

    local spells = PlayerSpellsFrame

    return spells ~= nil and spells:IsShown() and spells.IsInspecting ~= nil and spells:IsInspecting() and true or false
end

function Recent:NextInspect()

    if self.inspecting or self.inspectTimer then
        return
    end

    -- 玩家在看别人时整队往后推，不出队、不算轮数，等他关了再接着排。
    if self.inspectQueue[1] and IsPlayerInspecting() then
        self.inspectTimer = self:ScheduleTimer('OnInspectWait', INSPECT_INTERVAL)

        return
    end

    local entry

    while true do
        entry = tremove(self.inspectQueue, 1)

        if not entry then
            return
        end

        entry.unit = FindUnitByName(entry.name)

        if entry.unit then
            break
        end

        -- 人不在队里了，看下一个。标记必须在这里清掉：别处都不清它（完成也不清，是有意的），
        -- 不清的话排队时人还没进组，这个人整场会话都排不进来，装等一直空着。
        self.inspectQueued[entry.name] = nil
    end

    self.inspecting = entry
    entry.attempt = (entry.attempt or 0) + 1
    entry.checks = 0
    -- 先清掉上一个人的观察数据，不然读到的可能还是他。
    ClearInspectPlayer()
    NotifyInspect(entry.unit)
    self:CheckInspect()
end

-- INSPECT_READY来了装等也常常要晚一点才有，所以隔一会儿再看几眼。
function Recent:CheckInspect()
    local entry = self.inspecting

    if not entry then
        return
    end

    if entry.checkTimer then
        self:CancelTimer(entry.checkTimer)
        entry.checkTimer = nil
    end

    -- 事件给的guid在12.x可能是secret（不能比较），不用它。按unit取，不是他的数据只会返回0。
    local itemLevel = C_PaperDollInfo and C_PaperDollInfo.GetInspectItemLevel and C_PaperDollInfo.GetInspectItemLevel(entry.unit)

    if issecretvalue(itemLevel) then
        itemLevel = nil
    end

    if type(itemLevel) == 'number' and itemLevel > 0 then
        self:FinishInspect(floor(itemLevel))
    elseif entry.checks < INSPECT_CHECKS then
        entry.checks = entry.checks + 1
        entry.checkTimer = self:ScheduleTimer('CheckInspect', INSPECT_CHECK)
    else
        self:FinishInspect()
    end
end

function Recent:INSPECT_READY()
    self:CheckInspect()
end

function Recent:FinishInspect(itemLevel)
    local entry = self.inspecting

    if not entry then
        return
    end

    self.inspecting = nil

    if entry.checkTimer then
        self:CancelTimer(entry.checkTimer)
        entry.checkTimer = nil
    end

    if itemLevel then
        if not entry.player:GetItemLevel() then
            entry.player:SetItemLevel(itemLevel)
        end
    elseif entry.attempt < INSPECT_ATTEMPTS then
        -- 可能被别的插件抢了观察槽，或者那一轮就是没回来，放队尾再排一轮，让别人先来。
        tinsert(self.inspectQueue, entry)
    end

    -- 隔开点，别挤着暴雪的观察。
    self.inspectTimer = self:ScheduleTimer('OnInspectWait', INSPECT_INTERVAL)
end

function Recent:OnInspectWait()
    self.inspectTimer = nil
    self:NextInspect()
end

-- 邀请的那一刻从申请列表抄一份装等记着：等对方点接受进组时，申请人记录早没了。
-- 名字统一用GetFullName的“名字-服务器”写法，跟GetUnitFullName(unit)对得上。
local INVITED_KEEP = 1800

function Recent:RememberItemLevel(name, itemLevel)
    local key = GetFullName(name)

    if not key then
        return
    end

    local invited = self.invitedItemLevels
    invited[key] = { itemLevel = itemLevel, time = time() }
    -- 这表只管邀请到进组这一小段，攒多了顺手清掉过期的。
    local num = 0

    for _ in pairs(invited) do
        num = num + 1
    end

    if num > 50 then
        local now = time()

        for k, v in pairs(invited) do
            if now - v.time > INVITED_KEEP then
                invited[k] = nil
            end
        end
    end
end

function Recent:GetInvitedItemLevel(name)
    local entry = self.invitedItemLevels[GetFullName(name)]

    if entry and time() - entry.time <= INVITED_KEEP then
        return entry.itemLevel
    end
end

-- 状态是invited就记；inviteaccepted也收，对方秒接受时只读得到后一个状态。
function Recent:RememberInvitedItemLevel(_, applicantID)
    local info = C_LFGList.GetApplicantInfo(applicantID)
    -- 受限场景里整张表可能是secret（GetApplicantInfo标了SecretInChatMessagingLockdown），不能取下标；
    -- 跟ApplicantPanel、ApplicantAuto读同一个接口时一样先挡。
    if not info or issecrettable(info) then
        return
    end

    local status = info.applicationStatus

    if issecretvalue(status) or (status ~= 'invited' and status ~= 'inviteaccepted') then
        return
    end

    local numMembers = info.numMembers

    if issecretvalue(numMembers) or type(numMembers) ~= 'number' then
        numMembers = 1
    end

    for i = 1, numMembers do
        local name, _, _, _, itemLevel = C_LFGList.GetApplicantMemberInfo(applicantID, i)
        -- 先判secret再判真假，对secret值判真假本身就会报错。
        if not issecretvalue(name) and name and not issecretvalue(itemLevel)
            and type(itemLevel) == 'number' and itemLevel > 0 then
            self:RememberItemLevel(name, floor(itemLevel))
        end
    end
end

function Recent:LFG_LIST_ACTIVE_ENTRY_UPDATE()

    if C_LFGList.HasActiveEntryInfo() then
        -- 又挂上新队了，撤掉上次下架后的延时清空。不撤的话满300秒时会把新活动清成nil，
        -- 之后进组的人都不记进最近玩友，连续打钥匙正好会碰上。
        self:CancelTimer(self.clearActivityTimer)
        self.clearActivityTimer = nil
        -- CreatePanel也在处理这个事件，回调顺序不定：先作废缓存，免得拿到改挂牌前的旧活动。
        CurrentActivity:InvalidateActive()
        self.activity = CurrentActivity:GetActive()
    else
        self:CancelTimer(self.clearActivityTimer)
        -- 回调里再确认一次确实没有活动条目，定时器排出去之后情况可能又变了。
        self.clearActivityTimer = self:ScheduleTimer(function()
            self.clearActivityTimer = nil

            if not C_LFGList.HasActiveEntryInfo() then
                self.activity = nil
            end
        end, 300)
    end
end

function Recent:GROUP_ROSTER_UPDATE()

    if not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        return self:SendMessage('MEETINGSTONE_GROUP_CLOSED')
    end

    self:SendMessage('MEETINGSTONE_MEMBER_UPDATE')
end

function Recent:MEETINGSTONE_GROUP_CLOSED()
    self:CancelAllTimers()
    -- 不在队里不等于没挂牌：单人挂着牌/reload时也会走到这，清掉的话之后进组的人都不记进最近玩友。
    -- 跟下架延时清空用同一个判据。
    if not C_LFGList.HasActiveEntryInfo() then
        self.activity = nil
    end

    -- 观察先停，正在观察的那条塞回队头（队可能重组），其余留着，轮到时人不在队里会被跳过。
    if self.inspecting then
        tinsert(self.inspectQueue, 1, self.inspecting)
        self.inspecting = nil
    end

    self.inspectTimer = nil
end

function Recent:CacheRecent()
    local activity = self:GetCurrentActivity()

    if not activity then
        return
    end

    local manager = self:GetRecentManager(activity:GetCode())

    for _, unit in IterateGroupUnits() do
        local _ue = UnitExists(unit)
        local _un, realm = UnitName(unit)
        local _unn = UnitName('none')
        local _uiu = UnitIsUnit(unit, 'player')

        if issecretvalue(unit) or issecretvalue(_ue) or issecretvalue(_un) or issecretvalue(_unn) or issecretvalue(_uiu) then
            return
        end

        if _ue and _un ~= _unn and not _uiu then
            -- 名字能读时职业/职责/队长标记和服务器名仍可能是secret（照MemberRoles的写法先判）：
            -- 对secret判真假会报错，写进存档以后职业过滤和上色也会出错。任一是secret就跳过这个人，下次组队事件再补。
            local class = select(3, UnitClass(unit))
            local role = UnitGroupRolesAssigned(unit)
            local isLeader = UnitIsGroupLeader(unit, LE_PARTY_CATEGORY_HOME)

            if not (issecretvalue(realm) or issecretvalue(class) or issecretvalue(role) or issecretvalue(isLeader)) then
                local name = GetUnitFullName(unit)
                local player = manager:GetUnit(name) or RecentPlayer:New(manager)
                player:SetName(name)
                player:SetClass(class)
                player:SetRole(role)
                player:SetIsLeader(isLeader or nil)
                player:SetTime(time())
                -- 邀请时抄下来的装等有就填上，没有就不动，别把老记录里已有的值抹了。
                local itemLevel = self:GetInvitedItemLevel(name)

                if itemLevel then
                    player:SetItemLevel(itemLevel)
                end

                -- 申请列表没给过装等的（好友、公会、手动拉进来的），排个观察慢慢补。
                if not player:GetItemLevel() then
                    self:QueueInspect(name, player)
                end

                manager:AddUnit(player)
            end
        end
    end
end

function Recent:GetRecentList(code)
    local list = {}

    for manager in pairs(self.groupManagers[code]) do
        for _, player in manager:IteratePlayers() do
            tinsert(list, player)
        end
    end

    return list
end
