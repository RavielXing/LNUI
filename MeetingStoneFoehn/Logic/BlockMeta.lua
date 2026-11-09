BuildEnv(...)


local addon = LibStub('AceAddon-3.0'):GetAddon('MeetingStone')
local Profile = addon:GetModule('Profile')

local BLOCK_TITLE  = 1
local BLOCK_LEADER = 2
local BLOCK_RECENT = 3
local BLOCK_LEGACY = 0

Profile.BLOCK_TITLE, Profile.BLOCK_LEADER = BLOCK_TITLE, BLOCK_LEADER
Profile.BLOCK_RECENT, Profile.BLOCK_LEGACY = BLOCK_RECENT, BLOCK_LEGACY

local BLOCK_DEP = {
    [BLOCK_TITLE]  = '由指定标题传染屏蔽',
    [BLOCK_LEADER] = '由指定队长名屏蔽',
    [BLOCK_RECENT] = '从最近玩友屏蔽',
    [BLOCK_LEGACY] = '旧数据结构转化',
}

local BLOCK_DEP_KIND = {}
for kind, text in pairs(BLOCK_DEP) do
    BLOCK_DEP_KIND[text] = kind
end

local blockKeyCache = NewBoundedCache(500)

local function BlockKey(name)
    if type(name) ~= 'string' or name == '' then
        return nil
    end
    local key = blockKeyCache[name]
    if key then
        return key
    end
    key = NormalizePlayerName(name)
    if key and key:find('-', 1, true) then
        blockKeyCache[name] = key
    end
    return key
end

local function listOf()
    local db = MEETINGSTONE_UI_DB
    local list = db and db.IGNORE_LIST
    if type(list) ~= 'table' then
        list = {}
        if db then
            db.IGNORE_LIST = list
        end
    end
    return list
end

local orderedCache, orderedCacheRev

local function orderedEntries()
    local rev = Profile.blockRevision
    if orderedCache and orderedCacheRev == rev then
        return orderedCache
    end
    local names = listOf().n
    local ordered = {}
    if type(names) == 'table' then
        for i, name in pairs(names) do
            if type(i) == 'number' and type(name) == 'string' and name ~= '' then
                ordered[#ordered + 1] = { index = i, name = name }
            end
        end
        table.sort(ordered, function(a, b) return a.index < b.index end)
    end
    orderedCache, orderedCacheRev = ordered, rev
    return ordered
end

local function entryAt(index)
    if type(index) ~= 'number' or index < 1 then
        return nil
    end
    local e = orderedEntries()[index]
    if not e then
        return nil
    end
    return e.name, e.index
end

local function forEachName(fn)
    local ordered = orderedEntries()
    for i = 1, #ordered do
        fn(ordered[i].name, ordered[i].index)
    end
    return #ordered
end

local function packBlockTime(t)
    if type(t) ~= 'string' then
        return ''
    end
    local y, mo, d, h, mi = t:match('^(%d%d%d%d)-(%d%d)-(%d%d) (%d%d):(%d%d)$')
    if not y then
        return ''
    end
    return y:sub(3) .. mo .. d .. h .. mi
end

local function unpackBlockTime(t)
    if type(t) ~= 'string' or #t ~= 10 then
        return ''
    end
    return '20' .. t:sub(1, 2) .. '-' .. t:sub(3, 4) .. '-' .. t:sub(5, 6) .. ' ' .. t:sub(7, 8) .. ':' .. t:sub(9, 10)
end

local function blockKind(t, dep)
    local kind = dep and BLOCK_DEP_KIND[dep]
    if kind then
        return kind
    end
    if t == BLOCK_TITLE then
        return BLOCK_TITLE
    end
    if t == BLOCK_LEADER then
        return BLOCK_LEADER
    end
    return BLOCK_LEGACY
end

local function plainKind(kind)
    if kind == nil then
        return BLOCK_LEADER
    end
    if kind == BLOCK_TITLE or kind == BLOCK_LEADER or kind == BLOCK_RECENT then
        return kind
    end
    return BLOCK_LEGACY
end

local kindRepaired = false
local function RepairLegacyKinds()
    if kindRepaired then
        return
    end
    local list = listOf()
    local names, kinds = list.n, list.kd
    if type(names) ~= 'table' or type(kinds) ~= 'table' then
        return
    end
    kindRepaired = true
    for i in pairs(names) do
        if kinds[i] == BLOCK_LEGACY then
            kinds[i] = BLOCK_LEADER
        end
    end
end

local function fastListOK(list, names, times, kinds, len)
    if not (len > 0 and type(times) == 'table' and #times == len
        and type(kinds) == 'table' and #kinds == len) then
        return false
    end
    if list[1] ~= nil or (MEETINGSTONE_UI_DB and MEETINGSTONE_UI_DB.filters) then
        return false
    end
    local count = 0
    local ok = true
    for _, name in pairs(names) do
        count = count + 1
        if type(name) ~= 'string' or name == '' then
            ok = false
            break
        end
    end
    return ok and count == len
end

local NOTE_MAX_BYTES = 255

local function PruneNotes(self, notes)
    if type(notes) ~= 'table' then
        return nil
    end
    for name, note in pairs(notes) do
        if type(name) ~= 'string' or not self.blockMap[name] or type(note) ~= 'string' or note == '' then
            notes[name] = nil
        end
    end
    return next(notes) ~= nil and notes or nil
end

local function NormBlockList(self)
    local db = MEETINGSTONE_UI_DB
    local list = db.IGNORE_LIST
    if type(list) ~= 'table' then
        list = {}
        db.IGNORE_LIST = list
    end

    self.blockMap = {}
    if self.blockRevision == nil then
        self.blockRevision = 0
    end

    local names, times, kinds = list.n, list.tm, list.kd
    local notes = list.nt
    list.nt = nil
    local len = type(names) == 'table' and #names or 0
    if fastListOK(list, names, times, kinds, len) then
        RepairLegacyKinds()
        for _, name in pairs(names) do
            self.blockMap[name] = true
        end
        list.nt = PruneNotes(self, notes)
        return
    end

    local out, num = {}, 0
    local function take(name, t, kind)
        if type(name) ~= 'string' or name == '' or self.blockMap[name] then
            return
        end
        self.blockMap[name] = kind
        num = num + 1
        out[num] = { name = name, time = t, kind = kind }
    end

    if type(names) == 'table' then
        for i, name in pairs(names) do
            if type(i) == 'number' then
                local t = type(times) == 'table' and times[i] or ''
                local raw = type(kinds) == 'table' and kinds[i] or nil
                take(name, t, plainKind(raw))
            end
        end
    end
    for _, entry in pairs(list) do
        if type(entry) == 'table' and entry.leader then
            take(entry.leader, packBlockTime(entry.time), blockKind(entry.t, entry.dep))
        end
    end
    if db.filters then
        for name, t in pairs(db.filters) do
            take(name, packBlockTime(t), BLOCK_LEGACY)
        end
        db.filters = nil
    end

    table.sort(out, function(a, b)
        if a.time == b.time then
            return a.name < b.name
        end
        return (a.time or '') > (b.time or '')
    end)

    wipe(list)
    list.n, list.tm, list.kd = {}, {}, {}
    for i = 1, num do
        list.n[i], list.tm[i], list.kd[i] = out[i].name, out[i].time, out[i].kind
    end
    list.nt = PruneNotes(self, notes)
    RepairLegacyKinds()
    orderedCache = nil
end

local function GetBlockNum(self)
    return #orderedEntries()
end

local function GetBlockLeader(self, index)
    return (entryAt(index))
end

local function GetBlockTimeText(self, index)
    local _, rawIndex = entryAt(index)
    local times = listOf().tm
    return unpackBlockTime(rawIndex and type(times) == 'table' and times[rawIndex] or '')
end

local function GetBlockKind(self, index)
    local _, rawIndex = entryAt(index)
    local kinds = listOf().kd
    local kind = rawIndex and type(kinds) == 'table' and kinds[rawIndex] or nil
    if kind == nil then
        return BLOCK_LEADER
    end
    return kind
end

local function GetBlockDep(self, index)
    return BLOCK_DEP[self:GetBlockKind(index)] or BLOCK_DEP[BLOCK_LEGACY]
end

local function GetBlockRevision(self)
    return self.blockRevision
end

local function addBlock(self, name, kind)
    local list = listOf()
    local key = BlockKey(name)
    if not key or self.blockMap[key] or self.blockMap[name] then
        return false
    end
    local base, realm = key:match('^([^-]+)%-(.+)$')
    local myRealm = GetNormalizedRealmName()
    if base and realm == myRealm and self.blockMap[base] then
        return false
    end
    name = key
    if type(list.n) ~= 'table' then
        list.n, list.tm, list.kd = {}, {}, {}
    end
    self.blockMap[name] = kind
    if type(list.nt) == 'table' then
        list.nt[name] = nil
    end
    tinsert(list.n, 1, name)
    tinsert(list.tm, 1, date('%y%m%d%H%M'))
    tinsert(list.kd, 1, kind)
    self.blockRevision = (self.blockRevision or 0) + 1
    orderedCache = nil
    return true
end

local function AddBlockTitle(self, name)
    return addBlock(self, name, BLOCK_TITLE)
end

local function AddBlockLeader(self, name)
    return addBlock(self, name, BLOCK_LEADER)
end

local function AddBlockRecent(self, name)
    return addBlock(self, name, BLOCK_RECENT)
end

local function Log(msg)
    addon:GetModule('System'):Log(msg)
end

local function LogBlockResult(self, isNew, what, name)
    if not name or name == '' or not MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
        return
    end
    if isNew then
        Log(format(L['已屏蔽%s：%s'], what, name))
    else
        Log(L['已在屏蔽名单中：'] .. name)
    end
end

local function DelBlocks(self, set)
    local list = listOf()
    local names = type(list.n) == 'table' and list.n
    local times = type(list.tm) == 'table' and list.tm
    local kinds = type(list.kd) == 'table' and list.kd
    local removed = 0
    if not names then
        return removed
    end
    for i = 1, #names do
        if set[names[i]] then
            self.blockMap[names[i]] = nil
            removed = removed + 1
        end
    end
    if removed > 0 then
        local notes = type(list.nt) == 'table' and list.nt or nil
        local outNames, outTimes, outKinds = {}, {}, {}
        for i = 1, #names do
            local name = names[i]
            if not set[name] then
                outNames[#outNames + 1] = name
                outTimes[#outTimes + 1] = times and times[i] or ''
                outKinds[#outKinds + 1] = kinds and kinds[i] or BLOCK_LEADER
            end
        end
        wipe(list)
        list.n, list.tm, list.kd = outNames, outTimes, outKinds
        if notes then
            for name in pairs(set) do
                notes[name] = nil
            end
            list.nt = next(notes) ~= nil and notes or nil
        end
        orderedCache = nil
        self.blockRevision = (self.blockRevision or 0) + 1
    end
    return removed
end

local function GetBlockNote(self, leader)
    local notes = listOf().nt
    local note = type(leader) == 'string' and type(notes) == 'table' and notes[leader] or nil
    return type(note) == 'string' and note or ''
end

local function TruncateUtf8(text, maxBytes)
    if #text <= maxBytes then
        return text
    end
    local cut = maxBytes + 1
    while cut > 1 and text:byte(cut) >= 0x80 and text:byte(cut) < 0xC0 do
        cut = cut - 1
    end
    return text:sub(1, cut - 1)
end

local function SetBlockNote(self, leader, text)
    if type(leader) ~= 'string' or not self.blockMap or not self.blockMap[leader] then
        return false
    end
    if issecretvalue(text) or type(text) ~= 'string' then
        return false
    end
    text = text:match('^%s*(.-)%s*$')
    local truncated = #text > NOTE_MAX_BYTES
    text = TruncateUtf8(text, NOTE_MAX_BYTES)
    local list = listOf()
    if text == '' then
        if type(list.nt) == 'table' then
            list.nt[leader] = nil
            if next(list.nt) == nil then
                list.nt = nil
            end
        end
        return true, truncated
    end
    if type(list.nt) ~= 'table' then
        list.nt = {}
    end
    list.nt[leader] = text
    return true, truncated
end

local ignoreWithTitle, ignoreWithLeader, ignoreLeaderOnly = {}, {}, {}
local blockMapsBuilt = false

local function RebuildBlockMaps(self)
    blockMapsBuilt = true
    wipe(ignoreWithLeader)
    wipe(ignoreLeaderOnly)
    for i = 1, GetBlockNum(self) do
        local raw = GetBlockLeader(self, i)
        local name = BlockKey(raw)
        if name then
            local target = GetBlockKind(self, i) == BLOCK_TITLE and ignoreWithLeader or ignoreLeaderOnly
            target[name] = true
            if type(raw) == 'string' and raw ~= '' and raw ~= name then
                target[raw] = true
            end
        end
    end
end

local followReconciled = false

local function RebuildBlockMapsAndReconcile(self)
    RebuildBlockMaps(self)
    if not followReconciled then
        followReconciled = true
        FollowList.Reconcile()
    end
end

local function BlockedNames(self, name)
    local key = BlockKey(name)
    local map = self.blockMap
    if not key or not map then
        return nil
    end
    local set
    local function take(n)
        if map[n] then
            set = set or {}
            set[n] = true
        end
    end
    take(key)
    if name ~= key then
        take(name)
    end
    local base, realm = key:match('^([^-]+)%-(.+)$')
    if base and realm == GetNormalizedRealmName() then
        take(base)
    end
    return set
end

local function GetBlockMaps(self)
    return ignoreWithTitle, ignoreWithLeader, ignoreLeaderOnly
end

local function Block(self, name, kind, what)
    local key = BlockKey(name)
    if not key then
        return false
    end
    if kind ~= BLOCK_TITLE and kind ~= BLOCK_RECENT then
        kind = BLOCK_LEADER
    end
    if kind == BLOCK_TITLE and FollowList.IsFollowed(name) then
        return false
    end
    if not blockMapsBuilt then
        RebuildBlockMapsAndReconcile(self)
    end
    local followNote
    if kind ~= BLOCK_TITLE then
        followNote = FollowList.YieldToBlock(name)
    end
    if kind == BLOCK_TITLE then
        ignoreWithLeader[key] = true
    else
        ignoreLeaderOnly[key] = true
    end
    local isNew = addBlock(self, name, kind)
    if type(followNote) == 'string' and followNote ~= '' then
        for stored in pairs(BlockedNames(self, name) or {}) do
            if GetBlockNote(self, stored) == '' then
                SetBlockNote(self, stored, followNote)
            end
            break
        end
    end
    if what then
        LogBlockResult(self, isNew, what, name)
    end
    if kind ~= BLOCK_TITLE then
        self:SendMessage('MEETINGSTONE_BLOCK_CHANGED')
    end
    return isNew
end

local function Unblock(self, set)
    local removed = DelBlocks(self, set)
    for name in pairs(set) do
        local key = BlockKey(name)
        if key then
            ignoreLeaderOnly[key] = nil
            ignoreWithLeader[key] = nil
        end
        ignoreLeaderOnly[name] = nil
        ignoreWithLeader[name] = nil
    end
    self:SendMessage('MEETINGSTONE_BLOCK_CHANGED')
    return removed
end

local function BlockTitle(self, title)
    if type(title) ~= 'string' or issecretvalue(title) or title == '' then
        return false
    end
    ignoreWithTitle[title] = true
    self:SendMessage('MEETINGSTONE_BLOCK_CHANGED')
    return true
end

local function ClearBlockTitles(self)
    wipe(ignoreWithTitle)
    self:SendMessage('MEETINGSTONE_BLOCK_CHANGED')
end

local function HasBlockTitles(self)
    return next(ignoreWithTitle) ~= nil
end

Profile.BlockKey = function(self, name)
    return BlockKey(name)
end
Profile.NormBlockList = NormBlockList
Profile.GetBlockNum = GetBlockNum
Profile.GetBlockLeader = GetBlockLeader
Profile.GetBlockTimeText = GetBlockTimeText
Profile.GetBlockKind = GetBlockKind
Profile.GetBlockDep = GetBlockDep
Profile.GetBlockRevision = GetBlockRevision
Profile.AddBlockTitle = AddBlockTitle
Profile.AddBlockLeader = AddBlockLeader
Profile.AddBlockRecent = AddBlockRecent
Profile.LogBlockResult = LogBlockResult
Profile.DelBlocks = DelBlocks
Profile.RebuildBlockMaps = RebuildBlockMapsAndReconcile
Profile.BlockedNames = BlockedNames
Profile.GetBlockMaps = GetBlockMaps
Profile.Block = Block
Profile.Unblock = Unblock
Profile.BlockTitle = BlockTitle
Profile.ClearBlockTitles = ClearBlockTitles
Profile.HasBlockTitles = HasBlockTitles
Profile.GetBlockNote = GetBlockNote
Profile.SetBlockNote = SetBlockNote
Profile.BLOCK_NOTE_MAX_BYTES = NOTE_MAX_BYTES
Profile.TruncateNote = function(text, maxBytes)
    return TruncateUtf8(text, maxBytes)
end
