-- 活动下拉菜单的数据：按分类、版本、副本拼菜单项，外加“未归类”兜底和历史记录那几张表。
BuildEnv(...)
-- 分类缓存：哪些分类能用
local makedCategorys = {}
local validCategorys = {}
local currentCodeCache
local historyMenuTables
local activityCodeCaches
do
    local function f()
        return {
            [ACTIVITY_FILTER_BROWSE] = {},
            [ACTIVITY_FILTER_CREATE] = {},
            [ACTIVITY_FILTER_OTHER] = {},
        }
    end

    historyMenuTables = f()
    activityCodeCaches = f()
end

local function initValidCategorys()
    wipe(validCategorys)

    for i, baseFilter in ipairs({Enum.LFGListFilter.PvE, Enum.LFGListFilter.PvP}) do
        for _, categoryId in ipairs(C_LFGList.GetAvailableCategories(baseFilter)) do
            validCategorys[categoryId] = true
        end
    end
end

local function isCategoryValid(categoryId)
    return validCategorys[categoryId]
end

-- 拼菜单项：单个活动、整个group、版本桶、未归类兜底、整个分类
local function MakeActivityMenuTable(activityId, baseFilter, menuType)
	local activityInfo = GetActivityInfo(activityId);
	-- 活动被暴雪下架后拿不到定义表，不判空下面读字段就报错。
	-- 必须写return nil，不能裸return：调用方都是tinsert(menuTable, MakeActivityMenuTable(...))，
	-- 裸return什么都不返回，Lua 5.1里就成了tinsert(menuTable)，报wrong number of arguments，整个下拉打不开；
	-- 返回nil是tinsert(menuTable, nil)，什么都不插。
	if not activityInfo then
		return nil
	end

	local fullName = activityInfo.fullName;
	local shortName = activityInfo.shortName;
	local categoryId = activityInfo.categoryID;
	local groupId = activityInfo.groupFinderActivityGroupID;
	local filters = activityInfo.filters;
    -- 1574号地下堡的中文名翻错了，11层写成了10层。
    if activityId == 1574 then
        -- 只认带单位的“10层”：光换10会把副本名里别处的10也换掉。
        -- 这两串要跟客户端给的名字对齐，别包L[...]，翻译了就匹配不上。
        fullName = string.gsub(fullName , '10层' , '11层')
    end

    local data = {}
    -- 2普通, 凋魂之殇（普通）
    -- 3英雄, 尼奥罗萨，觉醒之城（英雄）
    -- 113难度1, 扭曲回廊
    -- 4 2v2竞技场（2v2）
    data.text = fullName

    if categoryId == 113 then
        data.text = fullName .. " " .. shortName
    end

    data.fullName = fullName
    data.categoryId = categoryId
    data.groupId = groupId
    data.activityId = activityId
    data.filters = filters
    data.baseFilter = baseFilter
    data.value = GetActivityCode(activityId, nil, categoryId, groupId)

    if menuType == ACTIVITY_FILTER_BROWSE then
		local categoryInfo = C_LFGList.GetLfgCategoryInfo(categoryId);
        data.full = categoryInfo.name
    end

    currentCodeCache[data.value] = data

    return data
end

local function isClickable(menuType)

    if menuType == ACTIVITY_FILTER_BROWSE then
        return true
    elseif menuType == ACTIVITY_FILTER_OTHER then
        return true
    end
end

local function MakeGroupMenuTable(categoryId, groupId, baseFilter, menuType)
    local data = {}
    data.text = C_LFGList.GetActivityGroupInfo(groupId)
    data.fullName = data.text
    data.categoryId = categoryId
    data.groupId = groupId
    data.baseFilter = baseFilter
    -- group这一行只是展开下一级用的，点不了，也就没有编码（value恒为false），不进编码缓存。
    data.notClickable = true
    data.value = false
    data.tooltipTitle = L['请选择具体副本难度']
    data.tooltipOnButton = true
    local menuTable = {}

    for _, activityId in ipairs(C_LFGList.GetAvailableActivities(categoryId, groupId)) do
        tinsert(menuTable, MakeActivityMenuTable(activityId, baseFilter, menuType))
    end

    if #menuTable > 0 then
        data.menuTable = menuTable
        data.hasArrow = true
    end

    return data
end

-- CATEGORY的版本桶是手抄的，新副本没登记就在筛选菜单里选不到，所以兜底分两层：当前资料片的按下面的判据
-- 自动归进当前资料片桶，判不出来的才进“未归类”，并在聊天框提一句。
-- 静态表优先：已登记的位置一个不动，动态判据只管哪个桶都没登记的group。
local registeredGroups, registeredActivities = {}, {}
-- 每个已登记group落在的最早那个桶（地下堡水位线要用），以及静态表里最新的桶号
local staticFirstBucket = {}
local maxStaticBucket = 0

for versionId, bucket in pairs(CATEGORY) do
    if versionId > maxStaticBucket then
        maxStaticBucket = versionId
    end

    for groupId in pairs(bucket.groups) do
        registeredGroups[groupId] = true

        if not staticFirstBucket[groupId] or versionId < staticFirstBucket[groupId] then
            staticFirstBucket[groupId] = versionId
        end
    end

    for activityId in pairs(bucket.activities) do
        registeredActivities[activityId] = true
    end
end

-- 新资料片刚上、静态表还没有它那个桶时，当前资料片桶里只装动态归进来的。
local EMPTY_BUCKET = {groups = {}, activities = {}}
-- 当前资料片取GetServerExpansionLevel()，暴雪冒险指南定当前层也用它（Blizzard_EncounterJournal.lua）。
-- 别用LFGListUtil_GetCurrentExpansion：它按角色等级算，小号会被算成老资料片。
-- 比静态表最新的桶还小，多半是登录早期的过渡值或接口异常，这次不判（调用方也不缓存），下次重算。
local function GetCurrentExpansionBucket()
    local ok, cur = pcall(GetServerExpansionLevel)

    if not ok or issecretvalue(cur) or type(cur) ~= 'number' or cur % 1 ~= 0 then
        return
    end

    if cur < maxStaticBucket or not _G['EXPANSION_NAME' .. cur] then
        return
    end

    return cur
end

-- 冒险指南当前资料片那一层的副本（地下城和团本，journalInstanceID集合），按资料片号缓存，一个会话只扫一次。
-- 层号是资料片号+1，还要核层名等于资料片名：超出已知资料片的那层是“本赛季”，里面有老资料片的本，算错会全拉进来。
-- 怎么扫（冒险指南开着不扫、扫完选回原来的层）在SeasonDungeons.lua的ScanJournalTier。
local ejTierFor, ejTierInstances

local function GetCurrentTierInstances(cur)

    if ejTierFor == cur then
        return ejTierInstances
    end

    local set = ScanJournalTier(function()
        local tier = cur + 1
        local okNum, numTiers = pcall(EJ_GetNumTiers)

        if not okNum or type(numTiers) ~= 'number' or tier > numTiers then
            return
        end

        local okName, tierName = pcall(EJ_GetTierInfo, tier)

        if not okName or tierName ~= _G['EXPANSION_NAME' .. cur] then
            return
        end

        return tier
    end, true)

    if not set then
        return
    end

    ejTierFor, ejTierInstances = cur, set

    return set
end

-- 活动地图对应的冒险指南副本ID（false表示冒险指南里没有）。这是客户端静态数据，查不到也能记。
local journalByMap = {}

local function GetJournalInstance(mapId)
    local cached = journalByMap[mapId]

    if cached ~= nil then
        return cached
    end

    local ok, instanceId = pcall(C_EncounterJournal.GetInstanceForGameMap, mapId)

    if not ok or issecretvalue(instanceId) then
        return
    end

    journalByMap[mapId] = instanceId or false

    return instanceId or false
end

-- 地下城和团本：这个group的活动地图里，冒险指南认得的副本必须全在当前层（至少一个），有一个落在别的层就不算。
-- 返回true或false是判定了，nil是这次判不了（冒险指南没就绪、开着等），调用方别缓存。
local function IsCurrentByJournal(categoryId, groupId, cur)

    if not (C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap) then
        return
    end

    local tierInstances = GetCurrentTierInstances(cur)

    if not tierInstances then
        return
    end

    local hit = false

    for _, activityId in ipairs(C_LFGList.GetAvailableActivities(categoryId, groupId)) do
        -- 下架的活动拿不到定义表，跳过；地图是secret（受限场景）就这次不判。
        local info = GetActivityInfo(activityId)
        local mapId = info and info.mapID

        if mapId ~= nil and issecretvalue(mapId) then
            return
        end

        if mapId and mapId > 0 then
            local instanceId = GetJournalInstance(mapId)

            if instanceId == nil then
                return
            elseif instanceId then
                if not tierInstances[instanceId] then
                    return false
                end

                hit = true
            end
        end
    end

    return hit
end

-- 地下堡：冒险指南里没有地下堡，改用水位线，即本分类里登记在更早桶的group的最大ID。
-- group的ID按创建先后递增，高过水位线就是上个资料片的地下堡都建完之后才有的。本分类里没有更早桶的group就不判。
local function IsCurrentByWatermark(categoryId, groupId, cur)
    local mark

    for _, otherId in ipairs(C_LFGList.GetAvailableActivityGroups(categoryId)) do
        local first = staticFirstBucket[otherId]

        if first and first < cur and (not mark or otherId > mark) then
            mark = otherId
        end
    end

    return mark ~= nil and groupId > mark
end

-- 没登记的group是不是当前资料片的。结果按“分类+group”记住，当前资料片号变了整张作废；判不了（nil）的不记，下次点开菜单再判。
-- 不用这两条信号：isCurrentRaidActivity（周年庆那种老团本重开也可能被标成当前）；
-- 本赛季大秘境名单（赛季里有老资料片的本）。
local dynamicFor
local dynamicResults = {}

local function IsCurrentExpansionGroup(categoryId, groupId, cur)

    if registeredGroups[groupId] or not cur then
        return false
    end

    if dynamicFor ~= cur then
        wipe(dynamicResults)
        dynamicFor = cur
    end

    local key = categoryId * 100000 + groupId
    local result = dynamicResults[key]

    if result ~= nil then
        return result
    end

    if categoryId == 121 then
        -- 地下堡的水位线跟着现在有哪些group可用走，不记。
        return IsCurrentByWatermark(categoryId, groupId, cur)
    end

    result = IsCurrentByJournal(categoryId, groupId, cur)

    if result == nil then
        return false
    end

    dynamicResults[key] = result

    return result
end

local function MakeVersionMenuTable(categoryId, versionId, baseFilter, menuType, currentBucket)
    local data = {}
    data.text = _G['EXPANSION_NAME' .. versionId]
    data.notClickable = true
    local bucket = CATEGORY[versionId] or EMPTY_BUCKET
    local isCurrent = versionId == currentBucket
    local menuTable = {}

    for _, groupId in ipairs(C_LFGList.GetAvailableActivityGroups(categoryId)) do
        if bucket.groups[groupId] or (isCurrent and IsCurrentExpansionGroup(categoryId, groupId, currentBucket)) then
            tinsert(menuTable, MakeGroupMenuTable(categoryId, groupId, baseFilter, menuType))
        end
    end

    for _, activityId in ipairs(C_LFGList.GetAvailableActivities(categoryId)) do
		local activityInfo = GetActivityInfo(activityId);
		-- 下架的活动拿不到定义表，跳过这一条就行，别让整张菜单建不出来。
		local groupId = activityInfo and activityInfo.groupFinderActivityGroupID;

        if groupId and bucket.activities[activityId] and groupId == 0 then
            tinsert(menuTable, MakeActivityMenuTable(activityId, baseFilter, menuType))
        end
    end

    if #menuTable > 0 then
        data.menuTable = menuTable
        data.hasArrow = true
    else
        return
    end

    return data
end

local reportedUnknowns = {}

local function MakeUnclassifiedMenuTable(categoryId, baseFilter, menuType, currentBucket)
    local menuTable, newNames = {}, {}
    -- 同一个ID一个会话只报一次：菜单每次点开都要重算，不挡着会刷屏。
    local function noteUnknown(key, name)

        if not reportedUnknowns[key] then
            reportedUnknowns[key] = true
            tinsert(newNames, name)
        end
    end

    for _, groupId in ipairs(C_LFGList.GetAvailableActivityGroups(categoryId)) do
        -- 已经自动归进当前资料片桶的不再进这里，一个group只出现在一处。
        if not registeredGroups[groupId] and not IsCurrentExpansionGroup(categoryId, groupId, currentBucket) then
            tinsert(menuTable, MakeGroupMenuTable(categoryId, groupId, baseFilter, menuType))
            noteUnknown('group' .. groupId, C_LFGList.GetActivityGroupInfo(groupId))
        end
    end

    for _, activityId in ipairs(C_LFGList.GetAvailableActivities(categoryId)) do
        local activityInfo = GetActivityInfo(activityId)

        if activityInfo and activityInfo.groupFinderActivityGroupID == 0 and not registeredActivities[activityId] then
            tinsert(menuTable, MakeActivityMenuTable(activityId, baseFilter, menuType))
            noteUnknown('activity' .. activityId, activityInfo.fullName)
        end
    end

    if #menuTable == 0 then
        return
    end

    if #newNames > 0 then
        local shown = {}

        for i = 1, math.min(#newNames, 5) do
            shown[i] = newNames[i]
        end

        System:Logf(L['有 %s 个新副本/队伍类型插件还没收录，暂时放在“未归类”里：%s'], #newNames, table.concat(shown, '/'))
    end

    return {
        text = L['未归类'],
        notClickable = true,
        hasArrow = true,
        menuTable = menuTable,
    }
end

local function MakeCategoryMenuTable(categoryId, baseFilter, menuType)
    local categoryInfo = C_LFGList.GetLfgCategoryInfo(categoryId);
	local name = categoryInfo.name
    local data = {}
    data.text = name
    data.categoryId = categoryId
    data.baseFilter = baseFilter
    data.notClickable = not isClickable(menuType)
    data.value = not data.notClickable and GetActivityCode(nil, nil, categoryId)

    if data.value then
        currentCodeCache[data.value] = data
    end

    local menuTable = {}
    makedCategorys[categoryId] = true

    if categoryId == 2 or categoryId == 3 or categoryId == 121 then
        -- 当前资料片比静态表还新时多出一个桶（只装动态归进来的）；平时上界就是静态表最新的桶。
        local currentBucket = GetCurrentExpansionBucket()

        for i = math.max(maxStaticBucket, currentBucket or 0), 0, -1 do
            local versionMenu = MakeVersionMenuTable(categoryId, i, baseFilter, menuType, currentBucket)

            if versionMenu then
                tinsert(menuTable, versionMenu)
            end
        end

        -- 排最后：未登记的东西不该把上面那些资料片行挤走。
        local unclassifiedMenu = MakeUnclassifiedMenuTable(categoryId, baseFilter, menuType, currentBucket)

        if unclassifiedMenu then
            tinsert(menuTable, unclassifiedMenu)
        end
    else
        local list = C_LFGList.GetAvailableActivityGroups(categoryId)
        local count = #list

        if count > 1 then
            local s, e, step = 1, count, 1

            if categoryId == 1 then
                s, e, step = e, s, -1
            end

            for i = s, e, step do
                tinsert(menuTable, MakeGroupMenuTable(categoryId, list[i], baseFilter, menuType))
            end
        end

        for _, activityId in ipairs(C_LFGList.GetAvailableActivities(categoryId)) do
			local activityInfo = GetActivityInfo(activityId);
			-- 下架的活动拿不到定义表，跳过这一条就行，别让整张菜单建不出来。
			local groupId = activityInfo and activityInfo.groupFinderActivityGroupID;

            if groupId and (groupId == 0 or count == 1) then
                tinsert(menuTable, MakeActivityMenuTable(activityId, baseFilter, menuType))
            end
        end
    end

    if #menuTable > 0 then
        data.menuTable = menuTable
        data.hasArrow = true
    end

    return data
end

-- 合并分类（PvP那几个桶按开关并成一项）
local PACKED_CATEGORYS = {
    ['PvP'] = {4, 7, 8, 9, key = 'packedPvp'},
}

local function FindPacked(categoryId)

    for key, v in pairs(PACKED_CATEGORYS) do
        if Profile:GetSetting(v.key) then
            for _, c in ipairs(v) do
                if c == categoryId then
                    return key
                end
            end
        end
    end
end

local function MakePackedCategoryMenuTable(key, baseFilter, menuType)
    local menuTable = {text = key, hasArrow = true, notClickable = true, menuTable = {}}

    for _, categoryId in ipairs(PACKED_CATEGORYS[key]) do
        if isCategoryValid(categoryId) then
            tinsert(menuTable.menuTable, MakeCategoryMenuTable(categoryId, baseFilter, menuType))
        end
    end

    return menuTable
end

-- 对外的三个入口：完整菜单、历史记录菜单、赛季副本列表
local function MakeMenuTable(list, baseFilter, menuType)
    list = list or {}

    for _, categoryId in ipairs(C_LFGList.GetAvailableCategories(baseFilter)) do
        if not makedCategorys[categoryId] then
            local packed = FindPacked(categoryId)

            if packed then
                tinsert(list, MakePackedCategoryMenuTable(packed, baseFilter, menuType))
            elseif categoryId ~= 6 or baseFilter ~= Enum.LFGListFilter.PvE then
                tinsert(list, MakeCategoryMenuTable(categoryId, baseFilter, menuType))
            end
        end
    end

    return list
end

-- “当前赛季团本”那一组：名单取GetCurrentSeasonRaids（数据没到、冒险指南读不到时的兜底都在它里面），
-- 每个团本那一行和下面的难度直接用MakeGroupMenuTable拼，跟“团队副本”里同一个团本是同一套项，编码一样，选中后的行为也就一样。
-- 名单是空的返回nil，这一组就不出。
local function MakeSeasonRaidsMenuTable(menuType)
    local menuTable = {}

    for _, raid in ipairs(GetCurrentSeasonRaids()) do
        -- 3是团队副本分类（暴雪只给了地下城那个常量）；团队副本是在PvE那一轮拼的，baseFilter跟着用PvE。
        local data = MakeGroupMenuTable(3, raid.groupId, Enum.LFGListFilter.PvE, menuType)
        -- 活动都下架了的团本只剩一个点不了也展不开的空行，不放。
        if data.menuTable then
            tinsert(menuTable, data)
        end
    end

    if #menuTable > 0 then
        return menuTable
    end
end

function GetActivitesMenuTable(menuType)
    currentCodeCache = wipe(activityCodeCaches[menuType])
    wipe(makedCategorys)
    initValidCategorys()
    local list = {}
    MakeMenuTable(list, Enum.LFGListFilter.PvE, menuType)
    MakeMenuTable(list, Enum.LFGListFilter.PvP, menuType)

    if menuType == ACTIVITY_FILTER_BROWSE or menuType == ACTIVITY_FILTER_CREATE then
        tinsert(list, 1, {
            text = menuType == ACTIVITY_FILTER_CREATE and L['|cff00ff00最近创建|r'] or L['|cff00ff00最近搜索|r'],
            notClickable = true,
            hasArrow = true,
            menuTable = RefreshHistoryMenuTable(menuType),
        })
		 tinsert(list, 2, {
            text = L['|cff19CCF9当前赛季地下城|r'],
            notClickable = true,
            hasArrow = true,
            menuTable = ListOfDungeons(menuType),
        })
        local seasonRaids = MakeSeasonRaidsMenuTable(menuType)

        if seasonRaids then
            tinsert(list, 3, {
                text = L['|cff19CCF9当前赛季团本|r'],
                notClickable = true,
                hasArrow = true,
                menuTable = seasonRaids,
            })
        end
    end

    return list
end

function RefreshHistoryMenuTable(menuType)
    local menuTable = wipe(historyMenuTables[menuType])
    local currentCodeCache = activityCodeCaches[menuType]
    local list = Profile:GetHistoryList(menuType == ACTIVITY_FILTER_CREATE)

    for _, value in ipairs(list) do
        local data = currentCodeCache[value]

        if data then
            local item = {
                categoryId = data.categoryId,
                groupId = data.groupId,
                activityId = data.activityId,
                filters = data.filters,
                baseFilter = data.baseFilter,
                value = data.value,
                text = data.text,
                fullName = data.fullName,
            }

            if menuType == ACTIVITY_FILTER_BROWSE then
				local categoryInfo = C_LFGList.GetLfgCategoryInfo(data.categoryId);
                item.full = categoryInfo.name
            end

            tinsert(menuTable, item)
        end
    end

    if #menuTable == 0 then
        tinsert(menuTable, {text = L['暂无'], disabled = true})
    end

    return menuTable
end

-- “当前赛季地下城”那一组：每个地下城取一个活动，难度按史诗钥石、史诗、英雄、普通的先后挑，同一档有多个取最后一个。
function ListOfDungeons(menuType)
    local list = {}

    for _, groupId in ipairs(GetCurrentSeasonDungeons()) do
        local acts, infos = {}, {}

        for _, activityId in ipairs(C_LFGList.GetAvailableActivities(GROUP_FINDER_CATEGORY_ID_DUNGEONS, groupId)) do
            local actInfo = GetActivityInfo(activityId)
            -- 下架的活动拿不到定义表，跳过这一条；不判空下面判字段会报错。
            if actInfo then
                if actInfo.isNormalActivity then
                    acts.NormalActivity, infos.NormalActivity = activityId, actInfo
                end

                if actInfo.isHeroicActivity then
                    acts.HeroicActivity, infos.HeroicActivity = activityId, actInfo
                end

                if actInfo.isMythicActivity then
                    acts.MythicActivity, infos.MythicActivity = activityId, actInfo
                end

                if actInfo.isMythicPlusActivity then
                    acts.MythicPlusActivity, infos.MythicPlusActivity = activityId, actInfo
                end
            end
        end

        local activityId = acts.MythicPlusActivity or acts.MythicActivity or acts.HeroicActivity or acts.NormalActivity
        local actInfo = infos.MythicPlusActivity or infos.MythicActivity or infos.HeroicActivity or infos.NormalActivity

        if activityId then
            local item = {
                categoryId = 2,
                groupId = groupId,
                activityId = activityId,
                baseFilter = 4,
                value = format('2-%d-%d-0', groupId, activityId),
                text = actInfo.fullName,
                fullName = actInfo.fullName,
            }

            if menuType == ACTIVITY_FILTER_BROWSE then
                local categoryInfo = C_LFGList.GetLfgCategoryInfo(2)
                item.full = categoryInfo.name
            end

            tinsert(list, item)
        end
    end

    return list
end
