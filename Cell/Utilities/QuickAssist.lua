local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local I = Cell.iFuncs
local U = Cell.uFuncs
local A = Cell.animations
local P = Cell.pixelPerfectFuncs

local UnitIsConnected = UnitIsConnected
local UnitIsVisible = UnitIsVisible
local InCombatLockdown = InCombatLockdown
local GetUnitName = GetUnitName
local UnitGUID = UnitGUID
local GetAuraSlots = C_UnitAuras.GetAuraSlots
local GetAuraDataBySlot = C_UnitAuras.GetAuraDataBySlot

local UnitClassBase = function(unit)
    return select(2, UnitClass(unit))
end

local LGI = LibStub:GetLibrary("LibGroupInfo")
local LCG = Cell.MiliUIGlow
local LibTranslit = LibStub("LibTranslit-1.0")

local quickAssistTable, layoutTable, styleTable, spellTable, quickAssistReady
local myBuffs_icon, myBuffs_bar = {}, {}
local offensiveBuffs, offensiveCasts = {}, {}
local offensivesEnabled, offensiveIconGlowType, offensiveIconGlowColor, buffsGlowType
local tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY

local quickAssistFrame = CreateFrame("Frame", "CellQuickAssistFrame", Cell.frames.mainFrame, "SecureFrameTemplate")
Cell.frames.quickAssistFrame = quickAssistFrame

local anchorFrame = CreateFrame("Frame", "CellQuickAssistAnchorFrame", quickAssistFrame)
PixelUtil.SetPoint(anchorFrame, "TOPLEFT", CellParent, "CENTER", 1, -1)
anchorFrame:SetMovable(true)
anchorFrame:SetClampedToScreen(true)

local hoverFrame = CreateFrame("Frame", nil, quickAssistFrame, "BackdropTemplate")
hoverFrame:SetPoint("TOP", anchorFrame, 0, 1)
hoverFrame:SetPoint("BOTTOM", anchorFrame, 0, -1)
hoverFrame:SetPoint("LEFT", anchorFrame, -1, 0)
hoverFrame:SetPoint("RIGHT", anchorFrame, 1, 0)

A.ApplyFadeInOutToMenu(anchorFrame, hoverFrame)

local config = Cell.CreateButton(anchorFrame, nil, "accent", {20, 10}, false, true)
config:SetFrameStrata("MEDIUM")
config:SetAllPoints(anchorFrame)
config:RegisterForDrag("LeftButton")
config:RegisterForClicks("LeftButtonUp", "RightButtonUp")
config:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
        F.ShowUtilitiesTab()
        F.ShowQuickAssistTab()
    elseif button == "RightButton" then
        if not InCombatLockdown() then
            F.Print(L["Refreshing unit buttons (%s)..."]:format(L["Quick Assist"]))
            LGI:ForceUpdate()
        end
    end
end)

config:SetScript("OnDragStart", function()
    F.StartAnchorMoving(anchorFrame, function()
        P.SavePosition(anchorFrame, layoutTable["position"])
    end)
end)

config:SetScript("OnDragStop", function()
    F.StopAnchorMoving()
end)

config:HookScript("OnEnter", function()
    hoverFrame:GetScript("OnEnter")(hoverFrame)
    CellTooltip:SetOwner(config, "ANCHOR_NONE")
    CellTooltip:SetPoint(tooltipPoint, config, tooltipRelativePoint, tooltipX, tooltipY)
    CellTooltip:AddLine(L["Quick Assist"])
    CellTooltip:AddLine("|cffffb5c5"..L["Right-Click"]..": |cffffffff"..L["refresh unit buttons"])
    CellTooltip:AddLine("|cffababab("..L["not in combat"]..")")
    CellTooltip:Show()
end)

config:HookScript("OnLeave", function()
    hoverFrame:GetScript("OnLeave")(hoverFrame)
    CellTooltip:Hide()
end)

local function UpdateAnchor()
    local show
    if layoutTable then
        show = Cell.unitButtons.quickAssist[1]:IsShown()
    end

    hoverFrame:EnableMouse(show)
    if show then
        config:Show()
        if CellDB["general"]["fadeOut"] then
            if hoverFrame:IsMouseOver() then
                anchorFrame.fadeIn:Play()
            else
                anchorFrame.fadeOut:GetScript("OnFinished")(anchorFrame.fadeOut)
            end
        end
    else
        config:Hide()
    end
end

local function InitAuraTables(self)

    self._casts = {}
    self._timers = {}

    self._buffs_cache = {}
    self._buffs_count_cache = {}
end

local function ResetAuraTables(self)
    wipe(self._casts)
    wipe(self._timers)
    wipe(self._buffs_cache)
    wipe(self._buffs_count_cache)
end

local function ForEachAuraHelper(button, func, continuationToken, ...)

    local n = select('#', ...)
    for i = 1, n do
        local slot = select(i, ...)
        local auraInfo = GetAuraDataBySlot(button.unit, slot)
        local done = func(button, auraInfo, i)
        if done then

            return nil
        end
    end
end

local function ForEachAura(button, filter, func)
    ForEachAuraHelper(button, func, GetAuraSlots(button.unit, filter))
end

local function HandleBuff(self, auraInfo)
    local auraInstanceID = auraInfo.auraInstanceID
    local name = auraInfo.name
    local icon = auraInfo.icon
    local count = auraInfo.applications

    local expirationTime = auraInfo.expirationTime or 0
    local duration = auraInfo.duration
    local source = auraInfo.sourceUnit
    local spellId = auraInfo.spellId

    if Cell.isMidnight and (
        not F.IsValueNonSecret(auraInstanceID)
        or not F.IsValueNonSecret(name)
        or not F.IsValueNonSecret(spellId)
        or not F.IsValueNonSecret(source)
        or not F.IsValueNonSecret(count)
        or not F.IsValueNonSecret(expirationTime)
        or not F.IsValueNonSecret(duration)
    ) then
        return
    end

    local start = expirationTime - duration
    local refreshing = false

    if duration then
        if Cell.vars.iconAnimation == "duration" then
            local timeIncreased = self._buffs_cache[auraInstanceID] and (expirationTime - self._buffs_cache[auraInstanceID] >= 0.5) or false
            local countIncreased = self._buffs_count_cache[auraInstanceID] and (count > self._buffs_count_cache[auraInstanceID]) or false
            refreshing = timeIncreased or countIncreased
        elseif Cell.vars.iconAnimation == "stack" then
            refreshing = self._buffs_count_cache[auraInstanceID] and (count > self._buffs_count_cache[auraInstanceID]) or false
        else
            refreshing = false
        end

        if (source == "player" and (myBuffs_icon[name] or myBuffs_bar[name])) or offensiveBuffs[spellId] then
            self._buffs_cache[auraInstanceID] = expirationTime
            self._buffs_count_cache[auraInstanceID] = count
        end

        if myBuffs_icon[name] and source == "player" and self._buffIconsFound < 5 then
            self._buffIconsFound = self._buffIconsFound + 1
            self.buffIcons[self._buffIconsFound]:SetCooldown(start, duration, nil, icon, count, refreshing, myBuffs_icon[name], buffsGlowType)
        end

        if myBuffs_bar[name] and source == "player" and self._buffBarsFound < 5 then
            self._buffBarsFound = self._buffBarsFound + 1
            self.buffBars[self._buffBarsFound]:SetCooldown(start, duration, myBuffs_bar[name])
        end

        if offensiveBuffs[spellId] and self._offensivesFound < 5 then
            self._offensivesFound = self._offensivesFound + 1
            self.offensiveIcons[self._offensivesFound]:SetCooldown(start, duration, nil, icon, count, refreshing, offensiveIconGlowColor, offensiveIconGlowType)
            self.offensiveGlow:SetCooldown(start, duration)
        end
    end
end

local function QuickAssist_UpdateAuras(self, updateInfo)
    local unit = self.unit
    if not unit then return end

    local buffsChanged

    if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then return end

    if updateInfo ~= nil and not F.CanDiffAuraPayload(updateInfo) then return end

    if not updateInfo or updateInfo.isFullUpdate then
        wipe(self._buffs_cache)
        wipe(self._buffs_count_cache)
        buffsChanged = true
    else
        if updateInfo.addedAuras then
            for _, aura in pairs(updateInfo.addedAuras) do
                if aura.isHelpful then buffsChanged = true end
            end
        end

        if updateInfo.updatedAuraInstanceIDs then
            for _, auraInstanceID in pairs(updateInfo.updatedAuraInstanceIDs) do

                if F.IsValueNonSecret(auraInstanceID) and self._buffs_cache[auraInstanceID] then
                    buffsChanged = true
                end
            end
        end

        if updateInfo.removedAuraInstanceIDs then
            for _, auraInstanceID in pairs(updateInfo.removedAuraInstanceIDs) do
                if not F.IsValueNonSecret(auraInstanceID) then

                elseif self._buffs_cache[auraInstanceID] then
                    self._buffs_cache[auraInstanceID] = nil
                    self._buffs_count_cache[auraInstanceID] = nil
                    buffsChanged = true
                end
            end
        end

        if Cell.loaded then
            if CellDB["general"]["alwaysUpdateAuras"] then buffsChanged = true end
        end
    end

    if buffsChanged then
        self._buffIconsFound = 0
        self._buffBarsFound = 0
        self._offensivesFound = 0

        self.offensiveGlow:Hide()

        ForEachAura(self, "HELPFUL", HandleBuff)
        self.buffIcons:UpdateSize(self._buffIconsFound)
        self.buffBars:UpdateSize(self._buffBarsFound)

        if offensivesEnabled then
            for spellId, start in pairs(self._casts) do
                local duration = offensiveCasts[spellId][1]

                    if self._offensivesFound < 5 then
                        self._offensivesFound = self._offensivesFound + 1
                        self.offensiveIcons[self._offensivesFound]:SetCooldown(start, duration, nil, offensiveCasts[spellId][2], 0, false, offensiveIconGlowColor, offensiveIconGlowType)
                        self.offensiveGlow:SetCooldown(start, duration)
                    end

            end
        end
        self.offensiveIcons:UpdateSize(self._offensivesFound)
    end
end

local function QuickAssist_UpdateCasts(self, spellId)
    if not self.unit then return end

    if not F.IsValueNonSecret(spellId) then return end
    if not offensiveCasts[spellId] then return end

    self._casts[spellId] = GetTime()
    QuickAssist_UpdateAuras(self)

    if self._timers[spellId] then self._timers[spellId]:Cancel() end
    self._timers[spellId] = C_Timer.NewTimer(offensiveCasts[spellId][1], function()

        self._timers[spellId] = nil
        self._casts[spellId] = nil
        QuickAssist_UpdateAuras(self)
    end)
end

local function QuickAssist_UpdateName(self)
    if not self.unit then return end

    self.name = UnitName(self.unit)
    self.surname = F.UnitSurname(self.unit) -- fix from MiliUI: 永恆的姓氏（正式服是 nil）
    self.fullName = F.UnitFullName(self.unit)

    self.nameText:UpdateName()
end

local function QuickAssist_UpdateNameColor(self)
    if not self.unit then return end

    self.class = UnitClassBase(self.unit)

    if not styleTable then
        self.nameText:SetTextColor(1, 1, 1)
        return
    end

    if not UnitIsConnected(self.unit) then
        self.nameText:SetTextColor(F.GetClassColor(self.class))
    else
        if styleTable["name"]["color"][1] == "class_color" then
            self.nameText:SetTextColor(F.GetClassColor(self.class))
        else
            self.nameText:SetTextColor(unpack(styleTable["name"]["color"][2]))
        end
    end
end

local function GetHealthColor(r, g, b)
    if not styleTable then
        return r, g, b, 1, r*0.2, g*0.2, b*0.2, 1
    end

    local hpR, hpG, hpB, lossR, lossG, lossB

    if styleTable["hpColor"][1] == "class_color" then
        hpR, hpG, hpB = r, g, b
    elseif styleTable["hpColor"][1] == "class_color_dark" then
        hpR, hpG, hpB = r*0.2, g*0.2, b*0.2
    else
        hpR = styleTable["hpColor"][2][1]
        hpG = styleTable["hpColor"][2][2]
        hpB = styleTable["hpColor"][2][3]
    end

    if styleTable["lossColor"][1] == "class_color" then
        lossR, lossG, lossB = r, g, b
    elseif styleTable["lossColor"][1] == "class_color_dark" then
        lossR, lossG, lossB = r*0.2, g*0.2, b*0.2
    else
        lossR = styleTable["lossColor"][2][1]
        lossG = styleTable["lossColor"][2][2]
        lossB = styleTable["lossColor"][2][3]
    end

    hpA =  styleTable["hpColor"][1] == "custom" and styleTable["hpColor"][2][4] or 1
    lossA =  styleTable["lossColor"][1] == "custom" and styleTable["lossColor"][2][4] or 1

    return hpR, hpG, hpB, hpA, lossR, lossG, lossB, lossA
end

local function QuickAssist_UpdateHealthColor(self)
    if not self.unit then return end

    self.class = UnitClassBase(self.unit)

    local hpR, hpG, hpB
    local lossR, lossG, lossB
    local hpA, lossA = 1, 1

    if not UnitIsConnected(self.unit) then
        hpR, hpG, hpB = 0.4, 0.4, 0.4
        lossR, lossG, lossB = 0.4, 0.4, 0.4
    else
        hpR, hpG, hpB, hpA, lossR, lossG, lossB, lossA = GetHealthColor(F.GetClassColor(self.class))
    end

    self.healthBar:SetStatusBarColor(hpR, hpG, hpB, hpA)
    self.healthLoss:SetVertexColor(lossR, lossG, lossB, lossA)
end

local function QuickAssist_UpdateHealthMax(self)
    if not self.unit then return end

    self.healthBar:SetMinMaxValues(0, UnitHealthMax(self.unit))
end

local function QuickAssist_UpdateHealth(self)
    if not self.unit then return end

    self.healthBar:SetValue(UnitHealth(self.unit))

    if UnitIsDeadOrGhost(self.unit) then
        self.deadTex:Show()
    else
        self.deadTex:Hide()
    end
end

local function QuickAssist_UpdateTarget(self)
    if not self.unit then return end

    if UnitIsUnit(self.unit, "target") then
        if styleTable["highlightSize"] ~= 0 then self.targetHighlight:Show() end
    else
        self.targetHighlight:Hide()
    end
end

local IsInRange = F.IsInRange
local function QuickAssist_UpdateInRange(self, ir)
    if not self.unit then return end

    local inRange

    if F.IsValueNonSecret(ir) and ir ~= nil then
        local visible = UnitIsVisible(self.unit)
        if F.IsValueNonSecret(visible) and not visible then
            inRange = false
        else
            inRange = ir and true or false
        end
    else
        inRange = IsInRange(self.unit)
    end

    self.inRange = inRange
    if Cell.loaded then
        if self.inRange ~= self.wasInRange then
            if inRange then
                A.FrameFadeIn(self, 0.25, self:GetAlpha(), 1)
            else
                A.FrameFadeOut(self, 0.25, self:GetAlpha(), styleTable["oorAlpha"] or 0.25)
            end
        end
        self.wasInRange = inRange
    end
end

local function QuickAssist_UpdateAll(self)
    if not self:IsVisible() then return end

    QuickAssist_UpdateName(self)
    QuickAssist_UpdateNameColor(self)
    QuickAssist_UpdateHealthMax(self)
    QuickAssist_UpdateHealth(self)
    QuickAssist_UpdateHealthColor(self)
    QuickAssist_UpdateTarget(self)
    QuickAssist_UpdateInRange(self)
    QuickAssist_UpdateAuras(self)
end

local QA_SCOPED_EVENTS = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH",
    "UNIT_AURA", "UNIT_SPELLCAST_SUCCEEDED",
    "UNIT_CONNECTION", "UNIT_NAME_UPDATE",
    "UNIT_IN_RANGE_UPDATE",
}

local function QuickAssist_RegisterScopedEvents(self)
    if not self._eventsRegistered then return end
    if type(self.unit) ~= "string" then return end
    for i = 1, #QA_SCOPED_EVENTS do
        self:RegisterUnitEvent(QA_SCOPED_EVENTS[i], self.unit)
    end
end

local function QuickAssist_RegisterEvents(self)
    self._eventsRegistered = true
    self:RegisterEvent("GROUP_ROSTER_UPDATE")
    self:RegisterEvent("PLAYER_TARGET_CHANGED")

    QuickAssist_RegisterScopedEvents(self)

    if quickAssistReady then
        QuickAssist_UpdateAll(self)
    end
end

local function QuickAssist_UnregisterEvents(self)
    self:UnregisterAllEvents()
    self._eventsRegistered = nil
end

local function QuickAssist_OnEvent(self, event, unit, arg, arg2)
    if unit and self.unit == unit then
        if event == "UNIT_AURA" then
            QuickAssist_UpdateAuras(self, arg)

        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            QuickAssist_UpdateCasts(self, arg2)

        elseif event == "UNIT_HEALTH" then
            QuickAssist_UpdateHealth(self)

        elseif event == "UNIT_MAXHEALTH" then
            QuickAssist_UpdateHealthMax(self)
            QuickAssist_UpdateHealth(self)

        elseif event == "UNIT_CONNECTION" then
            self._updateRequired = 1

        elseif event == "UNIT_NAME_UPDATE" then
            QuickAssist_UpdateName(self)
            QuickAssist_UpdateNameColor(self)
            QuickAssist_UpdateHealthColor(self)

        elseif event == "UNIT_IN_RANGE_UPDATE" then
            QuickAssist_UpdateInRange(self, arg)
        end

    else
        if event == "GROUP_ROSTER_UPDATE" then
            self._updateRequired = 1

        elseif event == "PLAYER_TARGET_CHANGED" then
            QuickAssist_UpdateTarget(self)
        end
    end
end

local QuickAssist_StartTicking, QuickAssist_StopTicking

local function QuickAssist_OnShow(self)

    self._updateRequired = nil
    QuickAssist_RegisterEvents(self)
    QuickAssist_StartTicking(self)
end

local function QuickAssist_OnHide(self)

    QuickAssist_UnregisterEvents(self)
    QuickAssist_StopTicking(self)
    ResetAuraTables(self)
end

local function QuickAssist_OnEnter(self)
    if styleTable["highlightSize"] ~= 0 then
        self.mouseoverHighlight:Show()
    end
end

local function QuickAssist_OnLeave(self)
    self.mouseoverHighlight:Hide()
end

local function QuickAssist_OnTick(self)

    local e = (self.__tickCount or 0) + 1
    if e >= 2 then
        e = 0

        if self.unit then
            local guid = UnitGUID(self.unit)
            if guid ~= self.__guid then
                self.__guid = guid
                self._updateRequired = 1
            end
        end
    end

    self.__tickCount = e

    if e == 0 then
        QuickAssist_UpdateInRange(self)
    end

    if self._updateRequired then
        self._updateRequired = nil
        QuickAssist_UpdateAll(self)
    end
end

local qaTicking = {}
local qaTicker

function QuickAssist_StartTicking(self)
    qaTicking[self] = true
    if not qaTicker then
        qaTicker = C_Timer.NewTicker(0.25, function()
            for b in pairs(qaTicking) do
                local ok, err = pcall(QuickAssist_OnTick, b)
                -- fix from MiliUI: 每輪都會失敗的按鈕只記第一次，免得洗掉除錯主控台的緩衝
                if not ok and not b._tickFailLogged then
                    b._tickFailLogged = true
                    F.Log("error", "QuickAssist tick |cffff0000FAILED:|r", b:GetName(), err)
                end
            end
        end)
    end
end

function QuickAssist_StopTicking(self)
    if qaTicking[self] == nil then return end
    qaTicking[self] = nil
    if qaTicker and next(qaTicking) == nil then
        qaTicker:Cancel()
        qaTicker = nil
    end
end

local function QuickAssist_OnSizeChanged(self)
    if not self.unit then return end
    self.nameText:UpdateName()
end

local function QuickAssist_OnAttributeChanged(self, name, value)
    if name == "unit" then
        if self.unit ~= value then
            self.unit = value

            QuickAssist_RegisterScopedEvents(self)
            ResetAuraTables(self)
        end

        if value then
            Cell.unitButtons.quickAssist.units[value] = self
        end
    end
end

function CellQuickAssist_OnLoad(button)
    InitAuraTables(button)

    Mixin(button, PingableType_UnitFrameMixin)
    button:SetAttribute("ping-receiver", true)

    local healthBar = CreateFrame("StatusBar", nil, button)
    button.healthBar = healthBar

    healthBar:SetStatusBarTexture(Cell.vars.texture)
    healthBar:SetFrameLevel(button:GetFrameLevel()+1)

    local healthLoss = healthBar:CreateTexture(nil, "ARTWORK", nil , -7)
    button.healthLoss = healthLoss
    healthLoss:SetPoint("TOPLEFT", healthBar:GetStatusBarTexture(), "TOPRIGHT")
    healthLoss:SetPoint("BOTTOMRIGHT")

    local deadTex = healthBar:CreateTexture(nil, "OVERLAY")
    button.deadTex = deadTex
    deadTex:SetAllPoints(healthBar)
    deadTex:SetTexture(Cell.vars.whiteTexture)
    deadTex:SetGradient("VERTICAL", CreateColor(0.545, 0, 0, 1), CreateColor(0, 0, 0, 1))
    deadTex:Hide()

    local nameText = healthBar:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    button.nameText = nameText
    nameText.width = {"percentage", 0.75}

    function nameText:UpdateName()
        local name

        if CELL_NICKTAG_ENABLED and Cell.NickTag then
            name = Cell.NickTag:GetNickname(button.name, nil, true)
        end
        name = name or F.GetNickname(button.name, button.fullName)
        -- fix from MiliUI: 永恆的姓氏只接在本名後面；有暱稱就只顯示暱稱（同團隊框的名字指示器）
        if name == button.name then
            name = F.AppendSurname(name, button.surname)
        end

        if Cell.loaded and CellDB["general"]["translit"] then
            name = LibTranslit:Transliterate(name)
        end

        F.UpdateTextWidth(nameText, name, nameText.width, button)

    end

    local targetHighlight = CreateFrame("Frame", nil, button, "BackdropTemplate")
    button.targetHighlight = targetHighlight
    targetHighlight:SetIgnoreParentAlpha(true)
    targetHighlight:SetFrameLevel(button:GetFrameLevel()+2)
    targetHighlight:Hide()

    local mouseoverHighlight = CreateFrame("Frame", nil, button, "BackdropTemplate")
    button.mouseoverHighlight = mouseoverHighlight
    mouseoverHighlight:SetIgnoreParentAlpha(true)
    mouseoverHighlight:SetFrameLevel(button:GetFrameLevel()+3)
    mouseoverHighlight:Hide()

    local indicatorFrame = CreateFrame("Frame", button:GetName().."IndicatorFrame", button)
    button.indicatorFrame = indicatorFrame
    indicatorFrame:SetFrameLevel(button:GetFrameLevel()+10)
    indicatorFrame:SetAllPoints(button)

    button:SetScript("OnAttributeChanged", QuickAssist_OnAttributeChanged) 
    button:HookScript("OnShow", QuickAssist_OnShow)
    button:HookScript("OnHide", QuickAssist_OnHide) 
    button:HookScript("OnEnter", QuickAssist_OnEnter) 
    button:HookScript("OnLeave", QuickAssist_OnLeave) 

    button:SetScript("OnSizeChanged", QuickAssist_OnSizeChanged)
    button:SetScript("OnEvent", QuickAssist_OnEvent)
    button:RegisterForClicks("AnyDown")
end

local header = CreateFrame("Frame", "CellQuickAssistHeader", quickAssistFrame, "SecureGroupHeaderTemplate")

header:SetAttribute("template", "CellQuickAssistButtonTemplate")

header:SetAttribute("startingIndex", -39)
header:Show()
header:SetAttribute("startingIndex", 1)

for i, b in ipairs(header) do
    Cell.unitButtons.quickAssist[i] = b
end

header[1]:HookScript("OnShow", function()
    UpdateAnchor()
end)
header[1]:HookScript("OnHide", function()
    UpdateAnchor()
end)

local function ShowGlow(indicator, glowType, glowColor)
    if glowType == "Normal" then
        LCG.PixelGlow_Stop(indicator)
        LCG.AutoCastGlow_Stop(indicator)
        LCG.ProcGlow_Stop(indicator)
        LCG.ButtonGlow_Start(indicator, glowColor)
    elseif glowType == "Pixel" then
        LCG.ButtonGlow_Stop(indicator)
        LCG.AutoCastGlow_Stop(indicator)
        LCG.ProcGlow_Stop(indicator)

        LCG.PixelGlow_Start(indicator, glowColor, 7, 0.5, 4, 1)
    elseif glowType == "Shine" then
        LCG.ButtonGlow_Stop(indicator)
        LCG.PixelGlow_Stop(indicator)
        LCG.ProcGlow_Stop(indicator)

        LCG.AutoCastGlow_Start(indicator, glowColor, 7, 0.5, 0.7)
    elseif glowType == "Proc" then
        LCG.ButtonGlow_Stop(indicator)
        LCG.PixelGlow_Stop(indicator)
        LCG.AutoCastGlow_Stop(indicator)

        LCG.ProcGlow_Start(indicator, {color=glowColor, duration=0.6, startAnim=false})
    else
        LCG.ButtonGlow_Stop(indicator)
        LCG.PixelGlow_Stop(indicator)
        LCG.AutoCastGlow_Stop(indicator)
        LCG.ProcGlow_Stop(indicator)
    end
end

local specFrame = CreateFrame("Frame")

local specFilter
local nameList = {}
local nameToPriority = {}

local function GetPriority(class, specId)
    if not specFilter then return end
    if not class then return end
    if not specId or specId == 0 then return end

    local priority
    for ci, ct in pairs(specFilter[2]) do
        if class == ct[1] then
            priority = ci*10
            for si, st in pairs(ct[2]) do
                if specId == st[1] then
                    if st[2] then
                        priority = priority + si
                    else
                        priority = nil
                    end
                    break
                end
            end
            break
        end
    end

    return priority
end

local function UpdateAllUnits()
    if InCombatLockdown() then
        specFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end

    wipe(nameList)
    wipe(nameToPriority)

    for unit in F.IterateGroupMembers() do
        if UnitIsConnected(unit) then
            local name = GetUnitName(unit, true)
            local guid = UnitGUID(unit)
            local info = LGI:GetCachedInfo(guid)
            if info then
                nameToPriority[name] = GetPriority(info.class, info.specId)

            end
            if nameToPriority[name] then
                tinsert(nameList, name)
            end
        end
    end

    if specFilter[3] then
        F.TRemove(nameList, Cell.vars.playerNameShort)
        nameToPriority[Cell.vars.playerNameShort] = nil
    end

    sort(nameList, function(a, b)
        if nameToPriority[a] ~= nameToPriority[b] then
            return nameToPriority[a] < nameToPriority[b]
        else
            return a < b
        end
    end)

    header:SetAttribute("groupingOrder", "")
    header:SetAttribute("groupFilter", nil)
    header:SetAttribute("groupBy", nil)
    header:SetAttribute("nameList", F.TableToString(nameList, ","))
    header:SetAttribute("sortMethod", "NAMELIST")
end

local timer
function specFrame:PrepareUpdate(self, ...)
    specFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")

    if timer then timer:Cancel() end
    timer = C_Timer.NewTimer(1, UpdateAllUnits)
end
specFrame:SetScript("OnEvent", specFrame.PrepareUpdate)

local function EnableSpecFilter(enable)
    if enable then
        specFrame:PrepareUpdate()
        specFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
        LGI.RegisterCallback(specFrame, "GroupInfo_Update", "PrepareUpdate")
    else
        specFrame:UnregisterAllEvents()
        LGI.UnregisterCallback(specFrame, "GroupInfo_Update")
    end
end

local function UpdatePosition()
    if not layoutTable then return end

    local anchor = layoutTable["anchor"]

    quickAssistFrame:ClearAllPoints()
    P.LoadPosition(anchorFrame, layoutTable["position"])

    if CellDB["general"]["menuPosition"] == "top_bottom" then
        P.Size(anchorFrame, 20, 10)

        if anchor == "BOTTOMLEFT" then
            quickAssistFrame:SetPoint("BOTTOMLEFT", anchorFrame, "TOPLEFT", 0, 4)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPLEFT", "BOTTOMLEFT", 0, -3
        elseif anchor == "BOTTOMRIGHT" then
            quickAssistFrame:SetPoint("BOTTOMRIGHT", anchorFrame, "TOPRIGHT", 0, 4)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPRIGHT", "BOTTOMRIGHT", 0, -3
        elseif anchor == "TOPLEFT" then
            quickAssistFrame:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -4)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMLEFT", "TOPLEFT", 0, 3
        elseif anchor == "TOPRIGHT" then
            quickAssistFrame:SetPoint("TOPRIGHT", anchorFrame, "BOTTOMRIGHT", 0, -4)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMRIGHT", "TOPRIGHT", 0, 3
        end
    else
        P.Size(anchorFrame, 10, 20)

        if anchor == "BOTTOMLEFT" then
            quickAssistFrame:SetPoint("BOTTOMLEFT", anchorFrame, "BOTTOMRIGHT", 4, 0)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMRIGHT", "BOTTOMLEFT", -3, 0
        elseif anchor == "BOTTOMRIGHT" then
            quickAssistFrame:SetPoint("BOTTOMRIGHT", anchorFrame, "BOTTOMLEFT", -4, 0)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMLEFT", "BOTTOMRIGHT", 3, 0
        elseif anchor == "TOPLEFT" then
            quickAssistFrame:SetPoint("TOPLEFT", anchorFrame, "TOPRIGHT", 4, 0)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPRIGHT", "TOPLEFT", -3, 0
        elseif anchor == "TOPRIGHT" then
            quickAssistFrame:SetPoint("TOPRIGHT", anchorFrame, "TOPLEFT", -4, 0)
            tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPLEFT", "TOPRIGHT", 3, 0
        end
    end
end

local function UpdateMenu(which)
    if not which or which == "lock" then
        if CellDB["general"]["locked"] then
            config:RegisterForDrag()
        else
            config:RegisterForDrag("LeftButton")
        end
    end

    if not which or which == "fadeOut" then
        if CellDB["general"]["fadeOut"] then
            anchorFrame.fadeOut:Play()
        else
            anchorFrame.fadeIn:Play()
        end
        UpdateAnchor()
    end

    if which == "position" then
        UpdatePosition()
    end
end
Cell.RegisterCallback("UpdateMenu", "QuickAssist_UpdateMenu", UpdateMenu)

local function UpdateQuickAssist(which)
    F.Debug("|cff33937FUpdateQuickAssist:|r", which)

    quickAssistTable = CellDB["quickAssist"][Cell.vars.playerSpecID]
    local groupType = Cell.vars.quickAssistGroupType

    if not (quickAssistTable and quickAssistTable["enabled"]) then
        quickAssistFrame:Hide()
        layoutTable = nil
        styleTable = nil
        spellTable = nil
        quickAssistReady = nil
        F.UpdateOmniCDPosition("Cell-QuickAssist")
        return
    end

    quickAssistFrame:Show()
    layoutTable = quickAssistTable["layout"]
    styleTable = quickAssistTable["style"]
    spellTable = quickAssistTable["spells"]
    quickAssistReady = true

    if not which or which == "layout" then
        UpdatePosition()
        header:ClearAllPoints()
        header:SetPoint(layoutTable["anchor"])

        local width, height = layoutTable["size"][1], layoutTable["size"][2]
        P.Size(quickAssistFrame, width, height)

        header:SetAttribute("_ignore", true) 

        header:SetAttribute("minWidth", P.Scale(width))
        header:SetAttribute("minHeight", P.Scale(height))

        local point, groupRelativePoint, unitSpacing, groupSpacing
        local spacing, x, y = layoutTable["spacingX"], layoutTable["spacingY"]

        if layoutTable["orientation"] == "horizontal" then
            if layoutTable["anchor"] == "BOTTOMLEFT" then
                point, groupRelativePoint = "LEFT", "BOTTOM"
                unitSpacing = layoutTable["spacingX"]
                groupSpacing = layoutTable["spacingY"]
            elseif layoutTable["anchor"] == "BOTTOMRIGHT" then
                point, groupRelativePoint = "RIGHT", "BOTTOM"
                unitSpacing = -layoutTable["spacingX"]
                groupSpacing = layoutTable["spacingY"]
            elseif layoutTable["anchor"] == "TOPLEFT" then
                point, groupRelativePoint = "LEFT", "TOP"
                unitSpacing = layoutTable["spacingX"]
                groupSpacing = layoutTable["spacingY"]
            elseif layoutTable["anchor"] == "TOPRIGHT" then
                point, groupRelativePoint = "RIGHT", "TOP"
                unitSpacing = -layoutTable["spacingX"]
                groupSpacing = layoutTable["spacingY"]
            end

            header:SetAttribute("xOffset", P.Scale(unitSpacing))
            header:SetAttribute("yOffset", 0)
        else
            if layoutTable["anchor"] == "BOTTOMLEFT" then
                point, groupRelativePoint = "BOTTOM", "LEFT"
                unitSpacing = layoutTable["spacingY"]
                groupSpacing = layoutTable["spacingX"]
            elseif layoutTable["anchor"] == "BOTTOMRIGHT" then
                point, groupRelativePoint = "BOTTOM", "RIGHT"
                unitSpacing = layoutTable["spacingY"]
                groupSpacing = -layoutTable["spacingX"]
            elseif layoutTable["anchor"] == "TOPLEFT" then
                point, groupRelativePoint = "TOP", "LEFT"
                unitSpacing = -layoutTable["spacingY"]
                groupSpacing = layoutTable["spacingX"]
            elseif layoutTable["anchor"] == "TOPRIGHT" then
                point, groupRelativePoint = "TOP", "RIGHT"
                unitSpacing = -layoutTable["spacingY"]
                groupSpacing = layoutTable["spacingX"]
            end

            header:SetAttribute("xOffset", 0)
            header:SetAttribute("yOffset", P.Scale(unitSpacing))
        end

        for i = 1, 40 do
            P.Size(header[i], width, height)
            header[i]:ClearAllPoints()
            header[i]:Hide()
        end

        header:SetAttribute("point", point)
        header:SetAttribute("columnAnchorPoint", groupRelativePoint)
        header:SetAttribute("columnSpacing", P.Scale(groupSpacing))
        header:SetAttribute("maxColumns", layoutTable["maxColumns"])

        header:SetAttribute("_ignore", false) 
        header:SetAttribute("unitsPerColumn", layoutTable["unitsPerColumn"])

    end

    if not which or which == "filter" then
        local selectedFilter = groupType and quickAssistTable["filterAutoSwitch"][groupType] or 0

        EnableSpecFilter(false)
        specFilter = nil

        if selectedFilter == 0 then
            header:SetAttribute("showRaid", false)
            header:SetAttribute("showParty", false)
            header:SetAttribute("showPlayer", false)
        else
            header:SetAttribute("showRaid", true)
            header:SetAttribute("showParty", true)
            header:SetAttribute("showPlayer", not quickAssistTable["filters"][selectedFilter][3])

            if quickAssistTable["filters"][selectedFilter][1] == "role" then
                local groupFilter = {}
                for k, v in pairs(quickAssistTable["filters"][selectedFilter][2]) do
                    if v then
                        tinsert(groupFilter, k)
                    end
                end
                groupFilter = table.concat(groupFilter, ",")

                header:SetAttribute("groupingOrder", "TANK,HEALER,DAMAGER")
                header:SetAttribute("groupBy", "ASSIGNEDROLE")
                header:SetAttribute("sortMethod", "NAME")
                header:SetAttribute("groupFilter", groupFilter)

            elseif quickAssistTable["filters"][selectedFilter][1] == "class" then
                local groupFilter = {}
                for k, v in pairs(quickAssistTable["filters"][selectedFilter][2]) do
                    if v[2] then
                        tinsert(groupFilter, v[1])
                    end
                end
                groupFilter = table.concat(groupFilter, ",")

                header:SetAttribute("groupingOrder", groupFilter)
                header:SetAttribute("groupBy", "CLASS")
                header:SetAttribute("sortMethod", "NAME")
                header:SetAttribute("groupFilter", groupFilter)

            elseif quickAssistTable["filters"][selectedFilter][1] == "spec" then
                specFilter = quickAssistTable["filters"][selectedFilter]
                EnableSpecFilter(true)

            elseif quickAssistTable["filters"][selectedFilter][1] == "name" then
                header:SetAttribute("sortMethod", "NAMELIST")
                header:SetAttribute("nameList", table.concat(quickAssistTable["filters"][selectedFilter][2], ","))
                header:SetAttribute("groupingOrder", "")
                header:SetAttribute("groupFilter", nil)
                header:SetAttribute("groupBy", nil)
            end
        end

        F.UpdateOmniCDPosition("Cell-QuickAssist")
    end

    if not which or which == "style" then
        for i = 1, 40 do

            local tex = F.GetBarTextureByName(styleTable["texture"])
            header[i].healthBar:SetStatusBarTexture(tex)
            header[i].healthLoss:SetTexture(tex)
            QuickAssist_UpdateHealthColor(header[i])
            QuickAssist_UpdateNameColor(header[i])

            header[i].nameText:ClearAllPoints()
            header[i].nameText:SetPoint(unpack(styleTable["name"]["position"]))

            local font, fontSize, fontOutline, fontShadow = unpack(styleTable["name"]["font"])
            font = F.GetFont(font)

            local fontFlags
            if fontOutline == "None" then
                fontFlags = ""
            elseif fontOutline == "Outline" then
                fontFlags = "OUTLINE"
            else
                fontFlags = "OUTLINE,MONOCHROME"
            end

            header[i].nameText:SetFont(font, fontSize, fontFlags)

            if fontShadow then
                header[i].nameText:SetShadowOffset(1, -1)
                header[i].nameText:SetShadowColor(0, 0, 0, 1)
            else
                header[i].nameText:SetShadowOffset(0, 0)
                header[i].nameText:SetShadowColor(0, 0, 0, 0)
            end

            header[i].nameText.width = styleTable["name"]["width"]
            header[i].nameText:UpdateName()

            local targetHighlight = header[i].targetHighlight
            local mouseoverHighlight = header[i].mouseoverHighlight
            local size = styleTable["highlightSize"]

            if size == 0 then
                targetHighlight:Hide()
                mouseoverHighlight:Hide()
            else
                P.ClearPoints(targetHighlight)
                P.ClearPoints(mouseoverHighlight)

                if size < 0 then
                    size = abs(size)
                    P.Point(targetHighlight, "TOPLEFT", header[i], "TOPLEFT")
                    P.Point(targetHighlight, "BOTTOMRIGHT", header[i], "BOTTOMRIGHT")
                    P.Point(mouseoverHighlight, "TOPLEFT", header[i], "TOPLEFT")
                    P.Point(mouseoverHighlight, "BOTTOMRIGHT", header[i], "BOTTOMRIGHT")
                else
                    P.Point(targetHighlight, "TOPLEFT", header[i], "TOPLEFT", -size, size)
                    P.Point(targetHighlight, "BOTTOMRIGHT", header[i], "BOTTOMRIGHT", size, -size)
                    P.Point(mouseoverHighlight, "TOPLEFT", header[i], "TOPLEFT", -size, size)
                    P.Point(mouseoverHighlight, "BOTTOMRIGHT", header[i], "BOTTOMRIGHT", size, -size)
                end

                QuickAssist_UpdateTarget(header[i])
            end

            targetHighlight:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size)})
            mouseoverHighlight:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size)})

            targetHighlight:SetBackdropBorderColor(unpack(styleTable["targetColor"]))
            mouseoverHighlight:SetBackdropBorderColor(unpack(styleTable["mouseoverColor"]))
        end
    end

    if not which or which == "mine" then
        wipe(myBuffs_icon)
        wipe(myBuffs_bar)

        for _, t in pairs(spellTable["mine"]["buffs"]) do
            if t[1] > 0 then
                local spellName = F.GetSpellInfo(t[1])
                if spellName then
                    if t[2] == "icon" then
                        myBuffs_icon[spellName] = t[3]
                    else
                        myBuffs_bar[spellName] = t[3]
                    end
                end
            end
        end

    end

    if not which or which == "mine-indicator" then
        local bit = spellTable["mine"]["icon"]
        buffsGlowType = bit["glow"]

        local bbt = spellTable["mine"]["bar"]

        for i = 1, 40 do

            local indicator = header[i].buffIcons

            P.ClearPoints(indicator)
            P.Point(indicator, bit["position"][1], header[i], bit["position"][2], bit["position"][3], bit["position"][4])

            P.Size(indicator, bit["size"][1], bit["size"][2])

            indicator:SetOrientation(bit["orientation"])

            indicator:SetFont(unpack(bit["font"]))
            indicator:ShowDuration(bit["showDuration"])
            indicator:ShowAnimation(bit["showAnimation"])
            indicator:ShowStack(bit["showStack"])

            indicator = header[i].buffBars

            P.ClearPoints(indicator)
            P.Point(indicator, bbt["position"][1], header[i], bbt["position"][2], bbt["position"][3], bbt["position"][4])

            P.Size(indicator, bbt["size"][1], bbt["size"][2])

            indicator:SetOrientation(bbt["orientation"])
        end
    end

    if not which or which == "offensives" then
        wipe(offensiveBuffs)
        wipe(offensiveCasts)

        if spellTable["offensives"]["enabled"] then
            offensiveBuffs = F.ConvertSpellTable_WithClass(spellTable["offensives"]["buffs"], true)
            offensiveCasts = F.ConvertSpellDurationTable_WithClass(spellTable["offensives"]["casts"])
        end

        offensivesEnabled = spellTable["offensives"]["enabled"]
    end

    if not which or which == "offensives-indicator" then
        local oit = spellTable["offensives"]["icon"]
        offensiveIconGlowType = oit["glow"]
        offensiveIconGlowColor = oit["glowColor"]

        local ogt = spellTable["offensives"]["glow"]

        for i = 1, 40 do

            local indicator = header[i].offensiveIcons

            P.ClearPoints(indicator)
            P.Point(indicator, oit["position"][1], header[i], oit["position"][2], oit["position"][3], oit["position"][4])

            P.Size(indicator, oit["size"][1], oit["size"][2])

            indicator:SetOrientation(oit["orientation"])

            indicator:SetFont(unpack(oit["font"]))
            indicator:ShowDuration(oit["showDuration"])
            indicator:ShowAnimation(oit["showAnimation"])
            indicator:ShowStack(oit["showStack"])

            indicator = header[i].offensiveGlow
            indicator:SetFadeOut(ogt["fadeOut"])
            indicator:SetupGlow(ogt["options"])
        end
    end

    if which == "mine" or which == "offensives" or which == "mine-indicator" or which == "offensives-indicator" then
        for i = 1, 40 do
            QuickAssist_UpdateAuras(header[i])
        end
    end
end
Cell.RegisterCallback("UpdateQuickAssist", "UpdateQuickAssist", UpdateQuickAssist)

local function QuickAssist_CreateIndicators(button)

    local buffIcons = I.CreateAura_Icons(button:GetName().."BuffIcons", button.indicatorFrame, 5)
    button.buffIcons = buffIcons
    buffIcons:Show()

    for i = 1, 5 do
        if buffIcons[i].cooldown:IsObjectType("StatusBar") then
            buffIcons[i].cooldown:GetStatusBarTexture():SetAlpha(1)
            buffIcons[i].tex = buffIcons[i]:CreateTexture(nil, "OVERLAY")
            buffIcons[i].tex:SetAllPoints(buffIcons[i].icon)

            hooksecurefunc(buffIcons[i], "SetCooldown", function(self, _, _, _, _, _, _, color, glow)
                self.tex:SetColorTexture(unpack(color))

                ShowGlow(self, glow, color)
            end)
        end
    end

    local buffBars = I.CreateAura_QuickAssistBars(button:GetName().."BuffBars", button.indicatorFrame, 5)
    button.buffBars = buffBars
    buffBars:Show()

    local offensiveIcons = I.CreateAura_Icons(button:GetName().."OffensiveIcons", button.indicatorFrame, 5)
    button.offensiveIcons = offensiveIcons
    offensiveIcons:Show()
    for i = 1, 5 do
        hooksecurefunc(offensiveIcons[i], "SetCooldown", function(self, _, _, _, _, _, _, color, glow)
            ShowGlow(self, glow, color)
        end)
    end

    local offensiveGlow = I.CreateAura_Glow(button:GetName().."OffensiveGlow", button)
    button.offensiveGlow = offensiveGlow
end
U.QuickAssist_CreateIndicators = QuickAssist_CreateIndicators

local function AddonLoaded()
    for i = 1, 40 do
        QuickAssist_CreateIndicators(header[i])
    end
end
Cell.RegisterCallback("AddonLoaded", "QuickAssist_AddonLoaded", AddonLoaded)

local function UpdatePixelPerfect()
    for i = 1, 40 do
        if CELL_BORDER_SIZE ~= 0 then
            header[i]:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(CELL_BORDER_SIZE)})
            header[i]:SetBackdropBorderColor(unpack(CELL_BORDER_COLOR))
        end

        header[i].healthBar:SetPoint("TOPLEFT", header[i], "TOPLEFT", P.Scale(1), P.Scale(-1))
        header[i].healthBar:SetPoint("BOTTOMRIGHT", header[i], "BOTTOMRIGHT", P.Scale(-1), P.Scale(1))
    end
end
Cell.RegisterCallback("UpdatePixelPerfect", "QuickAssist_UpdatePixelPerfect", UpdatePixelPerfect)

local delayedFrame = CreateFrame("Frame")
delayedFrame:SetScript("OnEvent", function()
    delayedFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    Cell.Fire("UpdateQuickAssist")
end)

local function PreUpdateQuickAssist()
    if Cell.vars.instanceType == "pvp" then
        Cell.vars.quickAssistGroupType = "battleground"
    elseif Cell.vars.instanceType == "arena" then
        Cell.vars.quickAssistGroupType = "arena"
    else
        if Cell.vars.groupType == "party" then
            Cell.vars.quickAssistGroupType = "party"
        elseif Cell.vars.groupType == "raid" then
            if Cell.vars.inMythic then
                Cell.vars.quickAssistGroupType = "mythic"
            else
                Cell.vars.quickAssistGroupType = "raid"
            end
        else
            Cell.vars.quickAssistGroupType = nil
        end
    end

    if InCombatLockdown() then
        delayedFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        Cell.Fire("UpdateQuickAssist")
    end
end
Cell.RegisterCallback("EnterInstance", "QuickAssist_EnterInstance", PreUpdateQuickAssist)
Cell.RegisterCallback("LeaveInstance", "QuickAssist_LeaveInstance", PreUpdateQuickAssist)
Cell.RegisterCallback("GroupTypeChanged", "QuickAssist_GroupTypeChanged", PreUpdateQuickAssist)
Cell.RegisterCallback("SpecChanged", "QuickAssist_SpecChanged", PreUpdateQuickAssist)
