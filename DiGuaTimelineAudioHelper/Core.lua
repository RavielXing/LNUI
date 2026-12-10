local addonName, addonTable = ...
local frame = CreateFrame("Frame")
local MEDIA_PATH
local DEFAULT_MEDIA_PATH = "Interface\\AddOns\\DiGuaTimelineAudioHelper\\Media\\"
local MUTE_MEDIA_PATH = "Interface\\AddOns\\DiGuaTimelineAudioHelper\\Mute\\"
local currentVoicePackName

local function FindVoicePackName()
    local candidates = {}
    local numAddOns = C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()

    if numAddOns then
        for i = 1, numAddOns do
            local name = C_AddOns.GetAddOnInfo(i)

            if name and name:sub(1, 6) == "DiGua-" and C_AddOns.IsAddOnLoaded(name) then
                candidates[#candidates + 1] = name
            end
        end
    end

    table.sort(candidates, function(a, b) return a:lower() < b:lower() end)

    return candidates[1]
end

local function RefreshMediaPath()
    currentVoicePackName = nil

    if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.enabled == false then
        MEDIA_PATH = MUTE_MEDIA_PATH
    else
        currentVoicePackName = FindVoicePackName()
        MEDIA_PATH = currentVoicePackName
            and ("Interface\\AddOns\\" .. currentVoicePackName .. "\\Media\\")
            or DEFAULT_MEDIA_PATH
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event, ...)

    if event == "ADDON_LOADED" then
        local loadedAddon = ...

        if loadedAddon == addonName then
            DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
            local db = DiGuaTimelineAudioHelper
            if db.enabled == nil then db.enabled = true end
            if db.ringEnabled == nil then db.ringEnabled = true end
            if db.raidRingDisabled == nil then db.raidRingDisabled = false end
            if db.ringX == nil then db.ringX = 0 end
            if db.ringY == nil then db.ringY = 0 end
            if db.tenSecCountDown == nil then db.tenSecCountDown = false end
            if db.coTankAuraEnabled == nil then db.coTankAuraEnabled = false end
            if db.coTankSize == nil then db.coTankSize = 0 end
            if db.playerDebuffEnabled == nil then db.playerDebuffEnabled = false end
            if db.playerDebuffSize == nil then db.playerDebuffSize = 0 end
            if db.bossVoiceEnabled == nil then db.bossVoiceEnabled = true end
            if db.raidVoiceDisabled == nil then db.raidVoiceDisabled = false end
            if db.forceEncounterWarnings == nil then db.forceEncounterWarnings = true end
            if db.bloodlustOpenSound == nil then db.bloodlustOpenSound = false end
            if db.lfgProposalSound == nil then db.lfgProposalSound = false end
            if db.centerCountdownEnabled == nil then db.centerCountdownEnabled = false end
            if db.centerCountdownSize == nil then db.centerCountdownSize = 0 end
            if db.bossHealthCenterEnabled == nil then db.bossHealthCenterEnabled = false end
            if db.interruptIgnoreFocus == nil then db.interruptIgnoreFocus = false end
            if db.audioChannel == nil then db.audioChannel = "Master" end
            if db.coTankX == nil then db.coTankX = -400 end
            if db.coTankY == nil then db.coTankY = 350 end
            if db.focusCastBarEnabled == nil then db.focusCastBarEnabled = false end
            if db.focusCastBarX == nil then db.focusCastBarX = 0 end
            if db.focusCastBarY == nil then db.focusCastBarY = 140 end
            if db.nameplateTotemTextEnabled == nil then db.nameplateTotemTextEnabled = true end
            if db.normalAuraSoundEnabled == nil then db.normalAuraSoundEnabled = true end
            if db.jingBaoSoundEnabled == nil then db.jingBaoSoundEnabled = true end
            if db.cinematicSkipEnabled == nil then db.cinematicSkipEnabled = true end
            if db.autoGossipEnabled == nil then db.autoGossipEnabled = true end
            if db.coTankGrowLeft == nil then db.coTankGrowLeft = false end
            if db.playerDebuffGrowLeft == nil then db.playerDebuffGrowLeft = false end

            if db.targetAbsorbBarEnabled == nil or db.targetAbsorbBarMigrated == nil then
                db.targetAbsorbBarEnabled = false
                db.targetAbsorbBarMigrated = true
            end

            db.targetAbsorbAnchorEnabled = nil
            if db.targetAbsorbX == nil then db.targetAbsorbX = 0 end
            if db.targetAbsorbY == nil or db.targetAbsorbY == 370 then db.targetAbsorbY = 223 end
            self:UnregisterEvent("ADDON_LOADED")
        end
    elseif event == "PLAYER_LOGIN" then
        RefreshMediaPath()

        if currentVoicePackName then
        end

        if addonTable.ClearAllTimelineSounds then addonTable.ClearAllTimelineSounds() end
        if addonTable.RegisterAllTimelineSounds then addonTable.RegisterAllTimelineSounds() end
        if addonTable.RegisterNormalAuras then addonTable.RegisterNormalAuras() end

        if DiGuaTimelineAudioHelper.forceEncounterWarnings and not C_AddOns.IsAddOnLoaded("BigWigs") then
            C_Timer.After(2, function() SetCVar("encounterWarningsEnabled", 1) end)
        end

        SetCVar("Sound_NumChannels", 128)
        C_Timer.After(2, function()
        end)

        if DiGuaTimelineMainFrame then
            DiGuaTimelineEnableCheck:SetChecked(DiGuaTimelineAudioHelper.enabled)
            DiGuaTimelineRingCheck:SetChecked(DiGuaTimelineAudioHelper.ringEnabled)
            DiGuaTimelineRaidRingCheck:SetChecked(DiGuaTimelineAudioHelper.raidRingDisabled)
            DiGuaTimelineChannelCheck:SetChecked(DiGuaTimelineAudioHelper.audioChannel == "Ambience")
            DiGuaTimelineTenSecCheck:SetChecked(DiGuaTimelineAudioHelper.tenSecCountDown)
            DiGuaTimelineCoTankCheck:SetChecked(DiGuaTimelineAudioHelper.coTankAuraEnabled)
            DiGuaTimelineBossVoiceCheck:SetChecked(DiGuaTimelineAudioHelper.bossVoiceEnabled)
            DiGuaTimelineRaidVoiceCheck:SetChecked(DiGuaTimelineAudioHelper.raidVoiceDisabled)
            DiGuaTimelineForceWarningsCheck:SetChecked(DiGuaTimelineAudioHelper.forceEncounterWarnings)
            DiGuaTimelineBloodlustSoundCheck:SetChecked(DiGuaTimelineAudioHelper.bloodlustOpenSound)
            DiGuaTimelineLfgProposalCheck:SetChecked(DiGuaTimelineAudioHelper.lfgProposalSound)
            DiGuaTimelineCenterCountdownCheck:SetChecked(DiGuaTimelineAudioHelper.centerCountdownEnabled)
            DiGuaTimelineInterruptFocusCheck:SetChecked(DiGuaTimelineAudioHelper.interruptIgnoreFocus)
            DiGuaTimelinePlayerDebuffCheck:SetChecked(DiGuaTimelineAudioHelper.playerDebuffEnabled)
            DiGuaTimelineFocusCastBarCheck:SetChecked(DiGuaTimelineAudioHelper.focusCastBarEnabled)
            DiGuaTimelineTotemTextCheck:SetChecked(DiGuaTimelineAudioHelper.nameplateTotemTextEnabled)
            DiGuaTimelineAuraSoundCheck:SetChecked(not DiGuaTimelineAudioHelper.normalAuraSoundEnabled)
            DiGuaTimelineJingBaoSoundCheck:SetChecked(not DiGuaTimelineAudioHelper.jingBaoSoundEnabled)
            DiGuaTimelineBossHealthPctCheck:SetChecked(DiGuaTimelineAudioHelper.bossHealthCenterEnabled)
            DiGuaTimelineCinematicSkipCheck:SetChecked(DiGuaTimelineAudioHelper.cinematicSkipEnabled)
            DiGuaTimelineAutoGossipCheck:SetChecked(DiGuaTimelineAudioHelper.autoGossipEnabled)
            DiGuaTimelineCoTankGrowLeftCheck:SetChecked(DiGuaTimelineAudioHelper.coTankGrowLeft)
            DiGuaTimelinePlayerDebuffGrowLeftCheck:SetChecked(DiGuaTimelineAudioHelper.playerDebuffGrowLeft)
            DiGuaTimelineTargetAbsorbAnchorCheck:SetChecked(DiGuaTimelineAudioHelper.targetAbsorbBarEnabled == true)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if DiGuaTimelineAudioHelper.forceEncounterWarnings then
            C_Timer.After(3, function()
                SetCVar("encounterWarningsEnabled", 1)
            end)
        end
    end
end)

local f = CreateFrame("Frame", "DiGuaTimelineMainFrame", UIParent, "BasicFrameTemplateWithInset")
f:SetSize(470, 590)
f:SetPoint("CENTER")
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", f.StopMovingOrSizing)
f:Hide()
f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
f.title:SetPoint("TOP", f.TitleBg, "TOP", 0, -3)
f.title:SetText("DiGua 控制台")

local function GetAddonVersion()
    local fn = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    if type(fn) ~= "function" then return nil end
    local ok, ver = pcall(fn, addonName, "Version")
    if not ok or ver == nil then return nil end
    if issecretvalue and issecretvalue(ver) then return nil end

    return tostring(ver)
end

local versionText = GetAddonVersion()
f.version = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
f.version:SetPoint("RIGHT", f.TitleBg, "RIGHT", -26, 0)
f.version:SetText(versionText and ("v" .. versionText) or "v?")
f.version:SetTextColor(0.6, 0.8, 1)

local function CreateColumnTitle(text, xOffset, yOffset)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    label:SetPoint("TOPLEFT", xOffset, yOffset)
    label:SetText(text)
    label:SetTextColor(1, 0.82, 0)

    return label
end

local divider = CreateFrame("Frame", nil, f, "BackdropTemplate")
divider:SetPoint("TOP", f, "TOP", 0, -28)
divider:SetPoint("BOTTOM", f, "BOTTOM", 0, 12)
divider:SetWidth(1)
divider:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
divider:SetBackdropColor(1, 1, 1, 0.5)
CreateColumnTitle("声音", 110, -30)
CreateColumnTitle("图形", 340, -30)

local function CreateCheckButton(name, labelText, xOffset, yOffsetY, onClickFunc)
    local cb = CreateFrame("CheckButton", name, f, "ChatConfigCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", xOffset, yOffsetY)
    local cbText = _G[name .. "Text"]
    cbText:SetText(labelText)
    cbText:SetTextColor(1, 0.82, 0)
    cb:SetScript("OnClick", onClickFunc)

    return cb
end

local SLIDER_H = 34

local function CreateSizeSlider(name, labelText, xOffset, yOffsetY, minStep, maxStep)
    local s = CreateFrame("Slider", name, f, "OptionsSliderTemplate")
    s:SetPoint("TOPLEFT", xOffset, yOffsetY)
    s:SetMinMaxValues(tonumber(minStep) or 0, tonumber(maxStep) or 9)
    s:SetValueStep(1)
    s:SetObeyStepOnDrag(true)
    s:SetWidth(190 * 0.92)
    s:SetHeight(16)
    local text = _G[name .. "Text"]

    if text then
        text:ClearAllPoints()
        text:SetPoint("TOP", s, "BOTTOM", 0, -3)
        text:SetJustifyH("CENTER")
        text:SetText(labelText)
        text:SetTextColor(1, 0.82, 0)
        text:Show()
    end

    local value = _G[name .. "Value"]
    if value then value:Hide() end
    local low, high = _G[name .. "Low"], _G[name .. "High"]
    if low then low:Hide() end
    if high then high:Hide() end

    return s, text, value, low, high
end

local cb = CreateCheckButton("DiGuaTimelineEnableCheck", "启用语音", 20, -55, function(self)
    DiGuaTimelineAudioHelper.enabled = self:GetChecked()
    RefreshMediaPath()
    if addonTable.ReloadTimelineSounds then addonTable.ReloadTimelineSounds() end
    if addonTable.ReloadNormalAuras then addonTable.ReloadNormalAuras() end
    print("|cffffd100[DiGua]|r 整体音效状态: " .. (DiGuaTimelineAudioHelper.enabled and "|cff00ff00已开启|r" or "|cffff0000已禁用|r"))
end)

local cbChannel = CreateCheckButton("DiGuaTimelineChannelCheck", "整体音效使用环境音频道", 20, -80, function(self)
    local isAmbience = self:GetChecked()
    DiGuaTimelineAudioHelper.audioChannel = isAmbience and "Ambience" or "Master"
    if addonTable.ReloadTimelineSounds then addonTable.ReloadTimelineSounds() end
    if addonTable.ReloadNormalAuras then addonTable.ReloadNormalAuras() end
    print("|cffffd100[DiGua]|r 整体音效声道已切换至: " .. (isAmbience and "|cff00ff00环境音 (Ambience)|r" or "|cffffd100主音量 (Master)|r"))
end)

local cbTenSec = CreateCheckButton("DiGuaTimelineTenSecCheck", "开怪 10 秒语音倒数", 20, -105, function(self)
    DiGuaTimelineAudioHelper.tenSecCountDown = self:GetChecked()
    print("|cffffd100[DiGua]|r 开怪 10 秒语音倒数: " .. (DiGuaTimelineAudioHelper.tenSecCountDown and "|cff00ff00已开启 (10秒)|r" or "|cffff0000未开启 (默认5秒)|r"))
end)

local cbBossVoice = CreateCheckButton("DiGuaTimelineBossVoiceCheck", "开启首领语音警报", 20, -130, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.bossVoiceEnabled = isEnabled
    if addonTable.ReloadTimelineSounds then addonTable.ReloadTimelineSounds() end
    print("|cffffd100[DiGua]|r 首领语音警报功能: " .. (isEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbBloodlustSound = CreateCheckButton("DiGuaTimelineBloodlustSoundCheck", "嗜血开启提示语音", 20, -155, function(self)
    DiGuaTimelineAudioHelper.bloodlustOpenSound = self:GetChecked()
    print("|cffffd100[DiGua]|r 嗜血开启提示语音: " .. (DiGuaTimelineAudioHelper.bloodlustOpenSound and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbLfgProposal = CreateCheckButton("DiGuaTimelineLfgProposalCheck", "副本组队就绪提示语音", 20, -180, function(self)
    DiGuaTimelineAudioHelper.lfgProposalSound = self:GetChecked()
    print("|cffffd100[DiGua]|r 副本组队就绪提示语音: " .. (DiGuaTimelineAudioHelper.lfgProposalSound and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbInterruptFocus = CreateCheckButton("DiGuaTimelineInterruptFocusCheck", "有焦点也播报周围怪物打断", 20, -205, function(self)
    DiGuaTimelineAudioHelper.interruptIgnoreFocus = self:GetChecked()
    print("|cffffd100[DiGua]|r 有焦点也播报周围怪物打断: " .. (DiGuaTimelineAudioHelper.interruptIgnoreFocus and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbAuraSound = CreateCheckButton("DiGuaTimelineAuraSoundCheck", "关闭光环音效", 20, -230, function(self)
    local disabled = self:GetChecked()
    DiGuaTimelineAudioHelper.normalAuraSoundEnabled = not disabled

    if disabled then
        if addonTable.UnregisterNormalAuras then addonTable.UnregisterNormalAuras() end
    else
        if addonTable.ReloadNormalAuras then addonTable.ReloadNormalAuras() end
    end

    print("|cffffd100[DiGua]|r 关闭光环音效: " .. (disabled and "|cffff0000已关闭（光环静音）|r" or "|cff00ff00已开启（光环有声）|r"))
end)

local cbJingBaoSound = CreateCheckButton("DiGuaTimelineJingBaoSoundCheck", "关闭踩地板警报音", 20, -255, function(self)
    local disabled = self:GetChecked()
    DiGuaTimelineAudioHelper.jingBaoSoundEnabled = not disabled
    if addonTable.ReloadNormalAuras then addonTable.ReloadNormalAuras() end
    print("|cffffd100[DiGua]|r 踩地板警报音: " .. (disabled and "|cffff0000已关闭（JingBao 警报音静音）|r" or "|cff00ff00已开启|r"))
end)

local cbRaidVoice = CreateCheckButton("DiGuaTimelineRaidVoiceCheck", "禁用团本语音", 20, -345, function(self)
    local disabled = self:GetChecked()
    DiGuaTimelineAudioHelper.raidVoiceDisabled = disabled
    if addonTable.ReloadTimelineSounds then addonTable.ReloadTimelineSounds() end
    if addonTable.ReloadNormalAuras then addonTable.ReloadNormalAuras() end
    print("|cffffd100[DiGua]|r 禁用团本语音: " .. (disabled and "|cffff0000已勾选（团本首领语音静音）|r" or "|cff00ff00未勾选（正常播放）|r"))
end)

local cbRing = CreateCheckButton("DiGuaTimelineRingCheck", "显示倒计时圆环", 250, -55, function(self)
    DiGuaTimelineAudioHelper.ringEnabled = self:GetChecked()

    if not DiGuaTimelineAudioHelper.ringEnabled and addonTable.ForceHideRingFrame then
        addonTable.ForceHideRingFrame()
    end

    if addonTable.RefreshForeignDebuffRing then addonTable.RefreshForeignDebuffRing() end
    print("|cffffd100[DiGua]|r 倒计时圆环图标状态: " .. (DiGuaTimelineAudioHelper.ringEnabled and "|cff00ff00已显示|r" or "|cffff0000已隐藏|r"))
    if addonTable.RefreshRingAnchor then addonTable.RefreshRingAnchor(f:IsShown()) end
end)

local cbRaidRing = CreateCheckButton("DiGuaTimelineRaidRingCheck", "团本中关闭倒计时圆环", 250, -475, function(self)
    local disabled = self:GetChecked()
    DiGuaTimelineAudioHelper.raidRingDisabled = disabled

    if disabled and addonTable.ForceHideRingFrame then
        addonTable.ForceHideRingFrame()
    end

    print("|cffffd100[DiGua]|r 团本中关闭倒计时圆环: " .. (disabled and "|cffff0000已勾选（团本战斗中不显示圆环）|r" or "|cff00ff00未勾选（团本正常显示）|r"))
end)

local cbCoTank = CreateCheckButton("DiGuaTimelineCoTankCheck", "副坦减益监控", 250, -80, function(self)
    DiGuaTimelineAudioHelper.coTankAuraEnabled = self:GetChecked()
    print("|cffffd100[DiGua]|r 副坦减益图标: " .. (DiGuaTimelineAudioHelper.coTankAuraEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
    if addonTable.RefreshAnchorState then addonTable.RefreshAnchorState(f:IsShown()) end
    if addonTable.UpdateRaidTankAuras then addonTable.UpdateRaidTankAuras() end
end)

local cbCoTankGrowLeft = CreateCheckButton("DiGuaTimelineCoTankGrowLeftCheck", "向左生长", 375, -80, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.coTankGrowLeft = isEnabled
    if addonTable.SetCoTankGrowLeft then addonTable.SetCoTankGrowLeft(isEnabled) end
    print("|cffffd100[DiGua]|r 副坦减益图标生长方向: " .. (isEnabled and "|cff00ff00向左|r" or "|cff00ff00向右|r"))
end)

cbCoTank:SetHitRectInsets(0, -95, 0, 0)
cbCoTankGrowLeft:SetHitRectInsets(0, -65, 0, 0)
local coTankSizeSlider, coTankSizeText, coTankSizeValue, coTankSizeLow, coTankSizeHigh =
    CreateSizeSlider("DiGuaTimelineCoTankSizeSlider", "副坦减益图标大小", 250, -120, -2, 9)
local coTankSizeUpdating = false

local function UpdateCoTankSizeLabel(value)

    if coTankSizeValue then
        coTankSizeValue:SetText(format("%d%%", math.floor((1 + (value or 0) * 0.1) * 100 + 0.5)))
    end
end

coTankSizeSlider:SetScript("OnValueChanged", function(self, value)
    if coTankSizeUpdating then return end
    value = math.floor(value + 0.5)
    DiGuaTimelineAudioHelper.coTankSize = value
    if addonTable.SetCoTankAuraSize then addonTable.SetCoTankAuraSize(value) end
    UpdateCoTankSizeLabel(value)
end)

coTankSizeUpdating = true
coTankSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).coTankSize) or 0)
coTankSizeUpdating = false
UpdateCoTankSizeLabel(coTankSizeSlider:GetValue())
local cbForceWarnings = CreateCheckButton("DiGuaTimelineForceWarningsCheck", "自动开启暴雪文字预警", 250, -170, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.forceEncounterWarnings = isEnabled

    if isEnabled then
        SetCVar("encounterWarningsEnabled", 1)
    end

    print("|cffffd100[DiGua]|r 自动开启暴雪文字预警: " .. (isEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbCenterCountdown = CreateCheckButton("DiGuaTimelineCenterCountdownCheck", "技能剩余5秒中央倒计时", 250, -195, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.centerCountdownEnabled = isEnabled
    if addonTable.SetCenterCountdownEnabled then addonTable.SetCenterCountdownEnabled(isEnabled) end
    if addonTable.RefreshAnchorState then addonTable.RefreshAnchorState(f:IsShown()) end
    print("|cffffd100[DiGua]|r 技能剩余5秒中央倒计时: " .. (isEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbPlayerDebuff = CreateCheckButton("DiGuaTimelinePlayerDebuffCheck", "玩家减益图标", 250, -285, function(self)
    DiGuaTimelineAudioHelper.playerDebuffEnabled = self:GetChecked()
    print("|cffffd100[DiGua]|r 玩家减益图标: " .. (DiGuaTimelineAudioHelper.playerDebuffEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
    if addonTable.SetPlayerDebuffEnabled then addonTable.SetPlayerDebuffEnabled(self:GetChecked()) end
end)

local cbPlayerDebuffGrowLeft = CreateCheckButton("DiGuaTimelinePlayerDebuffGrowLeftCheck", "向左生长", 375, -285, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.playerDebuffGrowLeft = isEnabled
    if addonTable.SetPlayerDebuffGrowLeft then addonTable.SetPlayerDebuffGrowLeft(isEnabled) end
    print("|cffffd100[DiGua]|r 玩家减益图标生长方向: " .. (isEnabled and "|cff00ff00向左|r" or "|cff00ff00向右|r"))
end)

cbPlayerDebuff:SetHitRectInsets(0, -95, 0, 0)
cbPlayerDebuffGrowLeft:SetHitRectInsets(0, -65, 0, 0)
local playerDebuffSizeSlider, playerDebuffSizeText, playerDebuffSizeValue,
    playerDebuffSizeLow, playerDebuffSizeHigh =
    CreateSizeSlider("DiGuaTimelinePlayerDebuffSizeSlider", "玩家减益图标大小", 250, -325, -2, 9)
local playerDebuffSizeUpdating = false

local function UpdatePlayerDebuffSizeLabel(value)

    if playerDebuffSizeValue then
        playerDebuffSizeValue:SetText(format("%d%%", math.floor((1 + (value or 0) * 0.1) * 100 + 0.5)))
    end
end

playerDebuffSizeSlider:SetScript("OnValueChanged", function(self, value)
    if playerDebuffSizeUpdating then return end
    value = math.floor(value + 0.5)
    DiGuaTimelineAudioHelper.playerDebuffSize = value
    if addonTable.SetPlayerDebuffSize then addonTable.SetPlayerDebuffSize(value) end
    UpdatePlayerDebuffSizeLabel(value)
end)

playerDebuffSizeUpdating = true
playerDebuffSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).playerDebuffSize) or 0)
playerDebuffSizeUpdating = false
UpdatePlayerDebuffSizeLabel(playerDebuffSizeSlider:GetValue())
local cbFocusCastBar = CreateCheckButton("DiGuaTimelineFocusCastBarCheck", "焦点特定技能施法条(测试版)", 250, -375, function(self)
    DiGuaTimelineAudioHelper.focusCastBarEnabled = self:GetChecked()
    print("|cffffd100[DiGua]|r 焦点特定技能施法条(测试版): " .. (DiGuaTimelineAudioHelper.focusCastBarEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
    if addonTable.RefreshFocusCastBarState then addonTable.RefreshFocusCastBarState(f:IsShown()) end
end)

local cbTotemText = CreateCheckButton("DiGuaTimelineTotemTextCheck", "姓名板显示\"图腾\"文字", 250, -400, function(self)
    DiGuaTimelineAudioHelper.nameplateTotemTextEnabled = self:GetChecked()
    if addonTable.SetNameplateTotemTextEnabled then addonTable.SetNameplateTotemTextEnabled(self:GetChecked()) end
    print("|cffffd100[DiGua]|r 姓名板显示\"图腾\"文字: " .. (DiGuaTimelineAudioHelper.nameplateTotemTextEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbBossHealthPct = CreateCheckButton("DiGuaTimelineBossHealthPctCheck", "首领转阶段血量百分比", 250, -425, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.bossHealthCenterEnabled = isEnabled
    if addonTable.SetBossHealthEnabled then addonTable.SetBossHealthEnabled(isEnabled) end
    print("|cffffd100[DiGua]|r 首领转阶段血量百分比: " .. (isEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbCinematicSkip = CreateCheckButton("DiGuaTimelineCinematicSkipCheck", "自动跳过过场动画", 250, -450, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.cinematicSkipEnabled = isEnabled
    print("|cffffd100[DiGua]|r 自动跳过过场动画: " .. (isEnabled and "|cff00ff00已开启（指定副本内自动跳过）|r" or "|cffff0000已关闭（动画正常播放）|r"))
end)

local cbAutoGossip = CreateCheckButton("DiGuaTimelineAutoGossipCheck", "赛季五人本自动对话", 250, -500, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.autoGossipEnabled = isEnabled
    print("|cffffd100[DiGua]|r 赛季五人本自动对话: " .. (isEnabled and "|cff00ff00已开启|r" or "|cffff0000已关闭|r"))
end)

local cbTargetAbsorbAnchor = CreateCheckButton("DiGuaTimelineTargetAbsorbAnchorCheck", "boss1 护盾条", 250, -525, function(self)
    local isEnabled = self:GetChecked()
    DiGuaTimelineAudioHelper.targetAbsorbBarEnabled = isEnabled

    if addonTable.SetTargetAbsorbBarEnabled then
        addonTable.SetTargetAbsorbBarEnabled(isEnabled)
    elseif addonTable.RefreshTargetAbsorbAnchor then
        addonTable.RefreshTargetAbsorbAnchor(f:IsShown())
    end

    print("|cffffd100[DiGua]|r boss1 护盾条: " .. (isEnabled and "|cff00ff00已开启（含定位框）|r" or "|cffff0000已关闭|r"))
end)

local masterVolumeSlider, masterVolumeText, masterVolumeValue, masterVolumeLow, masterVolumeHigh =
    CreateSizeSlider("DiGuaTimelineMasterVolumeSlider", "主音量", 20, -295)
masterVolumeSlider:SetMinMaxValues(0, 1)
masterVolumeSlider:SetValueStep(0.05)
masterVolumeSlider:SetWidth(150)
if masterVolumeLow then masterVolumeLow:SetText("0%") end
if masterVolumeHigh then masterVolumeHigh:SetText("100%") end

if masterVolumeValue then
    masterVolumeValue:ClearAllPoints()
    masterVolumeValue:SetPoint("TOP", masterVolumeSlider, "BOTTOM", 0, -16)
    masterVolumeValue:Show()
end

local masterVolumeUpdating = false

local function UpdateMasterVolumeLabel(value)

    if masterVolumeValue then
        masterVolumeValue:SetText(format("%d%%", math.floor((value or 0) * 100 + 0.5)))
    end
end

masterVolumeSlider:SetScript("OnValueChanged", function(self, value)
    if masterVolumeUpdating then return end
    SetCVar("Sound_MasterVolume", value)
    UpdateMasterVolumeLabel(value)
end)

masterVolumeUpdating = true
masterVolumeSlider:SetValue(tonumber(GetCVar("Sound_MasterVolume")) or 1)
masterVolumeUpdating = false
UpdateMasterVolumeLabel(masterVolumeSlider:GetValue())
local centerSizeSlider, centerSizeText, centerSizeValue, centerSizeLow, centerSizeHigh =
    CreateSizeSlider("DiGuaTimelineCenterSizeSlider", "中央倒计时整体大小", 250, -235)
local centerSizeUpdating = false

local function UpdateCenterSizeLabel(value)

    if centerSizeValue then
        centerSizeValue:SetText(format("%d档", math.floor((value or 0) + 0.5) + 1))
    end
end

centerSizeSlider:SetScript("OnValueChanged", function(self, value)
    if centerSizeUpdating then return end
    value = math.floor(value + 0.5)
    DiGuaTimelineAudioHelper.centerCountdownSize = value
    if addonTable.SetCenterCountdownSize then addonTable.SetCenterCountdownSize(value) end
    UpdateCenterSizeLabel(value)
end)

centerSizeUpdating = true
centerSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).centerCountdownSize) or 0)
centerSizeUpdating = false
UpdateCenterSizeLabel(centerSizeSlider:GetValue())
f:SetScript("OnShow", function()
    if addonTable.RefreshAnchorState then addonTable.RefreshAnchorState(true) end

    if coTankSizeSlider then
        coTankSizeUpdating = true
        coTankSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).coTankSize) or 0)
        coTankSizeUpdating = false
        UpdateCoTankSizeLabel(coTankSizeSlider:GetValue())
    end

    if addonTable.RefreshFocusCastBarState then addonTable.RefreshFocusCastBarState(true) end
    if addonTable.RefreshTargetAbsorbAnchor then addonTable.RefreshTargetAbsorbAnchor(true) end
    if addonTable.RefreshPlayerDebuffAnchor then addonTable.RefreshPlayerDebuffAnchor(true) end
    if addonTable.RefreshBossHealthPctAnchor then addonTable.RefreshBossHealthPctAnchor(true) end
    if addonTable.RefreshRingAnchor then addonTable.RefreshRingAnchor(true) end

    if masterVolumeSlider then
        masterVolumeUpdating = true
        masterVolumeSlider:SetValue(tonumber(GetCVar("Sound_MasterVolume")) or 1)
        masterVolumeUpdating = false
        UpdateMasterVolumeLabel(masterVolumeSlider:GetValue())
    end

    if centerSizeSlider then
        centerSizeUpdating = true
        centerSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).centerCountdownSize) or 0)
        centerSizeUpdating = false
        UpdateCenterSizeLabel(centerSizeSlider:GetValue())
    end

    if playerDebuffSizeSlider then
        playerDebuffSizeUpdating = true
        playerDebuffSizeSlider:SetValue(tonumber((DiGuaTimelineAudioHelper or {}).playerDebuffSize) or 0)
        playerDebuffSizeUpdating = false
        UpdatePlayerDebuffSizeLabel(playerDebuffSizeSlider:GetValue())
    end
end)

f:SetScript("OnHide", function()
    if addonTable.RefreshAnchorState then addonTable.RefreshAnchorState(false) end
    if addonTable.RefreshFocusCastBarState then addonTable.RefreshFocusCastBarState(false) end
    if addonTable.RefreshTargetAbsorbAnchor then addonTable.RefreshTargetAbsorbAnchor(false) end
    if addonTable.RefreshPlayerDebuffAnchor then addonTable.RefreshPlayerDebuffAnchor(false) end
    if addonTable.RefreshBossHealthPctAnchor then addonTable.RefreshBossHealthPctAnchor(false) end
    if addonTable.RefreshRingAnchor then addonTable.RefreshRingAnchor(false) end
end)

SLASH_DIGUA1 = "/digua"
SLASH_DIGUA2 = "/dg"

SlashCmdList["DIGUA"] = function(msg)
    msg = tostring(msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

    if msg == "sliderinfo" then
        local function rel(frame)
            if not frame or not frame.GetTop then return nil end
            local top = select(1, frame:GetTop())
            local bottom = select(2, frame:GetBottom())
            local pTop = select(1, f:GetTop())
            if not top or not pTop then return nil end

            return top - pTop, bottom - pTop
        end

        local list = {
            { "副坦减益图标大小", coTankSizeSlider },
            { "中央倒计时整体大小", centerSizeSlider },
            { "玩家减益图标大小", playerDebuffSizeSlider },
            { "主音量", masterVolumeSlider },
        }
        print("|cffffd100[DiGua]|r 滑块几何诊断（相对面板顶边，单位像素）：")

        for _, item in ipairs(list) do
            local label, s = item[1], item[2]
            local sTop, sBottom = rel(s)
            local tTop, tBottom = rel(s and s.Text)
            local lTop, lBottom = rel(s and s.Low)
            print(format("  %s: 滑块[%s ~ %s] 标题[%s ~ %s] 标签[%s ~ %s]",
                label,
                tostring(sTop and math.floor(sTop + 0.5)),
                tostring(sBottom and math.floor(sBottom + 0.5)),
                tostring(tTop and math.floor(tTop + 0.5)),
                tostring(tBottom and math.floor(tBottom + 0.5)),
                tostring(lTop and math.floor(lTop + 0.5)),
                tostring(lBottom and math.floor(lBottom + 0.5))))
        end

        return
    end

    if f:IsShown() then f:Hide() else f:Show() end
end

addonTable.GetMediaPath = function() return MEDIA_PATH end
addonTable.GetDefaultMediaPath = function() return DEFAULT_MEDIA_PATH end
addonTable.GetAudioChannel = function() return DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master" end
addonTable.GetVoicePackName = function() return currentVoicePackName end