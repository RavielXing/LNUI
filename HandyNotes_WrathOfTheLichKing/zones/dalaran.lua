local ADDON_NAME, ns = ...
local Map = ns.Map
local L = ns.locale
local Class = ns.Class

local Collectible = ns.node.Collectible

local Achievement = ns.reward.Achievement
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy


local map = Map({id = 125, settings = true})
local sewers = Map({id = 126, settings = true})


local function HigherLearning_Rewards(criteria)
    return {
        Achievement({id = 1956, criteria = criteria}), 
        ns.reward.Item({item = 43824}) 
    }
end

local HigherLearning = Class('HigherLearning', Collectible,
    {icon = 133743, label = '{achievement:1956}'})

map.nodes[56674557] = HigherLearning({
    note = L['higher_learning_1'],
    rewards = HigherLearning_Rewards(7236)
}) 

map.nodes[52305479] = HigherLearning({
    note = L['higher_learning_2'],
    rewards = HigherLearning_Rewards(7237)
}) 

map.nodes[30774601] = HigherLearning({
    note = L['higher_learning_3'],
    rewards = HigherLearning_Rewards(7238)
}) 

map.nodes[26485222] = HigherLearning({
    note = L['higher_learning_4'],
    rewards = HigherLearning_Rewards(7239)
}) 

map.nodes[43544669] = HigherLearning({
    note = L['higher_learning_5'],
    rewards = HigherLearning_Rewards(7240)
}) 

map.nodes[64415237] = HigherLearning({
    note = L['higher_learning_6'],
    rewards = HigherLearning_Rewards(7241)
}) 

map.nodes[46773914] = HigherLearning({
    note = L['higher_learning_7'],
    rewards = HigherLearning_Rewards(7242)
}) 

map.nodes[46784001] = HigherLearning({
    note = L['higher_learning_8'],
    rewards = HigherLearning_Rewards(7243)
}) 

map.nodes[24355372] = HigherLearning({
    label = '{npc:90430}',
    note = L['higher_learning_vargoth'],
    requires = {ns.requirement.Achievement(1956), ns.requirement.Toy(43824)},
    rewards = {
        Pet({id = 199, item = 44738}), 
        Toy({item = 43824}) 
    }
}) 


sewers.nodes[48504590] = Collectible({
    id = 32428,
    icon = 132196,
    rewards = {Achievement({id = 2556, criteria = 5})}
}) 

map.nodes[60704817] = Collectible({
    id = 32428,
    icon = 132196,
    note = L['dalaran_sewers'],
    rewards = {Achievement({id = 2556, criteria = 5})}
}) 


map.nodes[53696641] = Collectible({
    icon = 133785,
    label = '{achievement:2096}}',
    note = L['coinmaster_note'],
    rewards = {
        Achievement({id = 2096, criteria = {7486, 7487, 7488}}) 
    }
}) 
