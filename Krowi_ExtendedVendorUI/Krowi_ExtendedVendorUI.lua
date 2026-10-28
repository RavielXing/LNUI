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
local MERGE_MONEY_BG   = true  -- 底部「金币+货币」两个背景框合并为一个（设 false 恢复原生）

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
end

------------------------------- 底部货币/金币背景框合并 ---------------------------

local MONEY_GAP  = 20   -- 有货币时，金币数字与货币框右缘的间距（原生约 14，可自行调整）
local MONEY_DOWN = 0.5    -- 有货币时，金币数字相对原位再下移的像素（视觉对齐用，可自行调整）

local mergedBg = {
    active = false,
    hasCurrency = false,
    leftInset = nil,  leftBg = nil,      -- 左侧货币框
    rightInset = nil, rightBg = nil,     -- 右侧金币框
    rightFill = nil,                     -- 右侧框的 .Bg 填充纹理
    moneyFrame = nil,                    -- 金币数字帧（有货币时左移用）
    rightInsetPts = nil,
    rightBgPts = nil,
    rightFillPts = nil,
    moneyPts = nil,
    leftInsetLevel = nil,
    tokenLevels = nil,
}

local mergeRetryFrame = nil
local ScheduleMergeRetry
local UpdateMergedMoneyBackground
local function StopMergeRetry()
    if mergeRetryFrame then
        mergeRetryFrame:Hide()
        mergeRetryFrame = nil
    end
end

local function CapturePoints(region)
    if not region then return nil end
    local pts = {}
    for i = 1, 32 do
        local p1, p2, p3, p4, p5 = region:GetPoint(i)
        if not p1 then break end
        pts[#pts + 1] = { p1, p2, p3, p4, p5 }
    end
    return pts
end

local function RestorePoints(region, pts)
    if not (region and pts) then return end
    region:ClearAllPoints()
    for _, p in ipairs(pts) do
        if p[2] then
            region:SetPoint(p[1], p[2], p[3], p[4] or 0, p[5] or 0)
        else
            region:SetPoint(p[1], p[4] or 0, p[5] or 0)
        end
    end
end

local function GetInsetFill(inset)
    if not inset then return nil end
    local bg = inset.Bg
    if bg and bg:GetObjectType() == "Texture" then return bg end
    for _, r in ipairs({ inset:GetRegions() }) do
        if r:GetObjectType() == "Texture" and r:GetDrawLayer() == "BACKGROUND" then
            return r
        end
    end
    return nil
end

local function DeactivateMergedMoneyBackground()
    StopMergeRetry()
    if not mergedBg.active then return end

    if mergedBg.leftInset then
        if mergedBg.leftInset.Bg then mergedBg.leftInset.Bg:Show() end
        if mergedBg.leftInset.NineSlice then mergedBg.leftInset.NineSlice:Show() end
    end
    if mergedBg.leftBg then mergedBg.leftBg:Show() end

    RestorePoints(mergedBg.rightInset, mergedBg.rightInsetPts)
    RestorePoints(mergedBg.rightBg, mergedBg.rightBgPts)
    RestorePoints(mergedBg.rightFill, mergedBg.rightFillPts)
    RestorePoints(mergedBg.moneyFrame, mergedBg.moneyPts)

    if mergedBg.leftInset and mergedBg.leftInsetLevel then
        mergedBg.leftInset:SetFrameLevel(mergedBg.leftInsetLevel)
    end
    if mergedBg.tokenLevels then
        for name, level in pairs(mergedBg.tokenLevels) do
            local t = _G[name]
            if t then t:SetFrameLevel(level) end
        end
    end

    mergedBg.active = false
end

UpdateMergedMoneyBackground = function()
    if not MERGE_MONEY_BG then
        DeactivateMergedMoneyBackground()
        return
    end

    local rightInset = _G.MerchantMoneyInset
    if not (rightInset and rightInset:IsShown()) then
        DeactivateMergedMoneyBackground()
        return
    end

    local leftInset   = _G.MerchantExtraCurrencyInset
    local hasCurrency = leftInset and leftInset:IsShown()
    local leftBg      = _G.MerchantExtraCurrencyBg
    local rightBg     = _G.MerchantMoneyBg
    local rightFill   = GetInsetFill(rightInset)
    local moneyFrame  = _G.MerchantMoneyFrame
    if not (rightBg and rightFill) then
        DeactivateMergedMoneyBackground()
        return
    end

    local frame = MerchantFrame
    local fT, fB, fR = frame:GetTop(), frame:GetBottom(), frame:GetRight()
    local rT, rB, rL, rR = rightInset:GetTop(), rightInset:GetBottom(), rightInset:GetLeft(), rightInset:GetRight()
    local bT, bB, bL, bRr = rightBg:GetTop(), rightBg:GetBottom(), rightBg:GetLeft(), rightBg:GetRight()
    local fT2, fB2, fL2, fR2 = rightFill:GetTop(), rightFill:GetBottom(), rightFill:GetLeft(), rightFill:GetRight()
    if not (fT and fB and fR and rT and rB and rL and rR and bT and bB and bL and bRr and fT2 and fB2 and fL2 and fR2) then
        ScheduleMergeRetry()
        return
    end
    local mT, lT, lR
    if hasCurrency and moneyFrame and leftInset then
        mT = moneyFrame:GetTop()
        lT, lR = leftInset:GetTop(), leftInset:GetRight()
        if not (mT and lT and lR) then
            ScheduleMergeRetry()
            return
        end
    end

    if not mergedBg.active then
        mergedBg.rightInset  = rightInset
        mergedBg.rightBg     = rightBg
        mergedBg.rightFill   = rightFill
        mergedBg.moneyFrame  = moneyFrame
        mergedBg.leftInset   = leftInset
        mergedBg.leftBg      = leftBg
        mergedBg.rightInsetPts = CapturePoints(rightInset)
        mergedBg.rightBgPts    = CapturePoints(rightBg)
        mergedBg.rightFillPts  = CapturePoints(rightFill)
        mergedBg.moneyPts      = CapturePoints(moneyFrame)
        if leftInset then
            mergedBg.leftInsetLevel = leftInset:GetFrameLevel()
        end
        mergedBg.tokenLevels = {}
        for i = 1, 6 do
            local t = _G["MerchantToken" .. i]
            if t then
                mergedBg.tokenLevels["MerchantToken" .. i] = t:GetFrameLevel()
            end
        end
    end

    if hasCurrency and leftInset then
        if leftInset.Bg then leftInset.Bg:Hide() end
        if leftInset.NineSlice then leftInset.NineSlice:Hide() end
        if leftBg then leftBg:Hide() end
    end

    local rTop    = rT - fT
    local rBottom = rB - fB
    local rRight  = rR - fR
    local bgTop    = rT - bT
    local bgBottom = bB - rB
    local bgLeft   = bL - rL
    local bgRight  = rR - bRr
    local fillTop    = rT - fT2
    local fillBottom = fB2 - rB
    local fillLeft   = fL2 - rL
    local fillRight  = rR - fR2

    rightInset:ClearAllPoints()
    rightInset:SetPoint("TOP",    frame,     "TOP",    0, rTop)
    rightInset:SetPoint("BOTTOM", frame,     "BOTTOM", 0, rBottom)
    if hasCurrency and leftInset then
        rightInset:SetPoint("LEFT", leftInset, "LEFT", 0, 0)   -- 有货币：覆盖货币框
    else
        rightInset:SetPoint("LEFT", frame, "LEFT", 0, 0)       -- 只有金币：覆盖整个底部
    end
    rightInset:SetPoint("RIGHT",  frame,     "RIGHT",  rRight, 0)

    rightBg:ClearAllPoints()
    rightBg:SetPoint("TOP",    rightInset, "TOP",    0, bgTop)
    rightBg:SetPoint("BOTTOM", rightInset, "BOTTOM", 0, bgBottom)
    rightBg:SetPoint("LEFT",   rightInset, "LEFT",   bgLeft, 0)
    rightBg:SetPoint("RIGHT",  rightInset, "RIGHT",  bgRight, 0)
    rightFill:ClearAllPoints()
    rightFill:SetPoint("TOP",    rightInset, "TOP",    0, fillTop)
    rightFill:SetPoint("BOTTOM", rightInset, "BOTTOM", 0, fillBottom)
    rightFill:SetPoint("LEFT",   rightInset, "LEFT",   fillLeft, 0)
    rightFill:SetPoint("RIGHT",  rightInset, "RIGHT",  fillRight, 0)

    if hasCurrency and moneyFrame and leftInset then
        moneyFrame:ClearAllPoints()
        moneyFrame:SetPoint("TOP",  leftInset, "TOP",   0, mT - lT - MONEY_DOWN)
        moneyFrame:SetPoint("LEFT", leftInset, "RIGHT", MONEY_GAP, 0)
    end

    local raiseLevel = rightInset:GetFrameLevel() + 1
    if hasCurrency and leftInset and leftInset:GetFrameLevel() < raiseLevel then
        leftInset:SetFrameLevel(raiseLevel)
    end
    for i = 1, 6 do
        local t = _G["MerchantToken" .. i]
        if t and t:GetFrameLevel() < raiseLevel then
            t:SetFrameLevel(raiseLevel)
        end
    end

    mergedBg.active = true
    mergedBg.hasCurrency = hasCurrency
    StopMergeRetry()
end

ScheduleMergeRetry = function()
    if mergeRetryFrame then return end
    mergeRetryFrame = CreateFrame("Frame")
    local tries = 0
    mergeRetryFrame:SetScript("OnUpdate", function(self, elapsed)
        tries = tries + 1
        if tries > 30 then
            StopMergeRetry()
            return
        end
        UpdateMergedMoneyBackground()
    end)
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
		UpdateMergedMoneyBackground()
	end)

	hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function()
		ApplyFrameWidth(geom.frameWidth)
		LayoutBuybackPage()
		UpdateMergedMoneyBackground()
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

