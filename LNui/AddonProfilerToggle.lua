U1PLUG["AddonProfilerToggle"] = function()
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        -- 注册并设置CVar
        RegisterCVar("addonProfilerEnabled", "1")
        SetCVar("addonProfilerEnabled", "0")
    end
end)
end