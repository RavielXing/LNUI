local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale
local Class = ns.Class

local Rare = ns.node.Rare
local Collectible = ns.node.Collectible
local Treasure = ns.node.Treasure
local Squirrel = ns.node.Squirrel

local Achievement = ns.reward.Achievement
local Toy = ns.reward.Toy
local Item = ns.reward.Item
local Transmog = ns.reward.Transmog

local POI = ns.poi.POI
local Path = ns.poi.Path
local map = Map({id = 376, settings = true})


map.nodes[34605960] = Rare({
    id = 51059,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21098}), 
        Toy({item = 86565, id = 442}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    },
    pois = {POI({32806280, 37806060, 39605760})}
}) 

map.nodes[16803520] = Rare({
    id = 50828,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21049}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    },
    pois = {POI({15603100, 15403260, 14003820, 16604100, 19003580})}
}) 

map.nodes[18607760] = Rare({
    id = 50351,
    rewards = {
        Achievement({id = 7439, criteria = 21077}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    }
}) 

map.nodes[09805380] = Rare({
    id = 50364,
    rewards = {
        Achievement({id = 7439, criteria = 21063}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    },
    pois = {
        Path({
            09075924, 09115843, 09575791, 09715717, 09615650, 10235613,
            10785665, 11425638, 11715559, 11895483, 11935411, 11715330,
            11615246, 11885169, 12105093, 12255015, 12304943, 12324869,
            11624879, 10964875, 10764797, 10404739, 09644735, 09214794,
            09604853, 10104906, 09964982, 09325010, 08945068, 09225140,
            09465213, 09715298, 09845375, 09625455, 09275520, 08685596,
            08365671, 08205750, 08125867, 08195949, 08576003, 09156037, 09075924
        })
    }
}) 

map.nodes[88601800] = Rare({
    id = 50811,
    rewards = {
        Achievement({id = 7439, criteria = 21084}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    }
}) 

map.nodes[70605260] = Rare({
    id = 50783,
    rewards = {
        Achievement({id = 7439, criteria = 21091}), 
        Toy({item = 86583, id = 454}),
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    },
    pois = {
        Path({
            67406000, 68605760, 69005620, 69605460, 70605260, 71605120,
            72605260, 73805260, 74604880, 75204700, 75804680
        })
    }
}) 

map.nodes[60203920] = Rare({
    id = 50766,
    rewards = {
        Achievement({id = 7439, criteria = 21056}), 
        Transmog({item = 87599, slot = L['leather']}), 
        Transmog({item = 87600, slot = L['mail']}), 
        Transmog({item = 87596, slot = L['mail']}), 
        Transmog({item = 87595, slot = L['leather']}), 
        Transmog({item = 87597, slot = L['cloth']}), 
        Transmog({item = 87602, slot = L['plate']}), 
        Transmog({item = 87598, slot = L['cloth']}), 
        Transmog({item = 87601, slot = L['plate']}), 
        Transmog({item = 87603, slot = L['plate']}) 
    },
    pois = {
        POI({
            54603660, 57603380, 58003820, 60203920, 59203720, 54203260,
            54003160, 52802860, 52202860
        })
    }
}) 

map.nodes[37002560] = Rare({
    id = 50339,
    rewards = {
        Achievement({id = 7439, criteria = 21070}) 
    }
}) 


map.nodes[46802460] = Treasure({
    quest = 31284,
    label = '{item:85973}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Toy({item = 85973, id = 485}) 
    }
}) 

map.nodes[45403820] = Treasure({
    quest = 31292,
    label = '{item:86079}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86079}) 
    }
}) 

map.nodes[19103790] = Treasure({
    quest = 31407,
    label = '{item:86218}',
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86218, slot = L['staff']}) 
    },
    pois = {POI({15402910, 17503570, 15003370, 19004250})}
}) 

map.nodes[43603750] = Treasure({
    quest = 31406,
    label = L['cache_of_pilfered_goods'],
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }) 
    }
}) 

map.nodes[23802840] = Treasure({
    quest = 31405,
    label = L['virmen_treasure_cache'],
    note = L['in_cave'],
    icon = 'chest_yw',
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }) 
    },
    pois = {POI({23213069})}
}) 

map.nodes[75005520] = Treasure({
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
    pois = {POI({77235743})}
}) 

map.nodes[92003900] = Treasure({
    quest = 31869,
    label = '{item:87524}',
    icon = 'chest_bn',
    rewards = {Item({item = 87524})}
}) 

map.nodes[52076376] = Treasure({
    quest = 37246,
    label = L['mysterious_fruit_pile'],
    rewards = {Item({item = 110505})} 
}) 


local Lorewalker = Class('Lorewalker', Collectible,
    {icon = 645218, group = ns.groups.LOREWALKER})

map.nodes[55064713] = Lorewalker({
    rewards = {Achievement({id = 6856, criteria = 19794})}
}) 

map.nodes[61193467] = Lorewalker({
    rewards = {Achievement({id = 6846, criteria = 19769})}
}) 

map.nodes[18833168] = Lorewalker({
    rewards = {Achievement({id = 6858, criteria = 19801})}
}) 

map.nodes[83242116] = Lorewalker({
    rewards = {Achievement({id = 6850, criteria = 19783})}
}) 

map.nodes[20215589] = Lorewalker({
    rewards = {Achievement({id = 6856, criteria = 19793})}
}) 

map.nodes[34606391] = Lorewalker({
    rewards = {Achievement({id = 6856, criteria = 19795})}
}) 


map.nodes[68416747] = Squirrel({
    label = '{npc:64782}, {npc:64784}, {npc:64786}',
    rewards = {Achievement({id = 6350, criteria = {2, 11, 12}})}
}) 

map.nodes[70745524] = Squirrel({
    id = 64787,
    rewards = {Achievement({id = 6350, criteria = 16})}
}) 
