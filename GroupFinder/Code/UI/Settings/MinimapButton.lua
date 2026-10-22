local _, GF = ...

GF.MinimapButton = {}
local MM = GF.MinimapButton
local BROKER_NAME = "GroupFinderLauncher"
local btn
local ldbIcon
local initCustomButton
local configureLibDBIconButton
local scheduleLibDBIconRefresh
local watchOptionalLibraries
local syncEllesmereVisuals
local watchButtonParent
local ICON_TEX = GF.MINIMAP_ICON_TEXTURE or GF.ADDON_LOGO_TEXTURE
local STYLE = GF.MINIMAP_BUTTON_STYLE
local EDGE_PAD = 5
local STANDALONE_LEVEL_GAP = 2

local queuedLoginTasks = {}
local loginTaskFrame

local function isEllesmereManaged(button)
	local core = _G.EllesmereUI
	local modules = type(core) == "table" and core._ModuleNS
	local db = _G._EMM_DB
	local profile = type(db) == "table" and db.profile
	local minimap = type(profile) == "table" and profile.minimap
	local buttons = _G._EBS_CachedAddonButtons
	if type(modules) ~= "table" or not modules.EllesmereUIMinimap
		or type(minimap) ~= "table" or not minimap.enabled
		or type(buttons) ~= "table"
	then
		return false
	end
	-- Membership, not installation, is the ownership signal. The EUI row
	-- keeps buttons parented to Minimap, so the parent alone is insufficient.
	for _, managed in ipairs(buttons) do
		if managed == button then
			return true
		end
	end
	return false
end

local function getLauncherState()
	return GF.LauncherStateService
end

local function runWhenPlayerIsReady(task)
	if type(task) ~= "function" then
		return
	end
	if type(IsLoggedIn) == "function" and IsLoggedIn() then
		task()
		return
	end
	queuedLoginTasks[#queuedLoginTasks + 1] = task
	if loginTaskFrame then
		return
	end
	loginTaskFrame = CreateFrame("Frame")
	loginTaskFrame:SetScript("OnEvent", function(coordinator)
		coordinator:SetScript("OnEvent", nil)
		coordinator:UnregisterAllEvents()
		loginTaskFrame = nil
		local pendingTasks = queuedLoginTasks
		queuedLoginTasks = {}
		for index = 1, #pendingTasks do
			pendingTasks[index]()
		end
	end)
	loginTaskFrame:RegisterEvent("PLAYER_LOGIN")
end

local function applyIconVisual(button, pressed)
	if not (button and button.icon) then return end
	if syncEllesmereVisuals and syncEllesmereVisuals(button) then return end
	if button:GetParent() ~= Minimap then return end
	local size = pressed and STYLE.pressedIconSize or STYLE.iconSize
	local tint = pressed and STYLE.pressedTint or 1
	button.icon:SetSize(size, size)
	button.icon:ClearAllPoints()
	button.icon:SetPoint("CENTER", button, "CENTER", 0, 0)
	button.icon:SetTexCoord(0, 1, 0, 1)
	button.icon:SetVertexColor(tint, tint, tint, 1)
end

local function restoreIcon()
	applyIconVisual(btn, false)
end

local function pressIcon()
	applyIconVisual(btn, true)
end

local function installRingHover(button, highlight)
	local motion = { value = 0, target = 0 }
	local driver = CreateFrame("Frame", nil, button)
	motion.driver = driver
	driver:Hide()
	button._gfMinimapHover = motion
	function motion:Set(value, immediate)
		if button:GetParent() ~= Minimap or isEllesmereManaged(button)
			or button._gfMinimapDragging or not button:IsShown()
			or (button.IsEnabled and not button:IsEnabled())
		then value, immediate = 0, true end
		if immediate then
			self.value, self.target = value, value
			driver:SetScript("OnUpdate", nil)
			driver:Hide()
		elseif value ~= self.target then
			self.from, self.target, self.elapsed = self.value, value, 0
			self.duration = STYLE.hoverDuration * math.abs(value - self.value)
			if self.duration > 0 then
				driver:SetScript("OnUpdate", function(_, elapsed)
					self.elapsed = self.elapsed + math.max(0, elapsed)
					local p = math.min(1, self.elapsed / self.duration)
					self.value = self.from + (self.target - self.from) * p * p * (3 - 2 * p)
					highlight:SetAlpha(self.value)
					if p == 1 then driver:SetScript("OnUpdate", nil); driver:Hide() end
				end)
				driver:Show()
			else
				driver:SetScript("OnUpdate", nil)
				driver:Hide()
			end
		end
		highlight:SetAlpha(self.value)
	end
	motion:Set(0, true)
	button:HookScript("OnEnter", function() motion:Set(1) end)
	button:HookScript("OnLeave", function() motion:Set(0) end)
	for _, event in ipairs({ "OnHide", "OnDisable" }) do
		button:HookScript(event, function()
			button._gfMinimapDragging = nil
			motion:Set(0, true)
		end)
	end
	button:HookScript("OnDragStart", function()
		button._gfMinimapDragging = true
		motion:Set(0, true)
	end)
	button:HookScript("OnDragStop", function() button._gfMinimapDragging = nil end)
end

local function styleButton(button)
	if not (button and button.icon) then return end
	if isEllesmereManaged(button) then
		syncEllesmereVisuals(button)
		return
	end
	if not button._gfNativeMinimapVisual then
		local icon = button.icon
		local points = {}
		for index = 1, icon:GetNumPoints() do
			points[index] = { icon:GetPoint(index) }
		end
		local native = {
			width = button:GetWidth(), height = button:GetHeight(),
			iconWidth = icon:GetWidth(), iconHeight = icon:GetHeight(),
			iconPoints = points, iconCoords = { icon:GetTexCoord() },
			iconColor = { icon:GetVertexColor() }, decorations = {},
			highlight = button:GetHighlightTexture(),
		}
		if native.highlight then
			native.highlightShown = native.highlight:IsShown()
			native.highlightAlpha = native.highlight:GetAlpha()
		end
		for _, region in ipairs({ button:GetRegions() }) do
			local texture = region.GetTexture and region:GetTexture()
			if texture == 136430 or texture == 136467
				or texture == "Interface\\Minimap\\MiniMap-TrackingBorder"
				or texture == "Interface\\Minimap\\UI-Minimap-Background"
			then
				native.decorations[#native.decorations + 1] = {
					region = region, shown = region:IsShown(), alpha = region:GetAlpha(),
				}
			end
		end
		button._gfNativeMinimapVisual = native
	end
	-- Only remove the two known LibDBIcon decorations, never collector artwork.
	for _, region in ipairs({ button:GetRegions() }) do
		local texture = region.GetTexture and region:GetTexture()
		if texture == 136430 or texture == 136467
			or texture == "Interface\\Minimap\\MiniMap-TrackingBorder"
			or texture == "Interface\\Minimap\\UI-Minimap-Background"
		then
			region:Hide()
		end
	end
	if not button._gfMinimapRing then
		local ring = button:CreateTexture(nil, "OVERLAY")
		ring:SetTexture(STYLE.ringTexture)
		ring:SetSize(STYLE.ringWidth, STYLE.ringHeight)
		ring:SetPoint("CENTER", button, "CENTER", 0, 0)
		button._gfMinimapRing = ring
		local highlight = button:CreateTexture(nil, "OVERLAY", nil, 1)
		highlight:SetTexture(STYLE.ringTexture)
		highlight:SetAllPoints(ring)
		highlight:SetVertexColor(unpack(STYLE.highlightColor))
		highlight:SetBlendMode("ADD")
		button._gfMinimapHighlight = highlight
		installRingHover(button, highlight)
	end
	local nativeHighlight = button._gfNativeMinimapVisual.highlight
	if nativeHighlight then nativeHighlight:Hide(); nativeHighlight:SetAlpha(0) end
	button._gfMinimapRing:Show()
	button._gfMinimapHighlight:Show()
	applyIconVisual(button, false)
end

syncEllesmereVisuals = function(button)
	local managed = isEllesmereManaged(button)
	if managed and not button._gfEllesmereVisuals then
		button._gfEllesmereVisuals = true
		if button._gfMinimapHover then button._gfMinimapHover:Set(0, true) end
		if button._gfMinimapRing then button._gfMinimapRing:Hide() end
		if button._gfMinimapHighlight then button._gfMinimapHighlight:Hide() end
		local native = button._gfNativeMinimapVisual
		if native then
			-- Restore once, BEFORE EUI's SetParent caller snapshots/skins the
			-- button. Later calls leave EUI's live geometry and artwork alone.
			button:SetSize(native.width, native.height)
			local icon = button.icon
			icon:SetSize(native.iconWidth, native.iconHeight)
			icon:ClearAllPoints()
			for _, point in ipairs(native.iconPoints) do icon:SetPoint(unpack(point)) end
			icon:SetTexCoord(unpack(native.iconCoords))
			icon:SetVertexColor(unpack(native.iconColor))
			for _, decoration in ipairs(native.decorations) do
				decoration.region:SetAlpha(decoration.alpha)
				if decoration.shown then decoration.region:Show() else decoration.region:Hide() end
			end
			if native.highlight then
				native.highlight:SetAlpha(native.highlightAlpha)
				if native.highlightShown then native.highlight:Show() else native.highlight:Hide() end
				button:SetHighlightTexture(native.highlight, "ADD")
			end
		end
	elseif not managed and button._gfEllesmereVisuals
		and button:GetParent() == Minimap
	then
		button._gfEllesmereVisuals = nil
		button:SetSize(STYLE.buttonSize, STYLE.buttonSize)
		styleButton(button)
	end
	return managed
end

watchButtonParent = function(button)
	if button._gfMinimapParentHook then return end
	button._gfMinimapParentHook = true
	local previousParent = button:GetParent()
	-- Only our button is observed. EUI lays out both its row and flyout with
	-- SetParent, including row refreshes that keep the same parent.
	hooksecurefunc(button, "SetParent", function(owner)
		local parent = owner:GetParent()
		local returned = previousParent ~= Minimap and parent == Minimap
		previousParent = parent
		syncEllesmereVisuals(owner)
		if owner:GetParent() ~= Minimap and owner._gfMinimapHover then
			owner._gfMinimapHover:Set(0, true)
		end
		if owner == btn and (owner:GetParent() ~= Minimap or isEllesmereManaged(owner)) then
			owner:SetScript("OnUpdate", nil)
			owner._angle, owner._gfMinimapDragging = nil, nil
		end
		if returned and not isEllesmereManaged(owner) then
			owner:SetSize(STYLE.buttonSize, STYLE.buttonSize)
			styleButton(owner)
		end
	end)
end

local function formatTooltipAction(label, action)
	local L = GF.L or {}
	local fmt = L.MINIMAP_ACTION_FMT or "%s: %s"
	return string.format(fmt, label or "", "|cffffffff" .. (action or "") .. "|r")
end

local function isMainFrameShown()
	local controller = GF.MainFrame
	if controller and controller.IsUserVisible then
		return controller:IsUserVisible()
	end
	local frame = controller and controller.frame
	return frame and frame:IsShown() or false
end

local function isMinimapButtonEnabled()
	local state = getLauncherState()
	return state and state:IsMinimapVisible() or false
end

function GF.HandleMinimapClick(mouseButton)
	local lifecycle = GF.RuntimeLifecycle
	if lifecycle and not lifecycle:RequestAccess() then return end
	local state = getLauncherState()
	if not state then
		return
	end
	state:HandleClick(state.SURFACE_MINIMAP, mouseButton, {
		mainController = GF.MainFrame,
		mainFrameAvailable = GF.MainFrame ~= nil,
		mainVisible = isMainFrameShown(),
		currentTab = GF.TabBar and GF.TabBar.GetCurrent
			and GF.TabBar:GetCurrent() or nil,
	})
end

function GF.HandleLauncherClick(mouseButton)
	GF.HandleMinimapClick(mouseButton)
end

local function getIconDB()
	local state = getLauncherState()
	return state and state:GetMinimapIconDB() or nil
end

local function syncIconDBHide()
	local iconDB = getIconDB()
	if iconDB then
		iconDB.hide = not isMinimapButtonEnabled()
	end
	return iconDB
end

local function showLauncherTooltip(owner)
	local tooltip = GameTooltip
	local L = GF.L or {}
	local color = GF.NAV_NORMAL_TEXT_COLOR
	-- Keep the shared tooltip's existing skin and font parameters in control.
	tooltip:SetOwner(owner, "ANCHOR_LEFT")
	tooltip:ClearLines()
	tooltip:SetText(L.ADDON_NAME or "GroupFinder", color[1], color[2], color[3], 1, false)
	tooltip:AddLine(formatTooltipAction(
		L.MINIMAP_LEFT_CLICK or "Left-click", L.MINIMAP_TIP or ""),
		color[1], color[2], color[3], false)
	tooltip:AddLine(formatTooltipAction(
		L.MINIMAP_RIGHT_CLICK or "Right-click",
		L.MINIMAP_CREATE or "Open Create Listing"), color[1], color[2], color[3], false)
	tooltip:Show()
end

local function hideLauncherTooltip(owner)
	if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

local function createLauncherBroker(dataBroker)
	if type(dataBroker) ~= "table"
		or type(dataBroker.NewDataObject) ~= "function"
	then
		return nil
	end
	local L = GF.L or {}
	local ok, launcher = pcall(dataBroker.NewDataObject, dataBroker, BROKER_NAME, {
		type = "launcher",
		label = BROKER_NAME,
		text = L.ADDON_NAME or "GroupFinder",
		icon = ICON_TEX,
		OnClick = function(_, mouseButton)
			GF.HandleMinimapClick(mouseButton)
		end,
		-- LibDBIcon prioritizes OnTooltipShow and supplies its private tooltip.
		OnEnter = showLauncherTooltip,
		OnLeave = hideLauncherTooltip,
	})
	return ok and launcher or nil
end

local function tryInitLibDBIcon()
	if ldbIcon then
		return true
	end
	local resolver = GF.GetOptionalLibrary
	if type(resolver) ~= "function" then
		return false
	end
	local LDB = resolver("LibDataBroker-1.1")
	local LDBI = resolver("LibDBIcon-1.0")
	if type(LDB) ~= "table"
		or type(LDBI) ~= "table"
		or type(LDBI.IsRegistered) ~= "function"
		or type(LDBI.Register) ~= "function"
	then
		return false
	end
	local ok, registered = pcall(LDBI.IsRegistered, LDBI, BROKER_NAME)
	if not ok then
		return false
	end
	local iconDB = syncIconDBHide()
	if not iconDB then
		return false
	end
	if not registered then
		local launcher = createLauncherBroker(LDB)
		if launcher == nil then
			return false
		end
		ok = pcall(LDBI.Register, LDBI, BROKER_NAME, launcher, iconDB)
		if not ok then
			return false
		end
	end
	ldbIcon = LDBI
	if scheduleLibDBIconRefresh then
		scheduleLibDBIconRefresh()
	end
	return true
end

function MM:UsesLibDBIcon()
	return ldbIcon ~= nil
end

local function halfExtents()
	local fallback = 80
	local canMeasure = Minimap and type(Minimap.GetWidth) == "function"
	if not canMeasure then
		return fallback, fallback
	end
	local halfWidth = (tonumber(Minimap:GetWidth()) or 0) * 0.5
	local halfHeight = (tonumber(Minimap:GetHeight()) or 0) * 0.5
	halfWidth = halfWidth > 0 and halfWidth or fallback
	halfHeight = halfHeight > 0 and halfHeight or halfWidth
	return halfWidth, halfHeight
end

local function isStandaloneMinimapButton(button)
	return button
		and Minimap
		and type(button.GetParent) == "function"
		and button:GetParent() == Minimap
		and not isEllesmereManaged(button)
end

local function applyStandaloneFrameLayer(button)
	if not isStandaloneMinimapButton(button) then
		return
	end
	local layerSource = _G.MinimapBackdrop
	if not layerSource
		or type(layerSource.GetParent) ~= "function"
		or layerSource:GetParent() ~= Minimap
	then
		layerSource = Minimap
	end
	if type(button.SetFrameStrata) == "function"
		and type(layerSource.GetFrameStrata) == "function"
	then
		button:SetFrameStrata(layerSource:GetFrameStrata())
	end
	if type(button.SetFrameLevel) == "function"
		and type(layerSource.GetFrameLevel) == "function"
	then
		button:SetFrameLevel(
			(tonumber(layerSource:GetFrameLevel()) or 0)
				+ STANDALONE_LEVEL_GAP)
	end
end

local function applyLibDBIcon()
	if not ldbIcon then
		return
	end
	syncIconDBHide()
	local methodName = isMinimapButtonEnabled() and "Show" or "Hide"
	local setShown = ldbIcon[methodName]
	local button = ldbIcon.GetMinimapButton and ldbIcon:GetMinimapButton(BROKER_NAME)
	if button and syncEllesmereVisuals(button) then
		-- LibDBIcon:Show also repositions; EUI owns positioning and the
		-- grouped button's visibility. Its Show/Hide hooks track our intent.
		if isMinimapButtonEnabled() then button:Show() else button:Hide() end
	elseif setShown then
		setShown(ldbIcon, BROKER_NAME)
	end
	if btn then
		btn:Hide()
	end
	if configureLibDBIconButton then
		configureLibDBIconButton()
	end
end

local function useSquareOrbit()
	local state = getLauncherState()
	return state and state:UsesSquareMinimapOrbit() or false
end

local function directionForDegrees(angleDeg)
	local radians = math.rad(angleDeg)
	return math.cos(radians), math.sin(radians)
end

local function offsetCircle(angleDeg, halfWidth)
	local dx, dy = directionForDegrees(angleDeg)
	local radius = halfWidth + EDGE_PAD
	return dx * radius, dy * radius
end

local function offsetSquare(angleDeg, halfWidth, halfHeight)
	local dx, dy = directionForDegrees(angleDeg)
	local absX, absY = math.abs(dx), math.abs(dy)
	local extentX = halfWidth + EDGE_PAD
	local extentY = halfHeight + EDGE_PAD
	local epsilon = 1e-6
	local radius
	if absX < epsilon then
		radius = extentY
	elseif absY < epsilon then
		radius = extentX
	else
		local hitsVerticalEdge = absX / extentX >= absY / extentY
		radius = hitsVerticalEdge and extentX / absX or extentY / absY
	end
	return dx * radius, dy * radius
end

local function placeButton(button, angleDeg)
	if not isStandaloneMinimapButton(button) then
		return false
	end
	local state = getLauncherState()
	local angle = angleDeg or state and state:GetMinimapAngle() or 225
	local halfWidth, halfHeight = halfExtents()
	local calculateOffset = useSquareOrbit() and offsetSquare or offsetCircle
	local x, y = calculateOffset(angle, halfWidth, halfHeight)
	button:ClearAllPoints()
	button:SetPoint("CENTER", Minimap, "CENTER", x, y)
	return true
end

local function place(angleDeg)
	placeButton(btn, angleDeg)
end

local function applyLibDBIconSquareOrbit(button)
	if button._gfApplyingSquareOrbit
		or not isStandaloneMinimapButton(button)
		or not useSquareOrbit()
	then
		return
	end
	-- LibDBIcon owns this angle, including updates made during its native drag.
	local angle = tonumber(button.db and button.db.minimapPos or button.minimapPos) or 225
	if angle ~= angle or angle == math.huge or angle == -math.huge then
		angle = 225
	end
	button._gfApplyingSquareOrbit = true
	placeButton(button, angle)
	button._gfApplyingSquareOrbit = nil
end

configureLibDBIconButton = function()
	if not ldbIcon or type(ldbIcon.GetMinimapButton) ~= "function" then
		return
	end
	local button = ldbIcon:GetMinimapButton(BROKER_NAME)
	if not button then return end
	if not button._gfMinimapTooltipHooks then
		button._gfMinimapTooltipHooks = true
		for _, event in ipairs({ "OnHide", "OnDragStart" }) do
			button:HookScript(event, hideLauncherTooltip)
		end
	end
	watchButtonParent(button)
	syncEllesmereVisuals(button)
	if not isStandaloneMinimapButton(button) then
		return
	end
	applyStandaloneFrameLayer(button)
	styleButton(button)
	if not button._gfMinimapOrbitHook then
		button._gfMinimapOrbitHook = true
		-- Correct only our button after native drag/login/refresh positioning.
		-- No global shape override, replacement drag script, or idle OnUpdate.
		hooksecurefunc(button, "SetPoint", applyLibDBIconSquareOrbit)
	end
	applyLibDBIconSquareOrbit(button)
	if not button._gfMinimapVisualHooks then
		button._gfMinimapVisualHooks = true
		-- Run after the library's UV zoom; leave its clicks and drag handling intact.
		local function restore(owner)
			if isStandaloneMinimapButton(owner) then
				applyIconVisual(owner, false)
			end
		end
		button:HookScript("OnMouseDown", function(owner)
			if isStandaloneMinimapButton(owner) then
				applyIconVisual(owner, true)
			end
		end)
		for _, event in ipairs({ "OnMouseUp", "OnLeave", "OnHide", "OnDragStart", "OnDragStop" }) do
			button:HookScript(event, restore)
		end
	end
end

scheduleLibDBIconRefresh = function()
	if MM._libDBIconLoginRefreshPending then
		return
	end
	MM._libDBIconLoginRefreshPending = true
	local function refreshAfterLogin()
		local function refresh()
			MM._libDBIconLoginRefreshPending = nil
			if configureLibDBIconButton then
				configureLibDBIconButton()
			end
		end
		local after = C_Timer and C_Timer.After
		if type(after) == "function" then
			after(0, refresh)
		else
			refresh()
		end
	end
	runWhenPlayerIsReady(refreshAfterLogin)
end

local function applyCustomButton()
	if not btn then
		return
	end
	if isMinimapButtonEnabled() then
		btn:Show()
		restoreIcon()
		place()
	else
		btn:Hide()
	end
end

watchOptionalLibraries = function()
	if MM._optionalLibraryWatcher or ldbIcon then
		return
	end
	local watcher = CreateFrame("Frame")
	MM._optionalLibraryWatcher = watcher
	watcher:RegisterEvent("ADDON_LOADED")
	watcher:SetScript("OnEvent", function(self)
		if tryInitLibDBIcon() then
			self:UnregisterEvent("ADDON_LOADED")
			MM:Apply()
		end
	end)
end

function MM:Apply()
	if ldbIcon then
		applyLibDBIcon()
		return
	end
	if tryInitLibDBIcon() then
		applyLibDBIcon()
		return
	end
	if not btn and initCustomButton then
		initCustomButton()
	end
	applyCustomButton()
end

local function updateDragAngle(button)
	if not isStandaloneMinimapButton(button) then
		button:SetScript("OnUpdate", nil)
		return
	end
	local minimapX, minimapY = Minimap:GetCenter()
	local cursorX, cursorY = GetCursorPosition()
	local scale = Minimap:GetEffectiveScale()
	if not minimapX or not minimapY or not cursorX or not cursorY or not scale or scale <= 0 then return end
	cursorX, cursorY = cursorX / scale, cursorY / scale
	button._angle = math.deg(math.atan2(
		cursorY - minimapY, cursorX - minimapX))
	place(button._angle)
end

local function beginCustomButtonDrag(button)
	if not isStandaloneMinimapButton(button) then return end
	restoreIcon()
	hideLauncherTooltip(button)
	button:SetScript("OnUpdate", updateDragAngle)
end

local function finishCustomButtonDrag(button)
	button:SetScript("OnUpdate", nil)
	restoreIcon()
	local angle = button._angle
	if angle ~= nil then
		local state = getLauncherState()
		if state then
			state:SetMinimapAngle(angle, "custom-minimap-drag")
		end
		button._angle = nil
	end
end

local function hideCustomButtonTooltip(owner)
	restoreIcon()
	hideLauncherTooltip(owner)
end

local function placeAfterLogin()
	local after = C_Timer and C_Timer.After
	local function refresh()
		applyStandaloneFrameLayer(btn)
		place()
	end
	if type(after) == "function" then
		after(0, refresh)
	else
		refresh()
	end
end

local function createCustomMinimapButton()
	local button = CreateFrame("Button", "GroupFinderAddonMinimapButton", Minimap)
	button:SetSize(STYLE.buttonSize, STYLE.buttonSize)
	applyStandaloneFrameLayer(button)

	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(ICON_TEX)
	button.icon = icon
	-- Standard decorations give EUI the same skin input as a LibDBIcon
	-- button. They remain hidden under GroupFinder's standalone artwork.
	icon:SetSize(18, 18)
	icon:SetPoint("CENTER", button, "CENTER", 0, 0)
	icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
	local border = button:CreateTexture(nil, "OVERLAY")
	border:SetTexture(136430)
	border:SetSize(50, 50)
	border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
	local background = button:CreateTexture(nil, "BACKGROUND")
	background:SetTexture(136467)
	background:SetSize(24, 24)
	background:SetPoint("CENTER", button, "CENTER", 0, 0)
	local highlight = button:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetTexture(136477)
	highlight:SetAllPoints(button)
	button:SetHighlightTexture(highlight, "ADD")
	styleButton(button)
	watchButtonParent(button)
	return button
end

initCustomButton = function()
	if btn or not Minimap then
		return
	end

	btn = createCustomMinimapButton()

	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")

	btn:SetScript("OnMouseDown", pressIcon)
	btn:SetScript("OnMouseUp", restoreIcon)
	btn:SetScript("OnHide", function(owner)
		finishCustomButtonDrag(owner)
		hideCustomButtonTooltip(owner)
	end)
	btn:SetScript("OnDragStart", beginCustomButtonDrag)
	btn:SetScript("OnDragStop", finishCustomButtonDrag)
	btn:SetScript("OnClick", function(_, button)
		GF.HandleMinimapClick(button)
	end)
	btn:SetScript("OnEnter", showLauncherTooltip)
	btn:SetScript("OnLeave", hideCustomButtonTooltip)

	if GF.ApplyFrameStrata then
		GF.ApplyFrameStrata()
	end
	applyCustomButton()

	-- NDui/ElvUI 等在 PLAYER_LOGIN 才改 Minimap 尺寸；ADDON_LOADED 首帧 halfExtents 会偏大导致 /reload 偏移
	runWhenPlayerIsReady(placeAfterLogin)
end

local function bindLauncherState()
	if MM._launcherStateListener then
		return
	end
	local state = getLauncherState()
	if not (state and type(state.AddListener) == "function") then
		return
	end
	local function onLauncherStateChanged(_, _, surface)
		if surface == nil or surface == state.SURFACE_MINIMAP then
			MM:Apply()
		end
	end
	MM._launcherStateListener = state:AddListener(onLauncherStateChanged)
end

function MM:Init()
	if MM._initStarted or not Minimap then
		return
	end
	MM._initStarted = true
	bindLauncherState()

	if tryInitLibDBIcon() then
		MM:Apply()
		return
	end
	watchOptionalLibraries()

	local function initAfterLogin()
		if tryInitLibDBIcon() then
			MM:Apply()
		else
			initCustomButton()
		end
	end

	runWhenPlayerIsReady(initAfterLogin)
end

function MM:GetButtonFrame()
	if ldbIcon then
		return ldbIcon:GetMinimapButton(BROKER_NAME)
	end
	return btn
end
