local AddonName, Private = ...

local _G = _G
local type, tostring, tonumber, pcall = type, tostring, tonumber, pcall
local pairs, ipairs = pairs, ipairs
local tinsert, tremove, tconcat, twipe = table.insert, table.remove, table.concat, table.wipe
local format, sub = string.format, string.sub
local GetTime, time, date = GetTime, time, date
local max = math.max
local print = print
local Settings = Settings
local IsSecretValue = issecretvalue
local PlayerName = (UnitNameUnmodified and UnitNameUnmodified("player")) or (UnitName and UnitName("player")) or "player"

if IsSecretValue then
	local ok, secret = pcall(IsSecretValue, PlayerName)

	if ok and secret then
		PlayerName = "player"
	end
end

local TAG = "|TInterface/AddOns/!!!163UI!!!/Textures/UI2-logo-small:20|t|cff19CCF9[老农整合包]:|r "
local SECRET_TEXT = "[受保护的错误信息（已被暴雪隐藏）]"
local MAX_ERRORS = 500
local ERROR_RATE = 10
local LIST_ENTRIES = 8
local DEFAULT_SOUND = "sound\\doodad\\belltolltribal.ogg"
local ADDON_ACTION_TEXT = {
	ADDON_ACTION_FORBIDDEN = "试图调用受保护接口",
	ADDON_ACTION_BLOCKED   = "调用接口导致界面行为失效",
	MACRO_ACTION_FORBIDDEN = "试图调用受保护接口",
	MACRO_ACTION_BLOCKED   = "调用接口导致界面行为失效",
}

--==================== 存档 ====================

local Defaults = {
	Messages = false,
	PlaySound = false,
	Taint = false,
	SaveToVariable = false,
	Sound = DEFAULT_SOUND,
	minimapPos = 322.5,
	DBVersion = 3,
}

local function EnsureDB()
	local cfg = _G.BaudErrorFrameConfig

	if type(cfg) ~= "table" then
		cfg = {}
		_G.BaudErrorFrameConfig = cfg
	end

	for key, value in pairs(Defaults) do
		if cfg[key] == nil then
			cfg[key] = value
		end
	end

	if type(cfg.Sound) ~= "string" or cfg.Sound == "" then
		cfg.Sound = DEFAULT_SOUND
	end

	return cfg
end

local DB = EnsureDB()
local Errors, ByMessage = {}, {}
local Session = 1
local Selected = 1
local Unread = 0
local Paused = false

--==================== 基础工具 ====================

local function IsSecret(value)
	if not IsSecretValue or value == nil then
		return false
	end

	local ok, result = pcall(IsSecretValue, value)

	return ok and result == true
end

local function ToText(value)
	if value == nil then
		return ""
	end

	if IsSecret(value) then
		return SECRET_TEXT
	end

	if type(value) == "string" then
		return value
	end

	local ok, text = pcall(tostring, value)

	if ok and type(text) == "string" then
		return text
	end

	return ""
end

local secureCall = securecallfunction or securecall

local function SafeSetText(editBox, text)
	if not editBox then
		return
	end

	text = ToText(text)
	local method = editBox.SetText

	if not method then
		return
	end

	local ok

	if secureCall then
		ok = pcall(secureCall, method, editBox, text)
	else
		ok = pcall(method, editBox, text)
	end

	if not ok then
		pcall(method, editBox, "")
	end
end

local ClearFocus = CreateFrame("EditBox")
ClearFocus:SetAutoFocus(false)
ClearFocus:SetScript("OnEditFocusGained", function(self)
	self:ClearFocus()
end)

-- 安全移除输入焦点：优先用自建的空 EditBox，其次兼容暴雪/第三方提供的清理方式
local function DropFocus()
	local clear = ClearFocus

	if clear and type(clear.SetFocus) == "function" then
		pcall(clear.SetFocus, clear)
		return
	end

	local focused = _G.GetCurrentKeyBoardFocus and _G.GetCurrentKeyBoardFocus()

	if focused and type(focused.ClearFocus) == "function" then
		pcall(focused.ClearFocus, focused)
	end
end

--==================== 错误库 ====================

local function PruneErrors()
	while #Errors > MAX_ERRORS do
		local old = tremove(Errors, 1)

		if old and ByMessage[old.message] == old then
			ByMessage[old.message] = nil
		end
	end
end

local function AddErrorObject(message, counter, stack, locals, session, timestamp)
	if message == "" or ByMessage[message] then
		return
	end

	local err = {
		message = message,
		counter = counter or 1,
		stack = stack,
		locals = locals,
		session = session or 1,
		time = timestamp or time(),
	}

	Errors[#Errors + 1] = err
	ByMessage[message] = err
end

local function TextOrNil(value)
	if type(value) == "string" and value ~= "" then
		return value
	end

	return nil
end

local function LoadSavedErrors()
	local saved = DB.ErrorList
	DB.ErrorList = nil

	if type(saved) ~= "table" then
		return
	end

	for _, old in ipairs(saved) do
		if type(old) == "table" then
			AddErrorObject(
				ToText(old.message or old.Error),
				tonumber(old.counter or old.Count) or 1,
				TextOrNil(old.stack or old.Stack),
				TextOrNil(old.locals),
				tonumber(old.session) or 1,
				tonumber(old.time)
			)
		end
	end

	PruneErrors()
end

local function SaveErrors()
	if DB.SaveToVariable then
		DB.ErrorList = Errors
	else
		DB.ErrorList = nil
	end
end

LoadSavedErrors()

local CompatCallbacks = {}
local Compat = {}
local FormatError

function Compat.RegisterCallback(_, event, func, owner)
	if type(func) ~= "function" then
		return
	end

	local list = CompatCallbacks[event]

	if not list then
		list = {}
		CompatCallbacks[event] = list
	end

	list[#list + 1] = { func = func, owner = owner }
end

function Compat.UnregisterCallback(_, event, func)
	local list = CompatCallbacks[event]

	if not list then
		return
	end

	for index = #list, 1, -1 do
		if list[index].func == func then
			tremove(list, index)
		end
	end
end

function Compat.UnregisterAllCallbacks(_, event)
	if event then
		CompatCallbacks[event] = nil
	else
		twipe(CompatCallbacks)
	end
end

function Compat.setupCallbacks()
end

local function FireCallback(event, ...)
	local list = CompatCallbacks[event]

	if list then
		for index = 1, #list do
			local entry = list[index]
			pcall(entry.func, entry.owner, event, ...)
		end
	end

	if _G.EventRegistry and _G.EventRegistry.TriggerEvent then
		pcall(_G.EventRegistry.TriggerEvent, _G.EventRegistry, "BugGrabber." .. event, ...)
	end
end

function Compat.GetDB()
	return Errors
end

function Compat.GetSessionId()
	return Session
end

function Compat.IsPaused()
	return Paused
end

function Compat.GetErrorByID(tableID)
	for index = #Errors, 1, -1 do
		if tostring(Errors[index]) == tableID then
			return Errors[index]
		end
	end
end

function Compat.GetErrorByPlayerAndID(_, player, tableID)
	if player == PlayerName then
		return Compat.GetErrorByID(tableID)
	end

	print(TAG .. "本插件只能查看自己角色的错误记录，其他玩家的错误需要 BugSack 之类的显示插件。")
end

function Compat.GetChatLink(_, err)
	local tableID = tostring(err)

	return format("|Haddon:buggrabber:%s:%s:|h|cffff0000[错误 %s]|r|h", PlayerName, tableID, sub(tableID, 8))
end

function Compat.HandleBugLink(_, player, tableID)
	local err = Compat.GetErrorByPlayerAndID(nil, player, tableID)

	if not err then
		return
	end

	print(FormatError(err))
end

function Compat.Reset()
	twipe(Errors)
	twipe(ByMessage)
	Selected = 1
	Unread = 0
	SaveErrors()
end

_G.BugGrabber = Compat

--==================== 显示相关 ====================

local Badge

-- 只统计本次登录（当前会话）产生的错误条数
local function CountSession()
	local total = 0

	for index = 1, #Errors do
		if (Errors[index].session or 0) == Session then
			total = total + 1
		end
	end

	return total
end

-- 统计所有错误的累计出现次数，仅供提示说明
local function CountHits()
	local total = 0

	for index = 1, #Errors do
		total = total + (tonumber(Errors[index].counter) or 1)
	end

	return total
end

local function UpdateBadge()
	local icon = _G.LibDBIcon10_BaudErrorFrame

	if not icon then
		return
	end

	if not Badge then
		Badge = icon:CreateFontString("BaudErrorFrameMinimapCount", "OVERLAY")
		Badge:SetFontObject("GameFontNormal")
		Badge:SetJustifyH("CENTER")
		Badge:SetShadowColor(0, 0, 0, 1)
		Badge:SetShadowOffset(1, -1)
		Badge:SetTextColor(0, 1, 0)
	end

	Badge:ClearAllPoints()
	Badge:SetPoint("CENTER", icon, "CENTER", -1, 2)

	-- 数字只显示「上次查看之后新增的错误条数」，看过一次就清空
	if Unread > 99 then
		Badge:SetText("99+")
	else
		Badge:SetText(Unread > 0 and tostring(Unread) or "")
	end
end

local lastSoundTime = 0

local function NotifyNew(err)
	if DB.Messages and _G.DEFAULT_CHAT_FRAME then
		_G.DEFAULT_CHAT_FRAME:AddMessage(err.message, 0.8, 0.1, 0.1)
	end

	local now = GetTime()

	if DB.PlaySound and now - lastSoundTime > 1 then
		lastSoundTime = now
		pcall(PlaySoundFile, DB.Sound, "SFX")
	end
end

function FormatError(err)
	local lines = {}

	lines[#lines + 1] = err.message
	lines[#lines + 1] = format(
		"次数：%d    会话：%s    时间：%s",
		tonumber(err.counter) or 1,
		tostring(err.session or 0),
		type(err.time) == "number" and date("%Y-%m-%d %H:%M:%S", err.time) or "未知"
	)

	if err.stack and err.stack ~= "" then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "---------- 调用堆栈 ----------"
		lines[#lines + 1] = err.stack
	end

	if err.locals and err.locals ~= "" then
		lines[#lines + 1] = ""
		lines[#lines + 1] = "---------- 局部变量 ----------"
		lines[#lines + 1] = err.locals
	end

	return tconcat(lines, "\n")
end

local UpdatingDetail = false

local function UpdateDetail()
	local box = _G.BaudErrorFrameEditBox
	local scroll = _G.BaudErrorFrameDetailScrollFrame

	if not box or UpdatingDetail then
		return
	end

	UpdatingDetail = true

	local err = Errors[Selected]
	local text = err and FormatError(err) or ""
	box.TextShown = text
	SafeSetText(box, text)

	local width = (scroll and scroll:GetWidth() or 480) - 26

	if width < 120 then
		width = 120
	end

	box:SetWidth(width)

	local _, fontSize = box:GetFont()
	fontSize = fontSize or 12

	local lines = 1

	for _ in text:gmatch("\n") do
		lines = lines + 1
	end

	box:SetHeight(lines * (fontSize + 4) + 32)
	UpdatingDetail = false

	if scroll and scroll.UpdateScrollChildRect then
		scroll:UpdateScrollChildRect()
	end
end

local function ShortMessage(message)
	if #message > 150 then
		return sub(message, 1, 150) .. "..."
	end

	return message
end

function BaudErrorFrameScrollBar_Update()
	local win = _G.BaudErrorFrame
	local box = _G.BaudErrorFrameListScrollBox

	if not win or not box or not win:IsShown() then
		return
	end

	local scrollBar = _G.BaudErrorFrameListScrollBar
	local highlight = _G.BaudErrorFrameListHighlight

	if not scrollBar or not highlight then
		return
	end

	local total = #Errors

	if Selected > total then
		Selected = max(total, 1)
	end

	local countText = _G.BaudErrorFrameCountText

	if countText then
		countText:SetText(format("共 %d 条错误（本次登录 %d 条 · 累计出现 %d 次）", total, CountSession(), CountHits()))
	end

	FauxScrollFrame_Update(scrollBar, total, LIST_ENTRIES, 16)
	highlight:Hide()

	local offset = FauxScrollFrame_GetOffset(scrollBar)

	for line = 1, LIST_ENTRIES do
		local index = line + offset
		local button = _G["BaudErrorFrameEntry" .. line]
		local buttonText = _G["BaudErrorFrameEntry" .. line .. "Text"]
		local err = Errors[index]

		if button and buttonText then
			if err then
				button:SetID(index)
				buttonText:SetText(format("%s  |cff808080x%d|r", ShortMessage(err.message), tonumber(err.counter) or 1))
				button:Show()

				if index == Selected then
					highlight:ClearAllPoints()
					highlight:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
					highlight:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0)
					highlight:Show()
				end
			else
				button:Hide()
			end
		end
	end

	UpdateDetail()
end

function BaudErrorFrameEntry_OnClick(self)
	Selected = self:GetID()
	BaudErrorFrameScrollBar_Update()

	local scrollBar = _G.BaudErrorFrameDetailScrollFrameScrollBar

	if scrollBar then
		scrollBar:SetValue(0)
	end
end

function BaudErrorFrameClearButton_OnClick()
	twipe(Errors)
	twipe(ByMessage)
	Selected = 1
	Unread = 0
	SaveErrors()
	UpdateBadge()

	if _G.BaudErrorFrame then
		_G.BaudErrorFrame:Hide()
	end
end

function BaudErrorFrameEditBox_OnTextChanged(self)
	if UpdatingDetail then
		return
	end

	local ok, same = pcall(function()
		return self:GetText() == self.TextShown
	end)

	if not ok or not same then
		SafeSetText(self, self.TextShown or "")
		pcall(self.ClearFocus, self)
	end
end

--==================== 错误捕获 ====================

local Tokens, LastTick = ERROR_RATE, GetTime()

local function TakeToken()
	local now = GetTime()
	Tokens = Tokens + (now - LastTick) * ERROR_RATE
	LastTick = now

	if Tokens > ERROR_RATE then
		Tokens = ERROR_RATE
	end

	if Tokens < 1 then
		Paused = true

		return false
	end

	Paused = false
	Tokens = Tokens - 1

	return true
end

local debugstack, debuglocals = _G.debugstack, _G.debuglocals
local GetCallstackHeight, GetErrorCallstackHeight = _G.GetCallstackHeight, _G.GetErrorCallstackHeight

local function GetStack()
	local level = 3

	if type(GetCallstackHeight) == "function" and type(GetErrorCallstackHeight) == "function" then
		local currentHeight = GetCallstackHeight()
		local errorHeight = GetErrorCallstackHeight()

		if type(currentHeight) == "number" and type(errorHeight) == "number" then
			level = currentHeight - (errorHeight - 1)

			if level < 1 then
				level = 1
			end
		end
	end

	if type(debugstack) ~= "function" then
		return nil, level
	end

	local ok, stack = pcall(debugstack, level)

	if not ok then
		return nil, level
	end

	if IsSecret(stack) then
		return "debugstack() 返回了受保护的数据。", level
	end

	if type(stack) ~= "string" or stack == "" then
		return nil, level
	end

	return stack, level
end

local function GetLocals(level)
	if type(debuglocals) ~= "function" or not level then
		return nil
	end

	local ok, locals = pcall(debuglocals, level)

	if not ok then
		return nil
	end

	if IsSecret(locals) then
		return "debuglocals() 返回了受保护的数据。"
	end

	if type(locals) ~= "string" or locals == "" then
		return nil
	end

	return locals
end

local function ShouldIgnore(message)
	if message == "" then
		return true
	end

	if message:find("SetPoint would result in anchor family connection", 1, true) then
		return true
	end

	if message:find("StaticPopup.lua:", 1, true) and message:find("SetFormattedText", 1, true) then
		return true
	end

	if message:find("Secret values", 1, true) and message:find("SetText", 1, true) then
		return true
	end

	return false
end

local function GrabError(message, stack, locals, isLuaError)
	if not TakeToken() then
		return
	end

	if IsSecret(message) then
		message = SECRET_TEXT
	else
		message = ToText(message)

		if isLuaError and message:find("!BaudErrorFrame", 1, true) then
			print(TAG .. message)
			return
		end
	end

	if ShouldIgnore(message) then
		return
	end

	if IsSecret(stack) then
		stack = "debugstack() 返回了受保护的数据。"
	elseif stack == "" then
		stack = nil
	end

	if IsSecret(locals) then
		locals = "debuglocals() 返回了受保护的数据。"
	elseif locals == "" then
		locals = nil
	end

	local err = ByMessage[message]
	local isNew = false
	local isSessionNew = false

	if err then
		-- 旧会话留下的同一条错误，本次再出现时也算本次登录新增
		isSessionNew = (err.session or 0) ~= Session
		err.counter = (err.counter or 0) + 1
		err.time = time()
		err.session = Session

		if stack then
			err.stack = stack
		end

		if locals then
			err.locals = locals
		end
	else
		err = {
			message = message,
			counter = 1,
			stack = stack,
			locals = locals,
			session = Session,
			time = time(),
		}
		Errors[#Errors + 1] = err
		ByMessage[message] = err
		PruneErrors()
		NotifyNew(err)
		FireCallback("BugGrabbed", err)
		isNew = true
	end

	local win = _G.BaudErrorFrame
	local shown = win and win:IsShown()

	-- 未读只记「本次登录新增的一条错误」，同一条重复出现不再累加
	if (isNew or isSessionNew) and not shown then
		Unread = Unread + 1
	end

	if shown then
		BaudErrorFrameScrollBar_Update()
	end

	UpdateBadge()
end

local BadAddons = {}

local function OnAddonAction(event, addonName, funcName)
	if not DB.Taint then
		return
	end

	local name = ToText(addonName)

	if name == "" then
		name = "<未知插件>"
	end

	local key = event .. "|" .. name

	if BadAddons[key] then
		return
	end

	BadAddons[key] = true

	local func = ToText(funcName)

	if func == "" then
		func = "<未知接口>"
	end

	local stack, level = GetStack()
	GrabError(format("插件[%s]%s '%s'。", name, ADDON_ACTION_TEXT[event] or "操作被拦截", func), stack, GetLocals(level), true)

	if Paused then
		BadAddons[key] = nil
	end
end

local function OnMacroAction(event, funcName)
	if not DB.Taint then
		return
	end

	local func = ToText(funcName)

	if func == "" then
		func = "<未知接口>"
	end

	local key = event .. "|" .. func

	if BadAddons[key] then
		return
	end

	BadAddons[key] = true

	local stack, level = GetStack()
	GrabError(format("宏%s '%s'。", ADDON_ACTION_TEXT[event] or "操作被拦截", func), stack, GetLocals(level), true)

	if Paused then
		BadAddons[key] = nil
	end
end

local Dispatcher = {
	ADDON_ACTION_BLOCKED = function(event, addonName, funcName)
		OnAddonAction(event, addonName, funcName)
	end,
	ADDON_ACTION_FORBIDDEN = function(event, addonName, funcName)
		OnAddonAction(event, addonName, funcName)
	end,
	MACRO_ACTION_BLOCKED = function(event, funcName)
		OnMacroAction(event, funcName)
	end,
	MACRO_ACTION_FORBIDDEN = function(event, funcName)
		OnMacroAction(event, funcName)
	end,
	LUA_WARNING = function(_, text)
		if not DB.Taint then
			return
		end

		GrabError("LUA警告：" .. ToText(text))
	end,
}

local CaptureStarted = false
local CaptureMode = "none"
local InstalledHandler

local function StartCapture()
	if CaptureStarted then
		return
	end

	CaptureStarted = true

	-- 关掉暴雪自带错误框（新旧两种框都处理，取不到就跳过）
	if _G.ScriptErrorsEventFrame then
		pcall(function()
			_G.ScriptErrorsEventFrame:UnregisterAllEvents()
			_G.ScriptErrorsEventFrame:Hide()
		end)
	end

	if _G.ScriptErrorsFrame then
		pcall(function()
			_G.ScriptErrorsFrame:UnregisterAllEvents()
			_G.ScriptErrorsFrame:Hide()
		end)
	end

	if _G.C_CVar and _G.C_CVar.SetCVar then
		pcall(_G.C_CVar.SetCVar, "scriptErrors", "0")
	end

	-- 屏蔽「界面导致动作失效 / 插件被阻止」弹窗
	if type(_G.StaticPopup_Show) == "function" then
		hooksecurefunc("StaticPopup_Show", function(which)
			if which == "ADDON_ACTION_FORBIDDEN" or which == "MACRO_ACTION_FORBIDDEN" or which == "ADDON_ACTION_BLOCKED" then
				if type(_G.StaticPopup_Hide) == "function" then
					StaticPopup_Hide(which)
				end
			end
		end)
	end

	local frame = CreateFrame("Frame")
	frame:SetScript("OnEvent", function(_, event, ...)
		local handler = Dispatcher[event]

		if handler then
			handler(event, ...)
		end
	end)

	for _, event in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "MACRO_ACTION_BLOCKED", "MACRO_ACTION_FORBIDDEN", "LUA_WARNING" }) do
		pcall(frame.RegisterEvent, frame, event)
	end

	-- 接管暴雪原有的动作拦截事件登记，避免它再弹对话框
	if _G.GameEvent and _G.GameEvent.UnregisterInternalEvent then
		pcall(_G.GameEvent.UnregisterInternalEvent, "ADDON_ACTION_BLOCKED")
		pcall(_G.GameEvent.UnregisterInternalEvent, "ADDON_ACTION_FORBIDDEN")
	elseif _G.UIParent then
		pcall(_G.UIParent.UnregisterEvent, _G.UIParent, "ADDON_ACTION_BLOCKED")
		pcall(_G.UIParent.UnregisterEvent, _G.UIParent, "ADDON_ACTION_FORBIDDEN")
	end

	if _G.ScriptErrorsFrame then
		pcall(_G.ScriptErrorsFrame.UnregisterEvent, _G.ScriptErrorsFrame, "LUA_WARNING")
	end

	-- 新版 12.2+：SCRIPT_ERROR 事件；注册失败则回退老接口
	local useNewAPI = false

	if _G.C_ScriptErrors and _G.Enum and _G.Enum.ScriptErrorType then
		local prefixes = {
			[_G.Enum.ScriptErrorType.Xml] = "XML错误：",
			[_G.Enum.ScriptErrorType.Toc] = "TOC错误：",
			[_G.Enum.ScriptErrorType.Runtime] = "运行时错误：",
		}

		Dispatcher.SCRIPT_ERROR = function(_, errorType, errorText, stack, locals)
			local prefix = prefixes[errorType]

			if prefix and not IsSecret(errorText) and errorText then
				errorText = prefix .. ToText(errorText)
			end

			GrabError(errorText, stack, locals, errorType == _G.Enum.ScriptErrorType.Lua)
		end

		useNewAPI = pcall(frame.RegisterEvent, frame, "SCRIPT_ERROR")
	end

	if useNewAPI then
		CaptureMode = "new"
	else
		local function LegacyHandler(message)
			local stack, level = GetStack()
			GrabError(message, stack, GetLocals(level), true)
		end

		if type(_G.seterrorhandler) == "function" then
			pcall(_G.seterrorhandler, LegacyHandler)
			InstalledHandler = LegacyHandler
			CaptureMode = "legacy"
		end
	end
end

--==================== 主窗口 ====================

-- 取按钮当前文字的实际像素宽度，字体串接口取不到时回退到按钮自带接口
local function TextWidthOf(button)
	local fontString = button.GetFontString and button:GetFontString()

	if fontString and type(fontString.GetStringWidth) == "function" then
		local ok, width = pcall(fontString.GetStringWidth, fontString)

		if ok and not IsSecret(width) and type(width) == "number" and width > 0 then
			return width
		end
	end

	if type(button.GetTextWidth) == "function" then
		local ok, width = pcall(button.GetTextWidth, button)

		if ok and not IsSecret(width) and type(width) == "number" and width > 0 then
			return width
		end
	end

	return nil
end

-- 按文字宽度收缩按钮，去掉固定宽度留下的空白
local function FitButtonWidth(button, minWidth)
	if not button then
		return
	end

	local width = TextWidthOf(button)

	if not width then
		return
	end

	button:SetWidth(max(minWidth, width + 24))
end

function BaudErrorFrame_FitButtons()
	FitButtonWidth(_G.BaudErrorFrameCloseButton, 58)
	FitButtonWidth(_G.BaudErrorFrameClearButton, 58)
	FitButtonWidth(_G.BaudErrorFrameConfigButton, 58)
end

function BaudErrorFrame_OnLoad(self)
	tinsert(_G.UISpecialFrames, self:GetName())
	self:RegisterForDrag("LeftButton")
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	self:SetScript("OnClick", function()
		DropFocus()
	end)
	self:SetResizable(true)
	self:SetResizeBounds(420, 340, _G.UIParent:GetWidth() - 80, _G.UIParent:GetHeight() - 80)

	local size = DB.WindowSize

	if type(size) == "table" and size[1] and size[2] then
		self:SetSize(size[1], size[2])
	end

	local point = DB.WindowPos

	if type(point) == "table" and point[1] then
		self:ClearAllPoints()
		self:SetPoint(point[1], _G.UIParent, point[2] or point[1], point[3] or 0, point[4] or 0)
	else
		self:SetPoint("CENTER")
	end

	local detail = _G.BaudErrorFrameEditBox

	if detail then
		detail:SetFontObject("ChatFontSmall")
		detail:SetTextInsets(4, 4, 4, 4)
	end

	local resize = CreateFrame("Button", "BaudErrorFrameResizeButton", self)
	resize:SetSize(16, 16)
	resize:SetPoint("BOTTOMRIGHT", -4, 5)
	resize:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	resize:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	resize:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	resize:SetScript("OnMouseDown", function()
		self:StartSizing("BOTTOMRIGHT")
	end)
	resize:SetScript("OnMouseUp", function()
		self:StopMovingOrSizing()
		BaudErrorFrame_SavePosition(self)
		BaudErrorFrameScrollBar_Update()
	end)

	BaudErrorFrame_FitButtons()
end

function BaudErrorFrame_SavePosition(self)
	local point, _, relativePoint, x, y = self:GetPoint()

	if point then
		DB.WindowPos = { point, relativePoint, x, y }
	end

	DB.WindowSize = { self:GetWidth(), self:GetHeight() }
end

function BaudErrorFrame_OnShow()
	Unread = 0
	UpdateBadge()
	BaudErrorFrame_FitButtons()

	if _G.PlaySound then
		pcall(_G.PlaySound, (_G.SOUNDKIT and _G.SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or "igMainMenuOptionCheckBoxOn")
	end

	BaudErrorFrameScrollBar_Update()
end

function BaudErrorFrame_OnHide(self)
	if _G.PlaySound then
		pcall(_G.PlaySound, (_G.SOUNDKIT and _G.SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF) or "igMainMenuOptionCheckBoxOff")
	end

	BaudErrorFrame_SavePosition(self)
end

--==================== 设置面板 ====================

local OptionsFrame, OptionsCategory
local CheckButtons = {
	{ text = "重登录时不清除错误信息", key = "SaveToVariable" },
	{ text = "在聊天窗口显示错误信息", key = "Messages" },
	{ text = "显示「插件被阻止 / 安全污染」类错误", key = "Taint" },
	{ text = "发生错误时播放音效", key = "PlaySound" },
}

local function CreateCheckButton(parent, text, anchor, offsetY)
	local check = CreateFrame("CheckButton", nil, parent)
	check:SetSize(26, 26)
	check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, offsetY)
	check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	check:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")

	local label = check:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	label:SetPoint("LEFT", check, "RIGHT", 4, 0)
	label:SetText(text)
	label:SetTextColor(1, 0.82, 0)
	check.label = label

	return check
end

local function CreateOptions()
	if OptionsFrame then
		return
	end

	local frame = CreateFrame("Frame", "BaudErrorFrameOptions")
	frame:SetSize(640, 400)
	frame:Hide()
	frame.name = "错误提示增强"

	local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetText("!BaudErrorFrame 错误提示增强")

	local desc = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
	desc:SetWidth(600)
	desc:SetJustifyH("LEFT")
	desc:SetText("收集插件运行错误并静默保存，不弹出暴雪错误框，同时屏蔽「界面导致动作失效」对话框。\n左键小地图按钮查看错误列表，右键打开本页设置。")

	local anchor = desc
	local function CreateOption(index)
		local info = CheckButtons[index]
		local check = CreateCheckButton(frame, info.text, anchor, -14)
		check:SetChecked(DB[info.key] and true or false)
		check:SetScript("OnClick", function(self)
			DB[info.key] = self:GetChecked() and true or false

			if self:GetChecked() then
				pcall(_G.PlaySound, _G.SOUNDKIT and _G.SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or "igMainMenuOptionCheckBoxOn")
			else
				pcall(_G.PlaySound, _G.SOUNDKIT and _G.SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF or "igMainMenuOptionCheckBoxOff")
			end

			SaveErrors()
			DropFocus()
		end)
		anchor = check
		return check
	end

	for index = 1, #CheckButtons do
		CreateOption(index)
	end

	local soundLabel = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	soundLabel:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 6, -22)
	soundLabel:SetText("错误提示音效文件：")

	local soundBox = CreateFrame("EditBox", "BaudErrorFrameSoundEditBox", frame, "BackdropTemplate")
	soundBox:SetSize(360, 24)
	soundBox:SetPoint("TOPLEFT", soundLabel, "BOTTOMLEFT", 0, -6)
	soundBox:SetAutoFocus(false)
	soundBox:SetFontObject("ChatFontNormal")
	soundBox:SetTextInsets(6, 6, 0, 0)
	soundBox:SetBackdrop({
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = false,
		edgeSize = 10,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	soundBox:SetBackdropColor(0, 0, 0, 0.6)
	soundBox:SetBackdropBorderColor(0.4, 0.4, 0.4)
	soundBox:SetText(DB.Sound)
	soundBox:SetScript("OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	soundBox:SetScript("OnEnterPressed", function(self)
		self:ClearFocus()
	end)
	soundBox:SetScript("OnTextChanged", function(self)
		local text = self:GetText()

		if type(text) == "string" and text ~= "" and not IsSecret(text) then
			DB.Sound = text
		end
	end)

	local playSound = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	playSound:SetSize(80, 22)
	playSound:SetPoint("LEFT", soundBox, "RIGHT", 8, 0)
	playSound:SetText("播放")
	playSound:SetScript("OnClick", function()
		pcall(PlaySoundFile, DB.Sound, "SFX")
		DropFocus()
	end)

	local hint = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	hint:SetPoint("TOPLEFT", soundBox, "BOTTOMLEFT", 2, -6)
	hint:SetText("例如：Interface\\AddOns\\AddOnName\\MySound.ogg")

	local openList = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	openList:SetSize(120, 22)
	openList:SetPoint("BOTTOMLEFT", 16, 16)
	openList:SetText("查看错误列表")
	openList:SetScript("OnClick", function()
		local win = _G.BaudErrorFrame

		if win then
			win:Show()
		end

		DropFocus()
	end)

	local clearAll = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	clearAll:SetSize(120, 22)
	clearAll:SetPoint("LEFT", openList, "RIGHT", 8, 0)
	clearAll:SetText("清空错误记录")
	clearAll:SetScript("OnClick", function()
		BaudErrorFrameClearButton_OnClick()
		DropFocus()
	end)

	local version = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	version:SetPoint("BOTTOMRIGHT", -14, 14)
	version:SetText("Version " .. (_G.C_AddOns and _G.C_AddOns.GetAddOnMetadata(AddonName, "Version") or "?"))

	if Settings and Settings.RegisterCanvasLayoutCategory then
		OptionsCategory = Settings.RegisterCanvasLayoutCategory(frame, "错误提示增强")

		if Settings.RegisterAddOnCategory then
			Settings.RegisterAddOnCategory(OptionsCategory)
		end
	end

	OptionsFrame = frame
end

local PendingOpen = false
local Waiter = CreateFrame("Frame")
Waiter:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_REGEN_ENABLED")

	if PendingOpen then
		PendingOpen = false
		BaudErrorFrameOpenOptions(true)
	end
end)

local function GetCategoryID(category)
	if type(category) ~= "table" then
		return nil
	end

	if type(category.GetID) == "function" then
		local ok, id = pcall(category.GetID, category)

		if ok and type(id) == "number" then
			return id
		end
	end

	if type(category.ID) == "number" then
		return category.ID
	end

	return nil
end

function BaudErrorFrameOpenOptions(skipCombatCheck)
	CreateOptions()

	if not skipCombatCheck and _G.InCombatLockdown and _G.InCombatLockdown() then
		PendingOpen = true
		Waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
		print(TAG .. "战斗中无法打开设置面板，战斗结束后会自动打开。")

		return false
	end

	local id = GetCategoryID(OptionsCategory)

	if id and Settings and Settings.OpenToCategory then
		local ok = pcall(Settings.OpenToCategory, id)

		if ok then
			-- 面板容器由 Settings 接管显示，这里补一次 Show，避免个别版本下画布空白
			if OptionsFrame then
				OptionsFrame:Show()
			end

			return true
		end
	end

	if OptionsCategory and _G.SettingsPanel and _G.SettingsPanel.Open and OptionsCategory.Select then
		local ok = pcall(function()
			_G.SettingsPanel:Open()
			_G.SettingsPanel:SelectCategory(OptionsCategory)
		end)

		if ok then
			return true
		end
	end

	print(TAG .. "找不到设置分类，请确认插件已完整加载（或使用 /reload）。")

	return false
end

if type(_G.InterfaceOptionsFrame_OpenToCategory) ~= "function" then
	_G.InterfaceOptionsFrame_OpenToCategory = function(name)
		if name == "错误提示增强" or name == "错误提示配置" or name == AddonName then
			return BaudErrorFrameOpenOptions()
		end

		return false
	end
end

--==================== 小地图按钮 ====================

local MinimapCreated = false

local function CreateMinimapButton()
	if MinimapCreated then
		return
	end

	local LibStub = _G.LibStub

	if not LibStub then
		return
	end

	local ldb = LibStub:GetLibrary("LibDataBroker-1.1", true)
	local icon = LibStub:GetLibrary("LibDBIcon-1.0", true)

	if not ldb or not icon then
		return
	end

	MinimapCreated = true

	local data = ldb:NewDataObject(AddonName, {
		type = "launcher",
		label = "错误提示增强",
		icon = "Interface\\Buttons\\UI-MicroButton-MainMenu-Up",
		iconCoords = { 0.09375 + 0.05, 0.90625 + 0.05, 0.46875, 0.859375 },
		OnClick = function(_, button)
			local win = _G.BaudErrorFrame

			if not win then
				return
			end

			if button == "RightButton" then
				BaudErrorFrameOpenOptions()
			elseif win:IsShown() then
				win:Hide()
			else
				win:Show()
			end
		end,
		OnTooltipShow = function(tooltip)
			tooltip:AddLine("错误提示增强")
			tooltip:AddLine(format("本次登录错误：%d 条（列表共 %d 条 · 累计 %d 次）", CountSession(), #Errors, CountHits()), 1, 1, 1)

			if Unread > 0 then
				tooltip:AddLine(format("未查看的新错误：%d 条", Unread), 1, 0.82, 0)
			end

			tooltip:AddLine("左键：错误列表 | 右键：设置", 0.8, 0.8, 0.8)
		end,
	})

	pcall(icon.Register, icon, "BaudErrorFrame", data, DB)
	UpdateBadge()
end

--==================== 斜杠命令 ====================

local function PrintError(index)
	local err = Errors[index]

	if not err then
		print(TAG .. format("没有第 %s 条错误。", tostring(index)))

		return
	end

	print(FormatError(err))
end

local function SlashHandler(message)
	message = type(message) == "string" and message:lower():match("^%s*(.-)%s*$") or ""
	local index = tonumber(message)

	if message == "" or message == "list" then
		local win = _G.BaudErrorFrame

		if win then
			if win:IsShown() then
				win:Hide()
			else
				win:Show()
			end
		end
	elseif message == "clear" then
		BaudErrorFrameClearButton_OnClick()
		print(TAG .. "错误记录已清空。")
	elseif message == "option" or message == "options" or message == "cfg" then
		BaudErrorFrameOpenOptions()
	elseif index then
		PrintError(index)
	else
		print(TAG .. "可用命令：/bef | /bef clear | /bef option | /bef <序号>")
	end
end

_G.SLASH_BAUDERRORFRAME1 = "/bauderrorframe"
_G.SLASH_BAUDERRORFRAME2 = "/bauderror"
_G.SLASH_BAUDERRORFRAME3 = "/bef"
_G.SlashCmdList.BAUDERRORFRAME = SlashHandler

--==================== 事件与初始化 ====================

local EventFuncs = {}

EventFuncs.ADDON_LOADED = function(addon)
	if addon ~= AddonName then
		return
	end

	-- 存档可能在文件加载后才就绪，这里兜底再读一次
	if #Errors == 0 and type(DB.ErrorList) == "table" then
		LoadSavedErrors()
	end

	SaveErrors()

	Session = math.max(1, (tonumber(DB.LastSession) or 0) + 1)
	DB.LastSession = Session

	CreateMinimapButton()
	CreateOptions()
	UpdateBadge()

	EventFuncs.ADDON_LOADED = nil
end

EventFuncs.PLAYER_LOGOUT = function()
	SaveErrors()
end

-- 所有插件加载完毕后再次确认错误处理器仍是我们（避免被后加载的插件悄悄替换）
EventFuncs.PLAYER_LOGIN = function()
	if CaptureMode == "legacy" and InstalledHandler and type(_G.seterrorhandler) == "function" then
		pcall(_G.seterrorhandler, InstalledHandler)
	end

	EventFuncs.PLAYER_LOGIN = nil
end

local InitFrame = CreateFrame("Frame")
InitFrame:SetScript("OnEvent", function(_, event, ...)
	local handler = EventFuncs[event]

	if handler then
		handler(...)
	end
end)
InitFrame:RegisterEvent("ADDON_LOADED")
InitFrame:RegisterEvent("PLAYER_LOGIN")
InitFrame:RegisterEvent("PLAYER_LOGOUT")

StartCapture()