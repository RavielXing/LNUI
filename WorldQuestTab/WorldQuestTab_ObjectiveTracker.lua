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

			-- World quests keep their original icons (no index number)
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

local function GetOrCreateIndexText(display)
	if (display.WQTIndexText) then
		return display.WQTIndexText;
	end

	local text = display:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 0.82, 0, 1);
	text:ClearAllPoints();
	text:SetPoint("CENTER", display, "CENTER", 0, 0);
	text:Hide();

	display.WQTIndexText = text;
	return text;
end

local function HideIndexText(display)
	if (display and display.WQTIndexText) then
		display.WQTIndexText:Hide();
	end
	if (display and display.Icon) then
		display.Icon:Show();
	end
end

local function SetIndexText(display, index)
	if (not display) then return; end
	if (display.Icon) then
		display.Icon:Hide();
	end
	local text = GetOrCreateIndexText(display);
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
	local bFoundQuestsOnMap = #questsOnMapFound > 0;
	local questIdToButton = {};
	local questIndex = 0;

	if (not WQT.settings.list.index) then
		for _, moduleFrame in ipairs(EnumerateVisibleQuestModules()) do
			local contentsFrame = moduleFrame.ContentsFrame;
			for _, child in ipairs({contentsFrame:GetChildren()}) do
				local poiButton = child.poiButton;
				if (poiButton and poiButton.Display) then
					HideIndexText(poiButton.Display);
				end
			end
		end
		return;
	end

	for _, moduleFrame in ipairs(EnumerateVisibleQuestModules()) do
		local contentsFrame = moduleFrame.ContentsFrame;
		for _, child in ipairs({contentsFrame:GetChildren()}) do
			local poiButton = child.poiButton;
			if (poiButton and poiButton.Display and poiButton.Display.Icon) then
				if (child.poiQuestID and child.poiQuestID > 0 and not child.poiIsComplete) then
					if (IsWorldQuest(child.poiQuestID)) then
						-- World quests keep their original icons (no index number)
						HideIndexText(poiButton.Display);
					elseif (bFoundQuestsOnMap) then
						questIdToButton[child.poiQuestID] = poiButton;
					else
						questIndex = questIndex + 1;
						SetIndexText(poiButton.Display, questIndex);
					end
				else
					HideIndexText(poiButton.Display);
				end
			end
		end
	end

	if (bFoundQuestsOnMap) then
		for i = 1, #questsOnMapFound do
			local poiButton = questIdToButton[questsOnMapFound[i].questId];
			if (poiButton) then
				SetIndexText(poiButton.Display, i);
			end
		end
	end
end

local function UpdateEnumeration()
	local questsOnMapFound = {};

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
	UpdateObjectiveTrackerIndexes(questsOnMapFound);
end

WQT_ObjectiveTrackerIndex.Update = UpdateEnumeration;
addon.WQT_ObjectiveTrackerIndex = WQT_ObjectiveTrackerIndex;

local eventFrame = CreateFrame("Frame");
eventFrame:RegisterEvent("QUEST_LOG_UPDATE");
eventFrame:RegisterEvent("PLAYER_LOGIN");
eventFrame:SetScript("OnEvent", function(_, event)
	if (event == "PLAYER_LOGIN") then
		C_Timer.After(1, UpdateEnumeration);
	else
		C_Timer.After(0, UpdateEnumeration);
	end
end);

EventRegistry:RegisterCallback("Supertracking.OnChanged", function()
	C_Timer.After(0, UpdateEnumeration);
end);

EventRegistry:RegisterCallback("WorldMapOnShow", function()
	C_Timer.After(0, UpdateEnumeration);
end);
EventRegistry:RegisterCallback("WorldMapMaximized", function()
	C_Timer.After(0, UpdateEnumeration);
end);
EventRegistry:RegisterCallback("WorldMapMinimized", function()
	C_Timer.After(0, UpdateEnumeration);
end);

if (ObjectiveTrackerFrame) then
	ObjectiveTrackerFrame:HookScript("OnShow", function()
		C_Timer.After(0, UpdateEnumeration);
	end);
end

if (QuestMapFrame) then
	QuestMapFrame:HookScript("OnShow", function()
		C_Timer.After(0, UpdateEnumeration);
	end);
end

WQT_CallbackRegistry:RegisterCallback("WQT.SettingChanged", function(_, categoryID, tag)
	if (tag == "TRACKER_INDEX" or tag == "MAP_INDEX") then
		C_Timer.After(0, UpdateEnumeration);
	end
end);
