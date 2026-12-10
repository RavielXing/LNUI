local addonName, ns = ...
SpellAlertTimerDB = SpellAlertTimerDB or {}
SpellAlertTimerDB.scale = SpellAlertTimerDB.scale or 30
SpellAlertTimerDB.hOffset = SpellAlertTimerDB.hOffset or 15--lnui
SpellAlertTimerDB.vOffset = SpellAlertTimerDB.vOffset or 5
SpellAlertTimerDB.outline = SpellAlertTimerDB.outline or "OUTLINE"
SpellAlertTimerDB.font = SpellAlertTimerDB.font or STANDARD_TEXT_FONT
local dbLoader = CreateFrame("Frame")
dbLoader:RegisterEvent("ADDON_LOADED")
dbLoader:SetScript("OnEvent", function(self, _, addonName)
	if addonName ~= "SpellAlertTimer" then return end
	self:UnregisterEvent("ADDON_LOADED")
	SpellAlertTimerDB = SpellAlertTimerDB or {}
	if not SpellAlertTimerDB.scale then SpellAlertTimerDB.scale = 30 end
	if not SpellAlertTimerDB.hOffset then SpellAlertTimerDB.hOffset = 5 end
	if not SpellAlertTimerDB.vOffset then SpellAlertTimerDB.vOffset = 5 end
	if not SpellAlertTimerDB.outline then SpellAlertTimerDB.outline = "OUTLINE" end
	if not SpellAlertTimerDB.font then SpellAlertTimerDB.font = STANDARD_TEXT_FONT end
end)

local isCN = GetLocale():match("^zh")
local L = isCN and {
	title = "倒计时文本尺寸",
	fontTitle = "倒计时文本字体",
	fontStandard = "默认",
	fontDamage = "伤害",
	fontTip = "选择倒计时文字使用的字体（标准/伤害或 LSM 字体库）",
	outlineTitle = "倒计时文本描边",
	outlineNone = "无",
	outlineThin = "细",
	outlineThick = "粗",
	hOffsetTitle = "水平偏移",
	vOffsetTitle = "垂直偏移",
	debugTitle = "调试模式",
	debugTip = "勾选后在聊天框打印每个法术警报的 ID-位置-尺寸",
	combatHint = "战斗中/M+等秘密环境修改不生效,离开后自动生效",
	openAfterCombat = "|cffff8c00SpellAlertTimer|r 设置界面将在脱战后打开",
} or {
	title = "Countdown Text Scale",
	fontTitle = "Countdown Text Font",
	fontStandard = "Default",
	fontDamage = "Damage",
	fontTip = "Select the font used for countdown text (standard/damage or LSM fonts)",
	outlineTitle = "Countdown Text Outline",
	outlineNone = "None",
	outlineThin = "Thin",
	outlineThick = "Thick",
	hOffsetTitle = "Horizontal Offset",
	vOffsetTitle = "Vertical Offset",
	debugTitle = "Debug Mode",
	debugTip = "Print the spellID-position-scale of each spell alert to chat when checked",
	combatHint = "Changes won't take effect in secret environments (e.g. combat/M+); they apply automatically after leaving",
	openAfterCombat = "|cffff8c00SpellAlertTimer|r settings will open after leaving combat",
}

function ns.LazyBuild(frame, builder)
	local built = false
	frame:HookScript("OnShow", function()
		if built then return end
		built = true
		builder()
	end)
end

ns.Fonts = ns.Fonts or {}
ns.Fonts[L.fontStandard] = STANDARD_TEXT_FONT
ns.Fonts[L.fontDamage] = DAMAGE_TEXT_FONT
EventRegistry:RegisterFrameEventAndCallback("PLAYER_ENTERING_WORLD", function(self, ...)
	EventRegistry:UnregisterFrameEventAndCallback("PLAYER_ENTERING_WORLD", self)

	if LibStub and LibStub("LibSharedMedia-3.0", true) then
		for key, value in pairs(LibStub("LibSharedMedia-3.0"):HashTable("font")) do
			local isDup = false

			for _, f in pairs(ns.Fonts) do
				if f == value then isDup = true break end
			end

			if not isDup then
				ns.Fonts[key] = value
			end
		end
	end
end)

function ns.GetEffectiveFont()
	local dbFont = SpellAlertTimerDB.font

	if dbFont then
		for _, f in pairs(ns.Fonts) do
			if f == dbFont then return dbFont end
		end
	end

	return STANDARD_TEXT_FONT
end

local SATPanel = CreateFrame("Frame", "SpellAlertTimerOptionsPanel", UIParent)
local category = Settings.RegisterCanvasLayoutCategory(SATPanel, "SpellAlertTimer")
Settings.RegisterAddOnCategory(category)
ns.LazyBuild(SATPanel, function()
	local name = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	name:SetPoint("TOPLEFT", 16, -16)
	name:SetFontHeight(33)
	name:SetText("|cffff8c00SpellAlertTimer|r")
	local divider = SATPanel:CreateTexture(nil, "ARTWORK")
	divider:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -10)
	divider:SetPoint("TOPRIGHT", SATPanel, "TOPRIGHT", -16, -10)
	divider:SetHeight(1)
	divider:SetColorTexture(1, 1, 1, 0.3)
	local version = C_AddOns.GetAddOnMetadata("SpellAlertTimer", "Version")
	local versionText = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	versionText:SetPoint("BOTTOMRIGHT", divider, "TOPRIGHT", 0, 3)
	versionText:SetTextColor(0.8, 0.8, 0.8)
	versionText:SetText(version or "")
	local rowY = -40

	local function CreateSliderRow(title, value, min, max, step, onChanged, formatter)
		local label = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		label:SetPoint("TOPLEFT", divider, "TOPLEFT", 0, rowY)
		rowY = rowY - 40
		label:SetText(title)
		local slider = CreateFrame("Slider", nil, SATPanel, "MinimalSliderWithSteppersTemplate")
		slider:SetPoint("LEFT", label, "LEFT", 200, 0)
		slider:SetSize(220, 20)
		slider:Init(value, min, max, (max - min) / step)
		local valueText = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		valueText:SetPoint("LEFT", slider, "RIGHT", 10, 0)
		valueText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
		valueText:SetTextColor(1, 1, 1)
		valueText:SetText(tostring(value))
		slider:RegisterCallback("OnValueChanged", function(self, v)
			v = floor(v)
			valueText:SetText(formatter and formatter(v) or tostring(v))
			if onChanged then onChanged(v) end
		end)

		local row = { slider = slider }

		function row:SetValue(v)
			v = floor(v)
			slider:SetValue(v)
			valueText:SetText(formatter and formatter(v) or tostring(v))
		end

		return row
	end

	local opacityInit = floor((tonumber(C_CVar.GetCVar("spellActivationOverlayOpacity")) or 0.65) * 100)
	local opacityRow = CreateSliderRow(SPELL_ALERT_OPACITY, opacityInit, 0, 100, 1, function(value)
		C_CVar.SetCVar("spellActivationOverlayOpacity", value / 100)
	end)

	Settings.SetOnValueChangedCallback("spellActivationOverlayOpacity", function(_, _, value)
		opacityRow:SetValue((tonumber(value) or 0) * 100)
	end)

	local function AddToolTip(frame, text, anchor)
		text = text or L.combatHint
		anchor = anchor or "ANCHOR_TOP"
		frame:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, anchor)
			GameTooltip:SetText(text, 1, 1, 1)
			GameTooltip:Show()
		end)

		frame:HookScript("OnLeave", function()
			GameTooltip:Hide()
		end)
	end

	local fontLabel = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	fontLabel:SetPoint("TOPLEFT", divider, "TOPLEFT", 0, rowY)
	fontLabel:SetText(L.fontTitle)
	local effectiveFont = ns.GetEffectiveFont()
	local fontOrdered = {}

	for name, file in pairs(ns.Fonts) do
		table.insert(fontOrdered, { name, file })
	end

	local fontDropdown = CreateFrame("DropdownButton", nil, SATPanel, "WowStyle1DropdownTemplate")
	fontDropdown:SetPoint("LEFT", fontLabel, "LEFT", 200, 0)
	fontDropdown:SetWidth(205)

	local function FontIsSelected(value)
		return value == effectiveFont
	end

	local function FontSetSelected(value)
		SpellAlertTimerDB.font = value
		effectiveFont = value
		ns.ApplyCDStyle()
	end

	MenuUtil.CreateRadioMenu(fontDropdown, FontIsSelected, FontSetSelected, unpack(fontOrdered))
	AddToolTip(fontDropdown, L.fontTip)
	rowY = rowY - 40
	local outlineLabel = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	outlineLabel:SetPoint("TOPLEFT", divider, "TOPLEFT", 0, rowY)
	outlineLabel:SetText(L.outlineTitle)
	local outlineButton = CreateFrame("Button", nil, SATPanel, "UIPanelButtonTemplate")
	outlineButton:SetPoint("LEFT", outlineLabel, "LEFT", 205, 0)
	outlineButton:SetSize(205, 24)
	local outlineOptions = {
		{ value = "", label = L.outlineNone },
		{ value = "OUTLINE", label = L.outlineThin },
		{ value = "THICKOUTLINE", label = L.outlineThick },
	}
	local outlineIdx = 1

	for i, opt in ipairs(outlineOptions) do
		if opt.value == (SpellAlertTimerDB.outline or "OUTLINE") then outlineIdx = i end
	end

	local function RefreshOutlineButton()
		outlineButton:SetText(outlineOptions[outlineIdx].label)
	end

	outlineButton:SetScript("OnClick", function()
		outlineIdx = outlineIdx % #outlineOptions + 1
		SpellAlertTimerDB.outline = outlineOptions[outlineIdx].value
		RefreshOutlineButton()
		ns.ApplyCDStyle()
	end)

	AddToolTip(outlineButton)
	RefreshOutlineButton()
	rowY = rowY - 40
	local scaleRow = CreateSliderRow(L.title, SpellAlertTimerDB.scale, 10, 80, 1, function(value)
		SpellAlertTimerDB.scale = value
		ns.ApplyCDStyle()
	end)

	local innerSlider = scaleRow.slider.Slider or scaleRow.slider
	AddToolTip(innerSlider)
	CreateSliderRow(L.hOffsetTitle, SpellAlertTimerDB.hOffset, -25, 25, 1, function(value)
		SpellAlertTimerDB.hOffset = value

		if ns and ns.UpdateOffset and not InCombatLockdown() then
			ns.UpdateOffset(value)
		end
	end)

	CreateSliderRow(L.vOffsetTitle, SpellAlertTimerDB.vOffset, -25, 25, 1, function(value)
		SpellAlertTimerDB.vOffset = value

		if ns and ns.UpdateOffset and not InCombatLockdown() then
			ns.UpdateOffset(value)
		end
	end)

	local debugLabel = SATPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	debugLabel:SetPoint("TOPLEFT", divider, "TOPLEFT", 0, rowY)
	debugLabel:SetText(L.debugTitle)
	local debugCheck = CreateFrame("CheckButton", nil, SATPanel, "UICheckButtonTemplate")
	debugCheck:SetPoint("LEFT", debugLabel, "LEFT", 200, 0)
	debugCheck:SetChecked(false)
	debugCheck:HookScript("OnClick", function(self)
		if ns then ns.Debug = self:GetChecked() end
	end)

	AddToolTip(debugCheck, L.debugTip, "ANCHOR_RIGHT")
end)

SLASH_SAT1 = "/sat"

SlashCmdList["SAT"] = function()

	if InCombatLockdown() then
		print(L.openAfterCombat)
		EventRegistry:RegisterFrameEventAndCallback("PLAYER_REGEN_ENABLED", function(ownerID)
			EventRegistry:UnregisterFrameEventAndCallback("PLAYER_REGEN_ENABLED", ownerID)
			Settings.OpenToCategory(category:GetID())
		end)
	else
		Settings.OpenToCategory(category:GetID())
	end
end