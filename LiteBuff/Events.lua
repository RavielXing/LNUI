
local type = type
local pairs = pairs
local strbyte = strbyte
local tostring = tostring
local wipe = wipe
local GetActiveSpecGroup = GetActiveSpecGroup
local GetSpecialization = GetSpecialization
local GetSpecializationInfo = GetSpecializationInfo
local InCombatLockdown = InCombatLockdown

local addonName, addon = ...

local actionButtons = addon.actionButtons
local groupLastDead = {}
local LPS = _G["LibPlayerSpells-1.0"]

local EVENTS_DEF = {
	UNIT_AURA = { method = "OnPlayerAura", arg1 = "player" },
	UNIT_INVENTORY_CHANGED = { method = "OnInventoryUpdate", arg1 = "player" },
	PLAYER_EQUIPMENT_CHANGED = { method = "OnInventoryUpdate", arg1 = "player" },
	BAG_UPDATE = { method = "OnBagUpdate" },
	BAG_UPDATE_COOLDOWN = { method = "OnBagUpdate" },
	PLAYER_TALENT_UPDATE = { method = "OnTalentUpdate" },
	UNIT_STATS = { method = "OnStatsUpdate", arg1 = "player" },
	GROUP_ROSTER_UPDATE = { method = "OnRosterChanged" },
	RAID_ROSTER_UPDATE = { method = "OnRosterChanged" },
	UNIT_PET = { method = "OnPlayerPet", arg1 = "player" },
	PLAYER_TOTEM_UPDATE = { method = "OnPlayerPet" },
}

local inCombat = InCombatLockdown() and 1 or nil
local methodPool = {}
local COMBAT_DEFERRED = {
	OnSpellUpdate = true,
	OnTalentSwitch = true,
}

local function FireAllEvents()
	for _, data in pairs(EVENTS_DEF) do
		methodPool[data.method] = 1
	end
end

local function NotifyButtons(method)
	for i = 1, #actionButtons do
		local button = actionButtons[i]
		if not button:GetAttribute("disabled") then
			button:InvokeMethod(method, inCombat)
		end
	end
end

local function CurrentSpecID()
	local index = GetSpecialization()
	local specID = index and GetSpecializationInfo(index)
	if type(specID) == "number" and specID > 0 then
		return specID
	end
end

local function OnTalentSwitch()
	if InCombatLockdown() then
		methodPool.OnTalentSwitch = 1
		return
	end

	local db = addon.chardb.talents
	if type(db) ~= "table" then
		db = {}
		addon.chardb.talents = db
	end
	local specID = CurrentSpecID()
	local talent = specID or GetActiveSpecGroup()
	if type(db[talent]) ~= "table" then
		local seed = {}
		local legacy = db[GetActiveSpecGroup()]
		if specID and type(legacy) == "table" then
			for key, value in pairs(legacy) do
				seed[key] = value
			end
		end
		db[talent] = seed
	end
	addon.specID = specID
	addon.specdb = db[talent]
	NotifyButtons("OnTalentSwitch")
end

local updateElapsed = 0
local EVENT_THROTTLE = addon.TUNING.eventThrottle
local function Frame_OnUpdate(self, elapsed)
	updateElapsed = updateElapsed + elapsed
	if updateElapsed >= EVENT_THROTTLE and next(methodPool) then
		updateElapsed = 0
		local pending = methodPool
		methodPool = {}
		for method in pairs(pending) do
			if inCombat and COMBAT_DEFERRED[method] then
				methodPool[method] = 1
			else
				NotifyButtons(method)
			end
		end
	end
end

local spellFire = {}
LPS:HookObject(spellFire)

function spellFire:OnSpellsChanged()
	methodPool.OnSpellUpdate = 1
end

local frame = CreateFrame("Frame", "LiteBuffFrame", UIParent, "SecureFrameTemplate")
addon.frame = frame
frame:SetSize(50, 50)
local anchor = addon.DEFAULTS.layout.anchor
frame:SetPoint(anchor[1], anchor[2], anchor[3])
frame:SetMovable(true)
frame:SetToplevel(true)
frame:SetClampedToScreen(true)
frame:RegisterEvent("ADDON_LOADED")

frame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == addonName then
		self:UnregisterEvent(event)

		if type(LiteBuffDB) ~= "table" then
			LiteBuffDB = {}
		end
		addon.db = LiteBuffDB

		if not addon.db.v21 then
			wipe(addon.db)
			addon.db.v21 = 1
		end

		if type(LiteBuffCharDB) ~= "table" then
			LiteBuffCharDB = {}
		end
		addon.chardb = LiteBuffCharDB

		addon:MigrateDisabledToEnabled(addon.chardb)
		addon:Migrate163UI()
		addon.enabledb = addon.chardb.enabled

		addon:SyncFromCfgMirror()

		addon:ApplyDefaults()

		NotifyButtons("OnInitialize")

		addon:ApplyButtonEnabledStates()

		self:RegisterEvent("PLAYER_ENTERING_WORLD")
		self:RegisterEvent("PLAYER_REGEN_DISABLED")
		self:RegisterEvent("PLAYER_REGEN_ENABLED")
		self:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

		for key in pairs(EVENTS_DEF) do
			self:RegisterEvent(key)
		end
		self:RegisterEvent("UNIT_HEALTH")

		OnTalentSwitch()
		self:SetScript("OnUpdate", Frame_OnUpdate)

	elseif event == "PLAYER_ENTERING_WORLD" then
		if addon.specID ~= CurrentSpecID() then
			OnTalentSwitch()
		end
		FireAllEvents()
		methodPool.OnEnterWorld = 1

	elseif event == "PLAYER_REGEN_DISABLED" then
		inCombat = 1
		NotifyButtons("OnEnterCombat")

	elseif event == "PLAYER_REGEN_ENABLED" then
		inCombat = nil
		if addon.ApplyPendingButtonStates then
			addon:ApplyPendingButtonStates()
		end
		if methodPool.OnTalentSwitch then
			methodPool.OnTalentSwitch = nil
			OnTalentSwitch()
		end
		FireAllEvents()
		NotifyButtons("OnLeaveCombat")
		Frame_OnUpdate(self, 1000)

	elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
		if arg1 == 'player' then OnTalentSwitch() end

	else
		if event == "GROUP_ROSTER_UPDATE" or event == "RAID_ROSTER_UPDATE" then
			wipe(groupLastDead)
		end

		if event == "UNIT_AURA" and arg1 then
			local first = strbyte(arg1, 1)
			if (first == 112 or first == 114) and (arg1:match("^party%d+$") or arg1:match("^raid%d+$")) then
				methodPool.OnPlayerAura = 1
			end
		end

		if event == "UNIT_HEALTH" and arg1 then
			local first = strbyte(arg1, 1)
			if first == 112 or first == 114 then
				local dead = UnitIsDeadOrGhost(arg1)
				if groupLastDead[arg1] ~= dead then
					groupLastDead[arg1] = dead
					methodPool.OnPlayerAura = 1
				end
			end
		end

		local data = EVENTS_DEF[event]
		if data then
			if not data.arg1 or data.arg1 == tostring(arg1) then
				methodPool[data.method] = 1
			end
		end
	end
end)

local _callbacks = {}
local _regen = 'PLAYER_REGEN_ENABLED'
local function onEvent(self, event, arg1)
	if InCombatLockdown() then return self:RegisterEvent(_regen) end
	if event == _regen then self:UnregisterEvent(_regen) end
	if event == 'PLAYER_SPECIALIZATION_CHANGED' and arg1 ~= 'player' then return end
	for f in next, _callbacks do
		pcall(f)
	end
end

local f = CreateFrame'Frame'
f:SetScript('OnEvent', onEvent)
f:RegisterEvent'LEARNED_SPELL_IN_SKILL_LINE'
f:RegisterEvent'PLAYER_SPECIALIZATION_CHANGED'

function addon:__163_OnSpellChanged(callback)
	_callbacks[callback] = true
	if IsLoggedIn() then
		if InCombatLockdown() then
			f:RegisterEvent(_regen)
		else
			pcall(callback)
		end
	else
		f:RegisterEvent'PLAYER_LOGIN'
	end
end