local LibStub = _G.LibStub
local ADDON_NAME, private = ...

local AL = LibStub("AceLocale-3.0"):GetLocale("RareScanner");

local HBD_Pins = LibStub("HereBeDragons-Pins-2.0")
local HBD = LibStub("HereBeDragons-2.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")

local ldi = LibStub("LibDBIcon-1.0")

local RSMinimap = private.NewLib("RareScannerMinimap")

local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSContainerDB = private.ImportLib("RareScannerContainerDB")
local RSEventDB = private.ImportLib("RareScannerEventDB")
local RSGuideDB = private.ImportLib("RareScannerGuideDB")

local RSMap = private.ImportLib("RareScannerMap")
local RSRecentlySeenTracker = private.ImportLib("RareScannerRecentlySeenTracker")
local RSNpcPOI = private.ImportLib("RareScannerNpcPOI")
local RSContainerPOI = private.ImportLib("RareScannerContainerPOI")
local RSEventPOI = private.ImportLib("RareScannerEventPOI")
local RSGuidePOI = private.ImportLib("RareScannerGuidePOI")

local RSConstants = private.ImportLib("RareScannerConstants")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSUtils = private.ImportLib("RareScannerUtils")
local RSIcons = private.ImportLib("RareScannerIcons")
local RSOverlayZone = private.ImportLib("RareScannerOverlayZone")

local MINIMAP_BUTTON_NAME = "RareScannerMinimapIcon"
local OVERLAY_FRAME_LEVEL = 1001
local ENTITY_FRAME_LEVEL = 1002
local GUIDE_FRAME_LEVEL = 1004

function RSMinimap.LoadMinimapButton()
	local RareScannerMinimapLDB = LibStub("LibDataBroker-1.1"):NewDataObject("RareScannerLDB", {
		type = "data source",
		text = "RareScanner",
		label = "RareScanner",
		icon = RSConstants.ADDON_ICON_TEXTURE,
		OnClick = function(self, button) 
			if (not InCombatLockdown()) then
				if (button == "LeftButton") then
					RSExplorerFrame:Show()
				elseif (button == "RightButton") then
					Settings.OpenToCategory(AceConfigDialog.BlizOptionsIDMap["RareScanner"])
				end
			end
		end,
		OnTooltipShow = function(tooltip)
			tooltip:SetText("RareScanner")
			tooltip:AddLine(AL["MINIMAP_ICON_TOOLTIP1"], 1, 1, 1)
			tooltip:AddLine(AL["MINIMAP_ICON_TOOLTIP2"], 1, 1, 1)
		end
	})
	
	ldi:Register(MINIMAP_BUTTON_NAME, RareScannerMinimapLDB, RSConfigDB.GetMMinimapButtonDB()) 
end

function RSMinimap.ToggleMinimapButton() 
	if (RSConfigDB.IsShowingMinimapButton()) then 
		ldi:Show(MINIMAP_BUTTON_NAME) 
	else 
		ldi:Hide(MINIMAP_BUTTON_NAME) 
	end 
end

local previousMapID
local pinFramesPool
local guideFramesPool

function RSMinimap.RemoveAllData()
	HBD_Pins:RemoveAllMinimapIcons(RSMinimap)
	
	if (pinFramesPool) then
		pinFramesPool:ReleaseAll()
	end
	
	RSMinimap.RemoveAllOverlays()
	
	if (guideFramesPool) then
		guideFramesPool:ReleaseAll()
	end
end

local function AddMinimapPin(POI)
	if (not POI) then
		return
	end
	
	local pin = pinFramesPool:Acquire()
	pin.POI = POI
		
	if (not POI.worldmap) then
		RSIcons.SetTexture(pin.Texture, POI)
		pin.Texture:SetScale(RSConfigDB.GetIconsMinimapScale())
		pin:SetFrameLevel(ENTITY_FRAME_LEVEL)
		pin.IconTexture:SetAtlas(POI.iconAtlas)
		if (type(POI.mapID) == "number" and type(RSUtils.FixCoord(POI.x)) == "number" and type(RSUtils.FixCoord(POI.y)) == "number") then
			HBD_Pins:AddMinimapIconMap(RSMinimap, pin, POI.mapID, RSUtils.FixCoord(POI.x), RSUtils.FixCoord(POI.y), false, false)
		end
	end
end

function RSMinimap.RefreshAllData(forzed)
	if (not Minimap:IsVisible()) then
		RSMinimap.RemoveAllData()
		return
	end
	
	if (not RSConfigDB:IsShowingMinimapIcons()) then
		RSMinimap.RemoveAllData()
		return
	end

	local mapID = C_Map.GetBestMapForUnit("player")
	if (not mapID or mapID == 0) then
		return
	end

	if (not forzed and previousMapID and previousMapID == mapID) then
		return
	end

	if (not pinFramesPool) then
		pinFramesPool = CreateFramePool("FRAME", Minimap, "RSMinimapPinTemplate");
	end

	RSMinimap.RemoveAllData()

	previousMapID = mapID

	local POIs = RSMap.GetMapPOIs(mapID, false, true)
	if (not POIs) then
		return
	end

	for _, POI in ipairs (POIs) do
		AddMinimapPin(POI)
	end
	
	for entityID, _ in pairs (RSGeneralDB.GetAllOverlayActive()) do
		RSMinimap.AddOverlay(entityID)
	end
	
	if (RSGeneralDB.GetGuideActive()) then
		RSMinimap.AddGuide(RSGeneralDB.GetGuideActive())
	end
end

local function GetPinFoundInfo(alreadyFoundInfo, POI)
	local pinFoundInfo = {}
	RSUtils.CloneTable(alreadyFoundInfo, pinFoundInfo)
	pinFoundInfo.mapID = POI.mapID
	pinFoundInfo.coordX = POI.x
	pinFoundInfo.coordY = POI.y
	return pinFoundInfo
end

function RSMinimap.RefreshEntityState(entityID)
	if (pinFramesPool) then
		local pinExists = false
		for pin in pinFramesPool:EnumerateActive() do
			local POI = pin.POI
			if (POI.entityID == entityID) then
				pinExists = true
				HBD_Pins:RemoveMinimapIcon(RSMinimap, pin)
				local isRecentlySeenSpot = POI.isRecentlySeenSpot
				
				local isFiltered = false
				if (POI.isNpc) then
					local alreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(entityID, RSConstants.NPC_VIGNETTE)
					if (alreadyFoundInfo and isRecentlySeenSpot) then
						alreadyFoundInfo = GetPinFoundInfo(alreadyFoundInfo, POI)
					end
					
					POI = RSNpcPOI.GetNpcPOI(entityID, POI.mapID, RSNpcDB.GetInternalNpcInfo(entityID), alreadyFoundInfo)
					if (POI.isDead and not RSConfigDB.IsShowingAlreadyKilledNpcs()) then
						isFiltered = true
					end
				elseif (POI.isContainer) then
					local alreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(entityID, RSConstants.CONTAINER_VIGNETTE)
					if (alreadyFoundInfo and isRecentlySeenSpot) then
						alreadyFoundInfo = GetPinFoundInfo(alreadyFoundInfo, POI)
					end
					
					POI = RSContainerPOI.GetContainerPOI(entityID, POI.mapID, RSContainerDB.GetInternalContainerInfo(entityID), alreadyFoundInfo)
					if (POI.isOpened and not RSConfigDB.IsShowingAlreadyOpenedContainers()) then
						isFiltered = true
					end
				elseif (POI.isEvent) then
					local alreadyFoundInfo = RSGeneralDB.GetAlreadyFoundEntity(entityID, RSConstants.EVENT_VIGNETTE)
					POI = RSEventPOI.GetEventPOI(entityID, POI.mapID, RSEventDB.GetInternalEventInfo(entityID), alreadyFoundInfo)
					if (POI.isCompleted and not RSConfigDB.IsShowingCompletedEvents()) then
						isFiltered = true
					end
				end
				
				if (isRecentlySeenSpot and not RSRecentlySeenTracker.IsRecentlySeen(entityID, POI.x, POI.y)) then
					isFiltered = true
				elseif (not POI.x or not POI.y) then
					isFiltered = true
				end
				
				if (isFiltered) then
					RSLogger:PrintDebugMessage(string.format("RSMinimap.RefreshEntityState[RELEASED][%s,x=%s,y=%s]", entityID, tostring(POI.x), tostring(POI.y)))
					pinFramesPool:Release(pin)
				else
					RSLogger:PrintDebugMessage(string.format("RSMinimap.RefreshEntityState[ADDED][%s,x=%s,y=%s]", entityID, tostring(POI.x), tostring(POI.y)))
					RSIcons.SetTexture(pin.Texture, POI)
					pin.Texture:SetScale(RSConfigDB.GetIconsMinimapScale())
					pin.IconTexture:SetAtlas(POI.iconAtlas)
					pin:SetFrameLevel(ENTITY_FRAME_LEVEL)
					if (type(POI.mapID) == "number" and type(RSUtils.FixCoord(POI.x)) == "number" and type(RSUtils.FixCoord(POI.y)) == "number") then
						HBD_Pins:AddMinimapIconMap(RSMinimap, pin, POI.mapID, RSUtils.FixCoord(POI.x), RSUtils.FixCoord(POI.y), false, false)
					end
				end
				
				if (not RSNpcDB.IsMultiZoneSpawn(entityID) and not RSContainerDB.IsRepeatable(entityID)) then
					break
				end
			end
		end
		
		if (not pinExists) then
			if (not previousMapID) then
				return
			else
				local mapID = C_Map.GetBestMapForUnit("player")
				if (not mapID or mapID ~= previousMapID) then
					return
				end
			end
	
			AddMinimapPin(RSMap.GetMapEntityPOI(entityID, previousMapID, false, true))
		end
	end
end

function RSMinimap.HideIcon(entityID, x, y)
	if (pinFramesPool) then
		for pin in pinFramesPool:EnumerateActive() do
			local POI = pin.POI
			if (x ~= nil and y ~= nil) then
				if (POI.entityID == entityID and POI.x == x and POI.y == y) then
					HBD_Pins:RemoveMinimapIcon(RSMinimap, pin)
					pinFramesPool:Release(pin)
					break
				end
			elseif (POI.entityID == entityID) then
				HBD_Pins:RemoveMinimapIcon(RSMinimap, pin)
				pinFramesPool:Release(pin)
				break
			end
		end
	end
end

local OVERLAY_UPDATE_SECONDS = 0.05

local MINIMAP_ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

local overlayZones = {}
local overlayFrame
local overlayTextures = { fill = {}, borders = {} }
local lastOverlayState = {}

local function IsMinimapRound()
	return not GetMinimapShape or GetMinimapShape() == "ROUND"
end

local function GetOverlayFrame()
	if (not overlayFrame) then
		overlayFrame = CreateFrame("Frame", nil, Minimap)
		overlayFrame:SetAllPoints(Minimap)
		overlayFrame:SetFrameLevel(OVERLAY_FRAME_LEVEL)
		overlayFrame:SetClipsChildren(true)
		overlayFrame.mask = overlayFrame:CreateMaskTexture()
		overlayFrame.mask:SetTexture(MINIMAP_ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		overlayFrame.mask:SetAllPoints(Minimap)
		overlayFrame.round = false

		local elapsedTime = 0
		overlayFrame:SetScript("OnUpdate", function(self, elapsed)
			elapsedTime = elapsedTime + elapsed
			if (elapsedTime >= OVERLAY_UPDATE_SECONDS) then
				elapsedTime = 0
				RSMinimap.UpdateOverlays()
			end
		end)
	end
	return overlayFrame
end

local function RefreshOverlayMask()
	local frame = GetOverlayFrame()
	local round = IsMinimapRound()
	if (frame.round ~= round) then
		frame.round = round
		for _, textures in pairs(overlayTextures) do
			for _, texture in ipairs(textures) do
				if (round) then
					texture:AddMaskTexture(frame.mask)
				else
					texture:RemoveMaskTexture(frame.mask)
				end
			end
		end
	end
end

local function GetOverlayTexture(textures, index, layer, r, g, b, a)
	local texture = textures[index]
	if (not texture) then
		local frame = GetOverlayFrame()
		texture = frame:CreateTexture(nil, layer)
		texture:SetColorTexture(1, 1, 1)
		texture:SetPoint("CENTER", Minimap, "CENTER", 0, 0)
		texture:SetSize(1, 1)
		if (frame.round) then
			texture:AddMaskTexture(frame.mask)
		end
		textures[index] = texture
	end
	texture:Show()

	if (texture.r ~= r or texture.g ~= g or texture.b ~= b or texture.a ~= a) then
		texture.r, texture.g, texture.b, texture.a = r, g, b, a
		texture:SetVertexColor(r, g, b, a)
	end
	return texture
end

local function SetOverlayQuad(texture, upperLeftX, upperLeftY, lowerLeftX, lowerLeftY, upperRightX, upperRightY, lowerRightX, lowerRightY)
	texture:SetVertexOffset(UPPER_LEFT_VERTEX, upperLeftX + 0.5, upperLeftY - 0.5)
	texture:SetVertexOffset(LOWER_LEFT_VERTEX, lowerLeftX + 0.5, lowerLeftY + 0.5)
	texture:SetVertexOffset(UPPER_RIGHT_VERTEX, upperRightX - 0.5, upperRightY - 0.5)
	texture:SetVertexOffset(LOWER_RIGHT_VERTEX, lowerRightX - 0.5, lowerRightY + 0.5)
end

local function HideOverlayTextures(textures, from)
	for i = from, #textures do
		textures[i]:Hide()
	end
end

local function IsQuadVisible(halfWidth, halfHeight, x1, y1, x2, y2, x3, y3, x4, y4)
	return math.min(x1, x2, x3, x4) < halfWidth and math.max(x1, x2, x3, x4) > -halfWidth
		and math.min(y1, y2, y3, y4) < halfHeight and math.max(y1, y2, y3, y4) > -halfHeight
end

local function IsNear(playerX, playerY, x, y, radius, reach)
	local distance = reach + radius
	return (x - playerX) ^ 2 + (y - playerY) ^ 2 <= distance * distance
end

function RSMinimap.UpdateOverlays(forced)
	local playerX, playerY, playerInstance = HBD:GetPlayerWorldPosition()
	local radius = C_Minimap.GetViewRadius()
	local facing = GetCVar("rotateMinimap") == "1" and GetPlayerFacing() or nil
	if (not playerX or not radius or radius <= 0) then
		return
	end

	local halfWidth, halfHeight = Minimap:GetWidth() / 2, Minimap:GetHeight() / 2
	local state = lastOverlayState
	if (not forced and state.x and state.radius == radius and state.facing == facing
		and math.sqrt((state.x - playerX) ^ 2 + (state.y - playerY) ^ 2) / radius * halfWidth < 0.25) then
		return
	end
	state.x, state.y, state.radius, state.facing = playerX, playerY, radius, facing
	RefreshOverlayMask()

	local sin, cos = math.sin(facing or 0), math.cos(facing or 0)
	local scaleX, scaleY = halfWidth / radius, halfHeight / radius
	local halfThickness = RSConfigDB.GetWorldMapOverlayBorderThickness() * RSConstants.OVERLAY_ZONE_MINIMAP_BORDER_SCALE / 2
	local halfThicknessYards = halfThickness / scaleX
	local numFill, numBorders = 0, 0

	local function Project(x, y)
		local dx, dy = playerX - x, playerY - y
		if (facing) then
			dx, dy = dx * cos - dy * sin, dx * sin + dy * cos
		end
		return dx * scaleX, -dy * scaleY
	end

	local reach = radius * math.sqrt(2)
	for _, info in pairs(overlayZones) do
		local distanceX = math.max(info.minX - playerX, 0, playerX - info.maxX)
		local distanceY = math.max(info.minY - playerY, 0, playerY - info.maxY)
		if (info.instance == playerInstance and distanceX * distanceX + distanceY * distanceY <= reach * reach) then
			for _, quad in ipairs(info.fill) do
				if (IsNear(playerX, playerY, quad.x, quad.y, quad.radius, reach)) then
					local x1, y1 = Project(quad[1], quad[2])
					local x2, y2 = Project(quad[3], quad[4])
					local x3, y3 = Project(quad[5], quad[6])
					local x4, y4 = Project(quad[7], quad[8])
					if (IsQuadVisible(halfWidth, halfHeight, x1, y1, x2, y2, x3, y3, x4, y4)) then
						numFill = numFill + 1
						local texture = GetOverlayTexture(overlayTextures.fill, numFill, "ARTWORK", info.r, info.g, info.b, RSConstants.OVERLAY_ZONE_FILL_ALPHA)
						SetOverlayQuad(texture, x1, y1, x2, y2, x3, y3, x4, y4)
					end
				end
			end

			if (halfThickness > 0) then
				for _, line in ipairs(info.borderLines) do
					if (IsNear(playerX, playerY, line.x, line.y, line.radius, reach)) then
						local innerX, innerY, outerX, outerY
						for i, point in ipairs(line) do
							local dx, dy = point[3] * halfThicknessYards, point[4] * halfThicknessYards
							local nextInnerX, nextInnerY = Project(point[1] - dx, point[2] - dy)
							local nextOuterX, nextOuterY = Project(point[1] + dx, point[2] + dy)
							if (i > 1 and IsQuadVisible(halfWidth, halfHeight, innerX, innerY, nextInnerX, nextInnerY, outerX, outerY, nextOuterX, nextOuterY)) then
								numBorders = numBorders + 1
								local texture = GetOverlayTexture(overlayTextures.borders, numBorders, "OVERLAY", info.r, info.g, info.b, RSConstants.OVERLAY_ZONE_BORDER_ALPHA)
								SetOverlayQuad(texture, innerX, innerY, nextInnerX, nextInnerY, outerX, outerY, nextOuterX, nextOuterY)
							end
							innerX, innerY, outerX, outerY = nextInnerX, nextInnerY, nextOuterX, nextOuterY
						end
					end
				end
			end
		end
	end

	HideOverlayTextures(overlayTextures.fill, numFill + 1)
	HideOverlayTextures(overlayTextures.borders, numBorders + 1)
end

function RSMinimap.AddOverlay(entityID)
	local mapID = C_Map.GetBestMapForUnit("player")
	if (not mapID or mapID == 0) then
		return
	end
	
	local overlayActive = RSGeneralDB.GetOverlayActive(entityID)
	if (not overlayActive) then
		return
	end
	
	local isNpc = false
	local isContainer = false
	if (RSNpcDB.GetInternalNpcInfo(entityID)) then
		isNpc = true
	elseif (RSContainerDB.GetInternalContainerInfo(entityID)) then
		isContainer = true
	end
	
	if ((isNpc and not RSNpcDB.IsInternalNpcInMap(entityID, mapID)) or (isContainer and not RSContainerDB.IsInternalContainerInMap(entityID, mapID))) then
		return
	end

	local overlay = nil
	if (isNpc) then
		overlay = RSNpcDB.GetInternalNpcOverlay(entityID, mapID)
	elseif (isContainer) then
		overlay = RSContainerDB.GetInternalContainerOverlay(entityID, mapID)
	end

	if (overlay) then
		local worldX, worldY, instance = HBD:GetWorldCoordinatesFromZone(0, 0, mapID)
		local worldX2, worldY2 = HBD:GetWorldCoordinatesFromZone(1, 1, mapID)
		if (not worldX or not worldX2) then
			return
		end

		local r, g, b = RSConfigDB.GetWorldMapOverlayColour(overlayActive.colourID)
		local zone = RSOverlayZone.GetZone(overlay, nil, isContainer)
		local worldWidth, worldHeight = worldX2 - worldX, worldY2 - worldY
		local info = { r = r, g = g, b = b, instance = instance, fill = {}, borderLines = {} }

		local function GetWorld(x, y)
			return worldX + x * worldWidth, worldY + y * worldHeight
		end

		local left, top = GetWorld(zone.left, zone.top)
		local right, bottom = GetWorld(zone.right, zone.bottom)
		info.minX, info.maxX = math.min(left, right), math.max(left, right)
		info.minY, info.maxY = math.min(top, bottom), math.max(top, bottom)

		local function SetCircle(target, points)
			local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
			for _, point in ipairs(points) do
				minX, maxX = math.min(minX, point[1]), math.max(maxX, point[1])
				minY, maxY = math.min(minY, point[2]), math.max(maxY, point[2])
			end
			target.x, target.y = (minX + maxX) / 2, (minY + maxY) / 2
			target.radius = math.sqrt((maxX - minX) ^ 2 + (maxY - minY) ^ 2) / 2
		end

		for _, quad in ipairs(zone.fill) do
			local x1, y1 = GetWorld(quad[2], quad[1])
			local x2, y2 = GetWorld(quad[5], quad[4])
			local x3, y3 = GetWorld(quad[3], quad[1])
			local x4, y4 = GetWorld(quad[6], quad[4])
			local corners = { x1, y1, x2, y2, x3, y3, x4, y4 }
			SetCircle(corners, { { x1, y1 }, { x2, y2 }, { x3, y3 }, { x4, y4 } })
			tinsert(info.fill, corners)
		end

		local yardsPerMapWidth = math.abs(worldWidth)
		for _, points in ipairs(zone.borderLines) do
			local worldPoints = {}
			for i, point in ipairs(points) do
				local x, y = GetWorld(point[1], point[2])
				local miterX = point[3] * point[5] * worldWidth / yardsPerMapWidth
				local miterY = point[4] * point[5] / zone.aspect * worldHeight / yardsPerMapWidth
				worldPoints[i] = { x, y, miterX, miterY }
			end
			SetCircle(worldPoints, worldPoints)
			tinsert(info.borderLines, worldPoints)
		end

		overlayZones[entityID] = info
		GetOverlayFrame():Show()
		RSMinimap.UpdateOverlays(true)
	end
end

function RSMinimap.RemoveOverlay(entityID)
	if (overlayZones[entityID]) then
		overlayZones[entityID] = nil
		RSMinimap.UpdateOverlays(true)
		if (not next(overlayZones)) then
			overlayFrame:Hide()
		end
	end
end

function RSMinimap.RemoveAllOverlays()
	wipe(overlayZones)
	if (overlayFrame) then
		for _, textures in pairs(overlayTextures) do
			HideOverlayTextures(textures, 1)
		end
		overlayFrame:Hide()
	end
end

function RSMinimap.AddGuide(entityID)
	local mapID = C_Map.GetBestMapForUnit("player")
	if (not mapID or mapID == 0) then
		return
	end
	
	if (not RSGeneralDB.GetGuideActive() or RSGeneralDB.GetGuideActive() ~= entityID) then
		return
	end
	
	if (not guideFramesPool) then
		guideFramesPool = CreateFramePool("FRAME", Minimap, "RSMinimapPinTemplate");
	end

	local guide = nil
	if (RSNpcDB.GetInternalNpcInfo(entityID)) then
		guide = RSGuideDB.GetNpcGuide(entityID, mapID)
	elseif (RSContainerDB.GetInternalContainerInfo(entityID)) then
		guide = RSGuideDB.GetContainerGuide(entityID, mapID)
	else
		guide = RSGuideDB.GetEventGuide(entityID, mapID)
	end

	if (guide) then
		for pinType, info in pairs (guide) do
			if (not info.questID or not C_QuestLog.IsQuestFlaggedCompleted(info.questID)) then
				local POI = RSGuidePOI.GetGuidePOI(entityID, pinType, info)
				local pin = guideFramesPool:Acquire()
				pin.POI = POI
				if (pin.POI.tooltip and pin.POI.tooltip.comment) then
					pin.POI.name = pin.POI.tooltip.comment
				end
				pin.Texture:SetTexture(POI.texture)
				pin.Texture:SetScale(RSConfigDB.GetIconsMinimapScale())
				pin.IconTexture:SetAtlas(POI.iconAtlas)
				pin:SetFrameLevel(GUIDE_FRAME_LEVEL)
				HBD_Pins:AddMinimapIconMap(RSMinimap, pin, mapID, POI.x, POI.y, false, false)
			end
		end
	end
end

function RSMinimap.RemoveGuide(entityID)
	if (guideFramesPool) then
		for pin in guideFramesPool:EnumerateActive() do
			if (pin.POI.entityID == entityID) then
				guideFramesPool:Release(pin)
				HBD_Pins:RemoveMinimapIcon(RSMinimap, pin)
			end
		end
	end
end
