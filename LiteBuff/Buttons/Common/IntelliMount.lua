local _, LiteBuff = ...
local L = LiteBuff.L
local mountSpellInfo = C_Spell.GetSpellInfo(150544)
local iconID = mountSpellInfo and mountSpellInfo.iconID
local button = LiteBuff:CreateActionButton('IntelliMount', '智能坐骑', nil, nil, 'DUAL')
button:SetFlyProtect('type1', 'macro', 'type2', 'macro')
button.icon:SetIcon(iconID)
button.OnTooltipText = function(self, tooltip)
    GameTooltip:AddLine(L["left click"]..L["intelli favorite mount"], 1, 1, 1, 1)
    GameTooltip:AddLine(L["right click"]..'载客坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine('中键: 特色坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("ALT-"..L["left click"]..'修理坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("ALT-"..L["right click"]..'水下坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("ALT-中键: 取消坐骑", 1, 1, 1, 1)
    GameTooltip:AddLine("SHT-"..L["left click"]..'拍卖坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("SHT-"..L["right click"]..'幻化坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("CTL-"..L["left click"]..'地面坐骑', 1, 1, 1, 1)
    GameTooltip:AddLine("CTL-"..L["right click"]..'邮箱坐骑', 1, 1, 1, 1)
end

button:SetAttribute('type1', 'macro')
button:SetAttribute('type2', 'macro')
button:SetAttribute('type3', 'macro')
button:SetAttribute('alt-type1', 'macro')
button:SetAttribute('alt-type2', 'macro')
button:SetAttribute('alt-type3', 'macro')
button:SetAttribute('shift-type1', 'macro')
button:SetAttribute('shift-type2', 'macro')
button:SetAttribute('ctrl-type1', 'macro')
button:SetAttribute('ctrl-type2', 'macro')
button:SetAttribute('macrotext1', '/run LBIntelliMountSummon("normal")')
button:SetAttribute('macrotext2', '/run LBIntelliMountSummon("passenger")')
button:SetAttribute('macrotext3', '/run LBIntelliMountSummon("surface")')
button:SetAttribute('alt-macrotext1', '/run LBIntelliMountSummon("vendor")')
button:SetAttribute('alt-macrotext2', '/run LBIntelliMountSummon("underwater")')
button:SetAttribute('alt-macrotext3', select(2, UnitClass'player') == 'DRUID' and '/cancelform\n/dismount' or '/dismount')
button:SetAttribute('shift-macrotext1', '/run LBIntelliMountSummon("auction")')
button:SetAttribute('shift-macrotext2', '/run LBIntelliMountSummon("transmog")')
button:SetAttribute('ctrl-macrotext1', '/run LBIntelliMountSummon("nofly")')
button:SetAttribute('ctrl-macrotext2', '/run LBIntelliMountSummon("mail")')
button:SetAttribute('dark_when_combat', "1")
button:SetAttribute('_onmouseup', [[
    self:ChildUpdate('onmouseup', '_onmouseup')
]])
button.OnMountStateChanged = function(self, mounted)
    self.status = mounted and "Y" or nil

    return self:UpdateStatus()
end

button:SetAttribute('_onstate-mountstate', [[
    self:CallMethod('OnMountStateChanged', newstate == 1)
]])
RegisterStateDriver(button, 'mountstate', '[mounted][flying] 1; 0')
button:SetAttribute('_onstate-combatstate', [[self:CallMethod('OnMountStateChanged', false)]])
RegisterStateDriver(button, 'combatstate', '[combat] 1; 0')
local utilityMounts = {
    { id =  30174, underwater = 1 },
    { id =  60424, passenger = 1 },
    { id =  55531, passenger = 1 },
    { id =  61447, passenger = 1, vendor = 1 },
    { id =  61425, passenger = 1, vendor = 1 },
    { id =  64731, underwater = 1 },
    { id =  75973, passenger = 1 },
    { id =  93326, passenger = 1 },
    { id =  98718, underwater = 1 },
    { id = 121820, passenger = 1 },
    { id = 122708, passenger = 1, transmog = 1, vendor = 1 },
    { id = 457485, passenger = 1, transmog = 1, vendor = 1 },
    { id = 1262886, surface = 1 },
    { id = 424607, surface = 1 },
    { id = 42776, surface = 1 },
    { id = 42777, surface = 1 },
    { id = 473472, surface = 1 },
    { id = 440444, surface = 1 },
    { id = 1293028, surface = 1 },
    { id = 214791, underwater = 1 },
    { id = 223018, underwater = 1 },
    { id = 278979, underwater = 1 },
    { id = 300153, underwater = 1 },
    { id = 300151, underwater = 1 },
    { id = 253711, underwater = 1 },
    { id = 228919, underwater = 1 },
    { id = 278803, underwater = 1 },
    { id = 245725, passenger = 1 },
    { id = 245723, passenger = 1 },
    { id = 264058, auction = 1, vendor = 1, passenger = 1, },
    { id = 465235, auction = 1, mail = 1, passenger = 1, },
    { id = 142515, mail = 1, vendor = 1, },
    { id = 1313788, auction = 1, mail = 1, passenger = 1, },
}
local staticByMountID = {}
local GROUND_TYPES = {
	[230] = true,
	[241] = true,
	[284] = true,
	[408] = true,
	[269] = true,
}

for _, v in ipairs(utilityMounts) do
    local mountID = C_MountJournal.GetMountFromSpell(v.id)

    if mountID then
        staticByMountID[mountID] = v
    end
end

local dynamicMountsData = {}
local maw = {}
local chosen = {}
local flyingModeOpenCache = nil
local flyingModeOpenCacheTime = 0

local function GetFlyingModeOpen()
    local now = GetTime()

    if now - flyingModeOpenCacheTime > 2 then
        flyingModeOpenCache = C_UnitAuras.GetPlayerAuraBySpellID(404464)
        flyingModeOpenCacheTime = now
    end

    return flyingModeOpenCache
end

local function InWater()
    return IsSwimming() or IsSubmerged()
end

local function UpdateMountsData()
    table.wipe(maw)
    table.wipe(dynamicMountsData)
    local mountIDs = C_MountJournal.GetMountIDs()

    for _, mountID in ipairs(mountIDs) do
        local creatureName, spellId, icon, active, usable, source, isFavorite, isFactionSpecific, faction, hideOnChar, isCollected, _, isSteadyFlight = C_MountJournal.GetMountInfoByID(mountID)

        if creatureName and not hideOnChar and isCollected then
            local data = {
                owned = 1,
                favorite = isFavorite,
                mountID = mountID,
            }
            dynamicMountsData[mountID] = data
            local flags = staticByMountID[mountID]

            if flags then
                for k, v in pairs(flags) do
                    if k ~= "id" then
                        data[k] = v
                    end
                end
            else
                data.normal = 1
            end

            local mountType = select(5, C_MountJournal.GetMountInfoExtraByID(mountID))

            if GROUND_TYPES[mountType] then
                data.groundOnly = 1
            end

            if isSteadyFlight then
                data.normalFlyOnly = 1
            end

            if mountID == 1304 or mountID == 1442 or mountID == 1441 then
                table.insert(maw, (isFavorite and -1 or 1) * mountID)
            end
        end
    end

    for i, v in ipairs(maw) do
        if v < 0 then
            for j = #maw, 1, -1 do
                if maw[j] < 0 then
                    maw[j] = -maw[j]
                else
                    table.remove(maw, j)
                end
            end

            break
        end
    end

    if SPELL_FAILED_CUSTOM_ERROR_511 and #maw > 0 and not LB_MOUNT_MAW_FRAME then
        local f = CreateFrame("Frame", "LB_MOUNT_MAW_FRAME")
        f:RegisterEvent("UI_ERROR_MESSAGE")
        f:SetScript("OnEvent", function(self, event, arg1, arg2)

            if arg2 == SPELL_FAILED_CUSTOM_ERROR_511 then
                C_MountJournal.SummonByID(maw[math.random(1, #maw)])
            end
        end)
    end
end

UpdateMountsData()
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("NEW_MOUNT_ADDED")
eventFrame:RegisterEvent("COMPANION_LEARNED")
eventFrame:RegisterEvent("COMPANION_UNLEARNED")
eventFrame:RegisterEvent("MOUNT_JOURNAL_USABILITY_CHANGED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event)

    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    end

    UpdateMountsData()
end)

hooksecurefunc(C_MountJournal, "SetIsFavorite", UpdateMountsData)

function LBIntelliMountSummon(utility)
    if IsFlying() then U1Message("正在飞行, 请珍惜生命……") return end
    local nofly = false

    if utility == "nofly" then
        nofly = true
        utility = "normal"
    end

    table.wipe(chosen)

    if nofly then
        for id, data in pairs(dynamicMountsData) do
            if data.groundOnly and data.favorite then
                table.insert(chosen, id)
            end
        end

        if #chosen == 0 then
            for id, data in pairs(dynamicMountsData) do
                if data.groundOnly then
                    table.insert(chosen, id)
                end
            end
        end
    else
        if utility == "normal" and InWater() then
            for id, data in pairs(dynamicMountsData) do
                if data.underwater and data.favorite then
                    table.insert(chosen, id)
                end
            end

            if #chosen == 0 then
                for id, data in pairs(dynamicMountsData) do
                    if data.favorite and not data.groundOnly then
                        table.insert(chosen, id)
                    end
                end
            end
        end

        if #chosen == 0 then
            for id, data in pairs(dynamicMountsData) do
                if utility and data[utility] and data.favorite then
                    table.insert(chosen, id)
                end
            end
        end

        if #chosen == 0 and utility ~= "normal" then
            for id, data in pairs(dynamicMountsData) do
                if data[utility] and data.owned then
                    table.insert(chosen, id)
                end
            end
        end
    end

    if #chosen > 0 and IsFlyableArea() then
        local FlyingModeOpen = GetFlyingModeOpen()
        local hasFlyer = false
        local hasDynamic = false

        for _, id in ipairs(chosen) do
            local data = dynamicMountsData[id]

            if not data.groundOnly then
                hasFlyer = true

                if not (FlyingModeOpen and data.normalFlyOnly) then
                    hasDynamic = true
                    break
                end
            end
        end

        if hasFlyer then
            for i = #chosen, 1, -1 do
                local data = dynamicMountsData[chosen[i]]

                if data.groundOnly or (FlyingModeOpen and hasDynamic and data.normalFlyOnly) then
                    table.remove(chosen, i)
                end
            end
        end
    end

    if #chosen == 0 then
        C_MountJournal.SummonByID(0)
    else
        local pick = chosen[math.random(1, #chosen)]

        if pick and dynamicMountsData[pick] then
            C_MountJournal.SummonByID(dynamicMountsData[pick].mountID)
        end
    end
end
