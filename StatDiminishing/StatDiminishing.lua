local ADDON_NAME = ...























local function PaletteRGB(hex)
	hex = type(hex) == "string" and hex:match("^#?(%x%x%x%x%x%x)$")
	if not hex then return 1, 1, 1 end
	return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

local ATTR_PALETTE = {
	primary     = "FFA100",	
	stamina     = "FFFFFF",	
	armor       = "B3B3B3",	
	crit        = "FF3D53",	
	haste       = "85FF02",	
	mastery     = "0B92FF",	
	versatility = "5DE8FF",	
	leech       = "C41E3A",	
	avoidance   = "71FFC9",	
	speed       = "FFE949",	
	block       = "FF8800",	
	parry       = "FF0000",	
	dodge       = "71FFC9",	
	movespeed   = "FFE949",	
}


local function AttrRow(id, on, mode)
	local hex = ATTR_PALETTE[id]
	local r, g, b = 1, 1, 1
	if hex then r, g, b = PaletteRGB(hex) end
	return { id = id, on = on, mode = mode, r = r, g = g, b = b }
end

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
	attrModule = false,		
	specMode = "shared",	
	
	
	attrHud = {
		showDr = false,			
		scale = 1.2,			
		bgAlpha = 0,			
		outline = true,			
		locked = true,			
		point = "CENTER",		
		relPoint = "CENTER",
		x = 280,
		y = 0,
		
		rows = {
			AttrRow("primary",      true,   "value"),
			AttrRow("stamina",      false,  "value"),
			AttrRow("armor",        false,  "value"),
			AttrRow("crit",         true,   "pct"),
			AttrRow("haste",        true,   "pct"),
			AttrRow("mastery",      true,   "pct"),
			AttrRow("versatility",  true,   "pct"),
			AttrRow("leech",        false,  "pct"),
			AttrRow("avoidance",    false,  "pct"),
			AttrRow("speed",        false,  "pct"),
			AttrRow("block",        false,  "pct"),
			AttrRow("parry",        false,  "pct"),
			AttrRow("dodge",        false,  "pct"),
			AttrRow("movespeed",    false,  "pct"),
		},
	},
}




local L
if GetLocale() == "zhCN" then
	L = {
		pctLabel0   = "0% 递减",
		pctLabelFmt = "-%d%% 递减",
		drBracket   = "递减档位",
		cmdOn       = "|cff00ff00StatDiminishing: 已开启|r",
		cmdOff      = "|cffff0000StatDiminishing: 已关闭|r",
		cmdOnNow    = "StatDiminishing: 当前已开启",
		cmdOffNow   = "StatDiminishing: 当前已关闭",
		cmdUsage    = "用法:/sd切换开关||on开||off关||status查状态||config开属性统计设置",
		move        = "移速",
		glide       = "驭空术速度",
		title       = "属性统计设置",
		addonName   = "属性统计提示",
		speedOn     = "启用速度模块",
		sectionPane = "角色面板",
		paneSpeed   = "在强化属性里显示移速",
		sectionHud  = "速度悬浮窗",
		hudShow     = "显示速度悬浮窗",
		hudMove     = "显示移速",
		hudGlide    = "显示驭空术速度",
		hudScale    = "整体缩放",
		hudColor    = "文字颜色",
		hudOutline  = "文字描边",
		hudLocked   = "锁定位置(取消勾选后就能直接拖)",
		hudReset    = "重置位置",
		openConfig  = "打开设置",
		attrOn      = "启用属性悬浮窗",
		attrHudName = "属性悬浮窗",
		attrShowDr  = "显示递减档位",
		sectionAttrList = "显示属性",
		attrPickOwned = "一键选择当前非0属性",
		attrPickBusy = "StatDiminishing: 战斗中取不到属性值,稍后再点",
		sectionAttrLook = "属性悬浮窗外观",
		attrAllOn   = "全部启用",
		attrAllOff  = "全部关闭",
		attrReset   = "恢复默认",
		attrResetConfirm = "再点一次确认",
		attrBgAlpha = "背景透明度",
		attrFontColor = "字体颜色",
		attrColorClass = "职业颜色",
		attrColorWhite = "全部白色",
		tipColorClass = "整个列表改成职业色(统一样式时连各专精一起改)",
		tipColorWhite = "整个列表改成白色(统一样式时连各专精一起改)",
		modeValue   = "数值",
		modePct     = "百分比",
		modeBoth    = "两者",
		attrDrFmt   = "· 档%d %s",
		attrPrimary = "主属性",
		attrStamina = "耐力",
		attrArmor   = "护甲",
		attrBlock   = "格挡",
		attrParry   = "招架",
		attrDodge   = "躲闪",
		specTitle   = "专精样式",
		specShared  = "全角色统一样式",
		specShowTip = "勾选后本专精显示悬浮窗",
		specActive  = "当前专精",
		specEditTip = "点击编辑这个专精的样式",
		specSharedTip = "统一样式下所有专精共用这套设置;取消勾选后可分开改",
	}
elseif GetLocale() == "zhTW" then
	L = {
		pctLabel0   = "0% 遞減",
		pctLabelFmt = "-%d%% 遞減",
		drBracket   = "遞減檔位",
		cmdOn       = "|cff00ff00StatDiminishing: 已開啟|r",
		cmdOff      = "|cffff0000StatDiminishing: 已關閉|r",
		cmdOnNow    = "StatDiminishing: 目前為開啟",
		cmdOffNow   = "StatDiminishing: 目前為關閉",
		cmdUsage    = "用法:/sd切換開關||on開||off關||status查狀態||config開屬性統計設定",
		move        = "移速",
		glide       = "飛龍騎術速度",
		title       = "屬性統計設定",
		addonName   = "屬性統計提示",
		speedOn     = "啟用速度模組",
		sectionPane = "角色資訊",
		paneSpeed   = "在強化屬性裡顯示移速",
		sectionHud  = "速度浮動視窗",
		hudShow     = "顯示速度浮動視窗",
		hudMove     = "顯示移速",
		hudGlide    = "顯示飛龍騎術速度",
		hudScale    = "整體縮放",
		hudColor    = "文字顏色",
		hudOutline  = "文字描邊",
		hudLocked   = "鎖定位置(取消勾選後就能直接拖)",
		hudReset    = "重設位置",
		openConfig  = "開啟設定",
		attrOn      = "啟用屬性浮動視窗",
		attrHudName = "屬性浮動視窗",
		attrShowDr  = "顯示遞減檔位",
		sectionAttrList = "顯示屬性",
		attrPickOwned = "一鍵選擇目前非0屬性",
		attrPickBusy = "StatDiminishing: 戰鬥中取不到屬性值,稍後再點",
		sectionAttrLook = "屬性浮動視窗外觀",
		attrAllOn   = "全部啟用",
		attrAllOff  = "全部關閉",
		attrReset   = "恢復預設",
		attrResetConfirm = "再點一次確認",
		attrBgAlpha = "背景透明度",
		attrFontColor = "字體顏色",
		attrColorClass = "職業顏色",
		attrColorWhite = "全部白色",
		tipColorClass = "整個清單改成職業色(統一樣式時連各專精一起改)",
		tipColorWhite = "整個清單改成白色(統一樣式時連各專精一起改)",
		modeValue   = "數值",
		modePct     = "百分比",
		modeBoth    = "兩者",
		attrDrFmt   = "· 檔%d %s",
		attrPrimary = "主屬性",
		attrStamina = "耐力",
		attrArmor   = "護甲",
		attrBlock   = "格擋",
		attrParry   = "招架",
		attrDodge   = "閃躲",
		specTitle   = "專精樣式",
		specShared  = "全角色統一樣式",
		specShowTip = "勾選後本專精顯示浮動視窗",
		specActive  = "目前專精",
		specEditTip = "點擊編輯這個專精的樣式",
		specSharedTip = "統一樣式下所有專精共用這套設定;取消勾選後可分開改",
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
		move        = STAT_MOVEMENT_SPEED or "Movement Speed",
		glide       = "Skyriding Speed",
		title       = "Stat Settings",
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
		attrOn      = "Enable stat window",
		attrHudName = "Stat window",
		attrShowDr  = "Show DR bracket",
		sectionAttrList = "Stats",
		attrPickOwned = "Select non-zero stats",
		attrPickBusy = "StatDiminishing: stats are unavailable in combat, try again later",
		sectionAttrLook = "Stat window look",
		attrAllOn   = "Show all",
		attrAllOff  = "Hide all",
		attrReset   = "Defaults",
		attrResetConfirm = "Click again",
		attrBgAlpha = "Background opacity",
		attrFontColor = "Font color",
		attrColorClass = "Class color",
		attrColorWhite = "All white",
		tipColorClass = "Recolor the whole list with your class color (shared style also updates specs)",
		tipColorWhite = "Recolor the whole list white (shared style also updates specs)",
		modeValue   = "Value",
		modePct     = "Percent",
		modeBoth    = "Both",
		attrDrFmt   = "· B%d %s",
		attrPrimary = "Primary stat",
		attrStamina = "Stamina",
		attrArmor   = "Armor",
		attrBlock   = "Block",
		attrParry   = "Parry",
		attrDodge   = "Dodge",
		specTitle   = "Spec styles",
		specShared  = "Same style for all specs",
		specShowTip = "Check to show the stat window in this spec",
		specActive  = "Current spec",
		specEditTip = "Click to edit this spec's style",
		specSharedTip = "All specs share these settings; uncheck to edit each spec separately.",
	}
end







local function CopyTable(source)
	local copy = {}
	for key, value in pairs(source) do
		copy[key] = type(value) == "table" and CopyTable(value) or value
	end
	return copy
end



local savedLoaded = false
local checkedDB

local MigrateCharDB
do
	local CHAR_SCHEMA = 1
	
	local MIGRATE_KEYS = { "enabled", "speedModule", "paneSpeed", "hud", "attrModule", "attrHud" }

	MigrateCharDB = function(db)
		if db.schema then return end
		local old = StatDiminishingDB
		if type(old) == "table" then
			for _, key in ipairs(MIGRATE_KEYS) do
				local value = old[key]
				if type(value) == "table" then
					db[key] = CopyTable(value)
				elseif value ~= nil then
					db[key] = value
				end
			end
		end
		db.schema = CHAR_SCHEMA
	end
end









local PaintAttrPalette
do
	local PALETTE_SCHEMA = 2

	
	local OLD_PALETTE = {
		primary     = "FF7C0A",
		stamina     = "FFFFFF",
		armor       = "B3B3B3",
		crit        = "FFFF00",
		haste       = "FF4400",
		mastery     = "A335EE",
		versatility = "0070FF",
		leech       = "C41E3A",
		avoidance   = "71FFC9",
		speed       = "66FF00",
		block       = "FF8800",
		parry       = "FF0000",
		dodge       = "71FFC9",
		movespeed   = "66FF00",
	}

	
	local function SameColor(row, r, g, b)
		if type(row.r) ~= "number" or type(row.g) ~= "number" or type(row.b) ~= "number" then return false end
		return math.abs(row.r - r) < 0.002 and math.abs(row.g - g) < 0.002 and math.abs(row.b - b) < 0.002
	end

	
	local function PaintRows(rows, scheme)
		if type(rows) ~= "table" then return end
		for _, row in ipairs(rows) do
			if type(row) == "table" then
				local hex = ATTR_PALETTE[row.id]
				if hex then
					local matches
					if not scheme then
						matches = row.r == 1 and row.g == 1 and row.b == 1
					else
						local old = OLD_PALETTE[row.id]
						matches = old and SameColor(row, PaletteRGB(old))
					end
					if matches then row.r, row.g, row.b = PaletteRGB(hex) end
				end
			end
		end
	end

	
	
	PaintAttrPalette = function(db)
		local scheme = db.palette
		if type(scheme) == "number" and scheme >= PALETTE_SCHEMA then return end
		if type(scheme) ~= "number" then scheme = nil end
		db.palette = PALETTE_SCHEMA
		if type(db.attrHud) == "table" then PaintRows(db.attrHud.rows, scheme) end
		if type(db.specs) == "table" then
			for _, entry in pairs(db.specs) do
				if type(entry) == "table" and type(entry.attrHud) == "table" then
					PaintRows(entry.attrHud.rows, scheme)
				end
			end
		end
	end
end

local function DB()
	local db = StatDiminishingCharDB
	if type(db) ~= "table" then
		db = {}
		StatDiminishingCharDB = db
	end
	
	if savedLoaded and db ~= checkedDB then
		MigrateCharDB(db)
		PaintAttrPalette(db)
		checkedDB = db
	end
	return db
end


local function OnSavedLoaded()
	savedLoaded = true
	DB()
end


do
	local store = CreateFrame("Frame")
	store:RegisterEvent("ADDON_LOADED")
	store:SetScript("OnEvent", function(self, _, name)
		if name ~= ADDON_NAME then return end
		OnSavedLoaded()
		self:UnregisterEvent("ADDON_LOADED")
	end)
end

local function GetOpt(key)
	local value = DB()[key]
	if value == nil then return DEFAULTS[key] end
	return value
end

local function SetOpt(key, value)
	DB()[key] = value
end

local function Enabled()
	return GetOpt("enabled") and true or false
end


local function IsSecret(value)
	return issecretvalue and issecretvalue(value) or false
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







local barHolder = nil
local barFill = nil
local barShownTooltips = {}

local shownStatId

local function GetBarHolder()
	if not barHolder then
		barHolder = CreateFrame("Frame", nil, GameTooltip)
		barHolder:SetHeight(4)
		local background = barHolder:CreateTexture(nil, "BACKGROUND")
		background:SetColorTexture(0.5, 0.5, 0.5, 0.8)
		background:SetHeight(2)
		background:SetPoint("TOPLEFT", barHolder, "TOPLEFT", 0, -1)
		background:SetPoint("TOPRIGHT", barHolder, "TOPRIGHT", 0, -1)
		barHolder:Hide()
	end
	return barHolder
end

local function GetBarFill()
	if not barFill then
		barFill = CreateFrame("StatusBar", nil, GetBarHolder())
		barFill:SetAllPoints(GetBarHolder())
		barFill:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	end
	return barFill
end

local function HideBar()
	if barHolder then barHolder:Hide() end
end


local function PenaltyColor(penalty)
	if penalty < 0.05 then return 0, 1, 0 end
	if penalty < 0.15 then return 1, 1, 0 end
	if penalty < 0.25 then return 1, 0.6, 0 end
	if penalty < 0.35 then return 1, 0.35, 0 end
	return 1, 0.15, 0.15
end


local function FindDrLine(tooltip)
	for i = 1, tooltip:NumLines() do
		local left = _G["GameTooltipTextLeft"..i]
		local text = left and left:GetText()
		
		if text and not IsSecret(text) and text == L.drBracket then return i end
	end
end



local function SetBarFill(bracketRating, bracketMax, r, g, b)
	local fill = GetBarFill()
	fill:SetMinMaxValues(0, bracketMax > 0 and bracketMax or 1)
	fill:SetValue(bracketRating)
	fill:SetStatusBarColor(r, g, b)
	fill:Show()
end

local function ShowInfo(tooltip, bracketRating, bracketMax, pctLabel, bracketPenalty)
	local r, g, b = PenaltyColor(bracketPenalty)
	local valueText = bracketRating .. " / " .. bracketMax .. " (" .. pctLabel .. ")"

	local drLineIndex = FindDrLine(tooltip)
	if not drLineIndex then
		tooltip:AddDoubleLine(L.drBracket, valueText, r, g, b, r, g, b)
		tooltip:AddLine(" ")
		drLineIndex = tooltip:NumLines() - 1
	else
		
		local left = _G["GameTooltipTextLeft"..drLineIndex]
		local right = _G["GameTooltipTextRight"..drLineIndex]
		if left then left:SetTextColor(r, g, b) end
		if right then
			right:SetText(valueText)
			right:SetTextColor(r, g, b)
		end
	end
	barShownTooltips[tooltip] = true

	local blankLine = _G["GameTooltipTextLeft"..(drLineIndex + 1)]
	if not blankLine then
		HideBar()
		return
	end

	local holder = GetBarHolder()
	holder:ClearAllPoints()
	
	holder:SetPoint("LEFT", blankLine, "LEFT", 0, -1)
	holder:SetPoint("RIGHT", tooltip, "RIGHT", -14, 0)
	SetBarFill(bracketRating, bracketMax, r, g, b)
	holder:Show()
end


local function ClearBar()
	barShownTooltips[GameTooltip] = nil
	shownStatId = nil
	HideBar()
end
GameTooltip:HookScript("OnHide", ClearBar)
GameTooltip:HookScript("OnTooltipCleared", ClearBar)
local function GetTrueRating(statId)
	local rating = GetCombatRating(statId)
	if not rating or IsSecret(rating) then
		return
	end
	local info = STATS[statId]
	local brackets = info.tert and BRACKETS_TERT or BRACKETS
	
	
	local bonus = GetCombatRatingBonusForCombatRatingValue and GetCombatRatingBonusForCombatRatingValue(statId, 1)
	if not bonus or IsSecret(bonus) or bonus == 0 then return end
	local conv = 1 / bonus

	local percent = rating / conv
	local bracketRating, bracketMax, bracketPenalty = 0, 0, 0
	local bracketIndex
	local trueRating = 0

	for i, b in ipairs(brackets) do
		if percent < b.size then
			bracketIndex = i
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

	
	if not bracketIndex then return end
	trueRating = math.floor(0.5 + 100 * trueRating) / 100
	local pctLabel = bracketPenalty > 0 and string.format(L.pctLabelFmt, bracketPenalty * 100) or L.pctLabel0

	
	return trueRating, bracketRating, bracketMax, pctLabel, bracketPenalty, bracketIndex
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
	if not text or IsSecret(text) then return end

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
	if IsSecret(text) then return "<secret>" end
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

do
	local PROBE_STATINFO_KEYS = { "CRITCHANCE", "HASTE", "MASTERY", "VERSATILITY", "LIFESTEAL", "AVOIDANCE", "SPEED" }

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
		HideBar()
		return
	end
	if not GameTooltip:IsShown() then return end
	if not barShownTooltips[GameTooltip] then return end 
	if not FindDrLine(GameTooltip) then return end

	
	if shownStatId then
		ApplyStat(GameTooltip, shownStatId)
	end
end

do
	local events = CreateFrame("Frame")
	events:RegisterEvent("COMBAT_RATING_UPDATE")
	
	events:RegisterUnitEvent("UNIT_STATS", "player")
	events:RegisterEvent("PLAYER_LEVEL_UP")
	events:SetScript("OnEvent", function(_, event)
		RefreshDrInfo()
	end)
end


function StatDiminishing_SetEnabled(on)
	SetOpt("enabled", on and true or false)
	if not Enabled() then
		HideBar()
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

local TEXT_GAP, OUTLINE_SHIFT
do
	
	local measure = content:CreateFontString(nil, "BACKGROUND")
	measure:SetFont(FONT_PATH, FONT_SIZE, "")
	measure:SetText("   ")
	TEXT_GAP = measure:GetStringWidth()

	
	
	
	measure:SetText("移动")
	measure:SetFont(FONT_PATH, FONT_SIZE, "")
	local plainWidth = measure:GetStringWidth()
	measure:SetFont(FONT_PATH, FONT_SIZE, "OUTLINE")
	OUTLINE_SHIFT = (measure:GetStringWidth() - plainWidth) / 4
	if OUTLINE_SHIFT <= 0 then OUTLINE_SHIFT = 0.4 end
	measure:SetText("")
end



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


local ApplyLocked
do
	local HUD_BACKDROP = {
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 12,
		insets = { left = 2, right = 2, top = 2, bottom = 2 },
	}

	ApplyLocked = function()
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
end



local function SaveSpeedPosition(point, relPoint, x, y)
	StatDiminishing_SetSpeedOpt("point", point)
	StatDiminishing_SetSpeedOpt("relPoint", relPoint)
	StatDiminishing_SetSpeedOpt("x", x)
	StatDiminishing_SetSpeedOpt("y", y)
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
		SaveSpeedPosition(point, relPoint, x, y)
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
	if not IsSecret(isGliding) then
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



do
	local ticker = CreateFrame("Frame")
	local elapsed = 0
	ticker:SetScript("OnUpdate", function(_, delta)
		elapsed = elapsed + delta
		if elapsed < 0.15 then return end
		elapsed = 0
		UpdateSpeedHud()
	end)
end


local function RedrawSpeedHud()
	currentLine = nil
	UpdateSpeedHud()
end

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
	GameTooltip:SetText(format(PAPERDOLLFRAME_TOOLTIP_FORMAT, L.move))
	GameTooltip:AddLine(SpeedText(select(2, GetUnitSpeed("player")), SPEED_PERCENT_1, true))
	GameTooltip:Show()
end

local function RowUpdate(statFrame, unit)
	if unit ~= "player" or not GetUnitSpeed then
		statFrame:Hide()
		return
	end
	
	PaperDollFrame_SetLabelAndText(statFrame, L.move, SpeedText(select(2, GetUnitSpeed(unit)), SPEED_PERCENT_1, true), false, 0)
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



local paneDirty = false
local function RefreshStatsPane()
	if not (PaperDollFrame_UpdateStats and CharacterStatsPane and CharacterStatsPane.statsFramePool) then return end
	if not (CharacterFrame and CharacterFrame:IsShown()) then return end
	if InCombatLockdown and InCombatLockdown() then
		paneDirty = true
		return
	end
	
	if GetUnitSpeed then
		local _, runSpeed = GetUnitSpeed("player")
		if IsSecret(runSpeed) then
			paneDirty = true
			return
		end
	end
	paneDirty = false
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
	SetOpt("paneSpeed", on and true or false)
	if SyncPaneRow() then
		RefreshStatsPane()
	end
end


function StatDiminishing_RefreshFeatures()
	if SyncPaneRow() then RefreshStatsPane() end
	StatDiminishing_RefreshSpeedHud()
	
	if StatDiminishing_RefreshAttrHud then StatDiminishing_RefreshAttrHud() end
	if StatDiminishing_UpdateOptionsGating then StatDiminishing_UpdateOptionsGating() end
end

do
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
				
				OnSavedLoaded()
				StatDiminishing_RefreshSpeedHud()
			end
		elseif event == "PLAYER_IS_GLIDING_CHANGED" then
			
			UpdateSpeedHud()
			return
		elseif event == "PLAYER_REGEN_ENABLED" then
			
			if paneDirty then
				paneDirty = false
				RefreshStatsPane()
			end
			return
		end
		TryInject()
	end)
end









local ATTR_PAD, ATTR_GAP = 8, 14
local ATTR_LINE_H = FONT_SIZE + 4






local activeSpecID, primaryIndex, activeRole
local function UpdateActiveSpec()
	activeSpecID, primaryIndex, activeRole = nil, nil, nil
	local info = C_SpecializationInfo
	if not (info and info.GetSpecialization and info.GetSpecializationInfo) then return end
	local spec = info.GetSpecialization()
	if IsSecret(spec) or type(spec) ~= "number" then return end
	local specID, _, _, _, role, index = info.GetSpecializationInfo(spec, false, false, nil, UnitSex("player"))
	if not IsSecret(index) and type(index) == "number" then
		primaryIndex = index
	end
	
	local count = GetNumSpecializations and GetNumSpecializations() or 0
	if IsSecret(specID) or IsSecret(count) or type(specID) ~= "number" or type(count) ~= "number" then return end
	if specID > 0 and spec >= 1 and spec <= count then
		activeSpecID = specID
		if not IsSecret(role) and type(role) == "string" then activeRole = role end
	end
end



local critSource, critSchool = "melee", 2
local function CritPercent()
	local melee = GetCritChance()
	if IsSecret(melee) then
		if critSource == "spell" then return GetSpellCritChance(critSchool) end
		if critSource == "ranged" then return GetRangedCritChance() end
		return melee
	end
	local school, spell = 2, GetSpellCritChance(2)
	for i = 3, MAX_SPELL_SCHOOLS or 7 do
		local chance = GetSpellCritChance(i)
		if IsSecret(chance) or IsSecret(spell) then return melee end
		if chance < spell then school, spell = i, chance end
	end
	local ranged = GetRangedCritChance()
	if IsSecret(spell) or IsSecret(ranged) then return melee end
	if spell >= ranged and spell >= melee then
		critSource, critSchool = "spell", school
		return spell
	elseif ranged >= melee then
		critSource = "ranged"
		return ranged
	end
	critSource = "melee"
	return melee
end



local function VersatilityPercent()
	local fromRating = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE)
	local extra = GetVersatilityBonus(CR_VERSATILITY_DAMAGE_DONE)
	if IsSecret(fromRating) or IsSecret(extra) then return fromRating, true end
	return fromRating + extra
end

local function RatingGetter(statId)
	return function() return GetCombatRating(statId) end
end

local function RunSpeed()
	return (select(2, GetUnitSpeed("player")))
end

local MODES_ALL = { "value", "pct", "both" }
local MODES_VALUE = { "value" }





local ATTR_DEFS = {
	primary = { name = function()
			return primaryIndex and _G["SPELL_STAT" .. primaryIndex .. "_NAME"] or L.attrPrimary
		end,
		value = function()
			if not primaryIndex then return end
			return (select(2, UnitStat("player", primaryIndex)))
		end,
		modes = MODES_VALUE, big = true },
	stamina = { name = function() return _G["SPELL_STAT" .. (LE_UNIT_STAT_STAMINA or 3) .. "_NAME"] or L.attrStamina end,
		value = function() return (select(2, UnitStat("player", LE_UNIT_STAT_STAMINA or 3))) end,
		modes = MODES_VALUE, big = true },
	armor = { name = function() return STAT_ARMOR or L.attrArmor end,
		value = function() return (select(2, UnitArmor("player"))) end,
		modes = MODES_VALUE, big = true },
	crit = { name = function() return STAT_CRITICAL_STRIKE end, cr = CR_CRIT_SPELL,
		value = RatingGetter(CR_CRIT_SPELL), pct = CritPercent, modes = MODES_ALL },
	haste = { name = function() return STAT_HASTE end, cr = CR_HASTE_SPELL,
		value = RatingGetter(CR_HASTE_SPELL), pct = GetHaste, modes = MODES_ALL },
	mastery = { name = function() return STAT_MASTERY end, cr = CR_MASTERY,
		value = RatingGetter(CR_MASTERY), pct = function() return (GetMasteryEffect()) end, modes = MODES_ALL },
	versatility = { name = function() return STAT_VERSATILITY end, cr = CR_VERSATILITY_DAMAGE_DONE,
		value = RatingGetter(CR_VERSATILITY_DAMAGE_DONE), pct = VersatilityPercent, modes = MODES_ALL },
	leech = { name = function() return STAT_LIFESTEAL end, cr = CR_LIFESTEAL,
		value = RatingGetter(CR_LIFESTEAL), pct = GetLifesteal, modes = MODES_ALL },
	avoidance = { name = function() return STAT_AVOIDANCE end, cr = CR_AVOIDANCE,
		value = RatingGetter(CR_AVOIDANCE), pct = GetAvoidance, modes = MODES_ALL },
	speed = { name = function() return STAT_SPEED end, cr = CR_SPEED,
		value = RatingGetter(CR_SPEED), pct = GetSpeed, modes = MODES_ALL },
	block = { name = function() return STAT_BLOCK or L.attrBlock end,
		value = RatingGetter(CR_BLOCK), pct = GetBlockChance, modes = MODES_ALL, pick = "pct" },
	parry = { name = function() return STAT_PARRY or L.attrParry end,
		value = RatingGetter(CR_PARRY), pct = GetParryChance, modes = MODES_ALL, pick = "tankPct" },
	dodge = { name = function() return STAT_DODGE or L.attrDodge end,
		value = RatingGetter(CR_DODGE), pct = GetDodgeChance, modes = MODES_ALL, pick = "tankPct" },
	movespeed = { name = function() return L.move end,
		
		value = RunSpeed, pct = RunSpeed, modes = MODES_ALL, speed = true, noPick = true },
}
for _, def in pairs(ATTR_DEFS) do
	def.modeSet = {}
	for _, mode in ipairs(def.modes) do def.modeSet[mode] = true end
end









local function NormalizeRows(saved, base)
	local baseRows = {}
	for _, row in ipairs(base) do baseRows[row.id] = row end

	local rows, seen = {}, {}
	if type(saved) == "table" then
		for _, row in ipairs(saved) do
			if type(row) == "table" and type(row.id) == "string" and not seen[row.id] then
				seen[row.id] = true
				local def, default = ATTR_DEFS[row.id], baseRows[row.id]
				if def and default then
					if type(row.on) ~= "boolean" then row.on = default.on end
					if not def.modeSet[row.mode] then row.mode = default.mode end
					for _, key in ipairs({ "r", "g", "b" }) do
						if type(row[key]) ~= "number" then row[key] = default[key] end
					end
				end
				tinsert(rows, row)
			end
		end
	end
	for _, row in ipairs(base) do
		if not seen[row.id] then tinsert(rows, CopyTable(row)) end
	end
	return rows
end


local function NormalizeAttr(saved)
	if type(saved) ~= "table" then return CopyTable(DEFAULTS.attrHud) end
	for key, value in pairs(DEFAULTS.attrHud) do
		if key ~= "rows" and type(saved[key]) ~= type(value) then saved[key] = value end
	end
	saved.rows = NormalizeRows(saved.rows, DEFAULTS.attrHud.rows)
	return saved
end


local NormalizeStyle
do
	local STYLE_KEYS = { "showDr", "scale", "bgAlpha", "outline" }

	local function CopyStyle(source)
		local style = {}
		for _, key in ipairs(STYLE_KEYS) do style[key] = source[key] end
		style.rows = CopyTable(source.rows)
		return style
	end

	NormalizeStyle = function(saved, shared)
		if type(saved) ~= "table" then return CopyStyle(shared) end
		for _, key in ipairs(STYLE_KEYS) do
			if type(saved[key]) ~= type(shared[key]) then saved[key] = shared[key] end
		end
		saved.rows = NormalizeRows(saved.rows, shared.rows)
		return saved
	end
end

local attrChecked
local function AttrDB()
	local db = DB()
	if not attrChecked or db.attrHud ~= attrChecked then
		db.attrHud = NormalizeAttr(db.attrHud)
		attrChecked = db.attrHud
	end
	return db.attrHud
end

local function IsPerSpec()
	return GetOpt("specMode") == "perSpec"
end


local function SpecShown(specID)
	if not specID then return true end
	local specs = DB().specs
	local entry = type(specs) == "table" and specs[specID]
	return not (type(entry) == "table" and entry.show == false)
end

local function SpecEntry(specID)
	local db = DB()
	if type(db.specs) ~= "table" then db.specs = {} end
	local entry = db.specs[specID]
	if type(entry) ~= "table" then
		entry = {}
		db.specs[specID] = entry
	end
	return entry
end


local SpecStyle
do
	local styleChecked = setmetatable({}, { __mode = "k" })
	SpecStyle = function(specID)
		local shared = AttrDB()
		local entry = SpecEntry(specID)
		local style = entry.attrHud
		if type(style) ~= "table" or not styleChecked[style] then
			style = NormalizeStyle(style, shared)
			entry.attrHud = style
			styleChecked[style] = true
		end
		return style
	end
end


local function StyleFor(specID)
	if specID and IsPerSpec() then return SpecStyle(specID) end
	return AttrDB()
end

local function ActiveStyle()
	return StyleFor(activeSpecID)
end


local function SpecCount()
	local count = GetNumSpecializations and GetNumSpecializations() or 0
	if IsSecret(count) or type(count) ~= "number" then return 0 end
	return count
end


local function SpecInfo(index)
	local info = C_SpecializationInfo
	if not (info and info.GetSpecializationInfo) then return end
	local specID, name, _, icon = info.GetSpecializationInfo(index, false, false, nil, UnitSex("player"))
	if IsSecret(specID) or type(specID) ~= "number" or specID <= 0 then return end
	return specID, name, icon
end



local function SetSpecMode(mode)
	if mode == "perSpec" then
		for index = 1, SpecCount() do
			local specID = SpecInfo(index)
			if specID then SpecStyle(specID) end
		end
	else
		mode = "shared"
	end
	SetOpt("specMode", mode)
end

local function IsAttrOn()
	return GetOpt("attrModule") and true or false
end

local function IsAttrRunning()
	return IsAttrOn() and Enabled()
end

local attrHud = CreateFrame("Frame", "StatDiminishingAttrHud", UIParent)
attrHud:SetFrameStrata("MEDIUM")
attrHud:SetClampedToScreen(true)
attrHud:SetMovable(true)
attrHud:Hide()

local attrContent = CreateFrame("Frame", nil, attrHud, "BackdropTemplate")
attrContent:SetPoint("CENTER", attrHud, "CENTER", 0, 0)
attrContent:SetBackdrop({
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = false, edgeSize = 12,
	insets = { left = 2, right = 2, top = 2, bottom = 2 },
})

attrContent:SetBackdropBorderColor(1, 1, 1, 0)


local attrMeasure = attrContent:CreateFontString(nil, "BACKGROUND")
attrMeasure:Hide()


local attrLines = {}

local attrShown = {}

local function GetAttrLine(index)
	local line = attrLines[index]
	if not line then
		line = {}
		line.label = attrContent:CreateFontString(nil, "OVERLAY")
		line.label:SetPoint("TOPLEFT", attrContent, "TOPLEFT", ATTR_PAD, -(ATTR_PAD + (index - 1) * ATTR_LINE_H))
		line.label:SetJustifyH("LEFT")
		line.value = attrContent:CreateFontString(nil, "OVERLAY")
		line.value:SetPoint("TOPRIGHT", attrContent, "TOPRIGHT", -ATTR_PAD, -(ATTR_PAD + (index - 1) * ATTR_LINE_H))
		line.value:SetJustifyH("RIGHT")
		attrLines[index] = line
	end
	return line
end


local function SampleText(def, mode, showDr)
	local value = def.speed and "88.8" or (def.big and "8,888,888" or "88,888")
	local pct = def.speed and "888.8%" or "88.88%*"
	local text
	if mode == "value" then text = value
	elseif mode == "pct" then text = pct
	else text = value .. " (" .. pct .. ")" end
	if showDr and def.cr then text = text .. " " .. format(L.attrDrFmt, 8, "-88%") end
	return text
end

local function ApplyAttrPosition()
	local a = AttrDB()
	attrHud:ClearAllPoints()
	attrHud:SetPoint(a.point, UIParent, a.relPoint, a.x, a.y)
end

local function ApplyAttrLocked()
	local locked = AttrDB().locked
	attrContent:SetBackdropBorderColor(1, 1, 1, locked and 0 or 0.6)
	attrContent:EnableMouse(not locked)
end


local function ApplyAttrLook()
	local style = ActiveStyle()
	attrContent:SetScale(style.scale)
	attrContent:SetBackdropColor(0, 0, 0, style.bgAlpha)
	ApplyAttrLocked()
end

attrContent:RegisterForDrag("LeftButton")
attrContent:SetScript("OnDragStart", function()
	if AttrDB().locked then return end
	attrHud:StartMoving()
end)
attrContent:SetScript("OnDragStop", function()
	attrHud:StopMovingOrSizing()
	local point, _, relPoint, x, y = attrHud:GetPoint()
	if point then
		local a = AttrDB()
		a.point, a.relPoint, a.x, a.y = point, relPoint, x, y
	end
end)


local function DrSuffix(def)
	local trueRating, _, _, _, penalty, bracketIndex = GetTrueRating(def.cr)
	if not trueRating then return "" end
	local r, g, b = PenaltyColor(penalty)
	local penaltyText = penalty > 0 and format("-%d%%", math.floor(penalty * 100 + 0.5)) or "0%"
	return format(" |cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, format(L.attrDrFmt, bracketIndex, penaltyText))
end

local function ValueText(def, value)
	if value == nil then return "--" end
	if def.speed then return format("%.1f", value) end
	return BreakUpLargeNumbers(value)
end

local function PercentText(def, pct, partial)
	if pct == nil then return "--" end
	if def.speed then return SpeedText(pct, SPEED_PERCENT_1, true) end
	if partial then return format("%.2f%%*", pct) end
	return format("%.2f%%", pct)
end


local function UpdateAttrLine(line)
	local item = line.item
	local def, mode = item.def, item.mode
	local wantValue = mode ~= "pct" or (item.showDr and def.cr)
	local value = wantValue and def.value() or nil
	local pct, partial
	if mode ~= "value" then pct, partial = def.pct() end

	local secret = IsSecret(value) or IsSecret(pct)
	if not secret then
		if line.fresh and value == line.lastValue and pct == line.lastPct then return end
		line.lastValue, line.lastPct, line.fresh = value, pct, true
	else
		line.fresh = false
	end

	local text
	if mode == "value" then
		text = ValueText(def, value)
	elseif mode == "pct" then
		text = PercentText(def, pct, partial)
	else
		text = ValueText(def, value) .. " (" .. PercentText(def, pct, partial) .. ")"
	end
	if item.showDr and def.cr and not secret then
		text = text .. DrSuffix(def)
	end
	line.value:SetText(text)
end

local function UpdateAttrHud()
	for i = 1, #attrShown do
		UpdateAttrLine(attrLines[i])
	end
end



local function LayoutAttrHud()
	local style = ActiveStyle()
	wipe(attrShown)
	
	if IsAttrRunning() and SpecShown(activeSpecID) then
		for _, row in ipairs(style.rows) do
			local def = ATTR_DEFS[row.id]
			if def and row.on then
				local mode = def.modeSet[row.mode] and row.mode or def.modes[1]
				tinsert(attrShown, { def = def, mode = mode, showDr = style.showDr, r = row.r, g = row.g, b = row.b })
			end
		end
	end
	if #attrShown == 0 then
		attrHud:Hide()
		return
	end

	local flags = style.outline and "OUTLINE" or ""
	attrMeasure:SetFont(FONT_PATH, FONT_SIZE, flags)
	local labelWidth, valueWidth = 0, 0
	for i, item in ipairs(attrShown) do
		local line = GetAttrLine(i)
		line.item = item
		line.fresh = false
		line.label:SetFont(FONT_PATH, FONT_SIZE, flags)
		line.value:SetFont(FONT_PATH, FONT_SIZE, flags)
		line.label:SetTextColor(item.r, item.g, item.b)
		line.value:SetTextColor(item.r, item.g, item.b)
		line.label:SetText(item.def.name())
		line.value:SetText("")
		line.label:Show()
		line.value:Show()
		labelWidth = math.max(labelWidth, line.label:GetStringWidth())
		attrMeasure:SetText(SampleText(item.def, item.mode, item.showDr))
		valueWidth = math.max(valueWidth, attrMeasure:GetStringWidth())
	end
	for i = #attrShown + 1, #attrLines do
		attrLines[i].item = nil
		attrLines[i].label:Hide()
		attrLines[i].value:Hide()
	end
	attrMeasure:SetText("")

	local width = math.ceil(ATTR_PAD * 2 + labelWidth + ATTR_GAP + valueWidth)
	local height = ATTR_PAD * 2 + #attrShown * ATTR_LINE_H - 4
	attrHud:SetSize(width, height)
	attrContent:SetSize(width, height)
	ApplyAttrLook()
	UpdateAttrHud()
	attrHud:Show()
end


do
	local attrElapsed = 0
	attrHud:SetScript("OnUpdate", function(_, delta)
		attrElapsed = attrElapsed + delta
		if attrElapsed < 0.1 then return end
		attrElapsed = 0
		UpdateAttrHud()
	end)
end



function StatDiminishing_RefreshAttrHud()
	LayoutAttrHud()
end

function StatDiminishing_SetAttrOn(on)
	SetOpt("attrModule", on and true or false)
	StatDiminishing_RefreshAttrHud()
	if StatDiminishing_UpdateOptionsGating then StatDiminishing_UpdateOptionsGating() end
end


local OnSpecSwitched

do
	local attrEvents = CreateFrame("Frame")
	attrEvents:RegisterEvent("ADDON_LOADED")
	attrEvents:RegisterEvent("PLAYER_LOGIN")
	attrEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
	attrEvents:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
	
	attrEvents:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
	
	attrEvents:RegisterEvent("PLAYER_LEVEL_UP")
	attrEvents:SetScript("OnEvent", function(_, event, arg1)
		if event == "ADDON_LOADED" then
			
			if arg1 ~= ADDON_NAME then return end
			OnSavedLoaded()
		end
		
		if event == "ADDON_LOADED" or event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
			ApplyAttrPosition()
		end
		local before = activeSpecID
		UpdateActiveSpec()
		StatDiminishing_RefreshAttrHud()
		if before ~= activeSpecID and OnSpecSwitched then OnSpecSwitched() end
	end)
end











do
	local movers = {
		{ frame = hud, cover = content, title = L.sectionHud, save = SaveSpeedPosition },
		{ frame = attrHud, cover = attrContent, title = L.attrHudName, save = function(point, relPoint, x, y)
			local a = AttrDB()
			a.point, a.relPoint, a.x, a.y = point, relPoint, x, y
		end },
	}
	local editing = false
	local dialog
	
	local blizzardLook

	local function HasTemplate(name)
		return C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo(name) ~= nil
	end

	local function UseBlizzardLook()
		if blizzardLook == nil then
			local mixin = EditModeSystemSelectionMixin
			blizzardLook = HasTemplate("EditModeSystemSelectionTemplate") and type(mixin) == "table"
				and type(mixin.ShowHighlighted) == "function" and type(mixin.ShowSelected) == "function"
				and type(mixin.ShowEditInstructions) == "function"
		end
		return blizzardLook
	end

	
	local function EditModeShown()
		local manager = EditModeManagerFrame
		if not (manager and manager:IsShown()) then return false end
		if type(manager.IsEditModeActive) ~= "function" then return false end
		return manager:IsEditModeActive() and true or false
	end

	
	local function SetLook(sel, state)
		if sel.blizzard then
			if state == "selected" then sel:ShowSelected() else sel:ShowHighlighted() end
		else
			sel.fill:SetColorTexture(0.25, 0.6, 1, state == "selected" and 0.45 or 0.25)
		end
	end

	local OpenDialog

	local function StopDrag(sel)
		if not sel.moving then return end
		sel.moving = false
		local frame = sel.mover.frame
		frame:StopMovingOrSizing()
		local point, _, relPoint, x, y = frame:GetPoint()
		if point and type(x) == "number" and type(y) == "number" then
			sel.mover.save(point, relPoint, x, y)
		end
	end

	
	
	local function CreateSelection(mover)
		local sel
		if UseBlizzardLook() then
			sel = CreateFrame("Frame", nil, mover.frame, "EditModeSystemSelectionTemplate")
			sel.blizzard = true
			
			sel.system = { GetSystemName = function() return mover.title end }
		else
			sel = CreateFrame("Frame", nil, mover.frame)
			sel:SetFrameLevel(mover.frame:GetFrameLevel() + 20)
			sel:EnableMouse(true)
			sel:RegisterForDrag("LeftButton")
			sel.fill = sel:CreateTexture(nil, "OVERLAY")
			sel.fill:SetAllPoints(sel)
			local label = sel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
			label:SetPoint("CENTER", sel, "CENTER", 0, 0)
			label:SetText(mover.title)
		end
		sel.mover = mover
		sel:SetAllPoints(mover.cover)
		sel:SetScript("OnMouseDown", function(self, button)
			if button == "LeftButton" then self.dragged = false end
		end)
		sel:SetScript("OnDragStart", function(self)
			self.dragged = true
			self.moving = true
			mover.frame:StartMoving()
		end)
		sel:SetScript("OnDragStop", StopDrag)
		sel:SetScript("OnMouseUp", function(self, button)
			if button ~= "LeftButton" or self.dragged then return end
			if self:IsMouseOver() then OpenDialog(mover) end
		end)
		sel:SetScript("OnEnter", function(self)
			if self.blizzard then self:ShowEditInstructions(true) end
		end)
		sel:SetScript("OnLeave", function(self)
			if self.blizzard then self:ShowEditInstructions(false) end
		end)
		
		sel:SetScript("OnHide", function(self)
			StopDrag(self)
			if dialog and dialog.owner == mover then dialog:Hide() end
		end)
		mover.sel = sel
		return sel
	end

	local function CreateDialog()
		local blizzardBorder = HasTemplate("DialogBorderTranslucentTemplate")
		local d = CreateFrame("Frame", "StatDiminishingEditModeDialog", UIParent, not blizzardBorder and "BackdropTemplate" or nil)
		d:SetSize(240, 100)
		d:SetFrameStrata("DIALOG")
		d:SetClampedToScreen(true)
		d:EnableMouse(true)
		d:Hide()
		
		if blizzardBorder then
			local border = CreateFrame("Frame", nil, d, "DialogBorderTranslucentTemplate")
			border:SetAllPoints(d)
		else
			d:SetBackdrop({
				bgFile = "Interface\\Buttons\\WHITE8X8",
				edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
				edgeSize = 24,
				insets = { left = 6, right = 6, top = 6, bottom = 6 },
			})
			d:SetBackdropColor(0, 0, 0, 0.8)
		end
		d.title = d:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
		d.title:SetPoint("TOP", d, "TOP", 0, -15)
		local close = CreateFrame("Button", nil, d, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, 0)
		local open = CreateFrame("Button", nil, d, "UIPanelButtonTemplate")
		open:SetText(L.openConfig)
		open:SetSize(math.max(140, (open:GetTextWidth() or 0) + 32), 24)
		open:SetPoint("BOTTOM", d, "BOTTOM", 0, 20)
		open:SetScript("OnClick", function()
			d:Hide()
			if StatDiminishing_OpenConfig then StatDiminishing_OpenConfig() end
		end)
		d.open = open
		
		d:SetScript("OnShow", function(self) self:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
		d:SetScript("OnHide", function(self)
			self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
			local owner = self.owner
			self.owner = nil
			if editing and owner and owner.sel then SetLook(owner.sel, "idle") end
		end)
		d:SetScript("OnEvent", function(self)
			if self:IsMouseOver() then return end
			local owner = self.owner
			if owner and owner.sel and owner.sel:IsMouseOver() then return end
			self:Hide()
		end)
		return d
	end

	OpenDialog = function(mover)
		if not editing then return end
		dialog = dialog or CreateDialog()
		if dialog:IsShown() then dialog:Hide() end
		dialog.owner = mover
		dialog.title:SetText(mover.title)
		for _, other in ipairs(movers) do
			if other.sel then SetLook(other.sel, other == mover and "selected" or "idle") end
		end
		
		local sel = mover.sel
		local x = sel:GetCenter()
		local width = UIParent:GetWidth()
		dialog:ClearAllPoints()
		if type(x) == "number" and type(width) == "number" and x > width / 2 then
			dialog:SetPoint("RIGHT", sel, "LEFT", -8, 0)
		else
			dialog:SetPoint("LEFT", sel, "RIGHT", 8, 0)
		end
		dialog:Show()
	end

	local function Sync()
		local on = EditModeShown()
		if on == editing then return end
		editing = on
		for _, mover in ipairs(movers) do
			if on then
				local sel = mover.sel or CreateSelection(mover)
				SetLook(sel, "idle")
				sel:Show()
			elseif mover.sel then
				mover.sel:Hide()
			end
		end
		if not on and dialog then dialog:Hide() end
	end

	
	
	local hooked = false
	local function OnEditModeNotice()
		if not hooked and EditModeManagerFrame then
			hooked = true
			EditModeManagerFrame:HookScript("OnShow", Sync)
			EditModeManagerFrame:HookScript("OnHide", Sync)
		end
		Sync()
	end

	if EventRegistry and EventRegistry.RegisterCallback then
		EventRegistry:RegisterCallback("EditMode.Enter", OnEditModeNotice, movers)
		EventRegistry:RegisterCallback("EditMode.Exit", OnEditModeNotice, movers)
	end
end







local frame = CreateFrame("Frame", "StatDiminishingOptionsFrame", UIParent, "BackdropTemplate")

frame:SetSize(860, 724)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetToplevel(true)
frame:SetClampedToScreen(true)

frame:SetMovable(true)
frame:EnableMouse(true)

frame:SetBackdrop({
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
	edgeSize = 32,
	insets = { left = 11, right = 11, top = 12, bottom = 11 },
})
frame:SetBackdropColor(0.1, 0.1, 0.1, 1)

do
	local borderFill = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
	borderFill:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -6)
	borderFill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 6)
	borderFill:SetColorTexture(0.1, 0.1, 0.1, 1)
end
frame:Hide()
tinsert(UISpecialFrames, "StatDiminishingOptionsFrame")

do
	local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOP", 0, -16)
	title:SetText(L.title)

	
	
	local titleBar = CreateFrame("Frame", nil, frame)
	titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -6)
	titleBar:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -40, -46)
	titleBar:EnableMouse(true)
	titleBar:RegisterForDrag("LeftButton")
	titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
	titleBar:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -6, -6)
	close:SetFrameLevel(titleBar:GetFrameLevel() + 2)

	
	local function Divider()
		local texture = frame:CreateTexture(nil, "ARTWORK")
		texture:SetColorTexture(1, 1, 1, 0.12)
		return texture
	end
	local divider = Divider()
	divider:SetWidth(1)
	divider:SetPoint("TOP", frame, "TOPLEFT", 432, -46)
	divider:SetPoint("BOTTOM", frame, "BOTTOMLEFT", 432, 50)
	local titleLine = Divider()
	titleLine:SetHeight(1)
	titleLine:SetPoint("TOPLEFT", frame, "TOPLEFT", 26, -46)
	titleLine:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -46)
end

local refreshers = {}
local gated = {}

local columns = { left = { x = 26 }, right = { x = 460 } }
local column = columns.left



local function Gate(level, row, interactive)
	tinsert(gated, { level = level, row = row, widget = interactive })
end

local function UpdateGated()
	local moduleOn = StatDiminishing_IsSpeedRunning()
	local hudOn = moduleOn and StatDiminishing_GetSpeedOpt("show") and true or false
	local attrOn = IsAttrRunning()
	for _, item in ipairs(gated) do
		local on
		if item.level == "attr" then
			on = attrOn
		else
			on = (item.level == 2) and hudOn or moduleOn
		end
		if item.row then item.row:SetAlpha(on and 1 or 0.4) end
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
	if column.last then
		row:SetPoint("TOPLEFT", column.last, "BOTTOMLEFT", 0, -(gap or 6))
	else
		row:SetPoint("TOPLEFT", frame, "TOPLEFT", column.x, -50)
	end
	column.last = row
	return row
end

local function Section(text, level)
	local row = NextRow(12)
	Gate(level or 1, row)
	local fontString = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	fontString:SetPoint("LEFT", row, "LEFT", 2, 0)
	fontString:SetTextColor(1, 0.82, 0)
	fontString:SetText(text)
	return row
end

local function SetupCheckTextures(check)
	check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
end


local function MakeCheck(text, getter, setter, level, maxHit)
	local row = NextRow()
	local check = CreateFrame("CheckButton", nil, row)
	if level then Gate(level, row, check) end
	check:SetSize(24, 24)
	check:SetPoint("LEFT", row, "LEFT", 0, 0)
	SetupCheckTextures(check)
	local label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("LEFT", check, "RIGHT", 4, 0)
	check:SetFontString(label)
	check:SetText(text)
	if maxHit then
		check:SetHitRectInsets(0, -math.min(label:GetStringWidth() + 4, maxHit), 0, 0)
	else
		check:SetHitRectInsets(0, -300, 0, 0)
	end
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



local function OpenColorPicker(oldR, oldG, oldB, apply)
	if not (ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow) then return end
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
			apply(ColorPickerFrame:GetColorRGB())
		end,
		cancelFunc = function()
			apply(oldR, oldG, oldB)
		end,
	})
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
		local oldR, oldG, oldB = StatDiminishing_GetSpeedOpt(keyR), StatDiminishing_GetSpeedOpt(keyG), StatDiminishing_GetSpeedOpt(keyB)
		OpenColorPicker(oldR, oldG, oldB, function(r, g, b)
			StatDiminishing_SetSpeedOpt(keyR, r)
			StatDiminishing_SetSpeedOpt(keyG, g)
			StatDiminishing_SetSpeedOpt(keyB, b)
			UpdateSwatch()
			ApplyColor()
		end)
	end)
	tinsert(refreshers, UpdateSwatch)
end

MakeCheck(L.speedOn, function()
	return StatDiminishing_IsSpeedOn()
end, function(value)
	StatDiminishing_SetSpeedOn(value)
	UpdateGated()
end)

Section(L.sectionPane)
MakeCheck(L.paneSpeed, function()
	return StatDiminishing_ShouldShowPaneSpeed()
end, function(value)
	StatDiminishing_SetPaneSpeed(value)
end, 1)

Section(L.sectionHud)
MakeCheck(L.hudShow, function()
	return StatDiminishing_GetSpeedOpt("show")
end, function(value)
	StatDiminishing_SetSpeedOpt("show", value)
	RedrawSpeedHud()
	UpdateGated()
end, 1)
MakeCheck(L.hudMove, function()
	return StatDiminishing_GetSpeedOpt("move")
end, function(value)
	StatDiminishing_SetSpeedOpt("move", value)
	RedrawSpeedHud()
end, 2)
MakeCheck(L.hudGlide, function()
	return StatDiminishing_GetSpeedOpt("glide")
end, function(value)
	StatDiminishing_SetSpeedOpt("glide", value)
	RedrawSpeedHud()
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
	RedrawSpeedHud()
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




column = columns.right



local editSpecID
local function EditStyle()
	return StyleFor(editSpecID)
end


local function RefreshPanel()
	for _, refresh in ipairs(refreshers) do
		refresh()
	end
	UpdateGated()
end


MakeCheck(L.attrOn, IsAttrOn, function(value)
	StatDiminishing_SetAttrOn(value)
	UpdateGated()
end, nil, 120)

MakeCheck(L.attrShowDr, function()
	return EditStyle().showDr
end, function(value)
	EditStyle().showDr = value
	StatDiminishing_RefreshAttrHud()
end, "attr", 120)






do
	local SPEC_BLOCK_W, SPEC_TITLE_H, SPEC_BTN_H, SPEC_BTN_GAP = 222, 18, 22, 2
	local specBlock = CreateFrame("Frame", nil, frame)
	specBlock:SetPoint("TOPLEFT", frame, "TOPLEFT", 612, -48)
	specBlock:SetSize(SPEC_BLOCK_W, SPEC_TITLE_H + 3 * (SPEC_BTN_H + SPEC_BTN_GAP) + 26)
	Gate("attr", specBlock)

	do
		local specTitle = specBlock:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		specTitle:SetPoint("TOPLEFT", specBlock, "TOPLEFT", 2, -2)
		specTitle:SetTextColor(1, 0.82, 0)
		specTitle:SetText(L.specTitle)
	end

	local function HideTooltip()
		GameTooltip:Hide()
	end

	local specButtons = {}
	for i = 1, 4 do
		local button = CreateFrame("Button", nil, specBlock)
		button:SetHeight(SPEC_BTN_H)
		button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
		local selected = button:CreateTexture(nil, "BACKGROUND")
		selected:SetAllPoints(true)
		selected:SetColorTexture(1, 0.82, 0, 0.22)
		selected:Hide()
		button.selected = selected

		local icon = button:CreateTexture(nil, "ARTWORK")
		icon:SetSize(18, 18)
		icon:SetPoint("LEFT", button, "LEFT", 2, 0)
		button.icon = icon

		local check = CreateFrame("CheckButton", nil, button)
		check:SetSize(22, 22)
		check:SetPoint("RIGHT", button, "RIGHT", 0, 0)
		SetupCheckTextures(check)
		button.check = check

		local name = button:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		name:SetPoint("LEFT", icon, "RIGHT", 4, 0)
		name:SetPoint("RIGHT", check, "LEFT", -2, 0)
		name:SetJustifyH("LEFT")
		name:SetWordWrap(false)
		button.name = name

		
		button:SetScript("OnClick", function(self)
			if not self.specID then return end
			editSpecID = self.specID
			RefreshPanel()
		end)
		button:SetScript("OnEnter", function(self)
			if not self.specID then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self.name:GetText() or "")
			if self.specID == activeSpecID then GameTooltip:AddLine(L.specActive, 0.25, 1, 0.25) end
			if IsPerSpec() then
				GameTooltip:AddLine(L.specEditTip, 1, 1, 1, true)
			else
				GameTooltip:AddLine(L.specSharedTip, 1, 1, 1, true)
			end
			GameTooltip:Show()
		end)
		button:SetScript("OnLeave", HideTooltip)

		check:SetScript("OnClick", function(self)
			if not button.specID then return end
			SpecEntry(button.specID).show = self:GetChecked() and true or false
			StatDiminishing_RefreshAttrHud()
		end)
		check:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L.specShowTip, 1, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		check:SetScript("OnLeave", HideTooltip)

		Gate("attr", nil, button)
		Gate("attr", nil, check)
		specButtons[i] = button
	end

	local specUnify = CreateFrame("CheckButton", nil, specBlock)
	specUnify:SetSize(24, 24)
	SetupCheckTextures(specUnify)
	do
		local label = specUnify:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		label:SetPoint("LEFT", specUnify, "RIGHT", 4, 0)
		specUnify:SetFontString(label)
		specUnify:SetText(L.specShared)
		specUnify:SetHitRectInsets(0, -math.min(label:GetStringWidth() + 4, SPEC_BLOCK_W - 24), 0, 0)
	end
	specUnify:SetScript("OnClick", function(self)
		SetSpecMode(self:GetChecked() and "shared" or "perSpec")
		StatDiminishing_RefreshAttrHud()
		RefreshPanel()
	end)
	Gate("attr", nil, specUnify)

	
	local function RefreshSpecBlock()
		local count = math.min(SpecCount(), #specButtons)
		local grid = count == 4
		local width = grid and (SPEC_BLOCK_W - 4) / 2 or SPEC_BLOCK_W
		local perSpec = IsPerSpec()
		local lines = 0
		for i, button in ipairs(specButtons) do
			local specID, name, icon
			if i <= count then specID, name, icon = SpecInfo(i) end
			button.specID = specID
			if specID then
				local col, line = 0, i - 1
				if grid then col, line = (i - 1) % 2, floor((i - 1) / 2) end
				lines = math.max(lines, line + 1)
				button:ClearAllPoints()
				button:SetPoint("TOPLEFT", specBlock, "TOPLEFT", col * (width + 4), -(SPEC_TITLE_H + line * (SPEC_BTN_H + SPEC_BTN_GAP)))
				button:SetWidth(width)
				button.icon:SetTexture(icon)
				button.name:SetText(name or "")
				if specID == activeSpecID then
					button.name:SetTextColor(0.25, 1, 0.25)
				else
					button.name:SetTextColor(1, 1, 1)
				end
				button.selected:SetShown(perSpec and specID == editSpecID)
				button.check:SetChecked(SpecShown(specID))
				button:Show()
			else
				button:Hide()
			end
		end
		specUnify:ClearAllPoints()
		specUnify:SetPoint("TOPLEFT", specBlock, "TOPLEFT", 0, -(SPEC_TITLE_H + lines * (SPEC_BTN_H + SPEC_BTN_GAP) + 2))
		specUnify:SetChecked(not perSpec)
	end
	tinsert(refreshers, RefreshSpecBlock)

	
	OnSpecSwitched = function()
		if not frame:IsShown() then return end
		editSpecID = activeSpecID
		RefreshPanel()
	end
end


do
	local spacer = NextRow()
	spacer:SetHeight(54)
end


local ATTR_ROW_H, ATTR_ROWS_VISIBLE = 24, 9
local attrListWidgets = {}
local RefreshAttrList





do
	local row = Section(L.sectionAttrList, "attr")

	local function PickOwned()
		local owned = {}
		for id, def in pairs(ATTR_DEFS) do
			if not def.noPick then
				local value
				if def.pick == "tankPct" and activeRole ~= "TANK" then
					value = 0
				elseif def.pick then
					value = def.pct()
				else
					value = def.value()
				end
				if IsSecret(value) or type(value) ~= "number" then
					print(L.attrPickBusy)
					return
				end
				owned[id] = value > 0
			end
		end
		for _, entry in ipairs(EditStyle().rows) do
			local on = owned[entry.id]
			if on ~= nil then entry.on = on end
		end
		RefreshAttrList()
		StatDiminishing_RefreshAttrHud()
	end

	local pick = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
	pick:SetText(L.attrPickOwned)
	pick:SetSize(math.max(110, (pick:GetTextWidth() or 0) + 24), 22)
	
	pick:SetPoint("RIGHT", row, "LEFT", 370, 0)
	pick:SetScript("OnClick", PickOwned)
	Gate("attr", nil, pick)
end


local function KnownRowSlots()
	local slots = {}
	for i, row in ipairs(EditStyle().rows) do
		if ATTR_DEFS[row.id] then tinsert(slots, i) end
	end
	return slots
end

local function MoveAttrRow(entry, delta)
	local rows = EditStyle().rows
	local slots = KnownRowSlots()
	for k, i in ipairs(slots) do
		if rows[i] == entry then
			local j = slots[k + delta]
			if j then rows[i], rows[j] = rows[j], rows[i] end
			break
		end
	end
	RefreshAttrList()
	StatDiminishing_RefreshAttrHud()
end

do
	local MODE_TEXT = { value = L.modeValue, pct = L.modePct, both = L.modeBoth }

	local holder = NextRow()
	holder:SetSize(370, ATTR_ROW_H * ATTR_ROWS_VISIBLE)
	Gate("attr", holder)

	local scroll = CreateFrame("ScrollFrame", "StatDiminishingAttrListScroll", holder, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
	scroll:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -24, 0)
	local child = CreateFrame("Frame", nil, scroll)
	child:SetSize(346, ATTR_ROW_H * #DEFAULTS.attrHud.rows)
	scroll:SetScrollChild(child)

	
	
	
	
	
	
	local drag = {}
	local BeginRowDrag
	local dragOwner = CreateFrame("Frame", nil, holder)

	local ghost = CreateFrame("Frame", nil, frame)
	ghost:SetSize(346, ATTR_ROW_H)
	ghost:SetFrameStrata("TOOLTIP")
	ghost:EnableMouse(false)
	ghost:SetAlpha(0.6)
	ghost:Hide()
	local ghostBg = ghost:CreateTexture(nil, "BACKGROUND")
	ghostBg:SetAllPoints(ghost)
	ghostBg:SetColorTexture(0.2, 0.2, 0.2, 0.9)
	
	local ghostSwatch = ghost:CreateTexture(nil, "ARTWORK")
	ghostSwatch:SetSize(14, 14)
	ghostSwatch:SetPoint("LEFT", ghost, "LEFT", 26, 0)
	local ghostName = ghost:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	ghostName:SetPoint("LEFT", ghostSwatch, "RIGHT", 8, 0)
	ghostName:SetWidth(104)
	ghostName:SetJustifyH("LEFT")
	ghostName:SetWordWrap(false)

	
	local gapLine = CreateFrame("Frame", nil, child)
	gapLine:SetSize(346, 2)
	gapLine:SetFrameLevel(child:GetFrameLevel() + 20)
	gapLine:EnableMouse(false)
	gapLine:Hide()
	local gapTexture = gapLine:CreateTexture(nil, "OVERLAY")
	gapTexture:SetAllPoints(gapLine)
	gapTexture:SetColorTexture(0.2, 0.6, 1, 1)

	
	local function CursorInList(x, y)
		local left, right, top, bottom = holder:GetLeft(), holder:GetRight(), holder:GetTop(), holder:GetBottom()
		return left and x >= left and x <= right and y <= top and y >= bottom
	end

	
	
	
	local function CursorInListSpace()
		local x, y = GetCursorPosition()
		local scale = child:GetEffectiveScale()
		if type(scale) ~= "number" or scale <= 0 then scale = 1 end
		return x / scale, y / scale
	end

	local function DragUpdate()
		local x, y = CursorInListSpace()
		ghost:ClearAllPoints()
		ghost:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x - drag.dx, y - drag.dy)
		
		local gap
		local top = child:GetTop()
		if top and CursorInList(x, y) then
			gap = math.floor((top - y) / ATTR_ROW_H + 0.5)
			if gap < 0 then gap = 0 elseif gap > drag.count then gap = drag.count end
		end
		if gap ~= drag.gap then
			drag.gap = gap
			if gap then
				gapLine:ClearAllPoints()
				gapLine:SetPoint("TOPLEFT", child, "TOPLEFT", 0, math.min(0, 1 - gap * ATTR_ROW_H))
				gapLine:Show()
			else
				gapLine:Hide()
			end
		end
	end

	
	local function EndRowDrag(commit)
		if not drag.entry then return end
		
		if commit then DragUpdate() end
		local entry, gap, style = drag.entry, drag.gap, drag.style
		drag.entry, drag.gap, drag.style, drag.owner = nil, nil, nil, nil
		dragOwner:SetScript("OnUpdate", nil)
		ghost:Hide()
		gapLine:Hide()
		local moved
		if commit and gap and style == EditStyle() and IsAttrRunning() then
			local rows = style.rows
			local slots = KnownRowSlots()
			local known, from = {}, nil
			for k, i in ipairs(slots) do
				known[k] = rows[i]
				if rows[i] == entry then from = k end
			end
			
			if from and gap + 1 ~= from then
				tremove(known, from)
				tinsert(known, gap + 1, entry)
				for k, i in ipairs(slots) do rows[i] = known[k] end
				moved = true
			end
		end
		RefreshAttrList()
		if moved then StatDiminishing_RefreshAttrHud() end
	end

	BeginRowDrag = function(widget)
		local entry = widget.entry
		if drag.entry or not entry or not IsAttrRunning() then return end
		local row = widget.row
		
		if row.InterceptStartDrag and not row:InterceptStartDrag(dragOwner) then return end
		local x, y = CursorInListSpace()
		drag.dx = x - (row:GetLeft() or 0)
		drag.dy = y - (row:GetTop() or 0)
		drag.entry, drag.style, drag.gap = entry, EditStyle(), nil
		drag.count = #KnownRowSlots() - 1
		drag.owner = not row.InterceptStartDrag and row or nil
		ghostSwatch:SetColorTexture(entry.r, entry.g, entry.b, 1)
		ghostName:SetText(widget.name:GetText())
		ghost:Show()
		RefreshAttrList()
		DragUpdate()
		dragOwner:SetScript("OnUpdate", function()
			
			if not IsMouseButtonDown("LeftButton") then
				EndRowDrag(true)
			else
				DragUpdate()
			end
		end)
	end
	dragOwner:SetScript("OnDragStop", function() EndRowDrag(true) end)
	frame:HookScript("OnHide", function() EndRowDrag(false) end)

	for index = 1, #DEFAULTS.attrHud.rows do
		local widget = {}
		local row = CreateFrame("Frame", nil, child)
		row:SetSize(346, ATTR_ROW_H)
		row:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -(index - 1) * ATTR_ROW_H)
		widget.row = row
		
		row:EnableMouse(true)
		row:RegisterForDrag("LeftButton")
		row:SetScript("OnDragStart", function() BeginRowDrag(widget) end)
		row:SetScript("OnDragStop", function() EndRowDrag(true) end)

		local check = CreateFrame("CheckButton", nil, row)
		widget.check = check
		check:SetSize(22, 22)
		check:SetPoint("LEFT", row, "LEFT", 0, 0)
		SetupCheckTextures(check)
		check:SetScript("OnClick", function(self)
			if not widget.entry then return end
			widget.entry.on = self:GetChecked() and true or false
			StatDiminishing_RefreshAttrHud()
		end)
		Gate("attr", nil, check)

		local swatch = CreateFrame("Button", nil, row)
		swatch:SetSize(14, 14)
		swatch:SetPoint("LEFT", check, "RIGHT", 4, 0)
		swatch:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
		local swatchTexture = swatch:CreateTexture(nil, "ARTWORK")
		swatchTexture:SetAllPoints(true)
		widget.swatchTexture = swatchTexture
		swatch:SetScript("OnClick", function()
			local entry = widget.entry
			if not entry then return end
			OpenColorPicker(entry.r, entry.g, entry.b, function(r, g, b)
				entry.r, entry.g, entry.b = r, g, b
				swatchTexture:SetColorTexture(r, g, b, 1)
				StatDiminishing_RefreshAttrHud()
			end)
		end)
		Gate("attr", nil, swatch)

		local name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		name:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
		name:SetWidth(104)
		name:SetJustifyH("LEFT")
		name:SetWordWrap(false)
		widget.name = name

		
		local fixedMode = row:CreateFontString(nil, "ARTWORK", "GameFontDisable")
		fixedMode:SetPoint("LEFT", row, "LEFT", 168, 0)
		fixedMode:SetText(L.modeValue)
		widget.fixedMode = fixedMode

		local dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
		dropdown:SetWidth(100)
		dropdown:SetPoint("LEFT", row, "LEFT", 160, 0)
		dropdown:SetupMenu(function(_, rootDescription)
			local entry = widget.entry
			local def = entry and ATTR_DEFS[entry.id]
			if not def then return end
			local function IsSelected(mode) return widget.entry and widget.entry.mode == mode end
			local function SetSelected(mode)
				if not widget.entry then return end
				widget.entry.mode = mode
				StatDiminishing_RefreshAttrHud()
			end
			for _, mode in ipairs(def.modes) do
				rootDescription:CreateRadio(MODE_TEXT[mode], IsSelected, SetSelected, mode)
			end
		end)
		widget.dropdown = dropdown
		Gate("attr", nil, dropdown)

		local function Arrow(direction, anchorX)
			local button = CreateFrame("Button", nil, row)
			button:SetSize(20, 20)
			button:SetPoint("LEFT", row, "LEFT", anchorX, 0)
			local base = "Interface\\Buttons\\UI-ScrollBar-Scroll" .. direction .. "Button-"
			button:SetNormalTexture(base .. "Up")
			button:SetPushedTexture(base .. "Down")
			button:SetDisabledTexture(base .. "Disabled")
			button:SetHighlightTexture(base .. "Highlight", "ADD")
			
			
			
			for _, texture in ipairs({ button:GetNormalTexture(), button:GetPushedTexture(),
				button:GetDisabledTexture(), button:GetHighlightTexture() }) do
				texture:SetTexCoord(0.20, 0.80, 0.25, 0.75)
				texture:ClearAllPoints()
				texture:SetSize(20, 18)
				texture:SetPoint("CENTER", button, "CENTER", 0, 0)
			end
			return button
		end
		widget.up = Arrow("Up", 270)
		widget.down = Arrow("Down", 292)
		widget.up:SetScript("OnClick", function() if widget.entry then MoveAttrRow(widget.entry, -1) end end)
		widget.down:SetScript("OnClick", function() if widget.entry then MoveAttrRow(widget.entry, 1) end end)

		attrListWidgets[index] = widget
	end

	
	RefreshAttrList = function()
		local rows = EditStyle().rows
		local slots = KnownRowSlots()
		child:SetHeight(math.max(1, #slots) * ATTR_ROW_H)
		local skip = drag.entry
		local count, shift = #slots, 0
		for _, i in ipairs(slots) do
			if rows[i] == skip then count = count - 1 end
		end
		for index, widget in ipairs(attrListWidgets) do
			local slot = slots[index + shift]
			if slot and rows[slot] == skip then
				shift = shift + 1
				slot = slots[index + shift]
			end
			local entry = slot and rows[slot]
			widget.entry = entry
			if not entry and widget.row == drag.owner then
				
				widget.row:SetAlpha(0)
			elseif entry then
				widget.row:SetAlpha(1)
				local def = ATTR_DEFS[entry.id]
				widget.row:Show()
				widget.check:SetChecked(entry.on)
				widget.swatchTexture:SetColorTexture(entry.r, entry.g, entry.b, 1)
				widget.name:SetText(entry.id == "primary" and L.attrPrimary or def.name())
				local single = #def.modes == 1
				widget.fixedMode:SetShown(single)
				widget.dropdown:SetShown(not single)
				if not single then widget.dropdown:GenerateMenu() end
				widget.up:SetEnabled(index > 1)
				widget.down:SetEnabled(index < count)
			else
				widget.row:Hide()
			end
		end
	end
	tinsert(refreshers, RefreshAttrList)
end

do
	local row = NextRow(8)
	Gate("attr", row)
	local function SmallButton(text, x, onClick)
		local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
		button:SetSize(104, 22)
		button:SetPoint("LEFT", row, "LEFT", x, 0)
		button:SetText(text)
		button:SetScript("OnClick", onClick)
		Gate("attr", nil, button)
		return button
	end
	local function SetAll(on)
		for _, entry in ipairs(EditStyle().rows) do
			if ATTR_DEFS[entry.id] then entry.on = on end
		end
		RefreshAttrList()
		StatDiminishing_RefreshAttrHud()
	end
	SmallButton(L.attrAllOn, 0, function() SetAll(true) end)
	SmallButton(L.attrAllOff, 110, function() SetAll(false) end)
	
	local armed = 0
	local reset
	reset = SmallButton(L.attrReset, 220, function()
		if reset.armed then
			reset.armed = nil
			reset:SetText(L.attrReset)
			EditStyle().rows = CopyTable(DEFAULTS.attrHud.rows)
			RefreshAttrList()
			StatDiminishing_RefreshAttrHud()
			return
		end
		armed = armed + 1
		local token = armed
		reset.armed = true
		reset:SetText(L.attrResetConfirm)
		C_Timer.After(3, function()
			if reset.armed and armed == token then
				reset.armed = nil
				reset:SetText(L.attrReset)
			end
		end)
	end)
end










do
	local function ClassColorRGB()
		local _, classFile = UnitClass("player")
		local color
		if classFile then
			color = CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[classFile]
			if not color and C_ClassColor and C_ClassColor.GetClassColor then color = C_ClassColor.GetClassColor(classFile) end
			if not color then color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile] end
		end
		local r, g, b = color and color.r, color and color.g, color and color.b
		
		if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return 1, 1, 1 end
		return r, g, b
	end

	
	local function PaintRows(rows, r, g, b)
		if type(rows) ~= "table" then return end
		for _, row in ipairs(rows) do
			if type(row) == "table" then row.r, row.g, row.b = r, g, b end
		end
	end

	local function PaintColor(r, g, b)
		if IsPerSpec() then
			
			PaintRows(EditStyle().rows, r, g, b)
		else
			
			PaintRows(AttrDB().rows, r, g, b)
			local specs = DB().specs
			if type(specs) == "table" then
				for _, entry in pairs(specs) do
					if type(entry) == "table" and type(entry.attrHud) == "table" then
						PaintRows(entry.attrHud.rows, r, g, b)
					end
				end
			end
		end

		
		RefreshAttrList()
		StatDiminishing_RefreshAttrHud()
	end

	local row = NextRow()
	
	Gate("attr", row)
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("LEFT", row, "LEFT", 4, 0)
	label:SetText(L.attrFontColor)

	
	local function ColorButton(text, tip, apply, previous, gap)
		local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
		button:SetText(text)
		button:SetSize(math.max(92, (button:GetTextWidth() or 0) + 24), 22)
		button:SetPoint("LEFT", previous, "RIGHT", gap, 0)
		button:SetScript("OnClick", apply)
		button:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(text, 1, 1, 1, 1, true)
			GameTooltip:AddLine(tip, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		button:SetScript("OnLeave", function() GameTooltip:Hide() end)
		Gate("attr", nil, button)
		return button
	end

	local classButton = ColorButton(L.attrColorClass, L.tipColorClass, function()
		PaintColor(ClassColorRGB())
	end, label, 16)

	local whiteButton = ColorButton(L.attrColorWhite, L.tipColorWhite, function()
		PaintColor(1, 1, 1)
	end, classButton, 8)

	
	local width = math.max(classButton:GetWidth() or 0, whiteButton:GetWidth() or 0)
	classButton:SetWidth(width)
	whiteButton:SetWidth(width)
end

Section(L.sectionAttrLook, "attr")

MakeSlider(L.hudScale, 0.5, 2, 2, function()
	return EditStyle().scale
end, function(value)
	EditStyle().scale = value
	ApplyAttrLook()
end, function(value)
	return format("%d%%", value * 100)
end, "attr")
MakeSlider(L.attrBgAlpha, 0, 1, 2, function()
	return EditStyle().bgAlpha
end, function(value)
	EditStyle().bgAlpha = value
	ApplyAttrLook()
end, function(value)
	return format("%d%%", value * 100)
end, "attr")
MakeCheck(L.hudOutline, function()
	return EditStyle().outline
end, function(value)
	EditStyle().outline = value
	StatDiminishing_RefreshAttrHud()
end, "attr")
MakeCheck(L.hudLocked, function()
	return AttrDB().locked
end, function(value)
	AttrDB().locked = value
	ApplyAttrLocked()
end, "attr")
do
	local row = NextRow()
	local reset = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
	Gate("attr", row, reset)
	reset:SetSize(110, 22)
	reset:SetPoint("LEFT", row, "LEFT", 4, 0)
	reset:SetText(L.hudReset)
	reset:SetScript("OnClick", function()
		local a, default = AttrDB(), DEFAULTS.attrHud
		a.point, a.relPoint, a.x, a.y = default.point, default.relPoint, default.x, default.y
		ApplyAttrPosition()
	end)
end

do
	
	local function FitToScreen()
		local screen = UIParent:GetHeight()
		if type(screen) ~= "number" or screen <= 0 then return end
		frame:SetScale(math.min(1, screen / frame:GetHeight()))
	end

	function StatDiminishing_OpenConfig()
		editSpecID = activeSpecID
		RefreshPanel()
		FitToScreen()
		frame:Show()
		
		frame:Raise()
	end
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
