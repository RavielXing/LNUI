BuildEnv(...)
-- 浏览页的申请操作：设置页“强制清空所有申请”，以及满5条时双击第6支的“取消一条再申请”。
-- 跟BrowseMenu.lua一样，只给BrowsePanel挂方法，加载在BrowsePanel之后。
-- 取消时算“还挂着”的申请：已申请、收到邀请还没回，以及队伍申请还在等职责确认的。
-- 接受了邀请正在进组的不动，已经结束的（被拒、超时、取消过）也不用动。
local CANCELABLE_STATUS = { applied = true, invited = true }
-- 设置页“强制清空所有申请”：申请卡住（一直算“正在申请”，申请和建队都被挡）时，不用退到角色选择就能清掉。
-- 只取消申请，自己挂的活动不碰。先把每条都读一遍，有一条读不到（secret）就一条都不动，免得清一半。
-- 取消是发给服务端的，回来的状态更新照常刷列表和申请按钮。结果在聊天框说一行。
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

-- 替换取消发出后多少秒内再双击只提示“还在取消中”，超时就当没这回事（事件丢了也不会一直挡着）。
local REPLACE_CANCEL_GUARD = 10
-- 申请满5条时挑“剩余时间最短”的那条（最早申请的）。读不到任何一条（secret）就不挑，整次不做。
local function PickEarliestExpiring()
    local apps = C_LFGList.GetApplications()

    if type(apps) ~= 'table' or issecrettable(apps) then
        return nil
    end

    local pickId, pickDuration

    for i = 1, #apps do
        local id = apps[i]
        local _, appStatus, pendingStatus, appDuration = C_LFGList.GetApplicationInfo(id)
        -- 时长也得在判真假之前挡：对secret判真假本身就报错。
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

-- 要取消的那条申请的活动名（不用标题：可能被暴雪隐藏）。对象不在列表里就按搜索结果的活动ID现取，都读不到给'?'。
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

-- 满5条时双击：确认后取消剩余时间最短的那条，同一下接着申请双击的这支（ReplaceApplication）。
-- 名额没空出来前再双击只提示（replacingApplicationId，10秒兜底，状态事件里清）。
function BrowsePanel:OfferReplaceApplication(activity, reason)

    if not (C_LFGList.GetApplications and C_LFGList.CancelApplication) then
        Restriction:NotifyBlocked(reason)

        return
    end

    -- 满额时也可能同时有邀请在等；先按双击原有的检查走一遍，别把邀请/职责确认晾着。
    local ok, stateReason = self:CheckQuickApplyState()

    if not ok then
        Restriction:NotifyBlocked(stateReason)

        return
    end

    -- 双击的这支本来就申请不了（申请过、下架、满员、自己在里面）就别让玩家白取消一条，照原样给原因。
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

    -- 框里写的是要取消的那条，不是双击的这支。
    local name = ApplicationActivityName(id)
    UI:CallMessageDialog(format(L['申请已满，要取消剩余时间最短的一条，改申请这支队伍吗？\n%s（还剩%s）'],
        name, SecondsToTime(duration, false, false, 1)), function(accepted)

        if accepted then
            self:ReplaceApplication(id, name, activity)
        end
    end, 'replaceApplication')
end

-- 确认框点了确定（真点击：回调在对话框按钮的OnClick里，ApplyToGroup这一下能调）。
-- 框开着的这段时间什么都可能变了，双击那串检查先重来一遍，哪步不过就一条都不取消；角色也按这一刻的。
-- 检查都在取消之前做：取消发出去以后那条会挂着“取消中”的待定状态，再查自己的申请状态就过不去了。
-- 顺序是先取消再申请，反过来就是第6条。取消要等服务端回话才真释放名额，服务端收不收紧跟着到的申请没有实证：
-- 收下了就是一步换掉；收不下的话暴雪自己报错，那条照样取消了，等名额空出来再双击就是普通申请。所以结果只说“发出了”。
function BrowsePanel:ReplaceApplication(id, name, activity)
    local ok, why = self:CheckQuickApplyState()

    if not ok then
        Restriction:NotifyBlocked(why)

        return
    end

    ok, why = self:CheckQuickApplyTarget(activity)

    if not ok then
        Restriction:NotifyBlocked(why)

        return
    end

    local tank, healer, dps = BrowsePanel.GetQuickApplyRoles()

    if not (tank or healer or dps) then
        Restriction:NotifyBlocked(LFG_LIST_MUST_SELECT_ROLE)

        return
    end

    local target = ApplicationActivityName(activity:GetID())
    local _, numActive = C_LFGList.GetNumApplications()

    if issecretvalue(numActive) or type(numActive) ~= 'number' then
        Restriction:NotifyBlocked(L['读不到申请状态，稍后再试'])

        return
    end

    -- 申请按钮那串（排着随机队列、不是队长、队伍超员、没有可用职责、有人掉线）框开着时也可能变了，哪条不过都别取消。
    -- 满额带'max'的就是要替换的情形，放行；满额又不带'max'的（取消一条也申请不了）照样挡。
    local usable, reason, code = self:CheckSignUpStatus(activity)

    if not usable and code ~= 'max' then
        Restriction:NotifyBlocked(reason)

        return
    end

    -- 框开着的时候别的申请被拒或超时了，名额已经空出来：不取消，直接申请。
    if numActive < MAX_LFG_LIST_APPLICATIONS then
        self:SendQuickApply(activity, tank, healer, dps)
        System:Log(format(L['有空名额了，已发出申请：%s'], target))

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
    self:SendQuickApply(activity, tank, healer, dps)
    System:Log(format(L['已取消：%s，已发出申请：%s'], name, target))
end
