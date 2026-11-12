local L = select(2, ...).L

if not L.zhCN then return end

L["TAG_RAID"] = "团队副本"
L["TAG_DESC_RAID"] = "此分类包含与小队及团队副本相关的战斗及辅助插件，包括团队框架、首领报警、团队统计等、副本攻略等功能。"
L["TAG_BIG"] = "大型插件"
L["TAG_DESC_BIG"] = "此分类下是老农整合包中内存占用相对较高、模块数量较多的大型插件，而且关闭后一般不影响正常的游戏习惯，如果希望节省内存可以全部停用。"
L["TAG_TRADING"] = "商业交易"
L["TAG_DESC_TRADING"] = "此分类包含拍卖、交易、邮件、专业技能相关的插件，总之是一切可以赚钱的东东。主要包括邮件增强、交易助手、拍卖助手、自动修理等功能。"
L["TAG_INTERFACE"] = "界面增强"
L["TAG_DESC_INTERFACE"] = "此分类下的插件都是对系统默认界面进行强化，但又不属于战斗类型和商业类型。主要包括暴雪面板移动、鼠标提示增强、头像增强等功能。"
L["TAG_CHAT"] = "聊天交流"
L["TAG_DESC_CHAT"] = "此分类下包含与聊天文字和聊天框体相关的插件，主要包括聊天条、聊天框增强、聊天历史等功能。"
L["TAG_PVP"] = "PVP相关"
L["TAG_DESC_PVP"] = "此分类下是与竞技场或战场相关的PVP类插件，主要包括竞技场头像和PVP技能语音提示。"
L["TAG_COMBATINFO"] = "战斗界面"
L["TAG_DESC_COMBATINFO"] = "此分类下包含与战斗有关的界面增强型插件，例如提供战斗时所需关注的信息，或是直接提供快捷动作按钮等。主要包括技能冷却、特效报警、距离提示等功能。"
L["TAG_MAPQUEST"] = "地图任务"
L["TAG_DESC_MAPQUEST"] = "此分类下包含与任务、地图信息、声望等有关的插件，偏重于和物品无关的任务信息和地图信息，主要包括地图增强、副本掉落、NPC标记等功能。"
L["TAG_GARRISON"] = "要塞管理"
L["TAG_DESC_GARRISON"] = "与要塞有关的插件"
L["TAG_MANAGEMENT"] = "管理工具"
L["TAG_DESC_MANAGEMENT"] = "此分类是用来'管理插件的插件'，主要是一些比较高阶的错误信息及数据统计等，控制台就在此分类中，此外还有错误提示增强、错误消息屏蔽等功能。"
L["TAG_ITEM"] = "物品装备"
L["TAG_DESC_ITEM"] = "此分类与物品和装备相关的插件，装备对于魔兽来说是非常重要的内容，此分类下插件数量也较多，包括整合背包、物品掉落、一键换装、装备属性等功能。"
L["TAG_GOOD"] = "推荐使用"
L["TAG_DESC_GOOD"] = "此分类是用来显示最新最酷的插件，一般是刚增加的新插件，或是有重要新功能的。每隔一段时间会更新其内容，常过来看看吧。"
L["TAG_CLASS"] = "职业专用"
L["TAG_DESC_CLASS"] = "此分类是与各个职业相关的特殊插件，玩家只能看到与本职业相关的插件，防止加载根本无用的内容浪费内存。"
L["TAG_SINGLE"] = "自装插件"
L["TAG_DESC_SINGLE"] = "自装插件是非老农整合包中的插件，如果用户自行下载了整合包收录的插件的单体版，也会列在此分类中。"
L["TAG_UNIQUE"] = "爱不易独家"
L["TAG_NEW"] = "最新发布"
L["TAG_DATA"] = "资料数据库"
L["TAG_DEV"] = "DevTools"
L["TAG_BETA"] = "Beta测试"

U1REASON_INCOMPATIBLE = "不兼容"
U1REASON_DISABLED = "未启用"
U1REASON_INTERFACE_VERSION = "版本过期"
U1REASON_DEP_DISABLED = "依赖插件未启用"
U1REASON_DEP_CORRUPT = "依赖插件无法加载"
U1REASON_SHORT_DEP_CORRUPT = "依赖失败"
U1REASON_SHORT_DEP_DISABLED = "依赖未启用"
U1REASON_DEP_INTERFACE_VERSION = "依赖插件版本过期"
U1REASON_SHORT_DEP_INTERFACE_VERSION = "依赖过期"
U1REASON_DEP_MISSING = "依赖插件未安装"
U1REASON_SHORT_DEP_MISSING = "依赖未安装"
U1REASON_DEP_NOT_DEMAND_LOADED = "依赖插件无法按需加载"
U1REASON_SHORT_DEP_NOT_DEMAND_LOADED = "依赖非按需"




L["强制加载"] = true
L["说明`本插件会在满足条件时自动加载，如果现在就要加载请点击此按钮` `|cffff0000注意：有可能会出错|r"] = true
L["爱不易插件集"] = "老农插件集"
L["此项功能为一系列功能相关的小插件组合，可以分别开启或关闭，为您提供最清晰的分类和最强大的灵活性。"] = true
L["插件-|cffffd100%s|r-"] = true
L["%s加载成功"] = true
L["%s加载失败, 原因："] = true
L["未知"] = true
L["%s加载失败，依赖插件["] = true
L["]无法加载。"] = true


L["停用%s需要重载界面"] = true
L["%s已暂停，彻底关闭需要重载界面。"] = true
L["%s不再停用"] = true
L["%s已启用, 需要时会自动加载"] = true
L["玩家登陆中"] = true
L["玩家登陆完毕"] = true
L["因上次载入过程未完成，已恢复之前的插件状态。"] = true
L["延迟加载 - 还有 |cff00ff00%d|r 个插件将在战斗结束后加载。"] = true
L["还有至少["] = true
L["]个插件尚未更新完，请等待更新器全部完成后运行/reload重载界面。"] = true
L["全部插件加载完毕。"] = "加载完毕。"
L["战斗结束，继续加载插件，请安心等待……"] = true
L["进入世界"] = true



L["插件："] = true
L["快速启用/停用插件"] = true
L["已加载,重启后停用"] = true
L["|cff00D100已加载|r"] = true
L["|cffff0000未安装|r"] = true
L["|cffA0A0A0未启用|r"] = true
L["已启用"] = true
L["已启用,需重新加载"] = true
L["|cffA0A0A0依赖插件未启用|r"] = true
L["|cffff7f7f启用失败|r"] = true
L["子插件"] = true
L["战斗中启用/停用插件可能会导致错误，重载界面后会正常。\n"] = true

L["作者"] = true
L["修改"] = true

L["目录"] = true
L["版本"] = true

L["全部"] = true
L["内存"] = true
L["状态"] = true
L["|cff00D100按需载入|r"] = true
L["原因"] = true
L["依赖"] = true
L["单体插件"] = true
L["爱不易整合版"] = "老农整合版"
L['|cffFFA3A3没有启用插件|r'] = true
L[" 爱不易整合 "] = "|cff19CCF9老|cffffb300农|cffD56AFF整|cffFF2AA5合|r"
L["　其他插件　"] = true
L["　单体插件　"] = "　自装插件　"
L["地图任务"] = true
L["正常模式"] = true
L["将界面还原成普通模式，而不是半透明的精简模式"] = true
L["爱不易设置"] = "老农设置"

L["直接显示爱不易的介绍和配置项，再次点击则恢复当前的选择插件"] = "直接显示介绍和配置项，再次点击则恢复当前的选择插件"
L["快捷设置"] = true
L["一些常用的选项，以下拉菜单方式列出，可迅速进行设置。"] = true

L["设置"] = true
L["重载界面"] = true

L["重载"] = true
L["请双击按钮（防止误操作）"] = true
L["回收内存"] = true
L["释放内存"] = true
L["强制回收空闲的内存, 除了确定插件内存的稳定值外, 并没有太大用处."] = true


L["方案管理"] = true

L["将已启用的插件列表等保存为方案，例如任务模式、副本模式等，亦可以在多个角色之间共用。"] = true

L["方案"] = true
L["更新记录"] = "更新记录"
L["点击查看老农整合包更新内容。"] = true
L["更新"] = true
L["爱不易快捷设置"] = "老农快捷设置"
L["以下操作需要重载界面："] = true
L["|cffff0000停用|r - "] = true
L["配置 - "] = true
L["全部加载"] = true
L["全开"] = true
L["加载当前显示的所有插件"] = true
L["注意：战斗中执行此操作可能会导致大量错误，建议执行完毕后重载界面。"] = true
L["注意：可能会加载近一分钟之久，期间游戏会停止响应，请安心等待。"] = true
L["全部停用"] = true
L["全关"] = true
L["停用当前显示的所有插件"] = true
L["注意：战斗中执行此操作可能会导致大量错误。"] = true
L["停用后请手动重载界面"] = true

L["说明"] = true
L["显示当前分类下已启用的插件"] = true
L["未启用"] = true

L["显示当前分类下未启用的插件"] = true
L["已启用|cff00ff00 %d|r"] = true
L["未启用|cffAAAAAA %d|r"] = true
L["全部插件加载完毕."] = "加载完毕。"
L["插件选项"] = true
L["插件介绍"] = true
L["插件分类："] = true
L["分类："] = true
L["<P>　%s<br/><br/></P>"] = true
L["<P>　%s</P></BODY></HTML>"] = true
L["插件数："] = true
L["<BR/>　"] = true
L["<BR/><BR/>　插件集包含以下插件："] = true
L["<BR/>　|cffe6e6b3 - %s|r"] = true

L["<P>　%s<br/></P>%s</BODY></HTML>"] = true
L["<P>|cffe6e6b3作者：%s|r</P>"] = true
L["<P>|cffe6e6b3修改：%s|r</P>"] = true
L["<H2 align='center'>|cff7f7fff◆ %s ◆|r</H2>"] = true
L["<H2>◇|cffffd200%s|r</H2>"] = true
L["<H2>|cff7f7fff◇ %s%s ◇|r</H2>"] = true
L[".*年(.*) %d+:%d+"] = true
L["最近更新"] = true
L["搜索插件及选项"] = true
L["输入汉字、全拼或简拼进行检索，只有一个结果时可按回车选定。"] = true
L["可以搜索插件名称或原名、以及选项中的任意文本，在当前标签下符合条件的插件会被显示出来，被搜索到的选项会被高亮显示。"] = true
L["仅老农整合包的插件才能用拼音搜索名称。"] = "仅老农整合包的插件才能用拼音搜索名称。"
L["这里可以输入汉字或者拼音，例如'|cffffd200对比|r'或者'|cffffd200Grid|r'。不但能查询插件名称，还能查询插件的选项呢！试试输入'|cffffd200对比|r'，然后选|cffffd200\"鼠标提示\"|r插件，选项里就会显示：\n|cffffd200\"是否自动|r|cff00d200对比|r|cffffd200装备\"|r。\n\n让一切功能手到擒来，现在就试试吧！"] = true
L["爱不易"] = "|cff19CCF9老|cffffb300农|cffD56AFF插|cffFF6BED件|cffFF2AA5中|cff96ff00心|r"
L["点击爱不易标志开启插件控制中心\n \nCtrl点击小地图图标可以收集/还原"] = "点击老农标志开启插件控制中心\n \nCtrl点击小地图图标可以收集/还原"

L["爱不易插件中心"] = "|cff19CCF9老|cffffb300农|cffD56AFF插|cffFF6BED件|cffFF2AA5中|cff96ff00心|r"
L["    爱不易（AbyUI）是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"] = "    老农整合包，一款基于暴雪原始界面、功能强大的插件整合包。实现了首次使用，无需繁琐设置，就能自动对插件优化调整，真正做到了“开袋即食”的效果。同时兼顾整合插件的易用性和自装单体插件的灵活性，适合新手玩家和硬核玩家群体。|n    此外，更对整合的插件做到了最大程度的简繁汉化。"
L["鼠标右键点击可打开快捷设置"] = true
L["检测到其他小地图按钮收集插件"] = true
L["Ctrl点击任意小地图按钮可收集"] = true
L["图标闪光表示有新的小地图按钮被收集到控制台中， 请点击查看，下次就不再闪烁了"] = true



L["按住CTRL点击可以收集"] = true
L["按住CTRL点击可以还原"] = true

L["Before Load Profile"] = "加载之前"
L["Before Logout"] = "登出之前"
L["Before Restore"] = "重置之前"
L["After Login"] = "登入之后"

L["Current addon enable states will be lost, are you SURE?"] = "当前的插件控制台的设置将丢弃，您确定吗？"
L["Are you sure to delete this profile?"] = "您确定要删除此方案吗？"
L["AbyUI Profiles"] = "老农插件配置方案"
L["Saved"] = "方案列表"
L["Auto"] = "自动保存"
L["EAC will automatically save profiles before logout, after login, or loading another profile."] = "角色登出、加载方案之前，会自动保存当前设置"
L["Create Profile"] = "新建方案"
L["Restore Default"] = "恢复默认"
L["Profile: "] = "方案: "
L["AddOns: "] = "插件数: "
L["Today"] = "今天"
L["AddOn States"] = "插件状态"
L["AddOn Options"] = "插件配置"
L["In addition of saving addon enable/disable states, also save the options shown in the EAC panel."] = "选中此项则会保存/加载插件控制台里的所有设置项"
L["Rename"] = "改名"
L["Unnamed"] = "未命名"
L["Load"] = "加载"
L["Delete"] = "删除"
L["Save"] = "保存"
L["New profile name: "] = "新建方案名称："
L["Change profile name: "] = "修改方案名称："

L["Shared Profile"] = "全局通用配置"
L["Apply to All Visible Characters"] = "立即应用到所有可见角色"



L["|cffcd1a1c【爱不易】|r- "] = "|cff19CCF9[老农整合包-|cFFFFFF00616|r版]|r- "



L["全部插件"] = true


L["专用"] = true





L["没有事件["] = true
L["]的处理函数."] = true
L["忘记设置isscript了？"] = true



L["|cffff0000需要重新加载界面|r"] = true
L["注意"] = true




L["请输入 |cffffd200%s|r ~ |cffffd200%s|r 之间的数字"] = true




L["爱不易是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"] = "老农整合包，一款基于暴雪原始界面、功能强大的插件整合包。实现了首次使用，无需繁琐设置，就能自动对插件优化调整，真正做到了“开袋即食”的效果。同时兼顾整合插件的易用性和自装单体插件的灵活性，适合新手玩家和硬核玩家群体。`此外，更对整合的插件做到了最大程度的简繁汉化。"
L["|cffcd1a1c[爱不易原创]|r"] = "|cffcd1a1cwarbaby(爱不易)|r"
L["延迟加载插件"] = true
L["说明`爱不易独家支持，可以先读完蓝条然后再逐一加载插件。会大大加快读条速度，但是加载大型插件时会有卡顿。如果不喜欢这种方式，请取消勾选即可，下次进游戏时就会采用新设置。` `对比测试：`未开启时，在第7.5秒后读完蓝条同时加载完全部插件`开启后，在第3.8秒读完蓝条，第8.0秒加载完全部插件"] = "可以先读完蓝条然后再逐一加载插件。会大大加快读条速度，但是加载大型插件时会有卡顿。如果不喜欢这种方式，请取消勾选即可，下次进游戏时就会采用新设置。` `对比测试：`未开启时，在第7.5秒后读完蓝条同时加载完全部插件`开启后，在第3.8秒读完蓝条，第8.0秒加载完全部插件"
L["插件加载速度（个/秒）"] = true
L["说明`　控制进入游戏时插件加载的速度，如果数值大，则单次卡顿的时间长，但总的加载时间会短，比如设置成100就会大卡一下后插件就全部加载好了。而设置成5则是每秒只会小卡一下，但要很久才能加载完全部插件。` `　另外可以使用/rl2命令来强制最慢速度加载，适合副本战斗中界面出错后（比如上载具没出动作条）迅速重载界面。"] = true
L["允许加载过期插件"] = true
L["说明`和人物选择功能插件界面上的选项一致"] = true
L["完全屏蔽默认的团队框架"] = true
L["说明`完全屏蔽暴雪团队框架及屏幕左侧的控制条，在使用Grid等团队框架时可以减少占用。` `注意此选项不能在战斗中设置"] = true
L["此选项不适合此游戏版本"] = true
L["此选项无法在战斗中设置，请脱战后重试"] = true
L["设置最远镜头距离"] = true
L["说明`这个值是修改\"界面-镜头-最大镜头距离\"绝对值, 比如, 系统默认为15, 界面设置里调到最大是15，调到中间是7.5。当设置此选项为25时，调到最大是25，调到中间是12.5"] = true
L["控制台设置"] = true
L["显示插件英文名"] = true
L["说明`选中显示插件目录的名字，适合中高级用户快速选择所需插件。"] = true
L["按插件所用内存排序"] = true
L["说明`选中则按插件(包括子模块)所占内存大小进行排序，否则按插件名称排序。"] = true
L["小地图相关"] = true
L["爱不易客户端相关"] = true
L["收集全部小地图图标"] = true
L["还原全部小地图图标"] = true
L["隐藏缩小放大按钮"] = true
L["说明`隐藏后用鼠标滚轮缩放小地图"] = true


L["爱不易客户端"] = true
L["（%s加载较慢）"] = true
