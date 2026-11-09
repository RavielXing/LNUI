local ADDON_NAME, ns = ...
local L = ns.locale
local Class = ns.Class
local Map = ns.Map

local Collectible = ns.node.Collectible
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local Safari = ns.node.Safari
local Supply = ns.node.Supply
local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Transmog = ns.reward.Transmog
local Toy = ns.reward.Toy

local Arrow = ns.poi.Arrow
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 895, settings = true})
local bor = Map({id = 1161})


map.nodes[74917894] = Rare({
    id = 132182,
    quest = 50156,
    rewards = {Achievement({id = 12939, criteria = 41793})}
}) 

map.nodes[76098287] = Rare({
    id = 129181,
    quest = 50233,
    rewards = {
        Achievement({id = 12939, criteria = 41795}),
        Achievement({id = 13057, criteria = 41544}),
        Transmog({item = 160451, slot = L['dagger']}), 
        Item({item = 163717}) 
    }
}) 

map.nodes[34503035] = Rare({
    id = 132068,
    quest = 50094,
    rewards = {
        Achievement({id = 12939, criteria = 41796}),
        Transmog({item = 160467, slot = L['mail']}) 
    }
}) 

map.nodes[56296997] = Rare({
    id = 132086,
    quest = 50096,
    rewards = {
        Achievement({id = 12939, criteria = 41797}),
        Achievement({id = 13057, criteria = 41545}),
        Transmog({item = 158650, slot = L['2h_sword']}), 
        Item({item = 163718}) 
    }
}) 

map.nodes[85267342] = Rare({
    id = 139145,
    quest = 51808,
    rewards = {
        Achievement({id = 12939, criteria = 41798}),
        Transmog({item = 154411, slot = L['gun']}) 
    }
}) 

map.nodes[83544482] = Rare({
    id = 130508,
    quest = 49999,
    rewards = {
        Achievement({id = 12939, criteria = 41800}),
        Transmog({item = 160460, slot = L['leather']}) 
    }
}) 

map.nodes[38442070] = Rare({
    id = 132088,
    quest = 50097,
    note = L['in_cave'] .. ' ' .. L['wintersail_note'],
    rewards = {
        Achievement({id = 12939, criteria = 41806}),
        Transmog({item = 155422, slot = L['crossbow']}) 
    }
}) 

map.nodes[72498104] = Rare({
    id = 139152,
    quest = 51809,
    rewards = {
        Achievement({id = 12939, criteria = 41812}),
        Transmog({item = 155271, slot = L['1h_axe']}) 
    }
}) 

map.nodes[90507736] = Rare({
    id = 132211,
    quest = 50155,
    rewards = {
        Achievement({id = 12939, criteria = 41813}),
        Transmog({item = 154467, slot = L['leather']}) 
    }
}) 

map.nodes[60102220] = Rare({
    id = 132127,
    quest = 50137,
    rewards = {
        Achievement({id = 12939, criteria = 41814}),
        Transmog({item = 160454, slot = L['cloth']}) 
    }
}) 

map.nodes[61705154] = Rare({
    id = 130350,
    quest = 49963, 
    note = L['hay_covered_chest_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41012}),
        Transmog({item = 155571, slot = L['cloak']}) 
    },
    pois = {
        Path({
            61705154, 62145219, 62805261, 63395202, 64025146, 64755138,
            65465164, 66235200, 67005203, 67365163
        }) 
    }
}) 

map.nodes[57845590] = Rare({
    id = 139233,
    quest = 53373,
    rewards = {
        Achievement({id = 12939, criteria = 41819}),
        Transmog({item = 158338, slot = L['cloth']}) 
    }
}) 

map.nodes[64301936] = Rare({
    id = 137183,
    quest = 51321,
    note = L['honey_slitherer_note'],
    rewards = {
        Achievement({id = 12939, criteria = 41823}),
        Transmog({item = 160472, slot = L['plate']}) 
    }
}) 

map.nodes[47832223] = Rare({
    id = 131520,
    quest = 49984,
    rewards = {
        Achievement({id = 12939, criteria = 41820}),
        Transmog({item = 158597, slot = L['shield']}) 
    }
}) 

map.nodes[67951999] = Rare({
    id = 134106,
    quest = 50525,
    rewards = {
        Achievement({id = 12939, criteria = 41821}),
        Transmog({item = 155524, slot = L['1h_axe']}) 
    }
}) 

map.nodes[58164931] = Rare({
    id = 139290,
    quest = 51880,
    rewards = {
        Achievement({id = 12939, criteria = 41822}),
        Transmog({item = 154458, slot = L['plate']}) 
    }
}) 

map.nodes[43031675] = Rare({
    id = 131252,
    quest = 49921,
    note = L['in_waterfall_cave'],
    rewards = {
        Achievement({id = 12939, criteria = 41824}),
        Transmog({item = 160461, slot = L['leather']}) 
    }
}) 

map.nodes[64316330] = Rare({
    id = 139205,
    quest = 51833,
    rewards = {
        Achievement({id = 12939, criteria = 41825}),
        Transmog({item = 161599, slot = L['fist']}) 
    }
}) 

map.nodes[38891530] = Rare({
    id = 131262,
    quest = 49923,
    note = L['in_cave'],
    rewards = {Achievement({id = 12939, criteria = 41826})},
    pois = {
        POI({39851491}) 
    }
}) 

map.nodes[64765863] = Rare({
    id = 132179,
    quest = 50148,
    rewards = {Achievement({id = 12939, criteria = 41827})}
}) 

map.nodes[68306356] = Rare({
    id = 139278,
    quest = 51872,
    rewards = {
        Achievement({id = 12939, criteria = 41828}),
        Transmog({item = 154478, slot = L['leather']}) 
    }
}) 

map.nodes[58651480] = Rare({
    id = 127290,
    quest = 48806,
    rewards = {
        Achievement({id = 12939, criteria = 41829}),
        Transmog({item = 154416, slot = L['2h_mace']}) 
    }
}) 

bor.nodes[80594456] = Rare({
    id = 139287,
    quest = 51877,
    parent = map.id,
    rewards = {
        Achievement({id = 12939, criteria = 41830}),
        Transmog({item = 155273, slot = L['1h_axe']}) 
    },
    pois = {
        Path({
            76143832, 78343810, 79844112, 80594456, 80394854, 78485012,
            76764657, 76024247, 76143832
        })
    }
}) 

map.nodes[55123241] = Rare({
    id = 139285,
    quest = 51876,
    rewards = {
        Achievement({id = 12939, criteria = 41831}),
        Transmog({item = 155278, slot = L['dagger']}) 
    }
}) 

map.nodes[80918284] = Rare({
    id = 132280,
    quest = 50160,
    rewards = {
        Achievement({id = 12939, criteria = 41832}),
        Transmog({item = 160455, slot = L['cloth']}) 
    }
}) 

map.nodes[48883702] = Rare({
    id = 139135,
    quest = 51807,
    rewards = {
        Achievement({id = 12939, criteria = 41833}),
        Transmog({item = 155551, slot = L['wand']}) 
    }
}) 

map.nodes[66611382] = Rare({
    id = 139280,
    quest = 51873,
    rewards = {
        Achievement({id = 12939, criteria = 41834}),
        Transmog({item = 154474, slot = L['leather']}) 
    }
}) 

map.nodes[60521753] = Rare({
    id = 133356,
    quest = 50301,
    note = L['tempestria_note'],
    rewards = {
        Achievement({id = 12939, criteria = 41835}),
        Transmog({item = 160466, slot = L['mail']}) 
    }
}) 

map.nodes[55315156] = Rare({
    id = 139289,
    quest = 51879,
    rewards = {
        Achievement({id = 12939, criteria = 41836}),
        Transmog({item = 154448, slot = L['mail']}) 
    }
}) 

map.nodes[63655035] = Rare({
    id = 131389,
    quest = 49942,
    rewards = {Achievement({id = 12939, criteria = 41837})}
}) 

map.nodes[70405573] = Rare({
    id = 139235,
    quest = 51835,
    rewards = {
        Achievement({id = 12939, criteria = 41838}),
        Transmog({item = 159349, slot = L['mail']}) 
    }
}) 

map.nodes[46842064] = Rare({
    id = 132076,
    quest = 50095,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12939, criteria = 41839}),
        Item({item = 160452, note = L['bag']}) 
    }
}) 

map.nodes[70331248] = Rare({
    id = 131984,
    quest = 50073,
    note = L['twin_hearted_note'],
    rewards = {
        Achievement({id = 12939, criteria = 41840}),
        Transmog({item = 160473, slot = L['plate']}) 
    }
}) 




map.nodes[72495814] = Treasure({
    quest = 50442,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12852, criteria = 41013}),
        Item({item = 155381, note = L['ring']}) 
    }
}) 

map.nodes[61786275] = Treasure({
    quest = 52867,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 12852, criteria = 41015})}
}) 

map.nodes[67365163] = Treasure({
    quest = 49963,
    note = L['hay_covered_chest_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41012}),
        Transmog({item = 155571, slot = L['cloak']}) 
    },
    pois = {
        Path({
            61705154, 62145219, 62805261, 63395202, 64025146, 64755138,
            65465164, 66235200, 67005203, 67365163
        }) 
    }
}) 

map.nodes[56033319] = Treasure({
    quest = 52866,
    rewards = {Achievement({id = 12852, criteria = 41014})}
}) 

bor.nodes[63270617] = Treasure({
    quest = 52870,
    note = L['in_small_cave'],
    parent = map.id,
    rewards = {Achievement({id = 12852, criteria = 41016})}
}) 


map.nodes[29222534] = Treasure({
    quest = 52833,
    note = L['pirate_treasure_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41019}),
        Item({item = 162580, quest = 52854})
    }
}) 

map.nodes[48983759] = Treasure({
    quest = 52845,
    note = L['pirate_treasure_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41021}),
        Item({item = 162584, quest = 52860})
    }
}) 

map.nodes[54994608] = Treasure({
    quest = 52807,
    note = L['pirate_treasure_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41018}),
        Item({item = 162571, quest = 52853})
    }
}) 

map.nodes[90507551] = Treasure({
    quest = 52836,
    note = L['pirate_treasure_note'],
    rewards = {
        Achievement({id = 12852, criteria = 41020}),
        Item({item = 162581, quest = 52859})
    }
}) 


local Scroll = Class('Scroll', Treasure, {
    icon = 'scroll',
    label = L['damp_scroll'],
    rewards = {
        Achievement({id = 12852, criteria = 41017}), Toy({item = 161342}) 
    }
})

bor.nodes[55989130] = Scroll({
    quest = 52134,
    note = L['in_water_cave'] .. ' ' .. L['damp_scroll_note_1'],
    pois = {
        POI({61258420}) 
    }
}) 

bor.nodes[61177788] = Scroll({quest = 52135, note = L['damp_scroll_note_2']}) 
bor.nodes[63078186] = Scroll({quest = 52136, note = L['damp_scroll_note_3']}) 
bor.nodes[70328576] = Scroll({quest = 52137, note = L['damp_scroll_note_4']}) 
bor.nodes[67147982] = Scroll({quest = 52138, note = L['damp_scroll_note_5']}) 

bor.nodes[55699108] = Treasure({
    quest = 52195,
    questDeps = {52134, 52135, 52136, 52137, 52138},
    label = L['ominous_altar'],
    note = L['in_water_cave'] .. ' ' .. L['ominous_altar_note'],
    rewards = Scroll.rewards,
    pois = {
        POI({61258420}) 
    }
}) 

map.nodes[73103950] = Treasure({
    quest = 52195,
    note = L['secret_of_the_depths_note'],
    rewards = Scroll.rewards
}) 


local SECRET_CHEST = ns.node.SecretSupply({
    quest = 55347,
    rewards = {Achievement({id = 13317, criteria = 43934})}
}) 

map.nodes[74784443] = SECRET_CHEST
map.nodes[79303730] = SECRET_CHEST
map.nodes[82903650] = SECRET_CHEST


map.nodes[40442072] = Supply({
    quest = 55411,
    fgroup = 'supply_path_1',
    pois = {Arrow({30002033, 70002183})}
})
map.nodes[43802080] = Supply({quest = 55411, fgroup = 'supply_path_1'})
map.nodes[49482106] = Supply({quest = 55411, fgroup = 'supply_path_1'})

map.nodes[76667659] = Supply({
    quest = 55411,
    fgroup = 'supply_path_2',
    pois = {Arrow({78809426, 73004645})}
})
map.nodes[77538379] = Supply({quest = 55411, fgroup = 'supply_path_2'})
map.nodes[78278989] = Supply({quest = 55411, fgroup = 'supply_path_2'})


map.nodes[88628019] = PetBattle({
    id = 141215,
    rewards = {Achievement({id = 12936, criteria = 44218})}
}) 

map.nodes[59583330] = PetBattle({
    id = 141292,
    note = L['delia_hanako_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44219}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 9, oneline = true}), 
        Achievement({id = 13271, criteria = 9, oneline = true}), 
        Achievement({id = 13272, criteria = 9, oneline = true}), 
        Achievement({id = 13273, criteria = 9, oneline = true}), 
        Achievement({id = 13274, criteria = 9, oneline = true}), 
        Achievement({id = 13275, criteria = 9, oneline = true}), 
        Achievement({id = 13277, criteria = 9, oneline = true}), 
        Achievement({id = 13278, criteria = 9, oneline = true}), 
        Achievement({id = 13280, criteria = 9, oneline = true}), 
        Achievement({id = 13281, criteria = 9, oneline = true}) 
    }
}) 

map.nodes[67711285] = PetBattle({
    id = 141479,
    note = L['burly_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44220}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 10, oneline = true}), 
        Achievement({id = 13271, criteria = 10, oneline = true}), 
        Achievement({id = 13272, criteria = 10, oneline = true}), 
        Achievement({id = 13273, criteria = 10, oneline = true}), 
        Achievement({id = 13274, criteria = 10, oneline = true}), 
        Achievement({id = 13275, criteria = 10, oneline = true}), 
        Achievement({id = 13277, criteria = 10, oneline = true}), 
        Achievement({id = 13278, criteria = 10, oneline = true}), 
        Achievement({id = 13280, criteria = 10, oneline = true}), 
        Achievement({id = 13281, criteria = 10, oneline = true}) 
    }
}) 

map.nodes[86213862] = PetBattle({
    id = 141077,
    note = L['kwint_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44217}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 8, oneline = true}), 
        Achievement({id = 13271, criteria = 8, oneline = true}), 
        Achievement({id = 13272, criteria = 8, oneline = true}), 
        Achievement({id = 13273, criteria = 8, oneline = true}), 
        Achievement({id = 13274, criteria = 8, oneline = true}), 
        Achievement({id = 13275, criteria = 8, oneline = true}), 
        Achievement({id = 13277, criteria = 8, oneline = true}), 
        Achievement({id = 13278, criteria = 8, oneline = true}), 
        Achievement({id = 13280, criteria = 8, oneline = true}), 
        Achievement({id = 13281, criteria = 8, oneline = true}) 
    }
}) 


bor.nodes[70622130] = Collectible({
    id = 142167,
    icon = 133200,
    note = L['sausage_sampler_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    parent = map.id,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41648, 
                41651, 
                41652, 
                41653 
            }
        })
    }
}) 

bor.nodes[72606841] = Collectible({
    id = 135525,
    icon = 133200,
    note = L['sausage_sampler_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    parent = map.id,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41652, 
                41653 
            }
        })
    }
}) 

bor.nodes[47454604] = Collectible({
    id = 137407,
    icon = 133200,
    note = L['sausage_sampler_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    parent = map.id,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41648, 
                41651, 
                41652, 
                41653 
            }
        })
    }
}) 


bor.nodes[72426942] = Collectible({
    icon = 1500866,
    note = L['shanty_lively_note'],
    group = ns.groups.SHANTY_RAID,
    parent = map.id,
    rewards = {
        Achievement({id = 13057, criteria = 41541}), Item({item = 163714})
    }
}) 

bor.nodes[53141767] = Collectible({
    icon = 1500866,
    note = L['shanty_inebriation_note'],
    group = ns.groups.SHANTY_RAID,
    parent = map.id,
    rewards = {
        Achievement({id = 13057, criteria = 41543}), Item({item = 163716})
    }
}) 

map.nodes[43482559] = Collectible({
    icon = 1500866,
    note = L['shanty_fruit_note'],
    group = ns.groups.SHANTY_RAID,
    rewards = {
        Achievement({id = 13057, criteria = 41542}), Item({item = 163715})
    }
}) 

map.nodes[73218414] = Collectible({
    icon = 1500866,
    note = L['shanty_horse_note'],
    group = ns.groups.SHANTY_RAID,
    rewards = {
        Achievement({id = 13057, criteria = 41546}), Item({item = 163719})
    }
}) 


bor.nodes[47744734] = Collectible({
    id = 137411,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41396, 
                41400, 
                41403, 
                41406, 
                41415, 
                41417 
            }
        })
    }
}) 

bor.nodes[58177024] = Collectible({
    id = 143487,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41398, 
                41402 
            }
        })
    }
}) 

bor.nodes[69262986] = Collectible({
    id = 142189,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41397, 
                41406, 
                41411, 
                41414, 
                41416, 
                41417 
            }
        })
    }
}) 

bor.nodes[75331442] = Collectible({
    id = 123639,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41396, 
                41399, 
                41400, 
                41401, 
                41407, 
                41410, 
                41417 
            }
        })
    }
}) 

bor.nodes[74241776] = Collectible({
    id = 142188,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41396, 
                41399, 
                41400, 
                41401, 
                41407, 
                41415 
            }
        })
    }
}) 

bor.nodes[71186089] = Collectible({
    id = 149397,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41396, 
                41399, 
                41400, 
                41401, 
                41407, 
                41415 
            }
        })
    }
}) 

bor.nodes[54994361] = Collectible({
    id = 134729,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41397, 
                41406, 
                41411, 
                41414, 
                41416, 
                41417 
            }
        })
    }
}) 

bor.nodes[75451861] = Collectible({
    id = 143246,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41397, 
                41400 
            }
        })
    }
}) 

bor.nodes[74121265] = Collectible({
    id = 135153,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41399, 
                41404, 
                41406, 
                41417 
            }
        })
    }
}) 

bor.nodes[66516137] = Collectible({
    id = 144115,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41399, 
                41404, 
                41406, 
                41417 
            }
        })
    }
}) 

bor.nodes[72141491] = Collectible({
    id = 143244,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41404, 
                41406, 
                41407, 
                41408, 
                41412, 
                41416 
            }
        })
    },
    pois = {
        Path({
            73881267, 73411449, 74791580, 75411818, 74051785, 72651602,
            71101619, 72141491, 73411449
        })
    }
}) 

bor.nodes[53987523] = Collectible({
    id = 139113,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41404, 
                41407, 
                41408 
            }
        })
    }
}) 

bor.nodes[65463929] = Collectible({
    id = 135216,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    parent = map.id,
    rewards = {
        Achievement({id = 13061, criteria = 41404}) 
    }
}) 


map.nodes[49792529] = Collectible({
    id = 126601,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    faction = 'Alliance',
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41404, 
                41406, 
                41407, 
                41408, 
                41412, 
                41416 
            }
        })
    }
}) 

map.nodes[77198426] = Collectible({
    id = 129044,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41397, 
                41400 
            }
        })
    }
}) 


local Citizen = Class('UprightCitizen', Collectible, {
    icon = 516667,
    group = ns.groups.UPRIGHT_CITIZENS,
    note = L['upright_citizens_node']
})

bor.nodes[66806410] = Citizen({
    id = 145107,
    rewards = {
        Achievement({id = 13285, criteria = 43720}), Toy({item = 166247}) 
    }
}) 

bor.nodes[72306160] = Citizen({
    id = 146295,
    rewards = {
        Achievement({id = 13285, criteria = 43719}), Toy({item = 166247}) 
    }
}) 

bor.nodes[72706920] = Citizen({
    id = 145101,
    rewards = {
        Achievement({id = 13285, criteria = 43718}), Toy({item = 166247}) 
    }
}) 


map.nodes[84807780] = ns.node.Squirrel({
    id = 126546,
    rewards = {Achievement({id = 14730, criteria = 50238})},
    pois = {POI({86408120})}
}) 

map.nodes[88207280] = ns.node.Squirrel({
    id = 126519,
    rewards = {Achievement({id = 14730, criteria = 50240})},
    pois = {POI({88207800, 78008060})}
}) 


map.nodes[80602360] =
    Safari.CoastalBounder({pois = {POI({80602360, 80802340})}}) 

map.nodes[77608580] = Safari.GiantWoodworm({
    pois = {
        POI({
            50203580, 53003620, 54801960, 54803320, 55001700, 55001880,
            55203640, 55403500, 55603520, 55801580, 55801660, 55801820,
            57401540, 58201660, 58401500, 58401560, 58801560, 76208140,
            76208160, 77208160, 77608580, 78807160, 78807560, 80007240,
            81207200, 81207320, 82207200, 82807280, 83407600, 84007280,
            84407480, 84607760, 85208120, 85408040, 85608040, 85608180,
            86208260, 86408080, 87408020, 88207500, 88207560, 88808000
        })
    }
}) 

map.nodes[84403720] = Safari.HermitCrab({
    pois = {
        POI({
            56207240, 56807200, 57204960, 57807620, 58205200, 58404900,
            58407280, 58407360, 61403140, 61804580, 62203100, 62803080,
            62804760, 63203040, 64602860, 64802820, 65202740, 66202620,
            69804280, 71204520, 72004340, 72004500, 72404640, 72604620,
            73804680, 74004760, 75204880, 84203920, 84403720, 84804740,
            86003900, 86004280, 86203840, 86204680, 87404940, 87604940,
            88404980, 88405160, 88405360, 89205100, 89604940
        })
    }
}) 

map.nodes[56601560] = Safari.ParasiticBoarfly({
    pois = {
        POI({
            55201660, 55201800, 55401420, 55401640, 55601420, 55601700,
            55601800, 55801580, 56201520, 56601540, 56601560, 56801700,
            57401420, 58001460
        })
    }
}) 

map.nodes[82603220] = Safari.SandybackCrawler({
    pois = {
        POI({
            31001940, 32001940, 34402140, 34602240, 34602360, 34602460,
            35202280, 57207180, 58007400, 60208500, 61408560, 69208000,
            81202280, 81402380, 81803280, 82603220, 84203900, 85404180,
            85603880, 86204300, 86404640, 86404980, 87805160, 88005000,
            88205280, 88804960, 90607560
        })
    }
}) 

bor.nodes[63201680] = Safari.SandybackCrawler({
    pois = {POI({62201600, 62601620, 63201680, 74602440})},
    parent = map.id
}) 

map.nodes[54405340] = Safari.ShackCrab({
    pois = {
        POI({
            28602840, 29002640, 29202520, 29602600, 29602720, 30002880,
            31201980, 31402900, 31602860, 32802300, 35202660, 39002740,
            39802900, 39803040, 40003100, 40402800, 40403240, 40603240,
            40803040, 40803080, 53205400, 54405340, 54607240, 57607100,
            58405680, 58406940, 58606940, 59605940, 65005020, 67404840,
            67405020, 67604840, 67605000, 67804740, 68804680, 69402060,
            69804600, 70402060, 70804600, 72204640, 72204660, 74005040,
            74405080, 74405160, 74605140, 74605180, 75604820, 77004800
        })
    }
}) 

bor.nodes[76202360] = Safari.ShackCrab({
    pois = {
        POI({
            57401100, 59601260, 60001240, 62401600, 62801640, 63201680,
            63601700, 76202340, 76202360, 76202780
        })
    },
    parent = map.id
}) 

map.nodes[46202200] = ns.node.Safari.SlitheringBrownscale({
    pois = {
        POI({
            43602300, 43802180, 44401900, 44402520, 44802300, 45402060,
            45402200, 45601780, 45802260, 46001940, 46202200, 46601800,
            46601920, 47002180, 47401700, 47602100, 47801740, 49201940
        })
    }
})
