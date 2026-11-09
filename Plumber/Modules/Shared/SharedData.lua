local _, addon = ...
local L = addon.L;
local API = addon.API;


do  
	local ItemUpgradeConstant = {
		BaseCurrencyID = 3008,      
		CatalystCurrencyID = 3378;  
		DelveWeeklyStashCurrencyID = 3347,
		RadiantEchoItemID = 246771, 

		Crests = {

			3347,   
			3345,   
			3343,   
			3341,   
			3383,   
		},

		CrestSources = {
			(PLAYER_DIFFICULTY6 or "Mythic") .. ", +9",
			(PLAYER_DIFFICULTY2 or "Heroic") .. ", +4",
			(PLAYER_DIFFICULTY1 or "Normal") .. ", +2",
			(PLAYER_DIFFICULTY3 or "Raid Finder"),
			" ",
		};
	};

	if addon.IS_12_1_0 then
		ItemUpgradeConstant.CatalystCurrencyID = 3465; 

		ItemUpgradeConstant.Crests = {
			3446,
			3445,
			3444,
			3443,
			3442,
		};
	end


	addon.ItemUpgradeConstant = ItemUpgradeConstant;

	local CrestNameAbbreviation = {
		L["Upgrade Track 6"],
		L["Upgrade Track 5"],
		L["Upgrade Track 4"],
		L["Upgrade Track 3"],
		L["Upgrade Track 1"],
	};

	for index, currencyID in ipairs(ItemUpgradeConstant.Crests) do
		L["currency-"..currencyID] = CrestNameAbbreviation[index];
	end

	CrestNameAbbreviation = nil;
end


do  
	local WeeklyRewardsConstant = {
		MajorChests = { 
			244842,     
			244865,     
			245611,     
			255676,     
		},

		MinorChests = {
			245280,     
			250763,     
			250765,     
			250766,     
			250767,     
			250768,     
			250769,     
			250764,     
			244883,     
		},

		ChestSources = {
			[244842] = {
				quests = {
					89293,  
					89294,  
				},
			},

			[244865] = {
				questMap = 2339,    
			},

			[245611] = {
				quests = {
					85460,  
				},
			},

			[255676] = {
				quests = {
					91093,  
				},
			},

			[250763] = {
				quests = {
					83240,  
				},
			},

			[250764] = {
				quests = {
					86775,  
				},
			},

			[250765] = {
				quests = {
					83333,  
				},
			},

			[250766] = {
				quests = {
					76586,  
				},
			},

			[250767] = {
				quests = {
					80671,  
				},
			},

			[250768] = {
				quests = {
					80672,  
				},
			},

			[250769] = {
				quests = {
					80670,  
				},
			},
		},

		CofferKeyFlags = {
			91175, 91176, 91177, 91178,
		},

		CofferKeyShardFlags = {
			84736, 84737, 84738, 84739,
		},

		DelvesGreatVaultItemLevel = {
			279,
			282,
			285,
			289,
			292,

			295,
			298,
			305,    
			305,
			305,

			305,
			305,
			305,
		},

		GreatVaultWorldActivityMaxLevel = 13,
	};


	addon.WeeklyRewardsConstant = WeeklyRewardsConstant;


	local USE_HARDCODED_ITEM_LEVEL = true; 
	function API.GetDelvesGreatVaultItemLevel(tier, id, getNextTierItemLevel)
		if USE_HARDCODED_ITEM_LEVEL then
			return WeeklyRewardsConstant.DelvesGreatVaultItemLevel[tier];
		elseif id then
			local itemLink, upgradeItemLink = C_WeeklyRewards.GetExampleRewardItemHyperlinks(id);
			local link = (getNextTierItemLevel and upgradeItemLink) or itemLink;
			if link then
				return C_Item.GetDetailedItemLevelInfo(link);
			end
		end
	end
end


do	

addon.PreyQuestData = {	
[95021] = {3, 115704}, 
[95022] = {3, 115705}, 
[95023] = {3, 115706}, 
[95024] = {3, 115707}, 

[91098] = {
1,
105915,
},
[91106] = {
1,
105923,
},
[91114] = {
1,
105931,
},
[91249] = {
2,
105965,
},
[91257] = {
3,
105989,
},
[91265] = {
3,
105997,
},
[91210] = {
2,
105942,
},
[91218] = {
2,
105946,
},
[91226] = {
2,
105950,
},
[91107] = {
1,
105924,
},
[91242] = {
2,
105958,
},
[91250] = {
2,
105966,
},
[91258] = {
3,
105990,
},
[91266] = {
3,
105998,
},
[91211] = {
3,
105972,
},
[91219] = {
3,
105976,
},
[91100] = {
1,
105917,
},
[91108] = {
1,
105925,
},
[91243] = {
2,
105959,
},
[91251] = {
2,
105967,
},
[91259] = {
3,
105991,
},
[91267] = {
3,
105999,
},
[91212] = {
2,
105943,
},
[91220] = {
2,
105947,
},
[91228] = {
2,
105951,
},
[91109] = {
1,
105926,
},
[91117] = {
1,
105934,
},
[91252] = {
2,
105968,
},
[91260] = {
3,
105992,
},
[91268] = {
3,
106000,
},
[91213] = {
3,
105973,
},
[91221] = {
3,
105977,
},
[91102] = {
1,
105919,
},
[91110] = {
1,
105927,
},
[91118] = {
1,
105935,
},
[91253] = {
2,
105969,
},
[91261] = {
3,
105993,
},
[91269] = {
3,
106001,
},
[91103] = {
1,
105920,
},
[91225] = {
3,
105979,
},
[91214] = {
2,
105944,
},
[91222] = {
2,
105948,
},
[91230] = {
2,
105952,
},
[91111] = {
1,
105928,
},
[91119] = {
1,
105936,
},
[91254] = {
2,
105970,
},
[91262] = {
3,
105994,
},
[91099] = {
1,
105916,
},
[91241] = {
3,
105987,
},
[91239] = {
3,
105986,
},
[91237] = {
3,
105985,
},
[91235] = {
3,
105984,
},
[91233] = {
3,
105983,
},
[91231] = {
3,
105982,
},
[91229] = {
3,
105981,
},
[91227] = {
3,
105980,
},
[91215] = {
3,
105974,
},
[91096] = {
1,
105913,
},
[91104] = {
1,
105921,
},
[91112] = {
1,
105929,
},
[91120] = {
1,
105937,
},
[91255] = {
2,
105971,
},
[91263] = {
3,
105995,
},
[91223] = {
3,
105978,
},
[91122] = {
1,
105939,
},
[91234] = {
2,
105954,
},
[91238] = {
2,
105956,
},
[91246] = {
2,
105962,
},
[91240] = {
2,
105957,
},
[91232] = {
2,
105953,
},
[91097] = {
1,
105914,
},
[91095] = {
1,
105912,
},
[91216] = {
2,
105945,
},
[91224] = {
2,
105949,
},
[91105] = {
1,
105922,
},
[91113] = {
1,
105930,
},
[91121] = {
1,
105938,
},
[91256] = {
3,
105988,
},
[91264] = {
3,
105996,
},
[91115] = {
1,
105932,
},
[91123] = {
1,
105940,
},
[91248] = {
2,
105964,
},
[91247] = {
2,
105963,
},
[91116] = {
1,
105933,
},
[91124] = {
1,
105941,
},
[91245] = {
2,
105961,
},
[91244] = {
2,
105960,
},
[91236] = {
2,
105955,
},
[91217] = {
3,
105975,
},
[91101] = {
1,
105918,
},
};
end
