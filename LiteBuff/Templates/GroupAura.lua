------------------------------------------------------------
-- GroupAura.lua
------------------------------------------------------------

local UnitExists = UnitExists
local UnitIsConnected = UnitIsConnected
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsVisible = UnitIsVisible
local UnitIsUnit = UnitIsUnit
local type = type
local pairs = pairs
local wipe = wipe
local format = format
local GetTime = GetTime

local _, addon = ...
local templates = addon.templates
local L = addon.L
local GROUP_TICK = addon.TUNING.groupTick
local AURA_THROTTLE = addon.TUNING.groupAuraThrottle

local function Button_VerifyUnit(unit)
	if unit == "player" then
		return 1
	end
	return unit and UnitExists(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) and UnitIsVisible(unit)
end

-- 团队的raidN里也有自己; 比较结果读不到时当不是自己, 宁可多算一次也不漏人
local function IsPlayerUnit(unit)
	local same = UnitIsUnit(unit, "player")
	if issecretvalue and issecretvalue(same) then
		return false
	end
	return same
end

-- missings里只记单位ID, 名字等悬停时(Button_AddGroupTooltip)再取
local function Button_GetBuffStatus(self, unit)
	if not Button_VerifyUnit(unit) or (type(self.OnGroupVerifyUnit) == "function" and not self:OnGroupVerifyUnit(unit)) then
		return
	end

	local cache = self.cache
	local expires, count, conflict, conflictIcon, unknown = self:FindAura(unit)
	if conflictIcon then
		cache.conflict = conflictIcon
	end

	if expires then
		cache.has = 1
		if not cache.expires or cache.expires > expires then
			cache.expires = expires
		end
	elseif unknown then
		-- 读不到: 既不算有也不算缺
		cache.unknown = (cache.unknown or 0) + 1
	else
		cache.miss = 1
		self.missings[unit] = true  -- Store unit ID, not formatted string
	end
end

local function Button_OnUpdateTimer(self)
	local cache = self.cache
	wipe(cache)
	wipe(self.missings)

	Button_GetBuffStatus(self, "player")
	local key, count = addon:IsGrouped()
	if key then
		-- 自己已经按player算过; 团队里再按raidN算一次, 缺的时候名字出两遍、人数多1
		local skipSelf = key == "raid"
		for i = 1, count do
			local unit = key..i
			if skipSelf and IsPlayerUnit(unit) then
				skipSelf = false
			else
				Button_GetBuffStatus(self, unit)
			end
		end
	end

	self:SetConflictIcon(cache.conflict)

	-- U = 没有确知缺的人, 但有人读不到; 确知有人缺时另有人有/读不到都不能说"全无"
	local status
	if cache.miss then
		status = (cache.has or cache.unknown) and "Y" or "R"
	elseif cache.unknown then
		status = "U"
	elseif cache.has then
		status = "G"
	else
		status = "R"
	end

	return status, cache.expires
end

-- Names are formatted only here, on-demand
local function Button_AddGroupTooltip(self, tooltip)
	local status = self.status
	if status == "U" then
		tooltip:AddLine(L["auras unknown"], 0.6, 0.6, 0.6, 1)
		return
	end
	if not addon:IsGrouped() then
		return
	end

	if status == "Y" then
		local count = 0
		local list
		for unit in pairs(self.missings) do
			count = count + 1
			local name = addon:GetColoredUnitName(unit) or UNKNOWNOBJECT
			if list then
				list = list.." "..name
			else
				list = name
			end
		end
		tooltip:AddLine(format(L["misses"], count)..(list or ""), 1, 0, 0, 1)
		if self.cache.unknown then
			tooltip:AddLine(format(L["unknown count"], self.cache.unknown), 0.6, 0.6, 0.6, 1)
		end
	elseif status == "R" then
		tooltip:AddLine(L["none has"], 1, 0, 0, 1)
	else
		tooltip:AddLine(L["all have"], 0, 1, 0, 1)
	end
end

local function Button_OnTooltipLeftText(self, tooltip)
	tooltip:AddLine(L["left click"]..L["cast at player"], 1, 1, 1, 1)
end

local function Button_OnTooltipRightText(self, tooltip)
	tooltip:AddLine(L["right click"]..L["cast at target"], 1, 1, 1, 1)
end

templates.RegisterTemplate("GROUP_AURA", function(button)
	button.missings = {}
	button.cache = {}
	button.AddGroupTooltip = Button_AddGroupTooltip
	button.OnTooltipText = Button_AddGroupTooltip
	button.OnUpdateTimer = Button_OnUpdateTimer
	-- 悬停期间状态变了, tooltip跟着重画(没悬停时UpdateTooltip直接返回)
	local UpdateStatus = button.UpdateStatus
	button.UpdateStatus = function(self)
		UpdateStatus(self)
		self:UpdateTooltip()
	end
	button:HookMethod("OnRosterChanged", function(self)
		self.timersChanged = nil
		self:UpdateTimer()
	end)
	-- 队友光环变化时也刷新（死亡/补buff后能及时更新）
	-- 40人团里UNIT_AURA很频繁，这里节流(TUNING.groupAuraThrottle)，避免每次事件都全团扫描
	button.OnPlayerAura = function(self)
		local now = GetTime()
		if not self._nextGroupAuraRefresh or now >= self._nextGroupAuraRefresh then
			self._nextGroupAuraRefresh = now + AURA_THROTTLE
			self:UpdateTimer()
		end
	end

	-- 兜底定时刷新：战斗中可能因secret/事件缺失导致状态不更新，
	-- 出本/脱战后靠这个周期刷新(TUNING.groupTick)自动纠正
	button.OnTick = function(self)
		if self:GetAttribute("disabled") then return end
		local now = GetTime()
		if not self._nextGroupAuraTick or now >= self._nextGroupAuraTick then
			self._nextGroupAuraTick = now + GROUP_TICK
			self:UpdateTimer()
		end
	end

	if button:HasFlag("DUAL") then
		button:SetAttribute("unit1", "player")
		button.OnTooltipLeftText = Button_OnTooltipLeftText
		button.OnTooltipRightText = Button_OnTooltipRightText
	end
end, "GROUP")