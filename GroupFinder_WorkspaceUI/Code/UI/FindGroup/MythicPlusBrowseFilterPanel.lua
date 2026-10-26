local _, GF = ...
GF = GF.GF or GF

GF.MythicPlusBrowseFilterPanel = GF.MythicPlusBrowseFilterPanel or {}
local Panel = GF.MythicPlusBrowseFilterPanel
local STYLE = GF.MPLUS_BROWSE_SIDEBAR_STYLE
local SPACING = GF.MPLUS_LFG_SIDEBAR_SPACING
local ACTION_STYLE = GF.MPLUS_LFG_SIDEBAR_ACTION_STYLE

local PANEL_INSET_X = 8
local PANEL_CONTENT_W = (GF.NAV_WIDTH or 180) - PANEL_INSET_X * 2
local FILTER_OUTER_W = GF.MPLUS_BROWSE_FILTER_OUTER_W
	or PANEL_CONTENT_W
local CARD_FRAME_OUTSET_X = math.floor(
	(FILTER_OUTER_W - PANEL_CONTENT_W) / 2
)
local CARD_FRAME_LAYOUT_X =
	PANEL_INSET_X - CARD_FRAME_OUTSET_X
local CARD_FRAME_W = FILTER_OUTER_W
local NATIVE_CONTROL_W = GF.MPLUS_LFG_SIDEBAR_NATIVE_CONTROL_W
local NATIVE_CONTROL_OFFSET_X = math.floor(
	(PANEL_CONTENT_W - NATIVE_CONTROL_W) / 2
)
local HEADER_TOP_OFFSET = GF.BROWSE_HEADER_TOP_OFFSET or -20
local HEADER_H = GF.SUBTITLE_HEADER_H or 26
local HEADER_TEXT_SIZE = GF.BROWSE_HEADER_TEXT_SIZE or 14
local HEADER_TEXT_OFFSET_Y = GF.BROWSE_HEADER_TEXT_CENTER_OFFSET_Y or 4
local CONTENT_TOP_GAP = SPACING.contentTopGap
local CONTENT_OFFSET_X = -1
local SECTION_CONTROL_GAP = SPACING.titleControlGap
local BLOCK_GAP = SPACING.sectionGap
local SECTION_TITLE_H = SPACING.sectionTitleHeight
local SECTION_TITLE_TEXT_SIZE = GF.CREATE_MANAGER_TITLE_TEXT_SIZE
	or GF.BROWSE_HEADER_TEXT_SIZE
	or 14
local CONTROL_H = 26
local ROLE_ICON_SIZE = GF.ROLE_ICON_SIZE or 18
local ROLE_CARD_ICON_SIZE = STYLE.roleIconSize
local FILTER_LABEL_TEXT_SIZE = GF.MPLUS_BROWSE_FILTER_LABEL_TEXT_SIZE or 12
local PRESENCE_CHOICE_TEXT_SIZE = 11
local MATCH_SLOT_SIZE = GF.MPLUS_BROWSE_PROJECTION_SLOT_SIZE or 20
local MATCH_ROLE_ICON_SIZE =
	GF.MPLUS_BROWSE_ROLE_PROJECTION_ICON_SIZE or 20
local MATCH_ICON_START_GAP = GF.MPLUS_BROWSE_PROJECTION_START_GAP or 5
local MATCH_ICON_GAP = GF.MPLUS_BROWSE_PROJECTION_ICON_GAP or 1
local REQUIRED_SPEC_VISIBLE_COUNT = 4
local REQUIRED_SPEC_STACK_ALPHA = { 0.90, 0.80, 0.70 }
local REQUIRED_SPEC_STACK_OFFSET_X = 3
local REQUIRED_SPEC_STACK_SIZE_STEP = 3
local REQUIRED_SPEC_STACK_RING_ALPHA = 0.90
local PROJECTION_TRANSITION_DURATION = 0.18
local PROJECTION_TRANSITION_SCALE = 0.82
local REQUIRED_SPEC_FIELD_H = MATCH_SLOT_SIZE
local REQUIRED_SPEC_ICON_SIZE = GF.MPLUS_BROWSE_SPEC_PROJECTION_ICON_SIZE or 18
local REQUIRED_SPEC_ICON_INSET = GF.MPLUS_BROWSE_SPEC_PROJECTION_ICON_INSET or 2.25
local REQUIRED_SPEC_FIELD_INSET = (MATCH_SLOT_SIZE - REQUIRED_SPEC_ICON_SIZE) / 2
local REQUIRED_SPEC_SLOT_PITCH = MATCH_SLOT_SIZE + MATCH_ICON_GAP
local REQUIRED_SPEC_ARROW_RESERVE = MATCH_SLOT_SIZE
-- Selector-only chevron: half the native MinimalScrollBar stepper's 17x11
-- aspect, leaving the original fifth slot and its click target unchanged.
local REQUIRED_SPEC_ARROW_ATLAS = "minimal-scrollbar-arrow-bottom"
local REQUIRED_SPEC_ARROW_W, REQUIRED_SPEC_ARROW_H = 8.5, 5.5
local REQUIRED_SPEC_ARROW_COLOR = { 165 / 255, 150 / 255, 108 / 255, 1 }
local MATCH_LABEL_W = GF.MPLUS_BROWSE_MATCH_LABEL_W or 24
local MATCH_LABEL_FIT_W = GF.MPLUS_BROWSE_MATCH_LABEL_FIT_W
	or math.max(1, MATCH_LABEL_W - 1)
local MATCH_LABEL_MIN_FONT_SIZE =
	GF.MPLUS_BROWSE_MATCH_LABEL_MIN_FONT_SIZE or 8
local MAX_PROJECTION_MEMBERS = GF.MPLUS_BROWSE_PROJECTION_MAX_MEMBERS or 5
local SMALL_CHECK_SIZE = 16
local MATCH_CHECK_W = GF.MPLUS_BROWSE_MATCH_CHECK_W or SMALL_CHECK_SIZE
local MATCH_CHECK_H = GF.MPLUS_BROWSE_MATCH_CHECK_H or SMALL_CHECK_SIZE
local MATCH_CHECK_LABEL_GAP =
	GF.MPLUS_BROWSE_MATCH_CHECK_LABEL_GAP or 4
local MATCH_ROW_VISUAL_OFFSET_X =
	GF.MPLUS_BROWSE_MATCH_ROW_VISUAL_OFFSET_X or -0.75
local MATCH_CHECK_ATLAS_OFFSET_X =
	GF.MPLUS_BROWSE_MATCH_CHECK_ATLAS_OFFSET_X or 0
local MATCH_CHECK_ATLAS_OFFSET_Y =
	GF.MPLUS_BROWSE_MATCH_CHECK_ATLAS_OFFSET_Y or 0
local MATCH_CHECK_MARK_OFFSET_X =
	GF.MPLUS_BROWSE_MATCH_CHECK_MARK_OFFSET_X or 0
local MATCH_CHECK_MARK_OFFSET_Y =
	GF.MPLUS_BROWSE_MATCH_CHECK_MARK_OFFSET_Y or 0
local MATCH_CHECK_ATLAS = GF.MPLUS_BROWSE_MATCH_CHECK_ATLAS or {
	normal = "keybind-bg",
	hover = "keybind-bg_active",
	checked = "keybind-bg_active",
}
local MATCH_ROW_CONTENT_W =
	MATCH_CHECK_W
	+ MATCH_CHECK_LABEL_GAP
	+ MATCH_LABEL_W
	+ MATCH_ICON_START_GAP
	+ MATCH_SLOT_SIZE * MAX_PROJECTION_MEMBERS
	+ MATCH_ICON_GAP * math.max(0, MAX_PROJECTION_MEMBERS - 1)
local DUNGEON_BLOCK_H = SECTION_TITLE_H + SECTION_CONTROL_GAP + CONTROL_H
local MATCH_ROW_H = SPACING.rowHeight
local MATCH_CARD_H = SPACING.cardInsetY * 2 + MATCH_ROW_H * 2
local MATCH_ROLE_ROW_TOP = SPACING.cardInsetY
local MATCH_SPEC_ROW_TOP = MATCH_ROLE_ROW_TOP + MATCH_ROW_H
local MATCH_BLOCK_H = SECTION_TITLE_H + SECTION_CONTROL_GAP + MATCH_CARD_H
local THRESHOLD_LABEL_TOP_INSET = SPACING.thresholdTopInset
local THRESHOLD_CONTROL_BOTTOM = SPACING.thresholdBottomInset
local THRESHOLD_CONTROL_H = GF.FILTER_NUMBER_INPUT_H or 20
local THRESHOLD_BLOCK_H = THRESHOLD_LABEL_TOP_INSET + SECTION_TITLE_H
	+ SECTION_CONTROL_GAP + THRESHOLD_CONTROL_H + THRESHOLD_CONTROL_BOTTOM
local SEARCH_BLOCK_H = GF.SUBTITLE_SEARCH_H or 26
local ACTION_BLOCK_H = ACTION_STYLE.buttonHeight
local ACTION_BUTTON_GAP = ACTION_STYLE.gap
local ACTION_BUTTON_W = ACTION_STYLE.buttonWidth
local DUNGEON_DROPDOWN_TEXT_W = math.max(
	1,
	NATIVE_CONTROL_W - 44
)
local MATCH_EMPTY_ICON_ALPHA = GF.MPLUS_BROWSE_PROJECTION_EMPTY_ALPHA
	or 0.72
local MATCH_EMPTY_DISABLED_ICON_TINT =
	GF.MPLUS_BROWSE_PROJECTION_EMPTY_DISABLED_TINT or 0.72
local FILTER_DISABLED_ICON_TINT =
	GF.MPLUS_BROWSE_FILTER_DISABLED_ICON_TINT or 0.58
local FILTER_DISABLED_TEXT_COLOR = GF.MPLUS_BROWSE_FILTER_DISABLED_TEXT_COLOR
	or { 0.48, 0.47, 0.44, 1 }
local FILTER_ENABLED_TEXT_COLOR = GF.BROWSE_HEADER_TEXT_COLOR
	or { 1, 0.82, 0, 1 }
local DUNGEON_DISABLED_TITLE_COLOR =
	(GF.CREATE_MANAGER_DISABLED_VISUAL or {}).labelTextColor
	or FILTER_DISABLED_TEXT_COLOR
local CHECK_DISABLED_TINT =
	GF.MPLUS_BROWSE_CHECK_DISABLED_TINT or 0.72
local CHECK_DISABLED_ALPHA =
	GF.MPLUS_BROWSE_CHECK_DISABLED_ALPHA or 1
local ROLE_PROJECTION_PRIORITY = {
	TANK = 1,
	HEALER = 2,
	DAMAGER = 3,
	DEFAULT = 4,
	NONE = 4,
}

local ROLE_DEFS = {
	{
		key = "TANK",
		stateKey = "tankPresence",
		labelKey = "MPLUS_BROWSE_FILTER_ROLE_TANK",
		label = "坦克",
	},
	{
		key = "HEALER",
		stateKey = "healerPresence",
		labelKey = "MPLUS_BROWSE_FILTER_ROLE_HEALER",
		label = "治疗",
	},
	{
		key = "DAMAGER",
		stateKey = "damagerPresence",
		labelKey = "MPLUS_BROWSE_FILTER_ROLE_DAMAGER",
		label = "输出",
	},
}
local ROLE_CARD_H = SPACING.cardInsetY * 2 + SPACING.rowHeight * #ROLE_DEFS
local PRESENCE_BLOCK_H = SECTION_TITLE_H + SECTION_CONTROL_GAP + ROLE_CARD_H

local function localized(key, fallback, ...)
	local value = GF.L and GF.L[key]
	if type(value) ~= "string" or value == "" then
		value = fallback
	end
	if select("#", ...) > 0 then
		local ok, formatted = pcall(string.format, value, ...)
		return ok and formatted or value
	end
	return value
end

local function wrapTextInColor(text, color)
	if color and type(color.WrapTextInColorCode) == "function" then
		return color:WrapTextInColorCode(text)
	end
	return text
end

local function getLeaderScoreTooltipText()
	local restriction = localized(
		"MPLUS_BROWSE_FILTER_LEADER_SCORE_RESTRICTION",
		"不得高于"
	)
	restriction = wrapTextInColor(restriction, RED_FONT_COLOR)
	return localized(
		"MPLUS_BROWSE_FILTER_LEADER_SCORE_TIP",
		"设定值%s自身大秘境总分",
		restriction
	)
end

local function showLeaderScoreTooltip(owner)
	if not (
		owner
		and GameTooltip
		and GameTooltip.SetText
		and GF.GFUI.BeginGameTooltipAbove
		and GF.GFUI.ShowGameTooltip
	) then
		return
	end
	GF.GFUI.BeginGameTooltipAbove(owner, "LEFT")
	local r, g, b = 1, 0.82, 0
	local baseColor = NORMAL_FONT_COLOR
	if baseColor and baseColor.GetRGB then
		r, g, b = baseColor:GetRGB()
	end
	GameTooltip:SetText(getLeaderScoreTooltipText(), r, g, b, 1, true)
	GF.GFUI.ShowGameTooltip()
end

local function applyFontSize(fontString, template, size)
	if not fontString then
		return
	end
	fontString._gfFontSizeOverride = size
	fontString._gfFontFlagsOverride = ""
	if GF.Font and GF.Font.ApplyToFontString then
		GF.Font.ApplyToFontString(
			fontString,
			template or "GameFontNormal"
		)
	elseif fontString.GetFont and fontString.SetFont then
		local path = fontString:GetFont()
		if path then
			fontString:SetFont(path, size, "")
		end
	end
end

local function fitFontToWidth(fontString, width, minimumSize)
	if not fontString then
		return
	end
	if GF.Font and GF.Font.SetFitWidth then
		GF.Font.SetFitWidth(fontString, width, minimumSize)
	end
end

local function setDropdownText(dropdown, text)
	if not dropdown then
		return
	end
	if dropdown.SetText then
		dropdown:SetText(text or "")
	elseif dropdown.SetDefaultText then
		dropdown:SetDefaultText(text or "")
	end
	if dropdown.Text then
		fitFontToWidth(
			dropdown.Text,
			DUNGEON_DROPDOWN_TEXT_W,
			8
		)
	end
end

local function normalizeBool(value)
	return value == true or value == 1
end

local function normalizePresence(value)
	if value == "missing" or value == "existing" then
		return value
	end
	return nil
end

local function normalizeNumber(value, maximum)
	value = math.floor((tonumber(value) or 0) + 0.0001)
	if value < 0 then
		value = 0
	elseif maximum and value > maximum then
		value = maximum
	end
	return value
end

local function normalizeOpenSlots(value)
	value = math.floor((tonumber(value) or 1) + 0.0001)
	if value < 1 then
		return 1
	elseif value > 4 then
		return 4
	end
	return value
end

local function setEnabledTextColor(fontString, enabled, enabledColor)
	if not fontString then
		return
	end
	local color = enabled and (enabledColor or FILTER_ENABLED_TEXT_COLOR)
		or FILTER_DISABLED_TEXT_COLOR
	fontString:SetTextColor(unpack(color))
end

local function setIconEnabledVisual(texture, enabled)
	if not texture then
		return
	end
	if texture.SetDesaturated then
		texture:SetDesaturated(not enabled)
	end
	if texture.SetVertexColor then
		if enabled then
			texture:SetVertexColor(1, 1, 1, 1)
		else
			texture:SetVertexColor(
				FILTER_DISABLED_ICON_TINT,
				FILTER_DISABLED_ICON_TINT,
				FILTER_DISABLED_ICON_TINT,
				1
			)
		end
	end
end

local function setCardChromeEnabledVisual(frame, enabled)
	if not frame then
		return
	end
	if GF.GFUI.SetControlCardChromeEnabledVisual then
		GF.GFUI.SetControlCardChromeEnabledVisual(frame, enabled, {
			disabledTint = CHECK_DISABLED_TINT,
			alpha = 1,
		})
	end
end

local function setInputEnabled(input, enabled)
	if not input then
		return
	end
	if not enabled and input.HasFocus and input:HasFocus()
		and input.ClearFocus then
		input._gfSuppressCommit = true
		input:ClearFocus()
		input._gfSuppressCommit = nil
	end
	if input.SetEnabled then
		input:SetEnabled(enabled)
	end
	if input.EnableMouse then
		input:EnableMouse(enabled)
	end
	if GF.GFUI.SetFilterNumberBoxVisualEnabled then
		GF.GFUI.SetFilterNumberBoxVisualEnabled(input, enabled)
	elseif GF.GFUI.UpdateFilterNumberBox then
		GF.GFUI.UpdateFilterNumberBox(input)
	end
end

local function normalizeRoleToken(role)
	if type(role) ~= "string" then
		return nil
	end
	role = role:upper()
	if role == "HEAL" then
		return "HEALER"
	end
	if role == "DPS" then
		return "DAMAGER"
	end
	if role == "TANK" or role == "HEALER" or role == "DAMAGER" then
		return role
	end
	return nil
end

local function getCurrentSpecializationSnapshot()
	local service = GF.SpecializationInfo
	if not (service and type(service.GetCurrentSnapshot) == "function") then
		return nil
	end
	local ok, snapshot = pcall(service.GetCurrentSnapshot)
	return ok and type(snapshot) == "table" and snapshot or nil
end

local function getCurrentSpecializationRole(snapshot)
	snapshot = type(snapshot) == "table"
		and snapshot or getCurrentSpecializationSnapshot()
	return snapshot and normalizeRoleToken(snapshot.specRole) or nil
end

local function optionKey(option, index)
	if type(option) ~= "table" then
		return tostring(option or index)
	end
	return tostring(
		option.key
			or option.dungeonKey
			or option.activityID
			or option.groupID
			or option.mapID
			or index
	)
end

local function optionLabel(option, index)
	if type(option) ~= "table" then
		return tostring(option or index)
	end
	return option.label
		or option.name
		or option.shortName
		or (option.source and (option.source.label or option.source.name))
		or localized(
			"MPLUS_BROWSE_FILTER_DUNGEON_FALLBACK_FMT",
			"地下城 %d",
			index
		)
end

local function tableContainsKey(values, key)
	if type(values) ~= "table" then
		return false
	end
	if values[key] ~= nil then
		return values[key] == true or values[key] == 1
	end
	for storedKey, selected in pairs(values) do
		if tostring(storedKey) == tostring(key)
			and (selected == true or selected == 1) then
			return true
		end
	end
	for _, value in ipairs(values) do
		if tostring(value) == tostring(key) then
			return true
		end
	end
	return false
end

local function createSectionContainer(parent, height)
	local block = CreateFrame("Frame", nil, parent)
	block:SetSize(PANEL_CONTENT_W, height)
	return block
end

local function createCardBlock(parent, height)
	local block = createSectionContainer(parent, height)
	block:SetWidth(CARD_FRAME_W)
	if block.SetClipsChildren then
		block:SetClipsChildren(true)
	end
	block._gfLayoutX = CARD_FRAME_LAYOUT_X
	block._gfLayoutWidth = CARD_FRAME_W
	if GF.GFUI.ApplyControlCardChrome then
		GF.GFUI.ApplyControlCardChrome(block, {
			state = "normal",
			displayMargin = GF.CONTROL_FRAME_DISPLAY_MARGIN or 8,
		})
	end
	return block
end

local function createSectionTitle(parent, text, horizontalInset)
	horizontalInset = tonumber(horizontalInset) or 0
	local titleInset = GF.MPLUS_LFG_SIDEBAR_SECTION_TITLE_INSET_X or 2
	local title = GF.GFUI.CreateFontString(parent, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOPLEFT", parent, "TOPLEFT", titleInset + horizontalInset, 0)
	title:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -(titleInset + horizontalInset), 0)
	title:SetHeight(SECTION_TITLE_H)
	title:SetJustifyH("LEFT")
	title:SetJustifyV("MIDDLE")
	title:SetMaxLines(1)
	title:SetWordWrap(false)
	title:SetText(text)
	title:SetTextColor(1, 0.82, 0)
	applyFontSize(title, "GameFontNormal", SECTION_TITLE_TEXT_SIZE)
	title._gfSidebarFitWidth = math.max(
		1,
		(parent:GetWidth() or PANEL_CONTENT_W)
			- (titleInset * 2)
			- (horizontalInset * 2)
	)
	fitFontToWidth(title, title._gfSidebarFitWidth, 10)
	return title
end

local function createSmallCheck(parent, opts)
	opts = type(opts) == "table" and opts or {}
	return GF.GFUI.CreateFilterCheckButton(parent, {
		size = opts.size or SMALL_CHECK_SIZE,
		width = opts.width,
		height = opts.height,
		markSize = 13,
		showMark = opts.showMark,
		atlasStates = opts.atlasStates,
		atlasWidth = opts.atlasWidth,
		atlasHeight = opts.atlasHeight,
		atlasOffsetX = opts.atlasOffsetX,
		atlasOffsetY = opts.atlasOffsetY,
		markOffsetX = opts.markOffsetX,
		markOffsetY = opts.markOffsetY,
		disabledTint = opts.disabledTint,
		disabledAlpha = opts.disabledAlpha,
	})
end

local function createRoleFilterCheck(parent)
	return createSmallCheck(parent, {
		width = MATCH_CHECK_W,
		height = MATCH_CHECK_H,
		showMark = true,
		atlasStates = MATCH_CHECK_ATLAS,
		atlasWidth = MATCH_CHECK_W,
		atlasHeight = MATCH_CHECK_H,
		atlasOffsetX = MATCH_CHECK_ATLAS_OFFSET_X,
		atlasOffsetY = MATCH_CHECK_ATLAS_OFFSET_Y,
		markOffsetX = MATCH_CHECK_MARK_OFFSET_X,
		markOffsetY = MATCH_CHECK_MARK_OFFSET_Y,
		disabledTint = CHECK_DISABLED_TINT,
		disabledAlpha = CHECK_DISABLED_ALPHA,
	})
end

local function createRoleTexture(parent, role)
	local texture = parent:CreateTexture(nil, "ARTWORK")
	texture:SetSize(ROLE_ICON_SIZE, ROLE_ICON_SIZE)
	local atlas = GF.ROLE_ICON_ATLAS and GF.ROLE_ICON_ATLAS[role]
	if atlas then
		if GF.GFUI.TrySetAtlas then
			GF.GFUI.TrySetAtlas(texture, atlas, false)
		elseif texture.SetAtlas then
			pcall(texture.SetAtlas, texture, atlas, false)
		end
	end
	return texture
end

local function attachMatchCheckTooltip(
	check,
	tooltipKey,
	fallbackText,
	termKey,
	termFallback
)
	local function showTooltip(owner)
		if not GameTooltip or not check:IsEnabled() then
			return
		end
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
		GameTooltip:ClearLines()
		local text = localized(tooltipKey, fallbackText)
		if termKey then
			local term = localized(termKey, termFallback)
			text = localized(tooltipKey, fallbackText, wrapTextInColor(term, GREEN_FONT_COLOR))
		end
		if GameTooltip_AddNormalLine then
			GameTooltip_AddNormalLine(GameTooltip, text, true)
		else
			GameTooltip:AddLine(text, 1, 1, 1, true)
		end
		GameTooltip:Show()
	end
	local function hideTooltip(owner)
		if GameTooltip and GameTooltip:GetOwner() == owner then
			GameTooltip:Hide()
		end
	end

	check:HookScript("OnEnter", showTooltip)
	check:HookScript("OnLeave", hideTooltip)
	check:HookScript("OnHide", hideTooltip)
end

local function createMatchRow(
	parent,
	y,
	labelText,
	tooltipKey,
	tooltipFallback,
	tooltipTermKey,
	tooltipTermFallback,
	onClick
)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(MATCH_ROW_CONTENT_W, MATCH_ROW_H)
	row:SetPoint(
		"TOP",
		parent,
		"TOP",
		MATCH_ROW_VISUAL_OFFSET_X,
		y
	)

	local check = createRoleFilterCheck(row)
	check:SetPoint("LEFT", row, "LEFT", 0, 0)
	check:SetScript("OnClick", function(self)
		onClick(self:GetChecked() == true)
	end)

	local label = GF.GFUI.CreateFontString(row, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint(
		"LEFT",
		check,
		"RIGHT",
		MATCH_CHECK_LABEL_GAP,
		0
	)
	label:SetWidth(MATCH_LABEL_W)
	label:SetJustifyH("CENTER")
	label:SetJustifyV("MIDDLE")
	label:SetMaxLines(1)
	label:SetWordWrap(false)
	label:SetText(labelText)
	label:SetTextColor(unpack(STYLE.bodyColor))
	applyFontSize(label, "GameFontHighlightSmall", FILTER_LABEL_TEXT_SIZE)
	fitFontToWidth(
		label,
		MATCH_LABEL_FIT_W,
		MATCH_LABEL_MIN_FONT_SIZE
	)

	row.check = check
	row.label = label
	attachMatchCheckTooltip(
		check,
		tooltipKey,
		tooltipFallback,
		tooltipTermKey,
		tooltipTermFallback
	)
	return row
end

local function updatePresenceChoice(choice)
	if not choice then
		return
	end
	local enabled = not choice.IsEnabled or choice:IsEnabled()
	local checked = choice:GetChecked() == true or choice:GetChecked() == 1
	if choice.indicator then
		choice.indicator:SetEnabled(enabled)
		choice.indicator:SetChecked(checked)
		if GF.GFUI.SetFilterCheckButtonHovered then
			GF.GFUI.SetFilterCheckButtonHovered(
				choice.indicator,
				enabled and choice._gfHovered and not checked
			)
		end
	end
	setEnabledTextColor(choice.label, enabled, STYLE.bodyColor)
end

local function syncPresenceChoiceHover(choice)
	if not choice then
		return
	end
	local enabled = not choice.IsEnabled or choice:IsEnabled()
	local hovered = enabled
		and choice.IsMouseMotionFocus
		and choice:IsMouseMotionFocus() == true
	choice._gfHovered = hovered and true or nil
	updatePresenceChoice(choice)
end

local function clearPresenceChoiceHover(choice)
	if not choice then
		return
	end
	choice._gfHovered = nil
	updatePresenceChoice(choice)
end

local function createPresenceChoice(parent, width, height, text)
	local choice = CreateFrame("CheckButton", nil, parent)
	if GF.GFUI.InstallCheckButtonSounds then GF.GFUI.InstallCheckButtonSounds(choice) end
	choice:SetSize(width, height)
	local indicator = createRoleFilterCheck(choice)
	indicator:EnableMouse(false)
	-- The keybind atlas is optically shifted inside its logical click target.
	indicator:SetPoint("LEFT", choice, "LEFT", -MATCH_CHECK_ATLAS_OFFSET_X, 0)
	local label = GF.GFUI.CreateFontString(choice, "OVERLAY", "GameFontHighlightSmall")
	local labelX = MATCH_CHECK_W + STYLE.roleChoiceLabelGap
	label:SetPoint("LEFT", choice, "LEFT", labelX, 0)
	label:SetSize(math.max(1, width - labelX), height)
	label:SetJustifyH("LEFT")
	label:SetJustifyV("MIDDLE")
	label:SetMaxLines(1)
	label:SetWordWrap(false)
	label:SetText(text)
	applyFontSize(label, "GameFontHighlightSmall", PRESENCE_CHOICE_TEXT_SIZE)
	fitFontToWidth(label, label:GetWidth(), 8)

	choice.indicator = indicator
	choice.label = label
	choice._gfNativeSetChecked = choice.SetChecked
	choice.SetChecked = function(self, checked, ...)
		self:_gfNativeSetChecked(checked, ...)
		updatePresenceChoice(self)
	end
	choice:HookScript("OnShow", syncPresenceChoiceHover)
	choice:HookScript("OnHide", clearPresenceChoiceHover)
	choice:HookScript("OnEnable", syncPresenceChoiceHover)
	choice:HookScript("OnDisable", clearPresenceChoiceHover)
	choice:HookScript("OnEnter", syncPresenceChoiceHover)
	choice:HookScript("OnLeave", clearPresenceChoiceHover)
	updatePresenceChoice(choice)
	return choice
end

local function createPresenceRow(parent, definition, width, height)
	local row = createSectionContainer(parent, height)
	row:SetWidth(width)
	local icon = createRoleTexture(row, definition.key)
	icon:SetSize(ROLE_CARD_ICON_SIZE, ROLE_CARD_ICON_SIZE)
	icon:SetPoint("LEFT", row, "LEFT", 0, 0)

	local label = GF.GFUI.CreateFontString(row, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("LEFT", icon, "RIGHT", STYLE.roleIconLabelGap, 0)
	label:SetSize(STYLE.roleNameWidth, STYLE.roleNameHeight)
	label:SetJustifyH("LEFT")
	label:SetJustifyV("MIDDLE")
	label:SetMaxLines(1)
	label:SetWordWrap(false)
	label:SetText(localized(definition.labelKey, definition.label))
	label:SetTextColor(unpack(STYLE.bodyColor))
	applyFontSize(label, "GameFontHighlightSmall", PRESENCE_CHOICE_TEXT_SIZE)
	fitFontToWidth(label, label:GetWidth(), 8)

	local identityWidth = ROLE_CARD_ICON_SIZE + STYLE.roleIconLabelGap + STYLE.roleNameWidth
	local choiceWidth = (width - identityWidth - STYLE.roleChoiceGap * 2) / 2
	local missingCheck = createPresenceChoice(row, choiceWidth, STYLE.roleChoiceHeight,
		localized("MPLUS_BROWSE_FILTER_MISSING", "需求"))
	missingCheck:SetPoint("LEFT", row, "LEFT", identityWidth + STYLE.roleChoiceGap, 0)
	local existingCheck = createPresenceChoice(row, choiceWidth, STYLE.roleChoiceHeight,
		localized("MPLUS_BROWSE_FILTER_EXISTING", "已有"))
	existingCheck:SetPoint("LEFT", missingCheck, "RIGHT", STYLE.roleChoiceGap, 0)

	row.icon = icon
	row.label = label
	row.missingCheck = missingCheck
	row.existingCheck = existingCheck
	row.stateKey = definition.stateKey
	return row
end

local function createNumberColumn(
	parent,
	x,
	width,
	inputWidth,
	labelText,
	maximum,
	onCommit
)
	local row = CreateFrame("Frame", nil, parent)
	row:SetPoint("TOPLEFT", parent, "TOPLEFT", x, 0)
	row:SetSize(width, THRESHOLD_BLOCK_H)

	local label = GF.GFUI.CreateFontString(row, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("TOP", row, "TOP", 0, -THRESHOLD_LABEL_TOP_INSET)
	label:SetWidth(math.max(1, width - 4))
	label:SetHeight(SECTION_TITLE_H)
	label:SetJustifyH("CENTER")
	label:SetJustifyV("MIDDLE")
	label:SetText(labelText)
	label:SetTextColor(1, 0.82, 0)
	applyFontSize(label, "GameFontHighlightSmall", FILTER_LABEL_TEXT_SIZE)
	fitFontToWidth(label, math.max(1, width - 4), 8)

	local input = GF.GFUI.CreateInputBox(
		row,
		inputWidth,
		THRESHOLD_CONTROL_H
	)
	if GF.GFUI.StyleFilterNumberBox then
		GF.GFUI.StyleFilterNumberBox(input, {
			width = inputWidth,
			height = THRESHOLD_CONTROL_H,
			disabledTint = CHECK_DISABLED_TINT,
			disabledAlpha = 1,
			enabledTextColor = STYLE.bodyColor,
			disabledTextColor = FILTER_DISABLED_TEXT_COLOR,
		})
	end
	input:SetPoint(
		"BOTTOM",
		row,
		"BOTTOM",
		0,
		THRESHOLD_CONTROL_BOTTOM
	)
	input:SetNumeric(true)
	input:SetMaxLetters(maximum and #tostring(maximum) or 4)
	input:SetJustifyH("CENTER")
	input:SetScript("OnEnterPressed", function(self)
		onCommit(normalizeNumber(self:GetText(), maximum))
		self:ClearFocus()
	end)
	input:SetScript("OnEditFocusLost", function(self)
		if self._gfSuppressCommit then
			return
		end
		onCommit(normalizeNumber(self:GetText(), maximum))
	end)
	input:SetScript("OnEscapePressed", function(self)
		self:ClearFocus()
	end)

	row.label = label
	row.input = input
	return row
end

local function createOpenSlotsColumn(parent, x, width, inputWidth, onCommit)
	local row = CreateFrame("Frame", nil, parent)
	row:SetPoint("TOPLEFT", parent, "TOPLEFT", x, 0)
	row:SetSize(width, THRESHOLD_BLOCK_H)
	local label = GF.GFUI.CreateFontString(row, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("TOP", row, "TOP", 0, -THRESHOLD_LABEL_TOP_INSET)
	label:SetWidth(math.max(1, width - 4))
	label:SetHeight(SECTION_TITLE_H)
	label:SetJustifyH("CENTER")
	label:SetJustifyV("MIDDLE")
	label:SetText(localized("MPLUS_BROWSE_FILTER_MIN_OPEN_SLOTS", "至少空位"))
	label:SetTextColor(1, 0.82, 0)
	applyFontSize(label, "GameFontHighlightSmall", FILTER_LABEL_TEXT_SIZE)
	fitFontToWidth(label, math.max(1, width - 4), 8)

	local buttonWidth = GF.FILTER_STEP_BUTTON_SIZE or 20
	local controlGap = GF.FILTER_STEP_BUTTON_GAP or 2
	local controlWidth = buttonWidth * 2
		+ controlGap * 2
		+ inputWidth
	local controlOffsetX = math.floor((width - controlWidth) / 2)
	local stepButtonOffsetY =
		GF.MPLUS_BROWSE_THRESHOLD_STEP_BUTTON_OFFSET_Y or -0.5
	local decrement = GF.GFUI.CreateFilterStepButton(row, "left", {
		size = buttonWidth,
		arrowWidth = GF.FILTER_STEP_ARROW_W or 88 / 13,
		arrowHeight = GF.FILTER_STEP_ARROW_H or 11,
	})
	decrement:SetPoint(
		"BOTTOMLEFT",
		row,
		"BOTTOMLEFT",
		controlOffsetX,
		THRESHOLD_CONTROL_BOTTOM + stepButtonOffsetY
	)

	local input = GF.GFUI.CreateInputBox(
		row,
		inputWidth,
		THRESHOLD_CONTROL_H
	)
	if GF.GFUI.StyleFilterNumberBox then
		GF.GFUI.StyleFilterNumberBox(input, {
			width = inputWidth,
			height = THRESHOLD_CONTROL_H,
			disabledTint = CHECK_DISABLED_TINT,
			disabledAlpha = 1,
			enabledTextColor = STYLE.bodyColor,
			disabledTextColor = FILTER_DISABLED_TEXT_COLOR,
		})
	end
	input:SetPoint(
		"BOTTOMLEFT",
		row,
		"BOTTOMLEFT",
		controlOffsetX + buttonWidth + controlGap,
		THRESHOLD_CONTROL_BOTTOM
	)
	input:SetNumeric(true)
	input:SetMaxLetters(1)
	input:SetJustifyH("CENTER")

	local increment = GF.GFUI.CreateFilterStepButton(row, "right", {
		size = buttonWidth,
		arrowWidth = GF.FILTER_STEP_ARROW_W or 88 / 13,
		arrowHeight = GF.FILTER_STEP_ARROW_H or 11,
	})
	increment:SetPoint(
		"LEFT",
		input,
		"RIGHT",
		controlGap,
		stepButtonOffsetY
	)

	local function commit(value)
		value = normalizeOpenSlots(value)
		input:SetText(tostring(value))
		decrement:SetEnabled(value > 1)
		increment:SetEnabled(value < 4)
		onCommit(value)
	end
	decrement:SetScript("OnClick", function()
		commit(normalizeOpenSlots(input:GetText()) - 1)
	end)
	increment:SetScript("OnClick", function()
		commit(normalizeOpenSlots(input:GetText()) + 1)
	end)
	input:SetScript("OnEnterPressed", function(self)
		commit(self:GetText())
		self:ClearFocus()
	end)
	input:SetScript("OnEditFocusLost", function(self)
		if self._gfSuppressCommit then
			return
		end
		commit(self:GetText())
	end)
	input:SetScript("OnEscapePressed", function(self)
		self:ClearFocus()
	end)

	row.label = label
	row.input = input
	row.decrement = decrement
	row.increment = increment
	return row
end

local function getLocalMemberProjection()
	local _, classFile = UnitClass("player")
	local snapshot = getCurrentSpecializationSnapshot() or {}
	local assignedRole = UnitGroupRolesAssigned
		and UnitGroupRolesAssigned("player") or "NONE"
	local role = normalizeRoleToken(assignedRole)
		or getCurrentSpecializationRole(snapshot)
		or "NONE"
	return {
		unit = "player",
		classFile = classFile,
		specID = snapshot.specID,
		specName = snapshot.specName,
		specIcon = snapshot.specIcon,
		role = role,
		primaryRole = role,
		isCurrent = true,
	}
end

local function normalizeMemberArray(projection)
	if type(projection) ~= "table" then
		return {}
	end
	if type(projection.members) == "table" then
		projection = projection.members
	end
	local members = {}
	for _, member in ipairs(projection) do
		if type(member) == "table" then
			members[#members + 1] = member
		end
	end
	if #members == 0 then
		local dictionaryMembers = {}
		for key, member in pairs(projection) do
			if type(member) == "table" then
				dictionaryMembers[#dictionaryMembers + 1] = {
					member = member,
					sourceKey = type(key) .. ":" .. tostring(key),
				}
			end
		end
		table.sort(dictionaryMembers, function(left, right)
			local leftMember = left.member
			local rightMember = right.member
			local leftIndex = tonumber(leftMember.rosterIndex) or math.huge
			local rightIndex = tonumber(rightMember.rosterIndex) or math.huge
			if leftIndex ~= rightIndex then
				return leftIndex < rightIndex
			end
			local leftName = tostring(
				leftMember.key or leftMember.fullName or leftMember.name or ""
			)
			local rightName = tostring(
				rightMember.key or rightMember.fullName or rightMember.name or ""
			)
			if leftName ~= rightName then
				return leftName < rightName
			end
			return left.sourceKey < right.sourceKey
		end)
		for _, entry in ipairs(dictionaryMembers) do
			members[#members + 1] = entry.member
		end
	end
	return members
end

local function normalizeMemberRole(member)
	local role = normalizeRoleToken(member and (
		member.primaryRole
			or member.assignedRole
			or member.role
	))
	if role then
		return role
	end
	if member and type(member.roles) == "table" then
		local bestRole
		local bestPriority = math.huge
		for key, value in pairs(member.roles) do
			local rawRole = type(key) == "number" and value or key
			local enabled = type(key) == "number"
				or value == true
				or value == 1
			local candidate = enabled and normalizeRoleToken(rawRole) or nil
			local priority = candidate
				and ROLE_PROJECTION_PRIORITY[candidate] or math.huge
			if priority < bestPriority then
				bestRole = candidate
				bestPriority = priority
			end
		end
		if bestRole then
			return bestRole
		end
	end
	local isLocal = member and (
		member.isCurrent == true
			or member.unit == "player"
			or (member.unit and UnitIsUnit
				and UnitIsUnit(member.unit, "player"))
	)
	if isLocal then
		return getCurrentSpecializationRole() or "DEFAULT"
	end
	return "DEFAULT"
end

local function sortMembersByRole(members)
	local decorated = {}
	for index, member in ipairs(members or {}) do
		decorated[#decorated + 1] = {
			member = member,
			role = normalizeMemberRole(member),
			sourceIndex = index,
		}
	end
	table.sort(decorated, function(left, right)
		local leftPriority = ROLE_PROJECTION_PRIORITY[left.role] or 4
		local rightPriority = ROLE_PROJECTION_PRIORITY[right.role] or 4
		if leftPriority ~= rightPriority then
			return leftPriority < rightPriority
		end
		return left.sourceIndex < right.sourceIndex
	end)
	local sorted = {}
	local sortedRoles = {}
	for index = 1, math.min(#decorated, MAX_PROJECTION_MEMBERS) do
		local entry = decorated[index]
		sorted[index] = entry.member
		sortedRoles[index] = entry.role
	end
	return sorted, sortedRoles
end

function Panel:GetController()
	return GF.MythicPlusBrowseFilter
end

function Panel:OnControllerChanged(state, reason)
	local frame = self.frame
	if not frame or not (frame.IsVisible and frame:IsVisible()) then
		self._dungeonDisplayReady = nil
		self._dungeonDisplaySource = nil
		return
	end
	self:Refresh(state, reason)
end

function Panel:BindController()
	local controller = self:GetController()
	local controllerRelaysRoster = controller
		and type(controller.AddListener) == "function"
	if not controllerRelaysRoster and not self._rosterListenerBound then
		local roster = GF.MythicPlusRosterCache
		if roster and type(roster.AddListener) == "function" then
			local ok = pcall(roster.AddListener, roster, function()
				Panel:OnControllerChanged(nil, "roster")
			end)
			self._rosterListenerBound = ok == true
		end
	end
	if not controller or self._boundController == controller then
		return
	end
	self._dungeonDisplayReady, self._dungeonDisplaySource = nil, nil
	self._boundController = controller
	if type(controller.AddListener) == "function" then
		local ok, token = pcall(controller.AddListener, controller, function(state, reason)
			Panel:OnControllerChanged(state, reason)
		end)
		if ok then
			self._controllerListenerToken = token
		end
	end
end

function Panel:GetApplicantMembers()
	local controller = self:GetController()
	if controller then
		for _, methodName in ipairs({ "GetApplicantMembers", "GetPartyProjection" }) do
			local method = controller[methodName]
			if type(method) == "function" then
				local ok, projection = pcall(method, controller)
				if ok then
					local members = normalizeMemberArray(projection)
					if #members > 0 then
						return members
					end
				end
			end
		end
	end
	local roster = GF.MythicPlusRosterCache
	if roster and type(roster.GetMembers) == "function" then
		local ok, projection = pcall(roster.GetMembers, roster)
		if ok then
			local members = normalizeMemberArray(projection)
			if #members > 0 then
				return members
			end
		end
	end
	return { getLocalMemberProjection() }
end

function Panel:GetState()
	local controller = self:GetController()
	if controller and type(controller.GetState) == "function" then
		local ok, state = pcall(controller.GetState, controller)
		if ok and type(state) == "table" then
			return state
		end
	end
	if controller and type(controller.state) == "table" then
		return controller.state
	end
	self._fallbackState = self._fallbackState or {
		matchPartyRoles = false,
		requiredSpecsEnabled = false,
		requiredSpecIDs = {},
		minOpenSlots = 1,
		leaderScoreMin = 0,
	}
	return self._fallbackState
end

function Panel:NotifyControllerChanged()
	local controller = self:GetController()
	if controller and type(controller.NotifyChanged) == "function" then
		pcall(controller.NotifyChanged, controller)
	end
end

function Panel:SetStateValue(methodName, field, value, ...)
	local controller = self:GetController()
	local method = controller and controller[methodName]
	if type(method) == "function" then
		local ok = pcall(method, controller, ...)
		if ok then
			self:Refresh()
			return true
		end
	end
	if controller and type(controller.SetValue) == "function" then
		local ok = pcall(controller.SetValue, controller, field, value)
		if ok then
			self:Refresh()
			return true
		end
	end
	local state
	if controller and type(controller.state) == "table" then
		state = controller.state
	else
		state = self:GetState()
	end
	state[field] = value
	self:NotifyControllerChanged()
	self:Refresh(state)
	return false
end

function Panel:GetDungeonOptions()
	local controller = self:GetController()
	if controller and type(controller.GetDungeonOptions) == "function" then
		local ok, options = pcall(controller.GetDungeonOptions, controller)
		if ok and type(options) == "table" then
			return options
		end
	end
	local scope = GF.MythicPlusLFGScope
	if scope and type(scope.GetDungeons) == "function" then
		local ok, options = pcall(scope.GetDungeons, scope)
		if ok and type(options) == "table" then
			return options
		end
	end
	return {}
end

function Panel:HasDungeonOptions()
	local controller = self:GetController()
	if controller and type(controller.HasDungeonOptions) == "function" then
		local ok, hasOptions = pcall(
			controller.HasDungeonOptions,
			controller
		)
		if ok then
			return hasOptions == true
		end
	end
	return #self:GetDungeonOptions() > 0
end

function Panel:IsDungeonSelected(key, state)
	local controller = self:GetController()
	if controller and type(controller.IsDungeonSelected) == "function" then
		local ok, selected = pcall(controller.IsDungeonSelected, controller, key)
		if ok then
			return selected == true
		end
	end
	state = state or self:GetState()
	if state.selectedDungeonKeys == nil then
		return true
	end
	return tableContainsKey(state.selectedDungeonKeys, key)
end

function Panel:SetDungeonSelected(key, selected)
	local controller = self:GetController()
	if controller and type(controller.SetDungeonSelected) == "function" then
		local ok = pcall(controller.SetDungeonSelected, controller, key, selected == true)
		if ok then
			self:Refresh()
			return
		end
	end
	local state = self:GetState()
	local selectedKeys = {}
	for _, option in ipairs(self:GetDungeonOptions()) do
		local candidateKey = optionKey(option, _)
		if self:IsDungeonSelected(candidateKey, state) then
			selectedKeys[candidateKey] = true
		end
	end
	selectedKeys[tostring(key)] = selected and true or nil
	state.selectedDungeonKeys = selectedKeys
	self:NotifyControllerChanged()
	self:Refresh(state)
end

function Panel:SetAllDungeonsSelected(selected)
	local controller = self:GetController()
	local methodName = selected and "SelectAllDungeons" or "ClearDungeons"
	if controller and type(controller[methodName]) == "function" then
		local ok = pcall(controller[methodName], controller)
		if ok then
			self:Refresh()
			return
		end
	end
	local state = self:GetState()
	if selected then
		state.selectedDungeonKeys = nil
	else
		state.selectedDungeonKeys = {}
	end
	self:NotifyControllerChanged()
	self:Refresh(state)
end

function Panel:SetMatchPartyRoles(enabled)
	self:SetStateValue(
		"SetMatchPartyRoles",
		"matchPartyRoles",
		enabled == true,
		enabled == true
	)
end

function Panel:ChangeRequiredSpecs(methodName, ...)
	local controller = self:GetController()
	if controller and type(controller[methodName]) == "function" then
		controller[methodName](controller, ...)
	end
	self:Refresh()
	local advanced = GF.FilterPanel
	if advanced and advanced:IsShown() then advanced:RebuildIfNeeded(false) end
end

function Panel:SetRequiredSpecsEnabled(enabled)
	local selected = self:GetState().requiredSpecIDs or {}
	if enabled and not next(selected) then
		self.matchSpecRow.check:SetChecked(false)
		self.matchSpecRow.dropdown:OpenMenu()
		return
	end
	self:ChangeRequiredSpecs("SetRequiredSpecsEnabled", enabled)
end

function Panel:SetRolePresence(role, mode)
	mode = normalizePresence(mode)
	local field = role == "TANK" and "tankPresence"
		or role == "HEALER" and "healerPresence"
		or "damagerPresence"
	self:SetStateValue(
		"SetRolePresence",
		field,
		mode,
		role,
		mode
	)
end

function Panel:SetMinimumOpenSlots(value)
	value = normalizeOpenSlots(value)
	self:SetStateValue(
		"SetMinimumOpenSlots",
		"minOpenSlots",
		value,
		value
	)
end

function Panel:SetLeaderScoreMin(value)
	value = normalizeNumber(value, 9999)
	self:SetStateValue(
		"SetLeaderScoreMin",
		"leaderScoreMin",
		value,
		value
	)
end

function Panel:Reset()
	local controller = self:GetController()
	if controller and type(controller.Reset) == "function" then
		local ok = pcall(controller.Reset, controller)
		if ok then
			self:Refresh()
			return
		end
	end
	self._fallbackState = {
		matchPartyRoles = false,
		requiredSpecsEnabled = false,
		requiredSpecIDs = {},
		minOpenSlots = 1,
		leaderScoreMin = 0,
		selectedDungeonKeys = nil,
	}
	self:NotifyControllerChanged()
	self:Refresh(self._fallbackState)
end

function Panel:SetSearchCallbacks(onSearch, onReset)
	self._onSearch = type(onSearch) == "function" and onSearch or nil
	self._onReset = type(onReset) == "function" and onReset or nil
	if self.fallbackSearchButton then
		self.fallbackSearchButton:SetEnabled(
			self._onSearch ~= nil
				and self._filterInteractionEnabled ~= false
		)
	end
end

function Panel:RequestSearch()
	if self._filterInteractionEnabled == false then
		return false
	end
	if self._onSearch then
		self._onSearch()
		return true
	end
	return false
end

function Panel:RequestReset()
	if self._onReset then
		self._onReset()
	else
		self:Reset()
	end
	return true
end

function Panel:SetExternalSearchControlsAttached(attached)
	self._externalSearchControlsAttached = attached == true
	if self.searchPlaceholder then
		self.searchPlaceholder:SetShown(not self._externalSearchControlsAttached)
	end
	if self.fallbackSearchButton then
		self.fallbackSearchButton:SetShown(not self._externalSearchControlsAttached)
	end
	if self.fallbackResetButton then
		self.fallbackResetButton:SetShown(not self._externalSearchControlsAttached)
	end
end

function Panel:GetSearchBoxHost()
	return self.searchBoxHost
end

function Panel:GetSearchButtonHost()
	return self.searchButtonHost
end

function Panel:GetResetButtonHost()
	return self.resetButtonHost
end

function Panel:GetSearchControlHosts()
	return self.searchBoxHost, self.searchButtonHost, self.resetButtonHost
end

function Panel:SetSearchButtonState(enabled, searching, label)
	if not self.fallbackSearchButton then
		return
	end
	self._fallbackSearchRequestedEnabled = enabled == true
	self._fallbackSearchRequestedSearching = searching == true
	self._fallbackSearchRequestedLabel = label
	self.fallbackSearchButton:SetText(label or ((GF.L and GF.L.SEARCH) or "搜索"))
	self.fallbackSearchButton:SetEnabled(
		enabled == true
			and searching ~= true
			and self._onSearch ~= nil
			and self._filterInteractionEnabled ~= false
	)
	if GF.GFUI.SetButtonPendingSpinner then
		GF.GFUI.SetButtonPendingSpinner(
			self.fallbackSearchButton,
			searching == true
				and self._filterInteractionEnabled ~= false,
			GF.SEARCH_BUTTON_PENDING_SPINNER_SIZE or 18
		)
	end
end

local function isDisplayDungeonSelected(panel, key, state)
	-- A supplied display snapshot has already been normalized by the owner.
	-- Click handlers deliberately keep calling IsDungeonSelected without it.
	if type(state) == "table" then
		return state.selectedDungeonKeys == nil or tableContainsKey(state.selectedDungeonKeys, key)
	end
	return panel:IsDungeonSelected(key)
end

function Panel:GetDungeonDropdownText(state, options)
	options = options or self:GetDungeonOptions()
	local selectedCount = 0
	local selectedLabel
	for index, option in ipairs(options) do
		local key = optionKey(option, index)
		if isDisplayDungeonSelected(self, key, state) then
			selectedCount = selectedCount + 1
			selectedLabel = optionLabel(option, index)
		end
	end
	local label
	if #options == 0 then
		label = localized("MPLUS_BROWSE_FILTER_NO_DUNGEONS", "暂无赛季地下城")
	elseif selectedCount == #options then
		label = localized("MPLUS_BROWSE_FILTER_ALL_DUNGEONS", "全部赛季地下城")
	elseif selectedCount == 0 then
		label = localized(
			"MPLUS_BROWSE_FILTER_NONE_DUNGEONS",
			"未选择赛季地下城"
		)
	elseif selectedCount == 1 then
		label = selectedLabel
	else
		label = localized(
			"MPLUS_BROWSE_FILTER_SELECTED_FMT",
			"已选择 %d 个地下城",
			selectedCount
		)
	end
	return label
end

function Panel:GetDungeonFooterText(state, options)
	options = options or self:GetDungeonOptions()
	local selectedLabels = {}
	for index, option in ipairs(options) do
		local key = optionKey(option, index)
		if isDisplayDungeonSelected(self, key, state) then
			selectedLabels[#selectedLabels + 1] = optionLabel(option, index)
		end
	end
	if #selectedLabels == 0 or #selectedLabels == #options then
		return localized("NAV_SEASON_DUNGEON", "赛季地下城")
	end
	return table.concat(
		selectedLabels,
		localized("MPLUS_BROWSE_FILTER_NAME_SEPARATOR", "、")
	)
end

function Panel:UpdateDungeonFooter(state, label)
	local subtitle = GF.SubtitleBar
	if not subtitle or not subtitle.IsMythicPlusSidebarMode
		or not subtitle:IsMythicPlusSidebarMode()
		or not subtitle.SetCategoryLabel
	then
		return
	end
	subtitle:SetCategoryLabel(label or self:GetDungeonFooterText(state))
end

function Panel:UpdateDungeonDropdown(state, hasDungeonOptions, label)
	hasDungeonOptions = hasDungeonOptions == true
	if self.dungeonBlockTitle then
		self.dungeonBlockTitle:SetTextColor(unpack(
			hasDungeonOptions and FILTER_ENABLED_TEXT_COLOR
				or DUNGEON_DISABLED_TITLE_COLOR
		))
	end
	if self.dungeonDropdown and self.dungeonDropdown.SetEnabled then
		self.dungeonDropdown:SetEnabled(hasDungeonOptions)
	end
	setDropdownText(
		self.dungeonDropdown,
		label or self:GetDungeonDropdownText(state)
	)
	if self.dungeonDropdown and self.dungeonDropdown.GenerateMenu then
		self.dungeonDropdown:GenerateMenu()
	end
	if GF.GFUI.ApplyDropdownDisabledVisual then
		GF.GFUI.ApplyDropdownDisabledVisual(
			self.dungeonDropdown,
			not hasDungeonOptions,
			GF.CREATE_MANAGER_DISABLED_VISUAL,
			"_gfMythicPlusBrowseScopeDisabledVisual"
		)
	end
end

function Panel:EnsureMatchProjectionIcon(row, pool, index, iconSize)
	local icon = pool[index]
	if icon then
		return icon
	end
	icon = row:CreateTexture(nil, "ARTWORK")
	icon:SetSize(iconSize, iconSize)
	pool[index] = icon
	return icon
end

function Panel:SetProjectionAtlas(
	icon,
	atlas,
	interactionEnabled,
	isEmpty,
	iconSize
)
	if not icon then
		return false
	end
	if GF.GFUI.ClearSpecializationIcon then
		GF.GFUI.ClearSpecializationIcon(icon)
	end
	icon:SetSize(iconSize, iconSize)
	local applied = atlas and GF.GFUI.TrySetAtlas
		and GF.GFUI.TrySetAtlas(icon, atlas, false)
	if not applied and atlas and icon.SetAtlas then
		local ok, result = pcall(icon.SetAtlas, icon, atlas, false)
		applied = ok and result ~= false
	end
	setIconEnabledVisual(icon, interactionEnabled == true)
	if not interactionEnabled and isEmpty and icon.SetVertexColor then
		icon:SetVertexColor(
			MATCH_EMPTY_DISABLED_ICON_TINT,
			MATCH_EMPTY_DISABLED_ICON_TINT,
			MATCH_EMPTY_DISABLED_ICON_TINT,
			1
		)
	end
	icon:SetAlpha(isEmpty and MATCH_EMPTY_ICON_ALPHA or 1)
	icon:SetShown(applied == true)
	return applied == true
end

local function refreshRequiredSpecDropdownStyle(dropdown)
	if not dropdown._gfRequiredSpecField then return end
	local enabled = dropdown:IsEnabled()
	local highlighted = enabled and (
		(dropdown.IsOver and dropdown:IsOver())
		or (dropdown.IsMenuOpen and dropdown:IsMenuOpen())
	)
	-- Color feedback only: do not put another rectangular surface on the card.
	local arrow = dropdown._gfRequiredSpecArrow
	setIconEnabledVisual(arrow, enabled)
	if arrow and enabled then
		arrow:SetVertexColor(unpack(highlighted and STYLE.bodyColor or REQUIRED_SPEC_ARROW_COLOR))
	end
end

local function paintProjectionNode(row, node)
	if node.paintedAlpha ~= node.alpha then
		node.host:SetAlpha(node.alpha)
		node.paintedAlpha = node.alpha
	end
	local anchor = row.selectionField or row.label
	if node.paintedX ~= node.x or node.paintedAnchor ~= anchor then
		node.icon:ClearAllPoints()
		node.icon:SetPoint("CENTER", anchor, row.selectionField and "LEFT" or "RIGHT", node.x, 0)
		node.paintedX, node.paintedAnchor = node.x, anchor
	end
	local options = node.options
	if node.paintedSize == node.size and node.paintedOptions == options then return end
	node.paintedSize, node.paintedOptions = node.size, options
	if not options then
		node.icon:SetSize(node.size, node.size)
		return
	end
	options.outerSize = node.size
	options.size = node.size * (GF.LIST_SPECIALIZATION_ICON_SCALE or 0.8)
	options.iconInset = REQUIRED_SPEC_ICON_INSET * node.size / REQUIRED_SPEC_ICON_SIZE
	if node.specialization and GF.GFUI.LayoutSpecializationIcon then
		GF.GFUI.LayoutSpecializationIcon(node.icon, options)
	else
		local size = node.specialization and options.size or node.size
		node.icon:SetSize(size, size)
	end
end

local function releaseProjectionNode(node)
	node.host:Hide()
	if GF.GFUI.ClearSpecializationIcon then GF.GFUI.ClearSpecializationIcon(node.icon) end
	node.icon:Hide()
	node.id, node.motion, node.options = nil, nil, nil
	node.paintedX, node.paintedAnchor, node.paintedAlpha = nil, nil, nil
	node.paintedSize, node.paintedOptions = nil, nil
end

local function finishProjectionNode(row, node)
	node.motion = nil
	node.x, node.size, node.alpha = node.targetX, node.targetSize, node.targetAlpha
	if node.alpha == 0 then releaseProjectionNode(node) else paintProjectionNode(row, node) end
end

local function setEmptyProjectionShown(row)
	for index, icon in ipairs(row.emptyIcons or {}) do
		local shown = index > (row.specSelectionCount or 0)
		local x = MATCH_SLOT_SIZE / 2 + (index - 1) * REQUIRED_SPEC_SLOT_PITCH
		if shown then
			-- Keep unoccupied slots visible during edits, but wait until moving
			-- or retiring artwork has cleared this slot before restoring its dot.
			for _, node in ipairs(row.projectionNodes or {}) do
				if node.id and node.alpha > 0 and math.abs(node.x - x) < (node.size + MATCH_SLOT_SIZE) / 2 then
					shown = false
					break
				end
			end
		end
		icon:SetShown(shown)
	end
end

local function updateProjectionMotion(row, elapsed)
	local moving = false
	for _, node in ipairs(row.projectionNodes) do
		if node.motion then
			node.elapsed = node.elapsed + math.max(0, elapsed)
			local progress = math.min(1, node.elapsed / PROJECTION_TRANSITION_DURATION)
			if progress == 1 then
				finishProjectionNode(row, node)
			else
				local eased = progress * progress * (3 - 2 * progress)
				local pulse = node.pulse and 4 * progress * (1 - progress) or 0
				node.x = node.fromX + (node.targetX - node.fromX) * eased
				node.size = (node.fromSize + (node.targetSize - node.fromSize) * eased) * (1 - 0.08 * pulse)
				node.alpha = (node.fromAlpha + (node.targetAlpha - node.fromAlpha) * eased) * (1 - 0.18 * pulse)
				paintProjectionNode(row, node)
				moving = true
			end
		end
	end
	if not moving then
		row.projectionDriver:SetScript("OnUpdate", nil)
	end
	setEmptyProjectionShown(row)
end

local function settleProjectionMotion(row)
	if not (row and row.projectionDriver) then return end
	row.projectionDriver:SetScript("OnUpdate", nil)
	for _, node in ipairs(row.projectionNodes) do
		if node.id then finishProjectionNode(row, node) end
	end
	setEmptyProjectionShown(row)
	row.projectionReady = false
end

local function targetProjectionNode(row, node, x, size, alpha, animate)
	if not animate then
		node.targetX, node.targetSize, node.targetAlpha = x, size, alpha
		finishProjectionNode(row, node)
	elseif node.targetX ~= x or node.targetSize ~= size or node.targetAlpha ~= alpha then
		-- Retarget from the currently painted geometry, including interrupted fades.
		node.fromX, node.fromSize, node.fromAlpha = node.x, node.size, node.alpha
		node.targetX, node.targetSize, node.targetAlpha = x, size, alpha
		node.elapsed, node.motion = 0, true
		node.pulse = alpha > 0 and node.alpha > 0 and node.x ~= x
	end
end

local function acquireProjectionNode(row, id, wanted)
	local free, retiring
	for _, node in ipairs(row.projectionNodes) do
		if node.id == id then return node end
		if not node.id then free = free or node end
		if node.id and not wanted[node.id] and (not retiring or node.alpha < retiring.alpha) then
			retiring = node
		end
	end
	local node = free
	if not node and #row.projectionNodes >= row.projectionLimit * 2 then
		-- Bound rapid churn to the visible targets plus the same number retiring.
		node = retiring
		releaseProjectionNode(node)
	end
	if not node then
		local parent = row.selectionField or row
		local host = CreateFrame("Frame", nil, parent)
		host:SetAllPoints(parent)
		node = { host = host, icon = host:CreateTexture(nil, "ARTWORK") }
		row.projectionNodes[#row.projectionNodes + 1] = node
	end
	node.id = id
	node.atlas, node.active = nil, nil
	node.x, node.size, node.alpha = nil, nil, nil
	node.targetX, node.targetSize, node.targetAlpha = nil, nil, nil
	return node
end

local function ensureProjectionMotion(row, limit)
	if row.projectionDriver then return end
	row.projectionNodes, row.projectionIcons, row.projectionLimit = {}, {}, limit
	row.projectionDriver = CreateFrame("Frame", nil, row.selectionField or row)
	row.projectionDriver:SetScript("OnHide", function() settleProjectionMotion(row) end)
	row.projectionUpdate = function(_, elapsed) updateProjectionMotion(row, elapsed) end
end

function Panel:UpdatePartyProjection(interactionEnabled)
	local row = self.matchRoleRow
	if not row then return end
	interactionEnabled = interactionEnabled == true
	ensureProjectionMotion(row, MAX_PROJECTION_MEMBERS)
	local members, memberRoles = sortMembersByRole(self:GetApplicantMembers())
	local visible = row:IsVisible()
	local animate = visible and row.projectionReady and interactionEnabled
		and row.projectionActive == interactionEnabled
	local entries, wanted, occurrences = {}, {}, {}
	local emptyAtlas = GF.ROLE_ICON_ATLAS and GF.ROLE_ICON_ATLAS.DEFAULT
	for index = 1, MAX_PROJECTION_MEMBERS do
		local role = members[index] and memberRoles[index] or nil
		local atlas = role and GF.ROLE_ICON_ATLAS and GF.ROLE_ICON_ATLAS[role]
		local empty = not atlas or role == "DEFAULT" or role == "NONE"
		local id
		if empty then
			-- Empty dots belong to their slot; identical role glyphs match by occurrence.
			id = "EMPTY:" .. index
		else
			occurrences[role] = (occurrences[role] or 0) + 1
			id = role .. ":" .. occurrences[role]
		end
		entries[index] = { id = id, atlas = atlas or emptyAtlas, empty = empty }
		wanted[id] = true
	end
	for index, entry in ipairs(entries) do
		local node = acquireProjectionNode(row, entry.id, wanted)
		local x = MATCH_ICON_START_GAP + (index - 1) * (MATCH_SLOT_SIZE + MATCH_ICON_GAP)
			+ MATCH_SLOT_SIZE / 2
		row.projectionIcons[index] = node.icon
		node.host:SetFrameLevel(row:GetFrameLevel() + 1)
		node.host:Show()
		if not node.x then
			node.x, node.size, node.alpha = x, MATCH_ROLE_ICON_SIZE * PROJECTION_TRANSITION_SCALE, 0
		end
		if node.atlas ~= entry.atlas or node.active ~= interactionEnabled then
			self:SetProjectionAtlas(node.icon, entry.atlas, interactionEnabled, entry.empty, node.size)
			node.atlas, node.active = entry.atlas, interactionEnabled
		end
		paintProjectionNode(row, node)
		targetProjectionNode(row, node, x, MATCH_ROLE_ICON_SIZE, 1, animate)
	end
	for _, node in ipairs(row.projectionNodes) do
		if node.id and not wanted[node.id] then
			node.host:SetFrameLevel(row:GetFrameLevel())
			if node.targetAlpha ~= 0 or not animate then
				targetProjectionNode(row, node, node.x, node.size * PROJECTION_TRANSITION_SCALE, 0, animate)
			end
		end
	end
	row.projectionReady, row.projectionActive = visible, interactionEnabled
	row.projectionDriver:SetScript("OnUpdate", row.projectionUpdate)
	updateProjectionMotion(row, 0)
end

function Panel:UpdateRequiredSpecProjection(state, interactionEnabled)
	local row = self.matchSpecRow
	local view = GF.GFUI.SpecializationFilterDropdown
	if not (row and row.dropdown and view) then return end
	state = state or self:GetState()
	if interactionEnabled == nil then interactionEnabled = self._filterInteractionEnabled end
	local entries = view:GetSelectedSpecs(state.requiredSpecIDs or {})
	local active = interactionEnabled and state.requiredSpecsEnabled == true
	ensureProjectionMotion(row, REQUIRED_SPEC_VISIBLE_COUNT + #REQUIRED_SPEC_STACK_ALPHA)
	if not row.stackRingStyle then
		row.stackHosts, row.stackIcons = {}, {}
		row.stackRingStyle = {}
		for key, value in pairs(GF.CLASS_SPECIALIZATION_RING_STYLE) do
			row.stackRingStyle[key] = value
		end
		-- Keep class tint and native geometry, without the bright ADD inner rim.
		row.stackRingStyle.innerInset = 0
	end
	local visible = row.selectionField:IsVisible()
	local animate = visible and row.projectionReady and interactionEnabled == true
	-- Pausing/graying is immediate; adding the first or removing the last still animates.
	if row.projectionActive ~= active and not row.specSelectionEmpty and #entries > 0 then animate = false end
	local wanted = {}
	local count = math.min(#entries, REQUIRED_SPEC_VISIBLE_COUNT + #REQUIRED_SPEC_STACK_ALPHA)
	for index = 1, count do wanted[entries[index].id] = true end
	for _, pool in ipairs({ row.projectionIcons, row.stackIcons, row.stackHosts }) do
		for index = #pool, 1, -1 do pool[index] = nil end
	end
	for index = 1, count do
		local entry = entries[index]
		local layer = math.max(0, index - REQUIRED_SPEC_VISIBLE_COUNT)
		local node = acquireProjectionNode(row, entry.id, wanted)
		local pool = layer > 0 and row.stackIcons or row.projectionIcons
		local iconSize = REQUIRED_SPEC_ICON_SIZE - layer * REQUIRED_SPEC_STACK_SIZE_STEP
		local x = REQUIRED_SPEC_FIELD_INSET
			+ (math.min(index, REQUIRED_SPEC_VISIBLE_COUNT) - 1) * REQUIRED_SPEC_SLOT_PITCH
			+ REQUIRED_SPEC_ICON_SIZE / 2 + layer * REQUIRED_SPEC_STACK_OFFSET_X
		local icon = node.icon
		pool[layer > 0 and layer or index] = icon
		if layer > 0 then row.stackHosts[layer] = node.host end
		node.host:SetFrameLevel(row.selectionField:GetFrameLevel() + #REQUIRED_SPEC_STACK_ALPHA - layer + 1)
		node.host:Show()
		if not node.x then
			node.x, node.size, node.alpha = x, iconSize * PROJECTION_TRANSITION_SCALE, 0
		end
		if not node.options or node.texture ~= entry.icon or node.classFile ~= entry.classFile
			or node.layer ~= layer or node.active ~= active then
			local options = {
				ringStyle = layer > 0 and row.stackRingStyle or GF.CLASS_SPECIALIZATION_RING_STYLE,
				size = node.size * (GF.LIST_SPECIALIZATION_ICON_SCALE or 0.8),
				iconInset = REQUIRED_SPEC_ICON_INSET * node.size / REQUIRED_SPEC_ICON_SIZE,
				outerSize = node.size,
				classFile = entry.classFile,
				disabled = not active,
				preserveDisabledAlpha = true,
				glowAlpha = layer > 0 and REQUIRED_SPEC_STACK_RING_ALPHA or nil,
			}
			local applied = entry.icon and GF.GFUI.SetSpecializationIcon
				and GF.GFUI.SetSpecializationIcon(icon, entry.icon, options)
			if not applied then
				self:SetProjectionAtlas(icon, GF.ROLE_ICON_ATLAS.DEFAULT, active, true, iconSize)
			else
				if layer > 0 and GF.GFUI.SetSpecializationIconHovered then
					-- Apply the renderer's idle ring opacity without changing primary icons.
					GF.GFUI.SetSpecializationIconHovered(icon, false, options)
				end
				icon:SetAlpha(1)
				icon:Show()
			end
			options.updateColor = false
			node.options, node.specialization = options, applied
			node.texture, node.classFile, node.layer, node.active = entry.icon, entry.classFile, layer, active
		end
		paintProjectionNode(row, node)
		targetProjectionNode(row, node, x, iconSize, REQUIRED_SPEC_STACK_ALPHA[layer] or 1, animate)
	end
	for _, node in ipairs(row.projectionNodes) do
		if node.id and not wanted[node.id] then
			-- Keep the old picture alive until it has faded out; never swap slot textures.
			node.host:SetFrameLevel(row.selectionField:GetFrameLevel())
			if node.targetAlpha ~= 0 or not animate then
				targetProjectionNode(row, node, node.x,
					node.size * PROJECTION_TRANSITION_SCALE, 0, animate)
			end
		end
	end
	row.specSelectionEmpty = #entries == 0
	row.specSelectionCount = #entries
	row.projectionReady, row.projectionActive = visible, active
	local emptyActive, emptyAtlas = interactionEnabled == true, GF.ROLE_ICON_ATLAS.DEFAULT
	if row.emptyProjectionActive ~= emptyActive or row.emptyProjectionAtlas ~= emptyAtlas then
		for _, icon in ipairs(row.emptyIcons) do
			self:SetProjectionAtlas(icon, emptyAtlas, emptyActive, true, MATCH_ROLE_ICON_SIZE)
		end
		row.emptyProjectionActive, row.emptyProjectionAtlas = emptyActive, emptyAtlas
	end
	row.projectionDriver:SetScript("OnUpdate", row.projectionUpdate)
	updateProjectionMotion(row, 0)
	refreshRequiredSpecDropdownStyle(row.dropdown)
end

function Panel:CreateRequiredSpecDropdown()
	local row = self.matchSpecRow
	local dropdown = GF.GFUI.CreateDropdownButton(row)
	row.dropdown = dropdown
	-- The label, flat icon row and arrow form one click target. The round
	-- checkbox remains separate and is the only tooltip owner.
	dropdown:SetSize(MATCH_ROW_CONTENT_W - MATCH_CHECK_W - MATCH_CHECK_LABEL_GAP, MATCH_ROW_H)
	dropdown:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	if dropdown.Background then dropdown.Background:Hide() end
	if dropdown.Text then dropdown.Text:Hide() end
	if dropdown.Arrow then dropdown.Arrow:Hide() end
	local field = CreateFrame("Frame", nil, dropdown)
	row.selectionField = field
	dropdown._gfRequiredSpecField = field
	field:SetHeight(REQUIRED_SPEC_FIELD_H)
	field:SetPoint("LEFT", row.label, "RIGHT", MATCH_ICON_START_GAP, 0)
	field:SetPoint("RIGHT", dropdown, "RIGHT", 0, 0)
	-- Keep native menu/state ownership; its framed arrow stays hidden. This
	-- native open chevron occupies the last original projection slot.
	local arrow = field:CreateTexture(nil, "OVERLAY")
	GF.GFUI.TrySetAtlas(arrow, REQUIRED_SPEC_ARROW_ATLAS, false)
	arrow:SetSize(REQUIRED_SPEC_ARROW_W, REQUIRED_SPEC_ARROW_H)
	arrow:SetPoint("CENTER", field, "RIGHT", -REQUIRED_SPEC_ARROW_RESERVE / 2, 0)
	dropdown._gfRequiredSpecArrow = arrow
	if hooksecurefunc and dropdown.OnButtonStateChanged then
		hooksecurefunc(dropdown, "OnButtonStateChanged", refreshRequiredSpecDropdownStyle)
	else
		for _, event in ipairs({ "OnEnter", "OnLeave", "OnEnable", "OnDisable", "OnShow" }) do
			dropdown:HookScript(event, refreshRequiredSpecDropdownStyle)
		end
	end
	refreshRequiredSpecDropdownStyle(dropdown)

	row.emptyIcons = {}
	for index = 1, REQUIRED_SPEC_VISIBLE_COUNT do
		local icon = self:EnsureMatchProjectionIcon(field, row.emptyIcons, index, MATCH_ROLE_ICON_SIZE)
		icon:SetPoint("CENTER", field, "LEFT",
			MATCH_SLOT_SIZE / 2 + (index - 1) * REQUIRED_SPEC_SLOT_PITCH, 0)
		icon:Hide()
	end
	self:BindRequiredSpecMenu()
end

function Panel:BindRequiredSpecMenu()
	local row = self.matchSpecRow
	local view = GF.GFUI.SpecializationFilterDropdown
	if not (row and row.dropdown and view) then return end
	view:Bind(row.dropdown, {
		title = localized("FILTER_REQUIRED_SPECS", "需求专精"),
		animate = true,
		getSelected = function() return self:GetState().requiredSpecIDs or {} end,
		toggle = function(id) self:ChangeRequiredSpecs("ToggleRequiredSpec", id) end,
		clear = function() self:ChangeRequiredSpecs("ClearRequiredSpecs") end,
		renderSummary = function() self:UpdateRequiredSpecProjection() end,
	})
end

function Panel:IsFilterInteractionEnabled(state)
	local controller = self:GetController()
	if controller and type(controller.IsSearchEnabled) == "function" then
		local ok, enabled = pcall(controller.IsSearchEnabled, controller)
		if ok then
			return enabled == true
		end
	end
	for index, option in ipairs(self:GetDungeonOptions()) do
		if self:IsDungeonSelected(optionKey(option, index), state) then
			return true
		end
	end
	return false
end

function Panel:ApplyFilterInteractionState(enabled, state)
	enabled = enabled == true
	self._filterInteractionEnabled = enabled
	if not enabled and GameTooltip then
		GameTooltip:Hide()
	end

	for _, row in ipairs({ self.matchRoleRow, self.matchSpecRow }) do
		if row then
			row.check:SetEnabled(enabled)
			setEnabledTextColor(row.label, enabled, STYLE.bodyColor)
		end
	end
	local specDropdown = self.matchSpecRow and self.matchSpecRow.dropdown
	if specDropdown then
		specDropdown:SetEnabled(enabled)
		if not enabled and specDropdown.CloseMenu then specDropdown:CloseMenu() end
		refreshRequiredSpecDropdownStyle(specDropdown)
	end
	setEnabledTextColor(self.matchBlockTitle, enabled)
	if self.matchBlock then
		self.matchBlock:SetAlpha(1)
		setCardChromeEnabledVisual(self.matchBlock, enabled)
	end

	setEnabledTextColor(self.presenceBlockTitle, enabled)
	setCardChromeEnabledVisual(self.presenceCard, enabled)
	for _, definition in ipairs(ROLE_DEFS) do
		local row = self.presenceRows and self.presenceRows[definition.key]
		if row then
			row:SetAlpha(1)
			setEnabledTextColor(row.label, enabled, STYLE.bodyColor)
			setIconEnabledVisual(row.icon, enabled)
			row.missingCheck:SetEnabled(enabled)
			row.existingCheck:SetEnabled(enabled)
			updatePresenceChoice(row.missingCheck)
			updatePresenceChoice(row.existingCheck)
		end
	end

	if self.thresholdBlock then
		self.thresholdBlock:SetAlpha(1)
		setCardChromeEnabledVisual(self.thresholdBlock, enabled)
	end
	if self.openSlotsRow then
		local openSlots = normalizeOpenSlots(
			state and state.minOpenSlots
				or self.openSlotsRow.input:GetText()
		)
		setEnabledTextColor(self.openSlotsRow.label, enabled)
		if not enabled then
			self.openSlotsRow.input:SetText(tostring(openSlots))
		end
		setInputEnabled(self.openSlotsRow.input, enabled)
		if GF.GFUI.SetFilterStepButtonPreserveDisabledAlpha then
			GF.GFUI.SetFilterStepButtonPreserveDisabledAlpha(
				self.openSlotsRow.decrement,
				not enabled
			)
			GF.GFUI.SetFilterStepButtonPreserveDisabledAlpha(
				self.openSlotsRow.increment,
				not enabled
			)
		end
		self.openSlotsRow.decrement:SetEnabled(
			enabled and openSlots > 1
		)
		self.openSlotsRow.increment:SetEnabled(
			enabled and openSlots < 4
		)
	end
	if self.scoreRow then
		local score = normalizeNumber(
			state and state.leaderScoreMin
				or self.scoreRow.input:GetText(),
			9999
		)
		setEnabledTextColor(self.scoreRow.label, enabled)
		if not enabled then
			self.scoreRow.input:SetText(tostring(score))
		end
		setInputEnabled(self.scoreRow.input, enabled)
		self.scoreRow:EnableMouse(enabled)
	end
	if self._applyThresholdDividerVisual then
		self._applyThresholdDividerVisual(enabled)
	end

	if self.searchBlock then
		self.searchBlock:SetAlpha(1)
	end
	if self.searchButtonHost then
		self.searchButtonHost:SetAlpha(1)
	end
	if self.searchPlaceholder then
		local placeholderColor = enabled
			and STYLE.mutedColor
			or FILTER_DISABLED_TEXT_COLOR
		self.searchPlaceholder:SetTextColor(unpack(placeholderColor))
	end
	if self.fallbackSearchButton then
		if GF.GFUI.SetCommonPanelButtonPreserveDisabledAlpha then
			GF.GFUI.SetCommonPanelButtonPreserveDisabledAlpha(
				self.fallbackSearchButton,
				not enabled
			)
		end
		if self._fallbackSearchRequestedEnabled ~= nil then
			self:SetSearchButtonState(
				self._fallbackSearchRequestedEnabled,
				self._fallbackSearchRequestedSearching,
				self._fallbackSearchRequestedLabel
			)
		else
			self.fallbackSearchButton:SetEnabled(
				enabled and self._onSearch ~= nil
			)
		end
	end
	if GF.SubtitleBar
		and GF.SubtitleBar.SetMythicPlusFilterInteractionEnabled
	then
		GF.SubtitleBar:SetMythicPlusFilterInteractionEnabled(enabled)
	end
end

local function dungeonDisplaySource()
	local scope = GF.MythicPlusLFGScope
	local read = scope and (scope.GetDungeonOptions or scope.GetDungeons)
	if type(read) ~= "function" then return end
	local ok, options = pcall(read, scope)
	if ok and type(options) == "table" then return options end
end

local function sameDungeonDisplaySelection(panel, state)
	local selected, previous = state.selectedDungeonKeys, panel._dungeonDisplaySelection
	if selected == nil then return panel._dungeonDisplayAllSelected == true end
	if panel._dungeonDisplayAllSelected or not previous then return false end
	for key, value in pairs(selected) do if previous[key] ~= value then return false end end
	for key, value in pairs(previous) do if selected[key] ~= value then return false end end
	return true
end

function Panel:Refresh(state, reason)
	if not self.frame then
		return
	end
	self:BindController()
	state = type(state) == "table" and state or self:GetState()

	local roleMatchEnabled = normalizeBool(state.matchPartyRoles)
	local specMatchEnabled = normalizeBool(state.requiredSpecsEnabled)
		and next(state.requiredSpecIDs or {}) ~= nil
	if self.matchRoleRow then
		self.matchRoleRow.check:SetChecked(roleMatchEnabled)
	end
	if self.matchSpecRow then
		self.matchSpecRow.check:SetChecked(specMatchEnabled)
	end

	for _, definition in ipairs(ROLE_DEFS) do
		local row = self.presenceRows and self.presenceRows[definition.key]
		if row then
			local mode = normalizePresence(state[definition.stateKey])
			row.missingCheck:SetChecked(mode == "missing")
			row.existingCheck:SetChecked(mode == "existing")
		end
	end

	if self.openSlotsRow and not self.openSlotsRow.input:HasFocus() then
		local openSlots = normalizeOpenSlots(state.minOpenSlots)
		self.openSlotsRow.input:SetText(tostring(openSlots))
		self.openSlotsRow.decrement:SetEnabled(openSlots > 1)
		self.openSlotsRow.increment:SetEnabled(openSlots < 4)
	end
	if self.scoreRow and not self.scoreRow.input:HasFocus() then
		self.scoreRow.input:SetText(tostring(normalizeNumber(state.leaderScoreMin, 9999)))
	end
	-- Only roster-only events can retain dungeon display work. The scope's
	-- current array identity also catches late catalog/availability recovery;
	-- unknown sources, manual refreshes and selection changes rebuild normally.
	local source = reason == "roster" and self._dungeonDisplayReady and dungeonDisplaySource()
	local reuseDungeons = source and source == self._dungeonDisplaySource
		and sameDungeonDisplaySelection(self, state)
	if not reuseDungeons then
		local options = self:GetDungeonOptions()
		local label = self:GetDungeonDropdownText(state, options)
		local footer = self:GetDungeonFooterText(state, options)
		self._dungeonDisplayLabel = label
		self._dungeonDisplayReady = true
		local previous = self._dungeonDisplaySelection or {}
		for key in pairs(previous) do previous[key] = nil end
		for key, value in pairs(state.selectedDungeonKeys or {}) do previous[key] = value end
		self._dungeonDisplaySelection = previous
		self._dungeonDisplayAllSelected = state.selectedDungeonKeys == nil
		self:UpdateDungeonDropdown(state, self:HasDungeonOptions(), label)
		self:UpdateDungeonFooter(state, footer)
		self._dungeonDisplaySource = dungeonDisplaySource()
	end
	local interactionEnabled = self:IsFilterInteractionEnabled(state)
	self:ApplyFilterInteractionState(interactionEnabled, state)
	self:UpdatePartyProjection(interactionEnabled)
	self:UpdateRequiredSpecProjection(state, interactionEnabled)
end

function Panel:SetupDungeonMenu()
	if not self.dungeonDropdown or not self.dungeonDropdown.SetupMenu then
		return
	end
	if self.dungeonDropdown.SetSelectionText then
		self.dungeonDropdown:SetSelectionText(function()
			if Panel._dungeonDisplayReady then return Panel._dungeonDisplayLabel end
			return Panel:GetDungeonDropdownText()
		end)
	end
	self.dungeonDropdown:SetupMenu(function(_, root)
		if root.SetTag then
			root:SetTag("MENU_GF_MYTHIC_PLUS_BROWSE_DUNGEONS")
		end
		if root.CreateTitle then
			root:CreateTitle(localized(
				"MPLUS_BROWSE_FILTER_DUNGEONS",
				"选择赛季地下城"
			))
		end
		local options = Panel:GetDungeonOptions()
		if #options == 0 then
			if root.CreateTitle then
				root:CreateTitle(localized(
					"MPLUS_BROWSE_FILTER_NO_DUNGEONS",
					"暂无赛季地下城"
				))
			end
			return
		end
		root:CreateButton(localized("MPLUS_BROWSE_FILTER_SELECT_ALL", "全选"), function()
			Panel:SetAllDungeonsSelected(true)
			if MenuResponse then
				return MenuResponse.Refresh
			end
		end)
		root:CreateButton(localized("MPLUS_BROWSE_FILTER_CLEAR", "清空"), function()
			Panel:SetAllDungeonsSelected(false)
			if MenuResponse then
				return MenuResponse.Refresh
			end
		end)
		for index, option in ipairs(options) do
			local key = optionKey(option, index)
			local label = optionLabel(option, index)
			local dungeonKey = key
			local checkbox = root:CreateCheckbox(label, function()
				return Panel:IsDungeonSelected(dungeonKey)
			end, function()
				Panel:SetDungeonSelected(
					dungeonKey,
					not Panel:IsDungeonSelected(dungeonKey)
				)
				if MenuResponse then
					return MenuResponse.Refresh
				end
			end)
			if checkbox and checkbox.SetEnabled then
				checkbox:SetEnabled(option.available ~= false)
			end
		end
	end)
end

function Panel:CreateHeader(host)
	self.header = CreateFrame("Frame", nil, host)
	self.header:SetPoint("TOPLEFT", host, "TOPLEFT", 0, HEADER_TOP_OFFSET)
	self.header:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, HEADER_TOP_OFFSET)
	self.header:SetHeight(HEADER_H)
	self.header:SetFrameLevel(host:GetFrameLevel() + 4)
	if GF.GFUI.InstallBrowseHeaderChrome then
		GF.GFUI.InstallBrowseHeaderChrome(self.header, {
			backgroundInsetLeft = 0,
		})
	end

	self.headerTitle = GF.GFUI.CreateFontString(self.header, "OVERLAY", "GameFontNormal")
	self.headerTitle:SetPoint(
		"TOPLEFT",
		self.header,
		"TOPLEFT",
		0,
		HEADER_TEXT_OFFSET_Y
	)
	self.headerTitle:SetPoint(
		"BOTTOMRIGHT",
		self.header,
		"BOTTOMRIGHT",
		0,
		HEADER_TEXT_OFFSET_Y
	)
	self.headerTitle:SetJustifyH("CENTER")
	self.headerTitle:SetJustifyV("MIDDLE")
	applyFontSize(self.headerTitle, "GameFontNormal", HEADER_TEXT_SIZE)
	self.headerTitle:SetText(localized(
		"MPLUS_BROWSE_FILTER_TITLE",
		"寻找队伍"
	))
	self.headerTitle:SetTextColor(1, 0.82, 0)
	self.header:Hide()
end

function Panel:CreateDungeonBlock(parent)
	local block = createSectionContainer(parent, DUNGEON_BLOCK_H)
	self.dungeonBlockTitle = createSectionTitle(block, localized(
		"MPLUS_BROWSE_FILTER_DUNGEONS",
		"选择赛季地下城"
	))
	local dropdownHost = createSectionContainer(block, CONTROL_H)
	dropdownHost:SetWidth(NATIVE_CONTROL_W)
	dropdownHost:SetPoint(
		"BOTTOMLEFT",
		block,
		"BOTTOMLEFT",
		NATIVE_CONTROL_OFFSET_X,
		0
	)
	self.dungeonDropdownHost = dropdownHost

	local dropdown = GF.GFUI.CreateDropdownButton(dropdownHost)
	dropdown:SetAllPoints(dropdownHost)
	self.dungeonDropdown = dropdown
	self:SetupDungeonMenu()
	return block
end

function Panel:CreateMatchBlock(parent)
	local section = createSectionContainer(parent, MATCH_BLOCK_H)
	section:SetWidth(CARD_FRAME_W)
	section._gfLayoutX = CARD_FRAME_LAYOUT_X
	section._gfLayoutWidth = CARD_FRAME_W
	self.matchBlockTitle = createSectionTitle(section, localized(
		"MPLUS_BROWSE_FILTER_MATCH_TITLE",
		"快速筛选模式"
	), CARD_FRAME_OUTSET_X)
	local block = createCardBlock(section, MATCH_CARD_H)
	block._gfLayoutX = nil
	block._gfLayoutWidth = nil
	block:SetPoint(
		"TOPLEFT",
		section,
		"TOPLEFT",
		0,
		-(SECTION_TITLE_H + SECTION_CONTROL_GAP)
	)
	self.matchBlock = block
	self.matchRoleRow = createMatchRow(block, -MATCH_ROLE_ROW_TOP, localized(
		"MPLUS_BROWSE_FILTER_MATCH_ROLES",
		"职责"
	), "MPLUS_BROWSE_FILTER_MATCH_ROLES_TOOLTIP",
		"按照队内成员%s匹配",
		"MPLUS_BROWSE_FILTER_MATCH_ROLES_TOOLTIP_TERM",
		"职责", function(enabled)
		Panel:SetMatchPartyRoles(enabled)
	end)
	self.matchSpecRow = createMatchRow(block, -MATCH_SPEC_ROW_TOP, localized(
		"MPLUS_BROWSE_FILTER_MATCH_SPECS",
		"专精"
	), "FILTER_TIP_REQUIRED_SPECS",
		"只显示队内含任一所选专精的队伍。",
		nil, nil, function(enabled)
		Panel:SetRequiredSpecsEnabled(enabled)
	end)
	self:CreateRequiredSpecDropdown()
	return section
end

function Panel:CreatePresenceBlock(parent)
	local block = createSectionContainer(parent, PRESENCE_BLOCK_H)
	block:SetWidth(CARD_FRAME_W)
	block._gfLayoutX = CARD_FRAME_LAYOUT_X
	block._gfLayoutWidth = CARD_FRAME_W
	self.presenceBlockTitle = createSectionTitle(block, localized(
		"MPLUS_BROWSE_FILTER_ROLE_TITLE",
		"职责筛选模式"
	), CARD_FRAME_OUTSET_X)
	local card = createCardBlock(block, ROLE_CARD_H)
	card:SetPoint("TOPLEFT", block, "TOPLEFT", 0,
		-(SECTION_TITLE_H + SECTION_CONTROL_GAP))
	self.presenceCard = card
	self.presenceRows = {}
	local inset = STYLE.roleCardInsetX
	local rowWidth = CARD_FRAME_W - inset * 2
	local rowHeight = SPACING.rowHeight
	for index, definition in ipairs(ROLE_DEFS) do
		local role = definition.key
		local row = createPresenceRow(card, definition, rowWidth, rowHeight)
		row:SetPoint("TOPLEFT", card, "TOPLEFT",
			inset, -SPACING.cardInsetY - (index - 1) * rowHeight)
		row.missingCheck:SetScript("OnClick", function(self)
			Panel:SetRolePresence(
				role,
				self:GetChecked() == true and "missing" or nil
			)
		end)
		row.existingCheck:SetScript("OnClick", function(self)
			Panel:SetRolePresence(
				role,
				self:GetChecked() == true and "existing" or nil
			)
		end)
		self.presenceRows[role] = row
	end
	return block
end

function Panel:CreateThresholdBlock(parent)
	local block = createSectionContainer(parent, THRESHOLD_BLOCK_H)
	local columnWidth = math.floor(PANEL_CONTENT_W / 2)
	local openInputWidth = GF.MPLUS_BROWSE_THRESHOLD_OPEN_INPUT_W or 24
	local scoreInputWidth = GF.MPLUS_BROWSE_THRESHOLD_SCORE_INPUT_W or 68
	self.openSlotsRow = createOpenSlotsColumn(
		block,
		CARD_FRAME_OUTSET_X,
		columnWidth,
		openInputWidth,
		function(value)
			Panel:SetMinimumOpenSlots(value)
		end
	)
	self.scoreRow = createNumberColumn(
		block,
		CARD_FRAME_OUTSET_X + columnWidth,
		PANEL_CONTENT_W - columnWidth,
		scoreInputWidth,
		localized("MPLUS_BROWSE_FILTER_LEADER_SCORE", "最低评分"),
		9999,
		function(value)
			Panel:SetLeaderScoreMin(value)
		end
	)
	local dividerSpace = CreateFrame("Frame", nil, block)
	dividerSpace:EnableMouse(false)
	self.thresholdDividerSpace = dividerSpace
	self._layoutThresholdDivider = function()
		-- The titles are vertically centered in taller FontStrings. Use the
		-- text height so their empty top padding does not pull the rule upward.
		local textPadding
		for _, row in ipairs({ self.openSlotsRow, self.scoreRow }) do
			local label = row.label
			local labelHeight = label:GetHeight()
			local textHeight = label.GetStringHeight and label:GetStringHeight() or 0
			if not textHeight or textHeight <= 0 then
				local _, fontHeight = label:GetFont()
				textHeight = fontHeight or labelHeight
			end
			local padding = math.max(0, (labelHeight - textHeight) / 2)
			textPadding = math.min(textPadding or padding, padding)
		end
		dividerSpace:ClearAllPoints()
		if self.presenceCard then
			dividerSpace:SetPoint("TOPLEFT", self.presenceCard, "BOTTOMLEFT",
				STYLE.thresholdDividerInset, 0)
		else
			dividerSpace:SetPoint("TOPLEFT", block, "TOPLEFT",
				STYLE.thresholdDividerInset, BLOCK_GAP)
		end
		dividerSpace:SetPoint("BOTTOMRIGHT", block, "TOPRIGHT",
			-STYLE.thresholdDividerInset, -THRESHOLD_LABEL_TOP_INSET - textPadding)
	end
	-- The fading line stands alone; the native atlas adds visible end caps.
	local dividerLeft = dividerSpace:CreateTexture(nil, "OVERLAY")
	dividerLeft:SetPoint("LEFT", dividerSpace, "LEFT", 0, 0)
	dividerLeft:SetPoint("RIGHT", dividerSpace, "CENTER", 0, 0)
	dividerLeft:SetHeight(STYLE.thresholdDividerCoreHeight)
	local dividerRight = dividerSpace:CreateTexture(nil, "OVERLAY")
	dividerRight:SetPoint("LEFT", dividerSpace, "CENTER", 0, 0)
	dividerRight:SetPoint("RIGHT", dividerSpace, "RIGHT", 0, 0)
	dividerRight:SetHeight(STYLE.thresholdDividerCoreHeight)
	local function applyDividerHalf(texture, color, startAlpha, endAlpha)
		if texture.SetGradient and CreateColor then
			texture:SetColorTexture(1, 1, 1, 1)
			texture:SetGradient("HORIZONTAL",
				CreateColor(color[1], color[2], color[3], startAlpha),
				CreateColor(color[1], color[2], color[3], endAlpha))
		else
			texture:SetColorTexture(color[1], color[2], color[3],
				(startAlpha + endAlpha) / 2)
		end
	end
	self._applyThresholdDividerVisual = function(enabled)
		self._layoutThresholdDivider()
		local color = enabled == false and FILTER_DISABLED_TEXT_COLOR
			or GF.MPLUS_BROWSE_THRESHOLD_DIVIDER_COLOR
		local coreAlpha = GF.MPLUS_BROWSE_THRESHOLD_DIVIDER_CORE_ALPHA
		dividerLeft:Show()
		dividerRight:Show()
		applyDividerHalf(dividerLeft, color, 0, coreAlpha)
		applyDividerHalf(dividerRight, color, coreAlpha, 0)
	end
	self._applyThresholdDividerVisual(true)
	self.scoreRow.input:HookScript("OnEnter", function(owner)
		showLeaderScoreTooltip(owner)
	end)
	self.scoreRow.input:HookScript("OnLeave", function()
		if GameTooltip then
			GameTooltip:Hide()
		end
	end)
	return block
end

function Panel:CreateSearchBlock(parent)
	local block = createSectionContainer(parent, SEARCH_BLOCK_H)
	self.searchBoxHost = CreateFrame("Frame", nil, block)
	self.searchBoxHost:SetPoint(
		"TOPLEFT",
		block,
		"TOPLEFT",
		NATIVE_CONTROL_OFFSET_X,
		0
	)
	self.searchBoxHost:SetPoint(
		"BOTTOMRIGHT",
		block,
		"BOTTOMRIGHT",
		-NATIVE_CONTROL_OFFSET_X,
		0
	)

	self.searchPlaceholder = GF.GFUI.CreateFontString(
		self.searchBoxHost,
		"OVERLAY",
		"GameFontDisableSmall"
	)
	self.searchPlaceholder:SetPoint("LEFT", self.searchBoxHost, "LEFT", 7, 0)
	self.searchPlaceholder:SetPoint("RIGHT", self.searchBoxHost, "RIGHT", -7, 0)
	self.searchPlaceholder:SetJustifyH("LEFT")
	self.searchPlaceholder:SetMaxLines(1)
	self.searchPlaceholder:SetWordWrap(false)
	self.searchPlaceholder:SetText(
		(GF.L and GF.L.MPLUS_BROWSE_FILTER_SEARCH_PLACEHOLDER)
			or "名称、层数或说明"
	)
	fitFontToWidth(
		self.searchPlaceholder,
		math.max(1, NATIVE_CONTROL_W - 14),
		GF.MPLUS_BROWSE_SEARCH_MIN_TEXT_SIZE or 9
	)
	return block
end

function Panel:CreateActionBlock(parent)
	-- The background stays fixed while buttons center within the full action area.
	local footer = CreateFrame("Frame", nil, parent)
	footer:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
	footer:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
	footer:SetHeight(ACTION_STYLE.footerHeight)
	footer:SetFrameLevel(parent:GetFrameLevel() + 1)
	if GF.GFUI.InstallBrowseControlBarChrome then
		GF.GFUI.InstallBrowseControlBarChrome(footer, {
			backgroundParent = footer,
			leftInset = 0,
			rightInset = 0,
			height = GF.BROWSE_CONTROL_BACKGROUND_H or GF.SUBTITLE_HEADER_H or 26,
			topOffset = GF.BROWSE_CONTROL_BACKGROUND_OFFSET_Y or 0,
		})
	end
	self.actionFooter = footer
	local block = createSectionContainer(parent, ACTION_BLOCK_H)
	block:SetFrameLevel(parent:GetFrameLevel() + 3)
	local actionGroupW = ACTION_BUTTON_W * 2 + ACTION_BUTTON_GAP
	local actionOffsetX = math.floor((PANEL_CONTENT_W - actionGroupW) / 2)
	self.resetButtonHost = CreateFrame("Frame", nil, block)
	self.resetButtonHost:SetPoint(
		"TOPLEFT",
		block,
		"TOPLEFT",
		actionOffsetX,
		0
	)
	self.resetButtonHost:SetSize(ACTION_BUTTON_W, ACTION_BLOCK_H)
	self.searchButtonHost = CreateFrame("Frame", nil, block)
	self.searchButtonHost:SetPoint(
		"TOPLEFT",
		self.resetButtonHost,
		"TOPRIGHT",
		ACTION_BUTTON_GAP,
		0
	)
	self.searchButtonHost:SetSize(ACTION_BUTTON_W, ACTION_BLOCK_H)

	self.fallbackSearchButton = GF.GFUI.CreatePanelButton(
		self.searchButtonHost,
		(GF.L and GF.L.SEARCH) or "搜索",
		ACTION_BUTTON_W
	)
	self.fallbackSearchButton:SetAllPoints()
	self.fallbackSearchButton:SetScript("OnClick", function()
		Panel:RequestSearch()
	end)
	self.fallbackSearchButton:SetEnabled(false)

	self.fallbackResetButton = GF.GFUI.CreatePanelButton(
		self.resetButtonHost,
		(GF.L and (GF.L.RESET or GF.L.FILTER_RESET)) or "重置",
		ACTION_BUTTON_W
	)
	self.fallbackResetButton:SetAllPoints()
	self.fallbackResetButton:SetScript("OnClick", function()
		Panel:RequestReset()
	end)
	return block
end

function Panel:Layout(force)
	if not (self.frame and self.layoutBlocks) or self._layoutBusy then
		return
	end
	local width, height = self.frame:GetWidth(), self.frame:GetHeight()
	if force == false and width == self._layoutWidth and height == self._layoutHeight then return end
	self._layoutBusy = true
	local contentTop = -(HEADER_TOP_OFFSET - HEADER_H - CONTENT_TOP_GAP)
	local topOffset = -contentTop
	for index = 1, #self.layoutBlocks - 1 do
		local entry = self.layoutBlocks[index]
		topOffset = topOffset - (entry.gapBefore or 0)
		local block = entry.frame
		local layoutX = tonumber(block._gfLayoutX) or PANEL_INSET_X
		local layoutWidth = tonumber(block._gfLayoutWidth)
			or PANEL_CONTENT_W
		block:ClearAllPoints()
		block:SetPoint(
			"TOPLEFT",
			self.frame,
			"TOPLEFT",
			layoutX + CONTENT_OFFSET_X,
			topOffset
		)
		block:SetSize(layoutWidth, entry.height)
		topOffset = topOffset - entry.height
	end

	local actionEntry = self.layoutBlocks[#self.layoutBlocks]
	local actionBlock = actionEntry.frame
	local actionX = tonumber(actionBlock._gfLayoutX) or PANEL_INSET_X
	local actionWidth = tonumber(actionBlock._gfLayoutWidth)
		or PANEL_CONTENT_W
	actionBlock:ClearAllPoints()
	actionBlock:SetPoint(
		"BOTTOMLEFT",
		self.frame,
		"BOTTOMLEFT",
		actionX + CONTENT_OFFSET_X,
		ACTION_STYLE.buttonBottomInset
	)
	actionBlock:SetSize(actionWidth, actionEntry.height)
	if self._layoutThresholdDivider then
		self._layoutThresholdDivider()
	end

	self._layoutWidth, self._layoutHeight = width, height
	self._layoutBusy = nil
end

function Panel:Init(host)
	if self.frame or not host then
		return
	end
	self.host = host
	self.frame = CreateFrame("Frame", "GroupFinderAddonMythicPlusBrowseFilterPanel", host)
	self.frame:SetAllPoints(host)
	self.frame:SetFrameLevel(host:GetFrameLevel() + 3)
	self.frame:Hide()
	self:CreateHeader(host)

	self.dungeonBlock = self:CreateDungeonBlock(self.frame)
	self.matchSection = self:CreateMatchBlock(self.frame)
	self.presenceBlock = self:CreatePresenceBlock(self.frame)
	self.thresholdBlock = self:CreateThresholdBlock(self.frame)
	self.searchBlock = self:CreateSearchBlock(self.frame)
	self.actionBlock = self:CreateActionBlock(self.frame)
	self.layoutBlocks = {
		{ frame = self.dungeonBlock, height = DUNGEON_BLOCK_H },
		{ frame = self.matchSection, height = MATCH_BLOCK_H, gapBefore = BLOCK_GAP },
		{ frame = self.presenceBlock, height = PRESENCE_BLOCK_H, gapBefore = BLOCK_GAP },
		{ frame = self.thresholdBlock, height = THRESHOLD_BLOCK_H, gapBefore = BLOCK_GAP },
		{ frame = self.searchBlock, height = SEARCH_BLOCK_H, gapBefore = SPACING.searchGap },
		{ frame = self.actionBlock, height = ACTION_BLOCK_H },
	}
	self.frame:SetScript("OnSizeChanged", function()
		Panel:Layout(false)
	end)
	self:Layout()

	self.frame:SetScript("OnShow", function()
		Panel:BindController()
		Panel:Layout(false)
		Panel:Refresh()
	end)
	self.frame:SetScript("OnHide", function()
		Panel._dungeonDisplayReady = nil
		Panel._dungeonDisplaySource = nil
		settleProjectionMotion(Panel.matchRoleRow)
		settleProjectionMotion(Panel.matchSpecRow)
		if Panel.matchSpecRow and Panel.matchSpecRow.dropdown then
			Panel.matchSpecRow.dropdown:CloseMenu()
		end
		if Panel.openSlotsRow and Panel.openSlotsRow.input then
			Panel.openSlotsRow.input:ClearFocus()
		end
		if Panel.scoreRow and Panel.scoreRow.input then
			Panel.scoreRow.input:ClearFocus()
		end
	end)
	self:BindController()
	self:Refresh()
end

function Panel:SetSelection(selection)
	self.selection = selection
	if self.frame and self.frame:IsShown() then
		self:Refresh()
	end
end

function Panel:RefreshLocale()
	if not self.frame then
		return
	end
	if self.headerTitle then
		self.headerTitle:SetText(localized(
			"MPLUS_BROWSE_FILTER_TITLE",
			"寻找队伍"
		))
	end
	if self.dungeonBlockTitle then
		self.dungeonBlockTitle:SetText(localized(
			"MPLUS_BROWSE_FILTER_DUNGEONS",
			"选择赛季地下城"
		))
		fitFontToWidth(
			self.dungeonBlockTitle,
			self.dungeonBlockTitle._gfSidebarFitWidth,
			10
		)
	end
	if self.matchBlockTitle then
		self.matchBlockTitle:SetText(localized(
			"MPLUS_BROWSE_FILTER_MATCH_TITLE",
			"快速筛选模式"
		))
		fitFontToWidth(
			self.matchBlockTitle,
			self.matchBlockTitle._gfSidebarFitWidth,
			10
		)
	end
	if self.matchRoleRow then
		self.matchRoleRow.label:SetText(localized(
			"MPLUS_BROWSE_FILTER_MATCH_ROLES",
			"职责"
		))
		fitFontToWidth(
			self.matchRoleRow.label,
			MATCH_LABEL_FIT_W,
			MATCH_LABEL_MIN_FONT_SIZE
		)
	end
	if self.matchSpecRow then
		self.matchSpecRow.label:SetText(localized(
			"MPLUS_BROWSE_FILTER_MATCH_SPECS",
			"专精"
		))
		fitFontToWidth(
			self.matchSpecRow.label,
			MATCH_LABEL_FIT_W,
			MATCH_LABEL_MIN_FONT_SIZE
		)
	end
	if self.presenceBlockTitle then
		self.presenceBlockTitle:SetText(localized(
			"MPLUS_BROWSE_FILTER_ROLE_TITLE",
			"职责筛选模式"
		))
		fitFontToWidth(
			self.presenceBlockTitle,
			self.presenceBlockTitle._gfSidebarFitWidth,
			10
		)
	end
	for _, definition in ipairs(ROLE_DEFS) do
		local row = self.presenceRows and self.presenceRows[definition.key]
		if row then
			row.label:SetText(localized(definition.labelKey, definition.label))
			fitFontToWidth(row.label, row.label:GetWidth(), 8)
			row.missingCheck.label:SetText(localized("MPLUS_BROWSE_FILTER_MISSING", "需求"))
			row.existingCheck.label:SetText(localized("MPLUS_BROWSE_FILTER_EXISTING", "已有"))
			for _, choice in ipairs({ row.missingCheck, row.existingCheck }) do
				fitFontToWidth(choice.label, choice.label:GetWidth(), 8)
			end
		end
	end
	if self.openSlotsRow then
		self.openSlotsRow.label:SetText(localized(
			"MPLUS_BROWSE_FILTER_MIN_OPEN_SLOTS",
			"至少空位"
		))
		fitFontToWidth(
			self.openSlotsRow.label,
			math.max(1, self.openSlotsRow:GetWidth() - 4),
			8
		)
	end
	if self.scoreRow then
		self.scoreRow.label:SetText(localized(
			"MPLUS_BROWSE_FILTER_LEADER_SCORE",
			"最低评分"
		))
		fitFontToWidth(
			self.scoreRow.label,
			math.max(1, self.scoreRow:GetWidth() - 4),
			8
		)
	end
	if self.searchPlaceholder then
		self.searchPlaceholder:SetText(
			(GF.L and GF.L.MPLUS_BROWSE_FILTER_SEARCH_PLACEHOLDER)
				or "名称、层数或说明"
		)
		fitFontToWidth(
			self.searchPlaceholder,
			math.max(1, NATIVE_CONTROL_W - 14),
			GF.MPLUS_BROWSE_SEARCH_MIN_TEXT_SIZE or 9
		)
	end
	if self.fallbackSearchButton then
		self.fallbackSearchButton:SetText(
			(GF.L and GF.L.SEARCH) or "搜索"
		)
	end
	if self.fallbackResetButton then
		self.fallbackResetButton:SetText(
			(GF.L and (GF.L.RESET or GF.L.FILTER_RESET))
				or "重置"
		)
	end
	self:BindRequiredSpecMenu()
	self:Refresh()
end

function Panel:SetVisible(visible)
	if not self.frame then
		return
	end
	if visible then
		self.frame:Show()
		if self.header then
			self.header:Show()
		end
	else
		self.frame:Hide()
		if self.header then
			self.header:Hide()
		end
	end
end

function Panel:IsShown()
	return self.frame and self.frame:IsShown() or false
end
