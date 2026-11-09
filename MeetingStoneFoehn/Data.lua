BuildEnv(...)


ADDON_NAME = ...
ADDON_LOGO = [[Interface\AddOns\]] .. ADDON_NAME .. [[\Media\Logo.tga]]
ADDON_VERSION = C_AddOns.GetAddOnMetadata(ADDON_NAME, 'Version')

function NewBoundedCache(limit)
    local count = 0
    local cache = {}
    return setmetatable(cache, {
        __newindex = function(t, k, v)
            if count >= limit then
                for key in pairs(t) do
                    rawset(t, key, nil)
                end
                count = 0
            end
            rawset(t, k, v)
            count = count + 1
        end,
    })
end

ADDON_REGIONSUPPORT = true

_G.BINDING_NAME_MEETINGSTONE_TOGGLE = L['打开/关闭集合石']
_G.BINDING_HEADER_MEETINGSTONEFOEHN = L['集合石']
_G.BINDING_HEADER_MEETINGSTONE = ADDON_TITLE

CURRENT_SEASON_DUNGEONS = {
    420,
    306,
    141,
    398,
    392,
    396,
    382,
    139,
}

CURRENT_SEASON_RAIDS = {
    427,
    424,
    429,
}


MIN_PLAYER_LEVEL = 10

ACTIVITY_FILTER_BROWSE = 1
ACTIVITY_FILTER_CREATE = 2
ACTIVITY_FILTER_OTHER = 3


INVITE_STATUS_NAMES = {
    failed = LFG_LIST_APP_CANCELLED,
    cancelled = LFG_LIST_APP_CANCELLED,
    declined = LFG_LIST_APP_DECLINED,
    timedout = LFG_LIST_APP_TIMED_OUT,
    invited = LFG_LIST_APP_INVITED,
    inviteaccepted = LFG_LIST_APP_INVITE_ACCEPTED,
    invitedeclined = LFG_LIST_APP_INVITE_DECLINED,
}

CATEGORY = {
    [0] = {
        groups = {[5] = true, [18] = true, [19] = true, [30] = true, [31] = true},
        activities = {
            [50] = true,
            [52] = true,
            [54] = true,
            [55] = true,
            [56] = true,
            [57] = true,
            [58] = true,
            [59] = true,
            [60] = true,
            [61] = true,
            [62] = true,
            [63] = true,
            [64] = true,
            [65] = true,
            [66] = true,
            [9] = true,
            [293] = true,
            [294] = true,
            [295] = true,
        },
    },
    [1] = {
        groups = {
            [20] = true,
            [21] = true,
            [22] = true,
            [23] = true,
            [24] = true,
            [25] = true,
            [26] = true,
            [27] = true,
            [28] = true,
            [29] = true,
            [32] = true,
            [33] = true,
            [34] = true,
            [35] = true,
            [36] = true,
            [37] = true,
        },
        activities = {[45] = true, [296] = true, [297] = true, [298] = true, [299] = true, [300] = true, [301] = true},
    },
    [2] = {
        groups = {
            [38] = true,
            [39] = true,
            [40] = true,
            [41] = true,
            [42] = true,
            [43] = true,
            [44] = true,
            [45] = true,
            [46] = true,
            [47] = true,
            [48] = true,
            [49] = true,
            [50] = true,
            [51] = true,
            [52] = true,
            [53] = true,
            [16] = true,
            [17] = true,
            [72] = true,
            [73] = true,
            [74] = true,
        },
        activities = {[303] = true},
    },
    [3] = {
        groups = {
            [5] = true,
            [19] = true,
            [54] = true,
            [55] = true,
            [56] = true,
            [57] = true,
            [58] = true,
            [59] = true,
            [60] = true,
            [75] = true,
            [76] = true,
            [77] = true,
            [78] = true,
            [79] = true,
        },
        activities = {[150] = true, [151] = true, [152] = true, [153] = true, [154] = true},
    },
    [4] = {
        groups = {
            [18] = true,
            [30] = true,
            [31] = true,
            [61] = true,
            [62] = true,
            [63] = true,
            [64] = true,
            [65] = true,
            [66] = true,
            [84] = true,
            [1] = true,
            [83] = true,
            [82] = true,
            [81] = true,
            [80] = true,
        },
        activities = {[397] = true},
    },
    [5] = {
        groups = {
            [6] = true,
            [7] = true,
            [8] = true,
            [9] = true,
            [10] = true,
            [11] = true,
            [12] = true,
            [13] = true,
            [109] = true,
            [14] = true,
            [15] = true,
            [67] = true,
            [110] = true,
        },
        activities = {[398] = true},
    },
    [6] = {
        groups = {
            [111] = true,
            [112] = true,
            [113] = true,
            [114] = true,
            [115] = true,
            [116] = true,
            [117] = true,
            [118] = true,
            [119] = true,
            [120] = true,
            [121] = true,
            [122] = true,
            [123] = true,
            [124] = true,
            [125] = true,
            [126] = true,
            [127] = true,
            [128] = true,
            [129] = true,
            [130] = true,
            [131] = true,
            [132] = true,
            [133] = true,
        },
        activities = {[458] = true},
    },
    [7] = {
        groups = {
            [135] = true,
            [136] = true,
            [137] = true,
            [138] = true,
            [139] = true,
            [140] = true,
            [141] = true,
            [142] = true,
            [143] = true,
            [144] = true,
            [145] = true,
            [146] = true,
            [251] = true,
            [252] = true,
            [253] = true,
            [254] = true,
            [255] = true,
            [256] = true,
            [257] = true,
            [258] = true,
        },
        activities = {[657] = true},
    },
    [8] = {
        groups = {
            [259] = true,
            [260] = true,
            [261] = true,
            [262] = true,
            [263] = true,
            [264] = true,
            [265] = true,
            [266] = true,
            [267] = true,
            [270] = true,
            [271] = true,
            [272] = true,
            [273] = true,
            [274] = true,
            [275] = true,
            [276] = true,
            [277] = true,
            [278] = true,
            [279] = true,
            [280] = true,
            [281] = true,
            [282] = true,
            [283] = true,
        },
        activities = {
            [723] = true,
        }
    },	
    [9] = {
        groups = {
			[284] = true,
            [302] = true,
            [303] = true,
            [304] = true,
            [305] = true,
            [306] = true,
            [307] = true,
            [308] = true,
            [309] = true,
            [315] = true,
            [316] = true,
            [317] = true,
            [310] = true,
            [313] = true,
			[319] = true,
        },
        activities = {
            [1146] = true,
        },
    },
    [10] = {
        groups = {
            [363] = true,
            [329] = true,
            [324] = true,
            [322] = true,
            [327] = true,
            [328] = true,
            [326] = true,
            [323] = true,
            [325] = true,
            [371] = true,
            [362] = true,
            [377] = true,
            [378] = true,
            [381] = true,

            [331] = true,
            [332] = true, 
            [333] = true, 
            [334] = true, 
            [335] = true, 
            [336] = true, 
            [337] = true, 
            [338] = true, 
            [339] = true, 
            [340] = true, 
            [341] = true, 
            [342] = true, 
            [343] = true, 
            [373] = true, 
            [374] = true, 
            [375] = true, 
            [394] = true,
            [395] = true,
        },
        activities = {
            [1289] = true,
        },
    },
    [11] = {
        groups = {
            [370] = true,
            [382] = true,
            [392] = true,
            [396] = true,
            [398] = true,
            [399] = true,
            [400] = true,
            [401] = true,
            [420] = true,
            [402] = true,
            [403] = true,
            [404] = true,
			[422] = true,
            [424] = true,
            [429] = true,

            [405] = true,
            [406] = true,
            [407] = true,
            [409] = true,
            [410] = true,
            [411] = true,
            [412] = true,
            [413] = true,
            [414] = true,
            [415] = true,
            [430] = true,
            [431] = true,
            [432] = true,
            [408] = true,
            [427] = true,
        },
        activities = {
            [1735] = true,
            [1968] = true,
        },
    },
}

RAID_CLASS_COLORS = {}
CLASS_ICON_TCOORDS = {}
for i = 1, GetNumClasses() do
    local classLocale, class, id = GetClassInfo(i)

    RAID_CLASS_COLORS[id] = _G.RAID_CLASS_COLORS[class]
    RAID_CLASS_COLORS[class] = _G.RAID_CLASS_COLORS[class]
    RAID_CLASS_COLORS[classLocale] = _G.RAID_CLASS_COLORS[class]

    CLASS_ICON_TCOORDS[id] = _G.CLASS_ICON_TCOORDS[class]
    CLASS_ICON_TCOORDS[class] = _G.CLASS_ICON_TCOORDS[class]
    CLASS_ICON_TCOORDS[classLocale] = _G.CLASS_ICON_TCOORDS[class]
end

ACTIVITY_NAME_CACHE = setmetatable({}, {
    __index = function(t, k)
        if type(k) ~= 'number' then
            return
        end
		local activityInfo = GetActivityInfo(k);
        if not activityInfo then
            return
        end
        t[k] = activityInfo.fullName;
        return t[k]
    end,
})

local LIQUID_ABYSS_BOSSES = {
    {id = 3470, journal = 2888, name = '盘魂者内克扎莉'}, {id = 3445, journal = 2874, name = '陵寝哨兵'},
    {id = 3497, journal = 2894, name = '迷失的探险者'}, {id = 3455, journal = 2882, name = '万毒邪祟者瓦什尼克'},
    {id = 3420, journal = 2871, name = '斯索拉克'}, {id = 3421, journal = 2887, name = '双子毒牙'},
    {id = 3429, journal = 2883, name = '盘卷祭坛'}, {id = 3492, journal = 2895, name = '乌拉特克'},
}

RAID_BOSS_FILTER = {
    {groupId = 424, name = '烈毒之渊', bosses = LIQUID_ABYSS_BOSSES},
}

GEMERALPLAYSTYLE = {
    [Enum.LFGEntryGeneralPlaystyle.Learning] = GROUP_FINDER_GENERAL_PLAYSTYLE1,
    [Enum.LFGEntryGeneralPlaystyle.FunRelaxed] = GROUP_FINDER_GENERAL_PLAYSTYLE2,
    [Enum.LFGEntryGeneralPlaystyle.FunSerious] = GROUP_FINDER_GENERAL_PLAYSTYLE3,
    [Enum.LFGEntryGeneralPlaystyle.Expert] = GROUP_FINDER_GENERAL_PLAYSTYLE4,
}