------------------------------------------------------------
-- Spells.lua
--
-- Abin
-- 2011/11/13
--
-- 法术/光环/单位查询: 法术名缓存、冲突列表、光环剩余时间、形态、队伍
------------------------------------------------------------

local type = type
local tinsert = tinsert
local select = select
local pairs = pairs
local ipairs = ipairs
local format = format
local GetNumShapeshiftForms = GetNumShapeshiftForms
local GetShapeshiftFormInfo = GetShapeshiftFormInfo
local UnitName = UnitName
local UnitClass = UnitClass
local GetNumGroupMembers = GetNumGroupMembers
local IsInRaid = IsInRaid
local RAID_CLASS_COLORS = RAID_CLASS_COLORS
local C_Spell = C_Spell
local C_UnitAuras = C_UnitAuras

-- secret值当nil或默认值, 不往上层传
local function SafeAuraValue(v, default)
	if issecretvalue and issecretvalue(v) then
		return default
	end
	return v ~= nil and v or default
end

local _, addon = ...

-- Cache for spell name -> spell ID conversion
local spellNameToIdCache = {}
addon._spellNameToIdCache = spellNameToIdCache
local CACHE_MAX_SIZE = addon.TUNING.spellCacheMax

-- 满了淘汰最老的, 不要整表清空(那样每满一次就集中重算一遍)
local spellNameOrder = {}

local function RememberSpellName(name, id)
	if spellNameToIdCache[name] == nil then
		spellNameOrder[#spellNameOrder + 1] = name
	end
	spellNameToIdCache[name] = id
	while #spellNameOrder > CACHE_MAX_SIZE do
		local oldest = table.remove(spellNameOrder, 1)
		if spellNameToIdCache[oldest] ~= nil then
			spellNameToIdCache[oldest] = nil
		end
	end
end

-- Player spells
local LPS = _G["LibPlayerSpells-1.0"]
function addon:PlayerHasSpell(spell)
	return LPS:PlayerHasSpell(spell)
end

function addon:PlayerHasTalent(talent)
	return LPS:PlayerHasTalent(talent)
end

function addon:PlayerHasGlyph(glyph)
	return LPS:PlayerHasGlyph(glyph)
end

-- Builds a spell list using given spell id and conflicts list
local LAG = _G["LibBuffGroups-1.0"]
function addon:BuildSpellList(spellList, spellId, group, ...)
	if not spellId then return end

	local spell = C_Spell.GetSpellInfo(spellId)
	if not spell then return end

	local icon = spell.iconID
	local spellName = spell.name
	if not spellName then return end

	local data = { id = spellId, spell = spellName, icon = icon }
	if type(spellList) == "table" then
		tinsert(spellList, data)
	end

	-- Cache name -> ID
	RememberSpellName(spellName, spellId)

	-- Build conflicts list
	local conflicts = {}
	local conflictsById = {}
	local conflictsCount = 0

	if type(group) == "string" then
		local similars = LAG:GetGroupAuras(group)
		if similars then
			for _, cid in pairs(similars) do
				if cid and cid ~= spellId then
					local cspell = C_Spell.GetSpellInfo(cid)
					if cspell and cspell.name ~= spellName then
						conflicts[cspell.name] = cspell.iconID
						conflictsCount = conflictsCount + 1
					end
					if cspell and cspell.name then
						RememberSpellName(cspell.name, cid)
					end
					conflictsById[cid] = true
				end
			end
		end
	elseif type(group) == "number" then
		for i = 1, select("#", group, ...) do
			local cid = select(i, group, ...)
			if type(cid) == "number" and cid ~= spellId then
				local cspell = C_Spell.GetSpellInfo(cid)
				if cspell and cspell.name ~= spellName then
					conflicts[cspell.name] = cspell.iconID
					conflictsCount = conflictsCount + 1
				end
				if cspell and cspell.name then
					RememberSpellName(cspell.name, cid)
				end
				conflictsById[cid] = true
			end
		end
	end

	if conflictsCount > 0 then
		data.conflicts = conflicts
	end
	if next(conflictsById) then
		data.conflictsById = conflictsById
	end

	return data
end

function addon:UpdateSpellListIcons(spellList)
	for _, data in ipairs(spellList) do
		if data.id then
			local spell = C_Spell.GetSpellInfo(data.id)
			if spell then
				data.icon = spell.iconID
			end
		end
	end
end

-- 法术名/ID解析: 数字原样返回, 字符串走名字缓存(未命中查一次并记住)
-- 供GetUnitBuffTimer与模板(FindAura等)共用, 避免各处重复实现
function addon:ResolveSpellID(buff)
	if type(buff) == "number" then
		return buff
	end
	if type(buff) == "string" then
		local spellID = spellNameToIdCache[buff]
		if not spellID then
			local spell = C_Spell.GetSpellInfo(buff)
			if spell and spell.spellID then
				spellID = spell.spellID
				RememberSpellName(buff, spellID)
			end
		end
		return spellID
	end
end

-- 光环整体受限(战斗/首领战/钥石/PvP比赛); 受限时每个法术能不能读由ShouldSpellAuraBeSecret单独决定
function addon:AreAurasRestricted()
	return C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() and true or false
end

-- 三态查buff: 有 -> expires, count; 没有 -> nil; 读不到 -> nil, nil, true
-- 受限时按ID直查: 这两个接口在光环为secret时也返回nil, 所以先用ShouldSpellAuraBeSecret把"读不到"分出来
-- 不受限时原样走GetUnitBuffTimer
function addon:QueryUnitBuff(unit, buff, mine)
	if not unit or not buff then
		return
	end
	local spellID = self:ResolveSpellID(buff)
	if type(spellID) ~= "number" then
		return
	end
	if not self:AreAurasRestricted() then
		return self:GetUnitBuffTimer(unit, spellID, mine)
	end

	local ShouldSpellAuraBeSecret = C_Secrets.ShouldSpellAuraBeSecret
	if not ShouldSpellAuraBeSecret or ShouldSpellAuraBeSecret(spellID) then
		return nil, nil, true
	end

	local aura
	if mine then
		-- 按ID直查只给第一个实例, 别人施放的会挡住自己的; 按名字查带PLAYER过滤, 只取自己施放的那个
		local name = C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
		if not name or not C_UnitAuras.GetAuraDataBySpellName then
			return nil, nil, true
		end
		aura = C_UnitAuras.GetAuraDataBySpellName(unit, name, "HELPFUL|PLAYER")
	elseif unit == "player" then
		aura = C_UnitAuras.GetPlayerAuraBySpellID(spellID)
	elseif C_UnitAuras.GetUnitAuraBySpellID then
		aura = C_UnitAuras.GetUnitAuraBySpellID(unit, spellID)
	else
		return nil, nil, true
	end
	if not aura then
		-- 直查对看不见的单位(别的地图/太远)也返回nil
		if unit ~= "player" and UnitExists(unit) and not UnitIsVisible(unit) then
			return nil, nil, true
		end
		return
	end
	return SafeAuraValue(aura.expirationTime, 0), SafeAuraValue(aura.applications, 1)
end

-- 取buff剩余时间: 用GetAuraDataByIndex逐条取, 避免每次扫描都建一大张光环表
function addon:GetUnitBuffTimer(unit, buff, mine)
	if not unit or not buff then
		return
	end

	local spellID = self:ResolveSpellID(buff)

	if type(spellID) ~= "number" then
		return
	end

	-- Fast path: GetPlayerAuraBySpellID for player unit
	if unit == "player" then
		local aura = C_UnitAuras.GetPlayerAuraBySpellID(spellID)
		if aura then
			local sourceUnit = aura.sourceUnit
			if not mine or (type(sourceUnit) == "string" and not (issecretvalue and issecretvalue(sourceUnit)) and sourceUnit == "player") then
				return SafeAuraValue(aura.expirationTime, 0), SafeAuraValue(aura.applications, 1)
			end
		end
		-- 快路径只给第一个实例: 要自己施放的而第一个是别人的, 往下逐条扫
		if not (aura and mine) or self:AreAurasRestricted() then
			return
		end
	end

	-- 光环受限时不逐条扫, 避免报错(受限时该走QueryUnitBuff)
	if self:AreAurasRestricted() then
		return
	end

	-- 退回逐条扫, 不建表
	for i = 1, addon.TUNING.auraScanMax do
		local aura = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
		if not aura then break end
		-- 解封secret number, 避免taint导致的比较错误
		local auraSpellId = aura.spellId
		if issecretvalue and issecretvalue(auraSpellId) then
			auraSpellId = nil
		else
			auraSpellId = tonumber(auraSpellId)
		end
		if auraSpellId and auraSpellId == spellID then
			if not mine then
				return SafeAuraValue(aura.expirationTime, 0), SafeAuraValue(aura.applications, 1)
			end
			local sourceUnit = aura.sourceUnit
			if type(sourceUnit) == "string" and not (issecretvalue and issecretvalue(sourceUnit)) and sourceUnit == "player" then
				return SafeAuraValue(aura.expirationTime, 0), SafeAuraValue(aura.applications, 1)
			end
		end
	end
end

function addon:GetGradientColor(number, threshold)
	local r, g = 1, 0
	if number and threshold and threshold > 0 then
		local percent = number / threshold
		if percent >= 0.5 then
			r, g = (1.0 - percent) * 2, 1
		else
			r, g = 1, percent * 2
		end
	end
	return r, g, 0
end

function addon:IsFormActive(form)
	for i = 1, GetNumShapeshiftForms() do
		local _, active, castable, spellId = GetShapeshiftFormInfo(i)
		if spellId and type(spellId) == "number" and not (issecretvalue and issecretvalue(spellId)) then
			local spell = C_Spell.GetSpellInfo(spellId)
			if spell and spell.name == form then
				return active
			end
		end
	end
end

function addon:GetColoredUnitName(unit)
	if not unit then return end
	local name = UnitName(unit)
	if issecretvalue and issecretvalue(name) then
		return UNKNOWNOBJECT
	end
	if not name then return end
	local class = select(2, UnitClass(unit))
	if issecretvalue and issecretvalue(class) then
		class = nil
	end
	local color = class and RAID_CLASS_COLORS[class]
	if color then
		name = format("|cff%02x%02x%02x%s|r", color.r * 255, color.g * 255, color.b * 255, name)
	end
	return name
end

function addon:IsGrouped()
	local count = GetNumGroupMembers()
	local group
	if IsInRaid() then
		group = "raid"
	elseif count > 0 then
		group = "party"
	end
	return group, count
end