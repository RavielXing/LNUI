BuildEnv(...)

PartyKeystone = Addon:NewModule('PartyKeystone', 'AceEvent-3.0')

local OVERRIDE_GAP = 30
local REPLY_WAIT = 3
local REPLY_GAP = 3
local ACTION_GAP = 5
local MAX_TEXT = 64
local MAX_LEVEL = 99

local PROTOCOLS = {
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
local PREFIXES = { 'LibKS', 'RTKKey', 'AngryKeystones' }

local PARTY_UNITS = { 'party1', 'party2', 'party3', 'party4' }

local function InParty()
    return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
end

local function UnitKey(unit)
    local name, realm = UnitName(unit)
    if not name or issecretvalue(name) or issecretvalue(realm) then
        return
    end
    return NormalizePlayerName(GetFullName(name, realm)), name
end

local function ResolvePartyMember(sender)
    local who = NormalizePlayerName(sender)
    if not who then
        return
    end
    local base = who:match('^([^-]+)')
    for _, unit in ipairs(PARTY_UNITS) do
        if UnitExists(unit) then
            local key, name = UnitKey(unit)
            if key and (key == who or (name and (name == who or name == base))) then
                return key
            end
        end
    end
end

local function OwnKeystone()
    local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local level = C_MythicPlus.GetOwnedKeystoneLevel()
    if issecretvalue(mapID) or issecretvalue(level) or type(mapID) ~= 'number' or type(level) ~= 'number'
        or mapID <= 0 or level <= 0 then
        return 0, 0
    end
    return mapID, level
end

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

local function Send(prefix, text)
    local result = C_ChatInfo.SendAddonMessage(prefix, text, 'PARTY')
    return result == nil or result == true or result == 0
end

local function ChatText(mapID, level)
    if level <= 0 then
        return L['我没有钥石']
    end
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    if type(name) ~= 'string' or issecretvalue(name) or name == '' then
        name = L['未知地下城']
    end
    return format(L['我的钥石：%s +%d'], name, level)
end

function PartyKeystone:OnInitialize()
    self.cache = {}
    self.lastReply = {}
    self.lastAnnounce = 0
    self.lastRequest = 0
    self.requestedAt = nil
    self.rosterSet = {}
    self.rosterInitialized = false
    self.rosterSig = ''
    for _, prefix in ipairs(PREFIXES) do
        C_ChatInfo.RegisterAddonMessagePrefix(prefix)
    end
    self:RegisterEvent('CHAT_MSG_ADDON')
    self:RegisterEvent('GROUP_ROSTER_UPDATE')
end

function PartyKeystone:IsFeatureOn()
    return Profile:GetGlobalOption('enablePartyKeystone') == true
end

function PartyKeystone:GetPlayerKey()
    return (UnitKey('player'))
end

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

local function HasLibKeystone()
    return LibStub and LibStub('LibKeystone', true) ~= nil
end

function PartyKeystone:AnnounceOwnKey(withChat, force)
    if not self:IsFeatureOn() then
        return false, 'off'
    end
    if Restriction:IsDataLocked() then
        return false, 'lockdown'
    end
    local now = GetTime()
    if not force then
        if now - self.lastAnnounce < ACTION_GAP then
            return false, 'cooldown'
        end
        self.lastAnnounce = now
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
    end

    if withChat then
        local sendChat = C_ChatInfo.SendChatMessage or SendChatMessage
        sendChat(ChatText(mapID, level), InParty() and 'PARTY' or 'SAY')
    end
    return ok, ok and nil or 'send'
end

function PartyKeystone:Request(force)
    if not self:IsFeatureOn() then
        return false, 'off'
    end
    if not InParty() then
        return false, 'party'
    end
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
    self.requestedAt = ok and now or nil
    if ok then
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

function PartyKeystone:Store(who, mapID, level, source)
    local now = GetTime()
    local old = self.cache[who]
    if level == 0 and old and old.level > 0 and old.source ~= source and now - old.time < OVERRIDE_GAP then
        return
    end
    self.cache[who] = { mapID = mapID, level = level, time = now, source = source }
    self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED', who)
end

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
        self.requestedAt = nil
    end

    if sig ~= self.rosterSig then
        self.rosterSig = sig
        self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_ROSTER')
    end
    if joined and self:IsFeatureOn() then
        self:AnnounceOwnKey(false, true)
        self:Request(true)
    end
end

function PartyKeystone:OnOptionChanged()
    if not self:IsFeatureOn() then
        wipe(self.cache)
        wipe(self.lastReply)
        self.requestedAt = nil
    end
    self:SendMessage('MEETINGSTONE_PARTY_KEYSTONE_OPTION')
end
