local _, ns = ...

-- Translations specific to my annual events AddOns
-- RWC = Remove When Complete
if ns.locale == "zhCN" then
	ns.L["Achievement"] = "成就"
	ns.L["Dailies"] = "日常"
	ns.L["Daily"] = "日常"
	ns.L["Weeklies"] = "每周"
	ns.L["Weekly"] = "每周"
	ns.L["Guide"] = "指南"
	ns.L["Level"] = "等级"
	ns.L["One Time"] = "一次性"
	ns.L["Quests"] = "任务"
	ns.L["RWCQuestDailies"] = "每日任务：%p 完成后屏蔽显示"
	ns.L["RWCQuestWeeklies"] = "每周任务：%p 完成后屏蔽显示"
	ns.L["RWCQuestOneTime"] = "一次性任务：%p 完成后屏蔽显示"
	ns.L["RWCQuestSeasonal"] = "季节性任务：%p 完成后屏蔽显示"
	ns.L["RWCAchievements"] = "成就：%p 完成后屏蔽显示"
	ns.L["RWCQuestDailiesDesc"] = "今天 %p 完成任务后，地图图标将不会出现"
	ns.L["RWCQuestWeekliesDesc"] = "本周 %p 完成任务后，地图图标将不会出现"
	ns.L["RWCQuestOneTimeDesc"] = "%p 完成任务后，地图图标将不会出现"
	ns.L["RWCQuestSeasonalDesc"] = "当 %p 完成本赛季的任务时，地图图标将不会出现"
	ns.L["RWCAchievementsDesc"] = "当 %p 完成成就时，地图图标将不会出现"
	ns.L["RWCAchievementsDescAcct"] = "当任何角色完成成就时，地图图标将不会出现"
	ns.L["Seasonal"] = "季节性"
	ns.L["Special"] = "特殊的"
	ns.L["Vendors"] = "商人"

elseif ns.locale == "zhTW" then
	ns.L["Achievement"] = "成就"
	ns.L["Dailies"] = "日常"
	ns.L["Daily"] = "日常"
	ns.L["Weeklies"] = "每週"
	ns.L["Weekly"] = "每週"
	ns.L["Guide"] = "指南"
	ns.L["Level"] = "等級"
	ns.L["One Time"] = "一次性"
	ns.L["Quests"] = "任務"
	ns.L["RWCQuestDailies"] = "每日任務：%p 完成後屏蔽顯示"
	ns.L["RWCQuestWeeklies"] = "每週任務：%p 完成後屏蔽顯示"
	ns.L["RWCQuestOneTime"] = "一次任務：%p 完成後屏蔽顯示"
	ns.L["RWCQuestSeasonal"] = "季節性任務：%p 完成後屏蔽顯示"
	ns.L["RWCAchievements"] = "成就：%p 完成後屏蔽顯示"
	ns.L["RWCQuestDailiesDesc"] = "今天 %p 完成任務後，地圖圖示將不會出現"
	ns.L["RWCQuestWeekliesDesc"] = "本週 %p 完成任務後，地圖圖示將不會出現"
	ns.L["RWCQuestOneTimeDesc"] = "%p 完成任務後，地圖圖示將不會出現"
	ns.L["RWCQuestSeasonalDesc"] = "當 %p 完成本賽季的任務時，地圖圖示將不會出現"
	ns.L["RWCAchievementsDesc"] = "當 %p 完成成就時，地圖圖示將不會出現"
	ns.L["RWCAchievementsDescAcct"] = "當任何角色完成成就時，地圖圖示將不會出現"
	ns.L["Seasonal"] = "季節性"
	ns.L["Special"] = "特殊的"
	ns.L["Vendors"] = "商人"

else
	ns.L["RWCQuestDailies"] = "Daily quests: Remove when completed by %p"
	ns.L["RWCQuestWeeklies"] = "Weekly quests: Remove when completed by %p"
	ns.L["RWCQuestOneTime"] = "One Time quests: Remove when completed by %p"
	ns.L["RWCQuestSeasonal"] = "Seasonal quests: Remove when completed by %p"
	ns.L["RWCAchievements"] = "Achievements: Remove when completed by %p"
	ns.L["RWCQuestDailiesDesc"] = "The map pin will not appear when %p has completed the quest today"
	ns.L["RWCQuestWeekliesDesc"] = "The map pin will not appear when %p has completed the quest today"
	ns.L["RWCQuestOneTimeDesc"] = "The map pin will not appear when %p has completed the quest"
	ns.L["RWCQuestSeasonalDesc"] = "The map pin will not appear when %p has completed the quest this season"
	ns.L["RWCAchievementsDesc"] = "The map pin will not appear when %p has completed the achievement"
	ns.L["RWCAchievementsDescAcct"] = "The map pin will not appear when any character has completed the achievement"
end

-- ---------------------------------------------------------------------------------------------------------------------------------

local function SubstitutePlayerOrElseAcct( theType, character )
	return gsub( ns.L[ theType ], "%%p", ( character and ns.name or ns.L[ "Account" ] ) )
end

ns.setIconScale = { type = "range", name = ns.L[ "Map Pin Size" ], desc = ns.L[ "The Map Pin Size" ], min = 1, max = 4,
					step = 0.1, arg = "iconScale", order = 1, }
ns.setIconAlpha = { type = "range", name = ns.L[ "Map Pin Alpha" ], desc = ns.L[ "The alpha transparency of the map pins" ],
					min = 0, max = 1, step = 0.01, arg = "iconAlpha", order = 2, }				
ns.setShowCoords = { name = ns.L[ "Show Coordinates" ], desc = ns.L[ "Show Coordinates Description" ] ..ns.colour.highlight
					.."\n(xx.xx,yy.yy)", type = "toggle", width = "full", arg = "showCoords", order = 3, }			
ns.setRemoveDailies = { name = SubstitutePlayerOrElseAcct( "RWCQuestDailies", true ),
					desc = SubstitutePlayerOrElseAcct( "RWCQuestDailiesDesc", true ),
					type = "toggle", width = "full", arg = "removeDailies", disabled = ns.preAchievements, order = 4, }
ns.setRemoveWeeklies = { name = SubstitutePlayerOrElseAcct( "RWCQuestWeeklies", true ),
					desc = SubstitutePlayerOrElseAcct( "RWCQuestWeekliesDesc", true ),
					type = "toggle", width = "full", arg = "removeWeeklies", disabled = ns.preAchievements, order = 5, }
ns.setRemoveOneTime = { name = SubstitutePlayerOrElseAcct( "RWCQuestOneTime", true ),
					desc = SubstitutePlayerOrElseAcct( "RWCQuestOneTimeDesc", true ),
					type = "toggle", width = "full", arg = "removeOneTime", disabled = ns.preAchievements, order = 6, }
ns.setRemoveSeasonal = { name = SubstitutePlayerOrElseAcct( "RWCQuestSeasonal", true ),
					desc = SubstitutePlayerOrElseAcct( "RWCQuestSeasonalDesc", true ),
					type = "toggle", width = "full", arg = "removeSeasonal", disabled = ns.preAchievements, order = 7, }
ns.setRemoveAchieveChar = { name = SubstitutePlayerOrElseAcct( "RWCAchievements", true ),
					desc = SubstitutePlayerOrElseAcct( "RWCAchievementsDesc", true ),
					type = "toggle", width = "full", arg = "removeAchieveChar", disabled = ns.preAchievements, order = 8, }
ns.setRemoveAchieveAcct = {
					name = SubstitutePlayerOrElseAcct( "RWCAchievements" ),
					desc = SubstitutePlayerOrElseAcct( "RWCAchievementsDescAcct" ),
					type = "toggle", width = "full", arg = "removeAchieveAcct", disabled = ns.preAchievements, order = 9, }
ns.setShowAzeroth = { name = "在艾泽拉斯地图上显示徽章", desc = "艾泽拉斯地图上会有很多徽章",
					type = "toggle", width = "full", arg = "showAzeroth", order = 10, }		

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.MakeSetChatCommands( chatCommands )

	local commandStr = ns.L[ "ChatCommands" ]
	for i, c in ipairs( chatCommands ) do
		commandStr = commandStr ..NORMAL_FONT_COLOR_CODE ..c ..HIGHLIGHT_FONT_COLOR_CODE
		if i < #chatCommands then
			commandStr = commandStr ..", "
		end
	end
	commandStr = commandStr ..ns.L[ "ShowPanel" ]
	return { noteMenu = { type = "description", name = ns.L[ "MinimapMenu" ], order = 50, },
				separator1 = { type = "header", name = "", order = 51, },
				noteChat = { type = "description", name = commandStr, order = 52 }, }
end