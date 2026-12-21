local MOD_NAME = ...;
local PARENT_MOD_NAME = "TipTac";
local ttif = CreateFrame("Frame", MOD_NAME);
local AceHook = LibStub:GetLibrary("AceHook-3.0");
local format = string.format;
local unpack = unpack;
local gtt = GameTooltip;
local bptt = BattlePetTooltip;
local pbputt = PetBattlePrimaryUnitTooltip;
local fbptt = FloatingBattlePetTooltip;
local pjpatt = PetJournalPrimaryAbilityTooltip;
local pjsatt = PetJournalSecondaryAbilityTooltip;
local pbpatt = PetBattlePrimaryAbilityTooltip;
local fpbatt = FloatingPetBattleAbilityTooltip;
local ejtt = EncounterJournalTooltip;
local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local function C_CurrencyInfo_GetCurrencyLink(currencyID, currencyAmount)
	local _currencyAmount = (currencyAmount or 0);

	if (C_CurrencyInfo) and (C_CurrencyInfo.GetCurrencyLink) then
		return C_CurrencyInfo.GetCurrencyLink(currencyID, _currencyAmount);
	end

	return GetCurrencyLink(currencyID, _currencyAmount);
end

local C_QuestLog_GetSelectedQuest = C_QuestLog.GetSelectedQuest;

if (not C_QuestLog_GetSelectedQuest) then
	C_QuestLog_GetSelectedQuest = function()
		local index = GetQuestLogSelection();
		local title, level, suggestedGroup, isHeader, isCollapsed, isComplete, frequency, questID, startEvent, displayQuestID, isOnMap, hasLocalPOI, isTask, isBounty, isStory, isHidden, isScaling = GetQuestLogTitle(index);

		return questID;
	end
end

local TipTac = _G[PARENT_MOD_NAME];

if (TipTac) then
	LibFroznFunctions:RegisterForGroupEvents(PARENT_MOD_NAME, ttif, PARENT_MOD_NAME .. " - ItemRef Module");
end

local TTIF_DefaultConfig = {
	if_enable = true,
	if_infoColor = { 1, 0.82, 0 }, --LNui
	if_itemQualityBorder = true,
	if_showItemLevel = false,
	if_showItemId = true, --LNui
	if_showExpansionIcon = true, --LNui
	if_showExpansionName = true, --LNui
	if_showItemEnchantId = false,
	if_showItemEnchantInfo = true,
	if_showKeystoneRewardLevel = true,
	if_showKeystoneTimeLimit = true,
	if_showKeystoneAffixInfo = true,
	if_modifyKeystoneTips = true,
	if_spellColoredBorder = true,
	if_showSpellIdAndRank = true, --LNui
	if_auraSpellColoredBorder = true,
	if_showAuraSpellIdAndRank = true, --LNui
	if_showMawPowerId = false,
	if_showAuraCaster = true,
	if_colorAuraCasterByReaction = true,
	if_colorAuraCasterByClass = true, --LNui
	if_showNpcId = false,
	if_showMountId = false,
	if_showGlyphId = false,
	if_questDifficultyBorder = true,
	if_showQuestLevel = false,
	if_showQuestId = false,
	if_currencyQualityBorder = true,
	if_showCurrencyId = false,
	if_achievmentColoredBorder = true,
	if_showAchievementIdAndCategoryId = false,
	if_modifyAchievementTips = true,
	if_battlePetQualityBorder = true,
	if_showBattlePetLevel = false,
	if_battlePetAbilityColoredBorder = true,
	if_showBattlePetAbilityId = false,
	if_transmogAppearanceItemQualityBorder = true,
	if_showTransmogAppearanceItemId = false,
	if_transmogIllusionColoredBorder = true,
	if_showTransmogIllusionId = false,
	if_transmogSetQualityBorder = true,
	if_showTransmogSetId = false,
	if_conduitQualityBorder = true,
	if_showConduitItemLevel = false,
	if_showConduitId = false,
	if_azeriteEssenceQualityBorder = true,
	if_showAzeriteEssenceId = false,
	if_runeforgePowerColoredBorder = true,
	if_showRuneforgePowerId = false,
	if_flyoutColoredBorder = true,
	if_showFlyoutId = false,
	if_petActionColoredBorder = true,
	if_showPetActionId = false,
	if_showInstanceLockDifficulty = true,
	if_showIcon = true,
	if_smartIcons = true,
	if_smartIconsShowStackCount = false, --LNui
	if_stackCountToTooltip = "none",
	if_showIconId = false,
	if_borderlessIcons = false,
	if_iconSize = 42,
	if_iconAnchor = "BOTTOMLEFT",
	if_iconTooltipAnchor = "TOPLEFT",
	if_iconOffsetX = 2.5,
	if_iconOffsetY = -2.5,
	if_modifyShoppingTooltipCH = "doNothing",
	if_modifyIconOffsetForCH = true,
	if_iconOffsetX_CH = 0,
	if_iconOffsetX_CH_addCHWidth = true,
	if_iconOffsetY_CH = -2.5,
	if_hideClickForSettingsTextInCurrencyTip = true
};
local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;
local tipsToModify = {
	"GameTooltip",
	"ShoppingTooltip1",
	"ShoppingTooltip2",
	"ItemRefTooltip",
	"ItemRefShoppingTooltip1",
	"ItemRefShoppingTooltip2",
	"EmbeddedItemTooltip",
	"NamePlateTooltip",
	"BattlePetTooltip",
	"PetBattlePrimaryUnitTooltip",
	"FloatingBattlePetTooltip",
	"PetJournalPrimaryAbilityTooltip",
	"PetJournalSecondaryAbilityTooltip",
	"PetBattlePrimaryAbilityTooltip",
	"FloatingPetBattleAbilityTooltip",
	"PerksProgramTooltip",
	"ElvUI_SpellBookTooltip",
	"PlaterNamePlateAuraTooltip"
};
local addOnsLoaded = {
	[MOD_NAME] = false,
	["Blizzard_AchievementUI"] = false,
	["Blizzard_Collections"] = false,
	["Blizzard_Communities"] = false,
	["Blizzard_EncounterJournal"] = false,
	["Blizzard_GuildUI"] = false,
	["Blizzard_PerksProgram"] = false,
	["Blizzard_PetBattleUI"] = false,
	["Blizzard_PlayerChoice"] = false,
	["Blizzard_PVPUI"] = false,
	["ElvUI"] = false,
	["WorldQuestTracker"] = false
};
local tipsToAddIcon = {
	["GameTooltip"] = true,
	["ShoppingTooltip1"] = true,
	["ShoppingTooltip2"] = true,
	["ItemRefTooltip"] = true,
	["ItemRefShoppingTooltip1"] = true,
	["ItemRefShoppingTooltip2"] = true,
	["BattlePetTooltip"] = true,
	["PetBattlePrimaryUnitTooltip"] = true,
	["FloatingBattlePetTooltip"] = true,
	["PetJournalPrimaryAbilityTooltip"] = true,
	["PetJournalSecondaryAbilityTooltip"] = true,
	["PetBattlePrimaryAbilityTooltip"] = true,
	["FloatingPetBattleAbilityTooltip"] = true,
	["PerksProgramTooltip"] = true
};
local LinkTypeFuncs = {};
local CustomTypeFuncs = {};
local criteriaList = {};
local tipDataAdded = {};
local COLOR_COMPLETE = { 0.25, 0.75, 0.25 };
local COLOR_INCOMPLETE = { 0.5, 0.5, 0.5 };
local BoolCol = { [false] = "|cffff8080", [true] = "|cff80ff80" };
local TTIF_UnknownObject = UNKNOWNOBJECT;
local TTIF_ExpansionIcon = {
	[0] = (LibFroznFunctions.isWoWFlavor.Forever and {
			textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\forever_logo",
			textureWidth = 64,
			textureHeight = 64,
			aspectRatio = 35 / 40,
			leftTexel = 0.234375,
			rightTexel = 0.21875,
			topTexel = 0.1875,
			bottomTexel = 0.1875
		} or {
			textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\wow_logo",
			textureWidth = 32,
			textureHeight = 16,
			aspectRatio = 31 / 16,
			leftTexel = 0.03125,
			rightTexel = 1,
			topTexel = 0,
			bottomTexel = 1
		}
	),

	[1] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\bc_logo",
		textureWidth = 32,
		textureHeight = 16,
		aspectRatio = 29 / 12,
		leftTexel = 0.0625,
		rightTexel = 0.96875,
		topTexel = 0.125,
		bottomTexel = 0.875
	},
	[2] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\wotlk_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 36 / 19,
		leftTexel = 0.21875,
		rightTexel = 0.78125,
		topTexel = 0.1875,
		bottomTexel = 0.78125
	},
	[3] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\cata_logo",
		textureWidth = 64,
		textureHeight = 16,
		aspectRatio = 38 / 15,
		leftTexel = 0.203125,
		rightTexel = 0.796875,
		topTexel = 0,
		bottomTexel = 0.9375
	},
	[4] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\mop_logo",
		textureWidth = 64,
		textureHeight = 16,
		aspectRatio = 46 / 14,
		leftTexel = 0.140625,
		rightTexel = 0.859375,
		topTexel = 0.0625,
		bottomTexel = 0.9375
	},
	[5] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\wod_logo",
		textureWidth = 64,
		textureHeight = 16,
		aspectRatio = 46 / 13,
		leftTexel = 0.140625,
		rightTexel = 0.859375,
		topTexel = 0.0625,
		bottomTexel = 0.875
	},
	[6] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\legion_logo",
		textureWidth = 64,
		textureHeight = 16,
		aspectRatio = 40 / 15,
		leftTexel = 0.1875,
		rightTexel = 0.8125,
		topTexel = 0,
		bottomTexel = 0.9375
	},
	[7] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\bfa_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 48 / 17,
		leftTexel = 0.125,
		rightTexel = 0.875,
		topTexel = 0.21875,
		bottomTexel = 0.75
	},
	[8] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\sl_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 43 / 17,
		leftTexel = 0.15625,
		rightTexel = 0.828125,
		topTexel = 0.21875,
		bottomTexel = 0.75
	},
	[9] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\df_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 42 / 17,
		leftTexel = 0.171875,
		rightTexel = 0.828125,
		topTexel = 0.21875,
		bottomTexel = 0.75
	},
	[10] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\tww_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 42 / 17,
		leftTexel = 0.171875,
		rightTexel = 0.828125,
		topTexel = 0.21875,
		bottomTexel = 0.75
	},
	[11] = {
		textureFile = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\wow_flavor\\mn_logo",
		textureWidth = 64,
		textureHeight = 32,
		aspectRatio = 36 / 17,
		leftTexel = 0.21875,
		rightTexel = 0.78125,
		topTexel = 0.109375,
		bottomTexel = 0.875
	}
};

local function ttifGetOutputStackCount(stackCount)

	if (stackCount) and (stackCount ~= "") and (tonumber(stackCount) > 0) then
		return stackCount;
	end

	return;
end

local function ttifAddStackCount(tooltip, outputStackCount)

	if (outputStackCount) and ((cfg.if_stackCountToTooltip == "always") or (cfg.if_stackCountToTooltip == "noicon") and ((not tooltip.ttIcon) or (not tooltip.ttIcon:IsShown()))) then
		tooltip:AddLine(format("堆叠数量: %d", outputStackCount), unpack(cfg.if_infoColor));
	end
end

local function ttSetIconPoint(tooltip, onlyAdjustForCHWidth)

	if (onlyAdjustForCHWidth) and ((not tooltip.ttIcon) or (not tooltip.ttIcon:IsShown())) then
		return;
	end

	if (cfg.if_modifyIconOffsetForCH) and (tooltip.CompareHeader) then
		if (onlyAdjustForCHWidth) and (not cfg.if_iconOffsetX_CH_addCHWidth) then
			return;
		end

		local tooltipCompareHeaderGetWidth = tooltip.CompareHeader:GetWidth();
		tooltip.ttIcon:ClearAllPoints();
		tooltip.ttIcon:SetPoint(cfg.if_iconAnchor, tooltip, cfg.if_iconTooltipAnchor, cfg.if_iconOffsetX_CH + (cfg.if_iconOffsetX_CH_addCHWidth and (not LibFroznFunctions:IsSecretValue(tooltipCompareHeaderGetWidth)) and tooltipCompareHeaderGetWidth or 0), cfg.if_iconOffsetY_CH);
	elseif (not onlyAdjustForCHWidth) then
		tooltip.ttIcon:ClearAllPoints();
		tooltip.ttIcon:SetPoint(cfg.if_iconAnchor, tooltip, cfg.if_iconTooltipAnchor, cfg.if_iconOffsetX, cfg.if_iconOffsetY);
	end
end

local function ttSetIconTextureAndText(self, texture, outputStackCount)

	if (self:IsForbidden()) then
		return;
	end

	if (texture) then
		self.ttIcon:SetTexture(texture ~= "" and texture or "Interface\\Icons\\INV_Misc_QuestionMark");

		if (outputStackCount) then
			self.ttCount:SetText(outputStackCount);
		else
			self.ttCount:SetText("");
		end

		self.ttIcon:Show();
	else
		self.ttIcon:Hide();
		self.ttCount:SetText("");
	end
end

function ttif:CreateTooltipIcon(tip)
	tip.ttIcon = tip:CreateTexture(nil, "BACKGROUND");
	ttSetIconPoint(tip);
	tip.ttIcon:Hide();
	tip.ttCount = tip:CreateFontString(nil, "ARTWORK");
	tip.ttCount:SetTextColor(1, 1, 1);
	tip.ttCount:SetPoint("BOTTOMRIGHT", tip.ttIcon, "BOTTOMRIGHT", -3, 3);
end

ttif:SetScript("OnEvent",function(self,event,...) self[event](self,event,...); end);
ttif:RegisterEvent("VARIABLES_LOADED");
ttif:RegisterEvent("ADDON_LOADED");

local function ResolveGlobalNamedObjects(tipTable)
	local resolved = {};

	for index, tipName in ipairs(tipTable) do
		if (type(tipName) == "string") then
			local tip = (_G[tipName] or false);

			if (resolved[tip]) then
				tip = false;
			elseif (tip) then
				if (type(tip) == "table" and BackdropTemplateMixin and "BackdropTemplate") then
					LibFroznFunctions:MixinDifferingObjects(tip, BackdropTemplateMixin);

					if (tip.NineSlice) then
						LibFroznFunctions:MixinDifferingObjects(tip.NineSlice, BackdropTemplateMixin);
					end
				end

				resolved[tip] = index;
			end

			tipTable[index] = tip;
		end
	end
end

function ttif:VARIABLES_LOADED(event)

	if (TipTac and TipTac.tipsToModify) then
		tipsToModify = TipTac.tipsToModify;
	end

	configDb, cfg = LibFroznFunctions:CreateDbWithLibAceDB("TipTac_Config", TTIF_DefaultConfig);
	self:HookTips();
	self:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
	self:ADDON_LOADED("ADDON_LOADED", MOD_NAME);
	self:UnregisterEvent(event);
	self[event] = nil;
end

function ttif:OnApplyConfig(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	TT_ExtendedConfig = _TT_ExtendedConfig;
	local gameFont = GameFontNormal:GetFont();

	for index, tip in ipairs(tipsToModify) do
		if (type(tip) == "table") and (not tip:IsForbidden()) and (tipsToAddIcon[tip:GetName()]) and (tip.ttIcon) then
			if (cfg.if_showIcon) then
				tip.ttIcon:SetSize(cfg.if_iconSize, cfg.if_iconSize);
				tip.ttCount:SetFont(gameFont, (cfg.if_iconSize / 3), "OUTLINE");
				tip.ttSetIconTextureAndText = ttSetIconTextureAndText;

				if (cfg.if_borderlessIcons) then
					tip.ttIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93);
				else
					tip.ttIcon:SetTexCoord(0, 1, 0, 1);
				end

				ttSetIconPoint(tip);
			elseif (tip.ttSetIconTextureAndText) then
				tip.ttIcon:Hide();
				tip.ttSetIconTextureAndText = nil;
			end
		end
	end
end

function ttif:ApplyWorkaroundForFirstMouseover(tooltip, isAura, source, link, linkType, id, rank)

	if (tooltip:IsForbidden()) then
		return;
	end

	local resetVarsFn = function(tooltip)
		tooltip.ttWorkaroundForFirstMouseoverStatus = 0;
		tooltip.ttWorkaroundForFirstMouseoverOwner = nil;
		tooltip.ttWorkaroundForFirstMouseoverIsAura = nil;
		tooltip.ttWorkaroundForFirstMouseoverSource = nil;
		tooltip.ttWorkaroundForFirstMouseoverLink = nil;
		tooltip.ttWorkaroundForFirstMouseoverLinkType = nil;
		tooltip.ttWorkaroundForFirstMouseoverID = nil;
		tooltip.ttWorkaroundForFirstMouseoverRank = nil;
	end

	local initVarsFn = function(tooltip, id, rank, owner)
		tooltip.ttWorkaroundForFirstMouseoverStatus = 1;
		tooltip.ttWorkaroundForFirstMouseoverOwner = owner;
		tooltip.ttWorkaroundForFirstMouseoverIsAura = isAura;
		tooltip.ttWorkaroundForFirstMouseoverSource = source;
		tooltip.ttWorkaroundForFirstMouseoverLink = link;
		tooltip.ttWorkaroundForFirstMouseoverLinkType = linkType;
		tooltip.ttWorkaroundForFirstMouseoverID = id;
		tooltip.ttWorkaroundForFirstMouseoverRank = rank;
	end

	local reapplyTooltipModificationFn = function(tooltip)
		tipDataAdded[tooltip] = linkType;

		if (linkType == "spell") then
			LinkTypeFuncs.spell(tooltip, tooltip.ttWorkaroundForFirstMouseoverIsAura, tooltip.ttWorkaroundForFirstMouseoverSource, tooltip.ttWorkaroundForFirstMouseoverLink, tooltip.ttWorkaroundForFirstMouseoverLinkType, tooltip.ttWorkaroundForFirstMouseoverID);
		elseif (linkType == "azessence") then
			LinkTypeFuncs.azessence(tooltip, tooltip.ttWorkaroundForFirstMouseoverLink, tooltip.ttWorkaroundForFirstMouseoverLinkType, tooltip.ttWorkaroundForFirstMouseoverID, tooltip.ttWorkaroundForFirstMouseoverRank);
		else
			LinkTypeFuncs.item(tooltip, tooltip.ttWorkaroundForFirstMouseoverLink, tooltip.ttWorkaroundForFirstMouseoverLinkType, tooltip.ttWorkaroundForFirstMouseoverID);
		end
	end

	if (not tooltip.ttWorkaroundForFirstMouseoverStatus) then
		AceHook:SecureHookScript(tooltip, "OnTooltipCleared", function(tooltip)

			if (tooltip.ttWorkaroundForFirstMouseoverStatus == 1) then
				if (tooltip:GetOwner() ~= tooltip.ttWorkaroundForFirstMouseoverOwner) then
					resetVarsFn(tooltip);

					return;
				end

				tooltip.ttWorkaroundForFirstMouseoverStatus = 2;
			end
		end);

		AceHook:SecureHookScript(tooltip, "OnUpdate", function(tooltip)

			if (tooltip.ttWorkaroundForFirstMouseoverStatus == 2) then
				reapplyTooltipModificationFn(tooltip);
				tooltip.ttWorkaroundForFirstMouseoverStatus = 3;
			end
		end);

		AceHook:SecureHookScript(tooltip, "OnHide", function(tooltip)
			resetVarsFn(tooltip);
		end);

		resetVarsFn(tooltip);
	end

	local owner = tooltip:GetOwner();

	if (tooltip.ttWorkaroundForFirstMouseoverStatus == 0) or (tooltip.ttWorkaroundForFirstMouseoverID ~= id) or (owner ~= tooltip.ttWorkaroundForFirstMouseoverOwner) then
		initVarsFn(tooltip, id, rank, owner);
	else
		tooltip.ttWorkaroundForFirstMouseoverStatus = 3;
	end
end

local function PATT_EJTT_AddTextLine(self, text, r, g, b, wrap)
	local linePadding = 2;
	local anchorXOfs = 0;
	local anchorYOfs = 0;
	local anchorXOfsWrap = 0;

	if not r then
		r, g, b = NORMAL_FONT_COLOR:GetRGB();
	end

	local anchor = self.textLineAnchor;

	if not anchor then
		if (self == pjpatt or self == pjsatt or self == fpbatt or self == pbpatt) then
			anchor = self.bottomFrame;
			linePadding = 5;
			anchorXOfsWrap = -10;
		elseif (self == ejtt) then
			if (self.Item2:IsShown()) then
				anchor = self.Item2;
			else
				anchor = self.Item1.tooltip;
			end

			anchorXOfs = 10;
			anchorYOfs = 6;
		elseif (self == pbputt) then
			anchor = self.Delimiter2;
			anchorXOfs = 8;
		end
	end

	local line = self.linePool:Acquire();
	line:SetText(text);
	line:SetTextColor(r, g, b);
	line:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", anchorXOfs, -linePadding + anchorYOfs);

	if wrap then
		line:SetPoint("RIGHT", self, "RIGHT", anchorXOfsWrap, -linePadding + anchorYOfs);
	end

	line:Show();
	self.textLineAnchor = line;
	self:SetHeight(self:GetHeight() + line:GetHeight() + linePadding);

	if (self == pjpatt or self == pjsatt or self == fpbatt or self == pbpatt) then
		self.bottomFrame = line;
	end
end

local function PATT_EJTT_OnLoad_Hook(self)
	local subLayer = 0;
	self.linePool = CreateFontStringPool(self, "ARTWORK", subLayer, "GameTooltipText");
	self.AddLine = PATT_EJTT_AddTextLine;
end

local function PATT_EJTT_OnShow_Hook(self)
	self.linePool:ReleaseAll();
	self.textLineAnchor = nil;
end

function ttif:SetHyperlink_Hook(self, hyperlink)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local refString = hyperlink:match("|H([^|]+)|h") or hyperlink;
		local linkType = refString:match("^[^:]+");

		if (LinkTypeFuncs[linkType]) and (self:NumLines() > 0) then
			tipDataAdded[self] = "hyperlink";

			if (linkType == "spell") then
				LinkTypeFuncs.spell(self, false, nil, refString, (":"):split(refString));
			elseif (linkType == "azessence") then
				local _linkType, essenceID, essenceRank = (":"):split(refString);
				local link = C_AzeriteEssence.GetEssenceHyperlink(essenceID, essenceRank);

				if (link) then
					local linkType, _essenceID, _essenceRank = link:match("H?(%a+):(%d+):(%d+)");

					if (_essenceID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.azessence(self, link, linkType, _essenceID, _essenceRank);
						ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, _essenceID, _essenceRank);
					end
				end
			elseif (linkType == "unit") then
				local unitGUID = select(2, (":"):split(refString));
				LinkTypeFuncs.unit(self, refString, "unit", nil, unitGUID);
			else
				LinkTypeFuncs[linkType](self, refString, (":"):split(refString));
			end
		end
	end
end

local function SetUnitAura_Hook(self, alternateFilterIfNotDefined, unit, index, filter)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local auraData = LibFroznFunctions:GetAuraDataByIndex(unit, index, filter or alternateFilterIfNotDefined);

		if (auraData) and (auraData.spellId) then
			local link = LibFroznFunctions:GetSpellLink(auraData.spellId);

			if (link) and (not LibFroznFunctions:IsSecretValue(link)) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.spell(self, true, auraData.sourceUnit, link, linkType, _spellID);
					ttif:ApplyWorkaroundForFirstMouseover(self, true, auraData.sourceUnit, link, linkType, _spellID);
				end
			end
		end
	end
end

local function SetUnitAuraByAuraInstanceID_Hook(self, unit, auraInstanceID, filter)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local aura = LibFroznFunctions:GetAuraDataByAuraInstanceID(unit, auraInstanceID);

		if (aura) then
			local spellID = aura.spellId;
			local source = aura.sourceUnit;

			if (spellID) then
				local link = LibFroznFunctions:GetSpellLink(spellID);

				if (link) and (not LibFroznFunctions:IsSecretValue(link)) then
					local linkType, _spellID = link:match("H?(%a+):(%d+)");

					if (_spellID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.spell(self, true, source, link, linkType, _spellID);
						ttif:ApplyWorkaroundForFirstMouseover(self, true, source, link, linkType, _spellID);
					end
				end
			end
		end
	end
end

local function SetMountBySpellID_Hook(self, spellID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		if (spellID) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.spell(self, false, nil, link, linkType, _spellID);
				end
			end
		end
	end
end

local function SetCompanionPet_Hook(self, petID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local speciesID, customName, level, xp, maxXp, displayID, isFavorite, name, icon, petType, creatureID, tooltipSource, tooltipDescription, isWild, canBattle, isTradeable, isUnique, obtainable = C_PetJournal.GetPetInfoByPetID(petID);

		if (speciesID) then
			local health, maxHealth, power, speed, breedQuality;

			if (C_PetJournal.GetPetStats) then
				health, maxHealth, power, speed, breedQuality = C_PetJournal.GetPetStats(petID);
			end

			tipDataAdded[self] = "battlepet";
			LinkTypeFuncs.battlepet(self, nil, "battlepet", speciesID, level, breedQuality and breedQuality - 1 or nil, maxHealth, power, speed, petID, displayID, canBattle);
		end
	end
end

local function SetAction_Hook(self, slot)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local actionType, id, subType = GetActionInfo(slot);

		if (actionType == "spell" and subType == "pet") then
			local name = (LibFroznFunctions:GetLineTextFromGameTooltip(self, 1, true) or "");

			if (name ~= "") and (PetHasSpellbook()) then
				local numPetSpells, petToken = LibFroznFunctions:HasPetSpells();

				if (numPetSpells) then
					for i = 1, numPetSpells do
						local spellBookItemInfo = LibFroznFunctions:GetSpellBookItemInfo(i, LFF_BOOKTYPE_PET_OR_SPELLBANK_PET);

						if (spellBookItemInfo.itemType == LFF_SPELLBOOK_ITEM_TYPE.PetAction) then
							local spellName, spellSubName, spellID = LibFroznFunctions:GetSpellBookItemName(i, LFF_BOOKTYPE_PET_OR_SPELLBANK_PET);

							if (spellName == name) then
								local icon = LibFroznFunctions:GetSpellBookItemTexture(i, LFF_BOOKTYPE_PET_OR_SPELLBANK_PET);
								tipDataAdded[self] = "petAction";
								CustomTypeFuncs.petAction(self, nil, "petAction", spellBookItemInfo.actionID, icon);
								break;
							end
						end
					end
				end
			end

			if (not tipDataAdded[self]) then
				local icon = GetActionTexture(slot);
				tipDataAdded[self] = "petAction";
				CustomTypeFuncs.petAction(self, nil, "petAction", nil, icon);
			end
		elseif (actionType == "item") then
			local name, link = LibFroznFunctions:GetItemFromTooltip(self);

			if (link) then
				local linkType, itemID = link:match("H?(%a+):(%d+)");

				if (itemID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.item(self, link, linkType, itemID);

					if (C_ToyBox) then
						local _itemID, toyName, icon, isFavorite, hasFanfare, itemQuality = C_ToyBox.GetToyInfo(itemID);

						if (_itemID) then
							ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, itemID);
						end
					end
				end
			end
		elseif (actionType == "summonmount") then
			local name, mountID = LibFroznFunctions:GetMountFromTooltip(self);

			if (mountID) then
				local spellID = C_MountJournal.GetMountInfoByID(mountID);

				if (spellID) then
					local link = LibFroznFunctions:GetSpellLink(spellID);

					if (link) then
						local linkType, _spellID = link:match("H?(%a+):(%d+)");

						if (_spellID) then
							tipDataAdded[self] = linkType;
							LinkTypeFuncs.spell(self, false, nil, link, linkType, _spellID);
						end
					end
				end
			end
		elseif (actionType == "summonpet") then
			local speciesID, customName, level, xp, maxXp, displayID, isFavorite, name, icon, petType, creatureID, tooltipSource, tooltipDescription, isWild, canBattle, isTradeable, isUnique, obtainable = C_PetJournal.GetPetInfoByPetID(id);

			if (speciesID) then
				local health, maxHealth, power, speed, breedQuality;

				if (C_PetJournal.GetPetStats) then
					health, maxHealth, power, speed, breedQuality = C_PetJournal.GetPetStats(id);
				end

				tipDataAdded[self] = "battlepet";
				LinkTypeFuncs.battlepet(self, nil, "battlepet", speciesID, level, breedQuality and breedQuality - 1 or nil, maxHealth, power, speed, id, displayID, canBattle);
			end
		elseif (actionType == "flyout") then
			local icon = GetActionTexture(slot);
			tipDataAdded[self] = "flyout";
			CustomTypeFuncs.flyout(self, nil, "flyout", id, icon);
		elseif (actionType == "macro") then
			local name;

			if (subType == "spell") then
				local spellID = id;

			if (spellID) then
				local link = LibFroznFunctions:GetSpellLink(spellID);

				if (link) then
					local linkType, _spellID = link:match("H?(%a+):(%d+)");

					if (_spellID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.spell(self, false, nil, link, linkType, _spellID);
					end
				end
			end
		elseif (subType == "item") then
				name = (LibFroznFunctions:GetLineTextFromGameTooltip(self, 1, true) or "");

				if (name ~= "") then
					local _, link = C_Item.GetItemInfo(name);

					if (link) then
						local linkType, itemID = link:match("H?(%a+):(%d+)");

						if (itemID) then
							tipDataAdded[self] = linkType;
							LinkTypeFuncs.item(self, link, linkType, itemID);

							if (C_ToyBox) then
								local _itemID, toyName, icon, isFavorite, hasFanfare, itemQuality = C_ToyBox.GetToyInfo(itemID);

								if (_itemID) then
									ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, itemID);
								end
							end
						end
					end
				end
			elseif (subType == "MOUNT") then
				name = (LibFroznFunctions:GetLineTextFromGameTooltip(self, 1, true) or "");

				if (name ~= "") then
					local link = LibFroznFunctions:GetSpellLink(name);

					if (link) then
						local linkType, spellID = link:match("H?(%a+):(%d+)");

						if (spellID) then
							tipDataAdded[self] = linkType;
							LinkTypeFuncs.spell(self, false, nil, link, linkType, spellID);
						end
					end
				end
			end
		end
	end
end

local function SetSpellBookItem_Hook(self, slot, bookTypeOrSpellBank)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local spellBookItemInfo = LibFroznFunctions:GetSpellBookItemInfo(slot, bookTypeOrSpellBank);

		if (spellBookItemInfo.itemType == LFF_SPELLBOOK_ITEM_TYPE.Flyout) then
			local icon = LibFroznFunctions:GetSpellBookItemTexture(slot, bookTypeOrSpellBank);
			tipDataAdded[self] = "flyout";
			CustomTypeFuncs.flyout(self, nil, "flyout", spellBookItemInfo.actionID, icon);
		elseif (spellBookItemInfo.itemType == LFF_SPELLBOOK_ITEM_TYPE.PetAction) then
			local icon = LibFroznFunctions:GetSpellBookItemTexture(slot, bookTypeOrSpellBank);
			tipDataAdded[self] = "petAction";
			CustomTypeFuncs.petAction(self, nil, "petAction", spellBookItemInfo.actionID, icon);
		end
	end
end

local function SetPetAction_Hook(self, slot)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, texture, isToken, isActive, autoCastAllowed, autoCastEnabled, spellID = GetPetActionInfo(slot);

		if (spellID) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.spell(self, false, nil, link, linkType, _spellID);
				end
			end
		else
			local _name, icon;

			if (isToken) then
				_name = _G[name];
				icon = _G[texture];
			else
				_name = name;
				icon = texture;
			end

			if (not LibFroznFunctions:IsSecretValue(_name)) and (_name ~= "") and (PetHasSpellbook()) then
				local numPetSpells, petToken = LibFroznFunctions:HasPetSpells();

				if (numPetSpells) then
					for i = 1, numPetSpells do
						local spellBookItemInfo = LibFroznFunctions:GetSpellBookItemInfo(i, LFF_BOOKTYPE_PET_OR_SPELLBANK_PET);

						if (spellBookItemInfo.itemType == LFF_SPELLBOOK_ITEM_TYPE.PetAction) then
							local spellName, spellSubName, spellID = LibFroznFunctions:GetSpellBookItemName(i, LFF_BOOKTYPE_PET_OR_SPELLBANK_PET);

							if (spellName == _name) then
								tipDataAdded[self] = "petAction";
								CustomTypeFuncs.petAction(self, nil, "petAction", spellBookItemInfo.actionID, icon);
								break;
							end
						end
					end
				end
			end

			if (not tipDataAdded[self]) then
				tipDataAdded[self] = "petAction";
				CustomTypeFuncs.petAction(self, nil, "petAction", nil, icon);
			end
		end
	end
end

local function SetQuestItem_Hook(self, _type, index)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, texture, numItems, quality, isUsable, itemID = GetQuestItemInfo(_type, index);

		if (itemID) then
			local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);

			if (itemLink) then
				local linkType, _itemID = itemLink:match("H?(%a+):(%d+)");

				if (_itemID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.item(gtt, itemLink, linkType, _itemID);
				end
			end
		end
	end
end

local function SetQuestLogItem_Hook(self, _type, index)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local isChoice = (_type == "choice");
		local itemID, numItems;

		if (isChoice) then
			local name, texture, _numItems, quality, isUsable, _itemID = GetQuestLogChoiceInfo(index);
			itemID = _itemID;
			numItems = _numItems;
		else
			local name, texture, _numItems, quality, isUsable, _itemID, itemLevel = GetQuestLogRewardInfo(index);
			itemID = _itemID;
			numItems = _numItems;
		end

		if (itemID) then
			local itemName, itemLink, itemRarity, _itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);

			if (itemLink) then
				local linkType, __itemID = itemLink:match("H?(%a+):(%d+)");

				if (__itemID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.item(gtt, itemLink, linkType, __itemID);
				end
			end
		end
	end
end

local function SetQuestCurrency_Hook(self, _type, index)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local currencyID = GetQuestCurrencyID(_type, index);
		local questRewardCurrencyInfo = LibFroznFunctions:GetQuestCurrencyInfo(_type, index);
		local link = C_CurrencyInfo_GetCurrencyLink(currencyID, questRewardCurrencyInfo and questRewardCurrencyInfo.totalRewardAmount);

		if (link) then
			local linkType, _currencyID, _quantity = link:match("H?(%a+):(%d+):(%d+)");

			if (_currencyID) then
				tipDataAdded[gtt] = linkType;
				LinkTypeFuncs.currency(gtt, link, linkType, _currencyID, _quantity);
			end
		end
	end
end

local function SetQuestLogCurrency_Hook(self, _type, index, questID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local _questID = questID or C_QuestLog_GetSelectedQuest();
		local isChoice = (_type == "choice");
		local questRewardCurrencyInfo = LibFroznFunctions:GetQuestLogRewardCurrencyInfo(_questID, index, isChoice);

		if (questRewardCurrencyInfo) then
			local link = C_CurrencyInfo_GetCurrencyLink(questRewardCurrencyInfo.currencyID, questRewardCurrencyInfo.totalRewardAmount);

			if (link) then
				local linkType, _currencyID, _quantity = link:match("H?(%a+):(%d+):(%d+)");

				if (_currencyID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.currency(gtt, link, linkType, _currencyID, _quantity);
				end
			end
		end
	end
end

local function SetQuestPartyProgress_Hook(self, questID, omitTitle, ignoreActivePlayer)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = GetQuestLink(questID);

		if (link) then
			local level = link:match("H?%a+:%d+:(%d+)");
			LinkTypeFuncs.quest(self, nil, "quest", questID, level);
		else
			LinkTypeFuncs.quest(self, nil, "quest", questID, nil);
		end

		tipDataAdded[self] = "quest";
	end
end

local function SetRecipeReagentItem_Hook(self, recipeID, dataSlotIndex)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_TradeSkillUI.GetRecipeFixedReagentItemLink(recipeID, dataSlotIndex);

		if (link) then
			local linkType, itemID = link:match("H?(%a+):(%d+)");

			if (itemID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.item(self, link, linkType, itemID);
			end
		end
	end
end

local function SetToyByItemID_Hook(self, itemID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, link = LibFroznFunctions:GetItemFromTooltip(self);

		if (link) then
			local linkType, _itemID = link:match("H?(%a+):(%d+)");

			if (_itemID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.item(self, link, linkType, _itemID);
				ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, _itemID);
			end
		end
	end
end

local function SetGlyph_Hook(self, socketID, talentGroup)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local enabled, glyphType, glyphIndex, glyphSpellID, iconFile, glyphID = GetGlyphSocketInfo(socketID, talentGroup);

		if (glyphID) then
			local name, _glyphType, isKnown, icon, spellID, link = C_GlyphInfo.GetGlyphInfoByID(glyphID);

			if (link) then
				local linkType, _unknown, _glyphID = link:match("H?(%a+):(%d+):(%d+)");

				if (_glyphID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.glyph(self, link, linkType, _unknown, _glyphID);
				end
			end
		end
	end
end

local function SetGlyphByID_Hook(self, glyphID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, glyphType, isKnown, icon, spellID, link = C_GlyphInfo.GetGlyphInfoByID(glyphID);

		if (link) then
			local linkType, _unknown, _glyphID = link:match("H?(%a+):(%d+):(%d+)");

			if (_glyphID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.glyph(self, link, linkType, _unknown, _glyphID);
			end
		end
	end
end

local function SetLFGDungeonReward_Hook(self, dungeonID, rewardIndex)

	if (cfg.if_enable) and (not tipDataAdded[self]) and (self:IsShown()) then
		local name, texture, numItems, isBonusReward, rewardType, rewardID, quality = GetLFGDungeonRewardInfo(dungeonID, rewardIndex);

		if (rewardID) then
			if (rewardType == "item") then
				local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(rewardID);

				if (itemLink) then
					local linkType, itemID = itemLink:match("H?(%a+):(%d+)");

					if (itemID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.item(self, itemLink, linkType, itemID);
					end
				end
			elseif (rewardType == "currency") then
				local link = C_CurrencyInfo_GetCurrencyLink(rewardID, numItems);

				if (link) then
					local linkType, currencyID, quantity = link:match("H?(%a+):(%d+):(%d+)");

					if (currencyID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.currency(self, link, linkType, currencyID, quantity);
					end
				end
			end
		end
	end
end

local function SetLFGDungeonShortageReward_Hook(self, dungeonID, rewardArg, rewardIndex)

	if (cfg.if_enable) and (not tipDataAdded[self]) and (self:IsShown()) then
		local name, texture, numItems, isBonusReward, rewardType, rewardID, quality = GetLFGDungeonShortageRewardInfo(dungeonID, rewardArg, rewardIndex);

		if (rewardID) then
			if (rewardType == "item") then
				local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(rewardID);

				if (itemLink) then
					local linkType, itemID = itemLink:match("H?(%a+):(%d+)");

					if (itemID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.item(self, itemLink, linkType, itemID);
					end
				end
			elseif (rewardType == "currency") then
				local link = C_CurrencyInfo_GetCurrencyLink(rewardID, numItems);

				if (link) then
					local linkType, currencyID, quantity = link:match("H?(%a+):(%d+):(%d+)");

					if (currencyID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.currency(self, link, linkType, currencyID, quantity);
					end
				end
			end
		end
	end
end

local function SetCurrencyByID_Hook(self, currencyID, quantity)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_CurrencyInfo_GetCurrencyLink(currencyID, quantity);

		if (link) then
			local linkType, _currencyID, _quantity = link:match("H?(%a+):(%d+):(%d+)");

			if (_currencyID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.currency(self, link, linkType, _currencyID, _quantity);
			end
		end
	end
end

local function SetCurrencyToken_Hook(self, currencyIndex)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_CurrencyInfo.GetCurrencyListLink(currencyIndex);

		if (link) then
			local linkType, currencyID, quantity = link:match("H?(%a+):(%d+):(%d+)");

			if (currencyID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.currency(self, link, linkType, currencyID, quantity);
			end
		end
	end
end

local function SetCurrencyTokenByID_Hook(self, currencyID)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_CurrencyInfo_GetCurrencyLink(currencyID);

		if (link) then
			local linkType, _currencyID, quantity = link:match("H?(%a+):(%d+):(%d+)");

			if (_currencyID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.currency(self, link, linkType, _currencyID, quantity);
			end
		end
	end
end

local function SetConduit_Hook(self, conduitID, conduitRank)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_Soulbinds.GetConduitHyperlink(conduitID, conduitRank);

		if (link) then
			local linkType, _conduitID, _conduitRank = link:match("H?(%a+):(%d+):(%d+)");

			if (_conduitID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.conduit(self, link, linkType, _conduitID, _conduitRank);
			end
		end
	end
end

local function SetAzeriteEssence_Hook(self, essenceID, essenceRank)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = C_AzeriteEssence.GetEssenceHyperlink(essenceID, essenceRank);

		if (link) then
			local linkType, _essenceID, _essenceRank = link:match("H?(%a+):(%d+):(%d+)");

			if (_essenceID) then
				tipDataAdded[self] = linkType;
				LinkTypeFuncs.azessence(self, link, linkType, _essenceID, _essenceRank);
				ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, _essenceID, _essenceRank);
			end
		end
	end
end

local function SetAzeriteEssenceSlot_Hook(self, slot)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local milestones = C_AzeriteEssence.GetMilestones();

		for i, milestoneInfo in ipairs(milestones) do
			if (milestoneInfo.slot == slot) then
				if (not milestoneInfo.unlocked) then
					break;
				end

				local milestoneID = milestoneInfo.ID;
				local essenceID = C_AzeriteEssence.GetMilestoneEssence(milestoneID);
				local essenceInfo = C_AzeriteEssence.GetEssenceInfo(essenceID);
				local essenceRank = essenceInfo.rank;
				local link = C_AzeriteEssence.GetEssenceHyperlink(essenceID, essenceRank);

				if (link) then
					local linkType, _essenceID, _essenceRank = link:match("H?(%a+):(%d+):(%d+)");

					if (_essenceID) then
						tipDataAdded[self] = linkType;
						LinkTypeFuncs.azessence(self, link, linkType, _essenceID, _essenceRank);
						ttif:ApplyWorkaroundForFirstMouseover(self, false, nil, link, linkType, _essenceID, _essenceRank);
					end
				end

				break;
			end
		end
	end
end

local function BPTT_Show_Hook(speciesID, level, breedQuality, maxHealth, power, speed, customName)

	if (cfg.if_enable) and (not tipDataAdded[bptt]) and (bptt:IsShown()) then
		local speciesName, speciesIcon, petType, creatureID, tooltipSource, tooltipDescription, isWild, canBattle, isTradeable, isUnique, obtainable, displayID = C_PetJournal.GetPetInfoBySpeciesID(speciesID);
		tipDataAdded[bptt] = "battlepet";
		LinkTypeFuncs.battlepet(bptt, nil, "battlepet", speciesID, level, breedQuality, maxHealth, power, speed, nil, displayID, canBattle);
	end
end

local function PBUTT_UpdateForUnit_Hook(self, petOwner, petIndex)

	if (cfg.if_enable) and (not tipDataAdded[pbputt]) and (pbputt:IsShown()) then
		if (not petOwner) or (not petIndex) then
			return;
		end

		if (petIndex > C_PetBattles.GetNumPets(petOwner)) then
			return;
		end

		local speciesID = C_PetBattles.GetPetSpeciesID(petOwner, petIndex);

		if (speciesID) then
			local level = C_PetBattles.GetLevel(petOwner, petIndex);
			local breedQuality = C_PetBattles.GetBreedQuality(petOwner, petIndex);
			local maxHealth = C_PetBattles.GetMaxHealth(petOwner, petIndex);
			local power = C_PetBattles.GetPower(petOwner, petIndex);
			local speed = C_PetBattles.GetSpeed(petOwner, petIndex);
			local displayID = C_PetBattles.GetDisplayID(petOwner, petIndex);
			tipDataAdded[pbputt] = "battlepet";
			LinkTypeFuncs.battlepet(pbputt, nil, "battlepet", speciesID, level, breedQuality, maxHealth, power, speed, nil, displayID, true);
		end
	end
end

local function FBP_Show_Hook(speciesID, level, breedQuality, maxHealth, power, speed, customName, petID)

	if (cfg.if_enable) and (not tipDataAdded[fbptt]) and (fbptt:IsShown()) then
		local speciesName, speciesIcon, petType, creatureID, tooltipSource, tooltipDescription, isWild, canBattle, isTradeable, isUnique, obtainable, displayID = C_PetJournal.GetPetInfoBySpeciesID(speciesID);
		tipDataAdded[fbptt] = "battlepet";
		LinkTypeFuncs.battlepet(fbptt, nil, "battlepet", speciesID, level, breedQuality, maxHealth, power, speed, fbptt.battlePetID, displayID, canBattle);
	end
end

local function PJ_ShowAbilityTooltip_Hook(self, abilityID, speciesID, petID, additionalText)

	if (cfg.if_enable) and (not tipDataAdded[pjpatt]) and (pjpatt:IsShown()) then
		tipDataAdded[pjpatt] = "battlePetAbil";
		LinkTypeFuncs.battlePetAbil(pjpatt, nil, "battlePetAbil", false, abilityID, speciesID, petID, additionalText);
	end
end

local function PJ_ShowAbilityCompareTooltip_Hook(abilityID1, abilityID2, speciesID, petID)

	if (cfg.if_enable) then
		if (not tipDataAdded[pjpatt]) and (pjpatt:IsShown()) then
			tipDataAdded[pjpatt] = "battlePetAbil";
			LinkTypeFuncs.battlePetAbil(pjpatt, nil, "battlePetAbil", false, abilityID1, speciesID, petID, nil);
		end

		if (not tipDataAdded[pjsatt]) and (pjsatt:IsShown()) then
			tipDataAdded[pjsatt] = "battlePetAbil";
			LinkTypeFuncs.battlePetAbil(pjsatt, nil, "battlePetAbil", false, abilityID2, speciesID, petID, nil);
		end
	end
end

local function SPBATT_SetAbility_Hook(self, abilityInfo, additionalText)

	if (cfg.if_enable) and (not tipDataAdded[pbpatt]) and (self == pbpatt) then
		local abilityID = abilityInfo:GetAbilityID();

		if (not abilityID) then
			return;
		end

		local speciesID;
		local petOwner, petIndex = abilityInfo.petOwner, abilityInfo.petIndex;

		if (petOwner) and (petIndex) and (petIndex > C_PetBattles.GetNumPets(petOwner)) then
			speciesID = C_PetBattles.GetPetSpeciesID(petOwner, petIndex);
		end

		tipDataAdded[pbpatt] = "battlePetAbil";
		PATT_EJTT_OnShow_Hook(self);
		LinkTypeFuncs.battlePetAbil(pbpatt, nil, "battlePetAbil", true, abilityID, speciesID, nil, additionalText);
	end
end

local function FPBA_Show_Hook(abilityID, maxHealth, power, speed)

	if (cfg.if_enable) and (fpbatt:IsShown()) then
		if (tipDataAdded[fpbatt]) then
			PATT_EJTT_OnShow_Hook(fpbatt);
		end

		tipDataAdded[fpbatt] = "battlePetAbil";
		LinkTypeFuncs.battlePetAbil(fpbatt, nil, "battlePetAbil", false, abilityID, nil, nil, nil);
	end
end

local function OnTooltipSetUnit(self, ...)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local _, unitID = LibFroznFunctions:GetUnitFromTooltip(self);

		if (unitID) then
			tipDataAdded[self] = "unit";
			LinkTypeFuncs.unit(self, nil, "unit", unitID, nil);
		end
	end
end

local function OnTooltipSetItem(self, ...)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, link = LibFroznFunctions:GetItemFromTooltip(self);

		if (link) then
			local linkType, itemID = link:match("H?(%a+):(%d+)");

			if (itemID) then
				tipDataAdded[self] = linkType;

				if (linkType == "keystone") then
					local refString = link:match("|H([^|]+)|h") or link;
					LinkTypeFuncs.keystone(self, link, (":"):split(refString));
				else
					LinkTypeFuncs.item(self, link, linkType, itemID);
				end
			end
		end
	end

	if (self.CompareHeader) and
		((cfg.if_modifyShoppingTooltipCH == "alwaysHideCH") or
			(cfg.if_modifyShoppingTooltipCH == "hideCHIfIcon") and (self.ttIcon) and (self.ttIcon:IsShown())) then
		self.CompareHeader:Hide();
	end
end

local function OnTooltipSetSpell(self, ...)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local name, id = LibFroznFunctions:GetSpellFromTooltip(self);

		if (id) then
			local link = LibFroznFunctions:GetSpellLink(id);

			if (link) and (not LibFroznFunctions:IsSecretValue(link)) then
				local linkType, spellID = link:match("H?(%a+):(%d+)");

				if (spellID) then
					tipDataAdded[self] = linkType;
					LinkTypeFuncs.spell(self, false, nil, link, linkType, spellID);
				end
			end
		end
	end
end

local function QMLTB_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local info = C_QuestLog.GetInfo(self.questLogIndex);
		local questID = info.questID;
		local link = GetQuestLink(questID);

		if (link) then
			local level = link:match("H?%a+:%d+:(%d+)");
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, level);
		else
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, nil);
		end

		tipDataAdded[gtt] = "quest";
	end
end

local function TPOI_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local questID = self.questID;
		local link = GetQuestLink(questID);

		if (link) then
			local level = link:match("H?%a+:%d+:(%d+)");
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, level);
		else
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, nil);
		end

		tipDataAdded[gtt] = "quest";
	end
end

local function QPM_OnMouseEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local questID = self.questID;
		local link = GetQuestLink(questID);

		if (link) then
			local level = link:match("H?%a+:%d+:(%d+)");
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, level);
		else
			LinkTypeFuncs.quest(gtt, nil, "quest", questID, nil);
		end

		tipDataAdded[gtt] = "quest";
	end
end

local function QBPM_UpdateTooltip_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) then
		local mouseX, mouseY = self:GetMap():GetNormalizedCursorPosition();
		local questID, numPOITooltips = self:UpdateMouseOverTooltip(mouseX, mouseY);

		if (questID) then
			local link = GetQuestLink(questID);

			if (link) then
				local level = link:match("H?%a+:%d+:(%d+)");
				LinkTypeFuncs.quest(gtt, nil, "quest", questID, level);
			else
				LinkTypeFuncs.quest(gtt, nil, "quest", questID, nil);
			end

			tipDataAdded[gtt] = "quest";
		end
	end
end

local function RPBM_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local runeforgePowerID = self:GetPowerID();

		if (runeforgePowerID) then
			tipDataAdded[gtt] = "runeforgePower";
			CustomTypeFuncs.runeforgePower(gtt, nil, "runeforgePower", runeforgePowerID);
		end
	end
end

local function GTT_AddQuestRewardsToTooltip_Hook(self, questID, style)

	if (cfg.if_enable) and (not tipDataAdded[self]) then
		local link = GetQuestLink(questID);

		if (link) then
			local level = link:match("H?%a+:%d+:(%d+)");
			LinkTypeFuncs.quest(self, nil, "quest", questID, level);
		else
			LinkTypeFuncs.quest(self, nil, "quest", questID, nil);
		end

		tipDataAdded[self] = "quest";
	end
end

local function EITT_SetItemByID_Hook(self, id, count)
	local targetTooltip = self.Tooltip;

	if (cfg.if_enable) and (not tipDataAdded[targetTooltip]) and (not targetTooltip:IsForbidden()) and (targetTooltip:IsShown()) then
		local itemID = id;

		if (itemID) then
			local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);

			if (itemLink) then
				local linkType, _itemID = itemLink:match("H?(%a+):(%d+)");

				if (_itemID) then
					tipDataAdded[targetTooltip] = linkType;
					LinkTypeFuncs.item(targetTooltip, itemLink, linkType, _itemID);
				end
			end
		end
	end
end

local function EITT_SetItemByQuestReward_Hook(self, questLogIndex, questID, rewardType, showCollectionText)
	local targetTooltip = self.Tooltip;

	if (cfg.if_enable) and (not tipDataAdded[targetTooltip]) and (not targetTooltip:IsForbidden()) and (targetTooltip:IsShown()) then
		if (not questLogIndex) then
			return
		end

		rewardType = (rewardType or "reward");
		local getterFunc;

		if (rewardType == "choice") then
			getterFunc = GetQuestLogChoiceInfo;
		else
			getterFunc = GetQuestLogRewardInfo;
		end

		local name, texture, numItems, quality, isUsable, itemID = getterFunc(questLogIndex, questID);

		if (itemID) and (name) and (texture) then
			local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);

			if (itemLink) then
				local linkType, itemID = itemLink:match("H?(%a+):(%d+)");

				if (itemID) then
					tipDataAdded[targetTooltip] = linkType;
					LinkTypeFuncs.item(targetTooltip, itemLink, linkType, itemID);
				end
			end
		end
	end
end

local function EITT_SetSpellByQuestReward_Hook(self, rewardIndex, questID)
	local targetTooltip = self.Tooltip;

	if (cfg.if_enable) and (not tipDataAdded[targetTooltip]) and (not targetTooltip:IsForbidden()) and (targetTooltip:IsShown()) then
		local texture, name, isTradeskillSpell, isSpellLearned, hideSpellLearnText, isBoostSpell, garrFollowerID, genericUnlock, spellID = GetQuestLogRewardSpell(rewardIndex, questID);

		if (name) and (texture) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[targetTooltip] = linkType;
					LinkTypeFuncs.spell(targetTooltip, false, nil, link, linkType, _spellID);
				end
			end
		end
	end
end

local function EITT_SetSpellWithTextureByID_Hook(self, spellID, texture)
	local targetTooltip = self.Tooltip;

	if (cfg.if_enable) and (not tipDataAdded[targetTooltip]) and (not targetTooltip:IsForbidden()) and (targetTooltip:IsShown()) then
		if (texture) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[targetTooltip] = linkType;
					LinkTypeFuncs.spell(targetTooltip, false, nil, link, linkType, _spellID);
				end
			end
		end
	end
end

local function EITT_SetCurrencyByID_Hook(self, currencyID, quantity)
	local targetTooltip = self.Tooltip;

	if (cfg.if_enable) and (not tipDataAdded[targetTooltip]) and (not targetTooltip:IsForbidden()) and (targetTooltip:IsShown()) then
		local link = C_CurrencyInfo_GetCurrencyLink(currencyID, quantity);

		if (link) then
			local linkType, _currencyID, _quantity = link:match("H?(%a+):(%d+):(%d+)");

			if (_currencyID) then
				tipDataAdded[targetTooltip] = linkType;
				LinkTypeFuncs.currency(targetTooltip, link, linkType, _currencyID, _quantity);
			end
		end
	end
end

local function DUODSM_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		if (not self.transmogID) then
			return;
		end

		if (self.item) then
			local itemID = self.item.itemID;

			if (itemID) then
				local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);

				if (itemLink) then
					local linkType, _itemID = itemLink:match("H?(%a+):(%d+)");

					if (_itemID) then
						tipDataAdded[gtt] = linkType;
						LinkTypeFuncs.item(gtt, itemLink, linkType, _itemID);
					end
				end
			end
		else
			local illusionID = self.transmogID;
			local name, hyperlink, sourceText = C_TransmogCollection.GetIllusionStrings(illusionID);

			if (hyperlink) then
				local linkType, illusionID = hyperlink:match("H?(%a+):(%d+)");

				if (illusionID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.transmogillusion(gtt, hyperlink, linkType, illusionID);
				end
			end
		end
	end
end

local function TDM_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) then
		local spellID = self:GetSpellID();

		if (spellID) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.spell(gtt, false, nil, link, linkType, _spellID);
				end
			end
		end
	end
end

local function TEM_ShowCurrencyTooltip_Hook(self)

	if (cfg.if_enable) and (gtt:IsShown()) then
		local hideClickForSettingsTextInCurrencyTip = (cfg.if_hideClickForSettingsTextInCurrencyTip) and (LibFroznFunctions.hasWoWFlavor.clickForSettingsTextInCurrencyTip) and (CURRENCY_BUTTON_TOOLTIP_CLICK_INSTRUCTION);

		if (hideClickForSettingsTextInCurrencyTip) then
			for i = 2, gtt:NumLines() do
				local gttLine = _G["GameTooltipTextLeft" .. i];
				local gttLineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(gttLine, true);

				if (type(gttLineText) == "string") then
					local isGttLineTextCurrencyButtonTooltipClickInstruction = (hideClickForSettingsTextInCurrencyTip) and (gttLineText == CURRENCY_BUTTON_TOOLTIP_CLICK_INSTRUCTION);

					if (isGttLineTextCurrencyButtonTooltipClickInstruction) then
						gttLine:SetText(nil);

						if (isGttLineTextCurrencyButtonTooltipClickInstruction) and (i > 1) then
							_G["GameTooltipTextLeft" .. (i - 1)]:SetText(nil);
						end

						gtt:Show();
						break;
					end
				end
			end
		end
	end
end

local function PCPCTM_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local spellID = (self.optionInfo and self.optionInfo.spellID);

		if (spellID) then
			local link = LibFroznFunctions:GetSpellLink(spellID);

			if (link) then
				local linkType, _spellID = link:match("H?(%a+):(%d+)");

				if (_spellID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.spell(gtt, false, nil, link, linkType, _spellID);
				end
			end
		end
	end
end

local function HFBFB_OnEnter(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) then
		tipDataAdded[gtt] = "pvpEnlistmentBonus";
		CustomTypeFuncs.pvpEnlistmentBonus(gtt, nil, "pvpEnlistmentBonus");
	end
end

local function AJR_OnEnter_Hook(self)

	if (cfg.if_enable) and (ejtt:IsShown()) then
		local rewardData = self.data;

		if (rewardData) then
			if (rewardData.currencyType) or (rewardData.itemLink) then
				if (tipDataAdded[ejtt]) then
					PATT_EJTT_OnShow_Hook(ejtt);
				end
			end

			if (rewardData.currencyType) then
				local currencyLink = C_CurrencyInfo_GetCurrencyLink(rewardData.currencyType, rewardData.currencyQuantity)

				if (currencyLink) then
					local linkType, currencyID, quantity = currencyLink:match("H?(%a+):(%d+):(%d+)");

					if (currencyID) then
						tipDataAdded[ejtt] = linkType;
						LinkTypeFuncs.currency(ejtt, currencyLink, linkType, currencyID, quantity);
					end
				end
			end

			if (rewardData.itemLink) then
				local linkType, itemID = rewardData.itemLink:match("H?(%a+):(%d+)");

				if (itemID) then
					tipDataAdded[ejtt] = linkType;
					LinkTypeFuncs.item(ejtt, rewardData.itemLink, linkType, itemID);
				end
			end
		end
	end
end

local function GNB_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local newsType = self.newsType;

		if (newsType == NEWS_PLAYER_ACHIEVEMENT or newsType == NEWS_GUILD_ACHIEVEMENT) then
			local achievementID = self.id;
			local link = GetAchievementLink(achievementID);
			local refString = link:match("|H([^|]+)|h") or link;
			tipDataAdded[gtt] = "achievement";
			LinkTypeFuncs.achievement(gtt, refString, (":"):split(refString));
		end
	end
end

local function GIFC_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		tipDataAdded[gtt] = "guildChallenge";
		CustomTypeFuncs.guildChallenge(gtt, nil, "guildChallenge");
	end
end

local function WCFICF_RefreshAppearanceTooltip_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local itemsCollectionFrame = self;
		local wardrobeCollectionFrame = itemsCollectionFrame:GetParent();

		if (wardrobeCollectionFrame.tooltipSourceIndex) then
			local sources = CollectionWardrobeUtil.GetSortedAppearanceSources(self.tooltipVisualID, itemsCollectionFrame:GetActiveCategory(), itemsCollectionFrame.transmogLocation);

			if (#sources > 0) then
				local index = CollectionWardrobeUtil.GetValidIndexForNumSources(wardrobeCollectionFrame.tooltipSourceIndex, #sources);
				local source = sources[index];

				if (source) then
					local sourceID = source.sourceID;
					tipDataAdded[gtt] = "transmogappearance";
					LinkTypeFuncs.transmogappearance(gtt, nil, "transmogappearance", sourceID);
				end
			end
		end
	end
end

local function WCFICFM_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local itemsCollectionFrame = self:GetParent();

		if (itemsCollectionFrame.transmogLocation:IsIllusion()) then
			local illusionID = self.visualInfo.sourceID;
			local name, hyperlink, sourceText = C_TransmogCollection.GetIllusionStrings(illusionID);

			if (hyperlink) then
				local linkType, illusionID = hyperlink:match("H?(%a+):(%d+)");

				if (illusionID) then
					tipDataAdded[gtt] = linkType;
					LinkTypeFuncs.transmogillusion(gtt, hyperlink, linkType, illusionID);
				end
			end
		end
	end
end

local function WCFSCF_RefreshAppearanceTooltip_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local setID = self:GetSelectedSetID();
		local sourceID = self.tooltipPrimarySourceID;
		local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
		local slot = C_Transmog.GetSlotForInventoryType(sourceInfo.invType);
		local sources = C_TransmogSets.GetSourcesForSlot(setID, slot);

		if (#sources == 0) then
			tinsert(sources, sourceInfo);
		end

		CollectionWardrobeUtil.SortSources(sources, sourceInfo.visualID, sourceID);
		local wardrobeCollectionFrame = self:GetParent();
		local selectedIndex = wardrobeCollectionFrame.tooltipSourceIndex;

		if (selectedIndex) then
			local index = CollectionWardrobeUtil.GetValidIndexForNumSources(selectedIndex, #sources);
			local _sourceID = sources[index].sourceID;
			tipDataAdded[gtt] = "transmogappearance";
			LinkTypeFuncs.transmogappearance(gtt, nil, "transmogappearance", _sourceID);
		end
	end
end

local function WCFSTFM_RefreshTooltip_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local setID = self.setID;

		if (setID) then
			tipDataAdded[gtt] = "transmogset";
			LinkTypeFuncs.transmogset(gtt, nil, "transmogset", setID);
		end
	end
end

local function AFAOMA_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) then
		local parent = self:GetParent();

		if (parent) then
			local achievementID = parent.id;

			repeat
				local _achievementID, name, points, completed, month, day, year, description, flags, icon, rewardText, isGuild, wasEarnedByMe, earnedBy, isStatistic = GetAchievementInfo(achievementID);

				if (name == self.name) and (description == self.desc) then
					local link = GetAchievementLink(achievementID);
					local refString = link:match("|H([^|]+)|h") or link;
					tipDataAdded[gtt] = "achievement";
					LinkTypeFuncs.achievement(gtt, refString, (":"):split(refString));
					break;
				end

				achievementID = GetPreviousAchievement(achievementID);
			until (not achievementID);
		end
	end
end

local function WQTT_OnEnter_Hook(self)

	if (cfg.if_enable) and (not tipDataAdded[gtt]) and (gtt:IsShown()) then
		local questID = self.questID;

		if (questID) then
			local link = GetQuestLink(questID);

			if (link) then
				local level = link:match("H?%a+:%d+:(%d+)");
				LinkTypeFuncs.quest(gtt, nil, "quest", questID, level);
			else
				LinkTypeFuncs.quest(gtt, nil, "quest", questID, nil);
			end

			tipDataAdded[gtt] = "quest";
		end
	end
end

local function OnTooltipCleared(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function EITT_Clear_Hook(self)
	local targetTooltip = self.Tooltip;
	tipDataAdded[targetTooltip] = nil;
end

local function BPTT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function PBPUTT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function FBPTT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function PATT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function FPBATT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function EJTT_OnHide_Hook(self)
	tipDataAdded[self] = nil;

	if (self.ttSetIconTextureAndText) then
		self:ttSetIconTextureAndText();
	end
end

local function applyHooksToTipsForFrames(tip, tipName)
	local tipHooked = false;

	if (tipName == "BattlePetTooltip") then
		hooksecurefunc("BattlePetToolTip_Show", BPTT_Show_Hook);
		tip:HookScript("OnHide", BPTT_OnHide_Hook);
		tipHooked = true;
	elseif (tipName == "PetBattlePrimaryUnitTooltip") then
		hooksecurefunc("PetBattleUnitTooltip_UpdateForUnit", PBUTT_UpdateForUnit_Hook);
		tip:HookScript("OnHide", PBPUTT_OnHide_Hook);
		tip:HookScript("OnLoad", PATT_EJTT_OnLoad_Hook);
		tip:HookScript("OnShow", PATT_EJTT_OnShow_Hook);

		if (tip.weakToTextures) then
			PATT_EJTT_OnLoad_Hook(tip);
		end

		tipHooked = true;
	elseif (tipName == "FloatingBattlePetTooltip") then
		hooksecurefunc("FloatingBattlePet_Show", FBP_Show_Hook);
		tip:HookScript("OnHide", FBPTT_OnHide_Hook);
		tipHooked = true;
	elseif (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Collections")) and ((tipName == "PetJournalPrimaryAbilityTooltip") or (tipName == "PetJournalSecondaryAbilityTooltip")) then
		if (tipName == "PetJournalPrimaryAbilityTooltip") then
			hooksecurefunc("PetJournal_ShowAbilityTooltip", PJ_ShowAbilityTooltip_Hook);
			hooksecurefunc("PetJournal_ShowAbilityCompareTooltip", PJ_ShowAbilityCompareTooltip_Hook);
		end

		tip:HookScript("OnHide", PATT_OnHide_Hook);
		tip:HookScript("OnLoad", PATT_EJTT_OnLoad_Hook);
		tip:HookScript("OnShow", PATT_EJTT_OnShow_Hook);

		if (tip.strongAgainstTextures) then
			PATT_EJTT_OnLoad_Hook(tip);
		end

		tipHooked = true;
	elseif (tipName == "PetBattlePrimaryAbilityTooltip") then
		hooksecurefunc("SharedPetBattleAbilityTooltip_SetAbility", SPBATT_SetAbility_Hook);
		tip:HookScript("OnHide", PATT_OnHide_Hook);
		tip:HookScript("OnLoad", PATT_EJTT_OnLoad_Hook);

		if (tip.strongAgainstTextures) then
			PATT_EJTT_OnLoad_Hook(tip);
		end

		tipHooked = true;
	elseif (tipName == "FloatingPetBattleAbilityTooltip") then
		LibFroznFunctions:HookSecureFuncIfExists("FloatingPetBattleAbility_Show", FPBA_Show_Hook);
		tip:HookScript("OnHide", FPBATT_OnHide_Hook);
		tip:HookScript("OnLoad", PATT_EJTT_OnLoad_Hook);
		tip:HookScript("OnShow", PATT_EJTT_OnShow_Hook);

		if (tip.strongAgainstTextures) then
			PATT_EJTT_OnLoad_Hook(tip);
		end

		tipHooked = true;
	elseif (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_EncounterJournal")) and (tipName == "EncounterJournalTooltip") then
		hooksecurefunc("AdventureJournal_Reward_OnEnter", AJR_OnEnter_Hook);
		tip:HookScript("OnHide", EJTT_OnHide_Hook);
		tip:HookScript("OnLoad", PATT_EJTT_OnLoad_Hook);
		tip:HookScript("OnShow", PATT_EJTT_OnShow_Hook);

		if (tip.headerText) then
			PATT_EJTT_OnLoad_Hook(tip);
		end
	end

	return tipHooked;
end

function ttif:ApplyHooksToTips(tips, resolveGlobalNamedObjects, addToTipsToModify)

	if (resolveGlobalNamedObjects) then
		ResolveGlobalNamedObjects(tips);
	end

	for index, tip in ipairs(tips) do
		if (type(tip) == "table") and (type(tip.GetObjectType) == "function") then
			local tipName = tip:GetName();
			local tipHooked = false;

			if (addToTipsToModify) then
				tinsert(tipsToModify, tip);
			end

			if (tip:GetObjectType() == "GameTooltip") then
				hooksecurefunc(tip, "SetHyperlink", function(self, ...)
					ttif:SetHyperlink_Hook(self, ...)
				end);

				hooksecurefunc(tip, "SetUnitAura", function(self, ...)
					SetUnitAura_Hook(self, nil, ...);
				end);

				hooksecurefunc(tip, "SetUnitBuff", function(self, ...)
					SetUnitAura_Hook(self, LFF_AURA_FILTERS.Helpful, ...);
				end);

				hooksecurefunc(tip, "SetUnitDebuff", function(self, ...)
					SetUnitAura_Hook(self, LFF_AURA_FILTERS.Harmful, ...);
				end);

				hooksecurefunc(tip, "SetAction", SetAction_Hook);
				hooksecurefunc(tip, "SetSpellBookItem", SetSpellBookItem_Hook);
				hooksecurefunc(tip, "SetPetAction", SetPetAction_Hook);
				hooksecurefunc(tip, "SetQuestItem", SetQuestItem_Hook);
				hooksecurefunc(tip, "SetQuestLogItem", SetQuestLogItem_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetCurrencyToken", SetCurrencyToken_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetCurrencyTokenByID", SetCurrencyTokenByID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetQuestCurrency", SetQuestCurrency_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetQuestLogCurrency", SetQuestLogCurrency_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetCompanionPet", SetCompanionPet_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetMountBySpellID", SetMountBySpellID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetToyByItemID", SetToyByItemID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetGlyph", SetGlyph_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetGlyphByID", SetGlyphByID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetLFGDungeonReward", SetLFGDungeonReward_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetLFGDungeonShortageReward", SetLFGDungeonShortageReward_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetConduit", SetConduit_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetEnhancedConduit", SetConduit_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetAzeriteEssence", SetAzeriteEssence_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetAzeriteEssenceSlot", SetAzeriteEssenceSlot_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetCurrencyByID", SetCurrencyByID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetQuestPartyProgress", SetQuestPartyProgress_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitBuffByAuraInstanceID", SetUnitAuraByAuraInstanceID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitDebuffByAuraInstanceID", SetUnitAuraByAuraInstanceID_Hook);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitAuraByAuraInstanceID", SetUnitAuraByAuraInstanceID_Hook);
				LibFroznFunctions:HookScriptOnTooltipSetUnit(tip, OnTooltipSetUnit);
				LibFroznFunctions:HookScriptOnTooltipSetItem(tip, OnTooltipSetItem);
				LibFroznFunctions:HookScriptOnTooltipSetSpell(tip, OnTooltipSetSpell);
				tip:HookScript("OnTooltipCleared", OnTooltipCleared);

				if (tipName == "GameTooltip") then
					hooksecurefunc(QuestPinMixin, "OnMouseEnter", QPM_OnMouseEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists(StorylineQuestPinMixin, "OnMouseEnter", QPM_OnMouseEnter_Hook);

					for pin in WorldMapFrame:EnumeratePinsByTemplate("QuestBlobPinTemplate") do
						hooksecurefunc(pin, "UpdateTooltip", QBPM_UpdateTooltip_Hook);
					end

					hooksecurefunc("GameTooltip_AddQuestRewardsToTooltip", GTT_AddQuestRewardsToTooltip_Hook);
					hooksecurefunc("EmbeddedItemTooltip_SetItemByID", EITT_SetItemByID_Hook);
					hooksecurefunc("EmbeddedItemTooltip_SetItemByQuestReward", EITT_SetItemByQuestReward_Hook);
					LibFroznFunctions:HookSecureFuncIfExists("EmbeddedItemTooltip_SetSpellByQuestReward", EITT_SetSpellByQuestReward_Hook);
					hooksecurefunc("EmbeddedItemTooltip_SetCurrencyByID", EITT_SetCurrencyByID_Hook);
					hooksecurefunc("EmbeddedItemTooltip_Clear", EITT_Clear_Hook);
					LibFroznFunctions:HookSecureFuncIfExists("QuestMapLogTitleButton_OnEnter", QMLTB_OnEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists("TaskPOI_OnEnter", TPOI_OnEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists("EmbeddedItemTooltip_SetSpellWithTextureByID", EITT_SetSpellWithTextureByID_Hook);
					LibFroznFunctions:HookSecureFuncIfExists(RuneforgePowerBaseMixin, "OnEnter", RPBM_OnEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists(DressUpOutfitDetailsSlotMixin, "OnEnter", DUODSM_OnEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists(TalentDisplayMixin, "OnEnter", TDM_OnEnter_Hook);
					LibFroznFunctions:HookSecureFuncIfExists(TokenEntryMixin, "ShowCurrencyTooltip", TEM_ShowCurrencyTooltip_Hook);
				end

				tipHooked = true;
			else
				if (tip:GetObjectType() == "Frame") then
					tipHooked = applyHooksToTipsForFrames(tip, tipName);
				end
			end

			if (tipHooked) then
				if (tipsToAddIcon[tipName]) then
					self:CreateTooltipIcon(tip);
				end
			end
		end
	end
end

local CFGDFIChooked = {};

function ttif:ApplyHooksToCFGDFI()
	local numChallenges = GetNumGuildChallenges();

	for i = 1, numChallenges do
		local frame = CommunitiesFrameGuildDetailsFrameInfo.Challenges[i];

		if (frame) and (not CFGDFIChooked[frame]) then
			frame:HookScript("OnEnter", GIFC_OnEnter_Hook);
			CFGDFIChooked[frame] = true;
		end
	end
end

local GIFIChooked = {};

function ttif:ApplyHooksToGIFIC()
	local numChallenges = GetNumGuildChallenges();

	for i = 1, numChallenges do
		local index, current, max = GetGuildChallengeInfo(i);
		local frame = _G["GuildInfoFrameInfoChallenge"..index];

		if (frame) and (not GIFIChooked[frame]) then
			frame:HookScript("OnEnter", GIFC_OnEnter_Hook);
			GIFIChooked[frame] = true;
		end
	end
end

function ttif:HookTips()
	self:ApplyHooksToTips(tipsToModify, true);
end

function ttif:ADDON_LOADED(event, addOnName, containsBindings)
	if (not cfg) then return end;

	if (addOnsLoaded[addOnName] == nil) or (addOnsLoaded[addOnName]) then
		return;
	end

	if (addOnName == "Blizzard_AchievementUI") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_AchievementUI")) and (not addOnsLoaded['Blizzard_AchievementUI'])) then
		if (AchievementFrameAchievementsObjectives.GetMiniAchievement) then
			local AFAOMAhooked = {};
			hooksecurefunc(AchievementFrameAchievementsObjectives, "GetMiniAchievement", function(self, index)
				local miniAchievement = self:GetElementAtIndex("MiniAchievementTemplate", self.miniAchivements, index, AchievementButton_LocalizeMiniAchievement);

				if (not AFAOMAhooked[miniAchievement]) then
					miniAchievement:HookScript("OnEnter", AFAOMA_OnEnter_Hook);
					AFAOMAhooked[miniAchievement] = true;
				end
			end);
		end

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_AchievementUI"] = true;
		end
	end

	if (addOnName == "Blizzard_Collections") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Collections")) and (not addOnsLoaded['Blizzard_Collections'])) then
		pjpatt = PetJournalPrimaryAbilityTooltip;
		pjsatt = PetJournalSecondaryAbilityTooltip;
		self:ApplyHooksToTips({
			"PetJournalPrimaryAbilityTooltip",
			"PetJournalSecondaryAbilityTooltip"
		}, true, true);
		self:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

		if (WardrobeCollectionFrame) then
			hooksecurefunc(WardrobeCollectionFrame.ItemsCollectionFrame, "RefreshAppearanceTooltip", WCFICF_RefreshAppearanceTooltip_Hook);
			local itemsCollectionFrame = WardrobeCollectionFrame.ItemsCollectionFrame;

			for i = 1, itemsCollectionFrame.PAGE_SIZE do
				local model = itemsCollectionFrame.Models[i];
				model:HookScript("OnEnter", WCFICFM_OnEnter_Hook);
			end

			hooksecurefunc(WardrobeCollectionFrame.ItemsCollectionFrame, "UpdateItems", function(self)

				if (gtt:IsShown()) then
					local itemsCollectionFrame = self;

					for i = 1, itemsCollectionFrame.PAGE_SIZE do
						local model = itemsCollectionFrame.Models[i];
						local gttOwner = gtt:GetOwner();

						if (gttOwner == model) then
							WCFICFM_OnEnter_Hook(gttOwner);
							break;
						end
					end
				end
			end);

			if (WardrobeCollectionFrame.SetsCollectionFrame) then
				hooksecurefunc(WardrobeCollectionFrame.SetsCollectionFrame, "RefreshAppearanceTooltip", WCFSCF_RefreshAppearanceTooltip_Hook);
			end

			if (WardrobeCollectionFrame.SetsTransmogFrame) then
				local setsTransmogFrame = WardrobeCollectionFrame.SetsTransmogFrame;

				for i = 1, setsTransmogFrame.PAGE_SIZE do
					local model = setsTransmogFrame.Models[i];
					hooksecurefunc(model, "RefreshTooltip", WCFSTFM_RefreshTooltip_Hook);
				end
			end
		end

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_Collections"] = true;
		end
	end

	if (addOnName == "Blizzard_Communities") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Communities")) and (not addOnsLoaded['Blizzard_Communities'])) then
		if (CommunitiesGuildNewsButton_OnEnter) then
			hooksecurefunc("CommunitiesGuildNewsButton_OnEnter", GNB_OnEnter_Hook);
		end

		if (CommunitiesGuildInfoFrame_UpdateChallenges) then
			ttif:ApplyHooksToCFGDFI();
			hooksecurefunc("CommunitiesGuildInfoFrame_UpdateChallenges", function()
				ttif:ApplyHooksToCFGDFI();
			end);
		end

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_Communities"] = true;
		end
	end

	if (addOnName == "Blizzard_EncounterJournal") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_EncounterJournal")) and (not addOnsLoaded['Blizzard_EncounterJournal'])) then
		ejtt = EncounterJournalTooltip;

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_EncounterJournal"] = true;
		end
	end

	if (addOnName == "Blizzard_GuildUI") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_GuildUI")) and (not addOnsLoaded['Blizzard_GuildUI'])) then
		hooksecurefunc("GuildNewsButton_OnEnter", GNB_OnEnter_Hook);
		ttif:ApplyHooksToGIFIC();
		hooksecurefunc("GuildInfoFrame_UpdateChallenges", function()
			ttif:ApplyHooksToGIFIC();
		end);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_GuildUI"] = true;
		end
	end

	if (addOnName == "Blizzard_PerksProgram") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_PerksProgram")) and (not addOnsLoaded['Blizzard_PerksProgram'])) then
		self:ApplyHooksToTips({
			"PerksProgramTooltip"
		}, true, true);
		self:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_PerksProgram"] = true;
		end
	end

	if (addOnName == "Blizzard_PetBattleUI") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_PetBattleUI")) and (not addOnsLoaded['Blizzard_PetBattleUI'])) then
		pbputt = PetBattlePrimaryUnitTooltip;
		pbpatt = PetBattlePrimaryAbilityTooltip;
		self:ApplyHooksToTips({
			"PetBattlePrimaryUnitTooltip",
			"PetBattlePrimaryAbilityTooltip"
		}, true, true);
		self:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_PetBattleUI"] = true;
		end
	end

	if (addOnName == "Blizzard_PlayerChoice") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_PlayerChoice")) and (not addOnsLoaded['Blizzard_PlayerChoice'])) then
		hooksecurefunc(PlayerChoicePowerChoiceTemplateMixin, "OnEnter", PCPCTM_OnEnter_Hook);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_PlayerChoice"] = true;
		end
	end

	if (addOnName == "Blizzard_PVPUI") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_PVPUI")) and (not addOnsLoaded['Blizzard_PVPUI'])) then
		if (HonorFrame) and (HonorFrame.BonusFrame) then
		local buttons = {
			HonorFrame.BonusFrame.RandomBGButton,
			HonorFrame.BonusFrame.Arena1Button,
			HonorFrame.BonusFrame.RandomEpicBGButton,
			HonorFrame.BonusFrame.BrawlButton,
			HonorFrame.BonusFrame.BrawlButton2
		};

		for i, button in pairs(buttons) do
			button.Reward.EnlistmentBonus:HookScript("OnEnter", HFBFB_OnEnter);
		end
	end

		if (addOnName == MOD_NAME) then
			addOnsLoaded["Blizzard_PVPUI"] = true;
		end
	end

	if (addOnName == "ElvUI") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("ElvUI")) and (not addOnsLoaded['ElvUI'])) then
		self:ApplyHooksToTips({
			"ElvUI_SpellBookTooltip"
		}, true, true);
		self:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["ElvUI"] = true;
		end
	end

	if (addOnName == "WorldQuestTracker") or ((addOnName == MOD_NAME) and (LibFroznFunctions:IsAddOnFinishedLoading("WorldQuestTracker")) and (not addOnsLoaded['WorldQuestTracker'])) then
		local WQTThooked = {};
		hooksecurefunc(WorldQuestTrackerAddon, "GetOrCreateTrackerWidget", function(index)
			local frame = _G["WorldQuestTracker_Tracker" .. index];

			if (frame) and (not WQTThooked[frame]) then
				frame:HookScript("OnEnter", WQTT_OnEnter_Hook);
				WQTThooked[frame] = true;
			end
		end);

		if (addOnName == MOD_NAME) then
			addOnsLoaded["WorldQuestTracker"] = true;
		end
	end

	addOnsLoaded[addOnName] = true;
	local allAddOnsLoaded = true;

	for addOn, isLoaded in pairs(addOnsLoaded) do
		if (not isLoaded) then
			allAddOnsLoaded = false;
			break;
		end
	end

	if (allAddOnsLoaded) then
		self:UnregisterEvent(event);
		self[event] = nil;
		self:UnregisterAllEvents();
		self:SetScript("OnEvent", nil);
	end
end

local function SmartIconEvaluation(tip,linkType)

	if (tip == bptt or tip == fbptt) then
		return true;
	end

	if (tip == pbputt or tip == pbpatt or tip == ejtt) then
		return false;
	end

	if (linkType == "battlePetAbil") then
		if (tip.anchoredTo and (tip.anchoredTo.icon or tip.anchoredTo.typeIcon)) then
			return false;
		end

		return true;
	end

	local owner = tip:GetOwner();

	if (not owner) then
		return false;
	elseif (linkType == "item") then
		if (owner == EquipmentFlyoutFrameButtons or owner.hasItem or owner.action or owner.icon or owner.Icon or owner.texture or owner.lootFrame or owner.ItemIcon or owner.iconTexture or
				(owner.ContentsContainer and owner.ContentsContainer.Icon) or owner.FrozenSlot) then
			return false;
		end
	elseif (linkType == "spell") then
		if (owner.action or owner.texture or owner.icon or owner.Icon or
				(owner.unit and owner.count and owner.filter)) then
			return false;
		end

		local ownerParent = owner:GetParent();

		if (ownerParent) then
			if (owner.unit and ownerParent.buffs) then
				return false;
			end

			if (owner.ActiveTexture and ownerParent.icon) then
				return false;
			end

			if (owner.spellID and ownerParent.pageMount) then
				return false;
			end

			if (ownerParent.Artwork) then
				return false;
			end
		end
	elseif (linkType == "battlepet") then
		if (owner.action or owner.icon) then
			return false;
		end

		local ownerParent = owner:GetParent();

		if (ownerParent and ownerParent.petTypeIcon and ownerParent.icon) then
			return false;
		end
	elseif (linkType == "runeforgePower") then
		if (owner.Icon) then
			return false;
		end
	elseif (linkType == "transmogillusion") then
		if (owner.Icon) then
			return false;
		end
	elseif (linkType == "conduit") then
		if (owner.Icon) then
			return false;
		end

		local ownerParent = owner:GetParent();

		if (ownerParent and ownerParent.Icon) then
			return false;
		end
	elseif (linkType == "flyout") then
		if (owner.icon) then
			return false;
		end
	elseif (linkType == "petAction") then
		if (owner.icon) then
			return false;
		end
	elseif (linkType == "azessence") then
		if (owner.Icon) then
			return false;
		end
	elseif (linkType == "currency") then
		local ownerParent = owner:GetParent();

		if (ownerParent) then
			if (ownerParent.Icon) then
				return false;
			end
		end
	end

	local ownerName = owner:GetName();

	if (ownerName) then
		if (linkType == "glyph") then
			if (_G[ownerName.."Icon"]) or (_G[ownerName.."Glyph"]) then
				return false;
			end
		elseif (_G[ownerName.."IconTexture"]) or (ownerName:match("SendMailAttachment(%d+)")) then
			return false;
		end
	end

	return true;
end

local isSettingBackdropBorderColor = false;

function ttif:SetBackdropBorderColorLocked(tip, r, g, b, a)

	if (tip:IsForbidden()) then
		return;
	end

	if (not tip.SetBackdropBorderColor) then
		return;
	end

	local aMultiplied = (a or 1) * ((cfg.tipBorderColor and cfg.tipBorderColor[4]) or 1);

	if (TipTac) then
		if (isSettingBackdropBorderColor) then
			return;
		end

		isSettingBackdropBorderColor = true;
		LibFroznFunctions:FireGroupEvent(PARENT_MOD_NAME, "SetBackdropBorderColorLocked", tip, r, g, b, aMultiplied);
		isSettingBackdropBorderColor = false;

		return;
	end

	tip:SetBackdropBorderColor(r, g, b, aMultiplied);
end

function LinkTypeFuncs:instancelock(link, linkType, guid, mapID, difficulty, defeatedEncounters)

	if (cfg.if_itemQualityBorder) then
		ttif:SetBackdropBorderColorLocked(self, INSTANCE_LOCK_LINK_COLOR:GetRGBA());
	end

	local showDifficulty = (difficulty and cfg.if_showInstanceLockDifficulty);

	if (showDifficulty) then
		local difficultyName = GetDifficultyInfo(difficulty);

		if (difficultyName) then
			self:AddLine(format("难度: %s", difficultyName), unpack(cfg.if_infoColor));
		end
	end
end

function LinkTypeFuncs:item(link, linkType, id)

	if (not link) then
		return;
	end

	local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(link);
	local refString = link:match("|H([^|]+)|h") or link;
	local splits = StringSplitIntoTable(":", refString);

	if (classID == 5) and (subClassID == 1) then
		local mapID = splits[17];
		local keystoneLevel = splits[19];
		LinkTypeFuncs.keystone(self, link, linkType, id, mapID, keystoneLevel, select(21, unpack(splits)));

		return;
	end

	if (not itemLevel) then
		local trueItemLevel = LibItemString:GetTrueItemLevel(link);

		if (trueItemLevel) then
			itemLevel = trueItemLevel;
		end
	end

	local mountID = LibFroznFunctions:GetMountFromItem(id);
	local expansionIcon = expansionID and TTIF_ExpansionIcon[expansionID];
	local expansionName = expansionID and _G["EXPANSION_NAME" .. expansionID];
	local enchantID = splits[3];
	local stackCount = (itemStackCount and itemStackCount > 1 and (itemStackCount == 0x7FFFFFFF and "#" or itemStackCount) or "");
	local outputStackCount = ttifGetOutputStackCount(stackCount);
	local showIcon = (not self.IsEmbedded) and (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or (cfg.if_smartIconsShowStackCount and outputStackCount) or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(itemTexture, outputStackCount);
	end

	local targetTooltip = self;

	if (self == ejtt) then
		targetTooltip = self.Item1.tooltip;
	end

	ttifAddStackCount(targetTooltip, outputStackCount);
	ttSetIconPoint(targetTooltip, true);

	if (not self.IsEmbedded) and (cfg.if_itemQualityBorder) then
		local quality = tonumber(itemRarity);

		if (quality) then
			local itemQualityColor = LibFroznFunctions:GetItemQualityColor(quality);
			ttif:SetBackdropBorderColorLocked(self, itemQualityColor:GetRGBA());
		end
	end

	local showLevel = (itemLevel and cfg.if_showItemLevel);
	local showId = (id and cfg.if_showItemId);
	local showMountID = (cfg.if_showMountId and mountID and (mountID ~= 0));
	local showIconID = (cfg.if_showIconId and itemTexture);
	local showExpansionIcon = (cfg.if_showExpansionIcon and expansionIcon);
	local showExpansionName = (cfg.if_showExpansionName and expansionName);
	local showItemEnchantID = (cfg.if_showItemEnchantId and enchantID and (enchantID ~= ""));
	local showItemEnchantInfo = (cfg.if_showItemEnchantInfo and enchantID and (enchantID ~= ""));
	local linePadding = 2;

	if (showLevel or showId) then
		if (showLevel) then
			local tipName, line, lineText;

			if (self == ejtt) then
				if (targetTooltip:IsShown()) then
					tipName = targetTooltip:GetName();

					for i = 2, min(targetTooltip:NumLines(), LibItemString.TOOLTIP_MAXLINE_LEVEL) do
						line = _G[tipName.."TextLeft"..i];
						lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

						if ((lineText or ""):match(ITEM_LEVEL_PLUS)) then
							line:SetText(nil);
							break;
						end
					end
				else
					for line in self.linePool:EnumerateActive() do
						lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

						if ((lineText or ""):match(ITEM_LEVEL_PLUS)) then
							local linePredecessorPoint, linePredecessorRelativeTo, linePredecessorRelativePoint, linePredecessorXOfs, linePredecessorYOfs = line:GetPoint(1);

							if (line == self.textLineAnchor) then
								self.textLineAnchor = linePredecessorRelativeTo;
							else
								for successorLine in self.linePool:EnumerateActive() do
									local successorLinePredecessorPoint, successorLinePredecessorRelativeTo, successorLinePredecessorRelativePoint, successorLinePredecessorXOfs, successorLinePredecessorYOfs = successorLine:GetPoint(1);

									if (successorLinePredecessorRelativeTo == line) then
										local successorLineNumPoints = successorLine:GetNumPoints();
										local successorLineLeftPoint, successorLineLeftRelativeTo, successorLineLeftRelativePoint, successorLineLeftXOfs, successorLineLeftYOfs = successorLine:GetPoint(2);
										local successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs;

										if (successorLineNumPoints > 2) then
											successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs = successorLine:GetPoint(3);
										end

										successorLinePredecessorRelativeTo = linePredecessorRelativeTo;
										successorLine:ClearAllPoints();
										successorLine:SetPoint(successorLinePredecessorPoint, successorLinePredecessorRelativeTo, successorLinePredecessorRelativePoint, successorLinePredecessorXOfs, successorLinePredecessorYOfs);
										successorLine:SetPoint(successorLineLeftPoint, successorLineLeftRelativeTo, successorLineLeftRelativePoint, successorLineLeftXOfs, successorLineLeftYOfs);

										if (successorLineNumPoints > 2) then
											successorLine:SetPoint(successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs);
										end

										break;
									end
								end
							end

							self:SetHeight(self:GetHeight() - line:GetHeight() - linePadding);
							line:ClearAllPoints();
							self.linePool:Release(line);
							break;
						end
					end
				end
			else
				tipName = self:GetName();

				for i = 2, min(self:NumLines(),LibItemString.TOOLTIP_MAXLINE_LEVEL) do
					line = _G[tipName.."TextLeft"..i];
					lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

					if ((lineText or ""):match(ITEM_LEVEL_PLUS)) then
						line:SetText(nil);
						break;
					end
				end
			end
		end

		if (not showLevel) then
			targetTooltip:AddLine(format("物品ID: %d",id),unpack(cfg.if_infoColor));
		elseif (showId) then
			targetTooltip:AddLine(format("物品等级: %d, 物品ID: %d",itemLevel,id),unpack(cfg.if_infoColor));
		else
			targetTooltip:AddLine(format("物品等级: %d",itemLevel),unpack(cfg.if_infoColor));
		end
	end

	if (showMountID) then
		self:AddLine(format("坐骑ID: %d", mountID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", itemTexture), unpack(cfg.if_infoColor));
	end

	if (showExpansionIcon) or (showExpansionName) then
		local expansionIconTextureMarkup = (showExpansionIcon and LibFroznFunctions:CreateTextureMarkupWithAspectRatio(expansionIcon.textureFile, expansionIcon.textureWidth, expansionIcon.textureHeight, expansionIcon.aspectRatio, expansionIcon.leftTexel, expansionIcon.rightTexel, expansionIcon.topTexel, expansionIcon.bottomTexel));
		self:AddLine(format("资料片: %s", (expansionIconTextureMarkup and expansionIconTextureMarkup or "") .. (showExpansionIcon and showExpansionName and " " or "") .. (showExpansionName and expansionName or "")), unpack(cfg.if_infoColor));
	end

	if (showItemEnchantID) then
		self:AddLine(format("附魔ID: %d", enchantID), unpack(cfg.if_infoColor));
	end

	if (showItemEnchantInfo) then
		local enchant = LibFroznFunctions:GetItemEnchant(enchantID);

		if (enchant) and (enchant ~= LFF_ENCHANT.none) and (enchant ~= LFF_ENCHANT.available) then
			self:AddLine(format("附魔详情: %s", ((enchant.spellIconID ~= 136235) and (CreateTextureMarkup(enchant.spellIconID, 64, 64, 0, 0, 0.07, 0.93, 0.07, 0.93) .. " ") or "") .. GREEN_FONT_COLOR:WrapTextInColorCode(enchant.spellName)), cfg.if_infoColor[1], cfg.if_infoColor[2], cfg.if_infoColor[3]);

			if (enchant.description) then
				self:AddLine(enchant.description, cfg.if_infoColor[1], cfg.if_infoColor[2], cfg.if_infoColor[3], true);
			end
		end
	end

	targetTooltip:Show();
end

local getRewardLevelInitialized = false;

function LinkTypeFuncs:keystone(link, linkType, itemID, mapID, keystoneLevel, ...)

	if (not itemID) then
		return;
	end

	local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(itemID);
	local trueItemLevel = LibItemString:GetTrueItemLevel(link);

	if (trueItemLevel) then
		itemLevel = trueItemLevel;
	end

	local expansionIcon = expansionID and TTIF_ExpansionIcon[expansionID];
	local expansionName = expansionID and _G["EXPANSION_NAME" .. expansionID];
	local stackCount = (itemStackCount and itemStackCount > 1 and (itemStackCount == 0x7FFFFFFF and "#" or itemStackCount) or "");
	local outputStackCount = ttifGetOutputStackCount(stackCount);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or (cfg.if_smartIconsShowStackCount and outputStackCount) or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(itemTexture, outputStackCount);
	end

	ttifAddStackCount(self, outputStackCount);

	if (cfg.if_itemQualityBorder) then
		local quality = tonumber(itemRarity);

		if (quality) then
			local itemQualityColor = LibFroznFunctions:GetItemQualityColor(quality);
			ttif:SetBackdropBorderColorLocked(self, itemQualityColor:GetRGBA());
		end
	end

	if (not getRewardLevelInitialized) then
		C_MythicPlus.RequestMapInfo();
		getRewardLevelInitialized = true;
	end

	local weeklyRewardLevel, endOfRunRewardLevel = nil, nil;

	if (tonumber(keystoneLevel)) then
		weeklyRewardLevel, endOfRunRewardLevel = C_MythicPlus.GetRewardLevelForDifficultyLevel(keystoneLevel);
	end

	local showId = (itemID and cfg.if_showItemId);
	local showRewardLevel = (endOfRunRewardLevel and cfg.if_showKeystoneRewardLevel);
	local showWeeklyRewardLevel = (weeklyRewardLevel and cfg.if_showKeystoneRewardLevel);
	local showTimeLimit = (tonumber(mapID) and cfg.if_showKeystoneTimeLimit);
	local showAffixInfo = cfg.if_showKeystoneAffixInfo;
	local showIconID = (cfg.if_showIconId and itemTexture);
	local showExpansionIcon = (cfg.if_showExpansionIcon and expansionIcon);
	local showExpansionName = (cfg.if_showExpansionName and expansionName);

	if (showId or showRewardLevel or showWeeklyRewardLevel or showTimeLimit or showAffixInfo) then
		local tipName = self:GetName();
		local infoColorMixin = CreateColor(cfg.if_infoColor[1], cfg.if_infoColor[2], cfg.if_infoColor[3], (cfg.if_infoColor[4] or 1));
		local endOfRunRewardLevelText = (endOfRunRewardLevel == 0 and "-" or endOfRunRewardLevel);
		local weeklyRewardLevelText = (weeklyRewardLevel == 0 and "-" or weeklyRewardLevel);

		if (showId) then
			self:AddLine(format("物品ID: %d", itemID), unpack(cfg.if_infoColor));--lnui
		end

		if (cfg.if_modifyKeystoneTips) then
			local textRight2 = _G[tipName.."TextRight2"];

			if (not showRewardLevel and showWeeklyRewardLevel) then
				textRight2:SetText(infoColorMixin:WrapTextInColorCode(format("WRL: %s", weeklyRewardLevelText)));
			elseif (showRewardLevel and showWeeklyRewardLevel) then
				textRight2:SetText(infoColorMixin:WrapTextInColorCode(format("RL: %s, WRL: %s", endOfRunRewardLevelText, weeklyRewardLevelText)));
			elseif (showRewardLevel and not showWeeklyRewardLevel) then
				textRight2:SetText(infoColorMixin:WrapTextInColorCode(format("RL: %s", endOfRunRewardLevelText)));
			end

			textRight2:Show();
		else
			if (not showRewardLevel and showWeeklyRewardLevel) then
				self:AddLine(format("每周奖励等级: %s", weeklyRewardLevelText), unpack(cfg.if_infoColor));
			elseif (showRewardLevel and showWeeklyRewardLevel) then
				self:AddLine(format("奖励等级: %s, 每周奖励等级: %s", endOfRunRewardLevelText, weeklyRewardLevelText), unpack(cfg.if_infoColor));
			elseif (showRewardLevel and not showWeeklyRewardLevel) then
				self:AddLine(format("奖励等级: %s", endOfRunRewardLevelText), unpack(cfg.if_infoColor));
			end
		end

		if (showTimeLimit) then
			local name, id, timeLimit, texture, backgroundTexture = C_ChallengeMode.GetMapUIInfo(mapID);

			if (timeLimit) then
				if (cfg.if_modifyKeystoneTips) then
					local textRight1 = _G[tipName.."TextRight1"];
					textRight1:SetText(infoColorMixin:WrapTextInColorCode(format("TL: %s", SecondsToTime(timeLimit, false, false))));
					textRight1:Show();
				else
					self:AddLine(format("限时: %s", SecondsToTime(timeLimit, false, true)), unpack(cfg.if_infoColor));
				end
			end
		end

		if (showAffixInfo) then
			for i = 1, select('#', ...) do
				local modifierID = select(i, ...);
				modifierID = tonumber(modifierID);

				if (modifierID) then
					local modifierName, modifierDescription, fileDataID = C_ChallengeMode.GetAffixInfo(modifierID);

					if (modifierName and modifierDescription) then
						self:AddLine(format("%s %s", CreateTextureMarkup(fileDataID, 64, 64, 0, 0, 0.07, 0.93, 0.07, 0.93), GREEN_FONT_COLOR:WrapTextInColorCode(modifierName)), cfg.if_infoColor[1], cfg.if_infoColor[2], cfg.if_infoColor[3]);
						self:AddLine(modifierDescription, cfg.if_infoColor[1], cfg.if_infoColor[2], cfg.if_infoColor[3], true);
					end
				end
			end
		end
	end

	if (showIconID) then
		self:AddLine(format("IconID: %d", itemTexture), unpack(cfg.if_infoColor));
	end

	if (showExpansionIcon) or (showExpansionName) then
		local expansionIconTextureMarkup = (showExpansionIcon and LibFroznFunctions:CreateTextureMarkupWithAspectRatio(expansionIcon.textureFile, expansionIcon.textureWidth, expansionIcon.textureHeight, expansionIcon.aspectRatio, expansionIcon.leftTexel, expansionIcon.rightTexel, expansionIcon.topTexel, expansionIcon.bottomTexel));
		self:AddLine(format("Expansion: %s", (expansionIconTextureMarkup and expansionIconTextureMarkup or "") .. (showExpansionIcon and showExpansionName and " " or "") .. (showExpansionName and expansionName or "")), unpack(cfg.if_infoColor));
	end

	self:Show();
end

function LinkTypeFuncs:spell(isAura, source, link, linkType, spellID)

	if (self:IsForbidden()) then
		return;
	end

	local spellInfo = LibFroznFunctions:GetSpellInfo(spellID);
	local rank = LibFroznFunctions:GetSpellSubtext(spellID);
	rank = (rank and rank ~= "" and ", "..rank or "");
	local mawPowerID = nil;

	if (C_Spell) and (C_Spell.GetMawPowerLinkBySpellID) then
		local linkMawPower = C_Spell.GetMawPowerLinkBySpellID(spellID);

		if (linkMawPower) then
			local _linkType, _mawPowerID = linkMawPower:match("H?(%a+):(%d+)");
			mawPowerID = _mawPowerID;

			if (not LibFroznFunctions:GetMawPower(mawPowerID)) then
				mawPowerID = nil;
			end
		end
	end

	local mountID = LibFroznFunctions:GetMountFromSpell(spellID);
	local isSpell = (not isAura);
	local showIcon = (not self.IsEmbedded) and (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(spellInfo and spellInfo.iconID);
	end

	local showAuraCaster = (isAura and cfg.if_showAuraCaster and UnitExists(source));

	if (showAuraCaster) then
		local sourceName = UnitName(source);

		if (sourceName) and (LibFroznFunctions:IsSecretValue(sourceName) or sourceName ~= TTIF_UnknownObject and sourceName ~= "") then
			local colorAuraCaster;

			if (UnitIsPlayer(source)) and (cfg.if_colorAuraCasterByClass) then
				local sourceClassID = select(3, UnitClass(source));
				colorAuraCaster = LibFroznFunctions:GetClassColor(sourceClassID, nil, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil) or CreateColor(unpack(cfg.if_infoColor));
			end

			if (not colorAuraCaster) and (cfg.if_colorAuraCasterByReaction) then
				local sourceReactionIndex = LibFroznFunctions:GetUnitReactionIndex(source);
				colorAuraCaster = (cfg["colorReactText"..sourceReactionIndex] and CreateColor(unpack(cfg["colorReactText"..sourceReactionIndex]))) or CreateColor(unpack(cfg.if_infoColor));
			end

			if (not colorAuraCaster) then
				colorAuraCaster = CreateColor(unpack(cfg.if_infoColor));
			end

			self:AddLine(format("施放者: %s", colorAuraCaster:WrapTextInColorCode(sourceName)), unpack(cfg.if_infoColor));
		end
	end

	local showMawPowerID = (cfg.if_showMawPowerId and mawPowerID);
	local showSpellIdAndRank = (((isSpell and cfg.if_showSpellIdAndRank) or (isAura and cfg.if_showAuraSpellIdAndRank)) and spellID and (spellID ~= 0));
	local showMountID = (cfg.if_showMountId and mountID and (mountID ~= 0));
	local showIconID = (cfg.if_showIconId and spellInfo and spellInfo.iconID);

	if (showMawPowerID or showSpellIdAndRank) then
		if (not showMawPowerID) then
			self:AddLine(format("技能ID: %d", spellID)..rank, unpack(cfg.if_infoColor));
		elseif (showSpellIdAndRank) then
			self:AddLine(format("心能之力ID: %d, 技能ID: %d", mawPowerID, spellID)..rank, unpack(cfg.if_infoColor));
		else
			self:AddLine(format("心能之力ID: %d", mawPowerID), unpack(cfg.if_infoColor));
		end
	end

	if (showMountID) then
		self:AddLine(format("坐骑ID: %d", mountID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", spellInfo.iconID), unpack(cfg.if_infoColor));
	end

	if (showAuraCaster or showMawPowerID or showSpellIdAndRank or showMountID or showIconID) then
		self:Show();
	end

	if (not self.IsEmbedded) and ((isSpell and cfg.if_spellColoredBorder) or (isAura and cfg.if_auraSpellColoredBorder)) then
		local spellColor = nil;

		if (mawPowerID and spellID) then
			local rarityID, rarityAtlas = C_Spell.GetMawPowerRarityInfoBySpellID(spellID);

			if (rarityID) then
				spellColor = LibFroznFunctions:GetItemQualityColor(rarityID);
			end
		end

		if (not spellColor) then
			spellColor = LibFroznFunctions:CreateColorFromHexString("FF71D5FF");
		end

		ttif:SetBackdropBorderColorLocked(self, spellColor:GetRGBA());
	end
end

function LinkTypeFuncs:mawpower(link, linkType, mawPowerID)
	local spellID = nil;

	if (mawPowerID) then
		local mawPower = LibFroznFunctions:GetMawPower(mawPowerID);

		if (mawPower) then
			spellID = mawPower.spellID;
		end
	end

	local spellInfo = LibFroznFunctions:GetSpellInfo(spellID);
	local rank = LibFroznFunctions:GetSpellSubtext(spellID);
	rank = (rank and rank ~= "" and ", "..rank or "");
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(spellInfo and spellInfo.iconID);
	end

	local showMawPowerID = (cfg.if_showMawPowerId and mawPowerID and (mawPowerID ~= 0));
	local showSpellIdAndRank = (cfg.if_showSpellIdAndRank and spellID);
	local showIconID = (cfg.if_showIconId and spellInfo and spellInfo.iconID);

	if (showMawPowerID or showSpellIdAndRank) then
		if (not showMawPowerID) then
			self:AddLine(format("技能ID: %d", spellID)..rank, unpack(cfg.if_infoColor));
		elseif (showSpellIdAndRank) then
			self:AddLine(format("心能之力ID: %d, 技能ID: %d", mawPowerID, spellID)..rank, unpack(cfg.if_infoColor));
		else
			self:AddLine(format("心能之力ID: %d", mawPowerID), unpack(cfg.if_infoColor));
		end
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", spellInfo.iconID), unpack(cfg.if_infoColor));
	end

	if (showMawPowerID or showSpellIdAndRank or showIconID) then
	end

	if (cfg.if_spellColoredBorder) then
		local spellColor = nil;

		if (mawPowerID and spellID) then
			local rarityID, rarityAtlas = C_Spell.GetMawPowerRarityInfoBySpellID(spellID);

			if (rarityID) then
				spellColor = LibFroznFunctions:GetItemQualityColor(rarityID);
			end
		end

		if (not spellColor) then
			spellColor = LibFroznFunctions:CreateColorFromHexString("FF71D5FF");
		end

		ttif:SetBackdropBorderColorLocked(self, spellColor:GetRGBA());
	end
end

function LinkTypeFuncs:quest(link, linkType, questID, level)
	local showLevel = (level and cfg.if_showQuestLevel);
	local showId = (questID and cfg.if_showQuestId);

	if (showLevel or showId) then
		if (not showLevel) then
			self:AddLine(format("任务ID: %d", questID or 0), unpack(cfg.if_infoColor));
		elseif (showId) then
			self:AddLine(format("任务等级: %d, 任务ID: %d", level or 0, questID or 0), unpack(cfg.if_infoColor));
		else
			self:AddLine(format("任务等级: %d", level or 0), unpack(cfg.if_infoColor));
		end

		self:Show();
	end

	if (cfg.if_questDifficultyBorder) then
		local difficultyColorMixin = LibFroznFunctions:GetDifficultyColorForQuest(questID, level);

		if (difficultyColorMixin) then
			ttif:SetBackdropBorderColorLocked(self, difficultyColorMixin:GetRGBA());
		end
	end
end

function LinkTypeFuncs:currency(link, linkType, currencyID, quantity)
	local _quantity = (quantity or 0);
	local currencyInfo = nil;
	local icon, quality;
	local isCurrencyContainer = C_CurrencyInfo.IsCurrencyContainer and C_CurrencyInfo.IsCurrencyContainer(currencyID, _quantity);

	if (isCurrencyContainer) then
		currencyInfo = C_CurrencyInfo.GetCurrencyContainerInfo(currencyID, _quantity);
		icon = currencyInfo.icon;
		quality = currencyInfo.quality;
	else
		currencyInfo = C_CurrencyInfo.GetCurrencyInfo(currencyID);
		icon = currencyInfo.iconFileID;
		quality = currencyInfo.quality;
	end

	local showIcon = (not self.IsEmbedded) and (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		if (currencyInfo) then
			local displayQuantity = nil;
			self:ttSetIconTextureAndText(icon, _quantity);
		end
	end

	local showCurrencyID = cfg.if_showCurrencyId;
	local showIconID = (cfg.if_showIconId and icon);

	if (showCurrencyID) then
		self:AddLine(format("货币ID: %d", currencyID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (showCurrencyID or showIconID) then
		self:Show();
	end

	if (not self.IsEmbedded) and (cfg.if_currencyQualityBorder) then
		quality = tonumber(quality);

		if (quality) then
			local currencyQualityColor = LibFroznFunctions:GetItemQualityColor(quality);
			ttif:SetBackdropBorderColorLocked(self, currencyQualityColor:GetRGBA());
		end
	end
end

function LinkTypeFuncs:achievement(link, linkType, achievementID, guid, completed, month, day, year, criteria1, criteria2, criteria3, criteria4)
	local _achievementID, name, points, _completed, _month, _day, _year, description, flags, icon, rewardText, isGuild, wasEarnedByMe, earnedBy, isStatistic = GetAchievementInfo(achievementID);
	local catId = GetAchievementCategory(achievementID);
	local modifyAchievementTips = cfg.if_modifyAchievementTips;

	if (modifyAchievementTips) then
		completed = (tonumber(completed) == 1);
		local tipName = self:GetName();
		local isPlayer = (UnitGUID("player"):sub(3) == guid);
		local category, catParent = GetCategoryInfo(catId);
		local catName;

		while (catParent > 0) do
			catName, catParent = GetCategoryInfo(catParent);
			category = catName.." - "..category;
		end

		wipe(criteriaList);
		local criteriaComplete = 0;

		for i = 6, self:NumLines() do
			local left = _G[tipName.."TextLeft"..i];
			local right = _G[tipName.."TextRight"..i];
			local leftText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(left, true);
			local rightText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(right, true);

			if (leftText) and (leftText ~= " ") then
				local leftTextColor = left:GetTextColor();
				local leftDone = (not LibFroznFunctions:IsSecretValue(leftTextColor)) and (leftTextColor < 0.5) or false;
				tinsert(criteriaList, { label = leftText, done = leftDone });

				if (criteriaList[#criteriaList].done) then
					criteriaComplete = (criteriaComplete + 1);
				end
			end

			if (rightText) and (rightText ~= " ") then
				local rightTextColor = right:GetTextColor();
				local rightDone = (not LibFroznFunctions:IsSecretValue(rightTextColor)) and (rightTextColor < 0.5) or false;
				tinsert(criteriaList, { label = rightText, done = rightDone });

				if (criteriaList[#criteriaList].done) then
					criteriaComplete = (criteriaComplete + 1);
				end
			end
		end

		local progressText = (LibFroznFunctions:GetLineTextFromGameTooltipByLine(_G[tipName.."TextLeft3"], true) or "");
		self:ClearLines();
		local stat = isPlayer and GetStatistic(achievementID);

		if (LibFroznFunctions:IsSecretValue(stat)) then
			stat = nil;
		end

		self:AddDoubleLine(name,(stat ~= "0" and stat ~= "--" and stat),nil,nil,nil,1,1,1);
		self:AddLine("<"..category..">");

		if (rewardText) then
			self:AddLine(rewardText,unpack(cfg.if_infoColor));
		end

		self:AddLine(description,1,1,1,1);

		if (progressText ~= "") then
			self:AddLine(BoolCol[completed]..progressText);
		end

		if (#criteriaList > 0) then
			self:AddLine(" ");
			self:AddLine("成就完成度 |cffffffff"..criteriaComplete.."|r of |cffffffff"..#criteriaList);
			local r1, g1, b1, r2, g2, b2;
			local myDone1, myDone2;

			for i = 1, #criteriaList, 2 do
				r1, g1, b1 = unpack(criteriaList[i].done and COLOR_COMPLETE or COLOR_INCOMPLETE);

				if (criteriaList[i + 1]) then
					r2, g2, b2 = unpack(criteriaList[i + 1].done and COLOR_COMPLETE or COLOR_INCOMPLETE);
				end

				if (not isPlayer) then
					local success, _, _, completed = pcall(GetAchievementCriteriaInfo,achievementID,i);
					myDone1 = (success and completed);

					if (i + 1 <= #criteriaList) then
						local success, _, _, completed = pcall(GetAchievementCriteriaInfo,achievementID,i + 1);
						myDone2 = (success and completed);
					end
				end

				myDone1 = (isPlayer and "" or BoolCol[myDone1].."*|r")..criteriaList[i].label;
				myDone2 = criteriaList[i + 1] and criteriaList[i + 1].label..(isPlayer and "" or BoolCol[myDone2].."*");
				self:AddDoubleLine(myDone1,myDone2,r1,g1,b1,r2,g2,b2);
			end
		end
	end

	local showAchievementIDAndCategoryID = cfg.if_showAchievementIdAndCategoryId;
	local showIconID = (cfg.if_showIconId and icon);

	if (showAchievementIDAndCategoryID) then
		self:AddLine(format("成就ID: %d, 分类ID: %d",achievementID or 0,catId or 0),unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (modifyAchievementTips or showAchievementIDAndCategoryID or showIconID) then
		self:Show();
	end

	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(icon,points);
	end

	if (cfg.if_achievmentColoredBorder) then
		local achievementColor = ACHIEVEMENT_COLOR_CODE:match("|c(%x+)");

		if (achievementColor) then
			local achievementColorMixin = LibFroznFunctions:CreateColorFromHexString(achievementColor);
			ttif:SetBackdropBorderColorLocked(self, achievementColorMixin:GetRGBA());
		end
	end
end

function LinkTypeFuncs:unit(link, linkType, unitID, unitGUID)
	local npcID;

	if (unitID) then
		local unitRecord = LibFroznFunctions:GetUnitRecordFromCache(unitID);

		if (unitRecord) then
			npcID = unitRecord.npcID;
		end
	elseif (unitGUID) then
		local unitType, _, serverID, instanceID, zoneUID, ID, spawnUID = ("-"):split(unitGUID);

		if (LibFroznFunctions:ExistsInTable(unitType, { "Creature", "Pet", "GameObject", "Vehicle" })) then
			npcID = ID;
		end
	end

	local showId = (npcID and cfg.if_showNpcId);

	if (showId) then
		self:AddLine(format("NpcID: %d", tonumber(npcID)), unpack(cfg.if_infoColor));
	end
end

function LinkTypeFuncs:battlepet(link, linkType, speciesID, level, breedQuality, maxHealth, power, speed, petID, displayID, canBattle)
	local speciesName, speciesIcon, petType, creatureID, tooltipSource, tooltipDescription, isWild, canBattle, isTradeable, isUnique, obtainable, _displayID = C_PetJournal.GetPetInfoBySpeciesID(speciesID);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(speciesIcon);
	end

	if (cfg.if_battlePetQualityBorder) then
		local quality = tonumber(breedQuality);

		if (quality) then
			local battlePetQualityColor = LibFroznFunctions:GetItemQualityColor(quality);
			ttif:SetBackdropBorderColorLocked(self, battlePetQualityColor:GetRGBA());
		end
	end

	local showLevel = (canBattle and level and cfg.if_showBattlePetLevel);
	local showId = (creatureID and cfg.if_showNpcId);
	local showIconID = (cfg.if_showIconId and speciesIcon);
	local linePadding = 2;

	if (showLevel or showId) then
		if (showLevel) then
			local line, lineText;

			if (self == bptt or self == fbptt) then
				self:SetHeight(self:GetHeight() - self.Level:GetHeight() - linePadding);
				self.Level:SetText(nil);
				local levelPoint, levelRelativeTo, levelRelativePoint, levelXOfs, levelYOfs = self.Level:GetPoint();
				local healthTexturePoint, healthTextureRelativeTo, healthTextureRelativePoint, healthTextureXOfs, healthTextureYOfs = self.HealthTexture:GetPoint();
				healthTextureRelativeTo = levelRelativeTo;
				self.HealthTexture:ClearAllPoints();
				self.HealthTexture:SetPoint(healthTexturePoint, healthTextureRelativeTo, healthTextureRelativePoint, healthTextureXOfs, healthTextureYOfs);

				for line in self.linePool:EnumerateActive() do
					lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

					if ((lineText or ""):match(BATTLE_PET_CAGE_TOOLTIP_LEVEL)) then
						local linePredecessorPoint, linePredecessorRelativeTo, linePredecessorRelativePoint, linePredecessorXOfs, linePredecessorYOfs = line:GetPoint(1);

						if (line == self.textLineAnchor) then
							self.textLineAnchor = linePredecessorRelativeTo;
						else
							for successorLine in self.linePool:EnumerateActive() do
								local successorLinePredecessorPoint, successorLinePredecessorRelativeTo, successorLinePredecessorRelativePoint, successorLinePredecessorXOfs, successorLinePredecessorYOfs = successorLine:GetPoint(1);

								if (successorLinePredecessorRelativeTo == line) then
									local successorLineNumPoints = successorLine:GetNumPoints();
									local successorLineLeftPoint, successorLineLeftRelativeTo, successorLineLeftRelativePoint, successorLineLeftXOfs, successorLineLeftYOfs = successorLine:GetPoint(2);
									local successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs;

									if (successorLineNumPoints > 2) then
										successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs = successorLine:GetPoint(3);
									end

									successorLinePredecessorRelativeTo = linePredecessorRelativeTo;
									successorLine:ClearAllPoints();
									successorLine:SetPoint(successorLinePredecessorPoint, successorLinePredecessorRelativeTo, successorLinePredecessorRelativePoint, successorLinePredecessorXOfs, successorLinePredecessorYOfs);
									successorLine:SetPoint(successorLineLeftPoint, successorLineLeftRelativeTo, successorLineLeftRelativePoint, successorLineLeftXOfs, successorLineLeftYOfs);

									if (successorLineNumPoints > 2) then
										successorLine:SetPoint(successorLineRightPoint, successorLineRightRelativeTo, successorLineRightRelativePoint, successorLineRightXOfs, successorLineRightYOfs);
									end

									break;
								end
							end
						end

						self:SetHeight(self:GetHeight() - line:GetHeight() - linePadding);
						line:ClearAllPoints();
						self.linePool:Release(line);
						break;
					end
				end
			elseif (self ~= pbputt) then
				local tipName = self:GetName();

				for i = 2, min(self:NumLines(),LibItemString.TOOLTIP_MAXLINE_LEVEL) do
					line = _G[tipName.."TextLeft"..i];
					lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

					if ((lineText or ""):match(BATTLE_PET_CAGE_TOOLTIP_LEVEL)) then
						line:SetText(nil);
						break;
					end
				end
			end
		end

		if (not showLevel) then
			self:AddLine(format("NPC ID: %d", tonumber(creatureID)), unpack(cfg.if_infoColor));
		elseif (showId) then
			self:AddLine(format("战斗宠物等级: %d, 战斗宠物ID: %d", level, tonumber(creatureID)), unpack(cfg.if_infoColor));
		else
			self:AddLine(format("战斗宠物等级: %d", level), unpack(cfg.if_infoColor));
		end
	end

	if (not showLevel) then
		if (self == bptt or self == fbptt) then
			local healthTexturePoint, healthTextureRelativeTo, healthTextureRelativePoint, healthTextureXOfs, healthTextureYOfs = self.HealthTexture:GetPoint();

			if (healthTextureRelativeTo ~= self.Level) then
				healthTextureRelativeTo = self.Level;
				self.HealthTexture:ClearAllPoints();
				self.HealthTexture:SetPoint(healthTexturePoint, healthTextureRelativeTo, healthTextureRelativePoint, healthTextureXOfs, healthTextureYOfs);
			end
		end
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", speciesIcon), unpack(cfg.if_infoColor));
	end

	if (showLevel or showId or showIconID) and (self ~= bptt and self ~= fbptt and self ~= pbputt) then
		self:Show();
	end
end

function LinkTypeFuncs:battlePetAbil(link, linkType, inBattle, abilityID, speciesID, petID, additionalText)
	local abilityName, abilityIcon, petType;

	if (inBattle) then
		abilityName, abilityIcon, petType = C_PetJournal.GetPetAbilityInfo(abilityID);
	else
		local _abilityID, _abilityName, _abilityIcon, maxCooldown, unparsedDescription, numTurns, _petType, noStrongWeakHints = C_PetBattles.GetAbilityInfoByID(abilityID);
		abilityName, abilityIcon, petType = _abilityName, _abilityIcon, _petType;
	end

	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(abilityIcon);
	end

	local showAbilityID = cfg.if_showBattlePetAbilityId;
	local showIconID = (cfg.if_showIconId and abilityIcon);

	if (showAbilityID) then
		self:AddLine("技能ID: "..abilityID, unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", abilityIcon), unpack(cfg.if_infoColor));
	end

	if (showAbilityID or showIconID) then
	end

	if (cfg.if_battlePetAbilityColoredBorder) then
		local abilityColor = LibFroznFunctions:CreateColorFromHexString("FF4E96F7");
		ttif:SetBackdropBorderColorLocked(self, abilityColor:GetRGBA());
	end
end

function LinkTypeFuncs:conduit(link, linkType, conduitID, conduitRank)
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));
	local spellID = C_Soulbinds.GetConduitSpellID(conduitID, conduitRank);
	local spellInfo = LibFroznFunctions:GetSpellInfo(spellID);

	if (showIcon) then
		self:ttSetIconTextureAndText(spellInfo and spellInfo.iconID);
	end

	local conduitCollectionData = C_Soulbinds.GetConduitCollectionData(conduitID);
	local conduitItemLevel = (conduitCollectionData and conduitCollectionData.conduitItemLevel);
	local showLevel = (conduitItemLevel and cfg.if_showConduitItemLevel);
	local showId = (conduitID and cfg.if_showConduitId);
	local showIconID = (cfg.if_showIconId and spellInfo and spellInfo.iconID);

	if (showLevel or showId) then
		if (showLevel) then
			local tipName = self:GetName();

			for i = 2, min(self:NumLines(),LibItemString.TOOLTIP_MAXLINE_LEVEL) do
				local line = _G[tipName.."TextLeft"..i];
				local lineText = LibFroznFunctions:GetLineTextFromGameTooltipByLine(line, true);

				if ((lineText or ""):match(ITEM_LEVEL_PLUS)) then
					line:SetText(nil);
					break;
				end
			end
		end

		if (not showLevel) then
			self:AddLine(format("导灵器ID: %d", conduitID), unpack(cfg.if_infoColor));
		elseif (showId) then
			self:AddLine(format("物品等级: %d, 导灵器ID: %d", conduitItemLevel, conduitID), unpack(cfg.if_infoColor));
		else
			self:AddLine(format("物品等级: %d", conduitItemLevel), unpack(cfg.if_infoColor));
		end
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", spellInfo.iconID), unpack(cfg.if_infoColor));
	end

	if (showLevel or showId or showIconID) then
	end

	if (cfg.if_conduitQualityBorder) then
		local conduitQuality = C_Soulbinds.GetConduitQuality(conduitID, conduitRank);

		if (conduitQuality) then
			local conduitQualityColor = LibFroznFunctions:GetItemQualityColor(conduitQuality);
			ttif:SetBackdropBorderColorLocked(self, conduitQualityColor:GetRGBA());
		end
	end
end

function LinkTypeFuncs:transmogappearance(link, linkType, sourceID)
	local _linkType, itemID = nil, nil;
	local _link = select(6, C_TransmogCollection.GetAppearanceSourceInfo(sourceID));

	if (_link) then
		_linkType, itemID = _link:match("H?(%a+):(%d+)");
	end

	if (not itemID) then
		return;
	end

	local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice, classID, subClassID, bindType, expansionID, setID, isCraftingReagent = C_Item.GetItemInfo(_link);
	local trueItemLevel = LibItemString:GetTrueItemLevel(_link);

	if (trueItemLevel) then
		itemLevel = trueItemLevel;
	end

	local stackCount = (itemStackCount and itemStackCount > 1 and (itemStackCount == 0x7FFFFFFF and "#" or itemStackCount) or "");
	local outputStackCount = ttifGetOutputStackCount(stackCount);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or (cfg.if_smartIconsShowStackCount and outputStackCount) or SmartIconEvaluation(self,linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(itemTexture, outputStackCount);
	end

	ttifAddStackCount(self, outputStackCount);
	local showItemID = cfg.if_showTransmogAppearanceItemId;
	local showIconID = (cfg.if_showIconId and itemTexture);

	if (showItemID) then
		self:AddLine(format("物品ID: %d", itemID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", itemTexture), unpack(cfg.if_infoColor));
	end

	self:Show();

	if (cfg.if_transmogAppearanceItemQualityBorder) then
		local quality = tonumber(itemRarity);

		if (quality) then
			local itemQualityColor = LibFroznFunctions:GetItemQualityColor(quality);
			ttif:SetBackdropBorderColorLocked(self, itemQualityColor:GetRGBA());
		end
	end
end

function LinkTypeFuncs:transmogillusion(link, linkType, illusionID)
	local illusionInfo = C_TransmogCollection.GetIllusionInfo(illusionID);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(illusionInfo.icon);
	end

	local showIllusionID = cfg.if_showTransmogIllusionId;
	local showIconID = (cfg.if_showIconId and illusionInfo.icon);

	if (showIllusionID) then
		self:AddLine(format("武器附魔ID: %d", illusionID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", illusionInfo.icon), unpack(cfg.if_infoColor));
	end

	if (showIllusionID or showIconID) then
		self:Show();
	end

	if (cfg.if_transmogIllusionColoredBorder) then
		local name, hyperlink, sourceText = C_TransmogCollection.GetIllusionStrings(illusionID);
		local illusionColor = hyperlink:match("|c(%x+)");

		if (illusionColor) then
			local illusionColorMixin = LibFroznFunctions:CreateColorFromHexString(illusionColor);
			ttif:SetBackdropBorderColorLocked(self, illusionColorMixin:GetRGBA());
		end
	end
end

function LinkTypeFuncs:transmogset(link, linkType, setID)
	local totalQuality = 0;
	local numTotalSlots = 0;
	local waitingOnQuality = false;
	local sourceQualityTable = {};
	local primaryAppearances = C_TransmogSets.GetSetPrimaryAppearances(setID);

	for i, primaryAppearance in pairs(primaryAppearances) do
		numTotalSlots = numTotalSlots + 1;
		local sourceID = primaryAppearance.appearanceID;

		if (sourceQualityTable[sourceID]) then
			totalQuality = totalQuality + sourceQualityTable[sourceID];
		else
			local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);

			if (sourceInfo and sourceInfo.quality) then
				sourceQualityTable[sourceID] = sourceInfo.quality;
				totalQuality = totalQuality + sourceInfo.quality;
			else
				waitingOnQuality = true;
			end
		end
	end

	if (waitingOnQuality) then
		tipDataAdded[self] = nil;

		return;
	end

	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));
	local SetsDataProvider = CreateFromMixins(WardrobeSetsDataProviderMixin);
	local icon = SetsDataProvider:GetIconForSet(setID);

	if (showIcon) then
		self:ttSetIconTextureAndText(icon);
	end

	local showSetID = cfg.if_showTransmogSetId;
	local showIconID = (cfg.if_showIconId and icon);

	if (showSetID) then
		self:AddLine(format("套装ID: %d", setID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (showSetID or showIconID) then
		self:Show();
	end

	if (cfg.if_transmogSetQualityBorder) then
		local setQuality = (numTotalSlots > 0 and totalQuality > 0) and Round(totalQuality / numTotalSlots) or nil;

		if (setQuality) then
			local setColor = LibFroznFunctions:GetItemQualityColor(setQuality);
			ttif:SetBackdropBorderColorLocked(self, setColor:GetRGBA());
		end
	end
end

function LinkTypeFuncs:azessence(link, linkType, essenceID, essenceRank)
	local essenceInfo = C_AzeriteEssence.GetEssenceInfo(essenceID);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(essenceInfo.icon);
	end

	local showEssenceID = cfg.if_showAzeriteEssenceId;
	local showIconID = (cfg.if_showIconId and essenceInfo.icon);

	if (showEssenceID) then
		self:AddLine(format("艾泽拉斯之心精华ID: %d", essenceID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", essenceInfo.icon), unpack(cfg.if_infoColor));
	end

	if (showEssenceID or showIconID) then
		self:Show();
	end

	if (cfg.if_azeriteEssenceQualityBorder) then
		local quality = tonumber(essenceRank);

		if (quality) then
			local essenceColor = LibFroznFunctions:GetItemQualityColor(quality + 1);
			ttif:SetBackdropBorderColorLocked(self, essenceColor:GetRGBA());
		end
	end
end

function LinkTypeFuncs:glyph(link, linkType, _unknown, glyphID)
	local name, glyphType, isKnown, icon, spellID, link = C_GlyphInfo.GetGlyphInfoByID(glyphID);
	local rank = LibFroznFunctions:GetSpellSubtext(spellID);
	rank = (rank and rank ~= "" and ", "..rank or "");
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(icon);
	end

	local showGlyphID = (cfg.if_showGlyphId and glyphID);
	local showSpellIdAndRank = (cfg.if_showSpellIdAndRank and spellID and (spellID ~= 0));
	local showIconID = (cfg.if_showIconId and icon);

	if (showGlyphID) then
		self:AddLine(format("GlyphID: %d", glyphID), unpack(cfg.if_infoColor));
	end

	if (showSpellIdAndRank) then
		self:AddLine(format("SpellID: %d", spellID)..rank, unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("IconID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (showGlyphID or shoshowSpellIdAndRankwIconID or showIconID) then
		self:Show();
	end
end

function CustomTypeFuncs:runeforgePower(link, linkType, runeforgePowerID)
	local powerInfo = C_LegendaryCrafting.GetRuneforgePowerInfo(runeforgePowerID);
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(powerInfo.iconFileID);
	end

	local showRuneforgePowerID = cfg.if_showRuneforgePowerId;
	local showIconID = (cfg.if_showIconId and powerInfo.iconFileID);

	if (showRuneforgePowerID) then
		self:AddLine(format("传说之力ID: %d", runeforgePowerID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", powerInfo.iconFileID), unpack(cfg.if_infoColor));
	end

	if (showRuneforgePowerID or showIconID) then
		self:Show();
	end

	if (cfg.if_runeforgePowerColoredBorder) then
		local runeforgePowerColor = CreateColor(LEGENDARY_ORANGE_COLOR.r, LEGENDARY_ORANGE_COLOR.g, LEGENDARY_ORANGE_COLOR.b, 1);
		ttif:SetBackdropBorderColorLocked(self, runeforgePowerColor:GetRGBA());
	end
end

function CustomTypeFuncs:guildChallenge(link, linkType)

	if (cfg.if_questDifficultyBorder) then
		local guildChallengeColor = CreateColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1);
		ttif:SetBackdropBorderColorLocked(self, guildChallengeColor:GetRGBA());
	end
end

function CustomTypeFuncs:pvpEnlistmentBonus(link, linkType)

	if (cfg.if_itemQualityBorder) then
		local pvpEnlistmentBonusColor = CreateColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1);
		ttif:SetBackdropBorderColorLocked(self, pvpEnlistmentBonusColor:GetRGBA());
	end
end

function CustomTypeFuncs:flyout(link, linkType, flyoutID, icon)
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(icon);
	end

	local showFlyoutID = cfg.if_showFlyoutId;
	local showIconID = (cfg.if_showIconId and icon);

	if (showFlyoutID) then
		self:AddLine(format("弹出式工具ID: %d", flyoutID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (showFlyoutID or showIconID) then
		self:Show();
	end

	if (cfg.if_flyoutColoredBorder) then
		local spellColor = LibFroznFunctions:CreateColorFromHexString("FF71D5FF");
		ttif:SetBackdropBorderColorLocked(self, spellColor:GetRGBA());
	end
end

function CustomTypeFuncs:petAction(link, linkType, petActionID, icon)
	local showIcon = (self.ttSetIconTextureAndText) and (not cfg.if_smartIcons or SmartIconEvaluation(self, linkType));

	if (showIcon) then
		self:ttSetIconTextureAndText(icon);
	end

	local showPetActionID = (cfg.if_showPetActionId and petActionID);
	local showIconID = (cfg.if_showIconId and icon);

	if (showPetActionID) then
		self:AddLine(format("宠物动作ID: %.0f", petActionID), unpack(cfg.if_infoColor));
	end

	if (showIconID) then
		self:AddLine(format("图标ID: %d", icon), unpack(cfg.if_infoColor));
	end

	if (showPetActionID or showIconID) then
		self:Show();
	end

	if (cfg.if_petActionColoredBorder) then
		local spellColor = LibFroznFunctions:CreateColorFromHexString("FF71D5FF");
		ttif:SetBackdropBorderColorLocked(self, spellColor:GetRGBA());
	end
end
