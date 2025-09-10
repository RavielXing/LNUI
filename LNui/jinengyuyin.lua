U1PLUG["jinengyuyin"] = function()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")

    local spellIDs = {
        [429485] = true,
        [428941] = true,
        [441076] = true,
        [390386] = true,
        [2825]   = true,    -- 嗜血/英勇
        [80353]  = true,    -- 时间扭曲
        [444257]  = true,    -- 制皮鼓
        [264667] = true,
        [32182]  = true,    -- 英勇（旧版）
        [466904] = true,    -- 射击猎嗜血
        [381301] = true,
        [10060]  = true,     -- 能量灌注
        [1022]  = true,     -- 保护祝福
        [160029]  = true,     -- 复活
    }

    frame:SetScript("OnEvent", function(self, event, ...)
        if event == "COMBAT_LOG_EVENT_UNFILTERED" then
            local _, eventType, _, sourceGUID, _, _, _, destGUID, _, _, _, spellID = CombatLogGetCurrentEventInfo()

            -- 血兽检测
            if eventType == "SPELL_SUMMON" then
                if spellID == 434237 and (sourceGUID == UnitGUID("player") or sourceGUID == UnitGUID("pet")) then
                    PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\xueshou.mp3", "Master")
                end
            
            -- BUFF生效检测
            elseif eventType == "SPELL_AURA_APPLIED" then
                if spellIDs[spellID] and (destGUID == UnitGUID("player") or destGUID == UnitGUID("pet")) then
                    -- 特别处理能量灌注的音效
                    if spellID == 10060 then
                        PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\nengliang.mp3", "Master")
                    -- 特别处理保护祝福的音效
                    elseif spellID == 1022 then
                        PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\baohu.mp3", "Master")
                    elseif spellID == 160029 then
                        PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\fuhuo.mp3", "Master")							
                    else
                        PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\elong.mp3", "Master")
                    end
                end
            
            -- BUFF消失检测
            elseif eventType == "SPELL_AURA_REMOVED" then
                if spellIDs[spellID] and (destGUID == UnitGUID("player") or destGUID == UnitGUID("pet")) then
                    if spellID == 10060 then
                        -- 可增加BUFF消失提示音
                    elseif spellID == 1022 then
                        -- 可增加BUFF消失提示音
                    elseif spellID == 160029 then
                        -- 可增加BUFF消失提示音
                    else
                        PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\elong_end.mp3", "Master")
                    end
                end
            end
        end
    end)
end