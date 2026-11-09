local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale

local Rare = ns.node.Rare
local Collectible = ns.node.Collectible
local Lorewalker = ns.node.Lorewalker
local Squirrel = ns.node.Squirrel

local Achievement = ns.reward.Achievement
local Transmog = ns.reward.Transmog
local Toy = ns.reward.Toy

local Path = ns.poi.Path
local POI = ns.poi.POI
local map = Map({id = 390, settings = true})
local guolai_halls = Map({id = 395, settings = true})


map.nodes[42826924] = Rare({
    id = 50822,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 7439, criteria = 21089}), 
        Toy({item = 86590}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    },
    pois = {POI({41006848})}
}) 

map.nodes[14005860] = Rare({
    id = 50749,
    rewards = {
        Achievement({id = 7439, criteria = 21068}), 
        Toy({item = 134023}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[15233522] = Rare({
    id = 50349,
    rewards = {
        Achievement({id = 7439, criteria = 21075}), 
        Toy({item = 86571}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[30809150] = Rare({
    id = 50840,
    rewards = {
        Achievement({id = 7439, criteria = 21054}), 
        Toy({item = 86594}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[38605500] = Rare({
    id = 50806,
    rewards = {
        Achievement({id = 7439, criteria = 21096}), 
        Toy({item = 86586}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    },
    pois = {
        Path({
            35006160, 35805960, 37605720, 39205360, 40205360, 42605380, 44005160
        })
    }
}) 

map.nodes[69403065] = Rare({
    id = 50780,
    rewards = {
        Achievement({id = 7439, criteria = 21061}), 
        Toy({item = 86582}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[39572514] = Rare({
    id = 50359,
    rewards = {
        Achievement({id = 7439, criteria = 21082}), 
        Toy({item = 86575}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[88084433] = Rare({
    id = 50336,
    rewards = {
        Achievement({id = 7439, criteria = 21103}), 
        Toy({item = 86568}), 
        Transmog({item = 87636, slot = L['cloak']}), 
        Transmog({item = 87637, slot = L['cloak']}), 
        Transmog({item = 87638, slot = L['cloak']}), 
        Transmog({item = 87639, slot = L['cloak']}), 
        Transmog({item = 87640, slot = L['cloak']}) 
    }
}) 

map.nodes[35038996] = Rare({
    id = 58778,
    rewards = {
        Achievement({id = 7317, criteria = 20521}) 
    }
}) 

map.nodes[16994858] = Rare({
    id = 58949,
    rewards = {
        Achievement({id = 7317, criteria = 20530}) 
    }
}) 

map.nodes[28694340] = Rare({
    id = 63695,
    rewards = {
        Achievement({id = 7317, criteria = 20524}) 
    }
}) 

map.nodes[46746049] = Rare({
    id = 58768,
    rewards = {
        Achievement({id = 7317, criteria = 20517}) 
    }
}) 

map.nodes[28265585] = Rare({
    id = 63101,
    rewards = {
        Achievement({id = 7317, criteria = 20519}) 
    },
    pois = {
        Path({
            30175791, 29535754, 29005711, 28595650, 28265585, 28075521,
            27875453, 27635386, 27245318, 26885261, 26445208, 26355130
        })
    }
}) 

map.nodes[27001360] = Rare({
    id = 62880,
    rewards = {
        Achievement({id = 7317, criteria = 20528}) 
    }
}) 

map.nodes[06205860] = Rare({
    id = 63978,
    rewards = {
        Achievement({id = 7317, criteria = 20531}) 
    }
}) 

map.nodes[66503930] = Rare({
    id = 58771,
    rewards = {
        Achievement({id = 7317, criteria = 20522}) 
    }
}) 

map.nodes[30607860] = Rare({
    id = 63240,
    rewards = {
        Achievement({id = 7317, criteria = 20520}) 

    }
}) 

map.nodes[47406560] = Rare({
    id = 58817,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 7317, criteria = 20523}) 
    }
}) 

map.nodes[37605100] = Rare({
    id = 58769,
    rewards = {
        Achievement({id = 7317, criteria = 20518}) 
    }
}) 

map.nodes[07933386] = Rare({
    id = 63977,
    rewards = {
        Achievement({id = 7317, criteria = 20532}) 
    }
}) 

map.nodes[45207620] = Rare({
    id = 63510,
    note = L['in_cave'],
    rewards = {
        Achievement({id = 7317, criteria = 20527}) 
    },
    pois = {POI({40227716})}
}) 


map.nodes[26612148] = Lorewalker({
    rewards = {Achievement({id = 6858, criteria = 19804})}
}) 

map.nodes[40257748] = Lorewalker({
    rewards = {Achievement({id = 6754, criteria = 19665})}
}) 

map.nodes[52946864] = Lorewalker({
    rewards = {Achievement({id = 6858, criteria = 19802})}
}) 

map.nodes[68814420] = Lorewalker({
    rewards = {Achievement({id = 6855, criteria = 19792})}
}) 


map.nodes[22452683] = Rare({
    label = '{npc:58474}, {npc:62881}, {npc:63691}',
    id = 58474,
    note = L['guolai_halls'],
    rewards = {
        Achievement({id = 7317, criteria = {20526, 20525, 20529}}) 
    }
}) 

guolai_halls.nodes[75834734] = Rare({
    id = 58474,
    rewards = {
        Achievement({id = 7317, criteria = 20526}) 
    }
}) 

guolai_halls.nodes[53465914] = Rare({
    id = 62881,
    rewards = {
        Achievement({id = 7317, criteria = 20525}) 
    }
}) 

guolai_halls.nodes[64011916] = Rare({
    id = 63691,
    rewards = {
        Achievement({id = 7317, criteria = 20529}) 
    }
}) 

guolai_halls.nodes[49233102] = Collectible({
    label = '{achievement:7318}',
    note = L['guolai_cache'],
    id = 7318,
    icon = 237379,
    rewards = {
        Achievement({id = 7318}) 
    }
})


map.nodes[29757780] = Squirrel({
    id = 65209,
    rewards = {Achievement({id = 6350, criteria = 5})}
}) 

map.nodes[59282788] = Squirrel({
    label = '{npc:65205}, {npc:65206}',
    rewards = {Achievement({id = 6350, criteria = {7, 8}})}
}) 
