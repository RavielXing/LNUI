U1ChangeLogFrame.TitleText:SetText("|cff19CCF9老|cffffb300农|cffD56AFF整|cffFF2AA5合|cff3cff00包|r |CFFFFFFFF-|r |cffFFD100更新记录|r");

if not U1ChangeLogFrame._lnuiFixed then
    U1ChangeLogFrame._lnuiFixed = true
    U1ChangeLogFrame:EnableMouse(true)
    U1ChangeLogFrame:SetMovable(true)
    U1ChangeLogFrame:RegisterForDrag("LeftButton")
    U1ChangeLogFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    U1ChangeLogFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)
end

local display = U1ChangeLogFrameDisplay

if display then
    if not display.HeaderText then
        display.HeaderText = display:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        display.HeaderText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
        display.HeaderText:SetPoint("TOPLEFT", display, "TOPLEFT", 0, 0)
        display.HeaderText:SetPoint("TOPRIGHT", display, "TOPRIGHT", -30, 0)
        display.HeaderText:SetJustifyH("CENTER")
    end

    display.HeaderText:SetText("|cffFFD100★衷心感谢 KeiraMetz @ NGA 鼎力帮助，修复众多插件问题★|r\n|cff959697--日常交流、建议反馈请加QQ粉丝群：36070228--|r")
end

U1ChangeLogFrame.ContentText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE");

if display and display.HeaderText then
    U1ChangeLogFrame.ContentText:ClearAllPoints()
    U1ChangeLogFrame.ContentText:SetPoint("TOPLEFT", display.HeaderText, "BOTTOMLEFT", 0, -8)
    U1ChangeLogFrame.ContentText:SetPoint("TOPRIGHT", display.HeaderText, "BOTTOMRIGHT", 0, -8)
    U1ChangeLogFrame.ContentText:SetJustifyH("LEFT")
    local ContentText = U1ChangeLogFrame.ContentText
    local _OriginalSetText = ContentText.SetText

    function ContentText:SetText(text)
        _OriginalSetText(ContentText, text)
        local headerH = display.HeaderText:GetHeight()
        local contentH = ContentText:GetHeight()
        display:SetHeight(headerH + 8 + contentH)
    end
end

U1ChangeLogFrame.ContentText:SetText([[|cff19CCF9[2026年12月27日更新内容][642版]：|r
1.新年彩蛋
2.家宅装饰清单(HousingCodex)升级到4.1.1
3.装备装等观察(ItemInfoOverlay)升级到3.0.1-2
4.大米战利品查询(KeystoneLoot)升级到2.19.4
5.技能冷却计时(MinimalistCooldownEdge)升级到4.8.0
6.全职业天赋汇总(MurlokExport) 升级到20261225.043349
7.稀有精英探测(RareScanner)升级到12.1.7.5
8.传送菜单(TeleportMenu)升级到13.1-7
9.老农插件中心(!!!163UI!!!)升级到20261224
10.拍卖小助手(Auctionator)升级到361
11.Cell团队框架(Cell)升级到341_MiliUI
12.客人订单助手(DFCN_PatronOffers)升级到2.02
13.集合石(MeetingStoneFoehn)升级到2.5.0
14.姓名板助手(Platynator)升级到558
15.冷却管理器(Coolinator)升级到202

|cff19CCF9[2026年12月24日更新内容][640、641版]：|r
1.背包增强插件(Baganator)升级到877
2.Cell团队框架(Cell)升级到340_MiliUI
3.冷却管理器(Coolinator)升级到201
4.一键驱散(Decursive)升级到2.9.0-RC6
5.客人订单助手(DFCN_PatronOffers)升级到2.01
6.家宅装饰清单(HousingCodex)升级到4.0.0
7.装备装等观察(ItemInfoOverlay)升级到3.0.0-beta.5
8.团长工具(MRT)升级到5355
9.全职业天赋汇总(MurlokExport) 升级到20261223.044316
10.距离提示(RangeDisplay)升级到6.3.8
11.稀有精英探测(RareScanner)升级到12.1.7.4
12.战斗计时(163UI_CombatTimer)升级到20261222
13.老农工具箱(LNui)升级到20261222

|cff19CCF9[2026年12月20日更新内容][639版]：|r
1.背包增强插件(Baganator)升级到876
2.Cell团队框架(Cell)升级到337_MiliUI
3.家宅装饰清单(HousingCodex)升级到3.9.1
4.技能栏保存(Myslot)升级到6.3.4
5.姓名板助手(Platynator)升级到557
6.背包物品同步(Syndicator)升级到296
7.SUF头像增强(ShadowedUnitFrames)升级到4.6.18
8.全职业天赋汇总(MurlokExport) 升级到20261220.033511
9.智能快捷按钮(LiteBuff)升级到20261220
10.进一步对部分插件进行优化

|cff19CCF9[2026年12月18日更新内容][637、638版]：|r
1.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.7.3
2.Cell团队框架(Cell)升级到335_MiliUI
3.冷却管理器(Coolinator)升级到200
4.全职业天赋汇总(MurlokExport) 升级到20261219.034754
5.大米路线规划(MythicDungeonTools)升级到6.3.38
6.任务导航线(WaypointUI)升级到1.7.7
7.老农工具箱(LNui)升级到20261216
8.库文件(!!!Libs)升级到20261216
9.背包增强插件(Baganator)升级到875
10.家宅装饰清单(HousingCodex)升级到3.9.0

|cff19CCF9[2026年12月13日更新内容][635、636版]：|r
1.老农工具箱(LNui)升级到20261213
|cff959697  -- 新增大秘境赛季统计面板(复刻 Exwind 大米面板)；点击头像切换查看其他角色|r
2.集合石(MeetingStoneFoehn)升级到2.4.0
3.错误提示增强(!BaudErrorFrame)升级到20261212
4.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.7.2
5.幻化装备提示(CanIMogIt)升级到12.1.7-3
6.Cell团队框架(Cell)升级到327_MiliUI
7.冷却管理器(Coolinator)升级到196
8.装备装等观察(ItemInfoOverlay)升级到2.5.2
9.坐骑收集增强(MountJournalEnhanced)升级到2.58.0
10.团长工具(MRT)升级到5350
11.全职业天赋汇总(MurlokExport) 升级到20261212.133643
12.姓名板助手(Platynator)升级到556
13.自动交接任务(AutoTurnIn)修复忽略NPC功能
14.CD就绪(CooldownDone)升级到2.1.2
15.传送门通报(TeleportAnnouncer)升级到1.9.2
16.右键菜单增强(EnhancedMenu)升级到20261212
17.鼠标提示增强(TipTac)升级到26.12.12
18.家宅装饰清单(HousingCodex)升级到3.8.2
19.技能冷却计时(MinimalistCooldownEdge)升级到4.7.9
20.背包增强插件(Baganator)升级到874
21.便捷小工具插件(Plumber)升级到1.9.7-h
22.技能超距提示(tullaRange)升级到12.2.2

|cff19CCF9[2026年12月11日更新内容][633、634版]：|r
1.战斗计时(163UI_CombatTimer)升级到20261210
|cff959697  -- 优化“进出战斗”动画效果，新增“左右划入”选项|r
2.装备装等观察(ItemInfoOverlay)升级到2.5.1
3.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.7.1
4.冷却管理器(Coolinator)升级到194
5.家宅装饰清单(HousingCodex)升级到3.8.1
6.坐骑收集日志(MCL)升级到3.14.8
7.全职业天赋汇总(MurlokExport) 升级到20261210.125314
8.背包物品同步(Syndicator)升级到295
9.世界任务增强(WorldQuestTab)升级到12.1.06
10.库文件(!!!Libs)升级到20261210
11.老农工具箱(LNui)升级到20261210
|cff959697  -- 更新说明窗口倒计时结束，可以用Esc键关闭了|r
12.老农插件中心(!!!163UI!!!)升级到20261210
13.幻化装备提示(CanIMogIt)升级到12.1.7-2
14.修复一些已知问题

|cff19CCF9[2026年12月9日更新内容][630-632版]：|r
1.Cell团队框架(Cell)升级到323_MiliUI
2.冷却管理器(Coolinator)升级到191
3.多米诺动作条(Dominos)升级到12.2.0
4.家宅装饰清单(HousingCodex)升级到3.8.0
5.全职业天赋汇总(MurlokExport) 升级到20261207.060455
6.技能栏保存(Myslot)升级到6.3.3
7.姓名板助手(Platynator)升级到554
8.SUF头像增强(ShadowedUnitFrames)升级到4.6.17
9.拍卖小助手(Auctionator)升级到359
10.背包增强插件(Baganator)升级到872
11.技能冷却计时(MinimalistCooldownEdge)升级到4.7.8
12.战斗计时(163UI_CombatTimer)升级到20261208
13.稀有精英探测(RareScanner)升级到12.1.7.2
14.老农聊天条(LNuiChat)升级到20261208

|cff19CCF9[2026年12月6日更新内容][628、629版]：|r
1.新增新年限定版Logo
2.客人订单助手(DFCN_PatronOffers)升级到1.100
3.库文件(!!!Libs)升级到20261205
4.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.7
5.冷却管理器(Coolinator)升级到185
6.大米战利品查询(KeystoneLoot)升级到2.19.3
7.坐骑收集日志(MCL)升级到3.14.6
8.全职业天赋汇总(MurlokExport) 升级到20261205.055545
9.装备比较评分(Pawn)升级到2.14.12
10.姓名板助手(Platynator)升级到553
11.技能冷却计时(MinimalistCooldownEdge)升级到4.7.7
12.老农工具箱(LNui)升级到20261206
13.家宅装饰清单(HousingCodex)升级到3.6.15
14.集合石(MeetingStoneFoehn)升级到2.3.0

|cff19CCF9[2026年12月3日更新内容][627版]：|r
1.拍卖小助手(Auctionator)升级到358
2.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.10
3.幻化装备提示(CanIMogIt)升级到12.1.5-3
4.Cell团队框架(Cell)升级到321_MiliUI
5.冷却管理器(Coolinator)升级到179
6.多米诺动作条(Dominos)升级到12.1.2
7.坐骑收集增强(MountJournalEnhanced)升级到2.57.0
8.全职业天赋汇总(MurlokExport) 升级到20261202.195908
9.装备比较评分(Pawn)升级到2.14.11
10.姓名板助手(Platynator)升级到552
11.任务导航线(WaypointUI)升级到1.7.6
12.任务指南(BtWQuests)升级到2.71.0
13.地图标记(HandyNotes)各模块升级到177
14.大米战利品查询(KeystoneLoot)升级到2.19.2
15.背包物品同步(Syndicator)升级到294
16.游戏界面移动(BlizzMove)升级到3.8.9
17.集合石(MeetingStoneFoehn)升级到2.2.2
18.稀有精英探测(RareScanner)升级到12.1.7.1
19.属性统计提示(StatDiminishing)升级到1.10
20.家宅装饰清单，HousingCodex替换HomeBound
|cff959697  -- Interface\AddOns里，如有 HomeBound 文件夹，请删除|r

|cff19CCF9[2026年11月29日更新内容][625、626版]：|r
1.下拉菜单增强(!tdDropDown)升级到20261127
|cff959697  -- 新增支持“发布制造订单”界面|r
2.商人界面扩展(Krowi_ExtendedVendorUI)升级到20261127
|cff959697  -- 新增“搜索物品”功能|r
3.老农聊天条(LNuiChat)升级到20261126
4.背包增强插件(Baganator)升级到870
5.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.9
6.Cell团队框架(Cell)升级到319_MiliUI
7.全职业天赋汇总(MurlokExport) 升级到20261128.061129
8.大米路线规划(MythicDungeonTools)升级到6.3.35
9.便捷小工具插件(Plumber)升级到1.9.7-g
10.老农插件中心(!!!163UI!!!)升级到20261128
11.集合石(MeetingStoneFoehn)升级到2.2.0

|cff19CCF9[2026年11月25日更新内容][624版]：|r
1.老农聊天条(LNuiChat)升级到20261125
|cff959697  -- 新增频道绑定快捷键功能|r
2.拍卖小助手(Auctionator)升级到353
3.一键驱散(Decursive)升级到2.9.0-RC5
4.智能快捷按钮(LiteBuff)升级到20261124
5.全职业天赋汇总(MurlokExport) 升级到20261124.081739
6.技能栏保存(Myslot)升级到6.3.2
7.稀有精英探测(RareScanner)升级到12.1.5.8
8.SUF头像增强(ShadowedUnitFrames)升级到4.6.16
9.老农工具箱(LNui)升级到20261125
10.饰品管理，TrinketMenu替换GearBar
|cff959697  -- Interface\AddOns里，如有 GearBar 文件夹，请删除|r

|cff19CCF9[2026年11月23日更新内容][623版]：|r
1.老农聊天条(LNuiChat)升级到20261122
2.拍卖小助手(Auctionator)升级到351
3.背包增强插件(Baganator)升级到868
4.多米诺动作条(Dominos)升级到12.1.0
5.装备比较评分(Pawn)升级到2.14.8
6.姓名板助手(Platynator)升级到550
7.背包物品同步(Syndicator)升级到293
8.交易记录助手(MailLogger)升级到2.1.6
9.全职业天赋汇总(MurlokExport) 升级到20261122.045753
10.智能快捷按钮(LiteBuff)升级到20261122
11.修复一些已知问题

|cff19CCF9[2026年11月22日更新内容][621、622版]：|r
1.老农插件中心(!!!163UI!!!)升级到20261120
|cff959697  -- “额外设置”功能合并到“老农设置”里
  -- Interface\AddOns里，如有 163UI_MoreOptions 文件夹，请删除|r
2.老农工具箱(LNui)升级到20261119
3.地图标记(HandyNotes)各模块升级到173
4.全职业天赋汇总(MurlokExport) 升级到20261121.053214
6.装备比较评分(Pawn)升级到2.14.7
7.拍卖小助手(Auctionator)升级到349
8.便捷小工具插件(Plumber)升级到1.9.7-f
9.战斗计时(163UI_CombatTimer)升级到20261119
10.背包增强插件(Baganator)升级到867
11.老农聊天条(LNuiChat)升级到20261121
12.团员信息统计(AbyTeamStats)升级到20261119
13.智能快捷按钮(LiteBuff)升级到20261120
14.姓名板助手(Platynator)升级到549
15.装备装等观察(ItemInfoOverlay)升级到2.4.24
16.背包物品同步(Syndicator)升级到292
17.库文件(!!!Libs)升级到20261121
18.一键换装(GearManagerEx)升级到20261121
19.饰品管理(GearBar)升级到20261121
20.世界飞行地图(WorldFlightMap)升级到20261121
21.集合石(MeetingStoneFoehn)升级到2.1.1

|cff19CCF9[2026年11月18日更新内容][618-620版]：|r
1.老农插件中心(!!!163UI!!!)升级到20261118
|cff959697  -- 新增“配置分享”功能，通过字符串分享老农整合包配置|r
2.老农工具箱(LNui)升级到20261118
3.AFK屏保(AFKS)升级到1.12.3
4.背包增强插件(Baganator)升级到862
5.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.8
6.多米诺动作条(Dominos)升级到12.0.4
7.地图标记(HandyNotes)各模块升级到172
8.全职业天赋汇总(MurlokExport) 升级到20261117.062559
9.大米路线规划(MythicDungeonTools)升级到6.3.34
10.姓名板助手(Platynator)升级到547
11.背包物品同步(Syndicator)升级到291
12.稀有精英探测(RareScanner)升级到12.1.5.7
13.便捷小工具插件(Plumber)升级到1.9.7-e

|cff19CCF9[2026年11月16日更新内容][617版]：|r
1.老农工具箱(LNui)升级到20261115
2.拍卖小助手(Auctionator)升级到347
3.背包增强插件(Baganator)升级到857
4.技能冷却计时(MinimalistCooldownEdge)升级到4.7.5
5.地图标记(HandyNotes)各模块升级到171
6.全职业天赋汇总(MurlokExport) 升级到20261115.105604
7.装备比较评分(Pawn)升级到2.14.3
8.姓名板助手(Platynator)升级到546
9.属性统计提示(StatDiminishing)升级到1.9
10.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.6
11.技能栏保存(Myslot)升级到6.3.1
12.Cell团队框架(Cell)升级到318_MiliUI
13.多米诺动作条(Dominos)升级到12.0.1
14.集合石(MeetingStoneFoehn)升级到2.1.0
15.进一步优化和修复一些已知问题

|cff19CCF9[2026年11月13日更新内容][616版]：|r
1.自动交接任务(AutoTurnIn)完善解决任务列表卡进度的污染问题
2.鼠标提示增强(TipTac)升级到26.11.11
3.大米计时增强(AngryKeystones)升级到0.33.2
4.背包增强插件(Baganator)升级到847
5.冷却管理器(Coolinator)升级到171
6.客人订单助手(DFCN_PatronOffers)修复制造列别对CanIMogIt不生效问题
7.集合石(MeetingStoneFoehn)升级到2.0.2
|cff959697  -- 新增“老农粉丝队伍”专属流光效果，让互助更有爱|r

|cff19CCF9[2026年11月12日更新内容][615版]：|r
1.属性统计提示(StatDiminishing)升级到1.8
|cff959697  -- 新增在画面中显示角色属性数值功能。|r
2.世界任务增强(WorldQuestTab)完善解决任务列表卡进度的污染问题
3.老农聊天条(LNuiChat)升级到20261111
4.客人订单助手(DFCN_PatronOffers)升级到1.97
5.拍卖小助手(Auctionator)升级到345
6.集合石(MeetingStoneFoehn)升级到2.0.1
7.全职业天赋汇总(MurlokExport) 升级到20261111.043734
8.大米路线规划(MythicDungeonTools)升级到6.3.33
9.姓名板助手(Platynator)升级到544
10.便捷小工具插件(Plumber)升级到1.9.7-d
11.稀有精英探测(RareScanner)升级到12.1.5.6
12.密语管理(WhisperPop)升级到5.5
13.坐骑收集日志(MCL)升级到3.14.2

|cff19CCF9[2026年11月10日更新内容][613、614版]：|r
1.新增：自装插件与老农整合包整合的插件冲突检测功能
2.老农工具箱(LNui)升级到20261108
3.客人订单助手(DFCN_PatronOffers)升级到1.96
4.AFK屏保(AFKS)升级到1.12.1
5.背包增强插件(Baganator)升级到846
6.游戏界面移动(BlizzMove)升级到3.8.8
7.任务指南(BtWQuests)升级到2.68.0
8.全职业天赋汇总(MurlokExport) 升级到20261109.043322
9.姓名板助手(Platynator)升级到542
10.任务导航线(WaypointUI)升级到1.7.5
11.Cell团队框架(Cell)升级到317_MiliUI
12.冷却管理器(Coolinator)升级到170
13.多米诺动作条(Dominos)升级到11.5.3
14.地图标记(HandyNotes)各模块升级到170
15.老农聊天条(LNuiChat)升级到20261109
16.拍卖小助手(Auctionator)升级到343
17.自动交接任务(AutoTurnIn)升级到12.0.6
18.大米路线规划(MythicDungeonTools)升级到6.3.32
19.密语管理(WhisperPop)升级到5.51
20.库文件(!!!Libs)升级到20261108
21.坐骑收集日志(MCL)升级到3.14.1
22.技能栏保存(Myslot)升级到6.3.0
23.背包物品同步(Syndicator)升级到290
24.集合石(MeetingStoneFoehn)升级到2.0.0
|cff959697  -- Interface\AddOns里，如有 MeetingStone 文件夹，请删除。|r

|cff19CCF9[2026年11月5日更新内容][612版]：|r
1.错误提示增强(!BaudErrorFrame)升级到20261105
2.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.3
3.冷却管理器(Coolinator)升级到169
4.全职业天赋汇总(MurlokExport) 升级到20261104.044459
5.姓名板助手(Platynator)升级到538
6.便捷小工具插件(Plumber)升级到1.9.7-c
7.背包物品同步(Syndicator)升级到289
8.老农工具箱(LNui)升级到20261105
9.游戏界面移动(BlizzMove)升级到3.8.6
10.任务指南(BtWQuests)升级到2.67.0
11.一键驱散(Decursive)升级到2.9.0-RC4
12.大米路线规划(MythicDungeonTools)升级到6.3.30
13.SUF头像增强(ShadowedUnitFrames)升级到4.6.15

|cff19CCF9[2026年11月4日更新内容][611版]：|r
1.Cell团队框架(Cell)升级到315_MiliUI
2.地图标记(HandyNotes)升级到1.6.32
3.地图增强(Mapster)升级到1.14.0-1
4.按钮美化(Masque)升级到12.1.8
5.技能冷却计时(MinimalistCooldownEdge)升级到4.7.4
6.全职业天赋汇总(MurlokExport) 升级到20261103.051530
7.装备比较评分(Pawn)升级到2.14.1
8.姓名板助手(Platynator)升级到536
9.饰品管理(GearBar)升级到20261104
10.商人界面扩展(Krowi_ExtendedVendorUI)升级到20261104
11.老农聊天条(LNuiChat)升级到20261104
12.集合石(MeetingStone)升级到1.5.0
13.稀有精英探测(RareScanner)升级到12.1.5.5

|cff19CCF9[2026年11月2日更新内容][610版]：|r
1.团员信息统计(AbyTeamStats)升级到20261102
2.老农聊天条(LNuiChat)升级到20261102
|cff959697  -- 新增已加入“社区频道”的快捷按钮，设置选项可关闭；
  -- 全局优化。|r
3.Cell团队框架(Cell)升级到314_MiliUI
4.大米战利品查询(KeystoneLoot)升级到2.19.1
5.全职业天赋汇总(MurlokExport) 升级到20261101.041526
6.大米路线规划(MythicDungeonTools)升级到6.3.29
7.姓名板助手(Platynator)升级到532
8.商人界面扩展(Krowi_ExtendedVendorUI)升级到20261102
9.智能快捷按钮(LiteBuff)升级到20261031
10.多米诺动作条(Dominos)升级到11.5.1
11.便捷小工具插件(Plumber)升级到1.9.7-b
12.老农插件中心(!!!163UI!!!)升级到20261102
13.老农工具箱(LNui)升级到20261102
14.集合石(MeetingStone)升级到1.4.0
15.新版API全局兼容修复
16.坐骑收集增强(MountJournalEnhanced)升级到2.56.2
17.坐骑收集日志(MCL)升级到3.13.11
18.修复一些已知问题

|cffFF1A1A----------------没有更多内容了----------------|r
]])