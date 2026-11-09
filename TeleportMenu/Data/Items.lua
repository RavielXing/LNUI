local _, tpm = ...

tpm.ItemTeleports = {
	[32757] = true, 
	[37863] = true, 
	[40586] = true, 
	[44935] = true, 
	[40585] = true, 
	[44934] = true, 
	[45688] = true, 
	[45690] = true, 
	[45691] = true, 
	[45689] = true, 
	[48954] = true, 
	[48955] = true, 
	[48956] = true, 
	[48957] = true, 
	[51557] = true, 
	[51558] = true, 
	[51559] = true, 
	[51560] = true, 
	[52251] = true, 
	[63206] = true, 
	[63207] = true, 
	[63352] = true, 
	[63353] = true, 
	[65274] = true, 
	[65360] = true, 
	[43824] = true, 
	[46874] = true, 
	[50287] = true, 
	[58487] = true, 
	[61379] = true, 
	[63378] = true, 
	[63379] = true, 
	[64457] = true, 
	[68808] = true, 
	[68809] = true, 
	[87548] = true, 
	[92510] = true, 
	[95050] = true, 
	[95051] = true, 
	[95567] = true, 
	[95568] = true, 
	[103678] = true, 
	[117389] = true, 
	[118662] = true, 
	[118663] = true, 
	[118907] = true, 
	[118908] = true, 
	[119183] = true, 
	[128353] = true, 
	[128502] = true, 
	[128503] = true, 
	[129276] = true, 
	[129929] = true, 
	[132119] = true, 
	[132120] = true, 
	[132517] = true, 
	[132523] = true, 
	[136849] = true, 
	[138448] = true, 
	[139590] = true, 
	[139599] = true, 
	[140324] = true, 
	[140493] = true, 
	[141013] = true, 
	[141014] = true, 
	[141015] = true, 
	[141016] = true, 
	[141017] = true, 
	[141324] = true, 
	[141605] = true, 
	[142298] = true, 
	[142469] = true, 
	[142543] = true, 
	[144341] = true, 
	[144391] = true, 
	[144392] = true, 
	[150733] = true, 
	[151016] = true, 
	[159224] = true, 
	[160219] = true, 
	[163694] = true, 
	[166559] = true, 
	[166560] = true, 
	[167075] = true, 
	[168862] = true, 
	[169064] = true, 
	[169297] = true, 
	[172203] = true, 
	[173373] = true, 
	[173430] = true, 
	[173528] = true, 
	[173532] = true, 
	[173537] = true, 
	[173716] = true, 
	[180817] = true, 
	[181163] = true, 
	[184500] = true, 
	[184501] = true, 
	[184502] = true, 
	[184503] = true, 
	[184504] = true, 
	[189827] = true, 
	[191029] = true, 
	[193000] = true, 
	[200613] = true, 
	[201957] = true, 
	[202046] = true, 
	[204481] = true, 
	[205255] = true, 
	[205456] = true, 
	[205458] = true, 
	[211788] = true, 
	[230850] = true, 
	[234389] = true, 
	[234390] = true, 
	[234391] = true, 
	[234392] = true, 
	[234393] = true, 
	[234394] = true, 
	[238727] = true, 
	[243056] = true, 
	[249699] = true, 
	[253629] = true, 
	[266370] = true, 
	[276371] = true, 
}

local itemRequirements = {
	[63206] = { faction = "Alliance" }, 
	[63207] = { faction = "Horde" }, 
	[63352] = { faction = "Alliance" }, 
	[63353] = { faction = "Horde" }, 
	[65274] = { faction = "Horde" }, 
	[65360] = { faction = "Alliance" }, 
	[95050] = { faction = "Horde" }, 
	[95051] = { faction = "Alliance" }, 
	[95567] = { faction = "Alliance" }, 
	[95568] = { faction = "Horde" }, 
	[118907] = { faction = "Alliance" }, 
	[118908] = { faction = "Horde" }, 
	[132119] = { faction = "Horde" }, 
	[132120] = { faction = "Alliance" }, 
	[136849] = { class = "DRUID" }, 
	[144391] = { faction = "Alliance" }, 
	[144392] = { faction = "Horde" }, 
	[169297] = { faction = "Alliance" }, 
	[211788] = { race = "Worgen" }, 
}

function tpm:CanUseItemTeleport(id)
	local requirement = itemRequirements[id]
	if not requirement then
		return true
	end
	if requirement.faction and UnitFactionGroup("player") ~= requirement.faction then
		return false
	end
	if requirement.class and select(2, UnitClass("player")) ~= requirement.class then
		return false
	end
	if requirement.race and select(2, UnitRace("player")) ~= requirement.race then
		return false
	end
	return true
end

function tpm:GetAvailableItemTeleports()
	return tpm.AvailableItemTeleports
end

local cachedToys = {}
function tpm:IsToyTeleport(id)
	return cachedToys[id] or false
end

function tpm:IsItemTeleportOwned(id)
	return (C_Item.GetItemCount(id) or 0) > 0 or PlayerHasToy(id)
end

function tpm:UpdateAvailableItemTeleports()
	local AvailableItemTeleports = {}

	for id, _ in pairs(tpm.ItemTeleports) do
		if tpm:IsItemTeleportOwned(id) and tpm:CanUseItemTeleport(id) and tpm:GetOptions()[id] == true then
			local isToy = select(1, C_ToyBox.GetToyInfo(id)) ~= nil
			cachedToys[id] = isToy
			table.insert(AvailableItemTeleports, id)
		end
	end

	tpm.AvailableItemTeleports = AvailableItemTeleports
end
