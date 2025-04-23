local Loc = LibStub("AceLocale-3.0"):NewLocale("Details_Threat", "zhCN") 

if (not Loc) then
	return 
end 

Loc ["STRING_PLUGIN_NAME"] = "仇恨值"

Loc ["STRING_SLASH_ANIMATE"] = "animate"
Loc ["STRING_SLASH_SPEED"] = "speed"
Loc ["STRING_SLASH_AMOUNT"] = "amount"

Loc ["STRING_COMMAND_LIST"] = "可用的指令:"
Loc ["STRING_SLASH_SPEED_DESC"] = "更改视窗的更新频率 (以秒為单位)，允许 0.1 ~ 3.0 之间的数值。"
Loc ["STRING_SLASH_SPEED_CHANGED"] = "更新速度更改成 "
Loc ["STRING_SLASH_SPEED_CURRENT"] = "目前的更新速度為 "

-- 自行加入
Loc ["Small tool for track the threat you and other raid members have in your current target."] = "监控你和其他队友对你的当前目标的仇恨值的小工具。"
Loc ["/tt ot /tinythreat for options"] = "输入 /tt 或 /tinythreat 打开设定选项"
Loc ["Tiny Threat"] = "仇恨值"
Loc ["Tiny Threat Options"] = "仇恨值设定选项"
Loc ["Do Animations"] = "显示动画效果"
Loc ["Is the bars do animations"] = "计量条是否要显示动画效果。"
Loc ["Update Speed"] = "更新速度"
Loc ["How fast the window get updates."] = "视窗的更新频率有多快。"
Loc ["Show Amount of Threat"] = "显示仇恨值数值"
Loc ["If enabled shows the amount of threat each player has."] = "啟用时，会显示每位玩家的仇恨值数值。"
Loc ["Player Color Enabled"] = "啟用玩家顏色"
Loc ["When enabled, your bar get the following color."] = "啟用时，你自己的计量条会显示為下方的顏色。"
Loc ["Player Color"] = "玩家顏色"
Loc ["Color"] = "顏色"
Loc ["If Player Color is enabled, your bar have this color."] = "啟用玩家顏色时，你自己的计量条会显示為这个的顏色。"
Loc ["Use Class Colors"] = "使用职业顏色"
Loc ["When enabled, threat bars uses the class color of the character."] = "啟用时，仇恨值计量条会显示為角色的职业顏色。"
Loc ["Divide Threat by 100"] = "仇恨值除以 100"
Loc ["When enabled, threat is divided by 100."] = "啟用时，仇恨值会除以 100。"
Loc ["Always Show Me"] = "总是显示自己"
Loc ["When enabled, your threat is always shown."] = "啟用时，会永远显示你自己的仇恨值。"
Loc ["Pull Aggro At"] = "拉怪仇恨值"
Loc ["Details! Team"] = "Details! 团队"
Loc ["Show threat for the focus target if there's one."] = "显示专注目标的目标的仇恨值 (如果有的话)。"
Loc ["Track Focus Target (if any)"] = "监控专注目标的目标 (如果有的话)"
Loc ["Show Pull Aggro Bar"] = "显示拉怪仇恨条"
Loc ["If this is disabled, you see weighted threat percentages – aggro switches at 100%.\nIf this is enabled, you see absolute threat percentages – aggro switches at 110% in melee, and 130% at range."] = "停用时，会显示计算过的仇恨百分比 - 在 100% 时切换仇恨对象。\n啟用时，会显示绝对仇恨百分比 - 近战在 110%、远程在 130% 时切换仇恨对象。"
Loc ["Display absolute threat"] = "显示绝对仇恨值"
Loc ["If this is enabled, certain bosses will show an additional threat threshold at 90.9% of the off-tank's threat. Any player above this threshold might be targeted after the Main Tank is incapacitated."] = "啟用时，某些首领在副坦克仇恨值 90.9% 时会显示额外的仇恨关键值。任何高於这个关键值的玩家，在主坦克失去行為能力时会被选為目标。"
Loc ["Enable Gouge mode"] = "啟用凿击模式"