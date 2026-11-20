
if select(2, UnitClass("player")) ~= "WARLOCK" then return end

local IsSpellKnown = IsSpellKnown
local UnitGUID = UnitGUID
local GetTime = GetTime
local pairs = pairs
local GetSpecialization = GetSpecialization

local _, addon = ...
local L = addon.L

local spellList = {}
local curseNames = {}
local placedTraps = {}
local activatedTraps = {}

local function RegisterCurseByList()
	wipe(curseNames)
	wipe(spellList)
	local curseList = {
		334275,
		702,
		1714,
	}
	for _, spellId in next, curseList do
		if (IsSpellKnown(spellId)) then
			local data = addon:BuildSpellList(spellList, spellId)
			if data then
				curseNames[data.spell] = data
			end
		end
	end
end

RegisterCurseByList()

local button = addon:CreateActionButton("WARLOCKCurses", "诅咒", nil, 60, "DUAL")
button:SetFlyProtect()
button:SetScrollable(spellList, "spell1")

function button:OnSpellUpdate()
	RegisterCurseByList()
	button:SetScrollable(spellList, "spell1")
end
