local _, addon = ...
local API = addon.API;
local L = addon.L;
local LandingPageUtil = addon.LandingPageUtil; 

local FactionUtil = {};
addon.FactionUtil = FactionUtil;


local GetFactionDataByID = C_Reputation.GetFactionDataByID;


local OverrideFactionInfo = {

	[2710] = {  
		barColor = {206/255, 164/255, 56/255},
		rewardQuestID = 93811,
	},

	[2711] = {  
		barColor = {155/255, 173/255, 204/255},
	},

	[2712] = {  
		barColor = {206/255, 159/255, 159/255},
	},

	[2713] = {  
		barColor = {145/255, 181/255, 128/255},
	},

	[2714] = {  
		barColor = {206/255, 164/255, 56/255},
	},

	[2696] = {  
		barColor = {206/255, 162/255, 123/255},
		rewardQuestID = 93566,
	},

	[2704] = {  
		barColor = {254/255, 132/255, 97/255},
		rewardQuestID = 89035,
	},

	[2699] = {  
		barColor = {159/255, 169/255, 222/255},
		rewardQuestID = 89032,
	},

	["Prey"] = {  
		barColor = {246/255, 138/255, 162/255},
	},

	["Delves"] = {  
		barColor = {215/255, 160/255, 65/255},
	},

	[2744] = {  
		barColor = {242/255, 141/255, 152/255},
	},

	[2770] = {  
		barColor = {56/255, 184/255, 255/255},
		rewardQuestID = 94492,
	},

	[2792] = {  
		barColor = {197/255, 142/255, 255/255},
		rewardQuestID = 95391,
	},

	[2772] = {  
		barColor = {108/255, 181/255, 139/255},
		rewardQuestID = 93798,
	},

	[2836] = {  
		barColor = {55/255, 192/255, 158/255},
	},

	[2838] = {  
		barColor = {251/255, 137/255, 119/255},
	},

	[2570] = {  
		barColor = {244/255, 186/255, 130/255},
		rewardQuestID = 79218,
	},

	[2590] = {  
		barColor = {56/255, 184/255, 255/255},
		rewardQuestID = 79219,
	},

	[2594] = {  
		barColor = {254/255, 137/255, 97/255},
		rewardQuestID = 79220,
	},

	[2600] = {  
		barColor = {251/255, 137/255, 119/255},
		rewardQuestID = 79196,
	},

		[2601] = {  
			rewardQuestID = 83738,
		},

		[2605] = {  
			rewardQuestID = 83739,
		},

		[2607] = {  
			rewardQuestID = 83740,
		},

	[2653] = {  
		barColor = {252/255, 138/255, 103/255},
		rewardQuestID = 85805,
	},

		[2669] = {  
			rewardQuestID = 85808,
		},

		[2673] = {  
			rewardQuestID = 85806,
		},

		[2677] = {  
			rewardQuestID = 85809,
		},

		[2675] = {  
			rewardQuestID = 85807,
		},

		[2671] = {  
			rewardQuestID = 85810,
		},

	[2685] = {  
		barColor = {163/255, 178/255, 104/255},
		rewardQuestID = 85471,
	},

	[2688] = {  
		barColor = {178/255, 171/255, 135/255},
		rewardQuestID = 89515,
	},

	[2658] = {  
		barColor = {173/255, 152/255, 255/255},
		rewardQuestID = 85109,
	},

	[2736] = {  
		barColor = {197/255, 142/255, 255/255},
	},
};

local Seasonal = {
	Delves = 2796,
	Prey = 2808,
};


for k, factionID in pairs(Seasonal) do
	if not OverrideFactionInfo[factionID] then
		OverrideFactionInfo[factionID] = OverrideFactionInfo[k];
	end
end


do  
	local MajorFactionEntry = {
		Prey = {factionID = Seasonal.Prey},		

		Delves = {factionID = Seasonal.Delves,	
			subFactions = {
				{factionID = 2744, creatureDisplayID = 26365, playerCompanionID = 2},     
			},
		},

		RitualSites = {factionID = 2792},		

		OpenWorldPVP = {factionID = 2770, shownAsSubfaction = true, iconFileID = 7448209},     

		Zuljarra = {factionID = 2772,	
			postSpacer = true,
			subFactions = {
				{factionID = 2773, creatureDisplayID = 145432},	
			},
		},

		Kindojan = {factionID = 2836, 
			postSpacer = true,
			subFactions = {
				{factionID = 2838, iconFileID = 2914897}, 
			},
		},
	};

	local MajorFactionLayout = {
		[1] = {
			MajorFactionEntry.Kindojan,
			MajorFactionEntry.Prey,
			MajorFactionEntry.Delves,
		},

		[2] = {
			MajorFactionEntry.Zuljarra,
			MajorFactionEntry.RitualSites,
			MajorFactionEntry.OpenWorldPVP,
		},

		[3] = {
			{factionID = 2696},     
			{factionID = 2699},     
			{factionID = 2704},     
			{factionID = 2710,      
				subFactions = { 
					{factionID = 2711, creatureDisplayID = 69626},      
					{factionID = 2712, creatureDisplayID = 113966},     
					{factionID = 2713, creatureDisplayID = 140633},     
					{factionID = 2714, creatureDisplayID = 140691},     
				},
			},
		},
	};

	LandingPageUtil.AddExpansionData(12, "factionLayout", MajorFactionLayout);

	FactionUtil.ActiveFactionLayout = MajorFactionLayout;
end


do  
	local MajorFactionLayout = {
		[1] = {
			{factionID = 2736},     
			{factionID = 2658},     
			{factionID = 2688},     
		},

		[2] = {
			{factionID = 2685},     
			{factionID = 2653,      
				subFactions = {
					{factionID = 2669, iconFileID = 6439629, criteria = function() return C_QuestLog.IsQuestFlaggedCompletedOnAccount(86961) end}, 
					{factionID = 2673, iconFileID = 6439627},     
					{factionID = 2677, iconFileID = 6439630},     
					{factionID = 2675, iconFileID = 6439628},     
					{factionID = 2671, iconFileID = 6439631},     
				},
			},
		},

		[3] = {
			{factionID = 2590},     
			{factionID = 2594},     
			{factionID = 2570},     
			{factionID = 2600,      
				subFactions = {
					{factionID = 2601, creatureDisplayID = 116208},     
					{factionID = 2605, creatureDisplayID = 114775},     
					{factionID = 2607, creatureDisplayID = 114268},     
				},
			},
		},
	};

	LandingPageUtil.AddExpansionData(11, "factionLayout", MajorFactionLayout);
end


local RewardQuestXFaction = {};
for factionID, v in pairs(OverrideFactionInfo) do
	if v.rewardQuestID then
		RewardQuestXFaction[v.rewardQuestID] = factionID;
	end
end


function FactionUtil:GetProgressBarColor(factionID, subFactionID)
	local color;

	if OverrideFactionInfo[factionID] and OverrideFactionInfo[factionID].barColor then
		color = OverrideFactionInfo[factionID].barColor
	elseif subFactionID and OverrideFactionInfo[subFactionID] and OverrideFactionInfo[subFactionID].barColor then
		color = OverrideFactionInfo[subFactionID].barColor
	end

	if color then
		return color[1], color[2], color[3]
	else
		return 0.8, 0.8, 0.8
	end
end

function FactionUtil:IsFactionWatched(factionID)
	local factionData = GetFactionDataByID(factionID);
	return factionData and factionData.isWatched
end

function FactionUtil:GetFactionsWithRewardPending(viewedExpansionOnly)
	local tbl;
	local IsOnQuest = C_QuestLog.IsOnQuest;

	if viewedExpansionOnly then
		if self.ActiveFactionLayout then
			local questID;
			for row, rowInfo in ipairs(self.ActiveFactionLayout) do
				for _, factionInfo in ipairs(rowInfo) do
					if OverrideFactionInfo[factionInfo.factionID] then
						questID = OverrideFactionInfo[factionInfo.factionID].rewardQuestID;
						if questID and IsOnQuest(questID) then
							if not tbl then
								tbl = {};
							end
							table.insert(tbl, factionInfo.factionID);
						end
					end
				end
			end
		end
	else
		for questID, factionID in pairs(RewardQuestXFaction) do
			if IsOnQuest(questID) then
				if not tbl then
					tbl = {};
				end
				table.insert(tbl, factionID);
			end
		end
	end

	return tbl
end

function FactionUtil:GetBestExpansionIDWithRewardPending()
	local IsOnQuest = C_QuestLog.IsOnQuest;
	local expansionIDs = {12, 11}; 

	for _, expansionID in ipairs(expansionIDs) do
		local factionLayout = LandingPageUtil.GetExpansionData(expansionID, "factionLayout");
		if factionLayout then
			local questID;
			for row, rowInfo in ipairs(factionLayout) do
				for _, factionInfo in ipairs(rowInfo) do
					if OverrideFactionInfo[factionInfo.factionID] then
						questID = OverrideFactionInfo[factionInfo.factionID].rewardQuestID;
						if questID and IsOnQuest(questID) then
							return expansionID;
						end
					end
				end
			end
		end
	end
end

function FactionUtil:IsAnyParagonRewardPending(viewedExpansionOnly)
	return self:GetFactionsWithRewardPending(viewedExpansionOnly) ~= nil
end

function FactionUtil:GetRewardPendingFactioName(viewedExpansionOnly)
	local factions = self:GetFactionsWithRewardPending(viewedExpansionOnly);
	if factions then
		local firstFactionName = self:GetFactionName(factions[1]);
		if firstFactionName then
			if #factions == 1 then
				return firstFactionName;
			else
				return firstFactionName.." ...";
			end
		end
	end
end

function FactionUtil:GetParagonRewardQuestFaction(questID)
	return questID and RewardQuestXFaction[questID] or nil
end

function FactionUtil:IsParagonRewardQuest(questID)
	return self:GetParagonRewardQuestFaction(questID) ~= nil
end

function FactionUtil:GetFactionName(factionID)
	if not (OverrideFactionInfo[factionID] and OverrideFactionInfo[factionID].name) then
		local factionData = GetFactionDataByID(factionID);
		if factionData then
			if not OverrideFactionInfo[factionID] then
				OverrideFactionInfo[factionID] = {};
			end
			OverrideFactionInfo[factionID].name = factionData.name;
		end
	end
	return OverrideFactionInfo[factionID].name
end
