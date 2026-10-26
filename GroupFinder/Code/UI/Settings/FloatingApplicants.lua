local _, GF = ...

-- A second rendering port for ApplicantsPanel's one roster projection. Native
-- membership, pending actions, terminal acknowledgements and roster evidence stay
-- in ApplicantRosterPresenter; only frame positions/fades are retained here.
local Floating = {}
Floating.__index = Floating
function Floating:CreateRenderer(launcher)
	return setmetatable({ cards = {}, pool = {}, order = {}, launcher = launcher }, Floating)
end
GF.FloatingApplicants = Floating:CreateRenderer()
local STYLE = GF.FLOATING_APPLICANT_STYLE
local MOTION = STYLE.motion
local CLOSED = { declined = true, declined_delisted = true, declined_full = true,
	cancelled = true, failed = true, invitedeclined = true, timedout = true }

local function now() return GetTime() end
local function mainShown()
	local main = GF.MainFrame
	if main and main.frame and main.frame:IsShown()
		and not (main.IsSurfacePreloadActive and main:IsSurfacePreloadActive()) then return true end
	return main and main.IsUserVisible and main:IsUserVisible() == true
end
function Floating:GetActiveState()
	local listing = GF.RecruitmentSession
	return listing and listing.ReadActiveState and listing:ReadActiveState()
end
local function hideOwnedTooltip(owner)
	if GameTooltip and GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end
local View = GF.FloatingApplicantView
function Floating:GetScoreText(member) return View:GetScoreText(member) end

function Floating:ShowMemberTooltip(row)
	if not row._layoutMemberData or row.card.exiting then return end
	-- Hover is an explicit user interaction. It may load definitions, but never
	-- creates/opens the main window; passive notifications do not load WorkspaceUI.
	if not GF.ApplicantMemberBlock then
		local module = GF.WorkspaceUIModule
		if not (module and module.EnsureLoaded and module:EnsureLoaded()) then return end
	end
	local renderer = GF.ApplicantMemberBlock
	if not (renderer and renderer.ShowTooltip) then return end
	renderer:ShowTooltip(row)
	if not (GameTooltip and GameTooltip:IsOwned(row)) then return end
	-- Retain the member as owner, with horizontal position relative to its panel.
	-- Neither member nor launcher tooltips displace the application stack.
	local scale = row:GetEffectiveScale()
	local tooltipScale = GameTooltip:GetEffectiveScale()
	local cursorX = GetCursorPosition()
	local x = (math.max(0, cursorX - (row:GetLeft() or 0) * scale) + STYLE.tooltipGap * scale) / tooltipScale
	-- SetOwner clears tooltip content even when the owner does not change.
	GameTooltip:SetAnchorType("ANCHOR_NONE")
	GameTooltip:ClearAllPoints()
	GameTooltip:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
	GameTooltip:SetClampedToScreen(true)
end

local function makeCard(self)
	return View:CreateCard(self.body, {
		onEnter = function(row) self:ShowMemberTooltip(row) end,
		onLeave = hideOwnedTooltip,
		onAction = function(card, action) self:SubmitAction(card, action) end,
	})
end

function Floating:SubmitAction(card, action)
	if card.exiting or not card.data or not self:CanShow() then return end
	GF.ApplicantRosterPresenter.SubmitApplicantAction(GF.ApplicantsPanel, card.data, action)
	self:RefreshFromRoster(GF.ApplicantsPanel)
end

local function clearInput(card)
	card.accept:Disable(); card.decline:Disable()
	hideOwnedTooltip(card.accept); hideOwnedTooltip(card.decline)
	for _, row in ipairs(card.members) do row:EnableMouse(false); hideOwnedTooltip(row) end
end
local function releaseCard(self, card)
	clearInput(card)
	card:Hide()
	card.data, card.actionState = nil, nil
	for _, row in ipairs(card.members) do row._layoutMemberData = nil end
	self.cards[card.key] = nil
	self.pool[#self.pool + 1] = card
end
local function retarget(card, y, alpha, duration)
	if card.targetY == y and card.targetAlpha == alpha then return end
	card.fromY, card.fromAlpha = card.y or y, card.alpha or 0
	card.targetY, card.targetAlpha = y, alpha
	card.started, card.duration = now(), duration
end
local function startExit(card, duration)
	if card.exiting then return end
	card.exiting = true
	clearInput(card)
	retarget(card, card.y, 0, duration or MOTION.exit)
end

function Floating:BindCard(card, data)
	View:BindCard(card, data, GF.ApplicantRosterPresenter.ProjectActionState(GF.ApplicantsPanel, data))
end

function Floating:CanShow()
	local session = GF.RecruitmentSession
	return self.launcher and self.launcher:IsShown() and not self.suspended and not mainShown()
		and session and session.CanPublish and session:CanPublish() == true
		and (not GF.LauncherStateService or GF.LauncherStateService:AreApplicantBubblesEnabled())
		and not (GF.FloatingApplicantEditMode and GF.FloatingApplicantEditMode.editing)
		and not (GF.DebugFloatingApplicantPreview and GF.DebugFloatingApplicantPreview.active)
end
function Floating:HideImmediately()
	self.wasVisible = nil
	if not self.root then return end
	self.root:Hide()
	self.root:SetScript("OnUpdate", nil)
	for _, card in pairs(self.cards) do releaseCard(self, card) end
	self.order, self.contentHeight = {}, 1
end
function Floating:Wake()
	if not self.root or not self.root:IsShown() then return end
	self.root:SetScript("OnUpdate", function() self:Tick() end)
end
function Floating:Layout()
	if not self.root then return end
	local y, extent, order = 0, 0, {}
	for _, key in ipairs(self.order) do
		local card = self.cards[key]
		if card then
			order[#order + 1] = key
			if card.exiting then
				extent = math.max(extent, (card.y or 0) + card.height)
			else
				retarget(card, y, 1, MOTION.reflow)
				y = y + card.height + STYLE.gap
			end
		end
	end
	self.order = order
	self.contentHeight = math.max(1, y - STYLE.gap, extent)
	self.body:SetHeight(self.contentHeight)
	self:UpdateAnchor()
	self:Wake()
end
function Floating:GetPlacement(layout)
	local launcher = self.launcher
	local scale = launcher and launcher:GetEffectiveScale() / UIParent:GetEffectiveScale() or 1
	local center = launcher and ((launcher:GetLeft() or 0) + launcher:GetWidth() / 2) * scale
		or UIParent:GetWidth() / 2
	local bottom = launcher and (launcher:GetBottom() or UIParent:GetHeight()) * scale
		or UIParent:GetHeight() * 0.8
	local x, y, available, up = View:GetStackPlacement(layout, center, bottom,
		UIParent:GetWidth(), UIParent:GetHeight(), scale)
	return x, y, available, up, scale
end
function Floating:GetScrollRange()
	return math.max(0, (self.contentHeight or 1) - (self.viewportHeight or 1))
end
function Floating:ApplyScroll()
	local range = self:GetScrollRange()
	self.scroll = math.max(0, math.min(self.scroll or 0, range))
	self.projectingScroll = true
	self.root:SetVerticalScroll(self.growUp and range - self.scroll or self.scroll)
	self.projectingScroll = nil
end
function Floating:UpdateAnchor()
	if not self.root then return end
	local service = GF.LauncherStateService
	local layout = service and service:GetApplicantLayout() or { growth = "DOWN" }
	local x, y, available, up = self:GetPlacement(layout)
	local directionChanged = self.growUp ~= up
	local previousScroll = self.scroll or 0
	-- Native range updates may emit temporary offsets before the final anchor
	-- projection. Keep the logical distance from the growth origin authoritative.
	self.projectingScroll = true
	self.growUp = up
	self.root:ClearAllPoints()
	self.root:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	self.viewportHeight = math.min(self.contentHeight or 1, available)
	self.root:SetHeight(self.viewportHeight)
	GF.GFUI.UpdateScrollFrame(self.root)
	self:ApplyScroll()
	if directionChanged or previousScroll ~= self.scroll or self:GetScrollRange() == 0 then
		GF.GFUI.CancelSmoothWheelScrolling(self.root)
	end
end
function Floating:Tick()
	local t, moving, released = now(), false, false
	for _, key in ipairs(self.order) do
		local card = self.cards[key]
		if card then
			if card.listingGoneUntil and t >= card.listingGoneUntil then
				card.listingGoneUntil = nil
				startExit(card, MOTION.clear)
				self:Layout()
			elseif card.listingGoneUntil then moving = true end
			if card.joinedUntil and t >= card.joinedUntil then
				card.joinedUntil = nil
				self.dismissed[key] = card.data
				startExit(card)
				self:Layout()
			elseif card.joinedUntil then moving = true end
			local p = math.min(1, math.max(0, (t - card.started) / card.duration))
			local eased = 1 - (1 - p) ^ 3
			card.y = card.fromY + (card.targetY - card.fromY) * eased
			card.alpha = card.fromAlpha + (card.targetAlpha - card.fromAlpha) * eased
			card:ClearAllPoints()
			local point = self.growUp and "BOTTOMLEFT" or "TOPLEFT"
			card:SetPoint(point, self.body, point, 0, self.growUp and card.y or -card.y)
			card:SetAlpha(card.alpha)
			if p < 1 then moving = true
			elseif card.exiting then releaseCard(self, card); released = true end
		end
	end
	if released then self:Layout() end
	if not moving then
		self.root:SetScript("OnUpdate", nil)
		local remaining = false
		for _ in pairs(self.cards) do remaining = true; break end
		if not remaining then self.root:Hide() end
	end
end
function Floating:RefreshFromRoster(roster)
	if self.refreshing or not self.launcher then return end
	if not self:CanShow() then self:HideImmediately(); return end
	local active = self:GetActiveState()
	if active ~= true and not (active == false and self.root and self.root:IsShown() and not self.manualRemoval) then return end
	self.refreshing = true
	self:EnsureFrame()
	self.dismissed = self.dismissed or {}
	local session = roster._applicantRosterSessionToken
	if session ~= self.session then
		GF.GFUI.CancelSmoothWheelScrolling(self.root)
		for _, card in pairs(self.cards) do releaseCard(self, card) end
		self.order, self.dismissed, self.scroll, self.session = {}, {}, 0, session
	end
	local present = {}
	for _, id in ipairs(roster.applicantIDs or {}) do
		local key = tostring(id)
		local data = roster.applicantDataCache and roster.applicantDataCache[key]
		if data and not data.isTest and not data.isDebugTest and #(data.members or {}) > 0
			and (active == true or self.cards[key]) then
			present[key] = true
			local card = self.cards[key]
			if data.status == "applied" and not (card and card.exiting) then self.dismissed[key] = nil end
			local closed = CLOSED[data.status] or data._gfSoftUnavailable
			if closed then
				self.dismissed[key] = data
				if card then startExit(card) end
			elseif not self.dismissed[key] and (data.status == "applied" or data.status == "invited" or data.status == "inviteaccepted") then
				if not card then
					card = table.remove(self.pool) or makeCard(self)
					card.key, card.exiting, card.joinedUntil, card.listingGoneUntil = key, nil, nil, nil
					card.y, card.alpha = (self.contentHeight or 0) - MOTION.enterOffset, 0
					card.targetY, card.targetAlpha = nil, nil
					self.cards[key] = card
					self.order[#self.order + 1] = key
				end
				if data.status == "inviteaccepted" and not card.joinedUntil and not card.exiting then
					card.listingGoneUntil = nil
					card.joinedUntil = now() + MOTION.joinedHold
				end
				self:BindCard(card, data)
				card:Show()
			end
		end
	end
	for key, card in pairs(self.cards) do
		if not present[key] and not card.joinedUntil then startExit(card) end
	end
	for key in pairs(self.dismissed) do if not present[key] then self.dismissed[key] = nil end end
	if next(self.cards) then self.root:Show() end
	self:Layout()
	self.refreshing = nil
end

function Floating:EnsureFrame()
	if self.root then return end
	local root = CreateFrame("ScrollFrame", nil, self.launcher)
	root:SetWidth(STYLE.width)
	root:RegisterEvent("DISPLAY_SIZE_CHANGED")
	root:RegisterEvent("UI_SCALE_CHANGED")
	root:SetScript("OnEvent",function() self:UpdateAnchor() end)
	root:SetClampedToScreen(true)
	root:SetFrameStrata("FULLSCREEN_DIALOG")
	root:SetFrameLevel(self.launcher:GetFrameLevel() + 10)
	-- Preserve the existing two-member-row wheel distance; use the settings
	-- panel's shared easing, with logical offsets for either growth direction.
	root._gfWheelRowH = STYLE.memberHeight * 2 / GF.GetWheelScrollRows()
	GF.GFUI.BindSmoothWheelScrolling(root, {
		manualScrollUpdates = true,
		scrollAdapter = {
			getRange = function() return self:GetScrollRange() end,
			getOffset = function() return self.scroll or 0 end,
			setOffset = function(_, offset) self.scroll = offset; self:ApplyScroll() end,
			isAllowed = function() return root:IsShown() and self:CanShow() end,
		},
	})
	local onWheel = root:GetScript("OnMouseWheel")
	root:SetScript("OnMouseWheel", function(frame, delta)
		if type(delta) == "number" then onWheel(frame, self.growUp and -delta or delta) end
	end)
	root:HookScript("OnVerticalScroll", function(_, offset)
		if self.projectingScroll then return end
		local range = self:GetScrollRange()
		self.scroll = math.max(0, math.min(self.growUp and range - offset or offset, range))
		GF.GFUI.NotifySmoothWheelScroll(root, self.scroll)
	end)
	local body = CreateFrame("Frame", nil, root)
	body:SetSize(STYLE.width, 1)
	root:SetScrollChild(body)
	root:HookScript("OnHide", function()
		root:SetScript("OnUpdate", nil)
		for _, card in pairs(self.cards) do clearInput(card) end
	end)
	self.root, self.body = root, body
	self.scroll = 0
	self.dismissed = {}
	GF.GFUI.BindScrollFrameEdgeFade(root, body, STYLE.scrollEdgeFade)
	root:Hide()
end

function Floating:SyncVisibility(launcher, suspended)
	self.launcher, self.suspended = launcher, suspended == true
	if not self:CanShow() then
		self.wasVisible = nil
		self:HideImmediately()
		return
	end
	if self:GetActiveState() == false then
		self.wasVisible = nil
		if self.root and self.root:IsShown() then
			for _, card in pairs(self.cards) do
				if not self.manualRemoval and card.data.status == "inviteaccepted" then
					-- Finish a confirmed join even if the full group auto-delisted.
				elseif not self.manualRemoval and card.data.status == "invited" and not card.exiting then
					card.listingGoneUntil = card.listingGoneUntil or (now() + (GF.APPLICANT_LISTING_LOSS_INVITE_GRACE_SECONDS or 1))
				else
					card.joinedUntil = nil
					startExit(card, MOTION.clear)
				end
			end
			self:Wake()
		end
		return
	end
	if self:GetActiveState() ~= true then self.wasVisible = nil; self:HideImmediately(); return end
	if not self.wasVisible then
		self.wasVisible = true
		GF.ApplicantsPanel:OnApplicantListUpdated()
	end
	self:RefreshFromRoster(GF.ApplicantsPanel)
end
function Floating:OnListEvent()
	if not (GF.MainFrame and GF.MainFrame.OnApplicantsUpdate)
		and self:CanShow() and self:GetActiveState() == true then
		GF.ApplicantsPanel:OnApplicantListUpdated()
	end
end
function Floating:OnRosterEvent()
	if mainShown() or not self.launcher then return end
	-- Leadership can change without an applicant update, even with WorkspaceUI loaded.
	if not self:CanShow() then self:HideImmediately(); return end
	if not (GF.MainFrame and GF.MainFrame.OnGroupRosterChanged) then
		GF.ApplicantsPanel:OnGroupRosterChanged()
		self:SyncVisibility(self.launcher, self.suspended)
	end
end
function Floating:OnListingEvent(created, manualRemoval)
	self.manualRemoval = manualRemoval == true
	local active = self:GetActiveState()
	if created or (self.hadActive == false and active == true) then self.wasVisible = nil end
	if (created or (self.hadActive == false and active == true)) and not (GF.MainFrame and GF.MainFrame.OnActiveEntryUpdate) then
		GF.ApplicantsPanel:ResetForNewApplicantSession()
	end
	if active ~= nil then self.hadActive = active end
	if self.launcher then self:SyncVisibility(self.launcher, self.suspended) end
end
function Floating:Attach(launcher)
	self.launcher = launcher
	if GF.LauncherStateService and not self.layoutListener then
		self.layoutListener = GF.LauncherStateService:AddListener(function(_, reason, surface)
			if surface == GF.LauncherStateService.SURFACE_APPLICANTS then
				if reason == "applicant-visibility" then self:SyncVisibility(self.launcher, self.suspended)
				else self:Layout() end
			end
		end)
	end
	launcher:HookScript("OnHide", function() self.wasVisible = nil; self:HideImmediately() end)
	launcher:HookScript("OnDragStop", function() self:UpdateAnchor() end)
	launcher:HookScript("OnSizeChanged", function() self:UpdateAnchor() end)
end
