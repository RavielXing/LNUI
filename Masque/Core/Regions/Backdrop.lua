
local _, Core = ...


local error, type = error, type


local SkinRoot = Core.SKIN_BASE

local GetColor, GetTexCoords, SetSkinPoint = Core.GetColor, Core.GetTexCoords, Core.SetSkinPoint

local Skin_Mask = Core.Skin_Mask


local SkinBase = SkinRoot.Backdrop

local BASE_BLEND = SkinRoot.BlendMode 
local BASE_COLOR = SkinBase.Color 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 
local BASE_TEXTURE = SkinBase.Texture 
local BASE_TEXTURES = SkinBase.Textures 


local function Add_Backdrop(Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG
	local Region = _mcfg.Backdrop

	if not Region then
		Region = Button:CreateTexture()
		_mcfg.Backdrop = Region
	end

	Color = Color or Skin.Color

	local Skin_Atlas = Skin.Atlas
	local UseSize = Skin.UseAtlasSize

	if Skin.UseColor then
		Region:SetTexture()
		Region:SetVertexColor(1, 1, 1, 1)
		Region:SetColorTexture(GetColor(Color or BASE_COLOR))

	else
		local Coords

		if Skin_Atlas then
			Region:SetAtlas(Skin_Atlas, UseSize)
		else
			local Texture = Skin.Texture

			if not Texture then
				local subType = _mcfg.SubType

				Texture = BASE_TEXTURES[subType] or BASE_TEXTURE
			end

			Coords = Skin.TexCoords
			Region:SetTexture(Texture)
		end

		Region:SetTexCoord(GetTexCoords(Coords))
		Region:SetVertexColor(GetColor(Color))
	end

	Region:SetBlendMode(Skin.BlendMode or BASE_BLEND)
	Region:SetDrawLayer(Skin.DrawLayer or BASE_LAYER, Skin.DrawLevel or BASE_LEVEL)

	local SetAllPoints = Skin.SetAllPoints

	if (not SetAllPoints) and (not UseSize) then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)
	Region:Show()

	Skin_Mask(Button, Skin, Region)
end

local function Remove_Backdrop(Button)
	local _mcfg = Button._MSQ_CFG
	local Region = _mcfg.Backdrop

	if not Region then return end

	Region:SetTexture()
	Region:Hide()
end


function Core.SetColor_Backdrop(Region, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG
	Region = Region or _mcfg.Backdrop

	if Region then
		Skin = _mcfg:GetTypeSkin(Skin)
		Color = Color or Skin.Color

		if Skin.UseColor then
			Region:SetColorTexture(GetColor(Color or BASE_COLOR))
		else
			Region:SetVertexColor(GetColor(Color))
		end
	end
end

function Core.Skin_Backdrop(Enabled, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	if Enabled and (not Skin.Hide) then
		Add_Backdrop(Button, Skin, Color)
	else
		Remove_Backdrop(Button)
	end
end


function Core.API:GetBackdrop(Button)
	if type(Button) ~= "table" then
		if Core.Debug then
			error("Bad argument to API method 'GetBackdrop'. 'Button' must be a button object.", 2)
		end
		return
	end

	local _mcfg = Button._MSQ_CFG
	return _mcfg and _mcfg.Backdrop
end
