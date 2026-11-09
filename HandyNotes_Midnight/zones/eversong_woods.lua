local ADDON_NAME, ns = ...

local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local LoreObject = ns.node.LoreObject
local Node = ns.node.Node
local Painting = ns.node.EverPainting
local PT = ns.node.ProfessionTreasures
local Rare = ns.node.Rare
local RuneStone = ns.node.RuneStoneRush
local Safari = ns.node.Safari
local SkyridingGlyph = ns.node.SkyridingGlyph
local Telescope = ns.node.Telescope
local Treasure = ns.node.Treasure
local RenownedBeast = ns.node.RenownedBeast

local Achievement = ns.reward.Achievement
local Decor = ns.reward.Decor
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI


local map = Map({id = 2395, settings = true})
local smc = Map({id = 2393, settings = true})
local iqd = Map({id = 2424, settings = true})


map.nodes[51927380] = Rare({
    id = 246332,
    quest = 91280,
    rewards = {
        Achievement({id = 61507, criteria = 110166}),
        Reputation({id = 2710, gain = 50, quest = 94681}),
        Transmog({item = 264613, type = L['shield']}),
        Transmog({item = 264520, type = L['staff']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})

    },
    pois = {
        Path({51397508, 51527435, 51927380, 52587399, 52807469, 52587536})
    }
})

map.nodes[45057825] = Rare({
    id = 246633,
    quest = 91315,
    rewards = {
        Achievement({id = 61507, criteria = 110167}),
        Reputation({id = 2710, gain = 50, quest = 94682}),
        Transmog({item = 264522, type = L['cloth']}),
        Transmog({item = 264521, type = L['offhand']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[54706018] = Rare({
    id = 240129,
    quest = 92392,
    rewards = {
        Achievement({id = 61507, criteria = 110168}),
        Reputation({id = 2710, gain = 50, quest = 94684}),
        Transmog({item = 264524, type = L['leather']}),
        Transmog({item = 264523, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})

    }
})

map.nodes[37706420] = Rare({
    id = 250582,
    quest = 92366,
    rewards = {
        Achievement({id = 61507, criteria = 110169}),
        Reputation({id = 2710, gain = 50, quest = 94685}),
        Transmog({item = 264560, type = L['mail']}),
        Transmog({item = 264543, type = L['leather']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[62744907] = Rare({
    id = 250719,
    quest = 92391,
    rewards = {
        Achievement({id = 61507, criteria = 110170}),
        Reputation({id = 2710, gain = 50, quest = 94686}),
        Transmog({item = 264573, type = L['plate']}),
        Transmog({item = 264647, type = L['1h_mace']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[36383637] = Rare({
    id = 250683,
    quest = 92389,
    rewards = {
        Achievement({id = 61507, criteria = 110171}),
        Reputation({id = 2710, gain = 50, quest = 94687}),
        Transmog({item = 264629, type = L['2h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[36657718] = Rare({
    id = 250754,
    quest = 92393,
    rewards = {
        Achievement({id = 61507, criteria = 110172}),
        Reputation({id = 2710, gain = 50, quest = 94688}),
        Transmog({item = 264645, type = L['bow']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[40198539] = Rare({
    id = 250876,
    quest = 92409,
    rewards = {
        Achievement({id = 61507, criteria = 110173}),
        Reputation({id = 2710, gain = 50, quest = 94689}),
        Transmog({item = 264546, type = L['leather']}),
        Transmog({item = 264537, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[49058775] = Rare({
    id = 250841,
    quest = 92404,
    rewards = {
        Achievement({id = 61507, criteria = 110174}),
        Reputation({id = 2710, gain = 50, quest = 94690}),
        Transmog({item = 264536, type = L['cloth']}),
        Transmog({item = 264621, type = L['dagger']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})

    }
})

map.nodes[34812098] = Rare({
    id = 250780,
    quest = 92395,
    rewards = {
        Achievement({id = 61507, criteria = 110175}),
        Reputation({id = 2710, gain = 50, quest = 94691}),
        Transmog({item = 264910, type = L['polearm']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[56427760] = Rare({
    id = 250826,
    quest = 92403,
    rewards = {
        Achievement({id = 61507, criteria = 110176}),
        Reputation({id = 2710, gain = 50, quest = 94692}),
        Transmog({item = 264552, type = L['leather']}),
        Transmog({item = 264526, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[59207920] = Rare({
    id = 250806,
    quest = 92399,
    rewards = {
        Achievement({id = 61507, criteria = 110177}),
        Reputation({id = 2710, gain = 50, quest = 94693}),
        Transmog({item = 264575, type = L['plate']}),
        Transmog({item = 264555, type = L['mail']}),

        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[42316891] = Rare({
    id = 255302,
    quest = 93550,
    rewards = {
        Achievement({id = 61507, criteria = 110178}),
        Reputation({id = 2710, gain = 50, quest = 94694}),
        Transmog({item = 264569, type = L['mail']}),
        Transmog({item = 264594, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[51684599] = Rare({
    id = 255329,
    quest = 93555,
    rewards = {
        Achievement({id = 61507, criteria = 110179}),
        Reputation({id = 2710, gain = 50, quest = 94695}),
        Transmog({item = 264584, type = L['plate']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

map.nodes[44993855] = Rare({
    id = 255348,
    quest = 93561,
    rewards = {
        Achievement({id = 61507, criteria = 110180}),
        Reputation({id = 2710, gain = 50, quest = 94696}),
        Transmog({item = 264595, type = L['cloak']}),
        Transmog({item = 264624, type = L['dagger']}),
        Pet({item = 265609, id = 4985}),
        Spacer(), Section(L['shared_drops']), Mount({item = 257156, id = 2762}),
        Mount({item = 257147, id = 2758})
    }
})

iqd.nodes[55712913] = Rare({
    id = 252465,
    quest = 95011,
    rewards = {
        Transmog({item = 267271, type = L['plate']}),
        Transmog({item = 267267, type = L['leather']})
    }
})

iqd.nodes[37093830] = Rare({
    id = 239864,
    quest = 95010,
    rewards = {
        Transmog({item = 267268, type = L['cloth']})
    }
})

smc.nodes[24346928] = Treasure({
    requires = ns.requirement.Item(263870),
    quest = 93967,
    location = L['on_flying_platform'],
    rewards = {
        Achievement({id = 61960, criteria = 111471}),
        Pet({item = 267838, id = 5003})
    },
    parent = map.id
})

map.nodes[38897606] = Treasure({
    requires = {
        ns.requirement.Item(258768),
        ns.requirement.Item(258769),
        ns.requirement.Item(258770)
    },
    quest = 93456,
    note = L['triple_locked_safebox_note'],
    rewards = {Achievement({id = 61960, criteria = 111472})},
    pois = {
        POI({40247582, label = '{item:258770}'}),
        POI({38467346, label = '{item:258769}'}),
        POI({37637480, label = '{item:258768}'})
    }
})

map.nodes[40961945] = Treasure({
    quest = 93544,
    note = L['gift_of_the_phoenix_note'],
    rewards = {
        Achievement({id = 61960, criteria = 111473}),
        Decor({item = 263211})
    }
})

map.nodes[43276949] = Treasure({
    quest = 94747,
    rewards = {
        Achievement({id = 61960, criteria = 111474}),
        Decor({item = 262616})
    }
})

map.nodes[44614554] = Treasure({
    quest = 93908,
    rewards = {Achievement({id = 61960, criteria = 111475})}
})

map.nodes[52344543] = Treasure({
    quest = 93455,
    rewards = {Achievement({id = 61960, criteria = 111476})}
})

map.nodes[60686729] = Treasure({
    quest = 93457,
    rewards = {Achievement({id = 61960, criteria = 111477})}
})

map.nodes[40436089] = Treasure({
    quest = 86645,
    location = L['on_flying_platform'],
    note = L['eversong_woods_stone_vat_of_wine_note'],
    rewards = {
        Achievement({id = 61960, criteria = 111478}),
        Decor({item = 251912})
    }
})

map.nodes[48737544] = Treasure({
    quest = 91358,
    rewards = {
        Achievement({id = 61960, criteria = 111479}),
        Pet({id = 4974})
    }
})

smc.nodes[37805238] = Treasure({
    label = L['incomplete_book_of_sonnets'],
    requires = ns.requirement.Item(265832),
    quest = 94781,
    rewards = {Decor({item = 245282})},
    pois = {
        POI({40748846, label = '{item:265833}'}),
        POI({33289017, label = '{item:265834}'}),
        POI({39818047, label = '{item:265835}'})
    }
})

local EnsorcelledCryptid = Class('EnsorcelledCryptid', Collectible, {
    label = '{npc:273760}',
    note = L['ensorcelled_cryptid_note'],
    icon = 8284165,
    scale = 1.3,
    group = ns.groups.TREASURE,
    rewards = {Pet({item = 282417, id = 5164})}
})

smc.nodes[28764675] = EnsorcelledCryptid()
smc.nodes[51675375] = EnsorcelledCryptid()
smc.nodes[58154206] = EnsorcelledCryptid()

smc.nodes[49117586] = PT.Alchemy({quest = 89115, id = 238536, parent = map.id})
smc.nodes[47755169] = PT.Alchemy({quest = 89117, id = 238538, parent = map.id})
smc.nodes[45054474] = PT.Alchemy({quest = 89111, id = 238532, parent = map.id})
smc.nodes[49176133] = PT.Blacksmithing({
    quest = 89183,
    id = 238546,
    parent = map.id
})
smc.nodes[26986029] = PT.Blacksmithing({
    quest = 89177,
    id = 238540,
    parent = map.id
})
smc.nodes[48547438] = PT.Blacksmithing({
    quest = 89184,
    id = 238547,
    parent = map.id
})
map.nodes[56844077] = PT.Blacksmithing({quest = 89180, id = 238543})
map.nodes[48327578] = PT.Blacksmithing({quest = 89178, id = 238541})
map.nodes[63493260] = PT.Enchanting({quest = 89107, id = 238555})
map.nodes[60755301] = PT.Enchanting({quest = 89103, id = 238551})
map.nodes[40196121] = PT.Enchanting({quest = 89101, id = 238549})
smc.nodes[51307440] = PT.Engineering({
    quest = 89133,
    id = 238556,
    parent = map.id
})
smc.nodes[51205720] = PT.Engineering({
    quest = 89139,
    id = 238562,
    parent = map.id
})
map.nodes[39574579] = PT.Engineering({quest = 89135, id = 238558})
map.nodes[64253046] = PT.Herbalism({quest = 89158, id = 238472})
smc.nodes[49027593] =
    PT.Herbalism({quest = 89160, id = 238470, parent = map.id})
smc.nodes[47655039] = PT.Inscription({
    quest = 89073,
    id = 238578,
    parent = map.id
})
map.nodes[40356123] = PT.Inscription({quest = 89074, id = 238579})
map.nodes[48317555] = PT.Inscription({quest = 89069, id = 238574})
map.nodes[39284543] = PT.Inscription({quest = 89072, id = 238577})
smc.nodes[55444782] = PT.Jewelcrafting({
    quest = 89127,
    id = 238585,
    parent = map.id
})
smc.nodes[50505659] = PT.Jewelcrafting({
    quest = 89122,
    id = 238580,
    parent = map.id
})
map.nodes[56624088] = PT.Jewelcrafting({quest = 89125, id = 238583})
map.nodes[39643882] = PT.Jewelcrafting({quest = 89129, id = 238587})
smc.nodes[28624638] = PT.Jewelcrafting({
    quest = 89124,
    id = 238582,
    parent = map.id
})
smc.nodes[44765626] = PT.Leatherworking({
    quest = 89096,
    id = 238595,
    parent = map.id
})
map.nodes[37984538] = PT.Mining({quest = 89147, id = 238599})
smc.nodes[43135562] = PT.Skinning({quest = 89171, id = 238633, parent = map.id})
map.nodes[48407626] = PT.Skinning({quest = 89173, id = 238635})
smc.nodes[35736122] =
    PT.Tailoring({quest = 89079, id = 238613, parent = map.id})
smc.nodes[31796828] =
    PT.Tailoring({quest = 89084, id = 238618, parent = map.id})
map.nodes[46363487] = PT.Tailoring({quest = 89080, id = 238614})


smc.nodes[48320667] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110335})},
    parent = map.id
})

map.nodes[65203258] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110336})}
})

map.nodes[58921954] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110337})}
})

map.nodes[40005960] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110338})}
})

map.nodes[49474803] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110339})}
})

map.nodes[39454563] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110340})}
})

map.nodes[62616278] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110341})}
})

map.nodes[52466754] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110342})}
})

map.nodes[33436540] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110343})}
})

map.nodes[58435831] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110344})}
})

map.nodes[43204636] = SkyridingGlyph({
    rewards = {Achievement({id = 61576, criteria = 110345})}
})


map.nodes[40411010] = Telescope({
    quest = 94537,
    achievement = 62288,
    criteria = 111574,
    repfaction = 2710
})
map.nodes[50198543] = Telescope({
    quest = 94540,
    achievement = 62288,
    criteria = 111577,
    repfaction = 2710
})
smc.nodes[20227961] = Telescope({
    quest = 94536,
    parent = map.id,
    achievement = 62288,
    criteria = 111573,
    repfaction = 2710
})
map.nodes[54585101] = Telescope({
    quest = 94539,
    achievement = 62288,
    criteria = 111576,
    repfaction = 2710
})
map.nodes[37414789] = Telescope({
    quest = 94538,
    achievement = 62288,
    criteria = 111575,
    repfaction = 2710
})


map.nodes[47958820] = LoreObject({
    quest = 91841,
    rewards = {
        Achievement({id = 62104, criteria = 111828}),
        Reputation({id = 2710, gain = 250, quest = 91841})
    }
})

map.nodes[37601378] = LoreObject({
    quest = 93563,
    rewards = {
        Achievement({id = 62104, criteria = 111829}),
        Reputation({id = 2710, gain = 250, quest = 93563})
    }
})

map.nodes[50524347] = LoreObject({
    quest = 93564,
    rewards = {
        Achievement({id = 62104, criteria = 111830}),
        Reputation({id = 2710, gain = 250, quest = 93564})
    }
})

map.nodes[36057251] = LoreObject({
    quest = 93565,
    rewards = {
        Achievement({id = 62104, criteria = 111831}),
        Reputation({id = 2710, gain = 250, quest = 93565})
    }
})

map.nodes[57815092] = LoreObject({
    quest = 93562,
    rewards = {
        Achievement({id = 62104, criteria = 111832}),
        Reputation({id = 2710, gain = 250, quest = 93562})
    }
})

smc.nodes[38107699] = LoreObject({
    quest = 93570,
    rewards = {
        Achievement({id = 62104, criteria = 111833}),
        Reputation({id = 2710, gain = 250, quest = 93570})
    }
})


map.nodes[53967560] = Painting(111993)
map.nodes[41805634] = Painting(112030)
map.nodes[50764128] = Painting(112031)
map.nodes[55145968] = Painting(112032, L['on_flying_platform'])
map.nodes[46086429] = Painting(112033)
map.nodes[39007822] = Painting(112034)
map.nodes[42626263] = Painting(112035)


map.nodes[47405860] = RuneStone(111480)
map.nodes[38405580] = RuneStone(111481)
map.nodes[61406280] = RuneStone(111482)
map.nodes[41007380] = RuneStone(111483)
map.nodes[40601360] = RuneStone(111484)


map.nodes[39307950] = Safari.VibrantManaling({
    pois = {
        POI({
            39307950, 60303760, 38406090, 53805530, 39207940, 39405660,
            45406820, 43076816, 46145447
        })
    }
})
map.nodes[57604880] = Safari.AmberTreeflitter({
    pois = {
        POI({
            57604880, 39106360, 40804660, 42603880, 50005960, 42703879,
            60864649, 39876690, 46196142, 49975979
        })
    }
})
map.nodes[46103680] = Safari.VioletChick({
    pois = {POI({46103680, 38005780, 60907250, 55407310, 46003640, 55207320})}
})

iqd.nodes[51803150] = Safari.NetherFamiliar({
    pois = {POI({51803150, 49802930, 29002900, 43601560})}
})
iqd.nodes[43303030] = Safari.WrathfulWyrm({pois = {POI({43303030, 49302230})}})


map.nodes[42337962] = RenownedBeast({
    label = '{npc:245688}',
    quest = 88545,
    rewards = {ns.reward.Item({item = 238529}), ns.reward.Item({item = 238528})},
    requires = ns.requirement.Item(238652)
})


map.nodes[62957000] = Node({
    label = '{map:2647}',
    icon = 'portal_bl',
    scale = 2,
    OnClick = function()
        if not InCombatLockdown() then C_Map.OpenWorldMap(2647) end
    end,
    clabel = L['change_map']
})
