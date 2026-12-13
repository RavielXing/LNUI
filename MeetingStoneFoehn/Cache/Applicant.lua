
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

-- 逃跑者标记只在挂的是地下城（categoryID 2，含大秘境/普通/英雄）时显示，团本、PvP、地下堡、野外都不标。
-- 分类按申请人记着的活动编号现查；挂牌期间整张列表是同一个编号，上一次查到的留一份，别每画一行建一张活动表。
-- 读不到（没编号、secret、接口没给）就当不是地下城，不标，别误标；没读到的不留，下次再查。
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
    -- 重读过一次就算变了，面板靠它判断这行要不要重画。
    self.revision = (self.revision or 0) + 1

    -- 面板已经为这个申请人读过就直接用（多人申请的每个成员位都会走到这里）。
    info = info or C_LFGList.GetApplicantInfo(id)
    local status = info.applicationStatus
    local pendingStatus = info.pendingApplicationStatus
    local numMembers = info.numMembers
    local isNew = info.isNew
    local comment = info.comment
    local orderID = info.displayOrderID

    -- 面板判这一行能不能不重读，要拿这几项跟暴雪的新值比，所以原样留一份。
    -- 任何一项是secret就不留（secret不能比较），面板看到hadSecret一律重读。
    local hadSecret = issecretvalue(status) or issecretvalue(pendingStatus) or issecretvalue(numMembers)
        or issecretvalue(isNew) or issecretvalue(orderID) or issecretvalue(comment)
    self.hadSecret = hadSecret
    if not hadSecret then
        self.rawStatus, self.rawPending, self.rawNumMembers = status, pendingStatus, numMembers
        self.rawIsNew, self.rawOrderID, self.rawComment = isNew, orderID, comment
    end
	-- 第17个是逃跑者标记（暴雪申请人行那个图标，LFGList.lua的LFGListApplicationViewer_UpdateApplicantMember）。
	local name, class, localizedClass, level, itemLevel, honorLevel, tank, healer, damage, assignedRole, relationship, dungeonScore, pvpItemLevel, factionGroup, raceID, specId, isLeaver = C_LFGList.GetApplicantMemberInfo(id, index)
	local userFactionIndex  = factionGroup
    -- 装等读没读到另记一笔（下面secret会清成0，列表照旧显示0）：申请人过滤只认读到的装等，0不是真装等，
    -- 拿它去比下限会把受限场景里的人全藏掉。0也当没读到：满级角色不会是0。
    local itemLevelKnown = not issecretvalue(itemLevel) and type(itemLevel) == 'number' and itemLevel > 0
    local pvpItemLevelKnown = not issecretvalue(pvpItemLevel) and type(pvpItemLevel) == 'number' and pvpItemLevel > 0

    -- 受限场景里申请信息会是secret，不能当表键、比较、判真假、做算术，下面正好全干了，面板层的判断都在构造之后。
    -- 按档清成默认值：状态清成''（两张表都查不到，跟新申请同一档；清成nil不行，下面还拿它当表键），
    -- 数字清成0（后面有floor和算术），布尔和字符串清成nil（tank and '1'那串走下一个；name要喂给Ambiguate，得在这挡住）。
    if issecretvalue(status) then status = '' end
    if issecretvalue(pendingStatus) then pendingStatus = '' end
    if issecretvalue(numMembers) then numMembers = 0 end
    if issecretvalue(itemLevel) or type(itemLevel) ~= 'number' then itemLevel = 0 end
    if issecretvalue(pvpItemLevel) or type(pvpItemLevel) ~= 'number' then pvpItemLevel = 0 end
    if issecretvalue(tank) then tank = nil end
    if issecretvalue(healer) then healer = nil end
    if issecretvalue(damage) then damage = nil end
    if issecretvalue(assignedRole) then assignedRole = nil end
    if issecretvalue(dungeonScore) then dungeonScore = nil end
    if issecretvalue(name) then name = nil end
    if issecretvalue(isLeaver) then isLeaver = nil end
    -- 等级和荣誉等级出了构造函数才读（申请人tooltip），会拼进string.format('%d')，secret在那一步就报错，也清成0。
    if issecretvalue(level) then level = 0 end
    if issecretvalue(honorLevel) then honorLevel = 0 end

    local msg = DecodeDescriptionData(comment)

	local activityID = activityId
	if not activityID then
		local activeEntryInfo = C_LFGList.GetActiveEntryInfo()
		activityID = activeEntryInfo and activeEntryInfo.activityIDs[1]
	end
    -- PvP活动用PvP装等；和暴雪申请人列表、装等过滤同一口径。
    local usePvPItemLevel = IsUseHonorLevel(activityID) and true or false
    local shownItemLevel = usePvPItemLevel and pvpItemLevel or itemLevel
    local shownItemLevelKnown = usePvPItemLevel and pvpItemLevelKnown or itemLevelKnown
	
	-- 这两个接口的活动ID不能是nil：刚撤下挂牌那一下还有申请人更新，拿不到活动就当没有分数。
	local bestDungeonScoreForEntry = activityID and C_LFGList.GetApplicantDungeonScoreForListing(id, index, activityID);
	local pvpRatingInfo = activityID and C_LFGList.GetApplicantPvpRatingInfoForListing(id, index, activityID);
	
	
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
    self:SetItemLevel(floor(shownItemLevel or 0))
    self.itemLevelKnown = shownItemLevelKnown
    self:SetHonorLevel(honorLevel)
    self:SetIsTank(tank)
    self:SetIsHealer(healer)
    self:SetIsDamage(damage)
    self:SetIsAssignedRole(assignedRole)
    self:SetRelationship(relationship)
    self:SetIsMythicPlusActivity(isMythicPlusActivity)
    -- 读不到的分数也存成0（分数列和排序要拿它比大小），另记一笔读没读到：申请人过滤只认读到的分数，0分和读不到不能混。
    self.dungeonScoreKnown = type(dungeonScore) == 'number'
    self:SetDungeonScore(dungeonScore or 0)
    self:SetBestDungeonScore(bestDungeonScoreForEntry)
    self:SetFactionIndex(userFactionIndex)
    self:SetSpecID(specId)
    -- 只记真假：对象按(id, 成员位)复用，读不到要清掉，不然挂着上一个人的标记。
    self:SetIsLeaver(isLeaver == true)
    -- 这个rating受限场景里也会是secret，确实是数字才写进去：在写入这层判，比让每个读取方各自判可靠。
    -- 读不到就清成nil：对象按(id, 成员位)复用，申请编号还会跨挂牌重复用，不清的话分数列显示上一个人的分。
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

-- 列表名字前的图标、申请人提示框那行都看这个：是逃跑者，且挂的是地下城。
function Applicant:IsLeaverShown()
    return self:IsLeaver() == true and IsDungeonActivity(self:GetActivityID())
end

-- 申请的是不是地下城挂牌（跟上面同一个判断）。申请人过滤“本副本最高限时层数”只在地下城判。
function Applicant:IsDungeonListing()
    return IsDungeonActivity(self:GetActivityID())
end

-- 申请者对象按(id, index)复用，刷新申请者列表时别每次都重建。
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

-- 只看缓存里有没有，不重读数据（没改动过的行直接拿它）。
function Applicant:Peek(id, index)
    return self._Objects[id * 1000 + index]
end

-- 面板收到LFG_LIST_APPLICANT_LIST_UPDATED时，用它判断这个成员位能不能直接用旧对象。
-- 只看暴雪申请人信息里会变的那六项：六项全等、而且上次读全了（没有secret、名字也读到了）才复用。
-- 上次有secret的话原值没存，只能重读，也免得拿secret去比较报错。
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
