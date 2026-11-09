local ADDON_NAME, ns = ...
local L = ns.locale
local Map = ns.Map

local Pet = ns.reward.Pet
local Transmog = ns.reward.Transmog


local map = Map({id = 75, settings = true, secret = true})


map.nodes[50704110] = ns.node.AnniversaryNPC({
    id = 158061,
    icon = 136235,
    rewards = {
        Transmog({item = 147885}), 
        Transmog({item = 178514, slot = L['cloak']}), 
        Pet({item = 136925, id = 1890}), 
        Pet({item = 186556, id = 3100}) 
    }
}) 
