local W, F, L = unpack(select(2, ...))
local CORE = W:GetModule("Core")
local next = next
local pairs = pairs
local C_Map_GetBestMapForUnit = C_Map.GetBestMapForUnit
local C_Timer_After = C_Timer.After
local mainCityMaps = {
	[84] = true,
	[85] = true,
	[86] = true,
	[87] = true,
	[88] = true,
	[89] = true,
	[90] = true,
	[1409] = true,
	[1727] = true,
	[2112] = true,
}

local function getMapFilter(rule)

	if not rule.map or not rule.map.enabled then
		return nil
	end

	if not rule.map.mainCity and (not rule.map.mapIDs or not next(rule.map.mapIDs)) then
		return nil
	end

	return function(data)

		if CORE.mapChanging then
			C_Timer_After(1, function()
				CORE:Log("debug", "Map changing, ignore this event. message: " .. data.message)
			end)

			return true
		end

		local map = C_Map_GetBestMapForUnit("player")

		if not map then
			return false
		end

		if rule.map.mainCity and mainCityMaps[map] then
			return true
		end

		if rule.map.mapIDs then
			for customMap, _ in pairs(rule.map.mapIDs) do
				if customMap == tostring(map) then
					return true
				end
			end
		end

		return false
	end
end

CORE:RegisterRuleParser("Map", getMapFilter)
