local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale

local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Squirrel = ns.node.Squirrel
local Lorewalker = ns.node.Lorewalker

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Transmog = ns.reward.Transmog
local Toy = ns.reward.Toy
local Pet = ns.reward.Pet
local Item = ns.reward.Item

local POI = ns.poi.POI
local Path = ns.poi.Path
local map = Map({id = 388, settings = true})
local niuzao_catacombs = Map({id = 389, settings = true})


map.nodes[36608560] = RareElite({
    id = 69842,
    note = L['zandalari_warbringer_note'],
    rewards = {
        Achievement({
            id = 8078,
            criteria = {
                {id = 2, qty = true, suffix = L['zandalari_warbringer_killed']}
            }
        }), Mount({item = 94229, id = 535}), 
        Mount({item = 94230, id = 534}), 
        Mount({item = 94231, id = 536}) 
    }
}) 

map.nodes[66408680] = Rare({
    id = 50772,
    rewards = {
        Achievement({id = 7439, criteria = 21059}) 
    }
}) 

map.nodes[63003560] = Rare({
    id = 50355,
    rewards = {
        Achievement({id = 7439, criteria = 21080}) 
    }
}) 

map.nodes[46407440] = Rare({
    id = 50734,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21066}) 
    },
    pois = {POI({42007840, 47808420, 47808860})}
}) 

map.nodes[66605220] = Rare({
    id = 50333,
    rewards = {
        Achievement({id = 7439, criteria = 21101}) 
    },
    pois = {
        Path({
            64204980, 64405060, 65405060, 66205040, 66405100, 66405220,
            66405260, 66605280, 66605220, 66805100, 67005020, 67605000,
            67804920, 67604800, 67204700, 67404560, 66604440
        })
    }
}) 

map.nodes[54006340] = Rare({
    id = 50344,
    rewards = {
        Achievement({id = 7439, criteria = 21073}) 
    }
}) 

map.nodes[59348536] = Rare({
    id = 50791,
    rewards = {
        Achievement({id = 7439, criteria = 21094}) 
    }
}) 

map.nodes[67607460] = Rare({
    id = 50832,
    rewards = {
        Achievement({id = 7439, criteria = 21052}) 
    }
}) 

map.nodes[32006180] = Rare({
    id = 50820,
    rewards = {
        Achievement({id = 7439, criteria = 21087}) 
    }
}) 

map.nodes[37205760] = RareElite({
    id = 66900,
    note = L['in_cave'],
    rewards = {
        Toy({item = 90067}) 
    },
    pois = {POI({32806120})}
}) 

niuzao_catacombs.nodes[64052206] = RareElite({
    id = 66900,
    rewards = {
        Toy({item = 90067}) 
    }
}) 

map.nodes[20400740] = RareElite({
    id = 66467,
    rewards = {
        Pet({item = 94595, id = 1201}) 
    }
}) 


map.nodes[66204470] = Treasure({
    quest = 31425,
    label = '{item:86518}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86518, slot = L['1h_mace']})
    }
}) 

map.nodes[62823405] = Treasure({
    label = L['abandoned_crate_of_goods'],
    note = L['abandoned_crate_of_goods_note'],
    quest = 31427,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }) 
    }
}) 

map.nodes[65808610] = Treasure({
    label = '{item:86472}',
    quest = 31426,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86472})
    }
}) 

map.nodes[53905840] = Treasure({
    label = '{item:86517}',
    note = L['multiple_spawns'],
    quest = 31424,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86517})
    },
    pois = {
        POI({
            50905520, 51105730, 52805620, 52005870, 52806000, 53806140,
            55506100, 57505850, 57405670, 56005550, 55605410
        })
    }
}) 

local fragment_of_dread = Treasure({
    label = '{item:86516}',
    note = L['in_cave'] .. '\n' .. L['multiple_spawns'],
    quest = 31426,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86516})
    }
}) 
map.nodes[32806120] = fragment_of_dread
niuzao_catacombs.nodes[37708700] = fragment_of_dread
niuzao_catacombs.nodes[47808900] = fragment_of_dread
niuzao_catacombs.nodes[56506470] = fragment_of_dread
niuzao_catacombs.nodes[64702130] = fragment_of_dread


map.nodes[84107284] = Lorewalker({
    rewards = {Achievement({id = 6847, criteria = 19776})}
}) 

map.nodes[37756290] = Lorewalker({
    rewards = {Achievement({id = 6855, criteria = 19789})}
}) 

map.nodes[65505011] = Lorewalker({
    rewards = {Achievement({id = 6847, criteria = 19774})}
}) 


map.nodes[49007170] = Squirrel({
    id = 64802,
    rewards = {Achievement({id = 6350, criteria = 17})}
}) 

map.nodes[51707100] = Squirrel({
    id = 65191,
    rewards = {Achievement({id = 6350, criteria = 13})}
}) 
