BuildEnv(...)
-- 浏览页搜索时让服务端先筛掉的那几项。只放判定跟客户端过滤（BrowseFilter.lua）完全一样的：服务端早一步砍掉的，
-- 本来就会被客户端藏掉，只是不再占服务端单次返回的名额。客户端那道过滤一项不少照旧判。
-- 这里只拼参数、比宽窄，不碰界面、存档和暴雪接口；输入由浏览页现读了传进来。
ServerFilter = {}
local DUNGEON_CATEGORY = 2
local RAID_CATEGORY = 3
-- 底栏坦克、治疗、输出三个开关。暴雪的needs*按五人本的线判：坦克0个、治疗0个、输出不到3个
-- （LFGList.lua的EntryStillSatisfiesFilters），跟这三个开关在大秘境里的线（BrowseFilter.lua的CheckJobsFilter(data, 1, 1, 3)）一样，
-- 几项之间也都是“且”，所以只在地下城下推。团本的线是2/6/22，对不上，不推。
local ROLE_SWITCHES = {
    { db = 'FILTER_TANK', role = 'TANK', field = 'needsTank' },
    { db = 'FILTER_HEALTH', role = 'HEALER', field = 'needsHealer' },
    { db = 'FILTER_DAMAGE', role = 'DAMAGER', field = 'needsDamage' },
}
-- 集合（键→true/false）里值为真的键，排好序。一个都没有给nil：空表传给服务端等于不筛。
local function CheckedKeys(set)

    if not set then
        return nil
    end

    local list

    for key, checked in pairs(set) do
        if checked then
            list = list or {}
            list[#list + 1] = key
        end
    end

    if list then
        table.sort(list)
    end

    return list
end

-- 这一刻该下推什么。返回的表每次新建，只在发搜索、过滤条件变了的时候算，不在列表刷新路径上。
-- activityId：下拉框选的具体活动（搜索框不是它的全名时调用方给nil，见BrowsePanel的SearchSig）。
-- raidFilter：团本面板勾的活动（活动ID→true），seasonFilter：大秘境面板勾的副本（活动组ID→true/false），没勾都是nil；
-- seasonExclude：大秘境面板选的是反向（勾上的不要）。
-- score：底栏“过滤队长0分队伍”存的分数下限，关着是false/nil。
-- roleFilters：底栏职责开关（Profile:GetRoleFilters），takeover：大秘境面板上开着人数区间的职责（GroupFilter.GetRoleTakeover）。
function ServerFilter.Build(categoryId, activityId, raidFilter, seasonFilter, seasonExclude, score, roleFilters, takeover)
    local push = {
        categoryId = categoryId,
        minimumRating = 0,
        needsTank = false,
        needsHealer = false,
        needsDamage = false,
    }
    -- 具体活动：客户端在LfgService:_CacheActivity按活动ID挡。团本难度勾选：BrowseFilter按活动ID挡。
    -- 两个都有时客户端取交集，这里只传具体活动那一个，结果只会更宽，不会少。
    if activityId then
        push.activityIDs = { activityId }
    elseif categoryId == RAID_CATEGORY then
        push.activityIDs = CheckedKeys(raidFilter)
    end

    -- 大秘境副本勾选按活动组挡，暴雪advancedFilter.activities收的也是活动组ID，跟上面的活动ID别混。
    -- 全勾也传：客户端挡的是“不在勾选里的组”，全勾时非本赛季的副本照样被挡，传上去正好一致。
    -- 反向推不了组：activities只收“要哪些组”。拿赛季名单减掉勾上的倒是能凑出来，但那份名单可能是手写兜底
    -- （GetCurrentSeasonDungeons），对不上服务端时会把该显示的组砍掉，所以反向只推难度位，组靠客户端挡。
    if categoryId == DUNGEON_CATEGORY then
        push.groups = not seasonExclude and CheckedKeys(seasonFilter) or nil
        -- 大秘境面板开着时客户端按IsMythicPlusActivity挡非大秘境队伍；服务端用难度位一起收窄，
        -- 否则普通/英雄/M0的队伍会先占掉名额再被客户端藏掉。
        push.mythicPlus = seasonFilter ~= nil
        -- “过滤队长0分队伍”：minimumRating判的是队长大秘境总分，只在地下城传。客户端那道分数过滤所有分类照旧判。
        if type(score) == 'number' and score > 0 then
            push.minimumRating = score
        end

        -- 被面板人数区间接管的职责客户端不按开关判，也就不推。“多选-或”开着时几项之间是“或”，
        -- 服务端只会“且”，只剩一项时两者一样才推。
        local used = 0

        for _, sw in ipairs(ROLE_SWITCHES) do
            if roleFilters[sw.db] and not takeover[sw.role] then
                used = used + 1
            end
        end

        if not roleFilters.FILTER_MULTY or used == 1 then
            for _, sw in ipairs(ROLE_SWITCHES) do
                push[sw.field] = (roleFilters[sw.db] and not takeover[sw.role]) and true or false
            end
        end
    end

    return push
end

local function CopyList(list)
    local copy = {}

    for i = 1, #list do
        copy[i] = list[i]
    end

    return copy
end

-- 拼成C_LFGList.Search的第6、第7个参数，每次新建。advancedFilter只在地下城给（暴雪也只在地下城传），
-- 没用到的字段照暴雪重置后的样子放成不筛，跟不传结果一样。不读也不写玩家自己存的高级过滤（GetAdvancedFilter/SaveAdvancedFilter）。
function ServerFilter.Args(push)
    local advancedFilter
    if push.categoryId == DUNGEON_CATEGORY
        and (push.groups or push.mythicPlus or push.minimumRating > 0 or push.needsTank or push.needsHealer or push.needsDamage) then
        advancedFilter = {
            minimumRating = push.minimumRating,
            needsTank = push.needsTank, needsHealer = push.needsHealer, needsDamage = push.needsDamage,
            needsMyClass = false,
            hasTank = false, hasHealer = false,
            activities = push.groups and CopyList(push.groups) or {},
            difficultyNormal = not push.mythicPlus, difficultyHeroic = not push.mythicPlus,
            difficultyMythic = not push.mythicPlus, difficultyMythicPlus = true,
            generalPlaystyle1 = true, generalPlaystyle2 = true, generalPlaystyle3 = true, generalPlaystyle4 = true,
        }
    end

    return advancedFilter, push.activityIDs and CopyList(push.activityIDs)
end

-- 两次下推是不是同一组参数，在途去重用。
function ServerFilter.Key(push)
    return table.concat({
        tostring(push.categoryId),
        push.activityIDs and table.concat(push.activityIDs, ',') or '-',
        push.groups and table.concat(push.groups, ',') or '-',
        tostring(push.minimumRating),
        push.needsTank and 'T' or '',
        push.needsHealer and 'H' or '',
        push.needsDamage and 'D' or '',
        push.mythicPlus and 'M' or '',
    }, '|')
end

local function Contains(list, value)

    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end

    return false
end

-- 列表里有没有不在旧列表里的项。旧的是nil（不筛）时什么都不算多。
local function HasExtra(old, new)

    if not old then
        return false
    end

    if not new then
        return true
    end

    for i = 1, #new do
        if not Contains(old, new[i]) then
            return true
        end
    end

    return false
end

-- 新条件放不放进了旧条件砍掉的队伍（放宽）。两个参数倒过来就是问收窄：浏览页两头都比（BrowsePanel的PushChanged）。
-- 换了分类不算：换分类的地方自己会搜。
function ServerFilter.IsWider(old, new)

    if not old or old.categoryId ~= new.categoryId then
        return false
    end

    return HasExtra(old.activityIDs, new.activityIDs)
        or HasExtra(old.groups, new.groups)
        or new.minimumRating < old.minimumRating
        or (old.mythicPlus and not new.mythicPlus)
        or (old.needsTank and not new.needsTank)
        or (old.needsHealer and not new.needsHealer)
        or (old.needsDamage and not new.needsDamage)
end
