BuildEnv(...)

ServerFilter = {}

local DUNGEON_CATEGORY = 2
local RAID_CATEGORY = 3

local ROLE_SWITCHES = {
    { db = 'FILTER_TANK', role = 'TANK', field = 'needsTank' },
    { db = 'FILTER_HEALTH', role = 'HEALER', field = 'needsHealer' },
    { db = 'FILTER_DAMAGE', role = 'DAMAGER', field = 'needsDamage' },
}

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

function ServerFilter.Build(categoryId, activityId, raidFilter, seasonFilter, score, roleFilters, takeover)
    local push = {
        categoryId = categoryId,
        minimumRating = 0,
        needsTank = false,
        needsHealer = false,
        needsDamage = false,
    }
    if activityId then
        push.activityIDs = { activityId }
    elseif categoryId == RAID_CATEGORY then
        push.activityIDs = CheckedKeys(raidFilter)
    end
    if categoryId == DUNGEON_CATEGORY then
        push.groups = CheckedKeys(seasonFilter)
        push.mythicPlus = seasonFilter ~= nil
        if type(score) == 'number' and score > 0 then
            push.minimumRating = score
        end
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
