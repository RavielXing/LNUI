
local _, Core = ...


local L = Core.Locale


Core.AddSkin("Zoomed", {
	Shape = "Square",
	Template = "Blizzard Classic",

	Authors = Core.Authors,
	Description = L["A square skin with zoomed icons and a semi-transparent background."],
	Discord = Core.Discord,
	Websites = Core.Websites,

	Backdrop = {
		Color = {0, 0, 0, 0.5},
		UseColor = true,
	},
	Icon = {
		TexCoords = {0.07, 0.93, 0.07, 0.93},
	},
	Normal = Core._Hidden,
	Pushed = {
		Texture = [[Interface\Buttons\UI-Quickslot-Depress]],
		DrawLevel = 1,
		Width = 38,
		Height = 38,
	},
	Checked = {
		Texture = [[Interface\Buttons\CheckButtonHilight]],
		BlendMode = "ADD",
		Width = 38,
		Height = 38,
	},
	SlotHighlight = "Checked",
	Border = {
		Texture = [[Interface\Buttons\UI-ActionButton-Border]],
		BlendMode = "ADD",
		Width = 66,
		Height = 66,
		OffsetX = 0.5,
		OffsetY = 0.5,
		Debuff = {
			Texture = [[Interface\Buttons\UI-Debuff-Overlays]],
			TexCoords = {0.296875, 0.5703125, 0, 0.515625},
			Width = 40,
			Height = 38,
		},
		Enchant = {
			Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
			Width = 40,
			Height = 40,
		},
		Item = {
			Texture = [[Interface\Common\WhiteIconFrame]],
			Width = 38,
			Height = 38,
		},
	},
	DebuffBorder = {
		Texture = [[Interface\Buttons\UI-Debuff-Overlays]],
		TexCoords = {0.296875, 0.5703125, 0, 0.515625},
		Width = 40,
		Height = 38,
	},
	EnchantBorder = {
		Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
		Width = 40,
		Height = 40,
	},
	IconBorder = {
		Texture = [[Interface\Common\WhiteIconFrame]],
		RelicTexture = [[Interface\Artifacts\RelicIconFrame]],
		Width = 38,
		Height = 38,
	},
	NewAction = {
		Atlas = "bags-newitem",
		Width = 46,
		Height = 46,
	},
	SpellHighlight = "NewAction",
	IconOverlay = {
		Atlas = "AzeriteIconFrame",
		Width = 38,
		Height = 38,
	},
	IconOverlay2 = {
		Atlas = "ConduitIconFrame-Corners",
		Width = 38,
		Height = 38,
	},
	ContextOverlay = {
		Color = {0, 0, 0, 0.8},
		Width = 38,
		Height = 38,
		UseColor = true,
	},
	SearchOverlay = "ContextOverlay",
	AutoCast_Frame = {
		Width = 37,
		Height = 37,
		Classic = {
			Width = 30,
			Height = 30,
			OffsetX = 0.5,
		},
	},
	AutoCast_Mask = {
		Texture = [[Interface\AddOns\Masque\Textures\Square\AutoCast-Mask]],
		Width = 34,
		Height = 34,
	},
	AutoCast_Corners = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Corners",
		Width = 38,
		Height = 38,
		Classic = {
			Atlas = "UI-HUD-ActionBar-PetAutoCast-Corners",
			Width = 66,
			Height = 66,
		},
	},
	SpellAlert = {
		Width = 40,
		Height = 40,
		AltGlow = {
			Height = 46,
			Width = 46,
		},
		Classic = {
			Height = 34,
			Width = 34,
		},
		Modern = {
			Height = 34,
			Width = 34,
		},
		["Modern-Lite"] = {
			Height = 33,
			Width = 33,
		},
	},
	AssistedCombatHighlight = {
		Width = 46,
		Height = 46,
	},
}, true)
