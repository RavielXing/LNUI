local _, addon = ...
local LandingPageUtil = addon.LandingPageUtil;
local GetFactionStatusText = addon.API.GetFactionStatusText;


local TillersSubFactions = {
	1277,     
	1275,     
	1282,     
	1283,     
	1281,     
	1273,     
	1279,     
	1276,     
	1278,     
	1280,     
};

local function AppendTooltip_TillersSubFactions(tooltip)
	local status, factionName;
	local n = 0;
	for _, factionID in ipairs(TillersSubFactions) do
		status, factionName = GetFactionStatusText(factionID, true);
		if status and factionName then
			if n % 5 == 0 then
				tooltip:AddLine(" ");
			end
			n = n + 1;
			tooltip:AddDoubleLine(factionName, status, 1, 0.82, 0, 1, 1, 1);
		end
	end
end


local ResourceList = {
	{currencyID = 697},     
	{currencyID = 738},     
	{currencyID = 402},     


	{isHeader = true, name = " "},
	{faction = 1337},       
	{faction = 1341},       
	{faction = 1269},       
	{faction = 1270},       
	{faction = 1271},       
	{faction = 1269},       
	{faction = 1302},       
	{faction = 1272, appendTooltipFunc = AppendTooltip_TillersSubFactions},       

};

addon.CallbackRegistry:Trigger("LandingPage.SetResourceList", ResourceList);
