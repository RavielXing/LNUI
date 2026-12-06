 


local ADDON_NAME, private = ...

local RSWaypoints = private.NewLib("RareScannerWaypoints")


local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")


local RSUtils = private.ImportLib("RareScannerUtils")


local RSTomtom = private.ImportLib("RareScannerTomtom")
local RSWaypointUI = private.ImportLib("RareScannerWaypointUI")





function RSWaypoints.AddIngameWaypoint(mapID, x, y)
	if (mapID and mapID ~= "" and x and y) then
		local fixedX = RSUtils.FixCoord(x)
		local fixedY = RSUtils.FixCoord(y)
		
		if (fixedX and fixedY) then
			C_Map.ClearUserWaypoint();
			C_SuperTrack.SetSuperTrackedUserWaypoint(false);
			
			local uiMapPoint = UiMapPoint.CreateFromCoordinates(mapID, fixedX, fixedY);
			if (uiMapPoint) then
				C_Map.SetUserWaypoint(uiMapPoint);
				C_SuperTrack.SetSuperTrackedUserWaypoint(true);
			end
		end
	end
end

function RSWaypoints.AddChatMapWaypoint(mapID, x, y, name)
	
	if (RSConfigDB.IsAddingchatIngameWaypoints()) then
		RSWaypoints.AddIngameWaypoint(mapID, x, y)
	end
	
	
	RSTomtom.AddChatWaypoint(mapID, x, y, name)
	RSWaypointUI.AddChatWaypoint(mapID, x, y, name)
end

function RSWaypoints.AddWorldMapWaypoint(mapID, x, y, name)
	
	if (RSConfigDB.IsAddingWorldMapIngameWaypoints()) then
		RSWaypoints.AddIngameWaypoint(mapID, x, y)
	end
	
	
	RSTomtom.AddWorldMapWaypoint(mapID, x, y, name)
	RSWaypointUI.AddWorldMapWaypoint(mapID, x, y, name)
end

function RSWaypoints.AddAutomaticWaypoint(mapID, x, y, name)
	
	if (RSConfigDB.IsWaypointsSupportEnabled() and RSConfigDB.IsAddingWaypointsAutomatically()) then
		RSWaypoints.AddIngameWaypoint(mapID, x, y)
	end
	
	
	RSTomtom.AddAutomaticWaypoint(mapID, x, y, name)
	RSWaypointUI.AddAutomaticWaypoint(mapID, x, y, name)
end

function RSWaypoints.AddWaypoint(mapID, x, y, name)
	
	if (RSConfigDB.IsWaypointsSupportEnabled()) then
		RSWaypoints.AddIngameWaypoint(mapID, x, y)
	end
	
	
	RSTomtom.AddWaypoint(mapID, x, y, name)
	RSWaypointUI.AddWaypoint(mapID, x, y, name)
end

function RSWaypoints.RemoveCurrentWaypoints()
	
	RSTomtom.RemoveCurrentWaypoints()
	RSWaypointUI.RemoveCurrentWaypoints()
end