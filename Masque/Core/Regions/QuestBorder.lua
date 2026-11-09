
local _, Core = ...


local hooksecurefunc = hooksecurefunc


local SkinRoot = Core.SKIN_BASE

local GetColor, GetTexCoords, SetSkinPoint = Core.GetColor, Core.GetTexCoords, Core.SetSkinPoint


local SkinBase = SkinRoot.QuestBorder

local BASE_BLEND = SkinRoot.BlendMode 
local BASE_BORDER = SkinBase.Border 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 
local BASE_TEXTURE = SkinBase.Texture 

local HOOK_TEXTURE = "SetTexture"


local function Hook_SetTexture(Region, Texture)
	if Region._Exit_Hook or (not Region._MSQ_Skin) then
		return
	end

	Region._Exit_Hook = true

	local Skin = Region._MSQ_Skin
	local Skin_Texture = Skin.Texture

	if Texture == BASE_TEXTURE then
		Skin_Texture = Skin_Texture or Texture
		Region._MSQ_Texture = Texture

	else
		Skin_Texture = Skin.Border or BASE_BORDER
		Region._MSQ_Texture = BASE_BORDER
	end

	Region:SetTexture(Skin_Texture)
	Region._Exit_Hook = nil
end


function Core.Skin_QuestBorder(Region, Button, Skin)
	local _mcfg = Button._MSQ_CFG

	Skin = _mcfg:GetTypeSkin(Skin)

	local Texture = Region._MSQ_Texture or Region:GetTexture()

	if _mcfg.Enabled then
		Region._MSQ_Skin = Skin
		Region._MSQ_Texture = Texture

		Hook_SetTexture(Region, Texture)
	else
		Region._MSQ_Skin = nil
		Region._MSQ_Texture = nil

		Region:SetTexture(Texture)
	end

	Region:SetTexCoord(GetTexCoords(Skin.TexCoords))
	Region:SetVertexColor(GetColor(Skin.Color))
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
