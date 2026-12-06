








PawnVersion = 2.1412





local PawnEpsilon = 0.0000000001
local PawnInfinity = 1.79769313E308


local PawnIsInitialized



local PawnIncompatibilitiesDetected =
{
	Count = 0,
	ShownWarning = false,
	AddOns = { }, 
}

local PawnIncompatibleAddons =
{
	["ClassCodex"] = "Class Codex",
	["CombatNumbersSeparator"] = "Combat Numbers Separator",
	["FreeUI"] = "FreeUI",
}


PawnPrivateTooltipName = "PawnPrivateTooltip1"






local PawnItemCache
local PawnItemCacheMaxSize = 300 
local PawnItemCacheCanAssumeComplete = PawnCore.IsForever or PawnCore.IsDraenorOrLater

local PawnScaleTotals = { }








PawnScaleBestGems = { }

PawnPlayerFullName = nil


local PawnEnchantedAnnotationFormat, PawnUnenchantedAnnotationFormat, PawnNoValueAnnotationFormat




PawnScaleProviders = { }
local PawnScaleProvidersInitialized



local PawnThirdPartyBags = { }
PawnIsAThirdPartyBagRegistered = false



local PawnThirdPartyTooltips = { }
PawnIsAThirdPartyTooltipRegistered = false


local PawnCurrentScaleVersion = 1

local PawnTooltipAnnotation = " " .. PawnDiamondTexture 

local PawnScaleColorDarkFactor = 0.75 

PawnButtonPositionHidden = 0
PawnButtonPositionLeft = 1
PawnButtonPositionRight = 2

PawnImportScaleResultSuccess = 1
PawnImportScaleResultAlreadyExists = 2
PawnImportScaleResultTagError = 3

PawnIgnoreStatValue = -1000000
PawnBigUpgradeThreshold = 100 


local PawnItemEquipLocToSlot1 =
{
	INVTYPE_HEAD = 1,
	INVTYPE_NECK = 2,
	INVTYPE_SHOULDER = 3,
	INVTYPE_BODY = 4,
	INVTYPE_CHEST = 5,
	INVTYPE_ROBE = 5,
	INVTYPE_WAIST = 6,
	INVTYPE_LEGS = 7,
	INVTYPE_FEET = 8,
	INVTYPE_WRIST = 9,
	INVTYPE_HAND = 10,
	INVTYPE_FINGER = 11,
	INVTYPE_TRINKET = 13,
	INVTYPE_CLOAK = 15,
	INVTYPE_WEAPON = 16,
	INVTYPE_SHIELD = 17,
	INVTYPE_2HWEAPON = 16,
	INVTYPE_WEAPONMAINHAND = 16,
	INVTYPE_RANGED = 16,
	INVTYPE_RANGEDRIGHT = 16,
	INVTYPE_WEAPONOFFHAND = 17,
	INVTYPE_HOLDABLE = 17,
	INVTYPE_TABARD = 19,
}

if PawnCore.RangedSlotExists then
	PawnItemEquipLocToSlot1.INVTYPE_RANGED = 18
	PawnItemEquipLocToSlot1.INVTYPE_RANGEDRIGHT = 18
	PawnItemEquipLocToSlot1.INVTYPE_RELIC = 18
	PawnItemEquipLocToSlot1.INVTYPE_THROWN = 18
end
local PawnItemEquipLocToSlot2 =
{
	INVTYPE_FINGER = 12,
	INVTYPE_TRINKET = 14,
	INVTYPE_WEAPON = 17,
}

local PawnReforgeableStats = { "CritRating", "DodgeRating", "ExpertiseRating", "HasteRating", "HitRating", "MasteryRating", "ParryRating", "Spirit" }
local PawnStatFriendlyNames = 
{
	["CritRating"] = ITEM_MOD_CRIT_RATING_SHORT,
	["DodgeRating"] = ITEM_MOD_DODGE_RATING_SHORT,
	["ExpertiseRating"] = ITEM_MOD_EXPERTISE_RATING_SHORT,
	["HasteRating"] = ITEM_MOD_HASTE_RATING_SHORT,
	["HitRating"] = ITEM_MOD_HIT_RATING_SHORT,
	["MasteryRating"] = ITEM_MOD_MASTERY_RATING_SHORT,
	["ParryRating"] = ITEM_MOD_PARRY_RATING_SHORT,
	["Spirit"] = ITEM_MOD_SPIRIT_SHORT,
}



local PercentageHackLocale = GetLocale()
local NeedsPercentageHack = PawnCore.IsForever and (PercentageHackLocale == "deDE" or PercentageHackLocale == "esES" or PercentageHackLocale == "ptBR")


local _






function PawnOnEvent(Event, arg1, arg2, ...)
	if Event == "UNIT_INVENTORY_CHANGED" and arg1 == "player" then
		PawnOnInventoryChanged()
	elseif Event == "ITEM_LOCKED" then
		PawnOnItemLocked(arg1, arg2)
		PawnOnInventoryChanged()
	elseif Event == "MERCHANT_UPDATE" then
		PawnOnItemLost(GetBuybackItemLink(GetNumBuybackItems()))
	elseif Event == "ADDON_LOADED" then
		PawnOnAddonLoaded(arg1)
	elseif Event == "PLAYER_SPECIALIZATION_CHANGED" and arg1 == "player" then
		PawnOnSpecChanged()
	elseif Event == "ARTIFACT_UPDATE" then
		PawnOnArtifactUpdated()
	elseif Event == "GROUP_ROSTER_UPDATE" then
		PawnShowPlayingWithVgerEasterEgg()
	elseif Event == "PLAYER_LOGIN" then
		PawnInitialize()
	elseif Event == "PLAYER_LOGOUT" then
		PawnOnLogout()
	end
end


local function PawnSetTooltipBorderColor(Tooltip, r, g, b, a)
	local Fallback = true
	if PawnIsAThirdPartyTooltipRegistered then
		for _, Overrides in pairs(PawnThirdPartyTooltips) do
			if Overrides.SetBackdropBorderColor then
				Overrides.SetBackdropBorderColor(Tooltip, r, g, b, a)
				Fallback = false
			end
		end
	end

	if Fallback then
		if a == nil then a = 1 end
		Tooltip.NineSlice:SetBorderColor(r, g, b, a)
	end
end


function PawnInitialize()
	
	if PawnIsInitialized then return end

	local _

	
	local CurrentLocale = GetLocale()
	local CurrentLocaleIsSupported
	local LanguageList = PawnLocalizedLanguages
	for _, SupportedLocale in pairs(LanguageList) do
		if CurrentLocale == SupportedLocale then
			CurrentLocaleIsSupported = true
			break
		end
	end
	if not CurrentLocaleIsSupported then
		
		local WrongLocaleMessage = "Sorry, this version of Pawn is for English, French, German, Italian, Korean, Portuguese, Russian, Spanish, Simplified Chinese, and Traditional Chinese only."
		PawnCore.Message(PawnCore.Color.Salmon .. WrongLocaleMessage)
		SetBasicMessageDialogText(WrongLocaleMessage)
	end

	
	SLASH_PAWN1 = "/pawn"
	SlashCmdList["PAWN"] = PawnCommand

	
	
	PawnInitializeOptions()

	
	PawnUI_InventoryPawnButton_Move()

	

	
	hooksecurefunc("DeleteCursorItem",
		function()
			PawnOnItemLost(PawnLastCursorItemLink)
		end)
	hooksecurefunc("PickupMerchantItem",
		function(Index)
			if Index == 0 then PawnOnItemLost(PawnLastCursorItemLink) end
		end)

	
	
	if not (PawnCore.IsBattleOrLater or PawnCore.IsForever) then
		
		
		hooksecurefunc(GameTooltip, "SetAuctionItem", function(_, ...) PawnUpdateTooltip("GameTooltip", "SetAuctionItem", ...) end)
		hooksecurefunc(GameTooltip, "SetAuctionSellItem", function(_, ...) PawnUpdateTooltip("GameTooltip", "SetAuctionSellItem", ...) end)
	end
	if GameTooltip.SetItemKey then
		hooksecurefunc(GameTooltip, "SetItemKey", function(_, ItemID, ItemLevel, Suffix, ...) PawnUpdateTooltip("GameTooltip", "SetItemKey", ItemID, ItemLevel, Suffix, ...) end)
	end
	hooksecurefunc(GameTooltip, "SetBagItem", function() PawnUpdateTooltip("GameTooltip", "SetBagItem") end)
	hooksecurefunc(GameTooltip, "SetBuybackItem", function() PawnUpdateTooltip("GameTooltip", "SetBuybackItem") end)
	if GameTooltip.SetExistingSocketGem then
		
		hooksecurefunc(GameTooltip, "SetExistingSocketGem", function() PawnUpdateTooltip("GameTooltip", "SetExistingSocketGem") end)
	end
	if GameTooltip.SetGuildBankItem then
		
		hooksecurefunc(GameTooltip, "SetGuildBankItem", function() PawnUpdateTooltip("GameTooltip", "SetGuildBankItem") end)
	end
	if GameTooltip.SetHeirloomByItemID then
		
		hooksecurefunc(GameTooltip, "SetHeirloomByItemID", function() PawnUpdateTooltip("GameTooltip", "SetHeirloomByItemID") end)
	end
	hooksecurefunc(GameTooltip, "SetHyperlink", function(_, ...) PawnUpdateTooltip("GameTooltip", "SetHyperlink", ...) end)
	hooksecurefunc(GameTooltip, "SetInboxItem", function() PawnUpdateTooltip("GameTooltip", "SetInboxItem") end)
	hooksecurefunc(GameTooltip, "SetInventoryItem", function() PawnUpdateTooltip("GameTooltip", "SetInventoryItem") end)
	hooksecurefunc(GameTooltip, "SetItemByID", function() PawnUpdateTooltip("GameTooltip", "SetItemByID") end)
	hooksecurefunc(GameTooltip, "SetLootItem", function() PawnUpdateTooltip("GameTooltip", "SetLootItem") end)
	hooksecurefunc(GameTooltip, "SetLootRollItem", function() PawnUpdateTooltip("GameTooltip", "SetLootRollItem") end)
	hooksecurefunc(GameTooltip, "SetMerchantItem", function() PawnUpdateTooltip("GameTooltip", "SetMerchantItem") end)
	hooksecurefunc(GameTooltip, "SetQuestItem", function() PawnUpdateTooltip("GameTooltip", "SetQuestItem") end)
	hooksecurefunc(GameTooltip, "SetQuestLogItem", function() PawnUpdateTooltip("GameTooltip", "SetQuestLogItem") end)
	hooksecurefunc(GameTooltip, "SetSendMailItem", function() PawnUpdateTooltip("GameTooltip", "SetSendMailItem") end)
	if GameTooltip.SetSocketGem then
		
		hooksecurefunc(GameTooltip, "SetSocketGem", function() PawnUpdateTooltip("GameTooltip", "SetSocketGem") end)
	end
	hooksecurefunc(GameTooltip, "SetTradePlayerItem", function() PawnUpdateTooltip("GameTooltip", "SetTradePlayerItem") end)
	if GameTooltip.SetRecipeResultItem then
		hooksecurefunc(GameTooltip, "SetRecipeResultItem",
			function(_, RecipeId)
				local ItemLink = C_TradeSkillUI.GetRecipeItemLink(RecipeId)
				PawnUpdateTooltip("GameTooltip", "SetHyperlink", ItemLink)
			end)
	end
	if GameTooltip.SetTradeSkillItem then
		hooksecurefunc(GameTooltip, "SetTradeSkillItem", function() PawnUpdateTooltip("GameTooltip", "SetTradeSkillItem") end)
	end
	hooksecurefunc(GameTooltip, "SetTradeTargetItem", function() PawnUpdateTooltip("GameTooltip", "SetTradeTargetItem") end)
	if GameTooltip.SetVoidItem then
		hooksecurefunc(GameTooltip, "SetVoidItem", function() PawnUpdateTooltip("GameTooltip", "SetVoidItem") end)
		hooksecurefunc(GameTooltip, "SetVoidDepositItem", function() PawnUpdateTooltip("GameTooltip", "SetVoidDepositItem") end)
		hooksecurefunc(GameTooltip, "SetVoidWithdrawalItem", function() PawnUpdateTooltip("GameTooltip", "SetVoidWithdrawalItem") end)
	end
	hooksecurefunc(GameTooltip, "SetTrainerService",
		function(_, Index)
			local ItemLink = GetTrainerServiceItemLink(Index)
			if ItemLink then PawnUpdateTooltip("GameTooltip", "SetHyperlink", ItemLink) end
		end)
	if GameTooltip.SetWeeklyReward then
		hooksecurefunc(GameTooltip, "SetWeeklyReward", function() PawnUpdateTooltip("GameTooltip", "SetWeeklyReward") end)
	end
	if GameTooltip.SetItemInteractionItem then
		hooksecurefunc(GameTooltip, "SetItemInteractionItem", function() PawnUpdateTooltip("GameTooltip", "SetItemInteractionItem") end)
	end
	hooksecurefunc(GameTooltip, "Hide",
		function()
			PawnLastHoveredItem = nil
			
			
			if PawnCommon.ColorTooltipBorder then PawnSetTooltipBorderColor(GameTooltip, 1, 1, 1) end
		end)

	

	hooksecurefunc("EmbeddedItemTooltip_SetItemByQuestReward",
		function(self, QuestLogIndex, QuestID, ...)
			if PawnCommon.ShowQuestUpgradeAdvisor and ShowWorldQuestUpgrades then
				local ItemName, ItemTexture = GetQuestLogRewardInfo(QuestLogIndex, QuestID)
				if ItemName and ItemTexture then
					PawnUpdateTooltip(self.Tooltip:GetName(), "SetQuestLogItem", "reward", QuestLogIndex, QuestID, ...)
					self.Tooltip:Show() 
				end
			else
				
				local _, ItemLink = self.Tooltip:GetItem()
				PawnLastHoveredItem = ItemLink
			end
		end)

	
	hooksecurefunc(ItemRefTooltip, "SetHyperlink",
		function(_, ItemLink, ...)
			
			PawnAttachIconToTooltip(ItemRefTooltip, false, ItemLink)
			if PawnGetHyperlinkType(ItemLink) ~= "item" then return end
			PawnUpdateTooltip("ItemRefTooltip", "SetHyperlink", ItemLink, ...)
		end)
	ItemRefTooltip:HookScript("OnEnter", function() local _; _, PawnLastHoveredItem = ItemRefTooltip:GetItem() end)
	ItemRefTooltip:HookScript("OnLeave", function() PawnLastHoveredItem = nil end)
	ItemRefTooltip:HookScript("OnMouseUp",
		function(_, button)
			if button == "RightButton" then
				local _, ItemLink = ItemRefTooltip:GetItem()
				if ItemLink then PawnUI_SetCompareItemAndShow(2, ItemLink) end
			elseif button == "LeftButton" and IsAltKeyDown() then
				local _, ItemLink = ItemRefTooltip:GetItem()
				if ItemLink then PawnUIGetAllTextForItem(ItemLink) end
			end
		end)

	
	local LootRollClickHandler =
		function(object, button)
			if button == "RightButton" then
				local ItemLink = GetLootRollItemLink(object:GetParent().rollID)
				PawnUI_SetCompareItemAndShow(2, ItemLink)
			end
		end
	GroupLootFrame1.IconFrame:HookScript("OnMouseUp", LootRollClickHandler)
	GroupLootFrame2.IconFrame:HookScript("OnMouseUp", LootRollClickHandler)
	GroupLootFrame3.IconFrame:HookScript("OnMouseUp", LootRollClickHandler)
	GroupLootFrame4.IconFrame:HookScript("OnMouseUp", LootRollClickHandler)
	GroupLootFrame1:HookScript("OnShow", PawnUI_GroupLootFrame_OnShow)
	GroupLootFrame2:HookScript("OnShow", PawnUI_GroupLootFrame_OnShow)
	GroupLootFrame3:HookScript("OnShow", PawnUI_GroupLootFrame_OnShow)
	GroupLootFrame4:HookScript("OnShow", PawnUI_GroupLootFrame_OnShow)

	
	
	
	if LootHistoryFrame then
		hooksecurefunc("LootHistoryFrame_UpdateItemFrame", PawnUI_LootHistoryFrame_UpdateItemFrame)
	end

	
	hooksecurefunc("LootWonAlertFrame_SetUp", PawnUI_LootWonAlertFrame_SetUp)

	
	if ShoppingTooltip1.SetCompareItem then
		hooksecurefunc(ShoppingTooltip1, "SetCompareItem",
			function()
				local _, ItemLink1 = ShoppingTooltip1:GetItem()
				PawnUpdateTooltip("ShoppingTooltip1", "SetCompareItem", ItemLink1)
				PawnAttachIconToTooltip(ShoppingTooltip1, true)
				local _, ItemLink2 = ShoppingTooltip2:GetItem()
				if ItemLink2 and ShoppingTooltip2:IsShown() then
					PawnUpdateTooltip("ShoppingTooltip2", "SetHyperlink", ItemLink2)
					PawnAttachIconToTooltip(ShoppingTooltip2, true)
				end
			end)
		hooksecurefunc(ItemRefShoppingTooltip1, "SetCompareItem",
			function()
				local _, ItemLink1 = ItemRefShoppingTooltip1:GetItem()
				PawnUpdateTooltip("ItemRefShoppingTooltip1", "SetCompareItem", ItemLink1)
				PawnAttachIconToTooltip(ItemRefShoppingTooltip1, true)
				local _, ItemLink2 = ItemRefShoppingTooltip2:GetItem()
				if ItemLink2 and ItemRefShoppingTooltip2:IsShown() then
					PawnUpdateTooltip("ItemRefShoppingTooltip2", "SetHyperlink", ItemLink2)
					PawnAttachIconToTooltip(ItemRefShoppingTooltip2, true)
				end
			end)
	end

	
	if ShoppingTooltip1.ProcessInfo then
		hooksecurefunc(ShoppingTooltip1, "ProcessInfo", function()
			local _, ItemLink = TooltipUtil.GetDisplayedItem(ShoppingTooltip1)
			if ItemLink then PawnUpdateTooltip("ShoppingTooltip1", "SetHyperlink", ItemLink) end
		end)
		hooksecurefunc(ShoppingTooltip2, "ProcessInfo", function()
			local _, ItemLink = TooltipUtil.GetDisplayedItem(ShoppingTooltip2)
			if ItemLink then PawnUpdateTooltip("ShoppingTooltip2", "SetHyperlink", ItemLink) end
		end)
	end

	
	if MultiTips then
		PawnCore.HookInsecureFunction(ItemRefTooltip2, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ItemRefTooltip2", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ItemRefTooltip2, false, ItemLink) end)
		PawnCore.HookInsecureFunction(ItemRefTooltip3, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ItemRefTooltip3", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ItemRefTooltip3, false, ItemLink) end)
		PawnCore.HookInsecureFunction(ItemRefTooltip4, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ItemRefTooltip4", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ItemRefTooltip4, false, ItemLink) end)
		PawnCore.HookInsecureFunction(ItemRefTooltip5, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ItemRefTooltip5", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ItemRefTooltip5, false, ItemLink) end)
	end

	
	if ComparisonTooltip1 then
		if ComparisonTooltip1.SetHyperlinkCompareItem then PawnCore.HookInsecureFunction(ComparisonTooltip1, "SetHyperlinkCompareItem", function(_, ItemLink) PawnUpdateTooltip("ComparisonTooltip1", "SetHyperlinkCompareItem", ItemLink) PawnAttachIconToTooltip(ComparisonTooltip1, true) end) end
		if ComparisonTooltip1.SetInventoryItem then PawnCore.HookInsecureFunction(ComparisonTooltip1, "SetInventoryItem", function() PawnUpdateTooltip("ComparisonTooltip1", "SetInventoryItem") PawnAttachIconToTooltip(ComparisonTooltip1, true) end) end 
		if ComparisonTooltip1.SetHyperlink then PawnCore.HookInsecureFunction(ComparisonTooltip1, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ComparisonTooltip1", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ComparisonTooltip1, true) end) end 
	end
	if ComparisonTooltip2 then
		if ComparisonTooltip2.SetHyperlinkCompareItem then PawnCore.HookInsecureFunction(ComparisonTooltip2, "SetHyperlinkCompareItem", function(_, ItemLink) PawnUpdateTooltip("ComparisonTooltip2", "SetHyperlinkCompareItem", ItemLink) PawnAttachIconToTooltip(ComparisonTooltip2, true) end) end
		if ComparisonTooltip2.SetInventoryItem then PawnCore.HookInsecureFunction(ComparisonTooltip2, "SetInventoryItem", function() PawnUpdateTooltip("ComparisonTooltip2", "SetInventoryItem") PawnAttachIconToTooltip(ComparisonTooltip2, true) end) end 
		if ComparisonTooltip2.SetHyperlink then PawnCore.HookInsecureFunction(ComparisonTooltip2, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("ComparisonTooltip2", "SetHyperlink", ItemLink) PawnAttachIconToTooltip(ComparisonTooltip2, true) end) end 
	end

	
	if Outfitter and Outfitter._ExtendedCompareTooltip then
		PawnCore.HookInsecureFunction(Outfitter._ExtendedCompareTooltip, "AddShoppingLink", function(self, _, _, pLink, ...) PawnUpdateTooltip("OutfitterCompareTooltip" .. self.NumTooltipsShown, "SetHyperlink", pLink) end)
	end

	
	if AtlasLootTooltip then
		PawnCore.HookInsecureFunction(AtlasLootTooltip, "SetHyperlink", function(_, ...) PawnUpdateTooltip("AtlasLootTooltip", "SetHyperlink", ...) end)
		PawnCore.HookInsecureFunction(AtlasLootTooltip, "SetItemByID", function() PawnUpdateTooltip("AtlasLootTooltip", "SetItemByID") end)
	end

	
	if LinkWrangler and LinkWrangler.RegisterCallback then
		LinkWrangler.RegisterCallback("Pawn", PawnLinkWranglerOnTooltip, "refresh")
		LinkWrangler.RegisterCallback("Pawn", PawnLinkWranglerOnTooltip, "refreshcomp")
	end

	
	if ArkInventoryRules then
		local arkInventoryModule = ArkInventoryRules:NewModule("Pawn")
		ArkInventoryRules.Register(arkInventoryModule, "PAWNUPGRADE", ArkInventoryRulePawnUpgrade)
		ArkInventoryRules.Register(arkInventoryModule, "PAWNNOTUPGRADE", ArkInventoryRulePawnNotUpgrade)
	end

	
	if AceConfigDialogTooltip then
		PawnCore.HookInsecureFunction(AceConfigDialogTooltip, "SetHyperlink", function(_, ItemLink) PawnUpdateTooltip("AceConfigDialogTooltip", "SetHyperlink", ItemLink) end)
	end

	
	if PawnBags then
		PawnBags:Initialize()
	end

	
	if C_TradeSkillUI and C_TradeSkillUI.SetTooltipRecipeResultItem then
		hooksecurefunc(C_TradeSkillUI, "SetTooltipRecipeResultItem", function() PawnUpdateTooltip("GameTooltip", "C_TradeSkillUI.SetTooltipRecipeResultItem") end)
	end

	
	PawnIsInitialized = true

	
	if C_AddOns.IsAddOnLoaded("Blizzard_ArtifactUI") then PawnOnAddonLoaded("Blizzard_ArtifactUI") end
	if C_AddOns.IsAddOnLoaded("Blizzard_EncounterJournal") then PawnOnAddonLoaded("Blizzard_EncounterJournal") end
	if C_AddOns.IsAddOnLoaded("Blizzard_InspectUI") then PawnOnAddonLoaded("Blizzard_InspectUI") end
	if C_AddOns.IsAddOnLoaded("Blizzard_ItemSocketingUI") then PawnOnAddonLoaded("Blizzard_ItemSocketingUI") end
	if C_AddOns.IsAddOnLoaded("Blizzard_ReforgingUI") then PawnOnAddonLoaded("Blizzard_ReforgingUI") end
	
	for IncompatibleAddonName, _ in pairs(PawnIncompatibleAddons) do
		if C_AddOns.IsAddOnLoaded(IncompatibleAddonName) then PawnOnAddonLoaded(IncompatibleAddonName) end
	end

	
	PawnInitializePlugins()

	
	for ScaleName, _ in pairs(PawnCommon.Scales) do
		PawnCorrectScaleErrors(ScaleName)
	end

	
	if not (GetLocale() == "frFR" and not PawnCore.IsDraenorOrLater) then
		
		if (LARGE_NUMBER_SEPERATOR and PawnLocal.ThousandsSeparator ~= LARGE_NUMBER_SEPERATOR) or
		(DECIMAL_SEPERATOR and PawnLocal.DecimalSeparator ~= DECIMAL_SEPERATOR) then
			PawnCore.Fail("Pawn may provide incorrect advice due to a potential addon conflict: Pawn is not compatible with Combat Numbers Separator, Titan Panel Artifact Power, or other addons that change the way that numbers appear. Or, if you're seeing this right after a patch, please let Vger know you're seeing it on WoW " .. GetLocale() .. " " .. GetBuildInfo() .. ".")
		end
	end

	
	PawnOnSpecChanged()

	
	
	for ScaleName, _ in pairs(PawnCommon.Scales) do
		PawnRecalculateScaleTotal(ScaleName)
	end

end

function PawnOnLogout()
	
	PawnUnitializePlugins()
	
	if (not PawnCommon.ShowUpgradesOnTooltips) and (not PawnCommon.ShowLootUpgradeAdvisor) and (not PawnCommon.ShowQuestUpgradeAdvisor) then
		
		PawnInvalidateBestItems()
	else
		for _, Scale in pairs(PawnCommon.Scales) do
			local CharacterOptions = Scale.PerCharacterOptions[PawnPlayerFullName]
			if CharacterOptions and not CharacterOptions.Visible then
				
				
				
				Scale.PerCharacterOptions[PawnPlayerFullName] = nil
			end
		end
	end
end

function PawnOnAddonLoaded(AddonName)
	
	if not PawnIsInitialized then return end

	if AddonName == "Blizzard_InspectUI" then
		
		PawnUI_InspectPawnButton_Attach()
	elseif AddonName == "Blizzard_ItemSocketingUI" then
		
		PawnUI_SocketingPawnButton_Attach()
	elseif AddonName == "Blizzard_ReforgingUI" then
		
		PawnUI_ReforgingAdvisor_Initialize()
	elseif AddonName == "Blizzard_ArtifactUI" then
		
		PawnUI_HookArtifactUI()
	elseif AddonName == "Blizzard_EncounterJournal" then
		
		PawnUI_HookEncounterJournal()
	elseif PawnIncompatibleAddons[AddonName] then
		
		if AddonName == "ClassCodex" then
			if PawnCore.IsForever then
				
				return
			elseif ClassCodexDB and ClassCodexDB.showTooltipBadges == false then
				
				return
			end
			tinsert(PawnIncompatibilitiesDetected.AddOns, { Name = PawnIncompatibleAddons[AddonName], Fix = "To fix it, go to Class Codex's options, in the Tooltips section, and uncheck Stat Priority Ranks. Then /reload." } )
		else
			tinsert(PawnIncompatibilitiesDetected.AddOns, { Name = PawnIncompatibleAddons[AddonName] } )
		end
		PawnIncompatibilitiesDetected.Count = PawnIncompatibilitiesDetected.Count + 1
		if not PawnIncompatibilitiesDetected.ShownWarning and PawnCommon.ShowCompatErrors then
			C_Timer.After(2, function() PawnUIFrame:Show() end)
			PawnIncompatibilitiesDetected.ShownWarning = true
		end
	end
end


function PawnResetOptions()
	PawnCommon = nil
	PawnOptions = nil
	PawnInitializeOptions()
end



function PawnInitializeOptions()
	local _

	
	if not PawnCommon then PawnCommon = {} end
	if not PawnOptions then PawnOptions = {} end

	
	local FirstName, LastNameOrRealm = UnitName("player")
	if LastNameOrRealm then
		
		PawnPlayerFullName = FirstName .. " " .. LastNameOrRealm
	else
		
		PawnPlayerFullName = FirstName .. "-" .. GetRealmName()
	end
	
	
	PawnOptions.LastPlayerFullName = PawnPlayerFullName

	
	
	
	
	
	PawnMigrateSetting("Debug", false)
	PawnMigrateSetting("Digits", 1)
	PawnMigrateSetting("ShowItemID", false)
	PawnMigrateSetting("AlignNumbersRight", false)
	PawnMigrateSetting("ButtonPosition", PawnButtonPositionLeft)--lnui
	PawnMigrateSetting("ShowTooltipIcons", true)

	
	if PawnCommon.ShowUpgradesOnTooltips == nil then PawnCommon.ShowUpgradesOnTooltips = true end
	if PawnCommon.ShowValuesForUpgradesOnly == nil then PawnCommon.ShowValuesForUpgradesOnly = true end
	if PawnCommon.ColorTooltipBorder == nil then PawnCommon.ColorTooltipBorder = true end
	if PawnCommon.ShowUpgradeAdvisors ~= nil then
		
		if PawnCommon.ShowLootUpgradeAdvisor == nil then PawnCommon.ShowLootUpgradeAdvisor = PawnCommon.ShowUpgradeAdvisors end
		if PawnCommon.ShowQuestUpgradeAdvisor == nil then PawnCommon.ShowQuestUpgradeAdvisor = PawnCommon.ShowUpgradeAdvisors end
		PawnCommon.ShowUpgradeAdvisors = nil
	else
		
		if PawnCommon.ShowLootUpgradeAdvisor == nil then PawnCommon.ShowLootUpgradeAdvisor = true end
		if PawnCommon.ShowQuestUpgradeAdvisor == nil then PawnCommon.ShowQuestUpgradeAdvisor = true end
	end
	if PawnCommon.ShowSocketingAdvisor == nil then PawnCommon.ShowSocketingAdvisor = true end

	
	if not PawnCommon.Scales then PawnCommon.Scales = {} end
	if PawnOptions.Scales then
		
		for ScaleName, Scale in pairs(PawnOptions.Scales) do
			if PawnCommon.Scales[ScaleName] then
				
				
				
				
				
				ScaleName = ScaleName .. " (" .. UnitName("player") .. ")"
				local ScaleNameBase = ScaleName .. " ("
				local i = 0
				while PawnCommon.Scales[ScaleName] do
					i = i + 1
					ScaleName = ScaleNameBase .. i .. ")"
				end
			end

			
			PawnCommon.Scales[ScaleName] = Scale
			Scale.PerCharacterOptions = { }
			Scale.PerCharacterOptions[PawnPlayerFullName] = { }
			if not Scale.Hidden then
				Scale.PerCharacterOptions[PawnPlayerFullName].Visible = true
			end
			Scale.NormalizationFactor = PawnOptions.NormalizationFactor
			Scale.Hidden = nil
		end
	end
	
	PawnOptions.Scales = nil

	
	PawnOptions.ShowItemLevel = nil
	PawnOptions.ShownGettingStarted = nil
	PawnOptions.NormalizationFactor = nil
	PawnCommon.ShowUnenchanted = nil
	PawnCommon.ShowAsterisks = nil
	PawnCommon.ShowBoth1HAnd2HUpgrades = nil
	PawnCommon.ShowSpace = nil

	
	local ScalesToDelete = { }
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if Scale.Provider == "PawnPlaceholder" or Scale.Provider == "Starter" or Scale.Provider == "Wowhead" then tinsert(ScalesToDelete, ScaleName) end
	end
	for _, ScaleName in pairs(ScalesToDelete) do
		PawnCommon.Scales[ScaleName] = nil
		PawnRecalculateScaleTotal(ScaleName) 
	end

	
	if not PawnCommon.LastVersion then PawnCommon.LastVersion = 0 end
	if not PawnOptions.LastVersion then PawnOptions.LastVersion = 0 end
	if PawnCommon.LastVersion < 1.9 then
		
		PawnCommon.IgnoreGemsWhileLeveling = true
	end
	if PawnCommon.LastVersion < 2.0000 then
		
		PawnCommon.ShowSpecIcons = true
	end
	if PawnOptions.LastVersion < 2.0219 then
		
		PawnOptions.Artifacts = nil
	end
	if PawnOptions.LastVersion < 2.0227 then
		
		PawnCommon.ShowRelicUpgrades = false
	end
	if PawnCommon.LastVersion < 2.0232 then
		
		PawnCommon.DebugCache = nil
	end
	if PawnCommon.LastVersion < 2.0244 then
		
		if PawnCore.IsLegionOrLater then
			PawnCommon.ShowItemLevelUpgrades = true
		else
			PawnCommon.ShowItemLevelUpgrades = false
		end
	end
	if PawnCommon.LastVersion < 2.0403 then
		
		
		PawnInvalidateBestItems()
	end
	if PawnOptions.LastVersion < 2.0400 then
		
		
		PawnClearBestItemLevelData()
	end
	if PawnCommon.LastVersion < 2.0402 and PawnCore.DeathKnightsExist then
		
		
		local FrostDK = PawnCommon.Scales["\"MrRobot\":DEATHKNIGHT2"]
		if FrostDK then FrostDK.DoNotShow2HUpgrades = false end
	end
	if PawnCommon.LastVersion < 2.0902 and PawnCore.ReforgingExists then
		
		PawnCommon.ShowReforgingAdvisor = true
	end
	if PawnCommon.LastVersion < 2.1300 then
		
		if PawnCore.SpecsExist then
			PawnCommon.ShowBagUpgradeAdvisor = true
		end
	end
	if PawnCommon.LastVersion < 2.1405 then
		
		PawnCommon.ShowCompatErrors = true
	end
	if (PawnCore.IsDraenorOrLater and PawnCommon.LastVersion < PawnMrRobotLastUpdatedVersion) or
		((PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists) and PawnCommon.LastVersion < PawnClassicLastUpdatedVersion) then
		
		PawnInvalidateBestItems()
	end
	PawnCommon.LastVersion = PawnVersion
	PawnOptions.LastVersion = PawnVersion

	
	if PawnCore.SpecsExist then
		
		if not PawnOptions.AutoSelectScalesEnabledOnce then
			PawnOptions.AutoSelectScales = true
			PawnOptions.AutoSelectScalesEnabledOnce = true
			PawnOnSpecChanged()
		end
	else
		PawnOptions.AutoSelectScales = false
	end

	
	PawnRecreateAnnotationFormats()

end



function PawnMigrateSetting(SettingName, Default)
	if PawnCommon[SettingName] ~= nil then
		PawnOptions[SettingName] = nil
		return
	end
	if PawnOptions[SettingName] ~= nil then
		PawnCommon[SettingName] = PawnOptions[SettingName]
		PawnOptions[SettingName] = nil
		return
	end
	PawnCommon[SettingName] = Default
end


function PawnSetDefaultKeybindings()
	
	
	if not PawnCommon then PawnCore.Fail("Can't set keybindings until Pawn starts to initialize.") return end

	
	if not PawnCore.IsForever and not PawnCore.IsDraenorOrLater then return end

	if PawnOptions.LastKeybindingsSet == nil then PawnOptions.LastKeybindingsSet = 0 end
	local BindingsWereSet = false

	
	if PawnOptions.LastKeybindingsSet < 1 then
		BindingsWereSet = PawnSetKeybindingIfAvailable(PAWN_TOGGLE_UI_DEFAULT_KEY, "PAWN_TOGGLE_UI") or BindingsWereSet
		BindingsWereSet = PawnSetKeybindingIfAvailable(PAWN_COMPARE_LEFT_DEFAULT_KEY, "PAWN_COMPARE_LEFT") or BindingsWereSet
		BindingsWereSet = PawnSetKeybindingIfAvailable(PAWN_COMPARE_RIGHT_DEFAULT_KEY, "PAWN_COMPARE_RIGHT") or BindingsWereSet
	end

	
	if BindingsWereSet then
		local CurrentBindingSet = GetCurrentBindingSet()
		if CurrentBindingSet == 1 or CurrentBindingSet == 2 then
			SaveBindings(CurrentBindingSet)
			
			
			PawnOptions.LastKeybindingsSet = 1
		elseif CurrentBindingSet ~= 0 then
			
			-- VgerCore.Fail("GetCurrentBindingSet() returned unexpected value: " .. tostring(CurrentBindingSet))--lnui
		end
	end
end


function PawnSetKeybindingIfAvailable(Key, Binding)
	
	local ExistingBinding = GetBindingAction(Key, true) 
	if not ExistingBinding or ExistingBinding == "" then
		
		SetBinding(Key, Binding)
		return true
	else
		
		return false
	end
end


function PawnGetEmptyScale()
	return
	{
		["PerCharacterOptions"] = { },
		["Values"] = { },
	}
end


function PawnGetDefaultScale(ClassID, SpecID, NoStats)
	local _
	if ClassID == nil then
		_, _, ClassID = UnitClass("player")
	end
	if not PawnCore.SpecsExist then
		SpecID = nil
	elseif SpecID == nil then
		SpecID = GetSpecialization()
	end
	local Template = PawnFindScaleTemplate(ClassID, SpecID)
	local ScaleValues = PawnGetStatValuesForTemplate(Template, NoStats)
	return
	{
		["ClassID"] = ClassID,
		["SpecID"] = SpecID,
		["PerCharacterOptions"] = { },
		["Values"] = ScaleValues,
	}
end


function PawnLinkWranglerOnTooltip(Tooltip, ItemLink)
	if not PawnIsInitialized then return end
	if not Tooltip then return end
	PawnUpdateTooltip(Tooltip:GetName(), "SetHyperlink", ItemLink)
	PawnAttachIconToTooltip(Tooltip, false, ItemLink)
end


function GetPawnStatusForArkInventoryRule(...)
	if not PawnIsInitialized then PawnCore.Fail("Can't check to see if items are upgrades until Pawn is initialized") return end

	local Info = ArkInventoryRules.Object.info
	if not Info or ArkInventoryRules.Object.class ~= "item" then return false end

	
	local ItemLink = Info.h
	return PawnIsItemDefinitivelyAnUpgrade(ItemLink, true)
end

function ArkInventoryRulePawnUpgrade(...)
	
	
	return GetPawnStatusForArkInventoryRule(...) == true
end

function ArkInventoryRulePawnNotUpgrade(...)
	
	
	return GetPawnStatusForArkInventoryRule(...) == false
end








function PawnIsItemDefinitivelyAnUpgrade(ItemLink, CheckLevel)
	

	if not PawnIsInitialized then PawnCore.Fail("Can't check to see if items are upgrades until Pawn is initialized") return nil end

	local _, _, _, _, MinLevel = C_Item.GetItemInfo(ItemLink)

	
	if MinLevel == nil then return nil end

	
	
	if CheckLevel and UnitLevel("player") < MinLevel then return nil end

	if PawnCanItemHaveStats(ItemLink) then
		local Item = PawnGetItemData(ItemLink)
		
		if Item == nil or Item.Link == nil then return nil end
		local UpgradeInfo, ItemLevelIncrease = PawnIsItemAnUpgrade(Item)
		
		return UpgradeInfo ~= nil or (PawnCommon.ShowItemLevelUpgrades and ItemLevelIncrease ~= nil)
	elseif PawnCommon.ShowRelicUpgrades and PawnCanItemBeArtifactUpgrade(ItemLink) then
		
		return PawnGetRelicUpgradeInfo(ItemLink) ~= nil
	else
		
		return nil
	end
end


function PawnDebugMessage(Message)
	if PawnCommon.Debug then
		PawnCore.Message(Message)
	end
end


function PawnCommand(Command)
	if Command == "" then
		PawnUIShow()
	elseif Command == "debug on" then
		PawnCommon.Debug = true
		PawnResetTooltips()
		if PawnUIFrame_DebugCheck then PawnUIFrame_DebugCheck:SetChecked(PawnCommon.Debug) end
	elseif Command == "debug off" then
		PawnCommon.Debug = false
		PawnResetTooltips()
		if PawnUIFrame_DebugCheck then PawnUIFrame_DebugCheck:SetChecked(PawnCommon.Debug) end
	elseif Command == "backup" then
		PawnUIExportAllScales()
	elseif strsub(Command, 1, 7) == "tooltip" then
		local ItemLink = strsub(Command, 9)
		local ItemID = tonumber(ItemLink)
		ItemRefTooltip:SetOwner(UIParent, "ANCHOR_PRESERVE")
		if ItemID then
			ItemRefTooltip:SetHyperlink("item:" .. ItemID)
		else
			if strsub(ItemLink, 1, 5) ~= "item:" then ItemLink = "item:" .. ItemLink end
			ItemRefTooltip:SetHyperlink(ItemLink)
		end
		ItemRefTooltip:Show()
	elseif strsub(Command, 1, 7) == "compare" then
		local ItemLink1, ItemLink2
		if strsub(Command, 9, 13) == "left " then
			local SplitIndex = strfind(Command, " right ", 13, true)
			if SplitIndex and SplitIndex + 7 < strlen(Command) then
				
				ItemLink1 = strsub(Command, 14, SplitIndex - 1)
				ItemLink2 = strsub(Command, SplitIndex + 7)
			else
				
				ItemLink1 = strsub(Command, 14)
			end
		elseif strsub(Command, 9, 14) == "right " then
			
			ItemLink2 = strsub(Command, 15)
		elseif strsub(Command, 9, 13) == "both " then
			
			ItemLink1 = strsub(Command, 14)
			ItemLink2 = ItemLink1
		else
			
			ItemLink2 = strsub(Command, 9)
		end
		if ItemLink1 and strlen(ItemLink1) == 0 then ItemLink1 = nil end
		if ItemLink2 and strlen(ItemLink2) == 0 then ItemLink2 = nil end
		if ItemLink1 or ItemLink2 then
			if ItemLink2 then
				local IsReady2 = (C_Item.GetItemInfo(ItemLink2) ~= nil)
				if IsReady2 then
					PawnUI_SetCompareItemAndShow(2, ItemLink2)
				else
					C_Timer.After(1, function() PawnUI_SetCompareItemAndShow(2, ItemLink2) end)
				end
			end
			if ItemLink1 then
				local IsReady1 = (C_Item.GetItemInfo(ItemLink1) ~= nil)
				if IsReady1 then
					PawnUI_SetCompareItemAndShow(1, ItemLink1)
				else
					C_Timer.After(1, function() PawnUI_SetCompareItemAndShow(1, ItemLink1) end)
				end
			end
		else
			PawnCore.Message("Usage: /pawn compare [ left ItemID | ItemLink [ right ]] ItemID | ItemLink")
			PawnCore.Message("  /pawn compare 16795")
			PawnCore.Message("  /pawn compare left item:16795:0:0")
			VgerCore.Message("  /pawn compare left |Hitem:16795|h[Arcanist Crown]|h right 16914")--lnui
		end
	else
		PawnUsage()
	end
end


function PawnUsage()
	PawnCore.Message(" ")
	PawnCore.MultilineMessage(PawnLocal.Usage)
	PawnCore.Message(" ")
end


function PawnGetEmptyCachedItem(NewItemLink, NewItemName, NewNumLines)
	
	return { Name = NewItemName, NumLines = NewNumLines, UnknownLines = {}, Link = NewItemLink }
end


function PawnGetCachedItem(ItemLink, ItemName, NumLines)
	
	if (not PawnItemCache) or (#PawnItemCache == 0) then return end
	
	if PawnCommon.Debug then return end

	
	for _, CachedItem in pairs(PawnItemCache) do
		if (not NumLines) or (NumLines == CachedItem.NumLines) then
			if ItemLink and CachedItem.Link then
				if ItemLink == CachedItem.Link then
					if PawnCommon.DebugCache then
						PawnCore.Message(PawnCore.Color.Green .. "    Found item in cache!")
					end
					return CachedItem
				end
			end
		end
	end
	if PawnCommon.DebugCache then
		PawnCore.Message(PawnCore.Color.Salmon .. "    Item " .. tostring(ItemName) .." was not in the cache.")
	end
end


function PawnUncacheItem(CachedItem)
	
	if PawnCommon.Debug or CachedItem == nil or PawnItemCache == nil then return end

	local Index = PawnCore.IndexOf(PawnItemCache, CachedItem)
	if Index then
		tremove(PawnItemCache, Index)
		if PawnCommon.DebugCache then
			PawnCore.Message("Successfully removed " .. tostring(CachedItem.Link) .. " from the cache.")
		end
	else
		PawnCore.Fail("Failed to uncache " .. tostring(CachedItem.Link) .. " because we didn't find it in the cache.")
	end
end


function PawnCacheItem(CachedItem)
	
	if PawnCommon.Debug then return end

	
	if PawnItemCacheMaxSize <= 0 then return end
	if not PawnItemCache then PawnItemCache = {} end
	tinsert(PawnItemCache, CachedItem)
	while #PawnItemCache > PawnItemCacheMaxSize do
		tremove(PawnItemCache, 1)
	end
end


function PawnClearCache()
	PawnItemCache = nil
	
	PawnClearCacheValuesOnly()
end


function PawnClearCacheValuesOnly()
	
	if PawnItemCache then
		for _, CachedItem in pairs(PawnItemCache) do
			CachedItem.Values = nil
		end
	end
	
	
	local GemCaches = { PawnGemQualityLevels, PawnMetaGemQualityLevels, PawnCogwheelQualityLevels, PawnCrystalOfFearQualityLevels }
	for _, GemCache in pairs(GemCaches) do
		for _, GemQualityData in pairs(GemCache) do
			for _, GemData in pairs(GemQualityData[2]) do
				GemData.Item = nil
			end
		end
	end
	
	if PawnUI_ClearCacheValues then PawnUI_ClearCacheValues() end
end



function PawnResetTooltips()
	
	PawnClearCacheValuesOnly()
	
	
	PawnResetTooltip("ItemRefTooltip")
	PawnResetTooltip("ItemRefTooltip2") 
	PawnResetTooltip("ItemRefTooltip3") 
	PawnResetTooltip("ItemRefTooltip4") 
	PawnResetTooltip("ItemRefTooltip5") 
	PawnResetTooltip("ComparisonTooltip1") 
	PawnResetTooltip("ComparisonTooltip2") 
	PawnResetTooltip("AtlasLootTooltip") 
	
	if LootHistoryFrame then LootHistoryFrame_FullUpdate(LootHistoryFrame) end
end


function PawnResetTooltip(TooltipName)
	local Tooltip = _G[TooltipName]
	if not Tooltip or not Tooltip.IsShown or not Tooltip:IsShown() or not Tooltip.GetItem then return end

	local ItemLink = PawnGetItemLinkFromTooltip(Tooltip)
	if not ItemLink then return end

	Tooltip:SetOwner(UIParent, "ANCHOR_PRESERVE")
	Tooltip:SetHyperlink(ItemLink)
	Tooltip:Show()
	return true
end



function PawnResetBags()
	if PawnBags then PawnBags:RefreshAll() end
	if PawnIsAThirdPartyBagRegistered then
		for _, Overrides in pairs(PawnThirdPartyBags) do
			if Overrides.RefreshAll then Overrides.RefreshAll() end
		end
	end
end


function PawnRecalculateScaleTotal(ScaleName)
	local _

	
	local ThisScale = PawnCommon.Scales[ScaleName]
	local ThisScaleValues
	if ThisScale then ThisScaleValues = ThisScale.Values end
	if not ThisScaleValues then
		
		PawnScaleTotals[ScaleName] = nil
		PawnScaleBestGems[ScaleName] = nil
		return
	end

	
	local Total = 0
	for StatName, Value in pairs(ThisScaleValues) do
		if Value and Value > 0 then
			if StatName ~= "PrismaticSocket" then
				Total = Total + Value
			else
				PawnCore.Fail("Socket values should always be zero, but " .. StatName .. " is " .. Value .. ".")
			end
		end
	end
	PawnScaleTotals[ScaleName] = Total

	
	if not PawnScaleBestGems[ScaleName] then
		PawnScaleBestGems[ScaleName] =
		{
			["PrismaticSocket"] = { },
			["PrismaticSocketValue"] = { },
			["RedSocket"] = { },
			["RedSocketValue"] = { },
			["YellowSocket"] = { },
			["YellowSocketValue"] = { },
			["BlueSocket"] = { },
			["BlueSocketValue"] = { },
			["MetaSocket"] = { },
			["MetaSocketValue"] = { },
			["CogwheelSocket"] = { },
			["CogwheelSocketValue"] = { },
			["ShaTouchedSocket"] = { },
			["ShaTouchedSocketValue"] = { },
		}
	end
	local ThisScaleBestGems = PawnScaleBestGems[ScaleName]

	if PawnGemQualityLevels then
		for _, QualityLevelData in pairs(PawnGemQualityLevels) do
			local ItemLevel = QualityLevelData[1]
			local GemData = QualityLevelData[2]

			if PawnCommon.Debug then
				PawnCore.Message("")
				PawnCore.Message("GEMS FOR ITEM LEVEL " .. tostring(ItemLevel))
				PawnCore.Message("")
			end

			local BestPrismatic
			BestPrismatic, ThisScaleBestGems.PrismaticSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData)
			ThisScaleBestGems.PrismaticSocketValue[ItemLevel] = BestPrismatic

			
			if PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists then
				local BestRed
				BestRed, ThisScaleBestGems.RedSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData, true, false, false)
				ThisScaleBestGems.RedSocketValue[ItemLevel] = BestRed

				local BestYellow
				BestYellow, ThisScaleBestGems.YellowSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData, false, true, false)
				ThisScaleBestGems.YellowSocketValue[ItemLevel] = BestYellow

				local BestBlue
				BestBlue, ThisScaleBestGems.BlueSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData, false, false, true)
				ThisScaleBestGems.BlueSocketValue[ItemLevel] = BestBlue
			end
		end
	end

	
	if PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists then
		for _, QualityLevelData in pairs(PawnMetaGemQualityLevels) do
			local ItemLevel = QualityLevelData[1]
			local GemData = QualityLevelData[2]

			if PawnCommon.Debug then
				PawnCore.Message("")
				PawnCore.Message("META GEMS FOR ITEM LEVEL " .. tostring(ItemLevel))
				PawnCore.Message("")
			end

			local BestMeta
			BestMeta, ThisScaleBestGems.MetaSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData)
			ThisScaleBestGems.MetaSocketValue[ItemLevel] = BestMeta
		end
	end

	
	if PawnCore.IsCataclysm or PawnCore.IsMists then
		for _, QualityLevelData in pairs(PawnCogwheelQualityLevels) do
			local ItemLevel = QualityLevelData[1]
			local GemData = QualityLevelData[2]

			if PawnCommon.Debug then
				PawnCore.Message("")
				PawnCore.Message("COGWHEELS FOR ITEM LEVEL " .. tostring(ItemLevel))
				PawnCore.Message("")
			end

			local BestCogwheel
			BestCogwheel, ThisScaleBestGems.CogwheelSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData)
			ThisScaleBestGems.CogwheelSocketValue[ItemLevel] = BestCogwheel
		end
	end

	
	if PawnCore.IsMists then
		for _, QualityLevelData in pairs(PawnCrystalOfFearQualityLevels) do
			local ItemLevel = QualityLevelData[1]
			local GemData = QualityLevelData[2]

			if PawnCommon.Debug then
				PawnCore.Message("")
				PawnCore.Message("CRYSTALS OF FEAR FOR ITEM LEVEL " .. tostring(ItemLevel))
				PawnCore.Message("")
			end

			local BestShaTouched
			BestShaTouched, ThisScaleBestGems.ShaTouchedSocket[ItemLevel] = PawnFindBestGems(ScaleName, GemData)
			ThisScaleBestGems.ShaTouchedSocketValue[ItemLevel] = BestShaTouched
		end
	end

end


function PawnRecreateAnnotationFormats()
	
	
	PawnNoValueAnnotationFormat = "%s%s:"
	PawnUnenchantedAnnotationFormat = PawnNoValueAnnotationFormat .. "  %." .. PawnCommon.Digits .. "f"
	PawnEnchantedAnnotationFormat = PawnUnenchantedAnnotationFormat .. "  %s(%." .. PawnCommon.Digits .. "f " .. PawnLocal.BaseValueWord .. ")"
end

local function PawnCheckItemTypeCore(ItemLink, AllowEquippable, AllowStatGems, AllowRelics)
	local _, _, _, InvType, _, ItemClassID, ItemSubClassID = C_Item.GetItemInfoInstant(ItemLink)
	if (InvType == nil or InvType == "") then
		
		return
			(AllowStatGems and ItemClassID == LE_ITEM_CLASS_GEM and ItemSubClassID ~= LE_ITEM_GEM_ARTIFACTRELIC) or
			(AllowRelics and ItemClassID == LE_ITEM_CLASS_GEM and ItemSubClassID == LE_ITEM_GEM_ARTIFACTRELIC)
	elseif ((not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_RELIC" or InvType == "INVTYPE_THROWN")) or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BAG" or InvType == "INVTYPE_BODY" then
		
		
		return false
	end
	
	return AllowEquippable
end

function PawnCanItemHaveStats(ItemLink)
	return PawnCheckItemTypeCore(ItemLink, true, true, false) 
end

function PawnCanItemBeArtifactUpgrade(ItemLink)
	return PawnCheckItemTypeCore(ItemLink, false, false, true) 
end

function PawnCanItemHaveUpgradeArrow(ItemLink)
	return PawnCheckItemTypeCore(ItemLink, true, true, true)
end



function PawnGetItemData(ItemLink)
	if not ItemLink then return end

	
	if PawnGetHyperlinkType(ItemLink) ~= "item" then return end

	if PawnCommon.DebugCache then
		PawnCore.Message("  Getting item data for " .. ItemLink)
		PawnCore.Message("    because: " .. debugstack(2, 1, 0))
	end

	
	
	if not PawnCanItemHaveStats(ItemLink) then return end

	
	
	
	local ItemID, _, _, InvType, ItemTexture = C_Item.GetItemInfoInstant(ItemLink)
	local ItemName, NewItemLink, ItemRarity, ItemLevel = C_Item.GetItemInfo(ItemLink)
	if NewItemLink then
		ItemLink = NewItemLink
	else
		
		
		
	end

	
	local CachedItem = PawnGetCachedItem(ItemLink, ItemName)
	if not CachedItem and not NewItemLink then
		
		if PawnCommon.DebugCache then PawnCore.Message("Pawn debug cache: PawnGetItemData is bailing out because it didn't get item data in time for " .. ItemLink) end
		return
	end
	if CachedItem and CachedItem.Values then
		if PawnItemCacheCanAssumeComplete then
			return CachedItem
		end
	end
	
	local Item
	if PawnItemCacheCanAssumeComplete then
		Item = CachedItem
	end
	
	

	
	if not Item then
		Item = PawnGetEmptyCachedItem(ItemLink, ItemName)
		Item.Rarity = ItemRarity
		Item.Level = C_Item.GetDetailedItemLevelInfo(ItemLink) or ItemLevel 
		Item.ID = ItemID
		if InvType ~= "" then Item.InvType = InvType end
		Item.Texture = ItemTexture
		if PawnCommon.Debug then
			PawnDebugMessage(" ")
			PawnDebugMessage("====================")
			local IDs = PawnGetItemIDsForDisplay(ItemLink)
			if IDs then
				PawnDebugMessage(ItemLink .. PawnCore.Color.Green .. " (" .. tostring(IDs) .. PawnCore.Color.Green .. ")")
			else
				PawnDebugMessage(ItemLink)
			end
		end

		

		
		
		local Tooltip = _G[PawnPrivateTooltipName]
		Tooltip:ClearLines()
		Tooltip:SetOwner(UIParent, "ANCHOR_NONE")
		Tooltip:SetHyperlink(Item.Link)
		Item.NumLines = Tooltip:NumLines()

		if CachedItem and CachedItem.Values and Item.NumLines == CachedItem.NumLines then
			
			if PawnCommon.DebugCache then
				PawnCore.Message(PawnCore.Color.Green .. "    Cached item and this tooltip both had " .. Item.NumLines .. " lines, so using cached item")
			end
			return CachedItem
		end

		PawnFixStupidTooltipFormatting(PawnPrivateTooltipName)
		Item.Stats, Item.SocketBonusStats, Item.UnknownLines, Item.PrettyLink = PawnGetStatsFromTooltip(PawnPrivateTooltipName, true)
		

		if CachedItem then
			if Item.NumLines ~= CachedItem.NumLines then
				
				PawnUncacheItem(CachedItem)
				if PawnCommon.DebugCache then
					PawnCore.Message(PawnCore.Color.Salmon .. "    Tooltip has " .. Item.NumLines .. " lines but cached line had " .. CachedItem.NumLines .. ", so removing old item from cache")
				end
			end
		else
			if PawnCommon.DebugCache then
				PawnCore.Message("    Tooltip has " .. Item.NumLines .. " lines")
			end
		end

		if Item.Stats and Item.Stats.ItemLevel then
			
			if Item.Level ~= Item.Stats.ItemLevel then
				PawnDebugMessage(format(ITEM_LEVEL, Item.Level) .. " -> " .. Item.Stats.ItemLevel)
			end
			Item.Level = Item.Stats.ItemLevel
			Item.Stats.ItemLevel = nil
		end

		if (not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_RANGED" or InvType == "INVTYPE_RANGEDRIGHT") then
			
			if Item.Stats and Item.Stats.IsWand then
				InvType = "INVTYPE_WEAPONMAINHAND"
			else
				InvType = "INVTYPE_2HWEAPON"
			end
			Item.InvType = InvType
		elseif InvType == "INVTYPE_ROBE" then
			
			InvType = "INVTYPE_CHEST"
			Item.InvType = InvType
		end

		
		
		local UnenchantedItemLink = PawnUnenchantItemLink(ItemLink)
		if UnenchantedItemLink then
			PawnDebugMessage(" ")
			PawnDebugMessage(PawnLocal.UnenchantedStatsHeader)
			
			Item.UnenchantedStats, Item.UnenchantedSocketBonusStats = PawnGetStatsForItemLink(UnenchantedItemLink, true)
			if not Item.UnenchantedStats then
				PawnDebugMessage(PawnLocal.FailedToGetUnenchantedItemMessage)
			end
		else
			
			
			
			
			local TableCopy = {}
			if Item.Stats then
				for StatName, Value in pairs(Item.Stats) do
					TableCopy[StatName] = Value
				end
			end
			Item.UnenchantedStats = TableCopy
			TableCopy = {}
			if Item.SocketBonusStats then
				for StatName, Value in pairs(Item.SocketBonusStats) do
					TableCopy[StatName] = Value
				end
			end
			Item.UnenchantedSocketBonusStats = TableCopy
		end

		
		
		if Item.UnenchantedStats and Item.Stats and Item.UnenchantedStats.MetaSocketEffect and not Item.Stats.MetaSocketEffect and not Item.Stats.MetaSocket then
			PawnDebugMessage("")
			PawnDebugMessage("Copying meta socket effect (" .. Item.UnenchantedStats.MetaSocketEffect .. ") from base to current.")
			Item.Stats.MetaSocketEffect = Item.UnenchantedStats.MetaSocketEffect
		end

		
		
		if PawnCore.IsMists and Item.UnenchantedStats and PawnWrathionUpgradeableItems[Item.ID] then
			PawnAddStatToTable(Item.UnenchantedStats, "PrismaticSocket", 1)
		end

		
		if Item.Stats and (Item.Stats.PrismaticSocket or Item.Stats.RedSocket or Item.Stats.YellowSocket or Item.Stats.BlueSocket or Item.Stats.MetaSocket) then
			PawnDebugMessage("")
			PawnDebugMessage("Counting empty sockets as 0 for current value.")
			Item.SocketBonusStats = {}
			Item.Stats.PrismaticSocket = nil
			Item.Stats.RedSocket = nil
			Item.Stats.YellowSocket = nil
			Item.Stats.BlueSocket = nil
			if Item.Stats.MetaSocket then
				Item.Stats.MetaSocket = nil
				Item.Stats.MetaSocketEffect = nil
			end
			Item.Stats.CogwheelSocket = nil
			Item.Stats.ShaTouchedSocket = nil
		end

		
		
		
		
		if Item.UnenchantedStats == nil or next(Item.UnenchantedStats) == nil then
			if PawnCommon.DebugCache then
				
				
				PawnCore.Message("Not caching because the item didn't have any stats: " .. tostring(ItemLink))
			end
			return
		end

		
		if Item.InvType == "INVTYPE_HOLDABLE" then
			if Item.Stats then
				Item.Stats.IsOffHand = nil
				Item.Stats.IsFrill = 1
			end
			if Item.UnenchantedStats then
				Item.UnenchantedStats.IsOffHand = nil
				Item.UnenchantedStats.IsFrill = 1
			end
		end

		
		Item.CanEquip = true
		if Item.Stats then
			local _, _, ClassID = UnitClass("player")
			for _, StatName in pairs(PawnNeverUsableStats[ClassID]) do
				if Item.Stats[StatName] then
					Item.CanEquip = false
					break
				end
			end
		end

		
		PawnCacheItem(Item)
	end 

	
	PawnRecalculateItemValuesIfNecessary(Item)

	return Item
end




function PawnGetGemData(GemData)
	
	if GemData.Item then return GemData.Item end

	local ItemID = GemData.ID
	local ItemName, ItemLink, ItemRarity, ItemLevel, _, _, _, _, _, ItemTexture = C_Item.GetItemInfo(ItemID)
	if ItemLink == nil or ItemName == nil then
		
		ItemLink = format(PawnLocal.GenericGemLink, ItemID, ItemID)
		ItemName = format(PawnLocal.GenericGemName, ItemID)
	end
	local Item = PawnGetEmptyCachedItem(ItemLink, ItemName)
	Item.ID = ItemID
	Item.Rarity = ItemRarity
	Item.Level = C_Item.GetDetailedItemLevelInfo(ItemLink) or ItemLevel
	Item.Texture = ItemTexture
	Item.UnenchantedStats = GemData.Stats or { }
	PawnRecalculateItemValuesIfNecessary(Item, true) 

	
	GemData.Item = Item
	return Item
end

function PawnGetItemLinkFromTooltipNameAndMethod(TooltipName, MethodName, Param1, ...)
	PawnCore.Assert(TooltipName, "TooltipName must be non-null!")
	PawnCore.Assert(MethodName, "MethodName must be non-null!")
	if (not TooltipName) or (not MethodName) then return end

	if (MethodName == "SetHyperlink") and Param1 then
		
		
		return Param1
	end

	return PawnGetItemLinkFromTooltip(_G[TooltipName])
end

function PawnGetItemLinkFromTooltip(Tooltip)
	if Tooltip == nil then
		return nil
	elseif Tooltip.GetItem then
		local _, ItemLink = Tooltip:GetItem()
		return ItemLink
	elseif TooltipUtil then
		local _, ItemLink = TooltipUtil.GetDisplayedItem(Tooltip)
		return ItemLink
	else
		PawnCore.Fail("Pawn doesn't know how to get the item from " .. tostring(Tooltip:GetName()) .. ".")
	end
end



function PawnGetItemDataFromTooltip(TooltipName, MethodName, Param1, ...)
	local ItemName, ItemNameLineNumber = PawnGetItemNameFromTooltip(TooltipName)
	if (not ItemName) or (not ItemNameLineNumber) then return end
	local Tooltip = _G[TooltipName]
	local ItemNumLines = Tooltip:NumLines()
	local ItemLink = PawnGetItemLinkFromTooltipNameAndMethod(TooltipName, MethodName, Param1, ...)
	local Item = PawnGetCachedItem(ItemLink, ItemName, ItemNumLines)
	if Item and Item.Values then
		return Item
	end
	

	
	if not Item then
		Item = PawnGetEmptyCachedItem(ItemLink, ItemName, ItemNumLines)
		PawnDebugMessage(" ")
		PawnDebugMessage("====================")
		PawnDebugMessage(PawnCore.Color.Green .. ItemName)

		
		PawnFixStupidTooltipFormatting(TooltipName)
		Item.Stats, Item.SocketBonusStats, Item.UnknownLines = PawnGetStatsFromTooltip(TooltipName, true)
		PawnDebugMessage(PawnLocal.FailedToGetItemLinkMessage)

		
		PawnCacheItem(Item)
	end

	
	PawnRecalculateItemValuesIfNecessary(Item)

	return Item
end





function PawnGetItemDataForInventorySlot(Slot, Unenchanted, UnitName)
	if UnitName == nil then UnitName = "player" end
	local ItemLink = GetInventoryItemLink(UnitName, Slot)
	if not ItemLink then return nil, false end
	if Unenchanted then
		local UnenchantedItem = PawnUnenchantItemLink(ItemLink)
		if UnenchantedItem then ItemLink = UnenchantedItem end
	end
	local Item = PawnGetItemData(ItemLink)

	
	if Slot == INVSLOT_OFFHAND and Item and Item.Rarity == 6 then
		local MainHandLink = GetInventoryItemLink("player", INVSLOT_MAINHAND)
		if MainHandLink then
			Item.Level = C_Item.GetDetailedItemLevelInfo(MainHandLink) or Item.Level
		end
	end

	return Item, true
end







function PawnRecalculateItemValuesIfNecessary(Item, NoNormalization)
	
	
	if not Item.Values then
		
		Item.Values = PawnGetAllItemValues(Item.Stats, Item.Level, Item.SocketBonusStats, Item.UnenchantedStats, Item.UnenchantedSocketBonusStats, true, NoNormalization)

		PawnDebugMessage(" ")
	end

	return Item.Values
end


function PawnGetSingleValueFromItem(Item, ScaleName)
	if PawnIsScaleVisible(ScaleName) then
		
		local ValuesTable = PawnRecalculateItemValuesIfNecessary(Item)
		if not ValuesTable then return end

		
		local Count = #ValuesTable
		for i = 1, Count do
			local Value = ValuesTable[i]
			if Value[1] == ScaleName then
				return Value[2], Value[3]
			end
		end

		
		return 0, 0
	end

	
	local Value, UnenchantedValue
	Value = PawnGetItemValue(Item.Stats, Item.Level, Item.SocketBonusStats, ScaleName, false, false, true)
	UnenchantedValue = PawnGetItemValue(Item.UnenchantedStats, Item.Level, Item.UnenchantedSocketBonusStats, ScaleName, false, false, false)
	return Value, UnenchantedValue
end

local ItemLevelSearchPattern1 = "^" .. gsub(ITEM_LEVEL, "%%d", "(%%d+)")
local ItemLevelSearchPattern2 = "^" .. gsub(ITEM_LEVEL_PLUS, "%%d%+", "(%%d+)%%+")

local TooltipUpdateCounter = 0


function PawnUpdateTooltip(TooltipName, MethodName, Param1, ...)
	if not PawnCommon.Scales then return end
	if PawnIsIncompatible() then return end

	local Tooltip = _G[TooltipName]
	if not Tooltip then
		PawnCore.Fail("Pawn was trying to update the tooltip named " .. tostring(TooltipName) .. " but it doesn't exist, probably due to either an error when logging in, or a conflict with another addon.")
		return
	end

	
	local ItemLink = PawnGetItemLinkFromTooltipNameAndMethod(TooltipName, MethodName, Param1, ...)

	if PawnCommon.DebugCache then
		TooltipUpdateCounter = TooltipUpdateCounter + 1
		PawnCore.Message("==========")
		PawnCore.Message("[" .. TooltipUpdateCounter .. "] Updating " .. TooltipName .. " (" .. Tooltip:NumLines() .. " lines): " .. (ItemLink or "(no item link)"))
	end

	
	local Item, IsRelic
	if ItemLink then
		if PawnCanItemBeArtifactUpgrade(ItemLink) then
			
			IsRelic = true
		else
			
			Item = PawnGetItemData(ItemLink)
		end
	else
		
		Item = PawnGetItemDataFromTooltip(TooltipName, MethodName, Param1, ...)
	end

	
	local UpgradeInfo, ItemLevelIncrease, BestItemFor, SecondBestItemFor, NeedsEnhancements

	if Item then
		
		if PawnCommon.ShowUpgradesOnTooltips then UpgradeInfo, ItemLevelIncrease, BestItemFor, SecondBestItemFor, NeedsEnhancements = PawnIsItemAnUpgrade(Item) end

		
		
		if ItemLink and TooltipName == "GameTooltip" or TooltipName == "AtlasLootTooltip" or TooltipName == "GameTooltipTooltip" then 
			PawnLastHoveredItem = Item.Link
		end
	elseif IsRelic then
		
		if not PawnIsHoveringSocketedRelic then
			if PawnCommon.ShowRelicUpgrades then UpgradeInfo = PawnGetRelicUpgradeInfo(ItemLink) end
		end
	end

	
	if
		(Item and not PawnCommon.ShowValuesForUpgradesOnly and Item.Values and #Item.Values > 0) or
		(Item and PawnCommon.ShowUpgradesOnTooltips and (UpgradeInfo or BestItemFor or SecondBestItemFor))
	then
		Tooltip:AddLine(" ")
	end

	local TooltipWasUpdated

	if Item then
		
		PawnAddValuesToTooltip(Tooltip, Item.Values, UpgradeInfo, BestItemFor, SecondBestItemFor, NeedsEnhancements)

		local Annotated
		if Item.UnknownLines and Item.Values and #Item.Values > 0 then
			Annotated = PawnAnnotateTooltipLines(TooltipName, Item.UnknownLines)
		end

		
		if ItemLevelIncrease and PawnCommon.ShowItemLevelUpgrades then
			
			local AnnotatedItemLevel
			for i = 2, 5 do
				local LeftLine = _G[TooltipName .. "TextLeft" .. i]
				if LeftLine then
					local LeftLineText = LeftLine:GetText()
					if issecretvalue and issecretvalue(LeftLineText) then break end 
					if LeftLineText and LeftLineText ~= "" and (strfind(LeftLineText, ItemLevelSearchPattern1) or strfind(LeftLineText, ItemLevelSearchPattern2)) then
						
						AnnotatedItemLevel = true
						LeftLine:SetText(LeftLineText .. "  |TInterface\\AddOns\\Pawn\\Textures\\UpgradeArrow:0|t|cff00ff00+" .. ItemLevelIncrease)
					end
				end
			end
			if not AnnotatedItemLevel then
				
				PawnAddTooltipLine(Tooltip, PawnLocal.ItemLevelTooltipLine .. ":  |TInterface\\AddOns\\Pawn\\Textures\\UpgradeArrow:0|t|cff00ff00+" .. ItemLevelIncrease, PawnCore.Color.OrangeR, PawnCore.Color.OrangeG, PawnCore.Color.OrangeB)
			end
			TooltipWasUpdated = true
		end

		TooltipWasUpdated = true
	elseif IsRelic then
		
		PawnAddRelicUpgradesToTooltip(TooltipName, UpgradeInfo)
		TooltipWasUpdated = true
	end

	
	if PawnCommon.ColorTooltipBorder then
		if UpgradeInfo or (ItemLevelIncrease and PawnCommon.ShowItemLevelUpgrades) then PawnSetTooltipBorderColor(Tooltip, 0, 1, 0) else PawnSetTooltipBorderColor(Tooltip, 1, 1, 1) end
	end

	
	if PawnCommon.ShowItemID and ItemLink then
		local IDs = PawnGetItemIDsForDisplay(ItemLink)
		if IDs then
			PawnAddTooltipLine(Tooltip, PawnLocal.ItemIDTooltipLine .. ":  " .. IDs, PawnCore.Color.OrangeR, PawnCore.Color.OrangeG, PawnCore.Color.OrangeB)
			TooltipWasUpdated = true
		end
	end

	if PawnCommon.DebugCache then
		PawnAddTooltipLine(Tooltip, "[Pawn update #" .. TooltipUpdateCounter .. "]", PawnCore.Color.BlueR, PawnCore.Color.BlueG, PawnCore.Color.BlueB)
	end

	
	if TooltipWasUpdated then Tooltip:Show() end

	if Item and PawnCommon.DebugDoubleTooltips and TooltipName == "GameTooltip" then
		PawnCore.Message("===== Annotating " .. TooltipName .. " for " .. tostring(Item.Name) .. ": =====")
		PawnCore.Message(debugstack(5))
	end
end













function PawnGetAllItemValues(Item, ItemLevel, SocketBonus, UnenchantedItem, UnenchantedItemSocketBonus, DebugMessages, NoNormalization)
	local ItemValues = {}
	for ScaleName, _ in pairs(PawnCommon.Scales) do
		local ShowScale = PawnIsScaleVisible(ScaleName)
		if ShowScale then 
			if ShowScale and DebugMessages then
				PawnDebugMessage(" ")
				PawnDebugMessage(PawnGetScaleLocalizedName(ScaleName) .. " --------------------")
			end
			local Value
			local UnenchantedValue
			if UnenchantedItem then
				UnenchantedValue = PawnGetItemValue(UnenchantedItem, ItemLevel, UnenchantedItemSocketBonus, ScaleName, ShowScale and DebugMessages, NoNormalization, NoNormalization)
			end
			if Item then
				if ShowScale and DebugMessages and PawnCommon.ShowEnchanted then
					PawnDebugMessage(" ")
					PawnDebugMessage(PawnLocal.EnchantedStatsHeader)
				end
				Value = PawnGetItemValue(Item, ItemLevel, SocketBonus, ScaleName, ShowScale and DebugMessages and PawnCommon.ShowEnchanted, NoNormalization, true)
			end

			
			if Value == nil then Value = 0 end
			if UnenchantedValue == nil then UnenchantedValue = 0 end
			if Value > 0 or UnenchantedValue > 0 then
				tinsert(ItemValues, {ScaleName, Value, UnenchantedValue, PawnGetScaleLocalizedName(ScaleName)})
			end
		end
	end

	
	sort(ItemValues, PawnItemValueCompare)
	return ItemValues
end









function PawnAddValuesToTooltip(Tooltip, ItemValues, UpgradeInfo, BestItemFor, SecondBestItemFor, NeedsEnhancements, OnlyFirstValue)
	
	if type(Tooltip) ~= "table" then
		PawnCore.Fail("Tooltip must be a valid tooltip, not '" .. type(Tooltip) .. "'.")
		return
	end
	if not ItemValues then return end

	
	local _, _, ClassID = UnitClass("player")
	for _, Entry in pairs(ItemValues) do
		local ScaleName, Value, UnenchantedValue, LocalizedName = Entry[1], Entry[2], Entry[3], Entry[4]
		local Scale = PawnCommon.Scales[ScaleName]
		PawnCore.Assert(Scale ~= nil, "Scale name in item value list doesn't exist!")

		if PawnIsScaleVisible(ScaleName) then
			
			if OnlyFirstValue then
				UnenchantedValue = 0
			else
				if not PawnCommon.ShowEnchanted then Value = 0 end
			end

			
			if Scale.ClassID == ClassID and Scale.SpecID and Scale.Provider then
				local _, LocalizedSpecName = PawnGetSpecializationInfoForClassID(ClassID, Scale.SpecID)
				LocalizedName = LocalizedSpecName
			end
			
			if PawnCommon.ShowSpecIcons and Scale.IconTexturePath then
				LocalizedName = "|T" .. Scale.IconTexturePath .. ":0|t " .. LocalizedName
			end

			local TooltipText
			local TextColor = PawnGetScaleColor(ScaleName)
			local UnenchantedTextColor = PawnGetScaleColor(ScaleName, true)

			if PawnCommon.ShowValuesForUpgradesOnly then
				TooltipText = format(PawnNoValueAnnotationFormat, TextColor, LocalizedName)
			elseif Value and Value > 0 and UnenchantedValue and UnenchantedValue > 0 and math.abs(Value - UnenchantedValue) >= ((10 ^ -PawnCommon.Digits) / 2) then
				TooltipText = format(PawnEnchantedAnnotationFormat, TextColor, LocalizedName, tostring(Value), UnenchantedTextColor, tostring(UnenchantedValue))
			elseif Value and Value > 0 then
				TooltipText = format(PawnUnenchantedAnnotationFormat, TextColor, LocalizedName, tostring(Value))
			elseif UnenchantedValue and UnenchantedValue > 0 then
				TooltipText = format(PawnUnenchantedAnnotationFormat, TextColor, LocalizedName, tostring(UnenchantedValue))
			end

			
			if TooltipText then
				WasUpgradeOrBest = false
				if UpgradeInfo then
					for _, ThisUpgrade in pairs(UpgradeInfo) do
						if ThisUpgrade.ScaleName == ScaleName then
							if ThisUpgrade.PercentUpgrade >= PawnBigUpgradeThreshold then 
								
								TooltipText = format(PawnLocal.TooltipBigUpgradeAnnotation, TooltipText, "")
							elseif NeedsEnhancements then
								TooltipText = format(PawnLocal.TooltipUpgradeNeedsEnhancementsAnnotation, TooltipText, 100 * ThisUpgrade.PercentUpgrade, "")
							else
								TooltipText = format(PawnLocal.TooltipUpgradeAnnotation, TooltipText, 100 * ThisUpgrade.PercentUpgrade, "")
							end
							WasUpgradeOrBest = true
							break
						end
					end
				elseif BestItemFor and BestItemFor[ScaleName] then
					WasUpgradeOrBest = true
					if PawnCommon.ShowValuesForUpgradesOnly then
						TooltipText = format(PawnLocal.TooltipBestAnnotationSimple, TooltipText)
					else
						TooltipText = format(PawnLocal.TooltipBestAnnotation, TooltipText)
					end
				elseif SecondBestItemFor and SecondBestItemFor[ScaleName] then
					WasUpgradeOrBest = true
					if PawnCommon.ShowValuesForUpgradesOnly then
						TooltipText = format(PawnLocal.TooltipSecondBestAnnotationSimple, TooltipText)
					else
						TooltipText = format(PawnLocal.TooltipSecondBestAnnotation, TooltipText)
					end
				end
				if not WasUpgradeOrBest and PawnCommon.ShowValuesForUpgradesOnly then TooltipText = nil end

				PawnAddTooltipLine(Tooltip, TooltipText)
			end
		end
	end

end

function PawnAddTooltipLine(Tooltip, Text, r, g, b)
	if not Text then return end
	PawnCore.Assert(Tooltip, "PawnAddTooltipLine: Tooltip must not be nil")

	
	if PawnCommon.AlignNumbersRight then
		local Pos = PawnCore.StringFindReverse(Text, ": ") 
		local Left = strsub(Text, 0, Pos - 1) 
		local Right = (strbyte(Text) == 124 and strsub(Text, 0, 10) or "") .. strsub(Text, Pos + 3) 
		Tooltip:AddDoubleLine(Left, Right, r, g, b)
	else
		Tooltip:AddLine(Text, r, g, b)
	end
end









function PawnGetInventoryItemValues(UnitName)
	local Total = {}
	local TotalItemLevel = 0
	local _
	local MainHandArtifactLevel
	for Slot = 1, 18 do
		if Slot ~= 4 then 
			local ItemID = GetInventoryItemID(UnitName, Slot)
			local Item = PawnGetItemDataForInventorySlot(Slot, false, UnitName)
			if Item then
				ItemValues = PawnGetAllItemValues(Item.Stats, Item.Level, Item.SocketBonusStats)
				
				
				
				local ThisItemLevel = Item.Level
				if not ThisItemLevel then
					
					return
				end
				if Slot == 16 then
					local _, _, _, _, _, _, _, _, InvType = C_Item.GetItemInfo(GetInventoryItemLink(UnitName, Slot))
					if (InvType == "INVTYPE_2HWEAPON" or InvType == "INVTYPE_RANGED" or InvType == "INVTYPE_RANGEDRIGHT") and GetInventoryItemID(UnitName, 17) == nil then
						
						ThisItemLevel = ThisItemLevel * 2
					end
					if Item.Rarity == 6 then MainHandArtifactLevel = Item.Level end
				elseif Slot == 17 and MainHandArtifactLevel then
					
					
					
					ThisItemLevel = MainHandArtifactLevel
				end
				if ThisItemLevel then
					TotalItemLevel = TotalItemLevel + ThisItemLevel
				end
				
				for _, Entry in pairs(ItemValues) do
					local ScaleName, Value = Entry[1], Entry[2]
					PawnAddStatToTable(Total, ScaleName, Value) 
				end
			elseif Slot == 13 or Slot == 14 or (PawnCore.RangedSlotExists and Slot == 18) then
				
				
				local ItemLink = GetInventoryItemLink(UnitName, Slot)
				if ItemLink then
					local ThisItemLevel = C_Item.GetDetailedItemLevelInfo(ItemLink)
					if ThisItemLevel then
						TotalItemLevel = TotalItemLevel + ThisItemLevel
					end
				end
			elseif ItemID then
				
				
				
				while Slot <= 18 do
					Item = PawnGetItemDataForInventorySlot(Slot, false, UnitName)
					Slot = Slot + 1
				end
				return
			end
		end
	end
	
	local TotalValues = {}
	local Count = 0
	for ScaleName, Value in pairs(Total) do
		tinsert(TotalValues, { ScaleName, Value, 0, PawnGetScaleLocalizedName(ScaleName) })
		Count = Count + 1
	end
	sort(TotalValues, PawnItemValueCompare)
	
	TotalItemLevel = math.floor(TotalItemLevel / (PawnCore.RangedSlotExists and 17 or 16) + .05)
	return TotalValues, Count, TotalItemLevel
end




function PawnFixStupidTooltipFormatting(TooltipName)
	local Tooltip = _G[TooltipName]
	if not Tooltip then return end
	for i = 1, Tooltip:NumLines() do
		local LeftLine = _G[TooltipName .. "TextLeft" .. i]
		local Text = LeftLine:GetText()
		local Updated = false
		if (not issecretvalue or not issecretvalue(Text)) and Text and strfind(Text, "\n", 1, true) ~= 1 then
			
			if strfind(Text, "|cffffffff", 1, true) == 1 then
				Text = strsub(Text, 11)
				LeftLine:SetTextColor(1, 1, 1)
				Updated = true
			end
			
			if (strlen(Text) > 2) and (strbyte(Text, -1) == 10) then
				Text = strsub(Text, 1, -4)
				Updated = true
			end
			
			if strfind(Text, "|r", strlen(Text) - 1, true) then
				Text = strsub(Text, 1, -3)
				Updated = true
			end
			
			if Updated then
				
				LeftLine:SetText(Text)
				
			end
		end
	end
end







function PawnGetStatsFromTooltipWithMethod(TooltipName, DebugMessages, MethodName, ...)
	if not TooltipName or not MethodName then
		PawnCore.Fail("PawnGetStatsFromTooltipWithMethod requires a valid tooltip name and method name.")
		return
	end
	local Tooltip = _G[TooltipName]
	Tooltip:ClearLines() 
	if TooltipName == PawnPrivateTooltipName then
		
		Tooltip:SetOwner(UIParent, "ANCHOR_NONE")
	end
	local Method = Tooltip[MethodName]
	Method(Tooltip, ...)
	PawnFixStupidTooltipFormatting(TooltipName)
	return PawnGetStatsFromTooltip(TooltipName, DebugMessages)
end






function PawnGetStatsForItemID(ItemID, DebugMessages)
	if not ItemID then
		PawnCore.Fail("PawnGetStatsForItemID requires a valid item ID.")
		return
	end
	return PawnGetStatsForItemLink("item:" .. ItemID, DebugMessages)
end






function PawnGetStatsForItemLink(ItemLink, DebugMessages)
	if not ItemLink then
		PawnCore.Fail("PawnGetStatsForItemLink requires a valid item link.")
		return
	end
	
	if PawnGetHyperlinkType(ItemLink) ~= "item" then return end

	local Tooltip = _G[PawnPrivateTooltipName]
	Tooltip:ClearLines() 
	Tooltip:SetHyperlink(ItemLink)
	PawnFixStupidTooltipFormatting(PawnPrivateTooltipName)
	return PawnGetStatsFromTooltip(PawnPrivateTooltipName, DebugMessages)
end







function PawnGetStatsForInventorySlot(Slot, DebugMessages, UnitName)
	if type(Slot) ~= "number" then
		PawnCore.Fail("PawnGetStatsForInventorySlot requires a valid slot number.  Did you mean to use GetInventorySlotInfo to get a number?")
		return
	end
	if not UnitName then UnitName = "player" end
	return PawnGetStatsFromTooltipWithMethod(PawnPrivateTooltipName, DebugMessages, "SetInventoryItem", UnitName, Slot)
end












function PawnGetStatsFromTooltip(TooltipName, DebugMessages)
	local Tooltip = _G[TooltipName]
	if DebugMessages == nil then DebugMessages = true end

	
	local ItemName, ItemNameLineNumber = PawnGetItemNameFromTooltip(TooltipName)
	if (not ItemName) or (not ItemNameLineNumber) then
		if PawnCommon.DebugCache then PawnCore.Message("Pawn debug cache: PawnGetStatsFromTooltip exiting because the item in " .. TooltipName .. " had no name") end
		return
	end

	
	local Stats, SocketBonusStats, UnknownLines = {}, {}, {}
	local HadUnknown = false
	local ItemHasSocketBonus = false
	local SocketBonusIsValid = false
	local UnderstoodAnyLinesYet = false
	local LookForNBSP = GetLocale() == "frFR"

	for i = ItemNameLineNumber + 1, Tooltip:NumLines() do
		local LeftLine = _G[TooltipName .. "TextLeft" .. i]
		local LeftLineText = LeftLine:GetText()
		if (issecretvalue and issecretvalue(LeftLineText)) or not LeftLineText then break end

		
		local IsKillLine = false
		
		
		if i > ItemNameLineNumber + 2 and strfind(LeftLineText, "|cFFE6CC80", 1, true) == 1 then
			IsKillLine = true
		end
		if not IsKillLine then
			for _, ThisKillLine in pairs(PawnKillLines) do
				if strfind(LeftLineText, ThisKillLine) then
					
					IsKillLine = true
					break
				end
			end
		end
		if IsKillLine then break end

		for Side = 1, 2 do
			local CurrentParseText, RegexTable, CurrentDebugMessages, IgnoreErrors
			if Side == 1 then
				CurrentParseText = LeftLineText
				RegexTable = PawnRegexes
				CurrentDebugMessages = DebugMessages
				IgnoreErrors = false
			else
				local RightLine = _G[TooltipName .. "TextRight" .. i]
				CurrentParseText = RightLine:GetText()
				if (issecretvalue and issecretvalue(CurrentParseText)) or (not CurrentParseText) or (CurrentParseText == "") then break end
				RegexTable = PawnRightHandRegexes
				CurrentDebugMessages = false
				IgnoreErrors = true
			end

			
			if LookForNBSP then
				CurrentParseText = gsub(CurrentParseText, "\194\160", " ")
			end

			local ThisLineIsSocketBonus = false
			if Side == 1 and strfind(CurrentParseText, PawnLocal.TooltipParsing.SocketBonusPrefix, 1, true) then
				
				ThisLineIsSocketBonus = true
				ItemHasSocketBonus = true
				if LeftLine.GetTextColor then
					SocketBonusIsValid = (LeftLine:GetTextColor() == 0) 
					if SocketBonusIsValid then
						PawnDebugMessage("  Socket bonus (valid):")
					else
						PawnDebugMessage("  Socket bonus (invalid):")
					end
				else
					PawnDebugMessage(PawnCore.Color.Blue .. "  Socket bonus (not sure if valid):")
					SocketBonusIsValid = true
				end
				CurrentParseText = strsub(CurrentParseText, strlen(PawnLocal.TooltipParsing.SocketBonusPrefix) + 1)
			end

			local Understood
			if ThisLineIsSocketBonus then
				Understood = PawnLookForSingleStat(RegexTable, SocketBonusStats, CurrentParseText, CurrentDebugMessages)
			else
				Understood = PawnLookForSingleStat(RegexTable, Stats, CurrentParseText, CurrentDebugMessages)
			end

            if Understood and not UnderstoodAnyLinesYet then
                
                
                UnderstoodAnyLinesYet = true
                HadUnknown = false
                UnknownLines = {}
            end

			if not Understood then
				

				
				local IgnoreLine = false
				for _, ThisPrefix in pairs(PawnSeparatorIgnorePrefixes) do
					if strfind(CurrentParseText, ThisPrefix, 1, true) == 1 then
						
						IgnoreLine = true
						if CurrentDebugMessages then PawnDebugMessage(PawnCore.Color.Blue .. format(PawnLocal.DidntUnderstandMessage, PawnEscapeString(CurrentParseText))) end
						if not Understood and not IgnoreErrors then HadUnknown = true UnknownLines[CurrentParseText] = 1 end
						break
					end
				end

				
				if not IgnoreLine then
					
					
					Understood = true

					local Pos = 1
					local NextPos = 0
					local InnerStatLine
					local InnerUnderstood

					while Pos < strlen(CurrentParseText) do
						for _, ThisSeparator in pairs(PawnSeparators) do
							NextPos = strfind(CurrentParseText, ThisSeparator, Pos, false)
							if NextPos then
								
								InnerStatLine = strsub(CurrentParseText, Pos, NextPos - 1)
								if ThisLineIsSocketBonus then
									InnerUnderstood = PawnLookForSingleStat(RegexTable, SocketBonusStats, InnerStatLine, CurrentDebugMessages)
								else
									InnerUnderstood = PawnLookForSingleStat(RegexTable, Stats, InnerStatLine, CurrentDebugMessages)
								end
								if not InnerUnderstood then
									
									Understood = false
									if CurrentDebugMessages then PawnDebugMessage(PawnCore.Color.Blue .. format(PawnLocal.DidntUnderstandMessage, PawnEscapeString(InnerStatLine))) end
									if not Understood and not IgnoreErrors then HadUnknown = true UnknownLines[InnerStatLine] = 1 end
								end
								
								Pos = NextPos + strlen(ThisSeparator)
								break
							end 
							
						end 
						if (Pos > 1) and (not NextPos) then
							
							
							InnerStatLine = strsub(CurrentParseText, Pos)
							if ThisLineIsSocketBonus then
								InnerUnderstood = PawnLookForSingleStat(RegexTable, SocketBonusStats, InnerStatLine, CurrentDebugMessages)
							else
								InnerUnderstood = PawnLookForSingleStat(RegexTable, Stats, InnerStatLine, CurrentDebugMessages)
							end
							if not InnerUnderstood then
								
								Understood = false
								if CurrentDebugMessages then PawnDebugMessage(PawnCore.Color.Blue .. format(PawnLocal.DidntUnderstandMessage, PawnEscapeString(InnerStatLine))) end
								if not Understood and not IgnoreErrors then HadUnknown = true UnknownLines[InnerStatLine] = 1 end
							end
							break
						elseif not NextPos then
							
							Understood = false
							if CurrentDebugMessages then PawnDebugMessage(PawnCore.Color.Blue .. format(PawnLocal.DidntUnderstandMessage, PawnEscapeString(CurrentParseText))) end
							if not Understood and not IgnoreErrors then HadUnknown = true UnknownLines[CurrentParseText] = 1 end
							break
						end
						
					end 
				end 
			end
		end
	end

	

	if Stats["IsRanged"] and Stats["IsRanged"] > 1 then
		
		
		Stats["IsRanged"] = 1
	end

	if PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenor then
		if Stats["Rap"] then
			
			
			PawnAddStatToTable(Stats, "Ap", Stats["Rap"])
			Stats["Rap"] = nil
		end
	end

	if Stats["IsMainHand"] or Stats["IsOneHand"] or Stats["IsOffHand"] or Stats["IsTwoHand"] or Stats["IsRanged"] then
		
		
		local Min = Stats["MinDamage"]
		if not Min then Min = 0 end
		local Max = Stats["MaxDamage"]
		if not Max then Max = 0 end
		if (Min > 0 or Max > 0) and Stats["Speed"] then
			
			
			PawnAddStatToTable(Stats, "Dps", (Min + Max) / Stats["Speed"] / 2)
		else
			local WeaponStats = 0
			if Stats["MinDamage"] then WeaponStats = WeaponStats + 1 end
			if Stats["MaxDamage"] then WeaponStats = WeaponStats + 1 end
			if Stats["Speed"] then WeaponStats = WeaponStats + 1 end
			-- VgerCore.Assert(WeaponStats == 0 or WeaponStats == 3, "Pawn couldn't read speed and damage stats from " .. ItemName .. " (" .. GetLocale() .. " " .. GetBuildInfo() .. ") and needs an update.")--lnui
		end
	end

	if Stats["IsMainHand"] then
		PawnAddStatToTable(Stats, "MainHandDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "MainHandSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "MainHandMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "MainHandMaxDamage", Stats["MaxDamage"])
		PawnAddStatToTable(Stats, "IsMelee", 1)
		Stats["IsMainHand"] = nil
	end

	if Stats["IsShield"] then
		
		Stats["IsOffHand"] = nil
	end
	if Stats["IsOffHand"] and Stats["Dps"] then
		
		
		
		PawnAddStatToTable(Stats, "OffHandDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "OffHandSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "OffHandMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "OffHandMaxDamage", Stats["MaxDamage"])
		PawnAddStatToTable(Stats, "IsMelee", 1)
	end

	if Stats["IsOneHand"] then
		PawnAddStatToTable(Stats, "OneHandDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "OneHandSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "OneHandMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "OneHandMaxDamage", Stats["MaxDamage"])
		PawnAddStatToTable(Stats, "IsMelee", 1)
		Stats["IsOneHand"] = nil
	end

	if Stats["IsTwoHand"] then
		PawnAddStatToTable(Stats, "TwoHandDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "TwoHandSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "TwoHandMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "TwoHandMaxDamage", Stats["MaxDamage"])
		PawnAddStatToTable(Stats, "IsMelee", 1)
		
		PawnAddStatToTable(Stats, "Is2HAxe", Stats["IsAxe"])
		Stats["IsAxe"] = nil
		PawnAddStatToTable(Stats, "Is2HMace", Stats["IsMace"])
		Stats["IsMace"] = nil
		PawnAddStatToTable(Stats, "Is2HSword", Stats["IsSword"])
		Stats["IsSword"] = nil

		Stats["IsTwoHand"] = nil
	end

	if Stats["IsMelee"] and Stats["IsRanged"] then
		PawnCore.Fail("Pawn determined that " .. ItemName .. " is both a melee and a ranged weapon (" .. GetLocale() .. " " .. GetBuildInfo() .. ").")
	end

	if Stats["IsMelee"] then
		PawnAddStatToTable(Stats, "MeleeDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "MeleeSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "MeleeMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "MeleeMaxDamage", Stats["MaxDamage"])
		Stats["IsMelee"] = nil

		
		local FeralAp = PawnGetFeralAp(Stats["Dps"])
		if FeralAp and FeralAp > 0 then PawnAddStatToTable(Stats, "FeralAp", FeralAp) end
	end

	if Stats["IsRanged"] then
		PawnAddStatToTable(Stats, "RangedDps", Stats["Dps"])
		PawnAddStatToTable(Stats, "RangedSpeed", Stats["Speed"])
		PawnAddStatToTable(Stats, "RangedMinDamage", Stats["MinDamage"])
		PawnAddStatToTable(Stats, "RangedMaxDamage", Stats["MaxDamage"])
		Stats["IsRanged"] = nil
	end

	if Stats["MetaSocket"] then
		
		
		PawnAddStatToTable(Stats, "MetaSocketEffect", Stats["MetaSocket"])
	end

	
	if ItemHasSocketBonus then
		if SocketBonusIsValid then
			
			PawnDebugMessage("   (Including socket bonus stats because requirements were met)")
			PawnAddStatsToTable(Stats, SocketBonusStats)
			SocketBonusStats = {}
		else
			
			if Stats["PrismaticSocket"] or Stats["RedSocket"] or Stats["YellowSocket"] or Stats["BlueSocket"] or Stats["MetaSocket"] or Stats["CogwheelSocket"] or Stats["ShaTouchedSocket"] then
				
				PawnDebugMessage("   (Socket bonus requirements could potentially be met)")
			else
				
				
				PawnDebugMessage("   (Ignoring socket bonus stats since the requirements were not met)")
				SocketBonusStats = {}
			end
		end
	end

	
	local PrettyLink = PawnGetItemLinkFromTooltip(Tooltip)
	if not HadUnknown then UnknownLines = nil end
	return Stats, SocketBonusStats, UnknownLines, PrettyLink
end









function PawnLookForSingleStat(RegexTable, Stats, ThisString, DebugMessages)
	
	
	ThisString = strtrim(ThisString)
	local Count
	for _, Entry in pairs(PawnNormalizationRegexes) do
		
		local Regex, Replacement = unpack(Entry)
		
		ThisString, Count = gsub(ThisString, Regex, Replacement, 1)
		
	end

	
	local Props, Matches = PawnFindStringInRegexTable(ThisString, RegexTable)
	if not Props then
		
		return false
	else
		
		
		local Index = 2
		while true do
			local Stat, Number, Source = Props[Index], tonumber(Props[Index + 1]), Props[Index + 2]
			if not Stat then break end 
			if not Number then Number = 1 end

			if Source == PawnMultipleStatsExtract or Source == PawnSingleStatMultiplier or Source == nil then
				
				local MatchIndex
				if Source == PawnMultipleStatsExtract then
					MatchIndex = math.abs(Number)
				else
					MatchIndex = 1
				end
				local ExtractedValue = Matches[MatchIndex]
				if not ExtractedValue then
					PawnCore.Fail("Didn't extract a value for " .. Stat .. ".  Is the translation missing a # (" .. GetLocale() .. " " .. GetBuildInfo() .. ")?")
					ExtractedValue = 0
				end
				
				
				
				local IsPercentage = NeedsPercentageHack and strfind(Props[1], ")%%", 1, true)
				if Stat ~= "Speed" and not IsPercentage and (PawnLocal.ThousandsSeparator ~= "" or (PawnLocal.ThousandsSeparator == PawnLocal.DecimalSeparator)) then
					
					
					
					
					ExtractedValue = gsub(ExtractedValue, "%" .. PawnLocal.ThousandsSeparator, "")
				end
				if PawnLocal.DecimalSeparator ~= "." then
					
					
					
					ExtractedValue = gsub(ExtractedValue, PawnLocal.DecimalSeparator, ".")
				end
				if Stat == "Speed" then
					
					
					ExtractedValue = gsub(ExtractedValue, ",", ".")
				end
				ExtractedValue = tonumber(ExtractedValue) 
				if Number < 0 then ExtractedValue = -ExtractedValue end
				if Source == PawnSingleStatMultiplier then ExtractedValue = ExtractedValue * Number end
				if DebugMessages then PawnDebugMessage(format(PawnLocal.FoundStatMessage, ExtractedValue, Stat)) end
				PawnAddStatToTable(Stats, Stat, ExtractedValue)
			elseif Source == PawnMultipleStatsFixed then
				
				if DebugMessages then PawnDebugMessage(format(PawnLocal.FoundStatMessage, Number, Stat)) end
				PawnAddStatToTable(Stats, Stat, Number)
			else
				PawnCore.Fail("Incorrect source value of '" .. Source .. "' for regex: " .. Props[1])
			end

			Index = Index + 3
		end
	end

	return true
end








function PawnGetItemNameFromTooltip(TooltipName)
	
	local TooltipTopLine = _G[TooltipName .. "TextLeft1"]
	if not TooltipTopLine then return end
	local ItemName = TooltipTopLine:GetText()
	if (issecretvalue and issecretvalue(ItemName)) or not ItemName or ItemName == "" or ItemName == RETRIEVING_ITEM_INFO then return end

	
	if ItemName == CURRENTLY_EQUIPPED then
		ItemNameLineNumber = 2
		TooltipTopLine = _G[TooltipName .. "TextLeft2"]
		if not TooltipTopLine then return end
		local TopLineName = TooltipTopLine:GetText()
		if (issecretvalue and issecretvalue(TopLineName)) or not TopLineName then return end
		return TopLineName, 2
	end
	return ItemName, 1
end




function PawnAnnotateTooltipLines(TooltipName, Lines)
	
	if not PawnCommon.ShowAsterisks then return end

	if not Lines then return false end
	local Annotated = false
	local Tooltip = _G[TooltipName]
	local LineCount = Tooltip:NumLines()
	for i = 2, LineCount do
		local LeftLine = _G[TooltipName .. "TextLeft" .. i]
		if LeftLine then
			local LeftLineText = LeftLine:GetText()
			if (not issecretvalue or not issecretvalue(LeftLineText)) and Lines[LeftLineText] then
				
				
				
				
				
				
				
				
				
				LeftLine:SetText(LeftLineText .. PawnTooltipAnnotation)
				Annotated = true
			end
		end
	end
	return Annotated
end



function PawnAddStatToTable(Stats, Stat, Amount)
	if not Amount or Amount == 0 then return end
	if Stats[Stat] then
		Stats[Stat] = Stats[Stat] + Amount
	else
		Stats[Stat] = Amount
	end
end


function PawnAddStatsToTable(Dest, Source)
	if not Dest then
		PawnCore.Fail("PawnAddStatsToTable requires a destination table!")
		return
	end
	if not Source then return end
	for Stat, Quantity in pairs(Source) do
		PawnAddStatToTable(Dest, Stat, Quantity)
	end
end










function PawnFindStringInRegexTable(String, RegexTable)
	if (String == nil) or (String == "") or (String == " ") then return {}, {} end
	for _, Entry in pairs(RegexTable) do
		LastRegex = Entry[1]
		LastStat = Entry[2]
		local StartPos, _, m1, m2, m3, m4, m5 = strfind(String, LastRegex)
		if StartPos then return Entry, { m1, m2, m3, m4, m5 } end
	end
	return nil, nil
end














function PawnGetItemValue(Item, ItemLevel, SocketBonus, ScaleName, DebugMessages, NoNormalization, NoReforging)
	
	if (not Item) or (not ScaleName) then return end
	local ScaleOptions = PawnCommon.Scales[ScaleName]
	if not ScaleOptions then return end
	local ScaleValues = ScaleOptions.Values
	if not ScaleValues then return end

	
	local Total = 0
	local TotalSocketValue = 0
	local ProperSocketValue = 0
	local SocketBonusValue = 0
	local IsUnusable
	local ThisValue
	for Stat, Quantity in pairs(Item) do
		ThisValue = ScaleValues[Stat]
		if PawnCore.IsBattleOrLater then
			
			if Stat == "Ap" then
				local StrengthValue = ScaleValues["Strength"] or 0
				local AgilityValue = ScaleValues["Agility"] or 0
				if AgilityValue > StrengthValue then
					Stat = "Agility"
				else
					Stat = "Strength"
				end
				ThisValue = ScaleValues[Stat]
			end
		end
		
		if ThisValue and ThisValue <= PawnIgnoreStatValue then
			Total = 0
			IsUnusable = true
			if DebugMessages then PawnDebugMessage(format(PawnLocal.UnusableStatMessage, Stat)) end
			break
		end
		
		if
			Stat ~= "PrismaticSocket" and
			Stat ~= "RedSocket" and
			Stat ~= "YellowSocket" and
			Stat ~= "BlueSocket" and
			Stat ~= "MetaSocket" and
			Stat ~= "MetaSocketEffect" and
			Stat ~= "CogwheelSocket" and
			Stat ~= "ShaTouchedSocket"
		then
			if ThisValue then
				
				if ScaleValues.SpeedBaseline and (
					Stat == "Speed" or
					Stat == "MeleeSpeed" or
					Stat == "MainHandSpeed" or
					Stat == "OffHandSpeed" or
					Stat == "OneHandSpeed" or
					Stat == "TwoHandSpeed" or
					Stat == "RangedSpeed"
				) then
					
					Quantity = Quantity - ScaleValues.SpeedBaseline
				end
				Total = Total + Quantity * ThisValue
				if DebugMessages then PawnDebugMessage(format(PawnLocal.ValueCalculationMessage, Quantity, Stat, ThisValue, Quantity * ThisValue)) end
			end
		end
	end

	local ThisScaleBestGems = PawnScaleBestGems[ScaleName]
	if not IsUnusable then
		if ThisScaleBestGems then

			local ShouldIncludeSockets = (not PawnCommon.IgnoreGemsWhileLeveling) or (ItemLevel ~= nil and ItemLevel >= PawnMinimumItemLevelToConsiderGems)

			
			if ShouldIncludeSockets and (
				Item.PrismaticSocket or
				Item.RedSocket or
				Item.YellowSocket or
				Item.BlueSocket or
				Item.MetaSocket or
				Item.MetaSocketEffect or
				Item.CogwheelSocket or
				Item.ShaTouchedSocket
			) then

				local GemQualityLevel = PawnGetGemQualityForItem(PawnGemQualityLevels, ItemLevel)
				local MetaGemQualityLevel = PawnGetGemQualityForItem(PawnMetaGemQualityLevels, ItemLevel)
				local CogwheelQualityLevel = PawnGetGemQualityForItem(PawnCogwheelQualityLevels, ItemLevel)
				local CrystalOfFearQualityLevel = PawnGetGemQualityForItem(PawnCrystalOfFearQualityLevels, ItemLevel)

				local SocketValue = function(Stat, QualityLevel)
					if QualityLevel == nil then return 0 end
					local Quantity = Item[Stat]
					if Quantity then
						local ThisValue2 = ThisScaleBestGems[Stat .. "Value"][QualityLevel]
						if ThisValue2 then
							if DebugMessages then PawnDebugMessage(format(PawnLocal.ValueCalculationMessage, Quantity, Stat, ThisValue2, Quantity * ThisValue2)) end
							return Quantity * ThisValue2
						else
							if DebugMessages then PawnDebugMessage("   No known value for " .. Quantity .. " " .. Stat) end
						end
					end
					return 0
				end

				local BasicSocketsCount = (Item.PrismaticSocket or 0) + (Item.RedSocket or 0) + (Item.YellowSocket or 0) + (Item.BlueSocket or 0)

				
				local BestGemName = PawnGetGemListString(ScaleName, true, ItemLevel, "Prismatic")
				local BestGemValue = ThisScaleBestGems["PrismaticSocketValue"][GemQualityLevel] or 0
				local MissocketedValue = BasicSocketsCount * BestGemValue

				
				if SocketBonus then
					for Stat, Quantity in pairs(SocketBonus) do
						ThisValue = ScaleValues[Stat]
						if ThisValue then
							SocketBonusValue = SocketBonusValue + ThisValue * Quantity
							if DebugMessages then PawnDebugMessage(format(PawnLocal.ValueCalculationMessage, Quantity, Stat, ThisValue, Quantity * ThisValue)) end
						end
					end
					if DebugMessages then PawnDebugMessage(format(PawnLocal.SocketBonusValueCalculationMessage, SocketBonusValue)) end
					ProperSocketValue =
						SocketValue("PrismaticSocket", GemQualityLevel) +
						SocketValue("RedSocket", GemQualityLevel) +
						SocketValue("YellowSocket", GemQualityLevel) +
						SocketValue("BlueSocket", GemQualityLevel) +
						SocketBonusValue
				end 

				if MissocketedValue > ProperSocketValue then
					if DebugMessages then PawnDebugMessage(string.format(PawnLocal.MissocketWorthwhileMessage, BestGemName)) end
					TotalSocketValue = MissocketedValue
					SocketBonusValue = 0
				else
					TotalSocketValue = ProperSocketValue
				end

				
				TotalSocketValue = TotalSocketValue + SocketValue("MetaSocket", MetaGemQualityLevel)
				ThisValue = ScaleValues.MetaSocketEffect
				if ThisValue then
					Stat = "MetaSocketEffect"
					Quantity = Item[Stat]
					if Quantity then
						TotalSocketValue = TotalSocketValue + Quantity * ThisValue
						if DebugMessages then PawnDebugMessage(format(PawnLocal.ValueCalculationMessage, Quantity, Stat, ThisValue, Quantity * ThisValue)) end
					end
				end

				
				TotalSocketValue = TotalSocketValue + SocketValue("CogwheelSocket", CogwheelQualityLevel)

				
				TotalSocketValue = TotalSocketValue + SocketValue("ShaTouchedSocket", CrystalOfFearQualityLevel)

				Total = Total + TotalSocketValue
			end 

		else
			
			
			PawnCore.Assert(NoNormalization, "Item value calculation will be incomplete because we don't have best gem data and thus can't calculate values for sockets. /console scriptErrors 1 can help discover why.")
		end
	end

	
	if (not IsUnusable) and (not NoNormalization) and PawnScaleTotals[ScaleName] and PawnScaleTotals[ScaleName] > 0 then
		if ScaleOptions.NormalizationFactor and ScaleOptions.NormalizationFactor > 0 then
			if DebugMessages then PawnDebugMessage(format(PawnLocal.NormalizationMessage, PawnScaleTotals[ScaleName])) end
			Total = ScaleOptions.NormalizationFactor * Total / PawnScaleTotals[ScaleName]
		end
	end

	
	if PawnCore.ReforgingExists then
		if (not IsUnusable) and (not NoReforging) and (ItemLevel and ItemLevel >= 200) then
			local ReforgePotential = PawnFindOptimalReforgingCore(ScaleName, ScaleOptions, ScaleValues, Item, true)
			if ReforgePotential and ReforgePotential > 0 then
				if DebugMessages then PawnDebugMessage(format("   ---- Reforge item to gain +%g", ReforgePotential)) end
				Total = Total + ReforgePotential
			end
		end
	end

	if DebugMessages then PawnDebugMessage(format(PawnLocal.TotalValueMessage, Total)) end

	return Total, TotalSocketValue, SocketBonusValue
end




function PawnGetGemListString(ScaleName, ListAll, ItemLevel, Color)
	Color = Color or "Prismatic"
	local Gems = PawnScaleBestGems[ScaleName]
	if Gems and Gems[Color .. "Socket"] then
		local GemQuality = PawnGetGemQualityForItem(PawnGemQualityLevels, ItemLevel)
		local GemTable = Gems[Color .. "Socket"][GemQuality]

		if ListAll or (Color == "Prismatic" and #GemTable > 2) then
			local GemList
			local Separator
			if ListAll then Separator = "\n" else Separator = ", " end
			for _, GemInfo in pairs(GemTable) do
				local ThisGemName
				local Item = PawnGetGemData(GemInfo)
				if Item and Item.Name then
					ThisGemName = Item.Name
				else
					GemList = nil
					break
				end
				if GemList then
					GemList = GemList .. (Separator .. ThisGemName)
				else
					GemList = ThisGemName
				end
			end
			if GemList then return GemList end
		end
		if #GemTable == 1 then
			
			
			local Item = PawnGetGemData(GemTable[1])
			if Item and Item.Name then
				return Item.Name
			end
		elseif #GemTable == 2 then
			
			local Item = PawnGetGemData(GemTable[1])
			if Item and Item.Name then
				local ItemName1 = Item.Name
				Item = PawnGetGemData(GemTable[2])
				if Item and Item.Name then
					return format(PawnLocal.GemList2, ItemName1, Item.Name)
				end
			end
		elseif Color == "Red" or Color == "Yellow" or Color == "Blue" then
			
			return _G[strupper(Color) .. "_GEM"], true
		end
	end

	
	return "?", true
end


function PawnGetHyperlinkTarget(Hyperlink)
	
	local _, _, Target = strfind(Hyperlink, "^|c%x%x%x%x%x%x%x%x|H(.-)|")
	if not Target then
		
		_, _, Target = strfind(Hyperlink, "^|cn[^:]+:|H(.-)|")
	end
	if not Target then
		
		_, _, Target = strfind(Hyperlink, "^|H(.-)|")
	end
	
	if not Target then Target = Hyperlink end
	return Target
end



function PawnGetHyperlinkType(Hyperlink)
	local _, _, LinkType = strfind(PawnGetHyperlinkTarget(Hyperlink), "^(.-):")
	return LinkType
end


function PawnGetItemIDFromLink(ItemLink)
	local Pos, _, ItemID = strfind(PawnGetHyperlinkTarget(ItemLink), "^item:(%-?%d+):?")
	if Pos then return tonumber(ItemID) else return nil end
end




function PawnUnenchantItemLink(ItemLink, EvenIfNotEnchanted)
	
	
	
	
	local Target = PawnGetHyperlinkTarget(ItemLink)
	local Pos, _, ItemID, EnchantID, GemID1, GemID2, GemID3, GemID4, EverythingElse = strfind(Target, "^item:(%-?%d+):?(%d*):?(%d*):?(%d*):?(%d*):?(%d*):?(.*)")

	
	if not Pos then return nil end

	if
		EvenIfNotEnchanted or
		(EnchantID ~= "0" and EnchantID ~= "" and EnchantID ~= nil) or
		(GemID1 ~= "0" and GemID1 ~= "" and GemID1 ~= nil) or
		(GemID2 ~= "0" and GemID2 ~= "" and GemID2 ~= nil) or
		(GemID3 ~= "0" and GemID3 ~= "" and GemID3 ~= nil) or
		(GemID4 ~= "0" and GemID4 ~= "" and GemID4 ~= nil)
	then
		
		if EverythingElse then
			return "item:" .. ItemID .. "::::::" .. EverythingElse
		else
			return "item:" .. ItemID
		end
	else
		
		return nil
	end
end


function PawnGetItemIDsForDisplay(ItemLink, Formatted)
	local Pos, _, ItemID, MoreInfo = strfind(ItemLink, "^|cn[^:]+:|Hitem:(%-?%d+)([^|]+)|")
	if not Pos then
		Pos, _, ItemID, MoreInfo = strfind(ItemLink, "^|%x+|Hitem:(%-?%d+)([^|]+)|")
	if not Pos then
		Pos, _, ItemID, MoreInfo = strfind(ItemLink, "^item:(%-?%d+)(:?.*)")
		if not Pos then return end
		end
	end

	if MoreInfo then
		
		Pos = strlen(MoreInfo)
		while Pos >= 1 and strsub(MoreInfo, Pos, Pos) == ":" do Pos = Pos - 1 end
		MoreInfo = strsub(MoreInfo, 1, Pos)
		Pos = strlen(MoreInfo)
		while Pos >= 2 and strsub(MoreInfo, Pos - 1, Pos) == ":0" do Pos = Pos - 2 end
		MoreInfo = strsub(MoreInfo, 1, Pos)
		
		local ColonsAndLevel = "::::::::" .. UnitLevel("player")
		Pos = strlen(MoreInfo) - strlen(ColonsAndLevel)
		if strsub(MoreInfo, Pos) == ColonsAndLevel then MoreInfo = strsub(MoreInfo, 1, Pos) end
	end

	if Formatted == nil then Formatted = true end

	if MoreInfo and MoreInfo ~= "" then
		if Formatted then
			return ItemID .. PawnCore.Color.Silver .. MoreInfo .. "|r"
		else
			return "item:" .. ItemID .. MoreInfo
		end
	else
		if Formatted then
			return ItemID
		else
			return "item:" .. ItemID
		end
	end
end







function PawnParseScaleTag(ScaleTag)
	
	local Pos, _, Version, Name, ValuesString = strfind(ScaleTag, "^%s*%(%s*Pawn%s*:%s*v(%d+)%s*:%s*\"([^\"]+)\"%s*:%s*(.+)%s*%)%s*$")
	Version = tonumber(Version)
	if (not Pos) or (not Version) or (not Name) or (Name == "") or (not ValuesString) or (ValuesString == "") then return end
	if Version > PawnCurrentScaleVersion then return end

	
	local Values = {}
	local SpecID
	local function SplitStatValuePair(Pair)
		local Pos2, _, Stat, Value = strfind(Pair, "^%s*([%a%d]+)%s*=%s*(%-?[%d%.a-zA-Z]+)%s*,$")
		if Stat == "Class" then
			Value = PawnGetClassIDFromName(Value)
		elseif Stat == "Spec" then
			SpecID = Value 
		elseif Value == "X" or Value == "x" then
			Value = PawnIgnoreStatValue
		else
			Value = tonumber(Value)
		end
		if Pos2 and Stat and (Stat ~= "") and Value then
			Values[Stat] = Value
		end
	end
	
	gsub(ValuesString .. ",", "[^,]*,", SplitStatValuePair)
	if SpecID and Values.Class then
		Values.Spec = PawnGetSpecIDFromName(Values.Class, SpecID)
	end

	
	return Name, Values
end

local ClassNameToIDMap =
{
	["WARRIOR"] = 1, ["PALADIN"] = 2, ["HUNTER"] = 3, ["ROGUE"] = 4, ["PRIEST"] = 5, ["DEATHKNIGHT"] = 6, ["SHAMAN"] = 7, ["MAGE"] = 8, ["WARLOCK"] = 9, ["MONK"] = 10, ["DRUID"] = 11, ["DEMONHUNTER"] = 12, ["EVOKER"] = 13,
}
local SpecNameToIDMap =
{
	[1] = { ARMS = 1, FURY = 2, PROTECTION = 3 },
	[2] = { HOLY = 1, PROTECTION = 2, RETRIBUTION = 3 },
	[3] = { BEASTMASTERY = 1, MARKSMANSHIP = 2, SURVIVAL = 3 },
	[4] = { ASSASSINATION = 1, OUTLAW = 2, SUBTLETY = 3 },
	[5] = { DISCIPLINE = 1, HOLY = 2, SHADOW = 3 },
	[6] = { BLOOD = 1, FROST = 2, UNHOLY = 3 },
	[7] = { ELEMENTAL = 1, ENHANCEMENT = 2, RESTORATION = 3 },
	[8] = { ARCANE = 1, FIRE = 2, FROST = 3 },
	[9] = { AFFLICTION = 1, DEMONOLOGY = 2, DESTRUCTION = 3 },
	[10] = { BREWMASTER = 1, MISTWEAVER = 2, WINDWALKER = 3 },
	[11] = { BALANCE = 1, FERAL = 2, GUARDIAN = 3, RESTORATION = 4 },
	[12] = { HAVOC = 1, VENGEANCE = 2, DEVOURER = 3 },
	[13] = { DEVASTATION = 1, PRESERVATION = 2, AUGMENTATION = 3 },
}
local ClassIDToEnglishNameMap =
{
	[1] = "Warrior", [2] = "Paladin", [3] = "Hunter", [4] = "Rogue", [5] = "Priest", [6] = "DeathKnight", [7] = "Shaman", [8] = "Mage", [9] = "Warlock", [10] = "Monk", [11] = "Druid", [12] = "DemonHunter", [13] = "Evoker",
}
local SpecIDToEnglishNameMap =
{
	[1] = { [1] = "Arms", [2] = "Fury", [3] = "Protection" },
	[2] = { [1] = "Holy", [2] = "Protection", [3] = "Retribution" },
	[3] = { [1] = "BeastMastery", [2] = "Marksmanship", [3] = "Survival" },
	[4] = { [1] = "Assassination", [2] = "Outlaw", [3] = "Subtlety" },
	[5] = { [1] = "Discipline", [2] = "Holy", [3] = "Shadow" },
	[6] = { [1] = "Blood", [2] = "Frost", [3] = "Unholy" },
	[7] = { [1] = "Elemental", [2] = "Enhancement", [3] = "Restoration" },
	[8] = { [1] = "Arcane", [2] = "Fire", [3] = "Frost" },
	[9] = { [1] = "Affliction", [2] = "Demonology", [3] = "Destruction" },
	[10] = { [1] = "Brewmaster", [2] = "Mistweaver", [3] = "Windwalker" },
	[11] = { [1] = "Balance", [2] = "Feral", [3] = "Guardian", [4] = "Restoration" },
	[12] = { [1] = "Havoc", [2] = "Vengeance", [3] = "Devourer" },
	[13] = { [1] = "Devastation", [2] = "Preservation", [3] = "Augmentation" },
}


function PawnGetClassIDFromName(Name)
	local ClassID = ClassNameToIDMap[string.upper(Name)]
	if ClassID then return ClassID end

	
	ClassID = tonumber(Name)
	if ClassID and ClassIDToEnglishNameMap[ClassID] then return ClassID end 

	return nil
end


function PawnGetSpecIDFromName(ClassID, Name)
	local SpecTable = SpecNameToIDMap[ClassID]
	if not SpecTable then return end
	local SpecID = SpecTable[string.upper(Name)]
	if SpecID then return SpecID end

	
	SpecID = tonumber(Name)
	if SpecID and SpecIDToEnglishNameMap[ClassID][SpecID] then return SpecID end 

	return nil
end


function PawnGetEnglishClassNameFromID(ClassID)
	return ClassIDToEnglishNameMap[ClassID]
end


function PawnGetEnglishSpecNameFromID(ClassID, SpecID)
	local SpecTable = SpecIDToEnglishNameMap[ClassID]
	if not SpecTable then return end
	return SpecTable[SpecID]
end


function PawnCorrectScaleErrors(ScaleName)
	local ThisScaleOptions = PawnCommon.Scales[ScaleName]
	if not ThisScaleOptions then return end
	local ThisScale = ThisScaleOptions.Values
	if not ThisScale then
		ThisScale = { }
		ThisScaleOptions.Values = ThisScale
	end

	
	ThisScaleOptions.UpgradesFollowSpecialization = nil

	
	if ThisScaleOptions.PerCharacterOptions == nil then ThisScaleOptions.PerCharacterOptions = {} end
	if ThisScaleOptions.PerCharacterOptions[PawnPlayerFullName] == nil then ThisScaleOptions.PerCharacterOptions[PawnPlayerFullName] = {} end

	
	PawnReplaceStat(ThisScale, "Resilience", "ResilienceRating")

	
	PawnReplaceStat(ThisScale, "MeleeDPS", "MeleeDps")
	PawnReplaceStat(ThisScale, "RangedDPS", "RangedDps")
	PawnReplaceStat(ThisScale, "MainHandDPS", "MainHandDps")
	PawnReplaceStat(ThisScale, "OffHandDPS", "OffHandDps")
	PawnReplaceStat(ThisScale, "OneHandDPS", "OneHandDps")
	PawnReplaceStat(ThisScale, "TwoHandDPS", "TwoHandDps")

	
	ThisScaleOptions.SmartGemSocketing = nil
	ThisScaleOptions.SmartMetaGemSocketing = nil
	ThisScaleOptions.GemQualityLevel = nil
	ThisScaleOptions.MetaGemQualityLevel = nil
	ThisScaleOptions.CogwheelQualityLevel = nil
	ThisScale.PrismaticSocket = nil
	ThisScale.RedSocket = nil
	ThisScale.YellowSocket = nil
	ThisScale.BlueSocket = nil
	ThisScale.CogwheelSocket = nil
	ThisScale.ShaTouchedSocket = nil
	ThisScale.ColorlessSocket = nil
	ThisScale.MetaSocket = nil

	
	ThisScale.Mana = nil
	ThisScale.Health = nil
	ThisScale.BaseArmor = nil
	ThisScale.BonusArmor = nil
	ThisScale.Multistrike = nil

	
	if not (PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm) then
		ThisScale.SpellPenetration = nil
		ThisScale.IsRelic = nil
	end
	if not (PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists) then
		ThisScale.ExpertiseRating = nil
		ThisScale.HitRating = nil
		ThisScale.SpellHitRating = nil
	end
	if not (PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists) then
		ThisScale.ResilienceRating = nil
	end
	if not (PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenor) then
		ThisScale.SpellPower = nil
	end

	
	if ThisScale.Stamina == PawnIgnoreStatValue then ThisScale.Stamina = nil end
	if ThisScale.Strength == PawnIgnoreStatValue then ThisScale.Strength = nil end
	if ThisScale.Agility == PawnIgnoreStatValue then ThisScale.Agility = nil end
	if ThisScale.Intellect == PawnIgnoreStatValue then ThisScale.Intellect = nil end

	
	
	if ThisScaleOptions.Role == true or ThisScaleOptions.Role == false then ThisScaleOptions.Role = nil end

	
	ThisScale.Corruption = nil

	
	ThisScale.DominationSocket = nil

	
	
	if PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater then
		PawnCombineStats(ThisScale, "SpellPower", "SpellDamage")
		PawnCombineStats(ThisScale, "SpellPower", "Healing")
	end
	if PawnCore.IsForever or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater then
		PawnCombineStats(ThisScale, "HitRating", "SpellHitRating")
		PawnCombineStats(ThisScale, "CritRating", "SpellCritRating")
		PawnCombineStats(ThisScale, "HasteRating", "SpellHasteRating")
	end

	
	if PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater then
		PawnCombineStats(ThisScale, "Ap", "Rap")
	end
end


function PawnReplaceStat(ThisScale, OldStat, NewStat)
	if ThisScale[OldStat] then
		if not ThisScale[NewStat] then ThisScale[NewStat] = ThisScale[OldStat] end
		ThisScale[OldStat] = nil
	end
end



function PawnCombineStats(ThisScale, PrimaryStat, SecondaryStat)
	if ThisScale[SecondaryStat] then
		if ThisScale[PrimaryStat] and ThisScale[PrimaryStat] > ThisScale[SecondaryStat] then
			
		else
			
			ThisScale[PrimaryStat] = ThisScale[SecondaryStat]
		end
		
		ThisScale[SecondaryStat] = nil
	end
end













function PawnToggleTooltipIcons()
	PawnAttachIconToTooltip(ItemRefTooltip)
	PawnAttachIconToTooltip(ShoppingTooltip1, true)
	PawnAttachIconToTooltip(ShoppingTooltip2, true)

	
	PawnAttachIconToTooltip(ItemRefTooltip2)
	PawnAttachIconToTooltip(ItemRefTooltip3)
	PawnAttachIconToTooltip(ItemRefTooltip4)
	PawnAttachIconToTooltip(ItemRefTooltip5)

	
	PawnAttachIconToTooltip(ComparisonTooltip1, true)
	PawnAttachIconToTooltip(ComparisonTooltip2, true)
end




function PawnAttachIconToTooltip(Tooltip, AttachAbove, ItemLink)
	
	if not Tooltip then return end

	
	local TextureName
	if PawnCommon.ShowTooltipIcons then
		
		if not ItemLink then
			ItemLink = PawnGetItemLinkFromTooltip(Tooltip)
		end
		if ItemLink then
			TextureName = C_Item.GetItemIconByID(ItemLink)
		end
	end

	
	
	local IconFrame = Tooltip.PawnIconFrame
	if not TextureName then
		if IconFrame then
			IconFrame:Hide()
			IconFrame.PawnIconTexture = nil
			Tooltip.PawnIconFrame = nil
		end
		return
	end

	
	if not IconFrame then
		IconFrame = CreateFrame("Frame", nil, Tooltip)
		Tooltip.PawnIconFrame = IconFrame
		IconFrame:SetWidth(37)
		IconFrame:SetHeight(37)

		local IconTexture = IconFrame:CreateTexture(nil, "BACKGROUND")
		IconTexture:SetTexture(TextureName)
		IconTexture:SetAllPoints(IconFrame)
		IconFrame.PawnIconTexture = IconTexture
	else
		
		IconFrame.PawnIconTexture:SetTexture(TextureName)
	end

	
	if AttachAbove then
		IconFrame:SetPoint("BOTTOMLEFT", Tooltip, "TOPLEFT", 2, -2)
	else
		IconFrame:SetPoint("TOPRIGHT", Tooltip, "TOPLEFT", 2, -2)
	end
	IconFrame:Show()

	return IconFrame
end


function PawnHideTooltipIcon(TooltipName)
	
	local Tooltip = _G[TooltipName]
	if not Tooltip then return end

	
	local IconFrame = Tooltip.PawnIconFrame
	if not IconFrame then return end

	
	IconFrame:Hide()
	IconFrame.PawnIconTexture = nil
	Tooltip.PawnIconFrame = nil
end



function PawnColoredStringCompare(a, b)
	return strlower(strsub(a, 11)) < strlower(strsub(b, 11))
end


function PawnItemValueCompare(a, b)
	return strlower(a[4]) < strlower(b[4])
end



function PawnGetSlotsForItemType(ItemEquipLoc)
	if (not ItemEquipLoc) or (ItemEquipLoc == "") then return end
	return PawnItemEquipLocToSlot1[ItemEquipLoc], PawnItemEquipLocToSlot2[ItemEquipLoc]
end




function PawnGetGemQualityForItem(GemQualityLevels, ItemLevel)
	if not GemQualityLevels or #GemQualityLevels == 0 then return nil end
	if not ItemLevel then return GemQualityLevels[1][1] end

	local GemLevel
	for _, GemQualityData in pairs(GemQualityLevels) do
		GemLevel = GemQualityData[1]
		if ItemLevel >= GemLevel then return GemLevel end
	end
	-- VgerCore.Fail("Pawn couldn't find the right gems to use for an item of level " .. tostring(ItemLevel) .. " (WoW " .. GetBuildInfo() .. ").")--lnui
	return GemLevel
end


function PawnGetFeralAp(Dps)

	
	
	
	if not PawnCore.IsWrath then return 0 end

	if not Dps then return 0 end
	local FeralAp = math.floor((Dps - 54.8) * 14)
	if FeralAp < 0 then
		return 0
	else
		return FeralAp
	end

end










function PawnFindBestGems(ScaleName, GemTable, RedOnly, YellowOnly, BlueOnly)
	local BestScore = 0
	local BestItems = { }

	
	local ThisGem
	for _, GemData in pairs(GemTable) do
		ThisGem = PawnGetGemData(GemData)
		if ThisGem then
			if ((not RedOnly) or GemData.R) and ((not YellowOnly) or GemData.Y) and ((not BlueOnly) or GemData.B) then
				local ThisValue = PawnGetItemValue(ThisGem.UnenchantedStats, ThisGem.Level, nil, ScaleName, false, true, true)
				if ThisValue and ThisValue > BestScore then
					
					BestScore = ThisValue
					wipe(BestItems)
					tinsert(BestItems, ThisGem)
				elseif ThisValue and ThisValue == BestScore then
					
					tinsert(BestItems, ThisGem)
				end
			end
		else
			PawnCore.Fail("Failed to get information about gem " .. GemData.ID)
		end
	end

	
	sort(BestItems, PawnItemComparer)

	
	if PawnCommon.Debug then
		PawnCore.Message("=== Best gems for " .. PawnGetScaleLocalizedName(ScaleName) .. ": ===")
		for _, ThisGemDbg in pairs(BestItems) do
			PawnCore.Message("  " .. ThisGemDbg.Link)
		end
		PawnCore.Message(" --> Score: " .. tostring(BestScore))
	end

	
	return BestScore, BestItems

end




function PawnRefreshCachedItem(Item)
	if not Item then
		PawnCore.Fail("PawnRefreshCachedItem requires an item table.")
		return false
	end

	
	local ItemName, _, _, _, _, _, _, _, _, ItemTexture = C_Item.GetItemInfo(Item.ID)
	if not ItemName then
		
		return false
	end

	
	Item.Name = ItemName
	Item.Texture = ItemTexture
	return true
end

















function PawnIsItemAnUpgrade(Item, DoNotRescan)

	
	if Item and type(Item) ~= "table" then
		PawnCore.Fail("Item must be a table of item stats, not '" .. type(Item) .. "'.")
		return
	end
	
	local CompareUsingItemLevelOnly = (Item.Rarity == 6)
	local InvType = Item.InvType
	if not InvType or InvType == "" or InvType == "INVTYPE_BAG" or InvType == "INVTYPE_QUIVER" or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BODY" or ((not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_THROWN" or InvType == "INVTYPE_AMMO" or InvType == "INVTYPE_RELIC")) then return nil end
	local SkipScoreBasedUpgrades = InvType == "INVTYPE_TRINKET" or PawnGetSlotsForItemType(InvType) == nil
	local UnenchantedItemLink, NeedsEnhancements = PawnUnenchantItemLink(Item.Link, true)
	PawnCore.Assert(UnenchantedItemLink ~= nil, "PawnIsItemAnUpgrade failed to get an item link for item " .. tostring(Item.ID))

	if InvType == "INVTYPE_WEAPON" or InvType == "INVTYPE_WEAPONMAINHAND" or InvType == "INVTYPE_WEAPONOFFHAND" or InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" or InvType == "INVTYPE_2HWEAPON" or InvType == "INVTYPE_RANGED" then
		
		
		local MainWeaponLink = GetInventoryItemLink("player", INVSLOT_MAINHAND) or GetInventoryItemLink("player", INVSLOT_OFFHAND)
		if MainWeaponLink then
			local MainWeapon = PawnGetItemData(MainWeaponLink)
			if MainWeapon then
				if MainWeapon.Rarity == 6 then
					
					if InvType == "INVTYPE_WEAPON" or InvType == "INVTYPE_WEAPONMAINHAND" or InvType == "INVTYPE_WEAPONOFFHAND" or InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" or InvType == "INVTYPE_2HWEAPON" then
						
						if Item.Rarity == 6 then
							SkipScoreBasedUpgrades = true
						end
						
						CompareUsingItemLevelOnly = true
					end
				elseif MainWeapon.InvType == "INVTYPE_2HWEAPON" then
					
					if InvType == "INVTYPE_WEAPON" or InvType == "INVTYPE_WEAPONMAINHAND" or InvType == "INVTYPE_WEAPONOFFHAND" or InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" then SkipScoreBasedUpgrades = true end
				else
					
					if InvType == "INVTYPE_2HWEAPON" then SkipScoreBasedUpgrades = true end
				end
			end
		end
	end 

	local _
	local UpgradeTable, BestItemTable, SecondBestItemTable
	if not SkipScoreBasedUpgrades then
		for ScaleName, Scale in pairs(PawnCommon.Scales) do
			InvType = Item.InvType 

			if PawnIsScaleVisible(ScaleName) and not
				(Scale.DoNotShow1HUpgrades and (InvType == "INVTYPE_WEAPON" or InvType == "INVTYPE_WEAPONMAINHAND" or InvType == "INVTYPE_WEAPONOFFHAND" or InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE")) and not
				(Scale.DoNotShow2HUpgrades and InvType == "INVTYPE_2HWEAPON") and
				(PawnIsArmorBestTypeForPlayer(Item))
			then
				
				local CharacterOptions = Scale.PerCharacterOptions[PawnPlayerFullName]
				if not CharacterOptions then
					PawnCore.Fail("PerCharacterOptions should be initialized before using PawnIsItemAnUpgrade.")
					return nil
				end
				if PawnOptions.UpgradeTracking and not CharacterOptions.BestItems then
					if DoNotRescan then return nil end
					
					PawnFindBestItems(ScaleName)
				end

				local InvType2
				local TwoSlotsForThisItemType = (InvType == "INVTYPE_FINGER")
				if InvType == "INVTYPE_WEAPON" then
					
					
					if PawnOptions.UpgradeTracking then InvType = "INVTYPE_WEAPONMAINHAND" end
					if Scale.Values.IsOffHand == nil or Scale.Values.IsOffHand > PawnIgnoreStatValue then
						
						
						if PawnOptions.UpgradeTracking then InvType2 = "INVTYPE_WEAPONOFFHAND" end
						TwoSlotsForThisItemType = true
					end
				elseif InvType == "INVTYPE_ROBE" then
					
					InvType = "INVTYPE_CHEST"
				elseif InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" then
					
					InvType = "INVTYPE_WEAPONOFFHAND"
				end
				
				
				
				
				
				local ThisValue
				local NewTableEntry

				while InvType do
					local BestData
					if PawnOptions.UpgradeTracking and not CompareUsingItemLevelOnly then
						BestData = CharacterOptions.BestItems[InvType]
					else
						
						local Slot1, Slot2, Item1, Item2, SlotHadItem1, SlotHadItem2, ItemLink1, ItemLink2, Value1, Value2
						Slot1 = PawnItemEquipLocToSlot1[InvType]
						if Slot1 then Item1, SlotHadItem1 = PawnGetItemDataForInventorySlot(Slot1, true) end
						if SlotHadItem1 and not Item1 then return end 
						if Item1 then ItemLink1 = PawnUnenchantItemLink(Item1.Link, true) end
						if not TwoSlotsForThisItemType and ItemLink1 and UnenchantedItemLink == ItemLink1 then return end 
						if TwoSlotsForThisItemType then Slot2 = PawnItemEquipLocToSlot2[InvType] end 
						if Slot2 then Item2, SlotHadItem2 = PawnGetItemDataForInventorySlot(Slot2, true) end
						if SlotHadItem2 and not Item2 then return end 
						if Item2 then ItemLink2 = PawnUnenchantItemLink(Item2.Link, true) end
						if not TwoSlotsForThisItemType and Item2 and ItemLink2 and UnenchantedItemLink == PawnUnenchantItemLink(Item2.Link, true) then return end
						PawnCore.Assert(Value1 == nil and Value2 == nil, "Where's the value coming from?")
						if CompareUsingItemLevelOnly then
							if Item1 then Value1 = Item1.Level end
							if Item2 then Value2 = Item2.Level end
						else
							if Item1 then
								if PawnNeverShowUpgradesFor[Item1.ID] then
									Value1 = PawnInfinity
								else
									_, Value1 = PawnGetSingleValueFromItem(Item1, ScaleName)
								end
							end
							if Item2 then
								if PawnNeverShowUpgradesFor[Item2.ID] then
									Value2 = PawnInfinity
								else
									_, Value2 = PawnGetSingleValueFromItem(Item2, ScaleName)
								end
							end
						end

						if Value1 and Value2 then
							if Value1 >= Value2 then
								BestData = { Value1, ItemLink1, PawnGetMaxLevelItemIsUsefulHeirloom(Item1), Value2, ItemLink2, PawnGetMaxLevelItemIsUsefulHeirloom(Item2) }
							else
								BestData = { Value2, ItemLink2, PawnGetMaxLevelItemIsUsefulHeirloom(Item2), Value1, ItemLink1, PawnGetMaxLevelItemIsUsefulHeirloom(Item1) }
							end
						elseif TwoSlotsForThisItemType then
							
						elseif Value1 and not Value2 then
							BestData = { Value1, ItemLink1, PawnGetMaxLevelItemIsUsefulHeirloom(Item1) }
						elseif Value2 and not Value1 then
							BestData = { Value2, ItemLink2, PawnGetMaxLevelItemIsUsefulHeirloom(Item2) }
						end
					end 

					if BestData then
						
						
						
						
						
						local BestValue, BestItem
						if BestData[4] == nil or BestData[4] == 0 then
							BestValue = BestData[1]
							BestItem = BestData[2]
						else
							BestValue = BestData[4]
							BestItem = BestData[5]
						end
						if BestValue then
							if not ThisValue then
								if CompareUsingItemLevelOnly then
									ThisValue = Item.Level
								else
									_, ThisValue = PawnGetSingleValueFromItem(Item, ScaleName)
								end
							end

							if UnenchantedItemLink == BestData[2] and not (Item.InvType == "INVTYPE_WEAPON" and InvType == "INVTYPE_WEAPONOFFHAND") then
								
								
								
								NewTableEntry = nil
								if BestItemTable == nil then BestItemTable = { [ScaleName] = true } else BestItemTable[ScaleName] = true end
								break
							elseif UnenchantedItemLink == BestData[5] or UnenchantedItemLink == BestData[2] then
								
								NewTableEntry = nil
								if SecondBestItemTable == nil then SecondBestItemTable = { [ScaleName] = true } else SecondBestItemTable[ScaleName] = true end
								break
							elseif TwoSlotsForThisItemType and BestData[4] == nil then
								
								NewTableEntry = { ScaleName = ScaleName, LocalizedScaleName = Scale.LocalizedName or ScaleName, PercentUpgrade = PawnBigUpgradeThreshold }
							elseif ThisValue > BestValue * 1.005 then
								
								
								local Difference = ThisValue - BestValue
								local PercentUpgrade
								if CompareUsingItemLevelOnly then
									if Item.CanEquip then
										PercentUpgrade = PawnBigUpgradeThreshold
									end
								else
									PercentUpgrade = Difference / (BestValue + PawnEpsilon) 
								end
								if NewTableEntry then
									
									if PercentUpgrade > NewTableEntry.PercentUpgrade then
										NewTableEntry.PercentUpgrade = PercentUpgrade
										NewTableEntry.ExistingItemLink = BestItem
									end
								else
									if PercentUpgrade then
										NewTableEntry = { ScaleName = ScaleName, LocalizedScaleName = Scale.LocalizedName or ScaleName, PercentUpgrade = PercentUpgrade, ExistingItemLink = BestItem }
									end
								end
							end
						end
					else
						
						
						if not ThisValue then _, ThisValue = PawnGetSingleValueFromItem(Item, ScaleName) end
						if ThisValue and ThisValue > 0 then
							NewTableEntry = { ScaleName = ScaleName, LocalizedScaleName = Scale.LocalizedName or ScaleName, PercentUpgrade = PawnBigUpgradeThreshold }
						end
					end

					
					InvType = InvType2
					InvType2 = nil
				end 

				if NewTableEntry then
					if not UpgradeTable then UpgradeTable = { } end
					tinsert(UpgradeTable, NewTableEntry)
				end

			end 
		end 
	end 

	if UpgradeTable then sort(UpgradeTable, PawnLocalizedScaleNameComparer) end

	local ItemLevelIncrease
	if PawnCommon.ShowItemLevelUpgrades then
		ItemLevelIncrease = PawnIsItemAnItemLevelUpgrade(Item)
	end

	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	

	return UpgradeTable, ItemLevelIncrease, BestItemTable, SecondBestItemTable, NeedsEnhancements
end


function PawnLocalizedScaleNameComparer(a, b)
	if not b then return a end
	if not a then return b end
	return strlower(a.LocalizedScaleName) < strlower(b.LocalizedScaleName)
end


function PawnInvalidateBestItems()
	for ScaleName, _ in pairs(PawnCommon.Scales) do
		PawnInvalidateBestItemsForScale(ScaleName)
	end
end


function PawnInvalidateBestItemsForScale(ScaleName)
	local Scale = PawnCommon.Scales[ScaleName]
	if not Scale then
		PawnCore.Fail("PawnInvalidateBestItemsForScale: ScaleName must be the name of an existing scale.")
		return
	end
	for _, CharacterOptions in pairs(Scale.PerCharacterOptions) do
		CharacterOptions.BestItems = nil
	end
end


function PawnCheckInventoryForUpgrades()
	for ScaleName, _ in pairs(PawnCommon.Scales) do
		PawnFindBestItems(ScaleName, true)
	end
	for Slot = 1, 18 do
		PawnAddItemToLevelTracker(PawnGetItemDataForInventorySlot(Slot))
	end
end




function PawnFindBestItems(ScaleName, InventoryOnly)
	local Scale = PawnCommon.Scales[ScaleName]
	if not Scale then
		PawnCore.Fail("PawnFindBestItems: ScaleName must be the name of an existing scale.")
		return
	end
	local CharacterOptions = Scale.PerCharacterOptions[PawnPlayerFullName]
	if not CharacterOptions then
		PawnCore.Fail("PerCharacterOptions should be initialized before using PawnFindBestItems on that scale.")
		return
	end

	if not CharacterOptions.Visible then
		
		
		CharacterOptions.BestItems = nil
		return
	end

	
	if not PawnOptions.UpgradeTracking then return end

	local OldCacheSize = PawnItemCacheMaxSize
	PawnItemCacheMaxSize = 1000 

	
	
	local BestItems = CharacterOptions.BestItems
	if not BestItems then
		BestItems = { }
		InventoryOnly = false 
		CharacterOptions.BestItems = BestItems
	end
	
	
	


	
	
	
	local function CheckItem(ScaleNameIn, BestItemsIn, Item, PreviousItemLink)
		
		
		if not Item then return end
		
		
		
		if Item.Rarity == 6 then return end
		local InvType = Item.InvType
		if not InvType or InvType == "" or InvType == "INVTYPE_TRINKET" or InvType == "INVTYPE_BAG" or InvType == "INVTYPE_QUIVER" or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BODY" then return end
		local _, Value = PawnGetSingleValueFromItem(Item, ScaleNameIn)
		if Value <= 0 then return end
		if PawnNeverShowUpgradesFor[Item.ID] then return end
		local UnenchantedItemLink = PawnUnenchantItemLink(Item.Link, true)
		PawnCore.Assert(UnenchantedItemLink ~= nil, "PawnFindBestItems's CheckItem lambda failed to get an item link for item " .. tostring(Item.ID))

		
		if InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" then
			InvType = "INVTYPE_WEAPONOFFHAND"
		elseif InvType == "INVTYPE_ROBE" then
			InvType = "INVTYPE_CHEST"
		elseif ((not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_RANGED" or InvType == "INVTYPE_RANGEDRIGHT")) then
			
			InvType = "INVTYPE_WEAPONMAINHAND"
		end

		
		local BestOfType = BestItemsIn[InvType]
		if BestOfType == nil or BestOfType[1] == nil or Value > (BestOfType[1] + PawnEpsilon) then
			
			if BestOfType == nil then
				BestOfType = { }
				BestItemsIn[InvType] = BestOfType
			end
			if InvType == "INVTYPE_FINGER" or InvType == "INVTYPE_WEAPON" then
				
				BestOfType[4] = BestOfType[1]
				BestOfType[5] = BestOfType[2]
				BestOfType[6] = BestOfType[3]
			end
			BestOfType[1] = Value
			BestOfType[2] = UnenchantedItemLink
			BestOfType[3] = PawnGetMaxLevelItemIsUsefulHeirloom(Item)
			return true
		elseif
			
			(InvType == "INVTYPE_FINGER" or InvType == "INVTYPE_WEAPON") and
			
			
			(BestOfType[4] == nil or Value > (BestOfType[4] + PawnEpsilon)) and
			
			
			
			(UnenchantedItemLink == PreviousItemLink or UnenchantedItemLink ~= BestOfType[2])
		then
			
			BestOfType[4] = Value
			BestOfType[5] = UnenchantedItemLink
			BestOfType[6] = PawnGetMaxLevelItemIsUsefulHeirloom(Item)
			return true
		end
		return false
	end
	

	
	local PreviousItemLink
	for Slot = 1, 18 do if Slot ~= 4 and Slot ~= 13 and Slot ~= 14 then 
		local Item = PawnGetItemDataForInventorySlot(Slot, true, "player")
		if Item then
			CheckItem(ScaleName, BestItems, Item, PreviousItemLink)
			PreviousItemLink = PawnUnenchantItemLink(Item.Link, true)
		end
	end end

	
	if not InventoryOnly and PawnCore.EquipmentSetsExist then
		for _, i in pairs(C_EquipmentSet.GetEquipmentSetIDs()) do
			local _, _, EquipmentSetID = C_EquipmentSet.GetEquipmentSetInfo(i)
			local ItemLocations = C_EquipmentSet.GetItemLocations(EquipmentSetID)
			PreviousItemLink = nil
			for Slot = 1, 18 do if Slot ~= 4 and Slot ~= 13 and Slot ~= 14 then
				local Location = ItemLocations[Slot]
				if Location and Location > 1 then
					
					local ItemLink
					local LocationData
					if EquipmentManager_GetLocationData then
						
						LocationData = EquipmentManager_GetLocationData(Location)
					else
						
						LocationData = {}
						if PawnCore.IsWrath then
							
							LocationData.isPlayer, LocationData.isBank, LocationData.isBags, _, LocationData.slot, LocationData.bag = EquipmentManager_UnpackLocation(Location)
						else
							LocationData.isPlayer, LocationData.isBank, LocationData.isBags, LocationData.slot, LocationData.bag = EquipmentManager_UnpackLocation(Location)
						end
					end
					if LocationData.isPlayer then
						ItemLink = GetInventoryItemLink("player", LocationData.slot)
					else 
						if C_Container and C_Container.GetContainerItemLink then
							ItemLink = C_Container.GetContainerItemLink(LocationData.bag, LocationData.slot)
						else
							ItemLink = GetContainerItemLink(LocationData.bag, LocationData.slot)
						end
					end

					
					if ItemLink then
						local Item = PawnGetItemData(PawnUnenchantItemLink(ItemLink, true))
						CheckItem(ScaleName, BestItems, Item, PreviousItemLink)
						if Item then PreviousItemLink = PawnUnenchantItemLink(Item.Link, true) end
					end
				end
			end end
			wipe(ItemLocations)
		end
	end

	
	
	PawnAssignOneHandedBestItems(Scale, BestItems)

	
	
	
	
	
	
	
	
	
	
	
	
	
	
	

	
	PawnItemCacheMaxSize = OldCacheSize
end


function PawnAssignOneHandedBestItems(Scale, BestItems)
	
	local BestMH, BestOH, Best1H, SecondBest1H = 0, 0, 0, 0
	if BestItems.INVTYPE_WEAPONMAINHAND then BestMH = BestItems.INVTYPE_WEAPONMAINHAND[1] or 0 end
	if BestItems.INVTYPE_WEAPONOFFHAND then BestOH = BestItems.INVTYPE_WEAPONOFFHAND[1] or 0 end
	if BestItems.INVTYPE_WEAPON then
		
		
		
		if BestItems.INVTYPE_WEAPONMAINHAND and BestItems.INVTYPE_WEAPONMAINHAND[2] == BestItems.INVTYPE_WEAPON[2] then
			BestItems.INVTYPE_WEAPON[1] = BestItems.INVTYPE_WEAPON[4]
			BestItems.INVTYPE_WEAPON[2] = BestItems.INVTYPE_WEAPON[5]
			BestItems.INVTYPE_WEAPON[3] = BestItems.INVTYPE_WEAPON[6]
			BestItems.INVTYPE_WEAPON[4] = nil
			BestItems.INVTYPE_WEAPON[5] = nil
			BestItems.INVTYPE_WEAPON[6] = nil
		elseif BestItems.INVTYPE_WEAPONMAINHAND and BestItems.INVTYPE_WEAPONMAINHAND[2] == BestItems.INVTYPE_WEAPON[5] then
			BestItems.INVTYPE_WEAPON[4] = nil
			BestItems.INVTYPE_WEAPON[5] = nil
			BestItems.INVTYPE_WEAPON[6] = nil
		end
		if BestItems.INVTYPE_WEAPONOFFHAND and BestItems.INVTYPE_WEAPONOFFHAND[2] == BestItems.INVTYPE_WEAPON[2] then
			BestItems.INVTYPE_WEAPON[1] = BestItems.INVTYPE_WEAPON[4]
			BestItems.INVTYPE_WEAPON[2] = BestItems.INVTYPE_WEAPON[5]
			BestItems.INVTYPE_WEAPON[3] = BestItems.INVTYPE_WEAPON[6]
			BestItems.INVTYPE_WEAPON[4] = nil
			BestItems.INVTYPE_WEAPON[5] = nil
			BestItems.INVTYPE_WEAPON[6] = nil
		elseif BestItems.INVTYPE_WEAPONOFFHAND and BestItems.INVTYPE_WEAPONOFFHAND[2] == BestItems.INVTYPE_WEAPON[5] then
			BestItems.INVTYPE_WEAPON[4] = nil
			BestItems.INVTYPE_WEAPON[5] = nil
			BestItems.INVTYPE_WEAPON[6] = nil
		end

		Best1H = BestItems.INVTYPE_WEAPON[1] or 0
		SecondBest1H = BestItems.INVTYPE_WEAPON[4] or 0
	end

	
	
	
	local CanUseOH = (Scale.Values.IsOffHand == nil or Scale.Values.IsOffHand > PawnIgnoreStatValue)
	
	if		CanUseOH and
			(Best1H + SecondBest1H) >= (Best1H + BestOH) and
			(Best1H + SecondBest1H) >= (BestMH + Best1H) and
			(Best1H + SecondBest1H) >= (BestMH + BestOH)
	then
		
		if BestItems.INVTYPE_WEAPON and BestItems.INVTYPE_WEAPON[1] then
			BestItems.INVTYPE_WEAPONMAINHAND = { BestItems.INVTYPE_WEAPON[1], BestItems.INVTYPE_WEAPON[2], BestItems.INVTYPE_WEAPON[3] }
		else
			BestItems.INVTYPE_WEAPONMAINHAND = nil
		end
		if BestItems.INVTYPE_WEAPON and BestItems.INVTYPE_WEAPON[4] then
			BestItems.INVTYPE_WEAPONOFFHAND = { BestItems.INVTYPE_WEAPON[4], BestItems.INVTYPE_WEAPON[5], BestItems.INVTYPE_WEAPON[6] }
		else
			BestItems.INVTYPE_WEAPONOFFHAND = nil
		end
	elseif	CanUseOH and
			((Best1H + BestOH) >= (Best1H + SecondBest1H) and
			(Best1H + BestOH) >= (BestMH + Best1H) and
			(Best1H + BestOH) >= (BestMH + BestOH))
		or ((not CanUseOH) and
			(Best1H + BestOH) >= (BestMH + BestOH))
	then
		
		if BestItems.INVTYPE_WEAPON and BestItems.INVTYPE_WEAPON[1] then
			BestItems.INVTYPE_WEAPONMAINHAND = { BestItems.INVTYPE_WEAPON[1], BestItems.INVTYPE_WEAPON[2], BestItems.INVTYPE_WEAPON[3] }
		else
			BestItems.INVTYPE_WEAPONMAINHAND = nil
		end
	elseif	CanUseOH and
			(BestMH + Best1H) >= (Best1H + SecondBest1H) and
			(BestMH + Best1H) >= (Best1H + BestOH) and
			(BestMH + Best1H) >= (BestMH + BestOH)
	then
		
		if BestItems.INVTYPE_WEAPON and BestItems.INVTYPE_WEAPON[1] then
			BestItems.INVTYPE_WEAPONOFFHAND = { BestItems.INVTYPE_WEAPON[1], BestItems.INVTYPE_WEAPON[2], BestItems.INVTYPE_WEAPON[3] }
		else
			BestItems.INVTYPE_WEAPONOFFHAND = nil
		end
	else
		
	end
	BestItems.INVTYPE_WEAPON = nil
end


function PawnItemComparer(a, b)
	if not b then return a end
	if not a then return b end
	return a.Name < b.Name
end


PawnOnInventoryChanged = PawnCore.Throttle(.250, function()
	
	if not PawnIsInitialized then return end
	if not PawnScaleProvidersInitialized then return end
	
	
	if InCombatLockdown() then return end

	PawnCheckInventoryForUpgrades()
	PawnResetBags()
end)



function PawnOnItemLost(ItemLink)
	if not ItemLink then return end
	ItemLink = PawnUnenchantItemLink(ItemLink, true)
	if not ItemLink then return end 
	local _, _, _, _, _, _, _, _, InvType = C_Item.GetItemInfo(ItemLink)
	if not InvType or InvType == "" or InvType == "INVTYPE_TRINKET" or InvType == "INVTYPE_BAG" or InvType == "INVTYPE_QUIVER" or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BODY" then return end
	if InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" then
		InvType = "INVTYPE_WEAPONOFFHAND"
	elseif InvType == "INVTYPE_ROBE" then
		InvType = "INVTYPE_CHEST"
	elseif ((not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_RANGED" or InvType == "INVTYPE_RANGEDRIGHT")) then
		
		InvType = "INVTYPE_WEAPONMAINHAND"
	end
	local InvType2
	if InvType == "INVTYPE_WEAPON" then
		InvType = "INVTYPE_WEAPONMAINHAND"
		InvType2 = "INVTYPE_WEAPONOFFHAND"
	end

	local RemovedFromAnyScale = false
	for _, Scale in pairs(PawnCommon.Scales) do
		local CharacterOptions = Scale.PerCharacterOptions[PawnPlayerFullName]
		if CharacterOptions then
			local BestItems = CharacterOptions.BestItems
			if BestItems then
				local RemovedItem = false
				
				local ItemsForSlot = BestItems[InvType]
				if ItemsForSlot and (ItemsForSlot[2] == ItemLink or ItemsForSlot[5] == ItemLink) then
					RemovedItem = true
				elseif InvType2 then
					ItemsForSlot = BestItems[InvType2]
					if ItemsForSlot and (ItemsForSlot[2] == ItemLink or ItemsForSlot[5] == ItemLink) then
						RemovedItem = true
					end
				end
				
				if RemovedItem then
					
					CharacterOptions.BestItems = nil
					RemovedFromAnyScale = true
				end
			end
		end
	end
	if RemovedFromAnyScale then
		PawnResetBags()
	end

	for Slot = 1, 18 do
		if PawnOptions.ItemLevels[Slot] and PawnOptions.ItemLevels[Slot].Link == ItemLink then
			if PawnCommon.ShowSlotDebugInfo then
				PawnCore.Message(ItemLink .. " was destroyed but it was your best in slot " .. Slot .. ", so clearing.")
			end
			PawnOptions.ItemLevels[Slot] = nil
		end
	end
end


function PawnOnItemLocked(arg1, arg2)
	local ItemLink
	if arg2 == nil then
		ItemLink = GetInventoryItemLink("player", arg1)
	else
		if C_Container and C_Container.GetContainerItemLink then
			ItemLink = C_Container.GetContainerItemLink(arg1, arg2)
		else
			ItemLink = GetContainerItemLink(arg1, arg2)
		end
	end
	if ItemLink then
		PawnLastCursorItemLink = PawnUnenchantItemLink(ItemLink, true)
	else
		PawnLastCursorItemLink = nil
	end
end












function PawnFindInterestingItems(List)
	local HighestValue, HighestValueInfo = 0, nil
	local DoNotVendor

	for _, Info in pairs(List) do
		if Info.Item.InvType == "INVTYPE_TRINKET" or (Info.Item.ID and (IsArtifactRelicItem and IsArtifactRelicItem(Info.Item.ID))) then
			Info.Result = "trinket"
		end
		local UpgradeInfo, ItemLevelIncrease = PawnIsItemAnUpgrade(Info.Item)
		if Info.Usable and (UpgradeInfo or (PawnCommon.ShowItemLevelUpgrades and ItemLevelIncrease)) then
			
			Info.Result = "upgrade"
			
			if Info.RewardType == "choice" then DoNotVendor = true end
		elseif Info.RewardType == "choice" and (Info.Item.InvType == "INVTYPE_TRINKET" or (Info.Item.ID and (IsArtifactRelicItem and IsArtifactRelicItem(Info.Item.ID)))) then
			
			DoNotVendor = true
		elseif (not DoNotVendor) and Info.RewardType == "choice" then
			
			
			if Info.Item.Link then
				local _, _, _, _, _, _, _, _, _, _, Value = C_Item.GetItemInfo(Info.Item.Link)
				if Value and Value > HighestValue then
					HighestValue = Value
					HighestValueInfo = Info
				end
			end
		end
	end

	if (not DoNotVendor) and HighestValueInfo then
		HighestValueInfo.Result = "vendor"
	end

	return List
end



function PawnIsArmorBestTypeForPlayer(Item)
	local Stats = Item.UnenchantedStats
	if not Stats then return false end
	
	if (not Stats.IsCloth) and (not Stats.IsLeather) and (not Stats.IsMail) and (not Stats.IsPlate) then return true end
	
	local Level = UnitLevel("player")
	local IsLevelForBestArmorType = Level >= PawnBestArmorMinimumLevel
	local IsLevelForSpecialization = PawnArmorSpecializationLevel ~= nil and Level >= PawnArmorSpecializationLevel
	
	local _, Class = UnitClass("player")
	if Class == "MAGE" or Class == "PRIEST" or Class == "WARLOCK" then
		if Stats.IsCloth then return true else return false end
	elseif Class == "DRUID" or Class == "ROGUE" or Class == "MONK" or Class == "DEMONHUNTER" then
		if IsLevelForSpecialization then
			if Stats.IsLeather then return true else return false end
		elseif Stats.IsLeather or Stats.IsCloth then
			return true
		else
			return false
		end
	elseif Class == "HUNTER" or Class == "SHAMAN" or Class == "EVOKER" then
		if IsLevelForSpecialization then
			if Stats.IsMail then return true else return false end
		elseif Stats.IsLeather or Stats.IsCloth then
			return true
		elseif IsLevelForBestArmorType and Stats.IsMail then
			return true
		else
			return false
		end
	elseif Class == "DEATHKNIGHT" or Class == "PALADIN" or Class == "WARRIOR" then
		if IsLevelForSpecialization then
			if Stats.IsPlate then return true else return false end
		elseif Stats.IsPlate then
			return IsLevelForBestArmorType
		else
			return true
		end
	end
	PawnCore.Fail("Tell Vger that PawnIsArmorBestTypeForPlayer needs to be updated for " .. tostring(Class) .. ".")
end













function PawnFindOptimalReforging(Item, ScaleName, NoInstructions)
	if not PawnCore.ReforgingExists then return end
	
	if not Item.Level or Item.Level < 200 then return end
	local InvType = Item.InvType
	if InvType == "nil" or InvType == "" or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BAG" then return end

	local Scale = PawnCommon.Scales[ScaleName]
	local Values = Scale.Values
	local Stats = Item.UnenchantedStats
	if not Stats then return end

	return PawnFindOptimalReforgingCore(ScaleName, Scale, Values, Stats, NoInstructions)
end



function PawnFindOptimalReforgingCore(ScaleName, Scale, Values, Stats, NoInstructions)
	
	local ReforgeTo
	if not NoInstructions then ReforgeTo = { } end
	local BestValue = 0
	for _, Stat in pairs(PawnReforgeableStats) do
		if not Stats[Stat] then
			local Value = Values[Stat]
			
			if Value and Value > BestValue then
				
				if not NoInstructions then
					wipe(ReforgeTo)
					tinsert(ReforgeTo, PawnStatFriendlyNames[Stat])
				end
				BestValue = Value
			elseif Value == BestValue then
				
				if not NoInstructions then
					tinsert(ReforgeTo, PawnStatFriendlyNames[Stat])
				end
			end
		end
	end
	if BestValue == 0 or (ReforgeTo and #ReforgeTo == #PawnReforgeableStats) then
		if not NoInstructions then
			return 0, PawnLocal.UI.ReforgeInstructionsNoReforge, false
		else
			return 0
		end
	end
	
	
	local ReforgeFrom = { }	
	local BestReforgeDelta = 0
	local SuggestedCappedStat = false
	for _, Stat in pairs(PawnReforgeableStats) do
		local Value = Values[Stat]
		if not Value or Value < 0 then Value = 0 end 
		local Quantity = Stats[Stat]
		if Quantity and Value < BestValue then
			if Quantity then
				local ReforgeQuantity = floor(Quantity * .4)
				if ReforgeQuantity > 0 then
					local StatDelta = ReforgeQuantity * (BestValue - Value)
					if StatDelta > BestReforgeDelta then
						
						if not NoInstructions then
							SuggestedCappedStat = (Stat == "HitRating" or Stat == "ExpertiseRating")
							wipe(ReforgeFrom)
							tinsert(ReforgeFrom, format("%d %s", ReforgeQuantity, PawnStatFriendlyNames[Stat]))
						end
						BestReforgeDelta = StatDelta
					elseif StatDelta == BestReforgeDelta then
						
						if not NoInstructions then
							SuggestedCappedStat = SuggestedCappedStat or (Stat == "HitRating" or Stat == "ExpertiseRating")
							tinsert(ReforgeFrom, format("%d %s", ReforgeQuantity, PawnStatFriendlyNames[Stat]))
						end
					end
				end
			end
		end
	end
	if BestReforgeDelta == 0 then
		if not NoInstructions then
			return 0, PawnLocal.UI.ReforgeInstructionsNoReforge, false
		else
			return 0
		end
	end

	
	if Scale.NormalizationFactor and Scale.NormalizationFactor > 0 and PawnScaleTotals[ScaleName] then
		BestReforgeDelta = Scale.NormalizationFactor * BestReforgeDelta / PawnScaleTotals[ScaleName]
	end

	
	local ReforgeString
	if not NoInstructions then
		ReforgeString = format(PawnLocal.UI.ReforgeInstructions, PawnConcatenateWithConjunction(ReforgeFrom, PawnLocal.Or), PawnConcatenateWithConjunction(ReforgeTo, PawnLocal.Or))
	end

	return BestReforgeDelta, ReforgeString, SuggestedCappedStat
end


function PawnConcatenateWithConjunction(Table, Conjunction)
	local Size = #Table
	if Conjunction == nil then Conjunction = "" end
	if Size == 0 then
		return ""
	elseif Size == 1 then
		return Table[1]
	elseif Size == 2 then
		return Table[1] .. " " .. Conjunction .. Table[2]
	else
		local Concatenated = ""
		local Index = 1
		for _, Item in ipairs(Table) do
			if Index == Size then
				Concatenated = Concatenated .. Conjunction .. Item
			else
				Concatenated = Concatenated .. Item .. ", "
			end
			Index = Index + 1
		end
		return Concatenated
	end
end




function PawnGetMaxLevelItemIsUsefulHeirloom(Item)
	if Item.Rarity == 6 then
		
		return 49
	
	
	
	
	else
		
		return 0
	end
end

function PawnIsItemAnArtifact(Item)
	if Item and Item.Rarity and Item.Rarity == 6 then return true else return false end
end

function PawnOnSpecChanged()
	if not PawnIsReady() then return end

	
	if not PawnOptions.AutoSelectScales then return end

	local _, _, ClassID = UnitClass("player")
	local SpecID = GetSpecialization and GetSpecialization() or GetPrimaryTalentTree()
	
	if SpecID == nil or SpecID == 5 then
		SpecID = PawnNewbieSpec[ClassID]
	end

	
	
	
	
	local LastEnabledScaleName, MadeChanges
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		local IsVisible = PawnIsScaleVisible(ScaleName)
		if Scale.ClassID == ClassID and Scale.SpecID == SpecID and Scale.Provider ~= nil then
			if not IsVisible then
				PawnSetScaleVisible(ScaleName, true)
				LastEnabledScaleName = ScaleName
				MadeChanges = true
			end
		else
			if IsVisible then
				PawnSetScaleVisible(ScaleName, false)
				MadeChanges = true
			end
		end
	end
	if MadeChanges then
		
		PawnClearCache()
		PawnInvalidateBestItems()
		PawnResetBags()

		PawnUICurrentScale = nil 
		PawnUIFrame_ScaleSelector_Refresh()
		PawnUI_SelectScale(PawnUICurrentScale)
	end
end

function PawnEnableAllScalesForClass()
	local _, _, ClassID = UnitClass("player")
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		PawnSetScaleVisible(ScaleName, Scale.ClassID == ClassID)
	end
	PawnUIFrame_ScaleSelector_Refresh()
end



function PawnFindScaleForSpec(ClassID, SpecID)
	if not ClassID then return nil end

	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if Scale.ClassID == ClassID and (SpecID == nil or Scale.SpecID == SpecID) and Scale.Provider then return ScaleName end
	end

	return nil
end


function PawnOnArtifactUpdated()
	
	if not PawnOptions then return nil end

	
	local ArtifactItemID, _, ArtifactName = C_ArtifactUI.GetArtifactInfo()
	if not ArtifactItemID then return end
	
	
	
	ArtifactName = C_ArtifactUI.GetArtifactArtInfo().titleName or ArtifactName

	local Artifacts = PawnOptions.Artifacts
	if not Artifacts then
		Artifacts = {}
		PawnOptions.Artifacts = Artifacts
	end
	local ThisArtifact = Artifacts[ArtifactItemID]
	if not ThisArtifact then
		ThisArtifact = { Relics = {} }
		Artifacts[ArtifactItemID] = ThisArtifact
	end

	ThisArtifact.Name = ArtifactName

	local NumRelicSlots = C_ArtifactUI.GetNumRelicSlots() or 0
	for RelicIndex = 1, NumRelicSlots do
		local _, _, _, ThisRelicItemLink = C_ArtifactUI.GetRelicInfo(RelicIndex)
		local LockedReason = C_ArtifactUI.GetRelicLockedReason(RelicIndex)

		if LockedReason == nil then
			
			local ThisRelic = ThisArtifact.Relics[RelicIndex]
			if not ThisRelic then
				ThisRelic = {}
				ThisArtifact.Relics[RelicIndex] = ThisRelic
			end
			ThisRelic.Type = C_ArtifactUI.GetRelicSlotType(RelicIndex)
			if ThisRelicItemLink then
				
				local RelicItemLevel = PawnGetItemLevelIncreaseProvidedByRelic(ThisRelicItemLink)
				ThisRelic.ItemLevel = RelicItemLevel
			end
			
			
		else
			
			ThisArtifact.Relics[RelicIndex] = nil
		end

	end
end






local PawnTempRelicTable = {}
function PawnGetItemLevelIncreaseProvidedByRelic(ItemLink)
	local Parts = PawnTempRelicTable
	wipe(Parts)

	PawnGetItemLinkParts(ItemLink, Parts)
	
	local NumParts = #Parts
	if NumParts >= 14 then
		
		local NumBonusIDs = Parts[13]
		local ScalingLevelIndex = 13 + NumBonusIDs + 1
		if NumParts >= ScalingLevelIndex then
			local ScalingLevel = Parts[ScalingLevelIndex]
			if ScalingLevel >= 98 and ScalingLevel <= 110 then
				Parts[9] = ScalingLevel
				ItemLink = PawnGetItemLinkFromParts(Parts)
			else
				
				-- VgerCore.Assert(ScalingLevel == 0, "Relic level adjustment may have done the wrong thing: changing from " .. tostring(Parts[9]) .. " to " .. tostring(ScalingLevel) .. " due to NumBonusIDs = " .. NumBonusIDs)--lnui
			end
		end
	end

	local Stats = Parts
	wipe(Stats)
	Stats = C_Item.GetItemStats(ItemLink, Stats)
	return Stats.RELIC_ITEM_LEVEL_INCREASE
end

function PawnGetItemLinkParts(ItemLink, ReusableTable)
   local Parts = ReusableTable or {}
   for Match in gmatch(ItemLink, ":(%-?%d*)") do
	  if strlen(Match) == 0 then
		 tinsert(Parts, 0)
	  else
		 tinsert(Parts, tonumber(Match))
	  end
   end
   return Parts
end

function PawnGetItemLinkFromParts(Parts)
	return "item:" .. table.concat(Parts, ":")
end

function PawnPrintArtifactDebugInfo()
	PawnCore.Message(" ")
	PawnCore.Message("Pawn knows about these artifacts:")
	for _, Artifact in pairs(PawnOptions.Artifacts) do
		PawnCore.Message(ITEM_QUALITY_COLORS[LE_ITEM_QUALITY_ARTIFACT].hex .. Artifact.Name .. "|r:")
		for RelicIndex = 1, 3 do
			local ThisRelic = Artifact.Relics[RelicIndex]
			if ThisRelic then
				local ContentsString = "  Slot " .. RelicIndex .. ": " .. tostring(ThisRelic.Type) .. ", "
				if ThisRelic.ItemLevel then
					ContentsString = ContentsString .. "+" .. ThisRelic.ItemLevel .. " item levels"
				else
					ContentsString = ContentsString .. "empty"
				end
				PawnCore.Message(ContentsString)
			end
		end
	end
end

function PawnGetRelicUpgradeInfo(RelicItemLink)
	
	if not PawnOptions.Artifacts then return end

	local RelicItemID = C_Item.GetItemInfoInstant(RelicItemLink)
	local _, _, RelicType = C_ArtifactUI.GetRelicInfoByItemID(RelicItemID)
	if not RelicType then return end
	local RelicItemLevel = PawnGetItemLevelIncreaseProvidedByRelic(RelicItemLink)
	if not RelicItemLevel then return end

	local UpgradeInfo
	for _, Artifact in pairs(PawnOptions.Artifacts) do
		local BestRelicItemLevelUpgrade = 0
		for RelicIndex, SlottedRelic in pairs(Artifact.Relics) do
			if PawnCommon.Debug then
				PawnCore.Message(Artifact.Name .. " slot " .. RelicIndex .. ": " .. SlottedRelic.Type .. " +" .. tostring(SlottedRelic.ItemLevel))
			end
			if RelicType == SlottedRelic.Type then
				local ThisRelicItemLevelUpgrade = RelicItemLevel - (SlottedRelic.ItemLevel or 0)
				if PawnCommon.Debug then
					PawnCore.Message("   Increase found: " .. ThisRelicItemLevelUpgrade)
				end
				if ThisRelicItemLevelUpgrade > BestRelicItemLevelUpgrade then BestRelicItemLevelUpgrade = ThisRelicItemLevelUpgrade end
			end
		end
		if BestRelicItemLevelUpgrade > 0 then
			
			if not UpgradeInfo then UpgradeInfo = {} end
			UpgradeInfo[Artifact.Name] = { ItemLevelIncrease = BestRelicItemLevelUpgrade }
		end
	end

	return UpgradeInfo
end

function PawnAddRelicUpgradesToTooltip(TooltipName, UpgradeInfo)
	if not UpgradeInfo then return end
	local Tooltip = _G[TooltipName]
	if not Tooltip then
		PawnCore.Fail("Unable to update tooltip " .. tostring(TooltipName) .. " with relic upgrade info because we couldn't find it")
		return
	end

	local Lines = Tooltip:NumLines()
	for i = 1, Lines do
		local LeftLine = _G[TooltipName .. "TextLeft" .. i]
		local ArtifactName = LeftLine:GetText()
		if (issecretvalue and issecretvalue(ArtifactName)) then return end

		local ArtifactUpgradeInfo = UpgradeInfo[ArtifactName]
		if ArtifactUpgradeInfo then
			if PawnCommon.AlignNumbersRight then
				local RightLine = _G[TooltipName .. "TextRight" .. i]
				RightLine:SetText(format(PawnLocal.TooltipRelicUpgradeAnnotation, "", ArtifactUpgradeInfo.ItemLevelIncrease, ""))
				RightLine:Show()
			else
				LeftLine:SetText(format(PawnLocal.TooltipRelicUpgradeAnnotation, tostring(ArtifactName) .. ":", ArtifactUpgradeInfo.ItemLevelIncrease, ""))
			end
		end
	end
end

function PawnAddItemToLevelTracker(Item)
	
	
	
	
	
	
	
	
	
	
	
	
	

	if not Item then
		return
	end

	local Slot1, Slot2 = PawnGetSlotsForItemType(Item.InvType)
	if not Slot1 then return end
	if not Item.Level then return end

	if not PawnOptions.ItemLevels then
		PawnOptions.ItemLevels = {}
	end

	
	local Known1 = PawnOptions.ItemLevels[Slot1]
	if Known1 and Item.Link == Known1.Link then return end
	local Known2 = PawnOptions.ItemLevels[Slot2]
	if Known2 and Item.Link == Known2.Link then return end

	
	local PutNewItemInSlot
	if not Known1 then
		
		PutNewItemInSlot = Slot1
	elseif Item.Level > Known1.Level then
		
		
		local BumpSlot = Known1.AlsoFitsIn
		if BumpSlot and (PawnOptions.ItemLevels[BumpSlot] == nil or Known1.Level > PawnOptions.ItemLevels[BumpSlot].Level) then
			
			if PawnCommon.ShowSlotDebugInfo then
				PawnCore.Message("Bumping " .. Known1.Link .. " down from slot " .. Slot1 .. " to " .. Known1.AlsoFitsIn .. ".")
			end
			PawnOptions.ItemLevels[BumpSlot] = Known1
			PawnOptions.ItemLevels[BumpSlot].AlsoFitsIn = Slot1
		end
		
		PutNewItemInSlot = Slot1
	elseif Slot2 and not Known2 then
		PutNewItemInSlot = Slot2
	elseif Slot2 and Item.Level > Known2.Level then
		
		
		local BumpSlot = Known2.AlsoFitsIn
		if BumpSlot and (PawnOptions.ItemLevels[BumpSlot] == nil or Known2.Level > PawnOptions.ItemLevels[BumpSlot].Level) then
			
			if PawnCommon.ShowSlotDebugInfo then
				PawnCore.Message("Bumping " .. Known2.Link .. " up from slot " .. Slot2 .. " to " .. Known2.AlsoFitsIn .. ".")
			end
			PawnOptions.ItemLevels[BumpSlot] = Known2
			PawnOptions.ItemLevels[BumpSlot].AlsoFitsIn = Slot2
		end
		
		PutNewItemInSlot = Slot2
	end

	if PutNewItemInSlot then
		if PawnCommon.ShowSlotDebugInfo then
			PawnCore.Message(Item.Link .. " is now your best item in slot " .. PutNewItemInSlot .. ".")
		end
		local AlsoFitsIn
		if PutNewItemInSlot == Slot1 and Slot2 ~= nil then
			AlsoFitsIn = Slot2
		elseif PutNewItemInSlot == Slot2 then
			AlsoFitsIn = Slot1
		end
		PawnOptions.ItemLevels[PutNewItemInSlot] = { Link = Item.Link, ID = PawnGetItemIDFromLink(Item.Link), Level = Item.Level, AlsoFitsIn = AlsoFitsIn }

		if PawnCommon.ShowSlotDebugInfo then
			PawnShowSlotDebugInfo()
		end
	end
end

function PawnShowSlotDebugInfo()
	if not PawnOptions.ItemLevels then return end
	local BestItemsDebugInfo = "Best items: "
	for Slot = 1, 18 do
		if PawnOptions.ItemLevels[Slot] then
			BestItemsDebugInfo = BestItemsDebugInfo .. tostring(PawnOptions.ItemLevels[Slot].Link) .. "=" .. PawnOptions.ItemLevels[Slot].Level .. " "
		end
	end
	PawnCore.Message(BestItemsDebugInfo)
end


function PawnIsItemAnItemLevelUpgrade(Item)
	if not Item or not Item.Level or not PawnOptions.ItemLevels then return end
	if not Item.CanEquip then return end

	local Slot1, Slot2 = PawnGetSlotsForItemType(Item.InvType)

	if (Slot1 and PawnOptions.ItemLevels[Slot1] and Item.Link == PawnOptions.ItemLevels[Slot1].Link) or (Slot2 and PawnOptions.ItemLevels[Slot2] and Item.Link == PawnOptions.ItemLevels[Slot2].Link) then
		
		return
	end

	local Difference
	if Slot1 and PawnOptions.ItemLevels[Slot1] and Item.Level > PawnOptions.ItemLevels[Slot1].Level then
		Difference = Item.Level - PawnOptions.ItemLevels[Slot1].Level
	end
	if Slot2 and PawnOptions.ItemLevels[Slot2] and Item.Level > PawnOptions.ItemLevels[Slot2].Level + (Difference or 0) then
		Difference = Item.Level - PawnOptions.ItemLevels[Slot2].Level
	end
	return Difference
end




function PawnIsPlayingWith(TargetName, TargetRealm)
	
	if UnitName("player") == TargetName then return false end

	
	local IsOnTargetRealm = GetRealmName() == TargetRealm

	
	if IsInRaid() then
	   local TargetNameAndRealm = IsOnTargetRealm and TargetName or (TargetName .. "-" .. TargetRealm)
	   for i = 1, GetNumGroupMembers() do
		  local Name = GetRaidRosterInfo(i)
		  if Name == TargetNameAndRealm then return true, ("raid" .. i) end
	   end
	else
	   for i = 1, GetNumSubgroupMembers() do
		  local Name, Realm = UnitName("party" .. i)
		  if Name == TargetName and ((Realm == TargetRealm) or (Realm == nil and IsOnTargetRealm)) then return true, ("party" .. i) end
	   end
	end

	
	return false

 end

 
 
 function PawnShowPlayingWithVgerEasterEgg(Test)
	
	local UnitID
	if Test then
		UnitID = "player"
	else
		if not PawnCore.IsMidnightOrLater then return end
		if PawnCommon.HasPlayedWithVger then return end
		local Show
		Show, UnitID = PawnIsPlayingWith("Vger", "Azjol-Nerub")
		if not Show then return end
	end

	

	TalkingHeadFrame:Reset("Hello! I created your favorite addon Pawn. Looks like we're playing together, so feel free to say hi, and have a great day!", "Vger")
	TalkingHeadFrame.MainFrame.Model:SetUnit(UnitID)
	TalkingHeadFrame:FadeinFrames()
	TalkingHeadFrame:Show()
	TalkingHeadFrame.MainFrame.Model:RefreshCamera()
	Model_ApplyUICamera(TalkingHeadFrame.MainFrame.Model, 105) 
	TalkingHeadFrame.MainFrame.Model:SetAnimation(60) 
	PlaySoundFile(1884981, "DIALOG") 

	C_Timer.After(15, function() TalkingHeadFrame:FadeoutFrames() end)

	
	PawnCommon.HasPlayedWithVger = true
end






function PawnIsReady()
	return PawnIsInitialized
end


function PawnResetScales()
	return PawnResetScalesCore(true, false)
end


function PawnResetProviderScales()
	return PawnResetScalesCore(false, true)
end


function PawnResetScalesCore(ResetCustomScales, ResetProviderScales)
	if not PawnIsInitialized then PawnCore.Fail("Can't reset scales until Pawn is initialized") return end

	local ScalesToRemove = {}
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if (ResetProviderScales and Scale.Provider) or (ResetCustomScales and Scale.Provider == nil) then tinsert(ScalesToRemove, ScaleName) end
	end
	for _, ScaleName in pairs(ScalesToRemove) do
		PawnCommon.Scales[ScaleName] = nil
	end
	PawnResetTooltips()
	return true
end


function PawnAddEmptyScale(ScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't add scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnAddEmptyScale(\"ScaleName\")")
		return false
	elseif PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName cannot be the name of an existing scale, and is case-sensitive.")
		return false
	end

	PawnCommon.Scales[ScaleName] = PawnGetEmptyScale()
	PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName] = { }
	PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName].Visible = true
	PawnRecalculateScaleTotal(ScaleName)
	return true
end



function PawnAddDefaultScale(ScaleName, ClassID, SpecID)
	if not PawnIsInitialized then PawnCore.Fail("Can't add scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnAddDefaultScale(\"ScaleName\")")
		return false
	elseif PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName cannot be the name of an existing scale, and is case-sensitive.")
		return false
	end

	PawnCommon.Scales[ScaleName] = PawnGetDefaultScale(ClassID, SpecID)
	PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName] = { }
	PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName].Visible = true
	PawnRecalculateScaleTotal(ScaleName)
	PawnResetTooltips()
	return true
end


function PawnDeleteScale(ScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't delete scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnDeleteScale(\"ScaleName\")")
		return false
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnScaleIsReadOnly(ScaleName) then
		PawnCore.Fail("ScaleName cannot be the name of a read-only scale.")
		return false
	end

	PawnCommon.Scales[ScaleName] = nil
	PawnRecalculateScaleTotal(ScaleName)
	PawnResetTooltips()
	return true
end


function PawnRenameScale(OldScaleName, NewScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't rename scales until Pawn is initialized") return end

	if (not OldScaleName) or (OldScaleName == "") or (not NewScaleName) or (NewScaleName == "") then
		PawnCore.Fail("OldScaleName and NewScaleName cannot be empty.  Usage: PawnRenameScale(\"OldScaleName\", \"NewScaleName\")")
		return false
	elseif OldScaleName == NewScaleName then
		PawnCore.Fail("OldScaleName and NewScaleName cannot be the same.")
		return false
	elseif not PawnCommon.Scales[OldScaleName] then
		PawnCore.Fail("OldScaleName must be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnCommon.Scales[NewScaleName] then
		PawnCore.Fail("NewScaleName cannot be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnScaleIsReadOnly(OldScaleName) then
		PawnCore.Fail("OldScaleName cannot be the name of a read-only scale.")
		return false
	end

	PawnCommon.Scales[NewScaleName] = PawnCommon.Scales[OldScaleName]
	PawnCommon.Scales[OldScaleName] = nil
	PawnRecalculateScaleTotal(OldScaleName)
	PawnRecalculateScaleTotal(NewScaleName)
	PawnResetTooltips()
	return true
end


function PawnDuplicateScale(OldScaleName, NewScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't duplicate scales until Pawn is initialized") return end

	if (not OldScaleName) or (OldScaleName == "") or (not NewScaleName) or (NewScaleName == "") then
		PawnCore.Fail("OldScaleName and NewScaleName cannot be empty.  Usage: PawnDuplicateScale(\"OldScaleName\", \"NewScaleName\")")
		return false
	elseif OldScaleName == NewScaleName then
		PawnCore.Fail("OldScaleName and NewScaleName cannot be the same.")
		return false
	elseif not PawnCommon.Scales[OldScaleName] then
		PawnCore.Fail("OldScaleName must be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnCommon.Scales[NewScaleName] then
		PawnCore.Fail("NewScaleName cannot be the name of an existing scale, and is case-sensitive.")
		return false
	end

	
	PawnCommon.Scales[NewScaleName] = {}
	PawnCommon.Scales[NewScaleName].Color = PawnCommon.Scales[OldScaleName].Color
	PawnCommon.Scales[NewScaleName].Role = PawnCommon.Scales[OldScaleName].Role
	PawnCommon.Scales[NewScaleName].ClassID = PawnCommon.Scales[OldScaleName].ClassID
	PawnCommon.Scales[NewScaleName].SpecID = PawnCommon.Scales[OldScaleName].SpecID
	PawnCommon.Scales[NewScaleName].IconTexturePath = PawnCommon.Scales[OldScaleName].IconTexturePath
	PawnCommon.Scales[NewScaleName].NormalizationFactor = PawnCommon.Scales[OldScaleName].NormalizationFactor
	PawnCommon.Scales[NewScaleName].PerCharacterOptions = {}
	PawnCommon.Scales[NewScaleName].PerCharacterOptions[PawnPlayerFullName] = {}
	PawnCommon.Scales[NewScaleName].PerCharacterOptions[PawnPlayerFullName].Visible = true
	PawnCommon.Scales[NewScaleName].Values = {}
	local NewScale = PawnCommon.Scales[NewScaleName].Values
	for StatName, Value in pairs(PawnCommon.Scales[OldScaleName].Values) do
		NewScale[StatName] = Value
	end

	
	PawnRecalculateScaleTotal(NewScaleName)
	PawnResetTooltips()
	return true
end


function PawnGetStatValue(ScaleName, StatName)
	if not PawnIsInitialized then PawnCore.Fail("Can't get a stat value until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") or (not StatName) or (StatName == "") then
		PawnCore.Fail("ScaleName and StatName cannot be empty.  Usage: x = PawnGetStatValue(\"ScaleName\", \"StatName\")")
		return nil
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end

	return PawnCommon.Scales[ScaleName].Values[StatName]
end


function PawnDoesScaleExist(ScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't check scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: x = PawnDoesScaleExist(\"ScaleName\")")
		return false
	end

	if PawnCommon.Scales[ScaleName] then
		return true
	else
		return false
	end
end



function PawnGetAllStatValues(ScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't get scale info until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: x = PawnGetAllStatValues(\"ScaleName\")")
		return nil
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end

	
	
	
	
	
	return PawnCommon.Scales[ScaleName].Values
end



function PawnSetStatValue(ScaleName, StatName, Value)
	if not PawnIsInitialized then PawnCore.Fail("Can't change scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") or (not StatName) or (StatName == "") then
		PawnCore.Fail("ScaleName and StatName cannot be empty.  Usage: PawnSetStatValue(\"ScaleName\", \"StatName\", Value)")
		return false
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnScaleIsReadOnly(ScaleName) then
		PawnCore.Fail("ScaleName cannot be the name of a read-only scale.")
		return false
	end

	if Value == 0 then Value = nil end
	PawnCommon.Scales[ScaleName].Values[StatName] = Value
	PawnRecalculateScaleTotal(ScaleName) 
	PawnInvalidateBestItemsForScale(ScaleName)
	PawnResetTooltips()
	PawnResetBags()
	return true
end


function PawnGetVisibleScaleCount()
	local Count = 0
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if PawnIsScaleVisible(ScaleName) and ((not Scale.Provider) or (Scale.ProviderActive)) then
			Count = Count + 1
		end
	end

	return Count
end




function PawnGetAllScales()
	if not PawnIsInitialized then PawnCore.Fail("Can't get scale list until Pawn is initialized") return end

	local TableCopy = {}
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if (not Scale.Provider) or (Scale.ProviderActive) then
			
			tinsert(TableCopy, ScaleName)
		end
	end
	sort(TableCopy, PawnCore.CaseInsensitiveComparer)
	return TableCopy
end









function PawnGetAllScalesEx()
	if not PawnIsInitialized then PawnCore.Fail("Can't get scale list until Pawn is initialized") return end

	local TableCopy = {}
	local ActiveScalesHeader = format(PawnLocal.VisibleScalesHeader, UnitName("player"))
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		local IsVisible = PawnIsScaleVisible(ScaleName)
		local ScaleData =
		{
			["Name"] = ScaleName,
			["LocalizedName"] = Scale.LocalizedName or ScaleName,
			["IsVisible"] = IsVisible,
			["IsProvider"] = Scale.Provider ~= nil
		}
		if IsVisible then
			ScaleData.Header = ActiveScalesHeader
		elseif Scale.Provider and Scale.ProviderActive then
			ScaleData.Header = PawnScaleProviders[Scale.Provider].Name
		else
			ScaleData.Header = PawnLocal.HiddenScalesHeader
		end
		if (not Scale.Provider) or (Scale.ProviderActive) then
			
			tinsert(TableCopy, ScaleData)
		
		
		end
	end
	sort(TableCopy, PawnGetAllScalesExComparer)

	return TableCopy
end


function PawnGetAllScalesExComparer(a, b)
	if not b then return a end
	if not a then return b end
	
	local AVisible = a.IsVisible
	local BVisible = b.IsVisible
	if AVisible and not BVisible then return true end
	if BVisible and not AVisible then return false end
	
	local AIsProvider = a.IsProvider
	local BIsProvider = b.IsProvider
	if AIsProvider and not BIsProvider then return false end
	if BIsProvider and not AIsProvider then return true end
	
	if AIsProvider or BIsProvider then
		local AProvider = PawnGetProviderNameFromScale(a.Name)
		local BProvider = PawnGetProviderNameFromScale(b.Name)
		if AProvider and BProvider and AProvider ~= BProvider then
			return strlower(PawnGetProviderLocalizedName(AProvider)) < strlower(PawnGetProviderLocalizedName(BProvider))
		end
	end
	
	return strlower(a.LocalizedName) < strlower(b.LocalizedName)
end


function PawnSetScaleNormalizationFactor(ScaleName, Value)
	if not PawnIsInitialized then PawnCore.Fail("Can't alter scales until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	if not ScaleName or ScaleName == "" or not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return false
	elseif PawnScaleIsReadOnly(ScaleName) then
		PawnCore.Fail("Can't change a read-only scale.")
		return false
	end

	if Value == true then Value = 1 elseif Value == 0 or Value == false then Value = nil end
	Scale.NormalizationFactor = Value
	PawnInvalidateBestItemsForScale(PawnUICurrentScale) 
	PawnResetTooltips()
	return true
end






function PawnGetScaleTag(ScaleName)
	if not PawnIsInitialized then PawnCore.Fail("Can't export scales until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnGetScaleTag(\"ScaleName\")")
		return
	elseif not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return
	elseif not Scale.Values then
		return
	end

	
	local ScaleFriendlyName = PawnGetScaleLocalizedName(ScaleName)
	local ScaleTag = "( Pawn: v" .. PawnCurrentScaleVersion .. ": \"" .. ScaleFriendlyName .. "\": "
	local AddComma = false
	local TemplateStats
	if Scale.ClassID then
		ScaleTag = ScaleTag .. "Class=" .. PawnGetEnglishClassNameFromID(Scale.ClassID)
		if Scale.SpecID then
			ScaleTag = ScaleTag .. ", Spec=" .. PawnGetEnglishSpecNameFromID(Scale.ClassID, Scale.SpecID)
		end
		AddComma = true
		TemplateStats = PawnGetStatValuesForTemplate(PawnFindScaleTemplate(Scale.ClassID, Scale.SpecID), true)
	end
	for StatName, Value in pairs(Scale.Values) do
		local IncludeThis = (Value and Value ~= 0)
		if IncludeThis and TemplateStats and Value == TemplateStats[StatName] then
			
			IncludeThis = false
		end
		if IncludeThis then
			if AddComma then ScaleTag = ScaleTag .. ", " end
			local ValueAsString
			if Value == PawnIgnoreStatValue then
				ValueAsString = "X"
			else
				ValueAsString = tostring(Value)
			end
			ScaleTag = ScaleTag .. StatName .. "=" .. ValueAsString
			AddComma = true
		end
	end

	ScaleTag = ScaleTag .. " )"
	return ScaleTag
end








function PawnImportScale(ScaleTag, Overwrite)
	if not PawnIsInitialized then PawnCore.Fail("Can't import scales until Pawn is initialized") return end

	local ScaleName, Values = PawnParseScaleTag(ScaleTag)
	if not ScaleName then
		
		return PawnImportScaleResultTagError
	end

	
	local UnlocalizedClassName, IconTexturePath, Role
	local ClassID = Values.Class
	Values.Class = nil
	if ClassID then _, UnlocalizedClassName = PawnGetClassInfo(ClassID) end
	local SpecID = Values.Spec
	Values.Spec = nil
	if SpecID and not ClassID then
		SpecID = nil
	elseif SpecID and (not PawnCore.SpecsExist) then
		SpecID = nil
	end
	if SpecID then _, _, _, IconTexturePath, Role = PawnGetSpecializationInfoForClassID(ClassID, SpecID) end

	local AlreadyExists = PawnCommon.Scales[ScaleName] ~= nil
	if AlreadyExists and (PawnScaleIsReadOnly(ScaleName) or not Overwrite) then
		
		
		return PawnImportScaleResultAlreadyExists, ScaleName
	end

	
	

	if not AlreadyExists then
		if ClassID and (SpecID or not PawnCore.SpecsExist) then
			PawnCommon.Scales[ScaleName] = PawnGetDefaultScale(ClassID, SpecID, true)
			local Color = strsub(RAID_CLASS_COLORS[UnlocalizedClassName].colorStr, 3)
			
			if ClassID == 6 then Color = "ff4d6b" end
			PawnCommon.Scales[ScaleName].Color = Color
		else
			PawnCommon.Scales[ScaleName] = PawnGetEmptyScale()
		end
		PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName] = { }
		PawnCommon.Scales[ScaleName].PerCharacterOptions[PawnPlayerFullName].Visible = true
	end
	local NewScale = PawnCommon.Scales[ScaleName]
	NewScale.ClassID = ClassID
	NewScale.SpecID = SpecID
	NewScale.IconTexturePath = IconTexturePath
	NewScale.Role = Role

	
	for StatName, Value in pairs(Values) do
		NewScale.Values[StatName] = Value
	end
	PawnCorrectScaleErrors(ScaleName)

	PawnRecalculateScaleTotal(ScaleName)
	if AlreadyExists then PawnInvalidateBestItemsForScale(ScaleName) end
	PawnResetTooltips()
	PawnResetBags()
	return PawnImportScaleResultSuccess, ScaleName
end


function PawnSetAllScaleProviderScalesVisible(ProviderInternalName, Visible)
	if not PawnIsInitialized then PawnCore.Fail("Can't show or hide providers until Pawn is initialized") return end

	if (not PawnPlayerFullName) then
		PawnCore.Fail("PawnSetAllScaleProviderScalesVisible failed because Pawn didn't know your character's name yet.")
		return nil
	end
	if (not ProviderInternalName) or (ProviderInternalName == "") then
		PawnCore.Fail("ProviderInternalName cannot be empty.  Usage: PawnSetAllScaleProviderScalesVisible(\"ProviderInternalName\", Visible)")
		return nil
	end

	
	
	local ScaleNamePrefix = PawnGetProviderScaleName(ProviderInternalName, "")

	
	for ScaleName, Scale in pairs(PawnCommon.Scales) do
		if strfind(ScaleName, ScaleNamePrefix, 1, true) == 1 then
			if Scale.PerCharacterOptions == nil then Scale.PerCharacterOptions = {} end
			if Scale.PerCharacterOptions[PawnPlayerFullName] == nil then Scale.PerCharacterOptions[PawnPlayerFullName] = {} end
			Scale.PerCharacterOptions[PawnPlayerFullName].Visible = Visible
			PawnResetTooltips()
		end
	end
	PawnResetBags()
	return true
end


function PawnSetAutoSelectScales(Enable)
	PawnCore.Assert(Enable ~= nil, "Enable parameter must be true or false.")
	if (Enable and not PawnCore.SpecsExist) then
		PawnCore.Fail("Automatic mode can't be enabled in this version of the game.")
		return
	end
	if PawnOptions.AutoSelectScales == Enable then return end

	PawnOptions.AutoSelectScales = Enable
	if Enable then
		PawnOnSpecChanged()
	else
		PawnEnableAllScalesForClass()
	end
end


function PawnSetScaleVisible(ScaleName, Visible)
	if not PawnIsInitialized then PawnCore.Fail("Can't show and hide scales until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnSetScaleVisible(\"ScaleName\", Visible)")
		return nil
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName (" .. tostring(ScaleName) .. ") must be the name of an existing scale, and is case-sensitive.")
		return nil
	end

	local Scale = PawnCommon.Scales[ScaleName]
	if Scale.PerCharacterOptions == nil then Scale.PerCharacterOptions = {} end
	if Scale.PerCharacterOptions[PawnPlayerFullName] == nil then Scale.PerCharacterOptions[PawnPlayerFullName] = {} end
	if Scale.PerCharacterOptions[PawnPlayerFullName].Visible ~= Visible then
		Scale.PerCharacterOptions[PawnPlayerFullName].Visible = Visible
		PawnResetTooltips()
		PawnResetBags()
	end
	return true
end


function PawnIsScaleVisible(ScaleName)
	if not PawnCommon then PawnCore.Fail("Can't check scale visibility until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: x = PawnIsScaleVisible(\"ScaleName\")")
		return nil
	elseif not PawnCommon.Scales[ScaleName] then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end

	local Scale = PawnCommon.Scales[ScaleName]
	if Scale.PerCharacterOptions == nil then
		PawnCore.Fail("All per-character options for " .. ScaleName .. " were missing.")
		return false
	end
	if Scale.PerCharacterOptions[PawnPlayerFullName] == nil then return false end
	return Scale.PerCharacterOptions[PawnPlayerFullName].Visible
end



function PawnGetScaleColor(ScaleName, Unenchanted)
	if not PawnIsInitialized then PawnCore.Fail("Can't get scale colors until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: rrggbb = PawnGetScaleColor(\"ScaleName\", Unenchanted)")
		return PawnCore.Color.Blue
	end
	local Scale = PawnCommon.Scales[ScaleName]
	if not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return PawnCore.Color.Blue
	end

	if Unenchanted then
		if Scale.UnenchantedColor and strlen(Scale.UnenchantedColor) == 6 then return "|cff" .. Scale.UnenchantedColor end
		return PawnCore.Color.DarkBlue
	else
		if Scale.Color and strlen(Scale.Color) == 6 then return "|cff" .. Scale.Color end
		return PawnCore.Color.Blue
	end
end



function PawnSetScaleColor(ScaleName, HexColor)
	if not PawnIsInitialized then PawnCore.Fail("Can't change scale colors until Pawn is initialized") return end

	if (not ScaleName) or (ScaleName == "") then
		PawnCore.Fail("ScaleName cannot be empty.  Usage: PawnGetScaleColor(\"ScaleName\", \"rrggbb\")")
		return nil
	end
	local Scale = PawnCommon.Scales[ScaleName]
	if not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end
	if HexColor and strlen(HexColor) ~= 6 then
		PawnCore.Fail("HexColor must be a six-digit hexadecimal color code, such as '66c0ff'.")
		return nil
	end

	if HexColor then
		local r, g, b = PawnCore.HexToRGB(HexColor)
		Scale.Color = HexColor
		Scale.UnenchantedColor = PawnCore.RGBToHex(r * PawnScaleColorDarkFactor, g * PawnScaleColorDarkFactor, b * PawnScaleColorDarkFactor)
	else
		Scale.Color = nil
		Scale.UnenchantedColor = nil
	end
end



function PawnGetWeaponSetForStat(StatName)
	if StatName == "IsAxe" or StatName == "IsDagger" or StatName == "IsFist" or StatName == "IsMace" or StatName == "IsSword" or StatName == "IsWarglaive" or StatName == "IsOffHand" or StatName == "IsFrill" then
		return 1
	elseif StatName == "Is2HAxe" or StatName == "Is2HMace" or StatName == "IsPolearm" or StatName == "IsStaff" or StatName == "Is2HSword" then
		return 2
	else
		return nil
	end
end


function PawnGetShowUpgradesForWeapons(ScaleName, WeaponSet)
	if not PawnIsInitialized then PawnCore.Fail("Can't change upgrade settings until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	if (not ScaleName) or (ScaleName == "") or not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end
	if WeaponSet ~= 1 and WeaponSet ~= 2 then
		PawnCore.Fail("WeaponSet must be 1 or 2.")
		return nil
	end

	if WeaponSet == 1 then
		return not Scale.DoNotShow1HUpgrades
	else
		return not Scale.DoNotShow2HUpgrades
	end
end


function PawnSetShowUpgradesForWeapons(ScaleName, WeaponSet, ShowUpgrades)
	if not PawnIsInitialized then PawnCore.Fail("Can't change weapon upgrade settings until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	if (not ScaleName) or (ScaleName == "") or not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end
	if WeaponSet ~= 1 and WeaponSet ~= 2 then
		PawnCore.Fail("WeaponSet must be 1 or 2.")
		return nil
	end

	if WeaponSet == 1 then
		Scale.DoNotShow1HUpgrades = not ShowUpgrades
	else
		Scale.DoNotShow2HUpgrades = not ShowUpgrades
	end
	PawnInvalidateBestItemsForScale(ScaleName)
	PawnResetTooltips()
	PawnResetBags()
end


function PawnSetUpgradeTracking(Enabled)
	if PawnOptions.UpgradeTracking == Enabled then return end

	PawnOptions.UpgradeTracking = Enabled
	PawnInvalidateBestItems()
	PawnResetTooltips()
	PawnResetBags()
end


function PawnScaleIsReadOnly(ScaleName)
	if not PawnCommon then PawnCore.Fail("Can't check scale read-only status until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	return Scale and Scale.Provider ~= nil
end


function PawnGetScaleLocalizedName(ScaleName)
	if not PawnCommon then PawnCore.Fail("Can't get scale names until Pawn is initialized") return end

	local Scale = PawnCommon.Scales[ScaleName]
	if Scale and Scale.LocalizedName then
		return Scale.LocalizedName
	else
		return ScaleName
	end
end


function PawnUnitializePlugins()
	
	for _, Scale in pairs(PawnCommon.Scales) do
		if Scale.Provider then
			Scale.ProviderActive = nil
			Scale.Values = nil
			Scale.Header = nil
		end
	end

	
	PawnScaleProviders = nil
end


function PawnInitializePlugins()
	
	
	if PawnScaleProvidersInitialized then return end
	PawnScaleProvidersInitialized = true

	
	
	for _, Provider in pairs(PawnScaleProviders) do
		if Provider.Function then
			
			
			Provider.Function()
			Provider.Function = nil
		end
	end
end






function PawnAddPluginScaleProvider(ProviderInternalName, LocalizedName, Function)
	
	if PawnScaleProviders[ProviderInternalName] then return end

	if strfind(ProviderInternalName, "\"") then
		PawnCore.Fail("Pawn scale providers cannot include double quotes ('\"') in their name.")
		return
	end

	if PawnScaleProvidersInitialized then
		
		PawnScaleProviders[ProviderInternalName] = { Name = LocalizedName }
		Function()
	else
		
		PawnCore.Assert(Function, "Scale provider \"" .. LocalizedName .. "\" was registered but won't initialize properly because no initialization function was specified.")
		PawnScaleProviders[ProviderInternalName] = { Name = LocalizedName, Function = Function }
	end
end


function PawnGetProviderScaleName(ProviderInternalName, ScaleInternalName)
	return "\"" .. ProviderInternalName .. "\":" .. ScaleInternalName
end


function PawnGetProviderNameFromScale(ScaleInternalName)
	
	if not ScaleInternalName or strbyte(ScaleInternalName) ~= 34 then return ScaleInternalName end 

	
	local Pos = strfind(ScaleInternalName, "\"", 2, true)
	if not Pos then
		PawnCore.Fail("Didn't understand the provider name in the scale " .. tostring(ScaleInternalName) .. ".")
		return ScaleInternalName
	end
	return strsub(ScaleInternalName, 2, Pos - 1)
end


function PawnGetProviderLocalizedName(ProviderInternalName)
	local Provider = PawnScaleProviders[ProviderInternalName]
	if not Provider then
		PawnCore.Fail("Pawn scale provider \"" .. tostring(ProviderInternalName) .. " is not registered yet so we can't get its display name.")
		return ProviderInternalName
	end

	return Provider.Name
end



function PawnAddPluginScale(ProviderInternalName, ScaleInternalName, LocalizedName, Color, Values, NormalizationFactor, WeaponSetToHideUpgradesFor)
	if not PawnScaleProviders[ProviderInternalName] then
		PawnCore.Fail("A scale provider with that name is not registered.  Use PawnAddPluginScaleProvider first.")
		return
	end

	if not PawnCommon then PawnCore.Fail("Can't add plugin scales until Pawn starts to initialize.") return end

	
	local ScaleFullName = PawnGetProviderScaleName(ProviderInternalName, ScaleInternalName)
	local NewScale
	if PawnCommon.Scales[ScaleFullName] then
		NewScale = PawnCommon.Scales[ScaleFullName]
	else
		NewScale = PawnGetEmptyScale()
	end
	NewScale.ProviderActive = true
	NewScale.Provider = ProviderInternalName
	NewScale.LocalizedName = LocalizedName
	NewScale.Header = PawnScaleProviders[ProviderInternalName].Name
	NewScale.NormalizationFactor = NormalizationFactor
	
	for StatName, Value in pairs(Values) do
		if Value == 0 then Values[StatName] = nil end
	end
	NewScale.Values = Values
	if not NewScale.PerCharacterOptions then NewScale.PerCharacterOptions = {} end
	if not NewScale.PerCharacterOptions[PawnPlayerFullName] then NewScale.PerCharacterOptions[PawnPlayerFullName] = {} end
	if not PawnCommon.Scales[ScaleFullName] then PawnCommon.Scales[ScaleFullName] = NewScale end
	if NewScale.DoNotShow1HUpgrades == nil then NewScale.DoNotShow1HUpgrades = (WeaponSetToHideUpgradesFor == 1) end
	if NewScale.DoNotShow2HUpgrades == nil then NewScale.DoNotShow2HUpgrades = (WeaponSetToHideUpgradesFor == 2) end

	if not NewScale.Color then PawnSetScaleColor(ScaleFullName, Color) end 
end


function PawnAddPluginScaleFromTemplate(ProviderInternalName, ClassID, SpecID, Stats, NormalizationFactor)
	if not PawnScaleProviders[ProviderInternalName] then
		PawnCore.Fail("A scale provider with that name is not registered.  Use PawnAddPluginScaleProvider first.")
		return
	end

	if not PawnCommon then PawnCore.Fail("Can't add plugin scales until Pawn starts to initialize.") return end

	local LocalizedClassName, UnlocalizedClassName = PawnGetClassInfo(ClassID)
	local _, LocalizedSpecName, IconTexturePath, Role
	if SpecID then
		_, LocalizedSpecName, _, IconTexturePath, Role = PawnGetSpecializationInfoForClassID(ClassID, SpecID)
	end

	local Template = PawnFindScaleTemplate(ClassID, SpecID)
	if not Template then PawnCore.Fail("Can't add this plugin scale because the class " .. tostring(LocalizedClassName) .. " ID " .. tostring(ClassID) .. " and/or spec " .. tostring(LocalizedSpecName) .. " ID " .. tostring(SpecID) .. " wasn't found.") return end

	
	local ScaleValues = PawnGetStatValuesForTemplate(Template)
	if Stats then
		for StatName, _ in pairs(Stats) do
			ScaleValues[StatName] = Stats[StatName]
		end
	end

	local Color
	if RAID_CLASS_COLORS[UnlocalizedClassName].colorStr then
		
		Color = strsub(RAID_CLASS_COLORS[UnlocalizedClassName].colorStr, 3)
	else
		PawnCore.Fail("An addon changed the class color for " .. UnlocalizedClassName .. " but didn't finish the job. That class will show up in the wrong color in Pawn.")
	end
	
	if ClassID == 6 then Color = "ff4d6b" end
	if ClassID == 13 then Color = "8cc2b7" end

	
	local ScaleInternalName = UnlocalizedClassName .. (SpecID or "")
	local LocalizedScaleName = LocalizedSpecName and (LocalizedClassName .. ": " .. LocalizedSpecName) or LocalizedClassName
	PawnAddPluginScale(
		ProviderInternalName,
		ScaleInternalName,
		LocalizedScaleName,
		Color,
		ScaleValues,
		NormalizationFactor,
		Template.HideUpgrades
	)

	
	local NewScale = PawnCommon.Scales[PawnGetProviderScaleName(ProviderInternalName, ScaleInternalName)]
	if not NewScale then return end

	NewScale.ClassID = ClassID
	NewScale.SpecID = SpecID
	NewScale.IconTexturePath = IconTexturePath
	NewScale.Role = Role

	return NewScale
end



function PawnGetClassInfo(ClassID)
	if GetClassInfo then return GetClassInfo(ClassID) end

	local UnlocalizedClassName
	if ClassID == 1 then
		UnlocalizedClassName = "WARRIOR"
	elseif ClassID == 2 then
		UnlocalizedClassName = "PALADIN"
	elseif ClassID == 3 then
		UnlocalizedClassName = "HUNTER"
	elseif ClassID == 4 then
		UnlocalizedClassName = "ROGUE"
	elseif ClassID == 5 then
		UnlocalizedClassName = "PRIEST"
	elseif ClassID == 7 then
		UnlocalizedClassName = "SHAMAN"
	elseif ClassID == 8 then
		UnlocalizedClassName = "MAGE"
	elseif ClassID == 9 then
		UnlocalizedClassName = "WARLOCK"
	elseif ClassID == 11 then
		UnlocalizedClassName = "DRUID"
	else
		PawnCore.Fail("Unknown class ID: " .. tostring(ClassID))
	end

	return LOCALIZED_CLASS_NAMES_MALE[UnlocalizedClassName], UnlocalizedClassName
end

if not PawnCore.SpecsExist then
	
	if PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath then
		PawnLocal.Specs[11][3].Name = PawnLocal.Specs[11][2].Name .. " (" .. TANK .. ")"
		PawnLocal.Specs[11][2].Name = PawnLocal.Specs[11][2].Name .. " (" .. DAMAGER .. ")"
	end
	
	PawnLocal.Specs[4][2].Name = COMBAT
end



function PawnGetSpecializationInfoForClassID(ClassID, SpecID)
	if GetSpecializationInfoForClassID and PawnCore.SpecsExist then return GetSpecializationInfoForClassID(ClassID, SpecID) end

	local SpecInfo = PawnLocal.Specs[ClassID][SpecID]
	
	return nil, SpecInfo.Name, nil, nil, SpecInfo.Role
end


























function PawnGetBestItemLink(ScaleName, InvType, Index, DoNotRescan)
	if not PawnIsInitialized then PawnCore.Fail("Can't get best item lists until Pawn is initialized") return nil end
	if not InvType or InvType == "" or InvType == "INVTYPE_TRINKET" or InvType == "INVTYPE_BAG" or InvType == "INVTYPE_QUIVER" or InvType == "INVTYPE_TABARD" or InvType == "INVTYPE_BODY" then return nil end

	Index = Index or 1
	if Index ~= 1 and Index ~= 2 then
		PawnCore.Fail("Index must be 1 or 2.")
		return nil
	end
	local Scale = PawnCommon.Scales[ScaleName]
	if not Scale then
		PawnCore.Fail("ScaleName must be the name of an existing scale, and is case-sensitive.")
		return nil
	end
	local CharacterOptions = Scale.PerCharacterOptions[PawnPlayerFullName]
	if not CharacterOptions then
		PawnCore.Fail("This method can't be used if per-character options haven't been set up for this scale yet.")
		return nil
	end
	local BestItems = CharacterOptions.BestItems
	if not BestItems then
		if DoNotRescan then return end
		PawnFindBestItems(ScaleName)
		if not BestItems then return end
	end

	if InvType == "INVTYPE_WEAPON" then
		if Index == 2 then InvType = "INVTYPE_WEAPONOFFHAND" Index = 1 else InvType = "INVTYPE_WEAPONMAINHAND" end
	elseif InvType == "INVTYPE_SHIELD" or InvType == "INVTYPE_HOLDABLE" then
		InvType = "INVTYPE_WEAPONOFFHAND"
	elseif InvType == "INVTYPE_ROBE" then
		InvType = "INVTYPE_CHEST"
	elseif ((not PawnCore.RangedSlotExists) and (InvType == "INVTYPE_RANGED" or InvType == "INVTYPE_RANGEDRIGHT")) then
		
		InvType = "INVTYPE_WEAPONMAINHAND"
	end
	local BestData = BestItems[InvType]
	if not BestData then return nil end

	return BestData[3 * Index - 1]
end



function PawnIsItemIDAnUpgrade(ItemID)
	if not PawnIsInitialized then PawnCore.Fail("Can't check to see if items are upgrades until Pawn is initialized") return end
	local Item = PawnGetItemData("item:" .. ItemID)
	if not Item then return end
	return PawnIsItemAnUpgrade(Item)
end













local function BudgetThrottle(Func, Budget, Period)
	local PeriodEndsAt = 0
	local RemainingBudget = 0
	local Throttled = function(...)
		local Now = GetTimePreciseSec()
		if Now >= PeriodEndsAt then
			
			PeriodEndsAt = Now + Period
			RemainingBudget = Budget
		elseif RemainingBudget <= 0 then
			
			return nil
		end
		local AllReturns = {Func(...)}
		local Elapsed = GetTimePreciseSec() - Now
		RemainingBudget = RemainingBudget - Elapsed
		return unpack(AllReturns)
	end
	return Throttled
end


function PawnShouldItemLinkHaveUpgradeArrowUnbudgeted(ItemLink, CheckLevel)
	if not PawnIsInitialized then PawnCore.Fail("Can't check to see if items are upgrades until Pawn is initialized") return end
	if not ItemLink then return end

	

	local _, _, _, _, MinLevel = C_Item.GetItemInfo(ItemLink)
	if MinLevel == nil then return nil end
	if CheckLevel and UnitLevel("player") < MinLevel then return false end
	if PawnCanItemHaveStats(ItemLink) then
		local Item = PawnGetItemData(ItemLink)
		if not Item then return false end
		if Item.Link == nil then return nil end 
		if PawnOptions.DebugBagArrows then
			local UpgradeInfo, _, _, _, _ = PawnIsItemAnUpgrade(Item)
			if UpgradeInfo ~= nil then
				if PawnOptions.DebugBagArrows then PawnCore.Message("Found upgrade for " .. ItemLink) end
				for i = 1, #UpgradeInfo do
					local u = UpgradeInfo[i]
					if PawnOptions.DebugBagArrows then PawnCore.Message("  " .. u.LocalizedScaleName .. ": +" .. u.PercentUpgrade .. "% vs. " .. tostring(u.ExistingItemLink)) end
				end
			end
			return UpgradeInfo ~= nil
		else
			local UpgradeInfo, ItemLevelIncrease = PawnIsItemAnUpgrade(Item)
			return UpgradeInfo ~= nil or (PawnCommon.ShowItemLevelUpgrades and ItemLevelIncrease ~= nil)
		end
	elseif PawnCommon.ShowRelicUpgrades and PawnCanItemBeArtifactUpgrade(ItemLink) then
		return PawnGetRelicUpgradeInfo(ItemLink) ~= nil
	else
		return false 
	end
end









PawnShouldItemLinkHaveUpgradeArrow = BudgetThrottle(PawnShouldItemLinkHaveUpgradeArrowUnbudgeted, 2 / 60 / 4, 1 / 4)


function PawnClearBestItemLevelData()
	PawnOptions.ItemLevels = nil
	for Slot = 1, 18 do
		PawnAddItemToLevelTracker(PawnGetItemDataForInventorySlot(Slot))
	end
end






function PawnRegisterThirdPartyBag(AddonName, Overrides)
	if not AddonName then PawnCore.Fail("AddonName can't be empty.") return end
	if Overrides == nil then Overrides = {} end
	if type(Overrides) ~= "table" then PawnCore.Fail("Overrides must be a table of override functions.") return end
	if PawnThirdPartyBags[AddonName] then PawnCore.Fail("You can only register the third-party bag addon \"" .. tostring(AddonName) .. "\" once.") return end

	PawnThirdPartyBags[AddonName] = Overrides
	PawnIsAThirdPartyBagRegistered = true
end


function PawnUnregisterThirdPartyBag(AddonName)
	if not AddonName then PawnCore.Fail("AddonName can't be empty.") return end
	PawnThirdPartyBags[AddonName] = nil
	PawnIsAThirdPartyBagRegistered = #PawnThirdPartyBags > 0
end






function PawnRegisterThirdPartyTooltip(AddonName, Overrides)
	if not AddonName then PawnCore.Fail("AddonName can't be empty.") return end
	if Overrides == nil then Overrides = {} end
	if type(Overrides) ~= "table" then PawnCore.Fail("Overrides must be a table of override functions.") return end
	if PawnThirdPartyTooltips[AddonName] then PawnCore.Fail("You can only register the third-party tooltip addon \"" .. tostring(AddonName) .. "\" once.") return end

	PawnThirdPartyTooltips[AddonName] = Overrides
	PawnIsAThirdPartyTooltipRegistered = true
end


function PawnUnregisterThirdPartyTooltip(AddonName)
	if not AddonName then PawnCore.Fail("AddonName can't be empty.") return end
	PawnThirdPartyTooltips[AddonName] = nil
	PawnIsAThirdPartyTooltipRegistered = #PawnThirdPartyTooltips > 0
end


function PawnGetIncompatibilityInfo()
	if PawnCommon.ShowCompatErrors and PawnIncompatibilitiesDetected.Count > 0 then
		return PawnCore.DeepCopy(PawnIncompatibilitiesDetected)
	else
		return nil
	end
end


function PawnIsIncompatible()
	return (PawnCommon.ShowCompatErrors and PawnIncompatibilitiesDetected.Count > 0) or nil
end


function PawnUIShow()
	if not PawnIsInitialized or not PawnUIFrame then
		PawnCore.Fail("There was an error loading Pawn and its UI is not ready. /console scriptErrors 1 can help you see why.")
		return
	end
	if PawnUIFrame:IsShown() then
		PawnUIFrame:Hide()
	else
		PawnUIFrame:Show()
	end
end
