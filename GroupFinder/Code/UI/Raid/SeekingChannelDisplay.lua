local _, GF = ...

-- Own only the dedicated channel's chat-window display subscriptions.
-- Membership, addon messages and communication restrictions belong to Transport.
local Display = {}
GF.RaidSeekingChannelDisplay = Display

local function accessible(value)
	return not GF.Compat or GF.Compat.IsAccessibleValue(value)
end

local function readableTable(value)
	return accessible(value) and type(value) == "table"
		and (not canaccesstable or canaccesstable(value))
end

local function readableFrame(frame)
	return accessible(frame) and frame
		and not (frame.IsForbidden and frame:IsForbidden())
		and not (frame.CanBeAccessedInContext and not frame:CanBeAccessedInContext())
end

local function pack(...)
	return { n = select("#", ...), ... }
end

function Display:DetachWindow(frame)
	local channel = GF.RaidSeekingTransport and GF.RaidSeekingTransport.CHANNEL
	if not accessible(channel) or type(channel) ~= "string" or not readableFrame(frame)
		or type(frame.RemoveChannel) ~= "function" or type(frame.GetID) ~= "function"
		or type(GetChatWindowChannels) ~= "function" then return "deferred" end
	local names, zones = frame.channelList, frame.zoneChannelList
	if not readableTable(names) or not readableTable(zones) then return "deferred" end
	local attached = false
	for index, name in pairs(names) do
		-- Native RemoveChannel iterates every name and writes both cache tables.
		if not accessible(index) or not accessible(name) or type(index) ~= "number"
			or index < 1 or index % 1 ~= 0 or type(name) ~= "string" then return "deferred" end
		if name == channel then attached = true end
	end
	local id = frame:GetID()
	if not accessible(id) or type(id) ~= "number" or id < 1 or id % 1 ~= 0 then return "deferred" end
	-- A completed join can update saved preferences before rebuilding Lua caches.
	local saved = pack(GetChatWindowChannels(id))
	if saved.n % 2 ~= 0 then return "deferred" end
	for index = 1, saved.n, 2 do
		local name = saved[index]
		if not accessible(name) or type(name) ~= "string" then return "deferred" end
		if name == channel then attached = true end
	end
	if not attached then return "unchanged" end
	-- This native helper clears caches AND saved display settings. It never
	-- leaves the channel. Do not replace the helper or its configuration handler.
	frame:RemoveChannel(channel)
	return "updated"
end

function Display:Refresh()
	if self.refreshing then return end
	self.refreshing = true
	local status = { updated = 0, unchanged = 0, deferred = 0, failed = 0 }
	local seen = {}
	local function prepare(frame)
		if not accessible(frame) or not frame or seen[frame] then return end
		seen[frame] = true
		local ok, result = pcall(self.DetachWindow, self, frame)
		local key = ok and result or "failed"
		status[key] = status[key] + 1
	end
	local ok = pcall(function()
		-- Include hidden and reusable windows. Do not depend on which is selected.
		if readableTable(CHAT_FRAMES) then
			for _, name in pairs(CHAT_FRAMES) do
				if accessible(name) and type(name) == "string" then prepare(_G[name]) end
			end
		elseif type(FCF_IterateActiveChatWindows) == "function" then
			FCF_IterateActiveChatWindows(prepare)
		end
	end)
	status.enumerationFailed = not ok
	prepare(DEFAULT_CHAT_FRAME)
	self.lastPass = status
	self.passes = (self.passes or 0) + 1
	self.refreshing = nil
end

function Display:Schedule()
	if not self.events or self.pending then return end
	self.pending = true
	self.events:SetScript("OnUpdate", self.refreshCallback)
end

function Display:OnEvent(event, ...)
	if event == "CHAT_MSG_CHANNEL_NOTICE" then
		-- The join request returns before membership changes. Observe completion
		-- using NeverSecret channelBaseName (arg 9), without reading the payload.
		local channel = select(9, ...)
		local transport = GF.RaidSeekingTransport
		if not transport or not accessible(channel) or channel ~= transport.CHANNEL then return end
	end
	self:Schedule()
end

function Display:GetStatus()
	local result = { initialized = self.events ~= nil, pending = self.pending == true, passes = self.passes or 0 }
	for key, value in pairs(self.lastPass or {}) do result[key] = value end
	return result
end

function Display:Init()
	if self.events or type(CreateFrame) ~= "function" then return end
	local events = CreateFrame("Frame")
	events:RegisterEvent("PLAYER_ENTERING_WORLD")
	events:RegisterEvent("UPDATE_CHAT_WINDOWS")
	events:RegisterEvent("UPDATE_FLOATING_CHAT_WINDOWS")
	events:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
	self.refreshCallback = function(frame)
		frame:SetScript("OnUpdate", nil)
		self.pending = nil
		self:Refresh()
	end
	events:SetScript("OnEvent", function(_, event, ...) self:OnEvent(event, ...) end)
	self.events = events
	-- Even startup waits until native initialization/configuration has returned.
	-- A native write may queue one follow-up pass; unchanged windows never write.
	self:Schedule()
end
