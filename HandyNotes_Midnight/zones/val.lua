local ADDON_NAME, ns = ...
local L = ns.locale
local Map = ns.Map

local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Collectible = ns.node.Collectible
local Achievement = ns.reward.Achievement
local Transmog = ns.reward.Transmog

local Arrow = ns.poi.Arrow
local Entrance = ns.poi.Entrance


local map = Map({id = 2599, settings = true})


map.nodes[42605830] = Rare({
    id = 264866,
    quest = 96372,
    rewards = {
        Achievement({id = 62881, criteria = 114000}),
        Achievement({id = 63348, criteria = 115262}),
        Transmog({item = 274859, type = L['plate']}),
        Transmog({item = 274851, type = L['mail']}),
        Transmog({item = 274843, type = L['leather']}),
        Transmog({item = 274835, type = L['cloth']})
    }
})

map.nodes[49707920] = Rare({
    id = 264865,
    quest = 96371,
    rewards = {
        Achievement({id = 62881, criteria = 113998}),
        Achievement({id = 63348, criteria = 115260}),
        Transmog({item = 274858, type = L['plate']}),
        Transmog({item = 274850, type = L['mail']}),
        Transmog({item = 274842, type = L['leather']}),
        Transmog({item = 274834, type = L['cloth']}),
        Transmog({item = 274867, type = L['1h_sword']})
    }
})

map.nodes[66808640] = Rare({
    id = 261965,
    quest = 95939,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 62881, criteria = 113995}),
        Achievement({id = 63348, criteria = 115257}),
        Transmog({item = 274852, type = L['plate']}),
        Transmog({item = 274844, type = L['mail']}),
        Transmog({item = 274836, type = L['leather']}),
        Transmog({item = 274828, type = L['cloth']}),
        Transmog({item = 274869, type = L['warglaive']})
    },
    pois = {Entrance({61707880})}
})

map.nodes[28507450] = Rare({
    id = 264864,
    quest = 96370,
    rewards = {
        Achievement({id = 62881, criteria = 113999}),
        Achievement({id = 63348, criteria = 115261}),
        Transmog({item = 274820, type = L['cloak']}),
        Transmog({item = 274875, type = L['offhand']})
    }
})

map.nodes[67204180] = RareElite({
    id = 261716,
    quest = 95559,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 62881, criteria = 113997}),
        Achievement({id = 63348, criteria = 115259}),
        Transmog({item = 274857, type = L['plate']}),
        Transmog({item = 274849, type = L['mail']}),
        Transmog({item = 274841, type = L['leather']}),
        Transmog({item = 274833, type = L['cloth']}),
        Transmog({item = 274861, type = L['dagger']})
    },
    pois = {Entrance({57204845})}
})

map.nodes[33304300] = Rare({
    id = 264868,
    quest = 96373,
    rewards = {
        Achievement({id = 62881, criteria = 114001}),
        Achievement({id = 63348, criteria = 115263}),
        Transmog({item = 274853, type = L['plate']}),
        Transmog({item = 274845, type = L['mail']}),
        Transmog({item = 274837, type = L['leather']}),
        Transmog({item = 274829, type = L['cloth']}),
        Transmog({item = 274863, type = L['1h_mace']})
    }
})

map.nodes[33505820] = Rare({
    id = 264870,
    quest = 96375,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 62881, criteria = 114003}),
        Achievement({id = 63348, criteria = 115265}),
        Transmog({item = 274818, type = L['cloak']}),
        Transmog({item = 274872, type = L['fist']})
    },
    pois = {Arrow({33505820, 43107140})}
})

map.nodes[37907725] = Rare({
    id = 262421,
    quest = 95940,
    rewards = {
        Achievement({id = 62881, criteria = 113996}),
        Achievement({id = 63348, criteria = 115258}),
        Transmog({item = 274855, type = L['plate']}),
        Transmog({item = 274847, type = L['mail']}),
        Transmog({item = 274839, type = L['leather']}),
        Transmog({item = 274831, type = L['cloth']}),
        Transmog({item = 274868, type = L['1h_sword']})
    }
})

map.nodes[23204140] = Rare({
    id = 264869,
    quest = 96374,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 62881, criteria = 114002}),
        Achievement({id = 63348, criteria = 115264}),
        Transmog({item = 274856, type = L['plate']}),
        Transmog({item = 274848, type = L['mail']}),
        Transmog({item = 274840, type = L['leather']}),
        Transmog({item = 274832, type = L['cloth']})
    },
    pois = {Entrance({29303880})}
})

map.nodes[35905980] = RareElite({
    id = 265269,
    quest = 96465,
    location = L['multiple_spawns'],
    rewards = {
        Achievement({id = 62881, criteria = 114004}),
        Achievement({id = 63348, criteria = 115266}),
        Transmog({item = 274854, type = L['plate']}),
        Transmog({item = 274846, type = L['mail']}),
        Transmog({item = 274838, type = L['leather']}),
        Transmog({item = 274830, type = L['cloth']}),
        Transmog({item = 274865, type = L['1h_mace']})
    }
})


map.nodes[70508430] = Collectible({
    label = L['enchanted_hilt'],
    note = L['enchanted_hilt_note'],
    location = L['in_cave'],
    icon = 135602,
    group = ns.groups.TREASURE,
    rewards = {
        Transmog({item = 276290, type = L['1h_sword']})
    },
    pois = {Entrance({61707880})}
})
