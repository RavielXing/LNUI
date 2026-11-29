local IsAddOnLoaded = IsAddOnLoaded or C_AddOns.IsAddOnLoaded
local O = tdDropDown_Option

O.Menu = false
O.MAX = 25
O.autoAuction = true
O.autoMail = true

do
	local mail = {
		profile = "SendMailNameEditBox",
		over = true,
		hook = function()
			if SendMailNameEditBoxButton and SendMailNameEditBox then
				SendMailNameEditBoxButton:ClearAllPoints()
				SendMailNameEditBoxButton:SetPoint("RIGHT", SendMailNameEditBox, "RIGHT", -76, 0)--lnui
			end
			hooksecurefunc("SendMail", function(...) tdHookSendMail(...) end)
		end,
	}
	tdCreateDropDown(mail)
end

function tdHookSendMail(recipient)
	if not O.autoMail then return end
	tdInsertValueIfNotExist("SendMailNameEditBox", recipient)
end

do
	local ah = {
		profile = "BrowseName",
		event = "ADDON_LOADED",
		short = true,
		func = function(arg1) return arg1 == "Blizzard_AuctionHouseUI" end,
		click = function()
			if AuctionHouseFrame and AuctionHouseFrame.SearchBar then
				AuctionHouseFrame.SearchBar:StartSearch()
			end
		end,
		hook = function()
			hooksecurefunc(AuctionHouseFrame.SearchBar, "StartSearch", function() tdHookAuctionSearch() end)
		end,
	}
	tdCreateDropDown(ah)
end

function tdHookAuctionSearch()
	if not O.autoAuction then return end

	local box = AuctionHouseFrame and AuctionHouseFrame.SearchBar and AuctionHouseFrame.SearchBar.SearchBox
	if not box or not box:IsVisible() then return end

	tdInsertValueIfNotExist("BrowseName", box:GetText())
end

do
	tdCreateDropDown({
		profile = "EncounterJournalSearchBox",
		event = "ADDON_LOADED",
		short = true,
		func = function(arg1) return arg1 == "Blizzard_EncounterJournal" end,
		hook = function()
			local point, relativeTo, relativePoint, xOffset, yOffset = EncounterJournalSearchBox:GetPoint()
			if point and point:find("RIGHT") and relativeTo then
				EncounterJournalSearchBox:SetPoint(point, relativeTo, relativePoint, xOffset - 19, yOffset)
			end
			local width = EncounterJournalSearchBox:GetWidth()
			if width and width > 40 then
				EncounterJournalSearchBox:SetWidth(width - 19)
			end
		end,
		click = function()
			C_Timer.After(0, function()
				local searchButton = EncounterJournalSearchBoxSearchButton1
				if searchButton and searchButton:IsVisible() then
					searchButton:Click()
				end
			end)
		end,
	})
end

do
	tdCreateDropDown({
		profile = "AchievementFrame.SearchBox",
		event = "ADDON_LOADED",
		short = true,
		func = function(arg1) return arg1 == "Blizzard_AchievementUI" end,
	})
end

do
	tdCreateDropDown({
		profile = "BagItemSearchBox",
		short_hook = true,
	})
end

do
	tdCreateDropDown({
		profile = "FriendsFrameBattlenetFrame.BroadcastFrame.EditBox",
		over = true,
		click = function()
			FriendsFrameBattlenetFrame.BroadcastFrame:SetBroadcast()
		end,
	})
end

do
	local collectionLoaded = function(arg1) return arg1 == "Blizzard_Collections" or IsAddOnLoaded("Blizzard_Collections") end

	tdCreateDropDown({
		profile = "MountJournalSearchBox",
		event = "ADDON_LOADED",
		func = collectionLoaded,
		short = true,
	})

	tdCreateDropDown({
		profile = "PetJournalSearchBox",
		event = "ADDON_LOADED",
		func = collectionLoaded,
		short = true,
	})

	tdCreateDropDown({
		profile = "WardrobeCollectionFrameSearchBox",
		event = "ADDON_LOADED",
		func = collectionLoaded,
		short_hook = true,
		hook = function()
			local filterButton = WardrobeCollectionFrame and WardrobeCollectionFrame.FilterButton
			if filterButton then
				local point, relative, relativePoint, x, y = filterButton:GetPoint(1)
				if point and point:find("LEFT") and relative then
					filterButton:SetPoint(point, relative, relativePoint, x + 19, y)
				end
			end

			local adjusting
			hooksecurefunc(WardrobeCollectionFrameSearchBox, "SetPoint", function(self)
				if adjusting then return end

				local point, relative, relativePoint, x, y = self:GetPoint(1)
				if point and point:find("RIGHT") and relative then
					adjusting = true
					self:SetPoint(point, relative, relativePoint, x - 19, y)
					adjusting = nil
				end
			end)
		end,
	})

	tdCreateDropDown({
		profile = "ToyBox.searchBox",
		event = "ADDON_LOADED",
		func = collectionLoaded,
		move = true,
	})

	tdCreateDropDown({
		profile = "HeirloomsJournalSearchBox",
		event = "ADDON_LOADED",
		func = collectionLoaded,
		move = true,
	})
end

do
	tdCreateDropDown({
		profile = "Rematch.PetPanel.Top.SearchBox",
		event = "ADDON_LOADED",
		func = function() return IsAddOnLoaded("Rematch") and Rematch and Rematch.PetPanel end,
		move = true,
	})

	tdCreateDropDown({
		profile = "RematchTeamPanel.Top.SearchBox",
		event = "ADDON_LOADED",
		func = function() return IsAddOnLoaded("Rematch") and RematchTeamPanel end,
		move = true,
	})
end

do
	-- 专业技能页的配方搜索框
	tdCreateDropDown({
		profile = "ProfessionsFrame.CraftingPage.RecipeList.SearchBox",
		event = "ADDON_LOADED",
		short = true,
		func = function() return true end,
	})
end

do
	-- NPC 处「发布制造订单」界面，属于 Blizzard_ProfessionsCustomerOrders
	local PATH = "ProfessionsCustomerOrdersFrame.BrowseOrders.SearchBar.SearchBox"

	-- 选中记录后立即搜索，和拍卖行一致
	local function StartSearch()
		local frame = _G.ProfessionsCustomerOrdersFrame
		local bar = frame and frame.BrowseOrders and frame.BrowseOrders.SearchBar
		if not bar then return end

		if bar.StartSearch then
			bar:StartSearch()
			return
		end

		-- 没有 StartSearch 时退化为模拟回车
		local box = bar.SearchBox
		local handler = box and box.GetScript and box:GetScript("OnEnterPressed")
		if handler then
			handler(box)
		end
	end

	tdCreateDropDown({
		profile = PATH,
		event = "ADDON_LOADED",
		short = true,
		click = StartSearch,
		func = function() return true end,
	})

	-- 界面按需创建，对话打开后短时间补挂几次
	local ticker
	local function Poll()
		if ticker then return end

		local left = 40
		ticker = C_Timer.NewTicker(0.5, function(t)
			left = left - 1
			if tdCreateDropDownDirect(PATH, true, nil, StartSearch) or left <= 0 then
				t:Cancel()
				ticker = nil
			end
		end)
	end

	local watcher = CreateFrame("Frame")
	watcher:RegisterEvent("GOSSIP_SHOW")
	watcher:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
	watcher:SetScript("OnEvent", Poll)
end
