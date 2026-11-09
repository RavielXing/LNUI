
local _, Core = ...


local error, type = error, type


local SkinRoot = Core.SKIN_BASE

local GetColor, GetTexCoords, SetSkinPoint = Core.GetColor, Core.GetTexCoords, Core.SetSkinPoint


local SkinBase = SkinRoot.Shadow

local BASE_BLEND = SkinRoot.BlendMode 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 

local TYPE_TABLE = "table"


local function Add_Shadow(Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG
	local Region = _mcfg.Shadow

	if not Region then
		Region = Button:CreateTexture()
		_mcfg.Shadow = Region
	end

	Region:SetTexture(Skin.Texture)
	Region:SetTexCoord(GetTexCoords(Skin.TexCoords))
	Region:SetBlendMode(Skin.BlendMode or BASE_BLEND)
	Region:SetVertexColor(GetColor(Color or Skin.Color))
	Region:SetDrawLayer(Skin.DrawLayer or BASE_LAYER, Skin.DrawLevel or BASE_LEVEL)

	local SetAllPoints = Skin.SetAllPoints

	if not SetAllPoints then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)

	if _mcfg.IsEmpty then
		Region:Hide()
	else
		Region:Show()
	end
end

local function Remove_Shadow(Button)
	local _mcfg = Button._MSQ_CFG
	local Region = _mcfg.Shadow

	if not Region then return end

	Region:SetTexture()
	Region:Hide()
end


function Core.SetColor_Shadow(Region, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG

	Region = Region or _mcfg.Shadow

	if Region then
		Skin = _mcfg:GetTypeSkin(Skin)
		Region:SetVertexColor(GetColor(Color or Skin.Color))
	end
end

function Core.Skin_Shadow(Enabled, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	if Enabled and (not Skin.Hide) and Skin.Texture then
		Add_Shadow(Button, Skin, Color)
	else
		Remove_Shadow(Button)
	end
end


function Core.API:GetShadow(Button)
	if type(Button) ~= TYPE_TABLE then
		if Core.Debug then
			error("Bad argument to API method 'GetShadow'. 'Button' must be a button object.", 2)
		end
		return
	end

	local _mcfg = Button._MSQ_CFG
	return _mcfg and _mcfg.Shadow
end
