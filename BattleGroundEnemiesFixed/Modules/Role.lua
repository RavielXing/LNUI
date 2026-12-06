






local BattleGroundEnemies = BattleGroundEnemies
local GetTexCoordsForRoleSmallCircle = GetTexCoordsForOldRoleSmallCircle

local defaultSettings = {
  Enabled = true,
  Parent = "healthBar",
  Width = 12,
  Height = 12,
  ActivePoints = 1,
  Points = {
    {
      Point = "LEFT",
      RelativeFrame = "healthBar",
      RelativePoint = "LEFT",
      OffsetX = 4,
      OffsetY = 0,
    },
  },
}

local role = BattleGroundEnemies:NewButtonModule({
  moduleName = "Role",
  localizedModuleName = ROLE,
  defaultSettings = defaultSettings,
  options = nil,
  enabledInThisExpansion = not not GetSpecializationRole,
  attachSettingsToButton = false,
  flags = {
    SetZeroWidthWhenDisabled = true,
  },
})

function role:AttachToPlayerButton(playerButton)
  playerButton.Role = CreateFrame("Frame", nil, playerButton)
  playerButton.Role.Icon = playerButton.Role:CreateTexture(nil, "OVERLAY")
  playerButton.Role.Icon:SetAllPoints()

  playerButton.Role.ApplyAllSettings = function(self)
    if not self.config then
      return
    end
    local playerDetails = playerButton.PlayerDetails
    if not playerDetails then
      return
    end
    local specData = playerButton:GetSpecData()
    
    local roleID = (specData and specData.roleID) or playerDetails.PlayerRole
    
    local safeRole = roleID
    if safeRole and issecretvalue and issecretvalue(safeRole) then
      safeRole = nil
    end
    if safeRole == "TANK" or safeRole == "HEALER" or safeRole == "DAMAGER" then
      self.Icon:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES")
      self.Icon:SetTexCoord(GetTexCoordsForRoleSmallCircle(safeRole))
      
      self:SetWidth(self.config.Width or 12)
    else
      
      
      
      self.Icon:SetTexture(nil)
      
      
      
      self:SetWidth(0.01)
    end
  end
  return playerButton.Role
end
