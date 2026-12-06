local frameDummy = CreateFrame("Frame");
local frameFactory = CreateFrameFactory();

local function PoolReset(pool, region, new)
	region:SetToDefaults();

	
	region:Hide();
end

local function TemplatePoolReset(pool, region, new, template)
	PoolReset(pool, region, new);

	
	
	
	
	local cache = frameFactory:GetTemplateInfoCache();
	local templateInfo = cache:GetTemplateInfo(template);
	local width, height = templateInfo.width, templateInfo.height;
	if width ~= 0 and height ~= 0 then
		region:SetSize(width, height);
	end
end

local texturePool = CreateTexturePool(frameDummy, "ARTWORK", 7, nil, PoolReset);
local fontStringPool = CreateFontStringPool(frameDummy, "ARTWORK", 7, nil, PoolReset);

local function AcquireFrame(compositor, parent, frameTypeOrTemplate, resetFunc)
	local frame, new = frameFactory:Create(parent, frameTypeOrTemplate, resetFunc);
	table.insert(compositor.attachments, frame);

	
	frame:SetParent(parent);
	
	
	frame:SetFrameStrata(parent:GetFrameStrata());
	frame:Show();

	return frame;
end





local function SetRegionToDefaults(region)
	region:SetToDefaults();

	
	
	region:SetSize(1,1);
end

local function SetTextureToDefaults(texture)
	SetRegionToDefaults(texture);

	texture:SetDrawLayer("ARTWORK");
end

local function SetFontStringToDefaults(fontString)
	SetRegionToDefaults(fontString);

	fontString:SetFontObject("GameFontHighlight");
	fontString:SetTextColor(1,1,1,1);
	fontString:SetWidth(150);
	fontString:SetMaxLines(1);
	fontString:SetJustifyH("LEFT");
	fontString:SetJustifyV("MIDDLE");
end

local function SetFrameToDefaults(frame)
	SetRegionToDefaults(frame);
end

local function SetButtonToDefaults(button)
	SetFrameToDefaults(button);
end

local function SetCheckButtonToDefaults(checkButton)
	SetButtonToDefaults(checkButton);
end

local function SetStatusBarToDefaults(statusBar)
	SetFrameToDefaults(statusBar);

	statusBar:SetColorFill(1,1,1,1);
end

local function SetEditBoxToDefaults(editBox)
	SetFrameToDefaults(editBox);

	editBox:SetFontObject("GameFontHighlight");
	editBox:SetTextColor(1,1,1,1);
	editBox:SetWidth(150);
end

local originalMetatables = {};

local function SetOriginalMetatable(region)
	local objType = region:GetObjectType();
	originalMetatables[objType] = getmetatable(region);
	region:Hide();
end

local configurationTbls = {};
local defaultConfigurationTbl = nil;

do
	local function CreateConfigurationTbl(defaultFunc, factory, disallowedFunctions, redirectFunctions)
		return {
			defaultFunc = defaultFunc, 
			factory = factory,
			disallowedFunctions = disallowedFunctions,
			redirectFunctions = redirectFunctions,
		};
	end

	local function SetupConfigurationTbl(objType, defaultFunc, factory, disallowedFunctions, redirectFunctions)
		configurationTbls[objType] = CreateConfigurationTbl(defaultFunc, factory, disallowedFunctions, redirectFunctions);
	end

	local function NewTicker(compositor, parent, timeSeconds, callback)
		return compositor:NewTicker(parent, timeSeconds, callback);
	end

	local function AttachTexture(compositor, parent)
		return compositor:AttachTexture(parent);
	end
	
	local function AttachFontString(compositor, parent)
		return compositor:AttachFontString(parent);
	end
	
	local function AttachFrame(compositor, parent, frameType)
		return compositor:AttachFrame(parent, frameType);
	end
	
	local function AttachTemplate(compositor, parent, template)
		return compositor:AttachTemplate(parent, template);
	end

	local regionRedirectFunctions = 
	{
	};

	
	local frameRedirectFunctions = 
	{
		["NewTicker"] = NewTicker,
		["AttachTexture"] = AttachTexture,
		["AttachFontString"] = AttachFontString,
		["AttachFrame"] = AttachFrame,
		["AttachTemplate"] = AttachTemplate,
	};

	local regionDisallowedFunctions = tInvert(
	{
	});
	
	local fontStringDisallowedFunctions = tInvert(
	{
		"SetFont",
	});

	




	local frameDisallowedFunctions = tInvert(
	{
		"SetForbidden",
		"CreateTexture",
		"CreateMaskTexture",
		"CreateFontString",
		"CreateAnimationGroup",
		"CreateLine",
	});
	
	SetOriginalMetatable(frameDummy:CreateTexture());
	SetOriginalMetatable(frameDummy:CreateFontString());
	SetOriginalMetatable(frameDummy);
	SetOriginalMetatable(CreateFrame("Button"));
	SetOriginalMetatable(CreateFrame("CheckButton"));
	SetOriginalMetatable(CreateFrame("StatusBar"));
	SetOriginalMetatable(CreateFrame("EditBox"));

	defaultConfigurationTbl = CreateConfigurationTbl(SetFrameToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
	
	



	SetupConfigurationTbl("Texture", SetTextureToDefaults, texturePool, regionDisallowedFunctions, regionRedirectFunctions);
	SetupConfigurationTbl("FontString", SetFontStringToDefaults, fontStringPool, fontStringDisallowedFunctions, regionRedirectFunctions);
	SetupConfigurationTbl("Frame", SetFrameToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
	SetupConfigurationTbl("Button", SetButtonToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
	SetupConfigurationTbl("CheckButton", SetCheckButtonToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
	SetupConfigurationTbl("StatusBar", SetStatusBarToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
	SetupConfigurationTbl("EditBox", SetEditBoxToDefaults, frameFactory, frameDisallowedFunctions, frameRedirectFunctions);
end

local function GetConfigurationTbl(region)
	local objType = region:GetObjectType();
	return configurationTbls[objType] or defaultConfigurationTbl;
end

local function GetDefaultFunc(region)
	return GetConfigurationTbl(region).defaultFunc;
end

local function GetConfigFunc(region)
	return GetConfigurationTbl(region).configFunc;
end

local function GetFactory(region)
	return GetConfigurationTbl(region).factory;
end

local function GetOriginalMetatable(region)	
	local objType = region:GetObjectType();
	if not originalMetatables[objType] then
		SetOriginalMetatable(region);
	end

	return originalMetatables[objType];
end

local function RestoreOriginalMetatable(region)
	setmetatable(region, GetOriginalMetatable(region));
end

local function ConfigureMetatable(compositor, region)
	local configTbl = GetConfigurationTbl(region);
	local originalMetatable = GetOriginalMetatable(region);
	local disallowedFunctions = configTbl.disallowedFunctions;
	local redirectFunctions = configTbl.redirectFunctions;

	




	local values = {};

	local metatable = 
	{
		__index = function(tbl, key)
			if disallowedFunctions[key] then
				assertsafe(false, string.format("Use of function '%s' is disallowed. (Index)", key));
				return function()
					assertsafe(false, string.format("Use of function '%s' is disallowed (Call).", key));
				end
			end

			



			local value = values[key];
			if value ~= nil then
				return value;
			end
			
			




			local originalValue = rawget(region, key);
			if originalValue ~= nil then
				rawset(values, key, originalValue);
				return originalValue;
			end

			
			return originalMetatable.__index[key];
		end,

		__newindex = values,
	};

	
	for key, func in pairs(redirectFunctions) do
		values[key] = function(...)
			
			
			return func(compositor, ...);
		end;
	end

	
	setmetatable(region, metatable);

	table.insert(compositor.replacedMetatables, region);

	return region;
end

KSLCompositorMixin = {};

do 
	

















	
	function KSLCompositorMixin:Init(target)
		self.replacedMetatables = {};
		self.attachments = {};
		self.target = target;
	
		ConfigureMetatable(self, target);

		




		
	end
end

function KSLCompositorMixin:GetBase()
	return self.target;
end

function KSLCompositorMixin:ClearTicker()
	if self.ticker then
		self.ticker:Cancel();
		self.ticker = nil;
	end
end

function KSLCompositorMixin:NewTicker(parent, timeSeconds, callback)
	self:ClearTicker();
	self.ticker = C_Timer.NewTicker(timeSeconds, callback);
end

local function Configure(compositor, region, parent)
	local defaultFunc = GetDefaultFunc(region);
	defaultFunc(region);

	ConfigureMetatable(compositor, region);
end

function KSLCompositorMixin:CreateWithPool(parent, pool, defaultFunc, configFunc)
	local region = pool:Acquire();
	table.insert(self.attachments, region);

	region:SetParent(parent);

	



	Configure(self, region, parent);

	region:Show();

	return region;
end

function KSLCompositorMixin:AttachTexture(parent)
	return self:CreateWithPool(parent, texturePool);
end

function KSLCompositorMixin:AttachFontString(parent)
	return self:CreateWithPool(parent, fontStringPool);
end

function KSLCompositorMixin:AttachFrame(parent, frameType)
	local frame = AcquireFrame(self, parent, frameType, PoolReset);
	Configure(self, frame, parent);
	return frame;
end







function KSLCompositorMixin:AttachTemplate(parent, template)
	
	
	
	
	local function Reset(pool, region, new)
		TemplatePoolReset(pool, region, new, template);
	end
	return AcquireFrame(self, parent, template, Reset);
end

local function ReleaseAttachments(compositor)
	for index, region in ipairs(compositor.attachments) do
		local factory = GetFactory(region);
		factory:Release(region);
	end

	compositor.attachments = {};
end

function KSLCompositorMixin:Clear()
	self:ClearTicker();

	for index, region in ipairs(self.replacedMetatables) do
		if region ~= self.target then
			RestoreOriginalMetatable(region);
		end
	end

	ReleaseAttachments(self);

	self.attachments = {};
	self.replacedMetatables = {self.target};
end

local function SecureDetach(compositor)
	compositor:ClearTicker();
	
	for index, region in ipairs(compositor.replacedMetatables) do
		RestoreOriginalMetatable(region);
	end
	compositor.replacedMetatables = {};

	ReleaseAttachments(compositor);
end

function KSLCompositorMixin:Detach()
	securecallfunction(SecureDetach, self);
end

KSLCompositorMixin.__index = KSLCompositorMixin;

function KSLCreateCompositor(target)
	local tbl = {};
	setmetatable(tbl, KSLCompositorMixin);
	tbl:Init(target);
	return tbl;
end
