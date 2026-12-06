


local LibStub = _G.LibStub
local ADDON_NAME, private = ...

local RSButtonHandler = private.NewLib("RareScannerButtonHandler")


local AL = LibStub("AceLocale-3.0"):GetLocale("RareScanner");


local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")
local RSContainerDB = private.ImportLib("RareScannerContainerDB")
local RSEventDB = private.ImportLib("RareScannerEventDB")
local RSGuideDB = private.ImportLib("RareScannerGuideDB")
local RSMapDB = private.ImportLib("RareScannerMapDB")


local RSConstants = private.ImportLib("RareScannerConstants")
local RSUtils = private.ImportLib("RareScannerUtils")


local RSMinimap = private.ImportLib("RareScannerMinimap")
local RSNotificationTracker = private.ImportLib("RareScannerNotificationTracker")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSEventHandler = private.ImportLib("RareScannerEventHandler")
local RSRecentlySeenTracker = private.ImportLib("RareScannerRecentlySeenTracker")
local RSWaypoints = private.ImportLib("RareScannerWaypoints")
local RSAudioAlerts = private.ImportLib("RareScannerAudioAlerts")
local RSTelemetry = private.ImportLib("RareScannerTelemetry")


local BUTTON_TIMER
local PREFOUND_TIMER
local IS_PROCESSING_ALERTS = false





local foundAlerts = {}
local preFoundAlerts = {}





local function GetVignetteInfoGUID(vignetteInfo)
	if (vignetteInfo.vignetteGUID) then
		return vignetteInfo.vignetteGUID
	end
	
	return vignetteInfo.objectGUID
end

local function FixVignetteInfo(vignetteInfo)
	local _, _, _, _, _, id, _ = strsplit("-", vignetteInfo.objectGUID);
	local entityID = tonumber(id)
	
	if (not entityID) then
		return
	end
	
	local mapID = RSGeneralDB.GetBestMapForUnit(entityID, vignetteInfo.atlasName)
	
	
	if (RSConstants.NPCS_WITH_PRE_EVENT[entityID]) then
		local rareNpcID = RSNpcDB.GetFinalNpcID(entityID)
		RSGeneralDB.RemoveAlreadyFoundEntity(entityID, RSConstants.NPC_VIGNETTE)
		vignetteInfo.name = RSNpcDB.GetNpcName(rareNpcID)
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
		entityID = rareNpcID
		vignetteInfo.preEvent = true
	elseif ((entityID == RSConstants.FORBIDDEN_REACH_ANCESTRAL_SPIRIT or entityID == RSConstants.ZARALEK_CAVERN_LOAM_SCOUT) and RSNpcDB.GetNpcId(vignetteInfo.name, mapID)) then
		local rareNpcID = RSNpcDB.GetNpcId(vignetteInfo.name, mapID)
		RSGeneralDB.RemoveAlreadyFoundEntity(entityID, RSConstants.NPC_VIGNETTE)
		vignetteInfo.name = RSNpcDB.GetNpcName(rareNpcID)
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
		entityID = rareNpcID
		vignetteInfo.preEvent = true
	end
	
	
	if (RSConstants.CONTAINERS_WITH_PRE_EVENT[entityID]) then
		local containerID = RSContainerDB.GetFinalContainerID(entityID)
		RSGeneralDB.RemoveAlreadyFoundEntity(entityID, RSConstants.CONTAINER_VIGNETTE)
		local containerName = RSContainerDB.GetContainerName(containerID)
		if (containerName) then
			vignetteInfo.name = containerName
		end
		
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
		entityID = containerID
		vignetteInfo.preEvent = true
	end
	
	
	if (vignetteInfo.type and vignetteInfo.type == Enum.VignetteType.Torghast and not RSUtils.Contains(RSConstants.EVENTS_WITH_NPC_VIGNETTE, entityID)) then
		local npcName = RSNpcDB.GetNpcName(entityID)
		if (npcName) then
			vignetteInfo.name = npcName
		end
	end
	
	
	if (RSUtils.Contains(RSConstants.CONTAINER_WITH_NPC_VIGNETTE, entityID) or RSContainerDB.GetInternalContainerInfo(entityID)) then
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
	end
	
	
	if (mapID and vignetteInfo.atlasName == RSConstants.NPC_VIGNETTE_ELITE and (mapID == RSConstants.VALLEY_OF_ETERNAL_BLOSSOMS_MAPID or mapID == RSConstants.ULDUM_MAPID)) then
		vignetteInfo.atlasName = RSConstants.EVENT_VIGNETTE
	end

	
	if (vignetteInfo.atlasName == RSConstants.EVENT_ELITE_VIGNETTE and (entityID == RSConstants.DOOMROLLER_ID or entityID == RSConstants.DEATHTALON or entityID == RSConstants.TERRORFIST or entityID == RSConstants.VENGEANCE)) then
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
	end

	
	if (RSUtils.Contains(RSConstants.NPCS_WITH_EVENT_VIGNETTE, entityID)) then
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
	end

	
	if (RSUtils.Contains(RSConstants.NPCS_WITH_CONTAINER_VIGNETTE, entityID)) then
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
	end
	
	
	if (RSUtils.Contains(RSConstants.EVENTS_WITH_NPC_VIGNETTE, entityID)) then
		vignetteInfo.atlasName = RSConstants.EVENT_VIGNETTE
	end

	
	if (entityID == RSConstants.CATACOMBS_CACHE or RSUtils.Contains(RSConstants.CONTAINERS_WITH_NPC_VIGNETTE, entityID)) then
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
	end
	
	
	if (RSUtils.Contains(RSConstants.CONTAINERS_WITH_EVENT_VIGNETTE, entityID)) then
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
	end
	
	
	if (RSConstants.IsContainerAtlas(vignetteInfo.atlasName) and (not vignetteInfo.name or string.gsub(vignetteInfo.name, "", "") == "")) then
		vignetteInfo.name = AL["CONTAINER"]
	end
	
	
	if (vignetteInfo.atlasName == RSConstants.NPC_VIGNETTE_BOSS and RSUtils.Contains(RSConstants.WORLDBOSSES, entityID)) then
		vignetteInfo.atlasName = RSConstants.NPC_VIGNETTE
	end
	
	
	if (vignetteInfo.atlasName == RSConstants.EVENT_SCRAP_VIGNETTE and mapID == RSConstants.UNDERMINE) then
		vignetteInfo.atlasName = RSConstants.EVENT_VIGNETTE
	end
	
	
	if (vignetteInfo.atlasName == RSConstants.CONTAINER_GLOWING_MOTHS_OBJECT and mapID == RSConstants.HARANDAR) then
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
	
	elseif (vignetteInfo.atlasName == RSConstants.CONTAINER_GLOWING_MOTHS_OBJECT and mapID == RSConstants.EVERSONG_WOODS) then
		vignetteInfo.atlasName = RSConstants.CONTAINER_VIGNETTE
	end
	
	
	if (entityID == RSConstants.MISLAID_CURIOSITY) then
		local mapID = C_Map.GetBestMapForUnit("player")
		if (mapID) then
			local vignettePosition = C_VignetteInfo.GetVignettePosition(vignetteInfo.vignetteGUID, mapID)
			if (vignettePosition and vignettePosition.x and vignettePosition.y) then
				vignetteInfo.id = string.format("%s-%s-%s", entityID, vignettePosition.x, vignettePosition.y)
			else
				for i=1,9999,1 do 
					vignettePosition = C_VignetteInfo.GetVignettePosition(vignetteInfo.vignetteGUID, i)
					if (vignettePosition and vignettePosition.x and vignettePosition.y) then
						vignetteInfo.id = string.format("%s-%s-%s", entityID, vignettePosition.x, vignettePosition.y)
						break
					end
				end
			end
		end
	end
	
	return entityID, vignetteInfo
end





local function UpdateRareFound(entityID, vignetteInfo, coordinates)
	
	local atlasName

	
	local mapID = nil
	if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
		atlasName = RSConstants.NPC_VIGNETTE

		
		
		local npcInfo = RSNpcDB.GetInternalNpcInfo(entityID)
		if (RSNpcDB.IsInternalNpcMonoZone(entityID) and npcInfo.zoneID ~= 0) then
			mapID = npcInfo.zoneID
		else
			mapID = C_Map.GetBestMapForUnit("player")
		end
	
	elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName)) then
		atlasName = RSConstants.CONTAINER_VIGNETTE

		
		
		local containerInfo = RSContainerDB.GetInternalContainerInfo(entityID)
		if (RSContainerDB.IsInternalContainerMonoZone(entityID) and containerInfo.zoneID ~= 0) then
			mapID = containerInfo.zoneID
		else
			mapID = C_Map.GetBestMapForUnit("player")
		end
	
	elseif (RSConstants.IsEventAtlas(vignetteInfo.atlasName)) then
		atlasName = RSConstants.EVENT_VIGNETTE

		
		
		local eventInfo = RSEventDB.GetInternalEventInfo(entityID)
		if (RSEventDB.IsInternalEventMonoZone(entityID) and eventInfo.zoneID ~= 0) then
			mapID = eventInfo.zoneID
		else
			mapID = C_Map.GetBestMapForUnit("player")
		end
	else
		return
	end

	if (not mapID or mapID == 0) then
		RSLogger:PrintDebugMessage(string.format("UpdateRareFound[%s]: Error! No se ha podido calcular el mapID para la entidad recien encontrada!", entityID))
		return
	end

	
	local vignettePosition = nil
	if (coordinates and coordinates.x and coordinates.y) then
		vignettePosition = coordinates
	elseif (not vignetteInfo.simulated) then
		vignettePosition = C_VignetteInfo.GetVignettePosition(vignetteInfo.vignetteGUID, mapID)

		if (not vignettePosition) then
			for i=1,9999,1 do 
				vignettePosition = C_VignetteInfo.GetVignettePosition(vignetteInfo.vignetteGUID, i)
				if (vignettePosition) then
					break
				end
			end
		end
	end

	if (not vignettePosition) then
		RSLogger:PrintDebugMessage(string.format("UpdateRareFound[%s]: Error! No se han podido calcular las coordenadas para la entidad recien encontrada en el mapa [%s]!", entityID, mapID and mapID or ""))
		return
	end

	local artID = C_Map.GetMapArtID(mapID)

	
	if (RSGeneralDB.GetAlreadyFoundEntity(entityID, atlasName)) then
		RSGeneralDB.UpdateAlreadyFoundEntity(entityID, mapID, vignettePosition.x, vignettePosition.y, artID, atlasName)
		
	else
		RSGeneralDB.AddAlreadyFoundEntity(entityID, mapID, vignettePosition.x, vignettePosition.y, artID, atlasName)
	end
	
	
	if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
		local RSRoute = private.ImportLib("RareScannerRoute")
		RSRoute.OnEntityFound(entityID, mapID, vignettePosition.x, vignettePosition.y)
	end
	
	return vignettePosition, mapID
end

local tempVignettePos = {}
local function ShowAlert(button, vignetteInfo, isNavigating)
	local entityID, vignetteInfo = FixVignetteInfo(vignetteInfo)
	local mapID = RSGeneralDB.GetBestMapForUnit(entityID, vignetteInfo.atlasName)

	wipe(tempVignettePos)
	local vignettePosition = tempVignettePos
	local foundMapID
	if (not isNavigating) then
		
		if (RSConfigDB.IsIgnoringCompletedEntities()) then
			if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
				if (RSNpcDB.GetInternalNpcInfo(entityID) and RSNpcDB.GetInternalNpcInfo(entityID).questID) then
					for _, questID in ipairs(RSNpcDB.GetInternalNpcInfo(entityID).questID) do
						if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
							RSLogger:PrintDebugMessage(string.format("Detectado NPC [%s] con misión oculta completa, se ignora.", entityID))
							return
						end
					end
				end
			elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName)) then
				if (RSContainerDB.GetInternalContainerInfo(entityID) and RSContainerDB.GetInternalContainerInfo(entityID).questID) then
					for _, questID in ipairs(RSContainerDB.GetInternalContainerInfo(entityID).questID) do
						if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
							RSLogger:PrintDebugMessage(string.format("Detectado Contenedor [%s] con misión oculta completa, se ignora.", entityID))
							return
						end
					end
				end
			end
		end
		
		
		if (vignetteInfo.x and vignetteInfo.y) then
			vignettePosition.x = vignetteInfo.x
			vignettePosition.y = vignetteInfo.y
			foundMapID = select(2, UpdateRareFound(entityID, vignetteInfo, vignettePosition))
		else
			vignettePosition, foundMapID = UpdateRareFound(entityID, vignetteInfo)
			
			
			if (not vignettePosition) then
				if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
					wipe(tempVignettePos)
					vignettePosition = tempVignettePos
					vignettePosition.x = -1
					vignettePosition.y = -1
				else
					return
				end
			end
		end

		
		if (RSNpcDB.IsNpcKilled(entityID)) then
			
			RSNpcDB.DeleteNpcKilled(entityID)
		end
		
		
		if (RSConstants.IsContainerAtlas(vignetteInfo.atlasName) and not RSConfigDB.IsScanningForContainers()) then
			
			return
		
		elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName) and RSConfigDB.IsContainerFiltered(entityID)) then
			
			return
		
		elseif (RSConstants.IsNpcAtlas(vignetteInfo.atlasName) and not RSConfigDB.IsScanningForNpcs()) then
			
			return
		
		elseif (RSConstants.IsNpcAtlas(vignetteInfo.atlasName) and RSConfigDB.IsNpcFiltered(entityID)) then
			
			return
		
		elseif (RSConstants.IsNpcAtlas(vignetteInfo.atlasName) and RSConfigDB.IsNpcFilteredOnlyAlerts(entityID)) then
			
			RSRecentlySeenTracker.AddRecentlySeen(entityID, vignetteInfo.atlasName, false, foundMapID, vignettePosition.x, vignettePosition.y)
			return true
		
		elseif (RSConstants.IsEventAtlas(vignetteInfo.atlasName) and not RSConfigDB.IsScanningForEvents()) then
			
			return
		
		elseif (RSConstants.IsEventAtlas(vignetteInfo.atlasName) and RSConfigDB.IsEventFiltered(entityID)) then
			
			return
		
		elseif (RSConstants.IsEventAtlas(vignetteInfo.atlasName) and RSConfigDB.IsEventFilteredOnlyAlerts(entityID)) then
			
			RSRecentlySeenTracker.AddRecentlySeen(entityID, vignetteInfo.atlasName, false, foundMapID, vignettePosition.x, vignettePosition.y)
			return true
		
		elseif (RSConfigDB.IsZoneFiltered(mapID) or RSConfigDB.IsZoneFilteredOnlyAlerts(mapID) or RSConfigDB.IsEntityZoneFilteredOnlyAlerts(entityID, vignetteInfo.atlasName, mapID)) then
			
			return
		
		elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName)) then		
			
			RSContainerDB.SetContainerName(entityID, vignetteInfo.name)
	
			
			
			
			if (RSContainerDB.IsContainerOpened(entityID)) then
				RSContainerDB.SetContainerReseteable(entityID)
				RSContainerDB.DeleteContainerOpened(entityID)
				RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Detectado como reseteable (cuando no lo estaba)", entityID))
			end
			
			
			if (RSConfigDB.IsContainerFilteredOnlyAlerts(entityID)) then
				RSRecentlySeenTracker.AddRecentlySeen(entityID, vignetteInfo.atlasName, false, foundMapID, vignettePosition.x, vignettePosition.y)
				return true
			end
	
			
			if (not RSConfigDB.IsShowingGarrisonCache()) then
				
				if (RSUtils.Contains(RSConstants.GARRISON_CACHE_IDS, entityID)) then
					RSLogger:PrintDebugMessage("Contenedor de la ciudadela filtrado")
					return
				end
			end
	
			
			if (not RSConfigDB.IsButtonDisplayingForContainers()) then
				RSRecentlySeenTracker.AddRecentlySeen(entityID, vignetteInfo.atlasName, false, foundMapID, vignettePosition.x, vignettePosition.y)
				RSWaypoints.AddAutomaticWaypoint(mapID, vignettePosition.x, vignettePosition.y, vignetteInfo.name)
	
				if (RSNotificationTracker.IsAlreadyNotificated(vignetteInfo.id, false, entityID)) then
					RSLogger:PrintDebugMessage(string.format("El contenedor [%s] se ignora porque se ha avisado de esta hace menos de 2 minutos", entityID))
					return
				else
					RSNotificationTracker.AddNotification(vignetteInfo.id, false, entityID)
					
					if (RSConfigDB.IsFlashingWindowsTaskbar()) then
						FlashClientIcon()
					end
					
					RSAudioAlerts.PlaySoundAlert(vignetteInfo.atlasName)
					button:DisplayMessages(entityID, vignetteInfo.preEvent and string.format(AL["PRE_EVENT"], vignetteInfo.name) or vignetteInfo.name)
					return true
				end
			end
		
		elseif (RSConstants.IsEventAtlas(vignetteInfo.atlasName)) then
			
			if (vignetteInfo.atlasName == RSConstants.EVENT_HORN and mapID and not RSUtils.Contains(RSConstants.MAPS_TRACK_EVENT_HORNS, mapID)) then
				RSLogger:PrintDebugMessage(string.format("El evento [%s] se ignora porque tiene el atlas [%s] y no esta en una zona donde se quiera rastrear", entityID, vignetteInfo.atlasName))
				return
			end
			
			
			if (not RSNpcDB.GetInternalNpcInfo(entityID)) then
				RSEventDB.SetEventName(entityID, vignetteInfo.name)
			end
		end

		
		RSNotificationTracker.AddNotification(vignetteInfo.id, isNavigating, entityID)
	else
		vignettePosition.x = vignetteInfo.x
		vignettePosition.y = vignetteInfo.y
	end

	
	
	
	if (not isNavigating) then
		if (RSConfigDB.IsFlashingWindowsTaskbar()) then
			FlashClientIcon()
		end
				
		button:DisplayMessages(entityID, vignetteInfo.preEvent and string.format(AL["PRE_EVENT"], vignetteInfo.name) or vignetteInfo.name)
		RSAudioAlerts.PlaySoundAlert(vignetteInfo.atlasName)
	end

	
	
	
	if (RSConfigDB.IsButtonDisplaying()) then
		
		if (RSConfigDB.IsDisplayingNavigationArrows() and not isNavigating) then
			button.NextButton:AddNext(mapID, vignettePosition.x, vignettePosition.y, vignetteInfo.name, vignetteInfo.atlasName, vignetteInfo.objectGUID)
		end

		
		if (not button:IsShown() or isNavigating or not RSConfigDB.IsDisplayingNavigationArrows() or not RSConfigDB.IsNavigationLockEnabled()) then
			button.entityID = entityID
			
			
			if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
				local npcName = RSNpcDB.GetNpcName(entityID)
				button.name = npcName and npcName or vignetteInfo.name
			elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName)) then
				local containerName = RSContainerDB.GetContainerName(entityID)
				button.name = containerName and containerName or vignetteInfo.name
			else
				local eventName = RSEventDB.GetEventName(entityID)
				button.name = eventName and eventName or vignetteInfo.name
			end
			
			button.mapID = mapID
			button.preEvent = vignetteInfo.preEvent
			button.atlasName = vignetteInfo.atlasName

			local npcInfo = RSNpcDB.GetInternalNpcInfo(entityID)
			button.displayID = npcInfo and npcInfo.displayID or nil
			button.x = vignettePosition.x
			button.y = vignettePosition.y

			
			if (not InCombatLockdown()) then
				
				
				
				button:ShowButton()
			else
				
				button.pendingToShow = true
			end
		elseif (RSConfigDB.IsDisplayingNavigationArrows() and RSConfigDB.IsNavigationLockEnabled()) then
			
			button:StartHideTimer()

			
			if (button.NextButton:EnableNextButton()) then
				button.NextButton:Show()
			else
				button.NextButton:Hide()
			end

			if (button.PreviousButton:EnablePreviousButton()) then
				button.PreviousButton:Show()
			else
				button.PreviousButton:Hide()
			end
		end
	end

	
	if (not RSConfigDB.IsButtonDisplaying() or not RSConfigDB.IsDisplayingNavigationArrows()) then
		RSWaypoints.AddAutomaticWaypoint(mapID, vignettePosition.x, vignettePosition.y, vignetteInfo.name)
	end

	
	RSRecentlySeenTracker.AddRecentlySeen(entityID, vignetteInfo.atlasName, isNavigating, foundMapID, vignettePosition.x, vignettePosition.y)
	
	
	if (RSConfigDB.IsShowingAutoGuidanceIcons()) then
		local guide = false
		if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName)) then
			guide = RSGuideDB.GetNpcGuide(entityID, mapID)
		elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName)) then
			guide = RSGuideDB.GetContainerGuide(entityID, mapID)
		else
			guide = RSGuideDB.GetEventGuide(entityID, mapID)
		end
		
		local guideEntityID = RSGeneralDB.GetGuideActive()
		if (guideEntityID) then
			RSGeneralDB.RemoveGuideActive()
			RSMinimap.RemoveGuide(guideEntityID)
		end
		
		if (guide) then
			RSGeneralDB.SetGuideActive(entityID)
			RSMinimap.AddGuide(entityID)
		end
	end

	
	return true
end

local function ShowAlerts(button)
	local refreshMinimap
	for k, vignetteInfo in pairs (foundAlerts) do
		if (ShowAlert(button, vignetteInfo, false) and not refreshMinimap) then
			refreshMinimap = true
		end
		
	    foundAlerts[k] = nil
		
	end
	
	if (refreshMinimap) then
		
		RSMinimap.RefreshAllData(true)
	end
	
	if (RSUtils.GetTableLength(foundAlerts) > 0) then
		BUTTON_TIMER = C_Timer.NewTimer(RSConstants.BUTTON_TIMER, function()
			ShowAlerts(button)
		end)
	else
		IS_PROCESSING_ALERTS = false
		if (BUTTON_TIMER) then
			BUTTON_TIMER:Cancel()
		end
	end
end





function RSButtonHandler.AddAlert(button, vignetteInfo, isNavigating)
	if (not vignetteInfo) then
		RSLogger:PrintDebugMessage("Se ha intentado notificar algo para lo que no ha llegado vignetteInfo")
		return
	end
	
	if (RSConstants.DEBUG_MODE and RSConstants.DEBUG_ATLAS_VIGNETTE) then
		RSLogger:PrintDebugMessage(string.format("Vignette ATLAS [%s][%s]", vignetteInfo.atlasName, vignetteInfo.objectGUID))
	end
	
	
	local entityID, vignetteInfo = FixVignetteInfo(vignetteInfo)
	if (not entityID or not vignetteInfo) then
		return
	end
	
	
	if (not isNavigating) then
		local trackingSystem = vignetteInfo.trackingSystem
		if (not vignetteInfo.simulated) then
			trackingSystem = RSConstants.TRACKING_SYSTEM.VIGNETTE
		end
		if (preFoundAlerts[entityID]) then
			
			if (preFoundAlerts[entityID].trackingSystem ~= trackingSystem) then
				RSLogger:PrintDebugMessageEntityID(entityID, string.format("Ignorada alerta de [%s] por haberse detectado con otro sistema en menos de 5 segundos.", entityID))
				return
			end
		else
			preFoundAlerts[entityID] = { trackingSystem = trackingSystem, expireTime = time() + RSConstants.PREFOUND_TIMER }
		end
	end

	
	local mapID = RSGeneralDB.GetBestMapForUnit(entityID, vignetteInfo.atlasName)
	local isInInstance, _ = IsInInstance()
	
	
	if (not isNavigating) then
		RSTelemetry.OnEntityFound(entityID, vignetteInfo, mapID)
	end
	
	
	if (RSConstants.IsNpcAtlas(vignetteInfo.atlasName) and RSUtils.Contains(RSConstants.IGNORED_VIGNETTES_NPCS, entityID)) then
		RSLogger:PrintDebugMessage(string.format("El NPC [%s] se ignora por estar ignorado", entityID))
		return
	
	elseif (RSConstants.IsContainerAtlas(vignetteInfo.atlasName) and RSUtils.Contains(RSConstants.IGNORED_VIGNETTES_CONTAINERS, entityID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("El contenedor [%s] se ignora por estar ignorado", entityID))
		return
	
	elseif (vignetteInfo.trackingSystem and vignetteInfo.trackingSystem ~= RSConstants.TRACKING_SYSTEM.VIGNETTE and RSUtils.Contains(RSConstants.IGNORED_TRACKING_SYSTEMS_NOT_VIGNETTE, entityID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora porque se ha detectado con un sistema de rastreao distinto de viñetas [%s]", entityID, vignetteInfo.trackingSystem))
		return
	
	elseif (RSNotificationTracker.IsAlreadyNotificated(vignetteInfo.id, isNavigating, entityID, vignetteInfo.trackingSystem)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora porque se ha avisado de esta hace menos de %s minutos", entityID, RSConfigDB.GetRescanTimer()))
		return
	
	elseif (not RSConstants.IsScanneableAtlas(vignetteInfo.atlasName)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("Se ignora el atlas [%s] que no es escaneable", vignetteInfo.atlasName))
		return
	
	elseif (RSGeneralDB.GetCinematicPlaying()) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar reproduciendose un video", entityID))
		return
	
	elseif (isInInstance == true and not isNavigating and not RSConfigDB.IsScanningInInstances()) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar en una instancia", entityID))
		return
	
	elseif (UnitOnTaxi("player") and not RSConfigDB.IsScanningWhileOnTaxi()) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar montado en un transporte", entityID))
		return
	
	elseif (not RSConfigDB.IsScanningWhileOnRacingQuest() and C_UnitAuras.GetPlayerAuraBySpellID(RSConstants.RACING_SPELL_ID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar haciendo una mision de vuelo", entityID))
		return
	
	elseif (C_PetBattles.IsInBattle() and not RSConfigDB.IsScanningWhileOnPetBattle()) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar en medio de un combate de mascotas", entityID))
		return
	
	elseif (mapID and RSUtils.Contains(RSConstants.IGNORE_MAPS, mapID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por estar mostrandose en un mapa ignorado", entityID))
		return
	
	elseif (RSConstants.IsHighPeakAtlas(vignetteInfo.atlasName) and (RSMapDB.GetContinentOfMap(mapID) ~= RSConstants.EASTERN_KINGDOMS_MIDNIGHT_CONTINENT or RSUtils.Contains(RSConstants.IGNORE_HIGH_PEAK_ICON_MAPS, mapID))) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por ser un high peak en un mapa no soportado", entityID))
		return
	
	elseif (RSConstants.IsContainerPvpAtlas(vignetteInfo.atlasName) and RSUtils.Contains(RSConstants.CONTAINERS_PVP, entityID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por tener un icono de contenedor PVP pero no tratarse del contenedor", entityID))
		return
	
	elseif (vignetteInfo.atlasName == RSConstants.EVENT_HORN and not RSUtils.Contains(RSConstants.MAPS_TRACK_EVENT_HORNS, entityID)) then
		RSLogger:PrintDebugMessageEntityID(entityID, string.format("La entidad [%s] se ignora por tener un icono de evento de cuerno pero estar su zona ignorada", entityID))
		return
	end
	
	
	if (isNavigating) then
		ShowAlert(button, vignetteInfo, isNavigating)
	
	else
		
		foundAlerts[GetVignetteInfoGUID(vignetteInfo)] = vignetteInfo
		
		if (not PREFOUND_TIMER) then
			PREFOUND_TIMER = C_Timer.NewTicker(RSConstants.PREFOUND_TIMER, function()
				for entityID, info in pairs(preFoundAlerts) do
					if (info.expireTime < time()) then
						preFoundAlerts[entityID] = nil
					end
				end
			end)
		end
		if (not IS_PROCESSING_ALERTS) then
			IS_PROCESSING_ALERTS = true 
			
			
			ShowAlerts(button)
			
			
			BUTTON_TIMER = C_Timer.NewTimer(RSConstants.BUTTON_TIMER, function()
				ShowAlerts(button)
			end)
		end
	end
end