local _, Addon = ...
local Dominos = LibStub("AceAddon-3.0"):GetAddon("Dominos")
local ConfigVersion = 4

local Config = {}

Config.COLOR_KEYS = {
	'xp',
	'xp_bonus',
	'honor',
	'artifact',
	'azerite',
	'gold',
	'gold_realm',
}

Config.DEFAULT_COLORS = {
	xp = '94008CFF',
	xp_bonus = '0063E0FF',
	honor = 'FF3D00FF',
	artifact = 'FFBF73CF',
	azerite = '99CCE6FF',
	gold = 'FFD700FF',
	gold_realm = 'FFF1BAFF'
}

function Config:Init()
	local db = Dominos.db:RegisterNamespace("ProgressBars", self:GetDefaults())
	local dbVersion = db.global.version or 1

	if dbVersion ~= ConfigVersion then
		self:Upgrade(db, dbVersion)
		db.global.version = ConfigVersion
	end

	self.db = db
end

function Config:GetDefaults()
	return {
		profile = {
			one_bar = true,
			skip_inactive_modes = false,
			gold_goal = 0,
			colors = CopyTable(self.DEFAULT_COLORS)
		},

		char = {
			bars = {
				["**"] = {
				}
			}
		}
	}
end

function Config:SetBarMode(barId, mode)
	local barSettings = self.db.char.bars[barId]

	if type(barSettings) == "table" then
		barSettings.mode = mode
	else
		self.db.char.bars[barId] = {
			["mode"] = mode
		}
	end
end

function Config:GetBarMode(barId)
	return self.db.char.bars[barId].mode
end

function Config:SetOneBarMode(enable)
	self.db.profile.one_bar = enable and true
end

function Config:OneBarMode()
	return self.db.profile.one_bar
end

function Config:SetSkipInactiveModes(skip)
	self.db.profile.skip_inactive_modes = skip and true
end

function Config:SkipInactiveModes()
	return self.db.profile.skip_inactive_modes
end

function Config:GoldGoal()
	return self.db.profile.gold_goal
end

function Config:SetGoldGoal(value)
	self.db.profile.gold_goal = value or 0
end

function Config:SetColor(key, r, g, b, a)
	self.db.profile.colors[key] = Dominos:GetHexFromColor(r, g, b, a)
end

function Config:ResetColors()
	for _, key in pairs(self.COLOR_KEYS) do
		self.db.profile.colors[key] = nil
	end
end

function Config:HasCustomColor(key)
	return self.db.profile.colors[key] ~= self.DEFAULT_COLORS[key]
end

function Config:GetColor(key)
	return (
		Dominos:GetColorFromHex(self.db.profile.colors[key])
		or Dominos:GetColorFromHex(self.DEFAULT_COLORS[key])
	)
end

Addon.Config = Config
