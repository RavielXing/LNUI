if not (GetLocale() == "zhCN") then
    return
end

local _, AddOn = ...
local L = AddOn.L
L = L or {}

L["Click to toggle window"] = "点击打开窗口"
L["Debug"] = "排错"
L["Default Whisper Message"] = "义父，[item]能赏赐给孩儿吗?"
L["Hide minimap button"] = "隐藏小地图图标"
L["ILvl"] = "装等"
L["Item"] = "装备"
L["Looter"] = "拾取者"
L["Looter Eq"] = "拾取者的装备"
L["Minimum itemlevel allowed"] = "最低允许的装等"
L["Minimum itemlevels lower"] = "显示低于你装等多少的装备"
L["Toggle Window"] = "打开窗口"
L["Whisper"] = "私聊"
L["Whisper Message"] = "私聊发送的信息（用[item]来表示你需要的装备，|cff19CCF9编辑完毕后请按回车保存。|r）"
L["Open loot window after encounter"] = "在战斗结束后打开窗口"
L["Right-click to lock Minimap Button"] = "右击锁定小地图图标"
L["MINIMAP_ICON_TOOLTIP1"] = "单击以切换窗口"
L["MINIMAP_ICON_TOOLTIP2"] = "右键单击打开你要这装备吗？选项面板"
L["OPTIONS_DONT_CHECK_ISITEMUPGRADE"] =
"为您显示所有项目（如果选中，则可以看到项目级别以下的项目）"
L["OPTIONS_SHOW_EVERYWHERE"] = "显示在所有地方（不仅在实例中）"
L["OPTIONS_CHECK_TRANSMOG"] = "验证项目是否可传输（需要CanIMogIt插件）"
L["OPTIONS_CHECK_TRANSMOG_OTHER_SOURCES"] = "还显示从其他来源学习的项目（需要CanIMogIt插件）"
L["OPTIONS_CHECK_CHAT_SHOW_LOOT_FRAME"] = "当可分类物品从任何暴徒（不仅是老板）手中掉落时，显示战利品框"
L["CanIMogIt"] = "幻化"
L["SELECT_OPTION_DISABLED"] = "默认"
L["SELECT_OPTION_ONLY_DUNGEON_RAID"] = "仅在地牢或突袭中"
L["SELECT_OPTION_EVERYWHERE"] = "所有地方"
L["OPTIONS_CHECK_MOUNTS"] = "检查坐骑"
L["OPTIONS_CHECK_TOYS"] = "检查玩具"
L["OPTIONS_CHECK_PETS"] = "检查宠物"