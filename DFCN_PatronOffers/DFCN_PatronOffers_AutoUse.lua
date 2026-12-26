local ADDON_NAME, T = ...
local S = T.shared
local ITEM_IDS, ITEM_TO_BASE_PROFESSION, QUEST_RESTRICTED_ITEMS, STACK_RESTRICTED_ITEMS = S.ITEM_IDS, S.ITEM_TO_BASE_PROFESSION, S.QUEST_RESTRICTED_ITEMS, S.STACK_RESTRICTED_ITEMS
local lastFoundId = nil
local DFPO_AUTO = nil
local DFPO_AUTO_EventFrame = nil
local cachedHousingItemId = nil
local cachedTransmogItemId = nil
local foundItemIsCosmetic = false
local tooltipCache = {}
local function UpdateHousingCache()
	if InCombatLockdown() then return end
	cachedHousingItemId = nil
	for bag = 0, 4 do
		local numSlots = C_Container.GetContainerNumSlots(bag)
		if numSlots then
			for slot = 1, numSlots do
				local itemID = C_Container.GetContainerItemID(bag, slot)
				if itemID then
					local classID, subclassID = select(12, C_Item.GetItemInfo(itemID))
					if classID == 20 and subclassID == 0 then
						if C_Item.GetItemCount(itemID) > 0 then
							cachedHousingItemId = itemID
							return
						end
					end
				end
			end
		end
	end
end
local function UpdateTransmogCache()
	if InCombatLockdown() then return end
	cachedTransmogItemId = nil
	for bag = 0, 4 do
		local numSlots = C_Container.GetContainerNumSlots(bag)
		if numSlots then
			for slot = 1, numSlots do
				local itemID = C_Container.GetContainerItemID(bag, slot)
				if itemID then
					local cache = tooltipCache[itemID]
					if cache == nil then
						local itemLink = C_Container.GetContainerItemLink(bag, slot)
						if itemLink then
							local tooltipData = C_TooltipInfo.GetHyperlink(itemLink)
							local isCosmetic = false
							if tooltipData and tooltipData.lines then
								for _, line in ipairs(tooltipData.lines) do
									if line.leftText == ITEM_COSMETIC then
										isCosmetic = true
										break
									end
								end
							end
							if isCosmetic then
								local _, sourceID = C_TransmogCollection.GetItemInfo(itemLink)
								tooltipCache[itemID] = { isCosmetic = true, sourceID = sourceID }
							else
								tooltipCache[itemID] = { isCosmetic = false }
							end
						else
							tooltipCache[itemID] = { isCosmetic = false }
						end
						cache = tooltipCache[itemID]
					end
					if cache and cache.isCosmetic and cache.sourceID
						and not C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance(cache.sourceID)
						and C_Item.GetItemCount(itemID) > 0 then
						cachedTransmogItemId = itemID
						return
					end
				end
			end
		end
	end
end
local function UpdateMacroButton()
	if InCombatLockdown() then return end
	local playerProfessions = {}
	local prof1, prof2 = GetProfessions()
	for _, idx in ipairs({prof1, prof2}) do
		if idx then
			local _, _, skillLevel, _, _, _, skillLine = GetProfessionInfo(idx)
			if skillLine and skillLine > 0 then
				playerProfessions[skillLine] = skillLevel
			end
		end
	end
	local foundItemId = nil
	local function IsItemUsableForProfession(itemID)
		local baseID = ITEM_TO_BASE_PROFESSION[itemID]
		if not baseID then
			return true
		end
		local level = playerProfessions[baseID]
		return level and level >= 25
	end
	if lastFoundId then
		local count = C_Item.GetItemCount(lastFoundId)
		if count and count > 0 then
			if IsItemUsableForProfession(lastFoundId) then
				local questId = QUEST_RESTRICTED_ITEMS[lastFoundId]
				if not questId or not C_QuestLog.IsQuestFlaggedCompleted(questId) then
					local minStack = STACK_RESTRICTED_ITEMS[lastFoundId]
					if not (minStack and count < minStack) then
						foundItemId = lastFoundId
					end
				end
			end
		end
	end
	if not foundItemId then
		for i = 1, #ITEM_IDS do
			local id = ITEM_IDS[i]
			if C_Item.GetItemCount(id) > 0 then
				if IsItemUsableForProfession(id) then
					local questId = QUEST_RESTRICTED_ITEMS[id]
					if not questId or not C_QuestLog.IsQuestFlaggedCompleted(questId) then
						local minStack = STACK_RESTRICTED_ITEMS[id]
						if not (minStack and C_Item.GetItemCount(id) < minStack) then
							foundItemId = id
							break
						end
					end
				end
			end
		end
	end
	if not foundItemId and cachedHousingItemId then
		if C_Item.GetItemCount(cachedHousingItemId) > 0 then
			foundItemId = cachedHousingItemId
		else
			UpdateHousingCache()
			if cachedHousingItemId and C_Item.GetItemCount(cachedHousingItemId) > 0 then
				foundItemId = cachedHousingItemId
			end
		end
	end
	if not foundItemId and cachedTransmogItemId then
		local cache = tooltipCache[cachedTransmogItemId]
		if cache and cache.isCosmetic and cache.sourceID
			and not C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance(cache.sourceID)
			and C_Item.GetItemCount(cachedTransmogItemId) > 0 then
			foundItemId = cachedTransmogItemId
		else
			tooltipCache[cachedTransmogItemId] = nil
			cachedTransmogItemId = nil
		end
	end
	lastFoundId = foundItemId
	if foundItemId then
		local cache = tooltipCache[foundItemId]
		if cache == nil then
			local itemLink = "item:" .. foundItemId
			local tooltipData = C_TooltipInfo.GetHyperlink(itemLink)
			local isCosmetic = false
			if tooltipData and tooltipData.lines then
				for _, line in ipairs(tooltipData.lines) do
					if line.leftText == ITEM_COSMETIC then
						isCosmetic = true
						break
					end
				end
			end
			if isCosmetic then
				local _, sourceID = C_TransmogCollection.GetItemInfo(itemLink)
				tooltipCache[foundItemId] = { isCosmetic = true, sourceID = sourceID }
			else
				tooltipCache[foundItemId] = { isCosmetic = false }
			end
			cache = tooltipCache[foundItemId]
		end
		foundItemIsCosmetic = cache.isCosmetic or false
	else
		foundItemIsCosmetic = false
	end
	if not DFPO_AUTO then
		local btn = CreateFrame("Button", "DFPO_AUTO", UIParent, "SecureActionButtonTemplate")
		btn:SetSize(1, 1)
		btn:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -10, -10)
		btn:RegisterForClicks("AnyDown")
		btn:SetAttribute("pressAndHoldAction", true)
		btn:SetAttribute("type", "item")
		btn:SetAttribute("typerelease", "item")
		btn:Hide()
		DFPO_AUTO = btn
	end
	if foundItemId and not foundItemIsCosmetic then
		DFPO_AUTO:SetAttribute("item", "item:" .. foundItemId)
	else
		DFPO_AUTO:SetAttribute("item", nil)
	end
end
function DFPO_UseTransmog()
	if InCombatLockdown() then return end
	if not foundItemIsCosmetic then return end
	local id = lastFoundId
	if not id then return end
	C_Item.UseItemByName(id)
end
if not DFPO_AUTO_EventFrame then
	local f = CreateFrame("Frame")
	f:RegisterEvent("BAG_UPDATE_DELAYED")
	f:RegisterEvent("PLAYER_REGEN_ENABLED")
	local pending = false
	f:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_REGEN_ENABLED" then
			UpdateHousingCache()
			UpdateTransmogCache()
			UpdateMacroButton()
			return
		end
		if pending then return end
		pending = true
		C_Timer.After(0.1, function()
			pending = false
			UpdateHousingCache()
			UpdateTransmogCache()
			UpdateMacroButton()
		end)
	end)
	DFPO_AUTO_EventFrame = f
end
UpdateHousingCache()
UpdateTransmogCache()
UpdateMacroButton()