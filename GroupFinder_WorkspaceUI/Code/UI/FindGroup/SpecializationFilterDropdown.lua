local _, GF = ...
GF = GF.GF or GF

local View = {}
GF.GFUI.SpecializationFilterDropdown = View
local UI = GF.GFUI
local STYLE = GF.SPECIALIZATION_FILTER_STYLE

local closingPicker

local function readableNumber(value)
	return not (issecretvalue and issecretvalue(value)) and type(value) == "number"
		and value == value and value > -math.huge and value < math.huge
end

local function frameRect(frame)
	local x, y, width, height = frame:GetRect()
	if readableNumber(x) and readableNumber(y) and readableNumber(width)
		and readableNumber(height) and width > 0 and height > 0 then
		return x, y, width, height
	end
end

local function menuDirection(menu, dropdown, anchor)
	local x, _, width = frameRect(menu)
	local ownerX, _, ownerWidth = frameRect(dropdown)
	local scale, ownerScale = menu:GetEffectiveScale(), dropdown:GetEffectiveScale()
	if x and ownerX and readableNumber(scale) and readableNumber(ownerScale) then
		return (x + width / 2) * scale < (ownerX + ownerWidth / 2) * ownerScale and -1 or 1
	end
	-- Keep a usable direction if native geometry is not available yet.
	return anchor and type(anchor[1]) == "string" and anchor[1]:find("RIGHT", 1, true) and -1 or 1
end

local function restoreMenu(motion)
	local menu, anchor = motion.menu, motion.anchor
	if menu then
		if anchor then
			menu:ClearAllPoints()
			menu:SetPoint(anchor[1], anchor[2], anchor[3], anchor[4], anchor[5])
		end
		menu:SetAlpha(1)
	end
	motion.menu, motion.anchor = nil, nil
end

local function restorePickerInput(motion)
	local entries = motion.input
	if not entries then return end
	for index = 1, #entries do
		local entry = entries[index]
		local frame = entry.frame
		frame:SetMouseClickEnabled(entry.click)
		frame:SetMouseMotionEnabled(entry.hover)
		frame:EnableMouseWheel(entry.wheel)
		entry.frame, entry.click, entry.hover, entry.wheel = nil, nil, nil, nil
		entries[index] = nil
	end
end

local suspendPickerInput
local function suspendPickerChildren(motion, ...)
	for index = 1, select("#", ...) do suspendPickerInput(select(index, ...), motion) end
end

suspendPickerInput = function(frame, motion)
	local index = #motion.input + 1
	local entry = motion.inputPool[index]
	if not entry then entry = {}; motion.inputPool[index] = entry end
	entry.frame, entry.click, entry.hover, entry.wheel = frame, frame:IsMouseClickEnabled(),
		frame:IsMouseMotionEnabled(), frame:IsMouseWheelEnabled()
	motion.input[index] = entry
	frame:SetMouseClickEnabled(false)
	frame:SetMouseMotionEnabled(false)
	frame:EnableMouseWheel(false)
	suspendPickerChildren(motion, frame:GetChildren())
end

local function finishMotion(picker)
	local motion = picker.motion
	if not motion then return end
	restoreMenu(motion)
	motion.surface:SetScript("OnUpdate", nil)
	motion.surface:Hide()
	restorePickerInput(motion)
	motion.phase = nil
	picker:Hide()
	picker.definition = nil
	picker:SetParent(motion.dropdown)
	if closingPicker == picker then closingPicker = nil end
end

local function motionSurface(picker, dropdown)
	if picker.motion then return picker.motion end
	local surface = CreateFrame("Frame", nil, UIParent)
	surface:Hide()
	surface:EnableMouse(false)
	-- Match MenuStyle1 exactly. This art is shown only after the native menu
	-- releases; the live menu continues to use its original pooled background.
	local background = surface:CreateTexture(nil, "BACKGROUND")
	background:SetAtlas("common-dropdown-bg", false)
	background:SetPoint("TOPLEFT", -10, 3)
	background:SetPoint("BOTTOMRIGHT", 10, -3)
	background:SetAlpha(0.925)
	background:Hide()
	local motion = { surface = surface, background = background, dropdown = dropdown,
		input = {}, inputPool = {} }
	picker.motion = motion
	return motion
end

local function beginOpenMotion(picker, dropdown, menu)
	local motion = motionSurface(picker, dropdown)
	if motion.menu == menu then return end -- Same open menu can be reinitialized.
	motion.menu, motion.phase, motion.elapsed = menu, "opening", 0
	motion.background:Hide()
	menu:SetAlpha(0)
	motion.surface:SetAlpha(1)
	motion.surface:SetScript("OnUpdate", function(_, elapsed)
		if not dropdown:IsVisible() or not menu:IsShown() then
			finishMotion(picker)
			return
		end
		if not motion.anchor then
			-- Initializers precede native screen fitting. Read the final anchor
			-- on the first rendered frame, and leave that resting position intact.
			local point, relative, relativePoint, x, y = menu:GetPoint(1)
			if (issecretvalue and (issecretvalue(point) or issecretvalue(relative)
				or issecretvalue(relativePoint))) or not point
				or not readableNumber(x) or not readableNumber(y) then
				restoreMenu(motion)
				motion.surface:SetScript("OnUpdate", nil)
				motion.surface:Hide()
				motion.phase = nil
				return
			end
			motion.anchor = { point, relative, relativePoint, x, y }
			motion.direction = menuDirection(menu, dropdown, motion.anchor)
		end
		motion.elapsed = motion.elapsed + elapsed
		local progress = math.min(1, motion.elapsed / STYLE.motion.openDuration)
		local eased = 1 - (1 - progress) ^ 3
		local anchor = motion.anchor
		menu:ClearAllPoints()
		menu:SetPoint(anchor[1], anchor[2], anchor[3],
			anchor[4] - STYLE.motion.distance * motion.direction * (1 - eased), anchor[5])
		menu:SetAlpha(eased)
		if progress == 1 then
			motion.phase = "open"
			motion.surface:SetScript("OnUpdate", nil)
			motion.surface:Hide()
		end
	end)
	motion.surface:Show()
end

local function beginCloseMotion(picker, dropdown, menu)
	local motion = picker and picker.motion
	if not motion or motion.menu ~= menu then return end
	local host = picker:GetParent()
	local x, y, width, height = frameRect(menu)
	local hx, hy, hw, hh = frameRect(host)
	local scale, hostScale, parentScale = menu:GetEffectiveScale(),
		host:GetEffectiveScale(), UIParent:GetEffectiveScale()
	local alpha = menu:GetAlpha()
	if not dropdown:IsVisible() or not x or not hx or not readableNumber(alpha)
		or not readableNumber(scale) or not readableNumber(hostScale)
		or not readableNumber(parentScale) or scale <= 0 or parentScale <= 0
		or scale ~= hostScale or alpha <= 0 then
		finishMotion(picker)
		return
	end
	local direction = menuDirection(menu, dropdown, motion.anchor)
	UI.CancelSmoothWheelScrolling(picker.scroll)
	picker.definition = nil -- Dismissal is immediate, even while art is fading.
	local surface = motion.surface
	surface:SetScale(scale / parentScale)
	surface:SetFrameStrata(menu:GetFrameStrata())
	surface:SetFrameLevel(menu:GetFrameLevel())
	surface:SetSize(width, height)
	surface:ClearAllPoints()
	surface:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
	surface:SetAlpha(alpha)
	motion.background:Show()
	picker:SetParent(surface)
	picker:ClearAllPoints()
	picker:SetSize(hw, hh)
	picker:SetPoint("BOTTOMLEFT", surface, "BOTTOMLEFT", hx - x, hy - y)
	suspendPickerInput(picker, motion)
	-- Restore and relinquish the native frame before its compositor pool resets.
	restoreMenu(motion)
	motion.phase, motion.elapsed, closingPicker = "closing", 0, picker
	surface:SetScript("OnUpdate", function(_, elapsed)
		if not dropdown:IsVisible() then finishMotion(picker); return end
		motion.elapsed = motion.elapsed + elapsed
		local progress = math.min(1, motion.elapsed / STYLE.motion.closeDuration)
		local eased = 1 - (1 - progress) ^ 3
		surface:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
			x - STYLE.motion.distance * direction * eased, y)
		surface:SetAlpha(alpha * (1 - eased))
		if progress == 1 then finishMotion(picker) end
	end)
	surface:Show()
end

local ROLE_PRIORITY = { TANK = 1, HEALER = 2, DAMAGER = 3 }

local function specsByRole(specs)
	local ordered = {}
	-- Stable within each role; leave the shared recruitment catalog untouched.
	for priority = 1, 4 do
		for _, spec in ipairs(specs) do
			if (ROLE_PRIORITY[spec.role] or 4) == priority then
				ordered[#ordered + 1] = spec
			end
		end
	end
	return ordered
end

local function countSelected(selected)
	local count = 0
	for _, enabled in pairs(selected or {}) do
		if enabled == true then count = count + 1 end
	end
	return count
end

-- The shortcut follows the same class/role order as the picker. Unknown
-- saved IDs remain visible as placeholders until the catalog is available.
function View:GetSelectedSpecs(selected)
	local entries, known, unknown = {}, {}, {}
	local service = GF.RaidRecruitmentNeeds
	for _, class in ipairs(service and service:GetCatalog() or {}) do
		for _, spec in ipairs(specsByRole(class.specs)) do
			if selected[spec.id] == true then
				entries[#entries + 1] = { id = spec.id, icon = spec.icon, classFile = class.classFile }
				known[spec.id] = true
			end
		end
	end
	for id, enabled in pairs(selected) do
		if enabled == true and not known[id] then unknown[#unknown + 1] = id end
	end
	table.sort(unknown)
	for _, id in ipairs(unknown) do entries[#entries + 1] = { id = id } end
	return entries
end

local function selectionText(definition)
	local L = GF.L or {}
	local count = countSelected(definition.getSelected())
	return count > 0 and string.format(L.FILTER_SPECS_SELECTED or "%d specs selected", count)
		or L.FILTER_SPECS_EMPTY or "None selected"
end

local function font(parent, template, width, size)
	local label = UI.CreateFontString(parent, "OVERLAY", template)
	label._gfFontSizeOverride = size or STYLE.bodyFontSize
	label:SetJustifyH("LEFT")
	label:SetJustifyV("MIDDLE")
	label:SetWordWrap(false)
	label:SetMaxLines(1)
	if width then
		label:SetWidth(width)
		if GF.Font and GF.Font.SetFitWidth then GF.Font.SetFitWidth(label, width, STYLE.minFontSize) end
	end
	if GF.Font and GF.Font.ApplyToFontString then
		GF.Font.ApplyToFontString(label, template)
	end
	return label
end

local function setLabel(label, text)
	label:SetText(text)
	-- Fit after assigning the current localized text, including reused rows.
	if GF.Font and GF.Font.ApplyToFontString then GF.Font.ApplyToFontString(label) end
end

local function createDividerHalf(row, left)
	local texture = row:CreateTexture(nil, "ARTWORK")
	texture:SetPoint("BOTTOMLEFT", row, left and "BOTTOMLEFT" or "BOTTOM", 0, 0)
	texture:SetPoint("BOTTOMRIGHT", row, left and "BOTTOM" or "BOTTOMRIGHT", 0, 0)
	texture:SetHeight(STYLE.dividerHeight)
	local color, alpha = STYLE.dividerColor, STYLE.dividerAlpha
	if texture.SetGradient and CreateColor then
		texture:SetColorTexture(1, 1, 1, 1)
		texture:SetGradient("HORIZONTAL",
			CreateColor(color[1], color[2], color[3], left and 0 or alpha),
			CreateColor(color[1], color[2], color[3], left and alpha or 0))
	else
		texture:SetColorTexture(color[1], color[2], color[3], alpha / 2)
	end
	return texture
end

local function optionText(label, checked)
	local color = checked and (GF.FILTER_TEXT_COLOR or { 1, 0.82, 0 }) or { 1, 1, 1 }
	label:SetTextColor(color[1], color[2], color[3])
end

local function updateMenuCheckButton(check, hovered)
	if hovered ~= nil then check._gfSpecHovered = hovered end
	local active = check:GetChecked() or check._gfSpecHovered
	check:GetNormalTexture():SetAlpha(active and 1 or STYLE.checkIdleAlpha)
end

local function createMenuCheckButton(parent)
	local check = CreateFrame("CheckButton", nil, parent)
	check:SetSize(STYLE.checkSize, STYLE.checkSize)
	-- The bright local cell retains a readable gold edge at small sizes.
	-- Idle dims the same art; hover/selection restore its full intensity.
	local box = check:CreateTexture(nil, "ARTWORK")
	UI.SetFilterCheckTextureState(box, "highlighted")
	UI.SetNativeAtlasSampling(box, true)
	box:SetSize(STYLE.checkSize, STYLE.checkSize)
	check:SetNormalTexture(box)
	box:SetPoint("CENTER")
	local mark = check:CreateTexture(nil, "ARTWORK", nil, 1)
	mark:SetAtlas("common-dropdown-icon-checkmark-yellow", false)
	UI.SetNativeAtlasSampling(mark, true)
	mark:SetSize(STYLE.checkMarkSize, STYLE.checkMarkSize)
	check:SetCheckedTexture(mark)
	mark:SetPoint("CENTER", box, "CENTER", 0, 0)
	updateMenuCheckButton(check, false)
	return check
end

local function layoutOptionCheck(option)
	local check = option.check
	local size, markSize = STYLE.checkSize, STYLE.checkMarkSize
	if PixelUtil and PixelUtil.GetNearestPixelSize then
		local scale = check:GetEffectiveScale()
		-- Protect 720p/768p readability without growing past the row height.
		local maxSize = PixelUtil.GetNearestPixelSize(STYLE.rowHeight - 4, scale)
		size = math.min(maxSize, PixelUtil.GetNearestPixelSize(size, scale, STYLE.checkMinPixels))
		markSize = PixelUtil.GetNearestPixelSize(size * STYLE.checkMarkSize / STYLE.checkSize, scale)
	end
	check:SetSize(size, size)
	check:GetNormalTexture():SetSize(size, size)
	check:GetCheckedTexture():SetSize(markSize, markSize)
	local labelWidth = option:GetWidth() - size - STYLE.roleIconSize - STYLE.textGap * 2 - 4
	option.label:SetWidth(labelWidth)
	if GF.Font and GF.Font.SetFitWidth then
		GF.Font.SetFitWidth(option.label, labelWidth, STYLE.minFontSize)
	end
end

local function refreshPicker(picker)
	local definition = picker.definition
	if not definition then return end
	local selected = definition.getSelected()
	setLabel(picker.summary, selectionText(definition))
	for _, row in ipairs(picker.rows) do
		for _, option in ipairs(row.options) do
			local checked = selected[option.specID] == true
			option.check:SetChecked(checked)
			updateMenuCheckButton(option.check)
			optionText(option.label, checked)
		end
	end
end

local function createOption(picker, row, index)
	local option = CreateFrame("Button", nil, row)
	local column = (index - 1) % STYLE.columns + 1
	local width, offsetX = STYLE.columnWidths[column], STYLE.classWidth
	for previous = 1, column - 1 do offsetX = offsetX + STYLE.columnWidths[previous] end
	option:SetSize(width, STYLE.rowHeight)
	option:SetPoint("TOPLEFT", row, "TOPLEFT", offsetX,
		-math.floor((index - 1) / STYLE.columns) * STYLE.rowHeight)
	option.check = createMenuCheckButton(option)
	option.check:SetPoint("LEFT", option, "LEFT", 0, 0)
	option.roleIcon = option:CreateTexture(nil, "ARTWORK")
	option.roleIcon:SetSize(STYLE.roleIconSize, STYLE.roleIconSize)
	option.roleIcon:SetPoint("LEFT", option.check, "RIGHT", STYLE.textGap, 0)
	option.label = font(option, "GameFontHighlightSmall",
		width - STYLE.checkSize - STYLE.roleIconSize - STYLE.textGap * 2 - 4)
	option.label:SetPoint("LEFT", option.roleIcon, "RIGHT", STYLE.textGap, 0)
	local function layout() layoutOptionCheck(option) end
	option.check:HookScript("OnShow", layout)
	layout()
	local function toggle()
		local definition = picker.definition
		if definition and option.specID then
			definition.toggle(option.specID)
			refreshPicker(picker)
			if UI.PlayCheckButtonSound then UI.PlayCheckButtonSound(option.check) end
		end
	end
	option:SetScript("OnClick", toggle)
	option.check:SetScript("OnClick", toggle)
	local function enter() updateMenuCheckButton(option.check, true) end
	local function leave() updateMenuCheckButton(option.check, false) end
	option:SetScript("OnEnter", enter)
	option:SetScript("OnLeave", leave)
	option:HookScript("OnHide", leave)
	option.check:HookScript("OnEnter", enter)
	option.check:HookScript("OnLeave", leave)
	return option
end

local function createPicker(dropdown)
	local picker = CreateFrame("Frame", nil, dropdown)
	picker:Hide()
	picker.rows = {}
	picker.title = font(picker, "GameFontNormal", nil, STYLE.titleFontSize)
	picker.title:SetPoint("TOPLEFT", picker, "TOPLEFT", STYLE.inset, -STYLE.inset)
	picker.hint = font(picker, "GameFontHighlightSmall", nil, STYLE.metaFontSize)
	picker.hint:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -STYLE.inset, -STYLE.inset)
	picker.hint:SetTextColor(0.65, 0.65, 0.65)
	picker.scroll = UI.CreateScrollFrame(picker, { rowHeight = STYLE.rowHeight })
	picker.scroll:SetPoint("TOPLEFT", picker, "TOPLEFT", STYLE.inset, -STYLE.headerHeight)
	picker.scroll:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT",
		-STYLE.inset - STYLE.scrollbarWidth - STYLE.scrollbarGap, STYLE.footerHeight)
	picker.body = CreateFrame("Frame", nil, picker.scroll)
	picker.body:SetSize(1, 1)
	picker.scroll:SetScrollChild(picker.body)
	picker.scrollBar = UI.BindMinimalScrollBar(picker.scroll, STYLE.scrollbarGap, picker)
	picker.scrollBar:SetWidth(STYLE.scrollbarWidth)
	UI.BindSmoothWheelScrolling(picker.scroll)
	UI.BindSmoothWheelScrollBar(picker.scroll, picker.scrollBar)
	UI.BindScrollFrameEdgeFade(picker.scroll, picker.body, STYLE.edgeFade)
	picker.summary = font(picker, "GameFontHighlightSmall", nil, STYLE.metaFontSize)
	picker.summary:SetPoint("LEFT", picker, "BOTTOMLEFT", STYLE.inset, STYLE.footerHeight / 2)
	picker.clear = UI.CreatePanelButton(picker, "", GF.PANEL_BUTTON_STANDARD_W)
	picker.clear:SetPoint("RIGHT", picker, "BOTTOMRIGHT", -STYLE.inset, STYLE.footerHeight / 2)
	picker.clear:SetScript("OnClick", function()
		if picker.definition then
			picker.definition.clear()
			refreshPicker(picker)
		end
	end)
	return picker
end

local function initializePicker(dropdown, host, definition, catalog, menu)
	if closingPicker then finishMotion(closingPicker) end
	local picker = dropdown._gfSpecPicker
	if not picker then
		picker = createPicker(dropdown)
		dropdown._gfSpecPicker = picker
	end
	picker.definition = definition
	local lineCount = 0
	for _, class in ipairs(catalog) do
		lineCount = lineCount + math.ceil(#class.specs / STYLE.columns)
	end
	local bodyWidth = STYLE.classWidth
	for _, width in ipairs(STYLE.columnWidths) do bodyWidth = bodyWidth + width end
	local height = STYLE.headerHeight + STYLE.footerHeight
		+ math.min(STYLE.visibleRows, lineCount) * STYLE.rowHeight + STYLE.contentEdgePadding * 2
	-- MenuStyle1 adds 20 to this width. Use 12 of that existing right-side
	-- space for wider option gaps without enlarging the native menu.
	host:SetSize(STYLE.menuWidth, height)
	picker:SetParent(host)
	picker:ClearAllPoints()
	picker:SetAllPoints(host)
	-- Keep the native menu's background and border as one unmodified surface.
	setLabel(picker.title, definition.title)
	setLabel(picker.hint, (GF.L or {}).FILTER_SPECS_MULTI or "Multiple selections")
	picker.clear:SetText((GF.L or {}).FILTER_SPECS_CLEAR or "Clear")
	picker.body:SetSize(bodyWidth, lineCount * STYLE.rowHeight + STYLE.contentEdgePadding * 2)
	for _, row in ipairs(picker.rows) do row:Hide() end
	local offsetY = STYLE.contentEdgePadding
	for index, class in ipairs(catalog) do
		local row = picker.rows[index]
		if not row then
			row = CreateFrame("Frame", nil, picker.body)
			row.options = {}
			row.label = font(row, "GameFontHighlightSmall", STYLE.classWidth - 6)
			row.label:SetPoint("LEFT", row, "TOPLEFT", 0, -STYLE.rowHeight / 2)
			row.dividerLeft = createDividerHalf(row, true)
			row.dividerRight = createDividerHalf(row, false)
			picker.rows[index] = row
		end
		local rowHeight = math.ceil(#class.specs / STYLE.columns) * STYLE.rowHeight
		row:SetSize(bodyWidth, rowHeight)
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", picker.body, "TOPLEFT", 0, -offsetY)
		offsetY = offsetY + rowHeight
		setLabel(row.label, class.name)
		local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class.classFile]
		row.label:SetTextColor(color and color.r or 1, color and color.g or 1, color and color.b or 1)
		for _, option in ipairs(row.options) do option:Hide() end
		for column, spec in ipairs(specsByRole(class.specs)) do
			local option = row.options[column]
			if not option then
				option = createOption(picker, row, column)
				row.options[column] = option
			end
			option.specID = spec.id
			local atlas = GF.ROLE_ICON_ATLAS[spec.role] or GF.ROLE_ICON_ATLAS.DEFAULT
			UI.TrySetAtlas(option.roleIcon, atlas, false)
			setLabel(option.label, spec.name)
			option:Show()
		end
		row:Show()
	end
	UI.CancelSmoothWheelScrolling(picker.scroll)
	picker.scroll:SetVerticalScroll(0)
	refreshPicker(picker)
	picker:Show()
	UI.UpdateScrollFrame(picker.scroll)
	-- The native menu owns dismissal, Escape and screen fitting. Return our
	-- reusable subtree before its generic host goes back into Blizzard's pool.
	host:SetScript("OnHide", function()
		if picker:GetParent() ~= host then return end
		UI.CancelSmoothWheelScrolling(picker.scroll)
		if picker.motion then finishMotion(picker) end
		picker:Hide()
		picker.definition = nil
		picker:SetParent(dropdown)
	end)
	if menu then beginOpenMotion(picker, dropdown, menu) end
end

function View:Refresh(dropdown)
	local definition = dropdown._gfSpecFilterDefinition
	if not definition then return end
	local label = selectionText(definition)
	if definition.renderSummary then
		definition.renderSummary()
	else
		dropdown:SetText(label)
		if dropdown.Text then dropdown.Text:SetText(label) end
	end
	if dropdown._gfSpecPicker then refreshPicker(dropdown._gfSpecPicker) end
end

function View:Release(dropdown)
	dropdown:CloseMenu()
	if dropdown._gfSpecPicker then finishMotion(dropdown._gfSpecPicker) end
	dropdown._gfSpecFilterDefinition = nil
end

function View:Bind(dropdown, definition)
	dropdown._gfSpecFilterDefinition = definition
	if not dropdown._gfSpecFilterCleanup then
		dropdown._gfSpecFilterCleanup = true
		dropdown:HookScript("OnHide", function()
			-- Parent windows also hide this control. Keep its binding until the
			-- filter pool actually reassigns it; same-context reopen only syncs.
			dropdown:CloseMenu()
			if dropdown._gfSpecPicker then finishMotion(dropdown._gfSpecPicker) end
		end)
	end
	if dropdown.SetMenuAnchor and AnchorUtil then
		dropdown:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPLEFT", dropdown, "TOPRIGHT", 8, 0))
	end
	dropdown:SetSelectionText(function()
		local current = dropdown._gfSpecFilterDefinition
		return current and not current.renderSummary and selectionText(current) or ""
	end)
	dropdown:SetupMenu(function(_, root)
		local current = dropdown._gfSpecFilterDefinition
		if not current then return end
		local catalog = GF.RaidRecruitmentNeeds:GetCatalog()
		if #catalog == 0 then
			root:CreateTitle((GF.L or {}).FILTER_SPECS_UNAVAILABLE or "Specializations unavailable")
			return
		end
		root:SetTag("GROUPFINDER_SPECIALIZATION_FILTER")
		local animate = current.animate and type(root.AddMenuReleasedCallback) == "function"
		if animate then
			root:AddMenuReleasedCallback(function(menu)
				beginCloseMotion(dropdown._gfSpecPicker, dropdown, menu)
			end)
		end
		local element = root:CreateFrame()
		element:AddInitializer(function(host, _, menu)
			initializePicker(dropdown, host, current, catalog, animate and menu or nil)
		end)
	end)
	self:Refresh(dropdown)
end
