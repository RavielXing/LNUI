
BuildEnv(...)

LfgService = Addon:NewModule('LfgService', 'AceEvent-3.0', 'AceBucket-3.0', 'AceHook-3.0')

local UPDATES_PER_FRAME = 10

function LfgService:OnInitialize()
    self.activityHash = {}
    self.activityList = {}
    self.activityRemoved = {}
    self.activityPool = {}
    self.activityPoolSeen = {}
    self.activityPoolGen = 0
    self.pendingUpdates = {}
    self.deferredUpdates = {}
    self.roundResultIds = {}

    self:RegisterEvent('LFG_LIST_SEARCH_RESULTS_RECEIVED')
    self:RegisterEvent('LFG_LIST_SEARCH_FAILED')
    self:RegisterBucketEvent('LFG_LIST_SEARCH_RESULT_UPDATED', 0.2, 'LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET')
    self:RegisterBucketEvent('LFG_LIST_APPLICATION_STATUS_UPDATED', 0.2, 'LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET')

    self.declinedParties = {}
    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED')

    self:SecureHook(C_LFGList, 'Search', 'C_LFGList_Search')

    self.groupGeneration = 0
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'BumpGroupGeneration')
    self:RegisterEvent('PARTY_LEADER_CHANGED', 'BumpGroupGeneration')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'BumpGroupGeneration')
    self:RegisterEvent('FRIENDLIST_UPDATE', 'BumpGroupGeneration')
    self:RegisterEvent('BN_FRIEND_LIST_SIZE_CHANGED', 'BumpGroupGeneration')
end

function LfgService:BumpGroupGeneration()
    self.groupGeneration = (self.groupGeneration or 0) + 1
end

function LfgService:LFG_LIST_APPLICATION_STATUS_UPDATED(_, id, newStatus)
    if issecretvalue(newStatus) or newStatus ~= 'declined' then
        return
    end
    local info = C_LFGList.GetSearchResultInfo(id)
    if type(info) ~= 'table' or issecrettable(info) then
        return
    end
    local guid = info.partyGUID
    if issecretvalue(guid) or type(guid) ~= 'string' or guid == '' or self.declinedParties[guid] then
        return
    end
    self.declinedParties[guid] = true
    self:BumpListVersion()
end

function LfgService:IsPartyDeclined(guid)
    return guid ~= nil and self.declinedParties[guid] == true
end

function LfgService:C_LFGList_Search()
    self.inSearch = true
    self.dirty = true
    self:BumpListVersion()
end

function LfgService:AbortSearch()
    self.inSearch = false
    local deferred = self.deferredUpdates
    if next(deferred) == nil then
        return
    end
    local pending = self.pendingUpdates
    for id in pairs(deferred) do
        pending[id] = true
        deferred[id] = nil
    end
    self:StartUpdateDrain()
end

function LfgService:GetActivity(id)
    return self.activityHash[id]
end

function LfgService:GetActivityCount()
    return #self.activityList
end

function LfgService:GetActivityList()
    return self.activityList
end

function LfgService:RemoveActivity(id)
    self.activityRemoved[id] = true

    local activity = self:GetActivity(id)
    if not activity then
        return
    end
    tDeleteItem(self.activityList, activity)
    self.activityHash[id] = nil
    self:BumpListVersion()
end

function LfgService:IsActivityRemoved(id)
    return self.activityRemoved[id]
end

function LfgService:UpdateActivity(id)
    if self:IsActivityRemoved(id) then
        return
    end

    local activity = self:GetActivity(id)
    if not activity then
        if self.roundResultIds[id] then
            self:CacheActivity(id)
        else
            local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(id)
            if not issecretvalue(appStatus) and not issecretvalue(pendingStatus)
                and (appStatus == nil or appStatus == 'none') and not pendingStatus then
                return
            end
            if not self:_CacheActivity(id, true) then
                return
            end
        end
        self:BumpListVersion()
        self:SendMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED', #self.activityList)
    else
        local itemLevelWasValid = activity:GetItemLevel() and activity:IsItemLevelValid()
		if activity:Update() == false then
            self:RemoveActivity(id)
        elseif itemLevelWasValid and not activity:IsItemLevelValid()
            and not (activity:IsApplication() and not activity:IsApplicationFinished()) then
            self:RemoveActivity(id)
        end
        self:BumpListVersion()
    end
end

function LfgService:CacheActivity(id)
    if not self:_CacheActivity(id) then
        self:RemoveActivity(id)
    end
end

function LfgService:_CacheActivity(id, onlyApplication)
    local activity = self.activityPool[id] or Activity:New(id)
    if activity:Update() == false then
        self.activityPool[id] = nil
        self.activityPoolSeen[id] = nil
        return
    end
    self.activityPool[id] = activity
    self.activityPoolSeen[id] = self.activityPoolGen

    if onlyApplication and not (activity:IsApplication() and not activity:IsApplicationFinished()) then
        return
    end

    if self.activityId and activity:GetActivityID() ~= self.activityId
        and not (activity:IsApplication() and not activity:IsApplicationFinished()) then
        return
    end

    if not self.activityHash[id] and activity:GetActivityID() == nil then
        return
    end

    tinsert(self.activityList, activity)
    self.activityHash[id] = activity

    return true
end

function LfgService:LFG_LIST_SEARCH_FAILED(event, reason)
    if issecretvalue(reason) or type(reason) ~= 'string' then
        reason = nil
    end
    self:LFG_LIST_SEARCH_RESULTS_RECEIVED(event, reason)
end

function LfgService:LFG_LIST_SEARCH_RESULTS_RECEIVED(event, reason)
    if Restriction:IsRestricted() then
        self.skippedFullList = true
        self.dirty = true
        self:AbortSearch()
        return
    end

    table.wipe(self.activityList)
    table.wipe(self.activityHash)
    table.wipe(self.activityRemoved)
    local roundIds = self.roundResultIds
    table.wipe(roundIds)
    table.wipe(self.pendingUpdates)
    table.wipe(self.deferredUpdates)
    if self.drainFrame then
        self.drainFrame:Hide()
    end

    self.activityPoolGen = self.activityPoolGen + 1
    self:BumpListVersion()

    self.inSearch = false
    local applications = C_LFGList.GetApplications()

    self.activityApps = self.activityApps or {}
    table.wipe(self.activityApps)

    for _, id in ipairs(applications) do
        self.activityApps[id] = true
        roundIds[id] = true
        self:CacheActivity(id)
    end

    local _, resultList = C_LFGList.GetSearchResults()
    for _, id in ipairs(resultList) do
        roundIds[id] = true
        if not self.activityApps[id] then
            self:CacheActivity(id)
        end
    end

    local gen = self.activityPoolGen
    for id in pairs(self.activityPool) do
        if self.activityPoolSeen[id] ~= gen then
            self.activityPool[id] = nil
            self.activityPoolSeen[id] = nil
        end
    end

    if Restriction:IsDataLocked() then
        self.skippedFullList = true
        self.dirty = true
    else
        self.skippedFullList = nil
    end

    self:SendMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED', self:GetActivityCount())
    self:SendMessage('MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED', event == 'LFG_LIST_SEARCH_FAILED', reason)
end

function LfgService:LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET(results)
    if Restriction:IsRestricted() then
        return
    end
    if self.inSearch then
        local deferred = self.deferredUpdates
        for id in pairs(results) do
            deferred[id] = true
        end
        return
    end

    local pending = self.pendingUpdates
    local added = false
    for id in pairs(results) do
        if not pending[id] then
            pending[id] = true
            added = true
        end
    end
    if added then
        self:StartUpdateDrain()
    end
end

function LfgService:StartUpdateDrain()
    local frame = self.drainFrame
    if not frame then
        frame = CreateFrame('Frame')
        frame:Hide()
        self.drainFrame = frame
        frame:SetScript('OnUpdate', function()
            if Restriction:IsRestricted() then
                table.wipe(self.pendingUpdates)
                frame:Hide()
                return
            end

            local pending = self.pendingUpdates
            local done = 0
            for id in pairs(pending) do
                self:UpdateActivity(id)
                pending[id] = nil
                done = done + 1
                if done >= UPDATES_PER_FRAME then
                    break
                end
            end

            if next(pending) == nil then
                frame:Hide()
                self:BumpListVersion()
                self:SendMessage('MEETINGSTONE_ACTIVITIES_RESULT_UPDATED')
            end
        end)
    end
    if not frame:IsShown() then
        frame:Show()
    end
end


function LfgService:Search(categoryId, baseFilter, activityId, advancedFilter, activityIDsFilter)
    self.activityId = activityId
    local filterVal = 0
    if categoryId == 2 then
        filterVal = 1
    end


    local languages = C_LFGList.GetLanguageSearchFilter();
    if advancedFilter or activityIDsFilter then
        C_LFGList.Search(categoryId, filterVal, baseFilter, languages, nil, advancedFilter, activityIDsFilter)
    else
        C_LFGList.Search(categoryId, filterVal, baseFilter, languages)
    end
    self.dirty = false
end

function LfgService:IsDirty()
    return self.dirty
end

function LfgService:IsSearching()
    return self.inSearch == true
end

function LfgService:AdoptSearch(activityId)
    self.activityId = activityId
    self.dirty = false
end

function LfgService:BumpListVersion()
    self.listVersion = (self.listVersion or 0) + 1
end

function LfgService:GetListVersion()
    return self.listVersion or 0
end

function LfgService:GetSearchResultMemberInfo(...)
    local info = C_LFGList.GetSearchResultPlayerInfo(...)
	if (not info or issecrettable(info)) then
		return
	end
	local role, class, classLocalized, spec, isLeader = info.assignedRole, info.classFilename, info.className, info.specName, info.isLeader
	if issecretvalue(role) then role = nil end
	if issecretvalue(class) then class = nil end
	if issecretvalue(classLocalized) then classLocalized = nil end
	if issecretvalue(spec) then spec = nil end
	if issecretvalue(isLeader) then isLeader = nil end
	local name = info.name
	if issecretvalue(name) or type(name) ~= 'string' or name == '' then name = nil end
	local isLeaver = info.isLeaver
	if issecretvalue(isLeaver) then isLeaver = nil end
	return role, class, classLocalized, spec, isLeader, name, isLeaver == true or nil
end

local function ReadClass(info)
    if not info or issecrettable(info) then
        return
    end
    local class = info.classFilename
    if issecretvalue(class) then
        return
    end
    return class
end

function LfgService:GetSearchResultLeaderClass(id, numMembers)
    local getLeaderInfo = C_LFGList.GetSearchResultLeaderInfo
    if getLeaderInfo then
        return ReadClass(getLeaderInfo(id))
    end
    for i = 1, numMembers or 0 do
        local info = C_LFGList.GetSearchResultPlayerInfo(id, i)
        if not info or issecrettable(info) then
            return
        end
        local isLeader = info.isLeader
        if not issecretvalue(isLeader) and isLeader then
            return ReadClass(info)
        end
    end
end