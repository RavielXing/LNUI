local ADDON_NAME, T = ...
T.shared = {}
T.state = {lastKnownOrderCount = 0, dfpoCanProceed = false, orderListBackup = nil, lastMaterialNeedsSnapshot = nil}
local S = T.shared
local rawL = T.L or {}
local L = setmetatable({}, {__call = function(_, k, a) return rawL[k] or (a or k) end})
T.L = L
local tooltip = CreateFrame("GameTooltip", "DFCN_PatronOffersTooltip", UIParent, "GameTooltipTemplate")
local TOOLTIP_FONT_SIZE = 14
local function ApplyTooltipLineFont(fs)
	if type(fs) ~= "table" then return end
	local ok, font, height, flags = pcall(fs.GetFont, fs)
	if not ok or type(font) ~= "string" or issecretvalue(font) then return end
	if type(height) == "number" and not issecretvalue(height) and height == TOOLTIP_FONT_SIZE then return end
	if type(flags) ~= "string" or issecretvalue(flags) then flags = "" end
	pcall(fs.SetFont, fs, font, TOOLTIP_FONT_SIZE, flags)
end
local function ApplyTooltipFontSize(tip, numLines)
	if not numLines then return end
	for i = 1, numLines do
		ApplyTooltipLineFont(tip:GetLeftLine(i))
		ApplyTooltipLineFont(tip:GetRightLine(i))
	end
end
local function ApplyCurrentTooltipFont(tip)
	local n = tip:NumLines()
	tip.dfpoTooltipFontLines = n
	ApplyTooltipFontSize(tip, n)
end
tooltip:HookScript("OnShow", ApplyCurrentTooltipFont)
tooltip:SetScript("OnUpdate", function(self, elapsed)
	GameTooltip_OnUpdate(self, elapsed)
	local n = self:NumLines()
	if n ~= self.dfpoTooltipFontLines then
		self.dfpoTooltipFontLines = n
		ApplyTooltipFontSize(self, n)
	end
end)
T.Tooltip = tooltip

local TRACK_WIDTH = 10
local THUMB_WIDTH = 8
local STEPPER_SIZE = 16
local STEPPER_RESERVE = 20
local STEPPER_MARGIN_Y = 2
local STEPPER_PUSH_OFFSET_Y = 2
local THUMB_MIN_SIZE = 18
local SMALL_THUMB_THRESHOLD = 32
local THUMB_MID_CUT_HEIGHT = 715
local THUMB_MID_TOP_OFFSET = 8
local THUMB_MID_BOTTOM_OFFSET = 10
local SMALL_THUMB_MID_BOTTOM_OFFSET = 6
local HOLD_ACTION_DELAY = 0.15
local PAGE_DELAY = 0.25
local STEPPER_REPEAT_DELAY = 1 / 3
local ANIMATION_DURATION = 0.2
local MIN_ANIMATION_FRAMERATE = 45
local OUTER_WIDTH = 20
local THUMB_HIT_EXPAND = (TRACK_WIDTH - THUMB_WIDTH) / 2

local function CreateScrollBarTrio(parent, layer)
	return {
		top = parent:CreateTexture(nil, layer, nil, 0),
		mid = parent:CreateTexture(nil, layer, nil, -1),
		bot = parent:CreateTexture(nil, layer, nil, 0),
	}
end

local function SetTrioShown(trio, shown)
	trio.top:SetShown(shown)
	trio.mid:SetShown(shown)
	trio.bot:SetShown(shown)
end

local function ApplyThumbTrio(trio, height, isSmall, suffix)
	trio.top:SetAtlas("minimal-scrollbar-thumb-top" .. suffix, true)
	trio.mid:SetAtlas("minimal-scrollbar-thumb-middle" .. suffix, true)
	trio.bot:SetAtlas(isSmall and ("minimal-scrollbar-small-thumb-bottom" .. suffix) or ("minimal-scrollbar-thumb-bottom" .. suffix), true)
	trio.mid:SetTexCoord(0, 1, 0, height < THUMB_MID_CUT_HEIGHT and height / THUMB_MID_CUT_HEIGHT or 1)
	trio.top:ClearAllPoints()
	trio.top:SetPoint("TOP", 0, 0)
	trio.bot:ClearAllPoints()
	trio.bot:SetPoint("BOTTOM", 0, 0)
	trio.mid:ClearAllPoints()
	trio.mid:SetPoint("TOP", 0, -THUMB_MID_TOP_OFFSET)
	trio.mid:SetPoint("BOTTOM", 0, isSmall and SMALL_THUMB_MID_BOTTOM_OFFSET or THUMB_MID_BOTTOM_OFFSET)
end

local function CreateScrollBar(parent)
	local bar = CreateFrame("Frame", nil, parent)
	bar:SetWidth(OUTER_WIDTH)
	bar:EnableMouse(true)
	bar:EnableMouseWheel(true)
	local value = 0
	local minValue = 0
	local maxValue = 100
	local windowRange = 10
	local valueStep = 1
	local stepsPerPage = 1
	local stepsPerWheel
	local enabled = true
	local thumbSizeCache = 0
	local thumbOffsetMul = 0
	local animTarget, animFrom, animStartTime, animDuration
	local pressMode, pressStartTime, pressStartValue, pressStartY, pressSign, nextPageTime
	local heldStepper, heldStepperTime
	local wheelTarget, wheelFrame, coverTarget, coverFrame
	local valueChangedHandler
	local stepUp, stepDown
	local stepBy, onUpdate
	local track = CreateFrame("Frame", nil, bar)
	track:EnableMouse(true)
	track:SetWidth(TRACK_WIDTH)
	track:SetPoint("TOP", 0, -STEPPER_RESERVE)
	track:SetPoint("BOTTOM", 0, STEPPER_RESERVE)
	local trackTop = track:CreateTexture(nil, "BACKGROUND", nil, 0)
	local trackMid = track:CreateTexture(nil, "BACKGROUND", nil, -1)
	local trackBottom = track:CreateTexture(nil, "BACKGROUND", nil, 0)
	trackTop:SetAtlas("minimal-scrollbar-track-top", true)
	trackMid:SetAtlas("!minimal-scrollbar-track-middle", true)
	trackBottom:SetAtlas("minimal-scrollbar-track-bottom", true)
	trackTop:SetPoint("TOP", 0, 1)
	trackBottom:SetPoint("BOTTOM", 0, 1)
	trackMid:SetPoint("TOPLEFT", trackTop, "BOTTOMLEFT", 0, 0)
	trackMid:SetPoint("BOTTOMRIGHT", trackBottom, "TOPRIGHT", 0, 0)
	local thumb = CreateFrame("Frame", nil, track)
	thumb:SetWidth(THUMB_WIDTH)
	thumb:SetHitRectInsets(-THUMB_HIT_EXPAND, -THUMB_HIT_EXPAND, 0, 0)
	thumb:EnableMouseMotion(true)
	local normalTrio = CreateScrollBarTrio(thumb, "BACKGROUND")
	local hoverTrio = CreateScrollBarTrio(thumb, "HIGHLIGHT")
	local pressedTrio = CreateScrollBarTrio(thumb, "BACKGROUND")
	SetTrioShown(pressedTrio, false)
	local function notifyValueChanged()
		if valueChangedHandler then
			valueChangedHandler(bar, value)
		end
	end
	local function refreshSteppers()
		if not stepUp then return end
		stepUp:SetEnabled(enabled and value > minValue)
		stepDown:SetEnabled(enabled and value < maxValue)
	end
	local function updateThumbPosition()
		if maxValue <= minValue then return end
		thumb:SetPoint("TOP", 0, (value - minValue) * thumbOffsetMul)
	end
	local function applyThumbTextures(height)
		local isSmall = height < SMALL_THUMB_THRESHOLD
		ApplyThumbTrio(normalTrio, height, isSmall, "")
		ApplyThumbTrio(hoverTrio, height, isSmall, "-over")
		ApplyThumbTrio(pressedTrio, height, isSmall, "-down")
	end
	local function updateThumbSizeAndPosition()
		local range = maxValue - minValue
		thumb:SetShown(range > 0)
		if range <= 0 then
			thumbOffsetMul = 0
			return
		end
		local trackHeight = track:GetHeight()
		local size = math.max(THUMB_MIN_SIZE, windowRange / (range + windowRange) * trackHeight)
		local mul = (size - trackHeight) / range
		if thumbSizeCache ~= size or thumbOffsetMul ~= mul then
			thumbSizeCache, thumbOffsetMul = size, mul
			thumb:SetHeight(size)
			applyThumbTextures(size)
		end
		updateThumbPosition()
	end
	local function applyValue(newValue)
		if newValue < minValue then newValue = minValue elseif newValue > maxValue then newValue = maxValue end
		local oldValue = value
		value = newValue
		updateThumbPosition()
		refreshSteppers()
		if value ~= oldValue then
			notifyValueChanged()
		end
		return value ~= oldValue
	end
	local function refreshThumbState()
		local dragging = pressMode == "THUMB"
		SetTrioShown(normalTrio, not dragging)
		SetTrioShown(pressedTrio, dragging)
		thumb:EnableMouseMotion(enabled and not dragging)
	end
	local function refreshCover()
		local need = coverTarget and (animTarget ~= nil or pressMode ~= nil)
		if not need then
			if coverFrame then coverFrame:Hide() end
			return
		end
		if not coverFrame then
			coverFrame = CreateFrame("Frame", nil, bar)
			coverFrame:EnableMouseMotion(true)
		end
		coverFrame:ClearAllPoints()
		coverFrame:SetPoint("TOPLEFT", coverTarget, 0, 0)
		coverFrame:SetPoint("BOTTOMRIGHT", coverTarget, 0, 0)
		coverFrame:SetFrameLevel(math.min(9900, coverTarget:GetFrameLevel() + 1000))
		coverFrame:Show()
	end
	local function updateTicker()
		if animTarget or pressMode then
			track:SetScript("OnUpdate", onUpdate)
		else
			track:SetScript("OnUpdate", nil)
		end
	end
	local function clampStep(candidate)
		if valueStep > 0 then
			local mod = candidate % valueStep
			if mod > 0 then
				candidate = candidate - mod + (mod * 2 > valueStep and valueStep or 0)
			end
		end
		if candidate < minValue then return minValue end
		if candidate > maxValue then return maxValue end
		return candidate
	end
	local function animateTo(target)
		if target == value then
			animTarget, animFrom = nil, nil
			refreshCover()
			updateTicker()
			return
		end
		if target == animTarget then return end
		if GetFramerate() < MIN_ANIMATION_FRAMERATE and not animTarget then
			animTarget, animFrom = nil, nil
			applyValue(target)
			refreshCover()
			updateTicker()
			return
		end
		animFrom = value
		animTarget = target
		animStartTime = GetTime()
		animDuration = ANIMATION_DURATION
		refreshCover()
		updateTicker()
	end
	stepBy = function(steps, allowAnimation)
		if steps == 0 then return end
		local sign = steps < 0 and -1 or 1
		local delta = steps * (valueStep > 0 and valueStep or 1)
		local base = value
		if animTarget and (animTarget - value) * sign > 0 then
			base = animTarget
		end
		local target = clampStep(base + delta)
		if allowAnimation == false then
			animTarget, animFrom = nil, nil
			applyValue(target)
			refreshCover()
			updateTicker()
		else
			animateTo(target)
		end
	end
	local function onStepperUpdate(self)
		if heldStepper ~= self then
			self:SetScript("OnUpdate", nil)
			return
		end
		if heldStepperTime and heldStepperTime <= GetTime() then
			local isUp = self == stepUp
			if not enabled or (isUp and value <= minValue) or (not isUp and value >= maxValue) then
				self:SetScript("OnUpdate", nil)
				return
			end
			stepBy(isUp and -1 or 1)
			heldStepperTime = GetTime() + STEPPER_REPEAT_DELAY
			PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
		end
	end
	local function createStepper(isUp)
		local btn = CreateFrame("Button", nil, bar)
		btn:SetSize(STEPPER_SIZE, STEPPER_SIZE)
		btn:SetPoint(isUp and "TOP" or "BOTTOM", 0, isUp and -STEPPER_MARGIN_Y or STEPPER_MARGIN_Y)
		btn:SetNormalTexture("")
		btn:SetHighlightTexture("")
		btn:SetPushedTexture("")
		btn:SetDisabledTexture("")
		local normal, highlight, pushed, disabled = btn:GetNormalTexture(), btn:GetHighlightTexture(), btn:GetPushedTexture(), btn:GetDisabledTexture()
		for _, tex in ipairs({normal, highlight, pushed, disabled}) do
			tex:ClearAllPoints()
			tex:SetPoint("CENTER")
			tex:SetBlendMode("BLEND")
		end
		local baseAtlas = isUp and "minimal-scrollbar-arrow-top" or "minimal-scrollbar-arrow-bottom"
		normal:SetAtlas(baseAtlas, true)
		highlight:SetAtlas(baseAtlas .. "-over", true)
		pushed:SetAtlas(baseAtlas .. "-down", true)
		pushed:SetPoint("CENTER", 0, isUp and STEPPER_PUSH_OFFSET_Y or -STEPPER_PUSH_OFFSET_Y)
		disabled:SetAtlas(baseAtlas, true)
		disabled:SetDesaturated(true)
		disabled:SetVertexColor(0.5, 0.5, 0.5)
		btn:SetScript("OnMouseDown", function(self, button)
			if button ~= "LeftButton" or not enabled then return end
			local delta = isUp and -1 or 1
			if isUp and value <= minValue or not isUp and value >= maxValue then return end
			stepBy(delta)
			heldStepper, heldStepperTime = self, GetTime() + STEPPER_REPEAT_DELAY
			self:SetScript("OnUpdate", onStepperUpdate)
			PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
		end)
		btn:SetScript("OnMouseUp", function(self, button)
			if button ~= "LeftButton" then return end
			self:SetScript("OnUpdate", nil)
			if heldStepper == self then heldStepper, heldStepperTime = nil, nil end
		end)
		return btn
	end
	stepUp = createStepper(true)
	stepDown = createStepper(false)
	onUpdate = function()
		local now = GetTime()
		if animTarget then
			local progress = (now - animStartTime) / animDuration
			if progress >= 1 then
				local target = animTarget
				animTarget, animFrom = nil, nil
				applyValue(target)
				refreshCover()
			else
				local eased = progress * progress * (3 - 2 * progress)
				applyValue(animFrom + (animTarget - animFrom) * eased)
			end
		end
		if pressMode == "THUMB" then
			local doNothing = pressStartTime + HOLD_ACTION_DELAY > now
			if doNothing then
				local _x, cursorY = GetCursorPosition()
				if (cursorY - pressStartY) ^ 2 >= 5 then doNothing = false end
			end
			if not doNothing then
				local scale = track:GetEffectiveScale()
				local _x, cursorY = GetCursorPosition()
				local offset = (pressStartY - cursorY) / scale
				local newValue = pressStartValue
				if offset * offset > 0.5 and thumbOffsetMul ~= 0 then
					newValue = pressStartValue - offset / thumbOffsetMul
				end
				applyValue(newValue)
			end
		elseif pressMode == "TRACK" then
			if now >= nextPageTime then
				if thumb:IsMouseOver(0, 0, -9000, 9000) then
					pressMode = nil
					refreshThumbState()
					refreshCover()
				else
					local _x, cursorY = GetCursorPosition()
					local dir = cursorY / thumb:GetEffectiveScale() >= thumb:GetTop() and -1 or 1
					if dir == pressSign then
						stepBy(stepsPerPage * dir)
						nextPageTime = now + PAGE_DELAY
					else
						pressMode = nil
						refreshThumbState()
						refreshCover()
					end
				end
			end
		end
		if not animTarget and not pressMode then
			track:SetScript("OnUpdate", nil)
		end
	end
	local function onTrackMouseDown(self, button)
		if button ~= "LeftButton" or not enabled or minValue >= maxValue then return end
		pressStartTime = GetTime()
		pressStartValue = value
		local _x, cursorY = GetCursorPosition()
		pressStartY = cursorY
		if thumb:IsMouseOver(0, 0, -9000, 9000) then
			pressMode = "THUMB"
			refreshThumbState()
			PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
		else
			pressMode = "TRACK"
			pressSign = cursorY / thumb:GetEffectiveScale() >= thumb:GetTop() and -1 or 1
			nextPageTime = pressStartTime + PAGE_DELAY
			stepBy(stepsPerPage * pressSign)
		end
		refreshCover()
		updateTicker()
	end
	local function onTrackMouseUp(self, button)
		if button ~= "LeftButton" or not pressMode then return end
		pressMode = nil
		refreshThumbState()
		refreshCover()
		updateTicker()
	end
	local function onMouseWheel(self, delta)
		if enabled and pressMode ~= "THUMB" then
			stepBy(-delta * (stepsPerWheel or stepsPerPage))
		end
	end
	track:SetScript("OnMouseDown", onTrackMouseDown)
	track:SetScript("OnMouseUp", onTrackMouseUp)
	track:SetScript("OnSizeChanged", function() updateThumbSizeAndPosition() end)
	bar:SetScript("OnMouseWheel", onMouseWheel)
	bar:SetScript("OnShow", function()
		refreshThumbState()
		updateThumbSizeAndPosition()
		refreshCover()
		if wheelTarget then bar:SetWheelScrollTarget(wheelTarget) end
	end)
	function bar:SetMinMaxValues(minVal, maxVal)
		if minVal == minValue and maxVal == maxValue then return end
		minValue = minVal
		maxValue = maxVal < minValue and minValue or maxVal
		animTarget, animFrom = nil, nil
		pressMode = nil
		refreshThumbState()
		refreshCover()
		updateTicker()
		local oldValue = value
		if value < minValue then value = minValue elseif value > maxValue then value = maxValue end
		updateThumbSizeAndPosition()
		refreshSteppers()
		if value ~= oldValue then
			notifyValueChanged()
		end
	end
	function bar:SetWindowRange(range)
		if windowRange == range then return end
		windowRange = range
		animTarget, animFrom = nil, nil
		pressMode = nil
		refreshThumbState()
		refreshCover()
		updateTicker()
		updateThumbSizeAndPosition()
	end
	function bar:SetValueStep(step)
		valueStep = step
	end
	function bar:SetStepsPerPage(steps, ...)
		stepsPerPage = steps
		if select("#", ...) > 0 then
			stepsPerWheel = ...
		end
	end
	function bar:SetWheelScrollTarget(target)
		wheelTarget = target
		if not target then
			if wheelFrame then wheelFrame:Hide() end
			return
		end
		if not wheelFrame then
			wheelFrame = CreateFrame("Frame", nil, bar)
			wheelFrame:EnableMouseWheel(true)
			wheelFrame:SetScript("OnMouseWheel", onMouseWheel)
		end
		wheelFrame:ClearAllPoints()
		wheelFrame:SetPoint("TOPLEFT", target, 0, 0)
		wheelFrame:SetPoint("BOTTOMRIGHT", target, 0, 0)
		wheelFrame:SetFrameLevel(math.min(bar:GetFrameLevel(), target:GetFrameLevel()))
		wheelFrame:Show()
	end
	function bar:SetCoverTarget(target)
		coverTarget = target
		refreshCover()
	end
	function bar:SetOnValueChanged(handler)
		valueChangedHandler = handler
	end
	function bar:GetValue()
		return value
	end
	function bar:SetEnabled(valueEnabled)
		enabled = not not valueEnabled
		refreshSteppers()
		refreshThumbState()
		refreshCover()
	end
	updateThumbSizeAndPosition()
	return bar
end

T.CreateScrollBar = CreateScrollBar
local GameTooltip = T.Tooltip
local function EnsureDatabaseDefaults()
	if not DFCN_PatronOffersDB then DFCN_PatronOffersDB = {} end
	local db = DFCN_PatronOffersDB
	if type(db.filters) ~= "table" then
		db.filters = {}
	end
	local f = db.filters
	if f.unlearned == nil then f.unlearned = true end
	if f.needFocus == nil then f.needFocus = false end
	if f.profitBelow == nil then f.profitBelow = false end
	if f.profitThreshold == nil then f.profitThreshold = 0 end
	if db.autoShowSummary == nil then db.autoShowSummary = false end--lnui
	if type(db.autoOrderConcentration) ~= "table" then db.autoOrderConcentration = {} end
	if db.autoOpenRewardItems == nil then db.autoOpenRewardItems = true end
	if db.autoSwitchToCustomer == nil then db.autoSwitchToCustomer = true end
	if db.autoBuyVendorItems == nil then db.autoBuyVendorItems = false end
	if db.autoEquipProficiencyTool == nil then db.autoEquipProficiencyTool = false end
	if db.autoCompleteAllOrders == nil then db.autoCompleteAllOrders = false end
	if db.autoAdjustWithAH == nil then db.autoAdjustWithAH = false end
	if db.ignorePriceDiff == nil then db.ignorePriceDiff = true end
	if db.priceDiffThreshold == nil then db.priceDiffThreshold = 10 * 10000 end
	if db.autoSwitchActionBar == nil then db.autoSwitchActionBar = false end
	if db.switchActionBarPage == nil then db.switchActionBarPage = 2 end
	if db.autoShoppingSearch == nil then db.autoShoppingSearch = false end
	if f.showFilteredOrders == nil then f.showFilteredOrders = true end
	if db.autoUseFinishingItem == nil then db.autoUseFinishingItem = false end
	if db.enableOptimalFinishing == nil then db.enableOptimalFinishing = true end
	if db.autoMailManagement == nil then db.autoMailManagement = false end
	if db.silentMode == nil then db.silentMode = false end
	if db.enableRecipeToolSwitch == nil then db.enableRecipeToolSwitch = false end
	if not db.recipeConcPref then db.recipeConcPref = {} end
	if type(db.recipeMatPref) ~= "table" then db.recipeMatPref = {} end
	if db.finishingItemThreshold == nil then db.finishingItemThreshold = 1500 * 10000 end
	if db.knowledgeValue1 == nil then db.knowledgeValue1 = 0 end
	if db.knowledgeValue2 == nil then db.knowledgeValue2 = 0 end
	if db.currencyValue30 == nil then db.currencyValue30 = 0 end
	if db.chestValue == nil then db.chestValue = 0 end
	if db.goldStarValue == nil then db.goldStarValue = 0 end
	if not db.specFilters then db.specFilters = {} end
	if not db.specEnabled then db.specEnabled = {} end
	if not db.specRewardValues then db.specRewardValues = {} end
	if db.summaryFrameLocked == nil then db.summaryFrameLocked = false end
end
EnsureDatabaseDefaults()
local ui = {syncID = 0, manualSummaryOpen = false, autoShowSummary = DFCN_PatronOffersDB.autoShowSummary, lastShownProfId = nil}
if DFCN_PatronOffersDB.profitSortAsc ~= nil then
	ui.sortBy = 2
	ui.sortAsc = DFCN_PatronOffersDB.profitSortAsc
end
local ORDER_COLUMN_WIDTH, COST_COLUMN_WIDTH, REWARD_COLUMN_WIDTH, PATRON_COLUMN_WIDTH = 356, 110, 130, 130
local COST_COLUMN_XOFS, REWARD_COLUMN_XOFS, PATRON_COLUMN_XOFS = ORDER_COLUMN_WIDTH, ORDER_COLUMN_WIDTH + COST_COLUMN_WIDTH, ORDER_COLUMN_WIDTH + COST_COLUMN_WIDTH + REWARD_COLUMN_WIDTH
local DUMMY_SORT = {reversed = false, sortType = 0}
local SLOT_FRAME_ATLAS = "Professions-Slot-Frame"
local SLOT_QUALITY_FRAMES = {SLOT_FRAME_ATLAS, SLOT_FRAME_ATLAS .. "-Green", SLOT_FRAME_ATLAS .. "-Blue", SLOT_FRAME_ATLAS .. "-Epic", SLOT_FRAME_ATLAS .. "-Legendary"}
local SKILLUP_RANK_ICONS = {}
SKILLUP_RANK_ICONS[0] = "Professions-Icon-Skill-High"
SKILLUP_RANK_ICONS[1] = "Professions-Icon-Skill-Medium"
SKILLUP_RANK_ICONS[2] = "Professions-Icon-Skill-Low"
local DIFFICULTY_COLOR_CODE = {}
DIFFICULTY_COLOR_CODE[0] = DIFFICULT_DIFFICULTY_COLOR_CODE
DIFFICULTY_COLOR_CODE[1] = FAIR_DIFFICULTY_COLOR_CODE
DIFFICULTY_COLOR_CODE[2] = EASY_DIFFICULTY_COLOR_CODE
local EXPIRY_COLOR_TIERS = {"|cffa0a0a0", 21600, "|cffe8e800", 3600, "|cffd84000", -math.huge}
local function SilentPrint(...)
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.silentMode then return end
	print(...)
end
local function GetEUIWSkin()
	if not (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("EllesmereUIBlizzardSkin")) then return end
	local EUI = _G.EllesmereUI
	local EUI_ns = EUI and EUI._ModuleNS and EUI._ModuleNS.EllesmereUIBlizzardSkin
	local WSkin = EUI_ns and EUI_ns.WSkin
	if WSkin and WSkin.Button and WSkin.Checkbox and WSkin.EditBox then
		return WSkin
	end
end
local function GetNDuiBase()
	local ns = _G.NDui
	local base = ns and ns[1]
	if base and base.Reskin and base.ReskinCheck and base.ReskinEditBox then
		return base
	end
end
local function SkinFrame(frame, keepIcon)
	if not frame then return end
	local E = _G.ElvUI and unpack(_G.ElvUI)
	if E and E.Skins then
		local objType = frame:GetObjectType()
		if objType == "CheckButton" and E.Skins.HandleCheckBox then
			E.Skins:HandleCheckBox(frame)
		elseif objType == "Button" and E.Skins.HandleButton then
			E.Skins:HandleButton(frame)
		elseif objType == "EditBox" and E.Skins.HandleEditBox then
			E.Skins:HandleEditBox(frame)
		end
		return
	end
	if keepIcon then return end
	local WSkin = GetEUIWSkin()
	if WSkin then
		local objType = frame:GetObjectType()
		if objType == "CheckButton" then
			pcall(WSkin.Checkbox, frame)
		elseif objType == "Button" then
			pcall(WSkin.Button, frame)
		elseif objType == "EditBox" then
			pcall(WSkin.EditBox, frame)
		end
		return
	end
	local nduiB = GetNDuiBase()
	if not nduiB or frame.dfpoNduiSkinned then return end
	local objType = frame:GetObjectType()
	if objType == "CheckButton" then
		frame.dfpoNduiSkinned = true
		pcall(nduiB.ReskinCheck, frame)
	elseif objType == "Button" then
		frame.dfpoNduiSkinned = true
		pcall(nduiB.Reskin, frame)
	elseif objType == "EditBox" then
		frame.dfpoNduiSkinned = true
		pcall(nduiB.ReskinEditBox, frame)
	end
end
local hasAuctionator
local function HasAuctionator()
	if hasAuctionator then return true end
	hasAuctionator = Auctionator and Auctionator.API and Auctionator.API.v1
	return hasAuctionator
end
local checkedOrders = {}
local userCheckedOverride = {}
local function isOrderChecked(orderID)
	if userCheckedOverride[orderID] ~= nil then
		return userCheckedOverride[orderID]
	end
	return checkedOrders[orderID] ~= false
end
local function GetCharacterKey()
	local name, realm = UnitFullName("player")
	if type(name) ~= "string" or issecretvalue(name) then name = nil end
	if type(realm) ~= "string" or issecretvalue(realm) then realm = nil end
	if not name or name == "" then
		name = UnitName("player")
		if type(name) ~= "string" or issecretvalue(name) then name = nil end
	end
	if not realm or realm == "" then
		realm = GetRealmName()
		if type(realm) ~= "string" or issecretvalue(realm) then realm = nil end
	end
	return (realm or "") .. "-" .. (name or "")
end
local function IsOrderAutoConcentrationEnabled(professionID)
	if type(professionID) ~= "number" or issecretvalue(professionID) then return false end
	if professionID == 0 then return false end
	local db = DFCN_PatronOffersDB
	if not db or type(db.autoOrderConcentration) ~= "table" then return false end
	local chars = db.autoOrderConcentration[GetCharacterKey()]
	if type(chars) ~= "table" then return false end
	return chars[professionID] == true
end
local function SetOrderAutoConcentration(professionID, enabled)
	if type(professionID) ~= "number" or issecretvalue(professionID) then return end
	if professionID == 0 then return end
	if not DFCN_PatronOffersDB then return end
	local db = DFCN_PatronOffersDB
	if type(db.autoOrderConcentration) ~= "table" then db.autoOrderConcentration = {} end
	local key = GetCharacterKey()
	if type(db.autoOrderConcentration[key]) ~= "table" then db.autoOrderConcentration[key] = {} end
	db.autoOrderConcentration[key][professionID] = enabled and true or false
end
S.COST_COLUMN_WIDTH = COST_COLUMN_WIDTH
S.COST_COLUMN_XOFS = COST_COLUMN_XOFS
S.SKILLUP_RANK_ICONS = SKILLUP_RANK_ICONS
S.DIFFICULTY_COLOR_CODE = DIFFICULTY_COLOR_CODE
S.DUMMY_SORT = DUMMY_SORT
S.EXPIRY_COLOR_TIERS = EXPIRY_COLOR_TIERS
S.EnsureDatabaseDefaults = EnsureDatabaseDefaults
S.GetCharacterKey = GetCharacterKey
S.IsOrderAutoConcentrationEnabled = IsOrderAutoConcentrationEnabled
S.SetOrderAutoConcentration = SetOrderAutoConcentration
S.GameTooltip = GameTooltip
S.GetEUIWSkin = GetEUIWSkin
S.GetNDuiBase = GetNDuiBase
S.HasAuctionator = HasAuctionator
S.L = L
S.ORDER_COLUMN_WIDTH = ORDER_COLUMN_WIDTH
S.PATRON_COLUMN_WIDTH = PATRON_COLUMN_WIDTH
S.PATRON_COLUMN_XOFS = PATRON_COLUMN_XOFS
S.SLOT_QUALITY_FRAMES = SLOT_QUALITY_FRAMES
S.REWARD_COLUMN_WIDTH = REWARD_COLUMN_WIDTH
S.REWARD_COLUMN_XOFS = REWARD_COLUMN_XOFS
S.SilentPrint = SilentPrint
S.SkinFrame = SkinFrame
S.checkedOrders = checkedOrders
S.isOrderChecked = isOrderChecked
S.ui = ui
S.userCheckedOverride = userCheckedOverride