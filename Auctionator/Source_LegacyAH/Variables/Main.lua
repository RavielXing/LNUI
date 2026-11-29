
function Auctionator.Variables.GetConnectedRealmRoot()
  return GetRealmName() .. " " .. (UnitFactionGroup("player"))
end
