local _, addon = ...
local L = addon.L;
local API = addon.API;
local LandingPageUtil = addon.LandingPageUtil;


local IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted;
local IsQuestFlaggedCompletedOnAccount = C_QuestLog.IsQuestFlaggedCompletedOnAccount;
local GetQuestClassification = C_QuestInfoSystem.GetQuestClassification;
local IsOnQuest = C_QuestLog.IsOnQuest;
local ReadyForTurnIn = C_QuestLog.ReadyForTurnIn;


local QuestIconAtlas = {
	[Enum.QuestClassification.Normal] = 	"QuestNormal",
	[Enum.QuestClassification.Questline] = 	"QuestNormal",
	[Enum.QuestClassification.Recurring] =	"quest-recurring-available",
	[Enum.QuestClassification.Meta] = 		"quest-wrapper-available",
	[Enum.QuestClassification.Calling] = 	"Quest-DailyCampaign-Available",
	[Enum.QuestClassification.Campaign] = 	"Quest-Campaign-Available",
	[Enum.QuestClassification.Legendary] =	"UI-QuestPoiLegendary-QuestBang",
	[Enum.QuestClassification.Important] =	"importantavailablequesticon",
};

local function GetQuestIcon(questID)

	if ReadyForTurnIn(questID) then
		return true, "QuestTurnin"
	else
		local qc = GetQuestClassification(questID);
		local isOnQuest = IsOnQuest(questID);
		if isOnQuest then
			if qc == 3 or qc == 4 or qc == 5 or qc == 10 then
				return false, "Interface/AddOns/Plumber/Art/ExpansionLandingPage/Icons/InProgressBlue.png"
			else
				return false, "Interface/AddOns/Plumber/Art/ExpansionLandingPage/Icons/InProgressRed.png"
			end
		else
			return true, (QuestIconAtlas[qc] or "QuestNormal")
		end
	end
end
API.GetQuestIcon = GetQuestIcon;


local function GetQuestData(questID)
	local data = {};
	local qc = GetQuestClassification(questID);

	data.questClassification = qc;
	data.isOnQuest = IsOnQuest(questID);
	data.readyForTurnIn = ReadyForTurnIn(questID);
	data.completed = IsQuestFlaggedCompleted(questID);
	data.warbandCompleted = IsQuestFlaggedCompletedOnAccount(questID);

	if data.readyForTurnIn then
		data.iconAtlas = "QuestTurnin";
	else
		if data.isOnQuest then
			if qc == 3 or qc == 4 or qc == 5 or qc == 10 then
				data.iconFile = "Interface/AddOns/Plumber/Art/ExpansionLandingPage/Icons/InProgressBlue.png"
			else
				data.iconFile = "Interface/AddOns/Plumber/Art/ExpansionLandingPage/Icons/InProgressRed.png"
			end
		else
			data.iconAtlas = QuestIconAtlas[qc] or "QuestNormal";
		end
	end

	return data
end
API.GetQuestData = GetQuestData;


local function IsQuestCompleted(questID, checkWarband)
	if IsQuestFlaggedCompleted(questID) then
		return true
	end

	if checkWarband and IsQuestFlaggedCompletedOnAccount(questID) then
		return true
	end
end
API.IsQuestCompleted = IsQuestCompleted;



do
	local KnownCreatureFlagQuests = {

		[218393] = 80003,       
		[220265] = 81674,       
		[220266] = 81511,       
		[220267] = 81562,       
		[220268] = 80574,       
		[220269] = 80560,       
		[220270] = 80506,       
		[220271] = 80507,       
		[220272] = 81566,       
		[220273] = 81563,       
		[220274] = 80557,       
		[220275] = 80547,       
		[220276] = 80505,       
		[220285] = 81633,       
		[220286] = 80536,       
		[220287] = 81485,       
		[221199] = 81648,       
		[221217] = 81652,       


		[206184] = 82559,       
		[206203] = 82557,       
		[206514] = 82558,       
		[206977] = 82563,       
		[207780] = 82564,       
		[207802] = 81763,       
		[207803] = 82561,       
		[207826] = 82566,       
		[214757] = 82560,       
		[215805] = 79271,       
		[218426] = 80006,       
		[218444] = 80009,       
		[218452] = 80010,       
		[218458] = 80011,       
		[220771] = 82565,       
		[221179] = 82562,       
		[221534] = 81756,       
		[221551] = 81761,       
		[221648] = 81791,       
		[221668] = 81836,       
		[221690] = 81849,       
		[221708] = 81853,       
		[221753] = 81880,       
		[221767] = 81881,       
		[221786] = 81882,       

	};

	local function IsRareCreatureKilled(creatureID, flagQuestID, accountwide)
		flagQuestID = KnownCreatureFlagQuests[creatureID] or flagQuestID;
		return flagQuestID and (IsQuestFlaggedCompleted(flagQuestID) or (accountwide and IsQuestFlaggedCompletedOnAccount(flagQuestID)))
	end
	API.IsRareCreatureKilled = IsRareCreatureKilled;

	local function GetKnownRareFlagQuest(creatureID)
		return KnownCreatureFlagQuests[creatureID]
	end
	API.GetKnownRareFlagQuest = GetKnownRareFlagQuest;
end
