local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local P = Cell.pixelPerfectFuncs

local GetSpellCooldownDuration = C_Spell and C_Spell.GetSpellCooldownDuration

local ceil, floor, max, min = math.ceil, math.floor, math.max, math.min

local MOVER_MIN_WIDTH, MOVER_MIN_HEIGHT = 60, 20

Cell.defaults.clickCastingHints = {
    ["enabled"] = false,
    ["size"] = 30,
    ["perRow"] = 5,
    ["spacing"] = 2,

    ["position"] = {},

    ["snap"] = true,

    ["attach"] = {
        ["party"] = {["side"] = "left", ["orientation"] = "auto", ["gap"] = 4},
        ["raid"] = {["side"] = "left", ["orientation"] = "auto", ["gap"] = 4},
    },

    ["showTooltip"] = true,

    ["showKeys"] = true,
    ["keyLabels"] = {
        ["left"] = "", ["right"] = "", ["middle"] = "",

        ["alt"] = "A+", ["ctrl"] = "C+", ["shift"] = "S+", ["meta"] = "M+",
    },

    ["keyAnchor"] = "TOP", ["keyX"] = 0, ["keyY"] = 5,

    ["keyFontSize"] = 12,
    ["durationAnchor"] = "CENTER", ["durationX"] = 0, ["durationY"] = -4,
    ["durationFontSize"] = 15,

    ["durationThreshold"] = 60,
}

local hintsFrame = CreateFrame("Frame", "CellClickCastingHintsFrame", Cell.frames.mainFrame, "BackdropTemplate")
Cell.frames.clickCastingHintsFrame = hintsFrame
P.Size(hintsFrame, 100, 24)
PixelUtil.SetPoint(hintsFrame, "TOPLEFT", CellParent, "CENTER", 1, -1)
hintsFrame:SetClampedToScreen(true)
hintsFrame:SetMovable(true)
hintsFrame:RegisterForDrag("LeftButton")
hintsFrame:EnableMouse(false)
hintsFrame:Hide()

hintsFrame.moverText = hintsFrame:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
hintsFrame.moverText:SetPoint("BOTTOM", hintsFrame, "TOP", 0, 2)
hintsFrame.moverText:SetText(L["Mover"])
hintsFrame.moverText:Hide()

local OBSTACLE_PAD = 14

local SIDES = {["left"] = true, ["right"] = true, ["top"] = true, ["bottom"] = true}
local ORIENTATIONS = {
    ["left-to-right"] = true, ["right-to-left"] = true,
    ["top-to-bottom"] = true, ["bottom-to-top"] = true,
}

local function Context()
    return Cell.vars.groupType == "raid" and "raid" or "party"
end

local function AttachTable(context)
    local db = CellDB["tools"]["clickCastingHints"]
    if type(db["attach"]) ~= "table" then db["attach"] = {} end
    if type(db["attach"][context]) ~= "table" then
        db["attach"][context] = F.Copy(Cell.defaults.clickCastingHints["attach"][context])
    end
    return db["attach"][context]
end

local function AttachDB()
    local context = Context()
    local t = AttachTable(context)
    local d = Cell.defaults.clickCastingHints["attach"][context]

    local side = SIDES[t["side"]] and t["side"] or d["side"]
    local orientation = t["orientation"]
    if orientation ~= "auto" and not ORIENTATIONS[orientation] then orientation = d["orientation"] end
    local gap = type(t["gap"]) == "number" and t["gap"] or d["gap"]

    return side, orientation, gap
end

local function IsAttached()
    return CellDB["tools"]["clickCastingHints"]["snap"] and true or false
end

local function ResolvedOrientation()
    local side, orientation = AttachDB()
    if orientation ~= "auto" then return orientation end
    if not IsAttached() then return "left-to-right" end
    if side == "left" or side == "right" then return "top-to-bottom" end
    return "left-to-right"
end

local function RectOf(f)
    if not f then return end
    local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not (l and r and t and b) then return end
    return l, r, t, b
end

local function GetCellRect()
    local left, right, top, bottom

    local function add(f)
        local l, r, t, b = RectOf(f)
        if not l then return end
        if not left or l < left then left = l end
        if not right or r > right then right = r end
        if not top or t > top then top = t end
        if not bottom or b < bottom then bottom = b end
    end

    local function addIfVisible(f)
        if f and f.IsVisible and f:IsVisible() and not f.isPetFrameButton then add(f) end
    end

    F.IterateAllUnitButtons(addIfVisible, true, false, true)

    if Cell.vars.groupType == "party" then
        local layout = Cell.vars.currentLayoutTable
        local petsOn = layout and F.ArePetsBesideMembers(layout)
        local targetsOn = F.GetPartyTargetsSide and F.GetPartyTargetsSide() ~= nil
        for i = 1, 5 do
            local member = Cell.unitButtons.party["player"..i]
            if member and member:IsVisible() then
                if petsOn and member.petButton then add(member.petButton) end
                if targetsOn and member.targetButton then add(member.targetButton) end
            end
        end
    end

    if not left then left, right, top, bottom = RectOf(Cell.frames.mainFrame) end
    if not left then left, right, top, bottom = RectOf(Cell.frames.anchorFrame) end

    return left, right, top, bottom
end

local function GetPetRect()
    local left, right, top, bottom
    for _, b in ipairs(Cell.unitButtons.pet) do
        if b:IsVisible() then
            local l, r, t, bt = RectOf(b)
            if l then
                left, right = min(left or l, l), max(right or r, r)
                top, bottom = max(top or t, t), min(bottom or bt, bt)
            end
        end
    end
    return left, right, top, bottom
end

local function Obstacles()
    local t = {}

    local l, r, tp, b = RectOf(Cell.frames.anchorFrame)
    if l then tinsert(t, {l, r, tp, b}) end

    local raidBtn = Cell.frames.menuFrame and Cell.frames.menuFrame.raidButton
    if raidBtn and raidBtn:IsShown() then
        l, r, tp, b = RectOf(raidBtn)
        if l then tinsert(t, {l, r, tp, b}) end
    end

    local brDB = CellDB["tools"]["battleResTimer"]
    local br = Cell.frames.battleResFrame
    if br and br:IsShown() and not (type(brDB) == "table" and brDB[2]) then
        l, r, tp, b = RectOf(br)
        if l then tinsert(t, {l, r, tp, b}) end
    end

    return t
end

local function AttachPoint()
    local bl, br, bt, bb = GetCellRect()
    if not bl then return end

    local side, _, gap = AttachDB()
    local w, h = hintsFrame:GetWidth(), hintsFrame:GetHeight()
    local anchor = Cell.vars.currentLayoutTable and Cell.vars.currentLayoutTable["main"]["anchor"] or "TOPLEFT"

    local l, r, t, b
    if side == "left" then
        r = bl - gap
        l = r - w
    elseif side == "right" then
        l = br + gap
        r = l + w
    elseif side == "top" then
        b = bt + gap
        t = b + h
    else
        t = bb - gap
        b = t - h
    end

    local vertical = side == "left" or side == "right"
    local pinLow
    if vertical then
        pinLow = not strfind(anchor, "^TOP")
        if pinLow then b = bb; t = b + h else t = bt; b = t - h end
    else
        pinLow = strfind(anchor, "LEFT$") and true or false
        if pinLow then l = bl; r = l + w else r = br; l = r - w end
    end

    local pl, pr, pt, pb = GetPetRect()
    if pl and l < pr and r > pl and b < pt and t > pb then
        if side == "left" then
            r = pl - gap; l = r - w
        elseif side == "right" then
            l = pr + gap; r = l + w
        elseif side == "top" then
            b = pt + gap; t = b + h
        else
            t = pb - gap; b = t - h
        end
    end

    local obstacles = Obstacles()
    for _ = 1, #obstacles do
        local moved = false
        for _, o in ipairs(obstacles) do
            local ol, orr, ot, ob = o[1], o[2], o[3] + OBSTACLE_PAD, o[4] - OBSTACLE_PAD
            if l < orr and r > ol and b < ot and t > ob then
                if vertical then
                    if pinLow then b = ot + gap; t = b + h else t = ob - gap; b = t - h end
                else
                    if pinLow then l = orr + gap; r = l + w else r = ol - gap; l = r - w end
                end
                moved = true
            end
        end
        if not moved then break end
    end

    local point
    if vertical then
        point = (pinLow and "BOTTOM" or "TOP") .. (side == "left" and "RIGHT" or "LEFT")
    else
        point = (side == "top" and "BOTTOM" or "TOP") .. (pinLow and "LEFT" or "RIGHT")
    end

    return point, (strfind(point, "RIGHT") and r or l), (strfind(point, "BOTTOM") and b or t)
end

local LEGACY_POINTS = {["TOPLEFT"] = true, ["TOPRIGHT"] = true, ["BOTTOMLEFT"] = true, ["BOTTOMRIGHT"] = true}
local function ConsumeLegacyAnchor()
    local db = CellDB["tools"]["clickCastingHints"]
    local legacy = db["legacyAnchor"]
    if type(legacy) ~= "table" then return true end

    if not (type(legacy[1]) == "number" and type(legacy[2]) == "number") then
        db["legacyAnchor"] = nil
        return true
    end

    local anchor = Cell.frames.anchorFrame
    if not (anchor and anchor:GetLeft()) then return false end

    P.ClearPoints(hintsFrame)
    hintsFrame:SetPoint(LEGACY_POINTS[legacy[3]] and legacy[3] or "TOPLEFT", anchor, "TOPLEFT", legacy[1], legacy[2])
    if hintsFrame:GetLeft() then P.SavePosition(hintsFrame, db["position"]) end
    db["legacyAnchor"] = nil
    return true
end

local function ApplyPosition()
    local db = CellDB and CellDB["tools"] and CellDB["tools"]["clickCastingHints"]
    if not db then return end

    if not db["enabled"] then return end

    if IsAttached() then
        local point, x, y = AttachPoint()
        local anchor = Cell.frames.anchorFrame

        if not (point and anchor and anchor:GetLeft()) then return end

        db["legacyAnchor"] = nil

        hintsFrame:SetClampedToScreen(false)
        P.ClearPoints(hintsFrame)

        hintsFrame:SetPoint(point, anchor, "TOPLEFT", x - anchor:GetLeft(), y - anchor:GetTop())
    else
        if not ConsumeLegacyAnchor() then return end
        hintsFrame:SetClampedToScreen(true)
        P.ClearPoints(hintsFrame)
        if not P.LoadPosition(hintsFrame, db["position"]) then
            PixelUtil.SetPoint(hintsFrame, "TOPLEFT", CellParent, "CENTER", 1, -1)
        end
    end

    if hintsFrame.moverText:IsShown() then
        hintsFrame.moverText:SetText(IsAttached() and (L["Mover"] .. " |cff00ff00" .. L["Snapped"]) or L["Mover"])
    end
end

local posPending
local function SchedulePosition()
    if posPending then return end
    posPending = true
    C_Timer.After(0.05, function()
        posPending = nil
        ApplyPosition()
    end)
end

hintsFrame:SetScript("OnDragStart", function()

    if IsAttached() then return end
    hintsFrame:StartMoving()
    hintsFrame:SetUserPlaced(false)
end)
hintsFrame:SetScript("OnDragStop", function()
    if IsAttached() then return end
    hintsFrame:StopMovingOrSizing()
    P.SavePosition(hintsFrame, CellDB["tools"]["clickCastingHints"]["position"])
    ApplyPosition()
end)

local battleResHooked
local function HookBattleRes()
    if battleResHooked then return end
    local br = Cell.frames.battleResFrame
    if not br then return end
    battleResHooked = true
    br:HookScript("OnShow", SchedulePosition)
    br:HookScript("OnHide", SchedulePosition)
end

local KEY_ABBR = {
    ["SPACE"] = "SP",
    ["TAB"] = "TAB",
    ["ESCAPE"] = "ESC",
    ["ENTER"] = "EN",
    ["BACKSPACE"] = "BS",
    ["CAPSLOCK"] = "CAP",
    ["INSERT"] = "INS",
    ["DELETE"] = "DEL",
    ["HOME"] = "HM",
    ["END"] = "ED",
    ["PAGEUP"] = "PU",
    ["PAGEDOWN"] = "PD",
    ["UP"] = "↑",
    ["DOWN"] = "↓",
    ["LEFT"] = "←",
    ["RIGHT"] = "→",
}

local function AbbrevKey(key)
    if KEY_ABBR[key] then return KEY_ABBR[key] end

    local n = strmatch(key, "^Button(%d+)$")
    if n then return "B" .. n end

    n = strmatch(key, "^NUMPAD(.+)$")
    if n then return "N" .. n end

    return key
end

local MOUSE_MEDIA = "Interface\\AddOns\\Cell\\Media\\Icons\\"

local KEY_GLYPH_PAD = 4

local MOUSE_GLYPH = {
    ["Left"]       = {MOUSE_MEDIA .. "mouse-left.png"},
    ["Right"]      = {MOUSE_MEDIA .. "mouse-right.png"},
    ["Middle"]     = {MOUSE_MEDIA .. "mouse-middle.png"},
    ["ScrollUp"]   = {MOUSE_MEDIA .. "mouse-middle.png", "↑"},
    ["ScrollDown"] = {MOUSE_MEDIA .. "mouse-middle.png", "↓"},
}

local MOUSE_LABEL_KEY = {
    ["Left"]       = {"left"},
    ["Right"]      = {"right"},
    ["Middle"]     = {"middle"},

    ["ScrollUp"]   = {"middle", "↑"},
    ["ScrollDown"] = {"middle", "↓"},
}

local function BuildKeyLabel(modifier, key, fontSize)
    local labels = CellDB["tools"]["clickCastingHints"]["keyLabels"]

    local mods = ""
    if strfind(modifier, "alt") then mods = mods .. labels["alt"] end
    if strfind(modifier, "ctrl") then mods = mods .. labels["ctrl"] end
    if strfind(modifier, "shift") then mods = mods .. labels["shift"] end
    if strfind(modifier, "meta") then mods = mods .. labels["meta"] end

    local suffix
    local mouse = MOUSE_LABEL_KEY[key]
    if mouse then
        local custom = labels[mouse[1]]
        if custom ~= "" then

            return mods .. custom .. (mouse[2] or "")
        end
        suffix = mouse[2]
    end

    local glyph = MOUSE_GLYPH[key]
    if not glyph then
        local n = strmatch(key, "^Button(%d+)$")
        if n then glyph = {MOUSE_MEDIA .. "mouse-extra.png", n} end
    end

    if glyph then

        local h = fontSize + KEY_GLYPH_PAD
        return mods .. "|T" .. glyph[1] .. ":" .. h .. ":" .. h .. "|t" .. (suffix or glyph[2] or "")
    end

    return mods .. AbbrevKey(key)
end

local ANCHOR_POINTS = {"TOP", "BOTTOM", "LEFT", "RIGHT", "CENTER"}

local function JustifyFor(point)
    if point == "LEFT" or point == "RIGHT" then return point end
    return "CENTER"
end

local function CountdownGate(spellId, threshold)
    if threshold <= 0 then return false end

    local start, duration = F.GetSpellCooldown(spellId)
    if F.IsSecretValue(start) or F.IsSecretValue(duration) then return false end
    if not start or not duration or duration <= 0 then return false end
    local remaining = start + duration - GetTime()
    if remaining <= threshold then return false end
    return true, remaining - threshold
end

local function ApplyDurationText(icon)
    local cd = icon.cooldown
    if not cd.GetCountdownFontString then return end
    local fs = cd:GetCountdownFontString()
    if not fs then return end

    local db = CellDB["tools"]["clickCastingHints"]
    local point = db["durationAnchor"]

    if fs:GetParent() ~= icon.overlay then fs:SetParent(icon.overlay) end
    fs:ClearAllPoints()
    fs:SetPoint(point, icon, point, P.Scale(db["durationX"]), P.Scale(db["durationY"]))
    fs:SetJustifyH(JustifyFor(point))
    fs:SetFont(GameFontNormal:GetFont(), db["durationFontSize"], "OUTLINE")
end

local function ApplyKeyLabel(icon)
    local db = CellDB["tools"]["clickCastingHints"]
    if not db["showKeys"] then
        icon.keyText:Hide()
        return
    end
    icon.keyText:Show()

    local point = db["keyAnchor"]
    P.ClearPoints(icon.keyText)
    P.Point(icon.keyText, point, icon, point, db["keyX"], db["keyY"])
    icon.keyText:SetJustifyH(JustifyFor(point))

    local fontSize = db["keyFontSize"]
    icon.keyText:SetFont(GameFontNormal:GetFont(), fontSize, "OUTLINE")

    icon.keyText:SetHeight(fontSize + KEY_GLYPH_PAD)
    icon.keyText:SetJustifyV("MIDDLE")

    icon.keyText:SetText(BuildKeyLabel(icon.bindModifier or "", icon.bindKey or "", fontSize))
end

local icons = {}
local shown = 0

local canaccessvalue, canaccesstable = canaccessvalue, canaccesstable

local function CanRead(v)
    if type(v) == "table" then
        return not canaccesstable or canaccesstable(v)
    end
    return not canaccessvalue or canaccessvalue(v)
end

local function SpellTooltipReadable(spellId)
    if not (C_TooltipInfo and C_TooltipInfo.GetSpellByID) then return true end
    local data = C_TooltipInfo.GetSpellByID(spellId)
    if not (data and CanRead(data)) then return false end
    local lines = data.lines
    if not (lines and CanRead(lines)) then return false end
    for _, line in ipairs(lines) do
        if not CanRead(line) then return false end
        if not (CanRead(line.leftText) and CanRead(line.rightText)) then return false end
        if line.leftColor and not CanRead(line.leftColor) then return false end
        if line.rightColor and not CanRead(line.rightColor) then return false end
    end
    return true
end

local function CreateHintIcon()
    local icon = CreateFrame("Frame", nil, hintsFrame, "BackdropTemplate")
    icon:SetFrameLevel(hintsFrame:GetFrameLevel() + 1)
    icon:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(1)})
    icon:SetBackdropBorderColor(0, 0, 0, 1)

    icon.tex = icon:CreateTexture(nil, "ARTWORK")
    P.Point(icon.tex, "TOPLEFT", icon, "TOPLEFT", 1, -1)
    P.Point(icon.tex, "BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
    icon.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    icon.cooldown = CreateFrame("Cooldown", nil, icon, "CooldownFrameTemplate")
    icon.cooldown:SetAllPoints(icon.tex)
    icon.cooldown:SetFrameLevel(icon:GetFrameLevel() + 1)
    icon.cooldown:SetDrawEdge(false)
    icon.cooldown:SetDrawBling(false)
    icon.cooldown:SetHideCountdownNumbers(false)

    icon.overlay = CreateFrame("Frame", nil, icon)
    icon.overlay:SetAllPoints(icon)
    icon.overlay:SetFrameLevel(icon.cooldown:GetFrameLevel() + 1)

    icon.keyText = icon.overlay:CreateFontString(nil, "OVERLAY")
    icon.keyText:SetFont(GameFontNormal:GetFont(), 10, "OUTLINE") 
    icon.keyText:SetTextColor(1, 1, 1, 1)
    icon.keyText:SetWordWrap(false)
    icon.keyText:SetShadowColor(0, 0, 0, 1)
    icon.keyText:SetShadowOffset(0, 0)

    icon:SetScript("OnEnter", function(self)
        if not (self.spellId and CellSpellTooltip) then return end
        CellSpellTooltip:SetOwner(self, "ANCHOR_TOP")
        if SpellTooltipReadable(self.spellId) then
            CellSpellTooltip:SetSpellByID(self.spellId, self.tex:GetTexture())
        else
            local name = C_Spell.GetSpellName(self.spellId)
            if not (name and CanRead(name)) then return end
            CellSpellTooltip:SetText(name, 1, 1, 1)
            CellSpellTooltip.icon:SetTexture(self.tex:GetTexture())
            CellSpellTooltip.icon:Show()
            CellSpellTooltip.iconBG:Show()
        end
        CellSpellTooltip:Show()
    end)
    icon:SetScript("OnLeave", function()
        if CellSpellTooltip then CellSpellTooltip:Hide() end
    end)

    function icon:UpdatePixelPerfect()
        P.Resize(icon)
        P.Repoint(icon)
        icon:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(1)})
        icon:SetBackdropBorderColor(0, 0, 0, 1)
        P.Repoint(icon.tex)
    end

    return icon
end

local function ArmCooldown(icon)
    local cd = icon.cooldown
    local spellId = icon.spellId
    if not spellId then
        cd:Clear()
        return
    end

    icon._cdGen = (icon._cdGen or 0) + 1
    local gen = icon._cdGen

    local hide, delay = CountdownGate(spellId, CellDB["tools"]["clickCastingHints"]["durationThreshold"])
    cd:SetHideCountdownNumbers(hide)
    if hide and delay and delay > 0 then
        C_Timer.After(delay, function()
            if icon._cdGen ~= gen then return end
            icon.cooldown:SetHideCountdownNumbers(false)
            ApplyDurationText(icon)
        end)
    end

    if GetSpellCooldownDuration then

        local duration = GetSpellCooldownDuration(spellId)
        if duration then
            cd:SetCooldownFromDurationObject(duration)
        else
            cd:Clear()
        end
        ApplyDurationText(icon)
    else
        local start, duration = F.GetSpellCooldown(spellId)
        if start and duration and duration > 0 then
            cd:SetCooldown(start, duration)
        else
            cd:Clear()
        end
        ApplyDurationText(icon)
    end
end

local function CollectBindings()
    local t = {}

    local bindings = F.GetActiveClickCastings()
    if type(bindings) ~= "table" then return t end

    for _, entry in ipairs(bindings) do
        local modifier, bindKey, bindType, bindAction = F.DecodeClickCastingDB(entry)
        if bindType == "spell" and bindKey ~= "notBound" and bindAction and bindAction ~= "" then
            local name, texture = F.GetSpellInfo(bindAction)

            local spellId = tonumber(bindAction)
            if not spellId and type(bindAction) == "string" then
                spellId = tonumber((strsplit(":", bindAction))) 
            end

            if name and texture and spellId then
                tinsert(t, {
                    spellId = spellId,
                    texture = texture,

                    modifier = modifier,
                    key = bindKey,
                })
            end
        end
    end

    return t
end

local Layout

local function Build()
    local list = CollectBindings()
    shown = #list

    for i, info in ipairs(list) do
        if not icons[i] then icons[i] = CreateHintIcon() end
        local icon = icons[i]
        icon.spellId = info.spellId
        icon.tex:SetTexture(info.texture)
        icon.bindModifier, icon.bindKey = info.modifier, info.key
        ArmCooldown(icon)
        icon:Show()
    end

    for i = shown + 1, #icons do
        icons[i].spellId = nil
        icons[i].cooldown:Clear()
        icons[i]:Hide()
    end

    Layout()
end

Layout = function()
    local db = CellDB["tools"]["clickCastingHints"]
    local size, spacing, perLine = db["size"], db["spacing"], db["perRow"]

    local orientation = ResolvedOrientation()
    local isHorizontal = orientation == "left-to-right" or orientation == "right-to-left"

    local point, stepX, stepY, lineX, lineY
    if orientation == "left-to-right" then
        point = "TOPLEFT"
        stepX, stepY = size + spacing, 0
        lineX, lineY = 0, -(size + spacing)
    elseif orientation == "right-to-left" then
        point = "TOPRIGHT"
        stepX, stepY = -(size + spacing), 0
        lineX, lineY = 0, -(size + spacing)
    elseif orientation == "top-to-bottom" then
        point = "TOPLEFT"
        stepX, stepY = 0, -(size + spacing)
        lineX, lineY = size + spacing, 0
    else
        point = "BOTTOMLEFT"
        stepX, stepY = 0, size + spacing
        lineX, lineY = size + spacing, 0
    end

    for i = 1, shown do
        local index = i - 1
        local line = floor(index / perLine)
        local pos = index % perLine

        local icon = icons[i]
        P.Size(icon, size, size)
        P.ClearPoints(icon)
        P.Point(icon, point, hintsFrame, point, pos * stepX + line * lineX, pos * stepY + line * lineY)

        icon:EnableMouse(db["showTooltip"] and not Cell.vars.showMover and true or false)
        ApplyKeyLabel(icon)
        ApplyDurationText(icon)
    end

    local lines = shown == 0 and 0 or ceil(shown / perLine)
    local inLine = min(shown, perLine)

    local width, height
    if isHorizontal then
        width = inLine * size + max(inLine - 1, 0) * spacing
        height = lines * size + max(lines - 1, 0) * spacing
    else
        width = lines * size + max(lines - 1, 0) * spacing
        height = inLine * size + max(inLine - 1, 0) * spacing
    end

    if hintsFrame.moverText:IsShown() then
        width = max(width, MOVER_MIN_WIDTH)
        height = max(height, MOVER_MIN_HEIGHT)
    end

    P.Size(hintsFrame, max(width, 1), max(height, 1))

    SchedulePosition()
end

local cdPending
local function RefreshCooldowns()
    if cdPending then return end
    cdPending = true
    C_Timer.After(0.05, function()
        cdPending = nil
        if not hintsFrame:IsShown() then return end

        for i = 1, shown do
            if icons[i] then ArmCooldown(icons[i]) end
        end
    end)
end

hintsFrame:SetScript("OnEvent", function(self, event)
    if event == "SPELL_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_CHARGES" then
        RefreshCooldowns()
    elseif event == "GROUP_ROSTER_UPDATE" or event == "UNIT_PET" then

        SchedulePosition()
    else
        Build()
    end
end)

local function UpdateVisibility()
    local db = CellDB["tools"]["clickCastingHints"]

    if not db["enabled"] then
        hintsFrame:UnregisterAllEvents()
        hintsFrame:Hide()
        return
    end

    hintsFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    hintsFrame:RegisterEvent("SPELL_UPDATE_CHARGES")
    hintsFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

    hintsFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
    hintsFrame:RegisterEvent("UNIT_PET")

    Build()

    if shown == 0 and not hintsFrame.moverText:IsShown() then
        hintsFrame:Hide()
    else
        hintsFrame:Show()
    end
end

local function ShowMover(show)
    if show then
        if not CellDB["tools"]["clickCastingHints"]["enabled"] then return end

        hintsFrame:EnableMouse(not IsAttached())
        hintsFrame.moverText:SetText(IsAttached() and (L["Mover"] .. " |cff00ff00" .. L["Snapped"]) or L["Mover"])
        hintsFrame.moverText:Show()
        Cell.StylizeFrame(hintsFrame, {0, 1, 0, 0.4}, {0, 0, 0, 0})
        Layout()
        hintsFrame:Show()
    else
        hintsFrame:EnableMouse(false)
        hintsFrame.moverText:Hide()
        Cell.StylizeFrame(hintsFrame, {0, 0, 0, 0}, {0, 0, 0, 0})
        Layout()
        if shown == 0 then hintsFrame:Hide() end
    end
end
Cell.RegisterCallback("ShowMover", "ClickCastingHints_ShowMover", ShowMover)

local function UpdateTools(which)

    HookBattleRes()

    if not which or which == "clickCastingHints" then
        UpdateVisibility()
        ShowMover(Cell.vars.showMover and CellDB["tools"]["clickCastingHints"]["enabled"])
    end

    SchedulePosition()
end
Cell.RegisterCallback("UpdateTools", "ClickCastingHints_UpdateTools", UpdateTools)

Cell.RegisterCallback("UpdateLayout", "ClickCastingHints_UpdateLayout", function()
    SchedulePosition()
end)

Cell.RegisterCallback("UpdateMenu", "ClickCastingHints_UpdateMenu", function(which)
    if which == "position" then SchedulePosition() end
end)

Cell.RegisterCallback("PetChipsChanged", "ClickCastingHints_PetChipsChanged", SchedulePosition)
Cell.RegisterCallback("PetDockChanged", "ClickCastingHints_PetDockChanged", SchedulePosition)
Cell.RegisterCallback("GroupTypeChanged", "ClickCastingHints_GroupTypeChanged", function()
    Layout()
end)

Cell.RegisterCallback("UpdateClickCastings", "ClickCastingHints_UpdateClickCastings", function()
    if CellDB["tools"]["clickCastingHints"]["enabled"] then
        UpdateVisibility()
    end
end)

Cell.RegisterCallback("SpecChanged", "ClickCastingHints_SpecChanged", function()
    if CellDB["tools"]["clickCastingHints"]["enabled"] then
        UpdateVisibility()
    end
end)

local function UpdatePixelPerfect()
    P.Resize(hintsFrame)
    P.Repoint(hintsFrame)
    for _, icon in pairs(icons) do
        icon:UpdatePixelPerfect()
    end
    Layout()
end
Cell.RegisterCallback("UpdatePixelPerfect", "ClickCastingHints_UpdatePixelPerfect", UpdatePixelPerfect)

local LCG = Cell.MiliUIGlow

local cchPane, unlockBtn, enabledCB, snapCB, showKeysCB, showTooltipCB, sizeSlider, orientationDD,
    perLineSlider, spacingSlider, sideDD, gapSlider, partyBtn, raidBtn, HighlightContext
local labelBoxes = {}
local valueBoxes = {}
local anchorDropdowns = {}

local editing = "party"

local function Save(key, value)
    CellDB["tools"]["clickCastingHints"][key] = value
    if key == "enabled" then
        Cell.Fire("UpdateTools", "clickCastingHints")
    else
        Layout()
    end
end

local function SaveAttach(key, value)
    AttachTable(editing)[key] = value
    Layout()
end

local function UpdatePerLineLabel()
    local orientation = ResolvedOrientation()
    if strfind(orientation, "top") or strfind(orientation, "bottom") then
        perLineSlider:SetLabel(L["Rows"])
    else
        perLineSlider:SetLabel(L["Columns"])
    end
end

local function LoadAttachDB()
    local t = AttachTable(editing)
    local d = Cell.defaults.clickCastingHints["attach"][editing]
    local orientation = t["orientation"]
    if orientation ~= "auto" and not ORIENTATIONS[orientation] then orientation = d["orientation"] end

    sideDD:SetSelectedValue(SIDES[t["side"]] and t["side"] or d["side"])
    orientationDD:SetSelectedValue(orientation)
    gapSlider:SetValue(type(t["gap"]) == "number" and t["gap"] or d["gap"])
end

local RestoreDefaults

local function CreatePane()
    cchPane = Cell.CreateTitledPane(Cell.frames.utilitiesTab, L["Click-Casting Hints"], 422, 190)
    cchPane:SetPoint("TOPLEFT", 5, -5)
    cchPane:SetPoint("BOTTOMRIGHT", -5, 5)

    unlockBtn = Cell.CreateButton(cchPane, L["Unlock"], "accent", {77, 17})
    unlockBtn:SetPoint("TOPRIGHT", cchPane)
    unlockBtn.locked = true
    unlockBtn:SetScript("OnClick", function(self)
        if self.locked then
            self:SetText(L["Lock"])
            self.locked = false
            Cell.vars.showMover = true
            LCG.PixelGlow_Start(self, {0, 1, 0, 1}, 9, 0.25, 8, 1)
        else
            self:SetText(L["Unlock"])
            self.locked = true
            Cell.vars.showMover = false
            LCG.PixelGlow_Stop(self)
        end
        Cell.Fire("ShowMover", Cell.vars.showMover)
    end)

    enabledCB = Cell.CreateCheckButton(cchPane, L["Click-Casting Hints"], function(checked)
        local db = CellDB["tools"]["clickCastingHints"]
        Cell.SetEnabled(checked, snapCB, showKeysCB, showTooltipCB, sizeSlider, orientationDD,
            perLineSlider, spacingSlider, partyBtn, raidBtn)

        Cell.SetEnabled(checked and db["snap"] and true or false, sideDD, gapSlider)
        for _, eb in pairs(labelBoxes) do
            eb:SetEnabled(checked and db["showKeys"])
        end
        for _, eb in pairs(valueBoxes) do eb:SetEnabled(checked) end
        for _, dd in pairs(anchorDropdowns) do dd:SetEnabled(checked) end
        Save("enabled", checked)
    end, L["Click-Casting Hints"], L["CLICK_CASTING_HINTS_TIPS"])
    P.Point(enabledCB, "TOPLEFT", cchPane, "TOPLEFT", 5, -27)
    Cell.RegisterForCloseDropdown(enabledCB)

    snapCB = Cell.CreateCheckButton(cchPane, L["Snap to Cell"], function(checked)
        local db = CellDB["tools"]["clickCastingHints"]

        if not checked and hintsFrame:GetLeft() then
            P.SavePosition(hintsFrame, db["position"])
        end
        db["snap"] = checked
        Cell.SetEnabled(db["enabled"] and checked and true or false, sideDD, gapSlider)

        if Cell.vars.showMover then ShowMover(true) else Layout() end
        UpdatePerLineLabel()
    end, L["Snap to Cell"], L["SNAP_TO_CELL_TIPS"])
    P.Point(snapCB, "TOPLEFT", enabledCB, "BOTTOMLEFT", 0, -8)

    showKeysCB = Cell.CreateCheckButton(cchPane, L["Show Keybind"], function(checked)
        for _, eb in pairs(labelBoxes) do
            eb:SetEnabled(checked)
        end
        Save("showKeys", checked)
    end, L["Show Keybind"], L["SHOW_KEYBIND_TIPS"])
    P.Point(showKeysCB, "TOPLEFT", snapCB, "BOTTOMLEFT", 0, -8)

    showTooltipCB = Cell.CreateCheckButton(cchPane, L["Show Spell Tooltip"], function(checked)
        Save("showTooltip", checked)
    end, L["Show Spell Tooltip"], L["SHOW_SPELL_TOOLTIP_TIPS"])

    P.Point(showTooltipCB, "TOPLEFT", showKeysCB, "TOPLEFT", 200, 0)

    sizeSlider = Cell.CreateSlider(L["Size"], cchPane, 12, 64, 120, 1, function(value)
        Save("size", value)
    end)
    P.Point(sizeSlider, "TOPLEFT", showKeysCB, "TOPLEFT", 0, -55)

    perLineSlider = Cell.CreateSlider(L["Columns"], cchPane, 1, 20, 120, 1, function(value)
        Save("perRow", value)
    end)
    P.Point(perLineSlider, "TOPLEFT", sizeSlider, "TOPLEFT", 146, 0)

    spacingSlider = Cell.CreateSlider(L["Spacing"], cchPane, 0, 20, 120, 1, function(value)
        Save("spacing", value)
    end)
    P.Point(spacingSlider, "TOPLEFT", sizeSlider, "TOPLEFT", 292, 0)

    partyBtn = Cell.CreateButton(cchPane, L["Party"], "accent-hover", {70, 20})
    partyBtn.id = "party"
    P.Point(partyBtn, "TOPLEFT", sizeSlider, "TOPLEFT", 0, -52)

    raidBtn = Cell.CreateButton(cchPane, L["Raid"], "accent-hover", {70, 20})
    raidBtn.id = "raid"
    P.Point(raidBtn, "TOPLEFT", sizeSlider, "TOPLEFT", 71, -52)

    local contextText = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    contextText:SetText(L["Settings For"])
    P.Point(contextText, "BOTTOMLEFT", partyBtn, "TOPLEFT", 0, 1)

    HighlightContext = Cell.CreateButtonGroup({partyBtn, raidBtn}, function(id)
        editing = id
        LoadAttachDB()
    end)

    --! translated as the MOUSE buttons ("左键" / "右键"), not as directions.
    sideDD = Cell.CreateDropdown(cchPane, 100)
    P.Point(sideDD, "TOPLEFT", sizeSlider, "TOPLEFT", 0, -97)

    local sideItems = {}
    for _, side in ipairs({"left", "right", "top", "bottom"}) do
        tinsert(sideItems, {
            ["text"] = L[strupper(side)],
            ["value"] = side,
            ["onClick"] = function()
                SaveAttach("side", side)
                UpdatePerLineLabel()
            end,
        })
    end
    sideDD:SetItems(sideItems)

    local sideText = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    sideText:SetText(L["Side"])
    P.Point(sideText, "BOTTOMLEFT", sideDD, "TOPLEFT", 0, 1)
    Cell.SetTooltips(sideDD, "ANCHOR_TOPLEFT", 0, 3, L["Side"], L["ATTACH_SIDE_TIPS"])

    orientationDD = Cell.CreateDropdown(cchPane, 120)
    P.Point(orientationDD, "TOPLEFT", sizeSlider, "TOPLEFT", 146, -97)

    local orientations = {"auto", "left-to-right", "right-to-left", "top-to-bottom", "bottom-to-top"}
    local items = {}
    for _, orientation in ipairs(orientations) do
        tinsert(items, {
            ["text"] = L[orientation],
            ["value"] = orientation,
            ["onClick"] = function()
                SaveAttach("orientation", orientation)
                UpdatePerLineLabel()
            end,
        })
    end
    orientationDD:SetItems(items)

    local orientationText = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    orientationText:SetText(L["Orientation"])
    P.Point(orientationText, "BOTTOMLEFT", orientationDD, "TOPLEFT", 0, 1)

    gapSlider = Cell.CreateSlider(L["Frame Distance"], cchPane, 0, 40, 120, 1, function(value)
        SaveAttach("gap", value)
    end)
    P.Point(gapSlider, "TOPLEFT", sizeSlider, "TOPLEFT", 292, -97)

    local function CreateValueBox(key, width, text, anchor, x, y, minV, maxV)
        local eb = Cell.CreateEditBox(cchPane, width, 20)
        valueBoxes[key] = eb
        P.Point(eb, "TOPLEFT", anchor, "TOPLEFT", x, y)
        eb:SetMaxLetters(5)

        eb:HookScript("OnEditFocusLost", function(self)
            local db = CellDB["tools"]["clickCastingHints"]
            local v = tonumber(self:GetText())
            if v then
                if minV and v < minV then v = minV end
                if maxV and v > maxV then v = maxV end
            else
                v = db[key]
            end
            self:SetText(v)
            db[key] = v
            if key == "durationThreshold" then
                RefreshCooldowns()
            else
                Layout()
            end
        end)

        local fs = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        fs:SetText(text)
        P.Point(fs, "BOTTOMLEFT", eb, "TOPLEFT", 0, 1)
        return eb
    end

    local function CreateAnchorDropdown(key, text, anchor, x, y)
        local dd = Cell.CreateDropdown(cchPane, 100)
        anchorDropdowns[key] = dd
        P.Point(dd, "TOPLEFT", anchor, "TOPLEFT", x, y)

        local anchorItems = {}
        for _, point in ipairs(ANCHOR_POINTS) do
            tinsert(anchorItems, {
                ["text"] = L[point],
                ["value"] = point,
                ["onClick"] = function() Save(key, point) end,
            })
        end
        dd:SetItems(anchorItems)

        local fs = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        fs:SetText(text)
        P.Point(fs, "BOTTOMLEFT", dd, "TOPLEFT", 0, 1)
        return dd
    end

    local COL = {0, 110, 168, 226, 319}

    CreateAnchorDropdown("keyAnchor", L["Keybind Position"], sizeSlider, COL[1], -147)
    CreateValueBox("keyX", 50, "X", sizeSlider, COL[2], -147)
    CreateValueBox("keyY", 50, "Y", sizeSlider, COL[3], -147)
    CreateValueBox("keyFontSize", 85, L["Font Size"], sizeSlider, COL[4], -147, 6, 32)

    CreateAnchorDropdown("durationAnchor", L["Duration Position"], sizeSlider, COL[1], -189)
    CreateValueBox("durationX", 50, "X", sizeSlider, COL[2], -189)
    CreateValueBox("durationY", 50, "Y", sizeSlider, COL[3], -189)
    CreateValueBox("durationFontSize", 85, L["Font Size"], sizeSlider, COL[4], -189, 6, 32)
    CreateValueBox("durationThreshold", 85, L["Duration Threshold"], sizeSlider, COL[5], -189, 0, 3600)

    local function CreateLabelBox(key, width, text, anchor, x, y)
        local eb = Cell.CreateEditBox(cchPane, width, 20)
        labelBoxes[key] = eb
        P.Point(eb, "TOPLEFT", anchor, "TOPLEFT", x, y)
        eb:SetMaxLetters(6)
        eb:SetScript("OnTextChanged", function(self, userChanged)
            if not userChanged then return end
            CellDB["tools"]["clickCastingHints"]["keyLabels"][key] = self:GetText()
            Layout()
        end)

        local fs = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        fs:SetText(text)
        P.Point(fs, "BOTTOMLEFT", eb, "TOPLEFT", 0, 1)
        return eb
    end

    local function Glyph(file)
        return "|T" .. MOUSE_MEDIA .. file .. ":14:14|t "
    end

    CreateLabelBox("left", 120, Glyph("mouse-left.png") .. L["Left Button"], sizeSlider, 0, -231)
    CreateLabelBox("right", 120, Glyph("mouse-right.png") .. L["Right Button"], sizeSlider, 140, -231)
    CreateLabelBox("middle", 120, Glyph("mouse-middle.png") .. L["Middle Button"], sizeSlider, 280, -231)

    --! globals are a mix of cases and lengths ("Alt 鍵" next to "CTRL" next to "SHIFT"),

    CreateLabelBox("alt", 95, "Alt", sizeSlider, 0, -273)
    CreateLabelBox("ctrl", 95, "Ctrl", sizeSlider, 103, -273)
    CreateLabelBox("shift", 95, "Shift", sizeSlider, 206, -273)
    CreateLabelBox("meta", 95, "Cmd", sizeSlider, 309, -273)

    local tips = cchPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    tips:SetText("|cffababab" .. L["KEY_LABEL_TIPS"])
    tips:SetPoint("BOTTOMLEFT")
    tips:SetPoint("BOTTOMRIGHT")
    tips:SetJustifyH("LEFT")
    tips:SetSpacing(2)

    local resetBtn = Cell.CreateButton(cchPane, L["Restore Defaults"], "red-hover", {110, 20})
    P.Point(resetBtn, "BOTTOMRIGHT", tips, "TOPRIGHT", 0, 4)
    resetBtn:SetScript("OnClick", function()

        local popup = Cell.CreateConfirmPopup(cchPane, 250, L["RESTORE_DEFAULTS_CONFIRM"],
            RestoreDefaults, nil, true)
        popup:SetPoint("CENTER")
    end)
end

local function LoadDB()
    local db = CellDB["tools"]["clickCastingHints"]
    enabledCB:SetChecked(db["enabled"])
    snapCB:SetChecked(db["snap"])
    showKeysCB:SetChecked(db["showKeys"])
    showTooltipCB:SetChecked(db["showTooltip"])
    for key, eb in pairs(labelBoxes) do
        eb:SetText(db["keyLabels"][key] or "")
        eb:SetEnabled(db["enabled"] and db["showKeys"])
    end
    for key, eb in pairs(valueBoxes) do
        eb:SetText(db[key])
        eb:SetEnabled(db["enabled"])
    end
    for key, dd in pairs(anchorDropdowns) do
        dd:SetSelectedValue(db[key])
        dd:SetEnabled(db["enabled"])
    end
    sizeSlider:SetValue(db["size"])
    perLineSlider:SetValue(db["perRow"])
    spacingSlider:SetValue(db["spacing"])

    editing = Context()
    HighlightContext(editing)
    LoadAttachDB()
    UpdatePerLineLabel()

    Cell.SetEnabled(db["enabled"], snapCB, showKeysCB, showTooltipCB, sizeSlider, orientationDD,
        perLineSlider, spacingSlider, partyBtn, raidBtn)
    Cell.SetEnabled(db["enabled"] and db["snap"] and true or false, sideDD, gapSlider)
end

function RestoreDefaults()
    local t = CellDB["tools"]["clickCastingHints"]
    local enabled = t["enabled"]

    wipe(t)
    for key, value in pairs(Cell.defaults.clickCastingHints) do

        t[key] = type(value) == "table" and F.Copy(value) or value
    end
    t["enabled"] = enabled

    Cell.Fire("UpdateTools", "clickCastingHints")
    Layout()
    LoadDB()
end

local init
local function ShowUtilitySettings(which)
    if which == "clickCastingHints" then
        if not init then
            init = true
            CreatePane()
        end

        LoadDB()
        cchPane:Show()

    elseif init then

        if not unlockBtn.locked then
            unlockBtn:SetText(L["Unlock"])
            unlockBtn.locked = true
            LCG.PixelGlow_Stop(unlockBtn)
            Cell.vars.showMover = false
            Cell.Fire("ShowMover", false)
        end
        cchPane:Hide()
    end
end
Cell.RegisterCallback("ShowUtilitySettings", "ClickCastingHints_ShowUtilitySettings", ShowUtilitySettings)
