local AddOnFolderName = ... 
local private = select(2, ...)

local L = LibStub("AceLocale-3.0"):GetLocale(AddOnFolderName)

private.currencyIds["Honor"] = 1792
private.currencyIndexes[private.currencyIds.Honor] = true

private.Preferences.DefaultValues.profile.DisabledIntegrations.Conquest = false;
private.Preferences.DisabledIntegrations.Conquest = {
    type = "toggle",
    name = L["CONQUEST_UPGRADES"],
    order = 140,
    width = "double",
}


local conquestBonusIds = {
    [9426] = { itemLevel = 408, upgradeLevel = 1, maxUpgradeLevel = 9},
    [9427] = { itemLevel = 411, upgradeLevel = 2, maxUpgradeLevel = 9},
    [9428] = { itemLevel = 415, upgradeLevel = 3, maxUpgradeLevel = 9},
    [9429] = { itemLevel = 418, upgradeLevel = 4, maxUpgradeLevel = 9},
    [9430] = { itemLevel = 421, upgradeLevel = 5, maxUpgradeLevel = 9},
    [9431] = { itemLevel = 424, upgradeLevel = 6, maxUpgradeLevel = 9},
    [9432] = { itemLevel = 428, upgradeLevel = 7, maxUpgradeLevel = 9},
    [9433] = { itemLevel = 431, upgradeLevel = 8, maxUpgradeLevel = 9},
    [9434] = { itemLevel = 434, upgradeLevel = 9, maxUpgradeLevel = 9},
}

local itemExtendedCosts = {
    [7690] = 1175,
    [7691] = 950,
    [7692] = 700,
    [7693] = 600,
    [7694] = 1175,
    [7695] = 2375,
    [7696] = 1775,
    [7697] = 2375,
}

local itemUpgradeCosts = {

    ["INVTYPE_HEAD"] = itemExtendedCosts[7690],
    ["INVTYPE_CHEST"] = itemExtendedCosts[7690],
    ["INVTYPE_LEGS"] = itemExtendedCosts[7690],
    ["INVTYPE_ROBE"] = itemExtendedCosts[7690],

    ["INVTYPE_SHOULDER"] = itemExtendedCosts[7691],
    ["INVTYPE_WAIST"] = itemExtendedCosts[7691],
    ["INVTYPE_FEET"] = itemExtendedCosts[7691],
    ["INVTYPE_HAND"] = itemExtendedCosts[7691],
    ["INVTYPE_TRINKET"] = itemExtendedCosts[7691],

    ["INVTYPE_NECK"] = itemExtendedCosts[7692],
    ["INVTYPE_WRIST"] = itemExtendedCosts[7692],
    ["INVTYPE_FINGER"] = itemExtendedCosts[7692],
    ["INVTYPE_CLOAK"] = itemExtendedCosts[7692],

    ["INVTYPE_HOLDABLE"] = itemExtendedCosts[7693],
    ["INVTYPE_SHIELD"] = itemExtendedCosts[7693],

    ["INVTYPE_WEAPON"] = itemExtendedCosts[7694],

    ["INVTYPE_RANGED"] = itemExtendedCosts[7695],
    ["INVTYPE_2HWEAPON"] = itemExtendedCosts[7695],
    ["INVTYPE_RANGEDRIGHT"] = itemExtendedCosts[7695],
}

local itemUpgradeCostOverrides = {
    ["INVTYPE_2HWEAPON"] = itemExtendedCosts[7697],

    ["INVTYPE_WEAPON"] = itemExtendedCosts[7696],
    ["INVTYPE_RANGEDRIGHT"] = itemExtendedCosts[7696],
}

local trinketUpgradeCostOverrides = {
    [205711] = itemExtendedCosts[7692],
    [205712] = itemExtendedCosts[7692],
}

local function ParseUpgradeCost(upgradeCost)
    local lines = {}

    local currencyInfo = private.currencyInfo[private.currencyIds.Honor];
    if currencyInfo == nil then
        private.Debug(private.currencyIds.Honor, "was not found in currency info table when parsing Conquest upgrade costs");
        return lines
    end

    local icon = currencyInfo.iconFileID and CreateTextureMarkup(currencyInfo.iconFileID, 64, 64, 0, 0, 0.1, 0.9, 0.1, 0.9) or ""

    local itemCount = currencyInfo.quantity;
    local requiredColor = itemCount >= upgradeCost and GREEN_FONT_COLOR or ERROR_COLOR;
    local heldColor = (currencyInfo.maxQuantity and currencyInfo.quantity == currencyInfo.maxQuantity) and ERROR_COLOR or WHITE_FONT_COLOR

    if not private.DB.profile.CompactTooltips then
        local costLine = requiredColor:WrapTextInColorCode(BreakUpLargeNumbers(upgradeCost)) .. " / " .. heldColor:WrapTextInColorCode(BreakUpLargeNumbers(currencyInfo.quantity))

        table.insert(lines, {
            left = icon .. " " .. ColorManager.GetFormattedStringForItemQuality(currencyInfo.name, Enum.ItemQuality.Epic),
            right = costLine,
        })
    else
        table.insert(lines, {
            left = "",
            right = icon .. " " .. requiredColor:WrapTextInColorCode(BreakUpLargeNumbers(upgradeCost)),
        })
    end

    return lines;
end

local function HandleConquest(tooltip, upgradeCost, bonusId, bonusInfo)
    if not bonusId or not bonusInfo then
        private.Debug(bonusId, "or Conquest bonus info table was not found");
        return
    end

    local nextUpgradeCost = 0

    local nextUpgrade = nil

    local maxUpgrade = nil

    local totalUpgradeCost = 0

    local currencyInfo = private.currencyInfo[private.currencyIds.Honor];

    for _, upgradeInfo in pairs(conquestBonusIds) do
        if upgradeInfo.upgradeLevel > bonusInfo.upgradeLevel then
            if upgradeInfo.upgradeLevel == (bonusInfo.upgradeLevel + 1) then
                nextUpgrade = upgradeInfo

                nextUpgradeCost = upgradeCost
            end
            totalUpgradeCost = totalUpgradeCost + upgradeCost

            if not maxUpgrade or maxUpgrade.upgradeLevel < upgradeInfo.upgradeLevel then
                maxUpgrade = upgradeInfo
            end
        end
    end

    if nextUpgradeCost and nextUpgrade then
        local nextLevelLines = ParseUpgradeCost(nextUpgradeCost)
        local totalLines = ParseUpgradeCost(totalUpgradeCost)

        if #nextLevelLines > 0 or #totalLines > 0 then
            tooltip:AddLine("\n")
            tooltip:AddLine(ColorManager.GetFormattedStringForItemQuality(L["X_UPGRADES"]:format(currencyInfo.name), Enum.ItemQuality.Artifact))

            if nextLevelLines then
                if not private.DB.profile.CompactTooltips then
                    tooltip:AddLine(ColorManager.GetFormattedStringForItemQuality(L["COST_FOR_NEXT_LEVEL"] .. " (" .. nextUpgrade.itemLevel .. ")", Enum.ItemQuality.Heirloom))

                    for _, newLine in pairs(nextLevelLines) do
                        tooltip:AddDoubleLine(newLine.left, newLine.right)
                    end
                else
                    tooltip:AddDoubleLine(
                        WHITE_FONT_COLOR:WrapTextInColorCode(L["NEXT_UPGRADE_X"]:format(nextUpgrade.itemLevel)),
                        nextLevelLines[1].right
                    )
                end
            end

            if totalLines and maxUpgrade then
                if not private.DB.profile.CompactTooltips then
                    if nextLevelLines then
                        tooltip:AddLine("\n")
                    end

                    tooltip:AddLine(ColorManager.GetFormattedStringForItemQuality(L["COST_TO_UPGRADE_TO_MAX"] .. " (" .. maxUpgrade.itemLevel .. ")", Enum.ItemQuality.Heirloom))

                    for _, newLine in pairs(totalLines) do
                        tooltip:AddDoubleLine(newLine.left, newLine.right)
                    end
                else
                    tooltip:AddDoubleLine(
                        WHITE_FONT_COLOR:WrapTextInColorCode(L["MAX_UPGRADE_X"]:format(maxUpgrade.itemLevel)),
                        totalLines[1].right
                    )
                end
            end
        end
    else
        private.Debug("No next Conquest upgrade cost could be found for provided item");
    end
end

local function CheckConquestBonusIds(tooltip, itemId, itemLink, currentUpgrade, maxUpgrade, bonusIds)
    if private.DB.profile.DisabledIntegrations.Conquest then
        private.Debug("Conquest integration is disabled");

        return false
    end

    local equipLoc = select(9, C_Item.GetItemInfo(itemLink))

    local upgradeCost = itemUpgradeCosts[equipLoc]
    if not upgradeCost then
        private.Debug(equipLoc, "was not found in the Conquest upgrade cost table");
        return false
    end

    local upgradeCostOverride = itemUpgradeCostOverrides[equipLoc];
    if upgradeCostOverride then
        local stats = C_Item.GetItemStats(itemLink)
        if not stats then
            private.Debug("Could not extract Conquest item stats from", itemLink);
            return false
        end
        local hasInt = (stats["ITEM_MOD_INTELLECT_SHORT"] and stats["ITEM_MOD_INTELLECT_SHORT"] > 0)
        if hasInt then
            upgradeCost = upgradeCostOverride
        end
    elseif equipLoc == "INVTYPE_TRINKET" then
        local trinketUpgradeCostOverride = trinketUpgradeCostOverrides[itemId];
        if trinketUpgradeCostOverride ~= nil then
            upgradeCost = trinketUpgradeCostOverride
        end
    end

    for i = 1, #bonusIds do
        private.Debug("Checking Conquest bonus IDs for", bonusIds[i]);

        local bonusInfo = conquestBonusIds[bonusIds[i]]
        if bonusInfo ~= nil then
            private.Debug(bonusIds[i], "matched a Conquest bonus ID");
            HandleConquest(tooltip, upgradeCost, i, bonusInfo)
            return true
        end
    end

    private.Debug(itemId, "did not match a Conquest bonus ID");
    return false
end

table.insert(private.upgradeHandlers, CheckConquestBonusIds)
