local _, tpm = ...
local push = table.insert
tpm.Wormholes = {
	[30542] = true,
	[18984] = true,
	[18986] = true,
	[30544] = true,
	[48933] = true,
	[87215] = true,
	[112059] = true,
	[151652] = true,
	[168807] = true,
	[168808] = true,
	[172924] = true,
	[198156] = true,
	[221966] = true,
	[248485] = true,
}

function tpm:UpdateAvailableWormholes()
	local availableWormholes = {}

	for id, _ in pairs(tpm.Wormholes) do
		if PlayerHasToy(id) then
			push(availableWormholes, id)
		end
	end

	tpm.AvailableWormholes = availableWormholes
	tpm.AvailableWormholes.GetUsable = function()

		if #tpm.AvailableWormholes == 0 then
			return {}
		end

		local usableWormholes = {}

		for _, wormholeId in ipairs(availableWormholes) do
			if C_ToyBox.IsToyUsable(wormholeId) then
				table.insert(usableWormholes, wormholeId)
			end
		end

		table.sort(usableWormholes)

		return usableWormholes
	end
end
