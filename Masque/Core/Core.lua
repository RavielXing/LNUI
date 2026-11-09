
local _, Core = ...


local type, string_find = type, string.find


local HasSecrets = Core.HasSecrets

local SkinBase = Core.SKIN_BASE

local isBaseType, isCustomType = Core.isBaseType, Core.isCustomType
local isEmptyType, isRegisteredType = Core.isEmptyType, Core.TypeConfig
local isActionType, isAuraType, isItemType = Core.isActionType, Core.isAuraType, Core.isItemType


local BASE_SCALE = SkinBase.Scale
local BASE_SIZE = SkinBase.Size

local STR_ACTION = "Action"
local STR_PET = "Pet"
local STR_POSSESS = "Possess"
local STR_STANCE = "Stance"

local STR_AURA = "Aura"
local STR_DEADLYDEBUFF = "DeadlyDebuff"
local STR_DEBUFF = "Debuff"
local STR_ENCHANT = "Enchant"
local STR_TEMPENCHANT = "TempEnchant"

local STR_BACKPACK = "Backpack"
local STR_BAGSLOT = "BagSlot"
local STR_CHARACTERBAG = "CharacterBag"
local STR_ITEM = "Item"
local STR_KEYRING = "KeyRing"
local STR_REAGENTBAG = "ReagentBag"

local STR_BORDER = "Border"
local STR_DEFAULT = "Default"

local TYPE_SPECIAL = {
	[STR_KEYRING] = true,
	[STR_REAGENTBAG] = true,
}


local function ForceUpdate(self)
	self._uID = (self._uID or 0) + 1

	if not self.ForceFrameSize then
		self:UpdateFrameSize()
	end
end

local function NeedsUpdate(self, UID, Unset)
	if Unset then
		return self[UID] ~= -1
	else
		return self[UID] ~= self._uID
	end
end

local function UpdateUID(self, UID, Unset)
	if UID then
		if Unset then
			self[UID] = -1
		else
			self[UID] = self._uID
		end
	end
end


local function GetScale(self)
	return self.xScale or BASE_SCALE, self.yScale or BASE_SCALE
end

local function UpdateScale(self, Button, Scale)
	Scale = Scale or BASE_SCALE

	local ScaleSize = BASE_SIZE / Scale
	local Width, Height = self:GetFrameSize()

	self.xScale = (Width or ScaleSize) / ScaleSize
	self.yScale = (Height or ScaleSize) / ScaleSize

	self.Scale = Scale
	self.ScaleSize = ScaleSize
end


local function GetFrameSize(self)
	return self.FrameWidth, self.FrameHeight
end

local function GetScaleSize(self, Width, Height)
	local ScaleSize = self.ScaleSize

	local w = (Width or ScaleSize) * self.xScale
	local h = (Height or ScaleSize) * self.yScale

	return w, h
end

local function SetFrameSize(self, Width, Height, Mutable)
	self.FrameWidth = Width
	self.FrameHeight = Height

	self.ForceFrameSize = (not Mutable) or nil
end

local function UpdateFrameSize(self)
	local Width, Height = self.Frame:GetSize()

	if HasSecrets(Width, Height) then
		self.HasSecrets = true
		return
	end

	self.FrameWidth = Width
	self.FrameHeight = Height
end


local function GetTypeSkin(self, Skin)
	local subType = self.SubType

	if self.isAuraType then
		return Skin[subType] or Skin.Aura or Skin
	end

	if self.isItemType then
		if TYPE_SPECIAL[subType] then
			return Skin[subType] or Skin.BagSlot or Skin.Item or Skin

		else
			return Skin[subType] or Skin.Item or Skin
		end

	end

	return Skin[subType] or Skin
end


local function GetBaseType(self, SetType)
	local baseType = self.BaseType

	if baseType then return baseType end

	if SetType then
		if isBaseType[SetType] then
			self.BaseType = SetType
			self["is"..SetType.."Type"] = true

			return SetType
		end

		if isCustomType[SetType] then
			baseType = STR_DEFAULT
			self.isCustomType = true

			if isActionType[SetType] then
				baseType = STR_ACTION

			elseif isAuraType[SetType] then
				baseType = STR_AURA

			elseif isItemType[SetType] then
				baseType = STR_ITEM
			end

			self.BaseType = baseType
			self["is"..baseType.."Type"] = true

			return baseType
		end
	end

	local frame = self.Frame
	local frameType = self.FrameType

	baseType = STR_DEFAULT

	if frameType == "CheckButton" then
		if frame.HotKey then
			baseType = STR_ACTION

		elseif frame.IconBorder then
			baseType = STR_ITEM
		end

	elseif frameType == "Button" then
		if frame.IconBorder then
			baseType = STR_ITEM

		elseif frame.Duration then
			baseType = STR_AURA
		end
	end

	self.BaseType = baseType
	self.isEmptyType = isEmptyType[baseType]
	self["is"..baseType.."Type"] = true

	return baseType
end

local function GetSubType(self, SetType)
	local subType = self.SubType

	if subType then return subType end

	if SetType and isRegisteredType[SetType] then
		self.SubType = SetType

		return SetType
	end

	local baseType = self.BaseType
	local frame = self.Frame

	if baseType == STR_ACTION then
		subType = baseType

		local name = frame.GetName and frame:GetName()

		if name then
			if string_find(name, STR_PET, 1, true) then
				subType = STR_PET
			elseif string_find(name, STR_STANCE, 1, true) then
				subType = STR_STANCE
			elseif string_find(name, STR_POSSESS, 1, true) then
				subType = STR_POSSESS
			end
		end

		self.SubType = subType
		return subType
	end

	if baseType == STR_ITEM then
		subType = baseType

		local name = frame.GetName and frame:GetName()

		if name then
			if string_find(name, STR_BACKPACK, 1, true) then
				subType = STR_BACKPACK
			elseif string_find(name, STR_CHARACTERBAG, 1, true) then
				subType = STR_BAGSLOT
			elseif string_find(name, STR_REAGENTBAG, 1, true) then
				subType = STR_REAGENTBAG
			elseif string_find(name, STR_KEYRING, 1, true) then
				subType = STR_KEYRING
			end
		end

		self.SubType = subType
		return subType
	end

	if baseType == STR_AURA then
		subType = baseType

		local auraType = frame.auraType

		if auraType == STR_DEADLYDEBUFF then
			subType = STR_DEBUFF
		elseif auraType == STR_TEMPENCHANT then
			subType = STR_ENCHANT
		end

		self.SubType = subType
		return subType
	end

	subType = subType or baseType or STR_DEFAULT
	self.SubType = subType

	return subType
end

local function GetConfigTypes(self, SetType)
	SetType = (type(SetType) == "string") and SetType or nil
	return self:GetBaseType(SetType), self:GetSubType(SetType)
end


function Core.GetMasqueConfig(Button)
	local _mcfg = Button._MSQ_CFG

	if not _mcfg then
		_mcfg = {
			_uID = 0,
			Frame = Button,
			FrameWidth = BASE_SIZE,
			FrameHeight = BASE_SIZE,

			ForceUpdate = ForceUpdate,
			NeedsUpdate = NeedsUpdate,
			UpdateUID = UpdateUID,

			GetScale = GetScale,
			UpdateScale = UpdateScale,

			GetFrameSize = GetFrameSize,
			GetScaleSize = GetScaleSize,
			SetFrameSize = SetFrameSize,
			UpdateFrameSize = UpdateFrameSize,

			GetTypeSkin = GetTypeSkin,

			GetBaseType = GetBaseType,
			GetSubType = GetSubType,
			GetConfigTypes = GetConfigTypes,
		}

		Button._MSQ_CFG = _mcfg
	end

	return _mcfg
end
