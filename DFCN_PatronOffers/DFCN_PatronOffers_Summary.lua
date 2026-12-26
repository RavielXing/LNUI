local ADDON_NAME, T = ...
local S = T.shared
local state = T.state
local PoolTake, CalculateItemValue, CalculateOrderRewardValue, CalculateReagentsTotal = S.PoolTake, S.CalculateItemValue, S.CalculateOrderRewardValue, S.CalculateReagentsTotal
local SKILLUP_RANK_ICONS, DIFFICULTY_COLOR_CODE, GameTooltip, GetItemQualityAtlas = S.SKILLUP_RANK_ICONS, S.DIFFICULTY_COLOR_CODE, S.GameTooltip, S.GetItemQualityAtlas
local GetLowestCostReagentInfo, GetQualityVersionsFromReagents, GetReagentCount, HasAuctionator = S.GetLowestCostReagentInfo, S.GetQualityVersionsFromReagents, S.GetReagentCount, S.HasAuctionator
local IsOrderMissingReagents, L, SLOT_QUALITY_FRAMES, PoolReturn = S.IsOrderMissingReagents, S.L, S.SLOT_QUALITY_FRAMES, S.PoolReturn
local SafeGetMoneyString, SilentPrint, SwitchActionBarIfNeeded, UpdateOrderMultiButtonVisibility = S.SafeGetMoneyString, S.SilentPrint, S.SwitchActionBarIfNeeded, S.UpdateOrderMultiButtonVisibility
local analyzeSchematicMaterials, checkedOrders, refreshSlotIcon, renderOrderList = S.analyzeSchematicMaterials, S.checkedOrders, S.refreshSlotIcon, S.renderOrderList
local isOrderChecked, sortOrderRecords, ui, userCheckedOverride = S.isOrderChecked, S.sortOrderRecords, S.ui, S.userCheckedOverride
local GetBestDisplayReagent = S.GetBestDisplayReagent
local AUTO_OPEN_CHEST_ITEM_IDS, PRICE_AGE_ITEM_ID = S.AUTO_OPEN_CHEST_ITEM_IDS, S.PRICE_AGE_ITEM_ID
local reselectTimer = nil
local pendingPurchases = {}
local lastBagCount = {}
local ITEM_NAME_CLEANUP_STEPS = {
	{"|c%x%x%x%x%x%x%x%x", ""},
	{"|r", ""},
	{"%[", ""},
	{"%]", ""},
	{"|H.-|h", ""},
	{"|h", ""},
	{"|T.-|t", ""},
	{"^%s*(.-)%s*$", "%1"},
}
local function CleanItemName(text)
	for _, step in ipairs(ITEM_NAME_CLEANUP_STEPS) do
		text = text:gsub(step[1], step[2])
	end
	return text
end
local SUMMARY_ORDER_COLUMN_WIDTH = 300
local SUMMARY_COST_COLUMN_WIDTH = 90
local SUMMARY_REWARD_COLUMN_WIDTH = 90
local SUMMARY_TOTAL_WIDTH = SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH + SUMMARY_REWARD_COLUMN_WIDTH + 20
if not DFCN_PatronOffersDB.summaryFramePosition then
	DFCN_PatronOffersDB.summaryFramePosition = {"RIGHT", "UIParent", "RIGHT", -20, 0}
end
local function SafeViewOrder(orderInfo)
	if not orderInfo then return false end
	local info = C_TradeSkillUI.GetBaseProfessionInfo()
	if info and info.profession and not C_TradeSkillUI.IsNearProfessionSpellFocus(info.profession) then
		SilentPrint(L"Msg_FarFromStation")
		return false
	end
	ProfessionsFrame.OrdersPage:ViewOrder(orderInfo)
	return true
end
local function OpenOrderWithValidation(orderInfo)
	if not orderInfo then return end
	local targetOrderID = orderInfo.orderID
	local recipeID = orderInfo.recipeInfo.recipeID
	if not recipeID then return end
	local professionInfo = C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeID)
	if not (professionInfo and professionInfo.parentProfessionID) then return end
	local tradeSkillID = professionInfo.parentProfessionID
	C_TradeSkillUI.OpenTradeSkill(tradeSkillID)
	local info = C_TradeSkillUI.GetBaseProfessionInfo()
	if info and info.profession and not C_TradeSkillUI.IsNearProfessionSpellFocus(info.profession) then
		SilentPrint(L"Msg_FarFromStation")
		return
	end
	C_Timer.After(0.2, function()
		if ProfessionsFrame.OrdersPage then
			ProfessionsFrame.OrdersPage:SetCraftingOrderType(3)
		end
		local checkCount = 0
		local maxChecks = 30
		local function check()
			checkCount = checkCount + 1
			if not ProfessionsFrame or not ProfessionsFrame:IsShown() then return end
			local claimed = C_CraftingOrders.GetClaimedOrder()
			if claimed then
				if claimed.orderID == targetOrderID then
					SafeViewOrder(claimed)
					return
				else
					local itemLink = L"[Unknown Item]"
					if claimed.itemID then
						local displayItemID = claimed.itemID
						if claimed.minQuality and claimed.minQuality > 0 then
							local recipeInfo = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(claimed.skillLineAbilityID, 2)
							if recipeInfo and recipeInfo.qualityItemIDs and recipeInfo.qualityItemIDs[claimed.minQuality] then
								displayItemID = recipeInfo.qualityItemIDs[claimed.minQuality]
							end
						end
						local _, link = C_Item.GetItemInfo(displayItemID)
						itemLink = link or ('|Hitem:' .. displayItemID .. '|h' .. L'[Item]' .. '|h')
					end
					SilentPrint(string.format(L"Msg_ExistingOrder", itemLink))
					SafeViewOrder(claimed)
					return
				end
			end
			local allOrders = C_CraftingOrders.GetCrafterOrders()
			for _, o in ipairs(allOrders) do
				if o.orderID == targetOrderID then
					SafeViewOrder(o)
					return
				end
			end
			if checkCount < maxChecks then
				C_Timer.NewTimer(0.1, check)
			end
		end
		check()
	end)
end
local SummaryFrame = CreateFrame("Frame", "DFCN_PatronOffersSummary", UIParent)
SummaryFrame:SetSize(SUMMARY_TOTAL_WIDTH, 300)
if DFCN_PatronOffersDB.summaryFramePosition then
	SummaryFrame:SetPoint(unpack(DFCN_PatronOffersDB.summaryFramePosition))
else
	SummaryFrame:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0)
end
SummaryFrame:SetFrameStrata("DIALOG")
SummaryFrame:SetClampedToScreen(true)
SummaryFrame:EnableMouse(true)
SummaryFrame:SetMovable(true)
SummaryFrame:RegisterForDrag("LeftButton")
SummaryFrame:SetScript("OnDragStart", function(self)
	if DFCN_PatronOffersDB.summaryFrameLocked then return end
	self:StartMoving()
end)
SummaryFrame:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
	local relativeToName = relativeTo and relativeTo:GetName()
	DFCN_PatronOffersDB.summaryFramePosition = {point, relativeToName, relativePoint, xOfs, yOfs}
	local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
	local left, bottom, width, height = self:GetRect()
	if not left then return end
	local right = left + width
	local top = bottom + height
	local deltaX, deltaY = 0, 0
	if left < 0 then
		deltaX = -left
	elseif right > screenWidth then
		deltaX = screenWidth - right
	end
	if bottom < 0 then
		deltaY = -bottom
	elseif top > screenHeight then
		deltaY = screenHeight - top
	end
	if deltaX ~= 0 or deltaY ~= 0 then
		self:ClearAllPoints()
		self:SetPoint(point, relativeTo or UIParent, relativePoint, xOfs + deltaX, yOfs + deltaY)
		local newPoint, newRelativeTo, newRelativePoint, newX, newY = self:GetPoint()
		local newRelativeToName = newRelativeTo and newRelativeTo:GetName()
		DFCN_PatronOffersDB.summaryFramePosition = {newPoint, newRelativeToName, newRelativePoint, newX, newY}
	end
end)
SummaryFrame:Hide()
local bg = SummaryFrame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0.0, 0.0, 0.0, 0.8)
local titleBar = CreateFrame("Frame", nil, SummaryFrame)
titleBar:SetHeight(26)
titleBar:SetPoint("TOPLEFT", 5, -5)
titleBar:SetPoint("TOPRIGHT", -5, -5)
local titleBarBg = titleBar:CreateTexture(nil, "BACKGROUND")
titleBarBg:SetAllPoints()
titleBarBg:SetColorTexture(0, 0, 0, 0.0)
local leftIcon = titleBar:CreateTexture(nil, "OVERLAY")
leftIcon:SetSize(18, 18)
leftIcon:SetPoint("LEFT", titleBar, "LEFT", 5, 0)
leftIcon:SetTexture("Interface\\MINIMAP\\TRACKING\\Auctioneer")
local leftDataText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
leftDataText:SetPoint("LEFT", leftIcon, "RIGHT", 1, 0)
leftDataText:SetText(L"AH Data: ")
leftDataText:SetFont(GameFontNormal:GetFont(), 14, "OUTLINE")
leftDataText:SetTextColor(1, 1, 1)
SummaryFrame.leftDataText = leftDataText
local centerTitleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
centerTitleText:SetPoint("CENTER")
centerTitleText:SetText(L"Patron Shopping Helper")
centerTitleText:SetFont(GameFontNormal:GetFont(), 16, "OUTLINE")
centerTitleText:SetTextColor(1, 1, 0.8)
SummaryFrame.centerTitleText = centerTitleText
local closeBtn = CreateFrame("Button", nil, titleBar)
closeBtn:SetPoint("RIGHT", -2, 0)
local lockBtn = CreateFrame("Button", nil, titleBar)
lockBtn:SetPoint("RIGHT", closeBtn, "LEFT", 2, 0)
lockBtn:SetSize(24, 24)
lockBtn.text = lockBtn:CreateFontString(nil, "OVERLAY")
lockBtn.text:SetFont(GameFontNormal:GetFont(), 16, "OUTLINE")
lockBtn.text:SetPoint("CENTER")
local blankTex2 = lockBtn:CreateTexture()
blankTex2:SetColorTexture(0, 0, 0, 0)
blankTex2:SetAllPoints()
lockBtn:SetNormalTexture(blankTex2)
lockBtn:SetPushedTexture(blankTex2)
lockBtn:SetHighlightTexture(blankTex2)
lockBtn:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(DFCN_PatronOffersDB.summaryFrameLocked and L"Tip_UnlockWindow" or L"Tip_LockWindow", nil, nil, nil, nil, true)
	GameTooltip:Show()
end)
lockBtn:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)
lockBtn:SetScript("OnClick", function()
	DFCN_PatronOffersDB.summaryFrameLocked = not DFCN_PatronOffersDB.summaryFrameLocked
	if DFCN_PatronOffersDB.summaryFrameLocked then
		lockBtn.text:SetTextColor(1, 0.2, 0.2)
		lockBtn.text:SetText("L")
	else
		lockBtn.text:SetTextColor(0.2, 1, 0.2)
		lockBtn.text:SetText("U")
	end
	if GameTooltip:IsOwned(lockBtn) then
		GameTooltip:SetText(DFCN_PatronOffersDB.summaryFrameLocked and L"Tip_UnlockWindow" or L"Tip_LockWindow", nil, nil, nil, nil, true)
	end
end)
if DFCN_PatronOffersDB.summaryFrameLocked then
	lockBtn.text:SetTextColor(1, 0.2, 0.2)
	lockBtn.text:SetText("L")
else
	lockBtn.text:SetTextColor(0.2, 1, 0.2)
	lockBtn.text:SetText("U")
end
SummaryFrame.lockBtn = lockBtn
closeBtn:SetSize(24, 24)
closeBtn.text = closeBtn:CreateFontString(nil, "OVERLAY")
closeBtn.text:SetFont(GameFontNormal:GetFont(), 20, "OUTLINE")
closeBtn.text:SetText("×")
closeBtn.text:SetPoint("CENTER")
closeBtn.text:SetTextColor(1, 1, 1)
local blankTex = closeBtn:CreateTexture()
blankTex:SetColorTexture(0, 0, 0, 0)
blankTex:SetAllPoints()
closeBtn:SetNormalTexture(blankTex)
closeBtn:SetPushedTexture(blankTex)
closeBtn:SetHighlightTexture(blankTex)
closeBtn:SetScript("OnEnter", function(self)
	self.text:SetTextColor(1, 0.2, 0.2)
end)
closeBtn:SetScript("OnLeave", function(self)
	self.text:SetTextColor(1, 1, 1)
end)
closeBtn:SetScript("OnClick", function()
	state.orderListBackup = nil
	ui.orderList = {}
	state.lastKnownOrderCount = 0
	SummaryFrame:Hide()
	ui.manualSummaryOpen = false
end)
local headerFrame = CreateFrame("Frame", nil, SummaryFrame)
headerFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, -5)
headerFrame:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -5)
headerFrame:SetHeight(20)
local function CreateSortableHeader(parent, text, columnId, width)
	local btn = CreateFrame("Button", nil, parent)
	btn:SetSize(width, 20)
	btn.columnId = columnId
	local textLabel = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	textLabel:SetText(text)
	textLabel:SetTextColor(1, 1, 0.8)
	textLabel:SetJustifyH("LEFT")
	textLabel:SetPoint("LEFT", 5, 0)
	btn.textLabel = textLabel
	btn.arrow = btn:CreateTexture(nil, "ARTWORK")
	btn.arrow:SetAtlas("auctionhouse-ui-sortarrow", true)
	btn.arrow:SetSize(10, 10)
	btn.arrow:SetPoint("LEFT", textLabel, "RIGHT", 2, 0)
	btn.arrow:Hide()
	btn:SetScript("OnClick", function(_, button)
		ui.cycleSortOrder(btn.columnId, button == "RightButton")
	end)
	local tooltips = {
		[1] = L"Order Name Tooltip",
		[2] = L"Est Profit Tooltip",
		[3] = L"Order Reward Tooltip 2"
	}
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(tooltips[columnId], nil, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	return btn
end
local craftHeader = CreateSortableHeader(headerFrame, L"You craft/provide:", 1, SUMMARY_ORDER_COLUMN_WIDTH)
craftHeader:SetPoint("LEFT", 0, 0)
ui.summaryCraftHeader = craftHeader
local costHeader = CreateSortableHeader(headerFrame, L"Profit:", 2, SUMMARY_COST_COLUMN_WIDTH)
costHeader:SetPoint("LEFT", craftHeader, "RIGHT", 0, 0)
local rewardHeader = CreateSortableHeader(headerFrame, L"You receive:", 3, SUMMARY_REWARD_COLUMN_WIDTH)
rewardHeader:SetPoint("LEFT", costHeader, "RIGHT", 0, 0)
local scrollFrame = CreateFrame("ScrollFrame", "DFCN_PatronOffersSummaryScroll", SummaryFrame)
scrollFrame:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", 5, -5)
scrollFrame:SetPoint("BOTTOMRIGHT", -5, 5)
local scrollBar = CreateFrame("Slider", "DFCN_PatronOffersSummaryScrollBar", scrollFrame, "UIPanelScrollBarTemplate")
scrollBar:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", -15, -12)
scrollBar:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", -15, 12)
scrollBar:SetWidth(16)
scrollBar:SetMinMaxValues(0, 100)
scrollBar:SetValueStep(1)
scrollBar:SetValue(0)
scrollBar:Hide()
local scrollBg = scrollBar:CreateTexture(nil, "BACKGROUND")
scrollBg:SetAllPoints(scrollBar)
scrollBg:SetColorTexture(0.1, 0.1, 0.1, 0.7)
scrollFrame:EnableMouseWheel(true)
scrollFrame:SetScript("OnMouseWheel", function(self, delta)
	local currentValue = scrollBar:GetValue()
	local newValue = currentValue - (delta * 20)
	local minValue, maxValue = scrollBar:GetMinMaxValues()
	if newValue < minValue then
		newValue = minValue
	elseif newValue > maxValue then
		newValue = maxValue
	end
	scrollBar:SetValue(newValue)
end)
local materialsContainer = CreateFrame("Frame", nil, SummaryFrame)
materialsContainer:SetPoint("TOP", scrollFrame, "BOTTOM", 0, -5)
materialsContainer:SetPoint("LEFT", SummaryFrame, "LEFT", 0, 0)
materialsContainer:SetPoint("RIGHT", SummaryFrame, "RIGHT", 0, 0)
materialsContainer:SetHeight(55)
materialsContainer:Hide()
SummaryFrame.materialsContainer = materialsContainer
materialsContainer:EnableMouse(true)
local bgTex = materialsContainer:CreateTexture(nil, "BACKGROUND")
bgTex:SetAllPoints()
bgTex:SetColorTexture(0.0, 0.0, 0.0, 0.8)
local divider = materialsContainer:CreateTexture(nil, "OVERLAY")
divider:SetPoint("TOPLEFT", materialsContainer, "TOPLEFT", 0, 0)
divider:SetPoint("TOPRIGHT", materialsContainer, "TOPRIGHT", 0, 0)
divider:SetHeight(1)
divider:SetColorTexture(0.6, 0.6, 0.6, 0.8)
local contentContainer = CreateFrame("Frame", nil, materialsContainer)
contentContainer:SetPoint("TOPLEFT", materialsContainer, "TOPLEFT", 5, -5)
contentContainer:SetPoint("TOPRIGHT", materialsContainer, "TOPRIGHT", -5, -5)
contentContainer:SetHeight(45)
materialsContainer.contentContainer = contentContainer
local titleText = contentContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleText:SetPoint("LEFT", 3, 2)
titleText:SetText(L"Summary with Icon")
titleText:SetTextColor(1, 0.82, 0, 1)
titleText:SetFont(GameFontNormal:GetFont(), 16, "OUTLINE")
materialsContainer.titleText = titleText
local tooltipButton = CreateFrame("Button", nil, contentContainer)
tooltipButton:SetPoint("LEFT", titleText, "LEFT", 0, 0)
tooltipButton:SetSize(titleText:GetStringWidth() + 10, 24)
tooltipButton:EnableMouse(true)
tooltipButton:SetScript("OnEnter", function(self)
	titleText:SetTextColor(0, 1, 0)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	if HasAuctionator() then
		GameTooltip:SetText(L"Buy All", nil, nil, nil, nil, true)
	else
		GameTooltip:SetText(L"Need Auctionator for Buy All", nil, nil, nil, nil, true)
	end
	GameTooltip:Show()
end)
tooltipButton:SetScript("OnLeave", function()
	titleText:SetTextColor(1, 0.82, 0)
	GameTooltip:Hide()
end)
	local function CopyNeeds(needs)
		if not needs then return {} end
		local copy = {}
		for itemID, data in pairs(needs) do
			if type(data) == "table" and data.count then
				copy[itemID] = { count = data.count, quality = data.quality, isConcentration = data.isConcentration }
			end
		end
	copy._pending = {}
	for itemID, count in pairs(pendingPurchases) do
		copy._pending[itemID] = count
	end
		return copy
end
local isShoppingInProgress = false
local ahReadySince = 0
local function IsShoppingListInUse()
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoShoppingSearch then return true end
	if SummaryFrame and SummaryFrame.IsShown and SummaryFrame:IsShown() then return true end
	return false
end
local function PerformOneClickShopping(isManual)
	if isShoppingInProgress then return end
	if not isManual and not (DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoShoppingSearch) then return end
	isShoppingInProgress = true
	if not HasAuctionator() then
		SilentPrint(L"Msg_NeedAuctionator")
		isShoppingInProgress = false
		return
	end
	if not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then
		SilentPrint(L'Msg_NeedOpenAH')
		isShoppingInProgress = false
		return
	end
	local needs = SummaryFrame and SummaryFrame.currentMaterialNeeds
	if not needs or next(needs) == nil then
		SilentPrint(L"Msg_NoMaterialsToBuy")
		isShoppingInProgress = false
		return
	end
	state.lastMaterialNeedsSnapshot = CopyNeeds(needs)
	local searchTerms = {}
	local excludedCount = 0
	for itemID, data in pairs(needs) do
		if itemID ~= -1 then
			local reagents = data.reagents
			if reagents then
				local allVersions = GetQualityVersionsFromReagents(reagents)
				local vendorPrice = nil
				if HasAuctionator() and Auctionator.API.v1.GetVendorPriceByItemID and itemID > 0 then
					vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
				end
				local ahPrice = nil
				if HasAuctionator() then
					ahPrice = Auctionator.API.v1.GetAuctionPriceByItemID(AUCTIONATOR_L_REAGENT_SEARCH, itemID)
				end
				local buyFromVendor = vendorPrice and vendorPrice > 0 and (not ahPrice or vendorPrice <= ahPrice)
				if buyFromVendor then
					excludedCount = excludedCount + 1
				else
					local name = C_Item.GetItemInfo(itemID)
					if name then
						name = CleanItemName(name)
						if name ~= "" then
							local term = {
								searchString = name,
								isExact = true,
								quantity = data.count,
							}
							if #allVersions > 1 then
								term.tier = data.quality
							end
							table.insert(searchTerms, term)
						end
					end
				end
			end
		end
	end
	if excludedCount > 0 then
		SilentPrint(string.format(L"Msg_ShoppingExcluded", excludedCount))
	end
	if #searchTerms == 0 then
		isShoppingInProgress = false
		return
	end
	local success = pcall(Auctionator.API.v1.MultiSearchAdvanced, "DFCN_PatronOffers", searchTerms)
	if not success then
		SilentPrint(L"Msg_ShoppingFailed")
	else
		SilentPrint(string.format(L"Msg_ShoppingCreated", #searchTerms))
	end
	isShoppingInProgress = false
end
tooltipButton:SetScript("OnClick", function(self, button)
	if button ~= "LeftButton" then return end
	PerformOneClickShopping(true)
end)
local pendingPurchase = {
	itemID = nil,
	quantity = nil,
}
local originalConfirmCommoditiesPurchase = C_AuctionHouse.ConfirmCommoditiesPurchase
C_AuctionHouse.ConfirmCommoditiesPurchase = function(itemID, quantity)
	pendingPurchase.itemID = itemID
	pendingPurchase.quantity = quantity
	originalConfirmCommoditiesPurchase(itemID, quantity)
end
local successFrame = CreateFrame("Frame")
successFrame:RegisterEvent("COMMODITY_PURCHASE_SUCCEEDED")
successFrame:SetScript("OnEvent", function(self, event)
	if event ~= "COMMODITY_PURCHASE_SUCCEEDED" then return end
	local itemID = pendingPurchase.itemID
	local quantity = pendingPurchase.quantity
	if not itemID or not quantity then
		return
	end
	if SummaryFrame and SummaryFrame:IsShown() then
		pendingPurchases[itemID] = (pendingPurchases[itemID] or 0) + quantity
		if SummaryFrame:IsShown() then
			T.UpdateSummaryWindow()
		end
	end
	C_Timer.After(0.2, function()
		if not HasAuctionator() then
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
			return
		end
		if not IsShoppingListInUse() then
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
			return
		end
		local shoppingListName = "DFCN_PatronOffers (" .. (AUCTIONATOR_L_TEMPORARY_LOWER_CASE) .. ")"
		local ok, items = pcall(Auctionator.API.v1.GetShoppingListItems, "DFCN_PatronOffers", shoppingListName)
		if not ok or not items or #items == 0 then
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
			return
		end
		local itemName = C_Item.GetItemInfo(itemID)
		if not itemName then
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
			return
		end
		local plainName = CleanItemName(itemName)
		local itemQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemID)
		local oldSearchString, fallbackSearchString = nil, nil
		for _, s in ipairs(items) do
			if s:find(plainName, 1, true) then
				if not fallbackSearchString then
					fallbackSearchString = s
				end
				if itemQuality then
					local terms = Auctionator.API.v1.ConvertFromSearchString("DFCN_PatronOffers", s)
					if terms and terms.tier == itemQuality then
						oldSearchString = s
						break
					end
				end
			end
		end
		if not oldSearchString then
			oldSearchString = fallbackSearchString
		end
		if not oldSearchString then
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
			return
		end
		local oldTerms = Auctionator.API.v1.ConvertFromSearchString("DFCN_PatronOffers", oldSearchString)
		local newQuantity = (oldTerms.quantity or 0) - quantity
		if newQuantity > 0 then
			local newTerms = {
				searchString = plainName,
				isExact = true,
				quantity = newQuantity,
			}
			if oldTerms.tier then
				newTerms.tier = oldTerms.tier
			end
			local newSearchString = Auctionator.API.v1.ConvertToSearchString("DFCN_PatronOffers", newTerms)
			Auctionator.API.v1.AlterShoppingListItem("DFCN_PatronOffers", shoppingListName, oldSearchString, newSearchString)
		else
			Auctionator.API.v1.DeleteShoppingListItem("DFCN_PatronOffers", shoppingListName, oldSearchString)
		end
			local updatedItems = Auctionator.API.v1.GetShoppingListItems("DFCN_PatronOffers", shoppingListName)
			if #updatedItems > 0 then
				Auctionator.API.v1.CreateShoppingList("DFCN_PatronOffers", shoppingListName, updatedItems)
			else
				Auctionator.Shopping.ListManager:Delete(shoppingListName)
				state.lastMaterialNeedsSnapshot = nil
			end
			pendingPurchase.itemID = nil
			pendingPurchase.quantity = nil
		end)
	end)
local failFrame = CreateFrame("Frame")
failFrame:RegisterEvent("COMMODITY_PURCHASE_FAILED")
failFrame:SetScript("OnEvent", function(self, event)
	if event == "COMMODITY_PURCHASE_FAILED" then
		pendingPurchase.itemID = nil
		pendingPurchase.quantity = nil
	end
end)
local materialsLayout = CreateFrame("Frame", nil, contentContainer)
materialsLayout:SetPoint("LEFT", titleText, "RIGHT", 8, 0)
materialsLayout:SetPoint("RIGHT", -3, 0)
materialsLayout:SetHeight(30)
SummaryFrame.materialsLayout = materialsLayout
materialsLayout:EnableMouse(true)
SummaryFrame.summaryMaterialsIcons = {}
local content = CreateFrame("Frame", nil, scrollFrame)
content:SetSize(SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH + SUMMARY_REWARD_COLUMN_WIDTH, 100)
scrollFrame:SetScrollChild(content)
if not SummaryFrame.rows then
	SummaryFrame.rows = {}
end
local rows = SummaryFrame.rows
local function CreateSummaryOrderRow(parent)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH + SUMMARY_REWARD_COLUMN_WIDTH, 54)
	local ib = PoolTake("SlotIcon", row)
	ib.root:SetSize(40, 40)
	ib.root:SetPoint("TOPLEFT", 2, -7)
	row.mainIcon = ib
	local statusText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	statusText:SetPoint("TOPLEFT", ib.root, "TOPRIGHT", 4, 0)
	statusText:SetHeight(14)
	statusText:SetJustifyH("LEFT")
	row.statusText = statusText
	local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	nameText:SetPoint("TOPLEFT", ib.root, "TOPRIGHT", 4, 0)
	nameText:SetJustifyH("LEFT")
	nameText:SetWidth(SUMMARY_ORDER_COLUMN_WIDTH - 45)
	nameText:SetHeight(16)
	row.nameText = nameText
	row.reagents = {}
	row.rewards = {}
	local allReagentsText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	allReagentsText:SetPoint("TOPLEFT", nameText, "BOTTOMLEFT", 0, -2)
	allReagentsText:SetText("|A:Professions-Icon-Customer:19:21:|a |cffc8c8c8" .. PROFESSIONS_CUSTOMER_ORDER_REAGENTS_ALL)
	allReagentsText:SetJustifyH("LEFT")
	allReagentsText:Hide()
	row.allReagentsText = allReagentsText
	local costText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	costText:SetPoint("TOPLEFT", SUMMARY_ORDER_COLUMN_WIDTH + 5, -18)
	costText:SetWidth(SUMMARY_COST_COLUMN_WIDTH - 10)
	costText:SetJustifyH("LEFT")
	row.costText = costText
	local rewardText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	rewardText:SetPoint("TOPLEFT", SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH + 5, -3)
	rewardText:SetWidth(SUMMARY_REWARD_COLUMN_WIDTH - 10)
	rewardText:SetJustifyH("LEFT")
	row.rewardText = rewardText
	local bg = row:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(1, 1, 1, 0.05)
	row.bg = bg
	row:SetScript("OnMouseDown", function(self, button)
		if button == "LeftButton" and not IsShiftKeyDown() then
			OpenOrderWithValidation(self.orderInfo)
		end
	end)
	return row
end
local function FormatGoldString(gold)
	gold = floor(gold / 100) * 100
	return GetMoneyString(gold, true)
end
function T.UpdateSummaryWindow()
	if not SummaryFrame.rows then
		SummaryFrame.rows = {}
	end
	local rows = SummaryFrame.rows
	local filteredOrders = {}
	local savedScrollValue = 0
	if scrollBar and scrollBar:IsShown() then
		savedScrollValue = scrollBar:GetValue()
	end
	local function GetDataFreshness()
		if not HasAuctionator() then return nil end
		local itemID = PRICE_AGE_ITEM_ID
		local age = Auctionator.API.v1.GetAuctionAgeByItemID("DFCN_PatronOffers", itemID)
		if age then
			local days = math.floor(age + 0.5)
			if days == 0 then return L"Today"
			elseif days == 1 then return L"1DayAgo"
			else return string.format(L"DaysAgo", days) end
		else
			return L"ScanFirst"
		end
	end
	local function GetColoredFreshness(freshness)
		if freshness == L"Today" then
			return "|cFF00FF00" .. freshness .. "|r"
		elseif freshness:find(L"ScanFirst") then
			return "|cFFFF0000" .. freshness .. "|r"
		else
			local days = tonumber(freshness:match(L"DaysAgoPattern"))
			if days then
				if days == 1 then
					return "|cFF00FF00" .. freshness .. "|r"
				elseif days > 1 then
					return "|cFFFF7F00" .. freshness .. "|r"
				end
			end
		end
		return freshness
	end
	local dataText = ""
	if HasAuctionator() then
		local freshness = GetDataFreshness()
		local coloredFreshness = GetColoredFreshness(freshness)
		dataText = L"AH Data: " .. coloredFreshness
	else
		dataText = L"AH Data: None"
	end
	if SummaryFrame.leftDataText then
		SummaryFrame.leftDataText:SetText(dataText)
	end
	if SummaryFrame.centerTitleText then
		SummaryFrame.centerTitleText:SetText(L"Patron Shopping Helper")
	end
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
	local materialNeeds = {}
	local totalConcentration = 0
	for _, orderInfo in ipairs(filteredOrders) do
		if isOrderChecked(orderInfo.orderID) then
			if orderInfo.recipeSchematic then
				for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
					if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
						local mixEntries = orderInfo.optimalMix and orderInfo.optimalMix.slots and orderInfo.optimalMix.slots[slot.slotIndex]
						if mixEntries then
							for _, entry in ipairs(mixEntries) do
								local need = entry.quantity
								if need > 0 then
									if not materialNeeds[entry.itemID] then
										materialNeeds[entry.itemID] = {
											count = need,
											itemID = entry.itemID,
											quality = entry.quality,
											reagents = slot.reagents
										}
									else
										materialNeeds[entry.itemID].count = materialNeeds[entry.itemID].count + need
									end
								end
							end
						else
							local cheapestItemID, _, cheapestQuality = GetLowestCostReagentInfo(slot.reagents)
							if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and orderInfo and orderInfo._needsBetterMats then
								local best = GetBestDisplayReagent(slot.reagents, orderInfo)
								if best and best.itemID then
									cheapestItemID = best.itemID
									cheapestQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(best.itemID) or 1
								end
							end
							if cheapestItemID then
								local requiredQuantity = slot.quantityRequired
								local need = requiredQuantity
								if need > 0 then
									if not materialNeeds[cheapestItemID] then
										materialNeeds[cheapestItemID] = {
											count = need,
											itemID = cheapestItemID,
											quality = cheapestQuality,
											reagents = slot.reagents
										}
									else
										materialNeeds[cheapestItemID].count = materialNeeds[cheapestItemID].count + need
									end
								end
							end
						end
					end
				end
				if orderInfo.optimalMix and orderInfo.optimalMix.finishingItemID then
					local finID = orderInfo.optimalMix.finishingItemID
					local finQty = orderInfo.optimalMix.finishingQuantity or 1
					if not materialNeeds[finID] then
						materialNeeds[finID] = {
							count = finQty,
							itemID = finID,
							quality = orderInfo.optimalMix.finishingQuality,
							reagents = {{itemID = finID}}
						}
					else
						materialNeeds[finID].count = materialNeeds[finID].count + finQty
					end
				end
			end
			if orderInfo.concentrationCost and orderInfo.concentrationCost > 0 then
				totalConcentration = totalConcentration + orderInfo.concentrationCost
			end
		end
	end
	for itemID, _ in pairs(materialNeeds) do
		if lastBagCount[itemID] == nil then
			lastBagCount[itemID] = C_Item.GetItemCount(itemID, true)
		end
	end
	for itemID, pendingCount in pairs(pendingPurchases) do
		local currentCount = C_Item.GetItemCount(itemID, true)
		local lastCount = lastBagCount[itemID] or 0
		local delta = currentCount - lastCount
		if delta > 0 then
			local newPending = pendingCount - delta
			if newPending <= 0 then
				pendingPurchases[itemID] = nil
			else
				pendingPurchases[itemID] = newPending
			end
		end
		lastBagCount[itemID] = currentCount
	end
	for itemID, data in pairs(materialNeeds) do
		if itemID ~= -1 then
			local playerHas = GetReagentCount(itemID, data.quality)
			local pending = pendingPurchases[itemID] or 0
			playerHas = playerHas + pending
			data.count = math.max(0, data.count - playerHas)
			if data.count == 0 then
				materialNeeds[itemID] = nil
			end
		end
	end
	if totalConcentration > 0 then
		materialNeeds[-1] = {
			count = totalConcentration,
			itemID = -1,
			isConcentration = true,
		}
	end
	SummaryFrame.currentMaterialNeeds = materialNeeds
	if HasAuctionator() and not InCombatLockdown() then
		if not filteredOrders then return end
		local tier2Items = {}
		for _, orderInfo in ipairs(filteredOrders) do
			if isOrderChecked(orderInfo.orderID) then
				local schematic = orderInfo.recipeSchematic
				if schematic then
					for _, slot in ipairs(schematic.reagentSlotSchematics) do
						if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
							for _, reagent in ipairs(slot.reagents) do
								local itemID = reagent.itemID
								if itemID then
									local _, link = C_Item.GetItemInfo(itemID)
									if link and link:find("Quality%-12%-Tier2") then
										tier2Items[itemID] = true
									end
								end
							end
						end
					end
				end
			end
		end
		local allHaveVendor = true
		for itemID, _ in pairs(tier2Items) do
			local vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
			if not vendorPrice then
				allHaveVendor = false
				break
			end
		end
		if allHaveVendor and next(tier2Items) then
			if AUCTIONATOR_VENDOR_PRICE_CACHE then
				wipe(AUCTIONATOR_VENDOR_PRICE_CACHE)
			end
			SilentPrint(L"Msg_PriceContaminated")
		end
	end
	for i = #filteredOrders + 1, #rows do
		local row = rows[i]
		if row then
			row:Hide()
			row:ClearAllPoints()
		end
	end
	if not ui or not ui.orderList then
		SummaryFrame.materialsContainer:Hide()
		return false
	end
	local orderCount = #filteredOrders
	if orderCount == 0 then
		SummaryFrame.materialsContainer:Hide()
		return false
	end
	craftHeader.arrow:SetShown(ui.sortBy == 1)
	costHeader.arrow:SetShown(ui.sortBy == 2)
	rewardHeader.arrow:SetShown(ui.sortBy == 3)
	if ui.sortBy then
		craftHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		costHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		rewardHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
	end
	local rowHeight = 54
	local currentY = 0
	local claimedOrder = C_CraftingOrders.GetClaimedOrder()
	local claimedOrderID = claimedOrder and claimedOrder.orderID
	for i, orderInfo in ipairs(filteredOrders) do
		local row = rows[i]
		if not row then
			row = CreateSummaryOrderRow(content)
			rows[i] = row
		end
		if not row.checkMark then
			local checkMark = row:CreateTexture(nil, "OVERLAY")
			checkMark:SetSize(22, 22)
			checkMark:SetAtlas("transmog-icon-tick-small")
			checkMark:SetVertexColor(0, 1, 0)
			checkMark:Hide()
			row.checkMark = checkMark
			local checkText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			checkText:SetText(L"Materials Ready")
			checkText:SetFont(GameFontNormal:GetFont(), 14)
			checkText:SetTextColor(0, 1, 0)
			checkText:Hide()
			row.checkMarkText = checkText
		end
	row.orderInfo = orderInfo
		row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -currentY)
		row:Show()
		local missing = IsOrderMissingReagents(orderInfo)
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
		if row.allReagentsText then
			row.allReagentsText:SetShown(not hasPlayerReagents)
		end
		local orderName = orderInfo.requestName
		local rei = orderInfo.recipeInfo
		local rs = ""
		local et = ""
		if not rei.learned then
			orderName = "|cffa0a0a0" .. orderName:gsub("|c%x%x%x%x%x%x%x%x", "") .. "|r"
			rs = "|A:transmog-icon-remove:12:12:|a"
			et = "|A:transmog-icon-remove:12:12:|a|cffe01010 " .. PROFESSIONS_CRAFTER_CANT_CLAIM_UNLEARNED
		elseif rei.firstCraft then
			rs = "|A:Professions_Icon_FirstTimeCraft:14:12:0:1|a"
			et = "|A:Professions_Icon_FirstTimeCraft:14:10:0:1|a " .. PROFESSIONS_FIRST_CRAFT
		end
		if SKILLUP_RANK_ICONS[rei.relativeDifficulty] then
			local d, sk = rei.relativeDifficulty, rei.numSkillUps
			local showAll = true
			if rei.recipeID then
				local tradeSkillID = C_TradeSkillUI.GetTradeSkillLineForRecipe(rei.recipeID)
				if tradeSkillID then
					local skillInfo = C_TradeSkillUI.GetProfessionInfoBySkillLineID(tradeSkillID)
					if skillInfo and skillInfo.skillLevel and skillInfo.maxSkillLevel
						and skillInfo.skillLevel >= skillInfo.maxSkillLevel then
						showAll = false
					end
				end
			end
			if showAll then
				rs = rs .. "|A:" .. SKILLUP_RANK_ICONS[d] .. ":13:13:|a"
				if (sk and sk > 1) then
					rs = rs .. DIFFICULTY_COLOR_CODE[d] .. sk .. "|r"
				end
			end
		end
		row.statusText:SetText(rs)
		if rs and rs ~= "" then
			row.nameText:SetPoint("TOPLEFT", row.statusText, "TOPRIGHT", 2, 0)
		else
			row.nameText:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4, 0)
		end
		if claimedOrderID and claimedOrderID == orderInfo.orderID then
			orderName = "|A:CampCollection-icon-star:14:14|a" .. orderName
		end
		row.nameText:SetText(orderName)
		refreshSlotIcon(row.mainIcon, orderInfo, nil, nil, et)
		local lastIcon = nil
		local slotIndex = 1
		if orderInfo.recipeSchematic then
			for j = 1, #row.reagents do
				if row.reagents[j] and row.reagents[j].root then
					row.reagents[j].root:Hide()
				end
			end
			local maxSlots = 8
			for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
				local mixEntries = orderInfo.optimalMix and orderInfo.optimalMix.slots and orderInfo.optimalMix.slots[slot.slotIndex]
				local isBasicSlot = slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover
				local isMixFinishingSlot = slot.reagentType == Enum.CraftingReagentType.Finishing and not slot.cover and mixEntries ~= nil
				if (isBasicSlot or isMixFinishingSlot) and slotIndex <= maxSlots then
				if mixEntries then
					for _, entry in ipairs(mixEntries) do
						local playerHasQuantity = GetReagentCount(entry.itemID, entry.quality)
						local missingQuantity = entry.quantity - playerHasQuantity
						if missingQuantity > 0 and slotIndex <= maxSlots then
							local reagentFrame = row.reagents[slotIndex]
							if not reagentFrame then
								reagentFrame = PoolTake("SlotIcon", row)
								reagentFrame.root:SetSize(28, 28)
								reagentFrame.root:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4 + 30 * (slotIndex - 1), -18)
								row.reagents[slotIndex] = reagentFrame
							else
								reagentFrame.root:Show()
							end
							refreshSlotIcon(reagentFrame, {itemID = entry.itemID}, entry.quantity)
							local atlas = GetItemQualityAtlas(entry.itemID)
							if atlas then
								if not reagentFrame.qualityTex then
									reagentFrame.qualityTex = reagentFrame.root:CreateTexture(nil, "OVERLAY")
									reagentFrame.qualityTex:SetSize(20, 20)
									reagentFrame.qualityTex:SetPoint("TOPLEFT", reagentFrame.root, "TOPLEFT", -5, 5)
								end
								reagentFrame.qualityTex:SetAtlas(atlas, false)
								reagentFrame.qualityTex:Show()
							elseif reagentFrame.qualityTex then
								reagentFrame.qualityTex:Hide()
							end
							if reagentFrame.count then
								reagentFrame.count:SetFont(reagentFrame.count:GetFont(), 14, "OUTLINE")
								reagentFrame.count:SetPoint("BOTTOMRIGHT", -2, 1)
								reagentFrame.count:SetText(missingQuantity)
								reagentFrame.count:SetTextColor(1, 0.15, 0)
							end
							if reagentFrame.icon then
								reagentFrame.icon:SetVertexColor(0.7, 0.7, 0.7)
							end
							reagentFrame.root:SetScript("OnEnter", function(self)
								GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
								local itemLink = select(2, C_Item.GetItemInfo(entry.itemID)) or L"Unknown Item"
								local plainName = itemLink:gsub("%[", ""):gsub("%]", "")
								local price = CalculateItemValue(entry.itemID)
								local vendorPrice = nil
								if HasAuctionator() and Auctionator.API.v1.GetVendorPriceByItemID then
									vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", entry.itemID)
								end
								if vendorPrice and vendorPrice > 0 then
									GameTooltip:SetText(L"Missing Materials (Vendor)")
									GameTooltip:AddLine(" ")
									GameTooltip:AddLine(string.format(L"Need to buy %d x %s", missingQuantity, plainName), 1, 1, 1)
									GameTooltip:AddLine(string.format(L"Need %d total, you have %d", entry.quantity, playerHasQuantity), 0.7, 0.7, 0.7)
									GameTooltip:AddLine(" ")
									GameTooltip:AddLine(string.format(L"NPC Price: %s", SafeGetMoneyString(vendorPrice, true)), 1, 1, 1)
								else
									GameTooltip:SetText(L"Missing Materials")
									GameTooltip:AddLine(" ")
									GameTooltip:AddLine(string.format(L"Need to buy %d x %s", missingQuantity, plainName), 1, 1, 1)
									GameTooltip:AddLine(string.format(L"Need %d total, you have %d", entry.quantity, playerHasQuantity), 0.7, 0.7, 0.7)
									if price then
										GameTooltip:AddLine(" ")
										if price == 0 and not HasAuctionator() then
											GameTooltip:AddLine(L"Current Price: " .. L"Install Auctionator for prices", 1, 1, 1)
										else
											GameTooltip:AddLine(string.format(L"Current Price: %s", SafeGetMoneyString(price, true)), 1, 1, 1)
										end
									end
								end
								GameTooltip:Show()
							end)
							reagentFrame.root:SetScript("OnLeave", function()
								GameTooltip:Hide()
							end)
							lastIcon = reagentFrame.root
							slotIndex = slotIndex + 1
						end
					end
				end
				local cheapestItemID, cheapestPrice, cheapestQuality
				if slot.reagents then
					cheapestItemID, cheapestPrice, cheapestQuality = GetLowestCostReagentInfo(slot.reagents)
				end
				if slot.reagents and DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and orderInfo and orderInfo._needsBetterMats then
					local bestReagent = GetBestDisplayReagent(slot.reagents, orderInfo)
					if bestReagent and bestReagent.itemID ~= cheapestItemID then
						cheapestItemID = bestReagent.itemID
						cheapestQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(bestReagent.itemID) or 1
					end
				end
				if not mixEntries and cheapestItemID then
						local requiredQuantity = slot.quantityRequired
						local playerHasQuantity = GetReagentCount(cheapestItemID, cheapestQuality)
						if playerHasQuantity < requiredQuantity then
							local reagentFrame = row.reagents[slotIndex]
							if not reagentFrame then
								reagentFrame = PoolTake("SlotIcon", row)
								reagentFrame.root:SetSize(28, 28)
								reagentFrame.root:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4 + 30 * (slotIndex - 1), -18)
								row.reagents[slotIndex] = reagentFrame
							else
								reagentFrame.root:Show()
							end
							local reagentInfo = {itemID = cheapestItemID}
							refreshSlotIcon(reagentFrame, reagentInfo, slot.quantityRequired)
							local atlas = GetItemQualityAtlas(cheapestItemID)
							if atlas then
								if not reagentFrame.qualityTex then
									reagentFrame.qualityTex = reagentFrame.root:CreateTexture(nil, "OVERLAY")
									reagentFrame.qualityTex:SetSize(20, 20)
									reagentFrame.qualityTex:SetPoint("TOPLEFT", reagentFrame.root, "TOPLEFT", -5, 5)
								end
								reagentFrame.qualityTex:SetAtlas(atlas, false)
								reagentFrame.qualityTex:Show()
							elseif reagentFrame.qualityTex then
								reagentFrame.qualityTex:Hide()
							end
							if reagentFrame.count then
								reagentFrame.count:SetFont(reagentFrame.count:GetFont(), 14, "OUTLINE")
								reagentFrame.count:SetPoint("BOTTOMRIGHT", -2, 1)
								reagentFrame.count:SetText(requiredQuantity - playerHasQuantity)
								reagentFrame.count:SetTextColor(1, 0.15, 0)
							end
							if reagentFrame.icon then
								reagentFrame.icon:SetVertexColor(0.7, 0.7, 0.7)
							end
							reagentFrame.root:SetScript("OnEnter", function(self)
								GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
								if not slot.reagents or #slot.reagents == 0 then return end
								local allVersions = GetQualityVersionsFromReagents(slot.reagents)
								local firstReagent = slot.reagents[1]
								if firstReagent then
									local needToBuy = math.max(0, requiredQuantity - playerHasQuantity)
									local plainName = (select(2, C_Item.GetItemInfo(cheapestItemID)) or L"Unknown Item"):gsub("%[", ""):gsub("%]", "")
									local hasVendorPrice = false
									local vendorPrice = 0
									if HasAuctionator() and Auctionator.API.v1.GetVendorPriceByItemID and itemID and itemID > 0 then
										local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
										if vp and vp > 0 then
											hasVendorPrice = true
											vendorPrice = vp
										end
									end
									if hasVendorPrice then
										GameTooltip:SetText(L"Missing Materials (Vendor)")
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format(L"Need to buy %d x %s", needToBuy, plainName), 1, 1, 1)
										GameTooltip:AddLine(string.format(L"Need %d total, you have %d", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format(L"NPC Price: %s", SafeGetMoneyString(vendorPrice, true)), 1, 1, 1)
										GameTooltip:Show()
										return
									end
									if #allVersions > 1 then
										GameTooltip:SetText(L"Missing Cheap Materials")
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format(L"Current Rank %d is cheapest", cheapestQuality), 1, 1, 1)
										GameTooltip:AddLine(" ")
										local itemLink = select(2, C_Item.GetItemInfo(cheapestItemID)) or L"Unknown Item"
										local plainName2 = itemLink:gsub("%[", ""):gsub("%]", "")
										GameTooltip:AddLine(string.format(L"Need to buy %d x %s", needToBuy, plainName2), 1, 1, 1)
										GameTooltip:AddLine(string.format(L"Need %d total, you have %d", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(L"Current Price: ", 0.8, 0.8, 0.8)
										for _, version in ipairs(allVersions) do
											local price = CalculateItemValue(version.itemID) or 0
											local versionItemLink = select(2, C_Item.GetItemInfo(version.itemID)) or string.format(L"Star Material", version.quality)
											local versionPlainName = versionItemLink:gsub("%[", ""):gsub("%]", "")
											local priceDisplay
											if price == 0 and not HasAuctionator() then
												priceDisplay = L"Install Auctionator for prices"
											else
												priceDisplay = SafeGetMoneyString(price, true)
											end
											GameTooltip:AddDoubleLine(versionPlainName, priceDisplay, 1,1,1,1,1,1)
										end
									else
										GameTooltip:SetText(L"Missing Materials")
										GameTooltip:AddLine(" ")
										local itemLink = select(2, C_Item.GetItemInfo(cheapestItemID)) or L"Unknown Item"
										local plainName2 = itemLink:gsub("%[", ""):gsub("%]", "")
										GameTooltip:AddLine(string.format(L"Need to buy %d x %s", needToBuy, plainName2), 1, 1, 1)
										GameTooltip:AddLine(string.format(L"Need %d total, you have %d", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										if cheapestPrice then
											GameTooltip:AddLine(" ")
											if cheapestPrice == 0 and not HasAuctionator() then
												GameTooltip:AddLine(L"Current Price: " .. L"Install Auctionator for prices", 1, 1, 1)
											else
												GameTooltip:AddLine(string.format(L"Current Price: %s", SafeGetMoneyString(cheapestPrice, true)), 1,1,1)
											end
										end
									end
									GameTooltip:Show()
								end
							end)
							reagentFrame.root:SetScript("OnLeave", function()
								GameTooltip:Hide()
							end)
							lastIcon = reagentFrame.root
							slotIndex = slotIndex + 1
						end
					end
				end
			end
		end
		local concIcon = row.concentrationIcon
		if orderInfo.concentrationCost and orderInfo.concentrationCost > 0 then
			if not concIcon then
				concIcon = PoolTake("SlotIcon", row)
				concIcon.root:SetSize(28, 28)
				row.concentrationIcon = concIcon
			else
				concIcon.root:Show()
			end
			concIcon.root:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4 + 30 * (slotIndex - 1), -18)
			concIcon.icon:SetTexture("Interface/ICONS/UI_Concentration")
			concIcon.icon:SetVertexColor(1, 1, 1)
			concIcon.border:SetAtlas(SLOT_QUALITY_FRAMES[1])
			if concIcon.count then
				concIcon.count:SetText(orderInfo.concentrationCost)
				concIcon.count:SetFont(GameFontNormal:GetFont(), 12, "OUTLINE")
				concIcon.count:SetTextColor(1, 1, 1)
			end
			concIcon.root:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText(L"Needs Concentration")
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine(string.format(L"Need %d Concentration to qualify", orderInfo.concentrationCost))
				GameTooltip:Show()
			end)
			concIcon.root:SetScript("OnLeave", function()
				GameTooltip:Hide()
			end)
			lastIcon = concIcon.root
			slotIndex = slotIndex + 1
		else
			if concIcon then
				concIcon.root:Hide()
			end
		end
		if not missing then
			row.checkMark:Show()
			row.checkMarkText:Show()
			row.checkMark:ClearAllPoints()
			row.checkMarkText:ClearAllPoints()
			if lastIcon then
				row.checkMark:SetPoint("CENTER", lastIcon, "CENTER", 25, -3)
				row.checkMarkText:SetPoint("LEFT", row.checkMark, "RIGHT", 2, 0)
			else
				row.checkMark:SetPoint("LEFT", row.mainIcon.root, "RIGHT", 2, -15)
				row.checkMarkText:SetPoint("LEFT", row.checkMark, "RIGHT", 2, 0)
			end
		else
			row.checkMark:Hide()
			row.checkMarkText:Hide()
		end
		for j = 1, #row.rewards do
			if row.rewards[j] and row.rewards[j].root then
				row.rewards[j].root:Hide()
			end
		end
		local rewardIndex = 1
		for _, reward in ipairs(orderInfo.npcOrderRewards) do
			if rewardIndex <= 3 then
				local rewardFrame = row.rewards[rewardIndex]
				if not rewardFrame then
					rewardFrame = PoolTake("SlotIcon", row)
					rewardFrame.root:SetSize(28, 28)
					local rewardColumnStart = SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH
					rewardFrame.root:SetPoint("TOPLEFT", row, "TOPLEFT", rewardColumnStart + 5 + 25 * (rewardIndex - 1), -18)
					row.rewards[rewardIndex] = rewardFrame
				else
					rewardFrame.root:Show()
				end
				refreshSlotIcon(rewardFrame, reward, reward.count)
				rewardIndex = rewardIndex + 1
			end
		end
		if row.costText then
			if orderInfo.craftingCost and orderInfo.rewardTotalValue then
				if orderInfo.hasUnknownCost then
					row.costText:SetText(L"Unknown|r")
				else
					local profit = orderInfo.rewardTotalValue - orderInfo.craftingCost
					local colorCode = profit >= 0 and "|cff00ff00" or "|cffff0000"
					local profitWithoutCopper = math.floor(profit / 10000 + 0.5) * 10000
					local profitString = SafeGetMoneyString(math.abs(profitWithoutCopper), true)
					if profit >= 0 then
						row.costText:SetText(colorCode .. profitString .. "|r")
					else
						row.costText:SetText(colorCode .. "-" .. profitString .. "|r")
					end
				end
				row.costText:SetScript("OnEnter", function(self)
					if orderInfo.hasUnknownCost then
						GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
						GameTooltip:SetText(L"Cost Unknown")
						GameTooltip:Show()
					else
						local profit = orderInfo.rewardTotalValue - orderInfo.craftingCost
						local profitColor = profit >= 0 and "|cff00ff00" or "|cffff0000"
						local totalRewardStr = SafeGetMoneyString(orderInfo.rewardTotalValue, true)
						local costStr = SafeGetMoneyString(orderInfo.craftingCost, true)
						local profitStr = SafeGetMoneyString(math.abs(profit), true)
						GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
						GameTooltip:AddLine(L"Estimated Profit")
						GameTooltip:AddLine(" ")
						GameTooltip:AddDoubleLine(L"Total Reward:", totalRewardStr, 1, 1, 1, 1, 1, 1)
						GameTooltip:AddDoubleLine(L"Material Cost:", costStr, 1, 1, 1, 1, 1, 1)
						GameTooltip:AddLine("——————————————")
						if profit < 0 then
							GameTooltip:AddDoubleLine(L"Estimated Profit:", profitColor .. "-" .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
						else
							GameTooltip:AddDoubleLine(L"Estimated Profit:", profitColor .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
						end
						GameTooltip:Show()
					end
				end)
				row.costText:SetScript("OnLeave", function()
					GameTooltip:Hide()
				end)
			else
				row.costText:SetText("")
			end
		end
		if row.rewardText then
			local goldReward = orderInfo.tipAmount - (orderInfo.consortiumCut or 0)
			if goldReward > 0 then
				row.rewardText:SetText(FormatGoldString(goldReward))
			else
				row.rewardText:SetText("")
			end
		end
		if row.bg then
			row.bg:SetShown(i % 2 == 0)
		end
		currentY = currentY + rowHeight
	end
	content:SetHeight(currentY)
	if currentY > scrollFrame:GetHeight() then
		local maxValue = currentY - scrollFrame:GetHeight()
		scrollBar:SetMinMaxValues(0, maxValue)
		local newValue = math.min(savedScrollValue, maxValue)
		scrollBar:SetValue(newValue)
		scrollBar:Show()
		scrollBar:SetScript("OnValueChanged", function(self, value)
			content:SetPoint("TOPLEFT", 0, value)
			content:SetPoint("TOPRIGHT", 0, value)
		end)
		content:SetPoint("TOPLEFT", 0, newValue)
		content:SetPoint("TOPRIGHT", 0, newValue)
	else
		scrollBar:Hide()
	end
	local container = SummaryFrame.materialsContainer
	local contentContainer = SummaryFrame.materialsContainer.contentContainer
	local layout = SummaryFrame.materialsLayout
	if next(materialNeeds) then
		for _, icon in ipairs(SummaryFrame.summaryMaterialsIcons) do
			if icon and icon.root then
				PoolReturn("SlotIcon", icon.root)
			end
		end
		table.wipe(SummaryFrame.summaryMaterialsIcons)
		local container = SummaryFrame.materialsContainer
		local layout = SummaryFrame.materialsLayout
		if not layout then
			layout = CreateFrame("Frame", nil, container)
			layout:SetPoint("TOPLEFT", container.titleText, "TOPLEFT", 0, 0)
			layout:SetPoint("RIGHT", -3, 0)
			layout:SetHeight(30)
			SummaryFrame.materialsLayout = layout
		else
			layout:ClearAllPoints()
			layout:SetPoint("TOPLEFT", container.titleText, "TOPLEFT", 0, 0)
			layout:SetPoint("RIGHT", -3, 0)
		end
		local iconSize = 36
		local spacing = 2
		local leftMargin = 8
		local rightMargin = 5
		local containerWidth = container:GetWidth()
		local titleWidth = container.titleText:GetStringWidth() or 50
		local firstRowAvailable = containerWidth - titleWidth - leftMargin - rightMargin - spacing
		local secondRowAvailable = containerWidth - leftMargin - rightMargin
		if firstRowAvailable < 50 then firstRowAvailable = 300 end
		if secondRowAvailable < 50 then secondRowAvailable = 300 end
		local maxIconsRow1 = math.floor(firstRowAvailable / (iconSize + spacing))
		local maxIconsRow2 = math.floor(secondRowAvailable / (iconSize + spacing))
		if maxIconsRow1 < 1 then maxIconsRow1 = 1 end
		if maxIconsRow2 < 1 then maxIconsRow2 = 1 end
		local maxIconsToShow = maxIconsRow1 + maxIconsRow2
		local sortedEntries = {}
		for itemID, data in pairs(materialNeeds) do
			table.insert(sortedEntries, {itemID = itemID, data = data})
		end
		table.sort(sortedEntries, function(a, b)
			if a.itemID == -1 then return true end
			if b.itemID == -1 then return false end
			return a.itemID < b.itemID
		end)
		local totalCount = #sortedEntries
		local extraCount = totalCount - maxIconsToShow
		if extraCount < 0 then extraCount = 0 end
		local visibleEntries = {}
		for i = 1, math.min(totalCount, maxIconsToShow) do
			table.insert(visibleEntries, sortedEntries[i])
		end
		local xOffset, yOffset = 0, 5
		local rowIndex = 1
		local colIndex = 0
		local currentRowMaxIcons = maxIconsRow1
		for _, entry in ipairs(visibleEntries) do
			if colIndex >= currentRowMaxIcons then
				rowIndex = rowIndex + 1
				colIndex = 0
				if rowIndex == 2 then
					currentRowMaxIcons = maxIconsRow2
					xOffset = math.max(0, leftMargin - 8)
				else
					break
				end
				yOffset = yOffset - (iconSize + spacing)
			end
			if rowIndex == 1 and colIndex == 0 then
				xOffset = titleWidth + leftMargin + spacing
			end
			local itemID = entry.itemID
			local data = entry.data
			local icon = PoolTake("SlotIcon", layout)
			icon.root:SetSize(iconSize, iconSize)
			icon.root:ClearAllPoints()
			icon.root:SetPoint("TOPLEFT", layout, "TOPLEFT", xOffset, yOffset)
			if data.isConcentration then
				icon.icon:SetTexture("Interface/ICONS/UI_Concentration")
				icon.icon:SetVertexColor(1, 1, 1)
				icon.border:SetAtlas(SLOT_QUALITY_FRAMES[1], true)
				if icon.count then
					icon.count:SetText(data.count)
					icon.count:SetTextColor(1, 1, 1)
				end
				if icon.qualityTex then icon.qualityTex:Hide() end
				icon.root:SetScript("OnEnter", function(self)
					GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					GameTooltip:SetText(L"Concentration")
					GameTooltip:AddLine(" ")
					GameTooltip:AddLine(string.format(L"Total Concentration needed: %d", data.count))
					GameTooltip:Show()
				end)
			else
				refreshSlotIcon(icon, {itemID = itemID}, data.count)
				if icon.count then
					icon.count:SetText(data.count)
					icon.count:SetTextColor(1, 1, 1)
					icon.count:Show()
				end
				local atlas = GetItemQualityAtlas(itemID)
				if atlas then
					if not icon.qualityTex then
						icon.qualityTex = icon.root:CreateTexture(nil, "OVERLAY")
						icon.qualityTex:SetSize(20, 20)
						icon.qualityTex:SetPoint("TOPLEFT", icon.root, "TOPLEFT", -3, 3)
					end
					icon.qualityTex:SetAtlas(atlas, false)
					icon.qualityTex:Show()
				elseif icon.qualityTex then
					icon.qualityTex:Hide()
				end
				icon.root:SetScript("OnEnter", function(self)
					local itemName = C_Item.GetItemInfo(itemID) or L"Unknown Item"
					local reagents = data.reagents
					if not reagents then
						reagents = { { itemID = itemID } }
					end
					local allVersions = GetQualityVersionsFromReagents(reagents)
					local cheapestItemID, cheapestPrice, cheapestQuality
					cheapestPrice = math.huge
					for _, ver in ipairs(allVersions) do
						local price = CalculateItemValue(ver.itemID) or 0
						if price > 0 and price < cheapestPrice then
							cheapestPrice = price
							cheapestItemID = ver.itemID
							cheapestQuality = ver.quality
						end
					end
					if cheapestPrice == math.huge then
						cheapestItemID = allVersions[1].itemID
						cheapestQuality = allVersions[1].quality
						cheapestPrice = 0
					end
					GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					GameTooltip:SetText(itemName)
					GameTooltip:AddLine(" ")
					local hasVendorPrice = false
					local vendorPrice = 0
					if HasAuctionator() and Auctionator.API.v1.GetVendorPriceByItemID and itemID and itemID > 0 then
						local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
						if vp and vp > 0 then
							hasVendorPrice = true
							vendorPrice = vp
						end
					end
					if hasVendorPrice then
						GameTooltip:AddLine(L"Missing Materials (Vendor)")
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format(L"Need to buy %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format(L"NPC Price: %s", SafeGetMoneyString(vendorPrice, true)), 1, 1, 1)
						GameTooltip:Show()
						return
					end
					local playerHas = GetReagentCount(cheapestItemID, cheapestQuality)
					if #allVersions > 1 then
						GameTooltip:AddLine(string.format(L"Current Rank %d is cheapest", cheapestQuality))
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format(L"Need to buy %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format(L"Currently have %d", playerHas), 0.7, 0.7, 0.7)
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(L"Current Price: ", 0.8, 0.8, 0.8)
						for _, version in ipairs(allVersions) do
							local price = CalculateItemValue(version.itemID) or 0
							local versionName = select(2, C_Item.GetItemInfo(version.itemID)) or string.format(L"Star Material", version.quality)
							local priceDisplay = (price == 0 and not HasAuctionator()) and L"Install Auctionator for prices" or SafeGetMoneyString(price, true)
							GameTooltip:AddDoubleLine(versionName, priceDisplay, 1, 1, 1, 1, 1, 1)
						end
					else
						GameTooltip:AddLine(L"Missing Materials")
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format(L"Need to buy %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format(L"Currently have %d", playerHas), 0.7, 0.7, 0.7)
						if cheapestPrice then
							GameTooltip:AddLine(" ")
							if cheapestPrice == 0 and not HasAuctionator() then
								GameTooltip:AddLine(L"Current Price: " .. L"Install Auctionator for prices", 1, 1, 1)
							else
								GameTooltip:AddLine(string.format(L"Current Price: %s", SafeGetMoneyString(cheapestPrice, true)), 1, 1, 1)
							end
						end
					end
					GameTooltip:Show()
				end)
			end
			icon.root:SetScript("OnLeave", function()
				GameTooltip:Hide()
			end)
			table.insert(SummaryFrame.summaryMaterialsIcons, icon)
			colIndex = colIndex + 1
			xOffset = xOffset + iconSize + spacing
		end
		local actualRows = rowIndex
		local contentHeight = actualRows * (iconSize + spacing)
		layout:SetHeight(contentHeight)
		container:SetHeight(contentHeight + 10)
		container:Show()
	else
		SummaryFrame.materialsContainer:Hide()
		if SummaryFrame.materialsContainer.moreText then
			SummaryFrame.materialsContainer.moreText:Hide()
		end
	end
	if AuctionHouseFrame and AuctionHouseFrame:IsShown() and not state.lastMaterialNeedsSnapshot then
		state.lastMaterialNeedsSnapshot = CopyNeeds(SummaryFrame.currentMaterialNeeds)
	end
	return true
end
local function ShowSummaryWindow()
	if not SummaryFrame then return false end
	local pos = DFCN_PatronOffersDB and DFCN_PatronOffersDB.summaryFramePosition
	local success = false
	if pos and type(pos) == "table" then
		local point, relativeToName, relativePoint, xOfs, yOfs = unpack(pos)
		local relativeTo = UIParent
		if type(relativeToName) == "string" then
			local frame = _G[relativeToName]
			if frame and frame.GetObjectType and frame:GetObjectType() == "Frame" then
				relativeTo = frame
			end
		end
		if point == "LEFT" and relativePoint == "LEFT" and xOfs < 0 then
			xOfs = 0
		end
		SummaryFrame:ClearAllPoints()
		success = pcall(SummaryFrame.SetPoint, SummaryFrame, point, relativeTo, relativePoint, xOfs, yOfs)
	end
	if not success then
		SummaryFrame:ClearAllPoints()
		SummaryFrame:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0)
	end
	if T.UpdateSummaryWindow() then
		if scrollBar then scrollBar:SetValue(0) end
		if SummaryFrame.lockBtn then
			if DFCN_PatronOffersDB.summaryFrameLocked then
				SummaryFrame.lockBtn.text:SetTextColor(1, 0.2, 0.2)
				SummaryFrame.lockBtn.text:SetText("L")
			else
				SummaryFrame.lockBtn.text:SetTextColor(0.2, 1, 0.2)
				SummaryFrame.lockBtn.text:SetText("U")
			end
		end
		SummaryFrame:Show()
		return true
	else
		SummaryFrame:Hide()
		SummaryFrame.materialsContainer:Hide()
		return false
	end
end
function ui.cycleSortOrder(column, reverse)
	local current, asc = ui.sortBy, ui.sortAsc
	if current ~= column then
		ui.sortBy = column
		ui.sortAsc = not reverse
	elseif asc ~= reverse then
		ui.sortAsc = reverse
	else
		ui.sortBy = nil
	end
	if column == 2 then
		if ui.sortBy == column then
			DFCN_PatronOffersDB.profitSortAsc = ui.sortAsc
		else
			DFCN_PatronOffersDB.profitSortAsc = nil
		end
	end
	local arrow = ui.sortArrow
	if arrow then
		if ui.sortBy then
			local header = ui.headers[ui.sortBy]
			arrow:SetParent(header)
			arrow:ClearAllPoints()
			arrow:SetPoint("LEFT", header:GetFontString(), "RIGHT", 3, 0)
			arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
		arrow:SetShown(ui.sortBy ~= nil)
	end
	local sortActive = ui.sortBy ~= nil
	if craftHeader.arrow then
		craftHeader.arrow:SetShown(ui.sortBy == 1)
		if sortActive then
			craftHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
	end
	if costHeader.arrow then
		costHeader.arrow:SetShown(ui.sortBy == 2)
		if sortActive then
			costHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 0 or 1, ui.sortAsc and 1 or 0)
		end
	end
	if rewardHeader.arrow then
		rewardHeader.arrow:SetShown(ui.sortBy == 3)
		if sortActive then
			rewardHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 0 or 1, ui.sortAsc and 1 or 0)
		end
	end
	renderOrderList(ui.orderList, "sort")
	if SummaryFrame and SummaryFrame:IsShown() then
		T.UpdateSummaryWindow()
	end
end
SummaryFrame:RegisterEvent("BAG_UPDATE_DELAYED")
SummaryFrame:RegisterEvent("AUCTION_HOUSE_THROTTLED_SYSTEM_READY")
SummaryFrame:RegisterEvent("ITEM_LOCK_CHANGED")
SummaryFrame:SetScript("OnEvent", function(self, event, ...)
	if event == "BAG_UPDATE_DELAYED" or event == "ITEM_LOCK_CHANGED" then
		if event == "BAG_UPDATE_DELAYED" and self:IsShown() then
			T.UpdateSummaryWindow()
		end
		if not DFCN_PatronOffersDB.autoOpenRewardItems then return end
		if self.autoUseTimer then
			self.autoUseTimer:Cancel()
			self.autoUseTimer = nil
		end
		if not self.autoUseHasTarget then
			local hasChest = false
			for _, chestID in ipairs(AUTO_OPEN_CHEST_ITEM_IDS) do
				local count = C_Item.GetItemCount(chestID, false, false, false, false) or 0
				if issecretvalue(count) then count = 0 end
				if count > 0 then
					hasChest = true
					break
				end
			end
			if not hasChest then
				return
			end
			self.autoUseHasTarget = true
		end
		local function TryAutoUse()
			if not DFCN_PatronOffersDB.autoOpenRewardItems then return end
			if SpellCanTargetItem() then
				if not self.autoUseRetryTimer then
					self.autoUseRetryTimer = C_Timer.NewTimer(1, function()
						self.autoUseRetryTimer = nil
						TryAutoUse()
					end)
				end
				return
			end
			if self.autoUseRetryTimer then
				self.autoUseRetryTimer:Cancel()
				self.autoUseRetryTimer = nil
			end
			if self.autoUseWaitBag then
				local waitInfo = C_Container.GetContainerItemInfo(self.autoUseWaitBag, self.autoUseWaitSlot)
				local waitMatch
				if waitInfo then
					local waitItemID = waitInfo.itemID
					if issecretvalue(waitItemID) then
						waitMatch = true
					else
						waitMatch = waitItemID == self.autoUseWaitItemID
					end
				end
				if waitMatch then
					self.autoUseWaitPolls = (self.autoUseWaitPolls or 0) + 1
					if self.autoUseWaitPolls <= 40 and not self.autoUseTimer then
						self.autoUseTimer = C_Timer.NewTimer(0.2, function()
							self.autoUseTimer = nil
							TryAutoUse()
						end)
					end
					return
				end
				self.autoUseWaitBag = nil
			end
			local autoUseItems = AUTO_OPEN_CHEST_ITEM_IDS
			local now = GetTime()
			if self.lastAutoUseTime then
				local autoUseGap = now - self.lastAutoUseTime
				if autoUseGap <= 0.2 then
					if not self.autoUseTimer then
						self.autoUseTimer = C_Timer.NewTimer(0.2 - autoUseGap, function()
							self.autoUseTimer = nil
							TryAutoUse()
						end)
					end
					return
				end
			end
			local hasLockedItem = false
			for checkBag = 0, NUM_BAG_SLOTS do
				for checkSlot = 1, C_Container.GetContainerNumSlots(checkBag) do
					local itemInfo = C_Container.GetContainerItemInfo(checkBag, checkSlot)
					if itemInfo then
						local itemLocked = itemInfo.isLocked
						if issecretvalue(itemLocked) or itemLocked then
							hasLockedItem = true
							break
						end
					end
				end
				if hasLockedItem then break end
			end
			if hasLockedItem then
				self.autoUseLockPolls = (self.autoUseLockPolls or 0) + 1
				if self.autoUseLockPolls <= 20 and not self.autoUseTimer then
					self.autoUseTimer = C_Timer.NewTimer(0.25, function()
						self.autoUseTimer = nil
						TryAutoUse()
					end)
				end
				return
			end
			self.autoUseLockPolls = nil
			local inInstance = IsInInstance()
			if not inInstance then
				local used = false
				local foundTarget = false
				for bag = 0, NUM_BAG_SLOTS do
					for slot = 1, C_Container.GetContainerNumSlots(bag) do
						local itemID = C_Container.GetContainerItemID(bag, slot)
						local itemIDSecret = itemID and issecretvalue(itemID)
						for _, targetID in ipairs(autoUseItems) do
							if not itemIDSecret and itemID == targetID then
								foundTarget = true
								if InCombatLockdown() then break end
								local hasFreeSlot = false
								for checkBag = 0, NUM_BAG_SLOTS do
									local freeSlots = C_Container.GetContainerNumFreeSlots(checkBag)
									if freeSlots and not issecretvalue(freeSlots) and freeSlots > 0 then
										hasFreeSlot = true
										break
									end
								end
								local itemLink = select(2, C_Item.GetItemInfo(targetID)) or ('|Hitem:' .. targetID .. '|h' .. L'[Item]' .. '|h')
								local iconPath = select(10, C_Item.GetItemInfo(targetID))
								local itemIconTag = iconPath and ("|T" .. iconPath .. ":14:14|t") or ""
								if hasFreeSlot then
									if (not C_Bank or not C_Bank.AreAnyBankTypesViewable())
										and (not GuildBankFrame or not GuildBankFrame:IsVisible())
										and not MerchantFrame:IsVisible() then
										C_Container.UseContainerItem(bag, slot)
										self.autoUseWaitBag = bag
										self.autoUseWaitSlot = slot
										self.autoUseWaitItemID = targetID
										self.autoUseWaitPolls = 0
										SilentPrint(L"Msg_OpenRewardItem" .. itemIconTag .. itemLink)
									end
								else
									SilentPrint(L"Msg_BagFull" .. itemIconTag .. itemLink)
								end
								self.lastAutoUseTime = now
								used = true
								break
							end
						end
						if used then break end
					end
					if used then break end
				end
				if not foundTarget then
					self.autoUseHasTarget = false
				end
			end
		end
		self.autoUseLockPolls = nil
		self.autoUseTimer = C_Timer.NewTimer(self.autoUseWaitBag and 0.2 or 1, function()
			self.autoUseTimer = nil
			TryAutoUse()
		end)
	elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
		ahReadySince = GetTime()
		if reselectTimer then
			reselectTimer:Cancel()
		end
		reselectTimer = C_Timer.NewTimer(1.1, function()
			reselectTimer = nil
			if not (SummaryFrame and SummaryFrame:IsShown()) then return end
			local isFirstSnapshot = not state.lastMaterialNeedsSnapshot
			local backup = ui.fullOrderBackup
			local function RefreshOrderOptimalMix(order)
				if not order or not order.recipeSchematic or not order.recipeInfo then return end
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
			end
			if not backup or #backup == 0 then
				if ui.orderList then
					for _, order in ipairs(ui.orderList) do
						if order.recipeSchematic then
							RefreshOrderOptimalMix(order)
							local cost, hasUnknown = CalculateReagentsTotal(order.recipeSchematic)
							order.craftingCost = cost
							order.hasUnknownCost = hasUnknown
							if order.rewardTotalValue then
								order.profit = order.rewardTotalValue - cost
							end
							if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and ((order.optimalMix and order.optimalMix.finishingItemID) or (order.ignorePriceDiffConcentrationCost ~= nil
								and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0))) then
								local newCost
								if order.optimalMix then
									newCost = order.optimalMix.cost
								else
									newCost = 0
									for _, slot in ipairs(order.recipeSchematic.reagentSlotSchematics) do
										if slot.required and not slot.cover and slot.reagents then
											local best = GetBestDisplayReagent(slot.reagents, order)
											if best and best.itemID then
												local p = CalculateItemValue(best.itemID) or 0
												newCost = newCost + p * slot.quantityRequired
											end
										end
									end
								end
								order.craftingCost = newCost
								order.hasUnknownCost = false
								if order.rewardTotalValue then
									order.profit = order.rewardTotalValue - newCost
								end
							end
						end
					end
					T.UpdateSummaryWindow()
				end
			else
				for _, order in ipairs(backup) do
					local gold = (order.tipAmount or 0) - (order.consortiumCut or 0)
					order.rewardTotalValue = gold + CalculateOrderRewardValue(order)
					if order.recipeSchematic then
						RefreshOrderOptimalMix(order)
						local cost, hasUnknown = CalculateReagentsTotal(order.recipeSchematic)
						order.craftingCost = cost
						order.hasUnknownCost = hasUnknown
						if order.rewardTotalValue then
							order.profit = order.rewardTotalValue - cost
						end
						if DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and ((order.optimalMix and order.optimalMix.finishingItemID) or (order.ignorePriceDiffConcentrationCost ~= nil
							and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0))) then
							local newCost
							if order.optimalMix then
								newCost = order.optimalMix.cost
							else
								newCost = 0
								for _, slot in ipairs(order.recipeSchematic.reagentSlotSchematics) do
									if slot.required and not slot.cover and slot.reagents then
										local best = GetBestDisplayReagent(slot.reagents, order)
										if best and best.itemID then
											local p = CalculateItemValue(best.itemID) or 0
											newCost = newCost + p * slot.quantityRequired
										end
									end
								end
							end
							order.craftingCost = newCost
							order.hasUnknownCost = false
							if order.rewardTotalValue then
								order.profit = order.rewardTotalValue - newCost
							end
						end
					else
						order.craftingCost, order.hasUnknownCost = 0, true
						order.profit = order.rewardTotalValue
					end
				end
				local activeFilters = ui.lastActiveFilters or DFCN_PatronOffersDB.filters
				local filterProfInfo = C_TradeSkillUI.GetBaseProfessionInfo()
				local filterProfessionID = filterProfInfo and filterProfInfo.professionID or 0
				local ignoreNeedFocus = S.IsOrderAutoConcentrationEnabled(filterProfessionID)
				local filteredOA = {}
				for _, order in ipairs(backup) do
					local learned = order.recipeInfo and order.recipeInfo.learned
					local shouldDisable = false
					if activeFilters.unlearned and not learned then
						shouldDisable = true
					end
					if activeFilters.needFocus and not ignoreNeedFocus then
						local effConc = order.concentrationCost or 0
						if not (order.optimalMix and order.optimalMix.finishingItemID) and DFCN_PatronOffersDB and DFCN_PatronOffersDB.ignorePriceDiff and order.ignorePriceDiffConcentrationCost ~= nil
							and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
							effConc = order.ignorePriceDiffConcentrationCost
						end
						if effConc > 0 then
							shouldDisable = true
						end
					end
					if activeFilters.profitBelow and order.profit and order.profit < (activeFilters.profitThreshold or 0) then
						shouldDisable = true
					end
					if not activeFilters.showFilteredOrders then
						if not shouldDisable then
							table.insert(filteredOA, order)
						end
					else
						if order.orderID then
							checkedOrders[order.orderID] = not shouldDisable
						end
						table.insert(filteredOA, order)
					end
				end
				ui.orderList = sortOrderRecords(filteredOA)
				T.UpdateSummaryWindow()
			end
			local currentNeeds = SummaryFrame.currentMaterialNeeds
			if not currentNeeds or next(currentNeeds) == nil then
				if state.lastMaterialNeedsSnapshot and next(state.lastMaterialNeedsSnapshot) ~= nil then
					local hasRealData = false
					for k in pairs(state.lastMaterialNeedsSnapshot) do
						if k ~= "_pending" then
							hasRealData = true
							break
						end
					end
					if hasRealData and DFCN_PatronOffersDB.autoShoppingSearch then
						pcall(Auctionator.API.v1.MultiSearchAdvanced, "DFCN_PatronOffers", {
							{
								searchString = "DFCN_FORCE_CLEAR",
								isExact = true,
								quantity = 1,
								categoryKey = "",
							}
						})
						SilentPrint(L"Msg_NoFilteredOrders")
					end
					state.lastMaterialNeedsSnapshot = nil
				end
				return
			end
			if DFCN_PatronOffersDB.autoShoppingSearch and isFirstSnapshot and currentNeeds and next(currentNeeds) ~= nil then
				C_Timer.After(0.2, function()
					PerformOneClickShopping()
				end)
			end
			local oldNeeds = state.lastMaterialNeedsSnapshot
			if oldNeeds then
				local needRescan = false
				for itemID, curData in pairs(currentNeeds) do
					local oldData = oldNeeds[itemID]
					local curCount = curData.count or 0
					if not oldData then
						needRescan = true
						break
					end
					local oldCount = oldData.count or 0
					if curCount > oldCount then
						needRescan = true
						break
					elseif curCount < oldCount then
						local oldPending = (oldNeeds._pending and oldNeeds._pending[itemID]) or 0
						local newPending = pendingPurchases[itemID] or 0
						if curCount + (newPending - oldPending) < oldCount then
							needRescan = true
							break
						end
					end
				end
				if not needRescan then
					for itemID, oldData in pairs(oldNeeds) do
						if type(itemID) == "number" and not currentNeeds[itemID] then
							local oldCount = oldData.count or 0
							if oldCount > 0 then
								local oldPending = (oldNeeds._pending and oldNeeds._pending[itemID]) or 0
								local newPending = pendingPurchases[itemID] or 0
								if oldCount > (newPending - oldPending) then
									needRescan = true
									break
								end
							end
						end
					end
				end
				if needRescan and DFCN_PatronOffersDB and DFCN_PatronOffersDB.autoShoppingSearch then
					SilentPrint(L"Msg_RescanTriggered")
					state.lastMaterialNeedsSnapshot = CopyNeeds(currentNeeds)
					if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
						local function tryRescan()
							if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
								if GetTime() - ahReadySince >= 1 then
									PerformOneClickShopping()
								else
									C_Timer.After(0.5, tryRescan)
								end
							end
						end
						C_Timer.After(0.3, tryRescan)
					end
				else
					state.lastMaterialNeedsSnapshot = CopyNeeds(currentNeeds)
				end
			else
				state.lastMaterialNeedsSnapshot = CopyNeeds(currentNeeds)
			end
		end)
		if AuctionatorShoppingFrame and AuctionatorShoppingFrame:IsShown() then
			C_Timer.After(0, function()
				if ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage:IsShown() then
					local recipeList = ProfessionsFrame.CraftingPage.RecipeList
					if recipeList then
						local searchBox = recipeList.SearchBox
						if searchBox then
							local selectedRecipeID = recipeList.previousRecipeID
							SearchBoxTemplate_ClearText(searchBox)
							if selectedRecipeID then
								C_Timer.After(0, function()
									local scrollBox = recipeList.ScrollBox
									if scrollBox then
										local foundNode = nil
										scrollBox:ForEachElementData(function(node)
											if not foundNode then
												local data = node:GetData()
												if data and data.recipeInfo and data.recipeInfo.recipeID == selectedRecipeID then
													foundNode = node
												end
											end
										end)
										if foundNode then
											local selectionBehavior = recipeList.selectionBehavior
											if selectionBehavior and selectionBehavior.SelectElementData then
												selectionBehavior:SelectElementData(foundNode)
											end
											if scrollBox.ScrollToElementData then
												scrollBox:ScrollToElementData(foundNode)
											end
										end
									end
								end)
							end
						end
					end
				end
			end)
		end
	end
end)
local function updateSummaryVisibility()
	if ui.manualSummaryOpen then
		if (not ui.orderList or #ui.orderList == 0) and state.orderListBackup then
			ui.orderList = CopyTable(state.orderListBackup)
		end
		if ui.orderList and #ui.orderList > 0 then
			ShowSummaryWindow()
		else
			if SummaryFrame then SummaryFrame:Hide() end
		end
		return
	end
	if not ui or not ui.autoShowSummary then
		if SummaryFrame then SummaryFrame:Hide() end
		return
	end
	if ProfessionsFrame:IsShown() then
		if SummaryFrame then SummaryFrame:Hide() end
		return
	end
	if (not ui or not ui.orderList or #ui.orderList == 0) and state.orderListBackup then
		ui.orderList = CopyTable(state.orderListBackup)
		if SummaryFrame and SummaryFrame:IsShown() then
			T.UpdateSummaryWindow()
		end
	end
	if not ui or not ui.orderList or #ui.orderList == 0 then
		if SummaryFrame then SummaryFrame:Hide() end
		return
	end
	ShowSummaryWindow()
end
local function setupHooks()
	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetTitle", function()
		if ui and ui.orderList and #ui.orderList > 0 then
			local success, result = pcall(CopyTable, ui.orderList)
			if success then
				state.orderListBackup = result
			else
				state.orderListBackup = nil
			end
		end
	end)
	local currentOrders = C_CraftingOrders.GetCrafterOrders()
	if currentOrders then
		local hasGuest = false
		for _, o in ipairs(currentOrders) do
			if o.orderType == 3 then hasGuest = true; break end
		end
		if not hasGuest then
			ui.orderList = {}
			ui.fullOrderBackup = {}
			SummaryFrame.currentMaterialNeeds = nil
			SummaryFrame:Hide()
		end
	end
	local professionEventFrame = CreateFrame("Frame")
	professionEventFrame:RegisterEvent("TRADE_SKILL_SHOW")
	professionEventFrame:RegisterEvent("TRADE_SKILL_CLOSE")
	professionEventFrame:SetScript("OnEvent", function(_, event)
		if event == "TRADE_SKILL_SHOW" then
			if DFCN_PatronOffersDB.autoSwitchActionBar then
				C_Timer.After(0.1, function()
					local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
					if page and page:IsShown() then
						local searchBox = page.RecipeList and page.RecipeList.SearchBox
						if searchBox and searchBox.HasText and searchBox:HasText() then
							SearchBoxTemplate_ClearText(searchBox)
						end
						local usingDefault
						if Professions and Professions.IsUsingDefaultFilters then
							usingDefault = Professions.IsUsingDefaultFilters()
						end
						if not usingDefault then
							local dropdown = page.RecipeList and page.RecipeList.FilterDropdown
							if dropdown and dropdown.ResetButton then
								dropdown.ResetButton:Click()
							end
						end
					end
				end)
			end
			C_Timer.After(0.2, function()
				local tabSystem = ProfessionsFrame and ProfessionsFrame.TabSystem
				local selectedTabID = tabSystem and tabSystem.selectedTabID
				if selectedTabID == ProfessionsFrame.craftingOrdersTabID then
					SwitchActionBarIfNeeded()
				end
			end)
		else
			updateSummaryVisibility()
			if not DFCN_PatronOffersDB.autoSwitchActionBar then return end
			if InCombatLockdown() then return end
			local tabSystem = ProfessionsFrame.TabSystem
			local tabID = ProfessionsFrame.craftingOrdersTabID
			if not tabSystem or not tabID then return end
			if tabSystem.selectedTabID == tabID then ChangeActionBarPage(1) end
		end
	end)
	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(_, orderType)
		local customerMode = (orderType == 3 and not IsModifiedClick("ALT-SHIFT-BOOM"))
		local browseFrame = ProfessionsFrame.OrdersPage.BrowseFrame
		browseFrame.OrderList:SetShown(not customerMode)
		browseFrame.SearchButton:SetShown(not customerMode)
		browseFrame.FavoritesSearchButton:SetShown(not customerMode)
		if customerMode then
			SwitchActionBarIfNeeded()
		end
		ui.root:SetShown(customerMode)
		if not customerMode then
			updateSummaryVisibility()
		elseif SummaryFrame and not ui.manualSummaryOpen then
			SummaryFrame:Hide()
		end
	end)
	local publicOrdersRefreshed = false
	local function SetupPublicOrderRefresh()
		local function ScheduleRefresh(self)
			if not self or type(self.RequestOrders) ~= "function" then return end
			C_Timer.NewTimer(0, function()
				if not publicOrdersRefreshed and not InCombatLockdown() and self.orderType == 0 then
					self:RequestOrders(nil, false, false)
					publicOrdersRefreshed = true
				end
			end)
		end
		hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(self, orderType)
			if orderType == 0 then
				publicOrdersRefreshed = false
				ScheduleRefresh(self)
			else
				publicOrdersRefreshed = false
			end
		end)
		hooksecurefunc(ProfessionsFrame.OrdersPage, "SetTitle", function(self)
			if self.orderType == 0 then
				publicOrdersRefreshed = false
				ScheduleRefresh(self)
			end
		end)
	end
	EventRegistry:RegisterCallback("Professions.TransactionUpdated", UpdateOrderMultiButtonVisibility)
	local orderView = ProfessionsFrame and ProfessionsFrame.OrdersPage and ProfessionsFrame.OrdersPage.OrderView
	if orderView then
		hooksecurefunc(orderView, "SetOrder", function(self, order)
			UpdateOrderMultiButtonVisibility()
		end)
	end
	SetupPublicOrderRefresh()
end
C_Timer.After(1, function()
	setupHooks()
	C_Timer.After(3, function()
		updateSummaryVisibility()
	end)
end)
S.OpenOrderWithValidation = OpenOrderWithValidation
S.PerformOneClickShopping = PerformOneClickShopping
S.SafeViewOrder = SafeViewOrder
S.SummaryFrame = SummaryFrame
S.ShowSummaryWindow = ShowSummaryWindow
S.updateSummaryVisibility = updateSummaryVisibility