
local _, Core = ...


local error, type = error, type


local L = Core.Locale

local GetFlipBookAnimation = Core.GetFlipBookAnimation


local BASE_ALTGLOW = "UI-HUD-RotationHelper-ProcAltGlow"
local BASE_LOOP = "UI-HUD-ActionBar-Proc-Loop-Flipbook"
local BASE_START = "UI-HUD-ActionBar-Proc-Start-Flipbook"
local BASE_UID = "_uID_SAA"

local LOOP_CLASSIC = "SpellAlert-Loop-Classic"
local LOOP_MODERN = "SpellAlert-Loop-Modern"
local LOOP_MODLITE = "SpellAlert-Loop-Modern-Lite"

local PATH_BASE = [[Interface\AddOns\Masque\Textures\]]
local PATH_CIRCLE = PATH_BASE..[[Circle\]]
local PATH_HEXAGON = PATH_BASE..[[Hexagon\]]
local PATH_HEXATED = PATH_BASE..[[Hexagon-Rotated\]]
local PATH_MODERN = PATH_BASE..[[Modern\]]
local PATH_SQUARE = PATH_BASE..[[Square\]]

local STR_ALTGLOW = "SpellAlert-AltGlow"
local STR_CENTER = "CENTER"
local STR_CIRCLE = "Circle"
local STR_CLASSIC = "Classic"
local STR_HEXAGON = "Hexagon"
local STR_HEXATED = "Hexagon-Rotated"
local STR_MODERN = "Modern"
local STR_MODLITE = "Modern-Lite"
local STR_SQUARE = "Square"

local TYPE_STRING = "string"
local TYPE_TABLE = "table"


local SIZE_ALTGLOW = 49
local SIZE_CLASSIC = 64
local SIZE_MODERN = 84

local Overlays = {
	Circle = {
		Ants = PATH_CIRCLE.."SpellAlert-Ants",
		Glow = PATH_CIRCLE.."SpellAlert-Glow",
	},
	Square = {
		Ants = [[Interface\SpellActivationOverlay\IconAlertAnts]],
		Glow = [[Interface\SpellActivationOverlay\IconAlert]],
	},
}

local AltGlows = {
	[STR_CIRCLE] = {
		Texture = PATH_CIRCLE..STR_ALTGLOW,
		Width = SIZE_ALTGLOW,
		Height = SIZE_ALTGLOW,
	},
	[STR_HEXAGON] = {
		Texture = PATH_HEXAGON..STR_ALTGLOW,
		Width = SIZE_ALTGLOW,
		Height = SIZE_ALTGLOW,
	},
	[STR_HEXATED] = {
		Texture = PATH_HEXATED..STR_ALTGLOW,
		Width = SIZE_ALTGLOW,
		Height = SIZE_ALTGLOW,
	},
	[STR_MODERN] = {
		Texture = PATH_MODERN..STR_ALTGLOW,
		Width = SIZE_ALTGLOW,
		Height = SIZE_ALTGLOW,
	},
	[STR_SQUARE] = {
		Texture = PATH_SQUARE..STR_ALTGLOW,
		Width = SIZE_ALTGLOW,
		Height = SIZE_ALTGLOW,
	},
}

local FlipBooks = {
	[STR_CLASSIC] = {
		[STR_CIRCLE] = {
			LoopTexture = PATH_CIRCLE..LOOP_CLASSIC,
			FrameHeight = SIZE_CLASSIC,
			FrameWidth = SIZE_CLASSIC,
		},
		[STR_HEXAGON] = {
			LoopTexture = PATH_HEXAGON..LOOP_CLASSIC,
			FrameHeight = SIZE_CLASSIC,
			FrameWidth = SIZE_CLASSIC,
		},
		[STR_HEXATED] = {
			LoopTexture = PATH_HEXATED..LOOP_CLASSIC,
			FrameHeight = SIZE_CLASSIC,
			FrameWidth = SIZE_CLASSIC,
		},
		[STR_MODERN] = {
			LoopTexture = PATH_MODERN..LOOP_CLASSIC,
			FrameHeight = SIZE_CLASSIC,
			FrameWidth = SIZE_CLASSIC,
		},
		[STR_SQUARE] = {
			LoopTexture = PATH_SQUARE..LOOP_CLASSIC,
			FrameHeight = SIZE_CLASSIC,
			FrameWidth = SIZE_CLASSIC,
		},
	},
	[STR_MODERN] = {
		[STR_CIRCLE] = {
			LoopTexture = PATH_CIRCLE..LOOP_MODERN,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_HEXAGON] = {
			LoopTexture = PATH_HEXAGON..LOOP_MODERN,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_HEXATED] = {
			LoopTexture = PATH_HEXATED..LOOP_MODERN,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_MODERN] = {
			LoopTexture = PATH_MODERN..LOOP_MODERN,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_SQUARE] = {
			LoopTexture = PATH_SQUARE..LOOP_MODERN,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
	},
	[STR_MODLITE] = {
		[STR_CIRCLE] = {
			LoopTexture = PATH_CIRCLE..LOOP_MODLITE,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_HEXAGON] = {
			LoopTexture = PATH_HEXAGON..LOOP_MODLITE,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_HEXATED] = {
			LoopTexture = PATH_HEXATED..LOOP_MODLITE,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_MODERN] = {
			LoopTexture = PATH_MODERN..LOOP_MODLITE,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
		[STR_SQUARE] = {
			LoopTexture = PATH_SQUARE..LOOP_MODLITE,
			FrameHeight = SIZE_MODERN,
			FrameWidth = SIZE_MODERN,
		},
	},
}

local FlipBook_List = {
	[0] = L["None"],
	[STR_CLASSIC] = STR_CLASSIC,
	[STR_MODERN] = STR_MODERN,
	[STR_MODLITE] = "Modern Lite",
}


local function Skin_Overlay(Button, Region, Skin, Shape)
	local Paths = Overlays[Shape] or Overlays.Square

	local Ants_Texture = (Skin and Skin.Ants) or Paths.Ants
	local Glow_Texture = (Skin and Skin.Glow) or Paths.Glow

	Region.ants:SetTexture(Ants_Texture)
	Region.innerGlow:SetTexture(Glow_Texture)
	Region.innerGlowOver:SetTexture(Glow_Texture)
	Region.outerGlow:SetTexture(Glow_Texture)
	Region.outerGlowOver:SetTexture(Glow_Texture)
	Region.spark:SetTexture(Glow_Texture)

	Region._MSQ_Shape = Shape
end

local function Update_Animation(Animation, Style)
	if Style then
		Animation:SetFlipBookFrameHeight(Style.FrameHeight or 0)
		Animation:SetFlipBookFrameWidth(Style.FrameWidth or 0)
		Animation:SetFlipBookFrames(Style.Frames or 30)
		Animation:SetFlipBookRows(Style.Rows or 6)
		Animation:SetFlipBookColumns(Style.Columns or 5)

	else
		Animation:SetFlipBookFrameHeight(0)
		Animation:SetFlipBookFrameWidth(0)
		Animation:SetFlipBookFrames(30)
		Animation:SetFlipBookRows(6)
		Animation:SetFlipBookColumns(5)
	end
end

local function Update_StartAnimation(Region)
	local AnimGroup = Region and Region.ProcStartAnim
	local FlipAnim = AnimGroup and GetFlipBookAnimation(AnimGroup)

	if FlipAnim then
		if Region._No_Start or Region._Loop_Only then
			FlipAnim:SetDuration(0)
			Region.ProcStartFlipbook:Hide()

		else
			FlipAnim:SetDuration(0.7)
			Region.ProcStartFlipbook:Show()
		end
	end
end

local function Reset_FlipBooks(Region, Button, Width, Height)
	Region._Loop_Only = nil


	local Start_Group = Region.ProcStartAnim

	if Start_Group then
		local Start_Animation = GetFlipBookAnimation(Start_Group)
		local Start_Flipbook = Region.ProcStartFlipbook

		if Start_Flipbook and Start_Animation then
			Start_Flipbook:SetAtlas(BASE_START)
			Start_Flipbook:ClearAllPoints()
			Start_Flipbook:SetPoint(STR_CENTER)

			local Button_Width, Button_Height = Button._MSQ_CFG:GetFrameSize()

			if Width and Height then
				Region:SetSize(Width, Height)

				local Width = 160 * (Width / (Button_Width * 1.4))
				local Height = 160 * (Height / (Button_Height * 1.4))

				Start_Flipbook:SetSize(Width, Height)

			else
				Region:SetSize(Button_Width * 1.4, Button_Height * 1.4)

				Start_Flipbook:SetSize(160, 160)
			end

			Update_Animation(Start_Animation)
		end
	end


	local Loop_Group = Region.ProcLoop

	if Loop_Group then
		local Loop_Animation = GetFlipBookAnimation(Loop_Group)

		Region.ProcLoopFlipbook:SetAtlas(BASE_LOOP)
		Update_Animation(Loop_Animation)
	end


	local AltGlow = Region.ProcAltGlow

	if AltGlow then
		AltGlow:SetAtlas(BASE_ALTGLOW, true)
	end
end

local function Skin_FlipBooks(Region, Button, Skin, UpdateUID)
	local _mcfg = Button._MSQ_CFG
	local Reset = true
	local Width, Height

	if Skin then
		local Style = _mcfg.SpellAlertStyle
		local Style_Enabled = Style and (Style ~= 0)

		local Style_Skin = (Style_Enabled and Skin[Style]) or Skin


		Width, Height = _mcfg:GetScaleSize(Style_Skin.Width, Style_Skin.Height)

		Width = Width * 1.4
		Height = Height * 1.4

		Region:SetSize(Width, Height)


		local Shape = _mcfg.Shape
		local Shape_Style

		if Shape and Style_Enabled then
			local Style_Data = FlipBooks[Style]

			if Style_Data then
				Shape_Style = Style_Data[Shape]
			end
		end

		if Shape_Style then
			Reset = nil

			local Loop_Texture = Shape_Style.LoopTexture


			local Start_Group = Region.ProcStartAnim

			if Start_Group then
				local Start_Animation = GetFlipBookAnimation(Start_Group)
				local Start_Flipbook = Region.ProcStartFlipbook

				if Start_Flipbook and Start_Animation then
					local Start_Texture = Shape_Style.StartTexture

					if Start_Texture then
						Region._Loop_Only = nil
					else
						Start_Texture = Loop_Texture
						Region._Loop_Only = true
					end

					Start_Flipbook:SetTexture(Start_Texture)
					Start_Flipbook:ClearAllPoints()
					Start_Flipbook:SetAllPoints()

					Update_Animation(Start_Animation, Shape_Style)
				end
			end


			local Loop_Group = Region.ProcLoopAnim or Region.ProcLoop

			if Loop_Group then
				Region.ProcLoopAnim = Loop_Group

				local Loop_Animation = GetFlipBookAnimation(Loop_Group)

				Region.ProcLoopFlipbook:SetTexture(Loop_Texture)
				Update_Animation(Loop_Animation, Shape_Style)
			end


			local AltGlow = Region.ProcAltGlow

			if AltGlow then
				local Glow_Style = AltGlows[Shape] or AltGlows.Modern
				local Glow_Skin = Skin.AltGlow

				local Glow_Width = SIZE_ALTGLOW
				local Glow_Height = SIZE_ALTGLOW

				if Glow_Skin then
					Glow_Width = Glow_Skin.Width or Glow_Width
					Glow_Height = Glow_Skin.Height or Glow_Height
				end

				AltGlow:SetTexture(Glow_Style.Texture)
				AltGlow:SetTexCoord(0, 1, 0, 1)
				AltGlow:SetSize(_mcfg:GetScaleSize(Glow_Width, Glow_Height))
			end
		end
	end

	if Reset then
		Reset_FlipBooks(Region, Button, Width, Height)
	end

	if UpdateUID then
		_mcfg:UpdateUID(BASE_UID)
	end
end

local function Update_Overlay(Button, Region)
	if Region.spark then
		local _mcfg = Button._MSQ_CFG
		local Shape = _mcfg.Shape

		if Region._MSQ_Shape ~= Shape then
			local bSkin = _mcfg.Skin
			local Skin = bSkin and bSkin.SpellAlert

			Skin_Overlay(Button, Region, Skin, Shape)
		end
	end
end

local function Update_SpellActivationAlert(Button, Region)
	if not Region.ProcStartAnim then return end

	local db = Core.db.profile.SpellAlert
	local State = db.State
	local Style = db.Style

	Region._No_Start = (State == 2 and true) or nil

	local _mcfg = Button._MSQ_CFG
	local bSkin = _mcfg.Skin
	local Skin = bSkin and bSkin.SpellAlert

	local Skin_Changed = _mcfg:NeedsUpdate(BASE_UID)
	local Style_Changed = _mcfg.SpellAlertStyle ~= Style

	if Skin_Changed or Style_Changed then
		_mcfg.SpellAlertStyle = Style
		Skin_FlipBooks(Region, Button, Skin, Skin_Changed)
	end

	Update_StartAnimation(Region)

	Region.ProcLoopFlipbook:SetAlpha(0)

	if State == 0 then
		ActionButtonSpellAlertManager:HideAlert(Button)
		return
	end
end


local function Hook_ShowAlert(Frame, Button)
	if not Button._MSQ_CFG then return end

	local Region = Button.SpellActivationAlert

	if not Region then return end

	Update_SpellActivationAlert(Button, Region)
end

if ActionButtonSpellAlertManager then
	hooksecurefunc(ActionButtonSpellAlertManager, "ShowAlert", Hook_ShowAlert)
end


local function Update_SpellAlert(Button, Region)
	if not Button._MSQ_CFG then return end

	local Overlay, ProcGlow

	if Region then
		if Region.spark then
			Overlay = Region
		else
			ProcGlow = Region
		end
	else
		Overlay = Button.overlay or Button._ButtonGlow
		ProcGlow = Button.SpellActivationAlert 
	end

	if Overlay then
		Update_Overlay(Button, Overlay)
	elseif ProcGlow then
		Update_SpellActivationAlert(Button, ProcGlow)
	end
end

Core.FlipBook_List = FlipBook_List

Core.Update_SpellAlert = Update_SpellAlert


local API = Core.API

function API:AddSpellAlert(Shape, Glow, Ants)
	if type(Shape) ~= TYPE_STRING or Overlays[Shape] then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlert'. 'Shape' must be a unique string.", 2)
		end
		return

	elseif Glow and type(Glow) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlert'. 'Glow' must be a string.", 2)
		end
		return

	elseif Ants and type(Ants) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlert'. 'Ants' must be a string.", 2)
		end
		return
	end

	local Paths = {}

	Paths.Glow = Glow
	Paths.Ants = Ants

	Overlays[Shape] = Paths
end

function API:AddSpellAlertFlipBook(Style, Shape, Data)
	if type(Style) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlertFlipBook'. 'Shape' must be a unique string.", 2)
		end
		return

	elseif type(Shape) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlertFlipBook'. 'Shape' must be a unique string.", 2)
		end
		return

	elseif type(Data) ~= TYPE_TABLE then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlertFlipBook'. 'Data' must be a table.", 2)
		end
		return
	end

	local Style_Data = FlipBooks[Style] or {}

	if Style_Data[Shape] then
		if Core.Debug then
			error("Bad argument to API method 'AddSpellAlertFlipBook'. A style for this shape already exists.", 2)
		end
		return
	end

	FlipBooks[Style][Shape] = Data
	FlipBook_List[Style] = FlipBook_List[Style] or Style
end

function API:GetSpellAlert(Shape)
	if type(Shape) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'GetSpellAlert'. 'Shape' must be a string.", 2)
		end
		return
	end

	local Paths = Overlays[Shape]

	if Paths then
		return Paths.Glow, Paths.Ants
	end
end

function API:GetSpellAlertFlipBook(Style, Shape)
	if type(Style) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'GetSpellAlertFlipBook'. 'Style' must be a string.", 2)
		end
		return

	elseif type(Shape) ~= TYPE_STRING then
		if Core.Debug then
			error("Bad argument to API method 'GetSpellAlertFlipBook'. 'Shape' must be a string.", 2)
		end
		return
	end

	local Style_Data = FlipBooks[Style]
	return Style_Data and Style_Data[Shape]
end

function API:UpdateSpellAlert(Button, Region)
	if type(Button) ~= TYPE_TABLE then
		return
	elseif type(Region) ~= TYPE_TABLE then
		Region = nil
	end

	Update_SpellAlert(Button, Region)
end
