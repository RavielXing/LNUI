local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Node = ns.node.Node

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Toy = ns.reward.Toy


local ohn = ns.maps[2023] or Map({id = 2023, settings = true}) 
local tas = ns.maps[2024] or Map({id = 2024, settings = true}) 
local tha = ns.maps[2025] or Map({id = 2025, settings = true}) 
local tws = ns.maps[2022] or Map({id = 2022, settings = true}) 
local val = ns.maps[2112] or Map({id = 2112, settings = true}) 

local sto = ns.maps[84] or Map({id = 84, settings = true}) 
local org = ns.maps[85] or Map({id = 85, settings = true}) 
local dur = ns.maps[1] or Map({id = 1, settings = true}) 


local Coin = Class('Coin', Node, {
    label = L['rumble_coin_bag'],
    icon = 5149946,
    group = ns.groups.WARCRAFT_RUMBLE,
    rewards = {
        Item({item = 202162}) 
    }
}) 

local Foil = Class('Foil', Node, {
    label = L['rumble_foil_bag'],
    icon = 5149946,
    group = ns.groups.WARCRAFT_RUMBLE,
    rewards = {
        Item({item = 202395}) 
    }
}) 

local Both = Class('Both', Node, {
    label = L['rumble_both_bags'],
    icon = 5149946,
    group = ns.groups.WARCRAFT_RUMBLE,
    rewards = {
        Item({item = 202162}), 
        Item({item = 202395}) 
    }
})

local Machine = Class('Machine', ns.node.Collectible, {
    label = L['warcraft_rumble_machine'],
    icon = 5149946,
    group = ns.groups.WARCRAFT_RUMBLE,
    rewards = {
        Achievement({
            id = 17361,
            criteria = {
                57988, 
                57989, 
                57990, 
                57991, 
                57992, 
                57993, 
                57994 
            }
        }), 
        Toy({item = 201931}), 
        Toy({item = 202261}), 
        Toy({item = 202851}), 
        Toy({item = 202856}), 
        Toy({item = 202859}), 
        Toy({item = 202862}), 
        Toy({item = 202865}) 
    }
}) 


sto.nodes[31203740] = Coin({
    location = L['wr_sto_coin_01'],
    quest = 74844,
    parent = {37, 13}
})
sto.nodes[38704610] = Foil({
    location = L['wr_sto_foil_01'],
    quest = 74286,
    parent = {37, 13}
})
sto.nodes[75108600] = Foil({
    location = L['wr_sto_foil_02'],
    quest = 73952,
    parent = {37, 13}
})
sto.nodes[28424122] = Machine({parent = {37, 13}})


dur.nodes[56001200] = Foil({
    location = L['wr_dur_foil_01'],
    quest = 74287,
    parent = {1, 12}
})
org.nodes[54067520] = Foil({
    location = L['wr_org_foil_01'],
    quest = 74848,
    parent = {1, 12}
})
org.nodes[54507738] = Coin({
    location = L['wr_org_coin_01'],
    quest = 74845,
    parent = {1, 12}
})
org.nodes[50548249] = Machine({parent = {1, 12}})


tws.nodes[56461925] = Both({
    location = L['wr_tws_both_01'],
    quest = {73182, 75039}, 
    parent = {1978}
})
tws.nodes[34606370] = Foil({
    location = L['wr_tws_foil_01'],
    quest = 74851,
    parent = {1978}
})
tws.nodes[63107860] = Foil({
    location = L['wr_tws_foil_02'],
    quest = 74850,
    parent = {1978}
})


ohn.nodes[19128201] = Both({
    location = L['wr_ohn_both_01'],
    quest = {73928, 75040}, 
    parent = {1978}
})
ohn.nodes[81807790] = Foil({
    location = L['wr_ohn_foil_02'],
    quest = 75036,
    parent = {1978}
})


tas.nodes[07504755] = Both({
    location = L['wr_tas_both_01'],
    quest = {73936, 75041}, 
    parent = {1978}
})
tas.nodes[57303770] = Foil({
    location = L['wr_tas_foil_01'],
    quest = 75037,
    parent = {1978}
})


tha.nodes[49205840] = Both({
    location = L['wr_tha_both_01'],
    quest = {74843, 75038}, 
    parent = {1978}
})
tha.nodes[57006680] = Foil({
    location = L['wr_tha_foil_01'],
    quest = 74852,
    parent = {1978}
})


val.nodes[45504710] = Coin({
    location = L['wr_val_coin_01'],
    quest = 73180,
    parent = {1978}
})
val.nodes[46104670] = Foil({
    location = L['wr_val_foil_01'],
    quest = 74849,
    parent = {1978}
})
val.nodes[48104660] = Machine({location = L['wr_val_machine'], parent = {1978}})
