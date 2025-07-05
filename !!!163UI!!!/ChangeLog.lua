U1ChangeLogFrame.TitleText:SetText("|cff19CCF9老农整合包|r|cffFFFFFF-更新说明|r");
-- 新增图片代码 --
local logo = U1ChangeLogFrame:CreateTexture(nil, "ARTWORK")
logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\aitocar.blp")
logo:SetSize(220, 220)
logo:SetPoint("LEFT", U1ChangeLogFrame.TitleText, "RIGHT", 50, -125)

U1ChangeLogFrame.ContentText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE");
U1ChangeLogFrame.ContentText:SetText([[|cffFF8000★衷心感谢 KeiraMetz @ NGA 鼎力帮助，修复众多插件问题★|r

|cff19CCF9[2025年7月5日更新内容][337版]：|r
1.坐骑收集日志(MCL)下架，使用收集者悬赏助手(BountyHelper)升级到1.03b
（BountyHelper：ESC键——点击“蓝底箭头图标”，进入插件界面）
（MCL：Interface\AddOns文件夹下，请删除MCL文件夹）
2.背包物品同步(Syndicator)升级到211
3.稀有精英探测(RareScanner)升级到11.1.7.5
4.便捷小工具插件(Plumber)升级到1.7.1
5.多米诺动作条(Dominos)升级到11.1.7
6.DBM五人副本模块(DBM-Dungeons)升级到201
7.幻化装备提示(CanIMogIt)升级到2.6.2
8.背包增强插件(Baganator)升级到703
9.拍卖小助手(Auctionator)升级到282
10.游戏界面移动(BlizzMove)升级到3.6.22
11.团队框架(Cell)升级到254
12.控制技能提示(BigDebuffs)升级到51
13.仲夏节地图标记(HandyNotes_MidsummerFireFestival)下架
（Interface\AddOns文件夹下，请删除HandyNotes_MidsummerFireFestival文件夹）
14.伤害统计(Details)升级到20250704.13626.165
15.任务指示线(WaypointUI)升级到0.0.1 (Beta 8)

|cff19CCF9[2025年7月4日更新内容][335、6版]：|r
1.坐骑收集日志(MCL)，独家加入【世界事件-收集者的悬赏，提升5%概率坐骑】
2.控制技能提示(BigDebuffs)升级到50
3.任务指示线(WaypointUI)升级到0.0.1 (Beta 7.0.1)
4.团长工具(MRT)升级到5190
5.稀有精英探测(RareScanner)升级到11.1.7.3
6.装备比较评分(Pawn)升级到2.11.1
7.DBM五人副本模块(DBM-Dungeons)升级到200
8.游戏界面移动(BlizzMove)升级到3.6.21
9.老农小功能集(LNui)升级到20250703
10.地图标记(HandyNotes)升级到1.6.25
11.背包物品同步(Syndicator)升级到210
12.多米诺动作条(Dominos)升级到11.1.6
13.AFK屏保(AFKS)升级到1.10.1

|cff19CCF9[2025年6月29日更新内容][333、4版]：|r
1.最后一批粉丝榜新增完毕，自此绝版
2.稀有精英探测(RareScanner)升级到11.1.7.2
3.仲夏火焰节(HandyNotes_MidsummerFireFestival)升级到3.06
4.技能CD就绪(CooldownDone)升级到1.5.1
5.大米战利品查询(KeystoneLoot)升级到1.10.2
6.AFK屏保(AFKS)升级到1.10.0
7.任务指示线(WaypointUI)升级到0.0.1 (Beta 7)

|cff19CCF9[2025年6月26日更新内容][332版]：|r
1.任务指示线(WaypointUI)升级到0.0.1 (Beta 6)
2.头像血条颜色(HealthBarColor)升级到3.5.6
3.仲夏火焰节(HandyNotes_MidsummerFireFestival)升级到3.03
4.地图全笔记(HandyNotes_MapNotes)升级到2.9.5
5.伤害统计(Details)升级到20250622.13623.165
6.老农小功能集(LNui)升级到20250625
7.便捷小工具插件(Plumber)升级到1.7.0-d
8.装备装等观察(ItemInfoOverlay)升级到2.3.17-bugfix
9.稀有精英探测(RareScanner)升级到11.1.7.1
10.游戏界面移动(BlizzMove)升级到3.6.19
11.源生血条增强(PlateColor)升级到20250625
12.背包增强插件(Baganator)升级到700

|cff19CCF9[2025年6月21日更新内容][330、1版]：|r
1.鼠标提示增强(TipTac)升级到25.06.20
2.技能CD就绪(CooldownDone)升级到1.5.0
3.大米路线规划(MythicDungeonTools)升级到5.4.3
4.源生血条增强(PlateColor)升级到20250620
5.仲夏火焰节(HandyNotes_MidsummerFireFestival)新增
（老农插件中心-地图任务-地图标记-14仲夏节，打上钩子启用）
6.缓解卡动作条(TalentTreeTweaks)升级到1.12.44
7.背包增强插件(Baganator)升级到699
8.背包物品同步(Syndicator)升级到209

|cff19CCF9[2025年6月20日更新内容][328、9版]：|r
1.大脚黑市(BFBlackMarket)升级到r8
2.大脚工匠(BFCraftsman)升级到r16
3.装备装等观察(ItemInfoOverlay)升级到2.3.16
4.AFK屏保(AFKS)升级到1.9.10
5.站位提醒(GTFO)升级到5.17.3
6.地图全笔记(HandyNotes_MapNotes)升级到2.9.4
7.老农小功能集(LNui)升级到20250619
8.便捷小工具插件(Plumber)新增
9.技能超距提示(tullaRange)升级到11.1.1
10.宠物战队(Rematch)升级到5.2.10
11.库文件(!!!Libs)升级到20250620
12.鼠标提示增强(TipTac)升级到25.06.19
13.补全老农插件中心所有插件“配置选项”直达设置界面。后空翻四周跪谢 KeiraMetz @ NGA 

|cff19CCF9[2025年6月19日更新内容][326、7版]：|r
1.拍卖小助手(Auctionator)升级到281
2.背包增强插件(Baganator)升级到698
3.地图全笔记(HandyNotes_MapNotes)升级到2.9.3
4.装备装等观察(ItemInfoOverlay)升级到2.3.15
5.背包物品同步(Syndicator)升级到208
6.传送通报(TeleportAnnouncer)升级到1.7.0
7.任务指示线(WaypointUI)升级到0.0.1 (Beta 5.5)
8.伤害统计(Details)升级到20250616.13616.165
9.游戏界面移动(BlizzMove)升级到3.6.18
10.缓解卡动作条(TalentTreeTweaks)升级到1.12.43
11.任务指南(BtWQuests)升级到2.54.0
12.技能冷却计时(OmniCC)升级到11.2.4
13.邮箱增强(Postal)升级到4.2.8
14.稀有精英探测(RareScanner)升级到11.1.7
15.角色进度查询(SavedInstances)升级到11.1.4
16.属性溢出提示(TrueStatValues)升级到1.4.5
17.聊天过滤器(WindChatFilter)升级到1.6.1
18.WA(WeakAuras)升级到5.19.12
19.大米计时增强(AngryKeystones)升级到0.32.8

|cff19CCF9[2025年6月16日更新内容][325版]：|r
1.背包增强插件(Baganator)升级到697
2.任务指示线(WaypointUI)升级到0.0.1 (Beta 4)
3.稀有精英探测(RareScanner)升级到11.1.5.9
4.装备装等观察(ItemInfoOverlay)升级到2.3.12
5.进一步优化调整

|cff19CCF9[2025年6月10日更新内容][324版]：|r
1.新增斗鱼、B站主播专属图标
2.背包增强插件(Baganator)升级到696
3.世界任务增强(WorldQuestTracker)升级到11.1.5.533
4.任务指示线(WaypointUI)升级到0.0.1 (Beta 3.5)
5.库文件(!!!Libs)升级到20250608
6.缓解卡动作条(TalentTreeTweaks)升级到1.12.42
7.WA(WeakAuras)升级到5.19.11

|cff19CCF9[2025年6月7日更新内容][323版]：|r
1.任务指示线(WaypointUI)新增
2.优化有新版整合包更新通报功能
3.控制技能提示(BigDebuffs)升级到49
4.直观客人订单列表(PatronOffers)升级到1.2a
5.稀有精英探测(RareScanner)升级到11.1.5.8
6.背包物品同步(Syndicator)升级到207

|cff19CCF9[2025年6月6日更新内容][321、2版]：|r
1.老农小功能集(LNui)新增有新版整合包更新通报功能
2.Hekili输出助手(Hekili)升级到11.1.5-1.0.8
3.装备装等观察(ItemInfoOverlay)升级到2.3.11
4.背包物品同步(Syndicator)升级到206
5.背包增强插件(Baganator)升级到695
6.地图全笔记(HandyNotes_MapNotes)升级到2.9.1

|cff19CCF9[2025年6月4日更新内容][320版]：|r
1.控制技能提示(BigDebuffs)升级到48
2.地图全笔记(HandyNotes_MapNotes)升级到2.9.0
3.装备比较评分(Pawn)升级到2.10.14
4.技能CD就绪(CooldownDone)升级到1.4.4
5.背包增强插件(Baganator)升级到694

|cff19CCF9[2025年6月3日更新内容][319版]：|r
1.稀有精英探测(RareScanner)升级到11.1.5.7
2.WA(WeakAuras)升级到5.19.10
3.老农小功能集(LNui)“嗜血等技能语音”语音文件优化，新增“集合石进组后提示加入的是什么副本”功能
4.战斗计时(163UI_CombatTimer)计时器使用阵营图标，进出战斗使用职业图标
5.新一批粉丝榜新增完毕，同步删除重复申请者，新增抖音主播专属图标
6.装备装等观察(ItemInfoOverlay)升级到2.3.10
7.地图全笔记(HandyNotes_MapNotes)升级到2.8.9

|cffFF1A1A----------------没有更多内容了----------------|r
]])
