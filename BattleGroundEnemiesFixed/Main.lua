






local Data = select(2, ...)
local Database = Data.Database
local print = Data.print
if not Data.L then
  Data.L = setmetatable({}, {
    __index = function(_, k)
      return k
    end,
  })
  print("|cffff0000BattleGroundEnemiesFixed|r: Locales.lua failed to load. Reinstall the addon.")
end
local L = Data.L
local IsForever = Data.IsForever
local LSM = LibStub("LibSharedMedia-3.0")

local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")



local _G = _G
local math_random = math.random
local math_min = math.min
local pairs = pairs
local time = time
local tonumber = tonumber
local type = type
local unpack = unpack

local C_PvP = C_PvP
local C_Spell = C_Spell
local CreateFrame = CreateFrame
local CTimerNewTicker = C_Timer.NewTicker
local GetBattlefieldTeamInfo = GetBattlefieldTeamInfo
local GetBattlefieldScore = GetBattlefieldScore
local GetBattlefieldArenaFaction = GetBattlefieldArenaFaction
local GetBattlefieldWinner = GetBattlefieldWinner

local GetNumBattlefieldScores = GetNumBattlefieldScores
local GetNumGroupMembers = GetNumGroupMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local GetSpecialization = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization or GetSpecialization
local GetSpellName = C_Spell and C_Spell.GetSpellName or GetSpellName
local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local IsInRaid = IsInRaid
local RequestBattlefieldScoreData = RequestBattlefieldScoreData
local SetBattlefieldScoreFaction = SetBattlefieldScoreFaction
local UnitClassBase = UnitClassBase
local UnitExists = UnitExists
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local UnitHonorLevel = UnitHonorLevel
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsGhost = UnitIsGhost
local UnitName = UnitName
local UnitRace = UnitRace


local UsesSurnames = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
local UnitNameSeparator = UsesSurnames and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or "-"

local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local isMopClassic = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
local IsClassic = Data.IsClassicEra
local IsBurningCrusade = Data.IsBurningCrusade
local UsesLegacyScoreboard = isMopClassic or IsClassic or IsBurningCrusade
local SupportsArena = Data.SupportsArena
local allTeamsFaction = not UsesLegacyScoreboard and -1 or nil
local IsWrath = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC

local HasSpecializations = not (IsClassic or IsBurningCrusade) and not not GetSpecialization

local MaxLevel = GetMaxPlayerLevel()





_G["BINDING_NAME_CLICK BGEAllies:Button4"] = L.TargetPreviousAlly
_G["BINDING_NAME_CLICK BGEAllies:Button5"] = L.TargetNextAlly
_G["BINDING_NAME_CLICK BGEEnemies:Button4"] = L.TargetPreviousEnemy
_G["BINDING_NAME_CLICK BGEEnemies:Button5"] = L.TargetNextEnemy

LSM:Register("statusbar", "UI-StatusBar", "Interface\\TargetingFrame\\UI-StatusBar")


BattleGroundEnemies = CreateFrame("Frame", "BattleGroundEnemies", UIParent)




local BattleGroundEnemies = BattleGroundEnemies
BattleGroundEnemies.Counter = {}


























function BattleGroundEnemies:CanonicalName(name)
  if not name or type(name) ~= "string" then
    return name
  end
  if issecretvalue and issecretvalue(name) then
    return name
  end
  if UsesSurnames then
    return name
  end
  if name:find("-", 1, true) then
    return name
  end
  local realm = GetNormalizedRealmName and GetNormalizedRealmName()
  if not realm or realm == "" then
    return name
  end
  return name .. "-" .. realm
end











function BattleGroundEnemies:GetCanonicalUnitName(unitID)
  if type(unitID) ~= "string" then
    return nil
  end
  if not UnitExists(unitID) then
    return nil
  end

  
  
  if UnitIsPlayer(unitID) == false then
    return nil
  end

  local name, server = UnitName(unitID)
  if issecretvalue and (issecretvalue(name) or issecretvalue(server)) then
    return nil
  end
  if type(name) ~= "string" or name == "" then
    return nil
  end
  
  
  if name == UNKNOWNOBJECT then
    return nil
  end

  if type(server) == "string" and server ~= "" then
    
    return self:CanonicalName(name .. UnitNameSeparator .. server)
  end
  return self:CanonicalName(name)
end

function BattleGroundEnemies.GetArenaOpponentIndex(playerButton)
  if
    not BattleGroundEnemies.states.real.isInArena
    or BattleGroundEnemies:IsTestmodeActive()
    or not playerButton.PlayerIsEnemy
  then
    return nil
  end
  local details = playerButton.PlayerDetails
  local unitID = details and details.PlayerArenaUnitID
  return unitID and tonumber(unitID:match("^arena(%d+)$"))
end









BattleGroundEnemies._scoreboardFaction = allTeamsFaction
hooksecurefunc("SetBattlefieldScoreFaction", function(factionEnum)
  BattleGroundEnemies._scoreboardFaction = factionEnum
end)




ClickCastFrames = ClickCastFrames or {}






BattleGroundEnemies.consts = {}
BattleGroundEnemies.consts.PlayerSources = {
  Scoreboard = "Scoreboard",
  GroupMembers = "GroupMembers",
  ArenaPlayers = "ArenaPlayers",
  FakePlayers = "FakePlayers",
}
BattleGroundEnemies.consts.PlayerTypes = {
  Allies = "Allies",
  Enemies = "Enemies",
}



local bgMaxPlayerCorrections = {
  
  [443] = 10, 
  [461] = 15, 
  [401] = 40, 
  [607] = 15, 

  
  [30] = 40, 
  [628] = 40, 
  [2118] = 40, 
  [2197] = 40, 
  [1280] = 40, 
  [1191] = 40, 

  
  [566] = 15, 
  [968] = 15, 
  [2107] = 15, 
  [2245] = 15, 
  [1105] = 15, 

  
  [726] = 10, 
  [761] = 10, 
  [998] = 10, 
  [727] = 10, 
  [1803] = 10, 
  [2656] = 10, 
  [2106] = 10, 
}
















if UsesLegacyScoreboard then
  bgMaxPlayerCorrections[489] = 10 
  bgMaxPlayerCorrections[529] = 15 
end
if isMopClassic then
  bgMaxPlayerCorrections[968] = 10 
end

function BattleGroundEnemies:GetCorrectedMaxPlayers()
  if C_PvP and C_PvP.IsSoloRBG and C_PvP.IsSoloRBG() then
    return 8
  end
  if C_PvP and C_PvP.IsRatedBattleground and C_PvP.IsRatedBattleground() then
    return 10
  end
  local _, instanceType, _, _, maxPlayers, _, _, instanceID = GetInstanceInfo()
  if isMopClassic and instanceType == "pvp" and C_PvP.IsRatedMap() then
    return 10
  end
  if instanceID and bgMaxPlayerCorrections[instanceID] then
    return bgMaxPlayerCorrections[instanceID]
  end
  return maxPlayers or 0
end



BattleGroundEnemies.currentTarget = false
BattleGroundEnemies.currentFocus = false

BattleGroundEnemies.Testmode = {
  PlayerCountTestmode = 10,
  FakePlayerAuras = {}, 
  FakePlayerDRs = {}, 
  RandomTrinkets = false, 
}

BattleGroundEnemies.ButtonModules = {} 
BattleGroundEnemies.UserFaction = UnitFactionGroup("player")
BattleGroundEnemies.UserButton = false 




BattleGroundEnemies.scoreboardSpecByName = {}



































































BattleGroundEnemies.states = {
  testmodeActive = false,
  
  
  
  
  
  testmodeAnimationEnabled = true,
  userIsAlive = not UnitIsDeadOrGhost("player"),
  
  real = {
    WOW_PROJECT_ID = WOW_PROJECT_ID,
    isInArena = false,
    isInBattleground = false,
    currentMapId = false,
    isRatedBG = false,
    isSoloRBG = false,
  },
  
  test = {
    WOW_PROJECT_ID = WOW_PROJECT_ID,
    isInArena = false,
    isInBattleground = false,
    currentMapId = false,
    isRatedBG = false,
    isSoloRBG = false,
  },
}


function BattleGroundEnemies:GetActiveStates()
  if self:IsTestmodeActive() then
    return self.states.test
  else
    return self.states.real
  end
end

function BattleGroundEnemies:GetBattlegroundAuras()
  local states = self:GetActiveStates()
  if not states then
    return
  end
  
  
  
  
  
  return Data.BattlegroundspezificBuffs and Data.BattlegroundspezificBuffs[states.currentMapId]
end

function BattleGroundEnemies:IsTestmodeActive()
  return self.states.testmodeActive
end

function BattleGroundEnemies:FlipButtonModuleSettingsHorizontally(moduleName, dbLocation)
  local newSettings = {}

  local moduleFrame = self.ButtonModules[moduleName]
  if not moduleFrame or moduleFrame.attachSettingsToButton then
    newSettings = CopyTable(dbLocation, false)
  else
    for k, v in pairs(dbLocation) do
      if type(v) == "table" then
        if k == "Points" then
          local newPointsData = CopyTable(v, false)
          for i = 1, #v do
            local pointsData = v[i]
            if pointsData.Point then
              newPointsData[i].Point = Data.Helpers.getOppositeHorizontalPoint(pointsData.Point) or pointsData.Point
            end
            if pointsData.RelativePoint then
              newPointsData[i].RelativePoint = Data.Helpers.getOppositeHorizontalPoint(pointsData.RelativePoint)
                or pointsData.RelativePoint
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
            newHorizontalGrowDirection = Data.Helpers.getOppositeDirection(horizontalGrowdirection)
              or horizontalGrowdirection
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
  for k, v in pairs(dblocation) do
    if type(v) == "table" then
      if k == "ButtonModules" then
        dbLocationFlippedHorizontally[k] = {}
        for moduleName, moduleSettings in pairs(v) do
          dbLocationFlippedHorizontally[k][moduleName] =
            self:FlipButtonModuleSettingsHorizontally(moduleName, moduleSettings)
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
  return (isCustom and "*" or "") .. minPlayers .. "–" .. maxPlayers .. " " .. L.players
end

function BattleGroundEnemies:GetPlayerCountConfigName(playerCountConfig)
  local minPlayers, maxPlayers = self:GetPlayerCountsFromConfig(playerCountConfig)
  return minPlayers .. "–" .. maxPlayers .. " " .. "players"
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










function BattleGroundEnemies:IsModuleEnabledOnThisExpansion(moduleName, playerType)
  local moduleFrame = self.ButtonModules[moduleName]
  if moduleFrame then
    return moduleFrame.enabledInThisExpansion
      and (not moduleFrame.alliesOnly or playerType ~= self.consts.PlayerTypes.Enemies)
  end
  return false
end

local function copySettingsWithoutOverwrite(src, dest)
  if not src or type(src) ~= "table" then
    return
  end
  if type(dest) ~= "table" then
    dest = {}
  end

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
  if type(moduleSetupTable) ~= "table" then
    return error("Tried to register a Module but the parameter wasn't a table")
  end
  if not moduleSetupTable.moduleName then
    return error("NewButtonModule error: No moduleName specified")
  end
  local moduleName = moduleSetupTable.moduleName
  if not moduleSetupTable.localizedModuleName then
    return error("NewButtonModule error for module: " .. moduleName .. " No localizedModuleName specified")
  end
  if moduleSetupTable.enabledInThisExpansion == nil then
    return error("NewButtonModule error for module: " .. moduleName .. " enabledInThisExpansion is nil")
  end

  if self.ButtonModules[moduleName] then
    return error("module " .. moduleName .. " is already registered")
  end
  local moduleFrame = CreateFrame("Frame", nil, UIParent)

  moduleSetupTable.flags = moduleSetupTable.flags or {}
  Mixin(moduleFrame, moduleSetupTable)

  for k in pairs(self.consts.PlayerTypes) do
    for j = 1, #Data.defaultSettings.profile[k].playerCountConfigs do
      local playerCountConfig = Data.defaultSettings.profile[k].playerCountConfigs[j]
      copyModuleDefaultsIntoDefaults(playerCountConfig, moduleName, moduleSetupTable.defaultSettings)
    end

    local customPlayerCountConfigGeneric = Data.defaultSettings.profile[k].customPlayerCountConfigs["**"]
    copyModuleDefaultsIntoDefaults(customPlayerCountConfigGeneric, moduleName, moduleSetupTable.defaultSettings)
  end

  if moduleSetupTable.generalDefaults then
    copyModuleDefaultsIntoDefaults(Data.defaultSettings.profile, moduleName, moduleSetupTable.generalDefaults)
  end

  self.ButtonModules[moduleName] = moduleFrame
  return moduleFrame
end

function BattleGroundEnemies:GetBigDebuffsSpellPriority(spellId)
  if not BattleGroundEnemies.db.profile.UseBigDebuffsPriority then
    return
  end
  if not BigDebuffs then
    return
  end
  local priority = BigDebuffs.GetDebuffPriority and BigDebuffs:GetDebuffPriority(spellId)
  if not priority then
    return
  end
  if priority == 0 then
    return
  end
  return priority
end

function BattleGroundEnemies:GetSpellPriority(spellId)
  local priority = nil
  pcall(function()
    priority = self:GetBigDebuffsSpellPriority(spellId) or Data.SpellPriorities[spellId]
  end)
  return priority
end






function BattleGroundEnemies:IsInPvPInstance()
  local _, zone = IsInInstance()
  return zone == "pvp" or zone == "arena"
end

BattleGroundEnemies:SetScript("OnEvent", function(self, event, ...)
  if
    event ~= "PLAYER_LOGIN"
    and event ~= "PLAYER_ENTERING_WORLD"
    and event ~= "PLAYER_REGEN_ENABLED"
    and event ~= "PLAYER_REGEN_DISABLED"
  then
    if not self:IsInPvPInstance() then
      return
    end
  end
  if self[event] then
    self[event](self, ...)
  end
end)

function BattleGroundEnemies:GetColoredName(playerButton)
  if not playerButton.PlayerDetails then
    return
  end
  local name = playerButton.PlayerDetails.PlayerName
  local tbl = playerButton.PlayerDetails.PlayerClassColor
  return ("|cFF%02x%02x%02x%s|r"):format(tbl.r * 255, tbl.g * 255, tbl.b * 255, name)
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

function BattleGroundEnemies:SetupTestmode()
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
  if Data.BattlegroundspezificBuffs then
    for mapID, data in pairs(Data.BattlegroundspezificBuffs) do
      table.insert(mapIDs, mapID)
    end
  end
  local mandomm = math_random(1, #mapIDs)
  local randomMapID = mapIDs[mandomm]

  BattleGroundEnemies.states.test.currentMapId = randomMapID
  BattleGroundEnemies.states.test.isInBattleground = true
  BattleGroundEnemies.states.test.isRatedBG = true

  self:CreateFakePlayers()
  self:CheckEnableState()
end

do
  local counter

  function BattleGroundEnemies:FillFakePlayerData(amount, mainFrame, role)
    for i = 1, amount do
      local name, classToken, specName

      if HasSpecializations then
        local specs = Data.RolesToSpec[IsForever and "DAMAGER" or role]
        local randomSpec = specs[math_random(1, #specs)]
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
          PlayerLevel = i == 1 and MaxLevel or math_random(MaxLevel - 10, MaxLevel - 1),
        },
      })
      counter = counter + 1
    end
  end

  function BattleGroundEnemies:CreateFakePlayers()
    local count = self.Testmode.PlayerCountTestmode or 10

    for number, mainFrame in pairs({ self.Allies, self.Enemies }) do
      local remaining = count
      if
        mainFrame == self.Allies
        and type(BattleGroundEnemies.UserButton) == "table"
        and BattleGroundEnemies.UserButton.PlayerDetails
      then
        
        
        
        
        
        
        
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
        
        
        
      end
    end
  end
end

local function fakePlayersTestmodeTicker()
  for number, mainFrame in pairs({ BattleGroundEnemies.Allies, BattleGroundEnemies.Enemies }) do
    mainFrame:OnTestmodeTick()
  end
end

local function setupFakePlayersTestmodeTicker()
  createFakePlayersTicker(1, fakePlayersTestmodeTicker)
end

function BattleGroundEnemies.ToggleTestmodeOnUpdate()
  
  
  
  
  local enabled = not BattleGroundEnemies.states.testmodeAnimationEnabled
  BattleGroundEnemies.states.testmodeAnimationEnabled = enabled
  if enabled then
    setupFakePlayersTestmodeTicker()
    
    BattleGroundEnemies:ResumeAllCooldowns()
    BattleGroundEnemies:Information(L.FakeEventsEnabled)
  else
    stopFakePlayersTicker()
    
    
    BattleGroundEnemies:PauseAllCooldowns()
    BattleGroundEnemies:Information(L.FakeEventsDisabled)
  end
end

function BattleGroundEnemies:EnableTestMode()
  if InCombatLockdown() then
    return BattleGroundEnemies:Information(L.ErrorTestmodeInCombat)
  end
  self.states.testmodeActive = true
  
  
  
  self.states.testmodeAnimationEnabled = true
  self:ResumeAllCooldowns()
  
  
  
  self.Allies._warnedNoCustomProfile = nil
  self.Enemies._warnedNoCustomProfile = nil
  self:SetupTestmode()

  
  
  
  
  
  
  
  self:ApplyAllSettings()

  self.Allies:OnTestmodeEnabled()
  self.Enemies:OnTestmodeEnabled()
  self:Information(L.TestmodeEnabled)
end

function BattleGroundEnemies:DisableTestMode()
  self.states.testmodeActive = false
  self:Information(L.TestmodeDisabled)
  self.Allies:OnTestmodeDisabled()
  self.Enemies:OnTestmodeDisabled()
  self:CheckEnableState()
end

function BattleGroundEnemies.ToggleTestmode()
  if BattleGroundEnemies.states.testmodeActive then 
    BattleGroundEnemies:DisableTestMode()
  else 
    BattleGroundEnemies:EnableTestMode()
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
































BattleGroundEnemies.ArenaIDToPlayerButton = {} 

BattleGroundEnemies:RegisterEvent("PLAYER_LOGIN") 

BattleGroundEnemies.GeneralEvents = {
  "UNIT_HEALTH_FREQUENT",
  "UPDATE_MOUSEOVER_UNIT",
  "PLAYER_TARGET_CHANGED",
  "PLAYER_FOCUS_CHANGED",
  "ARENA_PREP_OPPONENT_SPECIALIZATIONS",
  "ARENA_OPPONENT_UPDATE", 
  "ARENA_CROWD_CONTROL_SPELL_UPDATE", 
  "ARENA_COOLDOWNS_UPDATE", 
  "UNIT_TARGET",
  "UNIT_HEALTH",
  "UNIT_MAXHEALTH",
  "UNIT_POWER_UPDATE",
  "UNIT_MAXPOWER",
  "UNIT_DISPLAYPOWER",
  "UNIT_CONNECTION",
  
  
  
  "PLAYER_SOFT_ENEMY_CHANGED",
  "PVP_MATCH_STATE_CHANGED",
  "UNIT_SPELL_DIMINISH_CATEGORY_STATE_UPDATED",
  "RAID_TARGET_UPDATE",
}

BattleGroundEnemies.RetailEvents = {
  "UNIT_HEAL_PREDICTION",
  "UNIT_ABSORB_AMOUNT_CHANGED",
  "UNIT_HEAL_ABSORB_AMOUNT_CHANGED",
}

BattleGroundEnemies.ClassicEvents = {
  "UNIT_HEALTH_FREQUENT",
}

BattleGroundEnemies.WrathEvents = {
  "UNIT_HEALTH_FREQUENT",
}

function BattleGroundEnemies:RegisterEvents()
  local allEvents = Data.Helpers.JoinArrays(self.GeneralEvents, self.ClassicEvents, self.WrathEvents, self.RetailEvents)
  if C_EventUtils and C_EventUtils.IsEventValid then
    for i = 1, #allEvents do
      local event = allEvents[i]
      if C_EventUtils.IsEventValid(event) then
        pcall(function()
          self:RegisterEvent(event)
        end)
      end
    end
  else
    for i = 1, #self.GeneralEvents do
      pcall(function()
        self:RegisterEvent(self.GeneralEvents[i])
      end)
    end
    if IsClassic then
      for i = 1, #self.ClassicEvents do
        pcall(function()
          self:RegisterEvent(self.ClassicEvents[i])
        end)
      end
    end
    if IsWrath then
      for i = 1, #self.WrathEvents do
        pcall(function()
          self:RegisterEvent(self.WrathEvents[i])
        end)
      end
    end
    if IsRetail then
      for i = 1, #self.RetailEvents do
        pcall(function()
          self:RegisterEvent(self.RetailEvents[i])
        end)
      end
    end
  end
end

function BattleGroundEnemies:UnregisterEvents()
  local allEvents = Data.Helpers.JoinArrays(self.GeneralEvents, self.ClassicEvents, self.WrathEvents, self.RetailEvents)
  for i = 1, #allEvents do
    if self:IsEventRegistered(allEvents[i]) then
      self:UnregisterEvent(allEvents[i])
    end
  end
end



function BattleGroundEnemies.CropImage(texture, width, height, hasTexcoords)
  local left, right, top, bottom = 0.075, 0.925, 0.075, 0.925
  local ratio = height / width
  if ratio > 1 then 
    ratio = 1 / ratio
    texture:SetTexCoord(left + ((1 - ratio) / 2), right - ((1 - ratio) / 2), top, bottom)
  elseif ratio == 1 then
    texture:SetTexCoord(left, right, top, bottom)
  else
    
    texture:SetTexCoord(left, right, top + ((1 - ratio) / 2), bottom - ((1 - ratio) / 2))
  end
end


local bgeNextFontID = 1

local function ApplyFontStringSettings(fs, settings, isCooldown)
  local globals = Mixin({}, BattleGroundEnemies.db.profile.Text)
  if isCooldown then
    globals = Mixin({}, globals, BattleGroundEnemies.db.profile.Cooldown)
  end

  local configTable = Mixin({}, globals, settings)

  
  
  
  
  
  
  if not fs.bgeFont then
    fs.bgeFont = CreateFont("BGEFont" .. bgeNextFontID)
    bgeNextFontID = bgeNextFontID + 1
  end
  local fontObj = fs.bgeFont

  fontObj:SetFont(LSM:Fetch("font", configTable.Font), configTable.FontSize, configTable.FontOutline)

  if configTable.ShadowColor then
    fontObj:SetShadowColor(unpack(configTable.ShadowColor))
  end
  if configTable.EnableShadow then
    
    fontObj:SetShadowOffset(configTable.ShadowOffsetX or 1, configTable.ShadowOffsetY or -1)
  else
    fontObj:SetShadowOffset(0, 0)
  end

  
  
  fs:SetFontObject(fontObj)

  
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
end

local function ApplyCooldownSettings(self, config, cdReverse, swipeColor)
  
  local configTable = {}
  for k, v in pairs(BattleGroundEnemies.db.profile.Cooldown) do
    configTable[k] = v
  end
  for k, v in pairs(config) do
    configTable[k] = v
  end
  self:SetReverse(cdReverse)
  self:SetDrawSwipe(configTable.DrawSwipe)
  self:SetDrawEdge(configTable.DrawSwipe)
  if swipeColor then
    self:SetSwipeColor(unpack(swipeColor))
  end
  self:SetHideCountdownNumbers(not configTable.ShowNumber)
  if self.Text then
    self.Text:ApplyFontStringSettings(config, true)
  end
end



function BattleGroundEnemies.MyCreateFontString(parent)
  
  
  local fontString = parent:CreateFontString(nil, "OVERLAY")
  fontString.ApplyFontStringSettings = ApplyFontStringSettings
  fontString:SetDrawLayer("OVERLAY", 2)
  return fontString
end

function BattleGroundEnemies.AttachCooldownSettings(cooldown)
  cooldown.ApplyCooldownSettings = ApplyCooldownSettings
  
  cooldown.Text = cooldown:GetCountdownFontString()
  cooldown.Text.ApplyFontStringSettings = ApplyFontStringSettings
end





BattleGroundEnemies.AllCooldowns = BattleGroundEnemies.AllCooldowns or {}

function BattleGroundEnemies.MyCreateCooldown(parent)
  local cooldown = CreateFrame("Cooldown", nil, parent)
  cooldown:SetAllPoints()
  cooldown:SetSwipeTexture("Interface/Buttons/WHITE8X8")

  BattleGroundEnemies.AttachCooldownSettings(cooldown)

  BattleGroundEnemies.AllCooldowns[#BattleGroundEnemies.AllCooldowns + 1] = cooldown

  return cooldown
end



function BattleGroundEnemies:PauseAllCooldowns()
  local cds = self.AllCooldowns
  for i = 1, #cds do
    local cd = cds[i]
    if cd and not cd:IsPaused() then
      cd:Pause()
    end
  end
end

function BattleGroundEnemies:ResumeAllCooldowns()
  local cds = self.AllCooldowns
  for i = 1, #cds do
    local cd = cds[i]
    if cd and cd:IsPaused() then
      cd:Resume()
    end
  end
end





local buttonUpdateTicker = nil
local BUTTON_UPDATE_PERIOD = 0.3

local function UpdateAllPlayerButtons()
  if not BattleGroundEnemies.enabled or not BattleGroundEnemies.states.userIsAlive then
    return
  end
  if IsRetail and BattleGroundEnemies.states.real.isInArena and not BattleGroundEnemies.betweenRounds then
    BattleGroundEnemies.ButtonModules.Trinket:RefreshArenaDisplays()
  end
  local containers = { BattleGroundEnemies.Enemies, BattleGroundEnemies.Allies }
  for c = 1, #containers do
    local container = containers[c]
    if container and container.enabled and container.Players then
      for _, playerButton in pairs(container.Players) do
        if not playerButton.PlayerDetails.isFakePlayer then
          if playerButton.PlayerIsEnemy then
            playerButton:UpdateAll()
          else
            if playerButton ~= BattleGroundEnemies.UserButton then
              playerButton:UpdateRangeViaLibRangeCheck(playerButton.unitID)
            else
              playerButton:UpdateRange(true)
            end
          end
        end
      end
    end
  end
end

local function StartButtonUpdateTicker()
  if buttonUpdateTicker then
    buttonUpdateTicker:Cancel()
  end
  buttonUpdateTicker = CTimerNewTicker(BUTTON_UPDATE_PERIOD, UpdateAllPlayerButtons)
end

local function StopButtonUpdateTicker()
  if buttonUpdateTicker then
    buttonUpdateTicker:Cancel()
    buttonUpdateTicker = nil
  end
end

function BattleGroundEnemies:Disable()
  self.enabled = false
  self:UnregisterEvents()
  if Data.UpdateCombatLogDRRegistration then
    Data.UpdateCombatLogDRRegistration()
  end
  self._ccSpellCache = nil
  local specName = self.ButtonModules.SpecName
  if specName.ClearSharedSpecs then
    specName:ClearSharedSpecs()
  end
  RequestFrame:Hide()
  stopFakePlayersTicker()
  StopButtonUpdateTicker()
  
  
  
  self:StopTargetScanTicker()
  self:StopCombatIndicatorTicker()
  
  
  
  
  
  if self.allyRosterRetryTimer then
    self.allyRosterRetryTimer:Cancel()
    self.allyRosterRetryTimer = nil
  end
  self.Allies:Disable()
  self.Enemies:Disable()

  
  
  
  
  
  
  
  
  
  self.Allies:RemoveAllPlayersFromAllSources()
  self.Enemies:RemoveAllPlayersFromAllSources()
end

function BattleGroundEnemies:Enable()
  self.enabled = true

  
  
  
  
  
  
  
  
  self._harvestedThisMatch = nil
  
  
  
  
  
  wipe(self.scoreboardSpecByName)
  self._allySpecCount = nil

  self:RegisterEvents()
  if Data.UpdateCombatLogDRRegistration then
    Data.UpdateCombatLogDRRegistration()
  end
  StartButtonUpdateTicker()
  
  
  
  self:StartTargetScanTicker()
  self:StartCombatIndicatorTicker()
  if BattleGroundEnemies:IsTestmodeActive() then
    
    
    
    
    if BattleGroundEnemies.states.testmodeAnimationEnabled then
      setupFakePlayersTestmodeTicker()
    end
    RequestFrame:Hide()
  else
    RequestFrame:Show()
    stopFakePlayersTicker()
  end
  self.Allies:CheckEnableState()
  self.Enemies:CheckEnableState()

  
  
  
  
  
  
  
  self:GROUP_ROSTER_UPDATE()
  self:ARENA_PREP_OPPONENT_SPECIALIZATIONS()
end

function BattleGroundEnemies:ARENA_PREP_OPPONENT_SPECIALIZATIONS()
  if self.states.real.isInArena and not self:IsTestmodeActive() then
    self.Enemies:CreateArenaEnemies()
  end
end

function BattleGroundEnemies:CheckEnableState()
  local states = self:GetActiveStates()
  if states.isInBattleground or (SupportsArena and states.isInArena) then
    return self:Enable()
  end
  self:Disable()
end

function BattleGroundEnemies:ApplyAllSettings()
  BattleGroundEnemies:CheckEnableState()
  if BattleGroundEnemies.Allies then
    BattleGroundEnemies.Allies:SelectPlayerCountProfile(true)
  end
  if BattleGroundEnemies.Enemies then
    BattleGroundEnemies.Enemies:SelectPlayerCountProfile(true)
  end
  BattleGroundEnemies:ToggleArenaFrames()
  BattleGroundEnemies:ToggleRaidFrames()
end

local function PVPMatchScoreboard_OnHide()
  if PVPMatchScoreboard.selectedTab ~= 1 then
    
    SetBattlefieldScoreFaction() 
  end
end


function BattleGroundEnemies:PLAYER_LOGIN()
  self.UserDetails = {
    
    
    PlayerName = self:GetCanonicalUnitName("player"),
    PlayerClass = select(2, UnitClass("player")),
    isGroupLeader = UnitIsGroupLeader("player"),
    isGroupAssistant = UnitIsGroupAssistant("player"),
    unit = "player",
    GUID = UnitGUID("player"),
  }

  self.db = Database:Initialize(self)

  
  
  
  
  
  
  if self.db.global and self.db.global.PlayerHistory then
    local cutoff = time() - (180 * 86400)
    for k, v in pairs(self.db.global.PlayerHistory) do
      if type(v) ~= "table" or not v.lastSeenAt or v.lastSeenAt < cutoff then
        self.db.global.PlayerHistory[k] = nil
      end
    end
  end

  if self.db.profile then
    if self.db.profile.DebugToSV_ResetOnPlayerLogin then
      self.db.profile.log = nil
    end
  end

  if self.ApplyAllSettings then
    self:ApplyAllSettings()
  end

  self:InstallBlizzardFrameHooks()

  

  self:RegisterEvent("ADDON_LOADED")
  self:RegisterEvent("GROUP_ROSTER_UPDATE") 
  self:RegisterEvent("PLAYER_ENTERING_WORLD")
  self:RegisterEvent("PARTY_LEADER_CHANGED") 
  self:RegisterEvent("PLAYER_ALIVE") 
  self:RegisterEvent("PLAYER_UNGHOST") 
  self:RegisterEvent("PLAYER_DEAD") 
  self:RegisterEvent("UPDATE_BATTLEFIELD_SCORE")
  

  self:SetupOptions()

  AceConfigDialog:SetDefaultSize("BattleGroundEnemiesFixed", 800, 700)

  AceConfigDialog:AddToBlizOptions("BattleGroundEnemiesFixed", "BattleGroundEnemiesFixed")

  if PVPMatchScoreboard then 
    PVPMatchScoreboard:HookScript("OnHide", PVPMatchScoreboard_OnHide)
  end

  self:GROUP_ROSTER_UPDATE() 

  
  
  self:RegisterEvent("PLAYER_REGEN_ENABLED")
  self:RegisterEvent("PLAYER_REGEN_DISABLED")

  
  
  self:RegisterEvent("ADDON_ACTION_BLOCKED")
  self:RegisterEvent("ADDON_ACTION_FORBIDDEN")

  self:UnregisterEvent("PLAYER_LOGIN")
end









function BattleGroundEnemies:NotifyChange()
  AceConfigRegistry:NotifyChange("BattleGroundEnemiesFixed")
  self:ProfileChanged()
end

function BattleGroundEnemies:ProfileChanged()
  self:SetupOptions()
  self:ApplyAllSettings()
end

function BattleGroundEnemies:ProfileReset()
  BattleGroundEnemies:NotifyChange()
end

local timer = nil
function BattleGroundEnemies:ApplyAllSettingsDebounce()
  if timer then
    timer:Cancel()
  end 
  timer = CTimerNewTicker(0.2, function()
    BattleGroundEnemies:ApplyAllSettings()
    timer = nil
  end, 1)
end

local playerCountChangedTimer = nil
function BattleGroundEnemies:TestModePlayerCountChanged(value)
  if playerCountChangedTimer then
    playerCountChangedTimer:Cancel()
  end 
  self.Testmode.PlayerCountTestmode = value
  playerCountChangedTimer = CTimerNewTicker(0.2, function()
    if self:IsTestmodeActive() then
      self:CreateFakePlayers()
      
      
      
      
      
      self.Allies:SelectPlayerCountProfile(true)
      self.Enemies:SelectPlayerCountProfile(true)
    end
    playerCountChangedTimer = nil
  end, 1)
end



















local sentDebugMessages = {}
function BattleGroundEnemies:OnetimeDebug(...)
  local message = table.concat({ ... }, ", ")
  if sentDebugMessages[message] then
    return
  end
  sentDebugMessages[message] = true
end






local sentMessages = {}
function BattleGroundEnemies:OnetimeInformation(...)
  local message = table.concat({ ... }, ", ")
  if sentMessages[message] then
    return
  end
  print("|cff0099ffBattleGroundEnemies:|r", message)
  sentMessages[message] = true
end

function BattleGroundEnemies:Information(...)
  print("|cff0099ffBattleGroundEnemies:|r", ...)
end


function BattleGroundEnemies:ARENA_OPPONENT_UPDATE(unitID, unitEvent)
  
  if unitEvent == "cleared" then 
    local playerButton = self.ArenaIDToPlayerButton[unitID]
    if playerButton then
      
      
      
      
      
      self.ArenaIDToPlayerButton[unitID] = nil
      playerButton:UpdateEnemyUnitID("Arena", false)
      playerButton:DispatchEvent("ArenaOpponentHidden")
    end
  end
  self:CheckForArenaEnemies()
end








local function IsEnemyUnit(unitID)
  local _, instanceType = IsInInstance()
  if instanceType == "pvp" then
    return not UnitIsFriend("player", unitID)
  end
  return true
end

BattleGroundEnemies.IsEnemyUnit = IsEnemyUnit


function BattleGroundEnemies:GetBoundArenaOpponent(unitID)
  if self.states.real.isInArena and not self:IsTestmodeActive()
    and type(unitID) == "string" and unitID:match("^arena%d+$") then
    return self.ArenaIDToPlayerButton[unitID]
  end
end

function BattleGroundEnemies:GetPlayerbuttonByUnitID(unitID, playerType, ignoreExistingArena)
  if type(unitID) ~= "string" or not UnitExists(unitID) then
    return nil
  end
  if playerType == "Allies" or UnitIsPlayer(unitID) == false then
    return nil
  end
  if not IsEnemyUnit(unitID) then
    return nil
  end

  if not ignoreExistingArena then
    local arenaButton = self:GetBoundArenaOpponent(unitID)
    if arenaButton then
      return arenaButton
    end
  end

  local playerName = self:GetCanonicalUnitName(unitID)
  if not playerName then
    return nil
  end
  if self.Allies and self.Allies.Players and self.Allies.Players[playerName] then
    return nil
  end
  return self.Enemies and self.Enemies.Players and self.Enemies.Players[playerName] or nil
end


local arenaUnits = {}
for i = 1, 5 do
  arenaUnits[i] = "arena" .. i
end

local nameplateUnits = {}
for i = 1, 40 do
  nameplateUnits[i] = "nameplate" .. i
end

local nameplateTargetUnits = {}
for i = 1, 40 do
  nameplateTargetUnits[i] = "nameplate" .. i .. "target"
end

local raidTargetUnits = {}
for i = 1, 40 do
  raidTargetUnits[i] = "raid" .. i .. "target"
end

local partyTargetUnits = {}
for i = 1, 5 do
  partyTargetUnits[i] = "party" .. i .. "target"
end

local arenaTargetUnits = {}
for i = 1, 5 do
  arenaTargetUnits[i] = "arena" .. i .. "target"
end

local raidPetTargetUnits = {}
for i = 1, 40 do
  raidPetTargetUnits[i] = "raidpet" .. i .. "target"
end

local partyPetTargetUnits = {}
for i = 1, 5 do
  partyPetTargetUnits[i] = "partypet" .. i .. "target"
end

function BattleGroundEnemies:ScanTargets()
  if not self.states.userIsAlive or (#self.Allies.PlayerList == 0 and #self.Enemies.PlayerList == 0) then
    return
  end

  
  
  
  
  

  
  
  
  
  self.Enemies.UnitTargets = self.Enemies.UnitTargets or {}
  if IsInRaid() then
    local numMembers = GetNumGroupMembers()
    for i = 1, numMembers do
      local targetUnitID = raidTargetUnits[i]
      local sourceUnit = "raid" .. i
      if targetUnitID and UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
        local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
        local oldButton = self.Enemies.UnitTargets[sourceUnit]

        if oldButton and oldButton ~= btn then
          self.Enemies:RemoveGroupTarget(oldButton, sourceUnit)
        end

        if btn then
          self.Enemies:AddGroupTarget(btn, sourceUnit, targetUnitID)
          self.Enemies.UnitTargets[sourceUnit] = btn
          
          
          
          
          
          
          btn:UpdateRangeViaLibRangeCheck(targetUnitID)
        else
          self.Enemies.UnitTargets[sourceUnit] = nil
        end
      else
        local oldButton = self.Enemies.UnitTargets[sourceUnit]
        if oldButton then
          self.Enemies:RemoveGroupTarget(oldButton, sourceUnit)
          self.Enemies.UnitTargets[sourceUnit] = nil
        end
      end
    end
  elseif IsInGroup() then
    local numMembers = GetNumGroupMembers() - 1
    for i = 1, numMembers do
      local targetUnitID = partyTargetUnits[i]
      local sourceUnit = "party" .. i
      if targetUnitID and UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
        local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
        local oldButton = self.Enemies.UnitTargets[sourceUnit]

        if oldButton and oldButton ~= btn then
          self.Enemies:RemoveGroupTarget(oldButton, sourceUnit)
        end

        if btn then
          self.Enemies:AddGroupTarget(btn, sourceUnit, targetUnitID)
          self.Enemies.UnitTargets[sourceUnit] = btn
          
          btn:UpdateRangeViaLibRangeCheck(targetUnitID)
        else
          self.Enemies.UnitTargets[sourceUnit] = nil
        end
      else
        local oldButton = self.Enemies.UnitTargets[sourceUnit]
        if oldButton then
          self.Enemies:RemoveGroupTarget(oldButton, sourceUnit)
          self.Enemies.UnitTargets[sourceUnit] = nil
        end
      end
    end
  end

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  local haveAllyButtons = false
  if self.Allies and self.Allies.Players then
    for _ in pairs(self.Allies.Players) do
      haveAllyButtons = true
      break
    end
  end

  if haveAllyButtons then
    for _, allyButton in pairs(self.Allies.Players) do
      if allyButton ~= self.UserButton then
        allyButton:UpdateTarget()
      end
    end
  else
    self._virtualAllySources = self._virtualAllySources or {}
    self._allyTargeterSlot = self._allyTargeterSlot or {}

    local function scanAllyTargeter(slotKey, allyUnit)
      
      
      
      if self.UserButton and UnitIsUnit(allyUnit, "player") then
        return
      end

      local newBtn
      local targetUnit = allyUnit .. "target"
      if UnitExists(targetUnit) and IsEnemyUnit(targetUnit) then
        newBtn = self:GetPlayerbuttonByUnitID(targetUnit, "Enemies")
      end

      local source = self._virtualAllySources[slotKey]
      if not source then
        source = { PlayerDetails = {} }
        self._virtualAllySources[slotKey] = source
      end

      local oldBtn = self._allyTargeterSlot[slotKey]
      if oldBtn and oldBtn ~= newBtn then
        if oldBtn.UnitIDs and oldBtn.UnitIDs.TargetedByEnemy then
          oldBtn.UnitIDs.TargetedByEnemy[source] = nil
        end
        oldBtn:DispatchEvent("UpdateTargetIndicators")
      end

      if newBtn and newBtn.UnitIDs and newBtn.UnitIDs.TargetedByEnemy then
        local _, classToken = UnitClass(allyUnit)
        local color = classToken and (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[classToken]
        if color then
          source.PlayerDetails.PlayerClassColor = color
          source.Target = newBtn
          newBtn.UnitIDs.TargetedByEnemy[source] = true
          newBtn:DispatchEvent("UpdateTargetIndicators")
        else
          newBtn = nil
        end
      else
        newBtn = nil
      end

      if not newBtn then
        source.Target = nil
      end
      self._allyTargeterSlot[slotKey] = newBtn
    end

    if IsInRaid() then
      for i = 1, GetNumGroupMembers() do
        scanAllyTargeter("raid" .. i, "raid" .. i)
      end
    elseif IsInGroup() then
      scanAllyTargeter("player", "player")
      for i = 1, GetNumGroupMembers() - 1 do
        scanAllyTargeter("party" .. i, "party" .. i)
      end
    end
  end

  
  for i = 1, 5 do
    local unitID = arenaUnits[i]
    if UnitExists(unitID) then
      local btn = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
      if btn then
        btn:UNIT_HEALTH(unitID)
        btn:UNIT_POWER_FREQUENT(unitID)
        btn:UpdateRangeViaLibRangeCheck(unitID)
      end
    end
  end

  
  local maxNameplate = self.maxNameplateIndex or 40
  for i = 1, maxNameplate do
    local unitID = nameplateUnits[i]
    if UnitExists(unitID) and IsEnemyUnit(unitID) then
      local btn = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
      if btn then
        
        
        if btn.UnitIDs and btn.UnitIDs.Nameplate ~= unitID then
          
          if self.Enemies and self.Enemies.Players then
            for _, otherBtn in pairs(self.Enemies.Players) do
              if otherBtn ~= btn and otherBtn.UnitIDs and otherBtn.UnitIDs.Nameplate == unitID then
                otherBtn:UpdateEnemyUnitID("Nameplate", false)
                break
              end
            end
          end
          btn:UpdateEnemyUnitID("Nameplate", unitID)
        end
        btn:UNIT_HEALTH(unitID)
        btn:UNIT_POWER_FREQUENT(unitID)
        btn:UpdateRangeViaLibRangeCheck(unitID)
      end
    end
  end

  
  self.Enemies.NameplateTargets = self.Enemies.NameplateTargets or {}
  self.Allies.NameplateTargets = self.Allies.NameplateTargets or {}

  for i = 1, maxNameplate do
    local sourceUnit = nameplateUnits[i]
    local targetUnitID = nameplateTargetUnits[i]

    
    if UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
      local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
      local oldButton = self.Enemies.NameplateTargets[sourceUnit]

      if oldButton and oldButton ~= btn then
        self.Enemies:RemoveNameplateTarget(oldButton, sourceUnit)
      end

      if btn then
        
        btn:UpdateRangeViaLibRangeCheck(targetUnitID)
        self.Enemies:AddNameplateTarget(btn, sourceUnit, targetUnitID)
        self.Enemies.NameplateTargets[sourceUnit] = btn
      else
        self.Enemies.NameplateTargets[sourceUnit] = nil
      end

      
    elseif UnitExists(targetUnitID) and UnitIsFriend("player", targetUnitID) then
      
      local enemyBtn = self:GetPlayerbuttonByUnitID(sourceUnit, "Enemies")

      local targetName = self:GetCanonicalUnitName(targetUnitID)
      local allyBtn = targetName and self.Allies.Players and self.Allies.Players[targetName]

      local oldAllyButton = self.Allies.NameplateTargets[sourceUnit]
      if oldAllyButton then
        
        local oldEnemyBtn = self.Allies.NameplateTargetMap and self.Allies.NameplateTargetMap[oldAllyButton]
        if oldEnemyBtn and type(oldEnemyBtn) == "table" then
          for oldEnemy in pairs(oldEnemyBtn) do
            if oldEnemy ~= enemyBtn then
              self.Allies:RemoveNameplateTarget(oldAllyButton, oldEnemy)
            end
          end
        end
      end

      if allyBtn and enemyBtn then
        
        self.Allies:AddNameplateTarget(allyBtn, enemyBtn)
        self.Allies.NameplateTargets[sourceUnit] = allyBtn
      else
        self.Allies.NameplateTargets[sourceUnit] = nil
      end

      
      local oldEnemyButton = self.Enemies.NameplateTargets[sourceUnit]
      if oldEnemyButton then
        self.Enemies:RemoveNameplateTarget(oldEnemyButton, sourceUnit)
        self.Enemies.NameplateTargets[sourceUnit] = nil
      end
    else
      
      local oldButton = self.Enemies.NameplateTargets[sourceUnit]
      if oldButton then
        self.Enemies:RemoveNameplateTarget(oldButton, sourceUnit)
        self.Enemies.NameplateTargets[sourceUnit] = nil
      end
      local oldAllyButton = self.Allies.NameplateTargets[sourceUnit]
      if oldAllyButton then
        
        local enemyBtn = self:GetPlayerbuttonByUnitID(sourceUnit, "Enemies")
        if enemyBtn then
          self.Allies:RemoveNameplateTarget(oldAllyButton, enemyBtn)
        end
        self.Allies.NameplateTargets[sourceUnit] = nil
      end
    end
  end

  
  
  if UnitExists("pettarget") and IsEnemyUnit("pettarget") then
    local btn = self:GetPlayerbuttonByUnitID("pettarget", "Enemies")
    local oldBtn = self.Enemies.PetTargetButton
    if oldBtn and oldBtn ~= btn then
      oldBtn:UpdateEnemyUnitID("PetTarget", nil)
      self.Enemies.PetTargetButton = nil
    end
    if btn then
      btn:UpdateEnemyUnitID("PetTarget", "pettarget")
      self.Enemies.PetTargetButton = btn
      
      btn:UpdateRangeViaLibRangeCheck("pettarget")
    end
  else
    local oldBtn = self.Enemies.PetTargetButton
    if oldBtn then
      oldBtn:UpdateEnemyUnitID("PetTarget", nil)
      self.Enemies.PetTargetButton = nil
    end
  end

  
  
  if UnitExists("focustarget") and IsEnemyUnit("focustarget") then
    local btn = self:GetPlayerbuttonByUnitID("focustarget", "Enemies")
    local oldBtn = self.Enemies.FocusTargetButton
    if oldBtn and oldBtn ~= btn then
      oldBtn:UpdateEnemyUnitID("FocusTarget", nil)
      self.Enemies.FocusTargetButton = nil
    end
    if btn then
      btn:UpdateEnemyUnitID("FocusTarget", "focustarget")
      self.Enemies.FocusTargetButton = btn
      
      btn:UpdateRangeViaLibRangeCheck("focustarget")
    end
  else
    local oldBtn = self.Enemies.FocusTargetButton
    if oldBtn then
      oldBtn:UpdateEnemyUnitID("FocusTarget", nil)
      self.Enemies.FocusTargetButton = nil
    end
  end

  
  
  
  
  
  
  
  
  if UnitExists("targettarget") and IsEnemyUnit("targettarget") then
    local btn = self:GetPlayerbuttonByUnitID("targettarget", "Enemies")
    local oldBtn = self.Enemies.TargetTargetButton
    if oldBtn and oldBtn ~= btn then
      oldBtn:UpdateEnemyUnitID("TargetTarget", nil)
      self.Enemies.TargetTargetButton = nil
    end
    if btn then
      btn:UpdateEnemyUnitID("TargetTarget", "targettarget")
      self.Enemies.TargetTargetButton = btn
      btn:UpdateRangeViaLibRangeCheck("targettarget")
    end
  else
    local oldBtn = self.Enemies.TargetTargetButton
    if oldBtn then
      oldBtn:UpdateEnemyUnitID("TargetTarget", nil)
      self.Enemies.TargetTargetButton = nil
    end
  end

  
  self.Enemies.ArenaTargets = self.Enemies.ArenaTargets or {}
  self.Allies.ArenaTargets = self.Allies.ArenaTargets or {}

  for i = 1, 5 do
    local sourceUnit = arenaUnits[i]
    local targetUnitID = arenaTargetUnits[i]

    
    if UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
      local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
      local oldButton = self.Enemies.ArenaTargets[sourceUnit]

      if oldButton and oldButton ~= btn then
        self.Enemies:RemoveArenaTarget(oldButton, sourceUnit)
      end

      if btn then
        
        btn:UpdateRangeViaLibRangeCheck(targetUnitID)
        self.Enemies:AddArenaTarget(btn, sourceUnit, targetUnitID)
        self.Enemies.ArenaTargets[sourceUnit] = btn
      else
        self.Enemies.ArenaTargets[sourceUnit] = nil
      end

      
    elseif UnitExists(targetUnitID) and UnitIsFriend("player", targetUnitID) then
      
      local enemyBtn = self.ArenaIDToPlayerButton[sourceUnit]
      if not enemyBtn then
        enemyBtn = self:GetPlayerbuttonByUnitID(sourceUnit, "Enemies")
      end

      local targetName = self:GetCanonicalUnitName(targetUnitID)
      local allyBtn = targetName and self.Allies.Players and self.Allies.Players[targetName]

      local oldAllyButton = self.Allies.ArenaTargets[sourceUnit]
      if oldAllyButton then
        
        local oldEnemyBtns = self.Allies.ArenaTargetMap and self.Allies.ArenaTargetMap[oldAllyButton]
        if oldEnemyBtns and type(oldEnemyBtns) == "table" then
          for oldEnemy in pairs(oldEnemyBtns) do
            if oldEnemy ~= enemyBtn then
              self.Allies:RemoveArenaTarget(oldAllyButton, oldEnemy)
            end
          end
        end
      end

      if allyBtn and enemyBtn then
        
        self.Allies:AddArenaTarget(allyBtn, enemyBtn)
        self.Allies.ArenaTargets[sourceUnit] = allyBtn
      else
        self.Allies.ArenaTargets[sourceUnit] = nil
      end

      
      local oldEnemyButton = self.Enemies.ArenaTargets[sourceUnit]
      if oldEnemyButton then
        self.Enemies:RemoveArenaTarget(oldEnemyButton, sourceUnit)
        self.Enemies.ArenaTargets[sourceUnit] = nil
      end
    else
      
      local oldButton = self.Enemies.ArenaTargets[sourceUnit]
      if oldButton then
        self.Enemies:RemoveArenaTarget(oldButton, sourceUnit)
        self.Enemies.ArenaTargets[sourceUnit] = nil
      end
      local oldAllyButton = self.Allies.ArenaTargets[sourceUnit]
      if oldAllyButton then
        
        local enemyBtn = self.ArenaIDToPlayerButton[sourceUnit]
        if not enemyBtn then
          enemyBtn = self:GetPlayerbuttonByUnitID(sourceUnit, "Enemies")
        end
        if enemyBtn then
          self.Allies:RemoveArenaTarget(oldAllyButton, enemyBtn)
        end
        self.Allies.ArenaTargets[sourceUnit] = nil
      end
    end
  end

  
  self.Enemies.GroupPetTargets = self.Enemies.GroupPetTargets or {}
  if IsInRaid() then
    local numMembers = GetNumGroupMembers()
    for i = 1, numMembers do
      local sourceUnit = "raidpet" .. i
      local targetUnitID = raidPetTargetUnits[i]
      if targetUnitID and UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
        local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
        local oldButton = self.Enemies.GroupPetTargets[sourceUnit]

        if oldButton and oldButton ~= btn then
          self.Enemies:RemoveGroupPetTarget(oldButton, sourceUnit)
        end

        if btn then
          
          btn:UpdateRangeViaLibRangeCheck(targetUnitID)
          self.Enemies:AddGroupPetTarget(btn, sourceUnit, targetUnitID)
          self.Enemies.GroupPetTargets[sourceUnit] = btn
        else
          self.Enemies.GroupPetTargets[sourceUnit] = nil
        end
      else
        local oldButton = self.Enemies.GroupPetTargets[sourceUnit]
        if oldButton then
          self.Enemies:RemoveGroupPetTarget(oldButton, sourceUnit)
          self.Enemies.GroupPetTargets[sourceUnit] = nil
        end
      end
    end
  elseif IsInGroup() then
    local numMembers = GetNumGroupMembers() - 1
    for i = 1, numMembers do
      local sourceUnit = "partypet" .. i
      local targetUnitID = partyPetTargetUnits[i]
      if targetUnitID and UnitExists(targetUnitID) and IsEnemyUnit(targetUnitID) then
        local btn = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
        local oldButton = self.Enemies.GroupPetTargets[sourceUnit]

        if oldButton and oldButton ~= btn then
          self.Enemies:RemoveGroupPetTarget(oldButton, sourceUnit)
        end

        if btn then
          
          btn:UpdateRangeViaLibRangeCheck(targetUnitID)
          self.Enemies:AddGroupPetTarget(btn, sourceUnit, targetUnitID)
          self.Enemies.GroupPetTargets[sourceUnit] = btn
        else
          self.Enemies.GroupPetTargets[sourceUnit] = nil
        end
      else
        local oldButton = self.Enemies.GroupPetTargets[sourceUnit]
        if oldButton then
          self.Enemies:RemoveGroupPetTarget(oldButton, sourceUnit)
          self.Enemies.GroupPetTargets[sourceUnit] = nil
        end
      end
    end
  end

  
  
  
  
  
  
  
  
  
  
  
  
  
  local sweepList = self.Enemies and self.Enemies.PlayerList
  if sweepList then
    local targetPending = self._targetChangeTimer ~= nil
    for i = 1, #sweepList do
      local btn = sweepList[i]
      local uid = btn.unitID
      local compoundCC = btn.SpecClassPriority and btn.SpecClassPriority:IsCompoundLiveCCUnit(uid)
      if
        uid
        and not (btn.PlayerDetails and btn.PlayerDetails.isFakePlayer)
        and not (targetPending and uid == "target")
        and UnitExists(uid)
      then
        btn:UNIT_HEALTH(uid)
        btn:UNIT_POWER_FREQUENT(uid)
        if compoundCC then
          
          
          btn.SpecClassPriority:SyncLiveCCUnit(uid, true)
        end
      elseif compoundCC then
        
        
        btn.SpecClassPriority:SetLiveCCUnit(nil)
      end
    end
  end
end

function BattleGroundEnemies:StartTargetScanTicker()
  if self.TargetScanTicker then
    self.TargetScanTicker:Cancel()
  end
  
  
  
  
  
  
  local oocSkip = false
  self.TargetScanTicker = C_Timer.NewTicker(0.3, function()
    if not self.enabled then
      return
    end
    if InCombatLockdown() then
      oocSkip = false
    else
      oocSkip = not oocSkip
      if oocSkip then
        return
      end
    end
    self:ScanTargets()
  end)
end

function BattleGroundEnemies:StopTargetScanTicker()
  if self.TargetScanTicker then
    self.TargetScanTicker:Cancel()
    self.TargetScanTicker = nil
  end
end

function BattleGroundEnemies:PLAYER_SOFT_ENEMY_CHANGED()
  if not self.states.userIsAlive then
    return
  end
  local btn = self:GetPlayerbuttonByUnitID("softenemy", "Enemies")
  if btn then
    btn:UNIT_HEALTH("softenemy")
    btn:UNIT_POWER_FREQUENT("softenemy")
    btn:UpdateRangeViaLibRangeCheck("softenemy")
  end
end

function BattleGroundEnemies:HandleAllyTargetChanged(newTarget)
  
  if BattleGroundEnemies.currentAllyTarget then
    BattleGroundEnemies.currentAllyTarget.MyTarget:Hide()
  end

  if newTarget then
    
    newTarget.MyTarget:Show()
    BattleGroundEnemies.currentAllyTarget = newTarget
  else
    BattleGroundEnemies.currentAllyTarget = false
  end
end

function BattleGroundEnemies:HandleAllyFocusChanged(newFocus)
  
  if BattleGroundEnemies.currentAllyFocus then
    BattleGroundEnemies.currentAllyFocus.MyFocus:Hide()
  end

  if newFocus then
    
    newFocus.MyFocus:Show()
    BattleGroundEnemies.currentAllyFocus = newFocus
  else
    BattleGroundEnemies.currentAllyFocus = false
  end
end

function BattleGroundEnemies:HandleTargetChanged(newTarget)
  if BattleGroundEnemies.currentTarget then
    BattleGroundEnemies.currentTarget:UpdateEnemyUnitID("Target", false)

    if self.UserButton then
      self.UserButton:IsNoLongerTarging(BattleGroundEnemies.currentTarget)
    end
    BattleGroundEnemies.currentTarget.MyTarget:Hide()
  end

  if newTarget then 
    
    
    
    
    
    
    
    
    newTarget:UpdateEnemyUnitID("Target", "target")
    if self.UserButton then
      self.UserButton:IsNowTargeting(newTarget)
    end
    newTarget.MyTarget:Show()
    BattleGroundEnemies.currentTarget = newTarget

    
    
    
  else
    BattleGroundEnemies.currentTarget = false
  end
end

function BattleGroundEnemies:PLAYER_TARGET_CHANGED()
  
  
  
  
  
  
  if self._targetChangeTimer then
    self._targetChangeTimer:Cancel()
  end
  self._targetChangeTimer = C_Timer.NewTimer(0, function()
    self._targetChangeTimer = nil
    self:PLAYER_TARGET_CHANGED_Deferred()
  end)
end

function BattleGroundEnemies:HandleFocusChanged(newFocus)
  if BattleGroundEnemies.currentFocus then
    BattleGroundEnemies.currentFocus:UpdateEnemyUnitID("Focus", false)

    BattleGroundEnemies.currentFocus.MyFocus:Hide()
  end
  if newFocus then
    newFocus:UpdateEnemyUnitID("Focus", "focus")

    newFocus.MyFocus:Show()
    BattleGroundEnemies.currentFocus = newFocus
  else
    BattleGroundEnemies.currentFocus = false
  end
end



local function GetTrackedPlayerByUnitName(self, unitID)
  local playerName = self:GetCanonicalUnitName(unitID)
  if not playerName then
    return nil, false
  end

  local allyButton = self.Allies and self.Allies.Players and self.Allies.Players[playerName]
  if allyButton then
    return allyButton, true
  end
  return self.Enemies and self.Enemies.Players and self.Enemies.Players[playerName] or nil, false
end

function BattleGroundEnemies:PLAYER_TARGET_CHANGED_Deferred()
  self._lastClickedEnemyTarget = nil
  self._lastClickedEnemyTargetTime = nil

  local btn, isAlly = GetTrackedPlayerByUnitName(self, "target")
  if not btn then
    self:HandleTargetChanged(nil)
    self:HandleAllyTargetChanged(nil)
  elseif isAlly then
    self:HandleTargetChanged(nil)
    self:HandleAllyTargetChanged(btn)
  else
    self:HandleAllyTargetChanged(nil)
    self:HandleTargetChanged(btn)
  end
end

function BattleGroundEnemies:PLAYER_FOCUS_CHANGED()
  self._lastClickedEnemyFocus = nil
  self._lastClickedEnemyFocusTime = nil

  local btn, isAlly = GetTrackedPlayerByUnitName(self, "focus")
  if not btn then
    self:HandleFocusChanged(nil)
    self:HandleAllyFocusChanged(nil)
  elseif isAlly then
    self:HandleFocusChanged(nil)
    self:HandleAllyFocusChanged(btn)
  else
    self:HandleAllyFocusChanged(nil)
    self:HandleFocusChanged(btn)
  end
end

function BattleGroundEnemies:UPDATE_MOUSEOVER_UNIT()
  
  
  
  
  local enemyButton = self.Enemies:GetPlayerbuttonByUnitID("mouseover", "Enemies")
  if enemyButton then 
    enemyButton:UpdateAll("mouseover")
  end
end

function BattleGroundEnemies:RAID_TARGET_UPDATE()
  local containers = { self.Enemies, self.Allies }
  for c = 1, #containers do
    local container = containers[c]
    if container and container.Players then
      for _, playerButton in pairs(container.Players) do
        playerButton:UpdateRaidTargetIcon()
      end
    end
  end
end






local function IsObjectiveBG(mapId)
  return mapId == 417
    or mapId == 206
    or mapId == 1339
    or mapId == 92
    or mapId == 112
    or mapId == 397
    or mapId == 2345
    or mapId == 1460
    or mapId == 1956
end


function BattleGroundEnemies:ARENA_CROWD_CONTROL_SPELL_UPDATE(unitID, ...)
  local playerButton = nil
  local isArenaUnit = unitID and unitID:match("^arena%d")
  local states = self:GetActiveStates()
  local isObjectiveMap = states and IsObjectiveBG(states.currentMapId)

  
  
  if isObjectiveMap and not isArenaUnit then
    return
  end

  
  if isArenaUnit then
    playerButton = self.ArenaIDToPlayerButton[unitID]
  end

  
  
  
  if not playerButton then
    if not (isArenaUnit and isObjectiveMap) then
      playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
    end
  end

  local spellId, itemID = ...

  
  
  
  
  self._ccSpellCache = self._ccSpellCache or {}
  if unitID then
    self._ccSpellCache[unitID] = { spellId = spellId, itemID = itemID }
  end

  
  
  
  if not playerButton then
    playerButton = self.Allies:GetAllyButtonByUnitID(unitID)
  end

  if playerButton and playerButton.Trinket then
    
    if not playerButton.PlayerIsEnemy or self.states.real.isInArena then
      playerButton.Trinket:DisplayTrinket(spellId, itemID)
      if playerButton.PlayerIsEnemy then
        playerButton.Trinket:SetAlpha(1)
      end
    end
  end

  
  
end



function BattleGroundEnemies:ARENA_COOLDOWNS_UPDATE(unitID)
  local states = self:GetActiveStates()
  local isObjectiveMap = states and IsObjectiveBG(states.currentMapId)

  if unitID then
    
    local playerButton = nil
    local isArenaUnit = unitID and unitID:match("^arena%d")

    
    if isArenaUnit then
      playerButton = self.ArenaIDToPlayerButton[unitID]
    end

    
    
    
    if not playerButton then
      if not (isArenaUnit and isObjectiveMap) then
        playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
      end
    end

    if playerButton then
      local gotRealData = playerButton:UpdateCrowdControlCooldown(unitID)
      if not gotRealData then
        
        
        
        playerButton:ApplyFakeTrinketCooldown()
      end
    end

    
    
    if not playerButton then
      local allyButton = self.Allies:GetAllyButtonByUnitID(unitID)
      if allyButton then
        allyButton:UpdateAllyCrowdControlCooldown(unitID)
      end
    end
  else
    
    local slotCount = self.states.real.isInArena and math.max(4, GetNumArenaOpponents()) or 4
    for i = 1, slotCount do
      local arenaUnit = "arena" .. i
      
      local playerButton = self.ArenaIDToPlayerButton[arenaUnit]
      
      if not playerButton and not isObjectiveMap then
        playerButton = self:GetPlayerbuttonByUnitID(arenaUnit, "Enemies")
      end
      if playerButton then
        playerButton:UpdateCrowdControlCooldown(arenaUnit)
      end
    end

    
    if self.Allies and self.Allies.Players then
      for _, allyButton in pairs(self.Allies.Players) do
        local allyUnitID = allyButton.unitID
        if allyUnitID and UnitExists(allyUnitID) then
          allyButton:UpdateAllyCrowdControlCooldown(allyUnitID)
        end
      end
    end
  end
end


function BattleGroundEnemies:UNIT_SPELL_DIMINISH_CATEGORY_STATE_UPDATED(unitToken, stateInfo)
  if IsClassic or IsBurningCrusade or not unitToken or not stateInfo then
    return
  end

  
  
  
  
  
  if self.states.real.isInBattleground then
    return
  end

  
  local playerButton = self.ArenaIDToPlayerButton[unitToken]
  if not playerButton then
    playerButton = self:GetPlayerbuttonByUnitID(unitToken, "Enemies")
  end

  if playerButton then
    playerButton:DispatchEvent("DiminishStateUpdated", unitToken, stateInfo)
  end
end

function BattleGroundEnemies:UNIT_HEALTH(unitID) 
  local playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")

  
  if not playerButton and UnitIsFriend("player", unitID) then
    if self.Allies and self.Allies.Players then
      for _, allyButton in pairs(self.Allies.Players) do
        if allyButton.unitID == unitID then
          playerButton = allyButton
          break
        end
      end
    end
  end

  if playerButton then 
    playerButton:UNIT_HEALTH(unitID)
  end
end

BattleGroundEnemies.UNIT_HEALTH_FREQUENT = BattleGroundEnemies.UNIT_HEALTH 






function BattleGroundEnemies:UNIT_MAXHEALTH(unitID)
  local playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")

  
  if not playerButton and UnitIsFriend("player", unitID) then
    if self.Allies and self.Allies.Players then
      for _, allyButton in pairs(self.Allies.Players) do
        if allyButton.unitID == unitID then
          playerButton = allyButton
          break
        end
      end
    end
  end

  if playerButton then 
    playerButton:UNIT_MAXHEALTH(unitID)
  end
end

BattleGroundEnemies.UNIT_HEAL_PREDICTION = BattleGroundEnemies.UNIT_HEALTH
BattleGroundEnemies.UNIT_ABSORB_AMOUNT_CHANGED = BattleGroundEnemies.UNIT_HEALTH
BattleGroundEnemies.UNIT_HEAL_ABSORB_AMOUNT_CHANGED = BattleGroundEnemies.UNIT_HEALTH

local function updatePlayerPower(self, unitID, fillOnly)
  local playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")

  
  if not playerButton and UnitIsFriend("player", unitID) then
    if self.Allies and self.Allies.Players then
      for _, allyButton in pairs(self.Allies.Players) do
        if allyButton.unitID == unitID then
          playerButton = allyButton
          break
        end
      end
    end
  end

  if playerButton then
    playerButton:UNIT_POWER_FREQUENT(unitID, fillOnly)
  end
end

function BattleGroundEnemies:UNIT_POWER_UPDATE(unitID)
  updatePlayerPower(self, unitID, true)
end

BattleGroundEnemies.UNIT_MAXPOWER = BattleGroundEnemies.UNIT_POWER_UPDATE

function BattleGroundEnemies:UNIT_DISPLAYPOWER(unitID)
  updatePlayerPower(self, unitID)
end

BattleGroundEnemies.UNIT_CONNECTION = BattleGroundEnemies.UNIT_DISPLAYPOWER

BattleGroundEnemies.PendingUpdates = {}
function BattleGroundEnemies:QueueForUpdateAfterCombat(tbl, funcName)
  
  for i = 1, #BattleGroundEnemies.PendingUpdates do
    local pendingUpdate = BattleGroundEnemies.PendingUpdates[i]
    if pendingUpdate.tbl == tbl and pendingUpdate.funcName == funcName then
      return
    end
  end

  table.insert(self.PendingUpdates, { tbl = tbl, funcName = funcName })
end









local DEBUG_LOG_CAP = 1000

function BattleGroundEnemies:IsDebug()
  return (self.db and self.db.global and self.db.global.debugMode) and true or false
end

function BattleGroundEnemies:Debug(...)
  if not (self.db and self.db.global and self.db.global.debugMode) then
    return
  end
  local parts = {}
  for i = 1, select("#", ...) do
    parts[i] = tostring((select(i, ...)))
  end
  local msg = table.concat(parts, " ")
  print("|cff33ff99[BGE debug]|r", msg)
  
  
  
  local log = self.db.global.debugLog
  if not log then
    log = {}
    self.db.global.debugLog = log
  end
  log[#log + 1] = date("%m/%d %H:%M:%S") .. "  " .. msg
  if #log >= DEBUG_LOG_CAP * 2 then
    
    local keep = {}
    for i = #log - DEBUG_LOG_CAP + 1, #log do
      keep[#keep + 1] = log[i]
    end
    self.db.global.debugLog = keep
  end
end






function BattleGroundEnemies:ADDON_ACTION_BLOCKED(blockedAddon, blockedFunc)
  self:Debug(
    "ADDON_ACTION_BLOCKED",
    "addon=" .. tostring(blockedAddon),
    "func=" .. tostring(blockedFunc),
    InCombatLockdown() and "(in combat)" or "(out of combat)"
  )
end

function BattleGroundEnemies:ADDON_ACTION_FORBIDDEN(forbiddenAddon, forbiddenFunc)
  self:Debug(
    "ADDON_ACTION_FORBIDDEN",
    "addon=" .. tostring(forbiddenAddon),
    "func=" .. tostring(forbiddenFunc),
    InCombatLockdown() and "(in combat)" or "(out of combat)"
  )
end

function BattleGroundEnemies:PLAYER_REGEN_ENABLED()
  
  for i = 1, #self.PendingUpdates do
    local tbl = self.PendingUpdates[i].tbl
    local funcName = self.PendingUpdates[i].funcName
    tbl[funcName](tbl)
  end
  wipe(self.PendingUpdates)

  
  for _, buttons in pairs({
    self.Enemies and self.Enemies.InactivePlayerButtons,
    self.Allies and self.Allies.InactivePlayerButtons,
  }) do
    if buttons then
      for _, btn in ipairs(buttons) do
        if btn.pendingHide then
          btn:Hide()
          btn.pendingHide = nil
        end
      end
    end
  end

  
  
  
  
  
  for _, mf in ipairs({ self.Enemies, self.Allies }) do
    if mf and mf.enabled and (mf.NumPlayers or 0) > 0 and not mf:IsShown() then
      mf:Show()
    end
  end

  
  
  
  
  
  for _, mf in ipairs({ self.Enemies, self.Allies }) do
    if mf and mf.PlayerList and mf.NumPlayers and #mf.PlayerList > mf.NumPlayers and mf.NumPlayers > 0 then
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      if mf.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies then
        BattleGroundEnemies._lastEnemyCount = nil
        if BattleGroundEnemies.UPDATE_BATTLEFIELD_SCORE then
          BattleGroundEnemies:UPDATE_BATTLEFIELD_SCORE()
        end
      else
        if BattleGroundEnemies.GROUP_ROSTER_UPDATE then
          BattleGroundEnemies:GROUP_ROSTER_UPDATE()
        end
      end
    end
  end
end

function BattleGroundEnemies:PLAYER_REGEN_DISABLED()
  if self.states.testmodeActive then
    self:DisableTestMode()
  end
end

function BattleGroundEnemies:PlayerDead()
  self.states.userIsAlive = false
  
  
  
  
  
  
  local mainframes = { self.Enemies, self.Allies }
  for _, mf in ipairs(mainframes) do
    if mf and mf.PlayerList then
      for i = 1, #mf.PlayerList do
        local playerButton = mf.PlayerList[i]
        playerButton:UpdateRange(false, true)
        local unitID = playerButton.unitID
        if playerButton.SpecClassPriority and playerButton.SpecClassPriority:IsCompoundLiveCCUnit(unitID) then
          
          
          playerButton.SpecClassPriority:SetLiveCCUnit(nil)
        end
      end
    end
  end
end

function BattleGroundEnemies:PlayerAlive()
  
  
  
  
  local mainframes = { self.Enemies, self.Allies }
  for _, mf in ipairs(mainframes) do
    if mf and mf.PlayerList then
      for i = 1, #mf.PlayerList do
        mf.PlayerList[i]:UpdateRange(false, true)
      end
    end
  end
  
  for allyName, allyButton in pairs(self.Allies.Players) do
    allyButton:UpdateTarget()
  end
  self.states.userIsAlive = true

  
  
  
  
  
  
  
  if self.RefreshObjectiveCarriers then
    self:RefreshObjectiveCarriers()
  end
end

function BattleGroundEnemies:PLAYER_ALIVE()
  if UnitIsGhost("player") then 
    self:PlayerDead()
  else 
    self:PlayerAlive()
  end
end

function BattleGroundEnemies:PLAYER_DEAD()
  self:PlayerDead()
end



function BattleGroundEnemies:ResetAllDeadStates()
  local mainframes = { self.Allies, self.Enemies }
  for _, mf in ipairs(mainframes) do
    if mf and mf.Players then
      for _, playerButton in pairs(mf.Players) do
        if playerButton.isDead then
          playerButton:PlayerIsAlive()
        end
        
        
        
        
        playerButton:UpdateHealth(nil, 1, 0, 100, 1)
        
        
        playerButton.RaidTargetIconIndex = nil
        playerButton:DispatchEvent("UpdateRaidTargetIcon", nil)
        
        
        if playerButton.Trinket then
          playerButton.Trinket:Reset()
        end
      end
    end
  end
end

function BattleGroundEnemies:UNIT_TARGET(unitID)
  local playerButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")

  if playerButton and playerButton ~= self.UserButton then 
    playerButton:UpdateTarget()
  end

  
  
  if string.find(unitID, "^party") or string.find(unitID, "^raid") or unitID == "player" then
    local targetUnitID = unitID .. "target"
    if UnitExists(targetUnitID) then
      local targetName = self:GetCanonicalUnitName(targetUnitID)
      local enemyButton = targetName and self.Enemies.Players[targetName]
      if enemyButton then
        
        enemyButton:UNIT_HEALTH(targetUnitID)
        enemyButton:UNIT_POWER_FREQUENT(targetUnitID)
      end
    end
  end
end



local blizzardFrameVisibility = setmetatable({}, { __mode = "k" })
local function changeVisibility(frame, visible)
  if not frame then
    return
  end
  local state = blizzardFrameVisibility[frame]
  if not state then
    if visible then
      return
    end
    state = {}
    blizzardFrameVisibility[frame] = state
    local function enforceHidden()
      if not state.hidden or state.updating then
        return
      end
      state.updating = true
      frame:SetAlpha(0)
      if not InCombatLockdown() then
        local setScale = frame.SetScaleBase or frame.SetScale
        setScale(frame, 0.001)
      end
      state.updating = false
    end
    frame:HookScript("OnShow", enforceHidden)
    hooksecurefunc(frame, "SetAlpha", enforceHidden)
    hooksecurefunc(frame, "SetScale", enforceHidden)
  end
  if visible then
    if state.hidden then
      state.hidden = false
      frame:SetAlpha(state.alpha)
      local setScale = frame.SetScaleBase or frame.SetScale
      setScale(frame, state.scale)
    end
  else
    if not state.hidden then
      state.alpha = frame:GetAlpha()
      state.scale = frame:GetScale()
      state.hidden = true
    end
    state.updating = true
    frame:SetAlpha(0)
    local setScale = frame.SetScaleBase or frame.SetScale
    setScale(frame, 0.001)
    state.updating = false
  end
end

local hiddenPartyFrameParent

local function setBlizzardPartyFramesHidden(hidden)
  local frame = PartyFrame
  if not frame then
    return
  end

  local parent = frame:GetParent()
  local state = blizzardFrameVisibility[frame]
  if hidden then
    if not hiddenPartyFrameParent then
      hiddenPartyFrameParent = CreateFrame("Frame", nil, UIParent)
      hiddenPartyFrameParent:SetAllPoints(UIParent)
      hiddenPartyFrameParent:Hide()
    end
    if parent ~= hiddenPartyFrameParent then
      blizzardFrameVisibility[frame] = { parent = parent }
      frame:SetParent(hiddenPartyFrameParent)
    end
  elseif state then
    if parent == hiddenPartyFrameParent then
      frame:SetParent(state.parent)
    end
    blizzardFrameVisibility[frame] = nil
  end
end

local function shouldHideBlizzardFrames(states, profile, arenaKey, battlegroundKey)
  return (SupportsArena and states.isInArena and profile[arenaKey])
    or (states.isInBattleground and profile[battlegroundKey])
end

function BattleGroundEnemies:ToggleArenaFrames()
  if InCombatLockdown() then
    return self:QueueForUpdateAfterCombat(self, "ToggleArenaFrames")
  end
  local hidden = shouldHideBlizzardFrames(
    self.states.real,
    self.db.profile,
    "DisableArenaFramesInArena",
    "DisableArenaFramesInBattleground"
  )
  changeVisibility(ArenaEnemyFrames, not hidden)
  changeVisibility(ArenaEnemyFramesContainer, not hidden)
  changeVisibility(CompactArenaFrame, not hidden)
  if isMopClassic or IsBurningCrusade then
    changeVisibility(ArenaPrepFrames, not (self.states.real.isInArena and hidden))
  end
end

function BattleGroundEnemies:ToggleRaidFrames()
  if InCombatLockdown() then
    return self:QueueForUpdateAfterCombat(self, "ToggleRaidFrames")
  end
  local hidden = shouldHideBlizzardFrames(
    self.states.real,
    self.db.profile,
    "DisableRaidFramesInArena",
    "DisableRaidFramesInBattleground"
  )
  changeVisibility(CompactRaidFrameContainer, not hidden)
  changeVisibility(CompactRaidFrameManager, not hidden)
  
  setBlizzardPartyFramesHidden(hidden)
end

local hookedFrameGenerators = {}
function BattleGroundEnemies:InstallBlizzardFrameHooks()
  
  for _, name in ipairs({ "CompactArenaFrame_Generate", "CompactPartyFrame_Generate" }) do
    if type(_G[name]) == "function" and not hookedFrameGenerators[name] then
      hookedFrameGenerators[name] = true
      hooksecurefunc(name, function()
        if self.db then
          self:ToggleArenaFrames()
          self:ToggleRaidFrames()
        end
      end)
    end
  end
end

function BattleGroundEnemies:ADDON_LOADED()
  self:InstallBlizzardFrameHooks()
  if self.db then
    self:ToggleArenaFrames()
    self:ToggleRaidFrames()
  end
end

function BattleGroundEnemies:UpdateArenaPlayers()
  self.Enemies:CreateArenaEnemies()

  
  
  
  
  
  
  
  
  local states = self:GetActiveStates()
  local mapId = states and states.currentMapId
  if IsObjectiveBG(mapId) then
    return
  end

  if #BattleGroundEnemies.Enemies.CurrentPlayerOrder > 0 or #BattleGroundEnemies.Allies.CurrentPlayerOrder > 0 then 
    local desiredByArenaID = {}
    local numArenaOpponents = GetNumArenaOpponents()
    for i = 1, 15 do
      local unitID = "arena" .. i
      local fallbackButton
      for _, btn in ipairs(BattleGroundEnemies.Enemies.PlayerList) do
        if btn.PlayerDetails and btn.PlayerDetails.PlayerArenaUnitID == unitID then
          if btn.status == 1 then
            
            
            
            
            desiredByArenaID[unitID] = btn
            break
          end
          fallbackButton = fallbackButton or btn
        end
      end
      
      
      
      
      if not desiredByArenaID[unitID] and not fallbackButton and i <= numArenaOpponents then
        fallbackButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
      end
      desiredByArenaID[unitID] = desiredByArenaID[unitID] or fallbackButton
    end

    
    
    
    
    
    for i = 1, 15 do
      local unitID = "arena" .. i
      local previousButton = self.ArenaIDToPlayerButton[unitID]
      if previousButton and previousButton ~= desiredByArenaID[unitID] then
        self.ArenaIDToPlayerButton[unitID] = nil
        previousButton:UpdateEnemyUnitID("Arena", false)
        previousButton:DispatchEvent("ArenaOpponentHidden")
      end
    end

    for i = 1, 15 do
      local unitID = "arena" .. i
      local playerButton = desiredByArenaID[unitID]
      if playerButton then
        
        
        
        playerButton.PlayerDetails.PlayerArenaUnitID = unitID
        if i <= numArenaOpponents then
          playerButton:ArenaOpponentShown(unitID)
        elseif playerButton.SetBindings then
          
          
          
          playerButton:SetBindings()
        end
      end
    end
  end
  if self.states.real.isInArena and #self.Enemies.PlayerList == 0 and self.Enemies:ShouldBeEnabled() then
    
    
    
    
    
    
    C_Timer.After(1, function()
      self:UpdateArenaPlayers()
    end)
  end
end

local UpdateArenaPlayersTicker


function BattleGroundEnemies:DebounceUpdateArenaPlayers()
  if UpdateArenaPlayersTicker then
    UpdateArenaPlayersTicker:Cancel()
  end 

  if not self.states.real.isInArena and not self.states.real.isInBattleground then
    return
  end
  UpdateArenaPlayersTicker = CTimerNewTicker(0.5, function()
    BattleGroundEnemies:UpdateArenaPlayers()
    UpdateArenaPlayersTicker = nil
  end, 1)
end

function BattleGroundEnemies:CheckForArenaEnemies()
  
  if GetNumArenaOpponents() == 0 then
    C_Timer.After(2, function()
      self:DebounceUpdateArenaPlayers()
    end)
  else
    self:DebounceUpdateArenaPlayers()
  end
end

BattleGroundEnemies.PLAYER_UNGHOST = BattleGroundEnemies.PlayerAlive 

function BattleGroundEnemies:GetBuffsAndDebuffsForMap(mapId)
  if not mapId then
    return
  end
  
  
  
  
  return Data.BattlegroundspezificBuffs and Data.BattlegroundspezificBuffs[mapId]
end

function BattleGroundEnemies:UpdateMapID(retries)
  retries = retries or 0
  
  local mapId = C_Map.GetBestMapForUnit("player")

  if mapId and mapId ~= -1 and mapId ~= 0 then 
    self.states.real.currentMapId = mapId
  else
    self.states.real.currentMapId = false
    if retries > 5 then
      return
    end
    C_Timer.After(2, function() 
      self:UpdateMapID(retries + 1)
    end)
  end
end








local scoreRowPool = {}
local SCORE_ROW_FIELDS = {
  "name",
  "guid",
  "killingBlows",
  "honorableKills",
  "deaths",
  "honorGained",
  "faction",
  "raceName",
  "className",
  "classToken",
  "damageDone",
  "healingDone",
  "rating",
  "ratingChange",
  "prematchMMR",
  "mmrChange",
  "postmatchMMR",
  "talentSpec",
  "honorLevel",
  "roleAssigned",
  "stats",
  
  "localizedClass",
  "englishClass",
  "localizedRace",
  "englishRace",
  "sex",
  "realmName",
}

local function parseBattlefieldScore(index, result)
  if UsesLegacyScoreboard then
    local name, _, _, _, _, faction, _, raceName, className, classToken = GetBattlefieldScore(index)
    if not name then
      return
    end
    result.name = name
    result.faction = faction
    result.raceName = raceName
    result.className = className
    result.classToken = classToken
    return result
  end

  local scoreInfo = C_PvP.GetScoreInfo(index)
  if not scoreInfo then
    return
  end

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  for fi = 1, #SCORE_ROW_FIELDS do
    result[SCORE_ROW_FIELDS[fi]] = nil
  end
  result.name = scoreInfo.name
  result.guid = scoreInfo.guid
  result.killingBlows = scoreInfo.killingBlows
  result.honorableKills = scoreInfo.honorableKills
  result.deaths = scoreInfo.deaths
  result.honorGained = scoreInfo.honorGained
  result.faction = scoreInfo.faction
  result.raceName = scoreInfo.raceName
  result.className = scoreInfo.className
  result.classToken = scoreInfo.classToken
  result.damageDone = scoreInfo.damageDone
  result.healingDone = scoreInfo.healingDone
  result.rating = scoreInfo.rating
  result.ratingChange = scoreInfo.ratingChange
  result.prematchMMR = scoreInfo.prematchMMR
  result.mmrChange = scoreInfo.mmrChange
  result.postmatchMMR = scoreInfo.postmatchMMR
  result.talentSpec = scoreInfo.talentSpec
  result.honorLevel = scoreInfo.honorLevel
  result.roleAssigned = scoreInfo.roleAssigned
  result.stats = scoreInfo.stats

  if not scoreInfo.guid then
    return result
  end

  local ok, localizedClass, englishClass, localizedRace, englishRace, sex, _, realmName =
    pcall(GetPlayerInfoByGUID, scoreInfo.guid)

  if ok then
    result.localizedClass = localizedClass
    result.englishClass = englishClass
    result.localizedRace = localizedRace
    result.englishRace = englishRace
    result.sex = sex
    result.realmName = realmName
  end

  
  
  
  
  
  
  

  return result
end







function BattleGroundEnemies:UpdateFriendlyScoreboardSpecs()
  if UsesLegacyScoreboard or IsForever or self.AllyFaction == nil or not self.Allies:ShouldBeEnabled() then
    return
  end

  for i = 1, GetNumBattlefieldScores() do
    local scoreInfo = C_PvP.GetScoreInfo(i)
    if scoreInfo and scoreInfo.faction == self.AllyFaction and type(scoreInfo.name) == "string" then
      local playerButton = self.Allies.Players[self:CanonicalName(scoreInfo.name)]
      local playerDetails = playerButton and playerButton.PlayerDetails
      local talentSpec = scoreInfo.talentSpec
      local hasTalentSpec = type(talentSpec) == "string"
      if hasTalentSpec and not (issecretvalue and issecretvalue(talentSpec)) then
        hasTalentSpec = talentSpec ~= ""
      end
      if playerDetails and hasTalentSpec then
        playerDetails.PlayerSpecNameScoreboard = talentSpec
        if playerButton.SpecName then
          playerButton.SpecName:SetSpec()
        end
      end
    end
  end
end























































local function clearArenaOpponentBindings(self)
  for i = 1, 15 do
    local unitID = "arena" .. i
    local playerButton = self.ArenaIDToPlayerButton[unitID]
    if playerButton then
      local structuralUnitID = playerButton.PlayerDetails.PlayerArenaUnitID
      self.ArenaIDToPlayerButton[unitID] = nil
      playerButton:UpdateEnemyUnitID("Arena", false)
      playerButton:DispatchEvent("ArenaOpponentHidden")
      playerButton.PlayerDetails.PlayerArenaUnitID = structuralUnitID
    end
  end
end

function BattleGroundEnemies:PVP_MATCH_STATE_CHANGED()
  local state = C_PvP.GetActiveMatchState()

  if self.states.real.isInArena and not self:IsTestmodeActive() then
    for _, playerButton in ipairs(self.Enemies.PlayerList) do
      if playerButton.Power.Enabled then
        playerButton.Power:UpdateArenaVisibility()
      end
    end
  end

  local function setLiveCCForAllRows(enabled)
    local mainframes = { self.Enemies, self.Allies }
    for i = 1, #mainframes do
      local mainframe = mainframes[i]
      if mainframe and mainframe.PlayerList then
        for j = 1, #mainframe.PlayerList do
          local playerButton = mainframe.PlayerList[j]
          local module = playerButton.SpecClassPriority
          if module then
            if not enabled then
              module:SetLiveCCUnit(nil)
            else
              local unitID = playerButton.unitID
              local playerName = unitID and self:GetCanonicalUnitName(unitID)
              local exactButton = playerName and mainframe.Players and mainframe.Players[playerName]
              if self:GetBoundArenaOpponent(unitID) == playerButton or exactButton == playerButton then
                module:SyncLiveCCUnit(unitID, true)
              else
                module:SetLiveCCUnit(nil)
              end
            end
          end
        end
      end
    end
  end

  if state == Enum.PvPMatchState.Complete or state == Enum.PvPMatchState.Inactive then
    
    self._ccSpellCache = nil
  end

  
  
  

  
  
  
  
  

  if state == Enum.PvPMatchState.Engaged then
    self.betweenRounds = false
    if self.states.real.isInArena then
      
      clearArenaOpponentBindings(self)
      self:UpdateArenaPlayers()
      self:CheckForArenaEnemies()
    end
    setLiveCCForAllRows(true)
    
    
    
    self:RAID_TARGET_UPDATE()
  elseif state == Enum.PvPMatchState.Complete or state == Enum.PvPMatchState.PostRound then
    self:UPDATE_BATTLEFIELD_SCORE()

    
    
    
    
    
    
    
    
    
    if state == Enum.PvPMatchState.Complete then
      self._harvestedThisMatch = nil
    end
    self:HarvestPlayerHistory()

    if state == Enum.PvPMatchState.PostRound then
      
      
      self._ccSpellCache = nil

      self:ResetAllDeadStates()
      self.betweenRounds = true
      setLiveCCForAllRows(false)
    else
      
      
      
      
      
      
      
      
      
      
      
      self:Disable()
    end
  elseif state == Enum.PvPMatchState.Inactive then
    self.betweenRounds = false
    
    
    
    self._harvestedThisMatch = nil
  end
end





function BattleGroundEnemies:HarvestPlayerHistory()
  if UsesLegacyScoreboard then
    return
  end
  local db = self.db and self.db.global
  if not db then
    return
  end
  db.PlayerHistory = db.PlayerHistory or {}
  self._harvestedThisMatch = self._harvestedThisMatch or {}

  
  
  
  
  
  if self._scoreboardFaction ~= -1 then
    self._reassertingScoreboard = true
    self._scoreboardFaction = -1
    SetBattlefieldScoreFaction(-1)
    self._reassertingScoreboard = false
  end

  
  
  
  
  local nameToButton = {}
  for _, mf in ipairs({ self.Enemies, self.Allies }) do
    if mf and mf.Players then
      for nm, btn in pairs(mf.Players) do
        nameToButton[nm] = btn
      end
    end
  end

  local now = time()
  local numScores = GetNumBattlefieldScores()
  for i = 1, numScores do
    local scoreInfo = C_PvP.GetScoreInfo(i)
    
    
    
    
    
    
    
    
    
    
    
    
    local nameOk = scoreInfo
      and type(scoreInfo.name) == "string"
      and not (issecretvalue and issecretvalue(scoreInfo.name))
      and scoreInfo.classToken
      and type(scoreInfo.guid) == "string"
      and not (issecretvalue and issecretvalue(scoreInfo.guid))
      and scoreInfo.guid:match("^Player%-%d+%-[%dA-Fa-f]+$") ~= nil
    if nameOk then
      local key = self:CanonicalName(scoreInfo.name)
      if key and not self._harvestedThisMatch[key] then
        local existing = db.PlayerHistory[key] or {}

        
        
        
        
        
        
        
        
        local LEGACY_TO_MODERN_SEX = { [1] = 2, [2] = 0, [3] = 1 }
        local sex, realm, guild, powerType
        local btn = nameToButton[key]
        if btn and btn.PlayerDetails then
          local g = btn.PlayerDetails.gender
          if g and not (issecretvalue and issecretvalue(g)) then
            sex = g 
          end
          local gn = btn.PlayerDetails.GuildName
          
          
          if gn ~= nil and not (issecretvalue and issecretvalue(gn)) then
            guild = gn
          end
          local pt = btn.PlayerDetails.lastPowerType
          if pt then
            powerType = pt
          end
        end
        
        
        if scoreInfo.guid and not (issecretvalue and issecretvalue(scoreInfo.guid)) then
          local ok, _, _, _, _, gpiSex, _, rl = pcall(GetPlayerInfoByGUID, scoreInfo.guid)
          if ok then
            
            
            realm = realm or rl
            if not sex and gpiSex then
              sex = LEGACY_TO_MODERN_SEX[gpiSex] or gpiSex
            end
          end
        end

        
        
        
        local guildToStore
        if guild ~= nil then
          guildToStore = guild
        else
          guildToStore = existing.GuildName
        end
        local lastSpec = scoreInfo.talentSpec
        if IsForever and not self.ButtonModules.SpecName:GetForeverSpecData(scoreInfo.classToken, lastSpec) then
          lastSpec = existing.lastSpec
        end
        db.PlayerHistory[key] = {
          name = key,
          guid = scoreInfo.guid,
          classToken = scoreInfo.classToken,
          raceName = scoreInfo.raceName,
          gender = sex or existing.gender,
          GuildName = guildToStore,
          lastPowerType = powerType or existing.lastPowerType,
          realmName = realm or existing.realmName,
          lastSpec = lastSpec,
          lastRole = scoreInfo.roleAssigned,
          honorLevel = scoreInfo.honorLevel,
          seenCount = (existing.seenCount or 0) + 1,
          lastSeenAt = now,
        }
        self._harvestedThisMatch[key] = true
      end
    end
  end
end
































function BattleGroundEnemies:HarvestRaidRoster()
  local db = self.db and self.db.global
  if not db then
    return
  end
  if not self:IsInPvPInstance() then
    return
  end
  db.PlayerHistory = db.PlayerHistory or {}

  local now = time()

  local specName = (IsForever or isMopClassic) and self.ButtonModules.SpecName
  local function harvestUnit(unit)
    if not UnitExists(unit) then
      return
    end
    
    local isPlayer = UnitIsPlayer(unit)
    if not isPlayer then
      return
    end
    local guid = UnitGUID(unit)
    
    
    
    if type(guid) ~= "string" or guid:match("^Player%-%d+%-[%dA-Fa-f]+$") == nil then
      return
    end

    
    
    local key = self:GetCanonicalUnitName(unit)
    if not key then
      return
    end

    local existing = db.PlayerHistory[key] or {}

    
    
    
    
    
    
    
    
    local classToken = UnitClassBase(unit)
    local raceName = UnitRace(unit) 
    if not classToken and not raceName then
      return
    end

    local gender = UnitSexBase(unit) 
    local honor = UnitHonorLevel and UnitHonorLevel(unit)
    local powerType = UnitPowerType(unit) 

    local guildName = GetGuildInfo(unit)
    local guildToStore
    if guildName then
      guildToStore = guildName
    else
      
      
      
      
      
      guildToStore = false
    end

    
    
    
    local realm
    local okGpi, _, _, _, _, _, _, rl = pcall(GetPlayerInfoByGUID, guid)
    if okGpi and type(rl) == "string" and rl ~= "" then
      realm = rl
    end

    db.PlayerHistory[key] = {
      name = key,
      guid = guid,
      classToken = classToken or existing.classToken,
      raceName = raceName or existing.raceName,
      gender = gender or existing.gender,
      GuildName = guildToStore,
      lastPowerType = powerType or existing.lastPowerType,
      realmName = realm or existing.realmName,
      lastSpec = (specName and specName:GetSharedSpec(key, classToken, gender)) or existing.lastSpec,
      lastRole = existing.lastRole, 
      honorLevel = honor or existing.honorLevel,
      seenCount = existing.seenCount or 0, 
      lastSeenAt = now,
    }
  end

  harvestUnit("player")
  if IsInRaid() then
    local n = GetNumGroupMembers() or 0
    for i = 1, n do
      harvestUnit("raid" .. i)
    end
  elseif IsInGroup() then
    
    local n = (GetNumGroupMembers() or 0) - 1
    for i = 1, n do
      harvestUnit("party" .. i)
    end
  end
end

function BattleGroundEnemies:SetAllyFaction(allyFaction)
  local changed = self.AllyFaction ~= allyFaction
  self.EnemyFaction = allyFaction == 0 and 1 or 0
  self.AllyFaction = allyFaction
  
  
  
  
  
  
  
  
  if changed then
    if self.Enemies and self.Enemies.UpdatePlayerCountText then
      self.Enemies:UpdatePlayerCountText()
    end
    if self.Allies and self.Allies.UpdatePlayerCountText then
      self.Allies:UpdatePlayerCountText()
    end
  end
end

local function getArenaPartyPeerNames(self)
  local names = {}
  for i = 1, GetNumGroupMembers() - 1 do
    local name = self:GetCanonicalUnitName("party" .. i)
    if name then
      names[name] = true
    end
  end
  return names
end

function BattleGroundEnemies:UPDATE_BATTLEFIELD_SCORE()
  
  
  
  
  
  
  local scoreboardShown = (PVPMatchScoreboard and PVPMatchScoreboard:IsShown())
    or (PVPMatchResults and PVPMatchResults:IsShown())
    or (UsesLegacyScoreboard and WorldStateScoreFrame:IsShown())
  
  
  
  
  if self._reassertingScoreboard then
    return
  end
  local states = self.states.real
  if not (states.isInBattleground or states.isInArena) then
    return
  end
  if UsesLegacyScoreboard then
    if not self.enabled then
      return
    end
    if GetBattlefieldWinner() ~= nil then
      self:Disable()
      return
    end
  end

  if UsesLegacyScoreboard and scoreboardShown and self._scoreboardFaction ~= allTeamsFaction then
    return
  end
  if not scoreboardShown then
    if self._scoreboardFaction ~= allTeamsFaction then
      self._reassertingScoreboard = true
      self._scoreboardFaction = allTeamsFaction
      SetBattlefieldScoreFaction(allTeamsFaction)
      self._reassertingScoreboard = false
      return
    end
  end

  
  
  
  
  
  
  
  

  
  
  
  if UsesLegacyScoreboard and self.AllyFaction == nil then
    local faction = GetBattlefieldArenaFaction()
    for index = 1, GetNumBattlefieldScores() do
      local name, _, _, _, _, rowFaction = GetBattlefieldScore(index)
      if name and self:CanonicalName(name) == self.UserDetails.PlayerName then
        if faction == rowFaction then
          self:SetAllyFaction(faction)
        end
        break
      end
    end
  end
  if not UsesLegacyScoreboard and self.AllyFaction == nil then
    local ok, myInfo = pcall(C_PvP.GetScoreInfoByPlayerGuid, UnitGUID("player"))
    
    
    
    
    
    
    if
      ok
      and myInfo
      and myInfo.faction ~= nil
      and type(myInfo.name) == "string"
      and not (issecretvalue and issecretvalue(myInfo.name))
    then
      local raidNames = nil
      local isArenaParty = self.states.real.isInArena and not IsInRaid()
      if IsInRaid() then
        raidNames = {}
        for i = 1, GetNumGroupMembers() or 0 do
          local memberName
          if UsesSurnames then
            memberName = self:GetCanonicalUnitName("raid" .. i)
          else
            memberName = GetRaidRosterInfo(i)
          end
          if
            type(memberName) == "string"
            and not (issecretvalue and issecretvalue(memberName))
            and memberName ~= myInfo.name
          then
            raidNames[memberName] = true
          end
        end
      elseif isArenaParty then
        raidNames = getArenaPartyPeerNames(self)
      end

      if raidNames and next(raidNames) then
        
        
        local REQUIRED_PEERS = self.states.real.isInArena and GetNumGroupMembers() == 2 and 1 or 2
        local agreed = 0
        for i = 1, GetNumBattlefieldScores() do
          local row = C_PvP.GetScoreInfo(i)
          local peerName = row and row.name
          if isArenaParty and type(peerName) == "string" then
            peerName = self:CanonicalName(peerName)
          end
          if row and type(peerName) == "string" and row.faction ~= nil and raidNames[peerName] then
            if row.faction == myInfo.faction then
              agreed = agreed + 1
              if agreed >= REQUIRED_PEERS then
                self:SetAllyFaction(myInfo.faction)
                break
              end
            else
              
              
              break
            end
          end
        end
      end
    end
  end

  
  
  
  if self.AllyFaction == nil then
    return
  end

  
  
  self:UpdateFriendlyScoreboardSpecs()

  local _, _, _, _, numEnemies = GetBattlefieldTeamInfo(self.EnemyFaction)

  if numEnemies then
    self.Enemies:SetRealPlayerCount(numEnemies)
  end

  
  
  
  
  
  
  
  
  
  
  if not self.Enemies:ShouldBeEnabled() then
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    if not self.Enemies._disabledTeardownDone then
      self.Enemies:RemoveAllPlayersFromAllSources()
      self._lastEnemyCount = nil
      self.Enemies._disabledTeardownDone = true
    end
    return
  end
  self.Enemies._disabledTeardownDone = nil

  
  
  
  
  
  
  
  
  if numEnemies and self._lastEnemyCount == numEnemies then
    return
  end

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  BattleGroundEnemies.Enemies:BeforePlayerSourceUpdate(self.consts.PlayerSources.Scoreboard)

  
  
  
  wipe(BattleGroundEnemies.scoreboardSpecByName)

  local numScores = GetNumBattlefieldScores()
  for i = 1, numScores do
    local row = scoreRowPool[i]
    if not row then
      row = {}
      scoreRowPool[i] = row
    end
    local score = parseBattlefieldScore(i, row)
    
    
    if score and score.faction and score.name and score.classToken then
      if score.faction == self.EnemyFaction then
        BattleGroundEnemies.Enemies:AddPlayerToSource(self.consts.PlayerSources.Scoreboard, score)
      elseif score.faction == self.AllyFaction then
        
        
        BattleGroundEnemies.scoreboardSpecByName[self:CanonicalName(score.name)] = score.talentSpec
      end
    end
  end

  BattleGroundEnemies.Enemies:AfterPlayerSourceUpdate()
  self._lastEnemyCount = numEnemies

  
  
  
  
  local allySpecCount = 0
  for _ in pairs(BattleGroundEnemies.scoreboardSpecByName) do
    allySpecCount = allySpecCount + 1
  end
  local grew = allySpecCount > (self._allySpecCount or 0)
  self._allySpecCount = allySpecCount
  if grew and self.GROUP_ROSTER_UPDATE then
    self:GROUP_ROSTER_UPDATE()
  end

  
  
  
  
  if self.RefreshObjectiveCarriers then
    self:RefreshObjectiveCarriers()
  end
end

function BattleGroundEnemies:GROUP_ROSTER_UPDATE()
  
  
  
  
  
  
  
  
  
  
  local _, instanceType = IsInInstance()
  if instanceType ~= "pvp" and instanceType ~= "arena" and not self:IsTestmodeActive() then
    return
  end
  self.Allies:BeforePlayerSourceUpdate(self.consts.PlayerSources.GroupMembers)
  self.Allies.groupLeader = nil
  self.Allies.assistants = {}

  

  

  local numGroupMembers = GetNumGroupMembers()
  self.Allies:SetRealPlayerCount(numGroupMembers)

  local addedCount = 0

  
  
  
  local selfRaidRole = nil

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  local buildAllies = self.Allies:ShouldBeEnabled()

  if buildAllies then
    if IsInRaid() then
      for i = 1, numGroupMembers do 
        local name, rank, _, _, _, classToken, _, _, _, role, _, _ = GetRaidRosterInfo(i)
        if UsesSurnames then
          name = self:GetCanonicalUnitName("raid" .. i)
        end

        
        if type(name) == "string" and self:CanonicalName(name) == self.UserDetails.PlayerName then
          selfRaidRole = role
        elseif type(name) == "string" and rank and classToken then
          
          
          
          self.Allies:AddGroupMember(name, rank == 2, rank == 1, classToken, "raid" .. i, role)
          addedCount = addedCount + 1
        end
      end
    else
      
      for i = 1, numGroupMembers do
        local unitID = "party" .. i
        local name = self:GetCanonicalUnitName(unitID)

        local classToken = select(2, UnitClass(unitID))

        if type(name) == "string" and classToken then
          self.Allies:AddGroupMember(name, UnitIsGroupLeader(unitID), UnitIsGroupAssistant(unitID), classToken, unitID)
          addedCount = addedCount + 1
        end
      end
    end
  end

  self.UserDetails.isGroupLeader = UnitIsGroupLeader("player")
  self.UserDetails.isGroupAssistant = UnitIsGroupAssistant("player")
  if buildAllies then
    self.Allies:AddGroupMember(
      self.UserDetails.PlayerName,
      self.UserDetails.isGroupLeader,
      self.UserDetails.isGroupAssistant,
      self.UserDetails.PlayerClass,
      "player",
      selfRaidRole
    )
  end
  self.Allies:AfterPlayerSourceUpdate()
  self.Allies:UpdateAllUnitIDs()

  
  
  self:UpdateFriendlyScoreboardSpecs()

  
  if self.Allies.Players then
    for _, allyButton in pairs(self.Allies.Players) do
      allyButton:UpdateRaidTargetIcon()
    end
  end

  
  _, instanceType = IsInInstance()
  if instanceType == "arena" then
    self:ARENA_COOLDOWNS_UPDATE()
  end

  
  
  
  
  
  
  
  
  
  
  
  local actualAllies = 0
  for _ in pairs(self.Allies.Players or {}) do
    actualAllies = actualAllies + 1
  end
  if buildAllies and actualAllies < numGroupMembers and not self.betweenRounds then
    if not self.allyRosterRetryTimer then
      local retries = 0
      self.allyRosterRetryTimer = C_Timer.NewTicker(1, function()
        retries = retries + 1
        self:GROUP_ROSTER_UPDATE()
        
        
        if self.allyRosterRetryTimer and retries >= 30 then
          self.allyRosterRetryTimer:Cancel()
          self.allyRosterRetryTimer = nil
        end
      end)
    end
  else
    
    if self.allyRosterRetryTimer then
      self.allyRosterRetryTimer:Cancel()
      self.allyRosterRetryTimer = nil
    end
  end

  
  
  
  
  if self.HarvestRaidRoster then
    self:HarvestRaidRoster()
  end
end

BattleGroundEnemies.PARTY_LEADER_CHANGED = BattleGroundEnemies.GROUP_ROSTER_UPDATE









function BattleGroundEnemies:PLAYER_ENTERING_WORLD()
  
  

  
  
  
  

  if self.states.testmodeActive then
    self:DisableTestMode()
  end

  wipe(self.ArenaIDToPlayerButton)
  self.Enemies:RemoveAllPlayersFromAllSources()
  
  
  self._lastEnemyCount = nil

  local prevInstanceType = self.cachedInstanceType
  local _, zone = IsInInstance()
  self.cachedInstanceType = zone

  
  
  
  
  local enteringPvP = (zone == "pvp" or zone == "arena") and prevInstanceType ~= zone
  local leavingPvP = (prevInstanceType == "pvp" or prevInstanceType == "arena") and zone ~= prevInstanceType
  if enteringPvP or leavingPvP then
    
    self.AllyFaction = nil
    self.EnemyFaction = nil
    if enteringPvP then
      
      
      self.Allies._warnedNoCustomProfile = nil
      self.Enemies._warnedNoCustomProfile = nil
    end

    
    
    
    
    
  end

  if zone == "pvp" or (SupportsArena and zone == "arena") then
    if zone == "arena" then
      BattleGroundEnemies.states.real.isInArena = true
      
      
      self:ARENA_COOLDOWNS_UPDATE()
    else
      BattleGroundEnemies.states.real.isInBattleground = true

      C_Timer.After(5, function() 
        if isMopClassic then
          self.states.real.isRatedBG = C_PvP.IsRatedMap()
          self.states.real.isSoloRBG = false
        elseif C_PvP then
          self.states.real.isRatedBG = not not C_PvP.IsRatedBattleground and C_PvP.IsRatedBattleground()
          self.states.real.isSoloRBG = not not C_PvP.IsSoloRBG and C_PvP.IsSoloRBG()
        else
          self.states.real.isRatedBG = not not IsRatedBattleground and IsRatedBattleground()
          self.states.real.isSoloRBG = false
        end

        self:UPDATE_BATTLEFIELD_SCORE() 

        
        
        
        
        
        
        
        
        
        self.Allies:SelectPlayerCountProfile(true)
        self:GROUP_ROSTER_UPDATE()
      end)
    end
  else
    self.states.real.isInArena = false
    self.states.real.isInBattleground = false
    self.states.real.isSoloRBG = false
    self.states.real.isRatedBG = false
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    self.Enemies:SelectPlayerCountProfile(true)
    self.Allies:SelectPlayerCountProfile(true)
  end

  self:CheckEnableState()
  self:UpdateMapID()
  self:ToggleArenaFrames()
  self:ToggleRaidFrames()
end
