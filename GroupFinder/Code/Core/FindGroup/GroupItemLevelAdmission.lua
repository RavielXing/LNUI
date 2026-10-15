local _, GF = ...

-- Only each member's own equipped Item Level is authoritative. The native
-- party minimum can omit distant members; never use it as a fallback.
local Admission = { PREFIX = "GFIL1" }
GF.GroupItemLevelAdmission = Admission

local FILTER_KEY = "groupMinimumItemLevelAdmission"
local REPORT_TTL, POLL_INTERVAL, RETRY_INTERVAL = 90, 30, 3

local function accessible(value)
	if GF.Compat and GF.Compat.IsAccessibleValue then
		return GF.Compat.IsAccessibleValue(value)
	end
	if issecretvalue and issecretvalue(value) then return false end
	return not canaccessvalue or canaccessvalue(value)
end

local function safe(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, value = pcall(fn, ...)
	if ok and accessible(value) then return value end
end

local function now()
	return safe(GetTime) or 0
end

local function finiteNumber(value)
	if not accessible(value) then return nil end
	local ok, number = pcall(tonumber, value)
	if not ok or not number or number ~= number
		or number == math.huge or number == -math.huge
	then
		return nil
	end
	return number
end

local function equippedItemLevel()
	if type(GetAverageItemLevel) ~= "function" then return nil end
	local ok, _, equipped = pcall(GetAverageItemLevel)
	local value = ok and finiteNumber(equipped) or nil
	if not value or value < 0 or value > 10000 then return nil end
	return math.floor(value)
end

local function canonical(value)
	if not accessible(value) or type(value) ~= "string" then return nil end
	value = value:gsub("%s+", ""):lower()
	return value ~= "" and value or nil
end

local function roster()
	local grouped = safe(IsInGroup)
	if grouped == false then return { grouped = false } end
	if grouped ~= true then return nil end
	local raid = safe(IsInRaid)
	local count = finiteNumber(safe(GetNumGroupMembers))
	if type(raid) ~= "boolean" or not count or count ~= math.floor(count)
		or count < 1 or count > (raid and 40 or 5) then return nil end
	local selfGUID = safe(UnitGUID, "player")
	local localRealm = canonical(safe(GetNormalizedRealmName) or safe(GetRealmName))
	if type(selfGUID) ~= "string" or not localRealm then return nil end
	local result = { grouped = true, selfGUID = selfGUID, members = {}, senders = {} }
	local signature = {}
	for index = 1, count do
		local unit = raid and ("raid" .. index)
			or index == 1 and "player" or ("party" .. (index - 1))
		local guid = safe(UnitGUID, unit)
		if type(guid) ~= "string" or guid == "" or result.members[guid]
			or type(UnitFullName) ~= "function" then return nil end
		local ok, name, realm = pcall(UnitFullName, unit)
		name = ok and canonical(name) or nil
		if not accessible(realm) then return nil end
		realm = canonical(realm) or localRealm
		if not name then return nil end
		local connected = safe(UnitIsConnected, unit) == true
		result.members[guid] = { connected = connected }
		local fullName = name .. "-" .. realm
		if result.senders[fullName] then return nil end
		result.senders[fullName] = guid
		-- A bare sender name is only accepted for an actual same-realm member.
		if realm == localRealm then result.senders[name] = guid end
		signature[#signature + 1] = guid .. ":" .. fullName .. ":" .. tostring(connected)
	end
	if not result.members[selfGUID] then return nil end
	table.sort(signature)
	result.signature = table.concat(signature, ";")
	return result
end

function Admission:GetMinimumEquippedItemLevel()
	local current, minimum = roster(), equippedItemLevel()
	if not current or minimum == nil then return nil end
	if not current.grouped then return minimum end
	if not self.handle or not self.handle:IsRegistered()
		or not self.roster or current.signature ~= self.roster.signature then return nil end
	local channel = self.handle:GetGroupContext("item-level-read")
	if not channel or self.signature ~= channel .. ";" .. current.signature then return nil end
	local at = now()
	for guid, member in pairs(current.members) do
		if not member.connected then return nil end
		if guid ~= current.selfGUID then
			local report = self.reports and self.reports[guid]
			if not report or report.value == nil or report.expiresAt <= at then return nil end
			minimum = math.min(minimum, report.value)
		end
	end
	return minimum
end

function Admission:AllowsRequiredItemLevel(requiredItemLevel, minimumItemLevel)
	requiredItemLevel = finiteNumber(requiredItemLevel)
	minimumItemLevel = finiteNumber(minimumItemLevel)
	if requiredItemLevel == nil or minimumItemLevel == nil then
		-- An unavailable native value must never hide a potentially eligible
		-- listing. The server remains authoritative at application time.
		return true
	end
	return requiredItemLevel <= minimumItemLevel
end

local function activeGlobalFilters()
	local tab = GF.FindGroupTab
	local filterSpec = GF.FilterSpec
	local filter = GF.Filter
	if not (tab and type(tab.GetSelection) == "function"
		and filterSpec and type(filterSpec.ResolveSpec) == "function"
		and filter and type(filter.GetGlobalFilters) == "function")
	then
		return nil
	end
	local selection = tab:GetSelection()
	if type(selection) ~= "table" then
		return nil
	end
	local spec = filterSpec:ResolveSpec(selection)
	return type(spec) == "table" and filter:GetGlobalFilters(spec) or nil
end

function Admission:NotifyMinimumChanged()
	local current = self:GetMinimumEquippedItemLevel()
	if self._lastMinimumItemLevel == current then
		return false
	end
	self._lastMinimumItemLevel = current
	local filters = activeGlobalFilters()
	if filters and filters[FILTER_KEY] == true then
		local filter = GF.Filter
		if filter and type(filter.ApplyClientFilterRefresh) == "function" then
			filter:ApplyClientFilterRefresh()
		end
	end
	local panel = GF.FilterPanel
	if panel and type(panel.OnGroupMinimumItemLevelChanged) == "function" then
		panel:OnGroupMinimumItemLevelChanged()
	end
	return true
end

function Admission:Queue(message, key)
	return self.handle and self.handle:QueueMessages(message, {
		replaceKey = key, maxAge = 12, priority = "normal",
	})
end

function Admission:Reply(guid)
	local challenge = self.challenges[guid]
	if not challenge or not self.roster then return end
	local value = equippedItemLevel()
	self.sequence = self.sequence + 1
	self:Queue(table.concat({ "1", "R", self.roster.selfGUID, guid,
		challenge.token, tostring(self.sequence),
		value == nil and "?" or tostring(value) }, "|"),
		"reply:" .. guid)
end

function Admission:Receive(prefix, message, distribution, sender)
	if prefix ~= self.PREFIX or not accessible(message) or type(message) ~= "string"
		or #message > 255 or not accessible(distribution) or not self.handle then return end
	local channel = self.handle:GetGroupContext("item-level-receive")
	if distribution ~= channel or not channel then return end
	self:RefreshRoster()
	local current = self.roster
	local senderKey = canonical(sender)
	local guid = current and senderKey and current.senders[senderKey]
	if not guid or guid == current.selfGUID or not current.members[guid].connected then return end
	local requestGUID, token = message:match("^1|Q|(Player%-%d+%-%x+)|(%x+)$")
	if requestGUID then
		if requestGUID ~= guid or #token ~= 24 then return end
		local previous = self.challenges[guid]
		if previous and now() - previous.at < RETRY_INTERVAL then return end
		self.challenges[guid] = { token = token, at = now() }
		self:Reply(guid)
		return
	end
	local reportGUID, recipient, responseToken, sequence, value = message:match(
		"^1|R|(Player%-%d+%-%x+)|(Player%-%d+%-%x+)|(%x+)|(%d+)|([^|]+)$")
	if reportGUID ~= guid or recipient ~= current.selfGUID or responseToken ~= self.token then return end
	sequence = finiteNumber(sequence)
	if not sequence or sequence < 1 or sequence > 2147483647 then return end
	if value ~= "?" then
		if not value or not value:match("^%d+$") then return end
		value = finiteNumber(value)
		if not value or value > 10000 then return end
	else value = nil end
	local previous = self.reports[guid]
	if previous and previous.token == responseToken and sequence <= previous.sequence then return end
	self.reports[guid] = { token = responseToken, sequence = sequence,
		value = value, expiresAt = now() + REPORT_TTL }
	self:NotifyMinimumChanged()
end

function Admission:RefreshRoster()
	local current = roster()
	local channel = self.handle and self.handle:GetGroupContext("item-level-roster")
	local signature = current and current.grouped and channel
		and (channel .. ";" .. current.signature) or nil
	if signature ~= self.signature then
		self.signature, self.reports, self.challenges = signature, {}, {}
		self.token, self.nextPoll, self.retryAt, self.attempts = nil, 0, nil, 0
		self.replyDue = nil
		if self.handle then self.handle:ClearQueue(nil, "item-level-roster-changed") end
	end
	self.roster = signature and current or nil
	local grouped = self.initialized and safe(IsInGroup) == true
	if grouped and not self.timer and C_Timer and C_Timer.NewTicker then
		self.timer = C_Timer.NewTicker(1, function() self:OnSourceChanged() end)
	elseif not grouped and self.timer then
		self.timer:Cancel()
		self.timer = nil
	end
end

function Admission:OnSourceChanged()
	self:RefreshRoster()
	local at, value = now(), equippedItemLevel()
	if value ~= self.localItemLevel then
		self.localItemLevel = value
		self.replyDue = self.replyDue or (at + 0.5)
	end
	if self.roster and self.handle and self.handle:IsRegistered() then
		if at >= (self.nextPoll or 0) then
			self.requestSequence = (self.requestSequence or 0) + 1
			self.token = string.format("%06x%08x%010x", math.random(1, 16777215),
				math.floor(at * 1000) % 4294967296, self.requestSequence)
			self.nextPoll, self.retryAt, self.attempts = at + POLL_INTERVAL, at, 0
		end
		if self.retryAt and at >= self.retryAt then
			self:Queue(table.concat({ "1", "Q", self.roster.selfGUID, self.token }, "|"), "query")
			self.attempts = self.attempts + 1
			self.retryAt = self.attempts < 3 and at + RETRY_INTERVAL or nil
		end
		if self.replyDue and at >= self.replyDue then
			self.replyDue = nil
			for guid in pairs(self.challenges) do self:Reply(guid) end
		end
		if self:GetMinimumEquippedItemLevel() ~= nil then self.retryAt = nil end
	end
	return self:NotifyMinimumChanged()
end

function Admission:Init()
	if self.initialized then return end
	self.initialized, self.sequence = true, 0
	self.reports, self.challenges = {}, {}
	local transport = GF.AddonMessageTransport
	if transport then
		self.handle = transport:RegisterProtocol(self.PREFIX, function(...)
			self:Receive(...)
		end, { channelPolicy = transport.CHANNEL_POLICY.INSTANCE_FIRST })
	end
	if CreateFrame then
		self.frame = CreateFrame("Frame")
		for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "UNIT_CONNECTION" }) do
			self.frame:RegisterEvent(event)
		end
		self.frame:SetScript("OnEvent", function() self:OnSourceChanged() end)
	end
	self:OnSourceChanged()
end
