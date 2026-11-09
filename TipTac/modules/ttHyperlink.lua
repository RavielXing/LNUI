
local MOD_NAME = ...;

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local tt = _G[MOD_NAME];
local ttHyperlink = {};

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, ttHyperlink, MOD_NAME .. " - Hyperlink Module");


local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;

local supportedHyperLinkTypes = {
	achievement = "default",
	azessence = "default",
	battlepet = "custom",
	battlePetAbil = "custom",
	conduit = "default",
	currency = "default",
	dungeonScore = "custom",
	enchant = "default",
	glyph = "default",
	instancelock = "default",
	item = "default",
	keystone = "default",
	mawpower = "default",
	pvptal = "custom",
	quest = "default",
	spell = "default",
	talent = "default",
	transmogappearance = "custom",
	transmogillusion = "custom",
	transmogset = "custom",
	unit = "default"
};


function ttHyperlink:OnConfigLoaded(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	configDb = _configDb;
	cfg = _cfg;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end

local eventsForChatFrameHooked = false;
local eventsForCommunitiesChatFrameHooked = false;
local eventsForWIMCallModuleFunctionHooked = false;

local function hookChatFrameFn(chatFrame)
	chatFrame:HookScript("OnHyperlinkEnter", function(...)
		ttHyperlink:ShowTip(...);
	end);
	
	chatFrame:HookScript("OnHyperlinkLeave", function(...)
		ttHyperlink:HideTip(...);
	end);
end

function ttHyperlink:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
	
	if (not eventsForChatFrameHooked) then
		for i = 1, NUM_CHAT_WINDOWS do
			local chatFrame = _G["ChatFrame" .. i];
			
			hookChatFrameFn(chatFrame);
		end
		
		eventsForChatFrameHooked = true;
	end
	
	if (not eventsForCommunitiesChatFrameHooked) and (LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Communities")) then
		local chatFrame = CommunitiesFrame.Chat.MessageFrame;
		
		hookChatFrameFn(chatFrame);
		
		eventsForCommunitiesChatFrameHooked = true;
	end
	
	if (not eventsForWIMCallModuleFunctionHooked) and (LibFroznFunctions:IsAddOnFinishedLoading("WIM")) then
		local winsForWIMhooked = {};
		
		hooksecurefunc(WIM, "CallModuleFunction", function(funcName, win)
			if (funcName ~= "OnWindowShow") or (winsForWIMhooked[win]) then
				return;
			end
			
			local chatFrame = win.widgets.chat_display;
			
			hookChatFrameFn(chatFrame);
			
			winsForWIMhooked[win] = true;
		end);
		
		eventsForWIMCallModuleFunctionHooked = true;
	end
end


local showingTooltip;

function ttHyperlink:ShowTip(chatFrame, refString, text)
	if (not cfg.enableChatHoverTips) then
		return;
	end
	
	local linkType = refString:match("^[^:]+");
	
	if (not supportedHyperLinkTypes[linkType]) then
		return;
	end
	
	GameTooltip_SetDefaultAnchor(GameTooltip, chatFrame);
	
	if (supportedHyperLinkTypes[linkType] == "default") then
		ttHyperlink:ShowDefaultTipForTypes(chatFrame, refString, text);
	else
		ttHyperlink["ShowTipForType" .. LibFroznFunctions:CamelCaseText(linkType)](self, chatFrame, refString, text);
	end
end

function ttHyperlink:HideTip(chatFrame)
	if (not showingTooltip) then
		return;
	end
	
	showingTooltip:Hide();
	
	showingTooltip = nil;
end


function ttHyperlink:ShowDefaultTipForTypes(chatFrame, refString, text)
	showingTooltip = GameTooltip;
	
	GameTooltip:SetHyperlink(refString);
	GameTooltip:Show();
end

function ttHyperlink:ShowTipForTypeBattlepet(chatFrame, refString, text)
	if (not BattlePetToolTip_ShowLink) then
		return;
	end
	
	showingTooltip = BattlePetTooltip;
	
	BattlePetToolTip_ShowLink(text);
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "SetDefaultAnchorHook", showingTooltip, chatFrame);
end

function ttHyperlink:ShowTipForTypeBattlepetabil(chatFrame, refString, text)
	if (not LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Collections")) then
		C_AddOns.LoadAddOn("Blizzard_Collections");
	end
	
	showingTooltip = PetJournalPrimaryAbilityTooltip;
	
	local link, abilityID, maxHealth, power, speed = (":"):split(refString);
	
	PetJournal_ShowAbilityTooltip(GameTooltip, tonumber(abilityID));
	showingTooltip:ClearAllPoints();
	showingTooltip:SetPoint(GameTooltip:GetPoint());
	
	LibFroznFunctions:FireGroupEvent(MOD_NAME, "SetDefaultAnchorHook", showingTooltip, chatFrame);
end

function ttHyperlink:ShowTipForTypeDungeonscore(chatFrame, refString, text)
	local splits = StringSplitIntoTable(":", refString);
	
	if (not splits) then
		return;
	end
	
	local dungeonScore = tonumber(splits[2]);
	local playerName = splits[4];
	local playerClass = splits[5];
	local playerItemLevel = tonumber(splits[6]);
	local playerLevel = tonumber(splits[7]);
	local className, classFileName = GetClassInfo(playerClass);
	local classColor = LibFroznFunctions:GetClassColor(playerClass, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
	local runsThisSeason = tonumber(splits[8]);
	local bestSeasonScore = tonumber(splits[9]);
	local bestSeasonNumber = tonumber(splits[10]);
	
	if (not playerName or not playerClass or not playerItemLevel or not playerLevel) then
		return;
	end
	
	if (not className or not classFileName or not classColor) then
		return;
	end
	
	GameTooltip_SetTitle(GameTooltip, classColor:WrapTextInColorCode(playerName));
	GameTooltip_AddColoredLine(GameTooltip, DUNGEON_SCORE_LINK_LEVEL_CLASS_FORMAT_STRING:format(playerLevel, className), HIGHLIGHT_FONT_COLOR);
	GameTooltip_AddNormalLine(GameTooltip, DUNGEON_SCORE_LINK_ITEM_LEVEL:format(playerItemLevel));
	
	local color = C_ChallengeMode.GetDungeonScoreRarityColor(dungeonScore) or HIGHLIGHT_FONT_COLOR;
	
	GameTooltip_AddNormalLine(GameTooltip, DUNGEON_SCORE_LINK_RATING:format(color:WrapTextInColorCode(dungeonScore)));
	GameTooltip_AddNormalLine(GameTooltip, DUNGEON_SCORE_LINK_RUNS_SEASON:format(runsThisSeason));
	
	if (bestSeasonScore ~= 0) then
		local bestSeasonColor = C_ChallengeMode.GetDungeonScoreRarityColor(bestSeasonScore) or HIGHLIGHT_FONT_COLOR;
		
		GameTooltip_AddNormalLine(GameTooltip, DUNGEON_SCORE_LINK_PREVIOUS_HIGH:format(bestSeasonColor:WrapTextInColorCode(bestSeasonScore), bestSeasonNumber));
	end
	
	GameTooltip_AddBlankLineToTooltip(GameTooltip);
	
	local sortTable = { };
	local DUNGEON_SCORE_LINK_INDEX_START = 11;
	local DUNGEON_SCORE_LINK_ITERATE = 3;
	
	for i = DUNGEON_SCORE_LINK_INDEX_START, (#splits), DUNGEON_SCORE_LINK_ITERATE do
		local mapChallengeModeID = tonumber(splits[i]);
		local completedInTime = tonumber(splits[i + 1]);
		local level = tonumber(splits[i + 2]);
		
		local mapName = C_ChallengeMode.GetMapUIInfo(mapChallengeModeID);
		
		if (not mapName) then
			return;
		end
		
		table.insert(sortTable, { mapName = mapName, completedInTime = completedInTime, level = level });
	end
	
	table.sort(sortTable, function(a, b) strcmputf8i(a.mapName, b.mapName); end);
	
	for i = 1, #sortTable do
		local textColor = sortTable[i].completedInTime and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR;
		GameTooltip_AddColoredDoubleLine(GameTooltip, DUNGEON_SCORE_LINK_TEXT1:format(sortTable[i].mapName), (sortTable[i].level > 0 and  DUNGEON_SCORE_LINK_TEXT2:format(sortTable[i].level) or DUNGEON_SCORE_LINK_NO_SCORE), NORMAL_FONT_COLOR, textColor);
	end
	
	if (cfg.classColoredBorder) then
		tt:SetBackdropBorderColorLocked(GameTooltip, classColor.r, classColor.g, classColor.b);
	end
	
	showingTooltip = GameTooltip;
	GameTooltip:Show();
end

function ttHyperlink:ShowTipForTypePvptal(chatFrame, refString, text)
	local splits = StringSplitIntoTable(":", refString);
	
	if (not splits) then
		return;
	end
	
	local talentID = tonumber(splits[2]);
	
	if (not talentID) then
		return;
	end
	
	GameTooltip:SetPvpTalent(talentID);
	
	showingTooltip = GameTooltip;
	GameTooltip:Show();
end

function ttHyperlink:ShowTipForTypeTransmogappearance(chatFrame, refString, text)
	local linkType, sourceID = (":"):split(refString);
	local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
	local name, nameColor = CollectionWardrobeUtil.GetAppearanceNameTextAndColor(sourceInfo);
	
	GameTooltip_SetTitle(GameTooltip, name, nameColor);
	
	showingTooltip = GameTooltip;
	GameTooltip:Show();
	
	local TipTacItemRef = _G[MOD_NAME .. "ItemRef"];
	
	if (TipTacItemRef) then
		TipTacItemRef:SetHyperlink_Hook(GameTooltip, refString);
	end
end

function ttHyperlink:ShowTipForTypeTransmogillusion(chatFrame, refString, text)
	local linkType, illusionID = (":"):split(refString);
	local name, hyperlink, sourceText = C_TransmogCollection.GetIllusionStrings(illusionID);
	
	GameTooltip:SetText(name);
	
	if (sourceText) then
		GameTooltip:AddLine(sourceText, 1, 1, 1, 1);
	end
	
	showingTooltip = GameTooltip;
	GameTooltip:Show();
	
	local TipTacItemRef = _G[MOD_NAME .. "ItemRef"];
	
	if (TipTacItemRef) then
		TipTacItemRef:SetHyperlink_Hook(GameTooltip, hyperlink);
	end
end

function ttHyperlink:ShowTipForTypeTransmogset(chatFrame, refString, text)
	
	if (not LibFroznFunctions:IsAddOnFinishedLoading("Blizzard_Collections")) then
		C_AddOns.LoadAddOn("Blizzard_Collections");
	end
	
	local linkType, setID = (":"):split(refString);
	
	local totalQuality = 0;
	local numTotalSlots = 0;
	local waitingOnQuality = false;
	local sourceQualityTable = {};
	local primaryAppearances = C_TransmogSets.GetSetPrimaryAppearances(setID);
	
	for i, primaryAppearance in pairs(primaryAppearances) do
		numTotalSlots = numTotalSlots + 1;
		
		local sourceID = primaryAppearance.appearanceID;
		
		if (sourceQualityTable[sourceID]) then
			totalQuality = totalQuality + sourceQualityTable[sourceID];
		else
			local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
			
			if (sourceInfo and sourceInfo.quality) then
				sourceQualityTable[sourceID] = sourceInfo.quality;
				totalQuality = totalQuality + sourceInfo.quality;
			else
				waitingOnQuality = true;
			end
		end
	end
	
	showingTooltip = GameTooltip;
	
	if (waitingOnQuality) then
		GameTooltip:SetText(RETRIEVING_ITEM_INFO, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b);
	else
		local setQuality = (numTotalSlots > 0 and totalQuality > 0) and Round(totalQuality / numTotalSlots) or LFF_ITEM_QUALITY.Common;
		local color = LibFroznFunctions:GetItemQualityColor(setQuality);
		local setInfo = C_TransmogSets.GetSetInfo(setID);
		
		GameTooltip:SetText(setInfo.name, color.r, color.g, color.b);
		
		if (setInfo.label) then
			GameTooltip:AddLine(setInfo.label);
			GameTooltip:Show();
		end
	end
	
	local TipTacItemRef = _G[MOD_NAME .. "ItemRef"];
	
	if (TipTacItemRef) then
		TipTacItemRef:SetHyperlink_Hook(GameTooltip, refString);
	end
end
