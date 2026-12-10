local GetSpellName = C_Spell.GetSpellName

local function spellKnown(spell)
	local info = C_Spell.GetSpellInfo(spell)

	return info and C_SpellBook.IsSpellInSpellBook(info.spellID) or false
end

local Range = {
	friendly = {
		["PRIEST"] = {
			(GetSpellName(17)),
			(GetSpellName(527)),
		},
		["DRUID"] = {
			(GetSpellName(774)),
			(GetSpellName(2782)),
		},
		["PALADIN"] = GetSpellName(19750), 
		["SHAMAN"] = GetSpellName(8004), 
		["WARLOCK"] = GetSpellName(5697), 
		["MONK"] = GetSpellName(115450), 
		["MAGE"] = {
			(GetSpellName(1459)),
			(GetSpellName(130)),
		},
		["WARRIOR"] = GetSpellName(3411), 
		["EVOKER"] = GetSpellName(361469), 
	},
	hostile = {
		["DEATHKNIGHT"] = {
			(GetSpellName(47541)),
			(GetSpellName(49576)),
		},
		["DEMONHUNTER"] = GetSpellName(185123), 
		["DRUID"] = GetSpellName(8921),  
		["HUNTER"] = {
			(GetSpellName(193455)),
			(GetSpellName(19434)),
			(GetSpellName(193265)),
		},
		["MAGE"] = {
			(GetSpellName(116)),
			(GetSpellName(30451)),
			(GetSpellName(133)),
		},
		["MONK"] = GetSpellName(115546), 
		["PALADIN"] = GetSpellName(62124), 
		["PRIEST"] = GetSpellName(585), 
		["ROGUE"] = {
			(GetSpellName(185565)),
			(GetSpellName(185763)),
			(GetSpellName(114014)),
		},
		["SHAMAN"] = GetSpellName(188196), 
		["WARLOCK"] = GetSpellName(686), 
		["WARRIOR"] = GetSpellName(355), 
		["EVOKER"] = GetSpellName(361469), 
	},
}

local function spellNames(...)
	local names = {}

	for i = 1, select("#", ...) do
		local name = GetSpellName((select(i, ...)))
		if( name ) then table.insert(names, name) end
	end

	return names
end

if( ShadowUF.isForever ) then
	Range.friendly = {
		["PRIEST"] = spellNames(17, 2050, 139), 
		["DRUID"] = spellNames(774, 5185), 
		["PALADIN"] = spellNames(635, 19750), 
		["SHAMAN"] = spellNames(331, 8004), 
		["WARLOCK"] = spellNames(5697), 
		["MAGE"] = spellNames(1459, 604), 
	}
	Range.hostile = {
		["DRUID"] = spellNames(8921), 
		["MAGE"] = spellNames(133, 116, 5143), 
		["PALADIN"] = spellNames(879, 20271), 
		["PRIEST"] = spellNames(585, 589), 
		["SHAMAN"] = spellNames(403), 
		["WARLOCK"] = spellNames(686), 
	}
end

ShadowUF:RegisterModule(Range, "range", ShadowUF.L["Range indicator"])
local LSR = LibStub("SpellRange-1.0")
local playerClass = select(2, UnitClass("player"))
local rangeSpells = {}
local UnitPhaseReason_o = UnitPhaseReason
local UnitPhaseReason = function(unit)
	local phase = UnitPhaseReason_o(unit)
	if( issecretvalue and issecretvalue(phase) ) then return nil end

	if (phase == Enum.PhaseReason.WarMode or phase == Enum.PhaseReason.ChromieTime or phase == Enum.PhaseReason.TimerunningHwt) and UnitIsVisible(unit) then
		return nil
	end

	return phase
end

local scrub = scrubsecretvalues or function(v) return v end

local function SafeIsSpellInRange(spell, unit)
    local ok, res = pcall(LSR.IsSpellInRange, spell, unit)
    if not ok or res == nil then return nil end

    return res == 1
end

local function checkRange(self)
    local frame = self.parent
    local cfg = ShadowUF.db.profile.units[frame.unitType].range
    local inAlpha, oorAlpha = cfg.inAlpha, cfg.oorAlpha
    local reaction = ShadowUF.GetUnitReactionState(frame.unitSUF)
    local spell

    if reaction == "assist" then
        spell = rangeSpells.friendly
    elseif reaction == "attack" then
        spell = rangeSpells.hostile
    end

    if (not UnitIsConnected(frame.unitSUF)) or UnitPhaseReason(frame.unitSUF) then
        frame:SetRangeState(false, inAlpha, oorAlpha)

        return
    end

    if spell then
        local inRange = SafeIsSpellInRange(spell, frame.unitSUF)

        if inRange ~= nil then
            frame:SetRangeState(inRange, inAlpha, oorAlpha)

            return
        end
    end

    if not ShadowUF.IsUnitIdentitySecret(frame.unitSUF) and (UnitInRaid(frame.unitSUF) or UnitInParty(frame.unitSUF)) then
        local inRange = UnitInRange(frame.unitSUF)

        if type(inRange) == "boolean" then
            frame:SetRangeState(inRange, inAlpha, oorAlpha)
        else
            frame:SetRangeState(true, inAlpha, oorAlpha)
        end

        return
    end

    if reaction == "attack" or not InCombatLockdown() then
        local inRange = CheckInteractDistance(frame.unitSUF, 4)

        if inRange ~= nil and not (issecretvalue and issecretvalue(inRange)) then
            frame:SetRangeState(inRange, inAlpha, oorAlpha)

            return
        end
    end

    frame:SetRangeState(true, inAlpha, oorAlpha)
end

local function updateSpellCache(category)
	rangeSpells[category] = nil

	if( ShadowUF.db.profile.range[category .. playerClass] and spellKnown(ShadowUF.db.profile.range[category .. playerClass]) ) then
		rangeSpells[category] = ShadowUF.db.profile.range[category .. playerClass]
	elseif( ShadowUF.db.profile.range[category .. "Alt" .. playerClass] and spellKnown(ShadowUF.db.profile.range[category .. "Alt" .. playerClass]) ) then
		rangeSpells[category] = ShadowUF.db.profile.range[category .. "Alt" .. playerClass]
	elseif( Range[category][playerClass] ) then
		if( type(Range[category][playerClass]) == "table" ) then
			for i = 1, #Range[category][playerClass] do
				local spell = Range[category][playerClass][i]

				if( spell and spellKnown(spell) ) then
					rangeSpells[category] = spell
					break
				end
			end
		elseif( Range[category][playerClass] and spellKnown(Range[category][playerClass]) ) then
			rangeSpells[category] = Range[category][playerClass]
		end
	end
end

local rangeFrames = {}
local sharedTicker = nil

local function sharedRangeCheck()

	for frame in pairs(rangeFrames) do
		if frame:IsVisible() and frame.range and frame.range.timer then
			checkRange(frame.range.timer)
		end
	end
end

local function ensureSharedTicker()

	if not sharedTicker then
		local rate = ShadowUF.Performance:GetRate("rangeCheck")
		sharedTicker = C_Timer.NewTicker(rate, sharedRangeCheck)
	end
end

local function stopSharedTicker()

	if sharedTicker and not next(rangeFrames) then
		sharedTicker:Cancel()
		sharedTicker = nil
	end
end

local function createTimer(frame)

	if not frame.range.timer then
		frame.range.timer = {parent = frame}
	end

	rangeFrames[frame] = true
	ensureSharedTicker()
end

local function cancelTimer(frame)

	if frame.range and frame.range.timer then
		frame.range.timer = nil
	end

	rangeFrames[frame] = nil
	stopSharedTicker()
end

ShadowUF.Performance:RegisterCallback("rangeCheck", function(newRate)

	if sharedTicker then
		sharedTicker:Cancel()
		sharedTicker = C_Timer.NewTicker(newRate, sharedRangeCheck)
	end
end)

function Range:ForceUpdate(frame)
	local isPlayer = UnitIsUnit(frame.unitSUF, "player")

	if( not issecretvalue(isPlayer) and isPlayer ) then
		local cfg = ShadowUF.db.profile.units[frame.unitType].range
		frame:SetRangeState(true, cfg.inAlpha, cfg.oorAlpha)
		cancelTimer(frame)
	else
		createTimer(frame)
		checkRange(frame.range.timer)
	end
end

function Range:OnEnable(frame)

	if( not frame.range ) then
		frame.range = CreateFrame("Frame", nil, frame)
	end

	frame:RegisterNormalEvent("PLAYER_SPECIALIZATION_CHANGED", self, "SpellChecks")
	frame:RegisterUpdateFunc(self, "ForceUpdate")
	createTimer(frame)
end

function Range:OnLayoutApplied(frame)
	self:SpellChecks(frame)
end

function Range:OnDisable(frame)
	frame:UnregisterAll(self)

	if( frame.range ) then
		cancelTimer(frame)
		frame:ClearRangeState()
	end
end

function Range:SpellChecks(frame)
	updateSpellCache("friendly")
	updateSpellCache("hostile")

	if( frame.range and ShadowUF.db.profile.units[frame.unitType].range.enabled ) then
		self:ForceUpdate(frame)
	end
end

if( ShadowUF.isForever ) then
	local dirty, scheduled

	local function rebuildRangeSpells()
		scheduled = nil

		if( InCombatLockdown() ) then
			dirty = true

			return
		end

		dirty = nil
		updateSpellCache("friendly")
		updateSpellCache("hostile")

		for frame in pairs(rangeFrames) do
			if( frame:IsVisible() and frame.range and ShadowUF.db.profile.units[frame.unitType].range.enabled ) then
				Range:ForceUpdate(frame)
			end
		end
	end

	local function schedule()
		if( scheduled ) then return end
		scheduled = true
		C_Timer.After(1, rebuildRangeSpells)
	end

	local spellbookWatcher = CreateFrame("Frame")
	spellbookWatcher:RegisterEvent("SPELLS_CHANGED")
	spellbookWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
	spellbookWatcher:SetScript("OnEvent", function(_, event)

		if( event == "SPELLS_CHANGED" ) then
			if( InCombatLockdown() ) then
				dirty = true
			else
				schedule()
			end
		elseif( dirty ) then
			schedule()
		end
	end)
end
