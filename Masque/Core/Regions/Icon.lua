
local _, Core = ...


local error, type = error, type


local hooksecurefunc = hooksecurefunc


local SkinRoot = Core.SKIN_BASE

local GetTexCoords, SetSkinPoint = Core.GetTexCoords, Core.SetSkinPoint

local Skin_Mask = Core.Skin_Mask

local Update_Normal = Core.Update_Normal


local SkinBase = SkinRoot.Icon

local BASE_BACKPACK = SkinBase.Backpack 
local BASE_LAYER = SkinBase.DrawLayer 
local BASE_LEVEL = SkinBase.DrawLevel 
local BASE_SIZE = SkinRoot.Size 

local STR_BORDER = "BORDER"
local STR_HIDE = "Hide"
local STR_SHOW = "Show"

local TYPE_BACKPACK = "Backpack"
local TYPE_ITEM = "Item"
local TYPE_TABLE = "table"


local function SetEmpty(Button, IsEmpty, Limit)
	local _mcfg = Button._MSQ_CFG

	IsEmpty = (IsEmpty and true) or nil
	_mcfg.IsEmpty = IsEmpty

	local Shadow = _mcfg.Shadow
	local Gloss = _mcfg.Gloss

	if IsEmpty then
		if Shadow then Shadow:Hide() end
		if Gloss then Gloss:Hide() end
	else
		if Shadow then Shadow:Show() end
		if Gloss then Gloss:Show() end
	end

	if not Limit then
		Update_Normal(Button, IsEmpty)
	end
end


local Hook_Icon = {
	Action = true,
	Pet = true,
}

if (not Core.WOW_RETAIL) then
	Hook_Icon.BagSlot = true
	Hook_Icon.Item = true
end

local function Hook_Hide(Region)
	local Button = Region._MSQ_Button

	if not Button then return end

	SetEmpty(Button, true)
end

local function Hook_Show(Region)
	local Button = Region._MSQ_Button

	if not Button then return end

	SetEmpty(Button)
end


Core.SetEmpty = SetEmpty

function Core.Skin_Icon(Region, Button, Skin, Hide)
	local _mcfg = Button._MSQ_CFG

	local subType = _mcfg.SubType

	if subType == TYPE_BACKPACK then
		if Hide then
			Region:SetTexture()
		else
			Region:SetTexture(Skin.Backpack or BASE_BACKPACK)
		end
	end

	local Layer = (subType == TYPE_ITEM and STR_BORDER) or BASE_LAYER

	Region._MSQ_Button = Button

	Skin = _mcfg:GetTypeSkin(Skin)

	Region:SetTexCoord(GetTexCoords(Skin.TexCoords))
	Region:SetDrawLayer(Layer, BASE_LEVEL)

	Region:SetSize(_mcfg:GetScaleSize(Skin.Width, Skin.Height))

	local SetAllPoints = Skin.SetAllPoints

	if not SetAllPoints then
		local Width = Skin.Width or BASE_SIZE
		local Height = Skin.Height or BASE_SIZE

		Region:SetSize(_mcfg:GetScaleSize(Width, Height))
	end

	SetSkinPoint(Region, Button, Skin, SetAllPoints)

	Skin_Mask(Button, Skin, Region)

	if not _mcfg.Enabled then
		Region._MSQ_Button = nil
	end

	if _mcfg.isEmptyType then
		local IsEmpty = (not Region:IsShown()) or (Region:GetAlpha() == 0)

		SetEmpty(Button, IsEmpty)

		if Hook_Icon[subType] and (not Region._MSQ_Hooked) then
			hooksecurefunc(Region, STR_HIDE, Hook_Hide)
			hooksecurefunc(Region, STR_SHOW, Hook_Show)

			Region._MSQ_Hooked = true
		end
	end
end


function Core.API:SetEmpty(Button, IsEmpty)
	if type(Button) ~= TYPE_TABLE then
		if Core.Debug then
			error("Bad argument to API method 'SetEmpty'. 'Button' must be a button object.", 2)
		end
		return
	end

	SetEmpty(Button, IsEmpty)
end
