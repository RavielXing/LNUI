local GetItemInfo = GetItemInfo or C_Item.GetItemInfo


local REVISION = 6; 
if (type(LibItemString) == "table") and (REVISION <= LibItemString.REVISION) then
	return;
end

LibItemString = LibItemString or {};
local LIS = LibItemString;			
LIS.REVISION = REVISION;
LIS.ScanTip = LIS.ScanTip or CreateFrame("GameTooltip","LibItemStringScanTip",nil,"GameTooltipTemplate");
LIS.ScanTip:SetOwner(UIParent,"ANCHOR_NONE");

GET_UPGRADED_ITEM_LEVEL_REV = 12;


LIS.TOOLTIP_MAXLINE_LEVEL = 12;

LIS.ITEM_LEVEL_PATTERN = ITEM_LEVEL:gsub("%%d","(%%d+)");

LIS.ITEMSTRING_PATTERN = "(item:[^|]+)";	

LIS.ITEMSTRING_PROPERTY_INDEX = {
	itemID					= 1,
	enchant					= 2,
	gemID1					= 3,
	gemID2					= 4,
	gemID3					= 5,
	gemID4					= 6,
	suffixID				= 7,
	uniqueID				= 8,
	linkLevel				= 9,
	specializationID		= 10,
	upgradeTypeID			= 11,
	instanceDifficultyID	= 12,
	numBonusIDs				= 13,
	upgradeValue			= -1,	
	unknown1				= -2,
	unknown2				= -3,
	unknown3				= -4,

}

LIS.UPGRADED_LEVEL_ADJUST = {
	[001] = 8, 
	[373] = 4, 
	[374] = 8, 
	[375] = 4, 
	[376] = 4, 
	[377] = 4, 
	[379] = 4, 
	[380] = 4, 
	[446] = 4, 
	[447] = 8, 
	[452] = 8, 
	[454] = 4, 
	[455] = 8, 
	[457] = 8, 
	[459] = 4, 
	[460] = 8, 
	[461] = 12, 
	[462] = 16, 
	[466] = 4,
	[467] = 8,
	[469] = 4,
	[470] = 8,
	[471] = 12,
	[472] = 16,
	[492] = 4,
	[493] = 8,
	[495] = 4,
	[496] = 8,
	[497] = 12,
	[498] = 16,
	[504] = 12,	
	[505] = 16,	
	[506] = 20,	
	[507] = 24,	
	[530] = 5,	
	[531] = 10,	
	[535] = 15,
	[536] = 30,
	[537] = 45,
};

LIS.TIMEWARPED_LEVEL_ADJUST = {
	[615] = 660, 
	[692] = 675, 
};

LIS.TIMEWARPED_WARFORGED_LEVEL_ADJUST = {
	[071] = 151,
	[072] = 155,
	[073] = 159,
	[074] = 163,
	[075] = 167,
	[076] = 171,
	[077] = 175,
	[078] = 179,
	[079] = 183,
	[080] = 187,
	[081] = 279,
	[082] = 293,
	[083] = 306,
	[084] = 320,
	[085] = 333,
	[086] = 384,
	[087] = 404,
	[088] = 424,
	[089] = 443,
	[090] = 463,
	[091] = 530,
	[092] = 540,
	[093] = 550,
	[094] = 560,
	[095] = 570,
	[096] = 580,
	[097] = 590,
	[098] = 598,
	[099] = 605,
	[656] = 675, 
};


LIS.__index = function(tbl,k)
	if (LIS[k]) then
		return LIS[k];
	elseif (type(k) == "string") then
		local propIndex = LIS.ITEMSTRING_PROPERTY_INDEX[k];
		if (propIndex) then
			if (propIndex < 0) then
				propIndex = LIS.ITEMSTRING_PROPERTY_INDEX.numBonusIDs + tbl.numBonusIDs + abs(propIndex);
			end
			return tbl[propIndex] or 0;
		end
		local bonusIdIndex = tonumber(k:match("bonusID(%d+)"));
		if (bonusIdIndex) then
			local propIndex = LIS.ITEMSTRING_PROPERTY_INDEX.numBonusIDs;
			local numBonusIDs = tbl.numBonusIDs;
			return (numBonusIDs > 0) and (bonusIdIndex <= numBonusIDs) and tbl[propIndex + bonusIdIndex] or nil;
		end
	elseif (type(k) == "number") then
		if (k < 0) then
			local propIndex = LIS.ITEMSTRING_PROPERTY_INDEX.numBonusIDs + tbl.numBonusIDs + abs(k);
			return tbl[propIndex];
		end
	end
end

LIS.__tostring = function(tbl)
	local itemLink = tbl.linkType;
	for index, value in ipairs(tbl) do
		itemLink = itemLink .. ":" .. (value == 0 and "" or tostring(value));
	end
	return itemLink;
end


function LIS:New(itemLink,itemStringTable)
	if (type(itemLink) == "string") then
		itemStringTable = setmetatable(itemStringTable or {},LIS);

		local itemString = itemLink:match(LIS.ITEMSTRING_PATTERN);
		itemStringTable:Parse(itemString);

		return itemStringTable;
	end
end

function LIS:Parse(itemString)
	wipe(self);
	self.source = itemString;

	if (type(itemString) ~= "string") then
		return;
	end

	local index = 0;
	for value in self.source:gmatch("([^:]*):?") do
		index = (index + 1);
		if (index == 1) then
			self.linkType = value;		
		else
			self[#self + 1] = tonumber(value) or 0;
		end
	end
	self[#self] = nil;	
end

function LIS:GetFieldName(fieldindex)
	local fieldIndices = self.ITEMSTRING_PROPERTY_INDEX;
	if (fieldindex > fieldIndices.numBonusIDs) then
		local bonusIndex = (fieldindex - fieldIndices.numBonusIDs);
		return format("bonusID%d",bonusIndex)
	end
	for name, index in next, fieldIndices do
		if (fieldindex == index) then
			return name;
		end
	end
	return UNKNOWN;
end

function LIS:GetUpgradedItemLevel()
	local _, _, _, itemLevel = C_Item.GetItemInfo(self.source);
	if not (itemLevel) then
		return nil;
	end

	local timewarp = self.bonusID1;
	local warforged = self.bonusID2;
	local upgradeValue = self.upgradeValue;

	if (itemLevel >= 450) and (LIS.UPGRADED_LEVEL_ADJUST[upgradeValue]) then
		return itemLevel + LIS.UPGRADED_LEVEL_ADJUST[upgradeValue];
	else
		return LIS.TIMEWARPED_WARFORGED_LEVEL_ADJUST[warforged] or LIS.TIMEWARPED_LEVEL_ADJUST[timewarp] or itemLevel;
	end
end

function LIS:GetTooltipItemLevel(itemLink)
	if (C_TooltipInfo) then 
		local tooltipData = C_TooltipInfo.GetHyperlink(itemLink);
		
		if (tooltipData) then
			for i = 2, min(#tooltipData.lines, LIS.TOOLTIP_MAXLINE_LEVEL) do
				local line = tooltipData.lines[i];
				
				if line.leftText then
					local itemLevel = tonumber(line.leftText:match(LIS.ITEM_LEVEL_PATTERN));
					
					if (itemLevel) then
						return itemLevel;
					end
				end
			end
		end
	else 
		LIS.ScanTip:ClearLines();
		LIS.ScanTip:SetHyperlink(itemLink);

		for i = 2, min(LIS.ScanTip:NumLines(),LIS.TOOLTIP_MAXLINE_LEVEL) do
			local line = _G["LibItemStringScanTipTextLeft"..i]:GetText();
			local itemLevel = tonumber(line:match(LIS.ITEM_LEVEL_PATTERN));
			if (itemLevel) then
				return itemLevel;
			end
		end
	end
end

function LIS:GetTrueItemLevel(itemLink)
	return self:GetTooltipItemLevel(itemLink);
end

function GetUpgradedItemLevelFromItemLink(itemLink)
	return LIS:GetTrueItemLevel(itemLink);
end