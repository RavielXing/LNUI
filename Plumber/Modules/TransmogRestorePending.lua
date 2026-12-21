local _, addon = ...
local L = addon.L;
local API = addon.API;

local EL = CreateFrame("Frame");
local DBKEY_ALWAYS_MOVE_CHANGED = "TransmogRaestorePending_AlwaysMoveChanges";
local POPUP_IDENTIFIER = "transmogPendingChanges";
local SHOULDER_RIGHT = Enum.TransmogOutfitSlot.ShoulderRight;
local SHOULDER_LEFT = Enum.TransmogOutfitSlot.ShoulderLeft;
local WEAPON_SLOTS = {
	[16] = Enum.TransmogOutfitSlot.WeaponMainHand,
	[17] = Enum.TransmogOutfitSlot.WeaponOffHand,
};

local GetOptionsForSlot = C_TransmogOutfitInfo.GetOptionsForSlot or C_TransmogOutfitInfo.GetWeaponOptionsForSlot;
local HAS_ARMOR_OPTIONS = C_TransmogOutfitInfo.GetOptionsForSlot ~= nil;

local function GetOptionType(optionInfo)
	return optionInfo.type or optionInfo.weaponOption;
end

local function SameAppearance(liveInfo, recordedInfo)
	return liveInfo.appearanceID == recordedInfo.appearanceID
		and liveInfo.secondaryAppearanceID == recordedInfo.secondaryAppearanceID;
end

local function GetShoulderSlotFrame(isSeparated)
	local slot = isSeparated and SHOULDER_LEFT or SHOULDER_RIGHT;
	return TransmogFrame.CharacterPreview:GetSlotFrame(slot, Enum.TransmogType.Appearance);
end

local function GetShoulderOption()

	local optionType;
	local shoulderSlotFrame = GetShoulderSlotFrame();

	if shoulderSlotFrame and shoulderSlotFrame.slotData and shoulderSlotFrame.slotData.currentOptionInfo then
		optionType = GetOptionType(shoulderSlotFrame.slotData.currentOptionInfo);
	end

	if not optionType then
		local option = C_TransmogOutfitInfo.GetEquippedSlotOptionFromTransmogSlot(SHOULDER_RIGHT);
		if option ~= 0 then
			optionType = option;
		end
		if not optionType then
			local options = GetOptionsForSlot(SHOULDER_RIGHT);
			if options and options[1] then
				optionType = GetOptionType(options[1]);
			end
		end
	end

	return optionType or 0;
end

local function GetSecondarySlotState()
	if HAS_ARMOR_OPTIONS then
		local optionType = GetShoulderOption();
		return C_TransmogOutfitInfo.GetSecondarySlotState(SHOULDER_RIGHT, optionType);
	else
		return C_TransmogOutfitInfo.GetSecondarySlotState(SHOULDER_RIGHT);
	end
end

do
	local IgnoredInvSlots = {
		[2] = true,
		[11] = true,
		[12] = true,
		[13] = true,
		[14] = true,
		[16] = true,
		[17] = true,
		[18] = true,
	};

	local function SlotHasOptions(slot)
		local optionsInfo, artifactOptionsInfo = GetOptionsForSlot(slot);
		return (optionsInfo and #optionsInfo > 0) or (artifactOptionsInfo and #artifactOptionsInfo > 0);
	end

	local function GetOptionSlot(invSlotID)
		local slot = WEAPON_SLOTS[invSlotID];
		if slot then return slot; end

		if HAS_ARMOR_OPTIONS and not IgnoredInvSlots[invSlotID] then
			slot = C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot(invSlotID - 1);
			if slot and SlotHasOptions(slot) then
				return slot;
			end
		end
	end

	local function IsUntouchedDisplayType(displayType)
		return displayType == Enum.TransmogOutfitDisplayType.Equipped or displayType == Enum.TransmogOutfitDisplayType.Unassigned;
	end

	local function SetPendingDisplayType(slot, weaponOption, displayType)
		C_TransmogOutfitInfo.SetPendingTransmog(slot, Enum.TransmogType.Appearance, weaponOption, Constants.Transmog.NoTransmogID, displayType);
	end

	local function SetPendingFromSlot(invSlotID, slot, transmogID, illusionID, weaponOption)
		local option = weaponOption or Enum.TransmogOutfitSlotOption.None;
		local transmogType, displayType;

		if illusionID then

			transmogType = Enum.TransmogType.Illusion;
			displayType = (illusionID == 0) and Enum.TransmogOutfitDisplayType.Unassigned or Enum.TransmogOutfitDisplayType.Assigned;
			C_TransmogOutfitInfo.SetPendingTransmog(slot, transmogType, option, illusionID, displayType);
		end

		transmogType = Enum.TransmogType.Appearance;

		local isHiddenVisual = C_TransmogCollection.IsAppearanceHiddenVisual(transmogID) or transmogID == 0;
		if isHiddenVisual then
			displayType = Enum.TransmogOutfitDisplayType.Hidden;
			if transmogID == 0 then

				transmogID = addon.TransmogUtil.GetHiddenSourceIDForSlot(invSlotID) or transmogID;
			end
		else
			displayType = Enum.TransmogOutfitDisplayType.Assigned;
		end

		if slot and transmogID then
			C_TransmogOutfitInfo.SetPendingTransmog(slot, transmogType, option, transmogID, displayType);
		end
	end

	function EL.ReapplyShoulderAppearance(transmogInfo, isSeparated)
		local transmogID = transmogInfo.appearanceID;
		SetPendingFromSlot(3, SHOULDER_RIGHT, transmogID);
		if isSeparated then
			local secondaryAppearanceID = transmogInfo.secondaryAppearanceID;
			if secondaryAppearanceID == 0 then

				secondaryAppearanceID = transmogID;
			end
			SetPendingFromSlot(3, SHOULDER_LEFT, secondaryAppearanceID);
		end
	end

	function EL.FixStaleLeftShoulder()
		if GetSecondarySlotState() then return; end

		local options = {Enum.TransmogOutfitSlotOption.None};
		for i, optionInfo in ipairs(HAS_ARMOR_OPTIONS and GetOptionsForSlot(SHOULDER_LEFT) or {}) do
			options[i] = GetOptionType(optionInfo);
		end

		for _, option in ipairs(options) do
			local rightInfo = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(SHOULDER_RIGHT, Enum.TransmogType.Appearance, option);
			local leftInfo = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(SHOULDER_LEFT, Enum.TransmogType.Appearance, option);
			if rightInfo and leftInfo and not rightInfo.hasPending and leftInfo.hasPending
				and (leftInfo.transmogID ~= rightInfo.transmogID or leftInfo.displayType ~= rightInfo.displayType) then
				if IsUntouchedDisplayType(rightInfo.displayType) then
					SetPendingDisplayType(SHOULDER_LEFT, option, rightInfo.displayType);
				else
					SetPendingFromSlot(3, SHOULDER_LEFT, rightInfo.transmogID, nil, option);
				end
			end
		end
	end

	function EL.ApplySnapshotToPending(itemTransmogInfoList, pendingSlots)
		for invSlotID, transmogInfo in ipairs(itemTransmogInfoList) do
			if pendingSlots[invSlotID] then
				if invSlotID == 3 then
					EL.ReapplyShoulderAppearance(transmogInfo, true);
				else
					local slot = C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot(invSlotID - 1);
					SetPendingFromSlot(invSlotID, slot, transmogInfo.appearanceID);
				end
			end
		end
	end

	function EL.CaptureShoulderDisplayTypes()
		if GetOptionSlot(3) then return; end

		local displayTypes;
		for _, slot in ipairs({SHOULDER_RIGHT, SHOULDER_LEFT}) do
			local info = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Appearance, Enum.TransmogOutfitSlotOption.None);
			if info and IsUntouchedDisplayType(info.displayType) then
				displayTypes = displayTypes or {};
				displayTypes[slot] = info.displayType;
			end
		end
		return displayTypes;
	end

	function EL.RestoreShoulderDisplayTypes(displayTypes)
		for slot, displayType in pairs(displayTypes or {}) do
			SetPendingDisplayType(slot, Enum.TransmogOutfitSlotOption.None, displayType);
		end
	end

	local function SlotHasPending(slot)
		local info = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Appearance, Enum.TransmogOutfitSlotOption.None);
		return info and info.hasPending;
	end

	function EL.CapturePendingSlots(liveList, previousSnapshot, previousSlots)
		local pendingSlots = {};
		local shoulderSecondary;
		for invSlotID = 1, 19 do
			if not IgnoredInvSlots[invSlotID] and not GetOptionSlot(invSlotID) then
				local hasPending;
				if invSlotID == 3 then

					hasPending = SlotHasPending(SHOULDER_RIGHT) or SlotHasPending(SHOULDER_LEFT);
					if hasPending then

						shoulderSecondary = GetSecondarySlotState();
					end
				else
					local slot = C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot(invSlotID - 1);
					hasPending = slot and SlotHasPending(slot);
				end

				if hasPending then
					pendingSlots[invSlotID] = true;
				elseif previousSlots and previousSlots[invSlotID] then
					local liveInfo = liveList[invSlotID];
					local recordedInfo = previousSnapshot and previousSnapshot[invSlotID];
					if liveInfo and recordedInfo and SameAppearance(liveInfo, recordedInfo) then
						pendingSlots[invSlotID] = true;
					end
				end
			end
		end
		return pendingSlots, shoulderSecondary;
	end

	function EL.RestoreShoulderSecondaryState(enabled)
		if enabled ~= nil then
			if HAS_ARMOR_OPTIONS then
				local optionType = GetShoulderOption();
				C_TransmogOutfitInfo.SetSecondarySlotState(SHOULDER_RIGHT, optionType, enabled);
			else
				C_TransmogOutfitInfo.SetSecondarySlotState(SHOULDER_RIGHT, enabled);
			end
		end
	end

	local function FindPreviousWeaponOption(previousWeaponOptions, invSlotID, slot, weaponOption)
		for _, record in ipairs(previousWeaponOptions or {}) do
			if record[1] == invSlotID and record[2] == weaponOption and (record[6] == nil or record[6] == slot) then
				return record;
			end
		end
	end

	local function GetRecordSlot(record)
		local slot = record[6] or GetOptionSlot(record[1]);
		if slot == SHOULDER_LEFT and not GetSecondarySlotState() then return; end
		return slot;
	end
	EL.GetRecordSlot = GetRecordSlot;

	local function CaptureWeaponOptionRecord(invSlotID, slot, weaponOption, previous)
		local transmogID, illusionID, sheatheCategory, untouchedDisplayType;

		local appearanceInfo = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Appearance, weaponOption);
		if appearanceInfo then

			local displayType = appearanceInfo.displayType;
			local isUntouched = HAS_ARMOR_OPTIONS and IsUntouchedDisplayType(displayType);
			if appearanceInfo.hasPending then
				transmogID = appearanceInfo.transmogID;
				sheatheCategory = appearanceInfo.sheatheCategory;
				untouchedDisplayType = isUntouched and not WEAPON_SLOTS[invSlotID] and displayType or nil;
			elseif previous and previous[7] == displayType then
				transmogID = appearanceInfo.transmogID;
				untouchedDisplayType = displayType;
			elseif previous and previous[3] and not isUntouched and appearanceInfo.transmogID == previous[3] then
				transmogID = previous[3];
				sheatheCategory = appearanceInfo.sheatheCategory;
			end
		end

		local illusionInfo = WEAPON_SLOTS[invSlotID] and C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Illusion, weaponOption);
		if illusionInfo then
			if illusionInfo.hasPending then
				illusionID = illusionInfo.transmogID;
			elseif previous and previous[4] and illusionInfo.transmogID == previous[4] then
				illusionID = previous[4];
			end
		end

		if transmogID or illusionID then
			return {invSlotID, weaponOption, transmogID or false, illusionID or false, sheatheCategory or false, slot, untouchedDisplayType or false};
		end
	end

	local function CaptureOptionsInfoList(weaponOptionsPending, previousWeaponOptions, invSlotID, slot, optionsInfo)
		if not optionsInfo then return weaponOptionsPending; end

		for _, optionInfo in ipairs(optionsInfo) do
			if optionInfo.enabled then
				local weaponOption = GetOptionType(optionInfo);
				local previous = FindPreviousWeaponOption(previousWeaponOptions, invSlotID, slot, weaponOption);
				local record = CaptureWeaponOptionRecord(invSlotID, slot, weaponOption, previous);
				if record then
					weaponOptionsPending = weaponOptionsPending or {};
					table.insert(weaponOptionsPending, record);
				end
			end
		end

		return weaponOptionsPending;
	end

	local function CaptureSlotOptions(weaponOptionsPending, previousWeaponOptions, invSlotID, slot)

		local weaponOptionsInfo, artifactOptionsInfo = GetOptionsForSlot(slot);
		weaponOptionsPending = CaptureOptionsInfoList(weaponOptionsPending, previousWeaponOptions, invSlotID, slot, weaponOptionsInfo);
		return CaptureOptionsInfoList(weaponOptionsPending, previousWeaponOptions, invSlotID, slot, artifactOptionsInfo);
	end

	function EL.CaptureWeaponOptionsPending(previousWeaponOptions)
		local weaponOptionsPending, shoulderSecondary;
		for invSlotID = 1, 19 do
			local slot = GetOptionSlot(invSlotID);
			if slot then
				weaponOptionsPending = CaptureSlotOptions(weaponOptionsPending, previousWeaponOptions, invSlotID, slot);
			end
		end

		if HAS_ARMOR_OPTIONS then
			local isSeparated = GetSecondarySlotState();
			if isSeparated then
				weaponOptionsPending = CaptureSlotOptions(weaponOptionsPending, previousWeaponOptions, 3, SHOULDER_LEFT);
			end

			for _, record in ipairs(weaponOptionsPending or {}) do
				if record[1] == 3 then
					shoulderSecondary = isSeparated;
					break;
				end
			end
		end

		return weaponOptionsPending, shoulderSecondary;
	end

	local function ApplyOptionRecord(record, slot)
		local invSlotID, weaponOption, transmogID, illusionID, sheatheCategory = record[1], record[2], record[3], record[4], record[5];
		local displayType = record[7];

		if displayType then
			SetPendingDisplayType(slot, weaponOption, displayType);
		elseif transmogID then
			SetPendingFromSlot(invSlotID, slot, transmogID, illusionID, weaponOption);
		elseif illusionID then

			local illusionDisplayType = (illusionID == 0) and Enum.TransmogOutfitDisplayType.Unassigned or Enum.TransmogOutfitDisplayType.Assigned;
			C_TransmogOutfitInfo.SetPendingTransmog(slot, Enum.TransmogType.Illusion, weaponOption, illusionID, illusionDisplayType);
		end

		if sheatheCategory and WEAPON_SLOTS[invSlotID] then
			C_TransmogOutfitInfo.SetPendingTransmogSheatheCategory(slot, weaponOption, sheatheCategory);
		end
	end

	function EL.RestoreWeaponOptionsPending(weaponOptionsPending)
		if not weaponOptionsPending then return; end

		for _, record in ipairs(weaponOptionsPending) do
			local slot = GetRecordSlot(record);
			if slot then
				ApplyOptionRecord(record, slot);
			end
		end
	end

	local function SituationOptionKey(option)
		return string.format("%d,%d,%d,%d", option.situationID, option.specID, option.loadoutID, option.equipmentSetID);
	end

	function EL.CaptureSituationsPending()
		local situationsPending = {
			enabled = C_TransmogOutfitInfo.GetOutfitSituationsEnabled(),
			options = {},
		};

		local situationsData = C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions();
		for _, categoryData in ipairs(situationsData or {}) do
			for _, groupData in ipairs(categoryData.groupData) do
				for _, optionData in ipairs(groupData.optionData) do
					local option = optionData.option;
					situationsPending.options[SituationOptionKey(option)] = C_TransmogOutfitInfo.GetOutfitSituation(option);
				end
			end
		end

		return situationsPending;
	end

	function EL.RestoreSituationsPending(situationsPending)
		if not situationsPending then return; end

		C_TransmogOutfitInfo.SetOutfitSituationsEnabled(situationsPending.enabled);

		local situationsData = C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions();
		for _, categoryData in ipairs(situationsData or {}) do
			for _, groupData in ipairs(categoryData.groupData) do
				for _, optionData in ipairs(groupData.optionData) do
					local option = optionData.option;
					local value = situationsPending.options[SituationOptionKey(option)];
					if value ~= nil then
						C_TransmogOutfitInfo.UpdatePendingSituation(option, value);
					end
				end
			end
		end
	end
end

do
	local TRACKED_EVENTS = {
		"VIEWED_TRANSMOG_OUTFIT_SLOT_REFRESH", 
		"VIEWED_TRANSMOG_OUTFIT_CHANGED", 
		"VIEWED_TRANSMOG_OUTFIT_SITUATIONS_CHANGED", 
		"VIEWED_TRANSMOG_OUTFIT_SECONDARY_SLOTS_CHANGED", 
	};

	local function SerializeSnapshot(itemTransmogInfoList)
		local createFunc = TransmogUtil and TransmogUtil.CreateCustomSetSlashCommand;
		local slashCommand = createFunc and createFunc(itemTransmogInfoList);

		return slashCommand and slashCommand:match("^/customset (.+)$");
	end

	local function ParseCustomSetSlashCommand(msg)
		local readlist = C_Transmog.ExtractTransmogIDList(string.sub(msg, 4));

		local readIndex = 0;
		local function GetNextReadValue()
			readIndex = readIndex + 1;
			return readlist[readIndex];
		end

		local itemTransmogInfoList = TransmogUtil.GetEmptyItemTransmogInfoList();
		for _index, slotID in ipairs(TransmogSlotOrder) do
			local info = itemTransmogInfoList[slotID];
			info.appearanceID = GetNextReadValue();

			if slotID == INVSLOT_SHOULDER or slotID == INVSLOT_MAINHAND then
				info.secondaryAppearanceID = GetNextReadValue();

				if slotID == INVSLOT_SHOULDER and info.secondaryAppearanceID ~= Constants.Transmog.NoTransmogID then
					local appearanceSourceInfo = C_TransmogCollection.GetAppearanceSourceInfo(info.secondaryAppearanceID);
					if appearanceSourceInfo and appearanceSourceInfo.category ~= Enum.TransmogCollectionType.Shoulder then
						info.secondaryAppearanceID = Constants.Transmog.NoTransmogID;
					end
				end
			end

			if slotID == INVSLOT_MAINHAND or slotID == INVSLOT_OFFHAND then
				info.illusionID = math.max(GetNextReadValue(), Constants.Transmog.NoTransmogID);
			end
		end

		return itemTransmogInfoList;
	end

	local function DeserializeSnapshot(str)
		local parseFunc = TransmogUtil and TransmogUtil.ParseCustomSetSlashCommand;
		return parseFunc and parseFunc(str);
	end

	DeserializeSnapshot = ParseCustomSetSlashCommand;

	local function SerializePendingSlots(pendingSlots)
		local list = {};
		for invSlotID in pairs(pendingSlots) do
			table.insert(list, invSlotID);
		end
		if #list == 0 then return nil; end
		table.sort(list);
		return table.concat(list, ",");
	end

	local function DeserializePendingSlots(str)
		local pendingSlots = {};
		if str then
			for token in str:gmatch("[^,]+") do
				pendingSlots[tonumber(token)] = true;
			end
		end
		return pendingSlots;
	end

	local function SavePendingToDB()
		if not PlumberDB_PC then return end;

		PlumberDB_PC.TransmogRestoreLastOutfit = EL.LastViewedOutfitID;

		if EL.PendingSnapshot or EL.PendingSituations then

			local snapshot = EL.PendingSnapshot and SerializeSnapshot(EL.PendingSnapshot);
			PlumberDB_PC.TransmogRestorePending = {
				snapshot = snapshot,
				shoulderSecondary = EL.PendingShoulderSecondary,
				shoulderDisplayTypes = EL.PendingShoulderDisplayTypes,
				weaponOptions = EL.PendingWeaponOptions,
				situations = EL.PendingSituations,
				pendingSlots = EL.PendingSlots and SerializePendingSlots(EL.PendingSlots),
			};
		else
			PlumberDB_PC.TransmogRestorePending = nil;
		end
	end
	EL.SavePendingToDB = SavePendingToDB;

	function EL.WipePendingAppearanceFromDB(includeSituations, includeLastViewedOutfitID)
		EL.PendingSnapshot = nil;
		EL.PendingSlots = nil;
		EL.PendingShoulderSecondary = nil;
		EL.PendingShoulderDisplayTypes = nil;
		EL.PendingWeaponOptions = nil;
		if includeSituations then
			EL.PendingSituations = nil;
		end
		if includeLastViewedOutfitID then
			EL.LastViewedOutfitID = nil;
		end
		EL.SavePendingToDB();
	end

	function EL.LoadPendingFromDB()
		EL.LastViewedOutfitID = PlumberDB_PC and PlumberDB_PC.TransmogRestoreLastOutfit;

		local saved = PlumberDB_PC and PlumberDB_PC.TransmogRestorePending;
		if saved then
			if type(saved.snapshot) == "string" then
				EL.PendingSnapshot = DeserializeSnapshot(saved.snapshot);
			else

				EL.PendingSnapshot = saved.snapshot;
			end
			EL.PendingShoulderSecondary = saved.shoulderSecondary;
			EL.PendingShoulderDisplayTypes = saved.shoulderDisplayTypes;
			EL.PendingWeaponOptions = saved.weaponOptions;
			EL.PendingSituations = saved.situations;

			EL.PendingSlots = EL.PendingSnapshot and DeserializePendingSlots(saved.pendingSlots);
		end
	end

	local isRestoringPending = false;

	local function CapturePending()
		if not EL.enabled or isRestoringPending then return; end

		EL.FixStaleLeftShoulder();

		local liveList = TransmogFrame.CharacterPreview:GetItemTransmogInfoList();

		EL.LiveShoulderInfo = liveList[3];
		EL.LiveShoulderDisplayTypes = EL.CaptureShoulderDisplayTypes();

		local outfitID = C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID();
		local isSameOutfit = EL.LastViewedOutfitID == outfitID;
		EL.LastViewedOutfitID = outfitID;
		local pendingSlots, shoulderSecondary = EL.CapturePendingSlots(liveList, EL.PendingSnapshot, EL.PendingSlots);
		local weaponOptions, optionsShoulderSecondary = EL.CaptureWeaponOptionsPending(EL.PendingWeaponOptions);
		if optionsShoulderSecondary ~= nil then
			shoulderSecondary = optionsShoulderSecondary;
		end
		local hasTransmogsPending = next(pendingSlots) ~= nil or weaponOptions ~= nil;

		if hasTransmogsPending then
			EL.PendingSnapshot = liveList;
			EL.PendingSlots = pendingSlots;
			EL.PendingWeaponOptions = weaponOptions;
			EL.PendingShoulderDisplayTypes = pendingSlots[3] and EL.LiveShoulderDisplayTypes or nil;
			if shoulderSecondary ~= nil then
				EL.PendingShoulderSecondary = shoulderSecondary;
			elseif not pendingSlots[3] then

				EL.PendingShoulderSecondary = nil;
			elseif isSameOutfit then

				EL.PendingShoulderSecondary = GetSecondarySlotState();
			end

			local displayTypes = EL.PendingShoulderDisplayTypes;
			if displayTypes and displayTypes[SHOULDER_RIGHT] == displayTypes[SHOULDER_LEFT] then
				EL.PendingShoulderSecondary = false;
			end
		else
			EL.PendingSnapshot = nil;
			EL.PendingSlots = nil;
			EL.PendingWeaponOptions = nil;
			EL.PendingShoulderSecondary = nil;
			EL.PendingShoulderDisplayTypes = nil;
		end

		local hasSituationsPending = C_TransmogOutfitInfo.HasPendingOutfitSituations();
		EL.PendingSituations = hasSituationsPending and EL.CaptureSituationsPending() or nil;

		SavePendingToDB();
	end

	function EL.TryCapturePending()
		if not EL.capturePendingQueued then
			EL.capturePendingQueued = true;
			C_Timer.After(0, function()
				EL.capturePendingQueued = nil;
				CapturePending();
			end);
		end
	end

	local function RestoreViewedOutfit(outfitID)
		if outfitID == nil then return; end
		if outfitID == C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID() then return; end

		if outfitID == 0 or C_TransmogOutfitInfo.GetOutfitInfo(outfitID) then
			C_TransmogOutfitInfo.ChangeViewedOutfit(outfitID);
		end
	end

	local function OnSlotSelected(_, slotFrame)
		local transmogLocation = slotFrame and slotFrame.slotData and slotFrame.slotData.transmogLocation;
		EL.LastSelectedSlot = transmogLocation and transmogLocation:GetSlot();
	end

	local function ReselectShoulderOnOutfitSwitch()
		if EL.LastSelectedSlot ~= SHOULDER_LEFT then return; end

		local slotFrame = GetShoulderSlotFrame(true) or GetShoulderSlotFrame(false);
		if slotFrame then
			TransmogFrame:SelectSlot(slotFrame, true);
		end
	end

	local function ApplyPendingSnapshot(snapshot, pendingSlots, shoulderSecondary, weaponOptions)
		if not snapshot then return; end

		EL.RestoreShoulderSecondaryState(shoulderSecondary);
		EL.ApplySnapshotToPending(snapshot, pendingSlots or {});

		EL.RestoreShoulderDisplayTypes(EL.PendingShoulderDisplayTypes);

		EL.RestoreWeaponOptionsPending(weaponOptions);
	end

	local function RestoreAllPending()

		isRestoringPending = true;

		if EL.PendingSnapshot then
			RestoreViewedOutfit(EL.LastViewedOutfitID);
		end
		ApplyPendingSnapshot(EL.PendingSnapshot, EL.PendingSlots, EL.PendingShoulderSecondary, EL.PendingWeaponOptions);
		EL.RestoreSituationsPending(EL.PendingSituations);
		isRestoringPending = false;

	end

	local function ReapplyPendingOnOutfitSwitch()

		EL.LastViewedOutfitID = C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID();
		if EL.PendingSnapshot or EL.PendingSituations then
			isRestoringPending = true;

			ApplyPendingSnapshot(EL.PendingSnapshot, EL.PendingSlots, EL.PendingShoulderSecondary, EL.PendingWeaponOptions);
			EL.RestoreSituationsPending(EL.PendingSituations);
			isRestoringPending = false;
		end
		ReselectShoulderOnOutfitSwitch();
	end

	local isHandlingSituationsChanged = false;

	local function PendingStillApplied()
		if EL.PendingSnapshot and EL.PendingSlots then
			local liveList = TransmogFrame.CharacterPreview:GetItemTransmogInfoList();
			for invSlotID in pairs(EL.PendingSlots) do
				local liveInfo = liveList[invSlotID];
				local recordedInfo = EL.PendingSnapshot[invSlotID];
				if not (liveInfo and recordedInfo and SameAppearance(liveInfo, recordedInfo)) then
					return false;
				end
			end
		end

		if EL.PendingWeaponOptions then
			for _, record in ipairs(EL.PendingWeaponOptions) do
				local weaponOption, transmogID, illusionID = record[2], record[3], record[4];
				local slot = EL.GetRecordSlot(record);
				if slot then
					if transmogID then
						local info = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Appearance, weaponOption);
						if not (info and info.transmogID == transmogID) then return false; end
					end
					if illusionID then
						local info = C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, Enum.TransmogType.Illusion, weaponOption);
						if not (info and info.transmogID == illusionID) then return false; end
					end
				end
			end
		end

		return true;
	end

	local function OnSituationsChanged()

		if isHandlingSituationsChanged then return; end
		isHandlingSituationsChanged = true;

		local wipedTransmogs = (EL.PendingSnapshot or EL.PendingWeaponOptions) and not PendingStillApplied();

		local isOutfitSwitch = EL.LastViewedOutfitID and EL.LastViewedOutfitID ~= C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID();
		local wipedSituations = isOutfitSwitch and EL.PendingSituations and not C_TransmogOutfitInfo.HasPendingOutfitSituations();

		if not (wipedTransmogs or wipedSituations) then
			EL.TryCapturePending();
		else
			isRestoringPending = true;
			if wipedTransmogs then
				ApplyPendingSnapshot(EL.PendingSnapshot, EL.PendingSlots, EL.PendingShoulderSecondary, EL.PendingWeaponOptions);
			end
			if wipedSituations then
				EL.RestoreSituationsPending(EL.PendingSituations);
			end
			isRestoringPending = false;
		end

		isHandlingSituationsChanged = false;
	end

	local function FixShoulderSecondaryToggle()
		if not HAS_ARMOR_OPTIONS then
			local isSeparated = GetSecondarySlotState();
			local rightDisplayType = EL.LiveShoulderDisplayTypes and EL.LiveShoulderDisplayTypes[SHOULDER_RIGHT];
			if rightDisplayType then

				EL.RestoreShoulderDisplayTypes({[SHOULDER_LEFT] = rightDisplayType});
			elseif EL.LiveShoulderInfo then
				EL.ReapplyShoulderAppearance(EL.LiveShoulderInfo, isSeparated);
			end
		end

		if not TransmogFrame.CharacterPreview:GetSelectedSlotData() then
			local rightSlotFrame = GetShoulderSlotFrame(false);
			if rightSlotFrame then
				TransmogFrame:SelectSlot(rightSlotFrame, true);
			end
		end
	end

	local function OnTrackedEvent(_, event)

		if not EL.enabled or isRestoringPending or not TransmogFrame:IsVisible() then return end;

		if event == "VIEWED_TRANSMOG_OUTFIT_CHANGED" then
			ReapplyPendingOnOutfitSwitch();
		elseif event == "VIEWED_TRANSMOG_OUTFIT_SITUATIONS_CHANGED" then
			OnSituationsChanged();
		elseif event == "VIEWED_TRANSMOG_OUTFIT_SECONDARY_SLOTS_CHANGED" then
			FixShoulderSecondaryToggle();
		else
			EL.TryCapturePending();
		end
	end

	local function TransmogFrame_OnShow()
		if not EL.enabled then return end;

		if C_Transmog.IsAtTransmogNPC() then
			API.RegisterFrameForEvents(EL, TRACKED_EVENTS);
			RestoreAllPending();
		end
	end

	local function TransmogFrame_OnHide()
		API.UnregisterFrameForEvents(EL, TRACKED_EVENTS);
		addon.HideCustomPopup(POPUP_IDENTIFIER);
	end

	local function OnStaticPopupShown(_, _, _, data)
		if not EL.enabled then return; end
		local hasPending = C_TransmogOutfitInfo.HasPendingOutfitTransmogs() or C_TransmogOutfitInfo.HasPendingOutfitSituations();
		if not hasPending then return; end

		local confirmCallback = data and data.confirmCallback;
		if confirmCallback then
			if addon.GetDBBool(DBKEY_ALWAYS_MOVE_CHANGED) or (not C_Transmog.IsAtTransmogNPC()) then
				confirmCallback();
			else
				local checkboxTempDBKey = POPUP_IDENTIFIER.."_TEMP";
				addon.SetDBValue(checkboxTempDBKey, nil)

				addon.ShowCustomPopup({
					identifier = POPUP_IDENTIFIER,
					text = L["Outfit Popup Warning"],

					buttons = {
						{label = L["Outfit Popup Move Changes"], tooltip = L["Outfit Popup Move Changes Tooltip"], closePopup = true, onClickFunc = function()
								addon.SetDBValue(DBKEY_ALWAYS_MOVE_CHANGED, addon.GetDBBool(checkboxTempDBKey));
								confirmCallback();
							end
						},
						{label = L["Outfit Popup Discard Changes"], tooltip = L["Outfit Popup Discard Changes Tooltip"], closePopup = true,
							onClickFunc = function()
								EL.WipePendingAppearanceFromDB(true);
								confirmCallback();
							end
						},
						{label = CANCEL, closePopup = true, onClickFunc = function() addon.SetDBValue(DBKEY_ALWAYS_MOVE_CHANGED, false); end},
					},

					widgets = {
						{type = "checkbox", label = L["Outfit Popup Always Move Changes Over"], tooltip = L["Outfit Popup Always Move Changes Over Tooltip"], dbKey = checkboxTempDBKey},
					},

					onHideFunc = function()
						addon.SetDBValue(checkboxTempDBKey, nil);
					end,
				});
			end

			return true;
		else
			return;
		end
	end

	local function HookExplicitClears()
		local originalClearTransmogs = C_TransmogOutfitInfo.ClearAllPendingTransmogs;
		C_TransmogOutfitInfo.ClearAllPendingTransmogs = function(...)
			if TransmogFrame:IsVisible() then
				EL.WipePendingAppearanceFromDB();
			end
			return originalClearTransmogs(...);
		end;

		local originalClearSituations = C_TransmogOutfitInfo.ClearAllPendingSituations;
		C_TransmogOutfitInfo.ClearAllPendingSituations = function(...)
			if TransmogFrame:IsVisible() then
				EL.PendingSituations = nil;
				EL.SavePendingToDB();
			end
			return originalClearSituations(...);
		end;

		local originalCommitAllPending = C_TransmogOutfitInfo.CommitAndApplyAllPending;
		C_TransmogOutfitInfo.CommitAndApplyAllPending = function(...)
			if TransmogFrame:IsVisible() then
				EL.WipePendingAppearanceFromDB(true);
			end
			return originalCommitAllPending(...);
		end;
	end

	local function OnRefreshSlots()
		local f = TransmogFrame.CharacterPreview;

		local mainOrOHSlotSelected = f.selectedSlotData and f.selectedSlotData.transmogLocation:IsEitherHand();
		local rangedSlotSelected = f.selectedSlotData and f.selectedSlotData.transmogLocation:IsRangedSlot();
		local previewRangedWeapon = C_PaperDollInfo.IsRangedSlotShown() and ((C_CVar.GetCVarBool("transmogPreviewedWeaponToggle") and not mainOrOHSlotSelected) or rangedSlotSelected);

		if previewRangedWeapon then return; end

		local actor = f.ModelScene:GetPlayerActor();
		if not actor then return; end

		local weaponSlotItemTransmogInfo = {};

		for slotFrame in f.CharacterAppearanceSlotFramePool:EnumerateActive() do
			local transmogLocation = slotFrame:GetTransmogLocation();
			if transmogLocation then
				local slotID = transmogLocation:GetSlotID();
				if slotID == 16 or slotID == 17 then
					local illusionSlotFrame = slotFrame:GetIllusionSlotFrame();
					local illusionID = Constants.Transmog.NoTransmogID;
					if illusionSlotFrame then
						local illusionSlotInfo = illusionSlotFrame:GetSlotInfo();
						if illusionSlotInfo and illusionSlotInfo.warning ~= Enum.TransmogOutfitSlotWarning.WeaponDoesNotSupportIllusions then
							illusionID = illusionSlotInfo.transmogID;
						end
					end

					local secondaryAppearanceID = Constants.Transmog.NoTransmogID;
					local appearanceID = slotFrame:GetEffectiveTransmogID();
					local itemTransmogInfo = ItemUtil.CreateItemTransmogInfo(appearanceID, secondaryAppearanceID, illusionID);

					local mainHandCategoryID;
					local isLegionArtifact = false;
					if transmogLocation:IsMainHand() then
						mainHandCategoryID = C_TransmogOutfitInfo.GetItemModifiedAppearanceEffectiveCategory(appearanceID);
						isLegionArtifact = TransmogUtil.IsCategoryLegionArtifact(mainHandCategoryID);
						itemTransmogInfo:ConfigureSecondaryForMainHand(isLegionArtifact);
					end

					if appearanceID == Constants.Transmog.NoTransmogID then
						actor:UndressSlot(slotID);
					else
						local slotToSetID = slotID;
						weaponSlotItemTransmogInfo[slotToSetID] = itemTransmogInfo;
					end
				end
			end
		end

		for slotToSetID = 17, 16, -1 do
			if weaponSlotItemTransmogInfo[slotToSetID] then
				actor:SetItemTransmogInfo(weaponSlotItemTransmogInfo[slotToSetID], slotToSetID);
			end
		end
	end

	function EL.SnapshotFrame_OnLoad(TransmogFrame)
		EL.LoadPendingFromDB();

		if EL.snapshotHooked then return end;
		EL.snapshotHooked = true;

		EL:SetScript("OnEvent", OnTrackedEvent);
		TransmogFrame:HookScript("OnShow", TransmogFrame_OnShow);
		TransmogFrame:HookScript("OnHide", TransmogFrame_OnHide);

		hooksecurefunc(TransmogFrame, "SelectSlot", OnSlotSelected);
		hooksecurefunc(TransmogFrame.CharacterPreview, "RefreshSlots", OnRefreshSlots);
		HookExplicitClears();

		if TransmogFrame:IsShown() then
			TransmogFrame_OnShow();
		end

		addon.StaticPopupUtil:SetStaticPopupHandler("TRANSMOG_PENDING_CHANGES", OnStaticPopupShown);
	end
end

do
	local function EnableModule(state)
		if state and not EL.enabled then
			EL.enabled = true;
			addon.BlizzardFrameUtil:AddFrameModifier("TransmogFrame", EL.SnapshotFrame_OnLoad);
		elseif (not state) and EL.enabled then
			EL.enabled = nil;
			addon.BlizzardFrameUtil:RemoveFrameModifier("TransmogFrame", EL.SnapshotFrame_OnLoad);
			EL.WipePendingAppearanceFromDB(true, true);
			addon.SetDBValue(DBKEY_ALWAYS_MOVE_CHANGED, false);
		end
	end

	local moduleData = {
		name = L["ModuleName TransmogRaestorePending"],
		dbKey = "TransmogRaestorePending",
		description = L["ModuleDescription TransmogRaestorePending"],
		toggleFunc = EnableModule,
		moduleAddedTime = 1788800000,
		categoryKeys = {"Collection"},
		consultant = 2,
	};

	addon.ControlCenter:AddModule(moduleData);
end