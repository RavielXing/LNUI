local ADDON_NAME, T = ...
local S = T.shared
local DRAGONFLIGHT_TO_TWW, ITEM_TO_PROFESSION, L, PROFESSION_ACCESSORY1_BY_ID = S.DRAGONFLIGHT_TO_TWW, S.ITEM_TO_PROFESSION, S.L, S.PROFESSION_ACCESSORY1_BY_ID
local PROFESSION_ACCESSORY2_BY_ID, PROFESSION_TOOLS_BY_ID, SilentPrint, UPGRADE_PROF_MAP = S.PROFESSION_ACCESSORY2_BY_ID, S.PROFESSION_TOOLS_BY_ID, S.SilentPrint, S.UPGRADE_PROF_MAP
local ui = S.ui
local MIDNIGHT_SKILLLINE_MIN_ID = S.MIDNIGHT_SKILLLINE_MIN_ID
local function GetRealItemLevelFromLink(itemLink)
	if not itemLink or type(itemLink) ~= "string" then return 0 end
	local tooltipData = C_TooltipInfo.GetHyperlink(itemLink)
	if not tooltipData or not tooltipData.lines then return 0 end
	for _, line in ipairs(tooltipData.lines) do
		if line.itemLevel and type(line.itemLevel) == "number" then
			return line.itemLevel
		end
	end
	return 0
end
local function GetProficiencyBonusValue(itemLink, statType)
	if not itemLink then return 0 end
	local stats = C_Item.GetItemStats(itemLink)
	if not stats then return 0 end
	return stats[statType == "P" and "ITEM_MOD_MULTICRAFT_SHORT" or statType == "I" and "ITEM_MOD_INGENUITY_SHORT" or "ITEM_MOD_RESOURCEFULNESS_SHORT"] or 0
end
local function GetBestAccessoryItemLinkAndLevel(accessoryTable)
	local acc = accessoryTable or {}
	if #acc == 0 then return nil, 0 end
	local bestLink, bestILvl = nil, 0
	for bag = 0, NUM_BAG_SLOTS do
		local numSlots = C_Container.GetContainerNumSlots(bag)
		for slot = 1, numSlots do
			local itemID = C_Container.GetContainerItemID(bag, slot)
			if itemID then
				for _, targetID in ipairs(acc) do
					if itemID == targetID then
						local link = C_Container.GetContainerItemLink(bag, slot)
						if link then
							local ilvl = GetRealItemLevelFromLink(link)
							if ilvl > bestILvl then
								bestILvl = ilvl
								bestLink = link
							end
						end
						break
					end
				end
			end
		end
	end
	return bestLink, bestILvl
end
local function EquipBestAccessory(force, overrideChildID)
	if not force and not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoEquipProficiencyTool) then
		return
	end
	if InCombatLockdown() then return end
	local childSkillLineID = overrideChildID or C_TradeSkillUI.GetProfessionChildSkillLineID()
	if not childSkillLineID or childSkillLineID == 0 then
		return
	end
	local accTables = {
		PROFESSION_ACCESSORY1_BY_ID[childSkillLineID] or {},
		PROFESSION_ACCESSORY2_BY_ID[childSkillLineID] or {}
	}
	for accIdx = 1, 2 do
		local accTable = accTables[accIdx]
		if accTable and #accTable > 0 then
			local bestLink, bestILvl = GetBestAccessoryItemLinkAndLevel(accTable)
			if bestLink then
				local bestItemID = tonumber(bestLink:match("item:(%d+)"))
				local alreadyEquipped = false
				local currentILvl = 0
				if bestItemID then
					for _, cs in ipairs({21, 22, 24, 25}) do
						local cl = GetInventoryItemLink("player", cs)
						if cl then
							local cid = tonumber(cl:match("item:(%d+)"))
							if cid then
								for _, tid in ipairs(accTable) do
									if cid == tid then
										alreadyEquipped = true
										currentILvl = GetRealItemLevelFromLink(cl)
										break
									end
								end
								if alreadyEquipped then break end
							end
						end
					end
				end
				if not alreadyEquipped or bestILvl > currentILvl then
					C_Item.EquipItemByName(bestLink)
					local name = select(2, C_Item.GetItemInfo(bestLink)) or L"Item"
					SilentPrint(L"Msg_EquippedTrinket" .. name)
				end
			end
		end
	end
end
local function GetBestProficiencyToolItemID(professionID, statType)
	local toolIDs = PROFESSION_TOOLS_BY_ID[professionID] or {}
	if #toolIDs == 0 then
		return nil, 0, 0, nil, nil
	end
	local bestLink = nil
	local bestBonus = 0
	local bestItemLevel = 0
	local bestBag, bestSlot
	for bag = 0, NUM_BAG_SLOTS do
		local numSlots = C_Container.GetContainerNumSlots(bag)
		for slot = 1, numSlots do
			local itemID = C_Container.GetContainerItemID(bag, slot)
			if itemID then
				for _, targetID in ipairs(toolIDs) do
					if itemID == targetID then
						local realLink = C_Container.GetContainerItemLink(bag, slot)
						if realLink then
							local bonus = GetProficiencyBonusValue(realLink, statType)
							local itemLevel = GetRealItemLevelFromLink(realLink)
							if bonus > bestBonus then
								bestBonus = bonus
								bestItemLevel = itemLevel
								bestLink = realLink
								bestBag, bestSlot = bag, slot
							elseif bonus > 0 and bonus == bestBonus and itemLevel > bestItemLevel then
								bestItemLevel = itemLevel
								bestLink = realLink
								bestBag, bestSlot = bag, slot
							end
						end
						break
					end
				end
			end
		end
	end
	if bestBonus == 0 then
		for _, slot in ipairs({20, 23}) do
			local link = GetInventoryItemLink("player", slot)
			if link then
				local id = tonumber(link:match("item:(%d+)"))
				if id then
					for _, tid in ipairs(toolIDs) do
						if id == tid then
							local bonus = GetProficiencyBonusValue(link, statType)
							if bonus > bestBonus then
								bestBonus = bonus
								bestItemLevel = GetRealItemLevelFromLink(link)
								bestLink = link
							end
						end
					end
				end
			end
		end
	end
	return bestLink, bestBonus, bestItemLevel, bestBag, bestSlot
end
local function GetCurrentEquippedToolForProfession(professionChildID, statType)
	for _, slot in ipairs({20, 23}) do
		local link = GetInventoryItemLink("player", slot)
		if link then
			local id = tonumber(link:match("item:(%d+)"))
			if id and ITEM_TO_PROFESSION[id] == professionChildID then
				local bonus = GetProficiencyBonusValue(link, statType)
				local ilvl = GetRealItemLevelFromLink(link)
				return id, bonus, ilvl, slot
			end
		end
	end
	return nil, 0, 0, nil
end
local function EquipBestProficiencyTool(statType, force, recipeID)
	if not force and not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoEquipProficiencyTool) then
		return
	end
	if InCombatLockdown() then return end
	if ui.toolEquipPendingUntil and GetTime() < ui.toolEquipPendingUntil then return false end
	local function FindFirstItemByName(itemName)
		if not itemName then return nil, nil end
		for bag = 0, NUM_BAG_SLOTS do
			local numSlots = C_Container.GetContainerNumSlots(bag)
			for slot = 1, numSlots do
				local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
				if location:IsValid() then
					if C_Item.GetItemName(location) == itemName then
						return bag, slot
					end
				end
			end
		end
		return nil, nil
	end
	local function SwapContainerItems(bag1, slot1, bag2, slot2)
		if CursorHasItem() then
			ClearCursor()
		end
		C_Container.PickupContainerItem(bag1, slot1)
		C_Container.PickupContainerItem(bag2, slot2)
		if CursorHasItem() then
			ClearCursor()
		end
	end
	local childSkillLineID = C_TradeSkillUI.GetProfessionChildSkillLineID()
	if not childSkillLineID or childSkillLineID == 0 then
		return
	end
	if DRAGONFLIGHT_TO_TWW[childSkillLineID] then
		childSkillLineID = DRAGONFLIGHT_TO_TWW[childSkillLineID]
	end
		if recipeID then
			local recipeSkillLineID = C_TradeSkillUI.GetTradeSkillLineForRecipe(recipeID)
			if recipeSkillLineID and recipeSkillLineID > 0 then
				local panelIsMidnight = childSkillLineID >= MIDNIGHT_SKILLLINE_MIN_ID
				local recipeIsMidnight = recipeSkillLineID >= MIDNIGHT_SKILLLINE_MIN_ID
				if panelIsMidnight ~= recipeIsMidnight then
					if PROFESSION_TOOLS_BY_ID[recipeSkillLineID] then
						childSkillLineID = recipeSkillLineID
					elseif DRAGONFLIGHT_TO_TWW[recipeSkillLineID] then
						childSkillLineID = DRAGONFLIGHT_TO_TWW[recipeSkillLineID]
					end
				end
			end
		end
	local currentID, currentBonus, currentILvl = GetCurrentEquippedToolForProfession(childSkillLineID, statType)
	local bestLink, bestBonus, bestILvl, bestBag, bestSlot = GetBestProficiencyToolItemID(childSkillLineID, statType)
	if not bestLink and childSkillLineID < MIDNIGHT_SKILLLINE_MIN_ID then
		local otherID = UPGRADE_PROF_MAP[childSkillLineID]
		if otherID then
			bestLink, bestBonus, bestILvl, bestBag, bestSlot = GetBestProficiencyToolItemID(otherID, statType)
			if bestLink then
				currentID, currentBonus, currentILvl = GetCurrentEquippedToolForProfession(otherID, statType)
			end
		end
	end
	local shouldEquip = false
	if bestLink and bestBonus > 0 then
		if not currentID then
			shouldEquip = true
		elseif bestBonus > currentBonus then
			shouldEquip = true
		elseif bestBonus == currentBonus and bestILvl > currentILvl then
			shouldEquip = true
		end
	end
	if shouldEquip then
		if bestBag and bestSlot then
			local itemName = C_Item.GetItemInfo(bestLink)
			local firstBag, firstSlot
			if itemName then
				firstBag, firstSlot = FindFirstItemByName(itemName)
			end
			if firstBag and firstSlot and (firstBag ~= bestBag or firstSlot ~= bestSlot) then
				SwapContainerItems(bestBag, bestSlot, firstBag, firstSlot)
				ui.toolEquipPendingUntil = GetTime() + 1
				C_Timer.After(0.6, function()
					ui.toolEquipPendingUntil = nil
					if InCombatLockdown() then return end
					local curID, curBonus = GetCurrentEquippedToolForProfession(childSkillLineID, statType)
					if not curID or curBonus < bestBonus then
						C_Item.EquipItemByName(bestLink)
						local name = select(2, C_Item.GetItemInfo(bestLink)) or L"Item"
						SilentPrint(L"Msg_EquippedTool" .. name .. " (+" .. bestBonus .. (statType == "P" and ITEM_MOD_MULTICRAFT_SHORT or statType == "I" and ITEM_MOD_INGENUITY_SHORT or ITEM_MOD_RESOURCEFULNESS_SHORT) .. ")")
					end
				end)
				EquipBestAccessory(force, childSkillLineID)
				return false
			end
		end
		C_Item.EquipItemByName(bestLink)
		local name = select(2, C_Item.GetItemInfo(bestLink)) or L"Item"
		SilentPrint(L"Msg_EquippedTool" .. name .. " (+" .. bestBonus .. (statType == "P" and ITEM_MOD_MULTICRAFT_SHORT or statType == "I" and ITEM_MOD_INGENUITY_SHORT or ITEM_MOD_RESOURCEFULNESS_SHORT) .. ")")
	end
	EquipBestAccessory(force, childSkillLineID)
	return true
end
do
	for profID, toolIDs in pairs(PROFESSION_TOOLS_BY_ID) do
		for _, toolID in ipairs(toolIDs) do ITEM_TO_PROFESSION[toolID] = profID end
	end
	for profID, accIDs in pairs(PROFESSION_ACCESSORY1_BY_ID) do
		for _, accID in ipairs(accIDs) do ITEM_TO_PROFESSION[accID] = profID end
	end
	for profID, accIDs in pairs(PROFESSION_ACCESSORY2_BY_ID) do
		for _, accID in ipairs(accIDs) do ITEM_TO_PROFESSION[accID] = profID end
	end
end
local function GetBestToolForProfession(professionID)
	local toolIDs = PROFESSION_TOOLS_BY_ID[professionID] or {}
	if #toolIDs == 0 then return nil end
	local bestLink = nil
	local bestItemLevel = 0
	for bag = 0, NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local itemID = C_Container.GetContainerItemID(bag, slot)
			if itemID then
				for _, targetID in ipairs(toolIDs) do
					if itemID == targetID then
						local link = C_Container.GetContainerItemLink(bag, slot)
						if link then
							local itemLevel = GetRealItemLevelFromLink(link)
							if itemLevel > bestItemLevel then
								bestItemLevel = itemLevel
								bestLink = link
							end
						end
						break
					end
				end
			end
		end
	end
	return bestLink
end
local function GetBestAccessoryForProfession(professionID, accessoryIndex, currentSlotID)
	local accTable = (accessoryIndex == 1)
		and PROFESSION_ACCESSORY1_BY_ID[professionID]
		or PROFESSION_ACCESSORY2_BY_ID[professionID]
	local acc = accTable or {}
	if #acc == 0 then return nil end
	local bestLink, bestILvl = nil, 0
	for bag = 0, NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local itemID = C_Container.GetContainerItemID(bag, slot)
			if itemID then
				for _, targetID in ipairs(acc) do
					if itemID == targetID then
						local link = C_Container.GetContainerItemLink(bag, slot)
						if link then
							local ilvl = GetRealItemLevelFromLink(link)
							if ilvl > bestILvl then bestILvl, bestLink = ilvl, link end
						end
						break
					end
				end
			end
		end
	end
	if not bestLink then
		for _, slotID in ipairs({21, 22, 24, 25}) do
			if slotID ~= currentSlotID then
				local link = GetInventoryItemLink("player", slotID)
				if link then
					local itemID = tonumber(link:match("item:(%d+)"))
					if itemID then
						for _, targetID in ipairs(acc) do
							if itemID == targetID then
								local ilvl = GetRealItemLevelFromLink(link)
								if ilvl > bestILvl then bestILvl, bestLink = ilvl, link end
								break
							end
						end
					end
				end
			end
		end
	end
	return bestLink
end
local lastRestoreTime = 0
local function RestoreHighVersionGear()
	if not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoEquipProficiencyTool) then return end
	local now = GetTime()
	if now - lastRestoreTime < 1 then return end
	lastRestoreTime = now
	if InCombatLockdown() then return end
	local anyChanged = false
	for _, slotID in ipairs({20, 23}) do
		local link = GetInventoryItemLink("player", slotID)
		if link then
			local itemID = tonumber(link:match("item:(%d+)"))
			if itemID and ITEM_TO_PROFESSION[itemID] then
				local prof = ITEM_TO_PROFESSION[itemID]
				local targetProf = prof
				if prof and prof <= MIDNIGHT_SKILLLINE_MIN_ID and UPGRADE_PROF_MAP[prof] then
					targetProf = UPGRADE_PROF_MAP[prof]
				end
				if targetProf then
					local currentLink = GetInventoryItemLink("player", slotID)
					local currentILvl = currentLink and GetRealItemLevelFromLink(currentLink) or 0
					local bestLink = GetBestToolForProfession(targetProf)
					if bestLink then
						local bestILvl = GetRealItemLevelFromLink(bestLink)
						if bestILvl > currentILvl then
							C_Item.EquipItemByName(bestLink)
							anyChanged = true
						end
					end
				end
			end
		end
	end
	local SLOT_TO_ACC_TYPE = {
		[21] = 1,
		[22] = 2,
		[24] = 1,
		[25] = 2,
	}
	for _, slotID in ipairs({21, 22, 24, 25}) do
		local link = GetInventoryItemLink("player", slotID)
		if link then
			local itemID = tonumber(link:match("item:(%d+)"))
			if itemID and ITEM_TO_PROFESSION[itemID] then
				local prof = ITEM_TO_PROFESSION[itemID]
				if prof and prof <= MIDNIGHT_SKILLLINE_MIN_ID and UPGRADE_PROF_MAP[prof] then
					local highProf = UPGRADE_PROF_MAP[prof]
					local accType = SLOT_TO_ACC_TYPE[slotID]
					local bestLink = GetBestAccessoryForProfession(highProf, accType, slotID)
					if bestLink then
						local alreadyEquipped = false
						for _, checkSlot in ipairs({21, 22, 24, 25}) do
							if checkSlot ~= slotID then
								local checkLink = GetInventoryItemLink("player", checkSlot)
								if checkLink then
									local checkID = tonumber(checkLink:match("item:(%d+)"))
									if checkID == tonumber(bestLink:match("item:(%d+)")) then
										alreadyEquipped = true
										break
									end
								end
							end
						end
						if not alreadyEquipped and GetInventoryItemLink("player", slotID) ~= bestLink then
							C_Item.EquipItemByName(bestLink)
							anyChanged = true
						end
					end
				end
			end
		end
	end
	if anyChanged then
		SilentPrint(L"Msg_RestoredGear")
	end
end
local professionCloseFrame = CreateFrame("Frame")
professionCloseFrame:RegisterEvent("TRADE_SKILL_CLOSE")
professionCloseFrame:SetScript("OnEvent", function()
	RestoreHighVersionGear()
end)
S.EquipBestProficiencyTool = EquipBestProficiencyTool