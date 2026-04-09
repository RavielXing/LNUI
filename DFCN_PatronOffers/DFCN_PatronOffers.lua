local ADDON_NAME, T = ...
local lastKnownOrderCount = 0
local EV, GameTooltip = T.Evie, T.NotGameTooltip
local function EnsureDatabaseDefaults()
	if not DFCN_PatronOffersDB then DFCN_PatronOffersDB = {} end
	local db = DFCN_PatronOffersDB

	if type(db.filters) ~= "table" then
		db.filters = {}
	end
	local f = db.filters
	if f.unlearned == nil then f.unlearned = false end
	if f.needFocus == nil then f.needFocus = false end
	if f.profitBelow == nil then f.profitBelow = false end
	if f.profitThreshold == nil then f.profitThreshold = 0 end
	if db.autoShowSummary == nil then db.autoShowSummary = false end--lnui
	if db.autoOpenRewardItems == nil then db.autoOpenRewardItems = true end
	if db.autoSwitchToCustomer == nil then db.autoSwitchToCustomer = true end
	if db.autoAdjustWithAH == nil then db.autoAdjustWithAH = false end
	if not db.specFilters then db.specFilters = {} end
	if not db.specEnabled then db.specEnabled = {} end
end

EnsureDatabaseDefaults()

local L = newproxy(true)
local ui = {syncID = 0, manualSummaryOpen = false, autoShowSummary = DFCN_PatronOffersDB.autoShowSummary, lastShownProfId = nil}
local ORDER_COLUMN_WIDTH, COST_COLUMN_WIDTH, REWARD_COLUMN_WIDTH, PATRON_COLUMN_WIDTH = 350, 110, 130, 130
local COST_COLUMN_XOFS, REWARD_COLUMN_XOFS, PATRON_COLUMN_XOFS = ORDER_COLUMN_WIDTH, ORDER_COLUMN_WIDTH + COST_COLUMN_WIDTH, ORDER_COLUMN_WIDTH + COST_COLUMN_WIDTH + REWARD_COLUMN_WIDTH
local DUMMY_SORT = {sortType = 0, reversed = false}
local QUALITY_SLOT_ATLAS = {"Professions-Slot-Frame", "Professions-Slot-Frame-Green", "Professions-Slot-Frame-Blue", "Professions-Slot-Frame-Epic", "Professions-Slot-Frame-Legendary"}
local DIFFICULTY_ATLAS = {[0] = "Professions-Icon-Skill-High", "Professions-Icon-Skill-Medium", "Professions-Icon-Skill-Low"}
local DIFFICULTY_COLOR_CODE = {[0] = DIFFICULT_DIFFICULTY_COLOR_CODE, FAIR_DIFFICULTY_COLOR_CODE, EASY_DIFFICULTY_COLOR_CODE}
local ACUITY_ITEM_ID, KNOWLEDGE_ITEMS = 210814, {
	228729, 2, 228731, 2, 228727, 2, 228733, 2, 228739, 2, 228735, 2, 228725, 2, 228737, 2,
	228738, 1, 228730, 1, 228726, 1, 228732, 1, 228724, 1, 228734, 1, 228728, 1, 228736, 1,
}
local EXPIRE_THRESHOLDS = {"|cffa0a0a0", 6 * 3600, "|cffe8e800", 3600, "|cffd84000", -math.huge}
local TL = T.L
getmetatable(L).__call = function(_, k, a)
	return TL and TL[k] or (a or k)
end
local function DeepCopy(orig)
	local orig_type = type(orig)
	local copy
	if orig_type == 'table' then
		copy = {}
		for orig_key, orig_value in next, orig, nil do
			copy[DeepCopy(orig_key)] = DeepCopy(orig_value)
		end
		setmetatable(copy, DeepCopy(getmetatable(orig)))
	else
		copy = orig
	end
	return copy
end
local orderListBackup = nil
local lastOrderSubmitTime = 0
local HAS_AUCTIONATOR = Auctionator and Auctionator.API and Auctionator.API.v1
local checkedOrders = {}

local function CalculateItemValue(itemID)
	if HAS_AUCTIONATOR then
		local vendorPrice = Auctionator.API.v1.GetVendorPriceByItemID and Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", itemID)
		if vendorPrice and vendorPrice > 0 then
			return vendorPrice
		end
		local price = Auctionator.API.v1.GetAuctionPriceByItemID(AUCTIONATOR_L_REAGENT_SEARCH, itemID)
		return price or 0
	end
	return 0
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

	if HAS_AUCTIONATOR then
		for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
			if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
				local cheapestItemID, _, cheapestQuality = GetLowestCostReagentInfo(slot.reagents)
				if cheapestItemID then
					local requiredQuantity = slot.quantityRequired
					local playerHasQuantity = GetReagentCount(cheapestItemID, cheapestQuality)
					if playerHasQuantity < requiredQuantity then
						return true
					end
				end
			end
		end
		return false
	else
		return CheckMaterialsWithoutAuctionator(orderInfo)
	end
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
		table.insert(parts, "未学")
	end
	if activeFilters.needFocus then
		table.insert(parts, "耗专")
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
		ui.summaryCraftHeader.baseText = baseText
	end
end

local lastRawOrderCount = 0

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

local function nextReagentOption(a, i)
	i = (i or 0) + 1
	local ri = a and a[i]
	if not ri then return end
	local iid, cid = ri.itemID, ri.currencyID
	local cn, cq = 0, nil

	if iid then
		local baseQuality = C_TradeSkillUI.GetItemReagentQualityByItemInfo(iid)
		local itemID = iid
		if baseQuality and baseQuality >= 1 and baseQuality <= 3 then
			itemID = iid - (baseQuality - 1) + (baseQuality - 1)
		end
		cn = C_Item.GetItemCount(itemID, true, false, true, true)
	elseif cid then
		cn = C_CurrencyInfo.GetCurrencyInfo(cid)
		cn = cn and cn.quantity or 0
	end

	return i, cn, cq, iid, cid
end

local Acquire, Release
do
	local P, C, S, umeta = {}, {}, {}, {__metatable = false}

	local function newArray()
		local r = setmetatable({}, umeta)
		return r, r
	end

	local function GetShadow(o)
		return S[o]
	end

	local function SetShadow(o, s)
		S[o], S[s] = s, o
	end

	local function ReleaseOwnedTooltip(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end

	local function Order_OnClick(self)
		ProfessionsFrame.OrdersPage:ViewOrder(GetShadow(self).orderInfo)
	end

	function C.OrderRow()
		local f, s, t = CreateFrame("Button"), {}
		f:Hide()
		f:SetSize(770, 6 + 16 + 32)
		local ib = Acquire("IconButton", f)
		ib.root:SetSize(48, 48)
		ib.root:SetPoint("TOPLEFT", 2, -2)
		s.mainIcon = ib
		f.ProductIcon = ib.root
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", ib.root, "TOPRIGHT", 4, -3)
		t:SetJustifyV("TOP")
		t:SetFont(GameFontNormal:GetFont(), 14)
		t, s.request, f.Request = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		t:SetPoint("TOPLEFT", COST_COLUMN_XOFS + 4, -18)
		t:SetTextColor(1, 1, 1)
		s.craftingCost, f.CraftingCost = t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 4, -3)
		t:SetJustifyV("TOP")
		t, s.reward, f.Reward = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -3)
		t:SetFont(t:GetFont(), 12)
		t:SetJustifyV("TOP")
		t, s.patron, f.Patron = t, t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -3 - 16)
		t:SetFont(t:GetFont(), 13)
		t, s.timeLeft, f.TimeLeft = t, t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -3 - 16 - 18)
		t:SetFont(t:GetFont(), 14)
		t:SetTextColor(1, 1, 1)
		t, s.totalReward, f.TotalReward = t, t, t
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("LEFT", ib.root, "RIGHT", 4, -18 - 16)
		t:SetText("|A:Professions-Icon-Customer:19:21:|a |cff00ff00" .. PROFESSIONS_CUSTOMER_ORDER_REAGENTS_ALL .. "|r")
		t:SetJustifyV("MIDDLE")
		t:SetHeight(16)
		s.artText = t
		local readyCheck = f:CreateTexture(nil, "OVERLAY")
		readyCheck:SetSize(22, 22)
		readyCheck:SetTexture("Interface\\Buttons\\ui-checkbox-check")
		readyCheck:SetVertexColor(0, 1, 0)
		readyCheck:Hide()
		s.materialReady = readyCheck
		f.materialReady = readyCheck
		local readyText = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		readyText:SetText("已齐备")
		readyText:SetFont(GameFontNormal:GetFont(), 14)
		readyText:SetTextColor(0, 1, 0)
		readyText:Hide()
		s.materialReadyText = readyText
		f.materialReadyText = readyText
		f.AllReagentsProvidedText = t
		t = f:CreateTexture(nil, "BACKGROUND", nil, -4)
		t:SetAllPoints()
		t:SetColorTexture(1, 1, 1, 0.025)
		s.root, s.evenBG, s.reagents, s.rewards = f, t, {}, {}
		s.reagentsW, f.Reagents = newArray()
		s.rewardsW, f.Rewards = newArray()
		f:SetHighlightAtlas("talents-pvpflyout-rowhighlight")
		f:GetHighlightTexture():SetTextureSliceMargins(100, 10, 50, 10)
		f:GetHighlightTexture():SetVertexColor(0.1, 0.6, 1)
		f:SetScript("OnClick", Order_OnClick)
		SetShadow(f, s)
		local redOverlay = f:CreateTexture(nil, "OVERLAY")
		redOverlay:SetAllPoints()
		redOverlay:SetColorTexture(1, 0, 0, 0.25)
		redOverlay:Hide()
		s.redOverlay = redOverlay
		f.redOverlay = redOverlay
		local cb = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
		cb:SetSize(30, 30)
		cb:SetPoint("RIGHT", f, "RIGHT", -10, 0)
		cb:SetScript("OnClick", function(self)
			local orderID = s.orderInfo and s.orderInfo.orderID
			if orderID then
				checkedOrders[orderID] = self:GetChecked()
				local parentRow = self:GetParent()
				local shadow = GetShadow(parentRow)
				if shadow and shadow.redOverlay then
					shadow.redOverlay:SetShown(not self:GetChecked())
				end
				if ui.manualSummaryOpen then
					if ui.updateFilterAndResync then
						ui.updateFilterAndResync()
					end
				end
			end
		end)
		cb:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText("|cFFFF0000取消选择|r\n\n该订单不在购物助手显示\n/dfpo auto全自宏不会处理", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cb:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		s.checkbox = cb
		f.checkbox = cb
		return f
	end

	local function Icon_OnEnter(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", -self:GetWidth(), -14)
		local s, o = GetShadow(self), ""
		if s.item then
			GameTooltip:SetHyperlink(type(s.item) == "number" and "item:" .. s.item or s.item)
		elseif s.currency then
			GameTooltip:SetCurrencyByID(s.currency)
		end
		for _, cn, cq in nextReagentOption, s.altReagents do
			if cn > 0 then
				o = (o ~= "" and o .. " / " or "") .. cn .. (cq or "")
			end
		end
		if o ~= "" or s.extraText then
			GameTooltip:AddLine(" ")
		end
		if o ~= "" then
			GameTooltip:AddLine(NORMAL_FONT_COLOR_CODE .. L"Available:" .. "|r " .. HIGHLIGHT_FONT_COLOR_CODE .. o, 1, 1, 1)
		end
		if s.extraText then
			local nc = NORMAL_FONT_COLOR
			GameTooltip:AddLine(s.extraText, nc.r, nc.g, nc.b, 1)
		end
		GameTooltip:Show()
	end

	function C.IconButton()
		local f, s, t = CreateFrame("Frame"), {}
		f:SetSize(32, 32)
		f:Hide()
		t = f:CreateTexture(nil, "ARTWORK")
		t:SetAllPoints()
		t:SetTexture("Interface/Icons/Temp")
		s.icon = t
		f.icon = t

		t = f:CreateFontString(nil, "ARTWORK", "NumberFontNormal")
		t:SetJustifyH("RIGHT")
		t:SetPoint("BOTTOMRIGHT", -2, 2)
		s.count = t
		f.count = t

		t = f:CreateTexture(nil, "ARTWORK", nil, 2)
		t:SetAllPoints()
		t:SetAtlas("Professions-Slot-Frame")
		s.border = t
		f.border = t

		t = f:CreateMaskTexture()
		t:SetTexture("Interface/FrameGeneral/UIFrameIconMask")
		t:SetAllPoints(s.icon)
		s.icon:AddMaskTexture(t)
		f.mask = t

		s.root = f
		f:SetPropagateMouseMotion(true)
		f:SetPropagateMouseClicks(true)
		f:SetScript("OnEnter", Icon_OnEnter)
		f:SetScript("OnLeave", ReleaseOwnedTooltip)
		SetShadow(f, s)
		return f
	end

	local function ColumnHeader_OnClick(self, b)
		ui.cycleSortOrder(self:GetID(), b == "RightButton")
	end

	function C.RootUI()
		local root, h, t = CreateFrame("Frame", "PatronOffersRoot", ProfessionsFrame.OrdersPage.BrowseFrame), {}
		root:SetSize(800, 542.5)
		root:Hide()
		t = root:CreateTexture(nil, "BACKGROUND")
		t:SetPoint("TOPLEFT", 3, -0.5)
		t:SetPoint("BOTTOMRIGHT", -4, 0)
		t:SetAtlas("auctionhouse-background-index", false)

		local btn = CreateFrame("Button", nil, root)
		btn:SetPoint("TOPRIGHT", root:GetParent(), "TOPRIGHT", -50, -50)
		btn:SetSize(225, 36)
		btn:SetHitRectInsets(4, 4, 4, 4)

		local bgTex = btn:CreateTexture(nil, "BACKGROUND")
		bgTex:SetAtlas("CraftingOrder-RemainingOrders-Frame", true)
		bgTex:SetTextureSliceMargins(8, 8, 8, 8)
		bgTex:SetAllPoints()

		ui.version = btn

		local fontPath, _, fontFlags = GameFontNormal:GetFont()

		local fsTitle = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		fsTitle:SetFont(fontPath, 14, fontFlags)
		fsTitle:SetPoint("TOP", btn, "TOP", 0, -5)
		fsTitle:SetTextColor(0.6, 0.6, 0.6)

		local fsSub = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		fsSub:SetFont(fontPath, 12, fontFlags)
		fsSub:SetPoint("TOP", fsTitle, "BOTTOM", 0, -2)
		fsSub:SetTextColor(1, 1, 1)

		btn.fsTitle = fsTitle
		btn.fsSub = fsSub

		local function GetDataFreshness()
			local cbUnlearned, cbNeedFocus, cbProfitBelow, editBox
			if not HAS_AUCTIONATOR then return nil end
			local itemID = 2770
			local age = Auctionator.API.v1.GetAuctionAgeByItemID("DFCN_PatronOffers", itemID)
			if age then
				local days = math.floor(age + 0.5)
				if days == 0 then return "今天"
				elseif days == 1 then return "1天前"
				else return days .. "天前" end
			else
				return "无数据，请先扫描"
			end
		end

		local function GetColoredFreshness(freshness)
			if freshness == "今天" then
				return "|cFF00FF00" .. freshness .. "|r"
			elseif freshness:find("无数据") then
				return "|cFFFF0000" .. freshness .. "|r"
			else
				local days = tonumber(freshness:match("^(%d+)天前"))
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

		if HAS_AUCTIONATOR then
			fsTitle:SetText("|cffa0a0a0价格数据来源: |cFF00BFFFAuctionator|r")
			local freshness = GetDataFreshness()
			local coloredFreshness = GetColoredFreshness(freshness)
			fsSub:SetText("|cffa0a0a0拍卖行扫描时间: |r" .. coloredFreshness)
		else
			fsSub:SetText("")
			fsTitle:ClearAllPoints()
			fsTitle:SetPoint("CENTER", btn, "CENTER", 0, 0)
			fsTitle:SetText("|cffa0a0a0价格数据来源:|cFFFF0000未安装Auctionator|r")
		end

		if HAS_AUCTIONATOR then
			root:SetScript("OnShow", function()
				local freshness = GetDataFreshness()
				local coloredFreshness = GetColoredFreshness(freshness)
				btn.fsSub:SetText("|cffa0a0a0拍卖行扫描时间: |r" .. coloredFreshness)
			end)
		end

		local filterDropdownButton = CreateFrame("Button", nil, ui.version:GetParent(), "BackdropTemplate")
		filterDropdownButton:SetSize(180, 25)
		filterDropdownButton:SetPoint("TOPLEFT", ui.version, "TOPLEFT", 0, 25)

		filterDropdownButton:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
		filterDropdownButton:SetBackdropColor(0.1, 0.1, 0.1, 0.9)
		filterDropdownButton:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

		local buttonText = filterDropdownButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		buttonText:SetFont(GameFontNormal:GetFont(), 12)
		buttonText:SetPoint("LEFT", 8, 0)
		buttonText:SetText("客人订单过滤 | 插件设置")
		filterDropdownButton.text = buttonText

		local arrow = filterDropdownButton:CreateTexture(nil, "OVERLAY")
		arrow:SetPoint("RIGHT", -8, 0)
		arrow:SetSize(12, 12)
		arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
		arrow:SetTexCoord(0, 1, 0, 1)

		filterDropdownButton:SetScript("OnEnter", function()
			filterDropdownButton:SetBackdropColor(0.2, 0.2, 0.2, 0.9)
			filterDropdownButton:SetBackdropBorderColor(1, 1, 1, 1)
		end)
		filterDropdownButton:SetScript("OnLeave", function()
			filterDropdownButton:SetBackdropColor(0.1, 0.1, 0.1, 0.9)
			filterDropdownButton:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
		end)

		filterDropdownButton:SetScript("OnClick", function()
			updateFilterAndResync()
			if filterDropdownPanel:IsShown() then
				filterDropdownPanel:Hide()
			else
				filterDropdownPanel:Show()
			end
		end)

		local filterDropdownPanel = CreateFrame("Frame", nil, ui.version:GetParent(), "BackdropTemplate")
		filterDropdownPanel:SetSize(240, 235)
		filterDropdownPanel:SetPoint("TOPLEFT", filterDropdownButton, "BOTTOMLEFT", 0, -2)
		filterDropdownPanel:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
		filterDropdownPanel:SetBackdropColor(0, 0, 0, 0.9)
		filterDropdownPanel:EnableMouse(true)
		filterDropdownPanel:SetFrameStrata("DIALOG")
		filterDropdownPanel:Hide()

		filterDropdownPanel:RegisterEvent("GLOBAL_MOUSE_DOWN")
		filterDropdownPanel:SetScript("OnEvent", function(self, event, button)
			if event == "GLOBAL_MOUSE_DOWN" and self:IsShown() then
				if not self:IsMouseOver(0,0,0,0) and not filterDropdownButton:IsMouseOver(0,0,0,0) then
					self:Hide()
				end
			end
		end)

		local function updateFilterAndResync()
			if not DFCN_PatronOffersDB.filters then DFCN_PatronOffersDB.filters = {} end
			if DFCN_PatronOffersDB.filters.profitThreshold == nil then DFCN_PatronOffersDB.filters.profitThreshold = 0 end

			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0 
			local enablePerSpec = (DFCN_PatronOffersDB.specEnabled or {})[professionID] or false
			if ui.cbPerSpec then
				local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
				local profID = profInfo and profInfo.professionID or 0
				local profName = profInfo and profInfo.professionName or ""

				if profID == 0 or profName == "" then
					ui.cbPerSpec.text:SetText("|cff888888(未打开专业)|r 启用独立过滤")
					ui.cbPerSpec:SetEnabled(false)
					ui.cbPerSpec:SetChecked(false)
				else
					ui.cbPerSpec.text:SetText(" |cff00ff00" .. profName .. "|r 启用独立过滤")
					ui.cbPerSpec:SetEnabled(true)
					ui.cbPerSpec:SetChecked(enablePerSpec)
				end
			end

			local activeFilters
			if enablePerSpec then
				if not DFCN_PatronOffersDB.specFilters then
					DFCN_PatronOffersDB.specFilters = {}
				end
				if not DFCN_PatronOffersDB.specFilters[professionID] then
					DFCN_PatronOffersDB.specFilters[professionID] = {}
				end
				activeFilters = DFCN_PatronOffersDB.specFilters[professionID]
				if activeFilters.unlearned == nil then activeFilters.unlearned = false end
				if activeFilters.needFocus == nil then activeFilters.needFocus = false end
				if activeFilters.profitBelow == nil then activeFilters.profitBelow = false end
				if activeFilters.profitThreshold == nil then activeFilters.profitThreshold = 0 end
			else
				activeFilters = DFCN_PatronOffersDB.filters
			end

			if cbUnlearned then cbUnlearned:SetChecked(activeFilters.unlearned) end
			if cbNeedFocus then cbNeedFocus:SetChecked(activeFilters.needFocus) end
			if cbProfitBelow then cbProfitBelow:SetChecked(activeFilters.profitBelow) end
			if ui.editBox then ui.editBox:SetText(tostring((activeFilters.profitThreshold or 0) / 10000)) end

			if ui.cbAutoOpenReward then
				ui.cbAutoOpenReward:SetChecked(DFCN_PatronOffersDB.autoOpenRewardItems)
				ui.cbAutoOpenReward:SetScript("OnClick", function(self)
					DFCN_PatronOffersDB.autoOpenRewardItems = self:GetChecked()
				end)
			end

			if ui.cbAutoSwitchToCustomer then
				ui.cbAutoSwitchToCustomer:SetChecked(DFCN_PatronOffersDB.autoSwitchToCustomer)
			end

			if ui.autoShowCheckbox then
				ui.autoShowCheckbox:SetChecked(DFCN_PatronOffersDB.autoShowSummary)
				ui.autoShowSummary = DFCN_PatronOffersDB.autoShowSummary
			end

			if filterDropdownButton and filterDropdownButton.text then
				local hasFilter = activeFilters.unlearned or activeFilters.needFocus or activeFilters.profitBelow
				filterDropdownButton.text:SetTextColor(hasFilter and 1 or 1, hasFilter and 0 or 1, hasFilter and 0 or 1)
			end

			if ui.cbAutoAdjustWithAH then
				ui.cbAutoAdjustWithAH:SetChecked(DFCN_PatronOffersDB.autoAdjustWithAH)
			end


			local function saveFilterValue(checkbox, key)
			local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local pid = profInfo and profInfo.professionID or 0
			local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
			local target
				if perSpec then
					if not DFCN_PatronOffersDB.specFilters[pid] then DFCN_PatronOffersDB.specFilters[pid] = {} end
					target = DFCN_PatronOffersDB.specFilters[pid]
				else
					target = DFCN_PatronOffersDB.filters
				end
				target[key] = checkbox:GetChecked()
				updateFilterAndResync()
			end

			if cbUnlearned then
				cbUnlearned:SetScript("OnClick", function(self) saveFilterValue(self, "unlearned") end)
			end
			if cbNeedFocus then
				cbNeedFocus:SetScript("OnClick", function(self) saveFilterValue(self, "needFocus") end)
			end
			if cbProfitBelow then
				cbProfitBelow:SetScript("OnClick", function(self) saveFilterValue(self, "profitBelow") end)
			end

			if ui.editBox then
				ui.editBox:SetScript("OnEnterPressed", function(self)
					local val = tonumber(self:GetText()) or 0
					local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
					local pid = profInfo and profInfo.professionID or 0
					local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
					local target
					if perSpec then
						if not DFCN_PatronOffersDB.specFilters[pid] then DFCN_PatronOffersDB.specFilters[pid] = {} end
						target = DFCN_PatronOffersDB.specFilters[pid]
					else
						target = DFCN_PatronOffersDB.filters
					end
					target.profitThreshold = val * 10000
					self:ClearFocus()
					updateFilterAndResync()
				end)
				ui.editBox:SetScript("OnEscapePressed", function(self)
					local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
					local pid = profInfo and profInfo.professionID or 0
					local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
					local active
					if perSpec then
						active = DFCN_PatronOffersDB.specFilters[pid] or {}
					else
						active = DFCN_PatronOffersDB.filters
					end
					self:SetText(tostring((active.profitThreshold or 0) / 10000))
					self:ClearFocus()
				end)
				ui.editBox:SetScript("OnEditFocusLost", function(self)
					local val = tonumber(self:GetText()) or 0
					local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
					local pid = profInfo and profInfo.professionID or 0
					local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
					local target
					if perSpec then
						if not DFCN_PatronOffersDB.specFilters[pid] then DFCN_PatronOffersDB.specFilters[pid] = {} end
						target = DFCN_PatronOffersDB.specFilters[pid]
					else
						target = DFCN_PatronOffersDB.filters
					end
					target.profitThreshold = val * 10000
					updateFilterAndResync()
				end)
			end

			RefreshHeaderFilterTexts(activeFilters)

			if ui.root and ui.root:IsVisible() then
				ui.forceResync = "filter-changed"
			else
				syncOrderList("filter-changed")
			end
		end

		cbUnlearned = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbUnlearned:SetPoint("TOPLEFT", 8, -8)
		cbUnlearned:SetSize(22, 22)
		cbUnlearned.text = cbUnlearned:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbUnlearned.text:SetPoint("LEFT", cbUnlearned, "RIGHT", 0, 0)
		cbUnlearned.text:SetText("隐藏：未学习配方的订单")
		cbUnlearned:SetChecked(DFCN_PatronOffersDB.filters.unlearned)
		cbUnlearned:SetScript("OnClick", function(self)
			if not DFCN_PatronOffersDB.filters then DFCN_PatronOffersDB.filters = {} end
			DFCN_PatronOffersDB.filters.unlearned = self:GetChecked()
			updateFilterAndResync()
		end)

		cbNeedFocus = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbNeedFocus:SetPoint("TOPLEFT", cbUnlearned, "BOTTOMLEFT", 0, -4)
		cbNeedFocus:SetSize(22, 22)
		cbNeedFocus.text = cbNeedFocus:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbNeedFocus.text:SetPoint("LEFT", cbNeedFocus, "RIGHT", 0, 0)
		cbNeedFocus.text:SetText("隐藏：消耗专注的订单")
		cbNeedFocus:SetChecked(DFCN_PatronOffersDB.filters.needFocus)
		cbNeedFocus:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.filters.needFocus = self:GetChecked()
			updateFilterAndResync()
		end)

		cbProfitBelow = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbProfitBelow:SetPoint("TOPLEFT", cbNeedFocus, "BOTTOMLEFT", 0, -4)
		cbProfitBelow:SetSize(22, 22)
		cbProfitBelow.text = cbProfitBelow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbProfitBelow.text:SetPoint("LEFT", cbProfitBelow, "RIGHT", 0, 0)
		cbProfitBelow.text:SetText("隐藏：利润低于")
		cbProfitBelow:SetChecked(DFCN_PatronOffersDB.filters.profitBelow)
		cbProfitBelow:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.filters.profitBelow = self:GetChecked()
			updateFilterAndResync()
		end)

		local cbPerSpec = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbPerSpec:SetPoint("TOPLEFT", cbProfitBelow, "BOTTOMLEFT", 0, -4)
		cbPerSpec:SetSize(22, 22)
		cbPerSpec.text = cbPerSpec:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbPerSpec.text:SetPoint("LEFT", cbPerSpec, "RIGHT", 0, 0)
		cbPerSpec.text:SetText("本专业启用独立过滤")
		cbPerSpec:SetScript("OnClick", function(self)
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			if not DFCN_PatronOffersDB.specEnabled then
				DFCN_PatronOffersDB.specEnabled = {}
			end
			DFCN_PatronOffersDB.specEnabled[professionID] = self:GetChecked()
			updateFilterAndResync()
		end)
		ui.cbPerSpec = cbPerSpec

		local dividerLine = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		dividerLine:SetPoint("TOPLEFT", cbPerSpec, "BOTTOMLEFT", 15, -6)
		dividerLine:SetPoint("TOPRIGHT", filterDropdownPanel, "TOPRIGHT", -15, -6)
		dividerLine:SetHeight(1)
		dividerLine:SetColorTexture(0.2, 0.2, 0.2, 1)

		local highlight = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		highlight:SetPoint("TOPLEFT", dividerLine, "TOPLEFT", 0, 1)
		highlight:SetPoint("TOPRIGHT", dividerLine, "TOPRIGHT", 0, 1)
		highlight:SetHeight(1)
		highlight:SetColorTexture(1, 1, 1, 0.3)

		local autoShowCheckbox = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		autoShowCheckbox:SetPoint("TOPLEFT", cbPerSpec, "BOTTOMLEFT", 0, -14)
		autoShowCheckbox:SetSize(22, 22)
		autoShowCheckbox.text = autoShowCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		autoShowCheckbox.text:SetPoint("LEFT", autoShowCheckbox, "RIGHT", 0, 0)
		autoShowCheckbox.text:SetText("自动打开购物助手")
		autoShowCheckbox:SetChecked(DFCN_PatronOffersDB.autoShowSummary)
		autoShowCheckbox:SetScript("OnClick", function(self)
			local isChecked = self:GetChecked()
			ui.autoShowSummary = isChecked
			DFCN_PatronOffersDB.autoShowSummary = isChecked
			if not isChecked and SummaryFrame then
				SummaryFrame:Hide()
			end
		end)
		ui.autoShowSummary = DFCN_PatronOffersDB.autoShowSummary
		if not DFCN_PatronOffersDB.autoShowSummary and SummaryFrame and SummaryFrame:IsShown() then
			SummaryFrame:Hide()
		end
		ui.autoShowCheckbox = autoShowCheckbox

		local cbAutoSwitchToCustomer = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoSwitchToCustomer:SetPoint("TOPLEFT", autoShowCheckbox, "BOTTOMLEFT", 0, -4)
		cbAutoSwitchToCustomer:SetSize(22, 22)
		cbAutoSwitchToCustomer.text = cbAutoSwitchToCustomer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoSwitchToCustomer.text:SetPoint("LEFT", cbAutoSwitchToCustomer, "RIGHT", 0, 0)
		cbAutoSwitchToCustomer.text:SetText("自动定位到客人订单页面")
		cbAutoSwitchToCustomer:SetChecked(DFCN_PatronOffersDB.autoSwitchToCustomer)
		cbAutoSwitchToCustomer:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoSwitchToCustomer = self:GetChecked()
		end)
		ui.cbAutoSwitchToCustomer = cbAutoSwitchToCustomer

		local cbAutoOpenReward = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoOpenReward:SetPoint("TOPLEFT", cbAutoSwitchToCustomer, "BOTTOMLEFT", 0, -4)
		cbAutoOpenReward:SetSize(22, 22)
		cbAutoOpenReward.text = cbAutoOpenReward:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoOpenReward.text:SetPoint("LEFT", cbAutoOpenReward, "RIGHT", 0, 0)
		cbAutoOpenReward.text:SetText("自动开启订单奖励宝箱 |T133647:16:16|t")
		cbAutoOpenReward:SetChecked(DFCN_PatronOffersDB.autoOpenRewardItems)
		cbAutoOpenReward:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoOpenRewardItems = self:GetChecked()
		end)
		ui.cbAutoOpenReward = cbAutoOpenReward

		local cbAutoAdjustWithAH = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoAdjustWithAH:SetPoint("TOPLEFT", cbAutoOpenReward, "BOTTOMLEFT", 0, -4)
		cbAutoAdjustWithAH:SetSize(22, 22)
		cbAutoAdjustWithAH.text = cbAutoAdjustWithAH:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoAdjustWithAH.text:SetPoint("LEFT", cbAutoAdjustWithAH, "RIGHT", 0, 0)
		cbAutoAdjustWithAH.text:SetText("强制拍卖与专业面板同显")
		cbAutoAdjustWithAH:SetChecked(DFCN_PatronOffersDB.autoAdjustWithAH)
		cbAutoAdjustWithAH:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoAdjustWithAH = self:GetChecked()
		end)
		ui.cbAutoAdjustWithAH = cbAutoAdjustWithAH

		local editBox = CreateFrame("EditBox", nil, filterDropdownPanel, "InputBoxTemplate")
		editBox:SetSize(55, 20)
		editBox:SetPoint("LEFT", cbProfitBelow.text, "RIGHT", 4, 0)
		editBox:SetAutoFocus(false)
		editBox:SetNumeric(false)
		local initThreshold = (DFCN_PatronOffersDB.filters and DFCN_PatronOffersDB.filters.profitThreshold) or 0
		editBox:SetText(tostring(initThreshold / 10000))
		ui.editBox = editBox
		editBox:SetScript("OnEnterPressed", function(self)
			if not DFCN_PatronOffersDB.filters then DFCN_PatronOffersDB.filters = {} end
			local val = tonumber(self:GetText()) or 0
			DFCN_PatronOffersDB.filters.profitThreshold = val * 10000
			self:ClearFocus()
			updateFilterAndResync()
		end)
		editBox:SetScript("OnEscapePressed", function(self)
			self:SetText(tostring((DFCN_PatronOffersDB.filters and DFCN_PatronOffersDB.filters.profitThreshold or 0) / 10000))
			self:ClearFocus()
		end)
		editBox:SetScript("OnEditFocusLost", function(self)
			if not DFCN_PatronOffersDB.filters then DFCN_PatronOffersDB.filters = {} end
			local val = tonumber(self:GetText()) or 0
			DFCN_PatronOffersDB.filters.profitThreshold = val * 10000
			updateFilterAndResync()
		end)

		local goldLabel = editBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		goldLabel:SetPoint("LEFT", editBox, "RIGHT", 2, 0)
		goldLabel:SetText("G")

		ui.filterDropdownPanel = filterDropdownPanel
		ui.filterDropdownButton = filterDropdownButton

		filterDropdownButton:SetScript("OnClick", function()
			updateFilterAndResync()
			if filterDropdownPanel:IsShown() then
				filterDropdownPanel:Hide()
			else
				filterDropdownPanel:Show()
			end
		end)

		updateFilterAndResync()

		local manualOpenButton = CreateFrame("Button", nil, root)
		manualOpenButton:SetSize(35, 35)
		manualOpenButton:SetPoint("LEFT", ui.version, "RIGHT", 4, 0)
		manualOpenButton:SetPoint("CENTER", ui.version, "CENTER", 0, 0)
		manualOpenButton:SetNormalTexture("Interface\\MINIMAP\\TRACKING\\Auctioneer")
		manualOpenButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
		manualOpenButton:SetFrameLevel(manualOpenButton:GetFrameLevel() + 10)

		manualOpenButton:SetScript("OnClick", function()
			local sf = _G.PatronOffersSummary
			if sf and sf:IsShown() then
				sf:Hide()
				ui.manualSummaryOpen = false
			else
				local success = ShowSummaryWindow()
				if success then
					ui.manualSummaryOpen = true
				else
					ui.manualSummaryOpen = true
				end
			end
		end)

		manualOpenButton:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText("点击手动打开/关闭购物助手")
			GameTooltip:Show()
		end)

		manualOpenButton:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
		end)

		t = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 1)
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", 2, 19)
		t:SetSize(ORDER_COLUMN_WIDTH, 19)
		t:SetText(L"You craft/provide:")
		ui.headerBaseTexts = ui.headerBaseTexts or {}
		ui.headerBaseTexts[1] = L"You craft/provide:"
		local fs = t:GetFontString()
		fs:SetFont(fs:GetFont(), 13)
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[1] = t, t
		t = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 2)
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", COST_COLUMN_XOFS + 1, 19)
		t:SetSize(COST_COLUMN_WIDTH, 19)
		t:SetText(L"Profit:")
		fs = t:GetFontString()
		fs:SetFont(fs:GetFont(), 13)
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[2] = t, t
		t = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 3)
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 1, 19)
		t:SetSize(REWARD_COLUMN_WIDTH, 19)
		t:SetText(L"You receive:")
		fs = t:GetFontString()
		fs:SetFont(fs:GetFont(), 13)
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[3] = t, t
		t = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 4)
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 1, 19)
		t:SetSize(200, 19)
		t:SetText(L"Patron/Time/Total Reward:")
		fs = t:GetFontString()
		fs:SetFont(fs:GetFont(), 13)
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[4] = t, t
		t = root:CreateTexture(nil, "ARTWORK", nil, 5)
		t:SetAtlas("auctionhouse-ui-sortarrow", true)
		t:Hide()
		t, ui.sortArrow = CreateFrame("Frame", nil, root), t
		t:SetPoint("TOPLEFT", 4, -2)
		t:SetPoint("BOTTOMRIGHT", -20, 0)
		t:SetClipsChildren(true)
		t, ui.clip, root.View = CreateFrame("Frame", nil, t), t, t
		t:SetSize(1, 1)
		t:SetPoint("TOPLEFT")
		t:Hide()
		t, ui.origin, root.Origin = T.exUI:Create("ScrollBar", nil, root), t, t
		t:SetPoint("TOPRIGHT", -6, 0)
		t:SetPoint("BOTTOMRIGHT", -6, 0)
		t:SetWheelScrollTarget(ui.clip)
		t:SetCoverTarget(ui.clip)
		t:SetValueStep(1)
		t:SetStepsPerPage(10, 3)
		t:SetWindowRange(10)
		t:SetScript("OnValueChanged", function(_, nv)
			ui.origin:SetPoint("TOPLEFT", 0, nv * 54)
		end)
		root.ORDER_COLUMN_WIDTH, root.COST_COLUMN_WIDTH, root.REWARD_COLUMN_WIDTH, root.PATRON_COLUMN_WIDTH = ORDER_COLUMN_WIDTH, COST_COLUMN_WIDTH, REWARD_COLUMN_WIDTH, PATRON_COLUMN_WIDTH
		ui.root, ui.bar, ui.headers, ui.rows, C.RootUI = root, t, h, {}, nil
		ui.rowsW, root.Orders = newArray()
		SetShadow(root, ui)

		local headerTooltips = {
			[1] = "|cFF00FF00订单名称|r\n显示你要制作的物品\n点击按物品ID排序",
			[2] = "|cFF00FF00估算利润|r\n总收入减去材料成本\n|cFF00FF00绿赚|r|cFFFF0000红亏|r 点击可排序",
			[3] = "|cFF00FF00订单奖励|r\n可获得的金币和物品\n点击按奖励金币排序",
			[4] = "|cFF00FF00顾客/时间/总收入|r\n总收入=直接金币奖励+拍卖行可售物品金额\n点击按剩余时间排序"
		}
		for i, header in ipairs(ui.headers) do
			header:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:SetText(headerTooltips[i], nil, nil, nil, nil, true)
				GameTooltip:Show()
			end)
			header:SetScript("OnLeave", function()
				GameTooltip:Hide()
			end)
		end

		ui.updateFilterAndResync = updateFilterAndResync
		updateFilterAndResync()
		ui.ready = true
		return root
	end

	function Acquire(kind, parent)
		local pl = P[kind]
		local w = pl and next(pl) or C[kind]()
		if pl then
			pl[w] = nil
		end
		if parent then
			w:SetParent(parent)
			w:Show()
		end
		return GetShadow(w)
	end

	function Release(kind, w)
		local pl = P[kind] or {}
		P[kind], pl[w] = pl, 1
		w:Hide()
		w:ClearAllPoints()
		w:SetParent(nil)
	end
end

local MUTABLE_DATASLOT_TYPE = Enum.TradeskillSlotDataType.ModifiedReagent

local function GetCraftingReagentCount(iid)
	return C_Item.GetItemCount(iid, true, false, true, true)
end

local function cmpReagentPref(a, b)
	return (a.concPref or 0) > (b.concPref or 0)
end

local function augSchematicInfo(oi, mutReagents, tempReagent, tempPrefCache)
	local recipeInfo, orderReagents = oi.recipeInfo, oi.reagents
	local recipeID, minQuality = recipeInfo.recipeID, oi.minQuality or 0
	local schematicReagentSlots = oi.recipeSchematic.reagentSlotSchematics
	local coveredReagentSlots = {}
	for i = 1, #orderReagents do
		local r = orderReagents[i]
		r.reagent = r.reagentInfo
		coveredReagentSlots[r.slotIndex] = r.reagent
	end

	local slotSchematicByIndex = {}
	for _, rs in ipairs(schematicReagentSlots) do
		slotSchematicByIndex[rs.slotIndex] = rs
	end

	local coverMap = {}

	for i = 1, #schematicReagentSlots do
		local rs = schematicReagentSlots[i]
		local cover = coveredReagentSlots[rs.slotIndex]
		if cover then
			coverMap[rs] = cover
		end
		if rs.slotInfo then
			rs.locked, rs.lockedReason = C_TradeSkillUI.GetReagentSlotStatus(rs.slotInfo.mcrSlotID, recipeInfo.recipeID, recipeInfo.skillLineAbilityID)
		else
			rs.locked, rs.lockedReason = nil, nil
		end
	end

	if minQuality == 0 then
		return
	end

	table.wipe(mutReagents)
	for i = 1, #orderReagents do
		local r = orderReagents[i]
		local rs = slotSchematicByIndex[r.slotIndex]
		if rs and rs.dataSlotType == MUTABLE_DATASLOT_TYPE then
			mutReagents[#mutReagents + 1] = r.reagent
		end
	end

	local GetCraftingOperationInfo = C_TradeSkillUI.GetCraftingOperationInfo
	local baseCraft = minQuality > 0 and securecall(GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
	oi.concentrationCurrencyID = baseCraft and baseCraft.concentrationCurrencyID or oi.concentrationCurrencyID or nil
	if not (baseCraft and (baseCraft.craftingQuality or 0) < minQuality) then
		return
	end
	mutReagents[#mutReagents + 1] = tempReagent
	local bcQuality, bcConc = baseCraft.craftingQuality or 0, baseCraft.concentrationCost
	local bcSkill, bcDifficulty = baseCraft.bonusSkill, baseCraft.bonusDifficulty

	local function checkConcentrationCost(onlyAvailableReagents, useBestReagents, minQuality, recipeID, schematicReagentSlots, mutReagents, lowerCost)
		if lowerCost == 0 then
			return 0
		end
		local oldMutReagentCount = #mutReagents
		local nextMutReagent = oldMutReagentCount + 1
		for i = 1, #schematicReagentSlots do
			local rs = schematicReagentSlots[i]
			local ra, isReq = rs.reagents, rs.required
			local rn1, reqQuant = #ra + 1, rs.quantityRequired
			local fillSlot = (not coverMap[rs] and not rs.locked and rs.dataSlotType == MUTABLE_DATASLOT_TYPE and (isReq or useBestReagents))
			for j = 1, fillSlot and rn1 - 1 or 0 do
				local rj = ra[useBestReagents and j or (rn1 - j)]
				local aq = (isReq or rj.concPref > 0) and (onlyAvailableReagents and GetCraftingReagentCount(rj.itemID) or reqQuant) or 0
				if aq > 0 then
					local uq = aq > reqQuant and reqQuant or aq
					local mr = {itemID = rj.itemID, dataSlotIndex = rs.dataSlotIndex, quantity = uq}
					mutReagents[nextMutReagent], mr.reagent = mr, mr
					nextMutReagent = nextMutReagent + 1
					reqQuant = reqQuant - uq
					if reqQuant == 0 then
						break
					end
				end
			end
		end
		local ci = securecall(GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
		for i = #mutReagents, oldMutReagentCount + 1, -1 do
			mutReagents[i] = nil
		end
		if not ci or (ci.craftingQuality + 1) < minQuality then
			return math.huge
		elseif ci.craftingQuality >= minQuality then
			return 0
		end
		return ci.concentrationCost
	end

	for i = 1, #schematicReagentSlots do
		local rs = schematicReagentSlots[i]
		if not coverMap[rs] and not rs.locked and rs.dataSlotType == MUTABLE_DATASLOT_TYPE then
			tempReagent.dataSlotIndex = rs.dataSlotIndex
			tempReagent.quantity = rs.quantityRequired
			for j = 1, #rs.reagents do
				local rj = rs.reagents[j]
				local itemID = rj.itemID
				local cachedConcPref = tempPrefCache[itemID]
				if itemID and not cachedConcPref then
					tempReagent.itemID = itemID
					local pref, ci = 0, securecall(GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
					if ci then
						cachedConcPref = (ci.bonusSkill - bcSkill) - (ci.bonusDifficulty - bcDifficulty)
						if pref == 0 and (ci.craftingQuality or 0) == bcQuality then
							cachedConcPref = (bcConc - ci.concentrationCost)
						end
						tempPrefCache[itemID] = cachedConcPref
					end
				end
				rj.concPref = cachedConcPref or 0
			end
			table.sort(rs.reagents, cmpReagentPref)
		end
	end
	mutReagents[#mutReagents] = nil
	oi.lameConcentrationCost = checkConcentrationCost(true, false, minQuality, recipeID, schematicReagentSlots, mutReagents)
	oi.goodConcentrationCost = checkConcentrationCost(true, true, minQuality, recipeID, schematicReagentSlots, mutReagents, oi.lameConcentrationCost)
	oi.bestConcentrationCost = checkConcentrationCost(false, true, minQuality, recipeID, schematicReagentSlots, mutReagents, oi.goodConcentrationCost)
end

local function releaseIconButtons(a, a2, ni)
	for i = #a, ni, -1 do
		a[i], a2[i] = Release("IconButton", a[i].root)
	end
end

local prepareOrders, sortOrders, mangleOrderName
do
	local function itemLink(iid)
		if iid then
			local _, link = C_Item.GetItemInfo(iid)
			return link
		end
	end

	local function nameOrder(o)
		local iid, sid = o.itemID, o.spellID
		local si, qmin = o.recipeInfo, o.minQuality or 0
		if qmin > 0 and si.qualityIDs then
			local rg, reagents = o.reagents, {}
			for i = 1, rg and #rg or 0 do
				reagents[i] = rg[i].reagent
			end
			local oi = C_TradeSkillUI.GetRecipeOutputItemData(sid, reagents, nil, si.qualityIDs[qmin], nil)
			local it = oi and (oi.hyperlink or itemLink(oi.itemID))
			if it then
				o.productItem = it
				return it
			end
		end
		local qiid = qmin == 0 and iid or qmin and si.qualityItemIDs and si.qualityItemIDs[qmin] or iid
		if qiid then
			o.productItem = qiid
			return itemLink(qiid)
		end
	end

	function mangleOrderName(o)
		local bad, nn = false, nameOrder(o)
		if ((nn or "") == "" or nn:match("|h%[ |A")) and o.spellID then
			bad, nn = true, C_Spell.GetSpellName(o.spellID)
		end

		o.requestName = ((nn or "???"):gsub("|h%[(.*)%]|h", "|h%1|h"):gsub("(|A:[^:]+:[^:|]*:[^:|]*:[^:|]*):[^:|]*", "%1:4"))
		o.badName, o.plainName = bad, C_StringUtil.StripHyperlinks(o.requestName)
	end

	local sortByFields, sortOrderData, sortBy = {"plainName", "profit", "rewardScore", "expirationTime"}

	local function cmpOrder(a, b)
		local oa, ob = sortOrderData[a], sortOrderData[b]
		local ac, bc = oa[sortBy], ob[sortBy]
		if sortBy == "profit" then
			local aUnknown = oa.hasUnknownCost
			local bUnknown = ob.hasUnknownCost
			if aUnknown and bUnknown then
			elseif aUnknown then
				return false
			elseif bUnknown then
				return true
			else
				if ac ~= bc then
					return (ac < bc) == ui.sortAsc
				end
			end
		else
			if ac ~= bc then
				return (ac < bc) == ui.sortAsc
			end
		end
		if oa.recipeInfo.learned ~= ob.recipeInfo.learned and not sortBy then
			return not ob.recipeInfo.learned
		elseif oa.rewardScore ~= ob.rewardScore then
			return oa.rewardScore > ob.rewardScore
		elseif oa.expirationTime ~= ob.expirationTime then
			return oa.expirationTime < ob.expirationTime
		end
		return a < b
	end

	function prepareOrders(oa)
		if oa and oa[1] and oa[1].orderType ~= 3 then
			return {}, true
		end

		local processedOrders = {}
		local badData = false

		for i = 1, oa and #oa or 0 do
			local orig_o = oa[i]
			local o = DeepCopy(orig_o)

			local coveredReagentSlots = {}
			local kp, ac = 0, 0

			local si = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(o.skillLineAbilityID, 2)
			if si then
				si = DeepCopy(si)
			end

			local sm = si and C_TradeSkillUI.GetRecipeSchematic(si.recipeID, false)
			if sm then
				sm = DeepCopy(sm)
			end

			o.recipeInfo = si
			o.recipeSchematic = sm

			mangleOrderName(o)

			for _, r in ipairs(o.reagents) do
				coveredReagentSlots[r.slotIndex] = r
			end

			if sm then
				for _, rs in ipairs(sm.reagentSlotSchematics) do
					rs.cover = coveredReagentSlots[rs.slotIndex]
				end
			end

			for _, reward in ipairs(o.npcOrderRewards or {}) do
				local iid = tonumber((reward.itemLink or ""):match("|Hitem:(%d+)"))
				local c = reward.count or 0
				kp = kp + (KNOWLEDGE_ITEMS[iid] or 0) * c
				ac = ac + (iid == ACUITY_ITEM_ID and c or 0)
			end

			local gold = (o.tipAmount or 0) - (o.consortiumCut or 0)
			o.rewardKnowledge = kp
			o.rewardAcuity = ac
			o.rewardScore = (kp * 1e3 + (kp == 0 and ac or 0)) * 1e9 + (kp == 0 and ac == 0 and gold or 0)
			o.goldRewardString = gold > 0 and GetMoneyString(gold, true) or ""

			local rewardTotal = gold
			for _, reward in ipairs(o.npcOrderRewards or {}) do
				local itemID = tonumber((reward.itemLink or ""):match("item:(%d+)"))
				if itemID then
					local itemValue = CalculateItemValue(itemID) * reward.count
					rewardTotal = rewardTotal + itemValue
				end
			end
			o.rewardTotalValue = rewardTotal

			o.craftingCost, o.hasUnknownCost = CalculateReagentsTotal(o.recipeSchematic)
			o.profit = o.rewardTotalValue - o.craftingCost

			local mutReagents = {}
			local tempReagent = {reagent = {}}
			local tempPrefCache = {}
			augSchematicInfo(o, mutReagents, tempReagent, tempPrefCache)

			o.concentrationCost = o.lameConcentrationCost or 0
			o.concentrationCurrencyID = o.concentrationCurrencyID

			badData = badData or #(o.npcOrderRewards or {}) == 0

			table.insert(processedOrders, o)
		end

		return processedOrders, badData
	end

	function sortOrders(oa)
		if oa and #oa > 1 then
			local ia = {}
			for i = 1, #oa do ia[i] = i end
			sortOrderData, sortBy = oa, sortByFields[ui.sortBy]
			table.sort(ia, cmpOrder)
			for i = 1, #ia do
				ia[i] = oa[ia[i]]
			end
			oa, sortOrderData = ia, nil
		end
		return oa
	end
end

local function confIconButton(ws, data, count, altReagents, extraText)
	if not ws then return end

	local w, icon, qa, _ = ws.root
	local item, cid

	if data then
		if data.currencyType then
			cid = data.currencyType
			count = data.count or count
			local ci = C_CurrencyInfo.GetBasicCurrencyInfo(cid, count)
			if ci then
				icon = ci.icon
				qa = QUALITY_SLOT_ATLAS[ci.quality or 1]
			end
		elseif data.productItem then
			item = data.productItem
		elseif data.itemLink then
			item = data.itemLink
		elseif data.itemID then
			item = data.itemID
		end

		if item then
			_, _, _, _, icon = C_Item.GetItemInfoInstant(item)
			qa = QUALITY_SLOT_ATLAS[C_Item.GetItemQualityByID(item)]
		end
	elseif cid then
		local ci = C_CurrencyInfo.GetBasicCurrencyInfo(cid, count)
		icon, qa = ci and ci.icon, QUALITY_SLOT_ATLAS[ci and ci.quality]
	end

	ws.item, ws.currency, ws.altReagents, ws.extraText = item, cid, altReagents, extraText
	w.item, w.currency = item, cid

	local n = altReagents and 0 or (count or 0)
	if altReagents then
		for _, cn in nextReagentOption, altReagents do
			n = n + cn
		end
	end

	local showCount = (count or 0) > 1 or (count and n < count)

	if ws.icon then
		ws.icon:SetTexture(icon or "Interface/Icons/Temp")
		if count and n < count then
			ws.icon:SetVertexColor(0.7, 0.7, 0.7)
		else
			ws.icon:SetVertexColor(1, 1, 1)
		end
	end

	if ws.border then
		ws.border:SetAtlas(qa or QUALITY_SLOT_ATLAS[1])
	end

	if ws.count then
		ws.count:SetText(showCount and count or "")
		if count and n < count then
			ws.count:SetTextColor(1, 0.15, 0)
		else
			ws.count:SetTextColor(1, 1, 1)
		end
	end

	w:SetScript("OnMouseDown", function(self, button)
		if button == "LeftButton" and IsShiftKeyDown() then
			if ws.item then
				local link
				if type(ws.item) == "number" then
					link = select(2, GetItemInfo(ws.item))
				else
					link = ws.item
				end
				if link then
					HandleModifiedItemClick(link)
				end
			end
		end
	end)
end

local function SecondsToTime(d)
	return d < 60 and "<" .. D_MINUTES:format(1) or _G.SecondsToTime(d, true, true)
end

local function confOrderRowPatron(i, s, notify)
	local oi = s.orderInfo
	if s.patron then
		s.patron:SetText(tostring(oi.customerName))
	end
	local d, cc = oi.expirationTime - C_CraftingOrders.GetCraftingOrderTime()
	for i = 2, #EXPIRE_THRESHOLDS, 2 do
		if d > EXPIRE_THRESHOLDS[i] then
			cc = EXPIRE_THRESHOLDS[i - 1]
			break
		end
	end
	local r, g, b = cc:match("(%x%x)(%x%x)(%x%x)$")
	local ac = tonumber(r, 16) .. ":" .. tonumber(g, 16) .. ":" .. tonumber(b, 16)
	if s.timeLeft then
		s.timeLeft:SetText(cc .. "|A:auctionhouse-icon-clock:14:14:0:0:" .. ac .. "|a " .. SecondsToTime(d))
	end
	if notify then
		EV("POFF_ORDER_TICK", s.root, i, oi.orderID)
	end
end

local function confOrderRow(s, oi, i, _cause)
	s.pendingMissingCheck = nil
	s.concIcon = nil
	local wr, orderName, rei, rs, et = s.root, oi.requestName, oi.recipeInfo, ""
	if not rei.learned then
		orderName = "|A:transmog-icon-remove:12:12:|a|cffa0a0a0 " .. orderName:gsub("|c%x%x%x%x%x%x%x%x", "")
		et = "|A:transmog-icon-remove:12:12:|a|cffe01010 " .. PROFESSIONS_CRAFTER_CANT_CLAIM_UNLEARNED
	elseif rei.firstCraft then
		rs = (rs ~= "" and rs or " ") .. "|A:Professions_Icon_FirstTimeCraft:14:12:0:1|a"
		et = "|A:Professions_Icon_FirstTimeCraft:14:10:0:1|a " .. PROFESSIONS_FIRST_CRAFT
	end
	if DIFFICULTY_ATLAS[rei.relativeDifficulty] then
		local d, sk = rei.relativeDifficulty, rei.numSkillUps
		rs = (rs ~= "" and rs or " ") .. " |A:" .. DIFFICULTY_ATLAS[d] .. ":13:14:|a"
		rs = (sk and sk > 1 and rs .. DIFFICULTY_COLOR_CODE[d] .. sk .. "|r" or rs)
	end
	s.orderInfo, wr.orderID, wr.skillLineAbilityID = oi, oi.orderID, oi.skillLineAbilityID
	if s.request then
		s.request:SetText(orderName .. rs)
	end
	if s.reward then
		s.reward:SetText(oi.goldRewardString)
	end
	if s.evenBG then
		s.evenBG:SetShown(i % 2 == 0)
	end
	confOrderRowPatron(i, s, false)

	if s.totalReward then
		if oi.rewardTotalValue then
			s.totalReward:SetText(GetMoneyString(oi.rewardTotalValue, true))
		else
			s.totalReward:SetText("")
		end
	end

	if s.mainIcon then
		confIconButton(s.mainIcon, oi, nil, nil, et)
	end

	if s.craftingCost then
		if oi.craftingCost and oi.rewardTotalValue then
			local profit = oi.rewardTotalValue - oi.craftingCost
			local profitWithoutCopper = math.floor(profit / 100) * 100
			local colorCode
			if oi.hasUnknownCost then
				colorCode = "|cFFFFA500"
				s.craftingCost:SetText(colorCode .. "未知|r")
			else
				if profit >= 0 then
					colorCode = "|cff00ff00"
					s.craftingCost:SetText(colorCode .. GetMoneyString(profitWithoutCopper, true) .. "|r")
				else
					colorCode = "|cffff0000"
					s.craftingCost:SetText(colorCode .. "-" .. GetMoneyString(math.abs(profitWithoutCopper), true) .. "|r")
				end
			end

			s.craftingCost:SetScript("OnEnter", function(self)
				if oi.hasUnknownCost then
					GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
					GameTooltip:SetText("材料成本未知，无法计算利润")
					GameTooltip:Show()
				else
					local profit = oi.rewardTotalValue - oi.craftingCost
					local totalRewardStr = GetMoneyString(oi.rewardTotalValue, true)
					local costStr = GetMoneyString(oi.craftingCost, true)
					local profitStr = GetMoneyString(math.abs(profit), true)

					GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
					GameTooltip:AddLine("成本详情")
					GameTooltip:AddLine(" ")
					GameTooltip:AddDoubleLine("总收入:", totalRewardStr, 1, 1, 1, 1, 1, 1)
					GameTooltip:AddDoubleLine("材料成本:", costStr, 1, 1, 1, 1, 1, 1)
					GameTooltip:AddLine("——————————————")
					if profit < 0 then
						GameTooltip:AddDoubleLine("估算利润:", colorCode .. "-" .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
					else
						GameTooltip:AddDoubleLine("估算利润:", colorCode .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
					end
					GameTooltip:Show()
				end
			end)

			s.craftingCost:SetScript("OnLeave", function()
				GameTooltip:Hide()
			end)
		else
			s.craftingCost:SetText("")
		end
	end

	local rr, rrw = s.rewards, s.rewardsW
	for i = 1, #oi.npcOrderRewards do
		local ri, rs = oi.npcOrderRewards[i], rr[i] or Acquire("IconButton", wr)
		if rs and rs.root then
			rs.root:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 4 + 36 * (i - 1), -18)
			confIconButton(rs, ri, ri.count)
			rr[i], rrw[i] = rs, rs.root
		end
	end
	releaseIconButtons(rr, rrw, #oi.npcOrderRewards + 1)

	local rr, rrw, sm, ni = s.reagents, s.reagentsW, oi.recipeSchematic, 1
	for i = 1, #sm.reagentSlotSchematics do
		local rss = sm.reagentSlotSchematics[i]
		if rss.required and not rss.cover then
			local rs = rr[ni] or Acquire("IconButton", wr)
			if rs and rs.root then
				rs.root:SetPoint("TOPLEFT", s.mainIcon.root, "TOPRIGHT", 4 + 36 * (ni - 1), -18)
				rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
				confIconButton(rs, rss.reagents[1], rss.quantityRequired, rss.reagents)
			end
		end
	end
	if oi.concentrationCost and oi.concentrationCost > 0 and oi.concentrationCurrencyID then
		local concData = {currencyType = oi.concentrationCurrencyID, count = oi.concentrationCost}
		local rs = rr[ni] or Acquire("IconButton", wr)
		if rs and rs.root then
			rs.root:SetPoint("TOPLEFT", s.mainIcon.root, "TOPRIGHT", 4 + 36 * (ni - 1), -18)
			rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
			confIconButton(rs, concData, oi.concentrationCost)
			s.concIcon = rs.root
		end
	end
	releaseIconButtons(rr, rrw, ni)
	local lastIcon = s.mainIcon.root
	local rr, rrw, sm, ni = s.reagents, s.reagentsW, oi.recipeSchematic, 1

	local hasPlayerMaterials = false
	for _, rss in ipairs(sm.reagentSlotSchematics) do
		if rss.required and not rss.cover then
			hasPlayerMaterials = true
			break
		end
	end
	local missing = IsOrderMissingReagents(oi)

	for i = 1, #sm.reagentSlotSchematics do
		local rss = sm.reagentSlotSchematics[i]
		if rss.required and not rss.cover then
			local rs = rr[ni] or Acquire("IconButton", wr)
			if rs and rs.root then
				rs.root:SetPoint("TOPLEFT", s.mainIcon.root, "TOPRIGHT", 4 + 36 * (ni - 1), -18)
				rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
				confIconButton(rs, rss.reagents[1], rss.quantityRequired, rss.reagents)
				lastIcon = rs.root
			end
		end
	end

	if oi.concentrationCost and oi.concentrationCost > 0 and oi.concentrationCurrencyID then
		local concData = {currencyType = oi.concentrationCurrencyID, count = oi.concentrationCost}
		local rs = rr[ni] or Acquire("IconButton", wr)
		if rs and rs.root then
			rs.root:SetPoint("TOPLEFT", s.mainIcon.root, "TOPRIGHT", 4 + 36 * (ni - 1), -18)
			rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
			confIconButton(rs, concData, oi.concentrationCost)
			lastIcon = rs.root
		end
	end

	releaseIconButtons(rr, rrw, ni)

	local hasPlayerMaterials = false
	for _, rss in ipairs(sm.reagentSlotSchematics) do
		if rss.required and not rss.cover then
			hasPlayerMaterials = true
			break
		end
	end

	if hasPlayerMaterials and not missing then
		s.materialReady:Show()
		s.materialReadyText:Show()
		local yOffset = (oi.concentrationCost and oi.concentrationCost > 0) and -5 or -5
		s.materialReady:SetPoint("LEFT", lastIcon, "RIGHT", 0, yOffset)
		s.materialReadyText:SetPoint("LEFT", s.materialReady, "RIGHT", 0, 0)
	else
		s.materialReady:Hide()
		s.materialReadyText:Hide()
	end
	if hasPlayerMaterials and missing then
		if not s.pendingMissingCheck then
			s.pendingMissingCheck = true
			C_Timer.After(0.5, function()
				s.pendingMissingCheck = nil
				if s.root and s.root:IsVisible() then
					local newMissing = IsOrderMissingReagents(oi)
					if not newMissing then
						confOrderRow(s, oi, i, 'delayed-refresh')
					end
				end
			end)
		end
	end
	if s.artText then
		s.artText:SetShown(not hasPlayerMaterials)
		if not hasPlayerMaterials then
			local anchorFrame = (s.concIcon and s.concIcon:IsShown()) and s.concIcon or s.mainIcon.root
			local yOffset = (anchorFrame == s.concIcon) and -12 or -30
			s.artText:ClearAllPoints()
			s.artText:SetPoint("TOPLEFT", anchorFrame, "TOPRIGHT", 6, yOffset)
		end
	end
	if s.checkbox then
		if oi and oi.orderID then
			if checkedOrders[oi.orderID] == nil then
				checkedOrders[oi.orderID] = true
			end
			s.checkbox:SetChecked(checkedOrders[oi.orderID])
			s.checkbox:Show()
		else
			s.checkbox:Hide()
		end
	end
	if s.redOverlay then
		local isChecked = (checkedOrders[oi.orderID] ~= false)
		s.redOverlay:SetShown(not isChecked)
	end
end

local function confOrderList(oa, cause, rawCount)
	oa = sortOrders(oa)
	ui.nextUpdateTick, ui.forceResync = GetTime() + 60, nil
	ui.syncCount, ui.syncID, ui.orderList = oa and #oa or 0, ui.syncID + 1, oa
	local rows, rowsW, clip, origin = ui.rows, ui.rowsW, ui.clip, ui.origin

	if not ui.noOrdersText then
		local text = ui.clip:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		text:SetPoint("CENTER", ui.clip, "CENTER", 0, 0)
		text:SetTextColor(0.6, 0.6, 0.6)
		ui.noOrdersText = text
	end

	local shouldUpdateHint = (cause == "rco-callback" or cause == "filter-changed" or cause == "sort")
	if shouldUpdateHint then
		if #oa == 0 then
			if rawCount and rawCount > 0 then
				ui.noOrdersText:SetText(string.format("当前共有 %d 个客人订单，过滤后未找到符合要求的订单。", rawCount))
				ui.noOrdersText:Show()
			else
				ui.noOrdersText:Hide()
			end
		else
			ui.noOrdersText:Hide()
		end
	else
		if #oa > 0 then
			ui.noOrdersText:Hide()
		end
	end

	for i = 1, #oa do
		local oi, s = oa[i], rows[i] or Acquire("OrderRow", clip)
		if s and s.root then
			s.root:SetPoint("TOPLEFT", origin, 0, -54 * (i - 1))
			rows[i], rowsW[i] = s, s.root
			confOrderRow(s, oi, i, cause)
		end
	end
	ui.bar:SetMinMaxValues(0, math.max(0, #oa - 10))
	for i = #oa + 1, #rows do
		local s = rows[i]
		if s then
			releaseIconButtons(s.rewards, s.rewardsW, 1)
			releaseIconButtons(s.reagents, s.reagentsW, 1)
			rows[i], rowsW[i] = Release("OrderRow", s.root)
		end
	end
end

function syncOrderList(cause)
	if not ui.root or not ui.root:IsShown() then return end
	if not ui.ready then
		C_Timer.After(0.1, function() syncOrderList(cause) end)
		return
	end
	local request = {
		profession = 0,
		orderType = 3,
		forCrafter = true,
		offset = 0,
		searchFavorites = false,
		initialNonPublicSearch = false,
		primarySort = DUMMY_SORT,
		secondarySort = DUMMY_SORT,
		callback = function(res, ot)
			if res == 0 and ot == 3 and ui.root:IsVisible() then
				syncOrderList("rco-callback")
			end
		end
	}

	if cause == "initial" or cause == "cuoc-resync" or cause == "profession-changed" then
		orderListBackup = nil
	end

	local info = C_TradeSkillUI.GetBaseProfessionInfo()
	if not info or not info.profession then
		C_Timer.After(1, function() syncOrderList(cause) end)
		return
	end

	local syncID = ui.syncID
	if cause ~= "rco-callback" then
		if cause == "profession-changed" then
			local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
			if ordersPage and ordersPage.SetCraftingOrderType then
				ordersPage:SetCraftingOrderType(3)
			end
			local retryCount = 0
			local function makeRequest()
				request.profession = info.profession
				request.callback = function(res, ot)
					if res == 0 and ot == 3 and ui.root:IsVisible() then
						syncOrderList("rco-callback")
					elseif res ~= 0 and ui.root:IsVisible() and retryCount < 2 then
						retryCount = retryCount + 1
						C_Timer.After(0.3, makeRequest)
					end
				end
				C_CraftingOrders.RequestCrafterOrders(request)
				if ui.syncID ~= syncID then
					ui.forceResync = nil
					return
				end
			end
			makeRequest()
		elseif C_TradeSkillUI.IsNearProfessionSpellFocus(info.profession) then
			request.profession = info.profession
			C_CraftingOrders.RequestCrafterOrders(request)
			if ui.syncID ~= syncID then
				ui.forceResync = nil
				return
			end
		end
	end

	local allOrders = C_CraftingOrders.GetCrafterOrders()
	lastRawOrderCount = #allOrders
	local oa, badData = prepareOrders(allOrders)
	ui.partialData = badData

	local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
	local professionID = professionInfo and professionInfo.professionID or 0
	local enablePerSpec = (DFCN_PatronOffersDB.specEnabled or {})[professionID] or false
	local activeFilters
	if enablePerSpec then
		activeFilters = DFCN_PatronOffersDB.specFilters[professionID] or {}
	else
		activeFilters = DFCN_PatronOffersDB.filters
	end

	local filteredOA = {}
	for _, order in ipairs(oa) do
		local hide = false
		if activeFilters.unlearned and not order.recipeInfo.learned then
			hide = true
		elseif activeFilters.needFocus and order.concentrationCost and order.concentrationCost > 0 then
			hide = true
		elseif activeFilters.profitBelow and order.profit and order.profit < (activeFilters.profitThreshold or 0) then
			hide = true
		end
		if not hide then
			table.insert(filteredOA, order)
		end
	end

	ui.forceResync = nil
	if ui.root and ui.root:IsShown() then
		confOrderList(filteredOA, cause, #oa)
	else
		ui.orderList = filteredOA
		if SummaryFrame and SummaryFrame:IsShown() then
			UpdateSummaryWindow()
		end
	end
end

do
	local root = Acquire("RootUI", nil).root
	root:SetPoint("BOTTOMRIGHT", -2, 3)
	ui.clip:SetScript("OnShow", function()
		local currentProfId = C_TradeSkillUI.GetBaseProfessionInfo().professionID or 0
		if ui.lastShownProfId and ui.lastShownProfId ~= currentProfId then
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			local enablePerSpec = (DFCN_PatronOffersDB.specEnabled or {})[professionID] or false
			local activeFilters
			if enablePerSpec then
				activeFilters = DFCN_PatronOffersDB.specFilters[professionID] or {}
			else
				activeFilters = DFCN_PatronOffersDB.filters
			end
			RefreshHeaderFilterTexts(activeFilters)
			
			ui.lastShownProfId = currentProfId
			C_Timer.After(0.1, function()
				syncOrderList("profession-changed")
			end)
		else
			ui.lastShownProfId = currentProfId
			ui.forceResync = "onshow-resync"
			ui.updateFilterAndResync()
		end
	end)
	ui.clip:SetScript("OnUpdate", function()
		if ui.forceResync then
			syncOrderList(ui.forceResync)
		elseif ui.nextUpdateTick and ui.nextUpdateTick < GetTime() then
			ui.nextUpdateTick = GetTime() + 60
			for i = 1, #ui.rows do
				confOrderRowPatron(i, ui.rows[i], true)
			end
		end
	end)
	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(_, ot)
		local show = ot == 3 and not IsModifiedClick("ALT-SHIFT-BOOM")
		local bshow, bf = not show, ProfessionsFrame.OrdersPage.BrowseFrame
		bf.OrderList:SetShown(bshow)
		bf.SearchButton:SetShown(bshow)
		bf.FavoritesSearchButton:SetShown(bshow)
		ui.root:SetShown(show)
	end)

	function ui.cycleSortOrder(hid, reverse)
		if ui.sortBy ~= hid then
			ui.sortBy, ui.sortAsc = hid, not reverse
		elseif ui.sortAsc ~= reverse then
			ui.sortAsc = reverse
		else
			ui.sortBy = nil
		end
		if ui.sortBy then
			ui.sortArrow:SetParent(ui.headers[hid])
			ui.sortArrow:ClearAllPoints()
			ui.sortArrow:SetPoint("LEFT", ui.headers[hid]:GetFontString(), "RIGHT", 3, 0)
			ui.sortArrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
		ui.sortArrow:SetShown(not not ui.sortBy)
		confOrderList(ui.orderList, "sort")
	end

	function root:RegisterOrderCallback(fun, includeTicks)
		assert(type(fun) == "function", 'Syntax: :RegisterOrderCallback(func[, includeTicks])')
		EV.POFF_ORDER_INIT = fun
		if includeTicks then
			EV.POFF_ORDER_TICK = fun
		end
	end
end

function EV:CRAFTINGORDERS_UPDATE_ORDER_COUNT(ot, count)
	if ot == 3 then
		if count == 0 and lastKnownOrderCount > 0 then
			ui.orderList = {}
			if SummaryFrame then SummaryFrame:Hide() end
		end
		lastKnownOrderCount = count
		if (lastRawOrderCount ~= count or ui.partialData) then
			syncOrderList("cuoc-resync")
		end
		ui.orderCount = count
	end
end

function EV:CRAFTINGORDERS_CAN_REQUEST()
	if (lastRawOrderCount ~= ui.orderCount or ui.partialData) and ui.root:IsVisible() then
		ui.forceResync = "ccr-resync"
	end
end

function EV:CRAFTINGORDERS_UPDATE_CUSTOMER_NAME(newCustomerName, orderID)
	for i = 1, #ui.rows do
		local s = ui.rows[i]
		if s and s.orderInfo and s.orderInfo.orderID == orderID then
			s.orderInfo.customerName = newCustomerName
			confOrderRowPatron(i, s, true)
		end
	end
end

function EV:CRAFTINGORDERS_UPDATE_REWARDS(newRewards, orderID)
	for i = 1, #ui.rows do
		local s = ui.rows[i]
		if s and s.orderInfo and s.orderInfo.orderID == orderID then
			s.orderInfo.npcOrderRewards = newRewards
			confOrderRow(s, s.orderInfo, i, "cur-refresh")
		end
	end
end

function EV:ITEM_DATA_LOAD_RESULT(iid, ok)
	for i = 1, ok and not ui.forceResync and ui.root:IsVisible() and #ui.rows or 0 do
		local oi = ui.rows[i] and ui.rows[i].orderInfo
		if oi and oi.itemID == iid and oi.badName then
			mangleOrderName(oi)
			confOrderRow(ui.rows[i], oi, i, 'idlr-refresh')
		end
	end
end

local function pickOfferIfMatch(orderInfo, q, n)
	if orderInfo.recipeInfo.learned and
		(q == "acuity" and orderInfo.rewardAcuity >= n or
			q == "kp" and orderInfo.rewardKnowledge >= n or
			q == "") then
		return true, ProfessionsFrame.OrdersPage:ViewOrder(orderInfo)
	end
end

local function maybeShowPickWarning()
	if ui.pendingPickWarning then
		ui.pendingPickWarning = nil
		print("|cfff00000" .. L"No matching patron orders available.")
	end
end

local OrderMultiButton = CreateFrame("Button", nil, ProfessionsFrame.OrdersPage.OrderView.OrderInfo, "MainMenuFrameButtonTemplate,InsecureActionButtonTemplate")
	if not OrderMultiButton.__bg then
		OrderMultiButton.__bg = {
			SetBackdropColor = function() end,
			SetBackdropBorderColor = function() end,
		}
	end
do
	local OrderView = ProfessionsFrame.OrdersPage.OrderView
	local OrderInfo = OrderView.OrderInfo
	local ConcToggleButton = OrderView.OrderDetails.SchematicForm.Details.CraftingChoicesContainer.ConcentrateContainer.ConcentrateToggleButton

	local function GetCurrentOrderMirrorButton()
		local b1, b2, b3 = OrderInfo.StartOrderButton, OrderView.CreateButton, OrderView.CompleteOrderButton
		if b2:IsShown() then
			if (C_CraftingOrders.GetClaimedOrder() or "").isFulfillable then
				return b3, 3
			end
			return b2, 2
		elseif b1:IsShown() then
			return b1, 1
		elseif b3:IsShown() then
			return b3, 3
		end
	end

	local function DoesCurrentOrderNeedConcentration()
		local oi = OrderView.order
		local reqQuality = oi and oi.minQuality or 0
		local curQualityBase = math.floor(ConcToggleButton.quality or 0) - (ConcToggleButton:GetChecked() and 1 or 0)
		return reqQuality > 1 and not ConcToggleButton:AtMaxQuality() and curQualityBase < reqQuality
	end

	local ConcMirrorButton = CreateFrame("CheckButton", nil, OrderMultiButton, "InsecureActionButtonTemplate")
	do
		ConcMirrorButton:SetSize(28, 28)
		ConcMirrorButton:SetPoint("RIGHT", OrderMultiButton, "LEFT", -4, 0)
		ConcMirrorButton:SetNormalAtlas("UI-HUD-ActionBar-IconFrame")
		ConcMirrorButton:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Down")
		ConcMirrorButton:SetHighlightAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		ConcMirrorButton:SetCheckedTexture("Interface/ICONS/Temp")
		ConcMirrorButton:GetCheckedTexture():SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		ConcMirrorButton:SetDisabledTexture("Interface/ICONS/UI_Concentration")
		ConcMirrorButton:GetDisabledTexture():SetDesaturated(true)

		local ico = ConcMirrorButton:CreateTexture(nil, "BACKGROUND")
		ico:SetPoint("TOPLEFT")
		ico:SetPoint("BOTTOMRIGHT", -2, 0)
		ico:SetTexture("Interface/ICONS/UI_Concentration")

		ConcMirrorButton:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
		ConcMirrorButton:SetMotionScriptsWhileDisabled(true)
		ConcMirrorButton:SetAttribute("useOnKeyDown", false)
		ConcMirrorButton:SetAttribute("type", "click")
		ConcMirrorButton:SetAttribute("clickbutton", ConcToggleButton)

		ConcMirrorButton:SetScript("OnEnter", function(_, ...)
			ConcToggleButton:GetScript("OnEnter")(ConcMirrorButton, ...)
		end)
		ConcMirrorButton:SetScript("OnLeave", function(_, ...)
			ConcToggleButton:GetScript("OnLeave")(ConcMirrorButton, ...)
		end)

		for k in pairs(ProfessionsConcentrateToggleButtonMixin) do
			ConcMirrorButton[k] = function(_, ...) return ConcToggleButton[k](ConcToggleButton, ...) end
		end
	end

	local function ValidateMultiButton()
		local mbtn, idx = GetCurrentOrderMirrorButton()
		local isEnabled = mbtn and mbtn:IsEnabled() or false
		OrderMultiButton:SetEnabled(isEnabled)

		if mbtn and mbtn.LockHighlight and mbtn.UnlockHighlight then
			mbtn:LockHighlight()
			mbtn:UnlockHighlight()
		end

		if not isEnabled and idx == 2 then
			if DoesCurrentOrderNeedConcentration() then
				OrderMultiButton:SetText("不满足品质要求")
			else
				OrderMultiButton:SetText("你的材料不足")
			end
		else
			if idx == 2 and UnitCastingInfo("player") then
				OrderMultiButton:SetText("取消")
			else
				OrderMultiButton:SetText(idx == 1 and PROFESSIONS_START_ORDER
					or idx == 2 and mbtn:GetText()
					or idx == 3 and PROFESSIONS_COMPLETE_ORDER or "???")
			end
		end

		if idx == 2 then
			ConcMirrorButton:SetChecked(ConcToggleButton:GetChecked())
			ConcMirrorButton:SetEnabled(ConcToggleButton:IsEnabled())
			ConcMirrorButton:SetShown(DoesCurrentOrderNeedConcentration())
		else
			ConcMirrorButton:Hide()
			if ClearCastBarHold then
				ClearCastBarHold()
			end
		end
	end

	local CastBar, ClearCastBarHold = CreateFrame("Frame", nil, OrderMultiButton)
	do
		CastBar:SetPoint("BOTTOMLEFT", 4, 3)
		CastBar:SetPoint("BOTTOMRIGHT", -4, 3)
		CastBar:SetHeight(2)
		CastBar:Hide()

		local bg = CastBar:CreateTexture(nil, "BACKGROUND")
		bg:SetColorTexture(0.2, 0.2, 0.2)
		bg:SetHeight(2)
		bg:SetPoint("LEFT")
		bg:SetPoint("RIGHT")

		local tex = CastBar:CreateTexture(nil, "ARTWORK")
		tex:SetPoint("LEFT")
		tex:SetHeight(2)
		tex:SetColorTexture(1, 1, 1)

		local trackGUID, hold
		local function CastOnUpdate()
			local _, _, _, st, et, isTrade, guid = UnitCastingInfo("player")
			if isTrade and st and et then
				local w, p = CastBar:GetWidth(), (GetTime() * 1000 - st) / (et - st)
				tex:SetWidth(math.min(w, math.max(0.01, w * p)))
				trackGUID = guid
			elseif hold then
				tex:SetWidth(CastBar:GetWidth())
			else
				CastBar:Hide()
			end
		end

		local function WatchCast(_, e, _, guid)
			if e == "UNIT_SPELLCAST_START" and select(6, UnitCastingInfo("player")) and OrderMultiButton:IsVisible() then
				tex:SetVertexColor(1, 0.75, 0)
				CastBar:Show()
				CastOnUpdate(CastBar)
				ValidateMultiButton()
			elseif e == "UNIT_SPELLCAST_SUCCEEDED" and guid == trackGUID then
				CastBar:Show()
				tex:SetVertexColor(0.15, 0.85, 0.25)
				hold, trackGUID = 1, nil
				ValidateMultiButton()
			elseif e == "UNIT_SPELLCAST_STOP" and guid == trackGUID and not hold then
				CastBar:Hide()
				ValidateMultiButton()
			end
		end

		function ClearCastBarHold()
			hold = nil
		end

		CastBar:SetScript("OnEvent", WatchCast)
		CastBar:SetScript("OnUpdate", CastOnUpdate)
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
	end

	local abName, abInner = "DFCN_POFF_MagicButton"
	do
		local pfx, i = abName, 1
		while _G[abName] ~= nil do
			abName = pfx .. i
			i = i + 1
		end

		abInner = CreateFrame("Button", abName, nil, "InsecureActionButtonTemplate")
		abInner:SetAttribute("useOnKeyDown", false)

		local pendingClickA, pendingClickB, pendingClickC = nil
		local pendingSoundA = nil

		local function setPendingClickHandlers(a, b, c)
			pendingClickA, pendingClickB, pendingClickC = a, b, c
		end

		local function startOrder()
			return "click", OrderView.OrderInfo.StartOrderButton
		end

		local function craftOrderA()
			if ConcToggleButton:IsShown() and ConcToggleButton:GetChecked() and not DoesCurrentOrderNeedConcentration() then
				return "click", ConcToggleButton
			end
		end

		local function craftOrderB()
			return "click", OrderView.CreateButton
		end

		local function craftOrderC()
			local _, csp = StaticPopup_Visible("GENERIC_CONFIRMATION")
			if csp and csp.data.text == CRAFTING_ORDERS_OWN_REAGENTS_CONFIRMATION then
				return "click", csp:GetButton(1)
			end
		end

		local function completeOrder()
			return "click", OrderView.CompleteOrderButton
		end

		local function stopCasting()
			PlaySound(12334)
			return "macro", "/stopcasting"
		end

		abInner:SetScript("PreClick", function()
			local at, aa
			if pendingClickA then
				at, aa = pendingClickA()
			end
			pendingClickA, pendingClickB, pendingClickC = pendingClickB, pendingClickC, nil
			if at == "click" then
				abInner:SetAttribute("type", "click")
				abInner:SetAttribute("clickbutton", aa)
			else
				abInner:SetAttribute("type", nil)
			end
		end)

		OrderMultiButton:SetScript("PreClick", function()
			if InCombatLockdown() then
				GameTooltip:SetOwner(OrderMultiButton, "ANCHOR_TOP")
				GameTooltip:SetText("|cffff2000" .. SPELL_FAILED_AFFECTING_COMBAT)
				return
			end

			local _mbtn, idx = GetCurrentOrderMirrorButton()
			if idx == 1 then
				setPendingClickHandlers(startOrder)
			elseif idx == 2 then
				if UnitCastingInfo("player") then
					setPendingClickHandlers(stopCasting)
				else
					setPendingClickHandlers(craftOrderA, craftOrderB)
				end
			elseif idx == 3 then
				setPendingClickHandlers(completeOrder)
			end

			ValidateMultiButton()

			OrderMultiButton:SetAttribute("type", pendingClickA and "macro" or nil)
			if pendingClickA then
				PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
			end
		end)

		OrderMultiButton:SetScript("PostClick", function()
			local sid, ok, esh
			sid, pendingSoundA = pendingSoundA
			setPendingClickHandlers(nil)
			if sid then
				ok, esh = PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
				for i = sid, math.min(ok and esh or sid, sid + 10) do
					StopSound(i)
				end
			end
		end)
	end

	OrderMultiButton:SetAttribute("useOnKeyDown", false)
	OrderMultiButton:SetAttribute("type", "macro")
	OrderMultiButton:SetAttribute("macrotext", SLASH_STOPCASTING1 .. "\n" .. (SLASH_CLICK1 .. " " .. abName .. "\n"):rep(3))
	OrderMultiButton:SetHeight(32)
	OrderMultiButton:SetPoint("BOTTOM", 4, 50)
	OrderMultiButton:SetText("Magic Button")

	local isElvUI = ElvUI and ElvUI[1]

	if isElvUI then
		OrderMultiButton:SetNormalTexture("")
		OrderMultiButton:SetPushedTexture("")
		OrderMultiButton:SetDisabledTexture("")
		OrderMultiButton:SetHighlightTexture("")

		for i = 1, OrderMultiButton:GetNumRegions() do
			local region = select(i, OrderMultiButton:GetRegions())
			if region and region:GetObjectType() == "Texture" then
				region:SetTexture("")
				region:Hide()
			end
		end

		local border = OrderMultiButton:CreateTexture(nil, "BORDER")
		border:SetAllPoints()
		border:SetColorTexture(0.085, 0.085, 0.085, 1)

		local highlight = OrderMultiButton:CreateTexture(nil, "HIGHLIGHT")
		highlight:SetAllPoints()
		highlight:SetColorTexture(1, 1, 1, 0.3)

		OrderMultiButton:SetNormalFontObject("GameFontNormal")
		OrderMultiButton:SetHighlightFontObject("GameFontHighlight")
		OrderMultiButton:SetDisabledFontObject("GameFontDisable")

		local fontString = OrderMultiButton:GetFontString()
		if fontString then
			fontString:SetTextColor(1, 0.82, 0, 1)
			fontString:ClearAllPoints()
			fontString:SetPoint("CENTER")
		end

		OrderMultiButton:SetScript("OnEnable", function(self)
			if self:GetFontString() then
				self:GetFontString():SetTextColor(1, 0.82, 0, 1)
			end
		end)

		OrderMultiButton:SetScript("OnDisable", function(self)
			if self:GetFontString() then
				self:GetFontString():SetTextColor(1, 0, 0, 1)
			end
		end)

		OrderMultiButton:SetScript("OnEnter", function(self)
			if self:IsEnabled() and self:GetFontString() then
				self:GetFontString():SetTextColor(1, 1, 1, 1)
			end
		end)

		OrderMultiButton:SetScript("OnLeave", function(self)
			if self:IsEnabled() and self:GetFontString() then
				self:GetFontString():SetTextColor(1, 0.82, 0, 1)
			end
		end)
	else
		OrderMultiButton:SetNormalFontObject(GameFontNormalMed3)
		OrderMultiButton:SetHighlightFontObject(GameFontHighlightMedium)
		OrderMultiButton:SetDisabledFontObject(GameFontDisableMed3)
	end

	local conParent = CreateFrame("Frame", nil, OrderInfo.StartOrderButton:GetParent())
	conParent:SetAllPoints()
	OrderInfo.StartOrderButton:SetParent(conParent)

	local function FixHighlightFont(b)
		if b and b.LockHighlight and b.UnlockHighlight then
			b:LockHighlight()
			b:UnlockHighlight()
		end
	end

	OrderMultiButton:HookScript("OnShow", function()
		conParent:Hide()
		ValidateMultiButton()
	end)

	OrderMultiButton:HookScript("OnHide", function()
		conParent:Show()
		OrderMultiButton:Hide()
		ClearCastBarHold()
		if GameTooltip:IsOwned(OrderMultiButton) then
			GameTooltip:Hide()
		end
	end)

	local MirrorOnEnter
	do
		local mirroredOnEnterFor

		local function MirrorOnLeave(self)
			local onLeave = mirroredOnEnterFor and mirroredOnEnterFor:GetScript("OnLeave")
			if onLeave then
				securecall(onLeave, mirroredOnEnterFor)
			end
			mirroredOnEnterFor = nil
			if not OrderMultiButton:IsMouseMotionFocus() and GameTooltip:IsOwned(OrderMultiButton) then
				GameTooltip:Hide()
			end
		end

		function MirrorOnEnter(self, ...)
			if OrderMultiButton:GetText() == "你的材料不足" or OrderMultiButton:GetText() == "不满足品质要求" then
				return
			end

			local m = GetCurrentOrderMirrorButton()
			local mOnEnter = m and m:GetScript("OnEnter")
			if mirroredOnEnterFor and mirroredOnEnterFor ~= m then
				MirrorOnLeave(self)
			end
			mirroredOnEnterFor = mOnEnter and m
			if mOnEnter then
				mOnEnter(m, ...)
			end
		end

		OrderMultiButton:SetScript("OnEnter", MirrorOnEnter)
		OrderMultiButton:SetScript("OnLeave", MirrorOnLeave)
	end

	hooksecurefunc(OrderView, "SetOrderState", function(self)
		if self ~= OrderView then return end
		ValidateMultiButton()
		if OrderMultiButton:IsMouseMotionFocus() then
			MirrorOnEnter(OrderMultiButton)
		end
	end)

	hooksecurefunc(OrderView, "UpdateCreateButton", ValidateMultiButton)
	hooksecurefunc(OrderView, "UpdateStartOrderButton", ValidateMultiButton)

	hooksecurefunc(OrderView, "SetOrder", function(_, order)
		local orderType = order and order.orderType
		OrderMultiButton:SetShown(orderType and orderType >= 0 and orderType <= 3)
	end)
end

---------------------------订单购物助手--------------------------------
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
		print("|T5747318:14:14|t|cff00ffff [提醒]|r 当前位置距离制造工作台太远，无法打开订单页面。")
		return false
	end
	ProfessionsFrame.OrdersPage:ViewOrder(orderInfo)
	return true
end

local function OpenOrderFromSummaryRow(orderInfo)
	if not orderInfo then return false end
	local recipeID = orderInfo.recipeInfo.recipeID
	if recipeID then
		local professionInfo = C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeID)
		if professionInfo and professionInfo.parentProfessionID then
			local tradeSkillID = professionInfo.parentProfessionID
			C_TradeSkillUI.OpenTradeSkill(tradeSkillID)
			C_Timer.After(0.2, function()
				ProfessionsFrame.OrdersPage:SetCraftingOrderType(3)
				local claimed = C_CraftingOrders.GetClaimedOrder()
				if claimed and claimed.orderID == orderInfo.orderID then
					orderInfo = claimed
				end
				SafeViewOrder(orderInfo)
			end)
			return true
		end
	end
	return false
end

local function GetItemQualityAtlas(itemID)
	local link = select(2, C_Item.GetItemInfo(itemID))
	if link then
		local fullAtlas = link:match("|A:([^|]+)|a")
		if fullAtlas then
			return fullAtlas:match("^[^:]+")
		end
	end
	return nil
end

local SummaryFrame = CreateFrame("Frame", "PatronOffersSummary", UIParent)
SummaryFrame:SetSize(SUMMARY_TOTAL_WIDTH, 300)
SummaryFrame:EnableKeyboard(true)
SummaryFrame:SetPropagateKeyboardInput(true)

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
SummaryFrame:SetScript("OnDragStart", SummaryFrame.StartMoving)
SummaryFrame:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
	local relativeToName = relativeTo and relativeTo:GetName()
	DFCN_PatronOffersDB.summaryFramePosition = {point, relativeToName, relativePoint, xOfs, yOfs}

	local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
	local left = self:GetLeft() or 0
	local right = self:GetRight() or screenWidth
	local top = self:GetTop() or screenHeight
	local bottom = self:GetBottom() or 0

	if left < 0 then
		self:ClearAllPoints()
		self:SetPoint(point, relativeTo, relativePoint, 0, yOfs)
	elseif right > screenWidth then
		self:ClearAllPoints()
		self:SetPoint(point, relativeTo, relativePoint, screenWidth - (right - left), yOfs)
	end

	if bottom < 0 then
		self:ClearAllPoints()
		self:SetPoint(point, relativeTo, relativePoint, xOfs, 0)
	elseif top > screenHeight then
		self:ClearAllPoints()
		self:SetPoint(point, relativeTo, relativePoint, xOfs, screenHeight - (top - bottom))
	end

	local newPoint, newRelativeTo, newRelativePoint, newXOfs, newYOfs = self:GetPoint()
	local newRelativeToName = newRelativeTo and newRelativeTo:GetName()
	DFCN_PatronOffersDB.summaryFramePosition = {newPoint, newRelativeToName, newRelativePoint, newXOfs, newYOfs}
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
SummaryFrame.leftIcon = leftIcon

local leftDataText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
leftDataText:SetPoint("LEFT", leftIcon, "RIGHT", 1, 0)
leftDataText:SetText("拍卖数据: ")
leftDataText:SetFont(GameFontNormal:GetFont(), 14, "OUTLINE")
leftDataText:SetTextColor(1, 1, 1)
SummaryFrame.leftDataText = leftDataText

local centerTitleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
centerTitleText:SetPoint("CENTER")
centerTitleText:SetText("客人订单购物助手")
centerTitleText:SetFont(GameFontNormal:GetFont(), 16, "OUTLINE")
centerTitleText:SetTextColor(1, 1, 0.8)
SummaryFrame.centerTitleText = centerTitleText

local closeBtn = CreateFrame("Button", nil, titleBar)
closeBtn:SetPoint("RIGHT", -2, 0)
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
	orderListBackup = nil
	ui.orderList = {}
	lastKnownOrderCount = 0
	SummaryFrame:Hide()
	ui.manualSummaryOpen = false
	collectgarbage("collect")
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
		[1] = "|cFF00FF00订单名称|r\n显示你要制作的物品\n点击按物品ID排序",
		[2] = "|cFF00FF00估算利润|r\n总收入减去材料成本\n|cFF00FF00绿赚|r|cFFFF0000红亏|r 点击可排序",
		[3] = "|cFF00FF00订单奖励|r\n从订单可获得的金币及物品\n点击按金币排序"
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
craftHeader.baseText = L"You craft/provide:"

local costHeader = CreateSortableHeader(headerFrame, L"Profit:", 2, SUMMARY_COST_COLUMN_WIDTH)
costHeader:SetPoint("LEFT", craftHeader, "RIGHT", 0, 0)

local rewardHeader = CreateSortableHeader(headerFrame, L"You receive:", 3, SUMMARY_REWARD_COLUMN_WIDTH)
rewardHeader:SetPoint("LEFT", costHeader, "RIGHT", 0, 0)

local scrollFrame = CreateFrame("ScrollFrame", "POFFSummaryScroll", SummaryFrame)
scrollFrame:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", 5, -5)
scrollFrame:SetPoint("BOTTOMRIGHT", -5, 5)

local scrollBar = CreateFrame("Slider", "POFFSummaryScrollBar", scrollFrame, "UIPanelScrollBarTemplate")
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
materialsContainer.bgTex = bgTex

local divider = materialsContainer:CreateTexture(nil, "OVERLAY")
divider:SetPoint("TOPLEFT", materialsContainer, "TOPLEFT", 0, 0)
divider:SetPoint("TOPRIGHT", materialsContainer, "TOPRIGHT", 0, 0)
divider:SetHeight(1)
divider:SetColorTexture(0.6, 0.6, 0.6, 0.8)
materialsContainer.divider = divider

local contentContainer = CreateFrame("Frame", nil, materialsContainer)
contentContainer:SetPoint("TOPLEFT", materialsContainer, "TOPLEFT", 5, -5)
contentContainer:SetPoint("TOPRIGHT", materialsContainer, "TOPRIGHT", -5, -5)
contentContainer:SetHeight(45)
materialsContainer.contentContainer = contentContainer

local titleText = contentContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleText:SetPoint("LEFT", 3, 2)
titleText:SetText("|Tinterface\\merchantframe\\ui-buyback-icon:20:20|t汇总")
titleText:SetTextColor(1, 0.82, 0, 1)
titleText:SetFont(GameFontNormal:GetFont(), 16, "OUTLINE")
materialsContainer.titleText = titleText

local tooltipButton = CreateFrame("Button", nil, contentContainer)
tooltipButton:SetPoint("LEFT", titleText, "LEFT", 0, 0)
tooltipButton:SetSize(titleText:GetStringWidth() + 10, 24)
tooltipButton:EnableMouse(true)

tooltipButton:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	if HAS_AUCTIONATOR then
		GameTooltip:SetText("一键购物", nil, nil, nil, nil, true)
	else
		GameTooltip:SetText("|cffff0000请先安装 Auctionator 以使用一键购物功能|r", nil, nil, nil, nil, true)
	end
	GameTooltip:Show()
end)

tooltipButton:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)

tooltipButton:SetScript("OnClick", function(self, button)
	if button ~= "LeftButton" then return end

	if not HAS_AUCTIONATOR then
		print("|T5747318:14:14|t|cff00ffff [提醒]|r 请先安装 Auctionator 插件以使用一键购物功能。")
		return
	end

	if not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then
		print("|T5747318:14:14|t|cff00ffff [提醒]|r 请先打开拍卖行，然后再点击此按钮。")
		return
	end

	local needs = SummaryFrame.currentMaterialNeeds
	if not needs or next(needs) == nil then
		print("|T5747318:14:14|t|cff00ffff [提醒]|r 当前没有需要购买的材料。")
		return
	end

	local searchTerms = {}
	local excludedCount = 0

	for itemID, data in pairs(needs) do
		if itemID ~= -1 then
			local reagents = data.reagents
			if reagents then
				local allVersions = GetQualityVersionsFromReagents(reagents)

				local isVendorItem = false
				if HAS_AUCTIONATOR and Auctionator.API.v1.GetVendorPriceByItemID then
					for _, version in ipairs(allVersions) do
						local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", version.itemID)
						if vp and vp > 0 then
							isVendorItem = true
							break
						end
					end
				end

				if not isVendorItem then
					local name = C_Item.GetItemInfo(itemID)
					if name then
						name = name:gsub("|c%x%x%x%x%x%x%x%x", "")
								   :gsub("|r", "")
								   :gsub("%[", "")
								   :gsub("%]", "")
								   :gsub("|H.-|h", "")
								   :gsub("|h", "")
								   :gsub("|T.-|t", "")
								   :gsub("^%s*(.-)%s*$", "%1")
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
				else
					excludedCount = excludedCount + 1
				end
			end
		end
	end

	if excludedCount > 0 then
		print(string.format("|T5747318:14:14|t|cff00ffff [提醒]|r 已将 %d 种NPC售卖材料从购物清单内移除，请从对应专业供应商处购买。", excludedCount))
	end

	if #searchTerms == 0 then
		return
	end

	Auctionator.API.v1.MultiSearchAdvanced("DFCN_PatronOffers", searchTerms)
	print(string.format("|T5747318:14:14|t|cff00ffff [提醒]|r 已自动创建临时购物清单，共包含 %d 种材料。", #searchTerms))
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

	local ib = Acquire("IconButton", row)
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

	local reagentsContainer = CreateFrame("Frame", nil, row)
	reagentsContainer:SetPoint("TOPLEFT", nameText, "BOTTOMLEFT", 0, -4)
	reagentsContainer:SetHeight(28)
	row.reagentsContainer = reagentsContainer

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
			local orderInfo = self.orderInfo
			if orderInfo then
				local recipeID = orderInfo.recipeInfo.recipeID
				if recipeID then
					local professionInfo = C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeID)
					if professionInfo and professionInfo.parentProfessionID then
						local tradeSkillID = professionInfo.parentProfessionID
						C_TradeSkillUI.OpenTradeSkill(tradeSkillID)
						C_Timer.After(0.2, function()
							ProfessionsFrame.OrdersPage:SetCraftingOrderType(3)
							local claimed = C_CraftingOrders.GetClaimedOrder()
							if claimed and claimed.orderID == orderInfo.orderID then
								orderInfo = claimed
							end

							local claimed = C_CraftingOrders.GetClaimedOrder()

							if claimed and claimed.orderID ~= orderInfo.orderID then
								local itemLink = "[未知物品]"

								if claimed.itemID then
									local displayItemID = claimed.itemID
									if claimed.minQuality and claimed.minQuality > 0 then
										local recipeInfo = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(claimed.skillLineAbilityID, 2)
										if recipeInfo and recipeInfo.qualityItemIDs and recipeInfo.qualityItemIDs[claimed.minQuality] then
											displayItemID = recipeInfo.qualityItemIDs[claimed.minQuality]
										end
									end
									local _, link = GetItemInfo(displayItemID)
									itemLink = link or ("|Hitem:" .. displayItemID .. "|h[物品]|h")
								end

								print("|T5747318:14:14|t|cff00ffff [提醒]|r 已接订单|A:CampCollection-icon-star:14:14|a" .. itemLink .. " 未完成，请先完成或取消该订单。")
								SafeViewOrder(claimed)
							else
								SafeViewOrder(orderInfo)
							end
						end)
					else
						print("无法获取 parentProfessionID，recipeID:", recipeID)
					end
				else
					print("订单缺少 recipeID")
				end
			end
		end
	end)

	return row
end

local function FormatGoldString(gold)
	gold = floor(gold / 100) * 100
	return GetMoneyString(gold, true)
end

local function UpdateSummaryWindow()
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
		if not HAS_AUCTIONATOR then return nil end
		local itemID = 2770
		local age = Auctionator.API.v1.GetAuctionAgeByItemID("DFCN_PatronOffers", itemID)
		if age then
			local days = math.floor(age + 0.5)
			if days == 0 then return "今天"
			elseif days == 1 then return "1天前"
			else return days .. "天前" end
		else
			return "请先扫描"
		end
	end

	local function GetColoredFreshness(freshness)
		if freshness == "今天" then
			return "|cFF00FF00" .. freshness .. "|r"
		elseif freshness:find("请先扫描") then
			return "|cFFFF0000" .. freshness .. "|r"
		else
			local days = tonumber(freshness:match("^(%d+)天前"))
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
	if HAS_AUCTIONATOR then
		local freshness = GetDataFreshness()
		local coloredFreshness = GetColoredFreshness(freshness)
		dataText = "拍卖数据: " .. coloredFreshness
	else
		dataText = "拍卖数据: |cFFFF0000无|r"
	end

	if SummaryFrame.leftDataText then
		SummaryFrame.leftDataText:SetText(dataText)
	end

	if SummaryFrame.centerTitleText then
		SummaryFrame.centerTitleText:SetText("客人订单购物助手")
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
		if hasPlayerReagents and (checkedOrders[orderInfo.orderID] == nil or checkedOrders[orderInfo.orderID]) then
			table.insert(filteredOrders, orderInfo)
		end
	end

	for _, orderInfo in ipairs(filteredOrders) do
		if checkedOrders[orderInfo.orderID] == nil then
			checkedOrders[orderInfo.orderID] = true
		end
	end

	local materialNeeds = {}
	local totalConcentration = 0
	for _, orderInfo in ipairs(filteredOrders) do
		if checkedOrders[orderInfo.orderID] then
			if orderInfo.recipeSchematic then
				for _, slot in ipairs(orderInfo.recipeSchematic.reagentSlotSchematics) do
					if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover then
						local cheapestItemID, _, cheapestQuality = GetLowestCostReagentInfo(slot.reagents)
						if cheapestItemID then
							local requiredQuantity = slot.quantityRequired
							local playerHasQuantity = GetReagentCount(cheapestItemID, cheapestQuality)
							local need = math.max(0, requiredQuantity - playerHasQuantity)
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
			if orderInfo.concentrationCost and orderInfo.concentrationCost > 0 then
				totalConcentration = totalConcentration + orderInfo.concentrationCost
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

	for i = #filteredOrders + 1, #rows do
		local row = rows[i]
		if row then
			row:Hide()
			row:ClearAllPoints()
		end
	end

	if not ui or not ui.orderList then
		return false
	end

	local orderCount = #filteredOrders
	if orderCount == 0 then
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
			checkMark:SetSize(18, 18)
			checkMark:SetTexture("Interface\\Buttons\\ui-checkbox-check")
			checkMark:SetVertexColor(0, 1, 0)
			checkMark:Hide()
			row.checkMark = checkMark

			local checkText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			checkText:SetText("材料已齐备")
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

		if DIFFICULTY_ATLAS[rei.relativeDifficulty] then
			local d, sk = rei.relativeDifficulty, rei.numSkillUps
			rs = rs .. "|A:" .. DIFFICULTY_ATLAS[d] .. ":13:13:|a"
			if sk and sk > 1 then
				rs = rs .. DIFFICULTY_COLOR_CODE[d] .. sk .. "|r"
			end
		end

		row.statusText:SetText(rs)
		if rs and rs ~= "" then
			local statusWidth = row.statusText:GetStringWidth() or 0
			row.nameText:SetPoint("TOPLEFT", row.statusText, "TOPRIGHT", 2, 0)
		else
			row.nameText:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4, 0)
		end
		if claimedOrderID and claimedOrderID == orderInfo.orderID then
			orderName = "|A:CampCollection-icon-star:14:14|a" .. orderName
		end
		row.nameText:SetText(orderName)

		confIconButton(row.mainIcon, orderInfo, nil, nil, et)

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
				if slot.reagentType == Enum.CraftingReagentType.Basic and slot.required and not slot.cover and slotIndex <= maxSlots then
					local cheapestItemID, cheapestPrice, cheapestQuality = GetLowestCostReagentInfo(slot.reagents)
					if cheapestItemID then
						local requiredQuantity = slot.quantityRequired
						local playerHasQuantity = GetReagentCount(cheapestItemID, cheapestQuality)

						if playerHasQuantity < requiredQuantity then
							local reagentFrame = row.reagents[slotIndex]
							if not reagentFrame then
								reagentFrame = Acquire("IconButton", row)
								reagentFrame.root:SetSize(28, 28)
								reagentFrame.root:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4 + 30 * (slotIndex - 1), -18)
								row.reagents[slotIndex] = reagentFrame
							else
								reagentFrame.root:Show()
							end

							local reagentInfo = {itemID = cheapestItemID}
							confIconButton(reagentFrame, reagentInfo, slot.quantityRequired)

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
									local plainName = (select(2, GetItemInfo(cheapestItemID)) or "未知物品"):gsub("%[", ""):gsub("%]", "")

									local hasVendorPrice = false
									local vendorPrice = 0
									if HAS_AUCTIONATOR and Auctionator.API.v1.GetVendorPriceByItemID then
										for _, version in ipairs(allVersions) do
											local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", version.itemID)
											if vp and vp > 0 then
												hasVendorPrice = true
												vendorPrice = vp
												break
											end
										end
									end

									if hasVendorPrice then
										GameTooltip:SetText("缺少材料|cffff0000（NPC售卖材料）|r")
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format("需要购买 %d x %s", needToBuy, plainName), 1, 1, 1)
										GameTooltip:AddLine(string.format("总共需要 %d 个，你已拥有 %d 个", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format("NPC售价：%s", GetMoneyString(vendorPrice, true)), 1, 1, 1)
										GameTooltip:Show()
										return
									end

									if #allVersions > 1 then
										GameTooltip:SetText("缺少低价材料")
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine(string.format("当前 |cff00ff00%d星材料|r 成本最低", cheapestQuality), 1, 1, 1)
										GameTooltip:AddLine(" ")
										local itemLink = select(2, GetItemInfo(cheapestItemID)) or "未知物品"
										local plainName2 = itemLink:gsub("%[", ""):gsub("%]", "")
										GameTooltip:AddLine(string.format("需要购买 %d x %s", needToBuy, plainName2), 1, 1, 1)
										GameTooltip:AddLine(string.format("总共需要 %d 个，你已拥有 %d 个", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										GameTooltip:AddLine(" ")
										GameTooltip:AddLine("当前价格：", 0.8, 0.8, 0.8)
										for _, version in ipairs(allVersions) do
											local price = CalculateItemValue(version.itemID) or 0
											local color = version.quality == cheapestQuality and "|cff00ff00" or "|cffffffff"
											local versionItemLink = select(2, GetItemInfo(version.itemID)) or string.format("%d星材料", version.quality)
											local versionPlainName = versionItemLink:gsub("%[", ""):gsub("%]", "")
											local priceDisplay
											if price == 0 and not HAS_AUCTIONATOR then
												priceDisplay = "|cffff0000请安装Auctionator获取价格数据|r"
											else
												priceDisplay = GetMoneyString(price, true)
											end
											GameTooltip:AddDoubleLine(versionPlainName, priceDisplay, 1, 1, 1, 1, 1, 1)
										end
									else
										GameTooltip:SetText("缺少材料")
										GameTooltip:AddLine(" ")
										local itemLink = select(2, GetItemInfo(cheapestItemID)) or "未知物品"
										local plainName2 = itemLink:gsub("%[", ""):gsub("%]", "")
										GameTooltip:AddLine(string.format("需要购买 %d x %s", needToBuy, plainName2), 1, 1, 1)
										GameTooltip:AddLine(string.format("总共需要 %d 个，你已拥有 %d 个", requiredQuantity, playerHasQuantity), 0.7, 0.7, 0.7)
										if cheapestPrice then
											GameTooltip:AddLine(" ")
											if cheapestPrice == 0 and not HAS_AUCTIONATOR then
												GameTooltip:AddLine("当前价格：|cffff0000请安装Auctionator获取价格数据|r", 1, 1, 1)
											else
												GameTooltip:AddLine(string.format("当前价格：%s", GetMoneyString(cheapestPrice, true)), 1, 1, 1)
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
				concIcon = Acquire("IconButton", row)
				concIcon.root:SetSize(28, 28)
				row.concentrationIcon = concIcon
			else
				concIcon.root:Show()
			end
			concIcon.root:SetPoint("TOPLEFT", row.mainIcon.root, "TOPRIGHT", 4 + 30 * (slotIndex - 1), -18)
			concIcon.icon:SetTexture("Interface/ICONS/UI_Concentration")
			concIcon.icon:SetVertexColor(1, 1, 1)
			concIcon.border:SetAtlas(QUALITY_SLOT_ATLAS[1])
			if concIcon.count then
				concIcon.count:SetText(orderInfo.concentrationCost)
				concIcon.count:SetFont(GameFontNormal:GetFont(), 12, "OUTLINE")
				concIcon.count:SetTextColor(1, 1, 1)
			end

			concIcon.root:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText("需要专注")
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine(string.format("需要 |cffffd200%d 专注|r 来达到最低品质要求", orderInfo.concentrationCost))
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
					rewardFrame = Acquire("IconButton", row)
					rewardFrame.root:SetSize(28, 28)
					local rewardColumnStart = SUMMARY_ORDER_COLUMN_WIDTH + SUMMARY_COST_COLUMN_WIDTH
					rewardFrame.root:SetPoint("TOPLEFT", row, "TOPLEFT", rewardColumnStart + 5 + 25 * (rewardIndex - 1), -18)
					row.rewards[rewardIndex] = rewardFrame
				else
					rewardFrame.root:Show()
				end
				confIconButton(rewardFrame, reward, reward.count)
				rewardIndex = rewardIndex + 1
			end
		end

		if row.costText then
			if orderInfo.craftingCost and orderInfo.rewardTotalValue then
				if orderInfo.hasUnknownCost then
					row.costText:SetText("|cFFFFA500未知|r")
				else
					local profit = orderInfo.rewardTotalValue - orderInfo.craftingCost
					local colorCode = profit >= 0 and "|cff00ff00" or "|cffff0000"
					local profitWithoutCopper = math.floor(profit / 10000 + 0.5) * 10000
					local profitString = GetMoneyString(math.abs(profitWithoutCopper), true)
					if profit >= 0 then
						row.costText:SetText(colorCode .. profitString .. "|r")
					else
						row.costText:SetText(colorCode .. "-" .. profitString .. "|r")
					end
				end

				row.costText:SetScript("OnEnter", function(self)
					if orderInfo.hasUnknownCost then
						GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
						GameTooltip:SetText("材料成本未知，无法计算利润")
						GameTooltip:Show()
					else
						local profit = orderInfo.rewardTotalValue - orderInfo.craftingCost
						local profitColor = profit >= 0 and "|cff00ff00" or "|cffff0000"
						local totalRewardStr = GetMoneyString(orderInfo.rewardTotalValue, true)
						local costStr = GetMoneyString(orderInfo.craftingCost, true)
						local profitStr = GetMoneyString(math.abs(profit), true)
						GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
						GameTooltip:AddLine("估算利润")
						GameTooltip:AddLine(" ")
						GameTooltip:AddDoubleLine("总收入:", totalRewardStr, 1, 1, 1, 1, 1, 1)
						GameTooltip:AddDoubleLine("材料成本:", costStr, 1, 1, 1, 1, 1, 1)
						GameTooltip:AddLine("——————————————")
						if profit < 0 then
							GameTooltip:AddDoubleLine("估算利润:", profitColor .. "-" .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
						else
							GameTooltip:AddDoubleLine("估算利润:", profitColor .. profitStr .. "|r", 1, 1, 1, 1, 1, 1)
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
				Release("IconButton", icon.root)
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
		local maxRows = 2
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

		for idx, entry in ipairs(visibleEntries) do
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

			local icon = Acquire("IconButton", layout)
			icon.root:SetSize(iconSize, iconSize)
			icon.root:ClearAllPoints()
			icon.root:SetPoint("TOPLEFT", layout, "TOPLEFT", xOffset, yOffset)

			if data.isConcentration then
				icon.icon:SetTexture("Interface/ICONS/UI_Concentration")
				icon.icon:SetVertexColor(1, 1, 1)
				icon.border:SetAtlas(QUALITY_SLOT_ATLAS[1], true)
				if icon.count then
					icon.count:SetText(data.count)
					icon.count:SetTextColor(1, 1, 1)
				end
				if icon.qualityTex then icon.qualityTex:Hide() end
				icon.root:SetScript("OnEnter", function(self)
					GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					GameTooltip:SetText("专注")
					GameTooltip:AddLine(" ")
					GameTooltip:AddLine(string.format("总共需要 %d 专注", data.count))
					GameTooltip:Show()
				end)
			else
				confIconButton(icon, {itemID = itemID}, data.count)
				if icon.count then
					icon.count:SetText(data.count)
					icon.count:SetTextColor(1, 1, 1)
					icon.count:Show()
				end
				local atlas = GetItemQualityAtlas(itemID)
				if atlas then
					if not icon.qualityTex then
						icon.qualityTex = icon.root:CreateTexture(nil, "OVERLAY")
						icon.qualityTex:SetSize(24, 24)
						icon.qualityTex:SetPoint("TOPLEFT", icon.root, "TOPLEFT", -5, 5)
					end
					icon.qualityTex:SetAtlas(atlas, false)
					icon.qualityTex:Show()
				elseif icon.qualityTex then
					icon.qualityTex:Hide()
				end
				icon.root:SetScript("OnEnter", function(self)
					local itemName = C_Item.GetItemInfo(itemID) or "未知物品"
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
					if HAS_AUCTIONATOR and Auctionator.API.v1.GetVendorPriceByItemID then
						for _, version in ipairs(allVersions) do
							local vp = Auctionator.API.v1.GetVendorPriceByItemID("DFCN_PatronOffers", version.itemID)
							if vp and vp > 0 then
								hasVendorPrice = true
								vendorPrice = vp
								break
							end
						end
					end
					if hasVendorPrice then
						GameTooltip:AddLine("缺少材料|cffff0000（NPC售卖材料）|r")
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format("需要购买 %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format("NPC售价：%s", GetMoneyString(vendorPrice, true)), 1, 1, 1)
						GameTooltip:Show()
						return
					end
					local playerHas = GetReagentCount(cheapestItemID, cheapestQuality)
					if #allVersions > 1 then
						GameTooltip:AddLine("当前 |cff00ff00" .. cheapestQuality .. "星材料|r 成本最低")
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format("需要购买 %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format("当前拥有 %d 个", playerHas), 0.7, 0.7, 0.7)
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine("各品质价格：", 0.8, 0.8, 0.8)
						for _, version in ipairs(allVersions) do
							local price = CalculateItemValue(version.itemID) or 0
							local versionName = select(2, GetItemInfo(version.itemID)) or string.format("%d星材料", version.quality)
							local priceDisplay = (price == 0 and not HAS_AUCTIONATOR) and "|cffff0000请安装Auctionator获取价格数据|r" or GetMoneyString(price, true)
							GameTooltip:AddDoubleLine(versionName, priceDisplay, 1, 1, 1, 1, 1, 1)
						end
					else
						GameTooltip:AddLine("缺少材料")
						GameTooltip:AddLine(" ")
						GameTooltip:AddLine(string.format("需要购买 %d x %s", data.count, itemName), 1, 1, 1)
						GameTooltip:AddLine(string.format("当前拥有 %d 个", playerHas), 0.7, 0.7, 0.7)
						if cheapestPrice then
							GameTooltip:AddLine(" ")
							if cheapestPrice == 0 and not HAS_AUCTIONATOR then
								GameTooltip:AddLine("当前价格：|cffff0000请安装Auctionator获取价格数据|r", 1, 1, 1)
							else
								GameTooltip:AddLine(string.format("当前价格：%s", GetMoneyString(cheapestPrice, true)), 1, 1, 1)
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

	return true
end

function ShowSummaryWindow()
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
		success = pcall(SummaryFrame.SetPoint, SummaryFrame, point, relativeTo, relativePoint, xOfs, yOfs)
	end

	if not success then
		SummaryFrame:ClearAllPoints()
		SummaryFrame:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0)
	end

	if UpdateSummaryWindow() then
		if scrollBar then scrollBar:SetValue(0) end
		SummaryFrame:Show()
		return true
	else
		SummaryFrame:Hide()
		return false
	end
end

function ui.cycleSortOrder(hid, reverse)
	if ui.sortBy ~= hid then
		ui.sortBy, ui.sortAsc = hid, not reverse
	elseif ui.sortAsc ~= reverse then
		ui.sortAsc = reverse
	else
		ui.sortBy = nil
	end

	if ui.sortBy and ui.sortArrow then
		ui.sortArrow:SetParent(ui.headers[ui.sortBy])
		ui.sortArrow:ClearAllPoints()
		ui.sortArrow:SetPoint("LEFT", ui.headers[ui.sortBy]:GetFontString(), "RIGHT", 3, 0)
		ui.sortArrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
	end
	if ui.sortArrow then
		ui.sortArrow:SetShown(not not ui.sortBy)
	end

	if craftHeader.arrow then
		craftHeader.arrow:SetShown(ui.sortBy == 1)
	end
	if costHeader.arrow then
		costHeader.arrow:SetShown(ui.sortBy == 2)
	end
	if rewardHeader.arrow then
		rewardHeader.arrow:SetShown(ui.sortBy == 3)
	end

	if ui.sortBy then
		if craftHeader.arrow then
			craftHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
		if costHeader.arrow then
			costHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 0 or 1, ui.sortAsc and 1 or 0)
		end
		if rewardHeader.arrow then
			rewardHeader.arrow:SetTexCoord(0, 1, ui.sortAsc and 0 or 1, ui.sortAsc and 1 or 0)
		end
	end

	confOrderList(ui.orderList, "sort")
	if SummaryFrame and SummaryFrame:IsShown() then
		UpdateSummaryWindow()
	end
end

SummaryFrame:RegisterEvent("BAG_UPDATE_DELAYED")
SummaryFrame:SetScript("OnEvent", function(self, event, ...)
	if event == "BAG_UPDATE_DELAYED" then
		if self.autoUseTimer then
			self.autoUseTimer:Cancel()
			self.autoUseTimer = nil
		end
		self.autoUseTimer = C_Timer.NewTimer(1, function()
			self.autoUseTimer = nil
			if DFCN_PatronOffersDB.autoOpenRewardItems then
				local autoUseItems = {246585, 227713}
				local now = GetTime()
				if not self.lastAutoUseTime or now - self.lastAutoUseTime > 1 then
					local inInstance = IsInInstance()
					if not inInstance then
						local used = false
						for bag = 0, NUM_BAG_SLOTS do
							for slot = 1, C_Container.GetContainerNumSlots(bag) do
								local itemID = C_Container.GetContainerItemID(bag, slot)
								for _, targetID in ipairs(autoUseItems) do
									if itemID == targetID then
										if not InCombatLockdown() then
											local hasFreeSlot = false
											for checkBag = 0, NUM_BAG_SLOTS do
												local freeSlots = C_Container.GetContainerNumFreeSlots(checkBag)
												if freeSlots and freeSlots > 0 then
													hasFreeSlot = true
													break
												end
											end

											local itemLink = select(2, C_Item.GetItemInfo(targetID))
											if not itemLink then
												itemLink = "|Hitem:" .. targetID .. "|h[物品" .. targetID .. "]|h"
											end
											local iconPath = select(10, C_Item.GetItemInfo(targetID))
											local itemIconTag = iconPath and ("|T" .. iconPath .. ":14:14|t") or ""

											if hasFreeSlot then
												C_Container.UseContainerItem(bag, slot)
												print("|T5747318:14:14|t|cff00ffff [提醒]|r 已为你自动打开客人订单奖励物品 " .. itemIconTag .. itemLink)
											else
												print("|T5747318:14:14|t[信息] 背包已满，无法自动打开" .. itemIconTag .. itemLink)
											end

											self.lastAutoUseTime = now
											used = true
											break
										end
									end
								end
								if used then break end
							end
							if used then break end
						end
					end
				end
			end

			if self:IsShown() then
				UpdateSummaryWindow()
			end
		end)
	end
end)

local function updateSummaryVisibility()
	if ui.manualSummaryOpen then
		if (not ui.orderList or #ui.orderList == 0) and orderListBackup then
			ui.orderList = CopyTable(orderListBackup)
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

	if (not ui or not ui.orderList or #ui.orderList == 0) and orderListBackup then
		ui.orderList = CopyTable(orderListBackup)
		if SummaryFrame and SummaryFrame:IsShown() then
			UpdateSummaryWindow()
		end
	end

	if not ui or not ui.orderList or #ui.orderList == 0 then
		if SummaryFrame then SummaryFrame:Hide() end
		return
	end

	ShowSummaryWindow()
end

local function setupHooks()
	ProfessionsFrame.OrdersPage:HookScript("OnShow", function()
		if ui and ui.orderList and #ui.orderList > 0 then
			local success, result = pcall(CopyTable, ui.orderList)
			if success then
				orderListBackup = result
			else
				orderListBackup = nil
			end
		end
	end)

	ProfessionsFrame:HookScript("OnHide", updateSummaryVisibility)

	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(_, ot)
		local show = ot == 3 and not IsModifiedClick("ALT-SHIFT-BOOM")
		ui.root:SetShown(show)
		if not show then
			updateSummaryVisibility()
		else
			if SummaryFrame and not ui.manualSummaryOpen then
				SummaryFrame:Hide()
			end
		end
	end)

	for _, row in ipairs(SummaryFrame.rows or {}) do
		if row then
			row:SetScript("OnMouseDown", function(self, button)
				if button == "LeftButton" then
					local orderInfo = self.orderInfo
					if orderInfo then
						if ui and ui.orderList and #ui.orderList > 0 then
							orderListBackup = CopyTable(ui.orderList)
						end

						if SummaryFrame and not ui.manualSummaryOpen then
							SummaryFrame:Hide()
						end

						local recipeID = orderInfo.recipeInfo.recipeID
						if recipeID then
							local professionInfo = C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeID)
							if professionInfo and professionInfo.parentProfessionID then
								local tradeSkillID = professionInfo.parentProfessionID
								C_TradeSkillUI.OpenTradeSkill(tradeSkillID)
								C_Timer.After(0.5, function()
									if ProfessionsFrame:IsShown() then
										ProfessionsFrame.OrdersPage:SetCraftingOrderType(3)
										SafeViewOrder(orderInfo)
									end
								end)
							end
						end
					end
				end
			end)
		end
	end
end

C_Timer.After(1, function()
	setupHooks()

	C_Timer.After(3, function()
		updateSummaryVisibility()
	end)
end)

local orig_syncOrderList = syncOrderList
function syncOrderList(cause)
	orig_syncOrderList(cause)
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

if not ProfessionsAutoCompleteFrame then
	ProfessionsAutoCompleteFrame = CreateFrame("Frame")
	ProfessionsAutoCompleteFrame.checkTimer = nil
	ProfessionsAutoCompleteFrame:RegisterEvent("TRADE_SKILL_CRAFT_BEGIN")
	ProfessionsAutoCompleteFrame:RegisterEvent("TRADE_SKILL_CLOSE")
	ProfessionsAutoCompleteFrame:SetScript("OnEvent", function(self, event, ...)
		if event == "TRADE_SKILL_CRAFT_BEGIN" then
			self:StartOrderCompletionCheck()
		elseif event == "TRADE_SKILL_CLOSE" then
			self:StopCheckTimer()
		end
	end)

	function ProfessionsAutoCompleteFrame:StartOrderCompletionCheck()
		self:StopCheckTimer()
		self.checkPhase = 1
		self.checkTimer = C_Timer.NewTicker(0, function()
			self:CheckOrderState()
		end)
	end

	function ProfessionsAutoCompleteFrame:CheckOrderState()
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
				completeButton:Click()
				lastOrderSubmitTime = GetTime()
				self:StopCheckTimer()
			end
		end
	end

	function ProfessionsAutoCompleteFrame:StopCheckTimer()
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
		self:UnregisterEvent("ADDON_LOADED")
	elseif event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		C_Timer.After(5, function()
			syncOrderList("initial")
			lastKnownOrderCount = ui.orderList and #ui.orderList or 0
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
	local now = GetTime()
	if msg == lastPrintMsg and now - lastPrintTime < 3 then
		return
	end
	lastPrintMsg = msg
	lastPrintTime = now
	print(msg)
end

SLASH_DFPO1 = "/dfpo"
function SlashCmdList.DFPO(msg)
	local cmd = msg and msg:trim():lower() or ""
	if cmd ~= "auto" then
		PrintOnce("|T5747318:14:14|t|cff00ffff [信息]|r 用法：/dfpo auto - 全自动接单/制造订单")
		return
	end

	local now = GetTime()

	if now - lastOrderSubmitTime < 1 then
		return
	end

	if now - lastDfpoExecuteTime < 0.3 then
		return
	end
	lastDfpoExecuteTime = now



	local isCasting = UnitCastingInfo("player") or UnitChannelInfo("player")
	if isCasting then
		if not castingWarningSent then
			castingWarningSent = true
		end
		return
	else
		if castingWarningSent then
			lastCastingEndTime = now
			castingWarningSent = false
		end
	end

	local claimedOrder = C_CraftingOrders.GetClaimedOrder()
	if claimedOrder and claimedOrder.orderType == 3 then
		local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
		local orderView = ordersPage and ordersPage.OrderView
		local inDetail = orderView and orderView:IsShown()
		local currentOrder = inDetail and (orderView.order or claimedOrder)

		if not inDetail or (currentOrder and currentOrder.orderID ~= claimedOrder.orderID) then
			SafeViewOrder(claimedOrder)
			PrintOnce("|T5747318:14:14|t|cff00ffff [信息]|r 检测到已接客人订单，正在打开...")
			return
		end
	end

	if SummaryFrame and SummaryFrame:IsShown() and SummaryFrame.rows and #SummaryFrame.rows > 0 then
		local orderToOpen = nil
		for _, row in ipairs(SummaryFrame.rows) do
			if row and row.orderInfo and row.orderInfo.orderType == 3 then
				local orderID = row.orderInfo.orderID
				local isSelected = checkedOrders[orderID] == nil or checkedOrders[orderID]
				if isSelected and not IsOrderMissingReagents(row.orderInfo) then
					orderToOpen = row.orderInfo
					break
				end
			end
		end
		if orderToOpen then
			SummaryFrame:Hide()
			local success = OpenOrderFromSummaryRow(orderToOpen)
			if success then
				local name = orderToOpen.requestName or orderToOpen.plainName or "订单"
			else
				PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 无法自动打开客人订单（可能距离工作台太远）")
			end
		else
			PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 没有找到材料齐备的客人订单，请确认是否全部为低价材料")
		end
		return
	end

	local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
	local orderView = ordersPage and ordersPage.OrderView
	local inDetail = ProfessionsFrame and ProfessionsFrame:IsShown()
				  and ordersPage and ordersPage:IsShown()
				  and orderView and orderView:IsShown()
	if inDetail then
		local info = C_TradeSkillUI.GetBaseProfessionInfo()
		if info and info.profession and not C_TradeSkillUI.IsNearProfessionSpellFocus(info.profession) then
			PrintOnce("|T5747318:14:14|t|cff00ffff [提醒]|r 当前位置距离制造工作台太远，无法进行客人订单自动化操作。")
			return
		end

		local startButton = orderView.OrderInfo.StartOrderButton
		local createButton = orderView.CreateButton

		local currentOrder = orderView.order
		if not currentOrder or (not currentOrder.productItem and not currentOrder.requestName) then
			currentOrder = C_CraftingOrders.GetClaimedOrder()
		end

		if currentOrder and currentOrder.orderType ~= 3 then
			PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 当前订单不是客人订单，自动化操作已停止。")
			return
		end

		local orderDisplay = currentOrder and (currentOrder.requestName or currentOrder.plainName or "订单") or "订单"

		if createButton and createButton:IsShown() and createButton:IsEnabled() then
			local nowTime = GetTime()
			if nowTime - lastCastingEndTime > 1 then
				createButton:Click()
				PrintOnce("|T5747318:14:14|t|cff00ffff [信息]|r 自动开始制造该客人订单")
			end
		elseif startButton and startButton:IsShown() and startButton:IsEnabled() then
			startButton:Click()
			PrintOnce("|T5747318:14:14|t|cff00ffff [信息]|r 自动接取客人订单：" .. orderDisplay)
		else
			PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 没有找到可制造的客人订单，请检查是否低价材料不足、配方未学习或需消耗专注")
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
			local isSelected = checkedOrders[orderID] == nil or checkedOrders[orderID]
			if isSelected and not IsOrderMissingReagents(orderInfo) then
				selectedOrder = orderInfo
				break
			end
		end
	end
		if selectedOrder then
			local name = selectedOrder.requestName or selectedOrder.plainName or "订单"
			local found = false
			for _, row in ipairs(ui.rows) do
				if row and row.orderInfo == selectedOrder then
					row.root:Click()
					found = true
					break
				end
			end
			if not found then
				ProfessionsFrame.OrdersPage:ViewOrder(selectedOrder)
			end
		else
			PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 订单列表中没有材料齐备的订单")
		end
		return
	end

	PrintOnce("|T5747318:14:14|t|cffff0000 [错误]|r 无法执行自动化操作：当前不在订单列表、购物助手或订单详情页")
end

local lastAutoSwitchTime = 0
local function SwitchToCustomerOrdersComplete()
	if not DFCN_PatronOffersDB.autoSwitchToCustomer then return end

	local frame = ProfessionsFrame
	if not frame or not frame:IsShown() then return end

	local tabSystem = frame.TabSystem
	if not tabSystem then return end

	if tabSystem.SelectTabByID then
		tabSystem:SelectTabByID(3)
	else
		for i = 1, tabSystem:GetNumChildren() do
			local child = select(i, tabSystem:GetChildren())
			if child and child.GetTabID and child:GetTabID() == 3 then
				child:Click()
				break
			end
		end
	end

	C_Timer.After(0, function()
		local ordersPage = ProfessionsFrame and ProfessionsFrame.OrdersPage
		if ordersPage and ordersPage.SetCraftingOrderType then
			ordersPage:SetCraftingOrderType(3)
		end
	end)
end

hooksecurefunc(ProfessionsFrame, "Show", function()
	local now = GetTime()
	if now - lastAutoSwitchTime > 1.5 then
		lastAutoSwitchTime = now
		C_Timer.After(0, SwitchToCustomerOrdersComplete)
	end
end)

C_Timer.After(0, function()
	if ProfessionsFrame and ProfessionsFrame:IsShown() then
		SwitchToCustomerOrdersComplete()
	end
end)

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
		OnAuctionHouseShow()
	elseif event == "AUCTION_HOUSE_CLOSED" then
		OnAuctionHouseClosed()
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