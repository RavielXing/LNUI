local ADDON_NAME, ns = ...
local Class = ns.Class
local L = ns.locale
local Map = ns.Map

local Collectible = ns.node.Collectible
local Node = ns.node.Node
local Rare = ns.node.Rare
local RareElite = ns.node.RareElite
local Treasure = ns.node.Treasure
local Vendor = ns.node.Vendor

local WorldsoulMemory = ns.node.WorldsoulMemory

local Achievement = ns.reward.Achievement
local HunterPet = ns.reward.HunterPet
local Item = ns.reward.Item
local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local Recipe = ns.reward.Recipe
local Reputation = ns.reward.Reputation
local Section = ns.reward.Section
local Spacer = ns.reward.Spacer
local Toy = ns.reward.Toy
local Transmog = ns.reward.Transmog

local Entrance = ns.poi.Entrance
local Path = ns.poi.Path
local POI = ns.poi.POI

local ItemStatus = ns.tooltip.ItemStatus


local map = Map({id = 2346, patch = 110100, settings = true})
local trd = ns.maps[2214]


map.nodes[68508078] = Rare({
    id = 230931,
    quest = 84917,
    rewards = {
        Achievement({id = 41216, criteria = 71591}),
        Reputation({id = 2653, gain = 20, quest = 84917}),
        Transmog({item = 235301, slot = L['cloak']}),
        Transmog({item = 235305, slot = L['cloth']}),
        Transmog({item = 235321, slot = L['mail']})
    }
})

map.nodes[25243675] = Rare({
    id = 230934,
    location = L['in_sewer'],
    pois = {Entrance({25453498})},
    quest = 84918,
    rewards = {
        Achievement({id = 41216, criteria = 71592}),
        Reputation({id = 2653, gain = 20, quest = 84918}),
        Transmog({item = 235308, slot = L['cloth']}),
        Transmog({item = 235326, slot = L['leather']})
    }
})

map.nodes[37684448] = Rare({
    id = 230940,
    quest = 84919,
    rewards = {
        Achievement({id = 41216, criteria = 71593}),
        Reputation({id = 2653, gain = 20, quest = 84919}),
        Transmog({item = 235328, slot = L['leather']}),
        Transmog({item = 235355, slot = L['staff']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[36877815] = Rare({
    id = 230946,
    quest = 84920,
    sublabel = L['and_slimesby'],
    rewards = {
        Achievement({id = 41216, criteria = {71595, 71594}}),
        Reputation({id = 2653, gain = 20, quest = 84920}),
        Transmog({item = 235306, slot = L['cloth']}),
        Transmog({item = 235329, slot = L['leather']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[54015023] = Rare({
    id = 230951,
    quest = 84921,
    rewards = {
        Achievement({id = 41216, criteria = 71596}),
        Reputation({id = 2653, gain = 20, quest = 84921}),
        Transmog({item = 235317, slot = L['plate']}),
        Transmog({item = 235353, slot = L['1h_axe']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[41922563] = Rare({
    id = 230979,
    quest = 84922,
    rewards = {
        Achievement({id = 41216, criteria = 71597}),
        Reputation({id = 2653, gain = 20, quest = 84922}),
        Transmog({item = 235356, slot = L['offhand']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235315, slot = L['plate']}),
        Transmog({item = 235322, slot = L['mail']}),
        Transmog({item = 235300, slot = L['cloak']}),
        Transmog({item = 235351, slot = L['1h_sword']})
    }
})

map.nodes[46915565] = Rare({
    id = 230995,
    quest = 84926,
    rewards = {
        Achievement({id = 41216, criteria = 71598}),
        Reputation({id = 2653, gain = 20, quest = 84926}),
        Transmog({item = 235318, slot = L['plate']}),
        Transmog({item = 235324, slot = L['mail']}),
        Transmog({item = 235325, slot = L['leather']})
    }
})

map.nodes[42227735] = Rare({
    id = 231012,
    quest = 84927,
    rewards = {
        Achievement({id = 41216, criteria = 71599}),
        Reputation({id = 2653, gain = 20, quest = 84927}),
        Transmog({item = 235304, slot = L['cloth']}),
        Transmog({item = 235348, slot = L['dagger']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[67333353] = Rare({
    id = 231017,
    quest = 84928,
    rewards = {
        Achievement({id = 41216, criteria = 71600}),
        Reputation({id = 2653, gain = 20, quest = 84928}),
        Transmog({item = 235319, slot = L['mail']}),
        Transmog({item = 235323, slot = L['mail']})
    }
})

map.nodes[41354357] = Rare({
    id = 231288,
    quest = 85004,
    rewards = {
        Achievement({id = 41216, criteria = 71601}),
        Reputation({id = 2653, gain = 20, quest = 85004}),
        Transmog({item = 235307, slot = L['cloth']}),
        Transmog({item = 235314, slot = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[26516830] = RareElite({
    id = 230746,
    quest = 84877,
    vignette = 6593,
    rewards = {
        Achievement({id = 41216, criteria = 71602}),
        Reputation({id = 2653, gain = 50, quest = 84877}),
        Transmog({item = 235309, slot = L['cloth']}),
        Transmog({item = 235350, slot = L['1h_mace']}),
        Transmog({item = 235352, slot = L['wand']})
    }
})

map.nodes[63354975] = RareElite({
    id = 230793,
    quest = 84884,
    vignette = 6594,
    rewards = {
        Achievement({id = 41216, criteria = 71603}),
        Reputation({id = 2653, gain = 50, quest = 84884}),
        Transmog({item = 235313, slot = L['plate']}),
        Transmog({item = 235354, slot = L['polearm']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235315, slot = L['plate']}),
        Transmog({item = 235322, slot = L['mail']}),
        Transmog({item = 235300, slot = L['cloak']}),
        Transmog({item = 235351, slot = L['1h_sword']})
    },
    pois = {Path({63574989, 64085016, 64005291})}
})

map.nodes[52354107] = RareElite({
    id = 230800,
    quest = 84895,
    vignette = 6595,
    rewards = {
        Achievement({id = 41216, criteria = 71604}),
        Reputation({id = 2653, gain = 50, quest = 84895}),
        Transmog({item = 235349, slot = L['1h_mace']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    }
})

map.nodes[58488643] = RareElite({
    id = 230828,
    quest = 84907,
    vignette = 6596,
    rewards = {
        Achievement({id = 41216, criteria = 71605}),
        Reputation({id = 2653, gain = 50, quest = 84907}),
        Transmog({item = 235311, slot = L['plate']}),
        Transmog({item = 235357, slot = L['shield']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235315, slot = L['plate']}),
        Transmog({item = 235322, slot = L['mail']}),
        Transmog({item = 235300, slot = L['cloak']}),
        Transmog({item = 235351, slot = L['1h_sword']})
    }
})

map.nodes[60580989] = RareElite({
    id = 230840,
    quest = 84911,
    rewards = {
        Achievement({id = 41216, criteria = 71606}),
        Reputation({id = 2653, gain = 50, quest = 84911}),
        Transmog({item = 235312, slot = L['plate']}),
        Transmog({item = 235316, slot = L['plate']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235315, slot = L['plate']}),
        Transmog({item = 235322, slot = L['mail']}),
        Transmog({item = 235300, slot = L['cloak']}),
        Transmog({item = 235351, slot = L['1h_sword']})
    },
    vignette = 6597
})

map.nodes[40002232] = RareElite({
    id = 234480,
    note = format(L['complete_event'], 234819),
    quest = 90488,
    vignette = 6689,
    requires = {
        ns.requirement.Reputation(2653, 6, true)
    },
    rewards = {
        Achievement({id = 41216, criteria = 71608}),
        Reputation({id = 2653, gain = 100, quest = 90488}),
        Transmog({item = 235835, type = L['cloak']}),
        Transmog({item = 235836, type = L['2h_sword']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235315, slot = L['plate']}),
        Transmog({item = 235322, slot = L['mail']}),
        Transmog({item = 235300, slot = L['cloak']}),
        Transmog({item = 235351, slot = L['1h_sword']})
    },
    sublabel = format(L['requires_ally'], 2673)
})

map.nodes[32027652] = RareElite({
    id = 234499,
    note = format(L['complete_event'], 234751),
    quest = 90489,
    vignette = {6710, 6694},
    requires = {
        ns.requirement.Reputation(2653, 6, true)
    },
    rewards = {
        Achievement({id = 41216, criteria = 71609}),
        Reputation({id = 2653, gain = 100, quest = 90489}),
        Transmog({item = 235823, type = L['leather']}),
        Transmog({item = 235824, type = L['gun']}),
        Spacer(), Section(L['shared_drops']),
        Transmog({item = 235320, slot = L['mail']}),
        Transmog({item = 235327, slot = L['leather']}),
        Transmog({item = 235310, slot = L['cloth']}),
        Transmog({item = 235347, slot = L['dagger']})
    },
    sublabel = format(L['requires_ally'], 2677)
})

map.nodes[57207860] = RareElite({
    id = 233471,
    note = format(L['complete_event'], 236035),
    quest = 90491,
    vignette = {6667, 6752},
    requires = {
        ns.requirement.Reputation(2653, 6, true)
    },
    rewards = {
        Achievement({id = 41216, criteria = 71610}),
        Reputation({id = 2653, gain = 100, quest = 90491}),
        Transmog({item = 235829, type = L['mail']}),
        Transmog({item = 235830, type = L['mail']}),
        Transmog({item = 235831, type = L['1h_sword']})
    },
    sublabel = format(L['requires_ally'], 2671)
})

map.nodes[64162556] = RareElite({
    id = 233472,
    note = format(L['complete_event'], 234834),
    quest = 90490,
    vignette = {6668, 6753},
    requires = {
        ns.requirement.Reputation(2653, 6, true)
    },
    rewards = {
        Achievement({id = 41216, criteria = 71611}),
        Reputation({id = 2653, gain = 100, quest = 90490}),
        Transmog({item = 235826, type = L['cloth']}),
        Transmog({item = 235827, type = L['leather']}),
        Transmog({item = 235828, type = L['staff']})
    },
    sublabel = format(L['requires_ally'], 2675)
})

map.nodes[40209190] = RareElite({
    id = 231310,
    note = format(L['complete_event'], 231329),
    quest = 90492,
    vignette = {6613, 6614},
    requires = {
        ns.requirement.Reputation(2653, 6, true),
        ns.requirement.Item(229823)
    },
    rewards = {
        Achievement({id = 41216, criteria = 71612}),
        Reputation({id = 2653, gain = 100, quest = 90492}),
        Transmog({item = 235832, type = L['cloak']}),
        Transmog({item = 235833, type = L['polearm']}),
        Transmog({item = 235834, type = L['warglaive']}),
        Mount({item = 229955, id = 2293})
    }
})


map.nodes[48474307] = Treasure({
    location = L['unexploded_fireworks_location'],
    quest = 85683,
    rewards = {Achievement({id = 41217, criteria = 71613})}
})

map.nodes[49796566] = Treasure({
    location = L['in_building'],
    note = L['suspicious_book_note'],
    pois = {
        POI({49896613, color = 'Red'}),
        POI({49536452, color = 'Green'})
    },
    quest = {85866, 85867, 85868},
    rewards = {Achievement({id = 41217, criteria = 71624})}
})

map.nodes[56015171] = Treasure({
    note = L['fireworks_hat_note'],
    pois = {POI({57845269}), Path({57845269, 56015171})},
    quest = {85838, 85839, 85856},
    rewards = {Achievement({id = 41217, criteria = 71614})}
})

local Plunger = Class('Plunger', Treasure, {
    quest = 85698,
    rewards = {Achievement({id = 41217, criteria = 71615})}
})

function Plunger.getters:label()
    local complete = C_QuestLog.IsQuestFlaggedCompleted(85694)
    if complete then return L['exploded_plunger_label'] end
    return L['inert_plunger_label']
end

map.nodes[49699025] = Plunger()

map.nodes[38965963] = Treasure({
    note = L['blackened_dice_note'],
    quest = 85814,
    rewards = {
        Achievement({id = 41217, criteria = 71625}),
        Item({item = 235255})
    }
})

map.nodes[59351912] = Treasure({
    note = L['lonely_tub_note'],
    pois = {POI({58751798, color = 'Blue'})},
    quest = {85860, 85858},
    rewards = {
        Achievement({id = 41217, criteria = 71626}), Transmog({item = 235279})
    }
})

map.nodes[69652164] = Treasure({
    location = L['impotent_potable_location'],
    quest = 85426,
    rewards = {
        Achievement({id = 41217, criteria = 71627}),
        Item({item = 235230})
    }
})

map.nodes[40852126] = Treasure({
    location = L['abandoned_toolbox_location'],
    pois = {Entrance({39312588})},
    quest = 85422,
    rewards = {Achievement({id = 41217, criteria = 71628})}
})

map.nodes[74677988] = Treasure({
    quest = 85424,
    rewards = {
        Achievement({id = 41217, criteria = 71629}),
        Item({item = 234821, note = L['trinket']})
    }
})

map.nodes[26864265] = Treasure({
    quest = 85425,
    rewards = {Achievement({id = 41217, criteria = 71630})}
})

map.nodes[39386103] = Treasure({
    quest = 85492,
    rewards = {
        Achievement({id = 41217, criteria = 71631}),
        Item({item = 235221})
    }
})

map.nodes[53405272] = Treasure({
    quest = 85495,
    rewards = {
        Achievement({id = 41217, criteria = 71632}),
        Toy({item = 234951})
    }
})

map.nodes[63813220] = Treasure({
    quest = 85494,
    rewards = {
        Achievement({id = 41217, criteria = 71633}),
        Item({item = 235273})
    }
})

map.nodes[43665154] = Treasure({
    location = L['trick_deck_of_cards_location'],
    quest = 85496,
    rewards = {Achievement({id = 41217, criteria = 71634})}
})

map.nodes[42308231] = Treasure({
    location = L['in_building'],
    quest = 86487,
    rewards = {
        Achievement({id = 41217, criteria = 71635}),
        Item({item = 235037, quest = 86630, profession = 202})
    }
})


local BreakneckCustomization = Class('BreakneckCustomization', Item,
    {type = L['breakneck_customization']})

map.nodes[35384142] = Vendor({
    id = 236411,
    note = L['ditty_fuzeboy_note'],
    rewards = {
        Pet({item = 232850, id = 4649, count = 5}),
        Pet({item = 232846, id = 4648, count = 5}),
        Pet({item = 232849, id = 4650, count = 5}),
        Pet({item = 232840, id = 4661, count = 5}),
        Pet({item = 232841, id = 4644, count = 8}),
        Pet({item = 232842, id = 4638, count = 10})
    }
})

map.nodes[43208280] = Vendor({
    id = 228286,
    note = L['skedgit_cinderbangs_note'],
    rewards = {
        Mount({item = 229941, id = 2283, count = 25}),
        Mount({item = 229952, id = 2290, count = 25}),
        Mount({item = 229954, id = 2292, count = 25})
    }
})

map.nodes[25743813] = Vendor({
    id = 234776,
    note = L['angelo_rustbin_note'],
    rewards = {
        Section('{currency:3218}'),
        Toy({item = 237382, count = 999}),
        BreakneckCustomization({item = 232986, count = 2000, quest = 85781}),
        Spacer(), Section('{item:233557}'),
        Pet({item = 232838, id = 4639}),
        Mount({item = 229949, id = 2288}),
        Spacer(), Section('{currency:3220}'),
        Pet({item = 232858, id = 4655, count = 1}),
        Pet({item = 232859, id = 4653, count = 3})
    }
})

map.nodes[34097126] = Vendor({
    id = 226994,
    note = L['blair_bass_note'],
    rewards = {
        Toy({item = 237346, count = 5}),
        Toy({item = 237347, count = 5}),
        Toy({item = 237345, count = 5})
    }
})

map.nodes[24606320] = Vendor({
    id = 236849,
    note = L['greexit_coarsebub_note'],
    rewards = {
        Section('{faction:2673}'),
        Transmog({item = 231742, count = 190}),
        Transmog({item = 231748, count = 95}),
        Transmog({item = 231736, count = 475}),
        Spacer(),
        Section('{faction:2677}'),
        Transmog({item = 231740, count = 190}),
        Transmog({item = 231747, count = 95}),
        Transmog({item = 231735, count = 475}),
        Spacer(),
        Section('{faction:2675}'),
        Transmog({item = 231741, count = 190}),
        Transmog({item = 231746, count = 95}),
        Transmog({item = 231734, count = 475}),
        Spacer(),
        Section('{faction:2671}'),
        Transmog({item = 231744, count = 190}),
        Transmog({item = 231750, count = 95}),
        Transmog({item = 231738, count = 475})
    }
})


map.nodes[39152219] = Vendor({
    id = 231406,
    sublabel = format(L['quartermaster'], '{faction:2673}'),
    location = L['rocco_razzboom_location'],
    note = L['quartermaster_note'],
    rewards = {
        Section(L['rep_honored']),
        BreakneckCustomization({item = 236672, quest = 85785}),
        Toy({item = 235670}),
        Spacer(), Section(L['rep_revered']),
        Toy({item = 235807}),
        Pet({item = 232845, id = 4645}),
        Spacer(), Section(L['rep_exalted']),
        BreakneckCustomization({item = 235388, quest = 86773}),
        Transmog({item = 231526}),
        Mount({item = 229935, id = 2272})
    }
})

map.nodes[27127256] = Vendor({
    id = 231408,
    sublabel = format(L['quartermaster'], '{faction:2677}'),
    location = L['lab_assistant_laszly_location'],
    note = L['quartermaster_note'],
    rewards = {
        Section(L['rep_honored']),
        BreakneckCustomization({item = 236670, quest = 85787}),
        Toy({item = 235669}),
        Spacer(), Section(L['rep_revered']),
        Toy({item = 226373}),
        Pet({item = 232853, id = 4632}),
        Spacer(), Section(L['rep_exalted']),
        BreakneckCustomization({item = 235389, quest = 86772}),
        Transmog({item = 231527}),
        Mount({item = 229956, id = 2294})
    }
})

map.nodes[63421673] = Vendor({
    id = 231405,
    sublabel = format(L['quartermaster'], '{faction:2675}'),
    location = L['boatswain_hardee_location'],
    note = L['quartermaster_note'],
    rewards = {
        Section(L['rep_honored']),
        BreakneckCustomization({item = 236671, quest = 85786}),
        Toy({item = 235671}),
        Spacer(), Section(L['rep_revered']),
        Toy({item = 235801}),
        Pet({item = 232839, id = 4637}),
        Spacer(), Section(L['rep_exalted']),
        BreakneckCustomization({item = 235390, quest = 86771}),
        Transmog({item = 231528}),
        Mount({item = 229948, id = 2286})
    }
})

map.nodes[53297271] = Vendor({
    id = 231407,
    sublabel = format(L['quartermaster'], '{faction:2671}'),
    location = L['shrez_the_scrapper_location'],
    note = L['quartermaster_note'],
    rewards = {
        Section(L['rep_honored']),
        BreakneckCustomization({item = 236669, quest = 85788}),
        Toy({item = 235672}),
        Spacer(), Section(L['rep_revered']),
        Toy({item = 235799}),
        Pet({item = 232851, id = 4641}),
        Spacer(), Section(L['rep_exalted']),
        BreakneckCustomization({item = 235391, quest = 86774}),
        Transmog({item = 231542}),
        Mount({item = 229946, id = 2284})
    }
})

map.nodes[30723890] = Vendor({
    id = 231396,
    sublabel = format(L['quartermaster'], '{faction:2669}'),
    location = L['in_sewer'],
    note = L['quartermaster_note'],
    pois = {Entrance({29754112})},
    rewards = {
        Section(L['rep_honored']),
        Toy({item = 234950}),
        Spacer(), Section(L['rep_revered']),
        Mount({item = 229950, id = 2287}),
        Spacer(), Section(L['rep_exalted']),
        Transmog({item = 231550})
    }
})


local function GetScrapRewards(criteriaID)
    return {
        Achievement({id = 41593, criteria = criteriaID}),
        Achievement({
            id = 41592,
            criteria = {id = 1, qty = true, suffix = L['scrap_heap_suffix']}
        }),
        Achievement({id = 41594, oneline = true}),
        Transmog({item = 236161, type = L['gun']}),
        Transmog({item = 236178, type = L['bow']}),
        Transmog({item = 236181, type = L['1h_sword']}),
        Transmog({item = 236191, type = L['1h_mace']}),
        Spacer(), Section('{npc:234621}'),
        Reputation({id = 2653, gain = 20, quest = 87007}),
        Transmog({item = 235821, type = L['mail']}),
        Transmog({item = 235822, type = L['cloak']}),
        Transmog({item = 235854, type = L['cosmetic']}),
        Mount({item = 229953, id = 2291})
    }
end

local ScrapHeap = Class('ScrapHeap', Collectible, {
    label = '{npc:234350}',
    icon = 5768266,
    group = ns.groups.SCRAP_REWARDS
})

function ScrapHeap.getters:rewards() return GetScrapRewards(self.criteriaID) end

map.nodes[32012173] = ScrapHeap({criteriaID = 103181})
map.nodes[36354508] = ScrapHeap({criteriaID = 103182})
map.nodes[38658109] = ScrapHeap({criteriaID = 103183})
map.nodes[50426363] = ScrapHeap({criteriaID = 103184})
map.nodes[52498333] = ScrapHeap({criteriaID = 103185})
map.nodes[69577652] = ScrapHeap({criteriaID = 103186})
map.nodes[67482929] = ScrapHeap({criteriaID = 103187})

ns.hook.Vignette({group = ns.groups.SCRAP_REWARDS, vignetteID = 6687})
ns.hook.Vignette({group = ns.groups.SCRAP_REWARDS, vignetteID = 6757})


local gorillion = {
    [23804538] = {quest = 85072, item = 234427},
    [56665546] = {quest = 85116, item = 234432},
    [34318285] = {quest = 85117, item = 234433},
    [71458588] = {quest = 85114, item = 234430},
    [75142295] = {quest = 85115, item = 234431}
}

local MuffsAutoLocker = Class('MuffsAutoLocker', Collectible, {
    icon = 2201832,
    label = L['muffs_auto_locker_label'],
    group = ns.groups.NINE_TENTHS
})

function MuffsAutoLocker.getters:note()
    local note = L['muffs_auto_locker_note']
    for _, part in pairs(gorillion) do
        note = note .. ItemStatus(part.item, 1, format('{item:%d}', part.item))
    end
    return note
end

function MuffsAutoLocker.getters:rewards()
    return {
        Achievement({
            id = 40948,
            criteria = {
                id = 1,
                qty = true,
                suffix = L['muffs_auto_locker_suffix']
            }
        }), Pet({item = 232843, id = 4642})
    }
end

for coords, part in pairs(gorillion) do
    map.nodes[coords] = MuffsAutoLocker({quest = part.quest})
end


local UndermineLoreBook = Class('UndermineLoreBook', Collectible, {
    icon = 4549129,
    group = ns.groups.BETWEEN_THE_LINES
})

trd.nodes[72907315] = UndermineLoreBook({
    quest = 86570,
    rewards = {Achievement({id = 41588, criteria = 103107})}
})

map.nodes[27327075] = UndermineLoreBook({
    location = L['a_threatening_letter_location'],
    quest = 86567,
    requires = ns.requirement.Quest(83130),
    rewards = {Achievement({id = 41588, criteria = 103108})}
})

map.nodes[39622690] = UndermineLoreBook({
    location = L['in_sewer'],
    quest = 86572,
    requires = ns.requirement.Quest(83130),
    rewards = {Achievement({id = 41588, criteria = 103106})}
})

map.nodes[32805895] = UndermineLoreBook({
    location = L['in_sewer'],
    quest = 86571,
    requires = ns.requirement.Quest(83130),
    rewards = {Achievement({id = 41588, criteria = 103109})}
})

trd.nodes[67259808] = UndermineLoreBook({
    quest = 86569,
    rewards = {Achievement({id = 41588, criteria = 103110})}
})

map.nodes[60966439] = UndermineLoreBook({
    location = L['gallywixs_notes_location'],
    pois = {Entrance({58685937})},
    quest = 86573,
    requires = ns.requirement.Quest(83130),
    rewards = {Achievement({id = 41588, criteria = 103111})}
})

map.nodes[65611420] = UndermineLoreBook({
    quest = 86568,
    rewards = {Achievement({id = 41588, criteria = 103112})}
})


local YoureMyFriendNow = Class('youre_my_friend_now', Collectible, {
    icon = 6351952,
    group = ns.groups.YOURE_MY_FRIEND_NOW,
    rewards = {
        Achievement({id = 41708, criteria = {id = 1, qty = true}})
    }
})

map.nodes[43591131] = YoureMyFriendNow({id = 239250})
map.nodes[28485579] = YoureMyFriendNow({
    id = 239248,
    note = L['rat_2nd_floor_trash_can']
})
map.nodes[35958563] = YoureMyFriendNow({
    id = 239252,
    note = L['rat_in_building_rail']
})
map.nodes[65268826] = YoureMyFriendNow({id = 239249})
map.nodes[65864395] = YoureMyFriendNow({id = 239251})


local DiscardedCan = Class('DiscardedCan', Collectible, {
    group = ns.groups.CAN_DO_ATTITUDE,
    icon = 'peg_yw',
    scale = 1.75,
    label = L['discarded_can_label'],
    note = L['discarded_can_note'],
    rewards = {
        Achievement({
            id = 41589,
            criteria = {id = 1, qty = true, suffix = L['discarded_can_suffix']}
        })
    }
})

map.nodes[28624761] = DiscardedCan()
map.nodes[30674249] = DiscardedCan()
map.nodes[31334208] = DiscardedCan()
map.nodes[35874872] = DiscardedCan()
map.nodes[39172768] = DiscardedCan()
map.nodes[41693493] = DiscardedCan()
map.nodes[45098122] = DiscardedCan()
map.nodes[46194131] = DiscardedCan()
map.nodes[46374679] = DiscardedCan()
map.nodes[50373403] = DiscardedCan()
map.nodes[52715868] = DiscardedCan()
map.nodes[56135245] = DiscardedCan()
map.nodes[56563837] = DiscardedCan()
map.nodes[56923313] = DiscardedCan()
map.nodes[41524238] = DiscardedCan()
map.nodes[41313863] = DiscardedCan()
map.nodes[48995316] = DiscardedCan()


map.nodes[43251438] = WorldsoulMemory({areaPoiID = 8200})
map.nodes[58196864] = WorldsoulMemory({areaPoiID = 8201})



map.nodes[33085816] = Collectible({
    label = L['sewer_cheese_label'],
    icon = 'peg_bl',
    scale = 2.0,
    note = L['undermine_undershirt_note'],
    rlabel = ns.status.Gray('#1, #2'),
    location = L['in_sewer'],
    pois = {
        Entrance({33815756}),
        POI({33615811, label = '{npc:238661}', color = 'Red'})
    },
    rewards = {Transmog({item = 237130})}
})

map.nodes[63231691] = Collectible({
    label = '{npc:237412}',
    icon = 'peg_bl',
    scale = 2.0,
    note = L['undermine_undershirt_note'],
    rlabel = ns.status.Gray('#3'),
    requires = ns.requirement.Item(237129),
    rewards = {Transmog({item = 237130})}
})


map.nodes[38058868] = Collectible({
    label = L['undermine_clam_chowder_label'],
    icon = 'peg_bl',
    scale = 2.0,
    location = L['undermine_clam_chowder_location'],
    note = format(L['undermine_clam_chowder_note'],
        C_CurrencyInfo.GetCoinTextureString(3000)),
    requires = {
        ns.requirement.Profession(185, 2548, 225),
        ns.requirement.Profession(185, 2873, 35)
    },
    rewards = {
        Recipe({item = 235800, profession = 185})
    }
})


local HunterPetNode = Class('HunterPetNode', Node,
    {icon = 'peg_gn', scale = 2.0, class = 'HUNTER'})

map.nodes[39801260] = HunterPetNode({
    label = '{npc:226555}',
    requires = ns.requirement.Quest(87008),
    note = format(L['blazefeather_peacock_note'],
        C_CurrencyInfo.GetCoinTextureString(5000000000)),
    rewards = {HunterPet({id = 226561, icon = 132200})}
})

map.nodes[28007080] = HunterPetNode({
    label = '{npc:239325}',
    note = L['radioactive_subject_note'],
    rewards = {HunterPet({id = 239325, icon = 644001})}
})

local zul = ns.maps[862] or Map({id = 862, settings = false})

zul.nodes[17576104] = HunterPetNode({
    label = '{npc:233938}',
    note = L['george_the_big_pinch_note'],
    rewards = {HunterPet({id = 233938, icon = 132186})},
    pois = {
        POI({22845943, 21715939, 21526072, 20445985, 19156043}),
        Path({22845943, 21715939, 21526072, 20445985, 19156043, 17576104})
    }
})
