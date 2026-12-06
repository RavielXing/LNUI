






local Data = select(2, ...)

local BattleGroundEnemies = BattleGroundEnemies
local L = Data.L
local HasBattlegroundDR = Data.IsClassicEra or Data.IsBurningCrusade
local UsesCombatLogDR = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC or Data.IsClassicEra or Data.IsBurningCrusade
local DRList = UsesCombatLogDR and LibStub("DRList-1.0")
local GetSpellTexture = UsesCombatLogDR and C_Spell.GetSpellTexture
local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
local GetArenaOpponentIndex = BattleGroundEnemies.GetArenaOpponentIndex
local MyCreateFontString = BattleGroundEnemies.MyCreateFontString
local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE

local CreateColor = CreateColor
local CreateFrame = CreateFrame
local BackdropTemplateMixin = BackdropTemplateMixin
local GetTime = GetTime







local hasSpellDiminishAPI = not UsesCombatLogDR and C_SpellDiminish and C_SpellDiminish.GetSpellDiminishCategoryInfo
local hasSpellDiminishEnums = not UsesCombatLogDR and Enum and Enum.SpellDiminishCategory


local categoryEnumToKey = {}

local categoryKeyToInfo = {} 


local fallbackCategoryData = {
  { key = "root", name = "Root", enum = 0 },
  { key = "taunt", name = "Taunt", enum = 1 },
  { key = "stun", name = "Stun", enum = 2 },
  { key = "knockback", name = "AoE Knockback", enum = 3 },
  { key = "incap", name = "Incapacitate", enum = 4 },
  { key = "disorient", name = "Disorient", enum = 5 },
  { key = "silence", name = "Silence", enum = 6 },
  { key = "disarm", name = "Disarm", enum = 7 },
}

if hasSpellDiminishEnums then
  local enumTable = {
    { enum = Enum.SpellDiminishCategory.Root, key = "root" },
    { enum = Enum.SpellDiminishCategory.Taunt, key = "taunt" },
    { enum = Enum.SpellDiminishCategory.Stun, key = "stun" },
    { enum = Enum.SpellDiminishCategory.AoEKnockback, key = "knockback" },
    { enum = Enum.SpellDiminishCategory.Incapacitate, key = "incap" },
    { enum = Enum.SpellDiminishCategory.Disorient, key = "disorient" },
    { enum = Enum.SpellDiminishCategory.Silence, key = "silence" },
    { enum = Enum.SpellDiminishCategory.Disarm, key = "disarm" },
  }
  for _, entry in ipairs(enumTable) do
    categoryEnumToKey[entry.enum] = entry.key
    
    
    local info = hasSpellDiminishAPI and C_SpellDiminish.GetSpellDiminishCategoryInfo(entry.enum)
    if info then
      categoryKeyToInfo[entry.key] = {
        name = info.name or entry.key,
        icon = info.icon,
        category = entry.enum,
      }
    end
  end
end


for _, fb in ipairs(fallbackCategoryData) do
  if not categoryKeyToInfo[fb.key] then
    categoryEnumToKey[fb.enum] = fb.key
    
    categoryKeyToInfo[fb.key] = {
      name = fb.name,
      icon = nil, 
      category = fb.enum,
    }
  end
end









local locTypeToDRCategory = {
  STUN = "incap", 
  STUN_MECHANIC = "stun", 
  FEAR = "incap", 
  FEAR_MECHANIC = "disorient", 
  CHARM = "disorient",
  PACIFYSILENCE = "disorient", 
  CONFUSE = "incap", 
  ROOT = "root",
  SILENCE = "silence",
  DISARM = "disarm",
}

local classicDRCategories, classicDRPreview
local function getCategoryKey(category)
  return category == "incapacitate" and "incap" or category
end

if UsesCombatLogDR then
  classicDRCategories, classicDRPreview = {}, {}
  for category, name in pairs(DRList:GetCategories()) do
    if category ~= "taunt" and category ~= "knockback" then
      classicDRCategories[getCategoryKey(category)] = name
    end
  end

  for _, spellID in ipairs({ 118, 408, 5782, 339 }) do
    local category = DRList:GetCategoryBySpellID(spellID)
    classicDRPreview[getCategoryKey(category)] = GetSpellTexture(spellID)
  end
end


local filterListValues = UsesCombatLogDR and classicDRCategories or {}
if not UsesCombatLogDR then
  for key, info in pairs(categoryKeyToInfo) do
    filterListValues[key] = info.name
  end
end





local generalDefaults = {
  Filtering_Enabled = false,
  Filtering_Filterlist = {},
  DisplayType = "Frame",
}

local defaultSettings = {
  Enabled = true,
  Parent = "Button",
  ActivePoints = 1,
  Points = {
    {
      Point = "RIGHT",
      RelativeFrame = "SpecClassPriority",
      RelativePoint = "LEFT",
      OffsetX = 0,
    },
  },
  IconSize = 20,
  Cooldown = {
    FontSize = 13,
    FontOutline = "OUTLINE",
    ShowDRCount = true,
  },
  Container = {
    UseButtonHeightAsSize = true,
    IconSize = 15,
    IconsPerRow = 10,
    HorizontalGrowDirection = "leftwards",
    HorizontalSpacing = 2,
    VerticalGrowdirection = "downwards",
    VerticalSpacing = 1,
  },
}

local generalOptions = function(location)
  return {
    DisplayType = {
      type = "select",
      name = L.DisplayType,
      desc = L.DrTracking_DisplayType_Desc,
      values = Data.DisplayType,
      order = 1,
    },
    FilteringSettings = {
      type = "group",
      name = FILTER,
      order = 7,
      args = {
        Filtering_Enabled = {
          type = "toggle",
          name = L.Filtering_Enabled,
          desc = L.DrTrackingFiltering_Enabled_Desc,
          width = "normal",
          order = 1,
        },
        Filtering_Filterlist = {
          type = "multiselect",
          name = "",
          desc = L.DrTrackingFiltering_Filterlist_Desc,
          disabled = function()
            return not location.Filtering_Enabled
          end,
          get = function(option, key)
            return location.Filtering_Filterlist[key]
          end,
          set = function(option, key, state)
            location.Filtering_Filterlist[key] = state or nil
          end,
          values = filterListValues,
          order = 2,
        },
      },
    },
  }
end

local options = function(location)
  return {
    ContainerSettings = {
      type = "group",
      name = L.ContainerSettings,
      order = 4,
      get = function(option)
        return Data.GetOption(location.Container, option)
      end,
      set = function(option, ...)
        return Data.SetOption(location.Container, option, ...)
      end,
      args = Data.AddContainerSettings(location.Container),
    },
    CooldownTextSettings = {
      type = "group",
      name = L.Countdowntext,
      get = function(option)
        return Data.GetOption(location.Cooldown, option)
      end,
      set = function(option, ...)
        return Data.SetOption(location.Cooldown, option, ...)
      end,
      order = 5,
      args = (function()
        local args = Data.AddCooldownSettings(location.Cooldown)
        
        args.ShowDRCountSpacer = {
          type = "description",
          name = " ",
          order = 4,
          width = "full",
        }
        args.ShowDRCount = {
          type = "toggle",
          name = L.DrTracking_ShowDRCount,
          desc = not UsesCombatLogDR and L.DrTracking_ShowDRCount_Desc or nil,
          width = "full",
          order = 5,
        }
        return args
      end)(),
    },
  }
end





local maxApplications = UsesCombatLogDR and 3 or 2
local dRstates = {
  [1] = { 0, 1, 0, 1 }, 
  [2] = { 1, 0, 0, 1 }, 
}

if UsesCombatLogDR then
  dRstates[3] = dRstates[2]
  dRstates[2] = { 1, 0.75, 0, 1 }
end

local function updateStatusCounter(drFrame, status)
  if drFrame.StatusText and drFrame.StatusBG then
    local showCount = drFrame.Container.config.Cooldown.ShowDRCount
    if showCount then
      drFrame.StatusText:SetText(status .. "/" .. maxApplications)
      local w = drFrame.StatusText:GetStringWidth() + 2
      local h = drFrame.StatusText:GetStringHeight() + 1
      drFrame.StatusBG:SetSize(w, h)
      drFrame.StatusBG:Show()
      drFrame.StatusText:Show()
    else
      drFrame.StatusBG:Hide()
      drFrame.StatusText:Hide()
    end
  end
end

local function drFrameUpdateStatusBorder(drFrame)
  local status = drFrame.input and drFrame.input.status or 1
  status = math.min(status, maxApplications)
  local color = dRstates[status]
  if color then
    drFrame:SetBackdropBorderColor(unpack(color))
  end
  updateStatusCounter(drFrame, status)
end

local function drFrameUpdateStatusText(drFrame)
  local status = drFrame.input and drFrame.input.status or 1
  status = math.min(status, maxApplications)
  local color = dRstates[status]
  if color then
    drFrame.Cooldown.Text:SetTextColor(unpack(color))
  end
  updateStatusCounter(drFrame, status)
end





local flags = {
  HasDynamicSize = true,
}

local dRTracking = BattleGroundEnemies:NewButtonModule({
  moduleName = "DRTracking",
  localizedModuleName = L.DRTracking,
  flags = flags,
  defaultSettings = defaultSettings,
  generalDefaults = generalDefaults,
  options = options,
  generalOptions = generalOptions,
  events = {
    UsesCombatLogDR and "ClassicDiminishingReturnsUpdated" or "DiminishStateUpdated",
    "UnitDied",
    "PeriodicUpdate",
    "OnTestmodeEnabled",
    "OnTestmodeDisabled",
    "OnTestmodeTick",
  },
  enabledInThisExpansion = true,
  attachSettingsToButton = false,
})





if UsesCombatLogDR then
  local function findPlayerButton(addon, guid, name)
    if not name or not guid or not guid:find("^Player%-") then
      return
    end
    local canonicalName = addon:CanonicalName(name)
    local button = addon.Enemies.Players[canonicalName] or addon.Allies.Players[canonicalName]
    local details = button and button.PlayerDetails
    if details and (not details.guid or details.guid == guid) then
      return button
    end
  end

  local function dispatchCategory(button, category, spellID, event)
    local key = getCategoryKey(category)
    if classicDRCategories[key] then
      button:DispatchEvent("ClassicDiminishingReturnsUpdated", key, DRList:GetResetTime(category), spellID, event)
    end
  end

  local function hasEnabledDR(mainframe)
    return mainframe:ShouldBeEnabled() and mainframe.playerCountConfig.ButtonModules.DRTracking.Enabled
  end

  local function shouldTrackCombatLog(addon)
    return addon.enabled
      and not addon:IsTestmodeActive()
      and (hasEnabledDR(addon.Enemies) or hasEnabledDR(addon.Allies))
  end

  local function dispatchCombatLog(addon)
    if not shouldTrackCombatLog(addon) then
      return
    end
    local _, event, _, _, _, sourceFlags, _, guid, name, _, _, spellID, _, _, auraType = CombatLogGetCurrentEventInfo()
    if auraType ~= "DEBUFF" then
      return
    end
    if event ~= "SPELL_AURA_APPLIED" and event ~= "SPELL_AURA_REFRESH" and event ~= "SPELL_AURA_REMOVED" then
      return
    end
    if bit.band(sourceFlags, COMBATLOG_OBJECT_CONTROL_PLAYER) == 0 then
      return
    end
    local category, categories = DRList:GetCategoryBySpellID(spellID)
    if not category then
      return
    end
    local button = findPlayerButton(addon, guid, name)
    if not button then
      return
    end

    if categories then
      for _, sharedCategory in ipairs(categories) do
        dispatchCategory(button, sharedCategory, spellID, event)
      end
    else
      dispatchCategory(button, category, spellID, event)
    end
  end

  local combatLogEvent = "COMBAT_LOG_EVENT_UNFILTERED"
  dRTracking:SetScript("OnEvent", function()
    dispatchCombatLog(BattleGroundEnemies)
  end)

  function Data.UpdateCombatLogDRRegistration()
    local shouldRegister = shouldTrackCombatLog(BattleGroundEnemies) and BattleGroundEnemies:IsInPvPInstance()
    local registered = dRTracking:IsEventRegistered(combatLogEvent)
    if shouldRegister and not registered then
      dRTracking:RegisterEvent(combatLogEvent)
    elseif registered and not shouldRegister then
      dRTracking:UnregisterEvent(combatLogEvent)
    end
  end
end

local arenaDrBorderPieces = {
  "TopLeftCorner",
  "TopRightCorner",
  "BottomLeftCorner",
  "BottomRightCorner",
  "TopEdge",
  "BottomEdge",
  "LeftEdge",
  "RightEdge",
}

local arenaHalfDrColor = IsRetail and CreateColor(unpack(dRstates[1]))
local arenaImmuneDrColor = IsRetail and CreateColor(unpack(dRstates[2]))

local function createArenaDrRegions(drFrame)
  drFrame.ArenaCountdown = MyCreateFontString(drFrame)
  drFrame.ArenaCountdown:SetPoint("CENTER")

  drFrame.ArenaImmuneText = drFrame.StatusBG:CreateFontString(nil, "OVERLAY")
  drFrame.ArenaImmuneText:SetFont(drFrame.StatusText:GetFont())
  drFrame.ArenaImmuneText:SetPoint("CENTER", drFrame.StatusText)
  drFrame.ArenaImmuneText:SetText("2/2")
end

local function applyArenaDrFrameSettings(drFrame)
  if not drFrame.ArenaCountdown then
    createArenaDrRegions(drFrame)
  end
  local config = drFrame.Container.config
  drFrame.ArenaCountdown:ApplyFontStringSettings(config.Cooldown, true)
  drFrame.ArenaCountdown:SetTextColor(1, 1, 1, 1)
  drFrame.Cooldown:Hide()
  drFrame:SetBackdropBorderColor(0, 0, 0, 0)

  updateStatusCounter(drFrame, 1)
  drFrame.ArenaImmuneText:SetShown(config.Cooldown.ShowDRCount == true)

  local showNumber = config.Cooldown.ShowNumber
  if showNumber == nil then
    showNumber = BattleGroundEnemies.db.profile.Cooldown.ShowNumber
  end
  drFrame.ArenaCountdown:SetShown(showNumber)
end

local function updateArenaDrStyle(drFrame, isImmune)
  drFrame.StatusText:SetAlphaFromBoolean(isImmune, 0, 1)
  drFrame.ArenaImmuneText:SetAlphaFromBoolean(isImmune, 1, 0)

  if drFrame.Container.config.DisplayType == "Frame" then
    for _, piece in ipairs(arenaDrBorderPieces) do
      drFrame[piece]:SetVertexColorFromBoolean(isImmune, arenaImmuneDrColor, arenaHalfDrColor)
    end
  else
    drFrame.ArenaCountdown:SetVertexColorFromBoolean(isImmune, arenaImmuneDrColor, arenaHalfDrColor)
  end
end

local function copyArenaDrDisplay(drFrame, source)
  drFrame.Icon:SetTexture(source.Icon:GetTexture())
  local countdown = source.Cooldown:GetCountdownFontString()
  drFrame.ArenaCountdown:SetText(countdown:GetText())
  drFrame.ArenaCountdown:SetAlphaFromBoolean(countdown:IsShown(), 1, 0)
  updateArenaDrStyle(drFrame, source.ImmunityIndicator:IsShown())
  drFrame:SetAlphaFromBoolean(source:IsShown(), 1, 0)
end

local function getArenaDrTray(playerButton)
  local arenaIndex = IsRetail and GetArenaOpponentIndex(playerButton)
  if not arenaIndex then
    return nil
  end
  for _, button in ipairs(playerButton.MainFrame.PlayerList) do
    if button == playerButton then
      local arenaFrame = CompactArenaFrame
      local member = arenaFrame and arenaFrame.memberUnitFrames[arenaIndex]
      return member and member.SpellDiminishStatusTray
    end
  end
end

local function reconcileArenaDrInputs(container, tray)
  local changed = false
  local count = 0
  if tray then
    for _, source in ipairs({ tray:GetChildren() }) do
      if source:IsShown() then
        count = count + 1
        local input = container.inputs[count]
        if not input then
          container:NewInput({ arenaSource = source })
          changed = true
        elseif input.arenaSource ~= source then
          input.arenaSource = source
          changed = true
        end
      end
    end
  end
  for i = #container.inputs, count + 1, -1 do
    container:RemoveFromInput(i)
    changed = true
  end
  return changed
end

local function createNewDrFrame(playerButton, container)
  local drFrame = CreateFrame("Frame", nil, container, BackdropTemplateMixin and "BackdropTemplate")
  drFrame.Cooldown = BattleGroundEnemies.MyCreateCooldown(drFrame)

  drFrame.Cooldown:SetScript("OnCooldownDone", function()
    local activeAuras = drFrame.input and drFrame.input.activeAuras
    if activeAuras and next(activeAuras) then
      return
    end
    drFrame:Remove()
  end)

  drFrame.Container = container

  drFrame.ApplyChildFrameSettings = function(self)
    self.Cooldown:ApplyCooldownSettings(container.config.Cooldown, true, { 0, 0, 0, 0.5 })
    self:SetDisplayType()
    
    if self.input and self.input.arenaSource then
      applyArenaDrFrameSettings(self)
      copyArenaDrDisplay(self, self.input.arenaSource)
    elseif self.input and self.input.status then
      updateStatusCounter(self, self.input.status)
    end
  end

  drFrame.SetDisplayType = function(self)
    if container.config.DisplayType == "Frame" then
      self.SetStatus = drFrameUpdateStatusBorder
    else
      self.SetStatus = drFrameUpdateStatusText
    end

    self.Cooldown.Text:SetTextColor(1, 1, 1, 1)
    self:SetBackdropBorderColor(0, 0, 0, 0)
    if self.input and self.input.status and self.input.status > 0 then
      self:SetStatus()
    end
  end

  drFrame:SetBackdrop({
    bgFile = "Interface/Buttons/WHITE8X8",
    edgeFile = "Interface/Buttons/WHITE8X8",
    edgeSize = 1,
  })

  drFrame:SetBackdropColor(0, 0, 0, 0)
  drFrame:SetBackdropBorderColor(0, 0, 0, 0)

  drFrame.Icon = drFrame:CreateTexture(nil, "BORDER", nil, -1)
  drFrame.Icon:SetAllPoints()

  
  drFrame.StatusBG = CreateFrame("Frame", nil, drFrame, BackdropTemplateMixin and "BackdropTemplate")
  drFrame.StatusBG:SetBackdrop({ bgFile = "Interface/Buttons/WHITE8X8" })
  drFrame.StatusBG:SetBackdropColor(0, 0, 0, 0.8)
  drFrame.StatusBG:SetFrameLevel(drFrame:GetFrameLevel() + 2)
  drFrame.StatusBG:SetPoint("TOP", drFrame, "TOP", 0, 6)

  drFrame.StatusText = drFrame.StatusBG:CreateFontString(nil, "OVERLAY")
  drFrame.StatusText:SetFont("Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
  drFrame.StatusText:SetPoint("CENTER", drFrame.StatusBG, "CENTER", 0, 0)

  drFrame:ApplyChildFrameSettings()
  drFrame:Hide()

  return drFrame
end

local function setupDrFrame(container, drFrame, drDetails)
  if drDetails.arenaSource then
    applyArenaDrFrameSettings(drFrame)
    copyArenaDrDisplay(drFrame, drDetails.arenaSource)
    return
  end
  drFrame:SetAlpha(1)
  drFrame.Cooldown:Show()
  if drFrame.ArenaCountdown then
    drFrame.ArenaCountdown:Hide()
    drFrame.ArenaImmuneText:Hide()
    drFrame.StatusText:SetAlpha(1)
  end
  drFrame:SetStatus()

  
  local icon
  local catInfo = categoryKeyToInfo[drDetails.drCat]
  if catInfo and catInfo.icon then
    icon = catInfo.icon
  elseif drDetails.iconTexture then
    icon = drDetails.iconTexture
  end
  drFrame.Icon:SetTexture(icon)

  
  
  if drDetails.activeAuras and next(drDetails.activeAuras) then
    drFrame.Cooldown:Clear()
    drFrame.Cooldown:Hide()
  elseif drDetails.startTime and drDetails.duration then
    if issecretvalue and (issecretvalue(drDetails.duration) or issecretvalue(drDetails.startTime)) then
      drFrame.Cooldown:SetCooldown(drDetails.startTime, drDetails.duration)
    elseif drDetails.duration > 0 then
      drFrame.Cooldown:SetCooldown(drDetails.startTime, drDetails.duration)
    end
  end
end





local function pollLoCForUnit(container, unitToken)
  if not C_LossOfControl or not C_LossOfControl.GetActiveLossOfControlDataByUnit then
    return
  end

  
  container.locActiveCategories = container.locActiveCategories or {}
  local seenThisPoll = {}
  local index = 1

  while true do
    local ok, data = pcall(C_LossOfControl.GetActiveLossOfControlDataByUnit, unitToken, index)
    if not ok then
      break
    end
    if not data then
      break
    end

    
    
    if data.spellID then
      local catKey = data.locType and not issecretvalue(data.locType) and locTypeToDRCategory[data.locType]
      if catKey and not seenThisPoll[catKey] then
        seenThisPoll[catKey] = true

        
        local config = container.config
        if config and (not config.Filtering_Enabled or config.Filtering_Filterlist[catKey]) then
          local input = container:FindInputByAttribute("drCat", catKey)

          if not container.locActiveCategories[catKey] then
            
            if not input then
              
              
              container:NewInput({
                drCat = catKey,
                status = 1,
                startTime = GetTime(),
                duration = 16,
                iconTexture = data.iconTexture,
              })
              container:Display()
            else
              
              if input.status < 2 then
                input.status = input.status + 1
                input.startTime = GetTime()
                input.duration = 16
                
                container:Display()
              end
            end
          end
          
        end
      end
    end
    index = index + 1
  end

  
  
  
  
  
  

  
  container.locActiveCategories = seenThisPoll
end





function dRTracking:AttachToPlayerButton(playerButton)
  local container = BattleGroundEnemies:NewContainer(playerButton, createNewDrFrame, setupDrFrame)

  local displayInputs = container.Display

  function container:UpdateArenaDisplay()
    local tray = getArenaDrTray(playerButton)
    if tray ~= self.arenaTray then
      self:ResetInputs()
      self.arenaTray = tray
      self.arenaLayoutChanged = true
    end
    local changed = reconcileArenaDrInputs(self, tray)
    if self.arenaLayoutChanged then
      changed = true
    end
    if changed then
      displayInputs(self)
      self.arenaLayoutChanged = nil
    end
    for i, input in ipairs(self.inputs) do
      copyArenaDrDisplay(self.childFrames[i], input.arenaSource)
    end
    if tray then
      self:SetAlphaFromBoolean(tray:IsShown(), 1, 0)
    else
      self:SetAlpha(0)
    end
    
    self:Show()
  end

  function container:Display()
    if self.Enabled and (IsRetail and GetArenaOpponentIndex(playerButton)) then
      self:UpdateArenaDisplay()
      return
    end
    self:SetAlpha(1)
    displayInputs(self)
  end

  function container:Disable()
    self:SetScript("OnUpdate", nil)
    if self.arenaTray then
      self:ResetInputs()
    end
    self.arenaTray = nil
    self.arenaLayoutChanged = nil
  end

  local function updateArenaDisplay(self, elapsed)
    self.arenaElapsed = self.arenaElapsed + elapsed
    if self.arenaElapsed < 0.1 then
      return
    end
    self.arenaElapsed = 0
    if not (IsRetail and GetArenaOpponentIndex(playerButton)) then
      self:Disable()
      self:Reset()
      return
    end
    self:UpdateArenaDisplay()
  end

  
  container.diminishEventReceived = false
  container.locFallbackActive = false
  container.locPollElapsed = 0

  
  
  
  
  function container:DiminishStateUpdated(_, stateInfo)
    if not self.config or (IsRetail and GetArenaOpponentIndex(playerButton)) then
      return
    end

    
    
    
    local category = stateInfo.category
    if issecretvalue and issecretvalue(category) then
      return
    end

    local catKey = categoryEnumToKey[category]
    if not catKey then
      return
    end

    self.diminishEventReceived = true

    
    if self.config.Filtering_Enabled and not self.config.Filtering_Filterlist[catKey] then
      return
    end

    local input, inputIdx = self:FindInputByAttribute("drCat", catKey)

    
    
    local isImmune = stateInfo.isImmune
    local showCountdown = stateInfo.showCountdown
    if issecretvalue then
      if issecretvalue(isImmune) then
        isImmune = false
      end
      if issecretvalue(showCountdown) then
        showCountdown = true
      end
    end

    if isImmune then
      
      if not input then
        input = self:NewInput({ drCat = catKey })
      end
      input.status = 2
      input.startTime = stateInfo.startTime
      input.duration = stateInfo.duration
    elseif showCountdown then
      
      if not input then
        input = self:NewInput({ drCat = catKey })
      end
      input.status = 1
      input.startTime = stateInfo.startTime
      input.duration = stateInfo.duration
    else
      
      if input and inputIdx then
        self:RemoveFromInput(inputIdx)
        self:Display()
        return
      end
    end

    self:Display()
  end

  
  
  
  function container:PeriodicUpdate(unitID)
    if UsesCombatLogDR or unitID == "player" then
      return
    end
    if (IsRetail and GetArenaOpponentIndex(playerButton)) then
      return
    end
    if self.diminishEventReceived then
      return
    end
    
    
    
    
    if BattleGroundEnemies.states.real.isInBattleground then
      return
    end

    pollLoCForUnit(self, unitID)
  end

  
  
  function container:ClassicDiminishingReturnsUpdated(category, resetTime, spellID, event)
    if not self.Enabled or not self.config then
      return
    end
    local input = self:FindInputByAttribute("drCat", category)
    if self.config.Filtering_Enabled and not self.config.Filtering_Filterlist[category] and not input then
      return
    end

    local now = GetTime()
    if not input then
      input = self:NewInput({ drCat = category, status = 0, activeAuras = {} })
    elseif not next(input.activeAuras) and input.startTime and now >= input.startTime + input.duration then
      input.status = 0
    end

    if event == "SPELL_AURA_REMOVED" then
      local activeCount = input.activeAuras[spellID]
      input.activeAuras[spellID] = activeCount and activeCount > 1 and activeCount - 1 or nil
      input.status = math.max(input.status, 1)
      if not next(input.activeAuras) then
        input.startTime = now
        input.duration = resetTime
      end
    else
      input.status = math.min(input.status + 1, maxApplications)
      if event == "SPELL_AURA_APPLIED" then
        input.activeAuras[spellID] = (input.activeAuras[spellID] or 0) + 1
      else
        input.activeAuras[spellID] = input.activeAuras[spellID] or 1
      end
      input.startTime = nil
      input.duration = nil
    end
    input.iconTexture = GetSpellTexture(spellID)
    self:Display()
  end

  
  
  function container:UnitDied()
    self:Reset()
  end

  
  
  
  
  local testIcons = UsesCombatLogDR and classicDRPreview or {}
  if not UsesCombatLogDR then
    for key, info in pairs(categoryKeyToInfo) do
      testIcons[key] = info.icon
    end
  end
  local testCategories = {}
  for key in pairs(testIcons) do
    testCategories[#testCategories + 1] = key
  end

  local TEST_MAX_ICONS = 3 

  function container:OnTestmodeEnabled()
    self:Disable()
    self:Reset()
    self.testmodeEnabled = true
  end

  function container:OnTestmodeDisabled()
    self.testmodeEnabled = false
    self:Reset()
  end

  function container:OnTestmodeTick()
    if not playerButton.PlayerIsEnemy then
      return
    end
    if not HasBattlegroundDR and (BattleGroundEnemies.Testmode.PlayerCountTestmode or 5) > 5 then
      if #self.inputs > 0 then
        self:Reset()
      end
      return
    end
    if not self.testmodeEnabled then
      self.testmodeEnabled = true
    end
    if #testCategories == 0 then
      return
    end

    
    local catKey = testCategories[math.random(1, #testCategories)]
    local input, inputIdx = self:FindInputByAttribute("drCat", catKey)
    if input then
      
      if input.status >= maxApplications then
        if inputIdx then
          self:RemoveFromInput(inputIdx)
        end
      else
        input.status = input.status + 1
        input.startTime = GetTime()
        input.duration = 16
      end
    else
      
      if #self.inputs < TEST_MAX_ICONS then
        self:NewInput({
          drCat = catKey,
          status = 1,
          startTime = GetTime(),
          duration = 16,
          iconTexture = testIcons[catKey],
        })
      end
    end
    self:Display()
  end

  
  
  
  function container:ApplyAllSettings()
    if not self.config then
      return
    end
    if (IsRetail and GetArenaOpponentIndex(playerButton)) then
      self.arenaElapsed = 0
      self.arenaLayoutChanged = true
      self:SetScript("OnUpdate", updateArenaDisplay)
    else
      self:Disable()
    end
    self:Display()
    for i = 1, #self.childFrames do
      local childFrame = self.childFrames[i]
      if childFrame.ApplyChildFrameSettings then
        childFrame:ApplyChildFrameSettings()
      end
    end
  end

  playerButton.DRTracking = container
  return playerButton.DRTracking
end
