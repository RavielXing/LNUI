
local _, Core = ...


local _G, ipairs, type = _G, ipairs, type


local SkinRoot = Core.SKIN_BASE


local BASE_POINT = SkinRoot.Point
local BASE_RELPOINT = SkinRoot.RelPoint
local BASE_OFFSETX = SkinRoot.OffsetX
local BASE_OFFSETY = SkinRoot.OffsetY

local STR_ANIMKEY = "FlipAnim"

local isValidFrame = {
	Button = true,
	CheckButton = true,
	Frame = true,
}


function Core.GetFlipBookAnimation(AnimGroup)
	local FlipAnim = AnimGroup.FlipAnim

	if FlipAnim then return FlipAnim end

	for _, Animation in ipairs({AnimGroup:GetAnimations()}) do
		if Animation and (Animation:GetObjectType() == "FlipBook") then
			Animation:SetParentKey(STR_ANIMKEY)
			return Animation
		end
	end
end


function Core.GetColor(Color, Alpha)
	if type(Color) == "table" then
		return Color[1] or 1, Color[2] or 1, Color[3] or 1, Alpha or Color[4] or 1
	else
		return 1, 1, 1, Alpha or 1
	end
end


function Core.GetFrameType(Frame)
	if type(Frame) == "table" and Frame.GetObjectType then
		local frameType = Frame:GetObjectType()

		if isValidFrame[frameType] then
			return frameType
		end
	end
end


function Core.SetSkinPoint(Region, Button, Skin, SetAllPoints, Anchor, Default)
	local Skin_Anchor = Skin and Skin.Anchor

	Anchor = Anchor or Button

	if Skin_Anchor then
		local _mcfg = Button._MSQ_CFG
		local Regions = _mcfg and _mcfg.Regions

		if type(Regions) == "table" then
			Anchor = Regions[Skin_Anchor] or Anchor
		end
	end

	Region:ClearAllPoints()

	if SetAllPoints then
		Region:SetAllPoints(Anchor)
		return
	end

	local Point, RelPoint = BASE_POINT, BASE_RELPOINT
	local OffsetX, OffsetY = BASE_OFFSETX, BASE_OFFSETY

	if type(Default) == "table" then
		Point = Default.Point or Point
		RelPoint = Default.RelPoint or RelPoint
	end

	if Skin then
		Point = Skin.Point or Point
		RelPoint = Skin.RelPoint or RelPoint
		OffsetX = Skin.OffsetX or OffsetX
		OffsetY = Skin.OffsetY or OffsetY
	end

	Region:SetPoint(Point, Anchor, RelPoint, OffsetX, OffsetY)
end


function Core.GetTexCoords(Coords)
	if type(Coords) == "table" then
		return Coords[1] or 0, Coords[2] or 1, Coords[3] or 0, Coords[4] or 1
	else
		return 0, 1, 0, 1
	end
end


Core.Queue = {
	Cache = {},

	Add = function(self, Group)
		self.Cache[#self.Cache + 1] = Group
		Group.Queued = true
	end,

	ReSkin = function(self)
		for i = 1, #self.Cache do
			local Group = self.Cache[i]

			Group:ReSkin(true)
			Group.Queued = nil
		end

		self.Cache = nil
		Core.Queue = nil
	end,
}

setmetatable(Core.Queue, {__call = Core.Queue.Add})


function Core.GetRegion(Button, Info)
	local Key = Info.Key

	if Key then
		local Parent = (Info.Parent and Button[Info.Parent]) or Button

		if type(Parent) == "table" then
			local Region = Parent[Key]

			if type(Region) == "table" then
				local rType = Region.GetObjectType and Region:GetObjectType()

				if rType == Info.Type then
					return Region
				end
			end
		end
	end

	local Func = Info.Func

	if Func then
		local Method = Button[Func]

		if type(Method) == "function" then
			return Method(Button)
		end
	end

	local Name = Info.Name

	if Name then
		local bName = Button.GetName and Button:GetName()

		if bName then
			return _G[bName..Name]
		end
	end
end
