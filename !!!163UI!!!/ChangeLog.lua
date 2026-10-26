U1ChangeLogFrame.TitleText:SetText("|cff19CCF9老|cffffb300农|cffD56AFF整|cffFF2AA5合|cff3cff00包|r |CFFFFFFFF-|r |cffFFD100更新记录|r");
-- 新增图片代码 --
-- local logo = U1ChangeLogFrame:CreateTexture(nil, "ARTWORK")
-- logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\aitocar.blp")
-- logo:SetSize(220, 220)
-- logo:SetPoint("LEFT", U1ChangeLogFrame.TitleText, "RIGHT", 50, -125)

-- ▼▼▼ 窗口拖动 + 鼠标穿透 ▼▼▼
if not U1ChangeLogFrame._lnuiFixed then
    U1ChangeLogFrame._lnuiFixed = true

    -- 拦截鼠标事件，防止穿透到背后的插件控制台（解决tooltip乱飘和误点关闭）
    U1ChangeLogFrame:EnableMouse(true)

    -- 按住标题栏拖动窗口
    U1ChangeLogFrame:SetMovable(true)
    U1ChangeLogFrame:RegisterForDrag("LeftButton")
    U1ChangeLogFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    U1ChangeLogFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)
end
-- ▲▲▲ 修复结束 ▲▲▲

-- 获取滚动内容容器（由 163UIUI.lua 创建）
local display = U1ChangeLogFrameDisplay

if display then
    -- 在滚动目标内部创建居中的 HeaderText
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

-- 将 ContentText 移到 HeaderText 下方，保持左对齐
if display and display.HeaderText then
    U1ChangeLogFrame.ContentText:ClearAllPoints()
    U1ChangeLogFrame.ContentText:SetPoint("TOPLEFT", display.HeaderText, "BOTTOMLEFT", 0, -8)
    U1ChangeLogFrame.ContentText:SetPoint("TOPRIGHT", display.HeaderText, "BOTTOMRIGHT", 0, -8)
    U1ChangeLogFrame.ContentText:SetJustifyH("LEFT")

    -- 重写 SetText，确保滚动目标高度 = HeaderText 高度 + 间距 + ContentText 高度
    local ContentText = U1ChangeLogFrame.ContentText
    local _OriginalSetText = ContentText.SetText
    function ContentText:SetText(text)
        _OriginalSetText(ContentText, text)
        local headerH = display.HeaderText:GetHeight()
        local contentH = ContentText:GetHeight()
        display:SetHeight(headerH + 8 + contentH)
    end
end

U1ChangeLogFrame.ContentText:SetText([[|cff19CCF9[2026年10月26日更新内容][601版]：|r
1.冷却管理器(Coolinator)升级到165
2.魔兽集合石(GroupFinder)升级到3.1.1
3.大米路线规划(MythicDungeonTools)升级到6.3.22
4.按钮美化(Masque)升级到12.1.5
5.Cell团队框架(Cell)升级到313_MiliUI
6.老农工具箱(LNui)修复
7.姓名板助手(Platynator)升级到521
8.地图标记(HandyNotes)各模块升级到167
9.全职业天赋汇总(MurlokExport) 升级到20261025.030620
10.SUF头像增强(ShadowedUnitFrames)升级到4.6.14
11.装备装等观察(ItemInfoOverlay)装备列表新增“晋升毒液锻造”图标
12.右键菜单增强(EnhancedMenu)能在副本中使用了
13.家宅装饰清单(HomeBound)升级到1.61_CN

|cff19CCF9[2026年10月23日更新内容][600版]：|r
1.客人订单助手(DFCN_PatronOffers)升级到1.94
2.库文件(!!!Libs)升级到20261022
3.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.5.2
4.魔兽集合石(GroupFinder)升级到3.0.13
5.商人界面扩展(Krowi_ExtendedVendorUI)升级到24.0
6.按钮美化(Masque)升级到12.1.5-Beta
7.全职业天赋汇总(MurlokExport) 升级到20261022.031142
8.大米路线规划(MythicDungeonTools)升级到6.3.16
9.装备比较评分(Pawn)升级到2.14.0
10.老农工具箱(LNui)升级到20261022
11.坐骑收集日志(MCL)升级到3.13.10
12.CD就绪(CooldownDone)升级到2.1.0
13.传送门通报(TeleportAnnouncer)升级到1.9.0
14.世界任务增强(WorldQuestTab)尝试解决任务列表卡进度的污染问题
|cff959697  -- 任务列表卡进度的根源在暴雪（ShouldShowMawBuffs`无保护读取光环），任何插件污染到任务列表更新链都会触发。本次修复确保(WorldQuestTab)不再成为污染源；若任务列表仍偶发卡住，那是其他插件或宏触发的暴雪bug，/RL重载界面即可恢复|r

|cff19CCF9[2026年10月22日更新内容][596-599版]：|r
1.客人订单助手(DFCN_PatronOffers)升级到1.93
2.冷却管理器(Coolinator)升级到163
3.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.9
4.魔兽集合石(GroupFinder)升级到3.0.12
5.全职业天赋汇总(MurlokExport) 升级到20261021.031319
6.姓名板助手(Platynator)升级到514
7.任务导航线(WaypointUI)升级到1.7.4
8.传送菜单(TeleportMenu)自行优化内存占用过高的的问题
9.原生头像3D显示效果优化
10.地图标记(HandyNotes)各模块升级到166
11.大米路线规划(MythicDungeonTools)升级到6.3.10
12.宠物战队(Rematch) 升级到6.0.0
13.Cell团队框架(Cell)升级到312_MiliUI

|cff19CCF9[2026年10月20日更新内容][595版]：|r
1.老农工具箱(LNui)升级到20261018
|cff959697  -- 原生头像增强 设置，新增：3D头像显示，默认关闭
  -- 史诗钥石界面增强 设置，新增：本周大秘境面板显示，默认开启|r
2.属性溢出提示(StatDiminishing)升级到1.7
3.Cell团队框架(Cell)升级到310_MiliUI
4.技能冷却计时(MinimalistCooldownEdge)升级到4.7.0
5.背包增强插件(Baganator)升级到838
6.冷却管理器(Coolinator)升级到161
7.地图标记(HandyNotes)各模块升级到165
8.装备装等观察(ItemInfoOverlay)升级到2.4.23-2
9.大米战利品查询(KeystoneLoot)升级到2.19.0
10.全职业天赋汇总(MurlokExport) 升级到20261019.030942
11.姓名板助手(Platynator)升级到513
12.稀有精英探测(RareScanner)升级到12.1.5.3
13.老农插件中心(!!!163UI!!!)升级到20261019
14.修复一些已知的问题

|cff19CCF9[2026年10月18日更新内容][594版]：|r
1.大米路线规划(MythicDungeonTools)升级到6.3.9
2.AFK屏保(AFKS)升级到1.11.5
3.自动交接任务(AutoTurnIn)升级到12.0.5
4.Cell团队框架(Cell)升级到309_MiliUI
5.冷却管理器(Coolinator)升级到160
6.全职业天赋汇总(MurlokExport) 升级到20261017.025446
7.传送菜单(TeleportMenu)升级到13.1-3
8.家宅装饰清单(HomeBound)升级到1.60_CN
9.地图标记(HandyNotes)各模块升级到163
10.商人界面扩展(Krowi_ExtendedVendorUI)各模块升级到22.2
11.坐骑收集日志(MCL)升级到3.13.9
12.姓名板助手(Platynator)升级到512
13.便捷小工具插件(Plumber)升级到1.9.6-d
14.稀有精英探测(RareScanner)升级到12.1.5.2
15.世界任务增强(WorldQuestTab)新增“任务数字编号”显示
16.老农工具箱(LNui)升级到20261018
17.客人订单助手(DFCN_PatronOffers)升级到1.93
18.批量购买(BuyEmAll)升级到20261017
19.库文件(!!!Libs)升级到20261017
20.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.7

|cff19CCF9[2026年10月16日更新内容][591-593版]：|r
1.全职业天赋汇总(MurlokExport) 替换 毕业装备查询(GearInsight功能愈发杂乱，哎) 
|cff959697  -- Interface\AddOns 里，如有 GearInsight相关文件夹，请删除|r
2.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.6
3.交易记录助手(MailLogger)升级到2.1.5
4.大米路线规划(MythicDungeonTools)升级到6.3.6
5.姓名板助手(Platynator)升级到507
6.便捷小工具插件(Plumber)升级到1.9.6-c
7.法术警报上计时(SpellAlertTimer)升级到20261015
8.老农工具箱(LNui)升级到20261015
9.客人订单助手(DFCN_PatronOffers)升级到1.92
10.拍卖小助手(Auctionator)升级到341
11.背包增强插件(Baganator)升级到837
12.游戏界面移动(BlizzMove)升级到3.8.5
13.任务指南(BtWQuests)升级到2.65.0
14.冷却管理器(Coolinator)升级到157
15.魔兽集合石(GroupFinder)升级到3.0.10
16.大米战利品查询(KeystoneLoot)升级到2.18.4
17.坐骑收集日志(MCL)升级到3.13.8
18.团长工具(MRT)升级到5335
19.技能栏保存(Myslot)升级到6.2.1
20.装备比较评分(Pawn)升级到2.13.17
21.求装备助手(PersonalLootHelper)升级到2.48
22.稀有精英探测(RareScanner)升级到12.1.5
23.背包物品同步(Syndicator)升级到287
24.全地图NPC标记(RoyMapGuide)升级到1.7.2
25.装备绿字百分比(MidnightRatings)升级到1.7.17
26.世界任务增强(WorldQuestTab)升级到12.1.05
27.Cell团队框架(Cell)升级到308_MiliUI
28.地图标记(HandyNotes)各模块升级到158
29.装备装等观察(ItemInfoOverlay)升级到2.4.23-1
30.老农聊天条(LNuiChat)升级到20261016
31.装备升級提示(ItemUpgradeTip)升级到4.3.2
32.进一步优化和修复一些已知的Bug

|cff19CCF9[2026年10月11日更新内容][589、590版]：|r
1.老农插件中心(!!!163UI!!!)升级到20261011
|cff959697  -- 新增插件说明图片展示功能|r
2.背包增强插件(Baganator)升级到836
3.毕业装备查询(GearInsight)升级到0.96.4
4.大米路线规划(MythicDungeonTools)升级到6.3.5
5.姓名板助手(Platynator)升级到500
6.背包物品同步(Syndicator)升级到286
7.传送菜单(TeleportMenu)升级到13.1-2
8.魔兽集合石(GroupFinder)升级到3.0.9
9.老农工具箱(LNui)升级到20261011
10.库文件(!!!Libs)升级到20261011
11.自动交接任务(AutoTurnIn)升级到12.0.2-1

|cff19CCF9[2026年10月7日更新内容][588版]：|r
1.SUF头像增强(ShadowedUnitFrames)升级到4.6.13
2.技能超距提示(tullaRange)升级到12.2.1
3.邮件增强(Postal)升级到4.3.5
4.毕业装备查询(GearInsight)升级到0.95.11
5.多米诺动作条(Dominos)升级到11.4.5
6.距离提示(RangeDisplay)升级到6.3.7
7.老农工具箱(LNui)升级到20261005
8.批量购买(BuyEmAll)升级到4.1.4
9.自动修理贩卖(MerchantEx)升级到2.1
10.冷却管理器(Coolinator)升级到156
11.姓名板助手(Platynator)升级到497
12.背包增强插件(Baganator)升级到834
13.一键驱散(Decursive)升级到2.9.0-RC3
14.多米诺动作条(Dominos)升级到11.4.4
15.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.0.5
16.客人订单助手(DFCN_PatronOffers)升级到1.91
17.老农聊天条(LNuiChat)升级到20261005
|cff959697  -- 修复：新建窗口后，输入框未吸附到聊天条的问题；
  -- 修复：角色密语后，输入框频道颜色偶尔未匹配当前频道的问题；
  -- 优化：插件加载速度与内存占用。|r
18.家宅装饰清单(HomeBound)升级到1.58_CN
19.魔兽集合石(GroupFinder)升级到3.0.8
20.大米路线规划(MythicDungeonTools)升级到6.2.21
21.坐骑收集增强(MountJournalEnhanced)升级到2.56.1
22.稀有精英探测(RareScanner)升级到12.1.0.14
23.背包物品同步(Syndicator)升级到285
24.老农插件中心(!!!163UI!!!)升级到20261007
25.进一步优化和修复一些已知的Bug

|cff19CCF9[2026年10月2日更新内容][585-587版]：|r
1.SUF头像增强(ShadowedUnitFrames)升级到4.6.12
2.姓名板助手(Platynator)升级到493
3.装备装等观察(ItemInfoOverlay)升级到2.4.21
4.魔兽集合石(GroupFinder)升级到3.0.5
5.毕业装备查询(GearInsight)升级到0.94.19
6.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.3
7.背包增强插件(Baganator)升级到833
8.老农插件中心(!!!163UI!!!)升级到20261002
9.库文件(!!!Libs)升级到20261002

|cff19CCF9[2026年9月30日更新内容][584版]：|r
1.冷却管理器(Coolinator)升级到153
2.毕业装备查询(GearInsight)升级到0.94.18
3.技能栏保存(Myslot)升级到6.2.0
4.稀有精英探测(RareScanner)升级到12.1.0.12
5.大米计时增强(AngryKeystones)升级到0.33.1
6.背包增强插件(Baganator)升级到832
7.Cell团队框架(Cell)升级到305_MiliUI
8.魔兽集合石(GroupFinder)升级到3.0.4
9.SUF头像增强(ShadowedUnitFrames)升级到4.6.10

|cff19CCF9[2026年9月28日更新内容][583版]：|r
1.背包增强插件(Baganator)升级到831
2.游戏界面移动(BlizzMove)升级到3.8.4
3.多米诺动作条(Dominos)升级到11.4.0
4.毕业装备查询(GearInsight)升级到0.94.15
5.技能栏保存(Myslot)升级到6.1.1
6.姓名板助手(Platynator)升级到492
7.背包物品同步(Syndicator)升级到284
8.SUF头像增强(ShadowedUnitFrames)升级到4.6.9
9.家宅装饰清单(HomeBound)升级到1.57_CN
10.坐骑收集日志(MCL)升级到3.13.5
11.冷却管理器(Coolinator)升级到151
12.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.2
13.魔兽集合石(GroupFinder)升级到3.0.3
14.大米战利品查询(KeystoneLoot)升级到2.18.2
15.便捷小工具插件(Plumber)升级到1.9.6-b
16.老农工具箱(LNui)升级到20260927
|cff959697  -- 伤害统计窗口支持拖动标题栏调整位置，并可通过右下角标志缩放|r

|cff19CCF9[2026年9月27日更新内容][582版]：|r
1.Cell团队框架(Cell)升级到304_MiliUI
2.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到2.0.0
3.毕业装备查询(GearInsight)升级到0.94.4
4.魔兽集合石(GroupFinder)升级到3.0.2
5.任务导航线(WaypointUI)升级到1.7.3
6.老农工具箱(LNui)升级到20260925
7.背包增强插件(Baganator)升级到829
8.大米战利品查询(KeystoneLoot)升级到2.18.1
9.大米路线规划(MythicDungeonTools)升级到6.2.20
10.距离提示(RangeDisplay)升级到6.3.6
11.便捷小工具插件(Plumber)升级到1.9.6
12.姓名板助手(Platynator)升级到489
13.冷却管理器(Coolinator)升级到150
14.SUF头像增强(ShadowedUnitFrames)升级到4.6.8
15.全局结构性优化

|cff19CCF9[2026年9月23日更新内容][579-581版]：|r
1.集合石，GroupFinder替换MeetingStone
|cff959697  -- MeetingStone内存占用过大，又无功能上的升级，已不适配当前需求，故下架。
  -- Interface\AddOns里，如有 MeetingStone和MeetingStoneEX 文件夹，请删除。|r
2.老农聊天条(LNuiChat)升级到20260922
  |cff959697-- 新增 金色边框提示 开/关设置选项；
  -- 新增 自动切换频道 开/关设置选项；
  -- 新增 点击如：[5.世界] 等前缀，也能自动切换对应频道金色边框提示。
  -- 新增 输入如：/y、/g 等命令，也能自动切换对应频道金色边框提示。|r
3.智能快捷按钮(LiteBuff)升级到20260920
4.拍卖小助手(Auctionator)升级到339
5.背包增强插件(Baganator)升级到828
6.毕业装备查询(GearInsight)升级到0.92.18
7.大米战利品查询(KeystoneLoot)升级到2.18.0
8.背包物品同步(Syndicator)升级到282
9.任务导航线(WaypointUI)升级到1.7.2
10.老农工具箱(LNui)升级到20260920
11.战斗计时(163UI_CombatTimer)升级到20260920
12.Cell团队框架(Cell)升级到303_MiliUI
13.游戏界面移动(BlizzMove)升级到3.8.2
14.大米路线规划(MythicDungeonTools)升级到6.2.18
15.冷却管理器(Coolinator)升级到149
16.坐骑收集增强(MountJournalEnhanced)升级到2.56.0
17.稀有精英探测(RareScanner)升级到12.1.0.11
18.幻化装备提示(CanIMogIt)升级到12.1.0v2.8.13
19.一键换装(GearManagerEx)升级到202600922

|cff19CCF9[2026年9月20日更新内容][577、578版]：|r
1.老农聊天条(LNuiChat)升级到20260918
  |cff959697-- 新增当前频道金色边框提示：当处于某个聊天频道时，该频道显示金色边框，用于标识当前所在频道；
  -- 自动切换频道：当处于“说”“喊”等普通频道时，进入队伍或团队后，自动切换到对应的队伍或团队频道；当处于队伍或团队频道时，离开队伍或团队后，自动切换回“说”“喊”等普通频道；
  -- 当处于大脚世界频道、公会频道、综合频道等频道时，进入或离开队伍/团队，均不更改当前频道；
  -- Tab键切换频道去除密语频道。|r
2.毕业装备查询(GearInsight)升级到0.92.0
3.世界任务增强，WorldQuestTab替换WorldQuestTracker
  |cff959697-- WorldQuestTracker会引起任务追踪进度条不更新问题，所以下架；
  -- 世界任务列表，点击大地图界面外最下面的图标；
  -- Interface\AddOns里，如有 WorldQuestTracker 文件夹，请删除。|r
4.库文件(!!!Libs)升级到20260918
5.拍卖小助手(Auctionator)升级到337
6.背包增强插件(Baganator)升级到826
7.冷却管理器(Coolinator)升级到147
8.装备装等观察(ItemInfoOverlay)升级到2.4.20
9.姓名板助手(Platynator)升级到488
10.属性递减提示(StatDiminishing)升级到1.6
11.背包物品同步(Syndicator)升级到281
12.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.8

|cff19CCF9[2026年9月17日更新内容][575、576版]：|r
1.毕业装备查询(GearInsight)升级到0.90.4
2.Cell团队框架(Cell)升级到302_MiliUI
3.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.7
4.地图标记(HandyNotes)各模块升级到156
5.坐骑收集日志(MCL)升级到3.13.4
6.稀有精英探测(RareScanner)升级到12.1.0.10
7.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.0.4
8.冷却管理器(Coolinator)升级到143
9.大米战利品查询(KeystoneLoot)升级到2.17.0
10.集合石(MeetingStone)升级到20260916
11.背包增强插件(Baganator)升级到824

|cff19CCF9[2026年9月15日更新内容][574版]：|r
1.毕业装备查询(GearInsight)升级到0.90.1
2.属性递减提示，StatDiminishing替换TrueStatValues（感谢 黑龙呀 @ QQ群）
  |cff959697-- Interface\AddOns 里，如有 TrueStatValues 文件夹，请删除。|r
3.拍卖小助手(Auctionator)升级到336
4.Cell团队框架(Cell)升级到299_MiliUI
5.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.6
6.装备装等观察(ItemInfoOverlay)升级到2.4.19
7.姓名板助手(Platynator)升级到485
8.智能快捷按钮(LiteBuff)升级到20260914

|cff19CCF9[2026年9月14日更新内容][573版]：|r
1.Cell团队框架(Cell)“隐藏暴雪小队”，也能隐藏SUF头像增强的小队了
2.毕业装备查询(GearInsight)升级到0.81.4
3.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.5
4.客人订单助手(DFCN_PatronOffers)升级到1.90
5.自动交接任务(AutoTurnIn)升级到20260913
6.集合石(MeetingStone)尝试减少内存占用
7.背包物品同步(Syndicator)升级到279
8.装备比较评分(Pawn)升级到2.13.16
9.老农工具箱(LNui)升级到20260913
10.老农插件中心(!!!163UI!!!)升级到20260913
11.智能快捷按钮(LiteBuff)升级到20260913
12.库文件(!!!Libs)升级到20260913
13.任务导航线(WaypointUI)升级到1.7.1
14.目标姓名板标记(TargetNameplateIndicator)升级到1.67

|cff19CCF9[2026年9月12日更新内容][571、572版]：|r
1.老农聊天条(LNuiChat)升级到20260912
  |cff959697-- 新增“Ctrl + 鼠标右键” 按住拖动，可改变按钮顺序
  -- “重置聊天条位置”升级为“初始化聊天条”|r
2.背包增强插件(Baganator)升级到823
3.毕业装备查询(GearInsight)升级到0.80.10
4.大米战利品查询(KeystoneLoot)升级到2.16.1
5.智能快捷按钮(LiteBuff)升级到20260912
6.坐骑收集日志(MCL)升级到3.13.3
7.背包物品同步(Syndicator)升级到278
8.集合石(MeetingStone)升级到20260912

|cff19CCF9[2026年9月11日更新内容][570版]：|r
1.老农聊天条(LNuiChat)升级到20260911
  |cff959697-- 修复Tab键切换频道卡住问题
  -- 修复Tab键识别战网密语或角色密语频道问题|r
2.毕业装备查询(GearInsight)升级到0.80.2
3.装备装等观察(ItemInfoOverlay)升级到2.4.18
4.团长工具(MRT)升级到5330
5.修复一些已知的Bug

|cff19CCF9[2026年9月10日更新内容][569版]：|r
1.老农聊天条(LNuiChat)升级到20260908
2.世界飞行地图(WorldFlightMap)升级到20260910
3.毕业装备查询(GearInsight)升级到0.78.1
4.大米战利品查询(KeystoneLoot)升级到2.16.0
5.稀有精英探测(RareScanner)升级到12.1.0.9
6.冷却管理器(Coolinator)升级到142
7.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.3
8.大米路线规划(MythicDungeonTools)升级到6.2.16
9.便捷小工具插件(Plumber)升级到1.9.5-b
10.幻化装备提示(CanIMogIt)升级到12.1.0v2.8.13-alpha1
11.任务导航线(WaypointUI)升级到1.7.0
12.智能快捷按钮(LiteBuff)升级到20260909
13.Cell团队框架(Cell)升级到298_MiliUI

|cff19CCF9[2026年9月7日更新内容][568版]：|r
1.团员信息统计(AbyTeamStats)升级到20260907
2.智能快捷按钮(LiteBuff)升级到20260907
3.集合石(MeetingStone)升级到20260906
  |cff959697-- 上述更新维护，感谢 黑龙呀 @ QQ群|r
4.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.9.2
5.自动交接任务(AutoTurnIn)升级到12.0.3
6.大米战利品查询(KeystoneLoot)升级到2.15.1
7.大米路线规划(MythicDungeonTools)升级到6.2.15
8.求装备助手(PersonalLootHelper)升级到2.47
9.姓名板助手(Platynator)升级到484
10.错误提示增强(!BaudErrorFrame)升级到20260906
11.根据票选结果：毕业装备查询(GearInsight，0.76.8版) 替换 全职业天赋汇总(MurlokExport)
  |cff959697-- Interface\AddOns 里，如有 MurlokExport 文件夹，请删除。|r
12.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.0.3
13.地图标记(HandyNotes)各模块升级到155
14.一键驱散(Decursive)回归
15.冷却管理器(Coolinator)升级到141
16.库文件(!!!Libs)升级到20260907
17.家宅装饰清单(HomeBound)升级到1.56_CN

|cff19CCF9[2026年9月5日更新内容][567版]：|r
|cFFFFFF00为确保“老农整合包”的正常使用，请不要采用以下人员的配置分享：小趴菜买买、小鱼人买买、引子猪、战神黑旋风、唷哈哈吧、丰富之人、搞毛、花生没仁、yoyozmy、Even、木木、夏目玲子、小法哥哥、阿白。同时，敬告上述人员停止继续传播基于老农整合包的配置修改内容。感谢您的理解与支持。|r

1.鼠标提示增强(TipTac)升级到26.09.03
2.库文件(!!!Libs)升级到20260904
3.冷却管理器(Coolinator)升级到140
4.全职业天赋汇总(MurlokExport)升级到20260905.025119
5.便捷小工具插件(Plumber)升级到1.9.5
6.稀有精英探测(RareScanner)升级到12.1.0.8
7.角色进度查询(SavedInstances)升级到12.1.0
8.大米路线规划(MythicDungeonTools)升级到6.2.13
9.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.8.9
10.姓名板助手(Platynator)升级到482
11.装备装等观察(ItemInfoOverlay)升级到2.4.17-1
12.宠物战队(Rematch) （感谢 yongjiao888 @ NGA）
13.坐骑收集增强(MountJournalEnhanced)回归
  |cff959697-- MountsJournal已下架。请手动前往 Interface\AddOns 目录，删除 MountsJournal和MountsJournalUI 文件夹，以避免插件冲突。|r

|cff19CCF9[2026年9月4日更新内容][565、566版]：|r
1.法术警报上计时(SpellAlertTimer)升级到20260901
2.姓名板助手(Platynator)升级到481
3.大米路线规划(MythicDungeonTools)升级到6.2.12
4.技能冷却计时(MinimalistCooldownEdge)升级到4.6.4
5.坐骑收集日志(MCL)升级到3.13.2
6.装备装等观察(ItemInfoOverlay)升级到2.4.16-6
7.宠物战队(Rematch)升级到20260902
8.客人订单助手(DFCN_PatronOffers)升级到1.89
9.冷却管理器(Coolinator)升级到138
10.大米战利品查询(KeystoneLoot)升级到2.15.0
11.坐骑界面增强(MountsJournal)升级到12.1.6
12.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.8.7
13.库文件(!!!Libs)升级到20260903
14.全职业天赋汇总(MurlokExport)升级到20260903.025036
15.属性溢出提示(TrueStatValues)升级到1.5.7

|cff19CCF9[2026年9月1日更新内容][563、564版]：|r
1.姓名板助手(Platynator)升级到479
2.鼠标提示增强(TipTac)升级到26.08.29
3.老农工具箱(LNui)升级到20260829
4.智能快捷按钮(LiteBuff)升级到20260829
5.自动交接任务(AutoTurnIn)升级到12.0.0
6.大米战利品查询(KeystoneLoot)升级到2.14.0
7.冷却管理器(Coolinator)升级到137
8.错误提示增强(!BaudErrorFrame)升级到20260830
9.Cell团队框架(Cell)升级到297_MiliUI
10.[神秘地瓜]副本语音助手(DiGuaTimelineAudioHelper)升级到1.8.4
11.目标姓名板标记(TargetNameplateIndicator)升级到1.65
12.老农插件中心(!!!163UI!!!)升级到20260830
13.客人订单助手(DFCN_PatronOffers)升级到1.88

|cffFF1A1A----------------没有更多内容了----------------|r
]])