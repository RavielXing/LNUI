local AF = select(2, ...)

local UnitClassBase = UnitClassBase
local IsSpellKnown = IsSpellKnown

local dispellable = {}

function AF.CanDispel(debuffType)
    if not debuffType then return end
    return dispellable[debuffType]
end

local dispelNodeIDs = {
        [102] = {["Curse"] = 82241, ["Poison"] = 82241},
        [103] = {["Curse"] = 82241, ["Poison"] = 82241},
        [104] = {["Curse"] = 82241, ["Poison"] = 82241},
        [105] = {["Curse"] = true, ["Magic"] = true, ["Poison"] = true},

        [1467] = {["Curse"] = 93294, ["Disease"] = 93294, ["Poison"] = {93306, 93294}, ["Bleed"] = 93294},
        [1468] = {["Curse"] = 93294, ["Disease"] = 93294, ["Magic"] = true, ["Poison"] = true, ["Bleed"] = 93294},
        [1473] = {["Curse"] = 93294, ["Disease"] = 93294, ["Poison"] = {93306, 93294}, ["Bleed"] = 93294},

        [62] = {["Curse"] = 62116},
        [63] = {["Curse"] = 62116},
        [64] = {["Curse"] = 62116},

        [268] = {["Disease"] = 101090, ["Poison"] = 101090},
        [269] = {["Disease"] = 101150, ["Poison"] = 101150},
        [270] = {["Disease"] = 101089, ["Magic"] = true, ["Poison"] = 101089},

        [65] = {["Disease"] = 81508, ["Magic"] = true, ["Poison"] = 81508, ["Bleed"] = 81616},
        [66] = {["Disease"] = 81507, ["Poison"] = 81507, ["Bleed"] = 81616},
        [70] = {["Disease"] = 81507, ["Poison"] = 81507, ["Bleed"] = 81616},

        [256] = {["Disease"] = 82705, ["Magic"] = true},
        [257] = {["Disease"] = 82705, ["Magic"] = true},
        [258] = {["Disease"] = 82704, ["Magic"] = 82699},

        [262] = {["Curse"] = 103608, ["Poison"] = 103609},
        [263] = {["Curse"] = 103608, ["Poison"] = 103609},
        [264] = {["Curse"] = 81073, ["Magic"] = true, ["Poison"] = 103609},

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
    eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")
    eventFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")

    local function UpdateDispellable()
        wipe(dispellable)
        local activeConfigID = C_ClassTalents.GetActiveConfigID()
        if activeConfigID and dispelNodeIDs[AF.player.specID] then
            for dispelType, value in pairs(dispelNodeIDs[AF.player.specID]) do
                if type(value) == "boolean" then
                    dispellable[dispelType] = value
                elseif type(value) == "table" then 
                    for _, v in pairs(value) do
                        local nodeInfo = C_Traits.GetNodeInfo(activeConfigID, v)
                        if nodeInfo and nodeInfo.activeRank ~= 0 then
                            dispellable[dispelType] = true
                            break
                        end
                    end
                else 
                    local nodeInfo = C_Traits.GetNodeInfo(activeConfigID, value)
                    if nodeInfo and nodeInfo.activeRank ~= 0 then
                        dispellable[dispelType] = true
                    end
                end
            end
        end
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