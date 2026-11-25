------------------------------------------------------------
-- Events.lua
--
-- Abin
-- 2011/11/13
--
-- 主框与事件分发: 事件节流池、通知按钮、专精切换、法术变动回调
------------------------------------------------------------

local type = type
local pairs = pairs
local strbyte = strbyte
local tostring = tostring
local wipe = wipe
local InCombatLockdown = InCombatLockdown

local addonName, addon = ...
local GetActiveSpecGroup = addon.GetActiveSpecGroup
local GetSpecialization = addon.GetSpecialization
local GetSpecializationInfo = addon.GetSpecializationInfo

-- 按钮清单在Registry.lua, 这里拿同一张表(只读不换)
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
-- 战斗中先不跑的刷新, 留在池里等脱战(受保护框架不能战中改)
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
		-- 禁用状态只隐藏的话，内部仍会被NotifyButtons驱动；
		-- 这里跳过禁用按钮，让“禁用”真正关闭功能并省掉无效扫描
		if not button:GetAttribute("disabled") then
			button:InvokeMethod(method, inCombat)
		end
	end
end

-- 当前专精的ID(比如恢复德102); 登录早期取不到时返回nil
-- 不用GetActiveSpecGroup: 7.0取消双天赋后它恒为1, 按它分桶等于所有专精共用一份
local function CurrentSpecID()
	local index = GetSpecialization()
	local specID = index and GetSpecializationInfo(index)
	if type(specID) == "number" and specID > 0 then
		return specID
	end
end

-- 按钮选择按专精分开记: talents[专精ID]。
-- 旧档只有talents[1](所有专精共用的那份), 某个专精第一次用时拿它垫底, 升级后各专精先保持原样再各自分开;
-- talents[1]本身不再写, 退回旧版时旧版照旧读它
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
	-- 法术书/天赋变动常与SPELLS_CHANGED等事件成串到来,
	-- 塞进节流池合并, 0.2秒内只全量刷一遍, 不在事件里立即重算
	methodPool.OnSpellUpdate = 1
end

--------------------------------------------
-- Addon main frame
--------------------------------------------

local frame = CreateFrame("Frame", "LiteBuffFrame", UIParent, "SecureFrameTemplate")
addon.frame = frame
frame:SetSize(50, 50)
local anchor = addon.DEFAULTS.layout.anchor
frame:SetPoint(anchor[1], anchor[2], anchor[3])
frame:SetMovable(true)
frame:SetToplevel(true)
frame:SetClampedToScreen(true)
-- 位置自己存(SettleFramePosition + framePos), 不走暴雪的SetUserPlaced,
-- 否则角色的layout-local.txt会跟着记一份, "删存档=回默认"就不成立了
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

		-- 迁移要在对账之前: 对账读写的是enabled
		addon:MigrateDisabledToEnabled(addon.chardb)
		addon:Migrate163UI()
		addon.enabledb = addon.chardb.enabled

		addon:SyncFromCfgMirror()

		addon:ApplyDefaults()

		NotifyButtons("OnInitialize")

		-- 开关状态放最后落地, 免得不启用的按钮又走一遍初始化流程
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
		-- 登录早期专精可能还没就绪, specdb先落在旧的共用那份; 进世界后对一次, 不一样就切过去
		if addon.specID ~= CurrentSpecID() then
			OnTalentSwitch()
		end
		FireAllEvents()
		-- 读图瞬间法术/光环数据正在重流, 每次C_查询都是冷查询;
		-- OnEnterWorld塞进节流池, 与读图后成串到来的事件合并, 0.2秒内只跑一遍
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
		-- 队伍/团队变化时清理死亡状态缓存
		if event == "GROUP_ROSTER_UPDATE" or event == "RAID_ROSTER_UPDATE" then
			wipe(groupLastDead)
		end

		-- 监听队友/团队成员的UNIT_AURA，否则队友死亡/被补buff后
		-- GROUP_AURA按钮不会刷新，仍显示缺少增益
		-- 先用首字符预筛(party/raid), 姓名板/目标等单位的aura事件不跑正则
		if event == "UNIT_AURA" and arg1 then
			local first = strbyte(arg1, 1)
			if (first == 112 or first == 114) and (arg1:match("^party%d+$") or arg1:match("^raid%d+$")) then
				methodPool.OnPlayerAura = 1
			end
		end

		-- 死亡/复活边界：WoW死亡时不一定触发UNIT_AURA，
		-- 用UNIT_HEALTH的存活/死亡跳变强制刷新一次
		-- 同样首字符预筛, 只关心party*/raid*(含player/pet, 与原逻辑一致)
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