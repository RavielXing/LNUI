------------------------------------------------------------
-- Core.lua
--
-- Abin
-- 2011/11/13
--
-- 主体: 命名空间、默认值DEFAULTS与实现常量TUNING、法术书/专精查询包装、按钮开关查询、存档读写与迁移
------------------------------------------------------------

local type = type
local pairs = pairs
local ipairs = ipairs

local addonName, addon = ...
_G["LiteBuff"] = addon
-- 版本号只认toc的## Version, 这里不再另写一份
addon.version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version")

-- 默认值都在这, 改默认只改这一处
-- 面板(CfgLiteBuff/Options)与运行时(Main)都读这里, 别在别处再写一份
addon.DEFAULTS = {
	layout = {
		growh = true,            -- 横向排列(否则竖排)
		gap = 4,                 -- 图标间隔(163UI面板)
		spacing = 4,             -- 按钮间距(原生面板的滑条)
		scale = 80,              -- 百分比, 80=80%
		anchor = { "BOTTOM", 600, 150 }, -- 主框第一次创建时的锚点
	},
	behavior = {
		lock = false,            -- 锁定框体
	},
	alerts = {
		alertMissing = false,    -- 中央缺失Buff提示
		missingLock = true,      -- 锁定提示位置
		iconSize = 42,           -- 提示图标边长
		iconSpacing = 52,        -- 提示图标间距
		pos = { x = 300, y = 0 },-- 提示框默认位置(存档里没位置记录时用)
	},
	-- 滚轮按钮默认选中第几项(存档里没记录时用)
	scrollIndex = 1,

	-- 每个按钮一条: true=默认启用(显示), false=默认不启用, 按职业分组方便改
	-- 只对存档里没记录的按钮生效, 不覆盖用户设置
	-- 按钮各职业都会创建(显不显示由它自己的Requirement决定), 所以这里按职业列全
	-- 用button.key而不是显示标题: 标题随语言变, key与语言无关
	-- 新按钮必须在这里补一条: 没有默认值的设置不算完整, 别漏
	-- 漏了也不会把按钮藏起来: 表里查不到的key按"启用"算, 与改名前"查不到=不禁用"一致
	enabledButtons = {
		common = {                              -- 全职业
			CommonRefreshment     = false,      -- 恢复
			TalentSwitch          = false,      -- 切换天赋
			IntelliMount          = true,       -- 智能坐骑
			CommonFood            = true,       -- 食物
			LightforgedRune       = true,       -- 强化符文
			CommonAlchemyFlask    = true,       -- 合剂
			CommonAlchemyStoneOil = true,       -- 磨刀石与油
		},
		WARRIOR     = {                         -- 姿态/怒吼
			WarriorStances        = false,
			WarriorShouts         = true,
		},
		PALADIN     = {                         -- 圣光道标/信仰道标/姿态
			PaladinBeaconOfLight  = false,
			PaladinBeaconOfLight2 = false,
			PALADINStances        = false,
		},
		HUNTER      = {                         -- 陷阱/宠物/功能技能
			HunterTraps           = false,
			HunterPets            = true,
			HUNTERFunction        = true,
		},
		DEATHKNIGHT = {                         -- 宠物/功能技能/加速技能
			DeathKnightGhoul      = true,
			DeathKnightHornOfWinter = true,
			DeathKnightPresences  = true,
		},
		DRUID       = {                         -- 变形形态/印记/传送
			DruidShapeShift       = false,
			DruidMarkOfTheWild    = true,
			DRUIDPORTAL           = true,
		},
		MAGE        = {                         -- 奥术智慧/传送门/造餐/缓落
			MageArcaneBrilliance  = true,
			MagePortal            = true,
			MageConjureRefreshment = true,
			MageFunction          = true,
		},
		PRIEST      = {                         -- 耐力/暗影形态/漂浮术
			PriestFortitude       = true,
			ShadowStance          = true,
			PRIESTFunction        = true,
		},
		ROGUE       = {                         -- 伤害型/功能型毒药
			RoguePoison1          = true,
			RoguePoison2          = true,
		},
		WARLOCK     = {                         -- 召唤恶魔/治疗石/法阵/诅咒
			WarlockPets           = true,
			WarlockHealthstone    = true,
			DemonicCircle         = true,
			WARLOCKCurses         = false,
		},
		MONK        = {                         -- 功能技能/传送/传送门/雕像
			MONKFUNCTION          = true,
			MONKTeleport          = true,
			MONKPORTAL            = true,
			MonkOxStatue          = false,
		},
		SHAMAN      = {                         -- 图腾/天怒/水上行走/护盾/武器灌魔
			SHAMANTotems          = false,
			ShamanBuff            = false,
			WaterWalk             = false,
			ShamanShields1        = true,
			SHAMANWeapon          = true,
		},
		EVOKER      = { EvokerBuff           = true },  -- 守护巨龙之力
		DEMONHUNTER = { DEMOHUNTERFunction   = false }, -- 禁锢
	},
}

-- 实现常量: 不是用户设置, 不进面板也不进存档; 集中在这里是为了调参时只看一处
-- 改这些会影响刷新节奏/开销, 调之前先量
addon.TUNING = {
	iconSize       = 45,   -- 按钮边长; 10.0之后固定, 不跟设置走(Templates/Main.lua)
	eventThrottle  = 0.2,  -- 主框事件节流: 这段时间内攒下的刷新只跑一遍(秒)
	textRefresh    = 0.5,  -- 按钮剩余时间文字刷新间隔(秒)
	groupTick      = 2,    -- 组队按钮兜底重算间隔(秒): 事件漏了也最多这么久纠正(Templates/Group.lua、GroupAura.lua)
	groupAuraThrottle = 0.5, -- 队友UNIT_AURA触发的组队增益重算, 最短间隔(秒); 40人团事件很密
	auraScanMax    = 40,   -- 逐索引扫光环的上限(暴雪单位最多40个增益)
	spellCacheMax  = 500,  -- 法术名->ID缓存条数上限, 满了淘汰最老的
	scaleMin       = 20,   -- 缩放存档的合法范围(百分比), 越界回落默认;
	scaleMax       = 300,  -- 163UI面板写死0.2~3倍(它加载时插件还不在, 读不到这里), 原生面板滑条只开50~250
}

-- 法术书/专精查询: 照暴雪废弃兼容层原样实现一份私有的, 插件里一律用addon.X, 不直接调同名全局。
-- 那几个全局在Blizzard_DeprecatedSpellBook/Deprecated_SpellBook.lua、
-- Blizzard_DeprecatedSpecialization/Deprecated_Specialization_Standard.lua里定义,
-- 只有CVar loadDeprecationFallbacks开着才存在, 暴雪注明下个资料片删; 关了直接调会attempt to call nil。
-- 只挂addon, 不注册全局: 别的插件还在用那些全局, 不能替它们决定有没有
local C_SpellBook = C_SpellBook
local C_SpecializationInfo = C_SpecializationInfo
local SPELLBANK_PLAYER = Enum.SpellBookSpellBank.Player
local SPELLBANK_PET = Enum.SpellBookSpellBank.Pet

-- 玩家会不会这个法术(含临时获得、不在法术书里的); 只查玩家
function addon.IsPlayerSpell(spellID)
	return C_SpellBook.IsSpellKnown(spellID, SPELLBANK_PLAYER)
end

-- 法术书里有没有(不算覆盖法术); isPet为真查宠物法术书
function addon.IsSpellKnown(spellID, isPet)
	local spellBank = isPet and SPELLBANK_PET or SPELLBANK_PLAYER
	return C_SpellBook.IsSpellInSpellBook(spellID, spellBank, false)
end

-- 专精三个, 兼容层本来就是把C函数原样赋给全局
addon.GetSpecialization = C_SpecializationInfo.GetSpecialization
addon.GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo
addon.GetActiveSpecGroup = C_SpecializationInfo.GetActiveSpecGroup

-- 把按职业分组的默认开关摊平成key -> true/false, 供面板与初始化使用
-- 非本职业的按钮本来就不会创建, 所以这里不需要按职业过滤
-- DEFAULTS加载后不再变, 摊平一次就够; 返回的是共用表, 调用方只读不改
local defaultEnabledFlat
function addon:GetDefaultEnabled()
	if not defaultEnabledFlat then
		defaultEnabledFlat = {}
		for _, group in pairs(self.DEFAULTS.enabledButtons) do
			for key, enabled in pairs(group) do
				defaultEnabledFlat[key] = enabled and true or false
			end
		end
	end
	return defaultEnabledFlat
end

-- 按钮当前启没启用: 存档里有记录听存档, 没记录用默认表(表里没有这个key算启用)
function addon:IsButtonEnabled(key)
	local saved = self:LoadData("enabledb", key)
	if saved ~= nil then
		return saved and true or false
	end
	return self:GetDefaultEnabled()[key] ~= false
end

-- 旧名留给还按"禁用"语义调用的地方, 只是取反, 不再有自己的存档
function addon:IsButtonDisabled(key)
	return not self:IsButtonEnabled(key)
end

-- Data access
local DATA_TABLES = { db = 1, chardb = 1, specdb = 1, enabledb = 1 }
local function GetDataTable(dataType)
	return DATA_TABLES[dataType] and addon[dataType]
end

function addon:LoadData(dataType, key)
	local data = GetDataTable(dataType)
	return data and data[key]
end

function addon:SaveData(dataType, key, value)
	local data = GetDataTable(dataType)
	if data then
		data[key] = value
		return 1
	end
end

-- 按钮开关旧语义是"禁用": 老档disabled逐项取反抄进enabled, 只做一次
-- (enabled表已经在就不再碰, 连跑两次结果不变);
-- 不认识的key(比如已删掉的按钮)照抄不丢; disabled原样留着, 以后不再写,
-- 退回旧版时旧版读到的是迁移那一刻的开关
function addon:MigrateDisabledToEnabled(chardb)
	if type(chardb.enabled) == "table" then
		return
	end
	local enabled = {}
	if type(chardb.disabled) == "table" then
		for key, disabled in pairs(chardb.disabled) do
			enabled[key] = not disabled
		end
	end
	chardb.enabled = enabled
end

-- 163UI的存档里也有一份旧的"禁用"表: 角色自己的configs和每个方案快照u1dbconfigs.
-- 只在"启用"表还没有时补一份取反的; 旧key原样留着, 退回旧版还要读
local function InvertButtonTable(value)
	local out = {}
	for key, disabled in pairs(value) do
		out[key] = not disabled
	end
	return out
end

local function MigrateConfigTable(configs)
	if type(configs) ~= "table" then
		return
	end
	local oldKey
	for key in pairs(configs) do
		if type(key) == "string" and key:lower() == "litebuff/disabled" then
			oldKey = key
			break
		end
	end
	if not oldKey then
		return
	end

	local newKey = (oldKey:gsub("disabled$", "enabled"))
	if type(configs[newKey]) == "table" then
		return
	end
	local old = configs[oldKey]
	if type(old) == "table" then
		configs[newKey] = InvertButtonTable(old)
	end
end

function addon:Migrate163UI()
	if type(U1DB) ~= "table" then
		return
	end
	MigrateConfigTable(U1DB.configs)

	local profiles = type(U1DBG) == "table" and U1DBG.profiles
	if type(profiles) ~= "table" then
		return
	end
	for _, list in pairs(profiles) do
		if type(list) == "table" then
			for _, profile in ipairs(list) do
				if type(profile) == "table" then
					MigrateConfigTable(profile.u1dbconfigs)
				end
			end
		end
	end
end