local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Vendor = ns.node.Vendor

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local Circle = ns.poi.Circle
local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI

local Green = ns.status.Green
local Red = ns.status.Red

local QuestStatus = ns.tooltip.QuestStatus



local function ProcessStorm(node)
    if not node.storm then return end
    if node._stormProcessed then return end

    if node.storm <= 2 then
        local icon = ns.GetIconLink(237589)
        local spell = icon .. ' ' .. ns.color.White('[{spell:458069}]')
        local sub = ns.color.Orange(format(L['storm_required'], spell))
        node.sublabel = node.sublabel and sub .. '\n' .. node.sublabel or sub
        if node.requires then node.sublabel = node.sublabel .. '\n\n' end
    end
    node._stormProcessed = true
end

local StormMap = Class('StormMap', Map)

function StormMap:Prepare()
    Map.Prepare(self)
    for coord, node in pairs(self.nodes) do ProcessStorm(node) end

    self.stormed = false
    if C_UnitAuras.GetPlayerAuraBySpellID(458069) then self.stormed = true end
end

function StormMap:CanDisplay(node, coord, minimap)
    if self.stormed and not node.storm then return false end
    if not self.stormed and node.storm == 1 then return false end
    return Map.CanDisplay(self, node, coord, minimap)
end


local map = StormMap({id = 2369, patch = 110007, settings = true})
local tfv = StormMap({id = 2375, patch = 110007, settings = false})


map.nodes[45992076] = Collectible({
    clabel = L['change_map'],
    icon = 'peg_yw',
    scale = 2,
    label = C_Map.GetMapInfo(tfv.id).name,
    note = L['within_the_forgotten_vault'],
    OnClick = function()
        if not InCombatLockdown() then C_Map.OpenWorldMap(tfv.id) end
    end,
    rewards = {
        Achievement({
            id = 41046,
            criteria = {
                70798,
                70795
            }
        }), Mount({item = 232639, id = 2322}),
        Spacer(), Section(L['shared_drops']), Toy({item = 235017})
    },
    storm = 3
})



map.nodes[26206546] = RareElite({
    id = 229982,
    location = L['in_cave'],
    note = L['the_drowned_lair_note'],
    pois = {Entrance({31756503})},
    quest = 85672,
    rewards = {Achievement({id = 41046, criteria = 70791})},
    vignette = 6754
})

map.nodes[57726612] = RareElite({
    id = 228201,
    location = L['in_cave'],
    note = L['the_drain_note'],
    pois = {Entrance({61477357})},
    quest = 85669,
    rewards = {Achievement({id = 41046, criteria = 70792})},
    vignette = 6517
})

map.nodes[37115497] = RareElite({
    id = 229992,
    location = L['in_cave'],
    note = L['shuddering_hollow_note'],
    pois = {Entrance({42785666})},
    quest = 85437,
    rewards = {Achievement({id = 41046, criteria = 70793})},
    vignette = 6610
})

local EXCAVATION_POIS = {
    [8149] = map.nodes[57726612].rewards,
    [8150] = map.nodes[37115497].rewards,
    [8152] = map.nodes[26206546].rewards
}

ns.hooks.areapoievent.Add(ns.groups.RARE, EXCAVATION_POIS)


map.nodes[53283383] = RareElite({
    id = 228601,
    quest = 84801,
    rewards = {Achievement({id = 41046, criteria = 70796})},
    vignette = 6531
})

map.nodes[34151392] = RareElite({
    id = 228155,
    pois = {
        Path({
            34551282, 36241108, 37531283, 36971549, 36381678, 36332003,
            37002309, 37472619, 37332888, 36023072, 34463075, 32623027,
            30772898, 30152633, 30232308, 31312117, 33011999, 33071754,
            33891472, 33931299, 34551282
        })
    },
    quest = 84796,
    rewards = {Achievement({id = 41046, criteria = 70797})},
    vignette = 6529
})

map.nodes[67391919] = RareElite({
    id = 231090,
    pois = {
        Path({
            76241995, 75511800, 74101664, 73051749, 72921982, 73032219,
            71802335, 70302341, 69142202, 69091982, 69791776, 71391725,
            72411596, 71771429, 70201442, 68731541, 68361738, 67391919,
            66232079, 65602290, 65262522, 65642720, 67092752, 68472696,
            69972597, 71162428, 72392361, 73702462, 75262397, 76222240, 76242016
        })
    },
    quest = 86933,
    rewards = {Achievement({id = 41046, criteria = 70799})},
    vignette = 6607
})

map.nodes[46787812] = RareElite({
    id = 228151,
    quest = 84794,
    rewards = {Achievement({id = 41046, criteria = 70800})},
    vignette = 6526
})

tfv.nodes[66465635] = RareElite({
    id = 228159,
    quest = 84797,
    rewards = {
        Achievement({id = 41046, criteria = 70798}),
        Spacer(), Section(L['shared_drops']), Toy({item = 235017})
    },
    vignette = 6527
})

tfv.nodes[28072475] = Rare({
    id = 227550,
    quest = 86779,
    rewards = {
        Achievement({id = 41046, criteria = 70795}),
        Spacer(), Section(L['shared_drops']), Toy({item = 235017})
    },
    vignette = 6666
})


map.nodes[32457405] = RareElite({
    id = 227545,
    quest = 84792,
    rewards = {Achievement({id = 41046, criteria = 70805})},
    sublabel = L['vrykul_sublabel'],
    vignette = 6525
})

map.nodes[63948729] = RareElite({
    id = 230137,
    quest = 84805,
    rewards = {Achievement({id = 41046, criteria = 70806})},
    sublabel = L['vrykul_sublabel'],
    vignette = 6590
})


map.nodes[36147261] = RareElite({
    id = 228154,
    quest = 84795,
    rewards = {Achievement({id = 41046, criteria = 70794})},
    sublabel = L['naga_sublabel'],
    vignette = 6530
})

map.nodes[61758953] = RareElite({
    id = 229852,
    quest = 84802,
    rewards = {Achievement({id = 41046, criteria = 70801})},
    sublabel = L['naga_sublabel'],
    vignette = 6581
})

map.nodes[56068410] = RareElite({
    id = 229853,
    quest = 84803,
    rewards = {Achievement({id = 41046, criteria = 70802})},
    sublabel = L['naga_sublabel'],
    vignette = 6582
})


map.nodes[66128495] = RareElite({
    id = 228583,
    quest = 84800,
    rewards = {Achievement({id = 41046, criteria = 70803})},
    sublabel = L['pirate_sublabel'],
    vignette = 6580
})

map.nodes[60698921] = RareElite({
    id = 228580,
    pois = {
        Path({
            60698921, 60148909, 59408870, 58728810, 58038777, 57288789,
            56518793, 55738799, 54968770, 54398709, 54168604, 54068502,
            53868257, 54188155
        }), POI({54188155})
    },
    quest = 84799,
    rewards = {Achievement({id = 41046, criteria = 70804})},
    sublabel = L['pirate_sublabel'],
    vignette = 6577
})


map.nodes[55968404] = Rare({
    id = 231356,
    storm = 1,
    quest = 85404,
    vignette = 6616
})

map.nodes[33027359] = RareElite({
    id = 231357,
    quest = 85405,
    rewards = {Item({item = 232569})},
    storm = 1,
    vignette = 6617
})

tfv.nodes[37967648] = Rare({
    id = 231368,
    quest = 85406,
    rewards = {
        Item({item = 232571}),
        Spacer(), Section(L['shared_drops']), Toy({item = 235017})
    },
    storm = 1,
    vignette = 6619
})

map.nodes[42976324] = Rare({
    id = 231353,
    pois = {
        Path({
            37455844, 36325809, 35175821, 34645952, 35506062, 36546138,
            37436241, 37436413, 37406586, 37376758, 37576926, 38147076,
            38867211, 39717327, 40727411, 41867423, 42967376, 43997298,
            44917194, 45487049, 45466876, 45436703, 45406530, 45256365,
            44496235, 43716107, 42865992, 42006018, 42326182, 42976324,
            44006389, 44616527, 43976650, 43056564, 41976509, 40876475,
            40316325, 40016158, 39446012, 38505913, 37455844
        })
    },
    quest = 85403,
    storm = 1,
    vignette = 6615
})

map.nodes[50005000] = Rare({
    id = 228547,
    location = L['slaughtershell_location'],
    pois = {Path({Circle({origin = 50005000, radius = 28})})},
    quest = 84798,
    storm = 1,
    vignette = 6524
})



map.nodes[36925304] = Treasure({
    label = '{item:233955}',
    quest = 87446,
    location = L['in_cave'],
    pois = {Entrance({42785666})},
    rewards = {Transmog({item = 233955, slot = L['2h_axe']})}
})

map.nodes[40284188] = Treasure({
    label = '{item:233957}',
    quest = 86764,
    rewards = {Transmog({item = 233957, slot = L['offhand']})}
})

map.nodes[39405340] = Treasure({
    label = '{item:233831}',
    quest = 86767,
    location = L['in_building'],
    rewards = {Transmog({item = 233831, slot = L['dagger']})}
})

map.nodes[41704600] = Treasure({
    label = '{item:233916}',
    quest = 86766,
    location = L['in_building'],
    rewards = {Transmog({item = 233916})}
})

tfv.nodes[26502340] = Treasure({
    label = '{item:233834}',
    note = L['stone_carvers_scamseax_note'],
    quest = 86732,
    requires = ns.requirement.Spell(1216785),
    rewards = {Transmog({item = 233834, slot = L['dagger']})},
    pois = {
        POI({points = {28037055, 32197949, 35487877}, color = 'Yellow'})
    }
})


map.nodes[57937837] = Treasure({
    label = '{item:232439}',
    note = L['flame_blessed_iron_item'],
    quest = 85716,
    rewards = {Item({item = 232439, quest = 85716})}
})

map.nodes[60726280] = Treasure({
    label = '{item:228665}',
    note = L['flame_blessed_iron_item'],
    quest = 84547,
    rewards = {Item({item = 228665, quest = 84547})}
})


map.nodes[67557351] = Treasure({
    label = L['unsolved_amethyst_runelock'],
    location = L['in_small_cave'],
    quest = 84839,
    rewards = {Transmog({item = 229026, type = L['leather']})}
})

map.nodes[74035329] = Treasure({
    label = L['barnacle_encrusted_chest'],
    location = L['in_water'],
    quest = 86765,
    rewards = {Transmog({item = 233910})}
})

map.nodes[62449084] = Treasure({
    label = L['bilge_rat_supply_chest'],
    note = L['bilge_rat_supply_chest_note'],
    pois = {
        POI({59796910}),
        Path({59796910, 62449084})
    },
    quest = 84529,
    sublabel = L['pirate_sublabel'],
    requires = ns.requirement.Item(228621)
})

map.nodes[68409440] = Treasure({
    label = L['pilfered_earthen_chest'],
    location = L['in_water'],
    quest = 84527,
    sublabel = L['naga_sublabel'],
    rewards = {Transmog({item = 229181, slot = L['2h_mace']})}
})


map.nodes[69984855] = Vendor({
    id = 234390,
    note = L['soweezi_note'],
    rewards = {
        Mount({item = 233058, id = 2333, count = 10000}),
        Toy({item = 234473, count = 750}),
        Pet({item = 234395, id = 4727, count = 750})
    }
})


local ThunderousFragmentItem = Class('TurbulentFragment', Item, {item = 232605})

function ThunderousFragmentItem:GetStatus()
    local count = C_Item.GetItemCount(self.item, true)
    return count >= 5 and Green(count .. '/5') or Red(count .. '/5')
end

function ThunderousFragmentItem:IsObtained()
    if ns.PlayerHasItem(232605, 5) then return true end
    if ns.PlayerHasItem(232573, 1) then return true end
    if C_QuestLog.IsQuestFlaggedCompleted(85803) then return true end
    return false
end

local RunedStormChest = Class('RunedStormChest', Collectible, {
    icon = 'chest_rd',
    group = ns.groups.RUNED_STORM_CHEST,
    scale = 1.3,
    label = L['runed_storm_chest_label'],
    note = L['runed_storm_chest_note'],
    requires = ns.requirement.Quest(84726),
    rewards = {
        Achievement({
            id = 41131,
            criteria = {
                id = 1,
                qty = true,
                suffix = L['runed_storm_chest_suffix']
            }
        }), ThunderousFragmentItem()
    }
})

map.nodes[37327537] = RunedStormChest()
map.nodes[39094415] = RunedStormChest()
map.nodes[42131643] = RunedStormChest()
map.nodes[49201734] = RunedStormChest()
map.nodes[49667597] = RunedStormChest()
map.nodes[51906550] = RunedStormChest()
map.nodes[52887066] = RunedStormChest()
map.nodes[53145443] = RunedStormChest()
map.nodes[57548578] = RunedStormChest()
map.nodes[59632015] = RunedStormChest()
map.nodes[59736908] = RunedStormChest()
map.nodes[60675264] = RunedStormChest()
map.nodes[61076286] = RunedStormChest()
map.nodes[61944401] = RunedStormChest()
map.nodes[67956202] = RunedStormChest()
map.nodes[49115830] = RunedStormChest()
map.nodes[53774468] = RunedStormChest()

map.nodes[51523734] = RunedStormChest({
    location = L['in_cave'],
    pois = {Entrance({50594160})}
})

map.nodes[50211220] = RunedStormChest({
    location = L['in_cave'],
    pois = {Entrance({45992076})}
})

map.nodes[30217601] = RunedStormChest({storm = 1})
map.nodes[38782007] = RunedStormChest({storm = 1})
map.nodes[38924068] = RunedStormChest({storm = 1})
map.nodes[39965215] = RunedStormChest({storm = 1})
map.nodes[42244737] = RunedStormChest({storm = 1})
map.nodes[44087329] = RunedStormChest({storm = 1})
map.nodes[45096265] = RunedStormChest({storm = 1})
map.nodes[49297262] = RunedStormChest({storm = 1})
map.nodes[51564836] = RunedStormChest({storm = 1})
map.nodes[55596719] = RunedStormChest({storm = 1})
map.nodes[56555508] = RunedStormChest({storm = 1})
map.nodes[61964466] = RunedStormChest({storm = 1})
map.nodes[63708514] = RunedStormChest({storm = 1})

map.nodes[67317820] = RunedStormChest({
    storm = 1,
    location = L['in_small_cave'],
    pois = {Entrance({66227823})}
})

tfv.nodes[29207358] = RunedStormChest({storm = 2})
tfv.nodes[31792774] = RunedStormChest({storm = 2})
tfv.nodes[44406609] = RunedStormChest({storm = 2})
tfv.nodes[64005061] = RunedStormChest({storm = 2})



local Thrayir = Class('Thrayir', Collectible, {
    icon = 897087,
    label = '{item:232639}',
    rewards = {Mount({item = 232639, id = 2322})},
    storm = 2
})

function Thrayir.getters:note()
    local function getStatus(runekeyQuest, runekeyItem)
        if runekeyQuest then
            local quest = C_QuestLog.IsQuestFlaggedCompleted(runekeyQuest)
            if quest then return ns.status.Green('1/1') end
        end
        local item = ns.PlayerHasItem(runekeyItem, 1)
        if item then return ns.status.Green('1/1') end
        return ns.status.Red('0/1')
    end

    local runekeys = {
        [232569] = {note = L['cyclonic_runekey_note'], quest = 85800},
        [232570] = {note = L['turbulent_runekey_note'], quest = 85799},
        [232571] = {note = L['whirling_runekey_note'], quest = 85802},
        [232572] = {note = L['torrential_runekey_note'], quest = 85801},
        [232573] = {note = L['thunderous_runekey_note'], quest = 85803}
    }

    local note = L['thrayir_note_start']
    for item, runekey in pairs(runekeys) do
        local str = '{item:' .. item .. '}\n' .. runekey.note
        local status = getStatus(runekey.quest, item)
        note = note .. '\n\n' .. status .. ' ' .. str
    end
    return note
end

tfv.nodes[72506132] = Thrayir()

local TurbulentFragmentItem = Class('TurbulentFragment', Item, {item = 234327})

function TurbulentFragmentItem:GetStatus()
    local count = C_Item.GetItemCount(self.item, true)
    return count >= 3 and Green(count .. '/3') or Red(count .. '/3')
end

local TurbulentFragment = Class('TurbulentFragment', ns.node.Node, {
    icon = 1385913,
    label = '{item:234327}',
    storm = 1,
    rewards = {TurbulentFragmentItem()}
})

map.nodes[38195178] = TurbulentFragment({
    location = L['turbulent_fragment_a'],
    quest = 86436
})

map.nodes[67087844] = TurbulentFragment({
    location = L['turbulent_fragment_b'],
    quest = 86437
})

map.nodes[52393859] = TurbulentFragment({
    location = L['turbulent_fragment_c'],
    pois = {Entrance({50644142})},
    quest = 86435
})


local PristmaticSnapdragon = Class('PristmaticSnapdragon', Collectible, {
    icon = 2027958,
    quest = {
        86482,
        86483,
        86484,
        86485
    },
    requires = ns.requirement.Quest(84726),
    rewards = {
        Mount({item = 233489, id = 2469})
    },
    storm = 3
})

function PristmaticSnapdragon.getters:label()
    if C_QuestLog.IsQuestFlaggedCompleted(self.quest[1]) then
        return '{npc:235237}'
    end
    if C_QuestLog.IsQuestFlaggedCompleted(self.quest[2]) then
        return '{npc:235243}'
    end
    if C_QuestLog.IsQuestFlaggedCompleted(self.quest[3]) then
        return '{npc:235250}'
    end
    return '{npc:235216}'
end

function PristmaticSnapdragon.getters:note()
    local function getText(questName)
        local icon = ns.GetIconLink('quest_ay', 12)
        local name = ns.color.Yellow('[' .. questName .. ']')
        return icon .. name
    end

    local quest1 = getText(L['pris_quest_1'])
    local quest2 = getText(L['pris_quest_2'])
    local quest3 = getText(L['pris_quest_3'])
    local quest4 = getText(L['pris_quest_4'])
    local day1 = format(L['prismatic_day'], 1)
    local day4 = format(L['prismatic_day'], 4)
    local day7 = format(L['prismatic_day'], 7)
    local day10 = format(L['prismatic_day'], 10)
    local note = L['prismatic_snapdragon_note_start'] .. '\n'
    note = note .. QuestStatus(self.quest[1], day1, quest1)
    note = note .. QuestStatus(self.quest[2], day4, quest2)
    note = note .. QuestStatus(self.quest[3], day7, quest3)
    note = note .. QuestStatus(self.quest[4], day10, quest4)
    return note
end

map.nodes[71004862] = PristmaticSnapdragon()


map.nodes[39305424] = Collectible({
    fgroup = 'marmaduke',
    icon = 4048816,
    label = '{item:233027}',
    note = L['marmaduke_note'],
    quest = 86240,
    requires = ns.requirement.Quest(85573),
    rewards = {Item({item = 233027, bag = true})}
})

map.nodes[52834591] = Collectible({
    fgroup = 'marmaduke',
    icon = 5279603,
    label = '{npc:234365}',
    note = L['marmaduke_note'],
    quest = 86240,
    requires = ns.requirement.Quest(85573)
})

map.nodes[68324496] = Collectible({
    fgroup = 'marmaduke',
    icon = 5279603,
    label = '{npc:234365}',
    note = L['marmaduke_note'],
    quest = 86261,
    requires = ns.requirement.Quest(85573),
    rewards = {Pet({item = 233056, id = 4708})},
    pois = {
        Path({Circle({origin = 39305424, radius = 2})}),
        Path({Circle({origin = 52834591, radius = 2})})
    }
})
