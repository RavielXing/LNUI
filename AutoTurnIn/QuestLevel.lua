--[[
	Quest level display (quest log + objective tracker watchframe).

	Reworked to be taint-safe against the 12.1.5 ObjectiveTracker secret-aura
	guard, see https://github.com/Stanzilla/WoWUIBugs/issues/882.

	Problem: the old implementation hooked ObjectiveTracker module methods
	(GetBlock and FontString SetText). Those hooks run synchronously inside the
	secure ObjectiveTracker Update/LayoutContents call stack, which marks that
	path as "tainted by AutoTurnIn". Whenever C_Secrets.ShouldAurasBeSecret()
	returns true, ShouldShowMawBuffs() -> C_UnitAuras.GetAuraDataByIndex() is
	then rejected with "Auras cannot be accessed when secret while tainted by
	'AutoTurnIn'", which errors out LayoutContents and permanently stops the
	objective tracker from updating.

	Fix: level/tag text is now applied from a lightweight addon-owned OnUpdate
	frame. No AutoTurnIn code ever runs inside the ObjectiveTracker update
	path, so the tracker's call stack stays clean.
]]--

AutoTurnIn.QuestLevelFormat = "[%d] %s"
AutoTurnIn.WatchFrameLevelFormat = "[%d%s%s] %s"
AutoTurnIn.QuestTypesIndex = {
	[0] = "",          -- Default
	[1] = "g",         -- Group
	[41] = "+",        -- PvP
	[62] = "r",        -- Raid
	[81] = "d",        -- Dungeon
	[83] = "L",        -- Legendary
	[85] = "h",        -- Heroic
	[98] = "s",        -- Scenario
	[102] = "a",       -- Account
}

-- Only quest modules: achievement IDs can also match IDs in the quest log.
local WATCH_MODULES = {
	"QuestObjectiveTracker",
	"CampaignQuestObjectiveTracker",
	"WorldQuestObjectiveTracker",
	"BonusObjectiveTracker",
}

local function IsSecret(value)
	return issecretvalue and issecretvalue(value)
end

local function FormatQuestTitle(questID, text, watched)
	local profile = AutoTurnIn.db and AutoTurnIn.db.profile
	local option = watched and "watchlevel" or "questlevel"
	if not (profile and profile.enabled and profile[option]) then
		return text
	end
	if IsSecret(questID) or type(questID) ~= "number" or questID <= 0 then
		return text
	end

	local questLogIndex = C_QuestLog.GetLogIndexForQuestID(questID)
	local info = questLogIndex and C_QuestLog.GetInfo(questLogIndex)
	-- The quest may have left the log while its row is being recycled.
	if not info or info.isHeader then
		return text
	end
	local level = C_QuestLog.GetQuestDifficultyLevel(questID)
	if not IsSecret(level) and (not level or level <= 0) then
		level = info.level
	end
	if IsSecret(level) or type(level) ~= "number" or level <= 0 then
		return text
	end

	-- Respect a level already supplied by another addon, but allow [DNT], etc.
	if text:find("^%s*%[%d+[^%]]*%]") then
		return text
	end
	if watched then
		local tagInfo = C_QuestLog.GetQuestTagInfo(questID)
		local tag = tagInfo and AutoTurnIn.QuestTypesIndex[tagInfo.tagID] or ""
		local recurring = info.frequency == Enum.QuestFrequency.Daily or info.frequency == Enum.QuestFrequency.Weekly
		return AutoTurnIn.WatchFrameLevelFormat:format(level, tag or "", recurring and "*" or "", text)
	end
	return AutoTurnIn.QuestLevelFormat:format(level, text)
end

local function ApplyTitle(fontString, questID, watched)
	if not fontString or IsSecret(questID) or type(questID) ~= "number" or questID <= 0 then
		return
	end

	local text = fontString:GetText()
	if not text or text == "" then
		return
	end

	-- Already carries a [level...] prefix (ours or another addon's): leave it.
	if text:find("^%s*%[%d+[^%]]*%]") then
		return
	end

	local result = FormatQuestTitle(questID, text, watched)
	if result and result ~= text then
		fontString:SetText(result)
	end
end

local function GetQuestTitlePool()
	local questsFrame = QuestMapFrame and QuestMapFrame.QuestsFrame
	local scrollFrame = QuestScrollFrame or (questsFrame and questsFrame.ScrollFrame)
	return (scrollFrame and scrollFrame.titleFramePool) or (questsFrame and questsFrame.titleFramePool)
end

local function RefreshQuestLevels()
	local profile = AutoTurnIn.db and AutoTurnIn.db.profile
	if not (profile and profile.enabled) then
		return
	end

	if profile.questlevel then
		local pool = GetQuestTitlePool()
		if pool and pool.EnumerateActive then
			for button in pool:EnumerateActive() do
				ApplyTitle(button.Text, button.questID, false)
			end
		end
	end

	if profile.watchlevel then
		for _, name in ipairs(WATCH_MODULES) do
			local module = _G[name]
			if module and module.EnumerateActiveBlocks then
				for block in module:EnumerateActiveBlocks() do
					ApplyTitle(block.HeaderText, block.id, true)
				end
			end
		end
	end
end

-- Runs on our own frame only, never inside Blizzard's ObjectiveTracker update
-- path. Blizzard re-sets the titles on every tracker update, so we re-apply
-- the level prefix shortly afterwards; the prefix guard above prevents
-- double-formatting.
local updater = CreateFrame("Frame")
local elapsedSinceLast = 0
updater:SetScript("OnUpdate", function(_, elapsed)
	elapsedSinceLast = elapsedSinceLast + elapsed
	if elapsedSinceLast < 0.1 then
		return
	end
	elapsedSinceLast = 0
	RefreshQuestLevels()
end)

function AutoTurnIn:QuestLevelHooks()
	-- The updater frame is created at load time and re-scans pools/modules on
	-- every tick, so UI addons that load later are picked up automatically.
	updater:Show()
end
