local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale

local Item = ns.node.Item


local map = Map({id = 2541, settings = true})


map.nodes[55264393] = Item({icon = 134301, id = 213202, quest = 79550})







map.nodes[62736680] = ns.node.Collectible({
    icon = 135999,
    label = '{achievement:61081}',
    note = L['share_a_drink_note'],
    rewards = {
        ns.reward.Achievement({
            id = 61081,
            criteria = {
                108572, 108573, 108574, 108575, 108576, 108577, 108578, 108579,
                108580, 108581, 108582, 108583, 108584, 108585, 108586, 108587,
                108588, 108589, 108590, 108591, 108592, 108593, 108594, 108595,
                108596
            }
        })
    }
})


map.nodes[42004900] = ns.node.Collectible({
    icon = 466729,
    label = '{achievement:61083}',
    note = L['highly_decorated_note'],
    rewards = {
        ns.reward.Achievement({
            id = 61083,
            criteria = {
                117459, 108608, 108609, 108610, 108611, 108612, 108613, 108614,
                108615, 108616, 108617
            }
        })
    }
})

