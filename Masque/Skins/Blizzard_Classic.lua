
local _, Core = ...


local L = Core.Locale

local Hidden = Core._Hidden


local SkinID = "Blizzard Classic"


local Skin = {
	API_VERSION = Core.API_VERSION,
	Shape = "Blizzard",
	SkinID = SkinID,

	Author = "|cff0099ffBlizzard Entertainment|r",
	Description = L["The default classic button style."],
	Version = Core.Version,

	Backdrop = {
		Texture = [[Interface\Buttons\UI-Quickslot]],
		Color = {1, 1, 1, 0.4},
		Width = 66,
		Height = 66,
		OffsetX = 0.5,
		OffsetY = -0.5,
		BagSlot = {
			Texture = [[Interface\PaperDoll\UI-PaperDoll-Slot-Bag]],
			Width = 39,
			Height = 38,
		},
		Item = {
			Texture = [[Interface\Buttons\UI-Quickslot]],
			Color = {1, 1, 1, 0.4},
			Width = 64,
			Height = 64,
			OffsetX = 0.5,
			OffsetY = -0.5,
		},
	},
	Icon = {
		Backpack = [[Interface\Icons\INV_Misc_Bag_08]],
		Width = 36,
		Height = 36,
	},
	Shadow = Hidden,
	Normal = {
		Texture = [[Interface\Buttons\UI-Quickslot2]],
		EmptyColor = {1, 1, 1, 0.5},
		Width = 66,
		Height = 66,
		OffsetX = 0.5,
		OffsetY = -0.5,
		UseStates = true,
		Aura = Hidden,
		Item = {
			Texture = [[Interface\Buttons\UI-Quickslot2]],
			Width = 62,
			Height = 62,
			OffsetX = 0.5,
			OffsetY = -0.5,
			UseStates = true,
		},
		Pet = {
			Texture = [[Interface\Buttons\UI-Quickslot2]],
			EmptyColor = {1, 1, 1, 0.5},
			Width = 65,
			Height = 65,
			OffsetX = 0.5,
			OffsetY = -0.5,
			UseStates = true,
		},
	},
	Disabled = Hidden,
	Pushed = {
		Texture = [[Interface\Buttons\UI-Quickslot-Depress]],
		Width = 38,
		Height = 38,
	},
	Flash = {
		Texture = [[Interface\Buttons\UI-QuickslotRed]],
	},
	Checked = {
		Texture = [[Interface\Buttons\CheckButtonHilight]],
		BlendMode = "ADD",
	},
	SlotHighlight = {
		Texture = [[Interface\Buttons\CheckButtonHilight]],
		BlendMode = "ADD",
		SetAllPoints = true,
	},
	Border = {
		Texture = [[Interface\Buttons\UI-ActionButton-Border]],
		BlendMode = "ADD",
		Debuff = {
			Texture = [[Interface\Buttons\UI-Debuff-Overlays]],
			TexCoords = {0.296875, 0.5703125, 0, 0.515625},
			Width = 40,
			Height = 38,
		},
		Enchant = {
			Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
		},
		Item = { 
			Texture = [[Interface\Common\WhiteIconFrame]],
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
	},
	IconBorder = {
		Texture = [[Interface\Common\WhiteIconFrame]],
		RelicTexture = [[Interface\Artifacts\RelicIconFrame]],
	},
	Gloss = Hidden,
	NewAction = {
		Atlas = "bags-newitem",
	},
	SpellHighlight = {
		Atlas = "bags-newitem",
	},
	IconOverlay = {
		Atlas = "AzeriteIconFrame",
	},
	IconOverlay2 = {
		Atlas = "ConduitIconFrame-Corners",
	},
	NewItem = {
		Atlas = "bags-glow-white",
	},
	QuestBorder = {
		Border = [[Interface\ContainerFrame\UI-Icon-QuestBang]],
		Texture = [[Interface\ContainerFrame\UI-Icon-QuestBorder]],
	},
	UpgradeIcon = {
		Atlas = "bags-greenarrow",
		UseAtlasSize = true,
	},
	ContextOverlay = {
		Color = {0, 0, 0, 0.8},
		UseColor = true,
		SetAllPoints = true,
	},
	SearchOverlay = {
		Color = {0, 0, 0, 0.8},
		UseColor = true,
		SetAllPoints = true,
	},
	JunkIcon = {
		Atlas = "bags-junkcoin",
		UseAtlasSize = true,
		OffsetX = 1,
	},
	Duration = {
		Anchor = "Icon",
	},
	Name = {
		Anchor = "Icon",
		OffsetY = 2,
	},
	Highlight = {
		Texture = [[Interface\Buttons\ButtonHilight-Square]],
	},
	Count = {
		Anchor = "Icon",
		OffsetX = -2,
		OffsetY = 2,
		Item = {
			Anchor = "Icon",
			OffsetX = -5,
			OffsetY = 2,
		},
	},
	HotKey = {
		Anchor = "Icon",
		OffsetX = -2,
		OffsetY = -1,
		Pet = {
			Anchor = "Icon",
			OffsetX = 4,
			OffsetY = -2,
		},
	},
	AutoCast_Frame = {
		Width = 37,
		Height = 37,
		Classic = {
			Width = 28,
			Height = 28,
			OffsetX = 1,
			OffsetY = -0.5,
		},
	},
	AutoCast_Shine = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Ants",
	},
	AutoCast_Mask = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\AutoCast-Mask]],
	},
	AutoCast_Corners = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Corners",
		SetAllPoints = true,
		Classic = {
			Texture = [[Interface\Buttons\UI-AutoCastableOverlay]],
			Width = 64,
			Height = 64,
		},
	},
	Cooldown = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\Mask]],
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge]],
		PulseTexture = [[Interface\Cooldown\star4]],
		Color = {0, 0, 0, 0.8},
		Anchor = "Icon",
	},
	CooldownLoC = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\Mask]],
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge-LoC]],
		PulseTexture = [[Interface\Cooldown\star4]],
		Color = {0.2, 0, 0, 0.8},
		Anchor = "Icon",
	},
	ChargeCooldown = {
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge]],
		Anchor = "Icon",
	},
}


Core.AddSkin(SkinID, Skin, true, true)

Core.DEFAULT_SKIN = Skin
Core.DEFAULT_SKIN_ID = SkinID
