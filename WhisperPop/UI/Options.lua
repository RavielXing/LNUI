------------------------------------------------------------
-- Options.lua — settings: general / window+appearance
------------------------------------------------------------

local min, max, floor = min, max, floor
local tostring, tonumber, strtrim, format = tostring, tonumber, strtrim, format
local CreateFrame, GameTooltip = CreateFrame, GameTooltip
local time, tinsert = time, tinsert

local addon = WhisperPop
local L = addon.L

local NAV_W = 118
-- UIPanelScrollFrameTemplate ScrollBar 锚在框外 TOPRIGHT+6，宽约 18；减小预留使条更靠边
local SCROLLBAR_RESERVE = 16
local LEFT = 4
local INDENT = 22
local GAP = 6
local ROW_H = 26
local SLIDER_H = 50
local CHILD_W = 400
local SCROLL_BOTTOM_PAD = 12

-- 窗体：优先 SettingsFrameTemplate（NineSlice+Bg）；无模板时 Tooltip 边兜底（怀旧等）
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
	-- 关掉模板扁平面板，直接在内侧铺岩石（与模板 Bg 同锚点，边框兜住）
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
	-- 通用列表选中高亮（任务日志条）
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


local function PlaceBelow(frame, relative, x, extraGap)
	local rx = (relative and relative._wpX) or LEFT
	local nx = x or LEFT
	frame._wpX = nx
	frame:ClearAllPoints()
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
	-- 高度按末控件实测，避免写死过高导致滚到底大片空白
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
	-- 延后一帧再量高，避免隐藏/未排版时把末控件错算到页顶导致重叠
	local function fitSoon()
		if C_Timer and C_Timer.After then
			C_Timer.After(0, fit)
		else
			fit()
		end
	end
	if not scroll._wpFitHooked then
		scroll._wpFitHooked = true
		scroll:HookScript("OnShow", fitSoon)
		scroll:HookScript("OnSizeChanged", fitSoon)
	end
	if scroll:IsVisible() then
		fitSoon()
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

-- 标签单独一行；控件缩进另起一行（跟作者换行示意一致）
local function AddLabel(parent, text, relative)
	-- 返回 Frame 行，避免后续控件直接锚 FontString（零售上易叠到页顶）
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(CHILD_W - 8, ROW_H)
	PlaceBelow(row, relative, LEFT)
	local fs = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	fs:SetPoint("LEFT", 0, 0)
	fs:SetText(text)
	return row
end

local function AddSlider(parent, text, key, fmt, relative)
	local cfg = addon.DB_DEFAULTS[key]
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(CHILD_W - 8, SLIDER_H)
	PlaceBelow(row, relative, LEFT)
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	label:SetPoint("TOPLEFT", 0, 0)
	label:SetText(text)
	-- 单路径：暴雪 UI-SliderBar 贴图（各端通用）；拖动条缩进在标签下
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

----------------------------------------------------------------
-- General
----------------------------------------------------------------
local gen = MakePage("general")
do
	-- 常规页用绝对 Y，避免相对锚点链把末控件叠回页顶
	local y = -4
	local function absPlace(frame, x, h)
		h = h or ROW_H
		x = x or LEFT
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", x, y)
		frame._wpX = x
		y = y - h - GAP
		return frame
	end

	local function absCheck(text, key, indentLevel, tipKey)
		indentLevel = indentLevel or 0
		local btn = AddCheck(gen, text, key, nil, indentLevel, tipKey)
		return absPlace(btn, LEFT + indentLevel * INDENT, ROW_H)
	end

	local function absDropdown(label, width, indentLevel)
		indentLevel = indentLevel or 0
		local row, dd = AddDropdown(gen, label, nil, width, indentLevel)
		absPlace(row, LEFT + indentLevel * INDENT, ROW_H)
		return row, dd
	end

	local function absButton(text, w, click)
		local b = AddPanelButton(gen, text, w, nil, click)
		return absPlace(b, LEFT, 22)
	end

	local c = absCheck(L["show notify button"], "notifyButton")
	local lock = absCheck(L["lock button position"], "locked")
	c = absCheck(L["confirm before delete conversation"], "deleteConfirm")
	c = absCheck(L["notify icon flash"], "notifyIconFlash")
	c = absCheck(L["receive only"], "receiveOnly")
	c = absCheck(L["clear unread on outgoing whisper"], "clearUnreadOnOutgoingWhisper", 0, "clear unread on outgoing whisper tooltip")
	c = absCheck(L["ignore tag messages"], "ignoreTags", 0, "ignore tag messages tooltip")
	c = absCheck(L["apply third-party filters"], "applyFilters", 0, "apply third-party filters tooltip")

	local daysRow = CreateFrame("Frame", nil, gen)
	daysRow:SetSize(CHILD_W - 8, ROW_H)
	absPlace(daysRow, LEFT, ROW_H)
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

	c = absCheck(L["sound notify"], "sound")
	local soundRow, soundDd = absDropdown(L["opt sound preset"], 180, 1)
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

	local chRow, chDd = absDropdown(L["sound output channel"], 180, 1)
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

	c = absCheck(L["show realms"], "showRealm")
	local foreign = absCheck(L["foreign realms"], "foreignOnly", 1)
	c = absCheck(L["message hover links"], "messageHoverLinks")
	c = absCheck(L["timestamp"], "time")

	local timeRow, timeDd = absDropdown(nil, 200, 1)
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

	local fontLabel = AddLabel(gen, L["font style settings"], nil)
	absPlace(fontLabel, LEFT, ROW_H)
	local fontRow, fontDd = absDropdown(nil, 200, 1)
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

	local clearBtn = absButton(L["clear all"], 120, function()
		addon:PopupShowConfirm(L["clear all confirm"], addon.Clear, addon)
	end)
	local resetAll = absButton(L["reset all settings"], 160, function()
		addon:PopupShowConfirm(L["reset all settings confirm"], addon.ResetAllSettingsExceptHistory, addon)
	end)
	gen:SetHeight((-y) + SCROLL_BOTTOM_PAD)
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

----------------------------------------------------------------
-- Window + appearance
----------------------------------------------------------------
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

	-- 勾选=经典边框，取消=无边框（存档仍写 uiStyle）
	local styleBorder = CreateFrame("CheckButton", nil, win, "UICheckButtonTemplate")
	styleBorder:SetSize(26, 26)
	PlaceBelow(styleBorder, resetFrames, LEFT)
	styleBorder.Text:SetText(L["opt ui style"])
	styleBorder:SetHitRectInsets(0, -220, 0, 0)
	styleBorder:SetScript("OnShow", function(self)
		self:SetChecked(not addon:IsUIStyleBorderless())
	end)
	styleBorder:SetScript("OnClick", function(self)
		local style = self:GetChecked() and addon.UI_STYLE_CLASSIC or addon.UI_STYLE_BORDERLESS
		addon.db.uiStyle = style
		addon:BroadcastOptionEvent("uiStyle", style)
	end)
	styleBorder:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(L["appearance border classic only"], nil, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	styleBorder:SetScript("OnLeave", GameTooltip_Hide)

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

	local color1 = ColorRow(win, L["appearance color main"], "appearanceMain", styleBorder)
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

SelectPage("general")

----------------------------------------------------------------
-- Standalone options only; ESC AddOns page = one launcher button
----------------------------------------------------------------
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

-- ESC → AddOns → WhisperPop: stub canvas with one button (does not embed the real options UI).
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
		-- 战斗中 HideUIPanel/Hide 设置面板会触发「受保护动作被拒绝」；非战斗才关 ESC，战斗中叠开浮窗即可。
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
