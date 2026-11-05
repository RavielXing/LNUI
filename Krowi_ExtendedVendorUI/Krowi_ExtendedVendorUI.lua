local ADDON_NAME = ...

------------------------------- 可调参数 -------------------------------------
local DEFAULT_ROWS     = 5   -- 默认行数：3 列 × 5 行 = 15 件/页
local MIN_ROWS         = 4   -- 最小行数（数据钳制下限）
local MAX_ROWS         = 7   -- 最大行数（7 行 × 6 列 = 42 件/页，与 MAX_SLOTS 对应）
local TOGGLE_ROWS      = { 4, 5, 6, 7 }  -- 设置菜单中可切换的行数集合：4 / 5 / 6 / 7
local DEFAULT_COLUMNS  = 3   -- 默认列数：3 列 × 5 行 = 15 件/页
local MIN_COLUMNS      = 2   -- 最小列数（数据钳制下限，2 列即暴雪原生）
local MAX_COLUMNS      = 6   -- 最大列数（数据钳制上限）
local TOGGLE_COLUMNS   = { 3, 4, 5, 6 }  -- 设置菜单中可切换的列数集合：3 / 4 / 5 / 6
local BUYBACK_ROWS     = 6   -- 回购页行数（暴雪原生 6 行 × 2 列 = 12 件）
local BUYBACK_ROW_GAP  = 15  -- 回购页行间距（暴雪原生值）
local BUYBACK_X_BY_COLUMNS = {   -- 回购按钮 X 偏移（可调参数，键 = 列数）
	[3] = 90,   -- 3 列
	[4] = 190,  -- 4 列
	[5] = 290,  -- 5 列
	[6] = 390,  -- 6 列
}
local BUYBACK_X_STEP       = 100 -- 未在上表列出的列数按 90 + (列数-3)×步长 外推（可调）

local RESET_FILTER_ON_OPEN = false

-- ===== 翻页控件位置（◀ 页数 x/x ▶ 一体式） =====
local PAGING_X_OFFSET = -40  -- 页数文字距内容框右缘的水平偏移（负数=向左，0=贴右缘）
local PAGING_Y_OFFSET = 90   -- 翻页组距窗体底部的垂直距离（像素，越小越靠下）

-- ===== 操作按钮 =====
local ACTION_BTN_START_X = 8    -- 第一个按钮距 MerchantFrame 左边距
local ACTION_BTN_WIDTH   = 32   -- 每个按钮的占位宽度（按钮实际尺寸若不同，调这里即可改变按钮间距）
local ACTION_BTN_GAP     = 4    -- 按钮之间的水平间距
local ACTION_BTN_BOTTOM_Y = 33  -- 按钮距 MerchantFrame 底部的垂直偏移（正值=向上，即按钮底边距底部 28px）
-- ==========================================================================

local MAX_SLOTS        = MAX_COLUMNS * MAX_ROWS   -- 最多需要创建 42 个物品槽（6 列 × 7 行）

------------------------------- 仅显示筛选常量 ---------------------------------
local FILTER_ALL        = 0          -- 全部（与暴雪 LE_LOOT_FILTER_ALL 一致）
local FILTER_PETS       = 101        -- 宠物
local FILTER_MOUNTS     = 102        -- 坐骑
local FILTER_TOYS       = 103        -- 玩具
local FILTER_TRANSMOG   = 104        -- 外观（物品外观 + 外观套装/家具/军械库 合并为一类）
local FILTER_RECIPES    = 105        -- 配方
local FILTER_ILLUSIONS  = 107        -- 幻象
local FILTER_HOUSING    = 108        -- 住宅装饰

-- 设置菜单里"仅显示"分类的显示顺序
local FILTER_ORDER = {
	FILTER_PETS,
	FILTER_MOUNTS,
	FILTER_TOYS,
	FILTER_TRANSMOG,
	FILTER_ILLUSIONS,
	FILTER_RECIPES,
	FILTER_HOUSING,
}

local FILTER_NAMES = {
	["zhCN"] = {
		[FILTER_ALL]       = "全部",
		[FILTER_PETS]      = "宠物",
		[FILTER_MOUNTS]    = "坐骑",
		[FILTER_TOYS]      = "玩具",
		[FILTER_TRANSMOG]  = "外观",
		[FILTER_ILLUSIONS] = "幻象",
		[FILTER_RECIPES]   = "配方",
		[FILTER_HOUSING]   = "住宅装饰",
	},
	["zhTW"] = {
		[FILTER_ALL]       = "全部",
		[FILTER_PETS]      = "寵物",
		[FILTER_MOUNTS]    = "坐騎",
		[FILTER_TOYS]      = "玩具",
		[FILTER_TRANSMOG]  = "外觀",
		[FILTER_ILLUSIONS] = "幻象",
		[FILTER_RECIPES]   = "配方",
		[FILTER_HOUSING]   = "住宅裝飾",
	},
}
local FILTER_NAMES_LOCALE = FILTER_NAMES[GetLocale()] or FILTER_NAMES["zhCN"]

local SETTINGS_LOCALE = {
	["zhCN"] = {
		Settings    = "设置",
		Columns     = "列数",
		Rows        = "行数",
		OnlyShow    = "仅显示",
		HideCollected = "隐藏已收集",
		HideCollectedNone = "全不选",
		ColumnsFmt  = "%d 列",
		RowsFmt     = "%d 行",
	},
	["zhTW"] = {
		Settings    = "設定",
		Columns     = "列數",
		Rows        = "行數",
		OnlyShow    = "僅顯示",
		HideCollected = "隱藏已收集",
		HideCollectedNone = "全不選",
		ColumnsFmt  = "%d 列",
		RowsFmt     = "%d 行",
	},
}
local SETTINGS_STRINGS = SETTINGS_LOCALE[GetLocale()] or SETTINGS_LOCALE["zhCN"]

local function GetFilterName(value)
	return FILTER_NAMES_LOCALE[value] or FILTER_NAMES_LOCALE[FILTER_ALL]
end

------------------------------- 运行时状态 -----------------------------------
local geom = {
	itemWidth   = 153,   -- MerchantItemTemplate 的宽
	itemHeight  = 44,    -- MerchantItemTemplate 的高
	columnGap   = 12,    -- 列间距
	rowGap      = 8,     -- 商人页行间距
	originX     = 11,    -- 物品 1 的 TOPLEFT 相对 MerchantFrame 的 X
	originY     = -69,   -- 物品 1 的 TOPLEFT 相对 MerchantFrame 的 Y
	frameWidth  = 336,   -- MerchantFrame 原生宽度
	frameHeight = 460,   -- MerchantFrame 原生高度（运行时实测）
	borderWidth = 334,   -- MerchantFrameBottomLeftBorder 原生宽度
	rightMargin = 7,     -- 最右一列到窗体右边距
}

local columns     = DEFAULT_COLUMNS
local rows        = DEFAULT_ROWS
local db          = nil
local initialized = false
local filter      = FILTER_ALL   -- 当前"仅显示"分类
local hideCollected = {}         -- 隐藏已收集：key=分类(FILTER_*)，true=隐藏该分类已收集物品（可多选）
local page        = 1            -- 筛选后列表的当前页
local filteredIndices = {}       -- 通过筛选的商人真实索引
local ownSlots    = {}           -- 本插件自建的商人物品槽
local ownPrevButton, ownNextButton, ownPageText = nil, nil, nil
local settingsButton = nil
local UpdateMerchantTab = nil    -- 前向声明，在下方"商人页布局"区赋值
local SetFilter = nil            -- 前向声明，在下方"设置按钮"区赋值
local SetColumns = nil           -- 前向声明，在下方"初始化"区赋值
local SetRows = nil              -- 前向声明，在下方"初始化"区赋值

local refreshFrame = CreateFrame("Frame")
refreshFrame:SetScript("OnEvent", function(self)
	self:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
	if MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab == 1 then
		if UpdateMerchantTab then
			UpdateMerchantTab()
		end
	end
end)

local PREFIX = "|cff69ccf0ExtendVendorLite|r: "

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. tostring(msg))
end

local function ClampColumns(value)
	value = tonumber(value) or DEFAULT_COLUMNS
	value = math.floor(value + 0.5)
	if value < MIN_COLUMNS then value = MIN_COLUMNS end
	if value > MAX_COLUMNS then value = MAX_COLUMNS end
	return value
end

local function ClampRows(value)
	value = tonumber(value) or DEFAULT_ROWS
	value = math.floor(value + 0.5)
	if value < MIN_ROWS then value = MIN_ROWS end
	if value > MAX_ROWS then value = MAX_ROWS end
	return value
end

------------------------------- 基础工具 -------------------------------------
local function GetItemSlot(index)
	return _G["MerchantItem" .. index]
end

local function CreateItemSlots()
	for i = 1, MAX_SLOTS do
		if not GetItemSlot(i) then
			local slot = CreateFrame("Frame", "MerchantItem" .. i, MerchantFrame, "MerchantItemTemplate")
			slot:Hide()
		end
	end
end

local function MeasureNativeLayout()
	local item1 = GetItemSlot(1)
	if not item1 then return end

	local width, height = item1:GetSize()
	if width and width > 0 then geom.itemWidth = width end
	if height and height > 0 then geom.itemHeight = height end

	local point, _, _, x, y = item1:GetPoint(1)
	if point == "TOPLEFT" then
		if x then geom.originX = x end
		if y then geom.originY = y end
	end

	local item2 = GetItemSlot(2)
	if item2 then
		local _, relativeTo, relativePoint, offsetX = item2:GetPoint(1)
		if relativeTo == item1 and relativePoint == "TOPRIGHT" and offsetX then
			geom.columnGap = offsetX
		end
	end

	local item3 = GetItemSlot(3)
	if item3 then
		local _, relativeTo, relativePoint, offsetX, offsetY = item3:GetPoint(1)
		if relativeTo == item1 and relativePoint == "BOTTOMLEFT" and offsetY then
			geom.rowGap = -offsetY
		end
	end

	local frameWidth = MerchantFrame:GetWidth()
	if frameWidth and frameWidth > 0 then
		geom.frameWidth = frameWidth
	end
	local frameHeight = MerchantFrame:GetHeight()
	if frameHeight and frameHeight > 0 then
		geom.frameHeight = frameHeight
	end
	if MerchantFrameBottomLeftBorder then
		geom.borderWidth = MerchantFrameBottomLeftBorder:GetWidth() or geom.borderWidth
	end

	geom.rightMargin = geom.frameWidth
		- (geom.originX + 2 * geom.itemWidth + geom.columnGap)
	if geom.rightMargin < 0 then geom.rightMargin = 0 end
end

local function GetWidthForColumns(cols)
	return geom.originX + cols * geom.itemWidth + (cols - 1) * geom.columnGap + geom.rightMargin
end

local function ApplyFrameWidth(width)
	if math.abs((MerchantFrame:GetWidth() or 0) - width) > 0.01 then
		MerchantFrame:SetWidth(width)
	end

	if MerchantFrameBottomLeftBorder then
		MerchantFrameBottomLeftBorder:SetWidth(width - (geom.frameWidth - geom.borderWidth))
	end
end

local function GetHeightForRows(rowCount)
	return geom.frameHeight + (rowCount - DEFAULT_ROWS) * (geom.itemHeight + geom.rowGap)
end

local function ApplyFrameHeight(height)
	if math.abs((MerchantFrame:GetHeight() or 0) - height) > 0.01 then
		MerchantFrame:SetHeight(height)
	end
end

local function PlaceSlot(slot, column, row, stepX, stepY)
	slot:ClearAllPoints()
	slot:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT",
		geom.originX + (column - 1) * stepX,
		geom.originY - (row - 1) * stepY)
end

------------------------------- 物品槽绘制 -----------------------------
local MAX_MONEY_DISPLAY_WIDTH = 120

local function UpdateAltCurrency(slot, index, canAfford)
	local itemCount = GetMerchantItemCostInfo(index)
	local frameName = slot:GetName() .. "AltCurrencyFrame"
	local usedCurrencies = 0
	local width = 0

	if itemCount > 0 then
		for i = 1, MAX_ITEM_COST do
			local itemTexture, itemValue, itemLink = GetMerchantItemCostItem(index, i)
			if itemTexture then
				usedCurrencies = usedCurrencies + 1
				local button = _G[frameName .. "Item" .. usedCurrencies]
				button.index = index
				button.item = i
				button.itemLink = itemLink
				AltCurrencyFrame_Update(frameName .. "Item" .. usedCurrencies, itemTexture, itemValue, canAfford)
				width = width + button:GetWidth()
				if usedCurrencies > 1 then
					width = width + 4
				end
				button:Show()
			end
		end
		for i = usedCurrencies + 1, MAX_ITEM_COST do
			_G[frameName .. "Item" .. i]:Hide()
		end
	else
		for i = 1, MAX_ITEM_COST do
			_G[frameName .. "Item" .. i]:Hide()
		end
	end
	return width
end

local function UpdateQuality(slot, link)
	local itemButton = slot.ItemButton
	local quality = link and select(3, C_Item.GetItemInfo(link)) or nil
	if quality then
		local colorData = ColorManager.GetColorDataForItemQuality(quality)
		if colorData then
			slot.Name:SetTextColor(colorData.r, colorData.g, colorData.b)
		else
			slot.Name:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
		end
	else
		slot.Name:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
		if not refreshFrame:IsEventRegistered("GET_ITEM_INFO_RECEIVED") then
			refreshFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
		end
	end
	itemButton:SetItemButtonQuality(quality, link, false)
end

local function Tint(slot, numAvailable, isKnownHeirloom, tintRed)
	local itemButton = slot.ItemButton
	if numAvailable == 0 or isKnownHeirloom then
		if tintRed then
			SetItemButtonNameFrameVertexColor(slot, 0.5, 0, 0)
			SetItemButtonSlotVertexColor(slot, 0.5, 0, 0)
			SetItemButtonTextureVertexColor(itemButton, 0.5, 0, 0)
			SetItemButtonNormalTextureVertexColor(itemButton, 0.5, 0, 0)
		else
			SetItemButtonNameFrameVertexColor(slot, 0.5, 0.5, 0.5)
			SetItemButtonSlotVertexColor(slot, 0.5, 0.5, 0.5)
			SetItemButtonTextureVertexColor(itemButton, 0.5, 0.5, 0.5)
			SetItemButtonNormalTextureVertexColor(itemButton, 0.5, 0.5, 0.5)
		end
	elseif tintRed then
		SetItemButtonNameFrameVertexColor(slot, 1.0, 0, 0)
		SetItemButtonSlotVertexColor(slot, 1.0, 0, 0)
		SetItemButtonTextureVertexColor(itemButton, 0.9, 0, 0)
		SetItemButtonNormalTextureVertexColor(itemButton, 0.9, 0, 0)
	else
		SetItemButtonNameFrameVertexColor(slot, 0.5, 0.5, 0.5)
		SetItemButtonSlotVertexColor(slot, 1.0, 1.0, 1.0)
		SetItemButtonTextureVertexColor(itemButton, 1.0, 1.0, 1.0)
		SetItemButtonNormalTextureVertexColor(itemButton, 1.0, 1.0, 1.0)
	end
end

local function DrawEmpty(slot)
	local slotName = slot:GetName()
	local itemButton = slot.ItemButton
	itemButton.price = nil
	itemButton.hasItem = false
	itemButton.name = nil
	itemButton:Hide()
	SetItemButtonNameFrameVertexColor(slot, 0.5, 0.5, 0.5)
	SetItemButtonSlotVertexColor(slot, 0.4, 0.4, 0.4)
	_G[slotName .. "Name"]:SetText("")
	_G[slotName .. "MoneyFrame"]:Hide()
	_G[slotName .. "AltCurrencyFrame"]:Hide()
end

local function DrawSlot(slot, index)
	local info = index and C_MerchantFrame.GetItemInfo(index)
	if not info then
		DrawEmpty(slot)
		return
	end

	local slotName = slot:GetName()
	local itemButton = slot.ItemButton
	local merchantMoney = _G[slotName .. "MoneyFrame"]
	local merchantAltCurrency = _G[slotName .. "AltCurrencyFrame"]

	if info.currencyID then
		info.name, info.texture, info.numAvailable = CurrencyContainerUtil.GetCurrencyContainerInfo(info.currencyID, info.numAvailable, info.name, info.texture, nil)
	end

	local canAfford = CanAffordMerchantItem(index)
	_G[slotName .. "Name"]:SetText(info.name)
	SetItemButtonCount(itemButton, info.stackCount)
	SetItemButtonStock(itemButton, info.numAvailable)
	SetItemButtonTexture(itemButton, info.texture)

	if info.hasExtendedCost and info.price <= 0 then
		itemButton.price = nil
		itemButton.extendedCost = true
		itemButton.name = info.name
		itemButton.link = GetMerchantItemLink(index)
		itemButton.texture = info.texture
		UpdateAltCurrency(slot, index, canAfford)
		merchantAltCurrency:ClearAllPoints()
		merchantAltCurrency:SetPoint("BOTTOMLEFT", slotName .. "NameFrame", "BOTTOMLEFT", 0, 31)
		merchantMoney:Hide()
		merchantAltCurrency:Show()
	elseif info.hasExtendedCost and info.price > 0 then
		itemButton.price = info.price
		itemButton.extendedCost = true
		itemButton.name = info.name
		itemButton.link = GetMerchantItemLink(index)
		itemButton.texture = info.texture
		local altCurrencyWidth = UpdateAltCurrency(slot, index, canAfford)
		MoneyFrame_SetMaxDisplayWidth(merchantMoney, MAX_MONEY_DISPLAY_WIDTH - altCurrencyWidth)
		MoneyFrame_Update(merchantMoney:GetName(), info.price)
		local color
		if canAfford == false then
			color = "gray"
		end
		SetMoneyFrameColor(merchantMoney:GetName(), color)
		merchantAltCurrency:ClearAllPoints()
		merchantAltCurrency:SetPoint("LEFT", merchantMoney:GetName(), "RIGHT", -14, 0)
		merchantAltCurrency:Show()
		merchantMoney:Show()
	else
		itemButton.price = info.price
		itemButton.extendedCost = nil
		itemButton.name = info.name
		itemButton.link = GetMerchantItemLink(index)
		itemButton.texture = info.texture
		MoneyFrame_SetMaxDisplayWidth(merchantMoney, MAX_MONEY_DISPLAY_WIDTH)
		MoneyFrame_Update(merchantMoney:GetName(), info.price)
		local color
		if canAfford == false then
			color = "gray"
		end
		SetMoneyFrameColor(merchantMoney:GetName(), color)
		merchantAltCurrency:Hide()
		merchantMoney:Show()
	end

	if info.isQuestStartItem then
		itemButton.IconQuestTexture:SetTexture(TEXTURE_ITEM_QUEST_BANG)
		itemButton.IconQuestTexture:Show()
	else
		itemButton.IconQuestTexture:Hide()
	end

	UpdateQuality(slot, GetMerchantItemLink(index))

	local merchantItemID = GetMerchantItemID(index)
	local isHeirloom = merchantItemID and C_Heirloom.IsItemHeirloom(merchantItemID)
	local isKnownHeirloom = isHeirloom and C_Heirloom.PlayerHasHeirloom(merchantItemID)

	itemButton.showNonrefundablePrompt = not C_MerchantFrame.IsMerchantItemRefundable(index)

	itemButton.hasItem = true
	itemButton:SetID(index)
	itemButton:Show()

	local tintRed = not info.isPurchasable or (not info.isUsable and not isHeirloom)

	SetItemButtonDesaturated(itemButton, isKnownHeirloom)
	Tint(slot, info.numAvailable, isKnownHeirloom, tintRed)
end

------------------------------- 仅显示分类判断 --------------------------
local function IsPet(itemId)
	if itemId == 22200 or itemId == 22235 then
		return false
	end
	local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
	if classId ~= Enum.ItemClass.Miscellaneous or subclassId ~= Enum.ItemMiscellaneousSubclass.CompanionPet then
		return false
	end
	return C_PetJournal.GetPetInfoByItemID(itemId) ~= nil
end

local function IsMount(itemId)
	if itemId == 37011 then
		return false
	end
	local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
	return classId == Enum.ItemClass.Miscellaneous and subclassId == Enum.ItemMiscellaneousSubclass.Mount
end

local function IsToy(itemId)
	return C_ToyBox.GetToyInfo(itemId) ~= nil
end

local function IsTransmog(itemId)
	return C_TransmogCollection.GetItemInfo(itemId) ~= nil
end

local function IsTransmogSet(itemId)
	return C_Item.GetItemLearnTransmogSet(itemId) ~= nil
end

local function IsIllusion(itemId)
	local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
	return classId == Enum.ItemClass.Consumable and subclassId == Enum.ItemConsumableSubclass.Other
end

local function IsRecipe(itemId)
	local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
	if classId == Enum.ItemClass.Recipe then
		return true
	end
	if classId == Enum.ItemClass.Consumable and subclassId ~= Enum.ItemConsumableSubclass.Other then
		local tooltipInfo = C_TooltipInfo.GetItemByID(itemId)
		if tooltipInfo then
			for _, line in next, tooltipInfo.lines do
				if line.type == Enum.TooltipDataLineType.ItemSpellTriggerLearn then
					return true
				end
			end
		end
	end
	return false
end

local function IsHousing(itemId)
	local classId = select(6, C_Item.GetItemInfoInstant(itemId))
	return classId == Enum.ItemClass.Housing
end

------------------------------- 已收集判断 ----------------------------------
local function IsItemCollected(itemId, itemLink, category)
	if category == FILTER_PETS then
		local speciesID = select(13, C_PetJournal.GetPetInfoByItemID(itemId))
		if speciesID then
			local numCollected = C_PetJournal.GetNumCollectedInfo(speciesID)
			return numCollected ~= nil and numCollected > 0
		end
		return false
	elseif category == FILTER_MOUNTS then
		local mountID = C_MountJournal.GetMountFromItem(itemId)
		if mountID then
			return select(11, C_MountJournal.GetMountInfoByID(mountID))
		end
		return false
	elseif category == FILTER_TOYS then
		return PlayerHasToy and PlayerHasToy(itemId)
	elseif category == FILTER_TRANSMOG then
		return C_TransmogCollection.PlayerHasTransmog(itemId)
	elseif category == FILTER_RECIPES or category == FILTER_ILLUSIONS then
		local tooltipInfo = C_TooltipInfo.GetItemByID(itemId)
		if not tooltipInfo or not tooltipInfo.lines then return false end
		for _, line in next, tooltipInfo.lines do
			if issecretvalue and issecretvalue(line.leftText) then
				return false
			end
			if line.leftText and line.leftText == ITEM_SPELL_KNOWN then
				return true
			end
		end
		return false
	elseif category == FILTER_HOUSING then
		local entryInfo = C_HousingCatalog.GetCatalogEntryInfoByItem(itemId)
		if entryInfo then
			local owned = (entryInfo.totalNumStored or 0) + (entryInfo.totalNumPlaced or 0) + (entryInfo.remainingRedeemable or 0)
			return owned >= 1
		end
		return false
	end
	return false
end

local function ShouldHideCollected(itemId, itemLink)
	for _, cat in ipairs(FILTER_ORDER) do
		if hideCollected[cat] then
			local belongs = false
			if cat == FILTER_PETS then
				belongs = IsPet(itemId)
			elseif cat == FILTER_MOUNTS then
				belongs = IsMount(itemId)
			elseif cat == FILTER_TOYS then
				belongs = IsToy(itemId)
			elseif cat == FILTER_TRANSMOG then
				belongs = IsTransmog(itemId) or IsTransmogSet(itemId)
			elseif cat == FILTER_ILLUSIONS then
				belongs = IsIllusion(itemId)
			elseif cat == FILTER_RECIPES then
				belongs = IsRecipe(itemId)
			elseif cat == FILTER_HOUSING then
				belongs = IsHousing(itemId)
			end
			if belongs and IsItemCollected(itemId, itemLink, cat) then
				return true
			end
		end
	end
	return false
end

local function ValidateItem(value, itemId)
	if value == FILTER_PETS then
		return IsPet(itemId)
	elseif value == FILTER_MOUNTS then
		return IsMount(itemId)
	elseif value == FILTER_TOYS then
		return IsToy(itemId)
	elseif value == FILTER_TRANSMOG then
		return IsTransmog(itemId) or IsTransmogSet(itemId)
	elseif value == FILTER_ILLUSIONS then
		return IsIllusion(itemId)
	elseif value == FILTER_RECIPES then
		return IsRecipe(itemId)
	elseif value == FILTER_HOUSING then
		return IsHousing(itemId)
	end
	return true
end

local function ClampFilter(value)
	value = tonumber(value)
	if value then
		if value == FILTER_ALL or value == FILTER_PETS or value == FILTER_MOUNTS
			or value == FILTER_TOYS or value == FILTER_TRANSMOG or value == FILTER_ILLUSIONS
			or value == FILTER_RECIPES or value == FILTER_HOUSING then
			return value
		end
	end
	return FILTER_ALL
end

------------------------------- 筛选列表与分页 --------------------------
local function GetOwnSlot(index)
	local slot = ownSlots[index]
	if slot then return slot end
	slot = CreateFrame("Frame", "ExtendVendorItem" .. index, MerchantFrame, "MerchantItemTemplate")
	slot:Hide()
	slot.ItemButton:SetScript("OnClick", function(self, button)
		if IsModifiedClick() then
			if MerchantItemButton_OnModifiedClick then
				MerchantItemButton_OnModifiedClick(self, button)
			end
		elseif MerchantItemButton_OnClick then
			MerchantItemButton_OnClick(self, button)
		end
	end)
	ownSlots[index] = slot
	return slot
end

local function CreateOwnSlots()
	for i = 1, MAX_SLOTS do
		GetOwnSlot(i)
	end
end

local function HideOwnSlots()
	for i = 1, MAX_SLOTS do
		local slot = ownSlots[i]
		if slot then slot:Hide() end
	end
end

local function BuildFilteredList()
	wipe(filteredIndices)
	local missingData = false
	for i = 1, GetMerchantNumItems() do
		local itemId = GetMerchantItemID(i)
		if not itemId then
			tinsert(filteredIndices, i)
		else
			if ValidateItem(filter, itemId) then
				local showItem = true
				if next(hideCollected) then
					showItem = not ShouldHideCollected(itemId, GetMerchantItemLink(i))
				end
				if showItem then
					tinsert(filteredIndices, i)
				end
			end
			if not C_Item.IsItemDataCachedByID(itemId) then
				C_Item.RequestLoadItemDataByID(itemId)
				missingData = true
			end
		end
	end
	if missingData then
		if not refreshFrame:IsEventRegistered("GET_ITEM_INFO_RECEIVED") then
			refreshFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
		end
	elseif refreshFrame:IsEventRegistered("GET_ITEM_INFO_RECEIVED") then
		refreshFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
	end
end

local function PageCount()
	return math.max(1, math.ceil(#filteredIndices / (columns * rows)))
end

local function ClampPage()
	local maxPage = PageCount()
	if page > maxPage then page = maxPage end
	if page < 1 then page = 1 end
end

local function LayoutOwnSlots(itemsPerPage)
	local stepX = geom.itemWidth + geom.columnGap
	local stepY = geom.itemHeight + geom.rowGap
	for i = 1, MAX_SLOTS do
		local slot = GetOwnSlot(i)
		if i <= itemsPerPage then
			local row    = math.floor((i - 1) / columns) + 1
			local column = (i - 1) % columns + 1
			PlaceSlot(slot, column, row, stepX, stepY)
			slot:Show()
		else
			slot:Hide()
		end
	end
end

local function UpdatePaging()
	if not ownPageText then return end
	local numItems = #filteredIndices
	local itemsPerPage = columns * rows
	local numPages = math.max(1, math.ceil(numItems / itemsPerPage))
	ownPageText:SetFormattedText(MERCHANT_PAGE_NUMBER, page, numPages)
	if numItems > itemsPerPage then
		ownPrevButton:SetEnabled(page > 1)
		ownNextButton:SetEnabled(page < numPages)
		ownPrevButton:Show()
		ownNextButton:Show()
		ownPageText:Show()
	else
		ownPrevButton:Hide()
		ownNextButton:Hide()
		ownPageText:Hide()
	end
end

local function DrawPage()
	local itemsPerPage = columns * rows
	ClampPage()
	local first = (page - 1) * itemsPerPage
	LayoutOwnSlots(itemsPerPage)
	for i = 1, itemsPerPage do
		local slot = GetOwnSlot(i)
		DrawSlot(slot, filteredIndices[first + i])
	end
	UpdatePaging()

	if AlreadyKnown_UpdateCustomSlots then
		AlreadyKnown_UpdateCustomSlots()
	end
	if CanIMogIt_UpdateCustomSlots then
		CanIMogIt_UpdateCustomSlots()
	end
end

local function ChangePage(delta)
	local maxPage = PageCount()
	local newPage = page + delta
	if newPage < 1 or newPage > maxPage then
		return
	end
	page = newPage
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
	DrawPage()
end

local function HideOwnPaging()
	if ownPrevButton then ownPrevButton:Hide() end
	if ownNextButton then ownNextButton:Hide() end
	if ownPageText then ownPageText:Hide() end
end

local function CreatePaging()
	if ownPrevButton then return end

	ownPrevButton = CreateFrame("Button", "ExtendVendorPrevPageButton", MerchantFrame)
	ownNextButton = CreateFrame("Button", "ExtendVendorNextPageButton", MerchantFrame)
	ownPageText = MerchantFrame:CreateFontString("ExtendVendorPageText", "OVERLAY", "GameFontNormalSmall")
	ownPageText:SetTextColor(1, 1, 1)

	local function SetupPageButton(button, dir)
		button:SetSize(24, 24)
		button:SetFrameLevel((MerchantFrame:GetFrameLevel() or 1) + 40)
		button:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. dir .. "Page-Up")
		button:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. dir .. "Page-Down")
		button:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. dir .. "Page-Disabled")
		button:RegisterForClicks("LeftButtonUp")
	end
	SetupPageButton(ownPrevButton, "Prev")
	SetupPageButton(ownNextButton, "Next")

	ownPrevButton:SetScript("OnClick", function() ChangePage(-1) end)
	ownNextButton:SetScript("OnClick", function() ChangePage(1) end)

	ownPageText:ClearAllPoints()
	ownPageText:SetPoint("RIGHT", MerchantFrameInset, "RIGHT", PAGING_X_OFFSET, 0)
	ownPageText:SetPoint("BOTTOM", MerchantFrame, "BOTTOM", 0, PAGING_Y_OFFSET)
	ownPrevButton:ClearAllPoints()
	ownPrevButton:SetPoint("RIGHT", ownPageText, "LEFT", -8, 0)
	ownNextButton:ClearAllPoints()
	ownNextButton:SetPoint("LEFT", ownPageText, "RIGHT", 8, 0)

	MerchantFrame:EnableMouseWheel(true)
	MerchantFrame:HookScript("OnMouseWheel", function(_, delta)
		if MerchantFrame.selectedTab ~= 1 then
			return
		end
		ChangePage(delta > 0 and -1 or 1)
	end)
end

------------------------------- 固定操作按钮位置 -----------------------
local KNOWN_ACTION_BTNS = {
	"MerchantRepairItemButton",   -- 修理一件
	"MerchantRepairAllButton",    -- 修理所有（个人金币）
	"MerchantRepairGuildButton",
	"MerchantGuildRepairButton",
	"GuildRepairButton",
	"MerchantRepairAllGuildButton",
	"MerchantSellAllJunkButton",  -- 出售所有垃圾
}

local function CollectActionButtons()
	local found = {}
	local seen  = {}

	for _, name in ipairs(KNOWN_ACTION_BTNS) do
		local btn = _G[name]
		if btn and btn.GetObjectType and btn:GetObjectType() == "Button" then
			found[#found + 1] = btn
			seen[btn] = true
		end
	end

	for _, child in ipairs({ MerchantFrame:GetChildren() }) do
		if child and not seen[child] and child.GetObjectType and child:GetObjectType() == "Button" then
			local name = child.GetName and child:GetName() or ""
			if name and name ~= "" then
				local lower = name:lower()
				if lower:find("repair") or lower:find("sell") or lower:find("junk") or lower:find("guild") then
					local w, h = child:GetSize()
					if w and h and w >= 20 and w <= 50 and h >= 20 and h <= 50 then
						found[#found + 1] = child
						seen[child] = true
					end
				end
			end
		end
	end

	return found
end

local function FixActionButtons()
	local btns = CollectActionButtons()
	for i, btn in ipairs(btns) do
		btn:ClearAllPoints()
		btn:SetPoint("BOTTOMLEFT", MerchantFrame, "BOTTOMLEFT",
			ACTION_BTN_START_X + (i - 1) * (ACTION_BTN_WIDTH + ACTION_BTN_GAP),
			ACTION_BTN_BOTTOM_Y)
	end
end

local HIDE_EXTRA_CURRENCY_INSET = true
local function FixEmptyCurrencyInset()
	if not HIDE_EXTRA_CURRENCY_INSET then return end
	local leftInset = _G.MerchantExtraCurrencyInset
	local leftBg    = _G.MerchantExtraCurrencyBg
	if leftInset and leftInset:IsShown() then
		leftInset:Hide()
	end
	if leftBg and leftBg:IsShown() then
		leftBg:Hide()
	end
end

------------------------------- 商人页布局 -----------------------------------
local function HideBlizzardMerchantUI()
	for i = 1, MERCHANT_ITEMS_PER_PAGE do
		local slot = GetItemSlot(i)
		if slot then slot:Hide() end
	end
	if MerchantPrevPageButton then MerchantPrevPageButton:Hide() end
	if MerchantNextPageButton then MerchantNextPageButton:Hide() end
	if MerchantPageText then MerchantPageText:Hide() end
end

local function PositionBuyBackItem()
	if not MerchantBuyBackItem then return end
	local anchorSlot = GetOwnSlot((rows - 1) * columns + 2)
	if not anchorSlot then anchorSlot = GetOwnSlot(columns * rows) end
	if anchorSlot then
		local buybackX = BUYBACK_X_BY_COLUMNS[columns]
			or (BUYBACK_X_BY_COLUMNS[3] + (columns - 3) * BUYBACK_X_STEP)
		MerchantBuyBackItem:ClearAllPoints()
		MerchantBuyBackItem:SetPoint("TOPRIGHT", anchorSlot, "BOTTOMRIGHT", buybackX, -53)
	end
end

UpdateMerchantTab = function()
	_G.MERCHANT_ITEMS_PER_PAGE = columns * rows
	ApplyFrameWidth(GetWidthForColumns(columns))
	ApplyFrameHeight(GetHeightForRows(rows))

	HideBlizzardMerchantUI()
	BuildFilteredList()
	DrawPage()
	PositionBuyBackItem()

	FixActionButtons()
	FixEmptyCurrencyInset()

	if settingsButton then settingsButton:Show() end
end

------------------------------- 回购页布局 -----------------------------------
local function LayoutBuybackPage()
	_G.MERCHANT_ITEMS_PER_PAGE = 15

	local stepX = geom.itemWidth + geom.columnGap
	local stepY = geom.itemHeight + BUYBACK_ROW_GAP
	local total = _G.BUYBACK_ITEMS_PER_PAGE or 12

	for i = 1, MAX_SLOTS do
		local slot = GetItemSlot(i)
		if slot then
			if i <= total then
				local columnCount = math.ceil(total / BUYBACK_ROWS)
				local row    = math.floor((i - 1) / columnCount) + 1
				local column = (i - 1) % columnCount + 1
				PlaceSlot(slot, column, row, stepX, stepY)
				slot:Show()
			else
				slot:Hide()
			end
		end
	end

	FixActionButtons()
end

------------------------------- 设置按钮 -------------------------------
local function UpdateSettingsButton()
	if settingsButton then
		settingsButton:OverrideText(SETTINGS_STRINGS.OnlyShow .. "：" .. GetFilterName(filter))
	end
end

local function CreateSettingsButton()
	if settingsButton then return end
	if not MerchantFrame then return end

	local btn = CreateFrame("DropdownButton", "ExtendVendorSettingsButton", MerchantFrame, "WowStyle1DropdownTemplate")
	btn:SetSize(152, 25)
	btn:SetFrameLevel((MerchantFrame:GetFrameLevel() or 1) + 40)
	btn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 60, -32)

	btn:SetupMenu(function(_, root)
		local onlyShowRoot = root:CreateButton(SETTINGS_STRINGS.OnlyShow)
		local allRadio = onlyShowRoot:CreateRadio(GetFilterName(FILTER_ALL), function()
			return filter == FILTER_ALL
		end, function()
			SetFilter(FILTER_ALL)
		end)
		allRadio:SetResponse(MenuResponse.Refresh)
		for _, value in ipairs(FILTER_ORDER) do
			local radio = onlyShowRoot:CreateRadio(GetFilterName(value), function()
				return filter == value
			end, function()
				SetFilter(value)
			end)
			radio:SetResponse(MenuResponse.Refresh)
		end

		root:CreateSpacer()

		local hideCollectedRoot = root:CreateButton(SETTINGS_STRINGS.HideCollected)
		for _, value in ipairs(FILTER_ORDER) do
			local checkbox = hideCollectedRoot:CreateCheckbox(GetFilterName(value), function()
				return hideCollected[value] == true
			end, function()
				SetHideCollected(value, not hideCollected[value])
			end)
			checkbox:SetResponse(MenuResponse.Refresh)
		end
		hideCollectedRoot:CreateSpacer()
		hideCollectedRoot:CreateButton(SETTINGS_STRINGS.HideCollectedNone, function()
			for _, value in ipairs(FILTER_ORDER) do
				hideCollected[value] = nil
			end
			if db then
				db.hideCollected = nil
			end
			page = 1
			if MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab == 1 then
				if UpdateMerchantTab then UpdateMerchantTab() end
			end
			return MenuResponse.Refresh
		end)

		local columnsRoot = root:CreateButton(SETTINGS_STRINGS.Columns)
		for _, value in ipairs(TOGGLE_COLUMNS) do
			local radio = columnsRoot:CreateRadio(string.format(SETTINGS_STRINGS.ColumnsFmt, value), function()
				return columns == value
			end, function()
				SetColumns(value)
			end)
			radio:SetResponse(MenuResponse.Refresh)
		end

		local rowsRoot = root:CreateButton(SETTINGS_STRINGS.Rows)
		for _, value in ipairs(TOGGLE_ROWS) do
			local radio = rowsRoot:CreateRadio(string.format(SETTINGS_STRINGS.RowsFmt, value), function()
				return rows == value
			end, function()
				SetRows(value)
			end)
			radio:SetResponse(MenuResponse.Refresh)
		end
	end)

	btn:SetDefaultText(SETTINGS_STRINGS.Settings)
	settingsButton = btn
	UpdateSettingsButton()
end

SetFilter = function(value)
	value = ClampFilter(value)
	if value == filter then
		UpdateSettingsButton()
		return
	end
	filter = value
	if db then db.filter = filter end

	page = 1
	UpdateSettingsButton()
	if MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab == 1 then
		if UpdateMerchantTab then UpdateMerchantTab() end
	end
end

SetHideCollected = function(category, enabled)
	category = ClampFilter(category)
	if category == FILTER_ALL then
		return
	end
	enabled = enabled and true or false
	if (hideCollected[category] == true) == enabled then
		return
	end
	if enabled then
		hideCollected[category] = true
	else
		hideCollected[category] = nil
	end
	if db then
		db.hideCollected = db.hideCollected or {}
		if enabled then
			db.hideCollected[category] = true
		else
			db.hideCollected[category] = nil
		end
	end

	page = 1
	if MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab == 1 then
		if UpdateMerchantTab then UpdateMerchantTab() end
	end
end

------------------------------- 初始化 ---------------------------------------
local function SetItemsPerPage()
	local wanted = columns * rows
	if _G.MERCHANT_ITEMS_PER_PAGE ~= wanted then
		_G.MERCHANT_ITEMS_PER_PAGE = wanted
		return true
	end
	return false
end

SetColumns = function(value)
	value = ClampColumns(value)
	if value == columns then
		return
	end
	columns = value
	if db then db.columns = columns end

	if MerchantFrame and MerchantFrame:IsShown() then
		SetItemsPerPage()
		MerchantFrame.page = 1
		MerchantFrame_Update()
	end
end

SetRows = function(value)
	value = ClampRows(value)
	if value == rows then
		return
	end
	rows = value
	if db then db.rows = rows end

	if MerchantFrame and MerchantFrame:IsShown() then
		SetItemsPerPage()
		MerchantFrame.page = 1
		MerchantFrame_Update()
	end
end

local function Initialize()
	if initialized then return end
	if not (MerchantFrame and MerchantFrame_UpdateMerchantInfo and MerchantFrame_UpdateBuybackInfo) then
		return
	end

	MeasureNativeLayout()
	CreateItemSlots()
	CreateOwnSlots()
	CreatePaging()

	columns = ClampColumns(db and db.columns)
	rows = ClampRows(db and db.rows)
	filter = ClampFilter(db and db.filter)
	hideCollected = {}
	if db and db.hideCollected then
		for cat, enabled in pairs(db.hideCollected) do
			if enabled and ClampFilter(cat) ~= FILTER_ALL then
				hideCollected[cat] = true
			end
		end
	end
	SetItemsPerPage()
	initialized = true

	CreateSettingsButton()

	hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function()
		if MerchantFrame.selectedTab ~= 1 then return end
		UpdateMerchantTab()
	end)

	hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function()
		ApplyFrameWidth(geom.frameWidth)
		ApplyFrameHeight(geom.frameHeight)
		HideOwnSlots()
		HideOwnPaging()
		if settingsButton then settingsButton:Hide() end
		LayoutBuybackPage()
	end)
end

------------------------------- 事件 -----------------------------------------
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("MERCHANT_SHOW")
eventFrame:RegisterEvent("MERCHANT_CLOSED")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON_NAME then
			Krowi_ExtendedVendorUIDB = Krowi_ExtendedVendorUIDB or {}
			db = Krowi_ExtendedVendorUIDB
			if db.filter == nil then db.filter = FILTER_ALL end
		end
		return
	end

	if event == "PLAYER_LOGIN" then
		Initialize()
		return
	end

	if event == "MERCHANT_SHOW" then
		Initialize()
		page = 1
		if RESET_FILTER_ON_OPEN then
			SetFilter(FILTER_ALL)
		end
		if SetItemsPerPage() and MerchantFrame and MerchantFrame:IsShown() then
			MerchantFrame.page = 1
			MerchantFrame_Update()
		end
		return
	end

	if event == "MERCHANT_CLOSED" then
		refreshFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
		return
	end
end)
