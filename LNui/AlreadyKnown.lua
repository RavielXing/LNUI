local ADDON_NAME = ...
local _G = _G

	local function initDB(db, defaults)
		if type(db) ~= "table" then db = {} end
		if type(defaults) ~= "table" then return db end
		for k, v in pairs(defaults) do
			if type(v) == "table" then
				db[k] = initDB(db[k], v)
			elseif type(v) ~= type(db[k]) then
				db[k] = v
			end
		end
		return db
	end

	local dbDefaults = {
		r = 0,
		g = 1,
		b = 0,
		monochrome = false,
		debug = false,
		exclude = false
	}
	AlreadyKnownSettings = initDB(AlreadyKnownSettings, dbDefaults)
	local db = AlreadyKnownSettings


	local function Debug(text, ...)
		if (not db) or (not db.debug) then return end

		if text then
			if text:match("%%[dfqsx%d%.]") then
				(DEBUG_CHAT_FRAME or (ChatFrame3:IsShown() and ChatFrame3 or ChatFrame4)):AddMessage("|cffff9999"..ADDON_NAME..":|r " .. format(text, ...))
			else
				(DEBUG_CHAT_FRAME or (ChatFrame3:IsShown() and ChatFrame3 or ChatFrame4)):AddMessage("|cffff9999"..ADDON_NAME..":|r " .. strjoin(" ", text, tostringall(...)))
			end
		end
	end

	local function Print(text, ...)
		if text then
			if text:match("%%[dfqs%d%.]") then
				print("|cffffcc00".. ADDON_NAME ..":|r " .. format(text, ...))
			else
				print("|cffffcc00".. ADDON_NAME ..":|r " .. strjoin(" ", text, tostringall(...)))
			end
		end
	end

	local isPTR = IsPublicTestClient and IsPublicTestClient() or false

	local knownTable = {}

	local questItems = {
				[128491] = 39359, -- Alliance
				[128251] = 39359, -- Horde
				[128250] = 39358, -- Alliance
				[128489] = 39358, -- Horde
				[181313] = 62420, -- Snapper Soul
				[181314] = 62421, -- Gulper Soul
				[182165] = 62422, -- Ardenmoth Soul
				[182166] = 62423, -- Ursine soul
				[182168] = 62424, -- Crane Soul
				[182169] = 62425, -- Veilwing Soul
				[182170] = 62426, -- Gryphon Soul
				[182171] = 62427, -- Hippogryph Soul
				[182172] = 62428, -- Equine Soul
				[182174] = 62429, -- Leonine Soul
				[182175] = 62430, -- Moose Soul
				[182176] = 62431, -- Shadowstalker Soul
				[182177] = 62432, -- Owlcat Soul
				[182178] = 62433, -- Raptor Soul
				[182179] = 62434, -- Runestag Soul
				[182180] = 62435, -- Stag Soul
				[182181] = 62437, -- Tiger soul
				[182182] = 62438, -- Lupine Soul
				[182183] = 62439, -- Wolfhawk Soul
				[182184] = 62440, -- Wyvern Soul
				[182185] = 62436, -- Shrieker Soul
	}


	local specialItems = {
				[152964] = { 141605, 11, 269 }
	}


	local containerItems = {
			[21740] = {
				21724,
				21725,
				21726
			},
			[21741] = {
				21730,
				21731,
				21732
			},
			[21742] = {
				21727,
				21728,
				21729
			},
			[21743] = {
				21733,
				21734,
				21735
			},
		-- WoD
			[128319] = {
				128318
			}
	}

	local S_PET_KNOWN = strmatch(ITEM_PET_KNOWN, "[^%(]+")

	local S_ITEM_MIN_LEVEL = "^" .. gsub(ITEM_MIN_LEVEL, "%%d", "(%%d+)")
	local S_ITEM_CLASSES_ALLOWED = "^" .. gsub(ITEM_CLASSES_ALLOWED, "%%s", "(%%a+)")

	local S_HOUSING_DECOR_OWNED_COUNT_FORMAT = "^" .. gsub(HOUSING_DECOR_OWNED_COUNT_FORMAT, "(|cn[A-Z_]+:)|(|r)", "")
	S_HOUSING_DECOR_OWNED_COUNT_FORMAT = S_HOUSING_DECOR_OWNED_COUNT_FORMAT:gsub("%((.+)%)", "%%(%1%%)")
	S_HOUSING_DECOR_OWNED_COUNT_FORMAT = S_HOUSING_DECOR_OWNED_COUNT_FORMAT:gsub("%%d", "(%%d+)")

	local function _checkTooltipLine(text, i, tooltipTable, itemId, itemLink)
		local lines = #tooltipTable
		local toyLine = tooltipTable[i + 2] and tooltipTable[i + 2].leftText

		if text == ITEM_SPELL_KNOWN or strmatch(text, S_PET_KNOWN) then
			Debug("%d - Tip %d/%d: %s (%s / %s)", itemId, i, lines, tostring(text), text == ITEM_SPELL_KNOWN and "true" or "false", strmatch(text, S_PET_KNOWN) and "true" or "false")

			if lines - i <= 3 then
				return true
			end

		elseif text == TOY and toyLine == ITEM_SPELL_KNOWN then
			Debug("%d - Toy %d", itemId, i)
			return true

		elseif text == ITEM_COSMETIC then
			local knownTransmog = C_TransmogCollection.PlayerHasTransmogByItemInfo(itemLink)
			if knownTransmog then
				Debug("%d - Cosmetic %d", itemId, i)
				return true
			end
		elseif strmatch(text, S_HOUSING_DECOR_OWNED_COUNT_FORMAT) then
			local owned, _, placed, storage = strmatch(text, S_HOUSING_DECOR_OWNED_COUNT_FORMAT)
			owned = tonumber(owned) or 0
			if owned > 0 then
				Debug("%d - Decor %d (%d / %d / %d)", itemId, i, owned, placed, storage)
				return true
			end

		elseif isPTR then
			if strmatch(text, "Priest") then
				Debug("PTR Debug match:", text)
				return true
			elseif strmatch(text, "alcoholic beverage") then
				Debug("PTR Debug match:", text)
				return true
			elseif strmatch(text, "Owned: ") then
				Debug("PTR Debug match:", text, "->", strmatch(text, S_HOUSING_DECOR_OWNED_COUNT_FORMAT))
				return true
			end
		end

		return false
	end

	local function _checkIfKnown(itemLink)
		if knownTable[itemLink] then
			return true
		end

		local instantItemID, _, _, _, instantItemIcon, instantClassID, instantSubclassID = C_Item.GetItemInfoInstant(itemLink)
		local itemId = instantItemID or tonumber(itemLink:match("item:(%d+)"))
		local itemIcon = instantItemIcon
		local classId = instantClassID
		local subclassId = instantSubclassID

		if itemId then
			if questItems[itemId] then
				if C_QuestLog.IsQuestFlaggedCompleted(questItems[itemId]) then
					Debug("%d - QuestItem", itemId)
					knownTable[itemLink] = true
					return true
				end
				return false

			elseif specialItems[itemId] then
				local specialData = specialItems[itemId]
				local specialInfo = C_Item.GetItemInfo(specialData[1])
				local specialLink = specialInfo and specialInfo.itemLink
				if specialLink then
					local specialTbl = { strsplit(":", specialLink) }
					local specialInfo = tonumber(specialTbl[specialData[2]])
					if specialInfo == specialData[3] then
						Debug("%d, %d - SpecialItem", itemId, specialInfo)
						knownTable[itemLink] = true
						return true
					end
				end
				return false

			elseif containerItems[itemId] then
				local knownItemCount, totalItemCount = 0, 0
				for itemIterator = 1, #containerItems[itemId] do
					totalItemCount = totalItemCount + 1
					local thisItem = _checkIfKnown(format("item:%d", containerItems[itemId][itemIterator]))
					if thisItem then
						knownItemCount = knownItemCount + 1
					end
				end
				Debug("%d (%d/%d) - ContainerItem", itemId, knownItemCount, totalItemCount)
				if knownItemCount == totalItemCount then
					knownTable[itemLink] = true
					return true
				end
			end
		end

		if itemLink:match("|H(.-):") == "battlepet" then
			local _, battlepetId = strsplit(":", itemLink)
			battlepetId = tonumber(battlepetId)
			if battlepetId and C_PetJournal.GetNumCollectedInfo(battlepetId) > 0 then
				Debug("%d - BattlePet: %s %d", itemId, battlepetId, C_PetJournal.GetNumCollectedInfo(battlepetId))
				knownTable[itemLink] = true
				return true
			end
			return false
		end

		if classId == Enum.ItemClass.Miscellaneous then
			local itemInfo = C_Item.GetItemInfo(itemId)
			local itemName = itemInfo and itemInfo.itemName
			if itemName then
				if subclassId == Enum.ItemMiscellaneousSubclass.CompanionPet then
					local itemNameBrackets
					if itemName:match("%((%a+)%)") then
						local basicName, bracketInformation = itemName:match("([%a%s]+) %((%a+)%)")
						basicName = strtrim(basicName)
						itemNameBrackets = bracketInformation .. " " .. basicName
					end

					local _, numOwned = C_PetJournal.GetNumPets()
					for i = 1, numOwned do
						local _, _, owned, _, _, _, _, speciesName, icon, _, companionID = C_PetJournal.GetPetInfoByIndex(i)
							if owned then
								if itemIcon == icon and strmatch(itemName, speciesName) then
									Debug("%d - CompanionPet: (%d/%d) %s - CId: %d TId: %d", itemId, i, numOwned, speciesName, companionID, icon)
									knownTable[itemLink] = true
									return true
								elseif itemNameBrackets and strmatch(itemNameBrackets, speciesName) then
									Debug("%d - CompanionPet (Brackets): (%d/%d) %s (%s) - CId: %d TId: %d", itemId, i, numOwned, speciesName, itemNameBrackets, companionID, icon)
									knownTable[itemLink] = true
									return true
								end
							end
					end
					return false

				elseif subclassId == Enum.ItemMiscellaneousSubclass.Mount then
					local numMounts = C_MountJournal.GetNumMounts()
					for i = 1, numMounts do
						local creatureName, _, icon, _, _, _, _, _, _, _, isCollected, mountID = C_MountJournal.GetDisplayedMountInfo(i)
						if isCollected and (itemIcon == icon and strmatch(itemName, creatureName)) then
							Debug("%d Mount: (%d/%d) %s - MId: %d TId: %d", itemId, i, numMounts, creatureName, mountID, icon)
							knownTable[itemLink] = true
							return true
						end
					end
					return false
				end
			end

		elseif classId == Enum.ItemClass.Housing and subclassId == Enum.ItemHousingSubclass.Decor then
			local info = C_HousingCatalog.GetCatalogEntryInfoByItem(itemLink, true)
			if info and info.entryID then
				local entrySubtype = info.entryID.entrySubtype
				if entrySubtype == Enum.HousingCatalogEntrySubtype.OwnedUnmodifiedStack or entrySubtype == Enum.HousingCatalogEntrySubtype.OwnedModifiedStack then
					Debug("%d - Housing/Decor: %d (%d)", itemId, entrySubtype, info.entryID.recordID)
					knownTable[itemLink] = true
					return true
				end
			end
			return false

		end

		local tooltipData = C_TooltipInfo.GetHyperlink(itemLink)

		for i, line in ipairs(tooltipData.lines) do
			if line.leftText then
				local lineResult = _checkTooltipLine(line.leftText, i, tooltipData.lines, itemId, itemLink)
				if lineResult == true then
					knownTable[itemLink] = true
					return true
				end
			end
		end

		return false
	end

	local function _hookAH(self)
		local children = { self.ScrollTarget:GetChildren() }
		for i = 1, #children do
			local button = children[i]
			if button and button.rowData and button.rowData.itemKey.itemID then
				local itemLink
				if button.rowData.itemKey.itemID == 82800 then
					itemLink = format("|Hbattlepet:%d::::::|h[Dummy]|h", button.rowData.itemKey.battlePetSpeciesID)
				else
					itemLink = format("item:%d", button.rowData.itemKey.itemID)
				end

				if itemLink and _checkIfKnown(itemLink) then
					button.SelectedHighlight:Show()
					button.SelectedHighlight:SetVertexColor(db.r, db.g, db.b)
					button.SelectedHighlight:SetAlpha(.2)
					button.cells[2].Icon:SetVertexColor(db.r, db.g, db.b)
					button.cells[2].IconBorder:SetVertexColor(db.r, db.g, db.b)
					button.cells[2].Icon:SetDesaturated((db.monochrome))
				else
					button.SelectedHighlight:SetVertexColor(1, 1, 1)
					button.cells[2].Icon:SetVertexColor(1, 1, 1)
					button.cells[2].IconBorder:SetVertexColor(1, 1, 1)
					button.cells[2].Icon:SetDesaturated(false)
				end
			end
		end
	end

	local AK_SLOTS_PER_TAB = MAX_GUILDBANK_SLOTS_PER_TAB or 98
	local AK_SLOTS_PER_GROUP = NUM_SLOTS_PER_GUILDBANK_GROUP or 14
	local function _hookGBank()
		local tab = GetCurrentGuildBankTab()
		for i = 1, AK_SLOTS_PER_TAB do
			local index = mod(i, AK_SLOTS_PER_GROUP)
			if (index == 0) then
				index = AK_SLOTS_PER_GROUP
			end
			local column = math.ceil((i - .5) / AK_SLOTS_PER_GROUP)
			local button = GuildBankFrame.Columns[column].Buttons[index]
			local itemLink = GetGuildBankItemLink(tab, i)

			if itemLink and itemLink:match("item:82800") then
				local tooltipData = C_TooltipInfo.GetGuildBankItem(tab, i)

				if tooltipData and tooltipData.battlePetSpeciesID then
					local speciesId = tooltipData.battlePetSpeciesID

					if speciesId and speciesId > 0 then
						itemLink = format("|Hbattlepet:%d::::::|h[Dummy]|h", speciesId)
					end
				end

			end

			if itemLink and _checkIfKnown(itemLink) then
				SetItemButtonTextureVertexColor(button, 0.9*db.r, 0.9*db.g, 0.9*db.b)
				button:GetNormalTexture():SetVertexColor(0.9*db.r, 0.9*db.g, 0.9*db.b)
				SetItemButtonDesaturated(button, db.monochrome)
			else
				SetItemButtonTextureVertexColor(button, 1, 1, 1)
				button:GetNormalTexture():SetVertexColor(1, 1, 1)
				SetItemButtonDesaturated(button, false)
			end
		end
	end

	local function _hookMerchant()
		for i = 1, MERCHANT_ITEMS_PER_PAGE do
			local index = (((MerchantFrame.page - 1) * MERCHANT_ITEMS_PER_PAGE) + i)
			local itemButton = _G["MerchantItem"..i.."ItemButton"]
			local merchantButton = _G["MerchantItem"..i]
			local itemLink = GetMerchantItemLink(index)

			if itemLink and _checkIfKnown(itemLink) then
				SetItemButtonNameFrameVertexColor(merchantButton, db.r, db.g, db.b)
				SetItemButtonSlotVertexColor(merchantButton, db.r, db.g, db.b)
				SetItemButtonTextureVertexColor(itemButton, 0.9*db.r, 0.9*db.g, 0.9*db.b)
				SetItemButtonNormalTextureVertexColor(itemButton, 0.9*db.r, 0.9*db.g, 0.9*db.b)

				_G["MerchantItem"..i.."ItemButtonIconTexture"]:SetDesaturated((db.monochrome))
			else
				_G["MerchantItem"..i.."ItemButtonIconTexture"]:SetDesaturated(false)
			end
		end
	end
	-- 兼容"商人界面扩展"(Krowi_ExtendedVendorUI)：，lnui
-- 该插件隐藏原生槽位、改用自建槽位(ExtendVendorItem1..N)重绘商人页，
-- 其重绘会覆盖本插件施加在原生槽位上的颜色。
-- 因此导出此函数，由该插件在每次重绘后调用，重新应用"已学会"着色。
function AlreadyKnown_UpdateCustomSlots()
	for i = 1, 42 do
		local merchantButton = _G["ExtendVendorItem" .. i]
		if not merchantButton then
			break
		end
		if merchantButton:IsShown() then
			local itemButton = merchantButton.ItemButton
			if itemButton and itemButton.hasItem and itemButton.link then
				local itemLink = itemButton.link
				if _checkIfKnown(itemLink) then
					SetItemButtonNameFrameVertexColor(merchantButton, db.r, db.g, db.b)
					SetItemButtonSlotVertexColor(merchantButton, db.r, db.g, db.b)
					SetItemButtonTextureVertexColor(itemButton, 0.9*db.r, 0.9*db.g, 0.9*db.b)
					SetItemButtonNormalTextureVertexColor(itemButton, 0.9*db.r, 0.9*db.g, 0.9*db.b)
					if itemButton.IconTexture then
						itemButton.IconTexture:SetDesaturated(db.monochrome)
					end
				end
			end
		end
	end
end

hooksecurefunc("MerchantFrame_UpdateMerchantInfo", _hookMerchant)

	local f = CreateFrame("Frame")
	f:SetScript("OnEvent", function(self, event, ...)
		return self[event] and self[event](self, event, ...)
	end)
	f:RegisterEvent("ADDON_LOADED")
	f:RegisterEvent("PLAYER_ENTERING_WORLD")

	local needHooking = {
		Blizzard_AuctionHouseUI = true,
		Blizzard_GuildBankUI = true
	}
	function f:ADDON_LOADED(event, addOnName, containsBindings)
		if not needHooking[addOnName] then return end
		Debug("===", event, addOnName)

		if addOnName == "Blizzard_AuctionHouseUI" then
			hooksecurefunc(AuctionHouseFrame.BrowseResultsFrame.ItemList.ScrollBox, "Update", _hookAH)
			needHooking["Blizzard_AuctionHouseUI"] = false

		elseif addOnName == "Blizzard_GuildBankUI" then
			hooksecurefunc(GuildBankFrame, "Update", _hookGBank)
			needHooking["Blizzard_GuildBankUI"] = false

		end

		Debug("-> Hooks:", tostring(not needHooking["Blizzard_AuctionHouseUI"]), tostring(not needHooking["Blizzard_GuildBankUI"]))

		if not (needHooking["Blizzard_AuctionHouseUI"] or needHooking["Blizzard_GuildBankUI"]) then
			Debug("<- UnregisterEvent", event)
			self:UnregisterEvent(event)
		end
	end

	function f:PLAYER_ENTERING_WORLD(event, isInitialLogin, isReloadingUi)
		if isInitialLogin or isReloadingUi then
			Debug("===", event, isInitialLogin, isReloadingUi)
			local searcher = C_HousingCatalog.CreateCatalogSearcher()
		end
	end

	StaticPopupDialogs["ALREADYKNOWN_DEBUG"] = {
		text = "Check you have tested the correct item and then copy&paste the debug text from the editbox below, even if the editbox looks empty:\n\n(Use " .. NORMAL_FONT_COLOR:WrapTextInColorCode("Ctrl+A") .. " to select text, " .. NORMAL_FONT_COLOR:WrapTextInColorCode("Ctrl+C") .. " to copy text)\n\nItemTest: %s",
		button1 = OKAY,
		showAlert = true,
		hasEditBox = true,
		editBoxWidth = 260, --350,
		OnShow = function (self, data)
			self:GetEditBox():SetText("Something went wrong!")
		end,
		EditBoxOnTextChanged = function (self, data)
			if self:GetText() ~= data then
				self:SetText(data)
			end
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true
	}

	local function _debugTooltipData(tooltipData, header)
		local function _tooltipTableDebugIterator(debugTable, depth)
			local orderTable, iterationString = {}, ""
			depth = depth or 1

			for k, v in pairs(debugTable) do
				orderTable[#orderTable + 1] = k
			end
			table.sort(orderTable)

			for i = 1, #orderTable do
				local k, v = orderTable[i], debugTable[orderTable[i]]
				if type(v) == "table" then
					local tableName = type(k) == "string" and k or "[" .. k .. "]"
					if tableName ~= "args" and ((not db.exclude) or (db.exclude and tableName ~= "lines")) then
						iterationString = iterationString .. string.rep("\t", depth) .. tableName .. " = {\n" .. _tooltipTableDebugIterator(v, depth + 1) .. string.rep("\t", depth) .. "},\n"
					end
				elseif type(v) ~= "function" then
					iterationString = iterationString .. string.rep("\t", depth) .. k .. " = " .. tostring(v) .. ",\n"
				end
			end

			return iterationString
		end

		local debugOutput = "-----\n"
		if header and header ~= "" then
			debugOutput = debugOutput .. header .. "\n-----\n"
		end

		debugOutput = debugOutput .. "tooltipData = {\n" .. _tooltipTableDebugIterator(tooltipData) .. "}\n"
		debugOutput = debugOutput .. "-----"

		return debugOutput
	end

	local function _tooltipTest()
		local _, itemLink = GameTooltip:GetItem()
		if itemLink then
			local regionTable = {}
			local regions = { GameTooltip:GetRegions() }

			local itemInfo = C_Item.GetItemInfo(itemLink)
			local itemName = itemInfo and itemInfo.itemName
			local itemTexture = itemInfo and itemInfo.itemTexture
			local classId = itemInfo and itemInfo.classID
			local subclassId = itemInfo and itemInfo.subclassID
			local itemClass, itemSubclass
			for k, v in pairs(Enum.ItemClass) do
				if v == classId then
					itemClass = k
					break
				end
			end
			if itemClass and Enum["Item" .. itemClass .. "Subclass"] then
				for k, v in pairs(Enum["Item" .. itemClass .. "Subclass"]) do
					if v == subclassId then
						itemSubclass = k
						break
					end
				end
			end

			for i = 1, #regions do
				local region = regions[i]
				if region then
					local regionType = region:GetObjectType()
					if regionType == "FontString" then
						local text = region:GetText()
						if text and #strtrim(text) > 0 then
							regionTable[#regionTable + 1] = format("%d %s %s %s", i, regionType, tostring(region:GetName()), text)
						end
					elseif regionType == "Texture" then
						local texture = region:GetTexture()
						local atlas = region:GetAtlas()
						if (texture or atlas) and region:IsShown() then
							regionTable[#regionTable + 1] = format(atlas and "%d %s %s %s / %s" or "%d %s %s %s", i, regionType, tostring(region:GetName()), texture, atlas)
						end
					else
						regionTable[#regionTable + 1] = format("%d !%s! %s", i, regionType, tostring(region:GetName()))
					end
				end
			end

			if #regionTable > 0 then
				local line = format(
					"ItemTest: %s %s / %s\nItem: %s (%d %s/%d %s) - Regions: %d/%d - Known: %s\nItemLink: %s",
					ADDON_NAME, C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version"), (GetBuildInfo()),
					tostring(itemLink), classId, tostring(itemClass), subclassId, tostring(itemSubclass), #regionTable, #regions, tostring(_checkIfKnown(itemLink)),
					tostring(itemLink):gsub("|", "||")
				)
				for j = 1, #regionTable do
					line = line .. "\n" .. regionTable[j]
				end

				if classId == Enum.ItemClass.Miscellaneous and subclassId == Enum.ItemMiscellaneousSubclass.CompanionPet then
					line = line .. "\n-----\nCompanionPet:"
					local numPets, numOwned = C_PetJournal.GetNumPets()
					for index = 1, numOwned do
						local petID, speciesID, owned, customName, level, favorite, isRevoked, speciesName, icon, petType, companionID, tooltip, description, isWild, canBattle, isTradeable, isUnique, obtainable = C_PetJournal.GetPetInfoByIndex(index)
						if owned and (itemTexture == icon and strmatch(itemName, speciesName)) then
							line = line .. "\n- Index: " .. index .. " / " .. numOwned .. "\n- Name: " .. speciesName .. "\n- companionID: " .. companionID .. "\n- Icon: " .. icon
							break
						end
					end

				elseif classId == Enum.ItemClass.Miscellaneous and subclassId == Enum.ItemMiscellaneousSubclass.Mount then
					line = line .. "\n-----\nMount:"
					local numMounts = C_MountJournal.GetNumMounts()
					for index = 1, numMounts do
						local creatureName, spellID, icon, isActive, isUsable, sourceType, isFavorite, isFactionSpecific, faction, shouldHideOnChar, isCollected, mountID, isSteadyFlight = C_MountJournal.GetDisplayedMountInfo(index)
						if isCollected and (itemTexture == icon and strmatch(itemName, creatureName)) then
							line = line .. "\n- Index: " .. index .. " / " .. numMounts .. "\n- Name: " .. creatureName .. "\n- mountID: " .. mountID .. "\n- Icon: " .. icon
							break
						end
					end

				elseif classId == Enum.ItemClass.Housing and subclassId == Enum.ItemHousingSubclass.Decor then
					line = line .. "\n-----\nDecor entryID:"
					local info = C_HousingCatalog.GetCatalogEntryInfoByItem(itemLink, true)
					for entryKey, entryValue in pairs(info.entryID) do
						if entryKey == "entrySubtype" then
							for subType, numValue in pairs(Enum.HousingCatalogEntrySubtype) do
								if entryValue == numValue then
									line = line .. "\n- " .. entryKey .. ": " .. entryValue .. " (" .. subType .. ")"
									break
								end
							end
						else
							line = line .. "\n- " .. entryKey .. ": " .. entryValue
						end
					end
				end

				if db.debug then
					local tooltipData = C_TooltipInfo.GetHyperlink(itemLink)
					line = line .. "\n" .. _debugTooltipData(tooltipData)
				end
				local dialog = StaticPopup_Show("ALREADYKNOWN_DEBUG", tostring(itemLink)) -- Send to dialog for easy copy&paste for end user
					if dialog then
		 			dialog.data = line
		 		end
			else
				Print("%s GameTooltip is empty?", RED_FONT_COLOR:WrapTextInColorCode("!!!"))
			end
		else
			Print("%s No item under mouse?", RED_FONT_COLOR:WrapTextInColorCode("!!!"))
		end
	end


	local function _RGBToHex(r, g, b)
		r = r <= 255 and r >= 0 and r or 0
		g = g <= 255 and g >= 0 and g or 0
		b = b <= 255 and b >= 0 and b or 0
		return "ff" .. format("%02x%02x%02x", r, g, b)
	end

	local function _changedCallback()
		local R, G, B = ColorPickerFrame:GetColorRGB()
		local oR, oG, oB = ColorPickerFrame:GetPreviousValues()

		db.r, db.g, db.b = R, G, B
		RunNextFrame(function()
			if not ColorPickerFrame:IsShown() then
				Print("%s, Monochrome: %s", WrapTextInColorCode("custom", _RGBToHex(db.r*255, db.g*255, db.b*255)), (db.monochrome and GREEN_FONT_COLOR:WrapTextInColorCode("true") or RED_FONT_COLOR:WrapTextInColorCode("false")))
			end
		end)
	end

	local function _cancelCallback()
		local R, G, B = ColorPickerFrame:GetPreviousValues()

		db.r, db.g, db.b = R, G, B
		Print("Canceled, %s restored.", WrapTextInColorCode("old color", _RGBToHex(db.r*255, db.g*255, db.b*255)))
	end

	local function _noopCallback()
	end

	local function _ShowColorPicker(r, g, b, a, ...)
		local options = {
			swatchFunc = _changedCallback,
			opacityFunc = _noopCallback,
			cancelFunc = _cancelCallback,
			hasOpacity = false,
			opacity = 1,
			r = r,
			g = g,
			b = b
		}
		ColorPickerFrame:SetupColorPickerAndShow(options)
	end


	SLASH_ALREADYKNOWN1 = "/alreadyknown"
	SLASH_ALREADYKNOWN2 = "/ak"
	local SlashHandlers = {
		["green"] = function()
			db.r = 0; db.g = 1; db.b = 0
			return 1
		end,
		["blue"] = function()
			db.r = 0; db.g = 0; db.b = 1
			return 1
		end,
		["yellow"] = function()
			db.r = 1; db.g = 1; db.b = 0
			return 1
		end,
		["cyan"] = function()
			db.r = 0; db.g = 1; db.b = 1
			return 1
		end,
		["purple"] = function()
			db.r = 1; db.g = 0; db.b = 1
			return 1
		end,
		["gray"] = function()
			db.r = 0.5; db.g = 0.5; db.b = 0.5
			return 1
		end,
		["custom"] = function()
			_ShowColorPicker(db.r, db.g, db.b, false, _changedCallback)
			return 3
		end,
		["monochrome"] = function()
			db.monochrome = not db.monochrome
			return 2
		end,
		["debug"] = function()
			db.debug = not db.debug
			if db.debug then wipe(knownTable) end
			return 2
		end,
		["exclude"] = function()
			db.exclude = not db.exclude
			return 2
		end,
		["itemtest"] = function()
			_tooltipTest()
			return 3
		end,
		["future"] = function()
			Print("The future is now old man!")
			return 3
		end
	}

	SlashCmdList.ALREADYKNOWN = function(text)
		local command, params = strsplit(" ", text, 2)

		if SlashHandlers[command] then
			local output = SlashHandlers[command](params)

			if output == 1 then
				Print("%s, Monochrome: %s",
					WrapTextInColorCode(command, _RGBToHex(db.r*255, db.g*255, db.b*255)),
					(db.monochrome and GREEN_FONT_COLOR:WrapTextInColorCode("true") or RED_FONT_COLOR:WrapTextInColorCode("false"))
				)
				Debug("Debug: %s, Exclude: %s",
					GREEN_FONT_COLOR:WrapTextInColorCode("true"),
					(db.exclude and GREEN_FONT_COLOR:WrapTextInColorCode("true") or RED_FONT_COLOR:WrapTextInColorCode("false"))
				)
			elseif output == 2 then
				Print("%s: %s", (command:lower():gsub("^%l", string.upper)), (db[command:lower()] and GREEN_FONT_COLOR:WrapTextInColorCode("true") or RED_FONT_COLOR:WrapTextInColorCode("false")))
			end
		else
			Print("/alreadyknown ( green | blue | yellow | cyan | purple | gray | custom | monochrome )")
		end
	end