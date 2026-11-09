local _, addon = ...
local API = addon.API;
local L = addon.L;
local LandingPageUtil = addon.LandingPageUtil; 


local ipairs = ipairs;
local IsEncounterComplete = C_RaidLocks.IsEncounterComplete;
local DifficultyUtil = DifficultyUtil;


local PLAYER_CLASS_ID;


local EncounterData = {

	[2896] = {icon = 8214194, achv = {63692, 63693, 63694}},	
	[2849] = {icon = 3012069, achv = {63683, 63681, 63682}},	

	[2888] = {icon = 7966621, achv = {63523, 63418}},      
	[2874] = {icon = 7966620, achv = {63524, 63250}},      
	[2882] = {icon = 7966618, achv = {63526, 63397}},      
	[2894] = {icon = 7966622, achv = {63525, 63645}},      
	[2871] = {icon = 7966619, achv = {63527, 63391}},      
	[2887] = {icon = 7966623, achv = {63528, 63656}},      
	[2883] = {icon = 7966625, achv = {63529, 63669}},      
	[2895] = {icon = 7966624, achv = {63476, 63609}},      

	[2711] = {icon = 7852823, achv = {63237, 63240, 63241}},      

	[2795] = {icon = 7448202, achv = {61487, 61488, 61489, 61454}},      

	[2733] = {icon = 7448209, achv = {61372, 62106}},      
	[2734] = {icon = 7448210, achv = {61373, 62058}},      
	[2736] = {icon = 7448212, achv = {61374, 61514}},      
	[2735] = {icon = 7448207, achv = {61375, 61911}},      
	[2737] = {icon = 7448211, achv = {61376, 61936}},      
	[2738] = {icon = 7448205, achv = {61637, 61377, 61346}},      

	[2739] = {icon = 7448203, achv = {61378, 61381}},      
	[2740] = {icon = 7448204, achv = {61379, 62406}},      


	[2684] = {icon = 6922080, achv = {41604, 42118}},      
	[2686] = {icon = 6922087, achv = {41605, 41613}},      
	[2685] = {icon = 6922081, achv = {41606, 41614}},      
	[2687] = {icon = 6922084, achv = {41607, 41615}},      
	[2688] = {icon = 6922082, achv = {41608, 41616}},      
	[2747] = {icon = 6922085, achv = {41609, 41617}},      
	[2690] = {icon = 6922086, achv = {41610, 41618}},      
	[2691] = {icon = 6922083, achv = {41611, 41619}},      

	[2639] = {icon = 6392628, achv = {41229, 41208}},      
	[2640] = {icon = 6253176, achv = {41230, 41554, 41694, 41695}},      
	[2641] = {icon = 6392625, achv = {41231, 41338}},      
	[2642] = {icon = 6392627, achv = {41232, 41596}},      
	[2653] = {icon = 6392626, achv = {41233, 41711}},      
	[2644] = {icon = 6392624, achv = {41234, 41119, 41120, 41121, 41122}},      
	[2645] = {icon = 6392623, achv = {41235, 41337, 41211}},      
	[2646] = {icon = 6392621, achv = {41228, 41236, 41347}},      

	[2599] = {icon = 5779389, achv = {40238, 40255}},      
	[2601] = {icon = 5779388, achv = {40241, 40264}},      
	[2602] = {icon = 5779391, achv = {40243, 40266}},      
	[2607] = {icon = 5779390, achv = {40236, 40261}},      
	[2608] = {icon = 5779387, achv = {40242, 40730}},      
	[2609] = {icon = 5661707, achv = {40239, 40262}},      
	[2611] = {icon = 5779386, achv = {40237, 40260}},      
	[2612] = {icon = 5688871, achv = {40240, 40263}},      


	[679] = {icon = 625905, achv = {6719, 6823}},   
	[689] = {icon = 625906, achv = {6720, 6674}},   
	[682] = {icon = 625907, achv = {6721, 7056}},   
	[687] = {icon = 625908, achv = {6722, 6687}},   
	[726] = {icon = 625909, achv = {6723, 6686, 7933}},       
	[677] = {icon = 625910, achv = {6724, 6455}},   

	[745] = {icon = 624007, achv = {6725, 6937}},   
	[744] = {icon = 624008, achv = {6726, 6936}},   
	[713] = {icon = 624010, achv = {6727, 6553}},   
	[741] = {icon = 624009, achv = {6728, 6683}},   
	[737] = {icon = 624011, achv = {6729, 6518}},   
	[743] = {icon = 624012, achv = {6730, 6922}},   

	[683] = {icon = 627682, achv = {6731, 6717}},   
	[742] = {icon = 627683, achv = {6732, 6933}},   
	[729] = {icon = 627684, achv = {6733, 6824}},   
	[709] = {icon = 627685, achv = {6734, 6825}},   
};


local Difficulties;
local OverrideDifficulties = {};

if addon.IS_MISTS then
	Difficulties = {
		DifficultyUtil.ID.RaidLFR,
		DifficultyUtil.ID.Raid10Normal,
		DifficultyUtil.ID.Raid10Heroic,
		DifficultyUtil.ID.Raid25Normal,
		DifficultyUtil.ID.Raid25Heroic,
	};
else
	Difficulties = {
		DifficultyUtil.ID.PrimaryRaidLFR,
		DifficultyUtil.ID.PrimaryRaidNormal,
		DifficultyUtil.ID.PrimaryRaidHeroic,
		DifficultyUtil.ID.PrimaryRaidMythic,
	};

	local Lairs = {
		DifficultyUtil.ID.RaidWorld,
		DifficultyUtil.ID.PrimaryRaidNormal,
		DifficultyUtil.ID.PrimaryRaidHeroic,
		DifficultyUtil.ID.PrimaryRaidMythic,
	};

	OverrideDifficulties = {
		[2987] = Lairs,		
	};
end
LandingPageUtil.RaidDifficulties = Difficulties;


local PlayerClassList_Modern = {
	1,  
	2,  
	3,  
	4,  
	5,  
	6,  
	7,  
	8,  
	9,  
	10, 
	11, 
	12, 
	13, 
};

local PlayerClassList_MOP = {
	1,  
	2,  
	3,  
	4,  
	5,  
	6,  
	7,  
	8,  
	9,  
	10, 
	11, 
};

if addon.IS_MISTS then
	LandingPageUtil.PlayerClassList = PlayerClassList_MOP;
else
	LandingPageUtil.PlayerClassList = PlayerClassList_Modern;
end


local DungeonEncounterLookup = {

	[677] = 1407,   
	[679] = 1395,   
	[682] = 1434,   
	[687] = 1436,   
	[689] = 1390,   
	[726] = 1500,   

	[713] = 1463,   
	[737] = 1499,   
	[741] = 1498,   
	[743] = 1501,   
	[744] = 1504,   
	[745] = 1507,   

	[683] = 1409,   
	[709] = 1431,   
	[729] = 1506,   
	[742] = 1505,   
};
function LandingPageUtil.GetDungeonEncounteID(journalEncounterID)
	return DungeonEncounterLookup[journalEncounterID]
end


function LandingPageUtil.GetEncounterIcon(journalEncounterID)
	if EncounterData[journalEncounterID] then
		return EncounterData[journalEncounterID].icon
	end
end

function LandingPageUtil.GetEncounterAchievements(journalEncounterID)
	if EncounterData[journalEncounterID] then
		return EncounterData[journalEncounterID].achv
	end
end

function LandingPageUtil.GetEncounterProgress(instanceID, dungeonEncounterID)

	local progress = {};    
	local difficulties = OverrideDifficulties[instanceID] or Difficulties;

	for i, difficultyID in ipairs(difficulties) do
		progress[i] = IsEncounterComplete(instanceID, dungeonEncounterID, difficultyID);
	end

	return progress
end

function LandingPageUtil.GetInstanceProgress(instanceID, dungeonEncounterIDs)
	local consolidatedProgress = {};    
	local difficulties = OverrideDifficulties[instanceID] or Difficulties;

	for i, difficultyID in ipairs(difficulties) do
		local numComplete = 0;
		for _, dungeonEncounterID in ipairs(dungeonEncounterIDs) do
			if IsEncounterComplete(instanceID, dungeonEncounterID, difficultyID) then
				numComplete = numComplete + 1;
			end
		end
		consolidatedProgress[i] = numComplete;
	end

	return consolidatedProgress
end

function LandingPageUtil.GetDefaultRaidDifficulty()
	local difficultyID = addon.GetDBValue("EncounterJournalDifficulty");
	if difficultyID then
		for _, id in ipairs(Difficulties) do
			if id == difficultyID then
				return difficultyID
			end
		end
	end
	return Difficulties[2]
end

function LandingPageUtil.GetBaseRaidDifficulty()
	if addon.IS_MISTS then
		return DifficultyUtil.ID.Raid25Heroic;
	else
		return DifficultyUtil.ID.PrimaryRaidNormal;
	end
end

function LandingPageUtil.GetDefaultPlayerClassID()
	if not PLAYER_CLASS_ID then
		_, _, PLAYER_CLASS_ID = UnitClass("player");
	end
	return PLAYER_CLASS_ID
end

local function GetEJDifficultySize(difficultyID)
	if difficultyID ~= DifficultyUtil.ID.RaidTimewalker and not DifficultyUtil.IsPrimaryRaid(difficultyID) then
		return DifficultyUtil.GetMaxPlayers(difficultyID);
	end
	return nil;
end

local function GetEJDifficultyString(difficultyID)
	local name = DifficultyUtil.GetDifficultyName(difficultyID);
	local size = GetEJDifficultySize(difficultyID);
	if size then
		return string.format(ENCOUNTER_JOURNAL_DIFF_TEXT, size, name);
	else
		return name;
	end
end
LandingPageUtil.GetDifficultyName = GetEJDifficultyString;


do
	local MID_EncounterTabInfo = {
		JournalInstanceIDs = {
			1324,   
			1317,   
			1320,   
			1305,   
			1314,   
			1307,   
			1308,   
		},
	};
	LandingPageUtil.AddExpansionData(12, "encounter", MID_EncounterTabInfo);

	local TWW_EncounterTabInfo = {
		JournalInstanceIDs = {
			1302,   
			1296,   
			1273,   
		},
	};
	LandingPageUtil.AddExpansionData(11, "encounter", TWW_EncounterTabInfo);
end
