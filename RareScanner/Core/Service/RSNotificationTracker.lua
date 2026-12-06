


local ADDON_NAME, private = ...

local RSNotificationTracker = private.NewLib("RareScannerNotificationTracker")


local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSContainerDB = private.ImportLib("RareScannerContainerDB")


local RSConstants = private.ImportLib("RareScannerConstants")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSUtils = private.ImportLib("RareScannerUtils")
local RSTimeUtils = private.ImportLib("RareScannerTimeUtils")


local RESET_NOTIFICATIONS_TIMER





local current_notifications = {}
local VIGNETTE_ID_SEPARATOR = "-"

local function InitResetNotificationsTimer()
	if (RESET_NOTIFICATIONS_TIMER) then
		return
	end
	
	RESET_NOTIFICATIONS_TIMER = C_Timer.NewTicker(RSConstants.CHECK_RESET_NOTIFICATIONS_TIMER, function()
		for notificationID, notificationTime in pairs (current_notifications) do
			local currenTime = time()
			if (currenTime > (notificationTime + (RSConfigDB.GetRescanTimer() * 60))) then
				
				current_notifications[notificationID] = nil
				
				
				if (RSUtils.Contains(notificationID, VIGNETTE_ID_SEPARATOR)) then
					local _, _, _, _, _, entityID, _ = strsplit(VIGNETTE_ID_SEPARATOR, notificationID);
					
				
				else
					
				end
			end
		end
	end)
end

function RSNotificationTracker.AddNotification(vignetteID, isNavigating, entityID)
	
	if (isNavigating) then
		return
	end
	
	
	InitResetNotificationsTimer()
	
	local currentTime = time()
	
	
	if (entityID and not RSNpcDB.IsMultiZoneSpawn(entityID) and not RSContainerDB.IsRepeatable(entityID)) then
		current_notifications[entityID] = currentTime
		
	
	else
		current_notifications[vignetteID] = currentTime
		
	end
end

function RSNotificationTracker.IsAlreadyNotificated(vignetteID, isNavigating, entityID, trackingSystem)	
	
	if (isNavigating) then
		return false
	end
	
	if (current_notifications[vignetteID] or (entityID and current_notifications[entityID])) then
		return true
	end

	
	
	
	if ((not trackingSystem or trackingSystem ~= RSConstants.TRACKING_SYSTEM.UNIT_TARGET) and UnitExists("target")) then
		local targetUid = UnitGUID("target")
		if (not issecretvalue(targetUid)) then
			local _, _, _, _, _, targetNpcID = strsplit(VIGNETTE_ID_SEPARATOR, targetUid)
			if (tonumber(targetNpcID) == entityID) then
				return true
			end
		end
	end

	
	local fake = false
	local vignetteGUID, _, _, _, _, _ = strsplit(VIGNETTE_ID_SEPARATOR, vignetteID)
	if (vignetteGUID == "a") then
		fake = true
	end

	
	if (fake and entityID) then
		for alreadyNotifiedVignetteId, _ in pairs (current_notifications) do
			if (RSUtils.Contains(alreadyNotifiedVignetteId, VIGNETTE_ID_SEPARATOR)) then
				local _, _, _, _, _, alreadyNotifiedNpcID, _ = strsplit(VIGNETTE_ID_SEPARATOR, alreadyNotifiedVignetteId);
				if (tonumber(alreadyNotifiedNpcID) == entityID) then
					return true
				end
			end
		end
	end

	return false
end