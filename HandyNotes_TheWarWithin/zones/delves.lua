local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Pet = ns.reward.Pet
local Spacer = ns.reward.Spacer

local POI = ns.poi.POI
local Path = ns.poi.Path


local kvr = Map({id = 2250, settings = false, secret = true})
local tuk = Map({id = 2299, settings = false, secret = true})
local ecm = Map({id = 2269, settings = false, secret = true})
local mmc = Map({id = 2312, settings = false, secret = true})
local tdp = Map({id = 2302, settings = false, secret = true})
local tww = Map({id = 2251, settings = false, secret = true})
local tsw = Map({id = 2347, settings = false, secret = true})
local tsh = Map({id = 2301, settings = false, secret = true})
local fol = Map({id = 2249, settings = false, secret = true})
local ski = Map({id = 2310, settings = false, secret = true})
local nfs = Map({id = 2277, settings = false, secret = true})
local tra = Map({id = 2259, settings = false, secret = true})

local esn = Map({id = 2396, settings = false, secret = true})

local pit = Map({id = 2420, settings = false, secret = true})
local thd = Map({id = 2422, settings = false, secret = true})

local arc = Map({id = 2452, settings = false, secret = true})
local low = Map({id = 2455, settings = false, secret = true})
local cch = Map({id = 2476, settings = false, secret = true})


local SturdyChestCriteria = {
    id = 1,
    qty = true,
    suffix = L['sturdy_chest_suffix']
}

local SturdyChest = Class('SturdyChest', Treasure, {
    icon = 'chest_yw',
    label = L['sturdy_chest'],
    scale = 1.25,
    getters = {
        rewards = function(self)
            return {
                Achievement({
                    id = self.achievementID,
                    criteria = SturdyChestCriteria
                })
            }
        end
    }
})


kvr.nodes[46251972] = SturdyChest({
    achievementID = 40807,
    quest = 83665,
    rlabel = ns.status.Gray('#1')
})

kvr.nodes[62135285] = SturdyChest({
    achievementID = 40807,
    location = L['kvr_chest_2_location'],
    quest = 83698,
    rlabel = ns.status.Gray('#2')
})

kvr.nodes[74467020] = SturdyChest({
    achievementID = 40807,
    quest = 83683,
    rlabel = ns.status.Gray('#3')
})

kvr.nodes[69958519] = SturdyChest({
    achievementID = 40807,
    quest = 83666,
    rlabel = ns.status.Gray('#4')
})


tuk.nodes[35893463] = SturdyChest({
    achievementID = 40815,
    location = L['tuk_chest_1_note'],
    quest = 83664,
    rlabel = ns.status.Gray('#1')
})

tuk.nodes[63723223] = SturdyChest({
    achievementID = 40815,
    note = L['tuk_chest_2_note'],
    quest = 83682,
    rlabel = ns.status.Gray('#2')
})

tuk.nodes[38946882] = SturdyChest({
    achievementID = 40815,
    note = L['tuk_chest_3_note'],
    quest = 83663,
    rlabel = ns.status.Gray('#3')
})

tuk.nodes[72128904] = SturdyChest({
    achievementID = 40815,
    quest = 83697,
    rlabel = ns.status.Gray('#4')
})


ecm.nodes[45341525] = SturdyChest({
    achievementID = 40806,
    quest = 83440,
    rlabel = ns.status.Gray('#1')
})

ecm.nodes[43572716] = SturdyChest({
    achievementID = 40806,
    quest = 83438,
    rlabel = ns.status.Gray('#2')
})

ecm.nodes[36163308] = SturdyChest({
    achievementID = 40806,
    location = L['ecm_chest_3_location'],
    quest = 83441,
    rlabel = ns.status.Gray('#3'),
    pois = {
        POI({34523427}),
        Path({34523427, 35393357})
    }
})

ecm.nodes[32743966] = SturdyChest({
    achievementID = 40806,
    quest = 83451,
    rlabel = ns.status.Gray('#4')
})

ecm.nodes[53558214] = SturdyChest({
    achievementID = 40806,
    quest = 83439,
    rlabel = ns.status.Gray('#5')
})


mmc.nodes[49662155] = SturdyChest({
    achievementID = 40808,
    quest = 83652,
    rlabel = ns.status.Gray('#1')
})

mmc.nodes[63224544] = SturdyChest({
    achievementID = 40808,
    quest = 83691,
    rlabel = ns.status.Gray('#2')
})

mmc.nodes[68914096] = SturdyChest({
    achievementID = 40808,
    quest = 83455,
    rlabel = ns.status.Gray('#3')
})

mmc.nodes[40666161] = SturdyChest({
    achievementID = 40808,
    quest = 83672,
    rlabel = ns.status.Gray('#4')
})


tdp.nodes[41074551] = SturdyChest({
    achievementID = 40812,
    quest = 83677,
    rlabel = ns.status.Gray('#1')
})

tdp.nodes[57495613] = SturdyChest({
    achievementID = 40812,
    quest = 83658,
    rlabel = ns.status.Gray('#2')
})

tdp.nodes[57782765] = SturdyChest({
    achievementID = 40812,
    quest = 83678,
    rlabel = ns.status.Gray('#3')
})

tdp.nodes[36281662] = SturdyChest({
    achievementID = 40812,
    quest = 83659,
    rlabel = ns.status.Gray('#4')
})


tww.nodes[49892459] = SturdyChest({
    achievementID = 40816,
    quest = 83684,
    rlabel = ns.status.Gray('#1')
})

tww.nodes[44363821] = SturdyChest({
    achievementID = 40816,
    location = L['in_water'],
    quest = 83650,
    rlabel = ns.status.Gray('#2')
})

tww.nodes[47925350] = SturdyChest({
    achievementID = 40816,
    quest = 83667,
    rlabel = ns.status.Gray('#3')
})

tww.nodes[49587916] = SturdyChest({
    achievementID = 40816,
    quest = 83456,
    rlabel = ns.status.Gray('#4')
})


tsw.nodes[50044631] = SturdyChest({
    achievementID = 40814,
    quest = 83649,
    rlabel = ns.status.Gray('#1')
})

tsw.nodes[36331051] = SturdyChest({
    achievementID = 40814,
    note = L['tsw_chest_2_note'],
    location = L['tsw_chest_2_location'],
    quest = 83661,
    rlabel = ns.status.Gray('#2')
})

tsw.nodes[46004644] = SturdyChest({
    achievementID = 40814,
    location = L['tsw_chest_3_location'],
    quest = 83681,
    rlabel = ns.status.Gray('#3')
})

tsw.nodes[42334786] = SturdyChest({
    achievementID = 40814,
    location = L['tsw_chest_4_location'],
    quest = 83662,
    rlabel = ns.status.Gray('#4'),
    pois = {Path({47714549, 42334786})}
})


tsh.nodes[52221334] = SturdyChest({
    achievementID = 40813,
    quest = 83453,
    rlabel = ns.status.Gray('#1')
})

tsh.nodes[43496066] = SturdyChest({
    achievementID = 40813,
    quest = 83668,
    rlabel = ns.status.Gray('#2')
})

tsh.nodes[72586118] = SturdyChest({
    achievementID = 40813,
    quest = 83700,
    rlabel = ns.status.Gray('#3')
})

tsh.nodes[48446923] = SturdyChest({
    achievementID = 40813,
    quest = 83685,
    rlabel = ns.status.Gray('#4')
})


fol.nodes[58784691] = SturdyChest({
    achievementID = 40803,
    location = L['fol_chest_1_location'],
    quest = 83702,
    rlabel = ns.status.Gray('#1')
})

fol.nodes[32747411] = SturdyChest({
    achievementID = 40803,
    location = L['fol_use_mushrooms'],
    quest = 83671,
    rlabel = ns.status.Gray('#2'),
    pois = {Path({34516795, 33106726, 30986856, 30937054, 32747411})}
})

fol.nodes[34456569] = SturdyChest({
    achievementID = 40803,
    location = L['fol_chest_3_location'],
    quest = 83689,
    rlabel = ns.status.Gray('#3')
})

fol.nodes[49583598] = SturdyChest({
    achievementID = 40803,
    location = L['in_water'],
    quest = 83452,
    rlabel = ns.status.Gray('#4'),
    rewards = {
        ns.reward.Toy({item = 225556})
    }
})

fol.nodes[53334138] = SturdyChest({
    achievementID = 40803,
    location = L['fol_use_mushrooms'],
    quest = 83690,
    rlabel = ns.status.Gray('#5'),
    pois = {
        Path({
            57845665, 55845497, 53845005, 53244437, 55674511, 55744326, 53334138
        })
    }
})


ski.nodes[50746583] = SturdyChest({
    achievementID = 40810,
    quest = 83679,
    rlabel = ns.status.Gray('#1')
})

ski.nodes[27422648] = SturdyChest({
    achievementID = 40810,
    quest = 83660,
    rlabel = ns.status.Gray('#2')
})

ski.nodes[56062413] = SturdyChest({
    achievementID = 40810,
    location = L['ski_chest_3_location'],
    quest = 83696,
    rlabel = ns.status.Gray('#3')
})

ski.nodes[66801480] = SturdyChest({
    achievementID = 40810,
    quest = 83680,
    rlabel = ns.status.Gray('#4')
})


nfs.nodes[77783613] = SturdyChest({
    achievementID = 40809,
    quest = 83688,
    rlabel = ns.status.Gray('#1')
})

nfs.nodes[70934454] = SturdyChest({
    achievementID = 40809,
    location = L['nfs_chest_2_location'],
    quest = 83670,
    rlabel = ns.status.Gray('#2')
})

nfs.nodes[39147437] = SturdyChest({
    achievementID = 40809,
    location = L['nfs_chest_3_location'],
    quest = 83454,
    rlabel = ns.status.Gray('#3')
})

nfs.nodes[40023667] = SturdyChest({
    achievementID = 40809,
    location = L['nfs_chest_4_location'],
    quest = 83701,
    rlabel = ns.status.Gray('#4'),
    pois = {
        POI({38554822}),
        Path({38554822, 38494360})
    }
})


tra.nodes[59732483] = SturdyChest({
    achievementID = 40811,
    quest = 83651,
    rlabel = ns.status.Gray('#1')
})

tra.nodes[64734930] = SturdyChest({
    achievementID = 40811,
    location = L['tra_chest_2_location'],
    quest = 83686,
    rlabel = ns.status.Gray('#2')
})

tra.nodes[44784979] = SturdyChest({
    achievementID = 40811,
    quest = 83687,
    rlabel = ns.status.Gray('#3')
})

tra.nodes[35135863] = SturdyChest({
    achievementID = 40811,
    quest = 83669,
    rlabel = ns.status.Gray('#4')
})


esn.nodes[50906155] = SturdyChest({
    achievementID = 41100,
    quest = 86347,
    rlabel = ns.status.Gray('#1')
})

esn.nodes[57014680] = SturdyChest({
    achievementID = 41100,
    quest = 86345,
    rlabel = ns.status.Gray('#2')
})

esn.nodes[33585917] = SturdyChest({
    achievementID = 41100,
    quest = 86346,
    rlabel = ns.status.Gray('#3')
})

esn.nodes[73363995] = SturdyChest({
    achievementID = 41100,
    quest = 86343,
    rlabel = ns.status.Gray('#4'),
    pois = {
        POI({71953763, 73013890}),
        Path({71953763, 73013890})
    }
})


pit.nodes[33437316] = SturdyChest({
    achievementID = 41101,
    quest = 86790,
    rlabel = ns.status.Gray('#1')
})

thd.nodes[77573947] = SturdyChest({
    achievementID = 41101,
    location = L['sss_chest_2_location'],
    pois = {
        POI({72803794}),
        Path({72803794, 74303947, 77573947})
    },
    quest = 86789,
    rlabel = ns.status.Gray('#2')
})

pit.nodes[61616581] = SturdyChest({
    achievementID = 41101,
    quest = 86787,
    rlabel = ns.status.Gray('#3')
})

pit.nodes[74447419] = SturdyChest({
    achievementID = 41101,
    quest = 86788,
    rlabel = ns.status.Gray('#4')
})


arc.nodes[62383800] = SturdyChest({
    achievementID = 42679,
    quest = 83692,
    rlabel = ns.status.Gray('#1')
})

arc.nodes[61931087] = SturdyChest({
    achievementID = 42679,
    quest = 83673,
    rlabel = ns.status.Gray('#2')
})

cch.nodes[43886472] = SturdyChest({
    achievementID = 42679,
    quest = 90839,
    rlabel = ns.status.Gray('#3')
})

low.nodes[49669258] = SturdyChest({
    achievementID = 42679,
    quest = 92573,
    rlabel = ns.status.Gray('#4')
})


local maps = {
    ns.maps[2214],
    ns.maps[2215],
    ns.maps[2248],
    ns.maps[2255],
    ns.maps[2256],
    ns.maps[2346],
    ns.maps[2371]
}

for _, m in pairs(maps) do
    m.groups[#m.groups + 1] = ns.groups.DELVE_REWARDS
    m.groups[ns.groups.DELVE_REWARDS] = true
end

local DELVE_REWARDS = {
    ['mycomancer_cavern'] = {
        Achievement({id = 40808, criteria = SturdyChestCriteria}),
        Achievement({id = 40531, criteria = {68770, 68771, 68772}}),
        Achievement({id = 40445, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71061}}),
        Achievement({id = 41112, oneline = true, criteria = {71089}}),
        Achievement({id = 41114, oneline = true, criteria = {71117}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 225337, id = 4506})
    },
    ['fungal_folly'] = {
        Achievement({id = 40803, criteria = SturdyChestCriteria}),
        Achievement({id = 40525, criteria = {68752, 68753, 68754, 102965}}),
        Achievement({id = 40445, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71059}}),
        Achievement({id = 41112, oneline = true, criteria = {71087}}),
        Achievement({id = 41114, oneline = true, criteria = {71115}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 225337, id = 4506})
    },
    ['kriegvals_rest'] = {
        Achievement({id = 40807, criteria = SturdyChestCriteria}),
        Achievement({id = 40526, criteria = {68755, 68756, 68757, 102967}}),
        Achievement({id = 41110, oneline = true, criteria = {71060}}),
        Achievement({id = 41112, oneline = true, criteria = {71088}}),
        Achievement({id = 41114, oneline = true, criteria = {71116}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 223624, id = 4575})
    },
    ['the_waterworks'] = {
        Achievement({id = 40816, criteria = SturdyChestCriteria}),
        Achievement({id = 40528, criteria = {68761, 68762, 68763, 102968}}),
        Achievement({id = 41110, oneline = true, criteria = {71069}}),
        Achievement({id = 41112, oneline = true, criteria = {71097}}),
        Achievement({id = 41114, oneline = true, criteria = {71125}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 223624, id = 4575})
    },
    ['the_sinkhole'] = {
        Achievement({id = 40813, criteria = SturdyChestCriteria}),
        Achievement({id = 40532, criteria = {68773, 68774, 68775, 102970}}),
        Achievement({id = 40452, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71066}}),
        Achievement({id = 41112, oneline = true, criteria = {71094}}),
        Achievement({id = 41114, oneline = true, criteria = {71122}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 221496, id = 4496})
    },
    ['tek_rethan_abyss'] = {
        Achievement({id = 40811, criteria = SturdyChestCriteria}),
        Achievement({id = 40535, criteria = {68783, 68784, 68785, 102966}}),
        Achievement({id = 40452, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71064}}),
        Achievement({id = 41112, oneline = true, criteria = {71092}}),
        Achievement({id = 41114, oneline = true, criteria = {71120}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 221496, id = 4496})
    },
    ['earthcrawl_mines'] = {
        Achievement({id = 40806, criteria = SturdyChestCriteria}),
        Achievement({
            id = 40527,
            criteria = {68758, 68759, 68760, 102963, 102964}
        }),
        Achievement({id = 40453, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71058}}),
        Achievement({id = 41112, oneline = true, criteria = {71086}}),
        Achievement({id = 41114, oneline = true, criteria = {71114}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 222971, id = 4489})
    },
    ['the_dread_pit'] = {
        Achievement({id = 40812, criteria = SturdyChestCriteria}),
        Achievement({id = 40529, criteria = {68764, 68765, 68766, 102969}}),
        Achievement({id = 40453, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71065}}),
        Achievement({id = 41112, oneline = true, criteria = {71093}}),
        Achievement({id = 41114, oneline = true, criteria = {71121}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 222971, id = 4489})
    },
    ['the_spiral_weave'] = {
        Achievement({id = 40814, criteria = SturdyChestCriteria}),
        Achievement({id = 40536, criteria = {68786, 68787, 68788, 102973}}),
        Achievement({id = 40453, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71067}}),
        Achievement({id = 41112, oneline = true, criteria = {71095}}),
        Achievement({id = 41114, oneline = true, criteria = {71123}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 222971, id = 4489})
    },
    ['the_underkeep'] = {
        Achievement({id = 40815, criteria = SturdyChestCriteria}),
        Achievement({
            id = 40534,
            criteria = {68779, 68780, 68781, 68782, 102974}
        }),
        Achievement({id = 40453, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71068}}),
        Achievement({id = 41112, oneline = true, criteria = {71096}}),
        Achievement({id = 41114, oneline = true, criteria = {71124}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 222971, id = 4489})
    },
    ['nightfall_sanctum'] = {
        Achievement({id = 40809, criteria = SturdyChestCriteria}),
        Achievement({id = 40530, criteria = {68767, 68768, 68769, 102975}}),
        Achievement({id = 40454, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71062}}),
        Achievement({id = 41112, oneline = true, criteria = {71090}}),
        Achievement({id = 41114, oneline = true, criteria = {71118}})
    },
    ['skittering_breach'] = {
        Achievement({id = 40810, criteria = SturdyChestCriteria}),
        Achievement({id = 40533, criteria = {68776, 68777, 68778, 102972}}),
        Achievement({id = 40454, oneline = true}),
        Achievement({id = 41110, oneline = true, criteria = {71063}}),
        Achievement({id = 41112, oneline = true, criteria = {71091}}),
        Achievement({id = 41114, oneline = true, criteria = {71119}})
    },
    ['excavation_site_9'] = {
        Achievement({id = 41100, criteria = SturdyChestCriteria}),
        Achievement({id = 41098, criteria = {70985, 70986, 70987}}),
        Achievement({id = 41110, oneline = true, criteria = {71071}}),
        Achievement({id = 41112, oneline = true, criteria = {71099}}),
        Achievement({id = 41114, oneline = true, criteria = {71127}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 232848, id = 4647})
    },
    ['sidestreet_sluice'] = {
        Achievement({id = 41101, criteria = SturdyChestCriteria}),
        Achievement({id = 41099, criteria = {70988, 70989, 70990}}),
        Achievement({id = 41110, oneline = true, criteria = {71070}}),
        Achievement({id = 41112, oneline = true, criteria = {71098}}),
        Achievement({id = 41114, oneline = true, criteria = {71126}}),
        Spacer(),
        Pet({item = 221820, id = 4537}),
        Pet({item = 232848, id = 4647})
    },
    ['archival_assault'] = {
        Achievement({id = 42679, criteria = SturdyChestCriteria}),
        Achievement({id = 42771, criteria = {106401, 106402, 106403, 106404}})
    }
}

local DELVE_AREA_POIS = {
    [7863] = DELVE_REWARDS['earthcrawl_mines'],
    [7864] = DELVE_REWARDS['fungal_folly'],
    [7865] = DELVE_REWARDS['kriegvals_rest'],
    [7866] = DELVE_REWARDS['the_waterworks'],
    [7867] = DELVE_REWARDS['the_dread_pit'],
    [7868] = DELVE_REWARDS['nightfall_sanctum'],
    [7869] = DELVE_REWARDS['mycomancer_cavern'],
    [7870] = DELVE_REWARDS['the_sinkhole'],
    [7871] = DELVE_REWARDS['skittering_breach'],
    [7872] = DELVE_REWARDS['the_underkeep'],
    [7873] = DELVE_REWARDS['tek_rethan_abyss'],
    [7874] = DELVE_REWARDS['the_spiral_weave'],
    [8143] = DELVE_REWARDS['excavation_site_9'],
    [8140] = DELVE_REWARDS['sidestreet_sluice'],
    [8274] = DELVE_REWARDS['archival_assault'],
    [7779] = DELVE_REWARDS['fungal_folly'],
    [7780] = DELVE_REWARDS['mycomancer_cavern'],
    [7781] = DELVE_REWARDS['kriegvals_rest'],
    [7782] = DELVE_REWARDS['the_waterworks'],
    [7783] = DELVE_REWARDS['the_sinkhole'],
    [7784] = DELVE_REWARDS['tek_rethan_abyss'],
    [7785] = DELVE_REWARDS['nightfall_sanctum'],
    [7786] = DELVE_REWARDS['the_underkeep'],
    [7787] = DELVE_REWARDS['earthcrawl_mines'],
    [7788] = DELVE_REWARDS['the_dread_pit'],
    [7789] = DELVE_REWARDS['skittering_breach'],
    [7790] = DELVE_REWARDS['the_spiral_weave'],
    [8181] = DELVE_REWARDS['excavation_site_9'],
    [8246] = DELVE_REWARDS['sidestreet_sluice'],
    [8273] = DELVE_REWARDS['archival_assault']
}

ns.hooks.delve.Add(ns.groups.DELVE_REWARDS, DELVE_AREA_POIS)
