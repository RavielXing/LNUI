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
local C_Map = C_Map
local C_TaxiMap = C_TaxiMap
local C_AddOns = C_AddOns

local flightMapFrame = FlightMapFrame
FlightMapFrame = WorldMapFrame

local MapSizeCache = {} 

local MAP_CACHE_LIMIT = 40
local function PruneMapCache()
	local count = 0
	for _ in pairs(MapSizeCache) do
		count = count + 1
	end
	if count > MAP_CACHE_LIMIT then
		wipe(MapSizeCache)
	end
end

local function GetCurrentMapContinent(uiMapID)
	if uiMapID then
		local continent = MapUtil.GetMapParentInfo(uiMapID, Enum.UIMapType.Continent)
		if continent then
			return continent.mapID
		end
	end
end

local function GetParentZone(uiMapID)
	if uiMapID then
		local zone = MapUtil.GetMapParentInfo(uiMapID, Enum.UIMapType.Zone, uiMapID ~= 2346)
		if zone then
			return zone.mapID
		end
		local continent = MapUtil.GetMapParentInfo(WorldMapFrame:GetMapID(), Enum.UIMapType.Continent)
		if continent then
			return continent.mapID
		end
		return uiMapID
	end
end

local function GetMapSize(uiMapID, noLoop)
	uiMapID = uiMapID or WorldMapFrame:GetMapID()
	if not uiMapID then return end

	if MapSizeCache[uiMapID] then
		return MapSizeCache[uiMapID]
	end

	local instanceID, topleft = C_Map.GetWorldPosFromMapPos(uiMapID, {x = 0, y = 0})
	local instanceID2, bottomright = C_Map.GetWorldPosFromMapPos(uiMapID, {x = 1, y = 1})
	if not (instanceID and instanceID2) then return end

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
	MapSizeCache[uiMapID] = mapSize

	return mapSize
end

local TaxiNodeCache = {} 

local function GetCachedTaxiNodes(mapID)
	local nodes = TaxiNodeCache[mapID]
	if not nodes then
		nodes = C_TaxiMap.GetTaxiNodesForMap(mapID)
		TaxiNodeCache[mapID] = nodes
	end
	return nodes
end

WorldFlightMapProvider = CreateFromMixins(FlightMap_FlightPathDataProviderMixin)
function WorldFlightMapProvider:OnAdded(...)
	FlightMap_FlightPathDataProviderMixin.OnAdded(self, ...)

	UIParent:UnregisterEvent('TAXIMAP_OPENED')
	TaxiFrame:UnregisterAllEvents()

	self:RegisterEvent('TAXIMAP_OPENED')
	self:RegisterEvent('TAXIMAP_CLOSED')
	self:RegisterEvent('ADDON_LOADED')
end

local PinArrows = setmetatable({}, {__mode = 'k'}) 

local function BounceAnimation(self) 
	local tx, parent, bounce = self.tx, self.parent, self.bounce
	tx:ClearAllPoints()
	if self.up then
		tx:SetPoint('BOTTOM', parent, 'TOP', 0, 10)
		bounce:SetSmoothing('OUT')
	else
		tx:SetPoint('BOTTOM', parent, 'TOP')
		bounce:SetSmoothing('IN')
	end
	bounce:SetOffset(0, self.up and -10 or 10)
	self.up = not self.up
	self:Play()
end

local function ResetAnimation(self)
	self:Stop()
	self.up = true
	BounceAnimation(self)
end

local function GetArrow(pin)
	local existing = PinArrows[pin]
	if existing and existing.pin == pin then
		return existing
	end

	local f = CreateFrame('frame', nil, pin)
	f:SetAllPoints(pin)

	local tx = f:CreateTexture(nil, 'OVERLAY')
	tx:SetPoint('BOTTOM', f, 'TOP')
	tx:SetSize(32, 32)
	tx:SetTexture('interface/minimap/minimap-deadarrow')
	tx:SetTexCoord(0, 1, 1, 0)

	local group = tx:CreateAnimationGroup()
	group.tx = tx

	local bounce = group:CreateAnimation('Translation')
	bounce:SetOffset(0, 10)
	bounce:SetDuration(0.5)
	bounce:SetSmoothing('IN')
	group.bounce = bounce

	group.up = true

	group:SetScript('OnFinished', BounceAnimation)
	group.parent = f
	f.arrow = tx
	f.pin = pin
	group:Play()
	f.group = group

	PinArrows[pin] = f
	return f
end

function WorldFlightMapProvider:OnEvent(event, ...)
	if event == 'TAXIMAP_OPENED' then
		if InCombatLockdown() then
			CloseTaxiMap()
		else
			local overrideMapID
			if IsInInstance() then
				local _, _, _, _, _, _, _, instanceID = GetInstanceInfo()
				if instanceID == 2481 or instanceID == 2657 or instanceID == 2769 then
					if not C_AddOns.IsAddOnLoaded('Blizzard_FlightMap') then
						C_AddOns.UIParentLoadAddOn('Blizzard_FlightMap')
						FlightMapFrame:UnregisterAllEvents()
						flightMapFrame = FlightMapFrame
					else
						FlightMapFrame = flightMapFrame
					end

					ShowUIPanel(flightMapFrame)
					return
				elseif instanceID == 2516 then
					overrideMapID = 2093
				else
					local currentMapID = C_Map.GetBestMapForUnit('player')
					if currentMapID then
						overrideMapID = currentMapID
					end
				end
			end

			self:SetTaxiState(true)

			local rawTaxiMapID = GetTaxiMapID()
			local playerMapID = C_Map.GetBestMapForUnit('player')
			local playerMapInfo = C_Map.GetMapInfo(playerMapID)

			local bestMapID = overrideMapID
			if not bestMapID then
				if playerMapID and playerMapInfo and playerMapInfo.mapType
					and playerMapInfo.mapType >= Enum.UIMapType.Zone then
					bestMapID = playerMapID
				elseif rawTaxiMapID then
					bestMapID = rawTaxiMapID
				elseif playerMapID then
					bestMapID = playerMapID
				end
			end

			self.taxiMap = GetMapSize(bestMapID)
			self.playerContinent = GetCurrentMapContinent(bestMapID or playerMapID)

			if not self:GetMap():IsShown() and not InCombatLockdown() then
				if not WorldMapFrame:IsShown() then ShowUIPanel(WorldMapFrame) else HideUIPanel(WorldMapFrame) end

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
		end
	elseif event == 'TAXIMAP_CLOSED' then
		if FlightMapFrame ~= WorldMapFrame then
			flightMapFrame:OnEvent(event, ...)
			FlightMapFrame = WorldMapFrame
			return
		end

		self:SetTaxiState(false)

		if self:GetMap():IsShown() and not InCombatLockdown() then
			if not WorldMapFrame:IsShown() then ShowUIPanel(WorldMapFrame) else HideUIPanel(WorldMapFrame) end
		end

		self:RemoveAllData()
	end
end

function WorldFlightMapProvider:OnMapChanged()
	wipe(TaxiNodeCache)
	local uiMapID = self:GetMap():GetMapID()
	self.worldMap = GetMapSize(uiMapID)
	FlightMap_FlightPathDataProviderMixin.OnMapChanged(self)
end

local E = 2.718281828459045

function WorldFlightMapProvider:AddFlightNode(taxiNodeData)
	if self.taxiMap and self.worldMap and self.worldMap.left then
		local skipContinentCheck = false
		if self.taxiMap.mapID == self.worldMap.mapID then
			skipContinentCheck = true
		end
		local worldMapID = self.worldMap.mapID
		if worldMapID == 2600 or worldMapID == 2601 or worldMapID == 16365 then
			skipContinentCheck = true
		end
		if skipContinentCheck or (self.worldMap.continent == self.playerContinent) then
			local taxiX, taxiY = taxiNodeData.position:GetXY()
			local worldTaxiX = self.taxiMap.left - taxiX * self.taxiMap.width
			local worldTaxiY = self.taxiMap.top - taxiY * self.taxiMap.height

			local mapTaxiX = (self.worldMap.left - worldTaxiX) / self.worldMap.width
			local mapTaxiY = (self.worldMap.top - worldTaxiY) / self.worldMap.height

			local drawPin = false
			local taxiNodes = GetCachedTaxiNodes(worldMapID)
			for _, landmark in pairs(taxiNodes) do
				if tonumber(landmark.nodeID) == tonumber(taxiNodeData.nodeID) then
					if taxiNodeData.position.SetXY then
						taxiNodeData.position:SetXY(landmark.position.x, landmark.position.y)
					else
						taxiNodeData.position.x = landmark.position.x
						taxiNodeData.position.y = landmark.position.y
					end
					drawPin = true
					break
				end
			end
			if not drawPin then
				if taxiNodeData.position.SetXY then
					taxiNodeData.position:SetXY(mapTaxiX, mapTaxiY)
				else
					taxiNodeData.position.x = mapTaxiX
					taxiNodeData.position.y = mapTaxiY
				end
				drawPin = true
			end

			if drawPin then
				local playAnim = taxiNodeData.state ~= Enum.FlightPathState.Unreachable;
				local pin = self:GetMap():AcquirePin("WorldFlightPinTemplate", playAnim);

				_G['TaxiButton' .. taxiNodeData.slotIndex] = pin
				pin:SetID(taxiNodeData.slotIndex)

				local arrow = GetArrow(pin)
				if taxiNodeData.textureKit == 'FlightMaster_ProgenitorObelisk' then
					arrow:Hide()
				elseif self.worldMap.mapInfo and self.worldMap.mapInfo.mapType and self.worldMap.mapInfo.mapType > 2 and taxiNodeData.state == Enum.FlightPathState.Reachable then
					ResetAnimation(arrow.group)
					arrow:Show()
				else
					arrow:Hide()
				end

				self.slotIndexToPin[taxiNodeData.slotIndex] = pin;

				pin:SetPosition(taxiNodeData.position:GetXY());
				pin.taxiNodeData = taxiNodeData;
				pin.textureKit = taxiNodeData.textureKit;
				pin.isMapLayerTransition = taxiNodeData.isMapLayerTransition;
				pin.owner = self;
				pin.linkedPins = {};
				pin:SetFlightPathStyle(taxiNodeData.state);

				pin:UpdatePinSize(taxiNodeData.state);

				pin:UseFrameLevelType("PIN_FRAME_LEVEL_TOPMOST")

				local initialScaleFactor = IconScale * (E ^ (-0.00000619843198095 * self.worldMap.width))
				pin:SetScalingLimits(1.25, initialScaleFactor, initialScaleFactor * 1.25)

				pin:SetShown(taxiNodeData.state ~= Enum.FlightPathState.Unreachable or taxiNodeData.isMapLayerTransition);

				for poiPin in self:GetMap():EnumeratePinsByTemplate("WorldFlightPinTemplate") do
					if poiPin.name == taxiNodeData.name and playAnim then
						poiPin:Hide()
					else
						poiPin:ClearNudgeSettings()
						poiPin:ApplyCurrentPosition()
					end
				end
			end
		end
	end
end

function WorldFlightMapProvider:RemoveAllData()
	self:GetMap():RemoveAllPinsByTemplate("WorldFlightPinTemplate")
	self:GetMap():ResetTitleAndPortraitIcon()

	if self.linePool then
		self.linePool:ReleaseAll()
	end

	if self.slotIndexToPin then
		for slotIndex in pairs(self.slotIndexToPin) do
			_G['TaxiButton' .. slotIndex] = nil
		end
		wipe(self.slotIndexToPin)
	end

	wipe(TaxiNodeCache)
end

function WorldFlightMapProvider:HighlightRouteToPin(pin)
	if self.playerContinent == 905 then return end 

	if not self.linePool then
		self.linePool = CreateLinePool(pin, 'BACKGROUND', -2)
	end

	local taxiSlotIndex = pin.taxiNodeData.slotIndex
	for routeIndex = 1, GetNumRoutes(taxiSlotIndex) do
		local sourceIndex = TaxiGetNodeSlot(taxiSlotIndex, routeIndex, true)
		local destIndex = TaxiGetNodeSlot(taxiSlotIndex, routeIndex, false)

		local startPin = self.slotIndexToPin[sourceIndex]
		local destPin = self.slotIndexToPin[destIndex]

		if startPin and destPin then
			local Line = self.linePool:Acquire()
			Line:SetAtlas('_UI-Taxi-Line-horizontal')
			Line:SetThickness(32)
			Line:SetStartPoint('CENTER', startPin)
			Line:SetEndPoint('CENTER', destPin)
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

	for _, p in next, self.slotIndexToPin do
		p:SetShown(p.taxiNodeData.state ~= Enum.FlightPathState.Unreachable)
	end
end

function WorldFlightMapProvider:ShowBackgroundRoutesFromCurrent()
end

function WorldFlightMapProvider:OnHide()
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

function WorldMapFrame:ResetTitleAndPortraitIcon()
end

function WorldMapFrame:UpdateTitleAndPortraitIcon()
end

WorldMapFrame:AddDataProvider(WorldFlightMapProvider)

WorldFlightPinMixin = CreateFromMixins(FlightMap_FlightPointPinMixin)
WorldFlightPinMixin.SetPassThroughButtons = function() end

local cleanupFrame = CreateFrame('Frame')
cleanupFrame:RegisterEvent('PLAYER_LOGOUT')
cleanupFrame:SetScript('OnEvent', function()
	wipe(MapSizeCache)
	wipe(TaxiNodeCache)
	wipe(PinArrows)
end)
