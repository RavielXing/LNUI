local AddOnFolderName = ... 
local private = select(2, ...)

local L = LibStub("AceLocale-3.0"):GetLocale(AddOnFolderName)

private.currencyIds["Honor"] = 1792
private.currencyIndexes[private.currencyIds.Honor] = true

private.Preferences.DefaultValues.profile.DisabledIntegrations.Honor = false;
private.Preferences.DisabledIntegrations.Honor = {
    type = "toggle",
    name = L["HONOR_UPGRADES"],
    order = 130,
    width = "double",
}


local honorBonusIds = {
    [9421] = { itemLevel = 366, upgradeLevel = 1, maxUpgradeLevel = 5},
    [9422] = { itemLevel = 372, upgradeLevel = 2, maxUpgradeLevel = 5},
    [9423] = { itemLevel = 379, upgradeLevel = 3, maxUpgradeLevel = 5},
    [9424] = { itemLevel = 385, upgradeLevel = 4, maxUpgradeLevel = 5},
    [9425] = { itemLevel = 392, upgradeLevel = 5, maxUpgradeLevel = 5},
}

local itemExtendedCosts = {
    [7623] = 700,
    [7624] = 550,
    [7625] = 425,
    [7626] = 375,
    [7627] = 700,
    [7628] = 1425,
    [7629] = 1050,
    [7630] = 1425,
}

local itemUpgradeCosts = {

    ["INVTYPE_HEAD"] = itemExtendedCosts[7623],
    ["INVTYPE_CHEST"] = itemExtendedCosts[7623],
    ["INVTYPE_LEGS"] = itemExtendedCosts[7623],
    ["INVTYPE_ROBE"] = itemExtendedCosts[7623],

    ["INVTYPE_SHOULDER"] = itemExtendedCosts[7624],
    ["INVTYPE_WAIST"] = itemExtendedCosts[7624],
    ["INVTYPE_FEET"] = itemExtendedCosts[7624],
    ["INVTYPE_HAND"] = itemExtendedCosts[7624],
    ["INVTYPE_TRINKET"] = itemExtendedCosts[7624],

    ["INVTYPE_NECK"] = itemExtendedCosts[7625],
    ["INVTYPE_WRIST"] = itemExtendedCosts[7625],
    ["INVTYPE_FINGER"] = itemExtendedCosts[7625],
    ["INVTYPE_CLOAK"] = itemExtendedCosts[7625],

    ["INVTYPE_HOLDABLE"] = itemExtendedCosts[7626],
    ["INVTYPE_SHIELD"] = itemExtendedCosts[7626],

    ["INVTYPE_WEAPON"] = itemExtendedCosts[7627],

    ["INVTYPE_RANGED"] = itemExtendedCosts[7628],
    ["INVTYPE_2HWEAPON"] = itemExtendedCosts[7628],
    ["INVTYPE_RANGEDRIGHT"] = itemExtendedCosts[7628],
}

local itemUpgradeCostOverrides = {
    ["INVTYPE_2HWEAPON"] = itemExtendedCosts[7630],

    ["INVTYPE_WEAPON"] = itemExtendedCosts[7629],
    ["INVTYPE_RANGEDRIGHT"] = itemExtendedCosts[7629],
}

local trinketUpgradeCostOverrides = {
    [205779] = itemExtendedCosts[7625],
    [205782] = itemExtendedCosts[7625],
}

local function ParseUpgradeCost(upgradeCost)
    local lines = {}

    local currencyInfo = private.currencyInfo[private.currencyIds.Honor];
    if currencyInfo == nil then
        private.Debug(private.currencyIds.Honor, "was not found in currency info table when parsing Honor upgrade costs");
        return lines
    end

    local icon = currencyInfo.iconFileID and CreateTextureMarkup(currencyInfo.iconFileID, 64, 64, 0, 0, 0.1, 0.9, 0.1, 0.9) or ""

    local itemCount = currencyInfo.quantity;
    local requiredColor = itemCount >= upgradeCost and GREEN_FONT_COLOR or ERROR_COLOR;
    local heldColor = (currencyInfo.maxQuantity and currencyInfo.quantity == currencyInfo.maxQuantity) and ERROR_COLOR or WHITE_FONT_COLOR

    if not private.DB.profile.CompactTooltips then
        local costLine = requiredColor:WrapTextInColorCode(BreakUpLargeNumbers(upgradeCost)) .. " / " .. heldColor:WrapTextInColorCode(BreakUpLargeNumbers(currencyInfo.quantity))

        table.insert(lines, {
            left = icon .. " " .. ColorManager.GetFormattedStringForItemQuality(currencyInfo.name, Enum.ItemQuality.Rare),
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

local function HandleHonor(tooltip, upgradeCost, bonusId, bonusInfo)
    if not bonusId or not bonusInfo then
        private.Debug(bonusId, "or Honor bonus info table was not found");
        return
    end

    local nextUpgradeCost = 0

    local nextUpgrade = nil

    local maxUpgrade = nil

    local totalUpgradeCost = 0

    local currencyInfo = private.currencyInfo[private.currencyIds.Honor];

    for _, upgradeInfo in pairs(honorBonusIds) do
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
        private.Debug("No next Honor upgrade cost could be found for provided item");
    end
end

local function CheckHonorBonusIds(tooltip, itemId, itemLink, currentUpgrade, maxUpgrade, bonusIds)
    if private.DB.profile.DisabledIntegrations.Honor then
        private.Debug("Honor integration is disabled");

        return false
    end

    local equipLoc = select(9, C_Item.GetItemInfo(itemLink))

    local upgradeCost = itemUpgradeCosts[equipLoc]
    if not upgradeCost then
        private.Debug(equipLoc, "was not found in the Honor upgrade cost table");
        return false
    end

    local upgradeCostOverride = itemUpgradeCostOverrides[equipLoc];
    if upgradeCostOverride then
        local stats = C_Item.GetItemStats(itemLink)
        if not stats then
            private.Debug("Could not extract Honor item stats from", itemLink);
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
        private.Debug("Checking Honor bonus IDs for", bonusIds[i]);

        local bonusInfo = honorBonusIds[bonusIds[i]]
        if bonusInfo ~= nil then
            private.Debug(bonusIds[i], "matched an Honor bonus ID");
            HandleHonor(tooltip, upgradeCost, i, bonusInfo)
            return true
        end
    end

    private.Debug(itemId, "did not match an Honor bonus ID");
    return false
end

table.insert(private.upgradeHandlers, CheckHonorBonusIds)
