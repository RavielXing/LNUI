local addon = ...
local GetTime, format = GetTime, string.format
local floor, abs = math.floor, math.abs

local CLASS_COLORS = {
    ["WARRIOR"]     = { r = 0.78, g = 0.61, b = 0.43 },
    ["PALADIN"]     = { r = 0.96, g = 0.55, b = 0.73 },
    ["HUNTER"]      = { r = 0.67, g = 0.83, b = 0.45 },
    ["ROGUE"]       = { r = 1.00, g = 0.96, b = 0.41 },
    ["PRIEST"]      = { r = 1.00, g = 1.00, b = 1.00 },
    ["DEATHKNIGHT"] = { r = 0.77, g = 0.12, b = 0.23 },
    ["SHAMAN"]      = { r = 0.00, g = 0.44, b = 0.87 },
    ["MAGE"]        = { r = 0.41, g = 0.80, b = 0.94 },
    ["WARLOCK"]     = { r = 0.58, g = 0.51, b = 0.79 },
    ["MONK"]        = { r = 0.00, g = 1.00, b = 0.59 },
    ["DRUID"]       = { r = 1.00, g = 0.49, b = 0.04 },
    ["DEMONHUNTER"] = { r = 0.64, g = 0.19, b = 0.79 },
    ["EVOKER"]      = { r = 0.20, g = 0.58, b = 0.50 },
}

local CLASS_ICON_COORDS = {
    WARRIOR     = {0, 0.125, 0, 0.125},
    MAGE        = {0.125, 0.25, 0, 0.125},
    ROGUE       = {0.25, 0.375, 0, 0.125},
    DRUID       = {0.375, 0.5, 0, 0.125},
    EVOKER      = {0.5, 0.625, 0, 0.125},
    HUNTER      = {0, 0.125, 0.125, 0.25},
    SHAMAN      = {0.125, 0.25, 0.125, 0.25},
    PRIEST      = {0.25, 0.375, 0.125, 0.25},
    WARLOCK     = {0.375, 0.5, 0.125, 0.25},
    PALADIN     = {0, 0.125, 0.25, 0.375},
    DEATHKNIGHT = {0.125, 0.25, 0.25, 0.375},
    MONK        = {0.25, 0.375, 0.25, 0.375},
    DEMONHUNTER = {0.375, 0.5, 0.25, 0.375},
}

local FACTION_ICONS = {
    Alliance = "Interface\\FriendsFrame\\PlusManz-Alliance",
    Horde = "Interface\\FriendsFrame\\PlusManz-Horde",
}

local FACTION_BACKGROUNDS = {
    Horde = "Interface\\AddOns\\163UI_CombatTimer\\CombatIndicator1.tga",
    Alliance = "Interface\\AddOns\\163UI_CombatTimer\\CombatIndicator2.tga",
}

local CLASS_ICON_TEXTURE = "Interface\\AddOns\\163UI_CombatTimer\\fabledrealmv2.tga"
local BANNER_BG_ATLAS = "bonusobjectives-title-bg"
local DEFAULT_FONT = "Fonts\\FRIZQT__.ttf"
local TIMER_INTERVAL = 0.04

local TRANSLATION_KEYS = {
    "BG1Translation", "TitleTranslation", "BonusLabelTranslation",
    "IconTranslation", "LeftFactionTranslation", "RightFactionTranslation",
}

local ANIM_DELAY_KEYS = {
    "BG1Alpha", "TitleAlpha", "BLAlpha", "IconAlpha",
    "BG1Scale", "TitleScale", "BLScale", "IconScale",
    "BG1Translation", "TitleTranslation", "BonusLabelTranslation", "IconTranslation",
    "LeftFactionAlpha", "LeftFactionScale", "LeftFactionTranslation",
    "RightFactionAlpha", "RightFactionScale", "RightFactionTranslation",
}

local TEXT_ENTER = LOCALE_zhCN and "进入战斗" or "進入戰鬥"
local TEXT_LEAVE = LOCALE_zhCN and "离开战斗" or "離開戰鬥"
local TEXT_LABEL = LOCALE_zhCN and "战斗计时" or "戰鬥計時"
local TEXT_TITLE = LOCALE_zhCN and "战斗计时" or "戰鬥計時"
local TEXT_TIP_ENTER_LEAVE = LOCALE_zhCN and "进入/离开战斗提示" or "進入/離開戰鬥提示"
local TEXT_TIP_RECORD = LOCALE_zhCN and "记录战斗持续时间" or "記錄戰鬥持續時間"
local TEXT_TIP_LAST = LOCALE_zhCN and "上次战斗：" or "上次戰鬥："
local TEXT_TIP_BEST = LOCALE_zhCN and "最长战斗：" or "最長戰鬥："
local TEXT_TIP_CONTEXT = LOCALE_zhCN and "<右键点击>进行设置" or "<右鍵點擊>進行設置"

local EnterBanner, LeaveBanner = CombatTimerEnterBanner, CombatTimerLeaveBanner

local classColor, classCoords, playerFaction, precision = nil, nil, nil, 0.01

local function Cfg(path, default)
    local value = U1GetCfgValue(addon, path, true)
    if value == nil then return default end
    return value
end

local function SafeGetFont(fontObject)
    local fontFile, fontHeight, fontFlags = fontObject:GetFont()
    if not fontHeight or fontHeight <= 0 then
        fontHeight = 13
    end
    if not fontFile or fontFile == "" then
        fontFile = DEFAULT_FONT
    end
    return fontFile, fontHeight, fontFlags or ""
end

local safeFontFile, safeFontHeight = SafeGetFont(ChatFontNormal)

local function RefreshPlayerInfo()
    local _, class = UnitClass("player")
    classColor = CLASS_COLORS[class] or { r = 1, g = 1, b = 0 }
    classCoords = CLASS_ICON_COORDS[class] or CLASS_ICON_COORDS.WARRIOR
    playerFaction = UnitFactionGroup("player") or "Alliance"
end

local function ForEachBanner(fn)
    if EnterBanner then fn(EnterBanner) end
    if LeaveBanner then fn(LeaveBanner) end
end

RefreshPlayerInfo()

local U1CT = WW:Frame("U1CT", UIParent):Size(130, 27):TOP(0, -23)
:CreateTexture():Key("bg"):ALL():SetAtlas("search-select"):up()
:CreateFontString():Key("text"):CENTER():SetFont(safeFontFile, 19, "OUTLINE")
:SetText("0.00"):SetTextColor(1,1,0):up()
:CreateTexture():Key("LeftFaction"):Size(22,22):SetPoint("RIGHT", U1CT.text, "LEFT", -5, 0):up()
:CreateTexture():Key("RightFaction"):Size(22,22):SetPoint("LEFT", U1CT.text, "RIGHT", 5, 0):up()
:CreateAnimationGroup():Key("Anim"):SetLooping("BOUNCE")
:CreateAnimation("Scale"):SetChildKey("bg"):SetDuration(0.2):SetScaleFrom(0.8, 1):SetScaleTo(1, 1):up()
:CreateAnimation("Alpha"):SetChildKey("bg"):SetDuration(0.2):SetFromAlpha(0.5):SetToAlpha(1):up()
:up():un()

U1CT.interval = TIMER_INTERVAL

local function ApplyFontSize(fontString, size)
    if not fontString then return end
    local font, _, flags = fontString:GetFont()
    if not font then
        local fontObject = fontString:GetFontObject()
        if fontObject then font, _, flags = fontObject:GetFont() end
    end
    if font then
        fontString:SetFont(font, size, flags)
    end
end

local function SetBannerTitlePoints(banner, enter)
    local offsetY = enter and 2 or -5
    if banner.Title then
        banner.Title:ClearAllPoints()
        banner.Title:SetPoint("CENTER", banner.BG1, "CENTER", 0, offsetY)
    end
    if banner.TitleFlash then
        banner.TitleFlash:ClearAllPoints()
        banner.TitleFlash:SetPoint("CENTER", banner.BG1, "CENTER", 0, offsetY)
    end
    if enter and banner.BonusLabel and banner.Title then
        banner.BonusLabel:ClearAllPoints()
        banner.BonusLabel:SetPoint("TOP", banner.Title, "BOTTOM", 0, 0)
    end
end

function U1CT_SetClassIcon()
    local show = Cfg("show_class_icon", true)
    local faction = playerFaction or "Alliance"
    local l, r, t, b = classCoords[1], classCoords[2], classCoords[3], classCoords[4]
    local bgTexture = FACTION_BACKGROUNDS[faction] or FACTION_BACKGROUNDS.Alliance
    local factionIcon = FACTION_ICONS[faction] or FACTION_ICONS.Alliance

    U1CT.LeftFaction:SetShown(show)
    U1CT.RightFaction:SetShown(show)
    if show then
        U1CT.LeftFaction:SetTexture(factionIcon)
        U1CT.RightFaction:SetTexture(factionIcon)
        U1CT.LeftFaction:SetTexCoord(0, 1, 0, 1)
        U1CT.RightFaction:SetTexCoord(0, 1, 0, 1)
        U1CT.LeftFaction:SetSize(22, 22)
        U1CT.RightFaction:SetSize(22, 22)
    end

    ForEachBanner(function(banner)
        if show then
            banner.BG1:SetTexture(bgTexture)
            banner.BG2:SetTexture(bgTexture)
            banner.BG1:SetSize(345, 80)
            banner.BG2:SetSize(345, 80)
            if banner.LeftFaction then
                banner.LeftFaction:SetTexture(CLASS_ICON_TEXTURE)
                banner.LeftFaction:SetTexCoord(l, r, t, b)
                banner.LeftFaction:SetWidth(banner.LeftFaction:GetHeight())
            end
            if banner.RightFaction then
                banner.RightFaction:SetTexture(CLASS_ICON_TEXTURE)
                banner.RightFaction:SetTexCoord(r, l, t, b)
                banner.RightFaction:SetWidth(banner.RightFaction:GetHeight())
            end
        else
            banner.BG1:SetAtlas(BANNER_BG_ATLAS, true)
            banner.BG2:SetAtlas(BANNER_BG_ATLAS, true)
        end
        if banner.LeftFaction then banner.LeftFaction:SetShown(show) end
        if banner.RightFaction then banner.RightFaction:SetShown(show) end
    end)
end
U1CT_SetClassIcon()
U1CT_SetFactionTexture = U1CT_SetClassIcon

function U1CT_ApplyStyle(enter)
    local banner = enter and EnterBanner or LeaveBanner
    if not banner then return end

    local prefix = enter and "enter_anim" or "leave_anim"
    local title = Cfg(prefix .. "/title", enter and TEXT_ENTER or TEXT_LEAVE) or ""
    local titleSize = Cfg(prefix .. (enter and "/title_font_size" or "/leave_font_size"), 22)

    if classColor then
        if banner.Title then banner.Title:SetTextColor(classColor.r, classColor.g, classColor.b) end
        if banner.TitleFlash then banner.TitleFlash:SetTextColor(classColor.r, classColor.g, classColor.b) end
    end
    if banner.Title then
        banner.Title:SetText(title)
        ApplyFontSize(banner.Title, titleSize)
    end
    if banner.TitleFlash then
        banner.TitleFlash:SetText(title)
        ApplyFontSize(banner.TitleFlash, titleSize)
    end

    if enter and banner.BonusLabel then
        local label = Cfg("enter_anim/label", TEXT_LABEL) or ""
        banner.BonusLabel:SetText(label)
        ApplyFontSize(banner.BonusLabel, Cfg("enter_anim/label_font_size", 14))
        if classColor then
            banner.BonusLabel:SetTextColor(classColor.r, classColor.g, classColor.b)
        end
    end

    SetBannerTitlePoints(banner, enter)
end

function U1CT_ApplyAnimTiming()
    local delay = Cfg("duration", 1.5)
    ForEachBanner(function(banner)
        local anim = banner.Anim
        if anim then
            for i = 1, #ANIM_DELAY_KEYS do
                local animation = anim[ANIM_DELAY_KEYS[i]]
                if animation then animation:SetStartDelay(delay) end
            end
        end
    end)
end

function U1CT_ApplyScale()
    U1CT:SetScale(Cfg("timer/timer_scale", 1))
end

-- lnui："启用计时器"开关是顶层配置项，路径为 timer；写成 timer/timer 会取不到值并回退为 true，导致关闭后依旧显示
function U1CT_UpdateVisibility()
    if not Cfg("timer", true) then
        U1CT:Hide()
        return
    end
    if U1CT.start or Cfg("timer/show_idle", true) then
        U1CT:Show()
    else
        U1CT:Hide()
    end
end

CoreUIMakeMovable(U1CT)

function U1CT_ApplyLockPosition(locked)
    if locked == nil then
        locked = Cfg("lock_position", false)
    end
    if locked then
        U1CT:SetMovable(false)
    else
        U1CT:SetMovable(true)
    end
end

local function FormatCombatTime(seconds)
    local minutes = floor(seconds / 60)
    if seconds >= 60 then
        if precision >= 0.1 then
            return format("%d:%04.1f", minutes, seconds % 60)
        end
        return format("%d:%05.2f", minutes, seconds % 60)
    end
    if precision >= 0.1 then
        return format("%.1f", seconds)
    end
    return format("%.2f", seconds)
end

local function FormatRecord(seconds)
    seconds = tonumber(seconds) or 0
    if seconds < 60 then
        return format("%.1f秒", seconds)
    end
    return format("%d分%04.1f秒", floor(seconds / 60), seconds % 60)
end

local function GetRecord(var)
    return tonumber(Cfg(var, 0)) or 0
end

local function SetRecord(var, value)
    if not U1ChangeCfg then return end
    local _, cfg = U1GetCfgValue(addon, var, true)
    if cfg then
        U1ChangeCfg(addon .. "/" .. var, value)
    end
end

function U1CT_SaveRecord(seconds)
    if not seconds or seconds <= 0 then return end
    seconds = floor(seconds * 10) / 10
    SetRecord("last_duration", seconds)
    if seconds > GetRecord("best_duration") then
        SetRecord("best_duration", seconds)
    end
end

-- lnui: 计时精度等选项位于 timer 分组内，路径必须带 "timer/" 前缀，否则永远取到默认值
function U1CT_ApplyPrecision()
    if (tonumber(Cfg("timer/timer_precision", 0.01)) or 0.01) >= 0.1 then
        precision = 0.1
        U1CT.interval = 0.1
    else
        precision = 0.01
        U1CT.interval = TIMER_INTERVAL
    end
    U1CT.lastText = nil
    if not U1CT.start then
        U1CT.text:SetText(FormatCombatTime(0))
    end
end

U1CT.onUpdate = function(self, elapsed)
    local interval = self.interval or TIMER_INTERVAL
    local acc = (self.acc or 0) + elapsed
    if acc < interval then
        self.acc = acc
        return
    end
    self.acc = acc - interval
    local text = FormatCombatTime(GetTime() - self.start)
    if text ~= self.lastText then
        self.lastText = text
        self.text:SetText(text)
    end
end

-- lnui：计时器关闭时不挂 OnUpdate，省掉不可见时每 0.04 秒的取时间与字符串格式化开销；战斗计时、记录和进出战斗提示不受影响
function U1CT_UpdateTimerScript()
    if U1CT.start and Cfg("timer", true) then
        U1CT:SetScript("OnUpdate", U1CT.onUpdate)
    else
        U1CT:SetScript("OnUpdate", nil)
    end
end

function U1CT_StartTimer(start)
    if start then
        U1CT.start = GetTime()
        U1CT.acc = 0
        U1CT.lastText = nil
        U1CT.text:SetTextColor(classColor.r, classColor.g, classColor.b)
        U1CT.text:SetText(FormatCombatTime(0))
        U1CT_UpdateTimerScript()
        if U1CT.Anim then U1CT.Anim:Play() end
    else
        U1CT.start = nil
        U1CT.acc = nil
        U1CT:SetScript("OnUpdate", nil)
        U1CT.text:SetTextColor(1, 1, 0)
        if U1CT.Anim then U1CT.Anim:Stop() end
    end
    U1CT_UpdateVisibility()
end

function U1CT_PlayBanner(enter)
    local banner = enter and EnterBanner or LeaveBanner
    if not banner then return end

    local other = enter and LeaveBanner or EnterBanner
    if other and other:IsShown() then other:Hide() end

    U1CT_ApplyStyle(enter)
    banner:Show()

    local anim = banner.Anim
    if anim then
        local reference = U1CT:IsVisible() and U1CT or banner
        local x, y = reference:GetCenter()
        local xb, yb = banner:GetCenter()
        if x and y and xb and yb then
            local xOffset, yOffset = (x - xb) * 0.8, (y - yb) * 0.8
            for i = 1, #TRANSLATION_KEYS do
                local translation = anim[TRANSLATION_KEYS[i]]
                if translation then translation:SetOffset(xOffset, yOffset) end
            end
        end
        anim:Stop()
        anim:Play()
    end
end

function U1CT_PlaySound(enter)
    if enter then
        local sound = Cfg("enter_sound/ogg")
        if type(sound) == "number" then
            PlaySound(sound)
        elseif sound then
            PlaySoundFile(sound)
        end
    else
        PlaySound(7963)
    end
end

U1CT_Enter = function(encounter)
    if encounter then U1CT.encounter = true end
    if U1CT.start then return end

    U1CT_StartTimer(true)

    if Cfg("enter_anim", true) then
        U1CT_PlayBanner(true)
    end

    if Cfg("enter_sound", true) then
        U1CT_PlaySound(true)
    end
end

function U1CT_IsSolo()
    return (GetNumGroupMembers() or 0) < 2
end

function U1CT_Leave(encounter)
    if encounter then U1CT.encounter = nil end
    if not U1CT.start then return end

    if U1CT.encounter and not U1CT_IsSolo() then
        return
    end

    U1CT.encounter = nil
    U1CT_SaveRecord(GetTime() - U1CT.start)
    U1CT_StartTimer(false)

    if Cfg("leave_anim", true) then
        U1CT_PlayBanner(false)
    end

    if Cfg("leave_sound", false) then
        U1CT_PlaySound(false)
    end
end

function U1CT_SyncCombatState()
    U1CT.encounter = nil
    RefreshPlayerInfo()
    U1CT_SetClassIcon()
    if UnitAffectingCombat("player") then
        if not U1CT.start then U1CT_StartTimer(true) end
    elseif U1CT.start then
        U1CT_StartTimer(false)
    end
end

U1CT:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" then
        U1CT_Enter(false)
    elseif event == "PLAYER_REGEN_ENABLED" then
        U1CT_Leave(false)
    elseif event == "ENCOUNTER_START" then
        U1CT_Enter(true)
    elseif event == "ENCOUNTER_END" then
        U1CT_Leave(true)
    elseif event == "PLAYER_ENTERING_WORLD" then
        U1CT_SyncCombatState()
    end
end)

U1CT.tooltipTitle = LOCALE_zhCN and "战斗计时" or "戰鬥計時"
U1CT.tooltipLines = LOCALE_zhCN and "战斗计时`进入/离开战斗提示`记录战斗持续时间`<右键点击>进行设置" or "戰鬥計時`進入/離開戰鬥提示`記錄戰鬥持續時間`<右鍵點擊>進行設置"

U1CT:SetScript("OnEnter", function(self)
    if InCombatLockdown() then return end
    local last = GetRecord("last_duration")
    local best = GetRecord("best_duration")
    local lines = { TEXT_TITLE, TEXT_TIP_ENTER_LEAVE, TEXT_TIP_RECORD }
    if last > 0 then
        lines[#lines + 1] = TEXT_TIP_LAST .. FormatRecord(last)
    end
    if best > 0 then
        lines[#lines + 1] = TEXT_TIP_BEST .. FormatRecord(best)
    end
    lines[#lines + 1] = TEXT_TIP_CONTEXT
    self.tooltipLines = lines
    CoreUIShowTooltip(self, "ANCHOR_BOTTOM")
end)

U1CT:SetScript("OnLeave", function(self)
    if GameTooltip:GetOwner() == self then
        GameTooltip:Hide()
    end
end)

U1CT:HookScript("OnMouseUp", function(self, button)
    if button == "RightButton" and not InCombatLockdown() and UUI and UUI.OpenToAddon then
        UUI.OpenToAddon("163UI_CombatTimer", true)
    end
end)

ForEachBanner(function(banner)
    local anim = banner.Anim
    if anim then
        pcall(anim.SetScript, anim, "OnFinished", function() banner:Hide() end)
    end
end)

local initFrame = CreateFrame("Frame")

local function InitAddon()
    if U1CT.inited then return end
    U1CT.inited = true

    RefreshPlayerInfo()
    U1CT_SetClassIcon()
    U1CT_ApplyLockPosition()
    U1CT_ApplyScale()
    U1CT_ApplyPrecision()
    U1CT_ApplyAnimTiming()
    U1CT_ApplyStyle(true)
    U1CT_ApplyStyle(false)

    -- lnui: 修复"关闭启用计时器后重载仍显示" — 加载完成时统一按 timer/show_idle 同步显隐
    U1CT_UpdateVisibility()
    if UnitAffectingCombat("player") then U1CT_StartTimer(true) end

    U1CT:RegisterEvent("PLAYER_REGEN_DISABLED")
    U1CT:RegisterEvent("PLAYER_REGEN_ENABLED")
    U1CT:RegisterEvent("ENCOUNTER_START")
    U1CT:RegisterEvent("ENCOUNTER_END")
    U1CT:RegisterEvent("PLAYER_ENTERING_WORLD")
end

initFrame:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    InitAddon()
end)
initFrame:RegisterEvent("PLAYER_LOGIN")

if IsLoggedIn() then
    InitAddon()
end
