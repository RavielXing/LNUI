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
-- lnui：进场/退场动画（滑入放大 → 回弹 → 停留后反向蓄力 → 滑出缩小淡出），横幅外观保持不变；滑入滑出方向现为竖直
local ANIM = {
    slideInDist    = 350,   -- 入场起点在屏幕左侧的距离
    nudgeDist      = -40,   -- 退场前向左蓄力的位移
    slideOutDist   = 480,   -- 退场向右滑出的位移
    inDuration     = 0.30,  -- 入场时长
    bounceDuration = 0.15,  -- 放大后回弹到原尺寸的时长
    holdDuration   = 1.5,   -- 停留时长（默认值，会被配置项 duration 覆盖）
    nudgeDuration  = 0.20,  -- 蓄力时长
    outDuration    = 0.50,  -- 退场时长
    flashDuration  = 0.15,  -- 光效闪一下的时长
    minScale       = 0.1,   -- 入场起始缩放 / 退场结束缩放
    maxScale       = 1.5,   -- 入场放大到的峰值
}
-- lnui：进出战斗横幅的整体缩放（0.8 = 原尺寸的 80%），动画里的缩放叠加在它之上，峰值与回弹都会同步缩小
local BANNER_SCALE = 0.8
-- lnui：横幅整体被缩小后，主标题（进入战斗/离开战斗）在配置字号的基础上再放大一点，保证缩小后依然醒目
local BANNER_FONT_BOOST = 1.3
-- lnui：职业图标原来贴在大字两侧、离中心很近，观感偏挤；改为贴住横幅左右两端，形成左右分列
-- inset = 图标到横幅左右边缘的内缩像素（0 为完全贴边，数值越大越往中间靠）
local CLASS_ICON_SIZE = 58
local CLASS_ICON_INSET = 30
local CLASS_ICON_Y = 5
local REST_ALPHA_KEYS = { "BG1", "Title", "BonusLabel", "LeftFaction", "RightFaction" }
local FLASH_KEYS = { "BG2", "TitleFlash", "Icon2", "Icon3", "Icon" }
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

local function NewTranslation(anim, order, offsetX, offsetY, duration, smoothing, delay)
    local animObj = anim:CreateAnimation("Translation")
    animObj:SetOffset(offsetX, offsetY)
    animObj:SetDuration(duration)
    animObj:SetOrder(order)
    if smoothing then animObj:SetSmoothing(smoothing) end
    if delay then animObj:SetStartDelay(delay) end

    return animObj
end

local function NewAlpha(anim, order, fromAlpha, toAlpha, duration)
    local animObj = anim:CreateAnimation("Alpha")
    animObj:SetFromAlpha(fromAlpha)
    animObj:SetToAlpha(toAlpha)
    animObj:SetDuration(duration)
    animObj:SetOrder(order)

    return animObj
end

local function NewScale(anim, order, fromScale, toScale, duration, smoothing)
    local animObj = anim:CreateAnimation("Scale")
    animObj:SetScaleFrom(fromScale, fromScale)
    animObj:SetScaleTo(toScale, toScale)
    animObj:SetOrigin("CENTER", 0, 0)
    animObj:SetDuration(duration)
    animObj:SetOrder(order)
    if smoothing then animObj:SetSmoothing(smoothing) end

    return animObj
end

-- lnui：光效类子元素（背景辉光、白色闪光、额外图标）只做一次快闪，不参与整体位移与缩放
local function BuildFlash(region, peakAlpha)
    if not region then return end
    local group = region:CreateAnimationGroup()
    local fadeIn = group:CreateAnimation("Alpha")
    fadeIn:SetOrder(1)
    fadeIn:SetFromAlpha(0)
    fadeIn:SetToAlpha(peakAlpha)
    fadeIn:SetDuration(ANIM.flashDuration)
    local fadeOut = group:CreateAnimation("Alpha")
    fadeOut:SetOrder(2)
    fadeOut:SetFromAlpha(peakAlpha)
    fadeOut:SetToAlpha(0)
    fadeOut:SetDuration(ANIM.flashDuration)
    region.flashAnim = group
end

-- lnui：axis="x" 左右滑动、"y" 上下滑动；dir=1 沿正向（右/上）退场，dir=-1 沿反向（左/下）退场
local function BuildBannerAnim(banner, dir, axis)
    dir = dir or 1
    local vertical = (axis == "y")
    banner:SetScale(BANNER_SCALE)
    -- lnui：静态初始化和光效动画只做一次；切换动画方向时只重建位移/缩放这一组
    if not banner.commonReady then
        banner.commonReady = true
        banner.baseAlpha = banner:GetAlpha()
        -- 常驻显示的元素固定为不透明，整体明暗交给横幅自身的 Alpha 动画处理
        for i = 1, #REST_ALPHA_KEYS do
            local region = banner[REST_ALPHA_KEYS[i]]
            if region then region:SetAlpha(1) end
        end

        BuildFlash(banner.BG2, 1)
        BuildFlash(banner.TitleFlash, 1)
        BuildFlash(banner.Icon2, 1)
        BuildFlash(banner.Icon3, 0.35)

        if banner.Icon then
            local iconGroup = banner.Icon:CreateAnimationGroup()
            local iconFade = iconGroup:CreateAnimation("Alpha")
            iconFade:SetOrder(1)
            iconFade:SetFromAlpha(0)
            iconFade:SetToAlpha(1)
            iconFade:SetDuration(ANIM.inDuration)
            banner.Icon.flashAnim = iconGroup
        end
    end

    local anim = banner:CreateAnimationGroup()
    banner.Anim = anim
    -- lnui：统一按轴生成位移，竖直时只改 Y、水平时只改 X
    local function Slide(order, distance, duration, smoothing, delay)
        local x, y = distance, 0
        if vertical then x, y = 0, distance end

        return NewTranslation(anim, order, x, y, duration, smoothing, delay)
    end

    -- 阶段零：先瞬移到起点一侧，此时完全透明所以看不到
    Slide(1, -ANIM.slideInDist * dir, 0.001)
    NewAlpha(anim, 1, 0, 0, 0.001)
    -- 阶段一：滑回中心 + 淡入 + 由小放大
    Slide(2, ANIM.slideInDist * dir, ANIM.inDuration, "IN")
    NewAlpha(anim, 2, 0, banner.baseAlpha, ANIM.inDuration)
    NewScale(anim, 2, ANIM.minScale, ANIM.maxScale, ANIM.inDuration, "IN")
    -- 阶段二：放大到峰值后回弹到原始大小
    NewScale(anim, 3, ANIM.maxScale, 1, ANIM.bounceDuration, "OUT")
    -- 阶段三：停留后向退场反方向蓄力
    anim.nudgeAnim = Slide(4, ANIM.nudgeDist * dir, ANIM.nudgeDuration, nil, ANIM.holdDuration)
    banner.nudgeAnim = anim.nudgeAnim
    -- 阶段四：反向滑出 + 淡出 + 缩小
    Slide(5, (-ANIM.nudgeDist + ANIM.slideOutDist) * dir, ANIM.outDuration)
    NewAlpha(anim, 5, banner.baseAlpha, 0, ANIM.outDuration)
    NewScale(anim, 5, 1, ANIM.minScale, ANIM.outDuration)
    anim:SetScript("OnFinished", function() banner:Hide() end)

    return anim
end

local function PlayFlash(banner)

    for i = 1, #FLASH_KEYS do
        local region = banner[FLASH_KEYS[i]]
        local group = region and region.flashAnim

        if group then
            group:Stop()
            group:Play()
        end
    end
end

local function PlayFlashStop(banner)

    for i = 1, #FLASH_KEYS do
        local region = banner[FLASH_KEYS[i]]
        local group = region and region.flashAnim
        if group then group:Stop() end
    end
end

-- lnui：动画方向 1=上下（默认）2=左右
-- 上下：进入战斗自上而下滑入、离开战斗自下而上滑入
-- 左右：进入战斗从左往右滑入、离开战斗从右往左滑入
local ANIM_DIRECTION = {
    vertical   = { enter = { -1, "y" }, leave = {  1, "y" } },
    horizontal = { enter = {  1, "x" }, leave = { -1, "x" } },
}
-- lnui：每个横幅的每个方向只建一次动画组，切换方向时直接复用，避免重复创建动画
local function SetupBannerAnim(banner, dir, axis)
    if not banner then return end
    banner.animCache = banner.animCache or {}
    local old = banner.Anim
    local key = axis .. dir
    local anim = banner.animCache[key]

    if not anim then
        anim = BuildBannerAnim(banner, dir, axis)
        banner.animCache[key] = anim
    end

    if old and old ~= anim then old:Stop() end
    banner:SetScale(BANNER_SCALE)
    banner.Anim = anim
    banner.nudgeAnim = anim.nudgeAnim
end

function U1CT_ApplyAnimDirection()
    local horizontal = (tonumber(Cfg("anim_direction", 1)) or 1) == 2
    local set = horizontal and ANIM_DIRECTION.horizontal or ANIM_DIRECTION.vertical
    SetupBannerAnim(EnterBanner, set.enter[1], set.enter[2])
    SetupBannerAnim(LeaveBanner, set.leave[1], set.leave[2])
    -- lnui：新建的动画组要重新套用"停留时间"，否则切到未播放过的方向时会退回默认值
    if U1CT_ApplyAnimTiming then U1CT_ApplyAnimTiming() end
end

U1CT_ApplyAnimDirection()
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

-- lnui：把职业图标重新锚到横幅背景（BG1）的左右两端，不再跟着文字宽度走
-- lnui：位置改成"横幅中心 + 绝对像素"的方式算出来，不再依赖 BG1 纹理的边界，
-- 这样 inset 每改一次就是一次纯数值位移，和图标大小一样是即时生效的
local BANNER_BG_HALF_WIDTH = 172.5   -- BG1 宽度 345 的一半
local function LayoutClassIcons(banner)
    if not banner then return end
    -- lnui：这两项在设置里挂在"显示职业图标"下面，路径必须带 show_class_icon/ 前缀
    local size = tonumber(Cfg("show_class_icon/class_icon_size", CLASS_ICON_SIZE)) or CLASS_ICON_SIZE
    local inset = tonumber(Cfg("show_class_icon/class_icon_inset", CLASS_ICON_INSET)) or CLASS_ICON_INSET
    local offset = BANNER_BG_HALF_WIDTH - inset - size / 2

    if offset < 0 then offset = 0 end

    local left, right = banner.LeftFaction, banner.RightFaction

    if left then
        left:ClearAllPoints()
        left:SetSize(size, size)
        left:SetPoint("CENTER", banner, "CENTER", -offset, CLASS_ICON_Y)
    end

    if right then
        right:ClearAllPoints()
        right:SetSize(size, size)
        right:SetPoint("CENTER", banner, "CENTER", offset, CLASS_ICON_Y)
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
            end

            if banner.RightFaction then
                banner.RightFaction:SetTexture(CLASS_ICON_TEXTURE)
                banner.RightFaction:SetTexCoord(r, l, t, b)
            end
        else
            banner.BG1:SetAtlas(BANNER_BG_ATLAS, true)
            banner.BG2:SetAtlas(BANNER_BG_ATLAS, true)
        end

        if banner.LeftFaction then banner.LeftFaction:SetShown(show) end
        if banner.RightFaction then banner.RightFaction:SetShown(show) end
        -- lnui：显隐/尺寸处理完再统一摆位置，保证每次刷新图标都贴在两端的同一位置
        LayoutClassIcons(banner)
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
    titleSize = titleSize * BANNER_FONT_BOOST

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
        local labelSize = Cfg("enter_anim/label_font_size", 14) * BANNER_FONT_BOOST
        ApplyFontSize(banner.BonusLabel, labelSize)

        if classColor then
            banner.BonusLabel:SetTextColor(classColor.r, classColor.g, classColor.b)
        end
    end

    SetBannerTitlePoints(banner, enter)
end

-- lnui："提示文字停留时间"现在是回弹后到开始退出之间的停留时长
function U1CT_ApplyAnimTiming()
    local hold = tonumber(Cfg("duration", ANIM.holdDuration)) or ANIM.holdDuration
    ForEachBanner(function(banner)
        if banner.nudgeAnim then banner.nudgeAnim:SetStartDelay(hold) end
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

    if other then
        if other:IsShown() then other:Hide() end
        if other.Anim then other.Anim:Stop() end
        PlayFlashStop(other)
    end

    U1CT_ApplyStyle(enter)
    -- lnui：每次播放前按当前配置重摆一次职业图标，改完设置直接重播就能看到位置变化
    LayoutClassIcons(banner)
    local anim = banner.Anim
    if anim then anim:Stop() end
    -- lnui：重播前先复位基础缩放，避免上一次动画被打断后残留中间尺寸
    banner:SetScale(BANNER_SCALE)
    banner:Show()
    PlayFlash(banner)
    if anim then anim:Play() end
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
