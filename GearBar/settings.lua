local _, SELFAQ = ...

local L = SELFAQ.L

function SELFAQ.openSettings()
	if not SELFAQ.top then
		return
	end

	if SELFAQ.categoryID then
		Settings.OpenToCategory(SELFAQ.categoryID)
	else
		InterfaceOptionsFrame_OpenToCategory(SELFAQ.top)
		InterfaceOptionsFrame_OpenToCategory(SELFAQ.top)
	end
end

function SELFAQ.settingInit()
	if SELFAQ.f then
		return
	end

	local top = CreateFrame("Frame", "GearBarOptionsFrame", UIParent, "BackdropTemplate")
	top.name = "GearBar"
	SELFAQ.top = top

	local f = CreateFrame("Frame", nil, top)
	f:SetAllPoints(top)
	SELFAQ.f = f
	f.checkbox = {}

	local yOffset = -15

	do
		local t = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		t:SetText(L["GearBar "]..SELFAQ.version.."  |cFFFF0000by MonZ |r")
		t:SetPoint("TOPLEFT", f, 16, yOffset)
	end

	yOffset = yOffset - 30

	local function buildLine(yPos, width)
		local line = f:CreateTexture(nil, "ARTWORK")
		line:SetHeight(1)
		line:SetWidth(width or 380)
		line:SetPoint("TOPLEFT", f, 16, yPos)
		line:SetColorTexture(0.3, 0.3, 0.3, 0.8)
	end

	local function buildCheckbox(text, key, xPos, yPos, onClick)
		local b = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
		b:SetPoint("TOPLEFT", f, xPos, yPos)
		b:SetChecked(AQSV[key])

		b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		b.text:SetPoint("LEFT", b, "RIGHT", 0, 0)
		b.text:SetText(text)
		b:SetScript("OnClick", function()
			AQSV[key] = not AQSV[key]
			b:SetChecked(AQSV[key])

			if onClick then
				onClick(AQSV[key])
			end
		end)

		f.checkbox[key] = b
		return b
	end

	local function buildSlotCheckbox(text, slot_id, xPos, yPos)
		local b = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
		b:SetPoint("TOPLEFT", f, xPos, yPos)
		b:SetChecked(AQSV.enableItemBarSlot[slot_id])

		b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		b.text:SetPoint("LEFT", b, "RIGHT", 0, 0)
		b.text:SetText(text)
		b:SetScript("OnClick", function()
			AQSV.enableItemBarSlot[slot_id] = not AQSV.enableItemBarSlot[slot_id]
			b:SetChecked(AQSV.enableItemBarSlot[slot_id])
			SELFAQ.requestRebuild()
		end)
	end

	local function buildSectionTitle(text, yPos)
		local t = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		t:SetText("|cFFFFD100"..text.."|r")
		t:SetPoint("TOPLEFT", f, 16, yPos)
		return t
	end

	local function buildEditBox(value, xPos, yPos, width, justify)
		local e = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
		e:SetFontObject("GameFontHighlight")
		e:SetSize(width, 30)
		e:SetJustifyH(justify or "CENTER")
		e:SetPoint("TOPLEFT", f, xPos, yPos)
		e:SetAutoFocus(false)
		e:SetText(value)
		e:SetCursorPosition(0)
		return e
	end

	local function buildHint(text, anchor)
		local hint = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		hint:SetText("|cFFFF0000"..text.."|r")
		hint:SetPoint("LEFT", anchor, "RIGHT", 10, 0)
		return hint
	end

	local function buildLabel(text, xPos, yPos)
		local t = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		t:SetText(text)
		t:SetPoint("TOPLEFT", f, xPos, yPos)
		return t
	end

	buildSectionTitle(L["Enable Equipment Bar"], yOffset)

	buildCheckbox(L["Enable Equipment Bar"], "enableItemBar", 16, yOffset - 20, function(enabled)
		if enabled then
			SELFAQ.bar:Show()
		else
			SELFAQ.bar:Hide()
		end
	end)

	buildCheckbox(L["Lock Equipment Bar"], "locked", 16, yOffset - 45, function()
		SELFAQ.applyLock()
	end)

	buildCheckbox(L["Hide Equipment Bar Background"], "hideBackdrop", 16, yOffset - 70, function()
		SELFAQ.hideBackdrop()
	end)

	buildCheckbox(L["Show Equipment Tooltip"], "enableTooltip", 16, yOffset - 95)

	do
		buildLabel(L["Button Zoom"], 250, yOffset - 30)

		local e = buildEditBox(AQSV.barZoom, 340, yOffset - 20, 50)
		e:SetScript("OnEnterPressed", function(self)
			self:ClearFocus()

			local v = tonumber(self:GetText()) or 1
			v = math.max(0.5, math.min(3, v))

			self:SetText(v)
			AQSV.barZoom = v
			SELFAQ.bar:SetScale(v)
			SELFAQ.relayoutBar()
		end)

		buildHint(L["#Effective after ENTER"], e)
	end

	do
		buildLabel(L["Button Spacing"], 250, yOffset - 55)

		local e = buildEditBox(AQSV.buttonSpacingNew, 340, yOffset - 45, 50)
		e:SetScript("OnEnterPressed", function(self)
			self:ClearFocus()

			local v = tonumber(self:GetText()) or 5
			v = math.max(0, math.min(20, math.floor(v)))

			self:SetText(v)
			AQSV.buttonSpacingNew = v
			SELFAQ.relayoutBar()
		end)

		buildHint(L["#Effective after ENTER"], e)
	end

	do
		buildLabel(L["Hotkey Font Size"], 250, yOffset - 105)

		local e = buildEditBox(AQSV.hotkeyFontSize, 340, yOffset - 95, 50)
		e:SetScript("OnEnterPressed", function(self)
			self:ClearFocus()

			local v = tonumber(self:GetText()) or 8
			v = math.max(1, math.min(32, math.floor(v)))

			self:SetText(v)
			AQSV.hotkeyFontSize = v
			SELFAQ.applyFont()
		end)

		buildHint(L["#Effective after ENTER"], e)
	end

	do
		buildLabel(L["Font Path"], 16, yOffset - 130)

		local e = buildEditBox(AQSV.fontPath, 100, yOffset - 125, 350, "LEFT")
		e:SetScript("OnEnterPressed", function(self)
			self:ClearFocus()

			local path = self:GetText()
			if path == "" then
				path = SELFAQ.defaultFont
			end

			self:SetText(path)
			AQSV.fontPath = path
			SELFAQ.applyFont()
		end)

		buildHint(L["#Effective after ENTER"], e)
	end

	yOffset = yOffset - 155
	buildLine(yOffset)
	yOffset = yOffset - 10

	buildSectionTitle(L["Equipment Bar Button"], yOffset)

	yOffset = yOffset - 22

	local col4 = {16, 110, 210, 310}

	buildSlotCheckbox(L["Trinket "]..1, 13, col4[1], yOffset)
	buildSlotCheckbox(L["Trinket "]..2, 14, col4[2], yOffset)
	buildSlotCheckbox(L["MainHand"], 16, col4[3], yOffset)
	buildSlotCheckbox(L["OffHand"], 17, col4[4], yOffset)

	yOffset = yOffset - 25

	buildSlotCheckbox(L["Ranged"], 18, col4[1], yOffset)
	buildSlotCheckbox(L["Head"], 1, col4[2], yOffset)
	buildSlotCheckbox(L["Neck"], 2, col4[3], yOffset)
	buildSlotCheckbox(L["Shoulder"], 3, col4[4], yOffset)

	yOffset = yOffset - 25

	buildSlotCheckbox(L["Chest"], 5, col4[1], yOffset)
	buildSlotCheckbox(L["Waist"], 6, col4[2], yOffset)
	buildSlotCheckbox(L["Legs"], 7, col4[3], yOffset)
	buildSlotCheckbox(L["Feet"], 8, col4[4], yOffset)

	yOffset = yOffset - 25

	buildSlotCheckbox(L["Wrist"], 9, col4[1], yOffset)
	buildSlotCheckbox(L["Hands"], 10, col4[2], yOffset)
	buildSlotCheckbox(L["Back"], 15, col4[3], yOffset)
	buildSlotCheckbox(L["Finger "]..1, 11, col4[4], yOffset)

	yOffset = yOffset - 25

	buildSlotCheckbox(L["Finger "]..2, 12, col4[1], yOffset)

	yOffset = yOffset - 35
	buildLine(yOffset)
	yOffset = yOffset - 15

	do
		local btn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
		btn:SetSize(120, 25)
		btn:SetPoint("TOPLEFT", f, 16, yOffset)
		btn:SetText(L["Reload UI"])
		btn:SetScript("OnClick", function()
			ReloadUI()
		end)
	end

	yOffset = yOffset - 40
	local totalHeight = math.abs(yOffset) + 10
	local totalWidth = 600

	top:SetSize(totalWidth, totalHeight)

	if Settings and Settings.RegisterCanvasLayoutCategory then
		local category = Settings.RegisterCanvasLayoutCategory(top, "GearBar")
		Settings.RegisterAddOnCategory(category)
		SELFAQ.categoryID = category.ID
	else
		InterfaceOptions_AddCategory(top)
	end
end
