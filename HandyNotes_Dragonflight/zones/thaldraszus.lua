local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local NPC = ns.node.NPC
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local Treasure = ns.node.Treasure
local Vendor = ns.node.Vendor

local AncientStone = ns.node.AncientStone
local Disturbeddirt = ns.node.Disturbeddirt
local Dragonglyph = ns.node.Dragonglyph
local ElementalStorm = ns.node.ElementalStorm
local ElusiveCreature = ns.node.ElusiveCreature
local Flag = ns.node.Flag
local Fragment = ns.node.Fragment
local GrandHunt = ns.node.GrandHunt
local LegendaryCharacter = ns.node.LegendaryCharacter
local MagicBoundChest = ns.node.MagicBoundChest
local PM = ns.node.ProfessionMasters
local PrettyNeat = ns.node.PrettyNeat
local PT = ns.node.ProfessionTreasures
local RareElite = ns.node.RareElite
local RichSoil = ns.node.RichSoil
local Safari = ns.node.Safari
local Scoutpack = ns.node.Scoutpack
local SignalTransmitter = ns.node.SignalTransmitter
local Squirrel = ns.node.Squirrel
local TuskarrTacklebox = ns.node.TuskarrTacklebox
local WarSupply = ns.node.WarSupply

local Achievement = ns.reward.Achievement
local Appearance = ns.reward.Appearance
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

local QuestStatus = ns.tooltip.QuestStatus

local DC = ns.DRAGON_CUSTOMIZATIONS


local map = Map({id = 2025, settings = true})
local val = Map({id = 2112, settings = false}) 
local tpf = Map({id = 2085, settings = false, secret = true}) 


map.nodes[59075874] = RareElite({
    id = 193664,
    vignette = 5236,
    quest = 74055,
    note = L['ancient_protector_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56158}),
        DC.WindborneVelocidrake.SpikedBack, DC.HighlandDrake.StripedPattern,
        DC.HighlandDrake.CrestedBrow, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200758, slot = L['plate']}), 
        Transmog({item = 200138, slot = L['polearm']}), 
        Transmog({item = 200299, slot = L['1h_sword']}), 
        Transmog({item = 200303, slot = L['staff']}) 
    },
    pois = {POI({60755543, 60736211, 59225648, 59266104})} 
}) 

map.nodes[61636958] = RareElite({
    id = 193220,
    vignette = 5193,
    quest = 73987,
    interval = ns.Intervals.Interval14h({id = 25}),
    rewards = {
        Achievement({id = 16679, criteria = 56149}),
        Transmog({item = 200147, slot = L['cloth']}), 
        DC.WindborneVelocidrake.SpikedBack, DC.HighlandDrake.StripedPattern,
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200758, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200138, slot = L['polearm']}), 
        Transmog({item = 200232, slot = L['warglaive']}) 
    }
}) 

map.nodes[40807465] = Rare({
    id = 193243,
    quest = 72834,
    rewards = {
        DC.RenewedProtoDrake.ClubTail, DC.CliffsideWylderdrake.HeavyHorns,
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200682, slot = L['plate']}), 
        Transmog({item = 200228, slot = L['mail']}), 
        Transmog({item = 200165, slot = L['shield']}) 
    },
    pois = {
        Path({
            40807465, 38667537, 37447542, 36727565, 36507640, 37237792,
            38137912, 38707939, 39277942, 39567930, 39687884, 39507767,
            39477697, 39667648, 39947653, 40107680, 40497778, 40237878,
            40037911, 39747932, 39367896, 39147837, 39097697, 39747530,
            40387463, 40807465
        })
    }
}) 

map.nodes[59807060] = Rare({
    id = 205865,
    quest = 76170,
    rewards = {
        Transmog({item = 208168, slot = L['1h_sword']}), 
        Transmog({item = 208172, slot = L['staff']}), 
        Transmog({item = 208170, slot = L['2h_axe']}) 
    }
}) 

map.nodes[44886910] = RareElite({
    id = 193658,
    vignette = 5235,
    quest = 74060,
    location = L['in_cave'],
    note = L['corrupted_proto_dragon_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56156}),
        Transmog({item = 200166, slot = L['offhand']}), 
        Transmog({item = 200233, slot = L['1h_sword']}), 
        DC.CliffsideWylderdrake.ManedJaw, DC.HighlandDrake.CoiledHorns,
        DC.RenewedProtoDrake.HeavyHorns, DC.WindborneVelocidrake.ClusterHorns,
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200313, slot = L['cloak']}), 
        Transmog({item = 200293, slot = L['warglaive']}), 
        Toy({item = 200198}) 
    },
    pois = {POI({44616780})} 
}) 

map.nodes[45458518] = RareElite({
    id = 193663,
    vignette = 5237,
    quest = 74061,
    rewards = {
        Achievement({id = 16679, criteria = 56154}),
        Transmog({item = 200298, slot = L['plate']}), 
        DC.CliffsideWylderdrake.BlackHorns, DC.WindborneVelocidrake.ClubTail,
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200683, slot = L['plate']}), 
        Transmog({item = 200244, slot = L['leather']}), 
        Transmog({item = 200246, slot = L['staff']}) 
    }
}) 

map.nodes[47675115] = RareElite({
    id = 193234,
    vignette = 5198,
    quest = 73990,
    interval = ns.Intervals.Interval14h({id = 6}),
    rewards = {
        Achievement({id = 16446, criteria = 55398, note = L['pretty_neat_note']}),
        Achievement({id = 16679, criteria = 56147}),
        DC.HighlandDrake.ToothyMouth, DC.RenewedProtoDrake.ImpalerHorns,
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200133, slot = L['fist']}), 
        Transmog({item = 200247, slot = L['1h_mace']}), 
        Transmog({item = 200252, slot = L['gun']}) 
    }
}) 

map.nodes[53374092] = Rare({
    id = 193125,
    vignette = nil,
    quest = 73878,
    rewards = {
        Achievement({id = 16679, criteria = 56138}),
        Transmog({item = 200436, slot = L['mail']}), 
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[59128380] = Rare({
    id = 193126,
    vignette = nil,
    quest = 73881,
    rewards = {
        Achievement({id = 16679, criteria = 56135}),
        DC.CliffsideWylderdrake.NarrowStripesPattern,
        DC.HighlandDrake.StagHorns, DC.RenewedProtoDrake.ImpalerHorns,
        DC.HighlandDrake.ToothyMouth, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200202, slot = L['mail']}), 
        Transmog({item = 200126, slot = L['cloak']}), 
        Transmog({item = 200133, slot = L['fist']}), 
        Transmog({item = 200247, slot = L['1h_mace']}), 
        Transmog({item = 200252, slot = L['gun']}), 
        Toy({item = 200148}) 
    },
    pois = {
        Path({
            61268044, 61068044, 60758085, 60478099, 60078084, 59978045,
            59268031, 59178048, 58718021, 58408056, 58408127, 57878120,
            57568198, 57648326, 58338437, 58738449, 59438425, 60118349,
            60028315, 60038298, 60598289, 60928214, 61058151, 61708119,
            61628055, 61158042, 60778077, 60478100
        })
    }
}) 

map.nodes[62298177] = Rare({
    id = 193241,
    vignette = 5203,
    quest = 74066,
    note = L['lord_epochbrgl_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56157}),
        Transmog({item = 200185, slot = L['leather']}), 
        DC.CliffsideWylderdrake.NarrowStripesPattern,
        DC.HighlandDrake.StagHorns, DC.CliffsideWylderdrake.FinnedNeck,
        DC.WindborneVelocidrake.LargeHeadFin, Spacer(),
        Section(L['shared_drops']), Transmog({item = 200202, slot = L['mail']}), 
        Transmog({item = 200435, slot = L['cloth']}), 
        Transmog({item = 200126, slot = L['cloak']}), 
        Transmog({item = 200151, slot = L['1h_sword']}), 
        Toy({item = 200148}) 
    },
    pois = {POI({61708120})} 
}) 

map.nodes[52895903] = RareElite({
    id = 193246,
    vignette = 5204,
    quest = 74013,
    interval = ns.Intervals.Interval14h({id = 12}),
    rewards = {
        Achievement({id = 16679, criteria = 56141}),
        Transmog({item = 200257, slot = L['2h_mace']}), 
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}) 
    }
}) 

map.nodes[59806100] = RareElite({
    id = 193688,
    vignette = 5248,
    quest = 74020,
    rewards = {
        Achievement({id = 16679, criteria = 56140}),
        Transmog({item = 200146, slot = L['1h_mace']}), 
        Pet({item = 200263, id = 3310}), 
        DC.HighlandDrake.CrestedBrow, DC.HighlandDrake.StripedPattern,
        DC.WindborneVelocidrake.SpikedBack, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200758, slot = L['plate']}), 
        Transmog({item = 200138, slot = L['polearm']}), 
        Transmog({item = 200299, slot = L['1h_sword']}), 
        Transmog({item = 200303, slot = L['staff']}) 
    }
}) 

map.nodes[57218420] = RareElite({
    id = 193210,
    vignette = 5192,
    quest = 74021,
    interval = ns.Intervals.Interval14h({id = 0}),
    rewards = {
        Achievement({id = 16679, criteria = 56142}),
        DC.CliffsideWylderdrake.NarrowStripesPattern,
        DC.HighlandDrake.StagHorns, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200202, slot = L['mail']}), 
        Transmog({item = 200126, slot = L['cloak']}), 
        Toy({item = 200148}) 
    }
}) 

map.nodes[37967903] = Rare({
    id = 193130,
    vignette = 5479,
    quest = 73889,
    rewards = {
        Achievement({id = 16679, criteria = 56137}), 
        DC.CliffsideWylderdrake.HeadMane, DC.HighlandDrake.ManedHead, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[50404840] = Rare({
    id = 193143,
    vignette = 5180,
    quest = 73892,
    rewards = {
        Achievement({id = 16679, criteria = 56133}), 
        DC.CliffsideWylderdrake.HeavyHorns, DC.RenewedProtoDrake.ClubTail,
        DC.CliffsideWylderdrake.HeadMane, DC.HighlandDrake.ManedHead, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200682, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200165, slot = L['shield']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}) 
    },
    pois = {
        Path({
            53264403, 53344332, 52894297, 52414382, 51544449, 50594557, 50105027
        })
    }
}) 

map.nodes[40087014] = RareElite({
    id = 193240,
    vignette = 5201,
    quest = 74024,
    interval = ns.Intervals.Interval14h({id = 4}),
    rewards = {
        Achievement({id = 16679, criteria = 56148}), DC.HighlandDrake.ManedHead,
        DC.CliffsideWylderdrake.HeadMane, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200212, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200137, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[50005180] = RareElite({
    id = 193666,
    vignette = 5238,
    quest = 74025,
    interval = ns.Intervals.Interval14h({id = 10}),
    rewards = {
        Achievement({id = 16679, criteria = 56151}), DC.HighlandDrake.ManedHead,
        DC.CliffsideWylderdrake.HeadMane, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200137, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}) 
    }
}) 

map.nodes[37607780] = RareElite({
    id = 193176,
    vignette = 5185,
    quest = 74029,
    interval = ns.Intervals.Interval14h({id = 18}),
    location = L['in_cave'],
    rewards = {
        Achievement({id = 16679, criteria = 56150}),
        DC.CliffsideWylderdrake.NarrowStripesPattern,
        DC.HighlandDrake.StagHorns, DC.RenewedProtoDrake.PurpleHair,
        DC.WindborneVelocidrake.SweptHorns, Spacer(),
        Section(L['shared_drops']), Transmog({item = 200202, slot = L['mail']}), 
        Transmog({item = 200314, slot = L['cloth']}), 
        Transmog({item = 200126, slot = L['cloak']}), 
        Transmog({item = 200306, slot = L['cloak']}), 
        Toy({item = 200148}) 
    },
    pois = {POI({38507640})} 
}) 

map.nodes[47207895] = RareElite({
    id = 193258,
    vignette = 5207,
    quest = 74035,
    interval = ns.Intervals.Interval14h({id = 21}),
    rewards = {
        Achievement({id = 16679, criteria = 56144}),
        Transmog({item = 200139, slot = L['bow']}), 
        DC.RenewedProtoDrake.PurpleHair, DC.WindborneVelocidrake.SweptHorns,
        DC.WindborneVelocidrake.FeatheryHead
    },
    pois = {
        Path({
            48897782, 48557735, 48407739, 47977782, 47177827, 47307994,
            47998002, 48277973, 49507949, 49947917
        })
    }
}) 

map.nodes[38466826] = Rare({
    id = 191305,
    vignette = 5439,
    quest = 74085,
    note = L['the_great_shellkhan_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56155}), 
        Achievement({id = 16622}), 
        Toy({item = 200999}), 
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[46267317] = Rare({
    id = 183984,
    vignette = 4958,
    quest = 74086,
    location = L['in_cave'],
    note = L['weeping_vilomah_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56153}),
        Transmog({item = 200214, slot = L['mail']}), 
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}) 
    },
    pois = {POI({47547180})} 
}) 

map.nodes[35027001] = RareElite({
    id = 193146,
    vignette = 5431,
    quest = 74036,
    interval = ns.Intervals.Interval14h({id = 15}),
    location = L['in_cave'],
    rewards = {
        Achievement({id = 16679, criteria = 56146}),
        Transmog({item = 200291, slot = L['leather']}), 
        DC.CliffsideWylderdrake.ShortHorns
    },
    pois = {POI({34896938})} 
}) 

map.nodes[47884976] = Rare({
    id = 193161,
    vignette = 5177,
    quest = 74089,
    note = L['woofang_note'],
    rewards = {
        Achievement({id = 16679, criteria = 56152}), DC.HighlandDrake.ManedHead,
        DC.CliffsideWylderdrake.HeadMane, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}) 
    }
}) 

map.nodes[57366540] = RareElite({
    id = 197411,
    vignette = nil,
    quest = 74057,
    label = L['large_lunker_sighting'],
    note = L['large_lunker_sighting_note'],
    rewards = {
        Achievement({id = 16678, criteria = 56130}),
        DC.HighlandDrake.FinnedBack, DC.CliffsideWylderdrake.FinnedCheek,
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200187, slot = L['staff']}), 
        Transmog({item = 200245, slot = L['2h_mace']}), 
        Item({item = 200086}) 
    }
}) 



map.nodes[55647727] = Rare({
    id = 193229,
    vignette = 5196,
    quest = 72814,
    rewards = {
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[36757287] = Rare({
    id = 193273,
    vignette = 5437,
    quest = 72842,
    rewards = {
        Achievement({id = 16446, criteria = 55399, note = L['pretty_neat_note']}),
        DC.HighlandDrake.ManedHead, DC.CliffsideWylderdrake.HeadMane, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200195, slot = L['plate']}), 
        Transmog({item = 200186, slot = L['mail']}), 
        Transmog({item = 200174, slot = L['leather']}), 
        Transmog({item = 200442, slot = L['leather']}), 
        Transmog({item = 200193, slot = L['cloth']}), 
        Transmog({item = 200131, slot = L['dagger']}), 
        Transmog({item = 200232, slot = L['warglaive']}), 
        Toy({item = 200249}) 
    }
}) 

map.nodes[36798556] = Rare({
    id = 193668,
    vignette = 5239,
    quest = 72813,
    rewards = {
        Transmog({item = 200182, slot = L['cloak']}), 
        DC.WindborneVelocidrake.ClusterHorns, DC.RenewedProtoDrake.ImpalerHorns,
        DC.HighlandDrake.ToothyMouth, DC.RenewedProtoDrake.HeavyHorns, Spacer(),
        Section(L['shared_drops']), Transmog({item = 200133, slot = L['fist']}), 
        Transmog({item = 200247, slot = L['1h_mace']}), 
        Transmog({item = 200252, slot = L['gun']}), 
        Toy({item = 200198}) 
    }
}) 



tpf.nodes[48421722] = RareElite({
    id = 201562,
    vignette = 5567,
    quest = 74556,
    rewards = {
        Transmog({item = 203669, slot = L['leather']}), 
        Transmog({item = 200242, slot = L['polearm']}), 
        Transmog({item = 200241, slot = L['1h_axe']}), 
        DC.WindborneVelocidrake.FeatheryHead
    }
}) 

tpf.nodes[61813142] = RareElite({
    id = 201542,
    vignette = 5565,
    quest = 74558,
    rewards = {
        Transmog({item = 203667, slot = L['cloth']}), 
        DC.CliffsideWylderdrake.SweptHorns, DC.HighlandDrake.Ears
    }
}) 

tpf.nodes[53536521] = RareElite({
    id = 201543,
    vignette = 5566,
    quest = 74554,
    rewards = {
        DC.HighlandDrake.FinnedBack, DC.CliffsideWylderdrake.FinnedCheek,
        Transmog({item = 201447, slot = L['1h_sword']}), 
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200187, slot = L['staff']}), 
        Transmog({item = 200245, slot = L['2h_mace']}), 
        Transmog({item = 200135, slot = L['2h_sword']}) 
    }
}) 

tpf.nodes[46884248] = RareElite({
    id = 201545,
    vignette = 5568,
    quest = 74553,
    rewards = {
        Transmog({item = 203668, slot = L['mail']}), 
        DC.RenewedProtoDrake.HeavyHorns, DC.WindborneVelocidrake.ClusterHorns,
        DC.CliffsideWylderdrake.BlackHorns, DC.WindborneVelocidrake.ClubTail,
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 200292, slot = L['plate']}), 
        Transmog({item = 200199, slot = L['mail']}) 
    }
}) 

map.nodes[59766226] = RareElite({
    id = 201550,
    vignette = {5563, 5880},
    quest = 74565,
    rewards = {
        DC.HighlandDrake.CrestedBrow, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200303, slot = L['staff']}), 
        Transmog({item = 200299, slot = L['1h_sword']}) 
    }
}) 

map.nodes[59525659] = RareElite({
    id = 201552,
    vignette = {5562, 5881},
    quest = 74566,
    rewards = {
        Transmog({item = 203665, slot = L['mail']}), 
        DC.HighlandDrake.CrestedBrow, Spacer(), Section(L['shared_drops']),
        Transmog({item = 200303, slot = L['staff']}), 
        Transmog({item = 200299, slot = L['1h_sword']}) 
    }
}) 

map.nodes[61736079] = RareElite({
    id = 201549,
    vignette = {5564, 5879},
    quest = 74561,
    rewards = {
        Transmog({item = 203666, slot = L['leather']}), 
        DC.RenewedProtoDrake.SnubSnout, DC.HighlandDrake.TanHorns, Spacer(),
        Section(L['shared_drops']),
        Transmog({item = 200267, slot = L['plate']}), 
        Transmog({item = 200259, slot = L['shield']}) 
    }
}) 

map.nodes[49436289] = Treasure({
    quest = 70611,
    note = L['acorn_harvester_note'],
    rewards = {
        Achievement({id = 16301, criteria = 54815}), 
        Pet({item = 193066, id = 3275}) 
    }
}) 

map.nodes[52607673] = Treasure({
    quest = 70408,
    note = L['gem_cluster_note'],
    requires = {
        ns.requirement.Reputation(2507, 21, true), 
        ns.requirement.Quest(70833), 
        ns.requirement.Quest(70407, '{item:198852}') 
    },
    rewards = {
        Achievement({id = 16301, criteria = 54812}), 
        Item({item = 200863}) 
    }
}) 

map.nodes[33967695] = Treasure({
    quest = 70607,
    note = L['cracked_hourglass_note'],
    requires = {
        ns.requirement.Quest(72709), 
        ns.requirement.Quest(70537, '{item:199068}') 
    },
    rewards = {
        Achievement({id = 16301, criteria = 54810}), 
        Item({item = 169951, count = 3}) 
    }
}) 

map.nodes[60244164] = Treasure({
    quest = 70609,
    rewards = {
        Achievement({id = 16301, criteria = 54813}), 
        Item({item = 203206}) 
    }
}) 

map.nodes[58168007] = Treasure({
    quest = 70608,
    note = L['sandy_wooden_duck_note'],
    requires = ns.requirement.Quest(70538, '{item:199069}'), 
    rewards = {
        Achievement({id = 16301, criteria = 54811}), 
        Item({item = 200827, count = 5}) 
    },
    pois = {POI({54937543})} 
}) 

map.nodes[64851655] = Treasure({
    quest = 70610,
    location = L['in_cave'],
    rewards = {
        Achievement({id = 16301, criteria = 54814}), Item({item = 193036}) 
    }
}) 


map.nodes[52458361] = Treasure({
    quest = 72355,
    label = '{npc:198604}',
    location = L['in_cave'],
    requires = ns.requirement.Profession(186), 
    rewards = {
        Pet({item = 201463, id = 3415}) 
    }
}) 

val.nodes[09535629] = Treasure({
    quest = 70731,
    label = '{item:197769}',
    note = L['tasty_hatchling_treat_note'],
    parent = map.id,
    rewards = {
        Recipe({item = 198106, profession = 185}) 
    }
}) 


tpf.nodes[28002590] = ns.node.ElementalChest({
    quest = 71995,
    parent = map.id,
    label = L['chest_of_the_elements'],
    location = L['in_cave'],
    rewards = {
        Item({item = 192055}), 
        Item({item = 199906}), 
        Transmog({item = 201443, slot = L['shield']}), 
        Transmog({item = 201444, slot = L['1h_sword']}) 
    },
    pois = {POI({29282604})} 
}) 


map.nodes[42708120] = ns.node.DracthyrSupplyChest()
map.nodes[42808040] = ns.node.DracthyrSupplyChest()
map.nodes[43405150] = ns.node.DracthyrSupplyChest()
map.nodes[43807770] = ns.node.DracthyrSupplyChest()
map.nodes[44408150] = ns.node.DracthyrSupplyChest()
map.nodes[44607730] = ns.node.DracthyrSupplyChest()
map.nodes[44805170] = ns.node.DracthyrSupplyChest()
map.nodes[45007870] = ns.node.DracthyrSupplyChest()
map.nodes[45305520] = ns.node.DracthyrSupplyChest()
map.nodes[45705750] = ns.node.DracthyrSupplyChest()
map.nodes[46205190] = ns.node.DracthyrSupplyChest()
map.nodes[47408040] = ns.node.DracthyrSupplyChest()
map.nodes[48407650] = ns.node.DracthyrSupplyChest()
map.nodes[50108070] = ns.node.DracthyrSupplyChest()
map.nodes[55206730] = ns.node.DracthyrSupplyChest()
map.nodes[55606930] = ns.node.DracthyrSupplyChest()
map.nodes[56007140] = ns.node.DracthyrSupplyChest()
map.nodes[57406630] = ns.node.DracthyrSupplyChest()
map.nodes[57506640] = ns.node.DracthyrSupplyChest()
map.nodes[58206750] = ns.node.DracthyrSupplyChest()
map.nodes[61201730] = ns.node.DracthyrSupplyChest()
map.nodes[61901250] = ns.node.DracthyrSupplyChest()
map.nodes[65101310] = ns.node.DracthyrSupplyChest()


map.nodes[35608530] = ns.node.SimmeringChest()
map.nodes[38908510] = ns.node.SimmeringChest()
map.nodes[39908480] = ns.node.SimmeringChest()
map.nodes[46906030] = ns.node.SimmeringChest()
map.nodes[48905840] = ns.node.SimmeringChest()
map.nodes[48905850] = ns.node.SimmeringChest()
map.nodes[51406090] = ns.node.SimmeringChest()


local TitanChest = Class('TitanChest', ns.node.Node, {
    label = L['titan_chest'],
    icon = 'chest_pk',
    group = ns.groups.TITAN_CHEST,
    rewards = {
        Item({item = 191784}), 
        Transmog({item = 201048, slot = L['cloth']}), 
        Transmog({item = 201049, slot = L['cloth']}), 
        Transmog({item = 201050, slot = L['cloth']}), 
        Transmog({item = 201051, slot = L['cloth']}), 
        Transmog({item = 201052, slot = L['cloth']}), 
        Transmog({item = 201053, slot = L['cloth']}), 
        Transmog({item = 201054, slot = L['cloak']}), 
        Transmog({item = 201056, slot = L['cloth']}), 
        Transmog({item = 201455, slot = L['2h_sword']}), 
        Transmog({item = 201456, slot = L['gun']}), 
        Transmog({item = 201457, slot = L['offhand']}), 
        Transmog({item = 201458, slot = L['shield']}), 
        Transmog({item = 201459, slot = L['1h_sword']}), 
        Transmog({item = 201460, slot = L['2h_mace']}), 
        Transmog({item = 201461, slot = L['staff']}), 
        Item({item = 199061, quest = 70527}), 
        Item({item = 199066, quest = 70535}), 
        Item({item = 199068, quest = 70537}), 
        Item({item = 192055}), 
        Item({item = 199906}), 
        Currency({id = 2003}) 
    }
}) 

map.nodes[34107310] = TitanChest()
map.nodes[34306600] = TitanChest()
map.nodes[34706700] = TitanChest()
map.nodes[35807540] = TitanChest()
map.nodes[35906730] = TitanChest()
map.nodes[37705110] = TitanChest()
map.nodes[37706980] = TitanChest()
map.nodes[38105300] = TitanChest()
map.nodes[38705340] = TitanChest()
map.nodes[38804480] = TitanChest()
map.nodes[38904610] = TitanChest()
map.nodes[41204520] = TitanChest()
map.nodes[46007210] = TitanChest()
map.nodes[48306900] = TitanChest()
map.nodes[48807530] = TitanChest()
map.nodes[48907100] = TitanChest()
map.nodes[49707590] = TitanChest()
map.nodes[51107470] = TitanChest()
map.nodes[57108080] = TitanChest()
map.nodes[57108240] = TitanChest()
map.nodes[57606450] = TitanChest()
map.nodes[57708050] = TitanChest()
map.nodes[59305670] = TitanChest()
map.nodes[59905590] = TitanChest()
map.nodes[60005470] = TitanChest()
map.nodes[60606220] = TitanChest()
map.nodes[61906180] = TitanChest()


map.nodes[54006140] = ns.node.FrostboundChest()
map.nodes[55206290] = ns.node.FrostboundChest()
map.nodes[56206450] = ns.node.FrostboundChest()


map.nodes[37337483] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[41974893] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[43806980] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[49405770] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[50105870] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[53903600] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[57385384] = WarSupply({fgroup = 'supply_thaldraszus'}) 
map.nodes[59606171] = WarSupply({fgroup = 'supply_thaldraszus'}) 
map.nodes[61903070] = WarSupply({fgroup = 'supply_thaldraszus'})
map.nodes[64605970] = WarSupply({fgroup = 'supply_thaldraszus'})


map.nodes[39467359] = PetBattle({
    id = 197336,
    rewards = {
        Achievement({id = 16464, criteria = 55490}), 
        ns.reward.Spacer(),
        Achievement({id = 16501, criteria = 3, oneline = true}), 
        Achievement({id = 16503, criteria = 3, oneline = true}), 
        Achievement({id = 16504, criteria = 3, oneline = true}), 
        Achievement({id = 16505, criteria = 3, oneline = true}), 
        Achievement({id = 16506, criteria = 3, oneline = true}), 
        Achievement({id = 16507, criteria = 3, oneline = true}), 
        Achievement({id = 16508, criteria = 3, oneline = true}), 
        Achievement({id = 16509, criteria = 3, oneline = true}), 
        Achievement({id = 16510, criteria = 3, oneline = true}), 
        Achievement({id = 16511, criteria = 3, oneline = true}) 
    }
}) 

map.nodes[56274924] = PetBattle({
    id = 197350,
    rewards = {
        Achievement({id = 16464, criteria = 55493}), 
        ns.reward.Spacer(),
        Achievement({id = 16501, criteria = 6, oneline = true}), 
        Achievement({id = 16503, criteria = 6, oneline = true}), 
        Achievement({id = 16504, criteria = 6, oneline = true}), 
        Achievement({id = 16505, criteria = 6, oneline = true}), 
        Achievement({id = 16506, criteria = 6, oneline = true}), 
        Achievement({id = 16507, criteria = 6, oneline = true}), 
        Achievement({id = 16508, criteria = 6, oneline = true}), 
        Achievement({id = 16509, criteria = 6, oneline = true}), 
        Achievement({id = 16510, criteria = 6, oneline = true}), 
        Achievement({id = 16511, criteria = 6, oneline = true}) 
    }
}) 

map.nodes[60645974] = PetBattle({
    id = 202452,
    rewards = {
        Achievement({id = 17406, criteria = 58215}) 
    }
}) 

map.nodes[55974053] = PetBattle({
    id = 202458,
    rewards = {
        Achievement({id = 17406, criteria = 58219}) 
    }
}) 


map.nodes[52208050] = PT.Blacksmithing({
    id = 201006,
    quest = 70311,
    level = 25,
    note = L['pt_smith_draconic_flux_note']
}) 

map.nodes[55203050] = PT.Alchemy({
    id = 203471,
    quest = 70278,
    level = 25,
    note = L['pt_alch_tasty_candy_note']
}) 

map.nodes[56104090] = PT.Inscription({
    id = 201015,
    quest = 70287,
    level = 25,
    note = L['pt_script_counterfeit_darkmoon_deck_note']
}) 

map.nodes[56304120] = PT.Inscription({
    id = 198659,
    quest = 70264,
    level = 25,
    note = L['pt_script_forgetful_apprentices_tome_note']
}) 

map.nodes[47104007] = PT.Inscription({
    id = 198659,
    quest = 70248,
    level = 25,
    note = L['pt_script_forgetful_apprentices_tome_algethera_note'],
    pois = {POI({49844031})}
}) 

map.nodes[56803050] = PT.Leatherworking({
    id = 198690,
    quest = 70294,
    level = 25,
    note = L['pt_leath_decayed_scales_note']
}) 

map.nodes[56914372] = PT.Jewelcrafting({
    id = 198656,
    quest = 70261,
    level = 25,
    note = L['pt_jewel_painters_pretty_jewel_note']
}) 

map.nodes[58604580] = PT.Tailoring({
    id = 201019,
    quest = 70372,
    level = 25,
    note = L['pt_tailor_ancient_dragonweave_bolt_note']
}) 

map.nodes[59503840] = PT.Alchemy({
    id = 198697,
    quest = 70301,
    level = 25,
    note = L['pt_alch_contraband_concoction_note']
}) 

map.nodes[59806520] = PT.Jewelcrafting({
    id = 198682,
    quest = 70285,
    level = 25,
    note = L['pt_jewel_alexstraszite_cluster_note']
}) 

map.nodes[59897033] = PT.Enchanting({
    id = 198800,
    quest = 70342,
    level = 25,
    note = L['pt_ench_fractured_titanic_sphere_note']
}) 

map.nodes[60407970] = PT.Tailoring({
    id = 198684,
    quest = 70288,
    level = 25,
    note = L['pt_tailor_miniature_bronze_dragonflight_banner_note']
}) 

val.nodes[13206368] = PT.Inscription({
    id = 198669,
    quest = 70281,
    level = 25,
    parent = map.id,
    note = L['pt_script_how_to_train_your_whelpling_note']
}) 


map.nodes[61437687] = PM.Mining({
    id = 194843,
    quest = 70258,
    level = 25,
    note = L['pm_mining_bridgette_holdug'],
    rewards = {
        Item({item = 190456, count = '25'}), 
        Currency({id = 2035, count = '10'}) 
    }
}) 

val.nodes[27894576] = PM.Tailoring({
    id = 194845,
    quest = 70260,
    level = 25,
    note = L['pm_tailor_elysa_raywinder'],
    parent = map.id,
    rewards = {
        Item({item = 190456, count = '25'}), 
        Currency({id = 2026, count = '5'}) 
    }
}) 


map.nodes[62414050] = Dragonglyph({rewards = {Achievement({id = 16104})}}) 
map.nodes[49944032] = Dragonglyph({rewards = {Achievement({id = 16102})}}) 
map.nodes[37639338] = Dragonglyph({rewards = {Achievement({id = 16673})}}) 
map.nodes[52676742] = Dragonglyph({rewards = {Achievement({id = 16666})}}) 
map.nodes[55737225] = Dragonglyph({rewards = {Achievement({id = 16667})}}) 
map.nodes[35608551] = Dragonglyph({rewards = {Achievement({id = 16100})}}) 
map.nodes[46107410] = Dragonglyph({rewards = {Achievement({id = 16099})}}) 
map.nodes[66108230] = Dragonglyph({rewards = {Achievement({id = 16098})}}) 
map.nodes[72906921] = Dragonglyph({rewards = {Achievement({id = 16107})}}) 
map.nodes[61615661] = Dragonglyph({rewards = {Achievement({id = 16103})}}) 
val.nodes[59293792] = Dragonglyph({
    parent = map.id,
    rewards = {Achievement({id = 16101})}
}) 
map.nodes[72125131] = Dragonglyph({rewards = {Achievement({id = 16106})}}) 
map.nodes[67121181] = Dragonglyph({rewards = {Achievement({id = 16105})}}) 


map.nodes[34048484] = Flag({quest = 71222})
map.nodes[46107397] = Flag({quest = 70024})
map.nodes[50168163] = Flag({quest = 70039})
map.nodes[65727498] = Flag({quest = 71223})
map.nodes[64635672] = Flag({quest = 71224})


map.nodes[70304430] = SignalTransmitter({quest = 70584}) 
map.nodes[63677710] = SignalTransmitter({quest = 70585}) 
map.nodes[50745566] = SignalTransmitter({quest = 70583}) 


map.nodes[38904500] = Fragment({
    sublabel = L['golden_claw_note'],
    rewards = {
        Achievement({id = 16323, criteria = 55031}),
        Item({item = 198540, quest = 70204})
    }
}) 

map.nodes[57126460] = Fragment({
    sublabel = L['precious_stone_fragment_note'],
    rewards = {
        Achievement({id = 16323, criteria = 55032}),
        Item({item = 199893, quest = 70805})
    }
}) 


map.nodes[32447309] = Disturbeddirt()
map.nodes[34006488] = Disturbeddirt()
map.nodes[34546598] = Disturbeddirt()
map.nodes[34646179] = Disturbeddirt()
map.nodes[35406995] = Disturbeddirt()
map.nodes[35586764] = Disturbeddirt()
map.nodes[35687143] = Disturbeddirt()
map.nodes[37426853] = Disturbeddirt()
map.nodes[37667615] = Disturbeddirt()
map.nodes[38188192] = Disturbeddirt()
map.nodes[39058408] = Disturbeddirt()
map.nodes[39768205] = Disturbeddirt()
map.nodes[46767747] = Disturbeddirt()
map.nodes[49514830] = Disturbeddirt()
map.nodes[49894474] = Disturbeddirt()
map.nodes[53335123] = Disturbeddirt()
map.nodes[53398748] = Disturbeddirt()
map.nodes[53997921] = Disturbeddirt()
map.nodes[54067537] = Disturbeddirt()
map.nodes[54273978] = Disturbeddirt()
map.nodes[54433376] = Disturbeddirt()
map.nodes[55227461] = Disturbeddirt()
map.nodes[55588459] = Disturbeddirt()
map.nodes[55756743] = Disturbeddirt()
map.nodes[55918384] = Disturbeddirt()
map.nodes[56005307] = Disturbeddirt()
map.nodes[56957403] = Disturbeddirt()
map.nodes[57118079] = Disturbeddirt()
map.nodes[57458105] = Disturbeddirt()
map.nodes[59532835] = Disturbeddirt()
map.nodes[59547954] = Disturbeddirt()
map.nodes[62226638] = Disturbeddirt()
map.nodes[62296972] = Disturbeddirt()
map.nodes[62697948] = Disturbeddirt()
map.nodes[53495975] = Disturbeddirt()
map.nodes[56808092] = Disturbeddirt()
map.nodes[61057953] = Disturbeddirt()


map.nodes[23716080] = Scoutpack()
map.nodes[35517551] = Scoutpack()
map.nodes[35628576] = Scoutpack()
map.nodes[36798245] = Scoutpack()
map.nodes[37637740] = Scoutpack()
map.nodes[38796831] = Scoutpack()
map.nodes[38806831] = Scoutpack()
map.nodes[40148559] = Scoutpack()
map.nodes[40498368] = Scoutpack()
map.nodes[41234798] = Scoutpack()
map.nodes[41234798] = Scoutpack()
map.nodes[47428021] = Scoutpack()
map.nodes[48185655] = Scoutpack()
map.nodes[49047926] = Scoutpack()
map.nodes[50098074] = Scoutpack()
map.nodes[50844623] = Scoutpack()
map.nodes[52587680] = Scoutpack({location = L['in_small_cave']})
map.nodes[52758333] = Scoutpack()
map.nodes[54205535] = Scoutpack()
map.nodes[54837958] = Scoutpack()
map.nodes[55413167] = Scoutpack()
map.nodes[55456797] = Scoutpack()
map.nodes[55873598] = Scoutpack()
map.nodes[55875138] = Scoutpack()
map.nodes[56063178] = Scoutpack()
map.nodes[57128078] = Scoutpack()
map.nodes[57468106] = Scoutpack()
map.nodes[58046702] = Scoutpack()
map.nodes[58436454] = Scoutpack()
map.nodes[58975754] = Scoutpack()
map.nodes[59198794] = Scoutpack()
map.nodes[59496912] = Scoutpack()
map.nodes[59547955] = Scoutpack()
map.nodes[61697948] = Scoutpack()
map.nodes[65548193] = Scoutpack()


map.nodes[35107050] = MagicBoundChest({
    location = L['in_small_cave'],
    pois = {POI({34926940})}
})
map.nodes[42606660] = MagicBoundChest({
    requires = {
        ns.requirement.Reputation(2507, 16, true),
        ns.requirement.Profession(186)
    },
    location = L['in_small_cave']
})
map.nodes[42907900] = MagicBoundChest({
    location = L['in_cave'],
    pois = {POI({40957754})}
})
map.nodes[50205200] = MagicBoundChest({
    requires = {
        ns.requirement.Reputation(2507, 16, true),
        ns.requirement.Profession(186)
    },
    location = L['in_small_cave']
})
map.nodes[53005690] = MagicBoundChest()
map.nodes[54108390] = MagicBoundChest({location = L['in_small_cave']})
map.nodes[54803270] = MagicBoundChest({
    requires = {
        ns.requirement.Reputation(2507, 16, true),
        ns.requirement.Profession(186)
    },
    location = L['in_small_cave']
})
map.nodes[58606750] = MagicBoundChest({
    location = L['in_cave'],
    pois = {POI({56916717})}
})
map.nodes[61305400] = MagicBoundChest({
    location = L['in_cave'],
    pois = {POI({59755371})}
})
map.nodes[62207180] = MagicBoundChest()


map.nodes[35116768] = TuskarrTacklebox()
map.nodes[35276672] = TuskarrTacklebox()
map.nodes[37096833] = TuskarrTacklebox()
map.nodes[47086404] = TuskarrTacklebox()
map.nodes[47396283] = TuskarrTacklebox()
map.nodes[48006150] = TuskarrTacklebox()
map.nodes[48585942] = TuskarrTacklebox()
map.nodes[48586067] = TuskarrTacklebox()
map.nodes[49035787] = TuskarrTacklebox()
map.nodes[49875773] = TuskarrTacklebox()
map.nodes[50146051] = TuskarrTacklebox()
map.nodes[50345780] = TuskarrTacklebox()
map.nodes[50345865] = TuskarrTacklebox()
map.nodes[50675802] = TuskarrTacklebox()
map.nodes[53868788] = TuskarrTacklebox()
map.nodes[54278574] = TuskarrTacklebox()
map.nodes[54338654] = TuskarrTacklebox()
map.nodes[55548468] = TuskarrTacklebox()
map.nodes[55888352] = TuskarrTacklebox()
map.nodes[56348311] = TuskarrTacklebox()
map.nodes[56606381] = TuskarrTacklebox()
map.nodes[56738084] = TuskarrTacklebox()
map.nodes[57076559] = TuskarrTacklebox()
map.nodes[57208248] = TuskarrTacklebox()
map.nodes[57948485] = TuskarrTacklebox()
map.nodes[57998401] = TuskarrTacklebox()
map.nodes[58548017] = TuskarrTacklebox()


map.nodes[55636757] = Squirrel({
    id = 195869,
    rewards = {Achievement({id = 16729, criteria = 10})}
}) 

map.nodes[51695797] = Squirrel({
    id = 196652,
    rewards = {Achievement({id = 16729, criteria = 11})}
}) 

map.nodes[51307286] = Squirrel({
    id = 185148,
    rewards = {Achievement({id = 16729, criteria = 12})}
}) 


local HemetNesingwaryJr = Class('HemetNesingwaryJr', Collectible, {
    id = 194590,
    icon = 236444,
    sublabel = L['hnj_sublabel'],
    group = ns.groups.HEMET_NESINGWARY_JR
}) 

map.nodes[34676541] = HemetNesingwaryJr({
    rewards = {Achievement({id = 16542, criteria = 55701})}
}) 

map.nodes[50674562] = HemetNesingwaryJr({
    note = L['hnj_northern_thaldraszus_hunt'],
    rewards = {Achievement({id = 16542, criteria = 55702})}
}) 


val.nodes[60921096] = Collectible({
    label = '{item:200904}',
    icon = 237358,
    note = L['picante_pomfruit_cake_note'] .. '\n\n' .. L['rumiastrasza_note'],
    group = ns.groups.SPECIALTIES,
    parent = map.id,
    rewards = {Achievement({id = 16621, criteria = 55733})}
}) 

val.nodes[29046503] = Collectible({
    label = '{item:201045}',
    icon = 133994,
    note = L['icecrown_bleu_note'],
    group = ns.groups.SPECIALTIES,
    parent = map.id,
    rewards = {Achievement({id = 16621, criteria = 55931})}
}) 

map.nodes[50054267] = Collectible({
    label = '{item:201046}',
    icon = 132802,
    note = L['dreamwarding_dripbrew_note'],
    group = ns.groups.SPECIALTIES,
    rewards = {Achievement({id = 16621, criteria = 55933})}
}) 

tpf.nodes[61555322] = Collectible({
    label = '{item:201047}',
    icon = 134043,
    note = L['arcanostabilized_provisions_note'],
    group = ns.groups.SPECIALTIES,
    parent = map.id,
    rewards = {Achievement({id = 16621, criteria = 55934})}
}) 

map.nodes[38944629] = Collectible({
    label = '{item:200871}',
    icon = 4639581,
    note = L['steamed_scarab_steak_note'],
    group = ns.groups.SPECIALTIES,
    rewards = {Achievement({id = 16621, criteria = 55936})}
}) 

map.nodes[58138299] = Collectible({
    label = '{item:201089}',
    icon = 644375,
    note = L['craft_creche_crowler_note'],
    group = ns.groups.SPECIALTIES,
    rewards = {Achievement({id = 16621, criteria = 55940})}
}) 

map.nodes[52476961] = Collectible({
    label = '{item:201089}',
    icon = 644375,
    note = L['craft_creche_crowler_note'],
    group = ns.groups.SPECIALTIES,
    rewards = {Achievement({id = 16621, criteria = 55940})}
}) 

map.nodes[52416987] = Collectible({
    label = '{item:201090}',
    icon = 134022,
    note = L['bivigosas_blood_sausages_note'],
    group = ns.groups.SPECIALTIES,
    rewards = {Achievement({id = 16621, criteria = 55941})}
}) 


map.nodes[43567208] = PrettyNeat({
    id = 187280,
    rewards = {Achievement({id = 16446, criteria = 55388})}
}) 

map.nodes[54285271] = PrettyNeat({
    id = 192383,
    rewards = {Achievement({id = 16446, criteria = 55389})}
}) 

map.nodes[47675115 + 1] = PrettyNeat({
    id = 193234,
    note = L['spawns_periodically'],
    isRare = true,
    mapID = map.id,
    rewards = {Achievement({id = 16446, criteria = 55398})}
}) 

map.nodes[36757287 + 1] = PrettyNeat({
    id = 193273,
    isRare = true,
    mapID = map.id,
    rewards = {Achievement({id = 16446, criteria = 55399})}
}) 


map.nodes[52934483] = LegendaryCharacter({
    id = 187284,
    rewards = {Achievement({id = 16570, criteria = 55775})},
    pois = {
        Path({52934483, 52634333, 52244259, 51764224, 51164188}) 
    }
}) 

map.nodes[36036939] = LegendaryCharacter({
    id = 195633,
    rewards = {Achievement({id = 16570, criteria = 55773})}
}) 


local NewPerspective = Class('NewPerspective', Collectible, {
    icon = 1109100,
    note = L['new_perspective_note'],
    group = ns.groups.NEW_PERSPECTIVE
}) 

function NewPerspective.getters:rewards()
    return {Achievement({id = 16634, criteria = self.criteria})}
end

val.nodes[56094447] = NewPerspective({criteria = 55994, parent = map.id}) 
map.nodes[38967040] = NewPerspective({criteria = 55995}) 
map.nodes[55737324] = NewPerspective({criteria = 55996}) 
map.nodes[68275833] = NewPerspective({criteria = 55997}) 
map.nodes[57175871] = NewPerspective({criteria = 55998}) 
map.nodes[50284031] = NewPerspective({criteria = 55999}) 
map.nodes[63431347] = NewPerspective({criteria = 56000}) 
map.nodes[39434692] = NewPerspective({criteria = 56001}) 
map.nodes[48286682] = NewPerspective({criteria = 56002}) 
val.nodes[56674327] = NewPerspective({criteria = 56003, parent = map.id}) 
map.nodes[46955951] = NewPerspective({criteria = 56004}) 


map.nodes[62401520] = Safari({
    id = 197629,
    rewards = {Achievement({id = 16519, criteria = 55644}), Pet({id = 3403})},
    pois = {
        POI({
            32206920, 33406700, 34207160, 34806400, 35007320, 35407080,
            36406540, 37007680, 37807980, 38207280, 39407820, 39607820,
            40408100, 40808080, 41008180, 42208300, 42407880, 44408440,
            44408460, 53803620, 61001500, 61801680, 62401520, 63001380,
            63601520, 63601960, 64401320
        })
    }
}) 

map.nodes[60403800] = Safari({
    id = 192268,
    rewards = {Achievement({id = 16519, criteria = 55656}), Pet({id = 3358})},
    pois = {POI({60403800, 60603800})}
}) 

map.nodes[50204780] = Safari({
    id = 189153,
    rewards = {Achievement({id = 16519, criteria = 55646}), Pet({id = 3313})},
    pois = {
        POI({
            48005020, 49205220, 49205280, 49404780, 49805020, 50204780,
            51404700, 51604700
        })
    }
}) 

map.nodes[47606160] = Safari({
    id = 194720,
    rewards = {Achievement({id = 16519, criteria = 55647}), Pet({id = 3351})},
    pois = {
        POI({
            38208140, 47406200, 47606160, 48005600, 48005680, 48805560, 48806220
        })
    }
}) 

map.nodes[52404860] = Safari({
    id = 189121,
    rewards = {Achievement({id = 16519, criteria = 55648}), Pet({id = 3295})},
    pois = {
        POI({
            46406380, 46606420, 47006300, 47606180, 48205740, 48205760,
            48405940, 48405960, 49205780, 49605760, 50005600, 50405140,
            51005040, 51005060, 51405740, 51405760, 51605740, 52404860,
            52804940, 53004840, 53604760, 53804660, 54004620, 54204920
        })
    }
}) 

map.nodes[39804580] = Safari({
    id = 193000,
    rewards = {Achievement({id = 16519, criteria = 55650}), Pet({id = 3366})}
}) 

map.nodes[50205900] = Safari({
    id = 189122,
    rewards = {Achievement({id = 16519, criteria = 55652}), Pet({id = 3296})},
    pois = {
        POI({
            38404840, 38804540, 38804940, 39204580, 39204820, 40204480,
            40604760, 41004740, 41204860, 41604840, 41604860, 48405940,
            48805940, 49005780, 49006040, 49206060, 49405680, 49806060,
            50005980, 50205900, 50605840
        })
    }
}) 

map.nodes[43208360] = Safari({
    id = 197637,
    rewards = {Achievement({id = 16519, criteria = 55653}), Pet({id = 3404})},
    pois = {
        POI({
            34206840, 35806640, 36607180, 37406740, 37606740, 37606760,
            38206900, 43208340, 43208360, 43608140, 43608340, 43608360,
            53404180, 54803940, 60002980, 61402960
        })
    }
}) 

map.nodes[44006480] = Safari({
    id = 191323,
    rewards = {Achievement({id = 16519, criteria = 55666}), Pet({id = 3336})},
    pois = {
        POI({
            32807300, 38007860, 41008140, 41406780, 42206560, 42806720,
            42808280, 43806440, 44006480, 45006440, 45206180, 45606180,
            46206560, 46606240, 46806400, 48206480, 49206240, 49406260,
            49806380, 50006220, 51206500, 52006220, 52006340, 52006360,
            53404040, 53406120, 53604040, 54005540
        })
    }
}) 


map.nodes[60005870] = ElementalStorm({
    label = format('%s: %s', L['elemental_storm'], L['elemental_storm_tyrhold']),
    mapID = map.id,
    areaPOIs = {7245, 7246, 7247, 7248}
}) 

map.nodes[59938224] = ElementalStorm({
    label = format('%s: %s', L['elemental_storm'],
        L['elemental_storm_primalist_future']),
    mapID = map.id,
    areaPOIs = {7298, 7299, 7300, 7301}
}) 

tpf.nodes[57404187] = ElementalStorm({
    label = format('%s: %s', L['elemental_storm'],
        L['elemental_storm_primalist_tomorrow']),
    mapID = tpf.id,
    areaPOIs = {7241, 7242, 7243, 7244}
}) 


map.nodes[56007100] = ElusiveCreature({
    label = '{npc:195518}',
    quest = 74231,
    rewards = {
        Item({item = 193224}), 
        Item({item = 193215}), 
        Item({item = 193255}), 
        Achievement({id = 18833, criteria = 61479}) 
    }
}) 

map.nodes[48005100] = ElusiveCreature({
    label = '{npc:195472}',
    quest = 74189,
    rewards = {
        Item({item = 193218}), 
        Item({item = 193211}), 
        Item({item = 193254}), 
        Achievement({id = 18833, criteria = 61476}) 
    }
}) 


map.nodes[34576668] = GrandHunt({
    mapID = map.id,
    areaPOI = 7097,
    criteria = 55686
}) 

map.nodes[50594665] = GrandHunt({
    mapID = map.id,
    areaPOI = 7099,
    criteria = 55687
}) 


map.nodes[42767041] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58819})}
}) 

map.nodes[60058499] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58820})}
}) 

map.nodes[58155805] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58821})}
}) 

map.nodes[52353873] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58822})}
}) 

map.nodes[58396777] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58823})}
}) 

map.nodes[62401592] = AncientStone({
    rewards = {Achievement({id = 17564, criteria = 58824})}
}) 

val.nodes[57048156] = AncientStone({
    parent = map.id,
    rewards = {Achievement({id = 17564, criteria = 58825})}
}) 


map.nodes[52198159] = Collectible({
    icon = 4630470,
    label = '{achievement:19507}',
    note = L['fringe_benefits_note'],
    group = ns.groups.FRINGE_BENEFITS,
    rewards = {
        Achievement({
            id = 19507,
            criteria = {
                64642, 64643, 64644, 64645, 64646, 64647, 64648, 64649, 64650,
                64651, 64654, 60757, 64657, 64658, 64659, 64660
            }
        })
    }
}) 

val.nodes[61261096] = Collectible({
    icon = 629060,
    label = '{achievement:16556}',
    note = L['ruby_feast_gourmand'] .. '\n\n' .. L['rumiastrasza_note'],
    group = ns.groups.RUBY_FEAST_GOURMAND,
    rewards = {
        Achievement({
            id = 16556,
            criteria = {
                55714, 55715, 55716, 55717, 55718, 55719, 55720, 55721, 55722,
                55723, 55724, 55725, 55726, 55728, 55729, 55730, 55731, 55732,
                55733, 55734
            }
        })
    }
}) 

val.nodes[13005740] = Collectible({
    icon = 4719556,
    label = '{achievement:18384}',
    note = L['little_scales_daycare_note'],
    group = ns.groups.WHELP,
    requires = {
        ns.requirement.Quest(72664), 
        ns.requirement.Quest(72665), 
        ns.requirement.Quest(72666) 
    },
    rewards = {
        Achievement({
            id = 18384,
            criteria = {
                60132, 60133, 60134, 60135, 60136, 60137, 60138, 60139, 60140,
                60141, 60142, 60143, 60144, 60145, 60146, 60147
            }
        }), 
        Pet({item = 205165, id = 3555}) 
    }
}) 


map.nodes[51134337] = ns.node.Celestine()
map.nodes[61792619] = ns.node.RenewedMagmammoth()


map.nodes[71007200] = RichSoil()
map.nodes[49366061] = RichSoil()
map.nodes[32406920] = RichSoil()
map.nodes[46235962] = RichSoil()
map.nodes[63238021] = RichSoil()
map.nodes[34687230] = RichSoil()


local Mythressa = Class('Mythressa', Vendor, {
    id = 196516,
    parent = map.id,
    rewards = {
        Achievement({id = 16502}), 
        Pet({item = 200173, id = 3287, count = 1000}), 
        Pet({item = 200114, id = 3382, count = 1000}), 
        Mount({item = 192775, id = 1622, count = 2000}) 
    }
}) 

function Mythressa.getters:note()
    local noteStart = L['elemental_storm_mythressa_note_start']
    local currency = C_CurrencyInfo.GetCurrencyInfo(2118).quantity 
    local noteEnd = format(L['elemental_storm_mythressa_note_end'], currency)
    return noteStart .. '\n\n' .. noteEnd
end

val.nodes[38113773] = Mythressa()

local Brendormi = Class('Brendormi', Vendor, {
    id = 199425,
    rewards = {
        Toy({item = 202020}), 
        Pet({item = 193855, id = 3334}), 
        Mount({item = 192800, id = 1478}) 
    }
}) 

function Brendormi.getters:note()
    local item = C_Item.GetItemCount(202039, true) 
    local currency = C_CurrencyInfo.GetCurrencyInfo(2118).quantity 
    local note = L['brendormi_note_start'] .. '\n\n'
    note = note .. format(L['brendormi_note_item'], item) .. '\n'
    note = note .. format(L['brendormi_note_currency'], currency) .. '\n'
    return note
end

tpf.nodes[61244679] = Brendormi()

map.nodes[61373139] = Vendor({
    id = 209192,
    note = L['provisioner_aristta_note'],
    rewards = {
        Mount({item = 192796, id = 1638, count = 20000}), 
        Spacer(), 
        Transmog({item = 208456, slot = L['cloak'], count = 15000}), 
        Transmog({item = 212794, slot = L['cloak'], count = 15000}), 
        Transmog({item = 208452, count = 15000}), 
        Transmog({item = 208547, count = 12000}), 
        Transmog({item = 208546, count = 12000}), 
        Transmog({item = 212637, count = 7000}), 
        Transmog({item = 212636, count = 7000}), 
        Transmog({item = 212635, count = 5000}), 
        Transmog({item = 212634, count = 5000}), 
        Transmog({item = 212633, count = 5000}), 
        Spacer(), 
        Transmog({item = 208458, slot = L['offhand'], count = 10000}), 
        Transmog({item = 208450, slot = L['offhand'], count = 10000}), 
        Transmog({item = 213276, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 208455, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 208453, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 213275, slot = L['1h_sword'], count = 10000}), 
        Transmog({item = 208454, slot = L['1h_axe'], count = 10000}), 
        Transmog({item = 212870, slot = L['dagger'], count = 10000}), 
        Transmog({item = 213274, slot = L['staff'], count = 10000}), 
        Transmog({item = 208459, slot = L['2h_mace'], count = 10000}), 
        Transmog({item = 208457, slot = L['2h_mace'], count = 10000}), 
        Transmog({
            item = 212941,
            slot = L['gun'],
            count = 10000,
            note = _G.ITEM_ACCOUNTBOUND
        }) 
    }
}) 


local HearthstoneEvent = Class('HearthstoneEvent', Collectible, {
    label = L['ominous_portal_label'],
    icon = 1061040,
    note = L['ominous_portal_note'],
    rewards = {
        Achievement({
            id = 19724,
            criteria = {
                65343, 
                66032, 
                65340, 
                65335, 
                65341, 
                65334, 
                65338, 
                65337, 
                65329, 
                65330, 
                65345, 
                65336, 
                65344, 
                65370, 
                65339, 
                65332, 
                65333, 
                65328, 
                65342, 
                65347, 
                65346 
            }
        }), 
        Mount({item = 212522, id = 1959}), 
        Pet({item = 212606, id = 4406}), 
        Toy({item = 212337}), 
        Transmog({item = 212607}), 
        Transmog({item = 212644}), 
        Transmog({item = 212336, slot = L['tabard']}), 
        Item({item = 212335, note = L['bag']}) 
    },
    IsEnabled = function() return ns.IsCalendarEventActive(1578) end
}) 

local stormwind = ns.maps[84] or Map({id = 84, settings = false})
local durotar = ns.maps[1] or Map({id = 1, settings = false})

stormwind.nodes[34002100] = HearthstoneEvent()
durotar.nodes[53101620] = HearthstoneEvent()


val.nodes[43757494] = Collectible({
    icon = 4048815,
    parent = map.id,
    id = 187783,
    requires = {
        ns.requirement.Item(197792, 3), ns.requirement.Item(197788, 1),
        ns.requirement.Item(197789, 1)
    },
    rewards = {Pet({item = 193571, id = 3303})}
}) 

map.nodes[40474531] = Collectible({
    id = 197346,
    quest = 72060,
    icon = 1500916,
    note = L['living_mud_mask_note'],
    rewards = {Pet({item = 200872, id = 3405})}
}) 


map.nodes[62711323] = ns.node.MoteOfNaszuro({
    quest = 76189,
    note = L['naszuro_veiled_ossuary']
}) 

map.nodes[61234074] = ns.node.MoteOfNaszuro({
    quest = 76190,
    note = L['naszuro_algethar_academy']
}) 

map.nodes[72885505] = ns.node.MoteOfNaszuro({
    quest = 76191,
    note = L['naszuro_vault_of_the_incarnates']
}) 

map.nodes[70876985] = ns.node.MoteOfNaszuro({
    quest = 76192,
    note = L['naszuro_thaldraszus_peak']
}) 

map.nodes[62618507] = ns.node.MoteOfNaszuro({
    quest = 76193,
    note = L['naszuro_temporal_conflux']
}) 


map.nodes[54648589] = Collectible({
    id = 201664,
    icon = 134376,
    note = format('%s\n\n%s\n\n%s', L['investigators_pocketwatch_note_a'],
        L['investigators_pocketwatch_note_b'],
        L['investigators_pocketwatch_note_c']),
    rewards = {
        Toy({item = 206993}) 
    },
    pois = {
        POI({52158140, color = 'Green'}), 
        POI({52138151, color = 'Blue'}) 
    }
}) 


local Catalyst = Class('Catalyst', ns.node.Node, {
    label = L['revival_catalyst_label'],
    icon = 348536 
}) 

function Catalyst.getters:note()
    local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(2912) 
    local q = currencyInfo.quantity
    local m = currencyInfo.maxQuantity
    local note = format(L['revival_catalyst_note'], q, m)
    return note
end

map.nodes[59735374] = Catalyst()


local Rumiastrasza = Class('Rumiastrasza', Collectible, {
    id = 189479,
    icon = 1500865,
    quest = 67071, 
    parent = map.id,
    rewards = {
        Recipe({item = 198132, profession = 185}) 
    }
}) 

function Rumiastrasza.getters:note()
    local note = L['hoard_of_draconic_delicacies_note_start'] .. '\n'
    note = note .. QuestStatus(67047, 1, '{quest:67047}') 
    note = note .. QuestStatus(67063, 2, '{quest:67063}') 
    note = note .. QuestStatus(67064, 3, '{quest:67064}') 
    note = note .. QuestStatus(67065, 4, '{quest:67065}') 
    note = note .. QuestStatus(67066, 5, '{quest:67066}') 
    note = note .. QuestStatus(67067, 6, '{quest:67067}') 
    note = note .. QuestStatus(67068, 7, '{quest:67068}') 
    return note .. '\n\n' .. L['hoard_of_draconic_delicacies_note_end']
end

val.nodes[61601180] = Rumiastrasza()

val.nodes[25994004] = NPC({
    id = 195768,
    icon = 4638429,
    note = L['sorotis_note'],
    parent = map.id
}) 

val.nodes[35182459] = NPC({
    id = 197095,
    icon = 4638531,
    note = L['lillian_brightmoon_note'],
    parent = map.id
}) 


map.nodes[60918021] = ns.node.Node({
    label = L['temporal_loom_label'],
    icon = 4549302,
    note = L['temporal_loom_note'],
    IsEnabled = function(self) 
        if not ns.PlayerHasProfession(197) then return false end
        return ns.node.Item.IsEnabled(self)
    end
}) 


val.nodes[62685732] = ns.node.Node({
    label = '{spell:370368}',
    sublabel = '{spell:429034}',
    icon = 'portal_gn',
    scale = 2.0
})


val.nodes[50505290] = Collectible({
    label = L['dragon_pepe_label'],
    note = L['dragon_pepe_note'],
    icon = 1044996,
    rewards = {
        Item({item = 213181, quest = 79547}) 
    }
}) 


map.nodes[61373139] = Vendor({
    id = 209192,
    note = L['provisioner_aristta_note'],
    rewards = {
        Mount({item = 192796, id = 1638, count = 20000}), 
        Spacer(), 
        Transmog({item = 208456, slot = L['cloak'], count = 15000}), 
        Transmog({item = 212794, slot = L['cloak'], count = 15000}), 
        Transmog({item = 208452, count = 15000}), 
        Transmog({item = 208547, count = 12000}), 
        Transmog({item = 208546, count = 12000}), 
        Transmog({item = 212637, count = 7000}), 
        Transmog({item = 212636, count = 7000}), 
        Transmog({item = 212635, count = 5000}), 
        Transmog({item = 212634, count = 5000}), 
        Transmog({item = 212633, count = 5000}), 
        Spacer(), 
        Transmog({item = 208458, slot = L['offhand'], count = 10000}), 
        Transmog({item = 208450, slot = L['offhand'], count = 10000}), 
        Transmog({item = 213276, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 208455, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 208453, slot = L['1h_mace'], count = 10000}), 
        Transmog({item = 213275, slot = L['1h_sword'], count = 10000}), 
        Transmog({item = 208454, slot = L['1h_axe'], count = 10000}), 
        Transmog({item = 212870, slot = L['dagger'], count = 10000}), 
        Transmog({item = 213274, slot = L['staff'], count = 10000}), 
        Transmog({item = 208459, slot = L['2h_mace'], count = 10000}), 
        Transmog({item = 208457, slot = L['2h_mace'], count = 10000}), 
        Transmog({
            item = 212941,
            slot = L['gun'],
            count = 10000,
            note = _G.ITEM_ACCOUNTBOUND
        }) 
    }
}) 


local Xiulan = Class('Xiulan', Vendor, {
    id = 189644,
    parent = map.id,
    note = L['end_of_august'],
    rewards = {
        Mount({item = 211084, id = 1944, count = 1200000}), 
        Spacer(), 
        Appearance({item = 211300, count = 200000}), 
        Transmog({item = 211099, slot = L['shield'], count = 100000}), 
        Transmog({item = 211096, slot = L['gun'], count = 100000}), 
        Transmog({item = 211294, slot = L['polearm'], count = 100000}), 
        Transmog({item = 211097, slot = L['2h_axe'], count = 90000}), 
        Transmog({item = 211159, slot = L['shield'], count = 80000}), 
        Transmog({item = 211145, slot = L['cloak'], count = 80000}), 
        Transmog({item = 211295, slot = L['plate'], count = 75000}), 
        Transmog({item = 211259, count = 75000}) 
    }
}) 

val.nodes[19215029] = Xiulan()

