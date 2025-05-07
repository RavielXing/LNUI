local AF = _G.AbstractFramework

AF.AddEventHandler(AF)

local IsInInstance = IsInInstance
local wasInInstance = nil


AF:RegisterEvent("PLAYER_ENTERING_WORLD", function()
    local isIn, iType = IsInInstance()
    if isIn then
        AF.Fire("AF_INSTANCE_ENTER", iType, wasInInstance)
        wasInInstance = true
    else
        AF.Fire("AF_INSTANCE_LEAVE", iType, wasInInstance)
        wasInInstance = false
    end
end)

AF:RegisterEvent("PLAYER_REGEN_DISABLED", AF.GetFireFunc("AF_COMBAT_ENTER"))
AF:RegisterEvent("PLAYER_REGEN_ENABLED", AF.GetFireFunc("AF_COMBAT_LEAVE"))