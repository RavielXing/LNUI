
local ADDON_NAME, private = ...

local RSTelemetryDB = private.NewLib("RareScannerTelemetryDB")

local RSConstants = private.ImportLib("RareScannerConstants")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")

local MAX_KILL_CACHE_AGE = RSConstants.TELEMETRY_MAX_RESPAWN_SECONDS
local staleKillsCleaned = false

local function IsFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function RSTelemetryDB.IsGuidTimeReliable()
	return (select(4, GetBuildInfo()) or 0) < RSConstants.TELEMETRY_OBFUSCATED_GUID_BUILD
end

local function CleanStaleKills(telemetry)
	local now = GetServerTime()
	for shardID, npcKills in pairs(telemetry.recentKills) do
		for npcID, killData in pairs(npcKills) do
			if (type(killData) ~= "table" or not IsFiniteNumber(killData.timestamp) or (now - killData.timestamp) > MAX_KILL_CACHE_AGE) then
				npcKills[npcID] = nil
			end
		end

		if (next(npcKills) == nil) then
			telemetry.recentKills[shardID] = nil
		end
	end
end

local function GetTelemetry()
	if (not private.dbglobal) then
		return nil
	end

	local telemetry = private.dbglobal.telemetry
	if (not telemetry or telemetry.version ~= RSConstants.TELEMETRY_VERSION) then
		telemetry = {
			version = RSConstants.TELEMETRY_VERSION,
			npcs = {},
			recentKills = {},
		}
		private.dbglobal.telemetry = telemetry
	end

	if (not staleKillsCleaned) then
		staleKillsCleaned = true
		CleanStaleKills(telemetry)
	end

	return telemetry
end

function RSTelemetryDB.RegisterLogin()
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return
	end

	local now = GetServerTime()
	if (not IsFiniteNumber(now) or now <= 0) then
		return
	end

	if (not IsFiniteNumber(telemetry.lastOnline) or (now - telemetry.lastOnline) >= RSConstants.TELEMETRY_SESSION_BREAK_SECONDS) then
		telemetry.session = (telemetry.session or 0) + 1
		telemetry.seen = {}
		telemetry.seenCount = 0
	end

	telemetry.offline = telemetry.offline or {}
	if (IsFiniteNumber(telemetry.lastOnline) and telemetry.lastOnline > 0 and (now - telemetry.lastOnline) >= RSConstants.TELEMETRY_OFFLINE_MIN_SECONDS) then
		table.insert(telemetry.offline, { from = telemetry.lastOnline, to = now })
	end

	for index = #telemetry.offline, 1, -1 do
		local interval = telemetry.offline[index]
		if (type(interval) ~= "table" or not IsFiniteNumber(interval.to) or (now - interval.to) > MAX_KILL_CACHE_AGE) then
			table.remove(telemetry.offline, index)
		end
	end

	telemetry.lastOnline = now
end

function RSTelemetryDB.GetSession()
	local telemetry = GetTelemetry()
	return telemetry and telemetry.session or 0
end

function RSTelemetryDB.MarkZoneChange()
	local telemetry = GetTelemetry()
	if (telemetry) then
		telemetry.zoneChangedAt = GetServerTime()
	end
end

function RSTelemetryDB.GetZoneChangedAt()
	local telemetry = GetTelemetry()
	return telemetry and telemetry.zoneChangedAt or 0
end

function RSTelemetryDB.IsGuidSeen(guid)
	local telemetry = GetTelemetry()
	return telemetry ~= nil and telemetry.seen ~= nil and telemetry.seen[guid] == true
end

function RSTelemetryDB.SetGuidSeen(guid)
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return
	end

	telemetry.seen = telemetry.seen or {}
	if (telemetry.seen[guid]) then
		return
	end

	if ((telemetry.seenCount or 0) >= RSConstants.TELEMETRY_MAX_SEEN_GUIDS) then
		telemetry.seen = {}
		telemetry.seenCount = 0
	end
	telemetry.seen[guid] = true
	telemetry.seenCount = (telemetry.seenCount or 0) + 1
end

function RSTelemetryDB.UpdateLastOnline()
	local telemetry = GetTelemetry()
	local now = GetServerTime()
	if (telemetry and IsFiniteNumber(now) and now > 0) then
		telemetry.lastOnline = now
	end
end

function RSTelemetryDB.HasOfflineGap(fromTime, toTime)
	local telemetry = GetTelemetry()
	if (not telemetry or type(telemetry.offline) ~= "table") then
		return false, 0
	end

	local offlineSeconds = 0
	for _, interval in ipairs(telemetry.offline) do
		if (type(interval) == "table" and IsFiniteNumber(interval.from) and IsFiniteNumber(interval.to)) then
			offlineSeconds = offlineSeconds + math.max(0, math.min(toTime, interval.to) - math.max(fromTime, interval.from))
		end
	end

	offlineSeconds = math.floor(offlineSeconds)
	local isGap = offlineSeconds >= RSConstants.TELEMETRY_OFFLINE_GAP_SECONDS or (offlineSeconds > 0 and offlineSeconds >= (toTime - fromTime) * RSConstants.TELEMETRY_OFFLINE_GAP_RATIO)
	return isGap, offlineSeconds
end

local function RemoveOldestKillIfFull(telemetry)
	local killsCount = 0
	local oldest, oldestReceived = {}, {}
	for shardID, npcKills in pairs(telemetry.recentKills) do
		for npcID, killData in pairs(npcKills) do
			killsCount = killsCount + 1
			if (not oldest.timestamp or killData.timestamp < oldest.timestamp) then
				oldest = { shardID = shardID, npcID = npcID, timestamp = killData.timestamp }
			end
			if (killData.sender and (not oldestReceived.timestamp or killData.timestamp < oldestReceived.timestamp)) then
				oldestReceived = { shardID = shardID, npcID = npcID, timestamp = killData.timestamp }
			end
		end
	end

	local removed = oldestReceived.timestamp and oldestReceived or oldest
	if (killsCount >= RSConstants.TELEMETRY_MAX_RECENT_KILLS and removed.timestamp) then
		telemetry.recentKills[removed.shardID][removed.npcID] = nil
		if (next(telemetry.recentKills[removed.shardID]) == nil) then
			telemetry.recentKills[removed.shardID] = nil
		end
	end
end

function RSTelemetryDB.SetKill(shardID, npcID, timestamp, mapID, sender, session)
	local telemetry = GetTelemetry()
	if (not telemetry or not shardID or not npcID) then
		return
	end

	if (not timestamp) then
		local shardKills = telemetry.recentKills[shardID]
		if (shardKills) then
			shardKills[npcID] = nil

			if (next(shardKills) == nil) then
				telemetry.recentKills[shardID] = nil
			end
		end

		return
	end

	if (not (telemetry.recentKills[shardID] and telemetry.recentKills[shardID][npcID])) then
		RemoveOldestKillIfFull(telemetry)
	end

	if (not telemetry.recentKills[shardID]) then
		telemetry.recentKills[shardID] = {}
	end

	telemetry.recentKills[shardID][npcID] = {
		timestamp = timestamp,
		mapID = mapID,
		sender = sender,
		session = session,
	}
end

function RSTelemetryDB.GetKill(shardID, npcID)
	local telemetry = GetTelemetry()
	if (not telemetry or not shardID or not npcID or not telemetry.recentKills[shardID]) then
		return nil
	end

	local killData = telemetry.recentKills[shardID][npcID]
	if (killData and killData.timestamp and (GetServerTime() - killData.timestamp) <= MAX_KILL_CACHE_AGE) then

		if (not RSTelemetryDB.IsGuidTimeReliable() and killData.session ~= telemetry.session) then
			return nil
		end

		return killData
	end

	return nil
end

function RSTelemetryDB.GetLastKill(npcID, currentShardID, currentMapID)
	local telemetry = GetTelemetry()
	if (not telemetry or not npcID) then
		return nil
	end

	local currentShardKill = currentShardID and RSTelemetryDB.GetKill(currentShardID, npcID)
	if (currentShardKill) then
		return currentShardKill
	end

	local lastKill = nil
	for shardID in pairs(telemetry.recentKills) do
		local killData = RSTelemetryDB.GetKill(shardID, npcID)

		local isOtherLayer = (currentShardID and killData and killData.mapID == currentMapID)
		if (killData and not isOtherLayer and (not lastKill or killData.timestamp > lastKill.timestamp)) then
			lastKill = killData
		end
	end

	return lastKill
end

function RSTelemetryDB.IsValidShardID(shardID)
	return (type(shardID) == "string" and #shardID <= 32 and string.match(shardID, "^%d+%-%d+%-%d+$") ~= nil)
end

function RSTelemetryDB.IsValidKill(npcID, shardID, timestamp, mapID)
	if (not npcID or not RSNpcDB.GetInternalNpcInfo(npcID)) then
		return false
	end

	if (not RSTelemetryDB.IsValidShardID(shardID)) then
		return false
	end

	local now = GetServerTime()
	if (not IsFiniteNumber(timestamp) or timestamp > now + RSConstants.TELEMETRY_CLOCK_TOLERANCE_SECONDS or (now - timestamp) > MAX_KILL_CACHE_AGE) then
		return false
	end

	if (mapID ~= nil and not IsFiniteNumber(mapID)) then
		return false
	end

	return true
end

function RSTelemetryDB.GetKillShardIDs(npcID)
	local telemetry = GetTelemetry()
	local shardIDs = {}
	if (not telemetry) then
		return shardIDs
	end

	for shardID in pairs(telemetry.recentKills) do
		if (RSTelemetryDB.GetKill(shardID, npcID)) then
			table.insert(shardIDs, shardID)
		end
	end

	return shardIDs
end

function RSTelemetryDB.ClearKill(shardID, npcID)
	RSTelemetryDB.SetKill(shardID, npcID, nil, nil)
end

function RSTelemetryDB.IsObfuscatedGuidSample(sample)
	if (RSTelemetryDB.IsGuidTimeReliable() or sample.live) then
		return false
	end

	local launchTime = RSConstants.TELEMETRY_OBFUSCATED_GUID_TIME
	return (type(sample.deathTime) == "number" and sample.deathTime >= launchTime) or (type(sample.spawnTime) == "number" and sample.spawnTime >= launchTime)
end

local function IsValidSampleFormat(npcID, sample)
	if (not npcID or type(sample) ~= "table" or not RSNpcDB.GetInternalNpcInfo(npcID)) then
		return false
	end

	if (sample.sender ~= nil and (type(sample.sender) ~= "string" or #sample.sender > 40)) then
		return false
	end

	if (sample.gap ~= nil and sample.gap ~= true) then
		return false
	end

	if (sample.live ~= nil and sample.live ~= true) then
		return false
	end

	if (sample.shard ~= nil and not RSTelemetryDB.IsValidShardID(sample.shard)) then
		return false
	end

	if (sample.offline ~= nil and (not IsFiniteNumber(sample.offline) or sample.offline <= 0 or sample.offline ~= math.floor(sample.offline) or sample.offline > RSConstants.TELEMETRY_MAX_RESPAWN_SECONDS)) then
		return false
	end

	if (not IsFiniteNumber(sample.spawnTime) or sample.spawnTime <= 0) then
		return false
	end

	if (sample.mapID ~= nil and not IsFiniteNumber(sample.mapID)) then
		return false
	end

	if (sample.deathTime ~= nil) then
		if (not IsFiniteNumber(sample.deathTime)) then
			return false
		end

		local respawnSeconds = sample.spawnTime - sample.deathTime
		if (respawnSeconds < RSConstants.TELEMETRY_MIN_RESPAWN_SECONDS or respawnSeconds > RSConstants.TELEMETRY_MAX_RESPAWN_SECONDS) then
			return false
		end
	end

	return true
end

local function IsPlausibleRespawn(npcID, sample)
	if (not sample.deathTime) then
		return true
	end

	local minRespawn, maxRespawn = RSNpcDB.GetNpcRespawnRange(npcID)
	local respawnSeconds = sample.spawnTime - sample.deathTime
	local tolerance = RSConstants.TELEMETRY_STATIC_TOLERANCE_FACTOR

	if (minRespawn and respawnSeconds < minRespawn / tolerance) then
		return false
	end

	return not (maxRespawn and respawnSeconds > maxRespawn * tolerance)
end

local function GetSampleRejectionReason(npcID, sample)
	if (not IsValidSampleFormat(npcID, sample)) then

		if (type(sample) == "table" and IsFiniteNumber(sample.spawnTime) and IsFiniteNumber(sample.deathTime)) then
			local respawnSeconds = sample.spawnTime - sample.deathTime
			if (respawnSeconds < RSConstants.TELEMETRY_MIN_RESPAWN_SECONDS) then
				return "respawnTooShort"
			elseif (respawnSeconds > RSConstants.TELEMETRY_MAX_RESPAWN_SECONDS) then
				return "respawnTooLong"
			end
		end

		return "format"
	end

	if (RSTelemetryDB.IsObfuscatedGuidSample(sample)) then
		return "obfuscatedGuid"
	end

	if (not IsPlausibleRespawn(npcID, sample)) then
		return "implausible"
	end

	local now = GetServerTime()
	if (sample.spawnTime > now + RSConstants.TELEMETRY_CLOCK_TOLERANCE_SECONDS) then
		return "future"
	end

	if (not sample.deathTime and (now - sample.spawnTime) > RSConstants.TELEMETRY_MAX_RESPAWN_SECONDS) then
		return "tooOld"
	end

	return nil
end

function RSTelemetryDB.IsValidSample(npcID, sample)
	return GetSampleRejectionReason(npcID, sample) == nil
end

local function RemoveOldestSample(npcSamples)
	for index, sample in ipairs(npcSamples) do
		if (not sample.deathTime) then
			table.remove(npcSamples, index)
			return
		end
	end

	for index, sample in ipairs(npcSamples) do
		if (sample.gap) then
			table.remove(npcSamples, index)
			return
		end
	end

	for index, sample in ipairs(npcSamples) do
		if (sample.live) then
			table.remove(npcSamples, index)
			return
		end
	end

	table.remove(npcSamples, 1)
end

function RSTelemetryDB.AddSample(npcID, sample)
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return false, "noTelemetry"
	end

	local rejectionReason = GetSampleRejectionReason(npcID, sample)
	if (rejectionReason) then
		return false, rejectionReason
	end

	local npcData = telemetry.npcs[npcID]
	if (not npcData) then
		npcData = { samples = {} }
		telemetry.npcs[npcID] = npcData
	end

	local npcSamples = npcData.samples
	local senderSamples = 0
	for _, savedSample in ipairs(npcSamples) do
		if (savedSample.spawnTime == sample.spawnTime) then
			return false, "duplicate"
		end
		if (sample.sender and savedSample.sender == sample.sender) then
			senderSamples = senderSamples + 1
		end
	end
	if (senderSamples >= RSConstants.TELEMETRY_MAX_SAMPLES_PER_SENDER) then
		return false, "senderLimit"
	end

	table.insert(npcSamples, {
		spawnTime = sample.spawnTime,
		deathTime = sample.deathTime,
		mapID = sample.mapID,
		sender = sample.sender,
		gap = sample.gap,
		shard = sample.shard,
		offline = sample.offline,
		live = sample.live,
	})
	if (sample.gap) then
		RSTelemetryDB.IncreaseStat("samplesWithGap")
	end

	if (not RSConstants.DEBUG_MODE and #npcSamples > RSConstants.TELEMETRY_MAX_SAMPLES_PER_NPC) then
		RemoveOldestSample(npcSamples)
	end

	return true
end

function RSTelemetryDB.GetNpcData(npcID)
	local telemetry = GetTelemetry()
	if (not telemetry or not npcID) then
		return nil
	end

	return telemetry.npcs[npcID]
end

function RSTelemetryDB.GetTelemetryNpcCount()
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return 0
	end

	local count = 0
	for _ in pairs(telemetry.npcs) do
		count = count + 1
	end

	return count
end

function RSTelemetryDB.GetLastSyncRequest()
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return 0, nil
	end

	return telemetry.lastSyncRequest or 0, telemetry.lastSyncGuild
end

function RSTelemetryDB.SetLastSyncRequest(timestamp, guildName)
	local telemetry = GetTelemetry()
	if (telemetry) then
		telemetry.lastSyncRequest = timestamp
		telemetry.lastSyncGuild = guildName
	end
end

local function IsBetterSample(sample, otherSample)
	if (sample.gap ~= otherSample.gap) then
		return not sample.gap
	end

	return sample.spawnTime > otherSample.spawnTime
end

function RSTelemetryDB.GetRecentRespawnSamples(maxCount, maxPerNpc, excludedSender)
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return {}
	end

	local allSamples = {}
	for npcID, npcData in pairs(telemetry.npcs) do
		local newestSamples = {}
		for _, sample in ipairs(npcData.samples) do
			if (sample.deathTime and (not excludedSender or sample.sender ~= excludedSender)) then

				local position = #newestSamples + 1
				while (position > 1 and IsBetterSample(sample, newestSamples[position - 1])) do
					position = position - 1
				end

				if (position <= maxPerNpc) then
					table.insert(newestSamples, position, sample)
					newestSamples[maxPerNpc + 1] = nil
				end
			end
		end

		for _, sample in ipairs(newestSamples) do
			table.insert(allSamples, { npcID = npcID, sample = sample })
		end
	end

	table.sort(allSamples, function(a, b)
		return a.sample.spawnTime > b.sample.spawnTime
	end)

	local recentSamples = {}
	for _, npcSample in ipairs(allSamples) do
		if (#recentSamples >= maxCount) then
			break
		end

		table.insert(recentSamples, npcSample)
	end

	return recentSamples
end

function RSTelemetryDB.RemoveSamplesBySender(senderHash)
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return 0
	end

	local removedCount = 0
	for npcID, npcData in pairs(telemetry.npcs) do
		for index = #npcData.samples, 1, -1 do
			if (npcData.samples[index].sender == senderHash) then
				table.remove(npcData.samples, index)
				removedCount = removedCount + 1
			end
		end

		if (#npcData.samples == 0) then
			telemetry.npcs[npcID] = nil
		end
	end

	return removedCount
end

function RSTelemetryDB.GetAllKills()
	local kills = {}
	local telemetry = GetTelemetry()
	if (telemetry) then
		for shardID, npcKills in pairs(telemetry.recentKills) do
			for npcID, killData in pairs(npcKills) do
				table.insert(kills, { npcID = npcID, shardID = shardID, timestamp = killData.timestamp, mapID = killData.mapID })
			end
		end
	end

	return kills
end

function RSTelemetryDB.GetAllTelemetryNpcs()
	local telemetry = GetTelemetry()
	local npcs = {}
	if (telemetry) then
		for npcID, npcData in pairs(telemetry.npcs) do
			npcs[npcID] = npcData
		end
	end

	return npcs
end

function RSTelemetryDB.RemoveNpc(npcID)
	local telemetry = GetTelemetry()
	if (telemetry) then
		telemetry.npcs[npcID] = nil
	end
end

function RSTelemetryDB.CleanNpcData(npcID)
	local telemetry = GetTelemetry()
	local npcData = telemetry and telemetry.npcs[npcID]
	if (not npcData) then
		return
	end

	npcData.respawnCount, npcData.lastRespawn, npcData.minRespawn, npcData.maxRespawn = nil, nil, nil, nil

	for index = #npcData.samples, 1, -1 do
		local sample = npcData.samples[index]
		sample.id = nil
		if (not IsValidSampleFormat(npcID, sample) or RSTelemetryDB.IsObfuscatedGuidSample(sample) or not IsPlausibleRespawn(npcID, sample)) then
			table.remove(npcData.samples, index)
		end
	end

	if (#npcData.samples == 0) then
		telemetry.npcs[npcID] = nil
	end
end

function RSTelemetryDB.IncreaseStat(statName, amount)
	local telemetry = RSConstants.DEBUG_MODE and GetTelemetry()
	if (not telemetry) then
		return
	end

	telemetry.stats = telemetry.stats or {}
	telemetry.stats[statName] = (telemetry.stats[statName] or 0) + (amount or 1)
end

function RSTelemetryDB.MaxStat(statName, value)
	local telemetry = RSConstants.DEBUG_MODE and GetTelemetry()
	if (not telemetry) then
		return
	end

	telemetry.stats = telemetry.stats or {}
	if (not telemetry.stats[statName] or value > telemetry.stats[statName]) then
		telemetry.stats[statName] = value
	end
end

function RSTelemetryDB.AddStatSender(senderHash)
	local telemetry = RSConstants.DEBUG_MODE and GetTelemetry()
	if (not telemetry) then
		return
	end

	telemetry.statSenders = telemetry.statSenders or {}
	telemetry.statSenders[senderHash] = true
end

function RSTelemetryDB.ResetStats()
	local telemetry = GetTelemetry()
	if (telemetry) then
		telemetry.stats = nil
		telemetry.statSenders = nil
	end
end

function RSTelemetryDB.GetStats()
	local telemetry = GetTelemetry()
	if (not telemetry) then
		return {}, 0
	end

	local sendersCount = 0
	for _ in pairs(telemetry.statSenders or {}) do
		sendersCount = sendersCount + 1
	end

	return telemetry.stats or {}, sendersCount
end

function RSTelemetryDB.ResetProposals()
	local telemetry = RSConstants.DEBUG_MODE and GetTelemetry()
	if (telemetry) then
		telemetry.proposals = {}
	end
end

function RSTelemetryDB.SetProposal(npcID, line)
	local telemetry = RSConstants.DEBUG_MODE and GetTelemetry()
	if (telemetry) then
		telemetry.proposals = telemetry.proposals or {}
		telemetry.proposals[npcID] = line
	end
end

function RSTelemetryDB.GetProposals()
	local telemetry = GetTelemetry()
	return telemetry and telemetry.proposals or {}
end

function RSTelemetryDB.ResetTelemetry()
	if (private.dbglobal) then
		private.dbglobal.telemetry = nil
	end
end
