
local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Node = ns.node.Node

local Achievement = ns.reward.Achievement
local Buff = ns.reward.Buff
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Toy = ns.reward.Toy

local Entrance = ns.poi.Entrance

local Gray = ns.status.Gray
local Green = ns.status.Green
local Red = ns.status.Red

local Circle = ns.poi.Circle
local Path = ns.poi.Path
local POI = ns.poi.POI

local ItemStatus = ns.tooltip.ItemStatus
local PetStatus = ns.tooltip.PetStatus

local ungoroCrater = ns.maps[78] or Map({id = 78, settings = false})

local dornogal = ns.maps[2339] or Map({id = 2339, settings = false})
local azjKahet = ns.maps[2255] or Map({id = 2255, settings = false})
local cityOfThreads = ns.maps[2213] or Map({id = 2213, settings = false})
local hallowfall = ns.maps[2215] or Map({id = 2215, settings = false})

local deadwindPass = ns.maps[42] or Map({id = 42, settings = false})
local karazhanCatacombs = ns.maps[46] or
                              Map({id = 46, settings = false, secret = true})

local northernBarrens = ns.maps[10] or Map({id = 10, settings = false})
local draenorNagrand = ns.maps[550] or Map({id = 550, settings = false})
local maldraxxus = ns.maps[1536] or Map({id = 1536, settings = false})

local valeOfEternalBlossoms = ns.maps[390] or Map({id = 390, settings = false})

local stormwind = ns.maps[84] or Map({id = 84, settings = false})
local ohn = ns.maps[2023] or Map({id = 2023, settings = false})

local azsuna = ns.maps[630] or Map({id = 630, settings = false})
local westernPlaguelands = ns.maps[22] or Map({id = 22, settings = false})

local timelessIsle = ns.maps[555] or Map({id = 555, settings = false})
local capeOfStranglethorn = ns.maps[210] or Map({id = 210, settings = false})

local northernStranglethorn = ns.maps[50] or Map({id = 50, settings = false})

local theWardensCourt = ns.maps[710] or
                            Map({id = 710, settings = false, secret = true})
local vaultOfTheWardens = ns.maps[711] or
                              Map({id = 711, settings = false, secret = true})

local wakingShores = ns.maps[2022] or Map({id = 2022, settings = false})
local valdrakken = ns.maps[2112] or Map({id = 2112, settings = false})
local forbiddenReach = ns.maps[2151] or Map({id = 2151, settings = false})

local suramar = ns.maps[680] or Map({id = 680, settings = false})

local suramarRoute = {
    82506740, 72406380, 71756560, 67705815, 66005825, 64705760, 62605455,
    56405060, 52204980, 46405060, 41405200, 36904610, 35904785, 33904935,
    32604680, 26605080, 24205560, 23205760, 22606500
}
local azsunaRoute = {
    67101730, 66601840, 66601980, 66002100, 66202180, 65402320, 65002400,
    63402980, 63203280, 59003680, 58003800, 58203860, 58604160, 58404180,
    57804280
}

local SetFocus = Map.SetFocus
function Map:SetFocus(node, coord, state, hover)
    SetFocus(self, node, coord, state, hover)
    if hover then return end
    if self == suramar and coord == 82506740 then
        SetFocus(azsuna, azsuna.nodes[57804280], 57804280, state, false)
    elseif self == azsuna and coord == 57804280 then
        SetFocus(suramar, suramar.nodes[82506740], 82506740, state, false)
    end
end

local TORCH = ns.requirement.Toy(208092)

local RattsRevenge = Class('RattsRevenge', Node, {
    icon = 'peg_rd',
    scale = 2,
    group = ns.groups.RATTS_REVENGE
})

function RattsRevenge:IsCompleted()
    if self.achievement then
        local completed = select(4, GetAchievementInfo(self.achievement))
        return completed and true or false
    end
    return Node.IsCompleted(self)
end

function RattsRevenge.getters:rlabel()
    if not self.quest and not self.achievement and
        not rawget(self, 'IsCompleted') then return nil end
    if not self:IsCompleted() then return Red(L['incomplete']) end
    return Green(L['completed'])
end

ungoroCrater.nodes[44550798] = RattsRevenge({
    label = '{item:228941}',
    note = L['inert_peculiar_key_note'],
    quest = 84676,
    requires = TORCH,
    rewards = {Item({item = 228941, bag = true})}
})

dornogal.nodes[55022896] = RattsRevenge({
    label = '{npc:230042}',
    note = L['carefully_penned_note'],
    quest = 84684,
    rlabel = Gray('1/5'),
    rewards = {Item({item = 228934, bag = true})}
})

azjKahet.nodes[69339332] = RattsRevenge({
    label = '{item:228935}',
    note = L['unfinished_note'],
    quest = 84684,
    rlabel = Gray('2/5'),
    rewards = {Item({item = 228935, bag = true})},
    pois = {Entrance({68789326})}
})

cityOfThreads.nodes[31502076] = RattsRevenge({
    label = '{item:228936}',
    note = L['hastily_scrawled_note'],
    parent = azjKahet,
    quest = 84684,
    rlabel = Gray('3/5'),
    rewards = {Item({item = 228936, bag = true})}
})

hallowfall.nodes[50728663] = RattsRevenge({
    label = '{item:228937}',
    note = L['water_resistant_note'],
    quest = 84684,
    rlabel = Gray('4/5'),
    rewards = {Item({item = 228937, bag = true})},
    pois = {Entrance({49048542})}
})

azjKahet.nodes[56381746] = RattsRevenge({
    label = '{item:228938}',
    note = L['peculiar_gem_note'],
    quest = 84684,
    rlabel = Gray('5/5'),
    rewards = {Item({item = 228938, bag = true})},
    pois = {Entrance({55121888})}
})

deadwindPass.nodes[46766907] = RattsRevenge({
    label = L['karazhan_catacombs_label'],
    note = L['karazhan_catacombs_entrance_note'],
    OnClick = function()
        if not InCombatLockdown() then
            C_Map.OpenWorldMap(karazhanCatacombs.id)
        end
    end,
    requires = {
        TORCH,
        ns.requirement.Item(44124)
    },
    clabel = L['change_map']
})

northernBarrens.nodes[55004020] = RattsRevenge({
    label = L['humble_monument'],
    note = L['orb_1_note'],
    quest = 84676,
    requires = TORCH,
    rewards = {Buff({id = 153715, stacks = 3})}
})

draenorNagrand.nodes[74203750] = RattsRevenge({
    label = '{npc:82688}',
    location = L['olgra_location'],
    note = L['orb_1_note'],
    quest = 84676,
    requires = TORCH,
    rewards = {Buff({id = 153715, stacks = 3})}
})

draenorNagrand.nodes[49204800] = RattsRevenge({
    label = '{npc:82692}',
    location = L['olgra_location'],
    note = L['orb_1_note'],
    quest = 84676,
    requires = TORCH,
    rewards = {Buff({id = 153715, stacks = 3})}
})

maldraxxus.nodes[27306130] = RattsRevenge({
    label = '{npc:175815}',
    note = L['orb_1_note'],
    quest = 84676,
    requires = TORCH,
    rewards = {Buff({id = 153715, stacks = 3})}
})

valeOfEternalBlossoms.nodes[83183011] = RattsRevenge({
    label = '{npc:153297}',
    note = L['orb_2_note'],
    quest = 84677,
    rewards = {Item({item = 53156, bag = true})}
})

local CODE_MACHINES = {
    [1] = {
        coordinates = 49518030,
        label = L['decryption_machine_label'],
        note = L['code_machine_note_1'],
        quest = 84757
    },
    [2] = {
        coordinates = 49826455,
        label = L['decryption_console_label'],
        note = L['code_machine_note_2'],
        quest = 84768
    },
    [3] = {
        coordinates = 56096311,
        label = L['decryption_console_label'],
        note = L['code_machine_note_3'],
        quest = 84769
    },
    [4] = {
        coordinates = 64954877,
        label = L['rubensteins_console'],
        note = L['code_machine_note_4'],
        quest = 84766
    },
    [5] = {
        coordinates = 70445463,
        label = L['decryption_console_label'],
        note = L['code_machine_note_5'],
        quest = 84772
    },
    [6] = {
        coordinates = 66191582,
        label = L['decryption_console_label'],
        note = L['code_machine_note_6'],
        quest = 84770
    },
    [7] = {
        coordinates = 42837101,
        label = L['decryption_console_label'],
        note = L['code_machine_note_7'],
        quest = 84758
    },
    [8] = {
        coordinates = 67978284,
        label = L['decryption_console_label'],
        note = L['code_machine_note_8'],
        quest = 84771
    }
}

local HATE_QUESTS = {
    84757, 84768, 84769, 84766, 84772, 84770, 84758, 84771, 84786
}

karazhanCatacombs.nodes[51187830] = RattsRevenge({
    icon = 'peg_bl',
    label = L['astral_soup_label'],
    note = L['astral_rewards_note'],
    quest = HATE_QUESTS,
    rlabel = Gray('1/2'),
    rewards = {Item({item = 228965, bag = true})}
})

karazhanCatacombs.nodes[48187996] = RattsRevenge({
    icon = 'peg_bl',
    label = L['astral_chest_label'],
    note = L['astral_rewards_note'],
    quest = HATE_QUESTS,
    requires = ns.requirement.Item(228965),
    rlabel = Gray('2/2'),
    rewards = {Toy({item = 228966})}
})

local PieceOfHate = Class('PieceOfHate', Item, {item = 228967})

function PieceOfHate:GetStatus()
    local count = C_Item.GetItemCount(self.item, true)
    return count >= 9 and Green(count .. '/9') or Red(count .. '/9')
end

for num, machine in ipairs(CODE_MACHINES) do
    karazhanCatacombs.nodes[machine.coordinates] = RattsRevenge({
        icon = 'peg_yw',
        label = machine.label,
        note = machine.note,
        quest = machine.quest,
        requires = ns.requirement.Spell(463749),
        rlabel = Gray(num .. '/9'),
        rewards = {PieceOfHate()}
    })
end

local SlotMachine = Class('SlotMachine', RattsRevenge, {
    icon = 'peg_yw',
    label = L['slot_machine_label'],
    quest = 84786,
    requires = ns.requirement.Spell(463749),
    rlabel = Gray('9/9'),
    rewards = {PieceOfHate()}
})

function SlotMachine.getters:note()
    local note = L['slot_machine_note_a']
    note = note .. L['slot_machine_note_b']
    note = note .. ItemStatus(138384, 1, '{item:138384}', false) .. '\n'
    note = note .. ItemStatus(138382, 1, '{item:138382}', false) .. '\n'
    note = note .. ItemStatus(138385, 1, '{item:138385}', false) .. '\n\n'
    note = note .. L['slot_machine_note_c']
    note = note .. ItemStatus(200265, 1, '{item:200265}', false) .. '\n'
    note = note .. ItemStatus(202046, 1, '{item:202046}', false) .. '\n\n'
    note = note .. L['slot_machine_note_d']
    note = note .. ItemStatus(198400, 1, '{item:198400}:', false) .. '\n\n'
    note = note .. L['slot_machine_note_e']
    return note
end

karazhanCatacombs.nodes[63792841] = SlotMachine()

stormwind.nodes[72805880] = RattsRevenge({
    label = '{npc:2795}',
    note = L['slot_machine_vendor_note'],
    quest = 84786,
    rewards = {
        Item({item = 138384, bag = true}),
        Item({item = 138382, bag = true}),
        Item({item = 138385, bag = true})
    }
})

dornogal.nodes[62555095] = RattsRevenge({
    label = '{npc:219197}',
    note = L['slot_machine_vendor_note'],
    quest = 84786,
    rewards = {
        Item({item = 200265, bag = true}),
        Item({item = 202046, bag = true})
    }
})

ohn.nodes[84402500] = RattsRevenge({
    label = '{npc:186650}',
    note = L['slot_machine_vendor_note'],
    quest = 84786,
    rewards = {
        Item({item = 198400, bag = true})
    }
})

azsuna.nodes[65604880] = RattsRevenge({
    label = '{npc:91079}',
    note = format(L['vashti_note'], C_CurrencyInfo.GetCoinTextureString(5000000)),
    quest = 84780,
    rewards = {Item({item = 228987, bag = true})},
    pois = {
        POI({66002220}),
        Path({
            66002220, 65402340, 65202380, 64402620, 63602780, 63402880,
            63202980, 63403120, 63403320, 64203500, 65203640, 65603680,
            66203940, 66404040, 66604300, 66604500, 66404660, 65804820, 65604880
        })
    }
})

westernPlaguelands.nodes[52048304] = RattsRevenge({
    label = L['uthers_tomb_label'],
    note = L['uthers_tomb_note'],
    quest = 84780
})

local JeremyFeasel = Class('JeremyFeasel', RattsRevenge, {
    label = '{npc:232048}',
    location = L['zarhym_note'],
    parent = 554,
    quest = 84781,
    rewards = {Item({item = 228995, quest = 84781})},
    pois = {Entrance({43074129})}
})

function JeremyFeasel.getters:note()
    local note = '\n\n'

    note = note .. PetStatus(2352, 'x', '{pet:2352}') .. '\n'
    note = note .. PetStatus(2442, 'x', '{pet:2442}') .. '\n'
    note = note .. PetStatus(2888, 'x', '{pet:2888}') .. '\n'
    note = note .. PetStatus(3107, 'x', '{pet:3107}') .. '\n'
    note = note .. PetStatus(2795, 'x', '{pet:2795}') .. '\n'
    note = note .. PetStatus(3553, 'x', '{pet:3553}') .. '\n'
    note = note .. PetStatus(3359, 'x', '{pet:3359}') .. '\n'
    note = note .. PetStatus(3342, 'x', '{pet:3342}') .. '\n'
    note = note .. PetStatus(382,  'x', '{pet:382}' ) .. '\n'
    note = note .. PetStatus(2198, 'x', '{pet:2198}') .. '\n'
    note = note .. PetStatus(1073, 'x', '{pet:1073}') .. '\n'
    note = note .. PetStatus(2411, 'x', '{pet:2411}')

    return format(L['jeremy_feasel_note'], note)
end

timelessIsle.nodes[39673916] = JeremyFeasel()

timelessIsle.nodes[53575687] = RattsRevenge({
    label = '{npc:71876}',
    note = L['zarhym_note'],
    parent = 554,
    quest = 84781
})

local PointlessTreasureSalesman = Class('PointlessTreasureSalesman',
    RattsRevenge, {
        label = '{npc:230310}',
        location = L['pointless_treasure_salesman_location'],
        rewards = {Item({item = 228996, bag = true})}
    })

function PointlessTreasureSalesman.getters:note()
    local note = L['pointless_treasure_salesman_note']
    note = note .. ItemStatus(228967, 9, '{item:228967}')
    note = note .. ItemStatus(228995, 1, '{item:228995}')
    return note
end

capeOfStranglethorn.nodes[35566346] = PointlessTreasureSalesman()

northernStranglethorn.nodes[77084631] = RattsRevenge({
    icon = 'peg_gn',
    label = L['blood_altar_label'],
    note = L['altar_note'] .. '\n\n' ..
        format(L['blood_altar_note'], L['mount'], L['pet'], L['toy']),
    quest = 84809,
    requires = TORCH
})

northernStranglethorn.nodes[77474393] = RattsRevenge({
    icon = 'peg_gn',
    label = L['corrupt_altar_label'],
    note = L['altar_note'] .. '\n\n' ..
        format(L['corrupt_altar_note'], L['mount'], L['pet'], L['toy'],
            L['transmog']),
    quest = 84807,
    requires = TORCH
})

northernStranglethorn.nodes[77054488] = RattsRevenge({
    icon = 'peg_gn',
    label = L['lust_altar_label'],
    note = L['altar_note'] .. '\n\n' ..
        format(L['lust_altar_note'], L['pet'], L['toy'], L['transmog']),
    quest = 84808,
    requires = TORCH
})

northernStranglethorn.nodes[78244399] = RattsRevenge({
    icon = 'peg_gn',
    label = L['sin_altar_label'],
    note = L['altar_note'] .. '\n\n' ..
        format(L['sin_altar_note'], L['pet'], L['toy'], L['transmog']),
    quest = 84806,
    requires = TORCH
})

northernStranglethorn.nodes[78144631] = RattsRevenge({
    icon = 'peg_gn',
    label = L['void_altar_label'],
    note = L['altar_note'] .. '\n\n' ..
        format(L['void_altar_note'], L['pet'], L['toy'], L['transmog']),
    quest = 84810,
    requires = TORCH
})

northernStranglethorn.nodes[78104770] = RattsRevenge({
    label = L['chest_of_acquisitions_label'],
    note = L['chest_of_acquisitions_note'],
    quest = 84811,
    requires = ns.requirement.Spell(463749),
    rewards = {Item({item = 229007, bag = true})}
})

azsuna.nodes[48207380] = RattsRevenge({
    label = '{npc:107379}',
    note = format(L['marin_bladewing_note'],
        C_CurrencyInfo.GetCoinTextureString(5000000),
        ns.color.Green(L['rep_revered'])),
    quest = 84823,
    rewards = {Pet({item = 136898, id = 1716})}
})

local OwlOfTheWatchers = Class('OwlOfTheWatchers', RattsRevenge, {
    icon = 'peg_yw',
    label = L['owl_of_the_watchers_label'],
    note = L['owl_of_the_watchers_note'],
    quest = 84823,
    requires = ns.requirement.Pet(1716)
})

azsuna.nodes[44187241] = OwlOfTheWatchers()
azsuna.nodes[40547315] = OwlOfTheWatchers()
azsuna.nodes[40527519] = OwlOfTheWatchers()
azsuna.nodes[37108216] = OwlOfTheWatchers()
azsuna.nodes[43248530] = OwlOfTheWatchers()
azsuna.nodes[43668751] = OwlOfTheWatchers()
azsuna.nodes[50459167] = OwlOfTheWatchers()
azsuna.nodes[47488474] = OwlOfTheWatchers()
azsuna.nodes[45978406] = OwlOfTheWatchers()

theWardensCourt.nodes[18907747] = RattsRevenge({
    label = '{item:229046}',
    note = L['sentry_statue_note'],
    quest = 84823,
    rewards = {Item({item = 229046, bag = true})},
    pois = {Entrance({21807747})}
})

vaultOfTheWardens.nodes[60694836] = RattsRevenge({
    label = '{npc:109300}',
    note = L['sentry_note'],
    quest = 84823,
    rewards = {Item({item = 229054, bag = true})}
})

karazhanCatacombs.nodes[59954259] = RattsRevenge({
    icon = 'peg_bk',
    label = L['enigma_machine_label'],
    note = L['enigma_machine_note'],
    quest = {
        84829,
        84830,
        84837
    }
})

local Statue = Class('Statue', RattsRevenge, {
    icon = 'peg_bl',
    note = L['lock_statue_note'],
    quest = 84837,
    questDeps = {
        84829,
        84830

    }
})

karazhanCatacombs.nodes[43486500] = Statue({label = '{npc:230655}'})
karazhanCatacombs.nodes[49527588] = Statue({label = '{npc:230652}'})
karazhanCatacombs.nodes[61154797] = Statue({label = '{npc:230654}'})
karazhanCatacombs.nodes[70307904] = Statue({label = '{npc:230657}'})
karazhanCatacombs.nodes[70603445] = Statue({label = '{npc:230653}'})

local PLATFORMS = {
    [1] = {coordinates = 71532016, label = L['platform_1_label']},
    [2] = {coordinates = 68473435, label = L['platform_2_label']},
    [3] = {coordinates = 73554291, label = L['platform_3_label']},
    [4] = {coordinates = 68785101, label = L['platform_4_label']},
    [5] = {coordinates = 73566535, label = L['platform_5_label']},
    [6] = {coordinates = 60247171, label = L['platform_6_label']},
    [7] = {coordinates = 47937902, label = L['platform_7_label']}
}

for _, platform in ipairs(PLATFORMS) do
    karazhanCatacombs.nodes[platform.coordinates] = RattsRevenge({
        icon = 'peg_rd',
        label = platform.label,
        note = L['lock_platform_note'],
        quest = 84837,
        questDeps = {
            84829,
            84830
        }
    })
end

local RATS_TO_STATUES = {
    {
        {label = L['rats_label'], icon = 'peg_rd'},
        {label = format(L['lock_label'], 1), icon = 'peg_bl'},
        {label = format(L['lock_label'], 2), icon = 'peg_bl'},
        {label = format(L['lock_label'], 3), icon = 'peg_bl'}
    }, {
        {label = '1', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_1_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_2_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_3_label']), icon = 'peg_bk'}
    }, {
        {label = '2', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_2_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_4_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_6_label']), icon = 'peg_bk'}
    }, {
        {label = '3', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_3_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_6_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_2_label']), icon = 'peg_bk'}
    }, {
        {label = '4', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_4_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_1_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_5_label']), icon = 'peg_bk'}
    }, {
        {label = '5', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_5_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_3_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 3, L['platform_1_label']), icon = 'peg_bk'}
    }, {
        {label = '6', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_6_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_5_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 3, L['platform_4_label']), icon = 'peg_bk'}
    }, {
        {label = '7', icon = 'peg_yw'},
        {label = format(L['code_label'], 1, L['platform_7_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_7_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_1_label']), icon = 'peg_bk'}
    }, {
        {label = '8', icon = 'peg_yw'},
        {label = format(L['code_label'], 2, L['platform_1_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 3, L['platform_2_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_4_label']), icon = 'peg_bk'}
    }, {
        {label = '9', icon = 'peg_yw'},
        {label = format(L['code_label'], 2, L['platform_2_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 3, L['platform_4_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 1, L['platform_7_label']), icon = 'peg_bk'}
    }, {
        {label = '10', icon = 'peg_yw'},
        {label = format(L['code_label'], 2, L['platform_3_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 3, L['platform_6_label']), icon = 'peg_bk'},
        {label = format(L['code_label'], 2, L['platform_3_label']), icon = 'peg_bk'}
    }
}

for x = 1, 4 do
    for y = 1, 11 do
        local nodeInfo = RATS_TO_STATUES[y][x]
        local newX = tostring(2600 + ((x - 1) * 300))
        local newY = tostring(1500 + ((y - 1) * 400))
        local coordinates = tonumber(newX .. newY)
        karazhanCatacombs.nodes[coordinates] = RattsRevenge({
            icon = nodeInfo.icon,
            label = nodeInfo.label,
            minimap = false,
            quest = 84837,
            questDeps = {
                84829,
                84830
            }
        })
    end
end

azjKahet.nodes[56151797] = RattsRevenge({
    label = L['decryption_console_label'],
    note = L['ak_decryption_console_note'],
    quest = 84854,
    questDeps = 84837,
    requires = {
        ns.requirement.Spell(463749),
        ns.requirement.Item(228996)
    },
    rewards = {
        Achievement({id = 40967, oneline = true}),
        Mount({item = 229348, id = 1943})
    },
    pois = {Entrance({55121888})}
})

wakingShores.nodes[66207020] = RattsRevenge({
    label = '{npc:182086}',
    note = L['oddsight_hek_note'],
    quest = 93688,
    requires = ns.requirement.Item(200638),
    rewards = {Item({item = 260522})},
    pois = {
        POI({
            19403630,
            label = '{npc:197531}',
            icon = 970822,
            scale = 2.5
        })
    }
})

valdrakken.nodes[40007820] = RattsRevenge({
    label = '{npc:197973}',
    note = L['oddsight_papa_note'],
    quest = 93688,
    requires = ns.requirement.Item(260522),
    rewards = {Item({item = 260532})}
})

forbiddenReach.nodes[29804750] = RattsRevenge({
    label = '{npc:184166}',
    note = L['multiple_spawns'] .. '\n\n' .. L['oddsight_tono_note'],
    quest = 93688,
    requires = ns.requirement.Item(260532),
    rewards = {Item({item = 260533})},
    pois = {
        POI({
            35304070, 37402320, 41303800, 54404640, 54605540, 62706140,
            63905070, 73903760
        })
    }
})

hallowfall.nodes[33205460] = RattsRevenge({
    label = '{npc:255888}',
    note = L['radiant_singer_note'],
    quest = 93764,
    achievement = 61516,
    requires = ns.requirement.Item(260533),
    rewards = {Achievement({id = 61516, oneline = true})}
})

suramar.nodes[82506740] = RattsRevenge({
    label = L['felcyclist_lily_label'],
    note = L['felcyclist_lily_note'],
    quest = 93765,
    requires = TORCH,
    pois = {Path(suramarRoute)}
})

azsuna.nodes[57804280] = RattsRevenge({
    label = '{npc:88097}',
    note = L['felcyclist_golk_note'],
    quest = 93765,
    rewards = {
        Item({item = 262559}),
        Item({item = 262432})
    },
    pois = {Path(azsunaRoute)}
})

karazhanCatacombs.nodes[68502090] = RattsRevenge({
    label = L['felcyclist_footlocker_label'],
    note = L['felcyclist_footlocker_note'],
    requires = {
        ns.requirement.Spell(1266536),
        ns.requirement.Spell(463749),
        ns.requirement.Item(262559)
    },
    rewards = {Item({item = 262561})},
    IsCompleted = function(self)
        if ns.PlayerHasItem(262561) then return true end
        return Node.IsCompleted(self)
    end
})

local function getOrbCoordinates()
    return Circle({origin = 85002465, radius = 5, segments = 12})
end

local function getPoiCoordinates()
    return Circle({origin = 68552465, radius = 2.25, segments = 12})
end

local OrbNode = Class('OrbNode', RattsRevenge)

function OrbNode:IsOrbCompleted()
    if self.achievement then
        local completed = select(4, GetAchievementInfo(self.achievement))
        return completed and true or false
    end
    if not self.quest then return false end
    for i, quest in ipairs(self.quest) do
        if not C_QuestLog.IsQuestFlaggedCompleted(quest) then
            return false
        end
    end
    return true
end

function OrbNode.getters:rlabel()
    if not self:IsOrbCompleted() then return Red(L['incomplete']) end
    return Green(L['completed'])
end

function OrbNode.getters:icon()
    if not self:IsOrbCompleted() then return 'peg_rd' end
    return 'peg_gn'
end

function OrbNode:IsCompleted() return false end

local ORBS = {
    [6] = {
        label = L['orb_1_label'],
        note = L['orb_1_note'] .. '\n\n' .. L['orb_1_locations'],
        quest = 84676
    },
    [5] = {
        label = L['orb_2_label'],
        note = L['orb_2_note'],
        quest = 84677,
        rewards = {Item({item = 53156, bag = true})}
    },
    [4] = {
        label = L['orb_3_label'],
        note = L['astral_rewards_note'],
        quest = HATE_QUESTS,
        rewards = {Toy({item = 228966})}
    },
    [3] = {
        label = L['orb_4_label'],
        note = L['uthers_tomb_note'],
        quest = 84780
    },
    [2] = {
        label = L['orb_5_label'],
        note = format(L['jeremy_feasel_note'], ''),
        quest = 84781,
        rewards = {Item({item = 228996, bag = true})}
    },
    [1] = {
        label = L['orb_6_label'],
        note = L['chest_of_acquisitions_note'],
        quest = 84811,
        rewards = {Item({item = 229007, quest = 84811})}
    },
    [12] = {
        label = L['orb_7_label'],
        note = L['orb_7_summary'],
        quest = 84823,
        rewards = {Item({item = 229054, quest = 84823})}
    },
    [11] = {
        label = L['orb_8_label'],
        note = L['enigma_machine_note'],
        quest = 84837
    },
    [10] = {
        label = L['orb_9_label'],
        note = L['ak_decryption_console_note'],
        quest = 84854,
        rewards = {
            Achievement({id = 40967, oneline = true}),
            Mount({item = 229348, id = 1943})
        }
    },
    [9] = {
        label = L['orb_10_label'],
        note = L['orb_10_note'],
        quest = 93688,
        rewards = {Item({item = 260533})}
    },
    [8] = {
        label = L['orb_11_label'],
        note = L['orb_11_note'],
        quest = 93764,
        achievement = 61516,
        rewards = {Achievement({id = 61516, oneline = true})}
    },
    [7] = {
        label = L['orb_12_label'],
        note = L['orb_12_note'],
        quest = 93765,
        rewards = {
            Item({item = 262559}),
            Item({item = 262432})
        }
    }
}

for i = 1, 12 do
    local orb = ORBS[i]
    if orb then
        local coordinates = select(i, getOrbCoordinates())
        local poi = select(i, getPoiCoordinates())
        karazhanCatacombs.nodes[coordinates] = OrbNode({
            label = orb.label,
            minimap = false,
            note = orb.note,
            quest = orb.quest,
            achievement = orb.achievement,
            rewards = orb.rewards or nil,
            pois = {POI({poi}), Path({coordinates, poi})}
        })
    end
end
