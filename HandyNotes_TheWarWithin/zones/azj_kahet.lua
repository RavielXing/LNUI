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
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local Circle = ns.poi.Circle
local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 2255, settings = true})
local akl = Map({id = 2256, settings = true})
local cot = Map({id = 2213, settings = true})
local cotl = Map({id = 2216, settings = true})


map.nodes[46383875] = Rare({
    id = 216031,
    quest = 81695,
    rewards = {
        Achievement({id = 40840, criteria = 69651}),
        Reputation({id = 2601, gain = 50, quest = 81695}),
        Reputation({id = 2605, gain = 50, quest = 81695}),
        Reputation({id = 2607, gain = 50, quest = 81695}),
        Transmog({item = 223390, type = L['cloth']}),
        Transmog({item = 223392, type = L['leather']}),
        Transmog({item = 223391, type = L['mail']}),
        Transmog({item = 223389, type = L['plate']})
    }
})

map.nodes[37924284] = Rare({
    id = 214151,
    quest = 78905,
    rewards = {
        Achievement({id = 40840, criteria = 69654}),
        Reputation({id = 2601, gain = 50, quest = 78905}),
        Reputation({id = 2605, gain = 50, quest = 78905}),
        Reputation({id = 2607, gain = 50, quest = 78905})
    }
})

map.nodes[70722147] = Rare({
    id = 216042,
    quest = 81704,
    note = L['in_waterfall_cave'],
    rewards = {
        Achievement({id = 40840, criteria = 69661}),
        Reputation({id = 2601, gain = 50, quest = 84073}),
        Reputation({id = 2605, gain = 50, quest = 84073}),
        Reputation({id = 2607, gain = 50, quest = 84073}),
        Transmog({item = 221212, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221237, type = L['offhand']})
    },
    pois = {Entrance({70102201})}
})

cot.nodes[30755599] = Rare({
    id = 216038,
    quest = 81634,
    rewards = {
        Achievement({id = 40840, criteria = 69657}),
        Reputation({id = 2601, gain = 50, quest = 84069}),
        Reputation({id = 2605, gain = 50, quest = 84069}),
        Reputation({id = 2607, gain = 50, quest = 84069}),
        Transmog({item = 221214, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221240, type = L['1h_sword']}),
        Transmog({item = 221252, type = L['2h_sword']})
    },
    parent = map.id
})

map.nodes[64560668] = RareElite({
    id = 222624,
    quest = 82077,
    rewards = {
        Achievement({id = 40840, criteria = 69669}),
        Reputation({id = 2601, gain = 50, quest = 84081}),
        Reputation({id = 2605, gain = 50, quest = 84081}),
        Reputation({id = 2607, gain = 50, quest = 84081}),
        Transmog({item = 223923, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223917, type = L['cloak']}),
        Transmog({item = 223916, type = L['polearm']}),
        Transmog({item = 223915, type = L['dagger']})
    },
    pois = {Path({64500582, 64650782})}
})

map.nodes[58036210] = Rare({
    id = 216045,
    quest = 81707,
    rewards = {
        Achievement({id = 40840, criteria = 69664}),
        Reputation({id = 2601, gain = 50, quest = 84076}),
        Reputation({id = 2605, gain = 50, quest = 84076}),
        Reputation({id = 2607, gain = 50, quest = 84076}),
        Transmog({item = 221243, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221255, type = L['dagger']}),
        Transmog({item = 221248, type = L['1h_axe']})
    }
})

map.nodes[61232730] = Rare({
    id = 216041,
    quest = 81699,
    note = L['in_building'],
    rewards = {
        Achievement({id = 40840, criteria = 69655}),
        Reputation({id = 2601, gain = 50, quest = 81699}),
        Reputation({id = 2605, gain = 50, quest = 81699}),
        Reputation({id = 2607, gain = 50, quest = 81699}),
        Transmog({item = 223369, slot = L['cloak']})
    }
})

akl.nodes[65198283] = RareElite({
    id = 216050,
    quest = 82036,
    rewards = {
        Achievement({id = 40840, criteria = 69667}),
        Reputation({id = 2601, gain = 50, quest = 84079}),
        Reputation({id = 2605, gain = 50, quest = 84079}),
        Reputation({id = 2607, gain = 50, quest = 84079}),
        Transmog({item = 223941, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223917, type = L['cloak']}),
        Transmog({item = 223916, type = L['polearm']}),
        Transmog({item = 223915, type = L['dagger']})
    },
    pois = {
        Path({
            65738036, 65288117, 65248203, 65198283, 64948363, 64678446,
            64508528, 64588614, 64838694, 64138720, 63688645, 63008597
        })
    },
    parent = map.id
})

akl.nodes[67438318] = RareElite({
    id = 216048,
    quest = 82034,
    rewards = {
        Achievement({id = 40840, criteria = 69665}),
        Reputation({id = 2601, gain = 50, quest = 84077}),
        Reputation({id = 2605, gain = 50, quest = 84077}),
        Reputation({id = 2607, gain = 50, quest = 84077}),
        Transmog({item = 223950, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223917, type = L['cloak']}),
        Transmog({item = 223916, type = L['polearm']}),
        Transmog({item = 223915, type = L['dagger']})
    },
    parent = map.id
})

map.nodes[62400703] = RareElite({
    id = 216052,
    quest = 82078,
    rewards = {
        Achievement({id = 40840, criteria = 69670}),
        Reputation({id = 2601, gain = 50, quest = 84082}),
        Reputation({id = 2605, gain = 50, quest = 84082}),
        Reputation({id = 2607, gain = 50, quest = 84082}),
        Transmog({item = 223939, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 223917, type = L['cloak']}),
        Transmog({item = 223916, type = L['polearm']}),
        Transmog({item = 223915, type = L['dagger']})
    },
    pois = {Path({62870495, 62610615, 62400703, 62070804, 61830851, 61160787})}

})

map.nodes[63152530] = Rare({
    id = 221327,
    quest = 81702,
    rewards = {
        Achievement({id = 40840, criteria = 69659}),
        Reputation({id = 2601, gain = 50, quest = 84071}),
        Reputation({id = 2605, gain = 50, quest = 84071}),
        Reputation({id = 2607, gain = 50, quest = 84071}),
        Transmog({item = 221206, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221252, type = L['2h_sword']}),
        Transmog({item = 221240, type = L['1h_sword']})
    },
    pois = {
        Path({
            65121909, 65182000, 64882081, 64542159, 64232241, 63912321,
            63612409, 63272490, 63072569, 62912657, 62762748, 62602830,
            62422913, 61742948
        })
    }
})

map.nodes[66496197] = Rare({
    id = 216044,
    quest = 81706,
    rewards = {
        Achievement({id = 40840, criteria = 69663}),
        Reputation({id = 2601, gain = 50, quest = 84075}),
        Reputation({id = 2605, gain = 50, quest = 84075}),
        Reputation({id = 2607, gain = 50, quest = 84075}),
        Transmog({item = 221217, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221252, type = L['2h_sword']}),
        Transmog({item = 221240, type = L['1h_sword']})
    },
    pois = {
        Path({
            64406543, 63386508, 62406514, 61816617, 61426703, 61616794,
            62516818, 63616779, 64116704, 64416621, 64776538, 65136438,
            65396351, 65736274, 66496197, 67346189, 67916253, 68346333,
            68776442, 69086546, 69276638, 69266727, 68826792, 68206849,
            67466921, 66436903, 66206818, 65886738, 65396650, 64906581, 64406543
        })
    }
})

map.nodes[69986923] = Rare({
    id = 216043,
    quest = 81705,
    rewards = {
        Achievement({id = 40840, criteria = 69662}),
        Reputation({id = 2601, gain = 50, quest = 84074}),
        Reputation({id = 2605, gain = 50, quest = 84074}),
        Reputation({id = 2607, gain = 50, quest = 84074}),
        Transmog({item = 221227, type = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221253, type = L['fist']}),
        Transmog({item = 221250, type = L['1h_sword']})
    }
})

map.nodes[43863678] = Rare({
    id = 216032,
    quest = 81694,
    rewards = {
        Achievement({id = 40840, criteria = 69653}),
        Reputation({id = 2601, gain = 50, quest = 81694}),
        Reputation({id = 2605, gain = 50, quest = 81694}),
        Reputation({id = 2607, gain = 50, quest = 81694}),
        Transmog({item = 223378, type = L['plate']}),
        Transmog({item = 223407, type = L['mail']}),
        Transmog({item = 223408, type = L['leather']}),
        Transmog({item = 223406, type = L['cloth']})
    },
    pois = {
        Path({
            44043048, 43773132, 43533211, 43443299, 43293385, 43273476,
            43553553, 43823633, 43933722, 43933813, 43783898, 43573987,
            43424074, 43434158, 43764243
        })
    }
})

akl.nodes[61918962] = RareElite({
    id = 216049,
    quest = 82035,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 40840, criteria = 69666}),
        Reputation({id = 2601, gain = 50, quest = 84078}),
        Reputation({id = 2605, gain = 50, quest = 84078}),
        Reputation({id = 2607, gain = 50, quest = 84078}),
        Transmog({item = 223931, type = L['cloth']})
    },
    parent = map.id,
    pois = {Entrance({63418984})}
})

map.nodes[76585780] = Rare({
    id = 216034,
    quest = 81703,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 40840, criteria = 69660}),
        Reputation({id = 2601, gain = 50, quest = 84072}),
        Reputation({id = 2605, gain = 50, quest = 84072}),
        Reputation({id = 2607, gain = 50, quest = 84072}),
        Transmog({item = 221231, type = L['leather']})
    },
    pois = {Entrance({77485899})}
})

map.nodes[64590352] = RareElite({
    id = 216051,
    quest = 82037,
    rewards = {
        Achievement({id = 40840, criteria = 69668}),
        Reputation({id = 2601, gain = 50, quest = 84080}),
        Reputation({id = 2605, gain = 50, quest = 84080}),
        Reputation({id = 2607, gain = 50, quest = 84080}),
        Transmog({item = 223930, type = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221240, type = L['1h_sword']}),
        Transmog({item = 221252, type = L['2h_sword']})
    }
})

map.nodes[34694110] = Rare({
    id = 216037,
    quest = 81700,
    rewards = {
        Achievement({id = 40840, criteria = 69656}),
        Reputation({id = 2601, gain = 50, quest = 81700}),
        Reputation({id = 2605, gain = 50, quest = 81700}),
        Reputation({id = 2607, gain = 50, quest = 81700}),
        Transmog({item = 223386, type = L['cloth']}),
        Transmog({item = 223388, type = L['leather']}),
        Transmog({item = 223387, type = L['mail']}),
        Transmog({item = 223405, type = L['plate']})
    },
    pois = {
        Path({
            34493843, 34113856, 33653930, 33573969, 33644062, 33894099,
            34694110, 34994082, 35333998, 35433959, 35253877, 34923855, 34493843
        })
    }
})

cotl.nodes[67525826] = Rare({
    id = 216039,
    quest = 81701,
    parent = {map.id, cot.id},
    rewards = {
        Achievement({id = 40840, criteria = 69658}),
        Reputation({id = 2601, gain = 50, quest = 84070}),
        Reputation({id = 2605, gain = 50, quest = 84070}),
        Reputation({id = 2607, gain = 50, quest = 84070}),
        Transmog({item = 221221, type = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221506, type = L['cloak']}),
        Transmog({item = 221239, type = L['gun']})
    }
})


map.nodes[63479504] = Rare({
    id = 216047,
    location = L['in_cave'],
    quest = 82290,
    rewards = {
        Reputation({id = 2601, gain = 50, quest = 85167}),
        Reputation({id = 2605, gain = 50, quest = 85167}),
        Reputation({id = 2607, gain = 50, quest = 85167}),
        Transmog({item = 225998, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221247, type = L['crossbow']}),
        Transmog({item = 221246, type = L['staff']}),
        Transmog({item = 221251, type = L['2h_axe']})
    },
    pois = {Entrance({65309350})}
})

local BloodVial = Class('BloodVial', ns.reward.Item, {item = 225952})

function BloodVial:GetStatus()
    local collected = select(11, C_MountJournal.GetMountInfoByID(2222))
    return collected and ns.status.Green(L['known']) or
               ns.status.Red(L['missing'])
end

map.nodes[62816618] = RareElite({
    id = 216046,
    quest = 82289,
    note = L['tkaktath_note'],
    rewards = {
        Reputation({id = 2601, gain = 50, quest = 85166}),
        Reputation({id = 2605, gain = 50, quest = 85166}),
        Reputation({id = 2607, gain = 50, quest = 85166}), BloodVial(),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 221240, type = L['1h_sword']}),
        Transmog({item = 221252, type = L['2h_sword']})
    }
})


akl.nodes[62728795] = Treasure({
    quest = 82520,
    parent = map.id,
    requires = ns.requirement.Item(223870),
    note = L['memory_cache_note'],
    rewards = {
        Achievement({id = 40828, criteria = 69615}),
        Reputation({id = 2601, gain = 50, quest = 82520}),
        Reputation({id = 2605, gain = 50, quest = 82520}),
        Reputation({id = 2607, gain = 50, quest = 82520}),
        Pet({item = 225544, id = 4599})
    },
    pois = {
        POI({points = {61498384, 62338363, 63478590, 65238877}, color = 'Red'})
    }
})

map.nodes[67459072] = Treasure({
    quest = 82718,
    rewards = {
        Achievement({id = 40828, criteria = 69646}),
        Reputation({id = 2601, gain = 50, quest = 82718}),
        Reputation({id = 2605, gain = 50, quest = 82718}),
        Reputation({id = 2607, gain = 50, quest = 82718})
    }
})

map.nodes[38783722] = Treasure({
    quest = 82722,
    rewards = {
        Achievement({id = 40828, criteria = 69650}),
        Reputation({id = 2601, gain = 50, quest = 82722}),
        Reputation({id = 2605, gain = 50, quest = 82722}),
        Reputation({id = 2607, gain = 50, quest = 82722})
    }
})

cot.nodes[31642077] = Treasure({
    quest = 82720,
    parent = map.id,
    rewards = {
        Achievement({id = 40828, criteria = 69648}),
        Reputation({id = 2601, gain = 50, quest = 82720}),
        Reputation({id = 2605, gain = 50, quest = 82720}),
        Reputation({id = 2607, gain = 50, quest = 82720})
    }
})

map.nodes[49554370] = Treasure({
    quest = 82529,
    rewards = {
        Achievement({id = 40828, criteria = 69645}),
        Reputation({id = 2601, gain = 50, quest = 82529}),
        Reputation({id = 2605, gain = 50, quest = 82529}),
        Reputation({id = 2607, gain = 50, quest = 82529}),
        Pet({item = 221760, id = 4513})
    }
})

map.nodes[54525081] = Treasure({
    quest = 82721,
    note = L['niffen_stash_note'],
    rewards = {
        Achievement({id = 40828, criteria = 69649}),
        Reputation({id = 2601, gain = 50, quest = 82721}),
        Reputation({id = 2605, gain = 50, quest = 82721}),
        Reputation({id = 2607, gain = 50, quest = 82721})
    }
})

map.nodes[67482754] = Treasure({
    quest = 82719,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 40828, criteria = 69647}),
        Reputation({id = 2601, gain = 50, quest = 82719}),
        Reputation({id = 2605, gain = 50, quest = 82719}),
        Reputation({id = 2607, gain = 50, quest = 82719})
    },
    pois = {Entrance({65422765, 64712965})}
})

cot.nodes[67397441] = Treasure({
    quest = 82727,
    parent = map.id,
    note = L['trapped_trove_note'],
    rewards = {
        Achievement({id = 40828, criteria = 69644}),
        Reputation({id = 2601, gain = 50, quest = 82727}),
        Reputation({id = 2605, gain = 50, quest = 82727}),
        Reputation({id = 2607, gain = 50, quest = 82727}),
        Pet({item = 222966, id = 4473})
    }
})

map.nodes[78613320] = Treasure({
    quest = 82527,
    note = L['weaving_supplies_note'],
    rewards = {
        Achievement({id = 40828, criteria = 69643}),
        Reputation({id = 2601, gain = 50, quest = 82527}),
        Reputation({id = 2605, gain = 50, quest = 82527}),
        Reputation({id = 2607, gain = 50, quest = 82527}),
        Toy({item = 225347})
    },
    pois = {
        POI({74794285, color = 'Purple', label = '{item:223901}'}),
        POI({72663967, color = 'Red', label = '{item:223902}'}),
        POI({74183770, color = 'Yellow', label = '{item:223903}'})
    }
})

map.nodes[34056102] = Treasure({
    quest = 82525,
    location = L['in_small_cave'],
    note = L['concealed_contraband_note'],
    rewards = {
        Achievement({id = 40828, criteria = 70381}),
        Reputation({id = 2601, gain = 50, quest = 82525}),
        Reputation({id = 2605, gain = 50, quest = 82525}),
        Reputation({id = 2607, gain = 50, quest = 82525})
    },
    pois = {Entrance({33756045})}
})


cotl.nodes[61263699] = ns.node.PetBattle({
    id = 223443,
    parent = {cot.id, map.id},
    rewards = {
        Achievement({id = 40153, criteria = 67138, oneline = true}),
        ns.reward.Spacer(),
        Achievement({id = 40154, criteria = 67142, oneline = true}),
        Achievement({id = 40155, criteria = 67146, oneline = true}),
        Achievement({id = 40156, criteria = 67150, oneline = true}),
        Achievement({id = 40157, criteria = 67154, oneline = true}),
        Achievement({id = 40158, criteria = 67158, oneline = true}),
        Achievement({id = 40161, criteria = 67162, oneline = true}),
        Achievement({id = 40162, criteria = 67165, oneline = true}),
        Achievement({id = 40163, criteria = 67169, oneline = true}),
        Achievement({id = 40164, criteria = 67173, oneline = true}),
        Achievement({id = 40165, criteria = 67177, oneline = true})
    }
})

map.nodes[53093158] = ns.node.PetBattle({
    id = 223406,
    rewards = {
        Achievement({id = 40153, criteria = 67134, oneline = true})
    }
})


cot.nodes[45321322] = PT.Alchemy({quest = 83846, id = 226271, parent = map.id})
map.nodes[42835735] = PT.Alchemy({quest = 83847, id = 226272})
cot.nodes[46522291] = PT.Blacksmithing({
    quest = 83854,
    id = 226282,
    parent = map.id
})
map.nodes[52965126] = PT.Blacksmithing({quest = 83855, id = 226283})
cot.nodes[61712201] = PT.Enchanting({
    quest = 83864,
    id = 226290,
    parent = map.id
})
map.nodes[57354404] = PT.Enchanting({quest = 83865, id = 226291})
map.nodes[56853859] = PT.Engineering({quest = 83872, id = 226298})
cot.nodes[63141118] = PT.Engineering({
    quest = 83873,
    id = 226299,
    parent = map.id
})
cot.nodes[46771612] =
    PT.Herbalism({quest = 83881, id = 226307, parent = map.id})
cot.nodes[54602088] =
    PT.Herbalism({quest = 83880, id = 226306, parent = map.id})
map.nodes[55834390] = PT.Inscription({quest = 83888, id = 226314})
cot.nodes[50233085] = PT.Inscription({
    quest = 83889,
    id = 226315,
    parent = map.id
})
cot.nodes[47831954] = PT.Jewelcrafting({
    quest = 83896,
    id = 226322,
    parent = map.id
})
map.nodes[56165865] = PT.Jewelcrafting({quest = 83897, id = 226323})
cot.nodes[55042695] = PT.Leatherworking({
    quest = 83904,
    id = 226330,
    parent = map.id
})
map.nodes[59995401] = PT.Leatherworking({quest = 83905, id = 226331})
cot.nodes[46812169] = PT.Mining({quest = 83912, id = 226338, parent = map.id})
cotl.nodes[47954059] = PT.Mining({
    quest = 83913,
    id = 226339,
    parent = {map.id, cot.id}
})
cotl.nodes[44484947] = PT.Skinning({
    quest = 83920,
    id = 226346,
    parent = {map.id, cot.id}
})
map.nodes[56545524] = PT.Skinning({quest = 83921, id = 226347})
map.nodes[53285313] = PT.Tailoring({quest = 83928, id = 226354})
cot.nodes[50321682] =
    PT.Tailoring({quest = 83929, id = 226355, parent = map.id})


local Bookworm = Class('bookworm', Collectible, {
    icon = 4549129,
    group = ns.groups.BOOKWORM,
    requires = ns.requirement.Spell(456122),
    note = L['nerubian_potion_note'] .. '\n\n' .. L['bookworm_note'],
    pois = {POI({47166941, label = '{npc:218192}', color = 'Red'})}
})

map.nodes[40103980] = Bookworm({
    location = L['bookworm_1_location'],
    rewards = {Achievement({id = 40629, criteria = 68983})}
})

map.nodes[39794051] = Bookworm({
    location = L['in_small_cave'],
    rewards = {Achievement({id = 40629, criteria = 68989})}
})

map.nodes[39094259] = Bookworm({
    location = L['in_small_cave'],
    rewards = {Achievement({id = 40629, criteria = 68990})}
})


map.nodes[63421396] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69265})}
})

map.nodes[46692126] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69266})}
})

map.nodes[25174058] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69267})}
})

map.nodes[42925715] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69268})}
})

cot.nodes[13103377] = SkyridingGlyph({
    parent = map.id,
    rewards = {Achievement({id = 40705, criteria = 69269})}
})

cot.nodes[78377125] = SkyridingGlyph({
    parent = map.id,
    rewards = {Achievement({id = 40705, criteria = 69270})}
})

map.nodes[66258486] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69271})}
})

map.nodes[73198417] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69272})}
})

map.nodes[57575733] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69273})}
})

map.nodes[70562516] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69274})}
})

map.nodes[65405178] = SkyridingGlyph({
    rewards = {Achievement({id = 40705, criteria = 69275})}
})


local ItsyBitsySpider = Class('ItsyBitsySpider', Collectible, {
    icon = 5793405,
    group = ns.groups.ITSY_BITSY_SPIDER,
    note = L['itsy_bitsy_spider_note']
})

local Rumurh = Class('rumurh', ItsyBitsySpider, {
    rewards = {Achievement({id = 40624, criteria = 68976})},
    fgroup = 'spider_rumurh',
    location = L['multiple_spawns']
})

map.nodes[55022662] = Rumurh()

map.nodes[77404280] = Rumurh()
map.nodes[64207520] = Rumurh()
cot.nodes[73405040] = Rumurh({parent = map.id})
cot.nodes[55002660] = Rumurh({parent = map.id})
cot.nodes[41602240] = Rumurh({parent = map.id})
cot.nodes[54803460] = Rumurh({parent = map.id})
cot.nodes[79605660] = Rumurh({parent = map.id})
cot.nodes[78005360] = Rumurh({parent = map.id})
cot.nodes[70203180] = Rumurh({parent = map.id})
cot.nodes[68605080] = Rumurh({parent = map.id})
cotl.nodes[55804760] = Rumurh({parent = {map.id, cot.id}})
cotl.nodes[45605100] = Rumurh({parent = {map.id, cot.id}})

cot.nodes[50311591] = ItsyBitsySpider({
    rewards = {Achievement({id = 40624, criteria = 68978})},
    pois = {
        Path({
            52151317, 51811238, 50831126, 49521115, 48471114, 47421333,
            47481445, 48221539, 48331588, 47571725, 46741772, 46511686,
            46591499, 47671521, 48741559, 50311591, 51601554, 52151317
        })
    },
    parent = {
        id = map.id,
        pois = {
            Path({
                49526962, 49406934, 49066895, 48606892, 48246891, 47876968,
                47897007, 48157039, 48197057, 47927104, 47637121, 47557091,
                47587025, 47967033, 48337046, 48887058, 49337045, 49526962
            })
        }
    }
})

map.nodes[55644395] = ItsyBitsySpider({
    rewards = {Achievement({id = 40624, criteria = 68973})},
    pois = {
        POI({
            63003300, 48405640, 48405660, 63003300, 45606000, 46205900,
            46605900, 56204820
        })
    }
})

local Thimble = Class('thimble', ItsyBitsySpider, {
    rewards = {Achievement({id = 40624, criteria = 68977})},
    fgroup = 'spider_thimble',
    location = L['multiple_spawns']
})

akl.nodes[65808800] = Thimble({parent = map.id})
cot.nodes[26205120] = Thimble({parent = map.id})
cot.nodes[56003260] = Thimble({parent = map.id})
cot.nodes[69808260] = Thimble({parent = map.id})
cot.nodes[75204860] = Thimble({parent = map.id})
map.nodes[29004280] = Thimble()
map.nodes[43802660] = Thimble()
map.nodes[53405340] = Thimble()
map.nodes[55006880] = Thimble()
map.nodes[60601060] = Thimble()
map.nodes[68705577] = Thimble()
map.nodes[73883917] = Thimble()

map.nodes[57064175] = ItsyBitsySpider({
    rewards = {Achievement({id = 40624, criteria = 68972})}
})

map.nodes[56344316] = ItsyBitsySpider({
    rewards = {Achievement({id = 40624, criteria = 3236})}
})


cot.nodes[77557018] = LoreObject({
    parent = map.id,
    rewards = {
        Achievement({id = 40762, criteria = 69385}),
        Reputation({id = 2601, gain = 85}), Reputation({id = 2605, gain = 85}),
        Reputation({id = 2607, gain = 85})
    }
})

map.nodes[75443325] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69387}),
        Reputation({id = 2601, gain = 85}), Reputation({id = 2605, gain = 85}),
        Reputation({id = 2607, gain = 85})
    }
})

map.nodes[54071889] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69388}),
        Reputation({id = 2601, gain = 85}), Reputation({id = 2605, gain = 85}),
        Reputation({id = 2607, gain = 85})
    }
})

cot.nodes[08533058] = LoreObject({
    parent = map.id,
    rewards = {
        Achievement({id = 40762, criteria = 69386}),
        Reputation({id = 2601, gain = 85}), Reputation({id = 2605, gain = 85}),
        Reputation({id = 2607, gain = 85})
    }
})

map.nodes[71126233] = LoreObject({
    rewards = {
        Achievement({id = 40762, criteria = 69384}),
        Reputation({id = 2601, gain = 85}), Reputation({id = 2605, gain = 85}),
        Reputation({id = 2607, gain = 85})
    }
})


local SmellingHistory = Class('smelling_history', Collectible, {
    icon = 4549130,
    group = ns.groups.SMELLING_HISTORY,
    requires = ns.requirement.Spell(456122),
    note = L['nerubian_potion_note'] .. '\n\n' .. L['smelling_history_note']
})

cot.nodes[45291254] = SmellingHistory({
    id = 218192,
    icon = 134713,
    location = L['in_building'],
    parent = map.id,
    rewards = {Achievement({id = 40542})}
})

cot.nodes[27715460] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_1_location'],
    rewards = {Achievement({id = 40542, criteria = 68818})}
})

map.nodes[62963117] = SmellingHistory({
    location = L['smelling_history_2_location'],
    rewards = {Achievement({id = 40542, criteria = 68971})}
})

map.nodes[66693128] = SmellingHistory({
    location = L['smelling_history_3_location'],
    rewards = {Achievement({id = 40542, criteria = 68980})},
    pois = {Entrance({65422765, 64712965})}
})

map.nodes[48852400] = SmellingHistory({
    location = L['smelling_history_4_location'],
    rewards = {Achievement({id = 40542, criteria = 68981})}
})

map.nodes[43252555] = SmellingHistory({
    location = L['smelling_history_5_location'],
    rewards = {Achievement({id = 40542, criteria = 68982})}
})

cot.nodes[38263555] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_6_location'],
    rewards = {Achievement({id = 40542, criteria = 68984})},
    pois = {Entrance({40743385})}
})

cot.nodes[37103275] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_7_location'],
    rewards = {Achievement({id = 40542, criteria = 68985})},
    pois = {Entrance({40743385})}
})

cot.nodes[38423227] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_8_location'],
    rewards = {Achievement({id = 40542, criteria = 68986})},
    pois = {Entrance({40743385})}
})

cot.nodes[38203910] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_9_location'],
    rewards = {Achievement({id = 40542, criteria = 68987})},
    pois = {Entrance({40173874})}
})

cot.nodes[38543774] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_10_location'],
    rewards = {Achievement({id = 40542, criteria = 68988})},
    pois = {Entrance({40173874})}
})

cot.nodes[23645107] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_11_location'],
    rewards = {Achievement({id = 40542, criteria = 69446})},
    pois = {Entrance({26115141})}
})

cot.nodes[77984103] = SmellingHistory({
    parent = map.id,
    location = L['smelling_history_12_location'],
    rewards = {Achievement({id = 40542, criteria = 69447})}
})



local SkittershawSpin = Class('skittershaw_spin', Collectible, {
    icon = 879828,
    group = ns.groups.SKITTERSHAW_SPIN,
    note = L['skittershaw_spin_note']
})

cot.nodes[65255720] = SkittershawSpin({
    id = 224973,
    rewards = {Achievement({id = 40727, criteria = 0, oneline = true})},
    pois = {
        Path({
            65255720, 64115525, 64755380, 69504950, 71384995, 71444996,
            73505020, 75805200, 76465505, 77805880, 77886180, 75926357,
            76306680, 73306980, 70996716, 68546474, 68506430, 66006000, 65255720
        }), POI({
            points = {65255720, 71384995, 76445491, 75926358, 70996716},
            color = 'Red'
        })
    },
    parent = {
        id = map.id,
        pois = {
            Path({
                54098498, 53698430, 53918379, 55578229, 56238245, 56258245,
                56978254, 57778316, 58008423, 58468553, 58498658, 57818720,
                57948832, 56908937, 56098845, 55248761, 55228745, 54358595,
                54098498
            }), POI({
                points = {54098498, 56238245, 57998418, 57818720, 56098845},
                color = 'Red'
            })
        }
    }
})


local NoHarmFromReading = Class('no_harm_from_reading', Collectible, {
    icon = 463284,
    group = ns.groups.NO_HARM_FROM_READING,
    rewards = {Achievement({id = 40632, criteria = 0, oneline = true})}
})

cotl.nodes[68195603] = NoHarmFromReading({
    label = '{achievement:40632}',
    note = L['no_harm_from_reading_note'],
    pois = {
        Entrance({points = {72035705}, color = 'Yellow'}),
        POI({points = {66735661}, color = 'Red'})
    },
    parent = {
        {
            id = cot.id,
            pois = {
                Entrance({points = {72035705}, color = 'Yellow'})
            }
        }, {
            id = map.id,
            pois = {
                Entrance({points = {56468493}, color = 'Yellow'})
            }
        }
    }
})

map.nodes[24205274] = NoHarmFromReading({
    id = 227421,
    quest = 83744,
    questDeps = 83741
})

map.nodes[58692012] = NoHarmFromReading({
    id = 227421,
    quest = 83745,
    questDeps = 83741
})

map.nodes[78896056] = NoHarmFromReading({
    id = 227421,
    quest = 83746,
    questDeps = 83741
})

map.nodes[56874401] = NoHarmFromReading({
    id = 227421,
    note = L['another_you_4_note'],
    quest = 83747,
    questDeps = 83741,
    pois = {
        Path({
            points = {
                57414429, 57324406, 57164432, 56874401, 56604340, 56514327,
                56344326, 56264336, 56694303
            }
        })
    }
})


akl.nodes[62848495] = Collectible({
    icon = 1386549,
    label = '{achievement:40633}',
    note = L['the_unseeming_note'],
    group = ns.groups.THE_UNSEEMING,
    rewards = {Achievement({id = 40633})},
    parent = map.id
})


cot.nodes[53622079] = Collectible({
    icon = 237431,
    label = '{achievement:40634}',
    note = L['you_cant_hang_with_us_note'],
    group = ns.groups.YOU_CANT_HANG_WITH_US,
    parent = {
        id = map.id,
        pois = {
            Path({Circle({origin = 50047228, radius = 3.5})}),
            Path({Circle({origin = 54397843, radius = 2.5})})
        }
    },
    rewards = {Achievement({id = 40634})},
    pois = {
        Path({Circle({origin = 53622079, radius = 10})}),
        Path({Circle({origin = 66123842, radius = 7.4})})
    }
})


local DisturbedEarth_coords = {
    49572863, 57202906, 60404091, 63143918, 64733653, 76594443, 77983656,
    75473638, 71426732, 77167049, 75317142, 75487737, 70127943, 65388188,
    59846504, 41826537, 40636088, 36845786, 36065877, 38085589, 38375464,
    39835394, 38764920, 39834688
}

for _, coord in ipairs(DisturbedEarth_coords) do
    map.nodes[coord] = DisturbedEarth()
end


cot.nodes[54024434] = FlightMaster({
    parent = map.id,
    rewards = {Achievement({id = 40430, criteria = 68176})}
})

map.nodes[23155114] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68175})}
})

map.nodes[44476750] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68177})}
})

map.nodes[56894700] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68174})}
})

map.nodes[60001869] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68178})}
})

map.nodes[76846444] = FlightMaster({
    rewards = {Achievement({id = 40430, criteria = 68179})}
})


local ArathiPrisoner = Class('ArathiPrisoner', Collectible, {
    label = '{npc:222119}',
    icon = 'peg_yw',
    scale = 1.5,
    note = L['arathi_prisoner_note'],
    group = ns.groups.BACK_TO_THE_WALL,
    rewards = {
        Achievement({
            id = 40620,
            criteria = {
                id = 1,
                qty = true,
                suffix = L['arathi_prisoner_suffix']
            }
        })
    }
})

map.nodes[65901335] = ArathiPrisoner()
map.nodes[64951100] = ArathiPrisoner()
map.nodes[65101058] = ArathiPrisoner()
map.nodes[64241006] = ArathiPrisoner()
map.nodes[65080784] = ArathiPrisoner()
map.nodes[64880760] = ArathiPrisoner()
map.nodes[64720438] = ArathiPrisoner()
map.nodes[64740440] = ArathiPrisoner()
map.nodes[61690791] = ArathiPrisoner()
map.nodes[60280928] = ArathiPrisoner()
map.nodes[60270939] = ArathiPrisoner()
map.nodes[62000428] = ArathiPrisoner()
map.nodes[61210398] = ArathiPrisoner()
map.nodes[48465780] = ArathiPrisoner()
map.nodes[63060098] = ArathiPrisoner()
map.nodes[63800073] = ArathiPrisoner()
map.nodes[63880010] = ArathiPrisoner()


local RakZakaz = Class('RakZakaz', ns.node.SuspiciousDocument, {
    rewards = {Achievement({id = 41999, criteria = {2, 10}})}
})

map.nodes[61903020] = RakZakaz()
map.nodes[62702670] = RakZakaz()
map.nodes[63103070] = RakZakaz()
map.nodes[64102990] = RakZakaz()
map.nodes[66003110] = RakZakaz()
map.nodes[67502770] = RakZakaz()

local SurekisEnd = Class('SurekisEnd', ns.node.SuspiciousDocument, {
    rewards = {Achievement({id = 41999, criteria = {4, 8}})}
})

map.nodes[63700680] = SurekisEnd()
map.nodes[64800650] = SurekisEnd()
map.nodes[65200940] = SurekisEnd()

local ToxinsAndPheromones = Class('ToxinsAndPheromones',
    ns.node.SuspiciousDocument, {
        rewards = {Achievement({id = 41999, criteria = {1, 12}})}
    })

map.nodes[66705090] = ToxinsAndPheromones()
map.nodes[66705370] = ToxinsAndPheromones()
map.nodes[68405460] = ToxinsAndPheromones()
map.nodes[69505450] = ToxinsAndPheromones()


local KejPetVendor = Class('KejPetVendor', ns.node.Vendor, {
    note = L['kej_pet_vendor_note'],
    fgroup = 'kej_pet_vendor'
})

cot.nodes[50472651] = KejPetVendor({
    id = 218198,
    rewards = {
        Pet({item = 221850, id = 4464, note = '{npc:222202}'})
    }
})

cot.nodes[49042650] = KejPetVendor({
    id = 218197,
    rewards = {
        Pet({item = 221850, id = 4464, note = '{npc:222202}'})
    }
})

cot.nodes[49302664] = KejPetVendor({
    id = 218199,
    rewards = {
        Pet({item = 221850, id = 4464, note = '{npc:222202}'})
    }
})

cot.nodes[49752616] = KejPetVendor({
    id = 218200,
    rewards = {
        Pet({item = 221850, id = 4464, note = '{npc:222202}'})
    }
})

cot.nodes[44961666] = KejPetVendor({
    id = 218209,
    rewards = {
        Pet({item = 221850, id = 4464, note = '{npc:222202}'}),
        Pet({item = 222973, id = 4492}),
        Pet({item = 222968, id = 4476})
    }
})

cot.nodes[44201715] = KejPetVendor({
    id = 218207,
    rewards = {
        Pet({item = 222973, id = 4492}),
        Pet({item = 222968, id = 4476})
    }
})

cot.nodes[46282915] = KejPetVendor({
    id = 218224,
    rewards = {
        Pet({item = 222973, id = 4492}),
        Pet({item = 222968, id = 4476})
    }
})


cot.nodes[21074547] = ns.node.WorldsoulMemory({
    areaPoiID = 7839,
    parent = map.id
})

map.nodes[65865232] = ns.node.WorldsoulMemory({areaPoiID = 7840})
