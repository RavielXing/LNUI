local _, tpm = ...
local AvailableHearthstones = {}
local covenantsMaxed = nil

local function GetCovenantData(id)

	if covenantsMaxed then
		return covenantsMaxed[id]
	end

	covenantsMaxed = {}

	for i = 1, 4 do
		local _, _, completed = GetAchievementCriteriaInfo(15646, i)
		covenantsMaxed[i] = completed
	end
end

tpm.Hearthstones = {
	[54452] = true,
	[64488] = true,
	[93672] = true,
	[142542] = true,
	[162973] = true,
	[163045] = true,
	[163206] = true,
	[165669] = true,
	[165670] = true,
	[165802] = true,
	[166746] = true,
	[166747] = true,
	[168907] = true,
	[172179] = true,
	[180290] = function()

		if GetCovenantData(3) then
			return true
		end

		local covenantID = C_Covenants.GetActiveCovenantID()

		if covenantID == 3 then
			return true
		end
	end,

	[182773] = function()

		if GetCovenantData(2) then
			return true
		end

		local covenantID = C_Covenants.GetActiveCovenantID()

		if covenantID == 4 then
			return true
		end
	end,

	[183716] = function()

		if GetCovenantData(4) then
			return true
		end

		local covenantID = C_Covenants.GetActiveCovenantID()

		if covenantID == 2 then
			return true
		end
	end,

	[184353] = function()

		if GetCovenantData(1) then
			return true
		end

		local covenantID = C_Covenants.GetActiveCovenantID()

		if covenantID == 1 then
			return true
		end
	end,

	[188952] = true,
	[190196] = true,
	[190237] = true,
	[193588] = true,
	[200630] = true,
	[206195] = true,
	[208704] = true,
	[209035] = true,
	[210455] = function()
		local _, _, raceId = UnitRace("player")

		if raceId == 11 or raceId == 30 then
			return true
		end
	end,

	[212337] = true,
	[228940] = true,
	[236687] = true,
	[235016] = true,
	[245970] = true,
	[246565] = true,
	[257736] = true,
	[263489] = true,
	[263933] = true,
	[264367] = true,
	[265100] = true,
	[281136] = true,
	[281615] = true,
}

function tpm:GetAvailableHearthstoneToys()
	local hearthstoneNames = {}

	for _, toyId in pairs(AvailableHearthstones) do
		local _, name, texture = C_ToyBox.GetToyInfo(toyId)

		if not texture then
			texture = "Interface\\Icons\\inv_hearthstonepet"
		end

		if not name then
			name = tostring(toyId)
		end

		hearthstoneNames[toyId] = { name = name, texture = texture }
	end

	return hearthstoneNames
end

function tpm:UpdateAvailableHearthstones()
	AvailableHearthstones = {}

	for id, usable in pairs(tpm.Hearthstones) do
		if PlayerHasToy(id) then
			if type(usable) == "function" and usable() then
				table.insert(AvailableHearthstones, id)
			elseif usable == true then
				table.insert(AvailableHearthstones, id)
			end
		end
	end

	tpm.AvailableHearthstones = AvailableHearthstones
end

local RANDOM_EXCLUDED_KEY = "Teleports:Hearthstone:Random:Excluded"

function tpm:GetRandomHearthstoneExclusions()
	local settingsDB = tpm:GetSettingsDB()
	local excluded = settingsDB[RANDOM_EXCLUDED_KEY]

	if type(excluded) ~= "table" then
		excluded = {}
		settingsDB[RANDOM_EXCLUDED_KEY] = excluded
	end

	return excluded
end

function tpm:IsHearthstoneInRandomPool(id)
	return not tpm:GetRandomHearthstoneExclusions()[id]
end

function tpm:SetHearthstoneInRandomPool(id, included)
	tpm:GetRandomHearthstoneExclusions()[id] = (not included) or nil
end

function tpm:ResetRandomHearthstonePool()
	wipe(tpm:GetRandomHearthstoneExclusions())
end

function tpm:GetRandomHearthstonePool()
	local pool = {}

	for _, id in ipairs(tpm.AvailableHearthstones) do
		if tpm:IsHearthstoneInRandomPool(id) then
			table.insert(pool, id)
		end
	end

	if #pool == 0 then
		return tpm.AvailableHearthstones
	end

	return pool
end
do
	local lastRandomHearthstone = nil

	function tpm:GetRandomHearthstone(retry)

		if #tpm.AvailableHearthstones == 0 then
			tpm:UpdateAvailableHearthstones()
		end

		local pool = tpm:GetRandomHearthstonePool()

		if #pool == 0 then
			return
		end

		if #pool == 1 then
			return pool[1]
		end

		local randomHs = pool[math.random(#pool)]

		if lastRandomHearthstone == randomHs then
			randomHs = self:GetRandomHearthstone(true)
		end

		if not retry then
			lastRandomHearthstone = randomHs
		end

		return randomHs
	end
end
