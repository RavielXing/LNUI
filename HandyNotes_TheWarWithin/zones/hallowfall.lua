local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local DisturbedEarth = ns.node.DisturbedEarth
local PT = ns.node.ProfessionTreasures
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure

local FlightMaster = ns.node.FlightMaster
local LoreObject = ns.node.LoreObject
local SkyridingGlyph = ns.node.SkyridingGlyph

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Recipe = ns.reward.Recipe
local Reputation = ns.reward.Reputation
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local ItemStatus = ns.tooltip.ItemStatus

local Circle = ns.poi.Circle
local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 2215, settings = true})


local BeledarInterval = Class('BeledarInterval', ns.Interval, {
    initial = {},
    interval = 10800,
    text = L['beledars_spawn_note']
})

function BeledarInterval:Next()
    local now = GetServerTime()
    local timeLeft = (GetQuestResetTime() + 3660) % self.interval
    return now + timeLeft, timeLeft
end

local BeledarsSpawn = Class('BeledarsSpawn', RareElite, {
    id = 207802,
    quest = 81763,
    interval = BeledarInterval(),
    rewards = {
        Achievement({id = 40851, criteria = 69716}),
        Mount({item = 223315, id = 2192}),
        Reputation({id = 2570, gain = 150, quest = 85164})
    },
    pois = {
        POI({
            25825754, 32673962, 37207191, 37744585, 38382474, 42733133,
            45252569, 47015504, 48853197, 50514857, 51427080, 54833679,
            58034885, 58612883, 60451862, 61380753, 62823857, 68123014,
            71976558, 72804152
        })
    }
})

map.nodes[25004500] = BeledarsSpawn()


map.nodes[65052965] = RareElite({
    id = 206514,
    quest = 82558,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69720}),
        Reputation({id = 2570, gain = 150, quest = 84052}),
        Transmog({item = 223935, type = L['cloth']}),
        Transmog({item = 223928, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221238, type = L['staff']})
    }
})

map.nodes[67552316] = RareElite({
    id = 214757,
    quest = 82560,
    note = L['croakit_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69722}),
        Reputation({id = 2570, gain = 150, quest = 84054}),
        Transmog({item = 223938, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221251, type = L['2h_axe']}),
        Transmog({item = 221246, type = L['staff']}),
        Transmog({item = 221247, type = L['crossbow']})
    },
    pois = {POI({65802355})}
})

map.nodes[63643205] = RareElite({
    id = 206184,
    quest = 82559,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69721}),
        Reputation({id = 2570, gain = 150, quest = 84053}),
        Transmog({item = 223927, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221253, type = L['fist']}),
        Transmog({item = 221250, type = L['1h_sword']})
    }
})

map.nodes[44744241] = Rare({
    id = 221753,
    quest = 81880,
    note = L['deathtide_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69717}),
        Reputation({id = 2570, gain = 150, quest = 85165}),
        Transmog({item = 225997}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223920, type = L['shield']})
    },
    pois = {
        POI({
            label = '{item:220124}',
            color = 'Green',
            points = {48001668, 48805020}
        }),
        POI({
            label = '{item:220122}',
            color = 'Red',
            points = {
                28925120, 34185782, 34365357, 43451413, 50094966, 53771913,
                55142344, 52385016
            }
        })
    }
})

map.nodes[72116435] = Rare({
    id = 218458,
    quest = 80011,
    rewards = {
        Achievement({id = 40851, criteria = 69703}),
        Reputation({id = 2570, gain = 150, quest = 80011}),
        Transmog({item = 223394, type = L['plate']}),
        Transmog({item = 223393, type = L['leather']}),
        Transmog({item = 223396, type = L['mail']}),
        Transmog({item = 223395, type = L['cloth']})
    }
})

map.nodes[63931977] = RareElite({
    id = 221179,
    quest = 82562,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69724}),
        Reputation({id = 2570, gain = 150, quest = 84056}),
        Transmog({item = 223936, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223918, type = L['gun']}),
        Transmog({item = 223919, type = L['1h_mace']})
    }
})

map.nodes[62011683] = RareElite({
    id = 207780,
    quest = 82564,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69727}),
        Reputation({id = 2570, gain = 150, quest = 84059}),
        Transmog({item = 223925, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221248, type = L['1h_axe']}),
        Transmog({item = 221255, type = L['dagger']})
    }
})

map.nodes[36807187] = Rare({
    id = 221767,
    quest = 81881,
    rewards = {
        Achievement({id = 40851, criteria = 69707}),
        Reputation({id = 2570, gain = 150, quest = 81881})
    }
})

map.nodes[36905469] = Rare({
    id = 221551,
    quest = 81761,
    rewards = {
        Achievement({id = 40851, criteria = 69706}),
        Reputation({id = 2570, gain = 150, quest = 81761}),
        Transmog({item = 223397, slot = L['plate']}),
        Transmog({item = 223399, slot = L['mail']}),
        Transmog({item = 223400, slot = L['leather']}),
        Transmog({item = 223398, slot = L['cloth']})
    },
    pois = {
        Path({
            36905469, 36905429, 36855379, 36735331, 36555288, 36345249,
            36065219, 35685190, 35495149, 35335104, 35175059, 35065035,
            34835090, 34665135, 34505180, 34115202, 33725179, 33325155,
            32935132, 32705124, 32815171, 32945218, 33065266, 33195313,
            33075353, 32675373, 32275396, 31875418, 31485440, 31255461,
            31465481, 31825500, 32225522, 32615544, 33005566, 33255602,
            33115648, 32995695, 32865743, 32765791, 33165776, 33565753,
            33965730, 34435735, 34635776, 34805820, 35055875, 35295826,
            35485783, 35655740, 36025709, 36305680, 36555644, 36735602,
            36845554, 36905504, 36915462
        })
    }
})

map.nodes[33122687] = Rare({
    id = 221668,
    quest = 81836,
    rewards = {
        Achievement({id = 40851, criteria = 69712}),
        Reputation({id = 2570, gain = 150, quest = 84065}),
        Transmog({item = 221211, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221248, type = L['1h_axe']}),
        Transmog({item = 221255, type = L['dagger']})
    },
    pois = {
        Path({
            20005108, 21234999, 22614911, 23814796, 24974684, 26234575,
            27724486, 29244409, 30744342, 31084181, 30414033, 29213918,
            28083795, 27033665, 26183527, 25963369, 26733228, 28243161,
            29813119, 31383148, 32253007, 32722850, 33122687, 33752531,
            34702396, 35702260, 36762134, 38242057, 39611962, 40801845,
            41521700, 41741536, 42141377, 42681215, 43201051, 43790895, 44730761
        })
    }
})

map.nodes[57046433] = Rare({
    id = 218426,
    quest = 80006,
    rewards = {
        Achievement({id = 40851, criteria = 69704}),
        Reputation({id = 2570, gain = 150, quest = 80006}),
        Transmog({item = 223379, type = L['plate']}),
        Transmog({item = 223380, type = L['mail']}),
        Transmog({item = 223381, type = L['leather']}),
        Transmog({item = 223374, type = L['cloth']})
    }
})

map.nodes[23005922] = Rare({
    id = 221534,
    quest = 81756,
    rewards = {
        Achievement({id = 40851, criteria = 69710}),
        Reputation({id = 2570, gain = 150, quest = 84063}),
        Transmog({item = 221207, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221246, type = L['staff']}),
        Transmog({item = 221251, type = L['2h_axe']}),
        Transmog({item = 221247, type = L['crossbow']})
    }
})

map.nodes[63452854] = RareElite({
    id = 206203,
    quest = 82557,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69719}),
        Reputation({id = 2570, gain = 150, quest = 84051}),
        Transmog({item = 223924, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221252, type = L['2h_sword']}),
        Transmog({item = 221240, type = L['1h_sword']})
    }
})

map.nodes[52132681] = Rare({
    id = 218452,
    quest = 80010,
    note = L['murkshade_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69705}),
        Reputation({id = 2570, gain = 150, quest = 80010}),
        Transmog({item = 223384, type = L['cloth']}),
        Transmog({item = 223382, type = L['leather']}),
        Transmog({item = 223385, type = L['mail']}),
        Transmog({item = 223383, type = L['plate']})
    }
})

map.nodes[61981331] = RareElite({
    id = 220771,
    quest = 82565,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69728}),
        Reputation({id = 2570, gain = 150, quest = 84060}),
        Transmog({item = 223934, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221248, type = L['1h_axe']}),
        Transmog({item = 221255, type = L['dagger']})
    }
})

map.nodes[61613277] = RareElite({
    id = 206977,
    quest = 82563,
    note = L['parasidious_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69725}),
        Reputation({id = 2570, gain = 150, quest = 84057}),
        Transmog({item = 223940, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221250, type = L['1h_sword']}),
        Transmog({item = 221253, type = L['fist']})
    },
    pois = {POI({64463107, label = '{npc:206533}'})}
})

map.nodes[57304857] = Rare({
    id = 221786,
    quest = 81882,
    rewards = {
        Achievement({id = 40851, criteria = 69715}),
        Reputation({id = 2570, gain = 150, quest = 84068}),
        Transmog({item = 221225, type = L['cloth']}),
        Transmog({item = 223007, type = L['polearm']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221251, type = L['2h_axe']}),
        Transmog({item = 221247, type = L['crossbow']}),
        Transmog({item = 221246, type = L['staff']})
    }
})

map.nodes[61943197] = RareElite({
    id = 207826,
    quest = 82566,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69726}),
        Reputation({id = 2570, gain = 150, quest = 84058}),
        Transmog({item = 223932, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221252, type = L['2h_sword']}),
        Transmog({item = 221240, type = L['1h_sword']})
    }
})

map.nodes[35943547] = Rare({
    id = 221708,
    quest = 81853,
    rewards = {
        Achievement({id = 40851, criteria = 69714}),
        Reputation({id = 2570, gain = 150, quest = 84067}),
        Transmog({item = 221245, type = L['leather']}),
        Transmog({item = 221241, type = L['dagger']})
    }
})

map.nodes[73405259] = Rare({
    id = 215805,
    quest = 79271,
    rewards = {
        Achievement({id = 40851, criteria = 69709}),
        Reputation({id = 2570, gain = 150, quest = 84062}),
        Transmog({item = 221223, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221253, type = L['fist']}),
        Transmog({item = 221250, type = L['1h_sword']})
    }
})

map.nodes[43602994] = Rare({
    id = 221690,
    quest = 81849,
    rewards = {
        Achievement({id = 40851, criteria = 69713}),
        Reputation({id = 2570, gain = 150, quest = 84066}),
        Transmog({item = 221216, type = L['plate']}),
        Transmog({item = 221508, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221251, type = L['2h_axe']}),
        Transmog({item = 221247, type = L['crossbow']}),
        Transmog({item = 221246, type = L['staff']})
    }
})

map.nodes[44011637] = Rare({
    id = 221648,
    quest = 81791,
    rewards = {
        Achievement({id = 40851, criteria = 69711}),
        Reputation({id = 2570, gain = 150, quest = 84064}),
        Transmog({item = 221229, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221251, type = L['2h_axe']}),
        Transmog({item = 221247, type = L['crossbow']}),
        Transmog({item = 221246, type = L['staff']})
    }
})

map.nodes[56486899] = Rare({
    id = 218444,
    quest = 80009,
    rewards = {
        Achievement({id = 40851, criteria = 69708}),
        Reputation({id = 2570, gain = 150, quest = 84061}),
        Transmog({item = 221215, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221252, type = L['2h_sword']}),
        Transmog({item = 221240, type = L['1h_sword']})
    }
})

map.nodes[66432411] = RareElite({
    id = 207803,
    quest = 82561,
    note = L['spreading_the_light_rares_note'],
    rewards = {
        Achievement({id = 40851, criteria = 69723}),
        Reputation({id = 2570, gain = 150, quest = 84055}),
        Transmog({item = 223933, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223920, type = L['shield']})
    }
})

map.nodes[63782057] = Rare({
    id = 214905,
    quest = nil,
    pois = {
        Path({
            62102153, 62622116, 63162080, 63782057, 63932018, 63761978,
            63641936, 63531893, 63341857, 62931795
        })
    },
    fgroup = 'mycelium'
})



map.nodes[62090835] = Rare({
    id = 214905,
    quest = nil,
    pois = {Path({62880584, 62230644, 61870771, 62380853, 63490849})},
    fgroup = 'mycelium'
})


map.nodes[40035112] = Treasure({
    quest = 83298,
    note = L['arathi_loremaster_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69695}),
        Reputation({id = 2570, gain = 150, quest = 83298}),
        Toy({item = 225659})
    },
    pois = {
        POI({48756471}), Path({Circle({origin = 48756471, radius = 2})}),
        POI({69344394}), Path({Circle({origin = 69344394, radius = 2})}),
        POI({64182812}), Path({Circle({origin = 64182812, radius = 2})}),
        POI({56586518}), Path({Circle({origin = 56586518, radius = 2})}),
        POI({70225684}), Path({Circle({origin = 70225684, radius = 2})}),
        POI({48153959}), Path({Circle({origin = 48153959, radius = 2})})
    }
})


map.nodes[41795827] = Treasure({
    quest = 83263,
    note = L['caesper_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69692}),
        Reputation({id = 2570, gain = 150, quest = 83263}),
        Recipe({item = 225639, profession = 185})
    },
    pois = {
        POI({label = '{npc:217645}', color = 'Blue', points = {69254397}}),
        Path({Circle({origin = 69254397, radius = 2})})
    }
})

map.nodes[59525966] = Treasure({
    quest = 83284,
    location = L['in_cave'],
    note = L['dark_ritual_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69694}),
        Reputation({id = 2570, gain = 150, quest = 83284}),
        Item({item = 225693, note = L['trinket']})
    },
    pois = {
        Entrance({59656067})
    }
})

map.nodes[58382715] = Treasure({
    quest = 81468,
    location = L['in_small_cave'],
    note = L['illuminated_footlocker_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69701}),
        Reputation({id = 2570, gain = 150, quest = 81468}),
        Toy({item = 224552})
    },
    pois = {Entrance({57642740})}
})

local IllusiveKobyssLure = Class('IllusiveKobyssLure', Treasure, {
    quest = 83299,
    rlabel = ns.status.Gray('{item:225641}'),
    fgroup = 'illusive_kobyss_lure',
    rewards = {
        Achievement({id = 40848, criteria = 69696}),
        Reputation({id = 2570, gain = 150, quest = 83299}),
        Toy({item = 225641})
    }
})

function IllusiveKobyssLure.getters:note()
    local note = L['illusive_kobyss_lure_note']
    note = note .. ItemStatus(225554, 1, '{item:225554}')
    note = note .. ItemStatus(225558, 1, '{item:225558}')
    note = note .. ItemStatus(225559, 1, '{item:225559}')
    note = note .. ItemStatus(225560, 1, '{item:225560}')
    return note
end

map.nodes[55362720] = IllusiveKobyssLure({
    label = '{item:225554}',
    location = L['sunless_lure_location'],
    pois = {
        POI({
            color = 'Yellow',
            points = {
                54962723, 54632815, 53532879, 53462991, 53942986, 53782639
            }
        })
    }
})

map.nodes[47611854] = IllusiveKobyssLure({
    label = '{item:225558}',
    location = L['murkfin_lure_location'],
    pois = {
        POI({
            color = 'Orange',
            points = {
                46421831, 46271596, 45961566, 45171463, 44791220, 44531189,
                44931131, 44991046, 46281055, 46471247, 46581366, 47061512,
                48191456, 47941494, 48301671, 48221749, 44191467, 43731380
            }
        })
    }
})

map.nodes[50655037] = IllusiveKobyssLure({
    label = '{item:225559}',
    location = L['hungering_shimmerfin_location'],
    pois = {
        POI({
            color = 'Red',
            points = {51914861, 51475176, 50765233, 49194822, 50674744}
        })
    }
})

map.nodes[34965465] = IllusiveKobyssLure({
    label = '{item:225560}',
    location = L['ragefin_necrostaff_location'],
    pois = {Path({Circle({origin = 34965465, radius = 1.5})})}
})

map.nodes[55796954] = Treasure({
    quest = 81971,
    location = L['jewel_of_the_cliffs_location'],
    rewards = {
        Achievement({id = 40848, criteria = 69697}),
        Reputation({id = 2570, gain = 150, quest = 81971}),
        Item({item = 224580})
    }
})

map.nodes[50071385] = Treasure({
    quest = 81978,
    note = L['lost_necklace_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69699}),
        Reputation({id = 2570, gain = 150, quest = 81978}),
        Item({item = 224575, note = L['neck']})
    }
})

map.nodes[30233875] = Treasure({
    quest = 81972,
    location = L['priory_satchel_location'],
    rewards = {
        Achievement({id = 40848, criteria = 69698}),
        Reputation({id = 2570, gain = 150, quest = 81972}),
        Item({item = 224578, note = L['bag']})
    }
})

map.nodes[45944513] = Treasure({
    quest = 82005,
    location = L['in_water'],
    note = L['sky_captains_sunken_cache_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69700}),
        Reputation({id = 2570, gain = 150, quest = 82005}),
        Toy({item = 224554})
    },
    pois = {
        Path({
            color = 'Green',
            quest = 82012,
            points = {
                50285167, 51255187, 52245197, 53275188, 54235171, 55115155,
                56055131, 56855106, 57785082, 58705052, 59655013, 60654982,
                61474943, 62074875, 62504792, 62784687, 62774598, 62464500,
                61974406, 61454330, 60814264, 60114201, 59454139, 58754080,
                58134025, 57503970, 56873913, 56253855, 55613801, 54973750,
                54343695, 53713640, 53093588, 52433536, 51763487, 50983433,
                50113372, 49423325, 48573265, 47753230, 46813261, 46093331,
                45413384, 44883456, 44433547, 44103641, 43863744, 43733853,
                43643960, 43574073, 43594183, 43774286, 44074387, 44454486,
                44824577, 45204669, 45634760, 46134845, 46674913, 47304976,
                47955033, 48605083, 49395131, 50285167
            }
        }),
        Path({
            color = 'Yellow',
            quest = 82024,
            points = {
                49245744, 49365640, 49535553, 49615452, 49755337, 49715233,
                49445133, 49025041, 48524957, 47974878, 47424805, 46834738,
                46134676, 45464628, 44554580, 43594549, 42654536, 41694524,
                40754517, 39754511, 38794507, 37854504, 36894506, 35914510,
                34934523, 33994547, 33104590, 32434641, 31794692, 31114742,
                30504800, 30094888, 29844993, 29735102, 29775217, 29905331,
                30065433, 30325527, 30905608, 31435683, 32165737, 32995774,
                33965814, 34885844, 35855871, 36685904, 37495933, 38395971,
                39246015, 40036065, 40716112, 41396160, 42106220, 42786267,
                43716310, 44636349, 45636343, 46586309, 47186251, 47786183,
                48226097, 48555998, 48875899, 49155797, 49245744
            }
        }),
        Path({
            color = 'Orange',
            quest = 82026,
            points = {
                53482382, 53772273, 54022179, 54302070, 54541971, 54771878,
                54971791, 55241702, 55471615, 55521503, 55371398, 55171293,
                54931192, 54591099, 54151012, 53550932, 52990871, 52270818,
                51420777, 50460734, 49460704, 48510705, 47510718, 46550748,
                45690804, 45140878, 44670970, 44281066, 43961159, 43641265,
                43471375, 43411482, 43371587, 43341694, 43381798, 43501908,
                43582012, 43672123, 43792236, 44002342, 44342443, 44762542,
                45212633, 45622709, 46152808, 46642878, 47292951, 47833017,
                48613070, 49473105, 50463112, 51283047, 51762943, 52052855,
                52342764, 52672661, 53012548, 53272460, 53482382
            }
        }),
        Path({
            color = 'Red',
            quest = 82025,
            points = {
                41954204, 41204260, 40264305, 39344337, 38384359, 37434363,
                36434356, 35434348, 34494339, 33554319, 32624282, 31664252,
                30694214, 30034163, 29394101, 28824037, 28283960, 27863874,
                27583774, 27483670, 27503559, 27653446, 27913353, 28303262,
                28793174, 29303091, 29853016, 30482944, 31092880, 31762813,
                32382748, 33042687, 33842619, 34482566, 35162512, 35832462,
                36542410, 37302356, 38092303, 38892237, 39852214, 40852202,
                41772230, 42342303, 42852380, 43362467, 43832555, 44282646,
                44622742, 44862841, 45102952, 45283055, 45383159, 45383266,
                45373375, 45283484, 45153589, 45023677, 44803787, 44383873,
                43813946, 43324028, 42824109, 42244176, 41954204
            }
        })
    }
})

map.nodes[55135193] = Treasure({
    quest = 83273,
    requires = ns.requirement.Item(225335),
    location = L['smugglers_treasure_location'],
    note = L['smugglers_treasure_note'],
    rewards = {
        Achievement({id = 40848, criteria = 69693}),
        Reputation({id = 2570, gain = 150, quest = 83273}),
        Item({item = 226021})
    },
    pois = {POI({55425164, label = '{npc:226025}', color = 'Blue'})}
})

map.nodes[76765382] = Treasure({
    quest = 79275,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 40848, criteria = 69702}),
        Reputation({id = 2570, gain = 150, quest = 79275})
    },
    pois = {Entrance({76105390})}
})

map.nodes[63990612] = Treasure({
    quest = 80687,
    label = L['coral_fused_clam'],
    requires = ns.requirement.Item(218354),
    note = L['coral_fused_clam_note'],
    pois = {
        POI({61890609})
    }
})



map.nodes[52436278] = ns.node.PetBattle({
    id = 223442,
    rewards = {
        Achievement({id = 40153, criteria = 67137, oneline = true}),
        ns.reward.Spacer(),
        Achievement({id = 40154, criteria = 67141, oneline = true}),
        Achievement({id = 40155, criteria = 67145, oneline = true}),
        Achievement({id = 40156, criteria = 67149, oneline = true}),
        Achievement({id = 40157, criteria = 67153, oneline = true}),
        Achievement({id = 40158, criteria = 67157, oneline = true}),
        Achievement({id = 40161, criteria = 67161, oneline = true}),
        Achievement({id = 40162, criteria = 67164, oneline = true}),
        Achievement({id = 40163, criteria = 67168, oneline = true}),
        Achievement({id = 40164, criteria = 67172, oneline = true}),
        Achievement({id = 40165, criteria = 67176, oneline = true})
    }
})

map.nodes[61066899] = ns.node.PetBattle({
    id = 223409,
    rewards = {
        Achievement({id = 40153, criteria = 67133, oneline = true})
    }
})


map.nodes[42645510] = PT.Alchemy({quest = 83844, id = 226269})
map.nodes[41665584] = PT.Alchemy({quest = 83845, id = 226270})
map.nodes[47586106] = PT.Blacksmithing({quest = 83852, id = 226280})
map.nodes[44065559] = PT.Blacksmithing({quest = 83853, id = 226281})
map.nodes[40067055] = PT.Enchanting({quest = 83862, id = 226288})
map.nodes[48586450] = PT.Enchanting({quest = 83863, id = 226289})
map.nodes[46316135] = PT.Engineering({quest = 83870, id = 226296})
map.nodes[41634893] = PT.Engineering({quest = 83871, id = 226297})
map.nodes[47786330] = PT.Herbalism({quest = 83878, id = 226304})
map.nodes[35975501] = PT.Herbalism({quest = 83879, id = 226305})
map.nodes[43255894] = PT.Inscription({quest = 83886, id = 226312})
map.nodes[42834907] = PT.Inscription({quest = 83887, id = 226313})
map.nodes[47396068] = PT.Jewelcrafting({quest = 83894, id = 226320})
map.nodes[44695097] = PT.Jewelcrafting({quest = 83895, id = 226321})
map.nodes[47516513] = PT.Leatherworking({quest = 83902, id = 226328})
map.nodes[41505783] = PT.Leatherworking({quest = 83903, id = 226329})
map.nodes[46076439] = PT.Mining({quest = 83910, id = 226336})
map.nodes[43095684] = PT.Mining({quest = 83911, id = 226337})
map.nodes[49366215] = PT.Skinning({quest = 83918, id = 226344})
map.nodes[42295393] = PT.Skinning({quest = 83919, id = 226345})
map.nodes[49326231] = PT.Tailoring({quest = 83926, id = 226352})
map.nodes[40096813] = PT.Tailoring({quest = 83927, id = 226353})


map.nodes[62855170] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69255})}
})

map.nodes[57363255] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69256})}
})

map.nodes[63686555] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69257})}
})

map.nodes[69954421] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69258})}
})

map.nodes[62750719] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69259})}
})

map.nodes[43345277] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69260})}
})

map.nodes[35443384] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69261})}
})

map.nodes[30715148] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69262})}
})

map.nodes[45741243] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69263})}
})

map.nodes[57616460] = SkyridingGlyph({
    rewards = {Achievement({id = 40704, criteria = 69264})}
})


local BibloBook = Class('BibloBook', Collectible,
    {icon = 5341597, group = ns.groups.BIBLO_ARCHIVIST})

map.nodes[48153959] = BibloBook({
    location = L['biblo_book_01_location'],
    rewards = {Achievement({id = 40622, criteria = 68954})}
})

map.nodes[43884991] = BibloBook({
    location = L['biblo_book_02_location'],
    rewards = {Achievement({id = 40622, criteria = 68955})}
})

map.nodes[69344394] = BibloBook({
    location = L['biblo_book_03_location'],
    rewards = {Achievement({id = 40622, criteria = 68957})}
})

map.nodes[68684159] = BibloBook({
    location = L['biblo_book_04_location'],
    rewards = {Achievement({id = 40622, criteria = 68958})}
})

map.nodes[57825183] = BibloBook({
    location = L['biblo_book_05_location'],
    rewards = {Achievement({id = 40622, criteria = 68960})}
})

map.nodes[48756471] = BibloBook({
    location = L['biblo_book_06_location'],
    rewards = {Achievement({id = 40622, criteria = 68961})}
})

map.nodes[64182812] = BibloBook({
    location = L['biblo_book_07_location'],
    rewards = {Achievement({id = 40622, criteria = 68963})}
})

map.nodes[59802203] = BibloBook({
    location = L['biblo_book_08_location'],
    rewards = {Achievement({id = 40622, criteria = 68965})}
})

map.nodes[70225684] = BibloBook({
    location = L['biblo_book_09_location'],
    rewards = {Achievement({id = 40622, criteria = 68967})}
})

map.nodes[56586518] = BibloBook({
    location = L['biblo_book_10_location'],
    rewards = {Achievement({id = 40622, criteria = 68968})}
})

map.nodes[52635999] = BibloBook({
    location = L['biblo_book_11_location'],
    rewards = {Achievement({id = 40622, criteria = 69729})}
})


local Momento = Class('Momento', Collectible, {
    icon = 4635200,
    group = ns.groups.LOST_AND_FOUND,
    note = L['lost_and_found_note'],
    pois = {POI({60486018, label = '{npc:220718}', color = 'Red'})}
})

map.nodes[65463222] = Momento({
    location = L['broken_bracelet_location'],
    requires = ns.requirement.Quest(80678),
    rewards = {Achievement({id = 40618, criteria = 68932})}
})

map.nodes[43285542] = Momento({
    location = L['stuffed_lynx_toy_location'],
    requires = ns.requirement.Quest(80678),
    rewards = {Achievement({id = 40618, criteria = 68933})}
})

map.nodes[43465171] = Momento({
    location = L['tarnished_compass_location'],
    requires = ns.requirement.Quest(80678),
    rewards = {Achievement({id = 40618, criteria = 68934})}
})

map.nodes[43204979] = Momento({
    location = L['sturdy_locket_location'],
    requires = ns.requirement.Quest(82813),
    rewards = {Achievement({id = 40618, criteria = 68935})}
})

map.nodes[69264384] = Momento({
    location = L['wooden_figure_location'],
    requires = ns.requirement.Quest(82813),
    rewards = {Achievement({id = 40618, criteria = 68937})}
})

map.nodes[48423888] = Momento({
    location = L['calcified_journal_location'],
    requires = ns.requirement.Quest(82813),
    rewards = {Achievement({id = 40618, criteria = 68940})}
})

map.nodes[41643474] = Momento({
    location = L['ivory_tinderbox_location'],
    requires = ns.requirement.Quest(82810),
    rewards = {Achievement({id = 40618, criteria = 68942})}
})

map.nodes[42355502] = Momento({
    location = L['dented_spear_location'],
    requires = ns.requirement.Quest(82810),
    rewards = {Achievement({id = 40618, criteria = 68943})}
})

map.nodes[43974970] = Momento({
    location = L['filigreed_cleric_location'],
    requires = ns.requirement.Quest(82810),
    rewards = {Achievement({id = 40618, criteria = 68945})}
})


local MissingLynx = Class('MissingLynx', Collectible, {
    icon = 5689905,
    group = ns.groups.MISSING_LYNX,
    note = L['missing_lynx_note']
})

map.nodes[60426022] = MissingLynx({
    location = L['magpie_location'],
    rewards = {Achievement({id = 40625, criteria = 68975})}
})

map.nodes[42695384] = MissingLynx({
    location = L['in_building'],
    rewards = {Achievement({id = 40625, criteria = 68998})}
})

map.nodes[42735388] = MissingLynx({
    location = L['in_building'],
    rewards = {Achievement({id = 40625, criteria = 68999})}
})

map.nodes[42305381] = MissingLynx({
    location = L['in_building'],
    rewards = {Achievement({id = 40625, criteria = 69000})}
})

map.nodes[69274362] = MissingLynx({
    location = L['in_building'],
    rewards = {Achievement({id = 40625, criteria = 69001})}
})

map.nodes[69274372] = MissingLynx({
    location = L['in_building'],
    rewards = {Achievement({id = 40625, criteria = 69002})}
})

map.nodes[63182936] = MissingLynx({
    requires = ns.requirement.Item(206350, 3),
    location = L['nightclaw_location'],
    rewards = {Achievement({id = 40625, criteria = 69003})}
})

map.nodes[63792962] = MissingLynx({
    label = '{npc:215606}',
    location = L['purrlock_location'],
    rewards = {Achievement({id = 40625, criteria = 9})}
})

map.nodes[63262811] = MissingLynx({
    location = L['shadowpouncer_location'],
    rewards = {Achievement({id = 40625, criteria = 69005})}
})

map.nodes[61193054] = MissingLynx({
    location = L['miral_murder_mittens_location'],
    rewards = {Achievement({id = 40625, criteria = 69006})}
})

map.nodes[64271887] = MissingLynx({
    location = L['fuzzy_location'],
    rewards = {Achievement({id = 40625, criteria = 69007})}
})

map.nodes[64441857] = MissingLynx({
    location = L['furball_location'],
    rewards = {Achievement({id = 40625, criteria = 69008})}
})

map.nodes[61922081] = MissingLynx({
    location = L['dander_location'],
    rewards = {Achievement({id = 40625, criteria = 69009})}
})

map.nodes[42145371] = MissingLynx({
    location = L['gobbo_location'],
    rewards = {Achievement({id = 40625, criteria = 69010})}
})


map.nodes[62214557] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69383}),
        Reputation({id = 2570, gain = 250})
    }
})

map.nodes[71433667] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69382}),
        Reputation({id = 2570, gain = 250})
    }
})

map.nodes[78244041] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69381}),
        Reputation({id = 2570, gain = 250})
    }
})

map.nodes[25085371] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69380}),
        Reputation({id = 2570, gain = 250})
    }
})

map.nodes[25723845] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69379}),
        Reputation({id = 2570, gain = 250})
    }
})


local MereldarMenace = Class('mereldar_menace', Collectible, {
    icon = 135232,
    group = ns.groups.MERELDAR_MENACE,
    note = L['mereldar_menace_note']
})

map.nodes[41845564] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67121})},
    pois = {
        POI({41895552})
    }
})

map.nodes[42545551] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67122})},
    pois = {
        POI({41895552})
    }
})

map.nodes[42455439] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67123})},
    pois = {
        POI({41895552})
    }
})

map.nodes[42355491] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67124})},
    pois = {
        POI({41895552})
    }
})

map.nodes[42295439] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67125})},
    pois = {
        POI({41895552})
    }
})

map.nodes[42975268] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67126})},
    location = L['light_and_flame_location'],
    pois = {
        POI({42265254})
    }
})

map.nodes[43025235] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67127})},
    location = L['lamplighter_doorway_location'],
    pois = {
        POI({42265254})
    }
})

map.nodes[41325296] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67128})},
    location = L['barracks_doorway_location'],
    pois = {
        POI({42265254})
    }
})

map.nodes[43505078] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67129})},
    pois = {
        POI({44245123})
    }
})

map.nodes[44685177] = MereldarMenace({
    rewards = {Achievement({id = 40151, criteria = 67130})},
    pois = {
        POI({44245123})
    }
})


local DisturbedEarth_coords = {
    25155531, 30336036, 35304999, 37645636, 37825901, 38295761, 39785362,
    41486045, 45365843, 46775590, 47646194, 48943269, 49043768, 49631997,
    50023537, 50803190, 51083410, 52345653, 58085003, 60755455, 61894422,
    63135518, 63614485, 65112334, 65652720, 66212719, 66252500, 66344187,
    44147539, 44537632, 44947610
}

for _, coord in ipairs(DisturbedEarth_coords) do
    map.nodes[coord] = DisturbedEarth()
end


local BeaconOfHope = Class('beacon_of_hope', Collectible, {
    icon = 135922,
    group = ns.groups.BEACON_OF_HOPE,
    requires = ns.requirement.Item(206350, 3),
    note = L['beacon_of_hope_note']
})

map.nodes[65392809] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67679},
                {id = 67680},
                {id = 67681}
            }
        })
    }
})

map.nodes[63322942] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67684},
                {id = 67685}
            }
        })
    }
})

map.nodes[64553057] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67682},
                {id = 67683}
            }
        })
    }
})

map.nodes[63643363] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67673},
                {id = 67674}
            }
        })
    }
})

map.nodes[64423093] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67676},
                {id = 67675},
                {id = 67677}
            }
        })
    }
})

map.nodes[65822443] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67672},
                {id = 67671}
            }
        })
    }
})

map.nodes[64371873] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67669},
                {id = 67670}
            }
        })
    }
})

map.nodes[61501747] = BeaconOfHope({
    rewards = {
        Achievement({
            id = 40308,
            criteria = {
                {id = 67668}
            }
        })
    }
})


map.nodes[43205177] = Collectible({
    icon = 463526,
    quest = 79081,
    label = '{achievement:20594}',
    note = L['flamegards_hope_note'],
    group = ns.groups.FLAMEGARDS_HOPE,
    rewards = {Achievement({id = 20594, criteria = {id = 1, qty = true}})}
})


map.nodes[40457130] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68182})}
})

map.nodes[41143365] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68186})}
})

map.nodes[41575260] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68185})}
})

map.nodes[48394071] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68187})}
})

map.nodes[52866134] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68181})}
})

map.nodes[61343100] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68188})}
})

map.nodes[67484452] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68180})}
})

map.nodes[71365648] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68189})}
})


local HoldTheWall = Class('HoldTheWall', ns.node.SuspiciousDocument, {
    rewards = {Achievement({id = 41999, criteria = {5, 7}})}
})

map.nodes[40005840] = HoldTheWall()
map.nodes[40306090] = HoldTheWall()
map.nodes[40505960] = HoldTheWall()
map.nodes[41006210] = HoldTheWall()
map.nodes[41505930] = HoldTheWall()
map.nodes[41506170] = HoldTheWall()

local SouthernSwarm = Class('SouthernSwarm', ns.node.SuspiciousDocument, {
    rewards = {Achievement({id = 41999, criteria = {3, 11}})}
})

map.nodes[49806510] = SouthernSwarm()
map.nodes[49807040] = SouthernSwarm()
map.nodes[50606620] = SouthernSwarm()
map.nodes[51406850] = SouthernSwarm()
map.nodes[51507000] = SouthernSwarm()

local EasternAssault = Class('EasternAssault', ns.node.SuspiciousDocument, {
    rewards = {Achievement({id = 41999, criteria = {6, 9}})}
})

map.nodes[71804280] = EasternAssault()
map.nodes[72404750] = EasternAssault()
map.nodes[72704170] = EasternAssault()
map.nodes[74804300] = EasternAssault()


map.nodes[65762440] = Collectible({
    label = L['hallowfall_sparkfly_label'],
    icon = 5771176,
    note = L['hallowfall_sparkfly_note'],
    rewards = {
        Pet({item = 220771, id = 4467})
    },
    pois = {
        POI({
            65802510, 66702410, 66732700, 67162701, 67202631, 67572416,
            66862343, 66812530
        })
    }
})


map.nodes[64593069] = Collectible({
    label = '{item:221546}',
    icon = 2027888,
    note = L['nightfarm_growthling_note'],
    rewards = {
        Pet({item = 221546, id = 4534})
    },
    pois = {POI({63403105, 63002941, 65163340, 64103150})}
})


map.nodes[64451882] = Collectible({
    label = '{item:220782}',
    icon = 5648285,
    note = L['thunder_lynx_note'],
    rewards = {
        Pet({item = 220782, id = 4462})
    },
    pois = {
        POI({label = '{npc:222373}', points = {66311569}, color = 'Blue'}),
        Entrance({points = {65951863}, color = 'Blue'}),
        Path({
            points = {
                65951863, 66111857, 66231823, 66311781, 66281722, 66311569
            },
            color = 'Blue'
        }),
        POI({label = '{npc:222372}', points = {63901970}, color = 'Green'}),
        POI({label = '{npc:222375}', points = {61982078}, color = 'Orange'}),
        POI({label = '{npc:222374}', points = {66702100}, color = 'Red'})
    }
})


map.nodes[46902323] = ns.node.WorldsoulMemory({areaPoiID = 7833})
map.nodes[60586768] = ns.node.WorldsoulMemory({areaPoiID = 7834})
