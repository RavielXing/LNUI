U1ChangeLogFrame.TitleText:SetText("|cff19CCF9老农整合包|r|cffFFFFFF-更新说明|r");
-- 新增图片代码 --
local logo = U1ChangeLogFrame:CreateTexture(nil, "ARTWORK")
logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\aitocar.blp")
logo:SetSize(220, 220)
logo:SetPoint("LEFT", U1ChangeLogFrame.TitleText, "RIGHT", 50, -125)

U1ChangeLogFrame.ContentText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE");
U1ChangeLogFrame.ContentText:SetText([[|cffFF8000★衷心感谢 KeiraMetz @ NGA 鼎力帮助，修复众多插件问题★|r

|cff19CCF9[2025年8月14日更新内容][353版]：|r
1.Hekili输出助手(Hekili)升级到11.2.0-1.0.0h
2.PVP战场框体(BattleGroundEnemies)升级到11.2.0.2
3.控制技能提示(BigDebuffs)升级到54
4.团队报警(DBM-Core)升级到11.2.7
5.多米诺动作条(Dominos)升级到11.2.1
6.站位提醒(GTFO)升级到5.18.3
7.地图标记(HandyNotes)各模块升级到123
8.团长工具(MRT)升级到5200
9.大米路线规划(MythicDungeonTools)升级到5.5.3
10.界任务增强(WorldQuestTracker)升级到11.2.0.536
11.背包物品同步(Syndicator)升级到226
12.背包增强插件(Baganator)升级到728
13.伤害统计(Details)升级到20250811.13666.165
14.地图全笔记(HandyNotes_MapNotes)升级到3.0.4
15.传送菜单(TeleportMenu)修复无炉石玩具报错问题
16.大米计时增强(AngryKeystones)升级到0.32.10
17.幻化装备提示(CaerdonWardrobe)升级到4.0.5
18.DBM五人副本模块(DBM-Dungeons)升级到208
19.直观客人订单列表(PatronOffers)升级到1.2e

|cff19CCF9[2025年8月11日更新内容][350、1版]：|r
1.技能栏保存(Myslot)升级到5.23.3
2.大米路线规划(MythicDungeonTools)升级到5.5.2
3.背包物品同步(Syndicator)升级到225
4.背包增强插件(Baganator)升级到725
5.地图增强(Mapster)升级到1.12.5
6.大米战利品查询(KeystoneLoot)升级到1.10.5
7.队友技能监控(omnicd)升级到2.8.23
8.源生血条增强(PlateColor)升级到20250809
9.角色进度查询(SavedInstances)升级到11.2.1
10.传送菜单(TeleportMenu)升级到11.1-2
11.鼠标提示增强(TipTac)升级到25.08.09
12.聊天过滤器(WindChatFilter)升级到1.6.3
13.密语记录(WhisperPop)修复清空记录的报错
14.PVP战场框体(BattleGroundEnemies)回归
15.控制技能提示(BigDebuffs)升级到53
16.伤害统计(Details)升级到20250809.13659.165
17.Hekili输出助手(Hekili)升级到11.2.0-1.0.0f
18.装备比较评分(Pawn)升级到2.11.5
19.稀有精英探测(RareScanner)升级到11.2.0.2

|cff19CCF9[2025年8月9日更新内容][349版]：|r
1.团队报警(DBM-Core)升级到11.2.6
2.多米诺动作条(Dominos)升级到11.2.0
3.装备升級提示(ItemUpgradeTip)升级到4.0.3
4.源生血条增强(PlateColor)升级到20250808
5.宠物战队(Rematch)升级到5.2.11
6.传送菜单(TeleportMenu)升级到11.1-1
7.任务指示线(WaypointUI)升级到0.0.4
8.世界任务增强(WorldQuestTracker)升级到11.2.0.535
9.幻化装备提示(CaerdonWardrobe)升级到4.0.4

|cff19CCF9[2025年8月8日更新内容][348-2版]：|r
1.缓解卡动作条(TalentTreeTweaks)升级到1.12.52
2.背包物品同步(Syndicator)升级到224-1
3.背包增强插件(Baganator)升级到724-2
4.装备比较评分(Pawn)升级到2.11.4
5.团员信息统计(AbyTeamStats)升级到20250807
6.SUF头像增强(ShadowedUnitFrames)升级到4.4.12
7.任务指示线(WaypointUI)升级到0.0.3
8.传送通报(TeleportAnnouncer)升级到1.7.1
9.任务指南(BtWQuests)升级到2.55.0
10.拍卖小助手(Auctionator)升级到288
11.集合石(MeetingStone)升级到20250805_v1
12.库文件(!!!Libs)升级到20250805
13.DBM五人副本模块(DBM-Dungeons)升级到206
14.团队报警(DBM-Core)升级到11.2.5
15.老农小功能集(LNui)升级到20250807
16.幻化装备提示(CaerdonWardrobe)升级到4.0.2
17.站位提醒(GTFO)升级到5.18.1
18.便捷小工具插件(Plumber)升级到1.7.2-b
19.角色进度查询(SavedInstances)升级到11.2.0
20.WA(WeakAuras)升级到5.20.1
21.游戏界面移动(BlizzMove)升级到3.7.3
22.团队框架(Cell)升级到259
23.地图标记(HandyNotes)各模块升级到121
24.大米战利品查询(KeystoneLoot)升级到1.10.4
25.队友技能监控(omnicd)升级到2.8.22
26.距离提示(RangeDisplay)升级到6.2.0
27.技能CD就绪(CooldownDone)升级到1.5.2
28.邮箱增强(Postal)升级到4.3.0
29.地图全笔记(HandyNotes_MapNotes)升级到3.0.3
30.装备升級提示(ItemUpgradeTip)升级到4.0.2
31.源生血条增强(PlateColor)升级到20250806
32.传送菜单(TeleportMenu)升级到11.0-5
33.聊天过滤器(WindChatFilter)升级到1.6.2
34.世界任务增强(WorldQuestTracker)升级到11.2.0.534
35.伤害统计(Details)升级到20250806.13650.165
36.属性溢出提示(TrueStatValues)升级到1.4.6
37.装备装等观察(ItemInfoOverlay)升级到2.3.20
38.稀有精英探测(RareScanner)升级到11.2.0.1
39.Hekili输出助手(Hekili)升级到11.2.0-1.0.0e
40.AFK屏保(AFKS)升级到1.10.2
41.多米诺动作条(Dominos)升级到11.1.8
42.头像血条颜色(HealthBarColor)升级到3.5.8
43.技能冷却计时(OmniCC)升级到11.2.5
44.技能超距提示(tullaRange)升级到11.1.2
45.PVP战场框体(BattleGroundEnemies)临时下架
|cffFF1A1A（Interface\AddOns文件夹下，请删除BattleGroundEnemies文件夹）|r
46.修复已知Bug（感谢 KeiraMetz @ NGA）

|cff19CCF9[2025年8月2日更新内容][346版]：|r
1.幻化装备提示(CanIMogIt)下架，使用CaerdonWardrobe
|cffFF1A1A（Interface\AddOns文件夹下，请删除CanIMogIt文件夹）|r
2.背包增强插件(Baganator)升级到715
3.坐骑收藏增强(MountJournalEnhanced)升级到2.50.0
4.装备装等观察(ItemInfoOverlay)自行添加神话、英雄等文字显示
5.地图全笔记(HandyNotes_MapNotes)升级到3.0.2

|cff19CCF9[2025年8月1日更新内容][345版]：|r
1.任务指示线(WaypointUI)升级到0.0.2
2.队友技能监控(omnicd)升级到2.8.20
3.地图全笔记(HandyNotes_MapNotes)升级到3.0.1
4.站位提醒(GTFO)升级到5.18
5.DBM五人副本模块(DBM-Dungeons)升级到204
6.背包增强插件(Baganator)升级到714
7.拍卖小助手(Auctionator)升级到286
8.背包物品同步(Syndicator)升级到222
9.直观客人订单列表(PatronOffers)升级到1.2d
10.收集者悬赏助手(BountyHelper)下架
|cffFF1A1A（Interface\AddOns文件夹下，请删除BountyHelper文件夹）|r

|cff19CCF9[2025年7月30日更新内容][344版]：|r
|cffAAD3721.AbyTeamStats(团员信息统计)：新增“坚韧钥匙”界面，
修复“广播信息”通报功能、优化“千钧一发”等界面显示，
预加S3赛季（感谢 电视卫视 ）|r
2.任务指示线(WaypointUI)升级到0.0.1
3.直观客人订单列表(PatronOffers)升级到1.2c
4.大米计时增强(AngryKeystones)升级到0.32.9
5.装备装等观察(ItemInfoOverlay)升级到2.3.19
6.老农小功能集(LNui)：预加S3赛季数据
7.地图全笔记(HandyNotes_MapNotes)升级到3.0.0
8.伤害统计(Details)升级到20250727.13642.165
9.缓解卡动作条(TalentTreeTweaks)升级到1.12.48
10.背包物品同步(Syndicator)升级到220
11.稀有精英探测(RareScanner)升级到11.1.7.8
12.背包增强插件(Baganator)升级到709
13.拍卖小助手(Auctionator)升级到285
14.团长工具(MRT)升级到5195

|cff19CCF9[2025年7月24日更新内容][343版]：|r
1.背包增强插件(Baganator)升级到707
2.DBM五人副本模块(DBM-Dungeons)升级到203
3.团队报警(DBM-Core)升级到11.2.4
4.一键驱散(Decursive)升级到2.7.29
5.伤害统计(Details)升级到20250722.13628.165
6.地图标记(HandyNotes)各模块升级到120
7.技能栏保存(Myslot)升级到5.23.2
8.便捷小工具插件(Plumber)升级到1.7.2
9.缓解卡动作条(TalentTreeTweaks)升级到1.12.45
10.传送菜单(TeleportMenu)升级到11.0
11.WA(WeakAuras)升级到5.20.0

|cff19CCF9[2025年7月20日更新内容][342版]：|r
1.任务指示线(WaypointUI)升级到0.0.1 (RC 2.5)
2.SUF头像增强(ShadowedUnitFrames)升级到3.5.7
3.便捷小工具插件(Plumber)升级到1.7.1-h
4.地图全笔记(HandyNotes_MapNotes)升级到2.9.7
5.收集者悬赏助手(BountyHelper)升级到1.12
6.DBM五人副本模块(DBM-Dungeons)升级到202
7.团队报警(DBM-Core)升级到11.2.3
8.背包增强插件(Baganator)升级到706
9.拍卖小助手(Auctionator)升级到284
10.背包物品同步(Syndicator)升级到219
11.队友技能监控(omnicd)升级到2.8.19
12.稀有精英探测(RareScanner)升级到11.1.7.7
13.其他优化调整

|cff19CCF9[2025年7月17日更新内容][341版]：|r
1.任务指示线(WaypointUI)升级到0.0.1 (RC 1)
2.背包物品同步(Syndicator)升级到218
3.便捷小工具插件(Plumber)升级到1.7.1-f
4.传送菜单(TeleportMenu)升级到10.7
5.鼠标提示增强(TipTac)升级到25.07.15

|cff19CCF9[2025年7月13日更新内容][340版]：|r
1.背包物品同步(Syndicator)升级到217
2.头像血条颜色(HealthBarColor)升级到3.5.7
3.团队框架(Cell)升级到258
4.收集者悬赏助手(BountyHelper)升级到1.10
5.鼠标提示增强(TipTac)升级到25.07.12
6.稀有精英探测(RareScanner)升级到11.1.7.6
7.背包增强插件(Baganator)升级到705
8.便捷小工具插件(Plumber)升级到1.7.1-e

|cff19CCF9[2025年7月10日更新内容][339版]：|r
1.任务指示线(WaypointUI)升级到0.0.1 (Beta 9)
2.鼠标提示增强(TipTac)升级到25.07.07
3.便捷小工具插件(Plumber)升级到1.7.1-c
4.地图全笔记(HandyNotes_MapNotes)升级到2.9.6
5.站位提醒(GTFO)升级到5.17.4
6.团队报警(DBM-Core)升级到11.2.2
7.团队框架(Cell)升级到256
8.收集者悬赏助手(BountyHelper)升级到1.07c
9.背包增强插件(Baganator)升级到704
10.背包物品同步(Syndicator)升级到212

|cff19CCF9[2025年7月7日更新内容][338版]：|r
1.收集者悬赏助手(BountyHelper)升级到1.06
2.便捷小工具插件(Plumber)升级到1.7.1-b
3.坐骑收藏增强(MountJournalEnhanced)升级到2.49.1
4.商人界面扩展(Krowi_ExtendedVendorUI)升级到14.2
5.游戏界面移动(BlizzMove)升级到3.7.0
6.邮箱增强(Postal)升级到4.2.9

|cff19CCF9[2025年7月5日更新内容][337版]：|r
1.坐骑收集日志(MCL)下架，使用收集者悬赏助手(BountyHelper)升级到1.04
（BountyHelper：ESC键——点击“蓝底箭头图标”，进入插件界面）
|cffFF1A1A（MCL：Interface\AddOns文件夹下，请删除MCL文件夹）|r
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
|cffFF1A1A（Interface\AddOns文件夹下，请删除HandyNotes_MidsummerFireFestival文件夹）|r
14.伤害统计(Details)升级到20250704.13626.165
15.任务指示线(WaypointUI)升级到0.0.1 (Beta 8)

|cffFF1A1A----------------没有更多内容了----------------|r
]])
