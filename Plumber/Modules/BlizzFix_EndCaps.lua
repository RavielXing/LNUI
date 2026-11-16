local _, addon = ...

local UIParentTracker;

local function TempFix_RestoreActionBarEndCaps()

	MainActionBar.EndCaps:SetShown(MainActionBar.BorderArt:IsShown());
end

local function OnEvent()

	TempFix_RestoreActionBarEndCaps();
end

local function EnableModule(state)
	if state then
		if not UIParentTracker then
			UIParentTracker = CreateFrame("Frame", nil, UIParent);

			UIParentTracker:SetScript("OnShow", function()
				if UIParentTracker.enabled then
					TempFix_RestoreActionBarEndCaps();
				end
			end);

			UIParentTracker:SetScript("OnEvent", OnEvent);
		end
		UIParentTracker.enabled = true;
		UIParentTracker:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR");
		TempFix_RestoreActionBarEndCaps();
	else
		if UIParentTracker then
			UIParentTracker.enabled = false;
			UIParentTracker:UnregisterEvent("UPDATE_OVERRIDE_ACTIONBAR");
		end
	end
end

do
	local moduleData = {
		name = addon.L["ModuleName BlizzFixActionBarArt"],
		dbKey = "BlizzFixActionBarArt",
		description = addon.L["ModuleDescription BlizzFixActionBarArt"],
		toggleFunc = EnableModule,
		moduleAddedTime = 1777500000,
		categoryKeys = {
			"Housing",
		},
	};

	addon.ControlCenter:AddModule(moduleData);
end
