local _, ns = ...

-- ns.iconStandard is found at the foot of Localisations_Common - to avoid cyclical references

ns.mt = {}
ns.mt.__index = function( table, key )
	return key
end
ns.L = {}
setmetatable( ns.L, ns.mt )

-- Translations I often use in all my AddOns
if ns.locale == "zhCN" then
	ns.L["Character"] = "角色"
	ns.L["Account"] = "账号"
	ns.L["Completed"] = "已完成"
	ns.L["Not Completed"] = "未完成"
	ns.L["Try later"] = "目前不可能。稍后再试"
	ns.L["Try again"] = "再试一次。服务器无响应"
	ns.L["ZidormiWrongPhase"] = "你的地图显示区域的时间线不对。如果你现在 在区域内，那么你必须去找希多尔米对话。"								

	ns.L["Options"] = "选项"
	ns.L["Map Pin Size"] = "地图图标大小"
	ns.L["The Map Pin Size"] = "地图图标大小"
	ns.L["Map Pin Alpha"] = "地图图标透明度"
	ns.L["The alpha transparency of the map pins"] = "地图图标透明度"
	ns.L["Show Coordinates"] = "显示坐标"
	ns.L["Show Coordinates Description"] = "在世界地图和小地图上的鼠标提示中显示坐标"
	ns.L["Map Pin Selections"] = "地图图标选择"
	ns.L["Left"] = "左"
	ns.L["Right"] = "右"
	ns.L["Notes"] = "简介"
	ns.L["MinimapMenu"] = "打开该界面的快捷方式可以通过原生暴雪小地图插件"
		    .."菜单，它就在原生暴雪日历图标的下方。只需点击鼠标\n\n"
	ns.L["ChatCommands"] = "还支持输入命令打开方式，输入。 "
	ns.L["ShowPanel"] = "- 显示设置界面\n"
	ns.L["TryMinimapMenu"] = "也可以在暴雪原生插件收纳菜单打开（小地图日历图标下方）"

	ns.L["Blue"] = "蓝"
	ns.L["Brown"] = "棕色"
	ns.L["Cyan"] = "青色"
	ns.L["Dark Blue"] = "深蓝色"
	ns.L["Gold"] = "金子"
	ns.L["Green"] = "绿色"
	ns.L["Grey"] = "灰色"
	ns.L["Light Blue"] = "浅蓝色"
	ns.L["Light Green"] = "浅绿色"
	ns.L["Magenta"] = "洋红色"
	ns.L["Orange"] = "橙色"
	ns.L["Pink"] = "粉色"
	ns.L["Purple"] = "紫色"
	ns.L["Red"] = "红"
	ns.L["Teal"] = "青绿色"
	ns.L["Turquoise"] = "绿松石色"	
	ns.L["White"] = "白色"
	ns.L["Yellow"] = "黄色"

	ns.L["Ring"] = "戒指"
	ns.L["Cross"] = "叉"
	ns.L["Diamond"] = "钻石"
	ns.L["Frost"] = "冰霜"
	ns.L["Cogwheel"] = "齿轮"
	ns.L["Mana Orb"] = "法力球"
	ns.L["Phasing"] = "同步"
	ns.L["Raptor egg"] = "迅猛龙蛋"
	ns.L["Stars"] = "星星"
	ns.L["Screw"] = "拧"

elseif ns.locale == "zhTW" then
	ns.L["Character"] = "角色"
	ns.L["Account"] = "賬號"
	ns.L["Completed"] = "完成"
	ns.L["Not Completed"] = "未完成"
	ns.L["Try again"] = "再試一次。 伺服器無回應"
	ns.L["ZidormiWrongPhase"] = "你的地圖顯示區域的時間線不對。如果你現在 在區域內，那麼你必須去找希多爾米對話。"

	ns.L["Options"] = "選項"
	ns.L["Map Pin Size"] = "地圖圖示大小"
	ns.L["The Map Pin Size"] = "地圖圖示大小"
	ns.L["Map Pin Alpha"] = "地圖圖標透明度"
	ns.L["The alpha transparency of the map pins"] = "地圖圖標透明度"
	ns.L["Show Coordinates"] = "顯示座標"
	ns.L["Show Coordinates Description"] = "在世界地圖和小地圖上的滑鼠提示中顯示座標"
	ns.L["Map Pin Selections"] = "地圖圖示選擇"
	ns.L["Left"] = "左"
	ns.L["Right"] = "右"
	ns.L["Notes"] = "簡介"
	ns.L["MinimapMenu"] = "打開該介面的快捷方式可以通過原生暴雪小地圖外掛程式"
		    .." 功能表，它就在原生暴雪日曆圖示的下方。 只需點擊滑鼠\n\n"
	ns.L["ChatCommands"] = "還支援輸入命令打開方式，輸入。 "
	ns.L["ShowPanel"] = " - 顯示設置介面\n"
	ns.L["TryMinimapMenu"] = "也可以在暴雪原生外掛程式收納功能表打開（小地圖日曆圖示下方）"

	ns.L["Blue"] = "藍"
	ns.L["Brown"] = "棕色的"
	ns.L["Cyan"] = "青色"
	ns.L["Dark Blue"] = "深藍色"
	ns.L["Gold"] = "金子"
	ns.L["Green"] = "綠色"
	ns.L["Grey"] = "灰色"
	ns.L["Light Blue"] = "淺藍色"
	ns.L["Light Green"] = "淺綠色"
	ns.L["Magenta"] = "洋紅色"
	ns.L["Orange"] = "橘色"
	ns.L["Pink"] = "粉紅色的"
	ns.L["Purple"] = "紫色"
	ns.L["Red"] = "紅"
	ns.L["Teal"] = "青色"
	ns.L["Turquoise"] = "綠松石"	
	ns.L["White"] = "白色"
	ns.L["Yellow"] = "黃色"

	ns.L["Ring"] = "戒指"
	ns.L["Cross"] = "叉"
	ns.L["Diamond"] = "钻石"
	ns.L["Frost"] = "霜"
	ns.L["Cogwheel"] = "齒輪"
	ns.L["Mana Orb"] = "法力球"
	ns.L["Phasing"] = "同步"
	ns.L["Raptor egg"] = "迅猛龍蛋"
	ns.L["Stars"] = "星星"
	ns.L["Screw"] = "擰"

else
	ns.L["Try again"] = "Try again. Server no response"
	ns.L["ZidormiWrongPhase"] = "Your map is looking at the wrong time in the zone's history. If you are presently "
		.."in the zone then you must first speak to Zidormi"
	ns.L["ChatCommands"] = "Chat command shortcuts are also supported. "
	ns.L["ShowPanel"] = " - Show this panel\n"
	ns.L["TryMinimapMenu"] = "Try the Minimap AddOn Menu (below the Calendar)"

	ns.L["Grey"] = ( ( ns.locale == "enUS" ) and "Gray" or "Grey" )

	ns.L["Show Coordinates Description"] = "Display coordinates in tooltips on the world map and the mini map"
	ns.L["MinimapMenu"] = "A shortcut to open this panel is via the Minimap AddOn menu, which is immediately below the "
		.."Calendar icon. Just click your mouse\n\n"
end

ns.iconStandard = "0 = " ..ns.L[ "Don't show" ] .."\n1 = " ..ns.L[ "White" ] .."\n2 = " ..ns.L[ "Purple" ] .."\n3 = "
				..ns.L[ "Red" ] .."\n4 = " ..ns.L[ "Yellow" ] .."\n5 = " ..ns.L[ "Green" ] .."\n6 = " ..ns.L[ "Grey" ]
				.."\n7 = " ..ns.L[ "Mana Orb" ] .."\n8 = " ..ns.L[ "Phasing" ] .."\n9 = " ..ns.L[ "Raptor egg" ]
				.."\n10 = " ..ns.L[ "Stars" ]
