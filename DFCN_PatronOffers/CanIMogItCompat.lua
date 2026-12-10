local _, T = ...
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