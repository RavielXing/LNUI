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
