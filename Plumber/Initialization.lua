local VERSION_TEXT = "1.9.7 c";
local VERSION_DATE = 1792900000;


local addonName, addon = ...

local L = {};       
local API = {};     
local DB;
local DB_PC;        

PlumberGlobals = {};

addon.L = L;
addon.API = API;
addon.VERSION_TEXT = VERSION_TEXT;


local EL = CreateFrame("Frame");

local CallbackRegistry = {};
CallbackRegistry.events = {};
addon.CallbackRegistry = CallbackRegistry;

local tinsert = table.insert;
local tremove = table.remove;
local type = type;
local ipairs = ipairs;

do  

	function CallbackRegistry:Register(event, func, owner)
		if not self.events[event] then
			self.events[event] = {};
		end

		local callbackType;

		if type(func) == "string" then
			callbackType = 2;
		else
			callbackType = 1;
		end

		tinsert(self.events[event], {callbackType, func, owner})
	end
	CallbackRegistry.RegisterCallback = CallbackRegistry.Register;

	function CallbackRegistry:Trigger(event, ...)
		if self.events[event] then
			for _, cb in ipairs(self.events[event]) do
				if cb[1] == 1 then
					if cb[3] then
						cb[2](cb[3], ...);
					else
						cb[2](...);
					end
				else
					cb[3][cb[2]](cb[3], ...);
				end
			end
		end
	end

	function CallbackRegistry:RegisterSettingCallback(dbKey, func, owner)
		self:Register("SettingChanged."..dbKey, func, owner);
	end

	function CallbackRegistry:UnregisterCallback(event, callback, owner)
		if not owner then return end;

		if self.events[event] then
			local callbacks = self.events[event];
			local i = 1;
			local cb = callbacks[i];

			if type(callback) == "string" then
				while cb do
					if cb[1] == 2 and cb[2] == callback and cb[3] == owner then
						tremove(callbacks, i);
					else
						i = i + 1;
					end
					cb = callbacks[i];
				end
			else
				while cb do
					if cb[1] == 1 and cb[2] == callback and cb[3] == owner then
						tremove(callbacks, i);
					else
						i = i + 1;
					end
					cb = callbacks[i];
				end
			end
		end
	end

	function CallbackRegistry:UnregisterCallbackOwner(event, owner)
		if not owner then return end;

		if self.events[event] then
			local callbacks = self.events[event];
			local i = 1;
			local cb = callbacks[i];
			while cb do
				if cb[3] == owner then
					tremove(callbacks, i);
				else
					i = i + 1;
				end
				cb = callbacks[i];
			end
		end
	end

	function CallbackRegistry:WipeCallbacksForEvent(event)
		self.events[event] = nil;
	end
end


local function GetDBValue(dbKey)
	return DB[dbKey]
end
addon.GetDBValue = GetDBValue;

local function SetDBValue(dbKey, value, userInput)
	if DB then
		DB[dbKey] = value;
		addon.CallbackRegistry:Trigger("SettingChanged."..dbKey, value, userInput);
	end
end
addon.SetDBValue = SetDBValue;

local function GetDBBool(dbKey)
	return DB[dbKey] == true
end
addon.GetDBBool = GetDBBool;

local function FlipDBBool(dbKey)
	SetDBValue(dbKey, not GetDBBool(dbKey), true);
end
addon.FlipDBBool = FlipDBBool;


local function GetPersonalData(dbKey)
	return DB_PC[dbKey]
end
addon.GetPersonalData = GetPersonalData;

local function SetPersonalData(dbKey, value, userInput)
	DB_PC[dbKey] = value;
end
addon.SetPersonalData = SetPersonalData;

local function GetValidOptionChoice(optionsTbl, dbKey)
	local index = GetDBValue(dbKey);
	if not (index and optionsTbl[index]) then
		index = 1;
	end
	return optionsTbl[index]
end
addon.GetValidOptionChoice = GetValidOptionChoice;


local DefaultValues = {
	AutoJoinEvents = true,
	BackpackItemTracker = true,
		HideZeroCountItem = true,
		ConciseTokenTooltip = true,
		TrackItemUpgradeCurrency = true,
		TrackHolidayItem = true,
		TrackerBarInsideSeparateBag = false,
	GossipFrameMedal = true,
	EmeraldBountySeedList = true,       
	WorldMapPinSeedPlanting = true,     
	AlternativePlayerChoiceUI = true,   
	HandyLockpick = true,               
	Technoscryers = true,               
	PlayerChoiceFrameToken = true,      
	ExpansionLandingPage = true,        
	Delves_Dashboard = true,            
	Delves_SeasonProgress = true,       
	Delves_Automation = true,           
	WoWAnniversary = true,              
		VotingResultsExpanded = true,
	BlizzFixFishingArtifact = true,     
    QuestItemDestroyAlert = false,       --Show related quest info when destroying a quest-starting item，lnui
	SpellcastingInfo = false,           
	ChatOptions = true,                 
	NameplateWidget = true,             
    PartyInviterInfo = true,           --Show the inviter's level and class，lnui
		PartyInviter_Race = false,
		PartyInviter_Faction = false,
    PlayerTitleUI = true,              --Add search box and filter to TitleManagerPane，lnui
	Plunderstore = true,
		Plunderstore_HideCollected = true,
	BlizzardSuperTrack = false,         
	ProfessionsBook = true,             
	EditModeShowPlumberUI = true,
	SoftTargetName = false,             
		SoftTarget_TextOutline = false,
		SoftTarget_FontSize = 2,
		SoftTarget_IconSize = 2,
		SoftTarget_CastBar = true,
		SoftTarget_Objectives = false,
		SoftTarget_House_HideIcon = false,
		SoftTarget_House_HideName = false,
	AppearanceTab = false,              
		AppearanceTab_ModelCount = 1,
	ItemUpgradeUI = true,
	HolidayDungeon = true,              
	StaticPopup_Confirm = true,         
    QueueStatus = true,                --Add a progress bar to LFG Eye，lnui
		QueueStatus_ShowTime = false,   
		QueueStatus_TextPosition = 1,   
	InstanceDifficulty = false,         
	TransmogChatCommand = false,        
	CraftSearchExtended = false,        
	SourceAchievementLink = true,       
	TransmogOutfitSelect = true,        
	CatalystUI = true,					
	HuntTable = true,					
	PreyQuestSuperTrack = true,			
	TransmogRaestorePending = true,		
		TransmogRaestorePending_AlwaysMoveChanges = false,

	TooltipChestKeys = true,            
	TooltipRepTokens = true,            
	TooltipSnapdragonTreats = true,     
	TooltipItemReagents = false,        
	TooltipProfessionKnowledge = true,  
	TooltipDelvesItem = true,           
	TooltipItemQuest = true,            
	TooltipTransmogEnsemble = true,     
	TooltipRichSoil = true,             
	TooltipVendorLocation = false,		


    BossBanner_MasterSwitch = true,--lnui
		BossBanner_HideLootWhenSolo = true,
		BossBanner_ValuableItemOnly = true,


	NewExpansionLandingPage = true,
		LandingPage_Activity_HideCompleted = true,
		LandingPage_Raid_CollapsedAchievement = false,
		LandingPage_AdvancedTooltip = true,

		LandingButton_ShowButton = true,
        LandingButton_Unaffected = true,--lnui
		LandingButton_PrimaryUI = 1,
		LandingButton_SmartExpansion = false,
		LandingButton_ReduceSize = false,
		LandingButton_DarkColor = false,
        LandingButton_HideWhenIdle = true,--lnui
		LaLandingPage_DefaultExpansion = 12,  -- 默认选中 Midnight，lnui
		LandingButton_UseLibDBIcon_NoBorder = true, 



	LootUI = false,
		LootUI_FontSize = 12,
		LootUI_FadeDelayPerItem = 0.25,
		LootUI_ItemsPerPage = 6,
		LootUI_BackgroundAlpha = 0.5,
		LootUI_ShowItemCount = false,
		LootUI_NewTransmogIcon = true,
		LootUI_UseCustomColor = false,
		LootUI_GrowUpwards = false,
		LootUI_CombineItem = true,
		LootUI_LowFrameStrata = false,
		LootUI_HideTitle = false,
		LootUI_ShowReputation = false,
		LootUI_ShowAllMoneyChange = false,
		LootUI_ShowAllCurrencyChange = false,
		LootUI_ReplaceDefaultAlert = false,
		LootUI_ForceAutoLoot = true,
		LootUI_LootUnderMouse = false,
		LootUI_UseHotkey = true,
		LootUI_HotkeyName = "E",

	FastLoot = false,					
		FastLoot_Speed = 2,				



	WorldMapPin_PlayerPing = false,


	BlizzFixEventToast = true,          
    MerchantPrice = true,              --Merchant Price (Alt Currency) Overview, gray insufficient items，lnui


	Navigator_MasterSwitch = true,      
		Navigator_Dreamseed = false,


	TalkingHead_MasterSwitch = false,
		TalkingHead_FontSize = 100,         
		TalkingHead_InstantText = false,
		TalkingHead_TextOutline = false,
		TalkingHead_HideInInstance = false,
		TalkingHead_HideWorldQuest = false,
		TalkingHead_BelowWorldMap = false,


		QuickSlotHighContrastMode = false,
		quickslotFromRadian = 0,


		SpellFlyout_CloseAfterClick = true,
		SpellFlyout_SingleRow = false,
		SpellFlyout_HideUnusable = false,
		SpellFlyout_UpdateFrequently = false,


	LegionRemix = true,
		LegionRemix_TraitSubIconStyle = 3,  
		LegionRemix_AutoUpgrade = true,
		LegionRemix_PaperDollTraitDetail = false,
	LegionRemix_HideWorldTier = true,
	LegionRemix_LFGSpam = true,


	EnableNewByDefault = false,             
	SettingsPanel_AutoShowChangelog = false,
	SettingsPanel_ChangelogFontSize = 1,


	DecorModelScaleRef = true,
		DecorModelScaleRef_ShowBanana = false,
	Housing_Macro = true,
	Housing_DecorHover = true,
		Housing_DecorHover_EnableDupe = true,
		Housing_DecorHover_DuplicateKey = 2,    
	Housing_CustomizeMode = true,
	Housing_Clock = true,
		Housing_Clock_AnalogClock = true,
	TooltipDyeDeez = true,                  
	Housing_CatalogSearch = false,
	Housing_ItemAcquiredAlert = true,       
	Housing_HouseList = true,


	NameplateQuest = false,
		NameplateQuest_IconSize = 2,
		NameplateQuest_ShowPartyQuest = false,
		NameplateQuest_ShowTargetProgress = false,
		NameplateQuest_ShowProgressOnHover = false,
		NameplateQuest_ShowProgressOnKeyPress = false,
			NameplateQuest_ShowProgressModifierKey = "ALT",
		NameplateQuest_WidgetOffsetX = 0,
		NameplateQuest_WidgetOffsetY = 0,
		NameplateQuest_ProgressFormat = 1,
		NameplateQuest_ProgressShowIcon = false,
		NameplateQuest_TextOutline = true,


	BreakTime = false,
		BreakTime_Cycle = 30,
		BreakTime_Rest = 5,
		BreakTime_Delay = 5,
		BreakTime_FlashTaskbar = false,
		BreakTime_DNDCombat = true,
		BreakTime_DNDInstances = false,




};


local NeverEnableByDefault = {
	AppearanceTab = true,
	NameplateQuest = true,
	BreakTime = true,
};


local function LoadDatabase()
	PlumberDB = PlumberDB or {};
	PlumberStorage = PlumberStorage or {};
	PlumberDB_PC = PlumberDB_PC or {};

	DB = PlumberDB;
	DB_PC = PlumberDB_PC;

	local alwaysEnableNew = DB.EnableNewByDefault or false;
	local newDBKeys = {};

	CallbackRegistry:Trigger("DBPreload", DB);

	for dbKey, value in pairs(DefaultValues) do
		if DB[dbKey] == nil then
			DB[dbKey] = value;
			if alwaysEnableNew and type(value) == "boolean" and not NeverEnableByDefault[dbKey] then
				newDBKeys[dbKey] = true;
			end
		end
	end

	for dbKey, value in pairs(DB) do
		CallbackRegistry:Trigger("SettingChanged."..dbKey, value);
	end

	if not DB.installTime or type(DB.installTime) ~= "number" then
		DB.installTime = VERSION_DATE;
	end

	if DB.lastVersionTime then
		if (VERSION_DATE - 1 > DB.lastVersionTime) and DB.SettingsPanel_AutoShowChangelog then
			CallbackRegistry:Trigger("ShowChangelog");
		end
	end
	DB.lastVersionTime = VERSION_DATE;

	DefaultValues = nil;

	CallbackRegistry:Trigger("NewDBKeysAdded", newDBKeys);
	CallbackRegistry:Trigger("DBLoaded", DB);

	CallbackRegistry:WipeCallbacksForEvent("DBPreload");
	CallbackRegistry:WipeCallbacksForEvent("NewDBKeysAdded");
	CallbackRegistry:WipeCallbacksForEvent("DBLoaded");
end


EL:RegisterEvent("ADDON_LOADED");
EL:RegisterEvent("PLAYER_ENTERING_WORLD");
EL:RegisterEvent("PLAYER_LOGOUT");
EL:RegisterEvent("LOADING_SCREEN_DISABLED");

EL:SetScript("OnEvent", function(self, event, ...)
	if event == "ADDON_LOADED" then
		local name = ...
		if name == addonName then
			self:UnregisterEvent(event);
			LoadDatabase();
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent(event);
		local seasonID = API.GetTimerunningSeason();
		if seasonID and seasonID > 0 then
			CallbackRegistry:Trigger("TimerunningSeason", seasonID);
		end
		addon.ControlCenter:InitializeModules();


		local isInitialLogin = ...

		local lastLoginTime = time();

		if type(DB.lastLogoutTime) ~= "number" then
			DB.lastLogoutTime = nil;
		end

		if type(DB.lastLoginTime) ~= "number" then
			DB.lastLoginTime = lastLoginTime;
		end

		if (not DB.lastLogoutTime) or (lastLoginTime > DB.lastLogoutTime + 600) then
			DB.lastLoginTime = lastLoginTime;
			CallbackRegistry:Trigger("NewGameSessionBegin");
		end

	elseif event == "PLAYER_LOGOUT" then
		DB.lastLogoutTime = time();

	elseif event == "LOADING_SCREEN_DISABLED" then
		self:QueueEvent(event);
	end
end);

function EL:OnUpdate(elapsed)
	self.t = self.t + elapsed;
	if self.t > 2 then
		self.t = nil;
		self:SetScript("OnUpdate", nil);
		if self.eventQueue then
			local tbl = self.eventQueue;
			self.eventQueue = nil;
			for event in pairs(tbl) do
				CallbackRegistry:Trigger(event);
			end
		end
	end
end

function EL:QueueEvent(event)
	if not self.eventQueue then
		self.eventQueue = {};
	end
	self.eventQueue[event] = true;
	self.t = 0;
	self:SetScript("OnUpdate", self.OnUpdate);
end


do
	local currentToCVersion = select(4, GetBuildInfo());
	if not currentToCVersion then
		print("API Changed: GetBuildInfo()")
		currentToCVersion = 999999;
	end
	currentToCVersion = tonumber(currentToCVersion);

	local function IsToCVersionEqualOrNewerThan(targetVersion)
		return currentToCVersion >= targetVersion
	end
	addon.IsToCVersionEqualOrNewerThan = IsToCVersionEqualOrNewerThan;

	local game = C_AddOns.GetAddOnMetadata(addonName, "X-GameType");

	addon.IS_FOREVER = game == "Camelot" or WOW_PROJECT_ID == WOW_PROJECT_CAMELOT;
	addon.IS_MISTS = game == "Mists" or WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC;
	addon.IS_RETAIL = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE;

	addon.IS_MODERN = addon.IS_RETAIL or addon.IS_FOREVER;
	addon.IS_CLASSIC = not addon.IS_MODERN;

	addon.IS_12_1_0 = IsToCVersionEqualOrNewerThan(120100);


	function addon.GetLastLoginTime()
		return DB.lastLoginTime or time()
	end
end
