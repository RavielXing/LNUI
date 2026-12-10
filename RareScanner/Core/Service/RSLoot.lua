local ADDON_NAME, private = ...
local RSLoot = private.NewLib("RareScannerLoot")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSLootDB = private.ImportLib("RareScannerLootDB")
local RSCollectionsDB = private.ImportLib("RareScannerCollectionsDB")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSContainerDB = private.ImportLib("RareScannerContainerDB")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSConstants = private.ImportLib("RareScannerConstants")
local RSUtils = private.ImportLib("RareScannerUtils")
local RSTooltipScanners = private.ImportLib("RareScannerTooltipScanners")
RSLoot.EQUIP_SLOTS = {
	INVTYPE_HEAD = { 1 },
	INVTYPE_NECK = { 2 },
	INVTYPE_SHOULDER = { 3 },
	INVTYPE_CHEST = { 5 },
	INVTYPE_ROBE = { 5 },
	INVTYPE_WAIST = { 6 },
	INVTYPE_LEGS = { 7 },
	INVTYPE_FEET = { 8 },
	INVTYPE_WRIST = { 9 },
	INVTYPE_HAND = { 10 },
	INVTYPE_FINGER = { 11, 12 },
	INVTYPE_TRINKET = { 13, 14 },
	INVTYPE_CLOAK = { 15 },
	INVTYPE_WEAPON = { 16, 17 },
	INVTYPE_2HWEAPON = { 16 },
	INVTYPE_WEAPONMAINHAND = { 16 },
	INVTYPE_RANGED = { 16 },
	INVTYPE_RANGEDRIGHT = { 16 },
	INVTYPE_WEAPONOFFHAND = { 17 },
	INVTYPE_SHIELD = { 17 },
	INVTYPE_HOLDABLE = { 17 },
}

function RSLoot.IsUpgrade(itemID, itemLink)
	local _, _, _, equipLoc, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
	local slots = RSLoot.EQUIP_SLOTS[equipLoc]

	if (not slots) then
		return false
	end

	local itemLevel = C_Item.GetDetailedItemLevelInfo(itemLink)

	if (not itemLevel) then
		return false
	end

	local lowestEquippedLevel

	for _, slot in ipairs(slots) do
		local equippedLink = GetInventoryItemLink("player", slot)

		if (equippedLink) then
			local _, _, _, _, _, equippedClassID, equippedSubClassID = C_Item.GetItemInfoInstant(equippedLink)

			if (equippedClassID == classID and equippedSubClassID == subClassID) then
				local equippedLevel = C_Item.GetDetailedItemLevelInfo(equippedLink) or 0

				if (not lowestEquippedLevel or equippedLevel < lowestEquippedLevel) then
					lowestEquippedLevel = equippedLevel
				end
			end
		elseif (classID == 4 and (subClassID == 0 or equipLoc == "INVTYPE_CLOAK")) then
			return true
		end
	end

	return lowestEquippedLevel ~= nil and itemLevel > lowestEquippedLevel
end

function RSLoot.CompareItems(chances, itemIDA, qualityA, isUpgradeA, itemIDB, qualityB, isUpgradeB)
	local lootOrder = RSConfigDB.GetLootOrder()

	if (lootOrder == RSConstants.LOOT_ORDER_UPGRADE and isUpgradeA ~= isUpgradeB) then
		return isUpgradeA
	end

	qualityA, qualityB = qualityA or 1, qualityB or 1
	local chanceA = tonumber(chances[itemIDA]) or RSConstants.LOOT_DEFAULT_DROP_CHANCE
	local chanceB = tonumber(chances[itemIDB]) or RSConstants.LOOT_DEFAULT_DROP_CHANCE

	if (lootOrder == RSConstants.LOOT_ORDER_DROP_CHANCE and chanceA ~= chanceB) then
		return chanceA > chanceB
	end

	if (qualityA ~= qualityB) then
		return qualityA > qualityB
	end

	if (chanceA ~= chanceB) then
		return chanceA > chanceB
	end

	local nameA, nameB = C_Item.GetItemNameByID(itemIDA), C_Item.GetItemNameByID(itemIDB)

	if (nameA and nameB and nameA ~= nameB) then
		return strcmputf8i(nameA, nameB) < 0
	end

	return itemIDA < itemIDB
end

local conduits = {}

local function IsConduitAlreadyCollected(itemID)

	if (not itemID) then
		return false;
	end

	if (next(conduits) == nil) then
		for conduitType = 0, 3 do
			for _, collectionData in pairs(C_Soulbinds.GetConduitCollection(conduitType)) do
		        if (collectionData) then
					conduits[collectionData.conduitItemID] = true
				end
		    end
	    end
	elseif (conduits[itemID]) then
		return true
	end

	return false;
end

local function IsToy(itemLink, itemID)

	if (RSLootDB.IsToy(itemID)) then
		return true
	elseif (RSTooltipScanners.ScanLoot(itemLink, TOY)) then
		RSLootDB.SetItemAsToy(itemID)

		return true
	end
end

local function IsFilteredByCategory(itemLink, itemID, itemClassID, itemSubClassID)

	if (RSConfigDB.GetLootFilterByCategory(itemClassID, itemSubClassID) == false) then
		if (IsToy(itemLink, itemID)) then
			return false
		end

		return true
	end

	return false
end

local function IsCollectionFiltered(type, entityID, itemID)
	local items = RSCollectionsDB.GetEntityCollectionsLoot(entityID, type)

	if (RSUtils.Contains(items, itemID)) then
		return false
	end

	RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por estar ya conseguido o estar filtrado en el explorador", itemID))

	return true
end

function RSLoot.IsFiltered(entityID, itemID, itemLink, itemRarity, itemEquipLoc, itemClassID, itemSubClassID)

	if (itemRarity < tonumber(RSConfigDB.GetLootFilterMinQuality())) then
		RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por su calidad.", itemID))

		return true
	end

	if (RSConfigDB.GetItemFiltered(itemID)) then
		RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado individualmente.", itemID))

		return true
	end

	local minChance = RSConfigDB.GetLootFilterMinChance()
	local maxChance = RSConfigDB.GetLootFilterMaxChance()

	if (minChance or maxChance) then
		local chances = RSNpcDB.GetNpcLootChance(entityID) or RSContainerDB.GetContainerLootChance(entityID)
		local chance = tonumber(chances and chances[itemID]) or RSConstants.LOOT_DEFAULT_DROP_CHANCE

		if ((minChance and chance < minChance) or (maxChance and chance > maxChance)) then
			RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por su probabilidad de drop.", itemID))

			return true
		end
	end

	if (RSConfigDB.IsFilteringLootByNotEquipableItems() and not C_Item.IsEquippableItem(itemID)) then
		RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por no ser equipable.", itemID))

		return true;
	end

	if (RSConfigDB.IsFilteringLootByNotUsable() and not RSTooltipScanners.GetItemRestrictions(itemID).isUsable) then
		RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por no poder usarlo.", itemID))

		return true;
	end

	if (RSConfigDB.IsFilteringAnimaItems()) then
		if (RSTooltipScanners.ScanLoot(itemLink, WORLD_QUEST_REWARD_FILTERS_ANIMA)) then
			RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por ser un objeto que da ánima.", itemID))

			return true
		end
	end

	if (RSConfigDB.IsFilteringConduitItems()) then
		if (C_Soulbinds.IsItemConduitByItemInfo(itemLink)) then
			if (IsConduitAlreadyCollected(itemID)) then
				RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por haberlo conseguido ya (conducto).", itemID))

				return true
			else
				local conduitInfo = RSLootDB.GetConduitInfo(itemID)

				if (conduitInfo and not C_SpecializationInfo.MatchesCurrentSpecSet(conduitInfo.specSetID)) then
					RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por no poder usarlo por ser de otra clase (conducto).", itemID))

					return true
				end
			end
		end
	end

	if (RSConfigDB.IsFilteringByExplorerResults() and RSUtils.GetTableLength(RSCollectionsDB.GetAllEntitiesCollectionsLoot()) > 0) then
		return IsCollectionFiltered(RSConstants.ITEM_SOURCE.NPC, entityID, itemID) and IsCollectionFiltered(RSConstants.ITEM_SOURCE.CONTAINER, entityID, itemID)
	end

	if (not RSConfigDB.IsFilteringByExplorerResults() and IsFilteredByCategory(itemLink, itemID, itemClassID, itemSubClassID)) then
		RSLogger:PrintDebugMessageItemID(itemID, string.format("Item [%s]. Filtrado por su categoria.", itemID))

		return true
	end

	return false
end
