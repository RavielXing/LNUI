















PawnBags = {}
local _

local IsInitialized
local IsModernBags = ContainerFrameMixin ~= nil

local NumberOfContainerFrames = NUM_TOTAL_BAG_FRAMES or NUM_CONTAINER_FRAMES
local PawnBagsRefreshCounter = 1

local ButtonsNeedingUpdate = {}
local NumberOfButtonsNeedingUpdate = 0

local RetryButtonsNeedingUpdate, UpdateItemButtonUpgradeIcon 
function RetryButtonsNeedingUpdate()
	if NumberOfButtonsNeedingUpdate == 0 then return end

	local ButtonsToRetry = ButtonsNeedingUpdate
	ButtonsNeedingUpdate = {}
	NumberOfButtonsNeedingUpdate = 0

	for _, Button in pairs(ButtonsToRetry) do
		UpdateItemButtonUpgradeIcon(Button)
	end
end

function UpdateItemButtonUpgradeIcon(self)
	if self.isExtended then return end
	if PawnIsAThirdPartyBagRegistered then return end

	local ItemInfo
	local IsUpgrade
	if PawnCommon.ShowBagUpgradeAdvisor then
		ItemInfo = C_Container.GetContainerItemInfo(self.GetBagID and self:GetBagID() or self:GetParent():GetID(), self:GetID())
		if not ItemInfo or not ItemInfo.stackCount then
			
			IsUpgrade = false
			self.PawnLastCheckedRefresh = nil
			self.PawnLastCheckedItemLink = nil
		elseif not ItemInfo.hyperlink then
			
			IsUpgrade = nil
			self.PawnLastCheckedRefresh = nil
			self.PawnLastCheckedItemLink = nil
		else
			
			if self.PawnLastCheckedRefresh == PawnBagsRefreshCounter and self.PawnLastCheckedItemLink == ItemInfo.hyperlink then return end

			
			IsUpgrade = PawnShouldItemLinkHaveUpgradeArrow(ItemInfo.hyperlink, true) 
			if IsUpgrade ~= nil then
				self.PawnLastCheckedRefresh = PawnBagsRefreshCounter
				self.PawnLastCheckedItemLink = ItemInfo.hyperlink
			else
				self.PawnLastCheckedRefresh = nil
				self.PawnLastCheckedItemLink = nil
			end
		end
	else
		IsUpgrade = false
		self.PawnLastCheckedRefresh = nil
		self.PawnLastCheckedItemLink = nil
	end

	if IsUpgrade == nil then
		if NumberOfButtonsNeedingUpdate == 0 then C_Timer.After(0, RetryButtonsNeedingUpdate) end
		NumberOfButtonsNeedingUpdate = NumberOfButtonsNeedingUpdate + 1
		tinsert(ButtonsNeedingUpdate, self)
	else
		self.UpgradeIcon:SetShown(IsUpgrade)
	end
end

local function UpdateContainerFrameUpgradeIcons(self)
	if PawnIsAThirdPartyBagRegistered then return end

	if IsModernBags then
		for _, ItemButton in self:EnumerateValidItems() do
			UpdateItemButtonUpgradeIcon(ItemButton)
		end
	else
		local ItemButtonNamePrefix = self:GetName() .. "Item"
		for i = 1, self.size, 1 do
			local ItemButton = _G[ItemButtonNamePrefix .. i]
			UpdateItemButtonUpgradeIcon(ItemButton)
		end
	end
end



function PawnBags:Initialize()
	if not PawnCommon.ShowBagUpgradeAdvisor then return false end
	if PawnIsAThirdPartyBagRegistered then return false end
	if IsInitialized then return true end

	if IsModernBags then
		hooksecurefunc(ContainerFrameMixin, "UpdateItems", UpdateContainerFrameUpgradeIcons)
		
		hooksecurefunc(ContainerFrameCombinedBags, "UpdateItems", UpdateContainerFrameUpgradeIcons)
		for i = 1, NumberOfContainerFrames do
			local Bag = _G["ContainerFrame" .. i]
			hooksecurefunc(Bag, "UpdateItems", UpdateContainerFrameUpgradeIcons)
		end
	else
		hooksecurefunc("ContainerFrame_Update", UpdateContainerFrameUpgradeIcons)
	end
	IsInitialized = true
	return true
end


function PawnBags:RefreshAll()
	PawnBags:Initialize()

	PawnBagsRefreshCounter = PawnBagsRefreshCounter + 1
	if IsModernBags then
		if ContainerFrameCombinedBags:IsShown() then UpdateContainerFrameUpgradeIcons(ContainerFrameCombinedBags) end
	end
	for i = 1, NumberOfContainerFrames do
		local Bag = _G["ContainerFrame" .. i]
		if Bag:IsShown() then UpdateContainerFrameUpgradeIcons(Bag) end
	end
end


function PawnBags:IsEnabled()
	return not not PawnCommon.ShowBagUpgradeAdvisor
end


function PawnBags:SetEnabled(Enabled)
	
	if ((not not Enabled) == (not not PawnCommon.ShowBagUpgradeAdvisor)) then return end

	PawnCommon.ShowBagUpgradeAdvisor = not not Enabled
	PawnBags:RefreshAll()
end
