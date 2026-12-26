local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local B = Cell.bFuncs
local I = Cell.iFuncs
local P = Cell.pixelPerfectFuncs
local LCG = Cell.MiliUIGlow

CELL_RECTANGULAR_CUSTOM_INDICATOR_ICONS = false

local indicatorsTab = Cell.CreateFrame("CellOptionsFrame_IndicatorsTab", Cell.frames.optionsFrame, nil, nil, true)
Cell.frames.indicatorsTab = indicatorsTab
indicatorsTab:SetAllPoints(Cell.frames.optionsFrame)

local selected, currentLayout, currentLayoutTable
local LoadIndicatorList
local listButtons = {}
local ListHighlightFn

local previewButton, previewButtonBG, previewAlphaSlider, previewScaleSlider, previewShowAllCB

local function CreatePreviewButton()
    previewButton = CreateFrame("Button", "CellIndicatorsPreviewButton", indicatorsTab, "CellPreviewButtonTemplate")
    B.UpdateBackdrop(previewButton)
    previewButton:UnregisterAllEvents()
    previewButton:SetScript("OnEnter", nil)
    previewButton:SetScript("OnLeave", nil)
    previewButton:SetScript("OnShow", nil)
    previewButton:SetScript("OnHide", nil)
    previewButton:SetScript("OnUpdate", nil)
    previewButton:Show()

    previewButton.states.class = Cell.vars.playerClass

    previewButton.widgets.healthBar:SetMinMaxValues(0, 1)
    previewButton.widgets.healthBar:SetValue(1)
    previewButton.widgets.powerBar:SetMinMaxValues(0, 1)
    previewButton.widgets.powerBar:SetValue(1)

    previewButtonBG = Cell.CreateFrame("CellIndicatorsPreviewButtonBG", indicatorsTab)
    previewButtonBG:SetPoint("TOPLEFT", indicatorsTab, "TOPRIGHT", 5, -1)
    previewButtonBG:SetFrameStrata("BACKGROUND")
    Cell.StylizeFrame(previewButtonBG, {0.1, 0.1, 0.1, 0.77}, {0, 0, 0, 0})
    previewButtonBG:Show()

    function previewButtonBG:UpdateSize()
        local scale = CellDB["indicatorPreview"]["scale"]
        previewButton:SetPoint("TOP", previewButtonBG, 0, -70 / scale)

        local width = max(previewButton.width * scale + 20, 150)
        local height = previewButton.height * scale + 80
        P.Size(self, width, height)
    end

    local previewText = previewButtonBG:CreateFontString(nil, "OVERLAY", "CELL_FONT_CLASS_TITLE")
    previewText:SetPoint("TOP", 0, -3)
    previewText:SetText(L["Preview"])

    previewScaleSlider = Cell.CreateSlider(L["Scale"], previewButtonBG, 1, 5, 50, 1, nil, function(value)
        CellDB["indicatorPreview"]["scale"] = value
        previewButton:SetScale(value)
        previewButtonBG:UpdateSize()
    end)
    previewScaleSlider:SetPoint("TOPLEFT", 5, -35)
    previewScaleSlider.currentEditBox:Hide()
    previewScaleSlider.lowText:Hide()
    previewScaleSlider.highText:Hide()

    previewShowAllCB = Cell.CreateCheckButton(previewButtonBG, L["Show All"], function(checked)
        CellDB["indicatorPreview"]["showAll"] = checked
        ListHighlightFn(selected)
    end)
    previewShowAllCB:SetPoint("TOPLEFT", previewScaleSlider, "TOPRIGHT", 7, 2)

    Cell.Fire("CreatePreview", previewButton)
end

local function UpdatePreviewButton()
    P.Size(previewButton, currentLayoutTable["main"]["size"][1], currentLayoutTable["main"]["size"][2])
    B.SetOrientation(previewButton, currentLayoutTable["barOrientation"][1], currentLayoutTable["barOrientation"][2])
    B.SetPowerSize(previewButton, currentLayoutTable["main"]["powerSize"])

    previewButtonBG:UpdateSize()

    previewButton.widgets.healthBar:SetStatusBarTexture(Cell.vars.texture)
    previewButton.widgets.healthBar:GetStatusBarTexture():SetDrawLayer("ARTWORK", -7)
    previewButton.widgets.powerBar:SetStatusBarTexture(Cell.vars.texture)
    previewButton.widgets.powerBar:GetStatusBarTexture():SetDrawLayer("ARTWORK", -7)

    local r, g, b, lossR, lossG, lossB = F.GetHealthBarColor(1, false, F.GetClassColor(Cell.vars.playerClass))
    previewButton.widgets.healthBar:SetStatusBarColor(r, g, b, CellDB["appearance"]["barAlpha"])
    previewButton.widgets.healthBarLoss:SetVertexColor(lossR, lossG, lossB, CellDB["appearance"]["lossAlpha"])

    r, g, b = F.GetPowerBarColor("player", Cell.vars.playerClass)
    previewButton.widgets.powerBar:SetStatusBarColor(r, g, b)

    previewButton:SetBackdropColor(0, 0, 0, CellDB["appearance"]["bgAlpha"])

    Cell.Fire("UpdatePreview", previewButton)
end

local BUFF_RING_COLOR = {0, 0.55, 0.15}

local function SetOnUpdate(indicator, debuffType, icon, stack, extra, ringColor)
    indicator.preview = indicator.preview or CreateFrame("Frame", nil, indicator)
    indicator._isPreview = true
    local function doPreview()
        local tex = type(icon) == "function" and icon() or icon
        indicator:SetCooldown(GetTime(), 13, debuffType, tex, stack or 0, false, extra)

        --! A fixed ring (the 邊框顏色 option) was already painted by SetCooldown, for every
        if not debuffType and not indicator.fixedBorderColor then
            local c = ringColor or BUFF_RING_COLOR
            if indicator.border then
                indicator.border:SetColorTexture(c[1], c[2], c[3])
                indicator.border:Show()
            elseif ringColor and indicator.SetBackdropColor then
                indicator:SetBackdropColor(c[1], c[2], c[3], 1)
            end
        end
    end
    indicator.preview:SetScript("OnUpdate", function(self, elapsed)
        self.elapsedTime = (self.elapsedTime or 0) + elapsed
        if self.elapsedTime >= 13 then
            self.elapsedTime = 0
            doPreview()
        end
    end)
    indicator:SetScript("OnShow", function()
        indicator.preview.elapsedTime = 0
        doPreview()
    end)
end

local function RestartPreview(indicator)
    if indicator.preview then
        indicator.preview.elapsedTime = 13
    end
    for _, child in ipairs(indicator) do
        if type(child) == "table" and child.preview then
            child.preview.elapsedTime = 13
        end
    end
end

local function PreviewIconSampler(cfgs, count)
    local state = {}
    return function(index)
        local auras = cfgs and cfgs["auras"]
        if type(auras) ~= "table" or #auras == 0 then return 134400 end

        local listOrder = cfgs["type"] == "icons" and cfgs["auraType"] == "buff" and cfgs["listOrder"]
        local sig = #auras .. ":" .. tostring(auras[1]) .. ":" .. tostring(auras[#auras])
        if listOrder then sig = "order:" .. table.concat(auras, ",") end
        if state.sig ~= sig then
            state.sig = sig
            state.icons = {}

            local pool = {}
            for _, id in ipairs(auras) do
                local _, icon = F.GetSpellInfo(id)
                if icon then tinsert(pool, icon) end
            end
            if #pool == 0 then return 134400 end

            for i = listOrder and 1 or #pool, 2, -1 do
                local j = math.random(i)
                pool[i], pool[j] = pool[j], pool[i]
            end
            for i = 1, count do
                state.icons[i] = pool[(i - 1) % #pool + 1]
            end
        end
        return state.icons[index] or 134400
    end
end

local function InitIndicator(indicatorName)
    local indicator = previewButton.indicators[indicatorName]
    if indicator.init then return end

    if indicatorName == "nameText" then
        previewButton.states.name = UnitName("player")
        previewButton.states.surname = F.UnitSurname("player") -- fix from MiliUI: 永恆的姓氏
        previewButton.states.isPlayer = true
        indicator.isPreview = true
        indicator:UpdateName()
        indicator:UpdateVehicleName()
        indicator.preview = indicator.preview or CreateFrame("Frame", nil, previewButton)
        indicator.preview:SetAllPoints(indicator)

    elseif indicatorName == "statusText" then
        local count = 2
        local maxCount = Cell.isRetail and 9 or 6
        local ticker
        indicator:SetScript("OnShow", function()
            if indicator.showTimer then
                indicator.timer:Show()
            else
                indicator.timer:Hide()
            end

            indicator:SetStatus("AFK")
            indicator.timer:SetText("13m")

            ticker = C_Timer.NewTicker(1, function()
                if count == 1 then
                    indicator:SetStatus("AFK")
                    indicator.timer:SetText("13m")
                elseif count == 2 then
                    indicator:SetStatus("OFFLINE")
                    indicator.timer:SetText("13m")
                elseif count == 3 then
                    indicator:SetStatus("DEAD")
                    indicator.timer:SetText()
                elseif count == 4 then
                    indicator:SetStatus("GHOST")
                    indicator.timer:SetText()
                elseif count == 5 then
                    indicator:SetStatus("FEIGN")
                    indicator.timer:SetText()
                elseif count == 6 then
                    indicator:SetStatus("DRINKING")
                    indicator.timer:SetText()
                elseif count == 7 then
                    indicator:SetStatus("PENDING")
                    indicator.timer:SetText()
                elseif count == 8 then
                    indicator:SetStatus("ACCEPTED")
                    indicator.timer:SetText()
                elseif count == 9 then
                    indicator:SetStatus("DECLINED")
                    indicator.timer:SetText()
                end

                if count < maxCount then
                    count = count + 1
                else
                    count = 1
                end
            end)
        end)

        indicator:SetScript("OnHide", function()
            if ticker then
                ticker:Cancel()
                ticker = nil
                count = 2
            end
        end)

    elseif indicatorName == "statusIcon" then
        indicator:SetTexture("Interface\\RaidFrame\\Raid-Icon-Rez")

    elseif indicatorName == "roleIcon" then
        indicator.preview = indicator.preview or CreateFrame("Frame", nil, previewButton)
        indicator.preview:SetAllPoints(indicator)
        indicator.roles = {"TANK", "HEALER", "DAMAGER"}
        indicator.role = 1
        indicator.elapsed = 0
        indicator.preview:SetScript("OnUpdate", function(self, elapsed)
            indicator.elapsed = indicator.elapsed + elapsed
            if indicator.elapsed >= 1.5 then
                indicator.elapsed = 0
                indicator.role = (indicator.role + 1 > 3) and 1 or indicator.role + 1
                indicator:SetRole(indicator.roles[indicator.role])
            end
        end)

    elseif indicatorName == "partyAssignmentIcon" then
        indicator.preview = indicator.preview or CreateFrame("Frame", nil, previewButton)
        indicator.preview:SetAllPoints(indicator)
        indicator.roles = {"Interface\\GroupFrame\\UI-Group-MainTankIcon", "Interface\\GroupFrame\\UI-Group-MainAssistIcon"}
        indicator.role = 1
        indicator.elapsed = 0
        indicator.preview:SetScript("OnUpdate", function(self, elapsed)
            indicator.elapsed = indicator.elapsed + elapsed
            if indicator.elapsed >= 1.5 then
                indicator.elapsed = 0
                indicator.role = (indicator.role + 1 > 2) and 1 or indicator.role + 1
                indicator:SetTexture(indicator.roles[indicator.role])
            end
        end)

    elseif indicatorName == "leaderIcon" then
        indicator:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
        indicator.preview = indicator.preview or CreateFrame("Frame", nil, previewButton)
        indicator.preview:SetAllPoints(indicator)

    elseif indicatorName == "readyCheckIcon" then
        local status = {"ready", "notready", "waiting"}
        indicator:SetScript("OnShow", function()
            indicator.elapsed = 0
            indicator.current = 1
            indicator:SetStatus("ready")
        end)
        indicator:SetScript("OnUpdate", function(self, elapsed)
            indicator.elapsed = (indicator.elapsed or 0) + elapsed
            if indicator.elapsed >= 2 then
                indicator.elapsed = 0
                indicator.current = indicator.current + 1
                if indicator.current > 3 then indicator.current = 1 end
                indicator:SetStatus(status[indicator.current])
            end
        end)

    elseif indicatorName == "aggroBorder" then
        indicator.isAggroBorder = true

    elseif indicatorName == "playerRaidIcon" then
        SetRaidTargetIconTexture(indicator.tex, 6)

    elseif indicatorName == "targetRaidIcon" then
        SetRaidTargetIconTexture(indicator.tex, 8)

    elseif indicatorName == "aggroBar" then
        indicator:SetStatusBarColor(1, 0, 0)
        indicator.value = 0
        indicator:SetScript("OnUpdate", function(self, elapsed)
            self.elapsed = (self.elapsed or 0) + elapsed
            if self.elapsed >= 0.01 then
                self.elapsed = 0
                self.value = self.value + 1
                if self.value >= 100 then
                    self.value = 0
                end
                self:SetValue(self.value)
            end
        end)

    elseif indicatorName == "shieldBar" then
        indicator:SetValue(0.5)

    elseif indicatorName == "powerWordShield" then
        indicator:SetScript("OnShow", function()
            indicator.elapsed = 0
            indicator:UpdateShield(200, 200)
            indicator:SetShieldCooldown(GetTime(), 30)
            indicator:SetWeakenedSoulCooldown(GetTime(), 15)
        end)

        indicator:SetScript("OnUpdate", function(self, elapsed)
            indicator.elapsed = (indicator.elapsed or 0) + elapsed
            indicator:UpdateShield(200-indicator.elapsed*10)
            if indicator.elapsed >= 20 then
                indicator.elapsed = 0
                indicator:SetShieldCooldown(GetTime(), 30)
                indicator:SetWeakenedSoulCooldown(GetTime(), 15)
            end
        end)

    elseif indicatorName == "tankActiveMitigation" then
        indicator.value = 0
        indicator:SetMinMaxValues(0, 100)
        indicator:SetValue(0)
        indicator:SetScript("OnUpdate", function(self, elapsed)
            self.elapsed = (self.elapsed or 0) + elapsed
            if self.elapsed >= 0.01 then
                self.elapsed = 0
                self.value = self.value + 1
                if self.value >= 100 then
                    self.value = 0
                end
                self:SetValue(self.value)
            end
        end)
        function indicator:SetColor(cType, cTable)
            if cType == "class_color" then
                indicator.tex:SetColorTexture(F.GetClassColor(Cell.vars.playerClass))
            else
                indicator.tex:SetColorTexture(cTable[1], cTable[2], cTable[3])
            end
        end

    elseif indicatorName == "debuffs" then
        local types = {"none", "Curse", "Disease", "Magic", "Poison", "none", "Curse", "Disease", "Magic", "Poison"}
        local icons = {132155, 136139, 136128, 240443, 136182, 132155, 136139, 136128, 240443, 136182}
        for i = 1, #indicator do
            SetOnUpdate(indicator[i], types[i], icons[i], i)
        end

    elseif indicatorName == "dispels" then
        indicator.isDispels = true

        local debuffTypes = {
            {["Curse"]=true},
            {["Disease"]=true},
            {["Magic"]=true},
            {["Poison"]=true},
            {["Bleed"]=true},
        }

        indicator.SetDispels = function(self, dispelTypes)
            local r, g, b = 0, 0, 0
            local found

            self.highlight:Hide()

            for dispelType, showHighlight in pairs(dispelTypes) do
                if not found and self.highlightType ~= "none" and dispelType and showHighlight then
                    found = true
                    local r, g, b = I.GetDebuffTypeColor(dispelType)
                    if self.highlightType == "entire" then
                        self.highlight:SetVertexColor(r, g, b, 0.5)
                    elseif self.highlightType == "current" or self.highlightType == "current+" then
                        self.highlight:SetVertexColor(r, g, b, 1)
                    elseif self.highlightType == "gradient" or self.highlightType == "gradient-half" then
                        self.highlight:SetGradient("VERTICAL", CreateColor(r, g, b, 1), CreateColor(r, g, b, 0))
                    end
                    if indicator.isVisible then self.highlight:Show() end
                end
                if self.showIcons and self[1] then
                    self[1]:SetDispel(dispelType)
                end
            end

            self:UpdateSize(1)

            for j = 2, #self do
                self[j]:Hide()
            end
        end

        if not indicator._UpdateHighlight then
            indicator._UpdateHighlight = indicator.UpdateHighlight
        end

        indicator.UpdateHighlight = function(self, highlightType)
            indicator:_UpdateHighlight(highlightType)

            indicator.elapsed = 1
            indicator.current = 1
            indicator:SetScript("OnUpdate", function(self, elapsed)
                indicator.elapsed = indicator.elapsed + elapsed
                if indicator.elapsed >= 1 then
                    indicator.elapsed = 0
                    indicator:SetDispels(debuffTypes[indicator.current])
                    indicator.current = indicator.current + 1
                    if indicator.current == 6 then indicator.current = 1 end
                end
            end)
        end

    elseif indicatorName == "raidDebuffs" then
        indicator.isRaidDebuffs = true
        local types = {"none", "Curse", "Magic"}
        local isMidnightBorderIcon = Cell.isMidnight and indicator[1] and indicator[1].cooldown
            and indicator[1].cooldown._SetCooldown and not indicator[1].cooldown.SetMinMaxValues
        for i = 1, #indicator do
            indicator[i]:HookScript("OnShow", function()
                indicator[i]:SetCooldown(GetTime(), 13, types[i], "Interface\\Icons\\INV_Misc_QuestionMark", 7)
                if isMidnightBorderIcon then
                    if indicator[i].duration then indicator[i].duration:Hide() end
                    if indicator[i].cooldown and indicator[i].showDuration then
                        indicator[i].cooldown:SetHideCountdownNumbers(false)
                    end
                end
                indicator[i].cooldown:SetScript("OnCooldownDone", function()
                    indicator[i]:SetCooldown(GetTime(), 13, types[i], "Interface\\Icons\\INV_Misc_QuestionMark", 7)
                    if isMidnightBorderIcon then
                        if indicator[i].duration then indicator[i].duration:Hide() end
                        if indicator[i].cooldown and indicator[i].showDuration then
                            indicator[i].cooldown:SetHideCountdownNumbers(false)
                        end
                    end
                end)
            end)
            indicator[i]:HookScript("OnHide", function()
                indicator[i].cooldown:Hide()
                indicator[i].cooldown:SetScript("OnCooldownDone", nil)
            end)
        end

        --   首領技能驚嘆號 "!": in game it rides on the boss/role group's icons; the preview has
        --   可驅散加號 "+": in game it is decided per aura -- a school THIS spec can dispel -- so
        function indicator:UpdateBadgePreview()
            local ACC = Cell.AuraContainerCore
            if not (ACC and ACC.StyleBossBadge and ACC.StyleDispelBadge) then return end
            local t = self.configs
            local supported = t and Cell.AuraDisplay and Cell.AuraDisplay.IsSupported()
            local filters = t and t["filters"]
            local size = (t and t["size"] and t["size"][1]) or 22
            local bossOn = supported and t["bossBadge"] == true
                and not (filters and filters["bossRole"] == false)
            local dispelOn = supported and t["dispelBadge"] == true

            for i = 1, #self do
                local icon = self[i]
                if icon and icon.textFrame then
                    local boss = bossOn and i == 1
                    if boss then ACC.StyleBossBadge(icon.textFrame, icon, size, icon) end
                    ACC.SetBossBadgeShown(icon.textFrame, boss and true or false)

                    local plus = dispelOn and I.CanDispel(types[i]) and true or false
                    if plus then ACC.StyleDispelBadge(icon.textFrame, icon, size, icon) end
                    ACC.SetDispelBadgeShown(icon.textFrame, plus)
                end
            end
        end

    elseif indicatorName == "privateAuras" then
        indicator.isPrivateAuras = true

        indicator.mask = indicator:CreateMaskTexture()
        indicator.mask:SetTexture("interface/framegeneral/uiframeiconmask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        indicator.mask:SetAllPoints(indicator)

        indicator.icon = indicator:CreateTexture(nil, "ARTWORK")
        indicator.icon:SetAllPoints(indicator)
        indicator.icon:SetTexture(237555)
        indicator.icon:AddMaskTexture(indicator.mask)

        indicator.border = indicator:CreateTexture(nil, "BORDER")
        indicator.border:SetPoint("TOPLEFT", indicator.icon, -1, 0)
        indicator.border:SetPoint("BOTTOMRIGHT", indicator.icon, 1, 0)
        indicator.border:SetTexture([[Interface\Buttons\UI-Debuff-Overlays]])
        indicator.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
        indicator.border:SetVertexColor(0.8, 0, 0)

        indicator.cooldown = CreateFrame("Cooldown", nil, indicator, "CooldownFrameTemplate")
        indicator.cooldown:SetAllPoints(indicator)
        indicator.cooldown:SetReverse(true)
        indicator.cooldown:SetDrawEdge(false)
        indicator.cooldown:SetDrawBling(false)

        local timer
        indicator:HookScript("OnShow", function()
            if timer then timer:Cancel() end
            indicator.cooldown:SetCooldown(GetTime(), 15)
            timer = C_Timer.NewTicker(15, function()
                indicator.cooldown:SetCooldown(GetTime(), 15)
            end)
        end)
        indicator:HookScript("OnHide", function()
            if timer then timer:Cancel() end
        end)

    elseif indicatorName == "targetedSpells" then
        indicator.isTargetedSpells = true
        for _, f in ipairs(indicator) do
            f:HookScript("OnShow", function()
                f:SetCooldown(GetTime(), 3, "Interface\\Icons\\ability_warlock_chaosbolt", 7)
                f.cooldown:SetScript("OnCooldownDone", function()
                    f:SetCooldown(GetTime(), 3, "Interface\\Icons\\ability_warlock_chaosbolt", 7)
                end)
            end)
            f:HookScript("OnHide", function()
                f.cooldown:Hide()
                f.cooldown:SetScript("OnCooldownDone", nil)
            end)
        end

    elseif indicatorName == "targetCounter" then
        indicator:SetCount(3)

    elseif indicatorName == "crowdControls" then
        indicator.isCrowdControls = true
        local spells = {
            {"Magic", "Interface\\Icons\\spell_nature_polymorph"},
            {"Magic", "Interface\\Icons\\spell_shadow_psychicscream"},
            {"", "Interface\\Icons\\spell_nature_earthbind"},
        }
        for i = 1, 3 do
            indicator[i]:HookScript("OnShow", function()
                indicator[i]:SetCooldown(GetTime(), 13, spells[i][1], spells[i][2], 7)
                indicator[i].cooldown:SetScript("OnCooldownDone", function()
                    indicator[i]:SetCooldown(GetTime(), 13, spells[i][1], spells[i][2], 7)
                end)
            end)
            indicator[i]:HookScript("OnHide", function()
                indicator[i].cooldown:Hide()
                indicator[i].cooldown:SetScript("OnCooldownDone", nil)
            end)
        end

    elseif indicatorName == "externalCooldowns" then
        local icons = {135936, 135964, 135966, 237510, 237542}
        for i = 1, #indicator do
            SetOnUpdate(indicator[i], nil, icons[i], 0)
        end
    elseif indicatorName == "defensiveCooldowns" then
        local icons = {135919, 136120, 135841, 132362, 132199}
        for i = 1, #indicator do
            SetOnUpdate(indicator[i], nil, icons[i], 0)
        end
    elseif indicatorName == "offensiveCooldowns" then
        local previewSpells = {1719, 190319, 107574, 375087, 288613}
        for i = 1, #indicator do
            local _, icon = F.GetSpellInfo(previewSpells[i])
            SetOnUpdate(indicator[i], nil, icon or 134400, 0)
        end
    elseif indicatorName == "allCooldowns" then
        local icons = {135936, 136120, 135966, 132362, 237542}
        for i = 1, #indicator do
            SetOnUpdate(indicator[i], nil, icons[i], 0)
        end
    elseif indicatorName == "missingBuffs" then
        local buffs = {135987, 135932, 136078}
        for i = 1, 3 do
            indicator[i]:SetCooldown(0, 0, nil, buffs[i], 0)
        end
    elseif string.find(indicatorName, "indicator") then
        local cfgs = indicator.configs
        local ringColor
        if cfgs and (cfgs["type"] == "icon" or cfgs["type"] == "icons") then
            local c = cfgs["color"]
            ringColor = (type(c) == "table" and type(c[1]) == "number") and c or BUFF_RING_COLOR
        end

        if indicator.indicatorType == "icons" then
            local sample = PreviewIconSampler(cfgs, #indicator)
            for i = 1, #indicator do
                SetOnUpdate(indicator[i], nil, function() return sample(i) end, i, nil, ringColor)
            end
        elseif indicator.indicatorType == "bars" or indicator.indicatorType == "blocks" then
            local colors = {1, 0.26667, 0.4}
            for i = 1, #indicator do
                SetOnUpdate(indicator[i], nil, 134400, i, colors)
            end
        elseif indicator.indicatorType == "text" then
            indicator.isCustomText = true
            SetOnUpdate(indicator, nil, 134400, 5)
            indicator:SetScript("OnShow", function()
                indicator:SetCooldown(GetTime(), 13, nil, 134400, 5)
                indicator.preview.elapsedTime = 0
                C_Timer.After(0.2, function()
                    indicator:SetWidth(indicator.text:GetStringWidth())
                end)
            end)
        elseif indicator.indicatorType == "color" then
            indicator.preview = indicator.preview or CreateFrame("Frame", nil, previewButton)
            indicator.preview:SetAllPoints(indicator)
            SetOnUpdate(indicator)
        elseif indicator.indicatorType == "texture" then
            function indicator:SetFadeOut(fadeOut)
                indicator.fadeOut = fadeOut
                indicator.preview.elapsedTime = 13
            end
            SetOnUpdate(indicator, nil, 134400, 0)
        elseif indicator.indicatorType == "glow" then
            function indicator:SetFadeOut(fadeOut)
                indicator.fadeOut = fadeOut
                indicator.preview.elapsedTime = 13
            end
            hooksecurefunc(indicator, "SetupGlow", function()
                indicator.preview.elapsedTime = 13
            end)
            SetOnUpdate(indicator, nil, 134400, 0)
        elseif indicator.indicatorType == "border" then
            function indicator:SetFadeOut(fadeOut)
                indicator.fadeOut = fadeOut
                indicator.preview.elapsedTime = 13
            end
            local color = {1, 0.26667, 0.4}
            SetOnUpdate(indicator, nil, 134400, 0, color)
        elseif cfgs and cfgs["type"] == "icon" then
            local sample = PreviewIconSampler(cfgs, 1)
            SetOnUpdate(indicator, nil, function() return sample(1) end, 5, nil, ringColor)
        else
            SetOnUpdate(indicator, nil, 134400, 5, nil, ringColor)
        end
    end
    indicator.init = true
end

local function UpdateIndicators(layout, indicatorName, setting, value, value2)
    if not indicatorsTab:IsShown() then return end

    if not indicatorName then
        if layout == true then
            if not previewButton._indicatorsCreated then
                previewButton._indicatorsCreated = true
                I.CreateDefensiveCooldowns(previewButton)
                I.CreateExternalCooldowns(previewButton)
                I.CreateOffensiveCooldowns(previewButton)
                I.CreateAllCooldowns(previewButton)
                I.CreateDebuffs(previewButton)
            end

            I.RemoveAllCustomIndicators(previewButton)

            for i, t in pairs(currentLayoutTable["indicators"]) do
                local indicator = previewButton.indicators[t["indicatorName"]] or I.CreateIndicator(previewButton, t)
                indicator.configs = t

                InitIndicator(t["indicatorName"])
                if t["position"] then
                    if t["indicatorName"] == "statusText" then
                        indicator:SetPosition(t["position"][1], t["position"][2], t["position"][3])
                    else
                        P.ClearPoints(indicator)
                        local relativeTo = t["position"][2] == "healthBar" and previewButton.widgets.healthBar or previewButton
                        P.Point(indicator, t["position"][1], relativeTo, t["position"][3], t["position"][4], t["position"][5])
                    end
                end
                if t["anchor"] then
                    indicator:SetAnchor(t["anchor"])
                end
                if t["frameLevel"] then
                    indicator:SetFrameLevel(indicator:GetParent():GetFrameLevel()+t["frameLevel"])
                end
                if t["size"] then
                    if t["indicatorName"] == "debuffs" then
                        indicator:SetSize(t["size"][1], t["size"][2])
                    else
                        P.Size(indicator, t["size"][1], t["size"][2])
                    end
                end
                if t["thickness"] then
                    indicator:SetThickness(t["thickness"])
                    if t["indicatorName"] == "healthThresholds" then
                        indicator:UpdateThresholdsPreview()
                    end
                end
                if t["textWidth"] then
                    indicator:UpdateTextWidth(t["textWidth"])
                end
                if t["border"] then
                    indicator:SetBorder(t["border"])
                end
                if t["height"] then
                    P.Height(indicator, t["height"])
                end
                if t["alpha"] then
                    indicator:SetAlpha(t["alpha"])
                end
                if t["num"] then
                    for i, frame in ipairs(indicator) do
                        if i <= t["num"] then
                            frame:Show()
                        else
                            frame:Hide()
                        end
                    end
                    if indicator.UpdateSize then indicator:UpdateSize(t["num"]) end
                end
                if t["format"] then
                    indicator:SetFormat(t["format"])
                    if t["indicatorName"] == "healthText" then
                        indicator:SetValue(213777, 300000, 65535, 88127)
                    elseif t["indicatorName"] == "powerText" then
                        indicator:SetValue(250000, 500000)
                    end
                end
                if t["numPerLine"] then
                    indicator:SetNumPerLine(t["numPerLine"])
                end
                if t["spacing"] then
                    indicator:SetSpacing(t["spacing"])
                end
                if t["orientation"] then
                    indicator:SetOrientation(t["orientation"])
                end
                if t["font"] then
                    indicator:SetFont(unpack(t["font"]))
                end
                if t["color"] then
                    if t["indicatorName"] == "nameText" or t["indicatorName"] == "healthText" or t["indicatorName"] == "powerText" then
                        indicator:UpdatePreviewColor(t["color"])
                    else
                        indicator:SetColor(unpack(t["color"]))
                    end
                end
                if t["colors"] then
                    indicator:SetColors(t["colors"])
                end
                if indicator.SetPandemicColor then
                    indicator:SetPandemicColor(t["pandemicColor"])
                end
                if indicator.SetDurationColors then
                    indicator:SetDurationColors(t["durationColor"])
                end
                if type(t["showGroupNumber"]) == "boolean" then
                    indicator:ShowGroupNumber(t["showGroupNumber"])
                end
                if t["vehicleNamePosition"] then
                    indicator:UpdateVehicleNamePosition(t["vehicleNamePosition"])
                end
                if type(t["showTimer"]) == "boolean" then
                    indicator:SetShowTimer(t["showTimer"])
                end
                if type(t["showBackground"]) == "boolean" then
                    indicator:ShowBackground(t["showBackground"])
                end
                if t["roleTexture"] then
                    indicator:SetRoleTexture(t["roleTexture"])
                    indicator:SetRole(indicator.roles[indicator.role])
                end
                if t["texture"] then
                    indicator:SetTexture(t["texture"])
                end
                if indicator.ShowAnimation then
                    if type(t["animationStyle"]) == "string" then
                        indicator:ShowAnimation(t["animationStyle"])
                    elseif type(t["showAnimation"]) == "boolean" then
                        indicator:ShowAnimation(t["showAnimation"])
                    end
                end
                if indicator.SetBorderColor then
                    indicator:SetBorderColor(t["borderColor"])
                end
                if type(t["showDuration"]) == "boolean" or type(t["showDuration"]) == "number" then
                    indicator:ShowDuration(t["showDuration"])
                end
                if type(t["showStack"]) == "boolean" then
                    indicator:ShowStack(t["showStack"])
                end
                if t["duration"] then
                    indicator:SetDuration(t["duration"])
                end
                if t["stack"] then
                    indicator:SetStack(t["stack"])
                end
                if t["speed"] then
                    indicator:SetSpeed(t["speed"])
                end
                if t["highlightType"] then
                    indicator:UpdateHighlight(t["highlightType"])
                end
                if t["iconStyle"] then
                    indicator:SetIconStyle(t["iconStyle"])
                    indicator.init = false
                    InitIndicator(t["indicatorName"])
                end
                if t["privateAuraOptions"] then
                    indicator.cooldown:SetDrawSwipe(t["privateAuraOptions"][1])
                    indicator.cooldown:SetHideCountdownNumbers(not (t["privateAuraOptions"][1] and t["privateAuraOptions"][2]))
                end
                if t["glowOptions"] then
                    indicator:SetupGlow(t["glowOptions"])
                end
                -- glow timing (every indicator with a 發光 section; the preview approximates
                if indicator.SetGlowTiming then
                    indicator:SetGlowTiming(t["glowTiming"])
                end
                if type(t["fadeOut"]) == "boolean" then
                    indicator:SetFadeOut(t["fadeOut"])
                end
                if t["shape"] then
                    indicator:SetShape(t["shape"])
                end
                if type(t["smooth"]) == "boolean" then
                    indicator:EnableSmooth(t["smooth"])
                end
                if indicator.UpdateBadgePreview then
                    indicator:UpdateBadgePreview()
                end

                indicator.enabled = t["enabled"]
            end
            B.UpdatePixelPerfect(previewButton, true)
        end
    else
        local indicator = previewButton.indicators[indicatorName]
        if setting == "enabled" then
            indicator.enabled = value
        elseif setting == "position" then
            if indicatorName == "statusText" then
                indicator:SetPosition(value[1], value[2], value[3])
            else
                P.ClearPoints(indicator)
                local relativeTo = value[2] == "healthBar" and previewButton.widgets.healthBar or previewButton
                P.Point(indicator, value[1], relativeTo, value[3], value[4], value[5])
            end
            if indicator.indicatorType == "icons" then
                indicator:SetOrientation(indicator.orientation)
            end
        elseif setting == "anchor" then
            indicator:SetAnchor(value)
        elseif setting == "frameLevel" then
            indicator:SetFrameLevel(indicator:GetParent():GetFrameLevel()+value)
        elseif setting == "size" then
            P.Size(indicator, value[1], value[2])
            ListHighlightFn(selected)
        elseif setting == "size-border" then
            P.Size(indicator, value[1], value[2])
            indicator:SetBorder(value[3])
            if indicator.UpdateBadgePreview then indicator:UpdateBadgePreview() end
        elseif setting == "raidDebuffFilters" then
            if indicator.UpdateBadgePreview then indicator:UpdateBadgePreview() end
        elseif setting == "thickness" then
            indicator:SetThickness(value)
            if indicatorName == "healthThresholds" then
                indicator:UpdateThresholdsPreview()
            end
        elseif setting == "height" then
            P.Height(indicator, value)
        elseif setting == "textWidth" then
            indicator:UpdateTextWidth(value)
        elseif setting == "alpha" then
            indicator:SetAlpha(value)
        elseif setting == "num" then
            for i, frame in ipairs(indicator) do
                if i <= value then
                    frame:Show()
                else
                    frame:Hide()
                end
                if indicator.UpdateSize then indicator:UpdateSize(value) end
            end
        elseif setting == "numPerLine" then
            indicator:SetNumPerLine(value)
        elseif setting == "format" then
            indicator:SetFormat(value)
            if indicatorName == "healthText" then
                indicator:SetValue(213777, 300000, 65535, 88127)
            elseif indicatorName == "powerText" then
                indicator:SetValue(250000, 500000)
            end
        elseif setting == "spacing" then
            indicator:SetSpacing(value)
        elseif setting == "orientation" then
            indicator:SetOrientation(value)
        elseif setting == "font" then
            indicator:SetFont(unpack(value))
            if indicator.isCustomText and indicator.enabled then
                indicator:Hide()
                indicator:Show()
            end
        elseif setting == "color" then
            if indicatorName == "nameText" or indicatorName == "healthText" or indicatorName == "powerText" then
                indicator:UpdatePreviewColor(value)
            else
                indicator:SetColor(unpack(value))
            end
        elseif setting == "colors" then
            indicator:SetColors(value)
            indicator.preview.elapsedTime = 13
        elseif setting == "durationColor" and indicator.SetDurationColors then
            indicator:SetDurationColors(value)
            indicator.preview.elapsedTime = 13
        elseif setting == "pandemicColor" and indicator.SetPandemicColor then
            indicator:SetPandemicColor(value)
            indicator.preview.elapsedTime = 13
        elseif setting == "glowTiming" and indicator.SetGlowTiming then
            indicator:SetGlowTiming(value)
            RestartPreview(indicator)
        elseif setting == "vehicleNamePosition" then
            indicator:UpdateVehicleNamePosition(value)
        elseif setting == "statusColors" then
            if indicator.enabled then
                indicator:Hide()
                indicator:Show()
            end
        elseif setting == "roleTexture" then
            indicator:SetRoleTexture(value)
            indicator:SetRole(indicator.roles[indicator.role])
        elseif setting == "texture" then
            indicator:SetTexture(value)
        elseif setting == "duration" then
            if indicator.enabled then
                indicator:Hide()
                indicator:Show()
            end
        elseif setting == "stack" then
            indicator:SetStack(value)
            if indicator.enabled then
                indicator:Hide()
                indicator:Show()
            end
        elseif setting == "highlightType" then
            indicator:UpdateHighlight(value)
            indicator.init = false
            InitIndicator(indicatorName)
        elseif setting == "thresholds" then
            indicator:UpdateThresholdsPreview()
        elseif setting == "showDuration" then
            indicator:ShowDuration(value)
            if indicator.enabled then
                indicator:Hide()
                indicator:Show()
            end
        elseif setting == "animationStyle" then
            if indicator.ShowAnimation then
                indicator:ShowAnimation(value)
                if indicator.enabled then
                    indicator:Hide()
                    indicator:Show()
                end
            end
        elseif setting == "borderColor" then
            if indicator.SetBorderColor then
                indicator:SetBorderColor(value)
                if indicator.enabled then
                    indicator:Hide()
                    indicator:Show()
                end
            end
        elseif setting == "privateAuraOptions" then
            indicator.cooldown:SetDrawSwipe(value[1])
            indicator.cooldown:SetHideCountdownNumbers(not (value[1] and value[2]))
        elseif setting == "speed" then
            indicator:SetSpeed(value)
        elseif setting == "shape" then
            indicator:SetShape(value)
        elseif setting == "glowOptions" then
            indicator:SetupGlow(value)
            if indicator.SetCooldown then
                indicator:SetCooldown(GetTime(), 13)
            else
                RestartPreview(indicator)
            end
        elseif setting == "iconStyle" then
            indicator:SetIconStyle(value)
            indicator.init = false
            InitIndicator(indicatorName)
        elseif setting == "checkbutton" then
            if value == "showGroupNumber" then
                indicator:ShowGroupNumber(value2)
            elseif value == "showTimer" then
                indicator:SetShowTimer(value2)
                indicator:Hide()
                indicator:Show()
            elseif value == "showBackground" then
                indicator:ShowBackground(value2)
            elseif value == "showAnimation" then
                indicator:ShowAnimation(value2)
                if indicator.enabled then
                    indicator:Hide()
                    indicator:Show()
                end
            elseif value == "showStack" then
                indicator:ShowStack(value2)
            elseif value == "fadeOut" then
                indicator:SetFadeOut(value2)
            elseif value == "smooth" then
                indicator:EnableSmooth(value2)
            elseif value == "bossBadge" or value == "dispelBadge" then
                if indicator.UpdateBadgePreview then indicator:UpdateBadgePreview() end
            end
        elseif setting == "create" then
            indicator = I.CreateIndicator(previewButton, value)
            indicator.configs = value

            if value["position"] then
                P.ClearPoints(indicator)
                local relativeTo = value["position"][2] == "healthBar" and previewButton.widgets.healthBar or previewButton
                P.Point(indicator, value["position"][1], relativeTo, value["position"][3], value["position"][4], value["position"][5])
            end
            if value["anchor"] then
                indicator:SetAnchor(value["anchor"])
            end
            if value["size"] then
                P.Size(indicator, value["size"][1], value["size"][2])
            end
            if value["thickness"] then
                indicator:SetThickness(value["thickness"])
            end
            if value["frameLevel"] then
                indicator:SetFrameLevel(indicator:GetParent():GetFrameLevel()+value["frameLevel"])
            end
            if value["num"] then
                for i, frame in ipairs(indicator) do
                    if i <= value["num"] then
                        frame:Show()
                    else
                        frame:Hide()
                    end
                end
                if indicator.UpdateSize then indicator:UpdateSize(value["num"]) end
            end
            if value["numPerLine"] then
                indicator:SetNumPerLine(value["numPerLine"])
            end
            if value["spacing"] then
                indicator:SetSpacing(value["spacing"])
            end
            if value["orientation"] then
                indicator:SetOrientation(value["orientation"])
            end
            if value["font"] then
                indicator:SetFont(unpack(value["font"]))
            end
            if value["color"] then
                indicator:SetColor(unpack(value["color"]))
            end
            if value["colors"] then
                indicator:SetColors(value["colors"])
            end
            if indicator.SetPandemicColor then
                indicator:SetPandemicColor(value["pandemicColor"])
            end
            if value["texture"] then
                indicator:SetTexture(value["texture"])
            end
            if type(value["showDuration"]) ~= "nil" then
                indicator:ShowDuration(value["showDuration"])
            end
            if indicator.SetBorderColor then
                indicator:SetBorderColor(value["borderColor"])
            end
            if indicator.ShowAnimation then
                if type(value["animationStyle"]) == "string" then
                    indicator:ShowAnimation(value["animationStyle"])
                elseif type(value["showAnimation"]) == "boolean" then
                    indicator:ShowAnimation(value["showAnimation"])
                end
            end
            if type(value["showStack"]) ~= "nil" then
                indicator:ShowStack(value["showStack"])
            end
            if value["duration"] then
                indicator:SetDuration(value["duration"])
            end
            if value["stack"] then
                indicator:SetStack(value["stack"])
            end
            if type(value["fadeOut"]) == "boolean" then
                indicator:SetFadeOut(value["fadeOut"])
            end
            if value["glowOptions"] then
                indicator:SetupGlow(value["glowOptions"])
            end
            if indicator.SetGlowTiming then
                indicator:SetGlowTiming(value["glowTiming"])
            end
            InitIndicator(indicatorName)
            indicator:Show()
            indicator.enabled = true
        elseif setting == "remove" then
            if indicator.preview then
                indicator.preview:SetParent(nil)
                indicator.preview:Hide()
                indicator.preview = nil
            end
            I.RemoveIndicator(previewButton, indicatorName, value)
        end
    end
end
Cell.RegisterCallback("UpdateIndicators", "PreviewButton_UpdateIndicators", UpdateIndicators)

Cell.RegisterCallback("DispellableChanged", "PreviewButton_DispellableChanged", function()
    local ind = previewButton and previewButton.indicators and previewButton.indicators.raidDebuffs
    if ind and ind.UpdateBadgePreview then ind:UpdateBadgePreview() end
end)

local layoutDropdown, LoadLayoutDropdown, LoadSyncDropdown

local function CreateLayoutPane()
    local layoutPane = Cell.CreateTitledPane(indicatorsTab, L["Layout"], 136, 50)
    layoutPane:SetPoint("TOPLEFT", indicatorsTab, "TOPLEFT", 5, -5)

    layoutDropdown = Cell.CreateDropdown(layoutPane, 136)
    layoutDropdown:SetPoint("TOPLEFT", 0, -25)
end

LoadLayoutDropdown = function()
    local indices = {}
    for name, _ in pairs(CellDB["layouts"]) do
        if name ~= "default" then
            tinsert(indices, name)
        end
    end
    table.sort(indices)
    tinsert(indices, 1, "default")

    local items = {}
    for _, value in pairs(indices) do
        table.insert(items, {
            ["text"] = value == "default" and _G.DEFAULT or value,
            ["onClick"] = function()
                currentLayout = value
                currentLayoutTable = CellDB["layouts"][value]

                LoadSyncDropdown()
                UpdateIndicators(true)
                UpdatePreviewButton()
                LoadIndicatorList()
                listButtons[1]:Click()
            end,
        })
    end
    layoutDropdown:SetItems(items)
end

local syncDropdown, syncStatus
local masters, slaves = {}, {}

local function ColorName(layout)
    if layout == currentLayout then
        if layout == "default" then
            return "|cffff0066".._G.DEFAULT.."|r"
        else
            return "|cffff0066"..layout.."|r"
        end
    end

    if layout == "default" then
        return _G.DEFAULT
    end

    return layout
end

local function UpdateSyncedLayouts()
    for slave, master in pairs(slaves) do
        if CellDB["layouts"][slave] then
            CellDB["layouts"][slave]["indicators"] = F.Copy(CellDB["layouts"][slave]["indicators"])
        end
    end

    wipe(masters)
    wipe(slaves)

    for layout, t in pairs(CellDB["layouts"]) do
        local master = t["syncWith"]
        if master then
            if CellDB["layouts"][master] then
                if not masters[master] then masters[master] = {} end
                masters[master][layout] = true
                slaves[layout] = master
            else
                t["syncWith"] = nil
            end
        end
    end

    for slave, master in pairs(slaves) do
        CellDB["layouts"][slave]["indicators"] = CellDB["layouts"][master]["indicators"]
    end

    if F.Getn(masters) == 0 then
        syncStatus:Hide()
    else
        local text = ""
        for master, t in pairs(masters) do
            text = text..ColorName(master).."\n"
            for slave in pairs(t) do
                text = text.."  - "..ColorName(slave).."\n"
            end
        end
        for layout in pairs(CellDB["layouts"]) do
            if not masters[layout] and not slaves[layout] then
                text = text..ColorName(layout).."\n"
            end
        end

        syncStatus:SetText(text)
        syncStatus:Show()
    end
end

function F.GetNotifiedLayoutName(layout)
    local masterOfCurrentlyEnabled = slaves[Cell.vars.currentLayout]
    if masterOfCurrentlyEnabled then
        if layout == masterOfCurrentlyEnabled or slaves[layout] == masterOfCurrentlyEnabled then
            return Cell.vars.currentLayout
        end
    end

    local slaves = masters[Cell.vars.currentLayout]
    if slaves then
        if slaves[layout] then
            return Cell.vars.currentLayout
        end
    end

    return layout
end

LoadSyncDropdown = function()
    UpdateSyncedLayouts()

    if masters[currentLayout] then
        syncDropdown:SetItems({
            {
                ["text"] = L["None"],
                ["value"] = "none",
            }
        })
        syncDropdown:SetSelectedValue("none")
        syncDropdown:SetEnabled(false)
    else
        local indices = {}
        for layout, _ in pairs(CellDB["layouts"]) do
            if layout ~= currentLayout and layout ~= "default" and not slaves[layout] then
                tinsert(indices, layout)
            end
        end
        table.sort(indices)

        if currentLayout ~= "default" and not slaves["default"] then
            tinsert(indices, 1, "default")
        end

        local items = {}
        for _, layout in ipairs(indices) do
            tinsert(items, {
                ["text"] = layout == "default" and _G.DEFAULT or layout,
                ["value"] = layout,
                ["onClick"] = function()
                    local popup = Cell.CreateConfirmPopup(indicatorsTab, 200, L["All indicators of %s will be replaced with those in %s"]:format("|cffff0066"..(currentLayout == "default" and _G.DEFAULT or currentLayout).."|r", "|cffff0066"..(layout == "default" and _G.DEFAULT or layout).."|r"), function(self)
                        currentLayoutTable["syncWith"] = layout
                        UpdateSyncedLayouts()
                        Cell.Fire("UpdateIndicators", currentLayout)
                        UpdateIndicators(true)
                        LoadIndicatorList()
                        listButtons[1]:Click()
                    end, function()
                        syncDropdown:SetSelectedValue("none")
                    end, true)
                    popup:SetPoint("TOPLEFT", 117, -117)
                end
            })
        end

        tinsert(items, 1, {
            ["text"] = L["None"],
            ["value"] = "none",
            ["onClick"] = function()
                currentLayoutTable["syncWith"] = nil
                UpdateSyncedLayouts()
                Cell.Fire("UpdateIndicators", currentLayout)
                UpdateIndicators(true)
                LoadIndicatorList()
                listButtons[1]:Click()
            end
        })

        syncDropdown:SetItems(items)
        syncDropdown:SetSelectedValue(currentLayoutTable["syncWith"] or "none")
        syncDropdown:SetEnabled(true)
    end
end

local function CreateSyncPane()
    local syncPane = Cell.CreateTitledPane(indicatorsTab, L["Sync With"], 136, 50)
    syncPane:SetPoint("TOPLEFT", 5, -60)

    local syncTip = Cell.CreateButton(syncPane, nil, "accent-hover", {17, 17}, nil, nil, nil, nil, nil, L["Indicator Sync"], L["syncTips"])
    syncTip:SetPoint("TOPRIGHT")
    syncTip.tex = syncTip:CreateTexture(nil, "ARTWORK")
    syncTip.tex:SetAllPoints(syncTip)
    syncTip.tex:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\info2.tga")

    syncDropdown = Cell.CreateDropdown(syncPane, 136)
    syncDropdown:SetPoint("TOPLEFT", 0, -25)

    syncStatus = CreateFrame("Frame", "CellIndicatorsSyncStatus", indicatorsTab, "BackdropTemplate")
    Cell.StylizeFrame(syncStatus, nil, Cell.GetAccentColorTable())
    syncStatus:SetSize(150, 30)
    syncStatus:SetPoint("TOPRIGHT", syncPane, "TOPLEFT", -10, 3)

    syncStatus.title = syncStatus:CreateFontString(nil, "OVERLAY", "CELL_FONT_CLASS_TITLE")
    syncStatus.title:SetText(L["Sync Status"])
    syncStatus.title:SetPoint("BOTTOMLEFT", syncStatus, "TOPLEFT", 5, -18)

    syncStatus.text = syncStatus:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    syncStatus.text:SetPoint("TOPLEFT", syncStatus.title, "BOTTOMLEFT", 5, -5)
    syncStatus.text:SetJustifyH("LEFT")
    syncStatus.text:SetSpacing(3)

    function syncStatus:SetText(text)
        syncStatus.text:SetText(text)

        syncStatus:SetScript("OnUpdate", function()
            syncStatus:SetWidth(math.max(syncStatus.title:GetStringWidth(), syncStatus.text:GetStringWidth()) + 10)
            syncStatus:SetHeight(syncStatus.title:GetStringHeight() + syncStatus.text:GetStringHeight() + 15)
            syncStatus:SetScript("OnUpdate", nil)
        end)
    end
end

local listFrame, renameBtn, deleteBtn

local typeItems = {
    {
        ["text"] = L["Icons"],
        ["value"] = "icons",
    },
    {
        ["text"] = L["Icon"],
        ["value"] = "icon",
    },
    {
        ["text"] = L["Blocks"],
        ["value"] = "blocks",
    },
    {
        ["text"] = L["Block"],
        ["value"] = "block",
    },
    {
        ["text"] = L["Rect"],
        ["value"] = "rect",
    },
    {
        ["text"] = L["Bars"],
        ["value"] = "bars",
    },
    {
        ["text"] = L["Bar"],
        ["value"] = "bar",
    },
    {
        ["text"] = L["Overlay"],
        ["value"] = "overlay",
    },
    {
        ["text"] = L["Color"],
        ["value"] = "color",
    },
    {
        ["text"] = L["Text"],
        ["value"] = "text",
    },
    {
        ["text"] = L["Glow"],
        ["value"] = "glow",
    },
    {
        ["text"] = L["Border"],
        ["value"] = "border",
    },
    {
        ["text"] = L["Texture"],
        ["value"] = "texture",
    },
}

local auraTypeItems = {
    {
        ["text"] = L["Buff"],
        ["value"] = "buff",
    },
    {
        ["text"] = L["Debuff"],
        ["value"] = "debuff",
    },
}

local function CreateListPane()
    local listPane = Cell.CreateTitledPane(indicatorsTab, L["Indicators"], 136, 487)
    listPane:SetPoint("TOPLEFT", 5, -115)

    listFrame = Cell.CreateFrame("IndicatorsTab_ListFrame", listPane)
    listFrame:SetPoint("TOPLEFT", 0, -25)
    listFrame:SetPoint("BOTTOMRIGHT", 0, 43)
    listFrame:Show()

    Cell.CreateScrollFrame(listFrame)
    listFrame.scrollFrame:SetScrollStep(19)

    local createBtn = Cell.CreateButton(listPane, nil, "green-hover", {46, 20}, nil, nil, nil, nil, nil, L["Create"])
    createBtn:SetPoint("TOPLEFT", listFrame, "BOTTOMLEFT", 0, -4)
    createBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\create", {16, 16}, {"CENTER", 0, 0})
    createBtn:SetScript("OnClick", function()
        local popup = Cell.CreateConfirmPopup(indicatorsTab, 220, L["Create new indicator"], function(self)
            local name = strtrim(self.editBox:GetText())
            local indicatorType, indicatorAuraType = self.dropdown1:GetSelected(), self.dropdown2:GetSelected()

            local last = #currentLayoutTable["indicators"]
            local index = currentLayoutTable["indicators"][last]["indicatorName"]:match("%d+")
            index = index and tonumber(index) or 0
            index = index + 1

            local indicatorName = "indicator" .. index
            last = last + 1

            tinsert(currentLayoutTable["indicators"], I.GetDefaultCustomIndicatorTable(name, indicatorName, indicatorType, indicatorAuraType))
            Cell.Fire("UpdateIndicators", F.GetNotifiedLayoutName(currentLayout), indicatorName, "create", currentLayoutTable["indicators"][last])

            LoadIndicatorList()
            listButtons[last]:Click()

            if last > 15 then
                listFrame.scrollFrame:ScrollToBottom()
            end

        end, nil, true, true, 2)
        popup:SetPoint("TOPLEFT", 117, -187)
        popup.dropdown1:SetItems(typeItems)
        popup.dropdown1:SetSelectedItem(1)
        popup.dropdown2:SetItems(auraTypeItems)
        popup.dropdown2:SetSelectedItem(1)
    end)
    Cell.RegisterForCloseDropdown(createBtn)

    renameBtn = Cell.CreateButton(listPane, nil, "blue-hover", {46, 20}, nil, nil, nil, nil, nil, L["Rename"])
    renameBtn:SetPoint("TOPLEFT", createBtn, "TOPRIGHT", P.Scale(-1), 0)
    renameBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\rename", {16, 16}, {"CENTER", 0, 0})
    renameBtn:SetEnabled(false)
    renameBtn:SetScript("OnClick", function()
        local t = currentLayoutTable["indicators"][selected]
        local name = I.GetIndicatorName(t)
        local popup = Cell.CreateConfirmPopup(indicatorsTab, 200, L["Rename indicator"].."\n"..name, function(self)
            local newName = strtrim(self.editBox:GetText())
            currentLayoutTable["indicators"][selected]["name"] = newName
            currentLayoutTable["indicators"][selected]["nameKey"] = nil
            listButtons[selected]:SetText(newName)
        end, nil, true, true)
        popup:SetPoint("TOPLEFT", 117, -187)
    end)
    Cell.RegisterForCloseDropdown(renameBtn)

    deleteBtn = Cell.CreateButton(listPane, nil, "red-hover", {46, 20}, nil, nil, nil, nil, nil, L["Delete"])
    deleteBtn:SetPoint("TOPLEFT", renameBtn, "TOPRIGHT", P.Scale(-1), 0)
    deleteBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\trash", {16, 16}, {"CENTER", 0, 0})
    deleteBtn:SetEnabled(false)
    deleteBtn:SetScript("OnClick", function()
        local name = I.GetIndicatorName(currentLayoutTable["indicators"][selected])
        local indicatorName = currentLayoutTable["indicators"][selected]["indicatorName"]
        local auraType = currentLayoutTable["indicators"][selected]["auraType"]

        local popup = Cell.CreateConfirmPopup(indicatorsTab, 200, L["Delete indicator"].."?\n"..name, function(self)
            Cell.Fire("UpdateIndicators", F.GetNotifiedLayoutName(currentLayout), indicatorName, "remove", auraType)
            tremove(currentLayoutTable["indicators"], selected)
            LoadIndicatorList()
            listButtons[1]:Click()
        end, nil, true)
        popup:SetPoint("TOPLEFT", 117, -187)
    end)
    Cell.RegisterForCloseDropdown(deleteBtn)

    local importBtn = Cell.CreateButton(listPane, nil, "accent-hover", {46, 20}, nil, nil, nil, nil, nil, L["Import"], L["Custom indicators will not be overwritten, even with same name"])
    importBtn:SetPoint("TOPLEFT", createBtn, "BOTTOMLEFT", 0, P.Scale(1))
    importBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\import", {16, 16}, {"TOPLEFT", 14, -2})
    importBtn:SetScript("OnClick", function()
        F.ShowIndicatorsImportFrame(currentLayout)
    end)
    Cell.RegisterForCloseDropdown(importBtn)

    local exportBtn = Cell.CreateButton(listPane, nil, "accent-hover", {46, 20}, nil, nil, nil, nil, nil, L["Export"])
    exportBtn:SetPoint("TOPLEFT", importBtn, "TOPRIGHT", P.Scale(-1), 0)
    exportBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\export", {16, 16}, {"TOPLEFT", 14, -2})
    exportBtn:SetScript("OnClick", function()
        F.ShowIndicatorsExportFrame(currentLayout)
    end)
    Cell.RegisterForCloseDropdown(exportBtn)

    local copyBtn = Cell.CreateButton(listPane, nil, "accent-hover", {46, 20}, nil, nil, nil, nil, nil, L["Copy"], L["Copy indicators from one layout to another"], L["Custom indicators will not be overwritten, even with same name"])
    copyBtn:SetPoint("TOPLEFT", exportBtn, "TOPRIGHT", P.Scale(-1), 0)
    copyBtn:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\copy", {16, 16}, {"TOPLEFT", 14, -2})
    copyBtn:SetScript("OnClick", function()
        F.ShowIndicatorsCopyFrame()
    end)
    Cell.RegisterForCloseDropdown(copyBtn)
end

local settingsFrame

local function CreateSettingsPane()
    local settingsPane = Cell.CreateTitledPane(indicatorsTab, L["Indicator Settings"], 274, 597)
    settingsPane:SetPoint("TOPLEFT", 153, P.Scale(-5))

    settingsFrame = Cell.CreateFrame("IndicatorsTab_SettingsFrame", settingsPane, 10, 10, true)
    settingsFrame:SetPoint("TOPLEFT", 0, P.Scale(-25))
    settingsFrame:SetPoint("BOTTOMRIGHT")
    settingsFrame:Show()

    Cell.CreateScrollFrame(settingsFrame)
    settingsFrame.scrollFrame:SetScrollStep(50)
end

local indicatorSettings
local DEBUFFS_TOOLTIP1 = L["This will make these icons not click-through-able"].."|"..L["Tooltips need to be enabled in General tab"]
local DEBUFFS_TOOLTIP2 = L["This will make these icons not click-through-able"]
local midnightDurationFont = Cell.isMidnight and "font-noOffset:durationFont" or "font2:durationFont"
if Cell.isRetail or Cell.isMists then
    indicatorSettings = {
        ["nameText"] = {"enabled", "color-class", "textWidth", "checkbutton:showGroupNumber", "vehicleNamePosition", "position", "frameLevel", "font-noOffset"},
        ["statusText"] = {"enabled", "checkbutton:showTimer", "checkbutton2:showBackground", "statusColors", "statusPosition", "frameLevel", "font-noOffset"},
        ["healthText"] = {"|cffff7727"..L["MODERATE CPU USAGE"], "enabled", "healthFormat", "position", "frameLevel", "font-noOffset"},
        ["powerText"] = {"enabled", "color-power", "powerFormat", "powerTextFilters", "position", "frameLevel", "font-noOffset"},
        ["statusIcon"] = {
            "|TInterface\\LFGFrame\\LFG-Eye:18:18:0:0:512:256:72:120:72:120|t "..
            "|TInterface\\RaidFrame\\Raid-Icon-Rez:18:18|t "..
            "|TInterface\\TargetingFrame\\UI-PhasingIcon:18:18:0:0:31:31:3:28:3:28|t "..
            "|A:nameplates-icon-flag-horde:18:18|a "..
            "|A:nameplates-icon-flag-alliance:18:18|a "..
            "|A:nameplates-icon-orb-blue:18:18|a "..
            "|A:nameplates-icon-orb-green:18:18|a "..
            "|A:nameplates-icon-orb-orange:18:18|a "..
            "|A:nameplates-icon-orb-purple:18:18|a ", "enabled", "size-square", "position", "frameLevel"},
        ["roleIcon"] = {"enabled", "checkbutton:hideDamager", "size-square", "roleTexture", "position", "frameLevel"},
        ["leaderIcon"] = {"enabled", "checkbutton:hideInCombat", "size-square", "position"},
        ["combatIcon"] = {"enabled", "checkbutton:onlyEnableNotInCombat", "size-square", "position", "frameLevel"},
        ["readyCheckIcon"] = {"enabled", "size-square", "position", "frameLevel"},
        ["playerRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["targetRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["aggroBlink"] = {"enabled", "size", "position", "frameLevel"},
        ["aggroBorder"] = {"enabled", "thickness", "frameLevel"},
        ["aggroBar"] = {"enabled", "size", "position", "frameLevel"},
        ["shieldBar"] = {"enabled", "checkbutton:onlyShowOvershields", "color-alpha", "height", "shieldBarPosition", "frameLevel"},
        ["externalCooldowns"] = Cell.isMidnight
            and {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInExternals", "borderColor", "animationStyle", "glowSection", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText:color", midnightDurationFont}
            or {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInExternals", "customExternals", "borderColor", "animationStyle", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["defensiveCooldowns"] = Cell.isMidnight
            and {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInDefensives", "borderColor", "animationStyle", "glowSection", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText:color", midnightDurationFont}
            or {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInDefensives", "customDefensives", "borderColor", "animationStyle", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["offensiveCooldowns"] = Cell.isMidnight
            and {"|cffb7b7b7"..L["Show major damage cooldowns, so you can see who is bursting."], "enabled", "builtInOffensives", "customOffensives", "borderColor", "animationStyle", "glowSection", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText:color", midnightDurationFont}
            or {"|cffb7b7b7"..L["Show major damage cooldowns, so you can see who is bursting."], "enabled", "builtInOffensives", "customOffensives", "borderColor", "animationStyle", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["allCooldowns"] = {"enabled", "borderColor", "animationStyle", "glowSection", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText:color", midnightDurationFont},
        ["tankActiveMitigation"] = {"|cffb7b7b7"..I.GetTankActiveMitigationString(), "enabled", "color-class", "size", "position", "frameLevel"},
        ["dispels"] = {"enabled", "dispelFilters", "highlightType", "dispelBlacklist", "iconStyle", "orientation", "size-square", "position", "frameLevel"},
        ["debuffs"] = {"enabled", "checkbutton:dispellableByMe", "checkbutton2:excludeImportant", "checkbutton3:showTooltip:"..L["showTooltipTips"], "debuffBlacklist", "borderColor", "animationStyle", "size", "num:10", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["raidDebuffs"] = {"|cffb7b7b7"..L["You can config debuffs in %s"]:format(Cell.GetAccentColorString()..L["Raid Debuffs"].."|r"), "enabled", "raidDebuffFilters", "checkbutton3:bossBadge:"..L["bossBadgeTips"], "checkbutton4:dispelBadge:"..L["dispelBadgeTips"], "checkbutton:onlyShowTopGlow", "checkbutton2:showTooltip:"..L["showTooltipTips"], "borderColor", "animationStyle", "size-border", "num:3", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["privateAuras"] = {"|cffb7b7b7"..L["Due to restrictions of the private aura system, this indicator can only use Blizzard style."], "enabled", "size-square", "position", "frameLevel"},
        ["targetedSpells"] = {"enabled", "checkbutton:showAllSpells:"..L["Glow is only available to the spells in the list below"], "targetedSpellsDisplayMode", "targetedSpellsList", "targetedSpellsGlow", "size-border", "num:3", "orientation", "position", "frameLevel", "font"},
        ["targetCounter"] = {"|cffff2727"..L["HIGH CPU USAGE"].."!|r |cffb7b7b7"..L["Check all visible enemy nameplates."], "enabled", "targetCounterFilters", "color", "position", "frameLevel", "font-noOffset"},
        ["crowdControls"] = {"enabled", "builtInCrowdControls", "customCrowdControls", "borderColor", "animationStyle", "size-border", "num:3", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["actions"] = {"|cffb7b7b7"..L["Play animation when the unit uses a specific spell/item. The list is global shared, not layout-specific."], "enabled", "actionsPreview", "actionsList"},
        ["healthThresholds"] = {"enabled", "thresholds", "thickness"},
        ["missingBuffs"] = {"|cffb7b7b7"..(L["%s in Utilities must be enabled to make this indicator work."]:format(Cell.GetAccentColorString()..L["Buff Tracker"].."|r")), "enabled", "size-square", "orientation", "position", "frameLevel"},
    }

    if Cell.isMists then
        indicatorSettings["powerWordShield"] = {"enabled", "checkbutton:shieldByMe", "shape", "size-square", "position", "frameLevel"}
    end

elseif Cell.isCata or Cell.isWrath then
    indicatorSettings = {
        ["nameText"] = {"enabled", "color-class", "textWidth", "checkbutton:showGroupNumber", "vehicleNamePosition", "position", "frameLevel", "font-noOffset"},
        ["statusText"] = {"enabled", "checkbutton:showTimer", "checkbutton2:showBackground", "statusColors", "statusPosition", "frameLevel", "font-noOffset"},
        ["healthText"] = {"|cffff7727"..L["MODERATE CPU USAGE"], "enabled", "healthFormat", "position", "frameLevel", "font-noOffset"},
        ["powerText"] = {"enabled", "color-power", "powerFormat", "powerTextFilters", "position", "frameLevel", "font-noOffset"},
        ["statusIcon"] = {
            "|TInterface\\LFGFrame\\LFG-Eye:18:18:0:0:512:256:72:120:72:120|t "..
            "|TInterface\\RaidFrame\\Raid-Icon-Rez:18:18|t "..
            "|TInterface\\TargetingFrame\\UI-PhasingIcon:18:18:0:0:31:31:3:28:3:28|t "..
            "|A:horde_icon_and_flag-dynamicIcon:18:18|a "..
            "|A:alliance_icon_and_flag-dynamicIcon:18:18|a ", "enabled", "size-square", "position", "frameLevel"},
        ["roleIcon"] = {"enabled", "checkbutton:hideDamager", "size-square", "roleTexture", "position", "frameLevel"},
        ["leaderIcon"] = {"enabled", "checkbutton:hideInCombat", "size-square", "position"},
        ["combatIcon"] = {"enabled", "checkbutton:onlyEnableNotInCombat", "size-square", "position", "frameLevel"},
        ["readyCheckIcon"] = {"enabled", "size-square", "position", "frameLevel"},
        ["playerRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["targetRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["aggroBlink"] = {"enabled", "size", "position", "frameLevel"},
        ["aggroBorder"] = {"enabled", "thickness", "frameLevel"},
        ["aggroBar"] = {"enabled", "size", "position", "frameLevel"},
        ["shieldBar"] = {"enabled", "checkbutton:onlyShowOvershields", "color-alpha", "height", "shieldBarPosition", "frameLevel"},
        ["powerWordShield"] = {L["To show shield value, |cffff2727Glyph of Power Word: Shield|r is required"], "enabled", "checkbutton:shieldByMe", "shape", "size-square", "position", "frameLevel"},
        ["externalCooldowns"] = {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInExternals", "customExternals", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["defensiveCooldowns"] = {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInDefensives", "customDefensives", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["allCooldowns"] = {"enabled", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["dispels"] = {"enabled", "dispelFilters", "highlightType", "dispelBlacklist", "iconStyle", "orientation", "size-square", "position", "frameLevel"},
        ["debuffs"] = {"enabled", "checkbutton:dispellableByMe", "debuffBlacklist", "bigDebuffs", "checkbutton2:showAnimation", "checkbutton3:showTooltip:"..DEBUFFS_TOOLTIP1, "checkbutton4:enableBlacklistShortcut:"..DEBUFFS_TOOLTIP2, "size-normal-big", "num:10", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["raidDebuffs"] = {"|cffb7b7b7"..L["You can config debuffs in %s"]:format(Cell.GetAccentColorString()..L["Raid Debuffs"].."|r"), "enabled", "checkbutton:onlyShowTopGlow", "checkbutton2:showTooltip:"..DEBUFFS_TOOLTIP1, "size-border", "num:3", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["targetedSpells"] = {"enabled", "checkbutton:showAllSpells:"..L["Glow is only available to the spells in the list below"], "targetedSpellsDisplayMode", "targetedSpellsList", "targetedSpellsGlow", "size-border", "num:3", "orientation", "position", "frameLevel", "font"},
        ["targetCounter"] = {"|cffff2727"..L["HIGH CPU USAGE"].."!|r |cffb7b7b7"..L["Check all visible enemy nameplates."], "enabled", "targetCounterFilters", "color", "position", "frameLevel", "font-noOffset"},
        ["actions"] = {"|cffb7b7b7"..L["Play animation when the unit uses a specific spell/item. The list is global shared, not layout-specific."], "enabled", "actionsPreview", "actionsList"},
        ["healthThresholds"] = {"enabled", "thresholds", "thickness"},
        ["missingBuffs"] = {"|cffb7b7b7"..(L["%s in Utilities must be enabled to make this indicator work."]:format(Cell.GetAccentColorString()..L["Buff Tracker"].."|r")), "enabled", "size-square", "orientation", "position", "frameLevel"},
    }
elseif Cell.isVanilla or Cell.isTBC then
    indicatorSettings = {
        ["nameText"] = {"enabled", "color-class", "textWidth", "checkbutton:showGroupNumber", "vehicleNamePosition", "position", "frameLevel", "font-noOffset"},
        ["statusText"] = {"enabled", "checkbutton:showTimer", "checkbutton2:showBackground", "statusColors", "statusPosition", "frameLevel", "font-noOffset"},
        ["healthText"] = {"|cffff7727"..L["MODERATE CPU USAGE"], "enabled", "healthFormat", "position", "frameLevel", "font-noOffset"},
        ["powerText"] = {"enabled", "color-power", "powerFormat", "powerTextFilters", "position", "frameLevel", "font-noOffset"},
        ["statusIcon"] = {
            "|TInterface\\LFGFrame\\LFG-Eye:18:18:0:0:512:256:72:120:72:120|t "..
            "|TInterface\\RaidFrame\\Raid-Icon-Rez:18:18|t "..
            "|TInterface\\TargetingFrame\\UI-PhasingIcon:18:18:0:0:31:31:3:28:3:28|t "..
            "|A:horde_icon_and_flag-dynamicIcon:18:18|a "..
            "|A:alliance_icon_and_flag-dynamicIcon:18:18|a ", "enabled", "size-square", "position", "frameLevel"},
        ["roleIcon"] = {"enabled", "checkbutton:hideDamager", "size-square", "roleTexture", "position", "frameLevel"},
        ["partyAssignmentIcon"] = {"enabled", "size-square", "position"},
        ["leaderIcon"] = {"enabled", "checkbutton:hideInCombat", "size-square", "position"},
        ["combatIcon"] = {"enabled", "checkbutton:onlyEnableNotInCombat", "size-square", "position", "frameLevel"},
        ["readyCheckIcon"] = {"enabled", "size-square", "position", "frameLevel"},
        ["playerRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["targetRaidIcon"] = {"enabled", "size-square", "alpha", "position", "frameLevel"},
        ["aggroBlink"] = {"enabled", "size", "position", "frameLevel"},
        ["aggroBorder"] = {"enabled", "thickness", "frameLevel"},
        ["aggroBar"] = {"enabled", "size", "position", "frameLevel"},
        ["externalCooldowns"] = {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInExternals", "customExternals", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["defensiveCooldowns"] = {L["Even if disabled, the settings below affect \"Externals + Defensives\" indicator"], "enabled", "builtInDefensives", "customDefensives", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["allCooldowns"] = {"enabled", "checkbutton:showAnimation", "glowOptions", "size", "num:5", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["dispels"] = {"enabled", "dispelFilters", "highlightType", "dispelBlacklist", "iconStyle", "orientation", "size-square", "position", "frameLevel"},
        ["debuffs"] = {"enabled", "checkbutton:dispellableByMe", "debuffBlacklist", "bigDebuffs", "checkbutton2:showAnimation", "checkbutton3:showTooltip:"..DEBUFFS_TOOLTIP1, "checkbutton4:enableBlacklistShortcut:"..DEBUFFS_TOOLTIP2, "size-normal-big", "num:10", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["raidDebuffs"] = {"|cffb7b7b7"..L["You can config debuffs in %s"]:format(Cell.GetAccentColorString()..L["Raid Debuffs"].."|r"), "enabled", "checkbutton:onlyShowTopGlow", "checkbutton2:showTooltip:"..DEBUFFS_TOOLTIP1, "size-border", "num:3", "orientation", "position", "frameLevel", "font1:stackFont", "durationText", midnightDurationFont},
        ["targetedSpells"] = {"enabled", "checkbutton:showAllSpells:"..L["Glow is only available to the spells in the list below"], "targetedSpellsDisplayMode", "targetedSpellsList", "targetedSpellsGlow", "size-border", "num:3", "orientation", "position", "frameLevel", "font"},
        ["targetCounter"] = {"|cffff2727"..L["HIGH CPU USAGE"].."!|r |cffb7b7b7"..L["Check all visible enemy nameplates."], "enabled", "targetCounterFilters", "color", "position", "frameLevel", "font-noOffset"},
        ["actions"] = {"|cffb7b7b7"..L["Play animation when the unit uses a specific spell/item. The list is global shared, not layout-specific."], "enabled", "actionsPreview", "actionsList"},
        ["healthThresholds"] = {"enabled", "thresholds", "thickness"},
        ["missingBuffs"] = {"|cffb7b7b7"..(L["%s in Utilities must be enabled to make this indicator work."]:format(Cell.GetAccentColorString()..L["Buff Tracker"].."|r")), "enabled", "size-square", "orientation", "position", "frameLevel"},
    }
end

local borderColorTimers = {}

local function EnsureDurationColor(indicatorTable)
    if type(indicatorTable["durationColor"]) ~= "table" then
        local base = indicatorTable["type"] == "text" and {0, 1, 0, 1} or {1, 1, 1, 1}
        indicatorTable["durationColor"] = {false, base, {true, 10, {1, 1, 0, 1}}, {true, 3, {1, 0, 0, 1}}}
    end
end

local function ShowIndicatorSettings(id)

    settingsFrame.scrollFrame:ResetScroll()
    settingsFrame.scrollFrame:ResetHeight()

    local notifiedLayout = F.GetNotifiedLayoutName(currentLayout)
    local indicatorTable = currentLayoutTable["indicators"][id]
    local indicatorName = indicatorTable["indicatorName"]
    local indicatorType = indicatorTable["type"]

    if indicatorType == "color" then
        previewButton.widgets.healthBar:SetValue(0.5)
    else
        previewButton.widgets.healthBar:SetValue(1)
    end

    local settingsTable
    if indicatorType == "built-in" then
        settingsTable = indicatorSettings[indicatorName]
    else
        -- 發光 section: "glowSection" = container path (buff icon / icons / rect / block), all
        if indicatorType == "icon" then
            settingsTable = {"enabled", "auras", "borderColor", "animationStyle", indicatorTable["auraType"] == "buff" and "glowSection" or "glowSection:manual", CELL_RECTANGULAR_CUSTOM_INDICATOR_ICONS and "size" or "size-square", "position", "frameLevel", "stackText", "font1:stackFont", "durationText:color", "font2:durationFont"}
        elseif indicatorType == "icons" then
            settingsTable = {"enabled", "auras", "borderColor", "animationStyle", indicatorTable["auraType"] == "buff" and "glowSection" or "glowSection:manual", CELL_RECTANGULAR_CUSTOM_INDICATOR_ICONS and "size" or "size-square", "num:10", "numPerLine:10", "spacing", "orientation", "position", "frameLevel", "stackText", "font1:stackFont", "durationText:color", "font2:durationFont"}
        elseif indicatorType == "text" then
            settingsTable = {"enabled", "auras", "position", "frameLevel", "stack", "duration", "font-noOffset"}
        elseif indicatorType == "bar" then
            if indicatorTable["auraType"] == "buff" then
                settingsTable = {"enabled", "auras", "colors", "barOrientation", "glowSection", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
            else
                settingsTable = {"enabled", "auras", "maxValue", "colors", "barOrientation", "glowSection:manual", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
            end
        elseif indicatorType == "bars" then
            if indicatorTable["auraType"] == "buff" then
                settingsTable = {"enabled", "auras", "glowSection", "size", "num:10", "numPerLine:10", "spacing", "orientation", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
            else
                settingsTable = {"enabled", "auras", "maxValue", "glowSection:manual", "size", "num:10", "numPerLine:10", "spacing", "orientation", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
            end
        elseif indicatorType == "rect" then
            if indicatorTable["auraType"] == "buff" then
                settingsTable = {"enabled", "auras", "rectColors", "glowSection", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText:color", "font2:durationFont"}
            else
                settingsTable = {"enabled", "auras", "colors", "glowSection:manual", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
            end
        elseif indicatorType == "color" then
            settingsTable = {"enabled", "auras", "customColors", "anchor", "frameLevel:50"}
        elseif indicatorType == "texture" then
            settingsTable = {"enabled", "checkbutton3:fadeOut", "auras", "texture", "size", "position", "frameLevel"}
        elseif indicatorType == "glow" then
            settingsTable = {"enabled", "checkbutton3:fadeOut", "auras", "glowOptions", "frameLevel"}
        elseif indicatorType == "overlay" then
            settingsTable = {"enabled", "auras", "overlayColors", "checkbutton3:smooth", "barOrientation", "frameLevel:50"}
        elseif indicatorType == "block" then
            if indicatorTable["auraType"] == "buff" then
                settingsTable = {"enabled", "auras", "blockColorsTime", "glowSection", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText:color", "font2:durationFont"}
            else
                settingsTable = {"enabled", "auras", "blockColors", "glowSection:manual", "size", "position", "frameLevel", "stackText", "font1:stackFont", "durationText:color", "font2:durationFont"}
            end
        elseif indicatorType == "blocks" then
            settingsTable = {"enabled", "auras", "glowSection:manual", "size", "num:10", "numPerLine:10", "spacing", "orientation", "position", "frameLevel", "stackText", "font1:stackFont", "durationText", "font2:durationFont"}
        elseif indicatorType == "border" then
            settingsTable = {"enabled", "checkbutton3:fadeOut", "auras", "thickness", "frameLevel:50"}
        end

        tinsert(settingsTable, 2, "castBy")

        if indicatorTable["auraType"] == "buff" then
            tinsert(settingsTable, 3, "checkbutton2:trackByName")
        end

        local isEngineBuff = indicatorTable["auraType"] == "buff" and Cell.AuraDisplay and Cell.AuraDisplay.IsSupported()
            and indicatorType ~= "bars" and indicatorType ~= "blocks" and indicatorType ~= "glow" and indicatorType ~= "overlay"
        if isEngineBuff and indicatorType == "icons" then
            for i, s in ipairs(settingsTable) do
                if s == "auras" then
                    tinsert(settingsTable, i + 1, "checkbutton4:listOrder:"..L["listOrderTips"])
                    break
                end
            end
        end

        if isEngineBuff and indicatorType == "icons" then
            tinsert(settingsTable, 1, "|cffb7b7b7"..L["BUFF_ICONS_ORDER_TIPS"]:format(L["listOrder"]).." "..L["Indicator settings are part of Layout settings which are account-wide."])
        elseif isEngineBuff and indicatorType ~= "border" then
            tinsert(settingsTable, 1, "|cffb7b7b7"..L["BUFF_SINGLE_ORDER_TIPS"].." "..L["Indicator settings are part of Layout settings which are account-wide."])
        elseif isEngineBuff then
            tinsert(settingsTable, 1, "|cffb7b7b7"..L["Indicator settings are part of Layout settings which are account-wide."])
        elseif indicatorType == "glow" then
            tinsert(settingsTable, 1, "|cffb7b7b7"..L["The spells list of a icons indicator is unordered (no priority)."].." "..L["Indicator settings are part of Layout settings which are account-wide."])
        else
            tinsert(settingsTable, 1, "|cffb7b7b7"..L["The priority of spells decreases from top to bottom."].." "..L["Indicator settings are part of Layout settings which are account-wide."])
        end
    end

    local widgets = Cell.CreateIndicatorSettings(settingsFrame.scrollFrame.content, settingsTable)

    local last
    for i, w in pairs(widgets) do
        if last then
            w:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, P.Scale(-10))
        else
            w:SetPoint("TOPLEFT")
        end
        w:SetPoint("RIGHT")
        last = w

        local currentSetting = settingsTable[i]

        if currentSetting == "color-alpha" or currentSetting == "color-class" or currentSetting == "color-power" then currentSetting = "color" end
        if currentSetting == "customColors" or currentSetting == "overlayColors" or currentSetting == "blockColors" then currentSetting = "colors" end
        if currentSetting == "size-square" or currentSetting == "size-normal-big" then currentSetting = "size" end
        if currentSetting == "statusPosition" or currentSetting == "position-noHCenter" or currentSetting == "shieldBarPosition" then currentSetting = "position" end
        if currentSetting == "barOrientation" then currentSetting = "orientation" end
        if currentSetting == "powerFormat" then currentSetting = "format" end

        if currentSetting == "enabled" then
            w:SetDBValue(indicatorTable[currentSetting])
            w:SetFunc(function(value)
                indicatorTable[currentSetting] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting, value)
                if value then
                    listButtons[id]:SetTextColor(1, 1, 1, 1)
                else
                    listButtons[id]:SetTextColor(0.466, 0.466, 0.466, 1)
                end
                if listButtons[id].typeIcon then
                    listButtons[id].typeIcon:SetAlpha(value and 0.55 or 0.15)
                end
            end)

        elseif string.find(currentSetting, "^checkbutton") then
            local _, setting, tooltip = string.split(":", currentSetting)
            w:SetDBValue(setting, indicatorTable[setting], tooltip)
            w:SetFunc(function(value)
                indicatorTable[setting] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "checkbutton", setting, value)
            end)

        elseif currentSetting == "font" or currentSetting == "font-noOffset" then
            w:SetDBValue(indicatorTable["font"])
            w:SetFunc(function()
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "font", indicatorTable["font"])
            end)

        elseif string.find(currentSetting, "^font%-noOffset:") then
            local _, setting = string.split(":", currentSetting)
            local index = setting == "durationFont" and 2 or 1
            w:SetDBValue(indicatorTable["font"][index], setting)
            w:SetFunc(function()
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "font", indicatorTable["font"])
            end)

        elseif string.find(currentSetting, "^font%d") then
            local index, setting = strmatch(currentSetting, "^font(%d):(.+)")
            index = tonumber(index)
            w:SetDBValue(indicatorTable["font"][index], setting)
            w:SetFunc(function()
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "font", indicatorTable["font"])
            end)

        elseif currentSetting == "auras" then
            w:SetDBValue(L[F.UpperFirst(indicatorTable["auraType"]).." List"], indicatorTable["auras"], indicatorType == "glow", indicatorType == "icons",
                indicatorType == "bars" or indicatorType == "blocks" or indicatorType == "border",
                indicatorTable["auraType"] == "debuff" and "match" or nil)
            w:SetFunc(function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "auras", indicatorTable["auraType"], value)
            end)

        elseif currentSetting == "debuffBlacklist" then
            w:SetDBValue(L["Debuff Filter (blacklist)"], CellDB["debuffBlacklist"], true, nil, nil, "exclude")
            w:SetFunc(function(value)
                CellDB["debuffBlacklist"] = value
                Cell.vars.debuffBlacklist = F.ConvertTable(CellDB["debuffBlacklist"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "debuffBlacklist")
            end)

        elseif currentSetting == "dispelBlacklist" then
            w:SetDBValue(L["Highlight Filter (blacklist)"], CellDB["dispelBlacklist"], true)
            w:SetFunc(function(value)
                CellDB["dispelBlacklist"] = value
                Cell.vars.dispelBlacklist = F.ConvertTable(CellDB["dispelBlacklist"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "dispelBlacklist")
            end)

        elseif currentSetting == "builtInDefensives" then
            w:SetDBValue(I.GetDefensives(), CellDB["defensives"]["disabled"])
            w:SetFunc(function()
                I.UpdateDefensives(CellDB["defensives"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "defensives")
            end)

        elseif currentSetting == "customDefensives" then
            w:SetDBValue(_G.CUSTOM, CellDB["defensives"]["custom"], true)
            w:SetFunc(function(value)
                CellDB["defensives"]["custom"] = value
                I.UpdateDefensives(CellDB["defensives"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "defensives")
            end)

        elseif currentSetting == "builtInExternals" then
            w:SetDBValue(I.GetExternals(), CellDB["externals"]["disabled"])
            w:SetFunc(function()
                I.UpdateExternals(CellDB["externals"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "externals")
            end)

        elseif currentSetting == "customExternals" then
            w:SetDBValue(_G.CUSTOM, CellDB["externals"]["custom"], true)
            w:SetFunc(function(value)
                CellDB["externals"]["custom"] = value
                I.UpdateExternals(CellDB["externals"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "externals")
            end)

        elseif currentSetting == "builtInOffensives" then
            w:SetDBValue(I.GetOffensives(), CellDB["offensives"]["disabled"])
            w:SetFunc(function()
                I.UpdateOffensives(CellDB["offensives"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "offensives")
            end)

        elseif currentSetting == "customOffensives" then
            w:SetDBValue(_G.CUSTOM, CellDB["offensives"]["custom"], true)
            w:SetFunc(function(value)
                CellDB["offensives"]["custom"] = value
                I.UpdateOffensives(CellDB["offensives"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "offensives")
            end)

        elseif currentSetting == "builtInCrowdControls" then
            w:SetDBValue(I.GetCrowdControls(), CellDB["crowdControls"]["disabled"])
            w:SetFunc(function()
                I.UpdateCrowdControls(CellDB["crowdControls"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "crowdControls")
            end)

        elseif currentSetting == "customCrowdControls" then
            w:SetDBValue(_G.CUSTOM, CellDB["crowdControls"]["custom"], true)
            w:SetFunc(function(value)
                CellDB["crowdControls"]["custom"] = value
                I.UpdateCrowdControls(CellDB["crowdControls"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "crowdControls")
            end)

        elseif currentSetting == "bigDebuffs" then
            w:SetDBValue(L["Big Debuffs"], CellDB["bigDebuffs"], true)
            w:SetFunc(function(value)
                CellDB["bigDebuffs"] = value
                Cell.vars.bigDebuffs = F.ConvertTable(CellDB["bigDebuffs"])
                Cell.Fire("UpdateIndicators", notifiedLayout, "", "bigDebuffs")
            end)

        elseif currentSetting == "actionsPreview" then
            w:SetDBValue(indicatorTable["speed"])
            w:SetFunc(function(value)
                indicatorTable["speed"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "speed", value)
            end)

        elseif currentSetting == "actionsList" then
            w:SetDBValue(CellDB["actions"])
            w:SetFunc(function(value)
                CellDB["actions"] = value
                Cell.vars.actions = I.ConvertActions(value)
            end)

        elseif currentSetting == "targetedSpellsList" then
            w:SetDBValue(L["Spell List"], CellDB["targetedSpellsList"], true)
            w:SetFunc(function(value)
                CellDB["targetedSpellsList"] = value
                Cell.vars.targetedSpellsList = F.ConvertTable(CellDB["targetedSpellsList"])
            end)

        elseif currentSetting == "targetedSpellsDisplayMode" then
            w:SetDBValue(indicatorTable["displayMode"] or "Both")
            w:SetFunc(function(value)
                indicatorTable["displayMode"] = value
                I.UpdateTargetedSpellsDisplayMode(value)
                CellIndicatorsPreviewButton.indicators.targetedSpells:ShowGlowPreview()
            end)

        elseif currentSetting == "targetedSpellsGlow" then
            w:SetDBValue(CellDB["targetedSpellsGlow"])
            w:SetFunc(function(value)
                CellDB["targetedSpellsGlow"] = value
                Cell.vars.targetedSpellsGlow = CellDB["targetedSpellsGlow"]
                CellIndicatorsPreviewButton.indicators.targetedSpells:ShowGlowPreview()
            end)

        elseif currentSetting == "glowOptions" then
            w:SetDBValue(indicatorTable["glowOptions"], indicatorType == "glow")
            w:SetFunc(function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting, value)
            end)

        -- glowSection (every indicator with a 發光 section): glowTiming "none" / "aura" /
        elseif currentSetting == "glowSection" or currentSetting == "glowSection:manual" then
            local allowPandemic = currentSetting == "glowSection"
            local changed = false
            local g = indicatorTable["glowOptions"]
            if type(g) ~= "table" then
                g = {"Normal", {0.95, 0.95, 0.32, 1}}
                indicatorTable["glowOptions"] = g
                changed = true
            end
            local timing = indicatorTable["glowTiming"]
            if g[1] == "None" or type(g[1]) ~= "string" then
                g[1] = "Normal"
                if type(g[2]) ~= "table" then g[2] = {0.95, 0.95, 0.32, 1} end
                timing = "none"
                changed = true
            end
            if timing ~= "aura" and timing ~= "pandemic" and timing ~= "none" then
                timing = "aura"
            end
            if timing == "pandemic" and not allowPandemic then
                timing = "aura"
            end
            if indicatorTable["glowTiming"] ~= timing then
                indicatorTable["glowTiming"] = timing
                changed = true
            end
            if changed then
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "glowTiming", timing)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "glowOptions", g)
            end
            w:SetDBValue(g, timing, allowPandemic)
            w:SetFunc(function(key, value)
                if key == "glowTiming" then
                    indicatorTable["glowTiming"] = value
                end
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, key, value)
            end)

        elseif currentSetting == "size-border" then
            w:SetDBValue(indicatorTable["size"], indicatorTable["border"])
            w:SetFunc(function(value)
                indicatorTable["size"][1] = value[1]
                indicatorTable["size"][2] = value[2]
                indicatorTable["border"] = value[3]
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting, value)
            end)

        elseif currentSetting == "colors" then
            w:SetDBValue(indicatorTable["colors"], indicatorTable["auraType"])
            w:SetFunc(function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "colors", value)
            end)

        elseif currentSetting == "rectColors" then
            if type(indicatorTable["pandemicColor"]) ~= "table" then
                indicatorTable["pandemicColor"] = Cell.defaults.NewPandemicColor()
            end
            w:SetDBValue(indicatorTable["colors"], indicatorTable["pandemicColor"])
            w:SetFunc(function(key, value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, key, value)
            end)

        elseif currentSetting == "blockColorsTime" then
            if type(indicatorTable["pandemicColor"]) ~= "table" then
                indicatorTable["pandemicColor"] = Cell.defaults.NewPandemicColor()
            end
            local colors = indicatorTable["colors"]
            if colors[1] ~= "duration" then
                colors[1] = "duration"
                colors.timeBands = nil
                colors[3][1] = false
                colors[4][1] = false
                colors[3][2] = 0.5
                colors[4][2] = 3
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "colors", colors)
            end
            w:SetDBValue(colors, indicatorTable["pandemicColor"])
            w:SetFunc(function(key, value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, key, value)
            end)

        elseif currentSetting == "stackText" then
            w:SetDBValue(indicatorTable["showStack"])
            w:SetFunc(function(value)
                indicatorTable["showStack"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "checkbutton", "showStack", value)
            end)

        elseif string.find(currentSetting, "^durationText") then
            local withColor = currentSetting == "durationText:color"
            if withColor then
                EnsureDurationColor(indicatorTable)
            end
            w:SetDBValue(indicatorTable["showDuration"], withColor and indicatorTable["durationColor"] or nil)
            w:SetFunc(function(value)
                indicatorTable["showDuration"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "showDuration", value)
            end, function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "durationColor", value)
            end)

        elseif currentSetting == "duration" then
            EnsureDurationColor(indicatorTable)
            w:SetDBValue(indicatorTable["duration"], indicatorTable["durationColor"])
            w:SetFunc(function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "duration", value)
            end, function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "durationColor", value)
            end)

        elseif currentSetting == "statusColors" then
            w:SetDBValue(indicatorTable["colors"])
            w:SetFunc(function()
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "statusColors")
            end)

        elseif string.find(currentSetting, "^num:") then
            w:SetDBValue(indicatorTable["num"], tonumber(select(2,string.split(":", currentSetting))))
            w:SetFunc(function(value)
                indicatorTable["num"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "num", value)
            end)

        elseif string.find(currentSetting, "^numPerLine:") then
            w:SetDBValue(indicatorTable["numPerLine"], tonumber(select(2,string.split(":", currentSetting))))
            w:SetFunc(function(value)
                indicatorTable["numPerLine"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "numPerLine", value)
            end)

        elseif string.find(currentSetting, "^frameLevel") then
            w:SetDBValue(indicatorTable["frameLevel"], tonumber(select(2,string.split(":", currentSetting)) or 100))
            w:SetFunc(function(value)
                indicatorTable["frameLevel"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "frameLevel", value)
            end)

        elseif currentSetting == "targetCounterFilters" or currentSetting == "dispelFilters"
        or currentSetting == "powerTextFilters" or currentSetting == "raidDebuffFilters" then
            indicatorTable["filters"] = indicatorTable["filters"] or {}
            w:SetDBValue(indicatorTable["filters"])
            w:SetFunc(function()
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting)
            end)

        elseif currentSetting == "animationStyle" then
            if type(indicatorTable["animationStyle"]) ~= "string" then
                indicatorTable["animationStyle"] = I.ResolveAnimationStyle(indicatorTable)
            end
            w:SetDBValue(indicatorTable["animationStyle"], indicatorTable["borderColor"])
            w:SetFunc(function(value)
                indicatorTable["animationStyle"] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "animationStyle", value)
            end)

        elseif currentSetting == "borderColor" then
            w:SetDBValue(indicatorTable["borderColor"])
            w:SetFunc(function(value)
                indicatorTable["borderColor"] = value
                local key = tostring(notifiedLayout) .. "\0" .. indicatorName
                if borderColorTimers[key] then borderColorTimers[key]:Cancel() end
                borderColorTimers[key] = C_Timer.NewTimer(0.2, function()
                    borderColorTimers[key] = nil
                    Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "borderColor", value)
                end)
            end)

        elseif currentSetting == "iconStyle" then
            w:SetDBValue(indicatorTable[currentSetting], indicatorName)
            w:SetFunc(function(value)
                indicatorTable[currentSetting] = value
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting, value)
            end)

        elseif currentSetting == "healthFormat" then
            w:SetDBValue(indicatorTable["format"])
            w:SetFunc(function(value)
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, "format", indicatorTable["format"])
            end)

        else
            w:SetDBValue(indicatorTable[currentSetting])
            w:SetFunc(function(value)
                if value ~= nil then
                indicatorTable[currentSetting] = value
                end
                Cell.Fire("UpdateIndicators", notifiedLayout, indicatorName, currentSetting, indicatorTable[currentSetting])
            end)
        end
    end

    Cell.UpdateIndicatorSettingsHeight()

    if string.find(indicatorName, "indicator") then
        renameBtn:SetEnabled(true)
        deleteBtn:SetEnabled(true)
    else
        renameBtn:SetEnabled(false)
        deleteBtn:SetEnabled(false)
    end
    selected = id
end

local function MoveIndicator(from, to)
    local scroll = listFrame.scrollFrame:GetVerticalScroll()

    if to and from ~= to then
        F.Debug(from, "->", to)

        if selected == from then
            selected = to
        else
            if from > to then
                if selected == to or (selected < from and selected > to) then
                    selected = selected + 1
                end
            else
                if selected == to or (selected < to and selected > from) then
                    selected = selected - 1
                end
            end
        end

        local temp = currentLayoutTable["indicators"][from]
        tremove(currentLayoutTable["indicators"], from)
        tinsert(currentLayoutTable["indicators"], to, temp)
    end

    LoadIndicatorList()
    listFrame.scrollFrame:SetVerticalScroll(scroll)
    ListHighlightFn(selected)
end

LoadIndicatorList = function()
    F.Debug("|cffff7777LoadIndicatorList:|r", currentLayout)
    listFrame.scrollFrame:Reset()

    local n = 0
    for i, t in pairs(currentLayoutTable["indicators"]) do
        if not listButtons[i] then
            listButtons[i] = Cell.CreateButton(listFrame.scrollFrame.content, " ", "transparent-accent", {20, 20})
            listButtons[i].typeIcon = listButtons[i]:CreateTexture(nil, "ARTWORK")
            listButtons[i].typeIcon:SetPoint("RIGHT", -2, 0)
            P.Size(listButtons[i].typeIcon, 16, 16)

            listButtons[i].ShowTooltip = function()
                if listButtons[i]:GetFontString():IsTruncated() then
                    CellTooltip:SetOwner(listButtons[i], "ANCHOR_NONE")
                    CellTooltip:SetPoint("RIGHT", listButtons[i], "LEFT")
                    CellTooltip:AddLine(listButtons[i]:GetText())
                    CellTooltip:Show()
                end
            end

            listButtons[i].HideTooltip = function()
                CellTooltip:Hide()
            end

            listButtons[i]:SetMovable(true)
            listButtons[i]:RegisterForDrag("LeftButton")

            listButtons[i]:SetScript("OnDragStart", function(self)
                if self.isBuiltIn then return end
                if listButtons[i + 1] then
                    listButtons[i + 1]:ClearAllPoints()
                end
                self.oldStrata = self:GetFrameStrata()
                self:SetFrameStrata("TOOLTIP")
                self:StartMoving()
                self:SetUserPlaced(false)
            end)

            listButtons[i]:SetScript("OnDragStop", function(self)
                if self.isBuiltIn then return end
                self:StopMovingOrSizing()
                self:SetFrameStrata("LOW")
                C_Timer.After(0.05, function()
                    local b = F.GetMouseFocus()
                    self:SetFrameStrata(self.oldStrata)
                    self.oldStrata = nil
                    MoveIndicator(self.id, (b and b.typeIcon and not b.isBuiltIn) and b.id)
                end)
            end)
        end

        local b = listButtons[i]

        if t["type"] == "built-in" then
            b.isBuiltIn = true
            b:SetText(I.GetIndicatorName(t))
            b:GetFontString():ClearAllPoints()
            b:GetFontString():SetPoint("LEFT", 5, 0)
            b:GetFontString():SetPoint("RIGHT", -5, 0)
            b.typeIcon:Hide()
        else
            b.isBuiltIn = false
            b:SetText(I.GetIndicatorName(t))
            b:GetFontString():ClearAllPoints()
            b:GetFontString():SetPoint("LEFT", 5, 0)
            b:GetFontString():SetPoint("RIGHT", b.typeIcon, "LEFT", -2, 0)
            b.typeIcon:Show()
            b.typeIcon:SetTexture("Interface\\AddOns\\Cell\\Media\\Indicators\\indicator-"..t["type"])
            if t["auraType"] == "buff" then
                b.typeIcon:SetVertexColor(0.75, 1, 0.75)
            else
                b.typeIcon:SetVertexColor(1, 0.75, 0.75)
            end
        end

        b.id = i
        n = i

        if t["enabled"] then
            b:SetTextColor(1, 1, 1, 1)
            b.typeIcon:SetAlpha(0.55)
        else
            b:SetTextColor(0.466, 0.466, 0.466, 1)
            b.typeIcon:SetAlpha(0.15)
        end

        b:SetParent(listFrame.scrollFrame.content)
        b:SetPoint("RIGHT")
        if i == 1 then
            b:SetPoint("TOPLEFT")
        else
            b:SetPoint("TOPLEFT", listButtons[i - 1], "BOTTOMLEFT", 0, P.Scale(1))
        end
        b:Show()
    end
    listFrame.scrollFrame:SetContentHeight(P.Scale(20), n, -P.Scale(1))

    ListHighlightFn = Cell.CreateButtonGroup(listButtons, ShowIndicatorSettings, function(id)
        local i = previewButton.indicators[currentLayoutTable["indicators"][id]["indicatorName"]]

        i:Show()
        if i.preview then i.preview:Show() end

        if i.indicatorType == "glow" then
            return
        end

        if i.isDispels then
            i.isVisible = true
            i.highlight:Show()
        elseif i.isTargetedSpells then
            i:ShowGlowPreview()
        end

        if CellDB["indicatorPreview"]["showAll"] then
            if i:IsObjectType("Texture") or i:IsObjectType("FontString") then
                LCG.PixelGlow_Start(i.preview)
            else
                if i.isRaidDebuffs or i.isPrivateAuras or i.isCrowdControls then
                    LCG.PixelGlow_Start(i, nil, nil, nil, nil, nil, 2, 2)
                elseif i.isTargetedSpells then
                    LCG.PixelGlow_Start(i, nil, nil, nil, nil, nil, 2, 2)
                elseif i.isAggroBorder then
                    LCG.PixelGlow_Start(i, nil, nil, nil, nil, nil, 2, 2)
                else
                    LCG.PixelGlow_Start(i)
                end
                if i._PixelGlow then
                    i._PixelGlow:SetIgnoreParentAlpha(true)
                end
            end
        else
            if i:IsObjectType("Texture") or i:IsObjectType("FontString") then
                LCG.PixelGlow_Stop(i.preview)
            else
                LCG.PixelGlow_Stop(i)
            end
        end
    end, function(id)
        if not currentLayoutTable["indicators"][id] then return end

        local i = previewButton.indicators[currentLayoutTable["indicators"][id]["indicatorName"]]

        if CellDB["indicatorPreview"]["showAll"] and i.enabled then
            i:Show()
            if i.preview then i.preview:Show() end
        else
            i:Hide()
            if i.preview then i.preview:Hide() end
        end

        if i.indicatorType == "glow" then
            i:Hide()
            return
        end

        if i:IsObjectType("Texture") or i:IsObjectType("FontString") then
            LCG.PixelGlow_Stop(i.preview)
        else
            LCG.PixelGlow_Stop(i)
            if i.isTargetedSpells then
                i:HideGlowPreview()
            end
        end

        if i.isDispels then
            i.isVisible = false
            i.highlight:Hide()
        end
    end)
end

local init
local function ShowTab(tab)
    if tab == "indicators" then
        if not init then
            init = true
            CreatePreviewButton()
            CreateLayoutPane()
            CreateSyncPane()
            CreateListPane()
            CreateSettingsPane()
            previewScaleSlider:SetValue(CellDB["indicatorPreview"]["scale"])
            previewShowAllCB:SetChecked(CellDB["indicatorPreview"]["showAll"])
            previewButton:SetScale(CellDB["indicatorPreview"]["scale"])
        end

        LoadLayoutDropdown()
        indicatorsTab:Show()

        local noUpdateIndicators = currentLayout == Cell.vars.currentLayout
        currentLayout = Cell.vars.currentLayout
        currentLayoutTable = Cell.vars.currentLayoutTable
        LoadSyncDropdown()
        if noUpdateIndicators then return end

        UpdatePreviewButton()
        UpdateIndicators(true)

        layoutDropdown:SetSelected(currentLayout == "default" and _G.DEFAULT or currentLayout)
        LoadIndicatorList()
        listButtons[1]:Click()
    else
        indicatorsTab:Hide()
    end
end
Cell.RegisterCallback("ShowOptionsTab", "IndicatorsTab_ShowTab", ShowTab)

function F.ReloadIndicatorList()
    if not init then return end
    if indicatorsTab:IsShown() then
        LoadIndicatorList()
        listFrame.scrollFrame:ScrollToBottom()
        listButtons[#currentLayoutTable["indicators"]]:Click()
    else
        indicatorsTab:SetScript("OnShow", function()
            indicatorsTab:SetScript("OnShow", nil)
            UpdateIndicators(true)
            LoadIndicatorList()
            listButtons[1]:Click()
        end)
    end
end

function F.ReloadIndicatorOptions(index)
    if not init then return end
    if selected == index then
        listButtons[index]:Click()
    end
end

local function UpdateLayout()
    if previewButton and currentLayout == Cell.vars.currentLayout then
        UpdatePreviewButton()
    end
end
Cell.RegisterCallback("UpdateLayout", "IndicatorsTab_UpdateLayout", UpdateLayout)

local function UpdateAppearance()
    if previewButton and currentLayout == Cell.vars.currentLayout then
        UpdatePreviewButton()
    end
end
Cell.RegisterCallback("UpdateAppearance", "IndicatorsTab_UpdateAppearance", UpdateAppearance)

local function IndicatorsChanged(layout)
    if currentLayout == layout then
        F.Debug("Reload Indicator List:", layout)
        UpdateIndicators(true)
        LoadIndicatorList()
        listButtons[1]:Click()
    end
end
Cell.RegisterCallback("IndicatorsChanged", "IndicatorsTab_IndicatorsChanged", IndicatorsChanged)