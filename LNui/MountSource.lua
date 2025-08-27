--------------------------------------------------------------
--【坐骑来源优化版】--基于https://nga.178.com/read.php?tid=34295220
--------------------------------------------------------------
local MountsData = {}

-- 安全获取坐骑信息函数
local function SafeGetMountInfoByID(mountID)
    local success, creatureName, spellId, icon, active, summonable, source, isFavorite, isFactionSpecific, faction, hideOnChar, isCollected = pcall(C_MountJournal.GetMountInfoByID, mountID)
    return success and spellId and {
        creatureName = creatureName,
        spellId = spellId,
        icon = icon,
        active = active,
        summonable = summonable,
        source = source,
        isFavorite = isFavorite,
        isFactionSpecific = isFactionSpecific,
        faction = faction,
        hideOnChar = hideOnChar,
        isCollected = isCollected,
        mountID = mountID
    } or nil
end

-- 安全获取额外坐骑信息函数
local function SafeGetMountInfoExtraByID(mountID)
    local success, creatureDisplayID, descriptionText, sourceText, isSelfMount = pcall(C_MountJournal.GetMountInfoExtraByID, mountID)
    return success and {
        creatureDisplayID = creatureDisplayID,
        descriptionText = descriptionText,
        sourceText = sourceText,
        isSelfMount = isSelfMount
    } or nil
end

-- 更新坐骑数据
local function UpdateMountsData()
    wipe(MountsData)
    
    local mountIDs = C_MountJournal.GetMountIDs()
    for _, mountID in ipairs(mountIDs) do
        local mountInfo = SafeGetMountInfoByID(mountID)
        if mountInfo and mountInfo.spellId then
            MountsData[mountInfo.spellId] = {
                mountID = mountInfo.mountID,
                isCollected = mountInfo.isCollected,
                source = mountInfo.source
            }
        end
    end
end

-- 显示坐骑信息
local function ShowMountInfo(spellId)
    if not spellId or InCombatLockdown() then return end
    
    local mountData = MountsData[spellId]
    if not mountData then return end
    
    local extraInfo = SafeGetMountInfoExtraByID(mountData.mountID)
    if not extraInfo then return end
    
    local collectedText = mountData.isCollected and "(已收集)" or "(未收集)"
    local r, g, b = mountData.isCollected and 0 or 1, mountData.isCollected and 1 or 0, 0
    GameTooltip:AddDoubleLine("坐骑来源：", collectedText, 1, 1, 1, r, g, b)
    
    if extraInfo.sourceText and extraInfo.sourceText ~= "" then
        GameTooltip:AddLine(extraInfo.sourceText, 1, 1, 1)
    else
        GameTooltip:AddLine("未知来源", 0.5, 0.5, 0.5)
    end
    
    GameTooltip:Show()
end

-- 钩子函数：处理单位光环信息
local function HookMountBuffInfo(tooltip, unit, index, filter)
    if InCombatLockdown() then return end
    if not UnitIsPlayer(unit) and not UnitPlayerControlled(unit) then return end
    
    local auraData = C_UnitAuras.GetAuraDataByIndex(unit, index, filter)
    if auraData and auraData.spellId then
        ShowMountInfo(auraData.spellId)
    end
end

-- 钩子函数：通过光环实例ID处理单位光环信息
local function HookMountBuffInfoForTarget(tooltip, unit, auraInstanceID)
    if InCombatLockdown() then return end
    if not UnitIsPlayer(unit) and not UnitPlayerControlled(unit) then return end
    
    local auraData = C_UnitAuras.GetAuraDataByAuraInstanceID(unit, auraInstanceID)
    if auraData and auraData.spellId then
        ShowMountInfo(auraData.spellId)
    end
end

-- 设置钩子
local function SetupHooks()
    hooksecurefunc(GameTooltip, "SetUnitAura", HookMountBuffInfo)
    hooksecurefunc(GameTooltip, "SetUnitBuff", HookMountBuffInfo)
    hooksecurefunc(GameTooltip, "SetUnitBuffByAuraInstanceID", HookMountBuffInfoForTarget)
end

-- 事件处理
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("COMPANION_UPDATE")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        UpdateMountsData()
        SetupHooks()
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    elseif event == "COMPANION_UPDATE" then
        local companionType = ...
        if companionType == "MOUNT" then
            C_Timer.After(1, UpdateMountsData) -- 延迟1秒更新，避免频繁调用
        end
    end
end)