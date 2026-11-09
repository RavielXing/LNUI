local addonName, core = ...

function core:SearchAuctionHouse(name)
	if not (name and AuctionHouseFrame and AuctionHouseFrame:IsVisible()) then
		return false
	end
	AuctionHouseFrame:GetCategoriesList():SetSelectedCategory(nil)
	AuctionHouseFrame.SearchBar:SetSearchText(name)
	AuctionHouseFrame.SearchBar:StartSearch()
	return true
end

MurlokExportAuctionHouseMixin = {}
function MurlokExportAuctionHouseMixin:OnLoad()
	ButtonFrameTemplate_HidePortrait(self)
	ButtonFrameTemplate_HideButtonBar(self)
	ButtonFrameTemplate_HideAttic(self)
	self.List.itemsOnly = true
	self.List.showCounts = true
	self.CloseButton:SetScript("OnClick", function()
		MurlokExportConfig.HideAuctionHousePanel = true
		self:Update()
	end)
	self:RegisterEvent("BAG_UPDATE_DELAYED")
	self:RegisterEvent("ADDON_LOADED")
end

function MurlokExportAuctionHouseMixin:Attach()
	local toggle = MurlokExportAuctionHouseToggle
	self:SetParent(AuctionHouseFrame)
	self:ClearAllPoints()
	self:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 2, 0)
	self:SetPoint("BOTTOMLEFT", AuctionHouseFrame, "BOTTOMRIGHT", 2, 0)
	toggle:SetParent(AuctionHouseFrame)
	toggle:ClearAllPoints()
	toggle:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", -2, -230)
	AuctionHouseFrame:HookScript("OnShow", function() self:Update() end)
	self:Update()
end

function MurlokExportAuctionHouseMixin:Update()
	local _, specId = core:GetPlayerClassSpecHero()
	local available = specId ~= nil and self.List:SetSpec(specId)
	if available then
		local _, specName, _, _, _, _, className = GetSpecializationInfoByID(specId)
		self:SetTitle(format("%s: %s %s", MURLOKEXPORT_CATEGORY_CONSUMABLES, specName, className))
	end
	self:SetShown(available and not MurlokExportConfig.HideAuctionHousePanel)
	MurlokExportAuctionHouseToggle:SetShown(available and MurlokExportConfig.HideAuctionHousePanel)
end

function MurlokExportAuctionHouseMixin:OnEvent(event, ...)
	if event == "ADDON_LOADED" and ... == addonName then
		self:UnregisterEvent("ADDON_LOADED")
		EventUtil.ContinueOnAddOnLoaded("Blizzard_AuctionHouseUI", function()
			self:Attach()
		end)
	elseif event == "BAG_UPDATE_DELAYED" and self:IsVisible() then
		self.List.ScrollBox:ForEachFrame(function(frame)
			if frame.UpdateCount then
				frame:UpdateCount()
			end
		end)
	end
end

MurlokExportAuctionHouseToggleMixin = {}
function MurlokExportAuctionHouseToggleMixin:OnLoad()
	self.Icon:SetTexture(core:Artwork("MurlokExport_Tab"))
	self.Icon:SetSize(30, 30)
	self.SelectedTexture:Hide()
	self.tooltipText = MURLOKEXPORT_CATEGORY_CONSUMABLES
	self:SetCustomOnMouseUpHandler(function(_, button, upInside)
		if button == "LeftButton" and upInside then
			MurlokExportConfig.HideAuctionHousePanel = false
			MurlokExportAuctionHouse:Update()
		end
	end)
end
