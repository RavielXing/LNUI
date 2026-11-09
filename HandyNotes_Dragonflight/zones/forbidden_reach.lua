local ADDON_NAME, ns = ...

local L = ns.locale
local Map = ns.Map

local Rare = ns.node.Rare
local Treasure = ns.node.Treasure

local Item = ns.reward.Item
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 2118, settings = true})
local creche = Map({id = 2109, settings = false})


map.nodes[32914104] = Rare({
    id = 191729,
    vignette = 5129,
    location = L['in_small_cave'],
    quest = 66966,
    pois = {POI({33724344})} 
}) 

map.nodes[28473653] = Rare({
    id = 191713,
    vignette = 5130,
    location = L['in_small_cave'],
    quest = 66967,
    pois = {POI({33653370})} 
}) 

map.nodes[54964307] = Rare({id = 181427, quest = 64859}) 

map.nodes[56496548] = Rare({
    id = 191746,
    vignette = 5133,
    quest = 66975,
    rewards = {
        Item({item = 194741}) 
    }
}) 

map.nodes[79497439] = Rare({
    id = 182280,
    vignette = 5132,
    location = L['in_small_cave'],
    quest = 66973,
    rewards = {
        Item({item = 194883}) 
    },
    pois = {
        POI({77117292}) 
    }
}) 

map.nodes[57406020] = Rare({
    id = 186355,
    vignette = 5043,
    location = L['in_waterfall_cave'],
    rewards = {
        Item({item = 197727}) 
    },
    pois = {POI({59905900})}
}) 


map.nodes[42043442] = Treasure({
    label = L['bag_of_enchanted_wind'],
    note = L['bag_of_enchanted_wind_note'],
    quest = 65909,
    rewards = {
        Item({item = 193840}) 
    },
    pois = ({
        Path({
            41353512, 41163475, 41653383, 42133318, 42823238, 42333126,
            41733062, 41123049, 40663090
        })
    })
}) 

map.nodes[41772301] = Treasure({
    label = '{npc:191992}',
    location = L['in_small_cave'],
    quest = 67013,
    rewards = {
        Item({item = 194511}) 
    }
}) 

map.nodes[35576977] = Treasure({
    label = L['hessethiash_treasure'],
    location = L['in_small_cave'],
    quest = 66876,
    rewards = {
        Transmog({item = 195885, slot = L['cloak']}) 
    }
}) 

map.nodes[30536442] = Treasure({
    label = L['lost_draconic_hourglass'],
    quest = 66974
}) 

map.nodes[62204310] = Treasure({
    label = L['suspicious_bottle_treasure'],
    location = L['in_small_cave'],
    quest = 65908,
    rewards = {
        Item({item = 195580}) 
    },
    pois = {
        POI({63474569}) 
    }
}) 

creche.nodes[38297451] = Treasure({
    label = L['mysterious_wand'],
    location = L['mysterious_wand_note'],
    quest = 66010,
    rewards = {
        Item({item = 193861}) 
    },
    pois = {POI({35887398})} 
}) 
