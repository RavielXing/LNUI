
local type = type
local pairs = pairs
local ipairs = ipairs

local addonName, addon = ...
_G["LiteBuff"] = addon
addon.version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version")

addon.DEFAULTS = {
	layout = {
		growh = true,            
		gap = 4,                 
		spacing = 4,             
		scale = 80,              
		anchor = { "BOTTOM", 600, 150 }, 
	},
	behavior = {
		lock = false,            
	},
	alerts = {
		alertMissing = false,    
		missingLock = true,      
		iconSize = 42,           
		iconSpacing = 52,        
		pos = { x = 300, y = 0 },
	},
	scrollIndex = 1,

	enabledButtons = {
		common = {                              
			CommonRefreshment     = false,      
			TalentSwitch          = false,      
			IntelliMount          = true,       
			CommonFood            = true,       
			LightforgedRune       = true,       
			CommonAlchemyFlask    = true,       
			CommonAlchemyStoneOil = true,       
		},
		WARRIOR     = {                         
			WarriorStances        = false,
			WarriorShouts         = true,
		},
		PALADIN     = {                         
			PaladinBeaconOfLight  = false,
			PaladinBeaconOfLight2 = false,
			PALADINStances        = false,
		},
		HUNTER      = {                         
			HunterTraps           = false,
			HunterPets            = true,
			HUNTERFunction        = true,
		},
		DEATHKNIGHT = {                         
			DeathKnightGhoul      = true,
			DeathKnightHornOfWinter = true,
			DeathKnightPresences  = true,
		},
		DRUID       = {                         
			DruidShapeShift       = false,
			DruidMarkOfTheWild    = true,
			DRUIDPORTAL           = true,
		},
		MAGE        = {                         
			MageArcaneBrilliance  = true,
			MagePortal            = true,
			MageConjureRefreshment = true,
			MageFunction          = true,
		},
		PRIEST      = {                         
			PriestFortitude       = true,
			ShadowStance          = true,
			PRIESTFunction        = true,
		},
		ROGUE       = {                         
			RoguePoison1          = true,
			RoguePoison2          = true,
		},
		WARLOCK     = {                         
			WarlockPets           = true,
			WarlockHealthstone    = true,
			DemonicCircle         = true,
			WARLOCKCurses         = false,
		},
		MONK        = {                         
			MONKFUNCTION          = true,
			MONKTeleport          = true,
			MONKPORTAL            = true,
			MonkOxStatue          = false,
		},
		SHAMAN      = {                         
			SHAMANTotems          = false,
			ShamanBuff            = false,
			WaterWalk             = false,
			ShamanShields1        = true,
			SHAMANWeapon          = true,
		},
		EVOKER      = { EvokerBuff           = true },  
		DEMONHUNTER = { DEMOHUNTERFunction   = false }, 
	},
}

addon.TUNING = {
	iconSize       = 45,   
	eventThrottle  = 0.2,  
	textRefresh    = 0.5,  
	auraScanMax    = 40,   
	spellCacheMax  = 500,  
	scaleMin       = 20,   
	scaleMax       = 300,  
}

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

function addon:IsButtonEnabled(key)
	local saved = self:LoadData("enabledb", key)
	if saved ~= nil then
		return saved and true or false
	end
	return self:GetDefaultEnabled()[key] ~= false
end

function addon:IsButtonDisabled(key)
	return not self:IsButtonEnabled(key)
end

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