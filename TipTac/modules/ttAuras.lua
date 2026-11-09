
local MOD_NAME = ...;

local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

local tt = _G[MOD_NAME];
local ttAuras = {};

LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, ttAuras, MOD_NAME .. " - Auras Module");


local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;

local TT_DEFAULT_AURAS_PER_ROW = 8;

local validSelfCasterUnits = {
	player = true,
	pet = true,
	vehicle = true
};


function ttAuras:OnConfigLoaded(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	configDb = _configDb;
	cfg = _cfg;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end

function ttAuras:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
	for aura, _ in self.aurasPool:EnumerateActive() do
		aura:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
	end
	
	local tipsProcessed = {};
	
	for aura, _ in self.aurasPool:EnumerateActive() do
		local tip = aura:GetParent();
		
		if (not tipsProcessed[tip]) then
			self:SetupUnitTipsAuras(tip);
			
			tipsProcessed[tip] = true;
		end
	end
end

function ttAuras:OnUnitTipPostStyle(TT_CacheForFrames, tip, currentDisplayParams, first)
	self:SetupUnitTipsAuras(tip);
end

function ttAuras:OnTipResetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams)
	self:HideUnitTipsAuras(tip);
end


function ttAuras:SetupUnitTipsAuras(tip)
	self:HideUnitTipsAuras(tip);
	
	if (not cfg.enableAuras) then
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
	
	local currentAuraCount = 0;
	local auraCount, lastAura;
	local offsetForClampRectInsets = 0;
	
	if (cfg.showBuffs) then
		auraCount, lastAura, offsetForClampRectInsets = self:DisplayUnitTipsAuras(tip, currentDisplayParams, "HELPFUL", currentAuraCount + 1, lastAura, offsetForClampRectInsets);
		currentAuraCount = currentAuraCount + auraCount;
	end
	if (cfg.showDebuffs) then
		auraCount, lastAura, offsetForClampRectInsets = self:DisplayUnitTipsAuras(tip, currentDisplayParams, "HARMFUL", currentAuraCount + 1, lastAura, offsetForClampRectInsets);
		currentAuraCount = currentAuraCount + auraCount;
	end
	
	if (offsetForClampRectInsets > 0) then
		local leftOffset, rightOffset, topOffset, bottomOffset = tip:GetClampRectInsets();
		
		if (cfg.aurasAtBottom) then
			if (not LibFroznFunctions:IsSecretValue(bottomOffset)) and (bottomOffset > -offsetForClampRectInsets) then
				LibFroznFunctions:FireGroupEvent(MOD_NAME, "SetClampRectInsetsToTip", tip, leftOffset, rightOffset, topOffset, -offsetForClampRectInsets);
			end
		else
			if (not LibFroznFunctions:IsSecretValue(topOffset)) and (topOffset < offsetForClampRectInsets) then
				LibFroznFunctions:FireGroupEvent(MOD_NAME, "SetClampRectInsetsToTip", tip, leftOffset, rightOffset, offsetForClampRectInsets, bottomOffset);
			end
		end
	end
end

function ttAuras:DisplayUnitTipsAuras(tip, currentDisplayParams, auraType, startingAuraFrameIndex, lastAura, offsetForClampRectInsets)
	local unitRecord = currentDisplayParams.unitRecord;
	
	if (unitRecord == LFF_UNIT_RECORD.SecretValue) then
		return 0, nil, 0;
	end
	
	local tipWidth = tip:GetWidth();
	local aurasPerRow = (not LibFroznFunctions:IsSecretValue(tipWidth)) and (floor((tipWidth - 4) / (cfg.auraSize + 2))) or TT_DEFAULT_AURAS_PER_ROW; 
	
	if (aurasPerRow <= 0) then
		aurasPerRow = 1;
	end
	
	local xOffsetBasis = (auraType == "HELPFUL" and 1 or -1);             
	
	local queryIndex = 0;                              
	local auraFrameIndex = startingAuraFrameIndex - 1; 
	
	local horzAnchor1 = (auraType == "HELPFUL" and "LEFT" or "RIGHT");
	local horzAnchor2 = LibFroznFunctions:MirrorAnchorPointVertically(horzAnchor1);
	
	local vertAnchor = (cfg.aurasAtBottom and "TOP" or "BOTTOM");
	local anchor1 = (vertAnchor .. horzAnchor1);
	local anchor2 = (LibFroznFunctions:MirrorAnchorPointHorizontally(vertAnchor) .. horzAnchor1);
	
	while (true) do
		queryIndex = queryIndex + 1;
		
		local unitAuraData = LibFroznFunctions:GetAuraDataByIndex(unitRecord.id, queryIndex, auraType);
		
		if (not unitAuraData) or (not unitAuraData.name) or (not unitAuraData.icon) or ((auraFrameIndex - 1) / aurasPerRow > cfg.auraMaxRows) then
			break;
		end
		
		if (not cfg.selfAurasOnly) or (LibFroznFunctions:IsSecretValue(unitAuraData.sourceUnit)) or (validSelfCasterUnits[unitAuraData.sourceUnit]) then
			auraFrameIndex = auraFrameIndex + 1;
			
			local aura = self.aurasPool:Acquire();
			
			aura:SetParent(tip);
			aura:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
			
			aura:ClearAllPoints();
			
			if ((auraFrameIndex - 1) % aurasPerRow == 0) or (auraFrameIndex == startingAuraFrameIndex) then
				local x = (xOffsetBasis * 2);
				local y = (cfg.auraSize + 2) * floor((auraFrameIndex - 1) / aurasPerRow) + 1 + cfg.auraOffset;
				
				if (cfg.aurasAtBottom) then
					if (currentDisplayParams.isSetBottomOverlayToHighlightTipTacDeveloper) then
						y = y + (math.max(4 - cfg.auraOffset, 0));
					end
				else
					if (currentDisplayParams.isSetTopOverlayToHighlightTipTacDeveloper) then
						y = y + (math.max(9 - cfg.auraOffset, 0));
					end
				end
				
				aura:SetPoint(anchor1, tip, anchor2, x, cfg.aurasAtBottom and -y or y);
				
				local newOffsetForClampRectInsets = y + (cfg.auraSize + 2);
				
				if (newOffsetForClampRectInsets > offsetForClampRectInsets) then
					offsetForClampRectInsets = newOffsetForClampRectInsets;
				end
			else
				aura:SetPoint(horzAnchor1, lastAura, horzAnchor2, xOffsetBasis * 2, 0);
			end
			
			local hideAuraCooldown = true;
			
			if (cfg.showAuraCooldown) then
				if (LibFroznFunctions:IsSecretValue(unitAuraData.duration)) then
				elseif (unitAuraData.duration) and (unitAuraData.duration > 0) and (unitAuraData.expirationTime) and (unitAuraData.expirationTime > 0) then
					aura.cooldown:SetCooldown(unitAuraData.expirationTime - unitAuraData.duration, unitAuraData.duration);
					hideAuraCooldown = false;
				end
			end
			
			if (hideAuraCooldown) then
				aura.cooldown:Hide();
			end
			
			aura.icon:SetTexture(unitAuraData.icon);
			
			local hideAuraCount = true;
			
			if (cfg.auraStackCount) then
				if (LibFroznFunctions:IsSecretValue(unitAuraData.applications)) then
					local auraApplicationDisplayCount = LibFroznFunctions:GetAuraApplicationDisplayCount(unitRecord.id, unitAuraData.auraInstanceID);
					
					if (auraApplicationDisplayCount) then
						aura.count:SetText(auraApplicationDisplayCount);
						hideAuraCount = false;
					end
				elseif (unitAuraData.applications) and (unitAuraData.applications > 1) then
					aura.count:SetText(unitAuraData.applications);
					hideAuraCount = false;
				end
			end
			
			if (hideAuraCount) then
				aura.count:SetText("");
			end
			
			local hideAuraBorder = true;
			
			if (auraType == "HARMFUL") then
				local dispelTypeColor = LibFroznFunctions:GetDispelTypeColor(unitAuraData.dispelName, unitRecord.id, unitAuraData.auraInstanceID);
				
				if (dispelTypeColor) then
					aura.border:SetVertexColor(dispelTypeColor:GetRGBA());
					aura.border:Show();
					hideAuraBorder = false;
				end
			end
			
			if (hideAuraBorder) then
				aura.border:Hide();
			end
			
			aura:Show();
			
			lastAura = aura;
		end
	end
	
	local auraCount = auraFrameIndex - startingAuraFrameIndex + 1;
	
	return auraCount, lastAura, offsetForClampRectInsets;
end

ttAuras.aurasPool = CreateFramePool("Frame", nil, nil, nil, false, function(aura)
	aura.count = aura:CreateFontString(nil, "OVERLAY");
	aura.count:SetPoint("BOTTOMRIGHT", 1, 0);
	
	aura.icon = aura:CreateTexture(nil, "BACKGROUND");
	aura.icon:SetAllPoints();
	aura.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93);
	
	aura.cooldown = CreateFrame("Cooldown", nil, aura, "CooldownFrameTemplate");
	aura.cooldown:SetReverse(1);
	aura.cooldown:SetAllPoints();
	aura.cooldown:SetFrameLevel(aura:GetFrameLevel());
	aura.cooldown:SetHideCountdownNumbers(true);
	
	aura.border = aura:CreateTexture(nil, "OVERLAY");
	aura.border:SetPoint("TOPLEFT", -1, 1);
	aura.border:SetPoint("BOTTOMRIGHT", 1, -1);
	aura.border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays");
	aura.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625);
	
	function aura:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
		self:SetSize(cfg.auraSize, cfg.auraSize);
		self.count:SetFont(GameFontNormal:GetFont(), cfg.auraSize / 2, "OUTLINE");
		self.cooldown.noCooldownCount = cfg.noCooldownCount;
	end
	
	aura:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig);
end);

function ttAuras:HideUnitTipsAuras(tip)
	for aura, _ in self.aurasPool:EnumerateActive() do
		if (aura:GetParent() == tip) then
			self.aurasPool:Release(aura);
		end
	end
end
