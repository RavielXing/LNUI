local ADDON_NAME, ns = ...
local L = ns.locale
local Map = ns.Map

local LoreObject = ns.node.LoreObject
local PT = ns.node.ProfessionTreasures
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Safari = ns.node.Safari
local SkyridingGlyph = ns.node.SkyridingGlyph
local Telescope = ns.node.Telescope
local Treasure = ns.node.Treasure
local RenownedBeast = ns.node.RenownedBeast

local Achievement = ns.reward.Achievement
local Decor = ns.reward.Decor
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 2405, settings = true})
local slr = Map({id = 2444, settings = true})

local lop_b = Map({id = 2527, settings = true})


map.nodes[29515008] = Rare({
    id = 244272,
    quest = 90805,
    rewards = {
        Achievement({id = 62130, criteria = 111877}),
        Reputation({id = 2699, gain = 50, quest = 94728}),
        Transmog({item = 264539, type = L['cloth']}),
        Transmog({item = 264619, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[34058198] = Rare({
    id = 238498,
    quest = 91050,
    rewards = {
        Achievement({id = 62130, criteria = 111878}),
        Reputation({id = 2699, gain = 50, quest = 94729}),
        Transmog({item = 264565, type = L['mail']}),
        Transmog({item = 264642, type = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})

    }
})

map.nodes[36168355] = Rare({
    id = 241443,
    location = L['in_small_cave'],
    quest = 91048,
    rewards = {
        Achievement({id = 62130, criteria = 111879}),
        Reputation({id = 2699, gain = 50, quest = 94730}),
        Transmog({item = 264646, type = L['bow']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    pois = {Entrance({35698120, 37538455})}
})

map.nodes[43665154] = Rare({
    id = 256922,
    quest = 93966,
    rewards = {
        Achievement({id = 62130, criteria = 111880}),
        Reputation({id = 2699, gain = 50, quest = 94731}),
        Transmog({item = 264583, type = L['plate']}),
        Transmog({item = 264545, type = L['leather']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[47058063] = Rare({
    id = 256923,
    location = L['in_small_cave'],
    quest = 93946,
    rewards = {
        Achievement({id = 62130, criteria = 111881}),
        Reputation({id = 2699, gain = 50, quest = 94732}),
        Transmog({item = 264572, type = L['plate']}),
        Transmog({item = 264558, type = L['mail']}),

        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[39236392] = Rare({
    id = 256924,
    location = L['in_small_cave'],
    quest = 93944,
    rewards = {
        Achievement({id = 62130, criteria = 111882}),
        Reputation({id = 2699, gain = 50, quest = 94751}),
        Transmog({item = 264549, type = L['leather']}),
        Transmog({item = 264637, type = L['warglaive']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[35495023] = Rare({
    id = 256770,
    location = L['in_small_cave'],
    quest = 93884,
    rewards = {
        Achievement({id = 62130, criteria = 111887}),
        Reputation({id = 2699, gain = 50, quest = 94752}),
        Transmog({item = 264579, type = L['plate']}),
        Transmog({item = 264623, type = L['dagger']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    pois = {POI({35604940})}
})

slr.nodes[40888899] = Rare({
    id = 245182,
    quest = 91047,
    rewards = {
        Achievement({id = 62130, criteria = 111888}),
        Reputation({id = 2699, gain = 50, quest = 94754}),
        Transmog({item = 264563, type = L['mail']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    pois = {
        Path({
            41038872, 40888899, 41028949, 41058986, 41139032, 41169061,
            41479058, 41719037, 41559005, 41428975, 41038872
        })
    },
    parent = map.id
})

map.nodes[37897177] = Rare({
    id = 256925,
    quest = 93947,
    rewards = {
        Achievement({id = 62130, criteria = 111883}),
        Reputation({id = 2699, gain = 50, quest = 94758}),
        Transmog({item = 264548, type = L['leather']}),
        Transmog({item = 264632, type = L['staff']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[40174130] = Rare({
    id = 245044,
    quest = 91051,
    rewards = {
        Achievement({id = 62130, criteria = 111889}),
        Reputation({id = 2699, gain = 50, quest = 94759}),
        Transmog({item = 264574, type = L['plate']}),
        Transmog({item = 264551, type = L['leather']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    parent = slr.id
})

map.nodes[55727945] = Rare({
    id = 256926,
    quest = 93934,
    rewards = {
        Achievement({id = 62130, criteria = 111884}),
        Reputation({id = 2699, gain = 50, quest = 94761}),
        Transmog({item = 264533, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})

    }
})

slr.nodes[46334094] = Rare({
    id = 257027,
    quest = 93953,
    rewards = {
        Achievement({id = 62130, criteria = 111886}),
        Reputation({id = 2699, gain = 50, quest = 94762}),
        Transmog({item = 264561, type = L['mail']}),
        Transmog({item = 264630, type = L['2h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    parent = map.id
})

map.nodes[53946272] = RareElite({
    id = 256821,
    quest = 93896,
    rewards = {
        Achievement({id = 62130, criteria = 111890}),
        Reputation({id = 2699, gain = 50, quest = 94755}),
        Transmog({item = 264913, type = L['1h_sword']}),
        Transmog({item = 264912, type = L['staff']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[48815326] = RareElite({
    id = 256808,
    quest = 93895,
    rewards = {
        Achievement({id = 62130, criteria = 111885}),
        Reputation({id = 2699, gain = 50, quest = 94763}),
        Transmog({item = 264535, type = L['cloth']}),
        Transmog({item = 264589, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

slr.nodes[69687730] = RareElite({
    id = 257231,
    quest = 94461,
    parent = map.id,
    faction = 'Alliance',
    rewards = {
        Transmog({item = 264641, type = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

slr.nodes[28355711] = RareElite({
    id = 257199,
    quest = 94461,
    parent = map.id,
    faction = 'Horde',
    rewards = {
        Transmog({item = 264615, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[30336652] = RareElite({
    id = 248791,
    fgroup = 'voidseer_orivane',
    quest = 94459,
    rewards = {
        Transmog({item = 264556, type = L['mail']}),
        Transmog({item = 264628, type = L['polearm']}),
        Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    pois = {
        ns.poi.Line({30006658, 30336652, 3067661}),
        ns.poi.Line({30416974, 30266966, 30186937, 29896900})
    }
})

map.nodes[29796787] = RareElite({
    id = 248068,
    quest = 94460,
    rewards = {
        Transmog({item = 264531, type = L['cloth']}),
        Transmog({item = 264588, type = L['cloak']}),
        Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[28847023] = RareElite({
    id = 248459,
    quest = 94458,
    rewards = {
        Transmog({item = 264577, type = L['plate']}),
        Transmog({item = 264651, type = L['1h_mace']}),
        Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[28206600] = RareElite({
    id = 248700,
    quest = 94462,
    rewards = {
        Transmog({item = 264596, type = L['cloak']}),
        Transmog({item = 264634, type = L['staff']}),
        Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    }
})

map.nodes[24806780] = RareElite({
    id = 248823,
    quest = 94463,
    note = L['blackcore_note'],
    rewards = {
        Transmog({item = 264519, type = L['shield']}),
        Section(L['shared_drops']), Mount({item = 257085, id = 2751}),
        Mount({item = 260635, id = 2827})
    },
    pois = {Path({ns.poi.Circle({origin = 28857025, radius = 0.5})})}
})


map.nodes[49947936] = Treasure({
    quest = 93237,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 62126, criteria = 111863}),
        Mount({item = 257446, id = 2790})
    },
    pois = {POI({48967833})}
})

map.nodes[25766728] = Treasure({
    requires = ns.requirement.Item(251519),
    quest = 92414,
    note = L['void_shielded_tomb_note'],
    rewards = {Achievement({id = 62126, criteria = 111864})},
    pois = {
        POI({25746749}),
        POI({25976867})
    }
})

map.nodes[64537547] = Treasure({
    quest = 93431,
    note = L['bloody_sack_note'],
    rewards = {
        Achievement({id = 62126, criteria = 111866}),
        Toy({item = 267139})
    }
})

map.nodes[53364266] = Treasure({
    quest = 93840,
    rewards = {
        Achievement({id = 62126, criteria = 111867}),
        Decor({id = 15746})
    },
    note = L['malignant_chest_note'],
    pois = {
        POI({points = {53484323}, label = L['malignant_node'], quest = 93812}),
        POI({points = {52924332}, label = L['malignant_node'], quest = 93813}),
        POI({points = {53534391}, label = L['malignant_node'], quest = 93814}),
        POI({points = {53234268}, label = L['malignant_node'], quest = 93815})
    }
})

slr.nodes[53133228] = Treasure({
    quest = 93996,
    rewards = {
        Achievement({id = 62126, criteria = 111868}),
        Decor({id = 14597})
    },
    parent = map.id
})

lop_b.nodes[23748369] = Treasure({
    quest = 94454,
    rewards = {
        Achievement({id = 62126, criteria = 111869}),
        Toy({item = 250319})
    }
})

map.nodes[47937851] = Treasure({
    quest = 94454,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 62126, criteria = 111869}),
        Toy({item = 250319})
    }
})

slr.nodes[49052012] = Treasure({
    quest = 94387,
    rewards = {
        Achievement({id = 62126, criteria = 111870}),
        Transmog({item = 266101})
    },
    parent = map.id
})

map.nodes[55377542] = Treasure({
    quest = 93553,
    rewards = {
        Achievement({id = 62126, criteria = 111871}),
        Transmog({item = 266075})
    }
})

map.nodes[31504451] = Treasure({
    quest = 93500,
    rewards = {
        Achievement({id = 62126, criteria = 111872}),
        Pet({item = 266076, id = 4881})
    }
})

map.nodes[28337290] = Treasure({
    quest = 93498,
    note = L['exaliburn_note'],
    rewards = {
        Achievement({id = 62126, criteria = 111873}),
        Transmog({item = 266099})
    }
})

map.nodes[35774141] = Treasure({
    quest = 93496,
    rewards = {
        Achievement({id = 62126, criteria = 111874}),
        Transmog({item = 266100})
    },
    parent = slr.id
})

map.nodes[43018194] = Treasure({
    quest = 93493,
    rewards = {
        Achievement({id = 62126, criteria = 111875}),
        Transmog({item = 266098})
    }
})

map.nodes[37696976] = Treasure({
    quest = 93467,
    location = L['in_small_cave'],
    rewards = {
        Achievement({id = 62126, criteria = 111876}),
        Pet({item = 264303, id = 4972})
    },
    pois = {POI({38066877})}
})

map.nodes[24827001] = Treasure({
    quest = 94742,
    label = L['voidhoarders_corpse'],
    rewards = {
        Item({item = 246951})
    }
})


map.nodes[40485863] = LoreObject({
    quest = 94395,
    rewards = {
        Achievement({id = 62104, criteria = 111836}),
        Reputation({id = 2699, gain = 250, quest = 94395})
    }
})

map.nodes[27835402] = LoreObject({
    quest = 94398,
    rewards = {
        Achievement({id = 62104, criteria = 111838}),
        Reputation({id = 2699, gain = 250, quest = 94398})
    }
})

map.nodes[63427822] = LoreObject({
    quest = 94389,
    rewards = {
        Achievement({id = 62104, criteria = 111834}),
        Reputation({id = 2699, gain = 250, quest = 94389})
    }
})

map.nodes[60384550] = LoreObject({
    quest = 94397,
    rewards = {
        Achievement({id = 62104, criteria = 111837}),
        Reputation({id = 2699, gain = 250, quest = 94397})
    }
})

map.nodes[50328768] = LoreObject({
    quest = 94394,
    rewards = {
        Achievement({id = 62104, criteria = 111835}),
        Reputation({id = 2699, gain = 250, quest = 94394})
    }
})


map.nodes[39686116] = Telescope({
    quest = 94551,
    achievement = 62291,
    criteria = 111588,
    repfaction = 2699
})
map.nodes[36504430] = Telescope({
    quest = 94552,
    achievement = 62291,
    criteria = 111589,
    repfaction = 2699
})
map.nodes[55466717] = Telescope({
    quest = 94553,
    achievement = 62291,
    criteria = 111590,
    repfaction = 2699
})
map.nodes[41767022] = Telescope({
    quest = 94554,
    achievement = 62291,
    criteria = 111591,
    repfaction = 2699
})
map.nodes[37815497] = Telescope({
    quest = 94555,
    achievement = 62291,
    criteria = 111592,
    repfaction = 2699
})

slr.nodes[41964062] = PT.Alchemy({quest = 89112, id = 238533, parent = map.id})
map.nodes[32794329] = PT.Alchemy({quest = 89118, id = 238539})
slr.nodes[30516899] = PT.Blacksmithing({
    quest = 89181,
    id = 238544,
    parent = map.id
})
map.nodes[35495882] = PT.Enchanting({quest = 89102, id = 238550})
slr.nodes[54135101] = PT.Engineering({
    quest = 89137,
    id = 238560,
    parent = map.id
})
slr.nodes[28933903] = PT.Engineering({
    quest = 89134,
    id = 238557,
    parent = map.id
})
map.nodes[34685697] = PT.Herbalism({quest = 89156, id = 238474})
slr.nodes[60698426] = PT.Inscription({
    quest = 89067,
    id = 238572,
    parent = map.id
})
slr.nodes[30496904] = PT.Jewelcrafting({
    quest = 89123,
    id = 238581,
    parent = map.id
})
slr.nodes[54205104] = PT.Jewelcrafting({
    quest = 89128,
    id = 238586,
    parent = map.id
})
slr.nodes[62765345] = PT.Jewelcrafting({
    quest = 89126,
    id = 238584,
    parent = map.id
})
map.nodes[34725692] = PT.Leatherworking({quest = 89090, id = 238589})
slr.nodes[53745167] = PT.Leatherworking({
    quest = 89093,
    id = 238592,
    parent = map.id
})
slr.nodes[34237605] = PT.Mining({quest = 89150, id = 238602, parent = map.id})
slr.nodes[28733856] = PT.Mining({quest = 89148, id = 238600, parent = map.id})
slr.nodes[54245159] = PT.Mining({quest = 89146, id = 238598, parent = map.id})
slr.nodes[30486907] = PT.Mining({quest = 89144, id = 238596, parent = map.id})
slr.nodes[45504240] = PT.Skinning({quest = 89169, id = 238631, parent = map.id})
slr.nodes[62018352] =
    PT.Tailoring({quest = 89082, id = 238616, parent = map.id})
slr.nodes[61398512] =
    PT.Tailoring({quest = 89083, id = 238617, parent = map.id})


map.nodes[51356271] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110372})}
})

map.nodes[37164996] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110373})}
})

map.nodes[35676109] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110374})}
})

map.nodes[39907098] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110375})}
})

map.nodes[54954554] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110376})}
})

slr.nodes[36224497] = SkyridingGlyph({
    parent = map.id,
    rewards = {Achievement({id = 61583, criteria = 110377})}
})

map.nodes[38917611] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110378})}
})

map.nodes[45305226] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110379})}
})

map.nodes[65087193] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110380})}
})

map.nodes[36053726] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110381})}
})

map.nodes[49278746] = SkyridingGlyph({
    rewards = {Achievement({id = 61583, criteria = 110382})}
})


map.nodes[40803860] = Safari.DevouringRunt({
    pois = {POI({27807270, 33106600, 40245078, 40303720, 40803860})}
})
map.nodes[30406980] = Safari.Voidcrawler({
    pois = {POI({28906590, 30406980, 30606640, 39808370})}
})
map.nodes[31104390] = Safari.Blistercreepling({
    pois = {POI({26005122, 31104390, 48607830, 62806720})}
})
map.nodes[63307370] = Safari.RiftbladeFamiliar({})


local maps = {
    ns.maps[2405]
}

for _, m in pairs(maps) do
    m.groups[#m.groups + 1] = ns.groups.STORMARION_ASSAULT
    m.groups[ns.groups.STORMARION_ASSAULT] = true
end

local STORMARION_ASSAULT = {
    ['stormarion_assault'] = {
        Achievement({id = 61912, criteria = {111329, 111330, 111331, 111332}}),
        Achievement({id = 61913, criteria = {111335, 111334, 111333}}),
        Achievement({id = 61922, criteria = {111379}}),
        Spacer(), Pet({item = 265030, id = 4983}),
        Mount({item = 257180, id = 2767})
    }
}
local STORMARION_ASSAULT_AREA_POIS = {
    [8419] = STORMARION_ASSAULT['stormarion_assault'],
    [8421] = STORMARION_ASSAULT['stormarion_assault'],
    [8422] = STORMARION_ASSAULT['stormarion_assault']
}

ns.hooks.areapoievent.Add(ns.groups.STORMARION_ASSAULT,
    STORMARION_ASSAULT_AREA_POIS)


map.nodes[54646534] = RenownedBeast({
    label = '{npc:247096}',
    quest = 88532,
    rewards = {ns.reward.Item({item = 238529}), ns.reward.Item({item = 238528})},
    requires = ns.requirement.Item(238655)
})

map.nodes[43078268] = RenownedBeast({
    label = '{npc:247101}',
    quest = 88524,
    rewards = {
        ns.reward.Item({item = 238529}), ns.reward.Item({item = 238530}),
        ns.reward.Item({item = 238528})
    },
    requires = ns.requirement.Item(238656)
})
