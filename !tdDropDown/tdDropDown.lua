local LibDD = LibStub and LibStub:GetLibrary("LibUIDropDownMenu-4.0")
local O = tdDropDown_Option
local L = tdDropDown_Locale
local format = string.format
local min = math.min
tdDropDownDB = tdDropDownDB or {}

if not LibDD then
	local function Noop() end
	tdCreateDropDown, tdCreateDropDownDirect = Noop, Noop
	tdInsertValueIfNotExist, tdHookSendMail, tdHookAuctionSearch = Noop, Noop, Noop
	local f = CreateFrame("Frame")
	f:RegisterEvent("PLAYER_LOGIN")
	f:SetScript("OnEvent", function()
		print("|cffff0000!tdDropDown:|r 未检测到 LibUIDropDownMenu-4.0，请先启用 !!!Libs。")
	end)

	return
end

local ARROW_INSET = 19
local ARROW_WIDTH = 24
local ARROW_HEIGHT = 25
local MIN_WIDTH = 40
local MAX_PAGES = 3
local DEFAULT_PAGE_SIZE = 25
local TEXT_LIMIT = 80
local profiles, events, fired, pending = {}, {}, {}, {}
local ALIAS = {
	BrowseName = "AuctionHouseFrame.SearchBar.SearchBox",
}
local LEGACY = {
	{ from = "TradeSkillFrame.SearchBox", to = "ProfessionsFrame.CraftingPage.RecipeList.SearchBox" },
	{ from = "AchievementFrame.searchBox", to = "AchievementFrame.SearchBox" },
	{ from = "FriendsFrameBroadcastInput", to = "FriendsFrameBattlenetFrame.BroadcastFrame.EditBox" },
	{ from = "BuyName" },
	{ from = "TradeSkillFrameSearchBox" },
}
local PLACEHOLDER = {}
StaticPopupDialogs["TDDROPDOWN_DELETE_ALL"] = {
	text = L.DelAll,
	button1 = YES,
	button2 = CANCEL,
	OnAccept = function(_, profile)
		local list = tdDropDownDB[profile]

		if list then
			table.wipe(list)
		end
	end,

	timeout = 0,
	hideOnEscape = 1,
	whileDead = 1,
	exclusive = 1,
}
do
	local function Add(text)

		if type(text) == "string" then
			PLACEHOLDER[text:lower()] = true
		end
	end

	Add(_G.SEARCH)
	Add(L.Search)
	Add("搜索")
	Add("搜尋")
end

local function PageSize()
	return math.max(tonumber(O.MAX) or DEFAULT_PAGE_SIZE, 5)
end

local function MaxEntries()
	return PageSize() * MAX_PAGES
end

local function Trim(text)
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function Ellipsis(text, limit)

	if type(text) ~= "string" or #text <= limit then
		return text
	end

	local cut = limit

	while cut > 1 do
		local byte = text:byte(cut)

		if byte < 0x80 or byte >= 0xC0 then
			break
		end

		cut = cut - 1
	end

	return text:sub(1, cut - 1) .. "…"
end

local function GetProfile(profile)
	local list = tdDropDownDB[profile]

	if type(list) ~= "table" then
		list = {}
		tdDropDownDB[profile] = list
	end

	return list
end

local function FindInList(list, text)
	if not text then return end
	local lower = text:lower()

	for i = #list, 1, -1 do
		local value = list[i]

		if type(value) == "string" and value:lower() == lower then
			return i
		end
	end
end

local function AddToList(list, text)
	if not text or text == "" then return end
	local pos = FindInList(list, text)

	if pos then
		table.remove(list, pos)
	end

	table.insert(list, 1, text)
	local limit = MaxEntries()

	for i = #list, limit + 1, -1 do
		list[i] = nil
	end
end

local function GetEditBoxText(editbox)
	local text = editbox.GetText and editbox:GetText()
	if not text then return end
	text = Trim(text)
	if text == "" or PLACEHOLDER[text:lower()] then return end

	return text
end

local function tdDropDown_HeaderClick(self)
	local owner = self.owner
	local list = GetProfile(owner.profile)
	local pos = FindInList(list, self.value)
	local textbox = owner.textbox or owner.editbox

	if pos then
		table.remove(list, pos)
		textbox:SetText("")
	else
		AddToList(list, self.value)
	end
end

local function tdDropDown_ButtonClick(self)
	local owner = self.owner
	local textbox = owner.textbox or owner.editbox
	textbox:SetText(self.value)

	if type(owner.click) == "function" then
		owner.click()
	end
end

local function tdDropdown_DeleteAll(_, profile)
	StaticPopup_Show("TDDROPDOWN_DELETE_ALL", nil, nil, profile)
end

local function tdDropDown_Initialize(dropdown, level)
	level = level or 1
	local list = GetProfile(dropdown.profile)
	local count = #list
	local page = PageSize()
	local text = GetEditBoxText(dropdown.textbox or dropdown.editbox)

	if level == 1 then
		if text then
			LibDD:UIDropDownMenu_AddButton({
				owner = dropdown,
				notCheckable = 1,
				text = format(FindInList(list, text) and L.Del or L.Add, Ellipsis(text, TEXT_LIMIT)),
				value = text,
				func = tdDropDown_HeaderClick,
			}, level)

			if count > 0 then
				LibDD:UIDropDownMenu_AddSeparator(level)
			end
		elseif count == 0 then
			LibDD:UIDropDownMenu_AddButton({
				text = L.Empty,
				isTitle = 1,
				notCheckable = 1,
				disabled = 1,
			}, level)
		end
	end

	local start = (level - 1) * page + 1
	local last = min(start + page - 1, count)

	for i = start, last do
		local value = list[i]

		if type(value) == "string" then
			LibDD:UIDropDownMenu_AddButton({
				owner = dropdown,
				fontObject = ChatFontNormal,
				text = Ellipsis(value, TEXT_LIMIT),
				value = value,
				func = tdDropDown_ButtonClick,
			}, level)
		end
	end

	if count > last then
		LibDD:UIDropDownMenu_AddSeparator(level)
		LibDD:UIDropDownMenu_AddButton({
			notCheckable = 1,
			hasArrow = 1,
			text = format(L.Next, last + 1, min(last + page, count)),
		}, level)
	end

	if level == 1 and count > 0 then
		LibDD:UIDropDownMenu_AddSeparator(level)
		LibDD:UIDropDownMenu_AddButton({
			owner = dropdown,
			notCheckable = 1,
			text = L.DelAll,
			func = tdDropdown_DeleteAll,
			arg1 = dropdown.profile,
		}, level)
	end
end

local function GetObjectByPath(path)
	if type(path) ~= "string" then return end
	local node = _G

	for key in path:gmatch("[^%.]+") do
		if type(node) ~= "table" then return end
		node = node[key]
		if node == nil then return end
	end

	return node
end

local function hookSetWidth(self, width)
	if self.tdSettingWidth then return end
	self.tdSettingWidth = true
	self:SetWidth(math.max(width - ARROW_INSET, MIN_WIDTH))
	self.tdSettingWidth = nil
end

local function SetWidthSafely(editbox, width)
	editbox.tdSettingWidth = true
	editbox:SetWidth(math.max(width - ARROW_INSET, MIN_WIDTH))
	editbox.tdSettingWidth = nil
end

local function ShrinkEditBox(editbox, keep)

	if keep and not editbox.tdShrinkHooked then
		editbox.tdShrinkHooked = true
		hooksecurefunc(editbox, "SetWidth", hookSetWidth)
	end

	local function Apply()
		if editbox.tdWidthAdjusted then return end
		local width = editbox:GetWidth()
		if not width or width <= 0 then return end
		editbox.tdWidthAdjusted = true
		SetWidthSafely(editbox, width)
	end

	Apply()

	if not editbox.tdWidthAdjusted then
		C_Timer.After(1, Apply)
	end
end

local function MoveEditBox(editbox)

	for i = 1, editbox:GetNumPoints() do
		local point, relative, relativePoint, x, y = editbox:GetPoint(i)

		if relative and point and point:find("RIGHT") then
			editbox:SetPoint(point, relative, relativePoint, x - ARROW_INSET, y)
		end
	end
end

local function ResolveTextBox(frame)
	if frame:GetObjectType() == "EditBox" then return frame end
	-- SearchBar 的 SearchBox 可能是包着 EditBox 的容器，取里面真正的输入框
	for _, child in ipairs({ frame:GetChildren() }) do
		if child:GetObjectType() == "EditBox" then
			return child
		end
	end
end

local function CreateDropDown(profile, short, move, click, over, short_hook)
	if not profile then return false end
	local editbox = GetObjectByPath(ALIAS[profile] or profile)
	if not editbox then return false end
	if editbox.tdDropDown then return true end
	local textbox = ResolveTextBox(editbox)
	if not textbox then return false end
	GetProfile(profile)
	local name = (editbox:GetName() or profile):gsub("%.", "_")
	local dropdown = LibDD:Create_UIDropDownMenu(name .. "Dropdown", editbox)
	editbox.tdDropDown = dropdown

	if short or short_hook then
		ShrinkEditBox(editbox, short_hook)
	end

	if move then
		MoveEditBox(editbox)
	end

	local button = CreateFrame("Button", name .. "Button", editbox)
	button:SetSize(ARROW_WIDTH, ARROW_HEIGHT)
	button:SetNormalTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
	button:SetPushedTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Down")
	button:SetHighlightTexture("Interface/Buttons/UI-Common-MouseHilight")

	if over then
		button:SetPoint("RIGHT", editbox, "RIGHT", 2, 0)
	else
		button:SetPoint("LEFT", editbox, "RIGHT", -5, 0)
	end

	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	dropdown.editbox = editbox
	dropdown.textbox = textbox
	dropdown.profile = profile
	dropdown.click = click
	button.dropdown = dropdown
	editbox.tdDropDownButton = button
	button:SetScript("OnClick", function(self, mouseButton)
		local owner = self.dropdown

		if mouseButton == "LeftButton" then
			local width = owner.editbox:GetWidth() or 0
			LibDD:ToggleDropDownMenu(1, nil, owner, self, -width, 0)
		else
			(owner.textbox or owner.editbox):SetText("")
		end
	end)

	button:SetScript("OnEnter", function(self)
		local list = GetProfile(self.dropdown.profile)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(format(L.Num, #list), 1, 1, 1)
		GameTooltip:AddLine(L.ShowList, nil, nil, nil, 1)
		GameTooltip:AddLine(L.ClearInput, nil, nil, nil, 1)
		GameTooltip:Show()
	end)

	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	button.HandlesGlobalMouseEvent = function(_, buttonID, event)
		return event == "GLOBAL_MOUSE_DOWN" and buttonID == "LeftButton"
	end

	LibDD:UIDropDownMenu_Initialize(dropdown, function(_, level)
		tdDropDown_Initialize(dropdown, level)
	end, O.Menu and "MENU" or nil)

	return true
end

local function TryCreate(opt)
	local ready = CreateDropDown(opt.profile, opt.short, opt.move, opt.click, opt.over, opt.short_hook)

	if ready then
		pending[opt.profile] = nil

		if type(opt.hook) == "function" then
			opt.hook()
		end
	else
		pending[opt.profile] = opt
	end

	return ready
end

local function RetryPending()

	for profile, opt in pairs(pending) do
		if CreateDropDown(opt.profile, opt.short, opt.move, opt.click, opt.over, opt.short_hook) then
			pending[profile] = nil

			if type(opt.hook) == "function" then
				opt.hook()
			end
		end
	end
end

local function MigrateLegacyProfiles()

	for _, entry in ipairs(LEGACY) do
		local old = tdDropDownDB[entry.from]

		if old then
			if entry.to and not tdDropDownDB[entry.to] then
				tdDropDownDB[entry.to] = old
			end

			tdDropDownDB[entry.from] = nil
		end
	end
end

local retry = CreateFrame("Frame")
retry:RegisterEvent("ADDON_LOADED")
retry:RegisterEvent("PLAYER_ENTERING_WORLD")
retry:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
retry:SetScript("OnEvent", function()
	RetryPending()
end)

local f = CreateFrame("Frame", "tdDropDownEventFrame")
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent", function(self, event, ...)

	if event == "VARIABLES_LOADED" then
		fired[event] = true
		MigrateLegacyProfiles()
	elseif event == "PLAYER_LOGOUT" then
		for profile, list in pairs(tdDropDownDB) do
			if type(list) == "table" and #list == 0 then
				tdDropDownDB[profile] = nil
			end
		end

		return
	else
		fired[event] = true
	end

	local list = profiles[event]
	if not list then return end

	for i = #list, 1, -1 do
		local opt = list[i]

		if opt.func(...) then
			table.remove(list, i)
			TryCreate(opt)
		end
	end

	if #list == 0 then
		self:UnregisterEvent(event)
		events[event] = nil
	end
end)

function tdInsertValueIfNotExist(profile, value)
	if not profile or type(value) ~= "string" then return end
	value = Trim(value)
	if value == "" or PLACEHOLDER[value:lower()] then return end
	AddToList(GetProfile(profile), value)
end

function tdCreateDropDown(opt)
	if not opt or not opt.profile then return end
	local event = opt.event or "VARIABLES_LOADED"
	local func = opt.func or function() return true end
	local entry = {
		profile = opt.profile,
		func = func,
		short = opt.short,
		move = opt.move,
		click = opt.click,
		over = opt.over,
		hook = opt.hook,
		short_hook = opt.short_hook,
	}

	if fired[event] then
		TryCreate(entry)

		return
	end

	profiles[event] = profiles[event] or {}
	table.insert(profiles[event], entry)

	if not events[event] then
		f:RegisterEvent(event)
		events[event] = true
	end
end

tdCreateDropDownDirect = CreateDropDown
