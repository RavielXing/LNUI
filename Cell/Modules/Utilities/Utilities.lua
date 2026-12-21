local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local P = Cell.pixelPerfectFuncs

local utilitiesTab = Cell.CreateFrame("CellOptionsFrame_UtilitiesTab", Cell.frames.optionsFrame, nil, nil, true)
Cell.frames.utilitiesTab = utilitiesTab
utilitiesTab:SetAllPoints(Cell.frames.optionsFrame)
utilitiesTab:Hide()

local buttons = {}
local listFrame, lastShown

local function UpdateFontString(b)
    local fs = b:GetFontString()
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", 3, 0)
    fs:SetPoint("RIGHT", -3, 0)
    fs:SetWordWrap(true)
    fs:SetSpacing(3)
end

function F.CreateUtilityList(anchor)
    listFrame = CreateFrame("Frame", nil, Cell.frames.optionsFrame, "BackdropTemplate")
    Cell.StylizeFrame(listFrame, {0,1,0,0.1}, {0,0,0,1})
    listFrame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 1, 0)
    listFrame:Hide()

    Cell.StylizeFrame(listFrame, nil, Cell.GetAccentColorTable())

    local dumbFS1 = listFrame:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    dumbFS1:SetText(L["Quick Assist"])

    local dumbFS3 = listFrame:CreateFontString(nil, "OVERLAY", "CELL_FONT_WIDGET")
    dumbFS3:SetText(L["Click-Casting Hints"])

    buttons["raidTools"] = Cell.CreateButton(listFrame, L["Raid Tools"], "transparent-accent", {20, 20}, true)
    buttons["raidTools"].id = "raidTools"
    buttons["raidTools"]:SetPoint("TOPLEFT")
    buttons["raidTools"]:SetPoint("TOPRIGHT")

    local lastButton
    if Cell.isRetail then
        buttons["quickAssist"] = Cell.CreateButton(listFrame, L["Quick Assist"], "transparent-accent", {20, 20}, true)
        buttons["quickAssist"].id = "quickAssist"
        buttons["quickAssist"]:SetPoint("TOPLEFT", buttons["raidTools"], "BOTTOMLEFT")
        buttons["quickAssist"]:SetPoint("TOPRIGHT", buttons["raidTools"], "BOTTOMRIGHT")

        buttons["quickCast"] = Cell.CreateButton(listFrame, L["Quick Cast"], "transparent-accent", {20, 20}, true)
        buttons["quickCast"].id = "quickCast"
        buttons["quickCast"]:SetPoint("TOPLEFT", buttons["quickAssist"], "BOTTOMLEFT")
        buttons["quickCast"]:SetPoint("TOPRIGHT", buttons["quickAssist"], "BOTTOMRIGHT")
        lastButton = buttons["quickCast"]
    else
        lastButton = buttons["raidTools"]
    end

    buttons["clickCastingHints"] = Cell.CreateButton(listFrame, L["Click-Casting Hints"], "transparent-accent", {20, 20}, true)
    buttons["clickCastingHints"].id = "clickCastingHints"
    buttons["clickCastingHints"]:SetPoint("TOPLEFT", lastButton, "BOTTOMLEFT")
    buttons["clickCastingHints"]:SetPoint("TOPRIGHT", lastButton, "BOTTOMRIGHT")

    buttons["partyTargets"] = Cell.CreateButton(listFrame, L["Party Targets"], "transparent-accent", {20, 20}, true)
    buttons["partyTargets"].id = "partyTargets"
    buttons["partyTargets"]:SetPoint("TOPLEFT", buttons["clickCastingHints"], "BOTTOMLEFT")
    buttons["partyTargets"]:SetPoint("TOPRIGHT", buttons["clickCastingHints"], "BOTTOMRIGHT")

    local listWidth = ceil(max(dumbFS1:GetStringWidth(), dumbFS3:GetStringWidth())) + 13
    P.Size(listFrame, listWidth, 20 * (Cell.isRetail and 5 or 3))

    local highlight = Cell.CreateButtonGroup(buttons, function(id)
        lastShown = id
        anchor:Click()
        Cell.Fire("ShowUtilitySettings", id)
        listFrame:Hide()
    end)
    highlight("raidTools")
end

function F.ShowUtilityList()
    listFrame:SetFrameStrata("TOOLTIP")
    listFrame:Show()
end

function F.HideUtilityList()
    if listFrame then listFrame:Hide() end
end

function F.IsUtilityListMouseover()
    return listFrame and listFrame:IsMouseOver()
end

local utilityHeight = {
    ["raidTools"] = 340,
    ["quickAssist"] = 510,
    ["quickCast"] = 510,

    ["clickCastingHints"] = 492,
    ["partyTargets"] = 528, 
}

local init
local function ShowTab(tab)
    if tab == "utilities" then
        if not init then
            init = true
            lastShown = lastShown or "raidTools"
        end
        Cell.Fire("ShowUtilitySettings", lastShown)
        utilitiesTab:Show()
    else
        utilitiesTab:Hide()
    end
end
Cell.RegisterCallback("ShowOptionsTab", "UtilitiesTab_ShowTab", ShowTab)

Cell.RegisterCallback("ShowUtilitySettings", "UtilitiesTab_ShowUtilitySettings", function(which)
    P.Height(Cell.frames.optionsFrame, utilityHeight[which])
end)

function F.ShowQuickAssistTab()
    buttons["quickAssist"]:Click()
end

function F.ShowClickCastingHintsTab()
    if buttons["clickCastingHints"] then buttons["clickCastingHints"]:Click() end
end