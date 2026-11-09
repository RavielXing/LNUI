local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Quest = ns.reward.Quest
local Recipe = ns.reward.Recipe
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Spell = ns.reward.Spell
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Circle = ns.poi.Circle
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 337, settings = false, secret = true}) 

local dazaralor = Map({id = 1165, settings = false}) 
local zandalar = Map({id = 875, settings = false}) 
local zulduzar = Map({id = 862, settings = false}) 


map.nodes[29324855] = Collectible({
    label = '{item:203737}',
    icon = 132528,
    note = L['zg_unlock_note_01'] .. '\n\n' ..
           L['zg_unlock_note_02'] .. '\n\n' ..
           L['zg_unlock_note_03'] .. '\n\n' ..
           L['zg_unlock_note_04'] .. '\n\n' ..
           L['zg_unlock_note_05'],
    quest = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    pois = {
        Path({
            color = 'Blue',
            points = {
                29324855, 32264908, 34904665, 36504656, 38044739, 38814896,
                43925085, 44145019, 43484648, 42604260, 42664128, 42383980,
                44833984, 44724083, 45494083, 45654471, 48684471, 48764058,
                49314058, 49264132
            }
        }), 
        POI({color = 'Blue', points = {48684471}}), 
        POI({color = 'Blue', points = {49264132}}), 
        Path({
            color = 'Red',
            points = {44833984, 46433963, 46433617, 50933617, 50933964}
        }), 
        POI({color = 'Red', points = {50933964}}) 
    },
    rewards = {
        Achievement({id = 17366}), 
        Quest({id = 74576}) 
    }
}) 

local Rinwosho = Class('Rinwosho', Collectible, {
    id = 143138,
    icon = 132528,
    note = L['zg_unlock_note_05'] .. '\n\n' ..
           L['zg_unlock_note_06'],
    quest = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    requires = ns.requirement.Item(203737), 
    rewards = {
        Achievement({id = 17366}), 
        Item({item = 203767}) 
    }
}) 

dazaralor.nodes[55008700] = Rinwosho()
zulduzar.nodes[59645805] = Rinwosho()
zandalar.nodes[59027053] = Rinwosho()


local BigBagOBijous = Class('BigBagOBijous', Collectible, {
    label = '{item:203774}',
    icon = 132528,
    questDeps = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    fgroup = 'offering_bone_pile',
    IsEnabled = function() return true end,
    pois = {
        Path({Circle({origin = 51675708, radius = 3})}), 
        Path({Circle({origin = 61398279, radius = 3})}), 
        Path({Circle({origin = 47722377, radius = 3})}), 
        Path({Circle({origin = 30031935, radius = 3})}) 
    }
}) 

function BigBagOBijous.getters:note()
    local function count(id)
        if ns.PlayerHasItem(id) then
            return ns.status.Green(C_Item.GetItemCount(id, true))
        else
            return ns.status.Red(0)
        end
    end

    local note = L['zg_zandalari_bijous_note_01'] .. '\n\n'
    note = note .. L['zg_zandalari_bijous_note_02'] .. '\n\n'
    note = note .. L['zg_zandalari_bijous_note_03'] .. '\n\n'
    note = note .. count(203765) .. ' {item:203765}\n'
    note = note .. count(203766) .. ' {item:203766}\n'
    note = note .. count(203767) .. ' {item:203767}\n'
    note = note .. count(203768) .. ' {item:203768}\n'
    note = note .. count(203769) .. ' {item:203769}\n'
    note = note .. count(203770) .. ' {item:203770}\n'
    note = note .. count(203771) .. ' {item:203771}\n'
    note = note .. count(203772) .. ' {item:203772}\n'
    note = note .. count(203773) .. ' {item:203773}'
    return note
end

map.nodes[31364619] = BigBagOBijous()


map.nodes[54773273] = Collectible({
    label = '{achievement:17367}',
    icon = 132595,
    note = L['zg_fishing_note_01'] .. '\n\n' ..
           L['zg_fishing_note_02'] .. '\n\n' ..
           L['zg_fishing_note_03'],
    requires = ns.requirement.Spell(401577), 
    questDeps = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    rewards = {
        Achievement({id = 17367}), 
        Item({item = 203742, quest = 74579}), 
        Item({item = 203743, quest = 74579}) 
    }
}) 


map.nodes[56625126] = Collectible({
    label = '{item:203757}',
    icon = 651093,
    note = L['zg_brazier_of_madness_note'],
    questDeps = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    rewards = {
        Toy({item = 203757}) 
    },
    pois = {
        Path({56625126, 57415146, 58075110, 58234813, 61374631}), 
        POI({61374631}) 
    }
}) 


map.nodes[56624826] = Collectible({
    label = '{spell:24266}',
    icon = 134711,
    note = L['zg_gurubashi_mojo_madness_note'],
    questDeps = 74376, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    requires = ns.requirement.Profession(171),
    rewards = {
        Spell({item = 19931, spell = 24266}) 
    },
    pois = {
        Path({56624826, 56625126, 57415146, 58075110, 58234813, 61374631}), 
        POI({61374631}) 
    }
}) 


local BonePile = Class('BonePile', Collectible, {
    icon = 133731,
    requires = ns.requirement.Spell(401721), 
    questDeps = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    IsEnabled = function() return true end,
    rewards = {
        Item({item = 203959}), 
        Recipe({item = 203833, profession = 164}), 
        Recipe({item = 203834, profession = 164}), 
        Recipe({item = 203835, profession = 164}), 
        Recipe({item = 203825, profession = 164}), 
        Recipe({item = 203831, profession = 164}), 
        Recipe({item = 203828, profession = 164}), 
        Recipe({item = 203824, profession = 164}), 
        Recipe({item = 203829, profession = 164}), 
        Recipe({item = 203827, profession = 164}), 
        Recipe({item = 203837, profession = 164}), 
        Recipe({item = 203832, profession = 164}), 
        Recipe({item = 203830, profession = 164}), 
        Recipe({item = 203826, profession = 164}), 
        Recipe({item = 203861, profession = 164}), 
        Recipe({item = 203836, profession = 164}), 
        Recipe({item = 203838, profession = 333}), 
        Recipe({item = 203841, profession = 773}), 
        Recipe({item = 203839, profession = 773}), 
        Recipe({item = 203840, profession = 773}), 
        Recipe({item = 204406, profession = 755}), 
        Recipe({item = 203842, profession = 165}), 
        Recipe({item = 203843, profession = 165}), 
        Recipe({item = 203968, profession = 165}), 
        Recipe({item = 203844, profession = 165}), 
        Recipe({item = 203847, profession = 165}), 
        Recipe({item = 203845, profession = 165}), 
        Recipe({item = 203846, profession = 165}), 
        Recipe({item = 203848, profession = 197}), 
        Recipe({item = 203849, profession = 197}), 
        Recipe({item = 203850, profession = 197}), 
        Recipe({item = 203851, profession = 197}) 
    }
})

function BonePile.getters:note()
    local function status(id, itemsNeed)
        local itemsHave = C_Item.GetItemCount(id, true);
        return ns.PlayerHasItem(id, itemsNeed) and
                   ns.status.Green(itemsHave .. '/' .. itemsNeed) or
                   ns.status.Red(itemsHave .. '/' .. itemsNeed)
    end

    local x = self.bijous[1]
    local y = self.bijous[2]
    local z = self.bijous[3]

    local note = L['zg_offering_note'] .. '\n\n'
    note = note .. status(x[1], x[2]) .. ' {item:' .. x[1] .. '}\n'
    note = note .. status(y[1], y[2]) .. ' {item:' .. y[1] .. '}\n'
    note = note .. status(z[1], z[2]) .. ' {item:' .. z[1] .. '}\n'
    return note
end

map.nodes[51675708] = BonePile({
    label = L['offering_of_fangs_label'],
    location = L['offering_of_fangs_location'],
    bijous = {{203772, 2}, {203768, 3}, {203767, 3}},
    fgroup = 'offering_bone_pile'
}) 

map.nodes[61398279] = BonePile({
    label = L['offering_of_blood_label'],
    location = L['offering_of_blood_location'],
    bijous = {{203766, 2}, {203771, 3}, {203767, 3}},
    fgroup = 'offering_bone_pile'
}) 

map.nodes[47722377] = BonePile({
    label = L['offering_of_claws_label'],
    location = L['offering_of_claws_location'],
    bijous = {{203769, 2}, {203773, 3}, {203767, 3}},
    fgroup = 'offering_bone_pile'
}) 

map.nodes[30031935] = BonePile({
    label = L['offering_of_mojo_label'],
    location = L['offering_of_mojo_location'],
    bijous = {{203770, 2}, {203765, 3}, {203767, 3}},
    fgroup = 'offering_bone_pile'
}) 


map.nodes[30324949] = Collectible({
    id = 143138,
    icon = 133791,
    note = L['zg_vendor_note_01'] .. '\n\n' ..
           L['zg_vendor_note_02'] .. '\n\n' ..
           L['zg_vendor_note_03'] .. '\n\n' ..
           '{item:19698} + {item:19699} + {item:19700}\n' ..
           '{item:19704} + {item:19705} + {item:19706}\n' ..
           '{item:19701} + {item:19702} + {item:19703}',
    questDeps = 74576, 
    group = ns.groups.SECRETS_OF_ZULGURUB,
    rewards = {
        Recipe({item = 20012, profession = 171}), 
        Recipe({item = 20014, profession = 171}), 
        Recipe({item = 20011, profession = 171}), 
        Recipe({item = 20013, profession = 171}), 
        Recipe({item = 19777, profession = 164}), 
        Recipe({item = 19776, profession = 164}), 
        Recipe({item = 19778, profession = 164}), 
        Recipe({item = 19781, profession = 164}), 
        Recipe({item = 19779, profession = 164}), 
        Recipe({item = 19780, profession = 164}), 
        Recipe({item = 20757, profession = 333}), 
        Recipe({item = 20756, profession = 333}), 
        Recipe({item = 20000, profession = 202}), 
        Recipe({item = 20001, profession = 202}), 
        Recipe({item = 19769, profession = 165}), 
        Recipe({item = 19771, profession = 165}), 
        Recipe({item = 19770, profession = 165}), 
        Recipe({item = 19773, profession = 165}), 
        Recipe({item = 19772, profession = 165}), 
        Recipe({item = 19764, profession = 197}), 
        Recipe({item = 19765, profession = 197}), 
        Recipe({item = 19766, profession = 197}), 
        Spacer(), Section(L['zg_class_ensembles']), 
        Transmog({item = 203974, class = 'DRUID'}), 
        Transmog({item = 203975, class = 'HUNTER'}), 
        Transmog({item = 203976, class = 'MAGE'}), 
        Transmog({item = 203977, class = 'PALADIN'}), 
        Transmog({item = 203978, class = 'PRIEST'}), 
        Transmog({item = 203979, class = 'ROGUE'}), 
        Transmog({item = 203980, class = 'SHAMAN'}), 
        Transmog({item = 203981, class = 'WARLOCK'}), 
        Transmog({item = 203982, class = 'WARRIOR'}), 
        Spacer(), Section(L['zg_armor_ensembles']), 
        Transmog({item = 203983, slot = L['cloth']}), 
        Transmog({item = 203984, slot = L['leather']}), 
        Transmog({item = 203985, slot = L['mail']}), 
        Transmog({item = 203986, slot = L['plate']}) 
    }
}) 
