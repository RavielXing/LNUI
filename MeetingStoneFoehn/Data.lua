-- 全局常量和静态数据表：插件元信息、活动归类表（CATEGORY）、按键绑定名、各种状态枚举。
-- 加新副本：当前资料片的地下城、团本、地下堡由MenuTableAPI.lua自动归进当前资料片桶，不用登记；
-- 历史资料片的新内容和groupId==0的世界首领这类得在CATEGORY里手工登记，判不出又没登记的进“未归类”。
-- 换赛季记得顺手改下面的CURRENT_SEASON_DUNGEONS兜底表。
BuildEnv(...)

-- 本地化表L在Localization/Locale.lua建好了（Localization.xml比本文件先加载）。

ADDON_NAME = ...
ADDON_LOGO = [[Interface\AddOns\]] .. ADDON_NAME .. [[\Media\Logo.tga]]
-- toc里另有## VersionDate（纯数字，如20260926）：要比版本先后只能比它，1.0.1这种语义化版本号没法比大小。
-- 发版要改的：toc三条Title（写死了版本号）、## Version、## VersionDate、根README“状态”里的版本；插件里没有地方比版本。
ADDON_VERSION = C_AddOns.GetAddOnMetadata(ADDON_NAME, 'Version')

-- 以字符串为键的缓存都用它，别用弱键表(__mode='k')：Lua 5.1里字符串不会被回收，弱键不生效，缓存只增不减。
-- 到上限就整个清掉重来，被缓存的都是纯函数的结果，丢了只是下次多算一次。
-- 计数器放闭包里，别放进表里当键：会跟数据键撞（备注恰好是“n”），被缓存的表自己带.n时也会串。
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

-- 地区门禁开关，全区域都启用。现在没有读取方（别的插件也不读），留着是为了要按地区开时有现成的开关，
-- 老条件是GetCurrentRegion() == 4 and GetLocale() == "zhCN"。
ADDON_REGIONSUPPORT = true

_G.BINDING_NAME_MEETINGSTONE_TOGGLE = L['打开/关闭集合石']
-- 按键设置里那一栏的标题（Bindings.xml的category）。存的按键按绑定名MEETINGSTONE_TOGGLE记，改栏名不丢键。
_G.BINDING_HEADER_MEETINGSTONEFOEHN = L['集合石']
_G.BINDING_HEADER_MEETINGSTONE = ADDON_TITLE

-- 本赛季大秘境groupId的手写兜底。平时按挑战模式地图现算（Logic/SeasonDungeons.lua），用不上这张表；
-- 只在客户端给不出地图表时顶一下，那时多半是刚换赛季，记得顺手换成新赛季的。
CURRENT_SEASON_DUNGEONS = {
    420, -- 毒牙祭坛
    306, -- 红玉新生法池
    141, -- 诸王之眠
    398, -- 虚空之痕竞技场
    392, -- 纳洛拉克的洞穴
    396, -- 密谋小径
    382, -- 夺目谷
    139, -- 塞塔里斯神庙
}

-- 本赛季团本groupId的手写兜底。平时按冒险指南的“本赛季”那层现算（Logic/SeasonDungeons.lua），用不上这张表；
-- 只在冒险指南那层取不到时顶一下，聊天框会提示。换赛季时一起换。
CURRENT_SEASON_RAIDS = {
    427, -- 基希克斯破封
    424, -- 烈毒之渊
    429, -- 潮缚石窟
}

-- App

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

-- 按[versionId]分桶，versionId是资料片序号（菜单标题就是EXPANSION_NAME..versionId），别跟分类编号混：分类3是团本，桶3是大地的裂变。
-- 地下城、团本按groupId写进groups，groupId为0的世界首领这类按活动ID写进activities，行尾带上副本名。
-- 取消登记要整行删掉或注释掉，别改成false：那样它既不进这个桶也不进“未归类”，菜单里就没了。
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
        activities = {[657] = true}, -- C_LFGList.GetActivityInfo(657)：世界首领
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
            [270] = true, -- 暗影国度
            [271] = true,   -- 统御圣所
            [272] = true,   -- 塔扎维什
			-- 爬塔（托加斯特）
            [273] = true,-- 扭曲回廊
            [274] = true,-- 斯科杜斯之厅
            [275] = true,-- 上层区域
            [276] = true,-- 灵魂熔炉
            [277] = true,-- 莫尔特雷加
            [278] = true,-- 断骨密室
            [279] = true,-- 凇心间隙
			-- 塔扎维什的两个拆分本
            [280] = true,   -- 塔扎维什：琳彩天街
            [281] = true,   -- 塔扎维什：索·莉亚的宏图
            [282] = true,   -- 初诞者圣墓
            [283] = true,   -- 典狱长的挑战
        },
        activities = {
            [723] = true, -- 世界首领
        }
    },	
    [9] = {
        groups = {
			-- 巨龙时代：302,303,304,305,306,307,308,309
			-- 史诗钥石地下城：302,306,307,308,309,12,120,114,61
			-- 团队副本：310,313
			[284] = true, --巨龙时代
            [302] = true, -- 艾杰斯亚学院
            [303] = true, -- 蕨皮山谷
            [304] = true, -- 注能大厅
            [305] = true, -- 奈萨鲁斯
            [306] = true, -- 红玉新生法池
            [307] = true, -- 碧蓝魔馆
            [308] = true, -- 诺库德阻击战
            [309] = true, -- 奥达曼：提尔的遗产
            [315] = true, -- 恒龙黎明
            [316] = true, -- 迦拉克隆的陨落（和下一行是永恒黎明的两个拆分翼）
            [317] = true, -- 姆诺兹多的崛起
            [310] = true, -- 化身巨龙牢窟
            [313] = true, -- 亞貝魯斯1235,1236,1237
			[319] = true, -- 梦境希望 埃达希尔1251,1252,1253
        },
        activities = {
            [1146] = true, -- 世界首领
        },
    },
    [10] = {
        groups = {
            -- 地心之战：329,324,322,327,328,326,323,325
            -- 史诗钥石地下城：329,328,326,323,56,262,265,146
            -- 团队副本：
            [363] = true, -- 地心之战
            [329] = true, -- 千丝之城
            [324] = true, -- 圣焰隐修院
            [322] = true, -- 暗焰裂口
            [327] = true, -- 燧酿酒庄
            [328] = true, -- 矶石宝库
            [326] = true, -- 破晨号
            [323] = true, -- 艾拉-卡拉，回响之城
            [325] = true, -- 驭雷栖巢
            [371] = true, -- 水闸行动
            [362] = true, -- 尼鲁巴尔王宫
            [377] = true, -- 解放安德麦
            [378] = true, -- 法力熔炉
            [381] = true, -- 生态原顶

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
            [394] = true, -- 档案馆突袭
            [395] = true, -- 虚空之锋庇护所
        },
        activities = {
            [1289] = true, -- 世界首领
        },
    },
    [11] = {
        groups = {
            --[9] = true, -- 通天峰
            --[52] = true, -- 萨隆矿坑
            --[133] = true, -- 执政官之座
            --[302] = true, -- 艾杰斯亚学院
            [370] = true, -- 风行者之塔
            [382] = true, -- 夺目谷
            [392] = true, -- 纳洛拉克的洞穴
            [396] = true, -- 密谋小径
            [398] = true, -- 虚空之痕竞技场
            [399] = true, -- 魔导师平台
            [400] = true, -- 迈萨拉洞窟
            [401] = true, -- 节点希纳斯
            [420] = true, -- 毒牙祭坛
            [402] = true, -- 虚影尖塔
            [403] = true, -- 进军奎尔丹纳斯
            [404] = true, -- 梦境裂隙
			[422] = true, -- 孢陨幽境
            [424] = true, -- 烈毒之渊
            [429] = true, -- 潮缚石窟

            [405] = true, -- 学府骚动
            [406] = true, -- 幻日广场
            [407] = true, -- 戮日圣殿
            [409] = true, -- 影卫营
            [410] = true, -- 憎怨斗坑
            [411] = true, -- 阿塔阿曼
            [412] = true, -- 回忆深沟
            [413] = true, -- 聚影领地
            [414] = true, -- 暮光地穴
            [415] = true, -- 黑暗回廊
            [430] = true, -- 毒爆深渊
            [431] = true, -- 纳拉多尔岛
            [432] = true, -- 荣耀之环
            [408] = true, -- 磨难高地
            [427] = true, -- 基希克斯破封（12.1.5团本）
        },
        activities = {
            [1735] = true, -- 世界首领
            [1968] = true, -- 世界首领（至暗之夜）
        },
    },
}
--/run a=LFGListFrame.EntryCreation dump(C_LFGList.GetAvailableActivityGroups(a.selectedCategory, bit.bor(a.baseFilters, a.selectedFilters)))
--/dump C_LFGList.GetActivityGroupInfo(251)
--/run a=LFGListFrame.EntryCreation dump(C_LFGList.GetAvailableActivities(a.selectedCategory, 0, bit.bor(a.baseFilters, a.selectedFilters)))
--/dump C_LFGList.GetActivityInfo(657)
--/dump C_LFGList.GetAvailableActivityGroups(302)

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
        -- 活动被暴雪下架后GetActivityInfo拿不到，不判空会报错。
        -- 调用点是“最近玩友”那种整页渲染的地方，一条坏数据就会让整页出不来。
        if not activityInfo then
            return
        end
        t[k] = activityInfo.fullName;
        return t[k]
    end,
})

-- id是dungeonEncounterID（DungeonEncounter.ID，跟下面基希克斯的3513同一列），journal是journalEncounterID（冒险指南，
-- 浏览页BOSS过滤按它取当前客户端语言的首领名）。名字是简中，取不到冒险指南的名字时顶上。
local LIQUID_ABYSS_BOSSES = {
    {id = 3470, journal = 2888, name = '盘魂者内克扎莉'}, {id = 3445, journal = 2874, name = '陵寝哨兵'},
    {id = 3497, journal = 2894, name = '迷失的探险者'}, {id = 3455, journal = 2882, name = '万毒邪祟者瓦什尼克'},
    {id = 3420, journal = 2871, name = '斯索拉克'}, {id = 3421, journal = 2887, name = '双子毒牙'},
    {id = 3429, journal = 2883, name = '盘卷祭坛'}, {id = 3492, journal = 2895, name = '乌拉特克'},
}

-- 浏览页团本面板BOSS过滤的兜底表。平时用冒险指南现取的列表（GetSeasonRaidBosses，SeasonDungeons.lua），换赛季不用改这里；
-- 某个团本冒险指南取不到时才用这里同groupId那项，本赛季名单整个取不到时整张用。
-- 只列多首领的：基希克斯破封、潮缚石窟只有一个首领，不列。
-- groupId是活动组（GroupFinderActivityGroup），所有难度共用一套勾选；name是简中名，取不到活动组名字时顶上。
RAID_BOSS_FILTER = {
    {groupId = 424, name = '烈毒之渊', bosses = LIQUID_ABYSS_BOSSES},
}

GEMERALPLAYSTYLE = {
    [Enum.LFGEntryGeneralPlaystyle.Learning] = GROUP_FINDER_GENERAL_PLAYSTYLE1,
    [Enum.LFGEntryGeneralPlaystyle.FunRelaxed] = GROUP_FINDER_GENERAL_PLAYSTYLE2,
    [Enum.LFGEntryGeneralPlaystyle.FunSerious] = GROUP_FINDER_GENERAL_PLAYSTYLE3,
    [Enum.LFGEntryGeneralPlaystyle.Expert] = GROUP_FINDER_GENERAL_PLAYSTYLE4,
}