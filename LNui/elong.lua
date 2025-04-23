U1PLUG["elong"] = function()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")

    local spellIDs = {
        [429485] = true,
        [428941] = true,
        [441076] = true,
        [390386] = true,
        [2825]   = true,    -- 嗜血/英勇
        [80353]  = true,    -- 时间扭曲
        [264667] = true,
        [32182]  = true,    -- 英勇（旧版）
        [466904]  = true,    -- 射击猎嗜血
        [381301] = true
    }

    local startSoundFile = "Interface\\AddOns\\LNui\\sounds\\elong.ogg"
    local endSoundFile = "Interface\\AddOns\\LNui\\sounds\\elong_end.mp3"

    frame:SetScript("OnEvent", function(self, event, ...)
        if event == "COMBAT_LOG_EVENT_UNFILTERED" then
            -- 使用更精确的参数解包
            local _, eventType, _, _, _, _, _, destGUID, _, _, _, spellID = CombatLogGetCurrentEventInfo()

            -- 调试输出（仅在需要时启用）
            -- print("触发事件:", eventType, "法术ID:", spellID, "目标GUID:", destGUID)

            if eventType == "SPELL_AURA_APPLIED" then
                if spellIDs[spellID] and (destGUID == UnitGUID("player") or destGUID == UnitGUID("pet")) then
                    PlaySoundFile(startSoundFile, "Master")
                end
            elseif eventType == "SPELL_AURA_REMOVED" then
                if spellIDs[spellID] and (destGUID == UnitGUID("player") or destGUID == UnitGUID("pet")) then
                    PlaySoundFile(endSoundFile, "Master")
                end
            end
        end
    end)

    -- 取消注释以下行以验证插件加载
    -- print("|cFF00FF00Elong 插件|r 已加载！")
end