local _, GF = ...

-- Own only this transparent button. Blizzard receives hover and non-left
-- buttons through engine propagation, never by invoking its scripts in Lua.
local Proxy = {}
GF.NativeQueueEyeProxy = Proxy
local record
local events

local function unprotected(frame)
	return frame and type(frame.IsProtected) == "function"
		and frame:IsProtected() == false
end

local function refresh()
	if not record then return end
	local router, source, proxy = GF.NativeEntryRouter, record.source, record.proxy
	if not unprotected(proxy) then return end
	local ok, enabled = pcall(function()
		local compat = GF.Compat
		if record.failed or not unprotected(source) or not unprotected(proxy)
			or not (compat and compat.IsAccessibleValue) then return false end
		local visible, usable = source:IsVisible(), source:IsEnabled()
		return compat.IsAccessibleValue(visible) == true
			and compat.IsAccessibleValue(usable) == true
			and visible == true and usable == true
			and router and router:CanRouteQueueEye() == true
	end)
	proxy:SetShown(ok and enabled == true)
end

local function install(source)
	-- These input configuration APIs are restricted in combat even for a
	-- plugin-owned ordinary button. Configure once, retry at regen if needed.
	if InCombatLockdown() or not unprotected(source) then return end
	local proxy = CreateFrame("Button", nil, source)
	proxy:Hide()
	if not unprotected(proxy) then return end
	record = { source = source, proxy = proxy, failed = true }
	local ok = pcall(function()
		proxy:SetAllPoints(source)
		proxy:SetFrameLevel(source:GetFrameLevel() + 1)
		proxy:RegisterForClicks("LeftButtonUp")
		proxy:SetPassThroughButtons("RightButton", "MiddleButton", "Button4", "Button5")
		proxy:SetPropagateMouseMotion(true)
	end)
	if not ok then return end
	record.failed = false
	proxy:SetScript("OnClick", function(_, button)
		if button ~= "LeftButton" then return end
		local router = GF.NativeEntryRouter
		local routed, accepted, reason = pcall(function()
			if not router then return false, "ineligible" end
			return router:RouteQueueEyeProxy()
		end)
		if not routed or accepted ~= true then
			-- Do not replay a protected native click from an addon stack. A load
			-- failure releases the native button for this session; a transient
			-- eligibility change can recover on the next state notification.
			record.failed = not routed or reason ~= "ineligible"
			proxy:Hide()
		else
			-- ADDON_LOADED observers can hide the proxy while the workspace is
			-- still loading. Recheck only after the synchronous action completes.
			refresh()
		end
	end)
	source:HookScript("OnShow", refresh)
	source:HookScript("OnHide", refresh)
	source:HookScript("OnEnable", refresh)
	source:HookScript("OnDisable", refresh)
end

function Proxy:Refresh()
	if not events then
		events = CreateFrame("Frame")
		events:SetScript("OnEvent", function() self:Refresh() end)
		for _, event in ipairs({
			"PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "UPDATE_BATTLEFIELD_STATUS",
			"LFG_LIST_ACTIVE_ENTRY_UPDATE", "LFG_LIST_APPLICATION_STATUS_UPDATED",
			"LFG_LIST_SEARCH_RESULTS_RECEIVED", "LFG_LIST_AVAILABILITY_UPDATE",
			"LFG_LIST_CENSORED_ACTIVE_ENTRY_UPDATE", "LFG_LIST_REVEALED_CENSORED_ACTIVE_ENTRY",
		}) do
			events:RegisterEvent(event)
		end
		local availability = GF.Availability
		if availability and availability.AddListener then
			availability:AddListener(refresh)
		end
	end
	if not record and QueueStatusButton then install(QueueStatusButton) end
	refresh()
end
