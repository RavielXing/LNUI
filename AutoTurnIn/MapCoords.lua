--[[
	Adds player's coordinates to the WorldMap and Minimap
]] --
local updater = CreateFrame("Frame", "AutoTurnIn_CoordOverlay_Updater", UIParent)

-- 注意：WorldMapFrame / Minimap 都是安全帧，把浮层建在它们下面或直接挂子元素，
-- 都会在开启坐标显示时污染地图帧。因此浮层一律挂到 UIParent，仅用 SetPoint
-- 锚定到地图框体跟随其位置，显隐由 OnUpdate 按地图开关统一控制。
local coordOverlay = CreateFrame("Frame", "AutoTurnIn_CoordOverlay", UIParent)
coordOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
coordOverlay:SetSize(260, 16)
coordOverlay:SetPoint("LEFT", WorldMapFrame.BorderFrame, "BOTTOMLEFT", 2, 10)

local coordMouse = coordOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
coordMouse:SetPoint("LEFT", coordOverlay, "LEFT", 0, 0)
coordMouse:SetJustifyH("LEFT")

local coordPlayer = coordOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
coordPlayer:SetPoint("RIGHT", coordOverlay, "RIGHT", 0, 0)
coordPlayer:SetJustifyH("RIGHT")

local coordMiniMapOverlay
local coordMiniMap
if Minimap then
	coordMiniMapOverlay = CreateFrame("Frame", nil, UIParent)
	coordMiniMap = coordMiniMapOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	coordMiniMap:SetPoint("CENTER", coordMiniMapOverlay, "CENTER", 0, 0)
	coordMiniMap:SetJustifyH("CENTER")
	coordMiniMapOverlay:SetPoint("TOP", Minimap, "BOTTOM", 0, -5)
end

local function IsSecretValue(value)
	return issecretvalue and issecretvalue(value)
end

local function GetMouseCoord()
	local adjustedX, adjustedY = WorldMapFrame:GetNormalizedCursorPosition()

	if IsSecretValue(adjustedX) or IsSecretValue(adjustedY) then
		return nil, nil
	end

	if adjustedX and adjustedY and adjustedX >= 0 and adjustedY >= 0 and adjustedX <= 1 and adjustedY <= 1 then
		adjustedX = adjustedX * 100
		adjustedY = adjustedY * 100
	else
		adjustedX = 0
		adjustedY = 0
	end

	return adjustedX, adjustedY
end

local function GetPlayerCoord()
	local map = C_Map.GetBestMapForUnit("player")
	if IsSecretValue(map) or not map then
		return nil, nil
	end

	local pos = C_Map.GetPlayerMapPosition(map, "player")
	if IsSecretValue(pos) or not pos then
		return nil, nil
	end

	local x, y = pos:GetXY()
	if IsSecretValue(x) or IsSecretValue(y) or not x or not y then
		return nil, nil
	end

	return x * 100, y * 100
end

local elapsedSinceLast = 0
updater:SetScript("OnUpdate", function(_, elapsed)
	elapsedSinceLast = elapsedSinceLast + elapsed
	if elapsedSinceLast < 0.1 then
		return
	end
	elapsedSinceLast = 0

	if not AutoTurnIn.db or not AutoTurnIn.db.profile then
		return
	end

	local worldMapShown = WorldMapFrame:IsShown()
	if IsSecretValue(worldMapShown) then
		return
	end

	-- 浮层挂在 UIParent 下，不会随地图自动隐藏，这里强制跟随地图显隐。
	coordOverlay:SetShown(worldMapShown and AutoTurnIn.db.profile.map_coords)

	if worldMapShown and AutoTurnIn.db.profile.map_coords then
		local mx, my = GetMouseCoord()
		if mx and my then
			coordMouse:SetText(string.format("cursor = %04.1f / %04.1f", mx, my))
		end

		local px, py = GetPlayerCoord()
		if px and py then
			coordPlayer:SetText(string.format("you = %04.1f / %04.1f", px, py))
		end
	end

	if coordMiniMap and AutoTurnIn.db.profile.minimap_coords then
		local px, py = GetPlayerCoord()
		if px and py then
			coordMiniMap:SetText(string.format("%04.1f / %04.1f", px, py))
		end
	end
end)

function AutoTurnIn:SwitchMapCoords(flag)
	if coordOverlay then
		coordOverlay:SetShown(not not flag and WorldMapFrame:IsShown())
	end
end

function AutoTurnIn:SwitchMiniMapCoords(flag)
	if coordMiniMapOverlay then
		coordMiniMapOverlay:SetShown(not not flag)
	end
end
