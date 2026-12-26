local ADDON_NAME, private = ...

local RSGroupPOI = private.NewLib("RareScannerGroupPOI")

local RSConstants = private.ImportLib("RareScannerConstants")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSUtils = private.ImportLib("RareScannerUtils")

local function GetNumOfEntities(POIs)
	local npcs = 0
	local events = 0
	local containers = 0
	for _, POI in ipairs(POIs) do
		if (POI.isNpc) then
			npcs = npcs + 1;
		elseif (POI.isContainer) then
			containers = containers + 1
		elseif (POI.isEvent) then
			events = events + 1
		end
	end

	return npcs, events, containers
end

function RSGroupPOI.GetGroupPOI(POIs)
	local groupPOI = {}
	groupPOI.isGroup = true
	groupPOI.POIs = POIs
	groupPOI.x = RSUtils.FixCoord(POIs[1].x)
	groupPOI.y = RSUtils.FixCoord(POIs[1].y)

	if (POIs) then
		local numNpcs, numEvents, numContainers = GetNumOfEntities(POIs)

		if (numNpcs == 0 and numContainers == 0 and numEvents > 0) then
			groupPOI.TopPOI, groupPOI.RightPOI, groupPOI.LeftPOI = POIs[1], POIs[2], POIs[3]
		elseif (numNpcs == 0 and numContainers > 0 and numEvents == 0) then
			groupPOI.TopPOI, groupPOI.RightPOI, groupPOI.LeftPOI = POIs[1], POIs[2], POIs[3]
		elseif (numNpcs == 0 and numContainers > 0 and numEvents > 0) then
			for _, POI in ipairs (POIs) do
				if (not groupPOI.TopPOI and POI.isContainer) then
					groupPOI.TopPOI = POI
				elseif (not groupPOI.RightPOI and POI.isEvent) then
					groupPOI.RightPOI = POI
				elseif (numContainers > 1 and not groupPOI.LeftPOI and POI.isContainer) then
					groupPOI.LeftPOI = POI
				elseif (not groupPOI.LeftPOI and POI.isEvent) then
					groupPOI.LeftPOI = POI
				else
					break;
				end
			end
		elseif (numNpcs > 0 and numContainers == 0 and numEvents == 0) then
			groupPOI.TopPOI, groupPOI.RightPOI, groupPOI.LeftPOI = POIs[1], POIs[2], POIs[3]
		elseif (numNpcs > 0 and numContainers == 0 and numEvents > 0) then
			for _, POI in ipairs (POIs) do
				if (not groupPOI.TopPOI and POI.isNpc) then
					groupPOI.TopPOI = POI
				elseif (not groupPOI.RightPOI and POI.isEvent) then
					groupPOI.RightPOI = POI
				elseif (numNpcs > 1 and not groupPOI.LeftPOI and POI.isNpc) then
					groupPOI.LeftPOI = POI
				elseif (not groupPOI.LeftPOI and POI.isEvent) then
					groupPOI.LeftPOI = POI
				else
					break;
				end
			end
		elseif (numNpcs > 0 and numContainers > 0 and numEvents == 0) then
			for _, POI in ipairs (POIs) do
				if (not groupPOI.TopPOI and POI.isNpc) then
					groupPOI.TopPOI = POI
				elseif (not groupPOI.RightPOI and POI.isContainer) then
					groupPOI.RightPOI = POI
				elseif (numNpcs > 1 and not groupPOI.LeftPOI and POI.isNpc) then
					groupPOI.LeftPOI = POI
				elseif (not groupPOI.LeftPOI and POI.isContainer) then
					groupPOI.LeftPOI = POI
				else
					break;
				end
			end
		else
			for _, POI in ipairs (POIs) do
				if (not groupPOI.TopPOI and POI.isNpc) then
					groupPOI.TopPOI = POI
				elseif (not groupPOI.RightPOI and POI.isEvent) then
					groupPOI.RightPOI = POI
				elseif (not groupPOI.LeftPOI and POI.isContainer) then
					groupPOI.LeftPOI = POI
				else
					break;
				end
			end
		end
		
		for _, POI in ipairs(POIs) do
			if (POI.iconAtlas) then
				groupPOI.iconAtlas = POI.iconAtlas
				break
			end
		end
	end

	return groupPOI
end
