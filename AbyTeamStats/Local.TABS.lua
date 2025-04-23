local _, TS = ...

TS.DATA_VERSION = 20250207

--总览数据 引领潮流 Ahead of the Curve
TS.VERSION_BOSSES = { -41298, "加", -40253, "蛛" } ---17107, "龙", -18253, "鳞", -19350, "菲" , -19350, "菲", -18253, "鳞", -17107, "龙", -15470, "狱", -14460, "帝", -15134, "希", -13784, "艾", -14068, "恩", -13322, "吉", -13418, "乌", 12110, "阿" -11874, "基", -11195, "古", -11194, "萨", -11581, "海", 


--总览数据 钥石大师&钥石英雄 
local FIRST_TAB = {
    tab = "总览",
    ids = { -20525, -20526, -41533, -40952, -40951 }, -- "S2大师", "S2英雄", --非"钥石英雄:xx（限时完成20级或更高钥石史诗副本获得传送门奖励）"
    widths = { 54, 54, 54, 54, 54 },
    names = { "S1大师", "S1英雄", "S2大师", "S2英雄", "S2传奇", },
    tips = { "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", "钥石大师（账号共享，任意角色钥石2000分）", "钥石英雄（账号共享，任意角色钥石2500分）", "钥石传奇（账号共享，任意角色钥石3000分）" },
    reports = { false, false, false, false, false, },
}

--更新方法：https://github.com/adavak/wow_db_csv_diff/blob/main/dbdiff_cn/achievement.csv

--总览数据 团本1 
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
        diff = { "|cff19CCF9尼鲁巴尔|r", "英雄", "史诗", },
        tab = "尼鲁巴尔王宫",
    },
}

--总览数据 团本2
local INSTANCES2 = {
    {
        bosses = {
            { "维克茜和磨轮", 41300, 41301, { 41302, -41299, }, },
            { "血腥大熔炉", 41304, 41305, { 41306, -41303, }, },
            { "里克·混响", 41308, 41309, { 41310, -41307, }, },
            { "斯提克斯·堆渣", 41312, 41313, { 41314, -41311, }, },
            { "链齿狂人洛肯斯多", 41316, 41317, { 41318, -41315, }, },
            { "独臂盜匪", 41320, 41321, { 41322, -41319, }, },
            { "穆格·兹伊，安保头子", 41324, 41325, { 41326, -41323, }, },
            { "铬武大王加里维克斯", 41328, 41329, { 41330, -41327, }, },
        },
        diff = { "|cff19CCF9安德麦|r", "英雄", "史诗", },
        tab = "解放安德麦",
    },
}

--建表 总览，添加数据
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


--添加表2，史诗钥石评分
local tip = "副本评分(最高层数), 绿色限时, 灰色超时"
table.insert(TABS, {
    tab = DUNGEON_SCORE, --"史诗钥石评分",
    special = "season_mythic",
    specialIDs = { 0, 504, 506, 499, 500, 370, 247, 525, 382, }, --查询db_dungeons.lua，RaidedIO
    widths = { 60, 60, 60, 80, 60, 80, 60, 60, 60, },
    tips = { "", tip, tip, tip, tip, tip, tip, tip, tip, },
    names = { "总分", "暗焰裂口", "燧酿酒庄", "圣焰隐修院", "驭雷栖巢", "麦卡贡车间",  "暴富矿区", "水闸行动", "伤逝剧场", },  --查询SavedInstances
})

--添加表3，千钧一发 Cutting Edge
table.insert(TABS, {
    tab = "千钧一发",
    any_done = true,
    ids = {
        {-41297},{-40254},
        {-19351},{-18254}, {-17108}, 
        {-15471},{-15135}, {-14461}, 
        {-14069}, {-13785}, {-13419}, {-13323}, {-12535},
        {-12111}, {-11875}, {-11192}, {-11580}, {-11191},
        {-10045}, {-9443}, {-9442},
        {-8401, -8400}, {-8260}, 
        {-8238}, {-7487}, {-7486}, {-7485},
    },
    widths = { 36,36,36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, 36, },
    tips = {
        "千钧一发：铬武大王加里维克斯", "千钧一发：安苏雷克女王", 
        "千钧一发：火光之龙菲莱克","千钧一发：鳞长萨卡雷斯","千钧一发：噬雷之龙", 
        "千钧一发：典狱长", "千钧一发：希尔瓦娜斯", "千钧一发：德纳修斯大帝",
        "千钧一发：恩佐斯", "千钧一发：艾萨拉", "千钧一发：乌纳特", "千钧一发：吉安娜", "千钧一发：戈霍恩",
        "千钧一发：阿古斯", "千钧一发：基尔加丹", "千钧一发：古尔丹", "千钧一发：海拉", "千钧一发：萨维斯",
        "千钧一发：黑暗之门（阿克蒙德）", "千钧一发：黑手的熔炉", "千钧一发：元首之陨",
        "千钧一发：加尔鲁什·地狱咆哮（10人或25人）", "千钧一发：莱登", "千钧一发：雷神",
        "千钧一发：惧之煞", "千钧一发：大女皇夏柯希尔", "千钧一发：皇帝的意志",
    },
    names = { "大王","蛛王","火龙","鳞长","噬雷", "典狱", "希瓦", "大帝", "恩佐", "艾萨", "乌纳", "珍娜", "戈霍", "阿古", "基丹", "古尔", "海拉", "萨维", "阿克", "黑手", "悬槌", "小吼", "莱登", "雷神", "永春", "恐心", "魔古" },
})

TS.TABS = TABS
for _, v in ipairs(TABS) do v.numCols = #(v.specialIDs or v.ids) end

--[==[
-- 鼠标移到统计项目上 /run a=GetMouseFocus().id print(a, GetAchievementInfo(a))

--]==]
