local ADDON_NAME, ns = ...
local L = ns.locale
local Map = ns.Map

local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Class = ns.Class
local Collectible = ns.node.Collectible
local Achievement = ns.reward.Achievement
local Pet = ns.reward.Pet
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Transmog = ns.reward.Transmog

local POI = ns.poi.POI
local Entrance = ns.poi.Entrance


local map = Map({id = 2600, settings = true})
local vcr = Map({id = 2646, settings = true})


vcr.nodes[73608340] = Rare({
    id = 264569,
    quest = 96316,
    location = L['in_building'],
    parent = map.id,
    rewards = {
        Achievement({id = 62883, criteria = 114009}),
        Achievement({id = 63348, criteria = 115253}),
        Transmog({item = 275167, type = L['plate']}),
        Transmog({item = 275159, type = L['mail']}),
        Transmog({item = 275151, type = L['leather']}),
        Transmog({item = 275143, type = L['cloth']}),
        Transmog({item = 274873, type = L['staff']})
    },
    pois = {Entrance({28005060})}
})

map.nodes[45105540] = Rare({
    id = 263950,
    quest = 96206,
    rewards = {
        Achievement({id = 62883, criteria = 114006}),
        Achievement({id = 63348, criteria = 115250}),
        Transmog({item = 275162, type = L['plate']}),
        Transmog({item = 275154, type = L['mail']}),
        Transmog({item = 275146, type = L['leather']}),
        Transmog({item = 275138, type = L['cloth']})
    }
})

map.nodes[54604230] = RareElite({
    id = 264571,
    quest = 96317,
    rewards = {
        Achievement({id = 62883, criteria = 114011}),
        Achievement({id = 63348, criteria = 115255}),
        Transmog({item = 275164, type = L['plate']}),
        Transmog({item = 275156, type = L['mail']}),
        Transmog({item = 275148, type = L['leather']}),
        Transmog({item = 275140, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 276298, type = L['dagger']})
    }
})

map.nodes[37606180] = Rare({
    id = 263947,
    quest = 96205,
    rewards = {
        Achievement({id = 62883, criteria = 114005}),
        Achievement({id = 63348, criteria = 115248}),
        Transmog({item = 275163, type = L['plate']}),
        Transmog({item = 275155, type = L['mail']}),
        Transmog({item = 275147, type = L['leather']}),
        Transmog({item = 275139, type = L['cloth']}),
        Transmog({item = 274876, type = L['shield']}),
        Transmog({item = 274862, type = L['dagger']})
    }
})

map.nodes[68506220] = Rare({
    id = 263955,
    quest = 96208,
    rewards = {
        Achievement({id = 62883, criteria = 114008}),
        Achievement({id = 63348, criteria = 115252}),
        Transmog({item = 274819, type = L['cloak']}),
        Transmog({item = 274860, type = L['1h_axe']})
    }
})

map.nodes[77703830] = Rare({
    id = 263954,
    quest = 96207,
    rewards = {
        Achievement({id = 62883, criteria = 114007}),
        Achievement({id = 63348, criteria = 115251}),
        Transmog({item = 275161, type = L['plate']}),
        Transmog({item = 275153, type = L['mail']}),
        Transmog({item = 275145, type = L['leather']}),
        Transmog({item = 275137, type = L['cloth']}),
        Transmog({item = 274874, type = L['2h_sword']})
    }
})

map.nodes[55206200] = Rare({
    id = 264576,
    quest = 96320,
    rewards = {
        Achievement({id = 62883, criteria = 114012}),
        Achievement({id = 63348, criteria = 115256}),
        Transmog({item = 275160, type = L['plate']}),
        Transmog({item = 275152, type = L['mail']}),
        Transmog({item = 275144, type = L['leather']}),
        Transmog({item = 275136, type = L['cloth']}),
        Transmog({item = 274871, type = L['dagger']})
    }
})

map.nodes[29701920] = Rare({
    id = 267422,
    quest = 97014,
    rewards = {
        Achievement({id = 63348, criteria = 115343}),
        Transmog({item = 275165, type = L['plate']}),
        Transmog({item = 275157, type = L['mail']}),
        Transmog({item = 275149, type = L['leather']}),
        Transmog({item = 275141, type = L['cloth']}),
        Transmog({item = 274864, type = L['1h_mace']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 276298, type = L['dagger']})
    }
})

map.nodes[70307640] = Rare({
    id = 264574,
    quest = 96319,
    rewards = {
        Achievement({id = 62883, criteria = 114010}),
        Achievement({id = 63348, criteria = 115254}),
        Transmog({item = 274821, type = L['cloak']}),
        Transmog({item = 274870, type = L['bow']})

    }
})

map.nodes[48804740] = RareElite({
    id = 265698,
    quest = 96566,
    rewards = {
        Transmog({item = 275166, type = L['plate']}),
        Transmog({item = 275158, type = L['mail']}),
        Transmog({item = 275150, type = L['leather']}),
        Transmog({item = 275142, type = L['cloth']}),
        Transmog({item = 274866, type = L['1h_sword']})
    }
})


vcr.nodes[52905730] = Collectible({
    label = L['ancient_crypt_reliquary'],
    note = L['multiple_spawns'],
    location = L['in_building'],
    icon = 'chest_gy',
    scale = 1.2,
    parent = map.id,
    group = ns.groups.TREASURE,
    rewards = {
        Transmog({item = 276292, type = L['offhand']}),
        Transmog({item = 276303, type = L['1h_sword']}),
        Transmog({item = 276285, type = L['1h_sword']}),
        Transmog({item = 276302, type = L['1h_mace']})
    },
    pois = {Entrance({28005060})}
})

map.nodes[29802910] = Collectible({
    label = L['spiked_shell'],
    icon = 6361206,
    group = ns.groups.TREASURE,
    rewards = {
        Transmog({item = 235986, slot = L['cloak']})
    }
})

local SquirmingMollusk = Class('SquirmingMollusk', Collectible, {
    label = L['squirming_mollusk'],
    note = L['multiple_spawns'],
    icon = 135602,
    group = ns.groups.TREASURE,
    rewards = {
        Transmog({item = 276296, type = L['fist']})
    }
})

map.nodes[24705500] = SquirmingMollusk()
map.nodes[26304710] = SquirmingMollusk()
map.nodes[37302370] = SquirmingMollusk()
map.nodes[61507180] = SquirmingMollusk()
map.nodes[72603130] = SquirmingMollusk()
map.nodes[76205070] = SquirmingMollusk()
map.nodes[78406880] = SquirmingMollusk()


map.nodes[68255161] = Collectible({
    label = '{npc:267910}',
    icon = 7467154,
    scale = 1.3,
    location = L['in_cave'],
    quest = {97091, 97092, 97093, 97094, 97095},
    note = L['sleepy_mandrake_note'],
    requires = {
        ns.requirement.Item(276365),
        ns.requirement.Item(276366),
        ns.requirement.Item(276367),
        ns.requirement.Item(276368),
        ns.requirement.Item(276369)
    },
    group = ns.groups.TREASURE,
    rewards = {
        Pet({item = 262768, id = 4965})
    },
    pois = {
        POI({
            points = {28906176},
            icon = 134528,
            label = '{item:276365}',
            quest = 97091,
            scale = 2
        }),
        POI({
            points = {27914996},
            icon = 134528,
            label = '{item:276366}',
            quest = 97092,
            location = L['in_building'],
            scale = 2
        }),
        POI({
            points = {71423705},
            icon = 134528,
            label = '{item:276367}',
            quest = 97093,
            location = L['in_cave'],
            scale = 2
        }),
        POI({
            points = {78504000},
            icon = 134528,
            label = '{item:276368}',
            quest = 97094,
            note = L['partially_digested_redcap_note'],
            scale = 2
        }),
        POI({
            points = {95092667},
            icon = 134528,
            label = '{item:276369}',
            quest = 97095,
            scale = 2
        })
    }
})
