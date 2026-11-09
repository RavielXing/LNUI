
local MOD_NAME = ...;
local tt = CreateFrame("Frame", MOD_NAME, UIParent, BackdropTemplateMixin and "BackdropTemplate");
tt:Hide();

local LibDataBroker = LibStub:GetLibrary("LibDataBroker-1.1");
local LibDBIcon = LibStub:GetLibrary("LibDBIcon-1.0");
local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local original_FormatNumber = LibFroznFunctions.FormatNumber
local numberAbbrevOptions -- LNui优化: 原为全局变量(泄漏到_G)，改为local upvalue避免命名空间污染

function LibFroznFunctions:FormatNumber(number, abbreviate, numberIsSecretValue)
    local realNumber = tonumber(number);

    if (abbreviate) then
        local BILLION_NUMBER = 10^8;

        if (numberIsSecretValue) or (self:IsSecretValue(number)) then
            if (not numberAbbrevOptions) then
                numberAbbrevOptions = {
                    config = CreateAbbreviateConfig({
                        [1] = {
                            breakpoint = BILLION_NUMBER,
                            abbreviation = LOCALE_zhCN and "亿" or "億",
                            significandDivisor = BILLION_NUMBER / 100,
                            fractionDivisor = 100,
                            abbreviationIsGlobal = false
                        },
                        [2] = {
                            breakpoint = 10000,
                            abbreviation = LOCALE_zhCN and "万" or "萬",
                            significandDivisor = 100,
                            fractionDivisor = 100,
                            abbreviationIsGlobal = false
                        },
                        [3] = {
                            breakpoint = 0.1,
                            abbreviation = "",
                            significandDivisor = 1,
                            fractionDivisor = 1,
                            abbreviationIsGlobal = false
                        }
                    })
                };
            end

            return AbbreviateNumbers(realNumber, numberAbbrevOptions);
        else
            local absRealNumber = math.abs(realNumber);
            local abbreviatedRealNumber, abbreviatedFormat;

            if (absRealNumber >= BILLION_NUMBER) then
                abbreviatedFormat = LOCALE_zhCN and "0.1f亿" or "0.1f億";
                abbreviatedRealNumber = realNumber / BILLION_NUMBER;
            elseif (absRealNumber >= 10000) then
                abbreviatedFormat = LOCALE_zhCN and "%.0f万" or "%.0f萬";
                abbreviatedRealNumber = realNumber / 10000;
            else
                abbreviatedFormat = "%.0f";
                abbreviatedRealNumber = realNumber;
            end

            return string.format(abbreviatedFormat, abbreviatedRealNumber);
        end
    end

    return BreakUpLargeNumbers(realNumber);
end


local configDb, cfg;

local TT_DefaultConfig = {
	left = nil,  
	top = nil,   
	
	optionsLeft = nil,    
	optionsBottom = nil,  
	
	version_TipTac_Config = nil,  
	
	showMinimapIcon = true,
	minimapConfig = {},  
	gttScale = 1,
	
	showUnitTip = true,
	showStatus = true,
	showTargetedBy = true,
	showPlayerGender = false,
	showCurrentUnitSpeed = true,
	showMythicPlusDungeonScore = true,
	mythicPlusDungeonScoreFormat = "both",
	showMythicPlusForcesFromMDT = true,
	showMount = true,
	showMountCollected = true,
	showMountIcon = true,
	showMountText = true,
	showMountSpeed = true,
	showMountSourceIfNotCollected = true,
	showMountSource = false,
	showMountLore = false,
	nameType = "title",
	showRealm = "show",
	showTarget = "last",
	targetYouText = "|CFFFF0000<<你>>", --LNui
	showGuild = true,
	showGuildRealm = "show",
	showGuildRank = true,
	guildRankFormat = "both",
	showGuildMemberNote = true,
	showGuildOfficerNote = true,
	showPlayerLocation = "mapAndZoneAndSubzone",
	showPlayerLocationOnlyForeignMap = true,
	showBattlePetTip = true,
	hidePvpText = true,
	hideSpecializationAndClassText = true,
	hideRightClickForFrameSettingsTextInUnitTip = true,
	highlightTipTacDeveloper = true, 
	
	enableColorName = true,
	colorName = { HIGHLIGHT_FONT_COLOR:GetRGBA() }, 
	colorNameByReaction = true,
	colorNameByClass = true,--lnui
	
	colorGuild = { 0, 0.5, 0.8, 1 },
	colorSameGuild = { 1, 0.2, 1, 1 },
	colorGuildByReaction = true,
	
	colorRace = { HIGHLIGHT_FONT_COLOR:GetRGBA() }, 
	colorLevel = { 0.8, 0.8, 0.8, 1 }, 
	
	factionText = true,
	enableColorFaction = false,
	colorFactionAlliance = { PLAYER_FACTION_COLOR_ALLIANCE:GetRGBA() },
	colorFactionHorde = { PLAYER_FACTION_COLOR_HORDE:GetRGBA() },
	colorFactionNeutral = { HIGHLIGHT_FONT_COLOR:GetRGBA() }, 
	colorFactionOther = { HIGHLIGHT_FONT_COLOR:GetRGBA() }, 
	
	classColoredBorder = true,
	
	enableCustomClassColors = false,
	colorCustomClassWarrior = {},      
	colorCustomClassPaladin = {},      
	colorCustomClassHunter = {},       
	colorCustomClassRogue = {},        
	colorCustomClassPriest = {},       
	colorCustomClassDeathknight = {},  
	colorCustomClassShaman = {},       
	colorCustomClassMage = {},         
	colorCustomClassWarlock = {},      
	colorCustomClassMonk = {},         
	colorCustomClassDruid = {},        
	colorCustomClassDemonhunter = {},  
	colorCustomClassEvoker = {},       
	
	reactColoredBorder = false,
	reactIcon = false,
	
	reactText = false,
	colorReactText = { HIGHLIGHT_FONT_COLOR:GetRGBA() }, 
	reactColoredText = true,
	
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.tapped] = { 0.75, 0.75, 0.75, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.hostile] = { 1, 0, 0, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.caution] = { 1, 0.5, 0, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.neutral] = { 1, 1, 0, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyPlayer] = { 0.15, 0.76, 0.92, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyPvPPlayer] = { 0, 1, 0, 1},
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyNPC] = { 0, 0.76, 0, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.honoredNPC] = { 0, 0.76, 0.36, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.reveredNPC] = { 0, 0.76, 0.56, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.exaltedNPC] = { 0, 0.76, 0.76, 1 },
	["colorReactText" .. LFF_UNIT_REACTION_INDEX.dead] = { 0.5, 0.5, 0.5, 1 },
	
	reactColoredBackdrop = false,
	
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.tapped] = { 0.2, 0.2, 0.2, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.hostile] = { 0.3, 0, 0, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.caution] = { 0.3, 0.15, 0, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.neutral] = { 0.3, 0.3, 0, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyPlayer] = { 0, 0.2, 0.3, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyPvPPlayer] = { 0, 0.3, 0, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyNPC] = { 0, 0.2, 0, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.honoredNPC] = { 0, 0.2, 0.1, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.reveredNPC] = { 0, 0.2, 0.15, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.exaltedNPC] = { 0, 0.2, 0.2, 1 },
	["colorReactBack" .. LFF_UNIT_REACTION_INDEX.dead] = { 0.1, 0.1, 0.1, 1 },
	
	enableBackdrop = true,
	tipBackdropBG = "Interface\\DialogFrame\\UI-DialogBox-Background", --LNui
	tipBackdropBGLayout = "tile",
	tipBackdropEdge = "Interface\\Tooltips\\UI-Tooltip-Border",
	pixelPerfectBackdrop = false,
	backdropEdgeSize = 14,
	backdropInsets = 2.5,
	
	tipColor = { 0.1, 0.1, 0.2, 1 },        
	tipBorderColor = { 0.3, 0.3, 0.4, 1 },  
	gradientTip = true,
	gradientColor = { 0.8, 0.8, 0.8, 0.15 },
	gradientHeight = 32,
	
	modifyFonts = false,
	fontFace = "",   
	fontSize = 0,    
	fontFlags = "",	 
	fontSizeDeltaHeader = 2,
	fontSizeDeltaSmall = -2,
	
	classification_minus = "-%s",  
	classification_trivial = "~%s",
	classification_normal = "%s",
	classification_elite = "+%s",
	classification_worldboss = "%s|r (|cFFFF0000首领|r)",--lnui
	classification_rare = "%s|r (|cFFFF33FF稀有|r)",--lnui
	classification_rareelite = "+%s|r (|cFFFF33FF稀有精英|r)",--lnui
	
	overrideFade = true,
	preFadeTime = 0.1,
	fadeTime = 0.1,
	hideWorldTips = true,
	
	enableBars = true,
	healthBar = true,
	healthBarText = "full",
	healthBarColor = { 0.3, 0.9, 0.3, 1 },
	healthBarClassColor = true,
	hideDefaultBar = true,
	manaBar = false,
	manaBarText = "full",
	manaBarColor = { 0.3, 0.55, 0.9, 1 },
	powerBar = false,
	powerBarText = "current",
	castBar = false,
	castBarAlwaysShow = false,
	castBarCastingColor = { YELLOW_THREAT_COLOR:GetRGBA() }, 
	castBarChannelingColor = { 0.32, 0.3, 1, 1},
	castBarChargingColor = { ORANGE_THREAT_COLOR:GetRGBA() }, 
	castBarCompleteColor = { 0.12, 0.86, 0.15, 1},
	castBarFailColor = { 1, 0.09, 0, 1},
	castBarSparkColor = {1, 1, 1, 0.75},
	barsCondenseValues = true,
	barFontFace = "",          
	barFontFlags = "",         
	barFontSize = 0,           
	barTexture = "Interface\\Addons\\TipTac\\media\\123",--lnui
	barHeight = 8,--lnui
	barEnableTipMinimumWidth = true,
	barTipMinimumWidth = 170,
	
	enableAuras = false,--lnui
	showBuffs = false,--lnui
	showDebuffs = false,--lnui
	selfAurasOnly = false,
	showAuraCooldown = true,
	noCooldownCount = false,
	auraStackCount = true,
	auraSize = 16,
	auraMaxRows = 2,
	aurasAtBottom = false,
	auraOffset = 0,
	
	enableIcons = true,
	iconUnitIsSecretValue = false,--lnui
	iconRaid = true,
	iconFaction = false,
	iconCombat = false,
	iconClass = false,
	iconSize = 24,
	iconMaxIcons = 4,
	iconAnchor = "LEFT",
	iconAnchorHorizontalAlign = "LEFT",
	iconAnchorVerticalAlign = "TOP",
	iconAnchorGrowDirection = "DOWN",
	iconOffsetX = 0,
	iconOffsetY = 0,
	
	enableAnchor = true,
	
	anchorWorldUnitType = "mouse", --LNui
	anchorWorldUnitPoint = "TOPLEFT", --LNui
	anchorWorldTipType = "mouse", --LNui
	anchorWorldTipPoint = "TOPLEFT", --LNui
	anchorFrameUnitType = "mouse", --LNui
	anchorFrameUnitPoint = "TOPLEFT", --LNui
	anchorFrameTipType = "mouse", --LNui
	anchorFrameTipPoint = "TOPLEFT", --LNui
	
	enableAnchorOverrideWorldUnitDuringChallengeModeInCombat = false,
	anchorWorldUnitTypeDuringChallengeModeInCombat = "normal",
	anchorWorldUnitPointDuringChallengeModeInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipDuringChallengeModeInCombat = false,
	anchorWorldTipTypeDuringChallengeModeInCombat = "normal",
	anchorWorldTipPointDuringChallengeModeInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitDuringChallengeModeInCombat = false,
	anchorFrameUnitTypeDuringChallengeModeInCombat = "normal",
	anchorFrameUnitPointDuringChallengeModeInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipDuringChallengeModeInCombat = false,
	anchorFrameTipTypeDuringChallengeModeInCombat = "normal",
	anchorFrameTipPointDuringChallengeModeInCombat = "BOTTOMRIGHT",
	
	enableAnchorOverrideWorldUnitDuringChallengeMode = false,
	anchorWorldUnitTypeDuringChallengeMode = "normal",
	anchorWorldUnitPointDuringChallengeMode = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipDuringChallengeMode = false,
	anchorWorldTipTypeDuringChallengeMode = "normal",
	anchorWorldTipPointDuringChallengeMode = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitDuringChallengeMode = false,
	anchorFrameUnitTypeDuringChallengeMode = "normal",
	anchorFrameUnitPointDuringChallengeMode = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipDuringChallengeMode = false,
	anchorFrameTipTypeDuringChallengeMode = "normal",
	anchorFrameTipPointDuringChallengeMode = "BOTTOMRIGHT",
	
	enableAnchorOverrideWorldUnitDuringInstance = false,
	anchorWorldUnitTypeDuringInstance = "normal",
	anchorWorldUnitPointDuringInstance = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipDuringInstance = false,
	anchorWorldTipTypeDuringInstance = "normal",
	anchorWorldTipPointDuringInstance = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitDuringInstance = false,
	anchorFrameUnitTypeDuringInstance = "normal",
	anchorFrameUnitPointDuringInstance = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipDuringInstance = false,
	anchorFrameTipTypeDuringInstance = "normal",
	anchorFrameTipPointDuringInstance = "BOTTOMRIGHT",
	
	enableAnchorOverrideWorldUnitDuringInstanceInCombat = false,
	anchorWorldUnitTypeDuringInstanceInCombat = "normal",
	anchorWorldUnitPointDuringInstanceInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipDuringInstanceInCombat = false,
	anchorWorldTipTypeDuringInstanceInCombat = "normal",
	anchorWorldTipPointDuringInstanceInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitDuringInstanceInCombat = false,
	anchorFrameUnitTypeDuringInstanceInCombat = "normal",
	anchorFrameUnitPointDuringInstanceInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipDuringInstanceInCombat = false,
	anchorFrameTipTypeDuringInstanceInCombat = "normal",
	anchorFrameTipPointDuringInstanceInCombat = "BOTTOMRIGHT",
	
	enableAnchorOverrideWorldUnitDuringSkyriding = false,
	anchorWorldUnitTypeDuringSkyriding = "normal",
	anchorWorldUnitPointDuringSkyriding = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipDuringSkyriding = false,
	anchorWorldTipTypeDuringSkyriding = "normal",
	anchorWorldTipPointDuringSkyriding = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitDuringSkyriding = false,
	anchorFrameUnitTypeDuringSkyriding = "normal",
	anchorFrameUnitPointDuringSkyriding = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipDuringSkyriding = false,
	anchorFrameTipTypeDuringSkyriding = "normal",
	anchorFrameTipPointDuringSkyriding = "BOTTOMRIGHT",
	
	enableAnchorOverrideWorldUnitInCombat = false,
	anchorWorldUnitTypeInCombat = "normal",
	anchorWorldUnitPointInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideWorldTipInCombat = false,
	anchorWorldTipTypeInCombat = "normal",
	anchorWorldTipPointInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameUnitInCombat = false,
	anchorFrameUnitTypeInCombat = "normal",
	anchorFrameUnitPointInCombat = "BOTTOMRIGHT",
	enableAnchorOverrideFrameTipInCombat = false,
	anchorFrameTipTypeInCombat = "normal",
	anchorFrameTipPointInCombat = "BOTTOMRIGHT",
	
	enableAnchorOverrideCF = false,
	anchorOverrideCFType = "normal",
	anchorOverrideCFPoint = "BOTTOMRIGHT",
	
   	mouseOffsetX = 30, --LNui
   	mouseOffsetY = 0, --LNui
    top = 115, 
    left = (GetScreenWidth() or 2000) - -550,
	
	hideTipsDuringChallengeModeInCombatWorldUnits = false,
	hideTipsDuringChallengeModeInCombatWorldTips = false,
	hideTipsDuringChallengeModeInCombatFrameUnits = false,
	hideTipsDuringChallengeModeInCombatFrameTips = false,
	hideTipsDuringChallengeModeInCombatUnitTips = false,
	hideTipsDuringChallengeModeInCombatSpellTips = false,
	hideTipsDuringChallengeModeInCombatItemTips = false,
	hideTipsDuringChallengeModeInCombatActionTips = false,
	hideTipsDuringChallengeModeInCombatExpBarTips = false,
	
	hideTipsDuringChallengeModeWorldUnits = false,
	hideTipsDuringChallengeModeWorldTips = false,
	hideTipsDuringChallengeModeFrameUnits = false,
	hideTipsDuringChallengeModeFrameTips = false,
	hideTipsDuringChallengeModeUnitTips = false,
	hideTipsDuringChallengeModeSpellTips = false,
	hideTipsDuringChallengeModeItemTips = false,
	hideTipsDuringChallengeModeActionTips = false,
	hideTipsDuringChallengeModeExpBarTips = false,
	
	hideTipsDuringInstanceInCombatWorldUnits = false,
	hideTipsDuringInstanceInCombatWorldTips = false,
	hideTipsDuringInstanceInCombatFrameUnits = false,
	hideTipsDuringInstanceInCombatFrameTips = false,
	hideTipsDuringInstanceInCombatUnitTips = false,
	hideTipsDuringInstanceInCombatSpellTips = false,
	hideTipsDuringInstanceInCombatItemTips = false,
	hideTipsDuringInstanceInCombatActionTips = false,
	hideTipsDuringInstanceInCombatExpBarTips = false,
	
	hideTipsDuringInstanceWorldUnits = false,
	hideTipsDuringInstanceWorldTips = false,
	hideTipsDuringInstanceFrameUnits = false,
	hideTipsDuringInstanceFrameTips = false,
	hideTipsDuringInstanceUnitTips = false,
	hideTipsDuringInstanceSpellTips = false,
	hideTipsDuringInstanceItemTips = false,
	hideTipsDuringInstanceActionTips = false,
	hideTipsDuringInstanceExpBarTips = false,
	
	hideTipsDuringSkyridingWorldUnits = false,
	hideTipsDuringSkyridingWorldTips = false,
	hideTipsDuringSkyridingFrameUnits = false,
	hideTipsDuringSkyridingFrameTips = false,
	hideTipsDuringSkyridingUnitTips = false,
	hideTipsDuringSkyridingSpellTips = false,
	hideTipsDuringSkyridingItemTips = false,
	hideTipsDuringSkyridingActionTips = false,
	hideTipsDuringSkyridingExpBarTips = false,
	
	hideTipsInCombatWorldUnits = false,
	hideTipsInCombatWorldTips = false,
	hideTipsInCombatFrameUnits = false,
	hideTipsInCombatFrameTips = false,
	hideTipsInCombatUnitTips = false,
	hideTipsInCombatSpellTips = false,
	hideTipsInCombatItemTips = false,
	hideTipsInCombatActionTips = false,
	hideTipsInCombatExpBarTips = false,
	
	hideTipsWorldUnits = false,
	hideTipsWorldTips = false,
	hideTipsFrameUnits = false,
	hideTipsFrameTips = false,
	hideTipsUnitTips = false,
	hideTipsSpellTips = false,
	hideTipsItemTips = false,
	hideTipsActionTips = false,
	hideTipsExpBarTips = false,
	
	hideTipsEJDungeonRaidSetItemsSTT = false,
	
	showHiddenModifierKey = "shift",
	
	enableChatHoverTips = true
};

local TT_ExtendedConfig = {};

TT_ExtendedConfig.customClassColors = {}; 

TT_ExtendedConfig.oldGameTooltipText = {        
	fontFace = "",
	fontSize = 0,
	fontFlags = ""
};
TT_ExtendedConfig.oldGameTooltipHeaderText = {  
	fontFace = "",
	fontSize = 0,
	fontFlags = ""
};
TT_ExtendedConfig.oldGameTooltipTextSmall = {   
	fontFace = "",
	fontSize = 0,
	fontFlags = ""
};

TT_ExtendedConfig.oldGameTooltipFontsRemembered = false;

TT_ExtendedConfig.tipBackdrop = {
	bgFile = "",                                           
	edgeFile = "",                                         
	tile = true,                                           
	tileSize = 16,
	tileEdge = false,
	edgeSize = 0,                                          
	insets = { left = 0, right = 0, top = 0, bottom = 0 }  
};

TT_ExtendedConfig.backdropColor = CreateColor(0, 0, 0, 0);        
TT_ExtendedConfig.backdropBorderColor = CreateColor(0, 0, 0, 0);  

TT_ExtendedConfig.tipPaddingForGameTooltip = {
	right = 0,   
	bottom = 0,  
	left = 0,    
	top = 0,     
	offset = -TT_DefaultConfig.backdropInsets  
};

TT_ExtendedConfig.defaultAnchorType = "normal";
TT_ExtendedConfig.defaultAnchorPoint = "BOTTOMRIGHT";

TT_ExtendedConfig.tipsToModify = {
	[MOD_NAME] = {
		frames = {
			["GameTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["ShoppingTooltip1"] = {
				applyAppearance = true, applyScaling = true, applyAnchor = false,
				hookFnForFrame = function(TT_CacheForFrames, tip)
					
					if (TooltipUtil) then
						tip:HookScript("OnTooltipCleared", function(tip)
							tip:ClearHandlerInfo();
						end);
					end
				end
			},
			["ShoppingTooltip2"] = {
				applyAppearance = true, applyScaling = true, applyAnchor = false,
				hookFnForFrame = function(TT_CacheForFrames, tip)
					
					if (TooltipUtil) then
						tip:HookScript("OnTooltipCleared", function(tip)
							tip:ClearHandlerInfo();
						end);
					end
				end
			},
			["ItemRefTooltip"] = {
				applyAppearance = true, applyScaling = true, applyAnchor = false,
				hookFnForFrame = function(TT_CacheForFrames, tip)
					LibFroznFunctions:HookSecureFuncIfExists("DisplayDungeonScoreLink", function(link)
						if (cfg.classColoredBorder) and (tip:IsShown()) then
							local splits = StringSplitIntoTable(":", link);
							
							if (not splits) then
								return;
							end
							
							local classID = splits[5];
							local classColor = LibFroznFunctions:GetClassColor(classID, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
							
							tt:SetBackdropBorderColorLocked(tip, classColor.r, classColor.g, classColor.b);
						end
					end);
					
					local function adjustPaddingForCloseButton(tip, closeButton)
						if (not closeButton:IsShown()) then
							return;
						end
						
						local frameParams = TT_CacheForFrames[tip];
						
						if (not frameParams) then
							return;
						end
						
						local currentDisplayParams = frameParams.currentDisplayParams;
						
						local titleRight = _G[tip:GetName() .. "TextRight1"];
						local titleLeft = _G[tip:GetName() .. "TextLeft1"];
						
						if (titleRight) and (titleRight:GetText()) and (titleRight:GetRight() - closeButton:GetLeft() > 0) or (titleLeft) and (titleLeft:GetRight() - closeButton:GetLeft() > 0) then
							local xPadding = closeButton:GetWidth() - 8;
							currentDisplayParams.extraPaddingRightForCloseButton = xPadding;
							
							tt:SetPaddingToTip(tip);
						end
					end
					
					LibFroznFunctions:HookSecureFuncIfExists(ItemRefTooltip, "ItemRefSetHyperlink", function(self, link)
						adjustPaddingForCloseButton(self, self.CloseButton);
					end);
					
					if (ItemRefCloseButton) then
						hooksecurefunc(ItemRefTooltip, "SetHyperlink", function (self, link)
							adjustPaddingForCloseButton(self, ItemRefCloseButton);
						end);
					end
				end
			},
			["ItemRefShoppingTooltip1"] = {
				applyAppearance = true, applyScaling = true, applyAnchor = false,
				hookFnForFrame = function(TT_CacheForFrames, tip)
					
					if (TooltipUtil) then
						tip:HookScript("OnTooltipCleared", function(tip)
							tip:ClearHandlerInfo();
						end);
					end
				end
			},
			["ItemRefShoppingTooltip2"] = {
				applyAppearance = true, applyScaling = true, applyAnchor = false,
				hookFnForFrame = function(TT_CacheForFrames, tip)
					
					if (TooltipUtil) then
						tip:HookScript("OnTooltipCleared", function(tip)
							tip:ClearHandlerInfo();
						end);
					end
				end
			},
			["EmbeddedItemTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["NamePlateTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["BattlePetTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["FloatingBattlePetTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["FloatingPetBattleAbilityTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["FriendsTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["QueueStatusFrame"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["QuestScrollFrame.StoryTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["QuestScrollFrame.CampaignTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["WorldMapTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["SettingsTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			
			["AceConfigDialogTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["LibDBIconTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["AtlasLootTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["QuestHelperTooltip"] = { applyAppearance = true, applyAnchor = true, applyScaling = true },
			["QuestGuru_QuestWatchTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["PlaterNamePlateAuraTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		},
		hookFnForAddOn = function(TT_CacheForFrames)
			if (LFGListFrame) then
				local function LFGLFAVSB_OnEnter_Hook(self)
					if (cfg.classColoredBorder) and (GameTooltip:IsShown()) then
						local applicantID = self:GetParent().applicantID;
						local memberIdx = self.memberIdx;
						
						local name, classFile, localizedClass, level, itemLevel, honorLevel, tank, healer, damage, assignedRole, relationship, dungeonScore, pvpItemLevel = C_LFGList.GetApplicantMemberInfo(applicantID, memberIdx);
						
						if (name) then
							local classColor = LibFroznFunctions:GetClassColorByClassFile(classFile, "PRIEST", cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
							
							tt:SetBackdropBorderColorLocked(GameTooltip, classColor.r, classColor.g, classColor.b);
						end
					end
				end
				
				local LFGLFAVSBhooked = {};
				
				local function applyHooksToLFGLFAVSBFn(button, applicantID)
					local applicantInfo = C_LFGList.GetApplicantInfo(applicantID);
					
					for i = 1, applicantInfo.numMembers do
						local member = button.Members[i];
						
						if (not LFGLFAVSBhooked[member]) then
							member:HookScript("OnEnter", LFGLFAVSB_OnEnter_Hook);
							LFGLFAVSBhooked[member] = true;
						end
					end
				end
				
				local function applyHooksToLFGLFAVSBFn2(button, applicantID)
					if (button) then
						applyHooksToLFGLFAVSBFn(button, applicantID); 
					else
						local self = LFGListFrame.ApplicationViewer; 
						if (self.applicants) then
							for index = 1, #self.applicants do
								local applicantID = self.applicants[index];
								local frame = self.ScrollBox:FindFrameByPredicate(function(frame, elementData)
									return elementData.id == applicantID;
								end);
								
								if (frame) then
									applyHooksToLFGLFAVSBFn(button, applicantID);
								end
							end
						end
					end
				end
				
				applyHooksToLFGLFAVSBFn2();
				hooksecurefunc("LFGListApplicationViewer_UpdateApplicant", applyHooksToLFGLFAVSBFn2);
				hooksecurefunc("LFGListApplicantMember_OnEnter", LFGLFAVSB_OnEnter_Hook);
			end
			
			
			local function addUIDropDownMenuFrames(fenv, last_UIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_MAXLEVELS, prefixName)
				local UIDROPDOWNMENU_MAXLEVELS = fenv[nameUIDROPDOWNMENU_MAXLEVELS];
				
				for i = last_UIDROPDOWNMENU_MAXLEVELS + 1, UIDROPDOWNMENU_MAXLEVELS do 
					tt:AddModifiedTip(prefixName .. i);
				end
				
				return UIDROPDOWNMENU_MAXLEVELS;
			end
			
			local function reapplyAppearanceToUIDropDownMenu(fenv, nameUIDROPDOWNMENU_OPEN_MENU, prefixName, level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode)
				local _level = (level or 1);
				local tip = _G[prefixName .. _level];
				
				if (tip:IsForbidden()) then
					return;
				end
				
				tt:SetAppearanceToTip(tip);
				
				local frameParams = TT_CacheForFrames[tip];
				
				if (not frameParams) then
					return;
				end
				
				local tipParams = frameParams.config;
				
				if (not tipParams.applyAppearance) or (not tipParams.applyScaling) then
					return;
				end
				
				if (not tip:IsShown()) then
					return;
				end
				
				local UIDROPDOWNMENU_OPEN_MENU = fenv[nameUIDROPDOWNMENU_OPEN_MENU];
				local TT_UIScale = UIParent:GetEffectiveScale();
				local tipEffectiveScale = tip:GetEffectiveScale();
				local point, relativePoint, relativeTo;
				
				local function GetChild(frame, name, key)
					if (frame[key]) then
						return frame[key];
					else
						return _G[name..key];
					end
				end
				
				if (type(anchorName) == "string") and (anchorName:match("^Titan_Bar__Display_Bar(%d*)")) then
					xOffset = xOffset * TT_UIScale;
				end
				
				local anchorFrame;
				
				if (_level == 1) then
					tip:ClearAllPoints();
					
					if (not anchorName) then
						if (dropDownFrame.xOffset) then
							xOffset = dropDownFrame.xOffset;
						end
						if (dropDownFrame.yOffset) then
							yOffset = dropDownFrame.yOffset;
						end
						if (dropDownFrame.point) then
							point = dropDownFrame.point;
						end
						if (dropDownFrame.relativeTo) then
							relativeTo = dropDownFrame.relativeTo;
						else
							relativeTo = GetChild(UIDROPDOWNMENU_OPEN_MENU, UIDROPDOWNMENU_OPEN_MENU:GetName(), "Left");
						end
						if (dropDownFrame.relativePoint) then
							relativePoint = dropDownFrame.relativePoint;
						end
					elseif (anchorName == "cursor") then
						relativeTo = nil;
						local cursorX, cursorY = LibFroznFunctions:GetCursorPosition();
						
						if (not xOffset) then
							xOffset = 0;
						end
						if (not yOffset) then
							yOffset = 0;
						end
						
						xOffset = cursorX + xOffset;
						yOffset = cursorY + yOffset;
					else
						if (dropDownFrame.xOffset) then
							xOffset = dropDownFrame.xOffset;
						end
						if (dropDownFrame.yOffset) then
							yOffset = dropDownFrame.yOffset;
						end
						if (dropDownFrame.point) then
							point = dropDownFrame.point;
						end
						if (dropDownFrame.relativeTo) then
							relativeTo = dropDownFrame.relativeTo;
						else
							relativeTo = anchorName;
						end
						if (dropDownFrame.relativePoint) then
							relativePoint = dropDownFrame.relativePoint;
						end
					end
					if (not xOffset or not yOffset) then
						xOffset = 8;
						yOffset = 22;
					end
					if (not point) then
						point = "TOPLEFT";
					end
					if (not relativePoint) then
						relativePoint = "BOTTOMLEFT";
					end
					tip:SetPoint(point, relativeTo, relativePoint, xOffset / tipEffectiveScale, yOffset / tipEffectiveScale);
				else
					if (not dropDownFrame) then
						dropDownFrame = UIDROPDOWNMENU_OPEN_MENU;
					end
					tip:ClearAllPoints();
					if (strsub(button:GetParent():GetName(), 0, prefixName:len()) == prefixName and strlen(button:GetParent():GetName()) == prefixName:len() + 1) then
						anchorFrame = button;
					else
						anchorFrame = button:GetParent();
					end
					point = "TOPLEFT";
					relativePoint = "TOPRIGHT";
					tip:SetPoint(point, anchorFrame, relativePoint, 0, 0);
				end
				
				local x, y = tip:GetCenter();
				
				if (_level == 1) then
					local offLeft = tip:GetLeft() * tipEffectiveScale;
					local offRight = GetScreenWidth() * TT_UIScale - tip:GetRight() * tipEffectiveScale;
					local offTop = GetScreenHeight() * TT_UIScale - tip:GetTop() * tipEffectiveScale;
					local offBottom = tip:GetBottom() * tipEffectiveScale;
					
					local xAddOffset, yAddOffset = 0, 0;
					if (offLeft < 0) then
						xAddOffset = -offLeft;
					elseif (offRight < 0) then
						xAddOffset = offRight;
					end
					
					if (offTop < 0) then
						yAddOffset = offTop;
					elseif (offBottom < 0) then
						yAddOffset = -offBottom;
					end
					
					tip:ClearAllPoints();
					if (anchorName == "cursor") then
						tip:SetPoint(point, relativeTo, relativePoint, (xOffset + xAddOffset) / tipEffectiveScale, (yOffset + yAddOffset) / tipEffectiveScale);
					else
						tip:SetPoint(point, relativeTo, relativePoint, (xOffset + xAddOffset) / tipEffectiveScale, (yOffset + yAddOffset) / tipEffectiveScale);
					end
				else
					local offscreenY, offscreenX;
					if ((y - tip:GetHeight()/2) < 0) then
						offscreenY = 1;
					end
					if (tip:GetRight() * tipEffectiveScale > GetScreenWidth() * TT_UIScale) then
						offscreenX = 1;
					end
					if (offscreenY and offscreenX) then
						point = gsub(point, "TOP(.*)", "BOTTOM%1");
						point = gsub(point, "(.*)LEFT", "%1RIGHT");
						relativePoint = gsub(relativePoint, "TOP(.*)", "BOTTOM%1");
						relativePoint = gsub(relativePoint, "(.*)RIGHT", "%1LEFT");
						xOffset = -11;
						yOffset = -14;
					elseif (offscreenY) then
						point = gsub(point, "TOP(.*)", "BOTTOM%1");
						relativePoint = gsub(relativePoint, "TOP(.*)", "BOTTOM%1");
						xOffset = 0;
						yOffset = -14;
					elseif (offscreenX) then
						point = gsub(point, "(.*)LEFT", "%1RIGHT");
						relativePoint = gsub(relativePoint, "(.*)RIGHT", "%1LEFT");
						xOffset = -11;
						yOffset = 14;
					else
						xOffset = 0;
						yOffset = 14;
					end
					
					tip:ClearAllPoints();
					tip:SetPoint(point, anchorFrame, relativePoint, xOffset / TT_UIScale, yOffset / TT_UIScale);
				end
			end
			
			local function styleUIDropDownMenu(fenv, nameUIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_OPEN_MENU, tbl, returningSelf, prefixName)
				local last_UIDROPDOWNMENU_MAXLEVELS = 0;
				
				last_UIDROPDOWNMENU_MAXLEVELS = addUIDropDownMenuFrames(fenv, last_UIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_MAXLEVELS, prefixName);
				
				if (tbl) then
					if (returningSelf) then
						hooksecurefunc(tbl, "UIDropDownMenu_CreateFrames", function(self, level, index)
							last_UIDROPDOWNMENU_MAXLEVELS = addUIDropDownMenuFrames(fenv, last_UIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_MAXLEVELS, prefixName);
						end);
					else
						hooksecurefunc(tbl, "UIDropDownMenu_CreateFrames", function(level, index)
							last_UIDROPDOWNMENU_MAXLEVELS = addUIDropDownMenuFrames(fenv, last_UIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_MAXLEVELS, prefixName);
						end);
					end
				else
					hooksecurefunc("UIDropDownMenu_CreateFrames", function(level, index)
						last_UIDROPDOWNMENU_MAXLEVELS = addUIDropDownMenuFrames(fenv, last_UIDROPDOWNMENU_MAXLEVELS, nameUIDROPDOWNMENU_MAXLEVELS, prefixName);
					end);
				end
				
				if (tbl) then
					if (returningSelf) then
						hooksecurefunc(tbl, "ToggleDropDownMenu", function(self, level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode)
							reapplyAppearanceToUIDropDownMenu(fenv, nameUIDROPDOWNMENU_OPEN_MENU, prefixName, level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode);
						end);
					else
						hooksecurefunc(tbl, "ToggleDropDownMenu", function(level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode)
							reapplyAppearanceToUIDropDownMenu(fenv, nameUIDROPDOWNMENU_OPEN_MENU, prefixName, level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode);
						end);
					end
				else
					hooksecurefunc("ToggleDropDownMenu", function(level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode)
						reapplyAppearanceToUIDropDownMenu(fenv, nameUIDROPDOWNMENU_OPEN_MENU, prefixName, level, value, dropDownFrame, anchorName, xOffset, yOffset, menuList, button, autoHideDelay, overrideDisplayMode);
					end);
				end
			end
			
			styleUIDropDownMenu(_G, "UIDROPDOWNMENU_MAXLEVELS", "UIDROPDOWNMENU_OPEN_MENU", nil, nil, "DropDownList");
			
			local LibUIDropDownMenu = LibStub:GetLibrary("LibUIDropDownMenu-4.0", true);
			
			if (LibUIDropDownMenu) then
				styleUIDropDownMenu(_G, "L_UIDROPDOWNMENU_MAXLEVELS", "L_UIDROPDOWNMENU_OPEN_MENU", LibUIDropDownMenu, true, "L_DropDownList");
			end
			
			local LibDropDownMenu = LibStub:GetLibrary("LibDropDownMenu", true);
			
			if (LibDropDownMenu) then
				styleUIDropDownMenu(LibDropDownMenu, "UIDROPDOWNMENU_MAXLEVELS", "UIDROPDOWNMENU_OPEN_MENU", LibDropDownMenu, false, "LibDropDownMenu_List");
			end
			
			local LibDropdown = LibStub:GetLibrary("LibDropdown-1.0", true);
			
			if (LibDropdown) then
				local oldLibDropdownOpenAce3Menu = LibDropdown.OpenAce3Menu;
				local LDDOAMBhooked = {};
				
				LibDropdown.OpenAce3Menu = function(self, t, parent, ...)
					local openMenu = oldLibDropdownOpenAce3Menu(self, t, parent, ...);
					
					if (openMenu) then
						local function hookLibDropdownButtons(frame)
							for _, button in ipairs(frame.buttons) do
								if (not LDDOAMBhooked[button]) then
									button:HookScript("OnEnter", function(button)
										local frame = button.groupFrame;
										
										if (not frame) then
											return;
										end
										
										tt:AddModifiedTip(frame);
										hookLibDropdownButtons(frame);
									end);
									
									LDDOAMBhooked[button] = true;
								end
							end
						end
						
						tt:AddModifiedTip(openMenu);
						hookLibDropdownButtons(openMenu);
					end
					
					return openMenu;
				end
			end
			
			local LibDropdownMC = LibStub:GetLibrary("LibDropdownMC-1.0", true);
			
			if (LibDropdownMC) then
				local oldLibDropdownMCOpenAce3Menu = LibDropdownMC.OpenAce3Menu;
				local LDDMCOAMBhooked = {};
				
				LibDropdownMC.OpenAce3Menu = function(self, t, parent, ...)
					local openMenu = oldLibDropdownMCOpenAce3Menu(self, t, parent, ...);
					
					if (openMenu) then
						local function hookLibDropdownMCButtons(frame)
							for _, button in ipairs(frame.buttons) do
								if (not LDDMCOAMBhooked[button]) then
									button:HookScript("OnEnter", function(button)
										local frame = button.groupFrame;
										
										if (not frame) then
											return;
										end
										
										tt:AddModifiedTip(frame);
										hookLibDropdownMCButtons(frame);
									end);
									
									LDDMCOAMBhooked[button] = true;
								end
							end
						end
						
						tt:AddModifiedTip(openMenu);
						hookLibDropdownMCButtons(openMenu);
					end
					
					return openMenu;
				end
			end
			
			local LibQTip = LibStub:GetLibrary("LibQTip-1.0", true);
			
			if (LibQTip) then
				local oldLibQTipAcquire = LibQTip.Acquire;
				
				LibQTip.Acquire = function(self, key, ...)
					local tooltip = oldLibQTipAcquire(self, key, ...);
					
					tt:AddModifiedTipExtended(tooltip, {
						applyAppearance = true,
						applyScaling = true,
						applyAnchor = false,
						isFromLibQTip = true
					});
					
					return tooltip;
				end
				
				LibQTip.tipPrototype.HookScript = nil;
			end
			
			local LibExtraTip = LibStub:GetLibrary("LibExtraTip-1", true);
			
			if (LibExtraTip) then
				local oldLibExtraTipGetFreeExtraTipObject = LibExtraTip.GetFreeExtraTipObject;
				local LETEThooked = {};
				
				LibExtraTip.GetFreeExtraTipObject = function(self, ...)
					local extraTip = oldLibExtraTipGetFreeExtraTipObject(self, ...);
					
					if (not LETEThooked[extraTip]) then
						tt:AddModifiedTip(extraTip);
						LETEThooked[extraTip] = true;
					end
					
					return extraTip;
				end
			end
		end
	},
	["Blizzard_CharacterCustomize"] = {
		frames = {
			["CharCustomizeTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["CharCustomizeNoHeaderTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		}
	},
	["Blizzard_Collections"] = {
		frames = {
			["PetJournalPrimaryAbilityTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["PetJournalSecondaryAbilityTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		},
		hookFnForAddOn = function(TT_CacheForFrames)
			LibFroznFunctions:HookSecureFuncIfExists("SharedPetBattleAbilityTooltip_UpdateSize", function(self)
				if (LibFroznFunctions:ExistsInTable(self, { PetJournalPrimaryAbilityTooltip, PetJournalSecondaryAbilityTooltip })) then
					tt:AnchorTipToMouseOnUpdate(self);
				end
			end);
		end
	},
	["Blizzard_Communities"] = {
		hookFnForAddOn = function(TT_CacheForFrames)
			hooksecurefunc(CommunitiesMemberListEntryMixin, "OnEnter", function(self)
				if (cfg.classColoredBorder) and (GameTooltip:IsShown()) then
					local classColor;
					local memberInfo = self.memberInfo;
					
					if (memberInfo) then
						local classID = memberInfo.classID;
						
						classColor = LibFroznFunctions:GetClassColor(classID, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
					else
						classColor = LibFroznFunctions:GetClassColor(5, nil, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
					end
					
					tt:SetBackdropBorderColorLocked(GameTooltip, classColor.r, classColor.g, classColor.b);
				end
			end);
		end
	},
	["Blizzard_Contribution"] = {
		frames = {
			["ContributionBuffTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		}
	},
	["Blizzard_EncounterJournal"] = {
		frames = {
			["EncounterJournalTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		}
	},
	["Blizzard_PerksProgram"] = {
		frames = {
			["PerksProgramTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		}
	},
	["Blizzard_PetBattleUI"] = {
		frames = {
			["PetBattlePrimaryUnitTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true },
			["PetBattlePrimaryAbilityTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		},
		hookFnForAddOn = function(TT_CacheForFrames)
			hooksecurefunc("PetBattleAbilityButton_OnEnter", function(self)
				if (PetBattlePrimaryAbilityTooltip:IsShown()) then
					PetBattlePrimaryAbilityTooltip:ClearAllPoints();
					PetBattlePrimaryAbilityTooltip:SetPoint("BOTTOMLEFT", self, "TOPRIGHT", 0, 0);
				end
			end);
		end
	},
	
	["BulkMail2Inbox"] = {
		hookFnForAddOn = function(TT_CacheForFrames)
			local AceAddon = LibStub:GetLibrary("AceAddon-3.0", true);
			
			if (AceAddon) then
				local BulkMailInbox = AceAddon:GetAddon("BulkMailInbox", true);
				
				if (BulkMailInbox) then
					local BMI_isAdjustingTipsSizeAndPosition = false;
					
					hooksecurefunc(BulkMailInbox, "AdjustSizeAndPosition", function(self, tooltip)
						if (BMI_isAdjustingTipsSizeAndPosition) then
							return;
						end
						
						BMI_isAdjustingTipsSizeAndPosition = false;
						
						local BMI_oldScale = self.db.profile.scale;
						
						self.db.profile.scale = tooltip:GetScale();
						
						BMI_isAdjustingTipsSizeAndPosition = true;
						self:AdjustSizeAndPosition(tooltip);
						
						self.db.profile.scale = BMI_oldScale;
						
						BMI_isAdjustingTipsSizeAndPosition = false;
					end);
				end
			end
		end
	},
	["ElvUI"] = {
		frames = {
			["ElvUI_SpellBookTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = true }
		}
	},
	["OPie"] = {
		hookFnForAddOn = function(TT_CacheForFrames)
			local OPie = _G["OPie"];
			
			if (OPie) and (OPie.NotGameTooltip) then
				tt:AddModifiedTipExtended(OPie.NotGameTooltip, {
					applyAppearance = true,
					applyScaling = true,
					applyAnchor = true
				});
			end
		end
	},
	["RaiderIO"] = {
		frames = {
			["RaiderIO_ProfileTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = false, waitSecondsForLookupFrameName = 1 },
			["RaiderIO_SearchTooltip"] = { applyAppearance = true, applyScaling = true, applyAnchor = false, waitSecondsForLookupFrameName = 1 }
		}
	}
};


local TT_COLOR = {
	text = {
		default = HIGHLIGHT_FONT_COLOR, 
		highlight = LIGHTYELLOW_FONT_COLOR,
		caption = NORMAL_FONT_COLOR, 
		chat = BRIGHTBLUE_FONT_COLOR,
		error = RED_FONT_COLOR
	},
	anchor = {
		backdrop = CreateColor(0.1, 0.1, 0.2, 1),
		backdropBorder = CreateColor(0.1, 0.1, 0.1, 1)
	}
};

local TT_TipsToModifyFromOtherMods = {};


local TT_CacheForFrames = {};

local TT_TIP_CONTENT = {
	unit = 1,
	aura = 2,
	spell = 3,
	item = 4,
	action = 5,
	others = 6,
	unknownOnShow = 7,
	unknownOnCleared = 8
};

local TT_IsConfigLoaded = false;
local TT_IsApplyTipAppearanceAndHooking = false;


local replacementsForChatFrame = {
	["{caption:"] = TT_COLOR.text.caption:GenerateHexColorMarkup(),
	["{highlight:"] = TT_COLOR.text.highlight:GenerateHexColorMarkup(),
	["{error:"] = TT_COLOR.text.error:GenerateHexColorMarkup(),
	["}"] = FONT_COLOR_CODE_CLOSE
};

function tt:AddMessageToChatFrame(message, ...)
	LibFroznFunctions:AddMessageToChatFrame(LibFroznFunctions:ReplaceText(message, replacementsForChatFrame, ...), TT_COLOR.text.chat:GetRGB());
end


tt:SetSize(114, 24);
tt:SetBackdrop({
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true,
	tileSize = 8,
	tileEdge = false,
	edgeSize = 12,
	insets = { left = 2, right = 2, top = 2, bottom = 2 }
});
tt:SetBackdropColor(TT_COLOR.anchor.backdrop:GetRGBA());
tt:SetBackdropBorderColor(TT_COLOR.anchor.backdropBorder:GetRGBA());
tt:SetMovable(true);
tt:EnableMouse(true);
tt:SetToplevel(true);
tt:SetClampedToScreen(true);

tt.text = tt:CreateFontString(nil, "ARTWORK", "GameFontHighlight");
tt.text:SetText(MOD_NAME .. "Anchor");
tt.text:SetPoint("LEFT", 6, 0);

tt.close = CreateFrame("Button", nil, tt, "UIPanelCloseButton");
tt.close:SetSize(24, 24);
tt.close:SetPoint("RIGHT");

tt:SetScript("OnShow", function(self)
	cfg.left, cfg.top = self:GetLeft(), self:GetTop();
end);

tt:SetScript("OnMouseDown", function(self)
	self:StartMoving();
end);

tt:SetScript("OnMouseUp", function(self)
	self:StopMovingOrSizing();
	cfg.left, cfg.top = self:GetLeft(), self:GetTop();
end);

local function showTipTacAnchorOnDefaultPosition()
	tt:ClearAllPoints();
	tt.SetOwner = function() end;
	GameTooltip_SetDefaultAnchor(tt);
	tt.SetOwner = nil;
	
	tt:Show();
end

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnConfigLoaded = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		if (not cfg.left) or (not cfg.top) then
			showTipTacAnchorOnDefaultPosition()
		
		else
			tt:ClearAllPoints();
			tt:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cfg.left, cfg.top);
		
		end
	end,
	OnApplyConfig = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		if (not cfg.left) or (not cfg.top) then
			showTipTacAnchorOnDefaultPosition()
		end
	end
}, MOD_NAME .. " - TipTac 定位");

tt:Hide();


function tt:ADDON_LOADED(event, addOnName, containsBindings)
	if (TT_IsConfigLoaded) then
		self:ApplyConfig();
		return;
	end
	
	if (addOnName ~= MOD_NAME) then
		return;
	end
	
	self:SetupConfig();
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnConfigPreLoaded", TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
	
	TT_IsConfigLoaded = true;
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnConfigLoaded", TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
end

function tt:PLAYER_LOGIN(event)
	TT_IsApplyTipAppearanceAndHooking = true;
	
	self:ApplyConfig();
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnApplyTipAppearanceAndHooking", TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
	
	self:UnregisterEvent(event);
	self[event] = nil;
end

tt:SetScript("OnEvent", function(self, event, ...)
	self[event](self, event, ...);
end);

tt:RegisterEvent("ADDON_LOADED");
tt:RegisterEvent("PLAYER_LOGIN");




function tt:ToggleOptions()
	local addOnName = MOD_NAME .. "Options";
	local loaded, reason = C_AddOns.LoadAddOn(addOnName);
	
	if (loaded) then
		local TipTacOptions = _G[addOnName];
		TipTacOptions:SetShown(not TipTacOptions:IsShown());
	else
		tt:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {error:无法开启 " .. MOD_NAME .. " 选项: [{highlight:" .. _G["ADDON_" .. reason] .. "}]。 请确认此插件在角色选择画面已经载入。"); 
	end
end

LibFroznFunctions:RegisterAddOnCategory((function()
	local frame = CreateFrame("Frame");
	
	frame:SetScript("OnShow", function(self)
		self.header = self:CreateFontString(nil, "ARTWORK");
		self.header:SetFontObject(GameFontNormalLarge);
		self.header:SetPoint("TOPLEFT", 16, -16);
		self.header:SetText(TT_COLOR.text.caption:WrapTextInColorCode(MOD_NAME));
		
		self.vers1 = self:CreateFontString(nil, "ARTWORK");
		self.vers1:SetFontObject(GameFontHighlight);
		self.vers1:SetJustifyH("LEFT");
		self.vers1:SetPoint("TOPLEFT", self.header, "BOTTOMLEFT", 0, -8);
		self.vers1:SetText(TT_COLOR.text.highlight:WrapTextInColorCode(MOD_NAME .. ": \nWoW: "));
		
		self.vers2 = self:CreateFontString(nil, "ARTWORK");
		self.vers2:SetFontObject(GameFontHighlight);
		self.vers2:SetJustifyH("LEFT");
		self.vers2:SetPoint("TOPLEFT", self.vers1, "TOPRIGHT");
		self.vers2:SetText(C_AddOns.GetAddOnMetadata(MOD_NAME, "Version") .. "\n" .. GetBuildInfo());
		
		self.notes = self:CreateFontString(nil, "ARTWORK");
		self.notes:SetFontObject(GameFontHighlight);
		self.notes:SetPoint("TOPLEFT", self.vers1, "BOTTOMLEFT", 0, -8);
		self.notes:SetText(C_AddOns.GetAddOnMetadata(MOD_NAME, "Notes"));
		
		self.btnOptions = CreateFrame("Button", nil, self, "UIPanelButtonTemplate");
		self.btnOptions:SetPoint("TOPLEFT", self.notes, "BOTTOMLEFT", -2, -8);
		self.btnOptions:SetText(GAMEOPTIONS_MENU);
		self.btnOptions:SetWidth(math.max(120, self.btnOptions:GetTextWidth() + 20));
		self.btnOptions:SetScript("OnEnter", function()
			GameTooltip:SetOwner(self.btnOptions, "ANCHOR_RIGHT");
			GameTooltip:SetText("指令");
			GameTooltip:AddLine(TT_COLOR.text.default:WrapTextInColorCode("/tip\n/tiptac"), nil, nil, nil, true);
			GameTooltip:Show();
		end);
		self.btnOptions:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end);
		self.btnOptions:SetScript("OnClick", function()
			tt:ToggleOptions();
		end);
		
		self:SetScript("OnShow", nil);
	end);
	
	frame:Hide();
	
	return frame;
end)(), MOD_NAME);

function tt:SetAddonCompartmentText(tip)
	tip:SetText(MOD_NAME);
	tip:AddLine(TT_COLOR.text.default:WrapTextInColorCode("点击来切换选项"));
end

function TipTac_OnAddonCompartmentClick(addonName, mouseButton)
	tt:ToggleOptions();
end

function TipTac_OnAddonCompartmentEnter(addonName, button)
    GameTooltip:SetOwner(button, "ANCHOR_LEFT");
	tt:SetAddonCompartmentText(GameTooltip);
	GameTooltip:Show();
end

function TipTac_OnAddonCompartmentLeave(addonName, button)
	GameTooltip:Hide();
end

LibFroznFunctions:RegisterNewSlashCommands(MOD_NAME, { "/tip", "/tiptac" }, function(msg)
	local parameters = LibFroznFunctions:CreatePushArray();
	
	for parameter in tostring(msg):gmatch("([^%s]+)") do
		parameters:Push(parameter:lower());
	end
	
	if (parameters:GetCount() == 0) then
		tt:ToggleOptions();
		return;
	end
	
	if (parameters[1] == "anchor") then
		tt:SetShown(not tt:IsShown());
		return;
	end
	
	if (parameters[1] == "reset") then
		wipe(cfg);
		tt:ApplyConfig();
		tt:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: All {highlight:" .. MOD_NAME .. "} 设定已经重置回预设值。");
		return;
	end
	
	local versionWoW, build = GetBuildInfo();
	local versionTipTac = C_AddOns.GetAddOnMetadata(MOD_NAME, "Version");
	
	UpdateAddOnMemoryUsage();
	
	tt:AddMessageToChatFrame("----- {highlight:%s %s} ----- {highlight:%.2f kb} ----- {highlight:WoW " .. versionWoW .. "} ----- ", MOD_NAME, versionTipTac, GetAddOnMemoryUsage(MOD_NAME));
	tt:AddMessageToChatFrame("以下 {highlight:parameters} 参数对此插件有效:");
	tt:AddMessageToChatFrame("  {highlight:anchor} = 显示工具提示出现的定位点");
	tt:AddMessageToChatFrame("  {highlight:reset} = 重置全部设定回预设值");
end);


TT_LDB_DataObject = LibDataBroker:NewDataObject(MOD_NAME, {
	type = "launcher",
	icon = "Interface\\AddOns\\" .. MOD_NAME .. "\\media\\tiptac_logo",
	label = MOD_NAME,
	text = MOD_NAME,
	OnTooltipShow = function(tip)
		tt:SetAddonCompartmentText(tip);
	end,
	OnClick = function(self, mouseButton)
		tt:ToggleOptions();
	end
});


local minimapIconRegistered = false;

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnConfigLoaded = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		if (minimapIconRegistered) then
			return;
		end
		
		LibDBIcon:Register(MOD_NAME, TT_LDB_DataObject, LibFroznFunctions:CreateLinkedTableFromTableWithKey(cfg, "minimapConfig"));
		
		minimapIconRegistered = true;
	end,
	OnApplyConfig = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		if (cfg.showMinimapIcon) then
			local minimapButton = LibDBIcon:GetMinimapButton(MOD_NAME);
			
			if (minimapButton) and (not minimapButton:IsShown()) then
				LibDBIcon:Show(MOD_NAME);
			end
		else
			local minimapButton = LibDBIcon:GetMinimapButton(MOD_NAME);
			
			if (minimapButton) and (minimapButton:IsShown()) then
				LibDBIcon:Hide(MOD_NAME);
			end
		end
	end
}, MOD_NAME .. " - 小地图图示");


local TT_PhysicalScreenWidth, TT_PhysicalScreenHeight, TT_UIUnitFactor, TT_UIScale;

function tt:GetNearestPixelSize(tip, size, pixelPerfect, ignoreScale)
	local tipEffectiveScale = tip:GetEffectiveScale();
	local realSize = ((pixelPerfect and (size * TT_UIUnitFactor)) or size);
	local targetScale = (ignoreScale and 1 or tipEffectiveScale);
	local frameScaleAdjustmentToAchieveTargetScale = (ignoreScale and tip:GetEffectiveScale() or 1);
	
	return PixelUtil.GetNearestPixelSize(realSize, targetScale) / frameScaleAdjustmentToAchieveTargetScale;
end

function tt:UpdatePixelPerfectScale()
	local currentConfig = (TT_IsConfigLoaded and cfg or TT_DefaultConfig);
	
	TT_PhysicalScreenWidth, TT_PhysicalScreenHeight = GetPhysicalScreenSize();
	TT_UIUnitFactor = 768.0 / TT_PhysicalScreenHeight;
	TT_UIScale = UIParent:GetEffectiveScale();
end

tt:UpdatePixelPerfectScale();

function tt:UI_SCALE_CHANGED(event)
	self:ApplyConfig();
end

hooksecurefunc(UIParent, "SetScale", function()
	tt:ApplyConfig();
end);

function tt:DISPLAY_SIZE_CHANGED(event)
	self:ApplyConfig();
end

tt:RegisterEvent("UI_SCALE_CHANGED");
tt:RegisterEvent("DISPLAY_SIZE_CHANGED");


function tt:SetupConfig()
	local numClasses = GetNumClasses();
	
	for i = 1, numClasses do
		local className, classFile = GetClassInfo(i);
		
		if (classFile) then
			local camelCasedClassFile = LibFroznFunctions:CamelCaseText(classFile);
			local classColor = RAID_CLASS_COLORS[classFile];
			
			if (type(classColor.WrapTextInColorCode) ~= "function") then
				classColor = CreateColor(classColor.r, classColor.g, classColor.b, classColor.a);
			end
			
			TT_DefaultConfig["colorCustomClass" .. camelCasedClassFile] = {
				classColor:GetRGBA()
			};
		end
	end
	
	TT_DefaultConfig.fontFace, TT_DefaultConfig.fontSize, TT_DefaultConfig.fontFlags = GameFontNormal:GetFont();
	TT_DefaultConfig.fontSize = Round(TT_DefaultConfig.fontSize);
	TT_DefaultConfig.fontFlags = TT_DefaultConfig.fontFlags:match("^[^,]*");
	
	TT_DefaultConfig.barFontFace, TT_DefaultConfig.barFontSize, TT_DefaultConfig.barFontFlags = NumberFontNormalSmall:GetFont();
	TT_DefaultConfig.barFontSize = Round(TT_DefaultConfig.barFontSize);
	TT_DefaultConfig.barFontFlags = TT_DefaultConfig.barFontFlags:match("^[^,]*");
	
	configDb, cfg = LibFroznFunctions:CreateDbWithLibAceDB("TipTac_Config", TT_DefaultConfig);
	
	self:SetCustomClassColorsConfig();
	
	self:SetTipBackdropConfig();
end

function tt:SetCustomClassColorsConfig()
	local currentConfig = (TT_IsConfigLoaded and cfg or TT_DefaultConfig);
	local numClasses = GetNumClasses();
	
	for i = 1, numClasses do
		local className, classFile = GetClassInfo(i);
		
		if (classFile) then
			local camelCasedClassFile = LibFroznFunctions:CamelCaseText(classFile);
			
			TT_ExtendedConfig.customClassColors[classFile] = CreateColor(unpack(currentConfig["colorCustomClass" .. camelCasedClassFile]));
		end
	end
end

function tt:SetTipBackdropConfig()
	local currentConfig = (TT_IsConfigLoaded and cfg or TT_DefaultConfig);
	
	if (currentConfig.tipBackdropBG == "nil") then
		TT_ExtendedConfig.tipBackdrop.bgFile = nil;
	else
		if (TT_IsConfigLoaded) and (not LibFroznFunctions:TextureExists(currentConfig.tipBackdropBG)) then
			currentConfig.tipBackdropBG = nil;
			configDb:RegisterDefaults(configDb.defaults);
			
			self:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {错误：选项标签页中未设定有效的背景材质 {highlight:Backdrop}。切换到预设背景材质。}");
		end
		
		TT_ExtendedConfig.tipBackdrop.bgFile = currentConfig.tipBackdropBG;
	end
	if (currentConfig.tipBackdropEdge == "nil") then
		TT_ExtendedConfig.tipBackdrop.edgeFile = nil;
	else
		if (TT_IsConfigLoaded) and (not LibFroznFunctions:TextureExists(currentConfig.tipBackdropEdge)) then
			currentConfig.tipBackdropEdge = nil;
			configDb:RegisterDefaults(configDb.defaults);
			
			self:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {错误：选项标签页中未设定有效的边框材质 {highlight:Backdrop}。切换到预设边框材质。}");
		end
		
		TT_ExtendedConfig.tipBackdrop.edgeFile = currentConfig.tipBackdropEdge;
	end
	
	TT_ExtendedConfig.tipBackdrop.tile = (currentConfig.tipBackdropBGLayout == "tile");
	TT_ExtendedConfig.tipBackdrop.edgeSize = currentConfig.backdropEdgeSize;
	
	TT_ExtendedConfig.tipBackdrop.insets.left = currentConfig.backdropInsets;
	TT_ExtendedConfig.tipBackdrop.insets.right = currentConfig.backdropInsets;
	TT_ExtendedConfig.tipBackdrop.insets.top = currentConfig.backdropInsets;
	TT_ExtendedConfig.tipBackdrop.insets.bottom = currentConfig.backdropInsets;
	
	TT_ExtendedConfig.backdropColor:SetRGBA(unpack(currentConfig.tipColor));
	TT_ExtendedConfig.backdropBorderColor:SetRGBA(unpack(currentConfig.tipBorderColor));
	
	self:SetTipPaddingConfig();
end

function tt:SetTipPaddingConfig()
	local currentConfig = (TT_IsConfigLoaded and cfg or TT_DefaultConfig);
	
	if (currentConfig.enableBackdrop) then
		TT_ExtendedConfig.tipPaddingForGameTooltip.right, TT_ExtendedConfig.tipPaddingForGameTooltip.bottom, TT_ExtendedConfig.tipPaddingForGameTooltip.left, TT_ExtendedConfig.tipPaddingForGameTooltip.top = TT_ExtendedConfig.tipBackdrop.insets.right + TT_ExtendedConfig.tipPaddingForGameTooltip.offset, TT_ExtendedConfig.tipBackdrop.insets.bottom + TT_ExtendedConfig.tipPaddingForGameTooltip.offset, TT_ExtendedConfig.tipBackdrop.insets.left + TT_ExtendedConfig.tipPaddingForGameTooltip.offset, TT_ExtendedConfig.tipBackdrop.insets.top + TT_ExtendedConfig.tipPaddingForGameTooltip.offset;
		
		if (not LibFroznFunctions.hasWoWFlavor.GameTooltipSetPaddingWithLeftAndTop) then
			TT_ExtendedConfig.tipPaddingForGameTooltip.right = 0;
			TT_ExtendedConfig.tipPaddingForGameTooltip.bottom = 0;
			TT_ExtendedConfig.tipPaddingForGameTooltip.left = 0;
			TT_ExtendedConfig.tipPaddingForGameTooltip.top = 0;
		end
	else
		TT_ExtendedConfig.tipPaddingForGameTooltip.right, TT_ExtendedConfig.tipPaddingForGameTooltip.bottom, TT_ExtendedConfig.tipPaddingForGameTooltip.left, TT_ExtendedConfig.tipPaddingForGameTooltip.top = 0, 0, 0, 0;
	end
end


function tt:ApplyConfig()
	self:UpdatePixelPerfectScale();
	
	self:SetCustomClassColorsConfig();
	
	self:SetTipBackdropConfig();
	
	if (not TT_IsApplyTipAppearanceAndHooking) then
		return;
	end;
	
	self:SetFontToGameTooltip();
	
	for tip, frameParams in pairs(TT_CacheForFrames) do
		self:SetAppearanceToTip(tip);
	end
	
	self:ResolveTipsToModify();
	
	if (LibFroznFunctions:IsTableEmpty(TT_ExtendedConfig.tipsToModify)) then
		self:UnregisterEvent("ADDON_LOADED");
		self.ADDON_LOADED = nil;
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnApplyConfig", TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
end

function tt:SetFontToGameTooltip()
	if (not TT_ExtendedConfig.oldGameTooltipFontsRemembered) then
		TT_ExtendedConfig.oldGameTooltipText.fontFace, TT_ExtendedConfig.oldGameTooltipText.fontSize, TT_ExtendedConfig.oldGameTooltipText.fontFlags = GameTooltipText:GetFont();
		TT_ExtendedConfig.oldGameTooltipHeaderText.fontFace, TT_ExtendedConfig.oldGameTooltipHeaderText.fontSize, TT_ExtendedConfig.oldGameTooltipHeaderText.fontFlags = GameTooltipHeaderText:GetFont();
		TT_ExtendedConfig.oldGameTooltipTextSmall.fontFace, TT_ExtendedConfig.oldGameTooltipTextSmall.fontSize, TT_ExtendedConfig.oldGameTooltipTextSmall.fontFlags = GameTooltipTextSmall:GetFont();
		
		TT_ExtendedConfig.oldGameTooltipFontsRemembered = true;
	end
	
	if (cfg.modifyFonts) then
		if (not LibFroznFunctions:FontExists(cfg.fontFace)) then
			cfg.fontFace = nil;
			configDb:RegisterDefaults(configDb.defaults);
			
			self:AddMessageToChatFrame("{caption:" .. MOD_NAME .. "}: {错误：在选项标签 {highlight:Font}。未找到有效字体设定。切换回预设字体。}");
		end
		
		GameTooltipText:SetFont(cfg.fontFace, cfg.fontSize, cfg.fontFlags);
		GameTooltipHeaderText:SetFont(cfg.fontFace, cfg.fontSize + cfg.fontSizeDeltaHeader, cfg.fontFlags);
		GameTooltipTextSmall:SetFont(cfg.fontFace, cfg.fontSize + cfg.fontSizeDeltaSmall, cfg.fontFlags);
	else
		if (LibFroznFunctions:FontExists(TT_ExtendedConfig.oldGameTooltipText.fontFace)) then
			GameTooltipText:SetFont(TT_ExtendedConfig.oldGameTooltipText.fontFace, TT_ExtendedConfig.oldGameTooltipText.fontSize, TT_ExtendedConfig.oldGameTooltipText.fontFlags);
		end
		if (LibFroznFunctions:FontExists(TT_ExtendedConfig.oldGameTooltipHeaderText.fontFace)) then
			GameTooltipHeaderText:SetFont(TT_ExtendedConfig.oldGameTooltipHeaderText.fontFace, TT_ExtendedConfig.oldGameTooltipHeaderText.fontSize, TT_ExtendedConfig.oldGameTooltipHeaderText.fontFlags);
		end
		if (LibFroznFunctions:FontExists(TT_ExtendedConfig.oldGameTooltipTextSmall.fontFace)) then
			GameTooltipTextSmall:SetFont(TT_ExtendedConfig.oldGameTooltipTextSmall.fontFace, TT_ExtendedConfig.oldGameTooltipTextSmall.fontSize, TT_ExtendedConfig.oldGameTooltipTextSmall.fontFlags);
		end
	end
	
	LibFroznFunctions:RecalculateSizeOfGameTooltip(GameTooltip);
end

function tt:SetAppearanceToTip(tip)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	self:SetScaleToTip(tip, true);
	self:SetGradientToTip(tip);
	self:SetBackdropToTip(tip);
end

function tt:ResolveTipsToModify()
	if (not TT_IsApplyTipAppearanceAndHooking) then
		return;
	end;
	
	for addOnName, addOnConfig in pairs(TT_ExtendedConfig.tipsToModify) do
		if (LibFroznFunctions:IsAddOnFinishedLoading(addOnName)) then
			if (addOnConfig.frames) then
				for frameName, tipParams in pairs(addOnConfig.frames) do
					LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForLookupFrameName, function()
						local tip = LibFroznFunctions:GetValueFromObjectByPath(_G, frameName);
						
						tt:AddTipToCache(tip, frameName, tipParams);
					end);
				end
				
				wipe(addOnConfig.frames);
			end
			
			local addOnConfig_hookFnForAddOn = addOnConfig.hookFnForAddOn;
			local addOnConfig_waitSecondsForHooking = addOnConfig.waitSecondsForHooking;
			
			wipe(addOnConfig);
			TT_ExtendedConfig.tipsToModify[addOnName] = nil;
			
			if (addOnConfig_hookFnForAddOn) then
				LibFroznFunctions:CallFunctionDelayed(addOnConfig_waitSecondsForHooking, function()
					addOnConfig_hookFnForAddOn(TT_CacheForFrames);
				end);
			end
		end
	end
	
	for tip, tipParams in pairs(TT_TipsToModifyFromOtherMods) do
		self:AddTipToCache(tip, tip:GetDebugName(), tipParams);
	end
	
	wipe(TT_TipsToModifyFromOtherMods);
end

function tt:AddTipToCache(tip, frameName, tipParams)
	if (not TT_IsApplyTipAppearanceAndHooking) then
		return;
	end;
	
	if (type(tip) ~= "table") or (type(tip.GetObjectType) ~= "function") or (TT_CacheForFrames[tip]) then
		return;
	end
	
	TT_CacheForFrames[tip] = {
		frameName = frameName,
		config = ((type(tipParams) == "table") and tipParams or {}),
		currentDisplayParams = {
			isSet = false
		}
	};
	
	if (tipParams.applyAppearance) and (BackdropTemplateMixin) then
		LibFroznFunctions:MixinDifferingObjects(tip, BackdropTemplateMixin);
		
		if (not tipParams.noHooks) then
			LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
				if (tip:IsForbidden()) then
					return;
				end
				
				tip:HookScript("OnSizeChanged", function(...)
					if (tip:IsForbidden()) or (LibFroznFunctions:IsSecretValue(tip:GetWidth())) then
						return;
					end
					
					tip.OnBackdropSizeChanged(...);
				end);
			end);
		end
		
		if (tip.NineSlice) then
			LibFroznFunctions:MixinDifferingObjects(tip.NineSlice, BackdropTemplateMixin);
		end
	end
	
	self:SetAppearanceToTip(tip);
	
	self:ResetCurrentDisplayParams(tip);
	
	if (not tipParams.noHooks) then
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			if (tip:IsForbidden()) then
				return;
			end
			
			tip:HookScript("OnShow", function(tip)
				tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.unknownOnShow);
			end);
			
			if (tip:GetObjectType() == "GameTooltip") then
				LibFroznFunctions:HookSecureFuncIfExists(tip, "Show", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.unknownOnShow);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnit", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.unit);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitAura", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.aura);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitBuff", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.aura);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitDebuff", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.aura);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitBuffByAuraInstanceID", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.aura);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetUnitDebuffByAuraInstanceID", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.aura);
				end);
				LibFroznFunctions:HookScriptOnTooltipSetUnit(tip, function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.unit);
				end);
				LibFroznFunctions:HookScriptOnTooltipSetItem(tip, function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.item);
				end);
				LibFroznFunctions:HookScriptOnTooltipSetSpell(tip, function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.spell);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetAction", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.action);
				end);
				LibFroznFunctions:HookSecureFuncIfExists(tip, "SetHyperlink", function(tip)
					tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.others);
				end);
				
				tip:HookScript("OnTooltipCleared", function(tip)
					if (not tip:IsForbidden()) and (tip:IsShown()) and (tip:GetObjectType() == "GameTooltip") and (tip.shouldRefreshData) then
						return;
					end
					
					tt:ResetCurrentDisplayParams(tip);
					
					if (not tip:IsForbidden()) and (tip:IsShown()) then
						tt:SetCurrentDisplayParams(tip, TT_TIP_CONTENT.unknownOnCleared);
					end
				end);
			end
			
			tip:HookScript("OnHide", function(tip)
				tt:ResetCurrentDisplayParams(tip);
			end);
		end);
	end
	
	if (tipParams.hookFnForFrame) then
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			tipParams.hookFnForFrame(TT_CacheForFrames, tip);
		end);
	end
	
	LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
		tt:ApplyColorLockingFeature(tip);
	end);
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipAddedToCache", TT_CacheForFrames, tip);
end

function tt:SetCurrentDisplayParams(tip, tipContent)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (currentDisplayParams.ignoreNextSetCurrentDisplayParams) then
		currentDisplayParams.ignoreNextSetCurrentDisplayParams = nil;
		
		return;
	end
	
	local currentTime = GetTime();
	
	if ((currentDisplayParams.isSet) or (currentDisplayParams.isSetTemporarily)) and (currentDisplayParams.isSetTimestamp ~= currentTime) then
		self:ResetCurrentDisplayParams(tip, true); 
	end
	
	if (currentDisplayParams.hideTip) then
		self:HideTip(tip);
		return;
	end
	
	local tipContentUnknown = LibFroznFunctions:ExistsInTable(tipContent, { TT_TIP_CONTENT.unknownOnShow, TT_TIP_CONTENT.unknownOnCleared });
	
	if (not ((currentDisplayParams.isSet) or (currentDisplayParams.isSetTemporarily) and (tipContentUnknown))) then
		currentDisplayParams.tipContent = tipContent;
		
		LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipSetCurrentDisplayParams", TT_CacheForFrames, tip, currentDisplayParams, tipContent);
		LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipPostSetCurrentDisplayParams", TT_CacheForFrames, tip, currentDisplayParams, tipContent);
		
		if (tipContentUnknown) then
			currentDisplayParams.isSetTemporarily = true;
		else
			currentDisplayParams.isSet = true;
		end
		
		currentDisplayParams.isSetTimestamp = currentTime;
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipSetHidden", TT_CacheForFrames, tip, currentDisplayParams, tipContent);
	
	if (currentDisplayParams.hideTip) then
		self:HideTip(tip);
		return;
	end
	
	if (currentDisplayParams.hideShoppingTips) then
		self:HideShoppingTips(tip);
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipSetStyling", TT_CacheForFrames, tip, currentDisplayParams, tipContent);
	
	if (tipContent ~= TT_TIP_CONTENT.unknownOnCleared) then 
		LibFroznFunctions:RecalculateSizeOfGameTooltip(tip);
	end

	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipPostSetStyling", TT_CacheForFrames, tip, currentDisplayParams, tipContent);
end

function tt:ResetCurrentDisplayParams(tip, noFireGroupEvent)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not currentDisplayParams.isSet) and (not currentDisplayParams.isSetTemporarily) then
		return;
	end
	
	if (not noFireGroupEvent) then
		LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipResetCurrentDisplayParams", TT_CacheForFrames, tip, currentDisplayParams);
		LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipPostResetCurrentDisplayParams", TT_CacheForFrames, tip, currentDisplayParams);
	end
	
	currentDisplayParams.isSet = false;
	currentDisplayParams.isSetTemporarily = false;
	
	currentDisplayParams.isSetTimestamp = nil;
	
	currentDisplayParams.hideTip = false;
	currentDisplayParams.hideShoppingTips = false;
	currentDisplayParams.ignoreNextSetCurrentDisplayParams = nil;
end

function tt:HideTip(tip)
	if (not tip:IsForbidden()) and (tip:IsShown()) then
		tip:Hide();
	end
end

function tt:HideShoppingTips(tip)
	if (not tip:IsForbidden()) and (tip:IsShown()) then
		GameTooltip_HideShoppingTooltips(tip);
	end
end

function tt:HideTipsIfNeedToBeHidden()
	for tip, frameParams in pairs(TT_CacheForFrames) do
		self:HideTipIfNeedsToBeHidden(tip);
	end
end

function tt:HideTipIfNeedsToBeHidden(tip)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not currentDisplayParams.isSet) and (not currentDisplayParams.isSetTemporarily) then
		return;
	end
	
	if (currentDisplayParams.hideTip) then
		return;
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipSetHidden", TT_CacheForFrames, tip, currentDisplayParams, currentDisplayParams.tipContent);
	
	if (currentDisplayParams.hideTip) then
		self:HideTip(tip);
	
	elseif (currentDisplayParams.hideShoppingTips) then
		self:HideShoppingTips(tip);
	end
end

local isSettingScaleToTip = false;

function tt:SetScaleToTip(tip, noFireGroupEvent)
	if (isSettingScaleToTip) then
		return;
	end
	
	isSettingScaleToTip = false;
	
	if (tip:IsForbidden()) or
			(tip.isEmbedded) and (tip.Tooltip) and 
				((tip.Tooltip:IsForbidden()) or
				(tip.Tooltip:IsShown()) and
					((LibFroznFunctions:IsSecretValue(tip.Tooltip:GetWidth())) or (LibFroznFunctions:IsSecretValue(tip.Icon:GetWidth())))) or
			(LibFroznFunctions:IsSecretValue(tip:GetWidth())) then
		
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) or (not tipParams.applyScaling) then
		return;
	end
	
	local LibQTip;
	
	if (tipParams.isFromLibQTip) then
		LibQTip = LibStub:GetLibrary("LibQTip-1.0", true);
		
		if (LibQTip) and (LibQTip.activeTooltips["SavedInstancesTooltip"] == tip) then
			return;
		end
	end
	
	local tipScale = tip:GetScale();
	local tipEffectiveScale = tip:GetEffectiveScale();
	
	local newTipScale = cfg.gttScale * TT_UIScale / (tipEffectiveScale / tipScale); 
	local newTipEffectiveScale = tipEffectiveScale * newTipScale / tipScale;
	
	if (tipParams.isFromLibQTip) and (LibQTip) then
		LibQTip.layoutCleaner:CleanupLayouts();
	end
	
	if (not tipParams.isFromLibQTip) then 
		LibFroznFunctions:RecalculateSizeOfGameTooltip(tip);
		
		local tipWidthWithNewScaling = tip:GetWidth() * newTipEffectiveScale;
		local tipHeightWithNewScaling = tip:GetHeight() * newTipEffectiveScale;
		
		local leftOffset, rightOffset, topOffset, bottomOffset = tip:GetClampRectInsets();
		
		if (leftOffset) then
			tipWidthWithNewScaling = tipWidthWithNewScaling + leftOffset * newTipEffectiveScale;
		end
		if (rightOffset) then
			tipWidthWithNewScaling = tipWidthWithNewScaling + rightOffset * newTipEffectiveScale;
		end
		if (topOffset) then
			tipHeightWithNewScaling = tipHeightWithNewScaling + topOffset * newTipEffectiveScale;
		end
		if (bottomOffset) then
			tipHeightWithNewScaling = tipHeightWithNewScaling + bottomOffset * newTipEffectiveScale;
		end
		
		local UIParentWidth = UIParent:GetWidth() * TT_UIScale;
		local UIParentHeight = UIParent:GetHeight() * TT_UIScale;
		
		if (tipWidthWithNewScaling > UIParentWidth) or (tipHeightWithNewScaling > UIParentHeight) then
			newTipScale = newTipScale / math.max(tipWidthWithNewScaling / UIParentWidth, tipHeightWithNewScaling / UIParentHeight) * 0.95; 
		end
	end
	
	if (DefaultScaleFrameMixin) and (DefaultScaleFrameMixin.UpdateScale == tip.UpdateScale) then
		if (tip.minScale) then
			newTipScale = math.max(newTipScale, tip.minScale);
		end

		if (tip.maxScale) then
			newTipScale = math.min(newTipScale, tip.maxScale);
		end
	end
	
	if (currentDisplayParams.lastTipScale) and (currentDisplayParams.lastTipScale <= newTipScale) then
		return;
	end
	
	local tipWidth = tip:GetWidth() * tipEffectiveScale;
	local tipHeight = tip:GetHeight() * tipEffectiveScale;
	
	if (tipWidth > 0) and (math.abs((newTipScale / tipScale - 1) * tipWidth) <= 0.5) and (tipHeight > 0) and (math.abs((newTipScale / tipScale - 1) * tipHeight) <= 0.5) then
		return;
	end
	
	isSettingScaleToTip = true;
	tip:SetScale(newTipScale);
	
	currentDisplayParams.lastTipScale = newTipScale;
	
	if (not noFireGroupEvent) then
		LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipRescaled", TT_CacheForFrames, tip, currentDisplayParams);
	end
	
	isSettingScaleToTip = false;
end

function tt:SetGradientToTip(tip)
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	local gradientForFrame = frameParams.gradient;
	
	if (not cfg.enableBackdrop) or (not cfg.gradientTip) or (not tipParams.applyAppearance) then
		if (gradientForFrame) then
			gradientForFrame:Hide();
		end
		
		return;
	end
	
	if (not gradientForFrame) then
		gradientForFrame = tip:CreateTexture();
		
		if (gradientForFrame.SetGradientAlpha) then 
			gradientForFrame:SetColorTexture(1, 1, 1, 1);
		elseif (gradientForFrame.SetGradient) then 
			gradientForFrame:SetColorTexture(1, 1, 1, 1);
		else 
			gradientForFrame:SetTexture("Interface\\AddOns\\" .. MOD_NAME .. "\\media\\gradient");
		end
		
		frameParams.gradient = gradientForFrame;
	end
	
	if (gradientForFrame.SetGradientAlpha) then 
		gradientForFrame:SetGradientAlpha("VERTICAL", 0, 0, 0, 0, unpack(cfg.gradientColor));
	elseif (gradientForFrame.SetGradient) then 
		gradientForFrame:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0), CreateColor(unpack(cfg.gradientColor)));
	else
		gradientForFrame:SetVertexColor(unpack(cfg.gradientColor));
	end
	
	gradientForFrame:SetPoint("TOPLEFT", self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipBackdrop.insets.left, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop), -self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipBackdrop.insets.top, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop));
	gradientForFrame:SetPoint("BOTTOMRIGHT", tip, "TOPRIGHT", -self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipBackdrop.insets.right, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop), -cfg.gradientHeight);
	
	gradientForFrame:Show();
end

function tt:AddModifiedTip(tipNameOrFrame, noHooks)
	self:AddModifiedTipExtended(tipNameOrFrame, {
		applyAppearance = true,
		applyScaling = true,
		applyAnchor = false,
		noHooks = noHooks
	});
end

function tt:AddModifiedTipExtended(tipNameOrFrame, tipParams)
	local tip;
	
	if (type(tipNameOrFrame) == "string") then
		tip = LibFroznFunctions:GetValueFromObjectByPath(_G, tipNameOrFrame);
	else
		tip = tipNameOrFrame;
	end
	
	if (type(tip) ~= "table") or (type(tip.GetObjectType) ~= "function") or (TT_CacheForFrames[tip]) then
		return;
	end
	
	TT_TipsToModifyFromOtherMods[tip] = tipParams;
	
	self:ApplyConfig();
end

function tt:PLAYER_REGEN_ENABLED(event)
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnPlayerRegenEnabled", TT_CacheForFrames);
end

function tt:PLAYER_REGEN_DISABLED(event)
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnPlayerRegenDisabled", TT_CacheForFrames);
end

function tt:UPDATE_BONUS_ACTIONBAR(event)
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnUpdateBonusActionbar", TT_CacheForFrames);
end

function tt:MODIFIER_STATE_CHANGED(event)
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnModifierStateChanged", TT_CacheForFrames);
end

tt:RegisterEvent("PLAYER_REGEN_ENABLED");
tt:RegisterEvent("PLAYER_REGEN_DISABLED");
tt:RegisterEvent("UPDATE_BONUS_ACTIONBAR");
tt:RegisterEvent("MODIFIER_STATE_CHANGED");

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			hooksecurefunc(tip, "SetScale", function(tip)
				tt:SetScaleToTip(tip);
			end);
		end);
	end,
	OnTipSetStyling = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		tt:SetScaleToTip(tip);
	end,
	OnTipResized = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:SetScaleToTip(tip);
	end,
	OnTipRescaled = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:SetGradientToTip(tip);
	end,
	OnPlayerRegenEnabled = function(self, TT_CacheForFrames)
		tt:HideTipsIfNeedToBeHidden();
	end,
	OnPlayerRegenDisabled = function(self, TT_CacheForFrames)
		tt:HideTipsIfNeedToBeHidden();
	end,
	OnUpdateBonusActionbar = function(self, TT_CacheForFrames)
		tt:HideTipsIfNeedToBeHidden();
	end,
	OnModifierStateChanged = function(self, TT_CacheForFrames)
		tt:HideTipsIfNeedToBeHidden();
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		currentDisplayParams.lastTipScale = nil;
	end
}, MOD_NAME .. " - Apply Config");


local isSettingBackdropToTip = false;

function tt:SetBackdropToTip(tip)
	if (isSettingBackdropToTip) then
		return;
	end
	
	isSettingBackdropToTip = false;
	
	if (tip:IsForbidden()) or
			(LibFroznFunctions:HasTipTaintedWidgetContainer(tip)) or
			(tip.isEmbedded) and (tip.Tooltip) and 
				((tip.Tooltip:IsForbidden()) or
				(tip.Tooltip:IsShown()) and
					((LibFroznFunctions:IsSecretValue(tip.Tooltip:GetWidth())) or (LibFroznFunctions:IsSecretValue(tip.Icon:GetWidth())))) or
			(LibFroznFunctions:IsSecretValue(tip:GetWidth())) then
		
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not cfg.enableBackdrop) or (not tipParams.applyAppearance) then
		return;
	end
	
	if (tip.NineSlice) then
		LibFroznFunctions:StripTextures(tip.NineSlice);
		
		tip.NineSlice.layoutType = nil;
		tip.NineSlice.layoutTextureKit = nil;
		tip.NineSlice.backdropInfo = nil;
	end
	
	tip.layoutType = nil;
	tip.layoutTextureKit = nil;
	tip.backdropInfo = nil;
	
	local isAddOnElvUI_MerathilisUILoaded = LibFroznFunctions:IsAddOnFinishedLoading("ElvUI_MerathilisUI");
	
	if (isAddOnElvUI_MerathilisUILoaded) then
		tip.__shadow = true;
		tip.__MERSkin = true;
	end
	
	local isAddOnAddOnSkinsLoaded = LibFroznFunctions:IsAddOnFinishedLoading("AddOnSkins");
	
	if (isAddOnAddOnSkinsLoaded) then
		tip.isSkinned = true;
	end
	
	local tipName = tip:GetName();
	
	if (tipName) then
		if (tipName:match("^DropDownList(%d+)")) or (tipName:match("^L_DropDownList(%d+)")) or (tipName:match("^LibDropDownMenu_List(%d+)")) then
			local dropDownListBackdrop = _G[tipName.."Backdrop"];
			local dropDownListMenuBackdrop = _G[tipName.."MenuBackdrop"];
			
			LibFroznFunctions:StripTextures(dropDownListBackdrop);
			if (dropDownListBackdrop.Bg) then
				dropDownListBackdrop.Bg:SetTexture(nil);
				dropDownListBackdrop.Bg:SetAtlas(nil);
			end
			
			if (dropDownListMenuBackdrop.NineSlice) then
				LibFroznFunctions:StripTextures(dropDownListMenuBackdrop.NineSlice);
			else
				LibFroznFunctions:StripTextures(dropDownListMenuBackdrop);
			end
			
			local isAddOnElvUILoaded = LibFroznFunctions:IsAddOnFinishedLoading("ElvUI");
			
			if (isAddOnElvUILoaded) then
				tip.template = "Default";
				dropDownListBackdrop.template = "Default";
				dropDownListMenuBackdrop.template = "Default";
			end
			
			if (isAddOnElvUI_MerathilisUILoaded) then
				dropDownListBackdrop.__MERSkin = true;
				dropDownListMenuBackdrop.__MERSkin = true;
			end
		end
	end
	
	isSettingBackdropToTip = true;
	self:SetBackdropLocked(tip, TT_ExtendedConfig.tipBackdrop);
	
	self:SetBackdropAndBackdropBorderColorToTip(tip)
	
	self:SetPaddingToTip(tip);
	
	isSettingBackdropToTip = false;
end

local isSettingBackdropAndBackdropBorderColorToTip = false;

function tt:SetBackdropAndBackdropBorderColorToTip(tip)
	if (isSettingBackdropAndBackdropBorderColorToTip) then
		return;
	end
	
	isSettingBackdropAndBackdropBorderColorToTip = false;
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	local backdropColor = frameParams.currentDisplayParams.lockedBackdropColor and frameParams.currentDisplayParams.lockedBackdropColor or TT_ExtendedConfig.backdropColor;
	local backdropBorderColor = frameParams.currentDisplayParams.lockedBackdropBorderColor and frameParams.currentDisplayParams.lockedBackdropBorderColor or TT_ExtendedConfig.backdropBorderColor;
	
	isSettingBackdropAndBackdropBorderColorToTip = true;
	self:SetBackdropColorLocked(tip, backdropColor:GetRGBA());
	self:SetBackdropBorderColorLocked(tip, backdropBorderColor:GetRGBA());
	isSettingBackdropAndBackdropBorderColorToTip = false;
end

local isSettingPaddingToTip = false;
 
function tt:SetPaddingToTip(tip)
	if (isSettingPaddingToTip) then
		return;
	end
	
	isSettingPaddingToTip = false;
	
	if (tip:IsForbidden()) then
		return;
	end
	
	if (tip:GetObjectType() ~= "GameTooltip") then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	local oldPaddingRight, oldPaddingBottom, oldPaddingLeft, oldPaddingTop = tip:GetPadding();
	oldPaddingLeft = oldPaddingLeft or 0;
	oldPaddingTop = oldPaddingTop or 0;
	
	if (LibFroznFunctions:IsSecretValue(oldPaddingRight)) then
		return;
	end
	
	local newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop;
	
	local itemTooltip = tip.ItemTooltip;
	local isItemTooltipShown = (itemTooltip and itemTooltip:IsShown());
	local isBottomFontStringShown = (tip.BottomFontString and tip.BottomFontString:IsShown());
	
	isSettingPaddingToTip = true;
	
	if (isItemTooltipShown) then
		local itemWidth, itemHeight = itemTooltip:GetSize();
		
		if (LibFroznFunctions:IsSecretValue(itemWidth)) then
			isSettingPaddingToTip = false;
			return;
		end
		
		tip:SetPadding(0, 0, 0, 0);
		
		GameTooltip_CalculatePadding(tip);
		
		newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop = tip:GetPadding();
		newPaddingLeft = newPaddingLeft or 0;
		newPaddingTop = newPaddingTop or 0;
	else
		newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop = 0, 0, 0, 0;
	end
	
	newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop = newPaddingRight + self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipPaddingForGameTooltip.right, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop), newPaddingBottom + self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipPaddingForGameTooltip.bottom, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop), newPaddingLeft + self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipPaddingForGameTooltip.left, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop), newPaddingTop + self:GetNearestPixelSize(tip, TT_ExtendedConfig.tipPaddingForGameTooltip.top, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	
	newPaddingRight = newPaddingRight + (currentDisplayParams.extraPaddingRightForMinimumWidth or 0) + (currentDisplayParams.extraPaddingRightForCloseButton or 0);
	newPaddingBottom = newPaddingBottom + (currentDisplayParams.extraPaddingBottomForBars or 0) + (currentDisplayParams.extraPaddingBottomForRemovedUnwantedLines or 0);
	
	newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop = self:GetNearestPixelSize(tip, newPaddingRight), self:GetNearestPixelSize(tip, newPaddingBottom), self:GetNearestPixelSize(tip, newPaddingLeft), self:GetNearestPixelSize(tip, newPaddingTop);
	
	local tipEffectiveScale = tip:GetEffectiveScale();
	
	if (math.abs((newPaddingRight - oldPaddingRight) * tipEffectiveScale) <= 0.5) and (math.abs((newPaddingBottom - oldPaddingBottom) * tipEffectiveScale) <= 0.5) and (math.abs((newPaddingLeft - oldPaddingLeft) * tipEffectiveScale) <= 0.5) and (math.abs((newPaddingTop - oldPaddingTop) * tipEffectiveScale) <= 0.5) then
		isSettingPaddingToTip = false;
		return;
	end
	
	tip:SetPadding(newPaddingRight, newPaddingBottom, newPaddingLeft, newPaddingTop);
	
	if (isItemTooltipShown) then
		if (isBottomFontStringShown) then
			itemTooltip:SetPoint("BOTTOMLEFT", tip.BottomFontString, "TOPLEFT", 0 + TT_ExtendedConfig.tipPaddingForGameTooltip.left, 10 + TT_ExtendedConfig.tipPaddingForGameTooltip.bottom);
		else
			itemTooltip:SetPoint("BOTTOMLEFT", 10 + TT_ExtendedConfig.tipPaddingForGameTooltip.left, 13 + TT_ExtendedConfig.tipPaddingForGameTooltip.bottom);
		end
	end
	
	isSettingPaddingToTip = false;
end

local isHandlingSizeChange = false;
 
LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			if (tip:IsForbidden()) then
				return;
			end
			
			tip:HookScript("OnSizeChanged", function(tip)
				if (isHandlingSizeChange) then
					return;
				end
				
				isHandlingSizeChange = false;
				
				local frameParams = TT_CacheForFrames[tip];
				
				if (not frameParams) then
					return;
				end
				
				local currentDisplayParams = frameParams.currentDisplayParams;
				
				if (not currentDisplayParams.isSet) and (not currentDisplayParams.isSetTemporarily) then
					return;
				end
				
				isHandlingSizeChange = true;
				
				LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnTipResized", TT_CacheForFrames, tip, currentDisplayParams);
				
				tt:SetPaddingToTip(tip);
				
				LibFroznFunctions:RecalculateSizeOfGameTooltip(tip);
				
				isHandlingSizeChange = false;
			end);
		end);
	end,
	OnApplyTipAppearanceAndHooking = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		hooksecurefunc("SharedTooltip_SetBackdropStyle", function(tip, style, embedded)
			tt:SetBackdropToTip(tip);
		end);
		
		hooksecurefunc("GameTooltip_CalculatePadding", function(tip)
			tt:SetPaddingToTip(tip);
		end);
	end,
	OnTipSetStyling = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		if (LibFroznFunctions:ExistsInTable(tipContent, { TT_TIP_CONTENT.unit, TT_TIP_CONTENT.unknownOnShow })) then
			tt:SetPaddingToTip(tip);
		end
	end,
	OnTipRescaled = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:SetBackdropToTip(tip);
		
		tt:SetPaddingToTip(tip);
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		currentDisplayParams.lockedBackdropInfo = TT_ExtendedConfig.tipBackdrop;
		
		if (currentDisplayParams.lockedBackdropColor) then
			currentDisplayParams.lockedBackdropColor:SetRGBA(TT_ExtendedConfig.backdropColor:GetRGBA());
		else
			currentDisplayParams.lockedBackdropColor = CreateColor(TT_ExtendedConfig.backdropColor:GetRGBA());
		end
		
		if (currentDisplayParams.lockedBackdropBorderColor) then
			currentDisplayParams.lockedBackdropBorderColor:SetRGBA(TT_ExtendedConfig.backdropBorderColor:GetRGBA());
		else
			currentDisplayParams.lockedBackdropBorderColor = CreateColor(TT_ExtendedConfig.backdropBorderColor:GetRGBA());
		end
		
		currentDisplayParams.extraPaddingRightForMinimumWidth = nil;
		currentDisplayParams.extraPaddingRightForCloseButton = nil;
		currentDisplayParams.extraPaddingBottomForBars = nil;
		currentDisplayParams.extraPaddingBottomForRemovedUnwantedLines = nil;
	end,
	OnTipPostResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:SetBackdropAndBackdropBorderColorToTip(tip);
		
		tt:SetPaddingToTip(tip);
	end
}, MOD_NAME .. " - Tooltip Backdrop");


function tt:ApplyColorLockingFeature(tip)
	local function colorLockingFnForApplySetClearBackdrop(tip, frame)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) or (not frameParams.currentDisplayParams.lockedBackdropInfo) then
			return;
		end
		
		tt:SetBackdropLocked(frame or tip, frameParams.currentDisplayParams.lockedBackdropInfo);
	end
	
	local function colorLockingFnForSetBackdropColor(tip, frame)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) or (not frameParams.currentDisplayParams.lockedBackdropColor) then
			return;
		end
		
		tt:SetBackdropColorLocked(frame or tip, frameParams.currentDisplayParams.lockedBackdropColor:GetRGBA());
	end
	
	local function colorLockingFnForSetBackdropBorderColor(tip, frame)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) or (not frameParams.currentDisplayParams.lockedBackdropBorderColor) then
			return;
		end
		
		tt:SetBackdropBorderColorLocked(frame or tip, frameParams.currentDisplayParams.lockedBackdropBorderColor:GetRGBA());
	end
	
	local function colorLockingFnForSetCenterColor(tip, frame)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) or (not frameParams.currentDisplayParams.lockedBackdropColor) then
			return;
		end
		
		tt:SetCenterColorLocked(frame or tip, frameParams.currentDisplayParams.lockedBackdropColor:GetRGBA());
	end
	
	local function colorLockingFnForSetBorderColor(tip, frame)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) or (not frameParams.currentDisplayParams.lockedBackdropBorderColor) then
			return;
		end
		
		tt:SetBorderColorLocked(frame or tip, frameParams.currentDisplayParams.lockedBackdropBorderColor:GetRGBA());
	end
	
	if (tip.ApplyBackdrop) then
		hooksecurefunc(tip, "ApplyBackdrop", function(tip)
			colorLockingFnForApplySetClearBackdrop(tip);
		end);
	end
	if (tip.SetBackdrop) then
		hooksecurefunc(tip, "SetBackdrop", function(tip)
			colorLockingFnForApplySetClearBackdrop(tip);
		end);
	end
	if (tip.ClearBackdrop) then
		hooksecurefunc(tip, "ClearBackdrop", function(tip)
			colorLockingFnForApplySetClearBackdrop(tip);
		end);
	end
	if (tip.SetBackdropColor) then
		hooksecurefunc(tip, "SetBackdropColor", function(tip)
			colorLockingFnForSetBackdropColor(tip);
		end);
	end
	if (tip.SetBackdropBorderColor) then
		hooksecurefunc(tip, "SetBackdropBorderColor", function(tip)
			colorLockingFnForSetBackdropBorderColor(tip);
		end);
	end
	if (tip.SetCenterColor) then
		hooksecurefunc(tip, "SetCenterColor", function(tip)
			colorLockingFnForSetCenterColor(tip);
		end);
	end
	if (tip.SetBorderColor) then
		hooksecurefunc(tip, "SetBorderColor", function(tip)
			colorLockingFnForSetBorderColor(tip);
		end);
	end
	
	if (tip.NineSlice) then
		if (tip.NineSlice.ApplyBackdrop) then
			hooksecurefunc(tip.NineSlice, "ApplyBackdrop", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForApplySetClearBackdrop(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.SetBackdrop) then
			hooksecurefunc(tip.NineSlice, "SetBackdrop", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForApplySetClearBackdrop(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.ClearBackdrop) then
			hooksecurefunc(tip.NineSlice, "ClearBackdrop", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForApplySetClearBackdrop(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.SetBackdropColor) then
			hooksecurefunc(tip.NineSlice, "SetBackdropColor", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForSetBackdropColor(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.SetBackdropBorderColor) then
			hooksecurefunc(tip.NineSlice, "SetBackdropBorderColor", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForSetBackdropBorderColor(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.SetCenterColor) then
			hooksecurefunc(tip.NineSlice, "SetCenterColor", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForSetCenterColor(tip:GetParent(), tip);
			end);
		end
		if (tip.NineSlice.SetBorderColor) then
			hooksecurefunc(tip.NineSlice, "SetBorderColor", function(tip)
				if (tip:IsForbidden()) then
					return;
				end
				
				colorLockingFnForSetBorderColor(tip:GetParent(), tip);
			end);
		end
	end
end

local isSettingBackdropLocked = false;

function tt:SetBackdropLocked(tip, backdropInfo)
	if (isSettingBackdropLocked) then
		return;
	end
	
	isSettingBackdropLocked = false;
	
	if (tip:IsForbidden()) or (LibFroznFunctions:IsSecretValue(tip:GetWidth())) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not cfg.enableBackdrop) or (not tipParams.applyAppearance) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (frameParams) then
		frameParams.currentDisplayParams.lockedBackdropInfo = backdropInfo;
	end
	
	local newBackDropInfo = CopyTable(backdropInfo);
	
	newBackDropInfo.edgeSize = self:GetNearestPixelSize(tip, newBackDropInfo.edgeSize, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	
	newBackDropInfo.insets.left = self:GetNearestPixelSize(tip, newBackDropInfo.insets.left, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	newBackDropInfo.insets.right = self:GetNearestPixelSize(tip, newBackDropInfo.insets.right, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	newBackDropInfo.insets.top = self:GetNearestPixelSize(tip, newBackDropInfo.insets.top, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	newBackDropInfo.insets.bottom = self:GetNearestPixelSize(tip, newBackDropInfo.insets.bottom, cfg.pixelPerfectBackdrop, cfg.pixelPerfectBackdrop);
	
	isSettingBackdropLocked = true;
	tip:SetBackdrop(newBackDropInfo);
	isSettingBackdropLocked = false;
end

local isSettingBackdropColorLocked = false;

function tt:SetBackdropColorLocked(tip, r, g, b, a)
	if (isSettingBackdropColorLocked) then
		return;
	end
	
	isSettingBackdropColorLocked = false;
	
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (frameParams) then
		if (frameParams.currentDisplayParams.lockedBackdropColor) then
			frameParams.currentDisplayParams.lockedBackdropColor:SetRGBA(r, g, b, a);
		else
			frameParams.currentDisplayParams.lockedBackdropColor = CreateColor(r, g, b, a);
		end
	end
	
	isSettingBackdropColorLocked = true;
	tip:SetBackdropColor(r, g, b, a);
	isSettingBackdropColorLocked = false;
end

local isSettingBackdropBorderColorLocked = false;

function tt:SetBackdropBorderColorLocked(tip, r, g, b, a)
	if (isSettingBackdropBorderColorLocked) then
		return;
	end
	
	isSettingBackdropBorderColorLocked = false;
	
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (frameParams) then
		if (frameParams.currentDisplayParams.lockedBackdropBorderColor) then
			frameParams.currentDisplayParams.lockedBackdropBorderColor:SetRGBA(r, g, b, a);
		else
			frameParams.currentDisplayParams.lockedBackdropBorderColor = CreateColor(r, g, b, a);
		end
	end
	
	isSettingBackdropBorderColorLocked = true;
	tip:SetBackdropBorderColor(r, g, b, a);
	isSettingBackdropBorderColorLocked = false;
end

local isSettingCenterColorLocked = false;

function tt:SetCenterColorLocked(tip, r, g, b, a)
	if (isSettingCenterColorLocked) then
		return;
	end
	
	isSettingCenterColorLocked = false;
	
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (frameParams) then
		if (frameParams.currentDisplayParams.lockedBackdropColor) then
			frameParams.currentDisplayParams.lockedBackdropColor:SetRGBA(r, g, b, a);
		else
			frameParams.currentDisplayParams.lockedBackdropColor = CreateColor(r, g, b, a);
		end
	end
	
	isSettingCenterColorLocked = true;
	tip:SetCenterColor(r, g, b, a);
	isSettingCenterColorLocked = false;
end

local isSettingBorderColorLocked = false;

function tt:SetBorderColorLocked(tip, r, g, b, a)
	if (isSettingBorderColorLocked) then
		return;
	end
	
	isSettingBorderColorLocked = false;
	
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not tipParams.applyAppearance) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (frameParams) then
		if (frameParams.currentDisplayParams.lockedBackdropBorderColor) then
			frameParams.currentDisplayParams.lockedBackdropBorderColor:SetRGBA(r, g, b, a);
		else
			frameParams.currentDisplayParams.lockedBackdropBorderColor = CreateColor(r, g, b, a);
		end
	end
	
	isSettingBorderColorLocked = true;
	tip:SetBorderColor(r, g, b, a);
	isSettingBorderColorLocked = false;
end

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	SetBackdropBorderColorLocked = function(self, tip, r, g, b, a)
		tt:SetBackdropBorderColorLocked(tip, r, g, b, a);
	end
}, MOD_NAME .. " - Color Locking Feature");


function tt:SetClampRectInsetsToTip(tip, left, right, top, bottom)
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not frameParams.originalOffsetsForPreventingOffScreenAvailable) then
		return;
	end
	
	currentDisplayParams.modifiedOffsetsForPreventingOffScreen = true;
	currentDisplayParams.failedResetModifiedOffsetsForPreventingOffScreen = nil;
	
	tip:SetClampRectInsets(left, right, top, bottom);
end

function tt:ResetClampRectInsetsToTip(tip, onlyConsiderFailedReset)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not frameParams.originalOffsetsForPreventingOffScreenAvailable) then
		return;
	end
	
	if (not currentDisplayParams.modifiedOffsetsForPreventingOffScreen) then
		return;
	end
	
	if (tip:IsForbidden()) then
		currentDisplayParams.failedResetModifiedOffsetsForPreventingOffScreen = true;
		return;
	end
	
	if (onlyConsiderFailedReset) and (not currentDisplayParams.failedResetModifiedOffsetsForPreventingOffScreen) then
		return;
	end
	
	currentDisplayParams.modifiedOffsetsForPreventingOffScreen = nil;
	currentDisplayParams.failedResetModifiedOffsetsForPreventingOffScreen = nil;
	
	tip:SetClampRectInsets(frameParams.originalLeftOffsetForPreventingOffScreen, frameParams.originalRightOffsetForPreventingOffScreen, frameParams.originalTopOffsetForPreventingOffScreen, frameParams.originalBottomOffsetForPreventingOffScreen);
end

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		if (tip:IsForbidden()) then
			return;
		end
		
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local leftOffset, rightOffset, topOffset, bottomOffset = tip:GetClampRectInsets();
		
		if (leftOffset) and (rightOffset) and (topOffset) and (bottomOffset) then
			frameParams.originalOffsetsForPreventingOffScreenAvailable = true;
			frameParams.originalLeftOffsetForPreventingOffScreen, frameParams.originalRightOffsetForPreventingOffScreen, frameParams.originalTopOffsetForPreventingOffScreen, frameParams.originalBottomOffsetForPreventingOffScreen = leftOffset, rightOffset, topOffset, bottomOffset;
		end
	end,
	OnTipSetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		tt:ResetClampRectInsetsToTip(tip, true);
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:ResetClampRectInsetsToTip(tip);
	end,
	SetClampRectInsetsToTip = function(self, tip, left, right, top, bottom)
		tt:SetClampRectInsetsToTip(tip, left, right, top, bottom);
	end
}, MOD_NAME .. " - Preventing Off-Screen");


function tt:SetAnchorToTip(tip)
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not cfg.enableAnchor) or (not tipParams.applyAnchor) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not currentDisplayParams.defaultAnchored) then
		return;
	end
	
	local anchorFrameName, anchorType, anchorPoint = currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType or TT_ExtendedConfig.defaultAnchorType, currentDisplayParams.anchorPoint or TT_ExtendedConfig.defaultAnchorPoint;
	
	local offsetX, offsetY
	
	if (tip:GetObjectType() == "GameTooltip") then
		local tipAnchorType = tip:GetAnchorType();
		
		if (tipAnchorType == "ANCHOR_CURSOR") or (tipAnchorType == "ANCHOR_CURSOR_RIGHT") then
			return;
		end
		
		if (anchorType == "normal") or (anchorType == "mouse") or (anchorType == "parent") then
			if (tipAnchorType ~= "ANCHOR_NONE") then
				tip:SetAnchorType("ANCHOR_NONE");
			end
		end
	end
	
	local function anchorFn(anchorPoint, mirrorAnchorPoint, anchorFrame, targetFrame, referenceFrame)
		local offsetX, offsetY = LibFroznFunctions:GetOffsetsForAnchorPoint(anchorPoint, anchorFrame, targetFrame, referenceFrame);
		
		if (not offsetX) or (not offsetY) then
			return false;
		end
		
		targetFrame:ClearAllPoints();
		
		if (mirrorAnchorPoint) then
			targetFrame:SetPoint(LibFroznFunctions:MirrorAnchorPointCentered(anchorPoint), referenceFrame, anchorPoint, offsetX, offsetY);
		else
			targetFrame:SetPoint(anchorPoint, referenceFrame, offsetX, offsetY);
		end
		
		return true;
	end
	
	if (anchorType == "normal") then
		anchorFn(anchorPoint, false, tt, tip, UIParent);
	elseif (anchorType == "mouse") then
		self:AnchorTipToMouse(tip);
		
		return;
	elseif (anchorType == "parent") then
		local parentFrame = currentDisplayParams.defaultAnchoredParentFrame;
		
		if (parentFrame) and (parentFrame ~= UIParent) then
			local anchored = anchorFn(anchorPoint, true, parentFrame, tip, UIParent);
			
			if (not anchored) then
				anchorFn(anchorPoint, false, tt, tip, UIParent);
			end
		else
			anchorFn(anchorPoint, false, tt, tip, UIParent);
		end
	end
	
	LibFroznFunctions:RefreshAnchorShoppingTooltips(tip);
end

function tt:AnchorTipToMouse(tip)
	if (tip:IsForbidden()) then
		return;
	end
	
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	local tipParams = frameParams.config;
	
	if (not cfg.enableAnchor) or (not tipParams.applyAnchor) then
		return;
	end
	
	if (not currentDisplayParams.defaultAnchored) then
		return;
	end
	
	local anchorFrameName, anchorType, anchorPoint = currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType or TT_ExtendedConfig.defaultAnchorType, currentDisplayParams.anchorPoint or TT_ExtendedConfig.defaultAnchorPoint;
	
	if (tip:GetObjectType() == "GameTooltip") then
		local tipAnchorType = tip:GetAnchorType();
		
		if (tipAnchorType == "ANCHOR_CURSOR") or (tipAnchorType == "ANCHOR_CURSOR_RIGHT") then
			return;
		end
		
		if (anchorType == "mouse") then
			if (tipAnchorType ~= "ANCHOR_NONE") then
				tip:SetAnchorType("ANCHOR_NONE");
			end
		end
	end
	
	if (anchorType == "mouse") then
		local x, y = LibFroznFunctions:GetCursorPosition();
		
		tip:ClearAllPoints();
		tip:SetPoint(anchorPoint, UIParent, "BOTTOMLEFT", self:GetNearestPixelSize(tip, x + cfg.mouseOffsetX, false, true), self:GetNearestPixelSize(tip, y + cfg.mouseOffsetY, false, true));
	end
	
	LibFroznFunctions:RefreshAnchorShoppingTooltips(tip);
end

function tt:GetAnchorPosition(tip)
	local frameParams = TT_CacheForFrames[tip];
	
	local isUnit;
	
	if (frameParams) then
		if (frameParams.currentDisplayParams.tipContent == TT_TIP_CONTENT.unit) then
			isUnit = true;
		elseif (frameParams.currentDisplayParams.tipContent == TT_TIP_CONTENT.aura) then
			isUnit = false;
		end
	end
	
	local mouseFocus = LibFroznFunctions:GetMouseFocus();
	
	if (isUnit == nil) then
		isUnit = (UnitExists("mouseover")) and (not UnitIsUnit("mouseover", "player")) or (mouseFocus and mouseFocus.GetAttribute and mouseFocus:GetAttribute("unit")); 
	end
	
	local anchorFrameName = (LibFroznFunctions:WorldFrameIsMouseMotionFocus() and "World" or "Frame") .. (isUnit and "Unit" or "Tip");
	local var = "anchor" .. anchorFrameName;
	
	local anchorOverride = "";
	
	local inCombat = UnitAffectingCombat("player");
	local anchorOverridePartInCombat = (inCombat and "InCombat" or "");
	
	if (cfg["enableAnchorOverride" .. anchorFrameName .. "DuringChallengeMode" .. anchorOverridePartInCombat]) and (LibFroznFunctions.hasWoWFlavor.challengeMode) and (C_ChallengeMode.IsChallengeModeActive()) then
		local difficultyID = select(3, GetInstanceInfo());
		
		if (difficultyID) then
			local isChallengeMode = select(4, GetDifficultyInfo(difficultyID));
			
			if (isChallengeMode) then
				local timerID = GetWorldElapsedTimers();
				local _, elapsedTime, timerType = GetWorldElapsedTime(timerID);
				
				if (timerType == LFF_WORLD_ELAPSED_TIMER_TYPES.ChallengeMode) and (elapsedTime >= 0) then
					anchorOverride = "DuringChallengeMode" .. anchorOverridePartInCombat;
				end
			end
		end
	end
	
	if (anchorOverride == "") and (cfg["enableAnchorOverride" .. anchorFrameName .. "DuringInstance" .. anchorOverridePartInCombat]) and (IsInInstance()) then
		anchorOverride = "DuringInstance" .. anchorOverridePartInCombat;
	end
	
	if (anchorOverride == "") and (cfg["enableAnchorOverride" .. anchorFrameName .. "DuringSkyriding"]) and (LibFroznFunctions.hasWoWFlavor.skyriding) then
		local bonusBarIndex = GetBonusBarIndex(); 
		
		if (bonusBarIndex == 11) then
			anchorOverride = "DuringSkyriding";
		end
	end
	
	if (anchorOverride == "") and (cfg["enableAnchorOverride" .. anchorFrameName .. "InCombat"]) and (inCombat) then
		anchorOverride = "InCombat";
	end
	
	local anchorType, anchorPoint = cfg[var .. "Type" .. anchorOverride], cfg[var .. "Point" .. anchorOverride];
	
	if (not tip:IsForbidden()) then
		if (cfg.enableAnchorOverrideCF) and (anchorFrameName == "FrameTip") and (LibFroznFunctions:ExistsInTable(tip, { GameTooltip, BattlePetTooltip, PetJournalPrimaryAbilityTooltip })) then
			local tipOwner = ((tip == GameTooltip) and (tip:GetOwner())) or ((frameParams) and (frameParams.currentDisplayParams.defaultAnchoredParentFrame));
			
			if (tipOwner) and (LibFroznFunctions:IsFrameBackInFrameChain(tipOwner, {
						"^ChatFrame(%d+)",
						(LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Communities") and CommunitiesFrame.Chat.MessageFrame),
						"^WIM3_msgFrame(%d+)ScrollingMessageFrame"
					}, 1)) then
				
				return anchorFrameName, cfg.anchorOverrideCFType, cfg.anchorOverrideCFPoint;
			end
		end
	end
	
	return anchorFrameName, anchorType, anchorPoint;
end

function tt:AnchorTipToMouseOnUpdate(tip)
	if (tip:IsForbidden()) then
		return;
	end
	
	tip:HookScript("OnUpdate", function(tip)
		tt:AnchorTipToMouse(tip);
	end);
end

function tt:SetDefaultAnchorHook(tip, parent)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	currentDisplayParams.defaultAnchored = true;
	currentDisplayParams.defaultAnchoredParentFrame = parent;
	
	currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType, currentDisplayParams.anchorPoint = self:GetAnchorPosition(tip);
	
	self:SetAnchorToTip(tip);
end

function tt:SetAnchorToTipsIfNeedToBeSet()
	for tip, frameParams in pairs(TT_CacheForFrames) do
		self:SetAnchorToTipIfNeedsToBeSet(tip);
	end
end

function tt:SetAnchorToTipIfNeedsToBeSet(tip)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (not currentDisplayParams.isSet) and (not currentDisplayParams.isSetTemporarily) then
		return;
	end
	
	local tipParams = frameParams.config;
	
	if (not cfg.enableAnchor) or (not tipParams.applyAnchor) then
		return;
	end
	
	if (not currentDisplayParams.defaultAnchored) then
		return;
	end
	
	currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType, currentDisplayParams.anchorPoint = self:GetAnchorPosition(tip);
	
	self:SetAnchorToTip(tip);
end

function tt:ResetCurrentDisplayParamsForAnchoring(tip, resetOnlyDefaultAnchor)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	if (tip:IsForbidden()) or (not tip:IsShown()) then 
		currentDisplayParams.defaultAnchored = false;
		currentDisplayParams.defaultAnchoredParentFrame = nil;
	end
	
	if (resetOnlyDefaultAnchor) then
		return;
	end
	
	currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType, currentDisplayParams.anchorPoint = nil, nil, nil;
end

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (not tipParams.applyAnchor) then
			return;
		end
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			if (tip:IsForbidden()) then
				return;
			end
			
			if (tip:GetObjectType() == "GameTooltip") then
				hooksecurefunc(tip, "SetOwner", function(tip, owner, anchor, xOffset, yOffset)
					tt:ResetCurrentDisplayParamsForAnchoring(tip, true);
				end);
			end
		end);
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			tt:AnchorTipToMouseOnUpdate(tip);
		end);
	end,
	OnTipSetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		currentDisplayParams.defaultAnchored = not not currentDisplayParams.defaultAnchored;
		
		currentDisplayParams.anchorFrameName, currentDisplayParams.anchorType, currentDisplayParams.anchorPoint = tt:GetAnchorPosition(tip);
	end,
	OnTipSetStyling = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		tt:SetAnchorToTip(tip);
	end,
	OnTipPostSetStyling = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		LibFroznFunctions:RefreshAnchorShoppingTooltips(tip);
	end,
	OnTipRescaled = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:AnchorTipToMouse(tip);
		
		LibFroznFunctions:RefreshAnchorShoppingTooltips(tip);
	end,
	OnApplyTipAppearanceAndHooking = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tip, parent)
			tt:SetDefaultAnchorHook(tip, parent);
		end);
		
		if (GameTooltip_AnchorComparisonTooltips) then 
			hooksecurefunc("GameTooltip_AnchorComparisonTooltips", function(self, anchorFrame, shoppingTooltip1, shoppingTooltip2, primaryItemShown, secondaryItemShown)
				shoppingTooltip1:SetCompareItem(shoppingTooltip2, self);
				
				LibFroznFunctions:RefreshAnchorShoppingTooltips(self);
			end);
		else 
			hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", function(self, primaryShown, secondaryShown)
				local tip = self.tooltip;
				
				LibFroznFunctions:RefreshAnchorShoppingTooltips(tip);
			end);
		end
	end,
	SetDefaultAnchorHook = function(self, tip, parent)
		tt:SetDefaultAnchorHook(tip, parent);
	end,
	OnPlayerRegenEnabled = function(self, TT_CacheForFrames)
		tt:SetAnchorToTipsIfNeedToBeSet();
	end,
	OnPlayerRegenDisabled = function(self, TT_CacheForFrames)
		tt:SetAnchorToTipsIfNeedToBeSet();
	end,
	OnUpdateBonusActionbar = function(self, TT_CacheForFrames)
		tt:SetAnchorToTipsIfNeedToBeSet();
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		tt:ResetCurrentDisplayParamsForAnchoring(tip);
	end
}, MOD_NAME .. " - Anchoring");



function tt:SetUnitRecordFromTip(tip)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	local _, unitID = LibFroznFunctions:GetUnitFromTooltip(tip);
	
	if (LibFroznFunctions:IsSecretValue(unitID)) or (not unitID) then
		local mouseFocus = LibFroznFunctions:GetMouseFocus();
		
		unitID = mouseFocus and mouseFocus.GetAttribute and mouseFocus:GetAttribute("unit");
	end
	
	if ((LibFroznFunctions:IsSecretValue(unitID)) or (not unitID)) and (UnitExists("mouseover")) and (not UnitIsUnit("mouseover", "player")) then
		unitID = "mouseover";
	end
	
	if (LibFroznFunctions:IsSecretValue(unitID)) then
		currentDisplayParams.unitRecord = LFF_UNIT_RECORD.SecretValue;
		return;
	end
	
	if (not unitID) then
		currentDisplayParams.unitRecord = nil;
		return;
	end
	
	local tipLine = LibFroznFunctions:GetLineFromGameTooltip(tip, 1);
	
	if (tipLine) and (LibFroznFunctions:IsSecretValue(tipLine:GetText())) then
		currentDisplayParams.unitRecord = LFF_UNIT_RECORD.SecretValue;
		return;
	end
	
	local mouseOverUnit = UnitIsUnit(unitID, "mouseover");
	
	if (not LibFroznFunctions:IsSecretValue(mouseOverUnit)) and (mouseOverUnit) then
		unitID = "mouseover";
	end
	
	currentDisplayParams.unitRecord = LibFroznFunctions:GetUnitRecordFromCache(unitID);
end

function tt:SetUnitAppearanceToTip(tip, first)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	local unitRecord = currentDisplayParams.unitRecord;
	
	if (not unitRecord) then
		return;
	end
	
	if (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and (not UnitGUID(unitRecord.id)) then
		return;
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnUnitTipPreStyle", TT_CacheForFrames, tip, currentDisplayParams, first);
	
	if (cfg.reactColoredBackdrop) and (unitRecord ~= LFF_UNIT_RECORD.SecretValue) then
		self:SetBackdropColorLocked(tip, unpack(cfg["colorReactBack" .. unitRecord.reactionIndex]));
	end

	if (cfg.classColoredBorder) and (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and (unitRecord.isPlayer) then
		local classColor = LibFroznFunctions:GetClassColor(unitRecord.classID, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
		
		self:SetBackdropBorderColorLocked(tip, classColor:GetRGBA());
	elseif (cfg.reactColoredBorder) and (unitRecord ~= LFF_UNIT_RECORD.SecretValue) then
		self:SetBackdropBorderColorLocked(tip, unpack(cfg["colorReactText" .. unitRecord.reactionIndex]));
	end
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnUnitTipStyle", TT_CacheForFrames, tip, currentDisplayParams, first);
	
	LibFroznFunctions:RecalculateSizeOfGameTooltip(tip);
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnUnitTipResize", TT_CacheForFrames, tip, currentDisplayParams, first);
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "OnUnitTipPostStyle", TT_CacheForFrames, tip, currentDisplayParams, first);
	
	self:SetPaddingToTip(tip);
end

function tt:UpdateUnitAppearanceToTip(tip, force)
	local frameParams = TT_CacheForFrames[tip];
	
	if (not frameParams) then
		return;
	end
	
	local currentDisplayParams = frameParams.currentDisplayParams;
	
	local timestampStartUnitAppearance = currentDisplayParams.timestampStartUnitAppearance;
	
	if (not timestampStartUnitAppearance) then
		return;
	end
	
	local unitRecord = currentDisplayParams.unitRecord;
	
	if (not unitRecord) or (unitRecord == LFF_UNIT_RECORD.SecretValue) then
		return;
	end
	
	if (not force) and (GetTime() - timestampStartUnitAppearance < TOOLTIP_UPDATE_TIME) then
		return;
	end
	
	LibFroznFunctions:UpdateUnitRecord(unitRecord);
	
	tt:SetUnitAppearanceToTip(tip);
	currentDisplayParams.timestampStartUnitAppearance = GetTime();
end

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		if (tip:IsForbidden()) then
			return;
		end
		
		if (tip:GetObjectType() ~= "GameTooltip") then
			return;
		end
		
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			tip:HookScript("OnUpdate", function(tip)
				tt:UpdateUnitAppearanceToTip(tip);
			end);
		end);
	end,
	OnTipSetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		if (tipContent == TT_TIP_CONTENT.unit) then
			tt:SetUnitRecordFromTip(tip);
		else
			currentDisplayParams.unitRecord = nil;
		end
		
		currentDisplayParams.firstCallDoneUnitAppearance = false;
		currentDisplayParams.timestampStartUnitAppearance = nil;
	end,
	OnTipSetStyling = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		tt:SetUnitAppearanceToTip(tip, not currentDisplayParams.firstCallDoneUnitAppearance);
		currentDisplayParams.firstCallDoneUnitAppearance = true;
		currentDisplayParams.timestampStartUnitAppearance = GetTime();
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		currentDisplayParams.unitRecord = nil;
		currentDisplayParams.firstCallDoneUnitAppearance = false;
		currentDisplayParams.timestampStartUnitAppearance = nil;
	end
}, MOD_NAME .. " - Unit Appearance");


LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		if (tip:IsForbidden()) then
			return;
		end
		
		if (tip:GetObjectType() ~= "GameTooltip") then
			return;
		end
		
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			hooksecurefunc(tip, "FadeOut", function(tip)
				if (not cfg.overrideFade) then
					return;
				end
				
				local frameParams = TT_CacheForFrames[tip];
				
				if (not frameParams) then
					return;
				end
				
				local currentDisplayParams = frameParams.currentDisplayParams;
				
				local unitRecord = currentDisplayParams.unitRecord;
				
				if (not unitRecord) then
					return;
				end
				
				if (cfg.preFadeTime == 0) and (cfg.fadeTime == 0) then
					tip:Hide();
					return;
				end
				
				currentDisplayParams.ignoreNextSetCurrentDisplayParams = true;
				tip:Show(); 
				currentDisplayParams.timestampStartCustomUnitFadeout = GetTime();
			end);
			
			tip:HookScript("OnUpdate", function(tip)
				local frameParams = TT_CacheForFrames[tip];
				
				if (not frameParams) then
					return;
				end
				
				local currentDisplayParams = frameParams.currentDisplayParams;
				
				local timestampStartCustomUnitFadeout = currentDisplayParams.timestampStartCustomUnitFadeout;
				
				if (not timestampStartCustomUnitFadeout) then
					if (not cfg.overrideFade) then
						return;
					end
					
					local unitRecord = currentDisplayParams.unitRecord;
					
					if (LibFroznFunctions.hasWoWFlavor.GameTooltipFadeOutNotBeCalledForWorldFrameUnitTips) and
							(unitRecord) and (not UnitExists(unitRecord.id)) then
						
						tip:FadeOut();
					end
					
					return;
				end
				
				local fadingTime = GetTime() - timestampStartCustomUnitFadeout;
				
				if (fadingTime <= cfg.preFadeTime) then
					return;
				end
				
				if (fadingTime >= cfg.preFadeTime + cfg.fadeTime) then
					tip:Hide();
					return;
				end
				
				tip:SetAlpha(1 - (fadingTime - cfg.preFadeTime) / cfg.fadeTime);
			end);
		end);
	end,
	OnTipSetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		currentDisplayParams.timestampStartCustomUnitFadeout = nil;
	end,
	OnTipResetCurrentDisplayParams = function(self, TT_CacheForFrames, tip, currentDisplayParams)
		currentDisplayParams.timestampStartCustomUnitFadeout = nil;
	end
}, MOD_NAME .. " - Custom Unit Fadeout");


function tt:HideWorldTipsInstantly()
	if (cfg.hideWorldTips) and (GameTooltip:IsShown()) and (GameTooltip:IsOwned(UIParent)) and (not TT_CacheForFrames[GameTooltip].currentDisplayParams.unitRecord) then
		local oldGameTooltipTextLeft1Text = GameTooltipTextLeft1:GetText();
		
		GameTooltip:Hide();
		
		GameTooltipTextLeft1:SetText(oldGameTooltipTextLeft1Text);
	end
end

function tt:CURSOR_CHANGED(event)
	self:HideWorldTipsInstantly();
end

local eventsForHideWorldTipsHooked = false;

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnApplyConfig = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		if (cfg.hideWorldTips) then
			if (not eventsForHideWorldTipsHooked) then
				tt:RegisterEvent("CURSOR_CHANGED");
				eventsForHideWorldTipsHooked = true;
			end
		else
			if (eventsForHideWorldTipsHooked) then
				tt:UnregisterEvent("CURSOR_CHANGED");
				eventsForHideWorldTipsHooked = false;
			end
		end
	end,
	OnTipAddedToCache = function(self, TT_CacheForFrames, tip)
		if (tip:IsForbidden()) then
			return;
		end
		
		if (tip:GetObjectType() ~= "GameTooltip") then
			return;
		end
		
		local frameParams = TT_CacheForFrames[tip];
		
		if (not frameParams) then
			return;
		end
		
		local tipParams = frameParams.config;
		
		if (tipParams.noHooks) then
			return;
		end
		
		LibFroznFunctions:CallFunctionDelayed(tipParams.waitSecondsForHooking, function()
			hooksecurefunc(tip, "FadeOut", function(tip)
				local frameParams = TT_CacheForFrames[tip];
				
				if (not frameParams) then
					return;
				end
				
				local currentDisplayParams = frameParams.currentDisplayParams;
				
				local unitRecord = currentDisplayParams.unitRecord;
				
				if (unitRecord) then
					return;
				end
				
				tt:HideWorldTipsInstantly();
			end);
		end);
	end
}, MOD_NAME .. " - Hide World Tips Instantly");


LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnApplyTipAppearanceAndHooking = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		hooksecurefunc("GameTooltip_ShowCompareItem", function(self, anchorFrame)
			local tip = (self or GameTooltip);
			
			local frameParams = TT_CacheForFrames[tip];
			
			if (not frameParams) then
				return;
			end
			
			local currentDisplayParams = frameParams.currentDisplayParams;
			
			if (currentDisplayParams.hideShoppingTips) then
				tt:HideShoppingTips(tip);
			end
		end);
	end,
	OnTipSetHidden = function(self, TT_CacheForFrames, tip, currentDisplayParams, tipContent)
		local isTipFromExpBar = false;
		
		if (tip == GameTooltip) then
			if (LibFroznFunctions.hasWoWFlavor.experienceBarDockedToInterfaceBar) then
				if (not tip:IsForbidden()) then
					local tipOwner = tip:GetOwner();
					
					if (LibFroznFunctions:IsFrameBackInFrameChain(tipOwner, { LibFroznFunctions.hasWoWFlavor.experienceBarFrame }, LibFroznFunctions.hasWoWFlavor.experienceBarMaxLevelBack)) then
						isTipFromExpBar = true;
					end
				end
			else
				local mouseFocus = LibFroznFunctions:GetMouseFocus();
				
				if (mouseFocus) and (not mouseFocus:IsForbidden()) and (LibFroznFunctions:IsFrameBackInFrameChain(mouseFocus, { LibFroznFunctions.hasWoWFlavor.experienceBarFrame }, 2)) then
					isTipFromExpBar = true;
				end
			end
		end
		
		if (not LibFroznFunctions:ExistsInTable(tipContent, { TT_TIP_CONTENT.unit, TT_TIP_CONTENT.aura, TT_TIP_CONTENT.spell, TT_TIP_CONTENT.item, TT_TIP_CONTENT.action })) and (not isTipFromExpBar) then
			return;
		end
		
		if (cfg.showHiddenModifierKey == "shift") and (IsShiftKeyDown()) then
			return;
		end
		if (cfg.showHiddenModifierKey == "ctrl") and (IsControlKeyDown()) then
			return;
		end
		if (cfg.showHiddenModifierKey == "alt") and (IsAltKeyDown()) then
			return;
		end
		
		local hidingTip = "";
		
		if (LibFroznFunctions.hasWoWFlavor.challengeMode) and (C_ChallengeMode.IsChallengeModeActive()) then
			local difficultyID = select(3, GetInstanceInfo());
			
			if (difficultyID) then
				local isChallengeMode = select(4, GetDifficultyInfo(difficultyID));
				
				if (isChallengeMode) then
					local timerID = GetWorldElapsedTimers();
					local _, elapsedTime, timerType = GetWorldElapsedTime(timerID);
					
					if (timerType == LFF_WORLD_ELAPSED_TIMER_TYPES.ChallengeMode) and (elapsedTime >= 0) then
						hidingTip = "DuringChallengeMode" .. (UnitAffectingCombat("player") and "InCombat" or "");
					end
				end
			end
		end
		
		if (hidingTip == "") and (IsInInstance()) then
			hidingTip = "DuringInstance" .. (UnitAffectingCombat("player") and "InCombat" or "");
		end
		
		if (hidingTip == "") and (LibFroznFunctions.hasWoWFlavor.skyriding) then
			local bonusBarIndex = GetBonusBarIndex(); 
			
			if (bonusBarIndex == 11) then
				hidingTip = "DuringSkyriding";
			end
		end
		
		if (hidingTip == "") and (UnitAffectingCombat("player")) then
			hidingTip = "InCombat";
		end
		
		if (currentDisplayParams.anchorFrameName) then
			if (cfg["hideTips" .. hidingTip .. currentDisplayParams.anchorFrameName .. "s"]) then
				currentDisplayParams.hideTip = true;
				return;
			end
		end
		
		local tipContentName = ((tipContent == TT_TIP_CONTENT.unit) and "Unit") or (((tipContent == TT_TIP_CONTENT.aura) or (tipContent == TT_TIP_CONTENT.spell)) and "Spell") or ((tipContent == TT_TIP_CONTENT.item) and "Item") or ((tipContent == TT_TIP_CONTENT.action) and "Action") or (isTipFromExpBar and "ExpBar");
		
		if (cfg["hideTips" .. hidingTip .. tipContentName .. "Tips"]) then
			currentDisplayParams.hideTip = true;
			return;
		end
		
		if (tip == GameTooltip) then
			if (cfg.hideTipsEJDungeonRaidSetItemsSTT) and (not currentDisplayParams.hideShoppingTips) then
				local isAddOnBlizzard_EncounterJournalLoaded = LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_EncounterJournal");
				
				if (isAddOnBlizzard_EncounterJournalLoaded) then
					local tipOwner = tip:GetOwner();
					
					if (tipOwner) and (LibFroznFunctions:IsFrameBackInFrameChain(tipOwner, {
								EncounterJournalEncounterFrameInfo.LootContainer.ScrollBox.ScrollTarget,
								(EncounterJournal.LootJournalItems and EncounterJournal.LootJournalItems.ItemSetsFrame.ScrollBox.ScrollTarget)
							}, 3)) then
						
						currentDisplayParams.hideShoppingTips = true;
					end
				end
			end
		end
	end
}, MOD_NAME .. " - Hide Tips");


LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, {
	OnConfigPreLoaded = function(self, TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		local configChanges = {
			{
				["24.08.05"] = function()
					cfg.enableAnchorOverrideWorldUnitDuringSkyriding = cfg.enableAnchorOverrideWorldUnitDuringDragonriding;
					cfg.enableAnchorOverrideWorldUnitDuringDragonriding = nil;
					cfg.anchorWorldUnitTypeDuringSkyriding = cfg.anchorWorldUnitTypeDuringDragonriding;
					cfg.anchorWorldUnitTypeDuringDragonriding = nil;
					cfg.anchorWorldUnitPointDuringSkyriding = cfg.anchorWorldUnitPointDuringDragonriding;
					cfg.anchorWorldUnitPointDuringDragonriding = nil;
					cfg.enableAnchorOverrideWorldTipDuringSkyriding = cfg.enableAnchorOverrideWorldTipDuringDragonriding;
					cfg.enableAnchorOverrideWorldTipDuringDragonriding = nil;
					cfg.anchorWorldTipTypeDuringSkyriding = cfg.anchorWorldTipTypeDuringDragonriding;
					cfg.anchorWorldTipTypeDuringDragonriding = nil;
					cfg.anchorWorldTipPointDuringSkyriding = cfg.anchorWorldTipPointDuringDragonriding;
					cfg.anchorWorldTipPointDuringDragonriding = nil;
					cfg.enableAnchorOverrideFrameUnitDuringSkyriding = cfg.enableAnchorOverrideFrameUnitDuringDragonriding;
					cfg.enableAnchorOverrideFrameUnitDuringDragonriding = nil;
					cfg.anchorFrameUnitTypeDuringSkyriding = cfg.anchorFrameUnitTypeDuringDragonriding;
					cfg.anchorFrameUnitTypeDuringDragonriding = nil;
					cfg.anchorFrameUnitPointDuringSkyriding = cfg.anchorFrameUnitPointDuringDragonriding;
					cfg.anchorFrameUnitPointDuringDragonriding = nil;
					cfg.enableAnchorOverrideFrameTipDuringSkyriding = cfg.enableAnchorOverrideFrameTipDuringDragonriding;
					cfg.enableAnchorOverrideFrameTipDuringDragonriding = nil;
					cfg.anchorFrameTipTypeDuringSkyriding = cfg.anchorFrameTipTypeDuringDragonriding;
					cfg.anchorFrameTipTypeDuringDragonriding = nil;
					cfg.anchorFrameTipPointDuringSkyriding = cfg.anchorFrameTipPointDuringDragonriding;
					cfg.anchorFrameTipPointDuringDragonriding = nil;
					
					cfg.hideTipsDuringSkyridingWorldUnits = cfg.hideTipsDuringDragonridingWorldUnits;
					cfg.hideTipsDuringDragonridingWorldUnits = nil;
					cfg.hideTipsDuringSkyridingFrameUnits = cfg.hideTipsDuringDragonridingFrameUnits;
					cfg.hideTipsDuringDragonridingFrameUnits = nil;
					cfg.hideTipsDuringSkyridingWorldTips = cfg.hideTipsDuringDragonridingWorldTips;
					cfg.hideTipsDuringDragonridingWorldTips = nil;
					cfg.hideTipsDuringSkyridingFrameTips = cfg.hideTipsDuringDragonridingFrameTips;
					cfg.hideTipsDuringDragonridingFrameTips = nil;
					cfg.hideTipsDuringSkyridingUnitTips = cfg.hideTipsDuringDragonridingUnitTips;
					cfg.hideTipsDuringDragonridingUnitTips = nil;
					cfg.hideTipsDuringSkyridingSpellTips = cfg.hideTipsDuringDragonridingSpellTips;
					cfg.hideTipsDuringDragonridingSpellTips = nil;
					cfg.hideTipsDuringSkyridingItemTips = cfg.hideTipsDuringDragonridingItemTips;
					cfg.hideTipsDuringDragonridingItemTips = nil;
					cfg.hideTipsDuringSkyridingActionTips = cfg.hideTipsDuringDragonridingActionTips;
					cfg.hideTipsDuringDragonridingActionTips = nil;
				end
			},
			{
				["25.07.07"] = function()
					cfg.t_gearScoreAlgorithm = 2; 
				end
			},
			{
				["25.08.13"] = function()
					cfg.hideRightClickForFrameSettingsTextInUnitTip = cfg.hideRightClickForFrameSettingsText;
				end
			}
		};
		
		for _, configChange in ipairs(configChanges) do
			local configChangeVersion, configChangeFn = next(configChange);
			
			if (not cfg.version_TipTac_Config) or (cfg.version_TipTac_Config < configChangeVersion) then
				configChangeFn();
				
				cfg.version_TipTac_Config = configChangeVersion;
			end
		end
		
		local versionTipTac = C_AddOns.GetAddOnMetadata(MOD_NAME, "Version");
		
		cfg.version_TipTac_Config = versionTipTac;
	end
}, MOD_NAME .. " - Options Module TEMP");
