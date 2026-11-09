BuildEnv(...)

GroupFilter = {}

GroupFilter.DUNGEON = 'DUNGEON_GROUP_FILTER'
GroupFilter.RAID = 'RAID_GROUP_FILTER'
GroupFilter.PVP = 'PVP_GROUP_FILTER'
GroupFilter.SPEC = 'SPEC_FILTER'

GroupFilter.ROLES = {
    { key = 'tank', role = 'TANK' },
    { key = 'healer', role = 'HEALER' },
    { key = 'damage', role = 'DAMAGER' },
}

GroupFilter.LUST_CLASSES = { 'SHAMAN', 'MAGE', 'HUNTER', 'EVOKER' }
local LUST_CLASS = {}
for _, class in ipairs(GroupFilter.LUST_CLASSES) do
    LUST_CLASS[class] = true
end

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

local PVP_CATEGORY = { [4] = true, [7] = true, [8] = true, [9] = true }
local RATED_PVP_CATEGORY = { [4] = true, [9] = true }

function GroupFilter.IsPvpCategory(categoryId)
    return categoryId ~= nil and PVP_CATEGORY[categoryId] == true
end

function GroupFilter.IsRatedPvpCategory(categoryId)
    return categoryId ~= nil and RATED_PVP_CATEGORY[categoryId] == true
end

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

function GroupFilter.CountsPass(counts, config)
    if counts == nil or issecrettable(counts) or issecretvalue(counts) or type(counts) ~= 'table' then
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

function GroupFilter.LustPasses(activity, config)
    if not config.lustOn then
        return true
    end
    return HasAnyClass(activity, LUST_CLASS)
end

function GroupFilter.LeaverPasses(activity, config)
    if not config.leaverOn then
        return true
    end
    return not activity:HasLeaver()
end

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

function GroupFilter.IsLustContradiction()
    if not GroupFilter.GetConfig(GroupFilter.DUNGEON).lustOn then
        return false
    end
    return AvoidsAllOf(GroupFilter.LUST_CLASSES)
end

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

local function ScoreInRange(score, config)
    local low, high = config.scoreMin, config.scoreMax
    return GroupFilter.InRange(score, low ~= 0 and low or nil, high ~= 0 and high or nil)
end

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

function GroupFilter.BossPasses(activity, config)
    local selected = config.bosses
    if type(selected) ~= 'table' or next(selected) == nil then
        return true
    end
    local groupId = activity:GetGroupID()
    local list = groupId ~= nil and not issecretvalue(groupId) and GroupFilter.GetBossList(groupId)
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
