

local _, addon = ...

local MODULE_ENABLED = false;
local DONE_THIS_SESSION = false;
local SCRIPT_HOOKED = false;


local SpecialDungeons = {

	[288] = true,   
	[286] = true,   
	[287] = true,   
	[285] = true,   

	[744] = true,      
	[995] = true,      
	[1146] = true,     
	[1453] = true,     
	[1971] = true,     
	[2274] = true,     
	[2634] = true,     
	[2874] = true,     
	[3076] = true,     
};


local function GetBestDungeon()
	local candidate = {};
	local n = 0;

	local GetLFGRandomDungeonInfo = GetLFGRandomDungeonInfo;
	local IsLFGDungeonJoinable = IsLFGDungeonJoinable;

	for i = 1, GetNumRandomDungeons() do
		local id, name = GetLFGRandomDungeonInfo(i);
		local isHoliday = select(16, GetLFGRandomDungeonInfo(i));
		local isAvailableForAll, isAvailableForPlayer, hideIfNotJoinable = IsLFGDungeonJoinable(id);
		if isAvailableForAll then
			if SpecialDungeons[id] or isHoliday then
				n = n + 1;
				candidate[n]= id;
			end
		end
	end

	if n > 0 then
		table.sort(candidate, function(a, b)
			return a < b
		end);
		return candidate[1]
	end
end

local function SelectBestDungeon()
	if DONE_THIS_SESSION or (not MODULE_ENABLED) then
		return
	end
	DONE_THIS_SESSION = true;

	local lfgDungeonID = GetBestDungeon();
	if lfgDungeonID and LFDParentFrame:IsShown() then
		LFDQueueFrame_SetType(lfgDungeonID);
	end
end


do
	local function EnableModule(state)
		if state then
			if not DONE_THIS_SESSION then
				MODULE_ENABLED = true;
				if not SCRIPT_HOOKED then
					if LFDParentFrame then
						LFDParentFrame:HookScript("OnShow", SelectBestDungeon);
					end
					SCRIPT_HOOKED = true;
				end
			end
		else
			MODULE_ENABLED = false;
		end
	end

	local moduleData = {
		name = addon.L["ModuleName HolidayDungeon"],
		dbKey = "HolidayDungeon",
		description = addon.L["ModuleDescription HolidayDungeon"],
		toggleFunc = EnableModule,
		categoryID = 1,
		uiOrder = 1178,
		moduleAddedTime = 1761230000,
		categoryKeys = {
			"Instance",
		},
	};

	addon.ControlCenter:AddModule(moduleData);
end
