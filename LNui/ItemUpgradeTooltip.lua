-- 装备装等升级范围，作者：KeiraMetz 
U1PLUG["ItemUpgradeTooltip"] = function()

do
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, tooltipData)
        local name, link = (tooltip.GetItem or TooltipUtil.GetDisplayedItem)(tooltip)
        if name and name ~= '' then
            -- 检查link是否有效
            if not link or type(link) ~= "string" then
                return
            end
            
            -- 确保link是有效的物品链接
            local itemID = tonumber(link:match("item:(%d+)"))
            if not itemID then
                return
            end
            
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
                        local text = line.leftText
                        local tooltipLineTextLeft, tooltipLineTextLeftText
                        for i = 1, tooltip:NumLines() do
                            tooltipLineTextLeft = _G[tooltip:GetName().."TextLeft"..i]
                            if tooltipLineTextLeft then
                                tooltipLineTextLeftText = tooltipLineTextLeft:GetText()
                                if tooltipLineTextLeftText and tooltipLineTextLeftText == line.leftText then
                                    tooltipLineTextLeft:SetText(string.format("%s (%d - %d)", tooltipLineTextLeftText, minItemLevel, itemUpgradeInfo.maxItemLevel))
                                    break
                                end
                            end
                        end
                        break
                    end
                end
            end
        end
    end)
end
end