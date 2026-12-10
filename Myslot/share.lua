local _, MySlot = ...
local L = MySlot.L
local Share = {}
MySlot.share = Share
Share.PREFIX = "MyslotShare"
Share.LINK_TYPE = "myslot"
Share.LINK_COLOR = "ff71d5ff"
Share.MAX_NAME_BYTES = 48
Share.CHUNK_SIZE = 220
Share.MAX_CHUNKS = 1000
Share.SEND_INTERVAL = 0.35
Share.THROTTLE_BACKOFF = 1.5
Share.MAX_SEND_RETRIES = 10
Share.RECEIVE_TIMEOUT = 30
Share.MAX_QUEUED = 5
local RESULT_THROTTLE = { [3] = true, [8] = true }
local RESULT_LOCKDOWN = 11
local RESULT_OFFLINE = 12
local TAG_PATTERN = "%[Myslot: ([^%s%[%]|]+) %- ([^%[%]|]+)%]"

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function Share.TruncateUTF8(s, n)

    if #s <= n then
        return s
    end

    local cut = n

    while cut > 0 do
        local b = s:byte(cut + 1)

        if b < 0x80 or b >= 0xC0 then
            break
        end

        cut = cut - 1
    end

    return s:sub(1, cut)
end

function Share.SanitizeName(name)
    local s = tostring(name or "")
    s = s:gsub("[%c%[%]|]", " ")
    s = trim(s:gsub("%s+", " "))
    s = trim(Share.TruncateUTF8(s, Share.MAX_NAME_BYTES))

    if s == "" then
        s = "Profile"
    end

    return s
end

function Share.SanitizePlayer(name)
    local s = tostring(name or ""):gsub("[%s%[%]|]", "")

    if s == "" then
        s = "?"
    end

    return s
end

function Share.FormatTag(player, profile)
    return "[Myslot: " .. player .. " - " .. profile .. "]"
end

function Share.FormatLink(sender, player, profile)
    return "|c" .. Share.LINK_COLOR .. "|Haddon:" .. Share.LINK_TYPE .. ":" .. sender .. ":" .. profile .. "|h"
        .. Share.FormatTag(player, profile) .. "|h|r"
end

function Share.RewriteMessage(msg, sender)
    return msg:gsub(TAG_PATTERN, function(player, profile)
        return Share.FormatLink(sender, player, profile)
    end)
end

function Share.ParseLink(link)
    local sender, profile = link:match("^addon:" .. Share.LINK_TYPE .. ":([^:]+):(.+)$")

    return sender, profile
end

Share.COOLDOWN_APPLY_LINK = "addon:" .. Share.LINK_TYPE .. ":cdm-apply"

function MySlot.FormatCooldownApplyLink(text)
    return "|c" .. Share.LINK_COLOR .. "|H" .. Share.COOLDOWN_APPLY_LINK .. "|h[" .. text .. "]|h|r"
end

function Share.EncodeRequest(id, profile)
    return "R\t" .. id .. "\t" .. profile
end

function Share.EncodeChunk(id, index, total, data)
    return "D\t" .. id .. "\t" .. index .. "\t" .. total .. "\t" .. data
end

function Share.EncodeError(id, code)
    return "E\t" .. id .. "\t" .. code
end

function Share.DecodeMessage(msg)
    local kind = msg:sub(1, 1)

    if kind == "R" then
        local id, profile = msg:match("^R\t([^\t]+)\t(.+)$")

        if id then
            return "R", id, profile
        end
    elseif kind == "D" then
        local id, index, total, data = msg:match("^D\t([^\t]+)\t(%d+)\t(%d+)\t(.*)$")

        if id then
            return "D", id, tonumber(index), tonumber(total), data
        end
    elseif kind == "E" then
        local id, code = msg:match("^E\t([^\t]+)\t(.+)$")

        if id then
            return "E", id, code
        end
    end
end

function Share.SplitChunks(text, size)
    local chunks = {}

    for i = 1, #text, size do
        chunks[#chunks + 1] = text:sub(i, i + size - 1)
    end

    if #chunks == 0 then
        chunks[1] = ""
    end

    return chunks
end

function Share.NewAssembly(total)

    if type(total) ~= "number" or total < 1 or total > Share.MAX_CHUNKS then
        return nil
    end

    return { total = total, parts = {}, received = 0 }
end

function Share.AddChunk(asm, index, total, data)

    if total ~= asm.total or type(index) ~= "number" or index < 1 or index > asm.total then
        return false
    end

    if not asm.parts[index] then
        asm.parts[index] = data
        asm.received = asm.received + 1
    end

    return true
end

function Share.IsComplete(asm)
    return asm.received == asm.total
end

function Share.Assemble(asm)
    return table.concat(asm.parts, "", 1, asm.total)
end

function Share.ClassifySendResult(result)

    if result == nil or result == true or result == 0 then
        return "ok"
    end

    if result == false or RESULT_THROTTLE[result] then
        return "throttle"
    end

    if result == RESULT_LOCKDOWN then
        return "lockdown"
    end

    if result == RESULT_OFFLINE then
        return "offline"
    end

    return "error"
end

function Share.NormalizeName(name, realm)

    if not name or name == "" then
        return nil
    end

    if not name:find("-", 1, true) and realm and realm ~= "" then
        name = name .. "-" .. realm
    end

    return name:lower()
end

function Share.UniqueLinkName(linked, name, value)
    local base = Share.SanitizeName(name)
    local candidate = base
    local n = 1

    while linked[candidate] ~= nil and linked[candidate] ~= value do
        n = n + 1
        local suffix = " (" .. n .. ")"
        candidate = trim(Share.TruncateUTF8(base, Share.MAX_NAME_BYTES - #suffix)) .. suffix
    end

    return candidate
end

function Share.FormatBNSender(bnetAccountID, guid)

    if type(guid) == "string" and guid ~= "" and not guid:find("[:|]") then
        return "#" .. bnetAccountID .. "@" .. guid
    end

    return "#" .. bnetAccountID
end

function Share.ParseBNSender(sender)
    local id, guid = sender:match("^#(%d+)@(.+)$")

    if not id then
        id = sender:match("^#(%d+)$")
    end

    return tonumber(id), guid
end

function Share.PickGameAccount(accounts, guid)
    local online = {}

    for _, game in ipairs(accounts) do
        if game and game.isOnline and game.gameAccountID and game.clientProgram == "WoW" then
            if guid and game.playerGuid == guid then
                return game
            end

            online[#online + 1] = game
        end
    end

    if not guid and #online == 1 then
        return online[1]
    end
end

function Share.NewSendQueue(deps)
    local q = { jobs = {}, running = false }

    local function pump()
        local job = q.jobs[1]

        if not job then
            q.running = false

            return
        end

        local delay = Share.SEND_INTERVAL
        local result = deps.inLockdown() and "lockdown"
            or deps.send(job.target, Share.EncodeChunk(job.id, job.next, #job.chunks, job.chunks[job.next]))

        if result == "ok" then
            job.next = job.next + 1
            job.retries = 0

            if job.next > #job.chunks then
                table.remove(q.jobs, 1)
            end
        elseif result == "throttle" and job.retries < Share.MAX_SEND_RETRIES then
            job.retries = job.retries + 1
            delay = Share.THROTTLE_BACKOFF
        else
            table.remove(q.jobs, 1)

            if deps.onDrop then
                deps.onDrop(job, result)
            end
        end

        deps.after(delay, pump)
    end

    function q:Add(job)
        job.next = 1
        job.retries = 0
        table.insert(self.jobs, job)

        if not self.running then
            self.running = true
            deps.after(0, pump)
        end
    end

    return q
end

local linked = {}
local pending = {}
local requestCounter = 0

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end

local function InLockdown()

    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
        return C_ChatInfo.InChatMessagingLockdown() and true or false
    end

    return false
end

local function PrintLockdown()
    MySlot:Print(L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."])
end

local function After(delay, fn)
    C_Timer.After(delay, fn)
end

local function MyRealm()
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()

    if not realm or realm == "" then
        realm = GetRealmName and (GetRealmName() or ""):gsub("[%s%-]", "") or ""
    end

    return realm
end

local function IsSelf(name)
    local realm = MyRealm()

    return Share.NormalizeName(name, realm) == Share.NormalizeName(UnitName("player"), realm)
end

local function ShortName(name)

    if Ambiguate then
        return Ambiguate(name, "none")
    end

    return name
end

local function NewRequestId()
    requestCounter = requestCounter + 1

    return ("%d%d"):format(math.random(1000, 9999), requestCounter)
end

local function SendRaw(target, msg)
    local result

    if target.bnID then
        local send = (C_BattleNet and C_BattleNet.SendGameData) or BNSendGameData

        if not send then
            return "error"
        end

        result = send(target.bnID, Share.PREFIX, msg)
    else
        local send = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage

        if not send then
            return "error"
        end

        result = send(Share.PREFIX, msg, "WHISPER", target.name)
    end

    return Share.ClassifySendResult(result)
end

local function TargetKey(target)

    if target.bnID then
        return "#bn:" .. target.bnID
    end

    return Share.NormalizeName(target.name, MyRealm())
end

local outgoing = Share.NewSendQueue({
    send = SendRaw,
    after = After,
    inLockdown = InLockdown,
    onDrop = function(job, result)

        if result == "lockdown" then
            MySlot:Print(L["Stopped sending a shared profile."])
            PrintLockdown()
        else
            MySlot:Print((L["Failed to send profile '%s' to %s."]):format(job.profile, job.label))
        end
    end,
})

local function HandleRequest(target, label, id, profile)
    local value = linked[profile]

    if not value then
        SendRaw(target, Share.EncodeError(id, "notfound"))

        return
    end

    local key = TargetKey(target)

    for _, job in ipairs(outgoing.jobs) do
        if job.id == id and job.key == key then
            return
        end
    end

    for _, job in ipairs(outgoing.jobs) do
        if job.key == key and job.profile == profile then
            SendRaw(target, Share.EncodeError(id, "busy"))

            return
        end
    end

    if #outgoing.jobs >= Share.MAX_QUEUED then
        SendRaw(target, Share.EncodeError(id, "busy"))

        return
    end

    outgoing:Add({
        target = target,
        key = key,
        label = label,
        id = id,
        profile = profile,
        chunks = Share.SplitChunks(value, Share.CHUNK_SIZE),
    })
    MySlot:Print((L["Sending profile '%s' to %s..."]):format(profile, label))
end

local pendingChatTag
local chatFocusHooked = false

local function OnChatFocusGained(_, editBox)
    local tag = pendingChatTag
    pendingChatTag = nil

    if tag and editBox and editBox.Insert then
        editBox:Insert(tag)
    end
end

function Share.LinkProfile(name, value)

    if type(value) ~= "string" or value == "" then
        MySlot:Print(L["Nothing to share, save the profile first"])

        return
    end

    local profile = Share.UniqueLinkName(linked, name, value)
    linked[profile] = value
    local tag = Share.FormatTag(Share.SanitizePlayer(UnitName("player")), profile)

    if MySlot.IsGamepadUI and MySlot:IsGamepadUI() and EventRegistry and EventRegistry.RegisterCallback then
        if not chatFocusHooked then
            chatFocusHooked = true
            EventRegistry:RegisterCallback("ChatFrame.OnEditBoxFocusGained", OnChatFocusGained, Share)
        end

        pendingChatTag = tag
        MySlot:Print(L["The link to profile '%s' is ready: open chat and it will be added."]:format(profile))

        return
    end

    local insert = (ChatFrameUtil and ChatFrameUtil.InsertLink) or ChatEdit_InsertLink

    if insert and insert(tag) then
        return
    end

    local open = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat

    if open then
        open(tag)
    end
end

local function OpenReceived(text, profile, from)

    if MySlot.ShowImportText then
        MySlot:ShowImportText(text, ("%s - %s"):format(from, profile))
    end

    MySlot:Print((L["Received profile '%s' from %s. Review it, then click Import to apply."]):format(profile, from))
end

local function CheckTimeout(id)
    local p = pending[id]

    if not p then
        return
    end

    local idle = GetTime() - p.last

    if idle >= Share.RECEIVE_TIMEOUT then
        pending[id] = nil
        MySlot:Print((L["No response from %s. They may be offline, busy, or not running Myslot."]):format(p.label))
    else
        After(Share.RECEIVE_TIMEOUT - idle, function() CheckTimeout(id) end)
    end
end

local function ResolveBNTarget(bnetAccountID, guid)
    local accounts = {}
    local api = C_BattleNet
    if api and api.GetFriendAccountInfo and api.GetFriendNumGameAccounts and api.GetFriendGameAccountInfo
        and BNGetNumFriends then
        for i = 1, (BNGetNumFriends() or 0) do
            local info = api.GetFriendAccountInfo(i)

            if info and info.bnetAccountID == bnetAccountID then
                for j = 1, (api.GetFriendNumGameAccounts(i) or 0) do
                    accounts[#accounts + 1] = api.GetFriendGameAccountInfo(i, j)
                end

                break
            end
        end
    end

    if #accounts == 0 and api and api.GetAccountInfoByID then
        local info = api.GetAccountInfoByID(bnetAccountID)

        if info and info.gameAccountInfo then
            accounts[1] = info.gameAccountInfo
        end
    end

    local game = Share.PickGameAccount(accounts, guid)

    if not game then
        return
    end

    return { bnID = game.gameAccountID }, game.characterName or L["Battle.net friend"]
end

function Share.RequestProfile(sender, profile)

    if IsSelf(sender) then
        local value = linked[profile]

        if value then
            OpenReceived(value, profile, ShortName(UnitName("player")))
        else
            MySlot:Print(L["This profile is no longer shared, link it again."])
        end

        return
    end

    if InLockdown() then
        PrintLockdown()

        return
    end

    local target, label

    if sender:sub(1, 1) == "#" then
        local bnetAccountID, guid = Share.ParseBNSender(sender)

        if bnetAccountID then
            target, label = ResolveBNTarget(bnetAccountID, guid)
        end

        if not target then
            MySlot:Print(L["That Battle.net friend is not online in World of Warcraft."])

            return
        end
    else
        target, label = { name = sender }, ShortName(sender)
    end

    local key = TargetKey(target)

    for _, p in pairs(pending) do
        if p.key == key and p.profile == profile then
            MySlot:Print((L["Already requesting '%s' from %s..."]):format(profile, label))

            return
        end
    end

    local id = NewRequestId()
    pending[id] = { key = key, label = label, profile = profile, last = GetTime() }
    MySlot:Print((L["Requesting profile '%s' from %s..."]):format(profile, label))
    local result = SendRaw(target, Share.EncodeRequest(id, profile))

    if result == "ok" then
        After(Share.RECEIVE_TIMEOUT, function() CheckTimeout(id) end)

        return
    end

    pending[id] = nil

    if result == "lockdown" then
        PrintLockdown()
    elseif result == "offline" then
        MySlot:Print((L["%s is offline."]):format(label))
    else
        MySlot:Print(L["Could not send the request, try again later."])
    end
end

local function HandleChunk(key, id, index, total, data)
    local p = pending[id]

    if not p or p.key ~= key then
        return
    end

    p.asm = p.asm or Share.NewAssembly(total)

    if not p.asm or not Share.AddChunk(p.asm, index, total, data) then
        pending[id] = nil
        MySlot:Print((L["Received a damaged profile from %s."]):format(p.label))

        return
    end

    p.last = GetTime()

    if Share.IsComplete(p.asm) then
        pending[id] = nil
        local text = Share.Assemble(p.asm)

        if MySlot:IsValidExportText(text) then
            OpenReceived(text, p.profile, p.label)
        else
            MySlot:Print((L["Received a damaged profile from %s."]):format(p.label))
        end
    end
end

local function HandleError(key, id, code)
    local p = pending[id]

    if not p or p.key ~= key then
        return
    end

    pending[id] = nil

    if code == "busy" then
        MySlot:Print((L["%s is busy sharing other profiles, try again later."]):format(p.label))
    else
        MySlot:Print((L["%s is no longer sharing '%s'."]):format(p.label, p.profile))
    end
end

local function OnAddonMessage(target, label, text)

    if type(text) ~= "string" then
        return
    end

    local kind, id, a, b, c = Share.DecodeMessage(text)

    if kind == "R" then
        HandleRequest(target, label, id, a)
    elseif kind == "D" then
        HandleChunk(TargetKey(target), id, a, b, c)
    elseif kind == "E" then
        HandleError(TargetKey(target), id, a)
    end
end

local SELF_AUTHORED = {
    CHAT_MSG_WHISPER_INFORM = true,
    CHAT_MSG_BN_WHISPER_INFORM = true,
}
local CHAT_EVENTS = {
    "CHAT_MSG_GUILD",
    "CHAT_MSG_OFFICER",
    "CHAT_MSG_PARTY",
    "CHAT_MSG_PARTY_LEADER",
    "CHAT_MSG_RAID",
    "CHAT_MSG_RAID_LEADER",
    "CHAT_MSG_INSTANCE_CHAT",
    "CHAT_MSG_INSTANCE_CHAT_LEADER",
    "CHAT_MSG_WHISPER",
    "CHAT_MSG_WHISPER_INFORM",
    "CHAT_MSG_BN_WHISPER",
    "CHAT_MSG_BN_WHISPER_INFORM",
    "CHAT_MSG_CHANNEL",
    "CHAT_MSG_SAY",
    "CHAT_MSG_YELL",
}

local function ChatFilter(_, event, msg, author, ...)

    if IsSecret(msg) or IsSecret(author) or type(msg) ~= "string" then
        return false
    end

    if not msg:find("[Myslot: ", 1, true) then
        return false
    end

    local sender

    if SELF_AUTHORED[event] then
        sender = UnitName("player")
    elseif event == "CHAT_MSG_BN_WHISPER" then
        local guid, bnSenderID = select(10, ...)

        if IsSecret(bnSenderID) or type(bnSenderID) ~= "number" then
            return false
        end

        if IsSecret(guid) then
            guid = nil
        end

        sender = Share.FormatBNSender(bnSenderID, guid)
    elseif type(author) == "string" and author ~= "" then
        sender = author
    else
        return false
    end

    local newMsg, n = Share.RewriteMessage(msg, sender)

    if n == 0 then
        return false
    end

    return false, newMsg, author, ...
end

local function OnLinkClicked(link)

    if type(link) ~= "string" or IsSecret(link) then
        return
    end

    if link == Share.COOLDOWN_APPLY_LINK then
        if MySlot.ShowCooldownApplyNow then
            MySlot:ShowCooldownApplyNow()
        end

        return
    end

    local sender, profile = Share.ParseLink(link)

    if sender then
        Share.RequestProfile(sender, profile)
    end
end

function Share.Init()
    local RegEvent = MySlot.regevent
    local register = (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix

    if register then
        register(Share.PREFIX)
    end

    local addFilter = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter

    if addFilter then
        for _, event in ipairs(CHAT_EVENTS) do
            addFilter(event, ChatFilter)
        end
    end

    if EventRegistry and EventRegistry.RegisterCallback and LinkTypes and LinkTypes.AddOn then
        EventRegistry:RegisterCallback("SetItemRef", function(_, link)
            OnLinkClicked(link)
        end, Share)
    elseif hooksecurefunc then
        hooksecurefunc("SetItemRef", OnLinkClicked)
    end

    RegEvent("CHAT_MSG_ADDON", function(prefix, text, channel, sender)

        if prefix ~= Share.PREFIX or channel ~= "WHISPER" or IsSecret(text) or IsSecret(sender) then
            return
        end

        if type(sender) ~= "string" or sender == "" then
            return
        end

        OnAddonMessage({ name = sender }, ShortName(sender), text)
    end)

    RegEvent("BN_CHAT_MSG_ADDON", function(prefix, text, channel, senderID)

        if prefix ~= Share.PREFIX or IsSecret(text) or IsSecret(senderID) or type(senderID) ~= "number" then
            return
        end

        local label = L["Battle.net friend"]

        if C_BattleNet and C_BattleNet.GetGameAccountInfoByID then
            local info = C_BattleNet.GetGameAccountInfoByID(senderID)
            label = info and info.characterName or label
        end

        OnAddonMessage({ bnID = senderID }, label, text)
    end)
end

if MySlot.regevent then
    Share.Init()
end
