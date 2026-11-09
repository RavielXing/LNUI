local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Currency = ns.reward.Currency
local Follower = ns.reward.Follower
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Quest = ns.reward.Quest
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 535, settings = true})
local tombOfSouls = Map({id = 537})


map.nodes[53802580] = Rare({
    id = 77529,
    quest = 34135,
    rewards = {
        Transmog({item = 112263, slot = L['mail']}) 
    }
}) 

map.nodes[46205500] = Rare({
    id = 77614,
    quest = 34145,
    rewards = {
        Transmog({item = 113288, slot = L['dagger']}), 
        Transmog({item = 113287, slot = L['1h_sword']}) 
    }
}) 

map.nodes[37607040] = Rare({
    id = 77620,
    quest = 34165,
    rewards = {
        Transmog({item = 116123, slot = L['1h_mace']}) 
    }
}) 

map.nodes[75405080] = Rare({
    id = 77626,
    quest = 34167,
    rewards = {
        Transmog({item = 112369, slot = L['cloak']}) 
    },
    pois = {Path({75405080, 76705070, 77005260, 78005100})}
}) 

map.nodes[61404920] = Rare({
    id = 77715,
    quest = 34185,
    rewards = {
        Transmog({item = 116124, slot = L['mail']}) 
    },
    pois = {
        Path({
            61404920, 60604800, 61304650, 62704480, 63904330, 65304330,
            65304550, 64004530, 63104590, 62304730, 61404920
        })
    }
}) 

map.nodes[30406500] = Rare({
    id = 77719,
    quest = 34189,
    rewards = {
        Toy({item = 116113}) 
    },
    pois = {
        Path({
            30406500, 31206350, 32306220, 33106330, 33006460, 32706600,
            31306580, 30406500
        })
    }
}) 

map.nodes[59405960] = Rare({
    id = 77741,
    quest = 34196,
    note = L['in_cave'],
    rewards = {
        Transmog({item = 116112, slot = L['fist']}) 
    },
    pois = {POI({60305730})}
}) 

map.nodes[69603360] = Rare({
    id = 77776,
    quest = 34205,
    note = L['wandering_vindicator_note'],
    rewards = {
        Transmog({item = 112261, slot = L['1h_sword']}) 
    }
}) 

map.nodes[49009200] = Rare({id = 77784, quest = 34208}) 

map.nodes[34005720] = Rare({
    id = 77828,
    quest = 34221,
    rewards = {
        Toy({item = 113670}) 
    }
}) 

map.nodes[66808560] = Rare({
    id = 78872,
    quest = 34498,
    note = L['in_cave'],
    rewards = {
        Toy({item = 116125}) 
    },
    pois = {POI({61308410})}
}) 

map.nodes[86002960] = Rare({id = 79334, quest = 34859}) 

map.nodes[37603760] = Rare({
    id = 82988,
    quest = 37348,
    rewards = {
        Achievement({id = 9638, criteria = 26480}),
        Transmog({item = 119394, slot = L['dagger']}) 
    }
}) 

map.nodes[33603780] = Rare({
    id = 82942,
    quest = 37346,
    rewards = {
        Achievement({id = 9638, criteria = 26478}),
        Transmog({item = 119352, slot = L['cloth']}) 
    }
}) 

map.nodes[53809100] = Rare({
    id = 79485,
    quest = 34668,
    rewards = {
        Transmog({item = 116110, slot = L['cloth']}) 
    }
}) 

map.nodes[50208620] = Rare({
    id = 80204,
    quest = 35018,
    rewards = {
        Transmog({item = 112373, slot = L['shield']}) 
    },
    pois = {
        Path({
            50208620, 49408570, 49308440, 49108310, 50408310, 51208360,
            51708430, 50908570, 50208620
        })
    }
}) 

map.nodes[67408060] = Rare({id = 80471, quest = 34929}) 

map.nodes[63602080] = Rare({id = 80524, quest = 34945}) 

map.nodes[37601460] = Rare({
    id = 82922,
    quest = 37343,
    rewards = {
        Achievement({id = 9633, criteria = 26580}),
        Transmog({item = 119371, slot = L['mail']}) 
    }
}) 

map.nodes[47603280] = Rare({
    id = 82992,
    quest = 37341,
    rewards = {Achievement({id = 9633, criteria = 26468})}
}) 

map.nodes[38804960] = Rare({
    id = 82998,
    quest = 37349,
    rewards = {
        Achievement({id = 9638, criteria = 26481}),
        Transmog({item = 119353, slot = L['cloth']}) 
    }
}) 

map.nodes[48002520] = Rare({
    id = 83008,
    quest = 37312,
    rewards = {
        Achievement({id = 9633, criteria = 26467}),
        Transmog({item = 119403, slot = L['1h_sword']}) 
    }
}) 

map.nodes[47603900] = Rare({
    id = 83019,
    quest = 37340,
    rewards = {
        Achievement({id = 9633, criteria = 26466}),
        Transmog({item = 119402, slot = L['1h_sword']}) 
    }
}) 

map.nodes[22207420] = Rare({
    id = 85572,
    quest = 36919,
    rewards = {
        Transmog({item = 120436, slot = L['leather']}) 
    }
}) 

map.nodes[68003500] = Rare({
    id = 86549,
    quest = 36858,
    rewards = {
        Transmog({item = 117562, slot = L['polearm']}) 
    }
}) 

map.nodes[46203140] = Rare({
    id = 88043,
    quest = 37338,
    rewards = {
        Achievement({id = 9633, criteria = 26469}),
        Transmog({item = 119378, slot = L['offhand']}) 
    },
    pois = {
        Path({
            46203140, 45803420, 45003470, 45403660, 46203550, 48003510, 48303370
        })
    }
}) 

map.nodes[38002060] = Rare({
    id = 88494,
    quest = 37342,
    note = L['legion_vanguard_note'],
    rewards = {
        Achievement({id = 9633, criteria = 26579}),
        Transmog({item = 119385, slot = L['plate']}) 
    }
}) 

map.nodes[31404760] = Rare({
    id = 87668,
    quest = 37344,
    note = L['orumo_the_observer_note'],
    rewards = {
        Achievement({id = 9638, criteria = 26476}),
        Pet({item = 119170, id = 1576}) 

    }
}) 

map.nodes[41004200] = Rare({
    id = 82930,
    quest = 37347,
    rewards = {
        Achievement({id = 9638, criteria = 26479}),
        Transmog({item = 119393, slot = L['1h_axe']}) 
    }
}) 

map.nodes[31002680] = Rare({
    id = 82920,
    quest = 37345,
    rewards = {Achievement({id = 9638, criteria = 26477})}
}) 

map.nodes[37604320] = Rare({
    id = 88436,
    quest = 37350,
    rewards = {
        Achievement({id = 9638, criteria = 26582}),
        Transmog({item = 119383, slot = L['plate']}) 
    }
}) 

map.nodes[43203740] = Rare({
    id = 87597,
    quest = 37339,
    rewards = {
        Achievement({id = 9633, criteria = 26465}),
        Transmog({item = 119413, slot = L['crossbow']}) 
    },
    pois = {
        Path({
            43203740, 43103840, 43803910, 44203980, 44504070, 45103890,
            44603750, 43803680, 43203740
        })
    }
}) 

map.nodes[59008740] = Rare({
    id = 77634,
    quest = 34171,
    note = L['taladorantula_note'],
    rewards = {
        Transmog({item = 116126, slot = L['1h_sword']}) 
    }
}) 

map.nodes[56606320] = Rare({
    id = 78710,
    quest = 35220,
    note = L['kharazos_galzomar_sikthiss_note'],
    rewards = {
        Toy({item = 116122}) 
    },
    pois = {Path({56606320, 56606490, 56706730})}
}) 

map.nodes[56606490] = Rare({
    id = 78713,
    quest = 34483,
    note = L['kharazos_galzomar_sikthiss_note'],
    rewards = {
        Toy({item = 116122}) 
    },
    pois = {Path({56606320, 56606490, 56706730})}
}) 

map.nodes[56706730] = Rare({
    id = 78715,
    quest = 35219,
    note = L['kharazos_galzomar_sikthiss_note'],
    rewards = {
        Toy({item = 116122}) 
    },
    pois = {Path({56606320, 56606490, 56706730})}
}) 

map.nodes[43402700] = Rare({
    id = 88071,
    quest = 37337,
    rewards = {
        Achievement({id = 9633, criteria = 26470}),
        Transmog({item = 119350, slot = L['cloak']}) 
    },
    pois = {
        Path({
            43402700, 44402580, 45802580, 46002700, 47302780, 47202920,
            47403090, 46403050, 45303010, 43603020, 43402700
        })
    }
}) 

local Shirzir = Class('Shirzir', Rare, {
    id = 79543,
    quest = 34671,
    rewards = {
        Transmog({item = 112370, slot = L['leather']}) 
    }
})

tombOfSouls.nodes[67602310] = Shirzir()

map.nodes[43005400] = Shirzir({
    note = L['shirzir_note'],
    pois = {POI({41205990})}
})

local Silthide = Rare({
    id = 51015,
    note = L['multiple_spawn_note'],
    fgroup = 'silthide',
    rewards = {
        Mount({item = 116767, id = 630}) 
    }
})

map.nodes[78905540] = Silthide
map.nodes[67406000] = Silthide
map.nodes[61803220] = Silthide
map.nodes[62004500] = Silthide
map.nodes[55608060] = Silthide


map.nodes[33297680] = Treasure({
    label = L['bonechewer_remnants_treasure'],
    quest = 34259,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[35409656] = Treasure({
    label = L['farmers_bounty_treasure'],
    quest = 34249,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[36509610] = Treasure({
    label = L['aarkos_family_treasure_treasure'],
    note = L['aarkos_family_treasure_treasure_note'],
    quest = 34182,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 117567, slot = L['crossbow']}),
        Currency({id = 824})
    }
}) 

map.nodes[37697473] = Treasure({
    label = L['bonechewer_spear_treasure'],
    quest = 34148,
    note = L['in_small_cave'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 112371, slot = L['mail']})
    },
    pois = {POI({36767529})}
}) 

map.nodes[38181241] = Treasure({
    label = L['light_of_the_sea_treasure'],
    quest = 34258,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[38338450] = Treasure({
    label = L['treasure_of_angorosh_treasure'],
    quest = 34257,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116119})
    }
}) 

local teroclaw_nest = Treasure({
    label = L['teroclaw_nest_treasure'],
    fgroup = 'teroclaw_nest',
    scale = 0.8,
    quest = 35162,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Pet({item = 112699, id = 1416})
    }
}) 

map.nodes[39897661] = teroclaw_nest
map.nodes[39357759] = teroclaw_nest
map.nodes[52596167] = teroclaw_nest
map.nodes[51765928] = teroclaw_nest
map.nodes[52435771] = teroclaw_nest
map.nodes[54055623] = teroclaw_nest
map.nodes[53495567] = teroclaw_nest
map.nodes[53375422] = teroclaw_nest
map.nodes[54785247] = teroclaw_nest
map.nodes[55695240] = teroclaw_nest
map.nodes[56835102] = teroclaw_nest
map.nodes[56295354] = teroclaw_nest
map.nodes[57425535] = teroclaw_nest
map.nodes[57505604] = teroclaw_nest
map.nodes[56745697] = teroclaw_nest
map.nodes[56005820] = teroclaw_nest
map.nodes[75125418] = teroclaw_nest
map.nodes[75825499] = teroclaw_nest
map.nodes[75505210] = teroclaw_nest
map.nodes[76275123] = teroclaw_nest
map.nodes[77025231] = teroclaw_nest
map.nodes[78705214] = teroclaw_nest
map.nodes[78095101] = teroclaw_nest
map.nodes[78894956] = teroclaw_nest
map.nodes[78994783] = teroclaw_nest
map.nodes[74524568] = teroclaw_nest
map.nodes[74373406] = teroclaw_nest
map.nodes[74572922] = teroclaw_nest
map.nodes[73413068] = teroclaw_nest
map.nodes[72763560] = teroclaw_nest
map.nodes[72333701] = teroclaw_nest
map.nodes[70923561] = teroclaw_nest
map.nodes[70753196] = teroclaw_nest

local soulbinders_reliquary = Class('soulbinders_reliquary', Treasure, {
    label = L['soulbinders_reliquary_treasure'],
    quest = 34254,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 117570, note = L['ring']})
    }
}) 

tombOfSouls.nodes[28253502] = soulbinders_reliquary()
map.nodes[39515508] = soulbinders_reliquary({
    note = L['shirzir_note'],
    pois = {POI({41255986})}
})

map.nodes[40608950] = Treasure({
    label = L['yuuris_gift_treasure'],
    quest = 34140,
    faction = 'Alliance',
    requires = ns.requirement.Quest(33530), 
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[46959174] = Treasure({
    label = L['relic_of_telmor_treasure'],
    quest = 34256,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116128})
    }
}) 

map.nodes[52562954] = Treasure({
    label = L['luminous_shell_treasure'],
    quest = 34235,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116132, note = L['neck']})
    }
}) 

map.nodes[54002760] = Treasure({
    label = L['ketyas_stash_treasure'],
    note = L['in_cave'],
    quest = 34290,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Pet({item = 116402, id = 1515})
    },
    pois = {POI({53232604})}
}) 

map.nodes[55256672] = Treasure({
    label = L['draenei_weapons_treasure'],
    quest = 34253,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116118}), Currency({id = 824})
    }
}) 

map.nodes[57362866] = Treasure({
    label = L['foremans_lunchbox_treasure'],
    quest = 34238,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Toy({item = 116120})
    }
}) 

map.nodes[58841206] = Treasure({
    label = L['deceptias_smoldering_boots_treasure'],
    quest = 33933,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Toy({item = 108743})
    }
}) 

map.nodes[62083240] = Treasure({
    label = L['amethyl_crystal_treasure'],
    quest = 34236,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116131}), Currency({id = 824})
    }
}) 

map.nodes[62414797] = Treasure({
    label = L['barrel_of_fish_treasure'],
    quest = 34252,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 110506})
    }
}) 

map.nodes[64587920] = Treasure({
    label = L['iron_box_treasure'],
    quest = 34251,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 117571, slot = L['1h_mace']})
    }
}) 

map.nodes[64911331] = Treasure({
    label = L['rooks_tacklebox_treasure'],
    quest = 34232,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116117})
    }
}) 

map.nodes[65461137] = Treasure({
    label = L['jug_of_aged_ironwine_treasure'],
    note = L['in_cave'],
    quest = 34233,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 117568})
    },
    pois = {POI({64800937})}
}) 

map.nodes[65448860] = Treasure({
    label = L['webbed_sac_treasure'],
    note = L['in_cave'],
    quest = 34255,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116129})
    },
    pois = {POI({61308410})}
}) 

map.nodes[65908520] = Treasure({
    label = L['rusted_lockbox_treasure'],
    note = L['rusted_lockbox_treasure_note'],
    quest = 34276,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    },
    pois = {POI({61308410})}
}) 

map.nodes[66498691] = Treasure({
    label = L['curious_deathweb_egg_treasure'],
    note = L['in_cave'],
    quest = 34239,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Toy({item = 117569})
    },
    pois = {POI({61308410})}
}) 

map.nodes[68785621] = Treasure({
    label = L['lightbearer_treasure'],
    quest = 34101,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 109192})
    }
}) 

map.nodes[70130710] = Treasure({
    label = L['burning_blade_cache_treasure'],
    quest = 36937,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 823})
    }
}) 

map.nodes[73525137] = Treasure({
    label = L['bright_coin_treasure'],
    quest = 34471,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116127})
    }
}) 

map.nodes[75684140] = Treasure({
    label = L['keluus_belongings_treasure'],
    quest = 34261,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    }
}) 

map.nodes[75774472] = Treasure({
    label = L['relic_of_aruuna_treasure'],
    quest = 34250,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 116128})
    }
}) 

map.nodes[77044996] = Treasure({
    label = L['charred_sword_treasure'],
    quest = 34248,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Transmog({item = 116116, slot = L['2h_sword']})
    }
}) 

map.nodes[78201480] = Treasure({
    label = L['pure_crystal_dust_treasure'],
    quest = 34263,
    note = L['pure_crystal_dust_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 117572})
    },
    pois = {POI({75342234})}
}) 

map.nodes[81853494] = Treasure({
    label = L['aruuna_mining_cart_treasure'],
    note = L['in_cave'],
    quest = 34260,
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Item({item = 109118})
    },
    pois = {POI({78213556})}
}) 

map.nodes[57207540] = Treasure({
    label = L['isarris_cache_treasure'],
    quest = 34134,
    faction = 'Alliance',
    note = L['isaaris_cache_note'],
    rewards = {Item({item = 117563, note = L['neck']})}
}) 

map.nodes[61107170] = Treasure({
    label = L['noranas_cache_treasure'],
    quest = 34116,
    faction = 'Horde',
    note = L['noranas_cache_note'],
    rewards = {Item({item = 117563, note = L['neck']})}
}) 

map.nodes[75073609] = Treasure({
    quest = 33649,
    label = '{npc:75644}',
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        }), Currency({id = 824})
    }
}) 

map.nodes[28387419] = Treasure({
    quest = 36829,
    label = L['gift_of_the_ancients_treasure'],
    note = L['gift_of_the_ancients_treasure_note'],
    rewards = {
        Achievement({
            id = 9728,
            criteria = {id = 1, qty = true, suffix = L['treasures_discovered']}
        })
    },
    pois = {POI({27877542})}
}) 


map.nodes[49008040] = PetBattle({
    id = 87125,
    rewards = {Achievement({id = 9724, criteria = 27016})}
}) 


map.nodes[50976330] = Collectible({
    label = L['knight_pepe_treasure'],
    note = L['knight_pepe_note'],
    icon = 1044996,
    quest = 39266,
    group = ns.groups.PEPE,
    rewards = {
        Achievement({id = 10053, criteria = 28183}), Item({item = 127869})
    }
}) 


local ShattrathCityRare = Class('ShattrathCityRare', Collectible, {
    icon = 'peg_rd',
    scale = 1.5,
    group = ns.groups.CUT_OFF_THE_HEAD
})

map.nodes[44003800] = ShattrathCityRare({
    id = 87597,
    rewards = {Achievement({id = 9633, criteria = 26465})}
}) 

map.nodes[47603900] = ShattrathCityRare({
    id = 83019,
    rewards = {Achievement({id = 9633, criteria = 26466})}
}) 

map.nodes[48002540] = ShattrathCityRare({
    id = 83008,
    rewards = {Achievement({id = 9633, criteria = 26467})}
}) 

map.nodes[44803720] = ShattrathCityRare({
    id = 82992,
    rewards = {Achievement({id = 9633, criteria = 26468})}
}) 

map.nodes[46603520] = ShattrathCityRare({
    id = 88043,
    rewards = {Achievement({id = 9633, criteria = 26469})},
    pois = {POI({45203540})}
}) 

map.nodes[45203100] = ShattrathCityRare({
    id = 88071,
    rewards = {Achievement({id = 9633, criteria = 26470})},
    pois = {POI({46603100, 47602880, 45802840, 44202920, 43802640})}
}) 

map.nodes[38002060] = ShattrathCityRare({
    id = 88494,
    rewards = {Achievement({id = 9633, criteria = 26579})}
}) 

map.nodes[37601460] = ShattrathCityRare({
    id = 82922,
    rewards = {Achievement({id = 9633, criteria = 26580})}
}) 


local FelPortal = Collectible({
    label = L['fel_portal'],
    icon = 'peg_gn',
    scale = 1.5,
    group = ns.groups.WINGMEN,
    note = L['wingmen_note'],
    rewards = {
        Achievement({
            id = 9499,
            criteria = {
                25890, 
                25894, 
                25895, 
                25891, 
                25893, 
                25889, 
                25892 
            }
        }) 
    }
}) 

map.nodes[57256451] = FelPortal
map.nodes[56336444] = FelPortal
map.nodes[55436489] = FelPortal


local Voidtalon = Collectible({
    icon = 1094600,
    label = L['edge_of_reality'],
    note = L['edge_of_reality_note'],
    rewards = {
        Mount({id = 682, item = 121815}) 
    }
})

map.nodes[39885561] = Voidtalon
map.nodes[46265256] = Voidtalon
map.nodes[47164882] = Voidtalon
map.nodes[52144113] = Voidtalon
map.nodes[52252587] = Voidtalon
map.nodes[52683437] = Voidtalon
map.nodes[50963241] = Voidtalon


map.nodes[58095306] = Collectible({
    id = 85768,
    icon = 136172,
    group = ns.groups.GARRFOLLOWER,
    note = L['aeda_brightdawn_follower_note'],
    faction = 'Horde',
    rewards = {Follower({id = 207, icon = 136172})}
}) 

map.nodes[57405120] = Collectible({
    id = 85772,
    icon = 236264,
    group = ns.groups.GARRFOLLOWER,
    note = L['defender_illona_follower_note'],
    faction = 'Alliance',
    rewards = {Follower({id = 207, icon = 236264})}
}) 

map.nodes[64214772] = Collectible({
    id = 79870,
    icon = 132347,
    group = ns.groups.GARRFOLLOWER,
    faction = 'Horde',
    note = string.format(L['pleasure_bot_8000_follower_note'], 34751),
    rewards = {Follower({id = 171, icon = 132347})}
}) 

map.nodes[62755038] = Collectible({
    id = 79901,
    icon = 132347,
    group = ns.groups.GARRFOLLOWER,
    faction = 'Alliance',
    note = string.format(L['pleasure_bot_8000_follower_note'], 34761),
    rewards = {Follower({id = 171, icon = 132347})}
}) 

map.nodes[56902597] = Collectible({
    id = 85776,
    icon = 132355,
    group = ns.groups.GARRFOLLOWER,
    note = L['ahm_follower_note'],
    rewards = {Follower({id = 208, icon = 132355})}
}) 

map.nodes[45283706] = Collectible({
    label = '{quest:34465}', 
    icon = 135932,
    group = ns.groups.GARRFOLLOWER,
    note = L['image_of_archmage_vargoth_follower_note'],
    rewards = {Quest({id = 34465}), Follower({id = 190, icon = 135932})}
}) 

map.nodes[85003100] = Collectible({
    id = 86949,
    icon = 135932,
    group = ns.groups.GARRFOLLOWER,
    quest = 34472, 
    note = L['image_of_archmage_vargoth_follower_note'],
    requires = {
        ns.requirement.Quest(34463), 
        ns.requirement.Quest(34464), 
        ns.requirement.Quest(34465), 
        ns.requirement.Quest(34466) 
    },
    rewards = {Follower({id = 190, icon = 135932})}
}) 


map.nodes[80932730] = ns.node.Squirrel({
    id = 88996,
    rewards = {Achievement({id = 14728, criteria = 12})}
}) 

map.nodes[38716966] = ns.node.Squirrel({
    id = 88975,
    label = '{npc:88975}, {npc:88994}',
    rewards = {Achievement({id = 14728, criteria = {1, 6}})}
}) 

map.nodes[55768145] = ns.node.Squirrel({
    id = 88983,
    rewards = {Achievement({id = 14728, criteria = 7})}
}) 
