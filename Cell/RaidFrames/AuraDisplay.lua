local _, Cell = ...

local AD = {}
Cell.AuraDisplay = AD

local ACC = Cell.AuraContainerCore
local F = Cell.funcs

-- 除錯指令（/cell aura …）的輸出出口：進除錯主控台的視窗，不印聊天框。主控台那支檔案
-- 萬一沒載入才退回聊天框，免得指令看起來沒反應。
function AD.Say(...)
    if F.LogCommand then F.LogCommand("aura", ...) else print("|cff33ff99[Cell 光環]|r", ...) end
end
local I = Cell.iFuncs

local pcall, ipairs, pairs, next, tinsert = pcall, ipairs, pairs, next, tinsert
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local issecretvalue = issecretvalue or function() return false end

local function SameUnit(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then return false end
    if a == b then return true end
    local ok, same = pcall(UnitIsUnit, a, b)
    if not ok or issecretvalue(same) then return nil end
    return same == true
end

-- 容器時間線  ->  /cell aura inspect 印出來
-- 卡住的光環很少見，而且 /reload 就清掉了，所以平常就記，發作時才有前因可看。
-- 只記容器自己的生命週期：建置、換單位、顯示／隱藏、身分閘、重讀（彈跳）。
-- 不記 UNIT_AURA —— 量太大，光環內容在秘密視窗裡也讀不到；容器的增量更新本來就會處理
-- 移除，會卡幾乎都是「該重讀的時候沒重讀」，那正是這條線記的東西。
-- 參數一律先 tostring，再擋秘密值：格式化秘密值會直接報錯。
local TRACE_MAX = 30
local function TraceArg(v)
    if issecretvalue(v) then return "(秘密)" end
    return tostring(v)
end
local function Trace(h, fmt, ...)
    if not h then return end
    local n = select("#", ...)
    local args = { ... }
    for i = 1, n do args[i] = TraceArg(args[i]) end
    local ok, text = pcall(string.format, fmt, unpack(args, 1, n))
    local log = h._trace
    if not log then log = {}; h._trace = log; h._traceHead = 0 end
    h._traceHead = h._traceHead % TRACE_MAX + 1
    log[h._traceHead] = date("%H:%M:%S") .. (InCombatLockdown() and " [戰]" or "") .. " " .. (ok and text or fmt)
end

local EFFECT_PER_SPELL_CAP = { default = 8, bars = 10, listOrder = 10 }

local TOKEN_CC   = "CROWD_CONTROL"
local TOKEN_DISP = "RAID_PLAYER_DISPELLABLE"

function AD.IsSupported()
    return ACC.IsSupported()
end

local ALL_DISPEL_TYPES = ACC.ALL_DISPEL_TYPES

AD.rejectedFilters = {}
local function ValidFilter(f)
    if AuraUtil.IsValidFilterString(f) then return true end
    AD.rejectedFilters[f] = (AD.rejectedFilters[f] or 0) + 1
    return false
end

AD.stats = {builds = 0, discards = 0, repoints = 0, parks = 0, reuses = 0,
    settles = 0, settleBounced = 0, settleSkipped = 0,
    deferWhy = {}, flushLast = 0, flushPeak = 0,
    lazyAdds = 0, lazyCombatOK = 0, lazyCombatFail = 0,
    prewarmHandles = 0, prewarmMs = 0, prewarmSweeps = 0}

local function BuildRecordsRaw(opts)
    opts = opts or {}

    if opts.mode == "dispel" or opts.mode == "overlay" then
        local rec
        if opts.dispelByMe then
            rec = { key = "dispel", filter = "HARMFUL|" .. TOKEN_DISP }
        else
            rec = { key = "dispel", filter = "HARMFUL",
                    candidateFilters = { includeDispelTypes = opts.dispelTypes or ALL_DISPEL_TYPES } }
        end
        if ValidFilter(rec.filter) then return { rec } end
        return {}
    end

    if opts.mode == "debuff" then
        local base = "HARMFUL"
        if opts.dispelByMe then base = base .. "|" .. TOKEN_DISP end

        local neg = ""
        local ex = opts.excludeImportant
        if type(ex) == "table" then
            if ex.crowdControl then neg = neg .. "|!" .. TOKEN_CC end
            if ex.raid then neg = neg .. "|!RAID" end
            if ex.dispellable and not opts.dispelByMe then neg = neg .. "|!" .. TOKEN_DISP end
        end

        local f
        if ValidFilter(base .. neg) then
            f = base .. neg
        elseif ValidFilter(base) then
            f = base
        elseif ValidFilter("HARMFUL") then
            f = "HARMFUL"
        else
            return {}
        end

        local cf
        local function need() cf = cf or {}; return cf end
        if type(ex) == "table" then
            if ex.bossRole then need().isBossOrRoleAura = false end
            if ex.priority then need().isPriorityAura = false end
        end
        if type(opts.excludeSpellIDs) == "table" and next(opts.excludeSpellIDs) then
            need().excludeSpellIDs = opts.excludeSpellIDs
        end
        if type(opts.excludeDispelTypes) == "table" and next(opts.excludeDispelTypes) then
            need().excludeDispelTypes = opts.excludeDispelTypes
        end
        if type(opts.maxDuration) == "number" and opts.maxDuration > 0 then
            need().maxDuration = opts.maxDuration
        end
        return { { key = "debuff", filter = f, candidateFilters = cf } }
    end

    if opts.mode == "buff" then
        local ids = opts.spellIDs
        if type(ids) ~= "table" or next(ids) == nil then return {} end
        -- to 其他人 still showed the player's own HoTs.
        local f = (opts.castBy == "me" and "HELPFUL|PLAYER")
            or (opts.castBy == "others" and "HELPFUL|!PLAYER")
            or "HELPFUL"
        if not ValidFilter(f) then
            f = "HELPFUL"
            if not ValidFilter(f) then return {} end
        end
        -- fix from MiliUI: icons with listOrder on (照法術清單排序) are the same shape without
        local spellOrder = type(opts.spellOrder) == "table" and opts.spellOrder or nil
        local perSpell = opts.effectSpellColors
        if type(perSpell) ~= "table" and spellOrder then
            perSpell = {}
            for _, id in ipairs(spellOrder) do perSpell[id] = false end
        end
        if type(perSpell) == "table" then
            local recs, seen = {}, {}
            local function add(id)
                if type(id) == "number" and ids[id] and not seen[id] then
                    seen[id] = true
                    local include = F.ExpandAuraIDs({ [id] = true })
                    for auraID in pairs(include) do
                        if auraID ~= id then
                            if perSpell[auraID] ~= nil or seen[auraID] then
                                include[auraID] = nil
                            else
                                seen[auraID] = true
                            end
                        end
                    end
                    recs[#recs + 1] = {
                        key = "eff" .. id, filter = f,
                        candidateFilters = { includeSpellIDs = include },
                        effColor = perSpell[id] or nil,
                    }
                end
            end
            local order = spellOrder or opts.effectSpellOrder
            if type(order) == "table" then
                for _, id in ipairs(order) do add(id) end
            else
                local listed = {}
                for id in pairs(perSpell) do listed[#listed + 1] = id end
                table.sort(listed)
                for _, id in ipairs(listed) do add(id) end
                for id in pairs(ids) do add(id) end
                table.sort(recs, function(a, b) return a.key < b.key end)
            end
            local cap = spellOrder and EFFECT_PER_SPELL_CAP.listOrder
                or EFFECT_PER_SPELL_CAP[opts.customStyle] or EFFECT_PER_SPELL_CAP.default
            if #recs > 0 and #recs <= cap then
                return recs
            end
        end
        local main = { key = "buff", filter = f, candidateFilters = { includeSpellIDs = ids } }
        local rb = opts.effectBands
        if type(rb) == "table" and (opts.customStyle == "rect" or opts.customStyle == "block"
            or opts.customStyle == "bar") then
            local function listKey(list)
                local parts = {}
                for i, b in ipairs(list) do
                    local c = b.color
                    parts[i] = string.format("%s=%.3f,%.3f,%.3f,%.3f", tostring(b.thr), tonumber(c[1]) or 1,
                        tonumber(c[2]) or 1, tonumber(c[3]) or 1, tonumber(c[4]) or 1)
                end
                return table.concat(parts, ";")
            end
            local recs = { main }
            for _, kind in ipairs({ "pct", "sec" }) do
                local list = rb[kind]
                if type(list) == "table" and #list > 0 then
                    recs[#recs + 1] = {
                        key = "band_" .. kind .. ":" .. listKey(list), filter = f,
                        candidateFilters = { includeSpellIDs = ids },
                        band = { kind = kind, list = list },
                    }
                end
            end
            return recs
        end
        return { main }
    end

    local function on(k) local v = opts[k]; return v == nil or v end

    local bossRole = on("filterBossRole")
    local priority = on("filterPriority")
    local cc   = on("filterCrowdControl")
    local raid = on("filterRaid")
    local disp = on("filterDispellable")
    local short = opts.filterShort == true

    local limit = opts.importantMaxDuration
    if type(limit) ~= "number" or limit <= 0 then limit = nil end

    local records = {}

    if short then
        local secs = tonumber(opts.shortSeconds) or 8
        records[#records + 1] = {
            key = "short",
            filter = "HARMFUL|!" .. TOKEN_CC .. "|!RAID|!" .. TOKEN_DISP,
            candidateFilters = {
                isBossOrRoleAura = false, isPriorityAura = false,
                isFromPlayerOrPlayerPet = false, maxDuration = secs,
            },
        }
    end

    local importantFlag
    if bossRole then
        importantFlag = "isBossOrRoleAura"
        records[#records + 1] = {
            key = "bossrole", filter = "HARMFUL",
            candidateFilters = { isBossOrRoleAura = true, maxDuration = limit },
            -- 首領技能驚嘆號: every icon this group creates wears the corner badge. The group
            badge = opts.bossBadge == true or nil,
        }
    end

    local priorityDeclared = false
    if priority then
        priorityDeclared = true
        local cf = { isPriorityAura = true, maxDuration = limit }
        if importantFlag then cf[importantFlag] = false end
        records[#records + 1] = { key = "priority", filter = "HARMFUL", candidateFilters = cf }
    end

    local function notImportant(extra)
        extra = extra or {}
        if importantFlag then extra[importantFlag] = false end
        if priorityDeclared then extra.isPriorityAura = false end
        return extra
    end

    if cc then
        records[#records + 1] = {
            key = "cc", filter = "HARMFUL|" .. TOKEN_CC,
            candidateFilters = notImportant(),
        }
    end
    if raid then
        local f = "HARMFUL|RAID" .. (cc and ("|!" .. TOKEN_CC) or "")
        records[#records + 1] = { key = "raid", filter = f, candidateFilters = notImportant() }
    end
    if disp then
        local f = "HARMFUL|" .. TOKEN_DISP
            .. (cc and ("|!" .. TOKEN_CC) or "")
            .. (raid and "|!RAID" or "")
        records[#records + 1] = { key = "dispel", filter = f, candidateFilters = notImportant() }
    end

    local out = {}
    for _, rec in ipairs(records) do
        if ValidFilter(rec.filter) then
            out[#out + 1] = rec
        end
    end
    return out
end

local filterCanonCache = {}

local function CanonFilter(f)
    if type(f) ~= "string" or f == "" then return f end
    local cached = filterCanonCache[f]
    if cached then return cached end

    local base, rest = nil, {}
    for token in f:gmatch("[^|]+") do
        if token == "HELPFUL" or token == "HARMFUL" then
            base = token
        else
            rest[#rest + 1] = token
        end
    end
    table.sort(rest, function(a, b)
        local ka = a:sub(1, 1) == "!" and (a:sub(2) .. "!") or a
        local kb = b:sub(1, 1) == "!" and (b:sub(2) .. "!") or b
        return ka < kb
    end)

    local out
    if base and #rest > 0 then
        out = base .. "|" .. table.concat(rest, "|")
    elseif base then
        out = base
    else
        out = table.concat(rest, "|")
    end
    filterCanonCache[f] = out
    return out
end
AD.CanonFilter = CanonFilter

local function BuildRecords(opts)
    local records = BuildRecordsRaw(opts)
    for i = 1, #records do
        records[i].filter = CanonFilter(records[i].filter)
    end
    return records
end
AD.BuildRecords = BuildRecords

local GATE_FAIL_CLOSED = true

local function RecordVulnerableToIdentityGate(rec)
    local f = rec.filter
    if type(f) ~= "string" or not f:find("HELPFUL", 1, true) then return false end
    local cf = rec.candidateFilters
    return (cf and (cf.includeSpellIDs or cf.excludeSpellIDs)) and true or false
end

local function RecordUsesCandidateFilters(rec)
    local cf = rec.candidateFilters
    return (type(cf) == "table" and next(cf) ~= nil) and true or false
end

local function RecordSourceRelative(rec)
    local f = rec.filter
    if type(f) == "string" then
        for token in f:gmatch("[^|%s]+") do
            if (token:gsub("^!", "")) == "PLAYER" then return true end
        end
    end
    local cf = rec.candidateFilters
    return (cf and cf.isFromPlayerOrPlayerPet ~= nil) and true or false
end

local ApplyFont = ACC.ApplyFont
local BindDispelTexture = ACC.BindDispelTexture

-- cfg.borderColor overrides the last two (custom indicators with their own 顏色 setting),
-- cfg.fixedRing (the per-indicator 邊框顏色 = custom) overrides the first one as well: the

local BUFF_GREEN  = { 0, 0.55, 0.15, 1 }
local SPENT_COLOR = { 0, 0, 0, 1 }

local EFFECT_SLOT_STYLES = {
    color   = true,
    border  = true,
    rect    = true,
    texture = true,
    bar     = true,
    -- NOT here: bars (進度條組). It draws the same bar per aura, but as a FLOW of one-row
}
AD.EFFECT_SLOT_STYLES = EFFECT_SLOT_STYLES

local function IsSlotMode(cfg)
    if not cfg then return false end
    return cfg.mode == "overlay" or cfg.customStyle == "block"
        or (cfg.customStyle ~= nil and EFFECT_SLOT_STYLES[cfg.customStyle] == true)
end
AD.IsSlotMode = IsSlotMode

local function BuildCountdownColorCurve(base, thresholds)
    if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor) then return nil end
    if not thresholds or #thresholds == 0 then return nil end
    table.sort(thresholds, function(a, b) return a.sec < b.sec end)
    local ok, curve = pcall(C_CurveUtil.CreateColorCurve)
    if not ok or not curve then return nil end
    local function col(c) return CreateColor(c[1], c[2] or 1, c[3] or 1, c[4] or 1) end
    local baseC = (type(base) == "table" and type(base[1]) == "number") and col(base) or CreateColor(1, 1, 1, 1)
    local added = pcall(function()
        local prev = 0
        for _, th in ipairs(thresholds) do
            local c = col(th.color)
            curve:AddPoint(prev, c)
            curve:AddPoint(th.sec, c)
            prev = th.sec + 0.01
        end
        curve:AddPoint(prev, baseC)
        curve:AddPoint(prev + 86400, baseC)
    end)
    if not added then return nil end
    return curve
end

local function BuildDurColorOpt(cfg, baseOverride)
    if not (Enum and Enum.DurationTextBindingProperty) then return nil end
    local dc = cfg.durationColors
    if type(dc) ~= "table" or type(dc.thresholds) ~= "table" or #dc.thresholds == 0 then return nil end
    local curve = BuildCountdownColorCurve(baseOverride or dc.base, dc.thresholds)
    if not curve then return nil end
    return { curve = curve, property = Enum.DurationTextBindingProperty.RemainingDuration }
end

local function BindDurStack(button, cfg, base, durColorOpt, keepAnchor)
    if not button.dfDur then
        button.dfDurHolder = CreateFrame("Frame", nil, button)
        button.dfDurHolder:SetAllPoints(button)
        button.dfDur = button.dfDurHolder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
        button.dfDur:SetPoint("CENTER")
    end
    button.dfDurHolder:SetFrameLevel(base + 6)
    ApplyFont(button.dfDur, button.dfDurHolder, cfg.durationFont, not keepAnchor)

    if not button.dfStack then
        button.dfStackHolder = CreateFrame("Frame", nil, button)
        button.dfStackHolder:SetAllPoints(button)
        button.dfStack = button.dfStackHolder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
        button.dfStack:SetPoint("BOTTOMRIGHT", 2, -1)
    end
    button.dfStackHolder:SetFrameLevel(base + 7)
    ApplyFont(button.dfStack, button.dfStackHolder, cfg.stackFont)

    if button.dfStack and button.SetApplicationCount and not button._boundStack
        and cfg.showStack ~= false then
        button:SetApplicationCount(button.dfStack, {})
        button._boundStack = true
    end
    if button.dfDur and button.SetDurationText and not button._boundDur then
        local fmt = ACC.GetDurationFormatter(cfg.showDuration)
        if fmt then
            local opts = { textFormatter = fmt }
            if durColorOpt then opts.textColor = durColorOpt end
            if not pcall(button.SetDurationText, button, button.dfDur, opts) then
                pcall(button.SetDurationText, button, button.dfDur, { textFormatter = fmt })
            end
            button._boundDur = true
        end
    end
end

local function ColorOr(c, fr, fg, fb, fa)
    if type(c) == "table" and type(c[1]) == "number" then
        return c[1], c[2] or 0, c[3] or 0, c[4] or 1
    end
    return fr, fg, fb, fa
end

local function EffectColorFor(handle, cfg)
    local colors = cfg.effectColors
    local kind = type(colors) == "table" and colors[1] or "solid"
    if kind == "class-color" then
        return ColorOr(handle._effClassColor, 0.5, 0.5, 0.5, 1)
    end
    if kind == "change-over-time" then
        return ColorOr(colors[4], 0, 1, 0, 1)
    end
    return ColorOr(colors and colors[2], 0, 1, 0, 1)
end

local function BuildEffectColor(handle, button, cfg)
    local holder = button.dfEffHolder
    if not holder then
        holder = CreateFrame("Frame", nil, button)
        holder:SetAllPoints(button)
        button.dfEffHolder = holder
        button.dfEffTex = holder:CreateTexture(nil, "ARTWORK")
        button.dfEffTex:SetAllPoints(holder)
        button.dfEffGrad = holder:CreateTexture(nil, "ARTWORK")
        button.dfEffGrad:SetAllPoints(holder)
    end

    local colors = cfg.effectColors
    local kind = type(colors) == "table" and colors[1] or "solid"
    local tex, grad = button.dfEffTex, button.dfEffGrad

    if kind == "gradient-vertical" or kind == "gradient-horizontal" then
        tex:Hide()
        grad:SetTexture(Cell.vars.whiteTexture)
        local r1, g1, b1, a1 = ColorOr(colors[2], 0, 1, 0, 1)
        local r2, g2, b2, a2 = ColorOr(colors[3], 0, 1, 0, 0)
        grad:SetGradient(kind == "gradient-vertical" and "VERTICAL" or "HORIZONTAL",
            CreateColor(r1, g1, b1, a1), CreateColor(r2, g2, b2, a2))
        grad:Show()
    else
        grad:Hide()
        tex:SetTexture(Cell.vars.texture)
        local r, g, b, a = EffectColorFor(handle, cfg)
        tex:SetVertexColor(r, g, b, a)
        tex:Show()
    end
end

local function BuildEffectBorder(handle, button, cfg)
    local thickness = cfg.effectThickness or 2
    local holder = button.dfEffHolder
    if not holder then
        holder = CreateFrame("Frame", nil, button)
        holder:SetAllPoints(button)
        button.dfEffHolder = holder

        local mask = holder:CreateMaskTexture()
        mask:SetTexture(Cell.vars.emptyTexture, "CLAMPTOWHITE", "CLAMPTOWHITE")
        button.dfEffMask = mask
        local tex = holder:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints(holder)
        tex:SetTexture(Cell.vars.whiteTexture)
        tex:AddMaskTexture(mask)
        button.dfEffTex = tex

        local mask2 = holder:CreateMaskTexture()
        mask2:SetTexture(Cell.vars.emptyTexture, "CLAMPTOWHITE", "CLAMPTOWHITE")
        button.dfEffMask2 = mask2
        local tex2 = holder:CreateTexture(nil, "ARTWORK", nil, -1)
        tex2:SetAllPoints(holder)
        tex2:SetColorTexture(0, 0, 0)
        tex2:AddMaskTexture(mask2)
    end

    local m, m2 = button.dfEffMask, button.dfEffMask2
    m:ClearAllPoints()
    m:SetPoint("TOPLEFT", holder, "TOPLEFT", thickness, -thickness)
    m:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -thickness, thickness)
    m2:ClearAllPoints()
    m2:SetPoint("TOPLEFT", holder, "TOPLEFT", thickness + CELL_BORDER_SIZE, -thickness - CELL_BORDER_SIZE)
    m2:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -thickness - CELL_BORDER_SIZE, thickness + CELL_BORDER_SIZE)

    local r, g, b, a = ColorOr(button._adEffColor or cfg.effectColors, 1, 0, 0, 1)
    button.dfEffTex:SetVertexColor(r, g, b, a)
end

local EFFECT_LAYER = { border = 1, pct = 2, pandemic = 3, sec = 4, swipe = 5 }

local function AnchorBarRemaining(region, bar, tex, vertical)
    region:ClearAllPoints()
    if vertical then
        region:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT")
        region:SetPoint("TOPRIGHT", tex, "BOTTOMRIGHT")
    else
        region:SetPoint("TOPLEFT", bar, "TOPLEFT")
        region:SetPoint("BOTTOMRIGHT", tex, "BOTTOMLEFT")
    end
end

local BuildBandSlot
do
    local BAND_FONT = "Interface\\AddOns\\Cell\\Media\\Fonts\\band.ttf"
    local BAND_OVERSCAN = 3
    local ceil, max, min, format = math.ceil, math.max, math.min, string.format

    local bandFonts = {}
    local BAND_FONT_MIN, BAND_FONT_MAX = 8, 96
    local function BandFont(size)
        local f = bandFonts[size]
        if not f then
            f = CreateFont("CellBandFont" .. size)
            bandFonts[size] = f
        end
        if not f._cellLoaded then
            local ok, loaded = pcall(f.SetFont, f, BAND_FONT, size, "")
            f._cellLoaded = (ok and loaded) and true or false
        end
        return f, f._cellLoaded
    end
    local function LoadBandFonts()
        local n = 0
        for size = BAND_FONT_MIN, BAND_FONT_MAX do
            local _, ok = BandFont(size)
            if ok then n = n + 1 end
        end
        return n, BAND_FONT_MAX - BAND_FONT_MIN + 1
    end
    AD.LoadBandFonts = LoadBandFonts
    LoadBandFonts()
    if C_Timer and C_Timer.After then
        for _, t in ipairs({ 0, 1, 2, 5, 10, 30 }) do C_Timer.After(t, LoadBandFonts) end
    end

    local function BlockText(innerW, innerH)
        local size = max(BAND_FONT_MIN, min(BAND_FONT_MAX, ceil(innerH * 1.6)))
        local cols = min(120, ceil(innerW * BAND_OVERSCAN / (size * 0.94)) + 2)
        return string.rep("0", cols), size
    end

    local blockCache = {}
    local function BlockFormatter(text)
        local cached = blockCache[text]
        if cached ~= nil then return cached end
        blockCache[text] = false
        local ok, f = pcall(function()
            local fmt = C_StringUtil.CreateNumericRuleFormatter()
            fmt:AddBreakpoint({ threshold = 0, step = 1, rounding = Enum.NumericRuleFormatRounding.Down, format = text })
            return fmt
        end)
        if ok and f then blockCache[text] = f end
        return blockCache[text]
    end

    local bindingCache = {}
    local function BandBinding(text)
        local cached = bindingCache[text]
        if cached ~= nil then return cached end
        bindingCache[text] = false
        if not (C_DurationUtil and C_DurationUtil.CreateDurationTextBinding) then return false end
        local ok, b = pcall(function()
            local binding = C_DurationUtil.CreateDurationTextBinding()
            binding:SetExpiredText(text)
            return binding
        end)
        if ok and b then bindingCache[text] = b end
        return bindingCache[text]
    end

    local curveCache = {}
    local function BandCurve(list, pct)
        local parts = { pct and "p" or "s" }
        for i, b in ipairs(list) do
            local c = b.color
            parts[i + 1] = format("%s=%.3f,%.3f,%.3f,%.3f", tostring(b.thr), tonumber(c[1]) or 1,
                tonumber(c[2]) or 1, tonumber(c[3]) or 1, tonumber(c[4]) or 1)
        end
        local key = table.concat(parts, ";")
        local cached = curveCache[key]
        if cached ~= nil then return cached end
        curveCache[key] = false
        if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor) then return false end
        local ok, curve = pcall(function()
            local cv = C_CurveUtil.CreateColorCurve()
            local function steps(from, scale, eps)
                local prev, off = from, nil
                for _, b in ipairs(list) do
                    local c = b.color
                    local r, g, bl, a = tonumber(c[1]) or 1, tonumber(c[2]) or 1, tonumber(c[3]) or 1, tonumber(c[4]) or 1
                    local thr = b.thr * scale
                    if thr > prev then
                        local on = CreateColor(r, g, bl, a)
                        cv:AddPoint(prev, on)
                        cv:AddPoint(thr, on)
                        prev = thr + eps
                        off = CreateColor(r, g, bl, 0)
                    end
                end
                if off then cv:AddPoint(prev, off) end
                return prev, off
            end
            local last, off
            if pct then
                last, off = steps(0, 1, 0.0001)
                if off and last < 1 then
                    cv:AddPoint(1, off)
                    local last2, off2 = steps(1.001, 100, 0.01)
                    if off2 then last, off = last2, off2 end
                end
            else
                last, off = steps(0, 1, 0.01)
            end
            if not off then error("no usable threshold") end
            cv:AddPoint(last + 86400, off)
            return cv
        end)
        if ok and curve then curveCache[key] = curve end
        return curveCache[key]
    end

    local function Err(handle, msg)
        local e = handle._errors
        if e and #e < 6 then e[#e + 1] = msg end
    end

    function BuildBandSlot(handle, button, cfg, band)
        if not button.dfBandHolder then
            local holder = CreateFrame("Frame", nil, button)
            holder:SetPoint("TOPLEFT", button, "TOPLEFT", CELL_BORDER_SIZE, -CELL_BORDER_SIZE)
            holder:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -CELL_BORDER_SIZE, CELL_BORDER_SIZE)
            holder:SetClipsChildren(true)
            button.dfBandHolder = holder
            local fs = holder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
            fs:SetPoint("CENTER", holder, "CENTER", 0, 0)
            fs:SetJustifyH("CENTER")
            fs:SetWordWrap(false)
            fs:SetShadowOffset(0, 0)
            button.dfBand = fs
        end
        button.dfBandHolder:SetFrameLevel((handle._mainSlotLevel or button:GetFrameLevel()) + (EFFECT_LAYER[band.kind] or 2))
        if cfg.customStyle == "bar" then
            local bf = handle._barFill
            if bf then
                AnchorBarRemaining(button.dfBandHolder, bf.bar, bf.tex, bf.vertical)
            else
                Err(handle, "band " .. tostring(band.kind) .. ": bar not built before its band")
            end
        elseif handle._mainSlotButton then
            local holder, main = button.dfBandHolder, handle._mainSlotButton
            local inset = main._bandEdgeOn and (CELL_BORDER_SIZE / 2) or CELL_BORDER_SIZE
            pcall(function()
                holder:ClearAllPoints()
                holder:SetPoint("TOPLEFT", main, "TOPLEFT", inset, -inset)
                holder:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", -inset, inset)
            end)
        end

        local innerW = (cfg.size or 11) - 2 * CELL_BORDER_SIZE
        local innerH = (cfg.sizeH or cfg.size or 4) - 2 * CELL_BORDER_SIZE
        local fs = button.dfBand
        local P = Enum and Enum.DurationTextBindingProperty

        local text, fontSize = BlockText(max(1, innerW), max(1, innerH))
        local fontObj, loaded = BandFont(fontSize)
        local okF, errF = pcall(fs.SetFontObject, fs, fontObj)
        if button._boundBand then return end
        if not okF then
            Err(handle, "band " .. tostring(band.kind) .. " SetFontObject: " .. tostring(errF))
            return
        end
        if not loaded then
            Err(handle, "band " .. tostring(band.kind) .. ": band.ttf not loaded yet (size " .. tostring(fontSize) .. ")")
        end
        pcall(fs.SetSpacing, fs, 0)
        if not button.SetDurationText then return end
        local caps = ACC.GetCaps()
        if not (caps and caps.numericFormatter and P) then return end
        local list = band.list
        if type(list) ~= "table" or #list == 0 then return end
        local prop = P.RemainingDuration
        if band.kind == "pct" then
            if not P.RemainingPercent then
                Err(handle, "band pct: no RemainingPercent property")
                return
            end
            prop = P.RemainingPercent
        end
        local fmt = BlockFormatter(text)
        local curve = BandCurve(list, band.kind == "pct")
        if not fmt then Err(handle, "band " .. tostring(band.kind) .. ": formatter refused"); return end
        if not curve then Err(handle, "band " .. tostring(band.kind) .. ": colour curve refused"); return end
        local opts = { textFormatter = fmt, textColor = { curve = curve, property = prop } }
        local seed = BandBinding(text)
        local ok, err
        if seed then
            opts.binding = seed
            ok, err = pcall(button.SetDurationText, button, fs, opts)
            if not ok then
                Err(handle, "band " .. tostring(band.kind) .. " binding refused: " .. tostring(err))
                opts.binding = nil
            end
        end
        if not ok then
            ok, err = pcall(button.SetDurationText, button, fs, opts)
        end
        if ok then
            button._boundBand = true
        else
            Err(handle, "band " .. tostring(band.kind) .. " SetDurationText: " .. tostring(err))
        end
    end
end

local function BuildPandemicFill(handle, button, cfg, parentFrame)
    if not button.dfPandemicTex then
        local ph = CreateFrame("Frame", nil, parentFrame)
        ph:SetAllPoints(parentFrame)
        button.dfPandemicHolder = ph
        local pt = ph:CreateTexture(nil, "ARTWORK")
        pt:SetPoint("TOPLEFT", ph, "TOPLEFT", CELL_BORDER_SIZE, -CELL_BORDER_SIZE)
        pt:SetPoint("BOTTOMRIGHT", ph, "BOTTOMRIGHT", -CELL_BORDER_SIZE, CELL_BORDER_SIZE)
        pt:Hide()
        button.dfPandemicTex = pt
    end
    button.dfPandemicHolder:SetFrameLevel(button:GetFrameLevel() + EFFECT_LAYER.pandemic)
    local pr, pg, pb, pa = ColorOr(cfg.pandemicColor, unpack(Cell.defaults.pandemicColor))
    button.dfPandemicTex:SetColorTexture(pr, pg, pb, pa)
    if not button._boundPandemic then
        button._boundPandemic = true
        pcall(button.AddPandemicRegion, button, button.dfPandemicTex)
    end
end

local function BandEdgeOverlay(button, cfg, base, r, g, b, a)
    if not cfg.effectBands or (a or 1) < 1 then
        if button.dfBandEdge then button.dfBandEdge:Hide() end
        button._bandEdgeOn = nil
        return
    end
    local o = button.dfBandEdge
    if not o then
        o = CreateFrame("Frame", nil, button, "BackdropTemplate")
        o:SetAllPoints(button)
        o:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = CELL_BORDER_SIZE })
        button.dfBandEdge = o
    end
    o:SetFrameLevel(base + EFFECT_LAYER.swipe)
    o:SetBackdropBorderColor(r, g, b, a)
    o:Show()
    button._bandEdgeOn = true
end

local function BuildEffectRect(handle, button, cfg)
    local holder = button.dfEffHolder
    if not holder then
        holder = CreateFrame("Frame", nil, button, "BackdropTemplate")
        holder:SetAllPoints(button)
        holder:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = CELL_BORDER_SIZE })
        button.dfEffHolder = holder
        button.dfEffTex = holder:CreateTexture(nil, "BORDER", nil, -7)
        button.dfEffTex:SetAllPoints(holder)
    end
    local colors = cfg.effectColors
    local fr, fg, fb, fa = ColorOr(colors and colors[1], 0, 1, 0, 1)
    button.dfEffTex:SetColorTexture(fr, fg, fb, fa)
    local br, bg, bb, ba = ColorOr(colors and colors[4], 0, 0, 0, 1)
    holder:SetBackdropBorderColor(br, bg, bb, ba)
    BandEdgeOverlay(button, cfg, button:GetFrameLevel(), br, bg, bb, ba)

    if cfg.pandemicOn and button.AddPandemicRegion then BuildPandemicFill(handle, button, cfg, holder) end
end

local function BuildEffectTexture(handle, button, cfg)
    local holder = button.dfEffHolder
    if not holder then
        holder = CreateFrame("Frame", nil, button)
        holder:SetAllPoints(button)
        button.dfEffHolder = holder
        button.dfEffTex = holder:CreateTexture(nil, "OVERLAY")
        button.dfEffTex:SetAllPoints(holder)
    end
    local spec = cfg.effectTexture
    local path = type(spec) == "table" and spec[1] or nil
    local tex = button.dfEffTex
    if type(path) == "string" and path ~= "" then
        if path:lower():find("^interface") then
            tex:SetTexture(path)
        else
            tex:SetAtlas(path)
        end
    end
    tex:SetRotation(((type(spec) == "table" and spec[2]) or 0) * math.pi / 180)
    local r, g, b, a = ColorOr(type(spec) == "table" and spec[3] or nil, 1, 1, 1, 1)
    tex:SetVertexColor(r, g, b, a)
end

-- Bar (進度條) custom style, buff only. The manual bar is a Lua OnUpdate countdown
-- Not carried over: 設置進度條最大值. The engine owns the bar's min/max (the aura's full
-- bars (進度條組, 2026-10-15) draws the same bar once per aura: not a slot but a flow of
local function BuildEffectBar(handle, button, cfg)
    local holder = button.dfEffHolder
    if not holder then
        holder = CreateFrame("Frame", nil, button, "BackdropTemplate")
        holder:SetAllPoints(button)
        holder:SetBackdrop({ bgFile = Cell.vars.whiteTexture, edgeFile = Cell.vars.whiteTexture, edgeSize = CELL_BORDER_SIZE })
        button.dfEffHolder = holder
        local bar = CreateFrame("StatusBar", nil, holder)
        bar:SetPoint("TOPLEFT", holder, "TOPLEFT", CELL_BORDER_SIZE, -CELL_BORDER_SIZE)
        bar:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -CELL_BORDER_SIZE, CELL_BORDER_SIZE)
        bar:SetStatusBarTexture(ACC.WHITE)
        bar:GetStatusBarTexture():SetVertexColor(0, 0, 0, 0)
        bar:SetReverseFill(true)
        button.dfBar = bar
        button.dfEffTex = bar:CreateTexture(nil, "ARTWORK")
    end
    holder:SetFrameLevel(button:GetFrameLevel() + EFFECT_LAYER.border)

    local bar = button.dfBar
    local multi = cfg.customStyle == "bars"
    local vertical = not multi and type(cfg.orientation) == "string" and strlower(cfg.orientation) == "vertical"
    bar:SetOrientation(vertical and "VERTICAL" or "HORIZONTAL")
    local tex = bar:GetStatusBarTexture()
    AnchorBarRemaining(button.dfEffTex, bar, tex, vertical)

    local colors = cfg.effectColors
    if multi then
        local r, g, b, a = ColorOr(button._adEffColor or colors, 0, 1, 0, 1)
        button.dfEffTex:SetColorTexture(r, g, b, a)
        holder:SetBackdropBorderColor(0, 0, 0, 1)
        holder:SetBackdropColor(r * 0.2, g * 0.2, b * 0.2, a)
    else
        handle._barFill = { bar = bar, tex = tex, vertical = vertical }
        local fr, fg, fb, fa = ColorOr(colors and colors[1], 0, 1, 0, 1)
        button.dfEffTex:SetColorTexture(fr, fg, fb, fa)
        local br, bg, bb, ba = ColorOr(colors and colors[4], 0, 0, 0, 1)
        holder:SetBackdropBorderColor(br, bg, bb, ba)
        local gr, gg, gb, ga = ColorOr(colors and colors[5], 0.07, 0.07, 0.07, 0.9)
        holder:SetBackdropColor(gr, gg, gb, ga)
    end

    if button.SetDurationBar and not button._boundBar then
        button:SetDurationBar(bar)
        button._boundBar = true
    end
end

local EFFECT_BUILDERS = {
    color   = BuildEffectColor,
    border  = BuildEffectBorder,
    rect    = BuildEffectRect,
    texture = BuildEffectTexture,
    bar     = BuildEffectBar,
    bars    = BuildEffectBar,
}

-- GLOW  (the indicator's 發光 option, on the container path)
-- glowTiming (every container-backed indicator with a 發光 section: custom buff icon /
local GLOW_LEVEL = 8

local function StyleGlow(handle, button, width, height)
    local cfg = handle.config
    local gs = cfg.glowStyle
    local kind = type(gs) == "table" and type(gs[1]) == "string" and strlower(gs[1]) or "none"
    local LCG = Cell.MiliUIGlow
    if kind == "none" or not (LCG and LCG.PixelGlow_Attach) then
        if button.dfGlow then
            if LCG and LCG.Glow_Detach then LCG.Glow_Detach(button.dfGlow) end
            if not button._glowHolderBound then button.dfGlow:Hide() end
        end
        return
    end
    local color = cfg.glowColor
    if type(color) ~= "table" then color = nil end
    local pandemicTiming = cfg.glowTiming == "pandemic" and button.AddPandemicRegion ~= nil
    if cfg.glowTiming == "pandemic" and not pandemicTiming and not handle._glowTimingErr then
        handle._glowTimingErr = true
        local e = handle._errors
        if e and #e < 6 then e[#e + 1] = "glow timing: no AddPandemicRegion" end
    end

    local f = button.dfGlow
    if not f then
        f = CreateFrame("Frame", nil, button)
        button.dfGlow = f
    end
    f._glowEngineShown = pandemicTiming or nil
    f:SetFrameLevel(button:GetFrameLevel() + GLOW_LEVEL)
    f:ClearAllPoints()
    local gw, gh = width, height
    if kind == "normal" or kind == "proc" then
        local dx, dy = width * 0.2, height * 0.2
        f:SetPoint("TOPLEFT", button, "TOPLEFT", -dx, dy)
        f:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", dx, -dy)
        gw, gh = width * 1.4, height * 1.4
    else
        f:SetAllPoints(button)
    end
    if not button._glowHolderBound then f:Show() end

    local anim
    if kind == "pixel" then
        LCG.PixelGlow_Attach(f, color, gs[2], gs[3], gs[4], gs[5], gw, gh)
    elseif kind == "shine" then
        LCG.AutoCastGlow_Attach(f, color, gs[2], gs[3], gs[4], gw, gh)
    elseif kind == "normal" then
        anim = LCG.ButtonGlow_Attach(f, color, nil, gw, gh)
    elseif kind == "proc" then
        anim = LCG.ProcGlow_Attach(f, color, gs[2], gw, gh)
    end
    if pandemicTiming then
        if not button._boundPandemicGlow then
            f:Hide()
            if pcall(button.AddPandemicRegion, button, f) then
                button._glowHolderBound = true
            elseif pcall(f.Show, f) then
                for _, r in ipairs(LCG.Glow_Regions(f)) do
                    r:Hide()
                    pcall(button.AddPandemicRegion, button, r)
                end
            else
                button._glowHolderBound = true
            end
            button._boundPandemicGlow = true
        end
        if anim and not button._boundGlowAnim then
            button._boundGlowAnim = true
            if kind == "normal" and button.AddPandemicEnterAnimation then
                pcall(button.AddPandemicEnterAnimation, button, anim)
            end
        end
    elseif anim and button.AddAuraShownAnimation and not button._boundGlowAnim then
        button:AddAuraShownAnimation(anim)
        button._boundGlowAnim = true
    end
end

AD.TOOLTIP_ANCHOR = "ANCHOR_RIGHT"

local function StyleButton(handle, button)
    local cfg = handle.config
    local size = cfg.size or 22
    local sizeH = cfg.sizeH or size
    local border = cfg.border or 1

    if button.SetMouseClickEnabled then button:SetMouseClickEnabled(false) end
    local tip = cfg.tooltip == true
    if button.SetMouseMotionEnabled then button:SetMouseMotionEnabled(tip) end
    if tip then
        if button.SetTooltipAnchorPoint then
            pcall(button.SetTooltipAnchorPoint, button, AD.TOOLTIP_ANCHOR or "ANCHOR_RIGHT", 0, 0)
        end
        if button.SetHideTooltipInCombat then pcall(button.SetHideTooltipInCombat, button, false) end
    end
    if button.SetCollapsesLayout then button:SetCollapsesLayout(true) end
    button:SetSize(size, sizeH)

    if handle._testMinimal then
        if not button.dfTestIcon then
            button.dfTestIcon = button:CreateTexture(nil, "OVERLAY")
            button.dfTestIcon:SetAllPoints(button)
        end
        if button.SetIcon and not button._boundTestIcon then
            button._boundTestIcon = true
            button:SetIcon(button.dfTestIcon)
        end
        return
    end

    if AD._probe and AD._probe.anim and not cfg.mode then
        AD._probe.MarkButton(handle, button, size)
    end

    if cfg.mode == "overlay" then
        local style = cfg.highlightStyle or "gradient"
        local isSolid = (style == "entire" or style == "current" or style == "current+")
        local tex = isSolid and "Interface\\Buttons\\WHITE8x8" or "Interface\\AddOns\\Cell\\Media\\gradient"
        if not button.dfTint then
            button.dfTint = button:CreateTexture(nil, "ARTWORK")
        end
        button.dfTint:SetTexture(tex)
        button.dfTint:SetAlpha(cfg.tintAlpha or 0.5)
        button.dfTint:ClearAllPoints()
        if style == "gradient-half" then
            button.dfTint:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT")
            button.dfTint:SetPoint("TOPRIGHT", button, "RIGHT")
        else
            button.dfTint:SetAllPoints(button)
        end
        if not button._boundTint then
            button._boundTint = true
            BindDispelTexture(button, button.dfTint, "Color")
        end
        return
    end

    if cfg.dispelIcon then
        if not button.dfDispelIcon then
            button.dfDispelIcon = button:CreateTexture(nil, "ARTWORK")
            button.dfDispelIcon:SetAllPoints(button)
        end
        if not button._boundDispelIcon then
            button._boundDispelIcon = true
            BindDispelTexture(button, button.dfDispelIcon, "Icon")
        end
        return
    end

    if button._adBand then
        BuildBandSlot(handle, button, cfg, button._adBand)
        return
    end
    if cfg.effectBands then
        local okL, lvl = pcall(button.GetFrameLevel, button)
        if okL and type(lvl) == "number" then handle._mainSlotLevel = lvl end
        handle._mainSlotButton = button
    end
    local effBuild = cfg.customStyle and EFFECT_BUILDERS[cfg.customStyle]
    if effBuild then
        effBuild(handle, button, cfg)
        local st = cfg.customStyle
        if st == "rect" or st == "bar" or st == "bars" then
            BindDurStack(button, cfg, button:GetFrameLevel(), BuildDurColorOpt(cfg), st ~= "rect")
            if cfg.customStyle == "rect" and button.dfDur then
                local colors = cfg.effectColors
                local nb = (cfg.durationColors and cfg.durationColors.base)
                    or (type(colors) == "table" and colors[4])
                local r, g, b, a = ColorOr(nb, 1, 1, 1, 1)
                button.dfDur:SetTextColor(r, g, b, a)
            end
        end
        StyleGlow(handle, button, size, sizeH)
        return
    end

    -- fontstrings. ⚠ No Lua-timed recolour (剩X秒變紅/到期閃光): remaining duration is secret.
    if cfg.customStyle == "block" or cfg.customStyle == "text" then
        local base = button:GetFrameLevel()
        local col = cfg.borderColor
        local hasCol = type(col) == "table" and type(col[1]) == "number"
        local durationOn = cfg.showDuration and cfg.showDuration ~= false

        if cfg.customStyle == "block" then
            if not button.dfBlock then
                button.dfBlock = button:CreateTexture(nil, "BACKGROUND")
                button.dfBlock:SetAllPoints(button)
            end
            local c = hasCol and col or BUFF_GREEN
            button.dfBlock:SetColorTexture(c[1], c[2] or 0, c[3] or 0, c[4] or 1)

            if not button.dfBlockBorder then
                local bh = CreateFrame("Frame", nil, button, "BackdropTemplate")
                bh:SetAllPoints(button)
                bh:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = CELL_BORDER_SIZE })
                button.dfBlockBorder = bh
            end
            button.dfBlockBorder:SetFrameLevel(base + EFFECT_LAYER.border)
            local br, bg, bb, ba = ColorOr(cfg.blockBorderColor, 0, 0, 0, 1)
            button.dfBlockBorder:SetBackdropBorderColor(br, bg, bb, ba)
            BandEdgeOverlay(button, cfg, base, br, bg, bb, ba)

            if cfg.pandemicOn and button.AddPandemicRegion then BuildPandemicFill(handle, button, cfg, button) end

            if durationOn then
                if not button.dfMask then
                    button.dfMask = CreateFrame("StatusBar", nil, button)
                    button.dfMask:SetOrientation("VERTICAL")
                    button.dfMask:SetReverseFill(true)
                    button.dfMask:SetStatusBarTexture(ACC.WHITE)
                    button.dfMask:GetStatusBarTexture():SetVertexColor(0, 0, 0, 0.8)
                end
                button.dfMask:ClearAllPoints()
                button.dfMask:SetPoint("TOPLEFT", button, "TOPLEFT", CELL_BORDER_SIZE, -CELL_BORDER_SIZE)
                button.dfMask:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -CELL_BORDER_SIZE, CELL_BORDER_SIZE)
                button.dfMask:SetFrameLevel(base + EFFECT_LAYER.swipe)
                button.dfMask:Show()
                if button.SetDurationBar and not button._boundMask then
                    button:SetDurationBar(button.dfMask)
                    button._boundMask = true
                end
            end
        end

        local durColorOpt = BuildDurColorOpt(cfg, cfg.customStyle == "block" and { 1, 1, 1, 1 } or nil)
        BindDurStack(button, cfg, base, durColorOpt)

        if button.dfDur then
            if cfg.customStyle == "block" then
                button.dfDur:SetTextColor(1, 1, 1, 1)
            else
                local nb = cfg.durationColors and cfg.durationColors.base
                if type(nb) == "table" and type(nb[1]) == "number" then
                    button.dfDur:SetTextColor(nb[1], nb[2] or 1, nb[3] or 1, nb[4] or 1)
                else
                    button.dfDur:SetTextColor(1, 1, 1, 1)
                end
            end
        end
        StyleGlow(handle, button, size, sizeH)
        return
    end

    -- "文字被擋在後面" ghost.
    local base = button:GetFrameLevel()

    local ring = cfg.borderColor
    if type(ring) ~= "table" or type(ring[1]) ~= "number" then
        ring = (cfg.mode == "buff") and BUFF_GREEN or ACC.GetNoDispelColor()
    end

    if not button.dfBG then
        button.dfBG = button:CreateTexture(nil, "BACKGROUND")
    end
    button.dfBG:SetAllPoints(button)
    button.dfBG:SetColorTexture(ring[1], ring[2] or 0, ring[3] or 0, ring[4] or 1)

    if cfg.mode ~= "buff" and not cfg.fixedRing then
        if not button.dfDispelBorder then
            button.dfDispelBorder = button:CreateTexture(nil, "BORDER")
            button.dfDispelBorder:SetColorTexture(1, 1, 1, 1)
        end
        button.dfDispelBorder:SetAllPoints(button)
        if not button._boundDispelBorder then
            button._boundDispelBorder = true
            BindDispelTexture(button, button.dfDispelBorder, "Color")
        end
    end

    if not button.dfIconFrame then
        button.dfIconFrame = CreateFrame("Frame", nil, button)
        button.dfIcon = button.dfIconFrame:CreateTexture(nil, "ARTWORK")
        button.dfIcon:SetAllPoints(button.dfIconFrame)
        button.dfIcon:SetTexCoord(0.12, 0.88, 0.12, 0.88)
    end
    button.dfIconFrame:ClearAllPoints()
    button.dfIconFrame:SetPoint("TOPLEFT", button, "TOPLEFT", border, -border)
    button.dfIconFrame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -border, border)
    button.dfIconFrame:SetFrameLevel(base + 2)

    local animStyle = I.ResolveAnimationStyle(cfg)
    local ringSweep = animStyle == "border"
    local iconSweep = animStyle == "clock"
    local swipeOn = ringSweep or iconSweep
    local maskOn = animStyle == "vertical"

    if swipeOn and not button.dfCD then
        button.dfCD = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        button.dfCD:SetSwipeTexture(ACC.WHITE)
        button.dfCD:SetSwipeColor(SPENT_COLOR[1], SPENT_COLOR[2], SPENT_COLOR[3])
        button.dfCD:SetReverse(true)
        button.dfCD:SetDrawSwipe(true)
        button.dfCD:SetHideCountdownNumbers(true)
        button.dfCD:SetDrawEdge(false)
        button.dfCD:SetDrawBling(false)
        button.dfCD.noCooldownCount = true
    end
    if button.dfCD then
        if swipeOn then
            button.dfCD:ClearAllPoints()
            if iconSweep then
                button.dfCD:SetAllPoints(button.dfIconFrame)
                button.dfCD:SetFrameLevel(base + 4)
                button.dfCD:SetSwipeColor(SPENT_COLOR[1], SPENT_COLOR[2], SPENT_COLOR[3], 0.77)
            else
                button.dfCD:SetAllPoints(button)
                button.dfCD:SetFrameLevel(base + 1)
                button.dfCD:SetSwipeColor(SPENT_COLOR[1], SPENT_COLOR[2], SPENT_COLOR[3], 1)
            end
            button.dfCD:Show()
        else
            if button._boundCD and button.ClearDurationCooldown then
                button:ClearDurationCooldown()
                button._boundCD = nil
            end
            button.dfCD:Hide()
        end
    end

    if maskOn and not button.dfMask then
        button.dfMask = CreateFrame("StatusBar", nil, button)
        button.dfMask:SetOrientation("VERTICAL")
        button.dfMask:SetReverseFill(true)
        button.dfMask:SetStatusBarTexture(ACC.WHITE)
        button.dfMask:GetStatusBarTexture():SetVertexColor(0, 0, 0, 0.65)
    end
    if button.dfMask then
        if maskOn then
            button.dfMask:ClearAllPoints()
            button.dfMask:SetAllPoints(button.dfIconFrame)
            button.dfMask:SetFrameLevel(base + 3)
            button.dfMask:Show()
        else
            if button._boundMask and button.ClearDurationBar then
                button:ClearDurationBar()
                button._boundMask = nil
            end
            button.dfMask:Hide()
        end
    end

    if not button.dfDur then
        button.dfDurHolder = CreateFrame("Frame", nil, button)
        button.dfDurHolder:SetAllPoints(button)
        button.dfDur = button.dfDurHolder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
        button.dfDur:SetPoint("CENTER")
    end
    button.dfDurHolder:SetFrameLevel(base + 6)
    ApplyFont(button.dfDur, button.dfDurHolder, cfg.durationFont, true)

    if not button.dfStack then
        button.dfStackHolder = CreateFrame("Frame", nil, button)
        button.dfStackHolder:SetAllPoints(button)
        button.dfStack = button.dfStackHolder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
        button.dfStack:SetPoint("BOTTOMRIGHT", 2, -1)
    end
    button.dfStackHolder:SetFrameLevel(base + 7)
    ApplyFont(button.dfStack, button.dfStackHolder, cfg.stackFont)

    -- ---- boss badge (首領技能驚嘆號) -------------------------------------------
    if button._adBadge then
        ACC.StyleBossBadge(button.dfDurHolder, button.dfDurHolder, math.min(size, sizeH), handle.frame)
    end

    -- ---- dispel badge (可驅散加號) ----------------------------------------------
    local dispelTypes = cfg.dispelBadge
    if type(dispelTypes) == "table" and next(dispelTypes) and not button._adNoDispelBadge then
        ACC.StyleDispelBadge(button.dfDurHolder, button.dfDurHolder, math.min(size, sizeH), handle.frame)
        if not button._boundDispelBadge
            and ACC.BindDispelBadge(button, button.dfDurHolder, dispelTypes) then
            button._boundDispelBadge = true
        end
    end

    if button.dfIcon and button.SetIcon and not button._boundIcon then
        button:SetIcon(button.dfIcon)
        button._boundIcon = true
    end
    if swipeOn and button.dfCD and button.SetDurationCooldown and not button._boundCD then
        button:SetDurationCooldown(button.dfCD)
        button._boundCD = true
    end
    if maskOn and button.dfMask and button.SetDurationBar and not button._boundMask then
        button:SetDurationBar(button.dfMask)
        button._boundMask = true
    end
    if button.dfStack and button.SetApplicationCount and not button._boundStack
        and cfg.showStack ~= false then
        button:SetApplicationCount(button.dfStack, {})
        button._boundStack = true
    end
    if button.dfDur and button.SetDurationText and not button._boundDur then
        local fmt = ACC.GetDurationFormatter(cfg.showDuration)
        if fmt then
            local durColorOpt = BuildDurColorOpt(cfg)
            local opts = { textFormatter = fmt }
            if durColorOpt then opts.textColor = durColorOpt end
            if not pcall(button.SetDurationText, button, button.dfDur, opts) then
                pcall(button.SetDurationText, button, button.dfDur, { textFormatter = fmt })
            end
            button._boundDur = true
        end
    end

    if cfg.showDispelSymbol and not button._boundDispelSym then
        button._boundDispelSym = true
        if not button.dfSymbol then
            button.dfSymbolHolder = CreateFrame("Frame", nil, button)
            button.dfSymbolHolder:SetAllPoints(button)
            button.dfSymbol = button.dfSymbolHolder:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
            button.dfSymbol:SetPoint("CENTER")
        end
        button.dfSymbolHolder:SetFrameLevel(base + 8)
        ACC.BindDispelText(button, button.dfSymbol)
    end

    StyleGlow(handle, button, size, sizeH)
end

local function Spacing(cfg)
    local x, y = cfg.spacingX, cfg.spacingY
    if type(x) ~= "number" or type(y) ~= "number" then
        local s = cfg.spacing or 2
        return s, s
    end
    if cfg.orientation == "top-to-bottom" or cfg.orientation == "bottom-to-top" then
        return y, x
    end
    return x, y
end

local function ApplyLayout(handle)
    local c = handle.container
    if not c then return end
    local cfg = handle.config
    local main = Spacing(cfg)

    local point = ACC.ApplyFlowLayout(c, {
        orientation = cfg.orientation,
        num = cfg.num or 3,
        numPerLine = cfg.numPerLine,
        anchor = cfg.anchor,
        width = cfg.size or 22,
        height = cfg.sizeH or cfg.size or 22,
        spacing = main,
    })

    pcall(function()
        c:ClearAllPoints()
        c:SetPoint(point, handle.frame, point, 0, 0)
    end)
end

local function GroupLayout(cfg)
    local size = cfg.size or 22
    local main, cross = Spacing(cfg)
    return {
        elementWidth = size, elementHeight = cfg.sizeH or size,
        elementSpacing = main, lineSpacing = cross, groupSpacing = 0,
    }
end

local FIXED_BUDGET = { short = 1 }

local function GroupBudget(cfg, key, flexIndex, total)
    local wanted = cfg.num or 3
    if total <= 1 then return wanted end
    local fixed = FIXED_BUDGET[key]
    if fixed then return fixed end
    if cfg.customStyle == "bars" or cfg.spellOrder then return 1 end
    return flexIndex == 1 and wanted or 1
end

local function FlexCount(keys)
    local n = 0
    for _, key in ipairs(keys) do
        if not FIXED_BUDGET[key] then n = n + 1 end
    end
    return n
end

local function TableSig(t)
    if type(t) ~= "table" then return nil end
    local parts = {}
    for k, v in pairs(t) do
        parts[#parts + 1] = tostring(k) .. "=" .. (type(v) == "table" and TableSig(v) or tostring(v))
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

AD.PARK_ENABLED = true
local PARK_CAP = 240
local park, parkCount = {}, 0
local parkHolder

local function ParkHolder()
    if not parkHolder then
        parkHolder = CreateFrame("Frame", nil, UIParent)
        parkHolder:Hide()
    end
    return parkHolder
end

local function ParkKey(handle, records, slotMode)
    local parts = {slotMode and "ov" or "flow", handle._testMinimal and "min" or ""}
    for _, rec in ipairs(records) do
        parts[#parts + 1] = rec.key .. "~" .. rec.filter .. "~" .. (TableSig(rec.candidateFilters) or "")
    end
    parts[#parts + 1] = "cfg:" .. (TableSig(handle.config) or "")
    parts[#parts + 1] = "pal:" .. (TableSig(CellDB and CellDB["debuffTypeColor"]) or "")
    parts[#parts + 1] = "tf:" .. ACC.DurationTimeFormat()
    return table.concat(parts, "|")
end

local function ParkOrDiscard(handle)
    local host, c = handle.host, handle.container
    handle.host, handle.container = nil, nil

    local LCG = Cell.MiliUIGlow
    if LCG and LCG.Glow_Suspend then
        for _, b in ipairs(handle.buttons or {}) do
            if b.dfGlow then LCG.Glow_Suspend(b.dfGlow) end
        end
    end

    if c then
        pcall(function() c:SetEnabled(false) end)
        if not host then
            pcall(function() c:Hide() end)
            AD.stats.discards = AD.stats.discards + 1
            return
        end
    end
    if not host then return end

    host._adOwner = nil
    host:Hide()
    host:ClearAllPoints()

    local key = handle._parkKey
    if AD.PARK_ENABLED and c and key and parkCount < PARK_CAP then
        host._adGroupsAdded = handle._groupsAdded
        host:SetParent(ParkHolder())
        if not host:IsShown() then
            local stack = park[key]
            if not stack then stack = {}; park[key] = stack end
            stack[#stack + 1] = host
            parkCount = parkCount + 1
            AD.stats.parks = AD.stats.parks + 1
            return
        end
    end

    host:SetParent(nil)
    if host:IsShown() or host:GetParent() then
        handle._disposeFailed = (handle._disposeFailed or 0) + 1
    end
    AD.stats.discards = AD.stats.discards + 1
end

local function AcquireParked(key)
    if not AD.PARK_ENABLED then return nil end
    local stack = park[key]
    if not stack or #stack == 0 then return nil end
    local host = table.remove(stack)
    if #stack == 0 then park[key] = nil end
    parkCount = parkCount - 1
    if not host._adContainer then return nil end
    return host
end

function AD.ParkStats()
    local keys = 0
    for _ in pairs(park) do keys = keys + 1 end
    return parkCount, keys
end

local function AddGroups(handle, host, c, records, slotMode, strict)
    local groupLayout = GroupLayout(handle.config)
    local first = true

    for _, rec in ipairs(records) do
        local noDispelBadge = rec.filter:find("!" .. TOKEN_DISP, 1, true) and true or nil
        local initFn = function(button)
            local h = host._adOwner
            if not h then return end
            h._initCount = (h._initCount or 0) + 1
            if slotMode then pcall(function() button:SetAllPoints(c) end) end
            if rec.effColor ~= nil then button._adEffColor = rec.effColor end
            if rec.band then button._adBand = rec.band end
            if rec.badge then button._adBadge = true end
            if noDispelBadge then button._adNoDispelBadge = true end
            tinsert(h.buttons, button)
            local okS, errS = pcall(StyleButton, h, button)
            if not okS and h._errors and #h._errors < 6 then
                h._errors[#h._errors + 1] = "style: " .. tostring(errS)
            end
        end
        local okG, errG
        if slotMode then
            okG, errG = pcall(c.AddAuraSlot, c, rec.key, rec.filter, {
                initializeFrame = initFn,
                candidateFilters = rec.candidateFilters,
            })
        else
            okG, errG = pcall(c.AddAuraGroup, c, rec.key, rec.filter, {
                maxFrameCount = GroupBudget(handle.config, rec.key, FlexCount(handle._groupKeys) + 1, #records),
                initializeFrame = initFn,
                layout = groupLayout,
                candidateFilters = rec.candidateFilters,
            })
        end
        if okG then
            handle._groupsAdded = handle._groupsAdded + 1
            if not slotMode then handle._groupKeys[#handle._groupKeys + 1] = rec.key end
        else
            if strict and first then
                handle._errors[#handle._errors + 1] = "combat Add[" .. rec.key .. "]: " .. tostring(errG)
                return false
            end
            handle._errors[#handle._errors + 1] = "Add[" .. rec.key .. "] (" .. rec.filter .. "): " .. tostring(errG)
        end
        first = false
    end
    return true
end

local function Build(handle, why)
    if handle._destroyed then return end
    if not handle.host and not handle.container and not (handle.enabled and handle.unit) then
        handle._pendingBuild = nil
        AD._pending[handle] = nil
        return
    end
    if InCombatLockdown() and not handle._probeBypassCombat then
        if AD._probe and AD._probe.CombatBuild(handle, why) then return end
        handle._pendingBuild = true
        if AD._defer then AD._defer(handle, why or "build") end
        Trace(handle, "建置延到脫戰 why=%s", why or "build")
        return
    end
    handle._pendingBuild = nil
    Trace(handle, "建置 why=%s unit=%s", why or "build", handle.unit)

    ParkOrDiscard(handle)
    handle.buttons = {}
    handle._groupKeys = nil
    handle._groupsDeferred, handle._pendingGroups = nil, nil
    handle._gateVulnerable, handle._gateSourceRelative, handle._gateCFDependent = nil, nil, nil
    handle._gateAssist, handle._gateVisible, handle._gateConnected = nil, nil, nil
    handle._gateFaction = nil

    if not handle.enabled or not handle.unit then return end

    local records = handle.records or BuildRecords(handle.config)
    if #records == 0 then return end

    for _, rec in ipairs(records) do
        if RecordVulnerableToIdentityGate(rec) then handle._gateVulnerable = true end
        if RecordSourceRelative(rec) then handle._gateSourceRelative = true end
        if RecordUsesCandidateFilters(rec) then handle._gateCFDependent = true end
    end

    local slotMode = IsSlotMode(handle.config)

    local key = ParkKey(handle, records, slotMode)
    handle._parkKey = key
    handle._parkRecords = records

    local host, c = AcquireParked(key)
    local reused = host ~= nil
    if reused then
        c = host._adContainer
        host:SetParent(handle.frame)
        host:ClearAllPoints()
        host:SetAllPoints(handle.frame)
        host._adOwner = handle
        host:Show()
        handle.buttons = host._adButtons
        local LCG = Cell.MiliUIGlow
        if LCG and LCG.Glow_Resume then
            for _, b in ipairs(handle.buttons) do
                if b.dfGlow then LCG.Glow_Resume(b.dfGlow) end
            end
        end
        handle._groupKeys = host._adGroupKeys
        AD.stats.reuses = AD.stats.reuses + 1
    else
        host = CreateFrame("Frame", nil, handle.frame)
        host:SetAllPoints(handle.frame)

        local ok
        ok, c = pcall(CreateFrame, "AuraContainer", nil, host, "CustomAuraContainerTemplate")
        if not ok or not c then
            host:Hide()
            host:SetParent(nil)
            return
        end
        host._adContainer = c
        host._adButtons = handle.buttons
        host._adGroupKeys = {}
        host._adOwner = handle
        handle._groupKeys = host._adGroupKeys
        AD.stats.builds = AD.stats.builds + 1
    end
    handle.host = host
    handle.container = c
    if handle._hostLevel then
        pcall(function() host:SetFrameLevel(handle._hostLevel) end)
        pcall(function() c:SetFrameLevel(handle._hostLevel) end)
    end
    handle._errors = {}
    handle._initCount = reused and #handle.buttons or 0
    handle._groupsAdded = reused and (host._adGroupsAdded or #handle._groupKeys) or 0
    handle._enabledWhileVisible = false

    if slotMode then
        pcall(function() c:SetAllPoints(handle.frame) end)
    else
        ApplyLayout(handle)
    end

    local okU, errU = pcall(function() c:SetUnit(handle.unit) end)
    if not okU then handle._errors[#handle._errors + 1] = "SetUnit: " .. tostring(errU) end

    handle._recordInfo = {}
    -- 原始 filter 字串，給 inspect 拿去對照單位身上實際的光環
    handle._recordFilters = {}
    for _, rec in ipairs(records) do
        handle._recordFilters[#handle._recordFilters + 1] = {
            key = rec.key, filter = rec.filter, cf = rec.candidateFilters ~= nil,
        }
        local cfDesc = ""
        if rec.candidateFilters then
            local keys = {}
            for k in pairs(rec.candidateFilters) do keys[#keys + 1] = k end
            cfDesc = " +cf{" .. table.concat(keys, ",") .. "}"
        end
        handle._recordInfo[#handle._recordInfo + 1] = rec.key .. "=" .. rec.filter .. cfDesc
            .. (rec.badge and " [!]" or "")
    end
    handle._modeDbg = handle.config.mode or "important"

    local needGroups = not reused or host._adShell
    if needGroups and AD.LAZY_GROUPS and not handle.frame:IsVisible() then
        host._adShell = true
        handle._groupsDeferred = true
        handle:_ApplyVisibility()
        handle:ApplyIdentityGate()
        if AD._PrewarmWanted(handle) and not InCombatLockdown() then
            AD._QueueGroups(handle, true)
        end
        return
    end
    if needGroups then
        AddGroups(handle, host, c, records, slotMode, false)
        host._adShell = nil
    end

    local okE, errE = pcall(function() c:SetEnabled(true) end)
    if not okE then handle._errors[#handle._errors + 1] = "SetEnabled: " .. tostring(errE) end
    handle:_ApplyVisibility()
    handle:ApplyIdentityGate()
    if reused then
        handle._enabledWhileVisible = false
        handle:ReassertEnable()
        if not handle._enabledWhileVisible then handle:GateRefresh() end
    elseif handle.frame:IsVisible() then
        handle._enabledWhileVisible = true
    end
end

do
    local regen = CreateFrame("Frame")
    regen:RegisterEvent("PLAYER_REGEN_ENABLED")
    AD._pending = {}
    AD.FLUSH_BUDGET_MS = 8
    -- fix from MiliUI: 只寫進除錯主控台（/cell debug 的光環分類），不再印聊天框
    local function ReportMin()
        local v = CellDB and tonumber(CellDB["auraQueueReportMin"])
        return v or 0
    end
    local flushTicker
    local restyleList

    local function Step()
        local h = next(AD._pending)
        if h then
            AD._pending[h] = nil
            if h._pendingBuild then
                Build(h)
            elseif h._pendingGroups then
                h._pendingGroups, h._pendingGateKick = nil, nil
                if h._groupsDeferred and h.container and not h._destroyed then
                    h:_AddDeferredGroups()
                end
            elseif h._pendingGateKick then
                h._pendingGateKick = nil
                h:GateRefresh()
            end
            return true
        end
        if not restyleList then
            restyleList = {}
            for inst in pairs(AD._instances or {}) do
                if inst._restylePending then restyleList[#restyleList + 1] = inst end
            end
        end
        local r = table.remove(restyleList)
        if r then
            if r._restylePending and not r._destroyed then r:Restyle() end
            return true
        end
        return false
    end

    local function Stop(t)
        t:Cancel()
        if flushTicker == t then flushTicker = nil end
        restyleList = nil
    end

    local function Tick(t)
        if InCombatLockdown() then Stop(t); return end
        local start = debugprofilestop()
        repeat
            if not Step() then Stop(t); return end
        until debugprofilestop() - start >= AD.FLUSH_BUDGET_MS
    end

    regen:SetScript("OnEvent", function()
        if flushTicker then return end
        local n, whys = 0, {}
        for h in pairs(AD._pending) do
            n = n + 1
            local why = h._deferWhy or "?"
            whys[why] = (whys[why] or 0) + 1
        end
        AD.stats.flushLast = n
        if n > AD.stats.flushPeak then AD.stats.flushPeak = n end
        local reportMin = ReportMin()
        if reportMin > 0 and n >= reportMin then
            local list = {}
            for why, c in pairs(whys) do list[#list + 1] = {why, c} end
            table.sort(list, function(a, b) return a[2] > b[2] end)
            for i, e in ipairs(list) do list[i] = e[1] .. " " .. e[2] end
            -- fix from MiliUI: 這是自動回報、不是玩家下的指令，只進除錯主控台，不洗聊天框
            F.Log("aura", ("脫戰時佇列 %d 筆：%s"):format(n, table.concat(list, "、")))
        end
        restyleList = nil
        flushTicker = C_Timer.NewTicker(0, Tick)
        Tick(flushTicker)
    end)

    function AD._defer(h, why)
        why = why or "?"
        if not AD._pending[h] then AD._pending[h] = true end
        h._deferWhy = why
        local w = AD.stats.deferWhy
        w[why] = (w[why] or 0) + 1
    end
end

AD.LAZY_GROUPS = true
AD.PREWARM_ENABLED = true
do
    local PREWARM_BOSSES = 5
    local lazyQ, lazyForce, head, tail = {}, {}, 1, 0
    local lazyTicker

    local function Tick(t)
        local start = debugprofilestop()
        while head <= tail do
            local h = lazyQ[head]
            lazyQ[head] = nil
            head = head + 1
            local force = lazyForce[h]
            lazyForce[h] = nil
            if h._groupsDeferred and h.container and not h._destroyed
                and (force or h.frame:IsVisible()) then
                local t0 = debugprofilestop()
                h:_AddDeferredGroups()
                if force then
                    AD.stats.prewarmHandles = AD.stats.prewarmHandles + 1
                    AD.stats.prewarmMs = AD.stats.prewarmMs + (debugprofilestop() - t0)
                end
            end
            if debugprofilestop() - start >= AD.FLUSH_BUDGET_MS then return end
        end
        t:Cancel()
        if lazyTicker == t then lazyTicker = nil end
        lazyQ, head, tail = {}, 1, 0
    end

    function AD._QueueGroups(h, force)
        if not h._groupsDeferred or h._destroyed then return end
        if not force and not h.frame:IsVisible() then return end
        local cur = lazyForce[h]
        if cur ~= nil then
            if force then lazyForce[h] = true end
            return
        end
        lazyForce[h] = force and true or false
        tail = tail + 1
        lazyQ[tail] = h
        if not lazyTicker then lazyTicker = C_Timer.NewTicker(0, Tick) end
    end

    function AD.LazyQueueLength()
        return tail - head + 1
    end

    local prewarmZone = false

    function AD._PrewarmWanted(h)
        if not prewarmZone or not AD.PREWARM_ENABLED then return false end
        local u = h.unit
        if type(u) ~= "string" then return false end
        local b = tonumber(u:match("^boss(%d+)$"))
        if b then return b <= PREWARM_BOSSES end
        local r = tonumber(u:match("^raid(%d+)$"))
        if r then return IsInRaid() and r <= GetNumGroupMembers() end
        return false
    end

    local sweepQueued, sweepAfterRegen = false, false
    local function Sweep()
        sweepQueued = false
        local okI, inInstance, kind = pcall(IsInInstance)
        prewarmZone = okI and inInstance and (kind == "party" or kind == "raid" or kind == "scenario") or false
        if not prewarmZone or not AD.PREWARM_ENABLED or not AD.LAZY_GROUPS then return end
        if InCombatLockdown() then
            sweepAfterRegen = true
            return
        end
        local n = 0
        for h in pairs(AD._instances or {}) do
            if h._groupsDeferred and not h._destroyed and AD._PrewarmWanted(h) then
                n = n + 1
                AD._QueueGroups(h, true)
            end
        end
        if n > 0 then AD.stats.prewarmSweeps = AD.stats.prewarmSweeps + 1 end
    end

    local zone = CreateFrame("Frame")
    zone:RegisterEvent("PLAYER_ENTERING_WORLD")
    zone:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    zone:RegisterEvent("PLAYER_REGEN_ENABLED")
    zone:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_ENABLED" then
            if not sweepAfterRegen then return end
            sweepAfterRegen = false
        end
        if not sweepQueued then
            sweepQueued = true
            C_Timer.After(2, Sweep)
        end
    end)
end

local Handle = {}
Handle.__index = Handle

function Handle:GetFrame() return self.frame end
function Handle:SetPoint(...) self.frame:ClearAllPoints(); self.frame:SetPoint(...) end

function Handle:SetContainerLevel(lvl)
    if type(lvl) ~= "number" or self._hostLevel == lvl then return end
    self._hostLevel = lvl
    if self.host then
        pcall(function() self.host:SetFrameLevel(lvl) end)
        if self.container then pcall(function() self.container:SetFrameLevel(lvl) end) end
        self:Rebuild("level")
    end
end
function Handle:ClearAllPoints() self.frame:ClearAllPoints() end

function Handle:SetSize(w, h)
    self.config.size = w or self.config.size
    self.frame:SetSize(w or self.config.size, h or w or self.config.size)
end

function Handle:SetNum(n)
    if self.config.num == n then return end
    self.config.num = n
    if self._groupsDeferred then
        if not IsSlotMode(self.config) then ApplyLayout(self) end
        return
    end

    local c = self.container
    if c and c.SetAuraGroupMaxFrameCount and self._groupKeys and #self._groupKeys > 0 then
        local total = #self._groupKeys
        local allOK = true
        local flex = 0
        for _, key in ipairs(self._groupKeys) do
            if not FIXED_BUDGET[key] then flex = flex + 1 end
            local per = GroupBudget(self.config, key, flex, total)
            if not pcall(c.SetAuraGroupMaxFrameCount, c, key, per) then allOK = false end
        end
        if allOK then
            ApplyLayout(self)
            return
        end
    end

    self.records = nil
    self:Rebuild("num")
end

local COSMETIC_KEYS = {
    stackFont = true, durationFont = true, borderColor = true,
    effectColors = true, effectThickness = true, effectTexture = true,
    pandemicColor = true,
    blockBorderColor = true,
    glowColor = true,
    tooltip = true,
}

local LAYOUT_KEYS = {
    size = true, sizeH = true, border = true, spacing = true, orientation = true,
    numPerLine = true, spacingX = true, spacingY = true, anchor = true,
}

function Handle:Restyle()
    if self._groupsDeferred then
        self._restylePending = nil
        if self._parkKey and self._parkRecords then
            self._parkKey = ParkKey(self, self._parkRecords, IsSlotMode(self.config))
        end
        return
    end

    if InCombatLockdown() then
        self._restylePending = true
        return
    end

    if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
        self._restylePending = nil
        self:Rebuild("restyle-secret")
        return
    end

    self._restylePending = nil
    local n = #self.buttons
    for i = 1, n do
        local b = self.buttons[i]
        if b then pcall(StyleButton, self, b) end
    end

    if self._parkKey and self._parkRecords then
        self._parkKey = ParkKey(self, self._parkRecords, IsSlotMode(self.config))
    end
end

function Handle:ApplyLiveLayout()
    local c = self.container
    if not c then return true end
    if self._groupsDeferred then
        if not IsSlotMode(self.config) then ApplyLayout(self) end
        return true
    end
    if not c.SetAuraGroupLayout or not self._groupKeys or #self._groupKeys == 0 then
        return false
    end
    local gl = GroupLayout(self.config)
    for _, key in ipairs(self._groupKeys) do
        if not pcall(c.SetAuraGroupLayout, c, key, gl) then return false end
    end
    ApplyLayout(self)
    return true
end

function Handle:SetEffectClassColor(color)
    self._effClassColor = color
    self:RefreshEffectTint()
end

function Handle:RefreshEffectTint()
    local cfg = self.config
    if cfg.customStyle ~= "color" then return end
    local colors = cfg.effectColors
    if type(colors) ~= "table" or colors[1] ~= "class-color" then return end
    local r, g, b, a = ColorOr(self._effClassColor, 0.5, 0.5, 0.5, 1)
    for _, button in ipairs(self.buttons) do
        local tex = button.dfEffTex
        if tex then pcall(tex.SetVertexColor, tex, r, g, b, a) end
    end
end

function Handle:SetOptions(opts)
    if not opts then return end
    local newNum = opts.num
    local structural, cosmetic, layout = false, false, false
    self._sigs = self._sigs or {}
    for k, v in pairs(opts) do
        if k ~= "num" then
            local changed
            if type(v) == "table" then
                local sig = TableSig(v)
                changed = sig ~= self._sigs[k]
                self._sigs[k] = sig
            elseif self._sigs[k] ~= nil then
                self._sigs[k] = nil
                changed = true
            else
                changed = self.config[k] ~= v
            end
            if changed then
                if COSMETIC_KEYS[k] then
                    cosmetic = true
                elseif LAYOUT_KEYS[k] then
                    layout = true
                else
                    structural = true
                end
            end
            self.config[k] = v
        end
    end
    if structural then
        if newNum ~= nil then self.config.num = newNum end
        self.records = nil
        self:Rebuild("options")
        return
    end
    if newNum ~= nil then self:SetNum(newNum) end
    if layout and not self:ApplyLiveLayout() then
        self.records = nil
        self:Rebuild("options-layout")
        return
    end
    if cosmetic or layout then self:Restyle() end
end

function Handle:SetUnit(unit)
    if issecretvalue(unit) then return end
    if self.unit == unit then return end
    Trace(self, "換單位 %s → %s", self.unit, unit)
    self.unit = unit

    if not self.container or not unit then
        self:Rebuild(unit and "setunit-nocontainer" or "setunit-nil")
        return
    end

    if not pcall(function() self.container:SetUnit(unit) end) then
        Trace(self, "容器拒絕換單位 → 重建")
        self:Rebuild("setunit-refused")
        return
    end
    AD.stats.repoints = AD.stats.repoints + 1

    self._gateAssist, self._gateVisible, self._gateConnected = nil, nil, nil
    self._gateFaction = nil
    self:ApplyIdentityGate()

    self._enabledWhileVisible = false
    self:ReassertEnable()
    if not self._enabledWhileVisible then self:GateRefresh() end
end

function Handle:SetShown(shown)
    self.shown = shown and true or false
    self:_ApplyVisibility()
end

function Handle:_ApplyVisibility()
    local want = (self.shown ~= false) and not self._gateHidden and not self._cineLatched
    if self._traceWant ~= want then
        self._traceWant = want
        Trace(self, "%s（指示器=%s 身分閘藏=%s 過場鎖=%s）", want and "顯示" or "隱藏",
            self.shown ~= false and "開" or "關", self._gateHidden and "是" or "否",
            self._cineLatched and "是" or "否")
    end
    self.frame:SetShown(want)
    if self.container then pcall(function() self.container:SetShown(want) end) end
    if want and self._groupsDeferred then AD._QueueGroups(self) end
end

function Handle:_AddDeferredGroups()
    local host, c = self.host, self.container
    if not (self._groupsDeferred and host and c) then return end
    local records = self._parkRecords
    if not records then return end
    local slotMode = IsSlotMode(self.config)
    local inCombat = InCombatLockdown()

    if not AddGroups(self, host, c, records, slotMode, inCombat) then
        AD.stats.lazyCombatFail = AD.stats.lazyCombatFail + 1
        self._pendingGroups = true
        AD._defer(self, "lazy-combat")
        return
    end
    if inCombat then AD.stats.lazyCombatOK = AD.stats.lazyCombatOK + 1 end
    AD.stats.lazyAdds = AD.stats.lazyAdds + 1
    self._groupsDeferred, self._pendingGroups = nil, nil
    host._adShell = nil
    self._parkKey = ParkKey(self, records, slotMode)

    local okE, errE = pcall(function() c:SetEnabled(true) end)
    if not okE and self._errors then self._errors[#self._errors + 1] = "SetEnabled: " .. tostring(errE) end
    self._enabledWhileVisible = false
    if self.frame:IsVisible() then
        self:ReassertEnable()
        if not self._enabledWhileVisible then self:GateRefresh() end
    end
end

function Handle:SetEnabled(enabled)
    enabled = enabled and true or false
    if self.enabled == enabled and self.container then return end
    self.enabled = enabled
    self:Rebuild(enabled and "enable" or "disable")
end

function Handle:Rebuild(why)
    Build(self, why or "rebuild")
end

AD.BOUNCE_IN_COMBAT = false
AD.stats.combatBounces = 0

local function BounceInCombat()
    return AD.BOUNCE_IN_COMBAT == true or (CellDB ~= nil and CellDB["auraBounceInCombat"] == true)
end
AD.BounceInCombat = BounceInCombat

local function CombatGateOpen(self)
    return not InCombatLockdown() or (BounceInCombat() and self.host ~= nil)
end

function Handle:ReassertEnable()
    if self._groupsDeferred then
        AD._QueueGroups(self)
        return
    end
    if not CombatGateOpen(self) then return end
    local c = self.container
    if not c then return end
    if not self.frame:IsVisible() then return end
    if self._enabledWhileVisible then return end
    self._enabledWhileVisible = true
    Trace(self, "顯示後重新啟用＋彈跳")
    pcall(function() c:SetEnabled(true) end)
    local host = self.host
    if host then
        if InCombatLockdown() then AD.stats.combatBounces = AD.stats.combatBounces + 1 end
        pcall(function() host:Hide(); host:Show() end)
    else
        pcall(function() c:Hide(); c:Show() end)
    end
end

function Handle:GateRefresh()
    local c = self.container
    if not c then return end
    if self._groupsDeferred then
        AD._QueueGroups(self)
        return
    end
    if not CombatGateOpen(self) then
        Trace(self, "重讀：戰鬥中只能標記，脫戰補彈")
        self._pendingGateKick = true
        AD._defer(self, "gatekick")
        if type(c.UpdateAllAuras) == "function" then pcall(function() c:UpdateAllAuras() end) end
        return
    end
    local host = self.host
    Trace(self, "重讀：彈跳%s%s", host and "宿主框" or "容器（無宿主，可能被拒）",
        self.frame:IsVisible() and "" or "（框不可見，OnShow 不會觸發）")
    if host then
        if InCombatLockdown() then AD.stats.combatBounces = AD.stats.combatBounces + 1 end
        pcall(function() host:Hide(); host:Show() end)
    else
        pcall(function() c:Hide(); c:Show() end)
    end
end

function Handle:_NoteGateRecovery(can)
    local was = self._gateAssist
    self._gateAssist = can and true or false
    return was == false and self._gateAssist
end

function Handle:ApplyIdentityGate()
    local hide, recovered = false, false

    if self._gateVulnerable or self._gateSourceRelative or self._gateCFDependent then
        local unit = self.unit
        if type(unit) == "string" and UnitExists(unit) then
            local isOwn = unit == "player"
            if not isOwn then
                isOwn = SameUnit(unit, "player") ~= false
            end

            do
                local okC, conn = pcall(UnitIsConnected, unit)
                if okC and not issecretvalue(conn) then
                    local was = self._gateConnected
                    self._gateConnected = conn and true or false
                    if was == false and self._gateConnected then recovered = true end
                    if not conn and (not isOwn or GATE_FAIL_CLOSED) then hide = true end
                end
            end

            if self._gateVulnerable or self._gateCFDependent then
                local ok, can = pcall(UnitCanAssist, "player", unit)
                if ok then
                    if issecretvalue(can) then can = true end
                    if self:_NoteGateRecovery(can) then recovered = true end
                    if not can and (not isOwn or GATE_FAIL_CLOSED) then hide = true end
                end
            end

            if (self._gateVulnerable or self._gateCFDependent) and not isOwn then
                local same
                local okF, mine = pcall(UnitFactionGroup, "player")
                local okU, theirs = pcall(UnitFactionGroup, unit)
                if okF and okU and not IsInInstance()
                    and not issecretvalue(mine) and not issecretvalue(theirs)
                    and type(mine) == "string" and type(theirs) == "string"
                    and mine ~= "Neutral" and theirs ~= "Neutral" then
                    same = mine == theirs
                end
                local was = self._gateFaction
                self._gateFaction = same
                if was == false and same ~= false then recovered = true end
                if same == false then hide = true end
            end

            if self._gateSourceRelative or self._gateVulnerable or self._gateCFDependent then
                local okV, vis = pcall(UnitIsVisible, unit)
                if okV and not issecretvalue(vis) then
                    local was = self._gateVisible
                    self._gateVisible = vis and true or false
                    if was == false and self._gateVisible then recovered = true end
                    if not vis and (not isOwn or GATE_FAIL_CLOSED) then hide = true end
                end
            end
        end
    end

    local newHidden = hide or nil
    if self._gateHidden ~= newHidden then
        self._gateHidden = newHidden
        self:_ApplyVisibility()
    end

    if recovered then
        Trace(self, "身分閘恢復（assist／visible 回來）→ 重讀")
        if self._cineLatched then
            self._cineLatched = nil
            self:_ApplyVisibility()
        end
        self:GateRefresh()
    end
end

function Handle:Destroy()
    Trace(self, "銷毀")
    self._destroyed = true
    self._pendingBuild = nil
    AD._pending[self] = nil
    if AD._instances then AD._instances[self] = nil end
    ParkOrDiscard(self)
    self.frame:Hide()
end

local rebuildAllTimer
local function RebuildAllSoon(why)
    if rebuildAllTimer then return end
    rebuildAllTimer = true
    C_Timer.After(0.3, function()
        rebuildAllTimer = nil
        if InCombatLockdown() then return end
        for h in pairs(AD._instances or {}) do
            h:Rebuild(why)
        end
    end)
end

function AD.RefreshDispelPalette()
    RebuildAllSoon("palette")
end

function AD.RefreshDurationFormat()
    RebuildAllSoon("timeformat")
end

function AD.Create(parent, config)
    if not AD.IsSupported() then return nil end
    config = config or {}
    config.num = config.num or 3
    config.size = config.size or 22
    config.border = config.border or 1
    config.spacing = config.spacing or 2
    if config.tooltip == nil then config.tooltip = false end

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(config.size, config.size)

    local handle = setmetatable({
        frame = frame,
        config = config,
        buttons = {},
        enabled = true,
        shown = true,
    }, Handle)

    AD._instances = AD._instances or {}
    AD._instances[handle] = true

    return handle
end

do
    local watcher = CreateFrame("Frame")
    for _, e in ipairs({
        "UNIT_FACTION", "UNIT_PHASE", "UNIT_NAME_UPDATE",
        "PARTY_MEMBER_ENABLE", "PARTY_MEMBER_DISABLE", "GROUP_ROSTER_UPDATE",
        "UNIT_CONNECTION",
        "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
        "CINEMATIC_START", "CINEMATIC_STOP", "PLAY_MOVIE", "STOP_MOVIE",
        "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE", "UNIT_PET",
        "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "ENCOUNTER_START",
    }) do
        watcher:RegisterEvent(e)
    end

    local queued
    local function Sweep()
        queued = nil
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and (h._gateVulnerable or h._gateSourceRelative or h._gateCFDependent) then
                pcall(function() h:ApplyIdentityGate() end)
            end
        end
    end
    AD.GateSweep = Sweep

    local function SetLatch(h, on)
        on = on or nil
        if h._cineLatched == on then return end
        h._cineLatched = on
        pcall(function() h:_ApplyVisibility() end)
    end

    local function LatchAll()
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and h._gateVulnerable then SetLatch(h, true) end
        end
    end

    local function UnlatchAll(assistOnly)
        for h in pairs(AD._instances or {}) do
            if h._cineLatched and (not assistOnly or h._gateAssist ~= false) then
                SetLatch(h, nil)
            end
        end
    end

    local vehQueued
    local function VehicleSettle(final)
        if final then vehQueued = nil end
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and h.container
                and (h._gateVulnerable or h._gateSourceRelative or h._gateCFDependent) then
                if h._cineLatched then SetLatch(h, nil) end
                pcall(function() h:ApplyIdentityGate() end)
                h:GateRefresh()
            end
        end
    end

    local function VehicleTransition(event, unit)
        local okA, canA = pcall(UnitCanAssist, "player", unit)
        AD._gateVehicleLog = ("%s unit=%s assist=%s t=%.1f"):format(
            tostring(event), tostring(unit),
            okA and (issecretvalue(canA) and "secret" or tostring(canA)) or "err",
            GetTime())

        local latch = not InCombatLockdown()
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and h._gateVulnerable and SameUnit(h.unit, unit) then
                pcall(function() h:ApplyIdentityGate() end)
                if latch then SetLatch(h, true) end
            end
        end

        if not vehQueued then
            vehQueued = true
            C_Timer.After(1, function() VehicleSettle(false) end)
            C_Timer.After(3, function() VehicleSettle(true) end)
        end
    end

    AD.SETTLE_ENABLED = true

    -- If a post-fight icon then sticks while 戰後補彈 keeps counting, the claim is
    AD.SETTLE_CHEAP = false
    local SETTLE_DELAY = 1
    local SETTLE_THROTTLE = 3
    local SETTLE_PER_TICK = 10

    local settleQueued, settleLast, settleTicker = nil, 0, nil

    -- suppressed the pass -- `跳過` in /cab stats counts exactly that, so widen it then.
    local sawSecret = false

    local function AurasSecret()
        local fn = C_Secrets and C_Secrets.ShouldAurasBeSecret
        if not fn then return false end
        local ok, v = pcall(fn)
        return ok and v == true
    end

    local function SettlePass()
        settleQueued = nil
        sawSecret = false
        if not AD.SETTLE_ENABLED then return end
        if InCombatLockdown() then return end
        settleLast = GetTime()

        local list, n = {}, 0
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and h.container and h.frame:IsVisible()
                and (h._gateVulnerable or h._gateSourceRelative or h._gateCFDependent) then
                n = n + 1
                list[n] = h
            end
        end
        if n == 0 then return end
        AD.stats.settles = AD.stats.settles + 1

        if settleTicker then settleTicker:Cancel() end
        local i = 0
        settleTicker = C_Timer.NewTicker(0, function(t)
            for _ = 1, SETTLE_PER_TICK do
                i = i + 1
                if i > n then
                    t:Cancel()
                    if settleTicker == t then settleTicker = nil end
                    return
                end
                local h = list[i]
                if not h._destroyed and h.container then
                    if h._cineLatched then SetLatch(h, nil) end
                    pcall(function() h:ApplyIdentityGate() end)
                    Trace(h, "戰後補彈（%s）", AD.SETTLE_CHEAP and "只標髒" or "彈跳")
                    if AD.SETTLE_CHEAP then
                        local c = h.container
                        if c then pcall(function() c:UpdateAllAuras() end) end
                    else
                        h:GateRefresh()
                    end
                    AD.stats.settleBounced = AD.stats.settleBounced + 1
                end
            end
        end)
    end

    watcher:SetScript("OnEvent", function(_, event, unit)
        if event == "CINEMATIC_START" or event == "PLAY_MOVIE" then
            LatchAll()
            return
        end

        if event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE"
            or event == "UNIT_PET" then
            if event == "UNIT_PET" then
                local okV, inv = pcall(UnitInVehicle, unit)
                if not okV or issecretvalue(inv) or inv ~= true then return end
            end
            VehicleTransition(event, unit)
            return
        end

        if event == "PLAYER_REGEN_DISABLED" or event == "ENCOUNTER_START" then
            if AurasSecret() then sawSecret = true end
            return
        end

        if event == "PLAYER_REGEN_ENABLED" then
            if AurasSecret() then sawSecret = true end
            if not sawSecret then
                AD.stats.settleSkipped = AD.stats.settleSkipped + 1
                return
            end
            if not settleQueued then
                settleQueued = true
                local wait, since = SETTLE_DELAY, GetTime() - settleLast
                if since < SETTLE_THROTTLE then wait = math.max(wait, SETTLE_THROTTLE - since) end
                C_Timer.After(wait, SettlePass)
            end
            return
        end

        if not queued then
            queued = true
            C_Timer.After(0.05, Sweep)
        end

        if event == "CINEMATIC_STOP" or event == "STOP_MOVIE" then
            Sweep()
            UnlatchAll(true)
            if GATE_FAIL_CLOSED then
                C_Timer.After(3, Sweep)
            else
                C_Timer.After(3, function() UnlatchAll(false) end)
            end
        elseif event == "PLAYER_ENTERING_WORLD" then
            C_Timer.After(2, Sweep)
            C_Timer.After(6, Sweep)
        end
    end)
end

function AD.Test(filter, cf, minimal)
    if filter and AuraUtil and AuraUtil.IsValidFilterString and not AuraUtil.IsValidFilterString(filter) then
        AD.Say("invalid filter string:", filter)
        return
    end
    local n = 0
    for h in pairs(AD._instances or {}) do
        if not h.config.mode then
            h._testMinimal = (filter and minimal) or nil
            if filter then
                h.records = { { key = "test", filter = filter, candidateFilters = cf } }
            else
                h.records = nil
            end
            h:Rebuild("test")
            n = n + 1
        end
    end
    local cfDesc = ""
    if cf then
        local keys = {}
        for k, v in pairs(cf) do
            if type(v) == "table" then
                local inner = {}
                for ik in pairs(v) do inner[#inner + 1] = tostring(ik) end
                table.sort(inner)
                v = "{" .. table.concat(inner, ",") .. "}"
            end
            keys[#keys + 1] = k .. "=" .. tostring(v)
        end
        cfDesc = " cf{" .. table.concat(keys, ",") .. "}"
    end
    AD.Say("central containers -> " .. (filter and (filter .. cfDesc) or "(restored to normal records)") .. " (" .. n .. " rebuilt; OOC only)")
end

local MyDispelTypes = ACC.GetMyDispelTypes

local TEST_STEPS = {
    { f = "HARMFUL", minimal = true,                desc = "第1步 最小渲染(只綁icon):任何減益都該亮" },
    { f = "HARMFUL",                                desc = "第2步 完整樣式:第1亮這步不亮=樣式綁定壞" },
    { f = "HARMFUL|RAID_PLAYER_DISPELLABLE",        desc = "第3步 可驅散token:可驅散減益該亮。設好後開打,看戰鬥中會不會整排消失(跟第6步對照)" },
    { f = "HARMFUL", cf = { isBossOrRoleAura = false },
                                                    desc = "第4步 布林false旗標:跟第2步同,不亮=布林false壞" },
    { f = "HARMFUL|RAID_PLAYER_DISPELLABLE|!RAID",  desc = "第5步 !RAID抵銷:第3步亮這步不亮=RAID抵銷確認" },
    { f = "HARMFUL", cfFn = MyDispelTypes, cfKey = "includeDispelTypes",
                                                    desc = "第6步 驅散學派cf(第3步的對照組):同樣開打,第3步戰鬥中掉、這步還在=token在戰鬥中失效" },
    { f = nil,                                      desc = "已恢復正常5組filter(再按一次回到第1步)" },
}
local testStep = 0
local function StepTest()
    testStep = testStep % #TEST_STEPS + 1
    local s = TEST_STEPS[testStep]
    local cf = s.cf
    if s.cfFn then
        local v = s.cfFn()
        if not v then
            AD.Say("[測試] 這個專精沒有可驅散學派,第" .. testStep .. "步跳過(不改動容器)")
            return
        end
        cf = { [s.cfKey] = v }
    end
    AD.Test(s.f, cf, s.minimal)
    AD.Say("[測試 " .. testStep .. "/" .. #TEST_STEPS .. "] " .. s.desc)
    if C_Timer and C_Timer.After then
        C_Timer.After(1.5, function()
            for h in pairs(AD._instances or {}) do
                if not h.config.mode and h._errors and #h._errors > 0 then
                    for _, e in ipairs(h._errors) do AD.Say("[錯誤] " .. e) end
                    return
                end
            end
        end)
    end
end

-- 玩家自己下的 /cab 指令：只進除錯主控台的光環分類（視窗會自己打開），不印聊天框
local function p(...)
    AD.Say(...)
end

function AD.Debug()
    p("Cell.isMidnight =", tostring(Cell.isMidnight))
    p("IsSupported() =", tostring(AD.IsSupported()))

    local toc = select(4, GetBuildInfo())
    p("TOC build =", tostring(toc))
    p("AuraUtil.IsValidFilterString =", tostring(AuraUtil and AuraUtil.IsValidFilterString ~= nil))
    local okF, frame = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    p("CreateFrame(AuraContainer, CustomAuraContainerTemplate) ok =", tostring(okF),
        "AddAuraGroup fn =", tostring(okF and frame and type(frame.AddAuraGroup) == "function"))

    if AuraUtil and AuraUtil.IsValidFilterString then
        for _, rec in ipairs(BuildRecords({})) do
            p("filter valid?", rec.key, (rec.filter:gsub("|", "||")), "->",
                tostring(AuraUtil.IsValidFilterString(rec.filter)))
        end
        p("filter valid?", "HELPFUL||PLAYER", "->", tostring(AuraUtil.IsValidFilterString("HELPFUL|PLAYER")))
        p("filter valid?", "HELPFUL||!PLAYER", "->", tostring(AuraUtil.IsValidFilterString("HELPFUL|!PLAYER")))
    end

    local anyRejected = false
    for f, n in pairs(AD.rejectedFilters) do
        anyRejected = true
        p(("|cffff5555REJECTED FILTER|r %s (x%d) -- any display relying on it fell back or went empty")
            :format((f:gsub("|", "||")), n))
    end
    if not anyRejected then p("rejected filters: none") end

    local total, built, visible, shown = 0, 0, 0, 0
    local samples = 0
    for h in pairs(AD._instances or {}) do
        total = total + 1
        if h.container then built = built + 1 end
        local vis = h.frame:IsVisible()
        if vis then visible = visible + 1 end
        if h.container and h.container:IsVisible() then shown = shown + 1 end
        if vis and h.container then
            samples = samples + 1
            p(("VISIBLE unit=%s mode=%s enabled=%s groupsAdded=%s initCount=%s ewv=%s buttons=%d%s")
                :format(tostring(h.unit), tostring(h._modeDbg), tostring(h.enabled), tostring(h._groupsAdded),
                    tostring(h._initCount), tostring(h._enabledWhileVisible), #h.buttons,
                    h._groupsDeferred and " SHELL(groups pending)" or ""))
            local fw, fh = h.frame:GetSize()
            local fx, fy = h.frame:GetCenter()
            p(("   anchorFrame size=%.1fx%.1f center=%s,%s")
                :format(tonumber(fw) or -1, tonumber(fh) or -1,
                    fx and string.format("%.0f", fx) or "nil", fy and string.format("%.0f", fy) or "nil"))
            if h._recordInfo then
                for _, ri in ipairs(h._recordInfo) do p("   filter:", (ri:gsub("|", "||"))) end
            end
            if h._errors and #h._errors > 0 then
                for _, e in ipairs(h._errors) do p("   ERR:", e) end
            end
        end
    end
    p(("totals: instances=%d built=%d frameVisible=%d containerVisible=%d"):format(total, built, visible, shown))
    if samples == 0 then p("!! no VISIBLE container-backed instance found -- stand in a group with debuffs and retry") end
end

local function FindOwnerButton(frame)
    local f = frame
    for _ = 1, 8 do
        if not f then return nil end
        if rawget(f, "_containerIndicators") ~= nil or f._containerIndicators then return f end
        f = f:GetParent()
    end
    return nil
end

function AD.Ghosts()
    local total, orphans, disposeFails, unowned = 0, 0, 0, 0
    for h in pairs(AD._instances or {}) do
        total = total + 1
        local mode = tostring(h.config and h.config.mode or "important")

        if h._disposeFailed then
            disposeFails = disposeFails + 1
            p(("DISPOSE-FAILED x%d unit=%s mode=%s -- host survived Hide()/SetParent(nil)")
                :format(h._disposeFailed, tostring(h.unit), mode))
        end
        if h._pendingBuild then
            p(("PENDING-BUILD unit=%s mode=%s why=%s -- queued until combat ends")
                :format(tostring(h.unit), mode, tostring(h._deferWhy)))
        end

        local btn = FindOwnerButton(h.frame)
        if not btn then
            if h.container and h.frame:IsShown() then
                unowned = unowned + 1
                p(("UNATTRIBUTED unit=%s mode=%s parent=%s -- no owning button found")
                    :format(tostring(h.unit), mode, tostring(h.frame:GetParent() and h.frame:GetParent():GetName() or "?")))
            end
        else
            local owned = false
            for _, ind in ipairs(btn._containerIndicators or {}) do
                if ind.container == h or ind.highlightContainer == h then owned = true break end
            end
            if not owned and h.container then
                orphans = orphans + 1
                p(("ORPHAN unit=%s mode=%s shown=%s button=%s")
                    :format(tostring(h.unit), mode, tostring(h.frame:IsShown()), tostring(btn:GetName() or "?")))
            end
        end
    end
    p(("ghost check: %d live orphans, %d unattributed, %d dispose-failed, %d handles total")
        :format(orphans, unowned, disposeFails, total))
end

local function ResolveInspectUnit(unitToken)
    local onScreen = {}
    for h in pairs(AD._instances or {}) do
        if type(h.unit) == "string" and not h._destroyed then
            local btn = FindOwnerButton(h.frame)
            onScreen[h.unit] = onScreen[h.unit] or (btn ~= nil and btn:IsVisible() == true)
        end
    end
    local best, bestScore = unitToken, -1
    for u, visible in pairs(onScreen) do
        if SameUnit(u, unitToken) then
            local isGroupToken = u == "player" or strfind(u, "^raid%d+$") or strfind(u, "^party%d+$")
            local score = (visible and 4 or 0) + (isGroupToken and 2 or 0) + (u == unitToken and 1 or 0)
            if score > bestScore then best, bestScore = u, score end
        end
    end
    return best
end

local function PrintManualIcons(unitToken, truthIcons)
    local seen = {}
    for h in pairs(AD._instances or {}) do
        local btn = h.unit == unitToken and not h._destroyed and FindOwnerButton(h.frame)
        if btn and not seen[btn] then
            seen[btn] = true
            local cc = btn.indicators and btn.indicators.crowdControls
            local descs = {}
            for i = 1, cc and #cc or 0 do
                if cc[i]:IsShown() and cc[i].icon then
                    local id = cc[i].icon:GetTexture()
                    local desc = issecretvalue(id) and "(秘密)" or tostring(id)
                    for _, a in pairs(btn._debuffs_cache or {}) do
                        if not issecretvalue(id) and not issecretvalue(a.icon) and a.icon == id
                            and not issecretvalue(a.name) and not issecretvalue(a.spellId) then
                            desc = ("%s(%s) icon=%s"):format(tostring(a.name), tostring(a.spellId), tostring(id))
                            break
                        end
                    end
                    if not issecretvalue(id) and not truthIcons[id] then
                        desc = desc .. "＝單位身上沒有這個圖示（殘影）"
                    end
                    descs[#descs + 1] = desc
                end
            end
            p(("手動路｜%s 群體控制亮著 %d 顆%s｜漏掉光環變動待補掃=%s"):format(tostring(btn:GetName()), #descs,
                #descs > 0 and ("：" .. table.concat(descs, "、")) or "", tostring(btn._auraScanMissed or false)))
        end
    end
end

-- print as "(秘密)"). The filter string is evaluated, candidateFilters are not: there is no
local function ScanAuras(unit, filter)
    local out = {}
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return out, "API 不存在" end
    for i = 1, 40 do
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, filter)
        if not ok then return out, "讀取被拒（" .. tostring(a) .. "）" end
        if a == nil then break end
        local function v(x) if issecretvalue(x) then return nil end return x end
        local remain
        local exp, dur = v(a.expirationTime), v(a.duration)
        if exp and dur then remain = (exp > 0 and dur > 0) and math.max(0, exp - GetTime()) or -1 end
        out[#out + 1] = {
            name = v(a.name), spellId = v(a.spellId), dispel = v(a.dispelName),
            icon = v(a.icon), remain = remain, secret = v(a.name) == nil,
        }
    end
    return out
end

local function AuraLine(a)
    if a.secret then return "(秘密，戰鬥中讀不到)" end
    local r = a.remain == nil and "?" or (a.remain < 0 and "永久" or ("%.0f秒"):format(a.remain))
    return ("%s(%s) 驅散=%s 剩=%s icon=%s"):format(tostring(a.name), tostring(a.spellId),
        tostring(a.dispel or "無"), r, tostring(a.icon))
end

function AD.Inspect(unitToken)
    unitToken = unitToken or "player"
    local asked = unitToken
    unitToken = ResolveInspectUnit(unitToken)
    local okName, uname = pcall(UnitName, unitToken)
    if not okName or issecretvalue(uname) then uname = nil end
    p(("=== inspect %s%s（%s）%s ==="):format(asked, asked ~= unitToken and (" → " .. unitToken) or "",
        tostring(uname or "?"), InCombatLockdown() and " ⚠ 戰鬥中，光環內容大多讀不到，脫戰再打一次" or ""))

    local truthIcons = {}
    for _, f in ipairs({ "HARMFUL", "HELPFUL" }) do
        local list, err = ScanAuras(unitToken, f)
        p(("  實際%s %d 個%s"):format(f == "HARMFUL" and "減益" or "增益", #list, err and ("｜" .. err) or ""))
        for _, a in ipairs(list) do
            p("    · " .. AuraLine(a))
            if a.icon then truthIcons[a.icon] = a end
        end
    end
    if AD._gateVehicleLog then p("最近一次載具轉場：" .. AD._gateVehicleLog) end
    PrintManualIcons(unitToken, truthIcons)
    local n = 0
    for h in pairs(AD._instances or {}) do
        if h.unit == unitToken then
            n = n + 1
            local cfg = h.config or {}
            local ids = cfg.spellIDs
            local idCount = 0
            if type(ids) == "table" then for _ in pairs(ids) do idCount = idCount + 1 end end

            p(("--- handle #%d mode=%s%s shown=%s built=%s buttons=%d")
                :format(n, tostring(cfg.mode or "important"),
                    cfg.customStyle and ("/" .. cfg.customStyle .. (IsSlotMode(cfg) and " slot" or "")) or "",
                    tostring(h.frame:IsShown()),
                    tostring(h.container ~= nil) .. (h._groupsDeferred and "（空殼，群組等首次顯示）" or ""),
                    #h.buttons))
            p(("    parent=%s size=%s num=%s castBy=%s")
                :format(tostring(h.frame:GetParent() and h.frame:GetParent():GetName() or "?"),
                    tostring(cfg.size), tostring(cfg.num), tostring(cfg.castBy)))
            p(("    spellIDs=%d  showDuration=%s  durFmt=%s")
                :format(idCount, tostring(cfg.showDuration),
                    tostring(ACC.GetDurationFormatter(cfg.showDuration) and true or false)))
            for _, ri in ipairs(h._recordInfo or {}) do p("    record:", (ri:gsub("|", "||"))) end
            if h._recordInfo and #h._recordInfo == 0 then p("    record: (none -- container shows nothing)") end

            -- 卡住判定：畫面上亮著幾顆 vs 這些 filter 字串在單位身上實際對得到幾顆。
            -- candidateFilters 只會再刪，不會加，所以「亮的 > 對得到的」就一定有殘影。
            local c = h.container
            local function q(fn, ...)
                if not c or type(c[fn]) ~= "function" then return "?" end
                local ok, a = pcall(c[fn], c, ...)
                if not ok then return "拒" end
                return TraceArg(a)
            end
            p(("    容器：unit=%s visible=%s enabled=%s｜框 visible=%s｜重讀閂=%s 待補彈=%s 待建=%s")
                :format(q("GetUnit"), q("IsVisible"), q("IsEnabled"), tostring(h.frame:IsVisible()),
                    tostring(h._enabledWhileVisible), tostring(h._pendingGateKick or false),
                    tostring(h._pendingBuild or false)))
            if c and q("GetUnit") ~= "?" and q("GetUnit") ~= "拒" and q("GetUnit") ~= "(秘密)"
                and q("GetUnit") ~= tostring(h.unit) then
                p(("    ⚠ 容器綁的單位（%s）跟 Cell 以為的（%s）不同 —— 畫的是別人的光環")
                    :format(q("GetUnit"), tostring(h.unit)))
            end
            local lit, unknown, litIcons = 0, 0, {}
            for _, b in ipairs(h.buttons or {}) do
                local okS, shown = pcall(b.IsVisible, b)
                if not okS or issecretvalue(shown) then
                    unknown = unknown + 1
                elseif shown then
                    lit = lit + 1
                    local tex = b.dfIcon
                    if tex then
                        local okT, id = pcall(tex.GetTexture, tex)
                        litIcons[#litIcons + 1] = (okT and not issecretvalue(id)) and id or "(秘密)"
                    end
                end
            end
            local expect, expectSecret, expectErr = 0, false, false
            for _, rf in ipairs(h._recordFilters or {}) do
                local list, err = ScanAuras(unitToken, rf.filter)
                local names = {}
                for _, a in ipairs(list) do
                    if a.secret then expectSecret = true end
                    names[#names + 1] = a.secret and "?" or tostring(a.name)
                end
                expect = expect + #list
                if err then expectErr = true end
                p(("    對得到 %s：%d 顆%s%s%s"):format(rf.key, #list, rf.cf and "（未計 cf，實際可能更少）" or "",
                    #names > 0 and (" " .. table.concat(names, "、")) or "", err and ("｜" .. err) or ""))
            end
            local iconDesc = {}
            for _, id in ipairs(litIcons) do
                local a = truthIcons[id]
                iconDesc[#iconDesc + 1] = a and (tostring(a.name) .. "(" .. tostring(a.spellId) .. ")")
                    or (tostring(id) .. (id ~= "(秘密)" and "＝單位身上沒有這個圖示" or ""))
            end
            p(("    亮著 %d 顆%s%s"):format(lit, unknown > 0 and ("（另 %d 顆讀不到）"):format(unknown) or "",
                #iconDesc > 0 and ("：" .. table.concat(iconDesc, "、")) or ""))
            local stuck = not expectSecret and not expectErr and not InCombatLockdown() and lit > expect
            if stuck then
                p(("    ⚠⚠ 卡住：亮著 %d 顆，但 filter 對得到的只有 %d 顆 —— 多出來的是殘影。先別 reload，把整段貼出來；/cell aura gate 可以手動解")
                    :format(lit, expect))
            end
            -- 時間線只印有東西亮著的列，不然一個按鈕十幾個容器會把聊天框洗掉
            if h._trace and (lit > 0 or unknown > 0 or stuck) then
                p("    時間線（舊→新）：")
                local head = h._traceHead or 0
                for i = 1, TRACE_MAX do
                    local line = h._trace[(head + i - 1) % TRACE_MAX + 1]
                    if line then p("      " .. line) end
                end
            end
            if h._gateVulnerable or h._gateSourceRelative or h._gateCFDependent then
                p(("    身分閘：白名單依賴=%s 來源依賴=%s cf依賴=%s assist=%s visible=%s connected=%s 同陣營=%s 隱藏=%s 失效方向=%s")
                    :format(tostring(h._gateVulnerable or false), tostring(h._gateSourceRelative or false),
                        tostring(h._gateCFDependent or false),
                        tostring(h._gateAssist), tostring(h._gateVisible), tostring(h._gateConnected),
                        tostring(h._gateFaction),
                        tostring(h._gateHidden or false),
                        GATE_FAIL_CLOSED and "隱藏(fail-closed)" or "顯示(fail-open)"))
            end
            if h.container and h.container.GetFlowLayoutAnchorPoint and not IsSlotMode(cfg) then
                local c = h.container
                local function g(fn) local ok, a, b = pcall(fn, c); if not ok then return "?" end
                    return b ~= nil and (tostring(a) .. "," .. tostring(b)) or tostring(a) end
                local d = c._acFlowDbg or {}
                p(("    flow：orient=%s → anchor=%s axis=%s growth=%s maxline=%s")
                    :format(tostring(d.orientation),
                        g(c.GetFlowLayoutAnchorPoint), g(c.GetFlowLayoutAxis),
                        g(c.GetFlowLayoutGrowthDirection), g(c.GetFlowLayoutMaximumLineSize)))
                p(("        set{axis=%s growth=%s anchor=%s maxline=%s} AnchorUtil.FlowDirection=%s")
                    :format(tostring(d.axis), tostring(d.growth), tostring(d.anchor), tostring(d.maxline),
                        tostring(AnchorUtil and AnchorUtil.FlowDirection ~= nil)))
            end
            for _, e in ipairs(h._errors or {}) do p("    ERR:", e) end
        end
    end
    if n == 0 then p("no container handles bound to unit " .. tostring(unitToken)) end
end

local function RectKey(f)
    local l, b = f:GetLeft(), f:GetBottom()
    local w, h = f:GetWidth(), f:GetHeight()
    if not (l and b and w and h) then return nil end
    return ("%d,%d %dx%d"):format(l + 0.5, b + 0.5, w + 0.5, h + 0.5)
end

function AD.Overdraw(unitToken)
    unitToken = unitToken or "player"
    local byRect, rows = {}, {}
    local buttons, empties, live = 0, 0, 0

    for h in pairs(AD._instances or {}) do
        if h.unit == unitToken then
            local cfg = h.config or {}
            local mode = tostring(cfg.mode or "important")
            local recs = h._recordInfo and #h._recordInfo or 0
            buttons = buttons + #h.buttons
            if h.container then live = live + 1 end
            if h.container and recs == 0 then empties = empties + 1 end

            local key = h.frame and RectKey(h.frame) or nil
            if key then
                byRect[key] = byRect[key] or {}
                tinsert(byRect[key], mode)
            end
            tinsert(rows, ("  %-10s rect=%-18s groups=%d buttons=%d init=%s num=%s")
                :format(mode, tostring(key), recs, #h.buttons, tostring(h._initCount), tostring(cfg.num)))
        end
    end

    p("=== containers on " .. tostring(unitToken) .. " ===")
    for _, r in ipairs(rows) do p(r) end

    local collisions = 0
    for key, modes in pairs(byRect) do
        if #modes > 1 then
            collisions = collisions + 1
            p(("|cffff5555OVERLAP|r rect=%s <- %s"):format(key, table.concat(modes, " + ")))
        end
    end

    p(("totals: %d live containers, %d with NO groups (pure waste), %d AuraButtons allocated, %d overlapping rects")
        :format(live, empties, buttons, collisions))

    local gLive, gEmpty, gButtons = 0, 0, 0
    for h in pairs(AD._instances or {}) do
        if h.container then
            gLive = gLive + 1
            gButtons = gButtons + #h.buttons
            if not h._recordInfo or #h._recordInfo == 0 then gEmpty = gEmpty + 1 end
        end
    end
    p(("ACCOUNT-WIDE: %d live containers, %d recordless, %d AuraButtons"):format(gLive, gEmpty, gButtons))
end

function AD.BounceAll()
    if AD.GateSweep then AD.GateSweep() end
    local n = 0
    for h in pairs(AD._instances or {}) do
        if not h._destroyed and h.container then
            n = n + 1
            h:GateRefresh()
        end
    end
    return n
end

AD._probe = {
    anim = false,
    animMarks = setmetatable({}, { __mode = "k" }),
    animButtons = 0,
    animLateOk = 0,
    animLateFail = 0,
    b2 = { builds = 0, fresh = 0, failed = 0, errs = 0, ms = 0, maxMs = 0, blocked = 0, funcs = {} },
}
do
    local P = AD._probe
    local function say(s) AD.Say(s) end

    local function NoteErr(handle, tag, err)
        local e = handle and handle._errors
        if e and #e < 6 then e[#e + 1] = "probe " .. tag .. ": " .. tostring(err) end
    end

    local function FuncList(set)
        local t = {}
        for fn in pairs(set) do t[#t + 1] = fn end
        table.sort(t)
        if #t > 5 then
            for i = #t, 6, -1 do t[i] = nil end
            t[6] = "…"
        end
        return #t > 0 and ("（" .. table.concat(t, "、") .. "）") or ""
    end

    local function Marker(parent, point, r, g, b)
        local t = parent:CreateTexture(nil, "OVERLAY", nil, 7)
        t:SetSize(4, 4)
        t:SetPoint(point, parent, point, 0, 0)
        t:SetColorTexture(r, g, b, 1)
        return t
    end

    local function SlideGroup(tex, dx)
        local ag = tex:CreateAnimationGroup()
        ag:SetLooping("REPEAT")
        local a = ag:CreateAnimation("Translation")
        a:SetOffset(dx, 0)
        a:SetDuration(1)
        return ag
    end

    function P.MarkButton(handle, button, size)
        if button._adProbeMarked then return end
        button._adProbeMarked = true
        P.animButtons = P.animButtons + 1
        local dx = (size or 22) / 2

        local okF, pf = pcall(function()
            local f = CreateFrame("Frame", nil, button)
            f:SetAllPoints(button)
            f:SetFrameStrata("DIALOG")
            return f
        end)
        if okF and pf then
            P.animMarks[pf] = true
        else
            NoteErr(handle, "frame", pf)
            pf = button
        end

        local ok1, e1 = pcall(function()
            local t = Marker(pf, "TOPLEFT", 1, 1, 1)
            P.animMarks[t] = true
            SlideGroup(t, dx):Play()
        end)
        if not ok1 then NoteErr(handle, "A1", e1) end

        local ok2, e2 = pcall(function()
            local t = Marker(pf, "TOPRIGHT", 1, 0.82, 0)
            P.animMarks[t] = true
            local ag = t:CreateAnimationGroup()
            ag:SetLooping("BOUNCE")
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(1)
            a:SetToAlpha(0.1)
            a:SetDuration(0.5)
            ag:Play()
        end)
        if not ok2 then NoteErr(handle, "A2", e2) end

        local ok3, e3 = pcall(function()
            local t = Marker(pf, "BOTTOMLEFT", 1, 0, 0)
            P.animMarks[t] = true
            local ag = SlideGroup(t, dx)
            C_Timer.After(0, function()
                local ok, err = pcall(function() ag:Play() end)
                if ok then
                    P.animLateOk = P.animLateOk + 1
                else
                    P.animLateFail = P.animLateFail + 1
                    if not P.animLateErr then P.animLateErr = tostring(err) end
                end
            end)
        end)
        if not ok3 then NoteErr(handle, "A3", e3) end
    end

    local control
    local function Control()
        if control then return control end
        local f = CreateFrame("Frame", nil, UIParent)
        f:SetSize(24, 24)
        f:SetPoint("TOP", UIParent, "TOP", 0, -120)
        f:SetFrameStrata("DIALOG")
        local bg = f:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(f)
        bg:SetColorTexture(0.05, 0.05, 0.05, 0.9)
        f.ag = SlideGroup(Marker(f, "TOPLEFT", 1, 1, 1), 12)
        f:Hide()
        control = f
        return f
    end

    local savedPark
    function P.ToggleAnim()
        if InCombatLockdown() then
            say("探針 A：戰鬥中不能切換——容器要在脫戰時重建，標記只有按鈕建立的那一刻掛得上。")
            return
        end
        if not P.anim then
            P.anim = true
            P.animButtons, P.animLateOk, P.animLateFail, P.animLateErr = 0, 0, 0, nil
            savedPark = AD.PARK_ENABLED
            AD.PARK_ENABLED = false
            AD.Test("HARMFUL")
            local c = Control()
            c:Show()
            c.ag:Play()
            say("探針 A 開：中央容器改成顯示所有減益。每顆圖示上：")
            say("  左上白點＝建立當下播放（左右滑）、右上黃點＝建立當下播放（閃爍）、左下紅點＝下一幀才播放（對照組，預期不動）。")
            say("  螢幕頂端中央的深色方塊是一般框架的對照組，應該一直在動。野外／戰鬥中／首領戰／M+ 各看一次。再打一次 /cab probe anim 關閉。")
            return
        end
        P.anim = false
        AD.Test(nil)
        if savedPark ~= nil then AD.PARK_ENABLED = savedPark end
        savedPark = nil
        if control then
            control.ag:Stop()
            control:Hide()
        end
        local failed = 0
        for region in pairs(P.animMarks) do
            if not pcall(function() region:Hide() end) then failed = failed + 1 end
        end
        wipe(P.animMarks)
        say("探針 A 關：已恢復正常 5 組 filter。")
        if failed > 0 then
            say(("  有 %d 個標記藏不掉（按鈕已被鎖住），/reload 會清掉。"):format(failed))
        end
    end

    local function CombatBuildOn()
        return CellDB ~= nil and CellDB["probeCombatBuild"] == true
    end
    P.CombatBuildOn = CombatBuildOn

    local b1Window
    local blockFrame = CreateFrame("Frame")
    blockFrame:SetScript("OnEvent", function(_, _, addon, func)
        if issecretvalue(addon) or addon ~= "Cell" then return end
        func = issecretvalue(func) and "?" or tostring(func)
        if b1Window then
            b1Window.blocked = b1Window.blocked + 1
            b1Window.funcs[func] = true
        end
        if CombatBuildOn() then
            P.b2.blocked = P.b2.blocked + 1
            P.b2.funcs[func] = true
        end
    end)
    local function SyncBlockEvents()
        local want = b1Window ~= nil or CombatBuildOn()
        for _, e in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }) do
            if want then blockFrame:RegisterEvent(e) else blockFrame:UnregisterEvent(e) end
        end
    end

    local function NewErrs(h, before, nBefore)
        local e = h._errors
        if not e then return 0, nil end
        if e ~= before then return #e, e[1] end
        return #e - nBefore, e[nBefore + 1]
    end

    local armFrame = CreateFrame("Frame")

    local function RunB1()
        if not P.buildArmed then return end
        if not InCombatLockdown() then
            say("探針 B1：1 秒後已經脫戰，這次不算，繼續待命。")
            return
        end
        P.buildArmed = false
        armFrame:UnregisterEvent("PLAYER_REGEN_DISABLED")
        b1Window = { blocked = 0, funcs = {} }
        SyncBlockEvents()

        local built, empty, failed, errs = 0, 0, 0, 0
        local firstErr
        local fresh0 = AD.stats.builds
        local park = AD.PARK_ENABLED
        AD.PARK_ENABLED = false
        local start = debugprofilestop()
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and not h.config.mode then
                local before = h._errors
                local nBefore = before and #before or 0
                h._probeBypassCombat = true
                local ok, err = pcall(Build, h, "probe")
                h._probeBypassCombat = nil
                if not ok then
                    failed = failed + 1
                    firstErr = firstErr or tostring(err)
                else
                    if h.container then built = built + 1 else empty = empty + 1 end
                    local n, e1 = NewErrs(h, before, nBefore)
                    if n > 0 then
                        errs = errs + n
                        firstErr = firstErr or e1
                    end
                end
            end
        end
        local ms = debugprofilestop() - start
        AD.PARK_ENABLED = park
        local fresh = AD.stats.builds - fresh0

        C_Timer.After(3, function()
            local w = b1Window
            b1Window = nil
            SyncBlockEvents()
            P.b1Last = ("建好 %d（新建 %d）／失敗 %d／沒東西可建 %d／步驟錯誤 %d／%.1f ms／封鎖 %d%s"):format(
                built, fresh, failed, empty, errs, ms, w.blocked, FuncList(w.funcs))
            P.b1FirstErr = firstErr
            say("探針 B1 結果：" .. P.b1Last)
            if firstErr then say("  第一個錯誤：" .. firstErr) end
        end)
    end

    armFrame:SetScript("OnEvent", function()
        if P.buildArmed then C_Timer.After(1, RunB1) end
    end)

    function P.ArmBuild()
        P.buildArmed = true
        armFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
        say("探針 B1 待命：下次進戰鬥 1 秒後，所有中央容器會在戰鬥中直接重建一次（不排脫戰佇列、不領寄存），約 4 秒後印結果。")
    end

    local b2Announced
    function P.CombatBuild(handle, why)
        if not CombatBuildOn() then return false end
        if not b2Announced then
            b2Announced = true
            say("[探針] 戰鬥中直接建容器")
        end
        local s = P.b2
        local before = handle._errors
        local nBefore = before and #before or 0
        local fresh0 = AD.stats.builds
        handle._probeBypassCombat = true
        local t0 = debugprofilestop()
        local ok, err = pcall(Build, handle, why)
        local ms = debugprofilestop() - t0
        handle._probeBypassCombat = nil
        s.builds = s.builds + 1
        s.ms = s.ms + ms
        if ms > s.maxMs then s.maxMs = ms end
        if AD.stats.builds > fresh0 then s.fresh = s.fresh + 1 end
        if not ok then
            s.failed = s.failed + 1
            s.firstErr = s.firstErr or tostring(err)
        else
            local n, e1 = NewErrs(handle, before, nBefore)
            if n > 0 then
                s.errs = s.errs + n
                s.firstErr = s.firstErr or e1
            end
        end
        return true
    end

    function P.SetCombatBuild(on)
        if not CellDB then
            say("CellDB 還沒載入。")
            return
        end
        CellDB["probeCombatBuild"] = on and true or nil
        SyncBlockEvents()
        say(on and "探針 B2 開（已存檔）：戰鬥中的容器建立不再延到脫戰。關閉：/cab probe reloadbuild off"
            or "探針 B2 關（已存檔）：戰鬥中的容器建立照舊延到脫戰。")
    end

    Cell.RegisterCallback("AddonLoaded", "AuraDisplay_Probe", function()
        if not CombatBuildOn() then return end
        SyncBlockEvents()
        say("|cffff5555提醒|r：探針 B2 開著——戰鬥中的容器建立不會延到脫戰。/cab probe reloadbuild off 關閉。")
    end)

    function P.Status()
        say(("探針 A（動畫）：%s｜標記按鈕 %d 顆｜紅點下一幀播放 成功 %d／失敗 %d")
            :format(P.anim and "開" or "關", P.animButtons, P.animLateOk, P.animLateFail))
        if P.animLateErr then say("  紅點第一個錯誤：" .. P.animLateErr) end
        say("探針 B1（戰鬥中重建一次）：" .. (P.buildArmed and "待命中" or "未待命")
            .. "｜上次：" .. (P.b1Last or "無"))
        if P.b1FirstErr then say("  第一個錯誤：" .. P.b1FirstErr) end
        local s = P.b2
        say(("探針 B2（不延到脫戰）：%s｜本次登入 %d 次（新建 %d）／失敗 %d／步驟錯誤 %d／共 %.1f ms、最長 %.1f ms／封鎖 %d%s")
            :format(CombatBuildOn() and "開" or "關", s.builds, s.fresh, s.failed, s.errs,
                s.ms, s.maxMs, s.blocked, FuncList(s.funcs)))
        if s.firstErr then say("  第一個錯誤：" .. s.firstErr) end
        say("用法：/cab probe anim｜build｜reloadbuild on|off")
    end
end

function AD.FlagAudit()
    local S, UA = C_Spell or {}, C_UnitAuras or {}
    local VT = Enum and Enum.SpellAuraVisibilityType
    local inCombatVis = VT and VT.RaidInCombat or 0
    local function flag(fn, ...)
        if type(fn) ~= "function" then return "?" end
        local ok, v = pcall(fn, ...)
        if not ok or issecretvalue(v) then return "?" end
        return v and "1" or "0"
    end
    local function vis(id)
        if type(S.GetVisibilityInfo) ~= "function" then return "?" end
        local ok, hasCustom, alwaysShowMine, showForMySpec = pcall(S.GetVisibilityInfo, id, inCombatVis)
        if not ok or issecretvalue(hasCustom) then return "?" end
        return (hasCustom and "1" or "0") .. (alwaysShowMine and "1" or "0") .. (showForMySpec and "1" or "0")
    end
    local function row(id)
        local name = S.GetSpellName and S.GetSpellName(id)
        if issecretvalue(name) then name = nil end
        return ("%d|%s|ext=%s|big=%s|vis=%s|self=%s|known=%s"):format(id, tostring(name or "?"),
            flag(S.IsExternalDefensive, id), flag(UA.AuraIsBigDefensive, id), vis(id),
            flag(S.IsSelfBuff, id), flag(IsPlayerSpell, id))
    end
    local function list(ids)
        local out = {}
        if type(ids) == "table" then
            local sorted = {}
            for k, v in pairs(ids) do
                local id
                if type(v) == "number" then id = v
                elseif type(v) == "table" then id = type(v[1]) == "number" and v[1] or nil
                elseif type(k) == "number" then id = k end
                if id then sorted[#sorted + 1] = id end
            end
            table.sort(sorted)
            for i, id in ipairs(sorted) do out[i] = row(id) end
        end
        return out
    end
    local function valid(f)
        return ValidFilter(f) and true or false
    end

    local audit = {
        t = date("%Y-%m-%d %H:%M:%S"),
        build = (select(2, GetBuildInfo())),
        class = Cell.vars.playerClass, spec = Cell.vars.playerSpecID,
        layout = Cell.vars.currentLayout,
        keys = "id|name|ext(EXTERNAL_DEFENSIVE)|big(BIG_DEFENSIVE)|vis(RaidInCombat: hasCustom,alwaysShowMine,showForMySpec)|self|known",
        filters = {
            ["HELPFUL|EXTERNAL_DEFENSIVE"] = valid("HELPFUL|EXTERNAL_DEFENSIVE"),
            ["HELPFUL|BIG_DEFENSIVE"] = valid("HELPFUL|BIG_DEFENSIVE"),
            ["HELPFUL|EXTERNAL_DEFENSIVE|!BIG_DEFENSIVE"] = valid("HELPFUL|EXTERNAL_DEFENSIVE|!BIG_DEFENSIVE"),
            ["HELPFUL|PLAYER|RAID_IN_COMBAT"] = valid("HELPFUL|PLAYER|RAID_IN_COMBAT"),
        },
        externals = list(I.GetExternalSpellIDs and I.GetExternalSpellIDs()),
        defensives = list(I.GetDefensiveSpellIDs and I.GetDefensiveSpellIDs()),
        custom = {},
    }
    local lt = Cell.vars.currentLayoutTable
    for _, ind in ipairs(lt and lt["indicators"] or {}) do
        if ind["type"] ~= "built-in" and ind["auraType"] == "buff" and ind["enabled"] then
            audit.custom[#audit.custom + 1] = {
                name = ind["name"], castBy = ind["castBy"], trackByName = ind["trackByName"] or nil,
                spells = list(ind["auras"]),
            }
        end
    end
    local function hasSpellIDFilter(h)
        local ok, recs = pcall(function() return h.records or BuildRecords(h.config) end)
        if not ok or type(recs) ~= "table" then return false end
        for _, rec in ipairs(recs) do
            local cf = rec.candidateFilters
            if type(cf) == "table" and (cf.includeSpellIDs or cf.excludeSpellIDs) then return true end
        end
        return false
    end
    local total, visible, storm = 0, 0, 0
    local byMode = {}
    for h in pairs(AD._instances or {}) do
        if not h._destroyed then
            total = total + 1
            local vis2 = h.container ~= nil and h.frame:IsVisible()
            if vis2 then
                visible = visible + 1
                if hasSpellIDFilter(h) then
                    storm = storm + 1
                    local mode = tostring(h.config and h.config.mode or "important")
                    local castBy = h.config and h.config.castBy
                    if castBy == "me" then mode = mode .. "+mine"
                    elseif castBy == "others" then mode = mode .. "+others" end
                    byMode[mode] = (byMode[mode] or 0) + 1
                end
            end
        end
    end
    audit.containers = { total = total, visible = visible, spellIDFiltered = storm, byMode = byMode }
    CellDB["auraFlagAudit"] = audit

    local function miss(rows, key)
        local n, names = 0, {}
        for _, r in ipairs(rows) do
            if r:find(key .. "=0", 1, true) then
                n = n + 1
                if #names < 8 then names[#names + 1] = r:match("^%d+|([^|]*)") end
            end
        end
        return n, table.concat(names, "、")
    end
    p(("容器：共 %d、看得見 %d、其中帶法術 ID 名單（玩家旗標一變就整個重掃）%d"):format(total, visible, storm))
    local n, names = miss(audit.externals, "ext")
    p(("外部減傷清單 %d 個法術，暴雪沒標成外部防禦的 %d 個%s"):format(#audit.externals, n, n > 0 and ("：" .. names) or ""))
    n, names = miss(audit.defensives, "big")
    p(("自身減傷清單 %d 個法術，暴雪沒標成主要防禦的 %d 個%s"):format(#audit.defensives, n, n > 0 and ("：" .. names) or ""))
    for _, c in ipairs(audit.custom) do
        local who = (c.castBy == "me" and "我") or (c.castBy == "others" and "其他人") or "任何人"
        p(("自訂增益「%s」%d 個法術（施法者：%s）"):format(tostring(c.name), #c.spells, who))
    end
    p("完整結果已存進 CellDB.auraFlagAudit，/reload 之後就寫進存檔。")
end

SLASH_CELLAURACONTAINER1 = "/cab"
SlashCmdList["CELLAURACONTAINER"] = function(msg)
    local cmd, arg = strsplit(" ", strtrim(msg or ""), 2)
    cmd = (cmd or ""):lower()

    if cmd == "test" then
        StepTest()
    elseif cmd == "probe" then
        local sub, val = strsplit(" ", strtrim(arg or ""), 2)
        sub = (sub or ""):lower()
        val = val and strtrim(val):lower() or ""
        if sub == "anim" then
            AD._probe.ToggleAnim()
        elseif sub == "build" then
            AD._probe.ArmBuild()
        elseif sub == "reloadbuild" and (val == "on" or val == "off") then
            AD._probe.SetCombatBuild(val == "on")
        else
            AD._probe.Status()
        end
    elseif cmd == "ghosts" then
        AD.Ghosts()
    elseif cmd == "inspect" then
        -- 沒給單位就查目標（要查的通常是「畫面上那個人」），沒有目標才退回自己
        AD.Inspect(arg and strtrim(arg) ~= "" and strtrim(arg)
            or (UnitExists("target") and "target" or "player"))
    elseif cmd == "overdraw" then
        AD.Overdraw(arg and strtrim(arg) ~= "" and strtrim(arg) or "player")
    elseif cmd == "gate" then
        local n = 0
        if AD.GateSweep then AD.GateSweep() end
        for h in pairs(AD._instances or {}) do
            if not h._destroyed and h.container
                and (h._gateVulnerable or h._gateSourceRelative or h._gateCFDependent) then
                n = n + 1
                h:GateRefresh()
            end
        end
        p(("身分閘：已重新掃描並強制重讀 %d 個容器%s"):format(n,
            InCombatLockdown() and "（戰鬥中只能標記，離開戰鬥後補跑）" or ""))
    elseif cmd == "audit" then
        -- 清單 vs 暴雪旗標的對照，結果存進 CellDB.auraFlagAudit（見 AD.FlagAudit）
        AD.FlagAudit()
    elseif cmd == "spell" then
        -- 法術旗標分析視窗（AuraSpellInspector.lua）：arg 可以是 ID、名稱或法術連結，
        -- 空白就開一個空的視窗。視窗不在（檔案沒載入）才退回下面的一行版。
        if Cell.AuraSpellInspector then
            Cell.AuraSpellInspector.Show(arg)
            return
        end
        local spellID = tonumber(arg)
        if not spellID then
            p("用法：/cab spell <spellID>")
            return
        end
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
        p(("法術 %d %s"):format(spellID, name and ("（" .. name .. "）") or ""))
        if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret then
            local isSecret = C_Secrets.ShouldSpellAuraBeSecret(spellID)
            p(("戰鬥中是否 secret：%s%s"):format(tostring(isSecret),
                isSecret and " —— 讀不到它，只有容器的 includeSpellIDs 看得見（且僅限增益）" or ""))
        else
            p("C_Secrets.ShouldSpellAuraBeSecret 不存在")
        end
    elseif cmd == "band" then
        local n, total = 0, 0
        if AD.LoadBandFonts then n, total = AD.LoadBandFonts() end
        p(("色帶字型 band.ttf：%d/%d 個字級已載入"):format(n, total))
        if CellDB then CellDB["auraBandMode"] = nil end -- 舊的切換開關，已經沒有第二種畫法
    elseif cmd == "bounce" then
        local v = arg and strtrim(arg):lower() or ""
        if v == "on" or v == "off" then
            if CellDB then CellDB["auraBounceInCombat"] = (v == "on") or nil end
            p(v == "on" and "戰鬥中直接彈跳：開（已存檔）" or "戰鬥中直接彈跳：關（已存檔）")
        else
            p(("戰鬥中直接彈跳：%s。用法：/cab bounce on|off"):format(AD.BounceInCombat() and "開" or "關"))
        end
    elseif cmd == "report" then
        local n = tonumber(arg and strtrim(arg))
        if not n then
            local cur = CellDB and tonumber(CellDB["auraQueueReportMin"]) or 0
            p(("脫戰佇列自動回報：%s。用法：/cab report <筆數>，0 關閉"):format(cur > 0 and ("≥ " .. cur .. " 筆時記進 /cell debug") or "關"))
            return
        end
        if CellDB then CellDB["auraQueueReportMin"] = n > 0 and n or nil end
        p(n > 0 and ("脫戰時佇列 ≥ %d 筆就在 /cell debug 記一行來源分佈（已存檔）"):format(n) or "脫戰佇列自動回報已關閉")
    elseif cmd == "stats" then
        if arg and strtrim(arg):lower() == "reset" then
            AD.stats.builds, AD.stats.discards, AD.stats.repoints = 0, 0, 0
            AD.stats.parks, AD.stats.reuses = 0, 0
            AD.stats.settles, AD.stats.settleBounced, AD.stats.settleSkipped = 0, 0, 0
            AD.stats.deferWhy, AD.stats.flushLast, AD.stats.flushPeak = {}, 0, 0
            AD.stats.combatBounces = 0
            AD.stats.lazyAdds, AD.stats.lazyCombatOK, AD.stats.lazyCombatFail = 0, 0, 0
            AD.stats.prewarmHandles, AD.stats.prewarmMs, AD.stats.prewarmSweeps = 0, 0, 0
            p("計數歸零")
            return
        end
        local live = 0
        for h in pairs(AD._instances or {}) do
            if h.container then live = live + 1 end
        end
        local parked, parkKeys = AD.ParkStats()
        p(("容器建立 %d ／ 丟棄 %d（= 洩漏，只有 /reload 收得回）／ 換單位重指 %d ／ 目前存活 %d")
            :format(AD.stats.builds, AD.stats.discards, AD.stats.repoints, live))
        p(("寄存 %d ／ 取回 %d ／ 目前寄存中 %d（%d 種簽章）%s")
            :format(AD.stats.parks, AD.stats.reuses, parked, parkKeys,
                AD.PARK_ENABLED and "" or " ｜寄存已關閉"))
        p(("戰後補彈 %d 次／共彈 %d 個容器／跳過 %d 次（光環沒進過秘密狀態）%s")
            :format(AD.stats.settles, AD.stats.settleBounced, AD.stats.settleSkipped,
                AD.SETTLE_ENABLED and "" or " ｜已關閉"))
        local pending = 0
        for _ in pairs(AD._pending or {}) do pending = pending + 1 end
        local whys = {}
        for why, n in pairs(AD.stats.deferWhy) do whys[#whys + 1] = {why, n} end
        table.sort(whys, function(a, b) return a[2] > b[2] end)
        local parts = {}
        for _, e in ipairs(whys) do parts[#parts + 1] = e[1] .. " " .. e[2] end
        p(("戰鬥中排隊：目前 %d ／ 上次脫戰時 %d ／ 最長 %d ｜來源：%s")
            :format(pending, AD.stats.flushLast, AD.stats.flushPeak,
                #parts > 0 and table.concat(parts, "、") or "無"))
        local groups, auraButtons, shells, shellsVisible = 0, 0, 0, 0
        for h in pairs(AD._instances or {}) do
            if h.container and not h._destroyed then
                if h._groupsDeferred then
                    shells = shells + 1
                    if h.frame:IsVisible() then shellsVisible = shellsVisible + 1 end
                else
                    groups = groups + (h._groupsAdded or 0)
                    auraButtons = auraButtons + #h.buttons
                end
            end
        end
        p(("光環群組：已登記 %d 個（%d 顆 AuraButton）／等待首次顯示 %d 個 handle%s／佇列中 %d%s")
            :format(groups, auraButtons, shells,
                shellsVisible > 0 and ("（其中 %d 個已在畫面上）"):format(shellsVisible) or "",
                AD.LazyQueueLength(), AD.LAZY_GROUPS and "" or " ｜按需登記已關閉"))
        p(("首次顯示時登記 %d 次：戰鬥中成功 %d ／戰鬥中失敗 %d（失敗的改在脫戰後登記）")
            :format(AD.stats.lazyAdds, AD.stats.lazyCombatOK, AD.stats.lazyCombatFail))
        p(("進副本預熱：%d 次／共 %d 個 handle ／ %.1f ms（平均 %.1f ms）%s")
            :format(AD.stats.prewarmSweeps, AD.stats.prewarmHandles, AD.stats.prewarmMs,
                AD.stats.prewarmHandles > 0 and AD.stats.prewarmMs / AD.stats.prewarmHandles or 0,
                AD.PREWARM_ENABLED and "" or " ｜已關閉"))
        p(("戰鬥中直接彈跳：%s，已彈 %d 次")
            :format(AD.BounceInCombat() and "開" or "關（/cab bounce on）", AD.stats.combatBounces))
        p("進出隊伍時 repoints 該漲、builds/discards 不該漲。歸零：/cab stats reset")
        p("換版面（副本↔團隊↔野外）來回一次：第二次該是 reuses 漲、builds 不漲。")

    elseif cmd == "list" then
        local shown = false
        F.IterateAllUnitButtons(function(b)
            if shown or not b.indicators then return end
            shown = true
            p("=== " .. tostring(b:GetName() or "?") .. " ===")
            for name, ind in pairs(b.indicators) do
                if type(ind) == "table" and (ind.container or ind.highlightContainer) then
                    local c = ind.container
                    p(("  %-22s mode=%s num=%s built=%s"):format(name,
                        tostring(c and c.config and c.config.mode or "important"),
                        tostring(c and c.config and c.config.num or "?"),
                        tostring(c ~= nil and c.container ~= nil)))
                end
            end
        end, true)
        if not shown then p("找不到任何 unit button") end
    else
        p("supported =", tostring(AD.IsSupported()), "|", tostring(ACC.Failure() or "OK"))
        AD.Debug()
        p("其他（/cell aura 或簡寫 /cab 都可以）：/cell aura list | stats | ghosts | report [n] | bounce on|off | inspect [unit，預設目標] | overdraw [unit] | spell [id｜名稱｜連結]（旗標分析視窗） | gate | test | probe [anim｜build｜reloadbuild on|off]")
    end
end

function AD._TraceProbe(probe)
    probe.AddRoot("Cell.AD.Handle", Handle)
    probe.AddFunc(Build, "Cell.AD.Build")
    probe.AddFunc(AddGroups, "Cell.AD.AddGroups")
    probe.AddFunc(StyleButton, "Cell.AD.StyleButton")
    probe.AddFunc(StyleGlow, "Cell.AD.StyleGlow")
    probe.AddFunc(ApplyLayout, "Cell.AD.ApplyLayout")
    probe.AddFunc(BuildRecords, "Cell.AD.BuildRecords")
    probe.AddFunc(ParkOrDiscard, "Cell.AD.ParkOrDiscard")
    probe.AddFunc(AcquireParked, "Cell.AD.AcquireParked")
    probe.AddFunc(BindDurStack, "Cell.AD.BindDurStack")
end

return AD
