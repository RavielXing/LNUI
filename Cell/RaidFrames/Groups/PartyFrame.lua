local _, Cell = ...
local F = Cell.funcs
local B = Cell.bFuncs
local P = Cell.pixelPerfectFuncs

local partyFrame = CreateFrame("Frame", "CellPartyFrame", Cell.frames.mainFrame, "SecureFrameTemplate")
Cell.frames.partyFrame = partyFrame
partyFrame:SetAllPoints(Cell.frames.mainFrame)

local header = CreateFrame("Frame", "CellPartyFrameHeader", partyFrame, "SecureGroupHeaderTemplate")
header:SetAttribute("template", "CellUnitButtonTemplate")

function header:UpdateButtonUnit(bName, unit)
    if not unit then return end

    _G[bName].unit = unit

    local petUnit, targetUnit
    if unit == "player" then
        petUnit = "pet"
        targetUnit = "target"
    else
        petUnit = string.gsub(unit, "party", "partypet")
        targetUnit = unit.."target"
    end
    Cell.unitButtons.party.units[unit] = _G[bName]
    Cell.unitButtons.party.units[petUnit] = _G[bName].petButton

    if _G[bName].targetButton then
        Cell.unitButtons.party.units[targetUnit] = _G[bName].targetButton
    end
end

header:SetAttribute("_initialAttributeNames", "refreshUnitChange")
header:SetAttribute("_initialAttribute-refreshUnitChange", [[
    local unit = self:GetAttribute("unit")
    local header = self:GetParent()
    local petButton = self:GetFrameRef("petButton")

    -- print(self:GetName(), unit, petButton)

    if petButton and header:GetAttribute("showPartyPets") and not header:GetAttribute("partyDetached") then
        local petUnit
        if unit == "player" then
            petUnit = "pet"
        else
            petUnit = string.gsub(unit, "party", "partypet")
        end
        petButton:SetAttribute("unit", petUnit)
        RegisterUnitWatch(petButton)
    end

    --! fix from MiliUI: party targets. All three attributes are set HERE, in the secure
    --! environment, and not from a Lua OnAttributeChanged hook: the buttons are protected,
    --! SetAttribute on a protected frame is refused in combat, and "who sits in which slot"
    --! is exactly what changes in combat (someone dies out of the party, roles resort).
    --! Blizzard runs this closure for every DISPLAYED child, so `unit` is never nil here;
    --! surplus slots are hidden by the header instead, which hides this child with them.
    local targetButton = self:GetFrameRef("targetButton")
    if targetButton and header:GetAttribute("showPartyTargets") then
        if unit == "player" then
            targetButton:SetAttribute("unit", "target")
            targetButton:SetAttribute("refreshOnUpdate", nil)
            targetButton:SetAttribute("updateOnTargetChanged", true)
        else
            targetButton:SetAttribute("unit", unit.."target")
            --! no UNIT_TARGET-style event reaches a partyNtarget token, so this one rides
            --! the shared 0.25s tick driver, exactly as a Spotlight bound to "XXtarget" does
            targetButton:SetAttribute("refreshOnUpdate", true)
            targetButton:SetAttribute("updateOnTargetChanged", nil)
        end
        RegisterUnitWatch(targetButton)
    end

    header:CallMethod("UpdateButtonUnit", self:GetName(), unit)
]])

header:SetAttribute("point", "TOP")
header:SetAttribute("xOffset", 0)
header:SetAttribute("yOffset", -1)
header:SetAttribute("maxColumns", 1)
header:SetAttribute("unitsPerColumn", 5)
header:SetAttribute("showPlayer", true)
header:SetAttribute("showParty", true)

header:SetAttribute("startingIndex", -4)
header:Show()
header:SetAttribute("startingIndex", 1)

for i, playerButton in ipairs(header) do

    local petButton = CreateFrame("Button", playerButton:GetName().."Pet", playerButton, "CellUnitButtonTemplate")

    petButton:SetIgnoreParentAlpha(true)

    petButton:SetAttribute("toggleForVehicle", false)

    playerButton.petButton = petButton
    SecureHandlerSetFrameRef(playerButton, "petButton", petButton)

    local targetButton = CreateFrame("Button", playerButton:GetName().."Target", playerButton, "CellUnitButtonTemplate")
    targetButton:SetIgnoreParentAlpha(true)

    targetButton:SetAttribute("toggleForVehicle", false)

    targetButton.isSpotlight = true

    targetButton.isPartyTarget = true
    targetButton.isTrimmed = true

    playerButton.targetButton = targetButton
    SecureHandlerSetFrameRef(playerButton, "targetButton", targetButton)

    playerButton.targetSlot = CreateFrame("Frame", playerButton:GetName().."TargetSlot", playerButton, "SecureFrameTemplate")

    Cell.unitButtons.party["player"..i] = playerButton
    Cell.unitButtons.party["pet"..i] = petButton
    Cell.unitButtons.partyTarget[i] = targetButton

    _G["CellPartyFrameMember"..i] = playerButton
end

local function GetPartyTargetsDB()
    return CellDB and CellDB["tools"] and CellDB["tools"]["partyTargets"]
end

function F.GetPartyTargetsSide(layout)
    local db = GetPartyTargetsDB()
    if not (db and db["enabled"]) then return end
    layout = layout or Cell.vars.currentLayoutTable
    if not layout then return end
    local side = db["side"] or "right"
    if layout["main"]["orientation"] == "vertical" then return side end
    return side == "left" and "top" or "bottom"
end

local STYLE_MIN_WIDTH, STYLE_MIN_HEIGHT = 30, 16

function F.GetPartyTargetGeometry(layout, db)
    db = db or GetPartyTargetsDB() or Cell.defaults.partyTargets
    local mainWidth, mainHeight = unpack(layout["main"]["size"])

    local width, height, spacing, offset, arrow
    local style = db["style"] and Cell.partyTargetStyles[db["style"]]
    if style then
        width = style.width < 1 and max(STYLE_MIN_WIDTH, floor(mainWidth * style.width + 0.5)) or mainWidth
        height = style.height < 1 and max(STYLE_MIN_HEIGHT, floor(mainHeight * style.height + 0.5)) or mainHeight
        spacing, offset, arrow = style.spacing, 0, style.arrow
    else
        width = (db["width"] or 0) > 0 and db["width"] or mainWidth
        height = (db["height"] or 0) > 0 and db["height"] or mainHeight
        spacing, offset, arrow = db["spacing"] or 3, db["offset"] or 0, db["arrow"]
    end

    local g = {
        mainWidth = mainWidth, mainHeight = mainHeight,
        width = width, height = height,
        spacing = spacing, offset = offset,
        arrow = arrow and true or false,
        vertical = layout["main"]["orientation"] == "vertical",
        before = (db["side"] or "right") == "left", 
    }
    g.fitted = g.width ~= mainWidth or g.height ~= mainHeight
    if g.vertical then
        g.inset = floor((mainHeight - g.height) / 2)
    else
        g.inset = floor((mainWidth - g.width) / 2)
    end
    return g
end

local ARROW_SIZE, ARROW_MIN_GAP, ARROW_GLYPH = 14, 5, 42 / 64
F.PARTY_TARGET_ARROW_MIN_GAP = ARROW_MIN_GAP

local function UpdatePartyTargetArrow(b, g)
    local arrow = b.partyTargetArrow
    if not (g.arrow and g.spacing >= ARROW_MIN_GAP) then
        if arrow then arrow:Hide() end
        return
    end

    if not arrow then

        arrow = b:CreateTexture(nil, "OVERLAY")
        arrow:SetTexture("Interface\\AddOns\\Cell\\Media\\Icons\\target-arrow.png")
        b.partyTargetArrow = arrow
    end

    local size = min(ARROW_SIZE, g.spacing / ARROW_GLYPH)
    arrow:SetSize(size, size)
    arrow:ClearAllPoints()

    local half = P.Scale(g.spacing) / 2
    if g.vertical then
        arrow:SetPoint("CENTER", b, g.before and "RIGHT" or "LEFT", g.before and half or -half, 0)
        arrow:SetRotation(g.before and math.pi or 0)
    else
        arrow:SetPoint("CENTER", b, g.before and "BOTTOM" or "TOP", 0, g.before and -half or half)
        arrow:SetRotation(g.before and math.pi / 2 or -math.pi / 2)
    end
    arrow:Show()
end

function F.PlacePartyTarget(b, playerButton, layout, slot)
    local g = F.GetPartyTargetGeometry(layout)
    local away = P.Scale(g.spacing)

    P.Size(b, g.width, g.height)
    b:ClearAllPoints()
    if g.vertical then
        local y = P.Scale(g.offset - g.inset)
        if g.before then
            b:SetPoint("TOPRIGHT", playerButton, "TOPLEFT", -away, y)
        else
            b:SetPoint("TOPLEFT", playerButton, "TOPRIGHT", away, y)
        end
    else

        local x = P.Scale(g.inset + g.offset)
        if g.before then
            b:SetPoint("BOTTOMLEFT", playerButton, "TOPLEFT", x, away)
        else
            b:SetPoint("TOPLEFT", playerButton, "BOTTOMLEFT", x, -away)
        end
    end

    if slot then
        slot:ClearAllPoints()
        if g.vertical then
            slot:SetSize(max(away + P.Scale(g.width), 1), P.Scale(g.mainHeight))
            slot:SetPoint(g.before and "TOPRIGHT" or "TOPLEFT", playerButton, g.before and "TOPLEFT" or "TOPRIGHT")
        else
            slot:SetSize(P.Scale(g.mainWidth), max(away + P.Scale(g.height), 1))
            slot:SetPoint(g.before and "BOTTOMLEFT" or "TOPLEFT", playerButton, g.before and "TOPLEFT" or "BOTTOMLEFT")
        end
    end

    UpdatePartyTargetArrow(b, g)

    b._ptFitted = g.fitted
    B.LayoutPartyTargetText(b)
end

local function WantPetChain(layout)
    local side = F.GetPartyTargetsSide(layout)
    if not side then return false end
    if not F.ArePetsBesideMembers(layout) then return false end

    local anchor = layout["main"]["anchor"]
    if layout["main"]["orientation"] == "vertical" then

        return side == (strfind(anchor, "LEFT$") and "right" or "left")
    end

    return side == (strfind(anchor, "^BOTTOM") and "top" or "bottom")
end

local petChainApplied = false

local PartyFrame_UpdateLayout

local partyTargetsDelay = CreateFrame("Frame")
partyTargetsDelay:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    F.UpdatePartyTargets()
end)

function F.UpdatePartyTargets()
    local layout = Cell.vars.currentLayoutTable
    if not layout then return end

    if InCombatLockdown() then
        partyTargetsDelay:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    partyTargetsDelay:UnregisterEvent("PLAYER_REGEN_ENABLED")

    local db = GetPartyTargetsDB()
    local enabled = db and db["enabled"] and true or false

    for _, playerButton in ipairs(header) do
        local b = playerButton.targetButton
        F.PlacePartyTarget(b, playerButton, layout, playerButton.targetSlot)

        B.SetOrientation(b, layout["barOrientation"][1], layout["barOrientation"][2])

        B.SetPowerSize(b, 0)

        if not enabled then
            UnregisterUnitWatch(b)
            b:SetAttribute("unit", nil)
            b:SetAttribute("refreshOnUpdate", nil)
            b:SetAttribute("updateOnTargetChanged", nil)
            b:Hide()
        end
    end

    if header:GetAttribute("showPartyTargets") ~= enabled then
        header:SetAttribute("showPartyTargets", enabled)
    end

    if Cell.vars.groupType == "party" and WantPetChain(layout) ~= petChainApplied then
        PartyFrame_UpdateLayout(Cell.vars.currentLayout, "pet-arrangement")
    end

    if F.UpdateNPCFrameAnchor then F.UpdateNPCFrameAnchor() end
end

function PartyFrame_UpdateLayout(layout, which)

    if Cell.vars.groupType ~= "party" or Cell.vars.isHidden then
        UnregisterAttributeDriver(partyFrame, "state-visibility")
        partyFrame:Hide()
        return
    else
        RegisterAttributeDriver(partyFrame, "state-visibility", "[@raid1,exists] hide;[@party1,exists] show;[group:party] show;hide")
    end

    layout = CellDB["layouts"][layout]

    if not which or which == "main-arrangement" or which == "pet-arrangement" then
        local orientation = layout["main"]["orientation"]
        local anchor = layout["main"]["anchor"]
        local spacingX = layout["main"]["spacingX"]
        local spacingY = layout["main"]["spacingY"]
        local petSpacingX = layout["pet"]["sameArrangementAsMain"] and spacingX or layout["pet"]["spacingX"]
        local petSpacingY = layout["pet"]["sameArrangementAsMain"] and spacingY or layout["pet"]["spacingY"]

        local point, playerAnchorPoint, petAnchorPoint, playerSpacing, petSpacing, headerPoint
        if orientation == "vertical" then
            if anchor == "BOTTOMLEFT" then
                point, playerAnchorPoint, petAnchorPoint = "BOTTOMLEFT", "TOPLEFT", "BOTTOMRIGHT"
                headerPoint = "BOTTOM"
                playerSpacing = spacingY
                petSpacing = petSpacingX
            elseif anchor == "BOTTOMRIGHT" then
                point, playerAnchorPoint, petAnchorPoint = "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMLEFT"
                headerPoint = "BOTTOM"
                playerSpacing = spacingY
                petSpacing = -petSpacingX
            elseif anchor == "TOPLEFT" then
                point, playerAnchorPoint, petAnchorPoint = "TOPLEFT", "BOTTOMLEFT", "TOPRIGHT"
                headerPoint = "TOP"
                playerSpacing = -spacingY
                petSpacing = petSpacingX
            elseif anchor == "TOPRIGHT" then
                point, playerAnchorPoint, petAnchorPoint = "TOPRIGHT", "BOTTOMRIGHT", "TOPLEFT"
                headerPoint = "TOP"
                playerSpacing = -spacingY
                petSpacing = -petSpacingX
            end

            header:SetAttribute("xOffset", 0)
            header:SetAttribute("yOffset", P.Scale(playerSpacing))
        else

            if anchor == "BOTTOMLEFT" then
                point, playerAnchorPoint, petAnchorPoint = "BOTTOMLEFT", "BOTTOMRIGHT", "TOPLEFT"
                headerPoint = "LEFT"
                playerSpacing = spacingX
                petSpacing = petSpacingY
            elseif anchor == "BOTTOMRIGHT" then
                point, playerAnchorPoint, petAnchorPoint = "BOTTOMRIGHT", "BOTTOMLEFT", "TOPRIGHT"
                headerPoint = "RIGHT"
                playerSpacing = -spacingX
                petSpacing = petSpacingY
            elseif anchor == "TOPLEFT" then
                point, playerAnchorPoint, petAnchorPoint = "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT"
                headerPoint = "LEFT"
                playerSpacing = spacingX
                petSpacing = -petSpacingY
            elseif anchor == "TOPRIGHT" then
                point, playerAnchorPoint, petAnchorPoint = "TOPRIGHT", "TOPLEFT", "BOTTOMRIGHT"
                headerPoint = "RIGHT"
                playerSpacing = -spacingX
                petSpacing = -petSpacingY
            end

            header:SetAttribute("xOffset", P.Scale(playerSpacing))
            header:SetAttribute("yOffset", 0)
        end

        header:ClearAllPoints()
        header:SetPoint(point)
        header:SetAttribute("point", headerPoint)

        header:SetAttribute("sortDir", select(2, F.GetMemberOrder(layout["main"])) and "DESC" or "ASC")

        petChainApplied = WantPetChain(layout)

        for j = 1, 5 do
            header[j]:ClearAllPoints()

            header[j].petButton:ClearAllPoints()
            local petRel = petChainApplied and header[j].targetSlot or header[j]
            if orientation == "vertical" then
                header[j].petButton:SetPoint(point, petRel, petAnchorPoint, P.Scale(petSpacing), 0)
            else
                header[j].petButton:SetPoint(point, petRel, petAnchorPoint, 0, P.Scale(petSpacing))
            end

            F.PlacePartyTarget(header[j].targetButton, header[j], layout, header[j].targetSlot)
        end
        header:SetAttribute("unitsPerColumn", 5)
    end

    if not which or strfind(which, "size$") or strfind(which, "power$") or which == "barOrientation" or which == "powerFilter" then
        for i, playerButton in ipairs(header) do
            local petButton = playerButton.petButton

            local targetButton = playerButton.targetButton

            if not which or strfind(which, "size$") then
                local width, height = unpack(layout["main"]["size"])
                P.Size(playerButton, width, height)
                header:SetAttribute("buttonWidth", P.Scale(width))
                header:SetAttribute("buttonHeight", P.Scale(height))
                if layout["pet"]["sameSizeAsMain"] then
                    P.Size(petButton, width, height)
                else
                    P.Size(petButton, layout["pet"]["size"][1], layout["pet"]["size"][2])
                end

                F.PlacePartyTarget(targetButton, playerButton, layout, playerButton.targetSlot)
            end

            if not which or which == "barOrientation" then
                B.SetOrientation(playerButton, layout["barOrientation"][1], layout["barOrientation"][2])
                B.SetOrientation(petButton, layout["barOrientation"][1], layout["barOrientation"][2])
                B.SetOrientation(targetButton, layout["barOrientation"][1], layout["barOrientation"][2])
            end

            if not which or strfind(which, "power$") or which == "barOrientation" or which == "powerFilter" then
                B.SetPowerSize(playerButton, layout["main"]["powerSize"])
                if layout["pet"]["sameSizeAsMain"] then
                    B.SetPowerSize(petButton, layout["main"]["powerSize"])
                else
                    B.SetPowerSize(petButton, layout["pet"]["powerSize"])
                end
                B.SetPowerSize(targetButton, 0)
            end
        end
    end

    if not which or which == "pet" then
        header:SetAttribute("showPartyPets", layout["pet"]["partyEnabled"])

        header:SetAttribute("partyDetached", not F.ArePetsBesideMembers(layout))
        if F.ArePetsBesideMembers(layout) then
            for i, playerButton in ipairs(header) do
                RegisterUnitWatch(playerButton.petButton)
            end
        else
            for i, playerButton in ipairs(header) do
                UnregisterUnitWatch(playerButton.petButton)
                playerButton.petButton:Hide()
            end
        end
    end

    if not which then
        F.UpdatePartyTargets()
    end

    if not which or which == "sort" then
        if layout["main"]["sortByRole"] then
            header:SetAttribute("sortMethod", "NAME")
            local order = table.concat(layout["main"]["roleOrder"], ",")..",NONE"
            header:SetAttribute("groupingOrder", order)
            header:SetAttribute("groupBy", "ASSIGNEDROLE")
        else
            header:SetAttribute("sortMethod", "INDEX")
            header:SetAttribute("groupingOrder", "")
            header:SetAttribute("groupBy", nil)
        end
    end

    if not which or which == "hideSelf" then
        header:SetAttribute("showPlayer", not layout["main"]["hideSelf"])
    end
end
Cell.RegisterCallback("UpdateLayout", "PartyFrame_UpdateLayout", PartyFrame_UpdateLayout)
