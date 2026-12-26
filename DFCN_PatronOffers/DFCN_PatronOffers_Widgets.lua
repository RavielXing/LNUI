local ADDON_NAME, T = ...
local S = T.shared
local BASE_TO_MIDNIGHT, CHILD_TO_CURRENCY_ID, COST_COLUMN_WIDTH, COST_COLUMN_XOFS = S.BASE_TO_MIDNIGHT, S.CHILD_TO_CURRENCY_ID, S.COST_COLUMN_WIDTH, S.COST_COLUMN_XOFS
local FINISHING_ITEM_ID, GameTooltip, GetEUIWSkin, GetNDuiBase, HasAuctionator = S.FINISHING_ITEM_ID, S.GameTooltip, S.GetEUIWSkin, S.GetNDuiBase, S.HasAuctionator
local L, MIDNIGHT_CHEST_ITEM_ID, MIDNIGHT_GOLDSTAR_ITEM_ID, MIDNIGHT_KNOWLEDGE_BY_PROF = S.L, S.MIDNIGHT_CHEST_ITEM_ID, S.MIDNIGHT_GOLDSTAR_ITEM_ID, S.MIDNIGHT_KNOWLEDGE_BY_PROF
local ORDER_COLUMN_WIDTH, PATRON_COLUMN_WIDTH, PATRON_COLUMN_XOFS, REWARD_COLUMN_WIDTH = S.ORDER_COLUMN_WIDTH, S.PATRON_COLUMN_WIDTH, S.PATRON_COLUMN_XOFS, S.REWARD_COLUMN_WIDTH
local REWARD_COLUMN_XOFS, RefreshHeaderFilterTexts, SilentPrint, SkinFrame = S.REWARD_COLUMN_XOFS, S.RefreshHeaderFilterTexts, S.SilentPrint, S.SkinFrame
local UPGRADE_PROF_MAP, checkedOrders, iterReagentOptions, ui = S.UPGRADE_PROF_MAP, S.checkedOrders, S.iterReagentOptions, S.ui
local userCheckedOverride = S.userCheckedOverride
local PRICE_AGE_ITEM_ID = S.PRICE_AGE_ITEM_ID
local MIDNIGHT_SKILLLINE_MIN_ID, UPGRADE_SKILLLINE_MIN_ID = S.MIDNIGHT_SKILLLINE_MIN_ID, S.UPGRADE_SKILLLINE_MIN_ID
local UPGRADE_SKILLLINE_MAX_ID, DEFAULT_REWARD_SKILLLINE_ID = S.UPGRADE_SKILLLINE_MAX_ID, S.DEFAULT_REWARD_SKILLLINE_ID
local PoolTake, PoolReturn
do
	local FreePools, Factories, Shadows, arrayMeta = {}, {}, {}, {__metatable = false}
	local function newWidgetArray()
		local list = setmetatable({}, arrayMeta)
		return list, list
	end
	local function shadowFor(widget)
		return Shadows[widget]
	end
	local function attachShadow(widget, data)
		Shadows[widget] = data
		Shadows[data] = widget
	end
	local function hideTooltipIfOwned(owner)
		if not GameTooltip:IsOwned(owner) then return end
		GameTooltip:Hide()
	end
	local function OrderRow_OnClick(self)
		ProfessionsFrame.OrdersPage:ViewOrder(shadowFor(self).orderInfo)
	end
	function Factories.OrderRowButton()
		local row, s = CreateFrame("Button"), {}
		row:Hide()
		row:SetSize(770, 54)
		local productBtn = PoolTake("SlotIcon", row)
		productBtn.root:SetSize(48, 48)
		productBtn.root:SetPoint("TOPLEFT", 2, -2)
		s.mainIcon = productBtn
		local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		nameText:SetPoint("TOPLEFT", productBtn.root, "TOPRIGHT", 4, -3)
		nameText:SetJustifyV("TOP")
		nameText:SetFont(GameFontNormal:GetFont(), 14)
		s.request = nameText
		local costText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		costText:SetPoint("TOPLEFT", COST_COLUMN_XOFS + 4, -18)
		costText:SetTextColor(1, 1, 1)
		s.craftingCost = costText
		local rewardText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		rewardText:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 4, -3)
		rewardText:SetJustifyV("TOP")
		s.reward = rewardText
		local patronText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		patronText:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -3)
		patronText:SetFont(patronText:GetFont(), 12)
		patronText:SetJustifyV("TOP")
		s.patron = patronText
		local timeText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		timeText:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -19)
		timeText:SetFont(timeText:GetFont(), 13)
		s.timeLeft = timeText
		local totalText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		totalText:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS + 4, -37)
		totalText:SetFont(totalText:GetFont(), 14)
		totalText:SetTextColor(1, 1, 1)
		s.totalReward = totalText
		local allProvidedText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		allProvidedText:SetPoint("LEFT", productBtn.root, "RIGHT", 4, -34)
		allProvidedText:SetText("|A:Professions-Icon-Customer:19:21:|a |cff00ff00" .. PROFESSIONS_CUSTOMER_ORDER_REAGENTS_ALL .. "|r")
		allProvidedText:SetJustifyV("MIDDLE")
		allProvidedText:SetHeight(16)
		s.artText = allProvidedText
		local readyCheck = row:CreateTexture(nil, "OVERLAY")
		readyCheck:SetSize(22, 22)
		readyCheck:SetAtlas("transmog-icon-tick-small")
		readyCheck:SetVertexColor(0, 1, 0)
		readyCheck:Hide()
		s.materialReady = readyCheck
		local readyText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		readyText:SetText(L"Ready")
		readyText:SetFont(GameFontNormal:GetFont(), 14)
		readyText:SetTextColor(0, 1, 0)
		readyText:Hide()
		s.materialReadyText = readyText
		local bg = row:CreateTexture(nil, "BACKGROUND", nil, -4)
		bg:SetAllPoints()
		bg:SetColorTexture(1, 1, 1, 0.025)
		s.root, s.evenBG, s.reagents, s.rewards = row, bg, {}, {}
		s.reagentsW = newWidgetArray()
		s.rewardsW = newWidgetArray()
		row:SetHighlightAtlas("talents-pvpflyout-rowhighlight")
		row:GetHighlightTexture():SetTextureSliceMargins(100, 10, 50, 10)
		row:GetHighlightTexture():SetVertexColor(0.1, 0.6, 1)
		row:SetScript("OnClick", OrderRow_OnClick)
		attachShadow(row, s)
		local redOverlay = row:CreateTexture(nil, "OVERLAY")
		redOverlay:SetAllPoints()
		redOverlay:SetColorTexture(0.85, 0.15, 0.15, 0.22)
		redOverlay:Hide()
		s.redOverlay = redOverlay
		local check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
		check:SetSize(30, 30)
		check:SetPoint("RIGHT", row, "RIGHT", -10, 0)
		check:SetScript("OnClick", function(self)
			local orderID = s.orderInfo and s.orderInfo.orderID
			if not orderID then return end
			local newVal = self:GetChecked()
			checkedOrders[orderID] = newVal
			userCheckedOverride[orderID] = newVal
			local rowData = shadowFor(self:GetParent())
			if rowData and rowData.redOverlay then
				rowData.redOverlay:SetShown(not newVal)
			end
			if ui.manualSummaryOpen and ui.updateFilterAndResync then
				ui.updateFilterAndResync()
			end
		end)
		check:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_DeselectCheckbox", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		check:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		s.checkbox = check
		return row
	end
	local function ReagentIcon_OnEnter(button)
		GameTooltip:SetOwner(button, "ANCHOR_BOTTOMRIGHT", -button:GetWidth(), -14)
		local s = shadowFor(button)
		if s.item then
			GameTooltip:SetHyperlink(type(s.item) == "number" and ("item:" .. s.item) or s.item)
		elseif s.currency then
			GameTooltip:SetCurrencyByID(s.currency)
		end
		local counts = ""
		for _, count, quality in iterReagentOptions, s.altReagents do
			if count > 0 then
				counts = counts ~= "" and (counts .. " / " .. count .. (quality or "")) or (count .. (quality or ""))
			end
		end
		if counts ~= "" or s.extraText then
			GameTooltip:AddLine(" ")
		end
		if counts ~= "" then
			GameTooltip:AddLine(NORMAL_FONT_COLOR_CODE .. L"Available:" .. "|r " .. HIGHLIGHT_FONT_COLOR_CODE .. counts, 1, 1, 1)
		end
		if s.extraText then
			local color = NORMAL_FONT_COLOR
			GameTooltip:AddLine(s.extraText, color.r, color.g, color.b, 1)
		end
		GameTooltip:Show()
	end
	function Factories.SlotIcon()
		local widget, s = CreateFrame("Frame"), {}
		widget:SetSize(32, 32)
		widget:Hide()
		local icon = widget:CreateTexture(nil, "ARTWORK")
		icon:SetAllPoints()
		icon:SetTexture("Interface/Icons/Temp")
		s.icon = icon
		local countText = widget:CreateFontString(nil, "ARTWORK", "NumberFontNormal")
		countText:SetJustifyH("RIGHT")
		countText:SetPoint("BOTTOMRIGHT", -2, 2)
		s.count = countText
		local border = widget:CreateTexture(nil, "ARTWORK", nil, 2)
		border:SetAllPoints()
		border:SetAtlas("Professions-Slot-Frame")
		s.border = border
		local mask = widget:CreateMaskTexture()
		mask:SetTexture("Interface/FrameGeneral/UIFrameIconMask")
		mask:SetAllPoints(icon)
		icon:AddMaskTexture(mask)
		s.root = widget
		widget:SetPropagateMouseMotion(true)
		widget:SetPropagateMouseClicks(true)
		widget:SetScript("OnEnter", ReagentIcon_OnEnter)
		widget:SetScript("OnLeave", hideTooltipIfOwned)
		attachShadow(widget, s)
		return widget
	end
	local function SortHeader_OnClick(self, button)
		ui.cycleSortOrder(self:GetID(), button == "RightButton")
	end
	function Factories.OrderListRoot()
		local h = {}
		local root = CreateFrame("Frame", "DFCN_PatronOffersRoot", ProfessionsFrame.OrdersPage.BrowseFrame)
		root:SetSize(800, 543)
		root:Hide()
		local backdrop = root:CreateTexture(nil, "BACKGROUND")
		backdrop:SetPoint("TOPLEFT", 3, -0.5)
		backdrop:SetPoint("BOTTOMRIGHT", -4, 0)
		backdrop:SetAtlas("auctionhouse-background-index", false)
		local btn = CreateFrame("Button", nil, root)
		btn:SetPoint("TOPRIGHT", root:GetParent(), "TOPRIGHT", -40, -50)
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
		local function UpdateVersionButtonColor(btn)
			local currentChild = C_TradeSkillUI.GetProfessionChildSkillLineID()
			local normalTex = btn:GetNormalTexture()
			if not normalTex then return end
			if currentChild and currentChild >= MIDNIGHT_SKILLLINE_MIN_ID then
				normalTex:SetVertexColor(0.9, 0.9, 0.1)
			else
				normalTex:SetVertexColor(0.9, 0.1, 0.1)
			end
		end
		ui.UpdateVersionButtonColor = UpdateVersionButtonColor
		local versionToggleBtn = CreateFrame("Button", nil, root)
		versionToggleBtn:SetSize(30, 30)
		versionToggleBtn:SetPoint("RIGHT", btn, "LEFT", -2, 0)
		versionToggleBtn:SetNormalAtlas("decor-placement-list-active")
		versionToggleBtn:SetHighlightAtlas("decor-placement-list-active")
		local highlightTex = versionToggleBtn:GetHighlightTexture()
		if highlightTex then
			highlightTex:SetVertexColor(0.9, 0.9, 0.1)
		end
		UpdateVersionButtonColor(versionToggleBtn)
		versionToggleBtn:SetScript("OnClick", function()
			if InCombatLockdown() then return end
			local currentChild = C_TradeSkillUI.GetProfessionChildSkillLineID()
			if not currentChild or currentChild == 0 then return end
			local targetChild = nil
			if currentChild < MIDNIGHT_SKILLLINE_MIN_ID then
				targetChild = UPGRADE_PROF_MAP[currentChild]
				if not targetChild then
					local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(currentChild)
					local baseID = info and info.parentProfessionID
					if baseID and BASE_TO_MIDNIGHT[baseID] then
						targetChild = BASE_TO_MIDNIGHT[baseID]
					end
				end
			else
				for low, high in pairs(UPGRADE_PROF_MAP) do
					if high == currentChild and low >= UPGRADE_SKILLLINE_MIN_ID and low <= UPGRADE_SKILLLINE_MAX_ID then
						targetChild = low
						break
					end
				end
				if not targetChild then
					for low, high in pairs(UPGRADE_PROF_MAP) do
						if high == currentChild then
							targetChild = low
							break
						end
					end
				end
			end
			if not targetChild then return end
			C_TradeSkillUI.SetProfessionChildSkillLineID(targetChild)
			local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			if profInfo and ProfessionsFrame and ProfessionsFrame.SetProfessionInfo then
				ProfessionsFrame:SetProfessionInfo(profInfo, false)
			end
			if ProfessionsFrame and ProfessionsFrame.OrdersPage then
				ProfessionsFrame.OrdersPage:SetCraftingOrderType(3)
				if ui.root and ui.root:IsShown() and S.refreshOrderList then
					S.refreshOrderList("profession-changed")
				end
			end
			UpdateVersionButtonColor(versionToggleBtn)
			if GameTooltip:IsOwned(versionToggleBtn) and GameTooltip:IsShown() then
				versionToggleBtn:GetScript("OnEnter")(versionToggleBtn)
			end
		end)
		versionToggleBtn:SetScript("OnEnter", function(self)
			UpdateVersionButtonColor(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			local currentChild = C_TradeSkillUI.GetProfessionChildSkillLineID()
			if currentChild and currentChild < MIDNIGHT_SKILLLINE_MIN_ID then
				GameTooltip:SetText(L"Switch TWW")
			else
				GameTooltip:SetText(L"Switch Mightlight")
			end
			GameTooltip:Show()
		end)
		versionToggleBtn:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.versionToggleBtn = versionToggleBtn
		local function GetDataFreshness()
			local cbUnlearned, cbNeedFocus, cbProfitBelow, editBox
			if not HasAuctionator() then return nil end
			local itemID = PRICE_AGE_ITEM_ID
			local age = Auctionator.API.v1.GetAuctionAgeByItemID("DFCN_PatronOffers", itemID)
			if age then
				local days = math.floor(age + 0.5)
				if days == 0 then return L"Today"
				elseif days == 1 then return L"1DayAgo"
				else return string.format(L"DaysAgo", days) end
			else
				return L"NoData"
			end
		end
		local function GetColoredFreshness(freshness)
			if freshness == L"Today" then
				return "|cFF00FF00" .. freshness .. "|r"
			elseif freshness:find(L"NoData") then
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
		local function UpdatePriceSourceLabel()
			if HasAuctionator() then
				fsTitle:SetPoint("TOP", btn, "TOP", 0, -5)
				fsTitle:SetText(L"Price Source: Auctionator")
				local freshness = GetDataFreshness()
				local coloredFreshness = GetColoredFreshness(freshness)
				fsSub:SetText(L"AH Scan Time: " .. coloredFreshness)
			else
				fsSub:SetText("")
				fsTitle:ClearAllPoints()
				fsTitle:SetPoint("CENTER", btn, "CENTER", 0, 0)
				fsTitle:SetText(L"Price Source: Missing Auctionator")
			end
		end
		UpdatePriceSourceLabel()
		root:SetScript("OnShow", function()
			UpdatePriceSourceLabel()
		end)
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
		buttonText:SetText(L"Patron Filters | Settings")
		filterDropdownButton.text = buttonText
		local arrow = filterDropdownButton:CreateTexture(nil, "OVERLAY")
		arrow:SetPoint("RIGHT", -6, 2)
		arrow:SetSize(16, 16)
		arrow:SetAtlas("UI-Journeys-Delve-Arrow-down-pressed")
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
		local currencyDisplay = CreateFrame("Frame", nil, root, "BackdropTemplate")
		if currencyDisplay then
			currencyDisplay:SetPoint("LEFT", filterDropdownButton, "RIGHT", 2, 0)
			currencyDisplay:SetSize(75, 25)
			currencyDisplay:SetBackdrop({
				bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				tile = true, tileSize = 16, edgeSize = 16,
				insets = { left = 3, right = 3, top = 3, bottom = 3 }
			})
			currencyDisplay:SetBackdropColor(0, 0, 0, 0.7)
			currencyDisplay:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
			local currencyIcon = currencyDisplay:CreateTexture(nil, "OVERLAY")
			if currencyIcon then
				currencyIcon:SetSize(17, 17)
				currencyIcon:SetPoint("LEFT", 4, 0)
			end
			local currencyText = currencyDisplay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			if currencyText then
				currencyText:SetPoint("LEFT", currencyIcon, "RIGHT", 3, 0)
				currencyText:SetFont(GameFontNormal:GetFont(), 14, "OUTLINE")
				currencyText:SetTextColor(1, 1, 0.8)
			end
			currencyDisplay.currencyIcon = currencyIcon
			currencyDisplay.currencyText = currencyText
			currencyDisplay:Hide()
			ui.currencyDisplay = currencyDisplay
		end
		local filterDropdownPanel = CreateFrame("Frame", nil, ui.version:GetParent(), "BackdropTemplate")
		filterDropdownPanel:SetSize(265, 661)
		filterDropdownPanel:SetPoint("TOPLEFT", filterDropdownButton, "BOTTOMLEFT", 0, -2)
		filterDropdownPanel:SetBackdrop({
			bgFile = nil,
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
		filterDropdownPanel:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
		local bgTex = filterDropdownPanel:CreateTexture(nil, "BACKGROUND")
		bgTex:SetAllPoints()
		bgTex:SetColorTexture(0, 0, 0, 0.8)
		filterDropdownPanel:EnableMouse(true)
		filterDropdownPanel:SetFrameStrata("DIALOG")
		filterDropdownPanel:Hide()
		filterDropdownPanel:HookScript("OnShow", function(self)
			self:RegisterEvent("GLOBAL_MOUSE_DOWN")
		end)
		filterDropdownPanel:HookScript("OnHide", function(self)
			self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
		end)
		local rewardValuePanel, RefreshRewardValuePanel
		filterDropdownPanel:SetScript("OnEvent", function(self, event, button)
			if event == "GLOBAL_MOUSE_DOWN" and self:IsShown() then
				if not self:IsMouseOver(0,0,0,0) and not filterDropdownButton:IsMouseOver(0,0,0,0) and not rewardValuePanel:IsMouseOver(0,0,0,0) then
					self:Hide()
				end
			end
		end)
		filterDropdownPanel:HookScript("OnShow", function(self)
			for _, child in ipairs({self:GetChildren()}) do
				SkinFrame(child)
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
					ui.cbPerSpec.text:SetText(L"(No Profession) Enable Indep. Filter")
					ui.cbPerSpec:SetEnabled(false)
					ui.cbPerSpec:SetChecked(false)
				else
					ui.cbPerSpec.text:SetText(" |cff00ff00" .. profName .. L" Enable Indep. Filter")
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
				if activeFilters.unlearned == nil then activeFilters.unlearned = true end
				if activeFilters.needFocus == nil then activeFilters.needFocus = false end
				if activeFilters.profitBelow == nil then activeFilters.profitBelow = false end
				if activeFilters.profitThreshold == nil then activeFilters.profitThreshold = 0 end
				if activeFilters.showFilteredOrders == nil then activeFilters.showFilteredOrders = true end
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
			if ui.cbAutoOrderConc then
				local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
				local profID = profInfo and profInfo.professionID or 0
				local profName = profInfo and profInfo.professionName or ""
				if type(profID) ~= "number" or issecretvalue(profID) then profID = 0 end
				if type(profName) ~= "string" or issecretvalue(profName) then profName = "" end
				if profID == 0 or profName == "" then
					ui.cbAutoOrderConc.text:SetText(L"(No Profession)")
					ui.cbAutoOrderConc:SetEnabled(false)
					ui.cbAutoOrderConc:SetChecked(false)
				else
					ui.cbAutoOrderConc.text:SetText(string.format(L"Auto-Use Concentration %s", "|cff00ff00[ " .. profName .. " ]|r"))
					ui.cbAutoOrderConc:SetEnabled(true)
					ui.cbAutoOrderConc:SetChecked(S.IsOrderAutoConcentrationEnabled(profID))
				end
			end
			if filterDropdownButton and filterDropdownButton.text then
				local hasFilter = activeFilters.unlearned or activeFilters.needFocus or activeFilters.profitBelow
				filterDropdownButton.text:SetTextColor(hasFilter and 1 or 1, hasFilter and 0 or 1, hasFilter and 0 or 1)
			end
			if ui.cbAutoAdjustWithAH then
				ui.cbAutoAdjustWithAH:SetChecked(DFCN_PatronOffersDB.autoAdjustWithAH)
			end
			if ui.cbAutoEquipTool then
				ui.cbAutoEquipTool:SetChecked(DFCN_PatronOffersDB.autoEquipProficiencyTool)
			end
			if ui.cbAutoBuyVendor then
				ui.cbAutoBuyVendor:SetChecked(DFCN_PatronOffersDB.autoBuyVendorItems)
			end
			if ui.cbAutoCompleteAll then
				ui.cbAutoCompleteAll:SetChecked(DFCN_PatronOffersDB.autoCompleteAllOrders)
			end
			if ui.cbShowFilteredOrders then
				ui.cbShowFilteredOrders:SetChecked(activeFilters.showFilteredOrders)
			end
			if ui.cbIgnorePriceDiff then
				ui.cbIgnorePriceDiff:SetChecked(DFCN_PatronOffersDB.ignorePriceDiff)
			end
			if ui.thresholdEditBox then
				ui.thresholdEditBox:SetText(tostring(DFCN_PatronOffersDB.priceDiffThreshold / 10000))
			end
			if ui.cbAutoOptimalFinishing then
				if not DFCN_PatronOffersDB.ignorePriceDiff then
					DFCN_PatronOffersDB.enableOptimalFinishing = false
				end
				ui.cbAutoOptimalFinishing:SetChecked(DFCN_PatronOffersDB.enableOptimalFinishing)
			end
			if ui.cbAutoShoppingSearch then
				ui.cbAutoShoppingSearch:SetChecked(DFCN_PatronOffersDB.autoShoppingSearch)
			end
			if ui.cbAutoMailManagement then
				ui.cbAutoMailManagement:SetChecked(DFCN_PatronOffersDB.autoMailManagement)
			end
			if ui.cbAutoUseFinishing then
				ui.cbAutoUseFinishing:SetChecked(DFCN_PatronOffersDB.autoUseFinishingItem)
			end
			if ui.finishingThresholdEdit then
				ui.finishingThresholdEdit:SetText(tostring(DFCN_PatronOffersDB.finishingItemThreshold / 10000))
			end
			if ui.cbSilentMode then
				ui.cbSilentMode:SetChecked(DFCN_PatronOffersDB.silentMode)
			end
			if ui.cbEnableRecipeToolSwitch then
				ui.cbEnableRecipeToolSwitch:SetChecked(DFCN_PatronOffersDB.enableRecipeToolSwitch)
			end
			if ui.cbAutoSwitchActionBar then
				ui.cbAutoSwitchActionBar:SetChecked(DFCN_PatronOffersDB.autoSwitchActionBar)
				ui.actionBarPageEdit:SetText(tostring(DFCN_PatronOffersDB.switchActionBarPage))
				ui.cbAutoSwitchActionBar:SetScript("OnClick", function(self)
					local checked = self:GetChecked()
					DFCN_PatronOffersDB.autoSwitchActionBar = checked
					if InCombatLockdown() then return end
					if checked then
						if ui and ui.root and ui.root:IsShown() then
							local page = DFCN_PatronOffersDB.switchActionBarPage
							if page and page >= 2 and page <= 6 then
								ChangeActionBarPage(page)
							end
						end
					else
						ChangeActionBarPage(1)
					end
				end)
				ui.actionBarPageEdit:SetScript("OnEnterPressed", function(self)
					local val = tonumber(self:GetText()) or 2
					if val < 2 then val = 2 elseif val > 6 then val = 6 end
					DFCN_PatronOffersDB.switchActionBarPage = val
					self:SetText(tostring(val))
					self:ClearFocus()
					if DFCN_PatronOffersDB.autoSwitchActionBar and ui and ui.root and ui.root:IsShown() then
						local page = DFCN_PatronOffersDB.switchActionBarPage
						if page >= 2 and page <= 6 and not InCombatLockdown() then
							ChangeActionBarPage(page)
						end
					end
				end)
				ui.actionBarPageEdit:SetScript("OnEscapePressed", function(self)
					self:SetText(tostring(DFCN_PatronOffersDB.switchActionBarPage))
					self:ClearFocus()
				end)
				ui.actionBarPageEdit:SetScript("OnEditFocusLost", function(self)
					local val = tonumber(self:GetText()) or 2
					if val < 2 then val = 2 elseif val > 6 then val = 6 end
					DFCN_PatronOffersDB.switchActionBarPage = val
					self:SetText(tostring(val))
				end)
			end
			local function saveFilterValue(checkbox, key)
				local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
				local pid = profInfo and profInfo.professionID or 0
				local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
				local target = perSpec and (DFCN_PatronOffersDB.specFilters[pid] or {}) or DFCN_PatronOffersDB.filters
				if target.showFilteredOrders then
					wipe(checkedOrders)
				end
				target[key] = checkbox:GetChecked()
				updateFilterAndResync()
			end
			if cbUnlearned then
				cbUnlearned:SetScript("OnClick", function(self) saveFilterValue(self, "unlearned") end)
			end
			if ui.cbShowFilteredOrders then
				ui.cbShowFilteredOrders:SetScript("OnClick", function(self)
					local newValue = self:GetChecked()
					local profInfo = C_TradeSkillUI.GetBaseProfessionInfo()
					local pid = profInfo and profInfo.professionID or 0
					local perSpec = DFCN_PatronOffersDB.specEnabled and DFCN_PatronOffersDB.specEnabled[pid] or false
					local target = perSpec and (DFCN_PatronOffersDB.specFilters[pid] or {}) or DFCN_PatronOffersDB.filters
					if newValue ~= target.showFilteredOrders then
						wipe(checkedOrders)
					end
					saveFilterValue(self, "showFilteredOrders")
				end)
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
					if target.showFilteredOrders then
						wipe(checkedOrders)
					end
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
					if target.showFilteredOrders then
						wipe(checkedOrders)
					end
				end)
			end
			if cbShowFilteredOrders then
				cbShowFilteredOrders:SetChecked(activeFilters.showFilteredOrders)
			end
			RefreshHeaderFilterTexts(activeFilters)
			if ui.root and ui.root:IsVisible() then
				ui.forceResync = "filter-changed"
			else
				S.refreshOrderList("filter-changed")
			end
		end
		cbUnlearned = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbUnlearned:SetPoint("TOPLEFT", 8, -8)
		cbUnlearned:SetSize(22, 22)
		cbUnlearned.text = cbUnlearned:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbUnlearned.text:SetPoint("LEFT", cbUnlearned, "RIGHT", 0, 0)
		cbUnlearned.text:SetText(L"Hide Unlearned Orders")
		cbUnlearned:SetChecked(DFCN_PatronOffersDB.filters.unlearned)
		cbUnlearned:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_HideUnlearned", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbUnlearned:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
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
		cbNeedFocus.text:SetText(L"Hide Conc Orders")
		cbNeedFocus:SetChecked(DFCN_PatronOffersDB.filters.needFocus)
		cbNeedFocus:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_HideFocus", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbNeedFocus:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbNeedFocus:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.filters.needFocus = self:GetChecked()
			updateFilterAndResync()
		end)
		cbProfitBelow = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbProfitBelow:SetPoint("TOPLEFT", cbNeedFocus, "BOTTOMLEFT", 0, -4)
		cbProfitBelow:SetSize(22, 22)
		cbProfitBelow.text = cbProfitBelow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbProfitBelow.text:SetPoint("LEFT", cbProfitBelow, "RIGHT", 0, 0)
		cbProfitBelow.text:SetText(L"Hide Profit Below")
		cbProfitBelow:SetChecked(DFCN_PatronOffersDB.filters.profitBelow)
		cbProfitBelow:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_HideProfitBelow", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbProfitBelow:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbProfitBelow:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.filters.profitBelow = self:GetChecked()
			updateFilterAndResync()
		end)
		local cbPerSpec = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbPerSpec:SetPoint("TOPLEFT", cbProfitBelow, "BOTTOMLEFT", 0, -4)
		cbPerSpec:SetSize(22, 22)
		cbPerSpec.text = cbPerSpec:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbPerSpec.text:SetPoint("LEFT", cbPerSpec, "RIGHT", 0, 0)
		cbPerSpec.text:SetText(L"Enable Per-Profession Filter")
		cbPerSpec:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_PerProfessionFilter", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbPerSpec:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbPerSpec:SetScript("OnClick", function(self)
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			if not DFCN_PatronOffersDB.specEnabled then
				DFCN_PatronOffersDB.specEnabled = {}
			end
			DFCN_PatronOffersDB.specEnabled[professionID] = self:GetChecked()
			local activeTarget = (DFCN_PatronOffersDB.specEnabled[professionID])
				and (DFCN_PatronOffersDB.specFilters[professionID] or {})
				or DFCN_PatronOffersDB.filters
			if activeTarget.showFilteredOrders then
				wipe(checkedOrders)
			end
			updateFilterAndResync()
			if rewardValuePanel and rewardValuePanel:IsShown() then
				RefreshRewardValuePanel()
			end
		end)
		ui.cbPerSpec = cbPerSpec
		local cbShowFilteredOrders = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbShowFilteredOrders:SetPoint("TOPLEFT", cbPerSpec, "BOTTOMLEFT", 0, -4)
		cbShowFilteredOrders:SetSize(22, 22)
		cbShowFilteredOrders.text = cbShowFilteredOrders:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbShowFilteredOrders.text:SetPoint("LEFT", cbShowFilteredOrders, "RIGHT", 0, 0)
		cbShowFilteredOrders.text:SetText(L"Show Filtered Orders")
		cbShowFilteredOrders:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_ShowFiltered", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbShowFilteredOrders:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbShowFilteredOrders = cbShowFilteredOrders
		local dividerLine = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		dividerLine:SetPoint("TOPLEFT", cbShowFilteredOrders, "BOTTOMLEFT", 0, -42)
		dividerLine:SetPoint("TOPRIGHT", filterDropdownPanel, "TOPRIGHT", -15, -40)
		dividerLine:SetHeight(1)
		dividerLine:SetColorTexture(0.2, 0.2, 0.2, 1)
		local highlight = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		highlight:SetPoint("TOPLEFT", dividerLine, "TOPLEFT", 0, 1)
		highlight:SetPoint("TOPRIGHT", dividerLine, "TOPRIGHT", 0, 1)
		highlight:SetHeight(1)
		highlight:SetColorTexture(1, 1, 1, 0.3)
		local autoShowCheckbox = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		autoShowCheckbox:SetPoint("TOPLEFT", dividerLine, "BOTTOMLEFT", 0, -8)
		autoShowCheckbox:SetSize(22, 22)
		autoShowCheckbox.text = autoShowCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		autoShowCheckbox.text:SetPoint("LEFT", autoShowCheckbox, "RIGHT", 0, 0)
		autoShowCheckbox.text:SetText(L"Auto-Open Shopping Helper")
		autoShowCheckbox:SetChecked(DFCN_PatronOffersDB.autoShowSummary)
		autoShowCheckbox:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoOpenShopping", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		autoShowCheckbox:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		autoShowCheckbox:SetScript("OnClick", function(self)
			local isChecked = self:GetChecked()
			ui.autoShowSummary = isChecked
			DFCN_PatronOffersDB.autoShowSummary = isChecked
		end)
		ui.autoShowSummary = DFCN_PatronOffersDB.autoShowSummary
		ui.autoShowCheckbox = autoShowCheckbox
		local cbAutoSwitchToCustomer = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoSwitchToCustomer:SetPoint("TOPLEFT", autoShowCheckbox, "BOTTOMLEFT", 0, -4)
		cbAutoSwitchToCustomer:SetSize(22, 22)
		cbAutoSwitchToCustomer.text = cbAutoSwitchToCustomer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoSwitchToCustomer.text:SetPoint("LEFT", cbAutoSwitchToCustomer, "RIGHT", 0, 0)
		cbAutoSwitchToCustomer.text:SetText(L"Auto-Navigate to Patron Tab")
		cbAutoSwitchToCustomer:SetChecked(DFCN_PatronOffersDB.autoSwitchToCustomer)
		cbAutoSwitchToCustomer:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoNavigatePatron", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoSwitchToCustomer:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoSwitchToCustomer:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoSwitchToCustomer = self:GetChecked()
		end)
		ui.cbAutoSwitchToCustomer = cbAutoSwitchToCustomer
		local cbAutoOpenReward = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoOpenReward:SetPoint("TOPLEFT", cbAutoSwitchToCustomer, "BOTTOMLEFT", 0, -4)
		cbAutoOpenReward:SetSize(22, 22)
		cbAutoOpenReward.text = cbAutoOpenReward:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoOpenReward.text:SetPoint("LEFT", cbAutoOpenReward, "RIGHT", 0, 0)
		cbAutoOpenReward.text:SetText(L"Auto-Open Reward Chest")
		cbAutoOpenReward:SetChecked(DFCN_PatronOffersDB.autoOpenRewardItems)
		cbAutoOpenReward:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoOpenReward", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoOpenReward:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoOpenReward:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoOpenRewardItems = self:GetChecked()
		end)
		ui.cbAutoOpenReward = cbAutoOpenReward
		local cbAutoAdjustWithAH = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoAdjustWithAH:SetPoint("TOPLEFT", cbAutoOpenReward, "BOTTOMLEFT", 0, -4)
		cbAutoAdjustWithAH:SetSize(22, 22)
		cbAutoAdjustWithAH.text = cbAutoAdjustWithAH:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoAdjustWithAH.text:SetPoint("LEFT", cbAutoAdjustWithAH, "RIGHT", 0, 0)
		cbAutoAdjustWithAH.text:SetText(L"Force AH+Profession Side-by-Side")
		cbAutoAdjustWithAH:SetChecked(DFCN_PatronOffersDB.autoAdjustWithAH)
		cbAutoAdjustWithAH:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_ForceAHSideBySide", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoAdjustWithAH:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoAdjustWithAH:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoAdjustWithAH = self:GetChecked()
		end)
		ui.cbAutoAdjustWithAH = cbAutoAdjustWithAH
		local cbAutoEquipTool = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoEquipTool:SetPoint("TOPLEFT", cbAutoAdjustWithAH, "BOTTOMLEFT", 0, -4)
		cbAutoEquipTool:SetSize(22, 22)
		cbAutoEquipTool.text = cbAutoEquipTool:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoEquipTool.text:SetPoint("LEFT", cbAutoEquipTool, "RIGHT", 0, 0)
		cbAutoEquipTool.text:SetText(L"Auto-Equip Tool")
		cbAutoEquipTool:SetChecked(DFCN_PatronOffersDB.autoEquipProficiencyTool)
		cbAutoEquipTool:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoEquipTool", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoEquipTool:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoEquipTool:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoEquipProficiencyTool = self:GetChecked()
		end)
		ui.cbAutoEquipTool = cbAutoEquipTool
		local cbAutoBuyVendor = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoBuyVendor:SetPoint("TOPLEFT", cbAutoEquipTool, "BOTTOMLEFT", 0, -4)
		cbAutoBuyVendor:SetSize(22, 22)
		cbAutoBuyVendor.text = cbAutoBuyVendor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoBuyVendor.text:SetPoint("LEFT", cbAutoBuyVendor, "RIGHT", 0, 0)
		cbAutoBuyVendor.text:SetText(L"Auto-Buy Missing Vendor Mats")
		cbAutoBuyVendor:SetChecked(DFCN_PatronOffersDB.autoBuyVendorItems)
		cbAutoBuyVendor:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoBuyVendor", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoBuyVendor:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoBuyVendor:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoBuyVendorItems = self:GetChecked()
		end)
		ui.cbAutoBuyVendor = cbAutoBuyVendor
		local cbAutoCompleteAll = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoCompleteAll:SetPoint("TOPLEFT", cbAutoBuyVendor, "BOTTOMLEFT", 0, -4)
		cbAutoCompleteAll:SetSize(22, 22)
		cbAutoCompleteAll.text = cbAutoCompleteAll:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoCompleteAll.text:SetPoint("LEFT", cbAutoCompleteAll, "RIGHT", 0, 0)
		cbAutoCompleteAll.text:SetText(L"Auto-Complete")
		cbAutoCompleteAll:SetChecked(DFCN_PatronOffersDB.autoCompleteAllOrders)
		cbAutoCompleteAll:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoCompleteAll", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoCompleteAll:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoCompleteAll:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoCompleteAllOrders = self:GetChecked()
		end)
		ui.cbAutoCompleteAll = cbAutoCompleteAll
		local cbAutoSwitchActionBar = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoSwitchActionBar:SetPoint("TOPLEFT", cbAutoCompleteAll, "BOTTOMLEFT", 0, -4)
		cbAutoSwitchActionBar:SetSize(22, 22)
		cbAutoSwitchActionBar.text = cbAutoSwitchActionBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoSwitchActionBar.text:SetPoint("LEFT", cbAutoSwitchActionBar, "RIGHT", 0, 0)
		cbAutoSwitchActionBar.text:SetText(L"Auto-Switch Action Bar")
		cbAutoSwitchActionBar:SetChecked(DFCN_PatronOffersDB.autoSwitchActionBar)
		local function ShowActionBarTooltip(self)
			local pageNum = DFCN_PatronOffersDB.switchActionBarPage or 2
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(string.format(L"Tip_AutoSwitchActionBar", pageNum), nil, nil, nil, nil, true)
			GameTooltip:Show()
		end
		cbAutoSwitchActionBar:SetScript("OnEnter", ShowActionBarTooltip)
		cbAutoSwitchActionBar:SetScript("OnLeave", function() GameTooltip:Hide() end)
		local actionBarPageEdit = CreateFrame("EditBox", nil, filterDropdownPanel, "InputBoxTemplate")
		actionBarPageEdit:SetSize(20, 20)
		actionBarPageEdit:SetPoint("LEFT", cbAutoSwitchActionBar.text, "RIGHT", 4, 0)
		actionBarPageEdit:SetAutoFocus(false)
		actionBarPageEdit:SetNumeric(true)
		actionBarPageEdit:SetText(tostring(DFCN_PatronOffersDB.switchActionBarPage))
		local pageLabel = actionBarPageEdit:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		pageLabel:SetPoint("LEFT", actionBarPageEdit, "RIGHT", 2, 0)
		pageLabel:SetText(L"Tip_ActionBarPage")
		ui.cbAutoSwitchActionBar = cbAutoSwitchActionBar
		ui.actionBarPageEdit = actionBarPageEdit
		local cbIgnorePriceDiff = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbIgnorePriceDiff:SetPoint("TOPLEFT", cbAutoSwitchActionBar, "BOTTOMLEFT", 0, -4)
		cbIgnorePriceDiff:SetSize(22, 22)
		cbIgnorePriceDiff.text = cbIgnorePriceDiff:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbIgnorePriceDiff.text:SetPoint("LEFT", cbIgnorePriceDiff, "RIGHT", 0, 0)
		cbIgnorePriceDiff.text:SetText(L"Auto-Macro Ignore Rank Price ≤")
		cbIgnorePriceDiff:SetChecked(DFCN_PatronOffersDB.ignorePriceDiff)
		cbIgnorePriceDiff:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.ignorePriceDiff = self:GetChecked()
			updateFilterAndResync()
			if DFCN_PatronOffersDB.ignorePriceDiff then
				if ui and ui.orderList then
					for _, order in ipairs(ui.orderList) do
						if not (order.optimalMix and order.optimalMix.finishingItemID) and order.ignorePriceDiffConcentrationCost ~= nil
							and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
							order.concentrationCost = order.ignorePriceDiffConcentrationCost
						end
					end
				end
				if ui and ui.fullOrderBackup then
					for _, order in ipairs(ui.fullOrderBackup) do
						if not (order.optimalMix and order.optimalMix.finishingItemID) and order.ignorePriceDiffConcentrationCost ~= nil
							and (order.lameConcentrationCost == nil or order.lameConcentrationCost > 0) then
							order.concentrationCost = order.ignorePriceDiffConcentrationCost
						end
					end
				end
			else
				if DFCN_PatronOffersDB.enableOptimalFinishing then
					DFCN_PatronOffersDB.enableOptimalFinishing = false
				end
				if ui and ui.cbAutoOptimalFinishing then
					ui.cbAutoOptimalFinishing:SetChecked(false)
				end
				if ui and ui.orderList then
					for _, order in ipairs(ui.orderList) do
						order.concentrationCost = order.lameConcentrationCost or 0
					end
				end
				if ui and ui.fullOrderBackup then
					for _, order in ipairs(ui.fullOrderBackup) do
						order.concentrationCost = order.lameConcentrationCost or 0
					end
				end
			end
		end)
		cbIgnorePriceDiff:SetScript("OnEnter", function(self)
			local thresholdGold = (DFCN_PatronOffersDB.priceDiffThreshold or 10000) / 10000
			local tipText = string.format(
				L"Tip_IgnorePriceDiff",
				thresholdGold
			)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText("|cff88ff88" .. tipText .. "|r", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbIgnorePriceDiff:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbIgnorePriceDiff = cbIgnorePriceDiff
		local thresholdEditBox = CreateFrame("EditBox", nil, filterDropdownPanel, "InputBoxTemplate")
		thresholdEditBox:SetSize(32, 20)
		thresholdEditBox:SetPoint("LEFT", cbIgnorePriceDiff.text, "RIGHT", 4, 0)
		thresholdEditBox:SetAutoFocus(false)
		thresholdEditBox:SetNumeric(false)
		thresholdEditBox:SetText(tostring(DFCN_PatronOffersDB.priceDiffThreshold / 10000))
		thresholdEditBox:SetScript("OnEnterPressed", function(self)
		local val = math.min(tonumber(self:GetText()) or 0, 999)
		if val < 0 then val = 0 end
			DFCN_PatronOffersDB.priceDiffThreshold = math.floor(val * 10000)
			self:ClearFocus()
			updateFilterAndResync()
		end)
		thresholdEditBox:SetScript("OnEscapePressed", function(self)
			self:SetText(tostring(DFCN_PatronOffersDB.priceDiffThreshold / 10000))
			self:ClearFocus()
		end)
		thresholdEditBox:SetScript("OnEditFocusLost", function(self)
		local val = math.min(tonumber(self:GetText()) or 0, 999)
		if val < 0 then val = 0 end
		DFCN_PatronOffersDB.priceDiffThreshold = math.floor(val * 10000)
			updateFilterAndResync()
		end)
		ui.thresholdEditBox = thresholdEditBox
		local cbAutoOptimalFinishing = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoOptimalFinishing:SetPoint("TOPLEFT", cbIgnorePriceDiff, "BOTTOMLEFT", 0, -4)
		cbAutoOptimalFinishing:SetSize(22, 22)
		cbAutoOptimalFinishing.text = cbAutoOptimalFinishing:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoOptimalFinishing.text:SetPoint("LEFT", cbAutoOptimalFinishing, "RIGHT", 0, 0)
		cbAutoOptimalFinishing.text:SetText(L"Auto Use Optimal Finishing")
		cbAutoOptimalFinishing:SetChecked(DFCN_PatronOffersDB.enableOptimalFinishing)
		cbAutoOptimalFinishing:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoOptimalFinishing", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoOptimalFinishing:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoOptimalFinishing:SetScript("OnClick", function(self)
			local checked = self:GetChecked()
			DFCN_PatronOffersDB.enableOptimalFinishing = checked
			local synced = false
			if checked and not DFCN_PatronOffersDB.ignorePriceDiff then
				if ui and ui.cbIgnorePriceDiff then
					ui.cbIgnorePriceDiff:Click()
					synced = true
				else
					DFCN_PatronOffersDB.ignorePriceDiff = true
				end
			end
			if not synced then
				updateFilterAndResync()
			end
		end)
		ui.cbAutoOptimalFinishing = cbAutoOptimalFinishing
		local cbAutoShoppingSearch = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoShoppingSearch:SetPoint("TOPLEFT", cbAutoOptimalFinishing, "BOTTOMLEFT", 0, -4)
		cbAutoShoppingSearch:SetSize(22, 22)
		cbAutoShoppingSearch.text = cbAutoShoppingSearch:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoShoppingSearch.text:SetPoint("LEFT", cbAutoShoppingSearch, "RIGHT", 0, 0)
		cbAutoShoppingSearch.text:SetText(L"Auto-Search AH/Collect Mail")
		cbAutoShoppingSearch:SetChecked(DFCN_PatronOffersDB.autoShoppingSearch)
		cbAutoShoppingSearch:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoShoppingSearch = self:GetChecked()
		end)
		cbAutoShoppingSearch:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L'Tip_AutoSearchAH', nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoShoppingSearch:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbAutoShoppingSearch = cbAutoShoppingSearch
		local cbAutoMailManagement = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoMailManagement:SetPoint("TOPLEFT", cbAutoShoppingSearch, "BOTTOMLEFT", 0, -4)
		cbAutoMailManagement:SetSize(22, 22)
		cbAutoMailManagement.text = cbAutoMailManagement:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoMailManagement.text:SetPoint("LEFT", cbAutoMailManagement, "RIGHT", 0, 0)
		cbAutoMailManagement.text:SetText(L"Auto-Mail Management")
		cbAutoMailManagement:SetChecked(DFCN_PatronOffersDB.autoMailManagement)
		cbAutoMailManagement:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoMailManagement = self:GetChecked()
		end)
		cbAutoMailManagement:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoMailManagement", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoMailManagement:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbAutoMailManagement = cbAutoMailManagement
		local cbAutoUseFinishing = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoUseFinishing:SetPoint("TOPLEFT", cbAutoMailManagement, "BOTTOMLEFT", 0, -4)
		cbAutoUseFinishing:SetSize(22, 22)
		cbAutoUseFinishing.text = cbAutoUseFinishing:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoUseFinishing.text:SetPoint("LEFT", cbAutoUseFinishing, "RIGHT", 0, 0)
		cbAutoUseFinishing.text:SetText(L"Guest Materials ≥ ")
		cbAutoUseFinishing:SetChecked(DFCN_PatronOffersDB.autoUseFinishingItem)
		cbAutoUseFinishing:SetScript("OnEnter", function(self)
			local thresholdGold = (DFCN_PatronOffersDB.finishingItemThreshold or 1500 * 10000) / 10000
			local thresholdText = string.format("%dG", thresholdGold)
			local itemName = select(2, C_Item.GetItemInfo(FINISHING_ITEM_ID)) or L"Finishing Reagent"
			local itemIcon = select(10, C_Item.GetItemInfo(FINISHING_ITEM_ID)) or 133004
			local itemIconTag = string.format("|T%d:14:14|t", itemIcon)			
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(string.format(L"Tip_AutoUseFinishing", thresholdText, itemIconTag, itemName), nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoUseFinishing:SetScript("OnLeave", function() GameTooltip:Hide() end)
		cbAutoUseFinishing:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.autoUseFinishingItem = self:GetChecked()
			updateFilterAndResync()
		end)
		local finishingThresholdEdit = CreateFrame("EditBox", nil, filterDropdownPanel, "InputBoxTemplate")
		finishingThresholdEdit:SetSize(45, 20)
		finishingThresholdEdit:SetPoint("LEFT", cbAutoUseFinishing.text, "RIGHT", -2, 0)
		finishingThresholdEdit:SetAutoFocus(false)
		finishingThresholdEdit:SetNumeric(true)
		local initThresholdGold = DFCN_PatronOffersDB.finishingItemThreshold / 10000
		finishingThresholdEdit:SetText(tostring(initThresholdGold))
		finishingThresholdEdit:SetScript("OnEnterPressed", function(self)
			local val = tonumber(self:GetText()) or 0
			DFCN_PatronOffersDB.finishingItemThreshold = math.max(0, val * 10000)
			self:ClearFocus()
			updateFilterAndResync()
		end)
		finishingThresholdEdit:SetScript("OnEscapePressed", function(self)
			self:SetText(tostring(DFCN_PatronOffersDB.finishingItemThreshold / 10000))
			self:ClearFocus()
		end)
		finishingThresholdEdit:SetScript("OnEditFocusLost", function(self)
			local val = tonumber(self:GetText()) or 0
			DFCN_PatronOffersDB.finishingItemThreshold = math.max(0, val * 10000)
		end)
		local goldLabel2 = finishingThresholdEdit:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		goldLabel2:SetPoint("LEFT", finishingThresholdEdit, "RIGHT", 2, 0)
		goldLabel2:SetText(L"G use Finishing Item")
		ui.cbAutoUseFinishing = cbAutoUseFinishing
		ui.finishingThresholdEdit = finishingThresholdEdit
		local cbEnableRecipeToolSwitch = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbEnableRecipeToolSwitch:SetPoint("TOPLEFT", cbAutoUseFinishing, "BOTTOMLEFT", 0, -4)
		cbEnableRecipeToolSwitch:SetSize(22, 22)
		cbEnableRecipeToolSwitch.text = cbEnableRecipeToolSwitch:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbEnableRecipeToolSwitch.text:SetPoint("LEFT", cbEnableRecipeToolSwitch, "RIGHT", 0, 0)
		cbEnableRecipeToolSwitch.text:SetText(L"Enable Recipe Tool Switch")
		cbEnableRecipeToolSwitch:SetChecked(DFCN_PatronOffersDB.enableRecipeToolSwitch)
		cbEnableRecipeToolSwitch:SetScript("OnClick", function(self)
			local checked = self:GetChecked()
			DFCN_PatronOffersDB.enableRecipeToolSwitch = checked
			if checked then
				if T.InstallRecipeSchematicHook then T.InstallRecipeSchematicHook() end
				if T.InstallRecipeQualityHooks then T.InstallRecipeQualityHooks() end
			end
		end)
		cbEnableRecipeToolSwitch:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_EnableRecipeToolSwitch", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbEnableRecipeToolSwitch:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbEnableRecipeToolSwitch = cbEnableRecipeToolSwitch
		local cbAutoOrderConc = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbAutoOrderConc:SetPoint("TOPLEFT", cbEnableRecipeToolSwitch, "BOTTOMLEFT", 0, -4)
		cbAutoOrderConc:SetSize(22, 22)
		cbAutoOrderConc.text = cbAutoOrderConc:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbAutoOrderConc.text:SetPoint("LEFT", cbAutoOrderConc, "RIGHT", 0, 0)
		cbAutoOrderConc.text:SetText(L"(No Profession)")
		cbAutoOrderConc:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_AutoOrderConcentration", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbAutoOrderConc:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		cbAutoOrderConc:SetScript("OnClick", function(self)
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			if type(professionID) ~= "number" or issecretvalue(professionID) then professionID = 0 end
			if professionID == 0 then
				self:SetChecked(false)
				return
			end
			S.SetOrderAutoConcentration(professionID, self:GetChecked())
			updateFilterAndResync()
		end)
		ui.cbAutoOrderConc = cbAutoOrderConc
		local cbSilentMode = CreateFrame("CheckButton", nil, filterDropdownPanel, "UICheckButtonTemplate")
		cbSilentMode:SetPoint("TOPLEFT", cbAutoOrderConc, "BOTTOMLEFT", 0, -4)
		cbSilentMode:SetSize(22, 22)
		cbSilentMode.text = cbSilentMode:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cbSilentMode.text:SetPoint("LEFT", cbSilentMode, "RIGHT", 0, 0)
		cbSilentMode.text:SetText(L"Silent Mode")
		cbSilentMode:SetChecked(DFCN_PatronOffersDB.silentMode)
		cbSilentMode:SetScript("OnClick", function(self)
			DFCN_PatronOffersDB.silentMode = self:GetChecked()
		end)
		cbSilentMode:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L'Tip_SilentMode', nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		cbSilentMode:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		ui.cbSilentMode = cbSilentMode
		local separatorLine = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		separatorLine:SetPoint("TOPLEFT", cbSilentMode, "BOTTOMLEFT", 0, -8)
		separatorLine:SetPoint("TOPRIGHT", filterDropdownPanel, "TOPRIGHT", -15, -6)
		separatorLine:SetHeight(1)
		separatorLine:SetColorTexture(0.3, 0.3, 0.3, 1)
		local highlightLine = filterDropdownPanel:CreateTexture(nil, "OVERLAY")
		highlightLine:SetPoint("TOPLEFT", separatorLine, "TOPLEFT", 0, 1)
		highlightLine:SetPoint("TOPRIGHT", separatorLine, "TOPRIGHT", 0, 1)
		highlightLine:SetHeight(1)
		highlightLine:SetColorTexture(0.2, 0.2, 0.2, 1)
		local createMacroButton = CreateFrame("Button", nil, filterDropdownPanel, "GameMenuButtonTemplate")
		createMacroButton:SetSize(225, 28)
		createMacroButton:SetPoint("TOPLEFT", separatorLine, "BOTTOMLEFT", 10, -10)
		createMacroButton:SetText(L"Create DFPO Macro")
		createMacroButton:SetNormalFontObject(GameFontNormal)
		createMacroButton:SetHighlightFontObject(GameFontHighlight)
		local function TrySkin()
			local E = _G.ElvUI and unpack(_G.ElvUI)
			if E and E.Skins and E.Skins.HandleButton then
				E.Skins:HandleButton(createMacroButton)
				return true
			end
			local WSkin = GetEUIWSkin()
			if WSkin then
				pcall(WSkin.Button, createMacroButton)
				return true
			end
			local nduiB = GetNDuiBase()
			if nduiB then
				createMacroButton.dfpoNduiSkinned = true
				pcall(nduiB.Reskin, createMacroButton)
				return true
			end
		end
		local f = CreateFrame("Frame")
		f.elapsed = 0
		f:SetScript("OnUpdate", function(self, e)
			self.elapsed = self.elapsed + e
			if self.elapsed > 0.2 then
				if TrySkin() then
					self:SetScript("OnUpdate", nil)
				end
				self.elapsed = 0
			end
		end)
		local function CreateOrUpdateMacro()
			local macroName = "DFPO"
			local macroBody = L'#Craft order macro' .. '\n/dfpo auto\n' .. L'#Use item macro' .. '\n/click DFPO_AUTO\n' .. L'#Use transmog macro' .. '\n/run DFPO_UseTransmog()'
			local macroIcon = "UI_concentration"
			local existingIdx = nil
			for i = 1, 120 do
				local name = GetMacroInfo(i)
				if name == macroName then
					existingIdx = i
					break
				end
			end
			local success
			if existingIdx then
				success = EditMacro(existingIdx, macroName, macroIcon, macroBody)
			else
				success = CreateMacro(macroName, macroIcon, macroBody, nil)
			end
			if success then
				SilentPrint(L"Msg_MacroCreated")
			else
				SilentPrint(L"Msg_MacroError")
			end
		end
		createMacroButton:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_CreateDFPOMacro", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		createMacroButton:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		createMacroButton:SetScript("OnClick", function()
			CreateOrUpdateMacro()
			ShowMacroFrame()
			filterDropdownPanel:Hide()
		end)
		local rewardValueButton = CreateFrame("Button", nil, filterDropdownPanel, "GameMenuButtonTemplate")
		rewardValueButton:SetSize(225, 28)
		rewardValueButton:SetPoint("TOPLEFT", cbShowFilteredOrders, "BOTTOMLEFT", 12, -6)
		rewardValueButton:SetText(L"Order Reward Value")
		rewardValueButton:SetNormalFontObject(GameFontNormal)
		rewardValueButton:SetHighlightFontObject(GameFontHighlight)
		rewardValueButton:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Tip_OrderRewardValue", nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		rewardValueButton:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
		rewardValuePanel = CreateFrame("Frame", nil, filterDropdownPanel, "BackdropTemplate")
		rewardValuePanel:SetSize(155, 208)
		rewardValuePanel:SetPoint("BOTTOMLEFT", dividerLine, "TOPRIGHT", 13, 0)
		rewardValuePanel:SetBackdrop({
			bgFile = nil,
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
		rewardValuePanel:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
		local bgTex = rewardValuePanel:CreateTexture(nil, "BACKGROUND")
		bgTex:SetAllPoints()
		bgTex:SetColorTexture(0, 0, 0, 0.8)
		rewardValuePanel:EnableMouse(true)
		rewardValuePanel:SetFrameStrata("DIALOG")
		rewardValuePanel:Hide()
		local rewardValueStatus = rewardValuePanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		local statusFontPath, _, statusFontFlags = rewardValueStatus:GetFont()
		rewardValueStatus:SetFont(statusFontPath, 14, statusFontFlags)
		rewardValueStatus:SetPoint("TOPLEFT", rewardValuePanel, "TOPLEFT", 8, -11)
		rewardValueStatus:SetPoint("TOPRIGHT", rewardValuePanel, "TOPRIGHT", -8, -6)
		rewardValueStatus:SetJustifyH("CENTER")
		local function GetRewardValueProf()
			local childID = C_TradeSkillUI and C_TradeSkillUI.GetProfessionChildSkillLineID() or 0
			if childID == 0 then return nil end
			if childID >= MIDNIGHT_SKILLLINE_MIN_ID then return childID end
			return UPGRADE_PROF_MAP and UPGRADE_PROF_MAP[childID]
		end
		local rewardRows = {}
		for i = 1, 5 do
			local row = CreateFrame("Frame", nil, rewardValuePanel)
			row:SetSize(140, 28)
			if i == 1 then
				row:SetPoint("TOPLEFT", rewardValuePanel, "TOPLEFT", 8, -31)
			else
				row:SetPoint("TOPLEFT", rewardRows[i - 1], "BOTTOMLEFT", 0, -6)
			end
			local icon = CreateFrame("Button", nil, row)
			icon:SetSize(26, 26)
			icon:SetPoint("LEFT", row, "LEFT", 5, 0)
			icon.iconTex = icon:CreateTexture(nil, "ARTWORK")
			icon.iconTex:SetAllPoints()
			icon.iconTex:SetTexture("Interface/Icons/Temp")
			icon.iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			icon.badge = icon:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
			icon.badge:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0, 1)
			local badgeFontPath, badgeFontSize = icon.badge:GetFont()
			icon.badge:SetFont(badgeFontPath, badgeFontSize + 2, "OUTLINE")
			icon.badge:SetText("30")
			icon.badge:Hide()
			icon:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				local rs = self:GetParent().spec
				local ok = false
				if rs == 1 or rs == 2 then
					local prof = GetRewardValueProf() or DEFAULT_REWARD_SKILLLINE_ID
					local itemID = MIDNIGHT_KNOWLEDGE_BY_PROF[prof] and MIDNIGHT_KNOWLEDGE_BY_PROF[prof][rs]
					if itemID then
						GameTooltip:SetHyperlink("item:" .. itemID)
						ok = true
					end
				elseif rs == 3 then
					local prof = GetRewardValueProf()
					local currencyID = prof and CHILD_TO_CURRENCY_ID[prof]
					if currencyID then
						GameTooltip:SetCurrencyByID(currencyID)
						ok = true
					end
				elseif rs == 4 then
					GameTooltip:SetHyperlink("item:" .. MIDNIGHT_GOLDSTAR_ITEM_ID)
					ok = true
				else
					GameTooltip:SetHyperlink("item:" .. MIDNIGHT_CHEST_ITEM_ID)
					ok = true
				end
				if ok then
					GameTooltip:Show()
				end
			end)
			icon:SetScript("OnLeave", function()
				GameTooltip:Hide()
			end)
			local editBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
			editBox:SetSize(70, 20)
			editBox:SetPoint("LEFT", icon, "RIGHT", 8, 0)
			editBox:SetAutoFocus(false)
			editBox:SetNumericFullRange(true)
			local goldLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			goldLabel:SetPoint("LEFT", editBox, "RIGHT", 6, 0)
			goldLabel:SetText("G")
			row.spec = i
			row.icon = icon
			row.editBox = editBox
			rewardRows[i] = row
		end
		local function GetRewardValueTarget()
			local db = DFCN_PatronOffersDB
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			if (db.specEnabled or {})[professionID] then
				if not db.specRewardValues then db.specRewardValues = {} end
				if not db.specRewardValues[professionID] then db.specRewardValues[professionID] = {} end
				return db.specRewardValues[professionID]
			end
			return db
		end
		local function SaveRewardValue(row)
			local val = tonumber(row.editBox:GetText()) or 0
			local target = GetRewardValueTarget()
			local rs = row.spec
			if rs == 1 then
				target.knowledgeValue1 = val * 10000
			elseif rs == 2 then
				target.knowledgeValue2 = val * 10000
			elseif rs == 3 then
				target.currencyValue30 = val * 10000
			elseif rs == 4 then
				target.goldStarValue = val * 10000
			else
				target.chestValue = val * 10000
			end
			row.editBox:ClearFocus()
			S.refreshOrderList("filter-changed")
		end
		for i, row in ipairs(rewardRows) do
			row.editBox:SetScript("OnEnterPressed", function(self)
				SaveRewardValue(self:GetParent())
			end)
			row.editBox:SetScript("OnEscapePressed", function(self)
				local rs = self:GetParent().spec
				local target = GetRewardValueTarget()
				local val
				if rs == 1 then
					val = target.knowledgeValue1
				elseif rs == 2 then
					val = target.knowledgeValue2
				elseif rs == 3 then
					val = target.currencyValue30
				elseif rs == 4 then
					val = target.goldStarValue
				else
					val = target.chestValue
				end
				self:SetText(tostring((val or 0) / 10000))
				self:ClearFocus()
			end)
			row.editBox:SetScript("OnEditFocusLost", function(self)
				SaveRewardValue(self:GetParent())
			end)
		end
		local function UpdateRewardValueIcons()
			local prof = GetRewardValueProf() or DEFAULT_REWARD_SKILLLINE_ID
			local currencyID = CHILD_TO_CURRENCY_ID[prof]
			local specs = MIDNIGHT_KNOWLEDGE_BY_PROF[prof]
			for i, row in ipairs(rewardRows) do
				local rs = row.spec
				local icon
				if rs == 1 or rs == 2 then
					local itemID = specs and specs[rs]
					if itemID then
						icon = C_Item.GetItemIconByID(itemID)
					end
				elseif rs == 3 then
					if currencyID then
						local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(currencyID)
						icon = info and info.iconFileID
					end
				elseif rs == 4 then
					icon = C_Item.GetItemIconByID(MIDNIGHT_GOLDSTAR_ITEM_ID)
				else
					icon = C_Item.GetItemIconByID(MIDNIGHT_CHEST_ITEM_ID)
				end
				row.icon.iconTex:SetTexture(icon or "Interface/Icons/Temp")
				if rs == 3 then
					row.icon.badge:Show()
				else
					row.icon.badge:Hide()
				end
			end
		end
		local function UpdateRewardValueStatus()
			local db = DFCN_PatronOffersDB
			local professionInfo = C_TradeSkillUI.GetBaseProfessionInfo()
			local professionID = professionInfo and professionInfo.professionID or 0
			local profName = professionInfo and professionInfo.professionName or ""
			local enablePerSpec = (db.specEnabled or {})[professionID] or false
			if enablePerSpec then
				rewardValueStatus:SetText("|cff00ff00" .. profName .. "|r|cffffd100" .. L" Prof. Value" .. "|r")
			else
				rewardValueStatus:SetText(L"Generic Value")
			end
		end
		function RefreshRewardValuePanel()
			local target = GetRewardValueTarget()
			for i, row in ipairs(rewardRows) do
				local rs = row.spec
				local val
				if rs == 1 then
					val = target.knowledgeValue1
				elseif rs == 2 then
					val = target.knowledgeValue2
				elseif rs == 3 then
					val = target.currencyValue30
				elseif rs == 4 then
					val = target.goldStarValue
				else
					val = target.chestValue
				end
				row.editBox:SetText(tostring((val or 0) / 10000))
			end
			UpdateRewardValueIcons()
			UpdateRewardValueStatus()
		end
		rewardValuePanel:SetScript("OnShow", function(self)
			RefreshRewardValuePanel()
			for _, child in ipairs({self:GetChildren()}) do
				SkinFrame(child)
				for _, c in ipairs({child:GetChildren()}) do
					SkinFrame(c, c == child.icon)
				end
			end
			self:RegisterEvent("GLOBAL_MOUSE_DOWN")
		end)
		rewardValuePanel:SetScript("OnEvent", function(self, event, button)
			if event == "GLOBAL_MOUSE_DOWN" and self:IsShown() then
				if not self:IsMouseOver(0, 0, 0, 0) and not filterDropdownPanel:IsMouseOver(0, 0, 0, 0) then
					self:Hide()
				end
			end
		end)
		rewardValuePanel:SetScript("OnHide", function(self)
			self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
		end)
		rewardValueButton:SetScript("OnClick", function()
			if rewardValuePanel:IsShown() then
				rewardValuePanel:Hide()
			else
				rewardValuePanel:Show()
			end
		end)
		filterDropdownPanel:HookScript("OnHide", function()
			rewardValuePanel:Hide()
		end)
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
		manualOpenButton:SetSize(32, 32)
		manualOpenButton:SetPoint("LEFT", ui.version, "RIGHT", 2, 0)
		manualOpenButton:SetNormalAtlas("Perks-ShoppingCart")
		manualOpenButton:SetHighlightAtlas("Perks-ShoppingCart")
		local hlTex = manualOpenButton:GetHighlightTexture()
		local normalTex = manualOpenButton:GetNormalTexture()
		if hlTex then
			hlTex:SetVertexColor(1, 0.85, 0)
		end
		manualOpenButton:SetFrameLevel(manualOpenButton:GetFrameLevel() + 10)
		manualOpenButton:SetScript("OnClick", function()
			local sf = _G.DFCN_PatronOffersSummary
			if sf and sf:IsShown() then
				sf:Hide()
				ui.manualSummaryOpen = false
			else
				local success = S.ShowSummaryWindow and S.ShowSummaryWindow()
				if success then
					ui.manualSummaryOpen = true
				else
					ui.manualSummaryOpen = true
				end
			end
		end)
		manualOpenButton:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L"Toggle Shopping Helper")
			GameTooltip:Show()
		end)
		manualOpenButton:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
		end)
		local function addColumnHeader(id, x, width, text)
			local header = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", id)
			header:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
			header:SetPoint("TOPLEFT", x, 19)
			header:SetSize(width, 19)
			header:SetText(text)
			local fontString = header:GetFontString()
			fontString:SetFont(fontString:GetFont(), 13)
			header:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			header:SetScript("OnClick", SortHeader_OnClick)
			return header
		end
		ui.headerBaseTexts = ui.headerBaseTexts or {}
		ui.headerBaseTexts[1] = L"You craft/provide:"
		h[1] = addColumnHeader(1, 2, ORDER_COLUMN_WIDTH, L"You craft/provide:")
		h[2] = addColumnHeader(2, COST_COLUMN_XOFS + 1, COST_COLUMN_WIDTH, L"Profit:")
		h[3] = addColumnHeader(3, REWARD_COLUMN_XOFS + 1, REWARD_COLUMN_WIDTH, L"You receive:")
		h[4] = addColumnHeader(4, PATRON_COLUMN_XOFS + 1, 200, L"Patron/Time/Total Reward:")
		local sortArrowTexture = root:CreateTexture(nil, "ARTWORK", nil, 5)
		sortArrowTexture:SetAtlas("auctionhouse-ui-sortarrow", true)
		sortArrowTexture:Hide()
		ui.sortArrow = sortArrowTexture
		local clipFrame = CreateFrame("Frame", nil, root)
		clipFrame:SetPoint("TOPLEFT", 4, -2)
		clipFrame:SetPoint("BOTTOMRIGHT", -20, 0)
		clipFrame:SetClipsChildren(true)
		ui.clip = clipFrame
		local originFrame = CreateFrame("Frame", nil, clipFrame)
		originFrame:SetSize(1, 1)
		originFrame:SetPoint("TOPLEFT")
		originFrame:Hide()
		ui.origin = originFrame
		local bar = T.CreateScrollBar(root)
		bar:SetPoint("TOPRIGHT", -6, 0)
		bar:SetPoint("BOTTOMRIGHT", -6, 0)
		bar:SetWheelScrollTarget(clipFrame)
		bar:SetCoverTarget(clipFrame)
		bar:SetValueStep(1)
		bar:SetStepsPerPage(10, 3)
		bar:SetWindowRange(10)
		bar:SetOnValueChanged(function(_, nv)
			originFrame:SetPoint("TOPLEFT", 0, nv * 54)
		end)
		ui.root, ui.bar, ui.headers, ui.rows, Factories.OrderListRoot = root, bar, h, {}, nil
		root:HookScript("OnHide", function()
			if filterDropdownPanel then filterDropdownPanel:Hide() end
		end)
		ui.rowsW = newWidgetArray()
		attachShadow(root, ui)
		local headerTooltips = {L"Order Name Tooltip", L"Est Profit Tooltip", L"Order Reward Tooltip", L"Patron Time Total Tooltip"}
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
	function PoolTake(kind, parent)
		local pool = FreePools[kind]
		local widget
		if pool then
			widget = next(pool)
			if widget then
				pool[widget] = nil
			end
		end
		if not widget then
			widget = Factories[kind]()
		end
		if parent then
			widget:SetParent(parent)
			widget:Show()
		end
		return shadowFor(widget)
	end
	function PoolReturn(kind, widget)
		local pool = FreePools[kind]
		if not pool then
			pool = {}
			FreePools[kind] = pool
		end
		pool[widget] = true
		widget:Hide()
		widget:ClearAllPoints()
		widget:SetParent(nil)
		if kind == "SlotIcon" then
			widget:SetSize(32, 32)
		end
	end
end
S.PoolTake = PoolTake
S.PoolReturn = PoolReturn