local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Currency = ns.reward.Currency
local Follower = ns.reward.Follower
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Quest = ns.reward.Quest
local Title = ns.reward.Title
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 550, settings = true})


map.nodes[23783861] = RareElite({
    id = 98200,
    quest = 40074,
    rewards = {Pet({item = 129218, id = 1765})} 
}) 

map.nodes[25973472] = RareElite({
    id = 98198,
    quest = 40075,
    rewards = {Pet({item = 129216, id = 1764})} 
}) 

map.nodes[28162964] = RareElite({
    id = 98199,
    quest = 40073,
    rewards = {Pet({item = 129217, id = 1766})} 
}) 

map.nodes[34317690] = Rare({
    id = 79725,
    quest = 34727,
    rewards = {Transmog({item = 116809, slot = L['gun']}), Toy({item = 118244})}
}) 

map.nodes[43857771] = Rare({
    id = 80122,
    quest = 34725,
    note = L['in_cave'],
    rewards = {Currency({id = 824})},
    pois = {POI({42247854})}
}) 

map.nodes[41485043] = Rare({
    id = 83409,
    quest = 35875,
    rewards = {Transmog({item = 116765, slot = L['cloth']})},
    pois = {Path({39094983, 40174996, 41485043, 42614986, 43554883, 45294753})}
}) 

map.nodes[45641508] = Rare({
    id = 84435,
    quest = 36229,
    rewards = {Item({item = 118690}), Currency({id = 824})}
}) 

map.nodes[47587036] = Rare({
    id = 83401,
    quest = 35865,
    rewards = {Pet({item = 116815, id = 1524}), Currency({id = 824})}
}) 

map.nodes[52009000] = RareElite({id = 80370, quest = 37408}) 

map.nodes[52205580] = Rare({
    id = 82764,
    quest = 35715,
    rewards = {Currency({id = 824})}
}) 

map.nodes[54686137] = Rare({
    id = 83634,
    quest = 35931,
    rewards = {Transmog({item = 116797, slot = L['1h_axe']})}
}) 

map.nodes[58008396] = Rare({
    id = 83526,
    quest = 35900,
    rewards = {
        Transmog({item = 118688, slot = L['plate']}), Currency({id = 824})
    }
}) 

map.nodes[58191863] = Rare({
    id = 88208,
    quest = 37637,
    rewards = {Transmog({item = 120317, slot = L['cloak']})}
}) 

map.nodes[60924770] = Rare({
    id = 83542,
    note = L['sean_whitesea_note'],
    quest = 35912,
    rewards = {Transmog({item = 116834, slot = L['leather']})}
}) 

map.nodes[61776899] = Rare({
    id = 83680,
    quest = 35943,
    rewards = {
        Transmog({item = 116800, slot = L['leather']}), Currency({id = 824})
    }
}) 

map.nodes[64893911] = Rare({
    id = 83591,
    quest = 35920,
    rewards = {Transmog({item = 116814, slot = L['cloak']})}
}) 

map.nodes[66695635] = Rare({
    id = 82778,
    quest = 35717,
    rewards = {Currency({id = 824})}
}) 

map.nodes[66685132] = Rare({
    id = 82758,
    quest = 35714,
    rewards = {Transmog({item = 116795, slot = L['cloth']})}
}) 

map.nodes[69814192] = Rare({
    id = 83483,
    quest = 35893,
    rewards = {Transmog({item = 116807, slot = L['shield']})}
}) 

map.nodes[70532931] = Rare({
    id = 83428,
    quest = 35877,
    rewards = {
        Transmog({item = 116808, slot = L['staff']}), Currency({id = 824})
    }
}) 

map.nodes[73585798] = Rare({
    id = 82755,
    note = L['in_cave'],
    quest = 35712,
    rewards = {
        Transmog({item = 118243, slot = L['fist']}), Currency({id = 824})
    }
}) 

map.nodes[74801180] = Rare({
    id = 82975,
    quest = 35836,
    note = L['fangler_note'],
    rewards = {Item({item = 116836})},
    pois = {POI({75301090})}
}) 

map.nodes[75536536] = Rare({
    id = 80057,
    quest = 36128,
    rewards = {Transmog({item = 116806, slot = L['1h_sword']})}
}) 

map.nodes[77006400] = Rare({
    id = 82826,
    quest = 35735,
    note = L['in_cave'] .. ' ' .. L['berserk_t_300_series_mark_ii_note']
}) 

map.nodes[80573060] = Rare({
    id = 83603,
    quest = 35923,
    rewards = {
        Transmog({item = 118245, slot = L['2h_mace']}), Currency({id = 824})
    }
}) 

map.nodes[81115985] = Rare({
    id = 83643,
    quest = 35932,
    rewards = {
        Transmog({item = 116796, slot = L['staff']}), Currency({id = 824})
    }
}) 

map.nodes[81376037] = Rare({id = 81330, rewards = {Toy({item = 120276})}}) 

map.nodes[82667639] = Rare({
    id = 79024,
    quest = 34645,
    rewards = {Transmog({item = 116805, slot = L['plate']})}
}) 

map.nodes[84043681] = Rare({
    id = 84263,
    note = L['graveltooth_note'],
    quest = 36159,
    rewards = {Transmog({item = 118689, slot = L['leather']})}
}) 

map.nodes[84605340] = Rare({id = 82899, quest = 35778}) 

map.nodes[89467282] = Rare({
    id = 82912,
    quest = 35784,
    rewards = {Transmog({item = 118687, slot = L['cloak']})}
}) 

map.nodes[87005500] = Rare({id = 78161, quest = 34862}) 

map.nodes[89004120] = Rare({
    id = 82486,
    quest = 35623,
    rewards = {Item({item = 118679})}
}) 

map.nodes[93092838] = Rare({
    id = 83509,
    note = L['gorepetal_note'],
    quest = 35898,
    rewards = {
        Transmog({item = 116916, slot = L['leather']}), Currency({id = 824})
    },
    pois = {POI({94122635})}
}) 

local Lukhok = Rare({
    id = 50981,
    note = L['multiple_spawn_note'],
    fgroup = 'lukhok',
    rewards = {
        Mount({item = 116661, id = 614}) 
    }
})

map.nodes[66604400] = Lukhok
map.nodes[76203180] = Lukhok
map.nodes[72805360] = Lukhok
map.nodes[79205600] = Lukhok
map.nodes[84606360] = Lukhok
map.nodes[86806560] = Lukhok

local Nakk = Rare({
    id = 50990,
    note = L['multiple_spawn_note'],
    fgroup = 'nakk',
    rewards = {
        Mount({item = 116659, id = 612}) 
    }
}) 

map.nodes[62801540] = Nakk
map.nodes[64601960] = Nakk
map.nodes[55003500] = Nakk
map.nodes[50003440] = Nakk


map.nodes[37717065] = Treasure({
    label = L['treasure_of_kullkrosh_treasure'],
    quest = 34760,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[38345873] = Treasure({
    label = L['goldtoes_plunder_treasure'],
    quest = 36109,
    note = L['goldtoes_plunder_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 114054})
    }
}) 

map.nodes[43225755] = Treasure({
    label = L['genedar_debris_treasure'],
    quest = 35987,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[44696757] = Treasure({
    label = L['genedar_debris_treasure'],
    quest = 36002,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[45635201] = Treasure({
    label = L['adventurers_pack_treasure'],
    quest = 35969,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[45866629] = Treasure({
    label = L['fragment_of_oshugun_treasure'],
    quest = 36020,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 117981, slot = L['shield']})
    }
}) 

map.nodes[47207423] = Treasure({
    label = L['goblin_pack_treasure'],
    quest = 35576,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[48076011] = Treasure({
    label = L['genedar_debris_treasure'],
    quest = 35999,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[48587277] = Treasure({
    label = L['genedar_debris_treasure'],
    quest = 36008,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[50026648] = Treasure({
    label = L['void_infused_crystal_treasure'],
    quest = 35579,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 118264, slot = L['2h_sword']})
    }
}) 

map.nodes[50128228] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35577,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[51716028] = Treasure({
    label = L['warsong_cache_treasure'],
    quest = 35695,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[52414439] = Treasure({
    label = L['warsong_helm_treasure'],
    quest = 36073,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 118250, slot = L['mail']})
    }
}) 

map.nodes[52678008] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35583,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[53416425] = Treasure({
    label = L['adventurers_pouch_treasure'],
    note = L['in_cave'],
    quest = 36088,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    },
    pois = {POI({56486189})}
}) 

Map({id = 553, settings = true}).nodes[66035760] = Treasure({
    quest = 36088,
    label = L['adventurers_pouch_treasure'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[55356820] = Treasure({
    label = L['genedar_debris_treasure'],
    quest = 36011,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[56577295] = Treasure({
    label = L['adventurers_pouch_treasure'],
    quest = 36050,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[57796205] = Treasure({
    label = L['pale_elixir_treasure'],
    quest = 36115,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118278})
    }
}) 

map.nodes[58275249] = Treasure({
    label = L['golden_kaliri_egg_treasure'],
    quest = 35694,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118266})
    }
}) 

map.nodes[58265952] = Treasure({
    label = L['pokkars_thirteenth_axe_treasure'],
    quest = 36021,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 116688, slot = L['1h_axe']})
    }
}) 

map.nodes[61765747] = Treasure({
    label = L['lost_pendant_treasure'],
    quest = 36082,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[62546707] = Treasure({
    label = L['bag_of_herbs_treasure'],
    quest = 36116,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[64591760] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35648,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[64773573] = Treasure({
    label = L['watertight_bag_treasure'],
    quest = 36071,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118235, note = L['bag']})
    }
}) 

map.nodes[64706582] = Treasure({
    label = L['telaar_defender_shield_treasure'],
    quest = 36046,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[66961949] = Treasure({
    label = L['elemental_offering_treasure'],
    quest = 35954,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118234})
    }
}) 

map.nodes[67384909] = Treasure({
    label = L['highmaul_sledge_treasure'],
    quest = 36039,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118252, note = L['ring']})
    }
}) 

map.nodes[67655972] = Treasure({
    label = L['abandoned_cargo_treasure'],
    quest = 35759,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[69945239] = Treasure({
    label = L['adventurers_pack_treasure'],
    quest = 35597,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[70541385] = Treasure({
    label = L['mountain_climbers_pack_treasure'],
    quest = 35643,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[70601861] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35646,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[72716092] = Treasure({
    label = L['polished_saberon_skull_treasure'],
    quest = 36035,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118254, note = L['ring']})
    }
}) 

map.nodes[73071080] = Treasure({
    label = L['a_pile_of_dirt_treasure'],
    quest = 35951,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[72986214] = Treasure({
    label = L['goblin_pack_treasure'],
    quest = 35590,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[73047036] = Treasure({
    label = L['warsong_lockbox_treasure'],
    quest = 35678,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[73052154] = Treasure({
    label = L['freshwater_clam_treasure'],
    quest = 35692,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118233})
    }
}) 

map.nodes[73067554] = Treasure({
    label = L['appropriated_warsong_supplies_treasure'],
    quest = 35673,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[73921406] = Treasure({
    label = L['adventurers_sack_treasure'],
    quest = 35955,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[75156494] = Treasure({
    label = L['saberon_stash_treasure'],
    quest = 36102,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[75236563] = Treasure({
    label = L['important_exploration_supplies_treasure'],
    note = L['in_cave'],
    quest = 36099,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 61986})
    },
    pois = {POI({74926591})}
}) 

map.nodes[75374710] = Treasure({
    label = L['gamblers_purse_treasure'],
    quest = 36074,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118236})
    }
}) 

map.nodes[75826201] = Treasure({
    label = L['adventurers_mace_treasure'],
    quest = 36077,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[76066988] = Treasure({
    label = L['warsong_spear_treasure'],
    quest = 35682,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118678})
    }
}) 

map.nodes[77071662] = Treasure({
    label = L['bounty_of_the_elements_treasure'],
    quest = 36174,
    note = L['in_cave'] .. ' ' .. L['bounty_of_the_elements_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[77312807] = Treasure({
    label = L['bone_carved_dagger_treasure'],
    quest = 35986,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 116760, slot = L['dagger']})
    }
}) 

map.nodes[77835194] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35591,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[78901556] = Treasure({
    label = L['elemental_shackles_treasure'],
    quest = 36036,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118251, note = L['ring']})
    }
}) 

map.nodes[80656054] = Treasure({
    label = L['warsong_spoils_treasure'],
    quest = 35593,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[80967980] = Treasure({
    label = L['ogre_beads_treasure'],
    quest = 36049,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118255, note = L['ring']})
    }
}) 

map.nodes[81083726] = Treasure({
    label = L['brilliant_dreampetal_treasure'],
    quest = 35661,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118262})
    }
}) 

map.nodes[81461307] = Treasure({
    label = L['adventurers_staff_treasure'],
    quest = 35953,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 116640, slot = L['staff']})
    }
}) 

map.nodes[82265659] = Treasure({
    label = L['adventurers_pack_treasure'],
    quest = 35765,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[85415347] = Treasure({
    label = L['burning_blade_cache_treasure'],
    quest = 35696,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[87107287] = Treasure({
    label = L['grizzlemaws_bonepile_treasure'],
    quest = 36051,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 118054})
    }
}) 

map.nodes[87624498] = Treasure({
    label = L['hidden_stash_treasure'],
    quest = 35622,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[87602027] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35662,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[88264262] = Treasure({
    label = L['steamwheedle_supplies_treasure'],
    quest = 35616,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[88901824] = Treasure({
    label = L['fungus_covered_chest_treasure'],
    quest = 35660,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[89073313] = Treasure({
    label = L['smugglers_cache_treasure'],
    quest = 36857,
    note = L['in_cave'] .. ' ' .. L['smugglers_cache_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[89406588] = Treasure({
    label = L['warsong_supplies_treasure'],
    quest = 35976,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[40346864] = Treasure({
    quest = 37435,
    label = L['spirit_coffer_treasure'],
    note = L['in_cave'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    },
    pois = {POI({41756824})}
}) 

map.nodes[35475724] = Treasure({
    quest = 36846,
    label = L['spirits_gift_treasure'],
    note = L['spirits_gift_treasure_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 


map.nodes[56200980] = PetBattle({
    id = 87110,
    rewards = {Achievement({id = 9724, criteria = 27015})}
}) 


map.nodes[80185036] = Collectible({
    label = L['viking_pepe_treasure'],
    note = L['viking_pepe_note'],
    icon = 1044996,
    quest = 39265,
    group = ns.groups.PEPE,
    rewards = {
        Achievement({id = 10053, criteria = 28184}), Item({item = 127865})
    }
}) 


local highmaulPath = Path({
    31823445, 30463435, 30533354, 30813284, 29733211, 29083146, 28263070,
    27202986, 26512966, 26062999, 25343116, 24653239, 23913279, 23463428,
    23143550, 22523464, 23163561, 23173629, 23803760, 23683573, 23953635,
    24813806, 23953635, 24813806, 25043850, 25493882, 25323992, 25814103,
    25323992, 25323996, 25503881, 25613779, 25803737, 25873663, 25473883,
    25963904, 26733922, 26833981, 27004030, 26884094, 27014025, 27414030,
    27523975, 27983981, 27533982, 27383938, 27093895, 27313847, 27443798,
    28073840, 27453787, 28413603, 30793888, 30843999, 30283979, 29873941,
    29633897, 29483844, 29433787, 29563787, 29463743, 29723723, 30023706,
    30333704, 30603714, 30873737, 31123764, 31273793, 31413828, 30973904,
    28243575, 28613531, 29823447, 30213431, 30793434, 31643441
})

map.nodes[50304130] = Collectible({
    id = 87393,
    icon = 463874,
    note = L['steamwheedle_note'] .. '\n\n' .. L['highmaul_farm_path'],
    group = ns.groups.STEAMWHEEDLE,
    rewards = {
        Achievement({id = 9472}), 
        Title({id = 284, pattern = '{title} {player}'}) 
    },
    pois = {Path({50304130, 31823445}), highmaulPath}
}) 

local SteamwheedleRare = Class('SteamwheedleRare', RareElite,
    {group = ns.groups.STEAMWHEEDLE})

map.nodes[62601680] = SteamwheedleRare({
    id = 86732,
    quest = 37211,
    rewards = {Item({item = 118655})}
}) 

map.nodes[64203040] = SteamwheedleRare({
    id = 86743,
    quest = 37221,
    rewards = {Item({item = 118656})}
}) 

map.nodes[60802780] = SteamwheedleRare({
    id = 86750,
    quest = 37225,
    rewards = {Item({item = 118660})}
}) 

map.nodes[48152204] = SteamwheedleRare({
    id = 86771,
    quest = 37223,
    rewards = {Item({item = 118658})}
}) 

map.nodes[41544466] = SteamwheedleRare({
    id = 86835,
    quest = 37226,
    rewards = {Item({item = 118661})}
}) 

map.nodes[51001600] = SteamwheedleRare({
    id = 86774,
    quest = 37210,
    rewards = {Item({item = 118654})}
}) 

map.nodes[60243866] = SteamwheedleRare({
    id = 86729,
    quest = 37222,
    rewards = {Item({item = 118657})}
}) 

map.nodes[34055148] = SteamwheedleRare({
    id = 87666,
    quest = 37224,
    rewards = {Item({item = 118659})}
}) 

map.nodes[37233899] = SteamwheedleRare({
    id = 88951,
    quest = 37520,
    rewards = {Item({item = 120172})}
}) 


local BrokeBackPrecipiceRare = Class('BrokeBackPrecipiceRare', Collectible, {
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.BROKE_BACK_PRECIPICE
})

map.nodes[38001960] = BrokeBackPrecipiceRare({
    id = 87846,
    rewards = {Achievement({id = 9571, criteria = 26320})}
}) 

map.nodes[38602240] = BrokeBackPrecipiceRare({
    id = 87788,
    rewards = {
        Achievement({id = 9571, criteria = 26318}),
        Transmog({item = 119405, slot = L['2h_mace']})
    }
}) 

map.nodes[39581321] = BrokeBackPrecipiceRare({
    id = 87837,
    rewards = {
        Achievement({id = 9571, criteria = 26319}),
        Transmog({item = 119370, slot = L['mail']})
    }
}) 


map.nodes[31823445] = Collectible({
    label = L['finding_your_waystones_label'],
    icon = 528693,
    note = L['finding_your_waystones_note'] .. '\n\n' .. L['highmaul_farm_path'],
    group = ns.groups.FINDING_YOUR_WAYSTONES,
    rewards = {
        Achievement({
            id = 9497,
            criteria = {id = 1, qty = true, suffix = L['ogre_waystones']}
        }) 
    },
    pois = {highmaulPath}
}) 


map.nodes[42093684] = Collectible({
    id = 87361,
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.SONG_OF_SILENCE,
    note = L['signal_horn_note'],
    rewards = {
        Achievement({
            id = 9541,
            criteria = {
                26142, 
                26143 
            }
        })
    },
    pois = {POI({43003560, 43203440, 43603520, 44203560, 44803580})}
})

map.nodes[45603480] = Collectible({
    id = 86959,
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.SONG_OF_SILENCE,
    rewards = {Achievement({id = 9541, criteria = 26140})}
}) 

map.nodes[43103640] = Collectible({
    id = 87234,
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.SONG_OF_SILENCE,
    rewards = {Achievement({id = 9541, criteria = 26141})}
}) 


map.nodes[41703750] = Collectible({
    id = 87522,
    icon = 'peg_yw',
    scale = 1.5,
    group = ns.groups.BURIED_TREASURES,
    note = L['garroshs_shackles'],
    rewards = {Achievement({id = 9548, criteria = 26145})}
}) 

map.nodes[45503680] = Collectible({
    id = 87524,
    icon = 'peg_yw',
    scale = 1.5,
    group = ns.groups.BURIED_TREASURES,
    note = L['warsong_relics'],
    rewards = {Achievement({id = 9548, criteria = 26146})},
    pois = {POI({43003649, 45503680, 42703840})}
}) 

map.nodes[42303450] = Collectible({
    id = 87526,
    icon = 'peg_yw',
    scale = 1.5,
    group = ns.groups.BURIED_TREASURES,
    note = L['stolen_draenei_tome'],
    rewards = {Achievement({id = 9548, criteria = 26148})},
    pois = {POI({45303380, 45103820})}
}) 

map.nodes[46203420] = Collectible({
    id = 87530,
    icon = 'peg_yw',
    scale = 1.5,
    group = ns.groups.BURIED_TREASURES,
    note = L['dirt_mound'],
    rewards = {
        Achievement({
            id = 9548,
            criteria = {
                26147, 
                26149, 
                26150 
            }
        })
    },
    pois = {POI({45603700, 43603880, 42603760, 42203760, 43203660, 44003420})}
})


local StablesTarget = Class('StablesTarget', Collectible, {
    icon = 'peg_bl',
    scale = 1.5,
    group = ns.groups.THE_STABLE_MASTER,
    requires = {
        ns.requirement.Item(118469), 
        ns.requirement.Item(118470) 
    },
    getters = {
        note = function(self)
            local stableMaster = '{npc:86973}' 
            if UnitFactionGroup('player') == 'Horde' then
                stableMaster = '{npc:86979}' 
            end
            return string.gsub(L['stable_master_note'], '{stablemaster}',
                stableMaster)
        end,
        rewards = function(self)
            return {
                Achievement({
                    id = 9539,
                    criteria = self.criteriaID,
                    faction = 'Alliance'
                }), 
                Achievement({
                    id = 9705,
                    criteria = self.criteriaID,
                    faction = 'Horde'
                }), 
                Achievement({
                    id = 9540,
                    criteria = self.criteriaID,
                    faction = 'Alliance'
                }), 
                Achievement({
                    id = 9706,
                    criteria = self.criteriaID,
                    faction = 'Horde'
                }), 
                Mount({item = 116668, id = 621}), 
                Mount({item = 116781, id = 644}), 
                Title({id = 277, pattern = '{title} {player}'}) 
            }
        end
    }
})

map.nodes[63008000] = StablesTarget({id = 87107, criteriaID = 1}) 

map.nodes[79007100] = StablesTarget({id = 87095, criteriaID = 2}) 

map.nodes[43006900] = StablesTarget({id = 87089, criteriaID = 3}) 

map.nodes[90002300] = StablesTarget({id = 87102, criteriaID = 4}) 

map.nodes[53007700] = StablesTarget({id = 87090, criteriaID = 5}) 

map.nodes[69003400] = StablesTarget({id = 87105, criteriaID = 6}) 


map.nodes[58201200] = Collectible({
    id = 88210,
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.MAKING_THE_CUT,
    note = L['making_the_cut_note'],
    rewards = {
        Achievement({id = 9617}) 
    },
    pois = {POI({55401780, 58401600, 58601460, 59601700})}
})


local Voidtalon = Collectible({
    icon = 1094600,
    label = L['edge_of_reality'],
    note = L['edge_of_reality_note'],
    rewards = {
        Mount({id = 682, item = 121815}) 
    }
})

map.nodes[40534764] = Voidtalon
map.nodes[44033082] = Voidtalon
map.nodes[57262656] = Voidtalon


map.nodes[40287611] = Collectible({
    id = 82453,
    icon = 236270,
    note = L['goldmane_follower_note'],
    group = ns.groups.GARRFOLLOWER,
    rewards = {Follower({id = 170, icon = 236270})}
}) 

map.nodes[46371604] = Collectible({
    label = '{quest:34466}', 
    icon = 135932,
    note = L['image_of_archmage_vargoth_follower_note'],
    group = ns.groups.GARRFOLLOWER,
    rewards = {Quest({id = 34466}), Follower({id = 190, icon = 135932})}
}) 

map.nodes[67185601] = Collectible({
    id = 86293,
    icon = 135770,
    note = L['abugar_follower_note'],
    group = ns.groups.GARRFOLLOWER,
    requires = {
        ns.requirement.Item(114245), 
        ns.requirement.Item(114242), 
        ns.requirement.Item(114243) 
    },
    rewards = {Follower({id = 209, icon = 135770})},
    pois = {
        POI({38354934, 65826115, 85423874}), Path({67185601, 38354934}),
        Path({67185601, 65826115}), Path({67185601, 85423874})
    }
}) 


map.nodes[73584230] = ns.node.Squirrel({
    id = 83617,
    rewards = {Achievement({id = 14728, criteria = 15})}
}) 
