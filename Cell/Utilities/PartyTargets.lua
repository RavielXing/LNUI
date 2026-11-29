local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local P = Cell.pixelPerfectFuncs

Cell.defaults.partyTargets = {
    ["enabled"] = false,

    ["side"] = "right",
    ["spacing"] = 3,

    ["width"] = 0,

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

local ptPane, enabledCB, sideDD, spacingSlider, widthSlider
local colorPickers = {}

local RestoreDefaults

local function Save(key, value)
    CellDB["tools"]["partyTargets"][key] = value
    Cell.Fire("UpdateTools", "partyTargets")
end

local function CreatePane()
    ptPane = Cell.CreateTitledPane(Cell.frames.utilitiesTab, L["Party Targets"], 422, 190)
    ptPane:SetPoint("TOPLEFT", 5, -5)
    ptPane:SetPoint("BOTTOMRIGHT", -5, 5)

    enabledCB = Cell.CreateCheckButton(ptPane, L["Party Targets"], function(checked)
        Cell.SetEnabled(checked, sideDD, spacingSlider, widthSlider)
        for _, cp in pairs(colorPickers) do cp:SetEnabled(checked) end
        Save("enabled", checked)
    end, L["Party Targets"], L["PARTY_TARGETS_TIPS"])
    P.Point(enabledCB, "TOPLEFT", ptPane, "TOPLEFT", 5, -27)
    Cell.RegisterForCloseDropdown(enabledCB)

    sideDD = Cell.CreateDropdown(ptPane, 120)
    P.Point(sideDD, "TOPLEFT", enabledCB, "TOPLEFT", 0, -55)
    sideDD:SetItems({

        --! translated as the MOUSE buttons ("左键" / "右键"), not as directions
        {["text"] = L["LEFT"], ["value"] = "left", ["onClick"] = function() Save("side", "left") end},
        {["text"] = L["RIGHT"], ["value"] = "right", ["onClick"] = function() Save("side", "right") end},
    })

    local sideText = ptPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    sideText:SetText(L["Side"])
    P.Point(sideText, "BOTTOMLEFT", sideDD, "TOPLEFT", 0, 1)
    Cell.SetTooltips(sideDD, "ANCHOR_TOPLEFT", 0, 3, L["Side"], L["PARTY_TARGETS_SIDE_TIPS"])

    spacingSlider = Cell.CreateSlider(L["Spacing"], ptPane, 0, 10, 120, 1, function(value)
        Save("spacing", value)
    end)
    P.Point(spacingSlider, "TOPLEFT", sideDD, "TOPLEFT", 146, 0)

    widthSlider = Cell.CreateSlider(L["Width"], ptPane, 0, 200, 120, 1, function(value)
        Save("width", value)
    end, nil, nil, L["Width"], L["PARTY_TARGETS_WIDTH_TIPS"])
    P.Point(widthSlider, "TOPLEFT", spacingSlider, "TOPLEFT", 146, 0)

    local anchor, yOffset = sideDD, -55
    for _, group in ipairs(Cell.partyTargetColorGroups) do
        local text = ptPane:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
        text:SetText(L[group["heading"]])
        P.Point(text, "TOPLEFT", anchor, "TOPLEFT", 0, yOffset)

        for i, key in ipairs(group["keys"]) do
            local cp = Cell.CreateColorPicker(ptPane, L[key], false, function(r, g, b)
                local c = CellDB["tools"]["partyTargets"]["colors"][key]
                c[1], c[2], c[3] = r, g, b

                Cell.Fire("UpdateTools", "partyTargets")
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

local function LoadDB()
    local db = CellDB["tools"]["partyTargets"]
    enabledCB:SetChecked(db["enabled"])
    sideDD:SetSelectedValue(db["side"])
    spacingSlider:SetValue(db["spacing"])
    widthSlider:SetValue(db["width"])
    for key, cp in pairs(colorPickers) do
        cp:SetColor(db["colors"][key])
        cp:SetEnabled(db["enabled"])
    end
    Cell.SetEnabled(db["enabled"], sideDD, spacingSlider, widthSlider)
end

function RestoreDefaults()
    local t = CellDB["tools"]["partyTargets"]
    local enabled = t["enabled"]

    wipe(t)
    for key, value in pairs(Cell.defaults.partyTargets) do
        t[key] = type(value) == "table" and F.Copy(value) or value
    end
    t["enabled"] = enabled

    Cell.Fire("UpdateTools", "partyTargets")
    LoadDB()
end

local init
local function ShowUtilitySettings(which)
    if which == "partyTargets" then
        if not init then
            init = true
            CreatePane()
        end

        LoadDB()
        ptPane:Show()

    elseif init then
        ptPane:Hide()
    end
end
Cell.RegisterCallback("ShowUtilitySettings", "PartyTargets_ShowUtilitySettings", ShowUtilitySettings)
