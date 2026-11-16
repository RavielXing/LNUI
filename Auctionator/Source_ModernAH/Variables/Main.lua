local function GetRegionalRulesetName()
  if C_GameRules.IsGameRuleActive(Enum.GameRule.PvPRuleset) and C_GameRules.IsGameRuleActive(Enum.GameRule.RPRuleset) then
    return "RPPvP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.PvPRuleset) then
    return "PvP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.RPRuleset) then
    return "RP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.HardcoreRuleset) then
    return "HC"
  else
    return "PvE"
  end
end
function Auctionator.Variables.GetConnectedRealmRoot()

  if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() then
    return GetRegionalRulesetName()
  end

  local currentRealm = GetNormalizedRealmName()
  local connections = GetAutoCompleteRealms()

  table.sort(connections)

  if connections[1] ~= nil then

    return connections[1]
  else

    return currentRealm
  end
end
