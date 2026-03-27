local addonName, privateTable = ...
-- lua throws except if no locale provided. 
local replaceTable = {
		["enUS"]=true,
		["enGB"]=true,
		["koKR"]=true,
		["esES"]=true,
		["esMX"]=true,
		["zhTW"]=true,
		["ptBR"]=true,
		["zhCN"]=true }
		
if (replaceTable[GetLocale()])  then
privateTable.L = setmetatable({
	["global settings"]="全局设置",
	["reset"]="设置已重置。",
	["usage1"]="'on'/'off' 启用或禁用插件",
	["usage2"]="'all'/'list' 处理所有任务或仅处理列表中的任务",
	["usage3"]="'loot' 不完成有奖励列表的任务，或完成并选择最贵奖励",
	["enabled"]="启用",
	["disabled"]="禁用",
	["debug"]="调试",
	["all"]="准备处理每个任务",
	["list"]="仅处理日常任务",
	["dontlootfalse"]="拾取最贵奖励",
	["dontloottrue"]="不完成有奖励的任务",
	["resetbutton"]="重置",
	
	["questTypeLabel"] = "要处理的任务",
	["questTypeAll"] = "所有任务",
    ["questTypeList"] = "日常任务",
    ["questTypeExceptDaily"] = "除日常外",
    ["TrivialQuests"]="接受'灰色'任务",
	["ShareQuestsLabel"] = "任务自动共享",
    ["CompleteOnly"] = "仅交任务",

	["lootTypeLabel"]="有奖励的任务",
	["lootTypeFalse"]="不交任务",
	["lootTypeGreed"]="拾取最贵奖励",
	["lootTypeNeed"]="按参数拾取",
	
	["tournamentLabel"]="银色锦标赛",
	["tournamentWrit"]="冠军的文书", -- 46114
	["tournamentPurse"]="冠军的钱包",  -- 45724
	
	["DarkmoonTeleLabel"]="暗月：传送至大炮",
	["ToDarkmoonLabel"]="暗月：传送至岛屿",
	["DarkmoonFaireTeleport"]="传送专家弗兹鲁布",
	["DarkmoonAutoLabel"]="暗月：开始游戏！",
	["Darkmoon Island"]="暗月岛",
	["Darkmoon Faire Mystic Mage"]="暗月马戏团神秘法师",
	
	["ReviveBattlePetLabel"]="治疗战斗宠物",
	["ReviveBattlePetQ"]="我想治疗和复活我的战斗宠物。",
	["ReviveBattlePetA"]="需要收取少量物资费用。",
	
	["DismissKyrianStewardLabel"]="解散格里恩管家。",
	["CovenantSwapGossipCompletion"]="完成盟约切换对话",
	["The Jade Forest"]="翡翠林",
    ["Scared Pandaren Cub"]="受惊的熊猫人幼崽",
	
	["rewardtext"]="打印任务完成文本",
	["questlevel"]="显示任务等级",
	["watchlevel"]="显示追踪任务等级",
	["autoequip"]="装备获得的奖励",
	["togglekey"]="启用/禁用按键",
	
	['Jewelry']="珠宝",
	["rewardlootoptions"]="奖励拾取规则",
	['greedifnothing']="未找到时贪婪",
	["multiplefound"]="找到多个候选奖励。"..ERR_QUEST_MUST_CHOOSE,
	["nosuitablefound"]="未找到合适的奖励。"..ERR_QUEST_MUST_CHOOSE,
	["gogreedy"]="未找到合适的奖励，选择价值最高的。",
	["rewardlag"]=BUTTON_LAG_LOOT_TOOLTIP.. '。'..ERR_QUEST_MUST_CHOOSE,
	["stopitemfound"]="奖励中有%s。请自行选择并装备物品。",
	["relictoggle"]="禁用圣物奖励自动拾取",
	["artifactpowertoggle"]="禁用神器能量奖励自动拾取",
	["ivechosen"]="我已为您选择了第一个选项。",
	["ivechosenfive"]="我已为您选择了第五个选项。",
	["norewardsettings"]="未找到奖励偏好。自动装备已禁用。",
	["ignorenpc"]="忽略此NPC",
	["cantstopignore"]="无法停止忽略此NPC",
	},
	{__index = function(table, index) return index end})
	
privateTable.L.quests = {
-- Steamwheedle Cartel
['Making Amends']={item="符文布", amount=40, currency=false},
['War at Sea']={item="魔纹布", amount=40, currency=false},
['Traitor to the Bloodsail']={item="丝绸", amount=40, currency=false},
['Mending Old Wounds']={item="亚麻布", amount=40, currency=false},
-- AV both fractions
['Empty Stables']={donotaccept=true},
-- Alliance AV Quests
['Crystal Cluster']={donotaccept=true},
['Ivus the Forest Lord']={donotaccept=true},
["Call of Air - Ichman's Fleet"]={donotaccept=true},
["Call of Air - Slidore's Fleet"]={donotaccept=true},
["Call of Air - Vipore's Fleet"]={donotaccept=true},
['Armor Scraps']={donotaccept=true},
['More Armor Scraps']={donotaccept=true},
['Ram Riding Harnesses']={donotaccept=true},
-- Horde AV Quests
['A Gallon of Blood']={donotaccept=true},
['Lokholar the Ice Lord']={donotaccept=true},
["Call of Air - Guse's Fleet"]={donotaccept=true},
["Call of Air - Jeztor's Fleet"]={donotaccept=true},
["Call of Air - Mulverick's Fleet"]={donotaccept=true},
['Enemy Booty']={donotaccept=true},
['More Booty!']={donotaccept=true},
['Ram Hide Harnesses']={donotaccept=true},
-- Timbermaw Quests
['Feathers for Grazle']={item="枯木怪禽羽毛", amount=5, currency=false},
['Feathers for Nafien']={item="枯木怪禽羽毛", amount=5, currency=false},
['More Beads for Salfa']={item="冬泉灵魂珠串", amount=5, currency=false},
-- Cenarion
['Encrypted Twilight Texts']={item="加密的暮光文本", amount=10, currency=false},
['Still Believing']={item="加密的暮光文本", amount=10, currency=false},
-- Thorium Brotherhood
['Favor Amongst the Brotherhood, Blood of the Mountain']={item="山岭之血", amount=1, currency=false},
['Favor Amongst the Brotherhood, Core Leather']={item="熔核皮革", amount=2, currency=false},
['Favor Amongst the Brotherhood, Dark Iron Ore']={item="黑铁矿石", amount=10, currency=false},
['Favor Amongst the Brotherhood, Fiery Core']={item="火焰之心", amount=1, currency=false},
['Favor Amongst the Brotherhood, Lava Core']={item="熔岩之心", amount=1, currency=false},
['Gaining Acceptance']={item="黑铁残渣", amount=4, currency=false},
['Gaining Even More Acceptance']={item="黑铁残渣", amount=100, currency=false},

-- Fiona's Caravan
["Argus' Journal"]={donotaccept=true},
["Beezil's Cog"]={donotaccept=true},
["Fiona's Lucky Charm"]={donotaccept=true},
["Gidwin's Weapon Oil"]={donotaccept=true},
["Pamela's Doll"]={donotaccept=true},
["Rimblat's Stone"]={donotaccept=true},
["Tarenar's Talisman"]={donotaccept=true},
["Vex'tul's Armbands"]={donotaccept=true},

--[[Burning Crusade]]--
--Lower City
["More Feathers"]={item="鸦人之羽", amount=30, currency=false},
--Aldor
["More Marks of Kil'jaeden"]={item="基尔加丹印记", amount=10, currency=false},
["More Marks of Sargeras"]={item="萨格拉斯印记", amount=10, currency=false},
["Fel Armaments"]={item="邪能装备", amount=10, currency=false},
["Single Mark of Kil'jaeden"]={item="基尔加丹印记", amount=1, currency=false},
["Single Mark of Sargeras"]={item="萨格拉斯印记", amount=1, currency=false},
["More Venom Sacs"]={item="惧喉毒囊", amount=8, currency=false},
--Scryer
["More Firewing Signets"]={item="火翼徽记", amount=10, currency=false},
["More Sunfury Signets"]={item="日怒徽记", amount=10, currency=false},
["Arcane Tomes"]={item="奥术宝典", amount=1, currency=false},
["Single Firewing Signet"]={item="火翼徽记", amount=1, currency=false},
["Single Sunfury Signet"]={item="日怒徽记", amount=1, currency=false},
["More Basilisk Eyes"]={item="暗潮蜥蜴之眼", amount=8, currency=false},
--Skettis
["More Shadow Dust"]={item="暗影尘", amount=6, currency=false},
--SporeGar
["Bring Me Another Shrubbery!"]={item="血红色木槿", amount=5, currency=false},
["More Fertile Spores"]={item="肥沃孢子", amount=6, currency=false},
["More Glowcaps"]={item="荧光之菇", amount=10, currency=false},
["More Spore Sacs"]={item="成熟孢子囊", amount=10, currency=false},
["More Tendrils!"]={item="沼泽领主卷须", amount=6, currency=false},
-- Halaa
["Oshu'gun Crystal Powder"]={item="奥舒冈水晶尘样本", amount=10, currency=false},

["Hodir's Tribute"]={item="奥杜尔圣物", amount=10, currency=false},
["Remember Everfrost!"]={item="永冻碎片", amount=1, currency=false},
["Additional Armaments"]={item=416, amount=125, currency=true},
["Calling the Ancients"]={item=416, amount=125, currency=true},
["Filling the Moonwell"]={item=416, amount=125, currency=true},
["Into the Fire"]={donotaccept=true},
["The Forlorn Spire"]={donotaccept=true},
["Fun for the Little Ones"] = {item=393, amount=15, currency=true},
--MoP
["Seeds of Fear"]={item="琥珀碎片", amount=5, currency=false},
["A Dish for Jogu"]={item="炒胡萝卜", amount=5, currency=false},

["A Dish for Ella"]={item="虾饺", amount=5, currency=false},
["Valley Stir Fry"]={item="山谷煎炒", amount=5, currency=false},
["A Dish for Farmer Fung"]={item="野雉肉排", amount=5, currency=false},
["A Dish for Fish"]={item="双鱼宴", amount=5, currency=false},
["Swirling Mist Soup"]={item="旋雾汤", amount=5, currency=false},
["A Dish for Haohan"]={item="炭烤虎排", amount=5, currency=false},
["A Dish for Old Hillpaw"]={item="炖龟肉", amount=5, currency=false},
["A Dish for Sho"]={item="永恒之花鱼", amount=5, currency=false},
["A Dish for Tina"]={item="火灵三文鱼", amount=5, currency=false},
["Replenishing the Pantry"]={item="食品包裹", amount=1, currency=false},
--MOP timeless Island
['Great Turtle Meat']={item="大块龟肉", amount=1, currency=false},
['Heavy Yak Flank']={item="牦牛肋排", amount=1, currency=false},
['Meaty Crane Leg']={item="鹤腿肉", amount=1, currency=false},
['Pristine Firestorm Egg']={item="原始火风暴之蛋", amount=1, currency=false},
['Thick Tiger Haunch']={item="厚实虎腿肉", amount=1, currency=false},

}

privateTable.L.ignoreList = {
--MOP Tillers
["A Marsh Lily for"]="",
["A Lovely Apple for"]="",
["A Jade Cat for"]="",
["A Blue Feather for"]="",
["A Ruby Shard for"]="",
["Supplies Needed: Starlight Roses"]="",
["City of Light"]="",
}
end