local _, Cell = ...
local L = Cell.L
local F = Cell.funcs
local I = Cell.iFuncs

local UnitGUID = UnitGUID
local UnitCanAttack = UnitCanAttack
local UnitIsOtherPlayersPet = UnitIsOtherPlayersPet
local UnitThreatSituation = UnitThreatSituation
local UnitAffectingCombat = UnitAffectingCombat
local UnitExists = UnitExists
local UnitName = UnitName

local nameplates = {
}

local counts = {
}

local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function(self, event, ...)
    self[event](self, ...)
end)

function eventFrame:NAME_PLATE_UNIT_REMOVED(unit)
    nameplates[unit] = nil
end

function eventFrame:NAME_PLATE_UNIT_ADDED(unit)
    if not unit then return end
    nameplates[unit] = true
end

local function IsEnemy(unit)
    local canAttack = UnitCanAttack(unit, "player")
    if not F.IsValueNonSecret(canAttack) or not canAttack then return false end
    local othersPet = UnitIsOtherPlayersPet(unit)
    if not F.IsValueNonSecret(othersPet) or othersPet then return false end
    return true
end

local function NameTarget(nameplate)
    local name, server = UnitName(nameplate.."target")
    if not name or not F.IsValueNonSecret(name) or not F.IsValueNonSecret(server) then return end
    if server and server ~= "" then name = name.."-"..server end
    local unit = Cell.vars.names[name]
    local guid = unit and UnitGUID(unit)
    if F.IsValueNonSecret(guid) then return guid end
end

local NAMEPLATE_TOKENS = {}
for i = 1, 40 do NAMEPLATE_TOKENS[i] = "nameplate" .. i end

local function ScanNameplates()
    for _, unit in ipairs(NAMEPLATE_TOKENS) do
        if UnitExists(unit) then
            eventFrame:NAME_PLATE_UNIT_ADDED(unit)
        end
    end
end

local tanking = {
}

local function CollectTanking()
    wipe(tanking)
    for guid, unit in pairs(Cell.vars.guids) do
        local status = UnitThreatSituation(unit)
        if F.IsValueNonSecret(status) and status and status >= 2 then
            tanking[guid] = unit
        end
    end
end

local function ThreatTarget(nameplate)
    for guid, unit in pairs(tanking) do
        local status = UnitThreatSituation(unit, nameplate)
        if F.IsValueNonSecret(status) and status and status >= 2 then
            return guid
        end
    end
end

local function UpdateButton(b)
    local unit = b.states and b.states.unit
    local guid = unit and UnitGUID(unit)
    local n = 0
    if F.IsValueNonSecret(guid) and guid then
        n = counts[guid] or 0
    end
    b.indicators.targetCounter:SetCount(n)
end

local ticker
local function StartTicker()
    if ticker then ticker:Cancel() end
    ticker = C_Timer.NewTicker(0.25, function()
        wipe(counts)

        local tankingCollected
        for unit in pairs(nameplates) do
            local target
            if IsEnemy(unit) then
                target = UnitGUID(unit.."target")

                if not F.IsValueNonSecret(target) then
                    target = NameTarget(unit)

                    if not target then
                        local inCombat = UnitAffectingCombat(unit)
                        if not F.IsValueNonSecret(inCombat) or inCombat then
                            if not tankingCollected then
                                CollectTanking()
                                tankingCollected = true
                            end
                            target = ThreatTarget(unit)
                        end
                    end
                end
            end

            if target then
                counts[target] = (counts[target] or 0) + 1
            end
        end

        F.IterateAllUnitButtons(UpdateButton, true)
    end)
end

local function StopTicker()
    if ticker then ticker:Cancel() end
    ticker = nil
end

local counterEnabled, zoneFilters = false, {}
function eventFrame:PLAYER_ENTERING_WORLD()
    wipe(nameplates)
    wipe(counts)
    F.IterateAllUnitButtons(function(b)
        b.indicators.targetCounter:SetCount(0)
    end, true)

    local isIn, iType = IsInInstance()

    local isValidZone
    if not isIn or iType == "none" then
        isValidZone = zoneFilters["outdoor"]
    elseif iType == "pvp" or iType == "arena" then
        isValidZone = zoneFilters["pvp"]
    else
        isValidZone = zoneFilters["pve"]
    end

    if counterEnabled and isValidZone then
        eventFrame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        eventFrame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        ScanNameplates()
        StartTicker()
    else
        eventFrame:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
        eventFrame:UnregisterEvent("NAME_PLATE_UNIT_REMOVED")
        StopTicker()
    end
end

function I.EnableTargetCounter(enabled)
    if enabled then
        eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        counterEnabled = true
    else
        eventFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
        counterEnabled = false
    end
    eventFrame:PLAYER_ENTERING_WORLD()
end

function I.UpdateTargetCounterFilters(filters, noUpdate)
    if filters then zoneFilters = filters end
    if not noUpdate and counterEnabled then
        eventFrame:PLAYER_ENTERING_WORLD()
    end
end

function I.CreateTargetCounter(parent)
    local targetCounter = CreateFrame("Frame", parent:GetName().."TargetCounter", parent)
    parent.indicators.targetCounter = targetCounter
    targetCounter:Hide()

    local text = targetCounter:CreateFontString(nil, "OVERLAY", "CELL_FONT_STATUS")
    targetCounter.text = text
    text:SetPoint("CENTER", 1, 0)

    function targetCounter:SetFont(font, size, outline, shadow)
        font = F.GetFont(font)

        local flags
        if outline == "None" then
            flags = ""
        elseif outline == "Outline" then
            flags = "OUTLINE"
        else
            flags = "OUTLINE,MONOCHROME"
        end

        text:SetFont(font, size, flags)

        if shadow then
            text:SetShadowOffset(1, -1)
            text:SetShadowColor(0, 0, 0, 1)
        else
            text:SetShadowOffset(0, 0)
            text:SetShadowColor(0, 0, 0, 0)
        end

        local point = targetCounter:GetPoint(1)
        text:ClearAllPoints()
        if string.find(point, "LEFT") then
            text:SetPoint("LEFT")
        elseif string.find(point, "RIGHT") then
            text:SetPoint("RIGHT")
        else
            text:SetPoint("CENTER")
        end
        targetCounter:SetSize(size+3, size+3)
    end

    targetCounter._SetPoint = targetCounter.SetPoint
    function targetCounter:SetPoint(point, relativeTo, relativePoint, x, y)
        text:ClearAllPoints()
        if string.find(point, "LEFT") then
            text:SetPoint("LEFT")
        elseif string.find(point, "RIGHT") then
            text:SetPoint("RIGHT")
        else
            text:SetPoint("CENTER")
        end
        targetCounter:_SetPoint(point, relativeTo, relativePoint, x, y)
    end

    function targetCounter:SetCount(n)
        if n == targetCounter.count and targetCounter:IsShown() == (n ~= 0) then return end
        targetCounter.count = n
        if n == 0 then
            targetCounter:Hide()
        else
            targetCounter:Show()
        end
        text:SetText(n)
    end

    function targetCounter:SetColor(r, g, b)
        text:SetTextColor(r, g, b)
    end
end
