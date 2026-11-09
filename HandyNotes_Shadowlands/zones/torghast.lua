local ADDON_NAME, ns = ...

local L = ns.locale
local Map = ns.Map

local Node = ns.node.Node

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Title = ns.reward.Title
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local NIGHTFAE = ns.covenants.FAE


local map = Map({id = 1911, settings = true, secret = true})


map.nodes[53284528] = Node({
    label = L['torghast_the_tower_of_the_damned'],
    sublabel = L['torghast_reward_sublabel'],
    note = L['torghast_boss_note'],
    icon = 3642306,
    scale = 1.5,
    rewards = {
        Transmog({item = 187027}), 
        Transmog({item = 187030}), 
        Transmog({item = 187031}), 
        Transmog({item = 187032}), 
        Transmog({item = 187038}), 
        Transmog({item = 187039}), 
        Transmog({item = 187040}), 
        Transmog({item = 187041}), 
        Transmog({item = 187042}), 
        Transmog({item = 187043}), 
        Transmog({item = 187044}), 
        Transmog({item = 187045}), 
        Transmog({item = 187046}), 
        Transmog({item = 187096}), 
        Transmog({item = 188686, slot = L['cloak']}), 
        Transmog({item = 188687, slot = L['cloak']}), 
        Transmog({item = 188688, slot = L['cloak']}), 
        Spacer(), Toy({item = 187075}), 
        Spacer(), Section(L['torghast_soulshape_note']),
        Item({item = 189977, quest = 65509, covenant = NIGHTFAE}), 
        Item({item = 189971, quest = 65504, covenant = NIGHTFAE}), 
        Item({item = 189975, quest = 65507, covenant = NIGHTFAE}), 
        Item({item = 189987, quest = 65515, covenant = NIGHTFAE}), 
        Item({item = 189976, quest = 65508, covenant = NIGHTFAE}), 
        Spacer(), Section(L['colossal_umbrahide_mawrat_note']),
        Mount({item = 188700, id = 1565}) 
    }
})

map.nodes[57284528] = Node({
    label = L['torghast_the_tower_of_the_damned'],
    sublabel = L['torghast_reward_sublabel'],
    note = L['torghast_vendor_note'],
    icon = 3642306,
    scale = 1.5,
    rewards = {
        Transmog({item = 187034, slot = L['cloak']}), 
        Transmog({item = 187082, slot = L['cloak']}), 
        Transmog({item = 187083, slot = L['cloak']}), 
        Transmog({item = 187085}), 
        Transmog({item = 187086}), 
        Transmog({item = 187087}), 
        Transmog({item = 187088}), 
        Transmog({item = 187089}), 
        Transmog({item = 187090}), 
        Transmog({item = 187095}), 
        Transmog({item = 187098}), 
        Transmog({item = 187099}), 
        Transmog({item = 187100}), 
        Transmog({item = 187101}) 
    }
})

map.nodes[55285000] = Node({
    label = L['torghast_the_tower_of_the_damned'],
    sublabel = L['torghast_reward_sublabel'],
    note = L['torghast_reward_note'],
    icon = 3642306,
    scale = 1.5,
    rewards = {
        Achievement({
            id = 14501,
            criteria = ({id = 49174, qty = true, suffix = L['phantasma_note']})
        }), 
        Achievement({
            id = 14773,
            criteria = ({
                id = 49953,
                qty = true,
                suffix = L['bloating_fodder_note']
            })
        }), 
        Achievement({id = 14776}), 
        Achievement({
            id = 15075,
            criteria = {
                52170, 
                52171, 
                52172 
            }
        }), 
        Achievement({id = 15091}), 
        Achievement({
            id = 15092,
            criteria = {
                52203, 
                52204, 
                52205, 
                52206 
            }
        }), 
        Achievement({
            id = 15324,
            criteria = {
                52870, 
                52871, 
                52872, 
                52873, 
                52874 
            }
        }), 
        Section(L['flawless_master_note']), Mount({item = 188736, id = 1564}), 
        Spacer(), Section(L['tower_ranger_note']),
        Title({id = 450, criteria = 15324, pattern = '{player}, {title}'}) 
    }
})


map.nodes[47731915] = Node({
    label = L['skoldus_hall'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 3555135,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48160}), 
        Achievement({
            id = 14498,
            criteria = {
                49162, 
                49163 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49977, 
                49991, 
                49979, 
                49981, 
                49982, 
                49985, 
                49986, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52847}), 
        Pet({item = 183117, id = 3028}), 
        Pet({item = 183191, id = 3029}), 
        Pet({item = 183192, id = 3032}), 
        Pet({item = 183193, id = 3030}), 
        Pet({item = 183194, id = 3033}) 
    }
}) 

map.nodes[55191700] = Node({
    label = L['fracture_chambers'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 3592448,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48161}), 
        Achievement({
            id = 14498,
            criteria = {
                49164, 
                49165, 
                49167 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49991, 
                49979, 
                49985, 
                49986, 
                49987, 
                49988, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52848}) 
    }
}) 

map.nodes[63001915] = Node({
    label = L['the_soulforges'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 467102,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48162}), 
        Achievement({
            id = 14498,
            criteria = {
                49159, 
                49161, 
                49166, 
                49168 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49977, 
                49991, 
                49979, 
                49981, 
                49982, 
                49985, 
                49986, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52845}), 
        Pet({item = 183117, id = 3028}), 
        Pet({item = 183191, id = 3029}), 
        Pet({item = 183194, id = 3033}) 
    }
}) 

map.nodes[73943537] = Node({
    label = L['coldheart_interstitia'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 3552748,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48164}), 
        Achievement({
            id = 14498,
            criteria = {
                49158, 
                49516, 
                49517 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49974, 
                49977, 
                49991, 
                49979, 
                49981, 
                49982, 
                49985, 
                49986, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52846}), 
        Pet({item = 183115, id = 3026}), 
        Pet({item = 183116, id = 3027}) 
    }
}) 

map.nodes[75474699] = Node({
    label = L['mortregar'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 3586456,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48163}), 
        Achievement({
            id = 14498,
            criteria = {
                49169, 
                49170, 
                49171, 
                49515 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49976, 
                49991, 
                49979, 
                49984, 
                49985, 
                49986, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52844}), 
        Pet({item = 183195, id = 3034}) 
    }
}) 

map.nodes[73845861] = Node({
    label = L['the_upper_reaches'],
    sublabel = L['torghast_reward_sublabel'],
    icon = 522867,
    scale = 1.5,
    rewards = {
        Achievement({id = 14810, criteria = 48165}), 
        Achievement({
            id = 14498,
            criteria = {
                49160, 
                49172, 
                49173 
            }
        }), 
        Achievement({
            id = 14778,
            criteria = {
                49991, 
                49979, 
                49982, 
                49985, 
                49986, 
                49987, 
                49988, 
                49989 
            }
        }), 
        Achievement({id = 15322, criteria = 52843}), 
        Pet({item = 183117, id = 3028}), 
        Pet({item = 183191, id = 3029}), 
        Pet({item = 183194, id = 3033}) 
    }
}) 


map.nodes[62947482] = Node({
    label = L['adamant_vaults'],
    icon = 3853943,
    scale = 1.5,
    requires = ns.requirement.GarrisonTalent(1788),
    rewards = {
        Transmog({item = 187081, slot = L['cloak']}), 
        Transmog({item = 187084, slot = L['cloak']}), 
        Transmog({item = 187025, slot = L['cloak']}), 
        Transmog({item = 187093}), 
        Transmog({item = 187092}), 
        Transmog({item = 187094}), 
        Transmog({item = 187091}), 
        Spacer(), 
        Pet({item = 186549, id = 3130}), 
        Toy({item = 187417}), 
        Item({item = 187148, quest = 64347}), 
        Item({item = 185049, quest = 63605, covenant = NIGHTFAE}), 
        Achievement({id = 15324, criteria = 52871}) 
    }
}) 


map.nodes[55197712] = Node({
    label = L['twisting_corridors'],
    icon = 3717273,
    scale = 1.5,
    requires = ns.requirement.Quest(62836),
    rewards = {
        Section(L['torghast_layer2']), Pet({item = 183412, id = 3041}), 
        Spacer(), Section(L['torghast_layer4']), Toy({item = 184223}), 
        Spacer(), Section(L['torghast_layer6']),
        Title({id = 438, criteria = 14568, pattern = '{title} {player}'}), 
        Spacer(), Section(L['torghast_layer8']),
        Mount({item = 184166, id = 1442}), 
        Achievement({id = 15324, criteria = 52872}) 
    }
}) 


map.nodes[47447453] = Node({
    label = L['the_jailers_gauntlet'],
    note = L['the_jailers_gauntlet_note'],
    icon = 3717264,
    scale = 1.5,
    rewards = {
        Section(L['torghast_layer1']), Pet({item = 188679, id = 3221}), 
        Spacer(), Section(L['torghast_layer2']), Toy({item = 188952}), 
        Spacer(), Section(L['torghast_layer3']),
        Title({id = 449, criteria = 15253, pattern = '{title} {player}'}), 
        Spacer(), Section(L['torghast_layer4']),
        Mount({item = 188696, id = 1566}), 
        Achievement({id = 15324, criteria = 52873}) 
    }
}) 


map.nodes[36044728] = Node({
    label = L['the_box_of_many_things'],
    note = L['the_box_of_many_things_note'],
    icon = 4094821,
    scale = 1.5,
    requires = ns.requirement.Quest(64216),
    rewards = {
        Achievement({id = 15076}), 
        Achievement({id = 15079}), 
        Achievement({id = 15080}), 
        Section(L['many_many_things_section']), Pet({item = 186551, id = 3132}) 
    }
}) 


map.nodes[15786023] = Node({
    label = L['the_runecarver'],
    icon = 607854,
    scale = 1.5,
    rewards = {
        Achievement({id = 14754}), 
        Achievement({id = 14755}), 
        Achievement({
            id = 14795,
            criteria = ({
                id = 49892,
                qty = true,
                suffix = L['clearing_the_fog_suffix']
            }) 
        })
    }
})
