BuildEnv(...)

-- 好友名表（角色好友、在线战网好友、公会成员），给IsFriendOfLeader判队长是不是熟人。
-- 用到时才建，名单变了就丢掉；集合真变了才让列表重排。
local friendNameCache = nil
-- 上一次好友事件建出来的那份名表，下次事件拿新建的跟它逐键比，判名单变没变。
-- 只认事件这条路建的：用到时现建的（ensureFriendCache）不算，丢缓存时它也一起丢，下一次事件一律算变了。
local friendCacheLast = nil

-- 三段都可能被暴雪API变动打断，所以先往临时表里填，三段都成了才认。
-- 失败时返回nil，别返回半成品：半份缓存会被当成完整的，再也重建不了。
local function buildFriendCache()
    local cache = {}
    -- 角色好友：12.0起GetNumFriends、GetFriendInfo没了，走C_FriendList。
    local okFriends = pcall(function()
        local nf = C_FriendList.GetNumFriends and C_FriendList.GetNumFriends() or 0
        for i = 1, nf do
            local info = C_FriendList.GetFriendInfoByIndex and C_FriendList.GetFriendInfoByIndex(i)
            local n = info and (info.name or info[1])
            if n then cache[NormalizePlayerName(Ambiguate(n, 'none'))] = true end
        end
    end)
    -- 战网好友的当前角色。官方入口是C_BattleNet.GetFriendAccountInfo(i)，角色名在gameAccountInfo里（12.1仍是这套）。
    -- 各版本客户端来回改过，所以挨个试，哪个在用哪个，全不认识就当收不到。
    local function bnetFriendCharacter(acc)
        local game = acc and acc.gameAccountInfo
        if game then
            -- 这个realmName跟本服GetNormalizedRealmName()不保证逐字一样（NormalizePlayerName只去空格，连字符、撇号不管）。
            -- 国服没见过对不上的，真遇到战网好友的蓝标不亮先查这儿。
            local name, realm = game.characterName, game.realmName
            if name and name ~= '' and realm and realm ~= '' then
                return name .. '-' .. realm
            end
            if name and name ~= '' then
                return name
            end
        end
        -- 老字段：有的是5号位给toonID，再拿BNGetToonInfo换名字。
        local toonID = acc and (acc.toonID or (acc[5]))
        if toonID and BNGetToonInfo then
            local _, n = BNGetToonInfo(toonID)
            if n then return n end
        end
    end

    local okBattleNet = pcall(function()
        -- 人数是BNGetNumFriends的第一个返回值，暴雪好友列表也这么取（12.1.5没有C_BattleNet.GetNumFriends）。
        local bn = BNGetNumFriends() or 0
        for i = 1, bn do
            local acc
            if C_BattleNet.GetFriendAccountInfo then
                acc = C_BattleNet.GetFriendAccountInfo(i)
            elseif C_BattleNet.GetFriendInfo then
                acc = C_BattleNet.GetFriendInfo(i)
            elseif BNGetFriendInfo then
                acc = BNGetFriendInfo(i)
            end
            -- 只记在线角色：离线好友没有当前角色可对。
            local online = true
            if acc and acc.gameAccountInfo and acc.gameAccountInfo.isOnline ~= nil then
                online = acc.gameAccountInfo.isOnline
            end
            -- 别的魔兽项目（怀旧、经典）的在线角色不参与正式服的好友判定。
            -- 这两个字段不是每个客户端版本都有，取不到就不筛。
            local game = acc and acc.gameAccountInfo
            if game then
                if game.clientProgram and Enum and Enum.BNetClientProgram
                    and game.clientProgram ~= Enum.BNetClientProgram.WoW then
                    online = false
                end
                if game.wowProjectID and WOW_PROJECT_ID and game.wowProjectID ~= WOW_PROJECT_ID then
                    online = false
                end
            end
            if online then
                local full = bnetFriendCharacter(acc)
                if full then
                    cache[NormalizePlayerName(full)] = true
                end
            end
        end
    end)
    -- 同公会：人数取GetNumGuildMembers，暴雪日历、邮件也这么取（12.1.5没有C_GuildInfo.GetNumGuildMembers）。
    -- 名单那步照旧两个都试：C_GuildInfo.GetGuildRosterInfo文档里没有，全局GetGuildRosterInfo暴雪自己也不调，没法对照。
    local okGuild = pcall(function()
        if not IsInGuild() then return end
        local total = GetNumGuildMembers() or 0
        for i = 1, total do
            local name
            if C_GuildInfo.GetGuildRosterInfo then
                name = C_GuildInfo.GetGuildRosterInfo(i)
            elseif GetGuildRosterInfo then
                name = GetGuildRosterInfo(i)
            end
            if name then cache[NormalizePlayerName(Ambiguate(name, 'none'))] = true end
        end
    end)
    if okFriends and okBattleNet and okGuild then
        return cache
    end
end

-- 建失败时记个时间：持续出错期间一次刷新几百个活动都会来问，每次都把好友、战网、公会整段重扫太亏。
-- 5秒内不重试，过了照旧重试。
local friendCacheFailedAt
local function ensureFriendCache()
    if friendNameCache then return end
    local now = GetTime()
    if friendCacheFailedAt and now - friendCacheFailedAt < 5 then return end
    local cache = buildFriendCache()
    if cache then
        friendNameCache = cache
        friendCacheFailedAt = nil
    else
        friendCacheFailedAt = now
    end
end

-- 两份名表是不是同一个集合（名表的值都是true）。好友集合真变了才需要重排：大公会里GUILD_ROSTER_UPDATE很频繁，
-- 大多数时候名单没变，每次都清缓存再全量重排（所有活动重算排序键、重画整屏）太亏。
-- 逐键比，不排序拼串：千人公会拼一次就是几十KB的串，还要常驻一份。
local function sameNameSet(a, b)
    if not b then
        return false
    end
    local n = 0
    for name in pairs(a) do
        if not b[name] then
            return false
        end
        n = n + 1
    end
    for _ in pairs(b) do
        n = n - 1
    end
    return n == 0
end

-- 好友变动：几百毫秒内的多次事件合并成一次，名单没变就不重排。
-- 战网那三个事件也要收：BN_FRIEND_LIST_SIZE_CHANGED只在人数变时来，好友上下线、换角色都不触发，
-- 没公会的玩家（收不到GUILD_ROSTER_UPDATE）会一直拿着登录时那份名表。
local friendInvalidatePending = false
local cacheCleaner = CreateFrame('Frame')
cacheCleaner:RegisterEvent('FRIENDLIST_UPDATE')
cacheCleaner:RegisterEvent('BN_FRIEND_LIST_SIZE_CHANGED')
cacheCleaner:RegisterEvent('BN_FRIEND_INFO_CHANGED')
cacheCleaner:RegisterEvent('BN_FRIEND_ACCOUNT_ONLINE')
cacheCleaner:RegisterEvent('BN_FRIEND_ACCOUNT_OFFLINE')
cacheCleaner:RegisterEvent('GUILD_ROSTER_UPDATE')
cacheCleaner:SetScript('OnEvent', function(self)
    if friendInvalidatePending then
        return
    end
    -- 面板没开、列表也没建时别在这重建名表：一轮要遍历好友、战网、整个公会再逐键比一遍，
    -- 千人公会一次就是几十到上百KB垃圾，结果没人用。只丢掉缓存和上一份名表，等IsFriendOfLeader用到时再建。
    if not (BrowsePanel and BrowsePanel.ActivityList and MainPanel and MainPanel:IsVisible()) then
        friendNameCache = nil
        friendCacheLast = nil
        return
    end
    friendInvalidatePending = true
    C_Timer.After(0.5, function()
        friendInvalidatePending = false
        local fresh = buildFriendCache()
        if not fresh then
            -- 这次建不出来（接口临时不可用）：不认这份，也不重排，等下次事件。
            return
        end
        local changed = not sameNameSet(fresh, friendCacheLast)
        friendCacheLast = fresh
        friendNameCache = fresh
        if changed then
            InvalidateActivitySort()
        else
            -- 名单没变就不重排，但"队里有没有好友"还得刷一遍：新加的好友可能本来就在公会名单里，
            -- 集合不变，只看集合会漏掉（蓝标不出来）。这一步很便宜，每个活动只看一次队长名。
            local list2 = LfgService and LfgService:GetActivityList()
            if list2 then
                for i = 1, #list2 do
                    local activity = list2[i]
                    if type(activity) == 'table' and activity.RefreshFriendFlag then
                        activity:RefreshFriendFlag(fresh)
                    end
                end
            end
        end
    end)
end)

-- 好友状态变了要重排，三件事缺一件就是好友队不置顶，或者排了序没重画：重算每支队伍的"队里有好友"
-- （只单向置真，原因见Activity:RefreshFriendFlag）；清掉活动对象和视图层的排序键缓存；
-- 走Refresh()别直接Update()，好友身份不在变化令牌里，Update()会被挡住，行ID就指到别的队伍去了。
function InvalidateActivitySort()
    local list = BrowsePanel and BrowsePanel.ActivityList
    if not list then
        return
    end
    local activityList = LfgService and LfgService:GetActivityList()
    if activityList then
        for i = 1, #activityList do
            local activity = activityList[i]
            if type(activity) == 'table' and activity.UpdateSortValue then
                if activity.RefreshFriendFlag then
                    activity:RefreshFriendFlag(friendNameCache)
                end
                activity:UpdateSortValue()
            end
        end
    end
    list:InvalidateSortKeys()
    -- 受限场景里不重排：重排要逐行重画，成员列和过滤器都得现读队伍数据，正是secret报错的来源。
    if list:IsShown() and not Restriction:IsRestricted() then
        list:Refresh()
    end
end

-- 键规范跟buildFriendCache一致，都走NormalizePlayerName：队长名整名规范化后查，
-- 别截掉服务器，不然跨服好友和跨服公会成员永远查不到。
function IsFriendOfLeader(leaderFullName)
    local name = NormalizePlayerName(leaderFullName)
    if not name then return false end
    local ok = pcall(ensureFriendCache)
    if not ok then return false end
    -- 缓存没建成就当不是好友，下次调用会再试。
    return friendNameCache ~= nil and friendNameCache[name] == true
end
