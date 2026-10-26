local addonName, addon = ...
local WQT = addon.WQT;
local _V = addon.variables;
local _M = addon.mixins;
local WQT_ObjectiveTrackerIndex = {};

local function IsQuestTrackerModule(moduleFrame)
	return (type(moduleFrame) == "table")
		and moduleFrame.GetObjectType
		and moduleFrame:GetObjectType() == "Frame"
		and moduleFrame:IsShown()
		and moduleFrame.ContentsFrame ~= nil;
end

local function IsWorldQuest(questId)
	if (not questId or questId <= 0) then
		return false;
	end
	if (C_QuestLog.IsWorldQuest) then
		return C_QuestLog.IsWorldQuest(questId);
	end
	if (QuestIsWorldQuest) then
		return QuestIsWorldQuest(questId);
	end
	return false;
end

local function GetOrCreatePOIIndexText(poiButton)
	if (poiButton.WQTIndexText) then
		return poiButton.WQTIndexText;
	end

	local text = poiButton:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 0.82, 0, 1);
	text:ClearAllPoints();
	text:SetPoint("CENTER", poiButton, "CENTER", 0, 0);
	text:Hide();

	poiButton.WQTIndexText = text;
	return text;
end

local QUEST_POI_ROUND_ATLAS = "UI-QuestPoi-QuestNumber";
local QUEST_POI_SUPER_TRACKED_ATLAS = "UI-QuestPoi-QuestNumber-SuperTracked";

local function IsQuestSuperTracked(poiButton)
	local questId = poiButton.questID or (poiButton.GetQuestID and poiButton:GetQuestID());
	if (questId) then
		return questId == C_SuperTrack.GetSuperTrackedQuestID();
	end
	if (poiButton.IsSelected) then
		return poiButton:IsSelected();
	end
	return false;
end

local function GetQuestPoiRingAtlas(poiButton)
	if (IsQuestSuperTracked(poiButton)) then
		return QUEST_POI_SUPER_TRACKED_ATLAS;
	end
	return QUEST_POI_ROUND_ATLAS;
end

local function SetPOIIndex(poiButton, index)
	if (not poiButton) then return; end

	if (poiButton.NormalTexture) then
		poiButton.NormalTexture:SetAtlas(GetQuestPoiRingAtlas(poiButton));
		poiButton.NormalTexture:Show();
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Hide();
	end

	local text = GetOrCreatePOIIndexText(poiButton);
	text:SetText(index);
	text:Show();
end

local function ResetPOIIndex(poiButton)
	if (not poiButton) then return; end

	if (poiButton.WQTIndexText) then
		poiButton.WQTIndexText:Hide();
	end

	if (poiButton.UpdateButtonStyle and poiButton.NormalTexture) then
		poiButton:UpdateButtonStyle();
		poiButton.NormalTexture:Show();
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Show();
	end
end

local function GetQuestMapCanvas()
	if (C_MapCanvas and C_MapCanvas.GetCurrentMapCanvas) then
		return C_MapCanvas.GetCurrentMapCanvas();
	end
	return nil;
end

local function EnumerateQuestPins(visitor)
	if (WorldMapFrame and WorldMapFrame.EnumeratePinsByTemplate) then
		for pin in WorldMapFrame:EnumeratePinsByTemplate("QuestPinTemplate") do
			visitor(pin);
		end
		for pin in WorldMapFrame:EnumeratePinsByTemplate("WorldMap_WorldQuestPinTemplate") do
			visitor(pin);
		end
		return;
	end

	local mapCanvas = GetQuestMapCanvas();
	if (mapCanvas and mapCanvas.EnumeratePinsByTemplate) then
		for pin in mapCanvas:EnumeratePinsByTemplate("QuestPinTemplate") do
			visitor(pin);
		end
	end
end

local function CollectMapQuestPins()
	local questsOnMapFound = {};
	local questByID = {};

	local function ProcessPin(pin)
		local questId = pin:GetQuestID();
		if (questId and pin.Display) then
			ResetPOIIndex(pin);

			if (IsWorldQuest(questId)) then
				return;
			end

			if (pin.style ~= POIButtonUtil.Style.QuestComplete) then
				local entry = questByID[questId];
				if (not entry) then
					entry = {
						questId = questId,
						questName = C_QuestLog.GetTitleForQuestID(questId) or "",
						pins = {},
					};
					questByID[questId] = entry;
					tinsert(questsOnMapFound, entry);
				end
				tinsert(entry.pins, pin);
			end
		end
	end

	EnumerateQuestPins(ProcessPin);

	table.sort(questsOnMapFound, function(t1, t2) return t1.questName < t2.questName; end);

	return questsOnMapFound;
end

local function GetQuestLogContents()
	local questLog = WorldMapFrame and WorldMapFrame.QuestLog;
	if (not questLog or not questLog.QuestsFrame) then
		questLog = QuestMapFrame;
	end
	if (not questLog or not questLog.QuestsFrame) then
		return nil;
	end

	local questsFrame = questLog.QuestsFrame;
	if (questsFrame.ScrollFrame and questsFrame.ScrollFrame.Contents) then
		return questsFrame.ScrollFrame.Contents;
	end
	return questsFrame.Contents or nil;
end

local function ResetQuestLogRows()
	local questContents = GetQuestLogContents();
	if (not questContents) then return; end

	for _, child in ipairs({questContents:GetChildren()}) do
		if (child.WQTIndexText) then
			ResetPOIIndex(child);
		end
	end
end

local function FindQuestLogRow(questContents, questId)
	for _, child in ipairs({questContents:GetChildren()}) do
		if (child.questID == questId and child.NormalTexture and child:GetObjectType() == "Button") then
			return child;
		end
	end
	return nil;
end

local function UpdateQuestLogIndexes(questsOnMapFound)
	ResetQuestLogRows();

	if (not WQT.settings.list.index) then
		return;
	end

	local questContents = GetQuestLogContents();
	if (not questContents) then return; end

	for i = 1, #questsOnMapFound do
		local questId = questsOnMapFound[i].questId;
		local poiButton = FindQuestLogRow(questContents, questId);
		if (poiButton) then
			SetPOIIndex(poiButton, i);
		end
	end
end

local function GetOrCreateIndexText(poiButton)
	if (poiButton.WQTIndexText) then
		return poiButton.WQTIndexText;
	end

	local text = poiButton:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 0.82, 0, 1);
	text:ClearAllPoints();
	-- 参照物改为按钮本体 poiButton；原先锚 display 中心，display 相对按钮有偏移导致数字左偏
	text:SetPoint("CENTER", poiButton, "CENTER", 1, 0);
	text:Hide();

	poiButton.WQTIndexText = text;
	return text;
end

local function HideIndexText(poiButton)
	if (poiButton and poiButton.WQTIndexText) then
		poiButton.WQTIndexText:Hide();
	end
	if (poiButton and poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Show();
	end
end

local function SetIndexText(poiButton, index)
	if (not poiButton) then return; end
	if (poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Hide();
	end
	local text = GetOrCreateIndexText(poiButton);
	text:SetText(index);
	text:Show();
end

local function EnumerateVisibleQuestModules()
	local modules = {};
	for moduleFrame in pairs(ObjectiveTrackerManager.moduleToContainerMap) do
		if (IsQuestTrackerModule(moduleFrame)) then
			tinsert(modules, moduleFrame);
		end
	end

	table.sort(modules, function(a, b) return (a:GetTop() or 0) > (b:GetTop() or 0); end);

	return modules;
end

local function UpdateObjectiveTrackerIndexes(questsOnMapFound)
	if (not ObjectiveTrackerFrame or not ObjectiveTrackerFrame:IsShown()) then
		return;
	end

	local bFoundQuestsOnMap = #questsOnMapFound > 0;
	local questIdToButton = {};
	local questIndex = 0;

	if (not WQT.settings.list.index) then
		for _, moduleFrame in ipairs(EnumerateVisibleQuestModules()) do
			local contentsFrame = moduleFrame.ContentsFrame;
			if (contentsFrame) then
				for _, child in ipairs({contentsFrame:GetChildren()}) do
					local poiButton = child.poiButton;
					if (poiButton and poiButton.Display) then
						HideIndexText(poiButton);
					end
				end
			end
		end
		return;
	end

	for _, moduleFrame in ipairs(EnumerateVisibleQuestModules()) do
		local contentsFrame = moduleFrame.ContentsFrame;
		if (contentsFrame) then
			for _, child in ipairs({contentsFrame:GetChildren()}) do
				local poiButton = child.poiButton;
				if (poiButton and poiButton.Display and poiButton.Display.Icon) then
					if (child.poiQuestID and child.poiQuestID > 0 and not child.poiIsComplete) then
						if (IsWorldQuest(child.poiQuestID)) then
							HideIndexText(poiButton);
						elseif (bFoundQuestsOnMap) then
							questIdToButton[child.poiQuestID] = poiButton;
						else
							questIndex = questIndex + 1;
							SetIndexText(poiButton, questIndex);
						end
					else
						HideIndexText(poiButton);
					end
				end
			end
		end
	end

	if (bFoundQuestsOnMap) then
		for i = 1, #questsOnMapFound do
			local poiButton = questIdToButton[questsOnMapFound[i].questId];
			if (poiButton) then
				SetIndexText(poiButton, i);
			end
		end
	end
end

local function UpdateEnumeration()
	local questsOnMapFound = {};

	local bMapShown = WorldMapFrame and WorldMapFrame:IsShown();

	if (bMapShown) then
		if (WQT.settings.list.index) then
			questsOnMapFound = CollectMapQuestPins();
			for i = 1, #questsOnMapFound do
				local entry = questsOnMapFound[i];
				for _, pin in ipairs(entry.pins) do
					SetPOIIndex(pin, i);
				end
			end
		else
			EnumerateQuestPins(function(pin)
				ResetPOIIndex(pin);
			end);
		end

		UpdateQuestLogIndexes(questsOnMapFound);
	end

	UpdateObjectiveTrackerIndexes(questsOnMapFound);
end

WQT_ObjectiveTrackerIndex.Update = UpdateEnumeration;
addon.WQT_ObjectiveTrackerIndex = WQT_ObjectiveTrackerIndex;

local updateScheduled = false;
local reportedUpdateError = false;

local function ScheduleUpdate(delay)
	if (updateScheduled) then
		return;
	end
	updateScheduled = true;

	C_Timer.After(delay or 0, function()
		updateScheduled = false;

		local ok, err = pcall(UpdateEnumeration);
		if (not ok and not reportedUpdateError) then
			reportedUpdateError = true;
			geterrorhandler()(err);
		end
	end);
end

local eventFrame = CreateFrame("Frame");
eventFrame:RegisterEvent("QUEST_LOG_UPDATE");
eventFrame:RegisterEvent("PLAYER_LOGIN");
eventFrame:SetScript("OnEvent", function(_, event)
	if (event == "PLAYER_LOGIN") then
		ScheduleUpdate(1);
	else
		ScheduleUpdate(0);
	end
end);

EventRegistry:RegisterCallback("Supertracking.OnChanged", function()
	ScheduleUpdate(0);
end);

EventRegistry:RegisterCallback("WorldMapOnShow", function()
	ScheduleUpdate(0);
end);
EventRegistry:RegisterCallback("WorldMapMaximized", function()
	ScheduleUpdate(0);
end);
EventRegistry:RegisterCallback("WorldMapMinimized", function()
	ScheduleUpdate(0);
end);

if (ObjectiveTrackerFrame) then
	hooksecurefunc(ObjectiveTrackerFrame, "Show", function()
		ScheduleUpdate(0);
	end);
end

if (ObjectiveTrackerManager and ObjectiveTrackerManager.UpdateAll) then
	hooksecurefunc(ObjectiveTrackerManager, "UpdateAll", function()
		ScheduleUpdate(0);
	end);
end

if (QuestMapFrame) then
	hooksecurefunc(QuestMapFrame, "Show", function()
		ScheduleUpdate(0);
	end);
end

WQT_CallbackRegistry:RegisterCallback("WQT.SettingChanged", function(_, categoryID, tag)
	if (tag == "QUEST_LIST_INDEX" or tag == "TRACKER_INDEX" or tag == "MAP_INDEX") then
		ScheduleUpdate(0);
	end
end);
