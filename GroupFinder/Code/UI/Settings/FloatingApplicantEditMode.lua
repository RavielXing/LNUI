local _, GF = ...

-- Standalone settings editing and passive native-session participation share a
-- private preview. Neither path opens Blizzard edit mode or submits applicants.
local Editor = {}
GF.FloatingApplicantEditMode = Editor
local STYLE = GF.FLOATING_APPLICANT_STYLE
local PANEL = STYLE.editor
local function text(key) return GF.L["FLOAT_APPLICANT_EDIT_" .. key] end
local function inCombat() return InCombatLockdown and InCombatLockdown() == true end
local function label(parent, value, size, gold)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	fs:SetFont(GF.FloatingApplicantView:GetFontPath(), size or STYLE.detailFontSize, "")
	fs:SetTextColor(gold and 1 or 0.82, gold and 0.82 or 0.8, gold and 0 or 0.73)
	fs:SetJustifyH("LEFT")
	fs:SetHeight((size or STYLE.detailFontSize) + 8)
	fs:SetText(value)
	return fs
end

function Editor:CanOpen()
	return not inCombat()
end
function Editor:Open()
	if not self:CanOpen() then return false end
	if self.standalone then self:Select(); return true end
	self:Init()
	local gateway = GF.InstanceGatewayEditMode
	if gateway and gateway.standalone then gateway:Close(false) end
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
function Editor:Close(restore)
	if not self.standalone then return end
	self:StopDragging(false)
	local restoreMain = self.restoreMain and restore ~= false and not inCombat()
	self.standalone, self.editing, self.wasEditing, self.restoreMain, self.draft = nil, false, nil, nil, nil
	self.preview:Hide(); self.panel:Hide()
	if restoreMain and GF.MainFrame and GF.MainFrame.ShowFrame then GF.MainFrame:ShowFrame() end
	local floating = GF.FloatingApplicants
	if floating.launcher then floating:SyncVisibility(floating.launcher, floating.suspended) end
end

function Editor:Apply()
	if not self.editing or self.dragging then return end
	local x, y, available, up, scale = GF.FloatingApplicants:GetPlacement(self.draft)
	local preview = self.preview
	preview:SetScale(scale)
	preview:ClearAllPoints()
	preview:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	local second = self.samples[2]
	second:ClearAllPoints()
	second:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT", preview, up and "TOPLEFT" or "BOTTOMLEFT",
		0, up and STYLE.gap or -STYLE.gap)
	second:SetShown(available >= preview:GetHeight() + STYLE.gap + second.height)
	self.panel.direction:SetDefaultText(text(up and "UP" or "DOWN"))
	self.panel.position:SetText(text(self.draft.x and "CUSTOM" or "DEFAULT"))
	self:PlacePanel()
end
function Editor:PlacePanel()
	GF.GFUI.PlaceIndependentEditorPanel(self.panel, self.preview)
end
function Editor:Select()
	if not self.editing or inCombat() then return end
	self.selection:ShowSelected()
	self.panel:Show()
	self:Apply()
end
function Editor:StartDragging()
	if not self.editing or inCombat() then return end
	self:Select()
	self.dragging = true
	self.preview:StartMoving()
	self.panel:Hide()
end
function Editor:StopDragging(capture)
	if not self.dragging then return end
	self.preview:StopMovingOrSizing()
	self.preview:SetUserPlaced(false)
	self.dragging = nil
	if capture and self.draft then
		local ratio = self.preview:GetEffectiveScale() / UIParent:GetEffectiveScale()
		local left, top = self.preview:GetLeft(), self.preview:GetTop()
		if left and top then
			self.draft.x = left * ratio / UIParent:GetWidth()
			self.draft.y = top * ratio / UIParent:GetHeight()
		end
	end
	self:Apply()
end
function Editor:SetGrowth(value)
	if not self.editing or inCombat() then return end
	self:StopDragging(true)
	self.draft.growth = value == "UP" and "UP" or "DOWN"
	self:Apply()
end
function Editor:Reset()
	if not self.editing or inCombat() then return end
	self:StopDragging(false)
	self.draft = { growth = "DOWN" }
	self:Apply()
end
function Editor:Save()
	if not self.editing or inCombat() then return end
	self:StopDragging(true)
	GF.LauncherStateService:SetApplicantLayout(self.draft)
	self.draft = GF.LauncherStateService:GetApplicantLayout()
	self:Apply()
end

function Editor:EnsureFrames()
	if self.preview then return end
	local preview = CreateFrame("Frame", "GroupFinderApplicantEditPreview", UIParent)
	if UISpecialFrames then table.insert(UISpecialFrames, "GroupFinderApplicantEditPreview") end
	preview:SetScript("OnHide", function() if self.standalone and self.editing then self:Close() end end)
	self.preview = preview
	preview:SetSize(STYLE.width, GF.FloatingApplicantView:GetLayout(1, 0, 0).height)
	preview:SetFrameStrata("DIALOG")
	preview:SetClampedToScreen(true)
	preview:SetMovable(true)
	self.samples = {}
	for i = 1, 2 do
		local card = GF.FloatingApplicantView:CreateCard(preview, { onLeave = function() end, onAction = function() end })
		local members = {}
		for j = 1, i do
			members[j] = { displayName = text("SAMPLE") .. " " .. (i == 1 and "01" or "0" .. (j + 1)),
				class = "MAGE", localizedClass = MAGE or "Mage", specID = 62,
				memberIdx = j, role1 = "DAMAGER", ilvl = 320 }
		end
		GF.FloatingApplicantView:BindCard(card, { members = members, status = "applied" },
			{ showInvite = true, showDecline = true, inviteEnabled = true, declineEnabled = true })
		card:SetPoint("TOPLEFT", preview, "TOPLEFT", 0, 0)
		card:EnableMouse(false); card.accept:EnableMouse(false); card.decline:EnableMouse(false)
		for _, row in ipairs(card.members) do row:EnableMouse(false) end
		self.samples[i] = card
	end
	local selection = GF.GFUI.CreateIndependentEditSelection(preview)
	self.selection = selection
	selection:SetFrameStrata("DIALOG")
	selection:SetFrameLevel(preview:GetFrameLevel() + 20)
	selection:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then self:Select() end end)
	selection:SetScript("OnDragStart", function() self:StartDragging() end)
	selection:SetScript("OnDragStop", function() self:StopDragging(true); self:Select() end)

	local panel = GF.GFUI.CreateIndependentEditorPanel({
		title = text("TITLE"), hint = text("HELP"), fontPath = GF.FloatingApplicantView:GetFontPath(),
		rows = 2,
		onClose = function() if self.standalone then self:Close() else self.panel:Hide() end end,
		onReset = function() self:Reset() end,
		onSave = function() self:Save(); if self.standalone then self:Close() else self.panel:Hide() end end,
	})
	self.panel = panel
	panel.growthLabel = label(panel.content, text("GROWTH"), PANEL.bodySize)
	panel.growthLabel:SetSize(PANEL.labelWidth, PANEL.rowHeight)
	panel.growthLabel:SetPoint("TOPLEFT", 0, -(PANEL.rowHeight + PANEL.rowGap))
	panel.direction = GF.GFUI.CreateDropdownButton(panel.content)
	panel.direction:SetSize(panel.content:GetWidth() - PANEL.labelWidth - PANEL.columnGap, PANEL.rowHeight)
	panel.direction:SetPoint("TOPRIGHT", 0, -(PANEL.rowHeight + PANEL.rowGap))
	panel.direction:SetupMenu(function(_, menu)
		for _, direction in ipairs({ "DOWN", "UP" }) do
			local value = direction
			menu:CreateRadio(text(value), function() return self.draft and self.draft.growth == value end,
				function() self:SetGrowth(value) end)
		end
	end)
	panel:Hide(); preview:Hide()
end
function Editor:BindManager()
	local manager = EditModeManagerFrame
	if not manager or self.manager == manager then return end
	self.manager = manager
	manager:HookScript("OnShow", function() self:Sync() end)
	manager:HookScript("OnHide", function() self:Sync() end)
end
function Editor:Sync()
	self:BindManager()
	local manager = EditModeManagerFrame
	local session = manager and manager:IsEditModeActive()
	if self.standalone and inCombat() then self:Close(false); return end
	local editing = (self.standalone or session and manager:IsShown()) and not inCombat() or false
	if editing then self:EnsureFrames(); editing = self.preview ~= nil end
	if not editing then
		self:StopDragging(true)
		self.editing = false
		if self.preview then self.preview:Hide(); self.panel:Hide() end
		-- Temporary editor hiding preserves the draft. Exit/combat cancels it.
		if not session or inCombat() then self.draft = nil end
		local floating = GF.FloatingApplicants
		if self.wasEditing and floating.launcher then floating:SyncVisibility(floating.launcher, floating.suspended) end
		self.wasEditing = nil
		return
	end
	if self.editing then self:Apply(); return end
	self.editing, self.wasEditing = true, true
	self.draft = self.draft or GF.LauncherStateService:GetApplicantLayout()
	GF.FloatingApplicants:HideImmediately()
	self:Apply()
	self.preview:Show()
	self.selection:ShowHighlighted()
end
function Editor:Init()
	if self.initialized or not EventRegistry then return end
	self.initialized = true
	EventRegistry:RegisterCallback("EditMode.Enter", function(owner)
		if owner.standalone then owner:Close(false) end
		owner:Sync()
	end, self)
	EventRegistry:RegisterCallback("EditMode.Exit", function(owner) if not owner.standalone then owner:Sync(); owner.draft = nil end end, self)
	EventRegistry:RegisterCallback("EditMode.SavedLayouts", self.Save, self)
	local events = CreateFrame("Frame")
	self.events = events
	for _, event in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
		"DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }) do events:RegisterEvent(event) end
	events:SetScript("OnEvent", function(_, event, addon)
		if event ~= "ADDON_LOADED" or addon == "Blizzard_EditMode" then self:Sync() end
	end)
	self:Sync()
end
