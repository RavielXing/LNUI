local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale
local Class = ns.Class

local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Squirrel = ns.node.Squirrel
local Lorewalker = ns.node.Lorewalker

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Transmog = ns.reward.Transmog
local Item = ns.reward.Item

local POI = ns.poi.POI
local Path = ns.poi.Path
local map = Map({id = 371, settings = true})


map.nodes[52601900] = RareElite({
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

map.nodes[54202760] = Rare({
    id = 69768,
    rewards = {
        Mount({item = 94230, id = 534}), Item({item = 94158}),
        Item({item = 94159})
    },
    pois = {
        Path({
            43201720, 44401760, 45401740, 46801880, 47402100, 47602100,
            48802140, 49402020, 49802000, 51002000, 51602000, 52601940,
            53001960, 52802080, 52602180, 52602340, 52802380, 54202760,
            53482898, 53203083, 52553207, 52853396, 52953512, 51753572, 50803680
        })
    }
}) 

map.nodes[33555078] = Rare({
    id = 50750,
    rewards = {
        Achievement({id = 7439, criteria = 21055}), 
        Transmog({item = 87649, slot = L['1h_mace']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    }
}) 

map.nodes[53804560] = Rare({
    id = 51078,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21097}), 
        Transmog({item = 87652, slot = L['1h_mace']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    },
    pois = {POI({52004460, 56404800, 53604960, 54204240})}
}) 

map.nodes[44007400] = Rare({
    id = 50338,
    rewards = {
        Achievement({id = 7439, criteria = 21069}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    },
    pois = {Path({43607220, 43807320, 44007400, 44007500, 44007580})}
}) 

map.nodes[39526260] = Rare({
    id = 50363,
    rewards = {
        Achievement({id = 7439, criteria = 21062}), 
        Transmog({item = 87646, slot = L['1h_axe']}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    }
}) 

map.nodes[42543885] = Rare({
    id = 50823,
    rewards = {
        Achievement({id = 7439, criteria = 21048}), 
        Transmog({item = 87652, slot = L['1h_mace']}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    }
}) 

map.nodes[46601680] = Rare({
    id = 50350,
    note = L['multiple_spawns'],
    rewards = {
        Achievement({id = 7439, criteria = 21076}), 
        Transmog({item = 87643, slot = L['2h_mace']}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    },
    pois = {POI({40801520, 42601620, 42201760, 48001840, 48202060})}
}) 

map.nodes[64437409] = Rare({
    id = 50782,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 7439, criteria = 21090}), 
        Transmog({item = 87650, slot = L['crossbow']}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    }
}) 

map.nodes[57377169] = Rare({
    id = 50808,
    rewards = {
        Achievement({id = 7439, criteria = 21083}), 
        Transmog({item = 87651, slot = L['staff']}), 
        Transmog({item = 87642, slot = L['staff']}), 
        Transmog({item = 87590, slot = L['cloth']}), 
        Transmog({item = 87589, slot = L['plate']}), 
        Transmog({item = 87588, slot = L['mail']}), 
        Transmog({item = 87594, slot = L['plate']}), 
        Transmog({item = 87591, slot = L['leather']}), 
        Transmog({item = 87586, slot = L['cloth']}), 
        Transmog({item = 87593, slot = L['plate']}), 
        Transmog({item = 87592, slot = L['mail']}), 
        Transmog({item = 87587, slot = L['leather']}) 
    }
}) 


map.nodes[39400730] = Treasure({
    label = '{item:85776}',
    quest = 31397,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 85776, slot = L['dagger']}) 
    }
}) 

map.nodes[43021161] = Treasure({
    label = '{item:86198}',
    quest = 31403,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86198, slot = L['2h_mace']}) 
    },
    pois = {POI({40171367, 41191375, 41761763})}
}) 

local cave = Map({id = 373, settings = true})
local AncientPick = Class('AncientPick', Treasure, {
    label = '{item:85777}',
    quest = 31399,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 85777, slot = L['1h_axe']}) 
    }
}) 

map.nodes[45972897] = AncientPick({note = L['ancient_pick']})
cave.nodes[33107800] = AncientPick()
cave.nodes[44007050] = AncientPick()
cave.nodes[43703850] = AncientPick()
cave.nodes[38704750] = AncientPick()
cave.nodes[32606270] = AncientPick()
cave.nodes[38231394] = AncientPick()

map.nodes[47106740] = Treasure({
    label = '{item:86196}',
    quest = 31402,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86196, slot = L['staff']}) 
    },
    pois = {POI({46207120, 44906460})}
}) 

map.nodes[39254665] = Treasure({
    label = '{item:86199}',
    quest = 31307,
    rewards = {
        Achievement({
            id = 7284,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Transmog({item = 86199, slot = L['1h_sword']}) 
    }
}) 


map.nodes[26203240] = Treasure({
    label = '{item:85780}',
    icon = 'chest_yw',
    quest = 31400,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 85780})
    }
}) 

map.nodes[31902780] = Treasure({
    label = '{item:85781}',
    icon = 'chest_yw',
    quest = 31401,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 85781})
    }
}) 

map.nodes[23503500] = Treasure({
    label = '{item:86216}',
    icon = 'chest_yw',
    quest = 31404,
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }), 
        Item({item = 86216}) 
    }
}) 

map.nodes[51009999] = Treasure({
    quest = 31864,
    label = L['ships_locker'],
    note = L['ships_locker_note'],
    icon = 'chest_yw',
    rewards = {
        Achievement({
            id = 7997,
            criteria = {id = 1, qty = true, suffix = L['completed']}
        }) 
    }
}) 

map.nodes[24605320] = Treasure({
    quest = 31864,
    label = L['chest_of_supplies'],
    icon = 'chest_bn',
    note = L['chest_of_supplies_note']
}) 

map.nodes[46308070] = Treasure({
    quest = 31865,
    label = L['offering_of_rememberance'],
    note = L['offering_of_rememberance_note'],
    icon = 'chest_bn'
}) 

map.nodes[62402750] = Treasure({
    quest = 31866,
    label = L['stash_of_gems'],
    note = L['stash_of_gems_note'],
    icon = 'chest_bn'
}) 


map.nodes[26392833] = Lorewalker({
    rewards = {Achievement({id = 6850, criteria = 19781})}
}) 

map.nodes[35763047] = Lorewalker({
    rewards = {Achievement({id = 6858, criteria = 19803})}
}) 

map.nodes[37303012] = Lorewalker({
    rewards = {Achievement({id = 7230, criteria = 20416})}
}) 

map.nodes[42271746] = Lorewalker({
    rewards = {Achievement({id = 6754, criteria = 19664})}
}) 

map.nodes[67722935] = Lorewalker({
    rewards = {Achievement({id = 6716, criteria = 19618})}
}) 

map.nodes[47074511] = Lorewalker({
    rewards = {Achievement({id = 6855, criteria = 19785})}
}) 

map.nodes[42251745] = Lorewalker({
    rewards = {Achievement({id = 6754, criteria = 19664})}
}) 

map.nodes[66028756] = Lorewalker({
    rewards = {Achievement({id = 6846, criteria = 19768})}
}) 

map.nodes[55885684] = Lorewalker({
    rewards = {Achievement({id = 6855, criteria = 19786})}
}) 


map.nodes[33135178] = Squirrel({
    id = 59770,
    fgroup = 'shrine_fly',
    rewards = {Achievement({id = 6350, criteria = 15})} 
}) 

map.nodes[36675848] = Squirrel({
    id = 59770,
    fgroup = 'shrine_fly',
    rewards = {Achievement({id = 6350, criteria = 15})} 
}) 

map.nodes[45116052] = Squirrel({
    id = 64774,
    rewards = {Achievement({id = 6350, criteria = 9})} 
}) 

map.nodes[66058568] = Squirrel({
    id = 59356,
    rewards = {Achievement({id = 6350, criteria = 4})} 
}) 
