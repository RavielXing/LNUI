local L = select(2, ...).L
if L.zhCN or L.zhTW then return end

L["TAG_RAID"] = "Raid"
L["TAG_DESC_RAID"] = ""
L["TAG_BIG"] = "Big"
L["TAG_DESC_BIG"] = ""
L["TAG_TRADING"] = "Trading"
L["TAG_DESC_TRADING"] = ""
L["TAG_INTERFACE"] = "Interface"
L["TAG_DESC_INTERFACE"] = ""
L["TAG_CHAT"] = "Chat"
L["TAG_DESC_CHAT"] = ""
L["TAG_PVP"] = "PVP"
L["TAG_DESC_PVP"] = ""
L["TAG_COMBATINFO"] = "Combat"
L["TAG_DESC_COMBATINFO"] = ""
L["TAG_MAPQUEST"] = "Map & Quest"
L["TAG_DESC_MAPQUEST"] = ""
L["TAG_GARRISON"] = "Garrison"
L["TAG_DESC_GARRISON"] = ""
L["TAG_MANAGEMENT"] = "Management"
L["TAG_DESC_MANAGEMENT"] = ""
L["TAG_ITEM"] = "Item"
L["TAG_DESC_ITEM"] = ""
L["TAG_GOOD"] = "Recommendation"
L["TAG_DESC_GOOD"] = ""
L["TAG_CLASS"] = "Class"
L["TAG_DESC_CLASS"] = ""
L["TAG_DESC_SINGLE"] = ""
L["TAG_UNIQUE"] = "Unique"
L["TAG_NEW"] = "New"
L["TAG_DATA"] = "Data"
L["TAG_DEV"] = "DevTools"
L["TAG_BETA"] = "Beta"

U1HUNTER="Hunter";
U1WARLOCK="Warlock";
U1PRIEST="Priest";
U1PALADIN="Paladin";
U1MAGE="Mage";
U1ROGUE="Rogue";
U1DRUID="Druid";
U1SHAMAN="Shaman";
U1WARRIOR="Warrior";
U1DEATHKNIGHT="DeathKnight";
U1MONK="Monk";
U1DEMONHUNTER="DemonHunter";
U1EVOKER="Evoker";

U1REASON_INCOMPATIBLE = "Incompatible"
U1REASON_DISABLED = "Disabled"
U1REASON_INTERFACE_VERSION = "Outdated"
U1REASON_DEP_DISABLED = "Deps Disabled"
U1REASON_DEP_CORRUPT = "Deps Corrupted"
U1REASON_SHORT_DEP_CORRUPT = "Deps Err"
U1REASON_SHORT_DEP_DISABLED = "Deps Err"
U1REASON_DEP_INTERFACE_VERSION = "Deps Outdated"
U1REASON_SHORT_DEP_INTERFACE_VERSION = "Deps Err"
U1REASON_DEP_MISSING = "Deps Missing"
U1REASON_SHORT_DEP_MISSING = "Deps Err"
U1REASON_DEP_NOT_DEMAND_LOADED = "Deps Not LoD"
U1REASON_SHORT_DEP_NOT_DEMAND_LOADED = "Deps Err"

L["强制加载"] = "Load now"
L["说明`本插件会在满足条件时自动加载，如果现在就要加载请点击此按钮` `|cffff0000注意：有可能会出错|r"] = "Hint`This addon is designed for loading on demand. But if you can load it anytime by pressing this button.` `|cffff0000Warning: Errors may occur.|r"
L["爱不易插件集"] = "老农插件集"
L["此项功能为一系列功能相关的小插件组合，可以分别开启或关闭，为您提供最清晰的分类和最强大的灵活性。"] = "The bundle is a series of functional related small addons, which are shown together in the Control Panel."
L["插件-|cffffd100%s|r-"] = "addon |cffffd100%s|r"
L["%s加载成功"] = "%s loaded"
L["%s加载失败, 原因："] = "%s load failed, reason: "
L["未知"] = "Unknown"
L["%s加载失败，依赖插件["] = "%s load failed, dependencies ["
L["]无法加载。"] = "] can't be loaded"

L["停用%s需要重载界面"] = "Reloading UI is required to disable %s."
L["%s已暂停，彻底关闭需要重载界面。"] = "%s is current paused, the memory will not release until reload ui."
L["%s不再停用"] = "%s is no longer disabled."
L["%s已启用, 需要时会自动加载"] = "%s is enabled, and will load on demand."
L["玩家登陆中"] = "Player logining in"
L["玩家登陆完毕"] = "Player logged in"
L["因上次载入过程未完成，已恢复之前的插件状态。"] = "Recovering former settings..."
L["延迟加载 - 还有 |cff00ff00%d|r 个插件将在战斗结束后加载。"] = "Delay Loading - |cff00ff00%d|r addons will be loaded after combat."
L["还有至少["] = true
L["]个插件尚未更新完，请等待更新器全部完成后运行/reload重载界面。"] = true
L["全部插件加载完毕。"] = "Done loading all addons."
L["战斗结束，继续加载插件，请安心等待……"] = "Combat finished, continue loading addons, please wait..."
L["进入世界"] = "Entering world"

L["插件："] = "Addon: "
L["快速启用/停用插件"] = "Quick Enable/Disable Addon"
L["已加载,重启后停用"] = "Loaded, reload to disable"
L["|cff00D100已加载|r"] = "|cff00D100已載入|r"
L["|cffff0000未安装|r"] = "|cff00D100Missing|r"
L["|cffA0A0A0未启用|r"] = "|cff00D100Disabled|r"
L["已启用"] = "Enabled"
L["已启用,需重新加载"] = "Enabled, reloadui to load"
L["|cffA0A0A0依赖插件未启用|r"] = "|cffA0A0A0Deps Disabled|r"
L["|cffff7f7f启用失败|r"] = "|cffff7f7Load Failed|r"
L["子插件"] = "Sub-addon"
L["战斗中启用/停用插件可能会导致错误，重载界面后会正常。\n"] = "It's not recommended to Enable or Disable addons while in combat, If there are any errors, just reload ui to fix them.\n"

L["作者"] = "Author"
L["修改"] = "Credits"

L["目录"] = "Folder"
L["版本"] = "Version"

L["全部"] = "Total"
L["内存"] = "Mem"
L["状态"] = "Status"
L["|cff00D100按需载入|r"] = "|cff00D100LoD|r"
L["原因"] = "Reason"
L["依赖"] = "Depends"
L["单体插件"] = "Individual Addon"
L["爱不易整合版"] = "老农整合版"
L['|cffFFA3A3没有启用插件|r'] = '|cffFFA3A3No Loaded Addons|r'
L[" 爱不易整合 "] = " 老农整合 "
L["　其他插件　"] = "   Uncategoried   "
L["　单体插件　"] = "   Individual   "
L["地图任务"] = "Map & Quest"
L["正常模式"] = "UNUSED"
L["将界面还原成普通模式，而不是半透明的精简模式"] = "UNUSED"
L["爱不易设置"] = "Settings"

L["直接显示爱不易的介绍和配置项，再次点击则恢复当前的选择插件"] = "Jump to option page. Click the button again to go back to the former selected addon."
L["快捷设置"] = "Quick Menu"
L["一些常用的选项，以下拉菜单方式列出，可迅速进行设置。"] = "Some frequently used toggle options, shown in a dropdown menu."

L["设置"] = "Opt"
L["重载界面"] = "ReloadUI"

L["重载"] = "Reload"
L["请双击按钮（防止误操作）"] = "Please DOUBLE click to confirm"
L["回收内存"] = "MemoryGC"
L["释放内存"] = "Memory garbage collect"
L["强制回收空闲的内存, 除了确定插件内存的稳定值外, 并没有太大用处."] = ""

L["方案管理"] = "Profiles"

L["将已启用的插件列表等保存为方案，例如任务模式、副本模式等，亦可以在多个角色之间共用。"] = "Save addons status and control panel settings, and share the profile among characters."

L["方案"] = "Prf"
L["更新记录"] = "ChangeLog"
L["点击查看老农整合包更新内容。"] = "View LNui what's new"
L["更新"] = "Log"
L["爱不易快捷设置"] = "老农快捷设置"
L["以下操作需要重载界面："] = "Operations require reloading: "
L["|cffff0000停用|r - "] = "|cffff0000Disable|r - "
L["配置 - "] = "Config - "
L["全部加载"] = "Load All"
L["全开"] = "Load"
L["加载当前显示的所有插件"] = "Load all addons in the above list"
L["注意：战斗中执行此操作可能会导致大量错误，建议执行完毕后重载界面。"] = "Warning: Loading addons in combat may cause lots of errors. You may want to reload ui after that."
L["注意：可能会加载近一分钟之久，期间游戏会停止响应，请安心等待。"] = "The game may freeze for up to 1 minute, just wait in patient."
L["全部停用"] = "Disable All"
L["全关"] = "Disable"
L["停用当前显示的所有插件"] = "Disable all addons in the above list"
L["注意：战斗中执行此操作可能会导致大量错误。"] = "Warning: Disabling addons in combat may cause lots of errors. You may want to reload ui after that."
L["停用后请手动重载界面"] = "Usually, disabling addons will not take effect unless you reload ui"

L["说明"] = "Hint"
L["显示当前分类下已启用的插件"] = "Show or hide the loaded addons in the above list"
L["未启用"] = "Disabled"

L["显示当前分类下未启用的插件"] = "Show or hide the disabled addons in the above list"
L["已启用|cff00ff00 %d|r"] = "|cff00ff00 %d|r Enabled"
L["未启用|cffAAAAAA %d|r"] = "|cffAAAAAA %d|r Disabled"
L["全部插件加载完毕."] = "All addons are done loading."
L["插件选项"] = "Addon Option"
L["插件介绍"] = "Addon Introduction"
L["插件分类："] = "Category: "
L["分类："] = "Category: "
L["<P>　%s<br/><br/></P>"] = "<P>  %s<br/><br/></P>"
L["<P>　%s</P></BODY></HTML>"] = "<P>  %s</P></BODY></HTML>"
L["插件数："] = "Addons Installed: "
L["<BR/>　"] = "<BR/>  "
L["<BR/><BR/>　插件集包含以下插件："] = "<BR/><BR/>　Includes the following："
L["<BR/>　|cffe6e6b3 - %s|r"] = "<BR/>  |cffe6e6b3 - %s|r"

L["<P>　%s<br/></P>%s</BODY></HTML>"] = "<P>  %s<br/></P>%s</BODY></HTML>"
L["<P>|cffe6e6b3作者：%s|r</P>"] = "<P>|cffe6e6b3Author: %s|r</P>"
L["<P>|cffe6e6b3修改：%s|r</P>"] = "<P>|cffe6e6b3Credits: %s|r</P>"
L["<H2 align='center'>|cff7f7fff◆ %s ◆|r</H2>"] = "<H2 align='center'>|cff7f7fff* %s *|r</H2>"
L["<H2>◇|cffffd200%s|r</H2>"] = "<H2>- |cffffd200%s|r</H2>"
L["<H2>|cff7f7fff◇ %s%s ◇|r</H2>"] = "<H2>|cff7f7fff- %s%s -|r</H2>"
L[".*年(.*) %d+:%d+"] = true
L["最近更新"] = "Update Logs"
L["搜索插件及选项"] = "Search addons"
L["输入汉字、全拼或简拼进行检索，只有一个结果时可按回车选定。"] = ""
L["可以搜索插件名称或原名、以及选项中的任意文本，在当前标签下符合条件的插件会被显示出来，被搜索到的选项会被高亮显示。"] = ""
L["仅老农整合包的插件才能用拼音搜索名称。"] = "仅老农整合包的插件才能用拼音搜索名称。"
L["这里可以输入汉字或者拼音，例如'|cffffd200对比|r'或者'|cffffd200Grid|r'。不但能查询插件名称，还能查询插件的选项呢！试试输入'|cffffd200对比|r'，然后选|cffffd200\"鼠标提示\"|r插件，选项里就会显示：\n|cffffd200\"是否自动|r|cff00d200对比|r|cffffd200装备\"|r。\n\n让一切功能手到擒来，现在就试试吧！"] = ""
L["爱不易"] = "|cff19CCF9老农插件中心"
L["点击爱不易标志开启插件控制中心\n \nCtrl点击小地图图标可以收集/还原"] = "Click the icon to open LNui control panel.\n \nCtrl click minimap buttons to gather/restore them."

L["爱不易插件中心"] = "|cff19CCF9老农插件中心"
L["    爱不易（AbyUI）是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"] = "    老农整合包，一款基于暴雪原始界面、功能强大的插件整合包。实现了首次使用，无需繁琐设置，就能自动对插件优化调整，真正做到了“开袋即食”的效果。同时兼顾整合插件的易用性和自装单体插件的灵活性，适合新手玩家和硬核玩家群体。|n    此外，更对整合的插件做到了最大程度的简繁汉化。"
L["鼠标右键点击可打开快捷设置"] = "Right click to open quick menu."
L["检测到其他小地图按钮收集插件"] = "Another minimap button collector is detected."
L["Ctrl点击任意小地图按钮可收集"] = "Ctrl click minimap buttons to gather them."
L["图标闪光表示有新的小地图按钮被收集到控制台中， 请点击查看，下次就不再闪烁了"] = "New buttons are gathered by the control panel."

L["按住CTRL点击可以收集"] = "Ctrl+click to gather"
L["按住CTRL点击可以还原"] = "Ctrl+click to uncollect"

L["Before Load Profile"] = true
L["Before Logout"] = true
L["Before Restore"] = true
L["After Login"] = true

L["Current addon enable states will be lost, are you SURE?"] = true
L["Are you sure to delete this profile?"] = true
L["AbyUI Profiles"] = true
L["Saved"] = true
L["Auto"] = true
L["EAC will automatically save profiles before logout, after login, or loading another profile."] = true
L["Create Profile"] = true
L["Restore Default"] = true
L["Profile: "] = true
L["AddOns: "] = true
L["Today"] = true
L["AddOn States"] = true
L["AddOn Options"] = true
L["In addition of saving addon enable/disable states, also save the options shown in the EAC panel."] = true
L["Rename"] = true
L["Unnamed"] = true
L["Load"] = true
L["Delete"] = true
L["Save"] = true
L["New profile name: "] = true
L["Change profile name: "] = true

L["|cffcd1a1c【爱不易】|r- "] =  "|cff19CCF9[老农整合包-|cFFFFFF00618|r版]|r- "

L["Shared Profile"] = true
L["Apply to All Visible Characters"] = true

L["全部插件"] = "All"
L["精新推荐"] = "New"

L["专用"] = ""

L["没有事件["] = "No script for event ["
L["]的处理函数."] = "]."
L["忘记设置isscript了？"] = "forgot to set isscript ?"

L["|cffff0000需要重新加载界面|r"] = "|cffff0000Changing this option requires a UI reloading.|r"
L["注意"] = "Warning: "

L["请输入 |cffffd200%s|r ~ |cffffd200%s|r 之间的数字"] = "Please input a number between |cffffd200%s|r and |cffffd200%s|r"

L["爱不易是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"] = "老农整合包，一款基于暴雪原始界面、功能强大的插件整合包。实现了首次使用，无需繁琐设置，就能自动对插件优化调整，真正做到了“开袋即食”的效果。同时兼顾整合插件的易用性和自装单体插件的灵活性，适合新手玩家和硬核玩家群体。`此外，更对整合的插件做到了最大程度的简繁汉化。"
L["|cffcd1a1c[爱不易原创]|r"] = "|cffcd1a1cwarbaby(爱不易)|r"
L["延迟加载插件"] = "Delay AddOns Loading"
L["说明`爱不易独家支持，可以先读完蓝条然后再逐一加载插件。会大大加快读条速度，但是加载大型插件时会有卡顿。如果不喜欢这种方式，请取消勾选即可，下次进游戏时就会采用新设置。` `对比测试：`未开启时，在第7.5秒后读完蓝条同时加载完全部插件`开启后，在第3.8秒读完蓝条，第8.0秒加载完全部插件"] = "Hint`Addons that registered with \"loading='LATER'\" will be loaded after player entering world, to decrease the time spends on Blizzard loading screen."
L["插件加载速度（个/秒）"] = "Loading Speed (Addons per Second)"
L["说明`　控制进入游戏时插件加载的速度，如果数值大，则单次卡顿的时间长，但总的加载时间会短，比如设置成100就会大卡一下后插件就全部加载好了。而设置成5则是每秒只会小卡一下，但要很久才能加载完全部插件。` `　另外可以使用/rl2命令来强制最慢速度加载，适合副本战斗中界面出错后（比如上载具没出动作条）迅速重载界面。"] = "Hint`The game client will freeze if loading too much addons together. Decrease the loading speed to reduce the freezing time."
L["允许加载过期插件"] = "Load out of date AddOns"
L["说明`和人物选择功能插件界面上的选项一致"] = "Hint`Same as the blizzard option in character scrren."
L["完全屏蔽默认的团队框架"] = "Hide Blizzard’s Compact Raid UI"
L["说明`完全屏蔽暴雪团队框架及屏幕左侧的控制条，在使用Grid等团队框架时可以减少占用。` `注意此选项不能在战斗中设置"] = "Hint`Totally hide the Blizzard default raid UI, to free the CPU resource if you are using raid addons like Grid.` `Don't modify it while in combat"
L["此选项不适合此游戏版本"] = "This options is not for current client version."
L["此选项无法在战斗中设置，请脱战后重试"] = "This options can't be changed while in combat."
L["设置最远镜头距离"] = "Set Max Camera Distance"
L["说明`这个值是修改\"界面-镜头-最大镜头距离\"绝对值, 比如, 系统默认为15, 界面设置里调到最大是15，调到中间是7.5。当设置此选项为25时，调到最大是25，调到中间是12.5"] = "Hint`The max value of 'Interface - Camera - Max Camera Disatance' is 15 by default. It can be set to 25 by this option."
L["控制台设置"] = "Control Panel Settigns"
L["显示插件英文名"] = "Show Addons Folder Name"
L["说明`选中显示插件目录的名字，适合中高级用户快速选择所需插件。"] = "Hint`Shows the addon origin name (folder name) instead of the Title in the toc file."
L["按插件所用内存排序"] = "Sort by Memory Usage"
L["说明`选中则按插件(包括子模块)所占内存大小进行排序，否则按插件名称排序。"] = "Hint`Sort the addons by their memory usages instead of names order."
L["小地图相关"] = "Minimap Buttons Settings"
L["收集全部小地图图标"] = "Gather All Minimap Buttons"
L["还原全部小地图图标"] = "Restore All Minimap Buttons"
L["隐藏缩小放大按钮"] = "Hide Zoom In/Out Buttons"
L["说明`隐藏后用鼠标滚轮缩放小地图"] = "Hint`Use mouse wheel to zoom in/out the minimap while the zoom buttons are hidden."

L["配置分享"] = "Import / Export"
L["导出"] = "Export"
L["导入"] = "Import"
L["关闭"] = "Close"
L["确定"] = "OK"
L["取消"] = "Cancel"
L["选择插件"] = "Pick AddOns"
L["暴雪界面设置"] = "Blizzard Options"
L["暴雪界面布局"] = "Blizzard Layout"
L["导出：按 Ctrl+A 全选、Ctrl+C 复制；导入：粘贴字符串后点“导入”。"] = "Export: Ctrl+A then Ctrl+C to copy. Import: paste the string and click \"Import\"."
L["导出失败，请把错误信息反馈给作者。"] = "Export failed, please report the error to the author."
L["已生成配置字符串（%d 字符），已全选，直接 Ctrl+C 即可。"] = "Settings string generated (%d characters) and fully selected, just press Ctrl+C."
L["请先把配置字符串粘贴到上面的输入框。"] = "Paste the settings string into the box above first."
L["不是正确的字符串，请检查是否复制完整。"] = "Not a valid string, please make sure it was copied completely."
L["字符串里没有可导入的设置。"] = "The string contains no settings to import."
L["战斗中无法导入，请脱离战斗后再试。"] = "Cannot import in combat, please leave combat and try again."
L["导入设置"] = "Import Settings"
L["启用/停用哪些插件。"] = "Which addons are enabled or disabled."
L["控制台里的所有选项以及窗口位置（会覆盖当前角色的设置）。"] = "All control panel options and window positions (overwrites this character's settings)."
L["ESC-界面里的选项，例如自动拾取、镜头、姓名板等。"] = "Options from the ESC interface panel, such as auto loot, camera and nameplates."
L["聊天框设置、玩家/目标/焦点头像的位置。"] = "Chat window settings and player/target/focus frame positions."
L["常见界面类插件的配置（AceDB 按方案导入，不影响本角色其它方案）。"] = "Settings of common interface addons (AceDB profiles are imported as a separate profile)."
L["确定后立即应用并自动重载界面；导入前的设置会自动保存成“导入前备份”方案。"] = "Clicking OK applies it immediately and reloads the UI; your current settings are saved as a \"Before Import\" profile."
L["注意：当前开启了“共享启停”，导入的插件状态可能会在下次登录时被共享方案覆盖。"] = "Note: shared addon states are enabled, imported states may be overwritten by the shared profile at next login."
L["导入的设置"] = "Imported"
L["导入前备份"] = "Before Import"
L["已保存备份方案：%s"] = "Backup profile saved: %s"
L["暴雪设置 %d 项"] = "%d Blizzard options"
L["暴雪布局"] = "Blizzard layout"
L["导入完成：%s"] = "Import complete: %s"
L["导入完成，但没有写入任何设置，请检查字符串内容。"] = "Import finished, but no settings were written. Please check the string."
L["有 %d 项设置因插件缺失或被保护而跳过。"] = "%d settings were skipped because addons are missing or protected."
L["用一段字符串导出或导入插件状态、控制台设置、暴雪界面设置与布局。"] = "Export or import addon states, control panel options, Blizzard interface options and layout as a single string."
L["Hint"] = "Hint"
L["老农插件中心插件启停状态"] = "Center enable/disable states"
L["老农插件中心设置"] = "Addon center options"
L["插件设置状态"] = "Addon settings"
L["选择要导入的插件设置"] = "Choose addon settings to import"
L["插件启停状态 %d 项"] = "%d enable/disable states"
L["插件中心设置 %d 项"] = "%d addon center options"
L["插件设置 %d 项"] = "%d addon settings"
L["配置字符串"] = "Configuration String"
L["在这里粘贴配置字符串，或点下面的“导出”生成。"] = "Paste the configuration string here, or click Export below to generate one."
L["全选"] = "Select All"
L["清空"] = "Clear"
L["点一下输入框出现光标；导出后字符串已自动全选，按 Ctrl+C 复制。"] = "Click the box to get a cursor; after Export the string is already selected, press Ctrl+C to copy."
L["导出失败：数据编码出错（%s）"] = "Export failed: data encoding error (%s)"
L["导出失败：字符串写不进输入框（原串 %d 字符，折行后 %d 字符，实际写入 %d / %d）"] = "Export failed: the string was not stored in the edit box (%d chars raw, %d wrapped, stored %d / %d)"
L["已生成配置字符串（%d 字符，折行后被客户端丢弃，已改用单行），已全选。"] = "Generated the configuration string (%d chars, wrapped text was dropped by the client, using a single line), all selected."
L["自检结果已输出到聊天框。"] = "Self-test results were printed to the chat frame."
