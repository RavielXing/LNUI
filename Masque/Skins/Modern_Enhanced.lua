
local _, Core = ...


local L = Core.Locale

local Hidden = Core._Hidden


Core.AddSkin("Modern Enhanced", {
	Shape = "Modern",
	Template = "Blizzard Modern",

	Authors = {"StormFX", "|cff0099ffBlizzard Entertainment|r"},
	Description = L["An enhanced version of the modern button style."],
	Discord = Core.Discord,
	Websites = Core.Websites,

	Gloss = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\Gloss]],
		Color = {1, 1, 1, 0.8},
		Width = 52,
		Height = 52,
		Backpack = Hidden,
		BagSlot = Hidden,
		Item = Hidden,
	},
}, true)
