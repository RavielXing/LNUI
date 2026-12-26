local _, T = ...

local compat = CreateFrame("Frame")

local function RegisterTooltipWhitelist()
	local cimi = _G.CanIMogIt
	if type(cimi) ~= "table" then return false end
	local hookable = cimi.HookableTooltips
	if type(hookable) ~= "table" then return false end
	local tip = T.Tooltip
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

local whitelistDone = RegisterTooltipWhitelist()

compat:RegisterEvent("PLAYER_LOGIN")
if not whitelistDone then
	compat:RegisterEvent("ADDON_LOADED")
end

compat:SetScript("OnEvent", function(self, event, addonName)
	if event == "PLAYER_LOGIN" then
		RegisterTooltipWhitelist()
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
		RegisterTooltipWhitelist()
		TryWake()
	end
end)

local function RestoreExpansionDropdown(rankBar)
	local btn = rankBar and rankBar.ExpansionDropdownButton
	if not btn then return end
	local infos = C_TradeSkillUI and C_TradeSkillUI.GetChildProfessionInfos and C_TradeSkillUI.GetChildProfessionInfos()
	if infos and not (issecrettable and issecrettable(infos)) then
		btn:SetShown(#infos > 1)
	end
end
local function RefreshExpansionDropdowns()
	if not ProfessionsFrame then return end
	local craftingPage = ProfessionsFrame.CraftingPage
	if craftingPage then
		pcall(RestoreExpansionDropdown, craftingPage.RankBar)
	end
	local ordersPage = ProfessionsFrame.OrdersPage
	if ordersPage and ordersPage.OrderView then
		pcall(RestoreExpansionDropdown, ordersPage.OrderView.RankBar)
	end
end

local function RefreshGearSlotOverlays()
	if InCombatLockdown() then return end
	local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
	if not page or not page.InventorySlots or not ItemButtonMixin then return end
	for _, slot in ipairs(page.InventorySlots) do
		Mixin(slot, ItemButtonMixin)
		PaperDollItemSlotButton_Update(slot)
	end
end
local professionShowFrame = CreateFrame("Frame")
professionShowFrame:RegisterEvent("TRADE_SKILL_SHOW")
professionShowFrame:SetScript("OnEvent", function()
	C_Timer.After(0.1, RefreshExpansionDropdowns)
	C_Timer.After(0.5, RefreshExpansionDropdowns)
	C_Timer.After(0.1, RefreshGearSlotOverlays)
end)
local gearSlotFixFrame = CreateFrame("Frame")
gearSlotFixFrame:RegisterEvent("PLAYER_LOGIN")
gearSlotFixFrame:SetScript("OnEvent", function(self)
	self:UnregisterAllEvents()
	C_Timer.After(0, RefreshGearSlotOverlays)
end)

local function ApplyMotionFix()
	local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
	if not page or not page.SchematicForm then return end
	local createButton, createAllButton = page.CreateButton, page.CreateAllButton
	if not createButton or not createAllButton or page.dfpoMotionFix then return end
	page.dfpoMotionFix = true
	createButton:SetMotionScriptsWhileDisabled(true)
	createAllButton:SetMotionScriptsWhileDisabled(true)
end
ApplyMotionFix()
local motionFixFrame = CreateFrame("Frame")
motionFixFrame:RegisterEvent("TRADE_SKILL_SHOW")
motionFixFrame:SetScript("OnEvent", function(self)
	ApplyMotionFix()
	local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
	if page and page.dfpoMotionFix then
		self:UnregisterAllEvents()
	end
end)