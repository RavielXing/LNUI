local _, TS = ...

TS.DATA_VERSION = 20250726

--更新方法：https://wago.tools/db2/Achievement?locale=zhCN
--插件有对比成就（GetAchievementComparisonInfo）和对比统计（GetComparisonStatistic）两种入库方法，AchievementID负值代表对比成就，正值代表对比统计。对比成就可获取战网下成就具体获取日期，对比统计可获取特定角色的完成次数

-- 总览数据 引领潮流 Ahead of the Curve
TS.VERSION_BOSSES = { -41624, "迪", -41298, "加", -40253, "蛛" } --17107, "龙", -18253, "鳞", -19350, "菲" , -19350, "菲", -18253, "鳞", -17107, "龙", -15470, "狱", -14460, "帝", -15134, "希", -13784, "艾", -14068, "恩", -13322, "吉", -13418, "乌", 12110, "阿" -11874, "基", -11195, "古", -11194, "萨", -11581, "海", 

--总览数据 钥石分数成就
local FIRST_TAB = {
    tab = "总览",
    ids = { -41533, -40952, -40951, -20525, -20526,}, 
    widths = { 54, 54, 54, 54, 54,},
    names = { "S2大师", "S2英雄", "S2传奇", "S1大师", "S1英雄",},
    tips = { "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", "钥石传奇（账号共享，任意角色钥石3000分）", "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", },
    reports = { false, false, false, false, false,},
}

--[[local FIRST_TAB = {
    tab = "总览",
    ids = { -41973, -42171, -42172, -41533, -40952, -40951,}, 
    widths = { 54, 54, 54, 54, 54, 54,},
    names = { "S3大师", "S3英雄", "S3传奇", "S2大师", "S2英雄", "S2传奇", },
    tips = { "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", "钥石传奇（账号共享，任意角色钥石3000分）", "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", "钥石传奇（账号共享，任意角色钥石3000分）",},
    reports = { false, false, false, false, false, false,},
}]]--S3

-- 总览数据 团本1 
local INSTANCES = {
    {
        bosses = {
            { "噬灭者乌格拉克斯", 40268, 40269, { 40270, -40236, }, },
            { "血缚恐魔", 40272, 40273, { 40274, -40237, }, },
            { "苏雷吉队长席克兰", 40276, 40277, { 40278, -40238, }, },
            { "拉夏南", 40280, 40281, { 40282, -40239, }, },
            { "虫巢扭曲者欧维纳克斯", 40284, 40285, { 40286, -40240, }, },
            { "节点女亲王凯威扎", 40288, 40289, { 40290, -40241, }, },
            { "流丝之庭", 40292, 40293, { 40294, -40242, }, },
            { "安苏雷克女王", 40296, 40297, { 40298, -40243, }, },
        },
        diff = { "尼鲁巴尔", "英雄", "史诗", },
        tab = "尼鲁巴尔王宫",
    },
}
--[[local INSTANCES = {
    {
        bosses = {
            { "集能哨兵", 41634, 41635, { 41636, -41604, }, },
            { "卢米萨尔", 41638, 41639, { 41640, -41605, }, },
            { "缚魂者娜欣达利", 41642, 41643, { 41644, -41606, }, },
            { "熔炉编织者阿拉兹", 41646, 41647, { 41648, -41607, }, },
            { "狩魂猎手", 41650, 41651, { 41652, -41608, }, },
            { "弗兰克提鲁斯", 41654, 41655, { 41656, -41609, }, },
            { "节点之王萨哈达尔", 41658, 41659, { 41660, -41610, }, },
            { "诸界吞噬者迪门修斯", 41662, 41663, { 41664, -41611, }, },
        },
        diff = { "法力熔炉", "英雄", "史诗", },
        tab = "法力熔炉：欧米伽",
    },
}]]--S3 替换王宫

-- 总览数据 团本2
local INSTANCES2 = {
    {
        bosses = {
            { "维克茜和磨轮", 41300, 41301, { 41302, -41229, }, },
            { "血腥大熔炉", 41304, 41305, { 41306, -41230, }, },
            { "里克·混响", 41308, 41309, { 41310, -41231, }, },
            { "斯提克斯·堆渣", 41312, 41313, { 41314, -41232, }, },
            { "链齿狂人洛肯斯多", 41316, 41317, { 41318, -41233, }, },
            { "独臂盗匪", 41320, 41321, { 41322, -41234, }, },
            { "穆格·兹伊，安保头子", 41324, 41325, { 41326, -41235, }, },
            { "铬武大王加里维克斯", 41328, 41329, { 41330, -41236, }, },
        },
        diff = { "安德麦", "英雄", "史诗", },
        tab = "解放安德麦",
    },
}

-- 建表 总览，添加数据
local TABS = {}

do
    local tab = FIRST_TAB
    local one = { ids = {}, names = {}, tips = {}, tab = tab.tab, widths = {}, reports = {} }
    for i = 1, #tab.ids do
        if tab.names[i] and #tab.names[i] > 0 then
            one.ids[i] = tab.ids[i]
            one.names[i] = tab.names[i]
            one.tips[i] = tab.tips[i]
            one.widths[i] = tab.widths[i]
            one.reports[i] = tab.reports[i]
        end
    end

    for i, ins in ipairs(INSTANCES) do
        for j, diff in ipairs(ins.diff) do
            if diff and #diff > 0 then
                local bosses = {}
                for k = 1, #ins.bosses do
                    bosses[k] = ins.bosses[k][j + 1]
                end
                table.insert(one.ids, bosses)
                table.insert(one.names, diff)
                table.insert(one.reports, ins.report == nil and true or ins.report)
                table.insert(one.widths, 63)
            end
        end
    end

    for i, ins in ipairs(INSTANCES2) do
        for j, diff in ipairs(ins.diff) do
            if diff and #diff > 0 then
                local bosses = {}
                for k = 1, #ins.bosses do
                    bosses[k] = ins.bosses[k][j + 1]
                end
                table.insert(one.ids, bosses)
                table.insert(one.names, diff)
                table.insert(one.reports, ins.report == nil and true or ins.report)
                table.insert(one.widths, 63)
            end
        end
    end

    tinsert(TABS, one)
end

-- 添加表2，史诗钥石评分
local tip = "副本评分(最高层数), 绿色限时, 灰色超时"
table.insert(TABS, {
    tab = DUNGEON_SCORE, --"史诗钥石评分"
    special = "season_mythic",
    specialIDs = { 0, 504, 506, 500, 370, 247, 382, 499, 525,},
    widths = { 60, 60, 60, 60, 60, 60, 60, 60, 60, },
    tips = { "", tip, tip, tip, tip, tip, tip, tip, tip, },
    names = { "钥石评分", "裂口", "酒庄", "驭雷", "车间", "暴富", "剧场", "圣焰", "水闸",},
})

--[[local tip = "副本评分(最高层数), 绿色限时, 灰色超时"
table.insert(TABS, {
    tab = DUNGEON_SCORE, --"史诗钥石评分"
    special = "season_mythic",
    specialIDs = { 0, 499, 525, 378, 391, 392, 503, 505, 542,}, --MapChallengeMode
    widths = { 60, 60, 60, 60, 60, 60, 60, 60, 60, },
    tips = { "", tip, tip, tip, tip, tip, tip, tip, tip, },
    names = { "钥石评分", "圣焰", "水闸", "赎罪", "天街", "宏图", "回响", "破晨", "圆顶",},
})]]--S3

-- 添加表3，千钧一发 Cutting Edge
table.insert(TABS, {
    tab = "千钧一发",
    any_done = true,
    dynamic_columns = true, -- 新增标志，表示动态生成列
    ids = {
        {-41625}, {-41297}, {-40254}, --11.0
        {-19351}, {-18254}, {-17108}, --10.0
        {-15471}, {-15135}, {-14461}, --9.0
        {-14069}, {-13785}, {-13419}, {-13323}, {-12535}, --8.0
        {-12111}, {-11875}, {-11192}, {-11580}, {-11191}, --7.0
        {-10045}, {-9443}, {-9442}, --6.0
        {-8401, -8400}, {-8260}, {-8238}, {-7487}, {-7486}, {-7485}, --5.0
    },
    widths = { 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, 66, },
    tips = {
        "千钧一发：诸界吞噬者迪门修斯|n|cff19CCF9法力熔炉：欧米茄|r",
        "千钧一发：铬武大王加里维克斯|n|cff19CCF9解放安德麦|r",
        "千钧一发：安苏雷克女王|n|cff19CCF9尼鲁巴尔王宫|r",
        "千钧一发：火光之龙菲莱克|n|cff19CCF9阿梅达希尔，梦境之愿|r",
        "千钧一发：鳞长萨卡雷斯|n|cff19CCF9亚贝鲁斯，焰影熔炉|r",
        "千钧一发：莱萨杰丝，噬雷之龙|n|cff19CCF9化身巨龙牢窟|r",
        "千钧一发：典狱长|n|cff19CCF9初诞者圣墓|r",
        "千钧一发：希尔瓦娜斯·风行者|n|cff19CCF9统御圣所|r",
        "千钧一发：德纳修斯大帝|n|cff19CCF9纳斯利亚堡|r",
        "千钧一发：腐蚀者恩佐斯|n|cff19CCF9尼奥罗萨，觉醒之城|r",
        "千钧一发：艾萨拉女王|n|cff19CCF9永恒王宫|r",
        "千钧一发：乌纳特，虚空先驱|n|cff19CCF9风暴熔炉|r",
        "千钧一发：吉安娜·普罗德摩尔|n|cff19CCF9达萨罗之战|r",
        "千钧一发：戈霍恩|n|cff19CCF9奥迪尔|r",
        "千钧一发：寂灭者阿古斯|n|cff19CCF9安托鲁斯，燃烧王座|r",
        "千钧一发：基尔加丹|n|cff19CCF9萨格拉斯之墓|r",
        "千钧一发：古尔丹|n|cff19CCF9暗夜要塞|r",
        "千钧一发：海拉|n|cff19CCF9勇气试炼|r",
        "千钧一发：萨维斯|n|cff19CCF9翡翠梦魇|r",
        "千钧一发：黑暗之门|n|cff19CCF9地狱火堡垒|r",
        "千钧一发：黑手的熔炉|n|cff19CCF9黑石铸造厂|r",
        "千钧一发：元首之陨|n|cff19CCF9悬槌堡|r",
        "千钧一发：加尔鲁什·地狱咆哮（10人或25人）|n|cff19CCF9决战奥格瑞玛|r",
        "千钧一发：莱登|n|cff19CCF9雷电王座|r",
        "千钧一发：雷神|n|cff19CCF9雷电王座|r",
        "千钧一发：惧之煞|n|cff19CCF9永春台|r",
        "千钧一发：大女皇夏柯希尔|n|cff19CCF9恐惧之心|r",
        "千钧一发：皇帝的意志|n|cff19CCF9魔古山宝库|r",
    },
    names = {
        "迪门修斯", "加里维克", "安苏雷克", --11.0
        "菲莱克", "鳞长", "噬雷之龙", --10.0
        "典狱长", "希尔瓦娜", "德纳修斯", --9.0
        "恩佐斯", "艾萨拉", "乌纳特", "吉安娜", "戈霍恩", --8.0
        "阿古斯", "基尔加丹", "古尔丹", "海拉", "萨维斯", --7.0
        "阿克蒙德", "黑手", "马尔高克", --6.0
        "加尔鲁什", "莱登","雷神", "惧之煞", "夏柯希尔", "皇帝意志" --5.0
    },
})

-- 鼠标移到统计项目上 /run a=GetMouseFocus().id print(a, GetAchievementInfo(a))

-- 添加表4，坚韧钥石 Resilient Keystones
local ResilientTip = "钥石坚韧等级（铁钥匙），钥石等级不会降低至相应层数之下|n|cff19CCF9此数据为角色所属战网下的最高进度，可能并非角色本身的坚韧等级，建议根据史诗钥石分数综合进行判断|r"
table.insert(TABS, {
    tab = "坚韧钥石",
    dynamic_columns = true, -- 新增标志，表示动态生成列
    ids = {0, -41724, -41726, -41727, -41728, -41729, -41730, -41731, -41732, -41733, -41734, -41735, -41736, -41737, -41738, },
    widths = {60, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48 },
    names = {"钥石评分", "12","13","14","15","16", "17", "18", "19", "20", "21", "22", "23", "24", "25" },
    tips = {
        "当前赛季的大秘境总评分",
        ResilientTip, ResilientTip, ResilientTip, ResilientTip,
        ResilientTip, ResilientTip, ResilientTip, ResilientTip, ResilientTip,
        ResilientTip, ResilientTip, ResilientTip, ResilientTip, ResilientTip
    },
})

--[[table.insert(TABS, {
    tab = "坚韧钥石（第3赛季）",
    dynamic_columns = true, -- 新增标志，表示动态生成列
    ids = {0, -42149, -42150, -42151, -42152, -42153, -42154, -42155, -42156, -42157, -42158, -42159, -42160, -42161, -42162, -42802, -42803, -42804, -42805, -42806}, 
    widths = {60, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48,},
    names = {"钥石评分", "12","13","14","15","16", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "27", "28", "29", "30",},
    tips = {
        "当前赛季的大秘境总评分",
        ResilientTip, ResilientTip, ResilientTip, ResilientTip,
        ResilientTip, ResilientTip, ResilientTip, ResilientTip, ResilientTip,
        ResilientTip, ResilientTip, ResilientTip, ResilientTip, ResilientTip,
        ResilientTip, ResilientTip, ResilientTip, ResilientTip, ResilientTip,
    },
})]]--

TS.TABS = TABS
for _, v in ipairs(TABS) do v.numCols = #(v.specialIDs or v.ids) end