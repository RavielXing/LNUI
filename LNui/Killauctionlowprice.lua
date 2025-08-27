-- Killauctionlowprice拍卖行自动选择正常出售价格，秒杀地精的低价物品插件
-- 动动手指就能赚钱，作者：360工程师，https://nga.178.com/read.php?tid=31418803

local addonName = "Killauctionlowprice"
local KillAuction = CreateFrame("Frame", addonName)

-- 初始化函数
function KillAuction:Init()
    self.limit_rate = 0.001 -- 0.1%
    self.itemID = nil
    self.lowest_item = nil
    self.can_buy_lowest = false
    self.buy_itemID = nil
    
    -- 创建购买按钮
    if not self.buy_button then
        self.buy_button = self:CreateBuyButton("最低价秒一个", 1)
    end
    
    -- 创建购买5个按钮
    if not self.buy_5_button then
        self.buy_5_button = self:CreateBuyButton("最低价秒五个", 5)
    end
    
    -- 注册事件
    self:RegisterEvent("COMMODITY_SEARCH_RESULTS_UPDATED")
    self:RegisterEvent("COMMODITY_PRICE_UPDATED")
    self:RegisterEvent("AUCTION_HOUSE_THROTTLED_SYSTEM_READY")
    self:SetScript("OnEvent", self.OnEvent)
end

-- 事件处理函数
function KillAuction:OnEvent(event, ...)
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
        self:OnSearchResultsUpdated(...)
    elseif event == "COMMODITY_PRICE_UPDATED" then
        self:OnPriceUpdated(...)
    elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
        self:OnThrottleReady()
    end
end

-- 商品搜索结果更新
function KillAuction:OnSearchResultsUpdated(itemID)
    self.itemID = itemID
    if not self:IsSelling() then return end
    
    self.lowest_item = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, 1)
    
    self:UpdateButtonPositions()
    
    local start = self:GetIgnoreStart(itemID)
    if not start or start == 1 then return end
    
    local start_result = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, start)
    if start_result then
        AuctionHouseFrame.CommoditiesSellFrame:GetCommoditiesSellList():SetSelectedEntry(start_result)
    end
end

-- 价格更新
function KillAuction:OnPriceUpdated(updatedUnitPrice, updatedTotalPrice)
    if not self:IsSelling() then return end
    
    self.can_buy_lowest = false
    if self.lowest_item and updatedUnitPrice == self.lowest_item.unitPrice and updatedTotalPrice == self.lowest_item.unitPrice then
        self.can_buy_lowest = true
    end
end

-- 节流系统就绪
function KillAuction:OnThrottleReady()
    if self.buy_itemID then
        self:ConfirmBuy(self.buy_itemID)
        self.buy_itemID = nil
    end
end

-- 检查是否在出售标签页
function KillAuction:IsSelling()
    return AuctionHouseFrame and AuctionHouseFrame.SellTab and 
           AuctionHouseFrame.SellTab.MiddleActive and AuctionHouseFrame.SellTab.MiddleActive:IsShown()
end

-- 获取忽略的起始位置
function KillAuction:GetIgnoreStart(itemID)
    if not itemID then return end
    
    local totalQuantity = 0
    local results = {}
    local numResults = C_AuctionHouse.GetNumCommoditySearchResults(itemID)
    
    for i = 1, numResults do
        local result = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, i)
        if result then
            results[i] = result
            totalQuantity = totalQuantity + result.quantity
        end
    end
    
    local limit = self.limit_rate * totalQuantity
    local count = 0
    
    for i, result in ipairs(results) do
        count = count + result.quantity
        if count >= limit then
            return i
        end
    end
end

-- 确认购买
function KillAuction:ConfirmBuy(itemID, quantity)
    quantity = quantity or 1
    
    if self.can_buy_lowest then
        C_AuctionHouse.ConfirmCommoditiesPurchase(itemID, quantity)
        self:PrintBuyResult(true, quantity)
    else
        self:PrintBuyResult(false)
    end
end

-- 打印购买结果
function KillAuction:PrintBuyResult(success, quantity)
    if not self.lowest_item then return end
    
    local itemName = GetItemInfo(self.lowest_item.itemID)
    local priceString = GetCoinTextureString(self.lowest_item.unitPrice)
    
    if not (itemName and priceString) then return end
    
    if success then
        print(string.format("|cFF00FF00%s购买成功%d件：%s|r", itemName, quantity, priceString))
    else
        print(string.format("|cFFFF0000%s购买失败，价格已变化|r", itemName))
    end
end

-- 购买单个物品
function KillAuction:BuyItems(itemID, quantity)
    if not itemID then return end
    
    for i = 1, quantity do
        C_AuctionHouse.StartCommoditiesPurchase(itemID, 1)
        self.buy_itemID = itemID
    end
end

-- 创建购买按钮
function KillAuction:CreateBuyButton(text, quantity)
    local button = CreateFrame("Button", addonName .. "_Button_" .. quantity, UIParent, "UIPanelButtonTemplate")
    button:SetSize(120, 32)
    button:SetText(text)
    button:SetFrameStrata("TOOLTIP")
    button:SetScript("OnClick", function()
        if self.lowest_item then
            if quantity > 1 and self.lowest_item.quantity < quantity then
                self:PrintNotEnoughItems()
            else
                self:BuyItems(self.lowest_item.itemID, quantity)
            end
        end
    end)
    
    return button
end

-- 打印数量不足信息
function KillAuction:PrintNotEnoughItems()
    if not self.lowest_item then return end
    
    local itemName = GetItemInfo(self.lowest_item.itemID)
    if itemName then
        print(string.format("|cFFFF0000%s数量不足，无法购买五个|r", itemName))
    end
end

-- 更新按钮位置
function KillAuction:UpdateButtonPositions()
    local refreshFrame = AuctionHouseFrame and AuctionHouseFrame.CommoditiesSellList and 
                         AuctionHouseFrame.CommoditiesSellList.RefreshFrame
    
    if not refreshFrame then return end
    
    self.buy_button:SetParent(refreshFrame)
    self.buy_button:SetPoint("RIGHT", refreshFrame, "LEFT")
    self.buy_button:Show()
    
    self.buy_5_button:SetParent(refreshFrame)
    self.buy_5_button:SetPoint("RIGHT", self.buy_button, "LEFT", -10, 0)
    self.buy_5_button:Show()
end

-- 初始化插件
KillAuction:Init()