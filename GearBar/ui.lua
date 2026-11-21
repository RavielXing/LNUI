local _, SELFAQ = ...

local L = SELFAQ.L
local GetItemTexture = SELFAQ.GetItemTexture
local otherSlot = SELFAQ.otherSlot

local SLOT_SIZE = 40

local function barWidth(count, spacing)
	return math.max(count * (SLOT_SIZE + spacing) - spacing, SLOT_SIZE)
end

function SELFAQ.customSlots()
	local new = {}
	for slot, enabled in pairs(AQSV.enableItemBarSlot) do
		if enabled then
			table.insert(new, slot)
		end
	end
	table.sort(new, function(a, b)
		local aT = (a == 13 or a == 14) and 0 or 1
		local bT = (b == 13 or b == 14) and 0 or 1
		if aT ~= bT then
			return aT < bT
		end
		return a < b
	end)
	SELFAQ.slots = new
end

function SELFAQ.savePosition()
	local point, _, _, x, y = SELFAQ.bar:GetPoint()
	if point then
		AQSV.point, AQSV.x, AQSV.y = point, x, y
	end
end

function SELFAQ.lockInScreen()
	local bar = SELFAQ.bar
	if not bar then
		return
	end

	local left, right = bar:GetLeft(), bar:GetRight()
	local top, bottom = bar:GetTop(), bar:GetBottom()
	if not (left and right and top and bottom) then
		return
	end

	local maxWidth, maxHeight = UIParent:GetWidth(), UIParent:GetHeight()

	if right >= 0 and left <= maxWidth and top <= maxHeight and bottom >= 0 then
		return
	end

	AQSV.point, AQSV.x, AQSV.y = "CENTER", SELFAQ.defaults.x, SELFAQ.defaults.y
	bar:ClearAllPoints()
	bar:SetPoint(AQSV.point, AQSV.x, AQSV.y)
end

function SELFAQ.applyLock()
	local bar = SELFAQ.bar
	if not bar then
		return
	end

	if AQSV.locked then
		bar:SetMovable(false)
		bar:RegisterForDrag()
	else
		bar:SetMovable(true)
		bar:RegisterForDrag("LeftButton")
	end

	if bar.dragArea then
		bar.dragArea:EnableMouse(not AQSV.locked)
	end
end

function SELFAQ.lockItemBar()
	SELFAQ.applyLock()

	local checkbox = SELFAQ.f and SELFAQ.f.checkbox
	if checkbox and checkbox["locked"] then
		checkbox["locked"]:SetChecked(AQSV.locked)
	end
end

function SELFAQ.hideBackdrop()
	local bar = SELFAQ.bar
	if not bar or not bar.texture then
		return
	end

	if AQSV.hideBackdrop then
		bar.texture:Hide()
	else
		bar.texture:Show()
	end
end

function SELFAQ.createItemBar()
	if SELFAQ.bar then
		return
	end

	SELFAQ.customSlots()

	local spacing = AQSV.buttonSpacingNew
	local f = CreateFrame("Button", "GearBar_ItemBar", UIParent)
	SELFAQ.bar = f

	f:SetFrameStrata("MEDIUM")
	f:SetFrameLevel(1)
	f:SetSize(barWidth(#SELFAQ.slots, spacing), SLOT_SIZE)
	f:SetScale(AQSV.barZoom)
	f:SetClampedToScreen(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetPoint(AQSV.point, AQSV.x, AQSV.y)
	SELFAQ.lockInScreen()

	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		SELFAQ.savePosition()
	end)

	local t = f:CreateTexture(nil, "BACKGROUND")
	f.texture = t
	t:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background")
	t:SetAllPoints(f)
	t:SetVertexColor(0, 0, 0, 0.6)

	local dragArea = CreateFrame("Frame", nil, f)
	dragArea:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 0)
	dragArea:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 0)
	dragArea:SetHeight(8)
	dragArea:SetFrameLevel(3)
	dragArea:EnableMouse(true)
	dragArea:SetScript("OnMouseDown", function(_, button)
		if button == "LeftButton" and not AQSV.locked then
			f:StartMoving()
		end
	end)
	dragArea:SetScript("OnMouseUp", function(_, button)
		if button == "LeftButton" then
			f:StopMovingOrSizing()
			SELFAQ.savePosition()
		end
	end)
	f.dragArea = dragArea

	f:SetScript("OnShow", function()
		SELFAQ.updateSlotCooldowns()
	end)

	f:SetScript("OnHide", function()
		SELFAQ.hideAllDropButtons()
	end)

	SELFAQ.hideBackdrop()
	SELFAQ.applyLock()
	SELFAQ.createMenu()

	for position, slot in ipairs(SELFAQ.slots) do
		SELFAQ.createItemButton(slot, position)
	end

	if AQSV.enableItemBar then
		f:Show()
	else
		f:Hide()
	end

	SELFAQ.bindingSlot()
end

function SELFAQ.relayoutBar()
	local bar = SELFAQ.bar
	if not bar then
		return
	end

	local spacing = AQSV.buttonSpacingNew
	bar:SetWidth(barWidth(#SELFAQ.slots, spacing))

	for position, slot in ipairs(SELFAQ.slots) do
		local button = SELFAQ.slotFrames[slot]
		if button then
			button.position = position
			button:ClearAllPoints()
			button:SetPoint("TOPLEFT", bar, (position - 1) * (SLOT_SIZE + spacing), 0)
		end
	end
end

function SELFAQ.createMenu()
	local menuFrame = CreateFrame("Frame", nil, SELFAQ.bar, "UIDropDownMenuTemplate")

	local menu = {
		{ text = L[" Settings"], func = function() SELFAQ.openSettings() end },
		{ text = L[" Lock frame"], checkable = true, func = function()
			AQSV.locked = not AQSV.locked
			SELFAQ.lockItemBar()
		end },
		{ text = L[" Close"], func = function() end },
	}

	local function Menu_Initialize(self, level)
		for _, entry in ipairs(menu) do
			local info = UIDropDownMenu_CreateInfo()
			info.text = entry.text
			info.func = entry.func
			info.notCheckable = not entry.checkable

			if entry.checkable then
				info.isNotRadio = true
				info.checked = AQSV.locked
			end

			UIDropDownMenu_AddButton(info, level)
		end
	end

	SELFAQ.bar:RegisterForClicks("RightButtonUp")
	SELFAQ.bar:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			UIDropDownMenu_Initialize(menuFrame, Menu_Initialize)
			ToggleDropDownMenu(1, nil, menuFrame, "cursor", 0, 0)
		end
	end)
end

function SELFAQ.createItemButton(slot_id, position)
	local button = SELFAQ.slotFrames[slot_id]
	if button then
		button.position = position
		button:Show()
		return button
	end

	button = CreateFrame("Button", "AQButton"..slot_id, SELFAQ.bar, "SecureActionButtonTemplate")
	button:SetSize(SLOT_SIZE, SLOT_SIZE)
	button:SetFrameLevel(2)
	button:EnableMouse(true)
	button:RegisterForClicks("AnyUp")
	button:SetAttribute("type1", "macro")
	button:SetAttribute("macrotext1", "/use "..slot_id)
	button.slotId = slot_id
	button.position = position

	local bg = button:CreateTexture(nil, "BACKGROUND", nil, -1)
	bg:SetTexture("Interface\\Buttons\\UI-Quickslot")
	bg:SetPoint("TOPLEFT", -5, 5)
	bg:SetPoint("BOTTOMRIGHT", 5, -5)

	local hl = button:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
	hl:SetBlendMode("ADD")
	hl:SetAllPoints(button)

	local push = button:CreateTexture(nil, "ARTWORK")
	push:SetTexture("Interface\\Buttons\\UI-Quickslot-Depress")
	push:SetAllPoints(button)
	button:SetPushedTexture(push)

	local t = button:CreateTexture(nil, "ARTWORK")
	t:SetAllPoints(button)
	button.texture = t

	local textFrame = CreateFrame("Frame", nil, button)
	textFrame:SetAllPoints(button)
	textFrame:SetFrameLevel(4)

	local shortcut = textFrame:CreateFontString(nil, "OVERLAY")
	shortcut:SetFont(AQSV.fontPath or SELFAQ.defaultFont, AQSV.hotkeyFontSize or 8, "OUTLINE")
	shortcut:SetPoint("TOPRIGHT", button, -2, -2)
	shortcut:SetJustifyH("RIGHT")
	shortcut:SetText("")
	shortcut:Hide()
	button.shortcut = shortcut

	local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
	cooldown:SetAllPoints(button)
	cooldown:SetDrawEdge(false)
	cooldown:SetDrawBling(false)
	cooldown:SetSwipeColor(0, 0, 0, 0.8)
	button.cooldown = cooldown

	button:SetPoint("TOPLEFT", SELFAQ.bar, (position - 1) * (SLOT_SIZE + AQSV.buttonSpacingNew), 0)

	button:SetScript("OnEnter", function(self)
		SELFAQ.showDropdown(self.slotId, self.position)
		if AQSV.enableTooltip and self.itemId then
			GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
			GameTooltip:SetInventoryItem("player", self.slotId)
			GameTooltip:Show()
		end
	end)

	button:SetScript("OnLeave", function()
		SELFAQ.hideItemDropdown(0.5)
		if AQSV.enableTooltip then
			GameTooltip:Hide()
		end
	end)

	SELFAQ.slotFrames[slot_id] = button

	return button
end

function SELFAQ.createDropButton()
	local button = CreateFrame("Button", nil, UIParent)
	button:SetFrameStrata("HIGH")
	button:SetSize(SLOT_SIZE, SLOT_SIZE)
	button:EnableMouse(true)
	button:RegisterForClicks("AnyUp")

	local bg = button:CreateTexture(nil, "BACKGROUND", nil, -1)
	bg:SetTexture("Interface\\Buttons\\UI-Quickslot")
	bg:SetPoint("TOPLEFT", -5, 5)
	bg:SetPoint("BOTTOMRIGHT", 5, -5)

	local hl = button:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
	hl:SetBlendMode("ADD")
	hl:SetAllPoints(button)

	local push = button:CreateTexture(nil, "ARTWORK")
	push:SetTexture("Interface\\Buttons\\UI-Quickslot-Depress")
	push:SetAllPoints(button)
	button:SetPushedTexture(push)

	local t = button:CreateTexture(nil, "ARTWORK")
	t:SetAllPoints(button)
	button.texture = t

	local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
	cooldown:SetAllPoints(button)
	cooldown:SetDrawEdge(false)
	cooldown:SetDrawBling(false)
	cooldown:SetSwipeColor(0, 0, 0, 0.8)
	button.cooldown = cooldown

	button:SetScript("OnEnter", function(self)
		SELFAQ.cancelDropdownTimer()
		if AQSV.enableTooltip and self.itemId then
			GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
			GameTooltip:SetItemByID(self.itemId)
			GameTooltip:Show()
		end
	end)

	button:SetScript("OnLeave", function()
		SELFAQ.hideItemDropdown(0.5)
		if AQSV.enableTooltip then
			GameTooltip:Hide()
		end
	end)

	button:SetScript("OnClick", function(self)
		local itemId, slot = self.itemId, self.slotId
		SELFAQ.hideAllDropButtons()
		if itemId and slot then
			SELFAQ.equipByID(itemId, slot)
		end
	end)

	return button
end

function SELFAQ.acquireDropButton(itemID)
	local button = table.remove(SELFAQ.dropPool)
	if not button then
		button = SELFAQ.createDropButton()
	end

	button.itemId = SELFAQ.reverseId(itemID)
	button.texture:SetTexture(GetItemTexture(button.itemId) or "Interface\\Icons\\INV_Misc_QuestionMark")

	SELFAQ.dropButtons[itemID] = button

	return button
end

function SELFAQ.pruneItemButtons()
	if not SELFAQ.itemInBags then
		return
	end

	for itemID, button in pairs(SELFAQ.dropButtons) do
		if not SELFAQ.itemInBags[itemID] then
			button:Hide()
			SELFAQ.dropButtons[itemID] = nil
			table.insert(SELFAQ.dropPool, button)
		end
	end
end

function SELFAQ.hideAllDropButtons()
	for _, button in pairs(SELFAQ.dropButtons) do
		button:Hide()
	end
end

function SELFAQ.cancelDropdownTimer()
	SELFAQ.dropdownToken = nil
end

function SELFAQ.hideItemDropdown(delay)
	local token = {}
	SELFAQ.dropdownToken = token

	C_Timer.After(delay or 0.5, function()
		if SELFAQ.dropdownToken ~= token then
			return
		end

		SELFAQ.dropdownToken = nil
		SELFAQ.hideAllDropButtons()
		SELFAQ.showingSlot = nil
		SELFAQ.showingPosition = nil
	end)
end

function SELFAQ.shouldFlipDropdown(count)
	local bar = SELFAQ.bar
	if not bar then
		return false
	end

	local top, bottom = bar:GetTop(), bar:GetBottom()
	if not (top and bottom) then
		return false
	end

	local rows = math.ceil(count / 4)
	local needed = (10 + (SLOT_SIZE + AQSV.buttonSpacingNew) * rows) * (AQSV.barZoom or 1)

	local spaceAbove = top
	local spaceBelow = UIParent:GetHeight() - bottom

	return spaceAbove < needed and spaceBelow > spaceAbove
end

function SELFAQ.showDropdown(slot_id, position)
	SELFAQ.cancelDropdownTimer()
	SELFAQ.hideAllDropButtons()

	SELFAQ.showingSlot = slot_id
	SELFAQ.showingPosition = position

	local list = SELFAQ.items and SELFAQ.items[slot_id]
	if not list or #list == 0 then
		return
	end

	local equipped1 = GetInventoryItemID("player", slot_id)
	local equipped2 = GetInventoryItemID("player", otherSlot(slot_id))

	local candidates = 0
	for _, itemID in ipairs(list) do
		local rid = SELFAQ.reverseId(itemID)
		if rid ~= equipped1 and rid ~= equipped2 then
			candidates = candidates + 1
		end
	end

	SELFAQ.dropdownFlip = SELFAQ.shouldFlipDropdown(candidates)

	local index = 0
	for _, itemID in ipairs(list) do
		local rid = SELFAQ.reverseId(itemID)
		if rid ~= equipped1 and rid ~= equipped2 then
			index = index + 1
			SELFAQ.placeDropButton(itemID, position, index, slot_id)
		end
	end
end

function SELFAQ.placeDropButton(itemID, position, index, slot_id)
	local button = SELFAQ.dropButtons[itemID]
	if not button then
		button = SELFAQ.acquireDropButton(itemID)
	end

	button.itemId = SELFAQ.reverseId(itemID)
	button.slotId = slot_id

	local step = SLOT_SIZE + AQSV.buttonSpacingNew
	local gap = 10
	local column = math.floor((index - 1) / 4)
	local row = (index - 1) % 4
	local x = (position - 1) * step + column * step

	button:ClearAllPoints()
	if SELFAQ.dropdownFlip then
		button:SetPoint("TOPLEFT", SELFAQ.bar, "BOTTOMLEFT", x, -(gap + step * row))
	else
		button:SetPoint("BOTTOMLEFT", SELFAQ.bar, "TOPLEFT", x, gap + step * row)
	end
	button:SetScale(AQSV.barZoom)

	local start, duration, enable = C_Container.GetItemCooldown(button.itemId)
	if duration and duration > 0 and enable then
		button.cooldown:SetCooldown(start, duration)
		button.cooldown:Show()
	else
		button.cooldown:Hide()
	end

	button:Show()
end

function SELFAQ.updateItemButton(slot_id)
	local button = SELFAQ.slotFrames[slot_id]
	if not button then
		return
	end

	local itemId = GetInventoryItemID("player", slot_id)
	button.itemId = itemId

	local texture = itemId and GetItemTexture(itemId)
	if not texture then
		local slotName = SELFAQ.slotName[slot_id]
		if slotName then
			local _, slotTexture = GetInventorySlotInfo(slotName)
			texture = slotTexture
		end
	end

	button.texture:SetTexture(texture)
end

function SELFAQ.updateSlotCooldowns()
	local bar = SELFAQ.bar
	if not bar then
		return
	end

	for _, slot in ipairs(SELFAQ.slots) do
		local button = SELFAQ.slotFrames[slot]
		if button then
			local itemId = GetInventoryItemID("player", slot)
			local start, duration, enable = 0, 0, false

			if itemId then
				start, duration, enable = C_Container.GetItemCooldown(itemId)
			end

			if itemId and duration and duration > 0 and enable then
				if button.cooldownStart ~= start or button.cooldownDuration ~= duration then
					button.cooldownStart = start
					button.cooldownDuration = duration
					button.cooldown:SetCooldown(start, duration)
				end
			elseif button.cooldownStart then
				button.cooldownStart = nil
				button.cooldownDuration = nil
				button.cooldown:Hide()
			end
		end
	end
end

function SELFAQ.applyFont()
	local path = AQSV.fontPath or SELFAQ.defaultFont

	for _, button in pairs(SELFAQ.slotFrames) do
		if button.shortcut then
			button.shortcut:SetFont(path, AQSV.hotkeyFontSize or 8, "OUTLINE")
		end
	end
end

function SELFAQ.bindingSlot()
	if InCombatLockdown() or not SELFAQ.bar then
		return
	end

	for _, slot in ipairs(SELFAQ.slots) do
		local button = SELFAQ.slotFrames[slot]
		if button then
			ClearOverrideBindings(button)

			button.shortcut:SetText("")
			button.shortcut:Hide()

			local keys = { GetBindingKey("GEARBAR_BUTTON"..slot) }
			local shown = {}

			for _, key in ipairs(keys) do
				if key and key ~= "" then
					SetOverrideBindingClick(button, false, key, button:GetName())
					table.insert(shown, key)
				end
			end

			if #shown > 0 then
				button.shortcut:SetText(table.concat(shown, "\n"))
				button.shortcut:Show()
			end
		end
	end
end

function SELFAQ.rebuildBar()
	if not SELFAQ.bar or InCombatLockdown() then
		return
	end

	SELFAQ.customSlots()

	for slot, button in pairs(SELFAQ.slotFrames) do
		if not SELFAQ.contains(SELFAQ.slots, slot) then
			ClearOverrideBindings(button)
			button:Hide()
		end
	end

	for position, slot in ipairs(SELFAQ.slots) do
		local button = SELFAQ.slotFrames[slot]
		if button then
			button.position = position
			button:Show()
		else
			SELFAQ.createItemButton(slot, position)
		end
	end

	SELFAQ.relayoutBar()
	SELFAQ.bindingSlot()
	SELFAQ.updateAllItems()
end

function SELFAQ.requestRebuild()
	if InCombatLockdown() then
		SELFAQ.pendingRebuild = true
		return
	end

	SELFAQ.rebuildBar()
end
