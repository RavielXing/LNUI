-- 装备装等升级范围，作者：KeiraMetz
U1PLUG["ItemUpgradeTooltip"] = function()
do
    local trackMaxItemLevels = {
    -- 简体中文 (国服)
    ["冒险者"] = 237,
    ["老兵"] = 250,
    ["勇士"] = 263,
    ["英雄"] = 276,
    ["神话"] = 289,
    
    -- 繁體中文 (台服)
    ["冒險者"] = 237,
    ["精兵"] = 250,
    ["冠軍"] = 263,
    ["英雄"] = 276,
    ["神話"] = 289,
    
    -- 英文客户端
    ["Adventurer"] = 237,
    ["Veteran"] = 250,
    ["Champion"] = 263,
    ["Hero"] = 276,
    ["Myth"] = 289,
    }

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, tooltipData)
        local name, link = (tooltip.GetItem or TooltipUtil.GetDisplayedItem)(tooltip)
        if name and name ~= '' then
            if not link or type(link) ~= "string" then
                return
            end
            
            local itemID = tonumber(link:match("item:(%d+)"))
            if not itemID then
                return
            end
            
            local itemUpgradeInfo = C_Item.GetItemUpgradeInfo(link)
            if itemUpgradeInfo and itemUpgradeInfo.trackStringID then
                local maxItemLevel = itemUpgradeInfo.maxItemLevel
                local minItemLevel
                
                if not maxItemLevel or maxItemLevel == 0 then

                    if C_ItemUpgrade.GetItemUpgradeItemInfo then
                        local upgradeItemInfo = C_ItemUpgrade.GetItemUpgradeItemInfo()
                        if upgradeItemInfo and upgradeItemInfo.minItemLevel and upgradeItemInfo.maxItemLevel then
                            minItemLevel = upgradeItemInfo.minItemLevel
                            maxItemLevel = upgradeItemInfo.maxItemLevel
                        end
                    end

                    if not maxItemLevel or maxItemLevel == 0 then
                        local trackName = itemUpgradeInfo.trackStringID
                        if trackName and trackMaxItemLevels[trackName] then
                            maxItemLevel = trackMaxItemLevels[trackName]
                        else
                            local currentItemLevel = select(4, GetItemInfo(link))
                            if currentItemLevel and currentItemLevel > 0 then
                                local currLevel = itemUpgradeInfo.currentLevel or 1
                                maxItemLevel = currentItemLevel + (6 - currLevel) * 3
                            else
                                return
                            end
                        end
                    end
                end

                if maxItemLevel and maxItemLevel > 0 then
                    minItemLevel = maxItemLevel - 15
                    
                    for _, line in ipairs(tooltipData.lines) do
                        if line.type == Enum.TooltipDataLineType.ItemUpgradeLevel then
                            local text = line.leftText
                            local tooltipLineTextLeft, tooltipLineTextLeftText
                            for i = 1, tooltip:NumLines() do
                                tooltipLineTextLeft = _G[tooltip:GetName().."TextLeft"..i]
                                if tooltipLineTextLeft then
                                    tooltipLineTextLeftText = tooltipLineTextLeft:GetText()
                                    if tooltipLineTextLeftText and tooltipLineTextLeftText == line.leftText then
                                        tooltipLineTextLeft:SetText(string.format("%s (%d - %d)", tooltipLineTextLeftText, minItemLevel, maxItemLevel))
                                        break
                                    end
                                end
                            end
                            break
                        end
                    end
                end
            end
        end
    end)
end
end