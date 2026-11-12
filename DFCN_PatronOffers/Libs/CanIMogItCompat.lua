local _, T = ...

--[[
	本文件只做与 CanIMogIt 的对接，不改动本插件任何界面元素，共两件事：

	A. 提示框
	   CanIMogIt 写提示时有一份“允许写入的提示框名单”(CanIMogIt.HookableTooltips)，
	   按提示框 GetName() 精确匹配，里面只有 GameTooltip、ItemRefTooltip 等固定名字。
	   本插件所有物品图标用 NotGameTooltip 显示提示，名字不在名单里就被直接跳过，
	   所以订单列表里的物品图标看不到幻化行。这里把它登记进名单即可。

	B. 配方列表行首图标
	   CanIMogIt 的配方列表图标(Overlay/Tradeskill.lua)只初始化一次：监听
	   ADDON_LOADED，且仅在 addonName == "Blizzard_Professions" 时执行，
	   初始化里还有 `if not scrollFrame` 保护，错过就没有第二次机会。
	   本插件 toc 写了 Dependencies: Blizzard_Professions，登录阶段就把该插件强制加载，
	   时间早于 CanIMogIt 注册监听，于是 CanIMogIt 永远收不到这个事件，
	   配方列表行首的幻化图标(✗ 等)就再也不会出现。
	   这里在登录后替它补发一次同样的事件，走它自己的初始化，不复制其图标逻辑；
	   因为它内部有 `if not scrollFrame` 保护，补发多次也不会重复挂钩。

	CanIMogIt 没装/没启用时，以上两步都静默跳过。
]]

local compat = CreateFrame("Frame")

local function RegisterNotGameTooltip()
	local cimi = _G.CanIMogIt
	if type(cimi) ~= "table" then return false end
	local hookable = cimi.HookableTooltips
	if type(hookable) ~= "table" then return false end
	local tip = T.NotGameTooltip
	if not tip then return false end
	local name = tip.GetName and tip:GetName()
	if not name then return false end
	if not hookable[name] then
		hookable[name] = 1
	end
	return true
end

local function WakeTradeskillOverlay()
	local cimi = _G.CanIMogIt
	if type(cimi) ~= "table" then return false end
	local ef = cimi.eventFrame
	if not ef or not ef.GetScript then return false end
	local onEvent = ef:GetScript("OnEvent")
	if not onEvent then return false end
	local pf = _G.ProfessionsFrame
	if not pf then return false end
	local page = pf.CraftingPage
	if not page or not page.RecipeList then return false end
	pcall(onEvent, ef, "ADDON_LOADED", "Blizzard_Professions")
	return true
end

local function StopListening()
	compat:UnregisterAllEvents()
	compat:SetScript("OnEvent", nil)
end

local function TryWake()
	if WakeTradeskillOverlay() then
		StopListening()
		return true
	end
	return false
end

local whitelistDone = RegisterNotGameTooltip()

compat:RegisterEvent("PLAYER_LOGIN")
if not whitelistDone then
	compat:RegisterEvent("ADDON_LOADED")
end

compat:SetScript("OnEvent", function(self, event, addonName)
	if event == "PLAYER_LOGIN" then
		RegisterNotGameTooltip()
		if type(_G.CanIMogIt) ~= "table" then
			StopListening()
			return
		end
		-- 专业窗口对象万一还没建好，等它打开时再补一次
		if not TryWake() then
			self:RegisterEvent("TRADE_SKILL_SHOW")
		end
		return
	end
	if event == "TRADE_SKILL_SHOW" then
		TryWake()
		return
	end
	if event == "ADDON_LOADED" and addonName == "CanIMogIt" then
		RegisterNotGameTooltip()
		TryWake()
	end
end)
