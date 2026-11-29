local addonName, addon = ...;
local WQT = addon.WQT;
local WQT_ObjectiveTrackerIndex = {};

-- lnui: 本文件为 12.1.5 追踪器污染（wowuibugs#882）改造版，改动原则：
-- lnui: 1) 不再 hook ObjectiveTrackerManager.UpdateAll / ObjectiveTrackerFrame.Show / QuestMapFrame.Show，
-- lnui:    WQT 代码不再进入暴雪追踪器自身的更新执行链；追踪器何时重排由暴雪自己决定。
-- lnui: 2) 不再从 WQT 侧调用任何会触发追踪器重排的暴雪 Lua 函数（QuestUtil.*、ObjectiveTrackerManager:UpdateAll 等）。
-- lnui: 3) 编号图层只在“非受限状态”刷新：战斗中或光环进入秘文（secret）状态时直接跳过，
-- lnui:    避免在秘文上下文里改写暴雪受保护控件的可视状态。
-- lnui: 4) 只做可视层改动（图集、文字、显隐），不触发容器 MarkDirty，因此不会间接造成一次“被污染的排版”。
-- lnui: 5) 对暴雪追踪器/任务日志按钮的所有写入（建子区域、贴图、显隐、写文字）一律 securecall，
-- lnui:    不在暴雪对象树上留下带 taint 的区域与状态；追踪器的延迟排版（DirtiableMixin → RunNextFrame）
-- lnui:    才不会再以 WorldQuestTab 的身份执行，进而撞上秘文光环读取（wowuibugs#882）。

local indexTexts = setmetatable({}, { __mode = "k" });

-- lnui: 调用暴雪方法（如 POI 按钮的 UpdateButtonStyle、贴图、显隐、建子区域）一律走 securecall，
-- lnui: 保证这些纯可视操作不会把插件 taint 带进暴雪的代码路径与对象树。
-- lnui: 只有客户端没有 securecall 时才退回普通调用；securecall 内报错就放弃本次操作，不做 taint 重试。
local function SecureCall(func, ...)
	if (type(func) ~= "function") then
		return;
	end
	if (type(securecall) ~= "function") then
		return func(...);
	end
	local ok, result1 = pcall(securecall, func, ...);
	if (ok) then
		return result1;
	end
	return nil;
end

local function SetAtlasSecure(texture, atlas)
	if (texture and texture.SetAtlas) then
		SecureCall(texture.SetAtlas, texture, atlas);
	end
end

local function ShowSecure(region)
	if (region and region.Show) then
		SecureCall(region.Show, region);
	end
end

local function HideSecure(region)
	if (region and region.Hide) then
		SecureCall(region.Hide, region);
	end
end

local function SetTextSecure(fontString, value)
	if (fontString and fontString.SetText) then
		SecureCall(fontString.SetText, fontString, value);
	end
end

local function UpdatePOIButtonStyle(poiButton)
	if (not poiButton or not poiButton.UpdateButtonStyle) then
		return;
	end
	SecureCall(poiButton.UpdateButtonStyle, poiButton);
end

local QUEST_POI_ROUND_ATLAS = "UI-QuestPoi-QuestNumber";
local QUEST_POI_SUPER_TRACKED_ATLAS = "UI-QuestPoi-QuestNumber-SuperTracked";

-- lnui: 秘文（secret）光环判定。12.1.5 里 C_Secrets 不一定存在，缺失时用一次最便宜的光环读取做探针：
-- lnui: 受限状态下这次读取会抛错，正是 ShouldShowMawBuffs 报的那条 “Auras cannot be accessed when secret”。
-- lnui: “受限”结果缓存久一点（避免每帧都去撞一次错误），“正常”结果缓存短一点（战斗中出门要尽快恢复）。
local lastProbeTime, lastProbeRestricted = nil, false;

-- lnui: C_Secrets 的返回值本身也可能带 secret 标记，所以在 pcall 里再取一次布尔，读不出来就当没有这个接口。
local function QuerySecretsAPI()
	if (not (C_Secrets and C_Secrets.ShouldAurasBeSecret)) then
		return nil;
	end

	local ok, isSecret = pcall(C_Secrets.ShouldAurasBeSecret);
	if (not ok) then
		return nil;
	end

	local ok2, value = pcall(function() return isSecret and true or false; end);
	if (ok2) then
		return value;
	end
	return nil;
end

local function AreAurasSecret()
	local apiResult = QuerySecretsAPI();
	if (apiResult ~= nil) then
		return apiResult;
	end

	local now = GetTime();
	local cacheWindow = lastProbeRestricted and 2 or 0.5;
	if (lastProbeTime and (now - lastProbeTime) < cacheWindow) then
		return lastProbeRestricted;
	end

	if (not C_UnitAuras or not C_UnitAuras.GetAuraDataByIndex) then
		return false;
	end

	local ok = pcall(C_UnitAuras.GetAuraDataByIndex, "player", 1, "MAW");
	lastProbeTime = now;
	lastProbeRestricted = not ok;
	return lastProbeRestricted;
end

-- lnui: 受限状态判定。秘文光环期间任何“被污染的排版”都会在 ShouldShowMawBuffs 里报错，
-- lnui: 所以此时干脆不参与追踪器/地图/任务日志的编号刷新，保持现状。
local function IsRestrictedForTrackerWork()
	if (InCombatLockdown()) then
		return true;
	end
	return AreAurasSecret();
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

	text = SecureCall(poiButton.CreateFontString, poiButton, nil, "OVERLAY", "GameFontNormal");
	if (not text) then
		return nil;
	end

	local font, size = GameFontNormal:GetFont();
	SecureCall(text.SetFont, text, font, size, "OUTLINE");
	SecureCall(text.SetTextColor, text, 1, 0.82, 0, 1);
	SecureCall(text.ClearAllPoints, text);
	SecureCall(text.SetPoint, text, "CENTER", poiButton, "CENTER", 0, 0);
	SecureCall(text.Hide, text);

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
		SetAtlasSecure(poiButton.NormalTexture, GetQuestPoiRingAtlas(poiButton));
		ShowSecure(poiButton.NormalTexture);
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		HideSecure(poiButton.Display.Icon);
	end

	local text = GetOrCreatePOIIndexText(poiButton);
	if (text) then
		SetTextSecure(text, index);
		ShowSecure(text);
	end
end

local function ResetPOIIndex(poiButton)
	if (not poiButton) then return; end

	local text = indexTexts[poiButton];
	if (text) then
		HideSecure(text);
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		ShowSecure(poiButton.Display.Icon);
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

	text = SecureCall(poiButton.CreateFontString, poiButton, nil, "OVERLAY", "GameFontNormal");
	if (not text) then
		return nil;
	end

	local font, size = GameFontNormal:GetFont();
	SecureCall(text.SetFont, text, font, size, "OUTLINE");
	SecureCall(text.SetTextColor, text, 1, 0.82, 0, 1);
	SecureCall(text.ClearAllPoints, text);
	SecureCall(text.SetPoint, text, "CENTER", poiButton, "CENTER", 1, 0);
	SecureCall(text.Hide, text);

	indexTexts[poiButton] = text;
	return text;
end

local function HideIndexText(poiButton)
	local text = poiButton and indexTexts[poiButton];
	if (text) then
		HideSecure(text);
	end
	if (poiButton and poiButton.Display and poiButton.Display.Icon) then
		ShowSecure(poiButton.Display.Icon);
	end
end

local function SetIndexText(poiButton, index)
	if (not poiButton) then return; end
	if (poiButton.Display and poiButton.Display.Icon) then
		HideSecure(poiButton.Display.Icon);
	end
	local text = GetOrCreateIndexText(poiButton);
	if (not text) then
		return;
	end
	SetTextSecure(text, index);
	ShowSecure(text);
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
