
local Data = select(2, ...)

local BattleGroundEnemies = BattleGroundEnemies
local LSM = LibStub("LibSharedMedia-3.0")
local L = Data.L
local GetArenaOpponentIndex = BattleGroundEnemies.GetArenaOpponentIndex
local GetActiveMatchState = C_PvP.GetActiveMatchState
local PvPMatchState = Enum.PvPMatchState
local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local isMopClassic = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
local ArenaUnitExists = (IsRetail or isMopClassic) and ArenaUtil.UnitExists
local After = C_Timer.After

local PowerBarColor = PowerBarColor
local UnitPowerPercent = UnitPowerPercent
local UnitPowerType = UnitPowerType
local math_random = math.random

local fullByDefault = {
  MANA = true,
  ENERGY = true,
  FOCUS = true,
}

local function powerUpdateImpl(self, unitID, powerToken)
  if unitID then
    local powerType
    if not powerToken then
      powerType, powerToken = UnitPowerType(unitID)
    else
      powerType = UnitPowerType(unitID)
    end

    if powerToken then
      self:CheckForNewPowerColor(powerToken)
    end

    local percent = UnitPowerPercent(unitID, powerType)
    if not percent then
      return
    end
    self:SetValue(percent)
  else
    if BattleGroundEnemies.states.testmodeActive then
      self:SetValue(math_random(0, 100) / 100)
    else

      if self.powerToken and fullByDefault[self.powerToken] then
        self:SetMinMaxValues(0, 1)
        self:SetValue(1)
      else
        self:SetMinMaxValues(0, 1)
        self:SetValue(0)
      end
    end
  end
end

local generalDefaults = {
  Texture = "Solid",
  Background = { 0, 0, 0, 0.66 },
  OnlyShowForHealers = false,
}

local defaultSettings = {
  Enabled = true,
  Parent = "Button",
  Height = 5,
  ActivePoints = 1,
  Points = {
    {
      Point = "TOP",
      RelativeFrame = "healthBar",
      RelativePoint = "BOTTOM",
    },
  },
  UseButtonWidthAsWidth = true,
}

local options = function(location)
  return {}
end

local generalOptions = function(location)
  return {
    Texture = {
      type = "select",
      name = L.BarTexture,
      desc = L.HealthBar_Texture_Desc,
      dialogControl = "LSM30_Statusbar",
      values = AceGUIWidgetLSMlists.statusbar,
      width = "normal",
      order = 1,
    },
    Background = {
      type = "color",
      name = L.BarBackground,
      desc = L.PowerBar_Background_Desc,
      hasAlpha = true,
      width = "normal",
      order = 2,
    },
    OnlyShowForHealers = {
      type = "toggle",
      name = L.OnlyShowForHealers,
      desc = L.PowerBar_OnlyShowForHealers_Desc,
      width = "normal",
      order = 3,
    },
  }
end

local flags = {
  SetZeroHeightWhenDisabled = true,
}

local power = BattleGroundEnemies:NewButtonModule({
  moduleName = "Power",
  localizedModuleName = L.PowerBar,
  flags = flags,
  defaultSettings = defaultSettings,
  generalDefaults = generalDefaults,
  options = options,
  generalOptions = generalOptions,
  events = { "UnitIdUpdate", "UpdatePower" },
  enabledInThisExpansion = true,
  attachSettingsToButton = false,
})

local function refreshArenaPowerVisibility(unitID)
  for _, playerButton in ipairs(BattleGroundEnemies.Enemies.PlayerList) do
    local arenaIndex = GetArenaOpponentIndex(playerButton)
    if arenaIndex and unitID == "arena" .. arenaIndex and playerButton.Power.Enabled then
      playerButton.Power:UpdateArenaVisibility()
    end
  end
end

if IsRetail or isMopClassic then
  power:RegisterEvent("ARENA_OPPONENT_UPDATE")
  power:SetScript("OnEvent", function(_, _, unitID)

    After(0, function()
      refreshArenaPowerVisibility(unitID)
    end)
  end)
end

function power:AttachToPlayerButton(playerButton)
  playerButton.Power = CreateFrame("StatusBar", nil, playerButton)
  playerButton.Power:SetMinMaxValues(0, 1)

  playerButton.Power.Background = playerButton.Power:CreateTexture(nil, "BACKGROUND", nil, 2)
  playerButton.Power.Background:SetAllPoints()
  playerButton.Power.Background:SetTexture("Interface/Buttons/WHITE8X8")

  function playerButton.Power:CheckForNewPowerColor(powerToken)
    if not powerToken then
      return
    end

    if self.classConfirmedToken then
      return
    end

    if self.powerToken ~= powerToken then
      local color = PowerBarColor[powerToken]
      if color then
        self:SetStatusBarColor(color.r, color.g, color.b)
        self.powerToken = powerToken
      end
    end
  end

  function playerButton.Power:UnitIdUpdate(unitID)
    if unitID then

      local _, powerToken = UnitPowerType(unitID)
      if not powerToken then
        return
      end

      self:CheckForNewPowerColor(powerToken)
      self:UpdatePower(unitID)
    end
  end

  function playerButton.Power:UpdatePower(unitID, powerToken)

    pcall(powerUpdateImpl, self, unitID, powerToken)
  end

  function playerButton.Power:ShouldShowInArena()
    local arenaIndex = GetArenaOpponentIndex(playerButton)
    if isMopClassic and arenaIndex then
      return ArenaUnitExists("arena" .. arenaIndex)
    end
    return not arenaIndex or (GetActiveMatchState() == PvPMatchState.Engaged
      and (not IsRetail or ArenaUnitExists("arena" .. arenaIndex)))
  end

  function playerButton.Power:UpdateArenaVisibility()
    self:SetShown(self:ShouldShowInArena())
    playerButton:UpdateHealthBarLayout()
  end

  function playerButton.Power:ApplyAllSettings()
    if not self.config then
      return
    end
    self.classConfirmedToken = nil

    self:SetHeight(self.config.Height or 0.01)
    self:UpdateArenaVisibility()

    self:SetStatusBarTexture(LSM:Fetch("statusbar", self.config.Texture))
    self.Background:SetVertexColor(unpack(self.config.Background))
    local playerDetails = playerButton.PlayerDetails
    if not playerDetails then
      return
    end
    if not playerDetails.PlayerClass then
      return
    end
    local specData = playerButton:GetSpecData()
    local roleID = (specData and specData.roleID) or playerDetails.PlayerRole
    if not roleID then
      return
    end

    if roleID == "HEALER" or not self.config.OnlyShowForHealers then
      self:SetHeight(self.config.Height or 0.01)
    else
      self:SetHeight(0.01)
    end
    playerButton:UpdateHealthBarLayout()

    local powerToken

    local t = specData
    if not t then
      t = Data.Classes[playerDetails.PlayerClass]
      if t then
        local spec = playerDetails.PlayerSpecName
        if spec and not (issecretvalue and issecretvalue(spec)) then
          t = t[spec]
        end
      end
    end
    if t then
      powerToken = t.Ressource
    end

    self:CheckForNewPowerColor(powerToken)
    if powerToken then
      self.classConfirmedToken = true
    end

    if powerToken and fullByDefault[powerToken] then
      self:SetMinMaxValues(0, 1)
      self:SetValue(1)
    else
      self:SetMinMaxValues(0, 1)
      self:SetValue(0)
    end
  end

  return playerButton.Power
end
