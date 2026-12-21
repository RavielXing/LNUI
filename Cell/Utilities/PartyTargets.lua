local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local B = Cell.bFuncs
local P = Cell.pixelPerfectFuncs

Cell.defaults.partyTargets = {
    ["enabled"] = false,

    ["side"] = "right",

    ["style"] = "arrow",
    ["spacing"] = 3, 
    ["offset"] = 0, 
    ["width"] = 0, 
    ["height"] = 0, 
    ["arrow"] = false, 

    ["colors"] = {

        ["quest"]      = {1, 0.5882353, 0.1607843},

        ["tapped"]     = {0.4313725, 0.4313725, 0.4313725}, 
        ["hostile"]    = {0.7294118, 0.1411765, 0.1686275},
        ["unfriendly"] = {1, 0.5058824, 0},
        ["neutral"]    = {0.8588236, 0.7176471, 0.3176471},
        ["friendly"]   = {0.2745098, 0.8862746, 0.3372549},

        ["boss"]       = {0.7372549, 0.1098039, 0},
        ["miniboss"]   = {0.5647059, 0, 0.7372549},
        ["caster"]     = {0, 0.6431373, 1},
        ["melee"]      = {0.7803922, 0.6196079, 0.3686275},
        ["trivial"]    = {0.4705883, 0.4039216, 0.3254902},
    },
}

Cell.partyTargetStyles = {
    {id = "beside", label = "Same Size", width = 1, height = 1, spacing = 3},
    {id = "shorter", label = "Shorter", width = 0.8, height = 0.72, spacing = 6},
    {id = "arrow", label = "With Arrow", width = 0.8, height = 0.72, spacing = 16, arrow = true},
    {id = "slim", label = "Slim Bar", width = 1, height = 0.4, spacing = 6},
}
for _, style in ipairs(Cell.partyTargetStyles) do
    Cell.partyTargetStyles[style.id] = style
end

function F.MigratePartyTargets(t)
    if type(t["style"]) == "string" then return end
    local untouched = (t["spacing"] or 3) == 3 and (t["offset"] or 0) == 0
        and (t["width"] or 0) == 0 and (t["height"] or 0) == 0 and not t["arrow"]
    t["style"] = untouched and Cell.defaults.partyTargets["style"] or "custom"
end

Cell.partyTargetColorGroups = {
    {["heading"] = "Quest", ["keys"] = {"quest"}},
    {["heading"] = "Elite Type", ["keys"] = {"boss", "miniboss", "caster", "melee", "trivial"}},
    {["heading"] = "Reaction", ["keys"] = {"tapped", "hostile", "unfriendly", "neutral", "friendly"}},
}

local function UpdateTools(which)
    if not which or which == "partyTargets" then

        if F.UpdatePartyTargets then F.UpdatePartyTargets() end
    end
end
Cell.RegisterCallback("UpdateTools", "PartyTargets_UpdateTools", UpdateTools)

local ptPane, enabledCB, sideLabel, arrowCB
local sideButtons, styleCards, sliders, colorPickers = {}, {}, {}, {}
local HighlightSide, HighlightStyle
local preview

local RestoreDefaults, Refresh, RefreshPreview

local MIN_WIDTH, MAX_WIDTH, MIN_HEIGHT, MAX_HEIGHT = 30, 200, 16, 100
local MIN_SPACING, MAX_SPACING, MAX_OFFSET = -50, 100, 60
local DEFAULT_SPACING, ARROW_SPACING = 3, 16
local SNAP = 3

local function GetDB()
    return CellDB["tools"]["partyTargets"]
end

local function IsInParty()
    return Cell.vars.groupType == "party"
end

local function GetLayout()
    if not IsInParty() then
        local name = Cell.vars.layoutAutoSwitch and Cell.vars.layoutAutoSwitch["party"]
        if name and CellDB["layouts"][name] then return CellDB["layouts"][name] end
    end
    return Cell.vars.currentLayoutTable
end

local SHAPE_KEYS = {"width", "height", "spacing", "offset", "arrow"}

local function MatchStyle(layout, db)
    local g = F.GetPartyTargetGeometry(layout, db)
    for _, style in ipairs(Cell.partyTargetStyles) do
        local s = F.GetPartyTargetGeometry(layout, {["side"] = db["side"], ["style"] = style.id})
        local match = true
        for _, key in ipairs(SHAPE_KEYS) do
            if s[key] ~= g[key] then match = false break end
        end
        if match then return style.id end
    end
end

local function Apply(changes)
    local db, layout = GetDB(), GetLayout()
    local shaped = false
    for _, key in ipairs(SHAPE_KEYS) do
        if changes[key] ~= nil then shaped = true end
    end
    if shaped then
        local g = F.GetPartyTargetGeometry(layout)
        for _, key in ipairs(SHAPE_KEYS) do db[key] = g[key] end
        db["style"] = "custom"
    end

    for key, value in pairs(changes) do db[key] = value end

    if shaped then
        local width, height = unpack(layout["main"]["size"])
        if db["width"] == width then db["width"] = 0 end
        if db["height"] == height then db["height"] = 0 end
        db["style"] = MatchStyle(layout, db) or "custom"
    end
    Cell.Fire("UpdateTools", "partyTargets")
    Refresh()
end

local function Round(value) return floor(value + 0.5) end

local function TargetRect(g)
    if g.vertical then
        return g.before and -(g.spacing + g.width) or g.mainWidth + g.spacing, g.offset - g.inset
    end
    return g.inset + g.offset, g.before and g.spacing + g.height or -(g.mainHeight + g.spacing)
end

local THUMB_WIDTH, THUMB_HEIGHT = 88, 32

local function CreateStyleCard(parent, style)
    local card = Cell.CreateButton(parent, L[style.label], "accent-hover", {98, 58})
    card.id = style.id
    card.style = style
    card.fs:ClearAllPoints()
    card.fs:SetPoint("BOTTOM", 0, P.Scale(5))

    local function Box(layer)
        local box = {}
        box.edge = card:CreateTexture(nil, "ARTWORK", nil, layer)
        box.edge:SetColorTexture(0, 0, 0, 1)
        box.fill = card:CreateTexture(nil, "ARTWORK", nil, layer + 1)
        box.fill:SetPoint("TOPLEFT", box.edge, P.Scale(1), P.Scale(-1))
        box.fill:SetPoint("BOTTOMRIGHT", box.edge, P.Scale(-1), P.Scale(1))
        return box
    end
    card.member, card.target = Box(0), Box(2)

    card.arrow = card:CreateTexture(nil, "ARTWORK", nil, 4)
    card.arrow:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\target-arrow.png")
    P.Size(card.arrow, 10, 10)
    card.arrow:Hide()
    return card
end

local function UpdateStyleCard(card, layout)
    local g = F.GetPartyTargetGeometry(layout, {["side"] = GetDB()["side"], ["style"] = card.style.id})
    local x, y = TargetRect(g)

    local left, right = min(0, x), max(g.mainWidth, x + g.width)
    local top, bottom = max(0, y), min(-g.mainHeight, y - g.height)
    local scale = min(THUMB_WIDTH / (right - left), THUMB_HEIGHT / (top - bottom))
    local originX = (98 - (right - left) * scale) / 2 - left * scale
    local originY = -5 - (THUMB_HEIGHT - (top - bottom) * scale) / 2 - top * scale

    local function Place(box, bx, by, w, h)
        box.edge:ClearAllPoints()
        box.edge:SetPoint("TOPLEFT", P.Scale(originX + bx * scale), P.Scale(originY + by * scale))
        P.Size(box.edge, w * scale, h * scale)
    end
    Place(card.member, 0, 0, g.mainWidth, g.mainHeight)
    Place(card.target, x, y, g.width, g.height)
    card.member.fill:SetColorTexture(F.GetClassColor(Cell.vars.playerClass))
    card.target.fill:SetColorTexture(unpack(GetDB()["colors"]["caster"]))

    card.arrow:SetShown(g.arrow)
    if g.arrow then
        card.arrow:ClearAllPoints()
        local half = g.spacing * scale / 2
        if g.vertical then
            card.arrow:SetPoint("CENTER", card.target.edge, g.before and "RIGHT" or "LEFT", g.before and half or -half, 0)
            card.arrow:SetRotation(g.before and math.pi or 0)
        else
            card.arrow:SetPoint("CENTER", card.target.edge, g.before and "BOTTOM" or "TOP", 0, g.before and -half or half)
            card.arrow:SetRotation(g.before and math.pi / 2 or -math.pi / 2)
        end
    end
end

local PREVIEW_WIDTH, PREVIEW_HEIGHT, PREVIEW_HINT = 412, 152, 18
local PREVIEW_MARGIN = 8

local function HintHeight()
    return IsInParty() and PREVIEW_HINT or PREVIEW_HINT + 16
end

local function CreatePreviewUnit(name, parent)
    local b = CreateFrame("Button", name, parent, "CellPreviewButtonTemplate")
    b:UnregisterAllEvents()
    for _, script in ipairs({"OnEnter", "OnLeave", "OnShow", "OnHide", "OnUpdate"}) do
        b:SetScript(script, nil)
    end
    b:EnableMouse(false)
    b.widgets.healthBar:SetMinMaxValues(0, 100)
    b.widgets.powerBar:SetMinMaxValues(0, 1)
    b.widgets.powerBar:SetValue(1)
    b:Show()
    return b
end

local function PaintPreviewUnit(b, layout, name, health, r, g, b2, nameR, nameG, nameB)
    local appearance = CellDB["appearance"]
    local target = b.isPartyTarget

    B.UpdateBackdrop(b)
    B.SetOrientation(b, layout["barOrientation"][1], layout["barOrientation"][2])
    B.SetPowerSize(b, target and 0 or layout["main"]["powerSize"])
    B.SetTexture(b, Cell.vars.texture)

    b.widgets.healthBar:SetValue(health)
    local barR, barG, barB, lossR, lossG, lossB = F.GetHealthBarColor(health / 100, false, r, g, b2)
    F.PaintBarFill(b.widgets.healthBar, true, barR, barG, barB, appearance["barAlpha"])
    b.widgets.healthBarLoss:SetVertexColor(lossR, lossG, lossB, appearance["lossAlpha"])
    if not target then
        local powerR, powerG, powerB = F.GetPowerBarColor("player", Cell.vars.playerClass)
        F.PaintBarFill(b.widgets.powerBar, false, powerR, powerG, powerB)
    end

    b.states.name = name
    for _, t in ipairs(layout["indicators"]) do
        local which = t["indicatorName"]
        if which == "nameText" or which == "healthText" then
            local indicator = b.indicators[which]
            indicator:SetFont(unpack(t["font"]))
            P.ClearPoints(indicator)
            P.Point(indicator, t["position"][1], t["position"][2] == "healthBar" and b.widgets.healthArea or b,
                t["position"][3], t["position"][4], t["position"][5])
            if which == "nameText" then
                indicator.width = t["textWidth"]
                indicator:UpdateName()
                if t["color"][1] == "class_color" then
                    indicator:SetColor(nameR, nameG, nameB)
                else
                    indicator:SetColor(unpack(t["color"][2]))
                end
                indicator:SetShown(t["enabled"])
                b._ptNameConfig = t
            else
                indicator:SetFormat(t["format"])
                indicator:SetValue(health, 100, 0, 0)
                indicator:SetColor(nameR, nameG, nameB)

                indicator:SetShown(target or t["enabled"])
            end
        end
    end
end

local function CreatePreview(parent)
    preview = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Cell.StylizeFrame(preview, {0.06, 0.06, 0.06, 1})
    P.Size(preview, PREVIEW_WIDTH, PREVIEW_HEIGHT)
    preview:SetClipsChildren(true)

    local stage = CreateFrame("Frame", nil, preview)
    stage:SetSize(1, 1)
    preview.stage = stage

    preview.members, preview.targets = {}, {}
    for i = 1, 2 do
        local member = CreatePreviewUnit("CellPartyTargetsPreviewButton"..i, stage)
        local target = CreatePreviewUnit("CellPartyTargetsPreviewButton"..i.."Target", stage)
        target.isPartyTarget = true
        target.isTrimmed = true
        preview.members[i], preview.targets[i] = member, target
    end

    local r, g, b = Cell.GetAccentColorRGB()

    local guideFrame = CreateFrame("Frame", nil, stage)
    guideFrame:SetFrameLevel(preview.targets[1]:GetFrameLevel() + 40)
    guideFrame:SetAllPoints()
    local guide = guideFrame:CreateTexture(nil, "OVERLAY")
    guide:SetColorTexture(r, g, b, 1)
    guide:Hide()
    preview.guide = guide

    local mover = CreateFrame("Frame", nil, stage, "BackdropTemplate")
    mover:SetAllPoints(preview.targets[1])
    mover:SetFrameLevel(preview.targets[1]:GetFrameLevel() + 30)
    mover:SetBackdrop({edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(1)})
    mover:SetBackdropBorderColor(r, g, b, 1)
    mover:EnableMouse(true)
    preview.mover = mover

    local sizer = CreateFrame("Frame", nil, mover)
    P.Size(sizer, 10, 10)
    sizer:SetFrameLevel(mover:GetFrameLevel() + 1)
    sizer:EnableMouse(true)
    sizer:SetHitRectInsets(-3, -3, -3, -3)
    local sizerTex = sizer:CreateTexture(nil, "ARTWORK")
    sizerTex:SetAllPoints()
    sizerTex:SetColorTexture(r, g, b, 1)
    preview.sizer = sizer

    local function Line()
        local line = preview:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        line:SetJustifyH("LEFT")
        line:SetWordWrap(false)
        line:SetPoint("BOTTOMLEFT", P.Scale(6), P.Scale(5))
        line:SetPoint("BOTTOMRIGHT", P.Scale(-6), P.Scale(5))
        return line
    end
    preview.hint, preview.notice = Line(), Line()
    preview.notice:SetText(L["PARTY_TARGETS_NOT_IN_PARTY"])
    preview.notice:SetTextColor(1, 0.82, 0)

    local start
    local function Catch(value, to, caught)
        if abs(value - to) <= SNAP then return to, true end
        return value, caught
    end

    local function OnUpdate()
        local x, y = GetCursorPosition()
        local dx, dy = (x - start.x) / start.scale, (y - start.y) / start.scale
        local g = start.g
        local away, along
        if g.vertical then
            away, along = g.before and -dx or dx, dy
        else
            away, along = g.before and dy or -dy, dx
        end

        local changes, line = {}, nil
        if start.moving then
            local spacing = Clamp(Round(g.spacing + away), MIN_SPACING, MAX_SPACING)
            local offset = Clamp(Round(g.offset + along), -MAX_OFFSET, MAX_OFFSET)

            local free = g.vertical and g.mainHeight - g.height or g.mainWidth - g.width
            local first = g.vertical and g.inset or -g.inset
            local last = g.vertical and g.inset - free or free - g.inset
            for _, to in ipairs({{0, "CENTER"}, {first, g.vertical and "TOP" or "LEFT"}, {last, g.vertical and "BOTTOM" or "RIGHT"}}) do
                if abs(offset - to[1]) <= SNAP then
                    offset, line = to[1], to[2]
                    break
                end
            end
            changes["spacing"] = Catch(spacing, DEFAULT_SPACING)
            changes["offset"] = offset
        else

            local width = g.vertical and g.width + away or g.width + along * 2
            local height = g.vertical and g.height - along * 2 or g.height + away
            local caughtWidth, caughtHeight
            width, caughtWidth = Catch(Clamp(Round(width), MIN_WIDTH, max(MAX_WIDTH, g.mainWidth)), g.mainWidth)
            height, caughtHeight = Catch(Clamp(Round(height), MIN_HEIGHT, max(MAX_HEIGHT, g.mainHeight)), g.mainHeight)
            changes["width"], changes["height"] = width, height
            if g.vertical and caughtHeight then
                line = "BOTTOM"
            elseif not g.vertical and caughtWidth then
                line = "RIGHT"
            end
        end

        guide:SetShown(line ~= nil)
        if line then
            guide:ClearAllPoints()
            guide:SetPoint("CENTER", preview.members[1], line)
            if g.vertical then
                guide:SetSize(g.mainWidth * 6, P.Scale(1))
            else
                guide:SetSize(P.Scale(1), g.mainHeight * 6)
            end
        end

        local db = F.GetPartyTargetGeometry(GetLayout())
        for key, value in pairs(changes) do
            if db[key] ~= value then
                Apply(changes)
                return
            end
        end
    end

    local function Stop()
        if not start then return end
        start = nil
        preview.dragging = nil
        preview:SetScript("OnUpdate", nil)
        guide:Hide()
        RefreshPreview()
    end

    local function Start(moving)
        return function(_, button)
            if button ~= "LeftButton" or not GetDB()["enabled"] then return end
            local x, y = GetCursorPosition()
            start = {
                moving = moving, x = x, y = y, scale = stage:GetEffectiveScale(),
                g = F.GetPartyTargetGeometry(GetLayout()),
            }
            preview.dragging = true
            preview:SetScript("OnUpdate", OnUpdate)
        end
    end

    mover:SetScript("OnMouseDown", Start(true))
    mover:SetScript("OnMouseUp", Stop)
    sizer:SetScript("OnMouseDown", Start(false))
    sizer:SetScript("OnMouseUp", Stop)
    preview:SetScript("OnHide", Stop)
    mover:SetScript("OnEnter", function() SetCursor("Interface/CURSOR/UI-Cursor-Move.blp") end)
    mover:SetScript("OnLeave", function() ResetCursor() end)
    sizer:SetScript("OnEnter", function() SetCursor("Interface/CURSOR/UI-Cursor-SizeRight.blp") end)
    sizer:SetScript("OnLeave", function() ResetCursor() end)
    return preview
end

local function FitPreview(layout, g)
    local default = F.GetPartyTargetGeometry(layout, {["side"] = GetDB()["side"], ["spacing"] = ARROW_SPACING})
    local stepX = g.vertical and 0 or g.mainWidth + layout["main"]["spacingX"]
    local stepY = g.vertical and -(g.mainHeight + layout["main"]["spacingY"]) or 0
    local boxWidth = PREVIEW_WIDTH - PREVIEW_MARGIN * 2
    local boxHeight = PREVIEW_HEIGHT - HintHeight() - PREVIEW_MARGIN

    local left, right, top, bottom = 0, stepX + g.mainWidth, 0, stepY - g.mainHeight
    local function Include(t)
        local x, y = TargetRect(t)
        left, right = min(left, x), max(right, x + stepX + t.width)
        top, bottom = max(top, y), min(bottom, y + stepY - t.height)
    end
    Include(default)
    local scale = min(1, boxWidth / (right - left), boxHeight / (top - bottom))
    local x, y = TargetRect(g)
    local cx, cy = (left + right) / 2, (top + bottom) / 2
    if max(cx - x, x + stepX + g.width - cx) * scale > boxWidth / 2
        or max(y - cy, cy - (y + stepY - g.height)) * scale > boxHeight / 2 then
        Include(g)
        scale = min(1, boxWidth / (right - left), boxHeight / (top - bottom))
        cx, cy = (left + right) / 2, (top + bottom) / 2
    end

    preview.stage:SetScale(scale)
    preview.members[1]:ClearAllPoints()
    preview.members[1]:SetPoint("TOPLEFT", preview.stage, "CENTER", P.Scale(-cx), P.Scale(-cy))
    preview.members[2]:ClearAllPoints()
    preview.members[2]:SetPoint("TOPLEFT", preview.members[1], "TOPLEFT", P.Scale(stepX), P.Scale(stepY))
    preview.stage:ClearAllPoints()
    preview.stage:SetPoint("CENTER", preview, "CENTER", 0, (HintHeight() - PREVIEW_MARGIN) / 2 / scale)
end

local function PaintPreview(layout, g)
    local playerClass = Cell.vars.playerClass
    local otherClass = playerClass == "DRUID" and "PRIEST" or "DRUID"
    local units = {
        {UnitName("player"), 100, playerClass, "caster", 72},
        {LOCALIZED_CLASS_NAMES_MALE[otherClass], 64, otherClass, "melee", 46},
    }
    for i, unit in ipairs(units) do
        local member, target = preview.members[i], preview.targets[i]
        P.Size(member, g.mainWidth, g.mainHeight)
        local r, gr, b = F.GetClassColor(unit[3])
        PaintPreviewUnit(member, layout, unit[1], unit[2], r, gr, b, r, gr, b)
        r, gr, b = unpack(GetDB()["colors"][unit[4]])

        PaintPreviewUnit(target, layout, L[unit[4]], unit[5], r, gr, b, 0, 1, 0.2)
    end
end

function RefreshPreview(repaint)
    local db = GetDB()
    local layout = GetLayout()
    local g = F.GetPartyTargetGeometry(layout)
    if repaint then PaintPreview(layout, g) end
    if not preview.dragging then FitPreview(layout, g) end
    for i, target in ipairs(preview.targets) do
        F.PlacePartyTarget(target, preview.members[i], layout)
    end

    preview.sizer:ClearAllPoints()
    local corner = (not g.vertical and g.before) and "TOPRIGHT" or (g.vertical and g.before) and "BOTTOMLEFT" or "BOTTOMRIGHT"
    preview.sizer:SetPoint("CENTER", preview.mover, corner)

    preview:SetAlpha(db["enabled"] and 1 or 0.35)
    preview.mover:SetShown(db["enabled"])

    preview.notice:SetShown(not IsInParty())
    preview.hint:ClearAllPoints()
    preview.hint:SetPoint("BOTTOMLEFT", P.Scale(6), P.Scale(HintHeight() - PREVIEW_HINT + 5))
    preview.hint:SetPoint("BOTTOMRIGHT", P.Scale(-6), P.Scale(HintHeight() - PREVIEW_HINT + 5))
    if preview.dragging then
        preview.hint:SetFormattedText("%s %d   %s %d   %s %d   %s %d",
            L["Width"], g.width, L["Height"], g.height, L["Spacing"], g.spacing,
            g.vertical and L["Up/Down"] or L["Left/Right"], g.offset)
        preview.hint:SetTextColor(1, 1, 1)
    elseif g.arrow and g.spacing < F.PARTY_TARGET_ARROW_MIN_GAP then
        preview.hint:SetText(L["PARTY_TARGETS_ARROW_NO_ROOM"])
        preview.hint:SetTextColor(1, 0.82, 0)
    else
        preview.hint:SetText(L["PARTY_TARGETS_DRAG_TIPS"])
        preview.hint:SetTextColor(0.67, 0.67, 0.67)
    end
end

local function CreatePane()
    ptPane = Cell.CreateTitledPane(Cell.frames.utilitiesTab, L["Party Targets"], 422, 190)
    ptPane:SetPoint("TOPLEFT", 5, -5)
    ptPane:SetPoint("BOTTOMRIGHT", -5, 5)

    enabledCB = Cell.CreateCheckButton(ptPane, L["Party Targets"], function(checked)
        Apply({["enabled"] = checked})
    end, L["Party Targets"], L["PARTY_TARGETS_TIPS"])
    P.Point(enabledCB, "TOPLEFT", ptPane, "TOPLEFT", 5, -27)

    sideLabel = ptPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    sideLabel:SetText(L["Side"])
    P.Point(sideLabel, "LEFT", enabledCB, "LEFT", 130, 0)

    for i, side in ipairs({"left", "right"}) do
        local b = Cell.CreateButton(ptPane, " ", "accent-hover", {46, 18}, nil, nil, nil, nil, nil,
            L["Side"], L["PARTY_TARGETS_SIDE_TIPS"])
        b.id = side
        if i == 1 then
            P.Point(b, "LEFT", sideLabel, "RIGHT", 6, 0)
        else
            P.Point(b, "LEFT", sideButtons[1], "RIGHT", -1, 0)
        end
        sideButtons[i] = b
    end
    HighlightSide = Cell.CreateButtonGroup(sideButtons, function(side) Apply({["side"] = side}) end)

    arrowCB = Cell.CreateCheckButton(ptPane, L["Arrow"], function(checked)
        local changes = {["arrow"] = checked}

        if checked and F.GetPartyTargetGeometry(GetLayout()).spacing < ARROW_SPACING then changes["spacing"] = ARROW_SPACING end
        Apply(changes)
    end, L["Arrow"], L["PARTY_TARGETS_ARROW_TIPS"])
    P.Point(arrowCB, "LEFT", sideButtons[2], "RIGHT", 20, 0)

    P.Point(CreatePreview(ptPane), "TOPLEFT", enabledCB, "BOTTOMLEFT", 0, -9)

    local styles = Cell.partyTargetStyles
    for i, style in ipairs(styles) do
        local card = CreateStyleCard(ptPane, style)
        if i == 1 then
            P.Point(card, "TOPLEFT", preview, "BOTTOMLEFT", 0, -7)
        else
            P.Point(card, "TOPLEFT", styleCards[i - 1], "TOPRIGHT", (PREVIEW_WIDTH - 98 * #styles) / (#styles - 1), 0)
        end
        styleCards[i] = card
    end
    HighlightStyle = Cell.CreateButtonGroup(styleCards, function(_, card)
        Apply({["style"] = card.style.id})
    end, function(_, card)
        card:SetBackdropBorderColor(Cell.GetAccentColorRGB())
    end, function(_, card)
        card:SetBackdropBorderColor(0, 0, 0, 1)
    end)

    for i, t in ipairs({
        {"width", L["Width"], MIN_WIDTH, MAX_WIDTH},
        {"height", L["Height"], MIN_HEIGHT, MAX_HEIGHT},
        {"spacing", L["Spacing"], MIN_SPACING, MAX_SPACING},
        {"offset", L["Up/Down"], -MAX_OFFSET, MAX_OFFSET},
    }) do
        local key = t[1]
        local slider = Cell.CreateSlider(t[2], ptPane, t[3], t[4], 88, 1, function(value)
            Apply({[key] = value})
        end)
        P.Point(slider, "TOPLEFT", styleCards[1], "BOTTOMLEFT", (i - 1) * 108, -25)

        P.ClearPoints(slider.currentEditBox)
        P.Width(slider.currentEditBox, 34)
        P.Point(slider.currentEditBox, "TOPLEFT", slider, "BOTTOMLEFT", 27, -1)
        sliders[key] = slider
    end

    local anchor, yOffset = sliders["width"], -42
    for _, group in ipairs(Cell.partyTargetColorGroups) do
        local text = ptPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        text:SetText(L[group["heading"]])
        P.Point(text, "TOPLEFT", anchor, "TOPLEFT", 0, yOffset)

        for i, key in ipairs(group["keys"]) do
            local cp = Cell.CreateColorPicker(ptPane, L[key], false, function(r, g, b)
                local c = GetDB()["colors"][key]
                c[1], c[2], c[3] = r, g, b

                Cell.Fire("UpdateTools", "partyTargets")
                for _, card in ipairs(styleCards) do UpdateStyleCard(card, GetLayout()) end
                RefreshPreview(true)
            end)
            colorPickers[key] = cp
            P.Point(cp, "TOPLEFT", text, "BOTTOMLEFT", (i - 1) * 80, -4)
        end

        anchor, yOffset = text, -42
    end

    local tips = ptPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    tips:SetText("|cffababab" .. L["PARTY_TARGETS_PANE_TIPS"])
    tips:SetPoint("BOTTOMLEFT")
    tips:SetPoint("BOTTOMRIGHT")
    tips:SetJustifyH("LEFT")
    tips:SetSpacing(2)

    local resetBtn = Cell.CreateButton(ptPane, L["Restore Defaults"], "red-hover", {110, 20})
    P.Point(resetBtn, "BOTTOMRIGHT", tips, "TOPRIGHT", 0, 4)
    resetBtn:SetScript("OnClick", function()
        RestoreDefaults()
    end)
end

function Refresh(repaint)
    local db = GetDB()
    local layout = GetLayout()
    local g = F.GetPartyTargetGeometry(layout)
    local enabled = db["enabled"]

    enabledCB:SetChecked(enabled)
    arrowCB:SetChecked(g.arrow)

    --! translated as the MOUSE buttons ("左键" / "右键"), not as directions
    sideButtons[1]:SetText(g.vertical and L["LEFT"] or L["TOP"])
    sideButtons[2]:SetText(g.vertical and L["RIGHT"] or L["BOTTOM"])

    HighlightSide(enabled and db["side"])

    for _, card in ipairs(styleCards) do
        UpdateStyleCard(card, layout)
        card:SetAlpha(enabled and 1 or 0.4)
    end
    HighlightStyle(enabled and MatchStyle(layout, db))

    sliders["width"]:UpdateMinMaxValues(min(MIN_WIDTH, g.mainWidth), max(MAX_WIDTH, g.mainWidth))
    sliders["height"]:UpdateMinMaxValues(min(MIN_HEIGHT, g.mainHeight), max(MAX_HEIGHT, g.mainHeight))
    sliders["width"]:SetValue(g.width)
    sliders["height"]:SetValue(g.height)
    sliders["spacing"]:SetValue(g.spacing)
    sliders["offset"]:SetLabel(g.vertical and L["Up/Down"] or L["Left/Right"])
    sliders["offset"]:SetValue(g.offset)

    for key, cp in pairs(colorPickers) do
        cp:SetColor(db["colors"][key])
        cp:SetEnabled(enabled)
    end
    Cell.SetEnabled(enabled, sideLabel, arrowCB, unpack(sideButtons))
    Cell.SetEnabled(enabled, unpack(styleCards))
    for _, slider in pairs(sliders) do slider:SetEnabled(enabled) end

    RefreshPreview(repaint)
end

function RestoreDefaults()
    local t = GetDB()
    local enabled = t["enabled"]

    wipe(t)
    for key, value in pairs(Cell.defaults.partyTargets) do
        t[key] = type(value) == "table" and F.Copy(value) or value
    end
    t["enabled"] = enabled

    Cell.Fire("UpdateTools", "partyTargets")
    Refresh(true)
end

local init
local function ShowUtilitySettings(which)
    if which == "partyTargets" then
        if not init then
            init = true
            CreatePane()
        end

        Refresh(true)
        ptPane:Show()

    elseif init then
        ptPane:Hide()
    end
end
Cell.RegisterCallback("ShowUtilitySettings", "PartyTargets_ShowUtilitySettings", ShowUtilitySettings)

Cell.RegisterCallback("UpdateLayout", "PartyTargets_UpdateLayout", function()
    if ptPane and ptPane:IsVisible() and not preview.dragging then Refresh(true) end
end)
