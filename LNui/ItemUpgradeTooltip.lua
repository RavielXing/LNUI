U1PLUG["ItemUpgradeTooltip"] = function()

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, tooltipData)
    local name, link = (tooltip.GetItem or TooltipUtil.GetDisplayedItem)(tooltip)
    if name and name ~= '' then
        local itemUpgradeInfo = C_Item.GetItemUpgradeInfo(link)
        if itemUpgradeInfo and itemUpgradeInfo.trackStringID then
            local minItemLevel = itemUpgradeInfo.maxItemLevel - 3 * (itemUpgradeInfo.maxLevel - 1)
            if itemUpgradeInfo.maxLevel == 6 then
                minItemLevel = minItemLevel - 1
            elseif itemUpgradeInfo.maxLevel == 8 then
                minItemLevel = minItemLevel - 2
            end
            
            for _, line in ipairs(tooltipData.lines) do
                if line.type == Enum.TooltipDataLineType.ItemUpgradeLevel then
                    for i = 1, tooltip:NumLines() do
                        local tooltipLineTextLeft = _G[tooltip:GetName().."TextLeft"..i]
                        if tooltipLineTextLeft and tooltipLineTextLeft:GetText() == line.leftText then
                            tooltipLineTextLeft:SetText(string.format("%s (%d - %d)", line.leftText, minItemLevel, itemUpgradeInfo.maxItemLevel))
                            break
                        end
                    end
                    break
                end
            end
        end
    end
end)

end