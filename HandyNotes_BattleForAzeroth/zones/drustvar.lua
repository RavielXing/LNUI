local ADDON_NAME, ns = ...
local L = ns.locale
local Class = ns.Class
local Map = ns.Map

local Collectible = ns.node.Collectible
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Safari = ns.node.Safari
local Supply = ns.node.Supply
local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Pet = ns.reward.Pet
local Transmog = ns.reward.Transmog
local Toy = ns.reward.Toy

local Arrow = ns.poi.Arrow
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 896, settings = true})


map.nodes[41953647] = Rare({
    id = 128181,
    quest = 49137,
    label = GetAchievementCriteriaInfoByID(12941, 41714),
    note = L['in_small_cave'] .. ' ' .. L['ancient_sarco_note'],
    rewards = {Achievement({id = 12941, criteria = 41714})}
}) 

map.nodes[29226901] = Rare({
    id = 137824,
    quest = 51470,
    rewards = {
        Achievement({id = 12941, criteria = 41733}),
        Transmog({item = 160469, slot = L['mail']}) 
    }
}) 

map.nodes[34886921] = Rare({
    id = 137529,
    quest = 51383,
    rewards = {
        Achievement({id = 12941, criteria = 41732}),
        Transmog({item = 160449, slot = L['warglaive']}) 
    }
}) 

map.nodes[43768802] = Rare({
    id = 137825,
    quest = 51471,
    rewards = {
        Achievement({id = 12941, criteria = 41736}),
        Transmog({item = 154447, slot = L['plate']}) 
    }
}) 

map.nodes[55472882] = Rare({
    id = 130143,
    quest = 49602,
    rewards = {
        Achievement({id = 12941, criteria = 41726}),
        Transmog({item = 160475, slot = L['plate']}) 
    },
    pois = {
        Path({
            55472882, 56102946, 56762915, 57662950, 58572980, 58932879,
            59262784, 59182660, 58382635, 57652668, 56922702, 56352754,
            55752805, 55472882
        })
    }
}) 

map.nodes[59101676] = Rare({
    id = 127333,
    quest = 48842,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12941, criteria = 41708}),
        Transmog({item = 155425, slot = L['fist']}) 
    }
}) 

map.nodes[50543005] = Rare({
    id = 129805,
    quest = 49481,
    note = L['in_small_cave'] .. ' ' .. L['beshol_note'],
    rewards = {
        Achievement({id = 12941, criteria = 41722}),
        Transmog({item = 158363, slot = L['cloth']}) 
    }
}) 

map.nodes[58463317] = Rare({
    id = 124548,
    quest = 47884,
    rewards = {
        Achievement({id = 12941, criteria = 41706}),
        Transmog({item = 160463, slot = L['leather']}) 
    }
}) 

map.nodes[35053326] = Rare({
    id = 132319,
    quest = 50163,
    note = L['in_cave'],
    rewards = {
        Achievement({id = 12941, criteria = 41727}),
        Transmog({item = 155284, slot = L['1h_mace']}) 
    },
    pois = {
        POI({35943156}) 
    }
}) 

map.nodes[66585068] = Rare({
    id = 126621,
    quest = 48978,
    rewards = {
        Achievement({id = 12941, criteria = 41711}),
        Transmog({item = 154376, slot = L['plate']}) 
    }
}) 

map.nodes[27635958] = Rare({
    id = 139321,
    quest = 51922,
    rewards = {
        Achievement({id = 12941, criteria = 41750}),
        Transmog({item = 154500, slot = L['staff']}) 
    }
}) 

map.nodes[27561420] = Rare({
    id = 135796,
    quest = 50939,
    rewards = {
        Achievement({id = 12941, criteria = 41730}),
        Transmog({item = 160450, slot = L['gun']}) 
    },
    pois = {Path({28301415, 27561420, 26781427})}
}) 

map.nodes[52074697] = Rare({
    id = 129904,
    quest = 49216,
    note = L['in_small_cave'] .. ' ' .. L['cottontail_matron_note'],
    rewards = {Achievement({id = 12941, criteria = 41715})}
}) 

map.nodes[18716138] = Rare({
    id = 134706,
    quest = 50669,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 12941, criteria = 42342})}
}) 

map.nodes[63404009] = Rare({
    id = 129995,
    quest = 49530,
    rewards = {
        Achievement({id = 12941, criteria = 41724}),
        Transmog({item = 160447, slot = L['offhand']}) 
    }
}) 

map.nodes[30881839] = Rare({
    id = 134213,
    quest = 50546,
    rewards = {
        Achievement({id = 12941, criteria = 41728}),
        Transmog({item = 155055, slot = L['2h_axe']}) 
    }
}) 

map.nodes[24462195] = Rare({
    id = 138866,
    quest = 51749,
    label = GetAchievementCriteriaInfoByID(12941, 41748),
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12941, criteria = 41748}),
        Transmog({item = 154217, slot = L['dagger']}) 
    }
}) 

map.nodes[63036963] = Rare({
    id = 127844,
    quest = 48979,
    note = L['gluttonous_yeti_note'],
    rewards = {
        Achievement({id = 12941, criteria = 41712}),
        Transmog({item = 158683, slot = L['shield']}) 
    }
}) 

map.nodes[57124431] = Rare({
    id = 129835,
    quest = 49480,
    rewards = {
        Achievement({id = 12941, criteria = 41721}),
        Transmog({item = 158710, slot = L['1h_mace']}) 
    }
}) 

map.nodes[28002593] = Rare({
    id = 138675,
    quest = 51700,
    rewards = {
        Achievement({id = 12941, criteria = 41742}),
        Transmog({item = 154461, slot = L['leather']}) 
    }
}) 

map.nodes[50332063] = Rare({
    id = 127129,
    quest = 49388,
    rewards = {
        Achievement({id = 12941, criteria = 41720}),
        Transmog({item = 160457, slot = L['cloth']}) 
    }
}) 

map.nodes[24073029] = Rare({
    id = 138618,
    quest = 51698,
    rewards = {
        Achievement({id = 12941, criteria = 41739}),
        Transmog({item = 155362, slot = L['polearm']}) 
    }
}) 

map.nodes[22934948] = Rare({
    id = 134754,
    quest = 50688,
    rewards = {
        Achievement({id = 12941, criteria = 41729}),
        Transmog({item = 160462, slot = L['leather']}) 
    }
}) 

map.nodes[64928327] = RareElite({
    id = 131735,
    quest = 52061,
    note = L['idej_note'],
    rewards = {
        Pet({id = 2198, item = 161081}) 
    }
}) 

map.nodes[59245526] = Rare({
    id = 127877,
    quest = 48981,
    rewards = {
        Achievement({id = 12941, criteria = 41713}),
        Transmog({item = 159518, slot = L['dagger']}) 
    }
}) 

map.nodes[59934547] = Rare({
    id = 130138,
    quest = 49601,
    rewards = {
        Achievement({id = 12941, criteria = 41725}),
        Transmog({item = 160456, slot = L['cloth']}) 
    }
}) 

map.nodes[66574273] = Rare({
    id = 125453,
    quest = 48178,
    rewards = {
        Achievement({id = 12941, criteria = 41707}),
        Transmog({item = 158583, slot = L['cloak']}) 
    }
}) 

map.nodes[59617183] = Rare({
    id = 128707,
    quest = 49269,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12941, criteria = 41717}),
        Transmog({item = 158345, slot = L['mail']}) 
    }
}) 

map.nodes[67986688] = Rare({
    id = 129031,
    quest = 49341,
    label = GetAchievementCriteriaInfoByID(12941, 41719),
    note = L['seething_cache_note'],
    rewards = {Achievement({id = 12941, criteria = 41719})}
}) 

map.nodes[32985711] = Rare({
    id = 138863,
    quest = 51748,
    rewards = {
        Achievement({id = 12941, criteria = 41745}),
        Transmog({item = 155299, slot = L['wand']}) 
    }
}) 

map.nodes[31934061] = Rare({
    id = 129950,
    quest = 49528,
    rewards = {
        Achievement({id = 12941, criteria = 41723}),
        Transmog({item = 161444, slot = L['cloth']}) 
    }
}) 

map.nodes[25101624] = Rare({
    id = 139358,
    quest = 51949,
    note = L['the_caterer_note']
}) 

map.nodes[72856047] = Rare({
    id = 127651,
    quest = 48928,
    note = L['vicemaul_note'],
    rewards = {
        Achievement({id = 12941, criteria = 41709}),
        Transmog({item = 160474, slot = L['plate']}) 
    }
}) 

map.nodes[64952147] = Rare({
    id = 128973,
    quest = 49311,
    rewards = {
        Achievement({id = 12941, criteria = 41718}),
        Transmog({item = 155543, slot = L['polearm']}) 
    }
}) 

map.nodes[29506410] = Rare({
    id = 139322,
    quest = 51923,
    rewards = {
        Achievement({id = 12941, criteria = 41751}),
        Transmog({item = 154315, slot = L['fist']}) 
    }
}) 




map.nodes[55605181] = Treasure({
    quest = 53472,
    note = L['wicker_pup_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41703}), Item({item = 163790}), 
        Pet({item = 163497, id = 2411}) 
    }
}) 

map.nodes[25452417] = Treasure({
    quest = 53474,
    note = L['in_small_cave'] .. ' ' .. L['wicker_pup_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41705}), Item({item = 163796}), 
        Pet({item = 163497, id = 2411}) 
    }
}) 

map.nodes[67767367] = Treasure({
    quest = 53473,
    note = L['wicker_pup_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41704}), Item({item = 163791}), 
        Pet({item = 163497, id = 2411}) 
    }
}) 

map.nodes[18515133] = Treasure({
    quest = 53471,
    note = L['wicker_pup_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41702}), Item({item = 163789}), 
        Pet({item = 163497, id = 2411}) 
    }
}) 

map.nodes[25751995] = Treasure({
    quest = 53357,
    requires = ns.requirement.Item(163710),
    note = L['merchants_chest_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41698}),
        Item({item = 163036, note = '5x'})
    }
}) 

map.nodes[63306585] = Treasure({
    quest = 53385,
    note = L['in_small_cave'] .. ' ' .. L['runebound_cache_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41699}), Item({item = 163743}) 
    }
}) 

map.nodes[44222770] = Treasure({
    quest = 53386,
    note = L['runebound_chest_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41700}), Toy({item = 163742}) 
    }
}) 

map.nodes[33687173] = Treasure({
    quest = 53387,
    note = L['runebound_coffer_note'],
    rewards = {
        Achievement({id = 12995, criteria = 41701}), Toy({item = 163740}) 
    }
}) 

map.nodes[24264830] = Treasure({
    quest = 53475,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 12995, criteria = 41752}),
        Item({item = 163036, note = '5x'})
    }
}) 

map.nodes[33713008] = Treasure({
    quest = 53356,
    rewards = {Achievement({id = 12995, criteria = 41697})}
}) 


local SECRET_CHEST = ns.node.SecretSupply({
    quest = 55375,
    rewards = {Achievement({id = 13317, criteria = 43931})}
}) 

map.nodes[29674100] = SECRET_CHEST
map.nodes[33704075] = SECRET_CHEST
map.nodes[33804930] = SECRET_CHEST


map.nodes[30223362] = Supply({quest = 55408, fgroup = 'supply_path_1'})
map.nodes[31812232] = Supply({
    quest = 55408,
    fgroup = 'supply_path_1',
    pois = {Arrow({33750842, 27005679})}
})
map.nodes[33051346] = Supply({quest = 55408, fgroup = 'supply_path_1'})

map.nodes[53422897] = Supply({quest = 55408, fgroup = 'supply_path_2'})
map.nodes[58104270] = Supply({
    quest = 55408,
    fgroup = 'supply_path_2',
    pois = {Arrow({66006663, 50001873})}
})
map.nodes[62825711] = Supply({quest = 55408, fgroup = 'supply_path_2'})


map.nodes[21406645] = PetBattle({
    id = 139489,
    note = L['captain_hermes_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44208}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 1, oneline = true}), 
        Achievement({id = 13271, criteria = 1, oneline = true}), 
        Achievement({id = 13272, criteria = 1, oneline = true}), 
        Achievement({id = 13273, criteria = 1, oneline = true}), 
        Achievement({id = 13274, criteria = 1, oneline = true}), 
        Achievement({id = 13275, criteria = 1, oneline = true}), 
        Achievement({id = 13277, criteria = 1, oneline = true}), 
        Achievement({id = 13278, criteria = 1, oneline = true}), 
        Achievement({id = 13280, criteria = 1, oneline = true}), 
        Achievement({id = 13281, criteria = 1, oneline = true}) 
    }
}) 

map.nodes[38153860] = PetBattle({
    id = 140813,
    note = L['fizzie_spark_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44213}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 4, oneline = true}), 
        Achievement({id = 13271, criteria = 4, oneline = true}), 
        Achievement({id = 13272, criteria = 4, oneline = true}), 
        Achievement({id = 13273, criteria = 4, oneline = true}), 
        Achievement({id = 13274, criteria = 4, oneline = true}), 
        Achievement({id = 13275, criteria = 4, oneline = true}), 
        Achievement({id = 13277, criteria = 4, oneline = true}), 
        Achievement({id = 13278, criteria = 4, oneline = true}), 
        Achievement({id = 13280, criteria = 4, oneline = true}), 
        Achievement({id = 13281, criteria = 4, oneline = true}) 
    }
}) 

map.nodes[61061771] = PetBattle({
    id = 140880,
    note = L['michael_skarn_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44214}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 5, oneline = true}), 
        Achievement({id = 13271, criteria = 5, oneline = true}), 
        Achievement({id = 13272, criteria = 5, oneline = true}), 
        Achievement({id = 13273, criteria = 5, oneline = true}), 
        Achievement({id = 13274, criteria = 5, oneline = true}), 
        Achievement({id = 13275, criteria = 5, oneline = true}), 
        Achievement({id = 13277, criteria = 5, oneline = true}), 
        Achievement({id = 13278, criteria = 5, oneline = true}), 
        Achievement({id = 13280, criteria = 5, oneline = true}), 
        Achievement({id = 13281, criteria = 5, oneline = true}) 
    }
}) 

map.nodes[63605971] = PetBattle({
    id = 140461,
    note = L['dilbert_mcclint_note'],
    rewards = {
        Achievement({id = 12936, criteria = 44212}), ns.reward.Spacer(),
        Achievement({id = 13270, criteria = 3, oneline = true}), 
        Achievement({id = 13271, criteria = 3, oneline = true}), 
        Achievement({id = 13272, criteria = 3, oneline = true}), 
        Achievement({id = 13273, criteria = 3, oneline = true}), 
        Achievement({id = 13274, criteria = 3, oneline = true}), 
        Achievement({id = 13275, criteria = 3, oneline = true}), 
        Achievement({id = 13277, criteria = 3, oneline = true}), 
        Achievement({id = 13278, criteria = 3, oneline = true}), 
        Achievement({id = 13280, criteria = 3, oneline = true}), 
        Achievement({id = 13281, criteria = 3, oneline = true}) 
    }
}) 


local Stele = Class('Stele', Collectible, {
    icon = 2101971,
    group = ns.groups.DRUST_FACTS,
    sublabel = L['drust_facts_note']
})

map.nodes[19065787] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41443})}
}) 

map.nodes[27354833] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41438})}
}) 

map.nodes[27605760] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41441})}
}) 

map.nodes[36806450] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41436})}
}) 

map.nodes[44584566] = Stele({
    note = L['stele_forest_note'],
    rewards = {Achievement({id = 13064, criteria = 41449})},
    pois = {
        POI({46094528}) 
    }
}) 

map.nodes[46453723] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41445})}
}) 

map.nodes[50144232] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41442})}
}) 

map.nodes[50777371] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41437})}
}) 

map.nodes[56558583] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41446})}
}) 

map.nodes[59396668] = Stele({
    rewards = {Achievement({id = 13064, criteria = 41439})}
}) 


local Relic = Class('OrderRelic', Collectible, {
    icon = 514016,
    group = ns.groups.EMBER_RELICS,
    pois = {
        POI({44892743}) 
    },
    IsCompleted = function(self)
        if ns.PlayerHasItem(self.item) then return true end
        return Collectible.IsCompleted(self)
    end
})

map.nodes[32585891] = Relic({
    item = 163747,
    note = L['embers_knife_note'],
    rewards = {Achievement({id = 13082, criteria = 41639})}
}) 

map.nodes[35525187] = Relic({
    item = 163749,
    note = L['embers_crossbow_note'],
    rewards = {Achievement({id = 13082, criteria = 41636})}
}) 

map.nodes[55432714] = Relic({
    item = 163748,
    note = L['embers_hat_note'],
    rewards = {Achievement({id = 13082, criteria = 41638})}
}) 

map.nodes[64876779] = Relic({
    item = 163746,
    note = L['embers_flask_note'],
    rewards = {Achievement({id = 13082, criteria = 41637})}
}) 

map.nodes[42432548] = Collectible({
    icon = 514016,
    label = L['golvar_ruins'],
    note = L['embers_golvar_note'],
    group = ns.groups.EMBER_RELICS,
    rewards = {
        Achievement({
            id = 13082,
            criteria = {
                41636, 
                41637, 
                41638, 
                41639 
            }
        })
    },
    pois = {
        POI({44892743}) 
    }
})


map.nodes[55563479] = Collectible({
    id = 128467,
    icon = 133200,
    note = L['sausage_sampler_note'] .. ' ' .. L['elijah_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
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

map.nodes[37894905] = Collectible({
    id = 137031,
    icon = 133200,
    note = L['sausage_sampler_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41651 
            }
        })
    }
}) 

map.nodes[26677253] = Collectible({
    id = 136655,
    icon = 133200,
    note = L['sausage_sampler_note'] .. ' ' .. L['alisha_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41649, 
                41652 
            }
        })
    }
}) 

local raal = Collectible({
    id = 131863,
    icon = 133200,
    note = L['sausage_sampler_note'] .. '\n\n' .. L['raal_note'],
    group = ns.groups.SAUSAGE_SAMPLER,
    rewards = {
        Achievement({
            id = 13087,
            criteria = {
                41650 
            }
        }), Item({item = 163833}) 
    }
}) 

map.nodes[34581008] = raal
Map({id = 1015, secret = true}).nodes[67434813] = raal


map.nodes[21146615] = Collectible({
    id = 139638,
    icon = 135999,
    note = L['three_sheets_note'],
    group = ns.groups.THREE_SHEETS,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41400, 
                41408, 
                41413, 
                41414, 
                41417 
            }
        })
    }
}) 

map.nodes[21474360] = Collectible({
    id = 137040,
    icon = 135999,
    note = L['three_sheets_note'] .. '\n\n' .. L['linda_deepwater_note'],
    group = ns.groups.THREE_SHEETS,
    rewards = {
        Achievement({
            id = 13061,
            criteria = {
                41397, 
                41399, 
                41400, 
                41407, 
                41408, 
                41409, 
                41410, 
                41415, 
                41417 
            }
        })
    },
    pois = {
        POI({22884623}) 
    }
}) 


map.nodes[53202880] = ns.node.Squirrel({
    id = 129791,
    rewards = {Achievement({id = 14730, criteria = 50239})},
    pois = {POI({51802640, 53803340})}
}) 

map.nodes[60802340] = ns.node.Squirrel({
    id = 128798,
    rewards = {Achievement({id = 14730, criteria = 50241})},
    pois = {POI({60801600, 62602380, 59202340})}
}) 


map.nodes[27407220] = Safari.CoastalScuttler({
    pois = {POI({26407340, 27207280, 27407100, 27407220, 27607100, 28007320})}
}) 

map.nodes[35004020] = Safari.RiverOtter({
    pois = {
        POI({
            28804480, 30404460, 30604460, 31004560, 31804260, 32004400,
            32404200, 32804060, 32804340, 33003920, 33404040, 33604060,
            34203980, 35004020, 35004620
        })
    }
}) 

map.nodes[21602880] = Safari.ShackCrab({
    pois = {
        POI({
            20403020, 20603000, 20802840, 20802880, 21202700, 21402620,
            21602620, 21602880, 22402260, 22402500, 22602300, 22602420,
            22602480, 58601440
        })
    }
}) 


local Cursed = Class('Cursed', Collectible, {
    icon = 1027879,
    group = ns.groups.CURSED_HUNTER,
    label = L['cursed_hunter_label'],
    note = L['cursed_hunter_note']
})

map.nodes[53872072] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 1})}
}) 

map.nodes[56804148] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 2})}
}) 

map.nodes[58623461] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 3})}
}) 

map.nodes[32216170] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 4})}
}) 

map.nodes[58952992] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 5})}
}) 

map.nodes[53173602] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 6})}
}) 

map.nodes[53334270] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 7})}
}) 

map.nodes[31292511] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 8})}
}) 

map.nodes[24004902] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 9})}
}) 

map.nodes[21902260] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 10})}
}) 

map.nodes[30282528] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 11})}
}) 

map.nodes[22366947] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 12})}
}) 

map.nodes[74346589] = Cursed({
    rewards = {Achievement({id = 13094, criteria = 13})}
}) 
