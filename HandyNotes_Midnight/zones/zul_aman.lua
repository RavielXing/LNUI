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
local FrogPrincess = ns.node.FrogPrincess
local Songseeker = ns.node.Songseeker
local SpiritpawMarathon = ns.node.SpiritpawMarathon
local GnomeAlone = ns.node.GnomeAlone
local PutAPinInIt = ns.node.PutAPinInIt
local RenownedBeast = ns.node.RenownedBeast

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Item = ns.reward.Item
local Transmog = ns.reward.Transmog
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local Gray = ns.status.Gray

local POI = ns.poi.POI
local Path = ns.poi.Path


local map = Map({id = 2437, settings = true})
local aam = Map({id = 2536, settings = true})


map.nodes[34413305] = Rare({
    id = 242023,
    quest = 89569,
    rewards = {
        Achievement({id = 62122, criteria = 111839}),
        Reputation({id = 2696, gain = 50, quest = 94683}),
        Transmog({item = 264527, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[51801862] = Rare({
    id = 242024,
    quest = 89570,
    rewards = {
        Achievement({id = 62122, criteria = 111840}),
        Reputation({id = 2696, gain = 50, quest = 94697}),
        Transmog({item = 264585, type = L['plate']}),
        Transmog({item = 264617, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[51857291] = Rare({
    id = 242025,
    quest = 89571,
    rewards = {
        Achievement({id = 62122, criteria = 111841}),
        Reputation({id = 2696, gain = 50, quest = 94698}),
        Transmog({item = 264542, type = L['leather']}),
        Transmog({item = 264631, type = L['2h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[28952444] = Rare({
    id = 242028,
    location = L['in_cave'],
    quest = 89575,
    rewards = {
        Achievement({id = 62122, criteria = 111842}),
        Reputation({id = 2696, gain = 50, quest = 94699}),
        Transmog({item = 264557, type = L['mail']}),
        Transmog({item = 264640, type = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[50876514] = Rare({
    id = 245975,
    quest = 91174,
    rewards = {
        Achievement({id = 62122, criteria = 111843}),
        Reputation({id = 2696, gain = 50, quest = 94700}),
        Transmog({item = 264580, type = L['plate']}),
        Transmog({item = 264570, type = L['mail']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[38994997] = Rare({
    id = 247976,
    quest = 91634,
    rewards = {
        Achievement({id = 62122, criteria = 111844}),
        Reputation({id = 2696, gain = 50, quest = 94701}),
        Transmog({item = 264911, type = L['bow']}),
        Transmog({item = 264627, type = L['polearm']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    },
    parent = aam.id
})

map.nodes[30484456] = Rare({
    id = 242031,
    quest = 89578,
    rewards = {
        Achievement({id = 62122, criteria = 111845}),
        Reputation({id = 2696, gain = 50, quest = 94702}),
        Transmog({item = 264554, type = L['leather']}),
        Transmog({item = 264620, type = L['dagger']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[46295113] = Rare({
    id = 242032,
    location = L['in_cave'],
    quest = 89579,
    rewards = {
        Achievement({id = 62122, criteria = 111846}),
        Reputation({id = 2696, gain = 50, quest = 94703}),
        Transmog({item = 264541, type = L['leather']}),
        Transmog({item = 264528, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[47773422] = Rare({
    id = 242033,
    quest = 89580,
    rewards = {
        Achievement({id = 62122, criteria = 111847}),
        Reputation({id = 2696, gain = 50, quest = 94704}),
        Transmog({item = 264648, type = L['1h_mace']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[21307055] = Rare({
    id = 242034,
    quest = 89581,
    rewards = {
        Achievement({id = 62122, criteria = 111848}),
        Reputation({id = 2696, gain = 50, quest = 94705}),
        Transmog({item = 264586, type = L['plate']}),
        Transmog({item = 264564, type = L['mail']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[39592097] = Rare({
    id = 242035,
    location = L['in_cave'],
    quest = 89583,
    rewards = {
        Achievement({id = 62122, criteria = 111849}),
        Reputation({id = 2696, gain = 50, quest = 94706}),
        Transmog({item = 264559, type = L['mail']}),
        Transmog({item = 264638, type = L['warglaive']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[33718897] = Rare({
    id = 242026,
    quest = 89572,
    rewards = {
        Achievement({id = 62122, criteria = 111850}),
        Reputation({id = 2696, gain = 50, quest = 94707}),
        Transmog({item = 264547, type = L['leather']}),
        Transmog({item = 264529, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[47682056] = Rare({
    id = 242027,
    quest = 89573,
    rewards = {
        Achievement({id = 62122, criteria = 111851}),
        Reputation({id = 2696, gain = 50, quest = 94708}),
        Transmog({item = 264618, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[46394339] = RareElite({
    id = 245691,
    quest = 91072,
    rewards = {
        Achievement({id = 62122, criteria = 111852}),
        Reputation({id = 2696, gain = 50, quest = 94709}),
        Transmog({item = 264582, type = L['plate']}),
        Transmog({item = 264525, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})

map.nodes[45294170] = RareElite({
    id = 245692,
    quest = 91073,
    rewards = {
        Achievement({id = 62122, criteria = 111853}),
        Reputation({id = 2696, gain = 50, quest = 94710}),
        Transmog({item = 264593, type = L['cloak']}),
        Transmog({item = 264643, type = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257152, id = 2760}),
        Mount({item = 257200, id = 2775})
    }
})


map.nodes[44724409] = Treasure({
    label = L['abandoned_ritual_skull'],
    icon = 'star_chest_b',
    scale = 1.5,
    requires = ns.requirement.Item(259361, 1000),
    quest = 90794,
    rewards = {
        Mount({item = 257444, id = 2786})
    }
})

map.nodes[46838186] = Treasure({
    quest = 90793,
    rewards = {
        Achievement({id = 62125, criteria = 111855}),
        Reputation({id = 2696, gain = 75, quest = 90793}),
        Mount({item = 257223, id = 2778})
    },
    pois = {
        POI({points = 54772240, label = '{item:259220}'}),
        POI({points = 34543348, label = '{item:259223}'}),
        POI({points = 51578491, label = '{item:259221}'}),
        POI({points = 32698349, label = '{item:259219}'})
    }
})

map.nodes[21897738] = Treasure({
    quest = 93871,
    rewards = {
        Achievement({id = 62125, criteria = 111856}), Item({item = 265362})
    },
    pois = {
        POI({points = 24027566, label = L['sealing_orb'], quest = 93918}),
        POI({points = 26097401, label = L['sealing_orb'], quest = 93919}),
        POI({points = 26098074, label = L['sealing_orb'], quest = 93916}),
        POI({points = 23957895, label = L['sealing_orb'], quest = 93917})
    }
})

map.nodes[20846654] = Treasure({
    quest = 90795,
    rewards = {Achievement({id = 62125, criteria = 111857})}
})

map.nodes[41994779] = Treasure({
    quest = 90796,
    location = L['in_small_cave'],
    rewards = {Achievement({id = 62125, criteria = 111858})}
})

map.nodes[52326599] = Treasure({
    quest = 90797,
    rewards = {Achievement({id = 62125, criteria = 111859})}
})

map.nodes[40483595] = Treasure({
    quest = 90798,
    rewards = {Achievement({id = 62125, criteria = 111860})}
})

map.nodes[42645243] = Treasure({
    quest = 90799,
    rewards = {
        Achievement({id = 62125, criteria = 111861}), Item({item = 255008})
    }
})


map.nodes[40395117] = PT.Alchemy({quest = 89114, id = 238535})
aam.nodes[49102321] = PT.Alchemy({quest = 89116, id = 238537, parent = map.id})
aam.nodes[33086582] = PT.Blacksmithing({
    quest = 89179,
    id = 238542,
    parent = map.id
})
aam.nodes[48712253] = PT.Enchanting({
    quest = 89100,
    id = 238548,
    parent = map.id
})
map.nodes[40415118] = PT.Enchanting({quest = 89106, id = 238554})
aam.nodes[65143476] = PT.Engineering({
    quest = 89138,
    id = 238561,
    parent = map.id
})
map.nodes[34218780] = PT.Engineering({quest = 89140, id = 238563})
map.nodes[41914591] = PT.Herbalism({quest = 89161, id = 238469})
map.nodes[40484935] = PT.Inscription({quest = 89068, id = 238573})
aam.nodes[45294561] = PT.Leatherworking({
    quest = 89092,
    id = 238591,
    parent = map.id
})
map.nodes[33087891] = PT.Leatherworking({quest = 89089, id = 238588})
map.nodes[30758397] = PT.Leatherworking({quest = 89091, id = 238590})
map.nodes[42004653] = PT.Mining({quest = 89145, id = 238597})
aam.nodes[33296591] = PT.Mining({quest = 89149, id = 238601, parent = map.id})
aam.nodes[44904517] = PT.Skinning({quest = 89167, id = 238629, parent = map.id})
map.nodes[33077907] = PT.Skinning({quest = 89172, id = 238634})
map.nodes[40393601] = PT.Skinning({quest = 89170, id = 238632})
map.nodes[40534936] = PT.Tailoring({quest = 89085, id = 238619})


map.nodes[19177064] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110353})}
})

map.nodes[42923436] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110355})}
})

map.nodes[53638039] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110354})}
})

map.nodes[51482357] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110356})}
})

map.nodes[53205448] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110357})}
})

map.nodes[39551977] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110358})}
})

map.nodes[30418478] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110359})}
})

map.nodes[27912860] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110360})}
})

map.nodes[24825483] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110361})},
    parent = {2395, aam.id}
})

map.nodes[46698217] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110362})}
})

map.nodes[42748014] = SkyridingGlyph({
    rewards = {Achievement({id = 61581, criteria = 110363})}
})


map.nodes[30178466] = LoreObject({
    quest = 94632,
    rewards = {
        Achievement({id = 62104, criteria = 111775}),
        Reputation({id = 2696, gain = 250, quest = 94632})
    },
    pois = {ns.poi.Entrance({31258397})}
})

map.nodes[53108211] = LoreObject({
    quest = 94627,
    rewards = {
        Achievement({id = 62104, criteria = 111772}),
        Reputation({id = 2696, gain = 250, quest = 94627})
    }
})

map.nodes[55131762] = LoreObject({
    quest = 94631,
    rewards = {
        Achievement({id = 62104, criteria = 111774}),
        Reputation({id = 2696, gain = 250, quest = 94631})
    }
})

map.nodes[39264472] = LoreObject({
    quest = 94673,
    rewards = {
        Achievement({id = 62104, criteria = 111777}),
        Reputation({id = 2696, gain = 250, quest = 94673})
    }
})

map.nodes[32083165] = LoreObject({
    quest = 94628,
    rewards = {
        Achievement({id = 62104, criteria = 111773}),
        Reputation({id = 2696, gain = 250, quest = 94628})
    }
})

map.nodes[52923212] = LoreObject({
    quest = 94674,
    rewards = {
        Achievement({id = 62104, criteria = 111778}),
        Reputation({id = 2696, gain = 250, quest = 94674})
    }
})


map.nodes[27797001] = Telescope({
    quest = 94541,
    achievement = 62289,
    criteria = 111578,
    repfaction = 2696
})
map.nodes[53018202] = Telescope({
    quest = 94542,
    achievement = 62289,
    criteria = 111579,
    repfaction = 2696
})
map.nodes[57692123] = Telescope({
    quest = 94543,
    achievement = 62289,
    criteria = 111580,
    repfaction = 2696
})
map.nodes[24635830] = Telescope({
    quest = 94544,
    achievement = 62289,
    criteria = 111581,
    repfaction = 2696
})
map.nodes[41854163] = Telescope({
    quest = 94545,
    achievement = 62289,
    criteria = 111582,
    repfaction = 2696
})


map.nodes[31702263] = FrogPrincess({
    rewards = {Achievement({id = 62201, criteria = 112041})}
})
map.nodes[68281931] = FrogPrincess({
    rewards = {Achievement({id = 62201, criteria = 112445})}
})
aam.nodes[27534005] = FrogPrincess({
    rewards = {Achievement({id = 62201, criteria = 112446})},
    parent = map.id
})
map.nodes[53945956] = FrogPrincess({
    rewards = {Achievement({id = 62201, criteria = 112447})}
})
map.nodes[29817915] = FrogPrincess({
    rewards = {Achievement({id = 62201, criteria = 112448})}
})


map.nodes[52687933] = Songseeker({
    rewards = {Achievement({id = 61455, criteria = 109749})}
})

map.nodes[47338191] = Songseeker({
    rewards = {Achievement({id = 61455, criteria = 109750})}
})

map.nodes[33194347] = Songseeker({
    rewards = {Achievement({id = 61455, criteria = 109751})},
    pois = {
        Path({
            31533814, 32063855, 32553899, 33013949, 33194013, 33144080,
            33164147, 33144214, 33154281, 33194347, 32954410, 32604467,
            32254524, 31954584, 31714646, 31624653
        })
    }
})

map.nodes[39175638] = Songseeker({
    rewards = {Achievement({id = 61455, criteria = 109752})}
})

map.nodes[55201810] = Songseeker({
    location = L['songseeker_ikaja_note'],
    rewards = {Achievement({id = 61455, criteria = 109753})}
})


map.nodes[32292240] = SpiritpawMarathon({
    label = '{achievement:62202}',
    note = L['spiritpaw_marathon_note'],
    rewards = {
        Achievement({id = 62202, criteria = 112895, oneline = true})
    },
    pois = {
        POI({points = 51523279, color = 'Pink'})
    }
})


map.nodes[54873241] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112039})
    }
})

map.nodes[54322060] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112846})
    }
})

map.nodes[45906600] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112847})
    }
})

map.nodes[46374135] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112845})
    }
})

map.nodes[35692520] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112844})
    }
})

map.nodes[34791716] = GnomeAlone({
    rewards = {
        Achievement({id = 62200, criteria = 112848})
    }
})


map.nodes[59247109] = PutAPinInIt({
    label = '{npc:258933}',
    quest = 95005,
    rewards = {
        Achievement({id = 62199, criteria = 112038})
    },
    rlabel = Gray('1/3')
})

map.nodes[38662378] = PutAPinInIt({
    label = '{npc:258884}',
    quest = 95045,
    questDeps = 95005,
    note = L['kalika_note'],
    pois = {POI({points = 38682391})},
    rlabel = Gray('2/3')
})

map.nodes[37809011] = PutAPinInIt({
    quest = 95046,
    questDeps = 95045,
    rewards = {
        Achievement({id = 62199, criteria = 112444})
    },
    rlabel = Gray('3/3')
})


map.nodes[49608160] = Safari.AkilFledgling({
    pois = {POI({49608160, 47207570, 56207050, 52808060, 47838752})}
})
map.nodes[41304860] = Safari.EbonSnapling({pois = {POI({41304860, 32704560})}})
map.nodes[37606460] = Safari.GloomToad({
    pois = {
        POI({
            37606460, 43405720, 29302940, 45307310, 29004180, 37406480,
            45207300, 46575321, 38027922, 42166276
        })
    }
})
map.nodes[50405760] = Safari.StripedSnakebiter({
    pois = {POI({50405760, 51506720, 48104690, 48704970, 42166276})}
})
map.nodes[48602360] = Safari.DragonhawkMosswing({
    pois = {POI({48602360, 50802150, 50502480, 51802880})}
})
map.nodes[42205450] = Safari.Pangolil({pois = {POI({42205450, 38695442})}})
map.nodes[44903540] = Safari.SwampBiter({
    pois = {POI({44903540, 46803590, 51406510, 51406480, 47474984})}
})


map.nodes[47555372] = RenownedBeast({
    label = '{npc:245699}',
    quest = 88526,
    note = L['silverscale_note'],
    rewards = {ns.reward.Item({item = 238528})},
    requires = ns.requirement.Item(238653)
})
