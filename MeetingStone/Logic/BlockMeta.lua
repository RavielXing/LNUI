BuildEnv(...)

-- 屏蔽名单的存取与格式归一。
-- 存档里是MEETINGSTONE_UI_DB.IGNORE_LIST下三条平行数组：n是名字，tm是屏蔽时间，kd是屏蔽原因。
-- 同下标的三个值是同一个人，比一条一个表省三分之二的存档。
-- 玩家自己填的备注在nt，按名字存（{ 名字 = 备注 }），不跟着下标走：名单插队、删人、归一重排都不会让备注错位，
-- 老版本只认n/tm/kd，降级回去加人不会把备注挤歪。没写过备注的人不占地方，老存档没有nt就是没人写过。
-- 跟名单同在IGNORE_LIST里：恢复全部默认设置保留整个IGNORE_LIST，备注跟着留。
-- 读名字一律走forEachName（遍历表），别写list.n[i]，按数字下标读拿不到。
-- DelBlocks是例外：它按下标重建整张表，靠fastListOK先确认数组是密的。
-- 开头的BuildEnv别删：L只在插件命名空间里，跑在_G里一读L就报错，同一回调后面的动作全被打断。

local addon = LibStub('AceAddon-3.0'):GetAddon('MeetingStone')
local Profile = addon:GetModule('Profile')

local BLOCK_TITLE  = 1
local BLOCK_LEADER = 2
local BLOCK_RECENT = 3
local BLOCK_LEGACY = 0   -- 更老的filters表转过来的，只在列表里显示

-- 过滤器、最近玩友、屏蔽列表面板按这几个值认条目该进哪个屏蔽map，数字含义只在这儿定义。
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

-- 认人用的键是“名字-服务器”（服务器名去空格）。暴雪给的名字不带后缀就是同服，按本服补上。
-- 新条目一律存带服务器的，换到别的服的角色上也不会认错人。
-- 过滤器每轮每条队伍都要算，所以按名字缓存；本服名还没拿到时算出来的是裸名，那种不缓存。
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

-- 名单三张表（可能缺失）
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

-- 面板按下标逐行读，不缓存的话每行都要从头数一遍（一屏600条约55万次）。
-- Profile.blockRevision是名单的版本号，addBlock和DelBlocks各加1。会话内只能增，别重置：
-- 往回走会撞上旧值，缓存会被当成有效。写入点也会直接清orderedCache，版本号是兜底。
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

-- 下标用来取同一条的tm和kd。
local function forEachName(fn)
    local ordered = orderedEntries()
    for i = 1, #ordered do
        fn(ordered[i].name, ordered[i].index)
    end
    return #ordered
end

-- 时间记到分钟，压成yymmddhhmm十位，面板显示的那串能拼回来。
-- 不存epoch：老存档那串是本地时间，反推epoch得按当时的时区和夏令时算，算错就整体偏一小时。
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

-- 世纪那两位丢掉了，20xx够用。
local function unpackBlockTime(t)
    if type(t) ~= 'string' or #t ~= 10 then
        return ''
    end
    return '20' .. t:sub(1, 2) .. '-' .. t:sub(3, 4) .. '-' .. t:sub(5, 6) .. ' ' .. t:sub(7, 8) .. ':' .. t:sub(9, 10)
end

-- 老存档里t=2的备注有两种（点名队长、最近玩友），只能照文案认。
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

-- 把认不出来的kd值归一到能用的档。
-- nil是kd整张表丢了（有老存档n和tm都在、kd一条没有），按点名屏蔽算，跟GetBlockKind的兜底一致。
-- 别归成LEGACY：LEGACY不参与过滤，这些人会在名单里却不生效。
local function plainKind(kind)
    if kind == nil then
        return BLOCK_LEADER
    end
    if kind == BLOCK_TITLE or kind == BLOCK_LEADER or kind == BLOCK_RECENT then
        return kind
    end
    return BLOCK_LEGACY
end

-- 存档里kd为0（LEGACY）的条目来自老filters表的迁移或kd整表丢失，按点名屏蔽参与过滤：
-- 统一记成BLOCK_LEADER，不然在名单里却不生效，详情栏也一直显示“旧数据结构转化”。
-- 幂等，每会话第一次归一化时扫一遍就够；新条目都走addBlock，不会再写出0。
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

-- 快路径：存档已经是三条平行数组、长度一致、名字都在，而且是密的，就直接用。
-- 必须是密的：DelBlocks按#names重建整张表，有洞时#停在哪儿不确定，洞后面的条目会整段丢掉。
-- pairs数出来的条数跟长度相等就是密的。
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

-- 备注上限（字节）。输入框也按这个数挡，接口这边再截一次防别的调用方。
local NOTE_MAX_BYTES = 255

-- 只留名单里还有的人的备注，键值不是字符串的、空串一律丢。一条都不剩返回nil（存档里就不出现nt）。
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

-- 老存档是数组套表（leader/time/dep/t），更老的是db.filters那张map，都在这儿归一成三条平行数组。
-- 每次开档都过一遍（已经是对的就空转），降级回老版本再升上来的存档也能自己修好。
local function NormBlockList(self)
    local db = MEETINGSTONE_UI_DB
    local list = db.IGNORE_LIST
    if type(list) ~= 'table' then
        list = {}
        db.IGNORE_LIST = list
    end

    self.blockMap = {}
    -- 只在第一次给起点，别无条件写0：这个函数每次开档和BrowseFilter都会调，
    -- 版本号往回走会撞上旧值，有序缓存就被当成有效。归一化要清的缓存在下面直接清。
    if self.blockRevision == nil then
        self.blockRevision = 0
    end

    local names, times, kinds = list.n, list.tm, list.kd
    -- 备注先拿出来：下面的慢路径要wipe整张表，也别让它被当成老格式条目去收。
    local notes = list.nt
    list.nt = nil
    local len = type(names) == 'table' and #names or 0
    if fastListOK(list, names, times, kinds, len) then
        -- 结构是对的，但kd里可能还留着0，修一遍再走快路径。
        RepairLegacyKinds()
        for _, name in pairs(names) do
            self.blockMap[name] = true
        end
        list.nt = PruneNotes(self, notes)
        return
    end

    -- 三种来源按新格式、数组套表、老filters的顺序收，重名只留先收进来的。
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

    -- 新的在上面，时间认不出来的排最后。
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
    -- 备注按名字存，重排不用管它，只把已经不在名单里的人的清掉。
    list.nt = PruneNotes(self, notes)
    -- 迁移db.filters产出的就是0，重建完马上修，别等下次登录走快路径。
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
        -- kd整张表可能丢过，读不到就当点名屏蔽，至少条目还看得见、还能删。
        return BLOCK_LEADER
    end
    return kind
end

local function GetBlockDep(self, index)
    return BLOCK_DEP[self:GetBlockKind(index)] or BLOCK_DEP[BLOCK_LEGACY]
end

-- 面板靠这个认名单变没变，没变就不重造行，勾选还能留着。
local function GetBlockRevision(self)
    return self.blockRevision
end

-- 新条目插最前面：列表本来就是新的在上，读档时不用整表再排。
-- 存带服务器的键。查重要连老条目一起看：名单里已有本服的裸名，就算屏蔽过了。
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
    -- 新屏蔽的人备注从空开始（防一手：删人时已经清过）。
    if type(list.nt) == 'table' then
        list.nt[name] = nil
    end
    tinsert(list.n, 1, name)
    tinsert(list.tm, 1, date('%y%m%d%H%M'))
    tinsert(list.kd, 1, kind)
    self.blockRevision = (self.blockRevision or 0) + 1
    -- 插在最前面，后面的下标全往后挪了一位，有序缓存必须作废。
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

-- System在本文件之后才加载，只能用到时再取，文件级直接取会拿到nil。GetModule不带silent，取不到直接报错。
local function Log(msg)
    addon:GetModule('System'):Log(msg)
end

-- 屏蔽操作统一的提示，what是“队长”或“玩家”。本来就在名单里就照实说，别报成功。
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

-- set = {名字 = true}，面板一次可能勾掉一大片。
-- 直接按下标读n/tm/kd，别走forEachName：快照里的旧下标拿去查新数组会串行错位。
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
        -- 删掉的人备注一起删，别的人的备注原样留下。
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

-- 用户备注，按名单里存的名字（GetBlockLeader给的那个）读写。没写过返回空串。
local function GetBlockNote(self, leader)
    local notes = listOf().nt
    local note = type(leader) == 'string' and type(notes) == 'table' and notes[leader] or nil
    return type(note) == 'string' and note or ''
end

-- 截到maxBytes以内，不切断UTF-8的多字节字：从截断处往前退到一个字的开头。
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

-- 写备注：只改备注，名单、时间、来源、版本号都不动（面板不用重造行，勾选留着）。
-- 去掉两头空白；空串＝清掉；超过上限截断。名单里没有这个人、不是字符串（含secret）就不写。
-- 返回：写没写，第二个值为真表示截断过。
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

-- 浏览列表过滤读的三张内存表。建、写都在这儿，入口是下面的Block/Unblock/BlockTitle/ClearBlockTitles，别的文件不直接写。
-- ignoreLeaderOnly：点名屏蔽的人（屏蔽队长、最近玩友加入屏蔽、申请人右键屏蔽、老数据），键是BlockKey。
-- ignoreWithLeader：因为标题被传染屏蔽的人，键是BlockKey。
-- ignoreWithTitle：屏蔽的标题，键是标题。只在内存里，不进存档，/reload就没了。
-- 一直是这三张表，只就地清、不换新表：BrowsePanel.IgnoreLeaderOnly/IgnoreWithLeader/IgnoreWithTitle是它们的别名，
-- 外部皮肤也按这三个名字拿。
local ignoreWithTitle, ignoreWithLeader, ignoreLeaderOnly = {}, {}, {}
local blockMapsBuilt = false

-- 按存档名单把两张按人的表重建一遍；标题那张跟存档无关，不动。
-- 登录时BrowseFilter调一次（那时本服名多半拿到了）。在它之前就有人要屏蔽的话，Block先补建，不靠它先跑。
-- 两张表都按带服务器的键建，过滤器那边也拿同一个键查。
-- 建表时本服名可能还没拿到，BlockKey算出来是裸名，而过滤器之后算出的键带服务器；原始名也塞一个，
-- 免得那段窗口里老条目整批漏挡。裸键只会被裸名命中，不会误伤别人。
-- 只要在名单里就过滤，别管是点名屏蔽还是来源不明的旧数据（LEGACY）：名字在屏蔽名单里却不生效就是坏的。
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

-- 按存档名单把两张按人的表重建一遍（见上）。建完顺手对一次关注名单（每次会话一次）：
-- 降级到不认关注名单的老版本时屏蔽过的人，回来会两张名单都在，按屏蔽优先清掉关注那边（FollowList.Reconcile）。
-- 放在这儿是因为登录时它一定跑、跑的时候本服名已经有了，裸名老条目也认得出。
local function RebuildBlockMapsAndReconcile(self)
    RebuildBlockMaps(self)
    if not followReconciled then
        followReconciled = true
        FollowList.Reconcile()
    end
end

-- 名单里存的、跟这个人对得上的名字：{ 存的名字 = true }，一个都没有返回nil。
-- 新条目存“名字-服务器”，老条目可能是本服裸名，原始名也可能被当过键，三个都看（跟addBlock查重同一套）。
-- 关注名单靠它认“这个人在不在黑名单里”、要删就删这几条。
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

-- 屏蔽一个人：写进存档名单，同时写内存表，过滤马上生效。返回这次是不是新加进名单的。
-- kind：BLOCK_LEADER、BLOCK_RECENT是点名屏蔽，BLOCK_TITLE是标题传染；认不出来的按点名算（kd里不能写nil，写了三条数组就错位）。
-- what给了就按LogBlockResult提示一行（“队长”“玩家”）；标题传染由过滤器自己提示，不传。
-- 点名屏蔽发MEETINGSTONE_BLOCK_CHANGED，BrowsePanel收到刷列表。标题传染不发：它就发生在过滤途中，那条队伍这一轮已经藏了。
-- 名字读不到（nil、空串）什么都不做。
-- 黑/白名单互斥：点名屏蔽一个关注着的人，先取消关注（关注的备注带到黑名单，黑名单那边没写过才带）；
-- 标题传染不碰关注的人：它是过滤途中自动发生的，不能一次自动屏蔽就把玩家手动关注的人挪走。
-- 那条队伍这一轮照旧被标题藏掉（过滤器先判标题），只是不进名单，这个人换了标题的队伍还看得见。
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

-- 解除屏蔽：set = {名单里存的名字 = true}。存档和两张按人的表一起删，返回删了几条。
-- 表里的键是BlockKey算的，但本服名没拿到时裸名也当过键，两个都清。标题那张不动，它的键是标题不是名字。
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

-- 屏蔽标题（只进内存）。标题读不到（nil、secret、空串）就不写：nil当表键会直接报错。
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
-- 关注名单（FollowList.lua）的备注按同一个办法截。
Profile.TruncateNote = function(text, maxBytes)
    return TruncateUtf8(text, maxBytes)
end
