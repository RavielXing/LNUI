BuildEnv(...)

local CANCELABLE_STATUS = { applied = true, invited = true }

function BrowsePanel:CancelAllApplications()
    if not (C_LFGList.GetApplications and C_LFGList.CancelApplication) then
        System:Log(L['这个版本没有取消申请的接口'])
        return
    end
    if not LFGListUtil_IsAppEmpowered() then
        System:Log(LFG_LIST_APP_UNEMPOWERED)
        return
    end
    local apps = C_LFGList.GetApplications()
    if type(apps) ~= 'table' or issecrettable(apps) then
        System:Log(L['读不到申请状态，稍后再试'])
        return
    end
    local ids = {}
    for i = 1, #apps do
        local id = apps[i]
        local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(id)
        if issecretvalue(id) or issecretvalue(appStatus) or issecretvalue(pendingStatus) then
            System:Log(L['读不到申请状态，稍后再试'])
            return
        end
        if CANCELABLE_STATUS[appStatus] or pendingStatus == 'applied' then
            ids[#ids + 1] = id
        end
    end
    if #ids == 0 then
        System:Log(L['没有可取消的申请'])
        return
    end
    for i = 1, #ids do
        C_LFGList.CancelApplication(ids[i])
    end
    System:Log(format(L['已清空%d条申请'], #ids))
end

local REPLACE_CANCEL_GUARD = 10

local function PickEarliestExpiring()
    local apps = C_LFGList.GetApplications()
    if type(apps) ~= 'table' or issecrettable(apps) then
        return nil
    end
    local pickId, pickDuration
    for i = 1, #apps do
        local id = apps[i]
        local _, appStatus, pendingStatus, appDuration = C_LFGList.GetApplicationInfo(id)
        if issecretvalue(id) or issecretvalue(appStatus) or issecretvalue(pendingStatus) or issecretvalue(appDuration) then
            return nil
        end
        if appStatus == 'applied' and not pendingStatus and type(appDuration) == 'number' then
            if not pickDuration or appDuration < pickDuration then
                pickId, pickDuration = id, appDuration
            end
        end
    end
    return pickId, pickDuration
end

local function ApplicationActivityName(id)
    local activity = LfgService:GetActivity(id)
    local name = activity and activity:GetName()
    if type(name) == 'string' and not issecretvalue(name) and name ~= '' then
        return name
    end
    local info = C_LFGList.GetSearchResultInfo(id)
    if not info or issecrettable(info) then
        return '?'
    end
    local activityIDs = info.activityIDs
    if type(activityIDs) == 'table' and not issecrettable(activityIDs) and not issecretvalue(activityIDs[1]) then
        name = GetActivityName(activityIDs[1])
        if type(name) == 'string' and name ~= '' then
            return name
        end
    end
    return '?'
end

function BrowsePanel:OfferReplaceApplication(activity, reason)
    if not (C_LFGList.GetApplications and C_LFGList.CancelApplication) then
        Restriction:NotifyBlocked(reason)
        return
    end
    local ok, stateReason = self:CheckQuickApplyState()
    if not ok then
        Restriction:NotifyBlocked(stateReason)
        return
    end
    ok, stateReason = self:CheckQuickApplyTarget(activity)
    if not ok then
        Restriction:NotifyBlocked(stateReason)
        return
    end
    if self.replacingApplicationId then
        local _, status = C_LFGList.GetApplicationInfo(self.replacingApplicationId)
        if not issecretvalue(status) and status == 'applied'
            and GetTime() - (self.replacingApplicationAt or 0) < REPLACE_CANCEL_GUARD then
            Restriction:NotifyBlocked(L['上一条还在取消中，稍等'])
            return
        end
        self.replacingApplicationId = nil
        self.replacingApplicationAt = nil
    end
    local id, duration = PickEarliestExpiring()
    if not id then
        Restriction:NotifyBlocked(reason)
        return
    end
    local name = ApplicationActivityName(id)
    UI:CallMessageDialog(format(L['申请已满，要取消剩余时间最短的一条吗？\n%s（还剩%s）\n取消后等名额空出来再双击申请。'],
        name, SecondsToTime(duration, false, false, 1)), function(accepted)
        if not accepted then
            return
        end
        local _, numActive = C_LFGList.GetNumApplications()
        if not issecretvalue(numActive) and type(numActive) == 'number' and numActive < MAX_LFG_LIST_APPLICATIONS then
            System:Log(L['已经有空名额了，直接双击申请'])
            return
        end
        local _, status, pending = C_LFGList.GetApplicationInfo(id)
        if issecretvalue(status) or issecretvalue(pending) or status ~= 'applied' or pending then
            System:Log(L['那条申请已经不在了'])
            return
        end
        self.replacingApplicationId = id
        self.replacingApplicationAt = GetTime()
        C_LFGList.CancelApplication(id)
        System:Log(format(L['已取消：%s'], name))
    end, 'replaceApplication')
end
