local _, Cell = ...
local ACC = {}
Cell.AuraContainerCore = ACC
local MIN_BUILD = 120100
ACC.WHITE = "Interface\\Buttons\\WHITE8X8"
local caps

local function Probe()
    local c = {
        build = select(4, GetBuildInfo()) or 0,
        auraContainer = false,
        addAuraGroup = false,
        addAuraSlot = false,
        groupLayout = false,
        maxFrameCount = false,
        flowAnchor = false,
        flowAxis = false,
        flowGrowth = false,
        dispelTexture = false,
        dispelText = false,
        filterStrings = type(AuraUtil) == "table" and type(AuraUtil.IsValidFilterString) == "function",
        shouldAurasBeSecret = type(C_Secrets) == "table" and type(C_Secrets.ShouldAurasBeSecret) == "function",
        numericFormatter = type(C_StringUtil) == "table"
            and type(C_StringUtil.CreateNumericRuleFormatter) == "function"
            and type(Enum) == "table" and type(Enum.NumericRuleFormatRounding) == "table",
    }
    if not Cell.isMidnight then return c end
    -- fix from MiliUI: 永恆（WoW Forever）的 build 是 1.60.1，但 AuraContainer 跟 12.1 一樣在；
    -- build 門檻只對正式服有意義
    if not Cell.isForever and c.build < MIN_BUILD then return c end
    if not c.filterStrings then return c end
    local ok, f = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    if not ok or not f then return c end
    c.auraContainer = true
    c.addAuraGroup = type(f.AddAuraGroup) == "function"
    c.addAuraSlot = type(f.AddAuraSlot) == "function"
    c.groupLayout = type(f.SetAuraGroupLayout) == "function"
    c.maxFrameCount = type(f.SetAuraGroupMaxFrameCount) == "function"
    c.flowAnchor = type(f.SetFlowLayoutAnchorPoint) == "function"
        and type(f.SetFlowLayoutMaximumLineSize) == "function"
    c.flowAxis = type(f.SetFlowLayoutAxis) == "function"
        and type(AnchorUtil) == "table" and type(AnchorUtil.FlowLayoutAxis) == "table"
    c.flowGrowth = type(f.SetFlowLayoutGrowthDirection) == "function"
        and type(AnchorUtil) == "table" and type(AnchorUtil.FlowDirection) == "table"
    pcall(f.Hide, f)

    return c
end

function ACC.GetCaps()

    if caps == nil then
        if InCombatLockdown() then return nil end
        local ok, c = pcall(Probe)
        caps = (ok and c) or {}
    end

    return caps
end

function ACC.IsSupported()
    local c = ACC.GetCaps()

    return (c and c.auraContainer and c.addAuraGroup) and true or false
end

function ACC.Failure()
    local c = ACC.GetCaps()
    if not c then return "戰鬥中無法偵測（AuraContainer 只能在非戰鬥時建立）" end
    if not Cell.isMidnight then return "非 Midnight 客戶端" end

    if not Cell.isForever and (c.build or 0) < MIN_BUILD then
        return ("需要 build %d 以上（目前 %d）"):format(MIN_BUILD, c.build or 0)
    end

    if not c.filterStrings then return "AuraUtil.IsValidFilterString 不存在" end
    if not c.auraContainer then return "CreateFrame(\"AuraContainer\", ...) 失敗 —— intrinsic 不存在" end
    if not c.addAuraGroup then return "AuraContainer:AddAuraGroup 不存在 —— group API 已改名或移除" end

    return nil
end
do
    local warm = CreateFrame("Frame")
    warm:RegisterEvent("PLAYER_LOGIN")
    warm:SetScript("OnEvent", function(self)

        if InCombatLockdown() then
            self:RegisterEvent("PLAYER_REGEN_ENABLED")

            return
        end

        self:UnregisterAllEvents()
        ACC.GetCaps()
    end)
end

--     print a unit, and in zh locales all three print 「秒」.
local formatterCache = {}

function ACC.DurationTimeFormat()
    local v = Cell.vars and Cell.vars.iconDurationTimeFormat

    if v == nil then
        local o = CellDB and CellDB["appearance"] and CellDB["appearance"]["auraIconOptions"]
        v = o and o["durationTimeFormat"]
    end

    return v == "minutes" and "minutes" or "mmss"
end

function ACC.GetDurationFormatter(showDuration, timeFormat)
    if showDuration == false or showDuration == nil then return false end
    local tf = (timeFormat == "minutes" or timeFormat == "mmss") and timeFormat or ACC.DurationTimeFormat()
    local mmss = tf == "mmss"
    local key = tostring(showDuration) .. "|" .. tf
    local cached = formatterCache[key]
    if cached ~= nil then return cached end
    formatterCache[key] = false
    local c = ACC.GetCaps()
    if not (c and c.numericFormatter) then return false end
    local hideAbove = type(showDuration) == "number" and showDuration or nil

    local function Build(tenths)
        local down = Enum.NumericRuleFormatRounding.Down
        local up = Enum.NumericRuleFormatRounding.Up
        local f = C_StringUtil.CreateNumericRuleFormatter()
        local base = 0

        if tenths then
            f:AddBreakpoint({ threshold = 0, step = 0.1, rounding = down, format = "%.1f" })
            base = 1
        end

        if not hideAbove or hideAbove > base then
            f:AddBreakpoint({ threshold = base, step = 1, rounding = down, min = 1, format = "%d" })
        end

        if mmss and (not hideAbove or hideAbove > 60) then
            f:AddBreakpoint({ threshold = 60, step = 1, rounding = down, format = "%d:%02d",
                              components = { { div = 60, step = 1, rounding = down },
                                             { mod = 60, step = 1, rounding = down } } })
        end

        local wholeAt = mmss and 121 or 91

        if not hideAbove or hideAbove > wholeAt then
            f:AddBreakpoint({ threshold = wholeAt, step = 60, rounding = up, format = "%dm",
                              components = { { div = 60 } } })
        end

        local hourAt = 5400.0001

        if not hideAbove or hideAbove > hourAt then
            f:AddBreakpoint({ threshold = hourAt, step = 3600, rounding = up, format = "%dh",
                              components = { { div = 3600 } } })
        end

        if hideAbove then
            f:AddBreakpoint({ threshold = hideAbove, step = 1, rounding = down, format = "" })
        end

        return f
    end

    local ok, fmt = pcall(Build, true)
    if not ok or not fmt then ok, fmt = pcall(Build, false) end
    if ok and fmt then formatterCache[key] = fmt end

    return formatterCache[key]
end

local ORIENTATIONS = {
    ["left-to-right"] = { point = "LEFT",   axis = "Horizontal", h = "Right", v = "Down" },
    ["right-to-left"] = { point = "RIGHT",  axis = "Horizontal", h = "Left",  v = "Down" },
    ["top-to-bottom"] = { point = "TOP",    axis = "Vertical",   h = "Right", v = "Down" },
    ["bottom-to-top"] = { point = "BOTTOM", axis = "Vertical",   h = "Right", v = "Up" },
}

function ACC.ApplyFlowLayout(container, opts)
    local o = ORIENTATIONS[opts.orientation or ""] or ORIENTATIONS["left-to-right"]
    local point, h, v = o.point, o.h, o.v
    local anchor = opts.anchor

    if type(anchor) == "string" then
        if o.axis == "Horizontal" then
            local bottom = anchor:find("^BOTTOM") ~= nil
            v = bottom and "Up" or "Down"
            point = (bottom and "BOTTOM" or "TOP") .. o.point
        else
            local right = anchor:find("RIGHT$") ~= nil
            h = right and "Left" or "Right"
            point = o.point .. (right and "RIGHT" or "LEFT")
        end
    end

    local num = opts.num or 3

    if type(opts.numPerLine) == "number" and opts.numPerLine >= 1 and opts.numPerLine < num then
        num = opts.numPerLine
    end

    local spacing = opts.spacing or 0
    local main = (o.axis == "Vertical") and (opts.height or opts.width or 20) or (opts.width or 20)
    local budget = num * main + math.max(0, num - 1) * spacing + main * 0.5
    local FD = AnchorUtil and AnchorUtil.FlowDirection
    local AX = AnchorUtil and AnchorUtil.FlowLayoutAxis
    local dbg = { orientation = opts.orientation, anchor = anchor, point = point, budget = budget }

    local function try(name, present, fn)
        if not present then dbg[name] = "no-api"; return end
        local ok, err = pcall(fn)
        dbg[name] = ok and "ok" or ("ERR:" .. tostring(err))
    end

    try("axis",   AX and container.SetFlowLayoutAxis,            function() container:SetFlowLayoutAxis(AX[o.axis]) end)
    try("growth", FD and container.SetFlowLayoutGrowthDirection, function() container:SetFlowLayoutGrowthDirection(FD[h], FD[v]) end)
    try("anchor", container.SetFlowLayoutAnchorPoint,            function() container:SetFlowLayoutAnchorPoint(point) end)
    try("maxline",container.SetFlowLayoutMaximumLineSize,        function() container:SetFlowLayoutMaximumLineSize(budget) end)
    container._acFlowDbg = dbg

    return point
end

-- 減益類型顏色 panel -- so every container matches the rest of Cell.
local DISPEL_NAMES = { "Magic", "Curse", "Disease", "Poison", "Bleed" }
ACC.DISPEL_NAMES = DISPEL_NAMES
ACC.ALL_DISPEL_TYPES = { Magic = true, Curse = true, Disease = true, Poison = true, Bleed = true }
-- "debuff". Comes from Cell's own palette ("none" in the 減益類型顏色 panel, default
local noDispel = { 0.8, 0, 0, 1 }

function ACC.GetNoDispelColor()
    local c = CellDB and CellDB["debuffTypeColor"] and CellDB["debuffTypeColor"]["none"]

    if type(c) == "table" and type(c.r) == "number" then
        noDispel[1], noDispel[2], noDispel[3] = c.r, c.g or 0, c.b or 0
    end

    return noDispel
end

function ACC.GetDispelColorMap()
    if not CreateColor then return nil end
    local src = CellDB and CellDB["debuffTypeColor"]
    if not src then return nil end
    local map

    for _, name in ipairs(DISPEL_NAMES) do
        local c = src[name]

        if type(c) == "table" and c.r then
            map = map or {}
            map[name] = CreateColor(c.r, c.g or 0, c.b or 0, 1)
        end
    end

    return map
end

local function AddDispelTexture(button, texture, opts)

    if button.AddDispelTypeTexture then
        if not button._dispelCleared then
            button._dispelCleared = true
            if button.ClearDispelTypeTextures then pcall(button.ClearDispelTypeTextures, button) end
        end

        return pcall(button.AddDispelTypeTexture, button, texture, opts)
    end

    return false
end

function ACC.BindDispelTexture(button, texture, styleName)
    if not button.AddDispelTypeTexture then return end
    local E = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    local opts = { showWhenHarmful = true, showWhenHelpful = false }

    if styleName == "Icon" then
        opts.style = (E and E.Icon) or 2
    else
        opts.style = (E and E.PreserveAsset) or 3
        opts.showIcon = false
        opts.customDispelColorMap = ACC.GetDispelColorMap()
    end

    AddDispelTexture(button, texture, opts)
end

function ACC.GetMyDispelTypes()
    local I = Cell.iFuncs
    if not (I and I.CanDispel) then return nil end
    local t

    for _, name in ipairs(DISPEL_NAMES) do
        if I.CanDispel(name) then
            t = t or {}
            t[name] = true
        end
    end

    return t
end

function ACC.BindDispelText(button, fontString)
    local opts = { showWhenHarmful = true, showWhenHelpful = false }

    if button.SetDispelTypeText then
        pcall(button.SetDispelTypeText, button, fontString, opts)
    elseif button.SetAuraSymbol then
        pcall(button.SetAuraSymbol, button, fontString, opts)
    end
end

-- BOSS BADGE  (Important Debuffs: 首領技能驚嘆號)
local BADGE_FILL = { 1, 0.82, 0 }
local BADGE_INK  = { 0, 0, 0 }
local GLYPH = { inset = {1, 1}, edge = {1, 1}, w = {2, 2}, h = {6, 4}, gap = {1, 1} }

function ACC.StyleBossBadge(host, anchorTo, iconSize, scaleRef)
    local b = host.cellBossBadge

    if not b then
        b = {
            barEdge = host:CreateTexture(nil, "ARTWORK", nil, 1),
            dotEdge = host:CreateTexture(nil, "ARTWORK", nil, 1),
            bar     = host:CreateTexture(nil, "ARTWORK", nil, 2),
            dot     = host:CreateTexture(nil, "ARTWORK", nil, 2),
        }
        b.barEdge:SetColorTexture(BADGE_INK[1], BADGE_INK[2], BADGE_INK[3], 1)
        b.dotEdge:SetColorTexture(BADGE_INK[1], BADGE_INK[2], BADGE_INK[3], 1)
        b.bar:SetColorTexture(BADGE_FILL[1], BADGE_FILL[2], BADGE_FILL[3], 1)
        b.dot:SetColorTexture(BADGE_FILL[1], BADGE_FILL[2], BADGE_FILL[3], 1)
        host.cellBossBadge = b
    end

    local scale = (scaleRef and scaleRef:GetEffectiveScale()) or 1
    local px = PixelUtil.GetPixelToUIUnitFactor() / scale
    local k = ((iconSize or 22) / px) / 22

    local function P(part) return math.max(part[2], math.floor(part[1] * k + 0.5)) * px end
    local inset, edge, w, h, gap = P(GLYPH.inset), P(GLYPH.edge), P(GLYPH.w), P(GLYPH.h), P(GLYPH.gap)
    b.barEdge:ClearAllPoints()
    b.barEdge:SetPoint("TOPLEFT", anchorTo, "TOPLEFT", inset, -inset)
    b.barEdge:SetSize(w + 2 * edge, h + 2 * edge)
    b.bar:ClearAllPoints()
    b.bar:SetPoint("TOPLEFT", b.barEdge, "TOPLEFT", edge, -edge)
    b.bar:SetSize(w, h)
    b.dotEdge:ClearAllPoints()
    b.dotEdge:SetPoint("TOPLEFT", b.barEdge, "TOPLEFT", 0, -(h + gap))
    b.dotEdge:SetSize(w + 2 * edge, w + 2 * edge)
    b.dot:ClearAllPoints()
    b.dot:SetPoint("TOPLEFT", b.dotEdge, "TOPLEFT", edge, -edge)
    b.dot:SetSize(w, w)
end

function ACC.SetBossBadgeShown(host, shown)
    local b = host and host.cellBossBadge
    if not b then return end
    for _, tex in pairs(b) do tex:SetShown(shown) end
end

-- DISPEL BADGE  (Important Debuffs: 可驅散加號)
local PLUS = { inset = {1, 1}, edge = {1, 1}, arm = {6, 4}, thick = {2, 2} }

local function EvenPx(part, k)
    return math.max(part[2], 2 * math.floor(part[1] * k / 2 + 0.5))
end

function ACC.StyleDispelBadge(host, anchorTo, iconSize, scaleRef)
    local b = host.cellDispelBadge

    if not b then
        b = {
            hEdge = host:CreateTexture(nil, "ARTWORK", nil, 1),
            vEdge = host:CreateTexture(nil, "ARTWORK", nil, 1),
            h     = host:CreateTexture(nil, "ARTWORK", nil, 2),
            v     = host:CreateTexture(nil, "ARTWORK", nil, 2),
        }

        for _, tex in pairs(b) do
            tex:SetColorTexture(1, 1, 1, 1)
            tex:Hide()
        end

        b.hEdge:SetVertexColor(BADGE_INK[1], BADGE_INK[2], BADGE_INK[3], 1)
        b.vEdge:SetVertexColor(BADGE_INK[1], BADGE_INK[2], BADGE_INK[3], 1)
        host.cellDispelBadge = b
    end

    local scale = (scaleRef and scaleRef:GetEffectiveScale()) or 1
    local px = PixelUtil.GetPixelToUIUnitFactor() / scale
    local k = ((iconSize or 22) / px) / 22
    local inset = math.max(PLUS.inset[2], math.floor(PLUS.inset[1] * k + 0.5))
    local edge = math.max(PLUS.edge[2], math.floor(PLUS.edge[1] * k + 0.5))
    local arm, thick = EvenPx(PLUS.arm, k), EvenPx(PLUS.thick, k)
    if thick >= arm then arm = thick + 2 end
    local c = (inset + edge + arm / 2) * px

    local function Place(tex, w, h)
        tex:ClearAllPoints()
        tex:SetPoint("CENTER", anchorTo, "TOPRIGHT", -c, -c)
        tex:SetSize(w * px, h * px)
    end

    Place(b.hEdge, arm + 2 * edge, thick + 2 * edge)
    Place(b.vEdge, thick + 2 * edge, arm + 2 * edge)
    Place(b.h, arm, thick)
    Place(b.v, thick, arm)
end

function ACC.SetDispelBadgeShown(host, shown)
    local b = host and host.cellDispelBadge
    if not b then return end
    for _, tex in pairs(b) do tex:SetShown(shown) end
end

function ACC.BindDispelBadge(button, host, dispelTypes)
    local b = host and host.cellDispelBadge
    if not (b and button.AddDispelTypeTexture and CreateColor) then return false end
    local E = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    local clear = CreateColor(1, 1, 1, 0)
    local ink = CreateColor(BADGE_INK[1], BADGE_INK[2], BADGE_INK[3], 1)
    local white = CreateColor(1, 1, 1, 1)
    local inkMap, whiteMap = {}, {}

    for _, name in ipairs(DISPEL_NAMES) do
        local mine = dispelTypes and dispelTypes[name]
        inkMap[name] = mine and ink or clear
        whiteMap[name] = mine and white or clear
    end

    local function Opts(map)
        return { style = (E and E.PreserveAsset) or 3, showIcon = false,
                 showWhenHarmful = true, showWhenHelpful = false, customDispelColorMap = map }
    end

    local ok = true

    for _, key in ipairs({ "hEdge", "vEdge" }) do
        if not AddDispelTexture(button, b[key], Opts(inkMap)) then ok = false end
    end

    for _, key in ipairs({ "h", "v" }) do
        if not AddDispelTexture(button, b[key], Opts(whiteMap)) then ok = false end
    end

    return ok
end

function ACC.ApplyFont(fs, anchorTo, f, forceCenter)
    if not (fs and f) then return end
    local SetFont = Cell.iFuncs and Cell.iFuncs.SetFont
    if not SetFont then return end

    if forceCenter then
        SetFont(fs, anchorTo, f[1], f[2], f[3], f[4], "CENTER", 0, 0, f[8])
    else
        SetFont(fs, anchorTo, f[1], f[2], f[3], f[4], f[5] or "BOTTOMRIGHT", f[6] or 0, f[7] or 0, f[8])
    end
end

return ACC
