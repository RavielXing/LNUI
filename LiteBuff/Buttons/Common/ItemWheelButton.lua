------------------------------------------------------------
-- ItemWheelButton.lua
-- 滚轮切换物品的按钮核心：可用列表、按物品ID记选择、滚轮、计数、tooltip、扫描分发
-- 每项有一个主物品，可带一个备选物品(食物的丰盛版)：
-- 主备有一个有货就算可用；左键和图标优先主物品，右键优先备选
------------------------------------------------------------



local GetItemInfo = GetItemInfo or C_Item.GetItemInfo

local _, addon = ...
local L = addon.L

local InCombatLockdown = InCombatLockdown
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetItemName = C_Item and C_Item.GetItemNameByID or GetItemInfo
local GetItemIcon = C_Item and C_Item.GetItemIconByID or GetItemInfo

local function noop() end

local function GetCount(counts, id)
    if counts then
        return counts[id] or 0
    end
    return GetItemCount(id) or 0
end

-- 物品名字现取: 登录时物品数据可能还没到, 取到nil就先用item:ID顶着
local function ItemName(id)
    local name = GetItemName and GetItemName(id)
    if not name and GetItemInfo then
        name = GetItemInfo(id)
    end
    return name or ("item:" .. id)
end

local function CurrentItem(btn)
    local list = btn.availableItems
    return list and list[btn.index] or nil
end

local function IndexOfItem(list, itemID)
    for i, item in ipairs(list) do
        if item.main == itemID then
            return i
        end
    end
end

local function RefreshAvailable(btn, counts)
    if counts then
        btn._lastCounts = counts
    end
    local newList = {}
    for _, item in ipairs(btn.wheelItems) do
        item.hasMain = GetCount(counts, item.main) > 0
        item.hasAlt = item.alt and GetCount(counts, item.alt) > 0 or false
        if item.hasMain or item.hasAlt then
            tinsert(newList, item)
        end
    end
    btn.availableItems = newList
    if #newList == 0 then
        btn:Hide()
        return false
    end

    -- 用户选过就按物品ID找回位置: 背包里多了/少了别的物品, 序号会挪, 选择不能跟着跑
    -- 选的那项暂时没了先显示第1项, 记录不动, 补货后自动回到它
    local selected = btn.selectedId and IndexOfItem(newList, btn.selectedId)
    if selected then
        btn.index = selected
    elseif btn.selectedId or not btn.index or btn.index > #newList then
        btn.index = 1
    end

    if not btn:IsShown() then
        btn:Show()
    end
    return true
end

local function UpdateCountText(btn, count)
    if not btn.icon.countText then
        btn.icon.countText = btn.icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        btn.icon.countText:SetPoint("BOTTOMRIGHT", btn.icon, "BOTTOMRIGHT", -1, 1)
        btn.icon.countText:SetJustifyH("RIGHT")
        btn.icon.countText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
        btn.icon.countText:SetTextColor(0, 1, 0, 1)
    end
    if count and count > 0 then
        btn.icon.countText:SetText(count)
        btn.icon.countText:Show()
    else
        btn.icon.countText:Hide()
    end
end

local function UpdateCurrentItem(btn)
    local item = CurrentItem(btn)
    if not item then
        return
    end

    -- 左键和图标: 主物品优先; 右键: 备选优先
    local leftId = item.hasMain and item.main or item.alt
    local rightId = item.hasAlt and item.alt or item.main

    local icon = GetItemIcon and GetItemIcon(leftId)
    if icon then
        btn.icon:SetIcon(icon)
    end

    if not InCombatLockdown() then
        btn:SetAttribute("type", "item")
        btn:SetAttribute("item", "item:" .. leftId)
        if btn.wheel.dual then
            btn:SetAttribute("type2", "item")
            btn:SetAttribute("item2", "item:" .. rightId)
        end
    end

    btn.currentName = ItemName(leftId)
    -- 记下已经落到按钮上的这一项, 悬停重取名字只认它
    btn._shownEntry, btn._shownLeft, btn._shownRight = item.entry, leftId, rightId

    if btn.wheel.OnUpdate then
        btn.wheel.OnUpdate(btn, item.entry, leftId, rightId)
    end

    local count
    if btn._lastCounts then
        count = btn._lastCounts[leftId] or 0
    else
        count = GetItemCount(leftId) or 0
    end
    UpdateCountText(btn, count)

    btn:UpdateTooltip()
end

local function CycleButton(btn, delta)
    local list = btn.availableItems
    if not list or #list <= 1 then
        return
    end
    btn.index = btn.index - delta
    if btn.index < 1 then
        btn.index = #list
    elseif btn.index > #list then
        btn.index = 1
    end
    -- 记主物品ID(食物即使当前只有丰盛也记普通版): 存进当前专精那份, 重登/切回专精时找回
    btn.selectedId = list[btn.index].main
    addon:SaveData("specdb", btn.key, btn.selectedId)
    UpdateCurrentItem(btn)
end

-- 悬停时重取一次名字: 登录时没缓存到的物品, 等数据到了不用滚轮也能显示
-- 只重取按钮上正显示的那一项; 不按index重算, 战斗中index可能已变而属性要等脱战才落地
local function RefreshNames(btn)
    local leftId = btn._shownLeft
    if not leftId then
        return
    end
    btn.currentName = ItemName(leftId)
    if btn.wheel.OnUpdate then
        btn.wheel.OnUpdate(btn, btn._shownEntry, leftId, btn._shownRight)
    end
end

local createdButtons = {}
local itemEventFrame = CreateFrame("Frame")
itemEventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemEventFrame:SetScript("OnEvent", function(self, event, id)
    for _, btn in ipairs(createdButtons) do
        local item = CurrentItem(btn)
        if item and (item.main == id or item.alt == id) then
            UpdateCurrentItem(btn)
        end
    end
end)

local function Button_OnMouseWheel(self, delta)
    if InCombatLockdown() then
        return
    end
    CycleButton(self, delta)
end

local function Button_OnTooltipText(self, tooltip)
    RefreshNames(self)
    if self.currentName then
        tooltip:AddLine(self.currentName, 1, 1, 1, 1)
    end
    self.wheel.OnClickTooltip(self, tooltip)
    tooltip:AddLine(L["mouse wheel choose"] .. self.title, 1, 1, 1, 1)
    if self.wheel.OnTooltip then
        self.wheel.OnTooltip(self, tooltip)
    end
end

-- 登录/切专精时把这个专精记的选择装回来; 战斗中只记下, 等脱战后的背包扫描回调去落地
local function Button_OnTalentSwitch(self)
    local saved = addon:LoadData("specdb", self.key)
    self.selectedId = type(saved) == "number" and saved or nil
    if not self.selectedId then
        -- 这个专精没选过: 回到第1项, 跟滚轮技能按钮没记录时一样
        self.index = 1
    end
    if InCombatLockdown() then
        return
    end
    if RefreshAvailable(self, self._lastCounts) then
        UpdateCurrentItem(self)
    end
end

local function Button_OnEnable(self)
    if InCombatLockdown() then
        return
    end
    local scan = addon.ConsumableScan
    if scan then
        if next(scan.counts) then
            RefreshAvailable(self, scan.counts)
            UpdateCurrentItem(self)
        end
        scan:RequestScan()
    else
        RefreshAvailable(self)
        UpdateCurrentItem(self)
    end
end

-- cfg:
-- entries:全部条目, 顺序就是滚轮顺序
-- Ids(entry):返回主物品ID, 备选物品ID(没有就不返回)
-- dual:右键也绑物品(type2/item2)
-- OnUpdate(btn, entry, leftId, rightId):可选, 当前物品换了以后画各自的标记
--   OnClickTooltip(btn, tooltip)           名字行之后、滚轮行之前的点击说明
--   OnTooltip(btn, tooltip)                可选: 滚轮行之后追加
function addon.CreateItemWheelButton(key, title, cfg)
    local btn
    if cfg.dual then
        btn = addon:CreateActionButton(key, title, nil, nil, "DUAL", "ITEM")
    else
        btn = addon:CreateActionButton(key, title, nil, nil, "ITEM")
    end
    if not btn then
        return nil
    end

    btn.wheel = cfg
    btn.wheelItems = {}
    for i, entry in ipairs(cfg.entries) do
        local main, alt = cfg.Ids(entry)
        btn.wheelItems[i] = { entry = entry, main = main, alt = alt }
    end
    btn.availableItems = {}
    btn.index = 1

    if cfg.dual then
        btn:SetFlyProtect("type", "item", "type2", "item")
        btn:SetAttribute("type", "item")
        btn:SetAttribute("type2", "item")
    else
        btn:SetFlyProtect("type", "item")
        btn:SetAttribute("type", "item")
    end

    btn:SetScript("OnMouseWheel", Button_OnMouseWheel)

    -- 默认的左/右键行按技能名写, 物品按钮的点击说明由OnClickTooltip给
    btn.OnTooltipLeftText = noop
    if cfg.dual then
        btn.OnTooltipRightText = noop
    end
    btn.OnTooltipText = Button_OnTooltipText
    btn.OnTalentSwitch = Button_OnTalentSwitch
    btn.OnEnable = Button_OnEnable

    -- 请求物品信息
    for _, item in ipairs(btn.wheelItems) do
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(item.main)
            if item.alt then
                C_Item.RequestLoadItemDataByID(item.alt)
            end
        end
    end

    -- 注册到公共扫描器
    local scan = addon.ConsumableScan
    if scan then
        local ids = {}
        for _, item in ipairs(btn.wheelItems) do
            tinsert(ids, item.main)
            if item.alt then
                tinsert(ids, item.alt)
            end
        end
        scan:AddItems(ids)
        scan:AddCallback(function(counts)
            if not btn or btn:GetAttribute("disabled") then
                return
            end
            if RefreshAvailable(btn, counts) then
                if not CurrentItem(btn) then
                    btn.index = 1
                end
                UpdateCurrentItem(btn)
            end
        end)
    end

    -- 初始直接检查一次，避免等待扫描器首个周期
    RefreshAvailable(btn)
    UpdateCurrentItem(btn)
    tinsert(createdButtons, btn)
    return btn
end
