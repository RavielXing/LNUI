
local MOD_NAME = ...;
local PARENT_MOD_NAME = "TipTac";
local ttt = CreateFrame("Frame", MOD_NAME, nil, BackdropTemplateMixin and "BackdropTemplate");
ttt:Hide();

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local TipTac = _G[PARENT_MOD_NAME];

if (TipTac) then
	LibFroznFunctions:RegisterForGroupEvents(PARENT_MOD_NAME, ttt, PARENT_MOD_NAME .. " - Talents Module");
end


local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;

local TTT_DefaultConfig = {
	t_enable = true,                      
	t_showTalents = true,                 
	t_talentOnlyInParty = false,          
	t_talentDontShowOutOfRange = false,   
	
	t_showRoleIcon = true,                
	t_showTalentIcon = true,              
	
	t_showTalentText = true,              
	t_colorTalentTextByClass = true,      
	t_talentFormat = 1,                   
	
	t_showAverageItemLevel = true,        
	t_showGearScore = false,              
	t_gearScoreAlgorithm =                
		LibFroznFunctions.hasWoWFlavor.defaultGearScoreAlgorithm,
	t_colorAILAndGSTextByQuality = true   
};


local TTT_TEXT = {
	talentsPrefix = ((LibFroznFunctions.hasWoWFlavor.specializationAvailable) and SPECIALIZATION or TALENTS), 
	ailAndGSPrefix = STAT_AVERAGE_ITEM_LEVEL, 
	onlyGSPrefix = "GearScore",
	loading = SEARCH_LOADING_TEXT, 
	outOfRange = ERR_SPELL_OUT_OF_RANGE:sub(1, -2), 
	none = NONE_KEY, 
};

local TTT_COLOR = {
	text = {
		default = HIGHLIGHT_FONT_COLOR, 
		spec = HIGHLIGHT_FONT_COLOR, 
		pointsSpent = LIGHTYELLOW_FONT_COLOR,
		ail = HIGHLIGHT_FONT_COLOR, 
		inlineGSPrefix = LIGHTYELLOW_FONT_COLOR
	}
};


function ttt:ADDON_LOADED(event, addOnName, containsBindings)
	if (addOnName ~= MOD_NAME) then
		return;
	end
	
	self:SetupConfig();
	
	self:ApplyHooksForInspecting();
	
	self:UnregisterEvent(event);
	self[event] = nil;
end

ttt:SetScript("OnEvent", function(self, event, ...)
	self[event](self, event, ...);
end);

ttt:RegisterEvent("ADDON_LOADED");

function ttt:SetupConfig()
	configDb, cfg = LibFroznFunctions:CreateDbWithLibAceDB("TipTac_Config", TTT_DefaultConfig);
end


function ttt:OnApplyConfig(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end


local tttTipLineIndexTalents, tttTipLineIndexAILAndGS;

local function GTT_OnTooltipSetUnit(self, ...)
	if (not cfg.t_enable) then
		return;
	end
	
	local _, unitID = LibFroznFunctions:GetUnitFromTooltip(self);
	
	if (LibFroznFunctions:IsSecretValue(unitID)) or (not unitID) then
		local mouseFocus = LibFroznFunctions:GetMouseFocus();
		
		unitID = mouseFocus and mouseFocus.GetAttribute and mouseFocus:GetAttribute("unit");
	end
	
	if (LibFroznFunctions:IsSecretValue(unitID)) or (not unitID) then
		return;
	end
	
	if (cfg.t_talentOnlyInParty) and (not UnitInParty(unitID)) and (not UnitInRaid(unitID)) then
		return;
	end
	
	tttTipLineIndexTalents = nil;
	tttTipLineIndexAILAndGS = nil;
	
	local unitCacheRecord = LibFroznFunctions:InspectUnit(unitID, TTT_UpdateTooltip, true);
	
	if (unitCacheRecord) then
		TTT_UpdateTooltip(unitCacheRecord);
	end
end

function ttt:ApplyHooksForInspecting()
	
	LibFroznFunctions:HookScriptOnTooltipSetUnit(GameTooltip, GTT_OnTooltipSetUnit);
	
	self.ApplyHooksForInspecting = nil;
end


function TTT_UpdateTooltip(unitCacheRecord)
	if (not cfg.t_enable) then
		return;
	end
	
	local _, unitID = LibFroznFunctions:GetUnitFromTooltip(GameTooltip);
	
	if (LibFroznFunctions:IsSecretValue(unitID)) or (not unitID) then
		return;
	end
	
	local unitGUID = UnitGUID(unitID);
	
	if (unitGUID ~= unitCacheRecord.guid) then
		return;
	end
	
	
	if (cfg.t_showTalents) and (unitCacheRecord.talents) then
		local specText = LibFroznFunctions:CreatePushArray();
		
		if (unitCacheRecord.talents == LFF_TALENTS.available) then
			if (unitCacheRecord.canInspect) then
				specText:Push(TTT_TEXT.loading);
			else
				if (not cfg.t_talentDontShowOutOfRange) then
					specText:Push(TTT_TEXT.outOfRange);
				end
			end
		
		elseif (unitCacheRecord.talents == LFF_TALENTS.na) then
			specText:Clear();
		
		elseif (unitCacheRecord.talents == LFF_TALENTS.none) then
			specText:Push(TTT_TEXT.none);
		
		else
			local spacer, color;
			local talentFormat = (cfg.t_talentFormat or 1);
			local specNameAdded = false;
			
			if (cfg.t_showRoleIcon) and (unitCacheRecord.talents.role) then
				specText:Push(LibFroznFunctions:CreateMarkupForRoleIcon(unitCacheRecord.talents.role));
			end
			
			if (cfg.t_showTalentIcon) and (unitCacheRecord.talents.iconFileID) then
				spacer = (specText:GetCount() > 0) and " " or "";

				specText:Push(spacer .. LibFroznFunctions:CreateMarkupForClassIcon(unitCacheRecord.talents.iconFileID));
			end
			
			if (cfg.t_showTalentText) and ((talentFormat == 1) or (talentFormat == 2)) and (unitCacheRecord.talents.name) then
				spacer = (specText:GetCount() > 0) and " " or "";

				if (cfg.t_colorTalentTextByClass) then
					local classColor = LibFroznFunctions:GetClassColor(unitCacheRecord.classID, 5, cfg.enableCustomClassColors and TT_ExtendedConfig.customClassColors or nil);
					specText:Push(spacer .. classColor:WrapTextInColorCode(unitCacheRecord.talents.name));
				else
					specText:Push(spacer .. unitCacheRecord.talents.name);
				end
				
				specNameAdded = true;
			end
			
			if (cfg.t_showTalentText) and ((talentFormat == 1) or (talentFormat == 3)) and (unitCacheRecord.talents.pointsSpent) then
				spacer = (specText:GetCount() > 0) and " " or "";
				
				if (specNameAdded) then
					specText:Push(spacer .. TTT_COLOR.text.pointsSpent:WrapTextInColorCode("(" .. table.concat(unitCacheRecord.talents.pointsSpent, "/") .. ")"));
				else
					specText:Push(spacer .. TTT_COLOR.text.pointsSpent:WrapTextInColorCode(table.concat(unitCacheRecord.talents.pointsSpent, "/")));
				end
			end
		end
		
		if (specText:GetCount() > 0) then
			local tipLineTextTalents = LibFroznFunctions:FormatText("{prefix}: {specText}", {
				prefix = TTT_TEXT.talentsPrefix,
				specText = TTT_COLOR.text.spec:WrapTextInColorCode(specText:Concat())
			});
			
			if (tttTipLineIndexTalents) then
				_G["GameTooltipTextLeft" .. tttTipLineIndexTalents]:SetText(tipLineTextTalents);
			else
				GameTooltip:AddLine(tipLineTextTalents);
				tttTipLineIndexTalents = GameTooltip:NumLines();
			end
		end
	end
	
	if ((cfg.t_showAverageItemLevel) or (cfg.t_showGearScore)) and (unitCacheRecord.averageItemLevel) then
		local ailAndGSText = LibFroznFunctions:CreatePushArray();
		local useOnlyGSPrefix = false;
		
		if (unitCacheRecord.averageItemLevel == LFF_AVERAGE_ITEM_LEVEL.available) then
			if (unitCacheRecord.canInspect) then
				ailAndGSText:Push(TTT_TEXT.loading);
			else
				if (not cfg.t_talentDontShowOutOfRange) then
					ailAndGSText:Push(TTT_TEXT.outOfRange);
				end
			end
		
		elseif (unitCacheRecord.averageItemLevel == LFF_AVERAGE_ITEM_LEVEL.na) then
			ailAndGSText:Clear();
		
		elseif (unitCacheRecord.averageItemLevel == LFF_AVERAGE_ITEM_LEVEL.none) then
			ailAndGSText:Push(TTT_TEXT.none);
		
		elseif (unitCacheRecord.averageItemLevel) then
			local spacer;
			
			if (cfg.t_showAverageItemLevel) then
				local averageItemLevel = (unitCacheRecord.averageItemLevel.value > 0) and unitCacheRecord.averageItemLevel.value or "-";
				
				if (cfg.t_colorAILAndGSTextByQuality) then
					ailAndGSText:Push(unitCacheRecord.averageItemLevel.qualityColor:WrapTextInColorCode(averageItemLevel));
				else
					ailAndGSText:Push(averageItemLevel);
				end
			end
			
			if (cfg.t_showGearScore) then
				spacer = (ailAndGSText:GetCount() > 0) and ("  " .. TTT_COLOR.text.inlineGSPrefix:WrapTextInColorCode("GS: ")) or "";
				
				if (ailAndGSText:GetCount() == 0) then
					useOnlyGSPrefix = true;
				end
				
				local gearScore;
				
				if (cfg.t_gearScoreAlgorithm == LFF_GEAR_SCORE_ALGORITHM.TacoTip) then 
					gearScore = (unitCacheRecord.averageItemLevel.TacoTipGearScore > 0) and unitCacheRecord.averageItemLevel.TacoTipGearScore or "-";
					
					if (cfg.t_colorAILAndGSTextByQuality) then
						ailAndGSText:Push(spacer .. unitCacheRecord.averageItemLevel.TacoTipGearScoreQualityColor:WrapTextInColorCode(gearScore));
					else
						ailAndGSText:Push(spacer .. gearScore);
					end
				else 
					gearScore = (unitCacheRecord.averageItemLevel.TipTacGearScore > 0) and unitCacheRecord.averageItemLevel.TipTacGearScore or "-";
					
					if (cfg.t_colorAILAndGSTextByQuality) then
						ailAndGSText:Push(spacer .. unitCacheRecord.averageItemLevel.TipTacGearScoreQualityColor:WrapTextInColorCode(gearScore));
					else
						ailAndGSText:Push(spacer .. gearScore);
					end
				end
			end
		end
		
		if (ailAndGSText:GetCount() > 0) then
			local tipLineTextAverageItemLevel = LibFroznFunctions:FormatText("{prefix}: {averageItemLevelAndGearScore}", {
				prefix = useOnlyGSPrefix and TTT_TEXT.onlyGSPrefix or TTT_TEXT.ailAndGSPrefix,
				averageItemLevelAndGearScore = TTT_COLOR.text.ail:WrapTextInColorCode(ailAndGSText:Concat())
			});
			
			if (tttTipLineIndexAILAndGS) then
				_G["GameTooltipTextLeft" .. tttTipLineIndexAILAndGS]:SetText(tipLineTextAverageItemLevel);
			else
				GameTooltip:AddLine(tipLineTextAverageItemLevel);
				tttTipLineIndexAILAndGS = GameTooltip:NumLines();
			end
		end
	end
	
	LibFroznFunctions:RecalculateSizeOfGameTooltip(GameTooltip);
end
