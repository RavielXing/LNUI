BuildEnv(...)

Activity = Addon:NewClass('Activity', BaseActivity)

-- 对象常驻多大主要看身上有几个键：Lua 5.1的散列部分按2的幂分配，超过32个键就翻到64槽（多1.3KB左右）。
-- 所以能从别的字段算出来的不在这里另存一份：活动定义那几项（分类、group、人数上限、显示方式、是不是大秘境）
-- 只留活动定义表的引用（activityInfo），队长短名、置顶档、类型排序键都现算。加字段前先想想能不能算出来。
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
    -- 挂牌要求的大秘境分数（搜索结果的requiredDungeonScore）。跟CurrentActivity里同一个字段同名。
    'MythicPlusRating',
    'LeaderFactionGroup',
    'GeneralPlaystyle',
    -- 搜索结果的isWarMode、autoAccept：战争模式队伍、即时加入（暴雪提示框叫“自动接受”，申请了直接进组）。只用来标记，不参与过滤。
    'IsWarMode',
    'IsAutoAccept',
    -- 暴雪把被举报队伍的标题/说明标成隐藏（info.censored）；只在隐藏时写true，平时nil不占键。
    'TitleHidden',
}

-- 击杀记录（killedBosses、killedBossesKnown）只有团本（分类3）才记，见Update末尾。
function Activity:Constructor(id)
    self:SetID(id)
end

-- 标题/说明被暴雪隐藏（被举报的队伍）。
function Activity:IsTitleHidden()
    return self:GetTitleHidden() == true
end

-- 活动定义那几项都从Update记下的那张定义表（GetActivityInfo的缓存表）读，跟对象上缓存的定义值一致：
-- 定义表是按活动ID取的，活动ID只在Update里变，变的时候这张表跟着换；API.lua那份缓存被清了，对象手里这张也还在。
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

-- 定义表里的人数上限读成0的按40算。
function Activity:GetMaxMembers()
    local info = self.activityInfo
    if not info then
        return nil
    end
    local maxMembers = info.maxNumPlayers
    return maxMembers > 0 and maxMembers or 40
end

-- 队长名去掉服务器那段，没有服务器就是原名。
function Activity:GetLeaderShort()
    local leader = self:GetLeader()
    if leader then
        return leader:match('^(.+)%-') or leader
    end
end

-- 搜索结果只要标题和说明。等级上下限只有当前挂牌（CurrentActivity）存活动档时用，这里清成nil（不占键），
-- 对象从池里复用时也不会把上一支队伍的值带下去。
function Activity:UpdateCustomData(comment, title)
    self:SetSummary(title)
    self:SetComment(comment)
    self:SetMinLevel(nil)
    self:SetMaxLevel(nil)
end

function Activity:GetRevision()
    return self.revision
end

-- 队伍成员的版本号：单条更新时只在队长或职责/职业构成变了才加1（见Update末尾），整轮搜索读到了就加1（LfgService._CacheActivity），
-- 另外LfgService在整轮搜索和定时安全门时给嫌疑队加一次（间隔见ROSTER_SAFETY_INTERVAL），同职业同职责换人最多晚这么久。
-- 别拿revision当成员缓存键：它只管列表字段（不含成员），同职业同职责换人revision不动，成员缓存就钉在走掉的人上。
function Activity:GetRosterVersion()
    return self.rosterVersion or 0
end

-- 成员缓存作废。Update里构成变了时用；LfgService在整轮搜索读到复用的对象时、安全门到点时给嫌疑队抬一次。
function Activity:BumpRosterVersion()
    self.rosterVersion = (self.rosterVersion or 0) + 1
end

-- 成员构成只在队伍变化时才变，列表却每重绘一次都要问一次暴雪（每次还新建一张表）。
-- 计数表每次刷成功都在Update里换成新读的（见Update末尾），刷成功过的对象手里那张就是当前的，不用另记版本号。
-- 还没刷成功过的对象（不会进列表）才现读。
function Activity:GetMemberCounts()
    if self.rosterVersion == nil then
        return C_LFGList.GetSearchResultMemberCounts(self:GetID())
    end
    return self.memberCounts
end

-- 过滤器和成员列共用FanList那份成员缓存，这一层别再存一份：FanList.GetMembers读不全（受限场景里一排false）
-- 的结果不留档，这里存了会按rosterVersion钉死，离开受限后过滤器和成员列还一直拿着残缺的那份。
-- 从Addon.FanList取，别写裸FanList：FanList.lua不调BuildEnv，跑在_G里，命名空间里没有FanList这个名字。
-- FanList.lua在Cache之后才加载，所以只能用到时再取。GetMembers读不到时是nil，给个空表，别让调用方拿到nil。
function Activity:GetMemberRoles()
    return Addon.FanList.GetMembers(self) or {}
end

-- 客户端顶替队伍名/说明的占位串（普通字符串，不是secret，issecretvalue拦不住），本地化下也拿全局串比：
--   UNKNOWNOBJECT：读不到时客户端塞的（zhCN是“未知目标”，enUS是“Unknown”）；
--   CENSORED_LFG_GROUP_NAME：暴雪自己界面给被举报队伍显示的那句（zhCN是“被标记的队伍”）。
local PLACEHOLDER_UNKNOWN = rawget(_G, 'UNKNOWNOBJECT')
local PLACEHOLDER_CENSORED = rawget(_G, 'CENSORED_LFG_GROUP_NAME')

local function IsPlaceholder(text)
    return text ~= nil and (text == PLACEHOLDER_UNKNOWN or text == PLACEHOLDER_CENSORED)
end

-- 战争模式标记（“活动类型”列的剑图标、提示框那行）只在任务（1）和自定义（6）里出：做任务要看相位；
-- PvP各分类本来就是打人的，地下堡/地下城/团本不分战争模式相位，挂了只是占地方。
-- 两处都走这一个判断，别只改一处。分类读不到就不挂。
local WAR_MODE_MARK_CATEGORY = { [1] = true, [6] = true }

function Activity:ShowsWarMode()
    return self:IsWarMode() == true and WAR_MODE_MARK_CATEGORY[self:GetCategoryID()] == true
end

-- 队长职业（给队长名字上色，浏览列表和提示框共用）。读队长本人那份，别拿成员表第1位当队长：第1位不一定是队长，
-- 队伍一变动第1位换人，颜色就跟着在两个职业之间跳。
-- 按队长名字缓存：同一个名字就是同一个角色，职业不会变，名字没换就不再问暴雪。别按rosterVersion，它每次刷新都换号，
-- 等于每轮每行重读一次，碰上读不到的那一刻颜色还会掉成白色。
-- 换了队长先清掉旧值（那是上一个人的颜色），读到才记；读不到（受限场景）下次再读。名字读不到时这一格不出字，旧值留着不碍事。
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

-- 队长名按职业上色（浏览列表的tooltip用）。
function Activity:GetLeaderText()
    return GetClassColoredText(self:GetLeaderClass(), self:GetLeader())
end

-- 队里有没有逃跑者（浏览页“特殊”列每轮每个可见行都问）。成员走FanList那份缓存，结果再按rosterVersion记一份，别每轮扫一遍整队。
-- 成员读不全（受限场景里有false）时不记，跟FanList.GetMembers一样：残缺的结果钉住了，离开受限也翻不过来。读不到的成员不算逃跑者。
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

-- 好友名单变了以后重新确认一次"队里有好友"。只单向更新：队长在名单里就置true，否则不动原值。
-- 这个字段本来来自暴雪给的队里好友数（Update里那三个计数），按队长在不在名单里反写的话，
-- 队里有好友但队长不是好友的队伍会被频繁的好友、公会事件集体刷成没好友，标题的蓝色就没了。
function Activity:RefreshFriendFlag(nameCache)
    if not nameCache then
        return
    end
    local leader = self:GetLeader()
    if not leader then
        return
    end
    -- 键规范跟FriendCache的三段名表一致，整名走NormalizePlayerName，别截掉服务器再查，不然跨服好友和跨服公会成员查不到。
    local full = NormalizePlayerName(leader)
    if full and nameCache[full] and not self:IsAnyFriend() then
        self:SetIsAnyFriend(true)
        -- 状态图标按revision缓存，不涨就还是“没有好友”那份。
        self.revision = (self.revision or 0) + 1
    end
end

-- 申请算不算结束：暴雪那张结束表（LFGListUtil_IsStatusInactive）再加满员被拒、撤牌被拒。
-- 只管“结束”（不再置顶、不再豁免屏蔽名单和隐藏已拒绝），不管“被拒”：被拒只认队长拒绝（GroupFilter.IsDeclinedHidden），
-- 这两种不算。受邀（invited）不在里面，仍算进行中。
-- 别在过滤器、排序里另写一份：置顶和例外读的都是IsApplicationFinished这一个字段，两份判据一分叉就对不上。
-- 进来之前secret已经清掉了（appStatus清成'none'、pendingStatus清成nil），这里不再判。
local function IsApplicationFinishedStatus(status)
    return status == 'declined_full' or status == 'declined_delisted' or LFGListUtil_IsStatusInactive(status)
end

-- Update返回三态，调用方（LfgService）只按真假看：true是刷成功了；UNSET是这次读不到（字段是secret或暴雪那一瞬查不到），
-- 保持原样；false是队伍真没了（不在结果里、满员、下架），调用方会删掉它。
-- 读不到必须给真值，跟真没了混在一起的话，一进受限场景整屏队伍就被清掉。
-- 第二个返回值（true/UNSET时才有）：列表看得见的东西这次变没变（revision涨了、成员构成变了、团本击杀变了）。
-- 只给LfgService判要不要涨列表版本号；只取第一个返回值的调用方不受影响。
local UNSET = setmetatable({}, { __tostring = function() return '<UNSET>' end })

-- Update这一趟里有没有字段真变了。Update不会重入（中途调的UpdateCustomData、UpdateSortValue都不回到这里），
-- 所以用一个文件级变量就够，省得每次Update现做三个闭包。
-- 真变了才计revision：排序键、状态图标缓存靠它判断要不要重算，LfgService靠它判要不要整屏刷新。
-- 年龄不算：列表没有年龄列，排序、图标都不用它，而年龄每次读都在涨，算进来revision就每次都涨（见Update里SetAge那行）。
-- 列表上显示的、排序和过滤用的字段（评分、人数、标题、说明……）变了一定要算。
local changed = false

local function put(old, new)
    if old == new then return old end
    changed = true
    return new
end

local function bump(self)
    if changed then
        self.revision = (self.revision or 0) + 1
        -- 早退路径到不了函数末尾那次重算，排序键在这里作废（置顶档是现算的，见GetSortPin）。
        self._baseSortValue = nil
    end
end

-- 队长的副本评分表是暴雪每次现建的，按引用比每次都算“变了”；提示框只读这三个字段，按值比。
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

-- 两张成员计数表（GetSearchResultMemberCounts）一样不一样。表里有classesByRole这种嵌套表，
-- 暴雪每次现建，按引用比会永远算“变了”；逐层按值比。不建表、不拼串。
-- 表或值是secret、或者有一边没有，就当不一样（宁可多刷一次）。
local function SameCounts(old, new)
    if issecrettable(old) or issecrettable(new) or issecretvalue(old) or issecretvalue(new) then
        return false
    end
    if old == new then
        return true
    end
    if type(old) ~= 'table' or type(new) ~= 'table' then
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
    -- 没有剩余时长（没申请）就不记到期时间：唯一的读者（申请状态格的倒计时）只在到期时间晚于现在时才用它，
    -- 记成“现在”跟不记一样，没申请的队伍省一个键。
    self:SetApplicationExpiration(appDuration > 0 and GetTime() + appDuration or nil)
end

function Activity:Update()
    local id = self:GetID()

    -- 申请状态跟搜索结果分开读：队伍可能已经不在当前搜索结果里（跨活动、撤下、读不到），
    -- 但取消/被拒/受邀这些状态还得跟上——冻结条和置顶只认“正在申请”，不跟上就会一直钉着。
    local _, appStatus, pendingStatus, appDuration = C_LFGList.GetApplicationInfo(id)
    local appSecret = issecretvalue(appStatus)
    if appSecret then
        -- 读不到就保留已记的状态，别用none覆盖：锁里已申请的队伍仍要置顶、仍要屏蔽豁免。
        appStatus = self:GetApplicationStatus() or 'none'
    elseif appStatus == nil then
        appStatus = 'none'
    end
    -- 等待状态和时长各清各的：申请状态读不到时，等待状态还是能判“申请中”的。
    if issecretvalue(pendingStatus) then pendingStatus = nil end
    if issecretvalue(appDuration) then appDuration = 0 end

    changed = false
    -- 本来就没申请、这次也没申请：对象一个字段都不动（拿不到搜索结果时尤其要守住这条）。
    local hadApplication = self:IsApplication()

    local info = C_LFGList.GetSearchResultInfo(id)
    if not info or issecretvalue(info) then
        -- 队伍不在这次搜索结果里，但之前申请过、或这次读到了新状态：冻结条要放手/继续钉，先把申请状态落下来。
        if not appSecret and (hadApplication or appStatus ~= 'none' or pendingStatus) then
            applyApplication(self, appStatus, pendingStatus, appDuration)
        end
        bump(self)
        return UNSET, changed
    end
    -- activityIDs是表，得用issecrettable判（元素也可能是secret），拿不到就跳过这次刷新。
    local activityIDs = info.activityIDs
    if type(activityIDs) ~= 'table' or issecrettable(activityIDs) or issecretvalue(activityIDs[1]) then
        bump(self)
        return UNSET, changed
    end
    local activityId = activityIDs[1]
    local title = info.name
    local comment = info.comment
    -- 标题被暴雪隐藏：只记“藏没藏”，原文不显示。字段可能是secret，读不到就保持上次的值。
    local censored = info.censored
    local censoredSecret = issecretvalue(censored)
    if censoredSecret then
        censored = self:IsTitleHidden()
    else
        censored = censored == true
    end
    local voiceChat = info.voiceChat
    local voiceMode = info.voiceMode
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
    -- 当前副本评分子表跟别的字段一样在出口清洗：表或mapScore、finishedSuccess、bestRunLevel里有secret，
    -- 或者mapScore不是数字，整张当读不到（nil），提示框走“无信息”那行。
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

	-- 队长PvP评分子表照上面那张一样清洗：表或第1项是secret（首领战/PvP对局里会）就当读不到，评分留0。
	-- 直接取下标会报错，这一轮后面的队伍都收不进来。rating本身是secret的，下面跟别的字段一起清。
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

    -- 受限场景里这些字段都可能是secret，拿去比较或当表键都会报错。
    -- 读不到就按类型清掉：文本清成nil，计数和评分清成0，布尔清成false。跟Applicant:Constructor一样。
    if issecretvalue(title) then title = nil end
    if issecretvalue(comment) then comment = nil end
    -- 锁里（首领战、PvP对局）客户端把读不到的标题和说明换成占位串，censored自己也变secret，认不出真假。
    -- 这一轮不覆盖，保留上次的真名：整列变成占位串比留旧名更容易误导，锁解除后下一轮会刷成真名。
    if censoredSecret then
        title, comment = self:GetSummary(), self:GetComment()
    elseif IsPlaceholder(title) then
        -- censored读得到、名字却是占位串（首领战刚结束、地图还限制通讯时见过）：有旧名留旧名。
        -- 没有旧名时：暴雪的“被标记”那句按已隐藏显示；“未知目标”照原样留着——enUS是“Unknown”，可能真有队伍叫这个，别标成被举报。
        local oldTitle = self:GetSummary()
        if oldTitle ~= nil then
            title = oldTitle
            if IsPlaceholder(comment) then
                comment = self:GetComment()
            end
        elseif title == PLACEHOLDER_CENSORED then
            title = nil
            if IsPlaceholder(comment) then
                comment = nil
            end
            censored = true
        end
    end
    if issecretvalue(voiceChat) then voiceChat = nil end
    if issecretvalue(voiceMode) then voiceMode = nil end
    if issecretvalue(iLvl) then iLvl = 0 end
    if issecretvalue(honorLevel) then honorLevel = 0 end
    if issecretvalue(age) then age = 0 end
    if issecretvalue(numBNetFriends) then numBNetFriends = 0 end
    if issecretvalue(numCharFriends) then numCharFriends = 0 end
    if issecretvalue(numGuildMates) then numGuildMates = 0 end
    if issecretvalue(isDelisted) then isDelisted = false end
    if issecretvalue(leader) then leader = nil end
    -- 人数读不到记0，但不拿它判满员（下面membersKnown）：不限人数的活动maxNumPlayers也是0，0 == 0会被当满员删掉。
    local membersKnown = not issecretvalue(numMembers)
    if not membersKnown then numMembers = 0 end
    if issecretvalue(leaderOverallDungeonScore) then leaderOverallDungeonScore = 0 end
    if issecretvalue(leaderPvpRating) then leaderPvpRating = 0 end
    if issecretvalue(requiredPvpRating) then requiredPvpRating = 0 end
    if issecretvalue(requiredDungeonScore) or type(requiredDungeonScore) ~= 'number' then requiredDungeonScore = 0 end
    if issecretvalue(leaderFactionGroup) then leaderFactionGroup = nil end
    if issecretvalue(generalPlaystyle) then generalPlaystyle = 0 end
    if issecretvalue(isWarMode) then isWarMode = false end
    if issecretvalue(autoAccept) then autoAccept = false end
    -- 队伍的GUID只给“被拒按队伍记”用（GroupFilter.IsDeclinedHidden）。同一条结果它不会变，读不到就留着上次的。
    if not issecretvalue(partyGUID) and type(partyGUID) == 'string' and partyGUID ~= '' then
        self.partyGUID = partyGUID
    end
    -- hasSelf：这支队里有没有自己（暴雪给的）。只拿来记/纠正自己队伍的GUID（LfgService:IsOwnParty），不存进对象：
    -- 受限里它可能是secret，存了就是一份会过时的旧值。读到true记下这条的GUID；读到false而GUID是学来的那份，那份过时了。
    local hasSelf = info.hasSelf
    if not issecretvalue(hasSelf) and self.partyGUID then
        if hasSelf == true then
            LfgService:LearnOwnParty(self.partyGUID)
        elseif hasSelf == false then
            LfgService:ForgetOwnParty(self.partyGUID)
        end
    end

    if not activityId then
        bump(self)
        return false
    end
    if iLvl and iLvl < 0 then
        iLvl = 0
    end

	local activityInfo = GetActivityInfo(activityId);
	-- 拿不到活动定义表就跳过这一条：下面要读它好几个字段，报错的话上层那轮循环里这条往后全收不进来。
	if not activityInfo then
		bump(self)
		return UNSET, changed
	end
	local category = activityInfo.categoryID;
	local group = activityInfo.groupFinderActivityGroupID;
	local maxMembers = activityInfo.maxNumPlayers;
	local displayType = activityInfo.displayType;
	local isMythicPlusActivity = activityInfo.isMythicPlusActivity;

    if (membersKnown and maxMembers == numMembers) or isDelisted then
        bump(self)
        return false
    end
    -- 走到这里说明搜索结果读得到：申请状态照旧落一次（没申请就记none，提示字和状态图标都靠它）。
    -- appStatus是secret时上面已经换成已记的状态，这里不会把它清掉。
    applyApplication(self, appStatus, pendingStatus, appDuration)

    local leaderShort
    if leader then
        leaderShort = leader:match('^(.+)%-') or leader
    end

    local hasFriendInGroup = numBNetFriends > 0 or numCharFriends > 0 or numGuildMates > 0
    -- 队员好友数为0时（常见于好友当队长），兜底查队长自己。
    if not hasFriendInGroup and leader then
        hasFriendInGroup = IsFriendOfLeader(leader)
    end

    -- 队长短名和活动定义那几项不存（见文件头），变没变照旧算进revision：先拿旧值比，再换队长名和定义表。
    put(self:GetLeaderShort(), leaderShort)
    put(self:GetGroupID(), group)
    put(self:GetMaxMembers(), maxMembers > 0 and maxMembers or 40)
    put(self:GetDisplayType(), displayType)
    put(self:IsMythicPlusActivity(), isMythicPlusActivity)
    put(self:GetCategoryID(), category)
    -- 标题、说明在下面UpdateCustomData里换，先拿旧值比（列表“活动标题”“说明”两列、关键字过滤都读它们）。
    if self:GetSummary() ~= title or self:GetComment() ~= comment then
        changed = true
    end
    self.activityInfo = activityInfo
    self:SetActivityID(put(self:GetActivityID(), activityId))
    self:SetVoiceChat(put(self:GetVoiceChat(), voiceChat ~= '' and voiceChat or nil))
    self:SetVoiceMode(put(self:GetVoiceMode(), voiceMode))
    self:SetItemLevel(put(self:GetItemLevel(), iLvl))
    self:SetHonorLevel(put(self:GetHonorLevel(), honorLevel or 0))
    -- 年龄只记不比：每次读都在涨，比了revision就每次都涨，列表也就每条单条更新都整屏重画（见Update前changed那段）。
    self:SetAge(age)
    self:SetIsDelisted(put(self:IsDelisted(), isDelisted))
    local oldLeader = self:GetLeader()
    self:SetLeader(put(oldLeader, leader))
    self:SetNumMembers(put(self:GetNumMembers(), numMembers))
    self:SetIsAnyFriend(put(self:IsAnyFriend(), hasFriendInGroup))

    self:SetLeaderScore(put(self:GetLeaderScore(), leaderOverallDungeonScore or 0))
    -- 评分表按内容比：C每次给新表，按引用比会让每条单条更新都算可见变化。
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
        -- 排序键和状态图标缓存靠它判断要不要重算。
        self.revision = (self.revision or 0) + 1
    end
    local shown = changed

    -- 成员版本号只在队长或职责/职业构成变了时换。年龄变化也换的话，过滤器每轮都把整队成员重读一次。
    -- 计数表每次都换成新读的，GetMemberCounts直接给这张。
    -- 同职业同职责换人构成不变，这里不换号；靠LfgService的定时安全门和整轮搜索兜底。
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

    -- 击杀记录只给团本面板的BOSS过滤读（GroupFilter.BossPasses，浏览页只在分类3调），别的分类不读暴雪、不占键。
    if category == 3 then
        local killedBosses = self.killedBosses
        -- 击杀数只会涨（同一个CD里），比个数就知道BOSS过滤的输入变没变。
        local oldKilled, oldKnown = 0, self.killedBossesKnown
        if killedBosses then
            for _ in pairs(killedBosses) do oldKilled = oldKilled + 1 end
            wipe(killedBosses)
        else
            killedBosses = {}
            self.killedBosses = killedBosses
        end
        self.killedBossesKnown = false
        -- 读不到和“一个都没击杀”要分开：没记录（nil）就是没击杀；只有返回的东西不是表/元素secret才算没读到。
        -- 表本身可能被标成secret（12.1搜索数据），但元素是能读的普通名字，照旧收；只有元素secret/非字符串才当没读到。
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

-- 浏览列表的置顶档（FoehnUI列表Model.lua的ReadPin来取）：正在申请的是0，钉在最上面一块，不管按哪列排、升序降序；
-- 其余都是1。就是状态档0那一批（见StatusSortValue），现算，不另存、不另读暴雪。
function Activity:GetSortPin()
    return self:IsApplication() and not self:IsApplicationFinished() and 0 or 1
end

-- 排序键的“活动类型”段，跟着活动ID和group走（两样都只在Update里变）。只在排序键作废时才算，不另存。
function Activity:GetTypeSortValue()
    return format('%04x%04x',
        0xFFFF - (ACTIVITY_ORDER.A[self:GetActivityID()] or ACTIVITY_ORDER.G[self:GetGroupID()] or 0),
        self:GetActivityID()
    )
end

-- 状态档：好友队伍（过完过滤的）是6档，排在普通队伍（7）前面；已申请的照旧在最前。好友判在自己/在队里前面，
-- 自己开的或在队里的队伍里有好友，也落在6档。置顶档0就是这里的0档（正在申请）。
function Activity:StatusSortValue()
    return self:IsApplication() and (
           self:IsApplicationFinished() and 1 or 0) or
           self:IsDelisted() and 9 or
           self:IsAnyFriend() and 6 or
           self:IsSelf() and 2 or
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

-- 12.1.5的接口文档：UnitIsUnit标了SecretWhenUnitComparisonRestricted、UnitInRaid标了SecretWhenUnitIdentityRestricted，
-- 在插件受限地图上返回值可能是secret，对secret判真假会报错（排序、过滤、图标都拿这两个判真假）。
-- 两个判断都先按队长名判（跟以前一样）；名字读不到（受限里leaderName是secret，Update清成nil）或者判出来是secret，
-- 才退到按partyGUID认（LfgService:IsOwnParty，GUID官方标NeverSecret，唯一到那一支队，同活动的别的队对不上）。
-- 按名字判出“是”的那条顺手把它的GUID记成自己队伍的（LearnOwnParty），进了受限以后靠它认。
-- 正常场景名字和两个Unit接口都读得到，走不到后半段，结果跟以前一样。
local function Known(value)
    if issecretvalue(value) then
        return false
    end
    return value
end

-- 自己的队伍（自己开的、或自己在别人队里）：按GUID认。
local function IsOwnPartyListing(self)
    return LfgService:IsOwnParty(self.partyGUID)
end

function Activity:IsInActivity()
    if not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        return false
    end
    local leader = self:GetLeader()
    if leader then
        local inRaid, inParty = UnitInRaid(leader), UnitInParty(leader)
        local raidSecret, partySecret = issecretvalue(inRaid), issecretvalue(inParty)
        if (not raidSecret and inRaid) or (not partySecret and inParty) then
            LfgService:LearnOwnParty(self.partyGUID)
            return true
        end
        if not raidSecret and not partySecret then
            return false
        end
    end
    return IsOwnPartyListing(self)
end

-- 自己开的：按GUID认出是自己的队伍以后，还得是自己当队长（没组队的单人挂牌也算）。
-- UnitIsGroupLeader标了SecretWhenUnitIdentityRestricted，按定义只有非玩家控制、又不在队里的单位才secret，'player'不会；照样过一遍Known。
function Activity:IsSelf()
    local leader = self:GetLeader()
    if leader then
        local isSelf = UnitIsUnit(leader, 'player')
        if not issecretvalue(isSelf) then
            if isSelf then
                LfgService:LearnOwnParty(self.partyGUID)
            end
            return isSelf
        end
    end
    return IsOwnPartyListing(self)
        and (not IsInGroup(LE_PARTY_CATEGORY_HOME) or Known(UnitIsGroupLeader('player')))
        and true or false
end

-- 高级过滤那几项。Boss击杀数在团队副本面板（GroupFilter.BossPasses），队长大秘境评分在大秘境面板。
-- （GroupFilter.ScorePasses），这两项别再加回来：老存档每个分类下都可能还存着BossKilled、LeaderScore，
-- 加回来就成了没有控件的隐形过滤。RequiredScore是挂牌要求分，不是队长分，跟LeaderScore不是一回事。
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

-- 挂牌要求的分数：PvP活动是PvP评分要求，其它是大秘境分数要求。PvP的判据跟“分数”列一样用IsArenaActivity，
-- 同一条队伍“要求”列、“分数”列、通用过滤“要求分数”三处不会一个当PvP一个当大秘境。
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
    -- 挂牌要求的评分存在PvpRating（小写vp，Update里写）；大写PvPRating是BaseActivity的字段，
    -- 搜索结果那条路固定写0，比它的话永远够，分数列恒绿。
    return pvpRating >= (required or 0)
end

-- 自己的大秘境总分够不够挂牌要求，跟创建页分数框上限取同一个数。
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

-- “保留过期队伍”开着时，过期/下架/满员的队伍不从列表里拿掉，标成过期留在原位（LfgService:ExpireActivity），
-- 字段停在最后一次读到的样子，直到下一次整轮搜索。只在过期时写true，平时不占键。
function Activity:IsExpired()
    return self.expired == true
end

-- 改版本号：提示框、状态图标缓存都按它判要不要重画。排序键不作废，过期行留在原来的位置。
function Activity:SetExpired()
    self.expired = true
    self.revision = (self.revision or 0) + 1
end

function Activity:IsUnusable()
    if self.expired then
        return true
    end
    local delisted, finished = self:IsDelisted(), self:IsApplicationFinished()
    if issecretvalue(delisted) then delisted = false end
    if issecretvalue(finished) then finished = false end
    return delisted or finished
end

-- 只有团本记了击杀记录（见Update末尾），别的分类一律当没击杀。
function Activity:IsBossKilled(name)
    local killedBosses = self.killedBosses
    return killedBosses and killedBosses[name]
end
