local AF = select(2, ...)

local UnitClassBase = UnitClassBase
local IsSpellKnown = IsSpellKnown
local GetSpecialization = C_SpecializationInfo.GetSpecialization
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo

local dispellable = {}

function AF.CanDispel(debuffType)
    if not debuffType then return end
    return dispellable[debuffType]
end

local specDispellables = {
    [102] = {["Curse"] = true, ["Poison"] = true},
    [103] = {["Curse"] = true, ["Poison"] = true},
    [104] = {["Curse"] = true, ["Poison"] = true},
    [105] = {["Curse"] = true, ["Magic"] = true, ["Poison"] = true},

    [62] = {["Curse"] = true},
    [63] = {["Curse"] = true},
    [64] = {["Curse"] = true},

    [268] = {["Disease"] = true, ["Poison"] = true},
    [269] = {["Disease"] = true, ["Poison"] = true},
    [270] = {["Disease"] = true, ["Magic"] = true, ["Poison"] = true},

    [65] = {["Disease"] = true, ["Magic"] = true, ["Poison"] = true, ["Bleed"] = true},
    [66] = {["Disease"] = true, ["Poison"] = true, ["Bleed"] = true},
    [70] = {["Disease"] = true, ["Poison"] = true, ["Bleed"] = true},

    [256] = {["Disease"] = true, ["Magic"] = true},
    [257] = {["Disease"] = true, ["Magic"] = true},
    [258] = {["Magic"] = true},

    [262] = {["Curse"] = true},
    [263] = {["Curse"] = true},
    [264] = {["Curse"] = true, ["Magic"] = true},

}

local eventFrame = CreateFrame("Frame")

if UnitClassBase("player") == "WARLOCK" then
    eventFrame:RegisterEvent("UNIT_PET")

    local timer
    eventFrame:SetScript("OnEvent", function(self, event, unit)
        if unit ~= "player" then return end

        if timer then
            timer:Cancel()
        end
        timer = C_Timer.NewTimer(1, function()
            dispellable["Magic"] = IsSpellKnown(89808, true)
        end)
    end)
else
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")

    local function UpdateDispellable()
        local specId = GetSpecializationInfo(GetSpecialization())
        dispellable = specDispellables[specId] or {}
    end

    local timer

    eventFrame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_ENTERING_WORLD" then
            eventFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
        end

        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(1, UpdateDispellable)
    end)
end