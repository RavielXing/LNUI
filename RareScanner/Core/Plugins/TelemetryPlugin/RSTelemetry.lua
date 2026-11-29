
local ADDON_NAME, private = ...

local RSTelemetry = private.NewLib("RareScannerTelemetry")

local AL = LibStub("AceLocale-3.0"):GetLocale("RareScanner", false)

local RSConstants = private.ImportLib("RareScannerConstants")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSTelemetryDB = private.ImportLib("RareScannerTelemetryDB")
local RSTelemetryEngine = private.ImportLib("RareScannerTelemetryEngine")
local RSTelemetryComm = private.ImportLib("RareScannerTelemetryComm")
local RSTelemetryExport = private.ImportLib("RareScannerTelemetryExport")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSMapDB = private.ImportLib("RareScannerMapDB")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSRoutines = private.ImportLib("RareScannerRoutines")
local RSUtils = private.ImportLib("RareScannerUtils")
local RSTimeUtils = private.ImportLib("RareScannerTimeUtils")

local heartbeat = nil
local wasInGroup = nil

function RSTelemetry.InitializeComm()
	if (RSConfigDB.IsTelemetryEnabled()) then

		RSTelemetryDB.RegisterLogin()
		if (not heartbeat) then
			heartbeat = C_Timer.NewTicker(RSConstants.TELEMETRY_HEARTBEAT_SECONDS, RSTelemetryDB.UpdateLastOnline)
		end

		RSTelemetryComm.Initialize()
	end
end

function RSTelemetry.OnLogout()

	if (heartbeat) then
		RSTelemetryDB.UpdateLastOnline()
	end
end

function RSTelemetry.OnZoneChanged(isReloadingUi)
	if (not isReloadingUi and RSConfigDB.IsTelemetryEnabled() and not RSTelemetryDB.IsGuidTimeReliable()) then
		RSTelemetryDB.MarkZoneChange()
	end
end

function RSTelemetry.OnGroupRosterUpdate()
	if (RSConfigDB.IsTelemetryEnabled()) then

		local isInGroup = IsInGroup() or IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
		if (wasInGroup ~= nil and wasInGroup ~= isInGroup) then
			RSTelemetry.OnZoneChanged(false)
		end
		wasInGroup = isInGroup

		RSTelemetryComm.OnGroupRosterUpdate()
	end
end

function RSTelemetry.DisableComm()
	if (heartbeat) then
		heartbeat:Cancel()
		heartbeat = nil
	end

	wasInGroup = nil
	RSTelemetryComm.Disable()
end

local npcsOnlyInInstances = {}

local function IsNpcOnlyInInstances(npcID, npcInfo)
	if (npcsOnlyInInstances[npcID] == nil) then
		local zoneIDs = type(npcInfo.zoneID) == "table" and npcInfo.zoneID or { [npcInfo.zoneID] = true }
		local onlyInInstances = next(zoneIDs) ~= nil
		for zoneID in pairs(zoneIDs) do
			if (not RSMapDB.IsMapInAnyContinent(zoneID, RSConstants.TELEMETRY_IGNORED_CONTINENTS)) then
				onlyInInstances = false
				break
			end
		end

		npcsOnlyInInstances[npcID] = onlyInInstances
	end

	return npcsOnlyInInstances[npcID]
end

function RSTelemetry.IsNpcSupported(npcID)
	if (not npcID) then
		return false
	end

	local npcInfo = RSNpcDB.GetInternalNpcInfo(npcID)
	if (not npcInfo) then
		return false
	end

	if (npcInfo.custom) then
		return false
	end

	if (IsNpcOnlyInInstances(npcID, npcInfo)) then
		return false
	end

	if (npcInfo.reset == false) then
		return false
	end

	if (RSNpcDB.IsNpcManualEvent(npcID) or RSNpcDB.IsNpcSpawnFinal(npcID)) then
		return false
	end

	if (RSUtils.Contains(RSConstants.IGNORED_VIGNETTES_NPCS, npcID) or RSUtils.Contains(RSConstants.IGNORED_FRIENDLY_NPCS, npcID)) then
		return false
	end

	return true
end

local function StartMeasure()
	return RSConstants.DEBUG_MODE and debugprofilestop() or nil
end

local function EndMeasure(statPrefix, startTime)
	if (startTime) then
		local microseconds = math.floor((debugprofilestop() - startTime) * 1000)
		RSTelemetryDB.IncreaseStat(statPrefix.."Count")
		RSTelemetryDB.IncreaseStat(statPrefix.."TotalMicros", microseconds)
		RSTelemetryDB.MaxStat(statPrefix.."MaxMicros", microseconds)
	end
end

local hookErrorCount = 0

local function RunHook(func, ...)
	if (hookErrorCount >= RSConstants.TELEMETRY_HOOK_MAX_ERRORS) then
		return
	end

	local isOk, errorMessage = pcall(func, ...)
	if (not isOk) then
		hookErrorCount = hookErrorCount + 1
		RSTelemetryDB.IncreaseStat("hookErrors")
		RSLogger:PrintTelemetryDebugMessage(string.format("Error en un enganche (%s/%s): %s", hookErrorCount, RSConstants.TELEMETRY_HOOK_MAX_ERRORS, tostring(errorMessage)))
	end
end

local function OnEntityFound(npcID, vignetteInfo, mapID)
	if (not RSConfigDB.IsTelemetryEnabled() or not vignetteInfo) then
		return
	end

	RSTelemetryDB.IncreaseStat("sightings")
	if (not RSConstants.IsNpcAtlas(vignetteInfo.atlasName) or not RSTelemetry.IsNpcSupported(npcID)) then
		RSTelemetryDB.IncreaseStat("sightingsNotSupported")
		return
	end

	local guid = vignetteInfo.objectGUID
	if (issecretvalue(guid) or not guid) then
		guid = vignetteInfo.vignetteGUID
	end
	RSTelemetryEngine.RecordSighting(npcID, guid, mapID)
end

function RSTelemetry.OnEntityFound(npcID, vignetteInfo, mapID)
	local startTime = StartMeasure()
	RunHook(OnEntityFound, npcID, vignetteInfo, mapID)
	EndMeasure("found", startTime)
end

function RSTelemetry.OnCreatureSeen(guid)
	if (not RSConfigDB.IsTelemetryEnabled()) then
		return
	end

	local startTime = StartMeasure()
	RunHook(RSTelemetryEngine.UpdateCurrentShard, guid)
	EndMeasure("seen", startTime)
end

local recentDeadGuids = {}

local function OnEntityDied(npcID, guid)
	if (not RSConfigDB.IsTelemetryEnabled() or issecretvalue(guid) or not guid) then
		return
	end
	RSTelemetryDB.IncreaseStat("deaths")
	if (not RSTelemetry.IsNpcSupported(npcID)) then
		RSTelemetryDB.IncreaseStat("deathsNotSupported")
		return
	end

	if (recentDeadGuids[guid]) then
		RSTelemetryDB.IncreaseStat("deathsRepeated")
		return
	end
	recentDeadGuids[guid] = true

	RSTelemetryEngine.RecordDeath(npcID, guid)
end

function RSTelemetry.OnEntityDied(npcID, guid)
	local startTime = StartMeasure()
	RunHook(OnEntityDied, npcID, guid)
	EndMeasure("died", startTime)
end

function RSTelemetry.GetEstimatedRespawn(npcID)
	if (not RSConfigDB.IsTelemetryEnabled()) then
		return nil
	end

	local isOk, estimate = pcall(RSTelemetryEngine.GetEstimatedRespawn, npcID)
	if (not isOk) then
		RSTelemetryDB.IncreaseStat("estimateErrors")
		RSLogger:PrintTelemetryDebugMessage(string.format("Error al estimar el respawn del NPC [%s]: %s", npcID, tostring(estimate)))
		return nil
	end

	return estimate
end

local function FormatDuration(seconds)
	if (not seconds) then
		return AL["TELEMETRY_UNKNOWN"]
	end

	return RSTimeUtils.FormatShortDuration(seconds)
end

local function Value(value)
	return RSUtils.TextColor(tostring(value), "FFFFFF")
end

local function GetTargetNpcID()
	local targetGuid = UnitGUID("target")
	if (not issecretvalue(targetGuid) and targetGuid) then
		local isValid, npcID = RSTelemetryEngine.ParseCreatureGUID(targetGuid)
		if (isValid) then
			return npcID
		end
	end

	return nil
end

local function PrintNpcReport(npcID)
	local est = RSTelemetryEngine.GetEstimatedRespawn(npcID)
	local npcName = RSNpcDB.GetNpcName(npcID) or "NPC "..npcID

	RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_REPORT_TITLE"], RSUtils.TextColor(npcName, "FFCC00"), npcID))

	if (not est) then
		RSLogger:PrintTelemetryMessage(AL["TELEMETRY_NO_DATA"])
		return
	end

	if (est.isTriggered) then
		RSLogger:PrintTelemetryMessage(AL["TELEMETRY_TYPE_SUMMONED"])
	end
	if (est.nonResetting) then
		RSLogger:PrintTelemetryMessage(AL["TELEMETRY_TYPE_NON_RESETTING"])
	end

	if (est.hasStaticConfig) then
		local spawnInfo = RSNpcDB.GetNpcSpawnInfo(npcID)
		if (spawnInfo.exact) then
			RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_DATABASE_EXACT"], Value(FormatDuration(spawnInfo.exact))))
		elseif (spawnInfo.min or spawnInfo.max) then
			RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_DATABASE_RANGE"], Value(FormatDuration(spawnInfo.min)), Value(FormatDuration(spawnInfo.max))))
		end
		if (spawnInfo.onTime) then
			RSLogger:PrintTelemetryMessage(AL["TELEMETRY_DATABASE_SCHEDULE"])
		end
	end

	if (est.isLearnedSchedule) then
		local minutes = {}
		for _, minute in ipairs(est.schedule.minutes) do
			table.insert(minutes, string.format(":%02d", minute))
		end
		RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_LEARNED_SCHEDULE"], Value(table.concat(minutes, " "))))
	end

	if (est.secondsUntilNext and est.nextClock) then
		RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_NEXT_RESPAWN"], Value(FormatDuration(est.secondsUntilNext)), Value(est.nextClock)))
	end

	if (est.samples > 0) then
		RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_SAMPLES"], Value(est.samples), Value(est.respawnSamples)))
		if (est.respawnSamples > 0) then

			if (est.isExactRespawn and not est.hasStaticConfig) then
				RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_EXACT_LEARNED"], Value(FormatDuration(est.minRespawn))))
			elseif (est.observedMinRespawn == est.observedMaxRespawn) then
				RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_RESPAWN_UNCONFIRMED"], Value(FormatDuration(est.observedMinRespawn))))
			else
				RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_OBSERVED_RANGE"], Value(FormatDuration(est.observedMinRespawn)), Value(FormatDuration(est.observedMaxRespawn))))
			end
			RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_LAST_RESPAWN"], Value(FormatDuration(est.lastRespawn))))
		end
	elseif (not est.hasStaticConfig) then
		RSLogger:PrintTelemetryMessage(AL["TELEMETRY_NOT_ENOUGH_SAMPLES"])
	end
end

local function PrintStats()
	local stats, sendersCount = RSTelemetryDB.GetStats()
	RSLogger:PrintTelemetryDebugMessage("Estadísticas de comunicaciones:")

	local statNames = {}
	for statName in pairs(stats) do
		table.insert(statNames, statName)
	end
	table.sort(statNames)

	for _, statName in ipairs(statNames) do
		RSLogger:PrintTelemetryDebugMessage(string.format("  %s: %d", statName, stats[statName]))
	end
	RSLogger:PrintTelemetryDebugMessage(string.format("  Remitentes distintos: %d", sendersCount))
end

local MAX_PROPOSALS_PRINTED = 15

local function PrintProposals()
	local lines = {}
	for _, line in pairs(RSTelemetryDB.GetProposals()) do
		table.insert(lines, line)
	end
	table.sort(lines)

	RSLogger:PrintTelemetryDebugMessage(string.format("Propuestas para NPC_SPAWN_INFO: %d (se guardan completas en el fichero de variables)", #lines))
	for index = 1, math.min(#lines, MAX_PROPOSALS_PRINTED) do
		RSLogger:PrintTelemetryDebugMessage("  "..lines[index])
	end
end

local SIMULATED_NPCS_COUNT = 3

local function SimulateSync()
	local npcIDs = {}
	for npcID in pairs(RSNpcDB.GetAllInternalNpcInfo()) do
		if (RSTelemetry.IsNpcSupported(npcID)) then
			table.insert(npcIDs, npcID)
		end
	end
	table.sort(npcIDs)
	for index = #npcIDs, SIMULATED_NPCS_COUNT + 1, -1 do
		npcIDs[index] = nil
	end

	local samplesCount = RSTelemetryComm.SimulateSyncResponse(npcIDs)
	RSLogger:PrintTelemetryDebugMessage(string.format("Simuladas %d muestras recibidas por susurro de otro jugador. Mira '/rs %s %s'. Para borrarlas: '/rs %s %s'.", samplesCount, RSConstants.CMD_TELEMETRY, RSConstants.CMD_TELEMETRY_STATS, RSConstants.CMD_TELEMETRY, RSConstants.CMD_TELEMETRY_SIMSYNC_CLEAR))
end

local function ClearSimulatedSync()
	local removedCount = RSTelemetryDB.RemoveSamplesBySender(RSTelemetryComm.GetSimulatedSenderHash())
	RSLogger:PrintTelemetryDebugMessage(string.format("Borradas %d muestras simuladas.", removedCount))
end

function RSTelemetry.CreateMaintenanceRoutine()
	local maintenanceRoutine = RSRoutines.LoopRoutineNew()
	maintenanceRoutine:Init(
		function()
			RSTelemetryDB.ResetProposals()
			return RSTelemetryDB.GetAllTelemetryNpcs()
		end,
		function(context, npcID)
			if (not RSTelemetry.IsNpcSupported(npcID)) then
				RSTelemetryDB.RemoveNpc(npcID)
				return
			end

			RSTelemetryDB.CleanNpcData(npcID)
			if (RSConstants.DEBUG_MODE) then
				local proposal, samplesCount, alternative = RSTelemetryEngine.GetSpawnInfoProposal(npcID)
				if (proposal) then
					local alternativeText = alternative and (" [it also fits "..alternative.."]") or ""
					RSTelemetryDB.SetProposal(npcID, string.format("[%d] = %s, -- %s (%d)%s", npcID, proposal, RSNpcDB.GetNpcName(npcID) or "", samplesCount, alternativeText))
				end
			end
		end,
		function(context)
			RSLogger:PrintTelemetryDebugMessage("Limpiados los datos de telemetría")
		end
	)

	return maintenanceRoutine
end

local function RequestSync()
	local isGuildAsked, isGroupAsked = RSTelemetryComm.ForceSync()
	if (isGuildAsked or isGroupAsked) then
		RSLogger:PrintTelemetryDebugMessage(string.format("Petición de datos enviada a: %s%s.", isGuildAsked and "hermandad " or "", isGroupAsked and "grupo" or ""))
	else
		RSLogger:PrintTelemetryDebugMessage("No se ha enviado ninguna petición (sin hermandad ni grupo, o el chat está restringido).")
	end
end

local DEBUG_REPORTS = {
	[RSConstants.CMD_TELEMETRY_STATS] = PrintStats,
	[RSConstants.CMD_TELEMETRY_STATS_RESET] = function()
		RSTelemetryDB.ResetStats()
		RSLogger:PrintTelemetryDebugMessage("Estadísticas a cero.")
	end,
	[RSConstants.CMD_TELEMETRY_PROPOSALS] = PrintProposals,
	[RSConstants.CMD_TELEMETRY_SIMSYNC] = SimulateSync,
	[RSConstants.CMD_TELEMETRY_SIMSYNC_CLEAR] = ClearSimulatedSync,
	[RSConstants.CMD_TELEMETRY_SYNC] = RequestSync,
}

function RSTelemetry.PrintReport(argument)
	if (not RSConfigDB.IsTelemetryEnabled()) then
		return
	end

	if (argument == RSConstants.CMD_TELEMETRY_EXPORT) then
		RSTelemetryExport.ShowWindow()
		return
	end

	local debugReport = argument and DEBUG_REPORTS[argument]
	if (debugReport and RSConstants.DEBUG_MODE) then
		debugReport()
		return
	end

	local npcID = argument and tonumber(argument) or GetTargetNpcID()
	if (npcID) then
		PrintNpcReport(npcID)
	else
		RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_TOTAL_NPCS"], Value(RSTelemetryDB.GetTelemetryNpcCount())))
		RSLogger:PrintTelemetryMessage(string.format(AL["TELEMETRY_USAGE"], RSConstants.CMD_TELEMETRY))
	end
end
