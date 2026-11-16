
local ADDON_NAME, private = ...

local RSTelemetryComm = private.NewLib("RareScannerTelemetryComm")

local RSConstants = private.ImportLib("RareScannerConstants")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSTelemetryDB = private.ImportLib("RareScannerTelemetryDB")

local AceComm = LibStub("AceComm-3.0")
AceComm:Embed(RSTelemetryComm)

local ITEM_SEPARATOR = "|"
local ITEM_KILL = "K"
local ITEM_SAMPLE = "S"
local ITEM_REQUEST = "Q"
local ITEM_CLAIM = "C"

local UNKNOWN_SHARD = "0-0-0"

local function IsNpcSupported(npcID)
	return private.ImportLib("RareScannerTelemetry").IsNpcSupported(npcID)
end

local function IsRespawnTooLong(npcID, respawnSeconds)
	return private.ImportLib("RareScannerTelemetryEngine").IsRespawnTooLong(npcID, respawnSeconds)
end

local errorCount = 0

local function RunProtected(func, ...)
	if (errorCount >= RSConstants.TELEMETRY_COMM_MAX_ERRORS) then
		return
	end

	local isOk, errorMessage = pcall(func, ...)
	if (not isOk) then
		errorCount = errorCount + 1
		RSTelemetryDB.IncreaseStat("errors")
		RSLogger:PrintTelemetryDebugMessage(string.format("Error en las comunicaciones (%s/%s): %s", errorCount, RSConstants.TELEMETRY_COMM_MAX_ERRORS, tostring(errorMessage)))
	end
end

local function RunMeasured(statPrefix, func, ...)
	local startTime = RSConstants.DEBUG_MODE and debugprofilestop()
	func(...)

	if (startTime) then
		local microseconds = math.floor((debugprofilestop() - startTime) * 1000)
		RSTelemetryDB.IncreaseStat(statPrefix.."TotalMicros", microseconds)
		RSTelemetryDB.MaxStat(statPrefix.."MaxMicros", microseconds)
	end
end

local function ParseNumber(text)
	local number = tonumber(text)
	if (number and number == number and number ~= math.huge and number ~= -math.huge and number == math.floor(number)) then
		return number
	end

	return nil
end

local function GetFullName(name)
	if (not name:find("-", 1, true)) then
		return name.."-"..(GetNormalizedRealmName() or "")
	end

	return name
end

function RSTelemetryComm.GetSenderHash(name)
	name = GetFullName(name)
	local hash = 5381
	for index = 1, #name do
		hash = (hash * 33 + string.byte(name, index)) % 4294967296
	end

	return string.format("%08x", hash)
end

local pendingItems = {}
local isSendScheduled = false

local function GetGroupDistribution()
	if (IsInGroup(LE_PARTY_CATEGORY_INSTANCE)) then
		return "INSTANCE_CHAT"
	elseif (IsInRaid()) then
		return "RAID"
	elseif (IsInGroup()) then
		return "PARTY"
	end

	return nil
end

local function GetDistributions()
	local distributions = {}
	if (IsInGuild()) then
		table.insert(distributions, "GUILD")
	end

	local groupDistribution = GetGroupDistribution()
	if (groupDistribution) then
		table.insert(distributions, groupDistribution)
	end

	return distributions
end

local function IsSendingRestricted()
	return InCombatLockdown() or (C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown())
end

local function ScheduleSend()
	if (isSendScheduled) then
		return
	end

	isSendScheduled = true
	local delay = RSConstants.TELEMETRY_COMM_SEND_DELAY + (math.random() * RSConstants.TELEMETRY_COMM_SEND_JITTER)
	C_Timer.After(delay, function()
		RSTelemetryComm.SendPendingItems()
	end)
end

local function QueueItem(item)
	RSTelemetryDB.IncreaseStat("itemsQueued")
	if (#pendingItems >= RSConstants.TELEMETRY_COMM_MAX_QUEUE) then
		table.remove(pendingItems, 1)
	end

	table.insert(pendingItems, item)
	ScheduleSend()
end

local function SendPendingItems()
	isSendScheduled = false

	if (not RSConfigDB.IsTelemetryEnabled()) then
		wipe(pendingItems)
		return
	end

	if (#pendingItems == 0) then
		return
	end

	if (IsSendingRestricted()) then
		ScheduleSend()
		return
	end

	local distributions = GetDistributions()
	if (#distributions == 0) then
		wipe(pendingItems)
		return
	end

	for _, distribution in ipairs(distributions) do
		local texts = {}
		local length = 0
		for _, item in ipairs(pendingItems) do
			if (not item.covered[distribution] and not item.sentTo[distribution]) then
				if (#texts > 0 and length + #item.text + 1 > RSConstants.TELEMETRY_COMM_MAX_LENGTH) then
					break
				end

				table.insert(texts, item.text)
				length = length + #item.text + 1
				item.sentTo[distribution] = true
			end
		end

		if (#texts > 0) then
			RSTelemetryComm:SendCommMessage(RSConstants.TELEMETRY_COMM_PREFIX, table.concat(texts, ITEM_SEPARATOR), distribution, nil, "BULK")
			RSTelemetryDB.IncreaseStat("messagesSent")
		end
	end

	for index = #pendingItems, 1, -1 do
		local item = pendingItems[index]
		local isFinished = true
		for _, distribution in ipairs(distributions) do
			if (not item.covered[distribution] and not item.sentTo[distribution]) then
				isFinished = false
				break
			end
		end

		if (isFinished) then
			table.remove(pendingItems, index)
		end
	end

	if (#pendingItems > 0) then
		ScheduleSend()
	end
end

function RSTelemetryComm.SendPendingItems()
	RunProtected(RunMeasured, "send", SendPendingItems)
end

local function GetKillKey(npcID, shardID)
	return string.format("K,%d,%s", npcID, shardID)
end

local function GetSampleKey(npcID, spawnTime, hasRespawn)
	return string.format("S,%d,%d,%d", npcID, spawnTime, hasRespawn and 1 or 0)
end

function RSTelemetryComm.SendKill(npcID, deathTime, shardID, mapID, spawnTime)

	if (not RSTelemetryDB.IsGuidTimeReliable()) then
		return
	end

	QueueItem({
		text = string.format("%s,%d,%d,%s,%d,%d", ITEM_KILL, npcID, deathTime, shardID, mapID or 0, spawnTime or 0),
		key = GetKillKey(npcID, shardID),
		covered = {},
		sentTo = {},
	})
end

local function GetOfflineFields(sample)

	if (sample.live) then
		return string.format(",%s,%s,L", sample.gap and "1" or "", sample.offline and tostring(sample.offline) or "")
	end

	if (sample.offline) then
		return string.format(",%s,%d", sample.gap and "1" or "", sample.offline)
	end

	return sample.gap and ",1" or ""
end

function RSTelemetryComm.SendSample(npcID, sample, shardID)

	if (not RSTelemetryDB.IsGuidTimeReliable()) then
		if (not sample.deathTime) then
			return
		end
		shardID = UNKNOWN_SHARD
	end

	local respawnSeconds = sample.deathTime and (sample.spawnTime - sample.deathTime) or ""
	QueueItem({
		text = string.format("%s,%d,%d,%s,%s%s", ITEM_SAMPLE, npcID, sample.spawnTime, respawnSeconds, shardID, GetOfflineFields(sample)),
		key = GetSampleKey(npcID, sample.spawnTime, sample.deathTime ~= nil),
		covered = {},
		sentTo = {},
	})
end

local function MarkItemCovered(key, distribution)
	for _, item in ipairs(pendingItems) do
		if (item.key == key) then
			item.covered[distribution] = true
		end
	end
end

local itemsReceivedBySender = {}

local function IsOwnMessage(sender)
	return RSTelemetryComm.GetSenderHash(sender) == RSTelemetryComm.GetSenderHash(GetUnitName("player", true))
end

local function IsSenderAllowed(sender, itemCount)
	local now = GetTime()
	local senderInfo = itemsReceivedBySender[sender]
	if (not senderInfo or (now - senderInfo.startTime) >= 60) then
		senderInfo = { startTime = now, count = 0 }
		itemsReceivedBySender[sender] = senderInfo
	end

	if (senderInfo.count + itemCount > RSConstants.TELEMETRY_COMM_MAX_ITEMS_PER_MINUTE) then
		return false
	end

	senderInfo.count = senderInfo.count + itemCount
	return true
end

local globalWindowStart = 0
local globalItemsCount = 0

local function IsGlobalLimitAllowed(itemCount)
	local now = GetTime()
	if ((now - globalWindowStart) >= 1) then
		globalWindowStart = now
		globalItemsCount = 0
	end

	if (globalItemsCount + itemCount > RSConstants.TELEMETRY_COMM_MAX_ITEMS_PER_SECOND) then
		return false
	end

	globalItemsCount = globalItemsCount + itemCount
	return true
end

local function ReceiveSample(sender, npcID, spawnTime, respawnSeconds, shardID, isGap, offlineSeconds, isLive, context)
	local isDryRun = context.isDryRun
	if (not IsNpcSupported(npcID) or not RSTelemetryDB.IsValidShardID(shardID)) then
		RSTelemetryDB.IncreaseStat(isDryRun and "loopbackInvalid" or "rejectedInvalid")
		return
	end

	if (isDryRun) then
		RSTelemetryDB.IncreaseStat("loopbackValid")
		return
	end

	if (not respawnSeconds and not RSTelemetryDB.IsGuidTimeReliable()) then
		RSTelemetryDB.IncreaseStat("ignoredLive")
		return
	end

	MarkItemCovered(GetSampleKey(npcID, spawnTime, false), context.distribution)
	if (respawnSeconds) then
		MarkItemCovered(GetSampleKey(npcID, spawnTime, true), context.distribution)
	end

	local sample = {
		spawnTime = spawnTime,
		deathTime = respawnSeconds and (spawnTime - respawnSeconds) or nil,
		sender = sender,
		gap = isGap or nil,
		offline = offlineSeconds,
		shard = shardID ~= UNKNOWN_SHARD and shardID or nil,
		live = isLive or nil,
	}

	local knownKill = RSTelemetryDB.GetKill(shardID, npcID)
	if (knownKill and spawnTime > knownKill.timestamp) then

		if (not sample.deathTime and not IsRespawnTooLong(npcID, spawnTime - knownKill.timestamp)) then
			sample.deathTime = knownKill.timestamp
			local isGapChain, offlineSecondsChain = RSTelemetryDB.HasOfflineGap(knownKill.timestamp, spawnTime)
			sample.gap = isGapChain or nil
			sample.offline = offlineSecondsChain > 0 and offlineSecondsChain or nil
			RSTelemetryDB.IncreaseStat("chainsCompleted")
		end
		RSTelemetryDB.ClearKill(shardID, npcID)
	end

	local isAdded, rejectionReason = RSTelemetryDB.AddSample(npcID, sample)
	if (isAdded) then
		RSTelemetryDB.IncreaseStat("samplesAccepted")
		RSLogger:PrintTelemetryDebugMessage(string.format("Muestra recibida de [%s]: NPC [%s] en Shard [%s].", sender, npcID, shardID))
	else
		RSTelemetryDB.IncreaseStat("samplesNotAdded")
		RSTelemetryDB.IncreaseStat("samplesNotAdded_"..rejectionReason)
	end
end

local function ReceiveKill(sender, npcID, deathTime, shardID, mapID, spawnTime, context)
	local isDryRun = context.isDryRun
	if (not IsNpcSupported(npcID) or not RSTelemetryDB.IsValidKill(npcID, shardID, deathTime, mapID)) then
		RSTelemetryDB.IncreaseStat(isDryRun and "loopbackInvalid" or "rejectedInvalid")
		return
	end

	if (isDryRun) then
		RSTelemetryDB.IncreaseStat("loopbackValid")
		return
	end

	if (not RSTelemetryDB.IsGuidTimeReliable()) then
		RSTelemetryDB.IncreaseStat("ignoredLive")
		return
	end

	MarkItemCovered(GetKillKey(npcID, shardID), context.distribution)

	if (spawnTime and spawnTime < deathTime) then
		ReceiveSample(sender, npcID, spawnTime, nil, shardID, false, nil, false, context)
	end

	local knownKill = RSTelemetryDB.GetKill(shardID, npcID)
	if (knownKill and knownKill.timestamp >= deathTime - 5) then
		RSTelemetryDB.IncreaseStat("killsKnown")
		return
	end

	RSTelemetryDB.SetKill(shardID, npcID, deathTime, mapID, sender)
	RSTelemetryDB.IncreaseStat("killsAccepted")
	RSLogger:PrintTelemetryDebugMessage(string.format("Muerte recibida: NPC [%s] en Shard [%s] a las %s.", npcID, shardID, date("%H:%M:%S", deathTime)))
end

local syncRequestTime = nil
local answerers = {}
local pendingResponses = {}
local requestsSeen = {}
local claimedRequests = {}
local responseTimes = {}

local function IsSyncResponseExpected()
	return syncRequestTime ~= nil and (GetTime() - syncRequestTime) < RSConstants.TELEMETRY_SYNC_RECEIVE_WINDOW
end

local function StartSyncWindow()
	if (not IsSyncResponseExpected()) then
		wipe(answerers)
	end

	syncRequestTime = GetTime()
end

function RSTelemetryComm.RequestSync()
	if (not RSConfigDB.IsTelemetryEnabled() or not IsInGuild() or IsSendingRestricted()) then
		return
	end

	local guildName = GetGuildInfo("player")
	if (not guildName) then
		return
	end

	local now = GetServerTime()
	local lastRequestTime, lastGuildName = RSTelemetryDB.GetLastSyncRequest()
	if (lastGuildName == guildName and (now - lastRequestTime) < RSConstants.TELEMETRY_SYNC_COOLDOWN) then
		return
	end

	RSTelemetryDB.SetLastSyncRequest(now, guildName)
	StartSyncWindow()
	RSTelemetryComm:SendCommMessage(RSConstants.TELEMETRY_COMM_PREFIX, ITEM_REQUEST, "GUILD", nil, "BULK")
	RSTelemetryDB.IncreaseStat("syncRequestsSent")
	return true
end

local lastGroupRequestTime = nil
local wasInGroup = false

function RSTelemetryComm.RequestGroupSync(attempt)
	attempt = attempt or 1
	local distribution = GetGroupDistribution()
	if (not RSConfigDB.IsTelemetryEnabled() or not distribution) then
		return
	end

	if (IsSendingRestricted()) then
		if (attempt < RSConstants.TELEMETRY_SYNC_GROUP_MAX_ATTEMPTS) then
			C_Timer.After(RSConstants.TELEMETRY_SYNC_GROUP_RETRY_INTERVAL, function()
				RunProtected(RSTelemetryComm.RequestGroupSync, attempt + 1)
			end)
		end
		return
	end

	local now = GetTime()
	local cooldown = RSConstants.DEBUG_MODE and RSConstants.TELEMETRY_SYNC_GROUP_DEBUG_COOLDOWN or RSConstants.TELEMETRY_SYNC_GROUP_COOLDOWN
	if (lastGroupRequestTime and (now - lastGroupRequestTime) < cooldown) then
		return
	end

	lastGroupRequestTime = now
	StartSyncWindow()
	RSTelemetryComm:SendCommMessage(RSConstants.TELEMETRY_COMM_PREFIX, ITEM_REQUEST, distribution, nil, "BULK")
	RSTelemetryDB.IncreaseStat("syncRequestsSent")
	return true
end

function RSTelemetryComm.ForceSync()
	lastGroupRequestTime = nil
	RSTelemetryDB.SetLastSyncRequest(0, nil)
	return RSTelemetryComm.RequestSync() == true, RSTelemetryComm.RequestGroupSync() == true
end

function RSTelemetryComm.OnGroupRosterUpdate()
	local isInGroup = GetGroupDistribution() ~= nil
	if (isInGroup and not wasInGroup) then
		C_Timer.After(RSConstants.TELEMETRY_SYNC_GROUP_DELAY, function()
			RunProtected(RSTelemetryComm.RequestGroupSync)
		end)
	end

	wasInGroup = isInGroup
end

local function CountRecentResponses()
	local now = GetTime()
	local count = 0
	for index = #responseTimes, 1, -1 do
		if ((now - responseTimes[index]) > 60) then
			table.remove(responseTimes, index)
		else
			count = count + 1
		end
	end

	return count
end

local function BuildMessages(texts)
	local messages = {}
	local currentTexts = {}
	local length = 0
	for _, text in ipairs(texts) do
		if (#currentTexts > 0 and length + #text + 1 > RSConstants.TELEMETRY_COMM_MAX_LENGTH) then
			table.insert(messages, table.concat(currentTexts, ITEM_SEPARATOR))
			currentTexts = {}
			length = 0
		end

		table.insert(currentTexts, text)
		length = length + #text + 1
	end

	if (#currentTexts > 0) then
		table.insert(messages, table.concat(currentTexts, ITEM_SEPARATOR))
	end

	return messages
end

local function SendSyncMessage(requesterName, messages, index, deadline)
	if (not messages[index] or not RSConfigDB.IsTelemetryEnabled() or GetTime() > deadline) then
		return
	end

	if (IsSendingRestricted()) then
		C_Timer.After(RSConstants.TELEMETRY_SYNC_MESSAGE_INTERVAL, function()
			RunProtected(SendSyncMessage, requesterName, messages, index, deadline)
		end)
		return
	end

	RSTelemetryComm:SendCommMessage(RSConstants.TELEMETRY_COMM_PREFIX, messages[index], "WHISPER", requesterName, "BULK")
	RSTelemetryDB.IncreaseStat("syncMessagesSent")

	if (messages[index + 1]) then
		C_Timer.After(RSConstants.TELEMETRY_SYNC_MESSAGE_INTERVAL, function()
			RunProtected(SendSyncMessage, requesterName, messages, index + 1, deadline)
		end)
	end
end

local function RespondToRequest(requesterHash)
	local pending = pendingResponses[requesterHash]
	pendingResponses[requesterHash] = nil

	if (not pending) then
		RSTelemetryDB.IncreaseStat("syncResponsesCancelled")
		return
	end

	local channel = pending.isGuild and (IsInGuild() and "GUILD" or nil) or GetGroupDistribution()
	if (not RSConfigDB.IsTelemetryEnabled() or not channel or IsSendingRestricted()) then
		return
	end
	local requesterName = pending.name

	if (CountRecentResponses() >= RSConstants.TELEMETRY_SYNC_MAX_RESPONSES_PER_MINUTE) then
		RSTelemetryDB.IncreaseStat("syncResponsesLimited")
		return
	end

	local texts = {}
	local recentSamples = RSTelemetryDB.GetRecentRespawnSamples(RSConstants.TELEMETRY_SYNC_MAX_ITEMS, RSConstants.TELEMETRY_MAX_SAMPLES_PER_SENDER, requesterHash)
	for _, recentSample in ipairs(recentSamples) do
		local sample = recentSample.sample
		table.insert(texts, string.format("%s,%d,%d,%d,%s%s", ITEM_SAMPLE, recentSample.npcID, sample.spawnTime, sample.spawnTime - sample.deathTime, sample.shard or UNKNOWN_SHARD, GetOfflineFields(sample)))
	end
	if (#texts == 0) then
		return
	end

	table.insert(responseTimes, GetTime())
	RSTelemetryComm:SendCommMessage(RSConstants.TELEMETRY_COMM_PREFIX, ITEM_CLAIM..","..requesterHash, channel, nil, "BULK")

	local messages = BuildMessages(texts)
	local deadline = (requestsSeen[requesterHash] or GetTime()) + RSConstants.TELEMETRY_SYNC_RECEIVE_WINDOW
	C_Timer.After(RSConstants.TELEMETRY_SYNC_MESSAGE_INTERVAL, function()
		RunProtected(SendSyncMessage, requesterName, messages, 1, deadline)
	end)
end

local function ScheduleResponse(requesterHash, requesterName, isGuild, onlyIfUnclaimed)
	if (pendingResponses[requesterHash] or (onlyIfUnclaimed and (claimedRequests[requesterHash] or not RSConfigDB.IsTelemetryEnabled()))) then
		return
	end

	local availableSamples = #RSTelemetryDB.GetRecentRespawnSamples(RSConstants.TELEMETRY_SYNC_MAX_ITEMS, RSConstants.TELEMETRY_MAX_SAMPLES_PER_SENDER, requesterHash)
	if (availableSamples == 0) then
		return
	end

	pendingResponses[requesterHash] = { name = requesterName, isGuild = isGuild }

	local jitter = RSConstants.TELEMETRY_SYNC_RESPONSE_JITTER
	if (onlyIfUnclaimed) then
		local onlineMembers = (isGuild and select(3, GetNumGuildMembers()) or GetNumGroupMembers()) or 0
		jitter = math.max(jitter, math.min(RSConstants.TELEMETRY_SYNC_SECOND_CHANCE_MAX_JITTER, onlineMembers / 5))
	end

	local poorness = 1 - math.min(1, availableSamples / RSConstants.TELEMETRY_SYNC_MAX_ITEMS)
	local delay = RSConstants.TELEMETRY_SYNC_RESPONSE_DELAY + (jitter * (0.5 * poorness + 0.5 * math.random()))
	C_Timer.After(delay, function()
		RunProtected(RespondToRequest, requesterHash)
	end)
end

local function ReceiveRequest(requesterHash, requesterName, isGuild)
	RSTelemetryDB.IncreaseStat("syncRequestsReceived")

	local now = GetTime()
	if (requestsSeen[requesterHash] and (now - requestsSeen[requesterHash]) < RSConstants.TELEMETRY_SYNC_REQUEST_MEMORY) then
		return
	end
	requestsSeen[requesterHash] = now
	claimedRequests[requesterHash] = nil

	for hash, time in pairs(requestsSeen) do
		if ((now - time) >= RSConstants.TELEMETRY_SYNC_REQUEST_MEMORY) then
			requestsSeen[hash] = nil
			claimedRequests[hash] = nil
		end
	end

	if (pendingResponses[requesterHash] or CountRecentResponses() >= RSConstants.TELEMETRY_SYNC_MAX_RESPONSES_PER_MINUTE) then
		return
	end

	local onlineMembers = isGuild and select(3, GetNumGuildMembers()) or GetNumGroupMembers()
	local expectedResponders = RSConstants.TELEMETRY_SYNC_EXPECTED_RESPONDERS
	if (not onlineMembers or onlineMembers < 1 or (onlineMembers > expectedResponders and math.random() > expectedResponders / onlineMembers)) then

		RSTelemetryDB.IncreaseStat("syncRequestsSkipped")
		C_Timer.After(RSConstants.TELEMETRY_SYNC_SECOND_CHANCE_DELAY, function()
			RunProtected(ScheduleResponse, requesterHash, requesterName, isGuild, true)
		end)
		return
	end

	ScheduleResponse(requesterHash, requesterName, isGuild)
end

local function IsValidOptionalNumber(text, number)
	return (text == nil or text == "" or number ~= nil)
end

local function GetOwnHash()
	return RSTelemetryComm.GetSenderHash(GetUnitName("player", true))
end

local function IsRequestDistribution(distribution)
	return distribution == "GUILD" or distribution == "PARTY" or distribution == "RAID" or distribution == "INSTANCE_CHAT"
end

local function ReceiveItem(sender, text, context)
	local itemType, npcIDText, timeText, field4, field5, field6, field7, field8 = strsplit(",", text)

	if (itemType == ITEM_REQUEST or itemType == ITEM_CLAIM) then
		if (not IsRequestDistribution(context.distribution)) then
			return
		end

		if (context.isDryRun) then
			RSTelemetryDB.IncreaseStat("loopbackValid")
		elseif (itemType == ITEM_REQUEST) then
			ReceiveRequest(sender, context.senderName, context.distribution == "GUILD")
		elseif (npcIDText) then

			RSTelemetryDB.IncreaseStat("syncClaimsReceived")
			pendingResponses[npcIDText] = nil
			if (requestsSeen[npcIDText]) then
				claimedRequests[npcIDText] = true
			end

			if (npcIDText == GetOwnHash()) then
				answerers[RSTelemetryComm.GetSenderHash(context.senderName)] = GetTime()
			end
		end

		return
	end

	local npcID = ParseNumber(npcIDText)
	local timestamp = ParseNumber(timeText)
	if (not npcID or not timestamp) then
		return
	end

	if (itemType == ITEM_KILL) then
		local mapID = ParseNumber(field5)
		local spawnTime = ParseNumber(field6)

		if (not IsValidOptionalNumber(field5, mapID) or not IsValidOptionalNumber(field6, spawnTime)) then
			RSTelemetryDB.IncreaseStat("rejectedInvalid")
			return
		end

		ReceiveKill(sender, npcID, timestamp, field4, mapID, (spawnTime and spawnTime > 0) and spawnTime or nil, context)
	elseif (itemType == ITEM_SAMPLE) then
		local respawnSeconds = ParseNumber(field4)
		if (not IsValidOptionalNumber(field4, respawnSeconds)) then
			RSTelemetryDB.IncreaseStat("rejectedInvalid")
			return
		end

		local offlineSeconds = ParseNumber(field7)
		if ((field6 ~= nil and field6 ~= "" and field6 ~= "1") or not IsValidOptionalNumber(field7, offlineSeconds) or (field8 ~= nil and field8 ~= "" and field8 ~= "L")) then
			RSTelemetryDB.IncreaseStat("rejectedInvalid")
			return
		end

		ReceiveSample(sender, npcID, timestamp, respawnSeconds, field5, field6 == "1", offlineSeconds, field8 == "L", context)
	end
end

local function ReceiveMessage(message, sender, isDryRun, distribution)

	if (distribution == "WHISPER") then
		if (not IsSyncResponseExpected()) then
			RSTelemetryDB.IncreaseStat("rejectedUnsolicited")
			return
		end

		local announcedAt = answerers[RSTelemetryComm.GetSenderHash(sender)]
		if (not announcedAt or (GetTime() - announcedAt) >= RSConstants.TELEMETRY_SYNC_RECEIVE_WINDOW) then
			RSTelemetryDB.IncreaseStat("rejectedNotAnswerer")
			return
		end
	end

	local items = { strsplit(ITEM_SEPARATOR, message) }
	if (not isDryRun) then
		RSTelemetryDB.IncreaseStat("messagesReceived")
		if (not IsSenderAllowed(sender, #items)) then
			RSTelemetryDB.IncreaseStat("rejectedRateLimit")
			return
		end
		if (not IsGlobalLimitAllowed(#items)) then
			RSTelemetryDB.IncreaseStat("rejectedGlobalLimit")
			return
		end
	end

	local senderHash = RSTelemetryComm.GetSenderHash(sender)
	if (not isDryRun) then
		RSTelemetryDB.AddStatSender(senderHash)
	end

	local context = { senderName = sender, distribution = distribution, isDryRun = isDryRun }
	for _, text in ipairs(items) do
		if (not isDryRun) then
			RSTelemetryDB.IncreaseStat("itemsReceived")
		end
		ReceiveItem(senderHash, text, context)
	end
end

function RSTelemetryComm:OnCommReceived(prefix, message, distribution, sender)
	if (prefix ~= RSConstants.TELEMETRY_COMM_PREFIX or issecretvalue(message) or issecretvalue(sender)) then
		return
	end
	if (type(message) ~= "string" or type(sender) ~= "string" or not RSConfigDB.IsTelemetryEnabled()) then
		return
	end

	local isOwnMessage = IsOwnMessage(sender)
	if (isOwnMessage and not RSConstants.DEBUG_TELEMETRY_LOOPBACK) then
		RSTelemetryDB.IncreaseStat("ownMessagesIgnored")
		return
	end

	RunProtected(RunMeasured, "receive", ReceiveMessage, message, sender, isOwnMessage, distribution)
end

local SIMULATED_SENDER = "SimPlayer-SimRealm"

function RSTelemetryComm.GetSimulatedSenderHash()
	return RSTelemetryComm.GetSenderHash(SIMULATED_SENDER)
end

function RSTelemetryComm.SimulateSyncResponse(npcIDs)
	local now = GetServerTime()
	local texts = {}
	for npcIndex, npcID in ipairs(npcIDs) do
		for index = 1, 4 do
			local spawnTime = now - (npcIndex * 4000) - (index * 900)
			table.insert(texts, string.format("%s,%d,%d,%d,%s", ITEM_SAMPLE, npcID, spawnTime, 400 + (index * 30), UNKNOWN_SHARD))
		end
	end

	syncRequestTime = GetTime()
	answerers[RSTelemetryComm.GetSenderHash(SIMULATED_SENDER)] = GetTime()
	for _, message in ipairs(BuildMessages(texts)) do
		RSTelemetryComm:OnCommReceived(RSConstants.TELEMETRY_COMM_PREFIX, message, "WHISPER", SIMULATED_SENDER)
	end

	return #texts
end

function RSTelemetryComm.Disable()
	RSTelemetryComm:UnregisterComm(RSConstants.TELEMETRY_COMM_PREFIX)
	wipe(pendingItems)
	wipe(pendingResponses)
	wipe(answerers)
	wipe(claimedRequests)
	syncRequestTime = nil
end

function RSTelemetryComm.Initialize()
	errorCount = 0
	wasInGroup = false
	RSTelemetryComm:RegisterComm(RSConstants.TELEMETRY_COMM_PREFIX)
	RSTelemetryComm.OnGroupRosterUpdate()

	local delay = RSConstants.TELEMETRY_SYNC_START_DELAY + (math.random() * 10)
	C_Timer.After(delay, function()
		RunProtected(RSTelemetryComm.RequestSync)
	end)
end
