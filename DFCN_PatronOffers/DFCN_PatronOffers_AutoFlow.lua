local ADDON_NAME, T = ...
local S = T.shared
local state = T.state
local ApplyFinishingItemToCurrentOrder, CalculateItemValue, EnsureDatabaseDefaults, EquipBestProficiencyTool = S.ApplyFinishingItemToCurrentOrder, S.CalculateItemValue, S.EnsureDatabaseDefaults, S.EquipBestProficiencyTool
local GetLowestCostReagentInfo, GetReagentCount, IsOrderMissingReagents, L = S.GetLowestCostReagentInfo, S.GetReagentCount, S.IsOrderMissingReagents, S.L
local OpenOrderWithValidation, SafeViewOrder, SilentPrint, SummaryFrame = S.OpenOrderWithValidation, S.SafeViewOrder, S.SilentPrint, S.SummaryFrame
local checkedOrders, isOrderChecked, ui, updateSummaryVisibility = S.checkedOrders, S.isOrderChecked, S.ui, S.updateSummaryVisibility
local userCheckedOverride = S.userCheckedOverride
local function ApplyOrderConcentrationForAuto(currentOrder, schematicForm, transaction, createButton)
	if InCombatLockdown() then return end
	if not currentOrder then return end
	local orderType = currentOrder.orderType
	if type(orderType) ~= "number" then return end
	if issecretvalue(orderType) or orderType ~= 3 then return end
	if not createButton or not createButton:IsShown() then return end
	local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
	local professionID = professionInfo and professionInfo.professionID or 0
	if type(professionID) ~= "number" or issecretvalue(professionID) then professionID = 0 end
	if professionID == 0 or not S.IsOrderAutoConcentrationEnabled(professionID) then return end
	local minQuality = currentOrder.minQuality
	if type(minQuality) ~= "number" then return end
	if issecretvalue(minQuality) then return end
	if minQuality <= 1 then return end
	if not transaction or not transaction.SetApplyConcentration or not transaction.IsApplyingConcentration then return end
	if transaction:IsApplyingConcentration() then return end
	local details = schematicForm and schematicForm.Details
	local choices = details and details.CraftingChoicesContainer
	local concContainer = choices and choices.ConcentrateContainer
	local btn = concContainer and concContainer.ConcentrateToggleButton
	if not btn then
		local container = schematicForm and schematicForm.Concentrate
		btn = container and container.ConcentrateToggleButton
	end
	if not btn then return end
	if btn.transaction and btn.transaction ~= transaction then return end
	if not btn:IsEnabled() then return end
	if btn.AtMaxQuality and btn:AtMaxQuality() then return end
	if btn.HasEnoughConcentration and not btn:HasEnoughConcentration() then return end
	local quality = btn.quality
	if type(quality) ~= "number" then return end
	if issecretvalue(quality) then return end
	if math.floor(quality) >= minQuality then return end
	if not btn:GetChecked() then btn:SetChecked(true) end
	if not transaction:IsApplyingConcentration() then transaction:SetApplyConcentration(true) end
end
local lastOrderSubmitTime = 0
local lastCastFinishTime = 0
local dfpoErrorTimer = nil
local baseSyncOrderList = S.refreshOrderList
S.refreshOrderList = function(cause)
	baseSyncOrderList(cause)
	updateSummaryVisibility()
end
local function SkipWorkOrderConfirmation(customData, insertedFrame)
	if customData and customData.text == CRAFTING_ORDERS_OWN_REAGENTS_CONFIRMATION then
		local orderView = ProfessionsFrame.OrdersPage.OrderView
		if orderView and orderView.order then
			local orderType = orderView.order.orderType
			if orderType == 3 then
				if customData.callback then
					customData.callback()
				end
				StaticPopup_Hide("GENERIC_CONFIRMATION")
			end
		end
	end
end
hooksecurefunc("StaticPopup_ShowCustomGenericConfirmation", SkipWorkOrderConfirmation)
if not DFCN_PatronOffersAutoCompleteFrame then
	DFCN_PatronOffersAutoCompleteFrame = CreateFrame("Frame")
	DFCN_PatronOffersAutoCompleteFrame.checkTimer = nil
	DFCN_PatronOffersAutoCompleteFrame:RegisterEvent("TRADE_SKILL_CRAFT_BEGIN")
	DFCN_PatronOffersAutoCompleteFrame:RegisterEvent("TRADE_SKILL_CLOSE")
	DFCN_PatronOffersAutoCompleteFrame:SetScript("OnEvent", function(self, event, ...)
		if event == "TRADE_SKILL_CRAFT_BEGIN" then
			self:StartOrderCompletionCheck()
		elseif event == "TRADE_SKILL_CLOSE" then
			self:StopCheckTimer()
		end
	end)
	function DFCN_PatronOffersAutoCompleteFrame:StartOrderCompletionCheck()
		self:StopCheckTimer()
		self.checkPhase = 1
		self.checkTimer = C_Timer.NewTicker(0, function()
			self:CheckOrderState()
		end)
	end
	function DFCN_PatronOffersAutoCompleteFrame:CheckOrderState()
		if not ProfessionsFrame or not ProfessionsFrame:IsShown() then
			self:StopCheckTimer()
			return
		end
		if self.checkPhase == 1 then
			local inOrderView = ProfessionsFrame.OrdersPage and
				ProfessionsFrame.OrdersPage:IsShown() and
				ProfessionsFrame.OrdersPage.OrderView and
				ProfessionsFrame.OrdersPage.OrderView:IsShown()
			if inOrderView then
				self.checkPhase = 2
			end
		end
		if self.checkPhase == 2 then
			local orderView = ProfessionsFrame.OrdersPage.OrderView
			local completeButton = orderView and orderView.CompleteOrderButton
			if completeButton and completeButton:IsShown() and completeButton:IsEnabled() then
				local order = orderView.order
				local shouldComplete = false
				if DFCN_PatronOffersDB.autoCompleteAllOrders then
					shouldComplete = true
				else
					shouldComplete = (order.orderType == 3)
				end
				if shouldComplete then
					local completeID = C_CraftingOrders.GetClaimedOrder()
					completeID = completeID and completeID.orderID
					if completeID then checkedOrders[completeID] = false; userCheckedOverride[completeID] = false end
					completeButton:Click()
					lastOrderSubmitTime = GetTime()
					lastCastFinishTime = 0
					self:StopCheckTimer()
					if order and ui.orderList then
						for i = #ui.orderList, 1, -1 do
							if ui.orderList[i].orderID == order.orderID then
								table.remove(ui.orderList, i)
								break
							end
						end
						checkedOrders[order.orderID] = false
						userCheckedOverride[order.orderID] = false
						T.UpdateSummaryWindow()
					end
				end
			end
		end
	end
	function DFCN_PatronOffersAutoCompleteFrame:StopCheckTimer()
		if self.checkTimer then
			self.checkTimer:Cancel()
			self.checkTimer = nil
		end
		self.checkPhase = nil
	end
end
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == "DFCN_PatronOffers" then
		EnsureDatabaseDefaults()
		if T.InstallRecipeSchematicHook then T.InstallRecipeSchematicHook() end
		if T.InstallRecipeQualityHooks then T.InstallRecipeQualityHooks() end
		self:UnregisterEvent("ADDON_LOADED")
	elseif event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		C_Timer.After(5, function()
			S.refreshOrderList("initial")
			state.lastKnownOrderCount = ui.orderList and #ui.orderList or 0
			if ui.updateFilterAndResync then
				ui.updateFilterAndResync()
			end
			updateSummaryVisibility()
		end)
	end
end)
local lastDfpoExecuteTime = 0
local castingWarningSent = false
local lastPrintMsg = ""
local lastPrintTime = 0
local lastCastingEndTime = 0
local function PrintOnce(msg)
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.silentMode then return end
	local now = GetTime()
	if msg == lastPrintMsg and now - lastPrintTime < 3 then
		return
	end
	lastPrintMsg = msg
	lastPrintTime = now
	SilentPrint(msg)
end
local spellCastFrame = CreateFrame("Frame")
spellCastFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
spellCastFrame:SetScript("OnEvent", function(self, event, unit)
	if unit ~= "player" then return end
	if ProfessionsFrame and ProfessionsFrame:IsShown() and
		ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage:IsShown() and
		ProfessionsFrame.OrdersPage.OrderView and ProfessionsFrame.OrdersPage.OrderView:IsShown() then
		lastCastFinishTime = GetTime()
	end
end)
local ahAutoState = {}
local ahAutoLastSearchEndAt = 0
local ahAutoLastPurchaseAt = 0
local ahAutoGen = 0
local ahAutoNextTicker = nil
local ahAutoSkipped = {}
local ahAutoSkipResults = nil
local ahFocusHookInstalled = false
local ahFocusListenerRegistered = false
local function HasDfpoShoppingList()
	if type(AUCTIONATOR_L_TEMPORARY_LOWER_CASE) ~= "string" then return false end
	local lm = Auctionator and Auctionator.Shopping and Auctionator.Shopping.ListManager
	if not (lm and lm.GetIndexForName) then return false end
	local listName = "DFCN_PatronOffers (" .. AUCTIONATOR_L_TEMPORARY_LOWER_CASE .. ")"
	if lm:GetIndexForName(listName) == nil then return false end
	local lc = AuctionatorShoppingFrame and AuctionatorShoppingFrame.ListsContainer
	if lc and lc.GetExpandedList then
		local expanded = lc:GetExpandedList()
		if not (expanded and expanded.GetName and expanded:GetName() == listName) then return false end
	end
	return true
end
local function IsAuctionShoppingStable()
	if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then return false end
	local shop = AuctionatorShoppingFrame
	if not (shop and shop:IsShown()) then return false end
	if shop.searchRunning then return false end
	local dp = shop.DataProvider
	if not (dp and dp.searchCompleted and dp.announcedCompletion) then return false end
	local count = 0
	if dp.GetCount then count = dp:GetCount() end
	if type(count) ~= "number" or count <= 0 then return false end
	if ahAutoLastSearchEndAt > 0 and GetTime() - ahAutoLastSearchEndAt < 1.0 then return false end
	if ahAutoLastPurchaseAt > 0 and GetTime() - ahAutoLastPurchaseAt < 1.0 then return false end
	return true
end
local function ClearAhAutoState()
	ahAutoState.itemID = nil
	ahAutoState.quantity = nil
	ahAutoState.phase = nil
	ahAutoState.manual = false
	ahAutoState.previewUnitPrice = nil
end
local function StopAutoNextTicker()
	if ahAutoNextTicker then
		ahAutoNextTicker:Cancel()
		ahAutoNextTicker = nil
	end
end
local function ShouldClearAuctionatorSearchFocus()
	if not (SummaryFrame and SummaryFrame:IsShown()) then return false end
	local needs = SummaryFrame.currentMaterialNeeds
	if not (needs and next(needs) ~= nil) then return false end
	return true
end
local function ClearAuctionatorSearchFocus()
	if InCombatLockdown() then return end
	local shop = AuctionatorShoppingFrame
	local searchOpts = shop and shop.SearchOptions
	local searchBox = searchOpts and searchOpts.SearchString
	if searchBox and searchBox.HasFocus and searchBox.ClearFocus and searchBox:HasFocus() then
		searchBox:ClearFocus()
	end
end
local function CancelAutoOpenedRowForSearchStart()
	if ahAutoState.phase ~= "await_results" then return end
	local buyFrame = AuctionatorBuyCommodityFrame
	if buyFrame and buyFrame:IsShown() then
		local wideDialog = buyFrame.WidePriceRangeWarningDialog
		local qtyDialog = buyFrame.QuantityCheckConfirmationDialog
		local finalDialog = buyFrame.FinalConfirmationDialog
		if buyFrame.waitingForPurchase or (wideDialog and wideDialog:IsShown()) or (qtyDialog and qtyDialog:IsShown()) or (finalDialog and finalDialog:IsShown()) then return end
		buyFrame:Hide()
	end
	ClearAhAutoState()
end
local function EnsureAuctionatorSearchFocusGuard()
	if not ahFocusHookInstalled then
		local shop = AuctionatorShoppingFrame
		if shop and shop.HookScript then
			local ok = pcall(shop.HookScript, shop, "OnShow", function()
				if ShouldClearAuctionatorSearchFocus() then
					ClearAuctionatorSearchFocus()
				end
			end)
			if ok then ahFocusHookInstalled = true end
		end
	end
	if not ahFocusListenerRegistered then
		local bus = Auctionator and Auctionator.EventBus
		local events = Auctionator and Auctionator.Shopping and Auctionator.Shopping.Tab and Auctionator.Shopping.Tab.Events
		if bus and bus.Register and events and events.SearchStart then
			local listener = {}
			function listener:ReceiveEvent(eventName)
				if eventName == events.SearchEnd then
					ahAutoLastSearchEndAt = GetTime()
				elseif eventName == events.SearchStart then
					ahAutoLastSearchEndAt = 0
					if ShouldClearAuctionatorSearchFocus() then
						ClearAuctionatorSearchFocus()
					end
					CancelAutoOpenedRowForSearchStart()
				end
			end
			local evList = { events.SearchStart }
			if events.SearchEnd then table.insert(evList, events.SearchEnd) end
			local ok = pcall(bus.Register, bus, listener, evList)
			if ok then ahFocusListenerRegistered = true end
		end
	end
end
local function TryInstallAuctionatorFocusGuard(attempt)
	if InCombatLockdown() then return end
	if not (Auctionator or AuctionatorShoppingFrame) then return end
	EnsureAuctionatorSearchFocusGuard()
	if ahFocusHookInstalled or attempt >= 10 then return end
	C_Timer.After(0.2, function()
		TryInstallAuctionatorFocusGuard(attempt + 1)
	end)
end
local function FindNextShoppingRow(needs)
	local shop = AuctionatorShoppingFrame
	local dp = shop and shop.DataProvider
	if not (dp and dp.GetCount and dp.GetEntryAt) then return nil end
	if ahAutoSkipResults ~= dp.results then
		ahAutoSkipResults = dp.results
		ahAutoSkipped = {}
	end
	local count = dp:GetCount()
	if type(count) ~= "number" or count <= 0 then return nil end
	for i = 1, count do
		local entry = dp:GetEntryAt(i)
		if entry and entry.itemKey then
			local itemID = entry.itemKey.itemID
			if type(itemID) == "number" and not issecretvalue(itemID) and itemID > 0 and not ahAutoSkipped[itemID] then
				local minPrice = entry.minPrice
				local totalQuantity = entry.totalQuantity
				if type(minPrice) == "number" and not issecretvalue(minPrice) and minPrice > 0 and type(totalQuantity) == "number" and not issecretvalue(totalQuantity) and totalQuantity > 0 then
					local needData = needs[itemID]
					local needCount = needData and needData.count
					if type(needCount) == "number" and not issecretvalue(needCount) and needCount > 0 then
						local itemKeyInfo = nil
						if C_AuctionHouse and C_AuctionHouse.GetItemKeyInfo then
							local infoOK, info = pcall(C_AuctionHouse.GetItemKeyInfo, entry.itemKey)
							if infoOK then itemKeyInfo = info end
						end
						if itemKeyInfo and not issecrettable(itemKeyInfo) and itemKeyInfo.isCommodity then
							return entry, itemID, needCount, itemKeyInfo
						end
					end
				end
			end
		end
	end
	return nil
end
local function OpenShoppingBuyRow(entry, itemID, quantity, itemKeyInfo)
	local buyFrame = AuctionatorBuyCommodityFrame
	if not (buyFrame and buyFrame.IsShown) then return false end
	if not (Auctionator and Auctionator.Buying and Auctionator.Buying.Events and Auctionator.Shopping and Auctionator.Shopping.Tab and Auctionator.Shopping.Tab.Events) then return false end
	local bus = Auctionator.EventBus
	if not (bus and bus.RegisterSource and bus.UnregisterSource and bus.Fire) then return false end
	local rowData = {}
	for k, v in pairs(entry) do
		rowData[k] = v
	end
	rowData.purchaseQuantity = quantity
	local src = {}
	bus:RegisterSource(src, "DFCN_PatronOffers")
	local ok = pcall(bus.Fire, bus, src, Auctionator.Buying.Events.ShowCommodityBuy, rowData, itemKeyInfo)
	if ok then
		pcall(bus.Fire, bus, src, Auctionator.Shopping.Tab.Events.BuyScreenShown)
	end
	bus:UnregisterSource(src)
	if not ok or not buyFrame:IsShown() then return false end
	ahAutoState.itemID = itemID
	ahAutoState.quantity = quantity
	ahAutoState.phase = "await_results"
	ahAutoState.manual = false
	ahAutoState.previewUnitPrice = nil
	return true
end
local function StartAutoNextShoppingRow(gen)
	if gen ~= ahAutoGen then return end
	StopAutoNextTicker()
	local ticks = 0
	local ticker
	ticker = C_Timer.NewTicker(0.25, function()
		if gen ~= ahAutoGen then
			ticker:Cancel()
			return
		end
		if InCombatLockdown() then
			ticker:Cancel()
			ahAutoNextTicker = nil
			return
		end
		ticks = ticks + 1
		if ticks > 80 then
			ticker:Cancel()
			ahAutoNextTicker = nil
			return
		end
		if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
			ticker:Cancel()
			ahAutoNextTicker = nil
			return
		end
		if not (SummaryFrame and SummaryFrame:IsShown()) then
			ticker:Cancel()
			ahAutoNextTicker = nil
			return
		end
		local buyFrame = AuctionatorBuyCommodityFrame
		if buyFrame and buyFrame:IsShown() then
			ticker:Cancel()
			ahAutoNextTicker = nil
			return
		end
		local needs = SummaryFrame.currentMaterialNeeds
		if not needs or next(needs) == nil then
			ticker:Cancel()
			ahAutoNextTicker = nil
			PrintOnce(L"Msg_NoMaterialsToBuy")
			return
		end
		if not HasDfpoShoppingList() then return end
		if not IsAuctionShoppingStable() then return end
		local entry, itemID, needCount, itemKeyInfo = FindNextShoppingRow(needs)
		ticker:Cancel()
		ahAutoNextTicker = nil
		if not entry then
			PrintOnce(L"Msg_AutoBuyNoRow")
			return
		end
		if not OpenShoppingBuyRow(entry, itemID, needCount, itemKeyInfo) then
			PrintOnce(L"Msg_AutoBuyFailed")
		end
	end)
	ahAutoNextTicker = ticker
end
local function TryAutoConfirmQuote(updatedUnitPrice, updatedTotalPrice)
	if ahAutoState.phase ~= "quote_received" then return end
	if InCombatLockdown() then
		ahAutoState.phase = "manual"
		return
	end
	if ahAutoState.manual then
		ahAutoState.phase = "manual"
		return
	end
	local buyFrame = AuctionatorBuyCommodityFrame
	if not (buyFrame and buyFrame:IsShown()) then
		ClearAhAutoState()
		return
	end
	if buyFrame.expectedItemID ~= ahAutoState.itemID then
		ClearAhAutoState()
		return
	end
	local wideDialog = buyFrame.WidePriceRangeWarningDialog
	local qtyDialog = buyFrame.QuantityCheckConfirmationDialog
	local finalDialog = buyFrame.FinalConfirmationDialog
	if (wideDialog and wideDialog:IsShown()) or (qtyDialog and qtyDialog:IsShown()) then
		ahAutoState.phase = "manual"
		PrintOnce(L"Msg_AutoBuyManual")
		return
	end
	if not (finalDialog and finalDialog:IsShown()) then
		if buyFrame.waitingForPurchase then return end
		ClearAhAutoState()
		return
	end
	if type(updatedUnitPrice) ~= "number" or type(updatedTotalPrice) ~= "number" or issecretvalue(updatedUnitPrice) or issecretvalue(updatedTotalPrice) then
		ahAutoState.phase = "manual"
		PrintOnce(L"Msg_AutoBuyManual")
		return
	end
	local previewUnit = ahAutoState.previewUnitPrice
	if type(previewUnit) ~= "number" or issecretvalue(previewUnit) or updatedUnitPrice > previewUnit then
		ahAutoState.phase = "manual"
		PrintOnce(L"Msg_AutoBuyManual")
		return
	end
	ahAutoState.phase = "confirming"
	if finalDialog.ConfirmPurchase then
		local ok = pcall(finalDialog.ConfirmPurchase, finalDialog)
		if not ok then
			ahAutoState.phase = "manual"
			PrintOnce(L"Msg_AutoBuyManual")
		end
	elseif finalDialog.AcceptButton then
		local ok = pcall(finalDialog.AcceptButton.Click, finalDialog.AcceptButton)
		if not ok then
			ahAutoState.phase = "manual"
			PrintOnce(L"Msg_AutoBuyManual")
		end
	else
		ahAutoState.phase = "manual"
	end
end
local function OnAutoBuySucceeded()
	if not (ahAutoState.itemID and ahAutoState.phase) then return end
	local buyFrame = AuctionatorBuyCommodityFrame
	if buyFrame and buyFrame.expectedItemID and buyFrame.expectedItemID ~= ahAutoState.itemID then
		ClearAhAutoState()
		return
	end
	local boughtItemID = ahAutoState.itemID
	ClearAhAutoState()
	StopAutoNextTicker()
	ahAutoGen = ahAutoGen + 1
	local gen = ahAutoGen
	C_Timer.After(0, function()
		if gen ~= ahAutoGen then return end
		if InCombatLockdown() then return end
		local frame = AuctionatorBuyCommodityFrame
		if frame and frame:IsShown() and frame.expectedItemID == boughtItemID then
			frame:Hide()
		end
		if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then return end
		StartAutoNextShoppingRow(gen)
	end)
end
local function HandleAhAuto()
	if InCombatLockdown() then return end
	EnsureAuctionatorSearchFocusGuard()
	if ShouldClearAuctionatorSearchFocus() then
		ClearAuctionatorSearchFocus()
	end
	if not (SummaryFrame and SummaryFrame:IsShown()) then return end
	local shop = AuctionatorShoppingFrame
	if not (shop and shop:IsShown()) then return end
	local needs = SummaryFrame.currentMaterialNeeds
	if not needs or next(needs) == nil then
		PrintOnce(L"Msg_NoMaterialsToBuy")
		return
	end
	if not HasDfpoShoppingList() then return end
	local buyFrame = AuctionatorBuyCommodityFrame
	if not buyFrame then return end
	if buyFrame:IsShown() then
		local itemID = buyFrame.expectedItemID
		if type(itemID) ~= "number" or issecretvalue(itemID) then return end
		local needData = needs[itemID]
		local needCount = needData and needData.count
		if type(needCount) ~= "number" or issecretvalue(needCount) or needCount <= 0 then
			ClearAhAutoState()
			buyFrame:Hide()
			return
		end
		local wideDialog = buyFrame.WidePriceRangeWarningDialog
		local qtyDialog = buyFrame.QuantityCheckConfirmationDialog
		local finalDialog = buyFrame.FinalConfirmationDialog
		if finalDialog and finalDialog:IsShown() then
			if ahAutoState.itemID == itemID and ahAutoState.phase == "confirming" and finalDialog.AcceptButton then
				finalDialog.AcceptButton:Click()
			end
			return
		end
		if (wideDialog and wideDialog:IsShown()) or (qtyDialog and qtyDialog:IsShown()) then return end
		if ahAutoState.itemID == itemID then
			local phase = ahAutoState.phase
			if phase == "awaiting_quote" or phase == "quote_received" or phase == "confirming" or phase == "manual" then return end
		end
		if buyFrame.waitingForPurchase then return end
		local results = buyFrame.results
		if not results then return end
		if #results == 0 then
			local dp = shop.DataProvider
			if dp and ahAutoSkipResults ~= dp.results then
				ahAutoSkipResults = dp.results
				ahAutoSkipped = {}
			end
			ahAutoSkipped[itemID] = true
			ClearAhAutoState()
			buyFrame:Hide()
			PrintOnce(L"Msg_AutoBuyFailed")
			return
		end
		local details = buyFrame.DetailsContainer
		local buyButton = details and details.BuyButton
		if not (buyButton and buyButton:IsShown() and buyButton:IsEnabled()) then return end
		local qtyBox = details.Quantity
		if qtyBox and qtyBox.SetNumber and buyFrame.selectedQuantity ~= needCount then
			qtyBox:SetNumber(needCount)
		end
		local selected = buyFrame.selectedQuantity
		if type(selected) ~= "number" or selected <= 0 or issecretvalue(selected) then return end
		local previewUnit = nil
		if buyFrame.GetPrices then
			local priceOK, unitPrice = pcall(buyFrame.GetPrices, buyFrame)
			if priceOK then previewUnit = unitPrice end
		end
		ahAutoState.itemID = itemID
		ahAutoState.quantity = selected
		ahAutoState.phase = "awaiting_quote"
		ahAutoState.manual = false
		ahAutoState.previewUnitPrice = previewUnit
		local clickOK = pcall(buyButton.Click, buyButton)
		if not clickOK then
			ClearAhAutoState()
			PrintOnce(L"Msg_AutoBuyFailed")
			return
		end
		if wideDialog and wideDialog:IsShown() then
			ahAutoState.manual = true
			PrintOnce(L"Msg_AutoBuyManual")
		else
			C_Timer.After(3, function()
				if ahAutoState.itemID == itemID and ahAutoState.phase == "awaiting_quote" then
					ClearAhAutoState()
					PrintOnce(L"Msg_AutoBuyFailed")
				end
			end)
		end
		return
	end
	ClearAhAutoState()
	if not IsAuctionShoppingStable() then return end
	local entry, itemID, needCount, itemKeyInfo = FindNextShoppingRow(needs)
	if not entry then
		PrintOnce(L"Msg_AutoBuyNoRow")
		return
	end
	StopAutoNextTicker()
	ahAutoGen = ahAutoGen + 1
	if not OpenShoppingBuyRow(entry, itemID, needCount, itemKeyInfo) then
		PrintOnce(L"Msg_AutoBuyFailed")
	end
end
local ahAutoEventFrame = CreateFrame("Frame")
ahAutoEventFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
ahAutoEventFrame:RegisterEvent("AUCTION_HOUSE_CLOSED")
ahAutoEventFrame:RegisterEvent("COMMODITY_PRICE_UPDATED")
ahAutoEventFrame:RegisterEvent("COMMODITY_PURCHASE_SUCCEEDED")
ahAutoEventFrame:RegisterEvent("COMMODITY_PURCHASE_FAILED")
ahAutoEventFrame:RegisterEvent("COMMODITY_PRICE_UNAVAILABLE")
ahAutoEventFrame:SetScript("OnEvent", function(self, event, arg1, arg2)
	if event == "AUCTION_HOUSE_SHOW" then
		StopAutoNextTicker()
		ahAutoGen = ahAutoGen + 1
		ClearAhAutoState()
		ahAutoLastSearchEndAt = 0
		ahAutoLastPurchaseAt = 0
		C_Timer.After(0, function()
			TryInstallAuctionatorFocusGuard(0)
		end)
	elseif event == "AUCTION_HOUSE_CLOSED" then
		StopAutoNextTicker()
		ahAutoGen = ahAutoGen + 1
		ClearAhAutoState()
		ahAutoLastSearchEndAt = 0
		ahAutoLastPurchaseAt = 0
		ahAutoSkipped = {}
		ahAutoSkipResults = nil
	elseif event == "COMMODITY_PRICE_UPDATED" then
		if ahAutoState.itemID and ahAutoState.phase == "awaiting_quote" then
			ahAutoState.phase = "quote_received"
			local itemID = ahAutoState.itemID
			local unitPrice, totalPrice = arg1, arg2
			C_Timer.After(0, function()
				if ahAutoState.itemID ~= itemID or ahAutoState.phase ~= "quote_received" then return end
				TryAutoConfirmQuote(unitPrice, totalPrice)
			end)
		end
	elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
		if ahAutoState.itemID and ahAutoState.phase then
			ahAutoLastPurchaseAt = GetTime()
		end
		OnAutoBuySucceeded()
	elseif event == "COMMODITY_PURCHASE_FAILED" or event == "COMMODITY_PRICE_UNAVAILABLE" then
		if ahAutoState.itemID and ahAutoState.phase then
			ClearAhAutoState()
			PrintOnce(L"Msg_AutoBuyFailed")
		end
	end
end)
SLASH_DFPO1 = "/dfpo"
function SlashCmdList.DFPO(msg)
	local function DelayedErrorPrint(message)
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.silentMode then return end
		if dfpoErrorTimer then
			dfpoErrorTimer:Cancel()
		end
		dfpoErrorTimer = C_Timer.NewTimer(0.5, function()
			dfpoErrorTimer = nil
			local stillCasting = UnitCastingInfo("player") or UnitChannelInfo("player")
			if not stillCasting then
				PrintOnce(message)
			end
		end)
	end
	local cmd = msg and msg:trim():lower() or ""
	if cmd ~= "auto" then
		print(L"Msg_Usage")
		return
	end
	local now = GetTime()
	if now - lastOrderSubmitTime < 1.5 and not state.dfpoCanProceed then return end
	if state.dfpoCanProceed then lastOrderSubmitTime = 0 end
	state.dfpoCanProceed = false
	if (now - lastOrderSubmitTime < 1.5 or now - lastCastFinishTime < 1.5) then
		local orderView = ProfessionsFrame and ProfessionsFrame:IsShown() and
				ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage:IsShown() and
				ProfessionsFrame.OrdersPage.OrderView
		if orderView and orderView:IsShown() then return end
	end
	if now - lastDfpoExecuteTime < 0.3 then return end
	if now - lastCastingEndTime < 0.3 then return end
	lastDfpoExecuteTime = now
	local isCasting = UnitCastingInfo("player") or UnitChannelInfo("player")
	if isCasting then
		if not castingWarningSent then
			castingWarningSent = true
		end
		return
	else
		if castingWarningSent then
			if lastCastingEndTime <= now then
				lastCastingEndTime = now
			end
			castingWarningSent = false
		end
	end
	local ahFrame = AuctionHouseFrame
	if ahFrame and ahFrame:IsShown() then
		HandleAhAuto()
		return
	end
	local claimedOrder = C_CraftingOrders.GetClaimedOrder()
	if claimedOrder then
		local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
		local orderView = ordersPage and ordersPage.OrderView
		local inDetail = orderView and orderView:IsShown()
		local currentOrder = inDetail and (orderView.order or claimedOrder)
		if not inDetail or (currentOrder and currentOrder.orderID ~= claimedOrder.orderID) then
			SafeViewOrder(claimedOrder)
			lastOrderSubmitTime = 0
			lastCastFinishTime = 0
			PrintOnce(L"Msg_OpeningOrder")
			return
		end
	end
	if SummaryFrame and SummaryFrame:IsShown() and SummaryFrame.rows and #SummaryFrame.rows > 0 then
		local orderToOpen = nil
		for _, row in ipairs(SummaryFrame.rows) do
			if row and row.orderInfo and row.orderInfo.orderType == 3 then
				local orderID = row.orderInfo.orderID
				local isSelected = isOrderChecked(orderID)
				if isSelected and not IsOrderMissingReagents(row.orderInfo) then
					orderToOpen = row.orderInfo
					break
				end
			end
		end
		if orderToOpen then
			SummaryFrame:Hide()
			OpenOrderWithValidation(orderToOpen)
			lastOrderSubmitTime = 0
			lastCastFinishTime = 0
		else
			DelayedErrorPrint(L'Msg_NoReadyOrders')
		end
		return
	end
	local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
	local orderView = ordersPage and ordersPage.OrderView
	local inDetail = ProfessionsFrame and ProfessionsFrame:IsShown() and ordersPage and ordersPage:IsShown() and orderView and orderView:IsShown()
	if inDetail then
		local info = C_TradeSkillUI.GetBaseProfessionInfo()
		if info and info.profession and not C_TradeSkillUI.IsNearProfessionSpellFocus(info.profession) then
			PrintOnce(L'Msg_FarFromStationAuto')
			return
		end
		local startButton = orderView.OrderInfo.StartOrderButton
		local createButton = orderView.CreateButton
		local currentOrder = C_CraftingOrders.GetClaimedOrder()
		if not currentOrder then
			currentOrder = orderView.order
		end
		if currentOrder and not currentOrder.recipeSchematic and currentOrder.spellID then
			local schematic = C_TradeSkillUI.GetRecipeSchematic(currentOrder.spellID, currentOrder.isRecraft)
			if schematic then
				currentOrder.recipeSchematic = schematic
				if currentOrder.reagents then
					for _, reagentInfo in ipairs(currentOrder.reagents) do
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
		end
			if currentOrder and IsOrderMissingReagents(currentOrder) then
			PrintOnce(L'Msg_MissingMatsCantCraft')
			return
		end
		local orderDisplay = L"Order"
		if currentOrder then
			if currentOrder.requestName and currentOrder.requestName ~= "" then
				orderDisplay = currentOrder.requestName
			else
				local link = nil
				if currentOrder.spellID and currentOrder.skillLineAbilityID and currentOrder.minQuality then
					local recipeInfo = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(currentOrder.skillLineAbilityID)
					if recipeInfo and recipeInfo.qualityIDs then
						local qualityID = recipeInfo.qualityIDs[currentOrder.minQuality]
						if qualityID then
							local outputData = C_TradeSkillUI.GetRecipeOutputItemData(
								currentOrder.spellID,
								nil,
								nil,
								qualityID,
								nil
							)
							if outputData and outputData.hyperlink then
								link = outputData.hyperlink
							end
						end
					end
				end
				if not link and currentOrder.itemID then
					_, link = C_Item.GetItemInfo(currentOrder.itemID)
				end
				if link then
					orderDisplay = link
				elseif currentOrder.plainName and currentOrder.plainName ~= "" then
					orderDisplay = currentOrder.plainName
				end
			end
		end
		if startButton and startButton:IsShown() and startButton:IsEnabled() then
			if EquipBestProficiencyTool() == false then
				return
			end
			startButton:Click()
			lastCastFinishTime = 0
			if DFCN_PatronOffersAutoCompleteFrame then
				DFCN_PatronOffersAutoCompleteFrame:StopCheckTimer()
			end
			PrintOnce(L'Msg_TakingOrder' .. orderDisplay)
			return
		end
		if DFCN_PatronOffersAutoCompleteFrame and DFCN_PatronOffersAutoCompleteFrame.checkTimer then
			if UnitCastingInfo("player") or UnitChannelInfo("player") then
				return
			end
			DFCN_PatronOffersAutoCompleteFrame:StopCheckTimer()
		end
		if currentOrder and IsOrderMissingReagents(currentOrder) then
			PrintOnce(L'Msg_MissingMatsCantCraft')
			return
		end
		local schematicForm = orderView.OrderDetails and orderView.OrderDetails.SchematicForm
		if schematicForm and schematicForm.transaction and currentOrder and currentOrder.spellID then
			local transaction = schematicForm.transaction
			local schematic = C_TradeSkillUI.GetRecipeSchematic(currentOrder.spellID, currentOrder.isRecraft)
			if schematic then
				if currentOrder.reagents then
					for _, reagentInfo in ipairs(currentOrder.reagents) do
						local slotIndex = reagentInfo.slotIndex
						for _, slot in ipairs(schematic.reagentSlotSchematics) do
							if slot.slotIndex == slotIndex then
								slot.cover = true
								break
							end
						end
					end
				end
				local anySwitched = false
				local ignorePriceDiff = DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff or false
				local threshold = (DFCN_PatronOffersDB and DFCN_PatronOffersDB.priceDiffThreshold) or 10000
				local _ctb = orderView.OrderDetails.SchematicForm.Details.CraftingChoicesContainer.ConcentrateContainer.ConcentrateToggleButton; local _sc = _ctb and _ctb:GetChecked()
				local mixHandled = {}
				if currentOrder and currentOrder.orderID and ui and ui.orderList then
					local optimalMix = nil
					for _, po in ipairs(ui.orderList) do
						if po.orderID == currentOrder.orderID then
							optimalMix = po.optimalMix
							break
						end
					end
					if optimalMix and optimalMix.slots then
						for slotIndex, mixEntries in pairs(optimalMix.slots) do
							local mixSlot = nil
							for _, s in ipairs(schematic.reagentSlotSchematics) do
								if s.slotIndex == slotIndex then
									mixSlot = s
									break
								end
							end
							if mixSlot and mixSlot.reagentType == Enum.CraftingReagentType.Basic and mixSlot.required and not mixSlot.cover then
								local hasAll = true
								for _, entry in ipairs(mixEntries) do
									if GetReagentCount(entry.itemID, entry.quality) < entry.quantity then
										hasAll = false
										break
									end
								end
								if hasAll then
									local allocations = transaction:GetAllocations(slotIndex)
									if allocations then
										allocations:Clear()
										local allocOK = true
										for _, entry in ipairs(mixEntries) do
											local targetReagent = nil
											for _, reagent in ipairs(mixSlot.reagents) do
												if reagent.itemID == entry.itemID then
													targetReagent = reagent
													break
												end
											end
											if targetReagent then
												allocations:Allocate(targetReagent, entry.quantity)
											else
												allocOK = false
												break
											end
										end
										if allocOK then
											mixHandled[slotIndex] = true
											anySwitched = true
											local slotFrame = nil
											local basicSlots = schematicForm:GetSlotsByReagentType(Enum.CraftingReagentType.Basic)
											if basicSlots then
												for _, s in ipairs(basicSlots) do
													if s:GetSlotIndex() == slotIndex then
														slotFrame = s
														break
													end
												end
											end
											if slotFrame then slotFrame:Update() end
										else
											allocations:Clear()
										end
									end
								end
							elseif mixSlot and mixSlot.reagentType == Enum.CraftingReagentType.Finishing and not mixSlot.cover and mixSlot.reagents then
								local hasAll = true
								for _, entry in ipairs(mixEntries) do
									if GetReagentCount(entry.itemID, entry.quality) < entry.quantity then
										hasAll = false
										break
									end
								end
								if hasAll and #mixEntries > 0 then
									local entry = mixEntries[1]
									local targetReagent = nil
									for _, reagent in ipairs(mixSlot.reagents) do
										if reagent.itemID == entry.itemID then
											targetReagent = reagent
											break
										end
									end
									if targetReagent then
										local allocations = transaction:GetAllocations(slotIndex)
										if allocations then
											allocations:Clear()
											allocations:Allocate(targetReagent, entry.quantity)
											if transaction.SetManuallyAllocated then
												transaction:SetManuallyAllocated(true)
											end
											mixHandled[slotIndex] = true
											anySwitched = true
											local finishingSlots = schematicForm:GetSlotsByReagentType(Enum.CraftingReagentType.Finishing)
											if finishingSlots then
												for _, s in ipairs(finishingSlots) do
													if s:GetSlotIndex() == slotIndex then
														if s.SetReagent then s:SetReagent(targetReagent) end
														if s.Update then s:Update() end
														break
													end
												end
											end
											local finLink = tostring(entry.itemID)
											if entry.itemID then
												local resolvedLink = select(2, C_Item.GetItemInfo("item:" .. entry.itemID)) or select(2, C_Item.GetItemInfo(entry.itemID))
												if resolvedLink then finLink = resolvedLink end
											end
											SilentPrint(string.format(L"Msg_AutoOptimalFinishing", finLink))
										end
									end
								end
							end
						end
					end
				end
				for _, slot in ipairs(schematic.reagentSlotSchematics) do
					if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover and #slot.reagents > 1 and not mixHandled[slot.slotIndex] then
						local reagents = slot.reagents
						if not ignorePriceDiff then
							local cheapestItemID, _, _ = GetLowestCostReagentInfo(reagents)
							if cheapestItemID then
								local targetReagent = nil
								for idx, reagent in ipairs(reagents) do
									if reagent.itemID == cheapestItemID then
										targetReagent = reagent
										break
									end
								end
								if targetReagent then
									local allocations = transaction:GetAllocations(slot.slotIndex)
									if allocations then
										allocations:Clear()
										allocations:Allocate(targetReagent, slot.quantityRequired)
										anySwitched = true
										local slotFrame = nil
										local basicSlots = schematicForm:GetSlotsByReagentType(Enum.CraftingReagentType.Basic)
										if basicSlots then
											for _, s in ipairs(basicSlots) do
												if s:GetSlotIndex() == slot.slotIndex then
													slotFrame = s
													break
												end
											end
										end
										if slotFrame then slotFrame:Update() end
									end
								end
							end
						else
							local candidates = {}
							for idx, reagent in ipairs(reagents) do
								local itemID = reagent.itemID
								if itemID then
									local price = CalculateItemValue(itemID) or 0
									local quality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID) or 1
									local playerHas = GetReagentCount(itemID, quality)
									table.insert(candidates, {
										idx = idx,
										itemID = itemID,
										price = price,
										quality = quality,
										has = playerHas,
									})
								end
							end
							table.sort(candidates, function(a, b) return a.price < b.price end)
							local cheapest = candidates[1]
							local targetReagent = nil
							local needsBetterMats = false
							if ui and ui.orderList then
								for _, po in ipairs(ui.orderList) do
									if po.orderID == currentOrder.orderID then
										needsBetterMats = po._needsBetterMats
										break
									end
								end
							end
							if needsBetterMats then
								local affordableByQuality = {}
								for _, cand in ipairs(candidates) do
									if cand.price - cheapest.price <= threshold then
										table.insert(affordableByQuality, cand)
									end
								end
								table.sort(affordableByQuality, function(a, b) return a.quality > b.quality end)
								for _, cand in ipairs(affordableByQuality) do
									if cand.has >= slot.quantityRequired then
										targetReagent = reagents[cand.idx]
										break
									end
								end
								if not targetReagent and cheapest.has >= slot.quantityRequired then
									targetReagent = reagents[cheapest.idx]
								end
							else
								if cheapest and cheapest.has >= slot.quantityRequired then
									targetReagent = reagents[cheapest.idx]
								end
							end
							if not targetReagent and cheapest then
								for _, cand in ipairs(candidates) do
									if cand.idx ~= cheapest.idx then
										local priceDiff = cand.price - cheapest.price
										if priceDiff <= threshold then
											if cand.has >= slot.quantityRequired then
												targetReagent = reagents[cand.idx]
												break
											end
										end
									end
								end
							end
							if targetReagent then
								local allocations = transaction:GetAllocations(slot.slotIndex)
								if allocations then
									allocations:Clear()
									allocations:Allocate(targetReagent, slot.quantityRequired)
									anySwitched = true
									local slotFrame = nil
									local basicSlots = schematicForm:GetSlotsByReagentType(Enum.CraftingReagentType.Basic)
									if basicSlots then
										for _, s in ipairs(basicSlots) do
											if s:GetSlotIndex() == slot.slotIndex then
												slotFrame = s
												break
											end
										end
									end
									if slotFrame then slotFrame:Update() end
								end
							end
						end
					end
				end
				if anySwitched then
					if schematicForm.TriggerEvent then
						schematicForm:TriggerEvent(ProfessionsRecipeSchematicFormMixin.Event.AllocationsModified)
					end
					if _sc and _ctb and not _ctb:GetChecked() then _ctb:Click() end
					ApplyOrderConcentrationForAuto(currentOrder, schematicForm, transaction, createButton)
					if createButton and createButton:IsShown() and createButton:IsEnabled() then
						if currentOrder then
						ApplyFinishingItemToCurrentOrder()
					end
					lastCastingEndTime = GetTime()
					lastOrderSubmitTime = 0
					createButton:Click()
					PrintOnce(L'Msg_StartingCraft')
				else
						PrintOnce(L'Msg_QualityNotMetCantCraft')
					end
					return
				end
			end
		end
		ApplyOrderConcentrationForAuto(currentOrder, schematicForm, schematicForm and schematicForm.transaction, createButton)
		if createButton and createButton:IsShown() and createButton:IsEnabled() then
			if currentOrder then
			ApplyFinishingItemToCurrentOrder()
		end
		lastCastingEndTime = GetTime()
		lastOrderSubmitTime = 0
		createButton:Click()
		PrintOnce(L'Msg_StartingCraft')
	else
			PrintOnce(L'Msg_NoCraftableOrders')
		end
		return
	end
	local inList = ui.root and ui.root:IsShown()
	if inList then
		local orderList = ui.orderList or {}
		local selectedOrder = nil
		for _, orderInfo in ipairs(orderList) do
			if orderInfo.orderType == 3 then
				local orderID = orderInfo.orderID
				local isSelected = isOrderChecked(orderID)
				if isSelected and not IsOrderMissingReagents(orderInfo) then
					selectedOrder = orderInfo
					break
				end
			end
		end
		if selectedOrder then
			local found = false
			for _, row in ipairs(ui.rows) do
				if row and row.orderInfo == selectedOrder then
					row.root:Click()
					lastOrderSubmitTime = 0
					lastCastFinishTime = 0
					found = true
					break
				end
			end
			if not found then
				ProfessionsFrame.OrdersPage:ViewOrder(selectedOrder)
				lastOrderSubmitTime = 0
				lastCastFinishTime = 0
			end
		else
			local isOrderPageVisible = ProfessionsFrame and ProfessionsFrame:IsShown() and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage:IsShown()
			local isSummaryVisible = SummaryFrame and SummaryFrame:IsShown()
			if isOrderPageVisible or isSummaryVisible then
				DelayedErrorPrint(L'Msg_NoReadyOrdersInList')
			end
		end
		return
	end
	if ProfessionsFrame and ProfessionsFrame:IsShown() and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage:IsShown() then
		local allOrders = C_CraftingOrders.GetCrafterOrders() or {}
		local selectedOrder = nil
		local function IsOrderReadyForNonCustomer(order)
			local spellID = order.spellID
			if not spellID then return false end
			local recipeInfo = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(order.skillLineAbilityID)
			if not recipeInfo or not recipeInfo.learned then return false end
			local recipeID = recipeInfo.recipeID
	local schematic = C_TradeSkillUI.GetRecipeSchematic(spellID, order and order.isRecraft)
			if not schematic then return false end
			local coveredSlots = {}
			if order.reagents then
				for _, reagentInfo in ipairs(order.reagents) do
					coveredSlots[reagentInfo.slotIndex] = true
				end
			end
			for _, slot in ipairs(schematic.reagentSlotSchematics) do
				local slotIdx = slot.slotIndex
				local isProvided = coveredSlots[slotIdx] or false
				if slot.required and slot.reagentType == Enum.CraftingReagentType.Basic then
					if not isProvided then return false end
				end
				if isProvided then
					if slot.slotInfo and slot.slotInfo.mcrSlotID then
						local locked = C_TradeSkillUI.GetReagentSlotStatus(slot.slotInfo.mcrSlotID, recipeID, order.skillLineAbilityID)
						if locked then return false end
					end
				end
			end
			return true
		end
		for _, orderInfo in ipairs(allOrders) do
			local orderType = orderInfo.orderType
			if orderType == 0 or orderType == 1 or orderType == 2 then
				if IsOrderReadyForNonCustomer(orderInfo) then
					selectedOrder = orderInfo
					break
				end
			end
		end
		if selectedOrder then
			ProfessionsFrame.OrdersPage:ViewOrder(selectedOrder)
			lastOrderSubmitTime = 0
			lastCastFinishTime = 0
			else
			DelayedErrorPrint(L'Msg_NoAutoCraftableOrders')
		end
		return
	end
end