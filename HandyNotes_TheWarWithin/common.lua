local ADDON_NAME, ns = ...
local L = ns.locale

local Class = ns.Class
local Group = ns.Group

local Collectible = ns.node.Collectible

local Achievement = ns.reward.Achievement
local Transmog = ns.reward.Transmog


ns.expansion = 11


ns.groups.DELVE_REWARDS = Group('delve_rewards', 4203076, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION,
    HasEnabledNodes = function() return true end
})

ns.groups.DISTURBED_EARTH = Group('disturbed_earth', 132386, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})

ns.groups.RATTS_REVENGE = Group('ratts_revenge', 5370377, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})

ns.groups.SCRAP_REWARDS = ns.Group('scrap_rewards', 5768266, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})

ns.groups.SKYRIDING_GLYPH = Group('skyriding_glyph', 4728198, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})

ns.groups.WORLDSOUL_MEMORIES = Group('worldsoul_memories', 2967105, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})


ns.groups.BACK_TO_THE_WALL = Group('back_to_the_wall', 236681, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40620
})

ns.groups.BEACON_OF_HOPE = Group('beacon_of_hope', 135922, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40308
})

ns.groups.BETWEEN_THE_LINES = Group('between_the_lines', 4549129, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 41588
})

ns.groups.BIBLO_ARCHIVIST = Group('biblo_archivist', 5341597, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40622
})

ns.groups.BOOKWORM = Group('bookworm', 4549129, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40629
})

ns.groups.FIGHTER = Group('fighter', 135945, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 41999
})

ns.groups.FLAMEGARDS_HOPE = Group('flamegards_hope', 463526, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 20594
})

ns.groups.FLAT_EARTHEN = Group('flat_earthen', 4620670, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40606
})

ns.groups.FLIGHT_MASTER = Group('flight_master', 'flight_point_y', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40430
})

ns.groups.FOR_THE_COLLECTIVE = Group('for_the_collective', 975747, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40630
})

ns.groups.GOBBLIN_WITH_GLUBLURP = Group('gobblin_with_glublurp', 5763494, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40614
})

ns.groups.ITSY_BITSY_SPIDER = Group('itsy_bitsy_spider', 5793405, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40624
})
ns.groups.I_ONLY_NEED_ONE_TRIP = Group('i_only_need_one_trip', 236316, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40623
})

ns.groups.KHAZ_ALGAR_LORE_HUNTER = Group('khaz_algar_lore_hunter', 4419344, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40762
})

ns.groups.CAN_DO_ATTITUDE = Group('can_do_attitude', 236996, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 41589
})

ns.groups.LOST_AND_FOUND = Group('lost_and_found', 4635200, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40618
})

ns.groups.MERELDAR_MENACE = Group('mereldar_menace', 135232, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40151
})

ns.groups.MISSING_LYNX = Group('missing_lynx', 5689905, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40625
})

ns.groups.NINE_TENTHS = Group('nine_tenths', 2201832, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40948
})

ns.groups.NO_HARM_FROM_READING = Group('no_harm_from_reading', 463284, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40632
})

ns.groups.NOT_SO_QUICK_FIX = Group('not_so_quick_fix', 134067, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40473
})

ns.groups.NOTABLE_MACHINES = Group('notable_machines', 1506451, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40628
})

ns.groups.PHASE_LOST_AND_FOUND = Group('phase_lost_and_found', 135305, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 61017
})

ns.groups.ROCKED_TO_SLEEP = Group('rocked_to_sleep', 5788303, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40504
})

ns.groups.RUNED_STORM_CHEST = Group('runed_storm_chest', 'chest_rd', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 41131
})


ns.groups.SECRETS_OF_AZEROTH = Group('secrets_of_azeroth', 'peg_gn', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.EXPANSION
})

ns.groups.SKITTERSHAW_SPIN = Group('skittershaw_spin', 879828, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40727
})

ns.groups.SMELLING_HISTORY = Group('smelling_history', 4549130, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40542
})

ns.groups.THE_UNSEEMING = Group('the_unseeming', 1386549, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40633
})

ns.groups.YOU_CANT_HANG_WITH_US = Group('you_cant_hang_with_us', 5763494, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40634
})

ns.groups.YOURE_MY_FRIEND_NOW = Group('youre_my_friend_now', 6351952, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 41708
})

ns.groups.CRITTER_LOVE = Group('critter_love', 3459801, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 40475
})

ns.groups.PURRKINS = Group('purrkins', 3742947, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 42729
})

ns.groups.KARESH_LORE_HUNTER = Group('karesh_lore_hunter', 1723993, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 60890
})


local LoreObject = Class('LoreObject', Collectible, {
    icon = 4419344,
    group = ns.groups.KHAZ_ALGAR_LORE_HUNTER
})

ns.node.LoreObject = LoreObject


local SkyridingGlyph = Class('SkyridingGlyph', Collectible, {
    icon = 4728198,
    label = L['skyriding_glyph'],
    group = ns.groups.SKYRIDING_GLYPH
})

ns.node.SkyridingGlyph = SkyridingGlyph


ns.node.DisturbedEarth = Class('Disturbed_earth', ns.node.Node, {
    icon = 132386,
    scale = 0.7,
    label = '{npc:213440}',
    group = ns.groups.DISTURBED_EARTH,
    requires = {ns.requirement.Reputation(2594, 2, true)},
    rewards = {
        ns.reward.Item({item = 212493}),
        Achievement({id = 40585, criteria = {id = 1, qty = true}})
    }
})


local FlightMaster = Class('FlightMaster', Collectible, {
    icon = 'flight_point_y',
    scale = 2,
    group = ns.groups.FLIGHT_MASTER
})

ns.node.FlightMaster = FlightMaster


local SuspiciousDocument = Collectible({
    label = L['suspicious_document_label'],
    icon = 'peg_bl',
    scale = 1.5,
    note = L['suspicious_document_note'],
    group = ns.groups.FIGHTER
})

ns.node.SuspiciousDocument = SuspiciousDocument


local WORLDSOUL_AREA_POIS = {
    [7833] = {
        Achievement({id = 40252, criteria = 67594}),
        Achievement({id = 40314, criteria = 68241}),
        Achievement({id = 40222, criteria = {67512, 67513, 67514, 67515, 67516}})
    },
    [7834] = {
        Achievement({id = 40252, criteria = 67593}),
        Achievement({id = 40314, criteria = 68241}),
        Achievement({id = 40222, criteria = {67509, 67510, 67507, 67508, 67511}})
    },
    [7835] = {
        Achievement({id = 40252, criteria = 67595}),
        Achievement({id = 40314, criteria = 68257}),
        Achievement({id = 40222, criteria = {67523, 67524, 67525, 67526, 67527}})
    },
    [7836] = {
        Achievement({id = 40252, criteria = 67596}),
        Achievement({id = 40314, criteria = 68257}),
        Achievement({id = 40222, criteria = {67517, 67518, 67519, 67520, 67521}})
    },
    [7837] = {
        Achievement({id = 40252, criteria = 67589}),
        Achievement({id = 40314, criteria = 68256}),
        Achievement({id = 40222, criteria = {67528, 67529, 67530, 67531, 67532}})
    },
    [7838] = {
        Achievement({id = 40252, criteria = 67590}),
        Achievement({id = 40314, criteria = 68256}),
        Achievement({id = 40222, criteria = {67534, 67535, 67540, 67541}})
    },
    [7839] = {
        Achievement({id = 40252, criteria = 67591}),
        Achievement({id = 40314, criteria = 68258}),
        Achievement({id = 40222, criteria = {67544, 67545, 67546, 67547, 67548}})
    },
    [7840] = {
        Achievement({id = 40252, criteria = 67592}),
        Achievement({id = 40314, criteria = 68258}),
        Achievement({id = 40222, criteria = {67549, 67550, 67552, 67553}})
    },
    [8200] = {
        Achievement({id = 41214, criteria = 71579}),
        Achievement({id = 41215, criteria = {71581, 71582, 71583, 71584, 71585}})
    },
    [8201] = {
        Achievement({id = 41214, criteria = 71580}),
        Achievement({id = 41215, criteria = {71586, 71587, 71588, 71589, 71590}})
    }
}

local WorldsoulMemory = Class('WorldsoulMemory', Collectible, {
    icon = 2967105,
    group = ns.groups.WORLDSOUL_MEMORIES
})

function WorldsoulMemory.getters:rewards()
    return WORLDSOUL_AREA_POIS[self.areaPoiID]
end

ns.node.WorldsoulMemory = WorldsoulMemory

ns.hooks.areapoievent.Add(ns.groups.WORLDSOUL_MEMORIES, WORLDSOUL_AREA_POIS)




































ns.hooks.worldquest.Add(ns.groups.RARE, {
    [81630] = {
        Transmog({item = 225730, slot = L['cloth']}),
        Transmog({item = 225731, slot = L['cloth']}),
        Transmog({item = 225732, slot = L['leather']}),
        Transmog({item = 225733, slot = L['leather']}),
        Transmog({item = 225734, slot = L['mail']}),
        Transmog({item = 225735, slot = L['mail']}),
        Transmog({item = 225745, slot = L['plate']}),
        Transmog({item = 225746, slot = L['plate']})
    },
    [85088] = {
        Transmog({item = 232725, slot = L['cloth']}),
        Transmog({item = 232726, slot = L['cloth']}),
        Transmog({item = 232727, slot = L['leather']}),
        Transmog({item = 232728, slot = L['leather']}),
        Transmog({item = 232729, slot = L['mail']}),
        Transmog({item = 232730, slot = L['mail']}),
        Transmog({item = 232731, slot = L['plate']}),
        Transmog({item = 232732, slot = L['plate']})
    },
    [81624] = {
        Transmog({item = 225731, slot = L['cloth']}),
        Transmog({item = 225730, slot = L['cloth']}),
        Transmog({item = 225733, slot = L['leather']}),
        Transmog({item = 225732, slot = L['leather']}),
        Transmog({item = 225734, slot = L['mail']}),
        Transmog({item = 225735, slot = L['mail']}),
        Transmog({item = 225745, slot = L['plate']}),
        Transmog({item = 225746, slot = L['plate']})
    },
    [82653] = {
        Transmog({item = 225731, slot = L['cloth']}),
        Transmog({item = 225730, slot = L['cloth']}),
        Transmog({item = 225733, slot = L['leather']}),
        Transmog({item = 225732, slot = L['leather']}),
        Transmog({item = 225734, slot = L['mail']}),
        Transmog({item = 225735, slot = L['mail']}),
        Transmog({item = 225745, slot = L['plate']}),
        Transmog({item = 225746, slot = L['plate']})
    },
    [81653] = {
        Transmog({item = 225731, slot = L['cloth']}),
        Transmog({item = 225730, slot = L['cloth']}),
        Transmog({item = 225733, slot = L['leather']}),
        Transmog({item = 225732, slot = L['leather']}),
        Transmog({item = 225734, slot = L['mail']}),
        Transmog({item = 225735, slot = L['mail']}),
        Transmog({item = 225745, slot = L['plate']}),
        Transmog({item = 225746, slot = L['plate']})
    },
    [87354] = {
        Transmog({item = 243038, slot = L['cloth']}),
        Transmog({item = 243039, slot = L['cloth']}),
        Transmog({item = 243041, slot = L['leather']}),
        Transmog({item = 243040, slot = L['leather']}),
        Transmog({item = 243042, slot = L['mail']}),
        Transmog({item = 243043, slot = L['mail']}),
        Transmog({item = 243044, slot = L['plate']}),
        Transmog({item = 243045, slot = L['plate']})
    }
})
