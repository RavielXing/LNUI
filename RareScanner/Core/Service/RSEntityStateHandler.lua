


local LibStub = _G.LibStub
local ADDON_NAME, private = ...

local RSEntityStateHandler = private.NewLib("RareScannerEntityStateHandler")


local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSContainerDB = private.ImportLib("RareScannerContainerDB")
local RSEventDB = private.ImportLib("RareScannerEventDB")
local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")
local RSMapDB = private.ImportLib("RareScannerMapDB")


local RSConstants = private.ImportLib("RareScannerConstants")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSTimeUtils = private.ImportLib("RareScannerTimeUtils")
local RSUtils = private.ImportLib("RareScannerUtils")


local RSQuestTracker = private.ImportLib("RareScannerQuestTracker")
local RSMinimap = private.ImportLib("RareScannerMinimap")
local RSRecentlySeenTracker = private.ImportLib("RareScannerRecentlySeenTracker")







function RSEntityStateHandler.SetDeadNpcByZone(npcID, mapID, loadingAddon, fromRespawn)
	if (not npcID or not mapID) then
		return
	end

	
	RSRecentlySeenTracker.RemoveRecentlySeen(npcID)
	
	local alreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(npcID, RSConstants.NPC_VIGNETTE)
	local npcInfo = RSNpcDB.GetInternalNpcInfo(npcID)

	
	if (npcInfo and npcInfo.reset ~= nil and npcInfo.reset == false) then
		
		RSNpcDB.SetNpcKilled(npcID)
	
	elseif (npcInfo and npcInfo.reset) then
		
	
	elseif (npcInfo and npcInfo.questReset) then
		
		RSNpcDB.SetNpcKilled(npcID, time() + GetQuestResetTime())
	
	elseif (npcInfo and npcInfo.weeklyReset) then
		
		RSNpcDB.SetNpcKilled(npcID, time() + C_DateAndTime.GetSecondsUntilWeeklyReset())
	
	elseif (npcInfo and npcInfo.resetTimer) then
		
		RSNpcDB.SetNpcKilled(npcID, time() + npcInfo.resetTimer)
	
	elseif (RSMapDB.IsEntityInReseteableZone(npcID, mapID, alreadyFoundInfo)) then
		
		RSNpcDB.SetNpcKilled(npcID, time() + GetQuestResetTime())
	
	elseif (RSMapDB.IsEntityInPermanentZone(npcID, mapID, alreadyFoundInfo)) then
		
		RSNpcDB.SetNpcKilled(npcID)
	
	elseif (npcInfo and npcInfo.questID) then
		for i, questID in ipairs (npcInfo.questID) do
			if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
				RSNpcDB.SetNpcKilled(npcID)
				
				break
			end
		end
	else
		
	end

	
	if (not loadingAddon and not fromRespawn and RSNpcDB.IsNpcKilled(npcID) and npcInfo and npcInfo.questID) then
		
		C_Timer.After(2, function()
			for internalNpcID, internalNpcInfo in pairs (RSNpcDB.GetAllInternalNpcInfo()) do
				if (internalNpcInfo.questID and internalNpcID ~= npcID and not RSNpcDB.IsNpcKilled(internalNpcID) and RSUtils.Contains(internalNpcInfo.questID, npcInfo.questID)) then
					for i, questID in ipairs (internalNpcInfo.questID) do
						if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
							RSNpcDB.SetNpcKilled(internalNpcID, RSNpcDB.GetNpcKilledRespawnTime(npcID))
							
							RSRecentlySeenTracker.RemoveRecentlySeen(internalNpcID)
							break
						end
					end
				end
			end
		end)
	end

	
	if (not fromRespawn) then
		RSNpcDB.IncreaseTimesKilled(npcID)
	end

	
	local RSRoute = private.ImportLib("RareScannerRoute")
	RSRoute.OnEntityDead(npcID)
end



function RSEntityStateHandler.SetDeadNpc(npcID, loadingAddon, fromRespawn)
	if (not npcID) then
		return
	end
	
	
	if (not fromRespawn and RSNpcDB.IsNpcKilled(npcID)) then
		return
	end
	
	
	local npcInfo = RSNpcDB.GetInternalNpcInfo(npcID)
	if (npcInfo) then
		
		local x, y = RSRecentlySeenTracker.RemoveRecentlySeen(npcID)
	
		
		if (RSNpcDB.IsInternalNpcMultiZone(npcID)) then
			local playerZoneID = C_Map.GetBestMapForUnit("player")
			if (not playerZoneID and not fromRespawn and not loadingAddon) then
				return
			end

			for zoneID, zoneInfo in pairs (npcInfo.zoneID) do
				if (loadingAddon or fromRespawn) then
					RSEntityStateHandler.SetDeadNpcByZone(npcID, zoneID, loadingAddon, fromRespawn)
					break
				elseif (playerZoneID == zoneID) then
					RSEntityStateHandler.SetDeadNpcByZone(npcID, zoneID, loadingAddon, fromRespawn)
					break
				end
			end
		else
			RSEntityStateHandler.SetDeadNpcByZone(npcID, npcInfo.zoneID, loadingAddon, fromRespawn)
		end

		
		if (not loadingAddon and not fromRespawn and RSConstants.DEBUG_MODE) then
			if (not npcInfo.questID and not RSNpcDB.GetNpcQuestIdFound(npcID)) then
				RSLogger:PrintDebugMessage(string.format("NPC [%s]. Buscando questID...", npcID))
				RSQuestTracker.FindCompletedHiddenQuestID(npcID, function(npcID, newQuestID) 
					RSNpcDB.SetNpcQuestIdFound(npcID, newQuestID) 
				end)
			elseif (npcInfo.questID) then
				RSLogger:PrintDebugMessage(string.format("El NPC [%s] ya dispone de questID [%s]", npcID, unpack(npcInfo.questID)))
			end
		end
	
		
		if (RSGeneralDB.HasGuideActive(npcID) and RSNpcDB.IsNpcKilled(npcID)) then
			RSGeneralDB.RemoveGuideActive()
			RSMinimap.RemoveGuide(npcID)
		end
	
		
		if (RSGeneralDB.HasOverlayActive(npcID) and RSNpcDB.IsNpcKilled(npcID)) then
			RSGeneralDB.RemoveOverlayActive(npcID)
			RSMinimap.RemoveOverlay(npcID)
		end
		
		
		if (not loadingAddon) then
			RSMinimap.HideIcon(npcID, x, y)
		end
		
	
	elseif (RSGeneralDB.GetAlreadyFoundEntity(npcID, RSConstants.NPC_VIGNETTE)) then
		RSNpcDB.SetNpcKilled(npcID)
	end
end





local function SetContainerOpenByZone(containerID, mapID, loadingAddon)
	if (not containerID or not mapID) then
		return
	end

	local containerAlreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(containerID, RSConstants.CONTAINER_VIGNETTE)
	local containerInternalInfo = RSContainerDB.GetInternalContainerInfo(containerID)

	
	local containerWithAchievement = false;
	if (containerInternalInfo and containerInternalInfo.reset == nil and containerInternalInfo.achievementID) then
		RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. No se puede abrir de nuevo (por formar parte de un logro)", containerID))
		RSContainerDB.SetContainerOpened(containerID)
		containerWithAchievement = true;
	end

	if (not containerWithAchievement) then
		
		if (containerInternalInfo and containerInternalInfo.reset ~= nil and containerInternalInfo.reset == false) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. No se puede abrir de nuevo.", containerID))
			RSContainerDB.SetContainerOpened(containerID)
		
		elseif (containerInternalInfo and containerInternalInfo.reset) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Vuelve a aparecer en el mismo día.", containerID))
			RSContainerDB.DeleteContainerOpened(containerID)
		
		elseif (containerInternalInfo and containerInternalInfo.questReset) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea con las misiones del mundo", containerID))
			RSContainerDB.SetContainerOpened(containerID, time() + GetQuestResetTime())
		
		elseif (containerInternalInfo and containerInternalInfo.weeklyReset) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea con el reinicio del servidor", containerID))
			RSContainerDB.SetContainerOpened(containerID, time() + C_DateAndTime.GetSecondsUntilWeeklyReset())
		
		elseif (containerInternalInfo and containerInternalInfo.covenantAssaultReset) then
			if (containerInternalInfo.covenantAssaultReset == 0) then
				local assaultResetTime = RSTimeUtils.GetCovenantAssaultResetTime(true)
				RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea en %s por pertenecer a un asalto de curia", containerID, RSTimeUtils.TimeStampToClock(assaultResetTime)))
				RSContainerDB.SetContainerOpened(containerID, time() + assaultResetTime)
			else
				local assaultResetTime = RSTimeUtils.GetCovenantAssaultResetTime()
				RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea en %s por pertenecer a un cualquier asalto de curia", containerID, RSTimeUtils.TimeStampToClock(assaultResetTime)))
				RSContainerDB.SetContainerOpened(containerID, time() + assaultResetTime)
			end
		
		elseif (containerInternalInfo and containerInternalInfo.resetTimer) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea pasados [%s]segundos", containerID, containerInternalInfo.resetTimer))
			RSContainerDB.SetContainerOpened(containerID, time() + containerInternalInfo.resetTimer)
		
		elseif (RSMapDB.IsEntityInReseteableZone(containerID, mapID, containerAlreadyFoundInfo)) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea con las misiones del mundo (por pertenecer a una zona reseteable)", containerID))
			RSContainerDB.SetContainerOpened(containerID, time() + GetQuestResetTime())
		
		elseif (RSContainerDB.IsContainerReseteable(containerID)) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Resetea con las misiones del mundo (detectado al haberse encontrado por segunda vez)", containerID))
			RSContainerDB.SetContainerOpened(containerID, time() + GetQuestResetTime())
		
		elseif (RSMapDB.IsEntityInPermanentZone(containerID, mapID, containerAlreadyFoundInfo)) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. No se puede abrir de nuevo", containerID))
			RSContainerDB.SetContainerOpened(containerID)
		
		elseif (containerInternalInfo and containerInternalInfo.questID) then
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Detectado que tiene mision asociada, buscando si esta completada", containerID))
			for _, questID in ipairs (containerInternalInfo.questID) do
				if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
					RSContainerDB.SetContainerOpened(containerID)
					RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. No se puede abrir de nuevo (por haber completado su mision)", containerID))
					break
				end
			end
		else
			RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Vuelve a reaparecer (por descarte)", containerID))
		end
	end

	
	if (not loadingAddon and not fromRespawn and RSContainerDB.IsContainerOpened(containerID) and containerInternalInfo and containerInternalInfo.questID) then
		
		C_Timer.After(2, function()
			for internalContainerID, internalContainerInfo in pairs (RSContainerDB.GetAllInternalContainerInfo()) do
				if (internalContainerID ~= containerID and internalContainerInfo.questID and not RSContainerDB.IsContainerOpened(internalContainerID) and RSUtils.Contains(internalContainerInfo.questID, containerInternalInfo.questID)) then
					for i, questID in ipairs (internalContainerInfo.questID) do
						if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
							RSContainerDB.SetContainerOpened(internalContainerID, RSContainerDB.GetContainerOpenedRespawnTime(containerID))
							RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. El contenedor ahora está cerrado por compartir questID con otro contenedor cerrado [%s]", internalContainerID, containerID))
							RSRecentlySeenTracker.RemoveRecentlySeen(internalContainerID)
							break
						end
					end
				end
			end
		end)
	end
end



function RSEntityStateHandler.SetContainerOpen(containerID, loadingAddon, fromRespawn)
	if (not containerID) then
		return
	end
	
	
	if (not fromRespawn and RSContainerDB.IsContainerOpened(containerID)) then
		return
	end
	
	
	local containerInfo = RSContainerDB.GetInternalContainerInfo(containerID)	
	if (containerInfo) then	
		
		local x, y = RSRecentlySeenTracker.RemoveRecentlySeen(containerID)
	
		
		if (RSContainerDB.IsInternalContainerMultiZone(containerID)) then
			local playerZoneID = C_Map.GetBestMapForUnit("player")
			if (not playerZoneID and not fromRespawn and not loadingAddon) then
				return
			end

			for zoneID, zoneInfo in pairs (containerInfo.zoneID) do
				
				if (loadingAddon or fromRespawn) then
					SetContainerOpenByZone(containerID, zoneID, loadingAddon, fromRespawn)
					break
				elseif (playerZoneID == zoneID) then
					SetContainerOpenByZone(containerID, zoneID, loadingAddon, fromRespawn)
					break
				end
			end
		else
			SetContainerOpenByZone(containerID, containerInfo.zoneID, loadingAddon, fromRespawn)
		end

		
		if (not loadingAddon and not fromRespawn and RSConstants.DEBUG_MODE) then
			if (not containerInfo.questID and not RSContainerDB.GetContainerQuestIdFound(containerID)) then
				RSLogger:PrintDebugMessage(string.format("Contenedor [%s]. Buscando questID...", containerID))
				RSQuestTracker.FindCompletedHiddenQuestID(containerID, function(containerID, newQuestID) 
					RSContainerDB.SetContainerQuestIdFound(containerID, newQuestID) 
				end)
			elseif (containerInfo.questID) then
				RSLogger:PrintDebugMessage(string.format("El Contenedor [%s] ya dispone de questID [%s]", containerID, unpack(containerInfo.questID)))
			else
				RSLogger:PrintDebugMessage(string.format("El Contenedor [%s] ya dispone de questID [%s]", containerID, unpack(RSContainerDB.GetContainerQuestIdFound(containerID))))
			end
		end
	
		
		if (RSGeneralDB.HasGuideActive(containerID) and RSContainerDB.IsContainerOpened(containerID)) then
			RSGeneralDB.RemoveGuideActive()
			RSMinimap.RemoveGuide(containerID)
		end
	
		
		if (RSGeneralDB.HasOverlayActive(containerID) and RSContainerDB.IsContainerOpened(containerID)) then
			RSGeneralDB.RemoveOverlayActive(containerID)
			RSMinimap.RemoveOverlay(containerID)
		end
		
		
		if (not loadingAddon) then
			if (RSContainerDB.IsRepeatable(containerID)) then
				if (x and y) then
					RSMinimap.HideIcon(containerID, x, y)
				end
			else
				RSMinimap.HideIcon(containerID)
			end
		end
		
	
	elseif (RSGeneralDB.GetAlreadyFoundEntity(containerID, RSConstants.CONTAINER_VIGNETTE)) then
		RSContainerDB.SetContainerOpened(containerID)
	end
end





local function SetEventCompletedByZone(eventID, mapID, loadingAddon)
	if (not eventID or not mapID) then
		return
	end

	local eventAlreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(eventID, RSConstants.EVENT_VIGNETTE)
	local eventInternalInfo = RSEventDB.GetInternalEventInfo(eventID)

	
	if (eventInternalInfo and eventInternalInfo.reset ~= nil and eventInternalInfo.reset == false) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. No se puede completar de nuevo", eventID))
		RSEventDB.SetEventCompleted(eventID)
		
	elseif (eventInternalInfo and eventInternalInfo.reset) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Vuelve a aparecer en el mismo día.", eventID))
		
	elseif (eventInternalInfo and eventInternalInfo.questReset) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Resetea con las misiones del mundo", eventID))
		RSEventDB.SetEventCompleted(eventID, time() + GetQuestResetTime())
		
	elseif (eventInternalInfo and eventInternalInfo.weeklyReset) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Resetea con el reinicio del servidor", eventID))
		RSEventDB.SetEventCompleted(eventID, time() + C_DateAndTime.GetSecondsUntilWeeklyReset())
		
	elseif (eventInternalInfo and eventInternalInfo.resetTimer) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Resetea pasados [%s]segundos", eventID))
		RSEventDB.SetEventCompleted(eventID, time() + eventInternalInfo.resetTimer)
		
	elseif (RSMapDB.IsEntityInReseteableZone(eventID, mapID, eventAlreadyFoundInfo)) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Resetea con las misiones del mundo (por pertenecer a una zona reseteable)", eventID))
		RSEventDB.SetEventCompleted(eventID, time() + GetQuestResetTime())
		
	elseif (RSMapDB.IsEntityInPermanentZone(eventID, mapID, eventAlreadyFoundInfo)) then
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. No se puede completar de nuevo", eventID))
		RSEventDB.SetEventCompleted(eventID)
		
	elseif (eventInternalInfo and eventInternalInfo.questID) then
		for _, questID in ipairs (eventInternalInfo.questID) do
			if (C_QuestLog.IsQuestFlaggedCompleted(questID)) then
				RSEventDB.SetEventCompleted(eventID)
				RSLogger:PrintDebugMessage(string.format("Evento [%s]. No se puede completar de nuevo (por haber completado su mision)", eventID))
				break
			end
		end
	else
		RSLogger:PrintDebugMessage(string.format("Evento [%s]. Vuelve a estar disponible (por descarte)", eventID))
	end
end



function RSEntityStateHandler.SetEventCompleted(eventID, loadingAddon, fromRespawn)
	if (not eventID) then
		return
	end
	
	
	if (not fromRespawn and RSEventDB.IsEventCompleted(eventID)) then
		return
	end
	
	
	local eventInfo = RSEventDB.GetInternalEventInfo(eventID)
	if (eventInfo) then
		
		local x, y = RSRecentlySeenTracker.RemoveRecentlySeen(eventID)
	
		
		if (RSEventDB.IsInternalEventMultiZone(eventID)) then
			local playerZoneID = C_Map.GetBestMapForUnit("player")
			if (not playerZoneID and not fromRespawn and not loadingAddon) then
				return
			end

			for zoneID, zoneInfo in pairs (eventInfo.zoneID) do
				if (loadingAddon or fromRespawn) then
					SetEventCompletedByZone(eventID, zoneID, loadingAddon, fromRespawn)
					break
				elseif (playerZoneID == zoneID) then
					SetEventCompletedByZone(eventID, zoneID, loadingAddon, fromRespawn)
					break
				end
			end
		else
			SetEventCompletedByZone(eventID, eventInfo.zoneID, loadingAddon, fromRespawn)
		end
	end
	
	
	
	if (not loadingAddon and not fromRespawn and RSConstants.DEBUG_MODE) then
		if ((not eventInfo or not eventInfo.questID) and not RSEventDB.GetEventQuestIdFound(eventID)) then
			RSLogger:PrintDebugMessage(string.format("Evento [%s]. Buscando questID...", eventID))
			RSQuestTracker.FindCompletedHiddenQuestID(eventID, function(eventID, newQuestID) 
				RSEventDB.SetEventQuestIdFound(eventID, newQuestID) 
			end)
		else
			RSLogger:PrintDebugMessage(string.format("El Evento [%s] ya dispone de questID [%s]", eventID, unpack(eventInfo.questID)))
		end
	end

	
	if (RSGeneralDB.HasGuideActive(eventID) and RSEventDB.IsEventCompleted(eventID)) then
		RSGeneralDB.RemoveGuideActive()
		RSMinimap.RemoveGuide(eventID)
	end

	
	if (RSGeneralDB.HasOverlayActive(eventID) and RSEventDB.IsEventCompleted(eventID)) then
		RSGeneralDB.RemoveOverlayActive(eventID)
		RSMinimap.RemoveOverlay(eventID)
	end
		
	
	if (not loadingAddon) then
		RSMinimap.HideIcon(eventID)
	end
end