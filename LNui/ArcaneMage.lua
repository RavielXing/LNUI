--by 简繁

U1PLUG["ArcaneMage"] = function()

local _, cls = UnitClass("player")
if cls == "MAGE" then
	EventRegistry:RegisterFrameEventAndCallback("UNIT_SPELLCAST_SUCCEEDED",function(_,unit,_,spellID)
		if unit ~= "player" then return end
		if spellID ~= 365350 then return end
		if not C_SpellBook.IsSpellKnown(449619) then return end
		local s = C_SpellBook.IsSpellKnown(449412) and 17.4 or 15
		C_Timer.After(s-4.1, function()
			if UnitIsDead("player") then return end
			PlaySoundFile("Interface\\AddOns\\LNui\\sounds\\568154.mp3", "Master")
		end)
	end)
end

end