------------------------------------------------------------
-- Main.lua
--
-- Abin
-- 2011/11/13
--
-- 主体: 按钮模板(创建/属性/事件/状态更新), 通用渲染与提示
------------------------------------------------------------

local _, addon = ...
-- 数值在Core.lua的addon.TUNING
local ICON_SIZE = addon.TUNING.iconSize
local TEXT_REFRESH = addon.TUNING.textRefresh
local AURA_SCAN_MAX = addon.TUNING.auraScanMax
local floor = floor
local GetTime = GetTime
local type = type
local GameTooltip = GameTooltip
local pairs = pairs
local ipairs = ipairs
local strtrim = strtrim
local strupper = strupper
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local tinsert = tinsert
local C_UnitAuras = C_UnitAuras

local L = addon.L
local templates = {}
addon.templates = templates

local function Button_Call(self, method, ...)
	local func = self[method]
	if type(func) == "function" then
		return func(self, ...)
	end
end

local function Button_UpdateText(self)
	local font, expires, duration = self.text, self.expires, self.duration
	if not duration or duration < 1 then
		return
	end

	local timeLeft
	if expires then
		timeLeft = floor(expires - GetTime() + 0.5)
		if timeLeft <= 0 then
			timeLeft = nil
		end
	end

	if font.timeLeft ~= timeLeft then
		font.timeLeft = timeLeft
		if timeLeft then
			local r, g, b = addon:GetGradientColor(timeLeft, duration)
			font:SetTextColor(r, g, b)
			font:SetFormattedText("%d:%02d", timeLeft / 60, timeLeft % 60)
		else
			font:SetText()
		end
	end
end

local function Button_InvokeMethod(self, method, ...)
	local hook = self.prehookList[method]
	if hook then
		for func in next, hook do
			pcall(func, self, ...)
		end
	end
	Button_Call(self, method, ...)
end

local function Button_OnTooltipTitle(self, tooltip, spell1, spell2)
	local title
	if spell1 and spell2 then
		title = spell1.." / "..spell2
	elseif spell1 or spell2 then
		title = spell1 or spell2
	else
		title = self.title
	end
	tooltip:AddLine(title)
end

local function Button_OnTooltipLeftText(self, tooltip, spell)
	if spell then
		tooltip:AddLine(L["left click"]..(spell or self.title), 1, 1, 1, 1)
	end
end

local function Button_UpdateTooltip(self)
	if not GameTooltip:IsOwned(self) then
		return
	end

	GameTooltip:ClearLines()
	local spell1, spell2 = self.spell, self.spell2

	Button_Call(self, "OnTooltipTitle", GameTooltip, spell1, spell2)
	Button_Call(self, "OnTooltipText", GameTooltip, spell1, spell2)

	Button_Call(self, "OnTooltipLeftText", GameTooltip, spell1, spell2)
	if self:HasFlag("DUAL") then
		Button_Call(self, "OnTooltipRightText", GameTooltip, spell1, spell2)
	end
	Button_Call(self, "OnTooltipScrollText", GameTooltip, spell1, spell2)

	Button_Call(self, "OnTooltipBottomText", GameTooltip, spell1, spell2)
	GameTooltip:Show()
end

local function Button_UpdateStatus(self)
	self.icon.border:Show()
	self.icon.icon:SetVertexColor(1,1,1)
	if self.status == "Y" then
		self.icon.border:SetVertexColor(1, 1, 0)
	elseif self.status == "G" then
		self.icon.border:SetVertexColor(0, .9, 0)
	elseif self.status == "R" then
		self.icon.icon:SetVertexColor(1, 0.3, 0.1)
		self.icon.border:Hide()
	elseif self.status == "U" then
		-- 光环读不到: 灰框, 和"有/缺/全无"分开
		self.icon.border:SetVertexColor(0.3, 0.3, 0.3)
	else
		self.icon.border:Hide()
	end
end

-- 主框是安全框体, StartMoving/StopMovingOrSizing战斗中会被拦: 战斗里不开始拖;
-- 脱战前开始拖、战斗中松手的, 记下来脱战再停(Registry.lua ApplyPendingButtonStates)
local function Button_OnDragStart(self)
	if not addon:GetSetting("lock") and not InCombatLockdown() then
		addon.frame:StartMoving()
		addon.frameDragging = true
	end
end

local function Button_OnDragStop(self)
	if not addon.frameDragging then return end
	if InCombatLockdown() then
		addon.pendingDragStop = true
		return
	end
	addon.frameDragging = nil
	local frame = addon.frame
	frame:StopMovingOrSizing()
	-- 显式存档(暴雪自带的SetUserPlaced是账号级, 控制不了作用域)
	local point, _, relativePoint, x, y = frame:GetPoint(1)
	addon:SavePosition("framePos", point, relativePoint, x, y)
end

local function Button_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	self:UpdateTooltip()
end

local function Button_OnLeave(self)
	GameTooltip:Hide()
end

local function Button_UpdateTimer(self)
	self.status, self.expires = Button_Call(self, "OnUpdateTimer", self.spell, self.spell2)
	self:UpdateStatus()
	self:UpdateText()
end

local function Button_OnUpdateTimer(self, spell)
	-- 默认判断: 自己身上有没有这个buff。读不到时只有PLAYER_AURA按钮给U;
	-- 别的按钮(传送门/控制/召唤这类)技能本身不是自己身上的buff, 读不到照旧无边框, 不能挂灰框
	local expires, _, unknown = addon:QueryUnitBuff("player", spell)
	if expires then
		return "G", expires
	end
	if unknown and self:HasFlag("PLAYER_AURA") then
		return "U"
	end
	return "NONE"
end

local function Button_OnEvent(self, event, ...)
	local func = self[event]
	if func then
		func(self, ...)
	end
end

local function Button_OnUpdate(self, elapsed)
	self.updateElapsed = (self.updateElapsed or 0) + elapsed
	if self.updateElapsed > TEXT_REFRESH then
		self.updateElapsed = 0
		Button_UpdateText(self)
		Button_Call(self, "OnTick")
	end
end

local function GetSpellData(self, data, ...)
	if type(data) == "number" then
		local id = data
		data = self.spellCache[id]
		if not data then
			data = addon:BuildSpellList(nil, id, ...)
			self.spellCache[id] = data
		end
	end
	return type(data) == "table" and data or nil
end

local function Button_SetSpell(self, data, ...)
	data = GetSpellData(self, data, ...)
	self.spell = data and data.spell
	self.conflicts = data and data.conflicts
	self.conflictsById = data and data.conflictsById
	self.icon:SetSpell(data)
	self:UpdateTooltip()
	self:UpdateTimer()
end

local function Button_SetSpell2(self, data, ...)
	data = GetSpellData(self, data, ...)
	self.spell2 = data and data.spell
	self.icon2:SetSpell(data)
	self:UpdateTooltip()
	self:UpdateTimer()
end

local function Button_UpdateSpell(self)
	Button_SetSpell(self, self.icon.data)
end

local function Button_UpdateSpell2(self)
	Button_SetSpell2(self, self.icon2.data)
end

local function Button_IsConflict(self, spell)
	return self.conflicts and self.conflicts[spell]
end

local function Button_HasFlag(self, flag)
	return self.flagList[flag]
end

local function Button_CompareAura(self, aura)
	return aura and (aura == self.auraName or aura == self.spell or Button_IsConflict(self, aura))
end

-- 玩家单查GetPlayerAuraBySpellID, 其他单位一次循环; 同时匹配主buff和冲突buff, 不扫两遍
local function SafeNum(v, default)
	if issecretvalue and issecretvalue(v) then
		return default
	end
	return v ~= nil and v or default
end

-- 光环受限时: 主buff、冲突buff各按法术三态查; 都没找到且其中有读不到的, 第5个返回值给true
local function FindAuraRestricted(self, unit, spellID, mine)
	local unknown
	if spellID then
		local expires, count, secret = addon:QueryUnitBuff(unit, spellID, mine)
		if expires then
			return expires, count
		end
		unknown = secret
	end
	local conflictsById = self.conflictsById
	if conflictsById then
		for cid in pairs(conflictsById) do
			local expires, count, secret = addon:QueryUnitBuff(unit, cid, mine)
			if expires then
				local info = C_Spell.GetSpellInfo(cid)
				return expires, count, cid, info and info.iconID
			end
			if secret then
				unknown = true
			end
		end
	end
	if unknown then
		return nil, nil, nil, nil, true
	end
end

local function Button_FindAura(self, unit, mine)
	if not unit then return end

	local spellID = addon:ResolveSpellID(self.auraName or self.spell)
	if addon:AreAurasRestricted() then
		return FindAuraRestricted(self, unit, spellID, mine)
	end
	local conflictsById = self.conflictsById

	if unit == "player" then
		if spellID then
			local expires, count = addon:GetUnitBuffTimer("player", spellID, mine)
			if expires then
				return expires, count
			end
		end
		if not conflictsById then return end
		-- 主buff没查到, 只扫冲突buff
		for i = 1, AURA_SCAN_MAX do
			local auraData = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
			if not auraData then break end
			local auraSpellId = auraData.spellId
			if issecretvalue and issecretvalue(auraSpellId) then
				auraSpellId = nil
			else
				auraSpellId = tonumber(auraSpellId)
			end
			if auraSpellId and conflictsById[auraSpellId] then
				local sourceUnit = auraData.sourceUnit
				if not mine or (type(sourceUnit) == "string" and not (issecretvalue and issecretvalue(sourceUnit)) and sourceUnit == "player") then
					local icon = auraData.icon
					if issecretvalue and issecretvalue(icon) then icon = nil end
					return SafeNum(auraData.expirationTime, 0), SafeNum(auraData.applications, 1), auraSpellId, icon
				end
			end
		end
		return
	end

	for i = 1, AURA_SCAN_MAX do
		local auraData = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
		if not auraData then break end
		local auraSpellId = auraData.spellId
		if issecretvalue and issecretvalue(auraSpellId) then
			auraSpellId = nil
		else
			auraSpellId = tonumber(auraSpellId)
		end
		if auraSpellId and ((spellID and auraSpellId == spellID) or (conflictsById and conflictsById[auraSpellId])) then
			local sourceUnit = auraData.sourceUnit
			if not mine or (type(sourceUnit) == "string" and not (issecretvalue and issecretvalue(sourceUnit)) and sourceUnit == "player") then
				if spellID and auraSpellId == spellID then
					return SafeNum(auraData.expirationTime, 0), SafeNum(auraData.applications, 1)
				end
				local icon = auraData.icon
				if issecretvalue and issecretvalue(icon) then icon = nil end
				return SafeNum(auraData.expirationTime, 0), SafeNum(auraData.applications, 1), auraSpellId, icon
			end
		end
	end
end

local function Button_OnEnable(self)
	-- 禁用期间NotifyButtons会整条跳过这个按钮, 那段刷新得在这里补:
	-- 不补的话图标、滚轮序号和左键绑的技能要重载才回来
	local wasDisabled = self:GetAttribute("disabled")
	self:SetAttribute("disabled", nil)
	if type(self.OnValidate) ~= "function" or self:OnValidate() then
		self:Show()
	end
	Button_InvokeMethod(self, "OnEnable", InCombatLockdown())
	if wasDisabled and not InCombatLockdown() then
		-- 先重建可滚轮列表(会把序号拨回1), 再把存档里的序号装回去
		Button_InvokeMethod(self, "OnSpellUpdate", false)
		Button_InvokeMethod(self, "OnTalentSwitch")
	end
end

local function Button_OnDisable(self)
	self:SetAttribute("disabled", 1)
	self:UnregisterAllEvents()
	self:Hide()
	Button_InvokeMethod(self, "OnDisable", InCombatLockdown())
end

local function Button_HookMethod(self, method, func)
	if type(method) == "string" and type(func) == "function" then
		local hook = self.prehookList[method]
		if not hook then
			hook = {}
			self.prehookList[method] = hook
		end
		hook[func] = true
	end
end

local function Button_SetConflictIcon(self, icon)
	self.icon2:SetIcon(icon)
	if icon then
		self.icon2:SetAlpha(0.4)
	end
end

local function Button_UpdateButton_163(self)
	local growth = addon:GetSetting("growh") and 'RIGHT' or 'DOWN'
	local gap = addon:GetSetting("gap")
	-- 按钮尺寸: 10.0之后固定, 不再跟设置走
	local iconsize = ICON_SIZE

	self:SetAttribute('x-growth', growth)
	self:SetAttribute('x-gap', gap)

	self.icon:SetSize(iconsize, iconsize)
	self.icon.border:SetSize(iconsize * 62 / 36, iconsize * 62 / 36)
	self.icon.icon:SetSize(iconsize, iconsize)
	self:SetSize(iconsize, iconsize)

	return self:Execute(string.format([[ self:RunAttribute(%q) ]], self:IsShown() and '_onshow' or '_onhide'))
end

local noop = function() end
-- 没有第二图标的按钮用这个空壳顶着: 调它的任何方法都是空操作; __index只返回noop, 不往表里写键
local fake_icon2 = setmetatable({}, {
	__index = function(t, i)
		return noop
	end,
})

-- 模板有依赖(data.others), 先装依赖再装自己; 同一个模板只装一次
local function ApplyButtonTemplate(button, flagList, flag, applied)
	if applied[flag] then return end
	applied[flag] = true
	local data = templates.GetRegisteredTemplate(flag)
	if not data then return end
	for other in pairs(data.others) do
		if flagList[other] then
			ApplyButtonTemplate(button, flagList, other, applied)
		end
	end
	data.func(button)
end

local lastButton
function templates.CreateActionButton(key, category, title, duration, ...)
	if type(key) ~= "string" or addon:GetButton(key) then
		return
	end

	if type(category) == "number" then
		local spell = C_Spell.GetSpellInfo(category)
		category = spell and spell.name
	end

	if type(category) ~= "string" then
		return
	end

	if type(title) ~= "string" then
		title = category
	end

	local button = CreateFrame("Button", addon.frame:GetName().."Button"..key, addon.frame,
		"SecureActionButtonTemplate,SecureHandlerMouseWheelTemplate,SecureHandlerStateTemplate,SecureHandlerShowHideTemplate,SecureHandlerMouseUpDownTemplate")
	button:RegisterForClicks("AnyDown", "AnyUp")
	button.key, button.category, button.title = key, category, title
	button.duration = type(duration) == "number" and duration > 0 and duration or nil
	button.triggerdList = {}
	button.prehookList = {}
	button.spellCache = {}

	if lastButton then
		button:SetFrameRef("anchorButton", lastButton)
		lastButton:SetFrameRef('banchorButton', button)
	end
	lastButton = button

	button:SetSize(ICON_SIZE, ICON_SIZE)
	button:SetScale(1)

	button:RegisterForDrag("LeftButton")
	button:SetScript("OnDragStart", Button_OnDragStart)
	button:SetScript("OnDragStop", Button_OnDragStop)

	button.icon = templates.CreateIconFrame(button)
	button.icon:SetPoint("LEFT", 4, 0)

	button.icon2 = fake_icon2

	button.text = button.icon:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmallRight")
	button.text:SetPoint('TOP', 0, -1)
	button.text:SetJustifyH'CENTER'
	button.text:SetFont(STANDARD_TEXT_FONT, 12, 'OUTLINE')

	button:SetScript("OnUpdate", Button_OnUpdate)
	button:SetScript("OnEnable", Button_OnEnable)
	button:SetScript("OnDisable", Button_OnDisable)
	button:SetScript("OnEvent", Button_OnEvent)
	button:SetScript("OnEnter", Button_OnEnter)
	button:SetScript("OnLeave", Button_OnLeave)
	button:HookScript("OnShow", Button_UpdateTimer)

	button:SetAttribute("_onshow", [[
		local anchor = self:GetFrameRef("anchorButton")
		local growth = self:GetAttribute("x-growth")
		local gap = self:GetAttribute("x-gap")
		self:ClearAllPoints()

		local has_anchor = false
		if anchor then
			while anchor and not anchor:IsShown() do
				anchor = anchor:GetFrameRef'anchorButton'
			end
			if anchor and anchor:IsShown() then
				if growth == 'RIGHT' then
					self:SetPoint('LEFT', anchor, 'RIGHT', gap, 0)
				else
					self:SetPoint("TOP", anchor, "BOTTOM", 0, -gap)
				end
				has_anchor = true
			end
		end

		if not has_anchor then
			self:SetPoint('CENTER', self:GetParent())
		end

		local b = self:GetFrameRef('banchorButton')
		while b and not b:IsShown() do
			b = b:GetFrameRef'banchorButton'
		end
		if b and b:IsShown() then
			b:ClearAllPoints()
			if growth == 'RIGHT' then
				b:SetPoint('LEFT', self, 'RIGHT', gap, 0)
			else
				b:SetPoint('TOP', self, 'BOTTOM', 0, -gap)
			end
		end
	]])

	button:SetAttribute("_onhide", [[
		local growth = self:GetAttribute'x-growth'
		local gap = self:GetAttribute'x-gap'
		local anchor = self:GetFrameRef("anchorButton")
		while anchor and not anchor:IsShown() do
			anchor = anchor:GetFrameRef'anchorButton'
		end

		local b = self:GetFrameRef'banchorButton'
		while b and not b:IsShown() do
			b = b:GetFrameRef'banchorButton'
		end

		if anchor and b then
			b:ClearAllPoints()
			if growth == 'RIGHT' then
				b:SetPoint('LEFT', anchor, 'RIGHT', gap, 0)
			else
				b:SetPoint('TOP', anchor, 'BOTTOM', 0, -gap)
			end
		elseif b then
			b:ClearAllPoints()
			b:SetPoint('CENTER', self:GetParent())
		end
	]])

	button.Call = Button_Call
	button.HookMethod = Button_HookMethod
	button.InvokeMethod = Button_InvokeMethod
	button.HasFlag = Button_HasFlag
	button.SetSpell = Button_SetSpell
	button.SetSpell2 = Button_SetSpell2
	button.UpdateSpell = Button_UpdateSpell
	button.SetConflictIcon = Button_SetConflictIcon
	button.UpdateSpell2 = Button_UpdateSpell2
	button.UpdateTimer = Button_UpdateTimer
	button.OnUpdateTimer = Button_OnUpdateTimer
	button.OnPlayerPet = Button_UpdateTimer
	button.IsConflict = Button_IsConflict
	button.CompareAura = Button_CompareAura
	button.FindAura = Button_FindAura
	button.UpdateStatus = Button_UpdateStatus
	button.UpdateText = Button_UpdateText
	button.UpdateTooltip = Button_UpdateTooltip
	button.OnTooltipTitle = Button_OnTooltipTitle
	button.OnTooltipLeftText = Button_OnTooltipLeftText
	button.OnEnterWorld = Button_UpdateTimer
	button.SetScrollable = templates.SetButtonScrollable
	button.SetFlyProtect = templates.SetButtonFlyProtect
	button.RequireSpell = templates.ButtonRequireSpell
	button.RequireItem = templates.ButtonRequireItem
	button.RequireGroup = templates.ButtonRequireGroup
	button.RequireGroupSpell = templates.ButtonRequireGroupSpell

	button.flagList = templates.ParseFlags(...)
	local appliedTemplates = {}
	for flag in pairs(button.flagList) do
		ApplyButtonTemplate(button, button.flagList, flag, appliedTemplates)
	end

	button.__163_UpdateButton = Button_UpdateButton_163
	button:__163_UpdateButton()

	return button
end

function addon:RefreshLiteBuffs()
	if InCombatLockdown() then
		U1Message("戰鬥中不能應用此設置, 請脫戰後重試")
		return
	end
	for _, button in next, self.actionButtons do
		button:__163_UpdateButton()
	end
end

----------------------------------------------
-- Flag handlers
----------------------------------------------

local function NormalizeFlag(flag)
	if type(flag) == "string" then
		flag = strtrim(strupper(flag))
		if flag ~= "" then
			return flag
		end
	end
end

function templates.ParseFlags(...)
	local flagList = {}
	for i = 1, select("#", ...) do
		local flag = NormalizeFlag(select(i, ...))
		local data = templates.GetRegisteredTemplate(flag)
		if data then
			flagList[flag] = 1
			for other in pairs(data.others) do
				flagList[other] = 1
			end
		end
	end
	return flagList
end

local regTemplates = {}

function templates.RegisterTemplate(flag, func, ...)
	if type(flag) == "string" and type(func) == "function" then
		flag = NormalizeFlag(flag)
		if not flag then return end

		local data = { func = func, others = {} }
		regTemplates[flag] = data

		for i = 1, select("#", ...) do
			local other = NormalizeFlag(select(i, ...))
			if other then
				data.others[other] = 1
			end
		end
	end
end

function templates.GetRegisteredTemplate(flag)
	return regTemplates[NormalizeFlag(flag)]
end

----------------------------------------------
-- Embeds simple templates
----------------------------------------------

local function Button_OnTooltipRightText(self, tooltip, _, spell)
	if spell then
		tooltip:AddLine(L["right click"]..spell, 1, 1, 1, 1)
	end
end

templates.RegisterTemplate("DUAL", function(button)
	button:RegisterForClicks("AnyUp", "AnyDown")
	button.OnTooltipRightText = Button_OnTooltipRightText
end)

templates.RegisterTemplate("PLAYER_AURA", function(button)
	button.OnPlayerAura = Button_UpdateTimer
end)