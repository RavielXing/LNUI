
local MOD_NAME = ...;

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local tt = _G[MOD_NAME];
local ttBars = {};

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, ttBars, MOD_NAME .. " - Bars Module");

local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;

local TT_GTT_BARS_MARGIN_X = 11 + LibFroznFunctions.hasWoWFlavor.barMarginAdjustment;
local TT_GTT_BARS_MARGIN_Y = 11 + LibFroznFunctions.hasWoWFlavor.barMarginAdjustment;
local TT_GTT_BARS_SPACING = 7;
local TT_GTT_BARS_TEXT_OFFSET_X = 8;
local TT_GTT_BARS_FADING_TIME = 0.5;

local TT_COLOR = {
	text = {
		default = HIGHLIGHT_FONT_COLOR
	}
};

function ttBars:OnConfigLoaded(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)

	TT_CacheForFrames = _TT_CacheForFrames;
	configDb = _configDb;
	cfg = _cfg;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end

function ttBars:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)

	if (not LibFroznFunctions:FontExists(cfg.barFontFace)) then
		cfg.barFontFace = nil;
		configDb:RegisterDefaults(configDb.defaults);

		tt:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {error:在选项菜单 {highlight:信息条}中未设置有效的字体，已切换为默认字体。}");
	end

	if (not LibFroznFunctions:TextureExists(cfg.barTexture)) then
		cfg.barTexture = nil;
		configDb:RegisterDefaults(configDb.defaults);

		tt:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {error:在选项菜单 {highlight:信息条}中未设置有效的进度条材质，已切换为默认材质。}");
	end

	local statusBarTexture = GameTooltipStatusBar:GetStatusBarTexture();

	if (not statusBarTexture) then
		GameTooltipStatusBar:SetStatusBarTexture(cfg.barTexture);
		statusBarTexture = GameTooltipStatusBar:GetStatusBarTexture();
	else
		statusBarTexture:SetTexture(cfg.barTexture);
	end

	statusBarTexture:SetHorizTile(false);
	statusBarTexture:SetVertTile(false);
	GameTooltipStatusBar:SetHeight(cfg.barHeight);

	for _, barsPool in pairs(self.barPools) do
		for bar, _ in barsPool:EnumerateActive() do
			bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
		end
	end

	local tipsProcessed = {};

	for _, barsPool in pairs(self.barPools) do
		for bar, _ in barsPool:EnumerateActive() do
			local tip = bar:GetParent();

			if (not tipsProcessed[tip]) then

				if (cfg.enableBars) and (cfg.castBar) then
					self:RegisterUnitEvents(tip);
				else
					self:UnregisterUnitEvents(tip);
				end

				self:UpdateUnitTipsBars(tip);

				tipsProcessed[tip] = true;
			end
		end
	end
end

function ttBars:OnTipSetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams, tipContent)

	if (tip:IsForbidden()) or (not tip:IsShown()) then
		self:UnregisterUnitEvents(tip);
	end

	self:RegisterUnitEvents(tip);
end

function ttBars:OnUnitTipPreStyle(TT_CacheForFrames, tip, currentDisplayParams, first)

	local frameParams = TT_CacheForFrames[tip];

	if (not frameParams) then
		return;
	end

	local currentDisplayParams = frameParams.currentDisplayParams;

	local unitRecord = currentDisplayParams.unitRecord;

	if (cfg.hideDefaultBar) and (first) and (not ((unitRecord == LFF_UNIT_RECORD.SecretValue) and (cfg.healthBar))) then
		GameTooltipStatusBar:Hide();
	end

	self:SetupUnitTipsBars(tip);
end

local function setExtraPaddingRightForMinimumWidth(self, TT_CacheForFrames, tip, currentDisplayParams, first)
	if (not cfg.barEnableTipMinimumWidth) then
		currentDisplayParams.extraPaddingRightForMinimumWidth = nil;
		return;
	end

	local breakFor = false;

	for _, barsPool in pairs(self.barPools) do
		for bar, _ in barsPool:EnumerateActive() do
			if (bar:GetParent() == tip) and (bar:IsShown()) then
				local barWidth = bar:GetWidth();

				if (not LibFroznFunctions:IsSecretValue(barWidth)) and (barWidth > 0) then
					local newExtraPaddingRightForMinimumWidth = cfg.barTipMinimumWidth - barWidth + (currentDisplayParams.extraPaddingRightForMinimumWidth or 0);

					if (newExtraPaddingRightForMinimumWidth <= 0) then
						newExtraPaddingRightForMinimumWidth = nil;
					end

					local tipEffectiveScale = tip:GetEffectiveScale();

					if (not newExtraPaddingRightForMinimumWidth) or (not currentDisplayParams.extraPaddingRightForMinimumWidth) or (math.abs((newExtraPaddingRightForMinimumWidth - currentDisplayParams.extraPaddingRightForMinimumWidth) * tipEffectiveScale) > 0.5) then
						currentDisplayParams.extraPaddingRightForMinimumWidth = newExtraPaddingRightForMinimumWidth;
					end
				end

				breakFor = true;
				break;
			end
		end

		if (breakFor) then
			break;
		end
	end
end

function ttBars:OnUnitTipResize(TT_CacheForFrames, tip, currentDisplayParams, first)

	setExtraPaddingRightForMinimumWidth(self, TT_CacheForFrames, tip, currentDisplayParams, first);
end

function ttBars:OnTipResized(TT_CacheForFrames, tip, currentDisplayParams, first)

	setExtraPaddingRightForMinimumWidth(self, TT_CacheForFrames, tip, currentDisplayParams, first);
end

function ttBars:OnTipResetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams)

	if (tip:IsForbidden()) or (not tip:IsShown()) then
		self:UnregisterUnitEvents(tip);
	end

	self:HideUnitTipsBars(tip);
end

function ttBars:SetupUnitTipsBars(tip)

	self:HideUnitTipsBars(tip);

	if (not cfg.enableBars) then
		return;
	end

	local frameParams = TT_CacheForFrames[tip];

	if (not frameParams) then
		return;
	end

	local currentDisplayParams = frameParams.currentDisplayParams;

	local unitRecord = currentDisplayParams.unitRecord;

	if (not unitRecord) then
		return;
	end

	currentDisplayParams.extraPaddingBottomForBars = 0;

	local offsetY = TT_GTT_BARS_MARGIN_Y;

	if (cfg.castBar) then
		offsetY = self:DisplayUnitTipsBar(self.barPools.castBarsPool, frameParams, tip, unitRecord, offsetY);
	end

	if (cfg.manaBar) or (cfg.powerBar) then
		offsetY = self:DisplayUnitTipsBar(self.barPools.powerBarsPool, frameParams, tip, unitRecord, offsetY);
	end

	if (cfg.healthBar) then
		offsetY = self:DisplayUnitTipsBar(self.barPools.healthBarsPool, frameParams, tip, unitRecord, offsetY);
	end
end

function ttBars:DisplayUnitTipsBar(barsPool, frameParams, tip, unitRecord, offsetY)

	local bar = barsPool:Acquire();

	bar:SetParent(tip);
	bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

	local newOffsetY = offsetY;

	if (bar:GetVisibility(tip, unitRecord)) then

		bar:ClearAllPoints();

		bar:SetPoint("BOTTOMLEFT", tip, TT_ExtendedConfig.tipPaddingForGameTooltip.left + TT_GTT_BARS_MARGIN_X, TT_ExtendedConfig.tipPaddingForGameTooltip.bottom + offsetY);
		bar:SetPoint("BOTTOMRIGHT", tip, -TT_ExtendedConfig.tipPaddingForGameTooltip.right + -TT_GTT_BARS_MARGIN_X, TT_ExtendedConfig.tipPaddingForGameTooltip.bottom + offsetY);

		newOffsetY = newOffsetY + cfg.barHeight + TT_GTT_BARS_SPACING;

		frameParams.currentDisplayParams.extraPaddingBottomForBars = frameParams.currentDisplayParams.extraPaddingBottomForBars + cfg.barHeight + TT_GTT_BARS_SPACING;

		bar:UpdateValue(tip, unitRecord);

		bar:Show();
	end

	return newOffsetY;
end

local function barInitFunc(bar, tblMixin)

	bar.bg = bar:CreateTexture(nil, "BACKGROUND");
	bar.bg:SetColorTexture(0.3, 0.3, 0.3, 0.6);
	bar.bg:SetAllPoints();

	bar.text = bar:CreateFontString(nil, "ARTWORK");
	bar.text:SetTextColor(TT_COLOR.text.default:GetRGBA());
	bar.text:SetPoint("TOPLEFT", TT_GTT_BARS_TEXT_OFFSET_X, 0);
	bar.text:SetPoint("BOTTOMRIGHT", -TT_GTT_BARS_TEXT_OFFSET_X, 0);
	bar.text:SetWordWrap(false);

	function bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)

		local statusBarTexture = self:GetStatusBarTexture();

		if (not statusBarTexture) then
			self:SetStatusBarTexture(cfg.barTexture);
			statusBarTexture = self:GetStatusBarTexture();
		else
			statusBarTexture:SetTexture(cfg.barTexture);
		end

		statusBarTexture:SetHorizTile(false);
		statusBarTexture:SetVertTile(false);
		self:SetHeight(cfg.barHeight);

		self.text:SetFont(STANDARD_TEXT_FONT, cfg.barFontSize, cfg.barFontFlags);  -- lnui
	end

	bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

	Mixin(bar, tblMixin);
end

local function barUpdateValueFunc(bar)
	local tip = bar:GetParent();

	local frameParams = TT_CacheForFrames[tip];

	if (not frameParams) then
		return;
	end

	local currentDisplayParams = frameParams.currentDisplayParams;

	local unitRecord = currentDisplayParams.unitRecord;

	if (not unitRecord) then
		return;
	end

	local frameForUnitEvents = ttBars:GetFrameForUnitEvents(tip);

	if (not frameForUnitEvents) or (not frameForUnitEvents:IsActiveSpellCast()) then
		return;
	end

	if (bar:GetVisibility(tip, unitRecord)) then
		bar:UpdateValue(tip, unitRecord);
	else
		ttBars:UpdateUnitTipsBars(tip);
	end
end

ttBars.barPools = {
	healthBarsPool = CreateFramePool("StatusBar", nil, nil, nil, false, function(bar)
		barInitFunc(bar, ttBars.HealthBarMixin);
	end),

	powerBarsPool = CreateFramePool("StatusBar", nil, nil, nil, false, function(bar)
		barInitFunc(bar, ttBars.PowerBarMixin);
	end),

	castBarsPool = CreateFramePool("StatusBar", nil, nil, nil, false, function(bar)
		barInitFunc(bar, ttBars.CastBarMixin);

		bar.spark = bar:CreateTexture(nil, "ARTWORK");
		bar.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark");
		bar.spark:SetBlendMode("ADD");
		bar.spark:SetWidth(16);

		local oldBarOnApplyConfig = bar.OnApplyConfig;

		function bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
			oldBarOnApplyConfig(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

			self.spark:SetVertexColor(unpack(cfg.castBarSparkColor));
			self.spark:SetHeight(cfg.barHeight * 2);
		end

		bar:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

		bar:HookScript("OnUpdate", barUpdateValueFunc);
	end)
};

function ttBars:GetFrameForUnitEvents(tip)
	for frameForUnitEvents, _ in self.unitEventsPool:EnumerateActive() do
		local _tip = frameForUnitEvents:GetParent();

		if (_tip == tip) then
			return frameForUnitEvents;
		end
	end
end

function ttBars:IsActiveSpellCast(unitCastingSpell)
	return ((unitCastingSpell) and ((unitCastingSpell.isCasting) or (unitCastingSpell.isChanneling) or (unitCastingSpell.isCharging)) and
		((unitCastingSpell.spellIDIsSecretValue) and (unitCastingSpell.durationIfSpellIDIsSecretValue) or
		(unitCastingSpell.spellID) and (unitCastingSpell.startTime) and (unitCastingSpell.endTime)));
end

function ttBars:UpdateUnitTipsBars(tip)

	self:SetupUnitTipsBars(tip);

	tt:SetPaddingToTip(tip);
end

function ttBars:HideUnitTipsBars(tip)
	for _, barsPool in pairs(self.barPools) do
		for bar, _ in barsPool:EnumerateActive() do
			if (bar:GetParent() == tip) then
				barsPool:Release(bar);
			end
		end
	end
end

local TT_ConfigUnitEvents = {
	UNIT_SPELLCAST_START = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_CHANNEL_START = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_EMPOWER_START = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_DELAYED = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_CHANNEL_UPDATE = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_EMPOWER_UPDATE = {
		startCast = true,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_INTERRUPTIBLE = {
		startCast = nil,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_NOT_INTERRUPTIBLE = {
		startCast = nil,
		interruptedOrFailed = nil,
		fadeOutEnabled = nil,
		fadeOutGenericStopEvent = nil,
		fadeOutCastSuccess = nil
	},
	UNIT_SPELLCAST_INTERRUPTED = {
		startCast = nil,
		interruptedOrFailed = true,
		fadeOutEnabled = true,
		fadeOutGenericStopEvent = false,
		fadeOutCastSuccess = false
	},
	UNIT_SPELLCAST_FAILED = {
		startCast = nil,
		interruptedOrFailed = true,
		fadeOutEnabled = true,
		fadeOutGenericStopEvent = false,
		fadeOutCastSuccess = false
	},
	UNIT_SPELLCAST_STOP = {
		startCast = nil,
		interruptedOrFailed = nil,
		fadeOutEnabled = true,
		fadeOutGenericStopEvent = true,
		fadeOutCastSuccess = true
	},
	UNIT_SPELLCAST_CHANNEL_STOP = {
		startCast = nil,
		interruptedOrFailed = nil,
		fadeOutEnabled = true,
		fadeOutGenericStopEvent = true,
		fadeOutCastSuccess = true
	},
	UNIT_SPELLCAST_EMPOWER_STOP = {
		startCast = nil,
		interruptedOrFailed = nil,
		fadeOutEnabled = true,
		fadeOutGenericStopEvent = true,
		fadeOutCastSuccess = true
	}
};

ttBars.unitEventsPool = CreateFramePool("Frame", nil, nil, nil, false, function(frameForUnitEvents)

	function frameForUnitEvents:SetActiveSpellCast(unitCastingSpell)
		self.unitCastingSpell = unitCastingSpell;
	end

	function frameForUnitEvents:IsActiveSpellCast()
		return ttBars:IsActiveSpellCast(self.unitCastingSpell);
	end

	function frameForUnitEvents:IsFadingOut(unitEventConfig)
		return (unitEventConfig.fadeOutEnabled) and (self.castBarFadeOutEnabled) and ((unitEventConfig.fadeOutGenericStopEvent == self.castBarFadeOutGenericStopEvent) or (unitEventConfig.fadeOutGenericStopEvent == true) and (self.castBarFadeOutGenericStopEvent == false));
	end

	function frameForUnitEvents:TryEnablingFadingOut(unitEventConfig, spellID)

		if (self:IsFadingOut(unitEventConfig)) then
			return;
		end

		if (unitEventConfig.fadeOutEnabled) and
				((not self:IsActiveSpellCast()) or
				((not self.unitCastingSpell.spellIDIsSecretValue) and (not LibFroznFunctions:IsSecretValue(spellID)) and (self.unitCastingSpell.spellID ~= spellID)) or
				(unitEventConfig.interruptedOrFailed and self.unitCastingSpell.isChanneling)) then

			return;
		end

		self.castBarFadeOutEnabled = unitEventConfig.fadeOutEnabled;
		self.castBarFadeOutTimestamp = (unitEventConfig.fadeOutEnabled and GetTime() or nil);
		self.castBarFadeOutGenericStopEvent = unitEventConfig.fadeOutGenericStopEvent;
		self.castBarFadeOutCastSuccess = unitEventConfig.fadeOutCastSuccess;
	end

	function frameForUnitEvents:DisableFadingOut()

		self:ResetCastBarData();
	end

	function frameForUnitEvents:ResetCastBarData()
		self.unitCastingSpell = nil;

		self.castBarFadeOutEnabled = nil;
		self.castBarFadeOutTimestamp = nil;
		self.castBarFadeOutGenericStopCast = nil;
		self.castBarFadeOutCastSuccess = nil;
	end

	frameForUnitEvents:SetScript("OnEvent", function(self, event, ...)

		local unitEventConfig = TT_ConfigUnitEvents[event];

		if (not unitEventConfig) then
			return;
		end

		local tip = self:GetParent();
		local frameParams = TT_CacheForFrames[tip];

		if (not frameParams) then
			return;
		end

		local currentDisplayParams = frameParams.currentDisplayParams;

		local unitRecord = currentDisplayParams.unitRecord;

		if (not unitRecord) then
			return;
		end

		local unitID, _, spellID = ...;
		local unitGUID = UnitGUID(unitID);

		if (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and (not LibFroznFunctions:IsSecretValue(unitGUID)) and (unitGUID ~= unitRecord.guid) then
			return;
		end

		if (unitEventConfig.startCast) then
			self:ResetCastBarData();
		end

		self:TryEnablingFadingOut(unitEventConfig, spellID);

		ttBars:UpdateUnitTipsBars(tip);
	end);
end);

function ttBars:RegisterUnitEvents(tip)

	if (not cfg.enableBars) or (not cfg.castBar) then
		return;
	end

	local frameParams = TT_CacheForFrames[tip];

	if (not frameParams) then
		return;
	end

	local currentDisplayParams = frameParams.currentDisplayParams;

	local unitRecord = currentDisplayParams.unitRecord;

	if (not unitRecord) then
		return;
	end

	local frameForUnitEvents = self:GetFrameForUnitEvents(tip);

	if (not frameForUnitEvents) then
		frameForUnitEvents = self.unitEventsPool:Acquire();

		frameForUnitEvents:SetParent(tip);
	end

	if (not frameForUnitEvents.unitEventsHooked) and (unitRecord ~= LFF_UNIT_RECORD.SecretValue) then
		for unitEvent, unitEventConfig in pairs(TT_ConfigUnitEvents) do
			LibFroznFunctions:RegisterUnitEventIfExists(frameForUnitEvents, unitEvent, unitRecord.id);
		end

		frameForUnitEvents.unitEventsHooked = true;
	end
end

function ttBars:UnregisterUnitEvents(tip)

	local frameForUnitEvents = self:GetFrameForUnitEvents(tip);

	if (not frameForUnitEvents) then
		return;
	end

	if (frameForUnitEvents.unitEventsHooked) then
		for unitEvent, unitEventConfig in pairs(TT_ConfigUnitEvents) do
			LibFroznFunctions:UnregisterEventIfExists(frameForUnitEvents, unitEvent);
		end
	end

	frameForUnitEvents.unitEventsHooked = nil;

	frameForUnitEvents:ResetCastBarData();

	self.unitEventsPool:Release(frameForUnitEvents);
end

local function barSetFormattedBarValues(self, valueParams)
	local barText = self.text;

	if (valueParams.valueType == "none") then
		barText:SetText("");
	elseif (valueParams.valueType == "value") or (not valueParams.valueIsSecretValue) and (valueParams.maxValue == 0) then
		barText:SetFormattedText("%s / %s",
			LibFroznFunctions:FormatNumber(valueParams.value, cfg.barsCondenseValues, valueParams.valueIsSecretValue),
			LibFroznFunctions:FormatNumber(valueParams.maxValue, cfg.barsCondenseValues, valueParams.valueIsSecretValue)
		);
	elseif (valueParams.valueType == "current") then
		barText:SetFormattedText("%s", LibFroznFunctions:FormatNumber(valueParams.value, cfg.barsCondenseValues, valueParams.valueIsSecretValue));
	elseif (valueParams.valueType == "full") then
		barText:SetFormattedText("%s / %s (%.0f%%)",
			LibFroznFunctions:FormatNumber(valueParams.value, cfg.barsCondenseValues, valueParams.valueIsSecretValue),
			LibFroznFunctions:FormatNumber(valueParams.maxValue, cfg.barsCondenseValues, valueParams.valueIsSecretValue),
			valueParams.valueIsSecretValue and valueParams.valuePercentIfValueIsSecretValue or (valueParams.value / valueParams.maxValue * 100)
		);
	elseif (valueParams.valueType == "deficit") then
		if (valueParams.valueIsSecretValue) then
			barText:SetFormattedText("-%s", valueParams.valueMissingIfValueIsSecretValue);
		else
			if (valueParams.valueIsSecretValue) or (valueParams.value ~= valueParams.maxValue) then
				barText:SetFormattedText("-%s", LibFroznFunctions:FormatNumber(valueParams.valueIsSecretValue and valueParams.valueMissingIfValueIsSecretValue or (valueParams.maxValue - valueParams.value), cfg.barsCondenseValues, valueParams.valueIsSecretValue));
			else
				barText:SetText("");
			end
		end
	elseif (valueParams.valueType == "percent") then
		barText:SetFormattedText("%.0f%%", valueParams.valueIsSecretValue and valueParams.valuePercentIfValueIsSecretValue or (valueParams.value / valueParams.maxValue * 100));
	end
end

ttBars.HealthBarMixin = {};

function ttBars.HealthBarMixin:GetVisibility(tip, unitRecord)
	return cfg.healthBar and (unitRecord ~= LFF_UNIT_RECORD.SecretValue);
end

function ttBars.HealthBarMixin:GetColor(tip, unitRecord)
	if (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and (unitRecord.isPlayer) and (cfg.healthBarClassColor) then
		local classColor = LibFroznFunctions:GetClassColor(unitRecord.classID, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);

		return classColor:GetRGBA();
	else
		return unpack(cfg.healthBarColor);
	end
end

local healthBarColorCurve;

function ttBars.HealthBarMixin:UpdateValue(tip, unitRecord)
	local r, g, b, a = self:GetColor(tip, unitRecord);

	local function setStatusBarColorFn(r, g, b, a)
		self:SetStatusBarColor(r, g, b, a);

		GameTooltipStatusBar:SetStatusBarColor(r, g, b, a);
		GameTooltipStatusBar.lockColor = true;
	end

	if (unitRecord == LFF_UNIT_RECORD.SecretValue) then
		setStatusBarColorFn(r, g, b, a);
		return;
	end

	local valueParams = {
		valueType = cfg.healthBarText,
		value = unitRecord.health,
		maxValue = unitRecord.healthMax,
		valueIsSecretValue = unitRecord.healthIsSecretValue,
		valuePercentIfValueIsSecretValue = unitRecord.healthPercentIfHealthIsSecretValue,
		valueMissingIfValueIsSecretValue = unitRecord.healthMissingIfHealthIsSecretValue
	};

	if (cfg.enableHealthBarColorLowHP) then
		if (not healthBarColorCurve) then
			healthBarColorCurve = C_CurveUtil.CreateColorCurve();

			healthBarColorCurve:SetType(Enum.LuaCurveType.Linear);
		end

		healthBarColorCurve:ClearPoints();
		healthBarColorCurve:AddPoint(0, CreateColor(unpack(cfg.healthBarColorLowHP)));
		healthBarColorCurve:AddPoint(1, CreateColor(r, g, b, a));

		setStatusBarColorFn(UnitHealthPercent(unitRecord.id, true, healthBarColorCurve):GetRGBA());
	else
		setStatusBarColorFn(r, g, b, a);
	end

	if (valueParams.value) then
		self:SetMinMaxValues(0, valueParams.maxValue);
		self:SetValue(valueParams.value);
		self:SetFormattedBarValues(valueParams);
	end
end

ttBars.HealthBarMixin.SetFormattedBarValues = barSetFormattedBarValues;

ttBars.PowerBarMixin = {};

function ttBars.PowerBarMixin:GetVisibility(tip, unitRecord)
	return (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and ((unitRecord.powerIsSecretValue) or (unitRecord.powerMax ~= 0)) and (cfg.manaBar and unitRecord.powerType == 0 or cfg.powerBar and unitRecord.powerType ~= 0);
end

function ttBars.PowerBarMixin:GetColor(tip, unitRecord)

	if (unitRecord.powerType == 0) then
		return unpack(cfg.manaBarColor);
	end

	local powerColor = LibFroznFunctions:GetPowerColor(unitRecord.powerType, Enum.PowerType.Runes);

	return powerColor:GetRGBA();
end

function ttBars.PowerBarMixin:UpdateValue(tip, unitRecord)
	self:SetStatusBarColor(self:GetColor(tip, unitRecord));

	if (unitRecord == LFF_UNIT_RECORD.SecretValue) then
		return;
	end

	local valueParams = {
		valueType = (unitRecord.powerType == 0 and cfg.manaBarText or cfg.powerBarText),
		value = unitRecord.power,
		maxValue = unitRecord.powerMax,
		valueIsSecretValue = unitRecord.powerIsSecretValue,
		valuePercentIfValueIsSecretValue = unitRecord.powerPercentIfPowerIsSecretValue,
		valueMissingIfValueIsSecretValue = unitRecord.powerMissingIfPowerIsSecretValue
	};

	if (valueParams.value) then
		self:SetMinMaxValues(0, valueParams.maxValue);
		self:SetValue(valueParams.value);
		self:SetFormattedBarValues(valueParams);
	end
end

ttBars.PowerBarMixin.SetFormattedBarValues = barSetFormattedBarValues;

ttBars.CastBarMixin = {};

function ttBars.CastBarMixin:GetVisibility(tip, unitRecord)

	local frameForUnitEvents = ttBars:GetFrameForUnitEvents(tip);

	if (frameForUnitEvents) and (frameForUnitEvents.castBarFadeOutEnabled) then
		local fadingOut = ((frameForUnitEvents.castBarFadeOutTimestamp - GetTime() + TT_GTT_BARS_FADING_TIME) > 0);

		if (not fadingOut) then

			frameForUnitEvents:DisableFadingOut();
		end

		return (fadingOut or cfg.castBarAlwaysShow);
	end

	local newUnitCastingSpell;

	if (frameForUnitEvents) and (frameForUnitEvents:IsActiveSpellCast()) then

		local unitCastingSpell = frameForUnitEvents.unitCastingSpell;

		newUnitCastingSpell = (unitCastingSpell.spellIDIsSecretValue) and (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and LibFroznFunctions:GetUnitCastingSpell(unitRecord.id);

		if (unitCastingSpell.spellIDIsSecretValue) and (not ttBars:IsActiveSpellCast(newUnitCastingSpell)) or
				(not unitCastingSpell.spellIDIsSecretValue) and (unitCastingSpell.endTime) and (unitCastingSpell.endTime <= GetTime()) then

			frameForUnitEvents:TryEnablingFadingOut({
				fadeOutEnabled = true,
				fadeOutGenericStopEvent = true,
				fadeOutCastSuccess = true
			}, unitCastingSpell.spellID);
		end

		return true;
	end

	newUnitCastingSpell = (newUnitCastingSpell) or (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and LibFroznFunctions:GetUnitCastingSpell(unitRecord.id);

	if (not ttBars:IsActiveSpellCast(newUnitCastingSpell)) then
		return cfg.castBarAlwaysShow;
	end

	if (frameForUnitEvents) then
		frameForUnitEvents:SetActiveSpellCast(newUnitCastingSpell);
	end

	return true;
end

function ttBars.CastBarMixin:GetColor(tip, unitRecord)

	local frameForUnitEvents = ttBars:GetFrameForUnitEvents(tip);

	if (frameForUnitEvents) and (frameForUnitEvents.castBarFadeOutEnabled) then
		return unpack(frameForUnitEvents.castBarFadeOutCastSuccess and cfg.castBarCompleteColor or cfg.castBarFailColor);
	end

	if (frameForUnitEvents) and (frameForUnitEvents:IsActiveSpellCast()) then
		return unpack(frameForUnitEvents.unitCastingSpell.isCharging and cfg.castBarChargingColor or (frameForUnitEvents.unitCastingSpell.isChanneling and cfg.castBarChannelingColor) or cfg.castBarCastingColor);
	end

	return unpack(cfg.castBarCastingColor);
end

local curveScaleToCastBarWidth;

function ttBars.CastBarMixin:UpdateValue(tip, unitRecord)
	self:SetStatusBarColor(self:GetColor(tip, unitRecord));

	local frameForUnitEvents = ttBars:GetFrameForUnitEvents(tip);

	local unitCastingSpell;

	if (frameForUnitEvents) then
		unitCastingSpell = frameForUnitEvents.unitCastingSpell;

		if (frameForUnitEvents.castBarFadeOutEnabled) then
			local minValue, maxValue = self:GetMinMaxValues();

			self:SetValue(unitCastingSpell.isChanneling and minValue or maxValue);
			self.spark:Hide();

			return;
		end
	end

	if (not frameForUnitEvents) or (not frameForUnitEvents:IsActiveSpellCast()) then
		if (cfg.castBarAlwaysShow) then
			self:SetMinMaxValues(0, 1);
			self:SetValue(0);
			self.text:SetText("");
			self.spark:Hide();
		end

		return;
	end

	local value, maxValue, duration;

	if (unitCastingSpell.spellIDIsSecretValue) and (unitCastingSpell.durationIfSpellIDIsSecretValue) then
		duration = unitCastingSpell.durationIfSpellIDIsSecretValue;

		value, maxValue =
			unitCastingSpell.isChanneling and (duration:GetRemainingDuration()) or (duration:GetElapsedDuration()),
			duration:GetTotalDuration();
	elseif (unitCastingSpell.startTime) and (unitCastingSpell.endTime) then
		value, maxValue =
			unitCastingSpell.isChanneling and (unitCastingSpell.endTime - GetTime()) or (GetTime() - unitCastingSpell.startTime),
			unitCastingSpell.endTime - unitCastingSpell.startTime;
	end

	local text = LibFroznFunctions:CreatePushArray();
	local spacer;

	if (not LibFroznFunctions:IsSecretValue(unitCastingSpell.notInterruptible)) and (unitCastingSpell.notInterruptible) then
		text:Push(CreateAtlasMarkup("nameplates-InterruptShield"));
	end

	if (unitCastingSpell.textureFile) then
		text:Push(CreateTextureMarkup(unitCastingSpell.textureFile, 64, 64, nil, nil, 0.07, 0.93, 0.07, 0.93));
	end

	if (unitCastingSpell.displayName) then
		spacer = (text:GetCount() > 0) and " " or "";

		text:Push(spacer .. unitCastingSpell.displayName);
	end

	local selfWidth = self:GetWidth();

	self:SetMinMaxValues(0, maxValue or 1);
	self:SetValue(value or 1);
	self.text:SetText(text:Concat());

	if (not LibFroznFunctions:IsSecretValue(selfWidth)) and (value) and (maxValue) then
		self.spark:ClearAllPoints();

		if (unitCastingSpell.spellIDIsSecretValue) then
			if (not curveScaleToCastBarWidth) then
				curveScaleToCastBarWidth = C_CurveUtil.CreateCurve();

				curveScaleToCastBarWidth:SetType(Enum.LuaCurveType.Linear);
			end

			curveScaleToCastBarWidth:ClearPoints();
			curveScaleToCastBarWidth:AddPoint(0, 0);
			curveScaleToCastBarWidth:AddPoint(1, selfWidth);

			self.spark:Hide();
			return;
		else
			self.spark:SetPoint("CENTER", self, "LEFT", value / maxValue * selfWidth, 0);
		end

		self.spark:Show();
	else
		self.spark:Hide();
	end
end
