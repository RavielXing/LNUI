local ADDON_NAME, ns = ...
local Class = ns.Class
local Group = ns.Group
local L = ns.locale

local Map = ns.Map

local Collectible = ns.node.Collectible

local Achievement = ns.reward.Achievement
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Reward = ns.reward.Reward
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog


ns.expansion = 9


local ICONS = 'Interface\\Addons\\' .. ADDON_NAME .. '\\artwork\\icons'
local GLOWS = 'Interface\\Addons\\' .. ADDON_NAME .. '\\artwork\\glows'
local function Icon(name) return ICONS .. '\\' .. name .. '.blp' end
local function Glow(name) return GLOWS .. '\\' .. name .. '.blp' end

ns.icons.cov_sigil_ky = {Icon('covenant_kyrian'), nil}
ns.icons.cov_sigil_nl = {Icon('covenant_necrolord'), nil}
ns.icons.cov_sigil_nf = {Icon('covenant_nightfae'), nil}
ns.icons.cov_sigil_vn = {Icon('covenant_venthyr'), nil}
ns.icons.tormentor = {Icon('tormentor'), Glow('tormentor')}



ns.addon:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED', function(...)
    local _, source, _, spellID = ...
    if source == 'player' and (spellID == 321337 or spellID == 335400) then
        C_Timer.After(1, function() ns.addon:Refresh() end)
    end
end)



local GILDED_WADER = Pet({item = 180866, id = 2938}) 

local BLEAKWOOD_CHEST = {Pet({item = 180592, id = 2901})} 
local BROKEN_SKYWARD_BELL = {GILDED_WADER, Toy({item = 184415})} 
local DECAYED_HUSK = {
    Transmog({item = 179593, slot = L['cloth']}), 
    Transmog({item = 179594, slot = L['leather']}) 
}
local GILDED_CHEST = {Toy({item = 184418})} 
local HIDDEN_HOARD = {GILDED_WADER}
local HUNT_SHADEHOUNDS = {Mount({item = 184167, id = 1304})} 
local SECRET_TREASURE = {Pet({item = 180589, id = 2894})} 
local SILVER_STRONGBOX = {GILDED_WADER}
local SLIME_COATED_CRATE = {
    Pet({item = 181262, id = 2952}), 
    Toy({item = 184447}) 
}
local SPOUTING_GROWTH = {Pet({item = 181173, id = 2949})} 

local VIGNETTES = {
    [4173] = SECRET_TREASURE,
    [4174] = SECRET_TREASURE,
    [4175] = SECRET_TREASURE,
    [4176] = SECRET_TREASURE,
    [4177] = SECRET_TREASURE,
    [4178] = SECRET_TREASURE,
    [4179] = SECRET_TREASURE,
    [4180] = SECRET_TREASURE,
    [4181] = SECRET_TREASURE,
    [4182] = SECRET_TREASURE,
    [4202] = SPOUTING_GROWTH,
    [4212] = BLEAKWOOD_CHEST,
    [4214] = GILDED_CHEST,
    [4217] = DECAYED_HUSK,
    [4218] = DECAYED_HUSK,
    [4219] = DECAYED_HUSK,
    [4220] = DECAYED_HUSK,
    [4221] = DECAYED_HUSK,
    [4239] = BROKEN_SKYWARD_BELL,
    [4240] = BROKEN_SKYWARD_BELL,
    [4241] = BROKEN_SKYWARD_BELL,
    [4242] = BROKEN_SKYWARD_BELL,
    [4243] = BROKEN_SKYWARD_BELL,
    [4263] = SILVER_STRONGBOX,
    [4264] = SILVER_STRONGBOX,
    [4265] = SILVER_STRONGBOX,
    [4266] = SILVER_STRONGBOX,
    [4267] = SILVER_STRONGBOX,
    [4268] = SILVER_STRONGBOX,
    [4269] = SILVER_STRONGBOX,
    [4270] = SILVER_STRONGBOX,
    [4271] = SILVER_STRONGBOX,
    [4272] = SILVER_STRONGBOX,
    [4273] = SILVER_STRONGBOX,
    [4275] = BROKEN_SKYWARD_BELL,
    [4276] = HIDDEN_HOARD,
    [4277] = HIDDEN_HOARD,
    [4278] = HIDDEN_HOARD,
    [4279] = HIDDEN_HOARD,
    [4280] = HIDDEN_HOARD,
    [4281] = HIDDEN_HOARD,
    [4362] = SPOUTING_GROWTH,
    [4363] = SPOUTING_GROWTH,
    [4366] = SLIME_COATED_CRATE,
    [4460] = HUNT_SHADEHOUNDS,
    [4577] = SILVER_STRONGBOX
}

ns.hook.Vignette({
    vignetteIDs = VIGNETTES,
    rewardsSpaceBefore = true,
    rewardsSpaceAfter = false
})


ns.covenants = {
    KYR = {id = 1, icon = 'cov_sigil_ky', assault = 63824},
    VEN = {id = 2, icon = 'cov_sigil_vn', assault = 63822},
    FAE = {id = 3, icon = 'cov_sigil_nf', assault = 63823},
    NEC = {id = 4, icon = 'cov_sigil_nl', assault = 63543}
}

local function ProcessCovenant(node)
    local covenant = node.covenant or node.assault
    if not covenant then return end
    if node._covenantProcessed then return end

    local name = C_Covenants.GetCovenantData(covenant.id).name
    local str = node.covenant and L['covenant_required'] or
                    L['cov_assault_only']
    local subl = ns.color.Orange(string.format(str, name))
    local ricon = ns.GetIconLink(covenant.icon, 13)

    if not node.getters.rlabel then
        node.rlabel = node.rlabel and node.rlabel .. ' ' .. ricon or ricon
    end
    node.sublabel = node.sublabel and subl .. '\n' .. node.sublabel or subl
    node._covenantProcessed = true
end

function Reward:GetCategoryIcon()
    return self.covenant and ns.GetIconPath(self.covenant.icon)
end

function Reward:IsObtainable()
    if self.covenant then
        if self.covenant.id ~= C_Covenants.GetActiveCovenantID() then
            return false
        end
    end
    return true
end


ns.groups.ANIMA_SHARD = Group('anima_shard', 'crystal_b', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14339
})
ns.groups.BLESSINGS = Group('blessings', 1022951, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14767
})
ns.groups.BONUS_BOSS = Group('bonus_boss', 3586457, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14660
})
ns.groups.CARRIAGE = Group('carriages', 'horseshoe_g', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14771
})
ns.groups.CODE_CREATURE = Group('code_creature', 348545, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 15211
})
ns.groups.CONCORDANCES = Group('concordances', 4238797,
    {defaults = ns.GROUP_HIDDEN})
ns.groups.COVENANT_ASSAULTS = Group('covenant_assaults', 236352,
    {defaults = ns.GROUP_HIDDEN})
ns.groups.CRYPT_COUTURE = Group('crypt_couture', 237274, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14763
})
ns.groups.CRYPT_KICKER = Group('crypt_kicker', 236399, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14273
})
ns.groups.DREDBATS = Group('dredbats', 'flight_point_g', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14769
})
ns.groups.ECHOED_JIROS = Group('echoed_jiros', 'peg_gn',
    {defaults = ns.GROUP_HIDDEN})
ns.groups.EXILE_TALES = Group('exile_tales', 4072784, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 15509
})
ns.groups.FAERIE_TALES = Group('faerie_tales', 355498, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14788
})
ns.groups.FUGITIVES = Group('fugitives', 236247, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14274
})
ns.groups.GRAPPLES = Group('grapples', 'peg_bk', {defaults = ns.GROUP_HIDDEN})
ns.groups.HELGARDE_CACHE = Group('helgarde_cache', 'chest_gy',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.HYMNS = Group('hymns', 'scroll', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14768
})
ns.groups.INQUISITORS = Group('inquisitors', 3528307, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14276
})
ns.groups.INVASIVE_MAWSHROOM = Group('invasive_mawshroom', 134534,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.KORTHIA_SHARED = Group('korthia_dailies', 1506458,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.MAWSWORN_BLACKGUARD = Group('mawsworn_blackguard', 236173, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14742
})
ns.groups.MAWSWORN_CACHE = Group('mawsworn_cache', 3729814,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.MAWSWORN_SUPPLY_CACHE = Group('mawsworn_supply_cache', 'chest_bk',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.NEST_MATERIALS = Group('nest_materials', 136064,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.NILGANIHMAHT_MOUNT = Group('nilganihmaht', 1391724,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.PROTO_MATERIALS = Group('proto_materials', 838813, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 15229
})
ns.groups.PROTOFORM_SCHEMATICS = Group('protoform_schematics', 4217590,
    {defaults = ns.GROUP_HIDDEN})
ns.groups.PUZZLE_CACHE = Group('puzzle_caches', 'star_chest_g',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.RIFT_HIDDEN_CACHE = Group('rift_hidden_cache', 'chest_bk',
    {defaults = ns.GROUP_ALPHA75})
ns.groups.RIFT_PORTAL = Group('rift_portal', 'portal_gy')
ns.groups.RIFTBOUND_CACHE = Group('riftbound_cache', 'chest_bk',
    {defaults = ns.GROUP_ALPHA75})
ns.groups.RIFTSTONE = Group('riftstone', 'portal_bl')
ns.groups.SHROUDED_CYPHER = Group('shrouded_cyphers', 'chest_pp',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.SINRUNNER = Group('sinrunners', 'horseshoe_o', {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14770
})
ns.groups.SLIME_CAT = Group('slime_cat', 3732497, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14634
})
ns.groups.SQUIRRELS = Group('squirrels', 237182, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14731
})
ns.groups.STYGIAN_CACHES = Group('stygian_caches', 'chest_nv',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.STYGIA_NEXUS = Group('stygia_nexus', 'peg_gn',
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.VESPERS = Group('vespers', 3536181, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14734
})
ns.groups.WILD_HUNTING = Group('wild_hunting', 1604164, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14779
})
ns.groups.WILDSEED_SPIRITS = Group('wildseed_spirits', 895888,
    {defaults = ns.GROUP_HIDDEN})
ns.groups.ZERETH_CACHE = Group('zereth_caches', 3950362,
    {defaults = ns.GROUP_HIDDEN75})
ns.groups.ZOVAAL_VAULT = Group('zovault', 'star_chest_g',
    {defaults = ns.GROUP_ALPHA75})

ns.groups.ANIMA_VESSEL = Group('anima_vessel', 'chest_tl', {
    defaults = ns.GROUP_ALPHA75,
    IsEnabled = function(self)
        if not C_QuestLog.IsQuestFlaggedCompleted(64061) then
            return false
        end
        return Group.IsEnabled(self)
    end
})

ns.groups.BROKEN_MIRROR = Group('broken_mirror', 3854020, {
    defaults = ns.GROUP_ALPHA75,
    IsEnabled = function(self)
        if C_Covenants.GetActiveCovenantID() ~= 2 then return false end
        if not C_QuestLog.IsQuestFlaggedCompleted(59740) then
            return false
        end
        return Group.IsEnabled(self)
    end
})

ns.groups.RELIC = Group('relic', 'star_chest_b', {
    defaults = ns.GROUP_ALPHA75,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 14734,
    IsEnabled = function(self)
        if not C_QuestLog.IsQuestFlaggedCompleted(64506) then
            return false
        end
        return Group.IsEnabled(self)
    end
})

ns.groups.CORELESS_AUTOMA = Group('coreless_automa', 4327618, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.ACHIEVEMENT,
    achievement = 15542,
    IsEnabled = function(self)
        if not C_QuestLog.IsQuestFlaggedCompleted(65700) then
            return false
        end
        return Group.IsEnabled(self)
    end
})

ns.groups.SAFARI = Group('safari', 3046536, {
    defaults = ns.GROUP_HIDDEN,
    type = ns.group_types.COLLECTIBLE,
    achievement = 15542
})


local Soulshape = Class('Soulshape', Collectible, {
    covenant = ns.covenants.FAE,
    IsEnabled = function(self)
        if C_Covenants.GetActiveCovenantID() ~= ns.covenants.FAE.id then
            return false
        end
        return Collectible.IsEnabled(self)
    end
})

ns.node.Soulshape = Soulshape


local Squirrel = Class('Squirrel', Collectible, {
    group = ns.groups.SQUIRRELS,
    icon = 237182,
    note = L['squirrels_note']
})

ns.node.Squirrel = Squirrel


local SLMap = Class('ShadowlandsMap', Map)

function SLMap:Prepare()
    Map.Prepare(self)
    for coord, node in pairs(self.nodes) do
        ProcessCovenant(node)
    end
end

ns.Map = SLMap


local RiftMap = Class('RiftMap', SLMap)

function RiftMap:Prepare()
    SLMap.Prepare(self)

    self.rifted = false
    for i, spellID in ipairs {352795, 354870} do
        if AuraUtil.FindAuraByName(ns.api.GetSpellInfo(spellID), 'player') then
            self.rifted = true
        end
    end
end

function RiftMap:CanDisplay(node, coord, minimap)
    if self.rifted and not node.rift then return false end
    if not self.rifted and node.rift == 1 then return false end
    return SLMap.CanDisplay(self, node, coord, minimap)
end

ns.RiftMap = RiftMap


local Venari = Class('Venari', ns.requirement.Requirement)

function Venari:Initialize(quest)
    self.text = L['venari_upgrade']
    self.quest = quest
end

function Venari:IsMet() return C_QuestLog.IsQuestFlaggedCompleted(self.quest) end

ns.requirement.Venari = Venari


local Safari = Class('Safari', Collectible,
    {icon = 'paw_g', group = ns.groups.SAFARI})

ns.node.Safari = {
    AnimatedCruor = Class('AnimatedCruor', Safari, {
        id = 175023,
        rewards = {
            Achievement({id = 14867, criteria = 50923, oneline = true}),
            Pet({id = 3051})
        }
    }),
    BleakSkitterer = Class('BleakSkitterer', Safari, {
        id = 175022,
        rewards = {
            Achievement({id = 14867, criteria = 50926, oneline = true}),
            Pet({id = 3050})
        }
    }),
    Clutch = Class('Clutch', Safari, {
        id = 172130,
        rewards = {
            Achievement({id = 14867, criteria = 50922, oneline = true}),
            Pet({id = 2950})
        }
    }),
    CopperfurKit = Class('CopperfurKit', Safari, {
        id = 171702,
        rewards = {
            Achievement({id = 14867, criteria = 50916, oneline = true}),
            Pet({id = 2936})
        }
    }),
    Crawbat = Class('Crawbat', Safari, {
        id = 176024,
        rewards = {
            Achievement({id = 14867, criteria = 51096, oneline = true}),
            Pet({id = 3083})
        }
    }),
    DecayGrub = Class('DecayGrub', Safari, {
        id = 176020,
        rewards = {
            Achievement({id = 14867, criteria = 51094, oneline = true}),
            Pet({id = 3081})
        }
    }),
    DeepwoodLeaper = Class('DeepwoodLeaper', Safari, {
        id = 173590,
        rewards = {
            Achievement({id = 14867, criteria = 50921, oneline = true}),
            Pet({id = 3021})
        }
    }),
    DuskyDredwingPup = Class('DuskyDredwingPup', Safari, {
        id = 171149,
        rewards = {
            Achievement({id = 14867, criteria = 50907, oneline = true}),
            Pet({id = 2902})
        }
    }),
    FledglingTeroclaw = Class('FledglingTeroclaw', Safari, {
        id = 171567,
        rewards = {
            Achievement({id = 14867, criteria = 50911, oneline = true}),
            Pet({id = 2926})
        }
    }),
    FlutteringGlimmerfly = Class('FlutteringGlimmerfly', Safari, {
        id = 171664,
        rewards = {
            Achievement({id = 14867, criteria = 50913, oneline = true}),
            Pet({id = 2927})
        }
    }),
    GlimmerpoolHatchling = Class('GlimmerpoolHatchling', Safari, {
        id = 171670,
        rewards = {
            Achievement({id = 14867, criteria = 50917, oneline = true}),
            Pet({id = 2930})
        }
    }),
    GormRootstinger = Class('GormRootstinger', Safari, {
        id = 171229,
        rewards = {
            Achievement({id = 14867, criteria = 50919, oneline = true}),
            Pet({id = 2919})
        }
    }),
    LostSoul = Class('LostSoul', Safari, {
        id = 171123,
        rewards = {
            Achievement({id = 14867, criteria = 50906, oneline = true}),
            Pet({id = 2895})
        }
    }),
    MireCreeper = Class('MireCreeper', Safari, {
        id = 173555,
        rewards = {
            Achievement({id = 14867, criteria = 50909, oneline = true}),
            Pet({id = 3014})
        }
    }),
    NecroraySpawnling = Class('NecroraySpawnling', Safari, {
        id = 175024,
        rewards = {
            Achievement({id = 14867, criteria = 50924, oneline = true}),
            Pet({id = 3052})
        }
    }),
    PulsatingMaggot = Class('PulsatingMaggot', Safari, {
        id = 175021,
        rewards = {
            Achievement({id = 14867, criteria = 50925, oneline = true}),
            Pet({id = 3049})
        }
    }),
    RosetippedSpiderling = Class('RosetippedSpiderling', Safari, {
        id = 173506,
        rewards = {
            Achievement({id = 14867, criteria = 50910, oneline = true}),
            Pet({id = 3007})
        }
    }),
    RustfurKit = Class('RustfurKit', Safari, {
        id = 171703,
        rewards = {
            Achievement({id = 14867, criteria = 50915, oneline = true}),
            Pet({id = 2937})
        }
    }),
    Starmoth = Class('Starmoth', Safari, {
        id = 176021,
        rewards = {
            Achievement({id = 14867, criteria = 51095, oneline = true}),
            Pet({id = 3082})
        }
    }),
    TranquilWader = Class('TranquilWader', Safari, {
        id = 171228,
        rewards = {
            Achievement({id = 14867, criteria = 50920, oneline = true}),
            Pet({id = 2924})
        }
    }),
    VerdantKit = Class('VerdantKit', Safari, {
        id = 176019,
        rewards = {
            Achievement({id = 14867, criteria = 51093, oneline = true}),
            Pet({id = 3080})
        }
    }),
    VibrantGlimmerfly = Class('VibrantGlimmerfly', Safari, {
        id = 171668,
        rewards = {
            Achievement({id = 14867, criteria = 50912, oneline = true}),
            Pet({id = 2929})
        }
    }),
    WaderChick = Class('WaderChick', Safari, {
        id = 171712,
        rewards = {
            Achievement({id = 14867, criteria = 50914, oneline = true}),
            Pet({id = 2939})
        }
    }),
    WildEtherwyrm = Class('WildEtherwyrm', Safari, {
        id = 171666,
        rewards = {
            Achievement({id = 14867, criteria = 50918, oneline = true}),
            Pet({id = 2943})
        }
    }),
    WitheringCreeper = Class('WitheringCreeper', Safari, {
        id = 173556,
        rewards = {
            Achievement({id = 14867, criteria = 50908, oneline = true}),
            Pet({id = 3015})
        }
    })
}


ns.hooks.worldquest.Add(ns.groups.RARE, {
    [61813] = { 
        Transmog({item = 184170, slot = L['cloth']}), 
        Transmog({item = 184136, slot = L['leather']}), 
        Transmog({item = 184125, slot = L['mail']}), 
        Transmog({item = 184139, slot = L['plate']}), 
        Transmog({item = 184132, slot = L['plate']}), 
        Transmog({item = 184141, slot = L['cloak']}) 
    },
    [66614] = { 
        Transmog({item = 184170, slot = L['cloth']}), 
        Transmog({item = 184136, slot = L['leather']}), 
        Transmog({item = 184125, slot = L['mail']}), 
        Transmog({item = 184139, slot = L['plate']}), 
        Transmog({item = 184132, slot = L['plate']}), 
        Transmog({item = 184141, slot = L['cloak']}) 
    },
    [61816] = { 
        Transmog({item = 184133, slot = L['cloth']}), 
        Transmog({item = 184140, slot = L['leather']}), 
        Transmog({item = 184128, slot = L['mail']}), 
        Transmog({item = 184173, slot = L['mail']}), 
        Transmog({item = 184135, slot = L['plate']}) 
    },
    [66617] = { 
        Transmog({item = 184133, slot = L['cloth']}), 
        Transmog({item = 184140, slot = L['leather']}), 
        Transmog({item = 184128, slot = L['mail']}), 
        Transmog({item = 184173, slot = L['mail']}), 
        Transmog({item = 184135, slot = L['plate']}) 
    },
    [61815] = { 
        Transmog({item = 184127, slot = L['cloth']}), 
        Transmog({item = 184172, slot = L['leather']}), 
        Transmog({item = 184129, slot = L['leather']}), 
        Transmog({item = 184126, slot = L['mail']}), 
        Transmog({item = 184138, slot = L['plate']}) 
    },
    [66616] = { 
        Transmog({item = 184127, slot = L['cloth']}), 
        Transmog({item = 184172, slot = L['leather']}), 
        Transmog({item = 184129, slot = L['leather']}), 
        Transmog({item = 184126, slot = L['mail']}), 
        Transmog({item = 184138, slot = L['plate']}) 
    },
    [61814] = { 
        Transmog({item = 184131, slot = L['cloth']}), 
        Transmog({item = 184137, slot = L['cloth']}), 
        Transmog({item = 184130, slot = L['leather']}), 
        Transmog({item = 184134, slot = L['mail']}), 
        Transmog({item = 184171, slot = L['plate']}) 
    },
    [66615] = { 
        Transmog({item = 184131, slot = L['cloth']}), 
        Transmog({item = 184137, slot = L['cloth']}), 
        Transmog({item = 184130, slot = L['leather']}), 
        Transmog({item = 184134, slot = L['mail']}), 
        Transmog({item = 184171, slot = L['plate']}) 
    },
    [64531] = { 
        Transmog({item = 186357, slot = L['cloth']}), 
        Transmog({item = 186355, slot = L['cloth']}), 
        Transmog({item = 186360, slot = L['leather']}), 
        Transmog({item = 186361, slot = L['leather']}), 
        Transmog({item = 186368, slot = L['mail']}), 
        Transmog({item = 186366, slot = L['mail']}), 
        Transmog({item = 186372, slot = L['plate']}), 
        Transmog({item = 186370, slot = L['plate']}) 
    },
    [66618] = { 
        Transmog({item = 186357, slot = L['cloth']}), 
        Transmog({item = 186355, slot = L['cloth']}), 
        Transmog({item = 186360, slot = L['leather']}), 
        Transmog({item = 186361, slot = L['leather']}), 
        Transmog({item = 186368, slot = L['mail']}), 
        Transmog({item = 186366, slot = L['mail']}), 
        Transmog({item = 186372, slot = L['plate']}), 
        Transmog({item = 186370, slot = L['plate']}) 
    },
    [65143] = { 
        Transmog({item = 190621, slot = L['cloth']}), 
        Transmog({item = 190620, slot = L['cloth']}), 
        Transmog({item = 190619, slot = L['leather']}), 
        Transmog({item = 190618, slot = L['leather']}), 
        Transmog({item = 190617, slot = L['mail']}), 
        Transmog({item = 190616, slot = L['mail']}), 
        Transmog({item = 190614, slot = L['plate']}), 
        Transmog({item = 190615, slot = L['plate']}) 
    },
    [66619] = { 
        Transmog({item = 190621, slot = L['cloth']}), 
        Transmog({item = 190620, slot = L['cloth']}), 
        Transmog({item = 190619, slot = L['leather']}), 
        Transmog({item = 190618, slot = L['leather']}), 
        Transmog({item = 190617, slot = L['mail']}), 
        Transmog({item = 190616, slot = L['mail']}), 
        Transmog({item = 190614, slot = L['plate']}), 
        Transmog({item = 190615, slot = L['plate']}) 
    }
})
