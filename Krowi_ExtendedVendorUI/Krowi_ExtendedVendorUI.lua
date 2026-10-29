local ADDON_NAME = ...

------------------------------- 可调参数 -------------------------------------
local ROWS             = 5   -- 行数（与暴雪一致，固定 5 行）
local DEFAULT_COLUMNS  = 3   -- 默认列数：3 列 × 5 行 = 15 件/页
local MIN_COLUMNS      = 2   -- 最小列数（数据钳制下限，2 列即暴雪原生）
local MAX_COLUMNS      = 6   -- 最大列数（数据钳制上限，6 列 × 5 行 = 30 件/页）
local TOGGLE_COLUMNS   = { 3, 4 }  -- 商人界面按钮可切换的列数集合：点击在 3 ↔ 4 之间循环
local BUYBACK_ROWS     = 6   -- 回购页行数（暴雪原生 6 行 × 2 列 = 12 件）
local BUYBACK_ROW_GAP  = 15  -- 回购页行间距（暴雪原生值）
local BUYBACK_X_BY_COLUMNS = {   -- 回购按钮 X 偏移（可调参数，键 = 列数）
	[3] = 90,   -- 3 列
	[4] = 190,  -- 4 列
}
local BUYBACK_X_STEP       = 100 -- 未在上表列出的列数按 90 + (列数-3)×步长 外推（可调）

-- ===== LNui 修改区：操作按钮（修理一件/修理所有/公会修理/出售垃圾）固定位置 =====
-- 这些按钮是暴雪原生的，原生布局会根据"哪些按钮可见"动态重排，导致错位。
-- 下面把它们绝对锚定到 MerchantFrame 底部左侧（金币栏上方），水平一字排开。
local ACTION_BTN_START_X = 8    -- 第一个按钮距 MerchantFrame 左边距
local ACTION_BTN_WIDTH   = 32   -- 每个按钮的占位宽度（按钮实际尺寸若不同，调这里即可改变按钮间距）
local ACTION_BTN_GAP     = 4    -- 按钮之间的水平间距
local ACTION_BTN_BOTTOM_Y = 28  -- 按钮距 MerchantFrame 底部的垂直偏移（正值=向上，即按钮底边距底部 28px）
-- ==========================================================================

local MAX_ITEMS        = MAX_COLUMNS * ROWS   -- 最多需要创建 30 个物品槽

------------------------------- 运行时状态 -----------------------------------
local geom = {
	itemWidth   = 153,   -- MerchantItemTemplate 的宽
	itemHeight  = 44,    -- MerchantItemTemplate 的高
	columnGap   = 12,    -- 列间距
	rowGap      = 8,     -- 商人页行间距
	originX     = 11,    -- 物品 1 的 TOPLEFT 相对 MerchantFrame 的 X
	originY     = -69,   -- 物品 1 的 TOPLEFT 相对 MerchantFrame 的 Y
	frameWidth  = 336,   -- MerchantFrame 原生宽度
	borderWidth = 334,   -- MerchantFrameBottomLeftBorder 原生宽度
	nextBtnX    = 310,   -- MerchantNextPageButton 原生 X（相对 BOTTOMLEFT）
	nextBtnY    = 96,    -- MerchantNextPageButton 原生 Y
	rightMargin = 7,     -- 最右一列到窗体右边距
}

local columns     = DEFAULT_COLUMNS
local db          = nil
local initialized = false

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

------------------------------- 基础工具 -------------------------------------

local function GetItemSlot(index)
	return _G["MerchantItem" .. index]
end

local function CreateItemSlots()
	for i = 1, MAX_ITEMS do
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
	if MerchantFrameBottomLeftBorder then
		geom.borderWidth = MerchantFrameBottomLeftBorder:GetWidth() or geom.borderWidth
	end
	if MerchantNextPageButton then
		local _, _, _, offsetX, offsetY = MerchantNextPageButton:GetPoint(1)
		if offsetX then geom.nextBtnX = offsetX end
		if offsetY then geom.nextBtnY = offsetY end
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

	if MerchantNextPageButton then
		MerchantNextPageButton:ClearAllPoints()
		MerchantNextPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOMLEFT",
			width - (geom.frameWidth - geom.nextBtnX), geom.nextBtnY)
	end
end

local function PlaceSlot(slot, column, row, stepX, stepY)
	slot:ClearAllPoints()
	slot:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT",
		geom.originX + (column - 1) * stepX,
		geom.originY - (row - 1) * stepY)
end

------------------------------- LNui：固定操作按钮位置 -----------------------

-- LNui：已知按钮名（按从左到右顺序）。公会修理按钮名随版本可能变化，
-- 下面会自动扫描 MerchantFrame 下所有修理/出售/公会相关小图标按钮兜底。
local KNOWN_ACTION_BTNS = {
	"MerchantRepairItemButton",   -- 修理一件
	"MerchantRepairAllButton",    -- 修理所有（个人金币）
	-- 公会修理按钮名不确定，常见猜测名放这里，扫描到就用：
	"MerchantRepairGuildButton",
	"MerchantGuildRepairButton",
	"GuildRepairButton",
	"MerchantRepairAllGuildButton",
	"MerchantSellAllJunkButton",  -- 出售所有垃圾
}

-- LNui：扫描 MerchantFrame 下所有 Button 子帧，把名字含 Repair/Sell/Junk/Guild
-- 且尺寸在 20~50px 之间的小图标按钮收进来，避免漏掉暴雪新加的公会修理按钮。
local function CollectActionButtons()
	local found = {}
	local seen  = {}

	-- 1) 先按已知名收一遍
	for _, name in ipairs(KNOWN_ACTION_BTNS) do
		local btn = _G[name]
		if btn and btn.GetObjectType and btn:GetObjectType() == "Button" then
			found[#found + 1] = btn
			seen[btn] = true
		end
	end

	-- 2) 再扫描 MerchantFrame 的直接子按钮（暴雪原生按钮都是 MerchantFrame 的子帧）
	for _, child in ipairs({ MerchantFrame:GetChildren() }) do
		if child and not seen[child] and child.GetObjectType and child:GetObjectType() == "Button" then
			local name = child.GetName and child:GetName() or ""
			if name and name ~= "" then
				local lower = name:lower()
				-- 只收名字里含修理/出售/垃圾/公会关键词的小按钮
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

-- 把所有修理/出售/公会修理按钮绝对锚定到左下角，水平一字排开。
-- 不管哪个按钮可见、哪个隐藏，它们都待在自己的固定槽位，不再互相挤压。
local function FixActionButtons()
	local btns = CollectActionButtons()
	for i, btn in ipairs(btns) do
		-- LNui：锚定到 BOTTOMLEFT，距底部 ACTION_BTN_BOTTOM_Y 像素（往上）
		btn:ClearAllPoints()
		btn:SetPoint("BOTTOMLEFT", MerchantFrame, "BOTTOMLEFT",
			ACTION_BTN_START_X + (i - 1) * (ACTION_BTN_WIDTH + ACTION_BTN_GAP),
			ACTION_BTN_BOTTOM_Y)
	end
end

-- LNui：修复 WoW 12.x 普通金币商人底部左边多出一个空货币框的问题。
-- 无条件隐藏 MerchantExtraCurrencyInset（左边货币框）。
-- 如果遇到真正需要代币交易的商人想显示这个框，把 HIDE_EXTRA_CURRENCY_INSET 改成 false。
local HIDE_EXTRA_CURRENCY_INSET = true  -- true=隐藏左边空货币框；false=保持原生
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

local function LayoutMerchantPage()
	local stepX = geom.itemWidth + geom.columnGap
	local stepY = geom.itemHeight + geom.rowGap
	local visible = columns * ROWS

	for i = 1, MAX_ITEMS do
		local slot = GetItemSlot(i)
		if slot then
			if i <= visible then
				local row    = math.floor((i - 1) / columns) + 1
				local column = (i - 1) % columns + 1
				PlaceSlot(slot, column, row, stepX, stepY)
				slot:Show()
			else
				slot:Hide()
			end
		end
	end
	if MerchantBuyBackItem then
		local anchorSlot = GetItemSlot((ROWS - 1) * columns + 2) or GetItemSlot(visible)
		if anchorSlot then
			local buybackX = BUYBACK_X_BY_COLUMNS[columns]
				or (BUYBACK_X_BY_COLUMNS[3] + (columns - 3) * BUYBACK_X_STEP)
			MerchantBuyBackItem:ClearAllPoints()
			MerchantBuyBackItem:SetPoint("TOPRIGHT", anchorSlot, "BOTTOMRIGHT", buybackX, -53)
		end
	end

	-- LNui：商人页每次刷新都重新固定操作按钮，防止暴雪重排
	FixActionButtons()
	-- LNui：普通金币商人隐藏左边多余的空货币框
	FixEmptyCurrencyInset()
end

------------------------------- 回购页布局 -----------------------------------

local function LayoutBuybackPage()
	local stepX = geom.itemWidth + geom.columnGap
	local stepY = geom.itemHeight + BUYBACK_ROW_GAP
	local total = _G.BUYBACK_ITEMS_PER_PAGE or 12

	for i = 1, MAX_ITEMS do
		local slot = GetItemSlot(i)
		if slot then
			if i <= total then
				local columnCount = math.ceil(total / BUYBACK_ROWS)
				local row    = math.floor((i - 1) / columnCount) + 1
				local column = (i - 1) % columnCount + 1
				PlaceSlot(slot, column, row, stepX, stepY)
			else
				slot:Hide()
			end
		end
	end

	-- LNui：回购页同样固定操作按钮
	FixActionButtons()
end

------------------------------- 初始化 ---------------------------------------

local function SetItemsPerPage()
	local wanted = columns * ROWS
	if _G.MERCHANT_ITEMS_PER_PAGE ~= wanted then
		_G.MERCHANT_ITEMS_PER_PAGE = wanted
		return true
	end
	return false
end

local columnsButton = nil
local ColumnsBtnTextFormat = "Columns: %d"
local COLUMNS_BTN_LOCALE = {
	["zhCN"] = "列数: %d",
	["zhTW"] = "列數: %d",
}

local function UpdateColumnsButton()
	if columnsButton then
		columnsButton.text:SetText(string.format(ColumnsBtnTextFormat, columns))
	end
end

local function SetColumns(value)
	value = ClampColumns(value)
	if value == columns then
		UpdateColumnsButton()
		return
	end
	columns = value
	if db then db.columns = columns end

	if MerchantFrame and MerchantFrame:IsShown() then
		if SetItemsPerPage() then
			MerchantFrame.page = 1
			MerchantFrame_Update()
		end
	end
	UpdateColumnsButton()
end

local function ToggleColumns()
	for i, v in ipairs(TOGGLE_COLUMNS) do
		if v == columns then
			SetColumns(TOGGLE_COLUMNS[i % #TOGGLE_COLUMNS + 1])
			return
		end
	end
	SetColumns(DEFAULT_COLUMNS)
end

local function CreateColumnsButton()
	if columnsButton then return end
	if not MerchantFrame then return end

	ColumnsBtnTextFormat = COLUMNS_BTN_LOCALE[GetLocale()] or "Columns: %d"

	local btn = CreateFrame("Button", "ExtendVendorColumnsButton", MerchantFrame)
	btn:SetSize(72, 22)
	btn:SetFrameLevel((MerchantFrame:GetFrameLevel() or 1) + 40)

	btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	btn.text:SetPoint("CENTER")
	btn.text:SetTextColor(1, 0.82, 0)
	btn.text:SetShadowColor(0, 0, 0, 0.85)
	btn.text:SetShadowOffset(1, -1)

	local highlight = btn:CreateTexture(nil, "BACKGROUND")
	highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
	highlight:SetVertexColor(1, 1, 1, 0.12)
	highlight:SetAllPoints()
	btn:SetHighlightTexture(highlight)

	btn:SetScript("OnClick", function()
		ToggleColumns()
	end)
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("商人界面列数", 1, 0.82, 0)
		GameTooltip:AddLine(string.format("点击在 %d 列 / %d 列之间切换", TOGGLE_COLUMNS[1], TOGGLE_COLUMNS[2]), 1, 1, 1)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	-- LNui：列数按钮保持在顶部原位
	btn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 60, -22)

	columnsButton = btn
	UpdateColumnsButton()
end

local function Initialize()
	if initialized then return end
	if not (MerchantFrame and MerchantFrame_UpdateMerchantInfo and MerchantFrame_UpdateBuybackInfo) then
		return
	end

	MeasureNativeLayout()
	CreateItemSlots()

	columns = ClampColumns(db and db.columns)
	SetItemsPerPage()
	initialized = true

	CreateColumnsButton()

	hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function()
		ApplyFrameWidth(GetWidthForColumns(columns))
		LayoutMerchantPage()
	end)

	hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function()
		ApplyFrameWidth(geom.frameWidth)
		LayoutBuybackPage()
	end)
end

------------------------------- 事件 -----------------------------------------
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("MERCHANT_SHOW")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON_NAME then
			Krowi_ExtendedVendorUIDB = Krowi_ExtendedVendorUIDB or {}
			db = Krowi_ExtendedVendorUIDB
		end
		return
	end

	if event == "PLAYER_LOGIN" then
		Initialize()
		return
	end

	if event == "MERCHANT_SHOW" then
		Initialize()
		if SetItemsPerPage() and MerchantFrame and MerchantFrame:IsShown() then
			MerchantFrame.page = 1
			MerchantFrame_Update()
		end
	end
end)
