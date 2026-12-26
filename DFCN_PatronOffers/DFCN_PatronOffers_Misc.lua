local ADDON_NAME, T = ...
local S = T.shared
local state = T.state
local GetLowestCostReagentInfo, HasAuctionator, L, PerformOneClickShopping = S.GetLowestCostReagentInfo, S.HasAuctionator, S.L, S.PerformOneClickShopping
local SilentPrint, SkinFrame, SummaryFrame, SwitchActionBarIfNeeded = S.SilentPrint, S.SkinFrame, S.SummaryFrame, S.SwitchActionBarIfNeeded
local isOrderChecked, ui = S.isOrderChecked, S.ui
local lastAutoSwitchTime = 0
local function SwitchToCustomerOrdersComplete()
	if not DFCN_PatronOffersDB.autoSwitchToCustomer then return end
	local frame = ProfessionsFrame
	if not frame or not frame:IsShown() then return end
	local tabID = frame.craftingOrdersTabID
	if not tabID then return end
	local tabSystem = frame.TabSystem
	if tabSystem then
		if tabSystem.IsTabShown and not tabSystem:IsTabShown(tabID) then return end
		local tabButton = tabSystem.GetTabButton and tabSystem:GetTabButton(tabID)
		if tabButton and not tabButton:IsEnabled() then return end
	else
		return
	end
	if frame.SetTab then
		pcall(frame.SetTab, frame, tabID)
	end
	C_Timer.After(0, function()
		local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
		if ordersPage and ordersPage.SetCraftingOrderType then
			pcall(ordersPage.SetCraftingOrderType, ordersPage, 3)
		end
	end)
end
C_Timer.After(0, function()
	if ProfessionsFrame and ProfessionsFrame:IsShown() then
		SwitchToCustomerOrdersComplete()
	end
end)
local professionShowFrame = CreateFrame("Frame")
professionShowFrame:RegisterEvent("TRADE_SKILL_SHOW")
professionShowFrame:SetScript("OnEvent", function()
	C_Timer.After(0.1, function()
		if ui.versionToggleBtn and ui.UpdateVersionButtonColor then
			ui.UpdateVersionButtonColor(ui.versionToggleBtn)
		end
	end)
	local now = GetTime()
	if now - lastAutoSwitchTime > 0.3 then
		lastAutoSwitchTime = now
		C_Timer.After(0, SwitchToCustomerOrdersComplete)
	end
end)
local function DFPO_PurchaseRanks(specPage, count)
	if not specPage or not specPage.GetDetailedPanelNodeID or not C_Traits or not C_Traits.PurchaseRank then return 0 end
	local configID = specPage:GetConfigID()
	local nodeID = specPage:GetDetailedPanelNodeID()
	if not configID or not nodeID then return 0 end
	if specPage.IsCommitInProgress and specPage:IsCommitInProgress() then return 0 end
	local purchased = 0
	for _ = 1, count do
		local ok = C_Traits.PurchaseRank(configID, nodeID)
		if not ok then break end
		purchased = purchased + 1
		if specPage.UpdateConfigButtonsState then specPage:UpdateConfigButtonsState() end
	end
	if purchased > 0 and specPage.DetailedView and specPage.DetailedView.Path and specPage.DetailedView.Path.AddKnowledgeAnim then
		specPage.DetailedView.Path.AddKnowledgeAnim:Restart()
	end
	return purchased
end
local function DFPO_PurchaseAllRanks(specPage)
	if not specPage or not specPage.GetDetailedPanelNodeID or not C_Traits or not C_Traits.PurchaseRank then return 0 end
	local configID = specPage:GetConfigID()
	local nodeID = specPage:GetDetailedPanelNodeID()
	if not configID or not nodeID then return 0 end
	if specPage.IsCommitInProgress and specPage:IsCommitInProgress() then return 0 end
	local purchased = 0
	for _ = 1, 500 do
		local ok = C_Traits.PurchaseRank(configID, nodeID)
		if not ok then break end
		purchased = purchased + 1
		if specPage.UpdateConfigButtonsState then specPage:UpdateConfigButtonsState() end
	end
	if purchased > 0 and specPage.DetailedView and specPage.DetailedView.Path and specPage.DetailedView.Path.AddKnowledgeAnim then
		specPage.DetailedView.Path.AddKnowledgeAnim:Restart()
	end
	return purchased
end
local function DFPO_UpdateSpecQuickButtons(specPage)
	local detailed = specPage and specPage.DetailedView
	if not detailed or not detailed.SpendPointsButton or not detailed.DFPOPlus5Button or not detailed.DFPOAllButton then return end
	local spend = detailed.SpendPointsButton
	detailed.DFPOPlus5Button:SetShown(spend:IsShown())
	detailed.DFPOAllButton:SetShown(spend:IsShown())
	if spend:IsShown() then
		detailed.DFPOPlus5Button:SetEnabled(spend:IsEnabled())
		detailed.DFPOAllButton:SetEnabled(spend:IsEnabled())
	end
end
local function DFPO_CreateSpecQuickButtons(specPage)
	local detailed = specPage and specPage.DetailedView
	if not detailed or not detailed.SpendPointsButton then return end
	if detailed.DFPOPlus5Button then return end
	local parent = detailed.SpendPointsButton:GetParent()
	if not parent then return end
	local plus5 = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	plus5:SetSize(52, 22)
	plus5:SetText("+5")
	plus5:SetPoint("LEFT", detailed.SpendPointsButton, "RIGHT", 4, 0)
	plus5:SetScript("OnClick", function()
		DFPO_PurchaseRanks(specPage, 5)
	end)
	SkinFrame(plus5)
	local all = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	all:SetSize(52, 22)
	all:SetText(LOCALE_zhCN and "+全部" or "+全部")--lnui
	all:SetPoint("LEFT", plus5, "RIGHT", 2, 0)
	all:SetScript("OnClick", function()
		DFPO_PurchaseAllRanks(specPage)
	end)
	SkinFrame(all)
	detailed.DFPOPlus5Button = plus5
	detailed.DFPOAllButton = all
	DFPO_UpdateSpecQuickButtons(specPage)
end
local function DFPO_InitSpecQuickButtons()
	local specPage = ProfessionsFrame and ProfessionsFrame.SpecPage
	if not specPage or not specPage.DetailedView then
		C_Timer.After(0.2, DFPO_InitSpecQuickButtons)
		return
	end
	if not specPage.dfpoQuickHooked then
		specPage.dfpoQuickHooked = true
		hooksecurefunc(specPage, "UpdateDetailedPanel", function(self)
			DFPO_UpdateSpecQuickButtons(self)
		end)
	end
	DFPO_CreateSpecQuickButtons(specPage)
end
if ProfessionsFrame and ProfessionsFrame.SpecPage then
	ProfessionsFrame.SpecPage:HookScript("OnShow", function()
		DFPO_InitSpecQuickButtons()
	end)
end
local originalCraftingGetWidth = nil
local originalSpecGetWidth = nil
local originalUIScale = nil
local isUIScaled = false
local function getSafeWidthByScale(scale)
	if scale < 0.78 then
		return 940
	else
		return 680
	end
end
local function shouldOverride(scale)
	return scale >= 0.65
end
local function needUIScale(scale)
	return scale >= 0.86
end
local function applyWidthHook(fixedWidth)
	if not ProfessionsFrame then return end
	if ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.GetDesiredPageWidth then
		if not originalCraftingGetWidth then
			originalCraftingGetWidth = ProfessionsFrame.CraftingPage.GetDesiredPageWidth
		end
		ProfessionsFrame.CraftingPage.GetDesiredPageWidth = function()
			return fixedWidth
		end
	end
	if ProfessionsFrame.SpecPage and ProfessionsFrame.SpecPage.GetDesiredPageWidth then
		if not originalSpecGetWidth then
			originalSpecGetWidth = ProfessionsFrame.SpecPage.GetDesiredPageWidth
		end
		ProfessionsFrame.SpecPage.GetDesiredPageWidth = function()
			return fixedWidth
		end
	else
		local function hookSpecLater()
			if ProfessionsFrame.SpecPage and ProfessionsFrame.SpecPage.GetDesiredPageWidth then
				if not originalSpecGetWidth then
					originalSpecGetWidth = ProfessionsFrame.SpecPage.GetDesiredPageWidth
				end
				ProfessionsFrame.SpecPage.GetDesiredPageWidth = function()
					return fixedWidth
				end
				if ProfessionsFrame.ApplyDesiredWidth then
					ProfessionsFrame:ApplyDesiredWidth()
				end
			else
				C_Timer.After(0.2, hookSpecLater)
			end
		end
		hookSpecLater()
	end
	if ProfessionsFrame.ApplyDesiredWidth then
		ProfessionsFrame:ApplyDesiredWidth()
	end
end
local function restoreWidthHook()
	if not ProfessionsFrame then return end
	if originalCraftingGetWidth and ProfessionsFrame.CraftingPage then
		ProfessionsFrame.CraftingPage.GetDesiredPageWidth = originalCraftingGetWidth
		originalCraftingGetWidth = nil
	end
	if originalSpecGetWidth and ProfessionsFrame.SpecPage then
		ProfessionsFrame.SpecPage.GetDesiredPageWidth = originalSpecGetWidth
		originalSpecGetWidth = nil
	end
	if ProfessionsFrame.ApplyDesiredWidth then
		ProfessionsFrame:ApplyDesiredWidth()
	end
end
local function OnAuctionHouseShow()
	if not DFCN_PatronOffersDB.autoAdjustWithAH then return end
	local currentScale = UIParent:GetScale()
	if not shouldOverride(currentScale) then
		return
	end
	if needUIScale(currentScale) then
		originalUIScale = currentScale
		UIParent:SetScale(0.85)
		isUIScaled = true
		applyWidthHook(680)
	else
		local fixedWidth = getSafeWidthByScale(currentScale)
		applyWidthHook(fixedWidth)
	end
end
local function OnAuctionHouseClosed()
	if not DFCN_PatronOffersDB.autoAdjustWithAH then return end
	restoreWidthHook()
	if isUIScaled and originalUIScale then
		UIParent:SetScale(originalUIScale)
		isUIScaled = false
		originalUIScale = nil
	end
end
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
eventFrame:RegisterEvent("AUCTION_HOUSE_CLOSED")
eventFrame:SetScript("OnEvent", function(self, event)
	if event == "AUCTION_HOUSE_SHOW" then
		SwitchActionBarIfNeeded()
		OnAuctionHouseShow()
		if DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoShoppingSearch then
			if SummaryFrame and SummaryFrame:IsShown() and SummaryFrame.currentMaterialNeeds and next(SummaryFrame.currentMaterialNeeds) then
				C_Timer.After(1, function()
					PerformOneClickShopping()
				end)
			end
		else
			state.lastMaterialNeedsSnapshot = nil
		end
	elseif event == "AUCTION_HOUSE_CLOSED" then
		OnAuctionHouseClosed()
		if DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoSwitchActionBar and not InCombatLockdown() then
			ChangeActionBarPage(1)
		end
	end
end)
local function Initialize()
	if ProfessionsFrame then
		if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
			OnAuctionHouseShow()
		end
	else
		C_Timer.After(0.5, Initialize)
	end
end
Initialize()
local function GetSafeVendorPrice(itemID)
	if not (Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetVendorPriceByItemID) then
		return nil
	end
	local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
	if type(vp) == "number" and vp > 0 then
		return vp
	end
	return nil
end
local function AutoBuyMissingVendorItems()
	if not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoBuyVendorItems) then return end
	if not SummaryFrame then return end
	local needs = SummaryFrame.currentMaterialNeeds
	if not needs then return end
	local vendorNeeds = {}
	for itemID, data in pairs(needs) do
		if itemID ~= -1 then
			local count = data and data.count
			if type(count) ~= "number" then
				count = 0
			end
			if count > 0 then
				local vp = GetSafeVendorPrice(itemID)
				if vp then
					local ahPrice = nil
					if HasAuctionator() then
						ahPrice = Auctionator.API.v1.GetAuctionPriceByItemID(AUCTIONATOR_L_REAGENT_SEARCH, itemID)
					end
					if not ahPrice or vp <= ahPrice then
						vendorNeeds[itemID] = { count = count, price = vp }
					end
				end
			end
		end
	end
	if not next(vendorNeeds) then return end
	local merchantCount = GetMerchantNumItems()
	if type(merchantCount) ~= "number" or merchantCount <= 0 then
		return
	end
	local purchased = 0
	for i = 1, merchantCount do
		local itemID = GetMerchantItemID(i)
		if itemID and vendorNeeds[itemID] then
			local need = vendorNeeds[itemID].count
			local price = vendorNeeds[itemID].price
			if type(price) == "number" and price > 0 then
				local playerMoney = GetMoney()
				local canBuyCount = math.floor(playerMoney / price)
				local buyCount = math.min(need, canBuyCount)
				if buyCount > 0 then
					BuyMerchantItem(i, buyCount)
					purchased = purchased + buyCount
					local itemLink = GetMerchantItemLink(i) or ('|Hitem:' .. itemID .. '|h' .. L'[Item]' .. '|h')
					SilentPrint(L'Msg_BuyFromNPC' .. itemLink .. ' x ' .. buyCount)
					vendorNeeds[itemID].count = need - buyCount
					if vendorNeeds[itemID].count <= 0 then
						vendorNeeds[itemID] = nil
					end
				end
			end
		end
	end
	if purchased > 0 then
		C_Timer.After(0.5, function()
			if SummaryFrame and SummaryFrame:IsShown() then
				T.UpdateSummaryWindow()
			end
		end)
	end
end
local merchantEventFrame = CreateFrame("Frame")
merchantEventFrame:RegisterEvent("MERCHANT_SHOW")
merchantEventFrame:SetScript("OnEvent", function(self, event)
	if event == "MERCHANT_SHOW" then
		if not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoBuyVendorItems) then return end
		if not (Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetVendorPriceByItemID) then return end
		local hasVendorNeed = false
		if SummaryFrame and SummaryFrame.currentMaterialNeeds then
			for itemID, data in pairs(SummaryFrame.currentMaterialNeeds) do
				if itemID ~= -1 then
					local vp = GetSafeVendorPrice(itemID)
					if vp then
						hasVendorNeed = true
						break
					end
				end
			end
		end
		if not hasVendorNeed then return end
		C_Timer.After(1, AutoBuyMissingVendorItems)
	end
end)
local function HasIgnoredBagForCleanup()
	if C_Container.GetBackpackAutosortDisabled() then
		return true
	end
	for bagID = 1, NUM_BAG_SLOTS do
		if C_Container.GetBagSlotFlag(bagID, Enum.BagSlotFlags.DisableAutoSort) then
			return true
		end
	end
	return false
end
local mailFrame = CreateFrame("Frame")
mailFrame:RegisterEvent("MAIL_SHOW")
mailFrame:SetScript("OnEvent", function()
	if InCombatLockdown() then return end
	SwitchActionBarIfNeeded()
	local closeMonitorTimer = nil
	local function stopCloseMonitor()
		if closeMonitorTimer then
			closeMonitorTimer:Cancel()
			closeMonitorTimer = nil
		end
	end
	local function monitorMailClosed()
		if not (MailFrame and MailFrame:IsShown()) then
			if DFCN_PatronOffersDB.autoSwitchActionBar and not InCombatLockdown() then
				local shouldRestore = true
				if (AuctionHouseFrame and AuctionHouseFrame:IsShown()) or (ProfessionsFrame and ProfessionsFrame:IsShown()) then
					shouldRestore = false
				end
				if shouldRestore and not (UnitCastingInfo("player") or UnitChannelInfo("player")) then
					ChangeActionBarPage(1)
				end
			end
			if DFCN_PatronOffersDB.autoMailManagement and not InCombatLockdown() and not C_Bank.AreAnyBankTypesViewable() and HasIgnoredBagForCleanup() then
				C_Container.SortBags()
			end
			stopCloseMonitor()
		else
			closeMonitorTimer = C_Timer.NewTimer(0.3, monitorMailClosed)
		end
	end
	C_Timer.After(0.2, monitorMailClosed)
	if DFCN_PatronOffersDB.autoMailManagement then
		local emptyDeletionTimer = nil
		local pendingDeleteIndex = nil
		local pendingCheckCount = 0
		local printedEmptyInfo = false
		local function stopEmptyDeletion()
			if emptyDeletionTimer then
				emptyDeletionTimer:Cancel()
				emptyDeletionTimer = nil
			end
			pendingDeleteIndex = nil
			pendingCheckCount = 0
		end
		local function isMailEmpty(index)
			local success, _, _, _, _, money, CODAmount, _, hasItem = pcall(GetInboxHeaderInfo, index)
			if not success then return false end
			return (not hasItem or hasItem == 0) and (money or 0) == 0 and (CODAmount or 0) == 0
		end
		local function deleteEmptyMails()
			if InCombatLockdown() then return end
			if not (MailFrame and MailFrame:IsShown()) then stopEmptyDeletion() return end
			if pendingDeleteIndex then
				local currentCount = GetInboxNumItems()
				if not currentCount or pendingDeleteIndex > currentCount then
					pendingDeleteIndex = nil
					pendingCheckCount = 0
					deleteEmptyMails()
					return
				end
				if isMailEmpty(pendingDeleteIndex) then
					pendingCheckCount = pendingCheckCount + 1
					if pendingCheckCount >= 2 then
						GetInboxText(pendingDeleteIndex)
						DeleteInboxItem(pendingDeleteIndex)
						if not printedEmptyInfo then
							SilentPrint(L'Msg_DeletedEmptyMail')
							printedEmptyInfo = true
						end
						pendingDeleteIndex = nil
						pendingCheckCount = 0
						emptyDeletionTimer = C_Timer.NewTimer(0.2, deleteEmptyMails)
						return
					else
						emptyDeletionTimer = C_Timer.NewTimer(0.1, deleteEmptyMails)
						return
					end
				else
					pendingDeleteIndex = nil
					pendingCheckCount = 0
					emptyDeletionTimer = C_Timer.NewTimer(0.1, deleteEmptyMails)
					return
				end
			end
			local numMails = GetInboxNumItems()
			if not numMails or numMails == 0 then
				stopEmptyDeletion()
				return
			end
			for i = numMails, 1, -1 do
				if isMailEmpty(i) then
					pendingDeleteIndex = i
					pendingCheckCount = 0
					deleteEmptyMails()
					return
				end
			end
			stopEmptyDeletion()
		end
		local printedMailInfo = false
		local openAllMailTimer = nil
		local function pollOpenAllMail()
			if not (MailFrame and MailFrame:IsShown()) then
				if openAllMailTimer then openAllMailTimer:Cancel() end
				openAllMailTimer = nil
				return
			end
			if not printedMailInfo then
				local count = 0
				local numMails = GetInboxNumItems()
				if numMails and numMails > 0 then
					for i = 1, numMails do
						local ok, _, _, _, _, money, _, _, hasItem = pcall(GetInboxHeaderInfo, i)
						if ok and (hasItem or (money and money > 0)) then
							count = count + 1
						end
					end
				end
				if count > 0 then
					SilentPrint(string.format(L"Msg_CollectingMail", count))
				end
				printedMailInfo = true
			end
			if _G.OpenAllMail and _G.OpenAllMail.Click then
				_G.OpenAllMail:Click()
			end
			openAllMailTimer = C_Timer.NewTimer(0.5, pollOpenAllMail)
		end
		openAllMailTimer = C_Timer.NewTimer(SummaryFrame and SummaryFrame:IsShown() and 1.5 or 0.5, pollOpenAllMail)
		local mailCountStableTimer = nil
		local lastCount = nil
		local stableCount = 0
		local function checkMailCountStable()
			if not (MailFrame and MailFrame:IsShown()) then
				if mailCountStableTimer then
					mailCountStableTimer:Cancel()
					mailCountStableTimer = nil
				end
				return
			end
			local currentCount = GetInboxNumItems()
			if currentCount == lastCount then
				stableCount = stableCount + 1
				if stableCount >= 2 then
					if mailCountStableTimer then
						mailCountStableTimer:Cancel()
						mailCountStableTimer = nil
					end
					if MailFrame and MailFrame:IsShown() then
						deleteEmptyMails()
					end
					return
				end
			else
				stableCount = 0
			end
			lastCount = currentCount
			mailCountStableTimer = C_Timer.NewTimer(0.3, checkMailCountStable)
		end
		C_Timer.After(SummaryFrame and SummaryFrame:IsShown() and 1.5 or 0.5, checkMailCountStable)
	end
	if not (DFCN_PatronOffersDB.autoShoppingSearch and SummaryFrame and SummaryFrame:IsShown()) then return end
	local filteredOrders = {}
	for _, orderInfo in ipairs(ui.orderList) do
		local hasPlayerReagents = false
		if orderInfo.recipeSchematic then
			for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
				if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
					hasPlayerReagents = true
					break
				end
			end
		end
		if not hasPlayerReagents and orderInfo.optimalMix and orderInfo.optimalMix.finishingItemID then
			hasPlayerReagents = true
		end
		if hasPlayerReagents and isOrderChecked(orderInfo.orderID) then
			table.insert(filteredOrders, orderInfo)
		end
	end
	local totalDemand = {}
	for _, orderInfo in ipairs(filteredOrders) do
		if orderInfo.recipeSchematic then
			for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
				if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
					local mixEntries = orderInfo.optimalMix and orderInfo.optimalMix.slots and orderInfo.optimalMix.slots[slot.slotIndex]
					if mixEntries then
						for _, entry in ipairs(mixEntries) do
							totalDemand[entry.itemID] = (totalDemand[entry.itemID] or 0) + entry.quantity
						end
					else
						local cheapestItemID, _, _ = GetLowestCostReagentInfo(slot.reagents)
						if cheapestItemID then
							local required = slot.quantityRequired
							totalDemand[cheapestItemID] = (totalDemand[cheapestItemID] or 0) + required
						end
					end
				end
			end
			if orderInfo.optimalMix and orderInfo.optimalMix.finishingItemID then
				local finID = orderInfo.optimalMix.finishingItemID
				local finQty = orderInfo.optimalMix.finishingQuantity or 1
				totalDemand[finID] = (totalDemand[finID] or 0) + finQty
			end
		end
	end
	if not next(totalDemand) then return end
	local printed = false
	local pollTimer = nil
	local INTERVAL = 0.2
	local function stopPoll()
		if pollTimer then
			pollTimer:Cancel()
			pollTimer = nil
		end
	end
	local function pollMail()
		if not (MailFrame and MailFrame:IsShown()) then
			stopPoll()
			return
		end
		local currentNeedMap = {}
		for itemID, totalReq in pairs(totalDemand) do
			local playerHas = C_Item.GetItemCount(itemID, true, false, true, true)
			local need = math.max(0, totalReq - playerHas)
			if need > 0 then
				currentNeedMap[itemID] = need
			end
		end
		if not next(currentNeedMap) then
			stopPoll()
			return
		end
		local numMails = GetInboxNumItems()
		if numMails and numMails > 0 then
			local taken = false
			for msgIdx = 1, numMails do
				for attachIdx = 1, ATTACHMENTS_MAX_RECEIVE do
					local _, itemID, _, count = GetInboxItem(msgIdx, attachIdx)
					if itemID and currentNeedMap[itemID] and currentNeedMap[itemID] > 0 then
						if not printed then
							SilentPrint(L'Msg_CollectingMaterials')
							printed = true
						end
						if not InCombatLockdown() then
							TakeInboxItem(msgIdx, attachIdx)
							taken = true
							break
						end
					end
				end
				if taken then break end
			end
			if taken then
				pollTimer = C_Timer.NewTimer(INTERVAL, pollMail)
				return
			end
		end
		pollTimer = C_Timer.NewTimer(INTERVAL, pollMail)
	end
	C_Timer.After(0.5, function()
		pollMail()
	end)
end)