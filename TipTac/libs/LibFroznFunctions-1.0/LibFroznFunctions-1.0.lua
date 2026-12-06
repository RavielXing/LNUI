local LIB_NAME = "LibFroznFunctions-1.0";
local LIB_MINOR = 68;

if (not LibStub) then
	error(LIB_NAME .. " requires LibStub.");
end

local LibFroznFunctions = LibStub:NewLibrary(LIB_NAME, LIB_MINOR);

if (not LibFroznFunctions) then
	return;
end

LibFroznFunctions.TableRegistry = LibFroznFunctions.TableRegistry or {};

function LibFroznFunctions:RegisterTableVersion(name, version)
	local oldVersion = LibFroznFunctions.TableRegistry[name];

	if (oldVersion) and (oldVersion >= version) then
		return;
	end

	LibFroznFunctions.TableRegistry[name] = version;
end

function LibFroznFunctions:GetTableVersion(name)
	return LibFroznFunctions.TableRegistry[name];
end

LibFroznFunctions.isWoWFlavor = {
	ClassicEra = false,
	TBC = false,
	WotLKC = false,
	CataC = false,
	MoPC = false,
	Forever = false,
	SL = false,
	DF = false,
	TWW = false,
	MN = false
};

if (_G["WOW_PROJECT_ID"] == _G["WOW_PROJECT_CLASSIC"]) then
	LibFroznFunctions.isWoWFlavor.ClassicEra = true;
elseif (_G["WOW_PROJECT_ID"] == _G["WOW_PROJECT_BURNING_CRUSADE_CLASSIC"]) then
	LibFroznFunctions.isWoWFlavor.TBC = true;
elseif (_G["WOW_PROJECT_ID"] == _G["WOW_PROJECT_WRATH_CLASSIC"]) then
	LibFroznFunctions.isWoWFlavor.WotLKC = true;
elseif (_G["WOW_PROJECT_ID"] == _G["WOW_PROJECT_CATACLYSM_CLASSIC"]) then
	LibFroznFunctions.isWoWFlavor.CataC = true;
elseif (_G["WOW_PROJECT_ID"] == _G["WOW_PROJECT_MISTS_CLASSIC"]) then
	LibFroznFunctions.isWoWFlavor.MoPC = true;
else
	if (_G["LE_EXPANSION_LEVEL_CURRENT"] == _G["LE_EXPANSION_CLASSIC"]) then
		LibFroznFunctions.isWoWFlavor.Forever = true;
	elseif (_G["LE_EXPANSION_LEVEL_CURRENT"] == _G["LE_EXPANSION_SHADOWLANDS"]) then
		LibFroznFunctions.isWoWFlavor.SL = true;
	elseif (_G["LE_EXPANSION_LEVEL_CURRENT"] == _G["LE_EXPANSION_DRAGONFLIGHT"]) then
		LibFroznFunctions.isWoWFlavor.DF = true;
	elseif (_G["LE_EXPANSION_LEVEL_CURRENT"] == _G["LE_EXPANSION_WAR_WITHIN"]) then
		LibFroznFunctions.isWoWFlavor.TWW = true;
	else
		LibFroznFunctions.isWoWFlavor.MN = true;
	end
end

LFF_GEAR_SCORE_ALGORITHM = {
	TacoTip = 1,
	TipTac = 2
};

LibFroznFunctions.hasWoWFlavor = {
	guildNameInPlayerUnitTip = true,
	specializationAndClassTextInPlayerUnitTip = true,
	rightClickForFrameSettingsTextInUnitTip = true,
	clickForSettingsTextInCurrencyTip = true,
	needsSuppressingErrorMessageAndSpeechWhenCallingCanInspect = false,
	talentsAvailableForInspectedUnit = true,
	numTalentTrees = 2,
	talentIconAvailable = true,
	roleIconAvailable = true,
	specializationAvailable = true,
	specializationGroupsAvailable = false,
	itemLevelOfFirstRaidTierSet = false,
	GameTooltipSetPaddingWithLeftAndTop = true,
	GameTooltipFadeOutNotBeCalledForWorldFrameUnitTips = false,
	ShoppingTooltipHasCompareHeader = true,
	barMarginAdjustment = 0,
	experienceBarFrame = MainStatusTrackingBarContainer,
	experienceBarDockedToInterfaceBar = false,
	realGetSpellLinkAvailable = true,
	relatedExpansionForItemAvailable = true,
	defaultGearScoreAlgorithm = LFF_GEAR_SCORE_ALGORITHM.TipTac,
	optionsSliderTemplate = "UISliderTemplateWithLabels",
	skyriding = (C_MountJournal and C_MountJournal.SwapDynamicFlightMode and
		C_MountJournal.GetDynamicFlightModeSpellID and C_MountJournal.GetDynamicFlightModeSpellID and C_Spell.DoesSpellExist(C_MountJournal.GetDynamicFlightModeSpellID()) and true or false),
	challengeMode = (ChallengeMode_LoadUI and C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and true or false),
	unitCanBeSecretValue = true,
	GetMountFromSpellNotPossibleInCombat = true,
	aurasCooldownCountAndDebuffTypeNotAvailableInCombat = true
};

if (LibFroznFunctions.isWoWFlavor.ClassicEra) then
	LibFroznFunctions.hasWoWFlavor.guildNameInPlayerUnitTip = false;
	LibFroznFunctions.hasWoWFlavor.talentsAvailableForInspectedUnit = false;
	LibFroznFunctions.hasWoWFlavor.talentIconAvailable = false;
	LibFroznFunctions.hasWoWFlavor.realGetSpellLinkAvailable = false;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) and (LibFroznFunctions.isWoWFlavor.Forever) then
	LibFroznFunctions.hasWoWFlavor.defaultGearScoreAlgorithm = LFF_GEAR_SCORE_ALGORITHM.TacoTip;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) then
	LibFroznFunctions.hasWoWFlavor.specializationAvailable = false;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) and (LibFroznFunctions.isWoWFlavor.Forever) then
	LibFroznFunctions.hasWoWFlavor.numTalentTrees = 3;
	LibFroznFunctions.hasWoWFlavor.roleIconAvailable = false;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) then
	LibFroznFunctions.hasWoWFlavor.needsSuppressingErrorMessageAndSpeechWhenCallingCanInspect = true;
	LibFroznFunctions.hasWoWFlavor.GameTooltipSetPaddingWithLeftAndTop = false;
	LibFroznFunctions.hasWoWFlavor.GameTooltipFadeOutNotBeCalledForWorldFrameUnitTips = true;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) and (LibFroznFunctions.isWoWFlavor.Forever) then
	LibFroznFunctions.hasWoWFlavor.relatedExpansionForItemAvailable = false;
end
if (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.SL) then
	LibFroznFunctions.hasWoWFlavor.optionsSliderTemplate = "OptionsSliderTemplate";
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) or (LibFroznFunctions.isWoWFlavor.SL) then
	LibFroznFunctions.hasWoWFlavor.specializationAndClassTextInPlayerUnitTip = false;
	LibFroznFunctions.hasWoWFlavor.experienceBarFrame = (MainMenuExpBar or MainStatusTrackingBarContainer);
	LibFroznFunctions.hasWoWFlavor.experienceBarDockedToInterfaceBar = true;
	LibFroznFunctions.hasWoWFlavor.experienceBarMaxLevelBack = (MainMenuExpBar and 1 or MainStatusTrackingBarContainer and 3);
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) or (LibFroznFunctions.isWoWFlavor.SL) or (LibFroznFunctions.isWoWFlavor.DF) then
	LibFroznFunctions.hasWoWFlavor.rightClickForFrameSettingsTextInUnitTip = false;
	LibFroznFunctions.hasWoWFlavor.clickForSettingsTextInCurrencyTip = false;
	LibFroznFunctions.hasWoWFlavor.ShoppingTooltipHasCompareHeader = false;
end
if (LibFroznFunctions.isWoWFlavor.ClassicEra) or (LibFroznFunctions.isWoWFlavor.TBC) or (LibFroznFunctions.isWoWFlavor.WotLKC) or (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) or (LibFroznFunctions.isWoWFlavor.SL) or (LibFroznFunctions.isWoWFlavor.DF) or (LibFroznFunctions.isWoWFlavor.TWW) then
	LibFroznFunctions.hasWoWFlavor.unitCanBeSecretValue = false;
	LibFroznFunctions.hasWoWFlavor.GetMountFromSpellNotPossibleInCombat = false;
	LibFroznFunctions.hasWoWFlavor.aurasCooldownCountAndDebuffTypeNotAvailableInCombat = false;
end
if (LibFroznFunctions.isWoWFlavor.CataC) or (LibFroznFunctions.isWoWFlavor.MoPC) then
	LibFroznFunctions.hasWoWFlavor.barMarginAdjustment = -1;
end
if (LibFroznFunctions.isWoWFlavor.MoPC) or (LibFroznFunctions.isWoWFlavor.SL) then
	LibFroznFunctions.hasWoWFlavor.numTalentTrees = 0;
end
if (LibFroznFunctions.isWoWFlavor.Forever) then
	LibFroznFunctions.hasWoWFlavor.specializationGroupsAvailable = true;
end
if (LibFroznFunctions.isWoWFlavor.DF) then
	LibFroznFunctions.hasWoWFlavor.skyriding = (GetAchievementInfo(15794) and true or false)
end
LibFroznFunctions.hasWoWFlavor.itemLevelOfFirstRaidTierSet =
	LibFroznFunctions.isWoWFlavor.ClassicEra and  66 or
	LibFroznFunctions.isWoWFlavor.TBC        and 120 or
	LibFroznFunctions.isWoWFlavor.WotLKC     and 213 or
	LibFroznFunctions.isWoWFlavor.CataC      and 359 or
	LibFroznFunctions.isWoWFlavor.MoPC       and 397 or
	LibFroznFunctions.isWoWFlavor.Forever    and  65 or
	LibFroznFunctions.isWoWFlavor.DF         and 395 or
	LibFroznFunctions.isWoWFlavor.TWW        and 571 or
	LibFroznFunctions.isWoWFlavor.MN         and 219;

LFF_AURA_FILTERS = (AuraUtil) and (AuraUtil.AuraFilters) or {
	Helpful = "HELPFUL",
	Harmful = "HARMFUL",
	Raid = "RAID",
	IncludeNameplateOnly = "INCLUDE_NAME_PLATE_ONLY",
	Player = "PLAYER",
	Cancelable = "CANCELABLE",
	NotCancelable = "NOT_CANCELABLE",
	Maw = "MAW",
};

LFF_WORLD_ELAPSED_TIMER_TYPES = Enum.WorldElapsedTimerTypes;

if (not LFF_WORLD_ELAPSED_TIMER_TYPES) then
	LFF_WORLD_ELAPSED_TIMER_TYPES = {
		None = 0,
		ChallengeMode = 1,
		ProvingGround = 2
	};
end

function LibFroznFunctions:IsSecretValue(value)
	if (issecretvalue) then
		return issecretvalue(value);
	end

	return false;
end

function LibFroznFunctions:HasTipTaintedWidgetContainer(tip)
	for _, child in next, { tip:GetChildren() } do
		if (self:IsSecretValue(child.shownWidgetCount)) then
			return true;
		end
	end

	return false;
end

function LibFroznFunctions:UnitIsBattlePet(unitID)
	if (UnitIsBattlePet) then
		return (not not UnitIsBattlePet(unitID));
	end

	return false;
end

function LibFroznFunctions:UnitIsWildBattlePet(unitID)
	if (UnitIsWildBattlePet) then
		return UnitIsWildBattlePet(unitID);
	end

	return false;
end

function LibFroznFunctions:UnitIsBattlePetCompanion(unitID)
	if (UnitIsBattlePetCompanion) then
		return UnitIsBattlePetCompanion(unitID);
	end

	return false;
end

function LibFroznFunctions:UnitIsMercenary(unitID)
	if (UnitIsMercenary) then
		return UnitIsMercenary(unitID);
	end

	return false;
end

function LibFroznFunctions:CreateColorFromHexString(hexColor)
	if (CreateColorFromHexString) then
		return CreateColorFromHexString(hexColor);
	end

	if (#hexColor == 8) then
		local function ExtractColorValueFromHex(str, index)
			return tonumber(str:sub(index, index + 1), 16) / 255;
		end

		local a, r, g, b = ExtractColorValueFromHex(hexColor, 1), ExtractColorValueFromHex(hexColor, 3), ExtractColorValueFromHex(hexColor, 5), ExtractColorValueFromHex(hexColor, 7);

		return CreateColor(r, g, b, a);
	else
		error("CreateColorFromHexString input must be hexadecimal digits in this format: AARRGGBB.");
	end
end

function LibFroznFunctions:SetupColorPickerAndShow(info)

	if (ColorPickerFrame) and (ColorPickerFrame.SetupColorPickerAndShow) then
		ColorPickerFrame:SetupColorPickerAndShow(info);
		return;
	end

	OpenColorPicker(info);
end

function LibFroznFunctions:GetColorAlphaFromColorPicker()

	if (ColorPickerFrame) and (ColorPickerFrame.GetColorAlpha) then
		return ColorPickerFrame:GetColorAlpha();
	end

	return OpacitySliderFrame:GetValue();
end

function LibFroznFunctions:GetGlobalString(str)
	if (_G[str]) then
		return _G[str];
	end

	local locale = GetLocale();

	return LFF_GLOBAL_STRINGS[locale] and LFF_GLOBAL_STRINGS[locale][str];
end

function LibFroznFunctions:GetUnitFromTooltip(tooltip)

	if (TooltipUtil) then
		if tooltip:IsTooltipType(Enum.TooltipDataType.Unit) then
			local tooltipData = tooltip:GetPrimaryTooltipData();
			local guid = tooltipData.guid;
			local unit = guid and UnitTokenFromGUID(guid);

			local name = (not self:IsSecretValue(unit)) and unit and UnitName(unit);
			return name, unit, guid;
		end

		return;
	end

	return tooltip:GetUnit();
end

function LibFroznFunctions:HookScriptOnTooltipSetUnit(tip, callback)

	if (tip:HasScript("OnTooltipSetUnit")) then
		tip:HookScript("OnTooltipSetUnit", callback);
		return;
	end

	if (TooltipDataProcessor) then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, ...)
			if (self == tip) then
				callback(self, ...);
			end
		end);
	end
end

function LibFroznFunctions:GetItemFromTooltip(tooltip)

	if (TooltipUtil) then
		if (tooltip:IsTooltipType(Enum.TooltipDataType.Toy)) then
			local tooltipData = tooltip:GetTooltipData();
			local itemLink = C_ToyBox.GetToyLink(tooltipData.id);
			if (itemLink) then
				local name = C_Item.GetItemInfo(itemLink);
				return name, itemLink, tooltipData.id;
			end
		end

		return TooltipUtil.GetDisplayedItem(tooltip);
	end

	return tooltip:GetItem();
end

local LFF_ITEM_TOOLTIP_ITEM_LEVEL_MAXLINE = 4;
local LFF_ITEM_TOOLTIP_ITEM_LEVEL_PATTERN = ITEM_LEVEL:gsub("%%d", "(%%d+)");

function LibFroznFunctions:GetItemLevelByUnitAndInventorySlot(unitID, inventorySlotID)

	local itemTooltipData = LibFroznFunctions:GetTooltipInfo("GetInventoryItem", unitID, inventorySlotID);

	if (not itemTooltipData) or (type(itemTooltipData.lines) ~= "table") then
		return nil;
	end

	for i = 2, min(#itemTooltipData.lines, LFF_ITEM_TOOLTIP_ITEM_LEVEL_MAXLINE) do
		local lineLeftText = itemTooltipData.lines[i].leftText;

		if (type(lineLeftText) == "string") then
			local itemLevel = tonumber(lineLeftText:match(LFF_ITEM_TOOLTIP_ITEM_LEVEL_PATTERN));

			if (itemLevel) then
				return itemLevel;
			end
		end
	end
end

function LibFroznFunctions:HookScriptOnTooltipSetItem(tip, callback)

	if (tip:HasScript("OnTooltipSetItem")) then
		tip:HookScript("OnTooltipSetItem", callback);
		return;
	end

	if (TooltipDataProcessor) then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(self, ...)
			if (self == tip) then
				callback(self, ...);
			end
		end);
	end
end

function LibFroznFunctions:GetSpellFromTooltip(tooltip)

	if (TooltipUtil) then
		return TooltipUtil.GetDisplayedSpell(tooltip);
	end

	return tooltip:GetSpell();
end

function LibFroznFunctions:HookScriptOnTooltipSetSpell(tip, callback)

	if (tip:HasScript("OnTooltipSetSpell")) then
		tip:HookScript("OnTooltipSetSpell", callback);
		return;
	end

	if (TooltipDataProcessor) then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(self, ...)
			if (self == tip) then
				callback(self, ...);
			end
		end);
	end
end

function LibFroznFunctions:GetMawPower(mawPowerID)
	return LFF_MAWPOWERID_TO_MAWPOWER_LOOKUP[tonumber(mawPowerID)];
end

function LibFroznFunctions:GetSpellDataFromEnchant(enchantID)
	return LFF_ENCHANTID_TO_SPELLID_LOOKUP[tonumber(enchantID)];
end

function LibFroznFunctions:GetMountFromTooltip(tooltip)

	if (TooltipUtil) then
		if tooltip:IsTooltipType(Enum.TooltipDataType.Mount) then
			local tooltipData = tooltip:GetTooltipData();
			local id = tooltipData.id;
			local name = C_MountJournal.GetMountInfoByID(id);
			return name, id;
		end

		return;
	end

	local spellName, spellID = tooltip:GetSpell();
	local mountID = self:GetMountFromSpell(spellID);

	return spellName, mountID;
end

function LibFroznFunctions:GetMountFromSpell(spellID)

	if (C_MountJournal) and (C_MountJournal.GetMountFromSpell) then
		if (self:IsSecretValue(spellID)) then
			return nil;
		end

		return C_MountJournal.GetMountFromSpell(spellID) or LFF_SPELLID_TO_MOUNTID_LOOKUP[tonumber(spellID)];
	end

	return LFF_SPELLID_TO_MOUNTID_LOOKUP[tonumber(spellID)];
end

function LibFroznFunctions:GetMountFromItem(itemID)

	if (C_MountJournal) and (C_MountJournal.GetMountFromItem) then
		return C_MountJournal.GetMountFromItem(itemID) or LFF_ITEMID_TO_MOUNTID_LOOKUP[tonumber(itemID)];
	end

	return LFF_ITEMID_TO_MOUNTID_LOOKUP[tonumber(itemID)];
end

function LibFroznFunctions:IsMountCollected(mountID)

	if (C_MountJournal) and (C_MountJournal.GetMountInfoByID) then
		return select(11, C_MountJournal.GetMountInfoByID(mountID));
	end

	if (GetNumCompanions) then
		local numCompanionsOfMount = GetNumCompanions("MOUNT");

		if (numCompanionsOfMount) then
			for index = 1, numCompanionsOfMount do
				local creatureID = GetCompanionInfo("MOUNT", index);

				if (creatureID == mountID) then
					return true;
				end
			end

			return false;
		end
	end

	if (C_Container) and (C_Container.GetContainerNumSlots) then
		local lastBankBagSlot = ITEM_INVENTORY_BANK_BAG_OFFSET + NUM_BANKBAGSLOTS;
		local firstReagentBagSlot, lastReagentBagSlot = NUM_BAG_SLOTS + 1, ITEM_INVENTORY_BANK_BAG_OFFSET;

		for bagID = BANK_CONTAINER, lastBankBagSlot do
			if (bagID <= firstReagentBagSlot) or (bagID >= lastReagentBagSlot) then
				local numSlots = C_Container.GetContainerNumSlots(bagID);

				for slotIndex = 1, numSlots do
					local itemLink = C_Container.GetContainerItemLink(bagID, slotIndex);

					if (itemLink) then
						local linkType, itemID = itemLink:match("H?(%a+):(%d+)");

						if (itemID) then
							local mountIDFromItem = self:GetMountFromItem(itemID);

							if (mountIDFromItem == mountID) then
								return true;
							end
						end
					end
				end
			end
		end

		return false;
	end
end

function LibFroznFunctions:GetMouseFocus()

	if (GetMouseFoci) then
		local frames = GetMouseFoci();

		return frames and frames[1];
	end

	return GetMouseFocus();
end

function LibFroznFunctions:GetSpellInfo(spellIdentifier)

	if (C_Spell) and (C_Spell.GetSpellInfo) then
		if (not spellIdentifier) then
			return nil;
		end

		return C_Spell.GetSpellInfo(spellIdentifier);
	end

	local name, rank, iconID, castTime, minRange, maxRange, spellID, originalIconID = GetSpellInfo(spellIdentifier);

	return {
		name = name,
		iconID = iconID,
		castTime = castTime,
		minRange = minRange,
		maxRange = maxRange,
		spellID = spellID,
		originalIconID = originalIconID
	};
end

function LibFroznFunctions:GetSpellTexture(spellIdentifier)

	if (C_Spell) and (C_Spell.GetSpellTexture) then
		if (not spellIdentifier) then
			return nil;
		end

		return C_Spell.GetSpellTexture(spellIdentifier);
	end

	return GetSpellTexture(spellIdentifier);
end

function LibFroznFunctions:GetSpellSubtext(spellIdentifier)

	if (C_Spell) and (C_Spell.GetSpellSubtext) then
		if (not spellIdentifier) then
			return nil;
		end

		return C_Spell.GetSpellSubtext(spellIdentifier);
	end

	return GetSpellSubtext(spellIdentifier);
end

function LibFroznFunctions:GetSpellLink(spellIdentifier, glyphID)

	if (not self.hasWoWFlavor.realGetSpellLinkAvailable) then
		local spellInfo = self:GetSpellInfo(spellIdentifier);

		return format("|c%s|Hspell:%d:0|h[%s]|h|r", "FF71D5FF", spellInfo and spellInfo.spellID, spellInfo and spellInfo.name);
	end

	if (C_Spell) and (C_Spell.GetSpellLink) then
		if (not spellIdentifier) then
			return nil;
		end

		return C_Spell.GetSpellLink(spellIdentifier, glyphID);
	end

	return GetSpellLink(spellIdentifier);
end

LFF_BOOKTYPE_SPELL_OR_SPELLBANK_PLAYER = (C_SpellBook) and (C_SpellBook.GetSpellBookItemName) and (Enum.SpellBookSpellBank.Player) or BOOKTYPE_SPELL;
LFF_BOOKTYPE_PET_OR_SPELLBANK_PET = (C_SpellBook) and (C_SpellBook.GetSpellBookItemName) and (Enum.SpellBookSpellBank.Pet) or BOOKTYPE_PET;

function LibFroznFunctions:GetSpellBookItemName(index, bookTypeOrSpellBank)

	if (C_SpellBook) and (C_SpellBook.GetSpellBookItemName) then
		return C_SpellBook.GetSpellBookItemName(index, bookTypeOrSpellBank);
	end

	return GetSpellBookItemName(index, bookTypeOrSpellBank);
end

function LibFroznFunctions:GetSpellBookItemTexture(index, bookTypeOrSpellBank)

	if (C_SpellBook) and (C_SpellBook.GetSpellBookItemTexture) then
		return C_SpellBook.GetSpellBookItemTexture(index, bookTypeOrSpellBank);
	end

	return GetSpellBookItemTexture(index, bookTypeOrSpellBank);
end

LFF_SPELLBOOK_ITEM_TYPE = Enum.SpellBookItemType;

if (not LFF_SPELLBOOK_ITEM_TYPE) then
	LFF_SPELLBOOK_ITEM_TYPE = {
		None = 0,
		Spell = 1,
		FutureSpell = 2,
		PetAction = 3,
		Flyout = 4
	};
end

function LibFroznFunctions:GetSpellBookItemInfo(index, bookTypeOrSpellBank)

	if (C_SpellBook) and (C_SpellBook.GetSpellBookItemInfo) then
		return C_SpellBook.GetSpellBookItemInfo(index, bookTypeOrSpellBank);
	end

	local spellType, id = GetSpellBookItemInfo(index, bookTypeOrSpellBank);

	local spellTypeToSpellBookItemTypeLookup = {
		SPELL = LFF_SPELLBOOK_ITEM_TYPE.Spell,
		FUTURESPELL = LFF_SPELLBOOK_ITEM_TYPE.FutureSpell,
		PETACTION = LFF_SPELLBOOK_ITEM_TYPE.PetAction,
		FLYOUT = LFF_SPELLBOOK_ITEM_TYPE.Flyout
	};

	return {
		actionID = id,
		spellID = nil,
		itemType = (spellTypeToSpellBookItemTypeLookup[spellType] or LFF_SPELLBOOK_ITEM_TYPE.None),
		name = nil,
		subName = nil,
		iconID = nil,
		isPassive = nil,
		isOffSpec = nil,
		skillLineIndex = nil
	};
end

function LibFroznFunctions:HasPetSpells()

	if (C_SpellBook) and (C_SpellBook.HasPetSpells) then
		return C_SpellBook.HasPetSpells();
	end

	return HasPetSpells();
end

function LibFroznFunctions:GetQuestCurrencyInfo(itemType, currencyIndex)

	if (C_QuestOffer) and (C_QuestOffer.GetQuestRewardCurrencyInfo) then
		return C_QuestOffer.GetQuestRewardCurrencyInfo(itemType, currencyIndex);
	end

	local name, texture, quantity, quality = GetQuestCurrencyInfo(itemType, currencyIndex);
	local currencyID = GetQuestCurrencyID(itemType, currencyIndex);

	return {
		texture = texture,
		name = name,
		currencyID = currencyID,
		quality = quality,
		baseRewardAmount = nil,
		bonusRewardAmount = nil,
		totalRewardAmount = quantity,
		questRewardContextFlags = nil
	};
end

function LibFroznFunctions:GetQuestLogRewardCurrencyInfo(questID, currencyIndex, isChoice)

	if (C_QuestLog) and (C_QuestLog.GetQuestRewardCurrencyInfo) then
		return C_QuestLog.GetQuestRewardCurrencyInfo(questID, currencyIndex, isChoice);
	end

	local name, texture, quantity, currencyID, quality = GetQuestLogRewardCurrencyInfo(currencyIndex, questID, isChoice);

	return {
		texture = texture,
		name = name,
		currencyID = currencyID,
		quality = quality,
		baseRewardAmount = nil,
		bonusRewardAmount = nil,
		totalRewardAmount = quantity,
		questRewardContextFlags = nil
	};
end

function LibFroznFunctions:GetSpecialization(isInspect, isPet, specGroup)

	if (C_SpecializationInfo) and (C_SpecializationInfo.GetSpecialization) then
		return C_SpecializationInfo.GetSpecialization(isInspect, isPet, specGroup);
	end

	return GetSpecialization(isInspect, isPet, specGroup);
end

function LibFroznFunctions:GetSpecializationInfo(specIndex, isInspect, isPet, inspectTarget, sex)

	if (C_SpecializationInfo) and (C_SpecializationInfo.GetSpecializationInfo) then
		return C_SpecializationInfo.GetSpecializationInfo(specIndex, isInspect, isPet, inspectTarget, sex);
	end

	return GetSpecializationInfo(specIndex, isInspect, isPet, inspectTarget, sex);
end

local preMnDebuffDisplayInfo;

function LibFroznFunctions:GetDebuffDisplayInfoTable()

	if (AuraUtil) and (AuraUtil.GetDebuffDisplayInfoTable) then
		return AuraUtil.GetDebuffDisplayInfoTable();
	end

	if (not preMnDebuffDisplayInfo) then
		local debuffTypeColorMagic = DebuffTypeColor["Magic"];
		local debuffTypeColorCurse = DebuffTypeColor["Curse"];
		local debuffTypeColorDisease = DebuffTypeColor["Disease"];
		local debuffTypeColorPoison = DebuffTypeColor["Poison"];
		local debuffTypeColorNone = DebuffTypeColor["none"];

		preMnDebuffDisplayInfo = {
			["Magic"] = { color = CreateColor(debuffTypeColorMagic.r, debuffTypeColorMagic.g, debuffTypeColorMagic.b, 1), abbreviation = DEBUFF_SYMBOL_MAGIC, basicAtlas = "ui-debuff-border-magic-noicon", dispelAtlas = "ui-debuff-border-magic-icon" },
			["Curse"] = { color = CreateColor(debuffTypeColorCurse.r, debuffTypeColorCurse.g, debuffTypeColorCurse.b, 1), abbreviation = DEBUFF_SYMBOL_CURSE, basicAtlas = "ui-debuff-border-curse-noicon", dispelAtlas = "ui-debuff-border-curse-icon" },
			["Disease"] = { color = CreateColor(debuffTypeColorDisease.r, debuffTypeColorDisease.g, debuffTypeColorDisease.b, 1), abbreviation = DEBUFF_SYMBOL_DISEASE, basicAtlas = "ui-debuff-border-disease-noicon", dispelAtlas = "ui-debuff-border-disease-icon" },
			["Poison"] = { color = CreateColor(debuffTypeColorPoison.r, debuffTypeColorPoison.g, debuffTypeColorPoison.b, 1), abbreviation = DEBUFF_SYMBOL_POISON, basicAtlas = "ui-debuff-border-poison-noicon", dispelAtlas = "ui-debuff-border-poison-icon" },

			["None"] = { color = CreateColor(debuffTypeColorNone.r, debuffTypeColorNone.g, debuffTypeColorNone.b, 1), abbreviation = "", basicAtlas = "ui-debuff-border-default-noicon" },
		};
	end

	return preMnDebuffDisplayInfo;
end

local dispelTypeColorCurve;

function LibFroznFunctions:GetDispelTypeColor(dispelName, unitIDIfDispelNameIsSecretValue, auraInstanceIDIfDispelNameIsSecretValue)

	local debuffDisplayInfoTable;

	if (self:IsSecretValue(dispelName)) then
		if (not dispelTypeColorCurve) then
			debuffDisplayInfoTable = self:GetDebuffDisplayInfoTable();

			dispelTypeColorCurve = C_CurveUtil.CreateColorCurve();

			dispelTypeColorCurve:SetType(Enum.LuaCurveType.Step);
			dispelTypeColorCurve:AddPoint(0, debuffDisplayInfoTable["None"].color);
			dispelTypeColorCurve:AddPoint(1, debuffDisplayInfoTable["Magic"].color);
			dispelTypeColorCurve:AddPoint(2, debuffDisplayInfoTable["Curse"].color);
			dispelTypeColorCurve:AddPoint(3, debuffDisplayInfoTable["Disease"].color);
			dispelTypeColorCurve:AddPoint(4, debuffDisplayInfoTable["Poison"].color);
			dispelTypeColorCurve:AddPoint(11, debuffDisplayInfoTable["Bleed"].color);
		end

		return C_UnitAuras.GetAuraDispelTypeColor(unitIDIfDispelNameIsSecretValue, auraInstanceIDIfDispelNameIsSecretValue, dispelTypeColorCurve);
	end

	debuffDisplayInfoTable = self:GetDebuffDisplayInfoTable();

	return (debuffDisplayInfoTable[dispelName]) and (debuffDisplayInfoTable[dispelName].color) or (debuffDisplayInfoTable["None"].color);
end

function LibFroznFunctions:ReplaceText(text, replacements, ...)
	local newText = tostring(text);

	if (type(replacements) == "table") then
		for key, replacement in pairs(replacements) do
			newText = string.gsub(newText, key, replacement);
		end
	end

	return string.format(newText, ...);
end

function LibFroznFunctions:FormatText(text, replacements, ...)
	local newText = tostring(text);

	if (type(replacements) == "table") then
		for key, replacement in pairs(replacements) do
			newText = string.gsub(newText, "{" .. key .. "}", replacement);
		end
	end

	return string.format(newText, ...);
end

function LibFroznFunctions:RemovePatternFromEndOfTextMultipleTimes(text, pattern)
	local newText = tostring(text);

	newText = newText:gsub(pattern .. "$", "");

	if (newText == text) then
		return newText;
	end

	return self:RemovePatternFromEndOfTextMultipleTimes(newText, pattern);
end

function LibFroznFunctions:RemoveColorsFromText(text)
	return tostring(text):gsub("|c%x%x%x%x%x%x%x%x(.-)|r", "%1");
end

function LibFroznFunctions:CamelCaseText(text)
	local newText = tostring(text);

	return (newText:lower():gsub("^%l", string.upper));
end

local numberAbbrevOptions;

function LibFroznFunctions:FormatNumber(number, abbreviate, numberIsSecretValue)
	local realNumber = tonumber(number);

	if (abbreviate) then

		local BILLION_NUMBER = 10^9;
		local locale = GetLocale();

		if (self:ExistsInTable(locale, { "frFR", "esMX", "esES" })) then
			BILLION_NUMBER = 10^12
		end

		if (numberIsSecretValue) or (self:IsSecretValue(number)) then
			if (not numberAbbrevOptions) then
				numberAbbrevOptions = {
					config = CreateAbbreviateConfig({
						[1] = {
							breakpoint = BILLION_NUMBER,
							abbreviation = "b",
							significandDivisor = BILLION_NUMBER / 100,
							fractionDivisor = 100,
							abbreviationIsGlobal = false
						},
						[2] = {
							breakpoint = 1000000000,
							abbreviation = "m",
							significandDivisor = 1000000,
							fractionDivisor = 1,
							abbreviationIsGlobal = false
						},
						[3] = {
							breakpoint = 10000000,
							abbreviation = "m",
							significandDivisor = 100000,
							fractionDivisor = 10,
							abbreviationIsGlobal = false
						},
						[4] = {
							breakpoint = 1000000,
							abbreviation = "m",
							significandDivisor = 10000,
							fractionDivisor = 100,
							abbreviationIsGlobal = false
						},
						[5] = {
							breakpoint = 100000,
							abbreviation = "k",
							significandDivisor = 1000,
							fractionDivisor = 1,
							abbreviationIsGlobal = false
						},
						[6] = {
							breakpoint = 10000,
							abbreviation = "k",
							significandDivisor = 100,
							fractionDivisor = 10,
							abbreviationIsGlobal = false
						},
						[7] = {
							breakpoint = 0.1,
							abbreviation = "",
							significandDivisor = 1,
							fractionDivisor = 1,
							abbreviationIsGlobal = false
						}
					})
				};
			end

			return AbbreviateNumbers(realNumber, numberAbbrevOptions);
		else
			local absRealNumber = math.abs(realNumber);
			local abbreviatedRealNumber, abbreviatedFormat;

			if (absRealNumber >= BILLION_NUMBER) then
				abbreviatedFormat = "%0.2fb";
				abbreviatedRealNumber = realNumber / BILLION_NUMBER;
			elseif (absRealNumber >= 1000000000) then
				abbreviatedFormat = "%.0fm";
				abbreviatedRealNumber = realNumber / 1000000;
			elseif (absRealNumber >= 10000000) then
				abbreviatedFormat = "%.1fm";
				abbreviatedRealNumber = realNumber / 1000000;
			elseif (absRealNumber >= 1000000) then
				abbreviatedFormat = "%.2fm";
				abbreviatedRealNumber = realNumber / 1000000;
			elseif (absRealNumber >= 100000) then
				abbreviatedFormat = "%.0fk";
				abbreviatedRealNumber = realNumber / 1000;
			elseif (absRealNumber >= 10000) then
				abbreviatedFormat = "%.1fk";
				abbreviatedRealNumber = realNumber / 1000;
			else
				abbreviatedFormat = "%.0f";
				abbreviatedRealNumber = realNumber;
			end

			return string.format(abbreviatedFormat, abbreviatedRealNumber);
		end
	end

	return BreakUpLargeNumbers(realNumber);
end

function LibFroznFunctions:ConvertToTable(obj)
	return (type(obj) == "table") and obj or { obj };
end

function LibFroznFunctions:IsTableEmpty(tab)

	if (type(tab) ~= "table") then
		return;
	end

	return (next(tab) == nil);
end

function LibFroznFunctions:RemoveFromTable(tab, removeFn)

	if (type(tab) ~= "table") then
		return 0;
	end

	local tabLength = #tab;
	local secondIndex = 0;

	for index = 1, tabLength do
		if (removeFn(tab[index])) then
			tab[index] = nil;
		else
			secondIndex = secondIndex + 1;

			if (index ~= secondIndex) then
				tab[secondIndex] = tab[index];
				tab[index] = nil;
			end
		end
	end

	return tabLength - secondIndex;
end

function LibFroznFunctions:RemoveAllFromTable(tab, shallow)

	if (type(tab) ~= "table") then
		return;
	end

	if (not shallow) then
		for key, value in pairs(tab) do
			if (type(value) == "table") then
				self:RemoveAllFromTable(value);
			end
		end
	end

	wipe(tab);
end

function LibFroznFunctions:ChainTables(leadingTable, alternateTable)
	local oldLeadingTableMetatable = getmetatable(leadingTable);

	return setmetatable(leadingTable, {
		__index = function(tab, index)

			local value = alternateTable[index];

			if (value ~= nil) then
				return value;
			end

			if (not oldLeadingTableMetatable) or (not oldLeadingTableMetatable.__index) then
				return;
			end

			if (type(oldLeadingTableMetatable.__index) == "table") then
				return oldLeadingTableMetatable.__index[index];
			end

			return oldLeadingTableMetatable.__index(tab, index);
		end
	});
end

local pushArray = {
	__index = {
		Clear = function(tab)
			wipe(tab);
			tab.count = 0;
		end,
		secretValuesCount = 0,
		Push = function(tab, value)
			tab.next = value;
		end,
		PushUnique = function(tab, value)
			if (tab:Contains(value)) then
				return;
			end
			tab.next = value;
		end,
		PushUniqueOnTop = function(tab, value)
			tab:Remove(value);
			tab.next = value;
		end,
		count = 0,
		GetCount = function(tab)
			return tab.count;
		end,
		Contains = function(tab, value)
			if (not LibFroznFunctions:IsSecretValue(value)) then
				for _, _value in ipairs(tab) do
					if (not LibFroznFunctions:IsSecretValue(_value)) and (_value == value) then
						return true;
					end
				end
			end
			return false;
		end,
		Pop = function(tab)
			if (tab.count > 0) then
				local value = rawget(tab, tab.count);
				tab.last = nil;
				return value;
			end
		end,
		Remove = function(tab, value)
			local itemsRemoved = 0;
			if (not LibFroznFunctions:IsSecretValue(value)) then
				itemsRemoved = LibFroznFunctions:RemoveFromTable(tab, function(_value)
					return (not LibFroznFunctions:IsSecretValue(_value)) and (_value == value);
				end);
				tab.count = tab.count - itemsRemoved;
			end
			return itemsRemoved;
		end,
		Concat = function(tab, sep)
			if (tab.secretValuesCount > 0) then
				local str = "";
				local first = true;
				for _, value in ipairs(tab) do
					if (first) then
						str = str .. value;
					else
						str = str .. sep .. value;
					end
				end
				return str;
			end
			return table.concat(tab, sep);
		end
	},
	__newindex = function(tab, key, value)
		local valueIsSecretValue = LibFroznFunctions:IsSecretValue(value);
		if (key == "next") then
			if (valueIsSecretValue) or (value ~= nil) then
				tab.count = tab.count + 1;
				tab.last = value;
			end
		elseif (key == "last") then
			if (tab.count > 0) then
				local _value = rawget(tab, tab.count);
				rawset(tab, tab.count, value);
				if (not valueIsSecretValue) and (value == nil) then
					tab.count = tab.count - 1;
					if (LibFroznFunctions:IsSecretValue(_value)) then
						tab.secretValuesCount = tab.secretValuesCount - 1;
					end
				else
					if (valueIsSecretValue) then
						tab.secretValuesCount = tab.secretValuesCount + 1;
					end
				end
			end
		else
			local _value = rawget(tab, key);
			rawset(tab, key, value);
			if (not LibFroznFunctions:IsSecretValue(_value)) and (valueIsSecretValue) then
				tab.secretValuesCount = tab.secretValuesCount + 1;
			elseif (LibFroznFunctions:IsSecretValue(_value)) and (not valueIsSecretValue) then
				tab.secretValuesCount = tab.secretValuesCount - 1;
			end
		end
	end
};

function LibFroznFunctions:CreatePushArray(optionalTable)
	return setmetatable(optionalTable or {}, pushArray);
end

function LibFroznFunctions:CreateLinkedTableFromTableWithKey(originalTable, keyFromOriginalTable)
	local linkedTableMeta = {
		__index = function(tab, key, arg1)
			if (key == "__GetLinkedTable") then
				return originalTable[keyFromOriginalTable];
			end

			return originalTable[keyFromOriginalTable][key];
		end,
		__newindex = function(tab, key, value)
			originalTable[keyFromOriginalTable][key] = value;
		end,
		__call = function(tab, ...)
			return originalTable(...);
		end
	};

	return setmetatable({}, linkedTableMeta);
end

function LibFroznFunctions:ExistsInTable(value, tab)

	if (type(tab) ~= "table") then
		return;
	end

	for _, _value in ipairs(tab) do
		if (_value == value) then
			return true;
		end
	end

	return false;
end

function LibFroznFunctions:TableEqualsTable(tab, otherTab, shallow)

	if (type(tab) ~= "table") then
		return false;
	end
	if (type(otherTab) ~= "table") then
		return false;
	end

	for key, value in pairs(tab) do
		local otherValue = otherTab[key];

		if (value ~= otherValue) then
			return false;
		end
		if (not shallow) and (type(value) == "table") then
			if (not self:TableEqualsTable(value, otherValue)) then
				return false;
			end
		end
	end
	for otherKey, otherValue in pairs(otherTab) do
		local value = tab[otherKey];

		if (otherValue ~= value) then
			return false;
		end
		if (type(otherValue) == "table") then
			if (not shallow) and (not self:TableEqualsTable(otherValue, value)) then
				return false;
			end
		end
	end

	return true;
end

function LibFroznFunctions:CallFunctionAndSuppressErrorMessageAndSpeech(func)

	if (type(func) ~= "function") then
		return;
	end

	UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE");

	local values = { func() };

	UIErrorsFrame:RegisterEvent("UI_ERROR_MESSAGE");

	return unpack(values);
end

function LibFroznFunctions:GetValueFromObjectByPath(obj, path)
	local currentObject = obj;

	for partOfPath in tostring(path):gmatch("([^.]+)") do
		if (type(currentObject) ~= "table") then
			return;
		end

		currentObject = currentObject[partOfPath];
	end

	return currentObject;
end

function LibFroznFunctions:MixinMissingObjects(obj, ...)
	for i = 1, select("#", ...) do
		local mixin = select(i, ...);

		for k, v in pairs(mixin) do
			if (obj[k] == nil) then
				obj[k] = v;
			end
		end
	end

	return obj;
end

function LibFroznFunctions:MixinDifferingObjects(obj, ...)
	for i = 1, select("#", ...) do
		local mixin = select(i, ...);

		for k, v in pairs(mixin) do
			if (obj[k] ~= v) then
				obj[k] = v;
			end
		end
	end

	return obj;
end

function LibFroznFunctions:MixinWholeObjects(obj, ...)
	local keysProcessed = {};

	for i = 1, select("#", ...) do
		local mixin = select(i, ...);

		for k, v in pairs(mixin) do
			if (obj[k] ~= v) then
				obj[k] = v;
			end

			keysProcessed[k] = true;
		end
	end

	for k, v in pairs(obj) do
		if (not keysProcessed[k]) then
			obj[k] = nil;
		end
	end

	return obj;
end

function LibFroznFunctions:CallFunctionDelayed(waitSeconds, fn)
	if (waitSeconds) then
		C_Timer.After(waitSeconds, fn);
	else
		fn();
	end
end

function LibFroznFunctions:HookSecureFuncIfExists(tab, functionName, hookfunc)
	local realTab, realFunctionName;

	if (type(tab) == "table") then
		realTab = tab;
		realFunctionName = functionName;
	else
		realTab = _G;
		realFunctionName = tab;
	end

	if (type(realTab[realFunctionName]) ~= "function") then
		return;
	end

	hooksecurefunc(tab, functionName, hookfunc);
end

function LibFroznFunctions:RegisterEventIfExists(frame, eventName)
	if (not C_EventUtils.IsEventValid(eventName)) then
		return;
	end

	return frame:RegisterEvent(eventName);
end

function LibFroznFunctions:RegisterUnitEventIfExists(frame, eventName, ...)
	if (not C_EventUtils.IsEventValid(eventName)) then
		return;
	end

	return frame:RegisterUnitEvent(eventName, ...);
end

function LibFroznFunctions:UnregisterEventIfExists(frame, eventName)
	if (not C_EventUtils.IsEventValid(eventName)) then
		return;
	end

	return frame:UnregisterEvent(eventName);
end

local groupsWithItemsForGroupEvents = {};

function LibFroznFunctions:RegisterForGroupEvents(group, callbacksForEvent, name, disabled)

	if (type(group) ~= "string") or (group == "") or (type(callbacksForEvent) ~= "table") then
		return;
	end

	local itemGroup;

	if (not groupsWithItemsForGroupEvents[group]) then

		groupsWithItemsForGroupEvents[group] = self:CreatePushArray();
		itemGroup = groupsWithItemsForGroupEvents[group];
	else
		itemGroup = groupsWithItemsForGroupEvents[group];
	end

	itemGroup:Push({
		name = name,
		disabled = disabled,
		callbacks = callbacksForEvent
	});
end

function LibFroznFunctions:FireGroupEvent(group, eventName, ...)

	if (type(group) ~= "string") or (group == "") or (type(eventName) ~= "string") then
		return;
	end

	local itemGroup = groupsWithItemsForGroupEvents[group];

	if (not itemGroup) then
		return;
	end

	for _, item in ipairs(itemGroup) do
		if (not item.disabled) and (item.callbacks) and (item.callbacks[eventName]) then
			item.callbacks[eventName](item.callbacks, ...);
		end
	end
end

function LibFroznFunctions:AddMessageToChatFrame(message, ...)
	(SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME):AddMessage(message, ...);
end

function LibFroznFunctions:RegisterAddOnCategory(frame, categoryName, parentCategoryName)

	if (Settings) and (Settings.RegisterAddOnCategory) then

		frame.OnCommit = frame.okay;
		frame.OnDefault = frame.default;
		frame.OnRefresh = frame.refresh;

		if (parentCategoryName) then
			local category = Settings.GetCategory(parentCategoryName);
			local subcategory, layout = Settings.RegisterCanvasLayoutSubcategory(category, frame, categoryName, categoryName);
			subcategory.ID = categoryName;
		else
			local category, layout = Settings.RegisterCanvasLayoutCategory(frame, categoryName, categoryName);
			category.ID = categoryName;

			Settings.RegisterAddOnCategory(category);
		end

		return;
	end

	frame.name = categoryName;
	frame.parent = parentCategoryName;

	InterfaceOptions_AddCategory(frame);
end

function LibFroznFunctions:OpenAddOnCategory(categoryName, subcategoryName)

	if (Settings) and (Settings.OpenToCategory) then

		for index, tbl in ipairs(SettingsPanel:GetCategoryList().groups) do
			local categories = tbl.categories;

			for index, category in ipairs(categories) do
				if (category:GetName() == categoryName) then
					Settings.OpenToCategory(category:GetID());

					local categoryList = SettingsPanel:GetCategoryList();
					local categoryElementData = categoryList:FindCategoryElementData(category)

					if (categoryElementData) then
						categoryList.ScrollBox:ScrollToElementData(categoryElementData, ScrollBoxConstants.AlignNearest);
					end

					if (subcategoryName) then
						local subCategories = category:GetSubcategories();

						for index, subcategory in ipairs(subCategories) do
							if (subcategory:GetName() == subcategoryName) then
								SettingsPanel:SelectCategory(subcategory);

								local subCategoryElementData = categoryList:FindCategoryElementData(subcategory)

								if (subCategoryElementData) then
									categoryList.ScrollBox:ScrollToElementData(subCategoryElementData, ScrollBoxConstants.AlignNearest);
								end

								return;
							end
						end
					end

					return;
				end
			end
		end

		return;
	end

	if (not InterfaceOptionsFrame:IsShown()) then
		InterfaceOptionsFrame_Show();
	end

	InterfaceOptionsFrame_OpenToCategory(categoryName);

	if (subcategoryName) then
		InterfaceOptionsFrame_OpenToCategory(subcategoryName);
	end
end

function LibFroznFunctions:ExpandAddOnCategory(categoryName)

	if (Settings) and (Settings.CreateCategory) then
		for index, tbl in ipairs(SettingsPanel:GetCategoryList().groups) do
			for index, category in ipairs(tbl.categories) do
				if (category:GetName() == categoryName) then
					if (not category.expanded) then
						category.expanded = true;
						SettingsPanel:GetCategoryList():CreateCategories();
					end

					return;
				end
			end
		end

		return;
	end

	local function SecureNext(elements, key)
		return securecall(next, elements, key);
	end

	local elementToDisplay;

	for i, element in SecureNext, INTERFACEOPTIONS_ADDONCATEGORIES do
		if (categoryName) and (element.name) and (element.name == categoryName) then
			elementToDisplay = element;
			break;
		end
	end

	if (not elementToDisplay) then
		return;
	end

	local buttons = InterfaceOptionsFrameAddOns.buttons;

	for i, button in SecureNext, buttons do
		if (elementToDisplay.name) and (button.element) and ((button.element.name == elementToDisplay.name) and (button.element.collapsed)) then
			OptionsListButtonToggle_OnClick(button.toggle);
		end
	end
end

function LibFroznFunctions:RegisterNewSlashCommands(modName, slashCommands, callbackForSlashCommands)

	if (type(modName) ~= "string") or (modName == "") or (type(slashCommands) ~= "string") and (type(slashCommands) ~= "table") or (type(callbackForSlashCommands) ~= "function") then
		return;
	end

	local preparedModName = modName:gsub(" ", ""):upper();
	local preparedSlashCommands = self:ConvertToTable(slashCommands);
	local index = 0;
	local keyForPreparedSlashCommand;

	for _, slashCommand in ipairs(preparedSlashCommands) do
		if (type(slashCommand) == "string") then
			local preparedSlashCommand = slashCommand:gsub(" ", ""):gsub("/", ""):lower();

			if (preparedSlashCommand ~= "") then

				repeat
					index = index + 1;
					keyForPreparedSlashCommand = "SLASH_" .. preparedModName .. index;
				until (not _G[keyForPreparedSlashCommand]);

				_G[keyForPreparedSlashCommand] = "/" .. preparedSlashCommand;
			end
		end
	end

	if (index > 0) then
		SlashCmdList[preparedModName] = callbackForSlashCommands;
	end
end

function LibFroznFunctions:IsAddOnEnabled(indexOrName)
	local loadable, reason = C_AddOns.IsAddOnLoadable(indexOrName, UnitGUID("player"), true);

	return loadable;
end

function LibFroznFunctions:IsAddOnFinishedLoading(indexOrName)
	local loaded, finished = C_AddOns.IsAddOnLoaded(indexOrName);

	return loaded and finished;
end

local LibAceDB;

function LibFroznFunctions:CreateDbWithLibAceDB(tblNameOrObject, defaultConfig)

	if (not LibAceDB) then
		LibAceDB = LibStub:GetLibrary("AceDB-3.0");
	end

	local tbl;

	if (type(tblNameOrObject) == "string") then

		tbl = self:GetValueFromObjectByPath(_G, tblNameOrObject);
	else
		tbl = tblNameOrObject;
	end

	local orgConfig;

	if (type(tbl) == "table") and (not tbl.profiles) then
		orgConfig = tbl;
	end

	local db = self:GetDbFromLibAceDB(tblNameOrObject);

	if (db) then

		if (defaultConfig) then
			local newDefaults = db.defaults.profile;

			MergeTable(newDefaults, defaultConfig);
			db:RegisterDefaults({ profile = newDefaults });
		end
	else

		db = LibAceDB:New(tblNameOrObject, (defaultConfig and { profile = defaultConfig } or nil), true);
	end

	if (orgConfig) then
		local cfg = db.profile;

		MergeTable(cfg, orgConfig);
	end

	return db, self:CreateLinkedTableFromTableWithKey(db, "profile");
end

function LibFroznFunctions:GetDbFromLibAceDB(tblNameOrObject)

	if (not LibAceDB) then
		LibAceDB = LibStub:GetLibrary("AceDB-3.0");
	end

	local tbl;

	if (type(tblNameOrObject) == "string") then

		tbl = self:GetValueFromObjectByPath(_G, tblNameOrObject);
	else
		tbl = tblNameOrObject;
	end

	if (type(tbl) ~= "table") then
		return nil;
	end

	for db in pairs(LibAceDB.db_registry) do
		if (not db.parent) and (db.sv == tbl) then
			return db;
		end
	end

	return nil;
end

function LibFroznFunctions:GetProfilesFromDbFromLibAceDB(db, noCurrentProfile, noDefaultProfile)

	local profilesToIgnore = {};

	if (noCurrentProfile) then
		local currentProfile = db:GetCurrentProfile();

		tinsert(profilesToIgnore, currentProfile);
	end

	if (noDefaultProfile) then
		tinsert(profilesToIgnore, "Default");
	end

	local profiles = {};

	for _, name in ipairs(db:GetProfiles()) do
		if (not self:ExistsInTable(name, profilesToIgnore)) then
			tinsert(profiles, name);
		end
	end

	return profiles;
end

function LibFroznFunctions:CreateColorSmart(colorDefinition, asBytes)
	if (type(colorDefinition) == "table") then
		if (colorDefinition.r) and (colorDefinition.g) and (colorDefinition.b) then
			return asBytes and CreateColorFromBytes(colorDefinition.r, colorDefinition.g, colorDefinition.b, colorDefinition.a or 255) or CreateColor(colorDefinition.r, colorDefinition.g, colorDefinition.b, colorDefinition.a or 1);
		end

		local r, g, b, a = unpack(colorDefinition);

		return asBytes and CreateColorFromBytes(r, g, b, a or 255) or CreateColor(r, g, b, a or 1);
	end

	if (type(colorDefinition) ~= "string") then
		return;
	end

	local hexA, hexR, hexG, hexB = colorDefinition:gsub("|c", ""):match("(%2x)(%2x)(%2x)(%2x)");

	return hexA and CreateColorFromBytes(tonumber("0x" .. hexR), tonumber("0x" .. hexG), tonumber("0x" .. hexB), tonumber("0x" .. hexA));
end

local function getClassColor(classFile, customClassColors)
	local classColor;

	if (customClassColors) then
		classColor = customClassColors[classFile];

		if (classColor) then
			return classColor;
		end
	end

	if (CUSTOM_CLASS_COLORS) then
		classColor = CUSTOM_CLASS_COLORS[classFile];

		if (classColor) then

			if (type(classColor.WrapTextInColorCode) ~= "function") then
				classColor = CreateColor(classColor.r, classColor.g, classColor.b, classColor.a);
			end

			return classColor;
		end
	end

	classColor = RAID_CLASS_COLORS[classFile];

	return classColor;
end

function LibFroznFunctions:GetClassColor(classID, alternateClassIDIfNotFound, customClassColors)
	local classInfo = ((not self:IsSecretValue(classID)) and classID and C_CreatureInfo.GetClassInfo(classID)) or (alternateClassIDIfNotFound and C_CreatureInfo.GetClassInfo(alternateClassIDIfNotFound));

	return classInfo and getClassColor(classInfo.classFile, customClassColors);
end

function LibFroznFunctions:GetClassColorByClassFile(classFile, alternateClassFileIfNotFound)
	return ((not self:IsSecretValue(classFile)) and getClassColor(classFile, customClassColors)) or (alternateClassFileIfNotFound and getClassColor(alternateClassFileIfNotFound, customClassColors));
end

local powerTypeToPowerTokenLookup = {
	[Enum.PowerType.Mana] = "MANA",
	[Enum.PowerType.Rage] = "RAGE",
	[Enum.PowerType.Focus] = "FOCUS",
	[Enum.PowerType.Energy] = "ENERGY",
	[Enum.PowerType.Happiness] = "HAPPINESS",
	[Enum.PowerType.Runes] = "RUNES",
	[Enum.PowerType.RunicPower] = "RUNIC_POWER",
	[Enum.PowerType.SoulShards] = "SOUL_SHARDS",
	[Enum.PowerType.LunarPower] = "LUNAR_POWER",
	[Enum.PowerType.HolyPower] = "HOLY_POWER",
	[Enum.PowerType.Maelstrom] = "MAELSTROM",
	[Enum.PowerType.Chi] = "CHI",
	[Enum.PowerType.Insanity] = "INSANITY",
	[Enum.PowerType.ComboPoints] = "COMBO_POINTS",
	[Enum.PowerType.ArcaneCharges] = "ARCANE_CHARGES",
	[Enum.PowerType.Fury] = "FURY",
	[Enum.PowerType.Pain] = "PAIN",
	[Enum.PowerType.Essence] = "ESSENCE",
	[Enum.PowerType.Balance] = "BALANCE"
};

function LibFroznFunctions:GetPowerColor(powerType, alternatePowerTypeIfNotFound)
	return self:CreateColorSmart((powerTypeToPowerTokenLookup[powerType] and GetPowerBarColor(powerTypeToPowerTokenLookup[powerType])) or (powerTypeToPowerTokenLookup[alternatePowerTypeIfNotFound] and GetPowerBarColor(powerTypeToPowerTokenLookup[alternatePowerTypeIfNotFound])));
end

LFF_ITEM_QUALITY = CopyTable(Enum.ItemQuality);

if (LFF_ITEM_QUALITY.Standard) then
	LFF_ITEM_QUALITY.Common = LFF_ITEM_QUALITY.Standard;
	LFF_ITEM_QUALITY.Standard = nil;
end
if (LFF_ITEM_QUALITY.Good) then
	LFF_ITEM_QUALITY.Uncommon = LFF_ITEM_QUALITY.Good;
	LFF_ITEM_QUALITY.Good = nil;
end

if (LFF_ITEM_QUALITY.Superior) then
	LFF_ITEM_QUALITY.Rare = LFF_ITEM_QUALITY.Superior;
	LFF_ITEM_QUALITY.Superior = nil;
end

function LibFroznFunctions:GetItemQualityColor(quality, alternateQualityIfNotFound)

	if (ColorManager) then
		local itemQualityColor = ColorManager.GetColorDataForItemQuality(quality);
		local itemQualityColorMixin = (itemQualityColor and itemQualityColor.color);

		if (not itemQualityColorMixin) then
			itemQualityColor = ColorManager.GetColorDataForItemQuality(alternateQualityIfNotFound);
			itemQualityColorMixin = (itemQualityColor and itemQualityColor.color);
		end

		return itemQualityColorMixin;
	end

	local itemQualityColor = ITEM_QUALITY_COLORS[quality];
	local itemQualityColorMixin = (itemQualityColor and itemQualityColor.color);

	if (not itemQualityColorMixin) then
		itemQualityColor = ITEM_QUALITY_COLORS[alternateQualityIfNotFound];
		itemQualityColorMixin = (itemQualityColor and itemQualityColor.color);
	end

	return itemQualityColorMixin;
end

function LibFroznFunctions:GetDifficultyColorForUnit(unitID)

	if (not unitID) then
		return;
	end

	local isBattlePet = self:UnitIsBattlePet(unitID);
	local unitLevel = isBattlePet and UnitBattlePetLevel(unitID) or UnitLevel(unitID) or -1;

	local difficultyColor;

	if (unitLevel == -1) then
		difficultyColor = QuestDifficultyColors["impossible"];
	else
		difficultyColor = GetDifficultyColor and GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unitID)) or GetCreatureDifficultyColor(unitLevel);
	end

	return self:CreateColorSmart(difficultyColor);
end

function LibFroznFunctions:GetDifficultyColorForQuest(questID, questLevel)

	if (C_QuestLog.IsWorldQuest) and (questID) and (C_QuestLog.IsWorldQuest(questID)) then
		local tagInfo = C_QuestLog.GetQuestTagInfo(questID);
		local worldQuestQuality = (tagInfo and tagInfo.quality or Enum.WorldQuestQuality.Common);

		if (ColorManager) then
			return ColorManager.GetColorDataForWorldQuestQuality(worldQuestQuality).color;
		end

		return WORLD_QUEST_QUALITY_COLORS[worldQuestQuality].color;
	end

	if (GetDifficultyColor) and (not questID) then
		return;
	end

	local difficultyColor = GetDifficultyColor and GetDifficultyColor(C_PlayerInfo.GetContentDifficultyQuestForPlayer(questID)) or GetQuestDifficultyColor((type(questLevel) == "number") and questLevel or 0);

	return self:CreateColorSmart(difficultyColor);
end

function LibFroznFunctions:CreateMarkupForRoleIcon(role)
	local atlas

	if (role == "TANK") then
		atlas = "UI-LFG-RoleIcon-Tank-Micro";
	elseif (role == "DAMAGER") then
		atlas = "UI-LFG-RoleIcon-DPS-Micro";
	elseif (role == "HEALER") then
		atlas = "UI-LFG-RoleIcon-Healer-Micro";
	else
		return;
	end

	local atlasInfo = C_Texture.GetAtlasInfo(atlas);

	return CreateTextureMarkup("Interface\\LFGFrame\\UILFGPrompts", 2048, 2048, nil, nil, atlasInfo.leftTexCoord + (10 / 2048), atlasInfo.rightTexCoord - (15 / 2048), atlasInfo.topTexCoord + (10 / 2048), atlasInfo.bottomTexCoord - (15 / 2048));
end

function LibFroznFunctions:CreateMarkupForClassIcon(classIcon)

	if (type(classIcon) ~= "number") and (type(classIcon) ~= "string") then
		return;
	end

	return CreateTextureMarkup(classIcon, 64, 64, nil, nil, 0.07, 0.93, 0.07, 0.93);
end

function LibFroznFunctions:GetAnchorPoints(frame)

	if (frame:IsForbidden()) then
		return;
	end

	local anchorPoints = {};

	for pointIndex = 1, frame:GetNumPoints() do
		tinsert(anchorPoints, { frame:GetPoint(pointIndex) });
	end

	return anchorPoints;
end

function LibFroznFunctions:SetAnchorPoints(frame, anchorPoints)

	if (frame:IsForbidden()) then
		return;
	end

	frame:ClearAllPoints();

	for _, anchorPoint in ipairs(anchorPoints) do
		frame:SetPoint(unpack(anchorPoint));
	end
end

local anchorToAnchorPointSideLookup = {
	TOP = "TOP",
	TOPLEFT = "TOP",
	TOPRIGHT = "TOP",
	BOTTOM = "BOTTOM",
	BOTTOMLEFT = "BOTTOM",
	BOTTOMRIGHT = "BOTTOM",
	LEFT = "LEFT",
	RIGHT = "RIGHT"
};

function LibFroznFunctions:GetAnchorPointSide(anchorPoint)
	return anchorToAnchorPointSideLookup[anchorPoint];
end

local anchorToVerticallyMirroredAnchorPointLookup = {
	TOP = "TOP",
	TOPLEFT = "TOPRIGHT",
	TOPRIGHT = "TOPLEFT",
	BOTTOM = "BOTTOM",
	BOTTOMLEFT = "BOTTOMRIGHT",
	BOTTOMRIGHT = "BOTTOMLEFT",
	LEFT = "RIGHT",
	RIGHT = "LEFT",
	CENTER = "CENTER"
};

function LibFroznFunctions:MirrorAnchorPointVertically(anchorPoint)
	return anchorToVerticallyMirroredAnchorPointLookup[anchorPoint];
end

local anchorToHorizontallyMirroredAnchorPointLookup = {
	TOP = "BOTTOM",
	TOPLEFT = "BOTTOMLEFT",
	TOPRIGHT = "BOTTOMRIGHT",
	BOTTOM = "TOP",
	BOTTOMLEFT = "TOPLEFT",
	BOTTOMRIGHT = "TOPRIGHT",
	LEFT = "LEFT",
	RIGHT = "RIGHT",
	CENTER = "CENTER"
};

function LibFroznFunctions:MirrorAnchorPointHorizontally(anchorPoint)
	return anchorToHorizontallyMirroredAnchorPointLookup[anchorPoint];
end

local anchorToCenteredMirroredAnchorPointLookup = {
	TOP = "BOTTOM",
	TOPLEFT = "BOTTOMRIGHT",
	TOPRIGHT = "BOTTOMLEFT",
	BOTTOM = "TOP",
	BOTTOMLEFT = "TOPRIGHT",
	BOTTOMRIGHT = "TOPLEFT",
	LEFT = "RIGHT",
	RIGHT = "LEFT",
	CENTER = "CENTER"
};

function LibFroznFunctions:MirrorAnchorPointCentered(anchorPoint)
	return anchorToCenteredMirroredAnchorPointLookup[anchorPoint];
end

function LibFroznFunctions:GetAnchorPointsByAnchorPointAndAlignment(anchorPoint, hAlign, vAlign)
	local anchorPointForOuterFrame = self:MirrorAnchorPointCentered(anchorPoint);

	if (not anchorPointForOuterFrame) then
		return nil, nil;
	end

	local anchorPointForReferenceFrame = anchorPoint;

	if ((anchorPointForOuterFrame == "TOP") or (anchorPointForOuterFrame == "BOTTOM")) and (hAlign) and (hAlign ~= "CENTER") then
		anchorPointForOuterFrame = anchorPointForOuterFrame .. hAlign;
		anchorPointForReferenceFrame = self:MirrorAnchorPointHorizontally(anchorPointForOuterFrame);
	end
	if ((anchorPointForOuterFrame == "LEFT") or (anchorPointForOuterFrame == "RIGHT")) and (vAlign) and (vAlign ~= "MIDDLE") then
		anchorPointForOuterFrame = vAlign .. anchorPointForOuterFrame;
		anchorPointForReferenceFrame = self:MirrorAnchorPointVertically(anchorPointForOuterFrame);
	end

	if (not anchorPointForReferenceFrame) then
		return nil, nil;
	end

	return anchorPointForOuterFrame, anchorPointForReferenceFrame;
end

function LibFroznFunctions:GetOffsetsByAnchorPointAndOffsetsAndGrowDirection(anchorPoint, fixedOuterOffset, _xOffset, _yOffset, growDirection, growOffset)
	local xOffset, yOffset = (_xOffset or 0), (-_yOffset or 0);
	local anchorPointSide = self:GetAnchorPointSide(anchorPoint);

	if (fixedOuterOffset) then
		if (anchorPointSide == "TOP") then
			yOffset = yOffset - fixedOuterOffset;
		elseif (anchorPointSide == "BOTTOM") then
			yOffset = yOffset + fixedOuterOffset;
		elseif (anchorPointSide == "RIGHT") then
			xOffset = xOffset + fixedOuterOffset;
		elseif (anchorPointSide == "LEFT") then
			xOffset = xOffset - fixedOuterOffset;
		end
	end

	if (growDirection) and (growOffset) then
		if (growDirection == "UP") then
			yOffset = yOffset + growOffset;
		elseif (growDirection == "DOWN") then
			yOffset = yOffset - growOffset;
		elseif (growDirection == "LEFT") then
			xOffset = xOffset - growOffset;
		elseif (growDirection == "RIGHT") then
			xOffset = xOffset + growOffset;
		end
	end

	return xOffset, yOffset;
end

function LibFroznFunctions:GetOffsetsForAnchorPoint(anchorPoint, anchorFrame, targetFrame, referenceFrame)

	if (anchorFrame:IsForbidden()) or (targetFrame:IsForbidden()) or (referenceFrame:IsForbidden()) then
		return nil, nil;
	end

	local success = pcall(anchorFrame.GetLeft, anchorFrame);

	if (not success) then
		return nil, nil;
	end

	local effectiveScaleAnchorFrame = anchorFrame:GetEffectiveScale();
	local effectiveScaleTargetFrame = targetFrame:GetEffectiveScale();
	local effectiveScaleReferenceFrame = referenceFrame:GetEffectiveScale();
	local UIScale = UIParent:GetEffectiveScale();

	local totalEffectiveScaleAnchorFrame = effectiveScaleAnchorFrame / UIScale;
	local totalEffectiveScaleTargetFrame = effectiveScaleTargetFrame / UIScale;
	local totalEffectiveScaleReferenceFrame = effectiveScaleReferenceFrame / UIScale;

	local anchorFrameGetLeft, anchorFrameGetRight, anchorFrameGetTop, anchorFrameGetBottom;
	local anchorFrameLeftPos, anchorFrameRightPos, anchorFrameTopPos, anchorFrameBottomPos;
	local referenceFrameGetLeft, referenceFrameGetRight, referenceFrameGetTop, referenceFrameGetBottom;
	local referenceFrameLeftPos, referenceFrameRightPos, referenceFrameTopPos, referenceFrameBottomPos;

	if (anchorPoint == "TOPLEFT") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetTop = anchorFrame:GetTop();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetTop = referenceFrame:GetTop();

		anchorFrameLeftPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetLeft * totalEffectiveScaleAnchorFrame);
		anchorFrameTopPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetTop * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetLeft * totalEffectiveScaleReferenceFrame);
		referenceFrameTopPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetTop * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftPos) and (anchorFrameTopPos) and (referenceFrameLeftPos) and (referenceFrameTopPos) then
			return (anchorFrameLeftPos - referenceFrameLeftPos) / totalEffectiveScaleTargetFrame, (anchorFrameTopPos - referenceFrameTopPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "TOPRIGHT") then
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetTop = anchorFrame:GetTop();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetTop = referenceFrame:GetTop();

		anchorFrameRightPos = (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and (anchorFrameGetRight * totalEffectiveScaleAnchorFrame);
		anchorFrameTopPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetTop * totalEffectiveScaleAnchorFrame);
		referenceFrameRightPos = (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and (referenceFrameGetRight * totalEffectiveScaleReferenceFrame);
		referenceFrameTopPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetTop * totalEffectiveScaleReferenceFrame);

		if (anchorFrameRightPos) and (anchorFrameTopPos) and (referenceFrameRightPos) and (referenceFrameTopPos) then
			return (anchorFrameRightPos - referenceFrameRightPos) / totalEffectiveScaleTargetFrame, (anchorFrameTopPos - referenceFrameTopPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "BOTTOMLEFT") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameLeftPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetLeft * totalEffectiveScaleAnchorFrame);
		anchorFrameBottomPos = (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and (anchorFrameGetBottom * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetLeft * totalEffectiveScaleReferenceFrame);
		referenceFrameBottomPos = (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and (referenceFrameGetBottom * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftPos) and (anchorFrameBottomPos) and (referenceFrameLeftPos) and (referenceFrameBottomPos) then
			return (anchorFrameLeftPos - referenceFrameLeftPos) / totalEffectiveScaleTargetFrame, (anchorFrameBottomPos - referenceFrameBottomPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "BOTTOMRIGHT") then
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameRightPos = (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and (anchorFrameGetRight * totalEffectiveScaleAnchorFrame);
		anchorFrameBottomPos = (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and (anchorFrameGetBottom * totalEffectiveScaleAnchorFrame);
		referenceFrameRightPos = (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and (referenceFrameGetRight * totalEffectiveScaleReferenceFrame);
		referenceFrameBottomPos = (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and (referenceFrameGetBottom * totalEffectiveScaleReferenceFrame);

		if (anchorFrameRightPos) and (anchorFrameBottomPos) and (referenceFrameRightPos) and (referenceFrameBottomPos) then
			return (anchorFrameRightPos - referenceFrameRightPos) / totalEffectiveScaleTargetFrame, (anchorFrameBottomPos - referenceFrameBottomPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "TOP") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetTop = anchorFrame:GetTop();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetTop = referenceFrame:GetTop();

		anchorFrameLeftRightPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and ((anchorFrameGetLeft + anchorFrameGetRight) * totalEffectiveScaleAnchorFrame);
		anchorFrameTopPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetTop * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftRightPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and ((referenceFrameGetLeft + referenceFrameGetRight) * totalEffectiveScaleReferenceFrame);
		referenceFrameTopPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetTop * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftRightPos) and (anchorFrameTopPos) and (referenceFrameLeftRightPos) and (referenceFrameTopPos) then
			return ((anchorFrameLeftRightPos - referenceFrameLeftRightPos) / 2) / totalEffectiveScaleTargetFrame, (anchorFrameTopPos - referenceFrameTopPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "BOTTOM") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameLeftRightPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and ((anchorFrameGetLeft + anchorFrameGetRight) * totalEffectiveScaleAnchorFrame);
		anchorFrameBottomPos = (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and (anchorFrameGetBottom * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftRightPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and ((referenceFrameGetLeft + referenceFrameGetRight) * totalEffectiveScaleReferenceFrame);
		referenceFrameBottomPos = (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and (referenceFrameGetBottom * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftRightPos) and (anchorFrameBottomPos) and (referenceFrameLeftRightPos) and (referenceFrameBottomPos) then
			return ((anchorFrameLeftRightPos - referenceFrameLeftRightPos) / 2) / totalEffectiveScaleTargetFrame, (anchorFrameBottomPos - referenceFrameBottomPos) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "LEFT") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetTop = anchorFrame:GetTop();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetTop = referenceFrame:GetTop();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameLeftPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetLeft * totalEffectiveScaleAnchorFrame);
		anchorFrameTopBottomPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and ((anchorFrameGetTop + anchorFrameGetBottom) * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetLeft * totalEffectiveScaleReferenceFrame);
		referenceFrameTopBottomPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and ((referenceFrameGetTop + referenceFrameGetBottom) * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftPos) and (anchorFrameTopBottomPos) and (referenceFrameLeftPos) and (referenceFrameTopBottomPos) then
			return (anchorFrameLeftPos - referenceFrameLeftPos) / totalEffectiveScaleTargetFrame, ((anchorFrameTopBottomPos - referenceFrameTopBottomPos) / 2) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "RIGHT") then
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetTop = anchorFrame:GetTop();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetTop = referenceFrame:GetTop();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameRightPos = (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and (anchorFrameGetRight * totalEffectiveScaleAnchorFrame);
		anchorFrameTopBottomPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and ((anchorFrameGetTop + anchorFrameGetBottom) * totalEffectiveScaleAnchorFrame);
		referenceFrameRightPos = (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and (referenceFrameGetRight * totalEffectiveScaleReferenceFrame);
		referenceFrameTopBottomPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and ((referenceFrameGetTop + referenceFrameGetBottom) * totalEffectiveScaleReferenceFrame);

		if (anchorFrameRightPos) and (anchorFrameTopBottomPos) and (referenceFrameRightPos) and (referenceFrameTopBottomPos) then
			return (anchorFrameRightPos - referenceFrameRightPos) / totalEffectiveScaleTargetFrame, ((anchorFrameTopBottomPos - referenceFrameTopBottomPos) / 2) / totalEffectiveScaleTargetFrame;
		end
	elseif (anchorPoint == "CENTER") then
		anchorFrameGetLeft = anchorFrame:GetLeft();
		anchorFrameGetRight = anchorFrame:GetRight();
		anchorFrameGetTop = anchorFrame:GetTop();
		anchorFrameGetBottom = anchorFrame:GetBottom();
		referenceFrameGetLeft = referenceFrame:GetLeft();
		referenceFrameGetRight = referenceFrame:GetRight();
		referenceFrameGetTop = referenceFrame:GetTop();
		referenceFrameGetBottom = referenceFrame:GetBottom();

		anchorFrameLeftRightPos = (anchorFrameGetLeft ~= nil) and (not self:IsSecretValue(anchorFrameGetLeft)) and (anchorFrameGetRight ~= nil) and (not self:IsSecretValue(anchorFrameGetRight)) and ((anchorFrameGetLeft + anchorFrameGetRight) * totalEffectiveScaleAnchorFrame);
		anchorFrameTopBottomPos = (anchorFrameGetTop ~= nil) and (not self:IsSecretValue(anchorFrameGetTop)) and (anchorFrameGetBottom ~= nil) and (not self:IsSecretValue(anchorFrameGetBottom)) and ((anchorFrameGetTop + anchorFrameGetBottom) * totalEffectiveScaleAnchorFrame);
		referenceFrameLeftRightPos = (referenceFrameGetLeft ~= nil) and (not self:IsSecretValue(referenceFrameGetLeft)) and (referenceFrameGetRight ~= nil) and (not self:IsSecretValue(referenceFrameGetRight)) and ((referenceFrameGetLeft + referenceFrameGetRight) * totalEffectiveScaleReferenceFrame);
		referenceFrameTopBottomPos = (referenceFrameGetTop ~= nil) and (not self:IsSecretValue(referenceFrameGetTop)) and (referenceFrameGetBottom ~= nil) and (not self:IsSecretValue(referenceFrameGetBottom)) and ((referenceFrameGetTop + referenceFrameGetBottom) * totalEffectiveScaleReferenceFrame);

		if (anchorFrameLeftRightPos) and (anchorFrameTopBottomPos) and (referenceFrameLeftRightPos) and (referenceFrameTopBottomPos) then
			return ((anchorFrameLeftRightPos - referenceFrameLeftRightPos) / 2) / totalEffectiveScaleTargetFrame, ((anchorFrameTopBottomPos - referenceFrameTopBottomPos) / 2) / totalEffectiveScaleTargetFrame;
		end
	end

	return nil, nil;
end

function LibFroznFunctions:RefreshAnchorShoppingTooltips(tip)
	local primaryTooltip = ShoppingTooltip1;
	local secondaryTooltip = ShoppingTooltip2;

	local primaryShown = primaryTooltip:IsShown();
	local secondaryShown = secondaryTooltip:IsShown();

	if (not primaryShown) and (not secondaryShown) then
		return;
	end

	local self;

	if (TooltipComparisonManager) then
		self = TooltipComparisonManager;
	else
		local primaryTooltipPoint1 = (primaryTooltip:GetNumPoints() >= 1) and select(2, primaryTooltip:GetPoint(1));
		local secondaryTooltipPoint1 = (secondaryTooltip:GetNumPoints() >= 1) and select(2, secondaryTooltip:GetPoint(1));

		self = {
			tooltip = primaryTooltip:GetOwner(),
			anchorFrame = (primaryTooltipPoint1 ~= secondaryTooltip) and primaryTooltipPoint1 or (primaryTooltipPoint1 == secondaryTooltip) and secondaryTooltipPoint1 or primaryTooltip:GetOwner(),
			comparisonItem = (primaryTooltip:IsShown())
		};
	end

	if (self.tooltip ~= tip) or (not self.comparisonItem) then
		return;
	end

	local tooltip = self.tooltip;

	local sideAnchorFrame = self.anchorFrame;
	if self.anchorFrame.IsEmbedded then
		sideAnchorFrame = self.anchorFrame:GetParent():GetParent();
	end

	LibFroznFunctions:RecalculateSizeOfGameTooltip(tooltip);
	LibFroznFunctions:RecalculateSizeOfGameTooltip(sideAnchorFrame);

	if (primaryShown) then
		LibFroznFunctions:RecalculateSizeOfGameTooltip(primaryTooltip);
	end

	if (secondaryShown) then
		LibFroznFunctions:RecalculateSizeOfGameTooltip(secondaryTooltip);
	end

	local anchorType = sideAnchorFrame.GetAnchorType and sideAnchorFrame:GetAnchorType() or tooltip:GetAnchorType();

	local sideAnchorFrameGetLeft = sideAnchorFrame:GetLeft();
	local sideAnchorFrameGetRight = sideAnchorFrame:GetRight();
	local leftPos = (sideAnchorFrameGetLeft ~= nil) and (not LibFroznFunctions:IsSecretValue(sideAnchorFrameGetLeft)) and (sideAnchorFrameGetLeft * sideAnchorFrame:GetEffectiveScale());
	local rightPos = (sideAnchorFrameGetRight ~= nil) and (not LibFroznFunctions:IsSecretValue(sideAnchorFrameGetRight)) and (sideAnchorFrameGetRight * sideAnchorFrame:GetEffectiveScale());

	local tooltipGetLeft = tooltip:GetLeft();
	local tooltipGetRight = tooltip:GetRight();
	local selfLeftPos = (tooltipGetLeft ~= nil) and (not LibFroznFunctions:IsSecretValue(tooltipGetLeft)) and (tooltipGetLeft * tooltip:GetEffectiveScale());
	local selfRightPos = (tooltipGetRight ~= nil) and (not LibFroznFunctions:IsSecretValue(tooltipGetRight)) and (tooltipGetRight * tooltip:GetEffectiveScale());

	if leftPos and selfLeftPos then
		leftPos = math.min(selfLeftPos, leftPos);
		rightPos = math.max(selfRightPos, rightPos);
	else
		leftPos = leftPos or selfLeftPos or 0;
		rightPos = rightPos or selfRightPos or 0;
	end

	local totalWidth = 0;
	if primaryShown then

		local primaryTooltipGetWidth = primaryTooltip:GetWidth();
		totalWidth = totalWidth + ((not LibFroznFunctions:IsSecretValue(primaryTooltipGetWidth)) and (primaryTooltipGetWidth * primaryTooltip:GetEffectiveScale()) or 0);
	end
	if secondaryShown then

		local secondaryTooltipGetWidth = secondaryTooltip:GetWidth();
		totalWidth = totalWidth + ((not LibFroznFunctions:IsSecretValue(secondaryTooltipGetWidth)) and (secondaryTooltipGetWidth * secondaryTooltip:GetEffectiveScale()) or 0);
	end

	local rightDist = 0;

	local screenWidth = GetScreenWidth() * UIParent:GetEffectiveScale();
	rightDist = screenWidth - rightPos;

	local side;
	if anchorType and (totalWidth < leftPos) and (anchorType == "ANCHOR_LEFT" or anchorType == "ANCHOR_TOPLEFT" or anchorType == "ANCHOR_BOTTOMLEFT") then
		side = "left";
	elseif anchorType and (totalWidth < rightDist) and (anchorType == "ANCHOR_RIGHT" or anchorType == "ANCHOR_TOPRIGHT" or anchorType == "ANCHOR_BOTTOMRIGHT") then
		side = "right";
	elseif rightDist < leftPos then
		side = "left";
	else
		side = "right";
	end

	if totalWidth > 0 and (anchorType and anchorType ~= "ANCHOR_PRESERVE") then
		local slideAmount = 0;
		if ( (side == "left") and (totalWidth > leftPos) ) then
			slideAmount = totalWidth - leftPos;
		elseif ( (side == "right") and (rightPos + totalWidth) >  screenWidth ) then
			slideAmount = screenWidth - (rightPos + totalWidth);
		end
		if sideAnchorFrame.SetAnchorType then
			slideAmount = slideAmount / sideAnchorFrame:GetEffectiveScale();
		else
			slideAmount = slideAmount / tooltip:GetEffectiveScale();
		end

		if slideAmount ~= 0 then
			local anchorPoints;

			if sideAnchorFrame.SetAnchorType then

				anchorPoints = LibFroznFunctions:GetAnchorPoints(sideAnchorFrame);

				newOriginalSlideAmount = anchorPoints[1][4];
				anchorPoints[1][4] = anchorPoints[1][4] + slideAmount;

				LibFroznFunctions:SetAnchorPoints(sideAnchorFrame, anchorPoints);
			else

				anchorPoints = LibFroznFunctions:GetAnchorPoints(tooltip);

				newOriginalSlideAmount = anchorPoints[1][4];
				anchorPoints[1][4] = anchorPoints[1][4] + slideAmount;

				LibFroznFunctions:SetAnchorPoints(tooltip, anchorPoints);
			end
		end
	end

	primaryTooltip:ClearAllPoints();

	if secondaryShown then
		secondaryTooltip:ClearAllPoints();

		primaryTooltip:SetPoint("TOP", self.anchorFrame, 0, -10);
		secondaryTooltip:SetPoint("TOP", self.anchorFrame, 0, -10);
		if side and side == "left" then
			primaryTooltip:SetPoint("RIGHT", sideAnchorFrame, "LEFT");
		else
			secondaryTooltip:SetPoint("LEFT", sideAnchorFrame, "RIGHT");
		end

		if side and side == "left" then
			secondaryTooltip:SetPoint("TOPRIGHT", primaryTooltip, "TOPLEFT");
		else
			primaryTooltip:SetPoint("TOPLEFT", secondaryTooltip, "TOPRIGHT");
		end
	else
		primaryTooltip:SetPoint("TOP", self.anchorFrame, 0, -10);
		if side and side == "left" then
			primaryTooltip:SetPoint("RIGHT", sideAnchorFrame, "LEFT");
		else
			primaryTooltip:SetPoint("LEFT", sideAnchorFrame, "RIGHT");
		end
	end

end

function LibFroznFunctions:GetCursorPosition()

	local x, y = GetCursorPosition();

	if (IsMouselooking()) and (GetCVar("CursorFreelookCentering") == "1") then
		local UIScale = UIParent:GetEffectiveScale();
		local UIParentWidth = UIParent:GetWidth() * UIScale;
		local UIParentHeight = UIParent:GetHeight() * UIScale;

		x, y = (UIParentWidth / 2), (UIParentHeight * tonumber(GetCVar("CursorCenteredYPos")));
	end

	return x, y;
end

function LibFroznFunctions:StripTextures(obj)
	local nineSlicePieces = {
		"TopLeftCorner",
		"TopRightCorner",
		"BottomLeftCorner",
		"BottomRightCorner",
		"TopEdge",
		"BottomEdge",
		"LeftEdge",
		"RightEdge",
		"Center"
	};

	for index, pieceName in ipairs(nineSlicePieces) do
		local region = obj[pieceName];

		if (region) then
			region:SetTexture(nil);
			region:SetAtlas(nil);
		end
	end
end

function LibFroznFunctions:IsFrameBackInFrameChain(referenceFrame, framesAndNamePatterns, maxLevelBack)
	local framesAndNamePatternsTable = self:ConvertToTable(framesAndNamePatterns);
	local currentFrame = referenceFrame;
	local currentLevel = 1;

	while (currentFrame) do
		for _, frameAndNamePattern in ipairs(framesAndNamePatternsTable) do
			if (type(frameAndNamePattern) == "table") then
				if (currentFrame == frameAndNamePattern) then
					return true;
				end
			elseif (type(frameAndNamePattern) == "string") then
				if (type(currentFrame.GetName) == "function") then
					local currentFrameName = currentFrame:GetName();

					if (currentFrameName) and (currentFrameName:match(frameAndNamePattern)) then
						return true;
					end
				end
			end
		end

		if (maxLevelBack) and (currentLevel >= maxLevelBack) then
			return false;
		end

		if (type(currentFrame.GetParent) ~= "function") or (currentFrame:IsForbidden()) then
			return false;
		end

		currentFrame = currentFrame:GetParent();
		currentLevel = currentLevel + 1;
	end

	return false;
end

local SPWT_GameDialogResizeHooked = {};

function LibFroznFunctions:ShowPopupWithTextAndEditBox(params)

	if (not params) then
		return;
	end

	local popupName = LIB_NAME .. "-" .. LIB_MINOR .. "_ShowPopupWithTextAndEditBox";

	if (not StaticPopupDialogs[popupName]) then
		local editBoxOnEscapePressed = StaticPopup_StandardEditBoxOnEscapePressed or function(self, data)

			local dialog = self:GetParent();
			local which = dialog.which;

			if (not which) then
				return;
			end

			local dialogInfo = StaticPopupDialogs[which];

			if (not dialogInfo) or (not dialogInfo.hideOnEscape) then
				return;
			end

			dialog:Hide();
		end

		local function setAndHighlightLockedEditBoxText(self, data)
			local lockedEditBoxText = data.lockedEditBoxText;

			if (lockedEditBoxText) and (lockedEditBoxText ~= "") then
				self:SetText(lockedEditBoxText);
				self:HighlightText();
			end
		end

		local definition = {
			showAlertGear = 1,
			hasEditBox = 1,
			editBoxWidth = 400,
			OnShow = function(self, data)

				local which = self.which;

				if (which) then
					local dialogInfo = StaticPopupDialogs[which];

					if (dialogInfo) and (dialogInfo.editBoxWidth and dialogInfo.editBoxWidth > 260) then
						if (self.Resize) then
							if (not SPWT_GameDialogResizeHooked[self]) then
								hooksecurefunc(self, "Resize", function(self)
									local dialogInfo = self.dialogInfo;

									if (not dialogInfo) then
										return;
									end

									local data = self.data;

									if (not data) or (not data.considerEditBoxWidth) then
										return;
									end

									self:SetMinimumWidth(self:GetMinimumWidth() + (dialogInfo.editBoxWidth - 260 - 19));
									self:Layout();
								end);

								SPWT_GameDialogResizeHooked[self] = true;
							end

							data.considerEditBoxWidth = true;
						else
							local width = self:GetWidth() + (dialogInfo.editBoxWidth - 260);

							self:SetWidth(width);
							self.maxWidthSoFar = width;
						end
					end
				end

				local editBox = (self.GetEditBox and self:GetEditBox() or self.editBox);

				if (data) then
					local alertIcon = (self.AlertIcon or _G[self:GetName() .. "AlertIcon"]);

					if (alertIcon) then
						alertIcon:SetTexture(data.iconFile);

						local iconTexCoord = data.iconTexCoord;

						if (iconTexCoord) then
							alertIcon:SetTexCoord(unpack(iconTexCoord));
						else
							alertIcon:SetTexCoord(0, 1, 0, 1);
						end
					end

					setAndHighlightLockedEditBoxText(editBox, data);

					if (data.onShowHandler) then
						data.onShowHandler(self, data);
					end
				end

				editBox:SetFocus();
			end,
			EditBoxOnTextChanged = function(self, data)

				if (not data) then
					return;
				end

				setAndHighlightLockedEditBoxText(self, data);
			end,
			selectCallbackByIndex = true,
			EditBoxOnEnterPressed = function(self, data)
				local dialog = self:GetParent();

				if (dialog.button1:IsEnabled()) then
					StaticPopup_OnClick(dialog, 1);
				end
			end,
			EditBoxOnEscapePressed = editBoxOnEscapePressed,
			OnAccept = function(self, data)
				if (data.onAcceptHandler) then
					data.onAcceptHandler(self, data);
				end
			end,
			OnCancel = function(self, data)
				local editBox = (self.GetEditBox and self:GetEditBox() or self.editBox);

				editBoxOnEscapePressed(editBox, data);
			end,
			hideOnEscape = 1,
			whileDead = 1
		};

		if (StaticPopup_AddDefinition) then
			StaticPopup_AddDefinition(popupName, definition);
		else
			StaticPopupDialogs[popupName] = definition;
		end
	end

	local staticPopupDialog = StaticPopupDialogs[popupName];

	staticPopupDialog.text = params.prompt;

	if (StaticPopup_SetButtonText) then
		StaticPopup_SetButtonText(popupName, 1, params.acceptButtonText);
		StaticPopup_SetButtonText(popupName, 2, params.cancelButtonText);
	else
		staticPopupDialog.button1 = params.acceptButtonText;
		staticPopupDialog.button2 = params.cancelButtonText;
	end

	StaticPopup_Show(popupName, nil, nil, {
		lockedEditBoxText = params.lockedText,
		iconFile = params.iconFile,
		iconTexCoord = params.iconTexCoord,
		onShowHandler = params.onShowHandler,
		onAcceptHandler = params.onAcceptHandler
	});
end

local function WorldFrameEnableMouseMotionFn()
	if (not WorldFrame:IsForbidden()) and ((not WorldFrame:IsProtected()) or (not InCombatLockdown())) and (not WorldFrame:IsMouseMotionEnabled()) then
		WorldFrame:EnableMouseMotion(true);
	end
end

local frameForWorldFrameIsMouseMotionFocusOnPlayerLogin = CreateFrame("Frame", LIB_NAME .. "-" .. LIB_MINOR .. "_WorldFrameIsMouseMotionFocus");
frameForWorldFrameIsMouseMotionFocusOnPlayerLogin:Hide();

frameForWorldFrameIsMouseMotionFocusOnPlayerLogin:SetScript("OnEvent", function(self, event, ...)
	self[event](self, event, ...);
end);

function frameForWorldFrameIsMouseMotionFocusOnPlayerLogin:PLAYER_LOGIN(event)

	local highest_LIB_MINOR = LibStub.minors[LIB_NAME];

	if (highest_LIB_MINOR) and (highest_LIB_MINOR > LIB_MINOR) then

		self:UnregisterEvent(event);
		self[event] = nil;

		return;
	end

	WorldFrameEnableMouseMotionFn();

	self:UnregisterEvent(event);
	self[event] = nil;
end

frameForWorldFrameIsMouseMotionFocusOnPlayerLogin:RegisterEvent("PLAYER_LOGIN");

function LibFroznFunctions:WorldFrameIsMouseMotionFocus()

	WorldFrameEnableMouseMotionFn();

	local mouseFocus = self:GetMouseFocus();

	if (mouseFocus == WorldFrame) then
		return true;
	end

	return WorldFrame:IsMouseMotionFocus();
end

function LibFroznFunctions:GetLineFromGameTooltip(tip, lineIndex)

	if (tip:GetObjectType() ~= "GameTooltip") then
		return nil;
	end

	local tipName = tip:GetName();

	if (not tipName) then
		return nil;
	end

	return _G[tipName .. "TextLeft" .. lineIndex];
end

function LibFroznFunctions:GetDoubleLineFromGameTooltip(tip, lineIndex)

	if (tip:GetObjectType() ~= "GameTooltip") then
		return nil, nil;
	end

	local tipName = tip:GetName();

	if (not tipName) then
		return nil, nil;
	end

	return _G[tipName .. "TextLeft" .. lineIndex], _G[tipName .. "TextRight" .. lineIndex];
end

function LibFroznFunctions:GetLineTextFromGameTooltipByLine(tipLine, nilIfSecretValue)

	if (not tipLine) then
		return nil;
	end

	local tipLineText = tipLine:GetText();

	if (nilIfSecretValue) and (self:IsSecretValue(tipLineText)) then
		tipLineText = nil;
	end

	return tipLineText;
end

function LibFroznFunctions:GetDoubleLineTextFromGameTooltipByDoubleLine(tipLineLeft, tipLineRight, nilIfSecretValue)
	local tipLineLeftText = (tipLineLeft or nil) and tipLineLeft:GetText();
	local tipLineRightText = (tipLineRight or nil) and tipLineRight:GetText();

	if (nilIfSecretValue) then
		if (self:IsSecretValue(tipLineLeftText)) then
			tipLineLeftText = nil;
		end
		if (self:IsSecretValue(tipLineRightText)) then
			tipLineRightText = nil;
		end
	end

	return tipLineLeftText, tipLineRightText;
end

function LibFroznFunctions:GetLineTextFromGameTooltip(tip, lineIndex, nilIfSecretValue)
	local tipLine = self:GetLineFromGameTooltip(tip, lineIndex);

	return self:GetLineTextFromGameTooltipByLine(tipLine, nilIfSecretValue);
end

function LibFroznFunctions:GetDoubleLineTextFromGameTooltip(tip, lineIndex, nilIfSecretValue)
	local tipLineLeft, tipLineRight = self:GetDoubleLineFromGameTooltip(tip, lineIndex);

	return self:GetDoubleLineTextFromGameTooltipByDoubleLine(tipLineLeft, tipLineRight, nilIfSecretValue);
end

function LibFroznFunctions:RecalculateSizeOfGameTooltip(tip)
	if (tip:IsForbidden()) or (type(tip.GetObjectType) ~= "function") or (tip:GetObjectType() ~= "GameTooltip") then
		return;
	end

	local paddingRight, paddingBottom, paddingLeft, paddingTop = tip:GetPadding();

	if (self:IsSecretValue(paddingRight)) then
		return;
	end

	tip:SetPadding(paddingRight, paddingBottom, paddingLeft, paddingTop);
	tip:GetWidth();
end

function LibFroznFunctions:GetTooltipInfo(functionName, ...)

	if (C_TooltipInfo) and (type(C_TooltipInfo[functionName]) == "function") then
		local success, tooltipData = pcall(C_TooltipInfo[functionName], ...);

		if (not success) then
			return nil;
		end

		return tooltipData;
	end

	local accessors = {
		GetUnit = "SetUnit",
		GetUnitAura = "SetUnitAura",
		GetInventoryItem = "SetInventoryItem"
	};

	local tooltipData = LibFroznFunctions:GetTooltipDataFromScanTip("GetTooltipInfo", accessors[functionName], ...);

	return tooltipData;
end

local getTooltipDataFromScanTipFrames = {};

function LibFroznFunctions:GetTooltipDataFromScanTip(scanTipName, functionName, ...)

	if (type(GameTooltip[functionName]) ~= "function") then
		return nil;
	end

	local completeScanTipName = LIB_NAME .. "-" .. LIB_MINOR .. "_" .. scanTipName;
	local scanTip = getTooltipDataFromScanTipFrames[completeScanTipName];

	if (not scanTip) then
		scanTip = CreateFrame("GameTooltip", completeScanTipName, nil, "GameTooltipTemplate");
		getTooltipDataFromScanTipFrames[completeScanTipName] = scanTip;

		scanTip:SetOwner(WorldFrame, "ANCHOR_NONE");
	end

	scanTip:ClearLines();
	scanTip[functionName](scanTip, ...);

	local numLines = scanTip:NumLines();

	if (numLines == 0) then
		return nil;
	end

	local tooltipData = {
		lines = {}
	};

	for lineIndex = 1, numLines do
		local tipLineLeft, tipLineRight = self:GetDoubleLineTextFromGameTooltip(scanTip, lineIndex);

		tinsert(tooltipData.lines, {
			leftText = tipLineLeft,
			rightText = tipLineRight
		});
	end

	return tooltipData;
end

LFF_AURA_DESCRIPTION = {
	available = 1,
	none = 2
};

function LibFroznFunctions:GetAuraDescription(unitID, index, filter, callbackForAuraData)

	local auraData = self:GetAuraDataByIndex(unitID, index, filter);
	local spellID = (auraData and auraData.spellId);

	if (not spellID) then
		return LFF_AURA_DESCRIPTION.none;
	end

	local spell = Spell:CreateFromSpellID(spellID);

	if (spell:IsSpellEmpty()) then
		return LFF_AURA_DESCRIPTION.none;
	end

	if (spell:IsSpellDataCached()) then
		return LFF_GetAuraDescriptionFromSpellData(unitID, index, filter);
	end

	if (type(callbackForAuraData) == "function") then
		local unitGUID = UnitGUID(unitID);

		spell:ContinueOnSpellLoad(function()
			LFF_GetAuraDescriptionFromSpellData(unitID, index, filter, callbackForAuraData, unitGUID);
		end);
	else
		C_Spell.RequestLoadSpellData(spellID);
	end

	return LFF_AURA_DESCRIPTION.available;
end

function LFF_GetAuraDescriptionFromSpellData(unitID, index, filter, callbackForAuraData, unitGUID)

	if (type(callbackForAuraData) == "function") and (unitGUID) then
		local _unitGUID = UnitGUID(unitID);

		if (LibFroznFunctions:IsSecretValue(_unitGUID)) or (_unitGUID ~= unitGUID) then
			return;
		end
	end

	local tooltipData = LibFroznFunctions:GetTooltipInfo("GetUnitAura", unitID, index, filter);

	return LFF_GetAuraDescriptionFromTooltipData(tooltipData, callbackForAuraData);
end

function LFF_GetAuraDescriptionFromTooltipData(tooltipData, callbackForAuraData)

	if (not tooltipData) then
		return LFF_AURA_DESCRIPTION.none;
	end

	local tipLine = tooltipData.lines[2];

	if (tipLine) then
		local auraDescription = tipLine.leftText;

		if (type(callbackForAuraData) == "function") then
			callbackForAuraData(auraDescription);
		end

		return auraDescription;
	end

	return LFF_AURA_DESCRIPTION.none;
end

LFF_ENCHANT = {
	available = 1,
	none = 2
};

function LibFroznFunctions:GetItemEnchant(enchantID, callbackForEnchantmentData)

	local spellData = LibFroznFunctions:GetSpellDataFromEnchant(enchantID);

	if (not spellData) or (spellData.spellID == 0) then
		return LFF_ENCHANT.none;
	end

	local spell = Spell:CreateFromSpellID(spellData.spellID);

	if (spell:IsSpellEmpty()) then
		return LFF_ENCHANT.none;
	end

	local spellDescription;

	if (spellData.spellIDDescription == 0) then
		spellDescription = spell
	else
		spellDescription = Spell:CreateFromSpellID(spellData.spellIDDescription);
	end

	local spellCountWaitingForData = 0;

	if (type(callbackForEnchantData) == "function") then
		if (not spell:IsSpellDataCached()) then
			spellCountWaitingForData = spellCountWaitingForData + 1;

			spell:ContinueOnSpellLoad(function()
				spellCountWaitingForData = spellCountWaitingForData - 1;

				if (spellCountWaitingForData == 0) then
					LFF_GetEnchantFromSpellData(spell, spellDescription, callbackForEnchantData);
				end
			end);
		end

		if (not spellDescription:IsSpellEmpty()) and (not spellDescription:IsSpellDataCached()) then
			spellCountWaitingForData = spellCountWaitingForData + 1;

			spellDescription:ContinueOnSpellLoad(function()
				spellCountWaitingForData = spellCountWaitingForData - 1;

				if (spellCountWaitingForData == 0) then
					LFF_GetEnchantFromSpellData(spell, spellDescription, callbackForEnchantData);
				end
			end);
		end
	else
		if (not spell:IsSpellDataCached()) then
			C_Spell.RequestLoadSpellData(spell:GetSpellID());
		end

		if (not spellDescription:IsSpellDataCached()) then
			C_Spell.RequestLoadSpellData(spellDescription:GetSpellID());
		end
	end

	if (spellCountWaitingForData > 0) then
		return LFF_ENCHANT.available;
	end

	return LFF_GetEnchantFromSpellData(spell, spellDescription, callbackForEnchantData);
end

function LFF_GetEnchantFromSpellData(spell, spellDescription, callbackForEnchantData)

	local spellID = spell:GetSpellID();

	local enchant = {
		spellID = spellID,
		spellName = spell:GetSpellName(),
		spellIconID = LibFroznFunctions:GetSpellTexture(spellID),
		description = spellDescription:GetSpellDescription()
	};

	if (type(callbackForEnchantData) == "function") then
		callbackForEnchantData(enchant);
	end

	return enchant;
end

local fontExistsFont;

function LibFroznFunctions:FontExists(fontFile)

	if (type(fontFile) ~= "string") then
		return false;
	end

	if (C_UIFileAsset) and (C_UIFileAsset.GetFileID) then
		return (C_UIFileAsset.GetFileID(fontFile) ~= nil);
	end

	local originalTestFontFile = "Fonts\\ARIALN.TTF";

	if (fontFile:lower() == originalTestFontFile:lower()) then
		return true;
	end

	if (not fontExistsFont) then
		fontExistsFont = CreateFont(LIB_NAME .. "-" .. LIB_MINOR .. "_FontExists");
	end

	fontExistsFont:SetFont(originalTestFontFile, 10, "");

	fontExistsFont:SetFont(fontFile, 10, "");

	return (fontExistsFont:GetFont() ~= originalTestFontFile);
end

local textureExistsFrame, textureExistsTexture;

function LibFroznFunctions:TextureExists(textureFile)

	if (type(textureFile) ~= "string") and (type(textureFile) ~= "number") then
		return false;
	end

	if (C_UIFileAsset) and (C_UIFileAsset.GetFileID) then
		return (C_UIFileAsset.GetFileID(textureFile) ~= nil);
	end

	if (not textureExistsFrame) then
		textureExistsFrame = CreateFrame("Frame", LIB_NAME .. "-" .. LIB_MINOR .. "_TextureExists");
	end

	if (not textureExistsTexture) then
		textureExistsTexture = textureExistsFrame:CreateTexture();
	end

	textureExistsTexture:SetTexture("?");
	textureExistsTexture:SetTexture(textureFile);

	local currentTextureFile = textureExistsTexture:GetTexture();

	return (currentTextureFile) and (currentTextureFile ~= "?");
end

function LibFroznFunctions:CreateTextureMarkupWithAspectRatio(textureFile, textureWidth, textureHeight, aspectRatio, leftTexel, rightTexel, topTexel, bottomTexel, xOffset, yOffset)

	return ("|T%s:%d:%f:%d:%d:%d:%d:%d:%d:%d:%d|t"):format(
		  textureFile
		, 0
		, aspectRatio
		, xOffset or 0
		, yOffset or 0
		, textureWidth
		, textureHeight
		, leftTexel * textureWidth
		, rightTexel * textureWidth
		, topTexel * textureHeight
		, bottomTexel * textureHeight
	);
end

function LibFroznFunctions:CreateTextureMarkupWithVertexColor(textureFile, textureWidth, textureHeight, width, height, leftTexel, rightTexel, topTexel, bottomTexel, xOffset, yOffset, rVertexColor, gVertexColor, bVertexColor)
	local textureMarkup = CreateTextureMarkup(textureFile, textureWidth, textureHeight, width, height, leftTexel, rightTexel, topTexel, bottomTexel, xOffset, yOffset);

	if (rVertexColor) or (gVertexColor) or (bVertexColor) then
		textureMarkup = format(textureMarkup:sub(1, -3) .. ":%d:%d:%d|t", (rVertexColor or 0) * 255, (gVertexColor or 0) * 255, (bVertexColor or 0) * 255);
	end

	return textureMarkup;
end

function LibFroznFunctions:GetUnitIDFromGUID(unitGUID)

	if (not unitGUID) then
		return nil, nil;
	end

    local unitName = select(6, GetPlayerInfoByGUID(unitGUID));

	if (not unitName) then
		return nil, nil;
	end

	if (UnitTokenFromGUID) then
		local unitID = UnitTokenFromGUID(unitGUID);

		if (unitID) then
			return unitID, unitName;
		end

		return nil, unitName;
	end

    if (UnitExists(unitName)) then
        return unitName, unitName;
	end

	local checkUnitIDs = {
		"player", "mouseover", "target", "focus", "npc", "softenemy", "softfriend", "softinteract", "pet", "vehicle"
	};

	for _, checkUnitID in ipairs(checkUnitIDs) do
		if (UnitGUID(checkUnitID) == unitGUID) then
			return checkUnitID, unitName;
		end
	end

	local numMembers = GetNumGroupMembers();
	local isInRaid = IsInRaid();
	local checkUnitID;

	if (numMembers > 0) then
		for i = 1, numMembers do
			checkUnitID = (isInRaid and "raid" .. i or "party" .. i);

			if (UnitGUID(checkUnitID) == unitGUID) then
				return checkUnitID, unitName;
			end
		end
	end

	local nameplates = C_NamePlate.GetNamePlates();
	local numNameplates = #nameplates;

	if (numNameplates > 0) then
		for i = 1, numNameplates do
			checkUnitID = (nameplates[i].namePlateUnitToken or "nameplate" .. i);

			if (UnitGUID(checkUnitID) == unitGUID) then
				return checkUnitID, unitName;
			end
		end
	end

    return nil, unitName;
end

LFF_UNIT_REACTION_INDEX = {
	tapped = 1,
	hostile = 2,
	caution = 3,
	neutral = 4,
	friendlyPlayer = 5,
	friendlyPvPPlayer = 6,
	friendlyNPC = 7,
	honoredNPC = 8,
	reveredNPC = 9,
	exaltedNPC = 10,
	dead = 11
};

function LibFroznFunctions:GetUnitReactionIndex(unitID)

	if (not unitID) then
		return;
	end

	if (UnitIsDead(unitID)) then
		return LFF_UNIT_REACTION_INDEX.dead;
	end

	if (UnitIsPlayer(unitID)) or (UnitPlayerControlled(unitID)) then
		if (UnitCanAttack(unitID, "player")) then
			return (UnitCanAttack("player", unitID) and LFF_UNIT_REACTION_INDEX.hostile or LFF_UNIT_REACTION_INDEX.caution);
		end

		if (UnitCanAttack("player", unitID)) then
			return LFF_UNIT_REACTION_INDEX.neutral;
		end

		local unitIsPVP = UnitIsPVP(unitID);

		if (not self:IsSecretValue(unitIsPVP)) and (unitIsPVP) and (not UnitIsPVPSanctuary(unitID)) and (not UnitIsPVPSanctuary("player")) then
			return LFF_UNIT_REACTION_INDEX.friendlyPvPPlayer;
		end

		return LFF_UNIT_REACTION_INDEX.friendlyPlayer;
	end

	if (UnitIsTapDenied(unitID)) then
		return LFF_UNIT_REACTION_INDEX.tapped;
	end

	local reaction = (UnitReaction(unitID, "player") or 3);

	if (reaction <= 2) then
		return LFF_UNIT_REACTION_INDEX.hostile;
	end
	if (reaction == 3) then
		return LFF_UNIT_REACTION_INDEX.caution;
	end
	if (reaction == 4) then
		return LFF_UNIT_REACTION_INDEX.neutral;
	end
	if (reaction == 5) then
		return LFF_UNIT_REACTION_INDEX.friendlyNPC;
	end
	if (reaction == 6) then
		return LFF_UNIT_REACTION_INDEX.honoredNPC;
	end
	if (reaction == 7) then
		return LFF_UNIT_REACTION_INDEX.reveredNPC;
	end

	return LFF_UNIT_REACTION_INDEX.exaltedNPC;
end

function LibFroznFunctions:GetNpcIDFromGUID(unitGUID)

	if (not unitGUID) then
		return;
	end

	local npcID = tonumber(unitGUID:match("-(%d+)-%x+$"));

	return npcID;
end

LFF_UNIT_RECORD = {
	SecretValue = 1
};

local cacheUnitRecords = {};

function LibFroznFunctions:GetUnitRecordFromCache(_unitID, _unitGUID, tryToDetermineUnitIDFromUnitGUID)

	local unitGUID = (not self:IsSecretValue(_unitID)) and (_unitID) and (UnitGUID(_unitID)) or (_unitGUID);

	if (self:IsSecretValue(unitGUID)) then
		return LFF_UNIT_RECORD.SecretValue;
	end

	if (not unitGUID) then
		return;
	end

	local unitRecordFromCache = cacheUnitRecords[unitGUID];

	local unitID = (_unitID) or ((tryToDetermineUnitIDFromUnitGUID) and (LibFroznFunctions:GetUnitIDFromGUID(unitGUID)));

	if (not unitID) then
		return unitRecordFromCache;
	end

	if (unitRecordFromCache) then
		LibFroznFunctions:UpdateUnitRecord(unitRecordFromCache, unitID);
	else
		unitRecordFromCache = LibFroznFunctions:CreateUnitRecord(unitID);

		if (unitRecordFromCache) then
			cacheUnitRecords[unitGUID] = unitRecordFromCache;
		end
	end

	return unitRecordFromCache;
end

local LFF_CURRENT_REGION_ID = GetCurrentRegion();
local LFF_TIPTAC_DEVELOPER = {
	[3] = {
		["Player-1099-00D6E047"] = true,
		["Player-1099-006E9FB3"] = true,
		["Player-1099-025F2F49"] = true
	}
};

function LibFroznFunctions:CreateUnitRecord(unitID)

	if (not unitID) then
		return;
	end

	local unitGUID = UnitGUID(unitID);

	if (not unitGUID) then
		return;
	end

	local unitRecord = {};

	unitRecord.guid = unitGUID;
	unitRecord.id = unitID;

	unitRecord.isPlayer = UnitIsPlayer(unitID);
	unitRecord.isSelf = (unitRecord.isPlayer) and UnitIsUnit(unitID, "player");
	unitRecord.isOtherPlayer = (unitRecord.isPlayer) and (not unitRecord.isSelf);
	unitRecord.isPet = (not unitRecord.isPlayer) and UnitPlayerControlled(unitID);
	unitRecord.isBattlePet = self:UnitIsBattlePet(unitID);
	unitRecord.isWildBattlePet = self:UnitIsWildBattlePet(unitID);
	unitRecord.isBattlePetCompanion = self:UnitIsBattlePetCompanion(unitID);
	unitRecord.isNPC = (not unitRecord.isPlayer) and (not unitRecord.isPet) and (not unitRecord.isBattlePet);

	local name, normalizedForeignRealmName = UnitName(unitID);

	unitRecord.name = name;
	unitRecord.nameWithForeignRealmSuffix = GetUnitName(unitID);
	unitRecord.nameWithNormalizedForeignRealmName = GetUnitName(unitID, true);
	unitRecord.normalizedForeignRealmName = (normalizedForeignRealmName) and (normalizedForeignRealmName ~= "") and (normalizedForeignRealmName);
	unitRecord.normalizedRealmName = (unitRecord.normalizedForeignRealmName) or (GetNormalizedRealmName());
	unitRecord.fullPlayerName = (unitRecord.normalizedRealmName) and (FULL_PLAYER_NAME:format(unitRecord.name, unitRecord.normalizedRealmName)) or (unitRecord.name);

	unitRecord.sex = UnitSex(unitID);
	unitRecord.className, unitRecord.classFile, unitRecord.classID = UnitClass(unitID);
	unitRecord.classification = UnitClassification(unitID);
	unitRecord.isTipTacDeveloper = (unitRecord.isPlayer) and (LFF_TIPTAC_DEVELOPER[LFF_CURRENT_REGION_ID]) and (LFF_TIPTAC_DEVELOPER[LFF_CURRENT_REGION_ID][unitRecord.guid]) or false;

	unitRecord.npcID = (unitRecord.isNPC) and self:GetNpcIDFromGUID(unitRecord.guid) or nil;

	self:UpdateUnitRecord(unitRecord);

	return unitRecord;
end

function LibFroznFunctions:UpdateUnitRecord(unitRecord, newUnitID)

	local unitID = (newUnitID) or (unitRecord.id);
	local unitGUID = UnitGUID(unitID);

	if (self:IsSecretValue(unitGUID)) or (not unitGUID) or (unitGUID ~= unitRecord.guid) then
		return;
	end

	local unitPVPName = UnitPVPName(unitID);
	local mapID = C_Map.GetBestMapForUnit(unitID);

	unitRecord.id = unitID;
	unitRecord.timestamp = GetTime();

	unitRecord.nameWithTitle = (unitPVPName) and (unitPVPName ~= "") and (unitPVPName) or (unitRecord.name);
	unitRecord.level = (unitRecord.isBattlePet) and (UnitBattlePetLevel(unitID)) or (UnitLevel(unitID)) or -1;
	unitRecord.reactionIndex = self:GetUnitReactionIndex(unitID);

	unitRecord.powerType = UnitPowerType(unitID);
	unitRecord.power = UnitPower(unitID);
	unitRecord.powerMax = UnitPowerMax(unitID);
	unitRecord.powerIsSecretValue = (self:IsSecretValue(unitRecord.power));
	unitRecord.powerPercentIfPowerIsSecretValue = (unitRecord.powerIsSecretValue) and (UnitPowerPercent) and UnitPowerPercent(unitID, nil, nil, CurveConstants.ScaleTo100) or 0;
	unitRecord.powerMissingIfPowerIsSecretValue = (unitRecord.powerIsSecretValue) and (UnitPowerMissing) and UnitPowerMissing(unitID) or 0;

	local health, healthMax;

	if (RealMobHealth) then
		local rmhValue, rmhMaxValue = RealMobHealth.GetUnitHealth(unitRecord.id);

		if (rmhValue) and (rmhMaxValue) then
			health = rmhValue;
			healthMax = rmhMaxValue;
		end
	end

	if (not health) and (not healthMax) then
		health = UnitHealth(unitID);
		healthMax = UnitHealthMax(unitID);
	end

	unitRecord.health = (health) or 0;
	unitRecord.healthMax = (healthMax) or 0;
	unitRecord.healthIsSecretValue = (self:IsSecretValue(unitRecord.health));
	unitRecord.healthPercentIfHealthIsSecretValue = (unitRecord.healthIsSecretValue) and UnitHealthPercent(unitID, true, CurveConstants.ScaleTo100) or 0;
	unitRecord.healthMissingIfHealthIsSecretValue = (unitRecord.healthIsSecretValue) and UnitHealthMissing(unitID) or 0;

	unitRecord.map = nil;
	unitRecord.zone = nil;
	unitRecord.subzone = nil;

	if (unitRecord.isPlayer) then
		if (mapID) then
			local mapInfo = C_Map.GetMapInfo(mapID);

			unitRecord.map = (mapInfo) and (mapInfo.name);
		end

		if (unitRecord.isSelf) then
			local subzone = GetSubZoneText();

			unitRecord.zone = GetRealZoneText();
			unitRecord.subzone = (subzone ~= "") and (subzone);
		end
	end

	if (unitRecord.isPlayer) then
		local _msp = (msp or msptrp);

		if (_msp) then
			local field = "NA";

			_msp:Request(unitRecord.fullPlayerName, field);

			if (_msp.char[unitRecord.fullPlayerName] ~= nil) and (_msp.char[unitRecord.fullPlayerName].field[field] ~= "") then
				unitRecord.rpName = _msp.char[unitRecord.fullPlayerName].field[field];
			end
		end
	end
end

function LibFroznFunctions:GetAuraDataByIndex(unitID, index, filter)

	if (C_UnitAuras) and (C_UnitAuras.GetAuraDataByIndex) then

		local success = pcall(C_UnitAuras.GetAuraDataByIndex, unitID, index, filter);

		if (not success) then
			return nil;
		end

		return C_UnitAuras.GetAuraDataByIndex(unitID, index, filter);
	end

	local unitAura = { UnitAura(unitID, index, filter) };

	local name = unitAura[1];

	if (not name) then
		return nil;
	end

	return {
		name = unitAura[1],
		icon = unitAura[2],
		applications = unitAura[3],
		dispelName = unitAura[4],
		duration = unitAura[5],
		expirationTime = unitAura[6],
		sourceUnit = unitAura[7],
		isStealable = unitAura[8],
		nameplateShowPersonal = unitAura[9],
		spellId = unitAura[10],
		canApplyAura = unitAura[11],
		isBossAura = unitAura[12],
		isFromPlayerOrPlayerPet = unitAura[13],
		nameplateShowAll = unitAura[14],
		timeMod = unitAura[15],
		points = { select(16, unitAura) },

		auraInstanceID = nil,
		isHarmful = nil,
		isHelpful = nil,
		isNameplateOnly = nil,
		isRaid = nil,
		charges = nil,
		maxCharges = nil
	};
end

function LibFroznFunctions:GetAuraDataByAuraInstanceID(unitID, auraInstanceID)

	local success = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, unitID, auraInstanceID);

	if (not success) then
		return nil;
	end

	return C_UnitAuras.GetAuraDataByAuraInstanceID(unitID, auraInstanceID);
end

function LibFroznFunctions:GetAuraApplicationDisplayCount(unitID, auraInstanceID)

	local success = pcall(C_UnitAuras.GetAuraApplicationDisplayCount, unitID, auraInstanceID);

	if (not success) then
		return nil;
	end

	return C_UnitAuras.GetAuraApplicationDisplayCount(unitID, auraInstanceID);
end

function LibFroznFunctions:ForEachAura(unitID, filter, maxCount, func, usePackedAura)

	if (AuraUtil) and (AuraUtil.ForEachAura) then

		local success = pcall(C_UnitAuras.GetAuraSlots, unitID, filter, maxCount);

		if (not success) then
			return;
		end

		local function callbackFunc(nameOrAuraData, ...)
			if (usePackedAura) then
				if (not nameOrAuraData) or (not nameOrAuraData.name) then
					return;
				end
			else
				if (not nameOrAuraData) then
					return;
				end
			end

			func(nameOrAuraData, ...);
		end

		AuraUtil.ForEachAura(unitID, filter, maxCount, callbackFunc, usePackedAura);
		return;
	end

	if (maxCount) and (maxCount <= 0) then
		return;
	end

	local index = 0;

	while (true) do
		index = index + 1;

		local unitAuraData = self:GetAuraDataByIndex(unitID, index, filter);

		if (not unitAuraData) or (not unitAuraData.name) then
			break;
		end

		local done = false;

		if (usePackedAura) then
			done = func(unitAuraData);
		else
			done = func(
				auraData.name,
				auraData.icon,
				auraData.applications,
				auraData.dispelName,
				auraData.duration,
				auraData.expirationTime,
				auraData.sourceUnit,
				auraData.isStealable,
				auraData.nameplateShowPersonal,
				auraData.spellId,
				auraData.canApplyAura,
				auraData.isBossAura,
				auraData.isFromPlayerOrPlayerPet,
				auraData.nameplateShowAll,
				auraData.timeMod,
				unpack(auraData.points)
			);
		end

		if (done) then
			break;
		end

		if (maxCount) and (index == maxCount) then
			return;
		end
	end
end

function LibFroznFunctions:GetUnitCastingSpell(unitID)
	local name, displayName, textureFile, startTimeMs, endTimeMs, isTradeSkill, castID, notInterruptible, spellID, castBarID = UnitCastingInfo(unitID);
	local isEmpowered, numEmpowerStages;

	local isCasting, isChanneling, isCharging = false, false, false;
	local spellIDIsSecretValue = false;
	local durationIfSpellIDIsSecretValue;

	if (name) then
		isCasting = true;

		spellIDIsSecretValue = (self:IsSecretValue(spellID));

		if (spellIDIsSecretValue) then
			durationIfSpellIDIsSecretValue = UnitCastingDuration(unitID);
		end
	else
		name, displayName, textureFile, startTimeMs, endTimeMs, isTradeSkill, notInterruptible, spellID, isEmpowered, numEmpowerStages, castBarID = UnitChannelInfo(unitID);

		if (name) then
			if (numEmpowerStages) and (numEmpowerStages > 0) then
				isCharging = true;

				spellIDIsSecretValue = (self:IsSecretValue(spellID));

				if (spellIDIsSecretValue) then
					durationIfSpellIDIsSecretValue = UnitEmpoweredChannelDuration(unitID);
				else
					endTimeMs = endTimeMs + GetUnitEmpowerHoldAtMaxTime(unitRecord.id);
				end
			else
				isChanneling = true;

				spellIDIsSecretValue = (self:IsSecretValue(spellID));

				if (spellIDIsSecretValue) then
					durationIfSpellIDIsSecretValue = UnitChannelDuration(unitID);
				end
			end
		end
	end

	return {
		isCasting = isCasting,
		isChanneling = isChanneling,
		isCharging = isCharging,
		name = name,
		displayName = displayName,
		textureFile = textureFile,
		startTime = (startTimeMs) and (not spellIDIsSecretValue) and
			(startTimeMs / 1000) or nil,
		endTime = (endTimeMs) and (not spellIDIsSecretValue) and
			(endTimeMs / 1000) or nil,
		durationIfSpellIDIsSecretValue = durationIfSpellIDIsSecretValue,
		isTradeSkill = isTradeSkill,
		castID = castID,
		notInterruptible = notInterruptible,
		spellID = spellID,
		spellIDIsSecretValue = spellIDIsSecretValue,
		isEmpowered = isEmpowered,
		numEmpowerStages = numEmpowerStages,
		castBarID = castBarID
	};
end

function LibFroznFunctions:GetUnitFactionGroup(unitID)
	local englishFaction, localizedFaction = UnitFactionGroup(unitID);

	if (englishFaction) then

		if (englishFaction == "Neutral") then
			localizedFaction = FACTION_NEUTRAL;

		elseif (self:UnitIsMercenary(unitID)) then
			if (englishFaction == "Horde") then
				englishFaction = "Alliance";
				localizedFaction = FACTION_ALLIANCE;
			elseif (englishFaction == "Alliance") then
				englishFaction = "Horde";
				localizedFaction = FACTION_HORDE;
			end
		end
	end

	return englishFaction, localizedFaction;
end

local frameForGroupRosterUpdate, playerGuildClubIDCache;
local playerGuildClubMemberInfosCache = {};

function LibFroznFunctions:GetPlayerGuildClubMemberInfo(unitGUID)

	if (not frameForGroupRosterUpdate) then

		local function cachePlayerGuildClubMemberInfosFn()

			playerGuildClubIDCache = nil;
			wipe(playerGuildClubMemberInfosCache);

			if (not IsInGuild()) then
				return;
			end

			if (not playerGuildClubIDCache) then
				playerGuildClubIDCache = C_Club.GetGuildClubId();
			end

			if (playerGuildClubIDCache) then
				local playerGuildClubMemberIDs = C_Club.GetClubMembers(playerGuildClubIDCache);

				if (not self:IsSecretValue(playerGuildClubMemberIDs)) then
    				for _, playerGuildClubMemberID in ipairs(playerGuildClubMemberIDs) do
    					local playerGuildClubMemberInfo = C_Club.GetMemberInfo(playerGuildClubIDCache, playerGuildClubMemberID);

    					if (playerGuildClubMemberInfo) and (playerGuildClubMemberInfo.guid) then
    						playerGuildClubMemberInfosCache[playerGuildClubMemberInfo.guid] = playerGuildClubMemberInfo;
    					end
    				end
				end
			end
		end

		cachePlayerGuildClubMemberInfosFn();

		frameForGroupRosterUpdate = CreateFrame("Frame", LIB_NAME .. "-" .. LIB_MINOR .. "_GetPlayerGuildClubMemberInfo");
		frameForGroupRosterUpdate:Hide();

		frameForGroupRosterUpdate:SetScript("OnEvent", function(self, event, ...)
			self[event](self, event, ...);
		end);

		function frameForGroupRosterUpdate:PLAYER_LOGIN()

			if (IsInGuild()) then
				C_GuildInfo.GuildRoster();
			end
		end

		function frameForGroupRosterUpdate:PLAYER_GUILD_UPDATE()

			cachePlayerGuildClubMemberInfosFn();
		end

		function frameForGroupRosterUpdate:GUILD_ROSTER_UPDATE()

			cachePlayerGuildClubMemberInfosFn();
		end

		frameForGroupRosterUpdate:RegisterEvent("PLAYER_LOGIN");
		frameForGroupRosterUpdate:RegisterEvent("PLAYER_GUILD_UPDATE");
		frameForGroupRosterUpdate:RegisterEvent("GUILD_ROSTER_UPDATE");
	end

	if (not unitGUID) then
		return nil;
	end

	return playerGuildClubMemberInfosCache[unitGUID];
end

local LFF_INSPECT_TIMEOUT = 2;
local LFF_INSPECT_FAIL_TIMEOUT = 1;
local LFF_CACHE_TIMEOUT = 5;

local frameForDelayedInspection = CreateFrame("Frame", LIB_NAME .. "-" .. LIB_MINOR .. "_DelayedInspection");
frameForDelayedInspection:Hide();

frameForDelayedInspection:SetScript("OnEvent", function(self, event, ...)
	self[event](self, event, ...);
end);

local unitCache = {};
local eventsForInspectingRegistered = false;

LFF_INSPECT_STATUS = {
	queuedForNextInspect = 1,
	waitingForInspectData = 2
};

function LibFroznFunctions:InspectUnit(unitID, callbackForInspectData, removeCallbackFromQueuedInspectCallbacks, bypassUnitCacheTimeout)

	if (not eventsForInspectingRegistered) then
		frameForDelayedInspection:RegisterEvent("INSPECT_READY");
		eventsForInspectingRegistered = true;
	end

	if (removeCallbackFromQueuedInspectCallbacks) then
		self:RemoveCallbackFromQueuedInspectCallbacks(callbackForInspectData);
	end

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID) and (UnitIsPlayer(unitID));

	if (not isValidUnitID) then
		return;
	end

	local isSelf = UnitIsUnit(unitID, "player");

	if (self:IsSecretValue(isSelf)) then
		return;
	end

	local unitGUID = UnitGUID(unitID);
	local unitCacheRecord = frameForDelayedInspection:GetUnitCacheRecord(unitID, unitGUID);

	if (not unitCacheRecord) then
		return;
	end

	if (unitCacheRecord.isSelf) then
		frameForDelayedInspection:InspectDataAvailable(unitID, unitCacheRecord);

	elseif (not bypassUnitCacheTimeout) and (GetTime() - unitCacheRecord.timestampLastInspect <= LFF_CACHE_TIMEOUT) then
		frameForDelayedInspection:FinishInspect(unitCacheRecord, true);

	else
		frameForDelayedInspection:InitiateInspectRequest(unitID, unitCacheRecord, callbackForInspectData);
	end

	return unitCacheRecord;
end

function LibFroznFunctions:RemoveCallbackFromQueuedInspectCallbacks(callbackForInspectData)
	for _, unitCacheRecord in ipairs(unitCache) do
		unitCacheRecord.callbacks:Remove(callbackForInspectData);
	end
end

function frameForDelayedInspection:GetUnitCacheRecord(unitID, unitGUID)

	if (LibFroznFunctions:IsSecretValue(unitGUID)) or (not unitGUID) then
		return;
	end

	local unitCacheRecord = unitCache[unitGUID];

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID) and (UnitIsPlayer(unitID));

	if (isValidUnitID) then
		if (unitCacheRecord) then

			unitCacheRecord = LibFroznFunctions:GetUnitRecordFromCache(unitID);
		else

			unitCacheRecord = frameForDelayedInspection:CreateUnitCacheRecord(unitID, unitGUID);
		end
	end

	return unitCacheRecord;
end

function frameForDelayedInspection:CreateUnitCacheRecord(unitID, unitGUID)
	local unitCacheRecord = LibFroznFunctions:GetUnitRecordFromCache(unitID);
	unitCache[unitGUID] = unitCacheRecord;

	unitCacheRecord.needsInspect = false;
	unitCacheRecord.canInspect = nil;
	unitCacheRecord.inspectStatus = nil;
	unitCacheRecord.inspectTimestamp = 0;
	unitCacheRecord.timestampLastInspect = 0;
	unitCacheRecord.callbacks = LibFroznFunctions:CreatePushArray();

	unitCacheRecord.talents = LibFroznFunctions:AreTalentsAvailable(unitID, unitCacheRecord.isSelf);
	unitCacheRecord.averageItemLevel = LibFroznFunctions:IsAverageItemLevelAvailable(unitID);

	return unitCacheRecord;
end

function LibFroznFunctions:IsInspectFrameOpen()
	return (InspectFrame and InspectFrame:IsShown()) or (Examiner and Examiner:IsShown());
end

function LibFroznFunctions:CanInspect(unitID)

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID) and (UnitIsPlayer(unitID));

	if (not isValidUnitID) then
		return false;
	end

	if (self:IsInspectFrameOpen()) then
		return false;
	end

	local function checkFn()
		return CanInspect(unitID);
	end

	if (self.hasWoWFlavor.needsSuppressingErrorMessageAndSpeechWhenCallingCanInspect) then
		return self:CallFunctionAndSuppressErrorMessageAndSpeech(checkFn);
	end

	return checkFn();
end

local unitCacheQueuedForNextInspect = LibFroznFunctions:CreatePushArray();

function frameForDelayedInspection:InitiateInspectRequest(unitID, unitCacheRecord, callbackForInspectData)

	unitCacheRecord.canInspect = LibFroznFunctions:CanInspect(unitID);

	if (not unitCacheRecord.canInspect) then
		frameForDelayedInspection:FinishInspect(unitCacheRecord, true);

		return;
	end

	if (unitCacheRecord.inspectStatus == LFF_INSPECT_STATUS.waitingForInspectData) and (GetTime() - unitCacheRecord.inspectTimestamp <= LFF_INSPECT_FAIL_TIMEOUT) then
		return;
	end

	unitCacheRecord.needsInspect = true;
	unitCacheRecord.callbacks:PushUnique(callbackForInspectData);

	unitCacheRecord.inspectStatus = LFF_INSPECT_STATUS.queuedForNextInspect;
	unitCacheRecord.inspectTimestamp = 0;

	frameForDelayedInspection:AddQueuedInspectRequest(unitCacheRecord);
end

function frameForDelayedInspection:AddQueuedInspectRequest(unitCacheRecord)
	unitCacheQueuedForNextInspect:PushUniqueOnTop(unitCacheRecord);

	frameForDelayedInspection:Show();
end

function frameForDelayedInspection:RemoveQueuedInspectRequest(unitCacheRecord)
	local itemsRemoved = unitCacheQueuedForNextInspect:Remove(unitCacheRecord);

	if (itemsRemoved > 0) then

		if (unitCacheQueuedForNextInspect:GetCount() == 0) then
			frameForDelayedInspection:Hide();
		end
	end
end

frameForDelayedInspection.NextNotifyInspectTimestamp = GetTime();
frameForDelayedInspection.NotifyInspectHooked = false;

frameForDelayedInspection:SetScript("OnUpdate", function(self, elapsed)
	if (self.NextNotifyInspectTimestamp <= GetTime()) then

		local unitCacheRecord, unitID, unitIDForNotifyInspectFound;

		repeat
			unitCacheRecord = unitCacheQueuedForNextInspect:Pop();

			if (not unitCacheRecord) then
				self:Hide();
				return;
			end

			unitID = LibFroznFunctions:GetUnitIDFromGUID(unitCacheRecord.guid);
			unitIDForNotifyInspectFound = true;

			if (not unitID) then
				frameForDelayedInspection:FinishInspect(unitCacheRecord, true);
				unitIDForNotifyInspectFound = false;
			else
				unitCacheRecord.canInspect = LibFroznFunctions:CanInspect(unitID);

				if (not unitCacheRecord.canInspect) then
					frameForDelayedInspection:FinishInspect(unitCacheRecord, true);
					unitIDForNotifyInspectFound = false;
				end
			end
		until (unitIDForNotifyInspectFound);

		frameForDelayedInspection:HookNotifyInspect();

		NotifyInspect(unitID);

		if (unitCacheQueuedForNextInspect:GetCount() == 0) then
			self:Hide();
		end
	end
end);

function frameForDelayedInspection:HookNotifyInspect()

	if (frameForDelayedInspection.NotifyInspectHooked) then
		return;
	end

	hooksecurefunc("NotifyInspect", function(unitID)

		local unitGUID = UnitGUID(unitID);
		local unitCacheRecord = frameForDelayedInspection:GetUnitCacheRecord(unitID, unitGUID);

		if (unitCacheRecord) then
			unitCacheRecord.inspectStatus = LFF_INSPECT_STATUS.waitingForInspectData;
			unitCacheRecord.inspectTimestamp = GetTime();

			frameForDelayedInspection:RemoveQueuedInspectRequest(unitCacheRecord);
		end

		frameForDelayedInspection.NextNotifyInspectTimestamp = GetTime() + LFF_INSPECT_TIMEOUT;
	end);

	frameForDelayedInspection.NotifyInspectHooked = true;
end

function frameForDelayedInspection:INSPECT_READY(event, unitGUID)

	if (not unitGUID) then
		return;
	end

	local unitID = LibFroznFunctions:GetUnitIDFromGUID(unitGUID);
	local unitCacheRecord = frameForDelayedInspection:GetUnitCacheRecord(unitID, unitGUID);

	if (unitCacheRecord) then
		self:InspectDataAvailable(unitID, unitCacheRecord);
	end
end

function frameForDelayedInspection:InspectDataAvailable(unitID, unitCacheRecord)

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID);

	if (not isValidUnitID) then
		frameForDelayedInspection:FinishInspect(unitCacheRecord, true);
		return;
	end

	unitCacheRecord.talents = LibFroznFunctions:GetTalents(unitID);
	unitCacheRecord.averageItemLevel = LibFroznFunctions:GetAverageItemLevel(unitID, function(averageItemLevel)
		unitCacheRecord.averageItemLevel = averageItemLevel;

		frameForDelayedInspection:FinishInspectDataAvailable(unitCacheRecord);
	end);

	frameForDelayedInspection:FinishInspectDataAvailable(unitCacheRecord);
end

function frameForDelayedInspection:FinishInspectDataAvailable(unitCacheRecord)

	local numDataIsSet = 0;

	if (unitCacheRecord.talents ~= LFF_TALENTS.available) and (unitCacheRecord.talents ~= LFF_TALENTS.na) then
		numDataIsSet = numDataIsSet + 1;
	end
	if (unitCacheRecord.averageItemLevel ~= LFF_AVERAGE_ITEM_LEVEL.available) and (unitCacheRecord.averageItemLevel ~= LFF_AVERAGE_ITEM_LEVEL.na) then
		numDataIsSet = numDataIsSet + 1;
	end

	if (numDataIsSet == 0) then
		frameForDelayedInspection:FinishInspect(unitCacheRecord, true, true);
	elseif (numDataIsSet < 2) then
		frameForDelayedInspection:FinishInspect(unitCacheRecord, false, true);
	else
		unitCacheRecord.timestamp = GetTime();

		frameForDelayedInspection:FinishInspect(unitCacheRecord);
	end
end

function frameForDelayedInspection:FinishInspect(unitCacheRecord, noInspectDataAvailable, noClearCallbacksForInspectData)

	if (not noInspectDataAvailable) then
		for _, callback in ipairs(unitCacheRecord.callbacks) do
			callback(unitCacheRecord);
		end
	end

	if (not noClearCallbacksForInspectData) then
		unitCacheRecord.callbacks:Clear();
	end

	unitCacheRecord.needsInspect = false;
	unitCacheRecord.inspectStatus = nil;
	unitCacheRecord.inspectTimestamp = 0;

	frameForDelayedInspection:RemoveQueuedInspectRequest(unitCacheRecord);
end

LFF_TALENTS = {
	available = 1,
	na = 2,
	none = 3
};

function LibFroznFunctions:AreTalentsAvailable(unitID, isSelf)

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID) and (UnitIsPlayer(unitID));

	if (not isValidUnitID) then
		return;
	end

	local unitLevel = UnitLevel(unitID);

	if (unitLevel < 10 and unitLevel ~= -1) then
		return LFF_TALENTS.na;
	end

	if (not isSelf) and (not self.hasWoWFlavor.talentsAvailableForInspectedUnit) then
		return LFF_TALENTS.na;
	end

	return LFF_TALENTS.available;
end

function LibFroznFunctions:GetTalents(unitID)

	local isSelf = UnitIsUnit(unitID, "player");
	local areTalentsAvailable = self:AreTalentsAvailable(unitID, isSelf);

	if (areTalentsAvailable ~= LFF_TALENTS.available) then
		return areTalentsAvailable;
	end

	local talents = {};

	if (self.hasWoWFlavor.specializationAvailable) then
		local pointsSpent = {};

		if (LibFroznFunctions.hasWoWFlavor.specializationGroupsAvailable) then
			local talentTabName, talentTabIcon;
			local talentsFound = false;

			if (isSelf) and (C_SpecializationInfo.CanPlayerUseTalentSpecUI()) or (not isSelf) and (C_Traits.HasValidInspectData()) then
				local configID = (isSelf) and (C_ClassTalents) and (C_ClassTalents.GetActiveConfigID) and (C_ClassTalents.GetActiveConfigID()) or (not isSelf) and (Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID);

				if (configID) then
					local configInfo = C_Traits.GetConfigInfo(configID);

					if (configInfo) and (configInfo.treeIDs) then
						local primaryTreeID = configInfo.treeIDs[1];

						if (primaryTreeID) then
							local groupDisplayInfos = C_Traits.GetGroupDisplayInfoByTreeID(primaryTreeID);

							if (groupDisplayInfos) then
								local maxPointsSpent;

								for _, groupDisplayInfo in ipairs(groupDisplayInfos) do
									local groupCurrencyInfos = C_Traits.GetGroupCurrencyInfo(configID, { groupDisplayInfo.groupID });

									talentsFound = true;

									if (groupCurrencyInfos) and (#groupCurrencyInfos > 0) then
										local groupCurrencyInfo = groupCurrencyInfos[1];

										if (groupCurrencyInfo) then
											groupCurrencyInfo = groupCurrencyInfo.currencyInfos[1];

											if (groupCurrencyInfo) and (groupCurrencyInfo.spent) then
												local traitCurrencyFlags, traitCurrencyType, currencyTypesID, traitCurrencyIcon = C_Traits.GetTraitCurrencyInfo(groupCurrencyInfo.traitCurrencyID);

												if (self:ExistsInTable(traitCurrencyFlags, { Enum.TraitCurrencyFlag.UseClassIcon, Enum.TraitCurrencyFlag.UseSpecIcon })) then
													local _pointsSpent = groupCurrencyInfo.spent;

													tinsert(pointsSpent, _pointsSpent);

													if (not maxPointsSpent) or (_pointsSpent > maxPointsSpent) then
														maxPointsSpent = _pointsSpent;
														talentTabName, talentTabIcon = groupDisplayInfo.displayName, groupDisplayInfo.icon;
													end
												end
											end
										end
									else
										tinsert(pointsSpent, 0);
									end
								end
							end
						end
					end
				end
			end

			if (not talentsFound) then
				return LFF_TALENTS.none;
			end

			if (talentTabName) and (talentTabName ~= "") then
				talents.name = talentTabName;
			end

			talents.iconFileID = talentTabIcon;
		else
			local specializationName, specializationIcon, role, _;

			if (isSelf) then
				local specIndex = self:GetSpecialization();

				if (not specIndex) then
					return LFF_TALENTS.none;
				end

				_, specializationName, _, specializationIcon, role = self:GetSpecializationInfo(specIndex);
			else
				local specializationID = GetInspectSpecialization(unitID);

				if (specializationID == 0) then
					return LFF_TALENTS.none;
				end

				_, specializationName, _, specializationIcon, role = GetSpecializationInfoByID(specializationID);
			end

			if (specializationName ~= "") then
				talents.name = specializationName;
			end

			talents.role = role;
			talents.iconFileID = specializationIcon;

			if (isSelf) and (C_SpecializationInfo.CanPlayerUseTalentSpecUI()) or (not isSelf) and (C_Traits.HasValidInspectData()) then
				local configID = (isSelf) and (C_ClassTalents) and (C_ClassTalents.GetActiveConfigID) and (C_ClassTalents.GetActiveConfigID()) or (not isSelf) and (Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID);

				if (configID) then
					local configInfo = C_Traits.GetConfigInfo(configID);

					if (configInfo) and (configInfo.treeIDs) then
						local treeID = configInfo.treeIDs[1];

						if (treeID) then
							local treeCurrencyInfo = C_Traits.GetTreeCurrencyInfo(configID, treeID, false);

							if (treeCurrencyInfo) then
								for _, treeCurrencyInfoItem in ipairs(treeCurrencyInfo) do
									if (treeCurrencyInfoItem.spent) then
										local traitCurrencyFlags, traitCurrencyType, currencyTypesID, traitCurrencyIcon = C_Traits.GetTraitCurrencyInfo(treeCurrencyInfoItem.traitCurrencyID);

										if (self:ExistsInTable(traitCurrencyFlags, { Enum.TraitCurrencyFlag.UseClassIcon, Enum.TraitCurrencyFlag.UseSpecIcon })) and (treeCurrencyInfoItem.spent) then
											tinsert(pointsSpent, treeCurrencyInfoItem.spent);
										end
									end
								end
							end
						end
					end
				end
			end
		end

		if (#pointsSpent > 0) then
			talents.pointsSpent = pointsSpent;
		end
	else

		local activeTalentGroup = GetActiveTalentGroup and GetActiveTalentGroup(not isSelf);
		local numTalentTabs = GetNumTalentTabs(not isSelf);

		if (not numTalentTabs) then
			return LFF_TALENTS.none;
		end

		local talentTabName, talentTabIcon;
		local pointsSpent = {};
		local maxPointsSpent;

		for tabIndex = 1, numTalentTabs do
			local _, _talentTabName, _, _talentTabIcon, _pointsSpent = GetTalentTabInfo(tabIndex, not isSelf, nil, activeTalentGroup);

			tinsert(pointsSpent, _pointsSpent);

			if (not maxPointsSpent) or (_pointsSpent > maxPointsSpent) then
				maxPointsSpent = _pointsSpent;
				talentTabName, talentTabIcon = _talentTabName, _talentTabIcon;
			end
		end

		if (talentTabName ~= "") then
			talents.name = talentTabName;
		end

		talents.iconFileID = talentTabIcon;

		if (#pointsSpent > 0) then
			talents.pointsSpent = pointsSpent;
		end
	end

	return talents;
end

LFF_AVERAGE_ITEM_LEVEL = {
	available = 1,
	na = 2,
	none = 3
};

function LibFroznFunctions:IsAverageItemLevelAvailable(unitID)

	local isValidUnitID = (not LibFroznFunctions:IsSecretValue(unitID)) and (unitID) and (UnitIsPlayer(unitID));

	if (not isValidUnitID) then
		return;
	end

	local unitLevel = UnitLevel(unitID);

	if (unitLevel < 10 and unitLevel ~= -1) then
		return LFF_AVERAGE_ITEM_LEVEL.na;
	end

	return LFF_AVERAGE_ITEM_LEVEL.available;
end

function LibFroznFunctions:GetAverageItemLevel(unitID, callbackForItemData)

	local isAverageItemLevelAvailable = self:IsAverageItemLevelAvailable(unitID);

	if (isAverageItemLevelAvailable ~= LFF_AVERAGE_ITEM_LEVEL.available) then
		return isAverageItemLevelAvailable;
	end

	local itemCountWaitingForData = 0;
	local unitGUID = UnitGUID(unitID);

	for i = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
		local itemID = GetInventoryItemID(unitID, i);

		if (itemID) then
			local item = Item:CreateFromItemID(itemID);

			if (not item:IsItemEmpty()) and (not item:IsItemDataCached()) then
				itemCountWaitingForData = itemCountWaitingForData + 1;

				item:ContinueOnItemLoad(function()
					itemCountWaitingForData = itemCountWaitingForData - 1;

					if (itemCountWaitingForData == 0) then
						LFF_GetAverageItemLevelFromItemData(unitID, callbackForItemData, unitGUID);
					end
				end);
			end
		end
	end

	if (itemCountWaitingForData > 0) then
		return LFF_AVERAGE_ITEM_LEVEL.available;
	end

	return LFF_GetAverageItemLevelFromItemData(unitID);
end

function LFF_GetAverageItemLevelFromItemData(unitID, callbackForItemData, unitGUID)

	if (callbackForItemData) and (unitGUID) then
		local _unitGUID = UnitGUID(unitID);

		if (LibFroznFunctions:IsSecretValue(_unitGUID)) or (_unitGUID ~= unitGUID) then
			return;
		end
	end

	local items = {};
	local itemCount = 0;

	for i = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
		local itemLink = GetInventoryItemLink(unitID, i);

		if (itemLink) then
			local item = Item:CreateFromItemLink(itemLink);

			if (not item:IsItemEmpty()) then
				local effectiveILvl = LibFroznFunctions:GetItemLevelByUnitAndInventorySlot(unitID, i) or item:GetCurrentItemLevel();
				local quality = item:GetItemQuality();
				local inventoryType = item:GetInventoryType();

				items[i] = {
					item = item,
					effectiveILvl = effectiveILvl or 0,
					quality = quality or 0,
					inventoryType = inventoryType
				};

				itemCount = itemCount + 1;
			end
		end
	end

	if (itemCount == 0) then
		if (callbackForItemData) then
			callbackForItemData(LFF_AVERAGE_ITEM_LEVEL.none);
		end

		return LFF_AVERAGE_ITEM_LEVEL.none;
	end

	local totalScore = 0;
	local totalItems = 0;
	local totalQuality = 0;
	local totalItemsForQuality = 0;
	local averageItemLevel;
	local totalQualityColor;
	local TacoTipGearScore = 0;
	local TacoTipGearScoreQualityColor;
	local TipTacGearScore = 0;
	local TipTacGearScoreQualityColor;

	local ignoreInventorySlots = {
		[INVSLOT_BODY] = true,
		[INVSLOT_TABARD] = true,
		[INVSLOT_RANGED] = true
	};

	local twoHandedInventoryTypes = {
		[Enum.InventoryType.IndexRangedType] = true,
		[Enum.InventoryType.IndexRangedrightType] = true,
		[Enum.InventoryType.Index2HweaponType] = true
	};

	local slotModForTipTacGearScore = {
		[Enum.InventoryType.IndexNeckType] = 0.5625,
		[Enum.InventoryType.IndexShoulderType] = 0.75,
		[Enum.InventoryType.IndexBodyType] = 0,
		[Enum.InventoryType.IndexWaistType] = 0.75,
		[Enum.InventoryType.IndexFeetType] = 0.75,
		[Enum.InventoryType.IndexWristType] = 0.5625,
		[Enum.InventoryType.IndexHandType] = 0.75,
		[Enum.InventoryType.IndexFingerType] = 0.5625,
		[Enum.InventoryType.IndexTrinketType] = 0.5625,
		[Enum.InventoryType.IndexRangedType] = 0.3164,
		[Enum.InventoryType.IndexCloakType] = 0.5625,
		[Enum.InventoryType.IndexThrownType] = 0.3164,
		[Enum.InventoryType.IndexRangedrightType] = 0.3164,
		[Enum.InventoryType.IndexRelicType] = 0.3164
	};

	local itemMainHand = items[INVSLOT_MAINHAND];
	local itemOffHand = items[INVSLOT_OFFHAND];

	local isMainHandOnly = (itemMainHand) and (not itemOffHand);

	local isMainHandArtifact = (itemMainHand) and (itemMainHand.quality == LFF_ITEM_QUALITY.Artifact);
	local itemMainHandEffectiveILvl = (itemMainHand) and (itemMainHand.effectiveILvl);

	local isOffHandArtifact = (itemOffHand) and (itemOffHand.quality == LFF_ITEM_QUALITY.Artifact);
	local itemOffHandEffectiveILvl = (itemOffHand) and (itemOffHand.effectiveILvl);

	for i, item in pairs(items) do

		local quality = item.quality;

		if (quality == 7) or (quality == 8) then
			quality = 3;
		end

		if (not ignoreInventorySlots[i]) then
			local twoHandedMainHandOnly = false;
			local iLvlToAdd;

			totalItems = totalItems + 1;

			if (i == INVSLOT_MAINHAND) or (i == INVSLOT_OFFHAND) then
				if (isMainHandOnly) then
					if (twoHandedInventoryTypes[item.inventoryType]) then
						iLvlToAdd = item.effectiveILvl * 2;
						totalItems = totalItems + 1;
						twoHandedMainHandOnly = true;
					else
						iLvlToAdd = item.effectiveILvl;
					end
				else
					if (isMainHandArtifact) or (isOffHandArtifact) then
						if (itemMainHandEffectiveILvl > itemOffHandEffectiveILvl) then
							iLvlToAdd = itemMainHandEffectiveILvl;
						else
							iLvlToAdd = itemOffHandEffectiveILvl;
						end
					else
						iLvlToAdd = item.effectiveILvl;
					end
				end
			else
				iLvlToAdd = item.effectiveILvl;
			end

			totalScore = totalScore + iLvlToAdd;
			totalItemsForQuality = totalItemsForQuality + 1;
			totalQuality = totalQuality + quality;

			local performancePerILvlForTipTacGearScore = LibFroznFunctions.hasWoWFlavor.itemLevelOfFirstRaidTierSet and math.pow(1.01, (twoHandedMainHandOnly and (iLvlToAdd / 2) or iLvlToAdd) - LibFroznFunctions.hasWoWFlavor.itemLevelOfFirstRaidTierSet) or 1;
			local qualityModForTipTacGearScore = LibFroznFunctions:ExistsInTable(quality, { 0, 1 }) and 0.005 or (quality == 5) and 1.3 or (quality == 6) and 1.69 or 1;

			TipTacGearScore = TipTacGearScore + (LibFroznFunctions.hasWoWFlavor.itemLevelOfFirstRaidTierSet or iLvlToAdd) * performancePerILvlForTipTacGearScore * (slotModForTipTacGearScore[item.inventoryType] or 1) * (LibFroznFunctions:ExistsInTable(quality, { 0, 1 }) and 0.005 or (quality == 5) and 1.3 or (quality == 6) and 1.69 or 1);
		end
	end

	if (totalItems == 0) then
		if (callbackForItemData) then
			callbackForItemData(LFF_AVERAGE_ITEM_LEVEL.none);
		end

		return LFF_AVERAGE_ITEM_LEVEL.none;
	end

	local isSelf = UnitIsUnit(unitID, "player");

	if (isSelf) and (GetAverageItemLevel) then
		local avgItemLevel, avgItemLevelEquipped, avgItemLevelPvP = GetAverageItemLevel();

		averageItemLevel = math.floor(avgItemLevelEquipped);

		if (GetItemLevelColor) then
			totalQualityColor = LibFroznFunctions:CreateColorSmart(GetItemLevelColor());
		end
	elseif (C_PaperDollInfo) and (C_PaperDollInfo.GetInspectItemLevel) then
		averageItemLevel = C_PaperDollInfo.GetInspectItemLevel(unitID);
	end

	if (not averageItemLevel) or (averageItemLevel == 0) then
		averageItemLevel = math.floor(totalScore / 16);
	end

	if (not totalQualityColor) then
		totalQualityColor = LibFroznFunctions:GetItemQualityColor(Round(totalQuality / totalItemsForQuality), LFF_ITEM_QUALITY.Common);
	end

	TacoTipGearScore, TacoTipGearScoreQualityColor = LFF_GetTacoTipGearScoreFromItemData(unitID, (unitGUID or UnitGUID(unitID)), items);
	TipTacGearScore = math.floor(TipTacGearScore);
	TipTacGearScoreQualityColor = totalQualityColor;

	local returnAverageItemLevel = {
		value = averageItemLevel,
		qualityColor = totalQualityColor,
		totalItems = totalItemsForQuality,
		TacoTipGearScore = TacoTipGearScore,
		TacoTipGearScoreQualityColor = TacoTipGearScoreQualityColor,
		TipTacGearScore = TipTacGearScore,
		TipTacGearScoreQualityColor = TipTacGearScoreQualityColor
	};

	if (callbackForItemData) then
		callbackForItemData(returnAverageItemLevel);
	end

	return returnAverageItemLevel;
end

function LFF_GetTacoTipGearScoreFromItemData(unitID, unitGUID, items)
	local BRACKET_SIZE = 1000

	if (LibFroznFunctions.isWoWFlavor.WotLKC) then
		BRACKET_SIZE = 1000

	elseif (LibFroznFunctions.isWoWFlavor.TBC) then
		BRACKET_SIZE = 400

	elseif (LibFroznFunctions.isWoWFlavor.ClassicEra) then
		BRACKET_SIZE = 200
	end

	local MAX_SCORE = BRACKET_SIZE*6-1

	local GS_ItemTypes = {
		["INVTYPE_RELIC"] = { ["SlotMOD"] = 0.3164, ["ItemSlot"] = 18, ["Enchantable"] = false},
		["INVTYPE_TRINKET"] = { ["SlotMOD"] = 0.5625, ["ItemSlot"] = 33, ["Enchantable"] = false },
		["INVTYPE_2HWEAPON"] = { ["SlotMOD"] = 2.000, ["ItemSlot"] = 16, ["Enchantable"] = true },
		["INVTYPE_WEAPONMAINHAND"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 16, ["Enchantable"] = true },
		["INVTYPE_WEAPONOFFHAND"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 17, ["Enchantable"] = true },
		["INVTYPE_RANGED"] = { ["SlotMOD"] = 0.3164, ["ItemSlot"] = 18, ["Enchantable"] = true },
		["INVTYPE_THROWN"] = { ["SlotMOD"] = 0.3164, ["ItemSlot"] = 18, ["Enchantable"] = false },
		["INVTYPE_RANGEDRIGHT"] = { ["SlotMOD"] = 0.3164, ["ItemSlot"] = 18, ["Enchantable"] = false },
		["INVTYPE_SHIELD"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 17, ["Enchantable"] = true },
		["INVTYPE_WEAPON"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 36, ["Enchantable"] = true },
		["INVTYPE_HOLDABLE"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 17, ["Enchantable"] = false },
		["INVTYPE_HEAD"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 1, ["Enchantable"] = true },
		["INVTYPE_NECK"] = { ["SlotMOD"] = 0.5625, ["ItemSlot"] = 2, ["Enchantable"] = false },
		["INVTYPE_SHOULDER"] = { ["SlotMOD"] = 0.7500, ["ItemSlot"] = 3, ["Enchantable"] = true },
		["INVTYPE_CHEST"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 5, ["Enchantable"] = true },
		["INVTYPE_ROBE"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 5, ["Enchantable"] = true },
		["INVTYPE_WAIST"] = { ["SlotMOD"] = 0.7500, ["ItemSlot"] = 6, ["Enchantable"] = false },
		["INVTYPE_LEGS"] = { ["SlotMOD"] = 1.0000, ["ItemSlot"] = 7, ["Enchantable"] = true },
		["INVTYPE_FEET"] = { ["SlotMOD"] = 0.75, ["ItemSlot"] = 8, ["Enchantable"] = true },
		["INVTYPE_WRIST"] = { ["SlotMOD"] = 0.5625, ["ItemSlot"] = 9, ["Enchantable"] = true },
		["INVTYPE_HAND"] = { ["SlotMOD"] = 0.7500, ["ItemSlot"] = 10, ["Enchantable"] = true },
		["INVTYPE_FINGER"] = { ["SlotMOD"] = 0.5625, ["ItemSlot"] = 31, ["Enchantable"] = false },
		["INVTYPE_CLOAK"] = { ["SlotMOD"] = 0.5625, ["ItemSlot"] = 15, ["Enchantable"] = true },
		["INVTYPE_BODY"] = { ["SlotMOD"] = 0, ["ItemSlot"] = 4, ["Enchantable"] = false },
	}

	local GS_Rarity = {
		[0] = {Red = 0.55, Green = 0.55, Blue = 0.55 },
		[1] = {Red = 1.00, Green = 1.00, Blue = 1.00 },
		[2] = {Red = 0.12, Green = 1.00, Blue = 0.00 },
		[3] = {Red = 0.00, Green = 0.50, Blue = 1.00 },
		[4] = {Red = 0.69, Green = 0.28, Blue = 0.97 },
		[5] = {Red = 0.94, Green = 0.09, Blue = 0.00 },
		[6] = {Red = 1.00, Green = 0.00, Blue = 0.00 },
		[7] = {Red = 0.90, Green = 0.80, Blue = 0.50 },
	}

	local GS_Formula = {
		["A"] = {
			[4] = { ["A"] = 91.4500, ["B"] = 0.6500 },
			[3] = { ["A"] = 81.3750, ["B"] = 0.8125 },
			[2] = { ["A"] = 73.0000, ["B"] = 1.0000 }
		},
		["B"] = {
			[4] = { ["A"] = 26.0000, ["B"] = 1.2000 },
			[3] = { ["A"] = 0.7500, ["B"] = 1.8000 },
			[2] = { ["A"] = 8.0000, ["B"] = 2.0000 },
			[1] = { ["A"] = 0.0000, ["B"] = 2.2500 }
		},
		["C"] = {
			[4] = { ["A"] = 0.2500, ["B"] = 1.6275 }
		},
	}

	local GS_Quality = {
		[BRACKET_SIZE*6] = {
			["Red"] = { ["A"] = 0.94, ["B"] = BRACKET_SIZE*5, ["C"] = 0.00006, ["D"] = 1 },
			["Blue"] = { ["A"] = 0.47, ["B"] = BRACKET_SIZE*5, ["C"] = 0.00047, ["D"] = -1 },
			["Green"] = { ["A"] = 0, ["B"] = 0, ["C"] = 0, ["D"] = 0 },
			["Description"] = "Legendary"
		},
		[BRACKET_SIZE*5] = {
			["Red"] = { ["A"] = 0.69, ["B"] = BRACKET_SIZE*4, ["C"] = 0.00025, ["D"] = 1 },
			["Blue"] = { ["A"] = 0.28, ["B"] = BRACKET_SIZE*4, ["C"] = 0.00019, ["D"] = 1 },
			["Green"] = { ["A"] = 0.97, ["B"] = BRACKET_SIZE*4, ["C"] = 0.00096, ["D"] = -1 },
			["Description"] = "Epic"
		},
		[BRACKET_SIZE*4] = {
			["Red"] = { ["A"] = 0.0, ["B"] = BRACKET_SIZE*3, ["C"] = 0.00069, ["D"] = 1 },
			["Blue"] = { ["A"] = 0.5, ["B"] = BRACKET_SIZE*3, ["C"] = 0.00022, ["D"] = -1 },
			["Green"] = { ["A"] = 1, ["B"] = BRACKET_SIZE*3, ["C"] = 0.00003, ["D"] = -1 },
			["Description"] = "Superior"
		},
		[BRACKET_SIZE*3] = {
			["Red"] = { ["A"] = 0.12, ["B"] = BRACKET_SIZE*2, ["C"] = 0.00012, ["D"] = -1 },
			["Blue"] = { ["A"] = 1, ["B"] = BRACKET_SIZE*2, ["C"] = 0.00050, ["D"] = -1 },
			["Green"] = { ["A"] = 0, ["B"] = BRACKET_SIZE*2, ["C"] = 0.001, ["D"] = 1 },
			["Description"] = "Uncommon"
		},
		[BRACKET_SIZE*2] = {
			["Red"] = { ["A"] = 1, ["B"] = BRACKET_SIZE, ["C"] = 0.00088, ["D"] = -1 },
			["Blue"] = { ["A"] = 1, ["B"] = 000, ["C"] = 0.00000, ["D"] = 0 },
			["Green"] = { ["A"] = 1, ["B"] = BRACKET_SIZE, ["C"] = 0.001, ["D"] = -1 },
			["Description"] = "Common"
		},
		[BRACKET_SIZE] = {
			["Red"] = { ["A"] = 0.55, ["B"] = 0, ["C"] = 0.00045, ["D"] = 1 },
			["Blue"] = { ["A"] = 0.55, ["B"] = 0, ["C"] = 0.00045, ["D"] = 1 },
			["Green"] = { ["A"] = 0.55, ["B"] = 0, ["C"] = 0.00045, ["D"] = 1 },
			["Description"] = "Trash"
		},
	}

	local function getPlayerGUID(arg)
		if (arg) then
			if (GUIDIsPlayer(arg)) then
				return arg
			elseif (UnitIsPlayer(arg)) then
				return UnitGUID(arg)
			end
		end
		return nil
	end

	local function GetQuality(ItemScore)
		ItemScore = tonumber(ItemScore)
		if (not ItemScore) then
			return 0, 0, 0, "Trash"
		end

		if (ItemScore > MAX_SCORE) then
			ItemScore = MAX_SCORE
		end
		local Red = 0.1
		local Blue = 0.1
		local Green = 0.1
		local GS_QualityDescription = "Legendary"
		for i = 0,6 do
			if ((ItemScore > i * BRACKET_SIZE) and (ItemScore <= ((i + 1) * BRACKET_SIZE))) then
				local Red = GS_Quality[( i + 1 ) * BRACKET_SIZE].Red["A"] + (((ItemScore - GS_Quality[( i + 1 ) * BRACKET_SIZE].Red["B"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Red["C"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Red["D"])
				local Blue = GS_Quality[( i + 1 ) * BRACKET_SIZE].Green["A"] + (((ItemScore - GS_Quality[( i + 1 ) * BRACKET_SIZE].Green["B"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Green["C"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Green["D"])
				local Green = GS_Quality[( i + 1 ) * BRACKET_SIZE].Blue["A"] + (((ItemScore - GS_Quality[( i + 1 ) * BRACKET_SIZE].Blue["B"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Blue["C"])*GS_Quality[( i + 1 ) * BRACKET_SIZE].Blue["D"])
				return Red, Green, Blue, GS_Quality[( i + 1 ) * BRACKET_SIZE].Description
			end
		end
		return 0.1, 0.1, 0.1, "Trash"
	end

	local function GetItemScore(ItemLink)
		if not (ItemLink) then
			return 0, 0, 0.1, 0.1, 0.1
		end
		local ItemName, ItemLink, ItemRarity, ItemLevel, ItemMinLevel, ItemType, ItemSubType, ItemStackCount, ItemEquipLoc, ItemTexture = C_Item.GetItemInfo(ItemLink)
		if (ItemLink and ItemRarity and ItemLevel and ItemEquipLoc and GS_ItemTypes[ItemEquipLoc]) then
			local Table
			local QualityScale = 1
			local GearScore = 0
			local Scale = 1.8618
			if (ItemRarity == 5) then
				QualityScale = 1.3
				ItemRarity = 4
			elseif (ItemRarity == 1) then
				QualityScale = 0.005
				ItemRarity = 2
			elseif (ItemRarity == 0) then
				QualityScale = 0.005
				ItemRarity = 2
			elseif (ItemRarity == 7) then
				ItemRarity = 3
				ItemLevel = 187.05
			end
			if (ItemLevel < 100 and ItemRarity == 4) then
				Table = GS_Formula["C"]
			elseif (ItemLevel < 168 and ItemRarity == 4) then
				Table = GS_Formula["B"]
			elseif (ItemLevel < 148 and ItemRarity == 3) then
				Table = GS_Formula["B"]
			elseif (ItemLevel < 138 and ItemRarity == 2) then
				Table = GS_Formula["B"]
			elseif (ItemLevel <= 120) then
				Table = GS_Formula["B"]
			else
				Table = GS_Formula["A"]
			end
			if ((ItemRarity >= 2) and (ItemRarity <= 4)) then
				local Red, Green, Blue = GetQuality((floor(((ItemLevel - Table[ItemRarity].A) / Table[ItemRarity].B) * 1 * Scale)) * 11.25)
				GearScore = floor(((ItemLevel - Table[ItemRarity].A) / Table[ItemRarity].B) * GS_ItemTypes[ItemEquipLoc].SlotMOD * Scale * QualityScale)
				if (ItemLevel == 187.05) then
					ItemLevel = 0
				end
				if (GearScore < 0) then
					GearScore = 0
					Red, Green, Blue = GetQuality(1)
				end
				return GearScore, ItemLevel, Red, Green, Blue, ItemEquipLoc
			end
		end
		return 0, 0, 0.1, 0.1, 0.1, 0
	end

	local function GetItemHunterScore(ItemLink)
		local GearScore, ItemLevel, Red, Green, Blue, ItemEquipLoc = TT_GS:GetItemScore(ItemLink)
		if ((ItemEquipLoc == "INVTYPE_2HWEAPON") or (ItemEquipLoc == "INVTYPE_WEAPONMAINHAND") or (ItemEquipLoc == "INVTYPE_WEAPONOFFHAND") or (ItemEquipLoc == "INVTYPE_WEAPON") or (ItemEquipLoc == "INVTYPE_HOLDABLE")) then
			GearScore = floor(GearScore * 0.3164)
		elseif ((ItemEquipLoc == "INVTYPE_RANGEDRIGHT") or (ItemEquipLoc == "INVTYPE_RANGED")) then
			GearScore = floor(GearScore * 5.3224)
		end
		return GearScore, ItemLevel, Red, Green, Blue, ItemEquipLoc
	end

	local function itemcacheCB(tbl, id)
		for i=1,#tbl.items do
			if (id == tbl.items[i]) then
				table.remove(tbl.items, i)
			end
		end
		if (#tbl.items == 0) then

		end
	end

	local function GetScore(unitorguid, useCallback)

		local guid = unitorguid

			local PlayerClass, PlayerEnglishClass = GetPlayerInfoByGUID(guid)
			local GearScore = 0
			local ItemCount = 0
			local LevelTotal = 0
			local TitanGrip = 1
			local IsReady = true

			local mainHandItem = items[16] and items[16].item
			local offHandItem = items[17] and items[17].item
			local mainHandLink
			local offHandLink

			local cb_table

			if (useCallback) then
				cb_table = {["guid"] = guid, ["items"] = {}}
			end

			if (mainHandItem) then
				if (mainHandItem:IsItemDataCached()) then
					mainHandLink = mainHandItem:GetItemLink()
				else
					IsReady = false
					local itemID = mainHandItem:GetItemID()
					if (itemID) then
						if (useCallback) then
							table.insert(cb_table.items, itemID)
							mainHandItem:ContinueOnItemLoad(function()
								itemcacheCB(cb_table, itemID)
							end)
						else
							C_Item.RequestLoadItemDataByID(itemID)
						end
					end
				end
			end
			if (offHandItem) then
				if (offHandItem:IsItemDataCached()) then
					offHandLink = offHandItem:GetItemLink()
				else
					IsReady = false
					local itemID = offHandItem:GetItemID()
					if (itemID) then
						if (useCallback) then
							table.insert(cb_table.items, itemID)
							offHandItem:ContinueOnItemLoad(function()
								itemcacheCB(cb_table, itemID)
							end)
						else
							C_Item.RequestLoadItemDataByID(itemID)
						end
					end
				end
			end

			if (mainHandLink and offHandLink) then
				local ItemName, ItemLink, ItemRarity, ItemLevel, ItemMinLevel, ItemType, ItemSubType, ItemStackCount, ItemEquipLoc, ItemTexture = C_Item.GetItemInfo(mainHandLink)
				if (ItemEquipLoc == "INVTYPE_2HWEAPON") then
					TitanGrip = 0.5
				end
			end

			if (offHandLink) then
				local ItemName, ItemLink, ItemRarity, ItemLevel, ItemMinLevel, ItemType, ItemSubType, ItemStackCount, ItemEquipLoc, ItemTexture = C_Item.GetItemInfo(offHandLink)
				if (ItemEquipLoc == "INVTYPE_2HWEAPON") then
					TitanGrip = 0.5
				end
				local TempScore, ItemLevel = GetItemScore(offHandLink)
				if (PlayerEnglishClass == "HUNTER") then
					TempScore = TempScore * 0.3164
				end
				GearScore = GearScore + TempScore * TitanGrip
				ItemCount = ItemCount + 1
				LevelTotal = LevelTotal + ItemLevel
			end

			for i = 1, 18 do
				if ( i ~= 4 ) and ( i ~= 17 ) then

					local item = items[i] and items[i].item
					if (item) then
						if (item:IsItemDataCached()) then
							local TempScore, ItemLevel = GetItemScore(item:GetItemLink())
							if (PlayerEnglishClass == "HUNTER") then
								if (i == 16) then
									TempScore = TempScore * 0.3164
								elseif (i == 18) then
									TempScore = TempScore * 5.3224
								end
							end
							if ( i == 16 ) then
								TempScore = TempScore * TitanGrip
							end
							GearScore = GearScore + TempScore
							ItemCount = ItemCount + 1
							LevelTotal = LevelTotal + ItemLevel
						else
							IsReady = false
							local itemID = item:GetItemID()
							if (itemID) then
								if (useCallback) then
									table.insert(cb_table.items, itemID)
									item:ContinueOnItemLoad(function()
										itemcacheCB(cb_table, itemID)
									end)
								else
									C_Item.RequestLoadItemDataByID(itemID)
								end
							end
						end
					end
				end
			end
			if (IsReady and GearScore > 0 and ItemCount > 0) then
				return floor(GearScore), floor(LevelTotal/ItemCount)
			end

		return 0,0
	end

	local gearScore = GetScore(unitGUID);
	local qualityColorR, qualityColorG, qualityColorB = GetQuality(gearScore);
	local qualityColor = CreateColor(qualityColorR, qualityColorG, qualityColorB, 1);

	return gearScore, qualityColor;
end
