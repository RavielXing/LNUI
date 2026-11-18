U1PLUG["CastBar"] = function()

    local PlayerCastingBarFrame = PlayerCastingBarFrame
    local format = string.format
    local GetTime = GetTime
    local UnitCastingInfo = UnitCastingInfo
    local UnitChannelInfo = UnitChannelInfo
    local C_Spell = C_Spell
    local GetUnitEmpowerStageDuration = GetUnitEmpowerStageDuration
    local GetUnitEmpowerHoldAtMaxTime = GetUnitEmpowerHoldAtMaxTime
    local GetUnitEmpowerMinHoldTime = GetUnitEmpowerMinHoldTime

    local font = STANDARD_TEXT_FONT

    local ICON_SCALE = 1.12

    local ARCANE_MISSILES_SPELL_ID = 5143
    local ARCANE_MISSILES_TICKS = 4
    local MISSILE_LINE_WIDTH = 3
    local MISSILE_LINE_COLOR = {1.0, 1.0, 1.0, 1.0}

    local empowerData = {
        stages = {},
        numStages = 0,
        currentStage = 0,
        holdAtMaxTime = 0,
        minHoldTime = 0,
        isEmpowering = false,
    }

    local STAGE_COLORS = {
        "|cff00FF00",
        "|cffFFFF00",
        "|cffFF0000",
    }

    local function GetChannelSpellInfo(unit)
        local results = {UnitChannelInfo(unit)}
        if #results == 0 then return nil, nil end

        if type(results[1]) == "table" then
            local info = results[1]
            return info.spellID, info.name
        end

        return results[8], results[1]
    end

    local function SetupCastBarStyle()
        PlayerCastingBarFrame:SetSize(240, 18)

        if PlayerCastingBarFrame.Spark then
            PlayerCastingBarFrame.Spark:SetSize(8, 24)

            if PlayerCastingBarFrame.Spark.SetDrawLayer then
                PlayerCastingBarFrame.Spark:SetDrawLayer("OVERLAY", 7)
            end

            if PlayerCastingBarFrame.Spark.SetBlendMode then
                PlayerCastingBarFrame.Spark:SetBlendMode("ADD")
            end
        end

        if PlayerCastingBarFrame.Icon then
            local iconSize = 28 * ICON_SCALE
            PlayerCastingBarFrame.Icon:SetSize(iconSize, iconSize)
            local iconOffset = -10 * ICON_SCALE
            PlayerCastingBarFrame.Icon:SetPoint("RIGHT", PlayerCastingBarFrame, "LEFT", iconOffset, 0)
            PlayerCastingBarFrame.Icon:Show()

            if not PlayerCastingBarFrame.IconOverlay then
                local overlay = PlayerCastingBarFrame:CreateTexture(nil, "OVERLAY")
                overlay:SetTexture("Interface\\AddOns\\LNui\\Media\\Icon.png")
                local overlaySize = 45 * ICON_SCALE
                overlay:SetSize(overlaySize, overlaySize)
                overlay:SetPoint("CENTER", PlayerCastingBarFrame.Icon, "CENTER", 2, 0)
                PlayerCastingBarFrame.IconOverlay = overlay
            else
                local overlaySize = 45 * ICON_SCALE
                PlayerCastingBarFrame.IconOverlay:SetSize(overlaySize, overlaySize)
            end
        end

        if PlayerCastingBarFrame.Text then
            PlayerCastingBarFrame.Text:ClearAllPoints()
            PlayerCastingBarFrame.Text:SetPoint("CENTER")
            PlayerCastingBarFrame.Text:SetFont(font, 14, "OUTLINE")
        end

        if PlayerCastingBarFrame.TextBorder then
            PlayerCastingBarFrame.TextBorder:SetTexture(nil)
        end
        if PlayerCastingBarFrame.BorderMask then
            PlayerCastingBarFrame.BorderMask:SetTexture(1)
        end
        if PlayerCastingBarFrame.Background then
            PlayerCastingBarFrame.Background:SetTexture(nil)
            PlayerCastingBarFrame.Background:SetAlpha(0)
        end

        PlayerCastingBarFrame:SetFrameStrata("TOOLTIP")

        if not PlayerCastingBarFrame.MissileDividers then
            PlayerCastingBarFrame.MissileDividers = {}
            for i = 1, ARCANE_MISSILES_TICKS - 1 do
                local line = PlayerCastingBarFrame:CreateTexture(nil, "OVERLAY")
                line:SetTexture("Interface\\Buttons\\WHITE8X8")
                line:SetDrawLayer("OVERLAY", 7)
                line:SetSize(MISSILE_LINE_WIDTH, 14)
                line:SetVertexColor(MISSILE_LINE_COLOR[1], MISSILE_LINE_COLOR[2],
                                    MISSILE_LINE_COLOR[3], MISSILE_LINE_COLOR[4])
                line:Hide()
                PlayerCastingBarFrame.MissileDividers[i] = line
            end
        end
    end

    local function UpdateEmpowerData(unit)
        local castInfo = UnitCastingInfo(unit)
        if not castInfo then
            empowerData.isEmpowering = false
            empowerData.currentStage = 0
            return false
        end

        local numStages = castInfo.empowerStages or 0
        if numStages == 0 then
            empowerData.isEmpowering = false
            empowerData.currentStage = 0
            return false
        end

        empowerData.isEmpowering = true
        empowerData.numStages = numStages

        local startTime = castInfo.startTime / 1000
        local endTime = castInfo.endTime / 1000
        local currentTime = GetTime()
        local elapsed = currentTime - startTime

        wipe(empowerData.stages)
        local stageEnd = startTime

        for i = 1, numStages do

            local stageDuration = GetUnitEmpowerStageDuration(unit, i - 1) or 0
            stageEnd = stageEnd + (stageDuration / 1000)
            empowerData.stages[i] = stageEnd
        end

        empowerData.holdAtMaxTime = (GetUnitEmpowerHoldAtMaxTime(unit) or 0) / 1000
        empowerData.minHoldTime = (GetUnitEmpowerMinHoldTime(unit) or 0) / 1000

        empowerData.currentStage = 0
        for i = 1, numStages do
            if currentTime >= empowerData.stages[i] then
                empowerData.currentStage = i
            else
                break
            end
        end

        return true
    end

    local function GetCooldownText(self)
        if not self.Cooldown then
            self.Cooldown = self:CreateFontString(nil, "OVERLAY")
            self.Cooldown:SetFont(font, 14, "OUTLINE")
            self.Cooldown:SetJustifyH("RIGHT")
            self.Cooldown:SetPoint("RIGHT", -5, 0)
        end
        return self.Cooldown
    end

    local function GetEmpowerStageText(self)
        if not self.EmpowerStage then
            self.EmpowerStage = self:CreateFontString(nil, "OVERLAY")
            self.EmpowerStage:SetFont(font, 16, "OUTLINE")
            self.EmpowerStage:SetJustifyH("LEFT")
            self.EmpowerStage:SetPoint("LEFT", 5, 0)
        end
        return self.EmpowerStage
    end

    local function ShowMissileDividers(self)
        local dividers = self.MissileDividers
        if not dividers then return end
        local w = self:GetWidth() or 240
        for i = 1, ARCANE_MISSILES_TICKS - 1 do
            local line = dividers[i]
            if line then
                line:ClearAllPoints()
                local xOffset = w * (i / ARCANE_MISSILES_TICKS)
                line:SetPoint("CENTER", self, "LEFT", xOffset, 0)
                line:Show()
            end
        end
    end

    local function HideMissileDividers(self)
        if self.MissileDividers then
            for _, line in pairs(self.MissileDividers) do
                line:Hide()
            end
        end
    end

    local lastCastUpdate = 0
    local function ShowMyCasting(self)
        local now = GetTime()
        if now - lastCastUpdate < 0.05 then return end
        lastCastUpdate = now

        if not self.maxValue then
            if self.Cooldown then
                self.Cooldown:SetText("")
            end
            if self.EmpowerStage then
                self.EmpowerStage:SetText("")
            end
            HideMissileDividers(self)
            return
        end

        local cooldown = GetCooldownText(self)
        local remaining = self.maxValue - self.value

        local castInfo = UnitCastingInfo("player")
        local channelSpellID, channelName = GetChannelSpellInfo("player")
        local isChanneling = (channelSpellID ~= nil or channelName ~= nil)

        if castInfo then
            local numStages = castInfo.empowerStages or 0
            if numStages > 0 then
                UpdateEmpowerData("player")

                local stageText = GetEmpowerStageText(self)
                local currentStage = empowerData.currentStage

                if currentStage > 0 and currentStage <= numStages then
                    local color = STAGE_COLORS[currentStage] or "|cffFFFFFF"
                    stageText:SetText(format("%s%d/%d|r", color, currentStage, numStages))
                else
                    stageText:SetText("")
                end

                if remaining > 0 then
                    local nextStageTime = 0
                    if currentStage < numStages then
                        local nextStageEnd = empowerData.stages[currentStage + 1]
                        if nextStageEnd then
                            nextStageTime = nextStageEnd - GetTime()
                        end
                    end

                    if nextStageTime > 0 then
                        cooldown:SetText(format("|cff19CCF9%.1f|r / %.1f 秒 (+%.1f)",
                            remaining, self.maxValue, nextStageTime))
                    else
                        cooldown:SetText(format("|cff19CCF9%.1f|r / %.1f 秒",
                            remaining, self.maxValue))
                    end
                else
                    cooldown:SetText("")
                end
            else
                if self.EmpowerStage then
                    self.EmpowerStage:SetText("")
                end
                cooldown:SetText(format("|cff19CCF9%.1f|r / %.1f 秒", remaining, self.maxValue))
            end

            HideMissileDividers(self)

        elseif isChanneling then
            if self.EmpowerStage then
                self.EmpowerStage:SetText("")
            end
            cooldown:SetText(format("|cff19CCF9%.1f|r 秒", self.value))

            local isArcaneMissiles = (channelSpellID == ARCANE_MISSILES_SPELL_ID)
                or (channelName == "奥术飞弹")
                or (channelName == "Arcane Missiles")

            if isArcaneMissiles then
                ShowMissileDividers(self)
            else
                HideMissileDividers(self)
            end

        else
            if self.EmpowerStage then
                self.EmpowerStage:SetText("")
            end
            cooldown:SetText("")
            HideMissileDividers(self)
        end
    end

    local function OnCastEvent(_, event, unit, ...)
        if unit ~= "player" then return end

        SetupCastBarStyle()

        if event == "UNIT_SPELLCAST_CHANNEL_START" then
            local spellID, name = GetChannelSpellInfo("player")
            if spellID == ARCANE_MISSILES_SPELL_ID or name == "奥术飞弹" or name == "Arcane Missiles" then
                ShowMissileDividers(PlayerCastingBarFrame)
            end
        end

        if event == "UNIT_SPELLCAST_CHANNEL_STOP"
        or event == "UNIT_SPELLCAST_STOP"
        or event == "UNIT_SPELLCAST_FAILED"
        or event == "UNIT_SPELLCAST_INTERRUPTED" then
            HideMissileDividers(PlayerCastingBarFrame)
        end

        if event == "UNIT_SPELLCAST_EMPOWER_START" then
            empowerData.isEmpowering = true
            UpdateEmpowerData("player")

        elseif event == "UNIT_SPELLCAST_EMPOWER_UPDATE" then
            UpdateEmpowerData("player")

        elseif event == "UNIT_SPELLCAST_EMPOWER_STOP" then
            empowerData.isEmpowering = false
            empowerData.currentStage = 0
            if PlayerCastingBarFrame.EmpowerStage then
                PlayerCastingBarFrame.EmpowerStage:SetText("")
            end
        end
    end

    local castevent = CreateFrame("Frame")

    castevent:RegisterEvent("UNIT_SPELLCAST_START")
    castevent:RegisterEvent("UNIT_SPELLCAST_STOP")
    castevent:RegisterEvent("UNIT_SPELLCAST_DELAYED")
    castevent:RegisterEvent("UNIT_SPELLCAST_FAILED")
    castevent:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")

    castevent:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    castevent:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    castevent:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")

    castevent:RegisterEvent("UNIT_SPELLCAST_EMPOWER_START")
    castevent:RegisterEvent("UNIT_SPELLCAST_EMPOWER_UPDATE")
    castevent:RegisterEvent("UNIT_SPELLCAST_EMPOWER_STOP")

    castevent:SetScript("OnEvent", OnCastEvent)

    SetupCastBarStyle()
    PlayerCastingBarFrame:HookScript("OnUpdate", ShowMyCasting)

end
