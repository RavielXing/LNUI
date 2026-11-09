
local min, max, floor = min, max, floor
local tostring, tonumber, strtrim, format = tostring, tonumber, strtrim, format
local CreateFrame, GameTooltip = CreateFrame, GameTooltip
local time, tinsert = time, tinsert

local addon = WhisperPop
local L = addon.L

local NGA_FEEDBACK_URL = "https://nga.178.com/read.php?tid=46740208"
local NAV_W = 118
local SCROLLBAR_RESERVE = 16
local LEFT = 4
local INDENT = 22
local GAP = 6
local ROW_H = 26
local SLIDER_H = 50
local CHILD_W = 400
local SCROLL_BOTTOM_PAD = 12

local function HasNga()
	local nga = L["desc nga feedback"]
	return nga ~= nil and nga ~= ""
end

local function EnsureSettingsUILoaded()
	if Settings or not C_AddOns or not C_AddOns.LoadAddOn then
		return
	end
	for _, name in ipairs({ "Blizzard_SharedXML", "Blizzard_Settings_Shared", "Blizzard_Settings" }) do
		if not C_AddOns.IsAddOnLoaded(name) then
			pcall(C_AddOns.LoadAddOn, name)
		end
		if Settings then
			return
		end
	end
end

EnsureSettingsUILoaded()
local useSettingsFrame = false
local panel
do
	local ok, fr = pcall(CreateFrame, "Frame", "WhisperPopOptionFrame", UIParent, "SettingsFrameTemplate")
	if ok and fr then
		panel = fr
		useSettingsFrame = true
	end
end
if not useSettingsFrame then
	panel = CreateFrame("Frame", "WhisperPopOptionFrame", UIParent, "BackdropTemplate")
	panel:SetBackdrop({
		bgFile = addon.BACKGROUND,
		edgeFile = addon.BORDER,
		tile = true, tileSize = 16, edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	panel:SetBackdropBorderColor(0.75, 0.75, 0.75, 0.9)
end
panel:Hide()
panel:SetSize(580, 500)
addon.optionFrame = panel

local titleText = L["title"]
if type(addon.version) == "string" and addon.version ~= "" then
	titleText = titleText .. " " .. addon.version
end
local INSET_L, INSET_R, INSET_B, NAV_TOP
if useSettingsFrame then
	INSET_L, INSET_R, INSET_B, NAV_TOP = 18, 14, 28, -54
	if panel.Bg then
		panel.Bg:Hide()
	end
	local rock = panel:CreateTexture(nil, "BACKGROUND", nil, -8)
	rock:SetPoint("TOPLEFT", 7, -18)
	rock:SetPoint("BOTTOMRIGHT", -3, 3)
	rock:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock")
	rock:SetHorizTile(true)
	rock:SetVertTile(true)
	local t = panel.NineSlice and panel.NineSlice.Text
	if t then
		t:ClearAllPoints()
		t:SetPoint("TOP", panel.NineSlice, 0, -5)
		t:SetPoint("LEFT", panel.NineSlice, 24, 0)
		t:SetPoint("RIGHT", panel.NineSlice, -24, 0)
		t:SetText(titleText)
		panel.title = t
	end
else
	INSET_L, INSET_R, INSET_B, NAV_TOP = 12, 14, 12, -30
	local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	title:SetPoint("TOP", 0, -8)
	title:SetText(titleText)
	panel.title = title
end

local baseLvl = panel:GetFrameLevel() + 20

local nav = CreateFrame("Frame", nil, panel)
nav:SetFrameLevel(baseLvl)
nav:SetWidth(NAV_W)
nav:SetPoint("TOPLEFT", INSET_L, NAV_TOP)
nav:SetPoint("BOTTOMLEFT", INSET_L, INSET_B)
local navDiv = panel:CreateTexture(nil, "ARTWORK")
navDiv:SetColorTexture(0.4, 0.4, 0.4, 0.5)
navDiv:SetWidth(1)
navDiv:SetPoint("TOPLEFT", nav, "TOPRIGHT", 6, 0)
navDiv:SetPoint("BOTTOMLEFT", nav, "BOTTOMRIGHT", 6, 0)

local content = CreateFrame("Frame", nil, panel)
content:SetFrameLevel(baseLvl + 1)
content:SetPoint("TOPLEFT", nav, "TOPRIGHT", 14, 0)
content:SetPoint("BOTTOMRIGHT", -INSET_R, INSET_B)

local pages, navButtons, currentPage = {}, {}, nil

local function SelectPage(id)
	currentPage = id
	for k, pg in pairs(pages) do
		if k == id then pg:Show() else pg:Hide() end
	end
	for _, b in ipairs(navButtons) do
		if b.pageId == id then b:LockHighlight() else b:UnlockHighlight() end
	end
end

local function MakeNav(id, text, y)
	local b = CreateFrame("Button", nil, nav)
	b:SetSize(NAV_W - 4, 18)
	b:SetPoint("TOPLEFT", 1, y)
	b.pageId = id
	local fs = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	fs:SetPoint("LEFT", 6, 0)
	fs:SetText(text)
	b:SetFontString(fs)
	local hi = b:CreateTexture(nil, "HIGHLIGHT")
	hi:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
	hi:SetBlendMode("ADD")
	hi:SetPoint("TOPLEFT", 0, 1)
	hi:SetPoint("BOTTOMRIGHT", 0, 1)
	hi:SetVertexColor(0.196, 0.388, 0.8)
	b:SetHighlightTexture(hi)
	b:SetScript("OnClick", function() SelectPage(id) end)
	navButtons[#navButtons + 1] = b
end

MakeNav("general", L["opt nav general"], -2)
MakeNav("window", L["opt nav window appearance"], -22)
if HasNga() then
	MakeNav("about", L["opt nav about"], -42)
end


local function PlaceBelow(frame, relative, x, extraGap)
	local rx = (relative and relative._wpX) or LEFT
	local nx = x or LEFT
	frame._wpX = nx
	if relative then
		frame:SetPoint("TOPLEFT", relative, "BOTTOMLEFT", nx - rx, -(extraGap or GAP))
	else
		frame:SetPoint("TOPLEFT", nx, -4)
	end
end

local function MakePage(id)
	local scroll = CreateFrame("ScrollFrame", nil, content, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT")
	scroll:SetPoint("BOTTOMRIGHT", -SCROLLBAR_RESERVE, 0)
	scroll:Hide()
	if scroll.ScrollBar and scroll.ScrollBar.SetHideIfUnscrollable then
		scroll.ScrollBar:SetHideIfUnscrollable(true)
	elseif scroll.scrollBarHideable ~= nil then
		scroll.scrollBarHideable = true
	end
	local child = CreateFrame("Frame", nil, scroll)
	child:SetSize(CHILD_W, 1)
	scroll:SetScrollChild(child)
	pages[id] = scroll
	return child
end

local function FitScrollPage(pageId, bottom)
	local scroll = pages[pageId]
	if not scroll or not bottom then
		return
	end
	local child = scroll:GetScrollChild()
	child._wpBottom = bottom
	local function fit()
		local last = child._wpBottom
		if not last then
			return
		end
		local top, bot = child:GetTop(), last:GetBottom()
		if not top or not bot then
			return
		end
		local h = top - bot + SCROLL_BOTTOM_PAD
		if h < 1 then
			h = 1
		end
		if abs((child:GetHeight() or 0) - h) > 0.5 then
			child:SetHeight(h)
		end
		local maxS = max(0, h - (scroll:GetHeight() or 0))
		if (scroll:GetVerticalScroll() or 0) > maxS then
			scroll:SetVerticalScroll(maxS)
		end
	end
	if not scroll._wpFitHooked then
		scroll._wpFitHooked = true
		scroll:HookScript("OnShow", fit)
		scroll:HookScript("OnSizeChanged", fit)
	end
	if scroll:IsVisible() then
		fit()
	end
end

local function AddCheck(parent, text, key, relative, indentLevel, tipKey)
	indentLevel = indentLevel or 0
	local btn = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	btn:SetSize(26, 26)
	PlaceBelow(btn, relative, LEFT + indentLevel * INDENT)
	btn.Text:SetText(text)
	btn:SetHitRectInsets(0, -220, 0, 0)
	btn.dbKey = key
	btn:SetScript("OnShow", function(self)
		self:SetChecked(not not addon.db[self.dbKey])
	end)
	btn:SetScript("OnClick", function(self)
		local on = self:GetChecked() and true or false
		addon.db[self.dbKey] = on
		addon:BroadcastOptionEvent(self.dbKey, on)
		if self.dbKey == "sound" and on then
			addon:PlaySound()
		end
	end)
	if tipKey then
		btn:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L[tipKey], nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		btn:SetScript("OnLeave", GameTooltip_Hide)
	end
	return btn
end

local SLIDER_BACKDROP = {
	bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
	edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
	tile = true, tileSize = 8, edgeSize = 8,
	insets = { left = 3, right = 3, top = 6, bottom = 6 },
}

local function AddLabel(parent, text, relative)
	local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	fs:SetHeight(ROW_H)
	PlaceBelow(fs, relative, LEFT)
	fs:SetText(text)
	fs._wpX = LEFT
	return fs
end

local function AddSlider(parent, text, key, fmt, relative)
	local cfg = addon.DB_DEFAULTS[key]
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(CHILD_W - 8, SLIDER_H)
	PlaceBelow(row, relative, LEFT)
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	label:SetPoint("TOPLEFT", 0, 0)
	label:SetText(text)
	local s = CreateFrame("Slider", nil, row, "BackdropTemplate")
	s:SetOrientation("HORIZONTAL")
	s:SetSize(180, 15)
	s:SetHitRectInsets(0, 0, -8, 0)
	s:SetBackdrop(SLIDER_BACKDROP)
	s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
	s:SetMinMaxValues(cfg.min, cfg.max)
	s:SetValueStep(cfg.step or 1)
	if s.SetObeyStepOnDrag then
		s:SetObeyStepOnDrag(true)
	end
	s:SetPoint("TOPLEFT", label, "BOTTOMLEFT", INDENT, -8)
	local lowFs = s:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	lowFs:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 2, 3)
	lowFs:SetText(tostring(cfg.min))
	local highFs = s:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	highFs:SetPoint("TOPRIGHT", s, "BOTTOMRIGHT", -2, 3)
	highFs:SetText(tostring(cfg.max))
	local vt = s:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	vt:SetPoint("TOP", s, "BOTTOM", 0, 2)
	s:SetScript("OnShow", function(self)
		local v = addon.db[key] or cfg.default
		self:SetValue(v)
		vt:SetText(fmt and format(fmt, v) or tostring(v))
	end)
	s:SetScript("OnValueChanged", function(self, value)
		value = floor(value + 0.5)
		addon.db[key] = value
		vt:SetText(fmt and format(fmt, value) or tostring(value))
		addon:BroadcastOptionEvent(key, value)
	end)
	row.slider = s
	return row
end

local function AddDropdown(parent, label, relative, width, indentLevel)
	indentLevel = indentLevel or 0
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(ROW_H)
	row:SetWidth(CHILD_W - 8)
	PlaceBelow(row, relative, LEFT + indentLevel * INDENT)
	local dd = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
	dd:SetWidth(width or 200)
	if label and label ~= "" then
		local fs = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		fs:SetPoint("LEFT", 0, 0)
		fs:SetText(label)
		dd:SetPoint("LEFT", fs, "RIGHT", 10, 0)
	else
		dd:SetPoint("LEFT", 0, 0)
	end
	return row, dd
end

local function AddPanelButton(parent, text, w, relative, click)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w or 130, 22)
	PlaceBelow(b, relative, LEFT)
	b:SetText(text)
	b:SetScript("OnClick", click)
	return b
end

local gen = MakePage("general")
do
	local c = AddCheck(gen, L["show notify button"], "notifyButton")
	local lock = AddCheck(gen, L["lock button position"], "locked", c)
	c = AddCheck(gen, L["confirm before delete conversation"], "deleteConfirm", lock)
	c = AddCheck(gen, L["notify icon flash"], "notifyIconFlash", c)
	c = AddCheck(gen, L["receive only"], "receiveOnly", c)
	c = AddCheck(gen, L["clear unread on outgoing whisper"], "clearUnreadOnOutgoingWhisper", c, 0, "clear unread on outgoing whisper tooltip")
	c = AddCheck(gen, L["ignore tag messages"], "ignoreTags", c, 0, "ignore tag messages tooltip")
	c = AddCheck(gen, L["apply third-party filters"], "applyFilters", c, 0, "apply third-party filters tooltip")

	local daysRow = CreateFrame("Frame", nil, gen)
	daysRow:SetSize(CHILD_W - 8, ROW_H)
	PlaceBelow(daysRow, c, LEFT)
	daysRow:EnableMouse(true)
	daysRow:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(L["save history days tip"], nil, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	daysRow:SetScript("OnLeave", GameTooltip_Hide)
	local daysLabel = daysRow:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	daysLabel:SetPoint("LEFT", 0, 0)
	daysLabel:SetText(L["save history days label"])
	local daysEdit = CreateFrame("EditBox", nil, daysRow, "InputBoxTemplate")
	daysEdit:SetSize(56, 20)
	daysEdit:SetPoint("LEFT", daysLabel, "RIGHT", 10, 0)
	daysEdit:SetAutoFocus(false)
	daysEdit:SetNumeric(true)
	daysEdit:SetMaxLetters(4)
	daysEdit:SetScript("OnShow", function(self)
		self:SetText(tostring(addon.db.saveDays or addon.DB_DEFAULTS.saveDays.default))
	end)
	daysEdit:SetScript("OnEnterPressed", function(self)
		local n = tonumber(strtrim(self:GetText() or "")) or addon.DB_DEFAULTS.saveDays.default
		n = max(1, min(9999, floor(n + 0.5)))
		addon.db.saveDays = n
		self:SetText(tostring(n))
		addon:PruneExpiredHistory()
		self:ClearFocus()
	end)
	daysEdit:SetScript("OnEscapePressed", function(self)
		self:SetText(tostring(addon.db.saveDays or addon.DB_DEFAULTS.saveDays.default))
		self:ClearFocus()
	end)

	c = AddCheck(gen, L["sound notify"], "sound", daysRow)
	local soundRow, soundDd = AddDropdown(gen, L["opt sound preset"], c, 180, 1)
	soundDd:SetupMenu(function(_, root)
		for i = 1, 5 do
			root:CreateRadio(L["notify sound preset " .. i], function()
				return addon.db.soundPreset == i
			end, function()
				addon.db.soundPreset = i
				if addon.db.sound then addon:PlaySound() end
			end)
		end
	end)

	local chRow, chDd = AddDropdown(gen, L["sound output channel"], soundRow, 180, 1)
	chDd:SetupMenu(function(_, root)
		for _, ch in ipairs(addon.SOUND_OUTPUT_CHANNELS) do
			root:CreateRadio(L["sound channel_" .. ch], function()
				return (addon.db.soundChannel or "Master") == ch
			end, function()
				addon.db.soundChannel = ch
				if addon.db.sound then addon:PlaySound() end
			end)
		end
	end)

	c = AddCheck(gen, L["show realms"], "showRealm", chRow)
	local foreign = AddCheck(gen, L["foreign realms"], "foreignOnly", c, 1)
	c = AddCheck(gen, L["message hover links"], "messageHoverLinks", foreign)
	c = AddCheck(gen, L["timestamp"], "time", c)

	local timeRow, timeDd = AddDropdown(gen, nil, c, 200, 1)
	local ts = time()
	timeDd:SetupMenu(function(_, root)
		for value, timeFormat in ipairs(addon.TimestampFormat) do
			local label = addon:FormatTimestamp(timeFormat, ts)
			root:CreateRadio(label, function()
				return addon.db.timeFormat == value
			end, function()
				addon.db.timeFormat = value
			end)
		end
	end)

	local fontLabel = gen:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	fontLabel:SetHeight(ROW_H)
	PlaceBelow(fontLabel, timeRow, LEFT)
	fontLabel:SetText(L["font style settings"])
	fontLabel._wpX = LEFT

	local fontRow, fontDd = AddDropdown(gen, nil, fontLabel, 200, 1)
	addon:InitContentFontRegistry()
	fontDd:SetupMenu(function(_, root)
		for _, name in ipairs(addon.CONTENT_FONT_KEYS) do
			root:CreateRadio(L["fontobject_" .. name], function()
				return addon.db.contentFontObject == name
			end, function()
				addon.db.contentFontObject = name
				addon:ApplyContentFontStyle()
			end)
		end
	end)

	local clearBtn = AddPanelButton(gen, L["clear all"], 120, fontRow, function()
		addon:PopupShowConfirm(L["clear all confirm"], addon.Clear, addon)
	end)
	local resetAll = AddPanelButton(gen, L["reset all settings"], 160, clearBtn, function()
		addon:PopupShowConfirm(L["reset all settings confirm"], addon.ResetAllSettingsExceptHistory, addon)
	end)
	FitScrollPage("general", resetAll)

	addon:RegisterOptionCallback("notifyButton", function(value)
		if value then lock:Enable() else lock:Disable() end
	end)
	addon:RegisterOptionCallback("showRealm", function(value)
		if value then foreign:Enable() else foreign:Disable() end
	end)
	addon:RegisterOptionCallback("sound", function(value)
		if value then soundDd:Enable() chDd:Enable() else soundDd:Disable() chDd:Disable() end
	end)
	addon:RegisterOptionCallback("time", function(value)
		if value then timeDd:Enable() else timeDd:Disable() end
	end)
end

local win = MakePage("window")
do
	local strataLabel = AddLabel(win, L["frame strata label"], nil)
	local strataRow, strataDd = AddDropdown(win, nil, strataLabel, 200, 1)
	strataDd:SetupMenu(function(_, root)
		for _, st in ipairs(addon.FRAME_STRATA_CHOICES) do
			root:CreateRadio(L["framestrata_" .. st], function()
				return addon:GetFrameStrataSetting() == st
			end, function()
				addon.db.frameStrata = st
				addon:BroadcastOptionEvent("frameStrata", st)
			end)
		end
	end)

	local btnScale = AddSlider(win, L["button scale"], "buttonScale", "%d%%", strataRow)
	local listScale = AddSlider(win, L["list scale"], "listScale", "%d%%", btnScale)
	local listWheel = AddSlider(win, L["list wheel lines"], "listWheelLines", "%d", listScale)
	local msgWheel = AddSlider(win, L["message wheel lines"], "messageWheelLines", "%d", listWheel)

	local resetFrames = AddPanelButton(win, L["reset frames"], 120, msgWheel, function()
		addon:PopupShowConfirm(L["reset frames confirm"], function()
			addon.db.buttonScale = 100
			addon.db.listScale = 100
			addon.db.listWidth = addon.DB_DEFAULTS.listWidth.default
			addon.db.listHeight = addon.DB_DEFAULTS.listHeight.default
			addon.db.listWheelLines = addon.DB_DEFAULTS.listWheelLines.default
			addon.db.messageWheelLines = addon.DB_DEFAULTS.messageWheelLines.default
			addon:BroadcastOptionEvent("buttonScale", 100)
			addon:BroadcastOptionEvent("listScale", 100)
			addon:BroadcastOptionEvent("listWidth", addon.db.listWidth)
			addon:BroadcastOptionEvent("listHeight", addon.db.listHeight)
			addon:BroadcastOptionEvent("listWheelLines", addon.db.listWheelLines)
			addon:BroadcastOptionEvent("messageWheelLines", addon.db.messageWheelLines)
			addon:BroadcastEvent("OnResetFrames")
			if panel:IsShown() then
				for _, row in ipairs({ btnScale, listScale, listWheel, msgWheel }) do
					row.slider:GetScript("OnShow")(row.slider)
				end
			end
		end)
	end)

	local styleLabel = AddLabel(win, L["opt ui style"], resetFrames)
	local styleRow, styleDd = AddDropdown(win, nil, styleLabel, 220, 1)
	styleDd:SetupMenu(function(_, root)
		root:CreateRadio(L["appearance style classic"], function()
			return addon.db.uiStyle == addon.UI_STYLE_CLASSIC
		end, function()
			addon.db.uiStyle = addon.UI_STYLE_CLASSIC
			addon:BroadcastOptionEvent("uiStyle", addon.UI_STYLE_CLASSIC)
		end)
		root:CreateRadio(L["appearance style borderless"], function()
			return addon.db.uiStyle == addon.UI_STYLE_BORDERLESS
		end, function()
			addon.db.uiStyle = addon.UI_STYLE_BORDERLESS
			addon:BroadcastOptionEvent("uiStyle", addon.UI_STYLE_BORDERLESS)
		end)
	end)

	local function MakeSwatch(parent)
		local sw = CreateFrame("Button", nil, parent)
		sw:SetSize(36, 20)
		local bg = sw:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0, 0, 0, 1)
		local col = sw:CreateTexture(nil, "ARTWORK")
		col:SetPoint("TOPLEFT", 1, -1)
		col:SetPoint("BOTTOMRIGHT", -1, 1)
		col:SetColorTexture(1, 1, 1, 1)
		sw._tex = col
		return sw
	end

	local function ColorRow(parent, label, key, relative)
		local row = CreateFrame("Frame", nil, parent)
		row:SetSize(CHILD_W - 8, ROW_H)
		PlaceBelow(row, relative, LEFT)
		local fs = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		fs:SetPoint("LEFT", 0, 0)
		fs:SetText(label)
		local sw = MakeSwatch(row)
		sw:SetPoint("LEFT", fs, "RIGHT", 8, 0)
		sw:SetScript("OnClick", function()
			addon:ShowAppearanceColorPicker(key)
		end)
		sw:SetScript("OnShow", function(self)
			self._tex:SetColorTexture(addon:GetAppearanceRGBA(key))
		end)
		row.swatch = sw
		return row
	end

	local color1 = ColorRow(win, L["appearance color main"], "appearanceMain", styleRow)
	local color2 = ColorRow(win, L["appearance color preview"], "appearancePreview", color1)
	local color3 = ColorRow(win, L["appearance color border"], "appearanceBorder", color2)

	local resetColors = AddPanelButton(win, L["appearance reset colors"], 160, color3, function()
		addon:PopupShowConfirm(L["appearance reset colors confirm"], addon.ResetAppearanceColors, addon)
	end)
	FitScrollPage("window", resetColors)

	addon:RegisterEventCallback("OnAppearanceChanged", function()
		for _, row in ipairs({ color1, color2, color3 }) do
			local sw = row.swatch
			if sw and sw:IsVisible() then
				sw:GetScript("OnShow")(sw)
			end
		end
	end)
end

if HasNga() then
	local about = MakePage("about")
	do
		local nga = about:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		nga:SetPoint("TOPLEFT", LEFT, -4)
		nga:SetWidth(CHILD_W - 20)
		nga:SetJustifyH("LEFT")
		nga:SetText(L["desc nga feedback"])
		nga._wpX = LEFT

		local copyBtn = CreateFrame("Button", nil, about, "UIPanelButtonTemplate")
		copyBtn:SetSize(140, 22)
		PlaceBelow(copyBtn, nga, LEFT)
		copyBtn:SetText(L["nga copy btn"])
		if L["nga copy tip"] and L["nga copy tip"] ~= "" then
			copyBtn:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText(L["nga copy tip"], nil, nil, nil, nil, true)
				GameTooltip:Show()
			end)
			copyBtn:SetScript("OnLeave", GameTooltip_Hide)
		end
		copyBtn:SetScript("OnClick", function()
			addon:ShowCopyTextPopup(NGA_FEEDBACK_URL, L["nga copy btn"])
		end)
		FitScrollPage("about", copyBtn)
	end
end

SelectPage("general")

panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", panel.StartMoving)
panel:SetScript("OnDragStop", panel.StopMovingOrSizing)

do
	local close
	if useSettingsFrame and panel.ClosePanelButton then
		close = panel.ClosePanelButton
	else
		close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -2, -2)
		close:SetFrameLevel(panel:GetFrameLevel() + 1)
	end
	close:SetScript("OnClick", function() panel:Hide() end)
	panel._wpClose = close
	tinsert(UISpecialFrames, panel:GetName())
end

function panel:Open()
	self:SetParent(UIParent)
	self:SetFrameStrata("DIALOG")
	self:SetToplevel(true)
	self:SetClampedToScreen(true)
	self:SetSize(580, 500)
	self:ClearAllPoints()
	self:SetPoint("CENTER")
	self:Show()
	SelectPage(currentPage or "general")
end

do
	local stub = CreateFrame("Frame", "WhisperPopSettingsLauncher")
	stub:Hide()
	stub.name = L["title"]

	local tip = stub:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	tip:SetPoint("TOP", 0, -80)
	tip:SetWidth(420)
	tip:SetJustifyH("CENTER")
	tip:SetText(L["opt esc launcher tip"])

	local btn = CreateFrame("Button", nil, stub, "UIPanelButtonTemplate")
	btn:SetSize(220, 28)
	btn:SetPoint("TOP", tip, "BOTTOM", 0, -24)
	btn:SetText(L["opt open settings"])
	btn:SetScript("OnClick", function()
		if not InCombatLockdown() then
			if SettingsPanel and SettingsPanel.IsShown and SettingsPanel:IsShown() then
				HideUIPanel(SettingsPanel)
			elseif InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then
				InterfaceOptionsFrame:Hide()
			end
		end
		panel:Open()
	end)

	if Settings and Settings.RegisterCanvasLayoutCategory then
		local category = Settings.RegisterCanvasLayoutCategory(stub, L["title"])
		stub.categoryID = category.ID
		Settings.RegisterAddOnCategory(category)
	elseif InterfaceOptions_AddCategory then
		InterfaceOptions_AddCategory(stub)
	end
end

addon:RegisterEventCallback("OnSettingsResetExceptHistory", function()
	if panel:IsShown() then
		local pg = pages[currentPage or "general"]
		if pg then pg:Hide() pg:Show() end
	end
end)
