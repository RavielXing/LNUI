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
local Item = ns.reward.Item

local POI = ns.poi.POI
local map = Map({id = 418, settings = true})


map.nodes[39166860] = RareElite({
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

map.nodes[14145713] = Rare({
    id = 68321,
    faction = 'Alliance',
    rewards = {
        Achievement({id = 7932, criteria = 1}) 
    }
}) 

map.nodes[10685684] = Rare({
    id = 68322,
    faction = 'Alliance',
    rewards = {
        Achievement({id = 7932, criteria = 3}) 
    }
}) 

map.nodes[13136633] = Rare({
    id = 68320,
    faction = 'Alliance',
    rewards = {
        Achievement({id = 7932, criteria = 2}) 
    }
}) 

map.nodes[84972738] = Rare({
    id = 68318,
    faction = 'Horde',
    rewards = {
        Achievement({id = 7932, criteria = 1}) 
    }
}) 

map.nodes[87482919] = Rare({
    id = 68319,
    faction = 'Horde',
    rewards = {
        Achievement({id = 7932, criteria = 3}) 
    }
}) 

map.nodes[84583117] = Rare({
    id = 68317,
    faction = 'Horde',
    rewards = {
        Achievement({id = 7932, criteria = 2}) 
    }
}) 

map.nodes[56204680] = Rare({
    id = 50787,
    rewards = {
        Achievement({id = 7439, criteria = 21092}), 
        Transmog({item = 90723, slot = L['mail']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 

map.nodes[30603820] = Rare({
    id = 50768,
    rewards = {
        Achievement({id = 7439, criteria = 21057}), 
        Transmog({item = 90721, slot = L['cloth']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 

map.nodes[56203520] = Rare({
    id = 50340,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21071}), 
        Transmog({item = 90725, slot = L['cloth']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    },
    pois = {POI({53603880, 54003220, 56223798})}
}) 

map.nodes[39402893] = Rare({
    id = 50331,
    rewards = {
        Achievement({id = 7439, criteria = 21099}), 
        Transmog({item = 90719, slot = L['mail']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 

map.nodes[67202300] = Rare({
    id = 50352,
    rewards = {
        Achievement({id = 7439, criteria = 21078}), 
        Transmog({item = 90717, slot = L['plate']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 

map.nodes[39335532] = Rare({
    id = 50816,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21085}), 
        Transmog({item = 90720, slot = L['leather']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    },
    pois = {POI({41605520})}
}) 

map.nodes[52208880] = Rare({
    id = 50830,
    rewards = {
        Achievement({id = 7439, criteria = 21050}), 
        Transmog({item = 90724, slot = L['leather']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 

map.nodes[15243489] = Rare({
    id = 50388,
    rewards = {
        Achievement({id = 7439, criteria = 21064}), 
        Transmog({item = 90718, slot = L['plate']}), 
        Transmog({item = 87607, slot = L['plate']}), 
        Transmog({item = 87612, slot = L['plate']}), 
        Transmog({item = 87604, slot = L['cloth']}), 
        Transmog({item = 87605, slot = L['leather']}), 
        Transmog({item = 87608, slot = L['cloth']}), 
        Transmog({item = 87606, slot = L['mail']}), 
        Transmog({item = 87609, slot = L['leather']}), 
        Transmog({item = 87610, slot = L['mail']}), 
        Transmog({item = 87611, slot = L['plate']}) 
    }
}) 


map.nodes[52308870] = Treasure({
    quest = 31411,
    label = '{item:86432}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 87266})
    }
}) 

map.nodes[50804930] = Treasure({
    quest = 31409,
    label = '{item:86124}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86124, slot = L['polearm']}) 
    }
}) 

map.nodes[42309200] = Treasure({
    quest = 31410,
    label = L['equipment_locker'],
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86115, slot = L['leather']}), 
        Transmog({item = 86122, slot = L['plate']}), 
        Transmog({item = 86117, slot = L['cloth']}), 
        Transmog({item = 86116, slot = L['mail']}), 
        Transmog({item = 86118, slot = L['cloth']}), 
        Transmog({item = 86123, slot = L['plate']}), 
        Transmog({item = 86120, slot = L['mail']}), 
        Transmog({item = 86119, slot = L['leather']}), 
        Transmog({item = 86121, slot = L['plate']}) 
    }
}) 

map.nodes[68800700] = Treasure({
    quest = 31408,
    label = '{item:86220}',
    icon = 'chest_yw',
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86220})
    },
    pois = {POI({70500951})}
}) 

map.nodes[52107340] = Treasure({
    quest = 31863,
    label = '{item:87798}',
    icon = 'chest_bn',
    rewards = {Item({item = 87798})}
}) 


map.nodes[50953165] = Lorewalker({
    rewards = {Achievement({id = 6754, criteria = 19663})}
}) 

map.nodes[32822942] = Lorewalker({
    rewards = {Achievement({id = 6716, criteria = 19621})}
}) 

map.nodes[40475665] = Lorewalker({
    rewards = {Achievement({id = 6855, criteria = 19787})}
}) 

map.nodes[52398768] = Lorewalker({
    rewards = {Achievement({id = 6850, criteria = 19782})}
}) 

map.nodes[30533863] = Lorewalker({
    rewards = {Achievement({id = 6846, criteria = 19771})}
}) 

map.nodes[72223100] = Lorewalker({
    rewards = {Achievement({id = 6856, criteria = 19796})}
}) 

map.nodes[85550561] = Lorewalker({
    rewards = {Achievement({id = 7230, criteria = 20415})}
}) 


map.nodes[49704330] = Squirrel({
    id = 64798,
    label = '{npc:63289},{npc:64798}',
    rewards = {Achievement({id = 6350, criteria = {1, 10}})} 
}) 
