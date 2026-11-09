
local _, Core = ...


local L = Core.Locale

local Hidden = Core._Hidden


local SkinID = "Blizzard Modern"


local Skin = {
	API_VERSION = Core.API_VERSION,
	Shape = "Blizzard",
	SkinID = SkinID,

	Author = "|cff0099ffBlizzard Entertainment|r",
	Description = L["The default modern button style."],
	Version = Core.Version,

	Mask = {
		Texture = [[Interface/AddOns/Masque/Textures/Modern/Mask]],
		Width = 33,
		Height = 33,
		Anchor = "Icon",
		BagSlot = {
			Texture = [[Interface\CharacterFrame\TempPortraitAlphaMask]],
			Width = 28,
			Height = 28,
			OffsetX = -1,
			OffsetY = 1,
		},
	},
	Backdrop = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Slot",
		Backpack = Hidden,
		BagSlot = {
			Texture = [[Interface\Addons\Masque\Textures\Backdrop\Slot-Modern]],
			UseMask = true,
			SetAllPoints = true,
		},
		Item = {
			Atlas = "bags-item-slot64",
		},
	},
	Icon = {
		UseMask = true,
		Aura = {
			Point = "TOP",
			RelPoint = "TOP",
		},
		BagSlot = {
			UseMask = true,
		},
		Item = {
			Width = 36,
			Height = 36,
		},
	},
	Shadow = Hidden,
	Normal = {
		Atlas = "UI-HUD-ActionBar-IconFrame",
		Width = 37, 
		Height = 36, 
		OffsetX = 1, 
		OffsetY = -0.5, 
		Aura = Hidden,
		Backpack = {
			Atlas = "bag-main",
			UseStates = true,
		},
		BagSlot = {
			Atlas = "bag-border",
			SetAllPoints = true,
			UseStates = true,
		},
		Item = {
			Texture = [[Interface\Buttons\UI-Quickslot2]],
			Width = 62,
			Height = 62,
			OffsetX = 0.5,
			OffsetY = -0.5,
			UseStates = true,
		},
		ReagentBag = {
			Atlas = "bag-reagent-border",
			SetAllPoints = true,
			UseStates = true,
		},
	},
	Disabled = Hidden,
	Pushed = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Down",
		UseAtlasSize = false,
		Width = 37, 
		Height = 36, 
		OffsetX = 1, 
		OffsetY = -0.5, 
		Backpack = {
			Atlas = "bag-main",
		},
		BagSlot = {
			Atlas = "bag-border",
			SetAllPoints = true,
		},
		Item = {
			Texture = [[Interface\Buttons\UI-Quickslot-Depress]],
		},
		ReagentBag = {
			Atlas = "bag-reagent-border",
			SetAllPoints = true,
		},
	},
	Flash = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Flash",
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
		Item = { 
			Atlas = "bags-glow-flash",
			BlendMode = "ADD",
			DrawLayer = "OVERLAY",
			DrawLevel = 2,
			Width = 90,
			Height = 90,
		},
	},
	Checked = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Mouseover",
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
		Backpack = {
			Atlas = "bag-main-highlight",
		},
		BagSlot = {
			Atlas = "bag-border-highlight",
			SetAllPoints = true,
		},
	},
	SlotHighlight = {
		Atlas = "bag-border-highlight",
		SetAllPoints = true,
		Backpack = {
			Atlas = "bag-main-highlight",
		},
	},
	Border = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Border",
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
		Debuff = {
			Texture = [[Interface\Buttons\UI-Debuff-Overlays]],
			TexCoords = {0.296875, 0.5703125, 0, 0.515625},
			Width = 40,
			Height = 38,
			Anchor = "Icon",
		},
		Enchant = {
			Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
			Anchor = "Icon",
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
		Anchor = "Icon",
	},
	EnchantBorder = {
		Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
		Anchor = "Icon",
	},
	IconBorder = {
		Texture = [[Interface\Common\WhiteIconFrame]],
		RelicTexture = [[Interface\Artifacts\RelicIconFrame]],
	},
	Gloss = Hidden,
	NewAction = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Mouseover",
		Color = {1, 1, 1, 0.5},
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
	},
	SpellHighlight = {
		Atlas = "UI-HUD-ActionBar-IconFrame-Mouseover",
		Color = {1, 1, 1, 0.5},
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
	},
	IconOverlay = {
		Atlas = "AzeriteIconFrame",
		Width = 37,
		Height = 37,
	},
	IconOverlay2 = {
		Atlas = "ConduitIconFrame-Corners",
		Width = 37,
		Height = 37,
	},
	NewItem = {
		Atlas = "bags-glow-white",
		UseAtlasSize = true,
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
		Width = 37,
		Height = 37,
		UseColor = true,
		UseMask = true,
	},
	SearchOverlay = {
		Color = {0, 0, 0, 0.8},
		Width = 37,
		Height = 37,
		UseColor = true,
		UseMask = true,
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
		Atlas = "UI-HUD-ActionBar-IconFrame-Mouseover",
		Width = 37, 
		Height = 36, 
		OffsetX = 0.5, 
		Backpack = {
			Atlas = "bag-main-highlight",
			Color = {1, 1, 1, 0.4},
		},
		BagSlot = {
			Atlas = "bag-border-highlight",
			Color = {1, 1, 1, 0.4},
		},
		Item = {
			Texture = [[Interface\Buttons\ButtonHilight-Square]],
			Width = 37,
			Height = 37,
		},
	},
	Count = {
		Anchor = "Icon",
		OffsetX = -3,
		OffsetY = 3,
		Aura = {
			Anchor = "Icon",
			OffsetX = -2,
			OffsetY = 2,
		},
		Item = {
			Anchor = "Icon",
			OffsetX = -5,
			OffsetY = 2,
		},
	},
	HotKey = {
		Anchor = "Icon",
		OffsetX = -4, 
		OffsetY = -4, 
		Pet = {
			Anchor = "Icon",
			OffsetX = -3,
			OffsetY = -3,
		},
	},
	AutoCast_Frame = {
		Width = 37,
		Height = 37,
		Classic = {
			Width = 28,
			Height = 28,
			OffsetX = 1.5,
			OffsetY = -1,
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
			Atlas = "UI-HUD-ActionBar-PetAutoCast-Corners",
			Width = 64,
			Height = 64,
			OffsetX = -0.5,
		},
	},
	Cooldown = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\Mask]],
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge]],
		PulseTexture = [[Interface\Cooldown\star4]],
		Color = {0, 0, 0, 0.8},
		Width = 31,
		Height = 31,
		Anchor = "Icon",
	},
	CooldownLoC = {
		Texture = [[Interface\AddOns\Masque\Textures\Modern\Mask]],
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge-LoC]],
		PulseTexture = [[Interface\Cooldown\star4]],
		Color = {0.2, 0, 0, 0.8},
		Width = 31,
		Height = 31,
		Anchor = "Icon",
	},
	ChargeCooldown = {
		EdgeTexture = [[Interface\AddOns\Masque\Textures\Modern\Edge]],
		Width = 31,
		Height = 31,
		Anchor = "Icon",
	},
	SpellAlert = {
		Height = 38,
		Width = 38,
		AltGlow = {
			Height = 45,
			Width = 45,
		},
		Classic = {
			Height = 30,
			Width = 30,
		},
		Modern = {
			Height = 32,
			Width = 32,
		},
		["Modern-Lite"] = {
			Height = 32,
			Width = 32,
		},
	},
	AssistedCombatHighlight = {
		Width = 45,
		Height = 45,
	},
}


Core.AddSkin(SkinID, Skin, true, true)

if Core.WOW_RETAIL then
	Core.DEFAULT_SKIN = Skin
	Core.DEFAULT_SKIN_ID = SkinID
end
