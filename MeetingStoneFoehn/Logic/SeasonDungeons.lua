BuildEnv(...)
-- 本赛季大秘境列表，换赛季自动跟上，不用手改Data.lua那张表。列表里放的是活动的groupFinderActivityGroupID。
-- GetMapTable给的是挑战模式编号，跟活动的mapID不是一套，得先过GetMapUIInfo换成地图编号才对得上。
-- 顺序照GetMapTable（官方赛季顺序）；实在算不出来就用手写表顶一次，不缓存，下次调用接着算。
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
        -- pcall的ok占了第1位，返回值整体后移：副本名在2，地图编号在7。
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

    -- 活动表的枚举顺序会随刷新变，按挑战模式地图表（官方赛季顺序）排一遍才稳定。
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
        -- 一个回调出错别拖掉后面等着的，错误照常交给geterrorhandler()，不吞掉。
        local ok, err = pcall(fn)

        if not ok then
            geterrorhandler()(err)
        end
    end
end

-- 降级提示一个会话只报一次：数据没就绪时这个函数每5秒就会被调一次。
local seasonFallbackNotified = false

function GetCurrentSeasonDungeons()

    if seasonDungeons then
        return seasonDungeons
    end

    -- 别在这清GetActivityInfo的缓存：它只缓存成功结果，清了只会让下面这轮扫描把整个活动ID空间重问一遍C接口。
    -- 该失效时由LFG_LIST_AVAILABILITY_UPDATE清。
    seasonMapIDs = nil
    local list = CollectSeasonDungeons()

    if list and #list > 0 then
        seasonDungeons = list
        notifySeasonDungeons()

        return list
    end

    -- 数据还没到：手写表只拿来顶这一次，别缓存，缓存了面板会一直挂着那张可能过时的手写表。
    if C_MythicPlus and C_MythicPlus.RequestMapInfo then
        pcall(C_MythicPlus.RequestMapInfo)
    end

    -- 存档加载期就可能被调到，那时System模块未必建好。只提示一次。
    if not seasonFallbackNotified and System and System.Log then
        seasonFallbackNotified = true
        System:Log(L['暂时没读到本赛季大秘境列表，先用插件内置的名单，可能不是最新的'])
    end

    return CURRENT_SEASON_DUNGEONS
end

-- 拿到真名单后通知；已经就绪就立刻回调。
function AddSeasonDungeonsListener(fn)

    if seasonDone then
        fn()

        return
    end

    seasonWaiters = seasonWaiters or {}
    seasonWaiters[#seasonWaiters + 1] = fn
end

-- 本赛季团本，给浏览页的团本过滤面板用。每个团本一行：groupId、名字，[1][2][3]是普通、英雄、史诗的活动编号，没有就是nil。
-- 候选组用暴雪的赛季标记取：先要本赛季，团本分类上目前取不到（CurrentSeason返回空），退到本资料片。
-- 本资料片里还混着上个赛季的团本，再按冒险指南“本赛季”那层筛一遍（见GetSeasonTierRaids）；
-- 那层取不到就用Data.lua的CURRENT_SEASON_RAIDS，手写表也对不上才整个资料片都列出来。
local seasonRaids
local seasonRaidsKey
local seasonRaidListeners = {}
-- 团队副本的分类编号（暴雪没给全局常量，地下城那个GROUP_FINDER_CATEGORY_ID_DUNGEONS有）。
local RAID_CATEGORY_ID = 3
-- 难度按客户端给的difficultyID分列。DB2里有些史诗写的是233，客户端会归一化成16，所以按客户端的值比。
-- 三个isNormal/isHeroic/isMythicActivity在团本活动上恒为false，不能用。
local RAID_DIFFICULTY_COLUMN = { [14] = 1, [15] = 2, [16] = 3 }

local function GetRaidColumn(difficultyID)
    local column = RAID_DIFFICULTY_COLUMN[difficultyID]

    if column or not difficultyID or not GetDifficultyInfo then
        return column
    end

    -- 兜底：防暴雪以后换编号，按难度表的标记认英雄和史诗。普通没有可靠标记（剧情难度、随机团也是团队类），不认。
    local _, groupType, _, _, displayHeroic, displayMythic, _, isLFR = GetDifficultyInfo(difficultyID)

    if groupType == 'raid' and not isLFR then
        if displayMythic then
            return 3
        elseif displayHeroic then
            return 2
        end
    end
end

-- 冒险指南扫一层，收齐里面的副本（journalInstanceID集合）。这里的“本赛季”团本和MenuTableAPI的“当前资料片”那层共用。
-- pickTier()返回要扫的层号，返回nil就是这次不认、不扫（层号怎么挑、层名怎么核由调用方定）。
-- withDungeons为真先收地下城再收团本，否则只收团本。
-- EJ_SelectTier改的是暴雪的当前选中层，冒险指南开着时显示会跟着变，所以开着就不扫（第二个返回值true），扫完把原来的层选回去。
-- 取不到（读失败、一个都没有）返回nil。EJ_*是客户端自带的全局接口，冒险指南插件没加载也在（暴雪常驻的地图数据层直接调），不用判在不在。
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
            -- 上限只是防御，一层也就十来个副本。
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

-- 冒险指南“本赛季”那层的层号。那层挂着历届赛季的团本，各带开放条件，
-- 客户端只列当前开放的那批：S2时只出S2三个团本，暴雪冒险指南的“本赛季”页也是这么显示的。
-- 层号不固定（12.1.5是13），认法：最后一层，名字不是任何资料片名。
local function PickSeasonTier()
    local okNum, tier = pcall(EJ_GetNumTiers)

    if not okNum or type(tier) ~= 'number' or tier < 1 then
        return
    end

    local okName, tierName = pcall(EJ_GetTierInfo, tier)

    if not okName or type(tierName) ~= 'string' then
        return
    end

    -- 资料片编号留足余量，以后多几个资料片也认得出来。
    for i = 0, 30 do
        if _G['EXPANSION_NAME' .. i] == tierName then
            return
        end
    end

    return tier
end

-- “本赛季”那层里的团本。取不到返回nil，调用方别缓存，下次活动表刷新再试；只是冒险指南开着时第二个返回值是true。
local function GetSeasonTierRaids()
    return ScanJournalTier(PickSeasonTier, false)
end

-- 这个组有没有活动的地图在冒险指南“本赛季”那层里。地图是secret或者查不到冒险指南副本的活动跳过。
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

-- 退到兜底时聊天框各提示一次：这个函数每次活动表刷新都会跑。
local seasonRaidsNotified = {}

local function NotifySeasonRaidsFallback(text)

    if seasonRaidsNotified[text] or not (System and System.Log) then
        return
    end

    seasonRaidsNotified[text] = true
    System:Log(text)
end

-- 从候选组里挑出本赛季的：先按冒险指南那层，取不到用手写表，手写表也对不上就全留。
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
        -- 冒险指南开着只是这一次没扫，关了以后下一次活动表刷新就会换回去，不值得提示。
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
    -- 顺序照接口给的（基希克斯破封、烈毒之渊、潮缚石窟），不按冒险指南排。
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

        -- 三个难度一个都对不上的（世界首领这类）不进面板。
        if found then
            list[#list + 1] = row
        end
    end

    return list
end

-- 名单拼成一串，前后两次一比就知道变没变。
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

-- 名单变了就回调（登录时数据没到、取到的是空表，到了以后也算变）。跟大秘境那个不同，这个一直有效，换赛季也会叫。
function AddSeasonRaidsListener(fn)
    seasonRaidListeners[#seasonRaidListeners + 1] = fn
end

local function RefreshSeasonRaids()
    -- 没人要过就不算，等第一次用的时候再取。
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

-- 本赛季团本的BOSS过滤列表，浏览页团本面板（BuildRaidBossBlock）和判定（GroupFilter.BossPasses）共用。
-- 每项 { groupId, name, bosses = { { id = dungeonEncounterID, journal = journalEncounterID, name = 当前语言名 }... } }，
-- 顺序照GetCurrentSeasonRaids，只放首领数大于1的团本。首领从冒险指南现取，换赛季不用改表：
-- 活动的mapID → C_EncounterJournal.GetInstanceForGameMap → EJ_GetEncounterInfoByIndex逐个取 → EJ_GetEncounterInfo第7个返回值是dungeonEncounterID。
-- 逐团本兜底：映射不到或这次没读到的团本，用Data.lua里RAID_BOSS_FILTER同groupId那项；本赛季名单整个是空的，整张用RAID_BOSS_FILTER。
-- 读到了但只有一个首领的（基希克斯破封、潮缚石窟）不列，兜底表里有也不用。
-- 按赛季名单缓存：名单不变就不重取。有团本这次没读到（冒险指南开着、接口没给）时不算完，5秒后再有人要时重取一次。
-- 第二个返回值是版本号，内容变了才加1，面板拿它判断BOSS过滤那块要不要重建。
local raidBosses, raidBossesKey, raidBossesDone
local raidBossesVersion = 0
local raidBossesNextTry = 0
-- 一个冒险指南副本的首领，按冒险指南的顺序。读不全返回nil（当这次没读到）：一个首领缺编号或名字就整个不要，
-- 免得过滤列表少一个首领还看不出来。
local function ReadJournalBosses(instanceId)
    local list = {}
    -- 上限只是防御，一个团本十来个首领。
    for index = 1, 50 do
        -- pcall的ok占了第1位：名字在2、journalEncounterID在4、所属副本在7。
        local ok, name, _, journalId, _, _, owner = pcall(EJ_GetEncounterInfoByIndex, index, instanceId)

        if not ok or issecretvalue(journalId) then
            return
        end

        if journalId == nil then
            break
        end

        -- 给了副本参数却回了别的副本的首领：参数没生效（按冒险指南当前选中的副本给的），不能用。
        if type(journalId) ~= 'number' or issecretvalue(owner) or (owner ~= nil and owner ~= instanceId) then
            return
        end

        -- 这里ok占第1位：所属副本在7、dungeonEncounterID在8。所属副本再对一次，按首领编号查的这个不看选中项。
        local okInfo, _, _, _, _, _, infoOwner, dungeonId = pcall(EJ_GetEncounterInfo, journalId)
        if not okInfo or issecretvalue(infoOwner) or (infoOwner ~= nil and infoOwner ~= instanceId)
            or issecretvalue(dungeonId) or type(dungeonId) ~= 'number' or dungeonId <= 0
            or issecretvalue(name) or type(name) ~= 'string' or name == '' then
            return
        end

        list[#list + 1] = { id = dungeonId, journal = journalId, name = name }
    end

    -- 一个团本没有首领不合常理，当没读到。
    if #list > 0 then
        return list
    end
end

-- 带副本参数读不到时退一步：先EJ_SelectInstance再读。这会改冒险指南的选中副本（可能连难度），
-- 所以冒险指南开着就不做（返回nil，下次再试）；读完把原来选中的副本、首领、难度改回去。
-- “原来选中的”取冒险指南框自己记的instanceID/encounterID（暴雪EncounterJournal_DisplayInstance/DisplayEncounter写的）；
-- 冒险指南没打开过就没有，不用选回：下次打开时它自己会按页签重新选。
-- 冒险指南框上的事件不摘：选副本、改难度要是让藏着的冒险指南重画一遍（EncounterJournal_Refresh），它重选的也是它自己记的那个副本，
-- 读到的首领对不上副本时ReadJournalBosses会整个不要（当没读到）。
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

-- 一个团本的副本地图编号和冒险指南副本编号；映射不到（活动没有mapID、冒险指南没这个副本）什么都不返回。
-- 三个难度的活动是同一张地图，取第一个能映射的。
local function ResolveRaidMap(row)

    if not (C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap) then
        return
    end

    for column = 1, 3 do
        local info = row[column] and GetActivityInfo(row[column])
        local mapId = info and info.mapID

        if type(mapId) == 'number' and not issecretvalue(mapId) and mapId > 0 then
            local ok, id = pcall(C_EncounterJournal.GetInstanceForGameMap, mapId)

            if ok and type(id) == 'number' and not issecretvalue(id) then
                return mapId, id
            end
        end
    end
end

-- 一个团本的首领：读到返回列表；映射不到返回false；这次没读到返回nil。
-- 冒险指南里的首领不分难度（12.1.5烈毒之渊8个首领的难度掩码都是全难度）。
local function ResolveRaidBosses(row)
    local _, instanceId = ResolveRaidMap(row)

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
        -- 名单还没到。到了以后名单的键会变，下次再要就重算。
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

-- 列表拼成一串，前后两次一比就知道内容变没变（团本、首领编号、名字）。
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

-- 本赛季全部团本（只有一个首领的也算），带副本地图编号和首领，给扩展接口查团本锁定用。
-- 每项 { name, mapID, bosses = { { id = dungeonEncounterID, journal, name }... } }，顺序照GetCurrentSeasonRaids。
-- 地图映射不到的团本不列；首领这次没读到的也不列，5秒后再有人要时重取。按赛季名单缓存。
-- 第二个返回值：名单是不是全了（赛季名单到了，而且没有这次没读到的团本）。
local raidLocks, raidLocksKey, raidLocksDone
local raidLocksNextTry = 0

function GetSeasonRaidLockList()
    GetCurrentSeasonRaids()
    local now = GetTime()

    if raidLocks and raidLocksKey == seasonRaidsKey and (raidLocksDone or now < raidLocksNextTry) then
        return raidLocks, raidLocksDone
    end

    local list, incomplete = {}, false

    for _, row in ipairs(seasonRaids) do
        local mapId, instanceId = ResolveRaidMap(row)

        if mapId then
            local bosses = ReadJournalBosses(instanceId) or ReadJournalBossesSelected(instanceId)

            if bosses then
                list[#list + 1] = { name = row.name, mapID = mapId, bosses = bosses }
            else
                incomplete = true
            end
        else
            -- 映射不到的团本也算名单不全，过几秒再要；不然模块会把它当成“没有这个团本”永久缓存。
            incomplete = true
        end
    end

    raidLocks, raidLocksKey, raidLocksNextTry = list, seasonRaidsKey, now + 5
    raidLocksDone = not incomplete and #seasonRaids > 0

    return raidLocks, raidLocksDone
end

-- 活动表刷新是数据到了最可靠的信号，这时再试一次。
local seasonWatcher = CreateFrame('Frame')
seasonWatcher:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
seasonWatcher:SetScript('OnEvent', function()

    if not seasonDone then
        local ok, err = pcall(GetCurrentSeasonDungeons)
        -- 错了要报一次，但别让每次活动表刷新都刷屏。
        if not ok and not seasonScanError then
            seasonScanError = true
            print('|cffff2020[' .. L['集合石'] .. ']|r ' .. format(L['读取本赛季副本时出错：%s'], tostring(err)))
            geterrorhandler()(err)
        end
    end

    RefreshSeasonRaids()
end)
