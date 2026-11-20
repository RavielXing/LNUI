
if select(2, UnitClass("player")) ~= "HUNTER" then return end

local GetSpellTexture = (C_Spell and C_Spell.GetSpellTexture) or GetSpellTexture

local InCombatLockdown = InCombatLockdown
local GetStablePetInfo = GetStablePetInfo
local UnitName = UnitName
local UnitIsDead = UnitIsDead
local GetPetIcon = GetPetIcon

local _, addon = ...
local L = addon.L

local function SafeEqual(a, b)
	if issecretvalue then
		if issecretvalue(a) or issecretvalue(b) then
			return false
		end
		return a == b
	end
	local ok, result = pcall(function() return a == b end)
	return ok and result or false
end

local function SafeNotEmpty(s)
	if not s then return false end
	if issecretvalue and issecretvalue(s) then
		return true
	end
	return type(s) == "string" and s ~= ""
end

local spellList = {}
addon:BuildSpellList(spellList, 883)
addon:BuildSpellList(spellList, 83242)
addon:BuildSpellList(spellList, 83243)
addon:BuildSpellList(spellList, 83244)
addon:BuildSpellList(spellList, 83245)

local i
for i = 1, 5 do
	local data = spellList[i]
	if data then
		data.rawName = data.spell
	end
end

local DISMISS = addon:BuildSpellList(nil, 2641)
local REVIVE = addon:BuildSpellList(nil, 982)
local button = addon:CreateActionButton("HunterPets", L["pets"], nil, nil, "DUAL")
button:SetFlyProtect()
button:SetScrollable(spellList, "spell1")
button:RequireSpell(883)

button:SetAttribute("petalive", DISMISS.spell)
button:SetAttribute("petdead", REVIVE.spell)

function button:OnEnable()
	self:RegisterEvent("PET_STABLE_UPDATE")
	self:RegisterEvent("UNIT_NAME_UPDATE")
end

function button:OnPetAlive(alive)
	self:SetSpell2(alive and DISMISS or REVIVE)
	self:UpdateTimer()
end

function button:OnFlyStateChanged(flying)
	self.flying = flying
	self:OnTick()
end

button:SetAttribute("_onstate-petstate", [[
	local alive = newstate == 1
	local spell = self:GetAttribute(alive and "petalive" or "petdead")
	self:SetAttribute("spell2", spell)
	self:CallMethod("OnPetAlive", alive, spell)
]])

RegisterStateDriver(button, "petstate", "[@pet,exists,nodead] 1; 0")

function button:PET_STABLE_UPDATE()
	local maxIndex = 1
	local i
	for i = 1, 5 do
		local icon, name
		local spellID, isKnown = GetFlyoutSlotInfo(9, i);
		if spellID and isKnown then
			icon = GetSpellTexture(spellID)
			local petIndex, petName = GetCallPetSpellInfo(spellID);
			if petIndex and petName then
				if SafeNotEmpty(petName) then
					name = petName
				end
			end
		end
		if icon and name and spellList[i] then
			spellList[i].icon = icon
			spellList[i].spell = name
			maxIndex = i
		elseif spellList[i] then
			spellList[i].icon = "Interface\\Icons\\Ability_Hunter_BeastCall"
			spellList[i].spell = spellList[i].rawName
		end
	end

	self:SetMaxIndex(maxIndex)
	self:UpdateSpell()
end

function button:UNIT_NAME_UPDATE(unit)
	if unit == "pet" then
		self:PET_STABLE_UPDATE()
	end
end

local petName, petIcon

local function UpdatePetIconDarkness()
	local petExists = UnitExists("pet")
	local petAlive = petExists and not UnitIsDead("pet")
	local data = spellList[button.index]
	local match = petAlive and petName and petIcon and data and SafeEqual(petName, data.spell) and SafeEqual(petIcon, data.icon)
	local dark
	if not petExists then
		dark = true
	elseif not petAlive then
		dark = false
	else
		dark = not match
	end
	if button.flying then dark = true end
	button.icon:SetDesaturated(dark)
	button.icon2:SetDesaturated(dark)
end

function button:OnUpdateTimer()
	UpdatePetIconDarkness()
	local petExists = UnitExists("pet")
	local alive = petExists and not UnitIsDead("pet")
	if not petExists then
		return "NONE"
	elseif not alive then
		return "R"
	else
		return "NONE"
	end
end

local _HunterPetsUpdateStatus = button.UpdateStatus
function button:UpdateStatus(...)
	_HunterPetsUpdateStatus(self, ...)
	UpdatePetIconDarkness()
end

function button:OnTick()
	local petExists = UnitExists("pet")
	UpdatePetIconDarkness()
	local name = UnitName("pet")
	local icon = GetPetIcon()
	if not SafeEqual(petName, name) or not SafeEqual(petIcon, icon) then
		petName, petIcon = name, icon
		self:UpdateTimer()
	end
end

function button:OnSpellUpdate()
	if GetSpecialization() == 2 and not IsPlayerSpell(1223323) then
		button:Hide()
	else
		button:Show()
	end
end

button.OnEnterWorld = button.PET_STABLE_UPDATE
button.OnLeaveCombat = button.PET_STABLE_UPDATE
