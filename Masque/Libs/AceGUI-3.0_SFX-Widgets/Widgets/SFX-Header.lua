

local Type, Version = "SFX-Header", 1
local AceGUI = LibStub and LibStub("AceGUI-3.0", true)

if not AceGUI or (AceGUI:GetWidgetVersion(Type) or 0) >= Version then return end


local gsub, pairs = string.gsub, pairs


local CreateFrame, UIParent = CreateFrame, UIParent


local function UpdateBorders(self)
	if self.disabled then
		self.Left:Hide()
		self.Right:Hide()

	elseif self.Center then
		self.Left:Show()
		self.Right:Show()

	else
		self.Left:Hide()
		self.Right:Show()
	end
end


local Methods = {

	OnAcquire = function(self)
		self.disabled = nil
		self:SetText()
		self:SetFullWidth(true)
		self:SetHeight(18)
	end,

	SetCenter = function(self, Center)
		Center = (Center and self.Text ~= "") or nil
		self.Center = Center

		local Label = self.Label

		if Center then
			Label:ClearAllPoints()
			Label:SetPoint("TOP")
			Label:SetPoint("BOTTOM")
		else
			Label:ClearAllPoints()
			Label:SetPoint("TOPLEFT")
			Label:SetPoint("BOTTOMLEFT")
		end

		UpdateBorders(self)
	end,

	SetDisabled = function(self, Disabled)
		self.disabled = Disabled
		UpdateBorders(self)
	end,

	SetText = function(self, Text)
		local Title, Count = gsub(Text or "", ">>>", "")
		self.Text = Title

		local Label = self.Label
		Label:SetText(Title)

		if Title == "" then
			self.Right:SetPoint("LEFT")
		else
			self.Right:SetPoint("LEFT", Label, "RIGHT", 5, 0)
		end

		self:SetCenter(Count > 0)
	end,

}


local function Constructor()
	local Frame = CreateFrame("Frame", nil, UIParent)
	Frame:Hide()

	local Label = Frame:CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	Label:SetJustifyH("CENTER")
	Label:SetPoint("TOPLEFT")
	Label:SetPoint("BOTTOMLEFT")

	local Left = Frame:CreateTexture(nil, "BACKGROUND")
	Left:SetTexture(137057) 
	Left:SetTexCoord(0.81, 0.94, 0.5, 1)
	Left:SetVertexColor(0.6, 0.6, 0.6)
	Left:SetHeight(8)
	Left:SetPoint("LEFT")
	Left:SetPoint("RIGHT", Label, "LEFT", -5, 0)

	local Right = Frame:CreateTexture(nil, "BACKGROUND")
	Right:SetTexture(137057) 
	Right:SetTexCoord(0.81, 0.94, 0.5, 1)
	Right:SetVertexColor(0.6, 0.6, 0.6)
	Right:SetHeight(8)
	Right:SetPoint("RIGHT")
	Right:SetPoint("LEFT", Label, "RIGHT", 5, 0)

	local Widget = {
		type  = Type,
		frame = Frame,

		Label = Label,
		Left  = Left,
		Right = Right,
	}

	for method, func in pairs(Methods) do
		Widget[method] = func
	end

	return AceGUI:RegisterAsWidget(Widget)
end

AceGUI:RegisterWidgetType(Type, Constructor, Version)
