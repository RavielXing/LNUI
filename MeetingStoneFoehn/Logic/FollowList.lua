BuildEnv(...)

FollowList = {}

local NOTE_MAX_BYTES = 255

local function listOf()
    local db = MEETINGSTONE_UI_DB
    local list = db and db.FOLLOW_LIST
    if type(list) ~= 'table' then
        list = {}
        if db then
            db.FOLLOW_LIST = list
        end
    end
    if type(list.n) ~= 'table' or type(list.tm) ~= 'table' then
        list.n, list.tm = {}, {}
    end
    return list
end

local followMap
local revision = 0

local function GetMap()
    if followMap then
        return followMap
    end
    followMap = {}
    local names = listOf().n
    for i = 1, #names do
        local name = names[i]
        if type(name) == 'string' and name ~= '' then
            followMap[name] = true
        end
    end
    return followMap
end

local function Changed()
    followMap = nil
    revision = revision + 1
    Addon:SendMessage('MEETINGSTONE_FOLLOW_CHANGED')
end

function FollowList.GetRevision()
    return revision
end

function FollowList.IsFollowed(name)
    if type(name) ~= 'string' or issecretvalue(name) or name == '' then
        return false
    end
    local key = Profile:BlockKey(name)
    return key ~= nil and GetMap()[key] == true
end

local function Log(msg)
    if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
        Addon:GetModule('System'):Log(msg)
    end
end

function FollowList.Follow(name)
    if type(name) ~= 'string' or issecretvalue(name) then
        return false
    end
    local key = Profile:BlockKey(name)
    if not key then
        return false
    end
    if GetMap()[key] then
        Log(L['已在白名单中：'] .. key)
        return false
    end
    local note
    local blocked = Profile:BlockedNames(name)
    if blocked then
        for stored in pairs(blocked) do
            local n = Profile:GetBlockNote(stored)
            if type(n) == 'string' and n ~= '' then
                note = n
                break
            end
        end
        Profile:Unblock(blocked)
        Log(format(L['已从黑名单移出（改为白名单）：%s'], key))
    end
    local list = listOf()
    tinsert(list.n, 1, key)
    tinsert(list.tm, 1, date('%y%m%d%H%M'))
    if type(list.nt) == 'table' then
        list.nt[key] = nil
    end
    Log(format(L['已加入白名单：%s'], key))
    Changed()
    if note then
        FollowList.SetNote(key, note)
    end
    return true
end

function FollowList.YieldToBlock(name)
    if not FollowList.IsFollowed(name) then
        return nil
    end
    local key = Profile:BlockKey(name)
    local note = FollowList.GetNote(key)
    FollowList.Unfollow({ [key] = true })
    Log(format(L['已移出白名单（移入黑名单）：%s'], key))
    return note
end

local RECONCILE_SHOW = 5

function FollowList.Reconcile()
    local names = listOf().n
    local moved, shown, count = {}, {}, 0
    for i = 1, #names do
        local name = names[i]
        local blocked = type(name) == 'string' and name ~= '' and Profile:BlockedNames(name)
        if blocked and not moved[name] then
            moved[name] = true
            count = count + 1
            if count <= RECONCILE_SHOW then
                shown[count] = name
            end
            local note = FollowList.GetNote(name)
            if note ~= '' then
                for stored in pairs(blocked) do
                    if Profile:GetBlockNote(stored) == '' then
                        Profile:SetBlockNote(stored, note)
                    end
                    break
                end
            end
        end
    end
    if count == 0 then
        return 0
    end
    FollowList.Unfollow(moved)
    local text = table.concat(shown, '、')
    if count > RECONCILE_SHOW then
        text = text .. '…'
    end
    Addon:GetModule('System'):Log(format(L['白名单和黑名单里都有的%d人按黑名单保留，已移出白名单：%s'], count, text))
    return count
end

function FollowList.Unfollow(set)
    local list = listOf()
    local outNames, outTimes = {}, {}
    local removed = 0
    for i = 1, #list.n do
        local name = list.n[i]
        if set[name] then
            removed = removed + 1
        else
            outNames[#outNames + 1] = name
            outTimes[#outTimes + 1] = list.tm[i] or ''
        end
    end
    if removed == 0 then
        return 0
    end
    list.n, list.tm = outNames, outTimes
    if type(list.nt) == 'table' then
        for name in pairs(set) do
            list.nt[name] = nil
        end
        if next(list.nt) == nil then
            list.nt = nil
        end
    end
    Changed()
    return removed
end

function FollowList.UnfollowName(name)
    local key = type(name) == 'string' and not issecretvalue(name) and Profile:BlockKey(name)
    if not key then
        return 0
    end
    return FollowList.Unfollow({ [key] = true })
end

function FollowList.GetNum()
    return #listOf().n
end

function FollowList.GetEntry(index)
    local list = listOf()
    local name = list.n[index]
    local t = list.tm[index]
    local timeText = ''
    if type(t) == 'string' and #t == 10 then
        timeText = '20' .. t:sub(1, 2) .. '-' .. t:sub(3, 4) .. '-' .. t:sub(5, 6) .. ' ' .. t:sub(7, 8) .. ':' .. t:sub(9, 10)
    end
    return name, timeText
end

function FollowList.SplitName(name)
    if type(name) ~= 'string' then
        return '', ''
    end
    local base, realm = name:match('^([^-]+)%-(.+)$')
    if not base then
        return name, ''
    end
    return base, realm
end

function FollowList.GetNote(name)
    local notes = listOf().nt
    local note = type(name) == 'string' and type(notes) == 'table' and notes[name] or nil
    return type(note) == 'string' and note or ''
end

function FollowList.SetNote(name, text)
    if type(name) ~= 'string' or not GetMap()[name] then
        return false
    end
    if issecretvalue(text) or type(text) ~= 'string' then
        return false
    end
    text = text:match('^%s*(.-)%s*$')
    local truncated = #text > NOTE_MAX_BYTES
    text = Profile.TruncateNote(text, NOTE_MAX_BYTES)
    local list = listOf()
    if text == '' then
        if type(list.nt) == 'table' then
            list.nt[name] = nil
            if next(list.nt) == nil then
                list.nt = nil
            end
        end
        return true, truncated
    end
    if type(list.nt) ~= 'table' then
        list.nt = {}
    end
    list.nt[name] = text
    return true, truncated
end

FollowList.NOTE_MAX_BYTES = NOTE_MAX_BYTES
FollowList.MARK = '|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:12:12|t'
