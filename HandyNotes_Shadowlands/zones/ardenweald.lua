local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local Node = ns.node.Node
local PetBattle = ns.node.PetBattle
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Safari = ns.node.Safari
local Soulshape = ns.node.Soulshape
local Squirrel = ns.node.Squirrel
local Treasure = ns.node.Treasure

local Achievement = ns.reward.Achievement
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Section = ns.reward.Section
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Path = ns.poi.Path
local POI = ns.poi.POI


local NECROLORD = ns.covenants.NEC
local NIGHTFAE = ns.covenants.FAE

local map = Map({id = 1565, settings = true})
local tqc = Map({id = 1662}) 
local hft = Map({id = 1701, secret = true}) 
local hfr = Map({id = 1702, secret = true}) 


map.nodes[34606800] = RareElite({
    id = 164477,
    quest = 59226,
    rewards = {
        Achievement({id = 14309, criteria = 48714}),
        Transmog({item = 180166, slot = L['staff']}) 
    }
}) 

map.nodes[47522845] = Rare({
    id = 164238,
    quest = {59201, 62271},
    note = L['deifir_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48784}),
        Pet({item = 180631, id = 2920}) 
    },
    pois = {
        Path({
            47522845, 48052741, 48692650, 49172530, 49652403, 49022308,
            48842184, 48162099, 47362116, 46712135, 46332211, 46432338,
            46452445, 46602590, 46932693, 47112793, 47522845
        })
    }
}) 

map.nodes[48397717] = Rare({
    id = 163229,
    quest = 58987,
    rewards = {
        Achievement({id = 14309, criteria = 48794}),
        Transmog({item = 181395, slot = L['2h_mace']}) 
    }
}) 

map.nodes[57862955] = Rare({
    id = 167851,
    quest = 60266,
    note = L['lehgo_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48790}),
        Transmog({item = 179539, slot = L['2h_mace']}) 
    }
}) 

map.nodes[68612765] = Rare({
    id = 171688,
    quest = 61184,
    note = L['faeflayer_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48798}),
        Transmog({item = 180144, slot = L['1h_axe']}) 
    }
}) 

map.nodes[54067601] = Rare({
    id = 163370,
    quest = 59006,
    note = L['gormbore_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48795}),
        Pet({item = 183196, id = 3035}) 
    }
}) 

map.nodes[27885248] = Rare({
    id = 164107,
    quest = 59145,
    note = L['gormtamer_tizo_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48781}),
        Mount({item = 180725, id = 1362}) 
    }
}) 

map.nodes[32423026] = RareElite({
    id = 164112,
    quest = 59157,
    requires = ns.requirement.Item(175247),
    note = L['humongozz_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48782}),
        Mount({item = 182650, id = 1415}) 
    }
}) 

map.nodes[67465147] = Rare({
    id = 160448,
    quest = 59221,
    rewards = {
        Achievement({id = 14309, criteria = 48787}),
        Transmog({item = 179593, slot = L['cloth']}), 
        Transmog({item = 179594, slot = L['leather']}), 
        Transmog({item = 179596}), 
        Item({item = 183091, quest = 62246}) 
    }
}) 

local MACABRE = Rare({
    id = 164093,
    quest = 59140,
    note = L['macabre_note'],
    focusable = true,
    rewards = {
        Achievement({id = 14309, criteria = 48780}),
        Pet({item = 180644, id = 2907}) 
    }
}) 

map.nodes[32664480] = MACABRE
map.nodes[36474814] = MACABRE
map.nodes[47924018] = MACABRE
map.nodes[59952940] = MACABRE

map.nodes[62102470] = Rare({
    id = 165053,
    quest = 59431,
    note = L['mymaen_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48788}),
        Transmog({item = 179502, slot = L['dagger']}) 
    }
}) 

local RainbowGlow = Class('RainbowGlow', ns.poi.Glow)

function RainbowGlow:Draw(pin, xy)
    local r, g, b, diff = 10, 0, 0, 1
    pin.ticker = C_Timer.NewTicker(0.05, function()
        if r == 0 and g > b then
            b = b + diff
        elseif g == 0 and b > r then
            r = r + diff
        elseif b == 0 and r > g then
            g = g + diff
        elseif r == 0 and g <= b then
            g = g - diff
        elseif g == 0 and b <= r then
            b = b - diff
        elseif b == 0 and r <= g then
            r = r - diff
        end
        pin.texture:SetVertexColor(r / 10, g / 10, b / 10, 1)
    end)
    self.r, self.g, self.b, self.a = 1, 0, 0, 1
    return ns.poi.Glow.Draw(self, pin, xy)
end

map.nodes[65702809] = RareElite({
    id = 164547,
    quest = 59235,
    note = L['rainbowhorn_note'],
    glow = RainbowGlow({icon = ns.GetGlowPath('skull_w')}),
    rewards = {
        Achievement({id = 14309, criteria = 48715}),
        Transmog({item = 179586, slot = L['bow']}), 
        Item({item = 182179, quest = 62434, covenant = NIGHTFAE}) 
    },
    pois = {
        POI({
            25015001, 27014503, 39026001, 30043610, 41317121, 44801918,
            50012003, 55235575, 58376104
        }), 
        Path({
            65702809, 65672916, 65352999, 65233107, 65013210, 64853308,
            64573397, 64213482, 63623536, 62963583, 62263646, 61453630,
            60813657, 60143712, 59313711, 58963710, 58653677, 58063633,
            57523568, 57033495, 56643411, 56513330, 56123234, 55663140,
            55283023, 55682914, 55732793, 54942744, 54062761, 53352839,
            53052966, 53163094, 53183227, 52843340, 53343426, 54143466,
            54953438, 55733402, 56643411
        }), 
        Path({
            58963710, 58453771, 57893818, 57553889, 57263955, 56793999,
            56264029, 55764055, 55334097, 54994158, 54764224, 54564296,
            54234346, 53844383, 53384412, 52894450, 52344454, 51894489,
            51474549, 50804577, 50174571, 49404575, 48724543, 48034533,
            47474474, 46934420, 46354351, 45654325, 45334245, 44934144,
            44524072, 43854049, 43194024, 42514002, 41893955, 41253933,
            40573894, 39933849, 39313791, 38623767, 37943792, 37633838,
            37423955, 37464080, 37754181, 38254275, 38614375, 38804493,
            38874601, 38914713, 39264816, 39664905, 40254978, 40975018,
            41745053, 42545065, 43114997, 43834977, 44564987, 45284962,
            45984909, 46564839, 47284763, 47794667, 48034533
        })
    }
}) 

map.nodes[57874983] = RareElite({
    id = 168135,
    quest = 60306,
    requires = ns.requirement.Item(178675),
    note = L['night_mare_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48793}),
        Mount({item = 180728, id = 1306}) 
    },
    pois = {
        Path({
            59175611, 59905695, 60875610, 62155544, 62445355, 62145199,
            62075045, 61664920, 60634907, 59524941, 58534879, 57874983
        }), 
        Path({18356218, 17576184, 17756284, 18916346, 19776344}), 
        POI({50413303}) 
    }
}) 

map.nodes[51105740] = Rare({
    id = 164391,
    quest = {59208, 62270},
    note = L['old_ardeite_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48785}),
        Pet({item = 180643, id = 2908}) 
    }
}) 

map.nodes[65104430] = Rare({
    id = 167726,
    quest = 60273,
    note = L['rootwrithe_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48791}),
        Transmog({item = 179603, slot = L['shield']}) 
    }
}) 

map.nodes[65702430] = Rare({
    id = 167724,
    quest = 60258,
    note = L['rotbriar_note'],
    rewards = {Achievement({id = 14309, criteria = 48789})}
}) 

map.nodes[72425175] = Rare({
    id = 171451,
    quest = 61177,
    rewards = {
        Achievement({id = 14309, criteria = 48797}),
        Transmog({item = 180164, slot = L['staff']}) 
    }
}) 

map.nodes[37675917] = RareElite({
    id = 164415,
    quest = 59220,
    covenant = NIGHTFAE,
    note = L['skuld_vit_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48786}),
        Transmog({item = 180146, slot = L['1h_axe']}), 
        Item({item = 182183, quest = 62439, covenant = NIGHTFAE}) 
    }
}) 

map.nodes[59304660] = Rare({
    id = 167721,
    quest = 60290,
    note = L['slumbering_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48792}),
        Achievement({id = 14833, criteria = 49923, covenant = NECROLORD})
    }
}) 

map.nodes[30115536] = RareElite({
    id = 168647,
    quest = 61632,
    covenant = NIGHTFAE,
    requires = ns.requirement.GarrisonTalent(1247, L['anima_channeled']),
    note = L['valfir_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48796}),
        Transmog({item = 180154, slot = L['2h_axe']}), 
        Mount({item = 180730, id = 1393, covenant = NIGHTFAE}), 
        Item({item = 182176, quest = 62431, covenant = NIGHTFAE}) 
    },
    pois = {Path({29265611, 30115536, 30875464})}
}) 

map.nodes[58306180] = Rare({
    id = 164147,
    quest = 59170,
    note = L['wrigglemortis_note'],
    rewards = {
        Achievement({id = 14309, criteria = 48783}),
        Transmog({item = 181396, slot = L['polearm']}) 
    }
}) 


map.nodes[41254443] = Rare({
    id = 171743,
    quest = 61633, 
    covenant = NIGHTFAE,
    requires = ns.requirement.GarrisonTalent(1244, L['anima_channeled']),
    label = L['star_lake'],
    note = L['star_lake_note'],
    rewards = {
        Achievement({
            id = 14353,
            criteria = {
                48708, 
                48709, 
                48706, 
                48704, 
                48707, 
                48710, 
                48705 
            }
        }), Transmog({item = 179518, slot = L['staff'], note = '{npc:166135}'}), 
        Transmog({item = 179534, slot = L['polearm'], note = '{npc:166138}'}) 
    }
})


map.nodes[56002101] = Treasure({
    quest = 61072,
    rewards = {
        Achievement({id = 14313, criteria = 50031}),
        Pet({item = 180630, id = 2921}) 
    }
}) 

map.nodes[63893778] = Treasure({
    quest = 61074,
    note = L['cache_of_the_moon'],
    rewards = {
        Achievement({id = 14313, criteria = 50039}),
        Mount({item = 180731, id = 1397}) 
    },
    pois = {
        POI({
            38995696, 
            39755440, 
            40315262, 
            38495808, 
            38856010 
        })
    }
}) 

map.nodes[36236527] = Treasure({
    quest = 61110,
    requires = ns.requirement.Item(180652),
    note = L['cache_of_the_night'],
    rewards = {
        Achievement({id = 14313, criteria = 50044}),
        Transmog({item = 179549, slot = L['1h_mace']}), 
        Pet({item = 180637, id = 2914}) 
    },
    pois = {
        POI({
            42414672, 
            51556160, 
            36982983 
        })
    }
}) 

map.nodes[37646159] = Treasure({
    quest = 61068,
    note = L['darkreach_supplies'],
    rewards = {
        Achievement({id = 14313, criteria = 50045}),
        Transmog({item = 179593, slot = L['cloth']}), 
        Transmog({item = 179594, slot = L['leather']}) 
    },
    pois = {Path({37646159, 37166279, 36686399, 36196520})}
}) 

map.nodes[41953253] = Treasure({
    quest = 61147,
    note = L['desiccated_moth'],
    rewards = {
        Achievement({id = 14313, criteria = 50040}),
        Pet({item = 180640, id = 2911}) 
    },
    pois = {
        POI({41413161}), 
        POI({31763247, 36445960}) 
    }
}) 

map.nodes[37643706] = Treasure({
    quest = 61070,
    note = L['dreamsong_heart'],
    rewards = {
        Achievement({id = 14313, criteria = 50041}),
        Transmog({item = 179510, slot = L['warglaive']}) 
    },
    pois = {
        POI({38013631}) 
    }
}) 

map.nodes[44827587] = Treasure({
    quest = 61175,
    note = L['elusive_faerie_cache'],
    rewards = {
        Achievement({id = 14313, criteria = 50043}),
        Transmog({item = 179512, slot = L['1h_sword']}), 
        Toy({item = 184490}) 
    },
    pois = {
        POI({46497011}), 
        Path({
            44827587, 44477530, 44417436, 44647334, 44877246, 45057161,
            45417087, 45837033, 46497011
        }) 
    }
}) 

map.nodes[36422506] = Treasure({
    quest = 62259,
    note = L['enchanted_dreamcatcher'],
    rewards = {
        Achievement({id = 14313, criteria = 50042}),
        Item({item = 183129, quest = 62259}) 
    }
}) 

map.nodes[49715589] = Treasure({
    quest = 61073,
    note = L['faerie_trove'],
    rewards = {
        Achievement({id = 14313, criteria = 50035}),
        Pet({item = 182673, id = 3022}) 
    }
}) 

map.nodes[67803462] = Treasure({
    quest = 61165,
    note = L['harmonic_chest'],
    rewards = {
        Achievement({id = 14313, criteria = 50036}),
        Transmog({item = 179565, slot = L['offhand']}), 
        Toy({item = 184489}) 
    }
}) 

map.nodes[48213927] = Treasure({
    quest = 61067,
    note = L['hearty_dragon_plume'],
    rewards = {
        Achievement({id = 14313, criteria = 50037}), Toy({item = 182729}) 
    },
    pois = {POI({46424032, 48964102, 50084159})}
}) 

map.nodes[48282031] = Treasure({
    quest = 62187,
    rewards = {
        Achievement({id = 14313, criteria = 50032}),
        Item({item = 182731, quest = 62187}) 
    }
}) 

map.nodes[31764100] = Treasure({
    quest = {61080, 61081, 61084, 61085, 61086},
    questCount = true,
    note = L['playful_vulpin_note'],
    rewards = {
        Achievement({id = 14313, criteria = 50038}),
        Pet({item = 180645, id = 2905}) 
    },
    pois = {
        POI({
            31764100, 31854363, 32604292, 34104500, 40082870, 40722741,
            40945156, 41312874, 41902742, 41374979, 50215353, 51165507,
            65222265, 67162888, 67553191, 69003036, 70143004, 72393146
        }) 
    }
}) 

map.nodes[76672974] = Treasure({
    quest = 62186,
    note = L['swollen_anima_seed'],
    rewards = {
        Achievement({id = 14313, criteria = 50034}),
        Item({item = 182730, quest = 62186}) 
    }
}) 

map.nodes[26285897] = Treasure({
    quest = 61192, 
    label = L['tame_gladerunner'],
    note = L['tame_gladerunner_note'],
    rewards = {
        Mount({item = 180727, id = 1360}) 
    },
    pois = {
        Path({
            32545304, 32005370, 31345426, 30745484, 30115532, 29455591,
            29735683, 30015767, 29335798, 29385915, 28725860, 28205819,
            27515788, 26985831, 26285897
        })
    }
}) 

map.nodes[52943729] = Treasure({
    quest = 61065,
    rewards = {
        Achievement({id = 14313, criteria = 50033}),
        Pet({item = 180642, id = 2909}) 
    }
}) 


map.nodes[34224452] = PetBattle({
    id = 175778,
    rewards = {Achievement({id = 14881, criteria = 51048})}
}) 

map.nodes[26546222] = PetBattle({
    id = 175779,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 14881, criteria = 51049})}
}) 

map.nodes[49884175] = PetBattle({
    id = 175780,
    note = L['in_small_cave'],
    rewards = {Achievement({id = 14881, criteria = 51050})}
}) 

map.nodes[39956449] = PetBattle({
    id = 173376,
    rewards = {Achievement({id = 14625, criteria = 49404})}
}) 

map.nodes[40192880] = PetBattle({
    id = 173381,
    rewards = {Achievement({id = 14625, criteria = 49402})}
}) 

map.nodes[51274406] = PetBattle({
    id = 173377,
    note = L['faryl_note'],
    rewards = {
        Achievement({id = 14625, criteria = 49403}), ns.reward.Spacer(),
        Achievement({id = 14868, criteria = 11, oneline = true}), 
        Achievement({id = 14869, criteria = 11, oneline = true}), 
        Achievement({id = 14870, criteria = 11, oneline = true}), 
        Achievement({id = 14871, criteria = 11, oneline = true}), 
        Achievement({id = 14872, criteria = 11, oneline = true}), 
        Achievement({id = 14873, criteria = 11, oneline = true}), 
        Achievement({id = 14874, criteria = 11, oneline = true}), 
        Achievement({id = 14875, criteria = 11, oneline = true}), 
        Achievement({id = 14876, criteria = 11, oneline = true}), 
        Achievement({id = 14877, criteria = 11, oneline = true}) 
    }
}) 

map.nodes[58205690] = PetBattle({
    id = 173372,
    note = L['glitterdust_note'],
    rewards = {
        Achievement({id = 14625, criteria = 49405}), ns.reward.Spacer(),
        Achievement({id = 14868, criteria = 10, oneline = true}), 
        Achievement({id = 14869, criteria = 10, oneline = true}), 
        Achievement({id = 14870, criteria = 10, oneline = true}), 
        Achievement({id = 14871, criteria = 10, oneline = true}), 
        Achievement({id = 14872, criteria = 10, oneline = true}), 
        Achievement({id = 14873, criteria = 10, oneline = true}), 
        Achievement({id = 14874, criteria = 10, oneline = true}), 
        Achievement({id = 14875, criteria = 10, oneline = true}), 
        Achievement({id = 14876, criteria = 10, oneline = true}), 
        Achievement({id = 14877, criteria = 10, oneline = true}) 
    }
}) 


local Tale = Class('Tale', Collectible, {
    icon = 355498,
    note = L['lost_book_note'],
    group = ns.groups.FAERIE_TALES,
    pois = {
        POI({63622274}) 
    },
    IsCollected = function(self)
        if ns.PlayerHasItem(self.rewards[2].item) then return true end
        return Collectible.IsCollected(self)
    end
})

local MEANDERING = Tale({
    id = 174721,
    rewards = {
        Achievement({id = 14788, criteria = 50012}),
        Item({item = 183877, quest = 62619})
    },
    pois = {
        Path({
            53054452, 53544400, 54204350, 54674267, 54974164, 55444087,
            56044040, 56684009, 57253957, 57573871, 58013798, 58603759, 58913716
        })
    }
}) 

local WANDERING = Tale({
    id = 174723,
    rewards = {
        Achievement({id = 14788, criteria = 50013}),
        Item({item = 183878, quest = 62620})
    }
}) 

local ESCAPIST = Tale({
    id = 174724,
    rewards = {
        Achievement({id = 14788, criteria = 50014}),
        Item({item = 183879, quest = 62621})
    }
}) 

local JOURNAL = Tale({
    id = 174725,
    rewards = {
        Achievement({id = 14788, criteria = 50015}),
        Item({item = 183880, quest = 62622})
    }
}) 

local NAUGHTY = Tale({
    id = 174726,
    rewards = {
        Achievement({id = 14788, criteria = 50016}),
        Item({item = 183881, quest = 62623})
    }
}) 

map.nodes[56044040] = MEANDERING

map.nodes[30004480] = WANDERING
map.nodes[35602680] = WANDERING
map.nodes[36404800] = WANDERING
map.nodes[37894005] = WANDERING

map.nodes[32603160] = ESCAPIST
map.nodes[40004460] = ESCAPIST
map.nodes[40602760] = ESCAPIST
map.nodes[40944230] = ESCAPIST

map.nodes[40094168] = JOURNAL
map.nodes[49664016] = JOURNAL
map.nodes[50202500] = JOURNAL
map.nodes[50174187] = JOURNAL
map.nodes[56002100] = JOURNAL

map.nodes[24755197] = NAUGHTY
map.nodes[33605740] = NAUGHTY
map.nodes[39806560] = NAUGHTY
map.nodes[51005480] = NAUGHTY


local Beast = Class('Beast', Collectible,
    {group = ns.groups.WILD_HUNTING, icon = 1604164})

map.nodes[37695691] = Beast({
    id = 161889,
    rewards = {Achievement({id = 14779, criteria = 1})},
    pois = {POI({39005420, 37805620})}
}) 

map.nodes[64532423] = Beast({
    id = 170734,
    rewards = {Achievement({id = 14779, criteria = 2})},
    pois = {POI({62402560, 58003260, 58403100})}
}) 

map.nodes[61515031] = Beast({
    id = 163093,
    rewards = {Achievement({id = 14779, criteria = 3})},
    pois = {POI({61405540, 56205260, 57005440})}
}) 

map.nodes[60513860] = Beast({
    id = 166073,
    rewards = {Achievement({id = 14779, criteria = 4})},
    pois = {POI({58604620, 55804540, 56804280})}
}) 

map.nodes[42685872] = Beast({
    id = 161917,
    rewards = {Achievement({id = 14779, criteria = 5})},
    pois = {POI({39005540, 38205700, 38405340})}
}) 

map.nodes[47644329] = Beast({
    id = 167503,
    rewards = {Achievement({id = 14779, criteria = 6})},
    pois = {POI({50004160, 45404860, 45804640})}
}) 

map.nodes[58075778] = Beast({
    id = 170856,
    rewards = {Achievement({id = 14779, criteria = 7})},
    pois = {POI({58005660, 55606520, 56206080})}
}) 

map.nodes[39693429] = Beast({
    id = 169750,
    rewards = {Achievement({id = 14779, criteria = 8})},
    pois = {POI({39603420, 35203340, 35403520})}
}) 

map.nodes[35463705] = Beast({
    id = 169819,
    rewards = {Achievement({id = 14779, criteria = 9})},
    pois = {POI({32403020, 32603180, 33203640})}
}) 

map.nodes[36033849] = Beast({
    id = 169768,
    rewards = {Achievement({id = 14779, criteria = 10})},
    pois = {POI({36003860, 35803500, 37004000})}
}) 

map.nodes[66075119] = Beast({
    id = 165912,
    rewards = {Achievement({id = 14779, criteria = 11})},
    pois = {POI({65205640, 65005280, 65205860})}
}) 

map.nodes[65205280] = Beast({
    id = 158946,
    rewards = {Achievement({id = 14779, criteria = 12})},
    pois = {POI({67403240, 65855157, 65405080})}
}) 


map.nodes[51906120] = Squirrel({
    id = 169979,
    rewards = {Achievement({id = 14731, criteria = 50254})},
    pois = {
        POI({
            56604600, 57204680, 58404640, 58404660, 58604640, 58604660,
            59003720, 60203740, 60403840, 60403860, 60404040, 60404060,
            60603840, 60603960, 60604060, 61004600, 61204180, 61403620,
            61403680, 61403940, 61404280, 61603620, 61603940, 61603960,
            61604280, 62204560, 62404480, 62604460, 62804220, 63004360,
            63004800, 63204660, 63404280, 63404600, 63404860, 63604600,
            63604780, 63804140, 63804260, 63804700, 64204220, 64204880,
            64604220, 64604700, 64604940, 64605520, 64804820, 64805140,
            65004140, 65405300, 65604220, 65605200, 65804820, 66004920,
            66005000, 66203720, 66204120, 66404020, 66803720, 67003940,
            67004080, 67203840, 67403980, 67603980, 67803760, 68003720, 69203780
        })
    }
}) 

map.nodes[40802810] = Squirrel({
    id = 166973,
    rewards = {Achievement({id = 14731, criteria = 50255})},
    pois = {POI({40202880, 40602740, 40802760, 42002740})}
}) 

map.nodes[35205750] = Squirrel({
    id = 174837,
    rewards = {Achievement({id = 14731, criteria = 50256})},
    pois = {
        POI({
            32405300, 33405700, 33605200, 33605320, 34405540, 35205740,
            35205760, 58404720, 58604720
        })
    }
}) 


local WildseedSpirit = Class('WildseedSpirit', Node,
    {scale = 1.5, group = ns.groups.WILDSEED_SPIRITS})

tqc.nodes[26504100] = WildseedSpirit({
    label = L['martial_spirit_label'],
    icon = 3528296,
    rewards = ({
        Section(L['0x_wildseed_root_grain']), Item({item = 180974}), 
        ns.reward.Spacer(), Section(L['1x_wildseed_root_grain']),
        Transmog({item = 181321, slot = L['wand']}), 
        Transmog({item = 181327, slot = L['1h_mace']}), 
        Transmog({item = 181329, slot = L['2h_sword']}), 
        Item({item = 180975}), 
        ns.reward.Spacer(), Section(L['2x_wildseed_root_grain']),
        Transmog({item = 181323, slot = L['staff']}), 
        Transmog({item = 181325, slot = L['dagger']}), 
        Transmog({item = 181326, slot = L['dagger']}), 
        Transmog({item = 181328, slot = L['1h_sword']}), 
        Transmog({item = 181330, slot = L['warglaive']}), 
        Transmog({item = 181331, slot = L['shield']}), 
        Pet({item = 181264, id = 2954}), 
        Pet({item = 181168, id = 2945}), 
        Item({item = 180976}), 
        ns.reward.Spacer(), Section(L['4x_wildseed_root_grain']),
        Transmog({item = 181320, slot = L['crossbow']}), 
        Transmog({item = 181322, slot = L['offhand']}), 
        Transmog({item = 181310, slot = L['cloak']}), 
        Mount({item = 181300, id = 1408}), 
        Item({item = 180977}), 
        Achievement({
            id = 14676,
            criteria = ({
                id = 51504,
                qty = true,
                suffix = L['divine_martial_spirit']
            })
        })
    })
}) 

tqc.nodes[29504100] = WildseedSpirit({
    label = L['dutiful_spirit_label'],
    icon = 3528288,
    rewards = ({
        Section(L['0x_wildseed_root_grain']), Item({item = 180974}), 
        ns.reward.Spacer(), Section(L['1x_wildseed_root_grain']),
        Transmog({item = 181225, slot = L['crossbow']}), 
        Transmog({item = 181226, slot = L['warglaive']}), 
        Transmog({item = 181232, slot = L['2h_sword']}), 
        Transmog({item = 181234, slot = L['dagger']}), 
        Item({item = 180975}), 
        ns.reward.Spacer(), Section(L['2x_wildseed_root_grain']),
        Transmog({item = 181228, slot = L['polearm']}), 
        Transmog({item = 181229, slot = L['offhand']}), 
        Transmog({item = 181230, slot = L['fist']}), 
        Transmog({item = 181233, slot = L['1h_mace']}), 
        Pet({item = 180814, id = 2933}), 
        Pet({item = 180815, id = 2931}), 
        Item({item = 180976}), 
        ns.reward.Spacer(), Section(L['4x_wildseed_root_grain']),
        Transmog({item = 181227, slot = L['shield']}), 
        Transmog({item = 181231, slot = L['dagger']}), 
        Transmog({item = 181235, slot = L['1h_mace']}), 
        Transmog({item = 181310, slot = L['cloak']}), 
        Mount({item = 181317, id = 1413}), 
        Item({item = 180977}), 
        Achievement({
            id = 14676,
            criteria = ({
                id = 51505,
                qty = true,
                suffix = L['divine_dutiful_spirit']
            })
        })
    })
}) 

tqc.nodes[26504550] = WildseedSpirit({
    label = L['prideful_spirit_label'],
    icon = 3528312,
    rewards = ({
        Section(L['0x_wildseed_root_grain']), Item({item = 180974}), 
        ns.reward.Spacer(), Section(L['1x_wildseed_root_grain']),
        Transmog({item = 180955, slot = L['polearm']}), 
        Transmog({item = 180956, slot = L['gun']}), 
        Transmog({item = 180957, slot = L['warglaive']}), 
        Transmog({item = 180963, slot = L['offhand']}), 
        Item({item = 180975}), 
        ns.reward.Spacer(), Section(L['2x_wildseed_root_grain']),
        Transmog({item = 180954, slot = L['staff']}), 
        Transmog({item = 180959, slot = L['dagger']}), 
        Transmog({item = 180960, slot = L['2h_mace']}), 
        Transmog({item = 180964, slot = L['shield']}), 
        Pet({item = 180603, id = 2904}), 
        Pet({item = 181315, id = 2965}), 
        Item({item = 180976}), 
        ns.reward.Spacer(), Section(L['4x_wildseed_root_grain']),
        Transmog({item = 180958, slot = L['1h_sword']}), 
        Transmog({item = 180961, slot = L['dagger']}), 
        Transmog({item = 180962, slot = L['1h_mace']}), 
        Transmog({item = 181310, slot = L['cloak']}), 
        Mount({item = 181316, id = 1376}), 
        Item({item = 180977}), 
        Achievement({
            id = 14676,
            criteria = ({
                id = 51506,
                qty = true,
                suffix = L['divine_prideful_spirit']
            })
        })
    })
}) 

tqc.nodes[29504550] = WildseedSpirit({
    label = L['untamed_spirit_label'],
    icon = 3528280,
    rewards = ({
        Section(L['0x_wildseed_root_grain']), Item({item = 180974}), 
        ns.reward.Spacer(), Section(L['1x_wildseed_root_grain']),
        Transmog({item = 179548, slot = L['1h_mace']}), 
        Transmog({item = 179563, slot = L['offhand']}), 
        Item({item = 181313, quest = 62420}), 
        Item({item = 181314, quest = 62421}), 
        Item({item = 180975}), 
        ns.reward.Spacer(), Section(L['2x_wildseed_root_grain']),
        Transmog({item = 179499, slot = L['dagger']}), 
        Transmog({item = 179514, slot = L['1h_sword']}), 
        Transmog({item = 179538, slot = L['2h_mace']}), 
        Transmog({item = 179585, slot = L['bow']}), 
        Transmog({item = 179605, slot = L['shield']}), 
        Transmog({item = 181306, slot = L['cloak']}), 
        Pet({item = 180628, id = 2923}), 
        Pet({item = 180639, id = 2912}), 
        Mount({item = 180414, id = 1355}), 
        Item({item = 180976}), 
        ns.reward.Spacer(), Section(L['4x_wildseed_root_grain']),
        Transmog({item = 179509, slot = L['warglaive']}), 
        Transmog({item = 179516, slot = L['staff']}), 
        Transmog({item = 179533, slot = L['polearm']}), 
        Mount({item = 180726, id = 1392}), 
        Mount({item = 180723, id = 1358}), 
        Transmog({item = 181310, slot = L['cloak']}), 
        Item({item = 180977}), 
        Achievement({
            id = 14676,
            criteria = ({
                id = 51507,
                qty = true,
                suffix = L['divine_untamed_spirit']
            })
        })
    })
}) 


local CatSoul = Soulshape({
    id = 181694,
    icon = 656574,
    note = L['soulshape_cat_note'],
    rewards = {
        Item({item = 187819, quest = 64961, covenant = NIGHTFAE}) 
    }
}) 

map.nodes[65083646] = CatSoul
map.nodes[51836923] = CatSoul
map.nodes[60005513] = CatSoul
map.nodes[51213104] = CatSoul
map.nodes[37593625] = CatSoul
map.nodes[69852732] = CatSoul

hft.nodes[53474971] = Collectible({
    id = 174608,
    icon = 1339013,
    quest = 64938,
    covenant = NIGHTFAE,
    note = L['soulshape_corgi_note']
}) 

hfr.nodes[58006900] = Collectible({
    id = 182093,
    icon = 656577,
    quest = 64982,
    covenant = NIGHTFAE,
    note = L['soulshape_well_fed_cat_note']
}) 


map.nodes[64202360] = Safari.DecayGrub({
    pois = {
        POI({
            57603360, 58003480, 58203180, 58203260, 58403080, 58803000,
            58803600, 58803660, 59003200, 59402880, 59403100, 59603100,
            59603620, 59802980, 59803260, 60202820, 60203500, 60802580,
            60802780, 60803480, 61003040, 61203180, 61402880, 61403280,
            61602360, 61803020, 62202500, 62202740, 62202900, 62402300,
            62602240, 62802540, 62802700, 63202620, 63202860, 63203060,
            63402340, 63402360, 63402840, 63602940, 63802180, 63802640,
            63802660, 63802820, 64202340, 64202360, 64602420, 65402340,
            65602280, 65602480, 65602600, 66002200, 66202700, 67002820,
            67002920, 67202360, 67402260, 68202280, 68803880, 69403020,
            69403120, 69603740, 69603760, 69603920, 70002980, 70003200,
            70203140, 70602620, 70803060, 71002920, 71003660, 71803120,
            72002580, 72202780, 72203700, 72203820, 72602760, 72803380,
            73802780, 74402660, 74602920, 75203000, 75403280, 75803360
        })
    }
}) 

map.nodes[37805200] = Safari.DeepwoodLeaper({
    pois = {
        POI({
            24805300, 25205480, 25805640, 25805780, 26006120, 26006200,
            26605620, 26606140, 27205980, 27405840, 27405940, 27606160,
            27606500, 28405260, 28405640, 28405880, 28605640, 28605720,
            28605840, 28605860, 28606400, 29005400, 29605680, 29806400,
            30006000, 30205920, 30405540, 30405560, 30406200, 30406340,
            31606240, 31606260, 34205780, 34206200, 34206280, 35006120,
            35205480, 35605920, 35805380, 36806220, 37005320, 37405200,
            37605040, 37605060, 37805200, 38006260, 38406380, 38605040,
            38606380, 38806460, 38806560, 39406120, 39406280, 39606280,
            39805040, 40006140, 40006380, 40006460, 40404800, 41406440,
            41406460, 41804980, 41806920, 47806900, 48605720, 48806040,
            49005840, 49005860, 49206840, 49406940, 49406960, 49606940,
            49606960, 50205600, 50205840, 50205860, 50405500, 50605520,
            50806820, 51005360, 51205560, 51605800, 52005200, 52005540,
            52005560, 52405300, 53205080, 53605140, 53606700
        })
    }
}) 

map.nodes[30804980] = Safari.GormRootstinger({
    pois = {
        POI({
            24404800, 24604880, 25405160, 25405300, 25605160, 26805240,
            27204880, 27605160, 28405020, 28405100, 29205040, 29205060,
            29404620, 29604840, 29604900, 29804640, 30004720, 30005040,
            30005060, 30404420, 30804980, 31204540, 31204560, 31204840,
            31204860, 31604640, 31604660, 32005080, 32204940, 32405000,
            33004980, 65405600, 65405740, 65605520, 66005340, 66005640,
            66005740, 66205400, 66605220, 66605520, 66605600, 67005660,
            67205820, 67405120, 67405300, 67605260, 67805800, 68005600,
            68005740, 68005880, 68205400, 68805640, 68805660, 69205340,
            69205420, 69605380, 69605640, 69805720, 70005280, 70205480,
            70605740, 71205360, 71405120, 71405600, 71605320, 71605600,
            71805240, 72205080, 72805220
        })
    }
}) 

map.nodes[53203220] = Safari.Starmoth({
    pois = {
        POI({
            47803840, 48003920, 49203480, 49403700, 49803180, 50003740,
            50203500, 50403140, 50403260, 50403580, 50403880, 50603880,
            50803380, 51003540, 51003600, 51003820, 51203260, 51403700,
            51603200, 51803500, 51803940, 52203720, 52403360, 53002900,
            53003000, 53003440, 53203220, 53203340, 53403460, 53603040,
            53603060, 53603380, 53603460, 54003740, 54003840, 54003940,
            54203200, 54803440, 54803500, 54803680, 55003060, 55203820,
            55403860, 55603600, 55803320, 55803380, 56003900, 56203700,
            56803840, 57003740, 57203880
        })
    }
}) 

map.nodes[52606180] = Safari.TranquilWader({
    pois = {
        POI({
            49805960, 50005680, 50005780, 50405200, 50405940, 50605200,
            50605280, 50606020, 51606000, 51805340, 52005440, 52405460,
            52406140, 52406160, 52606180, 52805540, 52805580, 53005940,
            53005980, 53405420, 53805440, 54005700, 54005760, 54006000,
            54205520, 54405940, 54406060, 54805440, 54805540, 54805560,
            54805840, 54805860, 55005680, 55206000, 55206080, 55605720
        })
    }
}) 

map.nodes[40005900] = Safari.VerdantKit({
    pois = {
        POI({
            37405540, 38405340, 40005900, 40805140, 41204980, 42405640,
            42405660, 42605300, 42605360, 42605460
        })
    }
}) 
