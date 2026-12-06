local function AssertIntrinsicMessage(frame)
	return string.format("%s element is not a DropdownButton.", frame:GetDebugName());
end

function KSLIsDropdownButtonIntrinsic(frame)
	return frame.intrinsic == "DropdownButton";
end

function KSLValidateIsDropdownButtonIntrinsic(frame)
	assertsafe(KSLIsDropdownButtonIntrinsic(frame), AssertIntrinsicMessage, frame);
end





local function CollectSelectionData(menuDescription)
	if not menuDescription then
		return nil, nil, {};
	end

	local firstSelected = nil;
	local nextRadio = nil;
	local previousDescriptions = {};
	local selections = {};

	KSLMenuUtil.TraverseMenu(menuDescription, function(description)
		if description:IsSelectionIgnored() then
			return;
		end

		local selected = description:IsSelected();
		if selected then
			table.insert(selections, description);
		end

		local isRadio = description:IsRadio();

		
		if (nextRadio == nil) and (firstSelected ~= nil) and (not selected) and isRadio and description:CanSelect() then
			nextRadio = description;
		end
	
		if isRadio and selected and (firstSelected == nil)then
			firstSelected = description;
		end

		



		if isRadio and not firstSelected then
			table.insert(previousDescriptions, description);
		end
	end);

	
	local previousRadio = nil;
	for index, description in ipairs_reverse(previousDescriptions) do
		if description:CanSelect() then
			previousRadio = description;
			break;
		end
	end

	return previousRadio, nextRadio, selections;
end

KSLDropdownButtonMixin = CreateFromMixins(CallbackRegistryMixin);

KSLDropdownButtonMixin:GenerateCallbackEvents(
	{
		"OnUpdate",
		"OnMenuOpen",
		"OnMenuClose",
	}
);

function KSLDropdownButtonMixin:OnLoad_Intrinsic()
	CallbackRegistryMixin.OnLoad(self);

	self:EnableMouseWheel(false);
	self:RegisterForMouse("LeftButtonDown", "LeftButtonUp");

	self.onMenuClosedCallback = function(menu, closeReason)
		self.menu = nil;
		self:OnMenuClosed(menu, closeReason);
	end

	local anchor = AnchorUtil.CreateAnchor(self.menuPoint, self, self.menuRelativePoint, self.menuPointX, self.menuPointY);
	self:SetMenuAnchor(anchor);
end

function KSLDropdownButtonMixin:OnEnter_Intrinsic()
	if self.canOpenOnEnter then
		self:OpenMenu();
	end
end

function KSLDropdownButtonMixin:OnMouseDown_Intrinsic()
	if IsShiftKeyDown() then
		return;
	end

	self:SetMenuOpen(not self:IsMenuOpen());
end

function KSLDropdownButtonMixin:OpenMenu()
	if not self:IsEnabled() then
		return;
	end

	if self:IsMenuOpen() then
		return;
	end

	
	self:GenerateMenu();

	if not self.menuDescription then
		return;
	end

	local menu = KSLMenu.GetManager():OpenMenu(self, self.menuDescription, self.menuAnchor); 
	self.menu = menu;
	if menu then
		menu:SetClosedCallback(self.onMenuClosedCallback);

		self:OnMenuOpened(menu);
	end
end

function KSLDropdownButtonMixin:CloseMenu()
	if self.menu then
		self.menu:Close();
		self.menu = nil;
	end

	
	self:SignalUpdate();
end

function KSLDropdownButtonMixin:SetMenuOpen(open)
	if open then
		self:OpenMenu();
	else
		self:CloseMenu();
	end
end

function KSLDropdownButtonMixin:OnMouseWheel_Intrinsic(delta)
	if self.mouseWheelDisabledThisFrame then
		return;
	end

	if not self:IsEnabled() then
		return;
	end

	self.mouseWheelDisabledThisFrame = true;
	self:SetScript("OnUpdate", function()
		self.mouseWheelDisabledThisFrame = false;
		self:SetScript("OnUpdate", nil);
	end);

	local forward = delta < 0;
	self:Rotate(forward);
end

function KSLDropdownButtonMixin:SetMenuAnchor(anchor)
	self.menuAnchor = anchor;
end

function KSLDropdownButtonMixin:HandlesGlobalMouseEvent(buttonName, event)
	return event == "GLOBAL_MOUSE_DOWN" and buttonName == "LeftButton";
end

function KSLDropdownButtonMixin:RegisterMenu(menuDescription)
	assert(type(menuDescription) == "table");
	self.menuDescription = menuDescription;

	menuDescription:AddMenuResponseCallback(function(menu, description)
		self:OnMenuResponse(menu, description);
	end);

	menuDescription:AddMenuChangedCallback(function()
		self:OnMenuChanged();
	end);

	local minimumWidth = menuDescription:GetMinimumWidth() or 0;
	if minimumWidth == 0 then
		menuDescription:SetMinimumWidth(self:GetWidth());
	end

	if self.menu then
		



		self.menu:SetMenuDescription(menuDescription);
	end

	securecallfunction(self.OnMenuAssigned, self);
end





function KSLDropdownButtonMixin:ClearMenuState()
	self.menuDescription = nil;
	self.menuGenerator = nil;

	self:CloseMenu();
end





function KSLDropdownButtonMixin:GetMenuDescription()
	return self.menuDescription;
end





function KSLDropdownButtonMixin:HasElements()
	return self.menuDescription and self.menuDescription:HasElements() or false;
end





function KSLDropdownButtonMixin:SetupMenu(generator)
	assert(type(generator) == "function", "KSLDropdownButtonMixin:SetupMenu(generator): argument is not a function.");
	self.menuGenerator = generator;
		
	




	if self:IsShown() then
		self:GenerateMenu();
	end
end

local function PopulateDescription(self, menuGenerator, rootDescription)
	KSLMenu.PopulateDescription(menuGenerator, self, rootDescription);
end

function KSLDropdownButtonMixin:GenerateMenu()
	local menuGenerator = self.menuGenerator;
	if not menuGenerator then
		return;
	end

	local rootDescription = self:CreateDefaultRootMenuDescription();
	securecallfunction(PopulateDescription, self, menuGenerator, rootDescription);
	self:RegisterMenu(rootDescription);
end

function KSLDropdownButtonMixin:CreateDefaultRootMenuDescription()
	local menuMixin = self.menuMixin or KSLMenuVariants.GetDefaultMenuMixin();
	return self:CreateRootDescription(menuMixin);
end

function KSLDropdownButtonMixin:CreateRootDescription(menuMixin)
	return KSLMenuUtil.CreateRootMenuDescription(menuMixin);
end

function KSLDropdownButtonMixin:IsMenuOpen()
	return self.menu ~= nil;
end

function KSLDropdownButtonMixin:SignalUpdate()
	




	local previousRadio, nextRadio, selections = CollectSelectionData(self:GetMenuDescription());
	self:TriggerEvent(KSLDropdownButtonMixin.Event.OnUpdate, previousRadio, nextRadio, selections);
	self:UpdateSelections(selections);
end

function KSLDropdownButtonMixin:OnMenuResponse(menu, description)
	



	if self.shouldRegenerateOnResponse then
		self:GenerateMenu();
	else
		self:SignalUpdate();
	end
end

function KSLDropdownButtonMixin:EnableRegenerateOnResponse()
	self.shouldRegenerateOnResponse = true;
end

function KSLDropdownButtonMixin:OnMenuAssigned()
	self:SignalUpdate();
end

function KSLDropdownButtonMixin:OnMenuChanged()
	self:SignalUpdate();
end

function KSLDropdownButtonMixin:OnMenuOpened(menu)
	PlaySound(KSLMenuVariants.GetDropdownOpenSoundKit());

	self:TriggerEvent(KSLDropdownButtonMixin.Event.OnMenuOpen, self);
end

function KSLDropdownButtonMixin:OnMenuClosed(menu, closeReason)
	PlaySound(KSLMenuVariants.GetDropdownCloseSoundKit());

	self:TriggerEvent(KSLDropdownButtonMixin.Event.OnMenuClose, self, menu, closeReason);
end

function KSLDropdownButtonMixin:UpdateSelections(selections)
	self:UpdateToMenuSelections(self:GetMenuDescription(), selections);
end

function KSLDropdownButtonMixin:Update()
	self:SignalUpdate();
end

function KSLDropdownButtonMixin:UpdateToMenuSelections(menuDescription, selections)
	



end

function KSLDropdownButtonMixin:Pick(description, menuInputContext, menuInputButtonName)
	if description then
		local responded = description:Pick(menuInputContext, menuInputButtonName);
		if responded then
			self:UpdateToMenuSelections(self:GetMenuDescription());
			return true;
		end
	end
	return false;
end


function KSLDropdownButtonMixin:Rotate(forward)
	if forward then
		self:Increment();
	else
		self:Decrement();
	end
end

function KSLDropdownButtonMixin:HasAnyRadioDescriptions()
	return KSLMenuUtil.TraverseMenu(self:GetMenuDescription(), function(description)
		return description:IsRadio();
	end);
end

function KSLDropdownButtonMixin:Increment()
	local previousRadio, nextRadio, selections = CollectSelectionData(self:GetMenuDescription());
	self:Pick(nextRadio, KSLMenuInputContext.MouseWheel);
end

function KSLDropdownButtonMixin:Decrement()
	local previousRadio, nextRadio, selections = CollectSelectionData(self:GetMenuDescription())
	self:Pick(previousRadio, KSLMenuInputContext.MouseWheel);
end

function KSLDropdownButtonMixin:CollectSelectionData()
	return CollectSelectionData(self:GetMenuDescription());
end

function KSLDropdownButtonMixin:GetSelectionData()
	local data = CollectSelectionData(self:GetMenuDescription());
	return data and data[1] or nil;
end

function KSLDropdownButtonMixin:HasStickyFocus()
	



	return self:IsMouseOver() or (self.menu and self.menu:IsMouseOver());
end




KSLDropdownButtonProxyMixin = {};

function KSLDropdownButtonProxyMixin:GetRouteSibling()
	return self:GetParent()[self.routeToSibling];
end

function KSLDropdownButtonProxyMixin:RouteScript(scriptName, ...)
	local button = self:GetRouteSibling();
	button:GetScript(scriptName)(button, ...);
end

function KSLDropdownButtonProxyMixin:OnEnter(...)
	self:RouteScript("OnEnter", ...);
end

function KSLDropdownButtonProxyMixin:OnLeave(...)
	self:RouteScript("OnLeave", ...);
end

function KSLDropdownButtonProxyMixin:OnMouseDown(...)
	
	KSLDropdownButtonMixin.OnMouseDown_Intrinsic(self:GetRouteSibling(), select(2, ...));
end

function KSLDropdownButtonProxyMixin:HandlesGlobalMouseEvent(buttonName, event)
	return event == "GLOBAL_MOUSE_DOWN" and buttonName == "LeftButton";
end
