------------------------------------------------------------
-- Registry.lua
--
-- Abin
-- 2011/11/13
--
-- 按钮注册与启用: 按钮清单、开关落地、按key查按钮
------------------------------------------------------------

local type = type
local tinsert = tinsert
local ipairs = ipairs

local _, addon = ...

-- 按钮禁用/启用: Disable()/Enable()只在状态真跳变时才走OnEnable脚本,
-- 登录时按钮都是"从没被禁用过"的, 得显式InvokeMethod把事件和属性挂上
function addon:ApplyButtonEnabled(button, enabled)
	if not button then return end
	if not enabled then
		button:Disable()
	elseif button:IsEnabled() then
		button:InvokeMethod("OnEnable")
	else
		button:Enable()
	end
end

-- 面板改按钮开关的唯一入口: 存显式值(用户动过的按钮不再跟默认走), 状态立即落地
-- enabled传nil = 清掉记录, 回到默认表那一档(方案把这项退回默认时用)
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

-- 旧名: disabled传nil同样是清记录
function addon:SetButtonDisabled(key, disabled)
	if disabled == nil then
		return self:SetButtonEnabled(key, nil)
	end
	return self:SetButtonEnabled(key, not disabled)
end

local actionButtons = {}
addon.actionButtons = actionButtons

-- 登录后统一落地一遍: 默认表的开关和玩家自己的开关都在这里生效(重载不会再把按钮放出来)
-- 得写在actionButtons声明之后: local在声明之前读不到, 会读到同名全局(nil)
function addon:ApplyButtonEnabledStates()
	for i = 1, #actionButtons do
		local button = actionButtons[i]
		addon:ApplyButtonEnabled(button, addon:IsButtonEnabled(button.key))
	end
end

-- 按钮间距: 除第一个外, 每个按钮的y偏移等于间距
function addon:SetButtonSpacing(spacing)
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

		-- 按钮基本都是插件文件加载期创建的, 那时存档还没就绪, 状态先不动,
		-- 等ADDON_LOADED之后由ApplyButtonEnabledStates统一落地;
		-- 之后再创建的按钮(比如物品扫描出来的)在这里就地定状态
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