local Data = select(2, ...)

local BattleGroundEnemies = BattleGroundEnemies

local UNITID_PRIORITY_KEYS = {
  "Arena",
  "Target",
  "Focus",
  "Nameplate",
  "SoftEnemy",
  "Mouseover",
  "TargetTarget",
  "FocusTarget",
  "PetTarget",
  "GroupTarget",
  "GroupPetTarget",
  "NameplateTarget",
  "ArenaTarget",
}

local FAKE_TRINKET = true
local FAKE_TRINKET_DURATION = 120
local FAKE_TRINKET_HEALER_DURATION = 90
local FAKE_TRINKET_SPELL = 208683

local After = C_Timer.After
local C_PvP = C_PvP
local CreateFrame = CreateFrame
local GetTime = GetTime
local InCombatLockdown = InCombatLockdown
local RequestCrowdControlSpell = C_PvP.RequestCrowdControlSpell
local UnitExists = UnitExists
local UnitInRange = UnitInRange
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsVisible = UnitIsVisible
local CheckInteractDistance = CheckInteractDistance
local IsItemInRange = C_Item and C_Item.IsItemInRange
local C_Item = C_Item
local C_Spell = C_Spell
local C_SpellBook = C_SpellBook
local UnitCanAttack = UnitCanAttack
local isMopClassic = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
local isRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local IsForever = Data.IsForever
local IsBurningCrusade = Data.IsBurningCrusade
local IsClassicEra = Data.IsClassicEra
local issecretvalue = issecretvalue

local ipairs = ipairs
local wipe = wipe
local table_sort = table.sort
local math_floor = math.floor
local math_random = math.random
local pairs = pairs
local table_insert = table.insert
local type = type
local unpack = unpack

local InCombatLockdownRestriction = function(unit)
  return InCombatLockdown() and not UnitCanAttack("player", unit)
end

local function getSpecData(specName, class, spec)
  if type(spec) ~= "string" or issecretvalue(spec) then
    return
  end
  if IsForever then
    return specName:GetForeverSpecData(class, spec)
  end
  local specs = Data.Classes[class]
  return specs and specs[spec]
end

local function getSavedSpecData(details, role, specName)
  local spec = details.PlayerSpecName
  if IsForever then
    local db = BattleGroundEnemies.db
    local history = db and db.global and db.global.PlayerHistory and db.global.PlayerHistory[details.PlayerName]
    spec = history and history.lastSpec
  end

  local specData = getSpecData(specName, details.PlayerClass, spec)
  if not specData then
    return
  end

  local hasCurrentRole = not issecretvalue(role)
    and details._PlayerRoleSource ~= "harvest"
    and (role == "TANK" or role == "HEALER" or role == "DAMAGER" or (type(role) == "number" and role >= 2))

  if not hasCurrentRole or (not IsForever and specData.roleID == role) then
    return specData
  end
end

local dragController = CreateFrame("Frame")
dragController.target = nil

local function dragOnUpdate(self)
  local target = self.target
  if not target then
    self:SetScript("OnUpdate", nil)
    return
  end
  if InCombatLockdown() then

    return
  end
  local cx, cy = GetCursorPosition()
  local scale = target:GetEffectiveScale()
  local dx = (cx - self.startCursorX) / scale
  local dy = (cy - self.startCursorY) / scale
  target:ClearAllPoints()
  target:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", self.startLeft + dx, self.startTop + dy)
end

local function beginDrag(target)
  if not target then
    return false
  end
  if InCombatLockdown() then

    return false
  end
  local left, top = target:GetLeft(), target:GetTop()
  if not left or not top then
    return false
  end
  dragController.target = target
  dragController.startCursorX, dragController.startCursorY = GetCursorPosition()
  dragController.startLeft = left
  dragController.startTop = top
  dragController:SetScript("OnUpdate", dragOnUpdate)
  return true
end

local function endDrag()
  dragController:SetScript("OnUpdate", nil)
  local target = dragController.target
  dragController.target = nil
  return target
end

local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")
local LRC = LibStub("LibRangeCheck-3.0")

local isEnemyWithinRange
do
  local rangeItems = Data.RangeItems
  local rangeSpells = Data.RangeSpells
  local tiers = {}
  local itemTiers = {}
  local failedItems = {}
  local frame = CreateFrame("Frame")
  local started = false

  local function selectRangeItem(tier)
    wipe(tier.items)
    for _, id in ipairs(rangeItems[tier.yards]) do
      if C_Item.IsItemDataCachedByID(id) and C_Item.GetItemInfo(id) then
        tier.items[#tier.items + 1] = id
      end
    end
    if #tier.items > 0 or tier.pending then
      return
    end
    for _, id in ipairs(rangeItems[tier.yards]) do
      if not failedItems[id] and C_Item.DoesItemExistByID(id) then
        tier.pending = id
        C_Item.RequestLoadItemDataByID(id)
        After(10, function()
          if tier.pending == id then
            tier.pending = nil
            failedItems[id] = true
            selectRangeItem(tier)
          end
        end)
        return
      end
    end
  end

  for yards, ids in pairs(rangeItems) do
    local tier = { yards = yards, items = {} }
    tiers[#tiers + 1] = tier
    for _, id in ipairs(ids) do
      itemTiers[id] = tier
    end
  end
  table_sort(tiers, function(a, b)
    return a.yards < b.yards
  end)

  local function refreshItems()
    for _, tier in ipairs(tiers) do
      selectRangeItem(tier)
    end
  end

  frame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
  frame:SetScript("OnEvent", function(_, _, id, success)
    local tier = itemTiers[id]
    if not started or not tier then
      return
    end
    if tier.pending == id then
      tier.pending = nil
      if not success or not C_Item.IsItemDataCachedByID(id) or not C_Item.GetItemInfo(id) then
        failedItems[id] = true
      end
    end
    selectRangeItem(tier)
  end)

  local function checkItemRange(unitID, range)
    for _, tier in ipairs(tiers) do
      if tier.yards >= range then
        for _, id in ipairs(tier.items) do
          local inside = C_Item.IsItemInRange(id, unitID)
          if not (issecretvalue and issecretvalue(inside)) and inside ~= nil then
            if not inside or tier.yards == range then
              return inside
            end
            return nil, tier.yards
          end
        end
      end
    end
  end

  function isEnemyWithinRange(unitID, range)
    if not UnitCanAttack("player", unitID) then
      return true
    end

    if not started then
      started = true
      LRC.RegisterCallback(tiers, LRC.CHECKERS_CHANGED, refreshItems)
      refreshItems()
    end

    local inside, upperBound = checkItemRange(unitID, range)
    if inside ~= nil then
      return inside
    end

    for _, spellID in ipairs(rangeSpells) do
      if C_SpellBook.IsSpellKnown(spellID) then
        local info = C_Spell.GetSpellInfo(spellID)
        if info and info.minRange == 0 and info.maxRange > 0 and info.maxRange >= range
          and (not upperBound or info.maxRange < upperBound)
          and LRC:GetHarmChecker(math_floor(info.maxRange + 0.5), true) then
          local spellInRange = C_Spell.IsSpellInRange(spellID, unitID)
          if not (issecretvalue and issecretvalue(spellInRange)) then
            if spellInRange == false or (spellInRange and info.maxRange == range) then
              return spellInRange
            elseif spellInRange then
              upperBound = info.maxRange
            end
          end
        end
      end
    end
    return true
  end
end

local classHarmSpells = {
  ROGUE = { 2094, 15 },
  EVOKER = { 361469, 25 },
  WARRIOR = { 57755, 30 },
  PALADIN = { 20271, 30 },
  DEATHKNIGHT = { 47541, 30 },
  DEMONHUNTER = { 185123, 30 },
  HUNTER = { 185358, 40 },
  MAGE = { 116, 40 },
  WARLOCK = { 686, 40 },
  PRIEST = { 585, 40 },
  SHAMAN = { 188196, 40 },
  DRUID = { 8921, 40 },
  MONK = { 117952, 40 },
}

local function checkInteractDist(unitID)
  if InCombatLockdownRestriction(unitID) then
    return false
  end
  if not CheckInteractDistance then
    return false
  end
  local s2, r2 = pcall(CheckInteractDistance, unitID, 2)
  if s2 and r2 then
    return true
  end
  local s1, r1 = pcall(CheckInteractDistance, unitID, 1)
  if s1 and r1 then
    return true
  end
  local s4, r4 = pcall(CheckInteractDistance, unitID, 4)
  if s4 and r4 then
    return true
  end
  return false
end

local function isItemInRange(unitID)
  if InCombatLockdownRestriction(unitID) then
    return false
  end
  if not IsItemInRange then
    return false
  end
  local r1 = IsItemInRange(140786, unitID)
  if r1 then
    return true
  end
  local r2 = IsItemInRange(116139, unitID)
  if r2 then
    return true
  end
  return false
end

local function isSpellInRange(unitID, myClass)
  if not C_Spell or not C_Spell.IsSpellInRange then
    return false
  end
  if not myClass then
    return false
  end
  local spellData = classHarmSpells[myClass]
  if not spellData then
    return false
  end
  local result = C_Spell.IsSpellInRange(spellData[1], unitID)
  if result then
    return true
  end
  return false
end

local playerHighlightBackdrops = {}

local function applyPlayerHighlightSettings(frame, borderSize, color)
  if not frame:IsShown() then
    return
  end

  local backdrop = playerHighlightBackdrops[borderSize]
  if not backdrop then
    backdrop = {
      bgFile = "Interface/Buttons/WHITE8X8",
      edgeFile = "Interface/Buttons/WHITE8X8",
      edgeSize = borderSize,
    }
    playerHighlightBackdrops[borderSize] = backdrop
  end
  frame:SetBackdrop(backdrop)
  frame:SetBackdropColor(0, 0, 0, 0)
  frame:SetBackdropBorderColor(unpack(color))
end

local function createPlayerHighlight(playerButton, settingName)
  local frame = CreateFrame("Frame", nil, playerButton, BackdropTemplateMixin and "BackdropTemplate")
  frame:Hide()
  frame:SetScript("OnShow", function(self)
    local profile = BattleGroundEnemies.db.profile
    applyPlayerHighlightSettings(self, profile[settingName .. "_BorderSize"], profile[settingName .. "_Color"])
  end)
  return frame
end

function BattleGroundEnemies:CreatePlayerButton(mainframe, num)

  local isEnemyButton = mainframe.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies
  local playerButton = CreateFrame(
    "Button",
    "BattleGroundEnemies" .. mainframe.PlayerType .. "frame" .. num,
    mainframe,
    isEnemyButton and "SecureActionButtonTemplate" or "SecureUnitButtonTemplate"
  )
  playerButton:RegisterForClicks("AnyUp")
  if isEnemyButton then

    playerButton:SetAttribute("useOnKeyDown", false)
  end
  playerButton:SetPropagateMouseMotion(true)
  playerButton:Hide()

  playerButton:SetScript("PostClick", function(self, mouseButton)
    if not self.PlayerIsEnemy or not self.config then
      return
    end
    local bindingType = self.config[(mouseButton or "") .. "Type"]
    if bindingType == "Target" then
      BattleGroundEnemies._lastClickedEnemyTarget = self
      BattleGroundEnemies._lastClickedEnemyTargetTime = GetTime()
    elseif bindingType == "Focus" then
      BattleGroundEnemies._lastClickedEnemyFocus = self
      BattleGroundEnemies._lastClickedEnemyFocusTime = GetTime()
    end
  end)

  playerButton.ButtonEvents = playerButton.ButtonEvents or {}

  playerButton.PlayerType = mainframe.PlayerType
  playerButton.PlayerIsEnemy = playerButton.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies
  playerButton.MainFrame = mainframe
  playerButton.UnitIDs = { TargetedByEnemy = {} }

  playerButton:SetScript("OnSizeChanged", function(self, width, height)

    self:DispatchEvent("PlayerButtonSizeChanged", width, height)
  end)

  function playerButton:GetOppositeMainFrame()
    if self.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies then
      return BattleGroundEnemies.Allies
    else
      return BattleGroundEnemies.Enemies
    end
  end

  function playerButton:OnDragStart()
    if BattleGroundEnemies.db.profile.Locked then
      return
    end
    beginDrag(self:GetParent())
  end

  function playerButton:OnDragStop()

    local parent = endDrag() or self:GetParent()
    if not parent then
      return
    end

    local scale = self:GetEffectiveScale()

    local growDownwards = (self.playerCountConfig.BarVerticalGrowdirection == "downwards")
    local growRightwards = (self.playerCountConfig.BarHorizontalGrowdirection == "rightwards")

    if growDownwards then
      self.playerCountConfig.Position_Y = parent:GetTop() * scale
    else
      self.playerCountConfig.Position_Y = parent:GetBottom() * scale
    end

    if growRightwards then
      self.playerCountConfig.Position_X = parent:GetLeft() * scale
    else
      self.playerCountConfig.Position_X = parent:GetRight() * scale
    end
    AceConfigRegistry:NotifyChange("BattleGroundEnemiesFixed")
  end

  function playerButton:UpdateAll(temporaryUnitID, skipSnapshot)
    local updateStuffWithEvents = false
    local unitID

    if temporaryUnitID then
      updateStuffWithEvents = true
      unitID = temporaryUnitID

    else
      if self.unitID then
        unitID = self.unitID

        if (not self.PlayerIsEnemy) or self.UnitIDs.HasAllyUnitID then
          updateStuffWithEvents = true

        end
      end
    end
    if not unitID then
      return
    end

    if not UnitExists(unitID) then
      return
    end

    if updateStuffWithEvents then

      if (temporaryUnitID or not self.PlayerIsEnemy) and not skipSnapshot then
        self:UNIT_POWER_FREQUENT(unitID)
        self:UNIT_HEALTH(unitID)
      end
    end

    self:UpdateRaidTargetIcon()
    self:UpdateRangeViaLibRangeCheck(unitID)
    self:UpdateTarget()
    self:DispatchEvent("PeriodicUpdate", unitID)
  end

  function playerButton:GetSpecData()
    if not self.PlayerDetails then
      return
    end
    if IsBurningCrusade then
      local _, icon, role = BattleGroundEnemies.ButtonModules.SpecName:GetBurningCrusadeArenaSpec(self)
      if icon then
        return { specIcon = icon, roleID = role }
      end
      return
    end
    if IsClassicEra then
      return
    end

    local class = self.PlayerDetails.PlayerClass
    local spec = self.PlayerDetails.PlayerSpecName
    if class and not (issecretvalue and issecretvalue(class)) and (isMopClassic or IsForever) then
      local details = self.PlayerDetails
      local specName = BattleGroundEnemies.ButtonModules.SpecName
      local currentSpec = specName:GetCurrentSpec(self)
      if type(currentSpec) == "string" and not issecretvalue(currentSpec) then
        return getSpecData(specName, class, currentSpec)
      end
      if IsForever or details._PlayerSpecNameSource == "harvest" then
        return getSavedSpecData(details, details.PlayerRole, specName)
      end
    end
    if class and spec and not (issecretvalue and (issecretvalue(class) or issecretvalue(spec))) then
      local details = self.PlayerDetails
      if isRetail and not self.PlayerIsEnemy and details._PlayerSpecNameSource == "harvest" then
        return getSavedSpecData(details, details.groupRole)
      end
      local specs = Data.Classes[class]
      return specs and specs[spec]
    end
  end

  function playerButton:PlayerDetailsChanged()
    self:SetBindings()
    self:ApplyModuleSettings()
  end

  function playerButton:UpdateRaidTargetIcon(forceIndex)

    if self.PlayerIsEnemy and BattleGroundEnemies.states.real.isInArena and not forceIndex then
      if self.RaidTargetIconIndex then
        self.RaidTargetIconIndex = nil
        self:DispatchEvent("UpdateRaidTargetIcon", nil)
      end
      return
    end

    local unit = self:GetUnitID()
    local newIndex = forceIndex
    if unit then
      newIndex = GetRaidTargetIndex(unit)
      if newIndex and not issecretvalue(newIndex) then
        if newIndex == 8 and (not self.RaidTargetIconIndex or self.RaidTargetIconIndex ~= 8) then

          if
            BattleGroundEnemies:GetActiveStates().isRatedBG
            and BattleGroundEnemies.db.profile.RBG.TargetCalling_NotificationEnable
          then
            local LSM = LibStub("LibSharedMedia-3.0")
            local path = LSM:Fetch("sound", BattleGroundEnemies.db.profile.RBG.TargetCalling_NotificationSound, true)
            if path then
              PlaySoundFile(path, "Master")
            end
          end
        end
      end
    end
    self.RaidTargetIconIndex = newIndex
    self:DispatchEvent("UpdateRaidTargetIcon", self.RaidTargetIconIndex)
  end

  function playerButton:UpdateCrowdControlCooldown(unitID)

    local spellId, itemID = C_PvP.GetArenaCrowdControlInfo(unitID)

    local durationObj = C_PvP.GetArenaCrowdControlDuration and C_PvP.GetArenaCrowdControlDuration(unitID)

    if not self.Trinket or not spellId then
      return false
    end

    self.Trinket:ResetFakeCooldown()
    self.Trinket:DisplayTrinket(spellId, (isMopClassic or IsBurningCrusade) and itemID or nil)

    if durationObj then

      if BattleGroundEnemies.states.real.isInArena then
        self.Trinket:SetAlpha(1)
      else
        self.Trinket:SetAlphaFromBoolean(durationObj:IsZero(), 0, 1)
      end

      if self.Trinket.Cooldown.SetCooldownFromDurationObject then

        self.Trinket.Cooldown:SetCooldownFromDurationObject(durationObj)
      end
      return true
    end
    return false
  end

  function playerButton:UpdateAllyCrowdControlCooldown(unitID)
    if not self.Trinket or not C_PvP.GetArenaCrowdControlDuration then
      return
    end
    local durationObj = C_PvP.GetArenaCrowdControlDuration(unitID)
    if durationObj then
      self.Trinket:ResetFakeCooldown()

      self.Trinket:DisplayTrinket(nil)
      if self.Trinket.Cooldown.SetCooldownFromDurationObject then

        self.Trinket.Cooldown:SetCooldownFromDurationObject(durationObj)
      end
    end
  end

  function playerButton:ApplyFakeTrinketCooldown()
    if not FAKE_TRINKET or not self.Trinket then
      return
    end
    local duration = FAKE_TRINKET_DURATION
    local specData = self:GetSpecData()
    if specData and specData.roleID == "HEALER" then
      duration = FAKE_TRINKET_HEALER_DURATION
    end
    self.Trinket:DisplayTrinket(FAKE_TRINKET_SPELL)
    self.Trinket:StartFakeCooldown(duration)
  end

  function playerButton:UpdateUnitID(unitID, targetUnitID, skipSnapshot, residualElection)

    if self.PlayerIsEnemy and not UnitExists(unitID) then
      return
    end

    local previousUnitID = self.unitID
    self.unitID = unitID
    self.TargetUnitID = targetUnitID
    if self.SpecClassPriority then

      local isCompoundEnemyToken = self.SpecClassPriority:IsCompoundLiveCCUnit(unitID)
      if not isCompoundEnemyToken and (not skipSnapshot or previousUnitID ~= unitID) then

        self.SpecClassPriority:SyncLiveCCUnit(unitID, true)
      elseif isCompoundEnemyToken and (previousUnitID ~= unitID or residualElection) then
        self.SpecClassPriority:SetLiveCCUnit(nil)
      end
    end
    self:UpdateRaidTargetIcon()

    if UnitExists(unitID) then
      self:UpdateAll(unitID, skipSnapshot)
    end

    self:DispatchEvent("UnitIdUpdate", unitID)
  end

  function playerButton:SetModuleConfig(moduleName)
    local moduleFrameOnButton = self[moduleName]
    local moduleConfigOnButton = {}

    if not self.playerCountConfig then
      return
    end

    local playerSizeModuleConfig = self.playerCountConfig.ButtonModules[moduleName]

    local globalModuleConfig = BattleGroundEnemies.db.profile.ButtonModules[moduleName] or {}

    Mixin(moduleConfigOnButton, globalModuleConfig, playerSizeModuleConfig)

    if
      moduleConfigOnButton.Enabled and BattleGroundEnemies:IsModuleEnabledOnThisExpansion(moduleName, self.PlayerType)
    then
      moduleFrameOnButton.Enabled = true
    else
      moduleFrameOnButton.Enabled = false
    end
    moduleFrameOnButton.config = moduleConfigOnButton
  end

  function playerButton:SetAllModuleConfigs()
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      self:SetModuleConfig(moduleName)
    end
  end

  function playerButton:CallExistingFuncOnAllButtonModuleFrames(funcName, ...)
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]
      if moduleFrameOnButton then
        if moduleFrameOnButton and type(moduleFrameOnButton[funcName]) == "function" then
          moduleFrameOnButton[funcName](moduleFrameOnButton, ...)
        end
      end
    end
  end

  function playerButton:CallExistingFuncOnAllEnabledButtonModuleFrames(funcName, ...)
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]
      if moduleFrameOnButton then
        if moduleFrameOnButton.Enabled then
          if type(moduleFrameOnButton[funcName]) == "function" then
            moduleFrameOnButton[funcName](moduleFrameOnButton, ...)
          end
        end
      end
    end
  end

  function playerButton:CallFuncOnAllButtonModuleFrames(func)
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]
      if moduleFrameOnButton then
        func(self, moduleFrameOnButton)
      end
    end
  end

  function playerButton:CallFuncOnAllEnabledButtonModuleFrames(func)
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]
      if moduleFrameOnButton then
        if moduleFrameOnButton.Enabled then
          func(self, moduleFrameOnButton)
        end
      end
    end
  end

  function playerButton:DeleteActiveUnitID()
    if not self.PlayerIsEnemy then
      return
    end
    self.unitID = nil
    if self.SpecClassPriority then
      self.SpecClassPriority:SetLiveCCUnit(nil)
    end

    self.TargetUnitID = nil
    self:UpdateRange(false)

    if self.Target then
      self:IsNoLongerTarging(self.Target)
    end

    self.UnitIDs.HasAllyUnitID = false

    self:DispatchEvent("UnitIdUpdate")
  end

  function playerButton:UpdateEnemyUnitID(key, value, residualReassign)
    if not self.PlayerIsEnemy then
      return
    end
    if self.PlayerDetails.isFakePlayer then
      return
    end
    local unitIDs = self.UnitIDs
    if key then
      unitIDs[key] = value
    end

    if key == "Arena" and self.PlayerDetails then
      self.PlayerDetails.PlayerArenaUnitID = value or nil
      if self.SetBindings then
        self:SetBindings()
      end
    end

    local unitID
    for i = 1, #UNITID_PRIORITY_KEYS do
      local candidate = unitIDs[UNITID_PRIORITY_KEYS[i]]
      if candidate and UnitExists(candidate) then
        unitID = candidate
        break
      end
    end
    if unitID then
      unitIDs.HasAllyUnitID = false

      local skipSnapshot = value ~= unitID or residualReassign == true
      local residualElection = residualReassign == true and value == unitID
      self:UpdateUnitID(unitID, unitID .. "target", skipSnapshot, residualElection)
    elseif unitIDs.Ally then
      unitIDs.HasAllyUnitID = true

      local allyButton = BattleGroundEnemies.Allies:GetAllyButtonByUnitID(unitIDs.Ally)
      if allyButton and allyButton == self then
        self:UpdateUnitID(unitIDs.Ally, unitIDs.Ally .. "target")
        unitIDs.HasAllyUnitID = true
      end
    else
      self:DeleteActiveUnitID()
    end
  end

  function playerButton:UpdateHealthBarLayout()
    if not self:GetRect() then
      return
    end

    local showPower = self.Power.Enabled and self.Power:IsShown()
    local powerHeight = showPower and self.Power:GetHeight() or 0
    self.healthBar:ClearAllPoints()
    self.healthBar:SetPoint("TOPLEFT", self, "TOPLEFT")
    self.healthBar:SetPoint("TOPRIGHT", self, "TOPRIGHT")
    self.healthBar:SetHeight(math.max(0.01, self:GetHeight() - powerHeight))

    self.healthBar.cachedBarWidth = nil

    local bottomAnchor = showPower and self.Power or self.healthBar
    self.MyTarget:SetParent(self)
    self.MyTarget:ClearAllPoints()
    self.MyTarget:SetPoint("TOPLEFT", self.healthBar, "TOPLEFT")
    self.MyTarget:SetPoint("BOTTOMRIGHT", bottomAnchor, "BOTTOMRIGHT")
    self.MyTarget:SetFrameLevel(self.Power:GetFrameLevel() + 5)
    self.MyFocus:SetParent(self)
    self.MyFocus:ClearAllPoints()
    self.MyFocus:SetPoint("TOPLEFT", self.healthBar, "TOPLEFT")
    self.MyFocus:SetPoint("BOTTOMRIGHT", bottomAnchor, "BOTTOMRIGHT")
    self.MyFocus:SetFrameLevel(self.Power:GetFrameLevel() + 5)
  end

  function playerButton:SetModulePositions()
    if not self:GetRect() then
      return
    end

    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]
      local config = moduleFrameOnButton.config
      if not config then
        return
      end
      if config.Points then
        moduleFrameOnButton:ClearAllPoints()
      end
    end

    local i = 1
    repeat
      local allModulesSet = true
      for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
        local moduleFrameOnButton = self[moduleName]

        local config = moduleFrameOnButton.config
        if not config then
          return
        end

        if config.Points then
          for j = 1, config.ActivePoints do
            local pointConfig = config.Points[j]
            if pointConfig then
              if pointConfig.RelativeFrame then
                local relativeFrame = self:GetAnchor(pointConfig.RelativeFrame)

                if relativeFrame then
                  local scale = (moduleFrameOnButton.config.Scale or 1)
                  moduleFrameOnButton:SetScale(scale)
                  if relativeFrame:GetNumPoints() > 0 then
                    local effectiveScale = moduleFrameOnButton:GetEffectiveScale()

                    local offsetY = pointConfig.OffsetY or 0
                    if moduleName == "Name" and BattleGroundEnemies.GetNameSpecNameYAdjust then
                      local nameOffset = BattleGroundEnemies:GetNameSpecNameYAdjust(self.playerCountConfig, self)
                      moduleFrameOnButton:SetCenteredNameOffset(-nameOffset / effectiveScale)
                      offsetY = offsetY + nameOffset
                    end
                    moduleFrameOnButton:SetPoint(
                      pointConfig.Point,
                      relativeFrame,
                      pointConfig.RelativePoint,
                      (pointConfig.OffsetX or 0) / effectiveScale,
                      offsetY / effectiveScale
                    )
                  else

                    allModulesSet = false
                  end

                else

                end

              else

              end
            end
          end
        end
        if config.Parent then
          moduleFrameOnButton:SetParent(self:GetAnchor(config.Parent))
        end

        if not moduleFrameOnButton.Enabled and moduleFrame.flags.SetZeroWidthWhenDisabled then
          moduleFrameOnButton:SetWidth(0.01)
        else
          if config.UseButtonHeightAsWidth then
            moduleFrameOnButton:SetWidth(self:GetHeight())
          elseif config.UseButtonWidthAsWidth then
            moduleFrameOnButton:SetWidth(self:GetWidth())
          else
            if config.Width and BattleGroundEnemies:ModuleFrameNeedsWidth(moduleFrame, config) then
              moduleFrameOnButton:SetWidth(config.Width)
            end
          end
        end

        if not moduleFrameOnButton.Enabled and moduleFrame.flags.SetZeroHeightWhenDisabled then
          moduleFrameOnButton:SetHeight(0.001)
        else
          if config.UseButtonHeightAsHeight then
            moduleFrameOnButton:SetHeight(self:GetHeight())
          else
            if config.Height and BattleGroundEnemies:ModuleFrameNeedsHeight(moduleFrame, config) then
              moduleFrameOnButton:SetHeight(config.Height)
            end
          end
        end
      end
      i = i + 1
    until allModulesSet or i > 10

    self:UpdateHealthBarLayout()
  end

  function playerButton:ApplyModuleSettings()
    wipe(self.ButtonEvents)
    for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
      local moduleFrameOnButton = self[moduleName]

      if moduleFrameOnButton.Enabled then
        if moduleFrame.events then
          for i = 1, #moduleFrame.events do
            local event = moduleFrame.events[i]
            self.ButtonEvents[event] = self.ButtonEvents[event] or {}

            table_insert(self.ButtonEvents[event], moduleFrameOnButton)
          end
        end
        moduleFrameOnButton.Enabled = true
        moduleFrameOnButton:Show()
        if moduleFrameOnButton.Enable then
          moduleFrameOnButton:Enable()
        end
        if moduleFrameOnButton.ApplyAllSettings then
          moduleFrameOnButton:ApplyAllSettings()
        end
      else
        moduleFrameOnButton.Enabled = false
        moduleFrameOnButton:Hide()
        if moduleFrameOnButton.Disable then
          moduleFrameOnButton:Disable()
        end
        if moduleFrameOnButton.Reset then
          moduleFrameOnButton:Reset()
        end
      end
    end
  end

  function playerButton:SetConfigShortCuts()
    self.config = BattleGroundEnemies.db.profile[self.PlayerType]
    self.playerCountConfig = BattleGroundEnemies[self.PlayerType].playerCountConfig
    if self.playerCountConfig then
      self.basePath = {
        "BattleGroundEnemiesFixed",
        self.PlayerIsEnemy and "EnemySettings" or "AllySettings",
        BattleGroundEnemies:GetPlayerCountConfigName(self.playerCountConfig),
      }
    else
      self.basePath = {}
    end
    self:SetAllModuleConfigs()
  end

  function playerButton:GetOptionsPath()
    local t = CopyTable(self.basePath)
    table.insert(t, "ButtonSettings")
    return t
  end

  function playerButton:ApplyButtonSettings()
    self:SetConfigShortCuts()
    local conf = self.playerCountConfig
    if not conf then
      return
    end

    self:SetWidth(conf.BarWidth)

    local specNameExtra = BattleGroundEnemies.GetSpecNameReservedHeight
        and BattleGroundEnemies:GetSpecNameReservedHeight(conf, self.PlayerType)
      or 0
    self:SetHeight(conf.BarHeight + specNameExtra)

    self:ApplyRangeIndicatorSettings()

    applyPlayerHighlightSettings(
      self.MyTarget, BattleGroundEnemies.db.profile.MyTarget_BorderSize, BattleGroundEnemies.db.profile.MyTarget_Color
    )

    applyPlayerHighlightSettings(
      self.MyFocus, BattleGroundEnemies.db.profile.MyFocus_BorderSize, BattleGroundEnemies.db.profile.MyFocus_Color
    )

    self:SetModulePositions()
    self:ApplyModuleSettings()
    self:SetBindings()
  end

  do
    local mouseButtons = {
      [1] = "LeftButton",
      [2] = "RightButton",
      [3] = "MiddleButton",
    }

    function playerButton:SetBindings()
      if not self.config then
        return
      end
      local setupUsualAttributes = true

      local newAttributes = {
        unit = not self.PlayerIsEnemy and self.unit or false,
        type1 = false,
        type2 = false,
        type3 = false,
        macrotext1 = false,
        macrotext2 = false,
        macrotext3 = false,
      }

      if self.PlayerIsEnemy then
        newAttributes.useOnKeyDown = BattleGroundEnemies.db.profile[self.PlayerType].ActionButtonUseKeyDown and true
          or false
      end

      if ClickCastFrames[self] then
        ClickCastFrames[self] = nil
      end

      if self.PlayerIsEnemy then
        if BattleGroundEnemies.states.real.isInArena and self.PlayerDetails.PlayerArenaUnitID then

          newAttributes.unit = self.PlayerDetails.PlayerArenaUnitID
          newAttributes.type1 = "target"
          newAttributes.type2 = "focus"
          setupUsualAttributes = false
        end
      else
        if BattleGroundEnemies.db.profile[self.PlayerType].UseClique then
          ClickCastFrames[self] = true
          setupUsualAttributes = false
        end
      end

      if setupUsualAttributes then

        newAttributes.type1 = "macro" 
        newAttributes.type2 = "macro" 
        newAttributes.type3 = "macro" 

        for i = 1, 3 do
          local bindingType = self.config[mouseButtons[i] .. "Type"]

          local targetName = self.PlayerDetails.PlayerName
          if Ambiguate then
            local ok, ambig = pcall(Ambiguate, targetName, "none")
            if ok and type(ambig) == "string" then
              targetName = ambig
            end
          end
          if bindingType == "Target" then
            newAttributes["macrotext" .. i] = "/cleartarget\n" .. "/targetexact " .. targetName
          elseif bindingType == "Focus" then
            newAttributes["macrotext" .. i] = "/targetexact " .. targetName .. "\n" .. "/focus\n" .. "/targetlasttarget"
          else

            local template = BattleGroundEnemies.db.profile[self.PlayerType][mouseButtons[i] .. "Value"]
            if type(template) == "string" then
              newAttributes["macrotext" .. i] = template:gsub("%%n", targetName)
            end
          end
        end
      end

      local updateNeeded = false
      for attribute, value in pairs(newAttributes) do
        local currentValue = self:GetAttribute(attribute)
        if currentValue ~= value then
          updateNeeded = true
          break
        end
      end
      local newRegisterForClicksValue = BattleGroundEnemies.db.profile[self.PlayerType].ActionButtonUseKeyDown
          and "AnyDown"
        or "AnyUp"
      if self.registerForClicksValue == nil or self.registerForClicksValue ~= newRegisterForClicksValue then
        updateNeeded = true
      end
      if updateNeeded then
        if InCombatLockdown() then
          return BattleGroundEnemies:QueueForUpdateAfterCombat(self, "SetBindings")
        end
        self:RegisterForClicks(newRegisterForClicksValue)
        self.registerForClicksValue = newRegisterForClicksValue
        for attribute, value in pairs(newAttributes) do
          self:SetAttribute(attribute, value)
        end
      end
    end
  end

  function playerButton:PlayerIsDead()
    if not self.isDead then
      if self.PlayerDetails.isFakePlayer then
        if BattleGroundEnemies.Testmode.FakePlayerAuras[self] then
          wipe(BattleGroundEnemies.Testmode.FakePlayerAuras[self])
        end
        if BattleGroundEnemies.Testmode.FakePlayerDRs[self] then
          wipe(BattleGroundEnemies.Testmode.FakePlayerDRs[self])
        end
      end
      self:DispatchEvent("UnitDied")
      self.isDead = true
      if self.config and self.config.RangeIndicator_Enabled then
        self:UpdateRange(nil, true)
      end
    end
  end

  function playerButton:PlayerIsAlive()
    if self.isDead then
      self:DispatchEvent("UnitRevived")
      self.isDead = false
      if self.config and self.config.RangeIndicator_Enabled then
        self:UpdateRange(nil, true)
      else
        self:SetAlpha(1)
      end
    end
  end

  local maxHealths = {}

  function playerButton:FakeUnitHealth()

    if self.isDead then
      return 0
    end
    local maxHealth = self:FakeUnitHealthMax()

    local roll = math_random(0, 100)
    if roll == 0 then

      self:PlayerIsDead()
      return 0
    else
      return math_floor((roll / 100) * maxHealth)
    end
  end

  function playerButton:FakeUnitHealthMax()
    if not maxHealths[self] then
      local myMaxHealth = UnitHealthMax("player")
      local playerMaxHealthDifference = math_random(-15, 15)
      local playerMaxHealth = math.ceil(myMaxHealth * (1 + (playerMaxHealthDifference / 100)))
      maxHealths[self] = playerMaxHealth
    end
    return maxHealths[self]
  end

  function playerButton:UpdateHealth(unitID, health, healthMissing, healthPercent, maxHealth)

    if unitID and not BattleGroundEnemies.betweenRounds then
      local isDeadOrGhost = UnitIsDeadOrGhost(unitID)
      if isDeadOrGhost then
        self:PlayerIsDead()
      elseif isDeadOrGhost == false then
        self:PlayerIsAlive()
      end
    end

    if
      unitID ~= nil
      and self.PlayerIsEnemy
      and not self.isDead
      and not (self.PlayerDetails and self.PlayerDetails.isFakePlayer)
      and unitID ~= self.unitID
    then
      return
    end

    self:DispatchEvent("UpdateHealth", unitID, health, healthMissing, healthPercent, maxHealth)
  end

  function playerButton:UNIT_HEALTH(unitID)

    if BattleGroundEnemies.betweenRounds then
      return
    end

    local isAlly = not self.PlayerIsEnemy
    if not isAlly and not self.isShown then
      return
    end

    local queryID = unitID
    if not queryID or not UnitExists(queryID) then
      queryID = self.unitID
    end

    if not self.PlayerDetails.isFakePlayer and (not queryID or not UnitExists(queryID)) then
      return
    end

    local health, healthMissing, healthPercent, maxHealth
    if self.PlayerDetails.isFakePlayer then
      maxHealth = self:FakeUnitHealthMax()
      health = self:FakeUnitHealth()
      healthMissing = maxHealth - health
      healthPercent = maxHealth > 0 and (health / maxHealth) * 100 or 0
    elseif isAlly then

      health = UnitHealth(queryID)
      healthMissing = UnitHealthMissing(queryID)
      maxHealth = UnitHealthMax(queryID)
      healthPercent = UnitHealthPercent(queryID, true, CurveConstants.ScaleTo100)
    else

      health = UnitHealth(queryID, true)
      healthMissing = UnitHealthMissing(queryID, true)
      maxHealth = UnitHealthMax(queryID)
      healthPercent = UnitHealthPercent(queryID, true, CurveConstants.ScaleTo100)
    end

    self:UpdateHealth(queryID, health, healthMissing, healthPercent, maxHealth)
  end

  function playerButton:ApplyRangeIndicatorSettings()

    for frameName, enableRange in pairs(self.config.RangeIndicator_Frames) do
      if self[frameName] then
        self[frameName]:SetAlpha(1)
      else

        self.config.RangeIndicator_Frames[frameName] = nil
      end
    end
    self:SetAlpha(1)
    self:UpdateRange(self.wasInRange, true)
  end

  function playerButton:ArenaOpponentShown(unitID)
    if unitID then
      BattleGroundEnemies.ArenaIDToPlayerButton[unitID] = self

      self:UpdateEnemyUnitID("Arena", unitID)

      RequestCrowdControlSpell(unitID)
    end

    self:DispatchEvent("ArenaOpponentShown", unitID)
  end

  function playerButton:UpdateTargetIndicators()
    self:DispatchEvent("UpdateTargetIndicators")

    if not BattleGroundEnemies.db.profile.RBG then
      return
    end

  end

  function playerButton:UpdateRange(inRange, forceUpdate)
    if not self.config then
      return
    end

    if not self.config.RangeIndicator_Enabled then
      return
    end

    if self.isDead then
      self:SetAlpha(self.config.RangeIndicator_Alpha)
      return
    end

    if not BattleGroundEnemies.states.userIsAlive then
      inRange = false
      forceUpdate = true
    end

    if inRange == nil then
      inRange = false
    end

    local alphaMax = 1
    local alphaMin = self.config.RangeIndicator_Alpha

    local isSecret = issecretvalue and issecretvalue(inRange)

    if isSecret and self.SetAlphaFromBoolean then
      if self.config.RangeIndicator_Everything then
        self:SetAlphaFromBoolean(inRange, alphaMax, alphaMin)
      else
        for frameName, enableRange in pairs(self.config.RangeIndicator_Frames) do
          if enableRange and self[frameName] then
            if self[frameName].SetAlphaFromBoolean then
              self[frameName]:SetAlphaFromBoolean(inRange, alphaMax, alphaMin)
            end
          end
        end
      end

      self.wasInRange = nil
      return
    end

    if forceUpdate or inRange ~= self.wasInRange then
      local alpha = inRange and alphaMax or alphaMin
      if self.config.RangeIndicator_Everything then
        self:SetAlpha(alpha)
      else
        for frameName, enableRange in pairs(self.config.RangeIndicator_Frames) do
          if enableRange then
            self[frameName]:SetAlpha(alpha)
          end
        end
      end
      self.wasInRange = inRange
    end
  end

  function playerButton:UpdateRangeViaLibRangeCheck(unitID)
    if not unitID then
      return
    end
    if not self.config then
      return
    end
    if not self.config.RangeIndicator_Enabled then
      return
    end

    if not BattleGroundEnemies.states.userIsAlive then
      self:UpdateRange(false, true)
      return
    end

    local myInRange = false

    if UnitExists(unitID) then

      if not UnitIsVisible(unitID) then
        myInRange = false
        self:UpdateRange(myInRange)
        return
      end

      local inCombatLockdown = InCombatLockdown()
      local range = inCombatLockdown and self.config.RangeIndicator_Range_InCombat
        or self.config.RangeIndicator_Range_OutOfCombat
      if self.PlayerIsEnemy then
        self:UpdateRange(isEnemyWithinRange(unitID, range))
        return
      end

      local checker = LRC:GetFriendMaxChecker(range, inCombatLockdown)
      if checker then
        myInRange = checker(unitID)
        self:UpdateRange(myInRange)
        return
      end

      local myClass = (
        BattleGroundEnemies.UserButton
        and BattleGroundEnemies.UserButton.PlayerDetails
        and BattleGroundEnemies.UserButton.PlayerDetails.PlayerClass
      ) or select(2, UnitClass("player"))
      local interactResult = checkInteractDist(unitID)
      local itemResult = isItemInRange(unitID)
      local spellResult = isSpellInRange(unitID, myClass)

      myInRange = interactResult or itemResult or spellResult or false

      if not self.PlayerIsEnemy and myInRange == false then
        local inRange = UnitInRange(unitID)
        if type(inRange) ~= "nil" then
          myInRange = inRange
        end
      end

      self:UpdateRange(myInRange)
      return
    end

    self:UpdateRange(myInRange)
  end

  function playerButton:GetUnitID()
    return self.unitID
  end

  playerButton.UNIT_HEALTH_FREQUENT = playerButton.UNIT_HEALTH

  function playerButton:UNIT_MAXHEALTH(unitID)
    if self.healthBar then
      self.healthBar._rangeDirty = true
    end
    self:UNIT_HEALTH(unitID)
  end

  playerButton.UNIT_HEAL_PREDICTION = playerButton.UNIT_HEALTH
  playerButton.UNIT_ABSORB_AMOUNT_CHANGED = playerButton.UNIT_HEALTH
  playerButton.UNIT_HEAL_ABSORB_AMOUNT_CHANGED = playerButton.UNIT_HEALTH

  function playerButton:UNIT_POWER_FREQUENT(unitID, fillOnly)
    if not self.isShown then
      return
    end

    local queryID = unitID
    if not queryID or not UnitExists(queryID) then
      queryID = self.unitID
    end

    if
      self.PlayerIsEnemy
      and not (self.PlayerDetails and self.PlayerDetails.isFakePlayer)
      and queryID ~= self.unitID
    then
      return
    end

    self:DispatchEvent("UpdatePower", queryID, fillOnly)
  end

  function playerButton:UpdateTargetedByEnemy(otherButton, targeted)
    local unitIDs = self.UnitIDs
    unitIDs.TargetedByEnemy[otherButton] = targeted
    self:DispatchEvent("UpdateTargetIndicators")

    if otherButton == BattleGroundEnemies.UserButton then
      self:UpdateEnemyUnitID("Target", targeted and "target" or nil)
    end

  end

  function playerButton:IsEnemyToMe(otherButton)
    return self.PlayerIsEnemy ~= otherButton.PlayerIsEnemy
  end

  function playerButton:IsNowTargeting(otherButton)
    self.Target = otherButton

    if not self:IsEnemyToMe(otherButton) then
      return
    end

    otherButton:UpdateTargetedByEnemy(self, true)
  end

  function playerButton:IsNoLongerTarging(otherButton)
    self.Target = nil

    if not self:IsEnemyToMe(otherButton) then
      return
    end

    otherButton:UpdateTargetedByEnemy(self, nil)
  end

  function playerButton:UpdateTarget()
    local oldTargetPlayerButton = self.Target
    local newTargetPlayerButton

    if self.TargetUnitID and UnitExists(self.TargetUnitID) then

      newTargetPlayerButton = BattleGroundEnemies:GetPlayerbuttonByUnitID(self.TargetUnitID, "Enemies")
      if not newTargetPlayerButton then
        newTargetPlayerButton = BattleGroundEnemies.Allies:GetAllyButtonByUnitID(self.TargetUnitID)
      end
    end

    if oldTargetPlayerButton then
      if newTargetPlayerButton and oldTargetPlayerButton == newTargetPlayerButton then
        return
      end
      self:IsNoLongerTarging(oldTargetPlayerButton)
    end

    if newTargetPlayerButton then
      self:IsNowTargeting(newTargetPlayerButton)
    end
  end

  playerButton.UNIT_TARGET = playerButton.UpdateTarget

  function playerButton:DispatchEvent(event, ...)
    if BattleGroundEnemies.betweenRounds then
      return
    end
    if not self.ButtonEvents then
      return
    end

    local moduleFrames = self.ButtonEvents[event]

    if not moduleFrames then
      return
    end
    for i = 1, #moduleFrames do
      local moduleFrameOnButton = moduleFrames[i]
      if moduleFrameOnButton[event] then
        moduleFrameOnButton[event](moduleFrameOnButton, ...)
      else
        BattleGroundEnemies:OnetimeInformation(
          "Event:",
          event,
          "There is no key with the event name for this module",
          moduleFrameOnButton.moduleName
        )
      end
    end
  end

  function playerButton:GetAnchor(relativeFrame)
    return relativeFrame == "Button" and self or self[relativeFrame]
  end

  playerButton.Counter = {}
  playerButton:SetScript("OnEvent", function(self, event, ...)

    if not BattleGroundEnemies:IsInPvPInstance() then
      return
    end
    self[event](self, ...)
  end)
  playerButton:SetScript("OnShow", function()
    playerButton.isShown = true
  end)
  playerButton:SetScript("OnHide", function()
    playerButton.isShown = false
  end)

  playerButton:RegisterForDrag("LeftButton")
  playerButton:SetClampedToScreen(true)

  function playerButton:GetScaledSelectionSides()
    local left, bottom, width, height = self:GetRect()
    left = left or 0
    bottom = bottom or 0
    width = width or 0
    height = height or 0
    local scale = self:GetScale() or 1
    return left * scale, (left + width) * scale, bottom * scale, (bottom + height) * scale
  end

  function playerButton:GetScaledSelectionCenter()
    local cX, cY = self:GetCenter()
    cX = cX or 0
    cY = cY or 0
    local scale = self:GetScale() or 1
    return cX * scale, cY * scale
  end

  function playerButton:IsToTheLeftOfFrame(systemFrame)
    local _, myRight, _, _ = self:GetScaledSelectionSides()
    local systemFrameLeft, _, _, _ = systemFrame:GetScaledSelectionSides()
    return myRight < systemFrameLeft
  end

  function playerButton:IsToTheRightOfFrame(systemFrame)
    local myLeft, _, _, _ = self:GetScaledSelectionSides()
    local _, systemFrameRight, _, _ = systemFrame:GetScaledSelectionSides()
    return myLeft > systemFrameRight
  end

  function playerButton:IsAboveFrame(systemFrame)
    local _, _, myBottom, _ = self:GetScaledSelectionSides()
    local _, _, _, systemFrameTop = systemFrame:GetScaledSelectionSides()
    return myBottom > systemFrameTop
  end

  function playerButton:IsBelowFrame(systemFrame)
    local _, _, _, myTop = self:GetScaledSelectionSides()
    local _, _, systemFrameBottom, _ = systemFrame:GetScaledSelectionSides()
    return myTop < systemFrameBottom
  end

  function playerButton:IsVerticallyAlignedWithFrame(systemFrame)
    local _, _, myBottom, myTop = self:GetScaledSelectionSides()
    local _, _, systemFrameBottom, systemFrameTop = systemFrame:GetScaledSelectionSides()
    return (myTop >= systemFrameBottom) and (myBottom <= systemFrameTop)
  end

  function playerButton:IsHorizontallyAlignedWithFrame(systemFrame)
    local myLeft, myRight, _, _ = self:GetScaledSelectionSides()
    local systemFrameLeft, systemFrameRight, _, _ = systemFrame:GetScaledSelectionSides()
    return (myRight >= systemFrameLeft) and (myLeft <= systemFrameRight)
  end

  playerButton:SetScript("OnDragStart", playerButton.OnDragStart)
  playerButton:SetScript("OnDragStop", playerButton.OnDragStop)

  playerButton.MyTarget = createPlayerHighlight(playerButton, "MyTarget")

  playerButton.MyFocus = createPlayerHighlight(playerButton, "MyFocus")

  playerButton.ButtonModules = {}
  for moduleName, moduleFrame in pairs(BattleGroundEnemies.ButtonModules) do
    if moduleFrame.AttachToPlayerButton then
      moduleFrame:AttachToPlayerButton(playerButton)

      playerButton[moduleName].GetConfig = function(self)
        self.config = playerButton.playerCountConfig.ButtonModules[moduleName]
        return self.config
      end

      playerButton[moduleName].GetOptionsPath = function(self)
        local optionsPath = CopyTable(playerButton.basePath)
        table.insert(optionsPath, "ModuleSettings")
        table.insert(optionsPath, moduleName)
        return optionsPath
      end
      playerButton[moduleName].moduleName = moduleName
    end
  end

  playerButton:SetScript("OnAttributeChanged", function(self, name, value)
    if name == "unit" then
      if value then
        self.TargetUnitID = value .. "target"
        self:RegisterUnitEvent("UNIT_TARGET", value)
        if self.UpdateTarget then
          self:UpdateTarget()
        end
      else
        self.TargetUnitID = nil
        self:UnregisterEvent("UNIT_TARGET")
      end
    end
  end)

  return playerButton
end
