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
