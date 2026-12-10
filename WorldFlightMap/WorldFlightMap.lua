local LibShowUIPanel = LibStub("LibShowUIPanel-1.0")
local ShowUIPanel = LibShowUIPanel.ShowUIPanel
local HideUIPanel = LibShowUIPanel.HideUIPanel
local IconScale = 1.0
local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local GetInstanceInfo = GetInstanceInfo
local GetTaxiMapID = GetTaxiMapID
local GetNumRoutes = GetNumRoutes
local TaxiGetNodeSlot = TaxiGetNodeSlot
local CloseTaxiMap = CloseTaxiMap
local pairs, wipe, tonumber = pairs, wipe, tonumber
local exp = math.exp
local C_Map = C_Map
local C_TaxiMap = C_TaxiMap
local FLIGHT_STATE_UNREACHABLE = Enum.FlightPathState.Unreachable
local FLIGHT_STATE_REACHABLE = Enum.FlightPathState.Reachable
local MAP_TYPE_CONTINENT = Enum.UIMapType.Continent
local PIN_TEMPLATE = "WorldFlightPinTemplate"
local MAP_CACHE_LIMIT = 40
local PIN_SCALE_COEFFICIENT = -0.00000619843198095
local ARROW_BOUNCE_OFFSET = 10
local ARROW_SIZE = 32
local EMPTY_TABLE = {}
local FLIGHT_MAP_INSTANCES = {
	[2481] = true,
	[2657] = true,
	[2769] = true,
}
local CONTINENT_CHECK_BYPASS_MAPS = {
	[2600] = true,
	[2601] = true,
	[16365] = true,
}
local flightMapFrame = FlightMapFrame
FlightMapFrame = WorldMapFrame
local MapSizeCache = {}
local MapSizeCacheCount = 0

local function PruneMapCache()

	if MapSizeCacheCount > MAP_CACHE_LIMIT then
		wipe(MapSizeCache)
		MapSizeCacheCount = 0
	end
end

local function GetCurrentMapContinent(uiMapID)

	if not uiMapID then
		return
	end

	local continent = MapUtil.GetMapParentInfo(uiMapID, Enum.UIMapType.Continent)

	if continent then
		return continent.mapID
	end
end

local function GetParentZone(uiMapID)

	if not uiMapID then
		return
	end

	local zone = MapUtil.GetMapParentInfo(uiMapID, Enum.UIMapType.Zone, uiMapID ~= 2346)

	if zone then
		return zone.mapID
	end

	local continent = GetCurrentMapContinent(uiMapID)

	if continent then
		return continent
	end

	return uiMapID
end

local function GetMapSize(uiMapID, noLoop)
	uiMapID = uiMapID or WorldMapFrame:GetMapID()

	if not uiMapID then
		return
	end

	local cached = MapSizeCache[uiMapID]

	if cached then
		return cached
	end

	local topleft = select(2, C_Map.GetWorldPosFromMapPos(uiMapID, {x = 0, y = 0}))
	local bottomright = select(2, C_Map.GetWorldPosFromMapPos(uiMapID, {x = 1, y = 1}))

	if not (topleft and bottomright) then
		return
	end

	local left, top = topleft.y, topleft.x
	local right, bottom = bottomright.y, bottomright.x
	local width, height = left - right, top - bottom
	local continentMapID = GetCurrentMapContinent(uiMapID)
	local mapInfo = C_Map.GetMapInfo(uiMapID)

	if continentMapID and not noLoop then
		local continentSize = GetMapSize(continentMapID, true)

		if continentSize then
			local relLeft, relRight, relTop, relBottom = C_Map.GetMapRectOnMap(uiMapID, continentMapID)
			left = continentSize.left - continentSize.width * relLeft
			right = continentSize.left - continentSize.width * relRight
			top = continentSize.top - continentSize.height * relTop
			bottom = continentSize.top - continentSize.height * relBottom
		end
	end

	local mapSize = {left = left, top = top, right = right, bottom = bottom, width = width, height = height, mapID = uiMapID, continent = continentMapID, mapInfo = mapInfo}
	PruneMapCache()
	MapSizeCacheCount = MapSizeCacheCount + 1
	MapSizeCache[uiMapID] = mapSize

	return mapSize
end

local TaxiNodeCache = {}

local function GetTaxiNodeIndex(mapID)

	if not mapID then
		return EMPTY_TABLE
	end

	local index = TaxiNodeCache[mapID]

	if index then
		return index
	end

	index = {}
	local nodes = C_TaxiMap.GetTaxiNodesForMap(mapID)

	if nodes then
		for _, node in pairs(nodes) do
			index[tonumber(node.nodeID)] = node
		end
	end

	TaxiNodeCache[mapID] = index

	return index
end

local WorldFlightMapProvider = CreateFromMixins(FlightMap_FlightPathDataProviderMixin)
local BaseRefreshAllData = WorldFlightMapProvider.RefreshAllData
WorldFlightMapProvider.playAnimNames = {}
local PinArrows = setmetatable({}, {__mode = "k"})

local function BounceAnimation(group)
	local tx, parent, bounce = group.tx, group.parent, group.bounce
	tx:ClearAllPoints()

	if group.up then
		tx:SetPoint("BOTTOM", parent, "TOP", 0, ARROW_BOUNCE_OFFSET)
		bounce:SetSmoothing("OUT")
	else
		tx:SetPoint("BOTTOM", parent, "TOP")
		bounce:SetSmoothing("IN")
	end

	bounce:SetOffset(0, group.up and -ARROW_BOUNCE_OFFSET or ARROW_BOUNCE_OFFSET)
	group.up = not group.up
	group:Play()
end

local function ResetAnimation(group)
	group:Stop()
	group.up = true
	BounceAnimation(group)
end

local function StopAnimation(group)

	if group:IsPlaying() then
		group:Stop()
	end
end

local function GetArrow(pin)
	local frame = PinArrows[pin]

	if frame then
		return frame
	end

	frame = CreateFrame("Frame", nil, pin)
	frame:SetAllPoints(pin)
	local tx = frame:CreateTexture(nil, "OVERLAY")
	tx:SetPoint("BOTTOM", frame, "TOP")
	tx:SetSize(ARROW_SIZE, ARROW_SIZE)
	tx:SetTexture("interface/minimap/minimap-deadarrow")
	tx:SetTexCoord(0, 1, 1, 0)
	local group = tx:CreateAnimationGroup()
	group.tx = tx
	group.parent = frame
	group.up = false
	local bounce = group:CreateAnimation("Translation")
	bounce:SetOffset(0, ARROW_BOUNCE_OFFSET)
	bounce:SetDuration(0.5)
	bounce:SetSmoothing("IN")
	group.bounce = bounce
	group:SetScript("OnFinished", BounceAnimation)
	frame.group = group
	frame.arrow = tx
	frame.pin = pin
	frame:Hide()
	PinArrows[pin] = frame

	return frame
end

local function RefreshPinNudges(provider)
	local map = provider:GetMap()

	if not map then
		return
	end

	local playAnimNames = provider.playAnimNames

	for pin in map:EnumeratePinsByTemplate(PIN_TEMPLATE) do
		if playAnimNames[pin.name] then
			pin:Hide()
		else
			pin:ClearNudgeSettings()
			pin:ApplyCurrentPosition()
		end
	end
end

function WorldFlightMapProvider:OnAdded(...)
	FlightMap_FlightPathDataProviderMixin.OnAdded(self, ...)
	WorldFlightMap:SetEnabled(true)
end

function WorldFlightMapProvider:OnEvent(event, ...)

	if event == "TAXIMAP_OPENED" then
		if InCombatLockdown() then
			CloseTaxiMap()

			return
		end

		local overrideMapID

		if IsInInstance() then
			local instanceID = select(8, GetInstanceInfo())

			if FLIGHT_MAP_INSTANCES[instanceID] then
				if flightMapFrame then
					flightMapFrame:UnregisterAllEvents()
					FlightMapFrame = flightMapFrame
					ShowUIPanel(flightMapFrame)
				end

				return
			elseif instanceID == 2516 then
				overrideMapID = 2093
			else
				overrideMapID = C_Map.GetBestMapForUnit("player")
			end
		end

		self:SetTaxiState(true)
		local rawTaxiMapID = GetTaxiMapID()
		local playerMapID = C_Map.GetBestMapForUnit("player")
		local playerMapInfo = playerMapID and C_Map.GetMapInfo(playerMapID)
		local bestMapID = overrideMapID

		if not bestMapID then
			if playerMapInfo and playerMapInfo.mapType and playerMapInfo.mapType >= Enum.UIMapType.Zone then
				bestMapID = playerMapID
			elseif rawTaxiMapID then
				bestMapID = rawTaxiMapID
			elseif playerMapID then
				bestMapID = playerMapID
			end
		end

		local baseMapID = bestMapID or playerMapID
		wipe(TaxiNodeCache)
		self.taxiMap = GetMapSize(baseMapID)
		self.playerContinent = GetCurrentMapContinent(baseMapID)

		if not self:GetMap():IsShown() then
			if not WorldMapFrame:IsShown() then
				ShowUIPanel(WorldMapFrame)
			else
				HideUIPanel(WorldMapFrame)
			end

			if bestMapID then
				self:GetMap():SetMapID(bestMapID)
			elseif playerMapInfo and playerMapInfo.parentMapID then
				local parentZone = GetParentZone(playerMapID)

				if parentZone then
					self:GetMap():SetMapID(parentZone)
				end
			end
		end

		self:RefreshAllData()
	elseif event == "TAXIMAP_CLOSED" then
		if FlightMapFrame ~= WorldMapFrame then
			if flightMapFrame then
				if flightMapFrame.OnEvent then
					flightMapFrame:OnEvent(event, ...)
				else
					HideUIPanel(flightMapFrame)
				end
			end

			FlightMapFrame = WorldMapFrame

			return
		end

		self:SetTaxiState(false)

		if not InCombatLockdown() and self:GetMap():IsShown() then
			if not WorldMapFrame:IsShown() then
				ShowUIPanel(WorldMapFrame)
			else
				HideUIPanel(WorldMapFrame)
			end
		end

		self:RemoveAllData()
	end
end

function WorldFlightMapProvider:OnMapChanged()
	self.worldMap = GetMapSize(self:GetMap():GetMapID())
	FlightMap_FlightPathDataProviderMixin.OnMapChanged(self)
end

function WorldFlightMapProvider:RefreshAllData(...)

	if self.refreshing then
		return BaseRefreshAllData(self, ...)
	end

	self.refreshing = true
	wipe(self.playAnimNames)
	BaseRefreshAllData(self, ...)
	RefreshPinNudges(self)
	wipe(self.playAnimNames)
	self.refreshing = nil
end

function WorldFlightMapProvider:AddFlightNode(taxiNodeData)
	local taxiMap, worldMap = self.taxiMap, self.worldMap

	if not taxiMap or not worldMap or not worldMap.left then
		return
	end

	if not worldMap.width or worldMap.width == 0 or not worldMap.height or worldMap.height == 0 then
		return
	end

	local worldMapID = worldMap.mapID

	if not CONTINENT_CHECK_BYPASS_MAPS[worldMapID] and taxiMap.mapID ~= worldMapID and worldMap.continent ~= self.playerContinent then
		return
	end

	local taxiX, taxiY = taxiNodeData.position:GetXY()
	local worldTaxiX = taxiMap.left - taxiX * taxiMap.width
	local worldTaxiY = taxiMap.top - taxiY * taxiMap.height
	local mapTaxiX = (worldMap.left - worldTaxiX) / worldMap.width
	local mapTaxiY = (worldMap.top - worldTaxiY) / worldMap.height
	local landmark = GetTaxiNodeIndex(worldMapID)[tonumber(taxiNodeData.nodeID)]

	if landmark then
		mapTaxiX, mapTaxiY = landmark.position.x, landmark.position.y
	end

	local position = taxiNodeData.position

	if position.SetXY then
		position:SetXY(mapTaxiX, mapTaxiY)
	else
		position.x = mapTaxiX
		position.y = mapTaxiY
	end

	local playAnim = taxiNodeData.state ~= FLIGHT_STATE_UNREACHABLE

	if playAnim and taxiNodeData.name then
		self.playAnimNames[taxiNodeData.name] = true
	end

	local pin = self:GetMap():AcquirePin(PIN_TEMPLATE, playAnim)
	if playAnim and taxiNodeData.state == FLIGHT_STATE_REACHABLE
		and taxiNodeData.textureKit ~= "FlightMaster_ProgenitorObelisk"
		and worldMap.mapInfo and worldMap.mapInfo.mapType and worldMap.mapInfo.mapType > MAP_TYPE_CONTINENT then
		local arrow = GetArrow(pin)
		ResetAnimation(arrow.group)
		arrow:Show()
	else
		local arrow = PinArrows[pin]

		if arrow then
			arrow:Hide()
			StopAnimation(arrow.group)
		end
	end

	self.slotIndexToPin[taxiNodeData.slotIndex] = pin
	pin:SetPosition(position:GetXY())
	pin.taxiNodeData = taxiNodeData
	pin.textureKit = taxiNodeData.textureKit
	pin.isMapLayerTransition = taxiNodeData.isMapLayerTransition
	pin.owner = self
	pin.linkedPins = {}
	pin:SetFlightPathStyle(taxiNodeData.state)
	pin:UpdatePinSize(taxiNodeData.state)
	pin:UseFrameLevelType("PIN_FRAME_LEVEL_TOPMOST")
	local initialScaleFactor = IconScale * exp(PIN_SCALE_COEFFICIENT * worldMap.width)
	pin:SetScalingLimits(1.25, initialScaleFactor, initialScaleFactor * 1.25)
	pin:SetShown(playAnim or taxiNodeData.isMapLayerTransition)
	_G["TaxiButton" .. taxiNodeData.slotIndex] = pin
	pin:SetID(taxiNodeData.slotIndex)
end

function WorldFlightMapProvider:RemoveAllData()
	self:GetMap():RemoveAllPinsByTemplate(PIN_TEMPLATE)
	self:GetMap():ResetTitleAndPortraitIcon()

	if self.linePool then
		self.linePool:ReleaseAll()
	end

	if self.slotIndexToPin then
		for slotIndex in pairs(self.slotIndexToPin) do
			_G["TaxiButton" .. slotIndex] = nil
		end

		wipe(self.slotIndexToPin)
	end

	for _, arrow in pairs(PinArrows) do
		arrow:Hide()
		StopAnimation(arrow.group)
	end

	wipe(self.playAnimNames)
	wipe(TaxiNodeCache)
end

function WorldFlightMapProvider:HighlightRouteToPin(pin)

	if self.playerContinent == 905 then
		return
	end

	if not self.linePool then
		self.linePool = CreateLinePool(pin, "BACKGROUND", -2)
	end

	local taxiSlotIndex = pin.taxiNodeData.slotIndex

	for routeIndex = 1, GetNumRoutes(taxiSlotIndex) do
		local sourceIndex = TaxiGetNodeSlot(taxiSlotIndex, routeIndex, true)
		local destIndex = TaxiGetNodeSlot(taxiSlotIndex, routeIndex, false)
		local startPin = self.slotIndexToPin[sourceIndex]
		local destPin = self.slotIndexToPin[destIndex]

		if startPin and destPin then
			local Line = self.linePool:Acquire()
			Line:SetAtlas("_UI-Taxi-Line-horizontal")
			Line:SetThickness(32)
			Line:SetStartPoint("CENTER", startPin)
			Line:SetEndPoint("CENTER", destPin)
			Line:Show()
			startPin:Show()
			destPin:Show()
		end
	end
end

function WorldFlightMapProvider:RemoveRouteToPin(pin)

	if self.linePool then
		self.linePool:ReleaseAll()
	end

	for _, p in pairs(self.slotIndexToPin) do
		p:SetShown(p.taxiNodeData.state ~= FLIGHT_STATE_UNREACHABLE)
	end
end

function WorldFlightMapProvider:ShowBackgroundRoutesFromCurrent()
end

function WorldFlightMapProvider:OnHide()

	if InCombatLockdown() then
		return
	end

	if self:IsTaxiOpen() then
		CloseTaxiMap()
	end
end

function WorldFlightMapProvider:IsTaxiOpen()
	return self.taxiOpen
end

function WorldFlightMapProvider:SetTaxiState(state)
	self.taxiOpen = state
end

local eventFrame = CreateFrame("Frame", "WorldFlightMapFrame")
eventFrame:SetScript("OnEvent", function(_, event, ...)
	WorldFlightMapProvider:OnEvent(event, ...)
end)

WorldFlightMap = {enabled = false}

function WorldFlightMap:SetEnabled(enable)

	if self.enabled == enable then
		return
	end

	self.enabled = enable

	if enable then
		UIParent:UnregisterEvent("TAXIMAP_OPENED")

		if TaxiFrame then
			TaxiFrame:UnregisterEvent("TAXIMAP_OPENED")
			TaxiFrame:UnregisterEvent("TAXIMAP_CLOSED")
		end

		eventFrame:RegisterEvent("TAXIMAP_OPENED")
		eventFrame:RegisterEvent("TAXIMAP_CLOSED")
		FlightMapFrame = WorldMapFrame
	else
		eventFrame:UnregisterEvent("TAXIMAP_OPENED")
		eventFrame:UnregisterEvent("TAXIMAP_CLOSED")
		FlightMapFrame = flightMapFrame or WorldMapFrame
		UIParent:RegisterEvent("TAXIMAP_OPENED")

		if TaxiFrame then
			TaxiFrame:RegisterEvent("TAXIMAP_CLOSED")
		end

		wipe(TaxiNodeCache)
		WorldFlightMapProvider:RemoveAllData()
	end
end

WorldMapFrame:AddDataProvider(WorldFlightMapProvider)
WorldFlightPinMixin = CreateFromMixins(FlightMap_FlightPointPinMixin)
WorldFlightPinMixin.SetPassThroughButtons = function() end

function WorldMapFrame:ResetTitleAndPortraitIcon()
end

function WorldMapFrame:UpdateTitleAndPortraitIcon()
end

local cleanupFrame = CreateFrame("Frame")
cleanupFrame:RegisterEvent("PLAYER_LOGOUT")
cleanupFrame:SetScript("OnEvent", function()
	wipe(MapSizeCache)
	MapSizeCacheCount = 0
	wipe(TaxiNodeCache)
end)
