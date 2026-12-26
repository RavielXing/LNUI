BuildEnv(...)

LfgService = Addon:NewModule('LfgService', 'AceEvent-3.0', 'AceBucket-3.0', 'AceHook-3.0')

-- 一帧最多处理多少条结果变化。攒批会把开销挤进一帧，攒完要摊开做，不然单帧尖峰反而更高。
local UPDATES_PER_FRAME = 10
-- 单条更新只改了列表看不见的东西（年龄；同职业同职责换人这类成员构成没变的）时不整屏刷新，
-- 但最多压这么多秒：之后再来一批，不管变没变都刷一次，年龄过滤、成员名字（粉丝标记）跟上。
local HIDDEN_CHANGE_MAX_DELAY = 10
-- 成员缓存的安全门间隔：同职业同职责换人成员构成不变，Update不换成员版本号，靠这个定时作废兜底。
local ROSTER_SAFETY_INTERVAL = 10

function LfgService:OnInitialize()
    self.activityHash = {}
    self.activityList = {}
    self.activityRemoved = {}
    -- 跨搜索复用的活动对象池（按searchResultID），同一批队伍每轮都会再来，别反复重建。
    self.activityPool = {}
    self.activityPoolSeen = {}
    self.activityPoolGen = 0
    self.pendingUpdates = {}
    -- 搜索在途时到的单条更新先记在这，见LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET。
    self.deferredUpdates = {}
    -- 聊天锁里（首领战）到的单条更新先记在这，锁解除时补读，见OnDataLockReleased。
    self.lockedUpdates = {}
    -- 最近一次收下的整轮结果里有哪些ID（含申请），单条更新靠它判断一条不在列表里的队伍该不该补进来。
    self.roundResultIds = {}

    -- 性能计数：只加整数，正式逻辑不读。
    self.perf = { shown = 0, hidden = 0, removed = 0, skip = 0, notify = 0, held = 0, flush = 0, rosterBump = 0, rosterSkip = 0, rosterSafety = 0 }
    -- 成员缓存安全门上次生效的时间；第一次通知不额外抬，缓存本来就是新的。
    self.rosterSafetyAt = GetTime()
    -- 安全门要作废的队伍：单条更新读到了、但成员构成没变（没换成员版本号）的那些。同职业同职责换人一定伴着
    -- 这支队伍的单条更新，没来更新的队伍客户端那份成员数据也没变，重读读到的还是一样的。弱键，对象丢了自动清。
    self.rosterSuspects = setmetatable({}, { __mode = 'k' })

    self:RegisterEvent('LFG_LIST_SEARCH_RESULTS_RECEIVED')
    -- 失败事件单独接，为了拿它带的原因（throttled＝搜得太勤被服务端节流）；处理还是走收到结果那一个函数，只多带原因。
    self:RegisterEvent('LFG_LIST_SEARCH_FAILED')
    -- 结果变化和申请状态变化是逐条来的，攒一个bucket再处理，免得每条都全量刷列表。
    self:RegisterBucketEvent('LFG_LIST_SEARCH_RESULT_UPDATED', 0.2, 'LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET')
    self:RegisterBucketEvent('LFG_LIST_APPLICATION_STATUS_UPDATED', 0.2, 'LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET')

    -- 被拒按队伍记（partyGUID）：团长撤下重挂会换一个结果ID、申请状态回到none，但partyGUID不变，
    -- 按结果ID判被拒的话重挂一次就又冒出来。暴雪自己的列表也是这么记的（LFGList.lua的declines）。
    -- 只记这次登录（不进存档），跟“申请状态是暴雪这次登录的数据”同一口径，/reload就清了。
    -- 上面那个0.2秒分桶照旧管刷新；这里另挂一个直连的，只往表里记一笔，不碰分桶。
    self.declinedParties = {}
    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED')

    self:SecureHook(C_LFGList, 'Search', 'C_LFGList_Search')
    -- 自己调C_LFGList.Search时被客户端拦下要当场知道（见Search）。别的插件、别的接口被拦也会来，只认“正在调”那一下。
    self:RegisterEvent('ADDON_ACTION_BLOCKED', 'OnActionBlocked')
    self:RegisterEvent('ADDON_ACTION_FORBIDDEN', 'OnActionBlocked')

    -- 列表里自己、同队、好友那类判断取决于组队和好友状态，这些事件一来就让相关缓存作废。
    self.groupGeneration = 0
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'BumpGroupGeneration')
    self:RegisterEvent('PARTY_LEADER_CHANGED', 'BumpGroupGeneration')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'BumpGroupGeneration')
    self:RegisterEvent('FRIENDLIST_UPDATE', 'BumpGroupGeneration')
    self:RegisterEvent('BN_FRIEND_LIST_SIZE_CHANGED', 'BumpGroupGeneration')

    -- 自己队伍的partyGUID（见IsOwnParty）。进组/组建带新GUID，离组清掉。
    self:RegisterEvent('GROUP_JOINED', 'OnOwnPartyChanged')
    self:RegisterEvent('GROUP_FORMED', 'OnOwnPartyChanged')
    self:RegisterEvent('GROUP_LEFT', 'OnOwnPartyChanged')

    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED', 'OnDataLockReleased')
    -- 大秘境结束也补读；这时聊天锁还没解的话，处理那一帧会挪回锁里那份，等解锁再读。
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED', function(_, restricted)
        if not restricted then
            self:OnDataLockReleased()
        end
    end)
    self:RegisterMessage('MEETINGSTONE_EXTRA_CHANGED')
end

function LfgService:BumpGroupGeneration()
    self.groupGeneration = (self.groupGeneration or 0) + 1
end

-- 自己队伍的partyGUID：受限地图（地下城/团本的通讯限制、首领战、大秘境）里队长名、UnitIsUnit、UnitInRaid都可能是secret，
-- 按名字认不出“自己开的/自己在的队”；搜索结果的partyGUID官方标了NeverSecret，拿它跟自己队伍的GUID比，唯一到那一支队。
-- 两个来源分开存，谁对上都算：
--   eventGUID：GROUP_JOINED/GROUP_FORMED带的（只认家园队伍分类），离组清；
--   learnedGUID：能判出来时学的，搜索结果hasSelf读到true、或按名字（非secret）判出自己/同队的那条结果的partyGUID。
-- 换队（进组/组建/离组）两份一起作废，学的那份只在跟新GUID相同时留着；/reload后两份都是空的，等下一次能判出来时再学。
-- 只比字符串，不建表、不问暴雪，过滤和排序热路径上每次两次比较。
function LfgService:OnOwnPartyChanged(event, category, partyGUID)
    if issecretvalue(category) or (category ~= nil and category ~= LE_PARTY_CATEGORY_HOME) then
        return
    end
    if issecretvalue(partyGUID) or type(partyGUID) ~= 'string' or partyGUID == '' then
        partyGUID = nil
    end
    if event == 'GROUP_LEFT' then
        self.eventGUID, self.learnedGUID = nil, nil
    else
        self.eventGUID = partyGUID
        if self.learnedGUID ~= partyGUID then
            self.learnedGUID = nil
        end
    end
    self:BumpGroupGeneration()
end

function LfgService:IsOwnParty(guid)
    return guid ~= nil and (guid == self.eventGUID or guid == self.learnedGUID)
end

-- guid是搜索结果的partyGUID（Activity:Update只存非secret的非空串）。
function LfgService:LearnOwnParty(guid)
    if guid and guid ~= self.learnedGUID then
        self.learnedGUID = guid
    end
end

-- hasSelf读到false、GUID却是学来的那份：学的那份过时了（多半是离组事件没来），丢掉，别把旧队一直当自己。
-- 进组事件带的那份不动：那是暴雪当场给的。
function LfgService:ForgetOwnParty(guid)
    if guid and guid == self.learnedGUID then
        self.learnedGUID = nil
    end
end

-- 只认对方拒绝（declined），跟GroupFilter.IsDeclinedHidden同一口径；满员、撤牌被拒不算。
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
    -- 列表里可能还有同一支队伍重挂的那条，让下一轮刷新重跑过滤。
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

-- 在途的搜索不会再有结果了（受限跳过了整轮结果、面板等结果超时）：不当作“搜索中”，逐条更新照常收。
-- 之后真有结果到了还是整轮重建，多收的几条逐条更新不碍事。
-- 在途期间攒下的单条更新这时补刷：没有整轮重建兜着，不补的话这期间变了的申请状态（被拒、取消、职责确认结束）
-- 就一直停在旧值，行上一直转圈。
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

-- 置灰留着的过期行也在列表里、也算数（跟浏览页“总数：显示/全部”的左边那个数同口径），刷新后归零。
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

-- 设置页“保留过期队伍”（KEEP_EXPIRED_GROUPS，账号级，默认关）。正在进行的申请不留：申请状态还要跟着暴雪走，
-- 冻结条/置顶靠它放手，按原来的样子拿掉。
function LfgService:ShouldKeepExpired(activity)
    if not MEETINGSTONE_UI_DB.KEEP_EXPIRED_GROUPS then
        return false
    end
    return not (activity:IsApplication() and not activity:IsApplicationFinished())
end

-- 队伍过期/下架/满员：行留在列表原位、置灰，不能点。记成已删除，这一轮后面的单条更新不会再改它、也不会把它当新队伍加回来；
-- 下一次整轮搜索（刷新、重新搜、换分类）列表整个重建，过期行跟着清空。同一支队伍只有一个对象，不会重复留。
function LfgService:ExpireActivity(id, activity)
    self.activityRemoved[id] = true
    if activity:IsExpired() then
        return
    end
    activity:SetExpired()
    self.expiredCount = (self.expiredCount or 0) + 1
    self:BumpListVersion()
end

-- 开关关掉：留着的过期行当场拿掉，跟没开过一样。
function LfgService:PurgeExpired()
    if not self.expiredCount or self.expiredCount == 0 then
        return
    end
    local list = self.activityList
    for i = #list, 1, -1 do
        local activity = list[i]
        if activity:IsExpired() then
            table.remove(list, i)
            self.activityHash[activity:GetID()] = nil
        end
    end
    self.expiredCount = 0
    self:BumpListVersion()
    self:SendMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED', self:GetActivityCount())
    self:NotifyListUpdated()
end

function LfgService:MEETINGSTONE_EXTRA_CHANGED(_, key, value)
    if key == 'KEEP_EXPIRED_GROUPS' and not value then
        self:PurgeExpired()
    end
end

function LfgService:UpdateActivity(id)
    if self:IsActivityRemoved(id) then
        self.perf.skip = self.perf.skip + 1
        return
    end

    local activity = self:GetActivity(id)
    if not activity then
        if self.roundResultIds[id] then
            self:CacheActivity(id)
        else
            -- 这一轮结果里本来就没有的队伍（上一轮或别的板块搜到过，客户端还记着它，变动时照样发单条更新），
            -- 暴雪列表收到这种更新只刷已有的行、不加行，这里也不往列表里加，不然服务端这轮没给的队伍
            -- （比如装等要求比自己高的）每变一次就被带回来。只有正在进行的申请例外，申请状态要能跟上。
            -- 先用申请状态挡掉绝大多数，免得每条都跑一遍Update；读不到（secret）的交给Activity判。
            local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(id)
            if not issecretvalue(appStatus) and not issecretvalue(pendingStatus)
                and (appStatus == nil or appStatus == 'none') and not pendingStatus then
                self.perf.skip = self.perf.skip + 1
                return
            end
            -- 这里没收进来不记成已删除：之后真申请了这支队伍，申请状态的更新还要能把它补进来。
            if not self:_CacheActivity(id, true) then
                self.perf.skip = self.perf.skip + 1
                return
            end
        end
        self:BumpListVersion()
        self:SendMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED', #self.activityList)
    else
        -- 刷新前装等要求够不够先记下，下面判是不是“刚提高到自己够不着”。
        local itemLevelWasValid = activity:GetItemLevel() and activity:IsItemLevelValid()
		-- Update是三态（见Activity.lua顶部），只有== false才是队伍真没了。
		-- 别写not：会把读不到也当删除，受限场景一进来整屏被清空。
        local oldRoster = activity:GetRosterVersion()
        local result, shown = activity:Update()
        -- 只数真读到了的：删掉的、读不到的本来就不碰成员缓存。
        if result == true then
            if activity:GetRosterVersion() ~= oldRoster then
                self.perf.rosterBump = self.perf.rosterBump + 1
            else
                self.perf.rosterSkip = self.perf.rosterSkip + 1
            end
            -- 只要这次读到了、成员版本号没换，就可能是同职业同职责换人。
            -- 不能只在shown=false时记：这次同时改了标题/评分/申请状态的话，shown 为真也照样没有换号。
            if activity:GetRosterVersion() == oldRoster then
                self.rosterSuspects[activity] = true
            end
        end
        if result == false then
            self.perf.removed = self.perf.removed + 1
            if self:ShouldKeepExpired(activity) then
                self:ExpireActivity(id, activity)
            else
                self:RemoveActivity(id)
            end
        elseif itemLevelWasValid and not activity:IsItemLevelValid()
            and not (activity:IsApplication() and not activity:IsApplicationFinished())
            and not activity:IsSelf() and not activity:IsInActivity() then
            -- 队伍把装等要求提到了自己之上：服务端下一轮就不会再给它（手动刷新后它就不在了），这里提前拿掉，
            -- 跟刷新后的样子一致。记成已删除，这一轮里它后面的更新不会再把它加回来。
            -- 只认“从够变成不够”：本来就不够、却在整轮结果里的队伍（PvP装等口径不同之类）保持原样。
            -- 正在申请的不动，申请状态还要显示。
            -- 自己开的、自己在的队也不动：队长提了要求、或自己换装掉了装等，这支队还是自己的队，不是“申请不了的别人的队”；
            -- 拿掉了自己的队就从列表里消失。下次整轮搜索服务端给不给是服务端的事，这里不提前替它拿。
            self.perf.removed = self.perf.removed + 1
            self:RemoveActivity(id)
        elseif shown then
            -- 版本号在这里加，别等队列清空：客户端每0.2秒推一批，队列几乎清不空，人数、申请状态会一直显示旧值。
            self.perf.shown = self.perf.shown + 1
            self:BumpListVersion()
        elseif result == true then
            -- 只变了列表看不见的（年龄等）：不涨版本号，记下从什么时候开始压着，见NotifyListUpdated。
            self.perf.hidden = self.perf.hidden + 1
            self.hiddenChangeSince = self.hiddenChangeSince or GetTime()
        else
            -- 读不到、也没有申请状态要落：对象一个字段都没动，没有要压着等刷的东西。
            self.perf.skip = self.perf.skip + 1
        end
    end
end

-- 收不进来的记成已删除，这一轮后面的单条更新不再管它；只有“新队伍这次读不到”不记，
-- 等它的单条更新到了（UpdateActivity里roundResultIds那条路）再收。
function LfgService:CacheActivity(id)
    local ok, unread = self:_CacheActivity(id)
    if not ok and not unread then
        self:RemoveActivity(id)
    end
end

-- onlyApplication：只收正在进行的申请（单条更新带来的、这一轮结果里没有的队伍，见UpdateActivity）。
function LfgService:_CacheActivity(id, onlyApplication)
    -- 复用前几轮的对象，省掉建表开销，Update会把状态刷成新的。
    local pooled = self.activityPool[id]
    local activity = pooled or Activity:New(id)
    -- 只有队伍真没了才放掉池里的对象，受限场景读不到时留在池里等下一轮。
    local result = activity:Update()
    if result == false then
        self.activityPool[id] = nil
        self.activityPoolSeen[id] = nil
        return
    end
    -- 复用的对象这次真读到了，成员缓存也作废：Update只在队长或构成变了时换成员版本号，
    -- 同职业同职责换了人的话，用户点刷新也还是旧名单。读不到（UNSET）的不换，换了成员缓存会去读secret的成员表。
    if pooled and result == true then
        activity:BumpRosterVersion()
    end
    -- 上一轮留着的过期行，这一轮又读到了正常的（重新挂上）：去掉过期标记，按正常行显示。
    -- 版本号也要涨：SetExpired涨过一次，状态图标/提示框按版本号缓存的是过期时的样子，字段没变的话Update不会再涨。
    if activity.expired then
        activity.expired = nil
        activity.revision = (activity.revision or 0) + 1
    end
    self.activityPool[id] = activity
    self.activityPoolSeen[id] = self.activityPoolGen

    if onlyApplication and not (activity:IsApplication() and not activity:IsApplicationFinished()) then
        return
    end

    -- 搜的是某个具体活动时，别的活动的队伍不进列表；正在进行的申请（申请着、受邀待回）例外，切到哪个活动都留着、钉在最上面。
    -- 申请一结束就跟别的队伍一样按活动挡掉。
    if self.activityId and activity:GetActivityID() ~= self.activityId
        and not (activity:IsApplication() and not activity:IsApplicationFinished()) then
        return
    end

    -- 这次读不到的新对象别进列表，它一个字段都没填，进去就是一行空队伍。池里复用的旧对象保持原样。
    -- 第二个返回值告诉CacheActivity这只是读不到，别记成已删除。
    if not self.activityHash[id] and activity:GetActivityID() == nil then
        return nil, true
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

-- reason只有失败事件才有，收到结果时是nil。
function LfgService:LFG_LIST_SEARCH_RESULTS_RECEIVED(event, reason)
    -- 大秘境里队伍信息是secret，整轮都不收，列表冻在上一次的样子，离开后再重搜（见Restriction.lua）。
    if Restriction:IsRestricted() then
        self.skippedFullList = true
        -- 离开受限时面板关着就不会补搜，记成脏的，下次打开面板时MEETINGSTONE_OPEN会重搜。
        self.dirty = true
        -- 这轮结果不收了，搜索也就不算还在进行。
        self:AbortSearch()
        return
    end

    -- 首领战/PvP对局里的聊天锁：这轮的活动ID、队长名都是secret，新行一条都建不起来，
    -- 收下去只会把上一轮清空（自己的队也跟着没）。冻住列表，锁解除时按skippedFullList补搜；
    -- 结果消息照发，不然界面上那次搜索一直转圈（大秘境那边有受限提示兜着，这里没有）。
    if Restriction:IsDataLocked() then
        self.skippedFullList = true
        self.dirty = true
        self:AbortSearch()
        self:SendMessage('MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED', event == 'LFG_LIST_SEARCH_FAILED', reason)
        return
    end

    table.wipe(self.activityList)
    table.wipe(self.activityHash)
    table.wipe(self.activityRemoved)
    -- 整轮重建：留着的过期行一起清掉。
    self.expiredCount = 0
    local roundIds = self.roundResultIds
    table.wipe(roundIds)
    -- 上一轮攒下的待更新项作废，搜索在途时记下的也一样：整轮重建会按现在的状态全部重读。
    table.wipe(self.pendingUpdates)
    table.wipe(self.deferredUpdates)
    table.wipe(self.lockedUpdates)
    if self.drainFrame then
        self.drainFrame:Hide()
    end

    self.activityPoolGen = self.activityPoolGen + 1
    self:BumpListVersion()
    -- 整轮搜索会给读到的复用对象都换成员版本号（_CacheActivity），之前记的嫌疑一并清掉。
    table.wipe(self.rosterSuspects)

    self.inSearch = false
    local applications = C_LFGList.GetApplications()

    -- 申请中的队伍也会出现在搜索结果里，单独记一份，免得跟结果重复缓存。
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

    -- 这一轮没露面的对象放掉。注意：必须放在认领之后，放在开头就等于每次搜索都清空池子，
    -- 同一板块点刷新也复用不上。
    local gen = self.activityPoolGen
    for id in pairs(self.activityPool) do
        if self.activityPoolSeen[id] ~= gen then
            self.activityPool[id] = nil
            self.activityPoolSeen[id] = nil
        end
    end

    -- 走到这里就是锁外收全了一轮（锁里那轮在上面整轮跳过、记了skippedFullList）：销掉，之后的锁解除不凭空再搜。
    self.skippedFullList = nil

    self:SendMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED', self:GetActivityCount())
    self:SendMessage('MEETINGSTONE_ACTIVITIES_RESULT_RECEIVED', event == 'LFG_LIST_SEARCH_FAILED', reason)
end

function LfgService:LFG_LIST_SEARCH_RESULT_UPDATED_BUCKET(results)
    -- 大秘境和聊天锁里单条更新读到的也是残缺数据（队长名变nil），整轮都冻了，单条也别动；但要记下来，解除时补读。
    -- 这个分桶也接申请状态变化（被拒、受邀、超时），丢了的话期间没搜过就没有整轮重建兜着，行上一直停在旧状态。
    if Restriction:IsRestricted() or Restriction:IsDataLocked() then
        local locked = self.lockedUpdates
        for id in pairs(results) do
            locked[id] = true
        end
        return
    end
    -- 搜索进行中先记下不处理：结果收完会整轮重建，到时作废；搜索被放弃时没有重建，由AbortSearch补刷。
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
            -- 进了大秘境、聊天锁开了（首领战）就停手，没处理的挪去锁里那份，解除后补读（见OnDataLockReleased）。
            if Restriction:IsRestricted() or Restriction:IsDataLocked() then
                local locked = self.lockedUpdates
                for id in pairs(self.pendingUpdates) do
                    locked[id] = true
                end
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
                -- 这一批处理完才通知列表刷新。
                self:NotifyListUpdated()
            end
        end)
    end
    if not frame:IsShown() then
        frame:Show()
    end
end

-- 聊天锁解除（Restriction只在大秘境没冻着时发）、大秘境结束：锁里攒下的单条更新按现在的数据补读一遍。
-- 搜索在途就并进在途那份，结果到了整轮重建会作废它们，被放弃时AbortSearch补刷。
function LfgService:OnDataLockReleased()
    local locked = self.lockedUpdates
    if next(locked) == nil then
        return
    end
    local target = self.inSearch and self.deferredUpdates or self.pendingUpdates
    for id in pairs(locked) do
        target[id] = true
    end
    table.wipe(locked)
    if not self.inSearch then
        self:StartUpdateDrain()
    end
end

-- 一批单条更新处理完：列表版本号从上次通知后变过才通知面板刷新（面板拿版本号当令牌，没变的通知只会白排一个定时器）。
-- 没变、但压着看不见的变化超过HIDDEN_CHANGE_MAX_DELAY秒了，涨一次版本号照样通知，整屏重画一次把它们带上。
-- 整屏刷新会把可见行全部重画、所有队伍重跑过滤，所以通知一发出去，之前压着的就都跟上了。
function LfgService:NotifyListUpdated()
    local version = self:GetListVersion()
    if version == self.notifiedVersion then
        local since = self.hiddenChangeSince
        if not since or GetTime() - since < HIDDEN_CHANGE_MAX_DELAY then
            self.perf.held = self.perf.held + 1
            return
        end
        self.perf.flush = self.perf.flush + 1
        self:BumpListVersion()
        version = self:GetListVersion()
    end
    self.notifiedVersion = version
    self.hiddenChangeSince = nil
    self.perf.notify = self.perf.notify + 1
    -- 安全门：每ROSTER_SAFETY_INTERVAL秒让这段时间里来过更新、成员构成却没变的队伍成员缓存失效一次，
    -- 同职业同职责换人最多陈旧这么久。别全量抬：全部队伍一起作废，下一次刷新要把每支队伍的成员重读一遍。
    local now = GetTime()
    if now - self.rosterSafetyAt >= ROSTER_SAFETY_INTERVAL then
        local suspects = self.rosterSuspects
        for activity in pairs(suspects) do
            activity:BumpRosterVersion()
        end
        table.wipe(suspects)
        self.rosterSafetyAt = now
        self.perf.rosterSafety = self.perf.rosterSafety + 1
    end
    self:SendMessage('MEETINGSTONE_ACTIVITIES_RESULT_UPDATED')
end

-- 性能计数：看得见/只隐藏/删除/跳过，以及通知发/压/超时发。
function LfgService:GetUpdateStats()
    local p = self.perf
    return p.shown, p.hidden, p.removed, p.skip, p.notify, p.held, p.flush, p.rosterBump, p.rosterSkip, p.rosterSafety
end

function LfgService:ResetUpdateStats()
    local p = self.perf
    p.shown, p.hidden, p.removed, p.skip = 0, 0, 0, 0
    p.notify, p.held, p.flush = 0, 0, 0
    p.rosterBump, p.rosterSkip, p.rosterSafety = 0, 0, 0
end

-- 拦截事件是当场派发的（暴雪接口文档标了SynchronousEvent），调C_LFGList.Search的那一下里收到，就是这次被拦了。
-- 被拦报告里C_接口的函数名是UNKNOWN()，按名字认不出来，只靠“正在调”这个标记。
function LfgService:OnActionBlocked()
    if self.callingSearch then
        self.searchBlocked = true
    end
end

-- advancedFilter、activityIDsFilter是C_LFGList.Search的第6、第7个参数，由面板层按设置拼好传进来（这里不碰界面和存档），nil就是不传。
-- 接口当场把表拷走，不用在这留引用。
-- 返回这次有没有真发出去。C_LFGList.Search只能在玩家点击/按键（硬件事件）里调，在事件回调、定时器里调会被客户端拦下：
-- 什么都不搜、没有结果事件，还记一条“插件导致界面行为失效”。被拦时返回false，调用方别再等结果。
function LfgService:Search(categoryId, baseFilter, activityId, advancedFilter, activityIDsFilter)
    local shownActivityId = self.activityId
    self.activityId = activityId
    local filterVal = 0
    if categoryId == 2 then
        filterVal = 1
    end

    local languages = C_LFGList.GetLanguageSearchFilter();
    self.searchBlocked = nil
    self.callingSearch = true
    if advancedFilter or activityIDsFilter then
        C_LFGList.Search(categoryId, filterVal, baseFilter, languages, nil, advancedFilter, activityIDsFilter)
    else
        C_LFGList.Search(categoryId, filterVal, baseFilter, languages)
    end
    self.callingSearch = nil
    if self.searchBlocked then
        self.searchBlocked = nil
        -- 列表里还是上一次搜到的那批：按哪个活动挡新队伍（_CacheActivity）也得还是上一次的，不然之后的单条更新按没发出去的这次挡。
        self.activityId = shownActivityId
        -- 钩子已经当成搜出去了（在途、记脏）。没发出去就等不到结果，在途撤掉；脏留着，下次打开面板照样重搜。
        self:AbortSearch()
        return false
    end
    self.dirty = false
    return true
end

function LfgService:IsDirty()
    return self.dirty
end

-- 发出去的搜索还没收到结果（C_LFGList.Search的钩子置上，结果/失败事件、受限跳过、超时放弃清掉）。
function LfgService:IsSearching()
    return self.inSearch == true
end

-- 别处已经发出去的那次搜索（任务追踪栏找组，暴雪发的，见QuestFindGroup.lua），浏览页认成自己的：
-- 按浏览页算出的activityId记下（搜索框是任务名时为nil，不按具体活动挡），也跟自己搜一样不算脏。
-- 不记的话还留着上一次自己搜的那个活动，任务队伍会被_CacheActivity整片挡在列表外。
function LfgService:AdoptSearch(activityId)
    self.activityId = activityId
    self.dirty = false
end

-- 列表内容的版本号，任何会让列表变样的事都加1；面板拿它当变化令牌。屏蔽名单、过滤条件这类外部变更不进版本号，
-- 面板层直接调列表的Refresh()。列表刷新不是定时轮询：一批单条更新处理完（NotifyListUpdated）才通知面板，
-- 面板等0.15秒再刷，所以“只变了年龄”这种列表看不见的更新别涨它，不然每条都是一次整屏重画。
function LfgService:BumpListVersion()
    self.listVersion = (self.listVersion or 0) + 1
end

function LfgService:GetListVersion()
    return self.listVersion or 0
end

-- 受限环境（副本、战斗）里成员信息是secret，不能当表键、比较、拼接，用到就报错。
-- 这里是成员信息的唯一出口，在这清成nil，上层按读不到处理。第6个返回值是名字，粉丝判定用。
-- 第7个是逃跑者标记（暴雪叫“钥石逃亡者”，提示框画图标）：只给true或nil，读不到就当不是。
-- 调用方都按位置取，往后加不影响只取前几个的。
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
	-- 第5个也得清，漏一个下游一判真假就报错。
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

-- 队长的职业（英文职业名），读不到给nil。12.1.5有专门读队长那份的GetSearchResultLeaderInfo，一次调用；
-- 没有这个接口的客户端按isLeader找那一条，碰到读不到的成员就停（受限场景整张表都是secret，别白扫一遍）。
-- isLeader得先判secret再判真假，对secret判真假本身就报错。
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