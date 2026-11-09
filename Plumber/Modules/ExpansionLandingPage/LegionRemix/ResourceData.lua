local _, addon = ...
local LandingPageUtil = addon.LandingPageUtil;


local ResourceList = {
	{currencyID = 3252},    
	{currencyID = 3268},    
	{currencyID = 3292},    

	{currencyID = 1155},    
	{currencyID = 1149, shownIfOwned = true},   

	{itemID = 254267, shownIfOwned = true, useActionButton = true},   
};


addon.CallbackRegistry:Register("TimerunningSeason", function(seasonID)
	if seasonID == 2 then
		LandingPageUtil.ResourceList = ResourceList;
	end
end);
