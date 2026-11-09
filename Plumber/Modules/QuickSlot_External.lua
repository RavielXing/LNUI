
local _, addon = ...
local L = addon.L;
local API = addon.API;
local QuickSlot = addon.QuickSlot;
local GetSpellName = C_Spell.GetSpellName;








local CustomControllers = {};
local ControllerMixin = {};

function ControllerMixin:ShowQuickSlot(forceUpdate)
	if forceUpdate then
		QuickSlot.buttonData = nil;
	else
		if QuickSlot.buttonData == self and QuickSlot:IsShown() and (not QuickSlot.isClosing) then
			return
		end
	end
	QuickSlot:SetButtonData(self);
	QuickSlot:ShowUI();
	QuickSlot:SetHeaderText(self.title, true);
	QuickSlot:SetDefaultHeaderText(self.title);
end

function ControllerMixin:HideQuickSlot()
	QuickSlot:RequestCloseUI(self.key);
end

local function AddQuickSlotController(controller)
	local showError = controller.showError or false;

	if CustomControllers[controller] ~= nil then
		if showError then
			API.PrintMessage(L["QuickSlot Error 1"]);
		end
		return false
	end

	local valid = true;
	local requiredKeys = {
		"key", "buttons", "developerInfo",
	};

	for _, k in ipairs(requiredKeys) do
		if not controller[k] then
			valid = false;
			API.PrintMessage(L["QuickSlot Error 2"]:format(k));
		end
	end

	if not valid then return end;

	for c in pairs(CustomControllers) do
		if c.key == controller.key then
			API.PrintMessage(L["QuickSlot Error 3"]:format(controller.key));
			return false
		end
	end

	CustomControllers[controller] = true;
	API.Mixin(controller, ControllerMixin);
	controller.systemName = controller.key;

	for _, v in ipairs(controller.buttons) do
		if v.spellID then   
			GetSpellName(v.spellID);
		end
	end

	return true
end

PlumberAPI_AddQuickSlotController = AddQuickSlotController;
