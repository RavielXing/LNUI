local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local Dragonglyph = ns.node.Dragonglyph
local ElusiveCreature = ns.node.ElusiveCreature
local Node = ns.node.Node
local NPC = ns.node.NPC
local PT = ns.node.ProfessionTreasures
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Boss = ns.node.Boss
local Treasure = ns.node.Treasure
local Vendor = ns.node.Vendor

local WarSupply = ns.node.WarSupply

local Achievement = ns.reward.Achievement
local Currency = ns.reward.Currency
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Recipe = ns.reward.Recipe
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI
local Circle = ns.poi.Circle

local ItemStatus = ns.tooltip.ItemStatus
local QuestStatus = ns.tooltip.QuestStatus

local DC = ns.DRAGON_CUSTOMIZATIONS


local map = Map({id = 2200, settings = true})
local bor = Map({id = 2254, settings = false}) 


local DRUID_GLYPH = Class('DRUID_GLYPH', Item, {class = 'DRUID'})

function DRUID_GLYPH:Count(count)
    return DRUID_GLYPH({item = self.item, quest = self.quest, count = count})
end

function DRUID_GLYPH:Note(note)
    return DRUID_GLYPH({item = self.item, quest = self.quest, note = note})
end

ns.DRUID_GLYPHS = {
    Moonkin = {FireMoonkin = DRUID_GLYPH({item = 211280, quest = 78525})},
    Feral = {
        EvergreenDreamsaber = DRUID_GLYPH({item = 210669, quest = 78507}),
        KeenEyedDreamsaber = DRUID_GLYPH({item = 210650, quest = 78503}),
        MoonBlessedDreamsaber = DRUID_GLYPH({item = 210728, quest = 78521})
    },
    Guardian = {
        AshenBristlebruin = DRUID_GLYPH({item = 210727, quest = 78518}),
        DarkUmbraclaw = DRUID_GLYPH({item = 210647, quest = 78481}),
        HibernatingRunebear = DRUID_GLYPH({item = 210751, quest = 78528}),
        LoamyUmbraclaw = DRUID_GLYPH({item = 210738, quest = 78519}),
        SnowyUmbraclaw = DRUID_GLYPH({item = 210739, quest = 78520}),
        VerdantBristlebruin = DRUID_GLYPH({item = 210729, quest = 78517})
    },
    Travel = {
        AuricDreamstag = DRUID_GLYPH({item = 210735, quest = 78523}),
        AuroralDreamtalon = DRUID_GLYPH({item = 211081, quest = 78514}),
        BorealDreamtalon = DRUID_GLYPH({item = 211080, quest = 78512}),
        DreamtalonMatriarch = DRUID_GLYPH({item = 210683, quest = 78513}),
        LushDreamstag = DRUID_GLYPH({item = 210731, quest = 78522}),
        SableDreamtalon = DRUID_GLYPH({item = 210674, quest = 78511}),
        SmolderingDreamstag = DRUID_GLYPH({item = 210736, quest = 78524}),
        ThrivingDreamtalon = DRUID_GLYPH({item = 210684, quest = 78515})
    },
    Flight = {
        AzureSomnowl = DRUID_GLYPH({item = 210645, quest = 78479}),
        BlazingSomnowl = DRUID_GLYPH({item = 210754, quest = 78527}),
        SlumberingSomnowl = DRUID_GLYPH({item = 210535, quest = 78448})
    },
    Aquatic = {
        PrismaticWhiskerfish = DRUID_GLYPH({item = 210753, quest = 78516})
    }
}

local DG = ns.DRUID_GLYPHS

local DruidSpacer = Class('DruidSpacer', Spacer, {
    IsEnabled = function() return ns.class == 'DRUID' end
})


map.nodes[51253128] = Rare({
    id = 210050,
    quest = 77942,
    rewards = {
        Achievement({id = 19316, criteria = 62945}), 
        Transmog({item = 208326, slot = L['leather']}), 
        Transmog({item = 208347, slot = L['plate']}), 
        Transmog({item = 208376, slot = L['bow']}) 
    }
}) 

map.nodes[64178399] = RareElite({
    id = 209898,
    quest = 77867,
    vignette = {5806, 5814},
    note = L['reefbreaker_moruud_note'],
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19316, criteria = 62931}), 
        Transmog({item = 208327, slot = L['leather']}), 
        Transmog({item = 208334, slot = L['plate']}), 
        Transmog({item = 209882, slot = L['2h_sword']}) 
    }
}) 

map.nodes[66036318] = Rare({
    id = 209909,
    quest = 77862,
    rewards = {
        Achievement({id = 19316, criteria = 62937}), 
        Transmog({item = 208333, slot = L['leather']}), 
        Transmog({item = 208341, slot = L['mail']}), 
        Transmog({item = 208364, slot = L['1h_sword']}) 
    }
}) 

map.nodes[34716316] = RareElite({
    id = 209929,
    quest = 77878,
    vignette = 5816,
    note = L['envoy_of_winter_note'],
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19316, criteria = 62933}), 
        Transmog({item = 208340, slot = L['cloth']}), 
        Transmog({item = 208337, slot = L['leather']}), 
        Transmog({item = 208332, slot = L['mail']}), 
        Transmog({item = 208365, slot = L['polearm']}) 
    }
}) 

map.nodes[29862077] = RareElite({
    id = 209893,
    quest = 78015,
    vignette = 5835,
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19316, criteria = 62930}), 
        Transmog({item = 208331, slot = L['cloth']}), 
        Transmog({item = 208371, slot = L['mail']}), 
        Transmog({item = 208328, slot = L['plate']}), 
        Transmog({item = 209881, slot = L['dagger']}) 
    }
}) 

bor.nodes[54153685] = Rare({
    id = 209913,
    quest = 77846,
    location = L['in_cave'],
    note = L['fruitface_note'],
    parent = {
        id = map.id,
        pois = {POI({63457161})} 
    },
    rewards = {
        Achievement({id = 19316, criteria = 62938}), 
        Transmog({item = 208372, slot = L['leather']}), 
        Transmog({item = 208344, slot = L['mail']}), 
        Transmog({item = 208388, slot = L['wand']}) 
    },
    pois = {
        POI({66641549}), 
        POI({60236869, color = 'Pink'}), 
        POI({37824463, color = 'Yellow'}), 
        POI({54394037, color = 'Red'}) 
    }
}) 

map.nodes[54034142] = RareElite({
    id = 209936,
    quest = 77982,
    vignette = {5817, 5969},
    note = L['greedy_gessie_note'],
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19316, criteria = 62932}) 
    }
}) 

map.nodes[47062974] = Rare({
    id = 210075,
    quest = 77944,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 62950}), 
        Transmog({item = 208357, slot = L['cloak']}) 
    }
}) 

map.nodes[58775119] = Rare({
    id = 209620,
    quest = 77864,
    rewards = {
        Achievement({id = 19316, criteria = 62936}), 
        Transmog({item = 208338, slot = L['leather']}), 
        Transmog({item = 208325, slot = L['mail']}), 
        Transmog({item = 208383, slot = L['1h_mace']}) 
    }
}) 

map.nodes[37433171] = Rare({
    id = 209919,
    quest = 77989,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 62940}), 
        Transmog({item = 208345, slot = L['leather']}), 
        Transmog({item = 208348, slot = L['mail']}), 
        Transmog({item = 208385, slot = L['2h_sword']}) 
    },
    pois = {POI({38113211})} 
}) 

map.nodes[40685084] = Rare({
    id = 210046,
    quest = 78211,
    rewards = {
        Achievement({id = 19316, criteria = 62943}), 
        Transmog({item = 208336, slot = L['mail']}), 
        Transmog({item = 208342, slot = L['plate']}), 
        Transmog({item = 208363, slot = L['warglaive']}), 
        DG.Feral.KeenEyedDreamsaber 
    },
    pois = {
        Path({
            40685084, 40735079, 40795045, 40644967, 40424961, 39724906,
            39424984, 39325061, 39505117, 39865164, 40215183, 40615183,
            40825162, 40655100, 40685084
        })
    }
}) 

map.nodes[41107328] = Rare({
    id = 210051,
    quest = 78213,
    location = L['in_small_cave'],
    rewards = {
        Transmog({item = 208343, slot = L['cloth']}), 
        Transmog({item = 208339, slot = L['plate']}), 
        Transmog({item = 208379, slot = L['1h_axe']}), 
        DG.Travel.DreamtalonMatriarch 
    }
}) 

map.nodes[45781879] = Rare({
    id = 208658,
    quest = 77941,
    rewards = {
        Achievement({id = 19316, criteria = 62947}), 
        Toy({item = 205463}) 
    }
}) 

map.nodes[63793624] = Rare({
    id = 210064,
    quest = 77943,
    rewards = {
        Achievement({id = 19316, criteria = 62948}), 
        Transmog({item = 208323, slot = L['cloth']}), 
        Transmog({item = 208349, slot = L['leather']}), 
        Transmog({item = 208358, slot = L['shield']}) 
    }
}) 

map.nodes[40467258] = Rare({
    id = 210045,
    quest = 78210,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 62942}), 
        Transmog({item = 208329, slot = L['cloth']}), 
        Transmog({item = 208380, slot = L['1h_axe']}), 
        DG.Guardian.VerdantBristlebruin 
    },
    pois = {POI({38817158})} 
}) 

map.nodes[54953674] = Rare({
    id = 210070,
    quest = 77940,
    note = L['in_small_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 62949}), 
        Transmog({item = 208375, slot = L['1h_mace']}), 
        DG.Guardian.DarkUmbraclaw 
    }
}) 

map.nodes[61747187] = RareElite({
    id = 209113,
    quest = 77570,
    note = L['nuoberon_note'],
    vignette = 5786,
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19316, criteria = 62929}), 
        Transmog({item = 209880, slot = L['bow']}) 
    }
}) 

map.nodes[44473929] = Rare({
    id = 210161,
    quest = 77890,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 62951}), 
        Transmog({item = 208322, slot = L['plate']}), 
        Transmog({item = 208359, slot = L['offhand']}), 
        DG.Travel.SableDreamtalon 
    },
    pois = {
        POI({44923692, 44293595}) 
    }
}) 

map.nodes[43484697] = Rare({
    id = 210047,
    quest = 78212,
    rewards = {
        Achievement({id = 19316, criteria = 62944}), 
        Transmog({item = 208381, slot = L['1h_mace']}) 
    },
    pois = {
        Path({
            43784798, 43544739, 43134649, 40734753, 40304814, 40344908,
            40874937, 42474934, 43504896, 43784798
        })
    }
}) 

map.nodes[61755220] = Rare({
    id = 209365,
    quest = 77863,
    note = L['splinterlimb_note'],
    rewards = {
        Achievement({id = 19316, criteria = 62935}), 
        Transmog({item = 208346, slot = L['cloth']}), 
        Transmog({item = 208361, slot = L['staff']}) 
    }
}) 

local SurgingLasher = Class('SurgingLasher', Rare, {
    id = 210111,
    quest = 78263,
    note = L['surging_lasher_note'],
    fgroup = 'SurgingLasher',
    rewards = {
        Achievement({id = 19316, criteria = 62941}), 
        Transmog({item = 208335, slot = L['cloth']}), 
        Transmog({item = 208330, slot = L['mail']}), 
        Transmog({item = 208367, slot = L['dagger']}) 
    }
}) 

map.nodes[42413092] = SurgingLasher()
map.nodes[57015167] = SurgingLasher({vignette = 5859})
map.nodes[58967188] = SurgingLasher()
map.nodes[59896202] = SurgingLasher()

local Talthonei = Class('Talthonei', Rare, {
    id = 209902,
    quest = 77994,
    note = L['talthonei_ashwisper_note'],
    fgroup = 'talthonei',
    rewards = {
        Achievement({id = 19316, criteria = 62934}), 
        Transmog({item = 208369, slot = L['plate']}), 
        Transmog({item = 208374, slot = L['staff']}), 
        DG.Travel.SmolderingDreamstag 
    }
}) 

map.nodes[34775492] = Talthonei({sublabel = L['talthonei_ashwisper_wq_note']})
map.nodes[35132264] = Talthonei()
map.nodes[36922240] = Talthonei()
map.nodes[59134750] = Talthonei()
map.nodes[59204360] = Talthonei() 
map.nodes[61426741] = Talthonei()
map.nodes[61604500] = Talthonei() 
map.nodes[61804140] = Talthonei() 
map.nodes[62805220] = Talthonei() 
map.nodes[62805520] = Talthonei() 
map.nodes[63877009] = Talthonei()
map.nodes[64446660] = Talthonei()

map.nodes[26022656] = Rare({
    id = 209911,
    quest = 77990,
    rewards = {
        Achievement({id = 19316, criteria = 62939}), 
        Transmog({item = 208370, slot = L['cloth']}), 
        Transmog({item = 208324, slot = L['plate']}), 
        Transmog({item = 208389, slot = L['polearm']}) 
    }
}) 

map.nodes[38436213] = Rare({
    id = 210508,
    quest = 78214,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 19316, criteria = 64492}) 
    },
    pois = {POI({38176157})} 
}) 

map.nodes[22743226] = Rare({
    id = 210559,
    quest = 78039,
    location = L['in_small_cave'],
    rewards = {
        Transmog({item = 208356, slot = L['cloak']}) 
    }
}) 



local AUROSTOR_REWARDS = {
    Transmog({item = 208440, slot = L['cloth']}), 
    Transmog({item = 208441, slot = L['cloth']}), 
    Transmog({item = 208438, slot = L['leather']}), 
    Transmog({item = 208439, slot = L['leather']}), 
    Transmog({item = 208429, slot = L['mail']}), 
    Transmog({item = 208437, slot = L['mail']}), 
    Transmog({item = 208435, slot = L['plate']}), 
    Transmog({item = 208436, slot = L['plate']}), 
    Transmog({item = 210433}), 
    DG.Guardian.HibernatingRunebear, 
    DC.FlourishingWhimsydrake.SunriseScales
}

map.nodes[39465371] = Boss({
    id = 209574,
    quest = 76367,
    rewards = AUROSTOR_REWARDS
}) 

ns.hooks.worldquest.Add(ns.groups.RARE, {
    [76367] = {rewards = AUROSTOR_REWARDS, npcID = 209574}
}) 


map.nodes[72002700] = Node({
    icon = 5390645,
    label = L['zone_drops_label'],
    scale = 1.5,
    note = L['zone_drops_note'],
    rewards = {
        Item({item = 208066}), 
        Item({item = 208067}), 
        Item({item = 208047}), 
        Spacer(),
        Recipe({item = 191578, profession = ns.professions.ALCHEMY.skillID}), 
        Recipe({item = 210171, profession = ns.professions.ENCHANTING.skillID}), 
        Recipe({item = 210172, profession = ns.professions.ENCHANTING.skillID}), 
        Recipe({item = 210173, profession = ns.professions.ENCHANTING.skillID}), 
        Recipe({item = 210491, profession = ns.professions.INSCRIPTION.skillID}), 
        Recipe({item = 210492, profession = ns.professions.INSCRIPTION.skillID}), 
        Recipe({item = 210493, profession = ns.professions.INSCRIPTION.skillID}), 
        DC.GrottoNetherwingDrake.BarbedTail,
        DC.GrottoNetherwingDrake.ShortHorns,
        DC.GrottoNetherwingDrake.TripleSpikedCrest, Spacer(),
        Currency({id = 2003}) 
    }
})


map.nodes[39146553] = Treasure({
    quest = 77950,
    location = L['in_a_tree'],
    rlabel = ns.status.LightBlue('+200 ' .. L['rep']),
    rewards = {
        Achievement({id = 19317, criteria = 62954}), 
        Item({item = 208047, note = '50%'}) 
    }
}) 

map.nodes[47493485] = Treasure({
    label = L['hidden_moonkin_stash_label'],
    quest = 77858,
    location = L['in_a_tree'],
    rlabel = ns.status.LightBlue('+200 ' .. L['rep']),
    rewards = {
        Achievement({id = 19317, criteria = 62953}), 
        Toy({item = 210725}) 
    }
}) 

map.nodes[61625960] = Treasure({
    quest = 78005,
    note = L['magical_bloom_note'],
    rlabel = ns.status.LightBlue('+200 ' .. L['rep']),
    rewards = {
        Achievement({id = 19317, criteria = 62960}), 
        Item({item = 208047}) 
    },
    pois = {POI({64346131})} 
}) 

map.nodes[55275726] = Treasure({
    quest = 78006,
    location = L['in_a_tree'],
    rlabel = ns.status.LightBlue('+200 ' .. L['rep']),
    rewards = {
        Achievement({id = 19317, criteria = 62961}), 
        Item({item = 208067}) 
    }
}) 

map.nodes[37263069] = Treasure({
    quest = 78120,
    location = L['pineshrew_cache_note'],
    rewards = {
        Achievement({id = 19317, criteria = 62956}), 
        Toy({item = 210411}) 
    }
}) 

bor.nodes[63863509] = Treasure({
    quest = 78359,
    location = L['in_cave'],
    note = L['reliquary_of_ashamane_note'],
    parent = {
        id = map.id,
        pois = {POI({63457161})} 
    },
    rewards = {
        Achievement({id = 19317, criteria = 62958}), 
        Transmog({item = 210631, slot = L['staff']}) 
    },
    pois = {
        POI({66641549}), 
        POI({38686649, color = 'Green'}) 
    }
}) 

map.nodes[64231928] = Treasure({
    quest = 78360,
    note = L['reliquary_of_aviana_note'],
    rewards = {
        Achievement({id = 19317, criteria = 62957}), 
        Transmog({item = 210659, slot = L['staff']}) 
    },
    pois = {POI({64532091, color = 'Green'})} 
}) 

map.nodes[32938325] = Treasure({
    quest = 78361,
    location = L['in_small_cave'],
    note = L['reliquary_of_goldrinn_note'],
    rewards = {
        Achievement({id = 19317, criteria = 62959}), 
        Transmog({item = 210660, slot = L['fist']}) 
    },
    pois = {
        POI({33108240}), 
        POI({30828069, color = 'Green'}) 
    }
}) 

map.nodes[47055309] = Treasure({
    quest = 78107,
    note = L['reliquary_of_ursol_note'],
    rewards = {
        Achievement({id = 19317, criteria = 62955}), 
        Transmog({item = 210434}) 
    },
    pois = {POI({48015246, color = 'Green'})} 
}) 

map.nodes[34105633] = Treasure({
    label = '{npc:210060}',
    note = L['triflesnatchs_roving_trove_note'],
    quest = {77855, 77857, 77860, 77872},
    rewards = {
        Achievement({id = 19317, criteria = 62952}), 
        Item({item = 208067}) 
    },
    pois = {
        POI({39715215, 42225630, 41756256}), 
        Path({39715215, 42225630, 41756256, 34105633}) 
    }
}) 


local Book = Class('Book', ns.node.Item, {icon = 133741})

map.nodes[49816171] = Book({
    id = 210049,
    quest = 78831,
    location = L['inside_building']
}) 

map.nodes[54462464] = Book({id = 208649, quest = 78833}) 

map.nodes[59641910] = Book({id = 210346, quest = 78834}) 

map.nodes[53712395] = Book({
    id = 208619,
    quest = 78835,
    location = L['inside_building']
}) 

map.nodes[60834489] = Book({id = 210737, quest = 78911}) 


local UnwakingEcho = Class('UnwakingEcho', Treasure, {
    icon = 'chest_gn',
    label = L['unwaking_echo_label'],
    note = L['unwaking_echo_note'],
    requires = ns.requirement.Spell(421216), 
    rlabel = ns.status.LightBlue('+200 ' .. L['rep'])
}) 

map.nodes[46408615] = UnwakingEcho({
    quest = 78552,
    rewards = {Transmog({item = 210682, slot = L['dagger']})} 
})

map.nodes[55672258] = UnwakingEcho({
    quest = 78547,
    rewards = {Transmog({item = 210675, slot = L['staff']})} 
})

map.nodes[55324538] = UnwakingEcho({
    quest = 78551,
    location = L['in_small_cave'],
    rewards = {Transmog({item = 210678, slot = L['polearm']})}, 
    pois = {POI({54774452})} 
})

map.nodes[69575284] = UnwakingEcho({
    quest = 78550,
    location = L['inside_building'],
    rewards = {Transmog({item = 210686, slot = L['shield']})} 
})


map.nodes[54043264] = PT.Alchemy({id = 210184, quest = 78264, level = 25}) 

bor.nodes[50934991] = PT.Alchemy({
    id = 210185,
    quest = 78269,
    level = 25,
    parent = {
        id = map.id,
        note = L['in_cave'],
        pois = {POI({63457161})} 
    }
}) 

map.nodes[36264653] = PT.Alchemy({id = 210190, quest = 78275, level = 25}) 

map.nodes[46152058] = PT.Enchanting({id = 210231, quest = 78309, level = 25}) 

map.nodes[38373020] = PT.Enchanting({id = 210228, quest = 78308, level = 25}) 

map.nodes[66367419] = PT.Enchanting({
    id = 210234,
    quest = 78310,
    level = 25,
    note = L['essence_of_dreams_note']
}) 

map.nodes[55642751] = PT.Inscription({id = 210458, quest = 78411, level = 25}) 

map.nodes[63507151] = PT.Inscription({
    id = 210459,
    quest = 78412,
    level = 25,
    note = L['grove_keepers_pillar_note']
}) 

map.nodes[36044664] = PT.Inscription({id = 210460, quest = 78413, level = 25}) 

map.nodes[37262292] = PT.Blacksmithing({id = 210466, quest = 78419, level = 25}) 

map.nodes[49836299] = PT.Blacksmithing({
    id = 210464,
    quest = 78417,
    level = 25,
    note = L['amirdrassil_defenders_shield_note']
}) 

map.nodes[36344680] = PT.Blacksmithing({id = 210465, quest = 78418, level = 25}) 

map.nodes[39575227] = PT.Engineering({
    id = 210193,
    quest = 78278,
    level = 25,
    note = L['experimental_dreamcatcher_note']
}) 

bor.nodes[49486918] = PT.Engineering({
    id = 210194,
    quest = 78279,
    level = 25,
    location = L['in_cave'],
    parent = map.id
}) 

map.nodes[62683626] = PT.Engineering({id = 210197, quest = 78281, level = 25}) 

map.nodes[53272791] = PT.Tailoring({
    id = 210461,
    quest = 78414,
    level = 25,
    note = L['exceedingly_soft_wildercloth_note']
}) 

map.nodes[49826149] = PT.Tailoring({
    id = 210462,
    quest = 78415,
    level = 25,
    note = L['plush_pillow_note']
}) 

map.nodes[40708615] = PT.Tailoring({
    id = 210463,
    quest = 78416,
    level = 25,
    note = L['snuggle_buddy_note']
}) 

map.nodes[33204656] = PT.Jewelcrafting({
    id = 210200,
    quest = 78282,
    level = 25,
    note = L['petrified_hope_note']
}) 

map.nodes[43513336] = PT.Jewelcrafting({
    id = 210201,
    quest = 78283,
    level = 25,
    note = L['handful_of_pebbles_note']
}) 

map.nodes[58945389] = PT.Jewelcrafting({id = 210202, quest = 78285, level = 25}) 

map.nodes[41766650] =
    PT.Leatherworking({id = 210208, quest = 78298, level = 25}) 

map.nodes[37467101] = PT.Leatherworking({
    id = 210211,
    quest = 78299,
    level = 25,
    note = L['molted_faerie_dragon_scales_note']
}) 

map.nodes[33992968] = PT.Leatherworking({
    id = 210215,
    quest = 78305,
    level = 25,
    note = L['dreamtalon_claw_note']
}) 


map.nodes[60363011] = Dragonglyph({rewards = {Achievement({id = 19296})}}) 
map.nodes[21212676] = Dragonglyph({rewards = {Achievement({id = 19297})}}) 
map.nodes[33794564] = Dragonglyph({rewards = {Achievement({id = 19298})}}) 
map.nodes[29832121] = Dragonglyph({rewards = {Achievement({id = 19299})}}) 
map.nodes[45514581] = Dragonglyph({rewards = {Achievement({id = 19300})}}) 
map.nodes[49996433] = Dragonglyph({rewards = {Achievement({id = 19301})}}) 
map.nodes[31888059] = Dragonglyph({rewards = {Achievement({id = 19302})}}) 
map.nodes[61677548] = Dragonglyph({rewards = {Achievement({id = 19303})}}) 


local MoonkinHatchling = Class('Hatchling', Collectible, {
    icon = 467894,
    group = ns.groups.MOONKIN_HATCHLING,
    note = L['moonkin_hatchling_note'],
    getters = {
        rewards = function(self)
            return {
                Achievement({id = 19293, criteria = self.criteriaID}), 
                Pet({item = 210522, id = 4288}) 
            }
        end
    }
})

function MoonkinHatchling:IsCollected()
    local _, _, completed = GetAchievementCriteriaInfoByID(19293,
        self.criteriaID)
    if not completed then return false end
    return true
end

map.nodes[37136593] = MoonkinHatchling({criteriaID = 62785}) 

map.nodes[39096598] = MoonkinHatchling({criteriaID = 62776}) 

map.nodes[36457124] = MoonkinHatchling({
    criteriaID = 62788,
    pois = {POI({36147092})} 
}) 

map.nodes[36386277] = MoonkinHatchling({
    criteriaID = 62790,
    location = L['in_small_cave']
}) 

map.nodes[38436958] = MoonkinHatchling({criteriaID = 62775}) 

map.nodes[39347178] = MoonkinHatchling({
    criteriaID = 62779,
    location = L['in_cave'],
    pois = {POI({38817158})} 
}) 

map.nodes[38696352] = MoonkinHatchling({criteriaID = 62789}) 

map.nodes[35756700] = MoonkinHatchling({
    criteriaID = 62773,
    location = L['in_small_cave']
}) 

map.nodes[37767327] = MoonkinHatchling({criteriaID = 62784}) 

map.nodes[35686969] = MoonkinHatchling({
    criteriaID = 62783,
    location = L['in_small_cave']
}) 

map.nodes[35656941] = MoonkinHatchling({
    criteriaID = 62787,
    location = L['in_small_cave']
}) 

map.nodes[37427231] = MoonkinHatchling({criteriaID = 62782}) 

map.nodes[37846926] = MoonkinHatchling({
    criteriaID = 62777,
    location = L['in_small_cave'],
    pois = {POI({37526855})} 
}) 

map.nodes[40317156] = MoonkinHatchling({
    criteriaID = 62778,
    location = L['in_cave'],
    pois = {POI({38817158})} 
}) 

map.nodes[36357161] = MoonkinHatchling({
    criteriaID = 62780,
    pois = {POI({36147092})} 
}) 

map.nodes[38446932] = MoonkinHatchling({
    criteriaID = 62786,
    location = L['in_cave'],
    pois = {POI({37536964})} 
}) 

map.nodes[38757048] = MoonkinHatchling({
    criteriaID = 62791,
    location = L['in_cave'],
    pois = {POI({37536964})} 
}) 

map.nodes[37777028] = MoonkinHatchling({
    criteriaID = 62781,
    location = L['in_cave'],
    pois = {POI({37536964})} 
}) 


local AgelessBlossom = Class('AgelessBlossom', Collectible, {
    requires = ns.requirement.Quest(78172), 
    icon = 464030,
    group = ns.groups.DREAM_OF_SEEDS,
    rewards = {
        Achievement({id = 19013, criteria = 62396}) 
    },
    label = format('%s - %s', L['dreamseed_soil_label'],
        GetAchievementCriteriaInfoByID(19013, 62396))
}) 

map.nodes[59201737] = AgelessBlossom()
map.nodes[59731584] = AgelessBlossom()
map.nodes[60101818] = AgelessBlossom()

local EmeraldBounty = Class('EmeraldBounty', Node, {
    note = L['dreamseed_soil_note'],
    requires = {
        ns.requirement.Item(208066) 
    },
    icon = 464030,
    group = ns.groups.DREAM_OF_SEEDS,
    getters = {
        label = function(self)
            local id = self.criteriaID
            local name = GetAchievementCriteriaInfoByID(19013, id)
            return format('%s - %s', L['dreamseed_soil_label'], name)
        end,
        rewards = function(self)
            return {
                Achievement({id = 19013, criteria = self.criteriaID}), 
                Achievement({
                    id = 19198,
                    criteria = {
                        id = 1,
                        qty = true,
                        suffix = L['the_seeds_i_sow_suffix']
                    }
                }), 
                Section(L['dreamseed_cache']),
                Mount({item = 210059, id = 1815}), 
                DC.GrottoNetherwingDrake.HeadSpike, 
                DC.GrottoNetherwingDrake.OutcastPattern,
                DC.GrottoNetherwingDrake.LongHorns,
                DC.GrottoNetherwingDrake.ClusterSpikedBack,
                Recipe({item = 211065, profession = 773}), 
                Recipe({item = 210490, profession = 773}), 
                Spacer(), Section('{item:208047}'),
                Recipe({item = 210242, profession = 185, note = '{item:208067}'}), 
                Recipe({item = 210174, profession = 333, note = '{item:208067}'}), 
                Recipe({item = 210241, profession = 171, note = '{item:208067}'}), 
                Mount({item = 209950, id = 1810}), 
                Mount({item = 209947, id = 1808}), 
                Mount({item = 210775, id = 1835}), 
                Mount({item = 210769, id = 1833}), 
                Mount({item = 210057, id = 1817}), 
                Mount({item = 210058, id = 1816}) 
            }
        end
    }
}) 

map.nodes[38455920] = EmeraldBounty({criteriaID = 62185}) 
map.nodes[40025269] = EmeraldBounty({criteriaID = 62035}) 
map.nodes[40682478] = EmeraldBounty({criteriaID = 62027}) 
map.nodes[40744348] = EmeraldBounty({criteriaID = 62036}) 
map.nodes[42647404] = EmeraldBounty({criteriaID = 62186}) 
map.nodes[46384049] = EmeraldBounty({criteriaID = 62037}) 
map.nodes[48738046] = EmeraldBounty({criteriaID = 62189}) 
map.nodes[49164807] = EmeraldBounty({criteriaID = 62038}) 
map.nodes[49903544] = EmeraldBounty({criteriaID = 62041}) 
map.nodes[51155864] = EmeraldBounty({criteriaID = 62397}) 
map.nodes[54596763] = EmeraldBounty({criteriaID = 62029}) 
map.nodes[56513767] = EmeraldBounty({criteriaID = 62040}) 
map.nodes[56664489] = EmeraldBounty({criteriaID = 62039}) 
map.nodes[59245876] = EmeraldBounty({criteriaID = 62028}) 
map.nodes[63035284] = EmeraldBounty({criteriaID = 62031}) 
map.nodes[63504710] = EmeraldBounty({criteriaID = 62032}) 
map.nodes[63966484] = EmeraldBounty({criteriaID = 62030}) 

ns.hook.Vignette({
    group = ns.groups.DREAM_OF_SEEDS,
    showNote = true,
    vignetteID = 5971
})


map.nodes[51555972] = Collectible({
    icon = 3939983,
    label = '{quest:78319}',
    vignette = 5813,
    rlabel = ns.status.LightBlue('+50 ' .. L['rep']),
    rewards = {
        Achievement({id = 19312}), 
        Achievement({
            id = 19313,
            criteria = {
                id = 1,
                qty = true,
                suffix = L['bloom_man_group_suffix']
            }
        }), 
        Achievement({
            id = 19315,
            criteria = {id = 1, qty = true, suffix = L['dream_chaser_suffix']}
        }), 
        Section(PVP_PROGRESS_REWARDS_HEADER .. ': 2600/8000'),
        Item({item = 211411}), 
        Currency({id = 2650}), 
        Spacer(), 
        Section(PVP_PROGRESS_REWARDS_HEADER .. ': 5300/8000'),
        Item({item = 211413}), 
        DC.RenewedProtoDrake.GreenHair, 
        DC.WindingSlitherdrake.ClusterJawHorns, 
        DC.WindingSlitherdrake.HeavyHorns, 
        DC.WindingSlitherdrake.SingleJawHorn, 
        DC.GrottoNetherwingDrake.SingleHornedCrest, 
        DC.GrottoNetherwingDrake.ChinSpike, 
        DC.GrottoNetherwingDrake.FinnedJaw, 
        DC.GrottoNetherwingDrake.TempestuousPattern, 
        Spacer(), 
        Section(PVP_PROGRESS_REWARDS_HEADER .. ': 8000/8000'),
        Item({item = 211414}), 
        Item({item = 208047}), 
        Item({item = 208067}), 
        Item({item = 208066}), 
        Spacer(), Section('{npc:207554}' .. '  ' .. _G.LOOT), 
        Transmog({item = 210661, slot = L['cloak']}), 
        Transmog({item = 210662, slot = L['cloak']}), 
        Transmog({item = 210663, slot = L['cloak']}), 
        Transmog({item = 210664, slot = L['cloak']}), 
        Transmog({item = 210666, slot = L['cloak']}) 
    }
})


local Dreamfruit = Class('Dreamfruit', Collectible, {
    icon = 5390643,
    label = L['dreamfruit_label'],
    group = ns.groups.DREAMFRUIT
})

map.nodes[51265990] = Dreamfruit({
    note = L['dreamfruit_note_1'],
    requires = {
        ns.requirement.Reputation(2574, 1, true),
        ns.requirement.Reputation(2574, 4, true)
    },
    rewards = {
        Achievement({
            id = 19310,
            criteria = {
                62910, 
                62911, 
                62912, 
                62913, 
                62915, 
                62919, 
                62920, 
                62921, 
                62922, 
                62923 
            }
        })
    }
})

map.nodes[52847357] = Dreamfruit({
    note = L['dreamfruit_note_2'],
    requires = {
        ns.requirement.Reputation(2574, 8, true),
        ns.requirement.Reputation(2574, 12, true)
    },
    rewards = {
        Achievement({
            id = 19310,
            criteria = {
                62914, 
                62916, 
                62917, 
                62918, 
                62924, 
                62925, 
                62926, 
                63414, 
                63415, 
                63438 
            }
        })
    }
})

map.nodes[46276304] = Dreamfruit({
    note = L['dreamfruit_note_2'],
    requires = {
        ns.requirement.Reputation(2574, 8, true),
        ns.requirement.Reputation(2574, 12, true)
    },
    rewards = {
        Achievement({
            id = 19310,
            criteria = {
                62914, 
                62916, 
                62917, 
                62918, 
                62924, 
                62925, 
                62926, 
                63414, 
                63415, 
                63438 
            }
        })
    }
})


local DruidGlyph = Class('DruidGlyph', Collectible, {
    icon = 625999,
    group = ns.groups.DRUID_GLYPH,
    class = 'DRUID'
}) 

map.nodes[70002700] = DruidGlyph({
    label = L['druid_glyphs_label'],
    sublabel = L['druid_glyphs_sublabel'],
    note = L['druid_glyphs_note'],
    rewards = {
        Section('{spell:24858}'), 
        DG.Moonkin.FireMoonkin:Note('{npc:210601}'),
        Spacer(),
        Section('{spell:768}'), 
        DG.Feral.EvergreenDreamsaber:Note('{npc:212903}'),
        DG.Feral.KeenEyedDreamsaber:Note('{npc:210046}'),
        DG.Feral.MoonBlessedDreamsaber:Note('{item:210991}'),
        Spacer(),
        Section('{spell:5487}'), 
        DG.Guardian.AshenBristlebruin:Note('{item:210727}'),
        DG.Guardian.DarkUmbraclaw:Note('{npc:210070}'),
        DG.Guardian.HibernatingRunebear:Note('{npc:209574}'),
        DG.Guardian.LoamyUmbraclaw:Note('{npc:212903}'),
        DG.Guardian.SnowyUmbraclaw:Note('{npc:211265}'),
        DG.Guardian.VerdantBristlebruin:Note('{npc:210045}'),
        Spacer(),
        Section('{spell:783}'), 
        DG.Travel.AuricDreamstag:Note('{spell:45357}'),
        DG.Travel.AuroralDreamtalon:Note('{npc:211265}'),
        DG.Travel.BorealDreamtalon:Note('{npc:211265}'),
        DG.Travel.DreamtalonMatriarch:Note('{npc:210051}'),
        DG.Travel.LushDreamstag:Note('{npc:212903}'),
        DG.Travel.SableDreamtalon:Note('{npc:210161}'),
        DG.Travel.SmolderingDreamstag:Note('{npc:209902}'),
        DG.Travel.ThrivingDreamtalon:Note('{npc:212903}'),
        Spacer(),
        Section('{spell:276029}'), 
        DG.Flight.AzureSomnowl:Note('{quest:78066}'),
        DG.Flight.BlazingSomnowl:Note('{item:210061}'),
        DG.Flight.SlumberingSomnowl:Note('{spell:2637}, {spell:426183}'),
        Spacer(),
        Section('{spell:276012}'),
        DG.Aquatic.PrismaticWhiskerfish:Note('{spell:51294}, ' .. L['amirdrassil'])
    }
}) 

local RareKill = Class('RareKill', ns.reward.Reward)

function RareKill:IsEnabled()
    local completed = C_QuestLog.IsQuestFlaggedCompleted(self.nQuest)
    return not completed
end

function RareKill:GetText() return ns.RenderLinks('{npc:' .. self.id .. '}') end

function RareKill:IsObtained()
    return C_QuestLog.IsQuestFlaggedCompleted(self.kQuest)
end

function RareKill:GetStatus()
    local Green = ns.status.Green
    local Red = ns.status.Red
    return self:IsObtained() and Green(L['completed']) or Red(L['incomplete'])
end

map.nodes[70003000] = DruidGlyph({
    label = L['druid_glyphs_label'],
    sublabel = L['druid_glyphs_sublabel'],
    note = L['druid_glyphs_note'] .. '\n\n' .. L['druid_glyphs_checklist_note'],
    rewards = {
        RareKill({id = 210046, nQuest = 78503, kQuest = 78211}), 
        RareKill({id = 210051, nQuest = 78513, kQuest = 78213}), 
        RareKill({id = 210070, nQuest = 78481, kQuest = 77940}), 
        RareKill({id = 210161, nQuest = 78511, kQuest = 77890}), 
        RareKill({id = 209902, nQuest = 78524, kQuest = 77994}), 
        RareKill({id = 210045, nQuest = 78517, kQuest = 78210}), 
        RareKill({id = 209574, nQuest = 78528, kQuest = 76367}) 
    }
}) 

map.nodes[60341694] = DruidGlyph({
    id = 212903,
    note = L['thaelishar_vendor_note'] .. '\n\n' .. L['silent_mark_note'],
    rewards = {
        Item({item = 210764, count = '500', quest = 78515}), 
        Item({item = 210767, count = '500', quest = 78522}), 
        Item({item = 210755, count = '500', quest = 78507}), 
        Item({item = 210766, count = '500', quest = 78519}) 
    },
    pois = {POI({50054897}), Path({60341694, 50054897})}
}) 

map.nodes[50054897] = DruidGlyph({
    label = L['silent_mark_label'],
    note = L['silent_mark_note'],
    rewards = {
        DG.Travel.ThrivingDreamtalon, 
        DG.Travel.LushDreamstag, 
        DG.Feral.EvergreenDreamsaber, 
        DG.Guardian.LoamyUmbraclaw 
    },
    pois = {
        Path({Circle({origin = 50054897, radius = 4})}),
        Path({Circle({origin = 42886656, radius = 3})}),
        Path({Circle({origin = 38007100, radius = 2})})
    }
})

map.nodes[63743916] = DruidGlyph({
    label = '{item:210727}',
    note = L['pollenfused_bristlebruin_fur_sample_note'],
    rewards = {DG.Guardian.AshenBristlebruin} 
}) 

map.nodes[34656926] = DruidGlyph({
    label = '{npc:210524}',
    note = L['azure_somnowl_note'],
    requires = ns.requirement.Quest(77178), 
    rewards = {DG.Flight.AzureSomnowl}, 
    pois = {POI({50786208})} 
}) 


local PrismaticWhiskerfish = Class('PrismaticWhiskerfish', DruidGlyph, {
    label = '{item:210753}',
    location = L['prismatic_location'],
    rewards = {DG.Aquatic.PrismaticWhiskerfish}
}) 

function PrismaticWhiskerfish.getters:note()
    local note = L['prismatic_note_1']
    note = note .. '\n\n' .. L['prismatic_note_2']
    note = note .. '\n\n' .. L['prismatic_note_3']
    note = note .. '\n\n' .. L['prismatic_note_4']
    return note .. '\n\n' .. L['prismatic_note_5']
end

map.nodes[29703103] = PrismaticWhiskerfish()

local wel = ns.maps[2232] or Map({id = 2232, settings = false, secret = true}) 

wel.nodes[50706200] = PrismaticWhiskerfish({
    pois = {
        POI({50705700}), 
        Path({Circle({origin = 50706200, radius = 4})}), 
        Path({Circle({origin = 43002000, radius = 3})}) 
    }
})

local tsh = ns.maps[2244] or Map({id = 2244, settings = false, secret = true}) 

tsh.nodes[55006800] = PrismaticWhiskerfish({
    pois = {
        Path({Circle({origin = 55005900, radius = 7})}), 
        Path({Circle({origin = 78008900, radius = 3})}) 
    }
})


local SlumberingSomnowl = Class('SlumberingSomnowl', DruidGlyph, {
    label = '{item:210535}',
    rewards = {DG.Flight.SlumberingSomnowl} 
})

function SlumberingSomnowl.getters:note()
    local note = ''
    note = note .. ItemStatus(210565, 5, L['slumbering_somnowl_note_a'], false)
    note = note .. ItemStatus(4291, 1, L['slumbering_somnowl_note_b'])
    note = note .. ItemStatus(210566, 1, L['slumbering_somnowl_note_c'])
    note = note .. ItemStatus(194864, 1, L['slumbering_somnowl_note_d'])
    return note .. '\n\n' .. L['slumbering_somnowl_note_e']
end

map.nodes[54507698] = SlumberingSomnowl({
    pois = {
        POI({
            55357645, 54627720, 71455417, 34205882, 43887115, 68425147,
            59634116, 60424151, 61473978, 59534241
        })
    }
})


local Dragonblight = ns.maps[115] or Map({id = 115, settings = true})
local Valsharah = ns.maps[641] or Map({id = 641, settings = true})
local Duskwood = ns.maps[47] or Map({id = 47, settings = true})
local Moonglade = ns.maps[80] or Map({id = 80, settings = true})
local ShadowmoonValley = ns.maps[539] or Map({id = 539, settings = true})
local TerokkarForest = ns.maps[108] or Map({id = 108, settings = true})

local EMPTY_VIALS = {
    [1] = {
        coordinates = 49143328,
        location = L['mbc_vial_e_location'],
        rlabel = L['mbc_vial_e'],
        map = Duskwood,
        parentMapID = 13,
        parent = {13}, 
        vialEmptyID = 210836,
        vialFilledID = 210875
    },
    [2] = {
        coordinates = 68016022,
        location = L['mbc_vial_k_location'],
        rlabel = L['mbc_vial_k'],
        map = Moonglade,
        parentMapID = 12,
        parent = {12}, 
        vialEmptyID = 210835,
        vialFilledID = 210874
    },
    [3] = {
        coordinates = 45132359,
        location = L['mbc_vial_o_location'],
        rlabel = L['mbc_vial_o'],
        map = TerokkarForest,
        parentMapID = 101,
        parent = {101}, 
        vialEmptyID = 210837,
        vialFilledID = 210876
    },
    [4] = {
        coordinates = 29385567,
        location = L['mbc_vial_n_location'],
        map = Dragonblight,
        parentMapID = 113,
        parent = {113}, 
        rlabel = L['mbc_vial_n'],
        vialEmptyID = 210838,
        vialFilledID = 210877
    },
    [5] = {
        coordinates = 29512426,
        location = L['mbc_vial_d_location'],
        map = ShadowmoonValley,
        parent = {572}, 
        parentMapID = 572,
        rlabel = L['mbc_vial_d'],
        vialEmptyID = 210839,
        vialFilledID = 210879
    },
    [6] = {
        coordinates = 45046828,
        location = L['mbc_vial_b_location'],
        map = Valsharah,
        parent = {619}, 
        parentMapID = 619,
        rlabel = L['mbc_vial_b'],
        vialEmptyID = 210840,
        vialFilledID = 210880,
        zoneID = 641
    }
}

local MoonBlessedClaw = Class('MoonBlessedClaw', DruidGlyph, {
    quest = 78521,
    rewards = {DG.Feral.MoonBlessedDreamsaber} 
})

function MoonBlessedClaw.getters:note()
    local function complete(rlabel, vialFilledID)
        if ns.PlayerHasItem(vialFilledID) or ns.PlayerHasItem(210977) then
            return ns.status.Green(rlabel)
        end
        return ns.status.Red(rlabel)
    end

    local note = L['mbc_note_start'] .. '\n'
    for _, vial in ipairs(EMPTY_VIALS) do
        local mName = C_Map.GetMapInfo(vial.map.id).name
        local pName = C_Map.GetMapInfo(vial.parentMapID).name
        local iDone = complete(vial.rlabel, vial.vialFilledID)
        note = note .. format('\n%s %s (%s)', iDone, mName, pName)
    end
    return note .. '\n\n' .. L['mbc_note_end']
end

map.nodes[54922542] = MoonBlessedClaw({
    label = '{item:210991}',
    pois = {POI({41566694}), Path({41566694, 54922542})}
}) 

map.nodes[41756694] = MoonBlessedClaw({
    label = L['mbc_feral_dreamstone_label'],
    pois = {POI({54922542}), Path({54922542, 41566694})}
}) 

for num, vial in ipairs(EMPTY_VIALS) do
    local e = vial.vialEmptyID
    local f = vial.vialFilledID
    local l = vial.location
    local z = C_Map.GetMapInfo(vial.map.id).name
    if vial.zoneID then z = C_Map.GetMapInfo(vial.zoneID).name end
    local c = C_Map.GetMapInfo(vial.parentMapID).name
    vial.map.nodes[vial.coordinates] = DruidGlyph({
        label = L['mbc_moonwell_label'],
        location = format(L['mbc_vial_location'], e, l, z, c, f),
        rlabel = ns.status.Gray(format('"%s"', vial.rlabel)),
        parent = vial.parent,
        playerHasItem = {vial.vialFilledID, 210977},
        rewards = {Item({item = vial.vialFilledID, count = '1'})},
        IsCompleted = function(self)
            if C_QuestLog.IsQuestFlaggedCompleted(78521) then
                return true
            end
            if self.playerHasItem then
                for i, v in ipairs(self.playerHasItem) do
                    if ns.PlayerHasItem(v) then return true end
                end
            end
            return Node.IsCompleted(self)
        end
    })
end


local Somnut = Class('Somnut', Node, {
    label = L['somnut'],
    icon = 656681,
    group = ns.groups.SOMNUT,
    requires = {ns.requirement.Reputation(2574, 2, true)}, 
    rewards = {
        ns.reward.Quest({id = 78172}), 
        Item({item = 208066}), 
        DC.WindingSlitherdrake.SpikedHorns, 
        DC.WindingSlitherdrake.SpikedTail, 
        DC.WindingSlitherdrake.SmallSpikedCrest 
    }
})

map.nodes[26213140] = Somnut()
map.nodes[28553410] = Somnut()
map.nodes[32936562] = Somnut({location = L['in_a_tree']})
map.nodes[34566935] = Somnut()
map.nodes[35176611] = Somnut({location = L['in_a_tree']})
map.nodes[36704600] = Somnut()
map.nodes[36804405] = Somnut()
map.nodes[37735019] = Somnut()
map.nodes[38073268] = Somnut()
map.nodes[38476184] = Somnut({location = L['in_small_cave']})
map.nodes[38512516] = Somnut()
map.nodes[39184365] = Somnut()
map.nodes[39315799] = Somnut()
map.nodes[39552298] = Somnut()
map.nodes[39705235] = Somnut()
map.nodes[40082431] = Somnut()
map.nodes[40384207] = Somnut()
map.nodes[40883180] = Somnut()
map.nodes[41012758] = Somnut()
map.nodes[41285450] = Somnut()
map.nodes[41454593] = Somnut()
map.nodes[42236677] = Somnut({location = L['in_a_tree']})
map.nodes[42284821] = Somnut()
map.nodes[43107190] = Somnut({location = L['in_a_tree']})
map.nodes[44572452] = Somnut()
map.nodes[44633492] = Somnut()
map.nodes[45532594] = Somnut()
map.nodes[46913522] = Somnut()
map.nodes[47743551] = Somnut()
map.nodes[48292228] = Somnut({location = L['in_a_tree']}) 
map.nodes[48703449] = Somnut()
map.nodes[49083517] = Somnut()
map.nodes[51271460] = Somnut()
map.nodes[51622974] = Somnut({location = L['in_water']})
map.nodes[51782620] = Somnut()
map.nodes[52973369] = Somnut({location = L['in_water']})
map.nodes[53284339] = Somnut()
map.nodes[53995564] = Somnut({location = L['in_small_cave']})
map.nodes[54101937] = Somnut()
map.nodes[54191511] = Somnut({location = L['in_a_tree']}) 
map.nodes[54223219] = Somnut({location = L['in_a_tree']})
map.nodes[54652938] = Somnut()
map.nodes[54924044] = Somnut()
map.nodes[54933912] = Somnut()
map.nodes[55002530] = Somnut({location = L['in_a_tree']}) 
map.nodes[55324272] = Somnut()
map.nodes[55575494] = Somnut({location = L['in_water']})
map.nodes[55733714] = Somnut()
map.nodes[55915818] = Somnut()
map.nodes[57185350] = Somnut() 
map.nodes[58933803] = Somnut()
map.nodes[59002516] = Somnut()
map.nodes[59425365] = Somnut()
map.nodes[59566338] = Somnut() 
map.nodes[60134204] = Somnut() 
map.nodes[60135629] = Somnut()
map.nodes[60504531] = Somnut({location = L['in_a_tree']})
map.nodes[61748602] = Somnut()
map.nodes[61977450] = Somnut()
map.nodes[62102929] = Somnut({location = L['in_water']})
map.nodes[63457357] = Somnut()
map.nodes[65985217] = Somnut() 
map.nodes[66085014] = Somnut()
map.nodes[66246327] = Somnut()


map.nodes[32402360] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[37705440] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[39002520] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[47202180] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[52703340] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[62206172] = WarSupply({fgroup = 'supply_emerald_dream'})
map.nodes[47984506] = WarSupply({fgroup = 'supply_emerald_dream'})


local EmeraldDream_Safari = Class('EmeraldDream_Safari', ns.node.Safari,
    {group = ns.groups.EMERALD_DREAM_SAFARI})

map.nodes[51606080] = EmeraldDream_Safari({
    id = 212557,
    rewards = {Achievement({id = 19401, criteria = 63271}), Pet({id = 4304})},
    pois = {
        POI({
            40606460, 42607580, 43206380, 44607220, 47207960, 50607760,
            51606080, 51805880, 57207300, 57407620, 58007280, 58407460,
            59006640, 59207280, 59607160
        })
    }
}) 

map.nodes[48607360] = EmeraldDream_Safari({
    id = 211110,
    rewards = {Achievement({id = 19401, criteria = 63272}), Pet({id = 4275})},
    pois = {
        POI({
            41604900, 46406940, 46603700, 46807020, 47207480, 47604780,
            48207360, 48407020, 48407460, 48607360, 48607460, 48807560,
            49007120, 49807740, 50207640, 50807880, 52007840, 53806760
        })
    }
}) 

map.nodes[39604820] = EmeraldDream_Safari({
    id = 211177,
    rewards = {Achievement({id = 19401, criteria = 63273}), Pet({id = 4276})},
    pois = {
        POI({
            38205480, 39604820, 40603500, 42403840, 42603860, 45206000,
            45606320, 46006940, 46206040, 47404200, 47604200, 47606480,
            47805440, 48205480, 48605600, 48805420, 49806020, 50005640,
            50206720, 51006400, 51006960, 51206900, 51406780, 51806800,
            52406340, 52406600, 52606200, 53806320, 54402640, 54406040,
            54602640, 56002500, 56006140, 56602900, 57002400, 57604600,
            60603660, 61404520
        })
    }
}) 

map.nodes[46607960] = EmeraldDream_Safari({
    id = 211288,
    rewards = {Achievement({id = 19401, criteria = 63274}), Pet({id = 4278})},
    pois = {
        POI({
            38002740, 38002760, 42006280, 43606820, 44006420, 44206740,
            44606440, 45006860, 45405560, 45807960, 46007440, 46207320,
            46406860, 46602980, 46607960, 46805880, 47006920, 47405840,
            47606980, 49005640, 49607160, 50007100, 50606880, 50805640,
            50806820, 51005900, 51204940, 51406640, 51606620, 51806720,
            52005420, 52206520, 52605760, 52606380, 52606680, 52805020,
            52807540, 53006300, 53006620, 53206460, 53406160, 54002420,
            54207400, 55206040, 55206060, 55606020, 55607780, 56003720,
            58203700, 58406580, 59005060, 60003840, 62404740, 62404760,
            62806180, 63407600, 63806320, 66406680, 66806440, 67606560
        })
    }
}) 

map.nodes[34316765] = EmeraldDream_Safari({
    requires = ns.requirement.Toy(209944),
    id = 212437,
    rewards = {Achievement({id = 19401, criteria = 63275}), Pet({id = 4302})},
    pois = {
        POI({
            53606531, 51396661, 51116816, 48366943, 61937615, 34316765,
            34606225, 35756228, 35855785, 34275534, 35365323, 46614723,
            46934809, 46653889, 58483511, 60601844
        })
    }
}) 

map.nodes[37203600] = EmeraldDream_Safari({
    id = 211302,
    rewards = {Achievement({id = 19401, criteria = 63276}), Pet({id = 4280})},
    pois = {
        POI({
            37203600, 37403340, 38805100, 39403660, 39804440, 40004460,
            40806300, 41406380, 41803540, 42005420, 42207500, 42606800,
            43204280, 43407660, 45604420, 45607360, 47605680, 48005760,
            48405340, 48804660, 48805680, 49205880, 50005380, 50005500,
            50607020, 50807760, 51405840, 51405860, 51805620, 51805880,
            52205720, 53605780, 53605920, 57207300, 57207640, 57807480,
            58807360, 59207260, 59607480, 60005600, 60006720, 60206240,
            60206260, 60407440, 61405280, 64806980, 65405320
        })
    }
}) 

map.nodes[54207320] = EmeraldDream_Safari({
    id = 211182,
    rewards = {Achievement({id = 19401, criteria = 63277}), Pet({id = 4277})},
    pois = {
        POI({
            40603320, 40802500, 42407300, 42607200, 43407300, 47007740,
            47407860, 47607900, 49205700, 50005780, 51207820, 51405440,
            51407680, 51807760, 52004860, 54207320, 54407700, 54806820,
            55407620, 55606700, 55607320, 56206960, 57608100, 58005840,
            58005860, 58007020, 58206840, 59407080, 59607380, 61206660,
            61208100, 61606000, 63604840, 63804860, 63805280, 64005900,
            66205520, 67205900
        })
    }
}) 

map.nodes[48207640] = EmeraldDream_Safari({
    id = 211295,
    rewards = {Achievement({id = 19401, criteria = 63278}), Pet({id = 4279})},
    pois = {
        POI({
            40806920, 42006400, 42407420, 42807120, 43007220, 43007360,
            44207280, 44407880, 45007320, 48207640, 48407760, 48606760,
            49403840, 49407740, 50207820, 50407940, 50407960, 55406340
        })
    }
}) 

map.nodes[57602620] = EmeraldDream_Safari({
    id = 212459,
    rewards = {Achievement({id = 19401, criteria = 63279}), Pet({id = 4303})},
    pois = {POI({25602280, 33606900, 37405760, 49604780, 57602620, 65406960})}
}) 


map.nodes[43994990] = ElusiveCreature({
    label = '{npc:212090}',
    quest = 78394,
    rewards = {
        Item({item = 193218}), 
        Item({item = 193211}), 
        Item({item = 210687}) 
    },
    pois = ({Path({Circle({origin = 43994990, radius = 3})})})
}) 

map.nodes[58434177] = ElusiveCreature({
    label = '{npc:212133}',
    quest = 78397,
    rewards = {
        Item({item = 193218}), 
        Item({item = 193211}), 
        Item({item = 210456}) 
    },
    pois = ({Path({Circle({origin = 58434177, radius = 3})})})
}) 


local SeedbloomVendor = Class('SeedbloomVendor', Vendor, {
    note = L['sylvia_vendor_note'],
    rewards = {
        DG.Travel.BorealDreamtalon:Count('1'), 
        DG.Travel.AuroralDreamtalon:Count('1'), 
        DG.Guardian.SnowyUmbraclaw:Count('1'), 
        DruidSpacer(), 
        Section(ns.requirement.Reputation(2574, 11, true):GetText()),
        Pet({item = 210690, id = 4306, count = '1'}), 
        Pet({item = 210689, id = 4305, count = '1'}), 
        Pet({item = 210571, id = 4296, count = '1'}), 
        Pet({item = 210570, id = 4295, count = '1'}), 
        Pet({item = 210651, id = 4299, count = '1'}), 
        Pet({item = 210648, id = 4298, count = '1'}), 
        Spacer(), 
        Section(ns.requirement.Reputation(2574, 18, true):GetText()),
        Mount({item = 209950, id = 1810, count = '1'}), 
        Mount({item = 209947, id = 1808, count = '1'}), 
        Mount({item = 210057, id = 1817, count = '1'}), 
        Mount({item = 210058, id = 1816, count = '1'}) 
    }
})

map.nodes[59761689] = SeedbloomVendor({id = 211265}) 
map.nodes[49776211] = SeedbloomVendor({id = 212797}) 

local Elianna = Class('Elianna', Vendor, {
    id = 211209,
    requires = {ns.requirement.Reputation(2574, 5, true)},
    rewards = {
        Pet({item = 210785, id = 4310, count = '1'}), 
        Pet({item = 210553, id = 4289, count = '1'}), 
        Pet({item = 210555, id = 4290, count = '1'}), 
        Pet({item = 210567, id = 4292, count = '1'}), 
        Pet({item = 210652, id = 4300, count = '1'}), 
        Pet({item = 210505, id = 4287, count = '1'}), 
        Pet({item = 210777, id = 4309, count = '1'}), 
        Spacer(), 
        Mount({item = 210831, id = 1837, count = '1'}), 
        Mount({item = 210948, id = 1939, count = '1'}), 
        Mount({item = 210946, id = 1938, count = '1'}), 
        Mount({item = 210969, id = 1940, count = '1'}), 
        Mount({item = 210945, id = 1839, count = '1'}), 
        Mount({item = 210833, id = 1838, count = '1'}) 
    }
}) 

function Elianna.getters:note()
    local n = format('\124T1394953:0\124t \124cFF00FF00[%s]\124r', L['dream_energy_name'])
    local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(2649)
    local q = currencyInfo.quantity
    local m = currencyInfo.maxQuantity
    local p = (q / m) * 100
    local note = format(L['elianna_vendor_note'], n, n)
    note = note .. '\n\n' .. format(L['dream_energy_info'], n, q, m, p)
    return note
end

map.nodes[50226180] = Elianna()



map.nodes[58137730] = Collectible({
    label = '{item:210864}',
    icon = 614747,
    location = L['in_small_cave'],
    note = L['improvised_leafbed_note'],
    rewards = {Toy({item = 210864})}, 
    pois = {POI({58037780})} 
}) 


map.nodes[52016363] = Collectible({
    label = '{item:210633}',
    icon = 3071791,
    note = L['kalandu_note'],
    rewards = {Pet({item = 210633, id = 4297})} 
}) 


local OchreDreamtalon = Class('OchreDreamtalon', Collectible, {
    id = 209253,
    icon = 5370985,
    quest = {77677, 78398, 77697, 77711, 77762},
    questCount = true,
    rewards = {Mount({item = 210774, id = 1834})}, 
    pois = {
        POI({49586281}), 
        POI({49856163, color = 'Yellow'}), 
        POI({color = 'Green', points = {43558093, 43157962, 43067724}}), 
        POI({color = 'Red', points = {58705344, 58335391, 57915537}}), 
        Path({color = 'Red', Circle({origin = 56104577, radius = 3})})
    }
}) 

function OchreDreamtalon.getters:note()
    local note = L['ochre_note'] .. '\n'
    note = note .. QuestStatus(self.quest[1], 1, L['ochre_note_stage1'], true) 
    note = note .. QuestStatus(self.quest[2], 2, L['ochre_note_stage2'], true) 
    note = note .. QuestStatus(self.quest[3], 3, L['ochre_note_stage3'], true) 
    note = note .. QuestStatus(self.quest[4], 4, L['ochre_note_stage4'], true) 
    note = note .. QuestStatus(self.quest[5], 5, L['ochre_note_stage5'], true) 
    return note
end

map.nodes[48676789] = OchreDreamtalon()



local ThornLadenHeart = Class('ThornLadenHeart', Node, {
    label = '{item:209860}',
    rlabel = ns.status.Gray('1/4'),
    icon = 415052,
    class = 'HUNTER',
    pois = {Path({Circle({origin = 49645610, radius = 16})})}
})

function ThornLadenHeart.getters:note()
    local disclaimer = format(L['thornbeast_disclaimer'], 209860)
    local note = L['thorn_laden_heart_note_1'] .. '\n\n' .. disclaimer
    note = note .. ItemStatus(209860, 1, format(L['thorn_beast_stag'], 209860))
    note = note .. ItemStatus(209861, 1, format(L['thorn_beast_saber'], 209861))
    note = note .. ItemStatus(209862, 1, format(L['thorn_beast_bear'], 209862))
    return note .. '\n\n' .. L['thorn_laden_heart_note_2']
end

map.nodes[49645610] = ThornLadenHeart()

local drustvar = ns.maps[896] or Map({id = 896, settings = false})

local Athainne = Class('Athainne', NPC, {
    id = 140044,
    rlabel = ns.status.Gray('2/4'),
    icon = 960685,
    class = 'HUNTER',
    IsEnabled = function(self)
        if self.class and self.class ~= ns.class then return false end
        local spawn = 'nighttime'
        local hour, _ = GetGameTime()
        if hour >= 5 and hour < 19 then spawn = 'daytime' end
        return self.spawn == spawn
    end
}) 

function Athainne.getters:note()
    local disclaimer = format(L['thornbeast_disclaimer'], 209863)
    local note = L['athainne_note_1'] .. '\n\n' .. disclaimer
    note = note .. ItemStatus(209863, 1, format(L['thorn_beast_stag'], 209863))
    note = note .. ItemStatus(209864, 1, format(L['thorn_beast_saber'], 209864))
    note = note .. ItemStatus(209865, 1, format(L['thorn_beast_bear'], 209865))
    return note .. '\n\n' .. L['athainne_note_2']
end

drustvar.nodes[44924547] = Athainne({
    location = L['in_small_cave'],
    spawn = 'daytime',
    pois = {POI({46124524})} 
}) 

drustvar.nodes[51653967] = Athainne({
    spawn = 'nighttime',
    pois = {
        Path({
            51653967, 51444024, 51264102, 51434135, 51744126, 52264082,
            52484048, 52453919, 52123911, 51813939, 51653967
        })
    }
}) 


local Ulfar = Class('Ulfar', NPC, {
    id = 141159,
    rlabel = ns.status.Gray('3/4'),
    icon = 2101969,
    class = 'HUNTER',
    pois = {POI({46124524})} 
}) 

function Ulfar.getters:note()
    local disclaimer = format(L['thornbeast_disclaimer'], 209866)
    local note = L['ulfar_note_1'] .. '\n\n' .. disclaimer
    note = note .. ItemStatus(209866, 1, format(L['thorn_beast_stag'], 209866))
    note = note .. ItemStatus(209867, 1, format(L['thorn_beast_saber'], 209867))
    note = note .. ItemStatus(209868, 1, format(L['thorn_beast_bear'], 209868))
    return note .. '\n\n' .. L['ulfar_note_2']
end

drustvar.nodes[45194585] = Ulfar()


map.nodes[44646425] = NPC({
    id = 210976, 
    rlabel = ns.status.Gray('4/4'),
    icon = 132144,
    requires = {
        ns.requirement.Item(209866) 
    },
    class = 'HUNTER',
    note = format(L['thornbeast_disclaimer'], 209866) .. '\n\n' ..
        L['thorn_stag_note'],
    pois = {
        Path({
            44836541, 44736496, 44686436, 44646425, 44426404, 44076340, 43696279
        })
    }
}) 

map.nodes[57204780] = NPC({
    id = 210975, 
    rlabel = ns.status.Gray('4/4'),
    icon = 132115,
    location = L['in_cave'],
    requires = {
        ns.requirement.Item(209867) 
    },
    class = 'HUNTER',
    note = format(L['thornbeast_disclaimer'], 209866) .. '\n\n' ..
        L['thorn_saber_note'],
    pois = {POI({57294864})}
}) 

map.nodes[36596203] = NPC({
    id = 210977, 
    rlabel = ns.status.Gray('4/4'),
    icon = 132276,
    requires = {
        ns.requirement.Item(209868) 
    },
    class = 'HUNTER',
    note = format(L['thornbeast_disclaimer'], 209866) .. '\n\n' ..
        L['thorn_bear_note']
}) 


map.nodes[45507220] = NPC({
    id = 210908,
    icon = 5171363,
    requires = {ns.requirement.Quest(78842, '{item:211314}')}, 
    class = 'HUNTER',
    note = L['nahqi_note'],
    pois = {
        Path({
            45507220, 45207000, 45006770, 45006560, 45206340, 45706110,
            46805940, 48405800, 49805730, 51305670, 52705710, 53605900,
            54406130, 54606320, 55206530, 55406750, 55006920, 54607100,
            53807230, 52907390, 51707490, 50307510, 48507480, 46807390, 45507220
        })
    }
}) 


map.nodes[58305820] = NPC({
    id = 210868,
    icon = 2446018,
    class = 'HUNTER',
    note = L['sulraka_note'],
    pois = {
        Path({
            58305820, 58206020, 58106240, 58206470, 58806690, 59906810,
            61106930, 62706950, 64306750, 65406640, 65906420, 66106190,
            65006040, 63805900, 63005700, 62805530, 61805420, 60305380,
            59005290, 57805380, 57905610, 58305820
        })
    }
}) 


local Alarashinu = Class('Alarashinu', Collectible, {
    icon = 5061798,
    quest = {78606, 78622, 78623, 78660, 78677, 78678}, 
    questCount = true,
    class = 'DEMONHUNTER',
    rewards = {Transmog({item = 210961, slot = L['warglaive']})} 
})

function Alarashinu.getters:note()
    local n = L['alarashinu_note'] .. '\n'
    n = n .. QuestStatus(self.quest[1], 1, L['alarashinu_note_stage1'], true)
    n = n .. QuestStatus(self.quest[2], 2, L['alarashinu_note_stage2'], true)
    n = n .. QuestStatus(self.quest[3], 3, L['alarashinu_note_stage3'], true)
    n = n .. QuestStatus(self.quest[4], 4, L['alarashinu_note_stage4'], true)
    n = n .. QuestStatus(self.quest[5], 5, L['alarashinu_note_stage5'], true)
    n = n .. QuestStatus(self.quest[6], 6, L['alarashinu_note_stage6'], true)
    return n .. '\n' .. L['alarashinu_note_end']
end

map.nodes[50536096] = Alarashinu({id = 213029}) 

local brokenshore = ns.maps[646] or Map({id = 646, settings = false})
brokenshore.nodes[71674147] = Alarashinu({id = 213114}) 

local valsharah = ns.maps[641] or Map({id = 641, settings = false})
valsharah.nodes[51185689] = Alarashinu({id = 213186}) 
