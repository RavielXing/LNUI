






local BattleGroundEnemies = BattleGroundEnemies

local Data = select(2, ...)

local L = Data.L
local CyrillicToRomanian = Data.CyrillicToRomanian

local Transliterate = C_Intl and C_Intl.Transliterate

local generalDefaults = {
  ShowRealmnames = false,
}

local defaultSettings = {
  Enabled = true,
  Parent = "healthBar",
  ActivePoints = 1,
  Points = {
    {
      Point = "LEFT",
      RelativeFrame = "Role",
      RelativePoint = "RIGHT",
      OffsetX = 4,
      OffsetY = 0,
    },
  },
  Text = {
    FontSize = 13,
    JustifyH = "LEFT",
    JustifyV = "MIDDLE",
    WordWrap = false,
  },
}

local generalOptions = function(location)
  return {
    ShowRealmnames = {
      type = "toggle",
      name = L.ShowRealmnames,
      desc = L.ShowRealmnames_Desc,
      width = "normal",
      order = 2,
    },
  }
end

local options = function(location)
  return {
    TextSettings = {
      type = "group",
      name = L.Text,
      inline = true,
      order = 4,
      get = function(option)
        return Data.GetOption(location.Text, option)
      end,
      set = function(option, ...)
        return Data.SetOption(location.Text, option, ...)
      end,
      args = Data.AddNormalTextSettings(location.Text),
    },
  }
end

local name = BattleGroundEnemies:NewButtonModule({
  moduleName = "Name",
  localizedModuleName = L.Name,
  generalDefaults = generalDefaults,
  defaultSettings = defaultSettings,
  generalOptions = generalOptions,
  options = options,
  enabledInThisExpansion = true,
  attachSettingsToButton = false,
  flags = {
    SetZeroWidthWhenDisabled = true,
  },
})

local function convertCyrillicName(playerName)
  
  if not playerName:find("[\208-\211]") then
    return playerName
  end

  local transliterated = Transliterate and Transliterate(playerName, "Cyrillic-Latin")
  if transliterated then
    return transliterated
  end

  local converted = ""
  for i = 1, playerName:utf8len() do
    local character = playerName:utf8sub(i, i)
    local replacement = CyrillicToRomanian[character]
    if i == 1 and replacement then
      replacement = replacement:gsub("^.", string.upper)
    end
    converted = converted .. (replacement or character)
  end
  return converted
end

function name:AttachToPlayerButton(playerButton)
  local container = CreateFrame("Frame", nil, playerButton)
  container.fs = BattleGroundEnemies.MyCreateFontString(container)
  container.fs:SetAllPoints()

  container.SetName = function(self)
    if not playerButton.PlayerDetails then
      return
    end

    
    
    
    local playerDetails = playerButton.PlayerDetails
    local secretName = playerDetails.SecretDisplayName
    if playerDetails.PlayerName == playerDetails.PlayerArenaUnitID and type(secretName) ~= "nil" then
      self.fs:SetText(secretName)
      self.fs.DisplayedName = nil
      return
    end

    local playerName = playerDetails.PlayerName
    if not playerName then
      return
    end

    
    
    
    
    local context = self.config.ShowRealmnames and "none" or "short"
    local ok, resolvedName
    if Ambiguate then
      ok, resolvedName = pcall(Ambiguate, playerName, context)
    end
    if not ok or type(resolvedName) ~= "string" then
      local bareName, realm = strsplit("-", playerName, 2)
      resolvedName = (realm and self.config.ShowRealmnames) and (bareName .. "-" .. realm) or bareName
    end

    if BattleGroundEnemies.db.profile.ConvertCyrillic then
      resolvedName = convertCyrillicName(resolvedName)
    end

    self.fs:SetText(resolvedName)
    self.fs.DisplayedName = resolvedName
  end

  container.ApplyAllSettings = function(self)
    if not self.config then
      return
    end
    local config = self.config
    
    self.fs:ApplyFontStringSettings(config.Text)
    self.fs:SetMaxLines(1)
    self.fs:SetWordWrap(false)
    self:SetName()
  end

  
  container.SetTextColor = function(self, ...)
    self.fs:SetTextColor(...)
  end

  playerButton.Name = container
  return playerButton.Name
end
