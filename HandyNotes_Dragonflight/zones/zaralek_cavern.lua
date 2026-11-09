local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local PetBattle = ns.node.PetBattle
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Vendor = ns.node.Vendor

local AncientStone = ns.node.AncientStone
local Dragonglyph = ns.node.Dragonglyph
local PT = ns.node.ProfessionTreasures
local ElusiveCreature = ns.node.ElusiveCreature
local WarSupply = ns.node.WarSupply

local Achievement = ns.reward.Achievement
local Currency = ns.reward.Currency
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Recipe = ns.reward.Recipe
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI

local ItemStatus = ns.tooltip.ItemStatus

local DC = ns.DRAGON_CUSTOMIZATIONS


local map = Map({id = 2133, settings = true})

local deepflayerNest = Map({id = 2184, settings = false}) 





map.nodes[56247389] = RareElite({
    id = 203515,
    vignette = 5643,
    quest = 75284,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 17783, criteria = 59188}), 
        Achievement({id = 18100, criteria = 59491}), 
        Transmog({item = 205309, slot = L['mail']}), 
        Transmog({item = 205318, slot = L['plate']}), 
        DC.WindingSlitherdrake.PlatedBrow, 
        Spacer(), Section(L['shared_drops']), Item({item = 200071}) 
    },
    pois = {POI({56937305})} 
}) 

map.nodes[48367509] = RareElite({
    id = 203468,
    vignette = 5640,
    quest = 75270,
    rewards = {
        Achievement({id = 17783, criteria = 59185}), 
        Achievement({id = 18100, criteria = 59492}), 
        Transmog({item = 205295, slot = L['cloth']}), 
        Transmog({item = 205306, slot = L['mail']}), 
        Pet({item = 205154, id = 3548}), 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    }
}) 

map.nodes[41518613] = RareElite({
    id = 203621,
    vignette = 5652,
    quest = 75325,
    note = L['brulsef_the_stronk_note'],
    rewards = {
        Achievement({id = 17783, criteria = 59202}), 
        Achievement({id = 18100, criteria = 59493}), 
        Transmog({item = 205313, slot = L['mail']}), 
        Transmog({item = 205320, slot = L['plate']}), 
        Pet({item = 205114, id = 3533}), 
        Recipe({item = 204847, profession = 185}) 
    }
}) 

map.nodes[48372384] = RareElite({
    id = 204093,
    vignette = 5674,
    quest = 75475,
    rewards = {
        Achievement({id = 17783, criteria = 59212}), 
        Achievement({id = 18100, criteria = 59494}), 
        Transmog({item = 205315, slot = L['plate']}), 
        Transmog({item = 205332, slot = L['1h_mace']}), 
        DC.RenewedProtoDrake.ShortSpikedCrest, 
        Spacer(), Section(L['shared_drops']), Item({item = 200071}) 
    }
}) 

map.nodes[31805061] = RareElite({
    id = 203664,
    vignette = 5663,
    quest = 75361,
    rewards = {
        Achievement({id = 17783, criteria = 59209}), 
        Achievement({id = 18100, criteria = 59495}), 
        Transmog({item = 205293, slot = L['cloth']}), 
        DC.WindingSlitherdrake.LargeFinnedThroat
    }
}) 

map.nodes[36324481] = RareElite({
    id = 203660,
    vignette = 5661,
    quest = 75357,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 17783, criteria = 59207}), 
        Achievement({id = 18100, criteria = 59496}), 
        Transmog({item = 205303, slot = L['leather']}), 
        DC.HighlandDrake.SpikedHead
    },
    pois = {POI({35924400})} 
}) 

map.nodes[41921857] = RareElite({
    id = 203592,
    vignette = 5645,
    quest = 75295,
    rewards = {
        Achievement({id = 17783, criteria = 59190}), 
        Achievement({id = 18100, criteria = 59497}), 
        Transmog({item = 205321, slot = L['plate']}), 
        Transmog({item = 205291, slot = L['cloak']}), 
        Transmog({item = 205331, slot = L['1h_axe']}), 
        DC.WindingSlitherdrake.CurledHorns, 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    },
    pois = {POI({42491885})} 
}) 

map.nodes[68734593] = RareElite({
    id = 203477,
    vignette = 5641,
    quest = 75273,
    rewards = {
        Achievement({id = 17783, criteria = 59186}), 
        Achievement({id = 18100, criteria = 59498}), 
        Transmog({item = 205296, slot = L['cloth']}), 
        Transmog({item = 205317, slot = L['plate']}), 
        DC.WindingSlitherdrake.LongChinHorn
    }
}) 

map.nodes[45673327] = RareElite({
    id = 203627,
    vignette = 5654,
    quest = 75335,
    rewards = {
        Achievement({id = 17783, criteria = 59200}), 
        Achievement({id = 18100, criteria = 59499}), 
        Transmog({item = 205297, slot = L['cloth']}), 
        Toy({item = 205796}), 
        DC.WindingSlitherdrake.WhiteHorns
    }
}) 

map.nodes[28515115] = RareElite({
    id = 203646,
    vignette = 5660,
    quest = 75352,
    rewards = {
        Achievement({id = 17783, criteria = 59206}), 
        Achievement({id = 18100, criteria = 59500}), 
        Transmog({item = 205299, slot = L['cloth']}), 
        Transmog({item = 205304, slot = L['leather']}), 
        Toy({item = 205419}), 
        DC.WindingSlitherdrake.Ears 
    }
}) 

map.nodes[42226524] = RareElite({
    id = 203625,
    vignette = 5653,
    quest = 75333,
    rewards = {
        Achievement({id = 17783, criteria = 59199}), 
        Achievement({id = 18100, criteria = 59501}), 
        Transmog({item = 205298, slot = L['cloth']}), 
        Transmog({item = 205292, slot = L['cloak']}), 
        Mount({item = 205203, id = 1732}), 
        DC.WindingSlitherdrake.SmallFinnedTail, 
        Pet({item = 205147, id = 3541}) 
    }
}) 

map.nodes[59593949] = RareElite({
    id = 203466,
    vignette = 5639,
    quest = 75268,
    rewards = {
        Achievement({id = 17783, criteria = 59184}), 
        Achievement({id = 18100, criteria = 59502}), 
        Transmog({item = 205310, slot = L['mail']}), 
        Transmog({item = 205319, slot = L['plate']}), 
        DC.WindingSlitherdrake.HeavyScales, 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    }
}) 

map.nodes[54074162] = RareElite({
    id = 203618,
    vignette = 5651,
    quest = 75321,
    rewards = {
        Achievement({id = 17783, criteria = 59198}), 
        Achievement({id = 18100, criteria = 59503}), 
        Transmog({item = 205308, slot = L['mail']}), 
        Item({item = 205686}) 
    }
}) 

map.nodes[65435587] = RareElite({
    id = 203462,
    vignette = 5638,
    quest = 75266,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 17783, criteria = 59183}), 
        Achievement({id = 18100, criteria = 59504}), 
        Transmog({item = 205323, slot = L['leather']}), 
        Transmog({item = 205307, slot = L['mail']}), 
        Pet({item = 205152, id = 3546}), 
        DC.CliffsideWylderdrake.SpikedClubTail, 
        Item({item = 206021, note = '{item:205151}'}) 
    },
    pois = {POI({64785550})} 
}) 

map.nodes[40753817] = RareElite({
    id = 200111,
    vignette = 5656,
    quest = 75339,
    rewards = {
        Achievement({id = 17783, criteria = 59203}), 
        Achievement({id = 18100, criteria = 59505}), 
        Transmog({item = 205300, slot = L['leather']}), 
        Transmog({item = 205311, slot = L['mail']}), 
        DC.WindingSlitherdrake.ImpalerHorns, 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    }
}) 

map.nodes[55841899] = RareElite({
    id = 203521,
    vignette = 5644,
    quest = 75291,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 17783, criteria = 59189}), 
        Achievement({id = 18100, criteria = 59506}), 
        Transmog({item = 205322, slot = L['leather']}), 
        DC.WindingSlitherdrake.ClusterHorns, 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    },
    pois = {POI({52921886})} 
}) 

map.nodes[36205300] = RareElite({
    id = 203643,
    vignette = 5659,
    quest = 75348,
    rewards = {
        Achievement({id = 17783, criteria = 59205}), 
        Achievement({id = 18100, criteria = 59507}), 
        Transmog({item = 205294, slot = L['cloth']}), 
        Transmog({item = 205301, slot = L['leather']}), 
        DC.WindingSlitherdrake.CurledCheekHorn 
    }
}) 

map.nodes[53106421] = RareElite({
    id = 203480,
    vignette = 5642,
    quest = 75275,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 17783, criteria = 59187}), 
        Achievement({id = 18100, criteria = 59508}), 
        Transmog({item = 205305, slot = L['leather']}), 
        Transmog({item = 205290, slot = L['cloak']}), 
        Transmog({item = 205326, slot = L['dagger']}), 
        DC.WindingSlitherdrake.HairyCrest, 
        Spacer(), Section(L['shared_drops']), Item({item = 192055}) 
    },
    pois = {POI({54556605})} 
}) 

map.nodes[38424650] = RareElite({
    id = 203662,
    vignette = 5662,
    quest = 75359,
    rewards = {
        Achievement({id = 17783, criteria = 59208}), 
        Achievement({id = 18100, criteria = 59509}), 
        Transmog({item = 205312, slot = L['mail']}), 
        Transmog({item = 205314, slot = L['plate']}), 
        Transmog({item = 205328, slot = L['2h_sword']}), 
        DC.WindingSlitherdrake.AntlerHorns, 
        Item({item = 199906}) 
    }
}) 

map.nodes[57766910] = RareElite({
    id = 203593,
    vignette = 5646,
    quest = 75297,
    rewards = {
        Achievement({id = 17783, criteria = 59191}), 
        Achievement({id = 18100, criteria = 59510}), 
        Transmog({item = 205324, slot = L['cloth']}), 
        Transmog({item = 205302, slot = L['leather']}), 
        Transmog({item = 205325, slot = L['shield']}), 
        Pet({item = 205159, id = 3551}) 
    }
}) 

map.nodes[38867151] = RareElite({
    id = 201029,
    vignette = 5664,
    quest = 75365,
    rewards = {
        Achievement({id = 17783, criteria = 59210}), 
        Achievement({id = 18100, criteria = 59511}), 
        Transmog({item = 205316, slot = L['plate']}), 
        Transmog({item = 205327, slot = L['dagger']}), 
        DC.WindingSlitherdrake.SplitJawHorns
    }
}) 


map.nodes[36694883] = Treasure({
    quest = 73697,
    note = L['ancient_zaqali_chest_note'],
    rewards = {
        Achievement({id = 17786, criteria = 59222}) 
    },
    pois = {POI({35684877, 36374597, 36444822, 42334547, 41135062})} 
}) 

map.nodes[28544791] = Treasure({
    quest = 72986,
    requires = ns.requirement.Item(15138),
    note = L['blazing_shadowflame_chest_note'],
    rewards = {
        Achievement({id = 17786, criteria = 59220}), 
        Toy({item = 205418}) 
    }
}) 

map.nodes[42976040] = Treasure({
    quest = 75231, 
    requires = {
        ns.requirement.Quest(73047) 
    },
    rewards = {
        Achievement({id = 17786, criteria = 59225}) 
    },
    pois = {POI({40136835})}
}) 

map.nodes[30044193] = Treasure({
    quest = 73706,
    rewards = {
        Achievement({id = 17786, criteria = 59226}) 
    }
}) 

map.nodes[56040305] = Treasure({
    quest = 75187,
    location = L['in_small_cave'],
    note = L['chest_of_the_flights_treasure_note'],
    rewards = {
        Achievement({id = 17786, criteria = 59224}), 
        Currency({id = 2003}) 
    }
}) 

map.nodes[36397425] = Treasure({
    note = L['crystal_encased_chest_note'],
    quest = {74987, 75559, 75601, 74986}, 
    rewards = {
        Achievement({id = 17786, criteria = 59228}), 
        Item({item = 204985}), 
        Currency({id = 2003}) 
    },
    pois = {
        POI({color = 'Blue', points = {37756886}}), 
        POI({color = 'Red', points = {39417328}}) 
    }
}) 

map.nodes[62715376] = Treasure({
    quest = 75019,
    location = L['in_water'],
    rewards = {
        Achievement({id = 17786, criteria = 59223}) 
    },
    pois = {
        POI({62935317}), 
        Path({62935317, 62605319, 62745362, 62715376}) 
    }
}) 

map.nodes[43058256] = Treasure({
    requires = ns.requirement.Item(204323), 
    quest = 74995,
    note = L['old_trunk_note'],
    rewards = {
        Achievement({id = 17786, criteria = 59227}) 
    },
    pois = {
        POI({42988259, quest = 75526}), 
        POI({42148016, quest = 75527, questDeps = 75526}), 
        POI({41708145, quest = 75534, questDeps = 75527}), 
        POI({42788221, quest = 75535, questDeps = 75534}), 
        POI({43728385, questDeps = 75535}) 
    }
}) 

map.nodes[32333935] = Treasure({
    quest = 73410,
    label = L['seething_cache'],
    note = L['seething_cache_treasure_note'],
    rewards = {
        Mount({item = 192779, id = 1623}) 
    },
    pois = {
        POI({
            25244480, 26704700, 27704900, 27955121, 28755530, 29144250,
            29954797, 30204000, 31185195, 32735223, 34414571, 35634877,
            35794139, 36204401, 37594672, 37624663
        }) 
    }
}) 

map.nodes[29764054] = Treasure({
    quest = 73395,
    note = L['well_chewed_chest_note'],
    requires = ns.requirement.Item(202869), 
    rewards = {
        Achievement({id = 17786, criteria = 59219}) 
    },
    pois = {
        POI({30314121}), 
        POI({color = 'Green', points = {30134076}}) 
    }
}) 


map.nodes[48411636] = Treasure({
    label = L['molten_hoard_label'],
    quest = 75515,
    location = L['in_small_cave'],
    rewards = {
        Transmog({item = 205981, slot = L['1h_sword']}) 
    },
    pois = {POI({48411819})}
}) 

map.nodes[48451083] = Treasure({
    label = L['fealtys_reward_label'],
    quest = 75514,
    note = L['fealtys_reward_note'],
    rewards = {
        Currency({id = 2003}) 
    },
    pois = {POI({43642300})} 
}) 

map.nodes[57956632] = Treasure({
    label = L['dreamers_bounty_label'],
    quest = 75762,
    note = L['dreamers_bounty_note']
}) 

map.nodes[56734868] = Treasure({
    label = L['moth_pilfered_pouch_label'],
    quest = 75320,
    note = L['moth_pilfered_pouch_note'],
    rewards = {
        Currency({id = 2003}) 
    },
    pois = {POI({56664934})} 
}) 

map.nodes[62055534] = Treasure({
    label = L['waterlogged_bundle_label'],
    quest = 75015,
    location = L['in_water'],
    rewards = {
        Item({item = 199906}), 
        Item({item = 204985}) 
    },
    pois = {
        POI({62485528}), 
        Path({62485528, 62065530}) 
    }
}) 

map.nodes[64197495] = Treasure({
    label = L['nal_kskol_reliquary_label'],
    requires = {ns.requirement.Quest(72962)},
    quest = 75745,
    note = L['nal_kskol_reliquary_note'],
    rewards = {
        Item({item = 191784}), 
        Currency({id = 2003}) 
    },
    pois = {POI({62577334})}
}) 


map.nodes[60664622] = Treasure({
    label = L['stolen_stash_label'],
    quest = 75302,
    rewards = {
        Currency({id = 2003}) 
    }
}) 

deepflayerNest.nodes[63698291] = Treasure({
    label = L['stolen_stash_label'],
    quest = 75303,
    location = L['in_deepflayer_nest'],
    rewards = {
        Currency({id = 2003}) 
    },
    parent = {id = map.id, pois = {POI({61463864})}}
}) 

local RitualOffering = Class('RitualOffering', Treasure, {
    label = L['ritual_offering_label'],
    group = ns.groups.RITUAL_OFFERING,
    icon = 'chest_bn',
    rewards = {
        Item({item = 199906}), 
        Item({item = 204985}), 
        DC.RenewedProtoDrake.PlatedJaw
    }
}) 

map.nodes[26874611] = RitualOffering({fgroup = 'ritual53', quest = 73553})
map.nodes[27344217] = RitualOffering({fgroup = 'ritual53', quest = 73553})
map.nodes[28195157] = RitualOffering({fgroup = 'ritual53', quest = 73553})
map.nodes[28754415] = RitualOffering({fgroup = 'ritual53', quest = 73553})
map.nodes[28945491] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[30055140] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[30454365] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[31883961] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[31955275] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[32355045] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[32614416] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[33103990] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[35145225] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[35304181] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[36034454] = RitualOffering({fgroup = 'ritual51', quest = 73551})
map.nodes[36395236] = RitualOffering({fgroup = 'ritual52', quest = 73552})
map.nodes[38174991] = RitualOffering({fgroup = 'ritual48', quest = 73548})
map.nodes[40015127] = RitualOffering({fgroup = 'ritual48', quest = 73548})
map.nodes[41054876] = RitualOffering({fgroup = 'ritual48', quest = 73548})
map.nodes[41694457] = RitualOffering({fgroup = 'ritual48', quest = 73548})
map.nodes[41924712] = RitualOffering({fgroup = 'ritual48', quest = 73548}) 

local SmellyTrashPile = Class('SmellyTrashPile', ns.node.Node, {
    label = L['smelly_trash_pile_label'],
    icon = 'chest_gn',
    group = ns.groups.SMELLY_TRASH_PILE,
    requires = ns.requirement.Reputation(2564, 2, true), 
    rewards = {
        DC.WindingSlitherdrake.SpikedChin, 
        Item({item = 192055}), 
        Currency({id = 2003}) 
    }
}) 

map.nodes[31175207] = SmellyTrashPile()
map.nodes[35044233] = SmellyTrashPile()
map.nodes[35244459] = SmellyTrashPile()
map.nodes[35754907] = SmellyTrashPile()
map.nodes[37056988] = SmellyTrashPile()
map.nodes[37403969] = SmellyTrashPile()
map.nodes[37458125] = SmellyTrashPile()
map.nodes[39377663] = SmellyTrashPile()
map.nodes[39438318] = SmellyTrashPile()
map.nodes[40155751] = SmellyTrashPile()
map.nodes[40415197] = SmellyTrashPile()
map.nodes[40613568] = SmellyTrashPile()
map.nodes[42014541] = SmellyTrashPile()
map.nodes[43163817] = SmellyTrashPile()
map.nodes[43552886] = SmellyTrashPile()
map.nodes[43618578] = SmellyTrashPile()
map.nodes[44686196] = SmellyTrashPile()
map.nodes[45177786] = SmellyTrashPile()
map.nodes[45384348] = SmellyTrashPile()
map.nodes[45443717] = SmellyTrashPile()
map.nodes[46366109] = SmellyTrashPile()
map.nodes[46726819] = SmellyTrashPile()
map.nodes[47054134] = SmellyTrashPile()
map.nodes[47104296] = SmellyTrashPile()
map.nodes[48115839] = SmellyTrashPile()
map.nodes[49154325] = SmellyTrashPile()
map.nodes[50326091] = SmellyTrashPile()
map.nodes[51055710] = SmellyTrashPile()
map.nodes[51224089] = SmellyTrashPile()
map.nodes[51931544] = SmellyTrashPile()
map.nodes[52080709] = SmellyTrashPile()
map.nodes[52562740] = SmellyTrashPile()
map.nodes[57047087] = SmellyTrashPile()
map.nodes[57476456] = SmellyTrashPile()
map.nodes[59225178] = SmellyTrashPile()
map.nodes[60195755] = SmellyTrashPile()
map.nodes[61146860] = SmellyTrashPile()
map.nodes[62325600] = SmellyTrashPile()

local SmellyTreasureChest = Class('SmellyTreasureChest', ns.node.Node, {
    label = L['smelly_treasure_chest_label'],
    icon = 'chest_rd',
    group = ns.groups.SMELLY_TREASURE_CHEST,
    requires = {
        ns.requirement.Reputation(2564, 11, true), 
        ns.requirement.Item(191294) 
    },
    rewards = {
        DC.RenewedProtoDrake.PlatedJaw, 
        Item({item = 199906}), 
        Item({item = 204985}), 
        Item({item = 205188}) 
    }
}) 

map.nodes[25704360] = SmellyTreasureChest()
map.nodes[28205370] = SmellyTreasureChest()
map.nodes[30204010] = SmellyTreasureChest()
map.nodes[32505300] = SmellyTreasureChest()
map.nodes[35904520] = SmellyTreasureChest()
map.nodes[38808490] = SmellyTreasureChest()
map.nodes[39106200] = SmellyTreasureChest()
map.nodes[41103500] = SmellyTreasureChest()
map.nodes[41305590] = SmellyTreasureChest()
map.nodes[42807810] = SmellyTreasureChest()
map.nodes[44104150] = SmellyTreasureChest()
map.nodes[44403510] = SmellyTreasureChest()
map.nodes[45001570] = SmellyTreasureChest()
map.nodes[45307020] = SmellyTreasureChest()
map.nodes[45705260] = SmellyTreasureChest()
map.nodes[45902240] = SmellyTreasureChest()
map.nodes[45902250] = SmellyTreasureChest()
map.nodes[45908730] = SmellyTreasureChest()
map.nodes[46608050] = SmellyTreasureChest()
map.nodes[47002670] = SmellyTreasureChest()
map.nodes[47306200] = SmellyTreasureChest()
map.nodes[47904880] = SmellyTreasureChest()
map.nodes[49104090] = SmellyTreasureChest()
map.nodes[51302430] = SmellyTreasureChest()
map.nodes[52706540] = SmellyTreasureChest()
map.nodes[52803230] = SmellyTreasureChest()
map.nodes[52902340] = SmellyTreasureChest()
map.nodes[52902350] = SmellyTreasureChest()
map.nodes[53104760] = SmellyTreasureChest()
map.nodes[54107760] = SmellyTreasureChest()
map.nodes[54402290] = SmellyTreasureChest()
map.nodes[54502290] = SmellyTreasureChest()
map.nodes[56903100] = SmellyTreasureChest()
map.nodes[57507040] = SmellyTreasureChest()
map.nodes[57507050] = SmellyTreasureChest()
map.nodes[58704370] = SmellyTreasureChest()
map.nodes[60006300] = SmellyTreasureChest()
map.nodes[62504200] = SmellyTreasureChest()
map.nodes[62906990] = SmellyTreasureChest()
map.nodes[65205530] = SmellyTreasureChest()


map.nodes[41903760] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[44502840] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[46205880] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[47104430] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[48501800] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[53904130] = WarSupply({fgroup = 'supply_zaralek_cavern'})
map.nodes[57906610] = WarSupply({fgroup = 'supply_zaralek_cavern'})


map.nodes[52416604] = PetBattle({
    id = 201004,
    rewards = {
        Achievement({id = 17880, criteria = 59352}), 
        ns.reward.Spacer(),
        Achievement({id = 17881, criteria = 1, oneline = true}), 
        Achievement({id = 17882, criteria = 1, oneline = true}), 
        Achievement({id = 17883, criteria = 1, oneline = true}), 
        Achievement({id = 17890, criteria = 1, oneline = true}), 
        Achievement({id = 17904, criteria = 1, oneline = true}), 
        Achievement({id = 17905, criteria = 1, oneline = true}), 
        Achievement({id = 17915, criteria = 1, oneline = true}), 
        Achievement({id = 17916, criteria = 1, oneline = true}), 
        Achievement({id = 17917, criteria = 1, oneline = true}), 
        Achievement({id = 17918, criteria = 1, oneline = true}) 
    }
}) 

map.nodes[38254965] = PetBattle({
    id = 204792,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 17880, criteria = 59351}), 
        ns.reward.Spacer(),
        Achievement({id = 17881, criteria = 2, oneline = true}), 
        Achievement({id = 17882, criteria = 2, oneline = true}), 
        Achievement({id = 17883, criteria = 2, oneline = true}), 
        Achievement({id = 17890, criteria = 2, oneline = true}), 
        Achievement({id = 17904, criteria = 2, oneline = true}), 
        Achievement({id = 17905, criteria = 2, oneline = true}), 
        Achievement({id = 17915, criteria = 2, oneline = true}), 
        Achievement({id = 17916, criteria = 2, oneline = true}), 
        Achievement({id = 17917, criteria = 2, oneline = true}), 
        Achievement({id = 17918, criteria = 2, oneline = true}) 
    },
    pois = {POI({38665044})} 
}) 

map.nodes[65374960] = PetBattle({
    id = 204926,
    rewards = {
        Achievement({id = 17880, criteria = 59354}), 
        ns.reward.Spacer(),
        Achievement({id = 17881, criteria = 3, oneline = true}), 
        Achievement({id = 17882, criteria = 3, oneline = true}), 
        Achievement({id = 17883, criteria = 3, oneline = true}), 
        Achievement({id = 17890, criteria = 3, oneline = true}), 
        Achievement({id = 17904, criteria = 3, oneline = true}), 
        Achievement({id = 17905, criteria = 3, oneline = true}), 
        Achievement({id = 17915, criteria = 3, oneline = true}), 
        Achievement({id = 17916, criteria = 3, oneline = true}), 
        Achievement({id = 17917, criteria = 3, oneline = true}), 
        Achievement({id = 17918, criteria = 3, oneline = true}) 
    }
}) 

map.nodes[45698150] = PetBattle({
    id = 204934,
    rewards = {
        Achievement({id = 17880, criteria = 59353}), 
        ns.reward.Spacer(),
        Achievement({id = 17881, criteria = 4, oneline = true}), 
        Achievement({id = 17882, criteria = 4, oneline = true}), 
        Achievement({id = 17883, criteria = 4, oneline = true}), 
        Achievement({id = 17890, criteria = 4, oneline = true}), 
        Achievement({id = 17904, criteria = 4, oneline = true}), 
        Achievement({id = 17905, criteria = 4, oneline = true}), 
        Achievement({id = 17915, criteria = 4, oneline = true}), 
        Achievement({id = 17916, criteria = 4, oneline = true}), 
        Achievement({id = 17917, criteria = 4, oneline = true}), 
        Achievement({id = 17918, criteria = 4, oneline = true}) 
    }
}) 


map.nodes[40485918] = PT.Alchemy({id = 205213, quest = 75651, level = 25}) 
map.nodes[52631830] = PT.Alchemy({id = 205211, quest = 75646, level = 25}) 
map.nodes[62154115] = PT.Alchemy({id = 205212, quest = 75649, level = 25}) 

map.nodes[36674615] = PT.Inscription({id = 206031, quest = 76117, level = 25}) 
map.nodes[53007440] = PT.Inscription({id = 206034, quest = 76120, level = 25}) 
map.nodes[54472026] = PT.Inscription({
    id = 206035,
    quest = 76121,
    level = 25,
    location = L['in_cave'],
    pois = {POI({52781885})}
}) 

map.nodes[34504542] = PT.Jewelcrafting({id = 205216, quest = 75653, level = 25}) 
map.nodes[40378070] = PT.Jewelcrafting({id = 205214, quest = 75652, level = 25}) 
map.nodes[54413247] = PT.Jewelcrafting({id = 205219, quest = 75654, level = 25}) 

map.nodes[44521565] = PT.Tailoring({id = 206030, quest = 76116, level = 25}) 
map.nodes[47214855] = PT.Tailoring({id = 206019, quest = 76102, level = 25}) 
map.nodes[59117314] = PT.Tailoring({id = 206025, quest = 76110, level = 25}) 

map.nodes[36666933] = PT.Enchanting({id = 205001, quest = 75510, level = 25}) 
map.nodes[48251702] = PT.Enchanting({id = 204990, quest = 75508, level = 25}) 
map.nodes[62395380] = PT.Enchanting({id = 204999, quest = 75509, level = 25}) 

map.nodes[50504790] = PT.Engineering({id = 204471, quest = 75184, level = 25}) 
map.nodes[37825884] = PT.Engineering({
    id = 204475,
    quest = 75186,
    level = 25,
    note = L['busted_wyrmhole_generator_note']
}) 
map.nodes[48101659] = PT.Engineering({
    id = 204855,
    quest = 75433,
    level = 25,
    location = L['in_small_cave'],
    note = L['molten_scoutbot_note']
}) 
map.nodes[48162790] = PT.Engineering({id = 204470, quest = 75183, level = 25}) 
map.nodes[48484868] = PT.Engineering({id = 204469, quest = 75180, level = 25}) 
map.nodes[49437901] = PT.Engineering({id = 204853, quest = 75431, level = 25}) 
map.nodes[49875919] = PT.Engineering({id = 204480, quest = 75188, level = 25}) 
map.nodes[57657393] = PT.Engineering({
    id = 204850,
    quest = 75430,
    level = 25,
    note = L['bolts_and_brass_note']
}) 

map.nodes[27514286] = PT.Blacksmithing({id = 205988, quest = 76080, level = 25}) 
map.nodes[48312201] = PT.Blacksmithing({id = 205987, quest = 76079, level = 25}) 
map.nodes[57155464] = PT.Blacksmithing({id = 205986, quest = 76078, level = 25}) 

map.nodes[41164881] =
    PT.Leatherworking({id = 204986, quest = 75495, level = 25}) 
map.nodes[45252112] =
    PT.Leatherworking({id = 204987, quest = 75496, level = 25}) 
map.nodes[49565480] =
    PT.Leatherworking({id = 204988, quest = 75502, level = 25}) 


map.nodes[30414530] = Dragonglyph({rewards = {Achievement({id = 17513})}}) 
map.nodes[41638037] = Dragonglyph({rewards = {Achievement({id = 17510})}}) 
map.nodes[47443702] = Dragonglyph({rewards = {Achievement({id = 17516})}}) 
map.nodes[48060438] = Dragonglyph({rewards = {Achievement({id = 17517})}}) 
map.nodes[54735470] = Dragonglyph({rewards = {Achievement({id = 17512})}}) 
map.nodes[55342771] = Dragonglyph({rewards = {Achievement({id = 17514})}}) 
map.nodes[62717036] = Dragonglyph({rewards = {Achievement({id = 17511})}}) 
map.nodes[72114844] = Dragonglyph({rewards = {Achievement({id = 17515})}}) 


map.nodes[60233957] = ElusiveCreature({
    label = '{npc:204821}',
    quest = 74234,
    rewards = {
        Item({item = 193215}), 
        Item({item = 193224}), 
        Item({item = 205451, quest = 75866}), 
        Achievement({id = 18833, criteria = 61483}) 
    },
    pois = {Path({ns.poi.Circle({origin = 60233957, radius = 3})})}
}) 

map.nodes[44054787] = ElusiveCreature({
    label = '{npc:204831}',
    quest = 74235,
    rewards = {
        Item({item = 193215}), 
        Item({item = 193224}), 
        Item({item = 204460}), 
        Item({item = 205413}), 
        Achievement({id = 18833, criteria = 61484}) 
    }
}) 



local ZoneEvent = Class('ZoneEvent', ns.node.Node, {
    group = ns.groups.ZONE_EVENT,
    icon = 'peg_rd',
    scale = 1.3,
    rewards = {
        Item({item = 205248}), 
        Item({item = 205247}) 
    }
})

function ZoneEvent.getters:label()
    return C_QuestLog.GetTitleForQuestID(self.quest[1]) or UNKNOWN
end

function ZoneEvent.getters:rlabel()
    local completed = C_QuestLog.IsQuestFlaggedCompleted(self.quest[1])
    local color = completed and ns.status.Green or ns.status.Gray
    return color(L['weekly'])
end

map.nodes[44507490] = ZoneEvent({
    quest = 75612
}) 

map.nodes[63004720] = ZoneEvent({
    quest = 75471
}) 

map.nodes[32104360] = ZoneEvent({
    quest = 75455
}) 

map.nodes[56606540] = ZoneEvent({
    quest = 75664
}) 

map.nodes[45008450] = ZoneEvent({
    quest = 75611
}) 

map.nodes[48102020] = ZoneEvent({
    quest = 75478
}) 

map.nodes[35405230] = ZoneEvent({
    quest = 75451
}) 

map.nodes[46602570] = ZoneEvent({
    quest = 75461
}) 

map.nodes[61707210] = ZoneEvent({
    quest = 75705
}) 

map.nodes[40204350] = ZoneEvent({
    quest = 75454
}) 

map.nodes[34304770] = ZoneEvent({
    quest = 75450
}) 

map.nodes[57504890] = ZoneEvent({
    quest = 75222
}) 

map.nodes[60605310] = ZoneEvent({
    quest = 75370
}) 

map.nodes[44902080] = ZoneEvent({
    quest = 75494
}) 

map.nodes[57705690] = ZoneEvent({
    quest = 75441
}) 

map.nodes[63905070] = ZoneEvent({
    quest = 75156
}) 

map.nodes[45308320] = ZoneEvent({
    quest = 75624
}) 

map.nodes[58206740] = ZoneEvent({
    quest = 74352
}) 


map.nodes[43282372] = AncientStone({
    rewards = {Achievement({id = 17567, criteria = 58826})}
}) 

map.nodes[61257181] = AncientStone({
    rewards = {Achievement({id = 17567, criteria = 58827})}
}) 

map.nodes[47384855] = AncientStone({
    rewards = {Achievement({id = 17567, criteria = 58828})}
}) 


map.nodes[55625745] = Collectible({
    id = 203773,
    icon = 5140835,
    requires = {
        ns.requirement.Quest(74876) 
    },
    rewards = {
        Achievement({
            id = 18257,
            criteria = {id = 1, qty = true, suffix = L['sniffen_digs_suffix']}
        }), 
        Achievement({
            id = 17833,
            criteria = {id = 1, qty = true, suffix = L['sniffen_sage_suffix']}
        }), 
        Achievement({
            id = 18255,
            criteria = {
                59744, 59745, 59746, 59747, 59749, 59750, 59751, 59752, 59753,
                59754, 59755, 59756, 59757, 59758, 59759, 59760
            }
        }) 
    }
}) 


map.nodes[44458040] = Collectible({
    label = '{npc:201099}',
    icon = 5003559,
    requires = ns.requirement.Reputation(2564, 7, true), 
    note = L['grogul_note'],
    rewards = {
        Achievement({
            id = 17741,
            criteria = {
                59148, 
                59149, 
                59150, 
                59151 
            }
        }), 
        Pet({item = 205231, id = 3557}), 
        Pet({item = 205119, id = 3536}), 
        Pet({item = 205121, id = 3538}), 
        Pet({item = 205123, id = 3540}) 
    }
}) 


map.nodes[40995057] = ns.node.CluedIn({
    label = L['djaradin_scroll'], 
    quest = 76734 
})

map.nodes[40894160] = ns.node.CluedIn({
    label = L['forgotten_incense'], 
    quest = 76734,
    location = L['forgotten_incense_note']
})

map.nodes[41844525] = ns.node.CluedIn({
    label = L['historied_heirloom'], 
    quest = 76734
})

map.nodes[45935148] = ns.node.CluedIn({
    label = L['rusted_dirt_pale'],
    quest = 76739, 
    location = L['rusted_dirt_pale_note']
})

map.nodes[49084529] = ns.node.CluedIn({
    label = L['niffen_pickaxe'],
    quest = 76739,
    location = L['forgotten_incense_note']
})

map.nodes[47684926] = ns.node.CluedIn({
    label = L['chipped_grub_pot'],
    quest = 76739,
    location = L['chipped_grub_pot_note'] .. '\n' .. L['rusted_dirt_pale_note']
})


map.nodes[38134985] = ns.node.GoggleWobble({
    rewards = {Achievement({id = 19791, criteria = 65404})}
})


map.nodes[40185717] = ns.node.JustOneMoreThing({
    quest = {79604, 79603, 79602},
    rewards = {Achievement({id = 19792, criteria = 65410})} 
}) 

map.nodes[49004900] = ns.node.JustOneMoreThing({
    quest = {79607, 79606, 79605},
    rewards = {Achievement({id = 19792, criteria = 65411})} 
}) 



local Briggul = Class('Briggul', Collectible, {
    id = 201752,
    icon = 5003561,
    requires = {
        ns.requirement.Quest(73708), 
        ns.requirement.Quest(73709), 
        ns.requirement.Quest(75725), 
        ns.requirement.Reputation(2564, 7, true) 
    },
    rewards = {
        Mount({item = 205155, id = 1729}) 
    }
}) 

function Briggul.getters:note()
    local function status(questID)
        if C_QuestLog.IsQuestFlaggedCompleted(questID) then
            return ns.status.Green(L['completed'])
        else
            return ns.status.Red(L['incomplete'])
        end
    end

    local note = L['big_slick_note'] .. '\n\n'
    local pets = { 
        {74948, 154836}, {74949, 184187}, {74950, 154718}, {74952, 184195},
        {74959, 98445}, {74960, 183292}, {74961, 154837}, {74962, 64352},
        {74963, 62313}, {74964, 51635}, {74965, 184196}, {74786, 62246},
        {74966, 63001}, {74967, 154716}, {74968, 107206}
    }
    for i in ipairs(pets) do
        note = note .. status(pets[i][1]) .. ' {npc:' .. pets[i][2] .. '}\n'
    end

    return note
end

map.nodes[44257993] = Briggul()


local CuriousTopHat = Class('CuriousTopHat', Collectible, {
    id = 205010,
    icon = 5008076,
    note = L['curious_top_hat_note'],
    fgroup = 'CuriousTopHat',
    rewards = {
        Pet({item = 205021, id = 3521}) 
    }
})

map.nodes[38866432] = CuriousTopHat()
map.nodes[43967748] = CuriousTopHat()
map.nodes[51586689] = CuriousTopHat()
map.nodes[61736979] = CuriousTopHat()
map.nodes[63205574] = CuriousTopHat()
deepflayerNest.nodes[70016555] = CuriousTopHat({
    parent = {id = map.id, location = L['in_cave'], pois = {POI({61463864})}}
})


local TheGiftOfCheese = Class('TheGiftOfCheese', Collectible, {
    label = '{achievement:17736}',
    icon = 515993,
    rewards = {
        Achievement({id = 17736, criteria = {qty = true, id = 1}}), 
        Recipe({item = 204849, profession = 185}), 
        Pet({item = 204894, id = 3493}) 
    }
}) 

function TheGiftOfCheese.getters:note()
    local note = L['the_gift_of_cheese_note_1']
    note = note .. ItemStatus(204871, 1, L['the_gift_of_cheese_note_2'])
    note = note .. ItemStatus(204872, 30, L['the_gift_of_cheese_note_3'])
    note = note .. ItemStatus(3927, '?', L['the_gift_of_cheese_note_4'])
    return note .. '\n\n' .. L['the_gift_of_cheese_note_5']
end

map.nodes[52442683] = TheGiftOfCheese()













map.nodes[55895537] = Vendor({
    id = 203615,
    note = L['saccratos_note'],
    rewards = {
        Pet({item = 205118, id = 3535, count = 55}), 
        Mount({item = 191838, id = 1603, count = 100}), 
        Mount({item = 205197, id = 1730, count = 400}) 
    }
}) 

map.nodes[58085381] = Vendor({
    id = 204693,
    note = L['ponzo_note'],
    rewards = {
        DC.SetCount(DC.WindingSlitherdrake.HairyBrow, 55),
        DC.SetCount(DC.WindingSlitherdrake.ClusterChinHorn, 55),
        DC.SetCount(DC.WindingSlitherdrake.CurledNose, 55),
        Pet({item = 205120, id = 3537, count = 85}), 
        Mount({item = 205209, id = 1736, count = 170}) 
    }
}) 


local Squirrel = Class('Squirrel', Collectible, {
    group = ns.groups.ZARALEK_SQUIRRELS,
    icon = 237182,
    note = L['squirrels_note']
})

map.nodes[58457422] = Squirrel({
    id = 201124,
    rewards = {Achievement({id = 18361, criteria = 1})}
}) 

map.nodes[58247305] = Squirrel({
    id = 201120,
    rewards = {Achievement({id = 18361, criteria = 2})}
}) 

map.nodes[37967107] = Squirrel({
    id = 200997,
    rewards = {Achievement({id = 18361, criteria = 3})}
}) 

map.nodes[50167670] = Squirrel({
    id = 204780,
    rewards = {Achievement({id = 18361, criteria = 4})}
}) 

map.nodes[52047521] = Squirrel({
    id = 204785,
    rewards = {Achievement({id = 18361, criteria = 5})}
}) 

map.nodes[44917771] = Squirrel({
    id = 201875,
    rewards = {Achievement({id = 18361, criteria = 6})}
}) 

map.nodes[36405417] = Squirrel({
    id = 204801,
    rewards = {Achievement({id = 18361, criteria = 7})}
}) 

map.nodes[36515305] = Squirrel({
    id = 204802,
    rewards = {Achievement({id = 18361, criteria = 8})}
}) 

map.nodes[32155111] = Squirrel({
    id = 202720,
    rewards = {Achievement({id = 18361, criteria = 9})}
}) 

map.nodes[50036469] = Squirrel({
    id = 205213,
    rewards = {Achievement({id = 18361, criteria = 10})}
}) 
