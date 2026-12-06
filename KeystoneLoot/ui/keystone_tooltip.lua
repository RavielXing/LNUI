local AddonName, KeystoneLoot = ...;

local Keystone = KeystoneLoot.Keystone;
local DB = KeystoneLoot.DB;
local L = KeystoneLoot.L;

local function OnTooltipSetItem(Tooltip)
    
    if (Tooltip ~= GameTooltip and Tooltip ~= ItemRefTooltip) then
        return;
    end

    
    if (not DB:Get("settings.keystoneTooltip")) then
        return;
    end

    
    local _, itemLink = Tooltip:GetItem();
    if (not itemLink) then
        return;
    end

    
    
    local keystoneLevel = tonumber(itemLink:match("keystone:%d+:%d+:(%d+)"));

    
    if (not keystoneLevel) then
        keystoneLevel = tonumber(itemLink:match("item:180653:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:%d*:(%d+)"));
    end

    if (not keystoneLevel) then
        return;
    end

    
    local rewards = Keystone:GetRewards(keystoneLevel);
    if (not rewards) then
        return;
    end

    
    Tooltip:AddLine(" ");
    Tooltip:AddLine("|cff9d5db8KeystoneLoot|r");
    Tooltip:AddDoubleLine(
        LOOT,
        rewards.endOfRun.level .. " (" .. rewards.endOfRun.rank .. ")",
        1, 1, 1,
        1, 1, 1
    );
    Tooltip:AddDoubleLine(
        L["Great Vault"],
        rewards.greatVault.level .. " (" .. rewards.greatVault.rank .. ")",
        1, 1, 1,
        1, 1, 1
    );
    Tooltip:Show();
end


TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnTooltipSetItem);
