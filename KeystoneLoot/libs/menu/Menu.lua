local CreateSecureMap = SecureTypes.CreateSecureMap;
local CreateSecureArray = SecureTypes.CreateSecureArray;
local CreateSecureFunction = SecureTypes.CreateSecureFunction;
local CreateSecureNumber = SecureTypes.CreateSecureNumber;
local CreateProxy = ProxyUtil.CreateProxy;
local CreateProxyDirectory = ProxyUtil.CreateProxyDirectory;
local CreateProxyMixin = ProxyUtil.CreateProxyMixin;
local SetPrivateReference = ProxyUtil.SetPrivateReference;
local ReleasePrivateReference = ProxyUtil.ReleasePrivateReference;
local ProxyConvertablePrivateMixin = CreateFromMixins(ProxyConvertableMixin);
local CreateFromMixinsPrivate = CreateFromMixins;
local assert = assert;
local type = type;

local ModifyMenuRegistry = CreateFromMixinsPrivate(CallbackRegistryMixin);
ModifyMenuRegistry:SetUndefinedEventsAllowed(true);
ModifyMenuRegistry:OnLoad();

local MenuAttributeDelegate = CreateFrame("FRAME");

KSLMenu = {};

local frameDummy = CreateFrame("Frame");
local mouseEventEnterData = nil;
local mouseEventLeaveData = false;
local mouseEventTimeRemaining = CreateSecureNumber(0);

local isEditorShown = nil;
local isEditMenuShown = nil;

local function HasAnyMouseEventData()
	return mouseEventLeaveData or mouseEventEnterData;
end

local function ClearMouseLeaveEventData()
	if mouseEventLeaveData then
		mouseEventLeaveData = false;
		return true;
	end
	return false;
end

local function TryHideTooltip(frame)
	local tooltip = GetAppropriateTooltip();
	if tooltip:GetOwner() == frame then
		tooltip:Hide();
		tooltip:SetWindow(nil);
	end
end





EventRegistry:RegisterCallback("UIEditor.EditorVisibilityChanged", function(o, show)
	isEditorShown = show;
end);

do
	
	local event = "GLOBAL_MOUSE_DOWN";

	local function HandlesGlobalMouseEvent(focus, buttonName)
		return focus and focus.HandlesGlobalMouseEvent and focus:HandlesGlobalMouseEvent(buttonName, event);
	end

	EventRegistry:RegisterFrameEventAndCallback(event, function(buttonID, buttonName)
		local manager = KSLMenu.GetManager();
		if not manager then
			return;
		end

		
		local foci = GetMouseFoci();
		if not HandlesGlobalMouseEvent(foci[1], buttonName) then
			manager:HandleGlobalMouseEvent(buttonName, event);
		end
	end);
end







local enableProxyReporting = false; 
local Proxies = CreateProxyDirectory("Menu.lua", enableProxyReporting);

MenuAttributeDelegate:SetScript("OnAttributeChanged", function(self, attribute, value)
	if attribute == "respond" then
		if value == true then
			local menu = self:GetAttribute("respond-menu");
			local description = self:GetAttribute("respond-description");
			local response = self:GetAttribute("respond-response");
			local menuManager = menu.menuManager;
			menuManager:AttributeRespond(menu, description, response);

			self:SetAttribute("respond-menu", nil);
			self:SetAttribute("respond-description", nil);
			self:SetAttribute("respond-response", nil);
			self:SetAttribute("respond", false);
		end
	elseif attribute == "get-open-menu-tags" then
		local menuManager = Proxies:ToPrivate(KSLMenu.GetManager());
		local tags = menuManager:GetOpenMenuTags();
		self:SetAttribute("get-open-menu-tags-result", tags);
	end
end);






local KSLSharedMenuPropertiesMixin = {};
KSLSharedMenuPropertiesMixin.__index = KSLSharedMenuPropertiesMixin;

function KSLSharedMenuPropertiesMixin:Init(menuMixin)
	self.menuMixin = menuMixin;
	self.menuResponseCallbacks = CreateSecureArray();
	self.menuChangedCallbacks = CreateSecureArray();
	self.menuAcquiredCallbacks = CreateSecureArray();
	self.menuReleasedCallbacks = CreateSecureArray();
end

function KSLSharedMenuPropertiesMixin:DisableCompositor()
	self.disableCompositor = true;
end

function KSLSharedMenuPropertiesMixin:IsCompositorEnabled()
	return not self.disableCompositor;
end

function KSLSharedMenuPropertiesMixin:DisableReacquireFrames()
	self.disableRequireFrames = true;
end

function KSLSharedMenuPropertiesMixin:CanReacquireFrames()
	return not self.disableRequireFrames;
end

do
	local function GetMenuMixin(smp)
		return smp.menuMixin;
	end

	function KSLSharedMenuPropertiesMixin:GetMenuMixin()
		return securecall(GetMenuMixin, self);
	end
end

function KSLSharedMenuPropertiesMixin:GetMenuResponseCallbacks()
	return self.menuResponseCallbacks;
end

function KSLSharedMenuPropertiesMixin:AddMenuResponseCallback(callback)
	self.menuResponseCallbacks:Insert(callback);
end

function KSLSharedMenuPropertiesMixin:GetMenuChangedCallbacks()
	return self.menuChangedCallbacks;
end

function KSLSharedMenuPropertiesMixin:AddMenuChangedCallback(callback)
	self.menuChangedCallbacks:Insert(callback);
end

function KSLSharedMenuPropertiesMixin:GetMenuAcquiredCallbacks()
	return self.menuAcquiredCallbacks;
end

function KSLSharedMenuPropertiesMixin:AddMenuAcquiredCallback(callback)
	self.menuAcquiredCallbacks:Insert(callback);
end

function KSLSharedMenuPropertiesMixin:GetMenuReleasedCallbacks()
	return self.menuReleasedCallbacks;
end

function KSLSharedMenuPropertiesMixin:AddMenuReleasedCallback(callback)
	self.menuReleasedCallbacks:Insert(callback);
end

local function CreateSharedMenuProperties(menuMixin)
	local properties = {};
	setmetatable(properties, KSLSharedMenuPropertiesMixin);
	properties:Init(menuMixin);
	return properties;
end







local KSLBaseMenuDescriptionMixin = CreateFromMixinsPrivate(ProxyConvertablePrivateMixin);

local function IsValidGridDirection(direction)
	return (direction == KSLMenuConstants.VerticalGridDirection)
		or (direction == KSLMenuConstants.HorizontalGridDirection);
end

function KSLBaseMenuDescriptionMixin:Init(proxy)
	local tags = ProxyConvertablePrivateMixin.Init(self, proxy, Proxies);
	tags[proxy] = "KSLBaseMenuDescriptionMixin";

	self.gridDirection = KSLMenuConstants.VerticalLinearDirection;
	self.elementDescriptions = CreateSecureArray();
	self.initializers = CreateSecureArray();
	self.finalInitializer = CreateSecureFunction();
	self.resetters = CreateSecureArray();
end

function KSLBaseMenuDescriptionMixin:GetMenuMixin()
	return self:GetSharedMenuProperties():GetMenuMixin();
end

function KSLBaseMenuDescriptionMixin:SetScrollMode(maxScrollExtent)
	assert(type(maxScrollExtent) == "number");
	self.scrollable = true;
	self.maxScrollExtent = maxScrollExtent or 200;
end

function KSLBaseMenuDescriptionMixin:SetGridMode(direction, columns, padding, compactionMargin)
	assert((columns == KSLMenuConstants.AutoCalculateColumns) or (columns > 0));
	assert(IsValidGridDirection(direction));

	self.gridDirection = direction;
	self.gridColumns = columns;
	self.gridPadding = padding;
	self.compactionMargin = compactionMargin;
end

do
	local function HasGridLayout(menuDescription)
		return IsValidGridDirection(menuDescription.gridDirection);
	end

	function KSLBaseMenuDescriptionMixin:HasGridLayout()
		return securecall(HasGridLayout, self);
	end
end

do
	local function IsScrollable(menuDescription)
		return menuDescription.scrollable;
	end

	function KSLBaseMenuDescriptionMixin:IsScrollable()
		return securecall(IsScrollable, self);
	end
end

do
	local function GetMaxScrollExtent(menuDescription)
		return menuDescription.maxScrollExtent;
	end

	function KSLBaseMenuDescriptionMixin:GetMaxScrollExtent()
		return securecall(GetMaxScrollExtent, self);
	end
end

do
	local function GetGridDirection(menuDescription)
		return menuDescription.gridDirection or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetGridDirection()
		return securecall(GetGridDirection, self);
	end
end

do
	local function GetGridColumns(menuDescription)
		return menuDescription.gridColumns or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetGridColumns()
		return securecall(GetGridColumns, self);
	end
end

do
	local function GetGridPadding(menuDescription)
		return menuDescription.gridPadding or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetGridPadding()
		return securecall(GetGridPadding, self);
	end
end

do
	local function GetCompactionMargin(menuDescription)
		return menuDescription.compactionMargin or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetCompactionMargin()
		return securecall(GetCompactionMargin, self);
	end
end

do
	local function GetPadding(menuDescription)
		return menuDescription.padding or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetPadding()
		return securecall(GetPadding, self);
	end
end

do
	local function GetMinimumWidth(menuDescription)
		return menuDescription.minimumWidth or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetMinimumWidth()
		return securecall(GetMinimumWidth, self);
	end
end

function KSLBaseMenuDescriptionMixin:SetMinimumWidth(width)
	self.minimumWidth = width;
end

do
	local function GetMaximumWidth(menuDescription)
		return menuDescription.maximumWidth or 0;
	end

	function KSLBaseMenuDescriptionMixin:GetMaximumWidth()
		return securecall(GetMaximumWidth, self);
	end
end

function KSLBaseMenuDescriptionMixin:SetMaximumWidth(width)
	self.maximumWidth = width;
end

do
	local function IsSubmenuDeactivated(menuDescription)
		return menuDescription.deactivateSubmenu;
	end

	function KSLBaseMenuDescriptionMixin:IsSubmenuDeactivated()
		return securecall(IsSubmenuDeactivated, self);
	end
end

function KSLBaseMenuDescriptionMixin:DeactivateSubmenu()
	self.deactivateSubmenu = true;
end

function KSLBaseMenuDescriptionMixin:SetSharedMenuProperties(sharedMenuProperties)
	self.sharedMenuProperties = sharedMenuProperties;
end

function KSLBaseMenuDescriptionMixin:GetSharedMenuProperties()
	return self.sharedMenuProperties;
end

function KSLBaseMenuDescriptionMixin:GetMenuResponseCallbacks()
	return self:GetSharedMenuProperties():GetMenuResponseCallbacks();
end

function KSLBaseMenuDescriptionMixin:GetMenuChangedCallbacks()
	return self:GetSharedMenuProperties():GetMenuChangedCallbacks();
end

function KSLBaseMenuDescriptionMixin:GetMenuAcquiredCallbacks()
	return self:GetSharedMenuProperties():GetMenuAcquiredCallbacks();
end

function KSLBaseMenuDescriptionMixin:GetMenuReleasedCallbacks()
	return self:GetSharedMenuProperties():GetMenuReleasedCallbacks();
end

function KSLBaseMenuDescriptionMixin:IsCompositorEnabled()
	return self:GetSharedMenuProperties():IsCompositorEnabled();
end

function KSLBaseMenuDescriptionMixin:DisableCompositor()
	self:GetSharedMenuProperties():DisableCompositor();
end

function KSLBaseMenuDescriptionMixin:CanReacquireFrames()
	return self:GetSharedMenuProperties():CanReacquireFrames();
end

function KSLBaseMenuDescriptionMixin:DisableReacquireFrames()
	self:GetSharedMenuProperties():DisableReacquireFrames();
end

function KSLBaseMenuDescriptionMixin:HasElements()
	return self.elementDescriptions:HasValues();
end

function KSLBaseMenuDescriptionMixin:CanOpenSubmenu()
	return self:HasElements() and not self:IsSubmenuDeactivated();
end

do
	local function EnumerateElementDescriptions(menuDescription)
		return menuDescription.elementDescriptions:Enumerate();
	end

	function KSLBaseMenuDescriptionMixin:EnumerateElementDescriptions()
		return securecall(EnumerateElementDescriptions, self);
	end
end

function KSLBaseMenuDescriptionMixin:Insert(description, index)
	description:SetSharedMenuProperties(self:GetSharedMenuProperties());

	self.elementDescriptions:Insert(description, index);

	description:GetMenuChangedCallbacks():ExecuteRange(function(index, callback)
		callback();
	end);

	return description;
end

function KSLBaseMenuDescriptionMixin:GetInitializers()
	return self.initializers;
end

function KSLBaseMenuDescriptionMixin:AddInitializer(initializer, index)
	self.initializers:UniqueInsert(initializer, index);
end

function KSLBaseMenuDescriptionMixin:SetFinalInitializer(finalInitializer)
	self.finalInitializer:SetFunction(finalInitializer);
end

function KSLBaseMenuDescriptionMixin:GetFinalInitializer()
	return self.finalInitializer;
end

function KSLBaseMenuDescriptionMixin:AddResetter(resetter)
	self.resetters:UniqueInsert(resetter);
end

function KSLBaseMenuDescriptionMixin:GetResetters()
	return self.resetters;
end







local KSLRootMenuDescriptionMixin = CreateFromMixinsPrivate(KSLBaseMenuDescriptionMixin);
KSLRootMenuDescriptionMixin.__index = KSLRootMenuDescriptionMixin;

function KSLRootMenuDescriptionMixin:Init(proxy, menuMixin)
	KSLBaseMenuDescriptionMixin.Init(self, proxy);

	
	self.sharedMenuProperties = CreateSharedMenuProperties(menuMixin);
end

function KSLRootMenuDescriptionMixin:AddMenuResponseCallback(callback)
	self:GetSharedMenuProperties():AddMenuResponseCallback(callback);
end

function KSLRootMenuDescriptionMixin:AddMenuChangedCallback(callback)
	self:GetSharedMenuProperties():AddMenuChangedCallback(callback);
end

function KSLRootMenuDescriptionMixin:AddMenuAcquiredCallback(callback)
	self:GetSharedMenuProperties():AddMenuAcquiredCallback(callback);
end

function KSLRootMenuDescriptionMixin:AddMenuReleasedCallback(callback)
	self:GetSharedMenuProperties():AddMenuReleasedCallback(callback);
end





local KSLMenuElementDescriptionMixin = CreateFromMixinsPrivate(KSLBaseMenuDescriptionMixin);
KSLMenuElementDescriptionMixin.__index = KSLMenuElementDescriptionMixin;

function KSLMenuElementDescriptionMixin:Init(proxy)
	KSLBaseMenuDescriptionMixin.Init(self, proxy);

	self.elementFactory = CreateSecureFunction();
	self.finalizeGridLayout = CreateSecureFunction();
end

function KSLMenuElementDescriptionMixin:CallFactory(factory)
	self.elementFactory:CallFunction(factory);
end

function KSLMenuElementDescriptionMixin:SetElementFactory(elementFactory)
	self.elementFactory:SetFunction(elementFactory);
end

function KSLMenuElementDescriptionMixin:SetFinalizeGridLayout(callback)
	self.finalizeGridLayout:SetFunction(callback);
end

function KSLMenuElementDescriptionMixin:SendResponseToMenu(response)
	if self.menu then
		self.menu:SendResponse(self, response);
	end
end

function KSLMenuElementDescriptionMixin:ForceOpenSubmenu()
	if self.menu then
		self.menu:ForceOpenSubmenu(self);
	end
end

local BaseMenuDescriptionAPI =
{
	"HasElements",
	"AddInitializer",
	"SetFinalInitializer",
	"AddResetter",
	"SetMinimumWidth",
	"GetMinimumWidth",
	"SetMaximumWidth",
	"SetGridMode",
	"SetScrollMode",
};

local RootMenuDescriptionProxyMixin;
do
	local Funcs =
	{
		"AddMenuResponseCallback",
		"AddMenuChangedCallback",
		"AddMenuAcquiredCallback",
		"AddMenuReleasedCallback",
		"DisableCompositor",
		"DisableReacquireFrames",
	};
	tAppendAll(Funcs, BaseMenuDescriptionAPI);

	RootMenuDescriptionProxyMixin = CreateProxyMixin(Proxies, KSLRootMenuDescriptionMixin, Funcs);
	RootMenuDescriptionProxyMixin.__index = RootMenuDescriptionProxyMixin;
end

local MenuElementDescriptionProxyMixin;
do
	local Funcs =
	{
		"SetOnEnter",
		"SetOnLeave",
		"SetElementFactory",
		"SetFinalizeGridLayout",
		"DeactivateSubmenu",
		"CanOpenSubmenu",
		"ForceOpenSubmenu",
	};
	tAppendAll(Funcs, BaseMenuDescriptionAPI);

	MenuElementDescriptionProxyMixin = CreateProxyMixin(Proxies, KSLMenuElementDescriptionMixin, Funcs);
	MenuElementDescriptionProxyMixin.__index = MenuElementDescriptionProxyMixin;
end

do
	local function GetTag(descriptionProxy, tag, contextData)
		return descriptionProxy.tag, descriptionProxy.contextData;
	end

	RootMenuDescriptionProxyMixin.GetTag = GetTag;
	MenuElementDescriptionProxyMixin.GetTag = GetTag;

	local function SetTag(descriptionProxy, tag, contextData)
		descriptionProxy.tag = tag;
		descriptionProxy.contextData = contextData;
	end

	RootMenuDescriptionProxyMixin.SetTag = SetTag;
	MenuElementDescriptionProxyMixin.SetTag = SetTag;

	local function ToDebugString(descriptionProxy)
		return descriptionProxy:GetTag();
	end
	RootMenuDescriptionProxyMixin.ToDebugString = ToDebugString;
	MenuElementDescriptionProxyMixin.ToDebugString = ToDebugString;

	local function ClearQueuedDescriptions(descriptionProxy)
		descriptionProxy.queuedProxies = nil;
	end

	RootMenuDescriptionProxyMixin.ClearQueuedDescriptions = ClearQueuedDescriptions;
	MenuElementDescriptionProxyMixin.ClearQueuedDescriptions = ClearQueuedDescriptions;


	local function AddQueuedDescription(descriptionProxy, queuedDescriptionProxy)
		if not descriptionProxy.queuedProxies then
			descriptionProxy.queuedProxies = {};
		end
		table.insert(descriptionProxy.queuedProxies, queuedDescriptionProxy);
	end

	RootMenuDescriptionProxyMixin.AddQueuedDescription = AddQueuedDescription;
	MenuElementDescriptionProxyMixin.AddQueuedDescription = AddQueuedDescription;

	
	local function InsertQueuedDescriptions(descriptionProxy, description)
		local queuedProxies = descriptionProxy.queuedProxies;
		descriptionProxy.queuedProxies = nil;
		if queuedProxies then
			for index, proxy in ipairs(queuedProxies) do
				description:Insert(Proxies:ToPrivate(proxy));
			end
		end
	end

	local function Insert(descriptionProxy, insertDescriptionProxy, index)
		local description = Proxies:ToPrivate(descriptionProxy);
		InsertQueuedDescriptions(descriptionProxy, description);
		local insertDescription = Proxies:ToPrivate(insertDescriptionProxy);
		return description:Insert(insertDescription, index):ToProxy();
	end

	RootMenuDescriptionProxyMixin.Insert = Insert;
	MenuElementDescriptionProxyMixin.Insert = Insert;

	



	local function ipairs_proxy(tbl)
		local function Iterator(tbl, index)
			index = index + 1;
			local value = tbl[index];
			if value then
				return index, value:ToProxy();
			end
		end

		return Iterator, tbl, 0;
	end

	do
		local function EnumerateElementDescriptions(descriptionProxy)
			local description = Proxies:ToPrivate(descriptionProxy);
			return description.elementDescriptions:EnumerateIterator(ipairs_proxy);
		end

		RootMenuDescriptionProxyMixin.EnumerateElementDescriptions = EnumerateElementDescriptions;
		MenuElementDescriptionProxyMixin.EnumerateElementDescriptions = EnumerateElementDescriptions;
	end

	function MenuElementDescriptionProxyMixin:SetRadio(isRadio)
		self.isRadio = isRadio;
	end

	function MenuElementDescriptionProxyMixin:IsRadio()
		return self.isRadio;
	end

	function MenuElementDescriptionProxyMixin:SetIsSelected(isSelected)
		self.isSelected = isSelected;
	end

	function MenuElementDescriptionProxyMixin:IsSelected()
		if self.isSelected == nil then
			return false;
		end

		return self.isSelected(self:GetData());
	end

	function MenuElementDescriptionProxyMixin:SetCanSelect(canSelect)
		self.canSelect = canSelect;
	end

	function MenuElementDescriptionProxyMixin:CanSelect()
		if not self:IsEnabled() then
			return false;
		end

		if self.canSelect == nil then
			return true;
		end

		if type(self.canSelect) == "boolean" then
			return self.canSelect;
		end

		return self.canSelect(self:GetData());
	end

	function MenuElementDescriptionProxyMixin:SetSelectionIgnored()
		self.isSelectionIgnored = true;
	end

	function MenuElementDescriptionProxyMixin:IsSelectionIgnored()
		return self.isSelectionIgnored == true;
	end

	function MenuElementDescriptionProxyMixin:SetSoundKit(soundKit)
		self.soundKit = soundKit;
	end

	function MenuElementDescriptionProxyMixin:GetSoundKit()
		if type(self.soundKit) == "number" then
			return self.soundKit;
		end

		return self.soundKit(self);
	end

	function MenuElementDescriptionProxyMixin:SetShouldRespondIfSubmenu(canRespond)
		self.shouldRespondIfSubmenu = canRespond;
	end

	function MenuElementDescriptionProxyMixin:ShouldRespondIfSubmenu()
		return self.shouldRespondIfSubmenu;
	end

	function MenuElementDescriptionProxyMixin:SetShouldPlaySoundOnSubmenuClick(canPlay)
		self.playSoundOnSubmenuClick = canPlay;
	end

	function MenuElementDescriptionProxyMixin:ShouldPlaySoundOnSubmenuClick()
		return self.playSoundOnSubmenuClick;
	end

	function MenuElementDescriptionProxyMixin:SetOnEnter(onEnter)
		if onEnter == nil then
			self.onEnter = nil;
			return;
		end

		self.onEnter = function(...)
			onEnter(...);
		end
	end

	function MenuElementDescriptionProxyMixin:HookOnEnter(callback)
		if self.onEnter then
			hooksecurefunc(self, "onEnter", callback);
		else
			self:SetOnEnter(callback);
		end
	end

	function MenuElementDescriptionProxyMixin:GetOnEnter()
		return self.onEnter;
	end

	function MenuElementDescriptionProxyMixin:HandleOnEnter(frame)
		if frame.OnEnter then
			frame:OnEnter(self);
		end

		if self.onEnter then
			self.onEnter(frame, self);
		end
	end

	function MenuElementDescriptionProxyMixin:SetOnLeave(onLeave)
		if onLeave == nil then
			self.onLeave = nil;
			return;
		end

		self.onLeave = function(...)
			onLeave(...);
		end
	end

	function MenuElementDescriptionProxyMixin:HookOnLeave(callback)
		if self.onLeave then
			hooksecurefunc(self, "onLeave", callback);
		else
			self:SetOnLeave(callback);
		end
	end

	function MenuElementDescriptionProxyMixin:GetOnLeave()
		return self.onLeave;
	end

	function MenuElementDescriptionProxyMixin:HandleOnLeave(frame)
		if frame.OnLeave then
			frame:OnLeave(self);
		end

		if self.onLeave then
			self.onLeave(frame, self);
		end

		TryHideTooltip(frame);
	end

	function MenuElementDescriptionProxyMixin:SetEnabled(isEnabled)
		self.isEnabled = isEnabled;
	end

	function MenuElementDescriptionProxyMixin:IsEnabled()
		if self.isEnabled == nil then
			return true;
		end

		if type(self.isEnabled) == "boolean" then
			return self.isEnabled;
		end

		return self.isEnabled(self);
	end

	function MenuElementDescriptionProxyMixin:ShouldPollEnabled()
		return type(self.isEnabled) == "function";
	end

	function MenuElementDescriptionProxyMixin:SetData(data)
		self.data = data;
	end

	function MenuElementDescriptionProxyMixin:GetData()
		return self.data;
	end

	function MenuElementDescriptionProxyMixin:SetResponder(callback)
		self.responder = callback;
	end

	function MenuElementDescriptionProxyMixin:HookResponder(callback)
		if self.responder then
			hooksecurefunc(self, "responder", callback);
		else
			self:SetResponder(callback);
		end
	end

	function MenuElementDescriptionProxyMixin:SetResponse(response)
		self.defaultResponse = response;
	end

	function MenuElementDescriptionProxyMixin:GetDefaultResponse(menuInputContext, menuInputButtonName)
		if type(self.defaultResponse) == "function" then
			return securecallfunction(self.defaultResponse, menuInputContext, menuInputButtonName);
		end
		return self.defaultResponse;
	end

	local function SecureCallResponder(descriptionProxy, description, menuInputContext, menuInputButtonName)
		local menu = description.menu;
		local menuProxy = menu and menu:ToProxy() or nil;
		local menuInputData = {
			context = menuInputContext,
			buttonName = menuInputButtonName,
		};
		return descriptionProxy.responder(descriptionProxy:GetData(), menuInputData, menuProxy);
	end

	local function SecureGetDefaultResponse(descriptionProxy, menuInputContext, menuInputButtonName)
		return descriptionProxy:GetDefaultResponse(menuInputContext, menuInputButtonName);
	end

	local function SecureCanSelect(descriptionProxy)
		return descriptionProxy:CanSelect();
	end

	function MenuElementDescriptionProxyMixin:Pick(menuInputContext, menuInputButtonName)
		assert(menuInputContext, "MenuElementDescriptionProxyMixin:Pick() called without an input context.");

		



		local canSelect = securecallfunction(SecureCanSelect, self);
		if not canSelect then
			return false;
		end

		



		local response = nil;
		local willRespond = self.responder ~= nil;
		if willRespond then
			
			local descriptionResponse = securecallfunction(SecureGetDefaultResponse, self, menuInputContext, menuInputButtonName);
			if descriptionResponse then
				response = descriptionResponse;
			end

			




			local description = Proxies:ToPrivate(self);
			local overrideResponse = securecallfunction(SecureCallResponder, self, description, menuInputContext, menuInputButtonName);
			if overrideResponse then
				response = overrideResponse;
			end

			




			description:SendResponseToMenu(response);
		end
		return willRespond, response;
	end
end






local MenuElementFactory = CreateFrameFactory();
MenuElementFactory.ReleaseAll = nil;

KSLMenuMixin = CreateFromMixinsPrivate(ProxyConvertablePrivateMixin);

function KSLMenuMixin:Init(menuManager, proxy, permitOverwrite)
	local tags = ProxyConvertablePrivateMixin.Init(self, proxy, Proxies, permitOverwrite);
	tags[proxy] = "KSLMenuMixin";

	self.level = 0;
	self.menuManager = menuManager;
	self.compositor = KSLCreateCompositor(proxy);
	self.frames = CreateSecureArray();
	self.elementCompositors = CreateSecureMap();
end

do
	local function GetLevel(menu)
		return menu.level;
	end

	function KSLMenuMixin:GetLevel()
		return securecall(GetLevel, self);
	end
end


function KSLMenuMixin:SetClosedCallback(onCloseCallback)
	self.onCloseCallback = function(...)
		onCloseCallback(...);
	end
end

local function MeasureExtents(regions)
	local l, r, t, b = math.huge, 0, 0, math.huge;
	for index, region in ipairs(regions) do
		local left, bottom, width, height = region:GetRect();

		




		if left and bottom and width and height then
			l = math.min(l, left);
			r = math.max(r, left + width);
			t = math.max(t, bottom + height);
			b = math.min(b, bottom);
		end
	end
	return r - l, t - b;
end









local function CallInitializers(frame, menu, compositor)
	
	
	local templateInfo = MenuElementFactory:GetTemplateInfoCache():GetTemplateInfo(frame.frameTemplateOrFrameType);
	if templateInfo then
		frame:SetSize(templateInfo.width, templateInfo.height);
	else
		frame:SetSize(1, 1);
	end

	local width, height;
	local descriptionProxy = frame:GetElementDescription();
	local description = Proxies:ToPrivate(descriptionProxy);
	local menuProxy = menu:ToProxy();

	description:GetInitializers():ExecuteRange(function(index, initializer)
		
		
		local w, h = initializer(frame, descriptionProxy, menuProxy);
		if w and h then
			width, height = w, h;
		end
	end);

	if (not width) or (not height) then
		
		if not compositor then
			compositor = menu.elementCompositors:GetValue(frame);
		end

		if compositor and #compositor.attachments > 0 then
			local w, h = MeasureExtents(compositor.attachments);
			if w and h then
				width, height = w, h;
			end
		end
	end

	if width and height then
		width = Round(width);
		height = Round(height);
		frame:SetSize(width, height);
	else
		
	end

	
	
	
	description:GetFinalInitializer():CallFunctionIfSet(frame, descriptionProxy, menuProxy);
end

local function ResetMenuElement(pool, frame, new)
	frame:SetToDefaults();

	if not new then
		TryHideTooltip(frame);

		






		frame:SetScript("OnEnter", nil);
		frame:SetScript("OnLeave", nil);
		frame:SetParent(frameDummy);
	end

	Pool_HideAndClearAnchors(pool, frame);
end

local function InitializeElementDescription(menu, elementDescription, factory, factoryArgs)
	elementDescription.menu = menu;

	
	elementDescription.elementFactory:CallFunction(factory);

	
	local childFrame = factoryArgs.childFrame;
	local initializer = factoryArgs.initializer;
	wipe(factoryArgs);

	elementDescription.frame = childFrame;

	
	childFrame.GetElementDescription = function(frame)
		return elementDescription:ToProxy();
	end;

	





	if initializer then
		local frontIndex = 1;
		elementDescription:AddInitializer(initializer, frontIndex);
	end
end

local function InitializeFrame(frame, menu)
	



	frame:ClearAllPoints();
	frame:SetPoint("TOPLEFT"); 
	frame:GetHeight(); 

	CallInitializers(frame, menu);

	frame:SetScript("OnMouseDown", menu.onElementMouseDown);
	frame:SetScript("OnEnter", menu.onElementEnter);
	frame:SetScript("OnLeave", menu.onElementLeave);
	frame:Show();
end

local function AcquireMenuElement(frameDummy, frameTemplateOrFrameType, ResetMenuElement)
	return MenuElementFactory:Create(frameDummy, frameTemplateOrFrameType, ResetMenuElement);
end

function KSLMenuMixin:SetMenuDescription(menuDescription)
	self.menuDescription = menuDescription;

	
	local factoryArgs = {};
	if self.frames:IsEmpty() or menuDescription:CanReacquireFrames() then
		self.menuDescription = menuDescription;

		self:DiscardChildFrames();

		local isCompositorEnabled = menuDescription:IsCompositorEnabled();
		local function Factory(frameTemplateOrFrameType, initializer)
			local childFrame, _new, templateInfo = securecallfunction(AcquireMenuElement, frameDummy, frameTemplateOrFrameType, ResetMenuElement)
			if not childFrame then
				error(string.format("KSLMenuMixin:SetMenuDescription: Failed to create a frame from pool for frame template or frame type '%s'", frameTemplateOrFrameType));
			end

			
			childFrame:SetID(1001);

			factoryArgs.childFrame = childFrame;
			factoryArgs.initializer = initializer;

			local menuFrame = self:ToProxy();
			childFrame:SetParent(menuFrame);

			
			childFrame.frameTemplateOrFrameType = frameTemplateOrFrameType;

			




			childFrame.includeInLayout = true;

			







			childFrame.skipLayoutOnShow = true;

			



			childFrame:SetFrameLevel(menuFrame:GetFrameLevel() + 20);

			self.frames:Insert(childFrame);

			if isCompositorEnabled then
				self.elementCompositors:SetValue(childFrame, KSLCreateCompositor(childFrame));
			end
		end

		for index, elementDescription in menuDescription:EnumerateElementDescriptions() do
			securecallfunction(InitializeElementDescription, self, elementDescription, Factory, factoryArgs);
		end
	else
		






		


		local function Factory(frameTemplateOrFrameType, initializer)
			factoryArgs.initializer = initializer;
		end;

		for index, elementDescription in menuDescription:EnumerateElementDescriptions() do
			factoryArgs.childFrame = self.frames:GetValue(index);

			securecallfunction(InitializeElementDescription, self, elementDescription, Factory, factoryArgs);
		end
	end

	for index, frame in self.frames:Enumerate() do
		securecallfunction(InitializeFrame, frame, self);
	end;

	
	self:PerformLayout();
end

function KSLMenuMixin:ToDebugString()
	if self.menuDescription then
		return self.menuDescription.proxy:GetTag();
	end
end

function KSLMenuMixin:Open(menuDescription, onElementMouseDown, onElementEnter, onElementLeave)
	
	self.onElementMouseDown = onElementMouseDown;
	self.onElementEnter = onElementEnter;
	self.onElementLeave = onElementLeave;

	self:SetMenuDescription(menuDescription);
end


local function AutoCalculateColumns(count)
	if count > 36 then
		return 4;
	elseif count > 24 then
		return 3;
	elseif count > 10 then
		return 2;
	end
	return 1;
end

local function AutoCalculateColumnsAndRows(count)
	local columns = AutoCalculateColumns(count);
	local rows = math.ceil(count / columns);
	return columns, rows;
end

local function TransformColumnsAndRows(count, columns, rows, maxRows)
	
	if maxRows and rows > maxRows then
		columns = math.ceil(count / maxRows);
		rows = math.ceil(count / columns);
	end
	return columns, rows;
end

function KSLMenuMixin:MeasureFrameExtents()
	local menuFrame = self:ToProxy();
	local width = menuFrame.minimumElementWidth;
	local height = 1;
	local totalHeight = 0;

	for index, frame in self.frames:Enumerate() do
		local w, h = frame:GetSize();
		width = math.max(width, w);
		height = math.max(height, h);
		totalHeight = totalHeight + height;
	end

	width = Round(width);
	height = Round(height);

	
	return width, height, totalHeight;
end

local function SecureGetInset(menuFrame)
	local inset = menuFrame:GetInset();
	return inset.left, inset.top, inset.right, inset.bottom;
end

local function SecureGetChildExtentPadding(menuFrame)
	local padding = menuFrame:GetChildExtentPadding();
	return padding.width, padding.height;
end

function KSLMenuMixin:PerformLayout()
	




	local menuFrame = self:ToProxy();
	menuFrame:SetSize(1, 1);

	























	local finalColumns = 1;
	local finalRows = nil;

	local childMaxWidth, childMaxHeight, childTotalHeight = self:MeasureFrameExtents();

	
	local childPadWidth, childPadHeight = securecallfunction(SecureGetChildExtentPadding, menuFrame);
	childMaxWidth = childMaxWidth + childPadWidth;

	if self.menuDescription:HasGridLayout() then
		local size = self.frames:GetSize();

		
		local columns, rows;
		local gridColumns = self.menuDescription:GetGridColumns();
		if gridColumns > 0 then
			local maxGridColumns = math.min(size, gridColumns);
			columns, rows = maxGridColumns, math.ceil(size / maxGridColumns);
		else
			columns, rows = AutoCalculateColumnsAndRows(size);
		end

		



		local compactionMargin = self.menuDescription:GetCompactionMargin();
		if compactionMargin > 0 then
			local maxMenuHeight = math.max(0, menuFrame:GetTop() - compactionMargin);
			local maxRows = math.max(1, math.floor(maxMenuHeight / childMaxHeight));
			finalColumns, finalRows = TransformColumnsAndRows(size, columns, rows, maxRows);
		else
			finalColumns, finalRows = columns, rows;
		end

		



		local recalculateSize = false;

		for index, frame in self.frames:Enumerate() do
			local descriptionProxy = frame:GetElementDescription();
			local description = Proxies:ToPrivate(descriptionProxy);

			if description.finalizeGridLayout:IsSet() then
				description.finalizeGridLayout:CallFunction(frame, descriptionProxy, menuFrame, finalColumns, finalRows);
				recalculateSize = true;
			end
		end

		if recalculateSize then
			childMaxWidth = self:MeasureFrameExtents();
		end
	end

	
	local left, top, right, bottom = securecallfunction(SecureGetInset, menuFrame);

	



	local childWidth = childMaxWidth;
	local minimumWidth = math.floor(self.menuDescription:GetMinimumWidth());
	local maximumWidth = math.floor(self.menuDescription:GetMaximumWidth());

	
	



	menuFrame:SetMinimumWidth(((minimumWidth > 0) and minimumWidth) or nil);
	menuFrame:SetMaximumWidth(((maximumWidth > 0) and maximumWidth) or nil);
	menuFrame:SetWidthPadding(left + right);
	menuFrame:SetHeightPadding(top + bottom);

	if minimumWidth > 0 then
		assert(minimumWidth <= (((maximumWidth > 0) and maximumWidth) or math.huge), "Menu minimum width cannot be greater than maximum width.");
		
		
		local interior = minimumWidth - (left + right);
		if (childWidth * finalColumns) < interior then
			childWidth = math.max(interior / finalColumns, childMaxWidth);
		end
	end

	if maximumWidth > 0 then
		assert(maximumWidth >= minimumWidth, "Menu maximum width cannot be less than minimum width.");
		




		local interior = maximumWidth - (left + right);
		if (childWidth * finalColumns) > interior then
			childWidth = (interior / finalColumns);
		else
			childWidth = math.min(childMaxWidth, interior);
		end
	end

	





	childWidth = Round(childWidth);
	for index, frame in self.frames:Enumerate() do
		frame:SetWidth(childWidth);
	end

	local useScroll = false;
	local maxScrollExtent;
	if self.menuDescription:IsScrollable() then
		maxScrollExtent = self.menuDescription:GetMaxScrollExtent();
		useScroll = childTotalHeight > maxScrollExtent;
	end

	if useScroll then
		menuFrame:InitScrollLayout(childWidth, maxScrollExtent);

		local scrollBox = menuFrame.ScrollBox;
		local onScrollBoxScroll = function(o, scrollPercentage, visibleExtentPercentage, panExtentPercentage)
			self.menuManager:CollapseMenusUntilLevel(self:GetLevel());
		end;
		scrollBox:RegisterCallback(BaseScrollBoxEvents.OnScroll, onScrollBoxScroll, self);

		if not menuFrame.ScrollBox:HasDataProvider() then
			local dataProvider = CreateDataProvider();
			for index, frame in self.frames:Enumerate() do
				frame:ClearAllPoints();
				frame:SetPoint("TOPLEFT");
				frame:Hide();

				dataProvider:Insert(frame);
			end
			menuFrame.ScrollBox:SetDataProvider(dataProvider);
		end
	else
		local anchor = AnchorUtil.CreateAnchor("TOPLEFT", menuFrame, "TOPLEFT", left, -top);
		local useGrid = finalColumns > 1;
		if useGrid then
			local layout = nil;
			local gridPadding = self.menuDescription:GetGridPadding();
			local gridDirection = self.menuDescription:GetGridDirection();
			if gridDirection == KSLMenuConstants.VerticalGridDirection then
				layout = AnchorUtil.CreateGridLayout(GridLayoutMixin.Direction.TopLeftToBottomRightVertical, finalRows, gridPadding);
			elseif gridDirection == KSLMenuConstants.HorizontalGridDirection then
				layout = AnchorUtil.CreateGridLayout(GridLayoutMixin.Direction.TopLeftToBottomRight, finalColumns, gridPadding);
			end

			self.frames:ExecuteTable(function(frames)
				AnchorUtil.GridLayout(frames, anchor, layout);
			end);
		else
			local padding = self.menuDescription:GetPadding();
			self.frames:ExecuteTable(function(frames)
				AnchorUtil.VerticalLayout(frames, anchor, padding);
			end);
		end
	end

	









	menuFrame:Layout();

	




	self:FlipPositionIfOffscreen();

	




	menuFrame:SetClampedToScreen(true);
end

do
	local function ShouldFlipHorizontally(point, relativePoint)
		if point == "TOPLEFT" and relativePoint == "TOPRIGHT" then
			return true;
		elseif point == "BOTTOMLEFT" and relativePoint == "BOTTOMRIGHT" then
			return true;
		elseif point == "RIGHT" and relativePoint == "LEFT" then
			return true;
		elseif point == "TOPRIGHT" and relativePoint == "TOPLEFT" then
			return true;
		elseif point == "BOTTOMRIGHT" and relativePoint == "BOTTOMLEFT" then
			return true;
		elseif point == "LEFT" and relativePoint == "RIGHT" then
			return true;
		end
		return false;
	end

	local function ShouldFlipVertically(point, relativePoint)
		if point == "TOPRIGHT" and relativePoint == "BOTTOMRIGHT" then
			return true;
		elseif point == "TOPLEFT" and relativePoint == "BOTTOMLEFT" then
			return true;
		elseif point == "TOP" and relativePoint == "BOTTOM" then
			return true;
		elseif point == "BOTTOMRIGHT" and relativePoint == "TOPRIGHT" then
			return true;
		elseif point == "BOTTOMLEFT" and relativePoint == "TOPLEFT" then
			return true;
		elseif point == "BOTTOM" and relativePoint == "TOP" then
			return true;
		end
		return false;
	end

	local function GetContextMenuFlipVerticalPoint(point)
		if point == "TOPLEFT" then
			return "BOTTOMLEFT";
		elseif point == "TOPRIGHT" then
			return "BOTTOMRIGHT";
		elseif point == "BOTTOMLEFT" then
			return "TOPLEFT";
		elseif point == "BOTTOMRIGHT" then
			return "TOPRIGHT";
		elseif point == "TOP" then
			return "BOTTOM";
		elseif point == "BOTTOM" then
			return "TOP";
		end
	end

	local function FlipPoint(frame, point, relativeKey, relativePoint, x, y)
		frame:ClearPoint(point);
		frame:SetPoint(relativePoint, relativeKey, point, x, y);
	end

	function KSLMenuMixin:FlipPositionIfOffscreen()
		local menuFrame = self:ToProxy();
		local l, r, t, b = RegionUtil.GetBounds(menuFrame);
		if not l or not r or not t or not b then
			
			return;
		end

		local overflowHorizontal, overflowVertical = false, false;

		local br, bt;
		local window = menuFrame:GetWindow();
		if window then
			br, bt = window:GetWindowSize();
		else
			local boundsParent = GetAppropriateTopLevelParent();
			br = boundsParent:GetRight();
			bt = boundsParent:GetTop();
		end

		if (l < 0) or (r > br) then
			overflowHorizontal = true;
		end

		if (b < 0) or (t > bt) then
			overflowVertical = true;
		end

		if overflowHorizontal or overflowVertical then
			for index = 1, menuFrame:GetNumPoints() do
				local flipped = false;
				local point, relativeKey, relativePoint, x, y = menuFrame:GetPoint(index);
				local asContextMenu = menuFrame.asContextMenu;
				
				if (not asContextMenu) and overflowHorizontal then
					if ShouldFlipHorizontally(point, relativePoint) then
						FlipPoint(menuFrame, point, relativeKey, relativePoint, -x, y);
						flipped = true;
					end
				end

				if (not flipped) and overflowVertical then
					if asContextMenu then
						
						
						menuFrame:ClearPoint(point);
						local flipPoint = GetContextMenuFlipVerticalPoint(point);
						menuFrame:SetPoint(flipPoint, relativeKey, relativePoint, x, y);
					else
						if ShouldFlipVertically(point, relativePoint) then
							FlipPoint(menuFrame, point, relativeKey, relativePoint, x, -y);
						end
					end
				end
			end
		end
	end
end

local function ReinitializeFrame(self, frame, isCompositorEnabled)
	local compositor;
	
	if isCompositorEnabled then
		compositor = self.elementCompositors:GetValue(frame);
		if compositor then
			compositor:Clear();
		end

	end
	securecallfunction(CallInitializers, frame, self, compositor);
end

function KSLMenuMixin:ReinitializeAll()
	local isCompositorEnabled = self.menuDescription:IsCompositorEnabled();
	for index, frame in self.frames:Enumerate() do
		securecallfunction(ReinitializeFrame, self, frame, isCompositorEnabled);
	end

	self:PerformLayout();
end

function KSLMenuMixin:DiscardChildFrames()
	









	local isCompositorEnabled = self.menuDescription:IsCompositorEnabled();
	for index, frame in self.frames:Enumerate() do
		local descriptionProxy = frame:GetElementDescription();
		local description = Proxies:ToPrivate(descriptionProxy);
		description:GetResetters():ExecuteRange(function(index, resetter)
			resetter(frame);
		end);

		
		if isCompositorEnabled then
			local compositor = self.elementCompositors:GetValue(frame);
			if compositor then
				compositor:Detach();
			end
		end

		MenuElementFactory:Release(frame);
	end

	self.frames:Wipe();
end

function KSLMenuMixin:Close(closeReason)
	local menuFrame = self:ToProxy();
	menuFrame:SetScript("OnEnter", nil);
	menuFrame:SetScript("OnLeave", nil);
	menuFrame:SetScript("OnUpdate", nil);

	menuFrame.ScrollBox:RemoveDataProvider();

	

	if self.onCloseCallback then
		self.onCloseCallback(menuFrame, closeReason);
	end

	
	
	menuFrame:Hide();

	
	self:DiscardChildFrames();

	self.compositor:Detach();

	for index, childMenuDescription in self.menuDescription:EnumerateElementDescriptions() do
		childMenuDescription.menu = nil;
	end
	self.menuDescription = nil;
end

function KSLMenuMixin:SendResponse(description, response)
	self.menuManager:Respond(self, description, response);
end

function KSLMenuMixin:ForceOpenSubmenu(description)
	self.menuManager:ForceOpenSubmenu(self, description);
end

do
	local Funcs =
	{
		"ReinitializeAll",
		"SetClosedCallback",
	};

	KSLMenuProxyMixin = CreateProxyMixin(Proxies, KSLMenuMixin, Funcs);
end

function KSLMenuProxyMixin:OnLoad()
	self.ScrollBox = CreateFrame("Frame", nil, self, "WowScrollBoxList");

	self.ScrollBar = CreateFrame("EventFrame", nil, self, "MinimalScrollBar");
	self.ScrollBar:SetPoint("TOPLEFT", self.ScrollBox, "TOPRIGHT");
	self.ScrollBar:SetPoint("BOTTOMLEFT", self.ScrollBox, "BOTTOMRIGHT");

	local view = CreateScrollBoxListLinearView();

	view:SetFrameFactoryResetter(function(pool, frame, new)
		if not new then
			local elementData = frame:GetElementData();
			elementData:Hide();
		end
	end);

	view:SetElementExtentCalculator(function(dataIndex, elementData)
		return elementData:GetHeight();
	end);

	view:SetElementInitializer("Frame", function(frame, elementData)
		elementData:SetParent(frame);
		elementData:ClearAllPoints();
		elementData:SetPoint("TOPLEFT");
		elementData:Show();
	end);

	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, view);
end

function KSLMenuProxyMixin:ClearScrollLayout()
	self.ScrollBox:Hide();
	self.ScrollBar:Hide();
	self:ClearFixedSize();
end

function KSLMenuProxyMixin:InitScrollLayout(childWidth, maxScrollExtent)
	local left, top, right, bottom = securecallfunction(SecureGetInset, self);
	local scrollBarWidth = self.ScrollBar:GetWidth();
	self.ScrollBox:SetPoint("TOPLEFT", left, -top);
	self.ScrollBox:SetPoint("BOTTOMRIGHT", -(right + scrollBarWidth), bottom);

	local scrollBarPad = 10;
	local insetWidth = left + right;
	local insetHeight = top + bottom;
	local width = childWidth + insetWidth + scrollBarWidth + scrollBarPad;
	local height = maxScrollExtent + insetHeight;
	self:SetFixedSize(width, height);

	self.ScrollBox:Show();
	self.ScrollBar:Show();
end

function KSLMenuProxyMixin:SetMenuDescription(descriptionProxy)
	local menu = Proxies:ToPrivate(self);
	local description = Proxies:ToPrivate(descriptionProxy);
	menu:SetMenuDescription(description);
end

function KSLMenuProxyMixin:SendResponse(descriptionProxy, response)
	local menu = Proxies:ToPrivate(self);
	local description = Proxies:ToPrivate(descriptionProxy);
	menu:SendResponse(description, response);
end

function KSLMenuProxyMixin:Close()
	KSLMenu.GetManager():CloseMenu(self);
end

function KSLMenuProxyMixin:GetOwnerRegion()
	return self.ownerRegion;
end

local KSLMenuManagerMixin = CreateFromMixinsPrivate(ProxyConvertablePrivateMixin);

function KSLMenuManagerMixin:ProcessMouseEventLeaveData()
	if securecallfunction(ClearMouseLeaveEventData) then
		if not self:ContainsCursor() then
			self:CollapseMenusUntilLevel(self:GetRetainMenuLevel());
		end
	end
end

function KSLMenuManagerMixin:ProcessMouseEventEnterData()
	if not mouseEventEnterData then
		return;
	end

	local frame = mouseEventEnterData.frame;
	local level = mouseEventEnterData.level;
	mouseEventEnterData = nil;

	if frame:IsMouseOver() then
		self:CheckForSubmenu(frame, level);
	end
end

function KSLMenuManagerMixin:CancelMouseEventTimer()
	frameDummy:SetScript("OnUpdate", nil);
end

function KSLMenuManagerMixin:Init(proxy)
	local tags = ProxyConvertablePrivateMixin.Init(self, proxy, Proxies);
	tags[proxy] = "KSLMenuManagerMixin";

	self.menus = CreateSecureArray();
	self.frameFactory = CreateFrameFactory();

	self:SetRetainMenuLevel(0);

	self.mouseEventTimerCallback = function(frame, dt)
		if not securecallfunction(HasAnyMouseEventData) then
			return;
		end

		mouseEventTimeRemaining:Subtract(dt);

		if mouseEventTimeRemaining:GetValue() > 0 then
			return;
		end

		self:ProcessMouseEventLeaveData();
		self:ProcessMouseEventEnterData();

		self:CancelMouseEventTimer();
	end
end

function KSLMenuManagerMixin:RestartMouseEventTimer()
	mouseEventTimeRemaining:SetValue(.33);

	frameDummy:SetScript("OnUpdate", self.mouseEventTimerCallback);
end

function KSLMenuManagerMixin:ClearMouseEventData()
	mouseEventLeaveData = false;
	mouseEventEnterData = nil;

	self:CancelMouseEventTimer();
end

local function GetMenuDescriptionTag(tags, menu)
	local description = menu.menuDescription;
	local proxy = description:ToProxy();
	local tag = proxy:GetTag();
	if tag then
		table.insert(tags, tag);
	end
end

function KSLMenuManagerMixin:GetOpenMenuTags()
	local tags = {};
	for stackIndex, menu in self.menus:Enumerate() do
		securecallfunction(GetMenuDescriptionTag, tags, menu);
	end
	return tags;
end

function KSLMenuManagerMixin:GetOpenMenu()
	return self.menus:GetValue(1);
end

function KSLMenuManagerMixin:HandleESC()
	if self:IsAnyMenuOpen() then
		self:CloseMenus();
		return true;
	end
	return false;
end

function KSLMenuManagerMixin:HandleGlobalMouseEvent(buttonName, event)
	if event == "GLOBAL_MOUSE_DOWN" and (buttonName == "LeftButton" or buttonName == "RightButton") then
		if isEditorShown or isEditMenuShown then
			return false;
		end

		if not self:ContainsCursor() then
			self:CloseMenus();
			return true;
		end
	end
	return false;
end

function KSLMenuManagerMixin:ContainsCursor()
	for stackIndex, menu in self.menus:Enumerate() do
		if menu:ToProxy():IsMouseOver() then
			return true;
		end
	end
	return false;
end

function KSLMenuManagerMixin:CloseMenu(menu, closeReason)
	if not menu then
		return;
	end

	self:RemoveMenu(menu, closeReason or KSLMenuCloseReason.Unspecified);
end

function KSLMenuManagerMixin:CloseMenus()
	for stackIndex, menu in self.menus:EnumerateReverse() do
		self:CloseMenu(menu, KSLMenuCloseReason.CloseAll);
	end
end

function KSLMenuManagerMixin:RemoveMenu(menu, closeReason)
	if not menu then
		return;
	end

	if not self.menus:RemoveValue(menu) then
		return;
	end

	self:CollapseMenusUntilLevel(menu:GetLevel(), closeReason);

	local proxy = menu:ToProxy();

	
	
	menu.menuDescription:GetMenuReleasedCallbacks():ExecuteRange(function(index, onReleased)
		onReleased(proxy, closeReason);
	end);

	




	menu:Close(closeReason);

	



	Proxies:RemoveProxy(proxy);

	
	local data = self.disabledScrollRegionData;
	if data and data.menu == menu then
		data.region:SetScrollAllowed(true);
		self.disabledScrollRegionData = nil;
	end

	self.frameFactory:Release(proxy);

	if self.menus:IsEmpty() then
		self:ClearMouseEventData();
	end
end

function KSLMenuManagerMixin:FindMenu(menuDescription)
	return self.menus:FindInTableIf(function(menu)
		return menu.menuDescription == menuDescription;
	end);
end

function KSLMenuManagerMixin:IsAnyMenuOpen(menuDescription)
	return self.menus:HasValues();
end

function KSLMenuManagerMixin:IsMenuDescriptionOpen(menuDescription)
	return self:FindMenu(menuDescription) ~= nil;
end

function KSLMenuManagerMixin:IsMenuOpen(menu)
	return self.menus:Contains(menu);
end

function KSLMenuManagerMixin:CollapseMenusUntilLevel(level, closeReason)
	for stackIndex, menu in self.menus:EnumerateReverse() do
		if menu:GetLevel() > level then
			self:RemoveMenu(menu, closeReason);
		end
	end
end

function KSLMenuManagerMixin:GenerateSubmenu(menuDescription, level, relativeFrame)
	if self:IsMenuDescriptionOpen(menuDescription) then
		return;
	end

	self:CollapseMenusUntilLevel(level);

	self:GenerateSubmenuInternal(menuDescription, level + 1, relativeFrame);
end

function KSLMenuManagerMixin:EvaluateMenuOverflow(menu)
	local overflowHorizontal, overflowVertical = false, false;
	local menuParent = menu:GetParent();
	if (menu:GetLeft() < 0) or (menu:GetRight() > menuParent:GetRight()) then
		overflowHorizontal = true;
	end

	if (menu:GetTop() > menuParent:GetTop()) or (menu:GetBottom() < 0) then
		overflowVertical = true;
	end

	return overflowHorizontal, overflowVertical;
end


function KSLMenuManagerMixin:GenerateSubmenuInternal(menuDescription, level, relativeFrame)
	local function SetMenuPosition(menu)
		menu:SetPoint("TOPLEFT", relativeFrame, "TOPRIGHT");
	end

	local params = {};
	params.menuDescription = menuDescription;
	params.level = level;
	params.menuPositionFunc = SetMenuPosition;
	params.relativeFrame = relativeFrame;
	return self:GenerateMenuInternal(params);
end

local function ResetMenu(pool, frame, new)
	if not new then
		ReleasePrivateReference(frame);
	end

	frame:SetParent(nil);
	frame:SetToDefaults();

	
	frame:SetSize(1, 1);

	Pool_HideAndClearAnchors(pool, frame);
end

local function AcquireMenuFrame(menuManager)
	return menuManager.frameFactory:Create(nil, "KSLMenuTemplateBase", ResetMenu);
end

local function SecureGenerate(proxy, menuDescription)
	Mixin(proxy, menuDescription:GetMenuMixin());
	proxy:Generate();
end

function KSLMenuManagerMixin:AcquireMenu(params)
	local menuDescription = params.menuDescription;

	



	local proxy = securecallfunction(AcquireMenuFrame, self);
	
	proxy:SetID(1000);
	
	

	proxy:ClearScrollLayout();

	local menu = CreateFromMixinsPrivate(KSLMenuMixin);

	





	SetPrivateReference(proxy, menu);

	



	local permitOverwrite = true;
	menu:Init(self, proxy, permitOverwrite);

	



	securecallfunction(SecureGenerate, proxy, menuDescription);

	local parent = GetAppropriateTopLevelParent();

	


	local strata = "FULLSCREEN_DIALOG";
	local ownerRegion = params.ownerRegion;
	if ownerRegion and ownerRegion.GetFrameStrata then
		if ownerRegion:GetFrameStrata() == "TOOLTIP" then
			strata = "TOOLTIP";
		end
	end
	proxy.ownerRegion = ownerRegion;
	proxy.asContextMenu = params.asContextMenu;
	proxy:SetFrameStrata(strata);

	local window = parent:GetWindow();
	local anchor = params.anchor;
	if anchor then
		local relativeTo = anchor:GetRelativeTo();
		window = relativeTo:GetWindow();
	end

	if not window then
		local relativeFrame = params.relativeFrame;
		if relativeFrame then
			window = relativeFrame:GetWindow();
		end
	end

	if (not window) and ownerRegion then
		window = ownerRegion:GetWindow();
	end

	proxy:SetWindow(window);
	proxy:SetScale(parent:GetScale());

	



	proxy:SetClampedToScreen(false);

	return menu;
end

local function ExecuteMenuReponseCallbacks(menu, description)
	
	
	description:GetMenuResponseCallbacks():ExecuteRange(function(index, onMenuResponse)
		onMenuResponse(menu, description:ToProxy());
	end);
end

local function ReinitializeHierarchy(menu)
	while menu do
		menu:ReinitializeAll();
		menu = menu.parentMenu;
	end
end

local function SecureReinitializeAll(menu)
	menu:ReinitializeAll();
end

local function SecureReinitializeChildMenus(description)
	if description:HasElements() then
		for index, childElementDescription in description:EnumerateElementDescriptions() do
			local childMenu = childElementDescription.menu;
			if childMenu then
				childMenu:ReinitializeAll();
				break;
			end
		end
	end
end

local function CanSubmenuProxyRespond(description)
	local descriptionProxy = description:ToProxy();
	return descriptionProxy:ShouldRespondIfSubmenu();
end

function KSLMenuManagerMixin:AttributeRespond(menu, description, response)
	






	
	
	
	local canReinitializeHierarchy = true;
	local parentMenu = menu.parentMenu;

	if (response == nil) or (response == KSLMenuResponse.CloseAll) then
		
		
		local canCloseMenus = not description:HasElements();
		if not canCloseMenus then
			canCloseMenus = description:IsSubmenuDeactivated() or securecallfunction(CanSubmenuProxyRespond, description);
		end

		if canCloseMenus then
			self:CloseMenus();
		end
		canReinitializeHierarchy = false;
	elseif response == KSLMenuResponse.Close then
		self:CloseMenu(menu);
	elseif response == KSLMenuResponse.Refresh then
		
		securecallfunction(SecureReinitializeAll, menu);

		
		
		
		securecallfunction(SecureReinitializeChildMenus, description);
	elseif response == KSLMenuResponse.Open then
		
	end

	if canReinitializeHierarchy and parentMenu then
		securecallfunction(ReinitializeHierarchy, parentMenu);
		ReinitializeHierarchy(parentMenu);
	end

	
	
	
	ExecuteMenuReponseCallbacks(menu, description);
end

function KSLMenuManagerMixin:Respond(menu, description, response)
	MenuAttributeDelegate:SetAttribute("respond-menu", menu);
	MenuAttributeDelegate:SetAttribute("respond-description", description);
	MenuAttributeDelegate:SetAttribute("respond-response", response);
	MenuAttributeDelegate:SetAttribute("respond", true);
end




function KSLMenuManagerMixin:ForceOpenSubmenu(menu, description)
	if description:HasElements() then
		self:GenerateSubmenu(description, menu:GetLevel(), description.frame);
	end
end

function KSLMenuManagerMixin:CheckForSubmenu(frame, level)
	local descriptionProxy = frame:GetElementDescription();
	local description = Proxies:ToPrivate(descriptionProxy);
	if not self:IsMenuDescriptionOpen(description) then
		self:CollapseMenusUntilLevel(level);
	end

	if (frame:GetObjectType() ~= "Button" or frame:IsEnabled()) and description:CanOpenSubmenu() then
		self:GenerateSubmenu(description, level, frame);
	end
end

do
	local function GetRetainMenuLevel(menuManager)
		return menuManager.retainMenuLevel;
	end

	function KSLMenuManagerMixin:GetRetainMenuLevel()
		return securecall(GetRetainMenuLevel, self);
	end

	function KSLMenuManagerMixin:SetRetainMenuLevel(level)
		self.retainMenuLevel = level;
	end
end

function KSLMenuManagerMixin:SetEventLeaveData()
	mouseEventLeaveData = true;
	self:RestartMouseEventTimer();
end

function KSLMenuManagerMixin:SetEventEnterData(frame, menu, level)
	mouseEventEnterData = {frame = frame, menu = menu, level = level};

	self:RestartMouseEventTimer();
end

function KSLMenuManagerMixin:EnterFrame(frame, menu, level)
	self:SetEventEnterData(frame, menu, level);

	self:SetRetainMenuLevel(level);

	local descriptionProxy = frame:GetElementDescription();
	descriptionProxy:HandleOnEnter(frame);
end

function KSLMenuManagerMixin:LeaveFrame(frame, menu)
	self:SetEventLeaveData();

	local descriptionProxy = frame:GetElementDescription();
	descriptionProxy:HandleOnLeave(frame);
end

function KSLMenuManagerMixin:OnMenuEnter(level)
	self:SetRetainMenuLevel(level);
end

function KSLMenuManagerMixin:OnMenuLeave()
	self:SetEventLeaveData();
end

local function SecureTaggedMenuOpened(menuDescription)
	local proxy = menuDescription:ToProxy();
	local tag, contextData = proxy:GetTag();
	if tag then
		EventRegistry:TriggerEvent("KSLMenu.OpenMenuTag", tag, contextData);
	end
end

function KSLMenuManagerMixin:GenerateMenuInternal(params)
	local menuDescription = params.menuDescription;
	
	
	if not menuDescription:HasElements() then
		return nil;
	end

	local level = params.level;
	local menuPositionFunc = params.menuPositionFunc;

	local menu = self:AcquireMenu(params);
	menu.level = level;
	menu.parentDescription = menuDescription;
	menu.parentMenu = menuDescription.menu;

	





	
	menuDescription:GetMenuAcquiredCallbacks():ExecuteRange(function(index, onAcquired)
		onAcquired(menu:ToProxy());
	end);

	
	menuPositionFunc(menu:ToProxy());

	local function OnMouseDown(frame)
		
		self:ProcessMouseEventLeaveData();
		self:ClearMouseEventData();

		self:CheckForSubmenu(frame, menu:GetLevel());
	end

	local function OnEnter(frame)
		self:EnterFrame(frame, menu, menu:GetLevel());
	end

	local function OnLeave(frame)
		self:LeaveFrame(frame, menu);
	end

	securecallfunction(menu.Open, menu, menuDescription, OnMouseDown, OnEnter, OnLeave);

	local proxy = menu:ToProxy();

	
	
	
	
	local frameLevel;
	local ownerRegion = params.ownerRegion;
	if ownerRegion and ownerRegion.GetFrameLevel then
		local nineSliceLevel = 500;
		frameLevel = ownerRegion:GetFrameLevel() + nineSliceLevel;
	else
		frameLevel = 9500;
	end

	proxy:SetFrameLevel(frameLevel + menu:GetLevel());
	proxy:Show();

	proxy:SetScript("OnEnter", function(menuFrame)
		self:OnMenuEnter(menu:GetLevel());
	end);

	proxy:SetScript("OnLeave", function(menuFrame)
		self:OnMenuLeave();
	end);

	




	if ownerRegion and not params.ignoreOwner then
		proxy:SetScript("OnUpdate", function(dt)
			if not ownerRegion:IsVisible() then
				proxy:SetScript("OnUpdate", nil);
				self:CloseMenu(menu);
			end
		end);
	end

	self.menus:Insert(menu);

	



	if level == 1 then
		securecallfunction(self.DisableScrollableRegions, self, menu);
	end

	securecallfunction(SecureTaggedMenuOpened, menuDescription);

	return menu;
end

function KSLMenuManagerMixin:DisableScrollableRegions(menu)
	for index, focus in ipairs(GetMouseFoci()) do
		if self.disabledScrollRegionData ~= nil then
			break;
		end

		local region = focus;
		while region do
			if IsScrollController(region) or IsScrollingMessageFrame(region) then
				region:SetScrollAllowed(false);

				self.disabledScrollRegionData =
				{
					menu = menu,
					region = region,
				};

				break;
			end

			region = region:GetParent();
		end
	end
end

function KSLMenuManagerMixin:OpenMenuInternal(params)
	
	self:CloseMenus();

	local RootMenuLevel = 1;
	params.level = RootMenuLevel;

	
	self:SetRetainMenuLevel(RootMenuLevel);

	return self:GenerateMenuInternal(params);
end

function KSLMenuManagerMixin:OpenMenu(ownerRegion, menuDescription, anchor)
	local function SetMenuPosition(menuFrame)
		local clearAllPoints = true;
		anchor:SetPoint(menuFrame, clearAllPoints);
	end

	local params = {};
	params.ownerRegion = ownerRegion;
	params.anchor = anchor;
	params.menuDescription = menuDescription;
	params.menuPositionFunc = SetMenuPosition;
	return self:OpenMenuInternal(params);
end

function KSLMenuManagerMixin:OpenContextMenu(ownerRegion, menuDescription)
	



	assert(ownerRegion, "KSLMenuManagerMixin:OpenContextMenu(ownerRegion, menuDescription): ownerRegion was not provided.");

	local function SetMenuPosition(menuFrame)
		InputUtil.AnchorRegionToCursor(menuFrame, "TOPLEFT");
	end

	local params = {};
	params.asContextMenu = true;
	params.ownerRegion = ownerRegion;
	params.menuDescription = menuDescription;
	params.menuPositionFunc = SetMenuPosition;
	return self:OpenMenuInternal(params);
end

do
	local Funcs =
	{
		"HandleESC",
		"HandleGlobalMouseEvent",
	};

	local MenuManagerProxyMixin = CreateProxyMixin(Proxies, KSLMenuManagerMixin, Funcs);
	MenuManagerProxyMixin.__index = MenuManagerProxyMixin;

	function MenuManagerProxyMixin:GetOpenMenu()
		local menuManager = Proxies:ToPrivate(self);
		local menu = menuManager:GetOpenMenu();
		return menu and menu:ToProxy() or nil;
	end

	function MenuManagerProxyMixin:CloseMenu(menuProxy)
		local menuManager = Proxies:ToPrivate(self);
		local menu = Proxies:ToPrivate(menuProxy);
		menuManager:CloseMenu(menu);
	end

	function MenuManagerProxyMixin:CloseMenus()
		local menuManager = Proxies:ToPrivate(self);
		menuManager:CloseMenus();
	end

	function MenuManagerProxyMixin:IsAnyMenuOpen()
		local menuManager = Proxies:ToPrivate(self);
		return menuManager:IsAnyMenuOpen();
	end

	function MenuManagerProxyMixin:OpenMenu(ownerRegion, menuDescriptionProxy, anchor)
		local menuManager = Proxies:ToPrivate(self);
		local menuDescription = Proxies:ToPrivate(menuDescriptionProxy);
		local menu = menuManager:OpenMenu(ownerRegion, menuDescription, anchor);
		return menu and menu:ToProxy();
	end

	function MenuManagerProxyMixin:OpenContextMenu(region, menuDescriptionProxy)
		local menuManager = Proxies:ToPrivate(self);
		local menuDescription = Proxies:ToPrivate(menuDescriptionProxy);
		local menu = menuManager:OpenContextMenu(region, menuDescription);
		return menu and menu:ToProxy();
	end

	local function CreateMenuManager()
		local menuManager = CreateFromMixinsPrivate(KSLMenuManagerMixin);
		local menuManagerProxy = CreateProxy(menuManager, MenuManagerProxyMixin);
		menuManager:Init(menuManagerProxy);
		return menuManagerProxy;
	end

	local menuManagerProxy = CreateMenuManager();

	function KSLMenu.GetManager()
		return menuManagerProxy;
	end

	local function SecureCreateRootMenuDescription(menuMixin)
		assert(menuMixin, "CreateRootMenuDescription argument 'menuMixin' is required.");
		local menuDescription = {};
		setmetatable(menuDescription, KSLRootMenuDescriptionMixin);

		local proxy = CreateProxy(menuDescription, RootMenuDescriptionProxyMixin);
		menuDescription:Init(proxy, menuMixin);
		return menuDescription:ToProxy();
	end

	function KSLMenu.CreateRootMenuDescription(menuMixin)
		return securecallfunction(SecureCreateRootMenuDescription, menuMixin);
	end

	local function SecureCreateMenuElementDescription()
		local elementDescription = {};
		setmetatable(elementDescription, KSLMenuElementDescriptionMixin);

		local proxy = CreateProxy(elementDescription, MenuElementDescriptionProxyMixin);
		elementDescription:Init(proxy);
		return elementDescription:ToProxy();
	end

	function KSLMenu.CreateMenuElementDescription()
		return securecallfunction(SecureCreateMenuElementDescription);
	end

	





	local generatedDescriptions = {};

	local function SecureModifyMenu(ownerRegion, description, ...)
		local tag = description.tag;
		if not tag then
			return;
		end

		generatedDescriptions[tag] = {description, ownerRegion};

		ModifyMenuRegistry:TriggerEvent(tag, ownerRegion, description);
	end

	function KSLMenu.PopulateDescription(menuGenerator, ownerRegion, description, ...)
		securecallfunction(menuGenerator, ownerRegion, description, ...);
		securecallfunction(SecureModifyMenu, ownerRegion, description, ...);
	end

	function KSLMenu.ModifyMenu(tag, callback)
		assert(type(tag) == "string");

		local tbl = generatedDescriptions[tag];
		if tbl then
			local description = tbl[1];
			local ownerRegion = tbl[2];
			callback(ownerRegion, description, description.contextData);

			if KSLIsDropdownButtonIntrinsic(ownerRegion) then
				ownerRegion:SignalUpdate();
			end
		end

		local function Callback(subscriber, ownerRegion, description)
			callback(ownerRegion, description, description.contextData);
		end

		
		
		return ModifyMenuRegistry:RegisterCallbackWithHandle(tag, Callback);
	end

	function KSLMenu.GetOpenMenuTags()
		MenuAttributeDelegate:SetAttribute("get-open-menu-tags");
		return MenuAttributeDelegate:GetAttribute("get-open-menu-tags-result");
	end

	function KSLMenu.PrintOpenMenuTags()
		print(table.concat(KSLMenu.GetOpenMenuTags(), LIST_DELIMITER));
	end
end
