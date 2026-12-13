local MOD_NAME = ...;
local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");
local tt = _G[MOD_NAME];
local ttFactionIcon = {};
LibFroznFunctions:RegisterForGroupEvents(MOD_NAME, ttFactionIcon, MOD_NAME .. " - Faction Icon Module");
local configDb, cfg;
local TT_ExtendedConfig;
local TT_CacheForFrames;

local TT_FACTION_ICON = {
	Alliance = "Interface\\FriendsFrame\\PlusManz-Alliance",
	Horde = "Interface\\FriendsFrame\\PlusManz-Horde"
};
local TT_FACTION_ICON_SIZE = 64;
local TT_FACTION_ICON_ALPHA = 0.7;
local TT_FACTION_ICON_OFFSET_X = -6;
local TT_FACTION_ICON_OFFSET_Y = -6;
local TT_FACTION_ICON_LAYER = "BORDER";
local TT_FACTION_ICON_SUBLEVEL = -8;

function ttFactionIcon:OnConfigLoaded(_TT_CacheForFrames, _configDb, _cfg, _TT_ExtendedConfig)
	TT_CacheForFrames = _TT_CacheForFrames;
	configDb = _configDb;
	cfg = _cfg;
	TT_ExtendedConfig = _TT_ExtendedConfig;
end

function ttFactionIcon:OnApplyConfig(TT_CacheForFrames, configDb, cfg, TT_ExtendedConfig)
	for tip, _ in pairs(TT_CacheForFrames) do
		self:HideFactionIcon(tip);
	end
end

function ttFactionIcon:GetFactionIconTexture(tip)
	local icon = tip.TT_FactionIcon;

	if (not icon) then
		icon = tip:CreateTexture(nil, TT_FACTION_ICON_LAYER, nil, TT_FACTION_ICON_SUBLEVEL);
		icon:SetSize(TT_FACTION_ICON_SIZE, TT_FACTION_ICON_SIZE);
		icon:SetPoint("TOPRIGHT", tip, "TOPRIGHT", TT_FACTION_ICON_OFFSET_X, TT_FACTION_ICON_OFFSET_Y);
		icon:Hide();
		tip.TT_FactionIcon = icon;
	end

	return icon;
end

function ttFactionIcon:HideFactionIcon(tip)
	local icon = tip.TT_FactionIcon;

	if (icon) then
		icon:Hide();
	end
end

function ttFactionIcon:UpdateFactionIcon(tip, unitRecord)
	if (not cfg.showFactionIcon) or (not cfg.showUnitTip) or (not unitRecord) or (unitRecord == LFF_UNIT_RECORD.SecretValue) or (not unitRecord.isPlayer) then
		self:HideFactionIcon(tip);

		return;
	end

	local englishFaction = LibFroznFunctions:GetUnitFactionGroup(unitRecord.id);
	local factionIconTexture = (not LibFroznFunctions:IsSecretValue(englishFaction)) and TT_FACTION_ICON[englishFaction];

	if (not factionIconTexture) then
		self:HideFactionIcon(tip);

		return;
	end

	local icon = self:GetFactionIconTexture(tip);
	icon:SetTexture(factionIconTexture);
	icon:SetTexCoord(0, 1, 0, 1);
	icon:SetAlpha(TT_FACTION_ICON_ALPHA);
	icon:Show();
end

function ttFactionIcon:OnUnitTipStyle(TT_CacheForFrames, tip, currentDisplayParams, first)
	self:UpdateFactionIcon(tip, currentDisplayParams.unitRecord);
end

function ttFactionIcon:OnTipSetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams, tipContent)
	self:HideFactionIcon(tip);
end

function ttFactionIcon:OnTipResetCurrentDisplayParams(TT_CacheForFrames, tip, currentDisplayParams)
	self:HideFactionIcon(tip);
end