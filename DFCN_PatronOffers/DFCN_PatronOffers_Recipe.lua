local ADDON_NAME, T = ...
local S = T.shared
local CHILD_TO_CURRENCY_ID, FINISHING_ITEM_ID, HasAuctionator, KNOWLEDGE_ITEMS, OPTIMAL_FINISHING_ITEMS = S.CHILD_TO_CURRENCY_ID, S.FINISHING_ITEM_ID, S.HasAuctionator, S.KNOWLEDGE_ITEMS, S.OPTIMAL_FINISHING_ITEMS
local L, MIDNIGHT_CHEST_ITEM_ID, MIDNIGHT_GOLDSTAR_ITEM_ID, SilentPrint = S.L, S.MIDNIGHT_CHEST_ITEM_ID, S.MIDNIGHT_GOLDSTAR_ITEM_ID, S.SilentPrint
local UPGRADE_PROF_MAP, ui = S.UPGRADE_PROF_MAP, S.ui
local function UpdateProfessionCurrencyDisplay()
	if not ui or not ui.currencyDisplay then return end
	local childID = C_TradeSkillUI and C_TradeSkillUI.GetProfessionChildSkillLineID()
	if not childID or childID == 0 then
		ui.currencyDisplay:Hide()
		return
	end
	local highProf = UPGRADE_PROF_MAP and UPGRADE_PROF_MAP[childID] or childID
	local currencyID = CHILD_TO_CURRENCY_ID[highProf]
	if not currencyID then
		ui.currencyDisplay:Hide()
		return
	end
	local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(currencyID)
	if not info or not info.quantity then
		ui.currencyDisplay:Hide()
		return
	end
	local quantity = info.quantity
	local iconFileID = info.iconFileID or 4643975
	if ui.currencyDisplay.currencyIcon then
		ui.currencyDisplay.currencyIcon:SetTexture(iconFileID)
	end
	if ui.currencyDisplay.currencyText then
		ui.currencyDisplay.currencyText:SetText(quantity)
		if quantity >= 600 then
			ui.currencyDisplay.currencyText:SetTextColor(0, 1, 0)
		else
			ui.currencyDisplay.currencyText:SetTextColor(1, 1, 1)
		end
	end
	ui.currencyDisplay:Show()
end
local currencyEventFrame = CreateFrame("Frame")
currencyEventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
currencyEventFrame:SetScript("OnEvent", function()
	if ui and ui.currencyDisplay and ui.currencyDisplay:IsShown() then
		UpdateProfessionCurrencyDisplay()
	end
end)
local function SwitchActionBarIfNeeded()
	if not DFCN_PatronOffersDB.autoSwitchActionBar then return end
	if InCombatLockdown() then return end
	local page = DFCN_PatronOffersDB.switchActionBarPage
	if page and page >= 2 and page <= 6 then
		ChangeActionBarPage(page)
	end
end
local function SafeGetMoneyString(amount, includePlus)
	if not amount or type(amount) ~= "number" then
		return "0g"
	end
	local ok, result = pcall(GetMoneyString, amount, includePlus)
	if ok then
		return result
	else
		local copper = amount % 100
		local silver = math.floor((amount % 10000) / 100)
		local gold = math.floor(amount / 10000)
		local parts = {}
		if gold > 0 then table.insert(parts, gold .. "g") end
		if silver > 0 then table.insert(parts, silver .. "s") end
		if copper > 0 then table.insert(parts, copper .. "c") end
		if #parts == 0 then parts = {"0g"} end
		return table.concat(parts)
	end
end
local function CalculateItemValue(itemID)
	if HasAuctionator() then
		local vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID and Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
		local ahPrice = Auctionator.API.v1.GetAuctionPriceByItemID(AUCTIONATOR_L_REAGENT_SEARCH, itemID)
		if vendorPrice and vendorPrice > 0 and ahPrice then
			return math.min(vendorPrice, ahPrice)
		elseif vendorPrice and vendorPrice > 0 then
			return vendorPrice
		elseif ahPrice then
			return ahPrice
		end
	end
	return 0
end
local function GetEffectiveRewardValues(professionID)
	local db = DFCN_PatronOffersDB
	local values = {
		knowledgeValue1 = db.knowledgeValue1,
		knowledgeValue2 = db.knowledgeValue2,
		currencyValue30 = db.currencyValue30,
		chestValue = db.chestValue,
		goldStarValue = db.goldStarValue,
	}
	if professionID and (db.specEnabled or {})[professionID] then
		for k in pairs(values) do
			values[k] = 0
		end
		local t = db.specRewardValues and db.specRewardValues[professionID]
		if t then
			for k in pairs(values) do
				if t[k] ~= nil then values[k] = t[k] end
			end
		end
	end
	return values
end
local function CalculateOrderRewardValue(o)
	local values = GetEffectiveRewardValues(o and o.baseProfessionID)
	local isMidnight = o.isMidnightOrder
	local v1 = isMidnight and (values.knowledgeValue1 or 0) or 0
	local v2 = isMidnight and (values.knowledgeValue2 or 0) or 0
	local vc = isMidnight and (values.currencyValue30 or 0) or 0
	local vchest = isMidnight and (values.chestValue or 0) or 0
	local vgoldstar = isMidnight and (values.goldStarValue or 0) or 0
	local total = 0
	for _, reward in ipairs(o.npcOrderRewards or {}) do
		if reward.currencyType then
			total = total + vc * (reward.count or 0) / 30
		elseif reward.itemLink then
			local itemID = tonumber(reward.itemLink:match("item:(%d+)"))
			if itemID then
				local pt = KNOWLEDGE_ITEMS[itemID]
				local pv
				if pt == 1 then
					pv = v1
				elseif pt == 2 then
					pv = v2
				elseif itemID == MIDNIGHT_GOLDSTAR_ITEM_ID then
					pv = vgoldstar
				elseif itemID == MIDNIGHT_CHEST_ITEM_ID then
					pv = vchest
				end
				if pv then
					total = total + pv * (reward.count or 1)
				else
					total = total + CalculateItemValue(itemID) * (reward.count or 1)
				end
			end
		end
	end
	return total
end
local function GetLowestCostReagentInfo(reagents)
	local cheapestItemID, cheapestPrice, cheapestQuality = nil, math.huge, 1
	for _, reagent in ipairs(reagents) do
		local itemID = reagent.itemID
		if itemID then
			local price = CalculateItemValue(itemID)
			if price and price > 0 then
				if price < cheapestPrice then
					cheapestPrice = price
					cheapestItemID = itemID
					cheapestQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1
				elseif price == cheapestPrice then
					local q = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1
					if q > cheapestQuality then
						cheapestItemID = itemID
						cheapestQuality = q
					end
				end
			end
		end
	end
	if cheapestPrice == math.huge then
		local first = reagents[1]
		if first and first.itemID then
			cheapestItemID = first.itemID
			cheapestQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(first.itemID) or 1
			cheapestPrice = 0
		end
	end
	return cheapestItemID, cheapestPrice, cheapestQuality
end
local function GetQualityVersionsFromReagents(reagents)
	local byQuality = {}
	for _, reagent in ipairs(reagents) do
		local itemID = reagent.itemID
		if itemID then
			local quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1
			byQuality[quality] = { itemID = itemID, quality = quality }
		end
	end
	local result = {}
	for q = 1, 5 do
		if byQuality[q] then
			table.insert(result, byQuality[q])
		end
	end
	return result
end
local function GetReagentCount(itemID, specificQuality)
	local baseQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID)
	if specificQuality and baseQuality and baseQuality >= 1 and baseQuality <= 3 then
		local baseID = itemID - (baseQuality - 1)
		local targetID = baseID + (specificQuality - 1)
		return C_Item.GetItemCount(targetID, true, false, true, true)
	end
	if baseQuality and baseQuality >= 1 and baseQuality <= 3 then
		local baseID = itemID - (baseQuality - 1)
		local total = 0
		for ql = 1, 3 do
			total = total + C_Item.GetItemCount(baseID + (ql - 1), true, false, true, true)
		end
		return total
	else
		return C_Item.GetItemCount(itemID, true, false, true, true)
	end
end
local function CheckMaterialsWithoutAuctionator(orderInfo)
	if not orderInfo.recipeSchematic then return true end
	for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
		if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
			local required = slot.quantityRequired
			local satisfied = false
			for _, reagent in ipairs(slot.reagents) do
				local itemID = reagent.itemID
				if itemID then
					local playerHas = GetReagentCount(itemID, nil)
					if playerHas >= required then
						satisfied = true
						break
					end
				end
			end
			if not satisfied then
				return true
			end
		end
	end
	return false
end
local function IsOrderMissingReagents(orderInfo)
	if not orderInfo.recipeSchematic then return true end
	local optimalMix = orderInfo.optimalMix
	if not optimalMix and orderInfo.orderID and ui and ui.orderList then
		for _, po in ipairs(ui.orderList) do
			if po.orderID == orderInfo.orderID then
				optimalMix = po.optimalMix
				break
			end
		end
	end
	if optimalMix and optimalMix.slots then
		for _, entries in pairs(optimalMix.slots) do
			for _, entry in ipairs(entries) do
				if GetReagentCount(entry.itemID, entry.quality) < entry.quantity then
					return true
				end
			end
		end
		return false
	end
	if HasAuctionator() then
		local ignorePriceDiff = DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff or false
		local threshold = (DFCN_PatronOffersDB and DFCN_PatronOffersDB.priceDiffThreshold) or 10000
		for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
			if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
				local requiredQuantity = slot.quantityRequired
				local reagents = slot.reagents
				if not ignorePriceDiff then
					local cheapestItemID, _, cheapestQuality = GetLowestCostReagentInfo(reagents)
					if cheapestItemID then
						local playerHasQuantity = GetReagentCount(cheapestItemID, cheapestQuality)
						if playerHasQuantity < requiredQuantity then
							return true
						end
					else
						return true
					end
				else
					local priceList = {}
					for _, reagent in ipairs(reagents) do
						local itemID = reagent.itemID
						if itemID then
							local price = CalculateItemValue(itemID) or 0
							local quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1
							table.insert(priceList, { itemID = itemID, price = price, quality = quality })
						end
					end
					table.sort(priceList, function(a, b) return a.price < b.price end)
					local cheapest = priceList[1]
					if not cheapest then
						return true
					end
					local playerHasCheapest = GetReagentCount(cheapest.itemID, cheapest.quality)
					if playerHasCheapest >= requiredQuantity then
					else
						local foundAlternative = false
						for _, candidate in ipairs(priceList) do
							if candidate.itemID ~= cheapest.itemID then
								local priceDiff = candidate.price - cheapest.price
								if priceDiff <= threshold then
									local playerHas = GetReagentCount(candidate.itemID, candidate.quality)
									if playerHas >= requiredQuantity then
										foundAlternative = true
										break
									end
								end
							end
						end
						if not foundAlternative then
							return true
						end
					end
				end
			end
		end
		return false
	else
		return CheckMaterialsWithoutAuctionator(orderInfo)
	end
end
local function GetOrderGuestMaterialsValue(orderInfo)
	if not orderInfo or not orderInfo.reagents then
		return 0
	end
	local isGuestSlot = {}
	if orderInfo.recipeSchematic and orderInfo.recipeSchematic.reagentSlotSchematics then
		for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
			if slot.required and slot.cover == true then
				isGuestSlot[slot.slotIndex] = true
			end
		end
	end
	local total = 0
	for _, reagent in ipairs(orderInfo.reagents) do
		local slotIndex = reagent.slotIndex
		if isGuestSlot[slotIndex] and reagent.reagentInfo then
			local ri = reagent.reagentInfo
			local itemID = ri.reagent and ri.reagent.itemID
			if itemID then
				local quantity = ri.quantity or 1
				local price = CalculateItemValue(itemID)
				if price and price > 0 then
					total = total + price * quantity
				end
			end
		end
	end
	return total
end
local function ShouldUseFinishingItem(orderInfo)
	if not DFCN_PatronOffersDB.autoUseFinishingItem then return false end
	local guestValue = GetOrderGuestMaterialsValue(orderInfo)
	local threshold = DFCN_PatronOffersDB.finishingItemThreshold or (1500 * 10000)
	if guestValue < threshold then return false end
	local count = C_Item.GetItemCount(FINISHING_ITEM_ID, true, false, true, true)
	if not count or count == 0 then return false end
	return true
end
local function EnsureOrderSchematic(order)
	if not order then return order end
	if order.recipeSchematic then return order end
	local spellID = order.spellID or (order.recipeInfo and order.recipeInfo.spellID)
	if not spellID then return order end
	local schematic = C_TradeSkillUI.GetRecipeSchematic(spellID, order and order.isRecraft)
	if schematic then
		order.recipeSchematic = schematic
		if order.reagents then
			for _, reagentInfo in ipairs(order.reagents) do
				local slotIndex = reagentInfo.slotIndex
				for _, slot in ipairs(schematic.reagentSlotSchematics) do
					if slot.slotIndex == slotIndex then
						slot.cover = true
						break
					end
				end
			end
		end
	end
	return order
end
local function ApplyFinishingItemToCurrentOrder()
	local orderView = ProfessionsFrame and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage.OrderView
	if not orderView or not orderView:IsShown() then return false end
	local order = orderView.order
	if not order then return false end
	order = EnsureOrderSchematic(order)
	local existingMix = order.optimalMix
	if not existingMix and order.orderID and ui and ui.orderList then
		for _, po in ipairs(ui.orderList) do
			if po.orderID == order.orderID then
				existingMix = po.optimalMix
				break
			end
		end
	end
	if existingMix and existingMix.finishingItemID then return false end
	local schematic = order.recipeSchematic
	if schematic and schematic.reagentSlotSchematics then
		local supported = false
		for _, slot in ipairs(schematic.reagentSlotSchematics) do
			if slot.reagents then
				for _, reagent in ipairs(slot.reagents) do
					if reagent.itemID == FINISHING_ITEM_ID then
						supported = true
						break
					end
				end
			end
			if supported then break end
		end
		if not supported then return false end
	else
		return false
	end
	local guestValue = GetOrderGuestMaterialsValue(order)
	local threshold = DFCN_PatronOffersDB.finishingItemThreshold or (1500 * 10000)	
	if not ShouldUseFinishingItem(order) then return false end	
	local schematicForm = orderView.OrderDetails and orderView.OrderDetails.SchematicForm
	if not schematicForm or not schematicForm.transaction then return false end
	local transaction = schematicForm.transaction
	local recipeID = order.recipeInfo and order.recipeInfo.recipeID or order.spellID
	local skillLineAbilityID = order.skillLineAbilityID or (order.recipeInfo and order.recipeInfo.skillLineAbilityID)
	local function isSlotLocked(slotFrame)
		if not recipeID or not skillLineAbilityID then return true end
		local slotIndex = slotFrame:GetSlotIndex()
		if not slotIndex then return true end
		local schematic = order.recipeSchematic
		if not schematic then return true end
		local schemSlot = nil
		for _, ss in ipairs(schematic.reagentSlotSchematics) do
			if ss.slotIndex == slotIndex then
				schemSlot = ss
				break
			end
		end
		if not schemSlot or not schemSlot.slotInfo or not schemSlot.slotInfo.mcrSlotID then
			return true
		end
		local locked = C_TradeSkillUI.GetReagentSlotStatus(
			schemSlot.slotInfo.mcrSlotID,
			recipeID,
			skillLineAbilityID
		)
		return locked
	end
	local finishingSlots = schematicForm:GetSlotsByReagentType(Enum.CraftingReagentType.Finishing)
	if not finishingSlots or #finishingSlots == 0 then return false end
	local targetSlot = nil
	for _, slot in ipairs(finishingSlots) do
		if not isSlotLocked(slot) then
			targetSlot = slot
			break
		end
	end
	if not targetSlot then return false end
	local slotIndex = targetSlot:GetSlotIndex()
	if not slotIndex then return false end
	local requiredQty = 1
	if order.recipeSchematic and order.recipeSchematic.reagentSlotSchematics then
		for _, ss in ipairs(order.recipeSchematic.reagentSlotSchematics) do
			if ss.slotIndex == slotIndex then
				requiredQty = ss.quantityRequired or 1
				break
			end
		end
	end
	local reagentInfo = { itemID = FINISHING_ITEM_ID }
	targetSlot:SetReagent(reagentInfo)
	targetSlot:Update()
	if transaction.OverwriteAllocation then
		transaction:OverwriteAllocation(slotIndex, reagentInfo, requiredQty)
		if transaction.SetManuallyAllocated then
			transaction:SetManuallyAllocated(true)
		end
	end
	if schematicForm.TriggerEvent then
		schematicForm:TriggerEvent(ProfessionsRecipeSchematicFormMixin.Event.AllocationsModified)
	end
	local finishingItemLink = select(2, C_Item.GetItemInfo(FINISHING_ITEM_ID)) or ("|T133004:14:14|t" .. FINISHING_ITEM_ID)
	local guestValueStr = SafeGetMoneyString(guestValue, true)
	local thresholdStr = SafeGetMoneyString(threshold, true)
	SilentPrint(string.format(L"Msg_AutoFinishing", guestValueStr, thresholdStr, finishingItemLink))
	return true
end
local function RefreshHeaderFilterTexts(activeFilters)
	if not ui then return end
	if not activeFilters then
		local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
		local professionID = professionInfo and professionInfo.professionID or 0
		local enablePerSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[professionID] or false
		if enablePerSpec then
			activeFilters = DFCN_PatronOffersDB.specFilters[professionID] or {}
		else
			activeFilters = DFCN_PatronOffersDB.filters
		end
	end
	local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
	local professionID = professionInfo and professionInfo.professionID or 0
	local enablePerSpec = (DFCN_PatronOffersDB.specEnabled or {})[professionID] or false
	local baseText = L"You craft/provide:"
	if enablePerSpec and professionInfo.professionName and professionInfo.professionName ~= "" then
		baseText = baseText .. "|cff00ff00" .. professionInfo.professionName .. "|r"
	end
	local parts = {}
	if activeFilters.unlearned then
		table.insert(parts, L"Unlearned")
	end
	if activeFilters.needFocus then
		table.insert(parts, L"FocusCost")
	end
	if activeFilters.profitBelow then
		local thresholdGold = math.floor((activeFilters.profitThreshold or 0) / 10000)
		table.insert(parts, "<" .. thresholdGold .. "G")
	end
	local suffix = ""
	if #parts > 0 then
		suffix = " |Tinterface\\common\\voicechat-muted:12:12:|t|cffff0000" .. table.concat(parts, "/") .. "|r"
	end
	if ui.headers and ui.headers[1] then
		ui.headers[1]:SetText(baseText .. suffix)
	end
	if ui.summaryCraftHeader and ui.summaryCraftHeader.textLabel then
		ui.summaryCraftHeader.textLabel:SetText(baseText .. suffix)
	end
end
local function CalculateReagentsTotal(recipeSchematic)
	local totalCost = 0
	local hasUnknownPrice = false
	for _, slot in ipairs(recipeSchematic.reagentSlotSchematics) do
		if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
			local cheapestPrice = math.huge
			for _, reagent in ipairs(slot.reagents) do
				local itemID = reagent.itemID
				if itemID then
					local price = CalculateItemValue(itemID)
					if price and price > 0 then
						cheapestPrice = math.min(cheapestPrice, price)
					else
						hasUnknownPrice = true
					end
				end
			end
			if cheapestPrice == math.huge then
				hasUnknownPrice = true
			else
				totalCost = totalCost + (cheapestPrice * slot.quantityRequired)
			end
		end
	end
	return totalCost, hasUnknownPrice
end
local function iterReagentOptions(list, index)
	index = (index or 0) + 1
	local entry = list and list[index]
	if not entry then return nil end
	local itemID, currencyID = entry.itemID, entry.currencyID
	local count, qualityText = 0, nil
	if itemID then
		count = C_Item.GetItemCount(itemID, true, false, true, true)
	elseif currencyID then
		local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(currencyID)
		count = currencyInfo and currencyInfo.quantity or 0
	end
	return index, count, qualityText, itemID, currencyID
end
local MODIFIED_SLOT_TYPE = Enum.TradeskillSlotDataType.ModifiedReagent
local function GetItemQualityAtlas(itemID)
	local _, link = C_Item.GetItemInfo(itemID)
	if not link then return nil end
	local iconTag = link:match("|A:([^|]+)|a")
	if not iconTag then return nil end
	return iconTag:match("^([^:]+)")
end
local function ComputeOptimalMix(baseReagents, schematicReagentSlots, coverMap, recipeID, minQuality, priceThreshold, finSlot, finCandidates, maxQuality)
	local GetCraftingOperationInfo = C_TradeSkillUI.GetCraftingOperationInfo
	local qualitySlots, fixedEntries = {}, {}
	local fixedCost = 0
	for i = 1, #schematicReagentSlots do
		local rs = schematicReagentSlots[i]
		if rs.reagentType == Enum.CraftingReagentType.Basic and rs.required and not coverMap[rs] then
			local priced = {}
			for j = 1, #rs.reagents do
				local r = rs.reagents[j]
				if r.itemID then
					local price = CalculateItemValue(r.itemID)
					if price and price > 0 then
						priced[#priced + 1] = {
							itemID = r.itemID,
							quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(r.itemID) or 1,
							price = price,
						}
					end
				end
			end
			table.sort(priced, function(a, b)
				if a.price == b.price then
					return a.quality > b.quality
				end
				return a.price < b.price
			end)
			local baseVersion = priced[1]
			if not baseVersion and rs.reagents[1] and rs.reagents[1].itemID then
				baseVersion = {
					itemID = rs.reagents[1].itemID,
					quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(rs.reagents[1].itemID) or 1,
					price = 0,
				}
			end
			if not baseVersion then return nil end
			local candidates = { baseVersion }
			for j = 2, #priced do
				if priced[j].price - baseVersion.price <= priceThreshold then
					candidates[#candidates + 1] = priced[j]
				end
			end
			if rs.dataSlotType == MODIFIED_SLOT_TYPE and not rs.locked and #candidates > 1 then
				qualitySlots[#qualitySlots + 1] = {
					slotIndex = rs.slotIndex,
					dataSlotIndex = rs.dataSlotIndex,
					quantityRequired = rs.quantityRequired,
					candidates = candidates,
				}
			else
				fixedCost = fixedCost + baseVersion.price * rs.quantityRequired
				if rs.dataSlotType == MODIFIED_SLOT_TYPE and not rs.locked then
					fixedEntries[#fixedEntries + 1] = {
						itemID = baseVersion.itemID,
						dataSlotIndex = rs.dataSlotIndex,
						quantity = rs.quantityRequired,
					}
				end
			end
		end
	end
	if #qualitySlots == 0 and not finSlot then return nil end
	local finQty = 1
	if finSlot and type(finSlot.quantityRequired) == "number" and finSlot.quantityRequired >= 1 then
		finQty = finSlot.quantityRequired
	end
	local comboCount = 1
	for i = 1, #qualitySlots do
		local n, q = #qualitySlots[i].candidates, qualitySlots[i].quantityRequired
		local c = 1
		for k = 1, q do
			c = c * (n + k - 1) / k
		end
		comboCount = comboCount * math.floor(c + 0.5)
		if comboCount > 300 then return nil end
	end
	local distributions = {}
	for i = 1, #qualitySlots do
		local qs = qualitySlots[i]
		local list, counts = {}, {}
		local function Rec(pos, remain)
			if pos == #qs.candidates then
				counts[pos] = remain
				local snapshot = {}
				for j = 1, pos do snapshot[j] = counts[j] end
				list[#list + 1] = snapshot
				return
			end
			for k = 0, remain do
				counts[pos] = k
				Rec(pos + 1, remain - k)
			end
		end
		Rec(1, qs.quantityRequired)
		distributions[i] = list
	end
	local combos = {}
	local function CollectCombos(index, chosen, cost)
		if index <= #qualitySlots then
			local qs = qualitySlots[index]
			local list = distributions[index]
			for i = 1, #list do
				local dist = list[i]
				local c = cost
				for j = 1, #qs.candidates do
					local qty = dist[j]
					if qty > 0 then
						c = c + qs.candidates[j].price * qty
					end
				end
				chosen[index] = dist
				CollectCombos(index + 1, chosen, c)
			end
			return
		end
		local snap = {}
		for i = 1, #chosen do snap[i] = chosen[i] end
		combos[#combos + 1] = {cost = cost, dist = snap}
	end
	CollectCombos(1, {}, fixedCost)
	table.sort(combos, function(a, b) return a.cost < b.cost end)
	local function BuildReagents(combo)
		local testReagents, count = {}, 0
		for i = 1, #baseReagents do
			count = count + 1
			testReagents[count] = baseReagents[i]
		end
		for i = 1, #fixedEntries do
			local f = fixedEntries[i]
			count = count + 1
			local entry = {itemID = f.itemID, dataSlotIndex = f.dataSlotIndex, quantity = f.quantity}
			entry.reagent = entry
			testReagents[count] = entry
		end
		local slots = {}
		for i = 1, #qualitySlots do
			local qs = qualitySlots[i]
			local dist = combo.dist[i]
			local entries = {}
			for j = 1, #qs.candidates do
				local qty = dist[j]
				if qty > 0 then
					local candidate = qs.candidates[j]
					count = count + 1
					local entry = {itemID = candidate.itemID, dataSlotIndex = qs.dataSlotIndex, quantity = qty}
					entry.reagent = entry
					testReagents[count] = entry
					entries[#entries + 1] = {
						itemID = candidate.itemID,
						quality = candidate.quality,
						quantity = qty,
					}
				end
			end
			slots[qs.slotIndex] = entries
		end
		return testReagents, count, slots
	end
	local function EvalInfo(testReagents, count, finCandidate)
		if finCandidate then
			local entry = {itemID = finCandidate.itemID, dataSlotIndex = finSlot.dataSlotIndex, quantity = finQty}
			entry.reagent = entry
			testReagents[count + 1] = entry
			local ci = securecall(GetCraftingOperationInfo, recipeID, testReagents, nil, false)
			testReagents[count + 1] = nil
			return ci
		end
		return securecall(GetCraftingOperationInfo, recipeID, testReagents, nil, false)
	end
	local function MeetsMinQuality(ci)
		return ci and ci.craftingQuality and ci.craftingQuality >= minQuality
	end
	local function IsSkillNumber(v)
		return type(v) == "number" and not issecretvalue(v)
	end
	local qualityCap = math.huge
	if IsSkillNumber(maxQuality) and maxQuality > 0 then
		qualityCap = maxQuality
	end
	local maxDist = {}
	local maxCost = fixedCost
	for i = 1, #qualitySlots do
		local qs = qualitySlots[i]
		local bestJ, bestQ = 1, -1
		for j = 1, #qs.candidates do
			local q = qs.candidates[j].quality or 0
			if q > bestQ then
				bestQ, bestJ = q, j
			end
		end
		local dist = {}
		for j = 1, #qs.candidates do dist[j] = 0 end
		dist[bestJ] = qs.quantityRequired
		maxDist[i] = dist
		maxCost = maxCost + qs.candidates[bestJ].price * qs.quantityRequired
	end
	local maxCombo = {cost = maxCost, dist = maxDist}
	local maxReagents, maxCount = BuildReagents(maxCombo)
	local maxBaseCi = EvalInfo(maxReagents, maxCount, nil)
	local maxBaseOK = MeetsMinQuality(maxBaseCi)
	local bestCost, bestSlots, bestFin
	local fastUsed = false
	local fastFailed = false
	if IsSkillNumber(maxBaseCi and maxBaseCi.quality) then
		local baseDist = {}
		local baseComboCost = fixedCost
		for i = 1, #qualitySlots do
			local qs = qualitySlots[i]
			local dist = {}
			for j = 1, #qs.candidates do dist[j] = 0 end
			dist[1] = qs.quantityRequired
			baseDist[i] = dist
			baseComboCost = baseComboCost + qs.candidates[1].price * qs.quantityRequired
		end
		local baseCombo = {cost = baseComboCost, dist = baseDist}
		local baseReagents, baseCount = BuildReagents(baseCombo)
		local baseCi = EvalInfo(baseReagents, baseCount, nil)
		local fastOK = baseCi and IsSkillNumber(baseCi.quality)
		local baseQuality = fastOK and baseCi.quality or 0
		local perUnitDelta = {}
		if fastOK then
			for i = 1, #qualitySlots do
				local qs = qualitySlots[i]
				local qtyRequired = qs.quantityRequired
				if type(qtyRequired) ~= "number" or qtyRequired < 1 then
					fastOK = false
					break
				end
				local deltas = {}
				for j = 1, #qs.candidates do deltas[j] = 0 end
				for j = 2, #qs.candidates do
					local vdist = {}
					for s = 1, #qualitySlots do
						if s == i then
							local arr = {}
							for k = 1, #qs.candidates do arr[k] = 0 end
							arr[j] = qtyRequired
							vdist[s] = arr
						else
							vdist[s] = baseDist[s]
						end
					end
					local tr, cnt = BuildReagents({cost = 0, dist = vdist})
					local ci = EvalInfo(tr, cnt, nil)
					if ci and IsSkillNumber(ci.quality) then
						deltas[j] = (ci.quality - baseQuality) / qtyRequired
					else
						fastOK = false
						break
					end
				end
				if not fastOK then break end
				perUnitDelta[i] = deltas
			end
		end
		local function PredictSkill(combo)
			local skill = baseQuality
			for i = 1, #qualitySlots do
				local dist = combo.dist[i]
				local deltas = perUnitDelta[i]
				for j = 2, #qualitySlots[i].candidates do
					local qty = dist[j]
					if qty > 0 then
						skill = skill + deltas[j] * qty
					end
				end
			end
			if skill > qualityCap then skill = qualityCap end
			return skill
		end
		if fastOK then
			local predictedSkill = {}
			local bestIdx = {}
			local bx, bs = 1, -math.huge
			for i = 1, #combos do
				local sk = PredictSkill(combos[i])
				predictedSkill[i] = sk
				if sk > bs then
					bs = sk
					bx = i
				end
				bestIdx[i] = bx
			end
			local maxPred = predictedSkill[bestIdx[#combos]]
			if maxPred and maxPred > qualityCap then maxPred = qualityCap end
			if type(maxPred) ~= "number" or math.abs(maxPred - maxBaseCi.quality) > 0.01 then
				fastOK = false
			end
			local finDelta = {}
			if fastOK and finSlot and finCandidates then
				for k = 1, #finCandidates do
					local ci = EvalInfo(baseReagents, baseCount, finCandidates[k])
					if ci and IsSkillNumber(ci.quality) then
						local d = ci.quality - baseQuality
						if d > 0 then
							finDelta[k] = d
						else
							fastOK = false
							break
						end
					else
						fastOK = false
						break
					end
				end
			end
			if fastOK then
				local function EvalComboByIndex(idx, finCandidate, expectedDelta)
					local combo = combos[idx]
					local tr, cnt, slots = BuildReagents(combo)
					local ci = EvalInfo(tr, cnt, finCandidate)
					if not ci or not IsSkillNumber(ci.quality) then
						return false, nil, true
					end
					local expected = predictedSkill[idx] + (expectedDelta or 0)
					if expected > qualityCap then expected = qualityCap end
					if math.abs(ci.quality - expected) > 0.01 then
						return false, nil, true
					end
					return MeetsMinQuality(ci), slots, false
				end
				local function FindCheapestBinary(finCandidate, expectedDelta)
					local n = #combos
					if n < 1 then return nil, nil, false end
					local cache = {}
					local function EvalCached(idx)
						local c = cache[idx]
						if not c then
							local ok, slots, mm = EvalComboByIndex(idx, finCandidate, expectedDelta)
							c = {ok = ok, slots = slots, mismatch = mm}
							cache[idx] = c
						end
						return c
					end
					local top = EvalCached(bestIdx[n])
					if top.mismatch then return nil, nil, true end
					if not top.ok then return nil, nil, false end
					local lo, hi = 1, n
					while lo < hi do
						local mid = math.floor((lo + hi) / 2)
						local c = EvalCached(bestIdx[mid])
						if c.mismatch then return nil, nil, true end
						if c.ok then
							hi = mid
						else
							lo = mid + 1
						end
					end
					local idx = bestIdx[lo]
					local fin = EvalCached(idx)
					if fin.mismatch then return nil, nil, true end
					if not fin.ok then return nil, nil, false end
					return idx, fin.slots, false
				end
				if maxBaseOK then
					local baseIdx, baseSlots, baseMismatch = FindCheapestBinary(nil, 0)
					if baseMismatch then
						fastFailed = true
					elseif baseIdx then
						bestCost = combos[baseIdx].cost
						bestSlots = baseSlots
						bestFin = nil
					end
				end
				if not fastFailed and finSlot and finCandidates then
					for k = 1, #finCandidates do
						local fc = finCandidates[k]
						local finCost = fc.price * finQty
						local cheapestTotal = combos[1] and (combos[1].cost + finCost) or (fixedCost + finCost)
						if not bestCost or cheapestTotal < bestCost then
							local idx, slots, mismatch = FindCheapestBinary(fc, finDelta[k])
							if mismatch then
								fastFailed = true
								break
							end
							if idx then
								local total = combos[idx].cost + finCost
								if not bestCost or total < bestCost then
									bestCost = total
									bestFin = fc
									local chosenSlots = {}
									for key, v in pairs(slots) do chosenSlots[key] = v end
									chosenSlots[finSlot.slotIndex] = {{
										itemID = fc.itemID,
										quality = fc.quality,
										quantity = finQty,
									}}
									bestSlots = chosenSlots
								end
							end
						end
					end
				end
				if not fastFailed then
					fastUsed = true
				end
			end
		end
	end
	if fastFailed then
		bestCost, bestSlots, bestFin = nil, nil, nil
	end
	if not fastUsed then
		if maxBaseOK then
			for i = 1, #combos do
				local combo = combos[i]
				if bestCost and combo.cost >= bestCost then break end
				local tr, cnt, slots = BuildReagents(combo)
				if MeetsMinQuality(EvalInfo(tr, cnt, nil)) then
					bestCost = combo.cost
					bestSlots = slots
					bestFin = nil
					break
				end
			end
		end
		if finSlot and finCandidates then
			for k = 1, #finCandidates do
				local fc = finCandidates[k]
				local finCost = fc.price * finQty
				local cheapestTotal = combos[1] and (combos[1].cost + finCost) or (fixedCost + finCost)
				if not bestCost or cheapestTotal < bestCost then
					local finOK = maxBaseOK or MeetsMinQuality(EvalInfo(maxReagents, maxCount, fc))
					if finOK then
						for i = 1, #combos do
							local combo = combos[i]
							local total = combo.cost + finCost
							if bestCost and total >= bestCost then break end
							local tr, cnt, slots = BuildReagents(combo)
							if MeetsMinQuality(EvalInfo(tr, cnt, fc)) then
								bestCost = total
								bestFin = fc
								local chosenSlots = {}
								for key, v in pairs(slots) do chosenSlots[key] = v end
								chosenSlots[finSlot.slotIndex] = {{
									itemID = fc.itemID,
									quality = fc.quality,
									quantity = finQty,
								}}
								bestSlots = chosenSlots
								break
							end
						end
					end
				end
			end
		end
	end
	if bestSlots then
		local mix = {slots = bestSlots, cost = bestCost}
		if bestFin then
			mix.finishingItemID = bestFin.itemID
			mix.finishingQuality = bestFin.quality
			mix.finishingQuantity = finQty
			mix.finishingReagents = finSlot.reagents
		end
		return mix
	end
	return nil
end
local function analyzeSchematicMaterials(orderState, mutList, tempSlot)
	local recipeInfo, orderReagents = orderState.recipeInfo, orderState.reagents
	local recipeID, minQuality = recipeInfo.recipeID, orderState.minQuality or 0
	local slots = orderState.recipeSchematic.reagentSlotSchematics
	local coveredBySlot = {}
	local function priceOf(itemID)
		if not itemID or not HasAuctionator() then return nil end
		local vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID and Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
		local ahPrice = Auctionator.API.v1.GetAuctionPriceByItemID(AUCTIONATOR_L_REAGENT_SEARCH, itemID)
		if vendorPrice and vendorPrice > 0 then
			if ahPrice then return math.min(vendorPrice, ahPrice) end
			return vendorPrice
		end
		return ahPrice
	end
	for _, entry in ipairs(orderReagents) do
		entry.reagent = entry.reagentInfo
		coveredBySlot[entry.slotIndex] = entry.reagent
	end
	local slotByIndex = {}
	for _, rs in ipairs(slots) do
		slotByIndex[rs.slotIndex] = rs
	end
	local coverMap = {}
	for i = 1, #slots do
		local rs = slots[i]
		local covered = coveredBySlot[rs.slotIndex]
		if covered then
			coverMap[rs] = covered
		end
		if rs.slotInfo then
			rs.locked = C_TradeSkillUI.GetReagentSlotStatus(rs.slotInfo.mcrSlotID, recipeInfo.recipeID, recipeInfo.skillLineAbilityID)
		else
			rs.locked = nil
		end
	end
	if minQuality == 0 then return end
	table.wipe(mutList)
	for _, entry in ipairs(orderReagents) do
		local slot = slotByIndex[entry.slotIndex]
		if slot and slot.dataSlotType == MODIFIED_SLOT_TYPE then
			mutList[#mutList + 1] = entry.reagent
		end
	end
	local GetCraftingOperationInfo = C_TradeSkillUI.GetCraftingOperationInfo
	local baseCraft
	if minQuality > 0 then
		baseCraft = securecall(GetCraftingOperationInfo, recipeID, mutList, nil, false)
	end
	local baseCurrencyID = baseCraft and baseCraft.concentrationCurrencyID or orderState.concentrationCurrencyID
	orderState.concentrationCurrencyID = baseCurrencyID
	if not baseCraft then return end
	mutList[#mutList + 1] = tempSlot
	local function pickCheapestFirst(a, b)
		if not a.itemID then return false end
		if not b.itemID then return true end
		local costA, costB = priceOf(a.itemID), priceOf(b.itemID)
		if costA and costB then return costA < costB end
		local qualityA = C_TradeSkillUI.GetItemReagentQualityByItemInfo(a.itemID) or 1
		local qualityB = C_TradeSkillUI.GetItemReagentQualityByItemInfo(b.itemID) or 1
		return qualityA < qualityB
	end
	local function probeThresholdCandidate(viable, workList, slot, insertIndex, targetQuality)
		local best, bestConc = nil, nil
		for _, cand in ipairs(viable) do
			local probe = {itemID = cand.itemID, dataSlotIndex = slot.dataSlotIndex, quantity = slot.quantityRequired}
			probe.reagent = probe
			workList[insertIndex] = probe
			local result = securecall(GetCraftingOperationInfo, recipeID, workList, nil, false)
			workList[insertIndex] = nil
			if result then
				local cost = result.concentrationCost
				if result.craftingQuality and result.craftingQuality >= targetQuality then
					cost = 0
				elseif not result.craftingQuality or (result.craftingQuality + 1) < targetQuality then
					cost = nil
				end
				if cost ~= nil and (bestConc == nil or cost < bestConc) then
					best, bestConc = cand, cost
				end
				if bestConc == 0 then break end
			end
		end
		return best
	end
	local function solveConcCost(targetQuality, craftRecipeID, slotList, workList, baselineConc, byCheapest, maxPriceGap)
		if baselineConc == 0 then return 0 end
		local baseCount = #workList
		local insertAt = baseCount + 1
		for i = 1, #slotList do
			local rs = slotList[i]
			local fillable = not coverMap[rs] and not rs.locked and rs.dataSlotType == MODIFIED_SLOT_TYPE and rs.required
			if fillable then
				local candidates = {}
				for j = 1, #rs.reagents do
					candidates[j] = rs.reagents[j]
				end
				if byCheapest then
					table.sort(candidates, pickCheapestFirst)
				elseif maxPriceGap then
					local cheapest = nil
					for _, rj in ipairs(candidates) do
						local price = rj.itemID and priceOf(rj.itemID)
						if price and (cheapest == nil or price < cheapest) then
							cheapest = price
						end
					end
					if cheapest then
						local viable = {}
						for _, rj in ipairs(candidates) do
							local price = rj.itemID and priceOf(rj.itemID)
							if price and (price - cheapest) <= maxPriceGap then
								viable[#viable + 1] = rj
							end
						end
						if #viable > 0 then
							local best = probeThresholdCandidate(viable, workList, rs, insertAt, targetQuality)
							if best then
								candidates = {best}
							end
						end
					end
				end
				local remaining = rs.quantityRequired
				for j = 1, #candidates do
					local rj = candidates[j]
					local usable = rs.required and remaining or 0
					if usable > 0 then
						local qty = usable > remaining and remaining or usable
						local entry = {itemID = rj.itemID, dataSlotIndex = rs.dataSlotIndex, quantity = qty}
						entry.reagent = entry
						workList[insertAt] = entry
						insertAt = insertAt + 1
						remaining = remaining - qty
						if remaining == 0 then break end
					end
				end
			end
		end
		local result = securecall(GetCraftingOperationInfo, craftRecipeID, workList, nil, false)
		for i = #workList, baseCount + 1, -1 do
			workList[i] = nil
		end
		if not result or (result.craftingQuality + 1) < targetQuality then
			return nil
		elseif result.craftingQuality >= targetQuality then
			return 0
		end
		return result.concentrationCost
	end
	for _, slot in ipairs(slots) do
		local rs = slot
		local locked = rs.locked
		local mutable = rs.dataSlotType == MODIFIED_SLOT_TYPE
		if not coverMap[rs] and not locked and mutable and rs.reagents and #rs.reagents > 1 then
			table.sort(rs.reagents, function(a, b)
				local qualityA = a.itemID and (C_TradeSkillUI.GetItemReagentQualityByItemInfo(a.itemID) or 0) or -1
				local qualityB = b.itemID and (C_TradeSkillUI.GetItemReagentQualityByItemInfo(b.itemID) or 0) or -1
				if qualityA ~= qualityB then
					return qualityA > qualityB
				end
				local levelA, levelB = a.itemLevel or 0, b.itemLevel or 0
				if levelA ~= levelB then
					return levelA > levelB
				end
				return (a.itemID or 0) > (b.itemID or 0)
			end)
		end
	end
	mutList[#mutList] = nil
	orderState.lameConcentrationCost = solveConcCost(minQuality, recipeID, slots, mutList, nil, true)
	local priceDiffThreshold = DFCN_PatronOffersDB.priceDiffThreshold or 10000
	orderState.ignorePriceDiffConcentrationCost = solveConcCost(minQuality, recipeID, slots, mutList, nil, false, priceDiffThreshold)
	orderState._needsBetterMats = orderState.ignorePriceDiffConcentrationCost ~= nil and (orderState.lameConcentrationCost == nil or orderState.lameConcentrationCost > 0)
	local function findFinishingSlot()
		for i = 1, #slots do
			local rs = slots[i]
			if rs.reagentType == Enum.CraftingReagentType.Finishing and not coverMap[rs] and not rs.locked and rs.dataSlotType == MODIFIED_SLOT_TYPE and rs.reagents then
				local priced = {}
				for j = 1, #rs.reagents do
					local itemID = rs.reagents[j].itemID
					if itemID and OPTIMAL_FINISHING_ITEMS[itemID] then
						local price = CalculateItemValue(itemID)
						if price and price > 0 then
							priced[#priced + 1] = {itemID = itemID, price = price, quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1}
						end
					end
				end
				if #priced > 0 then
					table.sort(priced, function(a, b) return a.price < b.price end)
					return rs, priced
				end
			end
		end
		return nil, nil
	end
	orderState.optimalMix = nil
	local finSlot, finCandidates = nil, nil
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.enableOptimalFinishing and DFCN_PatronOffersDB.ignorePriceDiff then
		finSlot, finCandidates = findFinishingSlot()
	end
	local needMix = orderState._needsBetterMats or (finSlot ~= nil and (orderState.lameConcentrationCost == nil or orderState.lameConcentrationCost > 0))
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and needMix then
		local mix = ComputeOptimalMix(mutList, slots, coverMap, recipeID, minQuality, priceDiffThreshold, finSlot, finCandidates, recipeInfo.maxQuality)
		if mix then
			orderState.optimalMix = mix
			orderState.concentrationCost = 0
		end
	end
end
S.ApplyFinishingItemToCurrentOrder = ApplyFinishingItemToCurrentOrder
S.CalculateItemValue = CalculateItemValue
S.CalculateOrderRewardValue = CalculateOrderRewardValue
S.CalculateReagentsTotal = CalculateReagentsTotal
S.GetItemQualityAtlas = GetItemQualityAtlas
S.GetLowestCostReagentInfo = GetLowestCostReagentInfo
S.GetQualityVersionsFromReagents = GetQualityVersionsFromReagents
S.GetReagentCount = GetReagentCount
S.IsOrderMissingReagents = IsOrderMissingReagents
S.RefreshHeaderFilterTexts = RefreshHeaderFilterTexts
S.SafeGetMoneyString = SafeGetMoneyString
S.SwitchActionBarIfNeeded = SwitchActionBarIfNeeded
S.UpdateProfessionCurrencyDisplay = UpdateProfessionCurrencyDisplay
S.analyzeSchematicMaterials = analyzeSchematicMaterials
S.iterReagentOptions = iterReagentOptions