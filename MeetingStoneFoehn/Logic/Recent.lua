BuildEnv(...)

Recent = Addon:NewModule('Recent', 'AceTimer-3.0', 'AceBucket-3.0', 'AceEvent-3.0')

function Recent:OnInitialize()
    self.managers = {}
    self.invitedItemLevels = {}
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

local INSPECT_INTERVAL = 1
local INSPECT_CHECK = 0.3
local INSPECT_CHECKS = 5
local INSPECT_ATTEMPTS = 3

local function FindUnitByName(name)
    for _, unit in IterateGroupUnits() do
        local raw = UnitName(unit)
        if raw and not issecretvalue(raw) then
            local unitName = UnitFullName(unit)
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

    if not self.inspecting and not self.inspectTimer then
        self:NextInspect()
    end
end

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
        self.inspectQueued[entry.name] = nil
    end

    self.inspecting = entry
    entry.attempt = (entry.attempt or 0) + 1
    entry.checks = 0
    ClearInspectPlayer()
    NotifyInspect(entry.unit)
    self:CheckInspect()
end

function Recent:CheckInspect()
    local entry = self.inspecting
    if not entry then
        return
    end
    if entry.checkTimer then
        self:CancelTimer(entry.checkTimer)
        entry.checkTimer = nil
    end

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
        tinsert(self.inspectQueue, entry)
    end

    self.inspectTimer = self:ScheduleTimer('OnInspectWait', INSPECT_INTERVAL)
end

function Recent:OnInspectWait()
    self.inspectTimer = nil
    self:NextInspect()
end

local INVITED_KEEP = 1800

function Recent:RememberItemLevel(name, itemLevel)
    local key = GetFullName(name)
    if not key then
        return
    end

    local invited = self.invitedItemLevels
    invited[key] = { itemLevel = itemLevel, time = time() }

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

function Recent:RememberInvitedItemLevel(_, applicantID)
    local info = C_LFGList.GetApplicantInfo(applicantID)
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
        if not issecretvalue(name) and name and not issecretvalue(itemLevel)
            and type(itemLevel) == 'number' and itemLevel > 0 then
            self:RememberItemLevel(name, floor(itemLevel))
        end
    end
end

function Recent:LFG_LIST_ACTIVE_ENTRY_UPDATE()
    if C_LFGList.HasActiveEntryInfo() then
        self:CancelTimer(self.clearActivityTimer)
        self.clearActivityTimer = nil
        CurrentActivity:InvalidateActive()
        self.activity = CurrentActivity:GetActive()
    else
        self:CancelTimer(self.clearActivityTimer)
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
    if not C_LFGList.HasActiveEntryInfo() then
        self.activity = nil
    end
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
            local class = select(3, UnitClass(unit))
            local role = UnitGroupRolesAssigned(unit)
            local isLeader = UnitIsGroupLeader(unit, LE_PARTY_CATEGORY_HOME)
            if not (issecretvalue(realm) or issecretvalue(class) or issecretvalue(role) or issecretvalue(isLeader)) then
                local name = UnitFullName(unit)
                local player = manager:GetUnit(name) or RecentPlayer:New(manager)

                player:SetName(name)
                player:SetClass(class)
                player:SetRole(role)
                player:SetIsLeader(isLeader or nil)
                player:SetTime(time())

                local itemLevel = self:GetInvitedItemLevel(name)
                if itemLevel then
                    player:SetItemLevel(itemLevel)
                end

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
