
local _, Core = ...


local hooksecurefunc = hooksecurefunc


local SkinBase = Core.SKIN_BASE.NewItem

local GetColor, GetTexCoords, SetSkinPoint = Core.GetColor, Core.GetTexCoords, Core.SetSkinPoint


local BASE_ATLAS = SkinBase.Atlas 
local BASE_BLEND = SkinBase.BlendMode 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinBase.Size 
local BASE_USESIZE = SkinBase.UseAtlasSize 

local Atlas_Colors = {
	["bags-glow-white"] = {1, 1, 1, 1},
	["bags-glow-green"] = {0.12, 1, 0, 1},
	["bags-glow-blue"] = {0, 0.44, 0.87, 1},
	["bags-glow-purple"] = {0.64, 0.21, 0.93, 1},
	["bags-glow-orange"] = {1, 0.5, 0, 1},
	["bags-glow-artifact"] = {0.9, 0.8, 0.5, 1},
	["bags-glow-heirloom"] = {0, 0.8, 1, 1},
}


local function Hook_SetAtlas(Region, Atlas, UseAtlasSize)
	if Region._Exit_Hook or (not Region._MSQ_Skin) then
		return
	end

	Atlas = Atlas or BASE_ATLAS
	Region._MSQ_Atlas = Atlas

	local Skin = Region._MSQ_Skin

	local Skin_Atlas = Skin.Atlas
	local Skin_Texture = Skin.Texture
	local Skin_Coords

	if Skin_Atlas then
		Region._Exit_Hook = true
		Region:SetAtlas(Skin_Atlas, Skin.UseAtlasSize)
		Region._Exit_Hook = nil

	elseif Skin_Texture then
		Skin_Coords = Skin.TexCoords
		Region:SetTexture(Skin_Texture)
	end

	Region:SetTexCoord(GetTexCoords(Skin_Coords))
	Region:SetVertexColor(GetColor(Atlas_Colors[Atlas]))
end


function Core.Skin_NewItem(Region, Button, Skin)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	local Region_Atlas = Region._MSQ_Atlas or Region:GetAtlas() or BASE_ATLAS

	Region._MSQ_Atlas = Region_Atlas
	Region._MSQ_Skin = Skin

	local Skin_Atlas = Skin.Atlas
	local UseSize = Skin.UseAtlasSize

	local Skin_Texture = Skin.Texture
	local Skin_Coords

	if Skin_Atlas then
		Hook_SetAtlas(Region, Region_Atlas)

	elseif Skin_Texture then
		Skin_Coords = Skin.TexCoords

		Region:SetTexture(Skin_Texture)
		Region:SetVertexColor(GetColor(Atlas_Colors[Region_Atlas]))

	else
		Region._MSQ_Skin = nil
		UseSize = BASE_USESIZE

		Region:SetAtlas(Region_Atlas, UseSize)
		Region:SetVertexColor(1, 1, 1, 1)
	end

	Region:SetTexCoord(GetTexCoords(Skin_Coords))
	Region:SetBlendMode(Skin.BlendMode or BASE_BLEND)
	Region:SetDrawLayer(Skin.DrawLayer or BASE_LAYER, Skin.DrawLevel or BASE_LEVEL)

	local SetAllPoints = Skin.SetAllPoints

	if (not SetAllPoints) and (not UseSize) then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)

	if not Region._MSQ_Hooked then
		hooksecurefunc(Region, "SetAtlas", Hook_SetAtlas)
		Region._MSQ_Hooked = true
	end
end
