
BuildEnv(...)

Activity = Addon:NewClass('Activity', BaseActivity)

Activity:InitAttr{
    'ID',
    'Age',
    'IsDelisted',

    'NumMembers',
    'IsApplication',
    'IsApplicationFinished',
    'IsAnyFriend',

    'ApplicationStatus',
    'PendingStatus',
    'ApplicationExpiration',
    'LeaderScore',
    'LeaderScoreInfo',
	'LeaderPvpRating',
	'PvpRating',
    'MythicPlusRating',
    'LeaderFactionGroup',
    'GeneralPlaystyle',
    'IsWarMode',
    'IsAutoAccept',
    'TitleHidden',
}

function Activity:Constructor(id)
    self:SetID(id)
end

function Activity:IsTitleHidden()
    return self:GetTitleHidden() == true
end

function Activity:GetCategoryID()
    local info = self.activityInfo
    return info and info.categoryID
end

function Activity:GetGroupID()
    local info = self.activityInfo
    return info and info.groupFinderActivityGroupID
end

function Activity:GetDisplayType()
    local info = self.activityInfo
    return info and info.displayType
end

function Activity:IsMythicPlusActivity()
    local info = self.activityInfo
    return info and info.isMythicPlusActivity
end

function Activity:GetMaxMembers()
    local info = self.activityInfo
    if not info then
        return nil
    end
    local maxMembers = info.maxNumPlayers
    return maxMembers > 0 and maxMembers or 40
end

function Activity:GetLeaderShort()
    local leader = self:GetLeader()
    if leader then
        return leader:match('^(.+)%-') or leader
    end
end

function Activity:UpdateCustomData(comment, title)
    self:SetSummary(title)
    self:SetComment(comment)
    self:SetMinLevel(nil)
    self:SetMaxLevel(nil)
end

function Activity:GetRevision()
    return self.revision
end

function Activity:GetRosterVersion()
    return self.rosterVersion or 0
end

function Activity:BumpRosterVersion()
    self.rosterVersion = (self.rosterVersion or 0) + 1
end

function Activity:GetMemberCounts()
    if self.rosterVersion == nil then
        return C_LFGList.GetSearchResultMemberCounts(self:GetID())
    end
    return self.memberCounts
end

function Activity:GetMemberRoles()
    return Addon.FanList.GetMembers(self) or {}
end

local NO_WAR_MODE_MARK_CATEGORY = { [121] = true, [2] = true, [3] = true }

function Activity:ShowsWarMode()
    return self:IsWarMode() == true and not NO_WAR_MODE_MARK_CATEGORY[self:GetCategoryID()]
end

function Activity:GetLeaderClass()
    local leader = self:GetLeader()
    if leader and leader ~= self.leaderClassOf then
        local class = LfgService:GetSearchResultLeaderClass(self:GetID(), self:GetNumMembers())
        if class then
            self.leaderClass, self.leaderClassOf = class, leader
        else
            self.leaderClass, self.leaderClassOf = nil, nil
        end
    end
    return self.leaderClass
end

function Activity:GetLeaderText()
    return GetClassColoredText(self:GetLeaderClass(), self:GetLeader())
end

function Activity:HasLeaver()
    local roster = self:GetRosterVersion()
    if self.hasLeaverRoster == roster then
        return self.hasLeaver
    end
    local rows = Addon.FanList.GetMembers(self)
    local found, complete = false, rows ~= nil
    for i = 1, (rows and #rows or 0) do
        local m = rows[i]
        if not m then
            complete = false
        elseif m.isLeaver then
            found = true
        end
    end
    if complete then
        self.hasLeaverRoster, self.hasLeaver = roster, found
    end
    return found
end

function Activity:RefreshFriendFlag(nameCache)
    if not nameCache then
        return
    end
    local leader = self:GetLeader()
    if not leader then
        return
    end
    local full = NormalizePlayerName(leader)
    if full and nameCache[full] then
        self:SetIsAnyFriend(true)
    end
end

local function IsApplicationFinishedStatus(status)
    return status == 'declined_full' or status == 'declined_delisted' or LFGListUtil_IsStatusInactive(status)
end

local UNSET = setmetatable({}, { __tostring = function() return '<UNSET>' end })

local changed = false

local function put(old, new)
    if old == new then return old end
    changed = true
    return new
end

local function bump(self)
    if changed then
        self.revision = (self.revision or 0) + 1
        self._baseSortValue = nil
    end
end

local function SameScoreInfo(old, new)
    if old == new then
        return true
    end
    if type(old) ~= 'table' or type(new) ~= 'table' then
        return false
    end
    return old.mapScore == new.mapScore
        and old.finishedSuccess == new.finishedSuccess
        and old.bestRunLevel == new.bestRunLevel
end

local function SameCounts(old, new)
    if old == new then
        return true
    end
    if type(old) ~= 'table' or type(new) ~= 'table' or issecrettable(old) or issecrettable(new) then
        return false
    end
    for k, v in pairs(new) do
        local o = old[k]
        if type(v) == 'table' or type(o) == 'table' then
            if not SameCounts(o, v) then
                return false
            end
        elseif issecretvalue(v) or issecretvalue(o) or o ~= v then
            return false
        end
    end
    for k in pairs(old) do
        if new[k] == nil then
            return false
        end
    end
    return true
end

local function applyApplication(self, appStatus, pendingStatus, appDuration)
    self:SetIsApplication(put(self:IsApplication(), appStatus ~= 'none' or pendingStatus))
    self:SetIsApplicationFinished(put(self:IsApplicationFinished(),
        IsApplicationFinishedStatus(appStatus) or IsApplicationFinishedStatus(pendingStatus)))
    self:SetApplicationStatus(put(self:GetApplicationStatus(), appStatus))
    self:SetPendingStatus(put(self:GetPendingStatus(), pendingStatus))
    self:SetApplicationExpiration(appDuration > 0 and GetTime() + appDuration or nil)
end

function Activity:Update()
    local id = self:GetID()

    local _, appStatus, pendingStatus, appDuration = C_LFGList.GetApplicationInfo(id)
    local appSecret = issecretvalue(appStatus)
    if appStatus == nil then
        appStatus = 'none'
    elseif appSecret then
        appStatus = self:GetApplicationStatus() or 'none'
    end
    if issecretvalue(pendingStatus) then pendingStatus = nil end
    if issecretvalue(appDuration) then appDuration = 0 end

    changed = false
    local hadApplication = self:IsApplication()

    local info = C_LFGList.GetSearchResultInfo(id)
    if not info or issecretvalue(info) then
        if not appSecret and (hadApplication or appStatus ~= 'none' or pendingStatus) then
            applyApplication(self, appStatus, pendingStatus, appDuration)
        end
        bump(self)
        return UNSET, changed
    end
    local activityIDs = info.activityIDs
    if type(activityIDs) ~= 'table' or issecrettable(activityIDs) or issecretvalue(activityIDs[1]) then
        bump(self)
        return UNSET, changed
    end
    local activityId = activityIDs[1]
    local title = info.name
    local comment = info.comment
    local censored = info.censored
    if issecretvalue(censored) then
        censored = self:IsTitleHidden()
    else
        censored = censored == true
    end
    local voiceChat = info.voiceChat
    local iLvl = info.requiredItemLevel
    local honorLevel = info.requiredHonorLevel
    local age = info.age
    local numBNetFriends = info.numBNetFriends
    local numCharFriends = info.numCharFriends
    local numGuildMates = info.numGuildMates
    local isDelisted = info.isDelisted
    local leader = info.leaderName
    local numMembers = info.numMembers
    local leaderOverallDungeonScore = info.leaderOverallDungeonScore
    local leaderDungeonScoreInfo = info.leaderDungeonScoreInfo
    if issecrettable(leaderDungeonScoreInfo) or type(leaderDungeonScoreInfo) ~= 'table' then
        leaderDungeonScoreInfo = nil
    else
        leaderDungeonScoreInfo = leaderDungeonScoreInfo[1]
        if issecrettable(leaderDungeonScoreInfo) or type(leaderDungeonScoreInfo) ~= 'table'
            or issecretvalue(leaderDungeonScoreInfo.mapScore) or type(leaderDungeonScoreInfo.mapScore) ~= 'number'
            or issecretvalue(leaderDungeonScoreInfo.finishedSuccess) or issecretvalue(leaderDungeonScoreInfo.bestRunLevel) then
            leaderDungeonScoreInfo = nil
        end
    end

	local leaderPvpRatingInfo = info.leaderPvpRatingInfo
	if issecrettable(leaderPvpRatingInfo) or type(leaderPvpRatingInfo) ~= 'table' then
		leaderPvpRatingInfo = nil
	else
		leaderPvpRatingInfo = leaderPvpRatingInfo[1]
		if issecrettable(leaderPvpRatingInfo) or type(leaderPvpRatingInfo) ~= 'table' then
			leaderPvpRatingInfo = nil
		end
	end
	local leaderPvpRating = 0
	local requiredPvpRating = info.requiredPvpRating
    local requiredDungeonScore = info.requiredDungeonScore
	if leaderPvpRatingInfo then
		leaderPvpRating = leaderPvpRatingInfo.rating
	end
    local leaderFactionGroup = info.leaderFactionGroup
    local generalPlaystyle = info.generalPlaystyle
    local partyGUID = info.partyGUID
    local isWarMode = info.isWarMode
    local autoAccept = info.autoAccept

    if issecretvalue(title) then title = nil end
    if issecretvalue(comment) then comment = nil end
    if issecretvalue(voiceChat) then voiceChat = nil end
    if issecretvalue(iLvl) then iLvl = 0 end
    if issecretvalue(honorLevel) then honorLevel = 0 end
    if issecretvalue(age) then age = 0 end
    if issecretvalue(numBNetFriends) then numBNetFriends = 0 end
    if issecretvalue(numCharFriends) then numCharFriends = 0 end
    if issecretvalue(numGuildMates) then numGuildMates = 0 end
    if issecretvalue(isDelisted) then isDelisted = false end
    if issecretvalue(leader) then leader = nil end
    if issecretvalue(numMembers) then numMembers = 0 end
    if issecretvalue(leaderOverallDungeonScore) then leaderOverallDungeonScore = 0 end
    if issecretvalue(leaderPvpRating) then leaderPvpRating = 0 end
    if issecretvalue(requiredPvpRating) then requiredPvpRating = 0 end
    if issecretvalue(requiredDungeonScore) or type(requiredDungeonScore) ~= 'number' then requiredDungeonScore = 0 end
    if issecretvalue(leaderFactionGroup) then leaderFactionGroup = nil end
    if issecretvalue(generalPlaystyle) then generalPlaystyle = 0 end
    if issecretvalue(isWarMode) then isWarMode = false end
    if issecretvalue(autoAccept) then autoAccept = false end
    if not issecretvalue(partyGUID) and type(partyGUID) == 'string' and partyGUID ~= '' then
        self.partyGUID = partyGUID
    end

    if not activityId then
        bump(self)
        return false
    end
    if iLvl and iLvl < 0 then
        iLvl = 0
    end

	local activityInfo = GetActivityInfo(activityId);
	if not activityInfo then
		bump(self)
		return UNSET, changed
	end
	local category = activityInfo.categoryID;
	local group = activityInfo.groupFinderActivityGroupID;
	local maxMembers = activityInfo.maxNumPlayers;
	local displayType = activityInfo.displayType;
	local isMythicPlusActivity = activityInfo.isMythicPlusActivity;

    if maxMembers == numMembers or isDelisted then
        bump(self)
        return false
    end
    applyApplication(self, appStatus, pendingStatus, appDuration)

    local leaderShort
    if leader then
        leaderShort = leader:match('^(.+)%-') or leader
    end

    local hasFriendInGroup = numBNetFriends > 0 or numCharFriends > 0 or numGuildMates > 0
    if not hasFriendInGroup and leader then
        hasFriendInGroup = IsFriendOfLeader(leader)
    end

    put(self:GetLeaderShort(), leaderShort)
    put(self:GetGroupID(), group)
    put(self:GetMaxMembers(), maxMembers > 0 and maxMembers or 40)
    put(self:GetDisplayType(), displayType)
    put(self:IsMythicPlusActivity(), isMythicPlusActivity)
    put(self:GetCategoryID(), category)
    if self:GetSummary() ~= title or self:GetComment() ~= comment then
        changed = true
    end
    self.activityInfo = activityInfo
    self:SetActivityID(put(self:GetActivityID(), activityId))
    self:SetVoiceChat(put(self:GetVoiceChat(), voiceChat ~= '' and voiceChat or nil))
    self:SetItemLevel(put(self:GetItemLevel(), iLvl))
    self:SetHonorLevel(put(self:GetHonorLevel(), honorLevel or 0))
    self:SetAge(age)
    self:SetIsDelisted(put(self:IsDelisted(), isDelisted))
    local oldLeader = self:GetLeader()
    self:SetLeader(put(oldLeader, leader))
    self:SetNumMembers(put(self:GetNumMembers(), numMembers))
    self:SetIsAnyFriend(put(self:IsAnyFriend(), hasFriendInGroup))

    self:SetLeaderScore(put(self:GetLeaderScore(), leaderOverallDungeonScore or 0))
    if not SameScoreInfo(self:GetLeaderScoreInfo(), leaderDungeonScoreInfo) then
        self:SetLeaderScoreInfo(leaderDungeonScoreInfo)
        changed = true
    end
	self:SetLeaderPvpRating(put(self:GetLeaderPvpRating(), leaderPvpRating))
	self:SetPvpRating(put(self:GetPvpRating(), requiredPvpRating or 0))
    self:SetMythicPlusRating(put(self:GetMythicPlusRating(), requiredDungeonScore))
    self:SetLeaderFactionGroup(put(self:GetLeaderFactionGroup(), leaderFactionGroup))
    self:SetGeneralPlaystyle(put(self:GetGeneralPlaystyle(), generalPlaystyle))
    self:SetIsWarMode(put(self:IsWarMode(), isWarMode == true))
    self:SetIsAutoAccept(put(self:IsAutoAccept(), autoAccept == true))
    self:SetTitleHidden(put(self:GetTitleHidden(), censored or nil))

    if changed then
        self.revision = (self.revision or 0) + 1
    end
    local shown = changed

    local counts = C_LFGList.GetSearchResultMemberCounts(id)
    local rosterChanged = oldLeader ~= leader
    if not SameCounts(self.memberCounts, counts) then
        rosterChanged = true
        shown = true
    end
    if rosterChanged then
        self:BumpRosterVersion()
    end
    self.memberCounts = counts

    self:UpdateCustomData(comment, title)

    if category == 3 then
        local killedBosses = self.killedBosses
        local oldKilled, oldKnown = 0, self.killedBossesKnown
        if killedBosses then
            for _ in pairs(killedBosses) do oldKilled = oldKilled + 1 end
            wipe(killedBosses)
        else
            killedBosses = {}
            self.killedBosses = killedBosses
        end
        self.killedBossesKnown = false
        local completedEncounters = C_LFGList.GetSearchResultEncounterInfo(id)
        local known = completedEncounters == nil or type(completedEncounters) == 'table'
        if type(completedEncounters) == 'table' then
            for _, v in ipairs(completedEncounters) do
                if type(v) ~= 'string' or issecretvalue(v) then
                    known = false
                    break
                end
                killedBosses[v] = true
            end
        end
        if known then
            self.killedBossesKnown = true
        else
            wipe(killedBosses)
        end
        if self.killedBossesKnown ~= oldKnown then
            shown = true
        else
            local newKilled = 0
            for _ in pairs(killedBosses) do newKilled = newKilled + 1 end
            if newKilled ~= oldKilled then shown = true end
        end
    else
        self.killedBosses = nil
        self.killedBossesKnown = nil
    end

    self:UpdateSortValue()

    return true, shown
end

function Activity:BaseSortHandler()
    if not self._baseSortValue then
        self:UpdateSortValue()
    end
    return self._baseSortValue
end

function Activity:GetSortPin()
    return self:IsApplication() and not self:IsApplicationFinished() and 0 or 1
end

function Activity:GetTypeSortValue()
    return format('%04x%04x',
        0xFFFF - (ACTIVITY_ORDER.A[self:GetActivityID()] or ACTIVITY_ORDER.G[self:GetGroupID()] or 0),
        self:GetActivityID()
    )
end

function Activity:StatusSortValue()
    return self:IsApplication() and (
           self:IsApplicationFinished() and 1 or 0) or
           self:IsDelisted() and 9 or
           self:IsAnyFriend() and 6 or
           self:IsSelf() and 2 or
           self:IsGoldLeader() and 4 or
           self:IsSilverLeader() and 5 or
           self:IsInActivity() and 3 or 7
end

function Activity:UpdateSortValue()
    self._baseSortValue = format('%d%04x%s%08x',
        self:StatusSortValue(),
        0xFFFF - self:GetItemLevel(),
        self:GetTypeSortValue(),
        self:GetID()
    )
end

function Activity:IsInActivity()
    return self:GetLeader() and IsInGroup(LE_PARTY_CATEGORY_HOME) and (UnitInRaid(self:GetLeader()) or UnitInParty(self:GetLeader()))
end

function Activity:IsSelf()
    return self:GetLeader() and UnitIsUnit(self:GetLeader(), 'player')
end

local FILTERS = {
    ItemLevel = function(activity)
        return activity:GetItemLevel()
    end,
    RequiredScore = function(activity)
        return activity:GetRequiredScore()
    end,
    Age = function(activity)
        return activity:GetAge() / 60
    end,
    Members = function(activity)
        return activity:GetNumMembers()
    end,
}

function Activity:Match(filters)
    for key, func in pairs(FILTERS) do
        local filter = filters[key]
        if filter and filter.enable then
            local value = func(self)
            if filter.min and filter.min ~= 0 and value < filter.min then
                return false
            end
            if filter.max and filter.max ~= 0 and value > filter.max then
                return false
            end
        end
    end

    return true
end

function Activity:IsArenaActivity()
    return IsUsePvPRating(self:GetActivityID())
end

function Activity:GetRequiredScore()
    if self:IsArenaActivity() then
        return self:GetPvpRating() or 0
    end
    return self:GetMythicPlusRating() or 0
end

function Activity:IsRequiredScoreValid()
    if self:IsArenaActivity() then
        return self:IsPvPRatingValid()
    end
    return self:IsMythicPlusRatingValid()
end

function Activity:IsPvPRatingValid()
    local required = self:GetPvpRating()
    if issecretvalue(required) then
        return false
    end
    local pvpRating = GetPlayerPvPRating(self:GetActivityID())
    return pvpRating >= (required or 0)
end

function Activity:IsMythicPlusRatingValid()
    local required = self:GetMythicPlusRating()
    if issecretvalue(required) then
        return false
    end
    local score = C_ChallengeMode.GetOverallDungeonScore()
    return type(score) == 'number' and score >= (required or 0)
end

function Activity:IsItemLevelValid()
    local required = self:GetItemLevel()
    if issecretvalue(required) then
        return false
    end
    local equipLevel = GetPlayerItemLevel(self:IsUseHonorLevel())
    return equipLevel >= required
end

function Activity:IsUnusable()
    local delisted, finished = self:IsDelisted(), self:IsApplicationFinished()
    if issecretvalue(delisted) then delisted = false end
    if issecretvalue(finished) then finished = false end
    return delisted or finished
end

function Activity:IsBossKilled(name)
    local killedBosses = self.killedBosses
    return killedBosses and killedBosses[name]
end

function Activity:IsGoldLeader()
    local Leader = self:GetLeaderFullName() 
    return APP_GLOD_LEADER_MAPS and APP_GLOD_LEADER_MAPS[Leader]
end

function Activity:IsSilverLeader()
    local Leader = self:GetLeaderFullName() 
    return APP_SILVER_LEADER_MAPS and APP_SILVER_LEADER_MAPS[Leader]
end
