

local _, addon = ...
local API = addon.API;


local MODULE_ENABLED;

local SubModules = {};

local function AddSubModule(subModule)
	table.insert(SubModules, subModule);

	subModule.callback = function()
		if not subModule.loaded then
			subModule.loaded = true;
			subModule.Init();
		end
	end
end


local CursorWatcher = CreateFrame("Frame");
do	
	CursorWatcher:Hide();
	CursorWatcher.checkFuncs = {};
	CursorWatcher.IsControlKeyDown = IsControlKeyDown;

	function CursorWatcher:OnUpdate(elapsed)
		self.t = self.t + elapsed;
		if self.t >= 0.1 then
			self.t = 0;
			self.anyShown = false;
			self.anyItem = false;
			local isShown, hasItem;

			for _, func in ipairs(self.checkFuncs) do
				isShown, hasItem = func();
				if isShown then
					self.anyShown = true;
				end

				if hasItem then
					self.anyItem = true;
					break
				end
			end

			if self.anyItem and IsControlKeyDown() then
				self.cusorChanged = true;
				SetCursor("INSPECT_CURSOR");
			elseif self.cusorChanged then
				self.cusorChanged = nil;
				ResetCursor();
			end

			if not self.anyShown then
				self:SetScript("OnUpdate", nil);
				self:Hide();
			end
		end
	end

	function CursorWatcher:AddCheckFunc(f)
		table.insert(self.checkFuncs, f);
	end

	function CursorWatcher:Start()
		self.t = -0.5;
		self:SetScript("OnUpdate", self.OnUpdate);
		self:Show();
	end
end


local function SharedButton_OnShow()
	if MODULE_ENABLED then
		CursorWatcher:Start();
	end
end


do	
	local SubModule = {};
	SubModule.frameName = "ItemInteractionFrame";

	local function GetOutputItemLink()
		local info = C_TooltipInfo.GetItemInteractionItem();
		if info and info.hyperlink then
			return info.hyperlink
		end
	end

	local function OutputSlot_OnClick(self, button)
		if not MODULE_ENABLED then return end;

		if IsModifiedClick() then
			local itemLink = GetOutputItemLink();
			if itemLink then
				if API.CheckAndDisplayErrorIfInCombat() then
					return
				end

				API.HandleModifiedItemClick(itemLink);
			end

		end
	end

	local function OutputSlot_RefreshIcon()
		if not MODULE_ENABLED then return end;
		if DressUpFrame:IsShown() then
			local itemLink = GetOutputItemLink();
			if itemLink then
				DressUpLink(itemLink);
			end
		end
	end

	function SubModule.Init()
		local key = "ItemInteractionFrame.ItemConversionFrame.ItemConversionOutputSlot";
		local outputSlot = API.GetGlobalObject("ItemInteractionFrame.ItemConversionFrame.ItemConversionOutputSlot");
		if outputSlot then
			outputSlot:HookScript("OnClick", OutputSlot_OnClick);
			outputSlot:HookScript("OnShow", SharedButton_OnShow);
			hooksecurefunc(outputSlot, "RefreshIcon", OutputSlot_RefreshIcon);

			local function IsItemButton()
				local isShown, hasItem;
				if outputSlot:IsVisible() then
					isShown = true;
					hasItem = outputSlot:IsMouseMotionFocus() and ItemInteractionFrame.itemLocation ~= nil
				else
					isShown = false;
					hasItem = false;
				end
				return isShown, hasItem
			end

			CursorWatcher:AddCheckFunc(IsItemButton);

			local inputSlot = API.GetGlobalObject("ItemInteractionFrame.ItemConversionFrame.ItemConversionInputSlot");
			if inputSlot then
				inputSlot:HookScript("OnClick", function()
					GameTooltip:Hide();
				end);
			end
		else
			error("Fail to find: "..key);
		end
	end

	AddSubModule(SubModule);
end


do
	local function EnableModule(state)
		if state and not MODULE_ENABLED then
			MODULE_ENABLED = true;
			for _, subModule in ipairs(SubModules) do
				addon.BlizzardFrameUtil:AddFrameModifier(subModule.frameName, subModule.callback);
			end
		elseif (not state) and MODULE_ENABLED then
			MODULE_ENABLED = false;
			for _, subModule in ipairs(SubModules) do
				addon.BlizzardFrameUtil:RemoveFrameModifier(subModule.frameName, subModule.callback);
			end
		end
	end

	local moduleData = {
		name = addon.L["ModuleName CatalystUI"],
		dbKey = "CatalystUI",
		description = addon.L["ModuleDescription CatalystUI"],
		toggleFunc = EnableModule,
		categoryID = 3,
		moduleAddedTime = 1774400000,
		categoryKeys = {
			"Collection",
		},
		searchTags = {
			"Transmog",
		},
		consultant = 2,
	};

	addon.ControlCenter:AddModule(moduleData);
end

