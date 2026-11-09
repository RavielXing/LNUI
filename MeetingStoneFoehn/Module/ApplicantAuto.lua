BuildEnv(...)

ApplicantAuto = Addon:NewModule('ApplicantAuto', 'AceEvent-3.0', 'AceTimer-3.0')

function ApplicantAuto:OnInitialize()
    self.autoInvitePending = {}
    self.autoInviteTried = {}
    self.autoDeclined = {}
    self.declineMembers = {}
    self.inviteMembers = {}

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
    self:RegisterMessage('MEETINGSTONE_APPLICANTS_SETTLED', function()
        self:UpdateAutoInvite()
        self:QueueAutoDecline()
    end)
    self:RegisterEvent('ADDON_ACTION_BLOCKED', 'OnAutoDeclineBlocked')
    self:RegisterEvent('ADDON_ACTION_FORBIDDEN', 'OnAutoDeclineBlocked')
    self:RegisterEvent('PLAYER_REGEN_ENABLED', 'OnRegenEnabled')
end

local AUTO_INVITE_PER_PASS = 3
local AUTO_INVITE_GAP = 0.3
local AUTO_INVITE_TIMEOUT = 8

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
            local status
            if info and not issecrettable(info) then
                status = info.applicationStatus
            end
            if issecretvalue(status) then
                status = nil
            end
            if status and status ~= 'applied' then
                pending[id] = nil
            elseif now - rec.t > AUTO_INVITE_TIMEOUT then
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
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) then
        wipe(self.autoInvitePending)
        wipe(self.autoInviteTried)
        self.raidConvertAt = nil
        self:CancelAutoInviteExpiry()
        return
    end
    if Restriction:IsRestricted() then
        return
    end

    local applicants = C_LFGList.GetApplicants() or {}
    self:SettleAutoInvite(applicants)
    self:ScheduleAutoInviteExpiry()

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
    local stopAt = CreatePanel:GetAutoInviteStopAt()
    if stopAt then
        free = math.min(free, stopAt - ApplicantPanel:GroupSize() - numInvited - pendingCount)
    end
    if free <= 0 then
        return
    end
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
            if numMembers <= free and numMembers > partyFree then
                wantRaid = true
            elseif numMembers <= free then
                self.autoInvitePending[id] = { n = numMembers, t = GetTime() }
                self.autoInviteTried[id] = true
                C_LFGList.InviteApplicant(id)
                free = free - numMembers
                partyFree = partyFree - numMembers
                sent = sent + 1
            end
        end
    end

    if inParty and numAllowed > MAX_PARTY_MEMBERS + 1 and (wantRaid or partyFree <= 0) then
        self:ConvertToRaid()
    end

    if sent > 0 and free > 0 then
        self:ScheduleTimer('UpdateAutoInvite', AUTO_INVITE_GAP)
    end
    self:ScheduleAutoInviteExpiry()
end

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

local AUTO_CONVERT_RETRY = 5

local NO_AUTO_CONVERT_CATEGORY = { [2] = true, [121] = true }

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

function ApplicantAuto:ConvertForInvite()
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) or not self:CanConvertToRaid() then
        return false
    end
    self.raidConvertAt = GetTime()
    return (pcall(C_PartyInfo.ConvertToRaid))
end

function ApplicantAuto:CheckCanInvite(id)
    local applicantInfo = C_LFGList.GetApplicantInfo(id)
    if not applicantInfo or issecrettable(applicantInfo) then
        return
    end
    local status = applicantInfo.applicationStatus
    local numMembers = applicantInfo.numMembers
    if issecretvalue(numMembers) then numMembers = 1 end
    if issecretvalue(status) then status = "" end
    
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

local AUTO_DECLINE_GAP = 0.2

function ApplicantAuto:QueueAutoDecline()
    if self.autoDeclineTimer or self.autoDeclineStopped or ApplicantFilterPanel:IsHoldingAutoDecline() then
        return
    end
    local config = ApplicantFilter.GetConfig()
    if not config.autoDecline or not ApplicantFilter.IsActive(config) then
        return
    end
    self.autoDeclineTimer = self:ScheduleTimer('RunAutoDecline', AUTO_DECLINE_GAP)
end

function ApplicantAuto:FindDeclineTargets(first)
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
    local declined = false
    local config = ApplicantFilter.GetConfig()
    if config.autoDecline and ApplicantFilter.IsActive(config) and not self.autoDeclineStopped
        and not ApplicantFilterPanel:IsHoldingAutoDecline() and not Restriction:IsRestricted() and CanManageApplicants() then
        local id, members = self:FindDeclineTargets(true)
        if id then
            local name = members[1] and members[1]:GetName()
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

function ApplicantAuto:OnAutoDeclineBlocked(_, _, func)
    if self.autoDeclineStopped then
        return
    end
    if self.autoDeclining or (type(func) == 'string' and func:find('DeclineApplicant', 1, true)) then
        self:StopAutoDecline()
    end
end
