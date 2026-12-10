local AURA_GROUPS = {
	["BLOODLUST"] = {
		2825,
		32182,
		80353,
		160452,
		90355,
		57723,
		57724,
		80354,
	},
	["ICE_BLOCK"] = {
		27619,
		41425,
	},
	["DEVINE_SHIELD"] = {
		642,
		1022,
		25771,
	},
	["POWERWORD_SHIELD"] = {
		17,
		6788,
	},
}
local type = type
local select = select
local GetSpellName = C_Spell.GetSpellName
local pairs = pairs
local ipairs = ipairs
local UnitBuff = Pre80API.UnitBuff
local UnitDebuff = Pre80API.UnitDebuff
local LIBNAME = "LibBuffGroups-1.0"
local VERSION = 1.32
local lib = _G[LIBNAME]
if lib and lib.version >= VERSION then return end

if not lib then
	lib = {}
	_G[LIBNAME] = lib
end

lib.version = VERSION
_G.LibBuffGroups = lib
lib.auraGroupList = {}

local function AddGroup(groupList, group, ...)

	if type(group) ~= "string" then
		return
	end

	local count = select("#", ...)

	if count < 1 then
		return
	end

	local list = groupList[group]

	if not list then
		list = {}
		groupList[group] = list
	end

	for i = 1, count do
		local id = select(i, ...)
		local name = GetSpellName(id)

		if name then
			list[name] = id
		end
	end
end

function lib:GetAuraGroup(aura)

	if not aura then
		return
	end

	for group, list in pairs(lib.auraGroupList) do
		if list[aura] then
			return group
		end
	end
end

local function InternalGetGroupAuras(group)
	return lib.auraGroupList[group]
end

local cachedGroupAuras = {}

function lib:GetGroupAuras(group)
	local list = InternalGetGroupAuras(group)

	if not list then
		return
	end

	local cache = cachedGroupAuras[group]

	if cache then
		return cache
	end

	cache = {}

	for k, v in pairs(list) do
		cache[k] = v
	end

	cachedGroupAuras[group] = cache

	return cache
end

local function FindAura(list, unit, exclude)

	if not list then
		return
	end

    local _, name, icon, count, dispelType, duration, expires, caster

	for aura in pairs(list) do
		if aura ~= exclude then
			name, icon, count, dispelType, duration, expires, caster = UnitBuff(unit, aura)

			if name then
				return name, icon, count, dispelType, duration, expires, caster
			end

			name, icon, count, dispelType, duration, expires, caster = UnitDebuff(unit, aura)

			if name then
				return name, icon, count, dispelType, duration, expires, caster, 1
			end
		end
	end
end

function lib:UnitAura(unit, aura, group)

	if type(unit) ~= "string" then
		return
	end

	if type(aura) ~= "string" then
		return FindAura(InternalGetGroupAuras(group), unit)
	end

	local name, icon, count, dispelType, duration, expires, caster = UnitBuff(unit, aura)

	if name then
		return name, icon, count, dispelType, duration, expires, caster
	end

	name, icon, count, dispelType, duration, expires, caster = UnitDebuff(unit, aura)

	if name then
		return name, icon, count, dispelType, duration, expires, caster, 1
	end

	local list = InternalGetGroupAuras(group)

	if not list then
		for _, v in pairs(lib.auraGroupList) do
			if v[aura] then
				list = v
				break
			end
		end
	end

	return FindAura(list, unit, aura)
end

function lib:AuraSameGroup(aura1, aura2)

	if aura1 and aura2 and aura1 ~= aura2 then
		for group, list in pairs(lib.auraGroupList) do
			if list[aura1] and list[aura2] then
				return group
			end
		end
	end
end

local GROUP_NAMES = {
	BLOODLUST = GetSpellName(2825),
	ICE_BLOCK = GetSpellName(27691),
	DEVINE_SHIELD = GetSpellName(642),
	POWERWORD_SHIELD = GetSpellName(17),
}

function lib:GetGroupLocalName(group)
	return GROUP_NAMES[group]
end
do
	for group, data in pairs(AURA_GROUPS) do
		local list = {}
		lib.auraGroupList[group] = list

		for _, id in ipairs(data) do
			local name = GetSpellName(id)

			if name then
				list[name] = id
			end
		end
	end
end
