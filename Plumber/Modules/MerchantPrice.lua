local _, addon = ...
local API = addon.API;

local _G = _G;

local MERCHANT_ITEMS_PER_PAGE = 10;
local BUYBACK_ITEMS_PER_PAGE = 12;
local MAX_MERCHANT_CURRENCIES = 6;
local MerchantFrame = MerchantFrame;
local MERCHANT_FRAME = "MerchantFrame";

local PRICE_FRAME_OFFSET_X = 45;

local GetMerchantNumItems = GetMerchantNumItems;
local GetMerchantItemCostInfo = GetMerchantItemCostInfo;
local GetMerchantItemCostItem = GetMerchantItemCostItem;
local GetNumBuybackItems = GetNumBuybackItems;
local GetBuybackItemInfo = GetBuybackItemInfo;
local GetMoney = GetMoney;

local ceil = math.ceil;
local match = string.match;
local tonumber = tonumber;
local tsort = table.sort;
local type = type;

local IsItemContextToken = API.IsItemContextToken;

local ShopUI;
local Controller = CreateFrame("Frame");
local TokenDisplay;
local VendorItemPriceFrame = {};

local GetMerchantItemPrice;
if C_MerchantFrame.GetItemInfo then
	local GetMerchantItemInfo = C_MerchantFrame.GetItemInfo;
	function GetMerchantItemPrice(index)
		local info = GetMerchantItemInfo(index);
		if info then
			return info.price, info.hasExtendedCost
		end
	end
else
	local GetMerchantItemInfo = GetMerchantItemInfo;
	function GetMerchantItemPrice(index)
		local _, price, hasExtendedCost;
		_, _, price, _, _, _, _, hasExtendedCost = GetMerchantItemInfo(index);
		return price, hasExtendedCost
	end
end

local function HidePlumberWidgets()
	for _, priceFrame in pairs(VendorItemPriceFrame) do
		priceFrame:Hide();
	end

	if TokenDisplay then
		TokenDisplay:Hide();
	end
end

local function HideBlizzardUITexture()
	MerchantMoneyInset.Bg:SetTexture(nil);
	MerchantMoneyBgLeft:SetTexture(nil);
	MerchantMoneyBgMiddle:SetTexture(nil);
	MerchantMoneyBgRight:SetTexture(nil);
	MerchantMoneyInset:Hide();

	MerchantExtraCurrencyInset.Bg:SetTexture(nil);
	MerchantExtraCurrencyInset.NineSlice:Hide();
	MerchantExtraCurrencyBgLeft:SetTexture(nil);
	MerchantExtraCurrencyBgMiddle:SetTexture(nil);
	MerchantExtraCurrencyBgRight:SetTexture(nil);
end

local InvisibleContainer = {};
do
	InvisibleContainer.objects = {

		["MerchantMoneyInset"] = MERCHANT_FRAME,
		["MerchantMoneyBg"] = MERCHANT_FRAME,
		["MerchantExtraCurrencyInset"] = MERCHANT_FRAME,
		["MerchantExtraCurrencyBg"] = MERCHANT_FRAME,
		["MerchantMoneyFrame"] = MERCHANT_FRAME,
	};

	function InvisibleContainer:HideObjects(noChangeItemPrice)
		if not ShopUI then return end;

		if not self.f then
			self.f = CreateFrame("Frame", nil, ShopUI);
			self.f:Hide();
		end

		for name in pairs(self.objects) do
			if _G[name] then
				_G[name]:SetParent(self.f);
			end
		end

		if not noChangeItemPrice then
			local merchantMoney, merchantAltCurrency;

			for i = 1, 100 do
				if not _G["MerchantItem"..i] then
					break
				end
				merchantMoney = _G["MerchantItem"..i.."MoneyFrame"];
				merchantAltCurrency = _G["MerchantItem"..i.."AltCurrencyFrame"];
				if merchantMoney then
					merchantMoney:SetParent(self.f);
				end
				if merchantAltCurrency then
					merchantAltCurrency:SetParent(self.f);
				end
			end
		end

		self.objectsHidden = true;
	end

	function InvisibleContainer:RestoreObjects()
		if not self.objectsHidden then return end;

		for name, parentName in pairs(self.objects) do
			if _G[name] and _G[parentName] then
				_G[name]:SetParent(_G[parentName]);
			end
		end

		local merchantButton, merchantMoney, merchantAltCurrency;

		for i = 1, 100 do
			merchantButton = _G["MerchantItem"..i];
			merchantMoney = _G["MerchantItem"..i.."MoneyFrame"];
			merchantAltCurrency = _G["MerchantItem"..i.."AltCurrencyFrame"];
			if merchantButton then
				if merchantMoney then
					merchantMoney:SetParent(merchantButton);
				end
				if merchantAltCurrency then
					merchantAltCurrency:SetParent(merchantButton);
				end
			end
		end
	end

	function InvisibleContainer:HideBlizzardMerchantTokens()
		for i = 1, MAX_MERCHANT_CURRENCIES do
			local tokenButton = _G["MerchantToken"..i];
			if tokenButton then
				tokenButton:Hide();
			end
		end
	end
end

local function SortFunc_CurrencyType(a, b)
	if a[1] ~= b[1] then
		return a[1] < b[1]
	end

	if type(a) ~= type(b) then
		return type(a) == "number"
	end

	return a[2] < b[2]
end

function Controller:OnUpdate(elapsed)
	self.t = self.t + elapsed;
	if self.t >= 0 then
		self:SetScript("OnUpdate", nil);
		self.t = nil;
		self:UpdateShopUI();
	end
end

function Controller:UpdateMoneyChange()
	if self.playerCopper and self.moneyDirty then
		self.moneyDirty = nil;

		local newCopper = GetMoney();
		local diff = newCopper - self.playerCopper;
		self.playerCopper = newCopper;
	end
end

function Controller:UpdateShopUI()
	if not ShopUI:IsVisible() then return end;

	local merchantMode = ShopUI.selectedTab == 1;
	local buybackMode = ShopUI.selectedTab == 2;

	self.buybackMode = buybackMode;

	if buybackMode then
		self:UpdateBuybackInfo();
	elseif merchantMode then
		self:UpdateMerchantInfo();
	else
		if TokenDisplay then
			TokenDisplay:Hide();
		end
	end

end

function Controller:SetupTokenDisplay()
	if not TokenDisplay then
		TokenDisplay = addon.CreateTokenDisplay(ShopUI, "CoinBox");
		TokenDisplay.numberFont = "NumberFontNormal";
		TokenDisplay:SetIncludeBank(true);
		TokenDisplay:ShowMoneyFrame(true);
		TokenDisplay:SetButtonClickable(true);
	end
end

function Controller:UpdateMerchantInfo()
	local itemsPerPage = self:GetMaxItemsPerPage();
	if itemsPerPage ~= self.lastItemsPerPage then
		self.lastItemsPerPage = itemsPerPage;
		InvisibleContainer:HideObjects();
	end
	InvisibleContainer:HideBlizzardMerchantTokens();

	local name, texture, price, stackCount, numAvailable, isPurchasable, isUsable, extendedCost, currencyID, spellID;
	local numCost;
	local itemTexture, itemValue, itemLink;
	local id, currencyType;
	local priceFrame;

	local itemFrame;
	local anyGold;
	local altCurreny;
	local hasAnyContextToken = false;
	local slotIndexList = {};

	local playerMoney = GetMoney();
	local itemIndex;

	for _, _priceFrame in pairs(VendorItemPriceFrame) do
		_priceFrame:Hide();
	end

	for buttonIndex = 1, itemsPerPage do
		itemFrame = _G["MerchantItem"..buttonIndex];
		priceFrame = VendorItemPriceFrame[buttonIndex];
		if itemFrame and itemFrame.ItemButton then
			itemIndex = itemFrame.ItemButton:GetID();
			if itemFrame:IsShown() and itemFrame.ItemButton:IsShown() then
				price, extendedCost = GetMerchantItemPrice(itemIndex);

				if not priceFrame then
					priceFrame = addon.CreatePriceDisplay(itemFrame);
					VendorItemPriceFrame[buttonIndex] = priceFrame;
					priceFrame:SetPoint("BOTTOMLEFT", itemFrame, "BOTTOMLEFT", PRICE_FRAME_OFFSET_X, 0);
				end

				if price and price > 0 then
					anyGold = true;
				end

				local requiredCurrency;

				if extendedCost then
					numCost = GetMerchantItemCostInfo(itemIndex);
					requiredCurrency = {};

					for n = 1, numCost do
						itemTexture, itemValue, itemLink = GetMerchantItemCostItem(itemIndex, n);

						if itemLink then
							id = match(itemLink, "currency:(%d+)");
							if id then
								currencyType = 0;
							else
								id = match(itemLink, "item:(%d+)");
								if id then
									currencyType = 1;
								end
							end

							if id and currencyType then
								id = tonumber(id);

								if not altCurreny then
									altCurreny = {};
								end

								if id and not altCurreny[id] then

									altCurreny[id] = currencyType;

									if (not hasAnyContextToken) and IsItemContextToken(id) then
										hasAnyContextToken = true;
									end
								end

								requiredCurrency[n] = {currencyType, id, itemValue, itemTexture, itemLink, itemIndex, n};
							end
						else
							self:RequestUpdate(0.2);
						end
					end
				else
					numCost = 0;
				end

				slotIndexList[buttonIndex] = {itemIndex, numCost};

				priceFrame:SetFrameOwner(itemFrame, "BOTTOMLEFT", PRICE_FRAME_OFFSET_X, 0, "MEDIUM");
				priceFrame:SetMoneyAndAltCurrency(price, requiredCurrency, playerMoney);
				priceFrame:Show();
			end
		end
	end

	self:SetupTokenDisplay();

	if anyGold or not altCurreny then
		TokenDisplay:ShowMoneyFrame(true);
	else
		TokenDisplay:ShowMoneyFrame(false);
	end

	local tokens = {};
	if altCurreny then
		TokenDisplay.MoneyFrame:SetSimplified(true);

		local n = 0;

		for _id, _currencyType in pairs(altCurreny) do
			n = n + 1;
			tokens[n] = {_currencyType, _id};
		end

		tsort(tokens, SortFunc_CurrencyType);
	else
		TokenDisplay.MoneyFrame:SetSimplified(false);
	end

	if not self.otherTabShown then
		if not TokenDisplay:DisplayMerchantPriceOnFrame(tokens, ShopUI, -5, 6, hasAnyContextToken and slotIndexList or nil) then
			self:RequestUpdate(0.2);
		end
	end
end

function Controller:UpdateBuybackInfo()
	local _, buybackPrice;
	local merchantButton;
	local priceFrame;

	local numItems = GetNumBuybackItems();

	for i = 1, BUYBACK_ITEMS_PER_PAGE do
		priceFrame = VendorItemPriceFrame[i];

		if i <= numItems then
			_, _, buybackPrice = GetBuybackItemInfo(i);

			merchantButton = _G["MerchantItem"..i];

			if not priceFrame then
				priceFrame = addon.CreatePriceDisplay(merchantButton);
				VendorItemPriceFrame[i] = priceFrame;
				priceFrame:SetPoint("BOTTOMLEFT", merchantButton, "BOTTOMLEFT", PRICE_FRAME_OFFSET_X, 0);
			end

			priceFrame:SetMoneyAndAltCurrency(buybackPrice);
			priceFrame:Show();
		else
			if priceFrame then
				priceFrame:Hide();
			end
		end
	end

	self:SetupTokenDisplay();
	TokenDisplay:ShowMoneyFrame(true);
	TokenDisplay.MoneyFrame:SetSimplified(false);
	if not self.otherTabShown then
		TokenDisplay:DisplayCurrencyOnFrame(nil, ShopUI, "BOTTOMRIGHT", -5, 6);
	end
end

function Controller:RequestUpdate(delay)
	if not self.t then
		self.t = 0;
	end

	self.t = self.t -(delay or 0);
	if self.t < -0.25 then
		self.t = -0.25;
	end

	self:SetScript("OnUpdate", self.OnUpdate);
end

function Controller:ListenEvents(state)
	if state then
		self:RegisterEvent("BAG_UPDATE");
		self:RegisterEvent("CURRENCY_DISPLAY_UPDATE");
		self:RegisterEvent("PLAYER_MONEY");
	else
		self:UnregisterEvent("BAG_UPDATE");
		self:UnregisterEvent("CURRENCY_DISPLAY_UPDATE");
		self:UnregisterEvent("PLAYER_MONEY");
	end
end

function Controller:OnShow()
	self:ListenEvents(true);
	self.playerCopper = GetMoney();
end

function Controller:OnHide()
	self:ListenEvents(false);
	self:SetScript("OnUpdate", nil);
	self.t = nil;
end

function Controller:OnEvent(event, ...)
	if event == "PLAYER_MONEY" then
		self.moneyDirty = true;
	end

	if self.buybackMode then
		self:RequestUpdate(0);
	else
		self:RequestUpdate(0.2);
	end
end

local function MerchantFrame_Update_Callback()
	if Controller.isEnabled then
		Controller:RequestUpdate();
	end
end

local MerchantFrameOpenedOnce = false;
local function PanelTemplates_SelectTab_Callback(tab)
	if tab:GetParent() == MerchantFrame then
		if tab:GetID() == 0 then
			HidePlumberWidgets();
		end

		if not MerchantFrameOpenedOnce then
			MerchantFrameOpenedOnce = true;
			if MerchantFrameCoverTab then
				local f = CreateFrame("Frame", nil, MerchantFrameCoverTab);
				f:SetScript("OnShow", function()
					Controller.otherTabShown = true;
				end);
				f:SetScript("OnHide", function()
					Controller.otherTabShown = nil;
					MerchantFrame_Update_Callback();
				end);
				if f:IsVisible() then
					Controller.otherTabShown = true;
				end
			end
		end
	end
end

local function GetConflictingAddOnName()
	local addOnNames = {"Krowi_ExtendedVendorUI"};
	for _, name in ipairs(addOnNames) do
		if C_AddOns.IsAddOnLoaded(name) then
			return name;
		end
	end
end

local function DoesConflictingAddOnExist()
	return GetConflictingAddOnName() ~= nil;
end

function Controller:EnableModule(state)
	if DoesConflictingAddOnExist() then return; end

	if state then
		if MerchantFrame_Update and _G[MERCHANT_FRAME] then
			self.isEnabled = true;
			ShopUI = _G[MERCHANT_FRAME];
			Controller:SetParent(ShopUI);

			if not self.isHooked then
				self.isHooked = true;
				hooksecurefunc("MerchantFrame_Update", MerchantFrame_Update_Callback);

				if C_AddOns.IsAddOnLoaded("Scrap") then

					hooksecurefunc("PanelTemplates_SelectTab", PanelTemplates_SelectTab_Callback);
				end
			end

			local noChangeItemPrice;

			local conflictAddons = {

			};

			for _, name in ipairs(conflictAddons) do
				if C_AddOns.IsAddOnLoaded(name) then
					noChangeItemPrice = true;
					break
				end
			end

			InvisibleContainer:HideObjects(noChangeItemPrice);

			self:SetScript("OnShow", self.OnShow);
			self:SetScript("OnHide", self.OnHide);
			self:SetScript("OnEvent", self.OnEvent);

			self:Show();

			if self:IsVisible() then
				self:OnShow();
			end
		end
	else
		if self.isEnabled then
			self:Hide();
			self:ListenEvents(false);
			InvisibleContainer:RestoreObjects();
			HidePlumberWidgets();
		end
	end
end

do
	function Controller:GetShopPage()
		return ShopUI.page or 1
	end

	function Controller:GetMaxItemsPerPage()

		return _G.MERCHANT_ITEMS_PER_PAGE or MERCHANT_ITEMS_PER_PAGE;
	end
end

function addon.GetMerchantPriceWarningForChangelog()
	if DoesConflictingAddOnExist() then

		return "Merchant Price: This module is disabled if you have \"Krowi\'s Extended Vendor UI\" because it has similar functionality.";
	end
end

do
	local function GetModuleConflictWarning()
		local name = GetConflictingAddOnName();
		if name then
			return string.format("|cffd4641c%s|r", addon.L["Module Disabled Due To Addon Conflict"]:format(name));
		end
	end

	local function EnableModule(state)
		Controller:EnableModule(state);
	end

	local moduleData = {
		name = addon.L["ModuleName MerchantPrice"],
		dbKey = "MerchantPrice",
		description = addon.L["ModuleDescription MerchantPrice"],
		descriptionFunc = GetModuleConflictWarning,
		toggleFunc = EnableModule,
		getOverrideState = function() if DoesConflictingAddOnExist() then return false end end,
		categoryID = 1,
		uiOrder = 6,
		moduleAddedTime = 1719566000,
		categoryKeys = {
			"Inventory",
		},
		searchTags = {
			"Vendor",
		},
	};

	addon.ControlCenter:AddModule(moduleData);
end