
local ADDON_NAME, ns = ...

local Achievement = ns.reward.Achievement
local Spacer = ns.reward.Spacer

local maps = {
    ns.maps[2395],
    ns.maps[2413],
    ns.maps[2405],
    ns.maps[2437]
}

for _, m in pairs(maps) do
    m.groups[#m.groups + 1] = ns.groups.ABUNDANCE_REWARDS
    m.groups[ns.groups.ABUNDANCE_REWARDS] = true
end

local ABUNDANCE_REWARDS = {
    ['zul_aman'] = {
        Achievement({id = 61943, oneline = true, criteria = {111432}}),
        Achievement({id = 62325, oneline = true, criteria = {112531}}),
        Achievement({id = 62326, oneline = true, criteria = {112535}}),
        Achievement({id = 62329, oneline = true, criteria = {112539}}),
        Achievement({id = 62330, oneline = true, criteria = {112543}}),
        Achievement({id = 62331, oneline = true, criteria = {112547}}),
        Achievement({id = 61938, oneline = true, criteria = {111422}}),
        Achievement({id = 62324, oneline = true, criteria = {112529}}),
        Spacer(), Achievement({id = 62333, criteria = {112555}}),
        Achievement({id = 62336, criteria = {112557}}),
        Achievement({id = 62337, criteria = {112558}}),
        Achievement({id = 62338, criteria = {112559}}),
        Achievement({id = 62339, criteria = {112560}}),
        Achievement({id = 62340, criteria = {112561}}),
        Achievement({id = 61681, criteria = {111406}}),
        Achievement({id = 62266, criteria = {111406}})
    },
    ['eversong_forest'] = {
        Achievement({id = 61943, oneline = true, criteria = {111431}}),
        Achievement({id = 62325, oneline = true, criteria = {112530}}),
        Achievement({id = 62326, oneline = true, criteria = {112534}}),
        Achievement({id = 62329, oneline = true, criteria = {112538}}),
        Achievement({id = 62330, oneline = true, criteria = {112542}}),
        Achievement({id = 62331, oneline = true, criteria = {112546}}),
        Achievement({id = 61937, oneline = true, criteria = {111421}}),
        Achievement({id = 62324, oneline = true, criteria = {112529}}),
        Spacer(), Achievement({id = 62333, criteria = {112555}}),
        Achievement({id = 62336, criteria = {112557}}),
        Achievement({id = 62337, criteria = {112558}}),
        Achievement({id = 62338, criteria = {112559}}),
        Achievement({id = 62339, criteria = {112560}}),
        Achievement({id = 62340, criteria = {112561}}),
        Achievement({id = 61681, criteria = {111406}}),
        Achievement({id = 62266, criteria = {111406}})

    },
    ['voidstorm'] = {
        Achievement({id = 61943, oneline = true, criteria = {111434}}),
        Achievement({id = 62325, oneline = true, criteria = {112533}}),
        Achievement({id = 62326, oneline = true, criteria = {112537}}),
        Achievement({id = 62329, oneline = true, criteria = {112541}}),
        Achievement({id = 62330, oneline = true, criteria = {112545}}),
        Achievement({id = 62331, oneline = true, criteria = {112549}}),
        Achievement({id = 61940, oneline = true, criteria = {111424}}),
        Achievement({id = 62324, oneline = true, criteria = {112529}}),
        Spacer(), Achievement({id = 62333, criteria = {112555}}),
        Achievement({id = 62336, criteria = {112557}}),
        Achievement({id = 62337, criteria = {112558}}),
        Achievement({id = 62338, criteria = {112559}}),
        Achievement({id = 62339, criteria = {112560}}),
        Achievement({id = 62340, criteria = {112561}}),
        Achievement({id = 61681, criteria = {111406}}),
        Achievement({id = 62266, criteria = {111406}})
    },
    ['harandar'] = {
        Achievement({id = 61943, oneline = true, criteria = {111433}}),
        Achievement({id = 62325, oneline = true, criteria = {112532}}),
        Achievement({id = 62326, oneline = true, criteria = {112536}}),
        Achievement({id = 62329, oneline = true, criteria = {112540}}),
        Achievement({id = 62330, oneline = true, criteria = {112544}}),
        Achievement({id = 62331, oneline = true, criteria = {112548}}),
        Achievement({id = 61939, oneline = true, criteria = {111423}}),
        Achievement({id = 62324, oneline = true, criteria = {112529}}),
        Spacer(), Achievement({id = 62333, criteria = {112555}}),
        Achievement({id = 62336, criteria = {112557}}),
        Achievement({id = 62337, criteria = {112558}}),
        Achievement({id = 62338, criteria = {112559}}),
        Achievement({id = 62339, criteria = {112560}}),
        Achievement({id = 62340, criteria = {112561}}),
        Achievement({id = 61681, criteria = {111406}}),
        Achievement({id = 62266, criteria = {111406}})
    }
}

local ABUNDANCE_AREA_POIS = {

    [8415] = ABUNDANCE_REWARDS['zul_aman'],
    [8416] = ABUNDANCE_REWARDS['eversong_forest'],
    [8417] = ABUNDANCE_REWARDS['voidstorm'],
    [8418] = ABUNDANCE_REWARDS['harandar'],

    [8525] = ABUNDANCE_REWARDS['zul_aman'],
    [8528] = ABUNDANCE_REWARDS['eversong_forest'],
    [8526] = ABUNDANCE_REWARDS['voidstorm'],
    [8527] = ABUNDANCE_REWARDS['harandar']
}

ns.hooks.areapoievent.Add(ns.groups.ABUNDANCE_REWARDS, ABUNDANCE_AREA_POIS)
