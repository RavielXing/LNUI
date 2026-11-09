
local MOD_NAME = ...;

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local tt = _G[MOD_NAME];
local ttIcons = {};

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, ttIcons, MOD_NAME .. " - Icons Module");


local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;


function ttIcons:OnConfigLoaded(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	configDb = _configDb;
	cfg = _cfg;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end

function ttIcons:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
	for icon, _ in self.iconPool:EnumerateActive() do
		icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
	end
	
	local tipsProcessed = {};
	
	for icon, _ in self.iconPool:EnumerateActive() do
		local tip = icon:GetParent();
		
		if (not tipsProcessed[tip]) then
			self:SetupTipsIcon(tip);
			
			tipsProcessed[tip] = true;
		end
	end
end

function ttIcons:OnUnitTipStyle(TT_CacheForFrames, tip, currentDisplayParams, first)
	self:SetupTipsIcon(tip);
end

function ttIcons:OnTipResetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams)
	self:HideTipsIcon(tip);
end


function ttIcons:SetupTipsIcon(tip)
	self:HideTipsIcon(tip);
	
	if (not cfg.enableIcons) then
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
	
	local currentIconCount = 0;
	local iconCount;
	
	if (cfg.iconUnitIsSecretValue) then
		iconCount = self:DisplayTipsIcon(tip, currentDisplayParams, "UNIT_IS_SECRET_VALUE", currentIconCount + 1);
		currentIconCount = currentIconCount + iconCount;
	end
	if (cfg.iconRaid) then
		iconCount = self:DisplayTipsIcon(tip, currentDisplayParams, "RAID", currentIconCount + 1);
		currentIconCount = currentIconCount + iconCount;
	end
	if (cfg.iconFaction) and (currentIconCount < cfg.iconMaxIcons) then
		iconCount = self:DisplayTipsIcon(tip, currentDisplayParams, "FACTION", currentIconCount + 1);
		currentIconCount = currentIconCount + iconCount;
	end
	if (cfg.iconCombat) and (currentIconCount < cfg.iconMaxIcons) then
		iconCount = self:DisplayTipsIcon(tip, currentDisplayParams, "COMBAT", currentIconCount + 1);
		currentIconCount = currentIconCount + iconCount;
	end
	if (cfg.iconClass) and (currentIconCount < cfg.iconMaxIcons) then
		iconCount = self:DisplayTipsIcon(tip, currentDisplayParams, "CLASS", currentIconCount + 1);
		currentIconCount = currentIconCount + iconCount;
	end
end

function ttIcons:DisplayTipsIcon(tip, currentDisplayParams, iconType, startingIconFrameIndex)
	local unitRecord = currentDisplayParams.unitRecord;
	
	if (unitRecord ~= LFF_UNIT_RECORD.SecretValue) and (not UnitExists(unitRecord.id)) then
		return 0;
	end
	
	local iconFrameIndex = startingIconFrameIndex - 1;
	local icon;
	
	if (unitRecord == LFF_UNIT_RECORD.SecretValue) then
		if (iconType == "UNIT_IS_SECRET_VALUE") then
			iconFrameIndex = iconFrameIndex + 1;
			
			icon = self.iconPool:Acquire();
			
			icon:SetParent(tip);
			icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
			
			icon.icon:SetTexture("Interface\\Garrison\\GarrisonBuildingUI"); 
			icon.icon:SetTexCoord(0.2353515625, 0.3017578125, 0.59375, 0.755859375);
		end
	else
		if (iconType == "RAID") then
			local raidIconIndex = GetRaidTargetIndex(unitRecord.id);
			
			if (raidIconIndex) then
				iconFrameIndex = iconFrameIndex + 1;
				
				icon = self.iconPool:Acquire();
				
				icon:SetParent(tip);
				icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
				
				icon.icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons");
				SetRaidTargetIconTexture(icon.icon, raidIconIndex);
			end
		
		elseif (iconType == "FACTION") then
			if (UnitIsPVPFreeForAll(unitRecord.id)) then
				iconFrameIndex = iconFrameIndex + 1;
				
				icon = self.iconPool:Acquire();
				
				icon:SetParent(tip);
				icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
				
				icon.icon:SetTexture("Interface\\TargetingFrame\\UI-PVP-FFA");
				icon.icon:SetTexCoord(0, 0.62, 0, 0.62);
			else
				local unitIsPVP = UnitIsPVP(unitRecord.id);
				
				if (not LibFroznFunctions:IsSecretValue(unitIsPVP)) and (unitIsPVP) then
					local englishFaction = UnitFactionGroup(unitRecord.id);
					
					if (englishFaction) and (englishFaction ~= "Neutral") then
						iconFrameIndex = iconFrameIndex + 1;
						
						icon = self.iconPool:Acquire();
						
						icon:SetParent(tip);
						icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
						
						icon.icon:SetTexture("Interface\\TargetingFrame\\UI-PVP-" .. englishFaction);
						icon.icon:SetTexCoord(0, 0.62, 0, 0.62);
					end
				end
			end
		
		elseif (iconType == "COMBAT") then
			if (UnitAffectingCombat(unitRecord.id)) then
				iconFrameIndex = iconFrameIndex + 1;
				
				icon = self.iconPool:Acquire();
				
				icon:SetParent(tip);
				icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
				
				icon.icon:SetTexture("Interface\\CharacterFrame\\UI-StateIcon");
				icon.icon:SetTexCoord(0.5, 1, 0, 0.5);
			end
		
		elseif (iconType == "CLASS") then
			if (unitRecord.isPlayer) then
				iconFrameIndex = iconFrameIndex + 1;
				
				icon = self.iconPool:Acquire();
				
				icon:SetParent(tip);
				icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
				
				local texCoord = CLASS_ICON_TCOORDS[unitRecord.classFile];
				
				if (texCoord) then
					icon.icon:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles");
					icon.icon:SetTexCoord(unpack(texCoord));
				end
			end
		end
	end
	
	if (icon) then
		local iconAnchor, tipAnchor = LibFroznFunctions:GetAnchorPointsByAnchorPointAndAlignment(cfg.iconAnchor, cfg.iconAnchorHorizontalAlign, cfg.iconAnchorVerticalAlign);
		
		if (iconAnchor) and (tipAnchor) then
			local offsetForIconFrameIndex = (cfg.iconSize + 2) * (iconFrameIndex - 1);
			local xOffset, yOffset = LibFroznFunctions:GetOffsetsByAnchorPointAndOffsetsAndGrowDirection(cfg.iconAnchor, 1, cfg.iconOffsetX, cfg.iconOffsetY, cfg.iconAnchorGrowDirection, offsetForIconFrameIndex);
			
			icon:ClearAllPoints();
			icon:SetPoint(iconAnchor, tip, tipAnchor, xOffset, yOffset);
			
			icon:Show();
		else
			iconFrameIndex = iconFrameIndex - 1;
			
			self.iconPool:Release(icon);
		end
	end
	
	return iconFrameIndex - startingIconFrameIndex + 1;
end

ttIcons.iconPool = CreateFramePool("Frame", nil, nil, nil, false, function(icon)
	icon.icon = icon:CreateTexture(nil, "BACKGROUND");
	icon.icon:SetAllPoints();
	
	function icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		self:SetSize(cfg.iconSize, cfg.iconSize);
	end
	
	icon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
end);

function ttIcons:HideTipsIcon(tip)
	for icon, _ in self.iconPool:EnumerateActive() do
		if (icon:GetParent() == tip) then
			self.iconPool:Release(icon);
		end
	end
end
