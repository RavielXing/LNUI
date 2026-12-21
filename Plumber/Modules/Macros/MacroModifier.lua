local _, addon = ...
local L = addon.L;

local MacroModifier = {};
addon.MacroModifier = MacroModifier;

local format = string.format;
local IsModifierKeyDown = IsModifierKeyDown;
local GetWeaponEnchantInfo = C_Item.GetWeaponEnchantInfo;
local GetTemporaryEnchantmentInfo = C_PaperDollInfo.GetTemporaryEnchantmentInfo;
local FormatBuffDuration = addon.API.FormatBuffDuration;

local Items = {}

local MouseTextures = {
	ALT_LEFT = "|TInterface/AddOns/Plumber/Art/Tooltip/MouseIcon:16:33:0:0:256:256:0:66:0:32|t",
	ALT_RIGHT = "|TInterface/AddOns/Plumber/Art/Tooltip/MouseIcon:16:33:0:0:256:256:0:66:32:64|t",
};

local function GetTempEnchantDurationText(slotID)
	if GetTemporaryEnchantmentInfo then
		local enchantInfo = GetTemporaryEnchantmentInfo(slotID);
		if enchantInfo and enchantInfo.hasExpirationTime then
			return FormatBuffDuration(enchantInfo.remainingTimeMs, true);
		end
	end
end

local function GetWeaponTextFromEnchantInfo(enchantInfo)

	local text, durationText, chargeText;

	if enchantInfo.enchantIconID and enchantInfo.enchantIconID ~= 0 then
		text = format("|T%s:14:14:0:0:64:64:4:60:4:60|t", enchantInfo.enchantIconID); 
	end
	if enchantInfo.timeLeft and enchantInfo.timeLeft >= 0 then
		durationText = FormatBuffDuration(enchantInfo.timeLeft, true)
		if text then
			text = text .. " " .. durationText;
		else
			text = durationText;
		end
	end
	if enchantInfo.charges and enchantInfo.charges > 0 then
		chargeText = "|cff808080x|r|cffcccccc"..enchantInfo.charges.."|r"; 
		if text then
			text = text .. " " .. chargeText;
		else
			text = chargeText;
		end
	end
	return text;
end

local function GetWeaponEnchantDurationText(slotID, enchantType)
	if GetWeaponEnchantInfo then
		local weaponSlot = (slotID == 16 and 0) or (slotID == 17 and 1) or (slotID == 18 and 2);
		if weaponSlot then
			local enchants = GetWeaponEnchantInfo(weaponSlot);
			if enchants then

				if not enchantType then enchantType = 2; end

				for _, enchant in ipairs(enchants) do
					if enchant.hasEnchant and enchant.enchantType == enchantType then
						return GetWeaponTextFromEnchantInfo(enchant);
					end
				end
			end
		end
	end
end

local function GetWeaponPoisonDurationText(slotID)
	return GetWeaponEnchantDurationText(slotID, 3);
end

local function FormatMacroTextPattern_String(macroTextPattern, buttonIndex)
	if buttonIndex then
		return format(macroTextPattern, format("[mod,btn:%d]", buttonIndex));
	else
		return format(macroTextPattern, "[mod]");
	end
end

local function FormatMacroTextPattern(macroTextPattern, buttonIndex)
	local macroText = "";
	if type(macroTextPattern) == "table" then
		for _, pattern in ipairs(macroTextPattern) do
			macroText = macroText .. "\n" .. FormatMacroTextPattern_String(pattern, buttonIndex);
		end
	else
		macroText = "\n" .. FormatMacroTextPattern_String(macroTextPattern, buttonIndex);
	end
	return macroText;
end

function MacroModifier:GetItemMacroText(itemID)
	if Items[itemID] then
		local info = Items[itemID];
		local macroText = format("/use [nomod] \"item:%d\"", itemID);
		if info.rightClick then
			macroText = macroText .. FormatMacroTextPattern(info.leftClick.macroTextPattern, 1);
			macroText = macroText .. FormatMacroTextPattern(info.rightClick.macroTextPattern, 2);
		else

			macroText = macroText .. FormatMacroTextPattern(info.leftClick.macroTextPattern);
		end
		return macroText;
	else
		return format("/use \"item:%d\"", itemID);
	end
end

local function SetTooltip(tooltipFrame, actionInfo)
	if not actionInfo then return; end

	local r, g, b;
	if IsModifierKeyDown() then
		r, g, b = 0, 1, 0;
	else
		r, g, b = 0.1, 0.8, 0.1;
	end

	local leftText;
	if actionInfo.targetMainHand then
		leftText = MouseTextures.ALT_LEFT.." "..L["Apply To Main Hand"];
	elseif actionInfo.targetOffHand then
		leftText = MouseTextures.ALT_RIGHT.." "..L["Apply To Off Hand"];
	elseif actionInfo.tooltip then
		if type(actionInfo.tooltip) == "function" then
			leftText = actionInfo.tooltip();
		else
			leftText = actionInfo.tooltip;
		end
	end

	local rightText;
	if actionInfo.rightTextGetter then
		local slotID = (actionInfo.targetMainHand and 16) or (actionInfo.targetOffHand and 17);
		if slotID then
			rightText = actionInfo.rightTextGetter(slotID);
		end
	end

	if leftText then
		if rightText then
			tooltipFrame:AddDoubleLine(leftText, rightText, r, g, b, 1, 0.82, 0);
		else
			tooltipFrame:AddLine(leftText, r, g, b, false);
		end
	end
end

function MacroModifier:SetSpecialItemTooltip(tooltipFrame, itemID)
	if not (itemID and Items[itemID]) then return; end
	local info = Items[itemID];
	tooltipFrame:AddLine(" ");
	SetTooltip(tooltipFrame, info.leftClick);
	SetTooltip(tooltipFrame, info.rightClick);
	tooltipFrame:Show();
end

function MacroModifier:ShouldKeepFlyoutOpenAfterClicks(itemID)
	return itemID and Items[itemID] and Items[itemID].keepFlyoutOpen;
end

local function CreateAction_UseItemOnWeaponSlot(itemID, targetMainHand, isImbue)
	local slotID = (not targetMainHand) and 17 or 16;
	return {
		macroTextPattern = {
			"/use %s \"item:"..itemID.."\"",
			"/use %s "..slotID,
		},
		targetMainHand = targetMainHand,
		targetOffHand = not targetMainHand,
		rightTextGetter = isImbue and GetWeaponPoisonDurationText or GetWeaponEnchantDurationText,
	};
end

local function SetupWeaponEnhancementItem(itemID, isImbue, mainHandOnly)
	Items[itemID] = {
		leftClick = CreateAction_UseItemOnWeaponSlot(itemID, true, isImbue),
		rightClick = (not mainHandOnly and CreateAction_UseItemOnWeaponSlot(itemID, false, isImbue)) or nil,
		keepFlyoutOpen = true,
	};
end

if addon.IS_RETAIL then
	local StonesAndOils = {
		237367, 237369,
		237370, 237371,
		243733, 243734,
		243735, 243736,
		243737, 243738,
	};

	local HunterAmmos = {
		257749, 257750,
		257751, 257752,
	};

	for _, itemID in ipairs(StonesAndOils) do
		SetupWeaponEnhancementItem(itemID);
	end

	for _, itemID in ipairs(HunterAmmos) do
		SetupWeaponEnhancementItem(itemID, nil, true);
	end

elseif addon.IS_FOREVER then
	local RoguePoisons = {

		6947, 6949, 6950, 8926, 8927, 8928, 21927,

		3775, 3776,

		5237, 6951, 9186,

		2892, 2893, 8984, 8985, 20844, 22053, 22054,

		10918, 10920, 10921, 10922,
	};

	local Stones = {

		2862, 2863, 2871, 7964, 12404, 23122, 18262,

		3239, 3240, 3241, 7965, 12643,
	};

	for _, itemID in ipairs(RoguePoisons) do
		SetupWeaponEnhancementItem(itemID, true);
	end

	for _, itemID in ipairs(Stones) do
		SetupWeaponEnhancementItem(itemID);
	end
end