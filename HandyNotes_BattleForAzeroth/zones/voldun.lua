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
local Mount = ns.reward.Mount
local Transmog = ns.reward.Transmog

local Arrow = ns.poi.Arrow
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 864, settings = true})


map.nodes[50328163] = Rare({
    id = 135852,
    quest = 51058,
    rewards = {
        Achievement({id = 12943, criteria = 41606}),
        Transmog({item = 161021, slot = L['cloth']}) 
    }
}) 

map.nodes[54701513] = Rare({
    id = 130439,
    quest = 47532,
    rewards = {
        Achievement({id = 12943, criteria = 41607}),
        Transmog({item = 161106, slot = L['mail']}) 
    }
}) 

map.nodes[49028903] = Rare({
    id = 128553,
    quest = 49252,
    note = L['in_cave'],
    rewards = {Achievement({id = 12943, criteria = 41608})},
    pois = {
        POI({47888819}) 
    }
}) 

map.nodes[31008109] = Rare({
    id = 128497,
    quest = 49251,
    rewards = {
        Achievement({id = 12943, criteria = 41609}),
        Transmog({item = 162622, slot = L['plate']}) 
    }
}) 

map.nodes[48855005] = Rare({
    id = 129476,
    quest = 47562,
    rewards = {
        Achievement({id = 12943, criteria = 41610}),
        Transmog({item = 161037, slot = L['plate']}) 
    }
}) 

map.nodes[56065359] = Rare({
    id = 136393,
    quest = 51079,
    note = L['bloodwing_bonepicker_note'],
    rewards = {
        Achievement({id = 12943, criteria = 41611}),
        Transmog({item = 161019, slot = L['cloth']}) 
    }
}) 

map.nodes[41412410] = Rare({
    id = 136346,
    quest = 51073,
    rewards = {
        Achievement({id = 12943, criteria = 41612}),
        Transmog({item = 160990, slot = L['cloth']}) 
    }
}) 

map.nodes[42519208] = Rare({
    id = 124722,
    quest = 50905,
    rewards = {
        Achievement({id = 12943, criteria = 41613}),
        Transmog({item = 162615, slot = L['leather']}) 
    }
}) 

map.nodes[61983783] = Rare({
    id = 136335,
    quest = 51077,
    rewards = {
        Achievement({id = 12943, criteria = 41614}),
        Transmog({item = 161036, slot = L['plate']}) 
    }
}) 

map.nodes[64014750] = Rare({
    id = 128674,
    quest = 49270,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12943, criteria = 41615}),
        Transmog({item = 161105, slot = L['mail']}) 
    }
}) 

map.nodes[53605373] = Rare({
    id = 130443,
    quest = 47533,
    note = L['in_cave'],
    rewards = {
        Achievement({id = 12943, criteria = 41616}),
        Transmog({item = 161027, slot = L['leather']}) 
    },
    pois = {
        POI({53865150}) 
    }
}) 

map.nodes[37408479] = Rare({
    id = 129283,
    quest = 49392,
    rewards = {
        Achievement({id = 12943, criteria = 41617}),
        Transmog({item = 161107, slot = L['plate']}) 
    }
}) 

map.nodes[60561801] = Rare({
    id = 136341,
    quest = 51074,
    rewards = {
        Achievement({id = 12943, criteria = 41618}),
        Transmog({item = 161026, slot = L['leather']}) 
    }
}) 

map.nodes[35065184] = Rare({
    id = 128686,
    quest = 50528,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12943, criteria = 41619}),
        Transmog({item = 161038, slot = L['plate']}) 
    }
}) 

map.nodes[38284140] = Rare({
    id = 137681,
    quest = 51424,
    note = L['in_cave'],
    rewards = {
        Achievement({id = 12943, criteria = 41620}),
        Transmog({item = 161108, slot = L['plate']}) 
    },
    pois = {
        POI({37324051}) 
    }
}) 

map.nodes[43768623] = Rare({
    id = 128951,
    quest = 50898,
    note = L['nezara_note'],
    rewards = {
        Achievement({id = 12943, criteria = 41621}),
        Transmog({item = 161024, slot = L['cloth']}) 
    }
}) 

map.nodes[48987216] = Rare({
    id = 136340,
    quest = 51126,
    rewards = {
        Achievement({id = 12943, criteria = 41622}),
        Transmog({item = 160956, slot = L['fist']}) 
    }
}) 

map.nodes[44538023] = Rare({
    id = 127776,
    quest = 48960,
    rewards = {
        Achievement({id = 12943, criteria = 41623}),
        Transmog({item = 161039, slot = L['plate']}) 
    }
}) 

map.nodes[32706507] = Rare({
    id = 136336,
    quest = 51076,
    rewards = {
        Achievement({id = 12943, criteria = 41624}),
        Transmog({item = 161030, slot = L['leather']}) 
    }
}) 

map.nodes[24566845] = Rare({
    id = 136338,
    quest = 51075,
    rewards = {
        Achievement({id = 12943, criteria = 41625}),
        Transmog({item = 161099, slot = L['mail']}) 
    }
}) 

map.nodes[46972518] = Rare({
    id = 134571,
    quest = 50637,
    note = L['in_cave'],
    rewards = {
        Achievement({id = 12943, criteria = 41626}),
        Transmog({item = 160968, slot = L['staff']}) 
    },
    pois = {
        POI({46312713}) 
    }
}) 

map.nodes[51293645] = Rare({
    id = 134745,
    quest = 50686,
    rewards = {
        Achievement({id = 12943, criteria = 41627}),
        Transmog({item = 160980, slot = L['warglaive']}) 
    }
}) 

map.nodes[66892446] = Rare({
    id = 136304,
    quest = 51063,
    rewards = {
        Achievement({id = 12943, criteria = 41628}),
        Transmog({item = 161025, slot = L['cloth']}) 
    }
}) 

map.nodes[57317329] = Rare({
    id = 130401,
    quest = 49674,
    note = L['vathikur_note'],
    rewards = {
        Achievement({id = 12943, criteria = 41629}),
        Transmog({item = 161097, slot = L['leather']}) 
    }
}) 

map.nodes[37064605] = Rare({
    id = 129180,
    quest = 49373,
    rewards = {
        Achievement({id = 12943, criteria = 41630}),
        Transmog({item = 161032, slot = L['mail']}) 
    }
}) 

map.nodes[30205256] = Rare({
    id = 134638,
    quest = 50662,
    rewards = {
        Achievement({id = 12943, criteria = 41631}),
        Transmog({item = 161031, slot = L['mail']}) 
    }
}) 

map.nodes[50713086] = Rare({
    id = 134625,
    quest = 50658,
    rewards = {
        Achievement({id = 12943, criteria = 41632}),
        Transmog({item = 161103, slot = L['mail']}) 
    }
}) 

map.nodes[43905405] = Rare({
    id = 129411,
    quest = 48319,
    note = L['in_cave'] .. ' ' .. L['zunashi_note'],
    rewards = {Achievement({id = 12943, criteria = 41633})},
    pois = {POI({43975252})}
}) 




map.nodes[46598801] = Treasure({
    quest = 50237,
    note = L['ashvane_spoils_note'],
    rewards = {Achievement({id = 12849, criteria = 40966})}
}) 

map.nodes[40578574] = Treasure({
    quest = 52994,
    rewards = {Achievement({id = 12849, criteria = 41003})}
}) 

map.nodes[57746464] = Treasure({
    quest = 51136,
    note = L['excavators_greed_note'],
    rewards = {Achievement({id = 12849, criteria = 40971})}
}) 

map.nodes[48186469] = Treasure({
    quest = 51093,
    note = L['grayals_offering_note'],
    rewards = {Achievement({id = 12849, criteria = 40967})},
    pois = {
        POI({49076468}) 
    }
}) 

map.nodes[49787940] = Treasure({
    quest = 51132,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 12849, criteria = 40968})}
}) 

map.nodes[57061121] = Treasure({
    quest = 52992,
    note = L['kimbul_offerings_note'],
    rewards = {Achievement({id = 12849, criteria = 41002})}
}) 

map.nodes[47195846] = Treasure({
    quest = 51133,
    rewards = {Achievement({id = 12849, criteria = 40969})}
}) 

map.nodes[26484535] = Treasure({
    quest = 53004,
    note = L['sandsunken_note'],
    rewards = {Achievement({id = 12849, criteria = 41004})}
}) 

map.nodes[44502613] = Treasure({
    quest = 51135,
    rewards = {Achievement({id = 12849, criteria = 40970})}
}) 

map.nodes[29388742] = Treasure({
    quest = 51137,
    rewards = {Achievement({id = 12849, criteria = 40972})}
}) 


local SECRET_CHEST = ns.node.SecretSupply({
    quest = 55389,
    rewards = {Achievement({id = 13317, criteria = 43935})}
}) 

map.nodes[33704550] = SECRET_CHEST
map.nodes[37035019] = SECRET_CHEST
map.nodes[38605710] = SECRET_CHEST


map.nodes[53238427] = Supply({
    quest = 55412,
    fgroup = 'supply_path_1',
    pois = {Arrow({53109000, 54102800})}
})
map.nodes[53406720] = Supply({quest = 55412, fgroup = 'supply_path_1'})
map.nodes[53804660] = Supply({quest = 55412, fgroup = 'supply_path_1'})

map.nodes[56604460] = Supply({
    quest = 55412,
    fgroup = 'supply_path_2',
    pois = {Arrow({72001884, 45006400})}
})
map.nodes[62903400] = Supply({quest = 55412, fgroup = 'supply_path_2'})
map.nodes[67602620] = Supply({quest = 55412, fgroup = 'supply_path_2'})


map.nodes[30526194] = PetBattle({
    id = 141969,
    rewards = {Achievement({id = 12936, criteria = 44226})}
}) 

map.nodes[26585492] = PetBattle({
    id = 141945,
    note = L['sizzik_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44228}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 15, oneline = true}), 
        Achievement({id = 13271, criteria = 15, oneline = true}), 
        Achievement({id = 13272, criteria = 15, oneline = true}), 
        Achievement({id = 13273, criteria = 15, oneline = true}), 
        Achievement({id = 13274, criteria = 15, oneline = true}), 
        Achievement({id = 13275, criteria = 15, oneline = true}), 
        Achievement({id = 13277, criteria = 15, oneline = true}), 
        Achievement({id = 13278, criteria = 15, oneline = true}), 
        Achievement({id = 13280, criteria = 15, oneline = true}), 
        Achievement({id = 13281, criteria = 15, oneline = true}) 
    }
}) 

map.nodes[45134642] = PetBattle({
    id = 142054,
    note = L['kusa_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44227}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 16, oneline = true}), 
        Achievement({id = 13271, criteria = 16, oneline = true}), 
        Achievement({id = 13272, criteria = 16, oneline = true}), 
        Achievement({id = 13273, criteria = 16, oneline = true}), 
        Achievement({id = 13274, criteria = 16, oneline = true}), 
        Achievement({id = 13275, criteria = 16, oneline = true}), 
        Achievement({id = 13277, criteria = 16, oneline = true}), 
        Achievement({id = 13278, criteria = 16, oneline = true}), 
        Achievement({id = 13280, criteria = 16, oneline = true}), 
        Achievement({id = 13281, criteria = 16, oneline = true}) 
    }
}) 

map.nodes[57134896] = PetBattle({
    id = 141879,
    note = L['keeyo_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44225}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 14, oneline = true}), 
        Achievement({id = 13271, criteria = 14, oneline = true}), 
        Achievement({id = 13272, criteria = 14, oneline = true}), 
        Achievement({id = 13273, criteria = 14, oneline = true}), 
        Achievement({id = 13274, criteria = 14, oneline = true}), 
        Achievement({id = 13275, criteria = 14, oneline = true}), 
        Achievement({id = 13277, criteria = 14, oneline = true}), 
        Achievement({id = 13278, criteria = 14, oneline = true}), 
        Achievement({id = 13280, criteria = 14, oneline = true}), 
        Achievement({id = 13281, criteria = 14, oneline = true}) 
    }
}) 


map.nodes[42206206] = Collectible({
    quest = 53532,
    icon = 1875083,
    group = ns.groups.TALES_OF_DE_LOA,
    note = L['tales_akunda_note'],
    rewards = {Achievement({id = 13036, criteria = 41564})}
}) 

map.nodes[27706205] = Collectible({
    quest = 53539,
    icon = 1875083,
    group = ns.groups.TALES_OF_DE_LOA,
    note = L['tales_kimbul_note'],
    rewards = {Achievement({id = 13036, criteria = 41570})}
}) 

map.nodes[49592446] = Collectible({
    quest = 53543,
    icon = 1875083,
    group = ns.groups.TALES_OF_DE_LOA,
    note = L['tales_sethraliss_note'],
    rewards = {Achievement({id = 13036, criteria = 41574})}
}) 


map.nodes[53189164] = Collectible({
    id = 128152,
    icon = 1850548,
    sublabel = L['bow_to_your_masters_note'],
    group = ns.groups.BOW_TO_YOUR_MASTERS,
    rewards = {Achievement({id = 13020, criteria = 41497})}
}) 

map.nodes[56571023] = Collectible({
    id = 123052,
    icon = 1850548,
    sublabel = L['bow_to_your_masters_note'],
    group = ns.groups.BOW_TO_YOUR_MASTERS,
    rewards = {Achievement({id = 13020, criteria = 41499})}
}) 

map.nodes[27185257] = Collectible({
    id = 135210,
    icon = 1850548,
    sublabel = L['bow_to_your_masters_note'],
    group = ns.groups.BOW_TO_YOUR_MASTERS,
    rewards = {Achievement({id = 13020, criteria = 41503})}
}) 


local DuneRider = Class('DuneRider', Collectible, {
    id = 123535,
    icon = 134962,
    group = ns.groups.DUNE_RIDER,
    rewards = {
        Achievement({
            id = 13018,
            criteria = {{id = 1, qty = true, suffix = L['planks_ridden']}}
        })
    },
    IsCompleted = function(self)
        if self:IsCollected() then return true end
        return select(3, GetAchievementCriteriaInfoByID(13018, self.criteria))
    end
})

map.nodes[32146908] = DuneRider({criteria = 41361, note = L['plank_1']}) 
map.nodes[38037098] = DuneRider({criteria = 41363, note = L['plank_2']}) 
map.nodes[45746360] = DuneRider({
    criteria = 41560,
    note = L['plank_3'],
    pois = {
        Path({
            47916247, 47616221, 47106220, 46886272, 45936272, 46086301, 45746360
        })
    }
}) 
map.nodes[47916247] = DuneRider({criteria = 41360, note = L['plank_4']}) 
map.nodes[54902140] = DuneRider({
    criteria = 41362,
    note = L['plank_5'],
    pois = {
        Path({
            53493195, 54143208, 54853156, 55023033, 55422922, 56152855,
            56972813, 57562721, 57572598, 57332477, 57362349, 57232223,
            56572163, 55732185, 54902140
        }), POI({53493195})
    }
}) 


map.nodes[61900950] = Collectible({
    icon = 1881827,
    group = ns.groups.BRUTOSAURS,
    note = L['stompy_note'],
    rewards = {Achievement({id = 13029, criteria = 41578})},
    pois = {
        POI({40405540}) 
    }
}) 


map.nodes[46984655] = Collectible({
    quest = 50883,
    icon = 1604165,
    note = L['charged_junk_note'],
    group = ns.groups.GET_HEKD,
    rewards = {Achievement({id = 12482, criteria = 40045})}
}) 

map.nodes[56271527] = Collectible({
    quest = 50890,
    icon = 1604165,
    note = L['ringhorn_junk_note'],
    group = ns.groups.GET_HEKD,
    rewards = {Achievement({id = 12482, criteria = 40046})}
}) 

map.nodes[42187208] = Collectible({
    quest = 50901,
    icon = 1604165,
    note = L['saurid_junk_note'],
    group = ns.groups.GET_HEKD,
    rewards = {Achievement({id = 12482, criteria = 40048})}
}) 

map.nodes[49368440] = Collectible({
    quest = 50892,
    icon = 1604165,
    note = L['redrock_junk_note'],
    group = ns.groups.GET_HEKD,
    rewards = {Achievement({id = 12482, criteria = 40047})}
}) 


map.nodes[61001820] = Collectible({
    id = 143313,
    icon = 1869654,
    group = ns.groups.MUSHROOM_HARVEST,
    rewards = {Achievement({id = 13027, criteria = 41392})}
}) 


local ScavengerOfTheSands = Class('ScavengerOfTheSands', Collectible, {
    icon = 135725,
    group = ns.groups.SCAVENGER_OF_THE_SANDS
})

map.nodes[37803046] = ScavengerOfTheSands({
    quest = 53135,
    rewards = {Achievement({id = 13016, criteria = 41345})}
}) 

map.nodes[45883073] = ScavengerOfTheSands({
    quest = 53141,
    rewards = {Achievement({id = 13016, criteria = 41351})}
}) 

map.nodes[36217838] = ScavengerOfTheSands({
    quest = 53133,
    rewards = {Achievement({id = 13016, criteria = 41343})}
}) 

map.nodes[56297011] = ScavengerOfTheSands({
    quest = 53132,
    rewards = {Achievement({id = 13016, criteria = 41342})}
}) 

map.nodes[47933673] = ScavengerOfTheSands({
    quest = 53143,
    note = L['in_cave'],
    rewards = {Achievement({id = 13016, criteria = 41353})},
    pois = {
        POI({47923545}) 
    }
}) 

map.nodes[53568981] = ScavengerOfTheSands({
    quest = 53134,
    rewards = {Achievement({id = 13016, criteria = 41344})}
}) 

map.nodes[52431439] = ScavengerOfTheSands({
    quest = 53138,
    rewards = {Achievement({id = 13016, criteria = 41348})}
}) 

map.nodes[62862267] = ScavengerOfTheSands({
    quest = 53145,
    rewards = {Achievement({id = 13016, criteria = 41355})}
}) 

map.nodes[43217700] = ScavengerOfTheSands({
    quest = 53139,
    rewards = {Achievement({id = 13016, criteria = 41349})}
}) 

map.nodes[26795291] = ScavengerOfTheSands({
    quest = 53136,
    rewards = {Achievement({id = 13016, criteria = 41346})}
}) 

map.nodes[45229114] = ScavengerOfTheSands({
    quest = 53144,
    rewards = {Achievement({id = 13016, criteria = 41354})}
}) 

map.nodes[66413595] = ScavengerOfTheSands({
    quest = 53142,
    note = L['in_cave'],
    rewards = {Achievement({id = 13016, criteria = 41352})},
    pois = {
        POI({64873610}) 
    }
}) 

map.nodes[29465938] = ScavengerOfTheSands({
    quest = 53137,
    rewards = {Achievement({id = 13016, criteria = 41347})}
}) 

map.nodes[47067577] = ScavengerOfTheSands({
    quest = 53140,
    rewards = {Achievement({id = 13016, criteria = 41350})}
}) 


map.nodes[43006900] = Collectible({
    id = 162681,
    icon = 2916283,
    note = L['elusive_alpaca'],
    rewards = {
        Mount({id = 1324, item = 174860}) 
    },
    pois = {
        POI({
            26405250, 29006600, 31106730, 42006000, 43006900, 51108590,
            52508900, 54008200, 54605320, 55007300
        })
    }
})


map.nodes[52758373] = ns.node.Squirrel({
    id = 134700,
    rewards = {Achievement({id = 14730, criteria = 50247})},
    pois = {POI({52108640, 50008680})}
}) 


map.nodes[36408900] = Safari.HermitCrab({
    pois = {
        POI({
            24006660, 24406480, 25004940, 25206380, 25405240, 25405260,
            25405480, 25406040, 25604860, 25804840, 26006720, 26404660,
            26604740, 27405800, 27605620, 28404500, 28404780, 28405780,
            29605620, 30007880, 30405660, 30604640, 30605620, 30605700,
            30807840, 31205220, 31405400, 31405460, 31405800, 31605580,
            31805480, 31807900, 32204440, 33004360, 33008160, 33404300,
            33604240, 33604260, 33608240, 34404040, 35004020, 35408100,
            35803740, 36203800, 36403940, 36408900, 36603160, 36603940,
            36604020, 36608340, 36608980, 37403060, 37608240, 37609000,
            38008800, 38202900, 38203020, 38208300, 38802780, 40402520,
            40602640, 41202520, 41802460, 42002380, 45602100, 45801960,
            46001920, 46601820, 51801180, 52401100, 53801020, 54200800,
            54200900, 60402020, 60402100, 60602040, 60801040, 61202380,
            61401900, 61601040, 61601880, 61801160, 62401800, 62601800,
            63201360, 63201500, 65402040, 65402060, 66002140, 66802300,
            68602360, 69202660, 69202820
        })
    }
}) 
