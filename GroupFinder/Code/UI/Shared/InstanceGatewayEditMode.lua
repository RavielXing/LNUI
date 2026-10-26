local _, GF = ...

-- Participate in Blizzard's editing session without registering an invented
-- EditModeSystem or writing to its secure system/layout collections.
GF.InstanceGatewayEditMode = GF.InstanceGatewayEditMode or {}
local EditMode = GF.InstanceGatewayEditMode

local function inCombat()
	return InCombatLockdown and InCombatLockdown() == true
end

-- A geometry-only adapter lets Blizzard choose its normal grid/edge/corner
-- candidates without registering our frame in either of its secure collections.
local SnapGeometry = {}

function SnapGeometry:GetScaledSelectionCenter()
	local x, y = self.frame:GetCenter()
	local scale = self.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
	return x * scale, y * scale
end

function SnapGeometry:GetScaledSelectionSides()
	local x, y = self:GetScaledSelectionCenter()
	local scale = self.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local halfWidth, halfHeight = self.frame:GetWidth() * scale / 2, self.frame:GetHeight() * scale / 2
	return x - halfWidth, x + halfWidth, y - halfHeight, y + halfHeight
end

function SnapGeometry:GetFrameMagneticEligibility(candidate)
	if candidate == self.frame or not candidate.IsVisible or not candidate:IsVisible()
		or not candidate.HasValidSelectionRect or not candidate:HasValidSelectionRect()
		or not candidate.GetScaledSelectionSides or not candidate.IsToTheLeftOfFrame
		or not candidate.IsAboveFrame
	then
		return false, false
	end
	local left, right, bottom, top = self:GetScaledSelectionSides()
	local otherLeft, otherRight, otherBottom, otherTop = candidate:GetScaledSelectionSides()
	return top >= otherBottom and bottom <= otherTop and (right < otherLeft or left > otherRight),
		right >= otherLeft and left <= otherRight and (top < otherBottom or bottom > otherTop)
end

-- Coordinates returned by magnetism are in UIParent units. Resolve them to an
-- absolute position, so snapping never anchors us to a protected Blizzard frame.
local function pointCoordinates(geometry, point)
	local left, right, bottom, top = geometry:GetScaledSelectionSides()
	local x, y = (left + right) / 2, (bottom + top) / 2
	if point:find("LEFT", 1, true) then x = left
	elseif point:find("RIGHT", 1, true) then x = right end
	if point:find("TOP", 1, true) then y = top
	elseif point:find("BOTTOM", 1, true) then y = bottom end
	return x, y
end

function EditMode:GetSnapCandidates()
	local manager, magnetism = EditModeManagerFrame, EditModeMagnetismManager
	local frame = GF.InstanceGatewayOverlay and GF.InstanceGatewayOverlay.frame
	if self.standalone or not self.dragging or not self.editing or inCombat() or not frame
		or not manager or not manager:IsShown() or not manager:IsEditModeActive()
		or not manager.IsSnapEnabled or not manager:IsSnapEnabled()
		or not magnetism or not magnetism.GetMagneticFrameInfos
		or not magnetism.UpdateTopLevelParentPoints or not UIParent.GetRect
		or not frame:GetCenter() or not UIParent:GetRect()
	then
		return
	end
	self._snapGeometry = self._snapGeometry or setmetatable({}, { __index = SnapGeometry })
	self._snapGeometry.frame = frame
	-- Keep root bounds fresh without writing any fields on Blizzard's manager.
	if not self._magnetism or self._magnetismSource ~= magnetism then
		self._magnetism = setmetatable({}, { __index = magnetism })
		self._magnetismSource = magnetism
	end
	-- Our selection does not deselect Blizzard's active system. That stationary
	-- system is absent from magneticFrames but must still be a usable target.
	local frames = self._magnetism.magneticFrames
	if not rawget(self._magnetism, "magneticFrames") then
		frames = {}
		self._magnetism.magneticFrames = frames
	end
	for candidate in pairs(frames) do frames[candidate] = nil end
	for candidate in pairs(magnetism.magneticFrames or {}) do frames[candidate] = true end
	for _, candidate in ipairs(manager.registeredSystemFrames or {}) do
		if candidate.isSelected and not candidate.isDragging then frames[candidate] = true end
	end
	self._magnetism:UpdateTopLevelParentPoints()
	local ok, candidates = pcall(self._magnetism.GetMagneticFrameInfos, self._magnetism, self._snapGeometry)
	if ok then return candidates end
end

function EditMode:ClearSnapPreview()
	if self._snapLinePool then self._snapLinePool:ReleaseAll() end
end

function EditMode:RefreshSnapPreview()
	self:ClearSnapPreview()
	local candidates = self:GetSnapCandidates()
	if not candidates or not EditModeUtil or not EditModeUtil.CreateLinePool
		or not SetupLineThickness or not self.selection then return end
	if not self._snapLinePool then
		self._snapLinePool = EditModeUtil.CreateLinePool(self.selection, "MagnetismPreviewLineTemplate")
	end
	local rootX, rootY = UIParent:GetCenter()
	for _, info in ipairs(candidates) do
		local target = info.frame == UIParent and self._rootGeometry or info.frame
		local x, y = pointCoordinates(target, info.relativePoint)
		local offset = info.offset or 0
		if info.isCornerSnap or info.isHorizontal then
			local line = self._snapLinePool:Acquire()
			line:SetStartPoint("TOP", UIParent, x + offset - rootX, 0)
			line:SetEndPoint("BOTTOM", UIParent, x + offset - rootX, 0)
			SetupLineThickness(line, 1.5)
			line:Show()
		end
		if info.isCornerSnap or not info.isHorizontal then
			local line = self._snapLinePool:Acquire()
			line:SetStartPoint("LEFT", UIParent, 0, y + offset - rootY)
			line:SetEndPoint("RIGHT", UIParent, 0, y + offset - rootY)
			SetupLineThickness(line, 1.5)
			line:Show()
		end
	end
end

function EditMode:ApplySnap(candidates)
	if not candidates then return end
	local geometry = self._snapGeometry
	local centerX, centerY = geometry:GetScaledSelectionCenter()
	local deltaX, deltaY = 0, 0
	for _, info in ipairs(candidates) do
		local target = info.frame == UIParent and self._rootGeometry or info.frame
		local fromX, fromY = pointCoordinates(geometry, info.point)
		local toX, toY = pointCoordinates(target, info.relativePoint)
		local offset = info.offset or 0
		if info.isCornerSnap or info.isHorizontal then deltaX = toX + offset - fromX end
		if info.isCornerSnap or not info.isHorizontal then deltaY = toY + offset - fromY end
	end
	local rootX, rootY = UIParent:GetCenter()
	local frame = geometry.frame
	local scale = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER",
		(centerX + deltaX - rootX) * scale, (centerY + deltaY - rootY) * scale)
end

function EditMode:CanOpen()
	return not inCombat() and GF.InstanceGatewayOverlay ~= nil
end

function EditMode:Open()
	if not self:CanOpen() then return false end
	if self.standalone then self:Select(); return true end
	self:Init()
	local bubbles = GF.FloatingApplicantEditMode
	if bubbles and bubbles.standalone then bubbles:Close(false) end
	self.draft = { GF.InstanceGatewayService:GetPosition() }
	self.standalone = true
	self:Sync()
	local main = GF.MainFrame
	self.restoreMain = main and main.IsUserVisible and main:IsUserVisible()
	if main and main.HideFrame then main:HideFrame(true) end
	local frame = main and main.frame
	if frame and self.mainFrame ~= frame then
		self.mainFrame = frame
		frame:HookScript("OnShow", function() if self.standalone then self:Close(false) end end)
	end
	self:Select()
	return self.editing == true
end

function EditMode:Close(restore)
	if not self.standalone then return end
	self:StopDragging(false, true)
	local restoreMain = self.restoreMain and restore ~= false and not inCombat()
	self.standalone, self.editing, self.draft, self.restoreMain = nil, false, nil, nil
	if self.panel then self.panel:Hide() end
	if self.selection then self.selection:Hide() end
	GF.InstanceGatewayOverlay:SetEditing(false)
	GF.InstanceGatewayOverlay:ApplyPosition()
	if restoreMain and GF.MainFrame and GF.MainFrame.ShowFrame then GF.MainFrame:ShowFrame() end
end

function EditMode:EnsurePanel()
	if self.panel then return end
	self.panel = GF.GFUI.CreateIndependentEditorPanel({
		title = GF.L.SET_SECTION_INSTANCE_GATEWAY, hint = GF.L.SET_INSTANCE_GATEWAY_EDIT_HELP,
		fontPath = GF.FloatingApplicantView and GF.FloatingApplicantView:GetFontPath() or STANDARD_TEXT_FONT,
		onClose = function() self:Close() end,
		onReset = function() self:ResetPosition() end,
		onSave = function() if self:Save() then self:Close() end end,
	})
end

function EditMode:Select()
	if not self.editing or inCombat() then return end
	self.selection:ShowSelected()
	if not self.standalone then return end
	self:EnsurePanel()
	self.panel.position:SetText(self.draft[1] and GF.L.FLOAT_APPLICANT_EDIT_CUSTOM or GF.L.INSTANCE_GATEWAY_EDIT_DEFAULT)
	self.panel:Show()
	GF.GFUI.PlaceIndependentEditorPanel(self.panel, GF.InstanceGatewayOverlay.frame)
end

function EditMode:Save()
	if not self.standalone or inCombat() then return false end
	self:StopDragging()
	local owner = GF.InstanceGatewayService
	if self.draft[1] then return owner:SetPosition(unpack(self.draft)) end
	return owner:ClearPosition()
end

function EditMode:StartDragging()
	local overlay = GF.InstanceGatewayOverlay
	if not (self.editing and overlay and overlay.frame) or inCombat() then
		return
	end
	self._rootGeometry = self._rootGeometry or setmetatable({ frame = UIParent }, { __index = SnapGeometry })
	self.dragging = true
	if self.panel then self.panel:Hide() end
	overlay.frame:StartMoving()
	if self.selection and not self.standalone then
		self.selection:SetScript("OnUpdate", function() EditMode:RefreshSnapPreview() end)
	end
end

function EditMode:StopDragging(applySnap, cancel)
	self:ClearSnapPreview()
	if self.selection then self.selection:SetScript("OnUpdate", nil) end
	if not self.dragging then
		return
	end
	local frame = GF.InstanceGatewayOverlay and GF.InstanceGatewayOverlay.frame
	if not frame then
		self.dragging = nil
		return
	end
	frame:StopMovingOrSizing()
	if applySnap then self:ApplySnap(self:GetSnapCandidates()) end
	self.dragging = nil
	frame:SetUserPlaced(false)
	if self.standalone then
		if not cancel then
			local captured = { GF.InstanceGatewayOverlay:CapturePosition() }
			if captured[1] then self.draft = captured end
		end
		GF.InstanceGatewayOverlay:ApplyPosition()
	else
		GF.InstanceGatewayOverlay:SavePosition()
	end
end

function EditMode:ResetPosition()
	if not self.editing or inCombat() then
		return
	end
	self:StopDragging(false, true)
	if self.standalone then
		self.draft = {}
		GF.InstanceGatewayOverlay:ApplyPosition()
		self:Select()
		return
	end
	if GF.InstanceGatewayService then
		GF.InstanceGatewayService:ClearPosition()
	end
	if GF.InstanceGatewayOverlay then
		GF.InstanceGatewayOverlay:ApplyPosition()
	end
end

function EditMode:EnsureSelection(frame)
	if self.selection then return self.selection end
	local selection = GF.GFUI.CreateIndependentEditSelection(frame, "GroupFinderInstanceGatewayEditSelection",
		GF.NATIVE_EDIT_SELECTION_STYLE)
	self.selection = selection
	if UISpecialFrames then table.insert(UISpecialFrames, "GroupFinderInstanceGatewayEditSelection") end
	selection:SetFrameStrata("DIALOG")
	selection:SetFrameLevel(frame:GetFrameLevel() + 10)
	selection:SetScript("OnMouseDown", function(self, button)
		if EditMode.editing and not inCombat() and button == "LeftButton" then
			EditMode:Select()
		end
	end)
	selection:SetScript("OnMouseUp", function(_, button)
		if button == "RightButton" then EditMode:ResetPosition() end
	end)
	selection:SetScript("OnDragStart", function() EditMode:StartDragging() end)
	selection:SetScript("OnDragStop", function() EditMode:StopDragging(true); if EditMode.standalone then EditMode:Select() end end)
	selection:SetScript("OnHide", function() if EditMode.standalone and EditMode.editing then EditMode:Close() else EditMode:StopDragging() end end)
	selection:Hide()
	return selection
end

function EditMode:BindManager()
	local manager = EditModeManagerFrame
	if not manager or self.manager == manager then
		return
	end
	self.manager = manager
	-- Quick Keybind temporarily hides the editor without firing EditMode.Exit.
	-- Observe both visibility and session callbacks; repeated syncs are inert.
	manager:HookScript("OnShow", function() EditMode:Sync() end)
	manager:HookScript("OnHide", function() EditMode:Sync() end)
end

function EditMode:Sync()
	self:BindManager()
	local manager = EditModeManagerFrame
	if self.standalone and inCombat() then self:Close(false); return end
	local editing = (self.standalone or manager and manager:IsShown() and manager:IsEditModeActive())
		and not inCombat() or false
	local overlay = GF.InstanceGatewayOverlay
	if not overlay then return end
	if (self.editing == true) == editing then
		if self.standalone and not self.dragging then
			overlay:ApplyPosition()
			if self.panel then GF.GFUI.PlaceIndependentEditorPanel(self.panel, overlay.frame) end
		end
		return
	end
	if not editing then
		self:StopDragging()
		if self.selection then self.selection:Hide() end
	end
	self.editing = editing
	overlay:SetEditing(editing)
	if editing then
		local selection = self:EnsureSelection(overlay.frame)
		if selection then selection:ShowHighlighted() end
	end
end

function EditMode:Init()
	if self.initialized or not (EventRegistry and CreateFrame) then
		return
	end
	self.initialized = true
	EventRegistry:RegisterCallback("EditMode.Enter", function(owner)
		if owner.standalone then owner:Close(false) end
		owner:Sync()
	end, self)
	EventRegistry:RegisterCallback("EditMode.Exit", self.Sync, self)
	local events = CreateFrame("Frame")
	self.events = events
	events:RegisterEvent("ADDON_LOADED")
	events:RegisterEvent("PLAYER_LOGIN")
	events:RegisterEvent("DISPLAY_SIZE_CHANGED")
	events:RegisterEvent("UI_SCALE_CHANGED")
	events:RegisterEvent("PLAYER_REGEN_DISABLED")
	events:RegisterEvent("PLAYER_REGEN_ENABLED")
	events:SetScript("OnEvent", function(_, event, addon)
		if event ~= "ADDON_LOADED" or addon == "Blizzard_EditMode" then
			EditMode:Sync()
		end
	end)
	self:Sync()
end

-- RuntimeLifecycle starts editing integration after the overlay can read its saved position.
