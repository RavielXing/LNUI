

local Type, Version = "SFX-Info-URL", 2
local AceGUI = LibStub and LibStub("AceGUI-3.0", true)

if not AceGUI or (AceGUI:GetWidgetVersion(Type) or 0) >= Version then return end


local max, pairs = math.max, pairs


local CreateFrame, UIParent = CreateFrame, UIParent


local L = {
	["Click to select this text."] = "Click to select this text.",
	["Copy"] = "Copy",
	["CTRL+C"] = "CTRL+C",
	["ESC"] = "ESC",
	["Press %s to cancel."] = "Press %s to cancel.",
	["Press %s to copy."] = "Press %s to copy.",
	["Select"] = "Select"
}

local Locale = GetLocale()

if Locale == "deDE" then
elseif Locale == "esES" or Locale == "esMX" then
elseif Locale == "frFR" then
elseif Locale == "itIT" then
elseif Locale == "koKR" then
elseif Locale == "ptBR" then
elseif Locale == "ruRU" then
elseif Locale == "zhCN" then
elseif Locale == "zhTW" then
end


local KEY_COPY = "|cffffcc00"..L["CTRL+C"].."|r"
local KEY_EXIT = "|cffffcc00"..L["ESC"].."|r"
local TXT_COPY = (L["Press %s to copy."]):format(KEY_COPY)
local TXT_EXIT = (L["Press %s to cancel."]):format(KEY_EXIT)


local Tooltip = CreateFrame("GameTooltip", "SFX-Widgets-Tooltip", UIParent, "GameTooltipTemplate")


local EditBox

local function EditBox_OnEnter(self)
	Tooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
	Tooltip:SetText(L["Copy"])
	Tooltip:AddLine(TXT_COPY, 1, 1, 1)
	Tooltip:AddLine(TXT_EXIT, 1, 1, 1)
	Tooltip:Show()
end

local function EditBox_OnLeave()
	Tooltip:Hide()
end

local function EditBox_OnFocusGained(self)
	self:HighlightText()
	self:SetCursorPosition(0)
end

local function EditBox_OnFocusLost(self)
	if self.obj then
		self.obj.Info:Show()
		self.obj = nil
	end

	self:Hide()
end

local function EditBox_OnTextChanged(self)
	local Text = (self:GetParent()).Value or ""

	self:SetText(Text)
	EditBox_OnFocusGained(self)
end


local Buttons = {}

local function Button_OnEnter(self)
	Tooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
	Tooltip:SetText(L["Select"])
	Tooltip:AddLine(L["Click to select this text."], 1, 1, 1)
	Tooltip:Show()
end

local function Button_OnLeave()
	Tooltip:Hide()
end

local function Button_OnClick(self)
	EditBox:ClearFocus()
	EditBox:SetParent(self)

	local obj = self.obj
	local Info = obj.Info
	local Text = self.Value or obj:GetText() or ""

	EditBox:ClearAllPoints()
	EditBox:SetPoint("TOPLEFT", Info, -2, 2)
	EditBox:SetPoint("BOTTOMRIGHT", Info, 0, -2)
	EditBox:SetText(Text)

	local Height = Info:GetStringHeight()
	local Multi = ((Height > 14) and true) or false

	EditBox:SetMultiLine(Multi)
	EditBox:Show()
	EditBox:SetFocus()
	EditBox.obj = obj

	Info:Hide()
end


local Methods = {

	OnAcquire = function(self)
		self:SetDisabled(true)
		self:SetLabel()
		self:SetColon()
		self:SetText()
		self:SetFullWidth(true)
	end,

	SetDisabled = function(self, Disabled)
		self.disabled = Disabled
		local Info = self.Info

		if Disabled then
			local Button = self.Button

			if Button then
				Buttons[#Buttons+1] = Button
				Button.Value = nil
				Button.obj = nil
				Button:SetParent(nil)
				Button:Hide()
				self.Button = nil
			end

			Info:SetTextColor(1, 1, 1)

		else
			if not EditBox then
				EditBox = CreateFrame("EditBox", "AceGUI-3.0_SFX-InfoRow_EditBox", self.frame, "BackdropTemplate")
				EditBox:SetAutoFocus(true)
				EditBox:SetBackdrop({
					bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
					edgeFile = "Interface\\ChatFrame\\ChatFrameBackground",
					tile = true, edgeSize = 0.8, tileSize = 5,
				})
				EditBox:SetBackdropColor(0, 0, 0, 0.5)
				EditBox:SetBackdropBorderColor(1, 1, 1, 0.2)
				EditBox:SetFontObject("GameFontHighlight")
				EditBox:SetHeight(14)
				EditBox:SetJustifyH("LEFT")
				EditBox:SetJustifyV("TOP")
				EditBox:SetTextInsets(2, 1, 1, 1)

				EditBox:SetScript("OnEnter", EditBox_OnEnter)
				EditBox:SetScript("OnLeave", EditBox_OnLeave)
				EditBox:SetScript("OnTextChanged", EditBox_OnTextChanged)
				EditBox:SetScript("OnEnterPressed", EditBox.ClearFocus)
				EditBox:SetScript("OnEscapePressed", EditBox.ClearFocus)
				EditBox:SetScript("OnEditFocusLost", EditBox_OnFocusLost)
				EditBox:SetScript("OnEditFocusGained", EditBox_OnFocusGained)

				EditBox:Hide()
			end

			local Button = self.Button

			if not Button then
				local i = #Buttons
				if i > 0 then
					Button = Buttons[i]
					Buttons[i] = nil
					Button:SetParent(self.frame)
				else
					Button = CreateFrame("Button", nil, self.frame)
					Button:SetScript("OnClick", Button_OnClick)
					Button:SetScript("OnEnter", Button_OnEnter)
					Button:SetScript("OnLeave", Button_OnLeave)
				end
			end

			Button.obj = self
			Button.Value = self:GetText()
			Button:ClearAllPoints()
			Button:SetAllPoints(Info)
			Button:Show()

			self.Button = Button
			Info:SetTextColor(0, 0.6, 1)
		end
	end,

	SetLabel = function(self, Text)
		Text = Text or ""
		self.Label:SetText(Text)

		if Text == "" then
			self:SetColon(Text)
		end
	end,

	SetColon = function(self, Text)
		self.Colon:SetText(Text or ":")
	end,

	GetText = function(self)
		return self.Info:GetText() or ""
	end,

	SetText = function(self, Text)
		Text = Text or ""

		local Info = self.Info
		Info:SetText(Text)

		local Height = max(self.Label:GetStringHeight(), Info:GetStringHeight())
		self:SetHeight(Height)
	end,

}


local function Constructor()
	local Frame = CreateFrame("Frame", nil, UIParent)

	local Label = Frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	Label:SetPoint("TOPLEFT", Frame, "TOPLEFT")
	Label:SetPoint("BOTTOM", Frame, "BOTTOM")
	Label:SetWidth(75)
	Label:SetJustifyH("RIGHT")
	Label:SetJustifyV("TOP")

	local Colon = Frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	Colon:SetPoint("TOPLEFT", Label, "TOPRIGHT")
	Colon:SetPoint("BOTTOM", Frame, "BOTTOM")
	Colon:SetWidth(8)
	Colon:SetJustifyH("LEFT")
	Colon:SetJustifyV("TOP")

	local Info = Frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	Info:SetPoint("TOPLEFT", Colon, "TOPRIGHT")
	Info:SetPoint("BOTTOMRIGHT", Frame, "BOTTOMRIGHT")
	Info:SetJustifyH("LEFT")
	Info:SetJustifyV("TOP")

	local Widget = {
		type  = Type,
		frame = Frame,

		Label = Label,
		Colon = Colon,
		Info = Info,
	}

	for method, func in pairs(Methods) do
		Widget[method] = func
	end

	return AceGUI:RegisterAsWidget(Widget)
end

AceGUI:RegisterWidgetType(Type, Constructor, Version)
