local _, addon = ...
local L = addon.L;
local GameTooltipItemManager = addon.GameTooltipManager:GetItemManager();
local AddTextureToTooltip = addon.API.AddTextureToTooltip;


local floor = math.floor;
local GetItemSpell = C_Item.GetItemSpell;
local GetRecipeSchematic = C_TradeSkillUI.GetRecipeSchematic;
local GetItemNameByID = C_Item.GetItemNameByID;
local GetItemIconByID = C_Item.GetItemIconByID;
local GetItemCount = C_Item.GetItemCount;
local GetCurrencyInfo = C_CurrencyInfo.GetCurrencyInfo;
local GetItemInfoInstant = C_Item.GetItemInfoInstant;
local IsShiftKeyDown = IsShiftKeyDown;


local ItemReagentCache = {};
local QuantityOverride = {};

local IgnoredItems = {
	[254267] = true,    
};


local ItemSubModule = {};

function ItemSubModule:ProcessData(tooltip, itemID)
	if self.enabled then
		if ItemReagentCache[itemID] == nil then
			local _, _, _, _, _, classID = GetItemInfoInstant(itemID);
			local _, spellID = GetItemSpell(itemID);
			if spellID and classID ~= 8 then    
				local schematic = GetRecipeSchematic(spellID, false);
				if schematic and schematic.reagentSlotSchematics then
					local recipeID = schematic.recipeID;
					local numReagents = 0;
					local reagents = {};
					local reagentItemID;
					local tbl;
					for k, v in ipairs(schematic.reagentSlotSchematics) do
						if v.required and v.reagents and v.reagents[1] and (v.reagents[1].itemID or v.reagents[1].currencyID) then
							numReagents = numReagents + 1;
							reagentItemID = v.reagents[1].itemID;
							tbl = {};
							tbl.quantityRequired = v.quantityRequired or 1;
							if reagentItemID then
								tbl.itemID = reagentItemID;
								if QuantityOverride[recipeID] and QuantityOverride[recipeID][reagentItemID] then
									tbl.quantityRequired = QuantityOverride[recipeID][reagentItemID];
								end
							else
								tbl.currencyID = v.reagents[1].currencyID;
							end
							reagents[numReagents] = tbl;
						end
					end

					if numReagents > 0 then
						local info = {};
						info.reagents = reagents;
						info.spellID = spellID;
						if schematic.outputItemID then
							info.outputItemID = schematic.outputItemID;
						end
						ItemReagentCache[itemID] = info;
					else
						ItemReagentCache[itemID] = false;
					end
				else
					ItemReagentCache[itemID] = false;
				end
			else
				ItemReagentCache[itemID] = false;
			end
		end

		if ItemReagentCache[itemID] and not IgnoredItems[itemID] then
			tooltip:AddLine(" ");
			local info = ItemReagentCache[itemID];
			local name, count, quantityText, icon, maxOutput, numOuput;
			local requireUpdate;
			local isMultipleReagent = #info.reagents > 1;
			for k, v in ipairs(info.reagents) do
				if v.itemID then
					name = GetItemNameByID(v.itemID);
					if (not name) or name == "" then
						requireUpdate = true;
						name = "Item: "..v.itemID;
					end
					count = GetItemCount(v.itemID, true, false, true, true);
					icon = GetItemIconByID(v.itemID)
					if isMultipleReagent and v.itemID == itemID then
						name = "* "..name;
					end
				elseif v.currencyID then
					local currencyInfo = GetCurrencyInfo(v.currencyID);
					if currencyInfo then
						name = currencyInfo.name;
						count = currencyInfo.quantity;
						icon = currencyInfo.iconFileID;
					end
				end

				if name then
					quantityText = count.."/"..v.quantityRequired;
					if count >= v.quantityRequired then
						tooltip:AddDoubleLine(name, quantityText, 1, 1, 1, 1, 1, 1);
						numOuput = floor(count / v.quantityRequired);
						if maxOutput then
							if numOuput < maxOutput then
								maxOutput = numOuput;
							end
						else
							maxOutput = numOuput;
						end
					else
						tooltip:AddDoubleLine(name, quantityText, 1, 0.125, 0.125, 1, 0.125, 0.125);
						maxOutput = 0;
					end
					AddTextureToTooltip(tooltip, icon);
				end
			end

			if info.outputItemID and IsShiftKeyDown() then
				name = GetItemNameByID(info.outputItemID);
				if (not name) or name == "" then
					requireUpdate = true;
				end
				GameTooltipItemManager:AppendItemInfo(tooltip, info.outputItemID);
			end

			if maxOutput and maxOutput > 1 and info.outputItemID then
				tooltip:AddLine(" ");
				tooltip:AddLine(string.format(L["Can Create Multiple Item Format"], maxOutput), 1, 0.82, 0, true);
			end

			if requireUpdate and tooltip.RefreshDataNextUpdate then
				tooltip:RefreshDataNextUpdate();
			end


			return true
		end

		return false
	else
		return false
	end
end

function ItemSubModule:GetDBKey()
	return "TooltipItemReagents"
end

function ItemSubModule:SetEnabled(enabled)
	self.enabled = enabled == true
	GameTooltipItemManager:RequestUpdate();
end

function ItemSubModule:IsEnabled()
	return self.enabled == true
end

do
	local function EnableModule(state)
		if state then
			ItemSubModule:SetEnabled(true);
			GameTooltipItemManager:AddSubModule(ItemSubModule);
		else
			ItemSubModule:SetEnabled(false);
		end
	end

	local moduleData = {
		name = addon.L["ModuleName TooltipItemReagents"],
		dbKey = ItemSubModule:GetDBKey(),
		description = addon.L["ModuleDescription TooltipItemReagents"],
		toggleFunc = EnableModule,
		categoryID = 3,
		uiOrder = 10,
		moduleAddedTime = 1736940000,
		categoryKeys = {
			"Inventory",
		},
		searchTags = {
			"Tooltip",
		},
	};

	addon.ControlCenter:AddModule(moduleData);
end




do  

	QuantityOverride[404592] = {
		[204340] = 30,   
	};

	QuantityOverride[428667] = {
		[211297] = 2,   
	};

	QuantityOverride[467635] = {
		[230905] = 2,   
	};

	QuantityOverride[468717] = {
		[231757] = 2,   
	};

	QuantityOverride[1283168] = {
		[268650] = 5,   
	};
end
