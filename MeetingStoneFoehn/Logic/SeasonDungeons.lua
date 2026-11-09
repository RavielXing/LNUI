BuildEnv(...)

local seasonDungeons
local seasonMapIDs
local seasonWaiters
local seasonDone
local seasonScanError

local function resolveSeasonMapID(mapID)
    seasonMapIDs = seasonMapIDs or {}
    local cached = seasonMapIDs[mapID]
    if cached ~= nil then
        return cached
    end
    local resolved
    if C_ChallengeMode and C_ChallengeMode.GetMapUIInfo then
        local r = { pcall(C_ChallengeMode.GetMapUIInfo, mapID) }
        if r[1] and type(r[7]) == 'number' then
            resolved = r[7]
        end
    end
    seasonMapIDs[mapID] = resolved or false
    return resolved
end

local function GetSeasonMapIDs()
    local maps = {}
    if not (C_ChallengeMode and C_ChallengeMode.GetMapTable) then
        return maps
    end
    local ok, mapTable = pcall(C_ChallengeMode.GetMapTable)
    if not ok or type(mapTable) ~= 'table' then
        return maps
    end
    for index, mapID in ipairs(mapTable) do
        local resolved = resolveSeasonMapID(mapID)
        if resolved then
            maps[resolved] = index
        end
    end
    return maps
end

local function CollectSeasonDungeons()
    local maps = GetSeasonMapIDs()
    if not next(maps) then
        return
    end
    local list, seen, byMap = {}, {}, {}
    for activityID = 1, 4000 do
        local info = GetActivityInfo(activityID)
        if info and info.mapID and maps[info.mapID] then
            local group = info.groupFinderActivityGroupID
            if group and not seen[group] then
                seen[group] = activityID
                list[#list + 1] = group
                if byMap[info.mapID] == nil then
                    byMap[info.mapID] = group
                end
            end
        end
    end
    local rank = {}
    for mapID, index in pairs(maps) do
        local group = byMap[mapID]
        if group then
            rank[group] = index
        end
    end
    table.sort(list, function(a, b)
        return (rank[a] or 0) < (rank[b] or 0)
    end)
    return list
end

local function notifySeasonDungeons()
    seasonDone = true
    local waiters = seasonWaiters
    seasonWaiters = nil
    for _, fn in ipairs(waiters or {}) do
        local ok, err = pcall(fn)
        if not ok then
            geterrorhandler()(err)
        end
    end
end

local seasonFallbackNotified = false

function GetCurrentSeasonDungeons()
    if seasonDungeons then
        return seasonDungeons
    end
    seasonMapIDs = nil
    local list = CollectSeasonDungeons()
    if list and #list > 0 then
        seasonDungeons = list
        notifySeasonDungeons()
        return list
    end
    if C_MythicPlus and C_MythicPlus.RequestMapInfo then
        pcall(C_MythicPlus.RequestMapInfo)
    end
    if not seasonFallbackNotified and System and System.Log then
        seasonFallbackNotified = true
        System:Log(L['暂时没读到本赛季大秘境列表，先用插件内置的名单，可能不是最新的'])
    end
    return CURRENT_SEASON_DUNGEONS
end

function AddSeasonDungeonsListener(fn)
    if seasonDone then
        fn()
        return
    end
    seasonWaiters = seasonWaiters or {}
    seasonWaiters[#seasonWaiters + 1] = fn
end

local seasonRaids
local seasonRaidsKey
local seasonRaidListeners = {}

local RAID_CATEGORY_ID = 3

local RAID_DIFFICULTY_COLUMN = { [14] = 1, [15] = 2, [16] = 3 }

local function GetRaidColumn(difficultyID)
    local column = RAID_DIFFICULTY_COLUMN[difficultyID]
    if column or not difficultyID or not GetDifficultyInfo then
        return column
    end
    local _, groupType, _, _, displayHeroic, displayMythic, _, isLFR = GetDifficultyInfo(difficultyID)
    if groupType == 'raid' and not isLFR then
        if displayMythic then
            return 3
        elseif displayHeroic then
            return 2
        end
    end
end

local SCAN_RAIDS, SCAN_ALL = { true }, { false, true }

function ScanJournalTier(pickTier, withDungeons)
    local journal = _G.EncounterJournal
    if journal and journal:IsShown() then
        return nil, true
    end
    local tier = pickTier()
    if not tier then
        return
    end
    local okPrev, prevTier = pcall(EJ_GetCurrentTier)
    if not okPrev then
        return
    end

    local set, count = {}, 0
    local ok = pcall(function()
        EJ_SelectTier(tier)
        for _, isRaid in ipairs(withDungeons and SCAN_ALL or SCAN_RAIDS) do
            for index = 1, 200 do
                local instanceId = EJ_GetInstanceByIndex(index, isRaid)
                if not instanceId then
                    break
                end
                set[instanceId] = true
                count = count + 1
            end
        end
    end)
    if type(prevTier) == 'number' and prevTier ~= tier then
        pcall(EJ_SelectTier, prevTier)
    end
    if not ok or count == 0 then
        return
    end
    return set
end

local function PickSeasonTier()
    local okNum, tier = pcall(EJ_GetNumTiers)
    if not okNum or type(tier) ~= 'number' or tier < 1 then
        return
    end
    local okName, tierName = pcall(EJ_GetTierInfo, tier)
    if not okName or type(tierName) ~= 'string' then
        return
    end
    for i = 0, 30 do
        if _G['EXPANSION_NAME' .. i] == tierName then
            return
        end
    end
    return tier
end

local function GetSeasonTierRaids()
    return ScanJournalTier(PickSeasonTier, false)
end

local function IsGroupInSeasonTier(groupId, tierRaids)
    if not (C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap) then
        return false
    end
    for _, activityId in ipairs(C_LFGList.GetAvailableActivities(RAID_CATEGORY_ID, groupId) or {}) do
        local info = GetActivityInfo(activityId)
        local mapId = info and info.mapID
        if type(mapId) == 'number' and not issecretvalue(mapId) then
            local ok, instanceId = pcall(C_EncounterJournal.GetInstanceForGameMap, mapId)
            if ok and not issecretvalue(instanceId) and instanceId and tierRaids[instanceId] then
                return true
            end
        end
    end
    return false
end

local seasonRaidsNotified = {}

local function NotifySeasonRaidsFallback(text)
    if seasonRaidsNotified[text] or not (System and System.Log) then
        return
    end
    seasonRaidsNotified[text] = true
    System:Log(text)
end

local function PickSeasonGroups(groups)
    local keep = {}
    local tierRaids, journalBusy = GetSeasonTierRaids()
    if tierRaids then
        for _, groupId in ipairs(groups) do
            if IsGroupInSeasonTier(groupId, tierRaids) then
                keep[#keep + 1] = groupId
            end
        end
        if #keep > 0 then
            return keep
        end
    end
    local listed = {}
    for _, groupId in ipairs(CURRENT_SEASON_RAIDS or {}) do
        listed[groupId] = true
    end
    for _, groupId in ipairs(groups) do
        if listed[groupId] then
            keep[#keep + 1] = groupId
        end
    end
    if #keep > 0 then
        if not journalBusy then
            NotifySeasonRaidsFallback(L['暂时没读到本赛季团本名单，先用插件内置的名单，可能不是最新的'])
        end
        return keep
    end
    if #groups > 0 then
        NotifySeasonRaidsFallback(L['本赛季团本名单临时取用整个资料片'])
    end
    return groups
end

local function CollectSeasonRaids()
    local filters = Enum.LFGListFilter
    local groups
    for _, flag in ipairs({ filters.CurrentSeason, filters.CurrentExpansion }) do
        groups = C_LFGList.GetAvailableActivityGroups(RAID_CATEGORY_ID, bit.bor(flag, filters.PvE))
        if groups and #groups > 0 then
            break
        end
    end
    local list = {}
    for _, groupId in ipairs(PickSeasonGroups(groups or {})) do
        local row = { groupId = groupId, name = C_LFGList.GetActivityGroupInfo(groupId) }
        local found = false
        for _, activityId in ipairs(C_LFGList.GetAvailableActivities(RAID_CATEGORY_ID, groupId) or {}) do
            local info = GetActivityInfo(activityId)
            local column = info and GetRaidColumn(info.difficultyID)
            if column and not row[column] then
                row[column] = activityId
                found = true
            end
        end
        if found then
            list[#list + 1] = row
        end
    end
    return list
end

local function GetSeasonRaidsKey(list)
    local parts = {}
    for i, row in ipairs(list) do
        parts[i] = string.format('%d:%s:%s:%s', row.groupId, tostring(row[1]), tostring(row[2]), tostring(row[3]))
    end
    return table.concat(parts, ',')
end

function GetCurrentSeasonRaids()
    if not seasonRaids then
        seasonRaids = CollectSeasonRaids()
        seasonRaidsKey = GetSeasonRaidsKey(seasonRaids)
    end
    return seasonRaids
end

function AddSeasonRaidsListener(fn)
    seasonRaidListeners[#seasonRaidListeners + 1] = fn
end

local function RefreshSeasonRaids()
    if not seasonRaids then
        return
    end
    local list = CollectSeasonRaids()
    local key = GetSeasonRaidsKey(list)
    if key == seasonRaidsKey then
        return
    end
    seasonRaids, seasonRaidsKey = list, key
    for _, fn in ipairs(seasonRaidListeners) do
        local ok, err = pcall(fn)
        if not ok then
            geterrorhandler()(err)
        end
    end
end

local raidBosses, raidBossesKey, raidBossesDone
local raidBossesVersion = 0
local raidBossesNextTry = 0

local function ReadJournalBosses(instanceId)
    local list = {}
    for index = 1, 50 do
        local ok, name, _, journalId, _, _, owner = pcall(EJ_GetEncounterInfoByIndex, index, instanceId)
        if not ok or issecretvalue(journalId) then
            return
        end
        if journalId == nil then
            break
        end
        if type(journalId) ~= 'number' or issecretvalue(owner) or (owner ~= nil and owner ~= instanceId) then
            return
        end
        local okInfo, _, _, _, _, _, infoOwner, dungeonId = pcall(EJ_GetEncounterInfo, journalId)
        if not okInfo or issecretvalue(infoOwner) or (infoOwner ~= nil and infoOwner ~= instanceId)
            or issecretvalue(dungeonId) or type(dungeonId) ~= 'number' or dungeonId <= 0
            or issecretvalue(name) or type(name) ~= 'string' or name == '' then
            return
        end
        list[#list + 1] = { id = dungeonId, journal = journalId, name = name }
    end
    if #list > 0 then
        return list
    end
end

local function ReadJournalBossesSelected(instanceId)
    local journal = _G.EncounterJournal
    if journal and journal:IsShown() then
        return
    end
    local prevInstance = journal and journal.instanceID
    local prevEncounter = journal and journal.encounterID
    local prevDifficulty = EJ_GetDifficulty()
    local list
    if pcall(EJ_SelectInstance, instanceId) then
        list = ReadJournalBosses(instanceId)
    end
    if type(prevInstance) == 'number' then
        pcall(EJ_SelectInstance, prevInstance)
        if type(prevEncounter) == 'number' then
            pcall(EJ_SelectEncounter, prevEncounter)
        end
    end
    if prevDifficulty and EJ_GetDifficulty() ~= prevDifficulty then
        pcall(EJ_SetDifficulty, prevDifficulty)
    end
    return list
end

local function ResolveRaidBosses(row)
    if not (C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap) then
        return false
    end
    local instanceId
    for column = 1, 3 do
        local info = row[column] and GetActivityInfo(row[column])
        local mapId = info and info.mapID
        if type(mapId) == 'number' and not issecretvalue(mapId) and mapId > 0 then
            local ok, id = pcall(C_EncounterJournal.GetInstanceForGameMap, mapId)
            if ok and type(id) == 'number' and not issecretvalue(id) then
                instanceId = id
                break
            end
        end
    end
    if not instanceId then
        return false
    end
    return ReadJournalBosses(instanceId) or ReadJournalBossesSelected(instanceId)
end

local function BuildRaidBosses()
    local fallback = {}
    for _, raid in ipairs(RAID_BOSS_FILTER or {}) do
        fallback[raid.groupId] = raid
    end
    local raids = GetCurrentSeasonRaids()
    if #raids == 0 then
        return RAID_BOSS_FILTER or {}, false
    end
    local list, incomplete = {}, false
    for _, row in ipairs(raids) do
        local bosses = ResolveRaidBosses(row)
        if bosses == nil then
            incomplete = true
        end
        local fb = fallback[row.groupId]
        if not bosses then
            bosses = fb and fb.bosses
        end
        if bosses and #bosses > 1 then
            list[#list + 1] = { groupId = row.groupId, name = row.name or (fb and fb.name), bosses = bosses }
        end
    end
    return list, incomplete
end

local function GetRaidBossesKey(list)
    local parts = {}
    for _, raid in ipairs(list) do
        parts[#parts + 1] = tostring(raid.groupId)
        for _, boss in ipairs(raid.bosses) do
            parts[#parts + 1] = string.format('%s:%s:%s', tostring(boss.id), tostring(boss.journal), tostring(boss.name))
        end
    end
    return table.concat(parts, ',')
end

function GetSeasonRaidBosses()
    GetCurrentSeasonRaids()
    local now = GetTime()
    if raidBosses and raidBossesKey == seasonRaidsKey and (raidBossesDone or now < raidBossesNextTry) then
        return raidBosses, raidBossesVersion
    end
    local list, incomplete = BuildRaidBosses()
    raidBossesKey, raidBossesDone, raidBossesNextTry = seasonRaidsKey, not incomplete, now + 5
    if not raidBosses or GetRaidBossesKey(list) ~= GetRaidBossesKey(raidBosses) then
        raidBosses = list
        raidBossesVersion = raidBossesVersion + 1
    end
    return raidBosses, raidBossesVersion
end

local seasonWatcher = CreateFrame('Frame')
seasonWatcher:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
seasonWatcher:SetScript('OnEvent', function()
    if not seasonDone then
        local ok, err = pcall(GetCurrentSeasonDungeons)
        if not ok and not seasonScanError then
            seasonScanError = true
            print('|cffff2020[' .. L['集合石'] .. ']|r ' .. format(L['读取本赛季副本时出错：%s'], tostring(err)))
            geterrorhandler()(err)
        end
    end
    RefreshSeasonRaids()
end)
