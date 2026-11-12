local addonName, addon = ...;
local WQT = addon.WQT;
local WQT_ObjectiveTrackerIndex = {};

-- lnui: 本文件为 12.1.5 追踪器污染（wowuibugs#882）改造版，改动原则：
-- lnui: 1) 不再 hook ObjectiveTrackerManager.UpdateAll / ObjectiveTrackerFrame.Show / QuestMapFrame.Show，
-- lnui:    WQT 代码不再进入暴雪追踪器自身的更新执行链；追踪器何时重排由暴雪自己决定。
-- lnui: 2) 不再从 WQT 侧调用任何会触发追踪器重排的暴雪 Lua 函数（QuestUtil.*、ObjectiveTrackerManager:UpdateAll 等）。
-- lnui: 3) 编号图层只在“非受限状态”刷新：战斗中或 C_Secrets.ShouldAurasBeSecret() 为真时直接跳过，
-- lnui:    避免在秘文（secret）上下文里改写暴雪受保护控件的可视状态。
-- lnui: 4) 只做可视层改动（图集、文字、显隐），不触发容器 MarkDirty，因此不会间接造成一次“被污染的排版”。

local indexTexts = setmetatable({}, { __mode = "k" });

-- lnui: 调用暴雪方法（如 POI 按钮的 UpdateButtonStyle）一律走 securecall，
-- lnui: 保证这些纯可视操作不会把插件 taint 带进暴雪的代码路径。
local function SecureCall(func, ...)
	if (type(func) ~= "function") then
		return;
	end
	local ok, result1 = pcall(securecall, func, ...);
	if (ok) then
		return result1;
	end
	return func(...);
end

local function UpdatePOIButtonStyle(poiButton)
	if (not poiButton or not poiButton.UpdateButtonStyle) then
		return;
	end
	SecureCall(poiButton.UpdateButtonStyle, poiButton);
end


local QUEST_POI_ROUND_ATLAS = "UI-QuestPoi-QuestNumber";
local QUEST_POI_SUPER_TRACKED_ATLAS = "UI-QuestPoi-QuestNumber-SuperTracked";

-- lnui: 受限状态判定。秘文光环期间任何“被污染的排版”都会在 ShouldShowMawBuffs 里报错，
-- lnui: 所以此时干脆不参与追踪器/地图/任务日志的编号刷新，保持现状。
local function IsRestrictedForTrackerWork()
	if (InCombatLockdown()) then
		return true;
	end
	if (C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret()) then
		return true;
	end
	return false;
end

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
	local text = indexTexts[poiButton];
	if (text) then
		return text;
	end

	text = poiButton:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 0.82, 0, 1);
	text:ClearAllPoints();
	text:SetPoint("CENTER", poiButton, "CENTER", 0, 0);
	text:Hide();

	indexTexts[poiButton] = text;
	return text;
end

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

	local text = indexTexts[poiButton];
	if (text) then
		text:Hide();
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		poiButton.Display.Icon:Show();
	end

	-- lnui: 原样交回暴雪自己的按钮样式（含贴图文件/TexCoord 的处理），
	-- lnui: 但经 securecall 执行，插件不再污染这条调用。
	UpdatePOIButtonStyle(poiButton);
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
	local questCompleteStyle = POIButtonUtil and POIButtonUtil.Style and POIButtonUtil.Style.QuestComplete;

	local function ProcessPin(pin)
		local questId = pin:GetQuestID();
		if (questId and pin.Display) then
			ResetPOIIndex(pin);

			if (IsWorldQuest(questId)) then
				return;
			end

			if (pin.style ~= questCompleteStyle) then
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
		if (indexTexts[child]) then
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
	local text = indexTexts[poiButton];
	if (text) then
		return text;
	end

	text = poiButton:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	local font, size = GameFontNormal:GetFont();
	text:SetFont(font, size, "OUTLINE");
	text:SetTextColor(1, 0.82, 0, 1);
	text:ClearAllPoints();
	text:SetPoint("CENTER", poiButton, "CENTER", 1, 0);
	text:Hide();

	indexTexts[poiButton] = text;
	return text;
end

local function HideIndexText(poiButton)
	local text = poiButton and indexTexts[poiButton];
	if (text) then
		text:Hide();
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

-- lnui: 原实现按 GetTop() 排序，这里改用追踪器自己分配的 uiOrder；
-- lnui: 既省掉对受保护框体几何的读取（12.x 里几何值可能变成 secret），顺序也与暴雪一致。
local function GetModuleSortOrder(moduleFrame)
	local order = moduleFrame.uiOrder;
	if (type(order) ~= "number") then
		return math.huge;
	end
	return order;
end

local function EnumerateVisibleQuestModules()
	local modules = {};
	for moduleFrame in pairs(ObjectiveTrackerManager.moduleToContainerMap) do
		if (IsQuestTrackerModule(moduleFrame)) then
			tinsert(modules, moduleFrame);
		end
	end

	table.sort(modules, function(a, b) return GetModuleSortOrder(a) < GetModuleSortOrder(b); end);

	return modules;
end

local function UpdateObjectiveTrackerIndexes(questsOnMapFound)
	if (not ObjectiveTrackerFrame or not ObjectiveTrackerFrame:IsShown()) then
		return;
	end
	if (not ObjectiveTrackerManager or not ObjectiveTrackerManager.moduleToContainerMap) then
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

-- lnui: 注意这里没有任何对暴雪追踪器更新函数的 hook，也不再调用 ObjectiveTrackerManager:UpdateAll()。
local function UpdateEnumeration()
	if (IsRestrictedForTrackerWork()) then
		return;
	end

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

local function TryRegisterEvent(frame, event)
	local ok = pcall(frame.RegisterEvent, frame, event);
	return ok;
end

local eventFrame = CreateFrame("Frame");
TryRegisterEvent(eventFrame, "QUEST_LOG_UPDATE");
TryRegisterEvent(eventFrame, "QUEST_WATCH_LIST_CHANGED");
TryRegisterEvent(eventFrame, "PLAYER_LOGIN");
TryRegisterEvent(eventFrame, "PLAYER_REGEN_ENABLED");
TryRegisterEvent(eventFrame, "ADDON_RESTRICTION_STATE_CHANGED");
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

WQT_CallbackRegistry:RegisterCallback("WQT.SettingChanged", function(_, categoryID, tag)
	if (tag == "QUEST_LIST_INDEX" or tag == "TRACKER_INDEX" or tag == "MAP_INDEX") then
		ScheduleUpdate(0);
	end
end);
