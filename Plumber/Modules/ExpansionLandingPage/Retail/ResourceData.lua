local _, addon = ...
local LandingPageUtil = addon.LandingPageUtil; 






local function CreateCurrencyQuantityCriteria(currencyID, numRequired)
	return function()
		local info = C_CurrencyInfo.GetCurrencyInfo(currencyID);
		return info and info.quantity and info.quantity >= numRequired;
	end
end


do  
	local ResourceList = {
		{itemID = 273000},		
		{currencyID = 3448},	
		{currencyID = 3028},    
		{currencyID = 3310, hasWeeklyCap = true, usableItemID = 267291, criteriaFunc = CreateCurrencyQuantityCriteria(3310, 100)},	
		{currencyID = 3316},    
		{currencyID = 3363, shownIfOwned = true},	
		{currencyID = 3405, shownIfOwned = true},	

		{itemID = 242241, uiMapID = 2395},   		
		{itemID = 246951, uiMapID = 2405},   		
		{currencyID = 3546, uiMapID = {2509, 2512}, shownIfOwned = true},		

		{currencyID = 3392},	
		{currencyID = 2803},	

		{currencyID = 3379, shownIfOwned = true},   
		{currencyID = 3376, hasWeeklyCap = true},   
		{currencyID = 3377, shownIfOwned = true},   

		{currencyID = 1602, shownIfOwned = true},   
		{currencyID = 1792, shownIfOwned = true},   
		{currencyID = 2123, shownIfOwned = true},   
		{currencyID = 2797, shownIfOwned = true},   
	};

	local function AddEntry(key, id, shownIfOwned, hasWeeklyCap)
		table.insert(ResourceList, 1, {
			[key] = id;
			shownIfOwned = shownIfOwned,
			hasWeeklyCap = hasWeeklyCap,
		});
	end

	if addon.ItemUpgradeConstant.CatalystCurrencyID then
		AddEntry("currencyID", addon.ItemUpgradeConstant.CatalystCurrencyID, true);
	end

	AddEntry("currencyID", 3418, nil, true);	

	LandingPageUtil.AddExpansionData(12, "resource", ResourceList);
end


do  
	local ResourceList = {
		{currencyID = 3269, shownIfOwned = true},
		{currencyID = 3028},    
		{itemID = 245653, isMinor = false},   
		{itemID = addon.ItemUpgradeConstant.RadiantEchoItemID},      

		{currencyID = 1602, shownIfOwned = true},    
		{currencyID = 1792, shownIfOwned = true},    

		{currencyID = 3149, shownIfOwned = true},    
		{currencyID = 2815},    
		{currencyID = 3218},    
		{currencyID = 3226, shownIfOwned = true},    
		{currencyID = 3090, shownIfOwned = true},    
		{currencyID = 3056},    
		{currencyID = 2803},    

		{currencyID = 2123, shownIfOwned = true},    
		{currencyID = 2797, shownIfOwned = true},    

	};

	LandingPageUtil.AddExpansionData(11, "resource", ResourceList);
end
