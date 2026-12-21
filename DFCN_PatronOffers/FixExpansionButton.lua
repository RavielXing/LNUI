local hooked = {}
local function RestoreExpansionDropdown(rankBar)
	local btn = rankBar and rankBar.ExpansionDropdownButton
	if not btn then return end
	local infos = C_TradeSkillUI and C_TradeSkillUI.GetChildProfessionInfos and C_TradeSkillUI.GetChildProfessionInfos()
	if infos and not (issecrettable and issecrettable(infos)) then
		btn:SetShown(#infos > 1)
	end
end
local function SafeRestoreExpansionDropdown(rankBar)
	pcall(RestoreExpansionDropdown, rankBar)
end
local function HookRankBar(rankBar)
	if not rankBar or hooked[rankBar] then return end
	if type(rankBar.Update) ~= "function" then return end
	hooked[rankBar] = true
	hooksecurefunc(rankBar, "Update", SafeRestoreExpansionDropdown)
	SafeRestoreExpansionDropdown(rankBar)
end
if ProfessionsFrame then
	if ProfessionsFrame.CraftingPage then HookRankBar(ProfessionsFrame.CraftingPage.RankBar) end
	local ordersPage = ProfessionsFrame.OrdersPage
	if ordersPage and ordersPage.OrderView then HookRankBar(ordersPage.OrderView.RankBar) end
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
if ProfessionsFrame then
	ProfessionsFrame:HookScript("OnShow", function()
		C_Timer.After(0.1, RefreshGearSlotOverlays)
	end)
end
local gearSlotFixFrame = CreateFrame("Frame")
gearSlotFixFrame:RegisterEvent("PLAYER_LOGIN")
gearSlotFixFrame:SetScript("OnEvent", function(self)
	self:UnregisterAllEvents()
	C_Timer.After(0, RefreshGearSlotOverlays)
end)
