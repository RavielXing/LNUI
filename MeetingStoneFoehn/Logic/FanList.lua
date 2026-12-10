-- 粉丝名单的判定和“队伍里有哪几个粉丝”的取数，给图标列和tooltip共用一份。
-- 名单来自整合包带的粉丝表，键是“名字-服务器”，约3700条，直接按键查。
-- 挂在addon上：本文件没调BuildEnv，跑在_G里，下面的FanList是local，别的文件读不到，只能经addon.FanList拿。
local addon = LibStub('AceAddon-3.0'):GetAddon('MeetingStone')
local FanList = {}
addon.FanList = FanList
-- 用到时再取LfgService（本文件比它先加载）。GetModule不带silent，取不到会直接报错，不会拿到nil。
local lfgService

local function GetLfgService()

    if not lfgService then
        lfgService = addon:GetModule('LfgService')
    end

    return lfgService
end

-- 整队成员缓存，按GetRosterVersion校验。弱键：活动对象被对象池丢掉后条目自动回收。
local memberCache = setmetatable({}, {__mode = 'k'})
-- 只按名字查的索引。队员名拿不到服务器，只能退到这一层。
local fanNameSet
-- 粉丝表的键里，服务器是GetRealmName()去掉[..]后缀，跟它拼键的写法一致。会话内不变，取一次记住。
local myRealm

function FanList.MyRealm()

    if not myRealm then
        local realm = GetRealmName()

        if type(realm) == 'string' and realm ~= '' then
            myRealm = realm:gsub('%[.-%]', '')
        end
    end

    return myRealm
end

-- 粉丝整套功能只给装了整合包的玩家：名单是它带的，没装时查不到任何人，还白读成员名字。
-- 没装就全关：浏览页那层图标包装不装、tooltip那行和申请人图标列不判、图例不列。好友/公会图标不受影响。
-- 什么时候判：整合包文件夹名带!!!、不是按需加载，正常情况下集合石（延迟加载）加载时它早就在了，这里看一眼就够。
-- 那一刻还没加载的，之后它真加载了（ADDON_LOADED）就打开、通知装图标的那边补装；一直没加载就一直关着。
local LAONONG_ADDON = '!!!163UI!!!'
local fanEnabled = type(U1Donators) == 'table' or C_AddOns.IsAddOnLoaded(LAONONG_ADDON) and true or false
local enableListeners = {}

function FanList.Enabled()
    return fanEnabled
end

-- 打开时要做的事（装浏览页图标那层）。已经开着就当场做。
function FanList.OnEnabled(fn)

    if fanEnabled then
        fn()
    else
        enableListeners[#enableListeners + 1] = fn
    end
end

-- 框要留住引用：事件注册本身不保证它不被回收，丢了就等不到整合包后加载。
local laonongWatcher

if not fanEnabled then
    local watcher = CreateFrame('Frame')
    laonongWatcher = watcher
    watcher:RegisterEvent('ADDON_LOADED')
    watcher:SetScript('OnEvent', function(self, _, name)

        if name ~= LAONONG_ADDON then
            return
        end

        self:UnregisterEvent('ADDON_LOADED')
        fanEnabled = true

        for i = 1, #enableListeners do
            enableListeners[i]()
        end

        wipe(enableListeners)
    end)
end

function FanList.Ready()
    return type(U1Donators) == 'table' and type(U1Donators.players) == 'table'
end

function FanList.Invalidate()
    -- 原地清，别重新赋值：取数的函数抓着的是这张表的引用。
    wipe(memberCache)
    fanNameSet = nil
end

-- 不带后缀的名字按本服补：暴雪给的名字不带后缀就是跟你同服，不是跟队长同服。
-- 这里保持“名字-服务器”精确查；队员名没有服务器，走下面的IsFanName。
function FanList.IsFan(name)
    if not fanEnabled then return false end
    if type(name) ~= 'string' or name == '' then return false end
    if not FanList.Ready() then return false end
    local p = U1Donators.players

    if name:find('-', 1, true) then
        return p[name] ~= nil
    end

    local realm = FanList.MyRealm()

    return realm ~= nil and p[name .. '-' .. realm] ~= nil
end

-- 只按名字查：队员名不带服务器，进不到精确那一层。
-- 同名不同服会一起命中；粉丝图标只做提示，认错比漏掉代价小。
function FanList.IsFanName(name)
    if not fanEnabled then return false end
    if type(name) ~= 'string' or name == '' then return false end
    if not FanList.Ready() then return false end

    if not fanNameSet or not next(fanNameSet) then
        fanNameSet = {}

        for full in pairs(U1Donators.players) do
            local base = full:match('^([^-]+)') or full
            fanNameSet[base] = true
        end
    end

    local base = name:match('^([^-]+)') or name

    return fanNameSet[base] == true
end

-- 整队成员，全插件只在这里读成员表，别的地方都走它。
-- C_LFGList每次调用都新建一张表（约1.2KB），团本tooltip三十几号人，几处各读一遍会在悬停时堆出大量垃圾。
-- 走LfgService的出口，顺带做了secret清洗。
function FanList.GetMembers(activity)
    if type(activity) ~= 'table' then return nil end
    local numMembers
    if activity.GetNumMembers then numMembers = activity:GetNumMembers() end
    -- 缓存按成员版本号认，结果每刷新一次换一次号。别只比人数：换掉一个人人数不变，职业过滤和tooltip会拿到旧成员。
    -- 也别用revision：它不管成员，换人时可能不动。
    local rosterVersion = 0
    if activity.GetRosterVersion then rosterVersion = activity:GetRosterVersion() end
    local cached = memberCache[activity]
    if cached and cached.rosterVersion == rosterVersion and cached.rows then return cached.rows end
    local resultID
    if activity.GetID then resultID = activity:GetID() end
    local rows = {}
    local svc = GetLfgService()

    if not (resultID and numMembers and numMembers > 0) then
        return rows
    end

    local complete = true

    for i = 1, numMembers do
        -- 第5个是队长标记（成员列要画皇冠），第6个是名字（粉丝判定用），第7个是逃跑者标记（提示框用）。
        local role, class, classLocalized, specLocalized, isLeader, name, isLeaver =
            svc:GetSearchResultMemberInfo(resultID, i)
        -- 读不到的成员也要占住下标：过滤器按roles[i]按位取人，中间少一条后面全错位。
        rows[i] = classLocalized and {
            role = role,
            class = class,
            classLocalized = classLocalized,
            specLocalized = specLocalized,
            isLeader = isLeader and true or nil,
            name = name,
            isLeaver = isLeaver and true or nil,
        } or false

        if not rows[i] then
            complete = false
        end
    end

    -- 受限场景（副本、战斗）里成员表是secret，读出来全是false，这种残缺结果别进缓存：
    -- 受限期间版本号不变，缓存会一直命中，离开受限后tooltip成员行还是空的，职业过滤也认不出职业。
    if complete then
        memberCache[activity] = { rosterVersion = rosterVersion, rows = rows, readAt = GetTime(), nameTries = 0 }
    end

    return rows
end

-- 名字补读。成员表每人的职业都读到了就进缓存，但个别人的名字暴雪那一刻可能还没给（nil）；
-- 缓存按成员版本号认，这条结果没再刷新之前一直命中，那几个名字就一直是空的，粉丝图标要等下一次刷新才出来。
-- 只补名字、只补缺的那几个人，补到了写回缓存里那一行（名字只会从无到有，别的字段不动）。
-- 刚读的那一帧不补（同一帧再问暴雪还是空的）；同一个版本号最多补NAME_RETRY_MAX次，名字一直不给也不会每次重画都去读。
local NAME_RETRY_MAX = 3

local function FillMissingNames(activity, rows)
    local cached = memberCache[activity]

    if not cached or cached.rows ~= rows or cached.nameTries >= NAME_RETRY_MAX or cached.readAt == GetTime() then
        return
    end

    local resultID = activity.GetID and activity:GetID()
    if not resultID then return end
    local svc
    local missing = false

    for i = 1, #rows do
        local row = rows[i]

        if type(row) == 'table' and row.name == nil then
            svc = svc or GetLfgService()
            local _, _, _, _, _, name = svc:GetSearchResultMemberInfo(resultID, i)

            if name then
                row.name = name
            else
                missing = true
            end
        end
    end

    -- 一个都不缺就不算一次，以后也不用再扫；还缺才记次数。
    if svc then
        cached.nameTries = missing and cached.nameTries + 1 or NAME_RETRY_MAX
    else
        cached.nameTries = NAME_RETRY_MAX
    end
end

-- 成员名字，原样给出去，粉丝判定要“名字-服务器”才精确。
-- 别退成classLocalized：会拿“术士”这种职业名去查名单，名单里正好有同名的人，带术士的队伍全被认成有粉丝。
function FanList.GetMemberNames(activity)
    local rows = FanList.GetMembers(activity)
    if not rows then return nil end
    FillMissingNames(activity, rows)
    local names = {}

    for i = 1, #rows do
        local row = rows[i]
        -- 读不到的成员是false，跳过。
        if type(row) == 'table' and type(row.name) == 'string' and row.name ~= '' then
            names[#names + 1] = row.name
        end
    end

    return names
end

-- tooltip里“粉丝：xxx”那行，显示时不带服务器。
function FanList.GetFanNamesText(activity)
    if not fanEnabled or not FanList.Ready() then return nil end
    local names = FanList.GetMemberNames(activity)
    local leader = activity and activity.GetLeader and activity:GetLeader()
    local hit, seen

    local function add(full, nameOnly)

        if type(full) ~= 'string' or full == '' then
            return
        end

        local matched = nameOnly and FanList.IsFanName(full) or FanList.IsFan(full)

        if not matched then
            return
        end

        local dash = full:find('-', 1, true)
        local short = dash and full:sub(1, dash - 1) or full
        seen = seen or {}

        if seen[short] then
            return
        end

        seen[short] = true
        hit = hit and (hit .. ', ' .. short) or short
    end

    if names then
        for i = 1, #names do
            add(names[i], true)
        end
    end

    add(leader)

    return hit
end
