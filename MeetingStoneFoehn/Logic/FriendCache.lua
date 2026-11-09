BuildEnv(...)

local SEGMENTS = { 'friends', 'bnet', 'guild' }
local SEGMENT_OF_EVENT = {
    FRIENDLIST_UPDATE = 'friends',
    BN_FRIEND_LIST_SIZE_CHANGED = 'bnet',
    BN_FRIEND_INFO_CHANGED = 'bnet',
    BN_FRIEND_ACCOUNT_ONLINE = 'bnet',
    BN_FRIEND_ACCOUNT_OFFLINE = 'bnet',
    GUILD_ROSTER_UPDATE = 'guild',
}
local segments = nil
local segmentsFromEvent = false

local friendNameView = setmetatable({}, {
    __index = function(_, name)
        local s = segments
        if s and (s.friends[name] or s.bnet[name] or s.guild[name]) then
            return true
        end
    end,
})

local function buildFriends()
    local cache = {}
    local ok = pcall(function()
        local nf = C_FriendList.GetNumFriends and C_FriendList.GetNumFriends() or 0
        for i = 1, nf do
            local info = C_FriendList.GetFriendInfoByIndex and C_FriendList.GetFriendInfoByIndex(i)
            local n = info and (info.name or info[1])
            if n then cache[NormalizePlayerName(Ambiguate(n, 'none'))] = true end
        end
    end)
    if ok then
        return cache
    end
end

local function bnetFriendCharacter(acc)
    local game = acc and acc.gameAccountInfo
    if game then
        local name, realm = game.characterName, game.realmName
        if name and name ~= '' and realm and realm ~= '' then
            return name .. '-' .. realm
        end
        if name and name ~= '' then
            return name
        end
    end
    local toonID = acc and (acc.toonID or (acc[5]))
    if toonID and BNGetToonInfo then
        local _, n = BNGetToonInfo(toonID)
        if n then return n end
    end
end

local function buildBattleNet()
    local cache = {}
    local ok = pcall(function()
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
            local online = true
            if acc and acc.gameAccountInfo and acc.gameAccountInfo.isOnline ~= nil then
                online = acc.gameAccountInfo.isOnline
            end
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
    if ok then
        return cache
    end
end

local function buildGuild()
    local cache = {}
    local ok = pcall(function()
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
    if ok then
        return cache
    end
end

local BUILDERS = { friends = buildFriends, bnet = buildBattleNet, guild = buildGuild }

local function buildAllSegments()
    local fresh = {}
    for _, seg in ipairs(SEGMENTS) do
        local set = BUILDERS[seg]()
        if not set then
            return
        end
        fresh[seg] = set
    end
    return fresh
end

local friendCacheFailedAt
local function ensureFriendCache()
    if segments then return end
    local now = GetTime()
    if friendCacheFailedAt and now - friendCacheFailedAt < 5 then return end
    local fresh = buildAllSegments()
    if fresh then
        segments = fresh
        segmentsFromEvent = false
        friendCacheFailedAt = nil
    else
        friendCacheFailedAt = now
    end
end

local function inOtherSegments(seg, name)
    for _, other in ipairs(SEGMENTS) do
        if other ~= seg and segments[other][name] then
            return true
        end
    end
    return false
end

local function unionChanged(seg, old, new)
    for name in pairs(new) do
        if not old[name] and not inOtherSegments(seg, name) then
            return true
        end
    end
    for name in pairs(old) do
        if not new[name] and not inOtherSegments(seg, name) then
            return true
        end
    end
    return false
end

local dirtySegments = {}

local function rebuildDirtySegments()
    if not segments then
        local fresh = buildAllSegments()
        if not fresh then
            return nil
        end
        segments = fresh
        wipe(dirtySegments)
        return true
    end
    if not dirtySegments.guild and next(segments.guild) and not IsInGuild() then
        dirtySegments.guild = true
    end
    local changed, applied = not segmentsFromEvent, false
    for _, seg in ipairs(SEGMENTS) do
        if dirtySegments[seg] then
            local set = BUILDERS[seg]()
            if set then
                if not changed and unionChanged(seg, segments[seg], set) then
                    changed = true
                end
                segments[seg] = set
                dirtySegments[seg] = nil
                applied = true
            end
        end
    end
    if not applied then
        return nil
    end
    return changed
end

local friendInvalidatePending = false
local cacheCleaner = CreateFrame('Frame')
cacheCleaner:RegisterEvent('FRIENDLIST_UPDATE')
cacheCleaner:RegisterEvent('BN_FRIEND_LIST_SIZE_CHANGED')
cacheCleaner:RegisterEvent('BN_FRIEND_INFO_CHANGED')
cacheCleaner:RegisterEvent('BN_FRIEND_ACCOUNT_ONLINE')
cacheCleaner:RegisterEvent('BN_FRIEND_ACCOUNT_OFFLINE')
cacheCleaner:RegisterEvent('GUILD_ROSTER_UPDATE')
cacheCleaner:SetScript('OnEvent', function(self, event)
    local seg = SEGMENT_OF_EVENT[event]
    if seg then
        dirtySegments[seg] = true
    else
        for _, s in ipairs(SEGMENTS) do
            dirtySegments[s] = true
        end
    end
    if friendInvalidatePending then
        return
    end
    if not (BrowsePanel and BrowsePanel.ActivityList and MainPanel and MainPanel:IsVisible()) then
        segments = nil
        segmentsFromEvent = false
        wipe(dirtySegments)
        return
    end
    friendInvalidatePending = true
    C_Timer.After(0.5, function()
        friendInvalidatePending = false
        local changed = rebuildDirtySegments()
        if changed == nil then
            return
        end
        segmentsFromEvent = true
        if changed then
            InvalidateActivitySort()
        else
            local list2 = LfgService and LfgService:GetActivityList()
            if list2 then
                for i = 1, #list2 do
                    local activity = list2[i]
                    if type(activity) == 'table' and activity.RefreshFriendFlag then
                        activity:RefreshFriendFlag(friendNameView)
                    end
                end
            end
        end
    end)
end)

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
                if activity.RefreshFriendFlag and segments then
                    activity:RefreshFriendFlag(friendNameView)
                end
                activity:UpdateSortValue()
            end
        end
    end
    list:InvalidateSortKeys()
    if list:IsShown() and not Restriction:IsRestricted() then
        list:Refresh()
    end
end

function IsFriendOfLeader(leaderFullName)
    local name = NormalizePlayerName(leaderFullName)
    if not name then return false end
    local ok = pcall(ensureFriendCache)
    if not ok then return false end
    return segments ~= nil and friendNameView[name] == true
end
