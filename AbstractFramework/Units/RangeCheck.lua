local AF = select(2, ...)

local UnitClassBase = UnitClassBase
local UnitIsVisible = UnitIsVisible
local UnitInRange = UnitInRange
local UnitCanAssist = UnitCanAssist
local UnitCanAttack = UnitCanAttack
local UnitCanCooperate = UnitCanCooperate
local IsSpellInRange = C_Spell.IsSpellInRange 
local IsItemInRange = C_Item.IsItemInRange 
local CheckInteractDistance = CheckInteractDistance
local UnitIsDead = UnitIsDead
local IsSpellKnownOrOverridesKnown = IsSpellKnownOrOverridesKnown
local IsSpellBookKnown = C_SpellBook.IsSpellKnown

local function IsSpellKnown(spellId)
    return IsSpellKnownOrOverridesKnown(spellId) or IsSpellBookKnown(spellId)
end


local UnitInSamePhase
if AF.isRetail then
    UnitInSamePhase = function(unit)
        return not UnitPhaseReason(unit)
    end
else
    UnitInSamePhase = UnitInPhase
end

local playerClass = UnitClassBase("player")

local friendSpells = {
    ["DRUID"] = (AF.isWrath or AF.isVanilla) and 5185 or 8936, 
    ["EVOKER"] = 355913, 
    ["MAGE"] = 1459, 
    ["MONK"] = 116670, 
    ["PALADIN"] = AF.isRetail and 19750 or 635, 
    ["PRIEST"] = (AF.isWrath or AF.isVanilla) and 2050 or 2061, 
    ["SHAMAN"] = AF.isRetail and 8004 or 331, 
    ["WARLOCK"] = 5697, 
}

local deadSpells = {
    ["EVOKER"] = 361227, 
}

local petSpells = {
    ["HUNTER"] = 136,
}

local harmSpells = {
    ["DEATHKNIGHT"] = 47541, 
    ["DEMONHUNTER"] = 185123, 
    ["DRUID"] = 5176, 
    ["EVOKER"] = 362969, 
    ["HUNTER"] = 75, 
    ["MAGE"] = AF.isRetail and 116 or 133, 
    ["MONK"] = 117952, 
    ["PALADIN"] = 20271, 
    ["PRIEST"] = AF.isRetail and 589 or 585, 
    ["ROGUE"] = 1752, 
    ["SHAMAN"] = AF.isRetail and 188196 or 403, 
    ["WARLOCK"] = 234153, 
    ["WARRIOR"] = 355, 
}


local harmItems = {
    ["DEATHKNIGHT"] = 28767, 
    ["DEMONHUNTER"] = 28767, 
    ["DRUID"] = 28767, 
    ["EVOKER"] = 24268, 
    ["HUNTER"] = 28767, 
    ["MAGE"] = 28767, 
    ["MONK"] = 28767, 
    ["PALADIN"] = 835, 
    ["PRIEST"] = 28767, 
    ["ROGUE"] = 28767, 
    ["SHAMAN"] = 28767, 
    ["WARLOCK"] = 28767, 
    ["WARRIOR"] = 28767, 
}



local rc = CreateFrame("Frame")
rc:RegisterEvent("SPELLS_CHANGED")

local spell_friend, spell_pet, spell_harm, spell_dead
AF_RANGE_CHECK_FRIENDLY = {}
AF_RANGE_CHECK_PET = {}
AF_RANGE_CHECK_HOSTILE = {}
AF_RANGE_CHECK_DEAD = {}

local function LoadSpellName(spellID, callback)
    if spellID and IsSpellKnown(spellID) then
        local spell = Spell:CreateFromSpellID(spellID)
        spell:ContinueOnSpellLoad(function()
            callback(spell:GetSpellName())
        end)
    else
        callback(nil)
    end
end

local function SPELLS_CHANGED()
    local friend_id = AF_RANGE_CHECK_FRIENDLY[playerClass] or friendSpells[playerClass]
    local pet_id = AF_RANGE_CHECK_PET[playerClass] or petSpells[playerClass]
    local harm_id = AF_RANGE_CHECK_HOSTILE[playerClass] or harmSpells[playerClass]
    local dead_id = AF_RANGE_CHECK_DEAD[playerClass] or deadSpells[playerClass]

    LoadSpellName(friend_id, function(name) spell_friend = name end)
    LoadSpellName(pet_id, function(name) spell_pet = name end)
    LoadSpellName(harm_id, function(name) spell_harm = name end)
    LoadSpellName(dead_id, function(name) spell_dead = name end)

    AF.Debug(
        "[RANGE CHECK]",
        "\nfriend:", spell_friend or "nil",
        "\npet:", spell_pet or "nil",
        "\nharm:", spell_harm or "nil",
        "\ndead:", spell_dead or "nil"
    )
end

rc:SetScript("OnEvent", AF.GetDelayedInvoker(1, SPELLS_CHANGED))

function AF.IsInRange(unit, check)
    if not UnitIsVisible(unit) then
        return false
    end

    if UnitIsUnit("player", unit) then
        return true

    elseif not check and AF.UnitInGroup(unit) then
        local inRange, checked = UnitInRange(unit)
        if not checked then
            return AF.IsInRange(unit, true)
        end
        return inRange

    else
        if UnitCanAssist("player", unit) then 
            if not (UnitIsConnected(unit) and UnitInSamePhase(unit)) then
                return false
            end

            if UnitIsDead(unit) then
                if spell_dead then
                    return IsSpellInRange(spell_dead, unit)
                end
            elseif spell_friend then
                return IsSpellInRange(spell_friend, unit)
            end

            local inRange, checked = UnitInRange(unit)
            if checked then
                return inRange
            end

            if UnitIsUnit(unit, "pet") and spell_pet then
                return IsSpellInRange(spell_pet, unit)
            end

        elseif UnitCanAttack("player", unit) then
            if UnitIsDead(unit) then
                return CheckInteractDistance(unit, 4) 
            elseif spell_harm then
                return IsSpellInRange(spell_harm, unit)
            end
            return IsItemInRange(harmItems[playerClass], unit)
        end

        if not InCombatLockdown() then
            return CheckInteractDistance(unit, 4) 
        end

        return true
    end
end

local debug = AF.CreateBorderedFrame(AF.UIParent, "AFRangeCheckDebug")
debug:SetPoint("LEFT", 300, 0)
debug:Hide()

debug.text = AF.CreateFontString(debug)
debug.text:SetJustifyH("LEFT")
debug.text:SetSpacing(5)
debug.text:SetPoint("LEFT", 5, 0)

local function GetResult1()
    local inRange, checked = UnitInRange("target")

    return "UnitID: " .. (AF.GetBestUnitIDForTarget("target") or "target") ..
        "\n|cffffff00AF.IsInRange:|r " .. (AF.IsInRange("target") and "true" or "false") ..
        "\nUnitInRange: " .. (checked and "checked" or "unchecked") .. " " .. (inRange and "true" or "false") ..
        "\nUnitIsVisible: " .. (UnitIsVisible("target") and "true" or "false") ..
        "\n\nUnitCanAssist: " .. (UnitCanAssist("player", "target") and "true" or "false") ..
        "\nUnitCanCooperate: " .. (UnitCanCooperate("player", "target") and "true" or "false") ..
        "\nUnitCanAttack: " .. (UnitCanAttack("player", "target") and "true" or "false") ..
        "\n\nUnitIsConnected: " .. (UnitIsConnected("target") and "true" or "false") ..
        "\nUnitInSamePhase: " .. (UnitInSamePhase("target") and "true" or "false") ..
        "\nUnitIsDead: " .. (UnitIsDead("target") and "true" or "false") ..
        "\n\nspell_friend: " .. (spell_friend and (spell_friend .. " " .. (IsSpellInRange(spell_friend, "target") and "true" or "false")) or "none") ..
        "\nspell_pet: " .. (spell_pet and (spell_pet .. " " .. (IsSpellInRange(spell_pet, "target") and "true" or "false")) or "none") ..
        "\nspell_harm: " .. (spell_harm and (spell_harm .. " " .. (IsSpellInRange(spell_harm, "target") and "true" or "false")) or "none") ..
        "\nspell_dead: " .. (spell_dead and (spell_dead .. " " .. (IsSpellInRange(spell_dead, "target") and "true" or "false")) or "none")
end

local function GetResult2()
    if UnitCanAttack("player", "target") then
        return "IsItemInRange: " .. (IsItemInRange(harmItems[playerClass], "target") and "true" or "false") ..
            "\nCheckInteractDistance(28y): " .. (CheckInteractDistance("target", 4) and "true" or "false")
    else
        return "IsItemInRange: " .. (InCombatLockdown() and "notAvailable" or (IsItemInRange(harmItems[playerClass], "target") and "true" or "false")) ..
            "\nCheckInteractDistance(28y): " .. (InCombatLockdown() and "notAvailable" or (CheckInteractDistance("target", 4) and "true" or "false"))
    end
end

debug:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = (self.elapsed or 0) + elapsed
    if self.elapsed >= 0.2 then
        self.elapsed = 0
        local result = GetResult1() .. "\n\n" .. GetResult2()
        result = string.gsub(result, "none", "|cffabababnone|r")
        result = string.gsub(result, "true", "|cff00ff00true|r")
        result = string.gsub(result, "false", "|cffff0000false|r")
        result = string.gsub(result, " checked", " |cff00ff00checked|r")
        result = string.gsub(result, "unchecked", "|cffff0000unchecked|r")

        debug.text:SetText(AF.WrapTextInColor("AF Range Check Debug (Target)", "accent") .. "\n\n" .. result)

        debug:SetSize(debug.text:GetStringWidth() + 10, debug.text:GetStringHeight() + 20)
    end
end)

debug:SetScript("OnEvent", function()
    if not UnitExists("target") then
        debug:Hide()
        return
    end

    debug:Show()
end)

SLASH_AFRANGECHECK1 = "/afrc"
function SlashCmdList.AFRANGECHECK()
    if debug:IsEventRegistered("PLAYER_TARGET_CHANGED") then
        debug:UnregisterEvent("PLAYER_TARGET_CHANGED")
        debug:Hide()
    else
        debug:RegisterEvent("PLAYER_TARGET_CHANGED")
        if UnitExists("target") then
            debug:Show()
        end
    end
end