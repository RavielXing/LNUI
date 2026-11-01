U1PLUG["AutoLootPlus"] = function()

local addon = CreateFrame("Frame")

addon:RegisterEvent("LOOT_READY")

addon:SetScript("OnEvent", function ()
	if C_CVar.GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE") then
		for i = GetNumLootItems(), 1, -1 do
			LootSlot(i)
		end
	end
end)

end