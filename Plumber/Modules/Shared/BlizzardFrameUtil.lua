

local _, addon = ...

local BlizzardFrameUtil = CreateFrame("Frame");
addon.BlizzardFrameUtil = BlizzardFrameUtil;


local FrameToAddon = {

	CovenantMissionFrame = "Blizzard_GarrisonUI",

	HousingDashboardFrame = "Blizzard_HousingDashboard",

	HouseEditorFrame = "Blizzard_HouseEditor",

	ItemInteractionFrame = "Blizzard_ItemInteractionUI",

	MountJournal = "Blizzard_Collections",

	ProfessionsBookFrame = "Blizzard_ProfessionsBook", 

	ProfessionsFrame = "Blizzard_Professions",

	TransmogFrame = "Blizzard_Transmog",
};


local function RunFrameCallback(addonName, frameName, callback)
	if _G[frameName] then
		callback(_G[frameName]);
	else
		addon.API.PrintMessage(string.format("%s is loaded but %s is missing", addonName, frameName));
	end
end

local AddonCallbacks = {};

function BlizzardFrameUtil:OnEvent(event, addonName)
	if event == "ADDON_LOADED" then
		if AddonCallbacks[addonName] then
			for callback, frameName in pairs(AddonCallbacks[addonName]) do
				RunFrameCallback(addonName, frameName, callback);
			end
			AddonCallbacks[addonName] = nil;
			self:CheckQueue();
		end
	end
end

function BlizzardFrameUtil:CheckQueue()
	if next(AddonCallbacks) == nil then
		if self.anyCallback then
			self.anyCallback = nil;
			self:UnregisterEvent("ADDON_LOADED");
		end
	end
end

function BlizzardFrameUtil:AddFrameModifier(frameName, modifierFunc)
	local addonName = FrameToAddon[frameName];
	if not addonName then return; end


	if C_AddOns.IsAddOnLoaded(addonName) then
		RunFrameCallback(addonName, frameName, modifierFunc);
	else
		if not AddonCallbacks[addonName] then
			AddonCallbacks[addonName] = {};
		end
		AddonCallbacks[addonName][modifierFunc] = frameName;

		if not self.anyCallback then
			self.anyCallback = true;
			self:RegisterEvent("ADDON_LOADED");
			self:SetScript("OnEvent", self.OnEvent);
		end
	end
end

function BlizzardFrameUtil:RemoveFrameModifier(frameName, modifierFunc)
	local addonName = FrameToAddon[frameName];
	if not (addonName and AddonCallbacks[addonName]) then return; end

	AddonCallbacks[addonName][modifierFunc] = nil;

	if next(AddonCallbacks[addonName]) == nil then
		AddonCallbacks[addonName] = nil;
	end

	self:CheckQueue();
end
