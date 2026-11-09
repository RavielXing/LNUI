local addon = LibStub('AceAddon-3.0'):GetAddon('MeetingStone')
local FanList = {}
addon.FanList = FanList

local lfgService
local function GetLfgService()
    if not lfgService then
        lfgService = addon:GetModule('LfgService')
    end
    return lfgService
end

local memberCache = setmetatable({}, {__mode = 'k'})

local fanNameSet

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

local LAONONG_ADDON = '!!!163UI!!!'
local fanEnabled = type(U1Donators) == 'table' or C_AddOns.IsAddOnLoaded(LAONONG_ADDON) and true or false
local enableListeners = {}

function FanList.Enabled()
    return fanEnabled
end

function FanList.OnEnabled(fn)
    if fanEnabled then
        fn()
    else
        enableListeners[#enableListeners + 1] = fn
    end
end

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
    wipe(memberCache)
    fanNameSet = nil
end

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


function FanList.GetMembers(activity)
    if type(activity) ~= 'table' then return nil end
    local numMembers
    if activity.GetNumMembers then numMembers = activity:GetNumMembers() end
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
        local role, class, classLocalized, specLocalized, isLeader, name, isLeaver =
            svc:GetSearchResultMemberInfo(resultID, i)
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
    if complete then
        memberCache[activity] = { rosterVersion = rosterVersion, rows = rows, readAt = GetTime(), nameTries = 0 }
    end
    return rows
end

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
    if svc then
        cached.nameTries = missing and cached.nameTries + 1 or NAME_RETRY_MAX
    else
        cached.nameTries = NAME_RETRY_MAX
    end
end

function FanList.GetMemberNames(activity)
    local rows = FanList.GetMembers(activity)
    if not rows then return nil end
    FillMissingNames(activity, rows)
    local names = {}
    for i = 1, #rows do
        local row = rows[i]
        if type(row) == 'table' and type(row.name) == 'string' and row.name ~= '' then
            names[#names + 1] = row.name
        end
    end
    return names
end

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
