
local _, Core = ...


local hooksecurefunc = hooksecurefunc


local SkinRoot = Core.SKIN_BASE

local GetTexCoords, SetSkinPoint = Core.GetTexCoords, Core.SetSkinPoint


local SkinBase = SkinRoot.IconBorder

local BASE_BLEND = SkinRoot.BlendMode 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 
local BASE_RELIC = SkinBase.RelicTexture 
local BASE_TEXTURE = SkinBase.Texture 

local HOOK_TEXTURE = "SetTexture"


local function Hook_SetTexture(Region, Texture)
	local Skin = Region._MSQ_Skin

	if Region._Exit_Hook or (not Skin) then
		return
	end

	Region._Exit_Hook = true

	local Skin_Texture = Skin.Texture

	if Texture == BASE_RELIC then
		Skin_Texture = Skin.RelicTexture or Skin_Texture or Texture
		Region._MSQ_Texture = Texture

	else
		Skin_Texture = Skin_Texture or BASE_TEXTURE
		Region._MSQ_Texture = BASE_TEXTURE
	end

	Region:SetTexture(Skin_Texture)
	Region._Exit_Hook = nil
end


function Core.Skin_IconBorder(Region, Button, Skin)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	local Texture = Region._MSQ_Texture or Region:GetTexture()

	if (Texture ~= BASE_TEXTURE) and (Texture ~= BASE_RELIC) then
		Texture = BASE_TEXTURE
	end

	Region._MSQ_Texture = Texture

	if _mcfg.Enabled then
		Region._MSQ_Skin = Skin
		Hook_SetTexture(Region, Texture)

	else
		Region._MSQ_Skin = nil
		Region:SetTexture(Texture)
	end

	Region:SetTexCoord(GetTexCoords(Skin.TexCoords))
	Region:SetBlendMode(Skin.BlendMode or BASE_BLEND)
	Region:SetDrawLayer(Skin.DrawLayer or BASE_LAYER, Skin.DrawLevel or BASE_LEVEL)

	local SetAllPoints = Skin.SetAllPoints

	if not SetAllPoints then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)

	if not Region._MSQ_Hooked then
		hooksecurefunc(Region, HOOK_TEXTURE, Hook_SetTexture)
		Region._MSQ_Hooked = true
	end
end
