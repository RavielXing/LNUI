local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale

local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Lorewalker = ns.node.Lorewalker
local Squirrel = ns.node.Squirrel

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Transmog = ns.reward.Transmog
local Toy = ns.reward.Toy
local Pet = ns.reward.Pet
local Item = ns.reward.Item

local POI = ns.poi.POI


local map = Map({id = 422, settings = true})


map.nodes[47606160] = RareElite({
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

map.nodes[55346355] = Rare({
    id = 50836,
    rewards = {
        Achievement({id = 7439, criteria = 21053}), 
        Toy({item = 86593}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    },
    pois = {POI({54856577})}
}) 

map.nodes[64205848] = Rare({
    id = 50776,
    rewards = {
        Achievement({id = 7439, criteria = 21060}), 
        Pet({item = 86563, id = 836}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    }
}) 

map.nodes[71803760] = Rare({
    id = 50347,
    rewards = {
        Achievement({id = 7439, criteria = 21074}), 
        Pet({item = 86564, id = 834}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    }
}) 

map.nodes[72972205] = Rare({
    id = 50356,
    rewards = {
        Achievement({id = 7439, criteria = 21081}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    }
}) 

map.nodes[37802960] = Rare({
    id = 50739,
    rewards = {
        Achievement({id = 7439, criteria = 21067}), 
        Toy({item = 86578}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    },
    pois = {POI({35603080, 39204180})}
}) 

map.nodes[34712321] = Rare({
    id = 50821,
    rewards = {
        Achievement({id = 7439, criteria = 21088}), 
        Toy({item = 86589}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    }
}) 

map.nodes[25102840] = Rare({
    id = 50334,
    rewards = {
        Achievement({id = 7439, criteria = 21102}), 
        Transmog({item = 87627, slot = L['plate']}), 
        Transmog({item = 87628, slot = L['plate']}), 
        Transmog({item = 87629, slot = L['plate']}), 
        Transmog({item = 87630, slot = L['mail']}), 
        Transmog({item = 87631, slot = L['leather']}), 
        Transmog({item = 87632, slot = L['mail']}), 
        Transmog({item = 87633, slot = L['leather']}), 
        Transmog({item = 87634, slot = L['cloth']}), 
        Transmog({item = 87635, slot = L['cloth']}) 
    }
}) 


map.nodes[33003014] = Treasure({
    label = '{item:86521}',
    quest = 31431,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86521}) 
    }
}) 

map.nodes[28894198] = Treasure({
    label = '{item:86527}',
    quest = 31438,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86527, slot = L['1h_sword']}) 
    }
}) 

map.nodes[26005030] = Treasure({
    label = '{item:86525}',
    quest = 31436,
    note = L['in_water_cave'],
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86525}) 
    },
    pois = {POI({25725384})}
}) 

map.nodes[30209080] = Treasure({
    label = '{item:86524}',
    quest = 31435,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86524, slot = L['staff']}) 
    }
}) 

map.nodes[56707770] = Treasure({
    label = '{item:86523}',
    quest = 31434,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86523, slot = L['2h_sword']}) 
    }
}) 

map.nodes[66306650] = Treasure({
    label = '{item:86522}',
    quest = 31433,
    note = L['in_cave'],
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86522, slot = L['1h_sword']}) 
    },
    pois = {POI({66786382})}
}) 

map.nodes[54305650] = Treasure({
    label = '{item:86526}',
    quest = 31437,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86526}) 
    }
}) 

map.nodes[42006330] = Treasure({
    label = '{item:86529}',
    quest = 31432,
    note = '{npc:65552}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86529}) 
    }
}) 

map.nodes[71803610] = Treasure({
    label = '{item:86519}',
    quest = 31429,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86519, slot = L['dagger']}) 
    }
}) 

map.nodes[48803000] = Treasure({
    label = '{item:86520}',
    quest = 31430,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86520, slot = L['polearm']}) 
    }
}) 


map.nodes[67526091] = Lorewalker({
    rewards = {Achievement({id = 6716, criteria = 19620})}
}) 

map.nodes[35533261] = Lorewalker({
    rewards = {Achievement({id = 6857, criteria = 19800})}
}) 

map.nodes[52501003] = Lorewalker({
    rewards = {Achievement({id = 6857, criteria = 19799})},
    pois = {POI({53631564})}
}) 

map.nodes[48403281] = Lorewalker({
    rewards = {Achievement({id = 6857, criteria = 19797})}
}) 

map.nodes[59915473] = Lorewalker({
    rewards = {Achievement({id = 6857, criteria = 19798})}
}) 


map.nodes[65805310] = Squirrel({
    id = 64803,
    rewards = {Achievement({id = 6350, criteria = 3})} 
}) 

map.nodes[64205520] = Squirrel({
    id = 64807,
    rewards = {Achievement({id = 6350, criteria = 14})} 
}) 

map.nodes[44806250] = Squirrel({
    id = 63329,
    rewards = {Achievement({id = 6350, criteria = 6})} 
}) 
