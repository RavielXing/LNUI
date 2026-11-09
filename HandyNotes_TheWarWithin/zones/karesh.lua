local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local SkyridingGlyph = ns.node.SkyridingGlyph
local Node = ns.node.Node

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI

local QuestStatus = ns.tooltip.QuestStatus


local taz = Map({id = 2472, settings = true})
local map = Map({id = 2371, settings = true})

local tfc = Map({id = 2460, settings = false, secret = true})
local wok = Map({id = 2465, settings = false, secret = true})
local tmt = Map({id = 2463, settings = false, secret = true})


local ReshiiWraps = Class('ReshiiWraps', ns.requirement.Requirement)

function ReshiiWraps:Initialize(definitionID, nodeID)
    local definitionInfo = C_Traits.GetDefinitionInfo(definitionID)
    self.text = definitionInfo and definitionInfo.overrideName or UNKNOWN
    self.type = '{item:235499}'
    self.nodeID = nodeID
end

function ReshiiWraps:IsMet()
    local configID = C_Traits.GetConfigIDByTreeID(1115)
    if not configID then return false end
    local nInfo = C_Traits.GetNodeInfo(configID, self.nodeID)
    return nInfo and nInfo.ranksPurchased and nInfo.ranksPurchased > 0
end


taz.nodes[72948327] = Rare({
    id = 232098,
    quest = 90587,
    parent = {
        id = map.id,
        pois = {
            Path({73658421, 73258427, 72158471, 71718522, 71538576, 71638622})
        }
    },
    pois = {Path({81987555, 80167580, 75177783, 73188013, 72388259, 72838465})},
    rewards = {
        Achievement({id = 42761, criteria = 106331}),
        Reputation({id = 2658, gain = 15, quest = 90676}),
        Transmog({item = 239477, slot = L['plate']}),
        Toy({item = 242323}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239460, slot = L['leather']}),
        Transmog({item = 239455, slot = L['cloth']})
    }
})

map.nodes[75233098] = Rare({
    id = 245998,
    note = L['heka_tamos_note'],
    quest = 91276,
    rewards = {
        Achievement({id = 42761, criteria = 106334}),
        Reputation({id = 2658, gain = 15, quest = 91422}),
        Pet({item = 245272, id = 4846})
    }
})

map.nodes[63824363] = RareElite({
    id = 232128,
    quest = 90596,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106245}),
        Achievement({id = 42736, criteria = 106245}),
        Reputation({id = 2658, gain = 15, quest = 90685})
    }
})

map.nodes[66314258] = Rare({
    id = 232077,
    requires = ns.requirement.Spell(1214374),
    pois = {Path({67963990, 65604364})},
    quest = 90586,
    rewards = {
        Achievement({id = 42761, criteria = 106335}),
        Reputation({id = 2658, gain = 15, quest = 90675}),
        Transmog({item = 239475, slot = L['plate']}),
        Transmog({item = 239462, slot = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239448, slot = L['cloth']})
    }
})

map.nodes[54055884] = Rare({
    id = 245997,
    quest = 91275,
    rewards = {
        Achievement({id = 42761, criteria = 106336}),
        Reputation({id = 2658, gain = 15, quest = 91421}),
        Pet({item = 245214, id = 4838})
    }
})

map.nodes[54455445] = RareElite({
    id = 231981,
    quest = 90594,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106337}),
        Reputation({id = 2658, gain = 15, quest = 90594})
    }
})

map.nodes[56205058] = Rare({
    id = 232108,
    quest = 90588,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106338}),
        Reputation({id = 2658, gain = 15, quest = 90677}),
        Transmog({item = 239450, slot = L['cloth']}),
        Pet({item = 244915, id = 4834}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239472, slot = L['plate']}),
        Transmog({item = 239457, slot = L['leather']})
    }
})

map.nodes[52782081] = RareElite({
    id = 232127,
    quest = 90595,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106339}),
        Reputation({id = 2658, gain = 15, quest = 90684})
    }
})

map.nodes[45782425] = Rare({
    id = 232182,
    requires = ns.requirement.Spell(1214374),
    quest = 90590,
    rewards = {
        Achievement({id = 42761, criteria = 106341}),
        Reputation({id = 2658, gain = 15, quest = 90679}),
        Transmog({item = 239464, slot = L['mail']}),
        Transmog({item = 239449, slot = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239478, slot = L['plate']})
    }
})

map.nodes[50536469] = Rare({
    id = 232189,
    requires = ns.requirement.Spell(1214374),
    quest = 90591,
    rewards = {
        Achievement({id = 42761, criteria = 106342}),
        Reputation({id = 2658, gain = 15, quest = 90680}),
        Transmog({item = 239476, slot = L['plate']}),
        Transmog({item = 239471, slot = L['mail']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239459, slot = L['leather']})
    }
})

map.nodes[72205557] = Rare({
    id = 232006,
    requires = ns.requirement.Spell(1214374),
    quest = 90585,
    rewards = {
        Achievement({id = 42761, criteria = 106343}),
        Reputation({id = 2658, gain = 15, quest = 90673}),
        Transmog({item = 239458, slot = L['leather']}),
        Transmog({item = 239453, slot = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239465, slot = L['mail']})
    }
})

map.nodes[54174911] = Rare({
    id = 232129,
    quest = 90583,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106344}),
        Reputation({id = 2658, gain = 15, quest = 90674}),
        Transmog({item = 239474, slot = L['plate']}),
        Transmog({item = 239452, slot = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239469, slot = L['mail']})
    }
})

map.nodes[76754219] = Rare({
    id = 232193,
    quest = 90592,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106345}),
        Reputation({id = 2658, gain = 15, quest = 90681}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239466, slot = L['mail']}),
        Transmog({item = 239461, slot = L['leather']})
    }
})

map.nodes[74043254] = RareElite({
    id = 234845,
    note = L['sthaarbs_note'],
    pois = {POI({75813291})},
    quest = 91293,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 42761, criteria = 106346}),
        Reputation({id = 2658, gain = 15, quest = 91431}),
        Mount({item = 246160, id = 2603})
    }
})

map.nodes[52705660] = Rare({
    id = 232111,
    requires = ns.requirement.Spell(1214374),
    quest = 90589,
    rewards = {
        Achievement({id = 42761, criteria = 106347}),
        Reputation({id = 2658, gain = 15, quest = 90678}),
        Transmog({item = 239467, slot = L['mail']}),
        Pet({item = 245254, id = 4842}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239479, slot = L['plate']}),
        Transmog({item = 239454, slot = L['cloth']})
    }
})

map.nodes[70144983] = Rare({
    id = 232195,
    requires = ns.requirement.Spell(1214374),
    quest = 90593,
    rewards = {
        Achievement({id = 42761, criteria = 106348}),
        Reputation({id = 2658, gain = 15, quest = 90682}),
        Transmog({item = 239473, slot = L['plate']}),
        Transmog({item = 239456, slot = L['leather']}),
        Mount({item = 246067, id = 2601}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239470, slot = L['mail']})
    }
})

map.nodes[65144998] = Rare({
    id = 232199,
    requires = ns.requirement.Spell(1214374),
    quest = 90584,
    rewards = {
        Achievement({id = 42761, criteria = 106349}),
        Reputation({id = 2658, gain = 15, quest = 90672}),
        Transmog({item = 239468, slot = L['mail']}),
        Transmog({item = 239451, slot = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239463, slot = L['leather']})
    }
})


map.nodes[71402760] = RareElite({
    id = 231229,
    note = L['translocated_gorger_note'],
    quest = 84993,
    rewards = {
        Section(L['shared_drops']),
        Transmog({item = 240121, slot = L['shield']}),
        Transmog({item = 240111, slot = L['1h_axe']}),
        Transmog({item = 240112, slot = L['dagger']}),
        Transmog({item = 240113, slot = L['dagger']}),
        Transmog({item = 240114, slot = L['1h_mace']}),
        Transmog({item = 240115, slot = L['1h_mace']}),
        Transmog({item = 240116, slot = L['1h_sword']}),
        Transmog({item = 240117, slot = L['wand']}),
        Transmog({item = 240118, slot = L['polearm']}),
        Transmog({item = 240119, slot = L['staff']}),
        Transmog({item = 240120, slot = L['offhand']}),
        Spacer(), Item({item = 246240, weekly = 91309}),
        Mount({item = 246159, id = 2602})
    }
})

map.nodes[50605410] = RareElite({
    id = 234970,
    note = L['translocated_gorger_note'],
    quest = 86447,
    rewards = {
        Section(L['shared_drops']),
        Transmog({item = 240121, slot = L['shield']}),
        Transmog({item = 240111, slot = L['1h_axe']}),
        Transmog({item = 240112, slot = L['dagger']}),
        Transmog({item = 240113, slot = L['dagger']}),
        Transmog({item = 240114, slot = L['1h_mace']}),
        Transmog({item = 240115, slot = L['1h_mace']}),
        Transmog({item = 240116, slot = L['1h_sword']}),
        Transmog({item = 240117, slot = L['wand']}),
        Transmog({item = 240118, slot = L['polearm']}),
        Transmog({item = 240119, slot = L['staff']}),
        Transmog({item = 240120, slot = L['offhand']}),
        Spacer(), Item({item = 246240, weekly = 91310}),
        Mount({item = 246159, id = 2602})
    }
})

map.nodes[49506420] = RareElite({
    id = 235087,
    note = L['translocated_gorger_note'],
    quest = 86464,
    rewards = {
        Section(L['shared_drops']),
        Transmog({item = 240121, slot = L['shield']}),
        Transmog({item = 240111, slot = L['1h_axe']}),
        Transmog({item = 240112, slot = L['dagger']}),
        Transmog({item = 240113, slot = L['dagger']}),
        Transmog({item = 240114, slot = L['1h_mace']}),
        Transmog({item = 240115, slot = L['1h_mace']}),
        Transmog({item = 240116, slot = L['1h_sword']}),
        Transmog({item = 240117, slot = L['wand']}),
        Transmog({item = 240118, slot = L['polearm']}),
        Transmog({item = 240119, slot = L['staff']}),
        Transmog({item = 240120, slot = L['offhand']}),
        Spacer(), Item({item = 246240, weekly = 91311}),
        Mount({item = 246159, id = 2602})
    }
})

taz.nodes[27507230] = RareElite({
    id = 235104,
    note = L['translocated_gorger_note'],
    parent = map.id,
    quest = 86465,
    rewards = {
        Section(L['shared_drops']),
        Transmog({item = 240121, slot = L['shield']}),
        Transmog({item = 240111, slot = L['1h_axe']}),
        Transmog({item = 240112, slot = L['dagger']}),
        Transmog({item = 240113, slot = L['dagger']}),
        Transmog({item = 240114, slot = L['1h_mace']}),
        Transmog({item = 240115, slot = L['1h_mace']}),
        Transmog({item = 240116, slot = L['1h_sword']}),
        Transmog({item = 240117, slot = L['wand']}),
        Transmog({item = 240118, slot = L['polearm']}),
        Transmog({item = 240119, slot = L['staff']}),
        Transmog({item = 240120, slot = L['offhand']}),
        Spacer(), Item({item = 246240, weekly = 91312}),
        Mount({item = 246159, id = 2602})
    }
})


taz.nodes[71135712] = RareElite({
    id = 238540,
    parent = map.id,
    quest = 90698,
    requires = ns.requirement.Item(236967),
    rewards = {
        Achievement({id = 42761, criteria = 106333}),
        Achievement({id = 41980, criteria = 104425}),
        Reputation({id = 2658, gain = 15, quest = 90699}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239478, slot = L['plate']}),
        Transmog({item = 239465, slot = L['mail']}),
        Transmog({item = 239469, slot = L['mail']}),
        Transmog({item = 239463, slot = L['leather']}),
        Transmog({item = 239454, slot = L['cloth']})
    }
})

map.nodes[49152824] = RareElite({
    id = 238144,
    quest = 90687,
    requires = ns.requirement.Item(236353),
    rewards = {
        Achievement({id = 41980, criteria = 104427}),
        Reputation({id = 2658, gain = 15, quest = 90688})
    }
})

taz.nodes[35053647] = RareElite({
    id = 241956,
    parent = map.id,
    quest = 90696,
    requires = ns.requirement.Item(239314),
    rewards = {
        Achievement({id = 42761, criteria = 106332}),
        Achievement({id = 41980, criteria = 104424}),
        Reputation({id = 2658, gain = 15, quest = 90697})
    }
})

map.nodes[48441696] = RareElite({
    id = 238536,
    quest = 90689,
    requires = ns.requirement.Item(236957),
    rewards = {
        Achievement({id = 41980, criteria = 104428}),
        Reputation({id = 2658, gain = 15, quest = 90691})
    }
})

map.nodes[42505755] = RareElite({
    id = 241920,
    quest = 90692,
    requires = ns.requirement.Item(239276),
    rewards = {
        Achievement({id = 41980, criteria = 104426}),
        Reputation({id = 2658, gain = 15, quest = 90693}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239472, slot = L['plate']}),
        Transmog({item = 239466, slot = L['mail']}),
        Transmog({item = 239460, slot = L['leather']}),
        Transmog({item = 239459, slot = L['leather']}),
        Transmog({item = 239448, slot = L['cloth']})
    }
})

taz.nodes[31155818] = RareElite({
    id = 238384,
    parent = map.id,
    quest = 90694,
    requires = ns.requirement.Item(236753),
    rewards = {
        Achievement({id = 41980, criteria = 104429}),
        Reputation({id = 2658, gain = 15, quest = 90695}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 239479, slot = L['plate']}),
        Transmog({item = 239470, slot = L['mail']}),
        Transmog({item = 239457, slot = L['leather']}),
        Transmog({item = 239461, slot = L['leather']}),
        Transmog({item = 239455, slot = L['cloth']})
    }
})


map.nodes[76114526] = Treasure({
    note = L['gift_of_the_brothers_note'],
    pois = {
        POI({
            color = 'Red',
            label = '{npc:234112}',
            quest = 86066,
            points = {68304530}
        }), POI({
            color = 'Yellow',
            label = '{npc:234113}',
            quest = 86067,
            points = {69806050}
        }), POI({
            color = 'Green',
            label = '{npc:234075}',
            quest = 86065,
            points = {75503980}
        })
    },
    quest = {85958, 85959},
    rewards = {
        Achievement({id = 42741, criteria = 106270}),
        Transmog({item = 248199, type = L['offhand']})
    }

})

map.nodes[60903835] = Treasure({
    note = L['ancient_coffer_note'],
    pois = {
        POI({
            color = 'Red',
            label = '{item:233794}',
            points = {66564480}
        }), POI({
            color = 'Yellow',
            label = '{item:233799}',
            points = {76233122}
        })
    },
    quest = 86416,
    requires = {ns.requirement.Item(233794), ns.requirement.Item(233799)},
    rewards = {
        Achievement({id = 42741, criteria = 106271}),
        Pet({item = 245269, id = 4845, count = 1})
    }
})

map.nodes[69745231] = Treasure({
    quest = 85837,
    rewards = {Achievement({id = 42741, criteria = 106272})}
})

taz.nodes[47766265] = Treasure({
    note = L['mailroom_distribution_note'],
    parent = map.id,
    pois = {POI({points = {46676445, 47456925, 48656722, 48326555}})},
    quest = 86467,
    rewards = {
        Achievement({id = 42741, criteria = 106273}), Toy({item = 245970})
    }
})

map.nodes[64104398] = Treasure({
    quest = 86492,
    rewards = {
        Achievement({id = 42741, criteria = 106244}),
        Achievement({id = 42736, criteria = 106244})
    }
})

map.nodes[60544213] = Treasure({
    quest = 86301,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 42741, criteria = 106274})}
})

map.nodes[65346362] = Treasure({
    quest = 86304,
    rewards = {Achievement({id = 42741, criteria = 106275})}
})

map.nodes[70204773] = Treasure({
    quest = 86306,
    note = L['in_cave'],
    rewards = {Achievement({id = 42741, criteria = 106276})},
    pois = {Entrance({68794783})}
})

map.nodes[75065534] = Treasure({
    quest = 86308,
    rewards = {Achievement({id = 42741, criteria = 108722})}
})

map.nodes[77782787] = Treasure({
    quest = 86322,
    rewards = {
        Achievement({id = 42741, criteria = 106277}),
        Pet({item = 243158, id = 4813, count = 1})
    }
})

map.nodes[58653434] = Treasure({
    quest = 86323,
    rewards = {
        Achievement({id = 42741, criteria = 106278}),
        Transmog({item = 246295, type = L['1h_mace']})
    }
})

local AbandonedLockbox = Class('AbandonedLockbox', Treasure, {
    note = L['multiple_spawns'],
    quest = 92348,
    fgroup = 'abandoned_lockbox',
    rewards = {
        Achievement({id = 42741, criteria = 108723}),
        Transmog({item = 246299, type = L['1h_sword']})
    }
})

map.nodes[53985926] = AbandonedLockbox()
map.nodes[60106090] = AbandonedLockbox()
map.nodes[53955496] = AbandonedLockbox()
map.nodes[59755372] = AbandonedLockbox()
map.nodes[58643431] = AbandonedLockbox()

local LightlyDentedLuggage = Class('LightlyDentedLuggage', Treasure, {
    note = L['multiple_spawns'],
    quest = 91352,
    fgroup = 'lightly_dented_luggage',
    rewards = {Achievement({id = 42741, criteria = 106279})}
})

map.nodes[53706405] = LightlyDentedLuggage()
map.nodes[54956245] = LightlyDentedLuggage()
map.nodes[55696415] = LightlyDentedLuggage()

map.nodes[54462444] = Treasure({
    quest = 85840,
    rewards = {
        Achievement({id = 42741, criteria = 106280}),
        Transmog({item = 246297, type = L['staff']})
    }
})

map.nodes[52096833] = Treasure({
    quest = 89378,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106224}),
        Achievement({id = 42730, criteria = 106224, oneline = true}),
        Transmog({item = 246293, type = L['shield']})

    }
})

map.nodes[52504677] = Treasure({
    quest = 90511,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106281}),
        Transmog({item = 243002, type = L['1h_axe']})
    }

})

taz.nodes[23694682] = Treasure({
    parent = map.id,
    quest = 90512,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106296}),
        Transmog({item = 243003, type = L['polearm']})
    }
})

map.nodes[77994894] = Treasure({
    quest = 90514,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106283}),
        Transmog({item = 243004, type = L['shield']})
    }
})

map.nodes[51056509] = Treasure({
    quest = 90522,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106284}),
        Achievement({id = 42738, oneline = true}),
        Transmog({item = 243005, type = L['2h_sword']})
    }
})

map.nodes[78346154] = Treasure({
    quest = 90515,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106285}),
        Transmog({item = 243006, type = L['staff']})
    }
})

map.nodes[49201805] = Treasure({
    quest = 90527,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106286}),
        Transmog({item = 243008, type = L['1h_mace']})
    }
})

map.nodes[80725267] = Treasure({
    quest = 90521,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106287}),
        Transmog({item = 243009, type = L['offhand']})
    }
})

map.nodes[64434269] = Treasure({
    quest = 90532,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {Achievement({id = 42741, criteria = 106288})}
})

map.nodes[58432259] = Treasure({
    pois = {Entrance({56892408})},
    quest = 91055,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106289}),
        Transmog({item = 245667, type = L['warglaive']})
    }
})

taz.nodes[47476998] = Treasure({
    parent = map.id,
    quest = 91056,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106290}),
        Transmog({item = 245669, type = L['wand']})
    }
})

map.nodes[50823534] = Treasure({
    quest = 91057,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106291}),
        Achievement({id = 42738, oneline = true}),
        Transmog({item = 245671, type = L['1h_sword']})
    }
})

taz.nodes[65161472] = Treasure({
    parent = map.id,
    quest = 91058,
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135401, 105870)
    },
    rewards = {
        Achievement({id = 42741, criteria = 106292}),
        Transmog({item = 245673, type = L['gun']})
    }
})


map.nodes[61003870] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106183})}
})

map.nodes[46505840] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106184})}
})

map.nodes[54702340] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106185})}
})

map.nodes[76504630] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106186})}
})

map.nodes[54705320] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106187})}
})

map.nodes[44001700] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106188})}
})

taz.nodes[55106750] = SkyridingGlyph({
    parent = map.id,
    rewards = {Achievement({id = 42727, criteria = 106189})}
})

map.nodes[74003250] = SkyridingGlyph({
    rewards = {Achievement({id = 42727, criteria = 106190})}
})


local KareshLore = Class('karesh_lore_hunter', Collectible,
    {group = ns.groups.KARESH_LORE_HUNTER, icon = 1723993})

taz.nodes[36795807] = KareshLore({
    parent = map.id,
    quest = 91649,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 60890, criteria = 107306}),
        Reputation({id = 2658, gain = 250, quest = 91649})
    }
})

map.nodes[49632676] = KareshLore({
    quest = 91643,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 60890, criteria = 107307}),
        Reputation({id = 2658, gain = 250, quest = 91643})
    }
})

map.nodes[42292093] = KareshLore({
    quest = 91646,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 60890, criteria = 107308}),
        Reputation({id = 2658, gain = 250, quest = 91646})
    }
})

map.nodes[72122941] = KareshLore({
    quest = 91647,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 60890, criteria = 107309}),
        Reputation({id = 2658, gain = 250, quest = 91647})
    }
})

taz.nodes[38234562] = KareshLore({
    parent = map.id,
    quest = 91687,
    requires = ns.requirement.Spell(1214374),
    rewards = {
        Achievement({id = 60890, criteria = 107310}),
        Reputation({id = 2658, gain = 250, quest = 91687})
    }
})

taz.nodes[46321858] = KareshLore({
    parent = map.id,
    quest = 91645,
    rewards = {
        Achievement({id = 60890, criteria = 107311}),
        Reputation({id = 2658, gain = 250, quest = 91645})
    }
})

taz.nodes[37282570] = KareshLore({
    parent = map.id,
    quest = 91640,
    rewards = {
        Achievement({id = 60890, criteria = 107312}),
        Reputation({id = 2658, gain = 250, quest = 91640})
    }
})

taz.nodes[58459150] = KareshLore({
    parent = map.id,
    quest = 91642,
    rewards = {
        Achievement({id = 60890, criteria = 107315}),
        Reputation({id = 2658, gain = 250, quest = 91642})
    }
})

taz.nodes[41683982] = KareshLore({
    parent = map.id,
    quest = 91648,
    rewards = {
        Achievement({id = 60890, criteria = 107314}),
        Reputation({id = 2658, gain = 250, quest = 91648})
    }
})

map.nodes[48925715] = KareshLore({
    quest = 91686,
    rewards = {
        Achievement({id = 60890, criteria = 107313}),
        Reputation({id = 2658, gain = 250, quest = 91686})
    }
})


local Purrkins = Class('purrkins', Collectible, {
    group = ns.groups.PURRKINS,
    icon = 3742947,
    note = L['purrkins_note']
})

map.nodes[48776248] = Purrkins({
    pois = {
        Path({
            48796221, 48766249, 48516292, 48476313, 48246256, 48076234,
            47846249, 47616252, 47326228, 47406197, 47906154, 48166151,
            48376160, 48556179, 48786221, 48776248, 48496295, 48796221
        })
    },
    rewards = {Achievement({id = 42729, criteria = 106220})}
})

map.nodes[73172374] = Purrkins({
    rewards = {Achievement({id = 42729, criteria = 106225})}
})

map.nodes[70245426] = Purrkins({
    location = L['in_a_tree'],
    rewards = {Achievement({id = 42729, criteria = 106226})},
    sublabel = L['kareshire_sublabel']
})

map.nodes[50355920] = Purrkins({
    rewards = {Achievement({id = 42729, criteria = 106221})},
    sublabel = L['little_ms_phaser_sublabel']
})

taz.nodes[61015552] = Purrkins({
    parent = map.id,
    rewards = {Achievement({id = 42729, criteria = 106222})}
})

map.nodes[47613738] = Purrkins({
    requires = ns.requirement.Spell(1214374),
    rewards = {Achievement({id = 42729, criteria = 106223})}
})


local PhaseOrb = Class('phaseorb', Collectible, {
    group = ns.groups.PHASE_LOST_AND_FOUND,
    icon = 'peg_bl',
    scale = 1.25,
    label = L['phaseorb_label'],
    note = L['phaseorb_note'],
    requires = {
        ns.requirement.Spell(1214374),
        ReshiiWraps(135403, 105872)
    },
    rewards = {
        Achievement({
            id = 61017,
            criteria = {
                107806, 107807, 107808, 107809, 107810, 107811, 107812, 107813,
                107814, 107815, 107816, 107817, 107818, 107819, 107820, 107821,
                107822, 107823, 107824, 107825, 107826, 107827,
                107828, 107829, 107830, 107831, 107832, 107833
            }
        })
    }
})

map.nodes[43142148] = PhaseOrb()
map.nodes[43072156] = PhaseOrb()
map.nodes[44231681] = PhaseOrb()
map.nodes[45745153] = PhaseOrb()
map.nodes[47171579] = PhaseOrb()
map.nodes[47181578] = PhaseOrb()
map.nodes[47733728] = PhaseOrb()
map.nodes[47806085] = PhaseOrb()
map.nodes[48603845] = PhaseOrb()
map.nodes[48892670] = PhaseOrb()
map.nodes[48985746] = PhaseOrb()
map.nodes[49341897] = PhaseOrb()
map.nodes[50113620] = PhaseOrb()
map.nodes[50495412] = PhaseOrb()
map.nodes[50573510] = PhaseOrb()
map.nodes[50953671] = PhaseOrb()
map.nodes[51026912] = PhaseOrb()
map.nodes[51176774] = PhaseOrb()
map.nodes[52176488] = PhaseOrb()
map.nodes[53362057] = PhaseOrb()
map.nodes[53734838] = PhaseOrb()
map.nodes[54326317] = PhaseOrb()
map.nodes[54505016] = PhaseOrb()
map.nodes[54916381] = PhaseOrb()
map.nodes[55285545] = PhaseOrb()
map.nodes[56002153] = PhaseOrb()
map.nodes[56552093] = PhaseOrb()
map.nodes[57902393] = PhaseOrb()
map.nodes[58742099] = PhaseOrb()
map.nodes[58935751] = PhaseOrb()
map.nodes[59416044] = PhaseOrb()
map.nodes[59842272] = PhaseOrb()
map.nodes[60352841] = PhaseOrb()
map.nodes[60514201] = PhaseOrb()
map.nodes[60525549] = PhaseOrb()
map.nodes[60602968] = PhaseOrb()
map.nodes[61082734] = PhaseOrb()
map.nodes[61162324] = PhaseOrb()
map.nodes[61203920] = PhaseOrb()
map.nodes[62594165] = PhaseOrb()
map.nodes[62582407] = PhaseOrb()
map.nodes[63003911] = PhaseOrb()
map.nodes[63984597] = PhaseOrb()
map.nodes[64865224] = PhaseOrb()
map.nodes[64905495] = PhaseOrb()
map.nodes[66054880] = PhaseOrb()
map.nodes[68824791] = PhaseOrb()
map.nodes[69755531] = PhaseOrb()
map.nodes[70206061] = PhaseOrb()
map.nodes[70263197] = PhaseOrb()
map.nodes[72711232] = PhaseOrb()
map.nodes[72791006] = PhaseOrb()
map.nodes[73985749] = PhaseOrb()
map.nodes[75713442] = PhaseOrb()
map.nodes[75963255] = PhaseOrb()
map.nodes[76035820] = PhaseOrb()
map.nodes[77243801] = PhaseOrb()
map.nodes[78374889] = PhaseOrb()
map.nodes[78762917] = PhaseOrb()
map.nodes[80405123] = PhaseOrb()
taz.nodes[34935795] = PhaseOrb({parent = map.id})
taz.nodes[39613240] = PhaseOrb({parent = map.id})
taz.nodes[40126818] = PhaseOrb({parent = map.id})
taz.nodes[42835032] = PhaseOrb({parent = map.id})
taz.nodes[44322686] = PhaseOrb({parent = map.id})
taz.nodes[44323460] = PhaseOrb({parent = map.id})
taz.nodes[44383470] = PhaseOrb({parent = map.id})
taz.nodes[53226055] = PhaseOrb({parent = map.id})
taz.nodes[55813363] = PhaseOrb({parent = map.id})
taz.nodes[56468678] = PhaseOrb({parent = map.id})
taz.nodes[60415720] = PhaseOrb({parent = map.id})
taz.nodes[61128910] = PhaseOrb({parent = map.id})
taz.nodes[62132931] = PhaseOrb({parent = map.id})


local Zoturu = Class('zotutu', Collectible, {
    id = 245344,
    icon = 3802394,
    requires = ns.requirement.Reputation(2736, 8, true),
    rewards = {
        Mount({item = 186639, id = 1482}),
        Toy({item = 249713})
    }
})

function Zoturu.getters:note()
    local note = L['zo_turu_note_start'] .. '\n'
    note = note .. QuestStatus(92080, 'x', format(' {object:%s}', L['cartel_ba_dead_drop_label']))
    note = note .. QuestStatus(92081, 'x', format(' {object:%s}', L['cartel_om_dead_drop_label']))
    note = note .. QuestStatus(92079, 'x', format(' {object:%s}', L['cartel_zo_dead_drop_label']))
    return note .. L['zo_turu_note_end']
end

map.nodes[41962212] = Zoturu()

tfc.nodes[63104510] = Node({
    label = L['cartel_ba_dead_drop_label'],
    location = L['cartel_ba_dead_drop_location'],
    note = L['cartel_dead_drop_warning'],
    icon = 237169,
    quest = 92080,
    requires = {
        ns.requirement.Reputation(2736, 8, true),
        ns.requirement.Spell(1249465)
    },
    rewards = {Item({item = 249711})}
})

wok.nodes[58801080] = Node({
    label = L['cartel_om_dead_drop_label'],
    location = L['cartel_om_dead_drop_location'],
    icon = 466717,
    quest = 92081,
    requires = {
        ns.requirement.Reputation(2736, 8, true),
        ns.requirement.Spell(1249467)
    },
    rewards = {Item({item = 249712})}
})

tmt.nodes[35601920] = Node({
    label = L['cartel_zo_dead_drop_label'],
    location = L['cartel_zo_dead_drop_location'],
    note = L['cartel_dead_drop_warning'],
    icon = 134491,
    quest = 92079,
    requires = {
        ns.requirement.Reputation(2736, 8, true),
        ns.requirement.Spell(1249462)
    },
    rewards = {Item({item = 249710})}
})
