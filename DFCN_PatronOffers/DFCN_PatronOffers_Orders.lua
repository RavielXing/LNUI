local ADDON_NAME, T = ...
local S = T.shared
local state = T.state
local ACUITY_ITEM_ID, PoolTake, CalculateItemValue, CalculateOrderRewardValue = S.ACUITY_ITEM_ID, S.PoolTake, S.CalculateItemValue, S.CalculateOrderRewardValue
local CalculateReagentsTotal, SKILLUP_RANK_ICONS, DIFFICULTY_COLOR_CODE, DUMMY_SORT = S.CalculateReagentsTotal, S.SKILLUP_RANK_ICONS, S.DIFFICULTY_COLOR_CODE, S.DUMMY_SORT
local EXPIRY_COLOR_TIERS, EquipBestProficiencyTool, GameTooltip = S.EXPIRY_COLOR_TIERS, S.EquipBestProficiencyTool, S.GameTooltip
local GetEUIWSkin, GetItemQualityAtlas, GetLowestCostReagentInfo, GetNDuiBase, IsOrderMissingReagents = S.GetEUIWSkin, S.GetItemQualityAtlas, S.GetLowestCostReagentInfo, S.GetNDuiBase, S.IsOrderMissingReagents
local KNOWLEDGE_ITEMS, L, SLOT_QUALITY_FRAMES, REWARD_COLUMN_XOFS = S.KNOWLEDGE_ITEMS, S.L, S.SLOT_QUALITY_FRAMES, S.REWARD_COLUMN_XOFS
local RefreshHeaderFilterTexts, PoolReturn, SafeGetMoneyString, UpdateProfessionCurrencyDisplay = S.RefreshHeaderFilterTexts, S.PoolReturn, S.SafeGetMoneyString, S.UpdateProfessionCurrencyDisplay
local analyzeSchematicMaterials, checkedOrders, isOrderChecked, iterReagentOptions = S.analyzeSchematicMaterials, S.checkedOrders, S.isOrderChecked, S.iterReagentOptions
local ui, userCheckedOverride = S.ui, S.userCheckedOverride
local lastRawOrderCount = 0
local MIDNIGHT_SKILLLINE_MIN_ID = S.MIDNIGHT_SKILLLINE_MIN_ID
local GetBestDisplayReagent
local function CopyOrderTable(orig)
	local copy = {}
	for k, v in pairs(orig) do
		copy[k] = v
	end
	if orig.reagents then
		local reagents = {}
		for i = 1, #orig.reagents do
			local src = orig.reagents[i]
			local dst = {}
			for k, v in pairs(src) do
				dst[k] = v
			end
			reagents[i] = dst
		end
		copy.reagents = reagents
	end
	return copy
end
local function CopyRecipeSchematic(sm)
	local copy = {}
	for k, v in pairs(sm) do
		copy[k] = v
	end
	local slots = sm.reagentSlotSchematics
	if slots then
		local slotCopies = {}
		for i = 1, #slots do
			local srcSlot = slots[i]
			local dstSlot = {}
			for k, v in pairs(srcSlot) do
				dstSlot[k] = v
			end
			local slotReagents = srcSlot.reagents
			if slotReagents then
				local reagentCopies = {}
				for j = 1, #slotReagents do
					local srcReagent = slotReagents[j]
					local dstReagent = {}
					for k, v in pairs(srcReagent) do
						dstReagent[k] = v
					end
					reagentCopies[j] = dstReagent
				end
				dstSlot.reagents = reagentCopies
			end
			slotCopies[i] = dstSlot
		end
		copy.reagentSlotSchematics = slotCopies
	end
	return copy
end
local function recycleSlotIcons(list, frameList, fromIndex)
	for i = #list, fromIndex, -1 do
		local widget = list[i]
		list[i], frameList[i] = PoolReturn("SlotIcon", widget.root)
	end
end
local buildOrderRecords, sortOrderRecords, resolveOrderTitle
do
	local function getItemLink(itemID)
		if not itemID then return nil end
		local link = select(2, C_Item.GetItemInfo(itemID))
		return link
	end
	local function resolveOrderProduct(order)
		local recipeInfo = order.recipeInfo
		local minQuality = order.minQuality or 0
		if minQuality > 0 and recipeInfo.qualityIDs then
			local reagentList = {}
			local rawReagents = order.reagents
			if rawReagents then
				for i = 1, #rawReagents do
					reagentList[i] = rawReagents[i].reagent
				end
			end
			local output = C_TradeSkillUI.GetRecipeOutputItemData(order.spellID, reagentList, nil, recipeInfo.qualityIDs[minQuality], nil)
			if output then
				local link = output.hyperlink or getItemLink(output.itemID)
				if link then
					order.productItem = link
					return link
				end
			end
		end
		local fallbackID = order.itemID
		if minQuality > 0 and recipeInfo.qualityItemIDs then
			fallbackID = recipeInfo.qualityItemIDs[minQuality] or fallbackID
		end
		if not fallbackID then return nil end
		order.productItem = fallbackID
		return getItemLink(fallbackID)
	end
	function resolveOrderTitle(order)
		local name = resolveOrderProduct(order)
		local badName = false
		if ((name or "") == "" or name:match("|h%[ |A")) and order.spellID then
			badName, name = true, C_Spell.GetSpellName(order.spellID)
		end
		name = ((name or "???"):gsub("|h%[(.*)%]|h", "|h%1|h"):gsub("(|A:[^:]+:[^:|]*:[^:|]*:[^:|]*):[^:|]*", "%1:4"))
		order.requestName = name
		order.badName = badName
		order.plainName = C_StringUtil.StripHyperlinks(name)
	end
	local SORT_FIELDS = {"plainName", "profit", "rewardScore", "expirationTime"}
	local activeSortData, activeSortField
	local function compareOrders(a, b)
		local left, right = activeSortData[a], activeSortData[b]
		local lv, rv = left[activeSortField], right[activeSortField]
		if activeSortField == "profit" then
			local lUnknown, rUnknown = left.hasUnknownCost, right.hasUnknownCost
			if lUnknown ~= rUnknown then
				return not lUnknown
			end
			if not lUnknown and lv ~= rv then
				return (lv < rv) == ui.sortAsc
			end
		elseif lv ~= rv then
			return (lv < rv) == ui.sortAsc
		end
		local lLearned, rLearned = left.recipeInfo.learned, right.recipeInfo.learned
		if lLearned ~= rLearned and not activeSortField then
			return not rLearned
		elseif left.rewardScore ~= right.rewardScore then
			return left.rewardScore > right.rewardScore
		elseif left.expirationTime ~= right.expirationTime then
			return left.expirationTime < right.expirationTime
		end
		return a < b
	end
	local function buildOrderRecord(origOrder, baseProfessionID)
		local order = CopyOrderTable(origOrder)
		order.baseProfessionID = baseProfessionID
		local coveredSlots = {}
		local knowledge, acuity = 0, 0
		local recipeInfo = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(order.skillLineAbilityID, 2)
		local schematic = recipeInfo and C_TradeSkillUI.GetRecipeSchematic(recipeInfo.recipeID, order.isRecraft)
		if schematic then
			schematic = CopyRecipeSchematic(schematic)
		end
		order.recipeInfo = recipeInfo
		order.recipeSchematic = schematic
		if recipeInfo and recipeInfo.recipeID then
			local professionInfo = C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeInfo.recipeID)
			order.isMidnightOrder = professionInfo and professionInfo.professionID >= MIDNIGHT_SKILLLINE_MIN_ID or false
		end
		resolveOrderTitle(order)
		local orderReagents = order.reagents
		for _, reagent in ipairs(orderReagents) do
			coveredSlots[reagent.slotIndex] = reagent
		end
		if schematic then
			for _, slotSchematic in ipairs(schematic.reagentSlotSchematics) do
				slotSchematic.cover = coveredSlots[slotSchematic.slotIndex]
			end
		end
		for _, reward in ipairs(order.npcOrderRewards or {}) do
			local itemID = tonumber((reward.itemLink or ""):match("|Hitem:(%d+)"))
			local count = reward.count or 0
			knowledge = knowledge + (KNOWLEDGE_ITEMS[itemID] or 0) * count
			if itemID == ACUITY_ITEM_ID then
				acuity = acuity + count
			end
		end
		local gold = (order.tipAmount or 0) - (order.consortiumCut or 0)
		local noKnowledge = knowledge == 0
		local noAcuity = acuity == 0
		order.rewardScore = (knowledge * 1e3 + (noKnowledge and acuity or 0)) * 1e9 + (noKnowledge and noAcuity and gold or 0)
		order.goldRewardString = gold > 0 and GetMoneyString(gold, true) or ""
		order.rewardTotalValue = gold + CalculateOrderRewardValue(order)
		local cost, unknownCost = CalculateReagentsTotal(order.recipeSchematic)
		order.craftingCost, order.hasUnknownCost = cost, unknownCost
		order.profit = order.rewardTotalValue - cost
		local mutReagents = {}
		local tempReagent = {reagent = {}}
		analyzeSchematicMaterials(order, mutReagents, tempReagent)
		if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and order.ignorePriceDiffConcentrationCost
			and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
			order.concentrationCost = order.ignorePriceDiffConcentrationCost
		else
			order.concentrationCost = order.lameConcentrationCost or 0
		end
		if order.optimalMix then
			order.concentrationCost = 0
		end
		if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and (order._needsBetterMats or (order.optimalMix and order.optimalMix.finishingItemID)) then
			local adjustedCost
			if order.optimalMix then
				adjustedCost = order.optimalMix.cost
			else
				adjustedCost = 0
				for _, slot in ipairs(order.recipeSchematic.reagentSlotSchematics) do
					if slot.required and not slot.cover and slot.reagents then
						local chosen = GetBestDisplayReagent(slot.reagents, order)
						if chosen and chosen.itemID then
							local unitPrice = CalculateItemValue(chosen.itemID) or 0
							adjustedCost = adjustedCost + unitPrice * slot.quantityRequired
						end
					end
				end
			end
			order.craftingCost = adjustedCost
			order.hasUnknownCost = false
			order.profit = order.rewardTotalValue - adjustedCost
		end
		order.concentrationCurrencyID = order.concentrationCurrencyID
		return order, #(order.npcOrderRewards or {}) == 0
	end
	function buildOrderRecords(rawOrders)
		if rawOrders and rawOrders[1] and rawOrders[1].orderType ~= 3 then
			return {}, true
		end
		local results = {}
		local anyBadData = false
		local baseInfo = C_TradeSkillUI.GetBaseProfessionInfo()
		local baseProfessionID = baseInfo and baseInfo.professionID or 0
		for i = 1, rawOrders and #rawOrders or 0 do
			local record, badRewards = buildOrderRecord(rawOrders[i], baseProfessionID)
			if badRewards then anyBadData = true end
			results[i] = record
		end
		return results, anyBadData
	end
	function sortOrderRecords(orders)
		if not orders or #orders <= 1 then return orders end
		if ui.sortBy == nil and DFCN_PatronOffersDB.profitSortAsc ~= nil then
			ui.sortBy = 2
			ui.sortAsc = DFCN_PatronOffersDB.profitSortAsc
			local arrow = ui.sortArrow
			if arrow then
				local header = ui.headers[ui.sortBy]
				arrow:SetParent(header)
				arrow:ClearAllPoints()
				arrow:SetPoint("LEFT", header:GetFontString(), "RIGHT", 3, 0)
				arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
				arrow:SetShown(true)
			end
		end
		local indices = {}
		for i = 1, #orders do
			indices[i] = i
		end
		activeSortData = orders
		activeSortField = SORT_FIELDS[ui.sortBy]
		table.sort(indices, compareOrders)
		local sorted = {}
		for i = 1, #indices do
			sorted[i] = orders[indices[i]]
		end
		activeSortData = nil
		return sorted
	end
end
local function refreshSlotIcon(shadow, data, count, altReagents, extraText)
	if not shadow then return end
	local widget = shadow.root
	local iconTexture, qualityAtlas
	local item, currencyID
	if data then
		if data.currencyType then
			currencyID = data.currencyType
			count = data.count or count
			local currencyInfo = C_CurrencyInfo.GetBasicCurrencyInfo(currencyID, count)
			if currencyInfo then
				iconTexture = currencyInfo.icon
				qualityAtlas = SLOT_QUALITY_FRAMES[currencyInfo.quality or 1]
			end
		else
			item = data.productItem or data.itemLink or data.itemID
		end
		if item then
			iconTexture = select(5, C_Item.GetItemInfoInstant(item))
			qualityAtlas = SLOT_QUALITY_FRAMES[C_Item.GetItemQualityByID(item)]
		end
	end
	shadow.item, shadow.currency, shadow.altReagents, shadow.extraText = item, currencyID, altReagents, extraText
	local available
	local multiQuality = altReagents and #altReagents > 1
	if multiQuality then
		local itemID
		if type(item) == "number" then
			itemID = item
		elseif type(item) == "string" then
			itemID = tonumber(item:match("item:(%d+)"))
		end
		available = itemID and C_Item.GetItemCount(itemID, true, false, true, true) or 0
	else
		available = altReagents and 0 or (count or 0)
		if altReagents then
			for _, altCount in iterReagentOptions, altReagents do
				available = available + altCount
			end
		end
	end
	local showCount = (count or 0) >= 1
	local missing = count and available < count
	if shadow.icon then
		shadow.icon:SetTexture(iconTexture or "Interface/Icons/Temp")
		shadow.icon:SetVertexColor(missing and 0.7 or 1, missing and 0.7 or 1, missing and 0.7 or 1)
	end
	if shadow.border then
		shadow.border:SetAtlas(qualityAtlas or SLOT_QUALITY_FRAMES[1])
	end
	if shadow.count then
		shadow.count:SetText(showCount and count or "")
		if missing then
			shadow.count:SetTextColor(1, 0.15, 0)
		else
			shadow.count:SetTextColor(1, 1, 1)
		end
	end
	local qualityItemID
	if type(data) == "table" then
		qualityItemID = data.itemID or data.productItem
	elseif type(data) == "number" then
		qualityItemID = data
	end
	if multiQuality and qualityItemID and type(qualityItemID) == "number" then
		local atlas = GetItemQualityAtlas(qualityItemID)
		if atlas then
			if not shadow.qualityTex then
				shadow.qualityTex = widget:CreateTexture(nil, "OVERLAY")
				shadow.qualityTex:SetSize(20, 20)
				shadow.qualityTex:SetPoint("TOPLEFT", widget, "TOPLEFT", -3, 3)
			end
			shadow.qualityTex:SetAtlas(atlas, false)
			shadow.qualityTex:Show()
		elseif shadow.qualityTex then
			shadow.qualityTex:Hide()
		end
	elseif shadow.qualityTex then
		shadow.qualityTex:Hide()
	end
	if not shadow.mouseDownHooked then
		shadow.mouseDownHooked = true
		widget:SetScript("OnMouseDown", function(_, button)
			if button ~= "LeftButton" or not IsShiftKeyDown() or not shadow.item then return end
			local link
			if type(shadow.item) == "number" then
				link = select(2, C_Item.GetItemInfo(shadow.item))
			else
				link = shadow.item
			end
			if link then
				HandleModifiedItemClick(link)
			end
		end)
	end
end
local function formatTimeLeft(seconds)
	if seconds < 60 then
		return "<" .. D_MINUTES:format(1)
	end
	return _G.SecondsToTime(seconds, true, false)
end
local function refreshPatronCell(index, shadow, tick)
	local order = shadow.orderInfo
	if shadow.patron then
		shadow.patron:SetText(tostring(order.customerName))
	end
	local remaining = order.expirationTime - C_CraftingOrders.GetCraftingOrderTime()
	local color
	for i = 2, #EXPIRY_COLOR_TIERS, 2 do
		if remaining > EXPIRY_COLOR_TIERS[i] then
			color = EXPIRY_COLOR_TIERS[i - 1]
			break
		end
	end
	local redHex, greenHex, blueHex = color:match("(%x%x)(%x%x)(%x%x)$")
	local rgb = string.format("%d:%d:%d", tonumber(redHex, 16), tonumber(greenHex, 16), tonumber(blueHex, 16))
	if shadow.timeLeft then
		shadow.timeLeft:SetText(color .. "|A:auctionhouse-icon-clock:14:14:0:0:" .. rgb .. "|a " .. formatTimeLeft(remaining))
	end
end
local function GetEffectiveConcentration(order)
	local cost = order.concentrationCost
	if not (order.optimalMix and order.optimalMix.finishingItemID) and DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and order.ignorePriceDiffConcentrationCost ~= nil
		and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
		cost = order.ignorePriceDiffConcentrationCost
	end
	return cost
end
local function refreshOrderRow(shadow, order, index, cause)
	shadow.pendingMissingCheck = nil
	local row, orderName = shadow.root, order.requestName
	local info = order.recipeInfo
	local suffix = ""
	local extraTip = nil
	if not info.learned then
		orderName = "|A:transmog-icon-remove:12:12:|a|cffa0a0a0 " .. orderName:gsub("|c%x%x%x%x%x%x%x%x", "")
		extraTip = "|A:transmog-icon-remove:12:12:|a|cffe01010 " .. PROFESSIONS_CRAFTER_CANT_CLAIM_UNLEARNED
	elseif info.firstCraft then
		suffix = (suffix ~= "" and suffix or " ") .. "|A:Professions_Icon_FirstTimeCraft:14:12:0:1|a"
		extraTip = "|A:Professions_Icon_FirstTimeCraft:14:10:0:1|a " .. PROFESSIONS_FIRST_CRAFT
	end
	local diffAtlas = SKILLUP_RANK_ICONS[info.relativeDifficulty]
	if diffAtlas then
		local showSkill = true
		if info.recipeID then
			local tradeSkillLine = C_TradeSkillUI.GetTradeSkillLineForRecipe(info.recipeID)
			if tradeSkillLine then
				local professionInfo = C_TradeSkillUI.GetProfessionInfoBySkillLineID(tradeSkillLine)
				if professionInfo and professionInfo.skillLevel and professionInfo.maxSkillLevel
					and professionInfo.skillLevel >= professionInfo.maxSkillLevel then
					showSkill = false
				end
			end
		end
		if showSkill then
			suffix = (suffix ~= "" and suffix or " ") .. " |A:" .. diffAtlas .. ":13:14:|a"
			local skillUps = info.numSkillUps
			if skillUps and skillUps > 1 then
				suffix = suffix .. DIFFICULTY_COLOR_CODE[info.relativeDifficulty] .. skillUps .. "|r"
			end
		end
	end
	shadow.orderInfo = order
	if shadow.request then
		shadow.request:SetText(orderName .. suffix)
	end
	if shadow.reward then
		shadow.reward:SetText(order.goldRewardString)
	end
	if shadow.evenBG then
		shadow.evenBG:SetShown(index % 2 == 0)
	end
	refreshPatronCell(index, shadow, false)
	if shadow.totalReward then
		if order.rewardTotalValue then
			shadow.totalReward:SetText(GetMoneyString(order.rewardTotalValue, true))
		else
			shadow.totalReward:SetText("")
		end
	end
	if shadow.mainIcon then
		refreshSlotIcon(shadow.mainIcon, order, nil, nil, extraTip)
	end
	if shadow.craftingCost then
		if order.craftingCost and order.rewardTotalValue then
			local profit = order.rewardTotalValue - order.craftingCost
			local roundedProfit = math.floor(profit / 100) * 100
			local colorCode
			if order.hasUnknownCost then
				colorCode = "|cFFFFA500"
				shadow.craftingCost:SetText(colorCode .. L"Unknown|r")
			elseif profit >= 0 then
				colorCode = "|cff00ff00"
				shadow.craftingCost:SetText(colorCode .. GetMoneyString(roundedProfit, true) .. "|r")
			else
				colorCode = "|cffff0000"
				shadow.craftingCost:SetText(colorCode .. "-" .. GetMoneyString(math.abs(roundedProfit), true) .. "|r")
			end
			shadow.craftingCostColorCode = colorCode
			if not shadow.craftingCostHooked then
				shadow.craftingCostHooked = true
				shadow.craftingCost:SetScript("OnEnter", function(self)
					local currentOrder = shadow.orderInfo
					if not currentOrder or not currentOrder.craftingCost or not currentOrder.rewardTotalValue then return end
					if currentOrder.hasUnknownCost then
						GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
						GameTooltip:SetText(L"Cost Unknown")
						GameTooltip:Show()
						return
					end
					local currentProfit = currentOrder.rewardTotalValue - currentOrder.craftingCost
					GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
					GameTooltip:AddLine(L"Cost Details")
					GameTooltip:AddLine(" ")
					GameTooltip:AddDoubleLine(L"Total Reward:", SafeGetMoneyString(currentOrder.rewardTotalValue), 1, 1, 1, 1, 1, 1)
					GameTooltip:AddDoubleLine(L"Material Cost:", SafeGetMoneyString(currentOrder.craftingCost), 1, 1, 1, 1, 1, 1)
					GameTooltip:AddLine("——————————————")
					local profitText = SafeGetMoneyString(math.abs(currentProfit), true)
					local tooltipColor = shadow.craftingCostColorCode
					if currentProfit < 0 then
						GameTooltip:AddDoubleLine(L"Estimated Profit:", tooltipColor .. "-" .. profitText .. "|r", 1, 1, 1, 1, 1, 1)
					else
						GameTooltip:AddDoubleLine(L"Estimated Profit:", tooltipColor .. profitText .. "|r", 1, 1, 1, 1, 1, 1)
					end
					GameTooltip:Show()
				end)
				shadow.craftingCost:SetScript("OnLeave", function()
					GameTooltip:Hide()
				end)
			end
		else
			shadow.craftingCost:SetText("")
		end
	end
	local rewardIcons, rewardFrames = shadow.rewards, shadow.rewardsW
	local rewards = order.npcOrderRewards
	for i = 1, #rewards do
		local reward = rewards[i]
		local iconShadow = rewardIcons[i] or PoolTake("SlotIcon", row)
		if iconShadow and iconShadow.root then
			iconShadow.root:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 4 + 36 * (i - 1), -18)
			refreshSlotIcon(iconShadow, reward, reward.count)
			rewardIcons[i], rewardFrames[i] = iconShadow, iconShadow.root
		end
	end
	recycleSlotIcons(rewardIcons, rewardFrames, #rewards + 1)
	local reagentIcons, reagentFrames = shadow.reagents, shadow.reagentsW
	local schematic = order.recipeSchematic
	local slotSchematics = schematic.reagentSlotSchematics
	local iconIndex = 1
	for i = 1, #slotSchematics do
		local slot = slotSchematics[i]
		if slot.required and not slot.cover and iconIndex <= 8 then
			local firstReagent = slot.reagents and slot.reagents[1]
			if firstReagent then
				local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
				if iconShadow and iconShadow.root then
					iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
					reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
					iconIndex = iconIndex + 1
					refreshSlotIcon(iconShadow, firstReagent, slot.quantityRequired, slot.reagents)
				end
			end
		end
	end
	local concCost = GetEffectiveConcentration(order)
	if concCost and concCost > 0 and order.concentrationCurrencyID then
		local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
		if iconShadow and iconShadow.root then
			iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
			reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
			iconIndex = iconIndex + 1
			refreshSlotIcon(iconShadow, {currencyType = order.concentrationCurrencyID, count = concCost}, concCost)
		end
	end
	recycleSlotIcons(reagentIcons, reagentFrames, iconIndex)
	local lastIcon = shadow.mainIcon.root
	local hasPlayerMaterials = false
	for _, slot in ipairs(slotSchematics) do
		if slot.required and not slot.cover then
			hasPlayerMaterials = true
			break
		end
	end
	local missing = IsOrderMissingReagents(order)
	iconIndex = 1
	for i = 1, #slotSchematics do
		local slot = slotSchematics[i]
		if slot.required and not slot.cover then
			local mixEntries = order.optimalMix and order.optimalMix.slots and order.optimalMix.slots[slot.slotIndex]
			if mixEntries then
				for j = 1, #mixEntries do
					if iconIndex > 8 then break end
					local entry = mixEntries[j]
					local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
					if iconShadow and iconShadow.root then
						iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
						reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
						iconIndex = iconIndex + 1
						refreshSlotIcon(iconShadow, entry, entry.quantity, slot.reagents)
						lastIcon = iconShadow.root
					end
				end
			else
				local chosenReagent = GetBestDisplayReagent(slot.reagents, order)
				if chosenReagent and iconIndex <= 8 then
					local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
					if iconShadow and iconShadow.root then
						iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
						reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
						iconIndex = iconIndex + 1
						refreshSlotIcon(iconShadow, chosenReagent, slot.quantityRequired, slot.reagents)
						lastIcon = iconShadow.root
					end
				end
			end
		end
	end
	local finishingItemID = order.optimalMix and order.optimalMix.finishingItemID
	if finishingItemID and iconIndex <= 8 then
		local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
		if iconShadow and iconShadow.root then
			iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
			reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
			iconIndex = iconIndex + 1
			refreshSlotIcon(iconShadow, {itemID = finishingItemID}, order.optimalMix.finishingQuantity or 1, order.optimalMix.finishingReagents)
			lastIcon = iconShadow.root
		end
	end
	local secondConc = GetEffectiveConcentration(order)
	if secondConc and secondConc > 0 and order.concentrationCurrencyID then
		local iconShadow = reagentIcons[iconIndex] or PoolTake("SlotIcon", row)
		if iconShadow and iconShadow.root then
			iconShadow.root:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 4 + 36 * (iconIndex - 1), -18)
			reagentIcons[iconIndex], reagentFrames[iconIndex] = iconShadow, iconShadow.root
			iconIndex = iconIndex + 1
			refreshSlotIcon(iconShadow, {currencyType = order.concentrationCurrencyID, count = secondConc}, secondConc)
			lastIcon = iconShadow.root
		end
	end
	recycleSlotIcons(reagentIcons, reagentFrames, iconIndex)
	if hasPlayerMaterials and not missing then
		shadow.materialReady:Show()
		shadow.materialReadyText:Show()
		shadow.materialReady:SetPoint("LEFT", lastIcon, "RIGHT", 0, -5)
		shadow.materialReadyText:SetPoint("LEFT", shadow.materialReady, "RIGHT", 0, 0)
	else
		shadow.materialReady:Hide()
		shadow.materialReadyText:Hide()
	end
	if hasPlayerMaterials and missing and not shadow.pendingMissingCheck then
		shadow.pendingMissingCheck = true
		C_Timer.After(0.5, function()
			shadow.pendingMissingCheck = nil
			if shadow.root and shadow.root:IsVisible() then
				if not IsOrderMissingReagents(order) then
					refreshOrderRow(shadow, order, index, "delayed-refresh")
				end
			end
		end)
	end
	if shadow.artText then
		shadow.artText:SetShown(not hasPlayerMaterials)
		if not hasPlayerMaterials then
			shadow.artText:ClearAllPoints()
			if lastIcon and lastIcon ~= shadow.mainIcon.root then
				shadow.artText:SetPoint("TOPLEFT", lastIcon, "TOPRIGHT", 6, -8)
			else
				shadow.artText:SetPoint("TOPLEFT", shadow.mainIcon.root, "TOPRIGHT", 6, -30)
			end
		end
	end
	if shadow.checkbox then
		if order and order.orderID then
			shadow.checkbox:SetChecked(isOrderChecked(order.orderID))
			shadow.checkbox:Show()
		else
			shadow.checkbox:Hide()
		end
	end
	if shadow.redOverlay then
		shadow.redOverlay:SetShown(not isOrderChecked(order.orderID))
	end
end
function GetBestDisplayReagent(reagents, orderInfo)
	local function defaultCheapest()
		local itemID, _ = select(1, GetLowestCostReagentInfo(reagents))
		if itemID then
			for _, r in ipairs(reagents) do if r.itemID == itemID then return r end end
		end
		return reagents[1]
	end
	if not DFCN_PatronOffersDB or not DFCN_PatronOffersDB.ignorePriceDiff or not orderInfo or not orderInfo._needsBetterMats then
		return defaultCheapest()
	end
	local threshold = DFCN_PatronOffersDB.priceDiffThreshold or 10000
	local candidates = {}
	for _, r in ipairs(reagents) do
		if r.itemID then
			local p = CalculateItemValue(r.itemID) or 0
			local q = C_TradeSkillUI.GetItemReagentQualityByItemInfo(r.itemID) or 1
			table.insert(candidates, {reagent = r, price = p, quality = q})
		end
	end
	if #candidates == 0 then return defaultCheapest() end
	table.sort(candidates, function(a, b) return a.price < b.price end)
	local cheapest = candidates[1]
	local best = cheapest
	for _, c in ipairs(candidates) do
		if c.price - cheapest.price <= threshold and c.quality > best.quality then
			best = c
		end
	end
	return best.reagent
end
local function renderOrderList(orders, cause, rawCount)
	orders = sortOrderRecords(orders)
	ui.nextUpdateTick = GetTime() + 60
	ui.forceResync = nil
	ui.syncID = ui.syncID + 1
	ui.orderList = orders
	local rows, rowsW = ui.rows, ui.rowsW
	local clip, origin = ui.clip, ui.origin
	if not ui.noOrdersText then
		local placeholder = clip:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		placeholder:SetPoint("CENTER", clip, "CENTER", 0, 0)
		placeholder:SetTextColor(0.6, 0.6, 0.6)
		ui.noOrdersText = placeholder
	end
	local count = orders and #orders or 0
	local updateHint = cause == "rco-callback" or cause == "filter-changed" or cause == "sort"
	if updateHint then
		if count == 0 and rawCount and rawCount > 0 then
			ui.noOrdersText:SetText(string.format(L"Filtered no match", rawCount))
			ui.noOrdersText:Show()
		else
			ui.noOrdersText:Hide()
		end
	elseif count > 0 then
		ui.noOrdersText:Hide()
	end
	for i = 1, count do
		local order = orders[i]
		local rowShadow = rows[i] or PoolTake("OrderRowButton", clip)
		if rowShadow and rowShadow.root then
			rowShadow.root:SetPoint("TOPLEFT", origin, 0, 54 * (1 - i))
			rows[i], rowsW[i] = rowShadow, rowShadow.root
			refreshOrderRow(rowShadow, order, i, cause)
		end
	end
	ui.bar:SetMinMaxValues(0, math.max(0, count - 10))
	for i = count + 1, #rows do
		local rowShadow = rows[i]
		if rowShadow then
			recycleSlotIcons(rowShadow.rewards, rowShadow.rewardsW, 1)
			recycleSlotIcons(rowShadow.reagents, rowShadow.reagentsW, 1)
			rows[i], rowsW[i] = PoolReturn("OrderRowButton", rowShadow.root)
		end
	end
end
local function refreshOrderList(cause)
	if not ui.root or not ui.root:IsShown() then return end
	if not ui.ready then
		C_Timer.After(0.1, function() S.refreshOrderList(cause) end)
		return
	end
	ui.syncSerial = (ui.syncSerial or 0) + 1
	local syncSerial = ui.syncSerial
	local request = {}
	request.profession = 0
	request.orderType = 3
	request.forCrafter = true
	request.offset = 0
	request.searchFavorites = false
	request.initialNonPublicSearch = false
	request.primarySort = DUMMY_SORT
	request.secondarySort = DUMMY_SORT
	request.callback = function(response, orderType)
		if response == 0 and orderType == 3 and ui.root:IsVisible() then
			if not (ui.lastDataSerial and ui.lastDataSerial > syncSerial) then
				S.refreshOrderList("rco-callback")
			end
		end
	end
	if cause == "initial" or cause == "cuoc-resync" or cause == "profession-changed" then
		state.orderListBackup = nil
	end
	local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
	if not professionInfo or not professionInfo.profession then
		C_Timer.After(1, function() S.refreshOrderList(cause) end)
		return
	end
	local syncToken = ui.syncID
	if cause ~= "rco-callback" then
		if cause == "profession-changed" then
			local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
			if ordersPage and ordersPage.SetCraftingOrderType then
				ordersPage:SetCraftingOrderType(3)
			end
			local attempts = 0
			local function sendRequest()
				request.profession = professionInfo.profession
				request.callback = function(response, orderType)
					if response == 0 and orderType == 3 and ui.root:IsVisible() then
						if not (ui.lastDataSerial and ui.lastDataSerial > syncSerial) then
							S.refreshOrderList("rco-callback")
						end
					elseif response ~= 0 and ui.root:IsVisible() and attempts < 2 then
						attempts = attempts + 1
						C_Timer.After(0.3, sendRequest)
					end
				end
				C_CraftingOrders.RequestCrafterOrders(request)
				if ui.syncID ~= syncToken then
					ui.forceResync = nil
					return
				end
			end
			sendRequest()
		elseif C_TradeSkillUI.IsNearProfessionSpellFocus(professionInfo.profession) then
			request.profession = professionInfo.profession
			C_CraftingOrders.RequestCrafterOrders(request)
			if ui.syncID ~= syncToken then
				ui.forceResync = nil
				return
			end
		end
	end
	local rawOrders = C_CraftingOrders.GetCrafterOrders()
	lastRawOrderCount = #rawOrders
	local prepared, partialData = buildOrderRecords(rawOrders)
	ui.fullOrderBackup = prepared
	ui.partialData = partialData
	if #prepared > 0 and not partialData then
		ui.lastDataSerial = syncSerial
	else
		ui.lastDataSerial = nil
	end
	local baseProfession = C_TradeSkillUI.GetBaseProfessionInfo()
	local professionID = baseProfession and baseProfession.professionID or 0
	local ignoreNeedFocus = S.IsOrderAutoConcentrationEnabled(professionID)
	local perSpec = (DFCN_PatronOffersDB.specEnabled or {})[professionID] or false
	local filters
	if perSpec then
		filters = DFCN_PatronOffersDB.specFilters[professionID] or {}
	else
		filters = DFCN_PatronOffersDB.filters
	end
	ui.lastActiveFilters = filters
	local visibleOrders = {}
	for _, order in ipairs(prepared) do
		local hideOrder = false
		if filters.unlearned and not order.recipeInfo.learned then
			hideOrder = true
		end
		if filters.needFocus and not ignoreNeedFocus then
			local focusCost = order.concentrationCost or 0
			if not (order.optimalMix and order.optimalMix.finishingItemID) and DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and order.ignorePriceDiffConcentrationCost ~= nil
				and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
				focusCost = order.ignorePriceDiffConcentrationCost
			end
			if focusCost > 0 then
				hideOrder = true
			end
		end
		if filters.profitBelow and order.profit and order.profit < (filters.profitThreshold or 0) then
			hideOrder = true
		end
		if filters.showFilteredOrders then
			checkedOrders[order.orderID] = not hideOrder
			visibleOrders[#visibleOrders + 1] = order
		elseif not hideOrder then
			visibleOrders[#visibleOrders + 1] = order
		end
	end
	ui.forceResync = nil
	if ui.root and ui.root:IsShown() then
		renderOrderList(visibleOrders, cause, #prepared)
	else
		ui.orderList = visibleOrders
	end
	if UpdateProfessionCurrencyDisplay then
		UpdateProfessionCurrencyDisplay()
	end
end
S.refreshOrderList = refreshOrderList
do
	local orderRoot = PoolTake("OrderListRoot", nil).root
	orderRoot:SetPoint("BOTTOMRIGHT", -2, 3)
	ui.clip:SetScript("OnShow", function()
		local currentProfessionID = C_TradeSkillUI.GetBaseProfessionInfo().professionID or 0
		if ui.lastShownProfId and ui.lastShownProfId ~= currentProfessionID then
			local perSpec = (DFCN_PatronOffersDB.specEnabled or {})[currentProfessionID] or false
			local filters
			if perSpec then
				filters = DFCN_PatronOffersDB.specFilters[currentProfessionID] or {}
			else
				filters = DFCN_PatronOffersDB.filters
			end
			RefreshHeaderFilterTexts(filters)
			ui.lastShownProfId = currentProfessionID
			C_Timer.After(0.1, function()
				S.refreshOrderList("profession-changed")
			end)
		else
			ui.lastShownProfId = currentProfessionID
			ui.forceResync = "onshow-resync"
			ui.updateFilterAndResync()
		end
	end)
	ui.clip:SetScript("OnUpdate", function()
		local cause = ui.forceResync
		if cause then
			S.refreshOrderList(cause)
			return
		end
		local now = GetTime()
		if ui.nextUpdateTick and ui.nextUpdateTick < now then
			ui.nextUpdateTick = now + 60
			local rowList = ui.rows
			for i = 1, #rowList do
				refreshPatronCell(i, rowList[i], true)
			end
		end
	end)
	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(_, orderType)
		local customerMode = orderType == 3 and not IsModifiedClick("ALT-SHIFT-BOOM")
		local browseFrame = ProfessionsFrame.OrdersPage.BrowseFrame
		local isPublicView = not customerMode
		browseFrame.OrderList:SetShown(isPublicView)
		browseFrame.SearchButton:SetShown(isPublicView)
		browseFrame.FavoritesSearchButton:SetShown(isPublicView)
		ui.root:SetShown(customerMode)
	end)
	local function RestoreOrderTabsAnchor()
		if not (C_AddOns and C_AddOns.IsAddOnLoaded) then return end
		if not C_AddOns.IsAddOnLoaded("EllesmereUI") and not C_AddOns.IsAddOnLoaded("EllesmereUIBlizzardSkin") then return end
		local bf = ProfessionsFrame and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage.BrowseFrame
		local tab, list = bf and bf.PublicOrdersButton, bf and bf.OrderList
		if not tab or not list then return end
		tab:ClearAllPoints()
		tab:SetPoint("BOTTOMLEFT", list, "TOPLEFT", -120, 0)
	end
	local orderTabFixBusy = false
	local orderTabAnchor = ProfessionsFrame and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage.BrowseFrame and ProfessionsFrame.OrdersPage.BrowseFrame.PublicOrdersButton
	if orderTabAnchor then
		hooksecurefunc(orderTabAnchor, "SetPoint", function()
			if orderTabFixBusy then return end
			orderTabFixBusy = true
			pcall(RestoreOrderTabsAnchor)
			orderTabFixBusy = false
		end)
	end
	function ui.cycleSortOrder(column, reverse)
		if ui.sortBy ~= column then
			ui.sortBy, ui.sortAsc = column, not reverse
		elseif ui.sortAsc ~= reverse then
			ui.sortAsc = reverse
		else
			ui.sortBy = nil
		end
		if column == 2 then
			if ui.sortBy == 2 then
				DFCN_PatronOffersDB.profitSortAsc = ui.sortAsc
			else
				DFCN_PatronOffersDB.profitSortAsc = nil
			end
		end
		local arrow = ui.sortArrow
		if ui.sortBy then
			local header = ui.headers[column]
			arrow:SetParent(header)
			arrow:ClearAllPoints()
			arrow:SetPoint("LEFT", header:GetFontString(), "RIGHT", 3, 0)
			arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
		arrow:SetShown(ui.sortBy ~= nil)
		renderOrderList(ui.orderList, "sort")
	end
end
do
	local function handleOrderCount(ot, count)
		if ot ~= 3 then return end
		if count == 0 and state.lastKnownOrderCount > 0 then
			ui.orderList = {}
		end
		state.lastKnownOrderCount = count
		if lastRawOrderCount ~= count or ui.partialData then
			S.refreshOrderList("cuoc-resync")
		end
		ui.orderCount = count
	end
	local function handleCanRequest()
		state.dfpoCanProceed = true
		local countMismatch = lastRawOrderCount ~= ui.orderCount or ui.partialData
		if countMismatch and ui.root:IsVisible() then
			ui.forceResync = "ccr-resync"
		end
	end
	local function updateCustomerName(newName, orderID)
		for i = 1, #ui.rows do
			local rowShadow = ui.rows[i]
			local order = rowShadow and rowShadow.orderInfo
			if order and order.orderID == orderID then
				order.customerName = newName
				refreshPatronCell(i, rowShadow, true)
			end
		end
	end
	local function updateRewards(newRewards, orderID)
		for i = 1, #ui.rows do
			local rowShadow = ui.rows[i]
			local order = rowShadow and rowShadow.orderInfo
			if order and order.orderID == orderID then
				order.npcOrderRewards = newRewards
				refreshOrderRow(rowShadow, order, i, "cur-refresh")
			end
		end
	end
	local function onItemDataLoaded(itemID, ok)
		local limit = ok and not ui.forceResync and ui.root:IsVisible() and #ui.rows or 0
		for i = 1, limit do
			local rowShadow = ui.rows[i]
			local order = rowShadow and rowShadow.orderInfo
			if order and order.itemID == itemID and order.badName then
				resolveOrderTitle(order)
				refreshOrderRow(rowShadow, order, i, "idlr-refresh")
			end
		end
	end
	local eventHandlers = {
		CRAFTINGORDERS_UPDATE_ORDER_COUNT = function(...) handleOrderCount(...) end,
		CRAFTINGORDERS_CAN_REQUEST = handleCanRequest,
		CRAFTINGORDERS_UPDATE_CUSTOMER_NAME = function(...) updateCustomerName(...) end,
		CRAFTINGORDERS_UPDATE_REWARDS = function(...) updateRewards(...) end,
		ITEM_DATA_LOAD_RESULT = function(...) onItemDataLoaded(...) end,
	}
	local eventFrame = CreateFrame("Frame")
	for eventName in pairs(eventHandlers) do
		eventFrame:RegisterEvent(eventName)
	end
	eventFrame:SetScript("OnEvent", function(_, event, ...)
		local handler = eventHandlers[event]
		if handler then handler(...) end
	end)
end
local OrderMultiButton = CreateFrame("Button", nil, ProfessionsFrame.OrdersPage.OrderView.OrderInfo, "MainMenuFrameButtonTemplate,InsecureActionButtonTemplate")
	if OrderMultiButton.__bg == nil then
		local noop = function() end
		OrderMultiButton.__bg = {SetBackdropColor = noop, SetBackdropBorderColor = noop}
	end
do
	local orderView = ProfessionsFrame.OrdersPage.OrderView
	local orderInfo = orderView.OrderInfo
	local concentrateButton = orderView.OrderDetails.SchematicForm.Details.CraftingChoicesContainer.ConcentrateContainer.ConcentrateToggleButton
	local function pickActiveOrderButton()
		local startBtn, createBtn, completeBtn = orderInfo.StartOrderButton, orderView.CreateButton, orderView.CompleteOrderButton
		if createBtn:IsShown() then
			local claimed = C_CraftingOrders.GetClaimedOrder()
			if (claimed or "").isFulfillable then
				return completeBtn, 3
			end
			return createBtn, 2
		end
		if startBtn:IsShown() then
			return startBtn, 1
		end
		if completeBtn:IsShown() then
			return completeBtn, 3
		end
		return nil
	end
	local function needsConcentrationForCurrentOrder()
		local order = orderView.order
		local requiredQuality = order and order.minQuality
		if not requiredQuality or requiredQuality <= 1 then return false end
		if concentrateButton:AtMaxQuality() then return false end
		local currentQuality = math.floor(concentrateButton.quality or 0)
		if concentrateButton:GetChecked() then
			currentQuality = currentQuality - 1
		end
		return currentQuality < requiredQuality
	end
	local concMirror = CreateFrame("CheckButton", nil, OrderMultiButton, "InsecureActionButtonTemplate")
	do
		concMirror:SetSize(28, 28)
		concMirror:SetPoint("RIGHT", OrderMultiButton, "LEFT", -4, 0)
		concMirror:SetNormalAtlas("UI-HUD-ActionBar-IconFrame")
		concMirror:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Down")
		concMirror:SetHighlightAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		concMirror:SetCheckedTexture("Interface/ICONS/Temp")
		concMirror:GetCheckedTexture():SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		concMirror:SetDisabledTexture("Interface/ICONS/UI_Concentration")
		concMirror:GetDisabledTexture():SetDesaturated(true)
		local overlayIcon = concMirror:CreateTexture(nil, "BACKGROUND")
		overlayIcon:SetPoint("TOPLEFT")
		overlayIcon:SetPoint("BOTTOMRIGHT", -2, 0)
		overlayIcon:SetTexture("Interface/ICONS/UI_Concentration")
		concMirror:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
		concMirror:SetMotionScriptsWhileDisabled(true)
		concMirror:SetAttribute("useOnKeyDown", false)
		concMirror:SetAttribute("type", "click")
		concMirror:SetAttribute("clickbutton", concentrateButton)
		concMirror:SetScript("OnEnter", function(_, ...)
			concentrateButton:GetScript("OnEnter")(concMirror, ...)
		end)
		concMirror:SetScript("OnLeave", function(_, ...)
			concentrateButton:GetScript("OnLeave")(concMirror, ...)
		end)
		for key in pairs(ProfessionsConcentrateToggleButtonMixin) do
			concMirror[key] = function(_, ...)
				return concentrateButton[key](concentrateButton, ...)
			end
		end
	end
	local function validateActionButton()
		local target, kind = pickActiveOrderButton()
		local usable = target and target:IsEnabled() or false
		OrderMultiButton:SetEnabled(usable)
		if target and target.LockHighlight and target.UnlockHighlight then
			target:LockHighlight()
			target:UnlockHighlight()
		end
		if not usable and kind == 2 then
			if needsConcentrationForCurrentOrder() then
				OrderMultiButton:SetText(L"Quality Not Met")
			else
				OrderMultiButton:SetText(L"Insufficient Materials")
			end
		elseif kind == 2 and UnitCastingInfo("player") then
			OrderMultiButton:SetText(L"Cancel")
		else
			local label = "???"
			if kind == 1 then
				label = PROFESSIONS_START_ORDER
			elseif kind == 2 then
				label = target:GetText()
			elseif kind == 3 then
				label = PROFESSIONS_COMPLETE_ORDER
			end
			OrderMultiButton:SetText(label)
		end
		if kind == 2 then
			concMirror:SetChecked(concentrateButton:GetChecked())
			concMirror:SetEnabled(concentrateButton:IsEnabled())
			concMirror:SetShown(needsConcentrationForCurrentOrder())
		else
			concMirror:Hide()
		end
	end
	local castBar, clearCastBarHold = CreateFrame("Frame", nil, OrderMultiButton)
	do
		castBar:SetPoint("BOTTOMLEFT", 4, 3)
		castBar:SetPoint("BOTTOMRIGHT", -4, 3)
		castBar:SetHeight(2)
		castBar:Hide()
		local trackBg = castBar:CreateTexture(nil, "BACKGROUND")
		trackBg:SetColorTexture(0.2, 0.2, 0.2)
		trackBg:SetHeight(2)
		trackBg:SetPoint("LEFT")
		trackBg:SetPoint("RIGHT")
		local fill = castBar:CreateTexture(nil, "ARTWORK")
		fill:SetPoint("LEFT")
		fill:SetHeight(2)
		fill:SetColorTexture(1, 1, 1)
		local trackedGUID, holdState
		local function updateCastFill()
			local _, _, _, startMs, endMs, isTrade, guid = UnitCastingInfo("player")
			if not (isTrade and startMs and endMs) then
				if holdState then
					fill:SetWidth(castBar:GetWidth())
				else
					castBar:Hide()
				end
				return
			end
			local width = castBar:GetWidth()
			local fraction = (GetTime() * 1000 - startMs) / (endMs - startMs)
			fill:SetWidth(math.min(width, math.max(0.01, width * fraction)))
			trackedGUID = guid
		end
		local function onCastEvent(_, event, _, guid)
			if event == "UNIT_SPELLCAST_START" and select(6, UnitCastingInfo("player")) and OrderMultiButton:IsVisible() then
				fill:SetVertexColor(1, 0.75, 0)
				castBar:Show()
				updateCastFill(castBar)
				validateActionButton()
			elseif event == "UNIT_SPELLCAST_SUCCEEDED" and guid == trackedGUID then
				castBar:Show()
				fill:SetVertexColor(0.15, 0.85, 0.25)
				holdState, trackedGUID = 1, nil
				validateActionButton()
			elseif event == "UNIT_SPELLCAST_STOP" and guid == trackedGUID and not holdState then
				castBar:Hide()
				validateActionButton()
			end
		end
		clearCastBarHold = function()
			holdState = nil
		end
		castBar:SetScript("OnEvent", onCastEvent)
		castBar:SetScript("OnUpdate", updateCastFill)
		castBar:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
		castBar:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
		castBar:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
	end
	local actionButtonName = "DFCN_PatronOffersMagicButton"
	local actionButton
	do
		local nameBase, nameIndex = actionButtonName, 1
		while _G[actionButtonName] ~= nil do
			actionButtonName = nameBase .. nameIndex
			nameIndex = nameIndex + 1
		end
		actionButton = CreateFrame("Button", actionButtonName, nil, "InsecureActionButtonTemplate")
		actionButton:SetAttribute("useOnKeyDown", false)
		local pendingA, pendingB, pendingC
		local pendingSound
		local function assignPending(a, b, c)
			pendingA, pendingB, pendingC = a, b, c
		end
		local function startOrderAction()
			return "click", orderView.OrderInfo.StartOrderButton
		end
		local function craftActionA()
			if concentrateButton:IsShown() and concentrateButton:GetChecked() and not needsConcentrationForCurrentOrder() then
				return "click", concentrateButton
			end
		end
		local function craftActionB()
			return "click", orderView.CreateButton
		end
		local function completeOrderAction()
			return "click", orderView.CompleteOrderButton
		end
		local function stopCastingAction()
			PlaySound(12334)
			return "macro", "/stopcasting"
		end
		actionButton:SetScript("PreClick", function()
			local actionType, actionArg
			if pendingA then
				actionType, actionArg = pendingA()
			end
			pendingA, pendingB, pendingC = pendingB, pendingC, nil
			if actionType == "click" then
				actionButton:SetAttribute("type", "click")
				actionButton:SetAttribute("clickbutton", actionArg)
			else
				actionButton:SetAttribute("type", nil)
			end
		end)
		OrderMultiButton:SetScript("PreClick", function()
			if DFCN_PatronOffersDB.autoEquipProficiencyTool then
				local currentOrder = ProfessionsFrame.OrdersPage.OrderView.order
				if currentOrder and currentOrder.orderType == 3 then
					if EquipBestProficiencyTool() == false then
						assignPending(nil)
						OrderMultiButton:SetAttribute("type", nil)
						return
					end
				end
			end
			if InCombatLockdown() then
				GameTooltip:SetOwner(OrderMultiButton, "ANCHOR_TOP")
				GameTooltip:SetText("|cffff2000" .. SPELL_FAILED_AFFECTING_COMBAT)
				return
			end
			local _, kind = pickActiveOrderButton()
			if kind == 1 then
				assignPending(startOrderAction)
			elseif kind == 2 then
				if UnitCastingInfo("player") then
					assignPending(stopCastingAction)
				else
					assignPending(craftActionA, craftActionB)
				end
			elseif kind == 3 then
				assignPending(completeOrderAction)
			end
			validateActionButton()
			OrderMultiButton:SetAttribute("type", pendingA and "macro" or nil)
			if pendingA then
				PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
			end
		end)
		OrderMultiButton:SetScript("PostClick", function()
			local soundId = pendingSound
			pendingSound = nil
			assignPending(nil)
			if soundId then
				local ok, esh = PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
				local lastId = math.min(ok and esh or soundId, soundId + 10)
				for id = soundId, lastId do
					StopSound(id)
				end
			end
		end)
	end
	OrderMultiButton:SetAttribute("useOnKeyDown", false)
	OrderMultiButton:SetAttribute("type", "macro")
	local clickMacro = (SLASH_CLICK1 .. " " .. actionButtonName .. "\n"):rep(3)
	OrderMultiButton:SetAttribute("macrotext", SLASH_STOPCASTING1 .. "\n" .. clickMacro)
	OrderMultiButton:SetText("Magic Button")
	local multiButtonHeight = 32
	OrderMultiButton:SetHeight(multiButtonHeight)
	OrderMultiButton:SetPoint("BOTTOM", 4, 50)
	local function applyMultiButtonSkin()
		if not OrderMultiButton then return end
		local E = _G.ElvUI and unpack(_G.ElvUI)
		local elvUIActive = E and E.Skins
		if elvUIActive then
			OrderMultiButton:SetNormalTexture("")
			OrderMultiButton:SetPushedTexture("")
			OrderMultiButton:SetDisabledTexture("")
			OrderMultiButton:SetHighlightTexture("")
			local regionCount = OrderMultiButton:GetNumRegions()
			for i = 1, regionCount do
				local region = select(i, OrderMultiButton:GetRegions())
				if region and region:GetObjectType() == "Texture" then
					region:SetTexture("")
					region:Hide()
				end
			end
			local bgTexture = OrderMultiButton:CreateTexture(nil, "BACKGROUND")
			bgTexture:SetAllPoints()
			bgTexture:SetColorTexture(0.085, 0.085, 0.085, 1)
			local function makeBorder(p1, p2, size, horizontal)
				local border = OrderMultiButton:CreateTexture(nil, "OVERLAY")
				border:SetPoint(p1, OrderMultiButton, p1, 0, 0)
				border:SetPoint(p2, OrderMultiButton, p2, 0, 0)
				if horizontal then
					border:SetHeight(size)
				else
					border:SetWidth(size)
				end
				border:SetColorTexture(1, 0, 0, 0)
				border:Hide()
				return border
			end
			local topBorder = makeBorder("TOPLEFT", "TOPRIGHT", 0.7, true)
			local bottomBorder = makeBorder("BOTTOMLEFT", "BOTTOMRIGHT", 0.7, true)
			local leftBorder = makeBorder("TOPLEFT", "BOTTOMLEFT", 0.7, false)
			local rightBorder = makeBorder("TOPRIGHT", "BOTTOMRIGHT", 0.7, false)
			OrderMultiButton.borders = {topBorder, bottomBorder, leftBorder, rightBorder}
			OrderMultiButton:SetNormalFontObject("GameFontNormal")
			OrderMultiButton:SetHighlightFontObject("GameFontHighlight")
			OrderMultiButton:SetDisabledFontObject("GameFontDisable")
			local fontString = OrderMultiButton:GetFontString()
			if fontString then
				fontString:SetTextColor(1, 0.82, 0, 1)
				fontString:ClearAllPoints()
				fontString:SetPoint("CENTER")
			end
			OrderMultiButton:SetScript("OnEnter", function(self)
				if not self:IsEnabled() then return end
				local fs = self:GetFontString()
				if fs then fs:SetTextColor(1, 1, 1, 1) end
				if self.borders then
					for _, border in ipairs(self.borders) do
						border:SetColorTexture(0.769, 0.122, 0.231, 1)
						border:Show()
					end
				end
			end)
			OrderMultiButton:SetScript("OnLeave", function(self)
				if not self:IsEnabled() then return end
				local fs = self:GetFontString()
				if fs then fs:SetTextColor(1, 0.82, 0, 1) end
				if self.borders then
					for _, border in ipairs(self.borders) do
						border:SetColorTexture(1, 0, 0, 0)
						border:Hide()
					end
				end
			end)
			OrderMultiButton:SetScript("OnEnable", function(self)
				local fs = self:GetFontString()
				if fs then fs:SetTextColor(1, 0.82, 0, 1) end
			end)
			OrderMultiButton:SetScript("OnDisable", function(self)
				local fs = self:GetFontString()
				if fs then fs:SetTextColor(1, 0, 0, 1) end
			end)
		else
			local WSkin = GetEUIWSkin()
			if WSkin then
				pcall(WSkin.Button, OrderMultiButton)
			else
				local nduiB = GetNDuiBase()
				if nduiB then
					pcall(nduiB.Reskin, OrderMultiButton)
				end
			end
			local normalFont, disabledFont, highlightFont = GameFontNormalMed3, GameFontDisableMed3, GameFontHighlightMedium
			OrderMultiButton:SetNormalFontObject(normalFont)
			OrderMultiButton:SetDisabledFontObject(disabledFont)
			OrderMultiButton:SetHighlightFontObject(highlightFont)
		end
	end
	local skinWaiter = CreateFrame("Frame")
	skinWaiter.elapsed = 0
	skinWaiter:SetScript("OnUpdate", function(self, elapsed)
		self.elapsed = self.elapsed + elapsed
		if self.elapsed < 0.2 then return end
		self.elapsed = 0
		if OrderMultiButton then
			applyMultiButtonSkin()
			self:SetScript("OnUpdate", nil)
		end
	end)
	local startHolder = CreateFrame("Frame", nil, orderInfo.StartOrderButton:GetParent())
	startHolder:SetAllPoints()
	orderInfo.StartOrderButton:SetParent(startHolder)
	OrderMultiButton:HookScript("OnShow", function()
		startHolder:Hide()
		validateActionButton()
	end)
	OrderMultiButton:HookScript("OnHide", function()
		startHolder:Show()
		OrderMultiButton:Hide()
		clearCastBarHold()
		if GameTooltip:IsOwned(OrderMultiButton) then
			GameTooltip:Hide()
		end
	end)
	local mirroredSource, mirroredSourceEnter
	local function stopMirroring(self)
		local onLeave = mirroredSourceEnter and mirroredSource:GetScript("OnLeave")
		if onLeave then
			securecall(onLeave, mirroredSource)
		end
		mirroredSource, mirroredSourceEnter = nil, nil
		if GameTooltip:IsOwned(OrderMultiButton) and not OrderMultiButton:IsMouseMotionFocus() then
			GameTooltip:Hide()
		end
	end
	local function startMirroring(self, ...)
		local label = OrderMultiButton:GetText()
		if label == L"Insufficient Materials" or label == L"Quality Not Met" then
			return
		end
		local source = pickActiveOrderButton()
		local sourceEnter = source and source:GetScript("OnEnter")
		if mirroredSource and mirroredSource ~= source then
			stopMirroring(self)
		end
		mirroredSource, mirroredSourceEnter = (sourceEnter and source) or nil, sourceEnter
		if sourceEnter then
			sourceEnter(source, ...)
		end
	end
	OrderMultiButton:SetScript("OnEnter", startMirroring)
	OrderMultiButton:SetScript("OnLeave", stopMirroring)
	hooksecurefunc(orderView, "SetOrderState", function(self)
		if self ~= orderView then return end
		validateActionButton()
		if OrderMultiButton:IsMouseMotionFocus() then
			startMirroring(OrderMultiButton)
		end
	end)
	hooksecurefunc(orderView, "UpdateCreateButton", validateActionButton)
	hooksecurefunc(orderView, "UpdateStartOrderButton", validateActionButton)
	hooksecurefunc(orderView, "SetOrder", function(_, order)
		local orderType = order and order.orderType
		OrderMultiButton:SetShown(orderType and orderType >= 0 and orderType <= 3)
	end)
end
local function UpdateOrderMultiButtonVisibility()
	if not OrderMultiButton then return end
	local orderView = ProfessionsFrame and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage.OrderView
	if not orderView then OrderMultiButton:Hide() return end
	local order = orderView.order
	if not order then OrderMultiButton:Hide() return end
	local orderType = order.orderType
	if orderType >= 0 and orderType <= 3 then
		OrderMultiButton:SetShown(true)
		if orderType == 2 then
			OrderMultiButton:ClearAllPoints()
			OrderMultiButton:SetPoint("BOTTOM", 4, 120)
		else
			OrderMultiButton:ClearAllPoints()
			OrderMultiButton:SetPoint("BOTTOM", 4, 50)
		end
	else
		OrderMultiButton:SetShown(false)
	end
end
S.UpdateOrderMultiButtonVisibility = UpdateOrderMultiButtonVisibility
S.refreshSlotIcon = refreshSlotIcon
S.renderOrderList = renderOrderList
S.sortOrderRecords = sortOrderRecords
S.GetBestDisplayReagent = GetBestDisplayReagent