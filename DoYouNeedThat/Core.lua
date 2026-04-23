local AddonName, AddOn = ...

local print, gsub, sfind = print, string.gsub, string.find
local GetItemInfo, IsEquippableItem = C_Item.GetItemInfo, C_Item.IsEquippableItem
local GetInventoryItemLink, UnitClass = GetInventoryItemLink, UnitClass
local SendChatMessage, UIParent = SendChatMessage, UIParent
local select, IsInGroup, GetItemInfoInstant = select, IsInGroup, C_Item.GetItemInfoInstant
local UnitGUID, IsInRaid, GetNumGroupMembers, GetInstanceInfo = UnitGUID, IsInRaid, GetNumGroupMembers, GetInstanceInfo
local C_Timer, InCombatLockdown, time = C_Timer, InCombatLockdown, time
local UnitIsConnected, CanInspect, UnitName = UnitIsConnected, CanInspect, UnitName
local WEAPON, ARMOR, RAID_CLASS_COLORS = _G['WEAPON'], _G['ARMOR'], RAID_CLASS_COLORS
local CreateFrame, GetDetailedItemLevelInfo = CreateFrame, C_Item.GetDetailedItemLevelInfo
local AUCTION_CATEGORY_ARMOR = _G['AUCTION_CATEGORY_ARMOR']
local CanIMogIt = _G['CanIMogIt'] or false

local L = AddOn.L
local LibInspect = LibStub("LibInspect")
LibInspect:SetRescan(14)
local _, playerClass, playerClassId = UnitClass("player")
local icon = LibStub("LibDBIcon-1.0")
local LDB = LibStub("LibDataBroker-1.1"):NewDataObject("DoYouNeedThat", {
    type = "data source",
    text = "DoYouNeedThat",
    icon = "Interface\\Icons\\inv_misc_bag_17",
    OnClick = function(_, buttonPressed)
        if buttonPressed == "RightButton" then
            if (Settings ~= nil) then
                -- wow10
                local settingsCategoryID = _G['DYNT_Options'].categoryID
                Settings.OpenToCategory(settingsCategoryID)
            else
                InterfaceOptionsFrame_OpenToCategory("DoYouNeedThat")
            end
        else
            AddOn:ToggleWindow()
        end
    end,
    OnTooltipShow = function(tooltip)
        if not tooltip or not tooltip.AddLine then return end
        tooltip:AddLine("你要这装备吗")  --lnui
        tooltip:AddLine(L["MINIMAP_ICON_TOOLTIP1"])
        tooltip:AddLine(L["MINIMAP_ICON_TOOLTIP2"])
    end,
})

AddOn.EventFrame = CreateFrame("Frame", nil, UIParent)
AddOn.db = {}
AddOn.Entries = {}
AddOn.RaidMembers = {}
AddOn.Config = {}
AddOn.inspectCount = 1
AddOn.instanceType = 'none'
AddOn.eventsLoaded = false

function AddOn.Print(msg)
    print("[|cff3399FFDYNT|r] " .. msg)
end

function AddOn.Debug(msg)
    if AddOn.Config.debug then AddOn.Print(msg) end
end

function AddOn:checkInGroupOrRaid()
    return (IsInGroup() or IsInRaid()) and true or false
end

-- 辅助函数：检查值是否为 Secret String（魔兽世界12.0+ 的安全机制）
-- 在副本战斗中，某些系统消息会被标记为 Secret String，无法被插件处理
local function IsSecretString(value)
    -- 使用 Blizzard 提供的 SecretUtil API（如果可用）
    if SecretUtil and SecretUtil.IsSecretValue then
        return SecretUtil.IsSecretValue(value)
    end
    
    -- 备选方案：尝试进行字符串操作，如果失败则说明是 Secret String
    -- 但这种方式会触发错误，所以优先使用上面的 API
    local success = pcall(function()
        local _ = tostring(value) .. ""
        local _ = string.match(tostring(value), "test")
    end)
    return not success
end

function AddOn:kirriGetLinkDebug(message)
    local LOOT_ITEM_PATTERN = _G['LOOT_ITEM_SELF']:gsub("%%s", "(.+)")
    
    -- 防御性检查：如果是 Secret String，直接返回 nil
    if IsSecretString(message) then
        return nil
    end
    
    -- 确保转换为普通字符串（非 Secret String 情况下 tostring 是安全的）
    message = tostring(message)
    local link = string.match(message, LOOT_ITEM_PATTERN)

    if not link then
        return
    end

    return link
end

function AddOn:getItemLinkFromChat(message)
    self.Debug("getItemLinkFromChat")
    
    -- 防御性检查：如果是 Secret String，直接返回 nil
    -- 在副本战斗中，CHAT_MSG_LOOT 事件有时会携带受保护的字符串
    if IsSecretString(message) then
        self.Debug("Secret String detected, skipping")
        return nil
    end
    
    -- 确保转换为普通字符串
    message = tostring(message)
    
    local LOOT_ITEM_PATTERN = _G['LOOT_ITEM']:gsub("%%s", "(.+)")
    local LOOT_ITEM_PUSHED_PATTERN = _G['LOOT_ITEM_PUSHED']:gsub("%%s", "(.+)")
    local LOOT_ITEM_MULTIPLE_PATTERN = _G['LOOT_ITEM_MULTIPLE']:gsub("%%s", "(.+)")
    local LOOT_ITEM_PUSHED_MULTIPLE_PATTERN = _G['LOOT_ITEM_PUSHED_MULTIPLE']:gsub("%%s", "(.+)")

    local _, link = string.match(message, LOOT_ITEM_MULTIPLE_PATTERN)

    if not link then
        _, link = string.match(message, LOOT_ITEM_PUSHED_MULTIPLE_PATTERN)

        if not link then
            _, link = string.match(message, LOOT_ITEM_PATTERN)

            if not link then
                _, link = string.match(message, LOOT_ITEM_PUSHED_PATTERN)

                if not link then
                    return
                end
            end
        end
    end

    return link
end

function AddOn:getItemID(itemLink)
    return tonumber(itemLink:match("item:(%d+)"))
end

function AddOn:getPetID(itemLink)
    return tonumber(itemLink:match("battlepet:(%d+)"))
end

function AddOn:CHAT_MSG_LOOT(...)
    self.Debug("CHAT_MSG_LOOT")
    local message, _, _, _, looter = ...
    
    -- 防御性检查：如果 message 是 Secret String，直接返回
    -- 这是魔兽世界12.0+ 在副本战斗中的安全机制
    if IsSecretString(message) then
        self.Debug("CHAT_MSG_LOOT: Secret String detected, skipping")
        return
    end
    
    local messageItemLink = self:getItemLinkFromChat(message)

    if not messageItemLink then
        self.Debug("getItemLinkFromChat: false")
        return
    end

    if string.find(messageItemLink, "battlepet:") then
        return AddOn:checkOther(messageItemLink, looter)
    end

    local item = Item:CreateFromItemLink(messageItemLink)
    item:ContinueOnItemLoad(function()
        local itemLink = item:GetItemLink()
        local itemLevel = item:GetCurrentItemLevel()
        local _, _, rarity, _, _, type, _, _, equipLoc, _, _, itemClass, itemSubClass = GetItemInfo(itemLink)

        if (type ~= ARMOR and type ~= AUCTION_CATEGORY_ARMOR and type ~= WEAPON) then
            self.Debug("Armor/Weapon: false")
            return AddOn:checkOther(itemLink, looter)
        end

        local check, mog = self:checkAddItem(itemLink, rarity, equipLoc, itemClass, itemSubClass, itemLevel)

        if not check then
            self.Debug("checkAddItem: false")
            return
        end

        AddOn:addItem(itemLink, looter, itemLevel, mog)
    end)
end

function AddOn:checkOther(itemLink, looter)
    self.Debug("checkOther")

    if self.db.config.checkMounts and AddOn:isItemMount(itemLink) then
        self.Debug("isItemMount: true")

        if not AddOn:playerKnowsMount(itemLink) then
            self.Debug("playerKnowsMount: false")
            return AddOn:addItem(itemLink, looter, 9999, '')
        end

        self.Debug("playerKnowsMount: true")
        return
    end

    if self.db.config.checkToys and AddOn:isItemToy(itemLink) then
        self.Debug("isItemToy: true")

        if not AddOn:playerKnowsToy(itemLink) then
            self.Debug("playerKnowsToy: false")
            return AddOn:addItem(itemLink, looter, 8888, '')
        end

        self.Debug("playerKnowsToy: true")
        return
    end

    if self.db.config.checkPets and AddOn:isItemPet(itemLink) then
        self.Debug("isItemPet: true")

        if not AddOn:playerKnowsPet(itemLink) then
            self.Debug("playerKnowsPet: false")
            return AddOn:addItem(itemLink, looter, 7777, '')
        end

        self.Debug("playerKnowsPet: true")
        return
    end

    if CanIMogIt and AddOn:isCosmetic(itemLink) then
        self.Debug("isCosmetic: true")

        if not CanIMogIt:PlayerKnowsTransmog(itemLink) then
            self.Debug("playerKnowsCosmetic: false")
            return AddOn:addItem(itemLink, looter, 6666, '')
        end

        self.Debug("playerKnowsCosmetic: true")
        return
    end
end

function AddOn:addItem(itemLink, looter, itemLevel, mog)
    self.Debug("addItem")

    if not sfind(looter, '-') then
        looter = self.Utils.GetUnitNameWithRealm(looter)
    end

    local t = { itemLink, looter, itemLevel, mog }

    self:AddItemToLootTable(t)
end

function AddOn:isItemMount(itemLink)
    local itemID = AddOn:getItemID(itemLink)

    if itemID == nil then
        return false
    end

    if C_MountJournal.GetMountFromItem(itemID) then
        return true
    end

    return false
end

function AddOn:playerKnowsMount(itemLink)
    local itemID = AddOn:getItemID(itemLink)

    if itemID == nil then
        return false
    end

    local mountID = C_MountJournal.GetMountFromItem(itemID)

    if mountID == nil then
        return false
    end

    return select(11, C_MountJournal.GetMountInfoByID(mountID))
end

function AddOn:isItemToy(itemLink)
    local itemID = AddOn:getItemID(itemLink)

    if itemID == nil then
        return false
    end

    if C_ToyBox.GetToyInfo(itemID) then
        return true
    end

    return false
end

function AddOn:playerKnowsToy(itemLink)
    local itemID = AddOn:getItemID(itemLink)

    if itemID == nil then
        return false
    end

    return PlayerHasToy(itemID)
end

function AddOn:isItemPet(itemLink)
    local itemID = AddOn:getItemID(itemLink)

    if itemID == nil then
        if string.find(itemLink, "battlepet:") then
            return true
        end

        return false
    end

    if C_PetJournal.GetPetInfoByItemID(itemID) then
        return true
    end

    return false
end

function AddOn:playerKnowsPet(itemLink)
    local speciesID = nil

    local itemID = AddOn:getItemID(itemLink)

    if itemID ~= nil then
        speciesID = select(13, C_PetJournal.GetPetInfoByItemID(itemID))
    else
        _, _, speciesID = string.find(itemLink, "battlepet:(%d+)")

        if speciesID ~= nil then
            speciesID = tonumber(speciesID)
        end
    end

    if speciesID == nil then
        return false
    end

    return C_PetJournal.GetNumCollectedInfo(speciesID) > 0
end

function AddOn:isCosmetic(itemLink)
    local itemSubClass = select(3, C_Item.GetItemInfoInstant(itemLink))

    if itemSubClass == nil then
        return false
    end

    return select(1, C_Item.GetItemSubClassInfo(4, 5)) == itemSubClass
end

function AddOn:checkAddItem(itemLink, rarity, equipLoc, itemClass, itemSubClass, iLvl)
    local checkmog, mog = self:checkAddItemTransmog(itemLink)

    if checkmog then
        self.Debug("checkAddItemTransmog: true")
        return true, mog
    end

    if not IsEquippableItem(itemLink) then
        self.Debug("IsEquippableItem: false")
        return false, mog
    end

    if rarity == 5 or rarity < 3 then
        self.Debug("rarity == 5 or rarity < 3: false")
        return false, mog
    end

    if not self:IsEquippableForClass(itemClass, itemSubClass, equipLoc) then
        self.Debug("IsEquippableForClass: false")
        return false, mog
    end

    if not C_Item.DoesItemContainSpec(itemLink, playerClassId) then
        self.Debug("DoesItemContainSpec: false")
        return false, mog
    end

    if not self:IsItemUpgrade(iLvl, equipLoc) then
        self.Debug("IsItemUpgrade: false")
        return false, mog
    end

    self.Debug("IsItemUpgrade: true")
    return true, mog
end

function AddOn:checkAddItemTransmog(itemLink)
    local mog = '|TInterface\\AddOns\\CanIMogIt\\Icons\\not_transmogable:0|t'

    if not self.db.config.checkTransmogable then
        self.Debug("checkTransmogable: false")
        return false, mog
    end

    local isTransmogable, isKnown, isOtherKnown, isOutdated = self:CanIMogItCheckItem(itemLink)

    if isOutdated then
        self.Debug("CanIMogIt - isOutdated: true")
        return false, mog
    end

    if not isTransmogable then
        self.Debug("CanIMogIt - isTransmogable: false")
        return false, mog
    end

    if isKnown then
        mog = '|TInterface\\AddOns\\CanIMogIt\\Icons\\known:0|t'
        self.Debug("CanIMogIt - isKnown: true")
        return false, mog
    end

    if isOtherKnown then
        mog = '|TInterface\\AddOns\\CanIMogIt\\Icons\\known_circle:0|t'
        if self.db.config.checkTransmogableSource then
            self.Debug("CanIMogIt - isOtherKnown and checkTransmogableSource: true")
            return true, mog
        end

        self.Debug("CanIMogIt - isOtherKnown: true")
        return false, mog
    end

    mog = '|TInterface\\AddOns\\CanIMogIt\\Icons\\unknown:0|t'
    return true, mog
end

function AddOn:BOSS_KILL(encounterID, encounterName)
    self.Debug("BOSS_KILL")
    self.Debug("encounterID:" .. encounterID)
    self.Debug("encounterName:" .. encounterName)
    
    if not self:checkInGroupOrRaid() then
        self.Debug("checkInGroupOrRaid: false")
        return
    end

    local _, _, difficulty = GetInstanceInfo()
    self:ClearEntries()

    if self.Config.openAfterEncounter and (difficulty ~= 8 or self:isLastBossMythicPlus(encounterID)) then
        self.lootFrame:Show()
        self.db.lootWindowOpen = true
    end
end

function AddOn:CHALLENGE_MODE_COMPLETED()
    self.Debug("CHALLENGE_MODE_COMPLETED")

    if not self:checkInGroupOrRaid() then
        self.Debug("checkInGroupOrRaid: false")
        return
    end

    self:ClearEntries()

    if self.Config.openAfterEncounter then
        self.lootFrame:Show()
        self.db.lootWindowOpen = true
    end
end

function AddOn:isLastBossMythicPlus(encounterId)
    encounterId = AddOn:getNumberOrZero(encounterId)

    for _, id in ipairs(self.Utils.MythicPlusLastBosses) do
        if AddOn:getNumberOrZero(id) == encounterId then
            return true
        end
    end
    return false
end

function AddOn:PLAYER_ENTERING_WORLD()
    local _, instanceType = GetInstanceInfo()
    AddOn.instanceType = instanceType

    self.Debug("PLAYER_ENTERING_WORLD - instanceType: " .. AddOn.instanceType)

    if self.db.config.chatShowLootFrame == "everywhere" or AddOn.instanceType ~= "none" then
        AddOn:registerEvents()
        return
    end

    AddOn:unregisterEvents()
end

function AddOn:registerEvents()
    self.Debug("registerEvents")

    if AddOn.eventsLoaded then
        return
    end

    self.EventFrame:RegisterEvent("CHAT_MSG_LOOT")
    self.EventFrame:RegisterEvent("BOSS_KILL")
    self.EventFrame:RegisterEvent("CHALLENGE_MODE_COMPLETED")

    self.InspectTimer = C_Timer.NewTicker(7, function() self.InspectGroup() end)

    AddOn.eventsLoaded = true
end

function AddOn:unregisterEvents()
    self.Debug("unregisterEvents")

    if not AddOn.eventsLoaded then
        return
    end

    self.EventFrame:UnregisterEvent("CHAT_MSG_LOOT")
    self.EventFrame:UnregisterEvent("BOSS_KILL")
    self.EventFrame:UnregisterEvent("CHALLENGE_MODE_COMPLETED")

    if self.InspectTimer then
        self.InspectTimer:Cancel()
        self.InspectTimer = nil
    end

    AddOn.eventsLoaded = false
end

function AddOn:ADDON_LOADED(addon)
    if not addon == AddonName then return end
    self.EventFrame:UnregisterEvent("ADDON_LOADED")

    if DyntDB == nil then
        DyntDB = {
            lootWindow = { "CENTER", 470, 210 },--lnui
            lootWindowOpen = false,
            config = {
                whisperMessage = L["Default Whisper Message"],
                openAfterEncounter = true,
                debug = false,
                checkTransmogable = true,
                checkTransmogableSource = true,
                checkMounts = true,
                checkToys = true,
                checkPets = true,
                chatShowLootFrame = 'disabled',
                minDelta = 0,
            },
            minimap = {
                hide = true  --lnui
            }
        }
    end

    self.db = DyntDB

    if not self.db.config.minDelta then
        self.db.config.minDelta = 0
    end

    if not self.db.config.chatShowLootFrame then
        self.db.config.chatShowLootFrame = 'disabled'
    end

    if not self.db.config.checkMounts then
        self.db.config.checkMounts = false
    end

    if not self.db.config.checkToys then
        self.db.config.checkToys = false
    end

    if not self.db.config.checkPets then
        self.db.config.checkPets = false
    end

    self.createLootFrame()

    self.lootFrame:SetPoint(self.db.lootWindow[1], self.db.lootWindow[2], self.db.lootWindow[3])
    if self.db.lootWindowOpen then self.lootFrame:Show() end

    self.Config = self.db.config

    icon:Register("DoYouNeedThat", LDB, self.db.minimap)
    if not self.db.minimap.hide then
        icon:Show("DoYouNeedThat")
    end

    self.createOptionsFrame()
end

function AddOn:recreateLootFrame()
    self.lootFrame:Hide()
    AddOn:ClearEntries()
    self.lootFrame:SetParent(nil)
    self.lootFrame:ClearAllPoints()
    self.lootFrame:UnregisterAllEvents()
    self.lootFrame:SetID(0)

    self.createLootFrame()

    self.lootFrame:SetPoint(self.db.lootWindow[1], self.db.lootWindow[2], self.db.lootWindow[3])
    if self.db.lootWindowOpen then self.lootFrame:Show() end
end

local function GetEquippedIlvlBySlotID(slotID)
    local item = GetInventoryItemLink('player', slotID)
    return item and GetDetailedItemLevelInfo(item) or 0
end

function AddOn:IsItemUpgrade(ilvl, equipLoc)
    local function overOrWithinMin(eqilvl, eq, delta)
        return eq <= eqilvl or eqilvl >= eq - delta
    end

    if ilvl ~= nil and equipLoc ~= nil and equipLoc ~= '' then
        local delta = self.Config.minDelta
        if equipLoc == 'INVTYPE_FINGER' then
            local eqIlvl1 = GetEquippedIlvlBySlotID(11)
            local eqIlvl2 = GetEquippedIlvlBySlotID(12)
            return overOrWithinMin(ilvl, eqIlvl1, delta) or overOrWithinMin(ilvl, eqIlvl2, delta)
        elseif equipLoc == 'INVTYPE_TRINKET' then
            local eqIlvl1 = GetEquippedIlvlBySlotID(13)
            local eqIlvl2 = GetEquippedIlvlBySlotID(14)
            return overOrWithinMin(ilvl, eqIlvl1, delta) or overOrWithinMin(ilvl, eqIlvl2, delta)
        elseif equipLoc == 'INVTYPE_WEAPON' or equipLoc == 'INVTYPE_HOLDABLE' or equipLoc == 'INVTYPE_WEAPONOFFHAND' or equipLoc == 'INVTYPE_SHIELD' then
            local eqIlvl1 = GetEquippedIlvlBySlotID(16)
            local eqIlvl2 = GetEquippedIlvlBySlotID(17)
            return overOrWithinMin(ilvl, eqIlvl1, delta) or overOrWithinMin(ilvl, eqIlvl2, delta)
        else
            local slotID = AddOn.Utils.GetSlotID(equipLoc)
            local eqIlvl = GetEquippedIlvlBySlotID(slotID)
            return overOrWithinMin(ilvl, eqIlvl, delta)
        end
    end
    return false
end

function AddOn:IsEquippableForClass(itemClass, itemSubClass, equipLoc)
    if equipLoc == 'INVTYPE_CLOAK' or equipLoc == 'INVTYPE_FINGER' or equipLoc == 'INVTYPE_TRINKET' or equipLoc == 'INVTYPE_NECK' or equipLoc == 'INVTYPE_WEAPON' or itemSubClass == 0 then return true end
    local classGear = self.Utils.ValidGear[playerClass]
    for i = 1, #classGear[itemClass] do
        if itemSubClass == classGear[itemClass][i] then return true end
    end

    return false
end

function AddOn:ClearEntries()
    for i = 1, #self.Entries do
        if self.Entries[i].itemLink then
            self.Entries[i]:Hide()
            self.Entries[i].itemLink = nil
            self.Entries[i].looter = nil
            self.Entries[i].guid = nil
            self.Entries[i].itemID = nil
            self.Entries[i].ilvl:SetText("0")
            self.Entries[i].itemLink = nil
            self.Entries[i].looter = nil
        end
    end
end

function AddOn:GetEntry(itemLink, looter)
    for i = 1, #self.Entries do
        if self.Entries[i].itemLink == itemLink and self.Entries[i].looter == looter then
            return self.Entries[i]
        end

        if not self.Entries[i].itemLink then
            return self.Entries[i]
        end
    end
end

function AddOn:AddItemToLootTable(t)
    self.Debug("Adding item to entries")

    AddOn:ShowLootFrameFromChat()

    local entry = self:GetEntry(t[1], t[2])
    local _, _, _, equipLoc, _, _, itemSubClass = GetItemInfoInstant(t[1])
    local character = t[2]:match("(.*)%-") or t[2]
    local classColor = RAID_CLASS_COLORS[select(2, UnitClass(character))]
    entry.itemLink = t[1]
    entry.looter = t[2]
    entry.guid = UnitGUID(character)

    self.Debug("equipLoc: " .. equipLoc)

    if self.RaidMembers[entry.guid] then
        local raidMember = self.RaidMembers[entry.guid]
        local item, item2 = nil, nil
        if equipLoc == "INVTYPE_FINGER" then
            item, item2 = raidMember.items[11] or nil, raidMember.items[12] or nil
        elseif equipLoc == "INVTYPE_TRINKET" then
            item, item2 = raidMember.items[13] or nil, raidMember.items[14] or nil
        elseif equipLoc == 'INVTYPE_WEAPON' or equipLoc == 'INVTYPE_HOLDABLE' or equipLoc == 'INVTYPE_WEAPONOFFHAND' or equipLoc == 'INVTYPE_SHIELD' then
            item, item2 = raidMember.items[16] or nil, raidMember.items[17] or nil
        else
            entry.looterEq2:Hide()
            local slotId = self.Utils.GetSlotID(equipLoc)
            item = raidMember.items[slotId] or nil
        end
        if item ~= nil then self.setItemTooltip(entry.looterEq1, item) end
        if item2 ~= nil then self.setItemTooltip(entry.looterEq2, item2) end
    end

    entry.name:SetText(character)
    entry.name:SetTextColor(classColor.r, classColor.g, classColor.b)
    self.setItemTooltip(entry.item, t[1])
    entry.ilvl:SetText(t[3])
    entry.itemID = self:getItemID(t[1])

    if self.db.config.checkTransmogable and CanIMogIt then
        entry.mog:SetText(t[4])
    end

    self:repositionFrames()

    entry.whisper:Show()
    entry:Show()
end

function AddOn:ShowLootFrameFromChat()
    self.Debug("ShowLootFrame")

    if self.db.lootWindowOpen or self.db.config.chatShowLootFrame == "disabled" then
        return
    end

    if not self:checkInGroupOrRaid() then
        self.Debug("checkInGroupOrRaid: false")
        return
    end

    if self.db.config.chatShowLootFrame == "everywhere" then
        self.lootFrame:Show()
        self.db.lootWindowOpen = true
        return
    end

    self.Debug("ShowLootFrameFromChat - instanceType: " .. AddOn.instanceType)

    if AddOn.instanceType ~= "none" then
        self.lootFrame:Show()
        self.db.lootWindowOpen = true
    end
end

function AddOn:sendWhisperToLooter(itemLink, looterName)
    local message = self.Config.whisperMessage:gsub("%[item%]", itemLink)

    SendChatMessage(message, "WHISPER", nil, looterName)
end

function AddOn.InspectPlayer(unitName)
    if not (UnitIsConnected(unitName) and CanInspect(unitName) and not InCombatLockdown()) then
        return false
    end

    local canInspect, unitFound = LibInspect:RequestData("items", unitName, false)
    if not canInspect or not unitFound then
        return false
    end

    return true
end

function AddOn.InspectGroup()
    local isInRaid = IsInRaid()
    if not isInRaid and not IsInGroup() or InCombatLockdown() then return end
    local max = GetNumGroupMembers()
    local unit = isInRaid and "raid" or "party"
    local i = AddOn.inspectCount
    local curTime = time()

    while i <= max do
        local guid = UnitGUID(unit .. i)
        if (AddOn.RaidMembers[guid] == nil or AddOn.RaidMembers[guid].maxAge <= curTime) and AddOn.InspectPlayer(unit .. i) then
            break
        end
        i = i + 1
    end

    i = i + 1
    if i > max then
        i = 1
    end
    AddOn.inspectCount = i
end

function AddOn:ToggleWindow()
    if not self.db.lootWindowOpen then
        self.lootFrame:Show()
        self.db.lootWindowOpen = true
    else
        self.lootFrame:Hide()
        self.db.lootWindowOpen = false
    end
end

function AddOn:CanIMogItCheckItem(itemLink)
    local isTransmogable, isKnownByPlayer, isOtherKnown, isOutdated = false, false, false, false

    if not CanIMogIt then
        self.Debug("CanIMogIt: false")
        return isTransmogable, isKnownByPlayer, isOtherKnown, isOutdated
    end

    isOutdated = not CanIMogIt.IsTransmogable or
        not CanIMogIt.PlayerKnowsTransmogFromItem or
        not CanIMogIt.PlayerKnowsTransmog or
        not CanIMogIt.CharacterCanLearnTransmog

    if isOutdated then
        self.Debug("CanIMogIt (isOutdated): true")
        return isTransmogable, isKnownByPlayer, isOtherKnown, isOutdated
    end

    if not CanIMogIt:IsEquippable(itemLink) then
        self.Debug("CanIMogIt (IsEquippable): false")
        return isTransmogable, isKnownByPlayer, isOtherKnown, isOutdated
    end

    if CanIMogIt:IsTransmogable(itemLink) then
        self.Debug("CanIMogIt (IsTransmogable): true")
        isTransmogable = true
        if CanIMogIt:PlayerKnowsTransmogFromItem(itemLink) then
            self.Debug("CanIMogIt (PlayerKnowsTransmogFromItem): true")
            isKnownByPlayer = true
        elseif CanIMogIt:PlayerKnowsTransmog(itemLink) then
            self.Debug("CanIMogIt (PlayerKnowsTransmog): true")
            isOtherKnown = true
        end
    end

    return isTransmogable, isKnownByPlayer, isOtherKnown, isOutdated
end

LibInspect:SetMaxAge(599)
LibInspect:AddHook(AddonName, "items", function(guid, data)
    if data then
        AddOn.RaidMembers[guid] = {
            items = data.items,
            maxAge = time() + 600
        }
    end
end)

AddOn.EventFrame:SetScript("OnEvent", function(self, event, ...)
    if AddOn[event] then AddOn[event](AddOn, ...) end
end)

AddOn.EventFrame:RegisterEvent("ADDON_LOADED")
AddOn.EventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

function AddOn:getNumber(x)
    local number = tonumber(x)
    return number and number or false
end

function AddOn:getNumberOrZero(x)
    local number = tonumber(x)
    return number and number or 0
end

local function SlashCommandHandler(msg)
    local _, _, cmd, args = sfind(msg, "%s?(%w+)%s?(.*)")
    if cmd == "clear" then
        AddOn:ClearEntries()
    elseif cmd == "test" and args ~= "" then
        local itemID = AddOn:getNumber(args)
        local item

        if itemID then
            item = Item:CreateFromItemID(itemID)
        else
            item = Item:CreateFromItemLink(args)
        end

        item:ContinueOnItemLoad(function()
            local player = UnitName("player")
            LibInspect:RequestData("items", "player", false)

            local itemLink = item:GetItemLink()
            local itemLevel = item:GetCurrentItemLevel()

            local _, mog = AddOn:checkAddItemTransmog(itemLink)
            local t = { itemLink, player, itemLevel, mog }
            AddOn:AddItemToLootTable(t)
        end)

    elseif cmd == "debug" then
        AddOn.Config.debug = not AddOn.Config.debug
        AddOn.Print("Debug mode " .. (AddOn.Config.debug and "enabled" or "disabled"))
    elseif cmd == "check" and args ~= "" then
        local itemID = AddOn:getNumber(args)
        local item
        local player = UnitName("player")
        LibInspect:RequestData("items", "player", false)

        if itemID then
            item = Item:CreateFromItemID(itemID)
        else
            if string.find(args, "battlepet:") then
                return AddOn:checkOther(args, player)
            end

            item = Item:CreateFromItemLink(args)
        end

        item:ContinueOnItemLoad(function()
            local itemLink = item:GetItemLink()
            local itemLevel = item:GetCurrentItemLevel()
            local _, _, rarity, _, _, type, _, _, equipLoc, _, _, itemClass, itemSubClass = GetItemInfo(itemLink)
            AddOn.Debug("Item type: " .. type)

            if (type ~= ARMOR and type ~= AUCTION_CATEGORY_ARMOR and type ~= WEAPON) then
                AddOn.Debug("Armor/Weapon: false")
                return AddOn:checkOther(itemLink, player)
            end

            local _, mog = AddOn:checkAddItem(itemLink, rarity, equipLoc, itemClass, itemSubClass, itemLevel)
            local t = { itemLink, player, itemLevel, mog }
            AddOn:AddItemToLootTable(t)
        end)
    else
        AddOn:ToggleWindow()
    end
end

-- 新增函数：直接打开设置界面，lnui
function AddOn:OpenSettings()
    if (Settings ~= nil) then
        -- 魔兽世界10.0+ 的设置框架
        local settingsCategoryID = _G['DYNT_Options'].categoryID
        Settings.OpenToCategory(settingsCategoryID)
    else
        -- 旧版本设置框架
        InterfaceOptionsFrame_OpenToCategory("DoYouNeedThat")
    end
end

-- 新增斜杠命令处理
SlashCmdList['DYNT_SETTINGS'] = function()
    AddOn:OpenSettings()
end
SLASH_DYNT_SETTINGS1 = '/DoYouNeedThat'
-- 新增函数：直接打开设置界面，lnui

SlashCmdList['DYNT'] = SlashCommandHandler
SLASH_DYNT1 = '/dynt'

BINDING_HEADER_DOYOUNEEDTHAT = "DoYouNeedThat"
BINDING_NAME_DYNT_TOGGLE = L["Toggle Window"]