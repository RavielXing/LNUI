local AddonName = ...
local Data = select(2, ...)
local L = Data.L
local LSM = LibStub("LibSharedMedia-3.0")
local DRList = LibStub("DRList-1.0")

local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")
local LibChangelog = LibStub("LibChangelog")

local _G = _G
local math_random = math.random
local math_min = math.min
local pairs = pairs
local print = print
local table_insert = table.insert
local table_remove = table.remove
local time = time
local type = type
local unpack = unpack

local C_PvP = C_PvP
local C_Spell = C_Spell
local C_UnitAuras = C_UnitAuras
local CreateFrame = CreateFrame
local CTimerNewTicker = C_Timer.NewTicker
local GetArenaOpponentSpec = GetArenaOpponentSpec
local GetBattlefieldArenaFaction = GetBattlefieldArenaFaction
local GetBattlefieldScore = GetBattlefieldScore
local GetBattlefieldTeamInfo = GetBattlefieldTeamInfo
local GetBestMapForUnit = C_Map.GetBestMapForUnit
local GetNumBattlefieldScores = GetNumBattlefieldScores
local GetNumGroupMembers = GetNumGroupMembers
local GetNumSpellTabs = C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines or GetNumSpellTabs
local GetRaidRosterInfo = GetRaidRosterInfo
local GetSpecializationInfoByID = GetSpecializationInfoByID
local GetSpellBookItemName = C_SpellBook and C_SpellBook.GetSpellBookItemName or GetSpellBookItemName
local GetSpellName = C_Spell and C_Spell.GetSpellName or GetSpellName
local GetSpellTabInfo = GetSpellTabInfo
local GetSpellTexture = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
local C_SpellBook = C_SpellBook
local GetTime = GetTime
local GetUnitName = GetUnitName
local InCombatLockdown = InCombatLockdown
local IsInBrawl = C_PvP.IsInBrawl
local IsInInstance = IsInInstance
local IsInRaid = IsInRaid
local IsRatedBattleground = C_PvP.IsRatedBattleground
local RequestBattlefieldScoreData = RequestBattlefieldScoreData
local RequestCrowdControlSpell = C_PvP.RequestCrowdControlSpell
local SetBattlefieldScoreFaction = SetBattlefieldScoreFaction
local UnitExists = UnitExists
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsGhost = UnitIsGhost
local UnitName = UnitName
local UnitRace = UnitRace
local UnitRealmRelationship = UnitRealmRelationship

local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local IsClassic = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC
local IsTBCC = WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
local IsWrath = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC

local HasSpeccs = not not GetSpecialization  -- Mists of Pandaria
local HasRBG = not not IsRatedBattleground

local MaxLevel = GetMaxPlayerLevel()

local LGIST
if HasSpeccs then
	LGIST = LibStub:GetLibrary("LibGroupInSpecT-1.1")
end

_G["BINDING_NAME_CLICK BGEAllies:Button4"] = L.TargetPreviousAlly
_G["BINDING_NAME_CLICK BGEAllies:Button5"] = L.TargetNextAlly
_G["BINDING_NAME_CLICK BGEEnemies:Button4"] = L.TargetPreviousEnemy
_G["BINDING_NAME_CLICK BGEEnemies:Button5"] = L.TargetNextEnemy


if not GetUnitName then
	GetUnitName = function(unit, showServerName)
		local name, server = UnitName(unit);

		if (server and server ~= "") then
			if (showServerName) then
				return name .. "-" .. server;
			else
				local relationship = UnitRealmRelationship(unit);
				if (relationship == LE_REALM_RELATION_VIRTUAL) then
					return name;
				else
					return name .. FOREIGN_SERVER_LABEL;
				end
			end
		else
			return name;
		end
	end
end


LSM:Register("font", "PT Sans Narrow Bold", [[Interface\AddOns\BattleGroundEnemies\Fonts\PT Sans Narrow Bold.ttf]])
LSM:Register("statusbar", "UI-StatusBar", "Interface\\TargetingFrame\\UI-StatusBar")

BattleGroundEnemies = CreateFrame("Frame", "BattleGroundEnemies", UIParent)
BattleGroundEnemies.Counter = {}

ClickCastFrames = ClickCastFrames or {}


BattleGroundEnemies.consts = {}
BattleGroundEnemies.consts.PlayerSources = {
	Scoreboard = "Scoreboard",
	GroupMembers = "GroupMembers",
	ArenaPlayers = "ArenaPlayers",
	FakePlayers = "FakePlayers",
	CombatLog = "CombatLog"
}
BattleGroundEnemies.consts.PlayerTypes = {
	Allies = "Allies",
	Enemies = "Enemies"
}

local previousCvarRaidOptionIsShown

BattleGroundEnemies.currentTarget = false
BattleGroundEnemies.currentFocus = false

BattleGroundEnemies.Testmode = {
	PlayerCountTestmode = 5,
	Active = false,
	FakePlayerAuras = {},
	FakePlayerDRs = {},
	RandomRacials = false,
	RandomTrinkets = false,
}
BattleGroundEnemies.Editmode = {
	Active = false
}

BattleGroundEnemies.ButtonModules = {}
BattleGroundEnemies.states = {
	WOW_PROJECT_ID = WOW_PROJECT_ID,
	isInArena = false,
	isInBattleground = false,
	userIsAlive = false,
	currentMapID = false,
	isRatedBG = false,
	isSoloRBG = false,
	battlegroundBuff = false,
	battleGroundDebuffs = {}
}

BattleGroundEnemies.UserFaction = UnitFactionGroup("player")
BattleGroundEnemies.UserButton = false
BattleGroundEnemies.specCache = {}


local playerSpells
local priorityAuras = {}
local nonPriorityAuras = {}

function BattleGroundEnemies:IsTestmodeOrEditmodeActive()
	return self.Testmode.Active or self.Editmode.Active
end

local auraFilters = { "HELPFUL", "HARMFUL" }

function BattleGroundEnemies:FlipButtonModuleSettingsHorizontally(moduleName, dbLocation)
	local newSettings = {}

	local moduleFrame = self.ButtonModules[moduleName]
	if not moduleFrame or moduleFrame.attachSettingsToButton then
		newSettings = CopyTable(dbLocation, false)
	else
		for k,v in pairs(dbLocation) do
			if type(v) == "table" then
				if k == "Points" then
					local newPointsData = CopyTable(v, false)
					for i = 1, #v do
						local pointsData = v[i]
						if pointsData.Point then
							newPointsData[i].Point = Data.Helpers.getOppositeHorizontalPoint(pointsData.Point) or pointsData.Point
						end
						if pointsData.RelativePoint then
							newPointsData[i].RelativePoint = Data.Helpers.getOppositeHorizontalPoint(pointsData.RelativePoint) or pointsData.RelativePoint
						end
						if pointsData.OffsetX then
							newPointsData[i].OffsetX = -pointsData.OffsetX
						end
					end
					newSettings[k] = newPointsData
				elseif k == "Container" then
					local newContainerSettings = CopyTable(v, false)
					local newHorizontalGrowDirection

					local horizontalGrowdirection = v.HorizontalGrowDirection
					if horizontalGrowdirection then
						newHorizontalGrowDirection = Data.Helpers.getOppositeDirection(horizontalGrowdirection) or horizontalGrowdirection
					end
					newContainerSettings.HorizontalGrowDirection = newHorizontalGrowDirection
					newSettings[k] = newContainerSettings
				else
					newSettings[k] = self:FlipButtonModuleSettingsHorizontally(moduleName, v)
				end
			else
				newSettings[k] = v
			end
		end
	end

	return newSettings
end

function BattleGroundEnemies:FlipSettingsHorizontallyRecursive(dblocation)
	local dbLocationFlippedHorizontally = {}
	for k,v in pairs(dblocation) do
		if type(v) == "table" then
			if k == "ButtonModules" then
				dbLocationFlippedHorizontally[k] = {}
				for moduleName, moduleSettings in pairs(v) do
					dbLocationFlippedHorizontally[k][moduleName] = self:FlipButtonModuleSettingsHorizontally(moduleName, moduleSettings)
				end
			else
				dbLocationFlippedHorizontally[k] = self:FlipSettingsHorizontallyRecursive(v)
			end
		else
			dbLocationFlippedHorizontally[k] = v
		end
	end
	return dbLocationFlippedHorizontally
end


local function selectRandomAuraFromTable(auraTable, filter, forEditmode, unitCaster, canApplyAura, castByPlayer)
	if not auraTable or (#auraTable < 1) then return end
	local whichAura = math_random(1, #auraTable)
	local auraToSend
	if type(auraTable[whichAura]) == "number" then
		auraToSend = {
			spellId = auraTable[whichAura],
			icon = GetSpellTexture(auraTable[whichAura])
		}
	else
		auraToSend = auraTable[whichAura]
	end

	local spellName = GetSpellName(auraToSend.spellId)

	if not spellName then return end

	local duration
	if forEditmode then
		duration = 60 * 60
	else
		duration = auraToSend.duration
	end

	local newAura = {
		applications = auraToSend.applications,
		name = spellName,
		auraInstanceID = nil,
		canApplyAura = canApplyAura or auraToSend.canApplyAura,
		charges = nil,
		dispelName = auraToSend.dispelName,
		duration = duration,
		expirationTime = GetTime() + duration,
		icon = auraToSend.icon,
		isBossAura = auraToSend.isBossAura,
		isFromPlayerOrPlayerPet = castByPlayer or auraToSend.isFromPlayerOrPlayerPet,
		isHarmful = filter == "HARMFUL",
		isHelpful = filter == "HELPFUL",
		isNameplateOnly = nil,
		isRaid = nil,
		isStealable = auraToSend.isStealable,
		maxCharges = nil,
		nameplateShowAll = auraToSend.nameplateShowAll,
		nameplateShowPersonal = auraToSend.nameplateShowPersonal,
		points = nil,
		sourceUnit = unitCaster or auraToSend.sourceUnit,
		spellId = auraToSend.spellId,
		timeMod = auraToSend.timeMod
	}

	return newAura
end

local function CreateFakeAura(filter, forEditmode)
	local foundA = Data.FoundAuras[filter]

	local auraTable
	local addDRAura

	if forEditmode then
		return selectRandomAuraFromTable(priorityAuras[filter], filter, forEditmode), selectRandomAuraFromTable(nonPriorityAuras[filter], filter, forEditmode, "player", true, true)
	else

		if filter == "HARMFUL" then
			addDRAura = math_random(1, 5) == 1
		end

		local unitCaster, canApplyAura, castByPlayer

		if addDRAura and #foundA.foundDRAuras > 0 then
			auraTable = foundA.foundDRAuras
		else
			local addPlayerAura = math_random(1, 5) == 1
			if addPlayerAura then
				unitCaster = "player"
				canApplyAura = true
				castByPlayer = true

				auraTable = foundA.foundPlayerAuras
			else
				auraTable = foundA.foundNonPlayerAuras
			end
		end
		return selectRandomAuraFromTable(auraTable, filter, forEditmode, unitCaster, canApplyAura, castByPlayer)
	end
end

local drCategorySpells
local function GetAllDrCategorySpells()
	local categories = DRList:GetCategories()
	if drCategorySpells then return drCategorySpells end
	local categorySpells = {}
	local order = 1
	for engCategory, localCategory in pairs(categories) do
		categorySpells[engCategory] = {}

		for spellID, category in DRList:IterateSpellsByCategory(engCategory) do
			local spellName = GetSpellName(spellID)
			if spellName then
				table.insert(categorySpells[engCategory], spellID)
			end
		end
	end
	drCategorySpells = categorySpells
	return categorySpells
end

function BattleGroundEnemies:UpdateDRsEditMode(playerButton)
	local drCatSpells = GetAllDrCategorySpells()
	for categoryName, spellIDs in pairs(drCatSpells) do
		local resetTime = DRList:GetResetTime(categoryName)
		local spellId = spellIDs[math_random(1, #spellIDs)]
		local random = math.random(1,3)
		if random == 1 then
			playerButton:AuraRemoved(spellId, GetSpellName(spellId))
		end
	end
end

function BattleGroundEnemies:UpdateFakeAurasEditmode(playerButton)
	local testmode = BattleGroundEnemies.Testmode
	local fakePlayerAuras = testmode.FakePlayerAuras
	fakePlayerAuras[playerButton] = fakePlayerAuras[playerButton] or {}

	for i = 1, #auraFilters do
		local filter = auraFilters[i]
		fakePlayerAuras[playerButton][filter] = {}

		local createNewAura = not playerButton.isDead
		if createNewAura then
			for j = 1, (4 ) do
				local newFakeAura1, newFakeAura2 = CreateFakeAura(filter, BattleGroundEnemies.Editmode.Active)
				if newFakeAura1 then
					table_insert(fakePlayerAuras[playerButton][filter], newFakeAura1)
				end
				if newFakeAura2 then
					table_insert(fakePlayerAuras[playerButton][filter], newFakeAura2)
				end
			end
		end
	end
	playerButton:UNIT_AURA()
end

function BattleGroundEnemies:UpdateFakeAurasTestmode(playerButton)
	local currentTime = GetTime()

	local testmode = BattleGroundEnemies.Testmode
	local fakePlayerAuras = testmode.FakePlayerAuras
	local fakePlayerDRs = testmode.FakePlayerDRs
	fakePlayerAuras[playerButton] = fakePlayerAuras[playerButton] or {}

	for i = 1, #auraFilters do
		local filter = auraFilters[i]
		fakePlayerAuras[playerButton][filter] = fakePlayerAuras[playerButton][filter] or {}
		fakePlayerDRs[playerButton] = fakePlayerDRs[playerButton] or {}

		local createNewAura = not playerButton.isDead
		if createNewAura then
			local newFakeAura = CreateFakeAura(filter)
			if newFakeAura then
				local categoryNewAura = DRList:GetCategoryBySpellID(IsClassic and newFakeAura.name or newFakeAura.spellId)

				local dontAddNewAura
				for j = 1, #fakePlayerAuras[playerButton][filter] do
					local fakeAura = fakePlayerAuras[playerButton][filter][j]

					local categoryCurrentAura = DRList:GetCategoryBySpellID(IsClassic and fakeAura.name or
						fakeAura.spellId)

					if categoryCurrentAura and categoryNewAura and categoryCurrentAura == categoryNewAura then
						dontAddNewAura = true
						break

					elseif fakePlayerDRs[playerButton][categoryNewAura] and fakePlayerDRs[playerButton][categoryNewAura].status then


					elseif newFakeAura.spellId == fakeAura.spellId then
						dontAddNewAura = true
						break
					end

				end

				local status = fakePlayerDRs[playerButton][categoryNewAura] and
					fakePlayerDRs[playerButton][categoryNewAura].status

				if status then
					if status <= 2 then
						local duration = newFakeAura.duration / (2 ^ status)
						newFakeAura.duration = duration
						newFakeAura.expirationTime = currentTime + duration
					else
						dontAddNewAura = true
					end
				end

				if not dontAddNewAura then
					table_insert(fakePlayerAuras[playerButton][filter], newFakeAura)
				end
			end
		end

		for j = #fakePlayerAuras[playerButton][filter], 1, -1 do
			local fakeAura = fakePlayerAuras[playerButton][filter][j]
			if fakeAura.expirationTime <= currentTime then

				local category = DRList:GetCategoryBySpellID(fakeAura.spellId)
				if category then


					fakePlayerDRs[playerButton][category] = fakePlayerDRs[playerButton][category] or {}

					local resetDuration = DRList:GetResetTime(category)
					fakePlayerDRs[playerButton][category].expirationTime = fakeAura.expirationTime + resetDuration
					fakePlayerDRs[playerButton][category].status = (fakePlayerDRs[playerButton][category].status or 0) +
						1

				end

				table_remove(fakePlayerAuras[playerButton][filter], j)
				playerButton:AuraRemoved(fakeAura.spellId, fakeAura.name)
			end
		end
	end

	for categoryname, drData in pairs(fakePlayerDRs[playerButton]) do
		if drData.expirationTime and drData.expirationTime <= currentTime then
			drData.status = 0
			drData.expirationTime = nil
		end
	end
	playerButton:UNIT_AURA()
end

function BattleGroundEnemies:GetPlayerCountsFromConfig(playerCountConfig)
	if type(playerCountConfig) ~= "table" then
		error("playerCountConfig must be a table")
	end
	local minPlayers = playerCountConfig.minPlayerCount
	local maxPlayers = playerCountConfig.maxPlayerCount
	return minPlayers, maxPlayers
end

function BattleGroundEnemies:GetPlayerCountConfigNameLocalized(playerCountConfig, isCustom)
	local minPlayers, maxPlayers = self:GetPlayerCountsFromConfig(playerCountConfig)
	return (isCustom and "*" or "") .. minPlayers.."–"..maxPlayers.. " ".. L.players
end

function BattleGroundEnemies:GetPlayerCountConfigName(playerCountConfig)
	local minPlayers, maxPlayers = self:GetPlayerCountsFromConfig(playerCountConfig)
	return minPlayers.."–"..maxPlayers.. " ".. "players"
end

function BattleGroundEnemies:IsFrameDependentOnFrame(frame, otherFrame)
	if frame == nil then
		return false
	end

	if otherFrame == nil then
		return false
	end

	if frame == otherFrame then
		return true
	end

	local points = frame:GetNumPoints()
	for i = 1, points do
		local _, relFrame = frame:GetPoint(i)
		if relFrame and self:IsFrameDependentOnFrame(relFrame, otherFrame) then
			return true
		end
	end
end

function BattleGroundEnemies:IsModuleEnabledOnThisExpansion(moduleName)
	local moduleFrame = self.ButtonModules[moduleName]
	if moduleFrame then
		return moduleFrame.enabledInThisExpansion
	end
	return false
end

local function copySettingsWithoutOverwrite(src, dest)
	if not src or type(src) ~= "table" then return end
	if type(dest) ~= "table" then dest = {} end

	for k, v in pairs(src) do
		if type(v) == "table" then
			dest[k] = copySettingsWithoutOverwrite(v, dest[k])
		elseif type(v) ~= type(dest[k]) then
			dest[k] = v
		end
	end

	return dest
end

local function copyModuleDefaultsIntoDefaults(location, moduleName, moduleDefaults)
	location.ButtonModules = location.ButtonModules or {}
	location.ButtonModules[moduleName] = location.ButtonModules[moduleName] or {}
	copySettingsWithoutOverwrite(moduleDefaults, location.ButtonModules[moduleName])
end

function BattleGroundEnemies:NewButtonModule(moduleSetupTable)
	if type(moduleSetupTable) ~= "table" then return error("Tried to register a Module but the parameter wasn't a table") end
	if not moduleSetupTable.moduleName then return error("NewButtonModule error: No moduleName specified") end
	local moduleName = moduleSetupTable.moduleName
	if not moduleSetupTable.localizedModuleName then
		return error("NewButtonModule error for module: " ..
			moduleName .. " No localizedModuleName specified")
	end
	if moduleSetupTable.enabledInThisExpansion == nil then
		return error("NewButtonModule error for module: " ..
			moduleName .. " enabledInThisExpansion is nil")
	end


	if self.ButtonModules[moduleName] then return error("module " .. moduleName .. " is already registered") end
	local moduleFrame = CreateFrame("Frame", nil, UIParent)

	moduleSetupTable.flags = moduleSetupTable.flags or {}
	Mixin(moduleFrame, moduleSetupTable)


	for k in pairs(self.consts.PlayerTypes) do
		for j = 1, #Data.defaultSettings.profile[k].playerCountConfigs do
			local playerCountConfig = Data.defaultSettings.profile[k].playerCountConfigs[j]
			copyModuleDefaultsIntoDefaults(playerCountConfig, moduleName, moduleSetupTable.defaultSettings)
		end

		local customPlayerCountConfigGeneric =  Data.defaultSettings.profile[k].customPlayerCountConfigs["**"]
		copyModuleDefaultsIntoDefaults(customPlayerCountConfigGeneric, moduleName, moduleSetupTable.defaultSettings)
	end

	if moduleSetupTable.generalDefaults then
		copyModuleDefaultsIntoDefaults(Data.defaultSettings.profile, moduleName, moduleSetupTable.generalDefaults)
	end

	self.ButtonModules[moduleName] = moduleFrame
	return moduleFrame
end

function BattleGroundEnemies:GetBigDebuffsSpellPriority(spellId)
	if not BattleGroundEnemies.db.profile.UseBigDebuffsPriority then return end
	if not BigDebuffs then return end
	local priority = BigDebuffs.GetDebuffPriority and BigDebuffs:GetDebuffPriority(spellId)
	if not priority then return end
	if priority == 0 then return end
	return priority
end

function BattleGroundEnemies:GetSpellPriority(spellId)
	return self:GetBigDebuffsSpellPriority(spellId) or Data.SpellPriorities[spellId]
end

BattleGroundEnemies:SetScript("OnEvent", function(self, event, ...)
	self[event](self, ...)
end)
BattleGroundEnemies:Hide()

function BattleGroundEnemies:ShowTooltip(owner, func)
	if self.db.profile.ShowTooltips then
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT", 0, 0)
		func()
		GameTooltip:Show()
	end
end

function BattleGroundEnemies:GetColoredName(playerButton)
	if not playerButton.PlayerDetails then return end
	local name = playerButton.PlayerDetails.PlayerName
	local tbl = playerButton.PlayerDetails.PlayerClassColor
	return ("|cFF%02x%02x%02x%s|r"):format(tbl.r * 255, tbl.g * 255, tbl.b * 255, name)
end

local function FindAuraBySpellID(unitID, spellId, filter)
	if not unitID or not spellId then return end

	for i = 1, 40 do
		if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
			local aura = C_UnitAuras.GetAuraDataByIndex(unitID, i, filter)
			if aura and aura.spellId == spellId then return i end
		else
			local name, _, amount, debuffType, duration, expirationTime, unitCaster, _, _, id, _, _, _, _, _, value2, value3, value4 = UnitAura(unitID, i, filter)
			if not id then return end

			if spellId == id then
				return i, name, _, amount, debuffType, duration, expirationTime, unitCaster, _, _, id, _, _, _, _, _, value2,
					value3, value4
			end
		end
	end
end

local function FindAuraBySpellName(unitID, spellName, filter)
	if not unitID or not spellName then return end

	for i = 1, 40 do
		local name, _, amount, debuffType, duration, expirationTime, unitCaster, _, _, id, _, _, _, _, _, value2, value3, value4 =
			UnitAura(unitID, i, filter)
		if not name then return end

		if spellName == name then
			return i, name, _, amount, debuffType, duration, expirationTime, unitCaster, _, _, id, _, _, _, _, _, value2,
				value3, value4
		end
	end
end

function BattleGroundEnemies:ShowAuraTooltip(playerButton, displayedAura)
	if not displayedAura then return end

	local spellId = displayedAura.spellId
	if not spellId then return end

	local unitID = playerButton:GetUnitID()
	local filter = Data.Helpers.getFilterFromAuraInfo(displayedAura)
	if unitID and filter then
		local index = FindAuraBySpellID(unitID, spellId, filter)
		if index then
			return GameTooltip:SetUnitAura(unitID, index, filter)
		else
			GameTooltip:SetSpellByID(spellId)
		end
	else
		GameTooltip:SetSpellByID(spellId)
	end
end

BattleGroundEnemies.FakePlayersUpdateTicker = nil

local function stopFakePlayersTicker()
	if BattleGroundEnemies.FakePlayersUpdateTicker then
		BattleGroundEnemies.FakePlayersUpdateTicker:Cancel()
		BattleGroundEnemies.FakePlayersUpdateTicker = nil
	end
end

local function createFakePlayersTicker(seconds, callback)
	local ticker = CTimerNewTicker(seconds, callback)
	stopFakePlayersTicker()
	BattleGroundEnemies.FakePlayersUpdateTicker = ticker
	return ticker
end



Data.FoundAuras = {
	HELPFUL = {
		foundPlayerAuras = {},
		foundNonPlayerAuras = {},
	},
	HARMFUL = {
		foundPlayerAuras = {},
		foundNonPlayerAuras = {},
		foundDRAuras = {}
	}
}


function BattleGroundEnemies:SetupTestmode()

	if not self.Testmode.RandomRacials then
		self.Testmode.RandomRacials = {}
		for racialSpelliD, data in pairs(Data.RacialSpellIDtoCooldown) do
			local spellExists = GetSpellName(racialSpelliD)

			if spellExists and spellExists ~= "" then
				table.insert(self.Testmode.RandomRacials, racialSpelliD)
			end
		end
	end

	if not self.Testmode.RandomTrinkets then
		self.Testmode.RandomTrinkets = {}
		for triggerSpellID, trinketData in pairs(Data.TrinketData) do
			if type(triggerSpellID) == "string" then
				table.insert(self.Testmode.RandomTrinkets, triggerSpellID)
			else
				local spellExists = GetSpellName(triggerSpellID)

				if spellExists and spellExists ~= "" then
					table.insert(self.Testmode.RandomTrinkets, triggerSpellID)
				end
			end
		end
	end

	wipe(self.Testmode.FakePlayerAuras)
	wipe(self.Testmode.FakePlayerDRs)

	local mapIDs = {}
	for mapID, data in pairs(Data.BattlegroundspezificDebuffs) do
		table.insert(mapIDs, mapID)
	end
	local mandomm = math_random(1, #mapIDs)
	local randomMapID = mapIDs[mandomm]

	BattleGroundEnemies:UpdateMapID(randomMapID)

	for i = 1, #auraFilters do
		local filter = auraFilters[i]
		priorityAuras[filter] = {}
		nonPriorityAuras[filter] = {}

		for spellID, spellData in pairs(Data.PriorityAuras[filter]) do
			local spellExists = GetSpellName(spellID)
			if spellExists then
				if BattleGroundEnemies:GetSpellPriority(spellID) then
					table.insert(priorityAuras[filter], spellID)
				else
					table.insert(nonPriorityAuras[filter], spellID)
				end
			end
		end


		local auras = Data.FakeAuras[filter]
		local foundA = Data.FoundAuras[filter]
		if not playerSpells then
			playerSpells = {}

			if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
				local numSkillLines = C_SpellBook.GetNumSpellBookSkillLines()
				for j = 1, numSkillLines do
					if GetSpellTabInfo then
						local name, texture, offset, numSpells = GetSpellTabInfo(j)
						for k = 1, numSpells do
							local id = k + offset
							local spellName, _, spelliD = GetSpellBookItemName(id, 'spell')
							if spelliD and IsSpellKnown(spelliD) then
								playerSpells[spelliD] = true
							end
						end
					elseif C_SpellBook and C_SpellBook.GetSpellBookSkillLineInfo then
						local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(j)
						local offset, numSlots = skillLineInfo.itemIndexOffset, skillLineInfo.numSpellBookItems
						for k = offset + 1, offset + numSlots do
							local name, subName = C_SpellBook.GetSpellBookItemName(k, Enum.SpellBookSpellBank.Player)
							local spellID = select(2,C_SpellBook.GetSpellBookItemType(k, Enum.SpellBookSpellBank.Player))
							if spellID and IsSpellKnown(spellID) then
								playerSpells[spellID] = true
							end
						end
					end
				end
			else
				local numTabs = GetNumSpellTabs()
				for j = 1, numTabs do
					if GetSpellTabInfo then
						local name, texture, offset, numSpells = GetSpellTabInfo(j)
						for k = 1, numSpells do
							local id = k + offset
						-- local spellName, _, spelliD = GetSpellBookItemName(id, 'spell')  --lnui
							if spelliD and IsSpellKnown(spelliD) then
								playerSpells[spelliD] = true
							end
						end
					elseif C_SpellBook and C_SpellBook.GetSpellBookSkillLineInfo then
						local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(j)
						local offset, numSlots = skillLineInfo.itemIndexOffset, skillLineInfo.numSpellBookItems
						for k = offset + 1, offset + numSlots do
							local name, subName = C_SpellBook.GetSpellBookItemName(k, Enum.SpellBookSpellBank.Player)
							local spellID = select(2,C_SpellBook.GetSpellBookItemType(k, Enum.SpellBookSpellBank.Player))
							if spellID and IsSpellKnown(spellID) then
								playerSpells[spellID] = true
							end
						end
					end
				end
			end
		end


		for spellId, auraDetails in pairs(auras) do

			local spellExists = GetSpellName(spellId)

			if spellExists and spellExists ~= "" then
				if filter == "HARMFUL" and DRList:GetCategoryBySpellID(IsClassic and auraDetails.name or spellId) then
					foundA.foundDRAuras[#foundA.foundDRAuras + 1] = auraDetails
				elseif playerSpells[spellId] then
					foundA.foundPlayerAuras[#foundA.foundPlayerAuras + 1] = auraDetails
				else
					foundA.foundNonPlayerAuras[#foundA.foundNonPlayerAuras + 1] = auraDetails
				end
			end
		end
	end



	self:CreateFakePlayers()
	self:Enable()
end

do
	local counter

	function BattleGroundEnemies:FillFakePlayerData(amount, mainFrame, role)
		for i = 1, amount do
			local name, classToken, specName

			if HasSpeccs then
				local randomSpec
				randomSpec = Data.RolesToSpec[role][math_random(1, #Data.RolesToSpec[role])]
				classToken = randomSpec.classToken
				specName = randomSpec.specName
			else
				classToken = Data.ClassList[math_random(1, #Data.ClassList)]
			end
			local nameprefix = mainFrame.PlayerType == self.consts.PlayerTypes.Enemies and "Enemy" or "Ally"
			name = L[nameprefix] .. counter .. "-Realm" .. counter

			mainFrame:AddPlayerToSource(self.consts.PlayerSources.FakePlayers, {
				name = name,
				raceName = nil,
				classToken = classToken,
				specName = specName,
				additionalData = {
					isFakePlayer = true,
					PlayerLevel = i == 1 and MaxLevel or math_random(MaxLevel - 10, MaxLevel - 1)
				}
			})
			counter = counter + 1
		end
	end

	function BattleGroundEnemies:CreateFakePlayers()
		local count = self.Testmode.PlayerCountTestmode or 5

		for number, mainFrame in pairs({ self.Allies, self.Enemies }) do
			local remaining = count
			if mainFrame == self.Allies then
				remaining = remaining - 1
			end
			mainFrame:BeforePlayerSourceUpdate(self.consts.PlayerSources.FakePlayers)

			local healerAmount = math_random(2, 3)
			healerAmount = math_min(healerAmount, remaining)
			remaining = remaining - healerAmount
			local tankAmount = math_random(1)
			tankAmount = math_min(tankAmount, remaining)
			remaining = remaining - tankAmount
			local damagerAmount = remaining

			counter = 1
			BattleGroundEnemies:FillFakePlayerData(healerAmount, mainFrame, "HEALER")
			BattleGroundEnemies:FillFakePlayerData(tankAmount, mainFrame, "TANK")
			BattleGroundEnemies:FillFakePlayerData(damagerAmount, mainFrame, "DAMAGER")

			mainFrame:AfterPlayerSourceUpdate()

			for name, playerButton in pairs(mainFrame.Players) do
				if IsRetail then
					playerButton.Covenant:UpdateCovenant(math_random(1, #Data.CovenantIcons))
				end
			end
		end
	end
end

local function fakePlayersTestmodeTicker()
	for number, mainFrame in pairs({ BattleGroundEnemies.Allies, BattleGroundEnemies.Enemies }) do
		mainFrame:OnTestmodeTick()
	end
end

local function fakePlayersEditmodeTicker()
	for number, mainFrame in pairs({ BattleGroundEnemies.Allies, BattleGroundEnemies.Enemies }) do
		mainFrame:OnEditmodeTick()
	end
end

local function setupFakePlayersEditmodeTicker()
	local lowestDrResetTime
	local drCatSpells = GetAllDrCategorySpells()
	for categoryName, spellIDs in pairs(drCatSpells) do
		local resetTime = DRList:GetResetTime(categoryName)
		if not lowestDrResetTime or resetTime < lowestDrResetTime then
			lowestDrResetTime = resetTime
		end
	end
	createFakePlayersTicker(lowestDrResetTime, fakePlayersEditmodeTicker)
end

local function setupFakePlayersTestmodeTicker()
	createFakePlayersTicker(1, fakePlayersTestmodeTicker)
end

function BattleGroundEnemies.ToggleTestmodeOnUpdate()
	local enabled = not BattleGroundEnemies.FakePlayersUpdateTicker
	if enabled then
		setupFakePlayersTestmodeTicker()
		BattleGroundEnemies:Information(L.FakeEventsEnabled)
	else
		stopFakePlayersTicker()
		BattleGroundEnemies:Information(L.FakeEventsDisabled)
	end
end

function BattleGroundEnemies:EnableTestMode()
	if InCombatLockdown() then
		return BattleGroundEnemies:Information(L.ErrorTestmodeInCombat)
	end
	self.Testmode.Active = true
	self:SetupTestmode()

	self.Allies:OnTestmodeEnabled()
	self.Enemies:OnTestmodeEnabled()
	self:Information(L.TestmodeEnabled)
end

function BattleGroundEnemies:DisableTestMode()
	self.Testmode.Active = false
	self:Information(L.TestmodeDisabled)
	self.Allies:OnTestmodeDisabled()
	self.Enemies:OnTestmodeDisabled()
	self:PLAYER_ENTERING_WORLD()
end

function BattleGroundEnemies.ToggleTestmode()
	if BattleGroundEnemies.Editmode.Active then
		BattleGroundEnemies:DisableEditmode()
	end
	if BattleGroundEnemies.Testmode.Active then
		BattleGroundEnemies:DisableTestMode()
	else
		BattleGroundEnemies:EnableTestMode()
	end
end

function BattleGroundEnemies:EnableEditmode()
	if InCombatLockdown() then
		return BattleGroundEnemies:Information(L.ErrorTestmodeInCombat)
	end
	self.Editmode.Active = true
	self:SetupTestmode()
	self:OnEditmodeEnabled()

	BattleGroundEnemies.EditMode.EditModeManager:OpenEditmode()
	self:Information(L.EditmodeEnabled)
	self:Information(L.EditModeIntroduction)
end

function BattleGroundEnemies:OnEditmodeEnabled()
	self.Allies:OnEditmodeEnabled()
	self.Enemies:OnEditmodeEnabled()
end

function BattleGroundEnemies:DisableEditmode()
	self.Editmode.Active = false
	self:Information(L.EditmodeDisabled)
	BattleGroundEnemies.EditMode.EditModeManager:CloseEditmode()
	self:PLAYER_ENTERING_WORLD()
end

function BattleGroundEnemies.ToggleEditmode()
	if BattleGroundEnemies.Testmode.Active then
		BattleGroundEnemies:DisableTestMode()
	end
	if BattleGroundEnemies.Editmode.Active then
		BattleGroundEnemies:DisableEditmode()
	else
		BattleGroundEnemies:EnableEditmode()
	end
end

function BattleGroundEnemies:DisableTestOrEditmode()
	if self.Editmode.Active then
		return self:DisableEditmode()
	end
	if self.Testmode.Active then
		return self:DisableTestMode()
	end
end


local RequestFrame = CreateFrame("Frame", nil, BattleGroundEnemies)
RequestFrame:Hide()
do
	local TimeSinceLastOnUpdate = 0
	local UpdatePeroid = 2
	local function RequestTicker(self, elapsed)
		TimeSinceLastOnUpdate = TimeSinceLastOnUpdate + elapsed
		if TimeSinceLastOnUpdate > UpdatePeroid then
			RequestBattlefieldScoreData()
			TimeSinceLastOnUpdate = 0
		end
	end
	RequestFrame:SetScript("OnUpdate", RequestTicker)
end



function BattleGroundEnemies:GetDebugFrame()
	if not self.DebugFrame then
		local f = FCF_OpenTemporaryWindow("FILTERED")
		f:SetMaxLines(2500)
		FCF_UnDockFrame(f);
		f:ClearAllPoints();
		f:SetPoint("CENTER", "UIParent", "CENTER", 0, 0);
		FCF_SetTabPosition(f, 0);
		f:Show();
		f.Tab = _G[f:GetName() .. "Tab"]
		f.Tab.conversationIcon:Hide()
		FCF_SetWindowName(f, "BGE_DebugFrame")
		self.DebugFrame = f
	end
	return self.DebugFrame
end

BattleGroundEnemies.ArenaIDToPlayerButton = {}


BattleGroundEnemies:RegisterEvent("PLAYER_LOGIN")

BattleGroundEnemies.GeneralEvents = {
	"UPDATE_BATTLEFIELD_SCORE",
	"COMBAT_LOG_EVENT_UNFILTERED",
	"UPDATE_MOUSEOVER_UNIT",
	"PLAYER_TARGET_CHANGED",
	"PLAYER_FOCUS_CHANGED",
	"ARENA_OPPONENT_UPDATE",
	"ARENA_CROWD_CONTROL_SPELL_UPDATE",
	"ARENA_COOLDOWNS_UPDATE",
	"RAID_TARGET_UPDATE",
	"UNIT_TARGET",
	"PLAYER_ALIVE",
	"PLAYER_UNGHOST",
	"UNIT_AURA",
	"UNIT_HEALTH",
	"UNIT_MAXHEALTH",
	"UNIT_POWER_FREQUENT",
	"PLAYER_REGEN_ENABLED"
}

BattleGroundEnemies.RetailEvents = {
	"UNIT_HEAL_PREDICTION",
	"UNIT_ABSORB_AMOUNT_CHANGED",
	"UNIT_HEAL_ABSORB_AMOUNT_CHANGED"
}

BattleGroundEnemies.ClassicEvents = {
	"UNIT_HEALTH_FREQUENT",
}

BattleGroundEnemies.WrathEvents = {
	"UNIT_HEALTH_FREQUENT"
}


function BattleGroundEnemies:RegisterEvents()
	for i = 1, #self.GeneralEvents do
		self:RegisterEvent(self.GeneralEvents[i])
	end
	if IsClassic then
		for i = 1, #self.ClassicEvents do
			self:RegisterEvent(self.ClassicEvents[i])
		end
	end
	if IsWrath then
		for i = 1, #self.WrathEvents do
			self:RegisterEvent(self.WrathEvents[i])
		end
	end
	if IsRetail then
		for i = 1, #self.RetailEvents do
			self:RegisterEvent(self.RetailEvents[i])
		end
	end
end

function BattleGroundEnemies:UnregisterEvents()
	for i = 1, #self.GeneralEvents do
		self:UnregisterEvent(self.GeneralEvents[i])
	end
	if IsClassic then
		for i = 1, #self.ClassicEvents do
			self:UnregisterEvent(self.ClassicEvents[i])
		end
	end
	if IsWrath then
		for i = 1, #self.WrathEvents do
			self:UnregisterEvent(self.WrathEvents[i])
		end
	end
	if IsRetail then
		for i = 1, #self.RetailEvents do
			self:UnregisterEvent(self.RetailEvents[i])
		end
	end
end

local function EnableShadowColor(fontString, enableShadow, shadowColor)
	if shadowColor then fontString:SetShadowColor(unpack(shadowColor)) end
	if enableShadow then
		fontString:SetShadowOffset(1, -1)
	else
		fontString:SetShadowOffset(0, 0)
	end
end

function BattleGroundEnemies.CropImage(texture, width, height, hasTexcoords)
	local left, right, top, bottom = 0.075, 0.925, 0.075, 0.925
	local ratio = height / width
	if ratio > 1 then --crop the sides
		ratio = 1 / ratio
		texture:SetTexCoord((left) + ((1 - ratio) / 2), right - ((1 - ratio) / 2), top, bottom)
	elseif ratio == 1 then
		texture:SetTexCoord(left, right, top, bottom)
	else
		-- crop the height
		texture:SetTexCoord(left, right, top + ((1 - ratio) / 2), bottom - ((1 - ratio) / 2))
	end
end

local function ApplyFontStringSettings(fs, settings, isCooldown)
	local globals = Mixin({}, BattleGroundEnemies.db.profile.Text)
	if isCooldown then
		globals = Mixin({}, globals, BattleGroundEnemies.db.profile.Cooldown)
	end

	local configTable = Mixin({}, globals, settings)

	fs:SetFont(LSM:Fetch("font", configTable.Font), configTable.FontSize, configTable.FontOutline)

	fs:GetRect()
	fs:GetStringHeight()
	fs:GetStringWidth()

	if configTable.JustifyH then
		fs:SetJustifyH(configTable.JustifyH)
	end

	if configTable.JustifyV then
		fs:SetJustifyV(configTable.JustifyV)
	end

	if configTable.WordWrap ~= nil then
		fs:SetWordWrap(configTable.WordWrap)
	end

	if configTable.FontColor then
		fs:SetTextColor(unpack(configTable.FontColor))
	end

	fs:EnableShadowColor(configTable.EnableShadow, configTable.ShadowColor)
end

local function ApplyCooldownSettings(self, config, cdReverse, swipeColor)
	local configTable = Mixin({}, BattleGroundEnemies.db.profile.Cooldown, config)
	self:SetReverse(cdReverse)
	self:SetDrawSwipe(configTable.DrawSwipe)
	self:SetDrawEdge(configTable.DrawSwipe)
	if swipeColor then self:SetSwipeColor(unpack(swipeColor)) end
	self:SetHideCountdownNumbers(not configTable.ShowNumber)
	if self.Text then
		self.Text:ApplyFontStringSettings(config, true)
	end
end

function BattleGroundEnemies.MyCreateFontString(parent)
	local fontString = parent:CreateFontString(nil, "OVERLAY")
	fontString.ApplyFontStringSettings = ApplyFontStringSettings
	fontString.EnableShadowColor = EnableShadowColor
	fontString:SetDrawLayer('OVERLAY', 2)
	return fontString
end

function BattleGroundEnemies.GrabFontString(frame)
	for _, region in pairs { frame:GetRegions() } do
		if region:GetObjectType() == "FontString" then
			return region
		end
	end
end

function BattleGroundEnemies.AttachCooldownSettings(cooldown)
	cooldown.ApplyCooldownSettings = ApplyCooldownSettings
	local fontstring = BattleGroundEnemies.GrabFontString(cooldown)
	if fontstring then
		cooldown.Text = fontstring
		cooldown.Text.ApplyFontStringSettings = ApplyFontStringSettings
		cooldown.Text.EnableShadowColor = EnableShadowColor
	end
end

function BattleGroundEnemies.MyCreateCooldown(parent)
	local cooldown = CreateFrame("Cooldown", nil, parent)
	cooldown:SetAllPoints()
	cooldown:SetSwipeTexture('Interface/Buttons/WHITE8X8')

	BattleGroundEnemies.AttachCooldownSettings(cooldown)

	return cooldown
end

function BattleGroundEnemies:Disable()
	BattleGroundEnemies:Debug("BattleGroundEnemies disabled")
	self.enabled = false
	self:UnregisterEvents()
	self:Hide()
	RequestFrame:Hide()
	stopFakePlayersTicker()
	self.Allies:Disable()
	self.Enemies:Disable()
end

function BattleGroundEnemies:Enable()
	BattleGroundEnemies:Debug("BattleGroundEnemies enabled")
	self.enabled = true

	self:RegisterEvents()
	if BattleGroundEnemies:IsTestmodeOrEditmodeActive() then
		if self.Editmode.Active then
			setupFakePlayersEditmodeTicker()
		else
			setupFakePlayersTestmodeTicker()
		end
		RequestFrame:Hide()
	else
		RequestFrame:Show()
		stopFakePlayersTicker()
	end
	self:Show()
	self.Allies:CheckEnableState()
	self.Enemies:CheckEnableState()
end



do
	local function PVPMatchScoreboard_OnHide()
		if PVPMatchScoreboard.selectedTab ~= 1 then
			SetBattlefieldScoreFaction()
		end
	end



	function BattleGroundEnemies:PLAYER_LOGIN()
		self.UserDetails = {
			PlayerName = UnitName("player"),
			PlayerClass = select(2, UnitClass("player")),
			isGroupLeader = UnitIsGroupLeader("player"),
			isGroupAssistant = UnitIsGroupAssistant("player"),
			unit = "player",
			GUID = UnitGUID("player")
		}


		self.db = LibStub("AceDB-3.0"):New("BattleGroundEnemiesDB", Data.defaultSettings, true)

		self.db.RegisterCallback(self, "OnProfileChanged", "ProfileChanged")
		self.db.RegisterCallback(self, "OnProfileCopied", "ProfileChanged")
		self.db.RegisterCallback(self, "OnProfileReset", "ProfileReset")

		if self.db.profile then
			if self.db.profile.DebugToSV_ResetOnPlayerLogin then
				self.db.profile.log = nil
			end
		end

		BattleGroundEnemies:UpgradeProfiles(self.db)

		BattleGroundEnemies:ApplyAllSettings()

		LibChangelog:Register(AddonName, Data.changelog, self.db.profile, "lastReadVersion", "onlyShowWhenNewVersion")
		-- LibChangelog:ShowChangelog(AddonName)--lnui


		if LGIST then
			LGIST.RegisterCallback(BattleGroundEnemies.Allies, "GroupInSpecT_Update")

			local myCachedSpecInfo = LGIST:GetCachedInfo(self.UserDetails.GUID)
			if myCachedSpecInfo then
				self.specCache[self.UserDetails.GUID] = myCachedSpecInfo.spec_name_localized
			end
		end



		self:RegisterEvent("GROUP_ROSTER_UPDATE")
		self:RegisterEvent("PLAYER_ENTERING_WORLD")
		self:RegisterEvent("PARTY_LEADER_CHANGED")

		self:SetupOptions()

		AceConfigDialog:SetDefaultSize("BattleGroundEnemies", 800, 700)

		AceConfigDialog:AddToBlizOptions("BattleGroundEnemies", "BattleGroundEnemies")

		if PVPMatchScoreboard then
			PVPMatchScoreboard:HookScript("OnHide", PVPMatchScoreboard_OnHide)
		end

		self:GROUP_ROSTER_UPDATE()

		self:UnregisterEvent("PLAYER_LOGIN")
	end
end

function BattleGroundEnemies:NotifyChange()
	AceConfigRegistry:NotifyChange("BattleGroundEnemies")
	self:ProfileChanged()
end

function BattleGroundEnemies:ProfileChanged()
	self:UpgradeProfile(self.db.profile, self.db:GetCurrentProfile())
	self:SetupOptions()
	self:ApplyAllSettings()
end

function BattleGroundEnemies:ProfileReset()
	self:SetCurrentDbVerion(self.db.profile)
	BattleGroundEnemies:NotifyChange()
end

local timer = nil
function BattleGroundEnemies:ApplyAllSettingsDebounce()
	if timer then timer:Cancel() end
	timer = CTimerNewTicker(0.2, function()
		BattleGroundEnemies:ApplyAllSettings()
		timer = nil
	end, 1)
end

local playerCountChangedTimer = nil
function BattleGroundEnemies:TestModePlayerCountChanged(value)
	if playerCountChangedTimer then playerCountChangedTimer:Cancel() end
	self.Testmode.PlayerCountTestmode = value
	playerCountChangedTimer = CTimerNewTicker(0.2, function()
		if self:IsTestmodeOrEditmodeActive() then
			self:CreateFakePlayers()
		end
		if self.Editmode.Active then
			self:OnEditmodeEnabled()
			BattleGroundEnemies.EditMode.EditModeManager:OpenEditmode()
		end
		playerCountChangedTimer = nil
	end, 1)
end



function BattleGroundEnemies:ApplyAllSettings()
	BattleGroundEnemies.Allies:SelectPlayerCountProfile(true)
	BattleGroundEnemies.Enemies:SelectPlayerCountProfile(true)
	BattleGroundEnemies:ToggleArenaFrames()
	BattleGroundEnemies:ToggleRaidFrames()
end

local function stringifyMultitArgs(...)
	local args = { ... }
	local text = ""

	for i = 1, #args do
		text = text .. " " .. tostring(args[i])
	end
	return text
end

local function getTimestamp()
	local timestampFormat = "[%I:%M:%S] "
	local stamp = BetterDate(timestampFormat, time())
	return stamp
end

local sentDebugMessages = {}
function BattleGroundEnemies:OnetimeDebug(...)
	local message = table.concat({ ... }, ", ")
	if sentDebugMessages[message] then return end
	sentDebugMessages[message] = true
	self:Debug(...)
end

function BattleGroundEnemies:Debug(...)
	if not self.db then return end
	if not self.db.profile then return end
	if not self.db.profile.Debug then return end

	self:OnetimeInformation("Debugging is enabled. Depending on the amount of messages or debug settings it can cause decrased performance. Please disable it after you are done debugging.")

	if self.db.profile.DebugToChat then
		if not self.DebugFrame then
			self.DebugFrame = self:GetDebugFrame()
		end

		local text
		if self.db.profile.DebugToChat_AddTimestamp then
			text = stringifyMultitArgs(getTimestamp(), ...)
		else
			text = stringifyMultitArgs(...)
		end

		self.DebugFrame:AddMessage(text)
	end

	if self.db.profile.DebugToSV then
		self.db.profile.log = self.db.profile.log or {}
		local t = { ... }

		table.insert(self.db.profile.log, {[getTimestamp()] = t })
	end
end

function BattleGroundEnemies:EnableDebugging()
	self.db.profile.Debug = true
	self:NotifyChange()
end

local sentMessages = {}
function BattleGroundEnemies:OnetimeInformation(...)
	local message = table.concat({ ... }, ", ")
	if sentMessages[message] then return end
	print("|cff0099ffBattleGroundEnemies:|r", message)
	sentMessages[message] = true
end

function BattleGroundEnemies:Information(...)
	print("|cff0099ffBattleGroundEnemies:|r", ...)
end

function BattleGroundEnemies:ARENA_OPPONENT_UPDATE(unitID, unitEvent)
	BattleGroundEnemies:Debug("ARENA_OPPONENT_UPDATE", unitID, unitEvent, UnitName(unitID))
	self:Debug("ARENA_OPPONENT_UPDATE", unitID, unitEvent, UnitName(unitID))

	if unitEvent == "cleared" then
		local playerButton = self.ArenaIDToPlayerButton[unitID]
		if playerButton then

			self.ArenaIDToPlayerButton[unitID] = nil
			playerButton.ObjectiveAndRespawn:Reset()

			if playerButton.PlayerIsEnemy then
				playerButton:UpdateEnemyUnitID("Arena", false)
			end
			playerButton:DispatchEvent("ArenaOpponentHidden")
		end
	end
	self:ThrottleUpdateArenaPlayers()
end

function BattleGroundEnemies:GetPlayerbuttonByUnitID(unitID)
	local uName = GetUnitName(unitID, true)
	return self.Enemies.Players[uName] or self.Allies.Players[uName]
end

function BattleGroundEnemies:GetPlayerbuttonByName(name)
	return self.Enemies.Players[name] or self.Allies.Players[name]
end

function BattleGroundEnemies:GetPlayerbuttonByGUID(GUID)
	local guidData = self.PlayerGUIDs[GUID]
	if not guidData then return end

	return self:GetPlayerbuttonByName(guidData.name)
end

local CombatLogevents = {}
BattleGroundEnemies.CombatLogevents = CombatLogevents


function CombatLogevents.SPELL_AURA_REFRESH(self, srcGUID, srcName, destGUID, destName, spellId, spellName, auraType, amount)
	local playerButton = self:GetPlayerbuttonByGUID(destGUID)
	if playerButton then
		playerButton:AuraRemoved(spellId, spellName)
	end
end

function CombatLogevents.SPELL_AURA_REMOVED(self, srcGUID, srcName, destGUID, destName, spellId, spellName, auraType)
	local playerButton = self:GetPlayerbuttonByGUID(destGUID)
	if playerButton then
		playerButton:AuraRemoved(spellId, spellName)
	end
end

function CombatLogevents.SPELL_CAST_SUCCESS(self, srcGUID, srcName, destGUID, destName, spellId)
	local playerButton
	if srcGUID then
		playerButton = self:GetPlayerbuttonByGUID(srcGUID)
	else
		if srcName then
			playerButton = self:GetPlayerbuttonByName(srcName)
		end
	end
	if playerButton and playerButton.isShown then
		playerButton:DispatchEvent("SPELL_CAST_SUCCESS", srcGUID, srcName, destGUID, destName, spellId)

		local defaultInterruptDuration = Data.Interruptdurations[spellId]
		if defaultInterruptDuration then
			if playerButton.unitID then
				if UnitExists(playerButton.unitID) then
					local _, _, _, _, _, _, _, notInterruptible = UnitChannelInfo(playerButton.unitID)
					if notInterruptible == false then
						playerButton:DispatchEvent("GotInterrupted", spellId, defaultInterruptDuration)
					end
				end
			end
		end
	end
end

function CombatLogevents.SPELL_INTERRUPT(self, srcGUID, srcName, destGUID, destName, spellId, _, _)
	local playerButton = self:GetPlayerbuttonByGUID(destGUID)
	if playerButton and playerButton.isShown then
		local defaultInterruptDuration = Data.Interruptdurations[spellId]
		if defaultInterruptDuration then
			playerButton:DispatchEvent("GotInterrupted", spellId, defaultInterruptDuration)
		end
	end
end

CombatLogevents.Counter = {}
function CombatLogevents.UNIT_DIED(self, srcGUID, srcName, destGUID, destName, _, _, _)
	local playerButton = self:GetPlayerbuttonByGUID(destGUID)
	if playerButton then
		playerButton:UpdateHealth(nil, 0, 1)
	end
end

function BattleGroundEnemies:UpdateEnemiesFromCombatlogScanning()
	self.Enemies:BeforePlayerSourceUpdate(self.consts.PlayerSources.CombatLog)
	for guid, data in pairs(self.PlayerGUIDs) do
		if data.IsEnemy then
			if self.Allies.Players[data.name] then
				data.IsEnemy = false
			else
				local scoreInfo
				if C_PvP and C_PvP.GetScoreInfoByPlayerGuid then
					scoreInfo = C_PvP.GetScoreInfoByPlayerGuid(guid)
				end

				self.Enemies:AddPlayerToSource(self.consts.PlayerSources.CombatLog, {
					name = data.name,
					raceName = data.race,
					classToken = data.classToken,
					specName = scoreInfo and scoreInfo.talentSpec,
				})
			end
		end
	end

	self.Enemies:AfterPlayerSourceUpdate()
end

local UpdateEnemmiesFoundByGUIDTicker = nil
function BattleGroundEnemies:SearchGUIDForPlayers(GUID)
	if not GUID then return end
	if GUID == "" then return end
	if self.SearchedGUIDs[GUID] then return end

	self.SearchedGUIDs[GUID] = true

	if self.PlayerGUIDs[GUID] then return end



	local localizedClass, englishClass, localizedRace, englishRace, sex, name, realm = GetPlayerInfoByGUID(GUID)

	if not localizedClass then return end

	if realm and realm ~= "" then
		name = name .. "-" .. realm
	end
	local ambiguatedName = Ambiguate(name, "none")
	local isEnemy = false

	self.PlayerGUIDs[GUID] = {
		name = ambiguatedName,
		race = localizedRace,
		classToken = englishClass,
	}

	if not self.Allies.Players[ambiguatedName] then
		self.PlayerGUIDs[GUID].IsEnemy = true
		if UpdateEnemmiesFoundByGUIDTicker then UpdateEnemmiesFoundByGUIDTicker:Cancel() end -- use a timer to apply changes after 1 second, this prevents from too many updates after each player is found

		UpdateEnemmiesFoundByGUIDTicker = CTimerNewTicker(1, function()
			BattleGroundEnemies:UpdateEnemiesFromCombatlogScanning()
			UpdateEnemmiesFoundByGUIDTicker = nil
		end, 1)
	end
end


function BattleGroundEnemies:COMBAT_LOG_EVENT_UNFILTERED()
	local timestamp, subevent, hide, srcGUID, srcName, srcF1, srcF2, destGUID, destName, destF1, destF2, spellId, spellName, spellSchool, auraType = CombatLogGetCurrentEventInfo()
	self:SearchGUIDForPlayers(srcGUID)
	self:SearchGUIDForPlayers(destGUID)

	local covenantID = Data.CovenantSpells[spellId]
	if covenantID then
		local playerButton = self:GetPlayerbuttonByGUID(srcGUID)
		if playerButton then
			playerButton.Covenant:UpdateCovenant(covenantID)
		end
	end
	if CombatLogevents[subevent] then

		return CombatLogevents[subevent](self, srcGUID, srcName, destGUID, destName, spellId, spellName, auraType)
	end
end

local function IamTargetcaller()
	if BattleGroundEnemies.UserDetails.isGroupLeader then
		return #BattleGroundEnemies.Allies.assistants == 0
	else
		return BattleGroundEnemies.UserDetails.isGroupAssistant
	end
end

function BattleGroundEnemies:HandleTargetChanged(newTarget)
	BattleGroundEnemies:Debug("playerButton target", GetUnitName("target", true))
	if BattleGroundEnemies.currentTarget then
		if BattleGroundEnemies.currentTarget.PlayerIsEnemy then
			BattleGroundEnemies.currentTarget:UpdateEnemyUnitID("Target", false)
		end
		if self.UserButton then
			self.UserButton:IsNoLongerTarging(BattleGroundEnemies.currentTarget)
		end
		BattleGroundEnemies.currentTarget.MyTarget:Hide()
	end

	if newTarget then
		if self.UserButton then
			if newTarget.PlayerIsEnemy then
				newTarget:UpdateEnemyUnitID("Target", "target")
			end
			self.UserButton:IsNowTargeting(newTarget)
		end
		newTarget.MyTarget:Show()
		BattleGroundEnemies.currentTarget = newTarget


		if BattleGroundEnemies.states.isRatedBG and self.db.profile.RBG.TargetCalling_SetMark and IamTargetcaller() then -- i am the target caller
			SetRaidTarget("target", 8)
		end
	else
		BattleGroundEnemies.currentTarget = false
	end
end

function BattleGroundEnemies:PLAYER_TARGET_CHANGED()
	self:HandleTargetChanged(self:GetPlayerbuttonByUnitID("target"))
end

function BattleGroundEnemies:HandleFocusChanged(newFocus)

	if BattleGroundEnemies.currentFocus then
		if BattleGroundEnemies.currentFocus.PlayerIsEnemy then
			BattleGroundEnemies.currentFocus:UpdateEnemyUnitID("Focus", false)
		end
		BattleGroundEnemies.currentFocus.MyFocus:Hide()
	end
	if newFocus then
		if newFocus.PlayerIsEnemy then
			newFocus:UpdateEnemyUnitID("Focus", "focus")
		end
		newFocus.MyFocus:Show()
		BattleGroundEnemies.currentFocus = newFocus
	else
		BattleGroundEnemies.currentFocus = false
	end
end

function BattleGroundEnemies:PLAYER_FOCUS_CHANGED()
	self:HandleFocusChanged(self:GetPlayerbuttonByUnitID("focus"))
end



function BattleGroundEnemies:UPDATE_MOUSEOVER_UNIT()
	local enemyButton = self.Enemies:GetPlayerbuttonByUnitID("mouseover")
	if enemyButton then
		enemyButton:UpdateAll("mouseover")
	end
end

function BattleGroundEnemies:ARENA_CROWD_CONTROL_SPELL_UPDATE(unitID, ...)
	local playerButton = self:GetPlayerbuttonByUnitID(unitID)
	if not playerButton then playerButton = self:GetPlayerbuttonByName(unitID) end
	if playerButton then
		local spellId, itemID = ...
		playerButton.Trinket:DisplayTrinket(spellId, itemID)
	end

end

function BattleGroundEnemies:ARENA_COOLDOWNS_UPDATE(unitID)
	if unitID then
		local playerButton = self:GetPlayerbuttonByUnitID(unitID)
		if playerButton then
			playerButton:UpdateCrowdControl(unitID)
		end
	else
		for i = 1, 5 do
			unitID = "arena" .. i
			local playerButton = self:GetPlayerbuttonByUnitID(unitID)
			if playerButton then
				playerButton:UpdateCrowdControl(unitID)
			end
		end
	end
end

function BattleGroundEnemies:RAID_TARGET_UPDATE()
	for name, playerButton in pairs(self.Allies.Players) do
		playerButton:UpdateRaidTargetIcon()
	end
	for name, playerButton in pairs(self.Enemies.Players) do
		playerButton:UpdateRaidTargetIcon()
	end
end

function BattleGroundEnemies:UNIT_AURA(unitID, isFullUpdate, updatedAuraInfos)
	local playerButton = self:GetPlayerbuttonByUnitID(unitID)
	if playerButton then
		playerButton:UNIT_AURA(unitID, isFullUpdate, updatedAuraInfos)
	end
end

function BattleGroundEnemies:UNIT_HEALTH(unitID)
	local playerButton = self:GetPlayerbuttonByUnitID(unitID)
	if playerButton then
		playerButton:UNIT_HEALTH(unitID)
	end
end

BattleGroundEnemies.UNIT_HEALTH_FREQUENT = BattleGroundEnemies
	.UNIT_HEALTH
BattleGroundEnemies.UNIT_MAXHEALTH = BattleGroundEnemies.UNIT_HEALTH
BattleGroundEnemies.UNIT_HEAL_PREDICTION = BattleGroundEnemies.UNIT_HEALTH
BattleGroundEnemies.UNIT_ABSORB_AMOUNT_CHANGED = BattleGroundEnemies.UNIT_HEALTH
BattleGroundEnemies.UNIT_HEAL_ABSORB_AMOUNT_CHANGED = BattleGroundEnemies.UNIT_HEALTH


function BattleGroundEnemies:UNIT_POWER_FREQUENT(unitID, powerToken)
	local playerButton = self:GetPlayerbuttonByUnitID(unitID)
	if playerButton then
		playerButton:UNIT_POWER_FREQUENT(unitID, powerToken)
	end
end

BattleGroundEnemies.PendingUpdates = {}
function BattleGroundEnemies:QueueForUpdateAfterCombat(tbl, funcName)
	for i = 1, #BattleGroundEnemies.PendingUpdates do
		local pendingUpdate = BattleGroundEnemies.PendingUpdates[i]
		if pendingUpdate.tbl == tbl and pendingUpdate.funcName == funcName then return end
	end

	table.insert(self.PendingUpdates, { tbl = tbl, funcName = funcName })
end

function BattleGroundEnemies:PLAYER_REGEN_ENABLED()
	for i = 1, #self.PendingUpdates do
		local tbl = self.PendingUpdates[i].tbl
		local funcName = self.PendingUpdates[i].funcName
		tbl[funcName](tbl)
	end
	wipe(self.PendingUpdates)
end

function BattleGroundEnemies:PlayerAlive()
	for allyName, allyButton in pairs(self.Allies.Players) do
		allyButton:UpdateTarget()
	end
	self.states.userIsAlive = true
end

function BattleGroundEnemies:PLAYER_ALIVE()
	if UnitIsGhost("player") then
		self.states.userIsAlive = false
	else
		self:PlayerAlive()
	end
end

function BattleGroundEnemies:UNIT_TARGET(unitID)
	local playerButton = self:GetPlayerbuttonByUnitID(unitID)


	if playerButton and playerButton ~= self.UserButton then
		playerButton:UpdateTarget()
	end
end

local function changeVisibility(frame, visible)
	if visible then
		frame:SetAlpha(1)
		frame:SetScale(1)
	else
		frame:SetAlpha(0)
		frame:SetScale(0.001)
	end
end

local function disableArenaFrames()
	if ArenaEnemyFrames then
		if ArenaEnemyFrames_Disable then
			ArenaEnemyFrames_Disable(ArenaEnemyFrames)
		end
	elseif ArenaEnemyFramesContainer then
		changeVisibility(ArenaEnemyFramesContainer, false)
	end
	if CompactArenaFrame then
		changeVisibility(CompactArenaFrame, false)
	end
end

local function checkEffectiveEnableStateForArenaFrames()
	if ArenaEnemyFrames then
		if ArenaEnemyFrames_CheckEffectiveEnableState then
			ArenaEnemyFrames_CheckEffectiveEnableState(ArenaEnemyFrames)
		end
	elseif ArenaEnemyFramesContainer then
		changeVisibility(ArenaEnemyFramesContainer, true)
	end
	if CompactArenaFrame then
		changeVisibility(CompactArenaFrame, true)
	end
end

function BattleGroundEnemies:ResetCombatLogScanniningTables()
	self.SearchedGUIDs = {}
	self.PlayerGUIDs = {}
end

function BattleGroundEnemies:ToggleArenaFrames()
	if InCombatLockdown() then return self:QueueForUpdateAfterCombat(self, "ToggleArenaFrames") end
	if (BattleGroundEnemies.states.isInArena and self.db.profile.DisableArenaFramesInArena) or (BattleGroundEnemies.states.isInBattleground and self.db.profile.DisableArenaFramesInBattleground) then return disableArenaFrames() end

	checkEffectiveEnableStateForArenaFrames()
end

local function restoreShowRaidFrameCVar()
	if not previousCvarRaidOptionIsShown then return end
	SetCVar("raidOptionIsShown", previousCvarRaidOptionIsShown)
end

local function disableRaidFrames()
	if previousCvarRaidOptionIsShown == nil then
		previousCvarRaidOptionIsShown =  GetCVar("raidOptionIsShown")
	end
	SetCVar("raidOptionIsShown", false)
end

function BattleGroundEnemies:ToggleRaidFrames()
	if (BattleGroundEnemies.states.isInArena and self.db.profile.DisableRaidFramesInArena) or (BattleGroundEnemies.states.isInBattleground and self.db.profile.DisableRaidFramesInBattleground) then return disableRaidFrames() end

	restoreShowRaidFrameCVar()
end

local UpdateArenaPlayersTicker

function BattleGroundEnemies:ThrottleUpdateArenaPlayers()
	if UpdateArenaPlayersTicker then UpdateArenaPlayersTicker:Cancel() end

	UpdateArenaPlayersTicker = CTimerNewTicker(0.5, function()
		BattleGroundEnemies:UpdateArenaPlayers()
		UpdateArenaPlayersTicker = nil
	end, 1)
end

function BattleGroundEnemies:UpdateArenaPlayers()
	BattleGroundEnemies:Debug("UpdateArenaPlayers")
	self.Enemies:CreateArenaEnemies()

	if #BattleGroundEnemies.Enemies.CurrentPlayerOrder > 1 or #BattleGroundEnemies.Allies.CurrentPlayerOrder > 1 then
		for i = 1, GetNumArenaOpponents() do
			local unitID = "arena" .. i
			BattleGroundEnemies:Debug(unitID, UnitName(unitID))
			local playerButton = BattleGroundEnemies:GetPlayerbuttonByUnitID(unitID)
			if playerButton then
				BattleGroundEnemies:Debug("Button exists for", unitID)
				playerButton:ArenaOpponentShown(unitID)
			end
		end
	else
		C_Timer.After(2, function() self:UpdateArenaPlayers() end)
	end
end

function BattleGroundEnemies:CheckForArenaEnemies()
	BattleGroundEnemies:Debug("CheckForArenaEnemies")

	self:Debug(GetNumArenaOpponents())
	if GetNumArenaOpponents() == 0 then
		C_Timer.After(2, function() self:ThrottleUpdateArenaPlayers() end)
	else
		self:ThrottleUpdateArenaPlayers()
	end
end

BattleGroundEnemies.PLAYER_UNGHOST = BattleGroundEnemies.PlayerAlive


function BattleGroundEnemies:UpdateMapID(forceMapId)
	local mapID = forceMapId or GetBestMapForUnit('player')
	BattleGroundEnemies:Debug("UpdateMapID", mapID)

	if mapID and mapID ~= -1 and mapID ~= 0 then
		self.states.battlegroundBuff = Data.BattlegroundspezificBuffs[mapID]
		self.states.battleGroundDebuffs = Data.BattlegroundspezificDebuffs[mapID]
		self.states.currentMapID = mapID
	else
		self.states.battleGroundDebuffs = false
		self.states.battlegroundBuff = false
		self.states.currentMapID = false
		C_Timer.After(2, function()
			self:UpdateMapID()
		end)
	end
end

local function parseBattlefieldScore(index)
	BattleGroundEnemies:Debug("parseBattlefieldScore", index)
	local result
	if C_PvP and C_PvP.GetScoreInfo then
		local scoreInfo = C_PvP.GetScoreInfo(index)

		if not scoreInfo then return end
		if not type(scoreInfo) == "table" then return end
		result = scoreInfo
	else
		local _, name, faction, race, classToken, specName
		if HasSpeccs then
			BattleGroundEnemies:Debug("HasSpeccs")
			name, _, _, _, _, faction, race, _, classToken, _, _, _, _, _, _, specName = GetBattlefieldScore(index)
		else
			name, _, _, _, _, faction, _, race, _, classToken = GetBattlefieldScore(index)
		end
		result = {
			name = name,
			faction = faction,
			raceName = race,
			classToken = classToken,
			talentSpec = specName
		}
	end
	return result
end

function BattleGroundEnemies:SetAllyFaction(allyFaction)
	BattleGroundEnemies:Debug("SetAllyFaction", allyFaction)
	self.EnemyFaction = allyFaction == 0 and 1 or 0
	self.AllyFaction = allyFaction
end



function BattleGroundEnemies:UPDATE_BATTLEFIELD_SCORE()
	BattleGroundEnemies:Debug("UPDATE_BATTLEFIELD_SCORE")
	self:SetAllyFaction(self.AllyFaction or 0) --set fallback value

	local _, _, _, _, numEnemies = GetBattlefieldTeamInfo(self.EnemyFaction)
	local _, _, _, _, numAllies = GetBattlefieldTeamInfo(self.AllyFaction)

	self:Debug("numEnemies:", numEnemies)
	self:Debug("numAllies:", numAllies)

	if numEnemies then
		self.Enemies:SetRealPlayerCount(numEnemies)
	end

	if numAllies then
		self.Allies:SetRealPlayerCount(numAllies)
	end

	local battlefieldScores = {}
	local numScores = GetNumBattlefieldScores()
	BattleGroundEnemies:Debug("numScores", numScores)
	for i = 1, numScores do
		local score = parseBattlefieldScore(i)
		if score then
			table.insert(battlefieldScores, score)
		end
	end

	BattleGroundEnemies:Debug("battlefieldScores", battlefieldScores)

	for i = 1, #battlefieldScores do
		local score = battlefieldScores[i]
		local name = score.name
		local faction = score.faction

		if name == self.UserDetails.PlayerName and faction == self.EnemyFaction then
			self:SetAllyFaction(self.EnemyFaction)
		end
	end

	BattleGroundEnemies.Enemies:BeforePlayerSourceUpdate(self.consts.PlayerSources.Scoreboard)
	BattleGroundEnemies.Allies:BeforePlayerSourceUpdate(self.consts.PlayerSources.Scoreboard)

	for i = 1, #battlefieldScores do
		local score = battlefieldScores[i]

		local faction = score.faction
		local name = score.name
		local classToken = score.classToken

		local t
		if faction and name and classToken then
			if faction == self.EnemyFaction then
				t = BattleGroundEnemies.Enemies
			else
				t = BattleGroundEnemies.Allies
			end
			t:AddPlayerToSource(self.consts.PlayerSources.Scoreboard, score)
		end
	end
	BattleGroundEnemies.Enemies:AfterPlayerSourceUpdate()
	BattleGroundEnemies.Allies:AfterPlayerSourceUpdate()
end



function BattleGroundEnemies:GROUP_ROSTER_UPDATE()
	self.Allies:BeforePlayerSourceUpdate(self.consts.PlayerSources.GroupMembers)
	self.Allies.groupLeader = nil
	self.Allies.assistants = {}


	self:RequestEverythingFromGroupmembers()

	local numGroupMembers = GetNumGroupMembers()
	self.Allies:SetRealPlayerCount(numGroupMembers)

	if IsInRaid() then
		for i = 1, numGroupMembers do
			local name, rank, subgroup, level, localizedClass, classToken, zone, online, isDead, role, isML, combatRole =
				GetRaidRosterInfo(i)

			if name and name ~= self.UserDetails.PlayerName and rank and classToken then
				self.Allies:AddGroupMember(name, rank == 2, rank == 1, classToken, "raid" .. i)
			end
		end
	else
		for i = 1, numGroupMembers do
			local unitID = "party" .. i
			local name = GetUnitName(unitID, true)

			local classToken = select(2, UnitClass(unitID))

			if name and classToken then
				self.Allies:AddGroupMember(name, UnitIsGroupLeader(unitID), UnitIsGroupAssistant(unitID), classToken,
					unitID)
			end
		end
	end

	self.UserDetails.isGroupLeader = UnitIsGroupLeader("player")
	self.UserDetails.isGroupAssistant = UnitIsGroupAssistant("player")
	self.Allies:AddGroupMember(self.UserDetails.PlayerName, self.UserDetails.isGroupLeader,
		self.UserDetails.isGroupAssistant, self.UserDetails.PlayerClass, "player")
	self.Allies:AfterPlayerSourceUpdate()
	self.Allies:UpdateAllUnitIDs()
end

BattleGroundEnemies.PARTY_LEADER_CHANGED = BattleGroundEnemies.GROUP_ROSTER_UPDATE


function BattleGroundEnemies:PLAYER_ENTERING_WORLD()
	BattleGroundEnemies:Debug("PLAYER_ENTERING_WORLD")
	self:ResetCombatLogScanniningTables()
	self:DisableTestOrEditmode()
	

	self.Enemies:RemoveAllPlayersFromAllSources()
	self.Allies:RemoveAllPlayersFromSource(self.consts.PlayerSources.Scoreboard)
	local _, zone = IsInInstance()
	BattleGroundEnemies:Debug("zone", zone)
	if zone == "pvp" or zone == "arena" then
		if GetBattlefieldArenaFaction then
			self:SetAllyFaction(GetBattlefieldArenaFaction())
		else
			self:SetAllyFaction(1)
		end

		if zone == "arena" then
			BattleGroundEnemies.states.isInArena = true
		else
			BattleGroundEnemies.states.isInBattleground = true
			if HasRBG then
				C_Timer.After(5,
					function()
						self.states.isRatedBG = IsRatedBattleground()
						self.states.isSoloRBG = C_PvP and C_PvP.IsSoloRBG and C_PvP.IsSoloRBG()

						self:UPDATE_BATTLEFIELD_SCORE()
					end)
			end
		end

		self:Enable()
		self.states.userIsAlive = true
	else
		BattleGroundEnemies.states.isInArena = false
		BattleGroundEnemies.states.isInBattleground = false
		self:Disable()
	end

	self:UpdateMapID()
	self:ToggleArenaFrames()
	self:ToggleRaidFrames()
end
