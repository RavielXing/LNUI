local tooltip = CreateFrame("GameTooltip", "AuctionatorUtilitiesScanTooltipTooltip", nil, "GameTooltipTemplate")
tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

function Auctionator.Utilities.ScanTooltip(tooltipSet, tooltipCheck)
  tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
  tooltipSet(tooltip)

  for _, region in ipairs({tooltip:GetRegions()}) do
    if region and region:GetObjectType() == "FontString" then
      if region:GetText() ~= nil and tooltipCheck(region:GetText()) then
        return region:GetText()
      end
    end
  end

  return nil
end
