local lastPlayTime, enabled, _, play_handler

U1RegisterAddon("GTFO", {
    title = LOCALE_zhCN and "站位提醒" or "站位提醒",
    defaultEnable = 0,

    toggle = function(name, info, enable, justload)
        enabled = enable
        if justload then
            CoreOnEvent("COMBAT_LOG_EVENT_UNFILTERED", function(event, ...)
                if not enabled then return end
                -- 血池拉走
                if U1GetCfgValue("GTFO", "mythic_blood", true) then
                    if lastPlayTime and GetTime() - lastPlayTime < 3 then return end
                    if not InCombatLockdown() then return end
                    if UnitExists("boss1") then return end
                    local timestamp, subEvent, hideCaster, sourceGUID, sourceName, sourceFlags, sourceRaidFlags, destGUID, destName, destFlags, destRaidFlags, spellID = CombatLogGetCurrentEventInfo()
                    if spellID == 226510 and (subEvent == "SPELL_AURA_APPLIED" or subEvent == "SPELL_PERIODIC_HEAL") then
                        if bit.band(destFlags, COMBATLOG_OBJECT_TYPE_NPC) > 0 and bit.band(destFlags, COMBATLOG_OBJECT_REACTION_HOSTILE) > 0 and not sourceGUID:find('-141851-') then -- 忽略中立小動物和中立敵人，141851是戈霍恩之子 --and bit.band(destFlags, COMBATLOG_OBJECT_CONTROL_NPC) > 0 and (bit.band(destFlags, COMBATLOG_OBJECT_REACTION_HOSTILE) > 0 or bit.band(destFlags, COMBATLOG_OBJECT_REACTION_NEUTRAL) > 0) then
                            PlaySoundFile("Interface\\AddOns\\GTFO\\Sounds\\mythic_blood.ogg", "MASTER")
                            lastPlayTime = GetTime()
                        end
                    end
                end

                local timestamp, subEvent, _, _, _, _, _, _, _, _, _, spellID = CombatLogGetCurrentEventInfo()
                if (spellID == 324667 or spellID == 318949 or spellID == 356414) and subEvent == "SPELL_CAST_START" then --324667咕團頭前 318949雕魂大怪頭前 356414冰折磨
                    if play_handler then
                        StopSound(play_handler)
                        play_handler = nil
                    end
                    _, play_handler = PlaySoundFile("Interface\\AddOns\\GladiatorlosSA_zhCN\\Voice_zhCN\\shockwave.ogg", "MASTER")
                end

                --[=[
                -- 紫圈快躲 3/3 01:31:26.500  SPELL_CAST_START,Creature-0-3911-1864-10934-148894-00007ABE3C,"失落的靈魂",0xa48,0x0,0000000000000000,nil,0x80000000,0x80000000,288694,"暗影碎擊",0x20
                if U1GetCfgValue("GTFO", "purple_circle", true) then
                    local timestamp, subEvent, _, _, _, _, _, _, _, _, _, spellID = CombatLogGetCurrentEventInfo()
                    if (spellID == 288694 or spellID == 296142) and subEvent == "SPELL_CAST_START" then
                        if play_handler then
                            StopSound(play_handler)
                            play_handler = nil
                        end
                        _, play_handler = PlaySoundFile("Interface\\AddOns\\GTFO\\Sounds\\purple_circle.mp3", "MASTER")
                    end
                end
                --]=]
            end)
        end
    end,

    tags = { TAG_COMBATINFO },
    icon = [[Interface\Icons\spell_fire_fire]],
    desc = "自動聲音提示站位危險插件.``修改部分：已修改為中文語音版``設置口令：/GTFO",
    nopic = true,

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
            GTFO_Command_Options()
        end,
    },

    -- {
        -- var = "mythic_blood",
        -- text = LOCALE_zhCN and "提醒史诗秘钥的血池位置" or "提醒史詩秘鑰的血池位置",
        -- default = true,
        -- callback = function(cfg, v, loading)
            -- if not loading and v then
                -- PlaySoundFile("Interface\\AddOns\\GTFO\\Sounds\\mythic_blood.ogg")
            -- end
        -- end,
    -- },

    -- {
        -- var = "ignore_eye",
        -- text = LOCALE_zhCN and "提示腐化之眼走开" or "提示腐化之眼走開",
        -- getvalue = function() return not GTFO.Settings.IgnoreOptions.EyeOfCorruption end,
        -- callback = function(cfg, v, loading)
            -- if not loading then
                -- GTFO.Settings.IgnoreOptions.EyeOfCorruption = not v and true or false
                -- GTFO_SaveSettings()
            -- end
        -- end,
    -- },

});
