
local _, Core = ...


local Hidden = {Hide = true}

local PATH_BASE = [[Interface\AddOns\Masque\Textures\]]
local PATH_BACKDROP = PATH_BASE..[[Backdrop\]]
local PATH_SQUARE = PATH_BASE..[[Square\]]

local BACKDROP_ACTION = PATH_BACKDROP.."Action"
local BACKDROP_AURA = PATH_BACKDROP.."Aura"
local BACKDROP_ITEM = PATH_BACKDROP.."Action"

local STR_ADD = "ADD"
local STR_ARTWORK = "ARTWORK"
local STR_BOTTOM = "BOTTOM"
local STR_BOTTOMRIGHT = "BOTTOMRIGHT"
local STR_CENTER = "CENTER"
local STR_BACKGROUND = "BACKGROUND"
local STR_ICON = "Icon"
local STR_OVERLAY = "OVERLAY"
local STR_RIGHT = "RIGHT"
local STR_TOP = "TOP"
local STR_TOPLEFT = "TOPLEFT"
local STR_TOPRIGHT = "TOPRIGHT"

local Defaults = {
	BlendMode = "BLEND",
	WrapMode = "CLAMPTOBLACKADDITIVE",
	Scale = 1,
	Size = 36,
	Point = STR_CENTER,
	RelPoint = STR_CENTER,
	OffsetX = 0,
	OffsetY = 0,


	Backdrop = {
		Texture = PATH_BACKDROP.."Slot-Modern",
		Textures = {
			Action = BACKDROP_ACTION,
			Aura = BACKDROP_AURA,
			Backpack = BACKDROP_ITEM,
			BagSlot = BACKDROP_ITEM,
			Buff = BACKDROP_AURA,
			Debuff = PATH_BACKDROP.."Debuff",
			Enchant = PATH_BACKDROP.."Enchant",
			Item = BACKDROP_ITEM,
			KeyRing = BACKDROP_ITEM,
			Pet = PATH_BACKDROP.."Pet",
			Possess = BACKDROP_ACTION,
			ReagentBag = BACKDROP_ITEM,
			Stance = BACKDROP_ACTION,
		},
		Color = {0, 0, 0, 0.5}, 
		DrawLayer = STR_BACKGROUND,
		DrawLevel = -1,
	},
	Icon = {
		Backpack = [[Interface\Icons\INV_Misc_Bag_08]],
		DrawLayer = STR_BACKGROUND,
		DrawLevel = 0,
	},
	Shadow = {
		DrawLayer = STR_ARTWORK,
		DrawLevel = -1,
	},
	Normal = {
		Texture = [[Interface\Buttons\UI-Quickslot2]],
		DrawLayer = STR_ARTWORK,
		DrawLevel = 0,
	},
	Disabled = Hidden, 
	Pushed = { 
		Texture = [[Interface\Buttons\UI-Quickslot-Depress]],
		DrawLayer = STR_ARTWORK,
		DrawLevel = 0,
	},
	Checked = { 
		Texture = [[Interface\Buttons\CheckButtonHilight]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
	},
	SlotHighlight = { 
		Texture = [[Interface\Buttons\CheckButtonHilight]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
	},
	Flash = { 
		Texture = [[Interface\Buttons\UI-QuickslotRed]],
		DrawLayer = STR_ARTWORK,
		DrawLevel = 1,
	},
	Border = { 
		Texture = [[Interface\Buttons\UI-ActionButton-Border]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
		Size = 62,
		Item = { 
			Texture = [[Interface\Common\WhiteIconFrame]],
			DrawLayer = STR_OVERLAY,
			DrawLevel = 0,
		},
	},
	DebuffBorder = { 
		Texture = [[Interface\Buttons\UI-Debuff-Overlays]],
		TexCoords = {0.296875, 0.5703125, 0, 0.515625},
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
		Size = 38,
	},
	EnchantBorder = { 
		Texture = [[Interface\Buttons\UI-TempEnchant-Border]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
		Size = 38,
	},
	IconBorder = {
		Texture = [[Interface\Common\WhiteIconFrame]],
		RelicTexture = [[Interface\Artifacts\RelicIconFrame]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
	},
	Gloss = {
		DrawLayer = STR_OVERLAY,
		DrawLevel = 1,
	},
	NewAction = { 
		Atlas = "Bags-NewItem",
		BlendMode = STR_ADD,
		DrawLayer = STR_OVERLAY,
		DrawLevel = 1,
		Size = 44,
	},
	SpellHighlight = { 
		Atlas = "Bags-NewItem",
		BlendMode = STR_ADD,
		DrawLayer = STR_OVERLAY,
		DrawLevel = 1,
		Size = 44,
	},
	IconOverlay = { 
		Atlas = "AzeriteIconFrame",
		DrawLayer = STR_OVERLAY,
		DrawLevel = 1,
		Size = 36,
	},
	IconOverlay2 = { 
		Atlas = "ConduitIconFrame-Corners",
		DrawLayer = STR_OVERLAY,
		DrawLevel = 2,
		Size = 36,
	},
	NewItem = {
		Atlas = "Bags-Glow-White",
		BlendMode = STR_ADD,
		DrawLayer = STR_OVERLAY,
		DrawLevel = 2,
		Size = 37,
	},
	QuestBorder = {
		Border = [[Interface\ContainerFrame\UI-Icon-QuestBang]],
		Texture = [[Interface\ContainerFrame\UI-Icon-QuestBorder]],
		DrawLayer = STR_OVERLAY,
		DrawLevel = 2,
	},
	UpgradeIcon = { 
		Atlas = "Bags-GreenArrow",
		UseAtlasSize = true,
		DrawLayer = STR_OVERLAY,
		DrawLevel = 3, 
		Size = 16,
		Point = STR_TOPLEFT,
		RelPoint = STR_TOPLEFT,
	},
	ContextOverlay = { 
		Color = {0, 0, 0, 0.8},
		DrawLayer = STR_OVERLAY,
		DrawLevel = 4,
		Size = 37,
		UseColor = true,
	},
	SearchOverlay = { 
		Color = {0, 0, 0, 0.8},
		DrawLayer = STR_OVERLAY,
		DrawLevel = 4,
		Size = 37,
		UseColor = true,
	},
	JunkIcon = { 
		Atlas = "Bags-JunkCoin",
		UseAtlasSize = true,
		DrawLayer = STR_OVERLAY,
		DrawLevel = 5,
		Size = 20,
		Point = STR_TOPLEFT,
		RelPoint = STR_TOPLEFT,
	},
	Duration = {
		JustifyH = STR_CENTER,
		JustifyV = STR_TOP,
		DrawLayer = STR_OVERLAY,
		Width = 36,
		Height = 0,
		Anchor = STR_ICON,
		Point = STR_TOP,
		RelPoint = STR_BOTTOM,
	},
	Name = {
		JustifyH = STR_CENTER,
		JustifyV = STR_BOTTOM,
		DrawLayer = STR_OVERLAY,
		Width = 36,
		Height = 0, 
		Anchor = STR_ICON,
		Point = STR_BOTTOM,
		RelPoint = STR_BOTTOM,
	},
	Highlight = { 
		Texture = [[Interface\Buttons\ButtonHilight-Square]],
		BlendMode = STR_ADD,
		DrawLayer = "HIGHLIGHT",
		DrawLevel = 0,
	},
	Count = {
		JustifyH = STR_RIGHT,
		JustifyV = STR_BOTTOM,
		DrawLayer = STR_OVERLAY,
		Width = 0,
		Height = 0,
		Anchor = STR_ICON,
		Point = STR_BOTTOMRIGHT,
		RelPoint = STR_BOTTOMRIGHT,
	},
	HotKey = {
		JustifyH = STR_RIGHT,
		JustifyV = STR_TOP,
		DrawLayer = STR_OVERLAY,
		Width = 36,
		Height = 0, 
		Anchor = STR_ICON,
		Point = STR_TOPRIGHT,
		RelPoint = STR_TOPRIGHT,
	},
	AutoCast_Frame = {
		Size = 37,
		Classic = {
			Size = 34,
		},
	},
	AutoCast_Shine = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Ants",
		DrawLayer = STR_OVERLAY,
		DrawLevel = 0,
		Size = 49,
	},
	AutoCast_Mask = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Mask",
		Size = 30,
	},
	AutoCast_Corners = {
		Atlas = "UI-HUD-ActionBar-PetAutoCast-Corners",
		DrawLayer = STR_OVERLAY,
		DrawLevel = 1,
		Size = 45,
		Classic = {
			Texture = [[Interface\Buttons\UI-AutoCastableOverlay]],
			DrawLayer = STR_OVERLAY,
			DrawLevel = 1,
			Size = 58,
		},
	},
	Cooldown = {
		Swipe = PATH_SQUARE.."Mask",
		SwipeCircle = PATH_BASE..[[Circle\Mask]],
		Edge = PATH_SQUARE.."Edge",
		Pulse = [[Interface\Cooldown\star4]],
		Color = {0, 0, 0, 0.8},
		LoC = {
			Edge = PATH_SQUARE.."Edge-LoC",
			Color = {0.2, 0, 0, 0.8},
		},
	},
}


Core._Hidden = Hidden
Core.SKIN_BASE = Defaults
