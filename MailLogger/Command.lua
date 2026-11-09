
local AddonName, Addon = ...
local L = Addon.L

local function ShowUIElements(show)
    Addon.Output.dropdowntitle:SetShown(show)
    Addon.Output.dropdownlist:SetShown(show)
    Addon.Output.dropdownbutton:SetShown(show)
    Addon.Calendar.background:Show(show)
end

local function PrintAndRefresh(mode)
    Addon:PrintTradeLog(mode, nil)
    Addon:GetAvailableDate()
    Addon:RefreshCalendar()
end

SLASH_MLC1 = "/maillogger"
SLASH_MLC2 = "/ml"

SlashCmdList["MLC"] = function(Command)
    local cmd = Command:lower()

    if not Addon.Output.background then
        Addon.SetWindow:Initialize()
        Addon.Output:Initialize()
        Addon.Calendar:Initialize()
    end

    local commandModes = {
        all = "ALL",
        tradelog = "TRADE",
        tl = "TRADE",  
        maillog = "MAIL",
        ml = "MAIL",   
        sent = "SMAIL",
        sm = "SMAIL", 
        received = "RMAIL",
        rm = "RMAIL"  
    }

    local mode = commandModes[cmd]

    if cmd == "gui" then
        Addon.SetWindow.background:SetShown(not Addon.SetWindow.background:IsShown())
    elseif mode then
        ShowUIElements(true)  
        PrintAndRefresh(mode) 
    else
        print(L["MAILLOGGER TIPS"])
    end
end

SlashCmdList["ml"] = SlashCmdList["MLC"]