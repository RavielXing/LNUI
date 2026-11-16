
function Auctionator.API.v1.GetAuctionAgeByItemID(callerID, itemID)
  Auctionator.API.InternalVerifyID(callerID)

  if type(itemID) ~= "number" then
    Auctionator.API.ComposeError(
      callerID,
      "Usage Auctionator.API.v1.GetAuctionAgeByItemID(string, number)"
    )
  end

  if Auctionator.Database == nil then
    return nil
  end

  return Auctionator.Database:GetPriceAge(tostring(itemID))
end

function Auctionator.API.v1.GetAuctionAgeByItemLink(callerID, itemLink)
  Auctionator.API.InternalVerifyID(callerID)

  if type(itemLink) ~= "string" then
    Auctionator.API.ComposeError(
      callerID,
      "Usage Auctionator.API.v1.GetAuctionAgeByItemLink(string, string)"
    )
  end

  if Auctionator.Database == nil then
    return nil
  end

  local dbKeys = nil

  Auctionator.Utilities.DBKeyFromLink(itemLink, function(dbKeysCallback)
    dbKeys = dbKeysCallback
  end)

  if dbKeys then
    if #dbKeys > 2 then
      return Auctionator.Database:GetPriceAge(dbKeys[1]) or Auctionator.Database:GetPriceAge(dbKeys[2])
    else
      return Auctionator.Database:GetPriceAge(dbKeys[1])
    end
  else
    return Auctionator.Database:GetPriceAge(
      Auctionator.Utilities.BasicDBKeyFromLink(itemLink)
    )
  end
end
