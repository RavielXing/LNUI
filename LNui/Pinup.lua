Pinup = { Version = 1.0002 }
local _
Pinup.SetPinAtSelf = function()
	local MapID = C_Map.GetBestMapForUnit("player")
	local Pos = C_Map.GetPlayerMapPosition(MapID, "player")

	return Pinup.SetPin(MapID, Pos.x, Pos.y, false)
end

Pinup.SetPin = function(MapID, x, y, Track)

	if not C_Map.CanSetUserWaypointOnMap(MapID) then
		print(MAP_PIN_INVALID_MAP)

		return false
	end

	C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(MapID, x, y))
	print(C_Map.GetUserWaypointHyperlink())
	if Track then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end

	return true
end

local UpperNamesToMapIDs

local function FindMapByName(MapName)

	if UpperNamesToMapIDs == nil then
		local MapID = 1
		local SubsequentInvalidMaps = 0
		UpperNamesToMapIDs = {}

		while SubsequentInvalidMaps < 10 do
			local MapInfo = C_Map.GetMapInfo(MapID)

			if MapInfo then
				local UpperName = strupper(strtrim(MapInfo.name))

				if UpperNamesToMapIDs[UpperName] == nil then
					UpperNamesToMapIDs[UpperName] = MapID
				end

				SubsequentInvalidMaps = 0
			else
				SubsequentInvalidMaps = SubsequentInvalidMaps + 1
			end

			MapID = MapID + 1
		end
	end

	return UpperNamesToMapIDs[strupper(strtrim(MapName))]
end

local function WayCommand(Command)
	local PrintUsage

	if Command == "" then
		PrintUsage = true
	else
		local _
		local MapID

		if strsub(Command, 1, 1) == "#" then
			local IDPos, IDLength, IDStr, SpaceStr = strfind(Command, "^#(%d+)(%s+)")

			if IDPos then
				MapID = tonumber(IDStr)

				if MapID then
					Command = strsub(Command, 1 + strlen(IDStr) + strlen(SpaceStr) + 1)
				end
			end
		end

		local Pattern = "([%d.,]+)%s+([%d.,]+)"

		if MapID then
			Pattern = "^" .. Pattern
		end

		local XPos, YEndPos, XStr, YStr = strfind(Command, Pattern)
		XStr = gsub(XStr, ",", ".")
		YStr = gsub(YStr, ",", ".")
		local x = tonumber(XStr)
		local y = tonumber(YStr)
		local MapName

		if XPos > 1 then
			MapName = strtrim(strsub(Command, 1, XPos - 1))
			if strlen(MapName) == 0 then MapName = nil end
		end

		if MapID then
		elseif MapName then
			MapID = C_Map.GetBestMapForUnit("player")
			local MapInfo = C_Map.GetMapInfo(MapID)

			if strupper(MapInfo.name) ~= strupper(MapName) then
				MapID = FindMapByName(MapName)

				if not MapID then
					print("I couldn't find the map named \"" .. MapName .. "\" so I couldn't place a pin there.")
				end
			end
		else
			MapID = C_Map.GetBestMapForUnit("player")
		end

		if MapID ~= nil and x ~= nil and y ~= nil then
			if x < 0 or x > 100 or y < 0 or y > 100 then
				print("X and Y coordinates must be between 0 and 100.")
			else
				Pinup.SetPin(MapID, x / 100, y / 100, true)
			end
		else
			PrintUsage = true
		end
	end

	if PrintUsage then print("Usage:\n  /way 24.8 26.2\n  /way Nazmir 42.8 26.2") end
end

local function WayBackCommand(Command)

	if Command == "" then
		Pinup.SetPinAtSelf()
	else
		print("Usage: /wayb")
	end
end

local function PinupInitialize()

	if SlashCmdList["WAY"] == nil then
		SLASH_WAY1 = "/way"
		SlashCmdList["WAY"] = WayCommand

		if SlashCmdList["WAYB"] == nil then
			SLASH_WAYB1 = "/wayb"
			SlashCmdList["WAYB"] = WayBackCommand
		end
	else
		print("Pinup didn't take over the /way slash command because something else already did. Looks like you can uninstall Pinup now.")
	end
end

PinupInitialize()
