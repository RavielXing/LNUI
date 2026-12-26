BuildEnv(...)

-- 浏览页大秘境、团队副本、PVP三个面板上那几行过滤，以及专精过滤和队长评分，配置和判定都在这里，不碰界面。
-- 面板只负责改配置，过滤器（BrowseFilter.lua）调这里判。
GroupFilter = {}

-- 这几组配置存在MEETINGSTONE_UI_DB根上，全账号共用。建表、补默认、复制子表跟ApplicantFilter.GetConfig同一个（Main.lua的GetExtraConfig）。
GroupFilter.DUNGEON = 'DUNGEON_GROUP_FILTER'
GroupFilter.RAID = 'RAID_GROUP_FILTER'
-- 竞技场（分类4）、竞技场练习赛（分类7）、战场（分类8）、评级战场（分类9）共用一组。自定义（分类6）哪怕是PvP也不算，照旧归大秘境面板。
GroupFilter.PVP = 'PVP_GROUP_FILTER'
-- 专精过滤：mode是need或avoid，specs是选中的专精（specID → true），职业圈按它推出来，不另存。
GroupFilter.SPEC = 'SPEC_FILTER'

-- 人数那三行：配置里的字段前缀、成员计数表里的键（GetSearchResultMemberCounts）。没选职责的人在NOROLE里，不算进任何一项。
GroupFilter.ROLES = {
    { key = 'tank', role = 'TANK' },
    { key = 'healer', role = 'HEALER' },
    { key = 'damage', role = 'DAMAGER' },
}

-- 可能带嗜血、英勇这一类效果的职业。只看职业，猎人还得带对宠物，所以只是“可能有”。
GroupFilter.LUST_CLASSES = { 'SHAMAN', 'MAGE', 'HUNTER', 'EVOKER' }
local LUST_CLASS = {}
for _, class in ipairs(GroupFilter.LUST_CLASSES) do
    LUST_CLASS[class] = true
end

-- 过滤器每条结果都要读，补过默认的表记一下，同一张表不再逐个字段过一遍。
local normalized = setmetatable({}, { __mode = 'k' })

function GroupFilter.GetConfig(key)
    local config = MEETINGSTONE_UI_DB[key]
    if normalized[config] then
        return config
    end
    config = GetExtraConfig(key)
    normalized[config] = true
    return config
end

-- 走PVP面板的分类：竞技场4、竞技场练习赛7、战场8、评级战场9（下拉框“PvP”那一栏里的分类，MenuTableAPI的PACKED_CATEGORYS）。
-- 当前客户端的PvP栏没有分类10；自定义6照旧归大秘境面板。
local PVP_CATEGORY = { [4] = true, [7] = true, [8] = true, [9] = true }
-- 其中带评分的只有竞技场、评级战场：暴雪的列表也只在评级活动上显示队长评分（LFGList.lua的isRatedPvpActivity）。
local RATED_PVP_CATEGORY = { [4] = true, [9] = true }

function GroupFilter.IsPvpCategory(categoryId)
    return categoryId ~= nil and PVP_CATEGORY[categoryId] == true
end

-- 队长PVP评分那一格只在这几个分类判，练习赛、战场不判（见PvpScorePasses）。
function GroupFilter.IsRatedPvpCategory(categoryId)
    return categoryId ~= nil and RATED_PVP_CATEGORY[categoryId] == true
end

-- 这个分类归哪组过滤管：地下城归大秘境面板，团队副本归团队副本面板，PvP四个分类（IsPvpCategory）归PVP面板，别的分类没有。
function GroupFilter.ConfigKeyFor(categoryId)
    if categoryId == 2 then
        return GroupFilter.DUNGEON
    elseif categoryId == 3 then
        return GroupFilter.RAID
    elseif GroupFilter.IsPvpCategory(categoryId) then
        return GroupFilter.PVP
    end
end

local NO_TAKEOVER = {}
local ALL_TAKEOVER = { TANK = true, HEALER = true, DAMAGER = true }
local takeoverByMask = {}

-- 赛季面板上开着的人数区间接管同一个职责：返回{ TANK = true, ... }。主面板上“坦克”“治疗”“输出”三个开关
-- 遇到被接管的那项就不参与判定、置灰，同一个量只在一处下结论。别的分类返回空表。
-- PVP面板只要开着一行就三项全接管：PvP那套老判定把坦克和输出并成一个数（CheckPVPJobsFilter），拆不开按行接管。
function GroupFilter.GetRoleTakeover(categoryId)
    local key = GroupFilter.ConfigKeyFor(categoryId)
    if not key then
        return NO_TAKEOVER
    end
    local config = GroupFilter.GetConfig(key)
    local mask, flag = 0, 1
    for _, item in ipairs(GroupFilter.ROLES) do
        if config[item.key .. 'On'] then
            if key == GroupFilter.PVP then
                return ALL_TAKEOVER
            end
            mask = mask + flag
        end
        flag = flag * 2
    end
    if mask == 0 then
        return NO_TAKEOVER
    end
    -- 过滤器每条结果都调，按开着哪几行复用同一张表（调用方只读），不每次新建。
    local takeover = takeoverByMask[mask]
    if not takeover then
        takeover = {}
        for _, item in ipairs(GroupFilter.ROLES) do
            if config[item.key .. 'On'] then
                takeover[item.role] = true
            end
        end
        takeoverByMask[mask] = takeover
    end
    return takeover
end

-- 人数区间。计数表读不到（nil、secret）或者某一项读不到，就不因为那一项藏。
function GroupFilter.CountsPass(counts, config)
    if type(counts) ~= 'table' or issecrettable(counts) then
        return true
    end
    for _, item in ipairs(GroupFilter.ROLES) do
        if config[item.key .. 'On'] then
            local value = counts[item.role]
            if not issecretvalue(value) and type(value) == 'number'
                and not GroupFilter.InRange(value, config[item.key .. 'Min'], config[item.key .. 'Max']) then
                return false
            end
        end
    end
    return true
end

-- 队里有没有这几个职业之一：有就留下。成员没读全（受限场景里是一排false）又没找到的，不藏。
local function HasAnyClass(activity, classSet)
    local members = activity:GetMemberRoles()
    local numMembers = activity:GetNumMembers()
    local complete = type(numMembers) == 'number' and not issecretvalue(numMembers) and numMembers > 0
    for i = 1, complete and numMembers or #members do
        local entry = members[i]
        if type(entry) == 'table' then
            if classSet[entry.class] then
                return true
            end
        else
            complete = false
        end
    end
    return not complete
end

-- 过滤无嗜血：成员里有LUST_CLASSES之一就留下。
function GroupFilter.LustPasses(activity, config)
    if not config.lustOn then
        return true
    end
    return HasAnyClass(activity, LUST_CLASS)
end

-- 过滤有逃兵队伍（大秘境面板，只在地下城分类判）：队里有人带暴雪的逃跑者标记就藏。
-- 判定照“特殊”列那个图标（Activity:HasLeaver，按rosterVersion缓存）：成员读不到、标记是secret的都不算逃兵，不藏。
-- 开关关着时连成员表都不读。
function GroupFilter.LeaverPasses(activity, config)
    if not config.leaverOn then
        return true
    end
    return not activity:HasLeaver()
end

-- 被拒过的队伍要不要藏。只认对方拒绝（declined）；满员、撤牌被拒和邀请后自己拒、超时、取消都不算。
-- 两种都算被拒：这一条的申请状态是declined；或者这支队伍（partyGUID）这次登录拒过我——团长撤下重挂后
-- 换了结果ID、状态回到none，只看状态就又冒出来了。那张表LfgService只在内存里记，重登、/reload自然就没了。
-- 这里只答“算不算被拒过”，不管申请是不是正在进行：被拒后又申请了的那支，由浏览页过滤器在调这里之前放过去（BrowseFilter）。
function GroupFilter.IsDeclinedHidden(activity)
    if MEETINGSTONE_UI_DB.HIDE_DECLINED ~= true then
        return false
    end
    local status = activity:GetApplicationStatus()
    if not issecretvalue(status) and status == 'declined' then
        return true
    end
    return LfgService:IsPartyDeclined(activity.partyGUID)
end

-- 写了说明的队伍要不要藏。只判有没有写：12.x的说明是kstring令牌，Lua里读不出字，别比内容、别做关键词。
-- 没写是空串；聊天锁里说明是secret，Activity:Update已经清成nil。读不到就不藏，跟读不到人数不藏一个口径。
-- 说明只从活动对象上取，别自己再调GetSearchResultInfo读一份：那份可能是secret，拿去比较会报错。
function GroupFilter.IsDescribedHidden(activity)
    if MEETINGSTONE_UI_DB.HIDE_DESCRIBED ~= true then
        return false
    end
    local comment = activity:GetComment()
    if type(comment) ~= 'string' or issecretvalue(comment) then
        return false
    end
    return comment ~= ''
end

-- 各职业真专精的名字（classFile → { 专精名 = true }），给下面认“初始”专精用。按接口现取，不写死。
-- 有的语言专精名分阴阳性（俄语、西语等），成员表里给的是哪种说不准，两种都收（UnitSex：2男、3女）。
-- 哪个职业有一个名字取不到（接口没准备好、给了空串），这个职业就不进表、不判，整张表也不缓存，下次再取：
-- 少一个名字会把用那个专精的人全认成“初始”，宁可这一轮不藏。
local realSpecNames
local SEXES = { 2, 3 }

local function GetRealSpecNames()
    if realSpecNames then
        return realSpecNames
    end
    local t, complete = {}, true
    for classIndex = 1, GetNumClasses() do
        local _, classFile, classID = GetClassInfo(classIndex)
        local numSpecs = classID and C_SpecializationInfo.GetNumSpecializationsForClassID(classID) or 0
        if classFile and numSpecs > 0 then
            local names = {}
            for i = 1, numSpecs do
                local _, name = GetSpecializationInfoForClassID(classID, i)
                if type(name) ~= 'string' or name == '' then
                    names = nil
                    break
                end
                names[name] = true
                for _, sex in ipairs(SEXES) do
                    local _, sexName = GetSpecializationInfoForClassID(classID, i, sex)
                    if type(sexName) == 'string' and sexName ~= '' then
                        names[sexName] = true
                    end
                end
            end
            if names then
                t[classFile] = names
            else
                complete = false
            end
        end
    end
    if complete and next(t) then
        realSpecNames = t
    end
    return t
end

-- 这个成员是不是还没选专精（客户端给的占位专精Initial，简中显示“初始”）。
-- 占位专精的名字从专精接口拿不到：GetSpecializationInfoForClassID(职业, 5)给的名字是空串，GetSpecializationNameForSpecID也不给，
-- 成员表里的specName却是本地化的“初始”。拿接口给的名字去比永远对不上，不能按名字判断。
-- 所以反过来认：专精名不是本职业任何一个真专精的名字，就是占位专精。两边都是客户端当前语言，换语言照样成立。
-- 读不到的成员（false占位、专精名nil或空串、职业不在表里）一律不算。
function GroupFilter.IsInitialSpecMember(entry)
    if type(entry) ~= 'table' or type(entry.class) ~= 'string' then
        return false
    end
    local spec = entry.specLocalized
    if type(spec) ~= 'string' or issecretvalue(spec) or spec == '' then
        return false
    end
    local names = GetRealSpecNames()[entry.class]
    return names ~= nil and not names[spec]
end

-- 队里有没选专精的人就藏（通用过滤面板“过滤所有包含初始职业的队伍”，全账号一个，默认开）。所有分类都判，团本也判。
-- 成员读不到（受限场景一排false、空表）判不出来，不藏。
function GroupFilter.IsInitialSpecHidden(activity)
    if MEETINGSTONE_UI_DB.HIDE_INITIAL_SPEC ~= true then
        return false
    end
    local members = activity:GetMemberRoles()
    local numMembers = activity:GetNumMembers()
    if issecretvalue(numMembers) or type(numMembers) ~= 'number' then
        numMembers = #members
    end
    for i = 1, numMembers do
        if GroupFilter.IsInitialSpecMember(members[i]) then
            return true
        end
    end
    return false
end

-- 职业过滤选了不要、这几个职业的专精全选上，再开要它们的那一行（嗜血），就一个队伍都不剩。
local function AvoidsAllOf(classList)
    local config = GroupFilter.GetConfig(GroupFilter.SPEC)
    if config.mode ~= 'avoid' then
        return false
    end
    local t = ApplicantFilter.GetSpecTable()
    for _, classFile in ipairs(classList) do
        local class = t.classByFile[classFile]
        if not class or not ApplicantFilter.AllSelected(config.specs, class.specs) then
            return false
        end
    end
    return true
end

-- 职业过滤选了不要、四个嗜血职业的专精全选上，再开过滤无嗜血，就一个队伍都不剩。
-- 只认这一种组合，面板上把那一行标红提醒，不替玩家改设置。
function GroupFilter.IsLustContradiction()
    if not GroupFilter.GetConfig(GroupFilter.DUNGEON).lustOn then
        return false
    end
    return AvoidsAllOf(GroupFilter.LUST_CLASSES)
end

-- 一个成员对专精集合：true命中，false不命中，nil判不了。成员表里只有本地化的专精名，按“职业＋专精名”换成specID。
-- 专精名读不到或对不上时退到职业，跟申请人过滤同一条（ApplicantFilter.MatchClass）。
local function MatchSpec(specs, entry, t)
    if type(entry) ~= 'table' then
        return nil
    end
    local class = entry.class and t.classByFile[entry.class]
    if not class then
        return nil
    end
    local specID = entry.specLocalized and class.specByName[entry.specLocalized]
    if specID then
        return specs[specID] == true
    end
    return ApplicantFilter.MatchClass(specs, class)
end

-- 专精过滤。需要：有人命中就留下；不要：有人命中就藏。判不了的成员不因为这一条藏队伍，
-- 所以需要模式下没人命中但有人判不了，也留下。一个专精都没选就不参与。
function GroupFilter.SpecPasses(activity, config)
    if next(config.specs) == nil then
        return true
    end
    local t = ApplicantFilter.GetSpecTable()
    local members = activity:GetMemberRoles()
    local numMembers = activity:GetNumMembers()
    if issecretvalue(numMembers) or type(numMembers) ~= 'number' then
        numMembers = #members
    end
    local anyUnknown = false
    for i = 1, numMembers do
        local matched = MatchSpec(config.specs, members[i], t)
        if matched == true then
            return config.mode ~= 'avoid'
        elseif matched == nil then
            anyUnknown = true
        end
    end
    if config.mode == 'avoid' then
        return true
    end
    return anyUnknown
end

-- 闭区间判定，nil那端不限，两端写反了按对调后的算。
function GroupFilter.InRange(value, low, high)
    if low and high and low > high then
        low, high = high, low
    end
    if low and value < low then
        return false
    end
    if high and value > high then
        return false
    end
    return true
end

-- 评分框的区间：0或没填的那端不限。
local function ScoreInRange(score, config)
    local low, high = config.scoreMin, config.scoreMax
    return GroupFilter.InRange(score, low ~= 0 and low or nil, high ~= 0 and high or nil)
end

-- 队长大秘境评分：只在地下城分类判。0或没填的那端不限；分数读不到（secret）不藏。
function GroupFilter.ScorePasses(activity, config)
    if not config.scoreOn then
        return true
    end
    local score = activity:GetLeaderScore()
    if issecretvalue(score) or type(score) ~= 'number' then
        return true
    end
    return ScoreInRange(score, config)
end

-- 大秘境面板的队长评分下限，没开、没填是0。ServerFilter拿它让服务端先筛，判定跟上面ScorePasses的下限一样（写反了先对调）。
function GroupFilter.GetScoreFloor()
    local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
    local low, high = config.scoreMin, config.scoreMax
    if not config.scoreOn or type(low) ~= 'number' or low == 0 then
        return 0
    end
    if type(high) == 'number' and high ~= 0 and high < low then
        return high
    end
    return low
end

-- 队长PvP评分：只在竞技场、评级战场判（IsRatedPvpCategory，调用方挡）。队长没有评分信息时Activity存的就是0，nil也按0算，下限一填就藏；
-- secret不藏。不看挂牌要求（GetPvpRating），也不看大秘境分。
function GroupFilter.PvpScorePasses(activity, config)
    if not config.scoreOn then
        return true
    end
    local rating = activity:GetLeaderPvpRating()
    if issecretvalue(rating) then
        return true
    end
    return ScoreInRange(type(rating) == 'number' and rating or 0, config)
end

-- 团本BOSS过滤的首领表，按活动组（groupId）查，GetSeasonRaidBosses（SeasonDungeons.lua，冒险指南现取、取不到用兜底表）
-- 里没列的团本返回nil。那份列表换了（换赛季、冒险指南晚到）版本号会变，这里跟着重建。
local bossListByGroup, bossListVersion

function GroupFilter.GetBossList(groupId)
    local raids, version = GetSeasonRaidBosses()
    if not bossListByGroup or bossListVersion ~= version then
        bossListByGroup, bossListVersion = {}, version
        for _, raid in ipairs(raids) do
            bossListByGroup[raid.groupId] = raid.bosses
        end
    end
    return bossListByGroup[groupId]
end

-- 首领名按当前客户端语言取（冒险指南）：挂牌里的击杀记录（GetSearchResultEncounterInfo）给的就是当前语言的名字，
-- Activity.killedBosses按名字记。12.1.5三种语言的冒险指南名跟DungeonEncounter名逐字一样。
-- 取不到就用表里的名字，下次再取：自动取的本来就是当前语言；兜底表是简中名，简中客户端照样对得上，别的语言对不上。
-- 第二个返回值说这个名字能不能拿去跟击杀记录比：对不上的名字在“已击杀”模式下会被当成已知未击杀，把队伍全藏掉，所以要放行。
local bossNames = {}

function GroupFilter.BossName(boss)
    local name = bossNames[boss.id]
    if name then
        return name, true
    end
    name = EJ_GetEncounterInfo and EJ_GetEncounterInfo(boss.journal)
    if type(name) ~= 'string' or name == '' then
        return boss.name, GetLocale() == 'zhCN'
    end
    bossNames[boss.id] = name
    return name, true
end

-- 团本BOSS过滤：只判GetSeasonRaidBosses列了的团本（本赛季多首领的，现在只有烈毒之渊），别的团本不判。
-- bossKilled=false（未击杀）：勾上的首领有一个已击杀就藏；true（已击杀）：有一个已知未击杀就藏。两种都是勾上的都要满足（AND）。
-- 击杀记录是挂牌里带的（Activity:IsBossKilled），不是团长本人的CD。读不到记录时不隐藏：未击杀本来就不判，
-- 已击杀只对“已知未击杀”藏，killedBossesKnown为假时整条放行。
function GroupFilter.BossPasses(activity, config)
    local selected = config.bosses
    if type(selected) ~= 'table' or next(selected) == nil then
        return true
    end
    local groupId = activity:GetGroupID()
    local list = not issecretvalue(groupId) and groupId ~= nil and GroupFilter.GetBossList(groupId)
    if not list then
        return true
    end
    local killedMode = config.bossKilled == true
    for _, boss in ipairs(list) do
        if selected[boss.id] then
            local name, comparable = GroupFilter.BossName(boss)
            local killed = activity:IsBossKilled(name)
            if killedMode then
                if comparable and activity.killedBossesKnown and not killed then
                    return false
                end
            elseif killed then
                return false
            end
        end
    end
    return true
end
