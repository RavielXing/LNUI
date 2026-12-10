BuildEnv(...)
-- 关注队长（白名单）：只记名单、只做标记，不改排序、不自动邀请、不参与过滤。
-- 存档在MEETINGSTONE_UI_DB.FOLLOW_LIST，全账号一份，格式照屏蔽名单（BlockMeta.lua）：n是名字，tm是关注时间（yymmddhhmm），
-- 同下标是同一个人，新的插最前面；nt是玩家自己填的备注，按名字存（{ 名字 = 备注 }），没写过备注的人不占地方。
-- 名字一律存“名字-服务器”（Profile:BlockKey，跟屏蔽名单同一个键），换到别的服的角色上也不会认错人。
-- 跟屏蔽名单互斥：同一个人只能在一张名单里。关注时从黑名单拿掉（Follow），点名屏蔽时取消关注（YieldToBlock，
-- 由Profile:Block调），备注跟着人走；标题传染不碰关注的人（见BlockMeta.lua的Block）。老存档两边都有按屏蔽优先清（Reconcile）。
-- 名单变了发MEETINGSTONE_FOLLOW_CHANGED，浏览列表（标记）和名单页各自收了去刷。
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

-- 认人的表（名字 → true），过滤器不用它，只有浏览列表的队长列、提示框、右键菜单查。名单一改就整张重建（名单不长，改得也少）。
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

-- 名单版本号：名单页靠它认要不要重造行（勾选能留着），只增不减。改备注不算。
function FollowList.GetRevision()
    return revision
end

-- 队长是不是关注着的。名字读不到（nil、空串、secret）一律不是。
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

-- 关注一个人，返回这次是不是新加的。提示跟屏蔽一样受“显示屏蔽提示”管。
-- 这个人在黑名单里就先解除屏蔽（Profile:Unblock，存档和过滤用的内存表一起删、浏览列表收消息刷），
-- 黑名单上写过的备注带过来，再写进关注名单。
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

-- 点名屏蔽之前由Profile:Block调：这个人关注着就取消关注，返回关注时写的备注（没写过是空串），给黑名单接着用。
-- 没关注返回nil、什么都不动。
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

-- 老存档两张名单都有同一个人时清一次：屏蔽优先（留黑名单、取消关注）。
-- 两边都有只会是降级到不认关注名单的旧版本时屏蔽了关注的人，后做的是屏蔽，所以留屏蔽；看到的结果仍照旧藏掉。
-- 不静默丢：关注的备注在黑名单那边没写过就带过去；清了谁不管“显示屏蔽提示”开没开都提示一行。
-- 每次会话由Profile:RebuildBlockMaps（登录时）调一次，没有重叠就空转。返回清掉几个人。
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

-- 取消关注：set = { 名单里存的名字 = true }，返回删了几条。备注一起删。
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

-- 按名字取消关注（右键菜单用）：名字先换成名单里的键。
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

-- 第index条：名字（“名字-服务器”）、关注时间（“2026-11-01 20:30”）。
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

-- 名字拆成名字、服务器两段给名单页分列显示；没有服务器段（本服名当时没拿到）服务器那格空着。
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

-- 写备注：跟屏蔽名单的备注同一套规矩（去两头空白、空串清掉、超过上限按字截断），名单和版本号都不动。
-- 返回：写没写，第二个值为真表示截断过。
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
-- 浏览列表队长名前、提示框队长那行后面挂的标记（团队标记里的星星，跟“特殊”列的图标分开）。
FollowList.MARK = '|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:12:12|t'
