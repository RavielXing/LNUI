
local _, Core = ...


local type = type


local hooksecurefunc = hooksecurefunc


local SkinRoot = Core.SKIN_BASE

local GetColor, SetSkinPoint = Core.GetColor, Core.SetSkinPoint


local WOW_1201 = Core.WOW_VERSION > 120000

local SkinBase = SkinRoot.Cooldown

local BASE_COLOR = SkinBase.Color 
local BASE_COLOR_LOC = SkinBase.LoC.Color 
local BASE_EDGE = SkinBase.Edge 
local BASE_EDGE_LOC = SkinBase.LoC.Edge 
local BASE_PULSE = SkinBase.Pulse 
local BASE_SIZE = SkinRoot.Size 
local BASE_SWIPE = SkinBase.Swipe 
local BASE_SWIPE_CIRCLE = SkinBase.SwipeCircle 

local HOOK_EDGE = "SetEdgeTexture"
local HOOK_SWIPE = "SetSwipeColor"
local STR_CIRCLE = "Circle"

local TYPE_TABLE = "table"

local LOC_TEXTURE ={
	["Interface\\Cooldown\\UI-HUD-ActionBar-SecondaryCooldown"] = true,
	["Interface\\Cooldown\\edge"] = true,
}


local function Hook_SetSwipeColor(Region, r, g, b)
	local Color = Region._MSQ_Color

	if Region._Swipe_Hook or (not Color) then
		return
	end

	Region._Swipe_Hook = true

	if r == 0.17 and g == 0 and b == 0 then
		Region:SetSwipeColor(GetColor(BASE_COLOR_LOC))

	else
		Region:SetSwipeColor(GetColor(Color))
	end

	Region._Swipe_Hook = nil
end

local function Hook_SetEdgeTexture(Region, Texture)
	if Region._Edge_Hook or (not Region._MSQ_Edge) then
		return
	end

	Region._Edge_Hook = true

	if (Texture and LOC_TEXTURE[Texture]) then
		Region:SetEdgeTexture(BASE_EDGE_LOC)

	else
		Region:SetEdgeTexture(Region._MSQ_Edge or BASE_EDGE)
	end

	Region._Edge_Hook = nil
end


local function Skin_Cooldown(Region, Button, Skin, Color, Pulse, IsLoC)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	local Enabled = _mcfg.Enabled
	local IsRound = (_mcfg.Shape == STR_CIRCLE) or Skin.IsRound
	local Swipe = (IsRound and BASE_SWIPE_CIRCLE) or BASE_SWIPE

	if IsLoC then
		Region:SetEdgeTexture(BASE_EDGE_LOC)

		if Enabled then
			Region:SetSwipeColor(0.2, 0, 0, 0.8)
			Region:SetSwipeTexture(Swipe)
		else
			Region:SetSwipeTexture("", 0.2, 0, 0, 0.8)
		end

	else
		local DrawSwipe = Region:GetDrawSwipe()

		if Region:GetDrawEdge() then
			local Edge = Skin.EdgeTexture or BASE_EDGE

			if not DrawSwipe then
				Region:SetEdgeTexture(Edge)

			else
				if Enabled then
					Region._MSQ_Edge = Edge

					Hook_SetEdgeTexture(Region, Edge)

					if (not WOW_1201) and (not Region._MSQ_Edge_Hooked) then
						hooksecurefunc(Region, HOOK_EDGE, Hook_SetEdgeTexture)

						Region._MSQ_Edge_Hooked = true
					end
				else
					Region._MSQ_Edge = nil

					Region:SetEdgeTexture(BASE_EDGE)
				end
			end
		end

		if DrawSwipe then
			if Enabled then
				Swipe = Skin.Texture or Swipe
				Color = Color or Skin.Color or BASE_COLOR

				Region._MSQ_Color = Color

				Region:SetSwipeTexture(Swipe)
				Hook_SetSwipeColor(Region)

				if (not WOW_1201) and (not Region._MSQ_Swipe_Hooked) then
					hooksecurefunc(Region, HOOK_SWIPE, Hook_SetSwipeColor)

					Region._MSQ_Swipe_Hooked = true
				end

			else
				Region._MSQ_Color = nil

				Region:SetSwipeTexture("", 0, 0, 0, 0.8)
			end
		end
	end

	Region:SetBlingTexture(Skin.PulseTexture or BASE_PULSE)
	Region:SetDrawBling(Pulse)
	Region:SetUseCircularEdge(IsRound)

	local SetAllPoints = Skin.SetAllPoints

	if not SetAllPoints then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)
end

local function Update_ChargeCooldown(Button)
	local Region = Button.chargeCooldown

	if not Region then return end

	local _mcfg = Button._MSQ_CFG
	local Skin = _mcfg and _mcfg.Skin_ChargeCooldown

	if not Skin then return end

	Skin_Cooldown(Region, Button, Skin)

	if not _mcfg.Enabled then
		_mcfg.Skin_ChargeCooldown = nil
	end
end

if StartChargeCooldown then
	hooksecurefunc("StartChargeCooldown", Update_ChargeCooldown)
end


function Core.SetColor_Cooldown(Region, Button, Skin, Color)
	if Region then
		local _mcfg = Button._MSQ_CFG

		if _mcfg.Enabled then
			Skin = _mcfg:GetTypeSkin(Skin)
			Region._MSQ_Color = Color or Skin.Color or BASE_COLOR

			Hook_SetSwipeColor(Region)
		end
	end
end

function Core.SetPulse(Button, Pulse)
	local _mcfg = Button._MSQ_CFG
	local Regions = _mcfg and _mcfg.Regions

	local Cooldown = Regions and Regions.Cooldown

	if Cooldown then
		Cooldown:SetDrawBling(Pulse)
	end
end

Core.Skin_Cooldown = Skin_Cooldown


local API = Core.API

function API:UpdateChargeCooldown(Button)
	if type(Button) ~= TYPE_TABLE then
		return
	end

	Update_ChargeCooldown(Button)
end

API.UpdateCharge = API.UpdateChargeCooldown
