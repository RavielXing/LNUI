local ADDON_NAME, ns = ...
local L = ns.locale
local Map = ns.Map

local Node = ns.node.Node
local RitualCollectible = ns.node.RitualCollectible
local RareElite = ns.node.RareElite

local Mount = ns.reward.Mount
local Pet = ns.reward.Pet
local POI = ns.poi.POI


local map = Map({id = 2594, settings = true, secret = true})
local eversong = ns.maps[2395]


map.nodes[55103870] = RareElite({
    id = 259971,
    requires = ns.requirement.Reputation(2792, 8, true),
    rewards = {
        Pet({item = 269999, id = 5020})
    }
})


map.nodes[30006310] = RitualCollectible({
    icon = 2766227,
    label = L['soggy_nest'],
    note = L['soggy_nest_note'],
    requires = ns.requirement.Item(272128),
    rewards = {
        Pet({item = 270061, id = 5021})
    }
})

map.nodes[38006360] = RitualCollectible({
    icon = 2027958,
    label = L['washed_up_kelp'],
    note = L['washed_up_kelp_note'],
    rewards = {
        Mount({item = 270041, id = 2964})
    },
    pois = {
        POI({
            38006360, 41007300, 46604600, 47907210, 50105510, 53405540,
            62007710, 66007400
        })
    }
})

map.nodes[55804560] = RitualCollectible({
    icon = 6703754,
    label = '{npc:263805}',
    note = L['floating_egg_note'],
    rewards = {
        Pet({item = 270062, id = 5022})
    },
    pois = {POI({55804560, 68704770, 71605030})}
})


map.nodes[41804970] = RitualCollectible({
    icon = 7390433,
    label = L['rustling_bush'],
    note = L['rustling_bush_note'],
    rewards = {
        Pet({item = 270063, id = 5023})
    },
    pois = {
        POI({
            35104450, 41804970, 42008000, 43004970, 43305800, 55007930,
            63606560, 66405250, 66603710, 68503760
        })
    }
})


eversong.nodes[37586750] = Node({
    label = L['ritual_site_daggerspine_point'],
    note = L['daggerspine_point_entry_note'],
    icon = 'portal_pp',
    scale = 2,
    group = ns.groups.RITUAL_SITE,
    areaPOI = 8615,
    OnClick = function()
        if not InCombatLockdown() then C_Map.OpenWorldMap(2594) end
    end,
    clabel = L['change_map']
})
