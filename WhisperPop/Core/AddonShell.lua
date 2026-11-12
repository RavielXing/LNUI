------------------------------------------------------------
-- AddonShell.lua — thin addon bootstrap (replaces LibAddonManager for WP)
------------------------------------------------------------

local PRIVATE = {}

local function EmbedEvents(object)
	if type(object) ~= "table" then
		object = {}
	end
	local frame = CreateFrame("Frame")
	frame:Hide()
	frame.parentObject = object
	frame.events = {}
	object[PRIVATE] = object[PRIVATE] or {}
	object[PRIVATE].frame = frame

	frame:SetScript("OnEvent", function(self, event, ...)
		local method = self.events[event]
		local obj = self.parentObject
		if type(method) == "function" then
			method(obj, ...)
		elseif type(method) == "string" and type(obj[method]) == "function" then
			obj[method](obj, ...)
		elseif type(obj[event]) == "function" then
			obj[event](obj, ...)
		end
	end)

	frame:SetScript("OnUpdate", function(self, elapsed)
		local tickSeconds = self.tickSeconds
		if not tickSeconds then
			self:Hide()
			return
		end
		local updateElapsed = (self.elapsed or 0) + elapsed
		if updateElapsed >= tickSeconds then
			local obj = self.parentObject
			if obj.OnTick then
				obj:OnTick(updateElapsed)
			end
			updateElapsed = 0
		end
		self.elapsed = updateElapsed
	end)

	function object:RegisterEvent(event, method)
		if type(method) ~= "function" and type(method) ~= "string" then
			method = nil
		end
		local f = self[PRIVATE].frame
		if not f:IsEventRegistered(event) then
			f:RegisterEvent(event)
		end
		f.events[event] = method
	end

	function object:UnregisterEvent(event)
		local f = self[PRIVATE].frame
		f.events[event] = nil
		if f:IsEventRegistered(event) then
			f:UnregisterEvent(event)
		end
	end

	function object:RegisterTick(interval)
		local f = self[PRIVATE].frame
		f.tickSeconds = tonumber(interval) or 1
		f.elapsed = 0
		f:Show()
	end

	function object:UnregisterTick()
		local f = self[PRIVATE].frame
		f.tickSeconds = nil
		f.elapsed = 0
		f:Hide()
	end

	return object
end

local function EmbedBroadcast(object)
	object[PRIVATE] = object[PRIVATE] or {}
	object[PRIVATE].broadcastCallbacks = {}

	function object:BroadcastEvent(event, ...)
		local callbacks = self[PRIVATE].broadcastCallbacks[event]
		if not callbacks then
			return
		end
		for i = 1, #callbacks do
			local c = callbacks[i]
			if c.arg1 then
				c.func(c.arg1, ...)
			else
				c.func(...)
			end
		end
	end

	function object:RegisterEventCallback(event, func, arg1)
		if type(event) ~= "string" or type(func) ~= "function" then
			return
		end
		local list = self[PRIVATE].broadcastCallbacks
		local callbacks = list[event]
		if not callbacks then
			callbacks = {}
			list[event] = callbacks
		end
		tinsert(callbacks, { func = func, arg1 = arg1 })
	end

	local PREFIX = "OnOptionChanged_"
	function object:BroadcastOptionEvent(option, ...)
		if type(option) == "string" then
			self:BroadcastEvent(PREFIX .. option, ...)
		end
	end

	function object:RegisterOptionCallback(option, func, arg1)
		if type(option) == "string" then
			self:RegisterEventCallback(PREFIX .. option, func, arg1)
		end
	end

	return object
end

local function PopupOnAccept(self, arg1, func)
	if type(func) == "function" then
		func(arg1)
	end
end

function WhisperPop_CreateAddon(name, addon)
	if type(name) ~= "string" or type(addon) ~= "table" then
		return
	end
	_G[name] = addon
	addon.name = name
	addon.title = name
	local ver
	if C_AddOns and C_AddOns.GetAddOnMetadata then
		ver = C_AddOns.GetAddOnMetadata(name, "Version")
	elseif GetAddOnMetadata then
		ver = GetAddOnMetadata(name, "Version")
	end
	addon.version = ver or "1.0"
	addon.path = "Interface\\AddOns\\" .. name

	local popupId = "WhisperPop_PopupConfirm"
	StaticPopupDialogs[popupId] = {
		exclusive = 1,
		whileDead = 1,
		hideOnEscape = 1,
		OnAccept = PopupOnAccept,
		button1 = OKAY,
		button2 = CANCEL,
	}
	addon[PRIVATE] = addon[PRIVATE] or {}
	addon[PRIVATE].popupId = popupId
	addon[PRIVATE].popupData = StaticPopupDialogs[popupId]

	EmbedEvents(addon)
	EmbedBroadcast(addon)

	function addon:EmbedEventObject(object)
		return EmbedEvents(object)
	end

	function addon:RegisterDB(dbName)
		addon[PRIVATE].dbName = dbName
		if dbName and not self.db then
			self.db = {}
		end
	end

	function addon:RegisterSlashCmd(...)
		local UPPER = strupper(self.name)
		for i = 1, select("#", ...) do
			local cmd = select(i, ...)
			if type(cmd) == "string" then
				if strfind(cmd, "/") ~= 1 then
					cmd = "/" .. cmd
				end
				_G["SLASH_" .. UPPER .. i] = cmd
			end
		end
		SlashCmdList[UPPER] = function(text)
			if type(self.OnClashCmd) == "function" then
				self:OnClashCmd(strtrim(text))
			elseif type(self.OnSlashCmd) == "function" then
				self:OnSlashCmd(strtrim(text))
			end
		end
	end

	function addon:PopupShowConfirm(text, func, arg1)
		local data = self[PRIVATE].popupData
		data.text = text
		data.hasEditBox = nil
		data.button1 = OKAY
		data.button2 = CANCEL
		local dialog = StaticPopup_Show(self[PRIVATE].popupId)
		if dialog then
			dialog.data = arg1
			dialog.data2 = func
			return dialog
		end
	end

	local boot = CreateFrame("Frame")
	boot:RegisterEvent("PLAYER_LOGIN")
	boot:SetScript("OnEvent", function(self)
		self:UnregisterAllEvents()
		local dbName = addon[PRIVATE].dbName
		if dbName then
			if type(_G[dbName]) ~= "table" then
				_G[dbName] = {}
			end
			addon.db = _G[dbName]
		end
		if type(addon.OnInitialize) == "function" then
			addon:OnInitialize(addon.db, false)
		end
	end)

	return addon
end
