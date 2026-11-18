local Settings = Settings;
local tostring = tostring;

local issecretvalue = issecretvalue;
local SecretPlaceholder = "|cffff7f00[受保护的错误信息(被暴雪安全机制隐藏)]|r";

local function BaudIsSecretValue(Value)
    if not issecretvalue then
        return false;
    end
    local ok, result = pcall(issecretvalue, Value);
    return ok and result == true;
end

local function BaudCleanString(Value)
    if Value == nil then
        return "";
    end
    if BaudIsSecretValue(Value) then
        return SecretPlaceholder;
    end
    if type(Value) == "string" then
        return Value;
    end
    local ok, str = pcall(tostring, Value);
    if ok and type(str) == "string" then
        return str;
    end
    return "";
end

local BaudErrorFrameOptionsCategory;
local CategoryByName = {};

local function BaudFindCategoryInList(categoryName, category)
	if type(category) ~= "table" then
		return nil;
	end
	local ok, name = pcall(category.GetName, category);
	if ok and name == categoryName then
		return category;
	end
	local subcategories = category.subcategories;
	if type(subcategories) == "table" then
		for _, subcategory in ipairs(subcategories) do
			local found = BaudFindCategoryInList(categoryName, subcategory);
			if found then
				return found;
			end
		end
	end
	return nil;
end

local function BaudGetCategoryByName(categoryName)
	if type(categoryName) ~= "string" then
		return nil;
	end

	local category = CategoryByName[categoryName];
	if category then
		return category;
	end

	local u1 = _G.U1GetSettingCategoryByName;
	if type(u1) == "function" then
		local ok, found = pcall(u1, categoryName);
		if ok and type(found) == "table" then
			return found;
		end
	end

	if SettingsPanel and SettingsPanel.GetCategoryList then
		local ok, list = pcall(SettingsPanel.GetCategoryList, SettingsPanel);
		if ok and type(list) == "table" and type(list.groups) == "table" then
			for _, group in ipairs(list.groups) do
				if type(group) == "table" and type(group.categories) == "table" then
					for _, cat in ipairs(group.categories) do
						local found = BaudFindCategoryInList(categoryName, cat);
						if found then
							return found;
						end
					end
				end
			end
		end
	end

	return nil;
end

local function BaudResolveCategoryID(categoryIDOrFrame)
	if categoryIDOrFrame == nil then
		return nil;
	end

	local kind = type(categoryIDOrFrame);
	if kind == "table" then
		if type(categoryIDOrFrame.GetID) == "function" then
			local ok, id = pcall(categoryIDOrFrame.GetID, categoryIDOrFrame);
			if ok and id ~= nil then
				return id;
			end
		end
		return categoryIDOrFrame.ID;
	elseif kind == "string" then
		local category = BaudGetCategoryByName(categoryIDOrFrame);
		if category then
			return BaudResolveCategoryID(category);
		end
		return nil;
	end

	return categoryIDOrFrame;
end

function BaudGetSettingCategoryIDByName(categoryName)
	local category = BaudGetCategoryByName(categoryName);
	if category then
		local id = BaudResolveCategoryID(category);
		if type(id) == "number" then
			return id;
		end
		return category;
	end

	local u1 = _G.U1GetSettingCategoryIDByName;
	if type(u1) == "function" then
		local ok, id = pcall(u1, categoryName);
		if ok then
			return id;
		end
	end

	return nil;
end

local PendingTarget;
local SettingsWatcher = CreateFrame("Frame");

function BaudOpenSettingsCategory(target, skipCombatCheck)
	local category, categoryID;
	if type(target) == "table" then
		category = target;
		categoryID = BaudResolveCategoryID(target);
	elseif type(target) == "string" then
		category = BaudGetCategoryByName(target);
		categoryID = category and BaudResolveCategoryID(category);
	else
		categoryID = target;
	end

	if categoryID == nil and category == nil then
		return false;
	end
	if not Settings or not Settings.OpenToCategory then
		return false;
	end

	if not skipCombatCheck and InCombatLockdown and InCombatLockdown() then
		PendingTarget = target;
		SettingsWatcher:RegisterEvent("PLAYER_REGEN_ENABLED");
		print("|cffffd200[错误提示增强]|r 战斗中无法打开设置面板，战斗结束后会自动为你打开。");
		return false;
	end

	if type(categoryID) == "number" then
		local ok = pcall(Settings.OpenToCategory, categoryID);
		if not ok then
			print("|cffffd200[错误提示增强]|r 打开设置面板失败：分类 ID 无效。");
		end
		return ok;
	end

	if category and SettingsPanel and SettingsPanel.SelectCategory then
		local ok = pcall(function()
			SettingsPanel:Open();
			SettingsPanel:SelectCategory(category);
		end);
		return ok;
	end

	return false;
end

SettingsWatcher:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_REGEN_ENABLED");
	local target = PendingTarget;
	PendingTarget = nil;
	if target ~= nil then
		BaudOpenSettingsCategory(target, true);
	end
end);

local InterfaceOptions_AddCategory = _G.InterfaceOptions_AddCategory;
if InterfaceOptions_AddCategory == nil then
	InterfaceOptions_AddCategory = function(frame, addOn, position)
		frame.OnCommit = frame.okay;
		frame.OnDefault = frame.default;
		frame.OnRefresh = frame.refresh;

		local category;
		if frame.parent then
			local parentName = type(frame.parent) == "table" and frame.parent.name;
			local parentCategory = parentName and CategoryByName[parentName];
			if parentCategory then
				category = Settings.RegisterCanvasLayoutSubcategory(parentCategory, frame, frame.name);
			end
		end

		if not category then
			category = Settings.RegisterCanvasLayoutCategory(frame, frame.name);
			Settings.RegisterAddOnCategory(category);
		end

		if category then
			CategoryByName[frame.name] = category;
			if frame.name == "错误提示配置" then
				BaudErrorFrameOptionsCategory = category;
			end
		end

		return category;
	end
	_G.InterfaceOptions_AddCategory = InterfaceOptions_AddCategory;
end

local InterfaceOptionsFrame_OpenToCategory = _G.InterfaceOptionsFrame_OpenToCategory;
if InterfaceOptionsFrame_OpenToCategory == nil then
	InterfaceOptionsFrame_OpenToCategory = function(categoryIDOrFrame)
		return BaudOpenSettingsCategory(categoryIDOrFrame);
	end
	_G.InterfaceOptionsFrame_OpenToCategory = InterfaceOptionsFrame_OpenToCategory;
end

function BaudErrorFrameOpenOptions()
	local category = BaudErrorFrameOptionsCategory or BaudGetCategoryByName("错误提示配置");
	if category then
		return BaudOpenSettingsCategory(category);
	end

	local categoryID = BaudGetSettingCategoryIDByName("错误提示配置");
	if categoryID == nil then
		print("|cffffd200[错误提示增强]|r 找不到设置分类，请确认插件已完整加载。");
		return false;
	end
	return BaudOpenSettingsCategory(categoryID);
end

    local LibBugGrabber = {  };
    local EmptyTable = {  };
    local Noop = function() end

    LibBugGrabber.RegisterCallback = Noop;
    LibBugGrabber.UnregisterCallback = Noop;
    LibBugGrabber.setupCallbacks = Noop;
    LibBugGrabber.StoreError = Noop;
    function LibBugGrabber:GetChatLink()
        return "";
    end
    LibBugGrabber.GetErrorByPlayerAndID = Noop;
    LibBugGrabber.GetErrorByID = Noop;
    function LibBugGrabber:GetErrorID(errorObject)
        return tostring(errorObject):sub(8);
    end
    LibBugGrabber.Reset = Noop;
    function LibBugGrabber:GetDB()
        return EmptyTable;
    end
    function LibBugGrabber:GetSessionId()
        return -1;
    end
    function LibBugGrabber:IsPaused()
        return false;
    end
    LibBugGrabber.HandleBugLink = Noop;

    _G.BugGrabber = LibBugGrabber

local GetAddOnMetadata = GetAddOnMetadata or C_AddOns.GetAddOnMetadata;

local BaudSafeEditBoxSetText;
do
    local secureCall = securecallfunction or securecall;
    function BaudSafeEditBoxSetText(editBox, text)
        if not editBox then return end
        text = BaudCleanString(text);
        local method = editBox.SetText;
        if method then
            local ok = pcall(secureCall, method, editBox, text);
            if not ok then
                pcall(method, editBox, "");
            end
        end
    end
end

local AddonName = ...
local SelectedError = 1;
local ErrorList = {};
local SoundTime = 0;
local QueueError = {};
local Config;
local ClearFocus = CreateFrame("EditBox");
ClearFocus:SetAutoFocus(nil);
ClearFocus:SetScript("OnEditFocusGained", function(self)
    self:ClearFocus();
end);

local DefaultSound = "sound\\doodad\\belltolltribal.ogg";

local CheckButtons = {
    {Text="重登录时不清除错误信息", SavedVar="SaveToVariable", Default=false},
    {Text="在聊天窗中显示错误信息", SavedVar="Messages", Default=false},
    {Text="显示'插件被阻止'的错误(安全污染)", SavedVar="Taint", Default=false},
    {Text="屏蔽聊天窗'插件导致界面行为失效'提示", SavedVar="Silent", Default=true},
    {Text="播放音效", SavedVar="PlaySound", Default=false},
};

local BlockedChatPatterns = {
    "导致界面行为失效",
    "界面行为失效",
    "只对暴雪的UI开放",
    "只對暴雪的UI開放",
    "has been blocked from an action",
    "tried to call the protected function",
    "only available to the Blizzard UI",
};

local function BaudIsBlockedChatText(Text)
    if type(Text) ~= "string" then
        return false;
    end
    for Index = 1, #BlockedChatPatterns do
        if Text:find(BlockedChatPatterns[Index], 1, true) then
            return true;
        end
    end
    return false;
end

local function BaudBlockedChatIsSilent(Text)
    if not Config or not Config.Silent then
        return false;
    end
    local ok, Blocked = pcall(BaudIsBlockedChatText, Text);
    return ok and Blocked;
end

local function BaudBlockedChatFilter(self, Event, Text)
    return BaudBlockedChatIsSilent(Text);
end

do
    local ChatFrameUtil = _G.ChatFrameUtil;
    local AddFilter = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or _G.ChatFrame_AddMessageEventFilter;
    if type(AddFilter) == "function" then
        pcall(AddFilter, "CHAT_MSG_SYSTEM", BaudBlockedChatFilter);
    end
end

local function BaudErrorFrameCreateLocalButton()
    local btn = WW:Button(nil,BaudErrorFrameEditBox):Size(36, 12):SetButtonFont(ChatFontSmall):SetAlpha(0.5)
    btn:GetFontString():SetJustifyH("RIGHT")
    btn:GetFontString():SetWidth(36)
    return btn;
end
local function BaudErrorFrameEditBoxUpdateLocal(self)
    local message = ErrorList[SelectedError]
    if message then
        BaudErrorFrameEditBox.TextShown = message.locals[self.i] or ""
        BaudSafeEditBoxSetText(BaudErrorFrameEditBox, BaudErrorFrameEditBox.TextShown);
    end
end
local function BaudErrorFrameEditBoxUpdate()
    local message = ErrorList[SelectedError]
    if message then
        BaudErrorFrameEditBox.TextShown = message.Error.."\nCount: "..message.Count.."\n\nCall Stack:"..message.Stack;
        if WW then
            local btns = BaudErrorFrameEditBox.btns
            if not btns then
                btns = {}
                BaudErrorFrameEditBox.btns = btns;
                btns[1] = BaudErrorFrameCreateLocalButton():TL("$parent", "TR", 0, -(13*2)):SetText("|cff00ff00[00]|r"):SetScript("OnClick", BaudErrorFrameEditBoxUpdate):un()
                btns[1].i = 0
            end
            local num = 1
            for i=1,#message.locals do
                if(message.locals[i])then
                    num=num+1
                    btns[num] = btns[num] or BaudErrorFrameCreateLocalButton():TOP(btns[num-1],"B",0,-1):SetScript("OnClick", BaudErrorFrameEditBoxUpdateLocal):un();
                    btns[num]:SetText(format("|cff00ff00[%d]|r", i))
                    btns[num].i = i
                end
            end
        end
    else
        BaudErrorFrameEditBox.TextShown = "";
    end
    BaudSafeEditBoxSetText(BaudErrorFrameEditBox, BaudErrorFrameEditBox.TextShown);
end

local function BaudErrorFrameShowError(Error)
    if Config.Messages and not BaudBlockedChatIsSilent(Error) then
        DEFAULT_CHAT_FRAME:AddMessage(Error,0.8,0.1,0.1);
    end
    if(GetTime() > SoundTime)and Config.PlaySound then
        pcall(PlaySoundFile, Config.Sound, "SFX");
        SoundTime = GetTime() + 1;
    end
end
local function BaudErrorFrameAdd(Error, Retrace)
    Error = BaudCleanString(Error);
    if Error == "" then return end
    if Error:find("StaticPopup%.lua:[0-9]+: bad argument #2 to 'SetFormattedText' %(number expected, got nil%)") then return end
    if Error:find("SetPoint would result in anchor family connection") then return end
    if Error:find(": bad argument #%d+ to '[%?%a]+' %(Usage: self:SetText%(text%)%. Secret values") then return end
    for Key, Value in pairs(ErrorList)do
        if(Value.Error==Error)then
            if(Value.Count < 99)then
                Value.Count = Value.Count + 1;
                BaudErrorFrameEditBoxUpdate();
            end
            return;
        end
    end
    if Config then
        BaudErrorFrameShowError(Error);
    else
        tinsert(QueueError, Error);
    end

    local error = {Error=Error, Count=1, Stack="", locals={} }
    tinsert(ErrorList, error);

    local ok, stack = pcall(debugstack, Retrace);
    if ok then
        error.Stack = "\n"..stack;
        for i=Retrace, 100 do
            local ok2, info = pcall(debuglocals, i);
            if ok2 and info and #info>0 then
                error.locals[i-Retrace+1] = info;
            end
        end
        local line = 0;
        error.Stack = error.Stack:gsub("\n", function()
            line = line + 1;
            return error.locals[line] and "\n["..line.."] " or "\n";
        end);
    else
        error.Stack = "\n[调用堆栈获取受限]";
    end

    if BaudErrorFrameMinimapCount then
        BaudErrorFrameMinimapCount:SetText(#ErrorList - (BaudErrorFrame.lastCount or 0));
    end

    if LibDBIcon10_BaudErrorFrame then
        LibDBIcon10_BaudErrorFrame:Show();
    end
    BaudErrorFrameScrollBar_Update();
end
local function BaudErrorFrameHandler(Error)
    BaudErrorFrameAdd(Error,4);
end

local function BaudErrorFrameMinimapButton_OnClick(self, button)
    if(button=="LeftButton")then
        BaudErrorFrame:Show();
        GameTooltip:Hide();
    else
        BaudErrorFrameOpenOptions();
    end
end
local function BaudErrorFrameMinimapButton_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT");
    GameTooltip:AddLine("错误提示增强");
    GameTooltip:AddLine("左键点击查看错误",1,1,1);
    GameTooltip:AddLine("右键点击打开配置",1,1,1);
    GameTooltip:AddLine("按住鼠标左键可拖动",1,1,1);
    GameTooltip:Show();
end
local function BaudErrorFrameMinimapButton_OnLeave(self)
    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide();
    end
end
local function BaudErrorFrameMinimapButton_Create()
    local ldb = LibStub("LibDataBroker-1.1"):NewDataObject(AddonName, {
        type = "launcher",
        label = "错误提示增强",
        icon = "Interface\\Buttons\\UI-MicroButton-MainMenu-Up",
        iconCoords = {0.09375+0.05, 0.90625+0.05, 0.46875, 0.859375},
        OnClick = BaudErrorFrameMinimapButton_OnClick,
        OnEnter = BaudErrorFrameMinimapButton_OnEnter,
        OnLeave = BaudErrorFrameMinimapButton_OnLeave,
    })
    LibStub("LibDBIcon-1.0"):Register("BaudErrorFrame", ldb, BaudErrorFrameConfig);

    local count = LibDBIcon10_BaudErrorFrame:CreateFontString("BaudErrorFrameMinimapCount", "OVERLAY", "GameFontRedSmall")
    count:SetPoint("CENTER", -1, 2)
    count:SetTextColor(0, 1, 0)
end

local EventFuncs;
EventFuncs = {
    ADDON_LOADED = function(addon)
        if addon == AddonName then
            pcall(C_CVar.SetCVar, "scriptErrors", "0");
            Config = BaudErrorFrameConfig;
            if(type(Config)~="table")then
                Config = {
                    PlaySound = false,
                    Messages = false,
                    Taint = false,
                    minimapPos = 322.5,
                    SaveToVariable = false,
                };
                BaudErrorFrameConfig = Config;
            end
            if Config.SaveToVariable then
                ErrorList = Config.ErrorList;
                if type(ErrorList) ~= 'table' then
                    ErrorList = {  };
                    Config.ErrorList = ErrorList;
                end
            else
                Config.ErrorList = nil;
            end
            pcall(BaudErrorFrameMinimapButton_Create);
            if(Config.Sound == nil)then
                Config.Sound = BaudErrorFrameSound or DefaultSound;
            end
            if BaudErrorFrameSoundEditBox then
                BaudErrorFrameSoundEditBox:SetText(Config.Sound);
                BaudErrorFrameSoundEditBox:SetCursorPosition(0);
                BaudErrorFrameSoundEditBox:SetScript("OnChar", function(self)
                    Config.Sound = self:GetText();
                end);
            end

            for Key, Value in ipairs(CheckButtons)do
                if(Config[Value.SavedVar]==nil)then
                    Config[Value.SavedVar] = Value.Default;
                end
                if Value.Button then
                    Value.Button:SetChecked(Config[Value.SavedVar]);
                end
            end

            for Key, Value in ipairs(QueueError)do
                BaudErrorFrameShowError(Value);
            end
            QueueError = nil;

            EventFuncs.ADDON_LOADED = nil
            BaudErrorFrame:UnregisterEvent("ADDON_LOADED")
        end
    end,

    ADDON_ACTION_BLOCKED = function(AddOn, FuncName)
        if Config and Config.Taint then
            BaudErrorFrameAdd(format("插件[%s]对接口'%s'的调用导致界面行为失效", tostring(AddOn), tostring(FuncName)), 4);
        end
    end,

    MACRO_ACTION_BLOCKED = function(FuncName)
        if Config and Config.Taint then
            BaudErrorFrameAdd(format("宏代码对接口'%s'的调用导致界面行为失效", tostring(FuncName)), 4);
        end
    end,

    ADDON_ACTION_FORBIDDEN = function(AddOn,FuncName)
        if Config and Config.Taint then
            BaudErrorFrameAdd(format("插件[%s]试图调用接口'%s'，该功能只对暴雪的UI开放。", tostring(AddOn), tostring(FuncName)), 4);
        end
    end,

    MACRO_ACTION_FORBIDDEN = function(FuncName)
        if Config and Config.Taint then
            BaudErrorFrameAdd(format("宏代码试图调用接口'%s'，该功能只对暴雪的UI开放。", tostring(FuncName)), 4);
        end
    end,

};

function BaudErrorFrame_OnLoad(self)
    tinsert(UISpecialFrames, self:GetName());
    self:RegisterForDrag("LeftButton");
    self:RegisterForClicks("LeftButtonUp","RightButtonUp");
    self:SetScript("OnClick", function()
        ClearFocus:SetFocus();
    end);

    for Key, Value in pairs(EventFuncs)do
        self:RegisterEvent(Key);
    end
    self:SetScript("OnEvent", function(self, event, ...)
        local func = EventFuncs[event];
        if func then
            func(...);
        end
    end);
    if seterrorhandler then
        seterrorhandler(BaudErrorFrameHandler);
    end
    hooksecurefunc("StaticPopup_Show", function(which, arg1, arg2, data)
        if which == "ADDON_ACTION_FORBIDDEN" or which == "MACRO_ACTION_FORBIDDEN" then
            StaticPopup_Hide(which);
        end
    end);

    UIParent:UnregisterEvent("MACRO_ACTION_BLOCKED");
    UIParent:UnregisterEvent("ADDON_ACTION_BLOCKED");
    UIParent:UnregisterEvent("MACRO_ACTION_FORBIDDEN");
    UIParent:UnregisterEvent("ADDON_ACTION_FORBIDDEN");

    self:SetResizable(true);
    self:SetResizeBounds(400,300,UIParent:GetWidth()-100,UIParent:GetHeight()-100);
    local btn = CreateFrame("Button", "$parentResizeButton", self);
    btn:SetSize(16, 16);
    btn:SetPoint("BOTTOMRIGHT", -4, 5);
    btn:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up");
    btn:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight");
    btn:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down");
    btn:SetScript("OnMouseDown", function(self) self:GetParent():StartSizing("BOTTOMRIGHT") end);
    btn:SetScript("OnMouseUp", function(self)
        BaudErrorFrame:StopMovingOrSizing();
        BaudErrorFrameEditBox:SetWidth(BaudErrorFrameDetailScrollFrame:GetWidth()-48)
        BaudErrorFrame:SetUserPlaced(false)
    end);
end
function BaudErrorFrame_OnShow(self)
    if BaudErrorFrameMinimapCount then
        BaudErrorFrameMinimapCount:SetText("");
    end
    BaudErrorFrame.lastCount = #ErrorList;
    PlaySound(SOUNDKIT and SOUNDKIT.GS_TITLE_OPTION_EXIT or "gsTitleOptionExit");
    self:ClearAllPoints();
    self:SetPoint("CENTER");
    BaudErrorFrameScrollBar_Update();
end
function BaudErrorFrame_OnHide(self)
    PlaySound(SOUNDKIT and SOUNDKIT.GS_TITLE_OPTION_EXIT or "gsTitleOptionExit");
end
function BaudErrorFrameEntry_OnClick(self)
    SelectedError = self:GetID();
    BaudErrorFrameScrollBar_Update();
    BaudErrorFrameDetailScrollFrameScrollBar:SetValue(0);
end
function BaudErrorFrameClearButton_OnClick(self)
    ErrorList = {};
    if Config and Config.SaveToVariable then
        Config.ErrorList = ErrorList;
    end
    BaudErrorFrame.lastCount = 0;
    if BaudErrorFrameMinimapCount then
        BaudErrorFrameMinimapCount:SetText("");
    end
    self:GetParent():Hide();
end
function BaudErrorFrameScrollBar_Update()
    if not BaudErrorFrame:IsShown()then
        return;
    end
    local Index, Button, ButtonText, Text;

    local Frame = BaudErrorFrameListScrollBox;
    local FrameName = Frame:GetName();
    local ScrollBar = _G[FrameName.."ScrollBar"];
    local Highlight = _G[FrameName.."Highlight"];
    local Total = #ErrorList;
    FauxScrollFrame_Update(ScrollBar,Total,Frame.Entries,16);
    Highlight:Hide();
    for Line = 1, Frame.Entries do
        Index = Line + FauxScrollFrame_GetOffset(ScrollBar);
        Button = _G[FrameName.."Entry"..Line];
        ButtonText = _G[FrameName.."Entry"..Line.."Text"];
        if(Index <= Total)then
            Button:SetID(Index);
            ButtonText:SetText(BaudCleanString(ErrorList[Index].Error));
            Button:Show();
            if(Index==SelectedError)then
                Highlight:SetPoint("TOP",Button);
                Highlight:Show();
            end
        else
            Button:Hide();
        end
    end
    BaudErrorFrameEditBoxUpdate();
end
function BaudErrorFrameEditBox_OnTextChanged(self)
    local ok, same = pcall(function() return self:GetText() == self.TextShown end);
    if not ok or not same then
        BaudSafeEditBoxSetText(self, self.TextShown);
        pcall(self.ClearFocus, self);
        return;
    end
    BaudErrorFrameDetailScrollFrame:UpdateScrollChildRect();
end
function BaudErrorFrameOptions_OnLoad(self)
    local Text = self:CreateFontString(nil, "BACKGROUND", "GameFontNormalSmall");
    Text:SetPoint("BOTTOMRIGHT",-13,13);
    Text:SetText("Version "..GetAddOnMetadata(AddonName,"Version"));

    self.name = "错误提示配置";
    self.default = function()
        for Key, Value in ipairs(CheckButtons)do
            Config[Value.SavedVar] = Value.Default;
            Value.Button:SetChecked(Value.Default);
        end
        Config.Sound = DefaultSound;
        ClearFocus:SetFocus();
        BaudErrorFrameSoundEditBox:SetText(Config.Sound);
        BaudErrorFrameSoundEditBox:SetCursorPosition(0);
    end

    local category = InterfaceOptions_AddCategory(self);
    BaudErrorFrameOptionsCategory = category or BaudErrorFrameOptionsCategory or CategoryByName[self.name];

    SlashCmdList["BaudErrorFrame"] = function()
        BaudErrorFrameOpenOptions();
    end
    SLASH_BaudErrorFrame1 = "/bauderrorframe";
    SLASH_BaudErrorFrame2 = "/bauderror";

    local Func = function(self)
        Config[self.SavedVar] = self:GetChecked() and true or false;
        if self:GetChecked()then
            PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or "igMainMenuOptionCheckBoxOn");
        else
            PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF or "igMainMenuOptionCheckBoxOff");
        end
        ClearFocus:SetFocus();
    end
    for Key, Value in ipairs(CheckButtons)do
        local Button = CreateFrame("CheckButton", "BaudErrorFrameCheck"..Key, self, "OptionsCheckButtonTemplateBaud");
        Value.Button = Button;
        Button.SavedVar = Value.SavedVar;
        _G[Button:GetName().."Text"]:SetText(Value.Text);
        Button:SetPoint("TOPLEFT", 25, -25 * Key);
        Button:SetScript("OnClick", Func);
    end
end
function BaudErrorFrameTestSound()
    if Config and Config.Sound then
        PlaySoundFile(Config.Sound, "SFX");
    end
    ClearFocus:SetFocus();
end