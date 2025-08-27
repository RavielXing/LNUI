-- Deja PRFader，隐藏团队管理边框，https://www.curseforge.com/wow/addons/dejaprfader
U1PLUG["DejaPRFader"] = function()

    -- 创建帧用于事件处理
    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    
    local function WaitForMouseToGoAway(self)
        if not self:IsMouseOver() then
            self:SetScript("OnUpdate", nil)
            self:SetAlpha(0)
        end
    end

    local function CheckMouseOver(self)
        if self:IsMouseOver() and not self.collapsed then
            self:GetScript("OnEnter")(self)
        else
            self:GetScript("OnLeave")(self)
        end
    end

    local function CRFCUpdate(isInCombat)
        if isInCombat then
            CompactRaidFrameContainer:UnregisterAllEvents()
        else
            -- 注册必要的事件
            local events = {
                "DISPLAY_SIZE_CHANGED",
                "UI_SCALE_CHANGED",
                "GROUP_ROSTER_UPDATE",
                "UNIT_FLAGS",
                "PLAYER_FLAGS_CHANGED",
                "PLAYER_ENTERING_WORLD",
                "PARTY_LEADER_CHANGED",
                "RAID_TARGET_UPDATE",
                "PLAYER_TARGET_CHANGED"
            }
            
            for _, event in ipairs(events) do
                CompactRaidFrameContainer:RegisterEvent(event)
            end
            
            CompactRaidFrameContainer:SetParent(UIParent)
        end
    end

    -- 事件处理
    eventFrame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_REGEN_DISABLED" then
            CRFCUpdate(true)
        elseif event == "PLAYER_REGEN_ENABLED" then
            CRFCUpdate(false)
        end
    end)

    -- 初始化团队框架管理器脚本
    CompactRaidFrameManager:HookScript("OnEnter", function(self)
        self:SetScript("OnUpdate", nil)
        self:SetAlpha(1)
    end)

    CompactRaidFrameManager:HookScript("OnLeave", function(self)
        if self.collapsed then
            self:SetScript("OnUpdate", WaitForMouseToGoAway)
        end
    end)

    CompactRaidFrameManager:HookScript("OnShow", function(self)
        CheckMouseOver(self)
    end)

    -- 安全挂钩函数
    hooksecurefunc("CompactRaidFrameManager_Collapse", function(self)
        CheckMouseOver(CompactRaidFrameManager)
    end)
    
    hooksecurefunc("CompactRaidFrameManager_Expand", function(self)
        CheckMouseOver(CompactRaidFrameManager)
    end)

    -- 初始检查
    CRFCUpdate(InCombatLockdown())
end