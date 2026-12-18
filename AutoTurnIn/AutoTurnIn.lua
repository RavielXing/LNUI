local addonName, ptable = ...
local L, C = ptable.L, ptable.CONST
local Q_DAILY, Q_EXCEPTDAILY = 2, 3
local questNPCName = nil
AutoTurnIn = LibStub("AceAddon-3.0"):NewAddon("AutoTurnIn", "AceEvent-3.0", "AceConsole-3.0")

function AutoTurnIn:SecureCall(func, ...)

	if type(func) ~= "function" then
		return
	end

	if securecall then
		return securecall(func, ...)
	end

	return func(...)
end

local function IsSecretFlag(value)
	return issecretvalue and issecretvalue(value)
end

function AutoTurnIn:IsAuraSecretPhase()

	if C_Secrets and C_Secrets.ShouldAurasBeSecret then
		local ok, shouldBeSecret = pcall(C_Secrets.ShouldAurasBeSecret)

		if ok and not IsSecretFlag(shouldBeSecret) then
			return shouldBeSecret and true or false
		end
	end

	return false
end

function AutoTurnIn:ShouldHoldTrackerWork()
	return InCombatLockdown() or self:IsAuraSecretPhase()
end

-- 暴雪 #882（WoWUIBugs）：Blizzard_MawBuffs 的 ShouldShowMawBuffs() 在 secret 光环期间
-- 无保护地调用 GetAuraDataByIndex("player", 1, "MAW")，只要 ScenarioObjectiveTracker:LayoutContents()
-- 的执行带任何插件污染就直接抛错，并让整条追踪器排版中断（任务进度卡住）。
-- 本插件天生无法避免成为污染源：securecall 只保证“被调函数不把污染回传给调用方”，
-- 从插件（tainted）里 securecall(AcceptQuest / GetQuestReward / ...) 时，暴雪任务 UI
-- 仍然在污染上下文里执行，它顺手写到的追踪器几何/脏标记就会被标成 AutoTurnIn。
-- 之前用插件闭包顶替 ShouldShowMawBuffs 兜底，这条做法本身就是新的污染源：
-- 追踪器排版一旦调到它，整段排版（含全局 UIWidget 容器池）都被标成 AutoTurnIn，
-- 被污染的容器之后被地图 AreaPOI 工具提示复用时，就会在
-- Blizzard_UIWidgetTemplateTextWithState.lua:35 对 secret 的 textHeight 做算术炸掉。
-- 所以这里不再替换暴雪全局，只保留“自己在 secret 光环期间不碰追踪器”的约束。
AutoTurnIn.ldb, AutoTurnIn.allowed = nil, nil
AutoTurnIn.funcList = {[1] = function() return false end, [2]=IsAltKeyDown, [3]=IsControlKeyDown, [4]=IsShiftKeyDown}
AutoTurnIn.autoEquipList={}
AutoTurnIn.questCache={}
AutoTurnIn.knownGossips={}
AutoTurnIn.ERRORVALUE = nil
AutoTurnIn.IgnoreButton = {["quest"] = nil, ["gossip"] = nil}
AutoTurnIn.defer = {
	questLog = false,
	watch = false,
	ignore = {["quest"] = false, ["gossip"] = false},
	cinematic = false,
	movieId = nil,
	acceptQuest = false,
	completeQuest = false,
	getQuestRewardIndex = nil,
}
local db
local defaults = CopyTable(ptable.defaults)

local function makeWeaponToggle(index, _order)
	return {
		type = "toggle",
		name = C.weapon[index],
		arg = ("weapon;".. C.weapon[index]),
		order = _order,
	}
end

local function createToggle(_name, _arg, _order)
	return {
		type = "toggle",
		name = _name,
		arg = _arg,
		order = _order,
	}
end

local options = {
	type = "group",
	name = "AutoTurnIn",
	desc = C_AddOns.GetAddOnMetadata(addonName, "Notes-" .. GetLocale()) or C_AddOns.GetAddOnMetadata(addonName, "Notes"),
	args = {
		enabled = {
			type = "toggle",
			name = L["enabled"].." (version "..C_AddOns.GetAddOnMetadata(addonName, "Version") .. ")",
			desc = L["usage1"],
			order = 1,
			width  = 1.5,
			get = function(_) return db.enabled end,
			set = function(_, v)
				db.enabled = v
				AutoTurnIn:SetEnabled(v)
			end,

			disabled = false,
		},
		debug = {
			type = "toggle",
			name = L["debug"],
			arg = "debug",
			width  = "double",
			order = 2,
			hidden = function() return not db.admin end,
			get = function(_) return db.debug end,
			set = function(_, v) db.debug = v end,
		},
		ignored_npcs = {
			type = "group",
			name = "已忽略的 NPC",
			desc = "在 NPC 界面勾过“忽略这个 NPC”的对象都会记在这里，可以逐条移除或一次清空；标着“内置”的是插件自带的默认忽略项，不能移除。",
			order = 90,
			args = {
				clearall = {
					type = "execute",
					name = "清空全部自定义忽略",
					desc = "只清除自己在 NPC 界面里勾选的记录，内置默认项保留。",
					order = 1,
					width = "double",
					confirm = true,
					func = function()
						AutoTurnIn:ClearIgnoredNPCs()
					end,
				},
			},
		},
		overall_settings = {
			type = "group",
			name = L["global settings"],
			order = 10,
			disabled = function() return not db.enabled end,
			get = function(info) return db[info.arg] end,
			set = function(info, v) db[info.arg] = v end,
			args = {
				q_title = {
					type = "header",
					name = L["General Settings"],
					order = 1
				},
				QuestDropDown = {
					type = "select",
					style  = "dropdown",
					name = L["questTypeLabel"],
					values =  {[1] = L["questTypeAll"], [2]=L["questTypeList"],[3]=L["questTypeExceptDaily"]},
					arg = "all",
					width  = "double",
					order = 10,
				},
				trivial = {
					type = "toggle",
					name = L["TrivialQuests"],
					arg = "trivial",
					width  = "double",
					order = 20,
				},
				completeonly = {
					type = "toggle",
					name = L["CompleteOnly"],
					arg = "completeonly",
					width  = "double",
					order = 30,
				},
				ToggleKeyDropDown = {
					type = "select",
					style  = "dropdown",
					name = L["togglekey"],
					values = {[1]=NONE_KEY, [2]=ALT_KEY, [3]=CTRL_KEY, [4]=SHIFT_KEY},
					arg = "togglekey",
					width  = "double",
					order = 40,
				},
				reward_title = {
					type = "header",
					name = L["Rewards"],
					order = 45
				},
				LootDropDown = {
					type = "select",
					style  = "dropdown",
					name = L["lootTypeLabel"],
					values = {[1]=L["lootTypeFalse"], [2]=L["lootTypeGreed"], [3]=L["lootTypeNeed"]},
					arg = "lootreward",
					width  = "double",
					order = 50,
				},
				rewardtext = {
					type = "toggle",
					name = L["rewardtext"],
					arg = "showrewardtext",
					width  = "full",
					order = 60,
				},
				autoequip = {
					type = "toggle",
					name = L["autoequip"],
					arg = "autoequip",
					order = 70,
				},
				TournamentDropDown = {
					type = "select",
					style  = "dropdown",
					name = L["tournamentLabel"],
					values = {[1]=L["tournamentWrit"], [2]=L["tournamentPurse"]},
					arg = "tournament",
					width  = "double",
					order = 80,
				},
				gossip_opts = {
					type = "group",
					name = L["Gossips"],
					desc = L["Gossip options"],
					order = 100,
					args = {
						darkmoon_title = {
							type = "header",
							name = L["Darkmoon"],
							order = 1
						},
						todarkmoon = {
							type = "toggle",
							name = L["ToDarkmoonLabel"],
							arg = "todarkmoon",
							width  = "full",
							order = 140,
						},
						darkmoonteleport = {
							type = "toggle",
							name = L["DarkmoonTeleLabel"],
							arg = "darkmoonteleport",
							width  = "full",
							order = 150,
						},
						darkmoonautostart = {
							type = "toggle",
							name = L["DarkmoonAutoLabel"],
							arg = "darkmoonautostart",
							width  = "full",
							order = 160,
						},
						batllepets_title = {
							type = "header",
							name = L["Battle pets"],
							order = 165
						},
						reviveBattlePet = {
							type = "toggle",
							name = L["ReviveBattlePetLabel"],
							arg = "reviveBattlePet",
							width  = "full",
							order = 170,
						},
						shadowlands_title = {
							type = "header",
							name = L["Shadowlands"],
							order = 175
						},
						dismisskyriansteward = {
							type = "toggle",
							name = L["DismissKyrianStewardLabel"],
							arg = "dismisskyriansteward",
							width  = "full",
							order = 180,
						},
						covenantswapgossipcompletion = {
							type = "toggle",
							name = L["CovenantSwapGossipCompletion"],
							arg = "covenantswapgossipcompletion",
							width  = "full",
							order = 190,
						},
					}
				},
				ui_opts = {
					type = "group",
					name = L["UI addons"],
					desc = L["UI tweaks"],
					order = 120,
					args = {
						questlevel = {
							type = "toggle",
							name = L["questlevel"],
							arg = "questlevel",
							width  = "full",
							order = 10,
							set = function(info, v) db[info.arg] = v; AutoTurnIn:QuestLevelHooks() end,
						},
						watchlevel = {
							type = "toggle",
							name = L["watchlevel"],
							desc = L["Show quest levels beside the objective tracker using separate labels."],
							arg = "watchlevel",
							width  = "full",
							order = 20,
							set = function(info, v) db[info.arg] = v; AutoTurnIn:QuestLevelHooks() end,
						},
						questshare = {
							type = "toggle",
							name = L["ShareQuestsLabel"],
							arg = "questshare",
							width  = "full",
							order = 30,
						},
						skip_cinematics = {
							type = "select",
							name = L["Skip cinematics"],
							values = {[1]=L["Do not skip"], [2]=L["Skip in instances only"], [3]=L["Skip everywhere"]},
							width  = "full",
							arg = "skip_cinematics",
							order = 60,
						},
						skip_movies = {
							type = "select",
							name = L["Skip movies"],
							values = {[1]=L["Do not skip"], [2]=L["Skip in instances only"], [3]=L["Skip everywhere"]},
							width  = "full",
							arg = "skip_movies",
							order = 60,
						},
						map_coords = {
							type = "toggle",
							name = L["Display player coordinates on world map"],
							arg = "map_coords",
							width  = "full",
							get = function(info) return db[info.arg] end,
							set = function(info, v) AutoTurnIn:SwitchMapCoords(v); db[info.arg] = v end,
							order = 70,
						},
						minimap_coords = {
							type = "toggle",
							name = L["Display player coordinates under minimap"],
							arg = "minimap_coords",
							width  = "full",
							get = function(info) return db[info.arg] end,
							set = function(info, v) AutoTurnIn:SwitchMiniMapCoords(v); db[info.arg] = v end,
							order = 80,
						},
					}
				},
				relic_opts = {
					type = "group",
					name = L["Relic/Artifact"],
					order = 130,
					args = {
						relictoggle = {
							type = "toggle",
							name = L["relictoggle"],
							arg = "relictoggle",
							width  = "full",
							order = 130,
						},
						artifactpowertoggle = {
							type = "toggle",
							name = L["artifactpowertoggle"],
							arg = "artifactpowertoggle",
							width  = "full",
							order = 140,
						}
					}
				},
				rewards = {
					type = "group",
					name = L["Rewards"],
					desc = L["rewardlootoptions"],
					order = 2000,
					hidden  = function() return db.lootreward~=3 end,
					get = function(info) local t,st = strsplit(";", info.arg) local v = db[t][st] return v == nil and false or v end,
					set = function(info, v) local t,st = strsplit(";", info.arg) db[t][st] = (v or nil) end,
					args = {
						greedifnothing = {
							type = "toggle",
							name = L["greedifnothing"],
							get = function(info) return db.greedifnothingfound end,
							set = function(info,val) db.greedifnothingfound = val end,
							order = 10,
						},
						weapon_title = {
							type = "header",
							name = C.WEAPONLABEL,
							order = 20
						},
						wp1 = makeWeaponToggle(0, 30),
						wp2 = makeWeaponToggle(1, 31),
						wp3 = makeWeaponToggle(4, 32),
						wp4 = makeWeaponToggle(5, 33),
						wp7 = makeWeaponToggle(7, 34),
						wp6 = makeWeaponToggle(8, 35),
						wp5 = makeWeaponToggle(6, 36),
						wp8 = makeWeaponToggle(9, 37),
						wp10 = makeWeaponToggle(10, 39),
						wp11 = makeWeaponToggle(15, 40),
						wp13 = createToggle(string.format("%s, %s, %s", C.weapon[2], C.weapon[3], C.weapon[18]), "weapon;Ranged", 42),
						armor_title = {
							type = "header",
							name = C.ARMORLABEL,
							order = 50
						},
						armor_reward = {
							type = "select",
							style  = "dropdown",
							name = "",
							values =  {[-1] = NONE_KEY, [1]=C.armor[1], [2]=C.armor[2], [3]=C.armor[3], [4]=C.armor[4]},
							get = function() return db["armorType"] end,
							set = function(_, v) db["armorType"] = v end,
							width  = "double",
							order = 60,
						},
						armor7 = createToggle(C.armor[6], "armor;SHIELD", 61),
						armor8 = createToggle(L['Jewelry'], "armor;Jewelry", 62),
						armor9 = createToggle(INVTYPE_HOLDABLE, "armor;HOLDABLE", 63),
						armor10 = createToggle(INVTYPE_CLOAK, "armor;CLOAK", 64),
						stat_title = {
							type = "header",
							name = STAT_CATEGORY_ATTRIBUTES,
							order = 70
						},
						stat1 = createToggle(SPELL_STAT1_NAME, "stat;ITEM_MOD_STRENGTH_SHORT", 71),
						stat2 = createToggle(SPELL_STAT2_NAME, "stat;ITEM_MOD_AGILITY_SHORT", 72),
						stat3 = createToggle(SPELL_STAT4_NAME, "stat;ITEM_MOD_INTELLECT_SHORT", 73),
						sec_stat_title = {
							type = "header",
							name = STAT_CATEGORY_ENHANCEMENTS,
							order = 80
						},
						secstat1 = createToggle(ITEM_MOD_CRIT_RATING_SHORT, "secondary;ITEM_MOD_CRIT_RATING_SHORT", 81),
						secstat2 = createToggle(ITEM_MOD_CR_LIFESTEAL_SHORT, "secondary;ITEM_MOD_CR_LIFESTEAL_SHORT", 82),
						secstat3 = createToggle(ITEM_MOD_HASTE_RATING_SHORT, "secondary;ITEM_MOD_HASTE_RATING_SHORT", 83),
						secstat4 = createToggle(ITEM_MOD_CR_MULTISTRIKE_SHORT, "secondary;ITEM_MOD_CR_MULTISTRIKE_SHORT", 84),
						secstat5 = createToggle(ITEM_MOD_MASTERY_RATING_SHORT, "secondary;ITEM_MOD_MASTERY_RATING_SHORT", 85),
						secstat6 = createToggle(ITEM_MOD_VERSATILITY, "secondary;ITEM_MOD_VERSATILITY", 86),
						secstat7 = createToggle(ITEM_MOD_SPELL_POWER_SHORT, "secondary;ITEM_MOD_SPELL_POWER_SHORT", 85),
					},
				},
			}
		},
	},
}

-- 已忽略 NPC 名单：自定义的在前面（可移除），内置的排后面（只读展示）
local function GetIgnoredNPCEntries()
	local list, seen = {}, {}

	if db and db.IGNORED_NPC then
		for guid, name in pairs(db.IGNORED_NPC) do
			seen[guid] = true
			list[#list + 1] = {guid = guid, name = tostring(name or guid), builtin = false}
		end
	end

	for guid, name in pairs(ptable.defaults.profile.IGNORED_NPC) do
		if not seen[guid] then
			list[#list + 1] = {guid = guid, name = tostring(name), builtin = true}
		end
	end

	table.sort(list, function(a, b)
		if a.builtin ~= b.builtin then
			return b.builtin
		end

		return a.name < b.name
	end)

	return list
end

function AutoTurnIn:RebuildIgnoreList()
	local group = options.args and options.args.ignored_npcs

	if not group or not group.args then
		return
	end

	local args = group.args

	for key in pairs(args) do
		if key ~= "clearall" then
			args[key] = nil
		end
	end

	local entries = GetIgnoredNPCEntries()
	local custom, builtin = 0, 0

	for _, entry in ipairs(entries) do
		if entry.builtin then
			builtin = builtin + 1
		else
			custom = custom + 1
		end
	end

	args.count = {
		type = "description",
		name = ("|cffffffff自定义忽略：%d 个|r    |cff808080内置默认：%d 个|r"):format(custom, builtin),
		order = 2,
		width = "full",
	}

	for index, entry in ipairs(entries) do
		if entry.builtin then
			args["npc" .. index] = {
				type = "description",
				name = ("|cff808080%s  (%s，内置)|r"):format(entry.name, entry.guid),
				order = 100 + index,
				width = "full",
			}
		else
			args["npc" .. index] = {
				type = "execute",
				name = ("移除  |cffffffff%s|r  |cff808080(%s)|r"):format(entry.name, entry.guid),
				order = 100 + index,
				width = "full",
				func = function()
					AutoTurnIn:SetNPCIgnored(entry.guid, false)
				end,
			}
		end
	end

	if custom == 0 then
		args.empty = {
			type = "description",
			name = "当前没有自定义忽略的 NPC。",
			order = 3,
			width = "full",
		}
	end

	local registry = LibStub("AceConfigRegistry-3.0", true)

	if registry then
		-- 延后一帧刷新：点“移除”时按钮本身正在回调里，立刻重绘会把控件删掉
		C_Timer.After(0, function()
			registry:NotifyChange("AutoTurnIn")
		end)
	end
end

-- 忽略名单的唯一写入口：勾选框、/au ignore、列表页移除都走这里，保证列表页同步
function AutoTurnIn:SetNPCIgnored(guid, ignored, npcName)
	if not guid then
		return false
	end

	if not db.IGNORED_NPC then
		db.IGNORED_NPC = {}
	end

	if ignored then
		db.IGNORED_NPC[guid] = npcName or db.IGNORED_NPC[guid] or guid
	else
		db.IGNORED_NPC[guid] = nil
	end

	self:RebuildIgnoreList()

	return true
end

function AutoTurnIn:ClearIgnoredNPCs()
	local removed = 0

	if db and db.IGNORED_NPC then
		for guid in pairs(db.IGNORED_NPC) do
			db.IGNORED_NPC[guid] = nil
			removed = removed + 1
		end
	end

	self:RebuildIgnoreList()
	self:Print(("已清空 %d 条自定义忽略记录（内置默认项保留）"):format(removed))
end

function AutoTurnIn:OnInitialize()
	self.db = LibStub("AceDB-3.0"):New("AutoTurnInDB", defaults)
	self.db.RegisterCallback(self, "OnProfileChanged", "OnProfileChanged")
	self.db.RegisterCallback(self, "OnProfileCopied", "OnProfileChanged")
	self.db.RegisterCallback(self, "OnProfileReset", "OnProfileChanged")
	db = self.db.profile
	LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("AutoTurnIn", options)
	_, self.optionCategory =  LibStub("AceConfigDialog-3.0"):AddToBlizOptions("AutoTurnIn", "AutoTurnIn")
	options.args.profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
	self:RebuildIgnoreList()
	self:RegisterChatCommand("au", "ShowOptions")
	self:LibDataStructure()
	self:CinematickHooks()
	self:QuestLevelHooks()
end

function AutoTurnIn:OnProfileChanged(event, database, newProfileKey)
	db = database.profile
	self:RebuildIgnoreList()
end

function AutoTurnIn:SetEnabled(enabled)
	db.enabled = not not enabled

	if self.ldb then
		self.ldb.text = (db.enabled) and '|cff00ff00on|r' or '|cffff0000off|r'
	end

	if (db.enabled) then
		self:SwitchMapCoords(db.enabled and db.map_coords)
		self:SwitchMiniMapCoords(db.enabled and db.minimap_coords)
		self:RegisterForEvents()
	else
		self:UnregisterAllEvents()
	end
end

function AutoTurnIn:OnEnable()
	self:SetEnabled(db.enabled)
end

function AutoTurnIn:OnDisable()
	db.enabled = false
	self:SetEnabled(db.enabled)
end

function AutoTurnIn:RegisterForEvents()
	self:RegisterEvent("QUEST_GREETING")
	self:RegisterEvent("GOSSIP_SHOW")
	self:RegisterEvent("QUEST_DETAIL")
	self:RegisterEvent("QUEST_PROGRESS")
	self:RegisterEvent("QUEST_COMPLETE")
	self:RegisterEvent("QUEST_LOG_UPDATE")
	self:RegisterEvent("QUEST_ACCEPTED")

	if db.reviveBattlePet then
		self:RegisterEvent("GOSSIP_CONFIRM")
	end

	self:RegisterGossipOptionClicker()
end

function AutoTurnIn:RegisterGossipOptionClicker()

	local function __getGossipId(index)
		local option = C_GossipInfo.GetOptions()[index]

		return option and option.gossipOptionID or -1
	end

	local gossipFunc1 = function()
		AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, __getGossipId(1))
	end

	local gossipFunc2 = function()

		if (C_GossipInfo.GetNumOptions and C_GossipInfo.GetNumOptions() == 2) then
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, __getGossipId(1))
		end
	end

	local gossipFunc3 = function()
		local optionID = __getGossipId(1)

		if (db.todarkmoon and optionID ~= -1 and GetRealZoneText() ~= L["Darkmoon Island"] and C_GossipInfo.GetNumAvailableQuests() == 0) then
			AutoTurnIn:Print(L["Teleporting to "] .. L["Darkmoon Island"])
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, optionID, "", true)
		end
	end

	local gossipFunc4 = function()
		local optionID = __getGossipId(1)

		if db.darkmoonteleport and optionID ~= -1 then
			AutoTurnIn:Print(L["Teleporting to cannon"])
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, optionID, "", true)
		end
	end

	local gossipFunc5 = function()

		if db.dismisskyriansteward then
			AutoTurnIn:Print(L["ivechosenfive"])
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, __getGossipId(5))
		end
	end

	local gossipFunc6 = function()

		if db.covenantswapgossipcompletion then
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, __getGossipId(1))
			AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, __getGossipId(1))

			if StaticPopup1Button1 then
				AutoTurnIn:SecureCall(StaticPopup1Button1.Click, StaticPopup1Button1)
			end
		end
	end

	AutoTurnIn.knownGossips = {
		["171787"]=gossipFunc6,
		["171795"]=gossipFunc6,
		["171589"]=gossipFunc6,
		["171821"]=gossipFunc6,
		["93188"]=gossipFunc1,
		["96782"]=gossipFunc1,
		["97004"]=gossipFunc1,
		["55267"]=gossipFunc1,
		["79815"]=gossipFunc2,
		["77377"]=gossipFunc2,
		["54334"]=gossipFunc3,
		["55382"]=gossipFunc3,
		["57850"]=gossipFunc4,
		["166663"]=gossipFunc5,
		["20142"]=gossipFunc1,
		["42391"]=gossipFunc1,
		["42384"]=gossipFunc1,
		["42383"]=gossipFunc1,
	}
end

function AutoTurnIn:QUEST_LOG_UPDATE()

	if ( C_QuestLog.GetNumQuestLogEntries() > 0 ) then
		for index=1, C_QuestLog.GetNumQuestLogEntries() do
			local questInfo = C_QuestLog.GetInfo(index)

			if (questInfo and not questInfo.isHeader and self:_isDaily(questInfo)) then
				self.questCache[questInfo.title] = true
			end
		end

		self:UnregisterEvent("QUEST_LOG_UPDATE")
	end
end

function AutoTurnIn:_isDaily(questInfo)
	return questInfo and
	(questInfo.frequency == Enum.QuestFrequency.Daily or
		questInfo.frequency == Enum.QuestFrequency.Weekly or
		questInfo.repeatable)
end

function AutoTurnIn:isAppropriateQuest(questname, byCache)
    local daily

    if byCache then
        daily = (not not self.questCache[questname])
    else
    	local questID = GetQuestID()
    	local qn = questname or (questID and QuestCache:Get(questID).title or "");
        daily = QuestIsDaily() or QuestIsWeekly() or (not not self.questCache[qn])
    end

    return self:_isAppropriate(daily)
end

function AutoTurnIn:_isAppropriate(daily)

    if daily then
        return (db.all ~= Q_EXCEPTDAILY)
    else
        return (db.all ~= Q_DAILY)
    end
end

function AutoTurnIn:CacheAsDaily(questname)
	self.questCache[questname] = true
end

function AutoTurnIn:IsIgnoredQuest(quest, questId)

	local function startsWith(str,template)
		return (string.len(str) >= string.len(template)) and (string.sub(str,1,string.len(template))==template)
	end

	if db.IGNORED_QUEST[questId] then return true end

	for q in pairs(L.ignoreList) do
		if (startsWith(quest, q)) then
			return true
		end
	end

	return false
end

function AutoTurnIn:GetItemAmount(isCurrency, item)
	local amount = isCurrency and C_CurrencyInfo.GetCurrencyInfo(item).quantity or GetItemCount(item, nil, true)

	return amount and amount or 0
end

function AutoTurnIn:AllowedToHandle(forcecheck)

	if ( InCombatLockdown() ) then
		return false
	end

	if ( self.allowed == nil or forcecheck ) then
		local IsModifiedClick = not not self.funcList[db.togglekey]()
		self.allowed = (not not db.enabled) ~= (IsModifiedClick)
	end

	return self.allowed and (not AutoTurnIn:IsIgnoredNPC())
end

function AutoTurnIn:QUEST_GREETING()

	if (not self:AllowedToHandle(true)) then
		return
	end

	for index=1, GetNumActiveQuests() do
		local quest, isComplete = GetActiveTitle(index)

		if isComplete and (self:isAppropriateQuest(quest, true)) then
			self:SecureCall(SelectActiveQuest, index)
		end
	end

    if not db.completeonly then
        for index=1, GetNumAvailableQuests() do
            local isTrivial, isDaily, isRepeatable, isIgnored = GetAvailableQuestInfo(index)
			if (isIgnored) then return end
            local triviaAndAllowedOrNotTrivia = (not isTrivial) or db.trivial
            local title = GetAvailableTitle(index)
            local quest = L.quests[title]
            local notBlackListed = not (quest and (quest.donotaccept or AutoTurnIn:IsIgnoredQuest(title, nil)))
			if (type(isDaily) == "number" and isDaily ~= 0) then isDaily = true else isDaily = false end

            if isDaily then
                self:CacheAsDaily(GetAvailableTitle(index))
            end

            if (triviaAndAllowedOrNotTrivia and notBlackListed and self:_isAppropriate(isDaily)) then
                if quest and quest.amount then
                    if self:GetItemAmount(quest.currency, quest.item) >= quest.amount then
                        self:SecureCall(SelectAvailableQuest, index)
                    end
                else
                    self:SecureCall(SelectAvailableQuest, index)
                end
            end
        end
    end
end

function AutoTurnIn:VarArgForActiveQuests(gossipInfos)

	for _, questInfo in ipairs(gossipInfos) do
		if (questInfo.isComplete) then
			local questname = questInfo.title

			if self:isAppropriateQuest(questname, true) then
				local quest = L.quests[questname]

				if quest and quest.amount then
					if self:GetItemAmount(quest.currency, quest.item) >= quest.amount then
						self:SecureCall(C_GossipInfo.SelectActiveQuest, questInfo.questID)
						self.DarkmoonAllowToProceed = false
					end
				else
					self:SecureCall(C_GossipInfo.SelectActiveQuest, questInfo.questID)
					self.DarkmoonAllowToProceed = false
				end
			end
		end
	end
end

function AutoTurnIn:VarArgForAvailableQuests(gossipInfos)

	for i,questInfo in ipairs(gossipInfos) do
		local triviaAndAllowedOrNotTrivial = (not questInfo.isTrivial) or db.trivial
		local quest = L.quests[questInfo.title]
		local notBlackListed = not (quest and (quest.donotaccept or AutoTurnIn:IsIgnoredQuest(questInfo.title, questInfo.questID)))
		local isDaily = self:_isDaily(questInfo)

		if isDaily then
			self:CacheAsDaily(questInfo.title)
		end

		if (triviaAndAllowedOrNotTrivial and notBlackListed and self:_isAppropriate(isDaily)) then
			if quest and quest.amount then
				if self:GetItemAmount(quest.currency, quest.item) >= quest.amount then
					self:SecureCall(C_GossipInfo.SelectAvailableQuest, questInfo.questID)
				end
			else
				self:SecureCall(C_GossipInfo.SelectAvailableQuest, questInfo.questID)
			end
		end
	end
end

function AutoTurnIn:GetNPCGUID()
	local a = UnitGUID("npc")
	if issecretvalue and issecretvalue(a) then return nil end
	if not a then return nil end
	local success, guid = pcall(string.match, a, "^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")

	if success and guid then
		return guid
	end

	return nil
end

function AutoTurnIn:isDarkmoonAndAllowed(questCount)
	return (self.DarkmoonAllowToProceed and questCount) and
			db.darkmoonautostart and
			(GetZoneText() == L["Darkmoon Island"])
end

function AutoTurnIn:GOSSIP_CONFIRM(event, _, message, cost)

	if message == L["ReviveBattlePetA"] and cost == 1000 then
		local dialog = StaticPopup_FindVisible("GOSSIP_CONFIRM")

		if dialog then
			self:SecureCall(StaticPopup_OnClick, dialog, 1)
		end
	end
end

function AutoTurnIn:GOSSIP_SHOW()
	self:DebugPrint("GOSSIP_SHOW")

	if (not self:AllowedToHandle(true)) then
		return
	end

	self.DarkmoonAllowToProceed = true
	local questCount = C_GossipInfo.GetNumActiveQuests() > 0
	self:VarArgForActiveQuests(C_GossipInfo.GetActiveQuests())

    if not db.completeonly then
	    self:VarArgForAvailableQuests(C_GossipInfo.GetAvailableQuests())
	end

	if self:isDarkmoonAndAllowed(questCount) then
		local options = C_GossipInfo.GetOptions()

		for _, gossipInfo in ipairs(options) do
			if gossipInfo.gossipOptionID and gossipInfo.name and gossipInfo.name:lower():find("|cff0008e8(", 1, true) then
				return self:SecureCall(C_GossipInfo.SelectOption, gossipInfo.gossipOptionID)
			end
		end
	end

	self:HandleGossip()
end

local trivialNoText = {}

function AutoTurnIn:QUEST_DETAIL()

	if (QuestIsDaily() or QuestIsWeekly()) then
		self:CacheAsDaily(GetTitleText())
	end

	if QuestGetAutoAccept() then
		self:SecureCall(CloseQuest)
	else
		if self:AllowedToHandle() and self:isAppropriateQuest() and (not db.completeonly) then
			if (not C_QuestLog.IsQuestTrivial(GetQuestID()) or db.trivial) then
				self:SecureCall(QuestInfoDescriptionText.SetAlphaGradient, QuestInfoDescriptionText, 0, 5000)
				self:SecureCall(QuestInfoDescriptionText.SetAlpha, QuestInfoDescriptionText, 1)
				self:SecureCall(AcceptQuest)

				return
			end
		end

		if db.questlevel then
			local qid = GetQuestID()
			local level

			if not IsSecretFlag(qid) then
				level = C_QuestLog.GetQuestDifficultyLevel(qid)
			end

			if not IsSecretFlag(level) and type(level) == "number" and level > 0 then
				local text = QuestInfoTitleHeader:GetText()

				if text and not IsSecretFlag(text) then
					local levelFormat = "[%d] %s"
					local isTrivial = C_QuestLog.IsQuestTrivial(qid)

					if not IsSecretFlag(isTrivial) and isTrivial then
						text = TRIVIAL_QUEST_DISPLAY:format(text)
					end

					self:SecureCall(QuestInfoTitleHeader.SetText, QuestInfoTitleHeader, levelFormat:format(level, text))
				else
					if not trivialNoText[qid] then
						trivialNoText[qid] = true
						self:Print("[AutoTurnIn] " .. L["Quest has nil title [%s]. Could you please report it to AutoTurnIn author?"]:format(qid))
					end
				end
			end
		end
	end
end

function AutoTurnIn:QUEST_ACCEPTED(event, index)

	if db.questshare and C_QuestLog.IsPushableQuest(index) and GetNumGroupMembers() >= 1 then
		self:SecureCall(C_QuestLog.SetSelectedQuest, index)
		self:SecureCall(QuestLogPushQuest)
	end
end

function AutoTurnIn:QUEST_PROGRESS()

    if  (self:AllowedToHandle() and IsQuestCompletable() and (self:isAppropriateQuest() or self:IsWantedQuest(GetQuestID()))) then
		self:SecureCall(CompleteQuest)
    end
end

function AutoTurnIn:HandleGossip()
	local guid = AutoTurnIn:GetNPCGUID()
	local func = AutoTurnIn.knownGossips[guid]

	if func then
		func()
	else
		if db.reviveBattlePet then
			local options = C_GossipInfo.GetOptions()

			for _, gossipInfo in ipairs(options) do
				if gossipInfo.name == L["ReviveBattlePetQ"] then
					return AutoTurnIn:SecureCall(C_GossipInfo.SelectOption, gossipInfo.gossipOptionID)
				end
			end
		end
	end
end

function AutoTurnIn:IsJewelryAndRequired(equipSlot)
	return db.armor['Jewelry'] and (C.JEWELRY[equipSlot])
end

AutoTurnIn.delayFrame = CreateFrame('Frame')
AutoTurnIn.delayFrame:Hide()
AutoTurnIn.delayFrame:SetScript('OnUpdate', function()

	if not next(AutoTurnIn.autoEquipList) then
		AutoTurnIn:DebugPrint("AutoEquip has no registered items to equip")
		AutoTurnIn.delayFrame:Hide()

		return
	end

	if (InCombatLockdown()) then
		return
	end

	if (time() < AutoTurnIn.delayFrame.delay) then
		return
	end

	for bag=0, NUM_BAG_SLOTS do
		for slot=1, ContainerFrame_GetContainerNumSlots(bag), 1 do
			local link = C_Container.GetContainerItemLink (bag, slot)

			if ( link ) then
				local name = C_Item.GetItemInfo(link)

				if ( name and AutoTurnIn.autoEquipList[name] ) then
					AutoTurnIn:Print(L["equipping reward"], link)
					AutoTurnIn:SecureCall(C_Item.EquipItemByName, name, AutoTurnIn.autoEquipList[name])
					AutoTurnIn.autoEquipList[name]=nil
				end
			end
		end
	end
end)

function AutoTurnIn:ItemLevel(itemLink)

	if (not itemLink) then
		return 0
	end

	local invQuality, invLevel = select(3, C_Item.GetItemInfo(itemLink))

	return (invQuality == 7) and math.huge or invLevel
end

function AutoTurnIn:swapEquip(itemLink)
	local name = C_Item.GetItemInfo(itemLink)

	if (self.autoEquipList[name]) then
		self.delayFrame.delay = time() + 2
		self.delayFrame:Show()
	end
end

function AutoTurnIn:TurnInQuest(rewardIndex)

	if (db.showrewardtext) then
		self:Print((UnitName("target") and UnitName("target") or '')..'\n', GetRewardText())
	end

	if (self.forceGreed) then
		if  (GetNumQuestChoices() > 1) then
			self:Print(L["gogreedy"])
		end
	else
		if db.autoequip then
			local itemLink1 = GetQuestItemLink("choice", (GetNumQuestChoices() == 1) and 1 or rewardIndex)
			local itemLink2 = GetNumQuestRewards() > 0 and GetQuestItemLink("reward", 1) or nil

			if (not not itemLink1 and (not not itemLink2)) then
				local lootLevel1, _, _, _, _, equipSlot1 = select(4, C_Item.GetItemInfo(itemLink1))
				local lootLevel2, _, _, _, _, equipSlot2 = select(4, C_Item.GetItemInfo(itemLink2))

				if (equipSlot1 == equipSlot2) then
					if lootLevel1 > lootLevel2 then
						itemLink2 = nil
					else
						itemLink1 = nil
					end
				end
			end

			if (not not itemLink1) then
				local name = C_Item.GetItemInfo(itemLink1)

				if (self.autoEquipList[name] or (not not self:isSuitableItem(itemLink1))) then
					self:DebugPrint("register item for Auto-Equip", itemLink1)
					self:swapEquip(itemLink1)
				end
			end

			if (not not itemLink2 and not not self:isSuitableItem(itemLink2)) then
				self:swapEquip(itemLink2)
			end
		end
	end

	if (db.debug) then
		local link = GetQuestItemLink("choice", rewardIndex)

		if (link) then
			self:DebugPrint("Looting item: ", link)
		elseif (GetNumQuestChoices() == 0) then
			self:DebugPrint("turning quest in, no choice required")
		end
    else
		self:SecureCall(GetQuestReward, rewardIndex)
	end
end

function AutoTurnIn:LootMostExpensive()
	local index, money = 0, 0;
	self:DebugPrint("looting most expensive")

	for i=1, GetNumQuestChoices() do
		local link = GetQuestItemLink("choice", i)

		if ( link == nil ) then
			return
		end

		local m = select(11, C_Item.GetItemInfo(link))

		if m > money then
			money = m
			index = i
		end
	end

	if money > 0 then
		self.forceGreed = true
		self:TurnInQuest(index)
	end
end

AutoTurnIn.found, AutoTurnIn.stattable = {}, {}

function AutoTurnIn:CompleteQuestLootingNeeded()
	wipe(self.found)

	for i=1, GetNumQuestChoices() do
		local checkResult = AutoTurnIn:isSuitableItem(GetQuestItemLink("choice", i))

		if checkResult == nil then
		elseif checkResult == false then
			return true
		else
			tinsert(self.found, {index=i, points=checkResult})
		end
	end

	local foundCount = #self.found

	if foundCount > 1 then
		table.sort(self.found, function(a,b) return a.points > b.points end)

		if (self.found[1].points == self.found[2].points) then
			self:Print(L["multiplefound"])

			for _, reward in pairs(self.found) do
				if reward.points ~= self.found[1].points then break end
				self:Print(GetQuestItemLink("choice", reward.index))
			end
		else
			self:TurnInQuest(self.found[1].index)
		end
	elseif(foundCount == 1) then
		self:TurnInQuest(self.found[1].index)
	elseif  ( foundCount == 0 and GetNumQuestChoices() > 0 ) and ( not db.greedifnothingfound ) then
		self:Print(L["nosuitablefound"])
	end

	return ( foundCount ~= 0 )
end

function AutoTurnIn:isSuitableItem(link)

	if ( link == nil ) then
		self:Print(L["rewardlag"])

		return false
	end

	local name, _, _, _, _, class, subclass, _, invType = C_Item.GetItemInfo(link)
	local lootLevel = C_Item.GetDetailedItemLevelInfo(link)

	if (invType == "") then
		return nil
	end

	if  ( 'INVTYPE_TRINKET' == invType )then
		self:Print(L["stopitemfound"]:format(_G[invType]))

		return false
	end

	local SettingsExists = (class == C.WEAPONLABEL and next(db.weapon) or next(db.armor)) or next(db.stat)

	if (not SettingsExists) then
		self:Print(L["norewardsettings"])

		return nil
	end

	local points, lvl = self:itemPoints(link)

	if (points > 0) then
		local slot = C.SLOTS[invType]

		if (slot) then
			local firstSlot = GetInventorySlotInfo(slot[1])
			local invLink = GetInventoryItemLink("player", firstSlot)

			if invLink == nil then
				if slot[1] == "SecondaryHandSlot" then
					local mainHandLink = GetInventoryItemLink("player", GetInventorySlotInfo("MainHandSlot"))
					local mainHandType = select(9, C_Item.GetItemInfo(mainHandLink))

					if mainHandType == "INVTYPE_2HWEAPON" then
						self:DebugPrint(link, "can not be equipped over", mainHandLink)

						return nil
					end
				end

				self:DebugPrint(link, "can be equipped to empty slot")

				if db.autoequip then
					self.autoEquipList[name] = firstSlot
				end

				return points
			end

			local eqLevel = self:ItemLevel(invLink)
			local invPoints = self:itemPoints(invLink)
			local equipInvType = select(9, C_Item.GetItemInfo(invLink))

			if (invType == equipInvType and #slot > 1) then
				local secondSlot = GetInventorySlotInfo(slot[2])
				invLink = GetInventoryItemLink("player", secondSlot)

				if invLink == nil then
					self:DebugPrint(link, "can be equipped to empty slot")

					if db.autoequip then
						self.autoEquipList[name] = secondSlot
					end

					return points
				else
					local eq2Level = self:ItemLevel(invLink)
					local inv2Points = self:itemPoints(invLink)

					if inv2Points < invPoints then
						firstSlot = secondSlot
						eqLevel = eq2Level
						invPoints = inv2Points
					end
				end
			end

			self:DebugPrint( link, "level points:", lootLevel, invLink, "level points:", eqLevel)

			if (points >= invPoints and lootLevel >= eqLevel) then
				self:DebugPrint("New", link, "is better then ", invLink, ". Equipping!")

				if db.autoequip then
					self.autoEquipList[name] = firstSlot
				end

				return points
			else
				self:DebugPrint("New", link, "is worse than ", invLink, ". Skipping!")

				return nil
			end
		end

		return points
	end

	return nil
end

function AutoTurnIn:itemPoints(link)
	local points = 0

	if (link == nil) then
		return points
	end

	local subclass, _, invType, _, _, classId, subclassId = select(7, C_Item.GetItemInfo(link))

	if (invType == "") then
		return points
	end

	local info = {}
	tinsert(info, "Item: " .. link)
	local OkByType = false

	if classId == Enum.ItemClass.Weapon then
		OkByType = (not next(db.weapon)) or (db.weapon[subclass] or (invType == INVTYPE_RANGED or invType == INVTYPE_RANGEDRIGHT))
	else
		OkByType = ( not next(db.armor) )
		    or ( db.armor[subclass]
			or ( classId == Enum.ItemClass.Armor and db.armorType == subclassId)
			or db.armor[invType] or self:IsJewelryAndRequired(invType) )
	end

	tinsert(info, "Type: " .. subclass .. ((not not OkByType) and " => YES" or " => NO"))

	if OkByType then
		points = 1000
		local OkByStat = not next(db.stat)
		local OkBySecondary = not next(db.secondary)

		if (not (OkByStat and OkBySecondary)) then
			wipe(self.stattable)

			for k, v in pairs(C_Item.GetItemStats(link)) do
				self.stattable[k] = v
			end

			for stat, value in pairs(self.stattable) do
				if (db.stat[stat]) then
					points = points + (5 * value)
					tinsert(info, "Stat: " .. _G[stat] .. " => YES")
				end

				if (db.secondary[stat]) then
					points = points + value
					tinsert(info, _G[stat])
				end
			end
		end
	end

	tinsert(info, "Points: " .. points)
	self:DebugPrint(table.concat(info, ", "))

	return points
end

function AutoTurnIn:QUEST_COMPLETE()

	if not self:AllowedToHandle() then
		return
	end

    if self:isAppropriateQuest() then
		local numOptions = GetNumQuestChoices()

		if numOptions > 1 then
			local function getItemId(link)
				return link and link:match("|Hitem:(%d+):") or self.ERRORVALUE
			end

			local itemID = getItemId(GetQuestItemLink("choice", 1))

			if (not itemID) then
				return
			end

			if (itemID == "46114" or itemID == "45724") then
				self:TurnInQuest(db.tournament)

				return
			end

			if (db.relictoggle or db.artifactpowertoggle) then
				for i=1, numOptions do
					local link = GetQuestItemLink("choice", i)
					local itemID = getItemId(link)

					if not itemID then
						return
					end

					if (db.artifactpowertoggle and C_Item.IsArtifactPowerItem(itemID)) then
						self:Print(L["You chose not to complete quests with Artifact Powers among rewards"], link)

						return
					end

					if (db.relictoggle and C_ItemSocketInfo.IsArtifactRelicItem(itemID)) then
						self:Print(L["You chose not to complete quests with Artifact relics among rewards"], link)

						return
					end
				end
			end

			if (db.lootreward > 1) then
				self.forceGreed = false

				if (db.lootreward == 3) then
					self.forceGreed = ( not self:CompleteQuestLootingNeeded() ) and db.greedifnothingfound
				end

				if (db.lootreward == 2 or self.forceGreed) then
					self:LootMostExpensive()
				end
			end
		else
			self:TurnInQuest(1)
		end
    end
end

function AutoTurnIn:IsIgnoredNPC()
	local guid = AutoTurnIn:GetNPCGUID()

	return (db.IGNORED_NPC and db.IGNORED_NPC[guid])
		or ptable.defaults.profile.IGNORED_NPC[guid]
end

function AutoTurnIn:IsDefaultIgnoredNPC()
	return ptable.defaults.profile.IGNORED_NPC[AutoTurnIn:GetNPCGUID()]
end

local hintTooltip

local function CreateHintTooltip()
	-- 不自绘背景和字体：直接套游戏自带的 GameTooltip 模板，边框/底色/字号都跟着暴雪走
	local tip = CreateFrame("GameTooltip", "AutoTurnInHintTooltip", UIParent, "GameTooltipTemplate")
	tip:SetFrameStrata("TOOLTIP")
	tip:SetClampedToScreen(true)
	-- 字号小一号：模板默认 12 号，这里换成 GameFontHighlightSmall，框也跟着变矮
	for i = 1, 12 do
		local left = _G["AutoTurnInHintTooltipTextLeft" .. i]
		local right = _G["AutoTurnInHintTooltipTextRight" .. i]
		if left then left:SetFontObject(GameFontHighlightSmall) end
		if right then right:SetFontObject(GameFontHighlightSmall) end
	end

	tip:Hide()

	return tip
end

hintTooltip = CreateHintTooltip()

function AutoTurnIn:ShowHintTooltip(owner, text, anchor)

	if not owner or not text then
		return
	end

	if not hintTooltip then
		hintTooltip = CreateHintTooltip()
	end

	hintTooltip:SetOwner(owner, (anchor == "BELOW") and "ANCHOR_BOTTOMRIGHT" or "ANCHOR_RIGHT")
	hintTooltip:SetText(text)
	hintTooltip:Show()
end

function AutoTurnIn:HideHintTooltip()

	if hintTooltip then
		hintTooltip:Hide()
	end
end

-- 忽略NPC复选框：显示/隐藏改由任务事件驱动，轮询只做兜底，避免框体显隐读成 secret 时复选框永远不出现
local IGNORE_BUTTON_STRATA = "DIALOG"
local IGNORE_BUTTON_LEVEL = 500

local function CreateIgnoreButton(frameKey, parentFrame)
	local name = "NPCIgnoreButton" .. frameKey
	-- 直接挂在对应的对话框下面：框体一消失，复选框随父框体自动隐藏，
	-- 不再依赖 GOSSIP_CLOSED/QUEST_FINISHED 或 IsShown 这些可能读成 secret 的信号
	local button = CreateFrame("CheckButton", name, parentFrame or UIParent,
							  ptable.interface10 and "UICheckButtonTemplate" or "OptionsCheckButtonTemplate")
	local text = _G[name .. "Text"]

	if not text then
		-- 模板自带的文字子框一旦改名或不存在，就自己建一个，避免标签整块丢失
		text = button:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		text:SetPoint("LEFT", button, "RIGHT", 2, 0)
		text:SetJustifyH("LEFT")
	end

	text:SetText(((GetLocale() == "zhCN" and "自动交接: ") or "自動交接: ") .. L["ignorenpc"])

	-- 层序仍要单独抬高：新版任务框体的底图和子框体层级更高，不抬会被埋在底下看不见
	button:SetFrameStrata(IGNORE_BUTTON_STRATA)
	button:SetFrameLevel(IGNORE_BUTTON_LEVEL)
	button:SetClampedToScreen(true)
	button:Hide()

	button:SetScript("OnHide", function()
		AutoTurnIn:HideHintTooltip()
	end)

	button:SetScript("OnClick", function(self)
		local guid = AutoTurnIn:GetNPCGUID()

		if not guid then
			AutoTurnIn:Print("|cffff4040AutoTurnIn|r 读不到当前 NPC 的 ID，本次忽略未生效")
			self:SetChecked(not not AutoTurnIn:IsIgnoredNPC())

			return
		end

		if self:GetChecked() then
			AutoTurnIn:SetNPCIgnored(guid, true, questNPCName)
		else
			AutoTurnIn:SetNPCIgnored(guid, false)
		end
	end)

	return button
end

function AutoTurnIn:ShowIgnoreButton(frame)
	local GlobalFrame

	if (frame == "quest") then
		GlobalFrame = QuestFrame
	elseif (frame == "gossip") then
		GlobalFrame = GossipFrame
	end

	if GlobalFrame == nil then
		return
	end

	local npcName = UnitName("npc")

	if not npcName or (issecretvalue and issecretvalue(npcName)) then
		npcName = UnitName("target")
	end

	if npcName and issecretvalue and issecretvalue(npcName) then
		npcName = nil
	end

	questNPCName = npcName

	local IgnoreButton = self.IgnoreButton[frame]

	if (not IgnoreButton) then
		IgnoreButton = CreateIgnoreButton(frame, GlobalFrame)
		self.IgnoreButton[frame] = IgnoreButton
	end

	-- 父框体跟随对话框：万一早期版本建的按钮还挂在 UIParent 上，这里纠正一次
	if IgnoreButton:GetParent() ~= GlobalFrame then
		IgnoreButton:SetParent(GlobalFrame)
	end

	IgnoreButton:ClearAllPoints()
	IgnoreButton:SetPoint("TOPLEFT", GlobalFrame, "TOPLEFT", 55, -18)
	IgnoreButton:SetFrameStrata(IGNORE_BUTTON_STRATA)
	IgnoreButton:SetFrameLevel(IGNORE_BUTTON_LEVEL)
	IgnoreButton:SetChecked(not not AutoTurnIn:IsIgnoredNPC())
	IgnoreButton:Show()

	if (AutoTurnIn:IsDefaultIgnoredNPC()) then
		IgnoreButton:Disable()
		IgnoreButton:EnableMouse(true)
		IgnoreButton:SetScript("OnEnter", function(btn)
			AutoTurnIn:ShowHintTooltip(btn, L["cantstopignore"])
		end)

		IgnoreButton:SetScript("OnLeave", function()
			AutoTurnIn:HideHintTooltip()
		end)

		AutoTurnIn:ShowHintTooltip(IgnoreButton, L["cantstopignore"])
	else
		IgnoreButton:Enable()
		IgnoreButton:SetScript("OnEnter", nil)
		IgnoreButton:SetScript("OnLeave", nil)
		AutoTurnIn:HideHintTooltip()
	end
end

function AutoTurnIn:HideIgnoreButton(frame)
	local button = self.IgnoreButton[frame]

	if button then
		button:Hide()
	end
end

function AutoTurnIn:IsWantedQuest(questId)
       return not not ptable.defaults.profile.WANTED_QUESTS[questId]
end

local function IsSecretValue(value)
	return issecretvalue and issecretvalue(value)
end

local function IsFrameShown(frame)

	if not frame then
		return nil
	end

	local shown = frame:IsShown()

	if IsSecretValue(shown) then
		return nil
	end

	return shown
end

-- 关掉对话框的统一出口：复选框挂在 UIParent 上，不会跟着 QuestFrame/GossipFrame 自动隐藏，
-- 事件、框体 OnHide、轮询三条路径都从这里收，任何一条漏掉都不会把“忽略这个 NPC”留在屏幕上
local questFrameShown, gossipFrameShown

local function HideIgnoreForFrame(frameKey)
	AutoTurnIn.allowed = nil
	AutoTurnIn:HideIgnoreButton(frameKey)
	AutoTurnIn:HideHintTooltip()

	if frameKey == "quest" then
		questFrameShown = false
	else
		gossipFrameShown = false
	end
end

-- 事件驱动：任务详情/对话界面一打开就把复选框贴上去，显隐读成 secret 时也能正常出现
local ignoreEventWatcher = CreateFrame("Frame")
ignoreEventWatcher:RegisterEvent("QUEST_GREETING")
ignoreEventWatcher:RegisterEvent("QUEST_DETAIL")
ignoreEventWatcher:RegisterEvent("QUEST_PROGRESS")
ignoreEventWatcher:RegisterEvent("QUEST_COMPLETE")
ignoreEventWatcher:RegisterEvent("GOSSIP_SHOW")
ignoreEventWatcher:RegisterEvent("GOSSIP_CLOSED")
ignoreEventWatcher:RegisterEvent("QUEST_FINISHED")

ignoreEventWatcher:SetScript("OnEvent", function(_, event)

	if event == "GOSSIP_CLOSED" or event == "QUEST_FINISHED" then
		HideIgnoreForFrame("quest")
		HideIgnoreForFrame("gossip")

		return
	end

	if event == "GOSSIP_SHOW" then
		AutoTurnIn:ShowIgnoreButton("gossip")

		return
	end

	AutoTurnIn:ShowIgnoreButton("quest")
end)

-- 框体真隐藏时引擎一定会走 OnHide：哪怕同一刻显隐读成 secret（战斗/受限上下文）或者
-- GOSSIP_CLOSED/QUEST_FINISHED 没送到，这里也能把复选框收掉；随后框体又显示回来
-- （详情→进度这类过渡），OnShow 再把复选框贴回去
local function HookIgnoreFrame(frame, frameKey)

	if not frame then
		return
	end

	frame:HookScript("OnHide", function()
		HideIgnoreForFrame(frameKey)
	end)

	frame:HookScript("OnShow", function()
		if frameKey == "quest" then
			questFrameShown = true
		else
			gossipFrameShown = true
		end

		AutoTurnIn:ShowIgnoreButton(frameKey)
	end)
end

HookIgnoreFrame(QuestFrame, "quest")
HookIgnoreFrame(GossipFrame, "gossip")

-- 轮询只做兜底同步（补漏关框体事件和 OnHide），读不出显隐就改用 NPC 单位判断，不影响事件那条路径
local frameWatcher = CreateFrame("Frame")
local watchElapsed = 0

local function SyncFrameState(frame, frameKey, lastShown)
	local shown = IsFrameShown(frame)

	if shown == nil then
		-- 显隐读成 secret 时退回看 npc 单位：对话框彻底关了，npc 单位也一起没了，
		-- 这时候还留着复选框就是“NPC 关了字还在”的那个偶发情况
		local npcExists = UnitExists("npc")

		if lastShown and not IsSecretValue(npcExists) and not npcExists then
			HideIgnoreForFrame(frameKey)

			return false
		end

		return lastShown
	end

	if shown == lastShown then
		return lastShown
	end

	if shown then
		AutoTurnIn:ShowIgnoreButton(frameKey)
		return shown
	end

	HideIgnoreForFrame(frameKey)

	return shown
end

frameWatcher:SetScript("OnUpdate", function(_, elapsed)
	watchElapsed = watchElapsed + elapsed

	if watchElapsed < 0.2 then
		return
	end

	watchElapsed = 0
	questFrameShown = SyncFrameState(QuestFrame, "quest", questFrameShown)
	gossipFrameShown = SyncFrameState(GossipFrame, "gossip", gossipFrameShown)
end)

function AutoTurnIn:dump(o)
	DevTools_Dump(o, "value");
end

function AutoTurnIn:_dump(o)

   if type(o) == 'table' then
      local s = '{ '

      for k,v in pairs(o) do
         if type(k) ~= 'number' then k = '"'..k..'"' end
         s = s .. '['..k..'] = ' .. self:_dump(v) .. ','
      end

      return s .. '} '
   else
      return tostring(o)
   end
end

function AutoTurnIn:DebugPrint(...)

	if (db.debug) then
		local msg = ""

		for i = 1, select("#", ...) do
			local mbvalue = select(i, ...)
			msg = (i > 1 and (msg .. " ") or msg) .. (mbvalue and mbvalue or "nil")
		end

		self:Print("|cfff23ff4", "DEBUG: ", msg, "|r")
	end
end

function AutoTurnIn:LibDataStructure()

	if not AutoTurnIn.ldb then
		local LDB = LibStub:GetLibrary("LibDataBroker-1.1", true)

		if LDB then
			AutoTurnIn.ldb = LDB:NewDataObject("AutoTurnIn", {
				type = "data source",
				icon = "Interface\\AddOns\\AutoTurnIn\\Icon",
				text =  (AutoTurnIn.db.profile.enabled) and '|cff00ff00on|r' or '|cffff0000off|r',
				label = addonName,
				OnClick = function(clickedframe, button)

					if (button == "LeftButton") then
						AutoTurnIn:ShowOptions("")
					else
						AutoTurnIn:SetEnabled(not db.enabled)
					end
				end,

				OnTooltipShow = function(tooltip)
					-- 部分 LDB 显示条（泰坦面板一类）会把 GameTooltip 本体传进来，
					-- 直接用污染态 AddLine 会把 GameTooltip 标成 AutoTurnIn，之后游戏
					-- 往任意工具提示挂 widgetset 时执行就带污染（AreaPOI 地图提示即如此）。
					AutoTurnIn:SecureCall(tooltip.AddLine, tooltip, addonName .. " quest helper", 1, 1, 1)
					AutoTurnIn:SecureCall(tooltip.AddLine, tooltip, "Left mouse button shows options.")
					AutoTurnIn:SecureCall(tooltip.AddLine, tooltip, "Right mouse button toggle addon on/off.")
				end
			})
		end
	end
end

function AutoTurnIn:ShowOptions(args)
	if InCombatLockdown() then return end
	local arg1 = AutoTurnIn:GetArgs(args, 1)
	local arg2 = AutoTurnIn:GetArgs(args, 2)

	if arg1 == nil or arg1 == "" then
		LibStub("AceConfigDialog-3.0"):Open(self.optionCategory)
	end

	if arg1 == "on" and not db.enabled then
		AutoTurnIn:SetEnabled(true)
		self:Print(arg1)
	end

	if arg1 == "off" and db.enabled then
		AutoTurnIn:SetEnabled(false)
		self:Print(arg1)
	end

	if arg1 == "ignore" then
		-- 备用入口：复选框画不出来时，/au ignore 也能忽略当前对话的 NPC，再输一次取消
		local guid = AutoTurnIn:GetNPCGUID()

		if not guid then
			self:Print("读不到当前 NPC 的 ID，请先和目标对话再执行")

			return
		end

		if db.IGNORED_NPC[guid] then
			AutoTurnIn:SetNPCIgnored(guid, false)
			self:Print("已取消忽略该 NPC")
		else
			local npcName = UnitName("npc")

			if npcName and issecretvalue and issecretvalue(npcName) then
				npcName = nil
			end

			AutoTurnIn:SetNPCIgnored(guid, true, npcName)
			self:Print("已忽略该 NPC：" .. tostring(db.IGNORED_NPC[guid]))
		end
	end

	if arg1 == "replay" then
		if AutoTurnIn.db.skippedMovieId > 0 then
			AutoTurnIn:SecureCall(MovieFrame_PlayMovie, MovieFrame, AutoTurnIn.db.skippedMovieId)
		else
			self:Print(L["Nothing to replay"])
		end
	end
end
