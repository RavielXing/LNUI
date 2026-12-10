local C_UnitAuras = C_UnitAuras
local C_Map = C_Map
local ipairs = ipairs
local tinsert = tinsert
local unpack = unpack
local strfind = strfind or string.find
local LIBNAME = "Pre80API"
local VERSION = 1.08
local lib = _G[LIBNAME]
if lib and lib.version >= VERSION then return end

if not lib then
	lib = {}
end

_G[LIBNAME] = lib
_G["Pre80API"] = lib
lib.version = VERSION

local function AuraDataToReturns(data)

	if not data then
		return
	end

	return data.name, nil, data.icon, data.applications, data.dispelType,
		data.duration, data.expirationTime, data.sourceUnit,
		data.isStealable, data.nameplateShowPersonal, data.spellId, data.canApplyAura,
		data.isBossAura, data.castByPlayer, data.nameplateShowAll, data.timeMod,
		data.isFromPlayerOrPlayerPet, data.isFromAreaEffect
end

local function NormalizeFilter(filter, impliedType)

	if impliedType then
		if type(filter) ~= "string" or not strfind(filter, impliedType) then
			filter = type(filter) == "string" and (filter .. "|" .. impliedType) or impliedType
		end
	end

	return filter
end

local function GetAuraData(unit, aura, filter, impliedType)
	filter = NormalizeFilter(filter, impliedType)

	if type(aura) == "number" then
		return C_UnitAuras.GetAuraDataByIndex(unit, aura, filter)
	end

	return C_UnitAuras.GetAuraDataBySpellName(unit, aura, filter)
end

function lib.UnitAura(unit, aura, filter)
	return AuraDataToReturns(GetAuraData(unit, aura, filter))
end

function lib.UnitBuff(unit, aura, filter)
	return AuraDataToReturns(GetAuraData(unit, aura, filter, "HELPFUL"))
end

function lib.UnitDebuff(unit, aura, filter)
	return AuraDataToReturns(GetAuraData(unit, aura, filter, "HARMFUL"))
end

function lib.GetCurrentMapAreaID()
	local mapID = C_Map.GetBestMapForUnit("player")

	if type(mapID) == "number" and mapID > 0 then
		return mapID
	end
end

local CONTINENT_IDS = { 12, 13, 101, 113, 424, 572, 619, 876 }

function lib.GetMapContinents()
	local result = {}

	for _, id in ipairs(CONTINENT_IDS) do
		local info = C_Map.GetMapInfo(id)

		if info then
			tinsert(result, info.name)
		end
	end

	return unpack(result)
end

function lib.GetCurrentMapContinent()
	local mapID = C_Map.GetBestMapForUnit("player")

	if type(mapID) ~= "number" or mapID < 1 then
		return 0
	end

	for _ = 1, 32 do
		local info = C_Map.GetMapInfo(mapID)

		if not info then
			return 0
		end

		if info.mapType == Enum.UIMapType.Continent then
			return info.mapID, info.name
		end

		mapID = info.parentMapID
	end

	return 0
end

function lib.GetMapNameByID(id)

	if type(id) == "number" then
		local info = C_Map.GetMapInfo(id)

		if info then
			return info.name
		end
	end
end

lib.GetContinentName = lib.GetMapNameByID
