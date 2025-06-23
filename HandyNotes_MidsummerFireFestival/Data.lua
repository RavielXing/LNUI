local _, ns = ...
ns.points = {}
ns.achievementIQ = {}
ns.aoa = {}
ns.addOnName = "MidsummerFireFestival"

-- Achievements:
-- Flame Warden of Eastern Kingdoms		1022	Alliance
-- Flame Warden of Kalimdor				1023	Alliance
-- Flame Warden of Outland				1024	Alliance
-- Flame Keeper of Eastern Kingdoms		1025	Horde
-- Flame Keeper of Kalimdor				1026	Horde
-- Flame Keeper of Outland				1027	Horde
-- Extinguishing Eastern Kingdoms		1028	Alliance
-- Extinguishing Kalimdor				1029	Alliance
-- Extinguishing Outland				1030	Alliance
-- Extinguishing Eastern Kingdoms		1031	Horde
-- Extinguishing Kalimdor				1032	Horde
-- Extinguishing Outland				1033	Horde
-- King of the Fire	Festival			1145	Alliance/Horde
-- Extinguishing Northrend				6007	Alliance
-- Flame Warden of Northrend			6008	Alliance
-- Flame Keeper of Northrend			6009	Horde
-- Extinguishing Northrend				6010	Horde
-- Flame Warden of Cataclysm			6011	Alliance
-- Flame Keeper of Cataclysm			6012	Horde
-- Extinguishing Cataclysm				6013	Alliance
-- Extinguishing Cataclysm				6014	Horde
-- Flame Keeper of Pandaria				8044	Horde
-- Flame Warden of Pandaria				8045	Alliance
-- Extinguishing Pandaria				8042	Alliance
-- Extinguishing Pandaria				8043	Horde
-- Extinguishing Draenor				11276	Alliance
-- Extinguishing Draenor				11277	Horde
-- Extinguishing the Broken Isles		11278	Alliance
-- Extinguishing the Broken Isles		11279	Horde
-- Flame Warden of the Broken Isles		11280	Alliance
-- Flame Keeper of the Broken Isles		11282	Horde
-- Flame Warden of Draenor				11283	Alliance
-- Flame Keeper of Draenor				11284	Horde
-- Flame Keeper of the Zandalar			13340	Horde
-- Flame Warden of the Kul Tiras		13341	Alliance
-- Extinguishing Kul Tiras				13342	Alliance
-- Extinguishing Zandalar				13343	Horde
-- Flame Warden of the Dragon Isles		17737	Alliance
-- Flame Keeper of the Dragon Isles		17738	Horde
-- Flame Keeper of Khaz Algar			41631	Horde
-- Flame Warden of Khaz Algar			41632	Alliance

--==================================================================================================================================
--
-- KALIMDOR
--
--==================================================================================================================================

ns.points[ 63 ] = { -- Ashenvale
	[51356615] = { faction="Horde", achievements={ { id=1026, index=1, aQuest=11841, }, }, wardenKeeper=true },
	[51586666] = { faction="Alliance", achievements={ { id=1029, index=1, aQuest=11765, }, }, extinguish=true },
	[86784150] = { faction="Horde", achievements={ { id=1032, index=1, aQuest=11734, }, }, extinguish=true },
	[86944187] = { faction="Alliance", achievements={ { id=1023, index=1, aQuest=11805, }, }, wardenKeeper=true },
}

ns.points[ 76 ] = { -- Azshara
	[60465343] = { faction="Alliance", achievements={ { id=1029, index=2, aQuest=28919, }, }, extinguish=true },
	[60805347] = { faction="Horde", achievements={ { id=1026, index=2, aQuest=28923, }, }, wardenKeeper=true },
}

ns.points[ 97 ] = { -- Azuremyst Isle
	[44485252] = { faction="Alliance", achievements={ { id=1023, index=2, aQuest=11806, }, }, wardenKeeper=true },
	[44675267] = { faction="Horde", achievements={ { id=1032, index=2, aQuest=11735, }, }, extinguish=true },
	[24653685] = { faction="Horde", achievements={ { id=1145, aQuest=11933, name="The Exodar", }, }, king=true },
}

ns.points[ 106 ] = { -- Bloodmyst Isle
	[55816789] = { faction="Alliance", achievements={ { id=1023, index=3, aQuest=11809, }, }, wardenKeeper=true },
	[55886845] = { faction="Horde", achievements={ { id=1032, index=3, aQuest=11738, }, }, extinguish=true },
}

ns.points[ 62 ] = { -- Darkshore
	[48732265] = { faction="Alliance", achievements={ { id=1023, index=4, aQuest=11811, }, }, wardenKeeper=true },
	[48922257] = { faction="Horde", achievements={ { id=1032, index=4, aQuest=11740, }, }, extinguish=true },
}

ns.points[ 89 ] = { -- Darnassus
	[63684707] = { faction="Horde", achievements={ { id=1145, aQuest=9332, name="Darnassus", }, }, king=true },
}

ns.points[ 66 ] = { -- Desolace
	[26147691] = { faction="Horde", achievements={ { id=1026, index=3, aQuest=11845, }, }, wardenKeeper=true },
	[26197719] = { faction="Alliance", achievements={ { id=1029, index=3, aQuest=11769, }, }, extinguish=true },
	[65881693] = { faction="Horde", achievements={ { id=1032, index=5, aQuest=11741, }, }, extinguish=true },
	[66121708] = { faction="Alliance", achievements={ { id=1023, index=5, aQuest=11812, }, }, wardenKeeper=true },
}

ns.points[ 1 ] = { -- Durotar
	[52034717] = { faction="Alliance", achievements={ { id=1029, index=4, aQuest=11770, }, }, extinguish=true },
	[52244740] = { faction="Horde", achievements={ { id=1026, index=4, aQuest=11846, }, }, wardenKeeper=true },
}

ns.points[ 70 ] = { -- Dustwallow Marsh
	[33283078] = { faction="Alliance", achievements={ { id=1029, index=5, aQuest=11771, }, }, extinguish=true },
	[33433091] = { faction="Horde", achievements={ { id=1026, index=5, aQuest=11847, }, }, wardenKeeper=true },
	[61824046] = { faction="Alliance", achievements={ { id=1023, index=6, aQuest=11815, }, }, wardenKeeper=true },
	[62044040] = { faction="Horde", achievements={ { id=1032, index=6, aQuest=11744, }, }, extinguish=true },
}

ns.points[ 69 ] = { -- Feralas
	[46664371] = { faction="Horde", achievements={ { id=1032, index=7, aQuest=11746, }, }, extinguish=true },
	[46824370] = { faction="Alliance", achievements={ { id=1023, index=7, aQuest=11817, }, }, wardenKeeper=true },
	[72374779] = { faction="Horde", achievements={ { id=1026, index=6, aQuest=11849, }, }, wardenKeeper=true },
	[72434762] = { faction="Alliance", achievements={ { id=1029, index=6, aQuest=11773, }, }, extinguish=true },
}

ns.points[ 7 ] = { -- Mulgore
	[35072392] = { faction="Alliance", achievements={ { id=1145, aQuest=9325, name="Orgrimmar", }, }, king=true },
	[51825926] = { faction="Horde", achievements={ { id=1026, index=7, aQuest=11852, }, }, wardenKeeper=true },
	[51935945] = { faction="Alliance", achievements={ { id=1029, index=7, aQuest=11777, }, }, extinguish=true },
}

ns.points[ 10 ] = { -- Northern Barrens
	[49855439] = { faction="Alliance", achievements={ { id=1029, index=8, aQuest=11783, }, }, extinguish=true },
	[49955463] = { faction="Horde", achievements={ { id=1026, index=8, aQuest=11859, }, }, wardenKeeper=true },
}

ns.points[ 85 ] = { -- Orgrimmar
	[46223760] = { faction="Alliance", achievements={ { id=1145, aQuest=9324, name="Orgrimmar", }, }, king=true },
}

ns.points[ 81 ] = { -- Silithus
	[50864131] = { faction="Horde", achievements={ { id=1026, index=9, aQuest=11836, }, }, wardenKeeper=true },
	[50864166] = { faction="Alliance", achievements={ { id=1029, index=9, aQuest=11800, }, }, extinguish=true },
	[60313351] = { faction="Alliance", achievements={ { id=1023, index=8, aQuest=11831, }, }, wardenKeeper=true },
	[60543314] = { faction="Horde", achievements={ { id=1032, index=8, aQuest=11760, }, }, extinguish=true },
}

ns.points[ 199 ] = { -- Southern Barrens
	[40716734] = { faction="Alliance", achievements={ { id=1029, index=10, aQuest=28914, }, }, extinguish=true },
	[40856779] = { faction="Horde", achievements={ { id=1026, index=10, aQuest=28927, }, }, wardenKeeper=true },
	[48337223] = { faction="Alliance", achievements={ { id=1023, index=9, aQuest=28926, }, }, wardenKeeper=true },
	[48267246] = { faction="Horde", achievements={ { id=1032, index=9, aQuest=28913, }, }, extinguish=true },
}

ns.points[ 65 ] = { -- Stonetalon Mountains
	[49295133] = { faction="Alliance", achievements={ { id=1023, index=10, aQuest=28928, }, }, wardenKeeper=true },
	[49505113] = { faction="Horde", achievements={ { id=1032, index=10, aQuest=28915, }, }, extinguish=true },
	[52916245] = { faction="Horde", achievements={ { id=1026, index=11, aQuest=11856, }, }, wardenKeeper=true },
	[52976232] = { faction="Alliance", achievements={ { id=1029, index=11, aQuest=11780, }, }, extinguish=true },
}

ns.points[ 71 ] = { -- Tanaris
	[49822788] = { faction="Horde", achievements={ { id=1026, index=12, aQuest=11838, }, }, wardenKeeper=true },
	[49832812] = { faction="Alliance", achievements={ { id=1029, index=12, aQuest=11802, }, }, extinguish=true },
	[52002900] = { faction="Alliance", achievements={ { id=1023, index=11, aQuest=11833, }, }, wardenKeeper=true },
	[52643006] = { faction="Horde", achievements={ { id=1032, index=11, aQuest=11762, }, }, extinguish=true },
}

ns.points[ 57 ] = { -- Teldrassil
	[34524766] = { faction="Horde", achievements={ { id=1145, aQuest=9332, name="Darnassus", }, }, king=true },
	[54755283] = { faction="Horde", achievements={ { id=1032, index=12, aQuest=11753, }, }, extinguish=true },
	[54885279] = { faction="Alliance", achievements={ { id=1023, index=12, aQuest=11824, }, }, wardenKeeper=true },
}

ns.points[ 103 ] = { -- The Exodar
	[41362616] = { faction="Horde", achievements={ { id=1145, aQuest=11933, name="The Exodar", }, }, king=true },
}

ns.points[ 88 ] = { -- Thunder Bluff
	[21452697] = { faction="Alliance", achievements={ { id=1145, aQuest=9325, name="Orgrimmar", }, }, king=true },
}

ns.points[ 78 ] = { -- Un'Goro
	[56336635] = { faction="Horde", achievements={ { id=1026, index=13, aQuest=28933, }, }, wardenKeeper=true },
	[56496585] = { faction="Alliance", achievements={ { id=1029, index=13, aQuest=28920, }, }, extinguish=true },
	[59796291] = { faction="Horde", achievements={ { id=1032, index=13, aQuest=28921, }, }, extinguish=true },
	[59866325] = { faction="Alliance", achievements={ { id=1023, index=13, aQuest=28932, }, }, wardenKeeper=true },
}

ns.points[ 83 ] = { -- Winterspring
	[58094725] = { faction="Alliance", achievements={ { id=1029, index=14, aQuest=11803, }, }, extinguish=true },
	[58144750] = { faction="Horde", achievements={ { id=1026, index=14, aQuest=11839, }, }, wardenKeeper=true },
	[61244725] = { faction="Alliance", achievements={ { id=1023, index=14, aQuest=11834, }, }, wardenKeeper=true },
	[61394717] = { faction="Horde", achievements={ { id=1032, index=14, aQuest=11763, }, }, extinguish=true },
}

--==================================================================================================================================
--
-- EASTERN KINGDOMS
--
--==================================================================================================================================

ns.points[ 14 ] = { -- Arathi Highlands
	[44304604] = { faction="Alliance", achievements={ { id=1022, index=1, aQuest=11804, }, }, wardenKeeper=true },
	[44574615] = { faction="Horde", achievements={ { id=1031, index=1, aQuest=11732, }, }, extinguish=true },
	[69144286] = { faction="Alliance", achievements={ { id=1028, index=1, aQuest=11764, }, }, extinguish=true },
	[69354256] = { faction="Horde", achievements={ { id=1025, index=1, aQuest=11840, }, }, wardenKeeper=true },
--	[38259009] = { group="I", title="Zidormi", tip="Zidormi is at this location. If you can't\n"
--					.."find the bonfire or the Flame Keeper or the\n"
--					.."Warden then speak to her to change \"time\"!" },
-- Future plan is to conditionally show Zidormi locations in my AddOns based upon phase. Problem is that player might be looking
-- at the map from outside the zone and upon entering the zone the player's phase might be altered. Also, from outside the zone
-- anyway the player may have a default state set by the server. So... check if player is actually in the zone first. Note that the
-- existing common AddOn code does not yet check for presence but everything else is automated as tooltip extras, EXCEPT for Arathi
-- Highlands which is just not checked at all as only MFF is the only world event that needs it
}

ns.points[ 15 ] = { -- Badlands
	[18745604] = { faction="Horde", achievements={ { id=1031, index=2, aQuest=28912, }, }, extinguish=true },
	[19015619] = { faction="Alliance", achievements={ { id=1022, index=2, aQuest=28925, }, }, wardenKeeper=true },
	[23093744] = { faction="Horde", achievements={ { id=1025, index=2, aQuest=11842, }, }, wardenKeeper=true },
	[24053709] = { faction="Alliance", achievements={ { id=1028, index=2, aQuest=11766, }, }, extinguish=true },
}

ns.points[ 17 ] = { -- Blasted Lands
	[46221378] = { faction="Horde", achievements={ { id=1025, index=3, aQuest=28930, }, }, wardenKeeper=true },
	[46301414] = { faction="Alliance", achievements={ { id=1028, index=3, aQuest=28917, }, }, extinguish=true },
	[55271506] = { faction="Horde", achievements={ { id=1031, index=3, aQuest=11737, }, }, extinguish=true },
	[55531488] = { faction="Alliance", achievements={ { id=1022, index=3, aQuest=11808, }, }, wardenKeeper=true },
}

ns.points[ 36 ] = { -- Burning Steppes
	[51112921] = { faction="Horde", achievements={ { id=1025, index=4, aQuest=11844, }, }, wardenKeeper=true },
	[51452911] = { faction="Alliance", achievements={ { id=1028, index=4, aQuest=11768, }, }, extinguish=true },
	[68346064] = { faction="Alliance", achievements={ { id=1022, index=4, aQuest=11810, }, }, wardenKeeper=true },
	[68576018] = { faction="Horde", achievements={ { id=1031, index=4, aQuest=11739, }, }, extinguish=true },
}

ns.points[ 27 ] = { -- Dun Morogh
	[53704483] = { faction="Horde", achievements={ { id=1031, index=5, aQuest=11742, }, }, extinguish=true },
	[53804523] = { faction="Alliance", achievements={ { id=1022, index=5, aQuest=11813, }, }, wardenKeeper=true },
	[68642324] = { faction="Horde", achievements={ { id=1145, aQuest=9331, name="Ironforge", }, }, king=true },
}

ns.points[ 47 ] = { -- Duskwood
	[73695461] = { faction="Alliance", achievements={ { id=1022, index=6, aQuest=11814, }, }, wardenKeeper=true },
	[73335491] = { faction="Horde", achievements={ { id=1031, index=6, aQuest=11743, }, }, extinguish=true },
}

ns.points[ 37 ] = { -- Elwynn Forest
	[19523878] = { faction="Horde", achievements={ { id=1145, aQuest=9330, name="Stormwind City", }, }, king=true },
	[43166286] = { faction="Horde", achievements={ { id=1031, index=7, aQuest=11745, }, }, extinguish=true },
	[43476263] = { faction="Alliance", achievements={ { id=1022, index=7, aQuest=11816, }, }, wardenKeeper=true },
}

ns.points[ 94 ] = { -- Eversong Woods
	[46395041] = { faction="Alliance", achievements={ { id=1028, index=5, aQuest=11772, }, }, extinguish=true },
	[46405060] = { faction="Horde", achievements={ { id=1025, index=5, aQuest=11848, }, }, wardenKeeper=true },
	[55883763] = { faction="Alliance", achievements={ { id=1145, aQuest=11935, name="Silvermoon City", }, }, king=true },
}

ns.points[ 95 ] = { -- Ghostlands
	[46902634] = { faction="Horde", achievements={ { id=1025, index=6, aQuest=11850, }, }, wardenKeeper=true },
	[47062604] = { faction="Alliance", achievements={ { id=1028, index=6, aQuest=11774, }, }, extinguish=true },
}

ns.points[ 25 ] = { -- Hillsbrad Foothills
	[54554987] = { faction="Alliance", achievements={ { id=1028, index=7, aQuest=11776, }, }, extinguish=true },
	[54605000] = { faction="Horde", achievements={ { id=1025, index=7, aQuest=11853, }, }, wardenKeeper=true },
}

ns.points[ 87 ] = { -- Ironforge
	[64622482] = { faction="Horde", achievements={ { id=1145, aQuest=9331, name="Ironforge", }, }, king=true },
}


ns.points[ 48 ] = { -- Loch Modan
	[32334022] = { faction="Horde", achievements={ { id=1031, index=8, aQuest=11749, }, }, extinguish=true },
	[32564095] = { faction="Alliance", achievements={ { id=1022, index=8, aQuest=11820, }, }, wardenKeeper=true },
}

ns.points[ 50 ] = { -- Northern Stranglethorn
	[40585094] = { faction="Horde", achievements={ { id=1025, index=8, aQuest=28924, }, }, wardenKeeper=true },
	[40695180] = { faction="Alliance", achievements={ { id=1028, index=8, aQuest=28911, }, }, extinguish=true },
	[51746332] = { faction="Horde", achievements={ { id=1031, index=9, aQuest=28910, }, }, extinguish=true },
	[52056355] = { faction="Alliance", achievements={ { id=1022, index=9, aQuest=28922, }, }, wardenKeeper=true },
}

ns.points[ 49 ] = { -- Redridge Mountains
	[24585371] = { faction="Horde", achievements={ { id=1031, index=10, aQuest=11751, }, }, extinguish=true },
	[24885338] = { faction="Alliance", achievements={ { id=1022, index=10, aQuest=11822, }, }, wardenKeeper=true },
}

ns.points[ 110 ] = { -- Silvemoon City
	[69264308] = { faction="Alliance", achievements={ { id=1145, aQuest=11935, name="Silvermoon City", }, }, king=true },
}

ns.points[ 21 ] = { -- Silverpine Forest
	[49613859] = { faction="Alliance", achievements={ { id=1028, index=9, aQuest=11580, }, }, extinguish=true },
	[49643822] = { faction="Horde", achievements={ { id=1025, index=9, aQuest=11584, }, }, wardenKeeper=true },
}

ns.points[ 84 ] = { -- Stormwind City
	[49797263] = { faction="Horde", achievements={ { id=1145, aQuest=9330, name="Stormwind City", }, }, king=true },
}

ns.points[ 224 ] = { -- Stranglethorn Vale
	[44223306] = { faction="Horde", achievements={ { id=1025, index=8, aQuest=28924, }, }, wardenKeeper=true },
	[44283360] = { faction="Alliance", achievements={ { id=1028, index=8, aQuest=28911, }, }, extinguish=true },
	[51204081] = { faction="Horde", achievements={ { id=1031, index=9, aQuest=28910, }, }, extinguish=true },
	[51394095] = { faction="Alliance", achievements={ { id=1022, index=9, aQuest=28922, }, }, wardenKeeper=true },
	
	[43617792] = { faction="Horde", achievements={ { id=1025, index=11, aQuest=11837, }, }, wardenKeeper=true },
	[43677810] = { faction="Alliance", achievements={ { id=1028, index=11, aQuest=11801, }, }, extinguish=true },
	[44507607] = { faction="Horde", achievements={ { id=1031, index=12, aQuest=11761, }, }, extinguish=true },
	[44567627] = { faction="Alliance", achievements={ { id=1022, index=12, aQuest=11832, }, }, wardenKeeper=true },
}

ns.points[ 51 ] = { -- Swamp of Sorrows
	[70211447] = { faction="Horde", achievements={ { id=1031, index=11, aQuest=28916, }, }, extinguish=true },
	[70251574] = { faction="Alliance", achievements={ { id=1022, index=11, aQuest=28929, }, }, wardenKeeper=true },
	[76331377] = { faction="Horde", achievements={ { id=1025, index=10, aQuest=11857, }, }, wardenKeeper=true },
	[76701413] = { faction="Alliance", achievements={ { id=1028, index=10, aQuest=11781, }, }, extinguish=true },
}

ns.points[ 210 ] = { -- The Cape of Stranglethorn
	[50407038] = { faction="Horde", achievements={ { id=1025, index=11, aQuest=11837, }, }, wardenKeeper=true },
	[50497069] = { faction="Alliance", achievements={ { id=1028, index=11, aQuest=11801, }, }, extinguish=true },
	[51876732] = { faction="Horde", achievements={ { id=1031, index=12, aQuest=11761, }, }, extinguish=true },
	[51976764] = { faction="Alliance", achievements={ { id=1022, index=12, aQuest=11832, }, }, wardenKeeper=true },
}

ns.points[ 26 ] = { -- The Hinterlands
	[14345007] = { faction="Alliance", achievements={ { id=1022, index=13, aQuest=11826, }, }, wardenKeeper=true },
	[14484981] = { faction="Horde", achievements={ { id=1031, index=13, aQuest=11755, }, }, extinguish=true },
	[76647497] = { faction="Horde", achievements={ { id=1025, index=12, aQuest=11860, }, }, wardenKeeper=true },
	[76707459] = { faction="Alliance", achievements={ { id=1028, index=12, aQuest=11784, }, }, extinguish=true },
}

ns.points[ 18 ] = { -- Tirisfal Glades
	[57055173] = { faction="Alliance", achievements={ { id=1028, index=13, aQuest=11786, }, }, extinguish=true },
	[57235175] = { faction="Horde", achievements={ { id=1025, index=13, aQuest=11862, }, }, wardenKeeper=true },
	[62286691] = { faction="Alliance", achievements={ { id=1145, aQuest=9326, name="Ruins of Lordaeron", }, }, king=true },
}

ns.points[ 22 ] = { -- Western Plaguelands
	[29095659] = { faction="Alliance", achievements={ { id=1028, index=14, aQuest=28918, }, }, extinguish=true },
	[29165734] = { faction="Horde", achievements={ { id=1025, index=14, aQuest=28931, }, }, wardenKeeper=true },
	[43478233] = { faction="Alliance", achievements={ { id=1022, index=14, aQuest=11827, }, }, wardenKeeper=true },
	[43508258] = { faction="Horde", achievements={ { id=1031, index=14, aQuest=11756, }, }, extinguish=true },
}

ns.points[ 52 ] = { -- Westfall
	[44766206] = { faction="Alliance", achievements={ { id=1022, index=15, aQuest=11583, }, }, wardenKeeper=true },
	[45086242] = { faction="Horde", achievements={ { id=1031, index=15, aQuest=11581, }, }, extinguish=true },
}

ns.points[ 56 ] = { -- Wetlands
	[13274717] = { faction="Horde", achievements={ { id=1031, index=16, aQuest=11757, }, }, extinguish=true },
	[13464707] = { faction="Alliance", achievements={ { id=1022, index=16, aQuest=11828, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- THE BURNING CRUSADE / OUTLAND
--
--==================================================================================================================================

ns.points[ 105 ] = { -- Blade's Edge Mountains
	[41576590] = { faction="Alliance", achievements={ { id=1024, index=1, aQuest=11807, }, }, wardenKeeper=true },
	[41766605] = { faction="Horde", achievements={ { id=1033, index=1, aQuest=11736, }, }, extinguish=true },
	[49925866] = { faction="Horde", achievements={ { id=1027, index=1, aQuest=11843, }, }, wardenKeeper=true },
	[50005901] = { faction="Alliance", achievements={ { id=1030, index=1, aQuest=11767, }, }, extinguish=true },
}

ns.points[ 100 ] = { -- Hellfire Peninsular
	[57114204] = { faction="Horde", achievements={ { id=1027, index=2, aQuest=11851, }, }, wardenKeeper=true },
	[57164183] = { faction="Alliance", achievements={ { id=1030, index=2, aQuest=11775, }, }, extinguish=true },
	[61975836] = { faction="Horde", achievements={ { id=1033, index=2, aQuest=11747, }, }, extinguish=true },
	[62175828] = { faction="Alliance", achievements={ { id=1024, index=2, aQuest=11818, }, }, wardenKeeper=true },
}

ns.points[ 109 ] = { -- Netherstorm
	[31106286] = { faction="Horde", achievements={ { id=1033, index=4, aQuest=11759, }, }, extinguish=true },
	[31216266] = { faction="Alliance", achievements={ { id=1024, index=4, aQuest=11830, }, }, wardenKeeper=true },
	[32116832] = { faction="Horde", achievements={ { id=1027, index=4, aQuest=11835, }, }, wardenKeeper=true },
	[32286825] = { faction="Alliance", achievements={ { id=1030, index=4, aQuest=11799, }, }, extinguish=true },
}

ns.points[ 107 ] = { -- Nagrand
	[49616946] = { faction="Alliance", achievements={ { id=1024, index=3, aQuest=11821, }, }, wardenKeeper=true },
	[49676971] = { faction="Horde", achievements={ { id=1033, index=3, aQuest=11750, }, }, extinguish=true },
	[50913414] = { faction="Horde", achievements={ { id=1027, index=3, aQuest=11854, }, }, wardenKeeper=true },
	[51063402] = { faction="Alliance", achievements={ { id=1030, index=3, aQuest=11778, }, }, extinguish=true },
}

ns.points[ 104 ] = { -- Shadowmoon Valley
	[33403053] = { faction="Horde", achievements={ { id=1027, index=5, aQuest=11855, }, }, wardenKeeper=true },
	[33493032] = { faction="Alliance", achievements={ { id=1030, index=5, aQuest=11779, }, }, extinguish=true },
	[39565442] = { faction="Horde", achievements={ { id=1033, index=5, aQuest=11752, }, }, extinguish=true },
	[39635464] = { faction="Alliance", achievements={ { id=1024, index=5, aQuest=11823, }, }, wardenKeeper=true },
}

ns.points[ 108 ] = { -- Terokkar Forest
	[51944317] = { faction="Alliance", achievements={ { id=1030, index=6, aQuest=11782, }, }, extinguish=true },
	[52014291] = { faction="Horde", achievements={ { id=1027, index=6, aQuest=11858, }, }, wardenKeeper=true },
	[54065553] = { faction="Alliance", achievements={ { id=1024, index=6, aQuest=11825, }, }, wardenKeeper=true },
	[54225555] = { faction="Horde", achievements={ { id=1033, index=6, aQuest=11754, }, }, extinguish=true },
}

ns.points[ 102 ] = { -- Zangarmarsh
	[35445161] = { faction="Horde", achievements={ { id=1027, index=7, aQuest=11863, }, }, wardenKeeper=true },
	[35565176] = { faction="Alliance", achievements={ { id=1030, index=7, aQuest=11787, }, }, extinguish=true },
	[68635214] = { faction="Horde", achievements={ { id=1033, index=7, aQuest=11758, }, }, extinguish=true },
	[69795195] = { faction="Alliance", achievements={ { id=1024, index=7, aQuest=11829, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- WRATH OF THE LICH KING / NORTHREND
--
--==================================================================================================================================

ns.points[ 114 ] = { -- Borean Tundra
	[51051179] = { faction="Alliance", achievements={ { id=6007, index=1, aQuest=13441, }, }, extinguish=true },
	[51131154] = { faction="Horde", achievements={ { id=6009, index=2, aQuest=13493, }, }, wardenKeeper=true },
	[55101995] = { faction="Alliance", achievements={ { id=6008, index=8, aQuest=13485, }, }, wardenKeeper=true },
	[55222018] = { faction="Horde", achievements={ { id=6010, index=2, aQuest=13440, }, }, extinguish=true },
}

ns.points[ 127 ] = { -- Crystalsong Forest
	[77647522] = { faction="Horde", achievements={ { id=6010, index=8, aQuest=13447, }, }, extinguish=true },
	[78187495] = { faction="Alliance", achievements={ { id=6008, index=2, aQuest=13491, }, }, wardenKeeper=true },
	[79975321] = { faction="Horde", achievements={ { id=6009, index=8, aQuest=13499, }, }, wardenKeeper=true },
	[80345272] = { faction="Alliance", achievements={ { id=6007, index=6, aQuest=13457, }, }, extinguish=true },
	[90571936] = { faction="Horde", achievements={ { id=6009, index=5, aQuest=13498, }, }, wardenKeeper=true },
	[90841996] = { faction="Alliance", achievements={ { id=6007, index=2, aQuest=13455, }, }, extinguish=true },
	[93622359] = { faction="Horde", achievements={ { id=6010, index=5, aQuest=13446, }, }, extinguish=true },
	[93632285] = { faction="Alliance", achievements={ { id=6008, index=5, aQuest=13490, }, }, wardenKeeper=true },
}

ns.points[ 115 ] = { -- Dragonblight
	[38264847] = { faction="Horde", achievements={ { id=6009, index=1, aQuest=13495, }, }, wardenKeeper=true },
	[38484819] = { faction="Alliance", achievements={ { id=6007, index=8, aQuest=13451, }, }, extinguish=true },
	[75064384] = { faction="Horde", achievements={ { id=6010, index=1, aQuest=13443, }, }, extinguish=true },
	[75294380] = { faction="Alliance", achievements={ { id=6008, index=1, aQuest=13487, }, }, wardenKeeper=true },
	[76621171] = { faction="Horde", achievements={ { id=6010, index=8, aQuest=13447, }, }, extinguish=true },
	[76891158] = { faction="Alliance", achievements={ { id=6008, index=2, aQuest=13491, }, }, wardenKeeper=true },
	[77760103] = { faction="Horde", achievements={ { id=6009, index=8, aQuest=13499, }, }, wardenKeeper=true },
	[77940079] = { faction="Alliance", achievements={ { id=6007, index=6, aQuest=13457, }, }, extinguish=true },
}

ns.points[ 116 ] = { -- Grizzly Hills
	[19136145] = { faction="Alliance", achievements={ { id=6007, index=4, aQuest=13454, }, }, extinguish=true },
	[19326116] = { faction="Horde", achievements={ { id=6009, index=7, aQuest=13497, }, }, wardenKeeper=true },
	[31480638] = { faction="Alliance", achievements={ { id=6007, index=3, aQuest=13458, }, }, extinguish=true },
	[31540675] = { faction="Horde", achievements={ { id=6009, index=6, aQuest=13500, }, }, wardenKeeper=true },
	[33906045] = { faction="Alliance", achievements={ { id=6008, index=7, aQuest=13489, }, }, wardenKeeper=true },
	[34186061] = { faction="Horde", achievements={ { id=6010, index=7, aQuest=13445, }, }, extinguish=true },
}

ns.points[ 117 ] = { -- Howling Fjord
	[48411334] = { faction="Alliance", achievements={ { id=6007, index=5, aQuest=13453, }, }, extinguish=true },
	[48611315] = { faction="Horde", achievements={ { id=6009, index=3, aQuest=13496, }, }, wardenKeeper=true },
	[57771577] = { faction="Horde", achievements={ { id=6010, index=3, aQuest=13444, }, }, extinguish=true },
	[57801612] = { faction="Alliance", achievements={ { id=6008, index=3, aQuest=13488, }, }, wardenKeeper=true },
}

ns.points[ 118 ] = { -- Icecrown
	[09179387] = { faction="Alliance", achievements={ { id=6007, index=7, aQuest=13450, }, }, extinguish=true },
	[09319407] = { faction="Horde", achievements={ { id=6009, index=4, aQuest=13494, }, }, wardenKeeper=true },
	[09589719] = { faction="Horde", achievements={ { id=6010, index=4, aQuest=13442, }, }, extinguish=true },
	[09739705] = { faction="Alliance", achievements={ { id=6008, index=4, aQuest=13486, }, }, wardenKeeper=true },
	[98519305] = { faction="Horde", achievements={ { id=6009, index=8, aQuest=13499, }, }, wardenKeeper=true },
	[98679283] = { faction="Alliance", achievements={ { id=6007, index=6, aQuest=13457, }, }, extinguish=true },
}

ns.points[ 119 ] = { -- Sholazar Basin
	[47306147] = { faction="Alliance", achievements={ { id=6007, index=7, aQuest=13450, }, }, extinguish=true },
	[47506177] = { faction="Horde", achievements={ { id=6009, index=4, aQuest=13494, }, }, wardenKeeper=true },
	[47886626] = { faction="Horde", achievements={ { id=6010, index=4, aQuest=13442, }, }, extinguish=true },
	[48116605] = { faction="Alliance", achievements={ { id=6008, index=4, aQuest=13486, }, }, wardenKeeper=true },
}

ns.points[ 120 ] = { -- The Storm Peaks
	[36219831] = { faction="Horde", achievements={ { id=6009, index=8, aQuest=13499, }, }, wardenKeeper=true },
	[36359812] = { faction="Alliance", achievements={ { id=6007, index=6, aQuest=13457, }, }, extinguish=true },
	[40278535] = { faction="Horde", achievements={ { id=6009, index=5, aQuest=13498, }, }, wardenKeeper=true },
	[40378558] = { faction="Alliance", achievements={ { id=6007, index=2, aQuest=13455, }, }, extinguish=true },
	[41448669] = { faction="Alliance", achievements={ { id=6008, index=5, aQuest=13490, }, }, wardenKeeper=true },
	[41448697] = { faction="Horde", achievements={ { id=6010, index=5, aQuest=13446, }, }, extinguish=true },
	[62689638] = { faction="Alliance", achievements={ { id=6008, index=6, aQuest=13492, }, }, wardenKeeper=true },
	[62779618] = { faction="Horde", achievements={ { id=6010, index=6, aQuest=13449, }, }, extinguish=true },
}

ns.points[ 123 ] = { -- Wintergrasp
	[95739853] = { faction="Horde", achievements={ { id=6009, index=1, aQuest=13495, }, }, wardenKeeper=true },
	[96159800] = { faction="Alliance", achievements={ { id=6007, index=8, aQuest=13451, }, }, extinguish=true },
}

ns.points[ 121 ] = { -- Zul'Drak
	[01417604] = { faction="Horde", achievements={ { id=6010, index=8, aQuest=13447, }, }, extinguish=true },
	[01707590] = { faction="Alliance", achievements={ { id=6008, index=2, aQuest=13491, }, }, wardenKeeper=true },
	[02686405] = { faction="Horde", achievements={ { id=6009, index=8, aQuest=13499, }, }, wardenKeeper=true },
	[02886378] = { faction="Alliance", achievements={ { id=6007, index=6, aQuest=13457, }, }, extinguish=true },
	[08464560] = { faction="Horde", achievements={ { id=6009, index=5, aQuest=13498, }, }, wardenKeeper=true },
	[08614592] = { faction="Alliance", achievements={ { id=6007, index=2, aQuest=13455, }, }, extinguish=true },
	[10124790] = { faction="Horde", achievements={ { id=6010, index=5, aQuest=13446, }, }, extinguish=true },
	[10134750] = { faction="Alliance", achievements={ { id=6008, index=5, aQuest=13490, }, }, wardenKeeper=true },
	[40386130] = { faction="Alliance", achievements={ { id=6008, index=6, aQuest=13492, }, }, wardenKeeper=true },
	[40516101] = { faction="Horde", achievements={ { id=6010, index=6, aQuest=13449, }, }, extinguish=true },
	[43327135] = { faction="Alliance", achievements={ { id=6007, index=3, aQuest=13458, }, }, extinguish=true },
	[43387174] = { faction="Horde", achievements={ { id=6009, index=6, aQuest=13500, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- CATACLYSM
--
--==================================================================================================================================

ns.points[ 204 ] = { -- Abyssal Depths
	[96834446] = { achievements={ { faction="Alliance", id=6011, index=4, aQuest=29031, },
					{ faction="Horde", id=6012, index=1, aQuest=29031, }, }, wardenKeeper=true },
}

ns.points[ 207 ] = { -- Deepholm
	[49405132] = { achievements={ { faction="Alliance", id=6011, index=2, aQuest=29036, },
					{ faction="Horde", id=6012, index=4, aQuest=29036, }, }, wardenKeeper=true },
}

ns.points[ 198 ] = { -- Mount Hyjal
	[62832271] = { achievements={ { faction="Alliance", id=6011, index=5, aQuest=29030, },
					{ faction="Horde", id=6012, index=3, aQuest=29030, }, }, wardenKeeper=true },
}

ns.points[ 205 ] = { -- Shimmering Expanse in Vashj'ir
	[49354199] = { achievements={ { faction="Alliance", id=6011, index=4, aQuest=29031, },
					{ faction="Horde", id=6012, index=1, aQuest=29031, }, }, wardenKeeper=true },
}

ns.points[ 241 ] = { -- Twilight Highlands
	[47142830] = { faction="Horde", achievements={ { id=6014, index=1, aQuest=28943, }, }, extinguish=true },
	[47262896] = { faction="Alliance", achievements={ { id=6011, index=3, aQuest=28945, }, }, wardenKeeper=true },
	[53124618] = { faction="Horde", achievements={ { id=6012, index=2, aQuest=28946, }, }, wardenKeeper=true },
	[53274636] = { faction="Alliance", achievements={ { id=6013, index=1, aQuest=28944, }, }, extinguish=true },
}

ns.points[ 249 ] = { -- Uldum
	[52993457] = { faction="Alliance", achievements={ { id=6013, index=2, aQuest=28948, }, }, extinguish=true },
	[53153454] = { faction="Horde", achievements={ { id=6012, index=5, aQuest=28949, }, }, wardenKeeper=true },
	[53433188] = { faction="Horde", achievements={ { id=6014, index=2, aQuest=28947, }, }, extinguish=true },
	[53603185] = { faction="Alliance", achievements={ { id=6011, index=1, aQuest=28950, }, }, wardenKeeper=true },
}

ns.points[ 1527 ] = { -- Uldum
	[52993457] = { faction="Alliance", achievements={ { id=6013, index=2, aQuest=28948, }, }, extinguish=true },
	[53153454] = { faction="Horde", achievements={ { id=6012, index=5, aQuest=28949, }, }, wardenKeeper=true },
	[53433188] = { faction="Horde", achievements={ { id=6014, index=2, aQuest=28947, }, }, extinguish=true },
	[53603185] = { faction="Alliance", achievements={ { id=6011, index=1, aQuest=28950, }, }, wardenKeeper=true },
}

ns.points[ 203 ] = { -- Vashj'ir
	[64315167] = { achievements={ { faction="Alliance", id=6011, index=4, aQuest=29031, },
					{ faction="Horde", id=6012, index=1, aQuest=29031, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- MISTS OF PANDARIA
--
--==================================================================================================================================

ns.points[ 422 ] = { -- Dread Wastes
	[56076957] = { achievements={ { faction="Alliance", id=8045, index=1, aQuest=32497, },
					{ faction="Horde", id=8044, index=1, aQuest=32497, }, }, wardenKeeper=true },
}

ns.points[ 418 ] = { -- Krasarang Wilds
	[73990949] = { achievements={ { faction="Alliance", id=8045, index=3, aQuest=32499, },
					{ faction="Horde", id=8044, index=3, aQuest=32499, }, }, wardenKeeper=true },
}

ns.points[ 379 ] = { -- Kun-Lai Summit
	[71159086] = { achievements={ { faction="Alliance", id=8045, index=4, aQuest=32500, },
					{ faction="Horde", id=8044, index=4, aQuest=32500, }, }, wardenKeeper=true },
}

ns.points[ 371 ] = { -- The Jade Forest
	[47184718] = { achievements={ { faction="Alliance", id=8045, index=2, aQuest=32498, },
					{ faction="Horde", id=8044, index=2, aQuest=32498, }, }, wardenKeeper=true },
}

ns.points[ 390 ] = { -- Vale of Eternal Blossoms
	[77763397] = { faction="Horde", achievements={ { id=8044, index=6, aQuest=32509, }, }, wardenKeeper=true },
	[77793366] = { faction="Alliance", achievements={ { id=8042, aQuest=32496, }, }, extinguish=true },
	[79683727] = { faction="Alliance", achievements={ { id=8045, index=6, aQuest=32510, }, }, wardenKeeper=true },
	[79903729] = { faction="Horde", achievements={ { id=8043, aQuest=32503, }, }, extinguish=true },
}

ns.points[ 376 ] = { -- Valley of the Four Winds
	[51815132] = { achievements={ { faction="Alliance", id=8045, index=7, aQuest=32502, },
					{ faction="Horde", id=8044, index=7, aQuest=32502, }, }, wardenKeeper=true },
}

ns.points[ 388 ] = { -- Townlong Steppes
	[71525629] = { achievements={ { faction="Alliance", id=8045, index=5, aQuest=32501, },
					{ faction="Horde", id=8044, index=5, aQuest=32501, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- WARLORDS OF DRAENOR / GARRISON
--
--==================================================================================================================================

ns.points[ 525 ] = { -- Frostfire Ridge
	[72616508] = { faction="Horde", achievements={ { id=11284, index=5, aQuest=44580, }, }, wardenKeeper=true },
	[72706521] = { faction="Alliance", achievements={ { id=11276, aQuest=44583, }, }, extinguish=true },
}

ns.points[ 543 ] = { -- Gorgrond
	[43929379] = { achievements={ { faction="Alliance", id=11283, index=4, aQuest=44573, },
					{ faction="Horde", id=11284, index=4, aQuest=44573, }, }, wardenKeeper=true },
}

ns.points[ 550 ] = { -- Nagrand
	[80554770] = { achievements={ { faction="Alliance", id=11283, index=3, aQuest=44572, },
					{ faction="Horde", id=11284, index=3, aQuest=44572, }, }, wardenKeeper=true },
}

ns.points[ 539 ] = { -- Shadowmoon Valley
	[42633599] = { faction="Alliance", achievements={ { id=11283, index=5, aQuest=44579, }, }, wardenKeeper=true },
	[42723589] = { faction="Horde", achievements={ { id=11277, aQuest=44582, }, }, extinguish=true },
}

ns.points[ 542 ] = { -- Spires of Arak
	[48014472] = { achievements={ { faction="Alliance", id=11283, index=1, aQuest=44570, },
					{ faction="Horde", id=11284, index=1, aQuest=44570, }, }, wardenKeeper=true },
}

ns.points[ 535 ] = { -- Talador
	[43467181] = { achievements={ { faction="Alliance", id=11283, index=2, aQuest=44571, },
					{ faction="Horde", id=11284, index=2, aQuest=44571, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- LEGION / BROKEN ISLES
--
--==================================================================================================================================

ns.points[ 630 ] = { -- Azsuna
	[48262969] = { achievements={ { faction="Alliance", id=11280, index=1, aQuest=44574, },
					{ faction="Horde", id=11282, index=1, aQuest=44574, }, }, wardenKeeper=true },
}

ns.points[ 650 ] = { -- Highmountain
	[55528445] = { achievements={ { faction="Alliance", id=11280, index=3, aQuest=44576, },
					{ faction="Horde", id=11282, index=3, aQuest=44576, }, }, wardenKeeper=true },
}

ns.points[ 634 ] = { -- Stormheim
	[32504213] = { achievements={ { faction="Alliance", id=11280, index=4, aQuest=44577, },
					{ faction="Horde", id=11282, index=4, aQuest=44577, }, }, wardenKeeper=true },
}

ns.points[ 680 ] = { -- Suramar
	[22905827] = { faction="Horde", achievements={ { id=11279, aQuest=44624, }, }, extinguish=true },
	[23025835] = { faction="Alliance", achievements={ { id=11280, index=5, aQuest=44613, }, }, wardenKeeper=true },
	[30304528] = { faction="Alliance", achievements={ { id=11278, aQuest=44627, }, }, extinguish=true },
	[30464538] = { faction="Horde", achievements={ { id=11282, index=5, aQuest=44614, }, }, wardenKeeper=true },
}

ns.points[ 641 ] = { -- Val'sharah
	[44885793] = { achievements={ { faction="Alliance", id=11280, index=2, aQuest=44575, },
					{ faction="Horde", id=11282, index=2, aQuest=44575, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- BATTLE FOR AZEROTH / KUL TIRAS & ZANDALAR
--
--==================================================================================================================================

ns.points[ 1165 ] = { -- Dazar'alor in Zuldazar
	[35985713] = { faction="Horde", achievements={ { id=13340, index=1, aQuest=54745, }, }, wardenKeeper=true },
	[36175692] = { faction="Alliance", achievements={ { id=13343, index=1, aQuest=54744, }, }, extinguish=true },
}

ns.points[ 896 ] = { -- Drustvar
	[40164743] = { faction="Horde", achievements={ { id=13342, index=3, aQuest=54742, }, }, extinguish=true },
	[40224760] = { faction="Alliance", achievements={ { id=13341, index=3, aQuest=54743, }, }, wardenKeeper=true },
}

ns.points[ 863 ] = { -- Nazmir
	[40037430] = { faction="Horde", achievements={ { id=13340, index=2, aQuest=54747, }, }, wardenKeeper=true },
	[40137416] = { faction="Alliance", achievements={ { id=13343, index=2, aQuest=54746, }, }, extinguish=true },
}

ns.points[ 942 ] = { -- Stormsong Valley
	[35855133] = { faction="Alliance", achievements={ { id=13341, index=2, aQuest=54741, }, }, wardenKeeper=true },
	[35935148] = { faction="Horde", achievements={ { id=13342, index=2, aQuest=54739, }, }, extinguish=true },
}

ns.points[ 895 ] = { -- Tiragarde Sound
	[76334974] = { faction="Horde", achievements={ { id=13342, index=1, aQuest=54736, }, }, extinguish=true },
	[76354988] = { faction="Alliance", achievements={ { id=13341, index=1, aQuest=54737, }, }, wardenKeeper=true },
}

ns.points[ 864 ] = { -- Vol'dun
	[56014776] = { faction="Horde", achievements={ { id=13340, index=3, aQuest=54750, }, }, wardenKeeper=true },
	[55954764] = { faction="Alliance", achievements={ { id=13343, index=3, aQuest=54749, }, }, extinguish=true },
}

ns.points[ 862 ] = { -- Zuldazar
	[53314811] = { faction="Horde", achievements={ { id=13340, index=1, aQuest=54745, }, }, wardenKeeper=true },
	[53374804] = { faction="Alliance", achievements={ { id=13343, index=1, aQuest=54744, }, }, extinguish=true },
}

--==================================================================================================================================
--
-- SHADOWLANDS
--
--==================================================================================================================================

--==================================================================================================================================
--
-- DRAGONFLIGHT / DRAGON ISLES
--
--==================================================================================================================================

ns.points[ 2023 ] = { -- Ohn'ahran Plains
	[63853501] = { achievements={ { faction="Alliance", id=17737, index=2, aQuest=75617, },
					{ faction="Horde", id=17738, index=2, aQuest=75617, }, }, wardenKeeper=true }, -- Bonfire at 63923490
}

ns.points[ 2025 ] = { -- Thaldraszus
	[40436166] = { achievements={ { faction="Alliance", id=17737, index=4, aQuest=75645, },
					{ faction="Horde", id=17738, index=4, aQuest=75645, }, }, wardenKeeper=true }, -- Bonfire at 40506169
}

ns.points[ 2024 ] = { -- The Azure Span
	[12214757] = { achievements={ { faction="Alliance", id=17737, index=3, aQuest=75640, },
					{ faction="Horde", id=17738, index=3, aQuest=75640, }, }, wardenKeeper=true }, -- Bonfire at 12224749
}

ns.points[ 2022 ] = { -- The Waking Shores
	[45988288] = { achievements={ { faction="Alliance", id=17737, index=1, aQuest=75398, },
					{ faction="Horde", id=17738, index=1, aQuest=75398, }, }, wardenKeeper=true }, -- Bonfire at 45928279
}


ns.points[ 2151 ] = { -- The Forbidden Reach
	[34986090] = { achievements={ { faction="Alliance", id=17737, index=5, aQuest=75647, },
					{ faction="Horde", id=17738, index=5, aQuest=75647, }, }, wardenKeeper=true }, -- Bonfire at 34996105
}

ns.points[ 2112 ] = { -- Valdrakken
	[53396232] = { achievements={ { faction="Alliance", id=17737, index=4, aQuest=75645, },
					{ faction="Horde", id=17738, index=4, aQuest=75645, }, }, wardenKeeper=true }, -- Bonfire at 53906252
}

ns.points[ 2133 ] = { -- Zaralek Cavern
	[55175542] = { achievements={ { faction="Alliance", id=17737, index=6, aQuest=75650, },
					{ faction="Horde", id=17738, index=6, aQuest=75650, }, }, wardenKeeper=true }, -- Bonfire at 55235549
}

ns.points[ 1978 ] = { -- Zaralek Cavern on Dragon Isles
	[89008400] = { achievements={ { faction="Alliance", id=17737, index=6, aQuest=75650, },
					{ faction="Horde", id=17738, index=6, aQuest=75650, }, }, wardenKeeper=true },
}
--==================================================================================================================================
--
-- THE WAR WITHIN / KHAZ ALGAR
--
--==================================================================================================================================

ns.points[ 2255 ] = { -- Azj'Kahet
	[55494337] = { faction="Alliance", achievements={ { id=41632, aQuest=87356, faction="Alliance", },
					{ id=41631, aQuest=87356, faction="Horde", }, }, wardenKeeper=true },
}

ns.points[ 2339 ] = { -- Dornogal
}

ns.points[ 2215 ] = { -- Hallowfall
	[55494337] = { faction="Alliance", achievements={ { id=41632, aQuest=87355, faction="Alliance", },
					{ id=41631, aQuest=87355, faction="Horde", }, }, wardenKeeper=true },
}

ns.points[ 2248 ] = { -- Isle of Dorn
	[55494337] = { faction="Alliance", achievements={ { id=41632, aQuest=87342, faction="Alliance", },
					{ id=41631, aQuest=87342, faction="Horde", }, }, wardenKeeper=true },
}

ns.points[ 2214 ] = { -- The Ringing Deeps
	[55494337] = { faction="Alliance", achievements={ { id=41632, aQuest=87357, faction="Alliance", },
					{ id=41631, aQuest=87357, faction="Horde", }, }, wardenKeeper=true },
}

ns.points[ 2274 ] = { -- Khaz Algar
}

--==================================================================================================================================
--
-- WORLD / OTHER
--
--==================================================================================================================================

ns.points[ 947 ] = { -- Deepholm, Zaralek Cavern on Azeroth
	[46704660] = { achievements={ { faction="Alliance", id=6011, index=2, aQuest=29036, },
					{ faction="Horde", id=6012, index=4, aQuest=29036, }, }, wardenKeeper=true },
}	
ns.points[ 948 ] = { -- Deepholm on The Maelstrom
	[52002700] = { achievements={ { faction="Alliance", id=6011, index=2, aQuest=29036, },
					{ faction="Horde", id=6012, index=4, aQuest=29036, }, }, wardenKeeper=true },
}

--==================================================================================================================================
--
-- TEXTURES
--
-- These textures are all repurposed and as such have non-uniform sizing. In order to homogenise the sizes. I should also allow for
-- non-uniform origin placement as well as adjust the x,y offsets. First 10 are in Common.lua
--==================================================================================================================================

ns.textures[11] = "Interface\\AddOns\\HandyNotes_MidsummerFireFestival\\FireSpirit"
ns.textures[12] = "Interface\\AddOns\\HandyNotes_MidsummerFireFestival\\FireFlower"
ns.textures[13] = "Interface\\AddOns\\HandyNotes_MidsummerFireFestival\\FirePotion"
ns.textures[14] = "Interface\\AddOns\\HandyNotes_MidsummerFireFestival\\SymbolHigh"
ns.textures[15] = "Interface\\AddOns\\HandyNotes_MidsummerFireFestival\\SymbolLow"
ns.scaling[11] = 0.24
ns.scaling[12] = 0.24
ns.scaling[13] = 0.24
ns.scaling[14] = 0.24
ns.scaling[15] = 0.24
