if not C_RemixArtifactUI then return end;
local _, addon = ...
local L = addon.L;
local API = addon.API;
local CallbackRegistry = addon.CallbackRegistry;
local RemixAPI = {};
addon.RemixAPI = RemixAPI;
local ipairs = ipairs;
local C_RemixArtifactUI = C_RemixArtifactUI;
local C_Traits = C_Traits;
local GetConfigIDByTreeID = C_Traits.GetConfigIDByTreeID;
local GetTreeCurrencyInfo = C_Traits.GetTreeCurrencyInfo;
local GetNodeInfo = C_Traits.GetNodeInfo;
local GetNodeCost = C_Traits.GetNodeCost;
local GetEntryInfo = C_Traits.GetEntryInfo;
local GetDefinitionInfo = C_Traits.GetDefinitionInfo;
local CanPurchaseRank = C_Traits.CanPurchaseRank;
local PurchaseRank = C_Traits.PurchaseRank;
local GetConfigInfo = C_Traits.GetConfigInfo;
local GetIncreasedTraitData = C_Traits.GetIncreasedTraitData;
local GetInventoryItemID = GetInventoryItemID;
local InCombatLockdown = InCombatLockdown;
local DataProvider = {};
local EventListener = CreateFrame("Frame");
local CommitUtil = CreateFrame("Frame");
local MASTER_ENABLED = false;
RemixAPI.DataProvider = DataProvider;
RemixAPI.CommitUtil = CommitUtil;
local CURRENCY_ID_IP = 3268;

local function IsCurrencyEnough(numUnspent, costs)
	return (#costs == 0) or costs[1].amount <= numUnspent
end

local function UnequipInventorySlot(slotID)
	if InCombatLockdown() then return end;
	local action = EquipmentManager_UnequipItemInSlot(slotID)

	if action then
		EquipmentManager_RunAction(action)
	end
end
do
	DataProvider.traitNameCache = {};
	DataProvider.traitSpellCache = {};
	DataProvider.ArtifactTracks = {
		{
			108114,
			108106,
			108110,
			108120,
			108121,
		},
		{
			108113,
			108702,
			108105,
			108132,
			108975,
		},
		{
			108111,
			108102,
			108103,
			108107,
			108118,
		},
		{
			108112,
			108108,
			108104,
			108119,
			108699,
		},
		{
			108875,
			109265,
			109260,
			109262,
			109272,
		},
	};
	DataProvider.IncreasableTraits = {
		{108106, 133489, 138275},
		{108110, 133493, 138279},
		{108702, 134248, 139024},
		{108105, 133488, 138274},
		{108132, 133525, 138311},
		{108102, 133485, 138271},
		{108103, 133486, 138272},
		{108103, 133508, 138294},
		{108107, 133490, 138276},
		{108108, 133491, 138277},
		{108104, 133487, 138273},
		{108104, 135715, 140470},
		{109265, 135326, 140093},
	};
	DataProvider.ArtifactAbilitySpells = {
		1233577,
		1237711,
		1233775,
		1233181,
		1251045,
	};
	DataProvider.SelectionNodes = {
		[108103] = true,
		[108104] = true,
	};
	DataProvider.ForbiddenNodes = {
		[3] = {
			{108103, 133486, 138272},
			{108103, 133508, 138294},
		},
		[4] = {
			{108104, 133487, 138273},
			{108104, 135715, 140470},
		},
	};
	DataProvider.PurchaseRoute_Basic = {
		108115,
		108182,
		108181,
		108878,
		108180,
		108165,
		108172,
		108260,
		108166,
		108523,
		108874,
		108869,
		108701,
		108251,
		108873,
		108868,
		108169,
		108870,
	};
	DataProvider.JewelrySlots = {
		2, 11, 12, 13, 14,
	};

	local function IsValidNodeInfo(nodeInfo)
		return (nodeInfo) and (nodeInfo.type ~= 3) and (nodeInfo.isVisible) and (nodeInfo.posY >= 0)
	end

	local function IsValidEntry(entryInfo)
		return entryInfo.type ~= 3
	end

	local function Debug_SaveTraitInfo(nodeID, entryID, definitionID, name)
		local line = string.format("{%s, %s, %s}, --%s", nodeID, entryID, definitionID, name);
		table.insert(PlumberDevData.RemixArtifact, line);
	end

	function DataProvider:IsSelectionNode(nodeID)
		return self.SelectionNodes[nodeID]
	end

	function DataProvider:GetArtifactNodeInfoByIndex(index)
		local nodeID = self.ArtifactTracks[index][1];
		local entryID = self:GetNodeEntryID(nodeID);

		return nodeID, entryID
	end

	function DataProvider:GetFinalNodeInfoIndex(index)
		local nodeID = self.ArtifactTracks[index][5];
		local entryID = self:GetNodeEntryID(nodeID);

		return nodeID, entryID
	end

	function DataProvider:UpdateConfigInfo()
		local traitTreeID = C_RemixArtifactUI.GetCurrTraitTreeID() or 1161;
		local configID = traitTreeID and GetConfigIDByTreeID(traitTreeID);
		if not configID then return end;
		self.configID = configID;
		local configInfo = GetConfigInfo(configID);
		local treeID = configInfo.treeIDs[1] or 1161;
		self.treeID = treeID;
	end

	function DataProvider:GetCurrentConfigID()

		if not self.configID then
			self:UpdateConfigInfo();
		end

		return self.configID
	end

	function DataProvider:GetCurrentTreeID()

		if not self.treeID then
			self:UpdateConfigInfo();
		end

		return self.treeID
	end

	function DataProvider:GetNodeInfo(nodeID)
		local configID = self:GetCurrentConfigID();

		if configID then
			return GetNodeInfo(configID, nodeID)
		end
	end

	function DataProvider:GetEntryInfo(entryID)
		local configID = self:GetCurrentConfigID();

		if configID then
			return GetEntryInfo(configID, entryID)
		end
	end

	function DataProvider:GetCost(nodeID)
		local configID = self:GetCurrentConfigID();
		local costs = configID and GetNodeCost(configID, nodeID);

		if costs and costs[1] then
			return costs[1].amount
		else
			return 0
		end
	end

	function DataProvider:IsNodeActive(nodeID)
		local nodeInfo = self:GetNodeInfo(nodeID);

		if nodeInfo then
			return nodeInfo.currentRank > 0
		end
	end

	function DataProvider:GetArtifactAbilities()
		return self.ArtifactAbilitySpells
	end

	function DataProvider:GetActiveArtifactAbility()
		local IsSpellKnown = API.IsSpellKnown;

		for _, spellID in ipairs(DataProvider.ArtifactAbilitySpells) do
			if IsSpellKnown(spellID) then
				return spellID
			end
		end
	end

	function DataProvider:GetActiveArtifactTrackIndex()
		local artifactTrackIndex;

		for index = 1, #self.ArtifactTracks do
			local nodeID = self:GetArtifactNodeInfoByIndex(index);
			local nodeInfo = self:GetNodeInfo(nodeID);

			if nodeInfo and nodeInfo.currentRank > 0 then
				artifactTrackIndex = index;
				break
			end
		end

		return artifactTrackIndex
	end

	function DataProvider:ShouldChooseArtifactTrack()

		for index = 1, #self.ArtifactTracks do
			local nodeID = self:GetArtifactNodeInfoByIndex(index);
			local nodeInfo = self:GetNodeInfo(nodeID);

			if nodeInfo and nodeInfo.canPurchaseRank then
				return true
			end
		end
	end

	function DataProvider:CanPreActivateArtifactTrack()

		if (self:GetActiveArtifactTrackIndex() ~= nil) then
			return false
		else
			local nodeInfo;

			for _, _nodeID in ipairs(self.PurchaseRoute_Basic) do
				nodeInfo = self:GetNodeInfo(_nodeID);

				if nodeInfo and nodeInfo.canPurchaseRank then
					return true
				end
			end

			return self:ShouldChooseArtifactTrack();
		end
	end

	function DataProvider:GetDefaultArtifactNodeData()
		local trackIndex = self:GetLastArtifactTrackIndexForCurrentSpec() or 1;

		return self:GetArtifactNodeInfoByIndex(trackIndex)
	end

	function DataProvider:GetParagonLevel()
		local nodeID = 108700;
		local nodeInfo = self:GetNodeInfo(nodeID);

		if nodeInfo then
			return nodeInfo.currentRank
		end

		return 0
	end

	function DataProvider:GetItemNameByID(itemID)

		if not self.itemNameCache then
			self.itemNameCache = {};
		end

		if not self.itemNameCache[itemID] then
			local itemName = C_Item.GetItemNameByID(itemID);

			if itemName then
				self.itemNameCache[itemID] = itemName;
			end
		end

		return self.itemNameCache[itemID]
	end

	function DataProvider:GetForbiddenSelectionNodeItems()
		local nodeInfo, nodeID, entryID, items;

		for artifactTrackIndex, nodes in pairs(self.ForbiddenNodes) do
			for _, v in ipairs(nodes) do
				nodeID, entryID = v[1], v[2];
				nodeInfo = self:GetNodeInfo(nodeID);
				local increasedRanks = nodeInfo.entryIDToRanksIncreased and nodeInfo.entryIDToRanksIncreased[entryID] or 0;

				if increasedRanks > 0 then
					local increasedTraitDataList = GetIncreasedTraitData(nodeID, entryID);

					for _index, increasedTraitData in ipairs(increasedTraitDataList) do
						local qualityColor = API.GetItemQualityColor(increasedTraitData.itemQualityIncreasing);
						local itemName = increasedTraitData.itemNameIncreasing or "";
						local coloredItemName = qualityColor:WrapTextInColorCode(itemName);
						local slotID = 0;
						local itemID = 0;

						if not items then
							items = {};
						end

						for _, _slotID in ipairs(self.JewelrySlots) do
							local _itemID = GetInventoryItemID("player", _slotID);

							if _itemID and itemName == self:GetItemNameByID(_itemID) then
								coloredItemName = string.format("(%s) %s", API.GetInventorySlotName(_slotID), coloredItemName);
								slotID = _slotID;
								itemID = _itemID;
							end
						end

						table.insert(items, {
							slotID = slotID,
							itemID = itemID,
							itemName = itemName,
							coloredItemName = coloredItemName,
						});
					end
				end
			end
		end

		if items then
			table.sort(items, function(a, b)

				if a.slotID ~= b.slotID then
					return a.slotID < b.slotID
				end

				return a.itemName < b.itemName
			end);
		end

		return items
	end

	function DataProvider:GetIncreasedTraitRankForNodeEntry(nodeID, entryID)
		local totalIncreased = 0;
		local increasedTraitDataList = GetIncreasedTraitData(nodeID, entryID);

		if increasedTraitDataList and #increasedTraitDataList > 0 then
			for	_index, increasedTraitData in ipairs(increasedTraitDataList) do
				totalIncreased = totalIncreased + increasedTraitData.numPointsIncreased;
			end
		end

		return totalIncreased
	end

	function DataProvider:GetIncreasedTraitSpellsAndRanks()
		local n = 0;
		local tbl;

		for _, v in ipairs(self.IncreasableTraits) do
			local nodeID, entryID, definitionID = v[1], v[2], v[3];
			local totalIncreased = self:GetIncreasedTraitRankForNodeEntry(nodeID, entryID);

			if totalIncreased > 0 then
				local definitionInfo = GetDefinitionInfo(definitionID);
				local spellID = definitionInfo and definitionInfo.spellID;

				if not tbl then
					tbl = {};
				end

				n = n + 1;
				tbl[n] = {spellID, totalIncreased};
			end
		end

		return tbl
	end

	function DataProvider:UpdateClassSpecInfo()
		local specIndex = C_SpecializationInfo.GetSpecialization();

		if specIndex ~= self.specIndex then
			self.specIndex = specIndex;
			local _, name = C_SpecializationInfo.GetSpecializationInfo(specIndex);
			CallbackRegistry:Trigger("LegionRemix.ClassSpecChanged", specIndex);

			if C_RemixArtifactUI then
				C_RemixArtifactUI.ClearRemixArtifactItem();
			end

			if specIndex then
				C_CVar.SetCVarBitfield("closedRemixArtifactTutorialFrames", specIndex, true);
			end
		end
	end

	function DataProvider:GetNumUnspentPower()
		local configID = self:GetCurrentConfigID();

		if configID then
			local configInfo = GetConfigInfo(configID);
			local treeID = configInfo.treeIDs[1];
			local excludeStagedChanges = false;
			local treeCurrencyInfo = GetTreeCurrencyInfo(configID, treeID, excludeStagedChanges);

			if treeCurrencyInfo and treeCurrencyInfo[1] then
				return treeCurrencyInfo[1].quantity
			end
		end

		return 0
	end

	function DataProvider:GetPurchasableTrait()
		local itemID = C_RemixArtifactUI.GetCurrArtifactItemID();
		local configID = self.configID;
		if not configID then return end;
		local configInfo = GetConfigInfo(configID);
		local treeID = configInfo.treeIDs[1];
		local nodeIDs = C_Traits.GetTreeNodes(treeID);
		local numUnspent = self:GetNumUnspentPower();
		local needMassPurchase;
		if numUnspent < 125 then return end;

		for i, nodeID in ipairs(nodeIDs) do
			local nodeInfo = GetNodeInfo(configID, nodeID);

			if IsValidNodeInfo(nodeInfo) then
				for _, entryID in ipairs(nodeInfo.entryIDs) do
					if CanPurchaseRank(configID, nodeID, entryID) then
						if numUnspent >= self:GetCost(nodeID) then
							local isSelectionNode = nodeInfo.type == 2;

							return nodeID, entryID, isSelectionNode, needMassPurchase
						end
					end
				end
			end
		end
	end

	function DataProvider:GetTraitSpell(entryID)
		if not entryID then return end;

		if self.traitSpellCache[entryID] then
			return self.traitSpellCache[entryID]
		end

		if not self.configID then return end;
		local entryInfo = GetEntryInfo(self.configID, entryID);
		local definitionInfo = GetDefinitionInfo(entryInfo.definitionID);
		local spellID = definitionInfo and definitionInfo.spellID;
		self.traitSpellCache[entryID] = spellID;

		return spellID
	end

	function DataProvider:GetTraitName(entryID)

		if self.traitNameCache[entryID] then
			return self.traitNameCache[entryID]
		end

		if not self.configID then return end;
		local spellID = self:GetTraitSpell(entryID);
		local spellInfo = spellID and C_Spell.GetSpellInfo(spellID);

		if spellInfo then
			local icon = spellInfo.iconID or spellInfo.originalIconID;
			local name = spellInfo.name or spellID;

			if name then
				self.traitNameCache[entryID] = name;

				return name
			end
		end
	end

	function DataProvider:GetNextTraitForUpgrade(enoughCurrencyOnly)
		local nodeInfo, nodeID, entryID;
		local shouldChooseArtifactTrack;
		nodeID = 108700;
		nodeInfo = self:GetNodeInfo(nodeID);

		if nodeInfo.canPurchaseRank then
			entryID = nodeInfo.entryIDs[1];
		else
			nodeID = nil;
			nodeInfo = nil;
			entryID = nil;
			local activeTrackIndex = self:GetActiveArtifactTrackIndex();

			if activeTrackIndex then
				local trackData = self.ArtifactTracks[activeTrackIndex];
				nodeID = trackData[1];
				local _nodeInfo = self:GetNodeInfo(nodeID);

				while _nodeInfo and _nodeInfo.visibleEdges and _nodeInfo.visibleEdges[1] and _nodeInfo.visibleEdges[1].targetNode do
					nodeID = _nodeInfo.visibleEdges[1].targetNode;
					_nodeInfo = self:GetNodeInfo(nodeID);

					if _nodeInfo and _nodeInfo.canPurchaseRank then
						entryID = self:GetLastSelectedEntryID(nodeID, _nodeInfo.entryIDs);
						break
					end
				end
			else
				for _, _nodeID in ipairs(self.PurchaseRoute_Basic) do
					nodeInfo = self:GetNodeInfo(_nodeID);

					if nodeInfo.canPurchaseRank then
						entryID = nodeInfo.entryIDs[1];
						nodeID = _nodeID;
						break
					end
				end

				if not entryID then
					if DataProvider:ShouldChooseArtifactTrack() then
						shouldChooseArtifactTrack = true;
						nodeID, entryID = DataProvider:GetDefaultArtifactNodeData();
					end
				end
			end
		end

		if entryID then
			local cost = self:GetCost(nodeID);

			if enoughCurrencyOnly and self:GetNumUnspentPower() < cost then
				return
			end

			return {
				nodeID = nodeID,
				entryID = entryID,
				cost = cost,
				shouldChooseArtifactTrack = shouldChooseArtifactTrack,
			};
		end
	end

	function DataProvider:GetRequiredAmountBeforeNextUpgrade()
		local traitInfo = self:GetNextTraitForUpgrade();

		if traitInfo and traitInfo.cost >= 0 then
			local numUnspent = self:GetNumUnspentPower();
			local diff = traitInfo.cost - numUnspent;

			return diff
		end
	end

	function DataProvider:GetNextUpgradeInfoForUI()
		local tbl;
		local traitInfo = self:GetNextTraitForUpgrade();

		if traitInfo and traitInfo.cost >= 0 then
			local line1, line2, nextSpellID, nextEntryID, nextRank, traitName;
			tbl = {};
			local numUnspent = self:GetNumUnspentPower();
			local threshold = traitInfo.cost;
			local current = numUnspent;
			local diff = threshold - numUnspent;

			if diff <= 0 then
				diff = 0;
				current = threshold;

				if CommitUtil.enableAutoUpgrade then
					line1 = L["Soon To Unlock"];
				else
					line1 = L["You Can Unlock Title"];
				end
			else
				line1 = L["Amount Required To Unlock Format"]:format(BreakUpLargeNumbers(diff));
			end

			nextSpellID = self:GetTraitSpell(traitInfo.entryID);
			nextEntryID = traitInfo.entryID;
			local entryInfo = self:GetEntryInfo(traitInfo.entryID);

			if entryInfo then
				if entryInfo.type == 3 then
					line2 = C_Spell.GetSpellDescription(nextSpellID);

					if line2 then
						line2 = string.gsub(line2, "[%.。]%s*$", "");
					end

					traitName = line2;
				else
					local nodeInfo = self:GetNodeInfo(traitInfo.nodeID);
					local maxRanks = entryInfo.maxRanks;

					if maxRanks > 1 then
						nextRank = (nodeInfo and nodeInfo.ranksPurchased or 0) + 1;
					end
				end
			end

			if not traitName then
				traitName = self:GetTraitName(traitInfo.entryID);
				line2 = traitName;
			end

			if nextRank and traitName then
				line2 = string.format("|cffb6b6b6%s|r  %s", L["Rank Format"]:format(nextRank), traitName);
			end

			tbl = {
				line1 = line1,
				line2 = line2,
				nextSpellID = nextSpellID,
				nextEntryID = nextEntryID,
				nextRank = nextRank,
				traitName = traitName,
				threshold = threshold,
				current = current,
			};
		else
			if self:IsArtifactMaxed() then
				tbl = {
					line1 = L["Artifact Traits"],
					line2 = L["Fully Upgraded"],
					traitName = L["Fully Upgraded"],
					threshold = 100,
					current = 100,
				};
			elseif self:DoesNextUpgradeRequireMaxPlayerLevel() then
				local nextEntryID = 134246;
				local nextSpellID = self:GetTraitSpell(nextEntryID);
				tbl = {
					line1 = L["Unlock Level Requirement Format"]:format(80),
					line2 = self:GetTraitName(nextEntryID),
					nextSpellID = nextSpellID,
					nextEntryID = nextEntryID,
					nextRank = 1,
					traitName = self:GetTraitName(nextEntryID),
					threshold = 100,
					current = 0,
					isLocked = true,
				};
			end
		end

		return tbl
	end

	function DataProvider:GetLastSelectedEntryID(nodeID, entryIDs)
		local entryID, saved;

		if #entryIDs == 1 then
			entryID = entryIDs[1];
			saved = true;
		else
			if self.playerDB and self.playerDB.lastSelectedEntry then
				local specIndex = C_SpecializationInfo.GetSpecialization() or 1;

				if self.playerDB.lastSelectedEntryBySpec and self.playerDB.lastSelectedEntryBySpec[specIndex] then
					entryID = self.playerDB.lastSelectedEntryBySpec[specIndex][nodeID]
				end

				if not entryID then
					entryID = self.playerDB.lastSelectedEntry[nodeID];
				end
			end

			if entryID then
				local valid = false;

				for _, id in ipairs(entryIDs) do
					if id == entryID then
						valid = true;
						break
					end
				end

				if valid then
					saved = true;
				else
					entryID = nil;
				end
			end

			if not entryID then
				saved = false;
				entryID = entryIDs[2];
			end
		end

		return entryID, saved
	end

	function DataProvider:SaveLastSelectedEntryID(nodeID, entryID)
		if not (nodeID and entryID and self.playerDB) then return end;

		if not self.playerDB.lastSelectedEntry then
			self.playerDB.lastSelectedEntry = {};
		end

		self.playerDB.lastSelectedEntry[nodeID] = entryID;
		local specIndex = C_SpecializationInfo.GetSpecialization() or 1;

		if not self.playerDB.lastSelectedEntryBySpec then
			self.playerDB.lastSelectedEntryBySpec = {};
		end

		if not self.playerDB.lastSelectedEntryBySpec[specIndex] then
			self.playerDB.lastSelectedEntryBySpec[specIndex] = {};
		end

		self.playerDB.lastSelectedEntryBySpec[specIndex][nodeID] = entryID;
	end

	function DataProvider:IsArtifactMaxed()
		local nodeInfo = self:GetNodeInfo(108700);

		if nodeInfo and nodeInfo.currentRank >= 999 then
			return true
		end
	end

	function DataProvider:DoesNextUpgradeRequireMaxPlayerLevel()
		local playerLevel = UnitLevel("player");
		if playerLevel >= 80 then return end;
		local nodeInfo;

		for _, v in ipairs(self.ArtifactTracks) do
			nodeInfo = self:GetNodeInfo(v[5]);

			if nodeInfo and (nodeInfo.activeRank > 0 or #nodeInfo.entryIDsWithCommittedRanks > 0) then
				return true
			end
		end
	end

	function DataProvider:OnLoad()

		if PlumberDB_PC then
			if not PlumberDB_PC.LegionRemix then
				PlumberDB_PC.LegionRemix = {};
			end

			self.playerDB = PlumberDB_PC.LegionRemix;
		else
			self.playerDB = {};
		end

		self:UpdateConfigInfo();
		self:UpdateClassSpecInfo();
	end

	function DataProvider:GetLastArtifactTrackIndexForCurrentSpec()
		if not self.playerDB then return end;

		if not self.specIndex then
			self:UpdateClassSpecInfo();
		end

		if self.specIndex then
			local artifactTrackIndex = self.playerDB["spec"..self.specIndex.."artifactTrackIndex"];

			return artifactTrackIndex
		end
	end

	function DataProvider:SetLastArtifactTrackIndexForCurrentSpec(artifactTrackIndex)
		if not self.playerDB then return end;

		if artifactTrackIndex and self.ArtifactTracks[artifactTrackIndex] then
			if not self.specIndex then
				self:UpdateClassSpecInfo();
			end

			if self.specIndex then
				self.playerDB["spec"..self.specIndex.."artifactTrackIndex"] = artifactTrackIndex;
			end
		end
	end

	function DataProvider:SaveLastArtifactTrackIndexForCurrentSpec()
		local artifactTrackIndex = self:GetActiveArtifactTrackIndex();
		self:SetLastArtifactTrackIndexForCurrentSpec(artifactTrackIndex);
	end
end
do
	EventListener.dynamicEvents = {
		"CURRENCY_DISPLAY_UPDATE",
		"REMIX_ARTIFACT_ITEM_SPECS_LOADED",
		"REMIX_ARTIFACT_UPDATE",
		"ACTIVE_TALENT_GROUP_CHANGED",
		"TRAIT_CONFIG_UPDATED",
	};

	function EventListener:Enable(state)

		if state then
			API.RegisterFrameForEvents(self, self.dynamicEvents);
			self:SetScript("OnEvent", self.OnEvent);

			if not self.methodHooked then
				self.methodHooked = true;
				hooksecurefunc(C_RemixArtifactUI, "ClearRemixArtifactItem", function()
					DataProvider:UpdateConfigInfo();
					CommitUtil:ClearPendingChanges();
				end);
			end
		else
			API.UnregisterFrameForEvents(self, self.dynamicEvents);
			self:UnregisterEvent("BAG_UPDATE_DELAYED");
			self:UnregisterEvent("PLAYER_REGEN_ENABLED");
		end
	end

	function EventListener:OnUpdate(elapsed)
		self.t = self.t + elapsed;

		if self.specDirty then
			if self.t > 0.5 then
				self.specDirty = nil;
				DataProvider:UpdateClassSpecInfo();
				DataProvider:UpdateConfigInfo();

				if CommitUtil.enableAutoUpgrade then
					CommitUtil:TryPurchaseAllTraits();
				end
			end
		end

		if self.currencyDirty then
			if self.t > 1.0 then
				self.currencyDirty = nil;
				local traitInfo = DataProvider:GetNextTraitForUpgrade(true);

				if traitInfo then
					local traitName = DataProvider:GetTraitName(traitInfo.entryID);

					if traitInfo.shouldChooseArtifactTrack then
					end

					if CommitUtil.enableAutoUpgrade then
						if InCombatLockdown() then
							CommitUtil:TryPurchaseUpgradeAfterCombat();
						else
							CommitUtil:TryPurchaseToNode(traitInfo.nodeID, true);
						end
					end
				end
			end
		end

		if not (self.specDirty or self.currencyDirty) then
			self.t = 0;
			self:SetScript("OnUpdate", nil);
		end
	end

	function EventListener:RequestUpdate()
		self.t = 0;
		self:SetScript("OnUpdate", self.OnUpdate);
	end

	function EventListener:ListenLeavingCombat()

		if MASTER_ENABLED then
			self:RegisterEvent("PLAYER_REGEN_ENABLED");
		end
	end

	function EventListener:ListenBagUpdateDelayed()

		if MASTER_ENABLED then
			self:RegisterEvent("BAG_UPDATE_DELAYED");
		end
	end

	function EventListener:OnEvent(event, ...)

		if event == "CURRENCY_DISPLAY_UPDATE" then
			local currencyID = ...

			if currencyID == CURRENCY_ID_IP then
				self.currencyDirty = true;
				self:RequestUpdate();
			end
		else
			if event == "ACTIVE_TALENT_GROUP_CHANGED" then
				self.specDirty = true;
				self:RequestUpdate();
			elseif event == "REMIX_ARTIFACT_UPDATE" then
				DataProvider:UpdateConfigInfo();
			elseif event == "BAG_UPDATE_DELAYED" then
				self:UnregisterEvent(event);

				if InCombatLockdown() then
					self:RegisterEvent("PLAYER_REGEN_ENABLED");
				else
					CommitUtil:ReEquipFailedItems();
				end
			elseif event == "PLAYER_REGEN_ENABLED" then
				self:UnregisterEvent(event);
				CommitUtil:ReEquipFailedItems();
			elseif event == "TRAIT_CONFIG_UPDATED" then
				local configID = ...

				if configID == DataProvider.configID then
					CallbackRegistry:Trigger("LegionRemix.ConfigUpdated", configID);
				end
			end
		end
	end
end
do
	function CommitUtil:Enable(state)

		if state then
			self:SetScript("OnEvent", self.OnEvent);
			self.enableAutoUpgrade = addon.GetDBBool("LegionRemix_AutoUpgrade");
		else
			self:UnregisterEvent("TRAIT_CONFIG_UPDATED");
			self:UnregisterEvent("CONFIG_COMMIT_FAILED");
			self:UnregisterEvent("PLAYER_REGEN_ENABLED");
			self:UnregisterEvent("BAG_UPDATE_DELAYED");
			self.enableAutoUpgrade = false;
		end
	end

	function CommitUtil:SetCommitStarted(configID)
		self:RegisterEvent("TRAIT_CONFIG_UPDATED");
		self:RegisterEvent("CONFIG_COMMIT_FAILED");
		self.commitedConfigID = configID;
		self.commitingResult = nil;
		self.t = 0;
		self:SetScript("OnUpdate", self.OnUpdate_Commit);
		C_Traits.CommitConfig(configID);
	end

	function CommitUtil:OnCommitFinished()
		self.commitedConfigID = nil;
		self:SetScript("OnUpdate", nil);
		self:UnregisterEvent("TRAIT_CONFIG_UPDATED");
		self:UnregisterEvent("CONFIG_COMMIT_FAILED");

		if self.commitingResult == 1 then
			CallbackRegistry:Trigger("LegionRemix.CommitFinished", true);
			DataProvider:SaveLastArtifactTrackIndexForCurrentSpec();
		elseif self.commitingResult == 0 then
			CallbackRegistry:Trigger("LegionRemix.CommitFinished", false);
			print("COMMIT FAILED");
		end

		self.commitingResult = nil;
	end

	function CommitUtil:OnEvent(event, ...)

		if event == "TRAIT_CONFIG_UPDATED" then
			local configID = ...

			if configID == self.commitedConfigID then
				self.commitingResult = 1;
			end
		elseif event == "CONFIG_COMMIT_FAILED" then
			local configID = ...

			if configID == self.commitedConfigID then
				self.commitingResult = 0;
			end
		elseif event == "PLAYER_REGEN_ENABLED" then
			self:UnregisterEvent(event);

			if self.processAfterCombat then
				self.processAfterCombat = nil;
				self:TryPurchaseNextUpgrade();
			end
		elseif event == "BAG_UPDATE_DELAYED" then
			if self.equipItemAfterCommit then
				self.equipItemAfterCommit = nil;
				self:UnregisterEvent(event);
				self:ReEquipItems(self.replacedEquipment);
				self.replacedEquipment = nil;
			end
		end

		if self.commitingResult then
			self:OnCommitFinished();

			if self.equipItemAfterCommit then
				self:RegisterEvent("BAG_UPDATE_DELAYED");
			end
		end
	end

	function CommitUtil:IsCommitingInProcess()
		return self.commitedConfigID ~= nil
	end

	function CommitUtil:OnUpdate_Commit(elapsed)
		self.t = self.t + elapsed;

		if self.t >= 2 then
			self.t = 0;
			self:SetScript("OnUpdate", nil);
			self.commitedConfigID = nil;
		end
	end

	function CommitUtil:TryPurchaseBasicTraits()
		local configID = DataProvider:GetCurrentConfigID();
		if not configID then return false end;
		local anySuccessPurchase = false;

		for _, nodeID in ipairs(DataProvider.PurchaseRoute_Basic) do
			if PurchaseRank(configID, nodeID) then
				anySuccessPurchase = true;
			end
		end

		self.anySuccessPurchase = anySuccessPurchase;

		return true
	end

	function CommitUtil:TryPurchaseToNode(nodeID, autoPurchase)

		if self:IsCommitingInProcess() then
			return
		end

		local configID = DataProvider:GetCurrentConfigID();
		local success = C_Traits.TryPurchaseToNode(configID, nodeID);

		if success then
			self.anySuccessPurchase = true;
		end

		local nodeTrack = DataProvider:GetNodeArtifactTrack(nodeID);

		if nodeTrack then
			local nodeIDs = DataProvider:GetArtifactTrackNodeIDs(nodeTrack);

			for _, _nodeID in ipairs(nodeIDs) do
				if DataProvider:IsSelectionNode(_nodeID) then
					local nodeInfo = DataProvider:GetNodeInfo(_nodeID);
					local entryID = DataProvider:GetLastSelectedEntryID(_nodeID, nodeInfo.entryIDs);
					local committedEntryID;

					if nodeInfo.entryIDsWithCommittedRanks then
						committedEntryID = nodeInfo.entryIDsWithCommittedRanks[1];
					end

					if (committedEntryID ~= entryID) then
						if C_Traits.SetSelection(configID, _nodeID, entryID) then
							self.anySuccessPurchase = true;
						end
					end
				end

				if nodeID == _nodeID then
					break
				end
			end
		end

		if self.anySuccessPurchase then
			self:SetCommitStarted(configID);

			if autoPurchase then
				local nodeInfo = DataProvider:GetNodeInfo(nodeID);
				local entryID = nodeInfo and nodeInfo.activeEntry and nodeInfo.activeEntry.entryID;
				self:AnnounceAutoLearnedTrait(entryID);
			end
		end
	end

	function CommitUtil:TryPurchaseParagon()

		if self:IsCommitingInProcess() then
			return
		end

		local configID = DataProvider:GetCurrentConfigID();
		if not configID then return end;
		local nodeID, entryID = 108700, 134246;

		if C_Traits.TryPurchaseToNode(configID, nodeID) then
			self.anySuccessPurchase = true;
		end
	end

	function CommitUtil:SetReplacedEquipment(replacedEquipment)
		self.replacedEquipment = replacedEquipment;
		self.equipItemAfterCommit = true;

		for itemID, v in pairs(replacedEquipment) do
			UnequipInventorySlot(v.slotID);
		end

		self:RegisterEvent("BAG_UPDATE_DELAYED");
	end

	function CommitUtil:ReEquipItems(replacedEquipment, fromRequery)
		if not replacedEquipment then return end;
		local numPending = 0;
		local itemFound = {};

		for itemID, v in pairs(replacedEquipment) do
			numPending = numPending + 1;
			itemFound[itemID] = false;
		end

		if InCombatLockdown() then
			self.failedItems = API.CopyTable(replacedEquipment);
			EventListener:ListenLeavingCombat();
		else
			local itemID, containerInfo;
			local GetContainerItemID = C_Container.GetContainerItemID;
			local GetContainerItemInfo = C_Container.GetContainerItemInfo;
			local fromIndex = 0;
			local toIndex = 4;

			for bag = fromIndex, toIndex do
				for slot = 1, C_Container.GetContainerNumSlots(bag) do
					itemID = GetContainerItemID(bag, slot);

					if (not itemFound[itemID]) and replacedEquipment[itemID] then
						containerInfo = GetContainerItemInfo(bag, slot);

						if containerInfo.isBound and containerInfo.hyperlink == replacedEquipment[itemID].hyperlink then
							itemFound[itemID] = true;
							local invSlot = replacedEquipment[itemID].slotID;
							local action = {};
							action.bag = bag;
							action.slot = slot;
							action.invSlot = invSlot;
							ClearCursor();
							C_Container.PickupContainerItem(action.bag, action.slot);

							if ( not CursorHasItem() ) then
							elseif not C_PaperDollInfo.CanCursorCanGoInSlot(action.invSlot) then
							elseif IsInventoryItemLocked(action.invSlot) then
							else
								PickupInventoryItem(action.invSlot);
								numPending = numPending - 1;
							end

							if numPending <= 0 then
								self.failedItems = nil;

								return true
							end
						end
					end
				end
			end

			if numPending > 0 and not fromRequery then
				self.failedItems = API.CopyTable(replacedEquipment);
				EventListener:ListenBagUpdateDelayed();
			else
				self.failedItems = nil;
			end
		end
	end

	function CommitUtil:ReEquipFailedItems()
		if not self.failedItems then return end;
		self:ReEquipItems(self.failedItems, true);
	end

	function CommitUtil:TryPurchaseArtifactTrack(index)
		if InCombatLockdown() then return end;

		if self:IsCommitingInProcess() then
			return
		end

		local activeTrackIndex = DataProvider:GetActiveArtifactTrackIndex();
		local items = DataProvider:GetForbiddenSelectionNodeItems();

		if items then
			local total = #items;
			local numFound = 0;

			if CalculateTotalNumberOfFreeBagSlots() > total then
				local itemIDxData = {};

				for _, v in ipairs(items) do
					local hyperlink = GetInventoryItemLink("player", v.slotID);

					if hyperlink then
						numFound = numFound + 1;
						itemIDxData[v.itemID] = {
							hyperlink = hyperlink,
							slotID = v.slotID
						};
					end
				end

				if numFound == total then
					self:SetReplacedEquipment(itemIDxData);
				end
			else
				API.DisplayErrorMessage(L["Require More Bag Slot Alert"]);

				return
			end
		end

		local configID = DataProvider:GetCurrentConfigID();

		if activeTrackIndex and (activeTrackIndex ~= index) then
			C_Traits.ResetTree(configID, DataProvider:GetCurrentTreeID());
		end

		self:TryPurchaseBasicTraits();
		local nodeID, entryID = DataProvider:GetArtifactNodeInfoByIndex(index);

		if configID then
			local costs = GetNodeCost(configID, nodeID);
			local numUnspent = DataProvider:GetNumUnspentPower();

			if IsCurrencyEnough(numUnspent, costs) then
				nodeID, entryID = DataProvider:GetFinalNodeInfoIndex(index);
				local success = C_Traits.TryPurchaseToNode(configID, nodeID);

				if success then
					self.anySuccessPurchase = true;
				end

				local nodeIDs = DataProvider:GetArtifactTrackNodeIDs(index);

				for _, _nodeID in ipairs(nodeIDs) do
					if DataProvider:IsSelectionNode(_nodeID) then
						local nodeInfo = DataProvider:GetNodeInfo(_nodeID);
						local lastSelectedEntryID = DataProvider:GetLastSelectedEntryID(_nodeID, nodeInfo.entryIDs);

						if C_Traits.SetSelection(configID, _nodeID, lastSelectedEntryID) then
							self.anySuccessPurchase = true;
						end
					end
				end
			end
		else
		end

		self:TryPurchaseParagon();

		if self.anySuccessPurchase then
			self:SetCommitStarted(configID);

			return true
		end
	end

	function CommitUtil:TryPurchaseAllTraits()
		local activeTrackIndex = DataProvider:GetActiveArtifactTrackIndex();

		if not activeTrackIndex then
			activeTrackIndex = DataProvider:GetLastArtifactTrackIndexForCurrentSpec() or 1;
		end

		self:TryPurchaseArtifactTrack(activeTrackIndex);

		if DataProvider.specIndex then
			C_CVar.SetCVarBitfield("closedRemixArtifactTutorialFrames", DataProvider.specIndex, true);
		end
	end

	function CommitUtil:TryPurchaseNextUpgrade()
		local traitInfo = DataProvider:GetNextTraitForUpgrade(true);

		if traitInfo then
			CommitUtil:TryPurchaseToNode(traitInfo.nodeID);
		end
	end

	function CommitUtil:TryPurchaseSelectionNode(nodeID, entryID)
		if InCombatLockdown() or self:IsCommitingInProcess() then return end;
		local nodeInfo = DataProvider:GetNodeInfo(nodeID);

		if nodeInfo then
			local isNewEntryIDValid;

			if nodeInfo.entryIDs then
				for _, _entryID in ipairs(nodeInfo.entryIDs) do
					if _entryID == entryID then
						isNewEntryIDValid = true;
						break
					end
				end
			end

			if not isNewEntryIDValid then return end;
			local canChangeEntry;

			if nodeInfo.entryIDsWithCommittedRanks then
				for _, committedEntryID in ipairs(nodeInfo.entryIDsWithCommittedRanks) do
					if committedEntryID ~= entryID then
						canChangeEntry = true;
						break
					end
				end
			end

			if canChangeEntry then
				self:ClearPendingChanges();
				local configID = DataProvider:GetCurrentConfigID();

				if configID and C_Traits.SetSelection(configID, nodeID, entryID) then
					self:SetCommitStarted(configID);

					return true
				end
			end
		end
	end

	function CommitUtil:ClearPendingChanges()
		local configID = DataProvider:GetCurrentConfigID();

		if configID and C_Traits.ConfigHasStagedChanges(configID) then
			return C_Traits.RollbackConfig(configID)
		end
	end

	function CommitUtil:TryPurchaseUpgradeAfterCombat()
		self:RegisterEvent("PLAYER_REGEN_ENABLED");
		self.processAfterCombat = true;
	end

	function CommitUtil:AnnounceAutoLearnedTrait(entryID)
		if not entryID then return end;
		local spellID;
		local entryInfo = DataProvider:GetEntryInfo(entryID);

		if entryInfo then
			local definitionInfo = GetDefinitionInfo(entryInfo.definitionID);
			spellID = definitionInfo and definitionInfo.spellID;
		end

		if not spellID then return end;
		local icon = C_Spell.GetSpellTexture(spellID);
		local name = C_Spell.GetSpellName(spellID);

		if not name then
			return
		end

		if addon.GetDBBool("LootUI") then
			local data = {
				spellID = spellID,
				icon = icon,
				name = string.format("%s\n|cff19ff19%s|r", name, L["Rank Increased"]),
			};
			addon.LootUI.QueueDisplaySpell(data);
		end

		local spellLink = C_Spell.GetSpellLink(spellID);
		local msg = string.format("|cffffd100%s:|r %s", L["Rank Increased"], spellLink);
		API.PrintMessage(msg);
	end

	_G.Plumber_ActivateArtifactTrack = function(index)
		CommitUtil:TryPurchaseArtifactTrack(index);
	end
end

local ExtraTooltipModule = {};
do
	local GameTooltipCurrencyManager = addon.GameTooltipManager:GetCurrencyManager();
	local GameTooltipItemManager = addon.GameTooltipManager:GetItemManager();

	local function GetPowerGainedMultiplierByRank(rank)

		if rank <= 20 then
			return (1 + 0.05 * rank)
		else
			return (2 + 0.03125 * (rank - 20))
		end
	end

	local function GetPowerGainedMultiplier()
		local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(3292);
		local rank = currencyInfo and currencyInfo.quantity or 0;
		local currentValue = GetPowerGainedMultiplierByRank(rank);
		local nextValue;

		if rank < 36 then
			nextValue = GetPowerGainedMultiplierByRank(rank + 1);
		end

		return currentValue, nextValue
	end

	local CurrencyTooltipModule = {};
	do
		function CurrencyTooltipModule:ProcessData(tooltip, currencyID)

			if self.enabled then
				if currencyID == CURRENCY_ID_IP then
					local diff = DataProvider:GetRequiredAmountBeforeNextUpgrade();

					if diff then
						tooltip:AddLine(" ");

						if diff > 0 then
							diff = BreakUpLargeNumbers(diff);
							tooltip:AddLine(string.format(L["Earn X To Upgrade Y Format"], diff, API.GetCurrencyName(CURRENCY_ID_IP), L["Artifact Weapon"]), 1, 0.82, 0, true);
						else
							tooltip:AddLine(L["New Trait Available"], 0.098, 1.000, 0.098, true);
						end

						return true
					end
				elseif currencyID == 3292 then
					tooltip:AddLine(" ");
					local multiplier, nextMultiplier = GetPowerGainedMultiplier();

					if multiplier >= 1 then
						local percentage = math.floor((multiplier - 1) * 100).."%";
						tooltip:AddLine(L["Infinite Knowledge Bonus Format"]:format(percentage), 1, 0.82, 0, true);

						if nextMultiplier then
							percentage = math.floor((nextMultiplier - 1) * 100).."%";
							tooltip:AddLine(L["Infinite Knowledge Bonus Next Format"]:format(percentage), 0.5, 0.5, 0.5, true);
						end
					else
						tooltip:AddLine(L["Infinite Knowledge Tooltip"], 0.400, 0.733, 1.00, true);
					end

					return true
				end
			end

			return false
		end

		function CurrencyTooltipModule:GetDBKey()
			return "LegionRemix"
		end

		function CurrencyTooltipModule:SetEnabled(enabled)
			self.enabled = enabled == true;
			GameTooltipCurrencyManager:RequestUpdate();
		end

		function CurrencyTooltipModule:IsEnabled()
			return self.enabled == true
		end

		GameTooltipCurrencyManager:AddSubModule(CurrencyTooltipModule);
	end

	local ItemTooltipModule = {};
	do
		function ItemTooltipModule:ProcessData(tooltip, itemID)

			if self.enabled then
				if itemID == 254267 then
					local yield = 50000 * GetPowerGainedMultiplier();
					tooltip:AddLine(" ");
					tooltip:AddLine(L["Infinite Power Yield Format"]:format(BreakUpLargeNumbers(yield)), 1, 0.82, 0, true);

					return true
				end
			end

			return false
		end

		function ItemTooltipModule:GetDBKey()
			return "LegionRemix"
		end

		function ItemTooltipModule:SetEnabled(enabled)
			self.enabled = enabled == true;
			GameTooltipItemManager:RequestUpdate();
		end

		function ItemTooltipModule:IsEnabled()
			return self.enabled == true
		end

		GameTooltipItemManager:AddSubModule(ItemTooltipModule);
	end

	function ExtraTooltipModule:SetEnabled(enabled)
		CurrencyTooltipModule:SetEnabled(enabled)
		ItemTooltipModule:SetEnabled(enabled)
	end
end
do
	RemixAPI.GetActiveArtifactTrackIndex = function()
		local IsSpellKnown = API.IsSpellKnown;

		for index, spellID in ipairs(DataProvider.ArtifactAbilitySpells) do
			if IsSpellKnown(spellID) then
				return index
			end
		end
	end

	RemixAPI.GetNextTraitForUpgrade = function()
		return DataProvider:GetNextUpgradeInfoForUI()
	end

	RemixAPI.ActivateArtifactTrack = function(index)

		if not CommitUtil:IsCommitingInProcess() then
			C_RemixArtifactUI.ClearRemixArtifactItem();
			DataProvider:UpdateConfigInfo();
			CommitUtil:TryPurchaseArtifactTrack(index)
		end
	end

	RemixAPI.GetArtifactTrackName = function(index)
		local spellID = DataProvider.ArtifactAbilitySpells[index];

		return spellID and C_Spell.GetSpellName(spellID) or L["Artifact Ability"]
	end
end
do
	local function EnableModule(state)

		if state and not MASTER_ENABLED then
			DataProvider:OnLoad();
		elseif not state and MASTER_ENABLED then
		else
			return
		end

		MASTER_ENABLED = state;
		EventListener:Enable(state);
		ExtraTooltipModule:SetEnabled(state);
		CommitUtil:Enable(state);
		CallbackRegistry:Trigger("LegionRemix.EnableModule", state);
	end

	local function LoadSettings()
		CommitUtil.enableAutoUpgrade = addon.GetDBBool("LegionRemix_AutoUpgrade");
	end

	CallbackRegistry:RegisterSettingCallback("LegionRemix_AutoUpgrade", LoadSettings);
	local moduleData = {
		name = L["ModuleName LegionRemix"],
		dbKey = "LegionRemix",
		description = L["ModuleDescription LegionRemix"],
		toggleFunc = EnableModule,
		categoryID = -1,
		uiOrder = 0,
		moduleAddedTime = 1759900000,
		timerunningSeason = 2,
		categoryKeys = {
			"Current",
		},
		subOptions = {
			{
				dbKey = "LegionRemix_AutoUpgrade",
				name = L["Auto Learn Traits"],
				description = L["Auto Learn Traits Tooltip"],
				toggleFunc = LoadSettings,
			},
		};
	};
	addon.ControlCenter:AddModule(moduleData);
end
