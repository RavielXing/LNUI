--[[
	覧覧覧覧覧覧覧覧 Rev 09 覧・	- Fixed GetChecked() now returning a boolean instead of nil/1
	覧・16.07.23 覧・Rev 10 覧・7.0.3/Legion 覧・
	- Changed SetTexture(r,g,b,a) -> SetColorTexture(r,g,b,a)
	覧・18.08.12 覧・Rev 11 覧・8.0/BfA 覧・
	- Added native LSM support to the dropdown
	- The building of the options page is now done internally, instead of in the client addon.
	- Some code restructure.
	覧・20.10.31 覧・Rev 12 覧・9.0.1/Shadowlands 覧・
	- CreateFrame() now uses the "BackdropTemplate"
	21.12.22 Rev 13 9.1.5/Shadowlands #frozn45
	- fixed selecting of "None" for backdrop/border texture and saving this settings.
	22.01.03 Rev 14 9.1.5/Shadowlands #frozn45
	- added a scroll frame to show a scroll bar if needed
	- minor adjustments of some elements
	22.03.30 Rev 15 9.2.0/Shadowlands #frozn45
	- added a header element
	22.10.30 Rev 16 10.0.0/Dragonflight #frozn45
	- replaced inheritsFrame "OptionsSliderTemplate" with "UISliderTemplateWithLabels" for slider
	22.11.20 Rev 17 10.0.2/Dragonflight #frozn45
	- left align text of check button and dropdown
	23.01.23 Rev 18 10.0.2/Dragonflight #frozn45
	- added library LibFroznFunctions-1.0
	- removed extended funtion SetFromHexColorMarkup() from color object
	- adjusted x offsets of Slider, CheckButton, ColorButton, DropDown and TextEdit
	- added a TextOnly element
	23.03.07 Rev 19 10.0.5/Dragonflight #frozn45
	- put option in new line also if last x offset has been lower than the current x offset
	23.08.28 Rev 20 10.1.5/Dragonflight #frozn45
	- added a tooltip for Slider
	23.10.15 Rev 21 10.1.7/Dragonflight #frozn45
	- added a tooltip for DropDown and menu items
	24.01.22 Rev 22 10.2.5/Dragonflight #frozn45
	- considered that the color picker frame has been reworked with df 10.2.5
	- switched using LibFroznFunctions.isWoWFlavor.* to LibFroznFunctions.hasWoWFlavor.*
	24.02.14 Rev 23 10.2.5/Dragonflight #frozn45
	- improved positioning and size of all elements
	24.04.27 Rev 24 10.2.6/Dragonflight #frozn45
	- don't change value of slider on mouse wheel
	24.05.07 Rev 25 10.2.6/Dragonflight #frozn45
	- added an "enabled" property for all objects
	- added a tooltip for TextEdit and TextOnly
	24.05.20 Rev 26 10.2.7/Dragonflight #frozn45
	- made shure that evaluating the "enabled" property always returns a boolean value
	- considered empty options for BuildOptionsPage()
	24.05.26 Rev 27 10.2.7/Dragonflight #frozn45
	- only set config value by TextEdit if text has changed
	24.07.25 Rev 28 11.0.0/Dragonflight #frozn45
	- fixed processing of OnEnter/OnLeave events for dropdown and slider
	- aligned text of slider, color picker, TextEdit horizontally to left
	- no build category page on OnTextChanged of TextEdit
	24.08.18 Rev 29 11.0.2/The War Within #frozn45
	- added an "hidden" property for all objects
	24.10.01 Rev 30 11.0.2/The War Within #frozn45
	- classic era: added a workaround for blizzard bug in classic era 1.15.4: the UISliderTemplateWithLabels template defined in "SliderTemplates.xml" is missing.
	24.10.29 Rev 31 11.0.2/The War Within #frozn45
	- classic era: removed the workaround for blizzard bug in classic era 1.15.4: the UISliderTemplateWithLabels template defined in "SliderTemplates.xml" is missing. fixed with WoW build 1.15.4.56857.
	25.05.18 Rev 32 11.1.5/The War Within #frozn45
	- replaced newlines in header of tooltip with a space for all option types
	25.08.13 Rev 33 11.1.5/The War Within #frozn45
	- added attributes "get" and "set" for any element to pass an individual getter/setter instead of "var".
	- consider different text color on drop down for "Select value..." text.
	- added a button for the TextEdit element to save the changes
	- added the possibility to set the TextOnly element by var or getter
	- added a Button element
	25.12.13 Rev 34 11.1.7/The War Within #frozn45
	- added an optional "disabled" key for dropdown menu list entry
	26.07.15 Rev 35 12.0.7/Midnight #frozn45
	- fixed positioning of Header and TextOnly element
	26.11.11 Rev 36 12.1.5/Midnight #frozn45
	- moved sound assets from path to FileDataID
--]]

local REVISION = 36;
if (type(AzOptionsFactory) == "table") and (AzOptionsFactory.vers >= REVISION) then
	return;
end

AzOptionsFactory = AzOptionsFactory or {};
local azof = AzOptionsFactory;

azof.vers = REVISION;
azof.objectNameCount = azof.objectNameCount or {};
azof.__index = azof;

azof.objects = {};

local PARENT_MOD_NAME = "TipTac";

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local ReturnZeroMeta = { __index = function() return 0; end };

local function GenerateObjectName(type)
	azof.objectNameCount[type] = (azof.objectNameCount[type] or 0) + 1;
	return "AzOptionsFactory"..type..azof.objectNameCount[type];
end

function azof:GetObject(type)

	local obj = self.objects[type];
	if (not obj) then
		local TipTac = _G[PARENT_MOD_NAME];
		TipTac:AddMessageToChatFrame("{caption:" .. PARENT_MOD_NAME .. "}: {error:Invalid factory object type {highlight:[%s]}!}");
		return;
	end

	local index = (self.objectUse[type] + 1);
	self.objectUse[type] = index;

	if (not self.instances[type]) then
		self.instances[type] = {};
	end

	if (self.instances[type][index]) then
		return self.instances[type][index];
	else
		local inst = obj.CreateNew(self);
		self.instances[type][index] = inst;
		inst.class = obj;
		inst.factory = self;
		return inst;
	end
end

function azof:ResetObjectUse()
	wipe(self.objectUse);
	for _, types in next, self.instances do
		for _, inst in ipairs(types) do
			inst:Hide();
		end
	end
end

function azof:New(owner,GetConfigValue,SetConfigValue)
	local instance = {
		owner = owner,
		instances = {},
		objectUse = setmetatable({},ReturnZeroMeta),
		GetConfigValue = function(self, var)
			local optionByVar = self:GetOptionByVar(var);
			if (optionByVar) and (optionByVar.get) then
				return optionByVar.get(self, var);
			end
			return GetConfigValue(self, var);
		end,
		SetConfigValue = function(self, var, value, noBuildCategoryPage)
			local optionByVar = self:GetOptionByVar(var);
			if (optionByVar) and (optionByVar.get) then
				optionByVar.set(self, var, value, noBuildCategoryPage);
				return;
			end
			SetConfigValue(self, var, value, noBuildCategoryPage);
		end
	};
	return setmetatable(instance,azof);
end

function azof:BuildOptionsPage(options,anchor,left,top,restrictToken)
	self.isBuildingOptions = true;
	self:ResetObjectUse();
	AzDropDown:HideMenu();

	local lastXOffset = 0;
	local lastTop = 0;
	local firstOption = true;

	for index, option in ipairs(options or {}) do
		local restrictType = type(option.restrict);
		local allowCreation = (
			(restrictType == "nil")
			or (restrictType == "string" and restrictToken == option.restrict)
			or (restrictType == "table" and tIndexOf(option.restrict,restrictToken))
		);
		local hidden = (not not option.hidden) and (not not option.hidden(self, option));

		if (option.type) and (allowCreation) and (not hidden) then
			local obj = self:GetObject(option.type);

			obj.option = option;
			obj.text:SetText(option.label);

			if (obj.class.Init) then
				obj.class.Init(obj,option,self:GetConfigValue(option.var));
			end

			obj:ClearAllPoints();

			local xOffset = (option.x or 0);
			local yOffset = (option.y or 0);

			if (xOffset > lastXOffset) then
				top = lastTop;
			end

			local xFinal = left + self.objects[option.type].xOffset + xOffset;
			local yFinal = top + self.objects[option.type].yOffset + yOffset;

			if (firstOption) then
				yFinal = yFinal - self.objects[option.type].extraPaddingTop;
				firstOption = false;
			end

			obj:SetPoint("TOPLEFT",anchor,"TOPLEFT",xFinal,-yFinal);

			top = yFinal + self.objects[option.type].height;

			lastXOffset = xOffset;

			if (xOffset <= lastXOffset) then
				lastTop = yFinal - self.objects[option.type].yOffset;
			end

			obj:Show();
		end
	end

	self.isBuildingOptions = nil;
end

function azof:GetOptionByVar(var)
	for type, instancesOfType in next, self.instances do
		local maxIndexPerType = self.objectUse[type];

		for index, inst in ipairs(instancesOfType) do
			if (index > maxIndexPerType) then
				break;
			end

			local option = inst.option;

			if (option.var == var) then
				return option;
			end
		end
	end
end

local function SliderEdit_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,1,1);
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_TOP");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function SliderEdit_OnLeave(self)
	local frames = { self, self:GetChildren() };
	local frameWithMouseFocus = LibFroznFunctions:GetMouseFocus();

	for _, frame in ipairs(frames) do
		if (frame == frameWithMouseFocus) then
			return;
		end
	end

	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,0.82,0);
	GameTooltip:Hide();
end

local function SliderEdit_OnEnterPressed(self)
	self:GetParent().slider:SetValue(self:GetNumber());
end

local function Slider_OnValueChanged(self)
	local parent = self:GetParent();
	parent.edit:SetNumber(self:GetValue());
	parent.factory:SetConfigValue(parent.option.var,self:GetValue(), true);
end

local function Slider_OnMouseWheel(self,delta)
	self:SetValue(self:GetValue() + self:GetParent().option.step * delta);
end

azof.objects.Slider = {
	xOffset = 10,
	yOffset = 2,
	height = 32,
	extraPaddingTop = 5,
	Init = function(self,option,cfgValue)
		self.slider:SetMinMaxValues(option.min,option.max);
		self.slider:SetValueStep(option.step);

		self.slider:SetValue(cfgValue);
		self.edit:SetNumber(cfgValue);
		self.low:SetText(option.min);
		self.high:SetText(option.max);
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self.edit:SetEnabled(enabled);
		self.slider:SetEnabled(enabled);
		if (enabled) then
			self.edit:SetTextColor(1, 1, 1);
			self.text:SetTextColor(1, 0.82, 0);
			self.low:SetTextColor(1, 1, 1);
			self.high:SetTextColor(1, 1, 1);
		else
			self.edit:SetTextColor(0.5, 0.5, 0.5);
			self.text:SetTextColor(0.5, 0.5, 0.5);
			self.low:SetTextColor(0.5, 0.5, 0.5);
			self.high:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("Frame",nil,self.owner);
		f:SetSize(301,32);
		f:SetHitRectInsets(-2, -2, -2, -2);

		f:SetScript("OnEnter", SliderEdit_OnEnter);
		f:SetScript("OnLeave", SliderEdit_OnLeave);

		f.edit = CreateFrame("EditBox",GenerateObjectName("EditBox"),f,"InputBoxTemplate");
		f.edit:SetSize(45,21);
		f.edit:SetPoint("BOTTOMLEFT", 5, 0);
		f.edit:SetScript("OnEnterPressed",SliderEdit_OnEnterPressed);
		f.edit:SetAutoFocus(false);
		f.edit:SetMaxLetters(5);
		f.edit:SetFontObject("GameFontHighlight");

		f.edit:SetScript("OnEnter", function(self, ...)
			SliderEdit_OnEnter(self:GetParent(), ...);
		end);
		f.edit:SetScript("OnLeave", function(self, ...)
			SliderEdit_OnLeave(self:GetParent(), ...);
		end);

		local sliderName = GenerateObjectName("Slider");

		f.slider = CreateFrame("Slider", sliderName, f, LibFroznFunctions.hasWoWFlavor.optionsSliderTemplate);
		if ((LibFroznFunctions.hasWoWFlavor.optionsSliderTemplate == "UISliderTemplateWithLabels") and BackdropTemplateMixin and "BackdropTemplate") then
			Mixin(f.slider, BackdropTemplateMixin);
			f.slider.backdropInfo = BACKDROP_SLIDER_8_8;
			f.slider:ApplyBackdrop();
		end
		f.slider:SetPoint("TOPLEFT",f.edit,"TOPRIGHT",5,-3);
		f.slider:SetPoint("BOTTOMRIGHT",0,-2);
		f.slider:SetScript("OnValueChanged",Slider_OnValueChanged);

		f.slider:EnableMouseWheel(true);
		f.slider:SetObeyStepOnDrag(true);

		f.slider:SetHitRectInsets(0, 0, 0, 0);
		f.slider:SetScript("OnEnter", function(self, ...)
			SliderEdit_OnEnter(self:GetParent(), ...);
		end);
		f.slider:SetScript("OnLeave", function(self, ...)
			SliderEdit_OnLeave(self:GetParent(), ...);
		end);

		f.text = _G[sliderName.."Text"];
		f.text:SetTextColor(1.0,0.82,0);
		f.text:SetJustifyH("LEFT");
		f.low = _G[sliderName.."Low"];
		f.low:ClearAllPoints();
		f.low:SetPoint("BOTTOMLEFT",f.slider,"TOPLEFT",0,0);
		f.high = _G[sliderName.."High"];
		f.high:ClearAllPoints();
		f.high:SetPoint("BOTTOMRIGHT",f.slider,"TOPRIGHT",0,0);

		return f;
	end,
};

local function Header_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	if (self.option.tip) then
		self.text:SetTextColor(1, 1, 1);

		GameTooltip:SetOwner(self, "ANCHOR_TOP");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "), 1, 1, 1);
		GameTooltip:AddLine(self.option.tip, nil, nil, nil, 1);
		GameTooltip:Show();
	end
end

local function Header_OnLeave(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1, 0.82, 0);
	GameTooltip:Hide();
end

azof.objects.Header = {
	xOffset = 10,
	yOffset = 12,
	height = 20,
	extraPaddingTop = 15,
	Init = function(self, option, cfgValue)
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		if (enabled) then
			self.text:SetTextColor(1, 0.82, 0);
		else
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("Frame", nil, self.owner);
		f:SetSize(301, 18);

		f.text = f:CreateFontString("ARTWORK", nil, "GameFontNormalSmall");
		f.text:SetPoint("TOP");
		f.text:SetPoint("BOTTOM");
		f.text:SetJustifyH("CENTER");

		f.leftH = f:CreateTexture(nil, "BACKGROUND");
		f.leftH:SetHeight(8);
		f.leftH:SetPoint("RIGHT", f.text, "LEFT", -5, 0);
		f.leftH:SetPoint("LEFT", 3, 0);
		f.leftH:SetTexture(137057);
		f.leftH:SetTexCoord(0.81, 0.94, 0.5, 1);

		f.rightH = f:CreateTexture(nil, "BACKGROUND");
		f.rightH:SetHeight(8);
		f.rightH:SetPoint("RIGHT", -3, 0);
		f.rightH:SetPoint("LEFT", f.text, "RIGHT", 5, 0);
		f.rightH:SetTexture(137057);
		f.rightH:SetTexCoord(0.81, 0.94, 0.5, 1);

		f:SetScript("OnEnter", Header_OnEnter);
		f:SetScript("OnLeave", Header_OnLeave);

		return f;
	end,
};

local function CheckButton_OnEnter(self)
	self.text:SetTextColor(1,1,1);
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function CheckButton_OnLeave(self)
	self.text:SetTextColor(1,0.82,0);
	GameTooltip:Hide();
end

local function CheckButton_OnClick(self)
	self.factory:SetConfigValue(self.option.var,self:GetChecked() and true or false);
end

azof.objects.Check = {
	xOffset = 7,
	yOffset = 1,
	height = 21,
	extraPaddingTop = 5,
	Init = function(self, option, cfgValue)
		self:SetHitRectInsets(0, self.text:GetWidth() * -1, 0, 0);
		self:SetChecked(cfgValue);
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self:SetEnabled(enabled);
		if (enabled) then
			self.text:SetTextColor(1, 0.82, 0);
		else
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("CheckButton",nil,self.owner);
		f:SetSize(26,26);
		f:SetScript("OnEnter",CheckButton_OnEnter);
		f:SetScript("OnClick",CheckButton_OnClick);
		f:SetScript("OnLeave",CheckButton_OnLeave);

		f:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up");
		f:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down");
	 	f:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight");
		f:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled");
		f:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check");

		f.text = f:CreateFontString("ARTWORK",nil,"GameFontNormalSmall");
		f.text:SetPoint("LEFT",f,"RIGHT",0,1);
		f.text:SetJustifyH("LEFT");

		return f;
	end,
};

local cpfState = {
	prevColor = CreateColor(),
};
local CPF = ColorPickerFrame;

local function ColorButton_ColorPickerFunc(prevVal)
	local r, g, b, a;
	if (prevVal) then
		r, g, b, a  = prevVal:GetRGBA();
	else
		r, g, b = CPF:GetColorRGB();
		a = LibFroznFunctions:GetColorAlphaFromColorPicker();
	end

	if (cpfState.frame.option == cpfState.option) then
		cpfState.frame.texture:SetVertexColor(r,g,b,a);
		cpfState.frame.color:SetRGBA(r,g,b,a);
	end

	cpfState.isSettingConfigValue = true;

	if (cpfState.option.subType == 2) then
		local hexColorMarkup = format("|c%.2x%.2x%.2x%.2x",a * 255,r * 255,g * 255,b * 255);
		cpfState.factory:SetConfigValue(cpfState.option.var,hexColorMarkup);
	else
		cpfState.newColor[1] = r;
		cpfState.newColor[2] = g;
		cpfState.newColor[3] = b;
		cpfState.newColor[4] = a;
		cpfState.factory:SetConfigValue(cpfState.option.var,cpfState.newColor);
	end

	cpfState.isSettingConfigValue = false;
end

local function ColorButton_OnClick(self,button)

	if (CPF:IsShown()) and (type(CPF.cancelFunc) == "function") then
		CPF.cancelFunc(CPF.previousValues);
	end

	local r, g, b, a = self.color:GetRGBA();
	cpfState.prevColor:SetRGBA(r,g,b,a);

	if (self.option.subType ~= 2) then
		cpfState.newColor = {};
	end

	local opacity = (a or 1);

	cpfState.frame = self;
	cpfState.option = self.option;
	cpfState.factory = self.factory;

	LibFroznFunctions:SetupColorPickerAndShow({
		swatchFunc = ColorButton_ColorPickerFunc,
		hasOpacity = true,
		opacityFunc = ColorButton_ColorPickerFunc,
		opacity = opacity,
		r = r,
		g = g,
		b = b,
		cancelFunc = ColorButton_ColorPickerFunc
	});

	CPF.previousValues = cpfState.prevColor;
end

local function ColorButton_OnEnter(self)
	self.text:SetTextColor(1,1,1);
	self.border:SetVertexColor(1,1,0);
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function ColorButton_OnLeave(self)
	self.text:SetTextColor(1,0.82,0);
	self.border:SetVertexColor(1,1,1);
	GameTooltip:Hide();
end

azof.objects.Color = {
	xOffset = 10,
	yOffset = 5,
	height = 19,
	extraPaddingTop = 5,
	Init = function(self,option,cfgValue)
		self:SetHitRectInsets(-2,self.text:GetWidth() * -1 - 2, -2, -2);

		if (CPF:IsShown()) and (type(CPF.cancelFunc) == "function") and (not cpfState.isSettingConfigValue) then
			CPF.cancelFunc(CPF.previousValues);
			CPF:Hide();
		end
		if (option.subType == 2) then
			local ha, hr, hg, hb = cfgValue:match("^|c(..)(..)(..)(..)");
			self.color:SetRGBA(
				format("%d","0x"..hr) / 255,
				format("%d","0x"..hg) / 255,
				format("%d","0x"..hb) / 255,
				format("%d","0x"..ha) / 255
			);
		else
			self.color:SetRGBA(unpack(cfgValue));
		end
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self:SetEnabled(enabled);
		if (enabled) then
			self.texture:SetVertexColor(self.color:GetRGBA());
			self.text:SetTextColor(1, 0.82, 0);
		else
			local r, g, b = self.color:GetRGB();
			local grayscale = r * 0.3 + g * 0.6 + b * 0.1;
			self.texture:SetVertexColor(grayscale, grayscale, grayscale, 1);
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("Button",nil,self.owner);
		f:SetSize(19,19);
		f:SetScript("OnEnter",ColorButton_OnEnter);
		f:SetScript("OnLeave",ColorButton_OnLeave)
		f:SetScript("OnClick",ColorButton_OnClick);

		f.texture = f:CreateTexture();
		f.texture:SetPoint("TOPLEFT",-1,1);
		f.texture:SetPoint("BOTTOMRIGHT",1,-1);
		f.texture:SetTexture("Interface\\ChatFrame\\ChatFrameColorSwatch");
		f:SetNormalTexture(f.texture);

		f.border = f:CreateTexture(nil,"BACKGROUND");
		f.border:SetPoint("TOPLEFT");
		f.border:SetPoint("BOTTOMRIGHT");
		f.border:SetColorTexture(1,1,1,1);

		f.text = f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");
		f.text:SetPoint("LEFT",f,"RIGHT",5,0);
		f.text:SetJustifyH("LEFT");

		f.color = CreateColor();

		return f;
	end,
};

local function DropDown_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,1,1);
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_TOP");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function DropDown_OnLeave(self)
	local frames = { self, self:GetChildren() };
	local frameWithMouseFocus = LibFroznFunctions:GetMouseFocus();

	for _, frame in ipairs(frames) do
		if (frame == frameWithMouseFocus) then
			return;
		end
	end

	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,0.82,0);
	GameTooltip:Hide();
end

local function Default_SelectValue(dropDown,entry,index)
	dropDown.factory:SetConfigValue(dropDown.option.var,entry.value);
end

local function Default_Init(dropDown,list)
	dropDown.selectValueFunc = Default_SelectValue;
	for text, option in next, dropDown.option.list do
		local tbl = list[#list + 1]
		tbl.option = option;
		tbl.text = text;
		if (type(option) == "table") then
			tbl.value = option.value;
			tbl.tip = option.tip;
			tbl.disabled = option.disabled;
		else
			tbl.value = option;
		end
	end
end

local LSM = LibStub and LibStub:GetLibrary("LibSharedMedia-3.0",1);

azof.LibSharedMediaSubstitute = {
	font = {
		["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF",
		["Arial Narrow"] = "Fonts\\ARIALN.TTF",
		["Skurri"] = "Fonts\\SKURRI.TTF",
		["Morpheus"] = "Fonts\\MORPHEUS.TTF",
	},
	background = {
		["Solid"] = "Interface\\Buttons\\WHITE8X8",

		["Blizzard Tooltip"] = "Interface\\Tooltips\\UI-Tooltip-Background",
		["Blizzard Parchment"] = "Interface\\AchievementFrame\\UI-Achievement-Parchment-Horizontal",
		["Blizzard Parchment 2"] = "Interface\\AchievementFrame\\UI-GuildAchievement-Parchment-Horizontal",
	},
	border = {
		["None"] = "Interface\\None",
		["Blizzard Dialog"]  = "Interface\\DialogFrame\\UI-DialogBox-Border",
		["Blizzard Tooltip"] = "Interface\\Tooltips\\UI-Tooltip-Border",
		["Solid"] = "Interface\\Buttons\\WHITE8X8",
	},
	statusbar = {
		["Blizzard StatusBar"] = "Interface\\TargetingFrame\\UI-StatusBar",
		["Blizzard Raid Bar"] = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill",
		["Blizzard Character Skills Bar"] = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar",
	},
	sound = {
		["Bell"] = 565853,
		["Murmur"] = 595130,
		["Alarm Warning 1"] = 567436,
		["Alarm Warning 2"] = 567399,
		["Alarm Warning 3"] = 567458,
		["Raid Warning"] = 567397,
		["Ready Check 1"] = 567478,
		["Ready Check 2"] = 567409,
		["Takeoff"] = 569838,
		["Map Ping"] = 567416,
		["Auction Close"] = 567499,
		["Auction Open"] = 567482,
		["Gnome Exploration"] = 567449,
		["Flag Capture Horde"] = 567423,
		["Flag Capture Alliance"] = 567434,
		["Flag Taken Alliance"] = 567427,
		["Flag Taken Horde"] = 567466,
		["PvP Warning"] = 567488,
		["PvP Warning Alliance"] = 567505,
		["PvP Warning Horde"] = 567446,
		["LFG Denied"] = 567420,
	},
};

if (LSM) then
	LSM:Register("border","Solid","Interface\\Buttons\\WHITE8X8");
	for name, path in next, azof.LibSharedMediaSubstitute.statusbar do
		LSM:Register("statusbar",name,path);
	end
	for name, path in next, azof.LibSharedMediaSubstitute.sound do
		LSM:Register("sound",name,path);
	end
end

local function SharedMediaLib_SelectValue(dropDown,entry,index)
	if (dropDown.option.media == "sound") then
		(C_UIFileAsset.IsKnownFile(entry.value) and PlaySoundFile or PlaySound)(entry.value);
	end
	Default_SelectValue(dropDown,entry,index);
end

local function SharedMediaLib_Init(dropDown,list)
	local query = dropDown.option.media;
	dropDown.selectValueFunc = SharedMediaLib_SelectValue;
	if (LSM) then
		for _, name in next, LSM:List(query) do
			local tbl = list[#list + 1];
			tbl.text = name;
			local value = LSM:Fetch(query,name);
			local tip = value;
			if ((query == "background" or query == "border") and value == nil) then
				value = "nil";
				tip = "";
			end
			tbl.value = value;
			tbl.tip = tip;
		end
	else
		for name, value in next, azof.LibSharedMediaSubstitute[query] do
			local tbl = list[#list + 1];
			tbl.text = name;
			local tip = value;
			if ((query == "background" or query == "border") and value == nil) then
				value = "nil";
				tip = "";
			end
			tbl.value = value;
			tbl.tip = tip;
		end
	end
	table.sort(list,function(a,b) return a.text < b.text end);
end

azof.objects.DropDown = {
	xOffset = 131,
	yOffset = 5,
	height = 24,
	extraPaddingTop = 5,
	Init = function(self,option,cfgValue)
		self.initFunc = (option.init or option.media and SharedMediaLib_Init or Default_Init);
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self.button:SetEnabled(enabled);
		local menuListEntryDisabled = self:InitSelectedItem(cfgValue);
		if (enabled) then
			if (self.label:GetText() == AzDropDown.selectValueText) then
				self.label:SetTextColor(0, 1, 0);
			elseif (menuListEntryDisabled) then
				self.label:SetTextColor(0.5, 0.5, 0.5);
			else
				self.label:SetTextColor(1, 1, 1);
			end
			self.text:SetTextColor(1, 0.82, 0);
		else
			self.label:SetTextColor(0.5, 0.5, 0.5);
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = AzDropDown:CreateDropDown(self.owner,180,nil,nil,true);
		f.text = f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");
		f.text:SetPoint("LEFT",-301 + f:GetWidth(),0);
		f.text:SetJustifyH("LEFT");

		f:SetHitRectInsets(-301 + f:GetWidth(),0,0,0);

		f:SetScript("OnEnter", DropDown_OnEnter);
		f:SetScript("OnLeave", DropDown_OnLeave);

		f.button:SetScript("OnEnter", function(self, ...)
			DropDown_OnEnter(self:GetParent(), ...);
		end);
		f.button:SetScript("OnLeave", function(self, ...)
			DropDown_OnLeave(self:GetParent(), ...);
		end);

		return f;
	end,
};

local function TextEdit_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,1,1);
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function TextEdit_OnLeave(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,0.82,0);
	GameTooltip:Hide();
end

local function TextEdit_OnTextChanged(self)
	local oldText = self.factory:GetConfigValue(self.option.var);
	local newText = self:GetText():gsub("||","|");

	if (oldText == newText) then
		self.button:Hide();
	else
		self.button:Show();
	end
end

local function TextEdit_Button_OnClick(self)
	local parent = self:GetParent();

	parent:ClearFocus();

	local oldText = parent.factory:GetConfigValue(parent.option.var);
	local newText = parent:GetText():gsub("||","|");

	if (oldText ~= newText) then
		parent.factory:SetConfigValue(parent.option.var, newText);
	end

	self:Hide();
end

azof.objects.Text = {
	xOffset = 131,
	yOffset = 5,
	height = 24,
	extraPaddingTop = 5,
	backdrop = {
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		edgeSize = 10,
		insets = { left = 2, right = 2, top = 2, bottom = 2 },
	},
	Init = function(self,option,cfgValue)
		self:SetText(cfgValue:gsub("|","||"));
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self:SetEnabled(enabled);
		if (enabled) then
			self:SetTextColor(1, 1, 1);
			self.text:SetTextColor(1, 0.82, 0);
		else
			self:SetTextColor(0.5, 0.5, 0.5);
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("EditBox",nil,self.owner,BackdropTemplateMixin and "BackdropTemplate");
		f:SetSize(180,24);
		f:SetScript("OnTextChanged", TextEdit_OnTextChanged);
		f:SetScript("OnEnterPressed", function(self)
			TextEdit_Button_OnClick(self.button);
		end);
		f:SetScript("OnEscapePressed", function(self)
			local oldText = self.factory:GetConfigValue(self.option.var);
			local newText = oldText:gsub("||","|");
			self:SetText(newText);
			self.button:Hide();
			self:ClearFocus();
		end);
		f:SetScript("OnEnter", TextEdit_OnEnter);
		f:SetScript("OnLeave", TextEdit_OnLeave);
		f:SetAutoFocus(false);
		f:SetFontObject("GameFontHighlight");

		f:SetBackdrop(self.objects.Text.backdrop);
		f:SetBackdropColor(0.1,0.1,0.1,1);
		f:SetBackdropBorderColor(0.4,0.4,0.4,1);
		f:SetTextInsets(6,0,0,0);
		f:SetHitRectInsets(-301 + f:GetWidth(),0,0,0);

		f.button = CreateFrame("Button", nil, f, "UIPanelButtonTemplate");
		f.button:SetSize(40, 20);
		f.button:SetPoint("RIGHT", -1, 0);
		f.button:SetText(OKAY);
		f.button:SetScript("OnClick", TextEdit_Button_OnClick);
		f.button:Hide();

		f.text = f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");
		f.text:SetPoint("LEFT",-121,0);
		f.text:SetJustifyH("LEFT");

		return f;
	end,
};

local function TextOnly_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	if (self.option.tip) then
		self.text:SetTextColor(1,1,1);

		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function TextOnly_OnLeave(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	self.text:SetTextColor(1,0.82,0);
	GameTooltip:Hide();
end

azof.objects.TextOnly = {
	xOffset = 10,
	yOffset = 2,
	height = 15,
	extraPaddingTop = 5,
	Init = function(self, option, cfgValue)
		if (cfgValue) then
			self.text:SetText(cfgValue);
		end
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		if (enabled) then
			self.text:SetTextColor(1, 0.82, 0);
		else
			self.text:SetTextColor(0.5, 0.5, 0.5);
		end
	end,
	CreateNew = function(self)
		local f = CreateFrame("Frame", nil, self.owner);
		f:SetSize(301, 18);
		f:SetScript("OnEnter", TextOnly_OnEnter);
		f:SetScript("OnLeave", TextOnly_OnLeave);

		f.text = f:CreateFontString("ARTWORK", nil, "GameFontNormalSmall");
		f.text:SetPoint("LEFT");
		f.text:SetPoint("RIGHT");
		f.text:SetJustifyH("LEFT");

		return f;
	end,
};

local function Button_OnEnter(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label:gsub("\n"," "),1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function Button_OnLeave(self)
	local cfgValue = self.factory:GetConfigValue(self.option.var);
	local enabled = (not self.option.enabled) or (not not self.option.enabled(self.factory, self, option, cfgValue));
	if (not enabled) then
		return;
	end
	GameTooltip:Hide();
end

local function Button_OnClick(self)
	self.option.click(self, option);
end

azof.objects.Button = {
	xOffset = 9,
	yOffset = 4,
	height = 19,
	extraPaddingTop = 5,
	Init = function(self, option, cfgValue)
		self:SetSize(option.width, self:GetHeight());
		local enabled = (not option.enabled) or (not not option.enabled(self.factory, self, option, cfgValue));
		self:SetEnabled(enabled);
	end,
	CreateNew = function(self)
		local f = CreateFrame("Button", nil, self.owner, "UIPanelButtonTemplate");
		f:SetScript("OnEnter", Button_OnEnter);
		f:SetScript("OnLeave", Button_OnLeave);
		f:SetScript("OnClick", Button_OnClick);
		f.text = f;

		return f;
	end,
};