
local type = type
local tinsert = tinsert
local ipairs = ipairs
local InCombatLockdown = InCombatLockdown

local _, addon = ...

function addon:ApplyButtonEnabled(button, enabled)
	if not button then return end
	if InCombatLockdown() then
		button.pendingEnabled = enabled and true or false
		return
	end
	button.pendingEnabled = nil
	if not enabled then
		button:Disable()
	elseif button:IsEnabled() then
		button:InvokeMethod("OnEnable")
	else
		button:Enable()
	end
end

function addon:SetButtonEnabled(key, enabled)
	if enabled ~= nil then
		enabled = enabled and true or false
		self:SaveData("enabledb", key, enabled)
	else
		self:SaveData("enabledb", key, nil)
		enabled = self:IsButtonEnabled(key)
	end
	self:ApplyButtonEnabled(self:GetButton(key), enabled)
end

function addon:SetButtonDisabled(key, disabled)
	if disabled == nil then
		return self:SetButtonEnabled(key, nil)
	end
	return self:SetButtonEnabled(key, not disabled)
end

local actionButtons = {}
addon.actionButtons = actionButtons

function addon:ApplyButtonEnabledStates()
	for i = 1, #actionButtons do
		local button = actionButtons[i]
		addon:ApplyButtonEnabled(button, addon:IsButtonEnabled(button.key))
	end
end

function addon:ApplyPendingButtonStates()
	if InCombatLockdown() then return end
	if self.pendingSpacing ~= nil then
		self:SetButtonSpacing(self.pendingSpacing)
	end
	for i = 1, #actionButtons do
		local button = actionButtons[i]
		if button.pendingEnabled ~= nil then
			self:ApplyButtonEnabled(button, button.pendingEnabled)
		end
	end
end

function addon:SetButtonSpacing(spacing)
	if InCombatLockdown() then
		self.pendingSpacing = spacing
		return
	end
	self.pendingSpacing = nil
	for i = 2, #actionButtons do
		local button = actionButtons[i]
		button:SetAttribute("spacing", spacing)
		if button:IsShown() then
			local point, relativeTo, relativePoint, xOffset, yOffset = button:GetPoint(1)
			if yOffset ~= -spacing then
				button:ClearAllPoints()
				button:SetPoint(point, relativeTo, relativePoint, xOffset, -spacing)
			end
		end
	end
end

function addon:CreateActionButton(key, category, title, duration, ...)
	local button = self.templates.CreateActionButton(key, category, title, duration, ...)
	if button then
		tinsert(actionButtons, button)
		if(self._163_AddToggleOption) then
			self:_163_AddToggleOption(button)
		end

		if self.enabledb then
			self:ApplyButtonEnabled(button, self:IsButtonEnabled(key))
		end

		return button
	end
end

function addon:GetNumButtons()
	return #actionButtons
end

function addon:GetButton(index)
	if type(index) == "string" then
		for _, button in ipairs(actionButtons) do
			if button.key == index then
				return button
			end
		end
	else
		return actionButtons[index]
	end
end