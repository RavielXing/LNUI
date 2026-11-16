
-- 【目标追踪器（ObjectiveTrackerFrame）taint 约定，勿破坏】
-- 12.1.x 里暴雪追踪器每次排版都会走 ShouldShowMawBuffs()，它内部直接调用
-- C_UnitAuras.GetAuraDataByIndex("player", 1, "MAW")。追踪器的执行一旦被插件污染，
-- 就会反复抛 "Auras cannot be accessed when secret while tainted by '...'"，
-- LayoutContents 中断，任务进度卡住（WoWUIBugs #882）。

-- 因此本文件对追踪器只做「读」：读 module.usedBlocks / block.HeaderText 的位置，
-- 绝不写入追踪器或它的模块，不把任何框体挂进它的框体树，也不 hook 它的任何函数。
-- 等级标签全部画在我们自己的 trackerOverlay 上（父框体是 UIParent）。

AutoTurnIn.QuestLevelFormat = "[%d] %s"
AutoTurnIn.WatchFrameLevelFormat = "[%d%s%s]"
AutoTurnIn.QuestTypesIndex = {
	[0] = "",
	[1] = "g",
	[41] = "+",
	[62] = "r",
	[81] = "d",
	[83] = "L",
	[85] = "h",
	[98] = "s",
	[102] = "a",
}

local hookedText = setmetatable({}, {__mode = "k"})
local hookedPools = setmetatable({}, {__mode = "k"})
local questLevelEvents
local trackerOverlay
local trackerLabels = {}
local trackerModuleNames = {"QuestObjectiveTracker", "CampaignQuestObjectiveTracker", "WorldQuestObjectiveTracker", "BonusObjectiveTracker"}

local function IsSecret(value)
	return issecretvalue and issecretvalue(value)
end

local function GetQuestLevelInfo(questID)
	if IsSecret(questID) or type(questID) ~= "number" or questID <= 0 then
		return
	end

	local questLogIndex = C_QuestLog.GetLogIndexForQuestID(questID)
	if IsSecret(questLogIndex) then
		return
	end
	local info = questLogIndex and C_QuestLog.GetInfo(questLogIndex)
	if IsSecret(info) or not info or IsSecret(info.isHeader) or info.isHeader then
		return
	end
	local level = C_QuestLog.GetQuestDifficultyLevel(questID)
	if not IsSecret(level) and (type(level) ~= "number" or level <= 0) then
		level = info.level
	end
	if IsSecret(level) or type(level) ~= "number" or level <= 0 then
		return
	end
	return level, info
end

local function FormatQuestTitle(questID, text)
	local profile = AutoTurnIn.db and AutoTurnIn.db.profile
	if not (profile and profile.enabled and profile.questlevel) then
		return text
	end
	local level = GetQuestLevelInfo(questID)
	if not level then
		return text
	end

	if text:find("^%s*%[%d+[^%]]*%]") then
		return text
	end
	return AutoTurnIn.QuestLevelFormat:format(level, text)
end

local function HookTitleText(fontString, getQuestID)
	if not fontString or hookedText[fontString] then
		return
	end
	hookedText[fontString] = true
	local updating, previousQuestID, previousText, previousResult
	hooksecurefunc(fontString, "SetText", function(_, text)
		-- 秘文光环阶段（副本/场景战役）里不要回写暴雪的任务日志标题：
		-- 这时的 SetText/等级数据都可能被 secret 挡住，硬写只会制造新的污染。
		if AutoTurnIn:ShouldHoldTrackerWork() then
			return
		end
		if updating or IsSecret(text) or type(text) ~= "string" or text == "" then
			return
		end
		local questID = getQuestID()
		if IsSecret(questID) then
			return
		end
		local originalText = text
		if questID == previousQuestID and text == previousResult then
			originalText = previousText
		end
		local result = FormatQuestTitle(questID, originalText)
		previousQuestID, previousText, previousResult = questID, originalText, result
		if result ~= text then
			updating = true
			fontString:SetText(result)
			updating = false
		end
	end)
end

local function GetQuestTitlePool()
	local questsFrame = QuestMapFrame and QuestMapFrame.QuestsFrame
	local scrollFrame = QuestScrollFrame or (questsFrame and questsFrame.ScrollFrame)
	return (scrollFrame and scrollFrame.titleFramePool) or (questsFrame and questsFrame.titleFramePool)
end

function AutoTurnIn:ShowQuestLevelInLog()
	local pool = GetQuestTitlePool()
	if not pool then
		return
	end
	for button in pool:EnumerateActive() do
		HookTitleText(button.Text, function()
			return button.questID
		end)
	end
end

local function GetTrackerLabel(questID)
	local level, info = GetQuestLevelInfo(questID)
	if not level then
		return
	end
	local tagInfo = C_QuestLog.GetQuestTagInfo(questID)
	local tag = ""
	if not IsSecret(tagInfo) and tagInfo and not IsSecret(tagInfo.tagID) then
		tag = AutoTurnIn.QuestTypesIndex[tagInfo.tagID] or ""
	end
	local frequency = info.frequency
	local recurring = not IsSecret(frequency) and (frequency == Enum.QuestFrequency.Daily or frequency == Enum.QuestFrequency.Weekly)
	return AutoTurnIn.WatchFrameLevelFormat:format(level, tag, recurring and "*" or "")
end

local function IsReadableNumber(value)
	return not IsSecret(value) and type(value) == "number"
end

local function IsVisible(region)
	local visible = region:IsVisible()
	return not IsSecret(visible) and visible
end

local function UpdateTrackerLabel(block, count, overlayScale)
	local header = block.HeaderText
	if not header or not IsVisible(block) or not IsVisible(header) then
		return count
	end
	local text = GetTrackerLabel(block.id)
	if not text then
		return count
	end
	local left, top, scale = header:GetLeft(), header:GetTop(), header:GetEffectiveScale()
	if not IsReadableNumber(left) or not IsReadableNumber(top) or not IsReadableNumber(scale) or scale <= 0 then
		return count
	end
	local ratio = scale / overlayScale
	local x, y = (left - 28) * ratio, top * ratio
	count = count + 1
	local label = trackerLabels[count]
	if not label then
		label = trackerOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		label:SetJustifyH("RIGHT")
		trackerLabels[count] = label
	end
	if label.levelText ~= text then
		label:SetText(text)
		label.levelText = text
	end
	if label.scaleRatio ~= ratio then
		label:SetFont(STANDARD_TEXT_FONT, 12 * ratio, "OUTLINE")
		label.scaleRatio = ratio
	end
	if label.x ~= x or label.y ~= y then
		label:ClearAllPoints()
		label:SetPoint("TOPRIGHT", trackerOverlay, "BOTTOMLEFT", x, y)
		label.x, label.y = x, y
	end
	label:Show()
	return count
end

function AutoTurnIn:UpdateQuestLevelOverlay()
	if not trackerOverlay then
		return
	end
	local profile = self.db and self.db.profile
	-- 未开启时不碰追踪器：连 module 都不读。
	if not (profile and profile.enabled and profile.watchlevel) then
		for i = 1, #trackerLabels do
			trackerLabels[i]:Hide()
		end
		return
	end

	local overlayScale = trackerOverlay:GetEffectiveScale()
	if not IsReadableNumber(overlayScale) or overlayScale <= 0 then
		return
	end

	-- 秘文光环阶段（副本/场景战役/地下堡）里暴雪追踪器的排版本来就脆弱，
	-- 这时候连它的数据都不要去碰：读取过程中任何一个 secret 值都可能把
	-- 这条链弄脏，进而让 ShouldShowMawBuffs() 报错（WoWUIBugs #882）。
	-- 等级标签是静态信息，等脱离该状态后下一帧自然就补上了。
	if AutoTurnIn:ShouldHoldTrackerWork() then
		return
	end

	-- 只读遍历暴雪追踪器模块里已有的 block，取标题文字的位置，把等级标签画到我们
	-- 自己的 trackerOverlay 上。全程不写入 block / module / 追踪器，也不把标签挂进
	-- 追踪器，避免污染追踪器排版（否则会触发 ShouldShowMawBuffs() ->
	-- GetAuraDataByIndex() 的 secret 报错，WoWUIBugs #882）。
	local count = 0
	for _, name in ipairs(trackerModuleNames) do
		local module = _G[name]
		if module and module.usedBlocks and IsVisible(module) then
			for _, blocks in pairs(module.usedBlocks) do
				for _, block in pairs(blocks) do
					count = UpdateTrackerLabel(block, count, overlayScale)
				end
			end
		end
	end
	for i = count + 1, #trackerLabels do
		trackerLabels[i]:Hide()
	end
end

function AutoTurnIn:ShowQuestLevelInWatchFrame()
	if trackerOverlay then
		return
	end
	trackerOverlay = CreateFrame("Frame", nil, UIParent)
	trackerOverlay:SetAllPoints(UIParent)
	trackerOverlay:EnableMouse(false)
	trackerOverlay:SetFrameStrata("LOW")
	local elapsedSinceUpdate = 0
	trackerOverlay:SetScript("OnUpdate", function(_, elapsed)
		elapsedSinceUpdate = elapsedSinceUpdate + elapsed
		if elapsedSinceUpdate >= 0.1 then
			elapsedSinceUpdate = 0
			AutoTurnIn:UpdateQuestLevelOverlay()
		end
	end)
end

function AutoTurnIn:QuestLevelHooks()
	local pool = GetQuestTitlePool()
	if pool and not hookedPools[pool] then
		hookedPools[pool] = true
		hooksecurefunc(pool, "Acquire", function()
			AutoTurnIn:ShowQuestLevelInLog()
		end)
		self:ShowQuestLevelInLog()
	end
	self:ShowQuestLevelInWatchFrame()

	if not questLevelEvents then
		questLevelEvents = CreateFrame("Frame")
		questLevelEvents:RegisterEvent("ADDON_LOADED")
		questLevelEvents:SetScript("OnEvent", function()
			AutoTurnIn:QuestLevelHooks()
		end)
	end
end
