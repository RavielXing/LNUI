-- 作者: CN2714,https://www.curseforge.com/wow/addons/keystoneloot-allraids

local AddonName, _ = ...;

local strAllRaids = "All Current Season Raids";

local locale = GetLocale();
if locale == "zhCN" then
    strAllRaids = "本赛季所有团队副本";
elseif locale == "zhTW" then
    strAllRaids = "本賽季所有團隊副本";
end
strAllRaids = "|cFFFAFF3B"..strAllRaids.."|r"

local RaidDropdownMixin = _G.KeystoneLootRaidDropdownMixin;
if not RaidDropdownMixin then
    -- KeystoneLoot 未加载，直接退出
    return;
end

local OriginalInit = RaidDropdownMixin.Init;

function RaidDropdownMixin:Init(raids)
    if not raids or #raids == 0 then
        if OriginalInit then
            OriginalInit(self, raids);
        end
        return;
    end

    -- 构造“全部”虚拟副本对象，按自定义顺序排列Boss
    local allRaids = {
        journalInstanceId = 0,
        bossList = {},
        isAll = true,
    };

    -- 定义优先显示的团队ID列表（按顺序）
    local priorityInstanceIds = { 1314 }; -- 可将需要前置的ID按顺序列出

    -- 建立instanceId到raid的映射
    local raidMap = {};
    for _, raid in ipairs(raids) do
        raidMap[raid.journalInstanceId] = raid;
    end

    local processed = {};

    -- 先插入优先团队的Boss
    for _, instanceId in ipairs(priorityInstanceIds) do
        local raid = raidMap[instanceId];
        if raid then
            for _, boss in ipairs(raid.bossList) do
                table.insert(allRaids.bossList, boss);
            end
            processed[instanceId] = true;
        end
    end

    -- 再插入其他团队（保持原顺序）
    for _, raid in ipairs(raids) do
        if not processed[raid.journalInstanceId] then
            for _, boss in ipairs(raid.bossList) do
                table.insert(allRaids.bossList, boss);
            end
        end
    end

    -- 初始化选中索引：默认选中第一个真实副本（索引1）
    self.selectedIndex = 1;
    local firstRaid = raids[1];
    local firstName = EJ_GetInstanceInfo(firstRaid.journalInstanceId);
    self:SetText(firstName);

    self:Enable();

    local function IsSelected(menuIndex)
        return self.selectedIndex == menuIndex;
    end

    local function SetSelected(menuIndex)
        self.selectedIndex = menuIndex;
        if menuIndex == 0 then
            self:SetText(strAllRaids);
            self:GetParent():SetRaid(allRaids);
        else
            local raid = raids[menuIndex];
            local raidName = EJ_GetInstanceInfo(raid.journalInstanceId);
            self:SetText(raidName);
            self:GetParent():SetRaid(raid);
        end
    end

    self:SetupMenu(function(dropdown, rootDescription)
        rootDescription:SetTag("MENU_KEYSTONELOOT_RAID");
        rootDescription:CreateRadio(strAllRaids, IsSelected, SetSelected, 0);
        for index, raid in ipairs(raids) do
            local raidName = EJ_GetInstanceInfo(raid.journalInstanceId);
            rootDescription:CreateRadio(raidName, IsSelected, SetSelected, index);
        end
    end);
end