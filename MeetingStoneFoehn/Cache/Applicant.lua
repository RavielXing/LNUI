
BuildEnv(...)

Applicant = Addon:NewClass('Applicant', Object)

Applicant:InitAttr{
    'ID',
    'Status',
    'PendingStatus',
    'NumMembers',
    'IsNew',
    'Msg',
    'OrderID',
    'Index',
    'Name',
    'ShortName',
    'Class',
    'LocalizedClass',
    'Level',
    'ItemLevel',
    'HonorLevel',
    'IsTank',
    'IsHealer',
    'IsDamage',
    'IsAssignedRole',
    'Relationship',
    'IsMythicPlusActivity',
    'PvPRating',
    'Result',
    'Touchy',
    'RoleID',
    'ActivityID',
	'DungeonScore',
    'BestDungeonScore',
    'FactionIndex',
    'SpecID',
    'IsLeaver',
}

local leaverActivityID, leaverActivityIsDungeon
local function IsDungeonActivity(activityID)
    if issecretvalue(activityID) or type(activityID) ~= 'number' then
        return false
    end
    if activityID ~= leaverActivityID then
        local info = C_LFGList.GetActivityInfoTable(activityID)
        if type(info) ~= 'table' or issecrettable(info) then
            return false
        end
        local category = info.categoryID
        leaverActivityID = activityID
        leaverActivityIsDungeon = not issecretvalue(category) and category == 2
    end
    return leaverActivityIsDungeon
end

local APPLICANT_HAD_RESULT = {
    failed = true,
    cancelled = true,
    declined = true,
    invitedeclined = true,
    timedout = true,
}

local APPLICANT_ALREADY_TOUGHT = {
    invited = true,
    inviteaccepted = true,
    invitedeclined = true,
}

function Applicant:Constructor(id, index, activityId, isMythicPlusActivity, info)
    self.revision = (self.revision or 0) + 1

    info = info or C_LFGList.GetApplicantInfo(id)
    local status = info.applicationStatus
    local pendingStatus = info.pendingApplicationStatus
    local numMembers = info.numMembers
    local isNew = info.isNew
    local comment = info.comment
    local orderID = info.displayOrderID

    local hadSecret = issecretvalue(status) or issecretvalue(pendingStatus) or issecretvalue(numMembers)
        or issecretvalue(isNew) or issecretvalue(orderID) or issecretvalue(comment)
    self.hadSecret = hadSecret
    if not hadSecret then
        self.rawStatus, self.rawPending, self.rawNumMembers = status, pendingStatus, numMembers
        self.rawIsNew, self.rawOrderID, self.rawComment = isNew, orderID, comment
    end
	local name, class, localizedClass, level, itemLevel, honorLevel, tank, healer, damage, assignedRole, relationship, dungeonScore, pvpItemLevel, factionGroup, raceID, specId, isLeaver = C_LFGList.GetApplicantMemberInfo(id, index)
	local userFactionIndex  = factionGroup
    local itemLevelKnown = not issecretvalue(itemLevel) and type(itemLevel) == 'number' and itemLevel > 0

    if issecretvalue(status) then status = '' end
    if issecretvalue(pendingStatus) then pendingStatus = '' end
    if issecretvalue(numMembers) then numMembers = 0 end
    if issecretvalue(itemLevel) then itemLevel = 0 end
    if issecretvalue(tank) then tank = nil end
    if issecretvalue(healer) then healer = nil end
    if issecretvalue(damage) then damage = nil end
    if issecretvalue(assignedRole) then assignedRole = nil end
    if issecretvalue(dungeonScore) then dungeonScore = nil end
    if issecretvalue(name) then name = nil end
    if issecretvalue(isLeaver) then isLeaver = nil end
    if issecretvalue(level) then level = 0 end
    if issecretvalue(honorLevel) then honorLevel = 0 end

    local msg = DecodeDescriptionData(comment)

	local activityID = activityId
	if not activityID then
		local activeEntryInfo = C_LFGList.GetActiveEntryInfo()
		activityID = activeEntryInfo and activeEntryInfo.activityIDs[1]
	end
	
	local bestDungeonScoreForEntry = C_LFGList.GetApplicantDungeonScoreForListing(id, index, activityID);
	local pvpRatingInfo = C_LFGList.GetApplicantPvpRatingInfoForListing(id, index, activityID);
	
	
    self:SetID(id)
    self:SetActivityID(activityId)
    self:SetStatus(status)
    self:SetPendingStatus(pendingStatus)
    self:SetNumMembers(numMembers)
    self:SetIsNew(isNew)
    self:SetMsg(msg)
    self:SetOrderID(orderID)

    self:SetIndex(index)
    self:SetName(name)
    self:SetShortName(name and Ambiguate(name, 'short'))
    self:SetClass(class)
    self:SetLocalizedClass(localizedClass)
    self:SetLevel(level)
    self:SetItemLevel(floor(itemLevel))
    self.itemLevelKnown = itemLevelKnown
    self:SetHonorLevel(honorLevel)
    self:SetIsTank(tank)
    self:SetIsHealer(healer)
    self:SetIsDamage(damage)
    self:SetIsAssignedRole(assignedRole)
    self:SetRelationship(relationship)
    self:SetIsMythicPlusActivity(isMythicPlusActivity)
    self.dungeonScoreKnown = type(dungeonScore) == 'number'
    self:SetDungeonScore(dungeonScore or 0)
    self:SetBestDungeonScore(bestDungeonScoreForEntry)
    self:SetFactionIndex(userFactionIndex)
    self:SetSpecID(specId)
    self:SetIsLeaver(isLeaver == true)
    local pvpRatingRaw = pvpRatingInfo and pvpRatingInfo.rating
    if type(pvpRatingRaw) == 'number' and not issecretvalue(pvpRatingRaw) then
        self:SetPvPRating(pvpRatingRaw)
    else
        self:SetPvPRating(nil)
    end

    self:SetResult(pendingStatus or not APPLICANT_HAD_RESULT[status])
    self:SetTouchy(not APPLICANT_ALREADY_TOUGHT[status])
    self:SetRoleID(tank and '1' or healer and '2' or damage and '3' or assignedRole and '4')
end

function Applicant:IsLeaverShown()
    return self:IsLeaver() == true and IsDungeonActivity(self:GetActivityID())
end

function Applicant:IsDungeonListing()
    return IsDungeonActivity(self:GetActivityID())
end

Applicant._Objects = setmetatable({}, {__mode = 'v'})
function Applicant:Get(id, index, activityId, isMythicPlusActivity, info)
    local key = id * 1000 + index
    local obj = self._Objects[key]
    if not obj then
        obj = self:New(id, index, activityId, isMythicPlusActivity, info)
        self._Objects[key] = obj
    else
        obj:Constructor(id, index, activityId, isMythicPlusActivity, info)
    end
    return obj
end

function Applicant:Peek(id, index)
    return self._Objects[id * 1000 + index]
end

function Applicant.CanReuse(obj, info)
    if not obj or obj.hadSecret or obj:GetName() == nil then
        return false
    end
    local status, pending, numMembers = info.applicationStatus, info.pendingApplicationStatus, info.numMembers
    local isNew, orderID, comment = info.isNew, info.displayOrderID, info.comment
    if issecretvalue(status) or issecretvalue(pending) or issecretvalue(numMembers) then
        return false
    end
    if issecretvalue(isNew) or issecretvalue(orderID) or issecretvalue(comment) then
        return false
    end
    if obj.rawStatus ~= status or obj.rawPending ~= pending or obj.rawNumMembers ~= numMembers then
        return false
    end
    return obj.rawIsNew == isNew and obj.rawOrderID == orderID and obj.rawComment == comment
end

function Applicant:IsUseHonorLevel()
    return IsUseHonorLevel(self:GetActivityID())
end
