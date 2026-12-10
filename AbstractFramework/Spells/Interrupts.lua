local AF = select(2, ...)
local IsSpellKnown = IsSpellKnown
local GetSpellCooldown = C_Spell.GetSpellCooldown

local function GetGCD()
    return GetSpellCooldown(61304).duration
end

local INTERRUPT_SPELLS = {
    WARRIOR = {
        [6552] = false,
    },
    PALADIN = {
        [96231] = false,
        [31935] = true,
    },
    HUNTER = {
        [187707] = false,
    },
    ROGUE = {
        [1766] = false,
    },
    PRIEST = {
        [15487] = false,
    },
    DEATHKNIGHT = {
        [47528] = false,
    },
    SHAMAN = {
        [57994] = false,
    },
    MAGE = {
        [2139] = false,
    },
    WARLOCK = {
        [119910] = false,
        [119914] = false,
    },
    MONK = {
        [116705] = false,
    },
    DRUID = {
        [106839] = false,
        [78675] = false,
    },
    DEMONHUNTER = {
        [183752] = false,
    },
    EVOKER = {
        [351338] = false,
    },
}
local known_spells = {}

local function SPELLS_CHANGED()
    wipe(known_spells)

    for spell, checkGCD in pairs(INTERRUPT_SPELLS[AF.player.class]) do
        if IsSpellKnownOrOverridesKnown(spell) then
            known_spells[spell] = checkGCD
        end
    end
end

local timer

local function DELAYED_SPELLS_CHANGED()
    if timer then timer:Cancel() end
    timer = C_Timer.NewTimer(1, SPELLS_CHANGED)
end

AF.CreateBasicEventHandler(DELAYED_SPELLS_CHANGED, "SPELLS_CHANGED")

function AF.InterruptUsable()

    for spell, checkGCD in pairs(known_spells) do
        local cd = GetSpellCooldown(spell).duration

        if cd == 0 or (checkGCD and cd == GetGCD()) then
            return true
        end
    end
end