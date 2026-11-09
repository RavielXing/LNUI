
BuildEnv(...)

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

local function MakeActivityMenuTable(activityId, baseFilter, menuType)
	
	local activityInfo = GetActivityInfo(activityId);
	if not activityInfo then
		return nil
	end
	local fullName = activityInfo.fullName;
	local shortName = activityInfo.shortName;
	local categoryId = activityInfo.categoryID;
	local groupId = activityInfo.groupFinderActivityGroupID;
	local filters = activityInfo.filters;
    if activityId == 1574 then
        fullName = string.gsub(fullName , '10层' , '11层')
    end 

    local data = {}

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

local registeredGroups, registeredActivities = {}, {}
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

local EMPTY_BUCKET = {groups = {}, activities = {}}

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

    local function noteUnknown(key, name)
        if not reportedUnknowns[key] then
            reportedUnknowns[key] = true
            tinsert(newNames, name)
        end
    end

    for _, groupId in ipairs(C_LFGList.GetAvailableActivityGroups(categoryId)) do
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
        System:Logf(L['有 %s 个新副本/活动插件还没收录，暂时放在“未归类”里：%s'], #newNames, table.concat(shown, '/'))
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
        local currentBucket = GetCurrentExpansionBucket()
        for i = math.max(maxStaticBucket, currentBucket or 0), 0, -1 do
            local versionMenu = MakeVersionMenuTable(categoryId, i, baseFilter, menuType, currentBucket)
            if versionMenu then
                tinsert(menuTable, versionMenu)
            end
        end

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

local function MakeSeasonRaidsMenuTable(menuType)
    local menuTable = {}
    for _, raid in ipairs(GetCurrentSeasonRaids()) do
        local data = MakeGroupMenuTable(3, raid.groupId, Enum.LFGListFilter.PvE, menuType)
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


function ListOfDungeons(menuType)
    local list = {}
    for _, groupId in ipairs(GetCurrentSeasonDungeons()) do
        local acts, infos = {}, {}
        for _, activityId in ipairs(C_LFGList.GetAvailableActivities(GROUP_FINDER_CATEGORY_ID_DUNGEONS, groupId)) do
            local actInfo = GetActivityInfo(activityId)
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
