
local MASQUE, Core = ...


local error, pairs, select, type = error, pairs, select, type


local HasSecrets = Core.HasSecrets

local Skins = Core.Skins

local DEFAULT_SKIN = Core.DEFAULT_SKIN

local TypeConfig = Core.TypeConfig

local GetColor, GetFrameType = Core.GetColor, Core.GetFrameType

local GetMasqueConfig, GetRegion = Core.GetMasqueConfig, Core.GetRegion

local SkinButton = Core.SkinButton

local SetColor_Texture, SetPulse = Core.SetColor_Texture, Core.SetPulse


local Group, GMT = {}, {}

local C_Layers = {
	Backdrop = true,
	Checked = true,
	Cooldown = true,
	Flash = true,
	Gloss = true,
	Highlight = true,
	Normal = true,
	Pushed = true,
	Shadow = true,
}


function GMT:AddButton(Button, Regions, Type, Strict)

	local frameType = GetFrameType(Button)

	if not frameType then
		if Core.Debug then
			error("Bad argument to group method 'AddButton'. 'Button' must be a Button, CheckButton or Frame object.", 2)
		end
		return
	end

	local parent = Group[Button]

	if parent == self then return end

	if parent then
		Regions = Regions or parent.Buttons[Button]
		parent.Buttons[Button] = nil
	end

	local _mcfg = GetMasqueConfig(Button)

	_mcfg.FrameType = frameType

	local _, subType = _mcfg:GetConfigTypes(Type)

	Regions = Regions or _mcfg.Regions

	Group[Button] = self

	if type(Regions) ~= "table" then
		Regions = {}
	end

	if not Strict and frameType ~= "Frame" then
		local layers = TypeConfig[subType]

		for layer, cfg in pairs(layers) do
			local region = Regions[layer]

			if region == nil and not cfg.Ignore then
				region = GetRegion(Button, cfg)
				Regions[layer] = region
			end
		end
	end

	self.Buttons[Button] = Regions

	_mcfg.Regions = Regions
	_mcfg.Addon = self.Addon

	local db = self.db

	if not self.Queued then
		if parent and not parent.db.Disabled and db.Disabled then
			SkinButton(Button, Regions, false)
		elseif not db.Disabled then
			SkinButton(Button, Regions, db.SkinID, db.Backdrop, db.Shadow, db.Gloss, db.Colors, db.Scale, db.Pulse)
		end
	end
end

function GMT:Delete()
	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:Delete()
		end
	end

	for Button in pairs(self.Buttons) do
		self:RemoveButton(Button)
	end

	local Parent = self.Parent

	if Parent then
		Parent.SubList[self.ID] = nil
	end

	Core:UpdateSkinOptions(self, true)
	Core.Groups[self.ID] = nil
end

function GMT:GetColor(Layer)
	if Layer then
		local Skin = Skins[self.db.SkinID] or DEFAULT_SKIN
		return GetColor(self.db.Colors[Layer] or Skin[Layer].Color)
	end
end

function GMT:GetLayer(Button, Layer)
	if Button and Layer then
		local Regions = self.Buttons[Button]

		if Regions then
			return Regions[Layer]
		end
	end
end

function GMT:GetOptions(Order)
	return Core.GetOptions(self, Order)
end

function GMT:RegisterCallback(func, ...)
	if self.ID == MASQUE then return end

	if type(func) ~= "function" then
		if Core.Debug then
			error("Bad argument to Group method 'RegisterCallback'. 'func' must be a function.", 2)
		end
		return
	end

	local Count = select("#", ...)

	if Count > 0 then
		local cbs = self.Callbacks

		for i = 1, Count do
			local arg = select(i, ...)

			if i == 1 and type(arg) == "table" then
				self.__arg = arg

				if Count == 1 then
					self.__func = func
				end
			elseif type(arg) == "string" then
				cbs[arg] = func
			end
		end
	else
		self.__func = func
	end
end

function GMT:RemoveButton(Button)
	if Button then
		local Regions = self.Buttons[Button]

		if Regions and not self.db.Disabled then
			SkinButton(Button, Regions, false)
		end

		Group[Button] = nil
		self.Buttons[Button] = nil
	end
end

function GMT:ReSkin(Button)
	local db = self.db
	if db.Disabled then return end

	local SkinID, Backdrop, Shadow = db.SkinID, db.Backdrop, db.Shadow
	local Gloss, Colors, Pulse = db.Gloss, db.Colors, db.Pulse

	local Regions = type(Button) == "table" and self.Buttons[Button]

	if Regions then
		SkinButton(Button, Regions, db.SkinID, db.Backdrop, db.Shadow, db.Gloss, db.Colors, db.Scale, db.Pulse)

	else
		for frame, regions in pairs(self.Buttons) do
			SkinButton(frame, regions, SkinID, Backdrop, Shadow, Gloss, Colors, db.Scale, Pulse)
		end
	end
end

function GMT:SetFrameSize(Width, Height, Button, Mutable, SetOnly)
	if type(Width) ~= "number" or type(Height) ~= "number" then
		if Core.Debug then
			error("Bad argument to group method 'SetFrameSize'. 'Width' and `Height` must be numbers.", 2)
		end
		return
	end

	if HasSecrets(Width, Height) then
		if Core.Debug then
			error("Bad argument to group method 'SetFrameSize'. 'Width' and `Height` cannot contain secret values.", 2)
		end
		return
	end

	if type(Button) == "table" and self.Buttons[Button] then
		Button._MSQ_CFG:SetFrameSize(Width, Height, Mutable)

	else
		Button = nil

		for frame in pairs(self.Buttons) do
			frame._MSQ_CFG:SetFrameSize(Width, Height, Mutable)
		end

	end

	if not SetOnly then self:ReSkin(Button) end
end

function GMT:SetName(Name)
	if not self.StaticID then
		return
	elseif type(Name) ~= "string" or self.ID == MASQUE then
		if Core.Debug then
			error("Bad argument to group method 'SetName'. 'Name' must be a string.", 2)
		end
		return
	end

	self.Group = Name
	Core:UpdateSkinOptions(self)
end


function GMT:__Disable(Silent)
	self.db.Disabled = true
	self.db.Scale = 1
	self.db.UseScale = false

	for Button, Regions in pairs(self.Buttons) do
		SkinButton(Button, Regions, false)
	end

	if not Silent then
		self:__FireCB("Disabled", true)
	end

	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:__Disable(Silent)
		end
	end
end

function GMT:__Enable()
	self.db.Disabled = false
	self:ReSkin()
	self:__FireCB("Disabled", false)

	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:__Enable()
		end
	end
end

function GMT:__FireCB(Option, Value)
	local arg = self.__arg
	local func = self.Callbacks[Option] or self.__func

	if func then
		if arg then
			func(arg, self, Option, Value)
		else
			func(self, Option, Value)
		end
	end
end

function GMT:__Reset()
	self.db.Backdrop = false
	self.db.Shadow = false
	self.db.Gloss = false
	self.db.Pulse = true
	self.db.Scale = 1
	self.db.UseScale = false

	for Layer in pairs(self.db.Colors) do
		self.db.Colors[Layer] = nil
	end

	self:ReSkin()
	self:__FireCB("Reset", true)

	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:__Reset()
		end
	end
end

function GMT:__Set(Option, Value)
	if not Option then return end

	local db = self.db

	if Option == "SkinID" then
		if Value and Skins[Value] then
			db.SkinID = Value
		end

		self:ReSkin()
	elseif Option == "Scale" then
		db.Scale = Value or 1
		self:ReSkin()
	elseif db[Option] ~= nil then
		Value = (Value and true) or false
		db[Option] = Value

		if Option == "Pulse" then
			for Button in pairs(self.Buttons) do
				SetPulse(Button, Value)
			end
		elseif Option == "UseScale" and not Value then
			db.Scale = 1
			self:ReSkin()
		else
			local func = Core["Skin_"..Option]

			if func then
				local Skin = Skins[db.SkinID] or DEFAULT_SKIN

				for Button in pairs(self.Buttons) do
					func(Value, Button, Skin[Option], db.Colors[Option])
				end
			end
		end
	else
		return
	end

	self:__FireCB(Option, Value)

	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:__Set(Option, Value)
		end
	end
end

function GMT:__SetColor(Layer, r, g, b, a)
	if not Layer then return end

	local db = self.db
	local Skin = Skins[db.SkinID] or DEFAULT_SKIN
	local sr, sg, sb, sa = GetColor(Skin[Layer].Color)

	if r and ((r ~= sr) or (g ~= sg) or (b ~= sb) or (a ~= sa)) then
		db.Colors[Layer] = {r, g, b, a}
	else
		db.Colors[Layer] = nil
	end

	local func = Core["SetColor_"..Layer]

	if func then
		for Button, Regions in pairs(self.Buttons) do
			func(Regions[Layer], Button, Skin[Layer], db.Colors[Layer])
		end
	else
		for Button, Regions in pairs(self.Buttons) do
			SetColor_Texture(Layer, Regions[Layer], Button, Skin[Layer], db.Colors[Layer])
		end
	end

	local Subs = self.SubList

	if Subs then
		for _, Sub in pairs(Subs) do
			Sub:__SetColor(Layer, r, g, b, a)
		end
	end
end

function GMT:__Update(IsNew)
	local db_Groups = Core.db.profile.Groups
	local db = db_Groups[self.ID]

	if db == self.db then return end

	if self.StaticID and not db.Upgraded then
		local o_id = Core.GetID(self.Addon, self.Group)
		local o_db = db_Groups[o_id]

		if not o_db.Inherit then
			db_Groups[self.ID] = o_db
			db = db_Groups[self.ID]
		end

		db_Groups[o_id] = nil
		db.Upgraded = true
	end

	self.db = db

	if self.Parent then
		local p_db = self.Parent.db

		if db.Inherit then
			local Options = {"SkinID", "Backdrop", "Shadow", "Gloss", "Pulse", "Scale", "UseScale"}

			for _, v in ipairs(Options) do
				db[v] = p_db[v]
			end

			local Colors = db.Colors
			local p_Colors = p_db.Colors

			for Layer in pairs(C_Layers) do
				local Color = Colors[Layer]
				local p_Color = p_Colors[Layer]

				if type(p_Color) == "table" then
					Color = Color or {}

					Color[1] = p_Color[1]
					Color[2] = p_Color[2]
					Color[3] = p_Color[3]
					Color[4] = p_Color[4]

					Colors[Layer] = Color
				else
					Colors[Layer] = nil
				end
			end

			db.Inherit = false
		end

		if p_db.Disabled then
			db.Disabled = true
		end
	end

	if IsNew then
		if Core.Queue and not self.Queued and not Skins[db.SkinID] then
			Core.Queue(self)
		end

		Core:UpdateSkinOptions(self)
	else
		if db.Disabled then
			for Button, Regions in pairs(self.Buttons) do
				SkinButton(Button, Regions, false)
			end
		else
			self:ReSkin()
		end

		local Subs = self.SubList

		if Subs then
			for _, Sub in pairs(Subs) do
				Sub:__Update()
			end
		end
	end
end


function GMT:SetCallback()
	if self.ID == MASQUE then return end

	local Addon = self.Addon

	if Addon and (not self.CB_Warned) then
		print("|cffff8800Masque Warning:|r", Addon, "called the deprecated API method |cff000099'SetCallback'|r. Please update", Addon, "or notify its author.")
		self.CB_Warned = true
	end
end


Core.Group_MT = {__index = GMT}
