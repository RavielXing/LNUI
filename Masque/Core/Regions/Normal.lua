
local _, Core = ...


local error, type = error, type


local hooksecurefunc, random = hooksecurefunc, random


local SkinRoot = Core.SKIN_BASE

local GetColor, GetTexCoords, SetSkinPoint = Core.GetColor, Core.GetTexCoords, Core.SetSkinPoint


local SkinBase = SkinRoot.Normal

local BASE_BLEND = SkinRoot.BlendMode 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 
local BASE_TEXTURE = SkinBase.Texture 

local STR_SETATLAS = "SetNormalAtlas"
local STR_SETTEXTURE = "SetNormalTexture"

local TYPE_TABLE = "table"


local function Update_Normal(Button, IsEmpty)
	local _mcfg = Button._MSQ_CFG
	IsEmpty = IsEmpty or _mcfg.IsEmpty

	local Region = _mcfg.Normal
	local Skin = _mcfg.Skin_Normal

	if Region and (Skin and not Skin.Hide) then
		local Atlas = Skin.Atlas
		local Texture = _mcfg.Normal_Random or Skin.Texture
		local Color = _mcfg.Color_Normal
		local Coords

		local UseEmpty = _mcfg.isEmptyType and IsEmpty

		Color = (UseEmpty and Skin.EmptyColor) or Color

		if Atlas then
			Atlas = (UseEmpty and Skin.EmptyAtlas) or Atlas
			Region:SetAtlas(Atlas, Skin.UseAtlasSize)

		elseif Texture then
			Texture = (UseEmpty and Skin.EmptyTexture) or Texture
			Coords = (UseEmpty and Skin.EmptyCoords) or Skin.TexCoords
			Region:SetTexture(Texture)

		else
			Region:SetTexture(BASE_TEXTURE)
		end

		Region:SetTexCoord(GetTexCoords(Coords))
		Region:SetVertexColor(GetColor(Color))
	end
end


local function Hook_SetNormal(Button, Texture)
	local _mcfg = Button._MSQ_CFG
	local Skin = _mcfg and _mcfg.Skin_Normal

	if not Skin then return end

	local Normal = Button:GetNormalTexture()
	local Region = _mcfg and _mcfg.Normal

	if Normal and (Normal ~= Region) then
		Normal:SetTexture()
		Normal:Hide()
	end

	if Skin.Hide then
		Region:SetTexture()
		Region:Hide()
	end

	Update_Normal(Button)
end


function Core.SetColor_Normal(Region, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG

	Region = Region or _mcfg.Normal

	if Region then
		Skin = _mcfg:GetTypeSkin(Skin)
		_mcfg.Color_Normal = Color or Skin.Color

		Update_Normal(Button)
	end
end

function Core.Skin_Normal(Region, Button, Skin, Color)
	local _mcfg = Button._MSQ_CFG
	local IsButton = Button.GetNormalTexture

	local New_Normal = _mcfg.Normal_Custom
	local Old_Normal = IsButton and Button:GetNormalTexture()

	if (Region and Old_Normal) and (Region ~= Old_Normal) then
		Old_Normal:SetTexture()
		Old_Normal:Hide()

	else
		Region = Region or Old_Normal
	end

	Skin = _mcfg:GetTypeSkin(Skin)

	if Skin.UseStates then
		if New_Normal then
			New_Normal:SetTexture()
			New_Normal:Hide()
		end

		if not Region then return end

	else
		if Region then
			Region:SetAlpha(0)
			Region:SetTexture()
			Region:Hide()
		end

		Region = New_Normal or Button:CreateTexture()
		_mcfg.Normal_Custom = Region
	end

	_mcfg.Normal = Region
	_mcfg.Skin_Normal = Skin
	_mcfg.Color_Normal = Color or Skin.Color

	if Skin.Hide then
		if Region then
			Region:SetTexture()
			Region:Hide()
		end
		return
	end

	local Texture_List = Skin.Textures
	local Random_Texture

	if (type(Texture_List) == TYPE_TABLE) and (#Texture_List > 0) then
		local i = random(1, #Texture_List)
		Random_Texture = Texture_List[i]
	end

	_mcfg.Normal_Random = Random_Texture

	Region:SetAlpha(1)

	Update_Normal(Button)

	if not _mcfg.Enabled then
		_mcfg.Normal = nil
		_mcfg.Skin_Normal = nil
		_mcfg.Color_Normal = nil
		_mcfg.Normal_Random = nil
	end

	Region:SetBlendMode(Skin.BlendMode or BASE_BLEND)
	Region:SetDrawLayer(Skin.DrawLayer or BASE_LAYER, Skin.DrawLevel or BASE_LEVEL)

	local SetAllPoints = Skin.SetAllPoints

	if (not SetAllPoints) and (not Skin.UseAtlasSize) then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)

	Region:Show()

	if IsButton and _mcfg.isEmptyType and (not _mcfg.Normal_Hook) then
		hooksecurefunc(Button, STR_SETATLAS, Hook_SetNormal)
		hooksecurefunc(Button, STR_SETTEXTURE, Hook_SetNormal)

		_mcfg.Normal_Hook = true
	end
end

Core.Update_Normal = Update_Normal


function Core.API:GetNormal(Button)
	if type(Button) ~= TYPE_TABLE then
		if Core.Debug then
			error("Bad argument to API method 'GetNormal'. 'Button' must be a button object.", 2)
		end
		return
	end

	local _mcfg = Button._MSQ_CFG
	return (_mcfg and _mcfg.Normal) or Button:GetNormalTexture()
end
