local _, Addon = ...
local Dominos = LibStub('AceAddon-3.0'):GetAddon('Dominos')
local LSM = LibStub('LibSharedMedia-3.0')
local ProgressBar = Dominos:CreateClass('Frame', Dominos.Frame)
local NATIVE_BORDER_ATLAS = 'UI-HUD-ExperienceBar-Frame'
local NATIVE_BACKGROUND_ATLAS = 'UI-HUD-ExperienceBar-Background'
local NATIVE_DIVIDER_ATLAS = 'ui-hud-experiencebar-divider'
local NATIVE_FONT = 'TextStatusBarText'
local DEFAULT_DIVIDER_WIDTH = 1
local PLAIN_TEXTURE = [[Interface\TargetingFrame\UI-StatusBar]]
local HAS_BORDER_ART = Dominos:IsGameType('forever')
local BORDER_OUTSET = 2
local TEXT_OFFSET_Y = 1
local TRANSPARENT_COLOR = CreateColor(0, 0, 0, 0)
local ABBREVIATE_NUMBERS_MIN = 100000
local DESATURATED_TINT_BOOST = 1.6

local function getStockFont()
	return _G[NATIVE_FONT]:GetFont()
end

local function brightenTint(r, g, b, a)
	local boost = math.min(DESATURATED_TINT_BOOST, 1 / math.max(r, g, b, 0.001))

	return r * boost, g * boost, b * boost, a
end

local function abbreviateLargeNumber(number)

	if math.abs(number) < ABBREVIATE_NUMBERS_MIN then
		return BreakUpLargeNumbers(number)
	end

	return AbbreviateNumbers(number)
end

local function snapToPixel(value, pixel)
	return Round(value / pixel) * pixel
end

local function getSegmentEdges(i, segW, divW, pixel)
	local gaps = (i - 1) * divW

	return snapToPixel((i - 1) * segW, pixel) + gaps, snapToPixel(i * segW, pixel) + gaps
end

local function atlasExists(atlas)
	return atlas and C_Texture.GetAtlasInfo(atlas)
end

local function createSegment(parent)
	local segment = CreateFrame('StatusBar', nil, parent)
	segment:SetMinMaxValues(0, 100)
	segment:SetValue(0)
	segment:EnableMouse(false)
	local bg = segment:CreateTexture(nil, 'BACKGROUND')
	bg:SetAllPoints(segment)
	segment.bg = bg
	local value = CreateFrame('StatusBar', nil, segment)
	value:SetMinMaxValues(0, 100)
	value:SetValue(0)
	value:EnableMouse(false)
	value:SetAllPoints(segment)
	segment.value = value

	return segment
end

function ProgressBar:GetDefaults()
	return {
		point = 'BOTTOM',
		width = 560,
		height = 12,
		numButtons = 20,
		padW = 2,
		padH = 2,
		display = { border = true },
		displayLayer = 'BACKGROUND',
		textFormat = 'valueMaxPercent',
		showLabel = true,
		showBonus = true,
		showText = true,
		abbreviateNumbers = false,
		showTooltip = true,
		lockMode = true
	}
end

function ProgressBar:New(id, modes)
	local loadedModes = {}

	for _, mode in ipairs(modes) do
		if Addon.dataProviders[mode] then
			loadedModes[#loadedModes + 1] = mode
		end
	end

	if #loadedModes == 0 then
		return
	end

	local bar = ProgressBar.proto.New(self, id)
	bar.modes = loadedModes
	bar.appliedMode = nil
	bar.provider = nil
	bar.lastAutoMode = nil
	bar.lastShowText = nil
	bar.displayConditions = nil
	bar.shownText = nil
	bar:Refresh()

	return bar
end

function ProgressBar:OnCreate()
	ProgressBar.proto.OnCreate(self)
	self.textOptions = {}
	self.segments = {}
	self.dividers = {}
	self.refreshTooltip = function() self:RefreshTooltip(); end
	local bg = self:CreateTexture(nil, 'BACKGROUND')
	bg:SetColorTexture(0, 0, 0, 1)
	bg:SetAllPoints(self)
	self.bg = bg
	local overlay = CreateFrame('Button', nil, self)
	overlay:SetAllPoints(self)
	overlay:RegisterForClicks('AnyUp')
	overlay:SetScript('OnClick', function() self:NextMode(); end)
	overlay:SetScript('OnEnter', function()
		self:UpdateTextShown(true)

		if self:ShowingTooltip() then
			self:ShowTooltip()
		end
	end)

	overlay:SetScript('OnLeave', function()
		self:UpdateTextShown(false)
		self:HideTooltip()
	end)

	overlay:SetScript('OnEvent', function(_, _, key)

		if key == 'LSHIFT' or key == 'RSHIFT' then
			self:RefreshTooltip()
		end
	end)

	overlay:SetFrameLevel(7)
	self.overlay = overlay
	local text = overlay:CreateFontString(nil, 'OVERLAY', NATIVE_FONT)
	text:SetDrawLayer('OVERLAY', 1)
	text:SetJustifyH('CENTER')
	text:SetJustifyV('MIDDLE')
	text:SetWordWrap(false)
	text:SetPoint('CENTER', 0, TEXT_OFFSET_Y)
	self.text = text
	local border = overlay:CreateTexture(nil, 'OVERLAY')
	local borderInfo = HAS_BORDER_ART and C_Texture.GetAtlasInfo(NATIVE_BORDER_ATLAS)

	if borderInfo then
		local capWidth = borderInfo.height
		local capHeight = math.floor((borderInfo.height - 1) / 2)
		border:SetAtlas(NATIVE_BORDER_ATLAS)
		border:SetTextureSliceMargins(capWidth, capHeight, capWidth, capHeight)
		border:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
		self.borderCapWidth = capWidth
	end

	self.border = border
end

function ProgressBar:OnLoadSettings()
	self:Layout()
	self:UpdateFont()
	self:UpdateClickThrough()
	self:UpdateTextShown()
end

function ProgressBar:OnSetScale()
	self:Layout()
end

function ProgressBar:CanClickThrough()
	return true
end

function ProgressBar:UpdateClickThrough()
	local overlay = self.overlay
	local clickThrough = self:GetClickThrough()
	overlay:EnableMouse(not clickThrough)

	if clickThrough and self:ShowingTextOnMouseover() then
		overlay:SetMouseMotionEnabled(true)
	end
end

function ProgressBar:OnMediaRegistered(mediaType, key)

	if mediaType == LSM.MediaType.STATUSBAR and key == self.sets.texture then
		self:UpdateTextures()
	elseif mediaType == LSM.MediaType.FONT and key == self.sets.font then
		self:UpdateFont()
	end
end

function ProgressBar:Refresh()

	if self:UsesAutoHide() and self:GetDisplayConditions() ~= self.displayConditions then
		self:UpdateDisplayConditions()
	end

	if not self:IsModeLocked() then
		local autoMode = self:GetAutoMode()

		if autoMode ~= self.lastAutoMode then
			self.lastAutoMode = autoMode
			Addon.Config:SetBarMode(self.id, autoMode)
		end
	end

	self:ApplyMode()
end

function ProgressBar:ApplyMode()
	local mode = self:GetMode()

	if mode ~= self.appliedMode then
		self.appliedMode = mode
		self.provider = Addon.dataProviders[mode]
		self:InvalidateShownValues()
		self:UpdateTextures()
	end

	self:UpdateDisplay()
end

function ProgressBar:SetMode(mode)
	Addon.Config:SetBarMode(self.id, mode)
	self:ApplyMode()
end

function ProgressBar:GetMode()
	local saved = Addon.Config:GetBarMode(self.id)

	if tIndexOf(self.modes, saved) and Addon.dataProviders[saved]:IsAvailable() then
		return saved
	end

	return self.modes[1]
end

function ProgressBar:GetAutoMode()
	local modes = self.modes

	for i = #modes, 2, -1 do
		if Addon.dataProviders[modes[i]]:IsActive() then
			return modes[i]
		end
	end

	return modes[1]
end

function ProgressBar:HasActiveMode()

	if not self.modes then
		return false
	end

	for _, mode in ipairs(self.modes) do
		if Addon.dataProviders[mode]:IsActive() then
			return true
		end
	end

	return false
end

function ProgressBar:NextMode()
	local modes = self.modes
	local current = tIndexOf(modes, self:GetMode())
	local skipInactive = Addon.Config:SkipInactiveModes()

	for offset = 1, #modes - 1 do
		local mode = modes[Wrap(current + offset, #modes)]
		local provider = Addon.dataProviders[mode]

		if provider:IsAvailable() and (not skipInactive or provider:IsActive()) then
			self:SetMode(mode)

			return
		end
	end
end

function ProgressBar:IsModeLocked()
	return self.sets.lockMode or not self:HasMultipleModes()
end

function ProgressBar:HasMultipleModes()
	return #self.modes > 1
end

function ProgressBar:SetAutoSwitchModes(enable)
	self.sets.lockMode = not enable
	self.lastAutoMode = nil
	self:Refresh()
end

function ProgressBar:SwitchesModesAutomatically()
	return not self:IsModeLocked()
end

function ProgressBar:GetDisplayConditions()

	if self:UsesAutoHide() and not self:HasActiveMode() then
		return 'hide'
	end
end

function ProgressBar:UpdateDisplayConditions()
	ProgressBar.proto.UpdateDisplayConditions(self)
	self.displayConditions = self:GetDisplayConditions()
end

function ProgressBar:SetAutoHide(hide)
	self.sets.autoHide = hide and true or false
	self:UpdateDisplayConditions()
end

function ProgressBar:UsesAutoHide()
	return self.sets.autoHide or false
end

function ProgressBar:UpdateDisplay()
	local value, max, bonus = self.provider:GetValues()
	value = tonumber(value) or 0
	max = tonumber(max) or 0
	bonus = tonumber(bonus) or 0
	self:UpdateText(value, max, bonus)

	if self.nativeAtlas and self.provider:GetNativeTextures() ~= self.nativeAtlas then
		self:UpdateTextures()
	else
		self:UpdateColors()
	end

	if value ~= self.shownValue or max ~= self.shownMax or bonus ~= self.shownBonus then
		self.shownValue = value
		self.shownMax = max
		self.shownBonus = bonus
		self:UpdateFill(value, max, bonus)
		self:RefreshTooltip()
	end
end

function ProgressBar:UpdateFill(value, max, bonus)
	value = math.min(value, max)
	bonus = bonus > 0 and math.min(value + bonus, max) or bonus
	local segments = self.segments
	local count = self:GetSegmentCount()
	local scale = max > 0 and (100 * count / max) or 0

	for i = 1, count do
		local start = (i - 1) * 100
		segments[i].value:SetValue(Round(Clamp(value * scale - start, 0, 100)))
		segments[i]:SetValue(Round(Clamp(bonus * scale - start, 0, 100)))
	end
end

function ProgressBar:InvalidateShownValues()
	self.shownValue = nil
	self.shownMax = nil
	self.shownBonus = nil
end

function ProgressBar:GetTooltipAnchor()
	local _, y = self:GetCenter()

	if y and y * self:GetEffectiveScale() > UIParent:GetHeight() * UIParent:GetEffectiveScale() / 2 then
		return 'ANCHOR_BOTTOM'
	end

	return 'ANCHOR_TOP'
end

function ProgressBar:GetTooltipNumberFormatter()

	if IsShiftKeyDown() then
		return BreakUpLargeNumbers
	end

	return self:GetNumberFormatter()
end

function ProgressBar:ShowTooltip()
	GameTooltip:SetOwner(self.overlay, self:GetTooltipAnchor())
	local waitingForData = self.provider:SetupTooltip(GameTooltip, self.refreshTooltip, self:GetTooltipNumberFormatter())
	GameTooltip:Show()
	self.overlay.UpdateTooltip = waitingForData and self.refreshTooltip or nil
	self.overlay:RegisterEvent('MODIFIER_STATE_CHANGED')
end

function ProgressBar:RefreshTooltip()

	if GameTooltip:IsOwned(self.overlay) then
		GameTooltip:Hide()
		self:ShowTooltip()
	end
end

function ProgressBar:HideTooltip()
	self.overlay:UnregisterEvent('MODIFIER_STATE_CHANGED')
	self.overlay.UpdateTooltip = nil

	if GameTooltip:IsOwned(self.overlay) then
		GameTooltip:Hide()
	end
end

function ProgressBar:SetShowTooltip(enable)
	self.sets.showTooltip = enable and true or false

	if not enable then
		self:HideTooltip()
	end
end

function ProgressBar:ShowingTooltip()
	return self.sets.showTooltip
end

function ProgressBar:Layout()
	local width, height = self:GetDesiredWidth(), self:GetDesiredHeight()
	local padW, padH = self:GetPadding()
	local segCount = self:GetSegmentCount()
	local segW, divW, pixel = self:GetSegmentMetrics()

	for i = 1, segCount do
		local segment = self.segments[i]

		if not segment then
			segment = createSegment(self)
			self.segments[i] = segment
		end

		local left, right = getSegmentEdges(i, segW, divW, pixel)
		segment:SetSize(right - left, height)
		segment:SetPoint('LEFT', left + padW, 0)
		segment:Show()
	end

	for i = segCount + 1, #self.segments do
		self.segments[i]:Hide()
	end

	self.text:SetWidth(width)
	self:UpdateBorder()
	self:TrySetSize(width + padW * 2, height + padH * 2)
end

function ProgressBar:SetDesiredWidth(width)
	self.sets.width = width
	self:Layout()
end

function ProgressBar:GetDesiredWidth()
	return self.sets.width
end

function ProgressBar:SetDesiredHeight(height)
	self.sets.height = height
	self:Layout()
end

function ProgressBar:GetDesiredHeight()
	return self.sets.height
end

function ProgressBar:SetSegmentCount(count)
	self.sets.numButtons = count
	self:Layout()
	self:UpdateTextures()
	self:InvalidateShownValues()
	self:UpdateDisplay()
end

function ProgressBar:GetSegmentCount()
	return math.max(1, self.sets.numButtons)
end

function ProgressBar:GetSegmentMetrics()
	local pixel = Dominos:PixelsToUI(self, 1)
	local count = self:GetSegmentCount()
	local spacing = self:GetDividerWidth()
	local divW = 0

	if spacing > 0 then
		divW = math.max(snapToPixel(spacing, pixel), pixel)
	end

	local segW = (self:GetDesiredWidth() - (count - 1) * divW) / count

	return segW, divW, pixel
end

function ProgressBar:SetDividerWidth(width)
	self.sets.spacing = tonumber(width) or 0
	self:Layout()
end

function ProgressBar:GetDividerWidth()
	return math.max(self.sets.spacing or DEFAULT_DIVIDER_WIDTH, 0)
end

function ProgressBar:HasBorderArt()
	return self.borderCapWidth ~= nil
end

function ProgressBar:UpdateBorder()
	local border = self.border
	local capWidth = self.borderCapWidth
	local showBorder = capWidth ~= nil and self:ShowingBorder()
	self:UpdateDividers(showBorder)

	if not showBorder then
		border:Hide()

		return
	end

	local edge = BORDER_OUTSET

	if self:GetWidth() * self:GetEffectiveScale() >= UIParent:GetWidth() * UIParent:GetEffectiveScale() then
		edge = capWidth + BORDER_OUTSET
	end

	border:ClearAllPoints()
	border:SetPoint('TOPLEFT', -edge, BORDER_OUTSET)
	border:SetPoint('BOTTOMRIGHT', edge, -BORDER_OUTSET)
	border:Show()
end

function ProgressBar:UpdateDividers(showBorder)
	local dividers = self.dividers
	local divCount = 0

	if showBorder and self:GetDividerWidth() > 0 and atlasExists(NATIVE_DIVIDER_ATLAS) then
		local height = self:GetDesiredHeight()
		local padW = self:GetPadding()
		local segW, divW, pixel = self:GetSegmentMetrics()
		divCount = self:GetSegmentCount() - 1

		for i = 1, divCount do
			local divider = dividers[i]

			if not divider then
				divider = self:CreateTexture(nil, 'ARTWORK')
				divider:SetAtlas(NATIVE_DIVIDER_ATLAS)
				dividers[i] = divider
			end

			local _, right = getSegmentEdges(i, segW, divW, pixel)
			divider:SetSize(divW, height)
			divider:SetPoint('LEFT', right + padW, 0)
			divider:Show()
		end
	end

	for i = divCount + 1, #dividers do
		dividers[i]:Hide()
	end
end

function ProgressBar:SetShowBorder(enable)
	self.sets.display.border = enable and true or false
	self:UpdateBorder()
end

function ProgressBar:ShowingBorder()
	return self.sets.display.border
end

function ProgressBar:GetNativeAtlases()
	local provider = self.provider

	if self:HasTexture() or not provider.GetNativeTextures then
		return
	end

	local valueAtlas, bonusAtlas = provider:GetNativeTextures()
	bonusAtlas = bonusAtlas or valueAtlas

	if atlasExists(valueAtlas) and atlasExists(bonusAtlas) and atlasExists(NATIVE_BACKGROUND_ATLAS) then
		return valueAtlas, bonusAtlas
	end
end

function ProgressBar:UpdateTextures()
	local valueAtlas, bonusAtlas = self:GetNativeAtlases()
	self.nativeAtlas = valueAtlas
	local provider = self.provider
	self.tintsFill = not valueAtlas or provider:IsRecolored() or provider.tintsStockArt
	self:InvalidateShownColors()

	if valueAtlas then
		local desaturate = self.tintsFill

		for _, segment in ipairs(self.segments) do
			segment.value:SetStatusBarTexture(valueAtlas)
			segment.value:GetStatusBarTexture():SetDesaturated(desaturate)
			segment.value:SetStatusBarColor(1, 1, 1, 1)
			segment:SetStatusBarTexture(bonusAtlas)
			segment:GetStatusBarTexture():SetDesaturated(desaturate)
			segment:SetStatusBarColor(1, 1, 1, 1)
			segment.bg:SetAtlas(NATIVE_BACKGROUND_ATLAS)
			segment.bg:SetVertexColor(1, 1, 1, 1)
		end
	else
		local texture = self:HasTexture() and LSM:Fetch('statusbar', self:GetTextureID()) or PLAIN_TEXTURE

		for _, segment in ipairs(self.segments) do
			segment.value:SetStatusBarTexture(texture)
			segment.value:GetStatusBarTexture():SetDesaturated(false)
			segment:SetStatusBarTexture(texture)
			segment:GetStatusBarTexture():SetDesaturated(false)
			segment.bg:SetTexture(texture)
		end
	end

	self:UpdateColors()

	if self.shownValue then
		self:UpdateFill(self.shownValue, self.shownMax, self.shownBonus)
	end
end

function ProgressBar:UpdateColors()

	if not self.tintsFill then
		return
	end

	local provider = self.provider
	local valueColor = provider:GetColor()
	local bonusColor = provider.GetBonusColor and provider:GetBonusColor() or TRANSPARENT_COLOR

	if valueColor == self.shownColor and bonusColor == self.shownBonusColor then
		return
	end

	self.shownColor = valueColor
	self.shownBonusColor = bonusColor
	local r, g, b, a = valueColor:GetRGBA()
	local br, bg, bb, ba = bonusColor:GetRGBA()
	local tintsBackground = not self.nativeAtlas
	local vr, vg, vb, va = r, g, b, a

	if self.nativeAtlas then
		vr, vg, vb, va = brightenTint(r, g, b, a)
		br, bg, bb, ba = brightenTint(br, bg, bb, ba)
	end

	for _, segment in ipairs(self.segments) do
		segment.value:SetStatusBarColor(vr, vg, vb, va)
		segment:SetStatusBarColor(br, bg, bb, ba)

		if tintsBackground then
			segment.bg:SetVertexColor(r / 2, g / 2, b / 2, a / 2)
		end
	end
end

function ProgressBar:InvalidateShownColors()
	self.shownColor = nil
	self.shownBonusColor = nil
end

function ProgressBar:SetTextureID(textureID)
	self.sets.texture = textureID or nil
	self:UpdateTextures()
end

function ProgressBar:GetTextureID()
	return self.sets.texture
end

function ProgressBar:HasTexture()
	return self.sets.texture ~= nil and LSM:IsValid('statusbar', self.sets.texture)
end

local function refreshText(bar)
	bar:UpdateClickThrough()
	bar:UpdateTextShown()
	bar:UpdateDisplay()
end

function ProgressBar:UpdateText(value, max, bonus)
	local text

	if self:ShowingText() then
		local options = self.textOptions
		options.formatNumber = self:GetNumberFormatter()
		options.showLabel = self:ShowingLabel()
		options.showBonus = self:ShowingBonus()
		text = self.provider:GetText(self:GetTextFormat(), options, value, max, bonus)
	end

	if text ~= self.shownText then
		self.shownText = text
		self.text:SetText(text)
	end
end

function ProgressBar:UpdateTextShown(hovered)

	if hovered == nil then
		hovered = self.overlay:IsMouseOver()
	end

	self.text:SetShown(self:ShowingText() and (hovered or not self:ShowingTextOnMouseover()))
end

function ProgressBar:SetTextFormat(textFormat)
	self.sets.textFormat = textFormat
	self:UpdateDisplay()
end

function ProgressBar:GetTextFormat()
	return self.sets.textFormat
end

function ProgressBar:SetShowLabel(enable)
	self.sets.showLabel = enable and true or false
	self:UpdateDisplay()
end

function ProgressBar:ShowingLabel()
	return self.sets.showLabel
end

function ProgressBar:SetShowBonus(enable)
	self.sets.showBonus = enable and true or false
	self:UpdateDisplay()
end

function ProgressBar:ShowingBonus()
	return self.sets.showBonus
end

function ProgressBar:SetShowText(enable)

	if enable then
		self.sets.showText = self.lastShowText or true
	else
		if self:ShowingText() then
			self.lastShowText = self.sets.showText
		end

		self.sets.showText = false
	end

	refreshText(self)
end

function ProgressBar:ShowingText()
	return self.sets.showText ~= false
end

function ProgressBar:ShowingTextOnMouseover()
	return self.sets.showText == 'mouseover'
end

function ProgressBar:SetTextVisibility(visibility)
	local showText = visibility == 'mouseover' and 'mouseover' or true

	if self:ShowingText() then
		self.sets.showText = showText
		refreshText(self)
	else
		self.lastShowText = showText
	end
end

function ProgressBar:GetTextVisibility()
	local showText = self.sets.showText

	if showText == false then
		showText = self.lastShowText
	end

	return showText == 'mouseover' and 'mouseover' or 'always'
end

function ProgressBar:SetAbbreviateNumbers(enable)
	self.sets.abbreviateNumbers = enable and true or false
	self:UpdateDisplay()
end

function ProgressBar:AbbreviatesNumbers()
	return self.sets.abbreviateNumbers
end

function ProgressBar:GetNumberFormatter()
	return self:AbbreviatesNumbers() and abbreviateLargeNumber or BreakUpLargeNumbers
end

function ProgressBar:UpdateFont()
	local stockPath = getStockFont()
	local fontID = self:GetFontID()
	local fontPath = fontID and LSM:Fetch('font', fontID) or stockPath
	local size, outline = self:GetFontSize(), self:GetFontOutline()
	local ok, loaded = pcall(self.text.SetFont, self.text, fontPath, size, outline)

	if not ok or loaded == false then
		self.text:SetFont(stockPath, size, outline)
	end
end

function ProgressBar:SetFontID(fontID)
	self.sets.font = fontID or nil
	self:UpdateFont()
end

function ProgressBar:GetFontID()
	local fontID = self.sets.font

	if fontID and LSM:IsValid('font', fontID) then
		return fontID
	end
end

function ProgressBar:SetFontSize(size)
	self.sets.fontSize = size
	self:UpdateFont()
end

function ProgressBar:GetFontSize()

	if self.sets.fontSize then
		return self.sets.fontSize
	end

	local _, size = getStockFont()

	return Round(size)
end

function ProgressBar:SetFontOutline(outline)
	self.sets.fontOutline = outline
	self:UpdateFont()
end

function ProgressBar:GetFontOutline()
	local outline = self.sets.fontOutline

	if outline then
		return outline
	end

	local _, _, flags = getStockFont()
	flags = flags or ''

	if flags:find('THICKOUTLINE', 1, true) then
		return 'THICKOUTLINE'
	elseif flags:find('OUTLINE', 1, true) then
		return 'OUTLINE'
	end

	return ''
end

Addon.ProgressBar = ProgressBar
