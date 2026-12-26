-- 队伍钥石：旁听小队里三套现成的钥石协议（LibKS、RTKKey、AngryKeystones），只取“哪个副本、几层”。
-- 不hook、不读别的插件的函数/框/存档，只收发自己注册过的前缀；LibKS、RTKKey按协议回自己的钥匙，AK只收不回。
BuildEnv(...)

PartyKeystone = Addon:NewModule('PartyKeystone', 'AceEvent-3.0')

-- 一直留到这个人离队/开关关掉：三套协议只在钥匙变了或被要时才发，按时间过期会把刚拿到的钥匙又变回“未知”。
-- 这个窗口只给Store用：窗口内别的来源的“无钥石”不能擦掉有效钥匙。
local OVERRIDE_GAP = 30
-- 请求发出去这么久还没回的人，队伍钥石窗里从“未知”改成“未响应”。三套协议收到请求都是当场回。
local REPLY_WAIT = 3
-- 同一前缀3秒内只回一次：回包是发给整个小队的，几个人同时要也只用回一份。
local REPLY_GAP = 3
-- 要钥匙、喇叭各自的硬冷却，互不占用。
local ACTION_GAP = 5
-- 三套协议的包都很短，超长的不是它们发的，直接丢。
local MAX_TEXT = 64
local MAX_LEVEL = 99

-- parse返回mapID, level（都是数字）；解析不了返回nil。“无钥石”统一成0, 0。
-- reply为nil的只收不回；announce没有就复用reply。
local PROTOCOLS = {
    -- 第三段是评分；本机有LibKeystone时整条不回，由它回。
    LibKS = {
        request = 'R',
        parse = function(text)
            local level, mapID = text:match('^(%d+),(%d+),%d+$')
            return tonumber(mapID), tonumber(level)
        end,
        reply = function(mapID, level)
            local score = C_ChallengeMode.GetOverallDungeonScore and C_ChallengeMode.GetOverallDungeonScore()
            if issecretvalue(score) or type(score) ~= 'number' then
                score = 0
            end
            return format('%d,%d,%d', level, mapID, score)
        end,
    },
    -- KEY:副本:层数::韧性：韧性不要，回的时候填0。
    RTKKey = {
        request = 'REQ',
        parse = function(text)
            local mapID, level = text:match('^KEY:(%d+):(%d+)::%d*$')
            return tonumber(mapID), tonumber(level)
        end,
        reply = function(mapID, level)
            return format('KEY:%d:%d::0', mapID, level)
        end,
    },
    -- AK在载荷前面加发包模块的名字，钥石是Schedule模块发的：Schedule|request、Schedule|副本:层数，没钥匙是Schedule|0。
    -- AK收到Schedule|request会把自己的钥匙广播给全队；我们只收和主动广播，不回AK的请求，它显示什么由它自己决定。
    AngryKeystones = {
        request = 'Schedule|request',
        parse = function(text)
            if text == 'Schedule|0' then
                return 0, 0
            end
            local mapID, level = text:match('^Schedule|(%d+):(%d+)$')
            return tonumber(mapID), tonumber(level)
        end,
        announce = function(mapID, level)
            if level == 0 then
                return 'Schedule|0'
            end
            return format('Schedule|%d:%d', mapID, level)
        end,
    },
}
-- 发请求/广播按固定顺序走三套协议。
local PREFIXES = { 'LibKS', 'RTKKey', 'AngryKeystones' }

local PARTY_UNITS = { 'party1', 'party2', 'party3', 'party4' }

-- 只做5人小队：团队里三套协议的玩法都不一样，不碰。
local function InParty()
    return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
end

-- 队伍单位和发送者都统一成“名字-服务器”（去空格、本服补后缀），不然同一个人两边的键对不上。
local function UnitKey(unit)
    local name, realm = UnitName(unit)
    if not name or issecretvalue(name) or issecretvalue(realm) then
        return
    end
    return NormalizePlayerName(GetFullName(name, realm)), name
end

-- 把发送者落到当前小队的规范全名上：跨服/同名时sender可能只带名字，直接拿本地服务器补齐会对不上。
-- 先拿全名比一遍全队，都不中再按名字比：同名异服的两个人要各认各的。
local function ResolvePartyMember(sender)
    local who = NormalizePlayerName(sender)
    if not who then
        return
    end
    local base = who:match('^([^-]+)')
    local byName
    for _, unit in ipairs(PARTY_UNITS) do
        if UnitExists(unit) then
            local key, name = UnitKey(unit)
            if key and key == who then
                return key
            end
            if key and not byName and name and (name == who or name == base) then
                byName = key
            end
        end
    end
    return byName
end

-- 自己的钥匙：任一项是0或拿不到都按没钥匙。
local function OwnKeystone()
    local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local level = C_MythicPlus.GetOwnedKeystoneLevel()
    if issecretvalue(mapID) or issecretvalue(level) or type(mapID) ~= 'number' or type(level) ~= 'number'
        or mapID <= 0 or level <= 0 then
        return 0, 0
    end
    return mapID, level
end

-- 0, 0是“无钥石”；其余要层数在范围里、副本能查到名字，别的组合（只有一边是0、乱填的编号）都丢。
local function IsValid(mapID, level)
    if mapID == 0 and level == 0 then
        return true
    end
    if mapID < 1 or level < 1 or level > MAX_LEVEL then
        return false
    end
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    return type(name) == 'string' and not issecretvalue(name) and name ~= ''
end

-- 返回值：12.x是枚举（0是Success），老客户端返回true或什么都不返回。
-- 失败（受限场景、被节流）不重试，交给调用方提示；也不包pcall，真报错要让玩家看得到。
local function Send(prefix, text)
    local result = C_ChatInfo.SendAddonMessage(prefix, text, 'PARTY')
    return result == nil or result == true or result == 0
end

-- 副本全称，拿不到就写“未知地下城”。
local function DungeonName(mapID)
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    if type(name) ~= 'string' or issecretvalue(name) or name == '' then
        return L['未知地下城']
    end
    return name
end

function PartyKeystone:OnInitialize()
    self.cache = {}
    self.lastReply = {}
    -- 上次发给小队的自己那把钥匙（“副本:层数”）；没发过、离队后是nil。
    self.announcedKey = nil
    -- 上次看到的自己那把钥匙，窗里自己那行跟着它重画；没看过是nil。
    self.ownKey = nil
    -- 上一轮有前缀没发出去：没记announcedKey，等下一次背包事件再试。
    self.announcePending = false
    -- 要跟全队同步一轮（报自己的、要别人的）但当时发不出去，解锁后补。
    self.syncWanted = false
    self.lastRequest = 0
    -- 喇叭按人记上次播的时间。
    self.lastBroadcast = {}
    -- 最近一次请求全发出去的时间；没发过/离队后是nil，这时没数据的人只算“未知”。
    self.requestedAt = nil
    self.rosterSet = {}
    self.rosterInitialized = false
    self.rosterSig = ''
    -- 开关关着也先注册：注册不发任何东西，之后在设置里打开不用重载。
    for _, prefix in ipairs(PREFIXES) do
        C_ChatInfo.RegisterAddonMessagePrefix(prefix)
    end
    self:RegisterEvent('CHAT_MSG_ADDON')
    self:RegisterEvent('GROUP_ROSTER_UPDATE')
    self:RegisterEvent('BAG_UPDATE_DELAYED', 'CheckOwnKey')
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED', 'OnUnlocked')
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED', function(_, restricted)
        if not restricted then
            self:OnUnlocked()
        end
    end)
end

function PartyKeystone:IsFeatureOn()
    return Profile:GetGlobalOption('enablePartyKeystone') == true
end

function PartyKeystone:GetPlayerKey()
    return (UnitKey('player'))
end

-- 当前小队成员，自己排第一；没组队、在团队里时只有自己。
function PartyKeystone:GetRoster()
    local list = {}
    local me, myName = UnitKey('player')
    if me then
        tinsert(list, { unit = 'player', fullName = me, name = myName })
    end
    if not InParty() then
        return list
    end
    for _, unit in ipairs(PARTY_UNITS) do
        if UnitExists(unit) then
            local key, name = UnitKey(unit)
            if key then
                tinsert(list, { unit = unit, fullName = key, name = name })
            end
        end
    end
    return list
end

-- nil是未知；level为0是无钥石。自己的现读，不走缓存。
function PartyKeystone:Get(fullName)
    if not fullName then
        return
    end
    if fullName == self:GetPlayerKey() then
        local mapID, level = OwnKeystone()
        return { mapID = mapID, level = level, source = 'self' }
    end
    return self.cache[fullName]
end

-- 请求发出去已经等够了：这时还没数据的人就是没回（没装这三套插件、插件没开、或者不在线）。
function PartyKeystone:IsReplyOverdue()
    return self.requestedAt ~= nil and GetTime() - self.requestedAt >= REPLY_WAIT
end

local function AnnounceText(prefix, mapID, level)
    local proto = PROTOCOLS[prefix]
    if proto.announce then
        return proto.announce(mapID, level)
    end
    return proto.reply(mapID, level)
end

-- 本机有LibKeystone时不再回LibKS，避免同一把钥匙回两份。
local function HasLibKeystone()
    return LibStub and LibStub('LibKeystone', true) ~= nil
end

-- 广播自己的钥匙，只走插件通讯、只在小队里发。没有冷却：调用方只在来了新队员、钥匙变了时调。
function PartyKeystone:AnnounceOwnKey()
    if not self:IsFeatureOn() then
        return false, 'off'
    end
    -- 聊天锁里（大秘境、首领战、PvP对局）插件发不出聊天和插件消息，先挡下，不占冷却。
    if Restriction:IsDataLocked() then
        return false, 'lockdown'
    end
    local mapID, level = OwnKeystone()
    local ok = true
    local skipLibKS = HasLibKeystone()
    if InParty() then
        for _, prefix in ipairs(PREFIXES) do
            if not (skipLibKS and prefix == 'LibKS') and not Send(prefix, AnnounceText(prefix, mapID, level)) then
                ok = false
            end
        end
        if ok then
            self.announcedKey = mapID .. ':' .. level
            self.announcePending = false
        else
            self.announcePending = true
        end
    else
        self.announcePending = false
    end
    return ok, ok and nil or 'send'
end

-- 自己的钥匙跟上次报给小队的不一样（打完一把、换了钥石）就再报一次，不然队友那边一直是旧的。
-- 背包事件来得勤，没变时只读两次接口就返回。锁里发不出去，记的还是旧的，解锁后再比。
-- 没组队也要看：开着的队伍钥石窗里有自己那行，变了发消息让它重画。
function PartyKeystone:CheckOwnKey()
    if not self:IsFeatureOn() then
        return
    end
    local mapID, level = OwnKeystone()
    local key = mapID .. ':' .. level
    if key ~= self.ownKey then
        self.ownKey = key
        self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED')
    end
    if InParty() and (self.announcedKey or self.announcePending) and key ~= self.announcedKey then
        self:AnnounceOwnKey()
    end
end

-- 跟全队同步一轮：报自己的、要别人的。锁里发不出去就记着，解锁后补。
function PartyKeystone:Sync()
    self:AnnounceOwnKey()
    local _, reason = self:Request(true)
    self.syncWanted = reason == 'lockdown'
end

function PartyKeystone:OnUnlocked()
    if self.syncWanted then
        self:Sync()
    else
        self:CheckOwnKey()
    end
end

-- 队伍钥石窗的喇叭：在队伍频道说一句某个成员的钥石（“名字钥石：副本全称 层数”）。
-- 只在小队里能用；同一个人ACTION_GAP秒内只播一次，点快了不刷屏。没钥石、未知的人不播。
function PartyKeystone:AnnounceMember(fullName, name)
    if not self:IsFeatureOn() then
        return false, 'off'
    end
    if not InParty() then
        return false, 'party'
    end
    if Restriction:IsDataLocked() then
        return false, 'lockdown'
    end
    local key = self:Get(fullName)
    if not key or key.level <= 0 or type(name) ~= 'string' then
        return false, 'nokey'
    end
    local now = GetTime()
    local last = self.lastBroadcast[fullName]
    if last and now - last < ACTION_GAP then
        return false, 'cooldown'
    end
    self.lastBroadcast[fullName] = now
    -- 同密语那处：先用新接口C_ChatInfo.SendChatMessage，全局旧名只在暴雪兼容层里有。
    local sendChat = C_ChatInfo.SendChatMessage or SendChatMessage
    sendChat(format(L['%s钥石:%s %d'], name, DungeonName(key.mapID), key.level), 'PARTY')
    return true
end

-- 向小队要一次钥匙，三套协议各发一条。全发出去才返回true。
-- force=true留给同步那条路；窗里的“刷新信息”用硬冷却。
function PartyKeystone:Request(force)
    if not self:IsFeatureOn() then
        return false, 'off'
    end
    if not InParty() then
        return false, 'party'
    end
    -- 跟发送失败一样不算在等，免得锁里进队的人被标成“未响应”。
    if Restriction:IsDataLocked() then
        self.requestedAt = nil
        return false, 'lockdown'
    end
    local now = GetTime()
    if not force then
        if now - self.lastRequest < ACTION_GAP then
            return false, 'cooldown'
        end
        self.lastRequest = now
    end

    local ok = true
    for _, prefix in ipairs(PREFIXES) do
        if not Send(prefix, PROTOCOLS[prefix].request) then
            ok = false
        end
    end
    -- 没全发出去就不算在等：不然新来的人一进队就被标成“未响应”。
    self.requestedAt = ok and now or nil
    if ok then
        -- 等够了发一次更新，开着的队伍钥石窗自己把没回的人换成“未响应”。
        C_Timer.After(REPLY_WAIT, function()
            self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED')
        end)
    end
    return ok, ok and nil or 'send'
end

function PartyKeystone:Reply(prefix)
    local reply = PROTOCOLS[prefix].reply
    if not reply then
        return
    end
    -- 本机有LibKeystone时这条请求交给它回，别再回一份0分。
    if prefix == 'LibKS' and HasLibKeystone() then
        return
    end
    local now = GetTime()
    local last = self.lastReply[prefix]
    if last and now - last < REPLY_GAP then
        return
    end
    self.lastReply[prefix] = now
    local mapID, level = OwnKeystone()
    Send(prefix, reply(mapID, level))
end

-- 一条来源说“没钥匙”，不能擦掉另一条来源刚给的有效钥匙（别的插件可能还没刷新）；同一来源改口照收。
-- 都是有效钥匙就以后到的为准。
function PartyKeystone:Store(who, mapID, level, source)
    local now = GetTime()
    local old = self.cache[who]
    if level == 0 and old and old.level > 0 and old.source ~= source and now - old.time < OVERRIDE_GAP then
        return
    end
    self.cache[who] = { mapID = mapID, level = level, time = now, source = source }
    self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED', who)
end

-- 只旁听，不改也不拦别人的消息。四个参数任一是secret就整条跳过：secret不能比较，也不能拆。
function PartyKeystone:CHAT_MSG_ADDON(_, prefix, text, channel, sender)
    if issecretvalue(prefix) or issecretvalue(text) or issecretvalue(channel) or issecretvalue(sender) then
        return
    end
    if not PROTOCOLS[prefix] or channel ~= 'PARTY' then
        return
    end
    if not self:IsFeatureOn() or not InParty() then
        return
    end
    if type(text) ~= 'string' or #text > MAX_TEXT or type(sender) ~= 'string' then
        return
    end
    -- 自己发的包PARTY也会回到自己这里。先按全名认出自己，不然跨服同名队友会被按名字认成发送者。
    if NormalizePlayerName(sender) == self:GetPlayerKey() then
        return
    end
    local who = ResolvePartyMember(sender)
    if not who then
        return
    end
    if text == PROTOCOLS[prefix].request then
        self:Reply(prefix)
        return
    end
    local mapID, level = PROTOCOLS[prefix].parse(text)
    if not mapID or not level or not IsValid(mapID, level) then
        return
    end
    self:Store(who, mapID, level, prefix)
end

-- 名单变了：不在队里的人剪掉，名单真变了才通知界面。
-- 只有新成员（或第一次进队）才广播自己+请求一轮；只走人只清缓存，不发任何消息。
function PartyKeystone:GROUP_ROSTER_UPDATE()
    local roster = self:GetRoster()
    local keep, names = {}, {}
    for i, member in ipairs(roster) do
        keep[member.fullName] = true
        names[i] = member.fullName
    end
    for who in pairs(self.cache) do
        if not keep[who] then
            self.cache[who] = nil
        end
    end
    local sig = table.concat(names, ';')
    local joined = false
    if InParty() then
        if not self.rosterInitialized then
            joined = true
        else
            for who in pairs(keep) do
                if not self.rosterSet[who] then
                    joined = true
                    break
                end
            end
        end
    end
    self.rosterSet = keep
    self.rosterInitialized = true
    if not InParty() then
        self.requestedAt, self.announcedKey, self.syncWanted, self.announcePending = nil, nil, false, false
    end

    if sig ~= self.rosterSig then
        self.rosterSig = sig
        self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_ROSTER')
    end
    if joined and self:IsFeatureOn() then
        self:Sync()
    end
end

-- 设置页开关改了以后调。关掉就把收到的都清掉，界面跟着藏按钮和窗；在小队里打开就当场同步一轮，不用等下一个人进队。
function PartyKeystone:OnOptionChanged()
    if not self:IsFeatureOn() then
        wipe(self.cache)
        wipe(self.lastReply)
        wipe(self.lastBroadcast)
        self.requestedAt, self.announcedKey, self.syncWanted, self.announcePending = nil, nil, false, false
    elseif InParty() then
        self:Sync()
    end
    self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_OPTION')
end
