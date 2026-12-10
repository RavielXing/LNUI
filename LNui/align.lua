local LoadAddOn = LoadAddOn or C_AddOns.LoadAddOn

SlashCmdList["RELOADUI"] = function() ReloadUI() end
SLASH_RELOADUI1 = "/rl"
SLASH_RELOADUI2 = "/aa"
hooksecurefunc(StaticPopupDialogs["DELETE_GOOD_ITEM"],"OnShow",function(s) s:GetEditBox():SetText(DELETE_ITEM_CONFIRM_STRING) end)
hooksecurefunc(StaticPopupDialogs["DELETE_GOOD_QUEST_ITEM"],"OnShow",function(s) s:GetEditBox():SetText(DELETE_ITEM_CONFIRM_STRING) end)
SLASH_EA1 = "/ab"
local f

SlashCmdList["EA"] = function()

	if f then
		if f:IsVisible() then f:Hide() else f:Show() end
	else
		f = CreateFrame('Frame', nil, UIParent)
		f:SetAllPoints(UIParent)
		local w = GetScreenWidth() / 64
		local h = GetScreenHeight() / 36

		for i = 0, 64 do
			local t = f:CreateTexture(nil, 'BACKGROUND')

			if i == 32 then
				t:SetColorTexture(1, 0, 0, 0.5)
			else
				t:SetColorTexture(0, 0, 0, 0.5)
			end

			t:SetPoint('TOPLEFT', f, 'TOPLEFT', i * w - 1, 0)
			t:SetPoint('BOTTOMRIGHT', f, 'BOTTOMLEFT', i * w + 1, 0)
		end

		for i = 0, 36 do
			local t = f:CreateTexture(nil, 'BACKGROUND')

			if i == 18 then
				t:SetColorTexture(1, 0, 0, 0.5)
			else
				t:SetColorTexture(0, 0, 0, 0.5)
			end

			t:SetPoint('TOPLEFT', f, 'TOPLEFT', 0, -i * h + 1)
			t:SetPoint('BOTTOMRIGHT', f, 'TOPRIGHT', 0, -i * h - 1)
		end
	end
end

local clear = CreateFrame("Button", "AddUISaveButton", PVEFrame.NineSlice, "UIPanelButtonTemplate")
clear:SetText(LOCALE_zhCN and "宏伟宝库奖励" or "宏偉寶庫獎勵")
clear:SetWidth(110)
clear:SetHeight(22)
clear:SetPoint("TOPLEFT", 57, 0)
clear:SetScript("OnClick", function()

	if (WeeklyRewardsFrame and WeeklyRewardsFrame:IsShown()) then
	HideUIPanel(WeeklyRewardsFrame);
	else
	LoadAddOn("Blizzard_WeeklyRewards"); WeeklyRewardsFrame:Show()
	end
end)
