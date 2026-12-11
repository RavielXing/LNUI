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
-- lnui: 6) 编号算法参考 WorldQuestTracker 的 WorldQuestTracker_Enumerator.lua：
-- lnui:    地图标记、任务日志行、追踪列表三处共用“同一张编号表”，按任务名排序后一次性分配，
-- lnui:    三处永远一致；且只有“数字真的变了”才写控件，避免每次刷新都重设图集/文字造成的闪烁。
-- lnui: 7) 数字文字挂在按钮的 Display 上（与 WQT 一致），x 偏移 1 像素做光学居中；
-- lnui:    圆环图集只在“该按钮需要编号”时改一次，取消编号时用暴雪自己的 UpdateButtonStyle 还回去。
local numberTexts = setmetatable({}, { __mode = "k" });
local shownNumbers = setmetatable({}, { __mode = "k" });
local numberedRings = setmetatable({}, { __mode = "k" });
-- lnui: 追踪列表里的按钮单独记一份：追踪器隐藏/未初始化时不能把它当“过期”清掉，
-- lnui: 否则重新打开追踪器后数字会大片消失，必须等到下一次 QUEST_LOG_UPDATE 才回来。
local trackerNumbers = setmetatable({}, { __mode = "k" });

local QUEST_POI_ROUND_ATLAS = "UI-QuestPoi-QuestNumber";
local QUEST_POI_SUPER_TRACKED_ATLAS = "UI-QuestPoi-QuestNumber-SuperTracked";
local NUMBER_TEXT_COLOR = { 1, 0.82, 0, 1 };
local NUMBER_TEXT_OFFSET_X = 1;
-- lnui: 追踪栏不再换图集，直接保留暴雪 UpdateButtonStyle 按任务类型给出的图形（圆形 / 倒三角 / 蓝色等），
-- lnui: 大地图 pin 与任务日志行改为“照抄同一条任务在追踪栏里的图标样式”，三处外观自然一致。
local NUMBER_RING_IN_TRACKER = false;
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

-- lnui: 把“某条任务在追踪栏里的图标样式”原样复制到大地图 pin / 任务日志行的 NormalTexture 上，
-- lnui: 这样圆形 / 倒三角 / 蓝色三种任务类型图形三处完全一致；追踪栏里没有这条任务时保持原样（数字圆环）。
-- lnui: 优先复制图集名；没有图集（老式 SetTexture）时连贴图文件和纹理坐标一起复制；
-- lnui: 顶点色与褪色也照搬，否则蓝色、暗色变体会掉色。
local function MirrorTrackerIcon(destinationButton, sourceTexture)

	if (not destinationButton or not sourceTexture) then
		return false;
	end

	local target = destinationButton.NormalTexture;

	if (not target) then
		return false;
	end

	local atlas = (sourceTexture.GetAtlas) and sourceTexture:GetAtlas();

	if (atlas) then
		SetAtlasSecure(target, atlas);
	else
		local file = (sourceTexture.GetTexture) and sourceTexture:GetTexture();

		if (not file) then
			return false;
		end

		SecureCall(target.SetTexture, target, file);

		local ulx, uly, llx, lly, urx, ury, lrx, lry = sourceTexture:GetTexCoords();

		if (ulx) then
			SecureCall(target.SetTexCoord, target, ulx, uly, llx, lly, urx, ury, lrx, lry);
		end
	end

	if (sourceTexture.GetVertexColor and target.SetVertexColor) then
		local r, g, b, a = sourceTexture:GetVertexColor();

		if (r) then
			SecureCall(target.SetVertexColor, target, r, g, b, a);
		end
	end

	if (sourceTexture.IsDesaturated and target.SetDesaturated) then
		SecureCall(target.SetDesaturated, target, sourceTexture:IsDesaturated() and true or false);
	end

	ShowSecure(target);

	return true;
end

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

local function GetQuestTitle(questId)
	local title = C_QuestLog.GetTitleForQuestID(questId);

	if (type(title) ~= "string") then
		return "";
	end

	return title;
end

local function IsQuestSuperTracked(poiButton)
	local questId = poiButton.questID or (poiButton.GetQuestID and poiButton:GetQuestID());

	if (not questId) then
		if (poiButton.IsSelected) then
			return poiButton:IsSelected();
		end

		return false;
	end

	if (not (C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID)) then
		return false;
	end

	local ok, superTracked = pcall(C_SuperTrack.GetSuperTrackedQuestID);

	if (not ok) then
		return false;
	end

	return questId == superTracked;
end

local function GetQuestPoiRingAtlas(poiButton)

	if (IsQuestSuperTracked(poiButton)) then
		return QUEST_POI_SUPER_TRACKED_ATLAS;
	end

	return QUEST_POI_ROUND_ATLAS;
end

local function GetNumberText(poiButton)
	local text = numberTexts[poiButton];

	if (text) then
		return text;
	end

	if (not poiButton.CreateFontString) then
		return nil;
	end

	-- lnui: 以 Display 为锚点（WQT 的做法）。Display 才是图标所在的那块可视区，
	-- lnui: 直接挂按钮中心在追踪列表里会偏左，地图标记上又会偏上。
	local anchor = poiButton.Display or poiButton;
	text = SecureCall(poiButton.CreateFontString, poiButton, nil, "OVERLAY", "GameFontNormal");

	if (not text) then
		return nil;
	end

	local font, size = GameFontNormal:GetFont();
	SecureCall(text.SetFont, text, font, size, "OUTLINE");
	SecureCall(text.SetTextColor, text, NUMBER_TEXT_COLOR[1], NUMBER_TEXT_COLOR[2], NUMBER_TEXT_COLOR[3], NUMBER_TEXT_COLOR[4]);
	SecureCall(text.ClearAllPoints, text);
	SecureCall(text.SetPoint, text, "CENTER", anchor, "CENTER", NUMBER_TEXT_OFFSET_X, 0);
	SecureCall(text.SetJustifyH, text, "CENTER");
	SecureCall(text.Hide, text);
	numberTexts[poiButton] = text;

	return text;
end

local function ApplyNumberRing(poiButton, useRing)

	if (not useRing) then
		-- lnui: 只还回被我们改过的按钮，没碰过的按钮不去调 UpdateButtonStyle，
		-- lnui: 避免每次刷新都让暴雪重算一遍所有 POI 的样式（这是之前闪烁的主要来源）。
		if (numberedRings[poiButton]) then
			numberedRings[poiButton] = nil;
			UpdatePOIButtonStyle(poiButton);
		end

		return;
	end

	if (poiButton.NormalTexture) then
		SetAtlasSecure(poiButton.NormalTexture, GetQuestPoiRingAtlas(poiButton));
		ShowSecure(poiButton.NormalTexture);
	end

	numberedRings[poiButton] = true;
end

local function ApplyNumber(poiButton, number, useRing, sourceTexture)
	if (not poiButton) then
		return;
	end

	if (MirrorTrackerIcon(poiButton, sourceTexture)) then
		-- lnui: 已经照抄了追踪栏的图形，只登记一次，取消编号时由 UpdateButtonStyle 还原。
		numberedRings[poiButton] = true;
	else
		ApplyNumberRing(poiButton, useRing);
	end

	if (poiButton.Display and poiButton.Display.Icon) then
		HideSecure(poiButton.Display.Icon);
	end

	local text = GetNumberText(poiButton);

	if (not text) then
		return;
	end

	if (shownNumbers[poiButton] ~= number) then
		SetTextSecure(text, number);
		shownNumbers[poiButton] = number;
	end

	ShowSecure(text);
end

local function ClearNumber(poiButton)
	if (not poiButton) then
		return;
	end

	if (shownNumbers[poiButton] == nil and not numberedRings[poiButton]) then
		return;
	end

	local text = numberTexts[poiButton];

	if (text) then
		HideSecure(text);
	end

	shownNumbers[poiButton] = nil;
	ApplyNumberRing(poiButton, false);

	if (poiButton.Display and poiButton.Display.Icon) then
		ShowSecure(poiButton.Display.Icon);
	end
end

local function TrackQuestEntry(entries, questId, questName)

	local entry = entries[questId];

	if (not entry) then
		entry = {
			questId = questId,
			questName = questName or GetQuestTitle(questId),
			pins = {},
		};
		entries[questId] = entry;
	end

	return entry;
end

-- lnui: 与 WQT 一致，只枚举 QuestPinTemplate：世界任务的 pin 是另一个模板，
-- lnui: 天然不会进编号表，不必再逐个判断 IsWorldQuest。
local function CollectMapQuestPins(entries)

	if (not (WorldMapFrame and WorldMapFrame.EnumeratePinsByTemplate)) then
		return;
	end

	local questCompleteStyle = POIButtonUtil and POIButtonUtil.Style and POIButtonUtil.Style.QuestComplete;

	for pin in WorldMapFrame:EnumeratePinsByTemplate("QuestPinTemplate") do
		local questId = pin.GetQuestID and pin:GetQuestID();

		if (questId and questId > 0 and pin.Display) then
			local skip = (questCompleteStyle and pin.style == questCompleteStyle) or IsWorldQuest(questId);

			if (skip) then
				ClearNumber(pin);
			else
				local entry = TrackQuestEntry(entries, questId);
				tinsert(entry.pins, pin);
			end
		end
	end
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

-- lnui: 任务日志行本身就是 POI 按钮，和地图标记共用同一套图集与编号，
-- lnui: 归到同一张编号表里，三处数字才可能完全一致。
local function CollectQuestLogRows(entries)
	local questContents = GetQuestLogContents();

	if (not questContents) then
		return;
	end

	for _, child in ipairs({ questContents:GetChildren() }) do
		local questId = child.questID;

		if (child.Display and child.NormalTexture and questId and questId > 0 and child:GetObjectType() == "Button") then
			if (IsWorldQuest(questId)) then
				ClearNumber(child);
			else
				local entry = TrackQuestEntry(entries, questId);
				entry.logRow = child;
			end
		end
	end
end

local function CollectTrackerButtons(entries)

	if (not (ObjectiveTrackerFrame and ObjectiveTrackerFrame:IsShown())) then
		return false;
	end

	if (not (ObjectiveTrackerManager and ObjectiveTrackerManager.moduleToContainerMap)) then
		return false;
	end

	for moduleFrame in pairs(ObjectiveTrackerManager.moduleToContainerMap) do
		local contentsFrame = moduleFrame.ContentsFrame;

		if (contentsFrame) then
			for _, child in ipairs({ contentsFrame:GetChildren() }) do
				local poiButton = child.poiButton;
				local questId = child.poiQuestID;

				if (poiButton and poiButton.Display) then
					if (questId and questId > 0 and not child.poiIsComplete and not IsWorldQuest(questId)) then
						local entry = TrackQuestEntry(entries, questId);
						entry.tracker = poiButton;
						trackerNumbers[poiButton] = true;
					else
						ClearNumber(poiButton);
					end
				end
			end
		end
	end

	return true;
end

-- lnui: 编号顺序按任务名（与 WQT 相同的口径），同名任务用 questID 兜底，保证每次排序结果一致、不会互相换位。
local function SortEntries(entries)
	local list = {};

	for _, entry in pairs(entries) do
		tinsert(list, entry);
	end

	table.sort(list, function(a, b)
		if (a.questName ~= b.questName) then
			return a.questName < b.questName;
		end

		return a.questId < b.questId;
	end);

	return list;
end

local function ShouldKeepNumber(poiButton, applied, enabled, trackerUsable)

	if (applied[poiButton]) then
		return true;
	end

	-- lnui: 追踪器这一轮没能枚举（隐藏、尚未初始化、或刚登录还没排版）时，保留它上面的旧数字。
	if (enabled and trackerNumbers[poiButton] and not trackerUsable) then
		return true;
	end

	return false;
end

local function ClearStaleNumbers(applied, enabled, trackerUsable)

	for poiButton in pairs(shownNumbers) do
		if (not ShouldKeepNumber(poiButton, applied, enabled, trackerUsable)) then
			ClearNumber(poiButton);
		end
	end

	for poiButton in pairs(numberedRings) do
		if (not ShouldKeepNumber(poiButton, applied, enabled, trackerUsable)) then
			ClearNumber(poiButton);
		end
	end
end

local function UpdateEnumeration()

	if (IsRestrictedForTrackerWork()) then
		return;
	end

	local enabled = WQT.settings.list.index and true or false;
	local entries = {};
	local trackerUsable = false;

	if (enabled) then
		if (WorldMapFrame and WorldMapFrame:IsShown()) then
			CollectMapQuestPins(entries);
			CollectQuestLogRows(entries);
		end

		trackerUsable = CollectTrackerButtons(entries);
	end

	local list = SortEntries(entries);
	local applied = {};

	for i = 1, #list do
		local entry = list[i];
		-- lnui: 同一条任务在追踪栏里的 NormalTexture 就是暴雪按任务类型给的图形，直接拿它当样式来源。
		local trackerTexture = (entry.tracker and entry.tracker.NormalTexture) or nil;

		for _, pin in ipairs(entry.pins) do
			ApplyNumber(pin, i, true, trackerTexture);
			applied[pin] = true;
		end

		if (entry.logRow) then
			ApplyNumber(entry.logRow, i, true, trackerTexture);
			applied[entry.logRow] = true;
		end

		if (entry.tracker) then
			ApplyNumber(entry.tracker, i, NUMBER_RING_IN_TRACKER);
			applied[entry.tracker] = true;
		end
	end

	ClearStaleNumbers(applied, enabled, trackerUsable);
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

WQT_ObjectiveTrackerIndex.Refresh = ScheduleUpdate;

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