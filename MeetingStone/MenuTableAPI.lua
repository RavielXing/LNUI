BuildEnv(...)

local makedCategorys = {}
local validCategorys = {}
local currentCodeCache

local historyMenuTables
local activityCodeCaches

-- ==========================================
-- 新增：API 结果缓存表，避免在循环中反复调用昂贵 API
-- ==========================================
local apiCache = {
    activityInfo = {},
    categoryInfo = {},
    availableActivities = {},
    availableGroups = {},
}

-- 新增：菜单表级缓存，避免每次打开面板都重新构建
local menuCache = {}
local lastCategoryHash = ""

do
    local function f()
        return { --
            [ACTIVITY_FILTER_BROWSE] = {},
            [ACTIVITY_FILTER_CREATE] = {},
            [ACTIVITY_FILTER_OTHER] = {},
        }
    end

    historyMenuTables = f()
    activityCodeCaches = f()
end

-- ==========================================
-- 新增：带缓存的安全 API 包装函数
-- ==========================================
local function SafeGetActivityInfo(activityId)
    if apiCache.activityInfo[activityId] == nil then
        local info = C_LFGList.GetActivityInfoTable(activityId)
        apiCache.activityInfo[activityId] = info or false
    end
    local info = apiCache.activityInfo[activityId]
    return info ~= false and info or nil
end

local function SafeGetCategoryInfo(categoryId)
    if apiCache.categoryInfo[categoryId] == nil then
        local info = C_LFGList.GetLfgCategoryInfo(categoryId)
        apiCache.categoryInfo[categoryId] = info or false
    end
    local info = apiCache.categoryInfo[categoryId]
    return info ~= false and info or nil
end

local function SafeGetAvailableActivities(categoryId, groupId)
    local key = groupId and (categoryId .. ":" .. groupId) or tostring(categoryId)
    if apiCache.availableActivities[key] == nil then
        local list = C_LFGList.GetAvailableActivities(categoryId, groupId)
        apiCache.availableActivities[key] = list or {}
    end
    return apiCache.availableActivities[key]
end

local function SafeGetAvailableGroups(categoryId)
    if apiCache.availableGroups[categoryId] == nil then
        local list = C_LFGList.GetAvailableActivityGroups(categoryId)
        apiCache.availableGroups[categoryId] = list or {}
    end
    return apiCache.availableGroups[categoryId]
end

-- 新增：检测 LFG 类别是否发生变化，用于自动刷新缓存
local function GetCategoryHash()
    local hash = {}
    for _, v in ipairs(C_LFGList.GetAvailableCategories(Enum.LFGListFilter.PvE)) do
        tinsert(hash, v)
    end
    for _, v in ipairs(C_LFGList.GetAvailableCategories(Enum.LFGListFilter.PvP)) do
        tinsert(hash, v)
    end
    return table.concat(hash, "-")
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

local function MakeActivityMenuTable(activityId, baseFilter, customId, menuType)
    local activityInfo = SafeGetActivityInfo(activityId)
    if not activityInfo then
        return nil
    end

    local fullName = activityInfo.fullName
    local shortName = activityInfo.shortName
    local categoryId = activityInfo.categoryID
    local groupId = activityInfo.groupFinderActivityGroupID
    local filters = activityInfo.filters

    -- 1574这个地下堡的中文翻译错了11层写成了10层
    if activityId == 1574 then
        fullName = string.gsub(fullName, '10', '11')
    end

    if customId then
        fullName = ACTIVITY_CUSTOM_NAMES[customId]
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
    data.customId = customId
    data.filters = filters
    data.baseFilter = baseFilter
    data.value = GetActivityCode(activityId, customId, categoryId, groupId)
    if menuType == ACTIVITY_FILTER_BROWSE then
        local categoryInfo = SafeGetCategoryInfo(categoryId)
        if categoryInfo then
            data.full = categoryInfo.name
        end
    end

    currentCodeCache[data.value] = data
    return data
end

local function MakeCustomActivityMenuTable(activityId, baseFilter, customId, menuType)
    local data = MakeActivityMenuTable(activityId, baseFilter, customId, menuType)
    if not data then
        return nil
    end

    local customData = ACTIVITY_CUSTOM_DATA.A[activityId]
    if customData and not customId then
        data.menuTable = {}
        data.hasArrow = true

        for _, id in ipairs(customData) do
            local item = MakeActivityMenuTable(activityId, baseFilter, id, menuType)
            if item then
                tinsert(data.menuTable, item)
            end
        end
    end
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
    data.value = not data.notClickable and GetActivityCode(nil, nil, categoryId, groupId)
    data.tooltipTitle = L['请选择具体副本难度']
    data.tooltipOnButton = true

    if data.value then
        currentCodeCache[data.value] = data
    end

    local menuTable = {}
    local shownActivities = {}

    for _, activityId in ipairs(SafeGetAvailableActivities(categoryId, groupId)) do
        local item = MakeCustomActivityMenuTable(activityId, baseFilter, nil, menuType)
        if item then
            tinsert(menuTable, item)
            shownActivities[activityId] = true
        end
    end

    local customData = ACTIVITY_CUSTOM_DATA.G[groupId]
    if customData then
        for _, id in ipairs(customData) do
            local activityId = ACTIVITY_CUSTOM_IDS[id]
            if activityId and shownActivities[activityId] then
                local item = MakeActivityMenuTable(activityId, baseFilter, id, menuType)
                if item then
                    tinsert(menuTable, item)
                end
            end
        end
    end

    if #menuTable > 0 then
        data.menuTable = menuTable
        data.hasArrow = true
    end
    return data
end

local function MakeVersionMenuTable(categoryId, versionId, baseFilter, menuType)
    local data = {}
    data.text = _G['EXPANSION_NAME' .. versionId]
    data.notClickable = true

    local menuTable = {}
    local categoryData = CATEGORY[versionId]

    -- 安全：如果该版本数据不存在则直接返回
    if not categoryData then
        return nil
    end

    for _, groupId in ipairs(SafeGetAvailableGroups(categoryId)) do
        if categoryData.groups[groupId] then
            tinsert(menuTable, MakeGroupMenuTable(categoryId, groupId, baseFilter, menuType))
        end
    end

    for _, activityId in ipairs(SafeGetAvailableActivities(categoryId)) do
        local activityInfo = SafeGetActivityInfo(activityId)
        if activityInfo then
            local groupId = activityInfo.groupFinderActivityGroupID
            if categoryData.activities[activityId] and groupId == 0 then
                local item = MakeCustomActivityMenuTable(activityId, baseFilter, nil, menuType)
                if item then
                    tinsert(menuTable, item)
                end
            end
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

local function MakeCategoryMenuTable(categoryId, baseFilter, menuType)
    local categoryInfo = SafeGetCategoryInfo(categoryId)
    local name = categoryInfo and categoryInfo.name or ""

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
        for i = #CATEGORY, 0, -1 do
            local versionMenu = MakeVersionMenuTable(categoryId, i, baseFilter, menuType)
            if versionMenu then
                tinsert(menuTable, versionMenu)
            end
        end
    elseif autoChoose and categoryId ~= 6 then
        local activities = SafeGetAvailableActivities(categoryId)
        if activities[1] then
            local item = MakeCustomActivityMenuTable(activities[1], baseFilter, nil, menuType)
            if item then
                return item
            end
        end
        return nil
    else
        local list = SafeGetAvailableGroups(categoryId)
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
        for _, activityId in ipairs(SafeGetAvailableActivities(categoryId)) do
            local activityInfo = SafeGetActivityInfo(activityId)
            if activityInfo then
                local groupId = activityInfo.groupFinderActivityGroupID
                if groupId == 0 or count == 1 then
                    local item = MakeCustomActivityMenuTable(activityId, baseFilter, nil, menuType)
                    if item then
                        tinsert(menuTable, item)
                    end
                end
            end
        end
    end

    if #menuTable > 0 then
        data.menuTable = menuTable
        data.hasArrow = true
    end

    return data
end

local PACKED_CATEGORYS = { --
    ['PvP'] = {4, 7, 8, 9, 10, key = 'packedPvp'},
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

function GetActivitesMenuTable(menuType)
    -- ==========================================
    -- 新增：类别变化检测 + 菜单级缓存
    -- ==========================================
    local currentHash = GetCategoryHash()
    if currentHash ~= lastCategoryHash then
        -- LFG 可用类别发生变化（如升级、赛季切换），清空所有缓存
        wipe(menuCache)
        wipe(apiCache.activityInfo)
        wipe(apiCache.categoryInfo)
        wipe(apiCache.availableActivities)
        wipe(apiCache.availableGroups)
        lastCategoryHash = currentHash
    end

    if menuCache[menuType] then
        return menuCache[menuType]
    end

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
            text = L['|cffFF7D00至暗之夜-S1|r'],
            notClickable = true,
            hasArrow = true,
            menuTable = ListOfDungeons(menuType),
        })
    end

    menuCache[menuType] = list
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
                customId = data.customId,
                filters = data.filters,
                baseFilter = data.baseFilter,
                value = data.value,
                text = data.text,
                fullName = data.fullName,
            }

            if menuType == ACTIVITY_FILTER_BROWSE then
                local categoryInfo = SafeGetCategoryInfo(data.categoryId)
                if categoryInfo then
                    item.full = categoryInfo.name
                end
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
    local DungeonsList = {}
    do
        local function f()
            return {}
        end
        DungeonsList = f()
    end

    local Dungeons = {370, 399, 400, 401, 9, 52, 133, 302}

    for k, groupId in ipairs(Dungeons) do
        local data = {}
        local _activities = SafeGetAvailableActivities(GROUP_FINDER_CATEGORY_ID_DUNGEONS, groupId)

        for i, activityId in ipairs(_activities) do
            if activityId then
                local actInfo = SafeGetActivityInfo(activityId)
                if actInfo and actInfo.isMythicPlusActivity then
                    data.text = actInfo.fullName
                    data.fullName = actInfo.fullName
                    data.categoryId = 2
                    data.groupId = groupId
                    data.activityId = activityId
                    data.baseFilter = 4
                    data.customId = 0
                    data.notClickable = true
                    data.value = format('2-%d-%d-0', groupId, activityId)

                    local item = {
                        categoryId = data.categoryId,
                        groupId = groupId,
                        activityId = data.activityId,
                        customId = data.customId,
                        baseFilter = data.baseFilter,
                        value = data.value,
                        text = data.text,
                        fullName = data.fullName,
                    }

                    if menuType == ACTIVITY_FILTER_BROWSE then
                        local categoryInfo = SafeGetCategoryInfo(data.categoryId)
                        if categoryInfo then
                            item.full = categoryInfo.name
                        end
                    end

                    tinsert(DungeonsList, item)
                end
            end
        end
    end
    return DungeonsList
end