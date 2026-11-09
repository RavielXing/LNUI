local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Gray = ns.color.Gray

local POI = ns.poi.POI
local Path = ns.poi.Path

local ItemStatus = ns.tooltip.ItemStatus
local QuestStatus = ns.tooltip.QuestStatus


local bor = ns.maps[114] or Map({id = 114, settings = true}) 
local kar = ns.maps[358] or Map({id = 358, settings = true, secret = true}) 
local tws = ns.maps[2022] or Map({id = 2022, settings = true}) 
local ohn = ns.maps[2023] or Map({id = 2023, settings = true}) 
local tas = ns.maps[2024] or Map({id = 2024, settings = true}) 
local tha = ns.maps[2025] or Map({id = 2025, settings = true}) 
local val = ns.maps[2112] or Map({id = 2112, settings = true}) 
local zar = ns.maps[2133] or Map({id = 2133, settings = true}) 

local bar = ns.maps[10] or Map({id = 10, settings = true}) 
local bla = ns.maps[17] or Map({id = 17, settings = true}) 
local dbt = ns.maps[115] or Map({id = 115, settings = true}) 
local epl = ns.maps[23] or Map({id = 23, settings = true}) 
local fel = ns.maps[77] or Map({id = 77, settings = true}) 
local gri = ns.maps[116] or Map({id = 116, settings = true}) 
local hmt = ns.maps[650] or Map({id = 650, settings = true}) 
local nag = ns.maps[107] or Map({id = 107, settings = true}) 
local net = ns.maps[109] or Map({id = 109, settings = true}) 
local smv = ns.maps[539] or Map({id = 539, settings = true}) 
local tho = ns.maps[64] or Map({id = 64, settings = true}) 
local tli = ns.maps[554] or Map({id = 554, settings = true}) 
local vfw = ns.maps[376] or Map({id = 376, settings = true}) 
local wpl = ns.maps[22] or Map({id = 22, settings = true}) 
local tir = ns.maps[895] or Map({id = 895, settings = true}) 

local cst = ns.maps[210] or Map({id = 210, settings = true}) 


local REQUIREMENT_TRICKED_OUT_THINKING_CAP = ns.requirement.Toy(206696)
local REQUIREMENT_TORCH_OF_PYRRETH = ns.requirement.Toy(208092)
local REQUIREMENT_IDOL_OF_OHNAHRA = ns.requirement.Toy(207730)


local SecretsOfAzeroth = Class('SecretsOfAzeroth', ns.node.Node, {
    icon = 'peg_gn',
    scale = 2.0,
    group = ns.groups.SECRETS_OF_AZEROTH,
    IsCompleted = function(self)
        if self.playerHasItem then
            for i, v in ipairs(self.playerHasItem) do
                if ns.PlayerHasItem(v) then return true end
            end
        end
        return ns.node.Node.IsCompleted(self)
    end
}) 


val.nodes[58895410] = SecretsOfAzeroth({
    label = '{item:208056}',
    note = L['soa_01_golden_chalice_note'],
    quest = 77204, 
    requires = ns.requirement.Item(208056), 
    rlabel = Gray(L['soa_01_rlabel'])
}) 


val.nodes[47314824] = SecretsOfAzeroth({
    label = '{npc:206864}',
    note = L['soa_02_kathos_note'],
    questDeps = 77204, 
    quest = 77203, 
    rlabel = Gray(L['soa_02_rlabel']),
    rewards = {
        Achievement({id = 18646, criteria = 1}), 
        Item({item = 207105}) 
    }
}) 

tas.nodes[12404933] = SecretsOfAzeroth({
    label = '{npc:186448}',
    note = L['soa_02_shomko_note_a'] .. '\n\n' .. L['soa_02_shomko_note_b'],
    quest = 76987,
    questDeps = 77203, 
    playerHasItem = {207580}, 
    requires = ns.requirement.Item(207105), 
    rlabel = Gray(L['soa_02_rlabel']),
    rewards = {
        Item({item = 207580}) 
    }
}) 

bor.nodes[33605843] = SecretsOfAzeroth({
    label = '{item:207580}',
    note = L['soa_02_shomko_note_b'] .. '\n\n' .. L['soa_02_shomko_note_c'],
    quest = 76987, 
    questDeps = 77203, 
    requires = ns.requirement.Item(207580), 
    rlabel = Gray(L['soa_02_rlabel']),
    rewards = {
        Achievement({id = 18642}), 
        Achievement({id = 18646, criteria = 2}) 
    }
}) 


local FangliHoot = Class('FangliHoot', SecretsOfAzeroth, {
    label = '{npc:207697}',
    quest = 78202, 
    questDeps = 76987, 
    rlabel = Gray(L['soa_03_rlabel']),
    rewards = {
        Achievement({id = 18645, criteria = 1}), 
        Toy({item = 206696}) 
    },
    pois = {POI({47974679})} 
}) 

function FangliHoot.getters:note()
    local note = L['soa_03_fangli_hoot_note_a']
    note = note .. ItemStatus(207956, 1, L['soa_03_fangli_hoot_note_b']) 
    note = note .. ItemStatus(207813, 1, L['soa_03_fangli_hoot_note_c']) 
    note = note .. ItemStatus(207816, 1, L['soa_03_fangli_hoot_note_d']) 
    return note .. '\n\n' .. L['soa_03_fangli_hoot_note_e']
end

val.nodes[26675389] = FangliHoot()

val.nodes[64605370] = SecretsOfAzeroth({
    label = L['soa_03_fangli_clue_label'],
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 77513, 
    questDeps = 78202, 
    requires = REQUIREMENT_TRICKED_OUT_THINKING_CAP,
    note = L['soa_03_fangli_clue'],
    rewards = {
        Achievement({id = 18646, criteria = 3}) 
    },
    pois = {
        POI({
            26605390, 09975650, 29206270, 39806440, 36207120, 44205840,
            38004920, 55204330, 64605370
        }), Path({
            26605390, 09975650, 29206270, 39806440, 36207120, 44205840,
            38004920, 55204330, 64605370
        })
    }
}) 


local Erugosa = Class('Erugosa', SecretsOfAzeroth, {
    label = '{npc:185556}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    playerHasItem = {
        207814, 
        207827 
    },
    rewards = {
        Item({item = 207956, count = 10}) 
    }
}) 

function Erugosa.getters:note()
    local note = L['soa_03_erugosa_note_a']
    note = note .. ItemStatus(198441, 5, L['soa_03_erugosa_note_b']) 
    note = note .. ItemStatus(201419, 5, L['soa_03_erugosa_note_c']) 
    note = note .. ItemStatus(205693, 5, L['soa_03_erugosa_note_d']) 
    return note
end

val.nodes[46514624] = Erugosa()

ohn.nodes[85182347] = SecretsOfAzeroth({
    label = '{npc:194152}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    note = L['soa_03_erugosa_note_b'],
    rewards = {
        Item({item = 198441, count = 5}) 
    }
}) 

val.nodes[28996516] = SecretsOfAzeroth({
    label = '{npc:196729}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    note = L['soa_03_erugosa_note_c'],
    rewards = {
        Item({item = 201419, count = 5}) 
    }
}) 

zar.nodes[54085666] = SecretsOfAzeroth({
    label = '{npc:204371}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    note = L['soa_03_erugosa_note_d'],
    rewards = {
        Item({item = 205693, count = 5}) 
    }
}) 

local Clinkyclick = Class('Clinkyclick', SecretsOfAzeroth, {
    label = '{npc:185548}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    playerHasItem = {
        207814, 
        207827 
    },
    rewards = {
        Item({item = 207814}) 
    }
}) 

function Clinkyclick.getters:note()
    local note = L['soa_03_clinkyclick_note_a']
    note = note .. ItemStatus(207956, 5, L['soa_03_clinkyclick_note_b']) 
    return note
end

val.nodes[42244866] = Clinkyclick()


local Gryffin = Class('Gryffin', SecretsOfAzeroth, {
    label = '{npc:197781}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    playerHasItem = {
        207813, 
        207827 
    },
    rewards = {
        Item({item = 207813}) 
    }
}) 

function Gryffin.getters:note()
    local note = L['soa_03_gryffin_note_a']
    note = note .. ItemStatus(207812, 1, L['soa_03_gryffin_note_b']) 
    return note
end

val.nodes[42474937] = Gryffin()

val.nodes[46109447] = SecretsOfAzeroth({
    label = '{npc:191451}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    playerHasItem = {
        207812, 
        207827 
    },
    note = L['soa_03_gryffin_note_b'],
    rewards = {
        Item({item = 207812, count = 1}) 
    }
}) 


val.nodes[39046182] = SecretsOfAzeroth({
    label = '{npc:198586}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = 78202, 
    questDeps = 76987, 
    playerHasItem = {
        207816, 
        207827 
    },
    note = L['soa_03_shakey_note_a'] .. '\n\n' ..
        format(L['soa_03_shakey_note_b'],
            C_CurrencyInfo.GetCoinTextureString(3464358)),
    rewards = {
        Item({item = 207816}) 
    }
}) 

val.nodes[47334110] = SecretsOfAzeroth({
    label = '{npc:192814}',
    rlabel = Gray(L['soa_03_rlabel']),
    quest = {
        77230, 
        78202 
    },
    questAny = true,
    playerHasItem = {
        207816, 
        207827 
    },
    note = format(L['soa_03_shakey_note_b'],
        C_CurrencyInfo.GetCoinTextureString(3464358)) .. '\n\n' ..
        L['soa_03_shakey_note_c'],
    pois = {POI({46944489})} 
}) 


val.nodes[48824783] = SecretsOfAzeroth({
    label = L['soa_04_locker_label'],
    note = L['soa_04_sazsel_note_a'],
    playerHasItem = {208130},
    questDeps = 77513, 
    quest = 77397,
    requires = ns.requirement.Item(208129), 
    rlabel = Gray(L['soa_04_rlabel']),
    rewards = {
        Item({item = 208130}) 
    }
}) 

val.nodes[62847284] = SecretsOfAzeroth({
    label = '{npc:208620}',
    note = L['soa_04_sazsel_note_a'] .. '\n\n' .. L['soa_04_sazsel_note_b'],
    requires = ns.requirement.Item(208130), 
    rlabel = Gray(L['soa_04_rlabel']),
    questDeps = 77513, 
    quest = {
        77277, 
        77521 
    },
    rewards = {
        Achievement({id = 18646, criteria = 4}) 
    }
}) 


tws.nodes[54572038] = SecretsOfAzeroth({
    label = '{item:208135}',
    rlabel = Gray(L['soa_05_rlabel']),
    note = L['soa_05_torch_of_pyrreth_note_a'] .. '\n\n' ..
        L['soa_05_torch_of_pyrreth_note_b'],
    quest = {
        77282, 
        78201 
    },
    questDeps = 77521, 
    playerHasItem = {208135}, 
    rewards = {
        Toy({item = 208092}) 
    },
    pois = {
        POI({57072559, quest = 77403}), 
        POI({57762382, quest = 77402}), 
        POI({56602030, quest = 77401}), 
        Path({54572038, 57072559, quest = 77403}), 
        Path({54572038, 57762382, quest = 77402}), 
        Path({54572038, 56602030, quest = 77401}) 
    }
}) 

tws.nodes[57072559] = SecretsOfAzeroth({
    label = L['soa_05_ancient_lever_label'],
    note = L['soa_05_ancient_lever_note_a'],
    quest = 77403,
    questDeps = 77521, 
    rlabel = Gray(L['soa_05_rlabel'])
}) 

tws.nodes[57762382] = SecretsOfAzeroth({
    label = L['soa_05_ancient_lever_label'],
    note = L['soa_05_ancient_lever_note_b'],
    quest = 77402,
    questDeps = 77521, 
    rlabel = Gray(L['soa_05_rlabel'])
}) 

tws.nodes[56602030] = SecretsOfAzeroth({
    label = L['soa_05_ancient_lever_label'],
    note = L['soa_05_ancient_lever_note_c'],
    quest = 77401,
    questDeps = 77521, 
    rlabel = Gray(L['soa_05_rlabel'])
}) 

val.nodes[58522363] = SecretsOfAzeroth({
    label = L['soa_05_enchanted_box_label'],
    rlabel = Gray(L['soa_05_rlabel']),
    note = L['soa_05_torch_of_pyrreth_note_c'],
    quest = {
        77263, 
        77522 
    },
    questDeps = 77521, 
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    rewards = {
        Achievement({id = 18646, criteria = 5}) 
    }
}) 


val.nodes[47964684] = SecretsOfAzeroth({
    label = '{npc:207696}',
    rlabel = Gray(L['soa_06_rlabel']),
    note = L['soa_06_unvieled_tablet_note_a'],
    quest = {
        77284, 
        77523 
    },
    questAny = true, 
    questDeps = 77522, 
    rewards = {
        Achievement({id = 18646, criteria = 6}), 
        Item({item = 208137}) 
    }
}) 

tas.nodes[78883244] = SecretsOfAzeroth({
    label = L['soa_06_unvieled_tablet_label'],
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    rlabel = Gray(L['soa_06_rlabel']),
    note = L['soa_06_unvieled_tablet_note_b'] .. '\n\n' ..
        L['soa_06_unvieled_tablet_note_c'],
    questDeps = 77522, 
    quest = {
        77286, 
        77523 
    },
    rewards = {
        Achievement({id = 18646, criteria = 6}), 
        Item({item = 208143}) 
    },
    pois = {
        POI({77903210}), 
        Path({77903210, 78883244}) 
    }
}) 


val.nodes[47464619] = SecretsOfAzeroth({
    label = '{npc:185562}',
    rlabel = Gray(L['soa_07_rlabel']),
    note = L['soa_07_brazier_note_a'],
    quest = 77689, 
    questDeps = 77523, 
    rewards = {
        Item({item = 208144}) 
    }
}) 

local Brazier = Class('Brazier', SecretsOfAzeroth, {
    label = L['soa_07_brazier_label'],
    note = L['soa_07_brazier_note_b'],
    rlabel = Gray(L['soa_07_rlabel']),
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    quest = {77405, 77406, 77407}, 
    questDeps = 77689 
}) 

ohn.nodes[32306800] = Brazier({
    pois = {POI({32676832})} 
}) 

ohn.nodes[31007080] = Brazier({
    pois = {POI({31737033})} 
}) 

ohn.nodes[35206570] = Brazier({
    pois = {POI({35246628})} 
}) 

ohn.nodes[39605890] = Brazier({
    questDeps = {
        77689, 
        77406, 
        77407, 
        77405 
    },
    quest = 77404, 
    pois = {POI({40355952})} 
}) 

ohn.nodes[39555886] = SecretsOfAzeroth({
    label = '{item:207730}',
    note = L['soa_07_idol_note'],
    rlabel = Gray(L['soa_07_rlabel']),
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    quest = {
        77304, 
        77306, 
        78200 
    },
    questAny = true,
    questDeps = 77404, 
    playerHasItem = {208145}, 
    pois = {POI({40355952})}, 
    rewards = {
        Achievement({id = 18645, criteria = 3}), 
        Transmog({item = 208150}), 
        Toy({item = 207730}) 
    }
}) 

local HiddenGem = Class('HiddenGem', SecretsOfAzeroth, {
    label = '{npc:208162}',
    requires = REQUIREMENT_IDOL_OF_OHNAHRA,
    rlabel = Gray(L['soa_07_rlabel']),
    questDeps = 77304, 
    quest = {
        76456, 
        77524 
    },
    questAny = true,
    rewards = {
        Achievement({id = 18646, criteria = 7}) 
    }
}) 

val.nodes[49105140] = HiddenGem()
val.nodes[45705930] = HiddenGem()
val.nodes[55206460] = HiddenGem()


val.nodes[47314823] = SecretsOfAzeroth({
    label = '{npc:206864}',
    note = L['soa_08_kathos_note'],
    questDeps = 77524, 
    quest = 77854, 
    rlabel = Gray(L['soa_08_rlabel']),
    rewards = {
        Achievement({id = 18646, criteria = 8}) 
    }
}) 

local TimeLostFragment = Class('TimeLostFragment', SecretsOfAzeroth, {
    label = '{item:208191}',
    rlabel = Gray(L['soa_08_rlabel']),
    note = L['soa_08_time_lost_fragment_note'],
    requires = REQUIREMENT_IDOL_OF_OHNAHRA,
    quest = 77421, 
    questDeps = 77854, 
    rewards = {
        Achievement({id = 18646, criteria = 8}), 
        Item({item = 208146}) 
    }
}) 

tha.nodes[58517843] = TimeLostFragment({
    location = L['soa_08_tl_fragment_location_a']
})
tha.nodes[58797824] = TimeLostFragment({
    location = L['soa_08_tl_fragment_location_b']
})
tha.nodes[59307882] = TimeLostFragment({
    location = L['soa_08_tl_fragment_location_c']
})


val.nodes[47964685] = SecretsOfAzeroth({
    label = '{npc:207696}',
    rlabel = Gray(L['soa_09_rlabel']),
    note = L['soa_09_bobby_note'],
    quest = {
        77653, 
        77576 
    },
    questAny = true, 
    questDeps = 76508, 
    rewards = {
        Achievement({id = 18646, criteria = 9}) 
    },
    pois = {POI({36195194})} 
}) 

ohn.nodes[63385694] = SecretsOfAzeroth({
    label = L['soa_09_hastily_scrawled_stone_label'],
    note = L['soa_09_hastily_scrawled_stone_note'],
    rlabel = Gray(L['soa_09_rlabel']),
    quest = {
        77822, 
        77576 
    },
    questAny = true
}) 

ohn.nodes[63005737] = SecretsOfAzeroth({
    label = L['soa_09_ancient_key_mold_label'],
    note = L['soa_09_ancient_key_mold_note'],
    rlabel = Gray(L['soa_09_rlabel']),
    quest = {
        77822, 
        77576 
    },
    questAny = true
}) 


val.nodes[47954684] = SecretsOfAzeroth({
    label = '{npc:207696}',
    note = L['soa_10_tyrs_titan_key_note'],
    rlabel = Gray(L['soa_10_rlabel']),
    quest = {
        77829, 
        77893, 
        77577 
    },
    questAny = true, 
    questDeps = 77576, 
    rewards = {
        Achievement({id = 18646, criteria = 10}), 
        Item({item = 208829}) 
    },
    pois = {POI({36195194})} 
}) 

tws.nodes[48144653] = SecretsOfAzeroth({
    label = '{item:208835}',
    requires = REQUIREMENT_IDOL_OF_OHNAHRA,
    note = L['soa_10_rose_gold_dust_note'],
    rlabel = Gray(L['soa_10_rlabel']),
    quest = {
        70513, 
        77831 
    },
    questAny = true,
    questDeps = 77893,
    pois = {POI({36195194})} 
}) 

tws.nodes[38834307] = SecretsOfAzeroth({
    label = '{item:208836}',
    note = L['soa_10_igneous_flux_note'],
    rlabel = Gray(L['soa_10_rlabel']),
    quest = 77831, 
    questDeps = 77893, 
    pois = {POI({21107687, 22947842, 37714381})} 
}) 

tws.nodes[24516074] = SecretsOfAzeroth({
    label = '{npc:210837}',
    requires = {
        REQUIREMENT_TORCH_OF_PYRRETH, 
        ns.requirement.Item(208836, 8), 
        ns.requirement.Item(208835, 50) 
    },
    note = L['soa_10_weaponsmith_koref_note'],
    rlabel = Gray(L['soa_10_rlabel']),
    questDeps = 77893,
    quest = {
        77831, 
        77577 
    },
    rewards = {
        Item({item = 208831}) 
    }
}) 


val.nodes[47324823] = SecretsOfAzeroth({
    label = '{npc:206864}',
    note = L['soa_11_kathos_note'],
    questDeps = 77577, 
    quest = 78008, 
    rlabel = Gray(L['soa_11_rlabel']),
    rewards = {
        Achievement({id = 18646, criteria = 11}) 
    }
}) 

ohn.nodes[63414138] = SecretsOfAzeroth({
    label = '{npc:195543}',
    note = L['soa_11_sansok_khan_note'],
    questDeps = 78008, 
    quest = 77578,
    playerHasItem = {209061},
    rlabel = Gray(L['soa_11_rlabel']),
    rewards = {
        Item({item = 209061}) 
    }
}) 

ohn.nodes[81335930] = SecretsOfAzeroth({
    label = '{npc:191391}',
    note = L['soa_11_jhara_note'],
    questDeps = 78008, 
    quest = 77578,
    playerHasItem = {208857},
    rlabel = Gray(L['soa_11_rlabel_optional']),
    rewards = {
        Item({item = 208857}) 
    },
    fgroup = 'PathOfIshtar',
    pois = {Path({81335930, 83884849, 78638334, 60726349, 31617167, 43404800})}
}) 

local BurialMarker = Class('BurialMarker', SecretsOfAzeroth, {
    requires = ns.requirement.Item(208857), 
    rlabel = Gray(L['soa_11_rlabel_optional']),
    fgroup = 'PathOfIshtar',
    questAny = true
})

ohn.nodes[83884849] = BurialMarker({
    label = L['soa_11_marker_1_label'],
    questDeps = 78008, 
    quest = {
        78025, 
        77578 
    }
}) 

ohn.nodes[78638334] = BurialMarker({
    label = L['soa_11_marker_2_label'],
    note = L['in_small_cave'],
    questDeps = 78025, 
    quest = {
        78026, 
        77578 
    }
}) 

ohn.nodes[60726349] = BurialMarker({
    label = L['soa_11_marker_3_label'],
    questDeps = 78026, 
    quest = {
        78027, 
        77578 
    }
}) 

ohn.nodes[31617167] = BurialMarker({
    label = L['soa_11_marker_4_label'],
    note = L['soa_11_marker_4_note'],
    questDeps = 78027, 
    quest = {
        78028, 
        77578 
    }
}) 

ohn.nodes[43404800] = BurialMarker({
    label = L['soa_11_marker_5_label'],
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    note = L['soa_11_marker_5_note'],
    questDeps = 78028, 
    quest = {
        78037, 
        78029, 
        77578 
    }
}) 

ohn.nodes[42655099] = SecretsOfAzeroth({
    label = '{item:209061}',
    note = L['soa_11_burial_banner_note'],
    questDeps = 78008, 
    quest = 77578,
    rlabel = Gray(L['soa_11_rlabel']),
    rewards = {
        Achievement({id = 18646, criteria = 11}) 
    },
    pois = {POI({43614809})}
}) 


val.nodes[47954685] = SecretsOfAzeroth({
    label = '{npc:207696}',
    note = L['soa_12_bobby_note'],
    rlabel = Gray(L['soa_12_rlabel']),
    quest = {
        77897, 
        77895, 
        77579 
    },
    questAny = true, 
    questDeps = 77578, 
    rewards = {
        Achievement({id = 18646, criteria = 12}), 
        Item({item = 208888}) 
    }
}) 

local AncientTome = Class('AncientTome', SecretsOfAzeroth, {
    label = '{npc:115419}',
    note = L['soa_12_ancient_tome_note']
})

kar.nodes[32294921] = AncientTome({quest = 78050, questDeps = 77895})

kar.nodes[36523717] = AncientTome({quest = 78051, questDeps = 78050})

kar.nodes[47336449] = AncientTome({quest = 78052, questDeps = 78051})

kar.nodes[33265118] = AncientTome({
    quest = 77908,
    questDeps = 78052,
    rewards = {
        Item({item = 208889}) 
    }
})


val.nodes[47964686] = SecretsOfAzeroth({
    label = '{npc:207696}',
    note = L['soa_13_bobby_note'],
    rlabel = Gray(L['soa_13_rlabel']),
    quest = {
        77928, 
        77916 
    },
    questAny = true, 
    questDeps = 77579, 
    rewards = {
        Achievement({id = 18646, criteria = 13}) 
    }
}) 

val.nodes[44186035] = SecretsOfAzeroth({
    label = L['soa_13_great_place_a_label'],
    note = L['soa_13_great_place_a_note'],
    quest = 78053, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel'])
}) 

val.nodes[73955753] = SecretsOfAzeroth({
    label = L['soa_13_great_place_b_label'],
    note = L['soa_13_great_place_b_note'],
    quest = 78054, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel'])
}) 

val.nodes[53042849] = SecretsOfAzeroth({
    label = L['soa_13_great_place_c_label'],
    note = L['soa_13_great_place_c_note'],
    quest = 78055, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel'])
}) 

val.nodes[37643715] = SecretsOfAzeroth({
    label = L['soa_13_great_place_d_label'],
    note = L['soa_13_great_place_d_note'],
    quest = 78056, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel'])
}) 

val.nodes[31637023] = SecretsOfAzeroth({
    label = L['soa_13_great_place_e_label'],
    note = L['soa_13_great_place_e_note'],
    quest = 78057, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel'])
}) 

val.nodes[46004140] = SecretsOfAzeroth({
    label = L['soa_13_great_place_f_label'],
    note = L['soa_13_great_place_f_note'],
    quest = 78058, 
    questDeps = 77916, 
    rlabel = Gray(L['soa_13_rlabel']),
    pois = {POI({46944490})} 
}) 


val.nodes[47464618] = SecretsOfAzeroth({
    label = '{npc:185562}',
    rlabel = Gray(L['soa_14_rlabel']),
    note = L['soa_14_tithris_note'],
    quest = {
        77951, 
        77953 
    },
    questAny = true,
    questDeps = 77580, 
    rewards = {
        Item({item = 208942}) 
    }
}) 

tha.nodes[50208100] = SecretsOfAzeroth({
    label = format(L['soa_14_tablet_label'], 1),
    rlabel = Gray(L['soa_14_rlabel']),
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    location = L['in_small_cave'],
    quest = 78108, 
    questDeps = 77953, 
    note = L['soa_14_tablet_note'],
    pois = {
        POI({49507970}), 
        Path({50208100, 49507970}) 
    }
}) 

tha.nodes[49507970] = SecretsOfAzeroth({
    label = format(L['soa_14_buried_object_label'], 1),
    rlabel = Gray(L['soa_14_rlabel']),
    note = L['soa_14_tablet_note'],
    quest = {
        77954, 
        77520 
    },
    questDeps = 78108, 
    pois = {
        POI({50208100}), 
        Path({49507970, 50208100}) 
    },
    playerHasItem = {209795, 208944},
    rewards = {
        Item({item = 209795}) 
    }
}) 

tha.nodes[46607760] = SecretsOfAzeroth({
    label = format(L['soa_14_tablet_label'], 2),
    rlabel = Gray(L['soa_14_rlabel']),
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    location = L['in_small_cave'],
    quest = 78109, 
    questDeps = 77951, 
    note = L['soa_14_tablet_note'],
    pois = {
        POI({45907970}), 
        Path({46607760, 45907970}) 
    }
}) 

tha.nodes[45907970] = SecretsOfAzeroth({
    label = format(L['soa_14_buried_object_label'], 2),
    rlabel = Gray(L['soa_14_rlabel']),
    note = L['soa_14_tablet_note'],
    quest = {
        77954, 
        77520 
    },
    questDeps = {78109}, 
    pois = {
        POI({46607760}), 
        Path({45907970, 46607760}) 
    },
    playerHasItem = {209797, 208944},
    rewards = {
        Item({item = 209797}) 
    }
}) 

tha.nodes[48707640] = SecretsOfAzeroth({
    label = format(L['soa_14_tablet_label'], 3),
    rlabel = Gray(L['soa_14_rlabel']),
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    location = L['in_small_cave'],
    quest = 78111, 
    questDeps = 77951, 
    note = L['soa_14_tablet_note'],
    pois = {
        POI({50207800}), 
        Path({48707640, 50207800}) 
    }
}) 

tha.nodes[50207800] = SecretsOfAzeroth({
    label = format(L['soa_14_buried_object_label'], 3),
    rlabel = Gray(L['soa_14_rlabel']),
    note = L['soa_14_tablet_note'],
    quest = {
        77954, 
        77520 
    },
    questDeps = {78111}, 
    pois = {
        POI({48707640}), 
        Path({50207800, 48707640}) 
    },
    playerHasItem = {209799, 208944},
    rewards = {
        Item({item = 209799}) 
    }
}) 

val.nodes[45334823] = SecretsOfAzeroth({
    label = '{npc:206864}',
    rlabel = Gray(L['soa_15_rlabel']),
    note = L['soa_15_kathos_note'],
    quest = {
        77959, 
        77957 
    },
    questAny = true,
    questDeps = 77520, 
    rewards = {
        Item({item = 208958}) 
    }
}) 

local TyrholdStatue = Class('TyrholdStatue', SecretsOfAzeroth, {
    label = L['soa_15_tyrhold_statue_label'],
    rlabel = Gray(L['soa_15_rlabel']),
    note = L['soa_15_tyrhold_statue_note'],
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    questDeps = 77959 
}) 

tha.nodes[59906100] = TyrholdStatue({quest = 77964})
tha.nodes[57106440] = TyrholdStatue({quest = 77960})
tha.nodes[57106290] = TyrholdStatue({quest = 77961})
tha.nodes[57906180] = TyrholdStatue({quest = 77962})
tha.nodes[57906050] = TyrholdStatue({quest = 77963})
tha.nodes[58005690] = TyrholdStatue({quest = 77965})
tha.nodes[57905600] = TyrholdStatue({quest = 77966})
tha.nodes[59805640] = TyrholdStatue({quest = 77967})

tha.nodes[61205870] = SecretsOfAzeroth({
    label = L['soa_15_tyrhold_forge_label'],
    rlabel = Gray(L['soa_15_rlabel']),
    note = L['soa_15_tyrhold_forge_note'],
    questDeps = 77974, 
    quest = 77975
}) 

tha.nodes[59836226] = SecretsOfAzeroth({
    label = '{item:208970}',
    location = format(L['soa_15_broken_urn_location'], 1),
    note = format(L['soa_15_broken_urn_note'], 208970),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77970, 
    playerHasItem = {
        208970, 
        208969 
    },
    rewards = {
        Item({item = 208970}) 
    }
}) 

tha.nodes[59945468] = SecretsOfAzeroth({
    label = '{item:208971}',
    location = format(L['soa_15_broken_urn_location'], 1),
    note = format(L['soa_15_broken_urn_note'], 208971),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77970, 
    playerHasItem = {
        208971, 
        208969 
    },
    rewards = {
        Item({item = 208971}) 
    }
}) 

tha.nodes[59686263] = SecretsOfAzeroth({
    label = '{item:208973}',
    location = format(L['soa_15_broken_urn_location'], 3),
    note = format(L['soa_15_broken_urn_note'], 208973),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77971, 
    playerHasItem = {208973},
    rewards = {
        Item({item = 208973}) 
    }
}) 

tha.nodes[59725486] = SecretsOfAzeroth({
    label = '{item:208960}',
    location = format(L['soa_15_broken_urn_location'], 3),
    note = format(L['soa_15_broken_urn_note'], 208960),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77968, 
    playerHasItem = {208960},
    rewards = {
        Item({item = 208960}) 
    }
}) 

tha.nodes[61655508] = SecretsOfAzeroth({
    label = '{item:208966}',
    location = format(L['soa_15_broken_urn_location'], 5),
    note = format(L['soa_15_broken_urn_note'], 208966),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77969, 
    playerHasItem = {
        208966, 
        208965 
    },
    rewards = {
        Item({item = 208966}) 
    }
}) 

tha.nodes[61966192] = SecretsOfAzeroth({
    label = '{item:208967}',
    location = format(L['soa_15_broken_urn_location'], 5),
    note = format(L['soa_15_broken_urn_note'], 208967),
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975, 
    quest = 77969, 
    playerHasItem = {
        208967, 
        208965 
    },
    rewards = {
        Item({item = 208967}) 
    }
}) 

local TitanPowerRelay = Class('TitanPowerRelay', SecretsOfAzeroth, {
    label = L['soa_15_titan_power_relay_label'],
    rlabel = Gray(L['soa_15_rlabel']),
    questDeps = 77975 
})

tha.nodes[59335688] = TitanPowerRelay({
    quest = 77968, 
    note = format(L['soa_15_tpr_note'], 208960) 
}) 

tha.nodes[59536058] = TitanPowerRelay({
    quest = 77970, 
    note = format(L['soa_15_tpr_note'], 208969) 
}) 

tha.nodes[61036235] = TitanPowerRelay({
    quest = 77971, 
    note = format(L['soa_15_tpr_note'], 208973) 
}) 

tha.nodes[61045504] = TitanPowerRelay({
    quest = 77969, 
    note = format(L['soa_15_tpr_note'], 208965) 
}) 

tha.nodes[60165874] = SecretsOfAzeroth({
    label = L['soa_15_orb_label'],
    location = L['soa_15_orb_location'],
    rlabel = Gray(L['soa_15_rlabel']),
    quest = {
        77977, 
        77308 
    },
    questDeps = 77973, 
    note = L['soa_15_orb_note'],
    rewards = {
        Achievement({id = 18646, criteria = 15}), 
        Mount({item = 208152, id = 1794}) 
    }
}) 


local MJJ_PARTS = {
    [1] = {
        coordinates = 59187842,
        item = 208984, 
        map = cst, 
        note = L['soa_mjj_part1_note'],
        parentMapID = 13, 
        requires = REQUIREMENT_TORCH_OF_PYRRETH
    },
    [2] = {
        coordinates = 49982594,
        item = 209781, 
        map = fel, 
        note = L['soa_mjj_part2_note'],
        parentMapID = 12 
    },
    [3] = { 
        coordinates = 54825217,
        item = 209055, 
        map = bla, 
        note = L['soa_mjj_part3_note'],
        parentMapID = 13, 
        requires = REQUIREMENT_TORCH_OF_PYRRETH
    }
}

local MJJ_List = Class('MJJ_List', ns.node.Collectible, {
    label = '{item:210022}',
    icon = 'peg_bl',
    scale = 2.0,
    group = ns.groups.SECRETS_OF_AZEROTH,
    rewards = {Mount({id = 1813, item = 210022})}, 
    pois = {POI({36466204})} 
}) 

function MJJ_List.getters:note()
    local note = L['soa_mjj_list_note'] .. '\n'
    for num, part in ipairs(MJJ_PARTS) do
        local mName = C_Map.GetMapInfo(part.map.id).name
        local pName = C_Map.GetMapInfo(part.parentMapID).name
        local done = ItemStatus(part.item, num)
        note = note ..
                   format('\n%s {item:%d} %s (%s)', done, part.item, mName,
                pName)
    end
    return note
end

val.nodes[87002500] = MJJ_List()

for num, part in ipairs(MJJ_PARTS) do
    part.map.nodes[part.coordinates] = SecretsOfAzeroth({
        label = format('{item:%d}', part.item),
        rlabel = Gray(format('(%d/3)', num)),
        note = part.note,
        rewards = {Item({item = part.item})},
        playerHasItem = {part.item},
        requires = {part.requires} or nil,
        parent = {id = part.parentMapID, note = part.note},
        IsCompleted = function(self)
            if ns.PlayerHasItem(part.item) then return true end
            if select(11, C_MountJournal.GetMountInfoByID(1813)) then
                return true
            end
            return ns.node.Node.IsCompleted(self)
        end
    })
end


local BURIED_SATCHELS = {
    [1] = {
        coordinates = 55245943,
        location = L['bs_epl_location'],
        map = epl, 
        parentMapID = 13, 
        quest = 77289
    },
    [2] = {
        coordinates = 42214805,
        location = L['bs_fel_location'],
        map = fel, 
        parentMapID = 12, 
        quest = 77288
    },
    [3] = {
        coordinates = 42753063,
        location = L['bs_tho_location'],
        map = tho, 
        parentMapID = 12, 
        pois = {POI({44003730})},
        quest = 77291
    },
    [4] = {
        coordinates = 35314895,
        location = L['bs_smv_location'],
        map = smv, 
        parentMapID = 572, 
        quest = 77292
    },
    [5] = {
        coordinates = 26246854,
        location = L['bs_net_location'],
        map = net, 
        parentMapID = 101, 
        quest = 77290,
        requires = REQUIREMENT_TORCH_OF_PYRRETH
    },
    [6] = {
        coordinates = 56812143,
        location = L['bs_vfw_location'],
        map = vfw, 
        parentMapID = 424, 
        quest = 77293
    },
    [7] = {
        coordinates = 25207140,
        location = L['bs_tas_location'],
        map = tas, 
        parentMapID = 1978, 
        quest = 77296,
        requires = REQUIREMENT_TORCH_OF_PYRRETH
    },
    [8] = {
        coordinates = 63907260,
        location = format(L['bs_dbt_location'], L['bs_emerald_dragonshrine']),
        map = dbt, 
        parentMapID = 113, 
        quest = 77294
    },
    [9] = {
        coordinates = 46055068,
        location = L['bs_bar_location'],
        map = bar, 
        parentMapID = 12, 
        quest = 77297
    },
    [10] = {
        coordinates = 64675545,
        location = L['bs_bar_location'],
        map = bla, 
        parentMapID = 13, 
        quest = 77298,
        requires = REQUIREMENT_TORCH_OF_PYRRETH
    },
    [11] = {
        coordinates = 57902636,
        location = L['bs_nag_location'],
        map = nag, 
        parentMapID = 101, 
        quest = 77299
    },
    [12] = {
        map = gri, 
        parentMapID = 113, 
        quest = 77300,
        factionData = {
            alliance = {
                npc = 27414, 
                coordinates = 36803570,
                pois = {POI({20208130})}

            },
            horde = {
                npc = 27425, 
                coordinates = 35103470,
                pois = {POI({10807490})}
            }
        }
    },
    [13] = {
        coordinates = 53358750,
        location = L['bs_hmt_location'],
        map = hmt, 
        parentMapID = 619, 
        quest = 78208
    },
    [14] = {
        coordinates = 73203959,
        location = format(L['bs_dbt_location'], L['bs_bronze_dragonshrine']),
        map = dbt, 
        parentMapID = 113, 
        quest = 77302
    },
    [15] = {
        coordinates = 38715496,
        location = L['bs_tli_location'],
        map = tli, 
        parentMapID = 424, 
        quest = 77301
    },
    [16] = {
        coordinates = 68797338,
        location = L['bs_wpl_location'],
        map = wpl, 
        parentMapID = 13, 
        quest = 78207
    },
    [17] = {
        coordinates = 74568613,
        location = L['bs_tir_location'],
        map = tir, 
        parentMapID = 876, 
        quest = 77295
    }
}


local BuriedSatchelList = Class('BuriedSatchelList', SecretsOfAzeroth, {
    label = '{item:208142}',
    requires = REQUIREMENT_TORCH_OF_PYRRETH,
    icon = 'peg_rd',
    sublabel = L['buried_satchel_sublabel'],
    rlabel = Gray('(' .. #BURIED_SATCHELS .. ')'),
    rewards = {
        Achievement({id = 18644, criteria = {qty = true, id = 1}}), 
        Pet({npc = 208643, id = 4263}) 
    }
}) 

function BuriedSatchelList.getters:note()
    local note = L['buried_satchel_note'] .. '\n'
    for num, satchel in ipairs(BURIED_SATCHELS) do
        local mName = C_Map.GetMapInfo(satchel.map.id).name
        local pName = C_Map.GetMapInfo(satchel.parentMapID).name
        local qDone = QuestStatus(satchel.quest, num, false)
        note = note .. format('%s %s (%s)', qDone, mName, pName)
    end
    return note
end

function BuriedSatchelList.getters:quest()
    local questIDs = {}
    for _, satchel in ipairs(BURIED_SATCHELS) do
        table.insert(questIDs, satchel.quest)
    end
    return questIDs
end

val.nodes[87002100] = BuriedSatchelList()


local BuriedSatchel = Class('BuriedSatchel', SecretsOfAzeroth, {
    label = '{item:208142}',
    note = L['buried_satchel_note'],
    rewards = {
        Achievement({id = 18644, criteria = {qty = true, id = 1}}), 
        Pet({npc = 208643, id = 4263}) 
    }
}) 

for num, satchel in ipairs(BURIED_SATCHELS) do
    if num ~= 12 then
        satchel.map.nodes[satchel.coordinates] = BuriedSatchel({
            location = satchel.location,
            quest = satchel.quest,
            rlabel = Gray(format('(%d/%d)', num, #BURIED_SATCHELS)),
            requires = satchel.requires or nil,
            pois = satchel.pois or nil,
            parent = {id = satchel.parentMapID}
        })
    end
end

local GH_A = BURIED_SATCHELS[12].factionData.alliance
gri.nodes[GH_A.coordinates] = BuriedSatchel({
    faction = 'Alliance',
    location = format(L['bs_gri_location'], GH_A.npc),
    pois = GH_A.pois,
    quest = BURIED_SATCHELS[12].quest,
    rlabel = Gray(format('(%d/%d)', 12, #BURIED_SATCHELS)),
    parent = BURIED_SATCHELS[12].parentMapID
}) 

local GH_H = BURIED_SATCHELS[12].factionData.horde
gri.nodes[GH_H.coordinates] = BuriedSatchel({
    faction = 'Horde',
    location = format(L['bs_gri_location'], GH_H.npc),
    pois = GH_H.pois,
    quest = BURIED_SATCHELS[12].quest,
    rlabel = Gray(format('(%d/%d)', 12, #BURIED_SATCHELS)),
    parent = BURIED_SATCHELS[12].parentMapID
}) 
