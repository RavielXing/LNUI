local addonName, ns = ...

local supporters1 = {

    {
        "|cff7fff00Palymoo-TwistingNether (EU)|r",
        "|cff7fff00Dreadsham-TwistingNether (EU)|r",
        "|cff7fff00Dreadninja-TwistingNether (EU)|r",
        "|cff7fff00Dreadfu-TwistingNether (EU)|r",
        "|cff7fff00Dreads-TwistingNether (EU)|r",
    },
    {
        "|cff7fff00Tithaya-Kel'Thuzad (US)|r",
        "|cff7fff00Yesiram-Kel'Thuzad (US)|r",
    },
    {
        "|cff00ffffVollmer-Ragnaros (EU)|r",
        "|cff00ffffVollmerto-Kazzak (EU)|r",
        "|cff00ffffVollmerfire-Ragnaros (EU)|r",
    },
    {
        "|cffff8000小兔姬-影之哀伤 (CN)|r",
        "|cffff8000渺渺-影之哀伤 (CN)|r"
    }, -- 呆小七 (爱发电)
    {"夏木沐-伊森利恩 (CN)"}, -- 夏木沐 (爱发电)
    {"七月核桃丶-白银之手 (CN)"}, -- 爱发电用户_ac5d4
    {"芋包-影之哀伤 (CN)", "月刃丶-世界之樹 (TW)", "月刄-影之哀伤 (CN)"}, -- Smile (爱发电)
    {"青乙-影之哀伤 (CN)", "永离诸幻-影之哀伤 (CN)"},
    {
        "|cffff8000黑诺-影之哀伤 (CN)|r",
        "|cffff8000黑丨诺-影之哀伤 (CN)|r",
        "|cffff8000黑丶诺-影之哀伤 (CN)|r"
    },
    {"大领主王大发-莫格莱尼 (CN)"}, -- Shawn (爱发电)
    {"Sjerry-死亡之翼 (CN)"}, -- 爱发电用户_7957f
    {"貼饼子-匕首岭 (CN)"},
    {"|cfffb6f92心耀-冰风岗 (CN)|r"}, -- warbaby (爱不易)
    {"秋末旷夜-凤凰之神 (CN)", "秋末旷叶-凤凰之神 (CN)"}, -- 爱发电用户_760ee (爱发电)
    {"曾經活過-憤怒使者 (TW)"}, -- ZzZ (爱发电)
    {"音速豆奶-白银之手 (CN)"}, -- 爱发电用户_83f12
    {"Hardpp-Illidan (US)", "六月的奶德-艾露恩 (CN)"}, -- 爱发电用户_15402
    {"握握-暗影之月 (TW)"}, -- 爱发电用户_a3e3a
    {"Sonichunter-地獄吼 (TW)", "Katoomba-地獄吼 (TW)"}, -- 爱发电用户_6db77
    {"微樓聽雨-銀翼要塞 (TW)"}, -- 爱发电用户_8xs3
    {"黑哥哥-世界之樹 (TW)"}, -- 爱发电用户_fdc1d
    {"Kuroni-Blackhand (US)"}, 
    {"Nodwa-Blackhand (US)"}, 
    {"Deijava-Illidan (US)"}, 
    {"Epriestin-TarrenMill (EU)"}, 
    {"Nascente-TarrenMill (EU)"}, 
    {"Longmer-Illidan (US)"}, -- 爱发电用户_4116d (爱发电)
    {"Phæro-Antonidas (EU)", "Callistò-Antonidas (EU)"}, 
    {"Synthatt-Illidan (US)"}, 
    {"Holystora-Antonidas (EU)"}, 
    {
        "|cffff8000Everessian-Ravencrest (EU)|r",
        "|cffff8000Thundaem-Ravencrest (EU)|r",
        "|cffff8000Shylanelle-Ravencrest (EU)|r",
        "|cffff8000Alenlin-Ravencrest (EU)|r",
        "|cffff8000Kulresh-Ravencrest (EU)|r",
        "|cffff8000Thurådin-Ravencrest (EU)|r",
    },
    {"Shendreakah-Zul'jin (US)"}, 
    {
        "|cffff8000Lucen-Terokkar (EU)|r",
        "|cffff8000Apexion-Terokkar (EU)|r",
        "|cffff8000Moonwhisper-Terokkar (EU)|r",
        "|cffff8000Wildrunner-Terokkar (EU)|r",
    },
    {"Fourdigitiq-Blackrock (EU)"}, 
    {"Leako-Draenor (EU)"}, 
    {"|cffff8000Asuranpala-Draenor (EU)|r"}, 
    {"|cffff8000Poolparty-Khaz'goroth (US)|r"}, 
    {"Tenspiritak-Drakthul (EU)"}, 
    {"Darrágh-Blackrock (EU)"}, 
    {"Cerrmor-Stormrage (US)"}, 
    {"Gordonfreems-Illidan (US)"}, 
    {"Saphiren-Azralon (US)"}, 
    {"Evangeleena-Outland (EU)"}, 
    {"Æleluia-Hyjal (EU)"}, 
    {
        "Druladin-Blackhand (EU)",
        "Drumane-Blackhand (EU)",
        "Drupriest-Blackhand (EU)",
        "Druvoke-Blackhand (EU)",
        "Drumonji-Blackhand (EU)",
    },
    {"Saintara-Blackhand (EU)"}, 
    {"|cffff8000Lúthieñ-Ravencrest (EU)|r"}, 
    {"Jeânnîne-Hyjal (EU)"}, 
    {
        "Angelofbliss-TarrenMill (EU)",
        "Angelique-Dawnbringer (EU)",
    },
    {"Stormpork-Silvermoon (EU)"}, 
    {"日理万基-罗宁 (CN)"}, -- LPRO (爱发电)
    {"Kimo-海克泰尔 (CN)"}, -- 爱发电用户_30f63 (爱发电)
    {"Fróger-TarrenMill (EU)"}, 
    {"风不竞-影之哀伤 (CN)"}, -- 空想无量自在 (爱发电)
    {"白夜之翼-影之哀伤 (CN)"}, -- 大宇 (爱发电)
    {"絵野-金色平原 (CN)"}, -- Neet_F (爱发电)
    {"Shichiki-Antonidas (EU)"}, 
    {
        "|cfffb6f92露露缇娅-迅捷微风 (CN)|r",
        "|cfffb6f92露露緹婭灬-迅捷微风 (CN)|r",
        "|cfffb6f92露露缇娅丶-迅捷微风 (CN)|r",
        "|cfffb6f92露露緹婭丶-迅捷微风 (CN)|r",
        "|cfffb6f92露露缇娅丶-霜语 (CN)|r",
        "|cfffb6f92露露缇娅灬-霜语 (CN)|r",
        "|cfffb6f92露露缇娅-时光III (CN)|r",
    }, -- 露露缇娅 (爱发电)
    {
        "|cfffb6f92Rëat-Silvermoon (EU)|r",
        "|cfffb6f92Reatsham-Silvermoon (EU)|r",
        "|cfffb6f92Reatvoker-Silvermoon (EU)|r",
    },
    {"Daydream-Dalaran (EU)"}, 
    {"|cffff8000Aschgewitter-Eredar (EU)|r"}, 
    {"三号-熊猫酒仙 (CN)"}, -- 爱发电用户_sUE4
    {"远古列王守卫-回音山 (CN)"}, -- 牌牌骑
    {"Huf-ArgentDawn (EU)"}, 
    {"吕小美-震地者 (CN)"}, -- 假寐的死神 (爱发电)
    {
        "Tdps-Ragnaros (EU)",
        "Rosehip-Ragnaros (EU)",
    },
    {"Daanior-Draenor (EU)"}, 
    {"血蹄凯恩嗯-加丁 (CN)"}, -- 爱发电用户_1e94c
    {"墨染雲湮-白银之手 (CN)"}, -- 墨染雲湮-白银之手
    {"Taudri-Mankrik (US)"}, 
    {"Sproutz-Illidan (US)"}, 
    {
        "|cfffb6f92Floofe-Nightslayer (US)|r",
        "|cfffb6f92Mommie-Nightslayer (US)|r",
        "|cfffb6f92Flewf-Nightslayer (US)|r",
        "|cfffb6f92Twoofe-Nightslayer (US)|r",
        "|cfffb6f92Sloofe-Nightslayer (US)|r",
        "|cfffb6f92Ploofe-Nightslayer (US)|r",
    },
    {"无语了捏-回音山 (CN)"}, -- 我有脂肪肝 (爱发电)
    {"月弥-神圣之歌 (CN)"}, -- 爱发电用户_bb967 (爱发电)
    {"|cfffb6f92Darkquinn-Proudmoore (US)|r"}, 
    {
        "Ekkles-伊弗斯 (TW)",
        "Ekkles-比斯巨兽 (CN)",
        "Ekkles-国王之谷 (CN)",
    }, -- 爱发电用户_ygpT
    {"小凌宝-霜语 (CN)"}, -- 凌宝 (爱发电)
    {
        "無穷丶-霜语 (CN)",
        "无窮丿-霜语 (CN)",
        "無窮丿-霜语 (CN)",
        "无窮灬-霜语 (CN)",
        "无穷丿-霜语 (CN)",
        "无穷灬-霜语 (CN)",
        "无穷丶-霜语 (CN)",
        "无窮丨-霜语 (CN)",
        "無穷灬-霜语 (CN)",
        "無穷丿-霜语 (CN)",
        "無窮丨-霜语 (CN)",
        "觜火猴-霜语 (CN)",
        "壁水貐-霜语 (CN)",
        "张月鹿丶-霜语 (CN)",
        "炫若琉璃-霜语 (CN)",
    }, -- 无穷 (爱发电)
    {"安格籤牛扒-日落沼澤 (TW)"}, -- 安格籤牛扒 @TW 日落沼澤 (Ko-fi)
    {
        "Clarine-霜语 (CN)",
        "Clariest-霜语 (CN)",
        "Claramists-霜语 (CN)",
        "Whitecat-霜语 (CN)",
        "Claramints-霜语 (CN)",
    } -- 爱发电用户_9Yqv (爱发电)
}

local supporters2 = { -- 有些早期的发电记录已经丢失了……
    {"|cfffb6f92钛锬|r", "爱发电"}, 
    {"|cffff8000呆小七|r", "爱发电"}, 
    {"黑色之城", "爱发电"}, 
    {"flappysmurf", "爱发电"}, 
    {"Mike", "爱发电"}, 
    {"七月核桃丶", "爱发电"}, -- 2022-08-08 爱发电用户_ac5d4
    {"|cffff8000Smile|r", "爱发电"}, 
    {"|cffff8000黑诺|r", "爱发电"}, 
    {"古月文武", "爱发电"},
    {"CC", "爱发电"},
    {"Shawn", "爱发电"}, 
    {"蓝色-理想", "爱发电"},
    {"席慕容", "爱发电"},
    {"星空", "爱发电"}, 
    {"年复一年路西法", "爱发电"}, 
    {"阿哲", "爱发电"}, 
    {"Sjerry", "爱发电"}, -- 2022-11-04 爱发电用户_7957f
    {"|cfffb6f92warbaby|r", "爱不易"}, 
    {"6ND8", "爱发电"}, 
    {"伊莉丝翠的眷顾", "爱发电"}, 
    {"批歪", "爱发电"},
    {"音速豆奶", "爱发电"}, -- 2022-11-29 爱发电用户_83f12
    {"ZzZ", "爱发电"}, 
    {"月神之韧", "爱发电"}, 
    {"Smile", "爱发电"}, 
    {"Si", "爱发电"}, 
    {"晓文", "爱发电"}, 
    {"六月的奶德", "爱发电"}, -- 2023-01-26 爱发电用户_15402
    {"握握", "爱发电"}, -- 2023-05-10 爱发电用户_a3e3a
    {"千雪之心", "爱发电"}, -- 2023-05-25 爱发电用户_2a168
    {"朝", "爱发电"}, 
    {"Sonichunter", "爱发电"}, 
    {"ATOMS. ོ", "爱发电"}, -- 2023-07-13 爱发电用户_4f365
    {"微樓聽雨", "爱发电"}, -- 2023-07-20 爱发电用户_8xs3
    {"往事", "爱发电"}, 
    {"哄哄", "爱发电"}, 
    {"acm447", "爱发电"}, 
    {"|cffff8000花爺|r", "爱发电"}, 
    {"黑哥哥", "爱发电"}, -- 2023-09-23 爱发电用户_fdc1d
    {"得闲饮茶", "爱发电"}, 
    {"北方", "爱发电"}, 
    {"Kuro", "Ko-fi"}, 
    {"Nodwa", "Ko-fi"}, 
    {"Kyoman", "Ko-fi"}, 
    {"Sharelia", "Ko-fi"}, 
    {"Longmer", "爱发电"}, -- 2023-12-23 爱发电用户_4116d (爱发电)
    {"Nascente", "Ko-fi"}, 
    {"nas4", "爱发电"}, -- 2023-12-27 爱发电用户_nas4 (爱发电)
    {"Phæro", "Ko-fi"}, 
    {"Jane", "Ko-fi"}, 
    {"拜拜", "爱发电"}, -- 2024-02-26 爱发电用户_bcb32
    {"qwe#6664", "KOOK"}, -- 2024-02-26 爱发电用户_QBbY
    {"Synthatt", "Ko-fi"}, 
    {"devo", "Ko-fi"}, 
    {"QBbY", "爱发电"}, -- 2024-04-09 爱发电用户_QBbY
    {"|cff7fff00Chris|r", "Ko-fi"}, 
    {"Pandora", "Ko-fi"}, 
    {"|cffff8000Martin van Vuuren|r", "Ko-fi"}, 
    {"Shendreakah", "Ko-fi"}, 
    {"8xs3", "爱发电"}, -- 2024-05-12 爱发电用户_8xs3
    {"|cff7fff00Palymoo|r", "Ko-fi"}, 
    {"Winkupo", "Ko-fi"}, 
    {"|cffff8000Serghei Iakovlev|r", "Ko-fi"}, 
    {"Rou", "Ko-fi"}, 
    {"Leako", "Ko-fi"}, 
    {"lfence", "Ko-fi"}, 
    {"|cffff8000AsuranDex|r", "Ko-fi"}, 
    {"fca53", "爱发电"}, -- 2024-07-01 爱发电用户_fca53
    {"Likle", "Ko-fi"}, 
    {"eWhK", "爱发电"}, -- 2024-07-03 爱发电用户_eWhK
    {"|cffff8000Poolparty|r", "Ko-fi"}, 
    {"Tenspiritak", "Ko-fi"}, 
    {"Jim", "Ko-fi"}, 
    {"Cerrmor-Stormrage", "Ko-fi"}, 
    {"Drumonji-Blackhand", "Ko-fi"}, 
    {"Intuition", "Ko-fi"}, 
    {"Gordon Freeman", "Ko-fi"}, 
    {"Saphiren", "Ko-fi"}, 
    {"Milda", "Ko-fi"}, 
    {"eXtRa", "Ko-fi"}, 
    {"男月月", "Ko-fi"}, 
    {"Akanma·Starsong", "爱发电"}, 
    {"Druladin-Blackhand", "Ko-fi"}, 
    {"|cffff8000Zion|r", "Ko-fi"}, 
    {"Saintara-Blackhand", "Ko-fi"}, 
    {"Jânine", "Ko-fi"}, 
    {"Angelofbliss", "Ko-fi"}, 
    {"Magicpork", "Ko-fi"}, 
    {"LPRO", "爱发电"}, 
    {"30f63", "爱发电"}, 
    {"760ee", "爱发电"}, 
    {"Xonqevo", "Ko-fi"}, 
    {"Fróger", "Ko-fi"}, 
    {"空想无量自在", "爱发电"}, 
    {"大宇", "爱发电"}, 
    {"httpete", "Ko-fi"}, 
    {"Neet_F", "爱发电"}, 
    {"冷冽谷尬舞队队长", "爱发电"}, 
    {"Shichiki-EU-Antonidas", "Ko-fi"}, 
    {"|cfffb6f92露露缇娅|r", "爱发电"}, 
    {"luana11", "Ko-fi"}, 
    {"|cffff8000Aschgewitter - Eredar|r", "Ko-fi"}, 
    {"爱发电用户_sUE4", "爱发电"}, 
    {"无多路", "爱发电"}, 
    {"Huf", "Ko-fi"}, 
    {"假寐的死神", "爱发电"}, 
    {"Tdps-Ragnaros", "Ko-fi"}, 
    {"牌牌骑", "爱发电"}, 
    {"Daanior-Draenor", "Ko-fi"}, 
    {"爱发电用户_1e94c", "爱发电"}, 
    {"Kaymi", "Ko-fi"}, 
    {"Venarius", "Ko-fi"}, 
    {"墨染雲湮-白银之手", "爱发电"}, 
    {"Shyn", "Ko-fi"}, 
    {"|cffff8000Taudry|r", "Ko-fi"}, 
    {"Ko-fi Supporter", "Ko-fi"}, 
    {"Sproutz", "Ko-fi"}, 
    {"|cffff8000Chrystal|r", "Ko-fi"}, 
    {"Natalz", "Ko-fi"}, 
    {"|cfffb6f92Floofe|r", "Ko-fi"}, 
    {"我有脂肪肝", "爱发电"}, 
    {"奶德史塔克-A'lar CN", "Ko-fi"}, 
    {"爱发电用户_bb967", "爱发电"}, 
    {"施然", "爱发电"}, 
    {"|cfffb6f92Quinn|r", "Ko-fi"}, 
    {"爱发电用户_ygpT", "爱发电"}, 
    {"Sc千寻", "爱发电"}, 
    {"凌宝", "爱发电"}, 
    {"无穷", "爱发电"}, 
    {"安格籤牛扒 @TW 日落沼澤", "Ko-fi"}, 
    {"爱发电用户_78176", "爱发电"}, 
    {"Yijx", "爱发电"}, 
    {"爱发电用户_9Yqv", "爱发电"}, 
}

local tests = {
    ["Rutha-Lycanthoth"] = true,
    ["Programming-BurningLegion"] = true,
    ["Programming-影之哀伤"] = "goat",
    ["篠崎-影之哀伤"] = "goat",
    ["蜜柑-影之哀伤"] = "goat",
    ["萝露-影之哀伤"] = "goat",
}

local wowSupporters = {}

do
    for _, t in pairs(supporters1) do
        for i, name in pairs(t) do
            local fullName
            if strfind(name, "^|") then
                fullName = strmatch(name, "^|cff......(.+%-.+) %(%u%u%)|r$")
                if strfind(name, "^|cffff8000") then
                    wowSupporters[fullName] = "mvp"
                else
                    wowSupporters[fullName] = "goat"
                end
            else
                fullName = strmatch(name, "^(.+%-.+) %(%u%u%)$")
                wowSupporters[fullName] = true
            end
        end
    end
end

if addonName == "Cell" then 
    ns.supporters1 = supporters1
    ns.supporters2 = supporters2
    ns.wowSupporters = Cell.funcs.TMergeOverwrite(wowSupporters, tests)
else
    ns.cellSupporters = wowSupporters
end