local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local B = Cell.bFuncs
local A = Cell.animations
local P = Cell.pixelPerfectFuncs

local npcFrame = CreateFrame("Frame", "CellNPCFrame", Cell.frames.mainFrame, "SecureHandlerStateTemplate")
Cell.frames.npcFrame = npcFrame

local anchors = {
    ["solo"] = CellSoloFramePlayer,
    ["party"] = CellPartyFrameHeaderUnitButton1Pet,
    ["raid"] = CellNPCFrameAnchor,

    ["partyTarget"] = CellPartyFrameHeaderUnitButton1Target,
}

for k, v in pairs(anchors) do
    npcFrame:SetFrameRef(k, v)
end

local tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY

local separateAnchor = CreateFrame("Frame", "CellSeparateNPCFrameAnchor", Cell.frames.mainFrame, "BackdropTemplate")
Cell.frames.separateNpcFrameAnchor = separateAnchor
separateAnchor:SetMovable(true)
separateAnchor:SetClampedToScreen(true)
P.Size(separateAnchor, 20, 10)
PixelUtil.SetPoint(separateAnchor, "TOPLEFT", CellParent, "CENTER", 1, -1)

local hoverFrame = CreateFrame("Frame", nil, npcFrame)
hoverFrame:SetPoint("TOP", separateAnchor, 0, 1)
hoverFrame:SetPoint("BOTTOM", separateAnchor, 0, -1)
hoverFrame:SetPoint("LEFT", separateAnchor, -1, 0)
hoverFrame:SetPoint("RIGHT", separateAnchor, 1, 0)

A.ApplyFadeInOutToMenu(separateAnchor, hoverFrame)

local dumb = Cell.CreateButton(separateAnchor, nil, "accent", {20, 10}, false, true)
dumb:Hide()
dumb:SetFrameStrata("MEDIUM")
dumb:SetAllPoints(separateAnchor)
dumb:SetScript("OnDragStart", function()
    F.StartAnchorMoving(separateAnchor, function()
        P.SavePosition(separateAnchor, Cell.vars.currentLayoutTable["npc"]["position"])
    end)
end)
dumb:SetScript("OnDragStop", function()
    F.StopAnchorMoving()
end)
dumb:HookScript("OnEnter", function()
    hoverFrame:GetScript("OnEnter")(hoverFrame)
    CellTooltip:SetOwner(dumb, "ANCHOR_NONE")
    CellTooltip:SetPoint(tooltipPoint, dumb, tooltipRelativePoint, tooltipX, tooltipY)
    CellTooltip:AddLine(L["Friendly NPC Frame"])
    CellTooltip:Show()
end)
dumb:HookScript("OnLeave", function()
    hoverFrame:GetScript("OnLeave")(hoverFrame)
    CellTooltip:Hide()
end)

function npcFrame:UpdateSeparateAnchor()
    local show
    if Cell.vars.currentLayoutTable["npc"]["separate"] then
        for _, b in ipairs(Cell.unitButtons.npc) do
            show = b:IsShown()
            if show then break end
        end
    end

    hoverFrame:EnableMouse(show)
    if show then
        dumb:Show()
        if CellDB["general"]["fadeOut"] then
            if hoverFrame:IsMouseOver() then
                separateAnchor.fadeIn:Play()
            else
                separateAnchor.fadeOut:GetScript("OnFinished")(separateAnchor.fadeOut)
            end
        end
    else
        dumb:Hide()
    end
end

local pointUpdater = [[
    local orientation, point, anchorPoint, unitSpacing = ...
    -- print(orientation, point, anchorPoint, unitSpacing)
    local last
    for i = 1, 8 do
        local button = self:GetFrameRef("button"..i)
        button:ClearAllPoints()
        if button:IsVisible() then
            if last then
                -- NOTE: anchor to last
                if orientation == "vertical" then
                    button:SetPoint(point, last, anchorPoint, 0, unitSpacing)
                else
                    button:SetPoint(point, last, anchorPoint, unitSpacing, 0)
                end
            else
                button:SetPoint("TOPLEFT", self)
            end
            last = button
        end
    end

    self:CallMethod("UpdateSeparateAnchor")
]]
npcFrame:SetAttribute("pointUpdater", pointUpdater)

for i = 1, 8 do
    local button = CreateFrame("Button", npcFrame:GetName().."Button"..i, npcFrame, "CellUnitButtonTemplate")
    tinsert(Cell.unitButtons.npc, button)

    button:HookScript("OnShow", function()
        Cell.unitButtons.npc.units["boss"..i] = button
    end)
    button:HookScript("OnHide", function()
        Cell.unitButtons.npc.units["boss"..i] = nil
    end)

    button:SetAttribute("unit", "boss"..i)

    npcFrame:SetFrameRef("button"..i, button)

    button.helper = CreateFrame("Frame", nil, button, "SecureHandlerShowHideTemplate")
    button.helper:SetFrameRef("npcFrame", npcFrame)
    button.helper:SetAttribute("pointUpdater", [[
        local orientation = self:GetAttribute("orientation")
        local point = self:GetAttribute("point")
        local anchorPoint = self:GetAttribute("anchorPoint")
        local unitSpacing = self:GetAttribute("unitSpacing")

        local npcFrame = self:GetFrameRef("npcFrame")
        self:RunFor(npcFrame, npcFrame:GetAttribute("pointUpdater"), orientation, point, anchorPoint, unitSpacing)
    ]])
    button.helper:SetAttribute("_onshow", [[ self:RunAttribute("pointUpdater") ]])
    button.helper:SetAttribute("_onhide", [[ self:RunAttribute("pointUpdater") ]])
end

local boss678_guidToButton = {}
local boss678_buttonToGuid = {}

for i = 6, 8 do
    local button = Cell.unitButtons.npc[i]

    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event)
        if event == "UNIT_AURA" then
            B.UpdateAuras(button)
        else
            B.UpdateHealth(button)
        end
    end)

    button.helper:HookScript("OnShow", function()
        local guid = UnitGUID(button.states.unit)
        if not guid then return end

        boss678_buttonToGuid[i] = guid
        boss678_guidToButton[guid] = button

        B.UpdateAll(button)

        local unit = button.states.unit
        if unit then
            events:RegisterUnitEvent("UNIT_HEALTH", unit)
            events:RegisterUnitEvent("UNIT_MAXHEALTH", unit)
            events:RegisterUnitEvent("UNIT_AURA", unit)
        end
    end)

    button.helper:HookScript("OnHide", function()
        boss678_guidToButton[boss678_buttonToGuid[i] or ""] = nil
        boss678_buttonToGuid[i] = nil

        button.helper.elapsed = nil
        button.helper.elapsed2 = nil
        button.helper.elapsed3 = nil

        events:UnregisterAllEvents()
    end)

    button.helper:HookScript("OnUpdate", function(self, elapsed)
        button.helper.elapsed = (button.helper.elapsed or 0) + elapsed
        button.helper.elapsed2 = (button.helper.elapsed2 or 0) + elapsed
        button.helper.elapsed3 = (button.helper.elapsed3 or 0) + elapsed

        if button.helper.elapsed >= 0.25 then
            local guid = UnitGUID(button.states.unit)

            if guid and boss678_buttonToGuid[i] ~= guid then

                boss678_guidToButton[boss678_buttonToGuid[i] or ""] = nil

                boss678_buttonToGuid[i] = guid
                boss678_guidToButton[guid] = button

                B.UpdateAll(button)
            end
            button.helper.elapsed = 0
        end

        if button.helper.elapsed3 >= 5 then
            B.UpdateHealth(button)
            B.UpdateHealthMax(button)
            button.helper.elapsed3 = 0
        end
    end)
end

npcFrame:SetAttribute("_onstate-groupstate", [[
    -- print("groupstate", newstate)
    self:SetAttribute("group", newstate)

    local petstate = self:GetAttribute("pet")
    local anchor = self:GetFrameRef(newstate)

    --! fix from MiliUI: with nobody riding a pet, hang off the party-target column when it
    --! sits on this side rather than off the first member (which is where "solo" lands)
    local partyAnchor
    if petstate == "nopet" then
        partyAnchor = self:GetAttribute("partyTargets") and self:GetFrameRef("partyTarget") or self:GetFrameRef("solo")
    else
        partyAnchor = self:GetFrameRef("party")
    end

    local orientation = self:GetAttribute("orientation")
    local point = self:GetAttribute("point")
    local anchorPoint = self:GetAttribute("anchorPoint")
    local groupAnchorPoint = self:GetAttribute("groupAnchorPoint")
    local unitSpacing = self:GetAttribute("unitSpacing")
    local groupSpacing = self:GetAttribute("groupSpacing")

    self:ClearAllPoints()

    if orientation == "vertical" then
        if newstate == "raid" then
            self:SetPoint(point, anchor)

        elseif newstate == "party" then
            -- NOTE: at first time petstate == nil
            self:SetPoint(point, partyAnchor, groupAnchorPoint, groupSpacing, 0)

        else -- solo
            self:SetPoint(point, anchor, groupAnchorPoint, groupSpacing, 0)
        end
    else
        if newstate == "raid" then
            self:SetPoint(point, anchor)

        elseif newstate == "party" then
            -- NOTE: at first time petstate == nil
            self:SetPoint(point, partyAnchor, groupAnchorPoint, 0, groupSpacing)

        else -- solo
            self:SetPoint(point, anchor, groupAnchorPoint, 0, groupSpacing)
        end
    end

    -- NOTE: update each npc button
    self:RunAttribute("pointUpdater", orientation, point, anchorPoint, unitSpacing)
]])

npcFrame:SetAttribute("_onstate-petstate", [[
    -- print("petstate", newstate)
    self:SetAttribute("pet", newstate)

    if self:GetAttribute("group") == "party" then
        local orientation = self:GetAttribute("orientation")
        local point = self:GetAttribute("point")
        local anchorPoint = self:GetAttribute("anchorPoint")
        local groupAnchorPoint = self:GetAttribute("groupAnchorPoint")
        local unitSpacing = self:GetAttribute("unitSpacing")
        local groupSpacing = self:GetAttribute("groupSpacing")

        self:ClearAllPoints()

        --! fix from MiliUI: same choice as the group-state handler above
        local partyAnchor
        if newstate == "nopet" then
            partyAnchor = self:GetAttribute("partyTargets") and self:GetFrameRef("partyTarget") or self:GetFrameRef("solo")
        else
            partyAnchor = self:GetFrameRef("party")
        end

        if orientation == "vertical" then
            self:SetPoint(point, partyAnchor, groupAnchorPoint, groupSpacing, 0)
        else
            self:SetPoint(point, partyAnchor, groupAnchorPoint, 0, groupSpacing)
        end
    end
]])

local function UpdatePosition()
    local layout = Cell.vars.currentLayoutTable

    if layout["npc"]["separate"] then
        npcFrame:ClearAllPoints()
        P.LoadPosition(separateAnchor, layout["npc"]["position"])

        local anchor
        if layout["pet"]["sameArrangementAsMain"] then
            anchor = layout["main"]["anchor"]
        else
            anchor = layout["npc"]["anchor"]
        end

        if CellDB["general"]["menuPosition"] == "top_bottom" then
            P.Size(separateAnchor, 20, 10)
            if anchor == "BOTTOMLEFT" then
                npcFrame:SetPoint("BOTTOMLEFT", separateAnchor, "TOPLEFT", 0, 4)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPLEFT", "BOTTOMLEFT", 0, -3
            elseif anchor == "BOTTOMRIGHT" then
                npcFrame:SetPoint("BOTTOMRIGHT", separateAnchor, "TOPRIGHT", 0, 4)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPRIGHT", "BOTTOMRIGHT", 0, -3
            elseif anchor == "TOPLEFT" then
                npcFrame:SetPoint("TOPLEFT", separateAnchor, "BOTTOMLEFT", 0, -4)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMLEFT", "TOPLEFT", 0, 3
            elseif anchor == "TOPRIGHT" then
                npcFrame:SetPoint("TOPRIGHT", separateAnchor, "BOTTOMRIGHT", 0, -4)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMRIGHT", "TOPRIGHT", 0, 3
            end
        else
            P.Size(separateAnchor, 10, 20)
            if anchor == "BOTTOMLEFT" then
                npcFrame:SetPoint("BOTTOMLEFT", separateAnchor, "BOTTOMRIGHT", 4, 0)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMRIGHT", "BOTTOMLEFT", -3, 0
            elseif anchor == "BOTTOMRIGHT" then
                npcFrame:SetPoint("BOTTOMRIGHT", separateAnchor, "BOTTOMLEFT", -4, 0)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "BOTTOMLEFT", "BOTTOMRIGHT", 3, 0
            elseif anchor == "TOPLEFT" then
                npcFrame:SetPoint("TOPLEFT", separateAnchor, "TOPRIGHT", 4, 0)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPRIGHT", "TOPLEFT", -3, 0
            elseif anchor == "TOPRIGHT" then
                npcFrame:SetPoint("TOPRIGHT", separateAnchor, "TOPLEFT", -4, 0)
                tooltipPoint, tooltipRelativePoint, tooltipX, tooltipY = "TOPLEFT", "TOPRIGHT", 3, 0
            end
        end
    end

    npcFrame:UpdateSeparateAnchor()
end

local function UpdateMenu(which)
    if not which or which == "lock" then
        if CellDB["general"]["locked"] then
            dumb:RegisterForDrag()
        else
            dumb:RegisterForDrag("LeftButton")
        end
    end

    if not which or which == "fadeOut" then
        if CellDB["general"]["fadeOut"] then
            separateAnchor.fadeOut:Play()
        else
            separateAnchor.fadeIn:Play()
        end
    end

    if which == "position" then
        UpdatePosition()
    end
end
Cell.RegisterCallback("UpdateMenu", "NPCFrame_UpdateMenu", UpdateMenu)

local function GetNPCArrangement(layout)
    if layout["npc"]["sameArrangementAsMain"] then
        return layout["main"]["orientation"], layout["main"]["anchor"], layout["main"]["spacingX"], layout["main"]["spacingY"]
    end
    return layout["npc"]["orientation"], layout["npc"]["anchor"], layout["npc"]["spacingX"], layout["npc"]["spacingY"]
end

local function NPCSide(orientation, anchor)
    if orientation == "vertical" then
        return strfind(anchor, "LEFT$") and "right" or "left"
    end
    return strfind(anchor, "^TOP") and "bottom" or "top"
end

local function PartyTargetsOnNPCSide(orientation, anchor)
    local side = F.GetPartyTargetsSide and F.GetPartyTargetsSide()
    return side ~= nil and side == NPCSide(orientation, anchor)
end

local function PartyAnchor()
    if npcFrame:GetAttribute("pet") == "nopet" then
        return npcFrame:GetAttribute("partyTargets") and anchors["partyTarget"] or anchors["solo"]
    end
    return anchors["party"]
end

local function NPCFrame_UpdateLayout(layout, which)

    if Cell.vars.isHidden then
        UnregisterAttributeDriver(npcFrame, "state-visibility")
        npcFrame:Hide()
        return
    end
    RegisterAttributeDriver(npcFrame, "state-visibility", "[@raid1,exists] show;[@party1,exists] show;show")

    layout = Cell.vars.currentLayoutTable

    if not which or strfind(which, "size$") then
        local width, height
        if layout["npc"]["sameSizeAsMain"] then
            width, height = unpack(layout["main"]["size"])
        else
            width, height = unpack(layout["npc"]["size"])
        end

        P.Size(npcFrame, width, height)

        for _, b in ipairs(Cell.unitButtons.npc) do
            P.Size(b, width, height)
        end
    end

    if not which or which == "barOrientation" then
        for _, b in ipairs(Cell.unitButtons.npc) do
            B.SetOrientation(b, layout["barOrientation"][1], layout["barOrientation"][2])
        end
    end

    if not which or strfind(which, "power$") or which == "barOrientation" or which == "powerFilter" then
        for _, b in ipairs(Cell.unitButtons.npc) do
            if layout["npc"]["sameSizeAsMain"] then
                B.SetPowerSize(b, layout["main"]["powerSize"])
            else
                B.SetPowerSize(b, layout["npc"]["powerSize"])
            end
        end
    end

    if not which or strfind(which, "arrangement$") or which == "npc" or which == "pet" then
        local groupType = F.GetGroupType()
        npcFrame:ClearAllPoints()

        local orientation, anchor, spacingX, spacingY = GetNPCArrangement(layout)

        local targetsOnSide = PartyTargetsOnNPCSide(orientation, anchor)
        npcFrame:SetAttribute("partyTargets", targetsOnSide)

        local partyRef
        if layout["pet"]["partyEnabled"] and not layout["pet"]["partyDetached"] then
            partyRef = CellPartyFrameHeaderUnitButton1Pet
        elseif targetsOnSide then
            partyRef = CellPartyFrameHeaderUnitButton1Target
        else
            partyRef = CellPartyFrameHeaderUnitButton1
        end
        npcFrame:SetFrameRef("party", partyRef)
        anchors["party"] = partyRef

        local point, anchorPoint, groupAnchorPoint, unitSpacing, groupSpacing
        if orientation == "vertical" then
            if anchor == "BOTTOMLEFT" then
                point, anchorPoint, groupAnchorPoint = "BOTTOMLEFT", "TOPLEFT", "BOTTOMRIGHT"
                unitSpacing = spacingY
                groupSpacing = spacingX
            elseif anchor == "BOTTOMRIGHT" then
                point, anchorPoint, groupAnchorPoint = "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMLEFT"
                unitSpacing = spacingY
                groupSpacing = -spacingX
            elseif anchor == "TOPLEFT" then
                point, anchorPoint, groupAnchorPoint = "TOPLEFT", "BOTTOMLEFT", "TOPRIGHT"
                unitSpacing = -spacingY
                groupSpacing = spacingX
            elseif anchor == "TOPRIGHT" then
                point, anchorPoint, groupAnchorPoint = "TOPRIGHT", "BOTTOMRIGHT", "TOPLEFT"
                unitSpacing = -spacingY
                groupSpacing = -spacingX
            end

            if not layout["npc"]["separate"] then

                if groupType == "raid" then
                    npcFrame:SetPoint(point, anchors["raid"])

                elseif groupType == "party" then
                    npcFrame:SetPoint(point, PartyAnchor(), groupAnchorPoint, P.Scale(groupSpacing), 0)

                else
                    npcFrame:SetPoint(point, anchors["solo"], groupAnchorPoint, P.Scale(groupSpacing), 0)
                end
            end
        else
            if anchor == "BOTTOMLEFT" then
                point, anchorPoint, groupAnchorPoint = "BOTTOMLEFT", "BOTTOMRIGHT", "TOPLEFT"
                unitSpacing = spacingX
                groupSpacing = spacingY
            elseif anchor == "BOTTOMRIGHT" then
                point, anchorPoint, groupAnchorPoint = "BOTTOMRIGHT", "BOTTOMLEFT", "TOPRIGHT"
                unitSpacing = -spacingX
                groupSpacing = spacingY
            elseif anchor == "TOPLEFT" then
                point, anchorPoint, groupAnchorPoint = "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT"
                unitSpacing = spacingX
                groupSpacing = -spacingY
            elseif anchor == "TOPRIGHT" then
                point, anchorPoint, groupAnchorPoint = "TOPRIGHT", "TOPLEFT", "BOTTOMRIGHT"
                unitSpacing = -spacingX
                groupSpacing = -spacingY
            end

            if not layout["npc"]["separate"] then

                if groupType == "raid" then
                    npcFrame:SetPoint(point, anchors["raid"])

                elseif groupType == "party" then
                    npcFrame:SetPoint(point, PartyAnchor(), groupAnchorPoint, 0, P.Scale(groupSpacing))

                else
                    npcFrame:SetPoint(point, anchors["solo"], groupAnchorPoint, 0, P.Scale(groupSpacing))
                end
            end
        end

        npcFrame:SetAttribute("orientation", orientation)
        npcFrame:SetAttribute("point", point)
        npcFrame:SetAttribute("anchorPoint", anchorPoint)
        npcFrame:SetAttribute("groupAnchorPoint", groupAnchorPoint)
        npcFrame:SetAttribute("unitSpacing", P.Scale(unitSpacing))
        npcFrame:SetAttribute("groupSpacing", P.Scale(groupSpacing))

        local last
        for i = 1, 8 do
            local button = Cell.unitButtons.npc[i]
            button.helper:SetAttribute("orientation", orientation)
            button.helper:SetAttribute("point", point)
            button.helper:SetAttribute("anchorPoint", anchorPoint)
            button.helper:SetAttribute("unitSpacing", P.Scale(unitSpacing))

            if button:IsVisible() then
                button:ClearAllPoints()
                if last then
                    if orientation == "vertical" then
                        button:SetPoint(point, last, anchorPoint, 0, P.Scale(unitSpacing))
                    else
                        button:SetPoint(point, last, anchorPoint, P.Scale(unitSpacing), 0)
                    end
                else
                    button:SetPoint("TOPLEFT", npcFrame)
                end
                last = button
            end
        end
    end

    if not which or strfind(which, "arrangement$") or which == "npc" then
        UpdatePosition()
    end

    if not which or which == "npc" then
        if layout["npc"]["enabled"] then

            for i, b in ipairs(Cell.unitButtons.npc) do
                RegisterAttributeDriver(b, "state-visibility", "[@boss"..i..", help] show; hide")

            end
            if layout["npc"]["separate"] then
                UnregisterStateDriver(npcFrame, "groupstate")
                UnregisterStateDriver(npcFrame, "petstate")

                P.LoadPosition(separateAnchor, layout["npc"]["position"])
            else

                RegisterStateDriver(npcFrame, "groupstate", "[@raid1,exists] raid;[@party1,exists] party;solo")
                RegisterStateDriver(npcFrame, "petstate", "[@pet,exists] pet; [@partypet1,exists] pet1; [@partypet2,exists] pet2; [@partypet3,exists] pet3; [@partypet4,exists] pet4; nopet")
            end
        else

            for _, b in ipairs(Cell.unitButtons.npc) do
                UnregisterAttributeDriver(b, "state-visibility")
                b:Hide()
            end
        end
    end
end
Cell.RegisterCallback("UpdateLayout", "NPCFrame_UpdateLayout", NPCFrame_UpdateLayout)

function F.UpdateNPCFrameAnchor()
    local layout = Cell.vars.currentLayoutTable
    if not layout or not Cell.vars.currentLayout or InCombatLockdown() then return end
    local want = PartyTargetsOnNPCSide(GetNPCArrangement(layout))
    if (npcFrame:GetAttribute("partyTargets") and true or false) == want then return end
    NPCFrame_UpdateLayout(Cell.vars.currentLayout, "pet-arrangement")
end

