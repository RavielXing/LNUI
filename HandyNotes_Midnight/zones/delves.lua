local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement



local atn = Map({id = 2535, settings = false, secret = true})
local she = Map({id = 2502, settings = false, secret = true})
local par = Map({id = 2545, settings = false, secret = true})
local cal = Map({id = 2547, settings = false, secret = true})
local tdw = Map({id = 2525, settings = false, secret = true})
local tcr = Map({id = 2504, settings = false, secret = true})
local gru = Map({id = 2510, settings = false, secret = true})
local gom = Map({id = 2505, settings = false, secret = true})
local sks = Map({id = 2528, settings = false, secret = true})
local skl = Map({id = 2571, settings = false, secret = true})
local sgp = Map({id = 2506, settings = false, secret = true})


local rog = Map({id = 2633, settings = false, secret = true})
local gni = Map({id = 2635, settings = false, secret = true})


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


atn.nodes[48345051] = SturdyChest({
    achievementID = 61863,
    quest = 94014,
    rlabel = ns.status.Gray('#1')
})

atn.nodes[53065795] = SturdyChest({
    achievementID = 61863,
    quest = 94000,
    rlabel = ns.status.Gray('#2')
})

atn.nodes[53006534] = SturdyChest({
    achievementID = 61863,
    quest = 94038,
    rlabel = ns.status.Gray('#3')
})


she.nodes[54598488] = SturdyChest({
    achievementID = 61892,
    quest = 94001,
    rlabel = ns.status.Gray('#1')
})

she.nodes[54634885] = SturdyChest({
    achievementID = 61892,
    quest = 94002,
    rlabel = ns.status.Gray('#2')
})

she.nodes[55903437] = SturdyChest({
    achievementID = 61892,
    quest = 94028,
    rlabel = ns.status.Gray('#3')
})


par.nodes[09635031] = SturdyChest({
    achievementID = 61893,
    quest = 94019,
    rlabel = ns.status.Gray('#1')
})

par.nodes[41168679] = SturdyChest({
    achievementID = 61893,
    quest = 94033,
    rlabel = ns.status.Gray('#2')
})

par.nodes[22446108] = SturdyChest({
    achievementID = 61893,
    quest = 94015,
    rlabel = ns.status.Gray('#3')
})


cal.nodes[30951246] = SturdyChest({
    achievementID = 61894,
    quest = 94018,
    rlabel = ns.status.Gray('#1')
})

cal.nodes[29545397] = SturdyChest({
    achievementID = 61894,
    quest = 94030,
    rlabel = ns.status.Gray('#2')
})

cal.nodes[81283209] = SturdyChest({
    achievementID = 61894,
    quest = 94029,
    rlabel = ns.status.Gray('#3')
})


tdw.nodes[53104305] = SturdyChest({
    achievementID = 61895,
    quest = 94026,
    rlabel = ns.status.Gray('#1')
})

tdw.nodes[45814550] = SturdyChest({
    achievementID = 61895,
    quest = 94045,
    rlabel = ns.status.Gray('#2')
})

tdw.nodes[41584824] = SturdyChest({
    achievementID = 61895,
    quest = 94027,
    rlabel = ns.status.Gray('#3')
})


tcr.nodes[56828579] = SturdyChest({
    achievementID = 61896,
    quest = 94020,
    rlabel = ns.status.Gray('#1')
})

tcr.nodes[21743629] = SturdyChest({
    achievementID = 61896,
    quest = 94034,
    rlabel = ns.status.Gray('#2')
})

tcr.nodes[46934989] = SturdyChest({
    achievementID = 61896,
    quest = 94037,
    rlabel = ns.status.Gray('#3')
})


gru.nodes[69763165] = SturdyChest({
    achievementID = 61897,
    quest = 94022,
    rlabel = ns.status.Gray('#1')
})

gru.nodes[36972865] = SturdyChest({
    achievementID = 61897,
    quest = 94039,
    rlabel = ns.status.Gray('#2')
})

gru.nodes[67535956] = SturdyChest({
    achievementID = 61897,
    quest = 94021,
    rlabel = ns.status.Gray('#3')
})


gom.nodes[54232518] = SturdyChest({
    achievementID = 61898,
    quest = 94023,
    rlabel = ns.status.Gray('#1')
})

gom.nodes[39722614] = SturdyChest({
    achievementID = 61898,
    quest = 94016,
    rlabel = ns.status.Gray('#2')
})

gom.nodes[55432615] = SturdyChest({
    achievementID = 61898,
    quest = 94041,
    note = L['gulf_of_memory_chest_note'],
    rlabel = ns.status.Gray('#3')
})


sks.nodes[38144902] = SturdyChest({
    achievementID = 61899,
    quest = 94042,
    rlabel = ns.status.Gray('#1')
})

skl.nodes[49755052] = SturdyChest({
    achievementID = 61899,
    quest = 94043,
    rlabel = ns.status.Gray('#2')
})

skl.nodes[60114079] = SturdyChest({
    achievementID = 61899,
    quest = 94024,
    rlabel = ns.status.Gray('#3')
})


sgp.nodes[58636052] = SturdyChest({
    achievementID = 61900,
    quest = 94044,
    rlabel = ns.status.Gray('#1')
})

sgp.nodes[41805375] = SturdyChest({
    achievementID = 61900,
    quest = 94017,
    rlabel = ns.status.Gray('#2')
})

sgp.nodes[58264151] = SturdyChest({
    achievementID = 61900,
    quest = 94025,
    rlabel = ns.status.Gray('#3')
})


rog.nodes[44162260] = SturdyChest({
    achievementID = 63171,
    quest = 96807,
    rlabel = ns.status.Gray('#1')
})

rog.nodes[25197374] = SturdyChest({
    achievementID = 63171,
    quest = 96803,
    rlabel = ns.status.Gray('#2')
})

rog.nodes[48569484] = SturdyChest({
    achievementID = 63171,
    quest = 96806,
    rlabel = ns.status.Gray('#3')
})


gni.nodes[60446812] = SturdyChest({
    achievementID = 63170,
    quest = 96802,
    rlabel = ns.status.Gray('#1')
})

gni.nodes[52414084] = SturdyChest({
    achievementID = 63170,
    quest = 96804,
    rlabel = ns.status.Gray('#2')
})

gni.nodes[28674169] = SturdyChest({
    achievementID = 63170,
    quest = 96805,
    rlabel = ns.status.Gray('#3')
})

local maps = {
    ns.maps[2395],
    ns.maps[2393],
    ns.maps[2424],
    ns.maps[2413],
    ns.maps[2405],
    ns.maps[2444],
    ns.maps[2437],
    ns.maps[2536],
    ns.maps[2512]
}

for _, m in pairs(maps) do
    m.groups[#m.groups + 1] = ns.groups.DELVE_REWARDS
    m.groups[ns.groups.DELVE_REWARDS] = true
end

local DELVE_REWARDS = {

    ['the_grudge_pit'] = {
        Achievement({id = 61897, criteria = SturdyChestCriteria}),
        Achievement({id = 61724, criteria = {110982, 110983, 110984, 116109}}),
        Achievement({id = 61713, oneline = true, criteria = {110909}}),
        Achievement({id = 61716, oneline = true, criteria = {110939}}),
        Achievement({id = 61719, oneline = true, criteria = {110969}})
    },
    ['the_darkway'] = {
        Achievement({id = 61895, criteria = SturdyChestCriteria}),
        Achievement({id = 61728, criteria = {111009, 111010, 111011}}),
        Achievement({id = 61713, oneline = true, criteria = {110911}}),
        Achievement({id = 61716, oneline = true, criteria = {110941}}),
        Achievement({id = 61719, oneline = true, criteria = {110971}})
    },
    ['collegiate_calamity'] = {
        Achievement({id = 61894, criteria = SturdyChestCriteria}),
        Achievement({id = 61726, criteria = {110994, 110995, 110996, 116104}}),
        Achievement({id = 61713, oneline = true, criteria = {110912}}),
        Achievement({id = 61716, oneline = true, criteria = {110942}}),
        Achievement({id = 61719, oneline = true, criteria = {110972}})
    },
    ['parhelion_plaza'] = {
        Achievement({id = 61893, criteria = SturdyChestCriteria}),
        Achievement({id = 61725, criteria = {110985, 110986, 110987, 116106}}),
        Achievement({id = 61713, oneline = true, criteria = {110910}}),
        Achievement({id = 61716, oneline = true, criteria = {110940}}),
        Achievement({id = 61719, oneline = true, criteria = {110970}})
    },
    ['the_shadow_enclave'] = {
        Achievement({id = 61892, criteria = SturdyChestCriteria}),
        Achievement({id = 61727, criteria = {111003, 111004, 111005, 116105}}),
        Achievement({id = 61713, oneline = true, criteria = {110906}}),
        Achievement({id = 61716, oneline = true, criteria = {110937}}),
        Achievement({id = 61719, oneline = true, criteria = {110967}})
    },
    ['twilight_crypts'] = {
        Achievement({id = 61896, criteria = SturdyChestCriteria}),
        Achievement({id = 61730, criteria = {111006, 111007, 111008, 116108}}),
        Achievement({id = 61713, oneline = true, criteria = {110915}}),
        Achievement({id = 61716, oneline = true, criteria = {110945}}),
        Achievement({id = 61719, oneline = true, criteria = {110975}})
    },
    ['atalaman'] = {
        Achievement({id = 61863, criteria = SturdyChestCriteria}),
        Achievement({id = 61729, criteria = {111000, 111001, 111002, 116107}}),
        Achievement({id = 61713, oneline = true, criteria = {110908}}),
        Achievement({id = 61716, oneline = true, criteria = {110938}}),
        Achievement({id = 61719, oneline = true, criteria = {110968}})
    },
    ['shadowguard_point'] = {
        Achievement({id = 61900, criteria = SturdyChestCriteria}),
        Achievement({id = 61733, criteria = {110991, 110992, 110993, 116110}}),
        Achievement({id = 61713, oneline = true, criteria = {110905}}),
        Achievement({id = 61716, oneline = true, criteria = {110936}}),
        Achievement({id = 61719, oneline = true, criteria = {110966}})
    },
    ['sunkiller_sanctum'] = {
        Achievement({id = 61899, criteria = SturdyChestCriteria}),
        Achievement({id = 61732, criteria = {110988, 110989, 110990}}),
        Achievement({id = 61713, oneline = true, criteria = {110913}}),
        Achievement({id = 61716, oneline = true, criteria = {110943}}),
        Achievement({id = 61719, oneline = true, criteria = {110973}})
    },
    ['the_gulf_of_memory'] = {
        Achievement({id = 61898, criteria = SturdyChestCriteria}),
        Achievement({id = 61731, criteria = {110997, 110998, 110999}}),
        Achievement({id = 61713, oneline = true, criteria = {110914}}),
        Achievement({id = 61716, oneline = true, criteria = {110944}}),
        Achievement({id = 61719, oneline = true, criteria = {110974}})
    },
    ['the_ring_of_glory'] = {
        Achievement({id = 63171, criteria = SturdyChestCriteria}),
        Achievement({id = 63436, criteria = {115865, 115866, 115867}})
    },
    ['gnarldor_isle'] = {
        Achievement({id = 63170, criteria = SturdyChestCriteria}),
        Achievement({id = 63437, criteria = {115862, 115863, 115864}})
    },
    ['torments_rise'] = {
        Achievement({id = 61797, criteria = {111080, 111081}})
    }
}

local DELVE_AREA_POIS = {
    [8433] = DELVE_REWARDS['the_grudge_pit'],
    [8439] = DELVE_REWARDS['the_darkway'],
    [8425] = DELVE_REWARDS['collegiate_calamity'],
    [8427] = DELVE_REWARDS['parhelion_plaza'],
    [8437] = DELVE_REWARDS['the_shadow_enclave'],
    [8441] = DELVE_REWARDS['twilight_crypts'],
    [8443] = DELVE_REWARDS['atalaman'],
    [8431] = DELVE_REWARDS['shadowguard_point'],
    [8429] = DELVE_REWARDS['sunkiller_sanctum'],
    [8435] = DELVE_REWARDS['the_gulf_of_memory'],

    [8434] = DELVE_REWARDS['the_grudge_pit'],
    [8440] = DELVE_REWARDS['the_darkway'],
    [8426] = DELVE_REWARDS['collegiate_calamity'],
    [8428] = DELVE_REWARDS['parhelion_plaza'],
    [8438] = DELVE_REWARDS['the_shadow_enclave'],
    [8442] = DELVE_REWARDS['twilight_crypts'],
    [8444] = DELVE_REWARDS['atalaman'],
    [8432] = DELVE_REWARDS['shadowguard_point'],
    [8430] = DELVE_REWARDS['sunkiller_sanctum'],
    [8436] = DELVE_REWARDS['the_gulf_of_memory'],

    [8445] = DELVE_REWARDS['torments_rise'],

    [8761] = DELVE_REWARDS['gnarldor_isle'],
    [8759] = DELVE_REWARDS['gnarldor_isle'],
    [8760] = DELVE_REWARDS['gnarldor_isle'],
    [8764] = DELVE_REWARDS['the_ring_of_glory'],
    [8762] = DELVE_REWARDS['the_ring_of_glory'],
    [8763] = DELVE_REWARDS['the_ring_of_glory']

}

ns.hooks.delve.Add(ns.groups.DELVE_REWARDS, DELVE_AREA_POIS)
