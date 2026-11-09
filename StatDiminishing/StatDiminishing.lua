local ADDON_NAME = ...


local DEFAULTS = {
	enabled = true,				
	paneSpeed = true,			
	speedModule = false,		
	hud = {
		show = true,			
		move = true,			
		glide = true,			
		scale = 1.2,			
		r = 1, g = 0.5, b = 0,	
		outline = true,			
		point = "CENTER",		
		relPoint = "CENTER",
		x = 0,
		y = -170,
		locked = true,			
	},
}

local locale = GetLocale()
local L
if locale == "zhCN" then
	L = {
		pctLabel0   = "0% 递减",
		pctLabelFmt = "-%d%% 递减",
		drBracket   = "递减档位",
		cmdOn       = "|cff00ff00StatDiminishing: 已开启|r",
		cmdOff      = "|cffff0000StatDiminishing: 已关闭|r",
		cmdOnNow    = "StatDiminishing: 当前已开启",
		cmdOffNow   = "StatDiminishing: 当前已关闭",
		cmdUsage    = "用法:/sd切换开关||on开||off关||status查状态||config开速度模块设置",
		move        = "移动速度",
		glide       = "驭空术速度",
		title       = "速度模块设置",
		addonName   = "属性溢出提示",
		speedOn     = "启用速度模块",
		sectionPane = "角色面板",
		paneSpeed   = "在强化属性里显示移动速度",
		sectionHud  = "速度悬浮窗",
		hudShow     = "显示速度悬浮窗",
		hudMove     = "显示移动速度",
		hudGlide    = "显示驭空术速度",
		hudScale    = "整体缩放",
		hudColor    = "文字颜色",
		hudOutline  = "文字描边",
		hudLocked   = "锁定位置(取消勾选后就能直接拖)",
		hudReset    = "重置位置",
		openConfig  = "打开设置",
		close       = "关闭",
	}
elseif locale == "zhTW" then
	L = {
		pctLabel0   = "0% 遞減",
		pctLabelFmt = "-%d%% 遞減",
		drBracket   = "遞減檔位",
		cmdOn       = "|cff00ff00StatDiminishing: 已開啟|r",
		cmdOff      = "|cffff0000StatDiminishing: 已關閉|r",
		cmdOnNow    = "StatDiminishing: 目前為開啟",
		cmdOffNow   = "StatDiminishing: 目前為關閉",
		cmdUsage    = "用法:/sd切換開關||on開||off關||status查狀態||config開速度模組設定",
		move        = "移動速度",
		glide       = "飛龍騎術速度",
		title       = "速度模組設定",
		addonName   = "屬性溢出提示",
		speedOn     = "啟用速度模組",
		sectionPane = "角色資訊",
		paneSpeed   = "在強化屬性裡顯示移動速度",
		sectionHud  = "速度浮動視窗",
		hudShow     = "顯示速度浮動視窗",
		hudMove     = "顯示移動速度",
		hudGlide    = "顯示飛龍騎術速度",
		hudScale    = "整體縮放",
		hudColor    = "文字顏色",
		hudOutline  = "文字描邊",
		hudLocked   = "鎖定位置(取消勾選後就能直接拖)",
		hudReset    = "重設位置",
		openConfig  = "開啟設定",
		close       = "關閉",
	}
else
	L = {
		pctLabel0   = "0% DR",
		pctLabelFmt = "-%d%% DR",
		drBracket   = "DR Bracket",
		cmdOn       = "|cff00ff00StatDiminishing: enabled|r",
		cmdOff      = "|cffff0000StatDiminishing: disabled|r",
		cmdOnNow    = "StatDiminishing: currently enabled",
		cmdOffNow   = "StatDiminishing: currently disabled",
		cmdUsage    = "Usage: /sd toggle | on | off | status | config",
		move        = "Movement Speed",
		glide       = "Skyriding Speed",
		title       = "Speed Module",
		addonName   = "StatDiminishing",
		speedOn     = "Enable speed module",
		sectionPane = "Character info",
		paneSpeed   = "Show movement speed in Enhancements",
		sectionHud  = "Speed window",
		hudShow     = "Show speed window",
		hudMove     = "Show movement speed",
		hudGlide    = "Show skyriding speed",
		hudScale    = "Scale",
		hudColor    = "Text color",
		hudOutline  = "Text outline",
		hudLocked   = "Lock position (uncheck to drag)",
		hudReset    = "Reset position",
		openConfig  = "Open settings",
		close       = "Close",
	}
end


StatDiminishingDB = type(StatDiminishingDB) == "table" and StatDiminishingDB or {}

local function GetOpt(key)
	local value = StatDiminishingDB[key]
	if value == nil then return DEFAULTS[key] end
	return value
end

local function SetOpt(key, value)
	StatDiminishingDB[key] = value
end

local function Enabled()
	return GetOpt("enabled") and true or false
end

local function DB()
	return StatDiminishingDB
end

local RowOnEnter


local BRACKETS_TERT = {
	{ size = 10,   penalty = 0 },
	{ size = 5,    penalty = 0.2 },
	{ size = 5,    penalty = 0.4 },
	{ size = 80,   penalty = 0.6 },
	{ size = 99999, penalty = 1.0 },
}

local BRACKETS = {
	{ size = 30,   penalty = 0 },
	{ size = 10,   penalty = 0.1 },
	{ size = 10,   penalty = 0.2 },
	{ size = 10,   penalty = 0.3 },
	{ size = 20,   penalty = 0.4 },
	{ size = 120,  penalty = 0.5 },
	{ size = 99999, penalty = 1.0 },
}

local STATS = {
	[CR_CRIT_SPELL]              = { tert = false, fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_CRITICAL_STRIKE) end },
	[CR_HASTE_SPELL]             = { tert = false, fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_HASTE) end },
	[CR_MASTERY]                 = { tert = false, fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_MASTERY) end },
	[CR_VERSATILITY_DAMAGE_DONE] = { tert = false, fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_VERSATILITY) end },
	[CR_LIFESTEAL]               = { tert = true,  fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_LIFESTEAL) end },
	[CR_AVOIDANCE]               = { tert = true,  fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_AVOIDANCE) end },
	[CR_SPEED]                   = { tert = true,  fmt = function() return format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_SPEED) end },
}

local STAT_ORDER = {
	CR_CRIT_SPELL,
	CR_HASTE_SPELL,
	CR_MASTERY,
	CR_VERSATILITY_DAMAGE_DONE,
	CR_LIFESTEAL,
	CR_AVOIDANCE,
	CR_SPEED,
}

local STAT_NAMES = {}
for _, statId in ipairs(STAT_ORDER) do
	local info = STATS[statId]
	if info and info.fmt then
		local ok, name = pcall(info.fmt)
		if ok then
			STAT_NAMES[statId] = name
		end
	end
end

local progressBar = nil
local progressBarBG = nil
local barShownTooltips = {}
local shownStatId

local function GetProgressBar()
	if not progressBar then
		progressBar = CreateFrame("StatusBar", nil, UIParent)
		progressBar:SetHeight(4)
		progressBar:SetWidth(100)
		progressBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
		progressBarBG = progressBar:CreateTexture(nil, "BACKGROUND")
		progressBarBG:SetTexture("Interface\\Buttons\\WHITE8X8")
		progressBarBG:SetColorTexture(0.5, 0.5, 0.5, 0.8)
		progressBarBG:SetHeight(2)
		progressBarBG:SetPoint("TOPLEFT", progressBar, "TOPLEFT", 0, -1)
		progressBarBG:SetPoint("TOPRIGHT", progressBar, "TOPRIGHT", 0, -1)
		progressBar:Hide()
	end
	return progressBar
end

local function PenaltyColor(penalty)
	if penalty <= 0 then return 0, 1 end
	if penalty < 0.15 then return 0.5, 1 end
	if penalty < 0.25 then return 1, 1 end
	return 1, 0.3
end

local function FindDrLine(tooltip)
	for i = 1, tooltip:NumLines() do
		local left = _G["GameTooltipTextLeft"..i]
		local text = left and left:GetText()
		if text and not issecretvalue(text) and text == L.drBracket then return i end
	end
end

local function ShowInfo(tooltip, bracketRating, bracketMax, pctLabel, bracketPenalty)
	local r, g = PenaltyColor(bracketPenalty)
	local valueText = bracketRating .. " / " .. bracketMax .. " (" .. pctLabel .. ")"

	local drLineIndex = FindDrLine(tooltip)
	if not drLineIndex then
		tooltip:AddDoubleLine(L.drBracket, valueText, r, g, 0, r, g, 0)
		tooltip:AddLine(" ")
		drLineIndex = tooltip:NumLines() - 1
	else
		local left = _G["GameTooltipTextLeft"..drLineIndex]
		local right = _G["GameTooltipTextRight"..drLineIndex]
		if left then left:SetTextColor(r, g, 0) end
		if right then
			right:SetText(valueText)
			right:SetTextColor(r, g, 0)
		end
	end

	local blankLine = _G["GameTooltipTextLeft"..(drLineIndex + 1)]

	local ratio = 0
	if bracketMax and bracketMax > 0 then
		ratio = math.max(0, math.min(1, bracketRating / bracketMax))
	end

	local bar = GetProgressBar()
	bar:SetFrameStrata(tooltip:GetFrameStrata())
	bar:SetFrameLevel(tooltip:GetFrameLevel() + 1)
	bar:SetMinMaxValues(0, 1)
	bar:SetValue(ratio)
	bar:SetStatusBarColor(r, g, 0)
	bar:SetHeight(4)

	if blankLine then
		bar:ClearAllPoints()
		bar:SetPoint("TOPLEFT", blankLine, "TOPLEFT", 0, -5)
	end

	if not barShownTooltips[tooltip] then
		barShownTooltips[tooltip] = true
		bar:SetWidth(100)
		C_Timer.After(0, function()
			if tooltip:IsShown() then
				local w = tooltip:GetWidth()
				if w and w > 50 then
					bar:SetWidth(w - 24)
				end
				bar:Show()
				if progressBarBG then progressBarBG:Show() end
			end
		end)
	else
		local w = tooltip:GetWidth()
		if w and w > 50 then
			bar:SetWidth(w - 24)
		end
		if tooltip:IsShown() then bar:Show() end
	end
end

GameTooltip:HookScript("OnHide", function()
	barShownTooltips[GameTooltip] = nil
	shownStatId = nil
	if progressBar then progressBar:Hide() end
end)
local function GetTrueRating(statId)
	local rating = GetCombatRating(statId)
	if not rating or (issecretvalue and issecretvalue(rating)) then
		return
	end
	local info = STATS[statId]
	local brackets = info.tert and BRACKETS_TERT or BRACKETS
	local bonus = GetCombatRatingBonusForCombatRatingValue and GetCombatRatingBonusForCombatRatingValue(statId, 1)
	if not bonus or (issecretvalue and issecretvalue(bonus)) or bonus == 0 then return end
	local conv = 1 / bonus

	local percent = rating / conv
	local bracketRating, bracketMax, bracketPenalty = 0, 0, 0
	local trueRating = 0

	for _, b in ipairs(brackets) do
		if percent < b.size then
			bracketRating = math.floor(0.5 + percent * conv)
			bracketMax = math.floor(0.5 + b.size * conv)
			bracketPenalty = b.penalty
			trueRating = trueRating + percent * conv * (1 - b.penalty)
			break
		else
			trueRating = trueRating + b.size * conv * (1 - b.penalty)
			percent = percent - b.size
		end
	end

	trueRating = math.floor(0.5 + 100 * trueRating) / 100
	local pctLabel = bracketPenalty > 0 and string.format(L.pctLabelFmt, bracketPenalty * 100) or L.pctLabel0

	return trueRating, bracketRating, bracketMax, pctLabel, bracketPenalty
end

local function IsBadSource(tooltip)
	local owner = tooltip:GetOwner()
	if not owner then return false end
	local name = owner.GetName and owner:GetName() or ""
	return name:find("Merchant") or name:find("Profession") or name:find("Container") or name:find("Bank")
end

local function IsOwnPaneRow(owner)
	return RowOnEnter and owner.onEnterFunc == RowOnEnter
end

local function IsStatRow(owner)
	return (owner.onEnterFunc or owner.tooltip or owner.tooltip2) and true or false
end

local function StartsWith(text, prefix)
	return text:sub(1, #prefix) == prefix
end

local function FindStatId(skipId)
	local text = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
	if not text or issecretvalue(text) then return end

	text = text:gsub("^%s+", "")
	local code = HIGHLIGHT_FONT_COLOR_CODE

	for _, statId in ipairs(STAT_ORDER) do
		local statName = STAT_NAMES[statId]
		if statId ~= skipId and statName then
			if StartsWith(text, statName) or (code and StartsWith(text, code .. statName)) then
				return statId
			end
		end
	end
end

local function ApplyStat(tooltip, statId)
	local trueRating, bracketRating, bracketMax, pctLabel, bracketPenalty = GetTrueRating(statId)
	if trueRating then
		ShowInfo(tooltip, bracketRating, bracketMax, pctLabel, bracketPenalty)
	end
end

local STAT_SETTERS = {
	PaperDollFrame_SetCritChance  = CR_CRIT_SPELL,
	PaperDollFrame_SetHaste       = CR_HASTE_SPELL,
	PaperDollFrame_SetMastery     = CR_MASTERY,
	PaperDollFrame_SetVersatility = CR_VERSATILITY_DAMAGE_DONE,
	PaperDollFrame_SetLifesteal   = CR_LIFESTEAL,
	PaperDollFrame_SetAvoidance   = CR_AVOIDANCE,
	PaperDollFrame_SetSpeed       = CR_SPEED,
}
local PROBE_STATINFO_KEYS = { "CRITCHANCE", "HASTE", "MASTERY", "VERSATILITY", "LIFESTEAL", "AVOIDANCE", "SPEED" }

local expect, expectNext, claimed = {}, {}, {}
local probeHooks, probeUpdates = 0, 0

local function IsReleased(frame)
	local pool = CharacterStatsPane and CharacterStatsPane.statsFramePool
	if not (pool and pool.IsActive) then return false end
	local ok, active = pcall(pool.IsActive, pool, frame)
	return ok and not active
end

local function HookStatFrames()
	if probeHooks > 0 or type(PaperDollFrame_UpdateStats) ~= "function" then return end
	if type(PaperDollFrame_SetLabelAndText) == "function" then
		hooksecurefunc("PaperDollFrame_SetLabelAndText", function(statFrame) expectNext[statFrame] = nil end)
	end
	for name, statId in pairs(STAT_SETTERS) do
		if type(_G[name]) == "function" then
			hooksecurefunc(name, function(statFrame) expectNext[statFrame] = statId end)
			probeHooks = probeHooks + 1
		end
	end
	hooksecurefunc("PaperDollFrame_UpdateStats", function()
		expect, expectNext = expectNext, wipe(expect)
		wipe(claimed)
		for frame, statId in pairs(expect) do
			if IsReleased(frame) then
				expect[frame] = nil
			else
				claimed[statId] = true
			end
		end
		probeUpdates = probeUpdates + 1
	end)
	probeHooks = probeHooks + 1
end
HookStatFrames()

local function ResolveStatId(tooltip, skipId)
	local owner = tooltip:GetOwner()
	if not owner or IsOwnPaneRow(owner) then return end

	local statId = expect[owner]
	if statId then
		if statId ~= skipId then return statId end
		return
	end

	if IsBadSource(tooltip) or not IsStatRow(owner) then return end
	statId = FindStatId(skipId)
	if statId and claimed[statId] then return end
	return statId
end

local probe = {}

local function ResetProbe()
	probe.paneHits, probe.expectHits, probe.agree, probe.miss, probe.stray = 0, 0, 0, 0, 0
	probe.lastMiss, probe.lastStray = nil, nil
end
ResetProbe()

local function ProbeLine1()
	local text = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
	if not text then return "nil" end
	if issecretvalue(text) then return "<secret>" end
	return (text:gsub("|", "||"))
end

local function ProbeRecord(tooltip, skipId)
	HookStatFrames()
	local owner = tooltip:GetOwner()
	if not owner then return end
	local expected = expect[owner]
	local statId
	if not IsOwnPaneRow(owner) and not IsBadSource(tooltip) and IsStatRow(owner) then
		statId = FindStatId(skipId)
	end
	if not expected and not statId then return end

	local pool = CharacterStatsPane and CharacterStatsPane.statsFramePool
	if pool and pool:IsActive(owner) then probe.paneHits = probe.paneHits + 1 end

	if expected then
		probe.expectHits = probe.expectHits + 1
		if statId == expected then
			probe.agree = probe.agree + 1
		elseif expected ~= skipId then
			probe.miss = probe.miss + 1
			probe.lastMiss = format("want=%d got=%s line1=%s", expected, tostring(statId), ProbeLine1())
		end
	elseif probeUpdates > 0 then
		probe.stray = probe.stray + 1
		local name = owner.GetName and owner:GetName()
		probe.lastStray = format("got=%d owner=%s line1=%s", statId, tostring(name), ProbeLine1())
	end
end

function StatDiminishing_Probe(reset)
	HookStatFrames()
	if reset then
		ResetProbe()
		print("StatDiminishing probe: reset")
		return
	end
	local names = 0
	for _ in pairs(STAT_NAMES) do names = names + 1 end
	local infos = 0
	if type(PAPERDOLL_STATINFO) == "table" then
		for _, key in ipairs(PROBE_STATINFO_KEYS) do
			if PAPERDOLL_STATINFO[key] then infos = infos + 1 end
		end
	end
	local pool = CharacterStatsPane and CharacterStatsPane.statsFramePool
	print(format("StatDiminishing probe: hooks=%d/8 updates=%d names=%d/7 statinfo=%d/7 pool=%s",
		probeHooks, probeUpdates, names, infos, pool and "yes" or "no"))
	print(format("  paneHits=%d expectHits=%d agree=%d miss=%d stray=%d",
		probe.paneHits, probe.expectHits, probe.agree, probe.miss, probe.stray))
	if probe.lastMiss then print("  lastMiss: " .. probe.lastMiss) end
	if probe.lastStray then print("  lastStray: " .. probe.lastStray) end
end

local function ProcessTooltip(tooltip, skipId)
	if not Enabled() then return end
	if tooltip ~= GameTooltip then return end

	HookStatFrames()
	local statId = ResolveStatId(tooltip, skipId)
	if statId then
		shownStatId = statId
		ApplyStat(tooltip, statId)
	end
	pcall(ProbeRecord, tooltip, skipId)
end

GameTooltip:HookScript("OnShow", function(tooltip) ProcessTooltip(tooltip, CR_MASTERY) end)
if TooltipDataProcessor and Enum.TooltipDataType and Enum.TooltipDataType.Spell then
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(tooltip)
		if tooltip == GameTooltip then ProcessTooltip(tooltip, nil) end
	end)
end

local function RefreshDrInfo()
	if not Enabled() then
		if progressBar then progressBar:Hide() end
		return
	end
	if not GameTooltip:IsShown() then return end
	if not barShownTooltips[GameTooltip] then return end 
	if not FindDrLine(GameTooltip) then return end

	if shownStatId then
		ApplyStat(GameTooltip, shownStatId)
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("COMBAT_RATING_UPDATE")
events:RegisterUnitEvent("UNIT_STATS", "player")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:SetScript("OnEvent", function(_, event)
	RefreshDrInfo()
end)

function StatDiminishing_SetEnabled(on)
	SetOpt("enabled", on and true or false)
	if not Enabled() then
		if progressBar then progressBar:Hide() end
	elseif GameTooltip:IsShown() then
		RefreshDrInfo()
	end
	if StatDiminishing_RefreshFeatures then StatDiminishing_RefreshFeatures() end
end

SLASH_STATDIMINISHING1 = "/sd"
SlashCmdList["STATDIMINISHING"] = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if msg == "" then
		StatDiminishing_SetEnabled(not Enabled())
		print(Enabled() and L.cmdOn or L.cmdOff)
	elseif msg == "on" then
		StatDiminishing_SetEnabled(true)
		print(L.cmdOn)
	elseif msg == "off" then
		StatDiminishing_SetEnabled(false)
		print(L.cmdOff)
	elseif msg == "status" then
		print(Enabled() and L.cmdOnNow or L.cmdOffNow)
	elseif msg == "config" or msg == "设置" then
		if StatDiminishing_OpenConfig then StatDiminishing_OpenConfig() end
	else
		print(L.cmdUsage)
	end
end


local BASE_SPEED = BASE_MOVEMENT_SPEED or 7

local SPEED_PERCENT_1 = {
	breakpointData = {
		{ breakpoint = 0, abbreviation = "%", significandDivisor = 0.006999, fractionDivisor = 10, abbreviationIsGlobal = false },
	},
}
local SPEED_PERCENT_0 = {
	breakpointData = {
		{ breakpoint = 0, abbreviation = "%", significandDivisor = 1, fractionDivisor = 1, abbreviationIsGlobal = false },
	},
}

local HUD_WIDTH, HUD_HEIGHT = 150, 26

local HUD_BACKDROP = {
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true, tileSize = 16, edgeSize = 12,
	insets = { left = 2, right = 2, top = 2, bottom = 2 },
}

function StatDiminishing_GetSpeedOpt(key)
	local hud = DB().hud
	if type(hud) ~= "table" then return DEFAULTS.hud[key] end
	local value = hud[key]
	if value == nil then return DEFAULTS.hud[key] end
	return value
end

function StatDiminishing_SetSpeedOpt(key, value)
	local db = DB()
	if type(db.hud) ~= "table" then db.hud = {} end
	db.hud[key] = value
end

local function IsSecret(value)
	return issecretvalue and issecretvalue(value) or false
end

function StatDiminishing_IsSpeedOn()
	return GetOpt("speedModule") and true or false
end

function StatDiminishing_SetSpeedOn(on)
	SetOpt("speedModule", on and true or false)
	StatDiminishing_RefreshFeatures()
end

function StatDiminishing_IsSpeedRunning()
	return StatDiminishing_IsSpeedOn() and Enabled()
end

local function SpeedText(value, opts, toPercent)
	if IsSecret(value) then
		if AbbreviateNumbers then return AbbreviateNumbers(value, opts) end
		return "--"
	end
	if type(value) ~= "number" then return "--" end
	if toPercent then return format("%.1f%%", value / BASE_SPEED * 100) end
	return format("%.0f%%", value)
end

local hud = CreateFrame("Frame", "StatDiminishingSpeedHud", UIParent)
hud:SetSize(HUD_WIDTH, HUD_HEIGHT)
hud:SetFrameStrata("MEDIUM")
hud:SetClampedToScreen(true)
hud:SetMovable(true)
hud:Hide()

local content = CreateFrame("Frame", nil, hud, "BackdropTemplate")
content:SetSize(HUD_WIDTH, HUD_HEIGHT)
content:SetPoint("CENTER", hud, "CENTER", 0, 0)

local FONT_PATH, FONT_SIZE = GameFontHighlight:GetFont()
FONT_PATH = FONT_PATH or STANDARD_TEXT_FONT
FONT_SIZE = FONT_SIZE or 12

local measure = content:CreateFontString(nil, "BACKGROUND")
measure:SetFont(FONT_PATH, FONT_SIZE, "")
measure:SetText("   ")
local TEXT_GAP = measure:GetStringWidth()

measure:SetText("移动")
measure:SetFont(FONT_PATH, FONT_SIZE, "")
local plainWidth = measure:GetStringWidth()
measure:SetFont(FONT_PATH, FONT_SIZE, "OUTLINE")
local OUTLINE_SHIFT = (measure:GetStringWidth() - plainWidth) / 4
if OUTLINE_SHIFT <= 0 then OUTLINE_SHIFT = 0.4 end
measure:SetText("")

local function NewText(previous)
	local text = content:CreateFontString(nil, "OVERLAY")
	if previous then
		text:SetPoint("LEFT", previous, "RIGHT", TEXT_GAP, 0)
	else
		text:SetPoint("LEFT", content, "LEFT", 6, 0)
	end
	text:SetFont(FONT_PATH, FONT_SIZE, "")
	local outline = content:CreateFontString(nil, "BORDER")
	outline:SetPoint("CENTER", text, "CENTER", 0, 0)
	outline:SetFont(FONT_PATH, FONT_SIZE, "OUTLINE")
	text.outline = outline
	return text
end

local moveLabel = NewText()
local moveValue = NewText(moveLabel)
local glideLabel = NewText()
local glideValue = NewText(glideLabel)
local allTexts = { moveLabel, moveValue, glideLabel, glideValue }
local outlineOn = true

local function ApplyColor()
	local r, g, b = StatDiminishing_GetSpeedOpt("r"), StatDiminishing_GetSpeedOpt("g"), StatDiminishing_GetSpeedOpt("b")
	for _, text in ipairs(allTexts) do
		text:SetTextColor(r, g, b)
		text.outline:SetTextColor(r, g, b)
	end
end

local function ApplyStyle()
	local shift = tonumber(StatDiminishing_GetSpeedOpt("outlineShift")) or OUTLINE_SHIFT
	outlineOn = StatDiminishing_GetSpeedOpt("outline") and true or false
	ApplyColor()
	for _, text in ipairs(allTexts) do
		text.outline:SetPoint("CENTER", text, "CENTER", shift, 0)
	end
end

local function SetText(text, value)
	text:SetText(value)
	text.outline:SetText(value)
end

local function SetTextShown(text, shown)
	text:SetShown(shown)
	text.outline:SetShown(shown and outlineOn)
end

local function ApplyPosition()
	hud:ClearAllPoints()
	hud:SetPoint(StatDiminishing_GetSpeedOpt("point"), UIParent, StatDiminishing_GetSpeedOpt("relPoint"),
		StatDiminishing_GetSpeedOpt("x"), StatDiminishing_GetSpeedOpt("y"))
end

local function ApplyScale()
	content:SetScale(StatDiminishing_GetSpeedOpt("scale"))
end

local function ApplyLocked()
	if StatDiminishing_GetSpeedOpt("locked") then
		content:SetBackdrop(nil)
		content:EnableMouse(false)
	else
		content:SetBackdrop(HUD_BACKDROP)
		content:SetBackdropColor(0, 0, 0, 0.45)
		content:SetBackdropBorderColor(1, 1, 1, 0.6)
		content:EnableMouse(true)
	end
end

content:RegisterForDrag("LeftButton")

content:SetScript("OnDragStart", function()
	if StatDiminishing_GetSpeedOpt("locked") then return end
	hud:StartMoving()
end)

content:SetScript("OnDragStop", function()
	hud:StopMovingOrSizing()
	local point, _, relPoint, x, y = hud:GetPoint()
	if point then
		StatDiminishing_SetSpeedOpt("point", point)
		StatDiminishing_SetSpeedOpt("relPoint", relPoint)
		StatDiminishing_SetSpeedOpt("x", x)
		StatDiminishing_SetSpeedOpt("y", y)
	end
end)


local currentLine
local function UpdateSpeedHud()
	if not StatDiminishing_IsSpeedRunning() or not StatDiminishing_GetSpeedOpt("show") then
		currentLine = nil
		hud:Hide()
		return
	end

	local isGliding, forwardSpeed
	if C_PlayerInfo and C_PlayerInfo.GetGlidingInfo then
		isGliding, _, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
	end

	local gliding = false
	if not (issecretvalue and issecretvalue(isGliding)) then
		gliding = isGliding and true or false
	end
	local line
	if gliding then
		if StatDiminishing_GetSpeedOpt("glide") then line = "glide" end
	elseif StatDiminishing_GetSpeedOpt("move") and GetUnitSpeed then
		line = "move"
	end

	if line ~= currentLine then
		currentLine = line
		SetTextShown(moveLabel, line == "move")
		SetTextShown(moveValue, line == "move")
		SetTextShown(glideLabel, line == "glide")
		SetTextShown(glideValue, line == "glide")
		if line == "move" then
			SetText(moveLabel, L.move)
		elseif line == "glide" then
			SetText(glideLabel, L.glide)
		end
	end

	if line == "move" then
		SetText(moveValue, SpeedText(select(2, GetUnitSpeed("player")), SPEED_PERCENT_1, true))
		hud:Show()
	elseif line == "glide" then
		SetText(glideValue, SpeedText(forwardSpeed, SPEED_PERCENT_0, false))
		hud:Show()
	else
		hud:Hide()
	end
end

local ticker = CreateFrame("Frame")
local elapsed = 0
ticker:SetScript("OnUpdate", function(_, delta)
	elapsed = elapsed + delta
	if elapsed < 0.15 then return end
	elapsed = 0
	UpdateSpeedHud()
end)

function StatDiminishing_RefreshSpeedHud()
	ApplyStyle()
	ApplyScale()
	ApplyPosition()
	ApplyLocked()
	currentLine = nil
	UpdateSpeedHud()
end

local ROW_STAT = "DSM_MOVESPEED"

RowOnEnter = function(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_MOVEMENT_SPEED))
	GameTooltip:AddLine(SpeedText(select(2, GetUnitSpeed("player")), SPEED_PERCENT_1, true))
	GameTooltip:Show()
end

local function RowUpdate(statFrame, unit)
	if unit ~= "player" or not GetUnitSpeed then
		statFrame:Hide()
		return
	end
	PaperDollFrame_SetLabelAndText(statFrame, STAT_MOVEMENT_SPEED, SpeedText(select(2, GetUnitSpeed(unit)), SPEED_PERCENT_1, true), false, 0)
	statFrame.onEnterFunc = RowOnEnter
	statFrame.UpdateTooltip = RowOnEnter
	statFrame:Show()
end

local function RegisterPaneStat()
	if type(PAPERDOLL_STATINFO) ~= "table" then return false end
	if not PAPERDOLL_STATINFO[ROW_STAT] then
		PAPERDOLL_STATINFO[ROW_STAT] = { updateFunc = RowUpdate }
	end
	return true
end

local paneRow = { stat = ROW_STAT }

function StatDiminishing_ShouldShowPaneSpeed()
	return GetOpt("paneSpeed") and true or false
end

local function GetEnhancementStats()
	if type(PAPERDOLL_STATCATEGORIES) ~= "table" then return nil end
	for _, category in ipairs(PAPERDOLL_STATCATEGORIES) do
		if category.categoryFrame == "EnhancementsCategory" and type(category.stats) == "table" then
			return category.stats
		end
	end
end

local function SyncPaneRow()
	local stats = GetEnhancementStats()
	if not stats then return false end

	local index
	for i, entry in ipairs(stats) do
		if entry == paneRow then index = i break end
	end

	local want = StatDiminishing_IsSpeedRunning() and StatDiminishing_ShouldShowPaneSpeed()
	if want and not index then
		if not RegisterPaneStat() then return false end
		tinsert(stats, paneRow)
		return true
	elseif not want and index then
		tremove(stats, index)
		return true
	end
	return false
end

local function RefreshStatsPane()
	if not (PaperDollFrame_UpdateStats and CharacterStatsPane and CharacterStatsPane.statsFramePool) then return end
	if not (CharacterFrame and CharacterFrame:IsShown()) then return end
	if InCombatLockdown and InCombatLockdown() then return end
	if issecretvalue and GetUnitSpeed then
		local _, runSpeed = GetUnitSpeed("player")
		if runSpeed and issecretvalue(runSpeed) then return end
	end
	PaperDollFrame_UpdateStats()
end

local injected = false
local function TryInject()
	if injected then return end
	if not GetEnhancementStats() then return end
	if not RegisterPaneStat() then return end
	injected = true
	if SyncPaneRow() then RefreshStatsPane() end
end

function StatDiminishing_SetPaneSpeed(on)
	DB().paneSpeed = on and true or false
	if SyncPaneRow() then
		RefreshStatsPane()
	end
end

function StatDiminishing_RefreshFeatures()
	if SyncPaneRow() then RefreshStatsPane() end
	StatDiminishing_RefreshSpeedHud()
	if StatDiminishing_UpdateOptionsGating then StatDiminishing_UpdateOptionsGating() end
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("ADDON_LOADED")
watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
watcher:RegisterEvent("PLAYER_IS_GLIDING_CHANGED")
watcher:SetScript("OnEvent", function(self, event, arg1)
	if event == "PLAYER_LOGIN" then
		StatDiminishing_RefreshSpeedHud()
	elseif event == "ADDON_LOADED" then
		if arg1 == ADDON_NAME then
			if type(StatDiminishingDB) ~= "table" then StatDiminishingDB = {} end
			StatDiminishing_RefreshSpeedHud()
		end
	elseif event == "PLAYER_IS_GLIDING_CHANGED" then
		UpdateSpeedHud()
		return
	elseif event == "PLAYER_REGEN_ENABLED" then
		RefreshStatsPane()
		return
	end
	TryInject()
end)


local frame = CreateFrame("Frame", "StatDiminishingOptionsFrame", UIParent, "BackdropTemplate")
frame:SetSize(400, 470)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetToplevel(true)
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetBackdrop({
	bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
	edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
	tile = true, tileSize = 32, edgeSize = 32,
	insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
frame:Hide()
tinsert(UISpecialFrames, "StatDiminishingOptionsFrame")

local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetText(L.title)

local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -6, -6)

local refreshers = {}
local gated = {}
local lastRow

local function Gate(level, row, interactive)
	tinsert(gated, { level = level, row = row, widget = interactive })
end

local function UpdateGated()
	local moduleOn = StatDiminishing_IsSpeedRunning and StatDiminishing_IsSpeedRunning()
	local hudOn = moduleOn and StatDiminishing_GetSpeedOpt("show") and true or false
	for _, item in ipairs(gated) do
		local on = (item.level == 2) and hudOn or moduleOn
		item.row:SetAlpha(on and 1 or 0.4)
		if item.widget then
			if on then item.widget:Enable() else item.widget:Disable() end
		end
	end
end

function StatDiminishing_UpdateOptionsGating()
	UpdateGated()
end

local function NextRow(gap)
	local row = CreateFrame("Frame", nil, frame)
	row:SetSize(348, 24)
	if lastRow then
		row:SetPoint("TOPLEFT", lastRow, "BOTTOMLEFT", 0, -(gap or 6))
	else
		row:SetPoint("TOPLEFT", frame, "TOPLEFT", 26, -50)
	end
	lastRow = row
	return row
end

local function Section(text, level)
	local row = NextRow(12)
	Gate(level or 1, row)
	local fontString = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	fontString:SetPoint("LEFT", row, "LEFT", 2, 0)
	fontString:SetTextColor(1, 0.82, 0)
	fontString:SetText(text)
end

local function MakeCheck(text, getter, setter, level)
	local row = NextRow()
	local check = CreateFrame("CheckButton", nil, row)
	if level then Gate(level, row, check) end
	check:SetSize(24, 24)
	check:SetPoint("LEFT", row, "LEFT", 0, 0)
	check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	check:SetHitRectInsets(0, -300, 0, 0)
	local label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("LEFT", check, "RIGHT", 4, 0)
	check:SetFontString(label)
	check:SetText(text)
	check:SetScript("OnClick", function(self)
		setter(self:GetChecked() and true or false)
	end)
	tinsert(refreshers, function() check:SetChecked(getter() and true or false) end)
end

local function MakeSlider(text, min, max, decimals, getter, setter, formatText, level)
	local row = NextRow()
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("LEFT", row, "LEFT", 4, 0)
	label:SetText(text)

	local slider = CreateFrame("Slider", nil, row)
	if level then Gate(level, row, slider) end
	slider:SetOrientation("HORIZONTAL")
	slider:SetSize(150, 16)
	slider:SetMinMaxValues(min, max)
	slider:SetValueStep(10 ^ -decimals)
	slider:SetObeyStepOnDrag(true)
	slider:SetPoint("LEFT", label, "RIGHT", 16, 0)
	slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
	local background = slider:CreateTexture(nil, "BACKGROUND")
	background:SetTexture("Interface\\Buttons\\UI-SliderBar-Background")
	background:SetAllPoints(true)

	local valueText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	valueText:SetPoint("LEFT", slider, "RIGHT", 8, 0)

	local factor = 10 ^ decimals
	local updating = false
	local function Round(value)
		return floor(value * factor + 0.5) / factor
	end
	slider:SetScript("OnValueChanged", function(_, value)
		value = Round(value)
		valueText:SetText(formatText(value))
		if updating then return end
		setter(value)
	end)
	tinsert(refreshers, function()
		updating = true
		slider:SetValue(getter())
		updating = false
	end)
end

local function MakeColorRow(text, keyR, keyG, keyB, level)
	local row = NextRow()
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("LEFT", row, "LEFT", 4, 0)
	label:SetText(text)

	local swatch = CreateFrame("Button", nil, row)
	if level then Gate(level, row, swatch) end
	swatch:SetSize(22, 22)
	swatch:SetPoint("LEFT", label, "RIGHT", 16, 0)
	swatch:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	local texture = swatch:CreateTexture(nil, "ARTWORK")
	texture:SetAllPoints(true)

	local function UpdateSwatch()
		texture:SetColorTexture(StatDiminishing_GetSpeedOpt(keyR), StatDiminishing_GetSpeedOpt(keyG), StatDiminishing_GetSpeedOpt(keyB), 1)
	end

	swatch:SetScript("OnClick", function()
		if not (ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow) then return end
		local oldR, oldG, oldB = StatDiminishing_GetSpeedOpt(keyR), StatDiminishing_GetSpeedOpt(keyG), StatDiminishing_GetSpeedOpt(keyB)
		if not ColorPickerFrame.sdOriginalStrata then
			ColorPickerFrame.sdOriginalStrata = ColorPickerFrame:GetFrameStrata()
			ColorPickerFrame:HookScript("OnHide", function(self)
				self:SetFrameStrata(self.sdOriginalStrata)
			end)
		end
		ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
		ColorPickerFrame:SetupColorPickerAndShow({
			r = oldR, g = oldG, b = oldB,
			hasOpacity = false,
			swatchFunc = function()
				local r, g, b = ColorPickerFrame:GetColorRGB()
				StatDiminishing_SetSpeedOpt(keyR, r)
				StatDiminishing_SetSpeedOpt(keyG, g)
				StatDiminishing_SetSpeedOpt(keyB, b)
				UpdateSwatch()
				ApplyColor()
			end,
			cancelFunc = function()
				StatDiminishing_SetSpeedOpt(keyR, oldR)
				StatDiminishing_SetSpeedOpt(keyG, oldG)
				StatDiminishing_SetSpeedOpt(keyB, oldB)
				UpdateSwatch()
				ApplyColor()
			end,
		})
	end)
	tinsert(refreshers, UpdateSwatch)
end

MakeCheck(L.speedOn, function()
	return StatDiminishing_IsSpeedOn and StatDiminishing_IsSpeedOn()
end, function(value)
	if StatDiminishing_SetSpeedOn then StatDiminishing_SetSpeedOn(value) end
	UpdateGated()
end)

Section(L.sectionPane)
MakeCheck(L.paneSpeed, function()
	return StatDiminishing_ShouldShowPaneSpeed and StatDiminishing_ShouldShowPaneSpeed()
end, function(value)
	if StatDiminishing_SetPaneSpeed then StatDiminishing_SetPaneSpeed(value) end
end, 1)

Section(L.sectionHud)
MakeCheck(L.hudShow, function()
	return StatDiminishing_GetSpeedOpt("show")
end, function(value)
	StatDiminishing_SetSpeedOpt("show", value)
	currentLine = nil
	UpdateSpeedHud()
	UpdateGated()
end, 1)
MakeCheck(L.hudMove, function()
	return StatDiminishing_GetSpeedOpt("move")
end, function(value)
	StatDiminishing_SetSpeedOpt("move", value)
	currentLine = nil
	UpdateSpeedHud()
end, 2)
MakeCheck(L.hudGlide, function()
	return StatDiminishing_GetSpeedOpt("glide")
end, function(value)
	StatDiminishing_SetSpeedOpt("glide", value)
	currentLine = nil
	UpdateSpeedHud()
end, 2)

MakeSlider(L.hudScale, 0.5, 2, 2, function()
	return StatDiminishing_GetSpeedOpt("scale")
end, function(value)
	StatDiminishing_SetSpeedOpt("scale", value)
	ApplyScale()
end, function(value)
	return format("%d%%", value * 100)
end, 2)

MakeColorRow(L.hudColor, "r", "g", "b", 2)
MakeCheck(L.hudOutline, function()
	return StatDiminishing_GetSpeedOpt("outline")
end, function(value)
	StatDiminishing_SetSpeedOpt("outline", value)
	ApplyStyle()
	currentLine = nil
	UpdateSpeedHud()
end, 2)

MakeCheck(L.hudLocked, function()
	return StatDiminishing_GetSpeedOpt("locked")
end, function(value)
	StatDiminishing_SetSpeedOpt("locked", value)
	ApplyLocked()
end, 2)

do
	local row = NextRow()
	local reset = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
	Gate(2, row, reset)
	reset:SetSize(110, 22)
	reset:SetPoint("LEFT", row, "LEFT", 4, 0)
	reset:SetText(L.hudReset)
	reset:SetScript("OnClick", function()
		StatDiminishing_SetSpeedOpt("point", DEFAULTS.hud.point)
		StatDiminishing_SetSpeedOpt("relPoint", DEFAULTS.hud.relPoint)
		StatDiminishing_SetSpeedOpt("x", DEFAULTS.hud.x)
		StatDiminishing_SetSpeedOpt("y", DEFAULTS.hud.y)
		ApplyPosition()
	end)
end

local closeButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
closeButton:SetSize(100, 22)
closeButton:SetPoint("BOTTOMRIGHT", -24, 16)
closeButton:SetText(L.close)
closeButton:SetScript("OnClick", function() frame:Hide() end)

function StatDiminishing_OpenConfig()
	for _, refresh in ipairs(refreshers) do
		refresh()
	end
	UpdateGated()
	frame:Show()
end

function StatDiminishing_ToggleConfig()
	if frame:IsShown() then
		frame:Hide()
	else
		StatDiminishing_OpenConfig()
	end
end

local function RegisterBlizzardOptions()
	if not (Settings and Settings.RegisterCanvasLayoutCategory) then return false end

	local holder = CreateFrame("Frame", nil, UIParent)
	holder.name = L.title

	local open = CreateFrame("Button", nil, holder, "UIPanelButtonTemplate")
	open:SetSize(160, 24)
	open:SetPoint("TOPLEFT", 16, -16)
	open:SetText(L.openConfig)
	open:SetScript("OnClick", StatDiminishing_OpenConfig)

	Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(holder, L.addonName))
	return true
end

if not RegisterBlizzardOptions() then
	local waiter = CreateFrame("Frame")
	waiter:RegisterEvent("ADDON_LOADED")
	waiter:SetScript("OnEvent", function(self)
		if RegisterBlizzardOptions() then self:UnregisterEvent("ADDON_LOADED") end
	end)
end
