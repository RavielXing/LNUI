
local _, Core = ...


local error, rawget, setmetatable = error, rawget, setmetatable
local table_insert, table_sort, type = table.insert, table.sort, type


local Hidden = Core._Hidden

local Layers = Core.TypeConfig.Default


local STR_SQUARE = "Square"

local AddedSkins, CoreSkins = {}, {}
local Skins, SkinList, SkinOrder = {}, {}, {}

local Prototype

local UniqueKeys = {
	API_VERSION = true,
	Author = true,
	Description = true,
	Version = true,
}


local function GetShape(Shape)
	if type(Shape) ~= "string" then
		Shape = STR_SQUARE
	end
	return Shape
end

local function SortSkins()
	table_sort(AddedSkins)

	local c = #CoreSkins

	for k, v in ipairs(AddedSkins) do
		SkinOrder[k + c] = v
	end
end

local function UpdateSubSkins(Skin)
	local frame = Skin.AutoCast_Frame

	if type(frame) == "table" then
		frame.Classic = frame.Classic or Skin.AutoCastShine or Skin.Shine or Skin.AutoCast
	end

	local corners = Skin.AutoCast_Corners

	if type(corners) == "table" then
		corners.Classic = corners.Classic or Skin.AutoCastable
	end

	local border = Skin.Border

	if type(border) ~= "table" then border = nil end

	local debuff = border and border.Debuff
	local enchant = border and border.Enchant
	local item = border and border.Item

	Skin.DebuffBorder = Skin.DebuffBorder or debuff or border
	Skin.EnchantBorder = Skin.EnchantBorder or enchant or border
	Skin.IconBorder = Skin.IconBorder or item or border

	Skin.ChargeCooldown = Skin.ChargeCooldown or Skin.Cooldown
	Skin.CooldownLoC = Skin.CooldownLoC or Skin.Cooldown
end

local function AddSkin(SkinID, SkinData, IsCore, IsBase)
	UpdateSubSkins(SkinData)

	SkinData.SkinID = SkinID

	if not IsBase then

		local Template = SkinData.Template

		if Template then
			setmetatable(SkinData, {__index = Skins[Template]})

		else
			for Key in pairs(UniqueKeys) do
				if SkinData[Key] == nil then
					SkinData[Key] = false
				end
			end

			if not Prototype then
				Prototype = {__index = Core.DEFAULT_SKIN}
			end

			setmetatable(SkinData, Prototype)
		end

		SkinData.Shape = GetShape(SkinData.Shape)
		SkinData.API_VERSION = (SkinData.API_VERSION or SkinData.Masque_Version) or false


		for Layer, Info in pairs(Layers) do
			local Skin = rawget(SkinData, Layer)
			local sType = type(Skin)

			if sType == "string" then
				SkinData[Layer] = SkinData[Skin]

			elseif Info.Hide then
				SkinData[Layer] = Hidden

			elseif (sType == "table") then
				if Skin.Hide then
					SkinData[Layer] = (Info.CanHide and Hidden) or nil
				end

			elseif Skin ~= nil then
				SkinData[Layer] = nil
			end
		end
	end

	Skins[SkinID] = SkinData


	if not SkinData.Disable then
		if IsCore then
			table_insert(CoreSkins, SkinID)
			table_insert(SkinOrder, SkinID)
		else
			table_insert(AddedSkins, SkinID)
			SortSkins()
		end

		SkinList[SkinID] = SkinID
	end
end


Core.AddSkin = AddSkin
Core.Skins = Skins
Core.SkinList = SkinList
Core.SkinOrder = SkinOrder


local API = Core.API

function API:AddSkin(SkinID, SkinData)
	local Debug = Core.Debug

	if type(SkinID) ~= "string" then
		if Debug then
			error("Bad argument to API method 'AddSkin'. 'SkinID' must be a string.", 2)
		end
		return
	end

	if Skins[SkinID] then return end

	if type(SkinData) ~= "table" then
		if Debug then
			error("Bad argument to API method 'AddSkin'. 'SkinData' must be a table.", 2)
		end
		return
	end

	local Template = SkinData.Template

	if Template then
		if type(Template) ~= "string" then
			if Debug then
				error(("Invalid template reference by skin '%s'. 'Template' must be a string."):format(SkinID), 2)
			end
			return
		end

		local Parent = Skins[Template]

		if type(Parent) ~= "table"  then
			if Debug then
				error(("Invalid template reference by skin '%s'. Template '%s' does not exist or is not a table."):format(SkinID, Template), 2)
			end
			return
		end
	end

	AddSkin(SkinID, SkinData)
end

function API:GetDefaultSkin()
	return Core.DEFAULT_SKIN_ID, Core.DEFAULT_SKIN
end

function API:GetSkin(SkinID)
	return SkinID and Skins[SkinID]
end

function API:GetSkins()
	return Skins
end
