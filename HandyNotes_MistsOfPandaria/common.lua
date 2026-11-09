local ADDON_NAME, ns = ...
local Class = ns.Class
local Group = ns.Group
local L = ns.locale

local Collectible = ns.node.Collectible

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Transmog = ns.reward.Transmog


ns.expansion = 5


ns.groups.KROSHIK = Group('kroshik', 458255, {defaults = ns.GROUP_HIDDEN})
ns.groups.LOREWALKER = Group('lorewalker', 645218, {defaults = ns.GROUP_HIDDEN})
ns.groups.SQUIRRELS = Group('squirrels', 237182, {defaults = ns.GROUP_HIDDEN})


ns.node.Squirrel = Class('Squirrel', Collectible, {
    group = ns.groups.SQUIRRELS,
    icon = 237182,
    note = L['squirrels_note']
})


ns.node.Lorewalker = Class('Lorewalker', Collectible,
    {icon = 645218, group = ns.groups.LOREWALKER})





local WORLD_BOSS_ENCOUNTER_IDS = {
    [691] = { 
        Achievement({id = 6480}), 
        Achievement({id = 6926, criteria = 19136}), 
        ns.reward.Spacer(), 
        Mount({item = 87771, id = 473}) 
    },
    [725] = { 
        Mount({item = 89783, id = 515}), 
        ns.reward.Spacer(), 
        Transmog({item = 90419, slot = L['leather']}), 
        Transmog({item = 90451, slot = L['leather']}), 
        Transmog({item = 90442, slot = L['leather']}), 
        Transmog({item = 90449, slot = L['cloth']}), 
        Transmog({item = 90450, slot = L['leather']}), 
        Transmog({item = 90421, slot = L['mail']}), 
        Transmog({item = 90411, slot = L['leather']}), 
        Transmog({item = 90454, slot = L['plate']}), 
        Transmog({item = 90412, slot = L['mail']}), 
        Transmog({item = 90418, slot = L['cloth']}), 
        Transmog({item = 90441, slot = L['leather']}), 
        Transmog({item = 90443, slot = L['mail']}), 
        Transmog({item = 90448, slot = L['cloth']}), 
        Transmog({item = 90410, slot = L['leather']}), 
        Transmog({item = 90413, slot = L['mail']}), 
        Transmog({item = 90445, slot = L['plate']}), 
        Transmog({item = 90420, slot = L['leather']}), 
        Transmog({item = 90439, slot = L['cloth']}), 
        Transmog({item = 90409, slot = L['cloth']}), 
        Transmog({item = 90452, slot = L['mail']}), 
        Transmog({item = 90447, slot = L['plate']}), 
        Transmog({item = 90444, slot = L['mail']}), 
        Transmog({item = 90422, slot = L['mail']}), 
        Transmog({item = 90425, slot = L['plate']}), 
        Transmog({item = 90456, slot = L['plate']}), 
        Transmog({item = 90416, slot = L['plate']}), 
        Transmog({item = 90408, slot = L['cloth']}), 
        Transmog({item = 90415, slot = L['plate']}), 
        Transmog({item = 90453, slot = L['mail']}), 
        Transmog({item = 90455, slot = L['plate']}), 
        Transmog({item = 90424, slot = L['plate']}), 
        Transmog({item = 90446, slot = L['plate']}), 
        Transmog({item = 90440, slot = L['cloak']}), 
        Transmog({item = 90423, slot = L['plate']}), 
        Transmog({item = 90414, slot = L['plate']}), 
        Transmog({item = 90417, slot = L['cloth']}) 
    },
    [814] = { 
        Achievement({id = 8028}), 
        ns.reward.Spacer(), 
        Mount({item = 95057, id = 542}) 
    },
    [826] = {}, 
    [857] = {Achievement({id = 8535, criteria = 23743})}, 
    [858] = {Achievement({id = 8535, criteria = 23744})}, 
    [859] = {Achievement({id = 8535, criteria = 23745})}, 
    [860] = {Achievement({id = 8535, criteria = 23746})}, 
    [861] = {Achievement({id = 8533})} 
}

ns.hooks.encounter.Add(nil, WORLD_BOSS_ENCOUNTER_IDS)
