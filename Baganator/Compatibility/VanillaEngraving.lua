local addonTable = select(2, ...)

if C_Engraving and C_Engraving.IsEngravingEnabled() then
  local frame = CreateFrame("Frame")
  frame:RegisterEvent("PLAYER_LOGIN")
  frame:RegisterEvent("ENGRAVING_MODE_CHANGED")
  frame:RegisterEvent("RUNE_UPDATED")
  frame:SetScript("OnEvent", function()
    local start = debugprofilestop()
    C_Engraving.RefreshRunesList()

    if addonTable.Config.Get(addonTable.Config.Options.DEBUG_TIMERS) then
      addonTable.Utilities.DebugOutput("refreshruneslist", debugprofilestop() - start)
    end
  end)
end
