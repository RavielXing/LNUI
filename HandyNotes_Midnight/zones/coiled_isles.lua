local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local StudentOfHissstory = ns.node.StudentOfHissstory
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local CoiledIsleSafari = ns.node.CoiledIsleSafari
local SkyridingGlyph = ns.node.SkyridingGlyph
local Treasure = ns.node.Treasure
local Node = ns.node.Node

local HonoredDead = ns.node.HonoredDead

local MysteriousMixing = ns.node.MysteriousMixing

local Achievement = ns.reward.Achievement
local Toy = ns.reward.Toy
local Pet = ns.reward.Pet
local Reputation = ns.reward.Reputation
local Transmog = ns.reward.Transmog
local Decor = ns.reward.Decor
local Mount = ns.reward.Mount
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer

local POI = ns.poi.POI


local map = Map({id = 2512, settings = true})
local vault_map =
    Map({id = 2509, settings = true, parent = 2512, secret = true})
local vault_map2 = Map({
    id = 2613,
    settings = true,
    parent = 2509,
    secret = true
})
local lost_priest = Map({id = 2642, settings = true, parent = 2512})


map.nodes[53777204] = Rare({
    id = 264854,
    quest = 96491,
    rewards = {
        Achievement({id = 63358, criteria = 115279}),
        Reputation({id = 2772, gain = 50, quest = 98344}),
        Transmog({item = 276028, type = L['plate']}),
        Transmog({item = 280692, type = L['1h_mace']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[50006907] = Rare({
    id = 268049,
    quest = 97112,
    rewards = {
        Achievement({id = 63358, criteria = 115280}),
        Reputation({id = 2772, gain = 50, quest = 98345}),
        Transmog({item = 280704, type = L['leather']}),
        Transmog({item = 280718, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[24897354] = Rare({
    id = 268090,
    quest = 97122,
    rewards = {
        Achievement({id = 63358, criteria = 115784}),
        Reputation({id = 2772, gain = 50, quest = 98346}),
        Transmog({item = 280711, type = L['mail']}),
        Transmog({item = 280694, type = L['1h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[31665672] = Rare({
    id = 265237,
    quest = 96456,
    rewards = {
        Achievement({id = 63358, criteria = 115284}),
        Reputation({id = 2772, gain = 50, quest = 98347}),
        Transmog({item = 280708, type = L['leather']}),
        Transmog({item = 280690, type = L['bow']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[43855086] = Rare({
    id = 265262,
    quest = 96464,
    rewards = {
        Achievement({id = 63358, criteria = 115281}),
        Reputation({id = 2772, gain = 50, quest = 98348}),
        Transmog({item = 276026, type = L['leather']}),
        Transmog({item = 280702, type = L['cloth']}),
        Transmog({item = 280691, type = L['dagger']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

vault_map2.nodes[39502740] = Rare({
    id = 263456,
    quest = 96030,
    rewards = {
        Achievement({id = 63358, criteria = 115282}),
        Achievement({id = 62601, criteria = 113661}),
        Reputation({id = 2772, gain = 50, quest = 98349}),
        Transmog({item = 280701, type = L['cloth']}),
        Transmog({item = 280698, type = L['2h_sword']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[70174529] = Rare({
    id = 258916,
    quest = 94856,
    rewards = {
        Achievement({id = 63358, criteria = 118221}),
        Reputation({id = 2772, gain = 50, quest = 98350}),
        Transmog({item = 280714, type = L['plate']}),
        Transmog({item = 280710, type = L['mail']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

lost_priest.nodes[63226229] = Rare({
    id = 258920,
    quest = 94860,
    location = L['in_building'],
    parent = map.id,
    rewards = {
        Achievement({id = 63358, criteria = 115283}),
        Reputation({id = 2772, gain = 50, quest = 98351}),
        Transmog({item = 280693, type = L['staff']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    },
    pois = {POI({points = {52304310}, label = L['poi_entrance_label']})}
})

map.nodes[57216417] = Rare({
    id = 257906,
    quest = 94619,
    rewards = {
        Achievement({id = 63358, criteria = 115285}),
        Reputation({id = 2772, gain = 50, quest = 98352}),
        Transmog({item = 280695, type = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[70036344] = Rare({
    id = 256631,
    quest = 93829,
    rewards = {
        Achievement({id = 63358, criteria = 115286}),
        Reputation({id = 2772, gain = 50, quest = 98353}),
        Transmog({item = 280689, type = L['polearm']}),
        Transmog({item = 280713, type = L['plate']}),
        Pet({item = 280540, id = 5137}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[57304040] = Rare({
    id = 261109,
    quest = 95447,
    rewards = {
        Achievement({id = 63358, criteria = 115287}),
        Reputation({id = 2772, gain = 50, quest = 98354}),
        Transmog({item = 280706, type = L['leather']}),
        Transmog({item = 280700, type = L['cloth']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[52053229] = Rare({
    id = 261142,
    quest = 95452,
    rewards = {
        Achievement({id = 63358, criteria = 115288}),
        Reputation({id = 2772, gain = 50, quest = 98355}),
        Transmog({item = 280712, type = L['plate']}),
        Transmog({item = 280709, type = L['mail']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})


local CurseSurge = Class('CurseSurge', RareElite, {})

function CurseSurge.getters:note()
    local slot = self.interval and self.interval:GetDuration()
    if not slot then return nil end
    return format(L['curse_surge_note'], floor(slot / 60 + 0.5))
end

map.nodes[26406480] = CurseSurge({
    id = 255088,
    quest = 93718,
    areaPOI = 8936,
    rewards = {
        Achievement({id = 63390, criteria = 115368}),
        Reputation({id = 2772, gain = 50, quest = 96966}),
        Transmog({item = 276172, type = L['cloth']}),
        Transmog({item = 276166, type = L['warglaive']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[45202840] = CurseSurge({
    id = 257863,
    quest = 93676,
    areaPOI = 8938,
    rewards = {
        Achievement({id = 63390, criteria = 115369}),
        Reputation({id = 2772, gain = 50, quest = 96967}),
        Transmog({item = 276173, type = L['plate']}),
        Transmog({item = 276175, type = L['cloak']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[71203130] = CurseSurge({
    id = 258254,
    quest = 93715,
    areaPOI = 8939,
    rewards = {
        Achievement({id = 63390, criteria = 115370}),
        Reputation({id = 2772, gain = 50, quest = 96968}),
        Transmog({item = 276168, type = L['offhand']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[67207740] = CurseSurge({
    id = 255927,
    quest = 93722,
    areaPOI = 8937,
    rewards = {
        Achievement({id = 63390, criteria = 115371}),
        Reputation({id = 2772, gain = 50, quest = 96969}),
        Transmog({item = 276178, type = L['leather']}),
        Transmog({item = 276167, type = L['polearm']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})

map.nodes[46906220] = CurseSurge({
    id = 255087,
    quest = 93673,
    areaPOI = 8940,
    rewards = {
        Achievement({id = 63390, criteria = 111353}),
        Reputation({id = 2772, gain = 50, quest = 96970}),
        Transmog({item = 276174, type = L['mail']}),
        Transmog({item = 276169, type = L['shield']}),
        Spacer(), Section(L['shared_drops']), Mount({item = 276803, id = 3061}),
        Mount({item = 276549, id = 3051})
    }
})



map.nodes[71886666] = Treasure({
    quest = 94569,
    requires = {
        ns.requirement.Profession(356, 2911, 1)
    },
    rewards = {
        Achievement({id = 63359, criteria = 115289}),
        Reputation({id = 2772, gain = 50, quest = 94569}), Toy({item = 279054})
    },
    note = L['abandoned_amani_privateers_cache_note'],
    pois = {
        POI({points = {73416611}, color = 'Blue', label = L['grisly_cod_pool']}),
        POI({points = {73106697}, color = 'Red', label = L['waterlogged_crate']}),
        POI({points = {72426839}, color = 'Green', label = L['broken_urn']})
    }
})

map.nodes[45916628] = Treasure({
    quest = 95938,
    rewards = {
        Achievement({id = 63359, criteria = 115313}),
        Reputation({id = 2772, gain = 50, quest = 95938}),
        Transmog({item = 281571, type = L['offhand']})
    }
})

map.nodes[65440560] = Treasure({
    quest = 95907,
    rewards = {
        Achievement({id = 63359, criteria = 115290}),
        Reputation({id = 2772, gain = 50, quest = 95907}), Toy({item = 279052})
    },
    note = L['sunken_divers_chest_note']
})

map.nodes[67264846] = Treasure({
    quest = 95956,
    rewards = {
        Achievement({id = 63359, criteria = 115291}),
        Reputation({id = 2772, gain = 50, quest = 95956}), Toy({item = 279021})
    },
    note = L['grave_of_someone_forgotten_note'],
    pois = {
        POI({points = {70415839}, color = 'Red', label = '{npc:263242}'}),
        POI({points = {66425723}, color = 'Green', label = '{npc:263243}'}),
        POI({points = {69045271}, color = 'Blue', label = '{npc:263241}'})
    }
})

map.nodes[43646738] = Treasure({
    quest = 95941,
    rewards = {
        Achievement({id = 63359, criteria = 115292}),
        Reputation({id = 2772, gain = 50, quest = 95941}),
        Transmog({item = 281567, type = L['staff']})
    },
    note = L['profane_ritual_spoils_note']
})

map.nodes[70637663] = Treasure({
    quest = 95995,
    rewards = {
        Achievement({id = 63359, criteria = 115294}),
        Reputation({id = 2772, gain = 50, quest = 95995}), Toy({item = 274921})
    },
    note = L['brine_crusted_chest_note'],
    pois = {
        POI({
            points = {69588248, 70968167, 71898283, 71338330},
            color = 'Blue',
            label = L['bubbling_clam']
        }), POI({points = {70587707}, color = 'Red', label = '{npc:263347}'})
    }
})

map.nodes[31438349] = Treasure({
    quest = 96985,
    rewards = {
        Achievement({id = 63359, criteria = 115295}),
        Reputation({id = 2772, gain = 50, quest = 96985})
    }
})

map.nodes[75376833] = Treasure({
    quest = 95164,
    rewards = {
        Achievement({id = 63359, criteria = 115306}),
        Reputation({id = 2772, gain = 50, quest = 95164}), Toy({item = 268504})
    }
})

map.nodes[55213796] = Treasure({
    quest = 95563,
    rewards = {
        Achievement({id = 63359, criteria = 115307}),
        Reputation({id = 2772, gain = 50, quest = 95563})
    }
})

map.nodes[60435946] = Treasure({
    quest = 95566,
    rewards = {
        Achievement({id = 63359, criteria = 115309}),
        Reputation({id = 2772, gain = 50, quest = 95566}), Toy({item = 277954})
    }
})

map.nodes[68056590] = Treasure({
    quest = 95571,
    rewards = {
        Achievement({id = 63359, criteria = 115310}),
        Reputation({id = 2772, gain = 50, quest = 95571}),
        Decor({item = 244345})
    },
    note = L['lost_spirit_note'],
    pois = {POI({points = {70226450}, label = '{item:269935}'})}
})

map.nodes[58144355] = Treasure({
    quest = 95594,
    rewards = {
        Achievement({id = 63359, criteria = 115312}),
        Reputation({id = 2772, gain = 50, quest = 95594})
    }
})

map.nodes[46862957] = Treasure({
    quest = 95596,
    rewards = {
        Achievement({id = 63359, criteria = 115296}),
        Reputation({id = 2772, gain = 50, quest = 95596})
    }
})

map.nodes[64723665] = Treasure({
    quest = 95835,
    rewards = {
        Achievement({id = 63359, criteria = 115298}),
        Reputation({id = 2772, gain = 50, quest = 95835}),
        Decor({item = 271175})
    }
})

map.nodes[66912806] = Treasure({
    quest = 95836,
    rewards = {
        Achievement({id = 63359, criteria = 115299}),
        Reputation({id = 2772, gain = 50, quest = 95836})
    }
})

map.nodes[53094310] = Treasure({
    quest = 95841,
    rewards = {
        Achievement({id = 63359, criteria = 115300}),
        Reputation({id = 2772, gain = 50, quest = 95841}),
        Decor({item = 281580})
    }
})

map.nodes[49483198] = Treasure({
    quest = 95854,
    rewards = {
        Achievement({id = 63359, criteria = 115301}),
        Reputation({id = 2772, gain = 50, quest = 95854}),
        Transmog({item = 281569, type = L['cloak']})
    }
})

map.nodes[29546723] = Treasure({
    quest = 95855,
    rewards = {
        Achievement({id = 63359, criteria = 115302}),
        Reputation({id = 2772, gain = 50, quest = 95855}),
        Transmog({item = 281570, type = L['staff']})
    }
})

map.nodes[73445661] = Treasure({
    quest = 95558,
    rewards = {
        Achievement({id = 63359, criteria = 115308}),
        Reputation({id = 2772, gain = 50, quest = 95558}),
        Decor({item = 281582})
    }
})

map.nodes[64917889] = Treasure({
    quest = 95591,
    rewards = {
        Achievement({id = 63359, criteria = 115314}),
        Reputation({id = 2772, gain = 50, quest = 95591})
    }
})

map.nodes[58194572] = Treasure({
    quest = 95976,
    rewards = {
        Achievement({id = 63359, criteria = 115293}),
        Reputation({id = 2772, gain = 50, quest = 95976}),
        Transmog({item = 281568, type = L['polearm']})
    },
    note = L['vulzahn_smuggled_treasure_note'],
    pois = {
        POI({points = {57204845}, color = 'Blue', label = '{npc:253837}'}),
        POI({points = {58044878}, color = 'Red', label = '{npc:262204}'}),
        POI({points = {58164568}, color = 'Green', label = '{npc:263265}'})
    }
})

map.nodes[43902654] = Treasure({
    quest = 95727,
    rewards = {
        Achievement({id = 63359, criteria = 115297}),
        Reputation({id = 2772, gain = 50, quest = 95727}),
        Transmog({item = 281566, type = L['1h_axe']})
    }
})


map.nodes[37416053] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115491})}
})

map.nodes[26636314] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115766})}
})

map.nodes[28827523] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115768})}
})

map.nodes[40559049] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115769})}
})

map.nodes[45846493] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115770})}
})

map.nodes[58944891] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115771})}
})

map.nodes[64126065] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115772})}
})

map.nodes[70284816] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115773})}
})

map.nodes[52013841] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115774})}
})

map.nodes[42883059] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115775})}
})

map.nodes[43824419] = SkyridingGlyph({
    rewards = {Achievement({id = 63395, criteria = 115776})}
})


map.nodes[42436502] = StudentOfHissstory({
    quest = 96946,
    rewards = {
        Achievement({id = 63662, criteria = 116702}),
        Reputation({id = 2772, gain = 250, quest = 96946})
    }
})

map.nodes[57358036] = StudentOfHissstory({
    quest = 96947,
    rewards = {
        Achievement({id = 63662, criteria = 116703}),
        Reputation({id = 2772, gain = 250, quest = 96947})
    }
})

map.nodes[70006597] = StudentOfHissstory({
    quest = 96945,
    rewards = {
        Achievement({id = 63662, criteria = 116704}),
        Reputation({id = 2772, gain = 250, quest = 96945})
    }
})

map.nodes[50756820] = StudentOfHissstory({
    quest = 98302,
    rewards = {
        Achievement({id = 63662, criteria = 116705}),
        Reputation({id = 2772, gain = 250, quest = 98302})
    }
})

map.nodes[31628374] = StudentOfHissstory({
    quest = 98303,
    rewards = {
        Achievement({id = 63662, criteria = 116706}),
        Reputation({id = 2772, gain = 250, quest = 98303})
    }
})

map.nodes[45774793] = StudentOfHissstory({
    quest = 98304,
    rewards = {
        Achievement({id = 63662, criteria = 116707}),
        Reputation({id = 2772, gain = 250, quest = 98304})
    }
})

map.nodes[25026775] = StudentOfHissstory({
    quest = 98305,
    rewards = {
        Achievement({id = 63662, criteria = 116708}),
        Reputation({id = 2772, gain = 250, quest = 98305})
    }
})

map.nodes[34103645] = StudentOfHissstory({
    quest = 98306,
    rewards = {
        Achievement({id = 63662, criteria = 116709}),
        Reputation({id = 2772, gain = 250, quest = 98306})
    }
})

map.nodes[71944492] = StudentOfHissstory({
    quest = 98307,
    rewards = {
        Achievement({id = 63662, criteria = 116710}),
        Reputation({id = 2772, gain = 250, quest = 98307})
    }
})

map.nodes[32566366] = StudentOfHissstory({
    quest = 98308,
    rewards = {
        Achievement({id = 63662, criteria = 116711}),
        Reputation({id = 2772, gain = 250, quest = 98308})
    }
})



map.nodes[57404870] = MysteriousMixing({
    id = 254599,
    quest = 97016,
    questDeps = 97026,
    requires = ns.requirement.Reputation(2772, 3, true),
    note = L['mysterious_mixing_note'],
    rewards = {
        Achievement({
            id = 63432,
            criteria = {
                {id = 115810, note = '3x {item:276117}'},
                {id = 115811, note = '1x {item:276126} + 2x {item:276117}'},
                {id = 115812, note = '1x {item:276124} + 2x {item:276117}'},
                {id = 115815, note = '3x {item:276126}'},
                {id = 115814, note = '2x {item:276126} + 1x {item:276117}'},
                {id = 115816, note = '1x {item:276124} + 2x {item:276126}'},
                {id = 115819, note = '3x {item:276124}'},
                {id = 115817, note = '2x {item:276124} + 1x {item:276117}'},
                {id = 115818, note = '2x {item:276124} + 1x {item:276126}'},
                {
                    id = 115813,
                    note = '1x {item:276124} + 1x {item:276126} + 1x {item:276117}'
                }
            }
        })
    }
})


vault_map.nodes[49505659] = HonoredDead({
    quest = 98029,
    rewards = {Achievement({id = 63610, criteria = 116407})}
})

vault_map.nodes[52214512] = HonoredDead({
    quest = 98030,
    rewards = {Achievement({id = 63610, criteria = 116408})}
})

vault_map.nodes[55314845] = HonoredDead({
    quest = 98031,
    rewards = {Achievement({id = 63610, criteria = 116409})}
})

vault_map.nodes[55624060] = HonoredDead({
    quest = 98032,
    rewards = {Achievement({id = 63610, criteria = 116410})}
})

vault_map.nodes[52913390] = HonoredDead({
    quest = 98033,
    rewards = {Achievement({id = 63610, criteria = 116411})}
})

vault_map.nodes[42914123] = HonoredDead({
    quest = 98034,
    rewards = {Achievement({id = 63610, criteria = 116412})}
})

vault_map.nodes[45816179] = HonoredDead({
    quest = 98035,
    rewards = {Achievement({id = 63610, criteria = 116413})}
})

vault_map.nodes[47222877] = HonoredDead({
    quest = 98036,
    rewards = {Achievement({id = 63610, criteria = 116414})}
})

vault_map.nodes[46790751] = HonoredDead({
    quest = 98037,
    rewards = {Achievement({id = 63610, criteria = 116415})}
})

vault_map.nodes[38504766] = HonoredDead({
    quest = 98038,
    rewards = {Achievement({id = 63610, criteria = 116416})}
})

vault_map.nodes[42573318] = HonoredDead({
    quest = 98039,
    rewards = {Achievement({id = 63610, criteria = 116417})}
})

vault_map.nodes[56492288] = HonoredDead({
    quest = 98040,
    rewards = {Achievement({id = 63610, criteria = 116418})}
})


map.nodes[71836484] = CoiledIsleSafari.PoisonedParasite({
    pois = {POI({71836484, 67924206, 43263985, 65404980})}
})
map.nodes[46204860] = CoiledIsleSafari.CursedSpawn({
    pois = {POI({46204860, 44104660, 45293450, 53443452, 54454229, 43322806})}
})
vault_map.nodes[40475058] = CoiledIsleSafari.CursedSpawn({
    pois = {POI({40475058, 53671980})}
})
map.nodes[49835580] = CoiledIsleSafari.JaundicedSlitherer({
    pois = {POI({49835580, 47116346, 53783407})}
})
vault_map.nodes[38923351] = CoiledIsleSafari.CausticWrithling({
    pois = {POI({38923351, 42263530})}
})
map.nodes[61788199] = CoiledIsleSafari.NightfurKapara({
    pois = {POI({61788199, 62128425})}
})
map.nodes[65404980] = CoiledIsleSafari.SleekSnakebiter({
    pois = {POI({65404980, 60687795})}
})
map.nodes[72375502] = CoiledIsleSafari.SteadyCroakfrog({
    pois = {POI({72375502, 66085595, 68513886, 69124661, 63353290, 65913312})}
})
map.nodes[66306260] = CoiledIsleSafari.AutumnSnapling({
    pois = {POI({66306260, 50297265})}
})


vault_map.nodes[47301120] = Node({
    label = C_Map.GetMapInfo(vault_map2.id).name,
    note = L['poi_entrance_label'],
    icon = 'peg_yw',
    scale = 2,
    OnClick = function()
        if not InCombatLockdown() then C_Map.OpenWorldMap(vault_map2.id) end
    end,
    clabel = L['change_map']
})
