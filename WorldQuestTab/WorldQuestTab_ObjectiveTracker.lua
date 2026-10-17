local addonName, addon = ...
local WQT = addon.WQT;
local _V = addon.variables;
local _M = addon.mixins;

------------------------------------------------------------------
-- Quest numbering for the game's default UI, ported from
-- WorldQuestTracker's "numerate_quests" feature:
--   - Objective Tracker (right-hand quest tracker):  "..." -> 1, 2, 3, ...
--   - World map quest pins (POIs):                   icon  -> 1, 2, 3, ...
--   - Quest log on the world map (QuestMapFrame):    rows  -> 1, 2, 3, ...
--
-- Numbering order: quests on the currently shown map are sorted by
-- quest name and numbered; the quest log rows and the tracker rows
-- reuse those same numbers (matched by questID) so all three places
-- agree. When the map has no quests (e.g. map not open), the tracker
-- is numbered by its on-screen order instead.
--
-- Display mode (matches the Objective Tracker, verified against the
-- 12.1.5 UI source):
--   A quest POI button shows a circular quest-poi marker on its
--   NormalTexture ("UI-QuestPoi-QuestNumber" - the round quest-poi
--   ring, which is what the tracker shows as the "circle") plus the
--   "..." progress icon on Display.Icon. The tracker always uses the
--   plain QuestInProgress style, so it shows the round ring; map pins
--   and quest-log rows instead follow the quest classification
--   (campaign/important/...), which swaps NormalTexture to a
--   different marker (e.g. the campaign marker). To make all three
--   places look identical, the number code forces NormalTexture back
--   to the standard round ring and hides Display.Icon, then centers
--   the number on the button.
--   Map pins and quest-log row icons are all POI buttons derived from
--   POIButtonTemplate (GetQuestID()/SetQuestID store questID on the
--   button itself).
--   Quest log on the map: WorldMapFrame.QuestLog == QuestMapFrame.
--   The quest list lives in QuestMapFrame.QuestsFrame.ScrollFrame.
--   Contents. Every quest title row is a QuestLogTitleTemplate button
--   (questID + Text) with a quest POIButton attached at its left edge
--   via GetButtonForQuest; that POIButton is a direct child of
--   Contents (Button + NormalTexture + questID), so rows are matched
--   by questID through it.
--   The Objective Tracker's POI buttons show "..." on Display.Icon;
--   that path (Display-based) is kept as-is since it is confirmed to
--   work.
------------------------------------------------------------------

local WQT_ObjectiveTrackerIndex = {};

local function IsQuestTrackerModule(moduleFrame)
	return (type(moduleFrame) == "table")
		and moduleFrame.GetObjectType
		and moduleFrame:GetObjectType() == "Frame"
		and moduleFrame:IsShown()
		and moduleFrame.ContentsFrame ~= nil;
end

------------------------------------------------------------------
-- Common helpers for POI buttons (map pins + quest log row icons)
------------------------------------------------------------------

-- Create (or reuse) the number text shown centered on a POI button
local function GetOrCreatePOIIndexText(poiButton)
	if (poiButton.WQTIndexText) then
		return poiButton.WQTIndexText;
	end

	local text = poiButton:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 1, 1, 1);
	text:ClearAllPoints();
	text:SetPoint("CENTER", poiButton, "CENTER", 0, 0);
	text:Hide();

	poiButton.WQTIndexText = text;
	return text;
end

-- The standard round quest-poi marker shown on NormalTexture. Using the
-- same atlas as the Objective Tracker makes the number look identical in
-- all three places (round ring + number instead of the campaign/important
-- marker + number). The -SuperTracked variant is the highlighted ring used
-- when the quest is super-tracked (clicking a quest number on the right-hand
-- tracker super-tracks that quest).
local QUEST_POI_ROUND_ATLAS = "UI-QuestPoi-QuestNumber";
local QUEST_POI_SUPER_TRACKED_ATLAS = "UI-QuestPoi-QuestNumber-SuperTracked";

-- True when the quest behind this POI button is super-tracked (the state the
-- right-hand tracker switches to when its quest number is clicked).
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

	-- Round ring, same as the right-hand quest tracker; use the highlighted
	-- ring while the quest is super-tracked so it matches the tracker's
	-- selected look
	if (poiButton.NormalTexture) then
		poiButton.NormalTexture:SetAtlas(GetQuestPoiRingAtlas(poiButton));
		poiButton.NormalTexture:Show();
	end

	-- Hide the "..." progress icon
	if (poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Hide();
	end

	local text = GetOrCreatePOIIndexText(poiButton);
	text:SetText(index);
	text:Show();
end

-- Restore the official icon (re-run the style update) and hide our number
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

------------------------------------------------------------------
-- 1) World map quest pins (POIs)
------------------------------------------------------------------

local function GetQuestMapCanvas()
	if (C_MapCanvas and C_MapCanvas.GetCurrentMapCanvas) then
		return C_MapCanvas.GetCurrentMapCanvas();
	end
	return nil;
end

-- Enumerate quest pins from whatever map is currently shown. The quest log
-- pins live on the WorldMapFrame canvas in 11.0+; fall back to the current
-- map canvas API when WorldMapFrame is not available.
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

-- Collect quest pins from the currently shown map, sorted by quest name.
-- Duplicate pins for the same quest (regular + world quest providers) are
-- merged so both show the same number. Also resets the icon of every pin.
local function CollectMapQuestPins()
	local questsOnMapFound = {};
	local questByID = {};

	local function ProcessPin(pin)
		local questId = pin:GetQuestID();
		if (questId and pin.Display) then
			ResetPOIIndex(pin);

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

------------------------------------------------------------------
-- 2) Quest log on the world map (QuestMapFrame)
------------------------------------------------------------------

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

-- Hide every number we previously set on quest log rows and restore icons
local function ResetQuestLogRows()
	local questContents = GetQuestLogContents();
	if (not questContents) then return; end

	for _, child in ipairs({questContents:GetChildren()}) do
		if (child.WQTIndexText) then
			ResetPOIIndex(child);
		end
	end
end

-- Find the quest POI button (the icon at the left of a quest title row) for
-- a questID. Those buttons are direct children of Contents: they are Buttons
-- with questID and NormalTexture (title rows have Text but no NormalTexture,
-- objective rows are Frames).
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

	-- Number rows matching quests found on the map (same number as the pin).
	for i = 1, #questsOnMapFound do
		local questId = questsOnMapFound[i].questId;
		local poiButton = FindQuestLogRow(questContents, questId);
		if (poiButton) then
			SetPOIIndex(poiButton, i);
		end
	end
end

------------------------------------------------------------------
-- 3) Objective Tracker (right-hand quest tracker)
------------------------------------------------------------------

-- Create (or reuse) the index number text shown where the icon used to be
local function GetOrCreateIndexText(display)
	if (display.WQTIndexText) then
		return display.WQTIndexText;
	end

	local text = display:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 1, 1, 1);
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

	-- Sort by screen position (top to bottom) so the numbers follow the visual order
	table.sort(modules, function(a, b) return (a:GetTop() or 0) > (b:GetTop() or 0); end);

	return modules;
end

local function UpdateObjectiveTrackerIndexes(questsOnMapFound)
	local bFoundQuestsOnMap = #questsOnMapFound > 0;
	local questIdToButton = {};
	local questIndex = 0;

	if (not WQT.settings.list.index) then
		-- Reset: restore the "..." icons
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
					if (bFoundQuestsOnMap) then
						-- Numbered later with the map number, matched by questID
						questIdToButton[child.poiQuestID] = poiButton;
					else
						-- Map has no quests: number by on-screen order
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

------------------------------------------------------------------
-- Master update
------------------------------------------------------------------

local function UpdateEnumeration()
	local questsOnMapFound = {};

	-- World map pins
	if (WQT.settings.list.index) then
		questsOnMapFound = CollectMapQuestPins();
		for i = 1, #questsOnMapFound do
			local entry = questsOnMapFound[i];
			for _, pin in ipairs(entry.pins) do
				SetPOIIndex(pin, i);
			end
		end
	else
		-- Reset pins
		EnumerateQuestPins(function(pin)
			ResetPOIIndex(pin);
		end);
	end

	-- Quest log on the world map (same numbers as the pins)
	UpdateQuestLogIndexes(questsOnMapFound);

	-- Objective Tracker (map numbers when available, else on-screen order)
	UpdateObjectiveTrackerIndexes(questsOnMapFound);
end

WQT_ObjectiveTrackerIndex.Update = UpdateEnumeration;
addon.WQT_ObjectiveTrackerIndex = WQT_ObjectiveTrackerIndex;

------------------------------------------------------------------
-- Events
------------------------------------------------------------------

-- Refresh whenever quests/tracking change, and once after login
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

-- Super-tracking changes (clicking a quest number on the tracker or a pin)
-- rebuild the pins and the highlighted ring; refresh so all three places
-- stay in sync.
EventRegistry:RegisterCallback("Supertracking.OnChanged", function()
	C_Timer.After(0, UpdateEnumeration);
end);

-- Refresh when the map is shown / maximized / minimized (pins and the
-- quest log rows get rebuilt)
EventRegistry:RegisterCallback("WorldMapOnShow", function()
	C_Timer.After(0, UpdateEnumeration);
end);
EventRegistry:RegisterCallback("WorldMapMaximized", function()
	C_Timer.After(0, UpdateEnumeration);
end);
EventRegistry:RegisterCallback("WorldMapMinimized", function()
	C_Timer.After(0, UpdateEnumeration);
end);

-- Refresh whenever the Objective Tracker is shown again (e.g. after hiding it)
if (ObjectiveTrackerFrame) then
	ObjectiveTrackerFrame:HookScript("OnShow", function()
		C_Timer.After(0, UpdateEnumeration);
	end);
end

-- Refresh whenever the quest log on the map becomes visible (its rows are
-- built lazily when QuestMapFrame shows)
if (QuestMapFrame) then
	QuestMapFrame:HookScript("OnShow", function()
		C_Timer.After(0, UpdateEnumeration);
	end);
end

-- Refresh instantly when one of the settings is toggled
WQT_CallbackRegistry:RegisterCallback("WQT.SettingChanged", function(_, categoryID, tag)
	if (tag == "TRACKER_INDEX" or tag == "MAP_INDEX") then
		C_Timer.After(0, UpdateEnumeration);
	end
end);
