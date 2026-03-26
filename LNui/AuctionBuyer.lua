U1PLUG["AuctionBuyer"] = function()

-- 衷心感谢，在 独处。 @ NGA 发的基础上进行二创，https://bbs.nga.cn/read.php?tid=46366498
-- ==========================================
-- 布局常量定义
-- ==========================================
local ICON_SIZE = 40                         -- 图标尺寸
local HORIZONTAL_GAP = 4                      -- 图标水平间距
local VERTICAL_GAP = 20                       -- 图标垂直间距（增大以避免文字重叠）
local CATEGORY_SPACING = 4                    -- 类别间距
local TITLE_TO_ICONS = 28                      -- 标题到第一个图标行的距离
local ROW_ICONS = 6                            -- 每行显示6个图标
local TEXT_GAP = -4                             -- 图标下方文字与图标的间距（调整为4）

-- 列宽计算：左边距10 + 6个图标 + 5个间距 + 右边距8
local COLUMN_WIDTH = 10 + ICON_SIZE * ROW_ICONS + HORIZONTAL_GAP * (ROW_ICONS - 1) + 8
local WINDOW_WIDTH = COLUMN_WIDTH + 40          -- 窗口宽度（左右边距各20）

-- ==========================================
-- 主框架创建与基础设置
-- ==========================================
local frame = CreateFrame("Frame", "QuickAuctionBuyerFrame", UIParent, "BackdropTemplate")
frame:SetSize(WINDOW_WIDTH, 580)                -- 初始高度580，后续自适应
frame:SetPoint("CENTER", 0, 0)
frame:SetFrameStrata("LOW")
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 32, edgeSize = 16,
    insets = {left=4, right=4, top=4, bottom=4}
})
frame:SetBackdropColor(0.1, 0.1, 0.1, 0.95)
frame:SetBackdropBorderColor(1, 1, 1, 1)
frame:Hide()

-- ==========================================
-- 最小化图标按钮
-- ==========================================
local minimizeIcon = CreateFrame("Button", nil, UIParent)
minimizeIcon:SetSize(32, 32)
minimizeIcon:SetPoint("TOPLEFT", frame, "TOPRIGHT", 5, 0)
minimizeIcon:SetNormalTexture("Interface\\Icons\\INV_Misc_Note_01")
minimizeIcon:SetPushedTexture("Interface\\Icons\\INV_Misc_Note_01")
minimizeIcon:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
minimizeIcon:Hide()

local isMinimized = false

-- ==========================================
-- 标题与按钮行
-- ==========================================
local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
title:SetPoint("TOP", 0, -6)
title:SetText("购物助手")
title:SetTextColor(1, 0.82, 0, 1)

-- 关闭按钮（最小化）
local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -5, -5)
close:SetScript("OnClick", function()
    frame:Hide()
    minimizeIcon:Show()
    isMinimized = true
end)

minimizeIcon:SetScript("OnClick", function()
    minimizeIcon:Hide()
    frame:Show()
    isMinimized = false
end)

-- ==========================================
-- 三列布局与标签页按钮
-- ==========================================
local columns = {}
local columnTitles = {"消耗品", "装备附魔", "公函与宝石"}
local activeColumn = 1

for i = 1, 3 do
    local col = CreateFrame("Frame", nil, frame)
    col:SetSize(COLUMN_WIDTH, 480)               -- 高度调整为480
    col:SetPoint("TOPLEFT", 10, -50)             -- 顶部偏移从-50改为-38，更贴近标签栏
    col.yOffset = -5
    col:Hide()
    columns[i] = col
end
columns[1]:Show()

-- 创建三个标签页切换按钮（宽度自适应）
local tabButtons = {}
local tabWidth = (WINDOW_WIDTH - 20) / 3 - 4
for i = 1, 3 do
    local btn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    btn:SetSize(tabWidth, 22)
    if i == 1 then
        btn:SetPoint("TOPLEFT", 10, -28)
    else
        btn:SetPoint("LEFT", tabButtons[i-1], "RIGHT", 2, 0)
    end
    btn:SetText(columnTitles[i])
    
    btn:SetScript("OnClick", function()
        for j = 1, 3 do
            columns[j]:Hide()
            tabButtons[j]:SetAlpha(0.6)
        end
        columns[i]:Show()
        btn:SetAlpha(1.0)
        activeColumn = i
    end)
    
    tabButtons[i] = btn
end
tabButtons[1]:SetAlpha(1.0)
for i = 2, 3 do
    tabButtons[i]:SetAlpha(0.6)
end

-- ==========================================
-- 滚动区域设置（每列独立滚动）
-- ==========================================
local scrollFrames = {}
for i = 1, 3 do
    local sf = CreateFrame("ScrollFrame", nil, columns[i], "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", 0, 0)
    
    local content = CreateFrame("Frame", nil, sf)
    sf:SetScrollChild(content)
    content:SetSize(COLUMN_WIDTH, 10)
    
    sf.ScrollBar:Hide()
    sf.ScrollBar:SetAlpha(0)
    
    sf:SetScript("OnMouseWheel", function(self, delta)
        local scrollStep = 30
        local current = self:GetVerticalScroll()
        local maxScroll = self:GetVerticalScrollRange()
        local newScroll = current - (delta * scrollStep)
        if newScroll < 0 then newScroll = 0 end
        if newScroll > maxScroll then newScroll = maxScroll end
        self:SetVerticalScroll(newScroll)
    end)
    
    sf:EnableMouse(true)
    content:EnableMouse(true)
    content:SetScript("OnMouseWheel", function(self, delta)
        sf:GetScript("OnMouseWheel")(sf, delta)
    end)
    
    columns[i].scrollFrame = sf
    columns[i].content = content
    scrollFrames[i] = sf
end

-- ==========================================
-- 拍卖行搜索功能
-- ==========================================
local function SearchItem(itemName)
    local ah = AuctionHouseFrame or AuctionFrame
    if not ah or not ah:IsShown() then
        return
    end
    if ah.SearchBar and ah.SearchBar.SearchBox then
        ah.SearchBar.SearchBox:SetText(itemName)
    else
        return
    end
    if ah.SearchBar and ah.SearchBar.Search then
        pcall(function() ah.SearchBar:Search() end)
    elseif ah.SearchBar and ah.SearchBar.SearchButton then
        pcall(function() ah.SearchBar.SearchButton:Click() end)
    elseif ah.SearchBar and ah.SearchBar.SearchBox then
        local onEnter = ah.SearchBar.SearchBox:GetScript("OnEnter")
        if onEnter then pcall(function() onEnter(ah.SearchBar.SearchBox) end) end
    end
end

-- ==========================================
-- 创建类别标题栏（宽度与按钮区域对齐）
-- ==========================================
local function CreateCategoryBar(parent, title, x, y)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetSize(COLUMN_WIDTH - 10, 24)          -- 宽度为按钮区域宽度
    bar:SetPoint("TOPLEFT", x, y)
    
    -- 背景色：半透明灰色
    local barBg = bar:CreateTexture(nil, "BACKGROUND")
    barBg:SetAllPoints()
    barBg:SetColorTexture(0.5, 0.5, 0.5, 0.5)
    
    -- 标题文字：加粗，白色
    local titleText = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleText:SetPoint("CENTER", bar, "CENTER")
    titleText:SetText(title)
    titleText:SetTextColor(1, 1, 1, 1)
    
    return bar
end

-- ==========================================
-- 存储所有按钮的表
-- ==========================================
local allButtons = {}

-- ==========================================
-- 更新按钮状态函数
-- ==========================================
local function UpdateButtonState(btn)
    if not btn or not btn.itemIDs then return end
    
    local totalCount = 0
    local hasAny = false
    
    for _, itemID in ipairs(btn.itemIDs) do
        local count = 0
        if C_Item and C_Item.GetItemCount then
            count = C_Item.GetItemCount(itemID, false, false, false)
        elseif GetItemCount then
            count = GetItemCount(itemID)
        end
        
        if count > 0 then
            hasAny = true
            totalCount = totalCount + count
        end
    end
    
    if hasAny then
        btn.icon:SetVertexColor(1, 1, 1, 1)
        btn.countText:SetText(totalCount)
        btn.countText:Show()
    else
        btn.icon:SetVertexColor(0.5, 0.5, 0.5, 1)
        btn.countText:Hide()
    end
end

local function RefreshAllButtons()
    for _, btn in ipairs(allButtons) do
        UpdateButtonState(btn)
    end
end

-- ==========================================
-- 创建单个图标按钮（文字间距为4）
-- ==========================================
local function CreateIconButton(parent, btnData, x, y)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(ICON_SIZE, ICON_SIZE)
    btn:SetPoint("TOPLEFT", x, y)
    
    if type(btnData.id) == "table" then
        btn.itemIDs = btnData.id
    elseif btnData.id then
        btn.itemIDs = {btnData.id}
    else
        btn.itemIDs = {}
    end
    
    btn.searchName = btnData.search

    local iconPath = "Interface\\Icons\\INV_Misc_QuestionMark"
    for _, id in ipairs(btn.itemIDs) do
        if id then
            local path = GetItemIcon(id)
            if path then
                iconPath = path
                break
            end
        end
    end

    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    tex:SetTexture(iconPath)
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    btn.icon = tex

    -- 图标下方文字标签，间距 TEXT_GAP = 4
    local label = btn:CreateFontString(nil, "OVERLAY")
    local fontFile, _, fontFlags = GameFontNormal:GetFont()
    label:SetFont(fontFile, 13, fontFlags)
    label:SetPoint("TOP", btn, "BOTTOM", 0, TEXT_GAP)
    label:SetText(btnData.label)
    label:SetTextColor(1, 1, 1, 1)

    -- 右下角数量显示（字号11）
    local countText = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    countText:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
    countText:SetTextColor(1, 1, 0, 1)
    countText:SetFont(fontFile, 11, "OUTLINE")
    countText:Hide()
    btn.countText = countText

    btn:SetScript("OnClick", function() SearchItem(btnData.search) end)
    
    btn:SetScript("OnEnter", function()
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:SetText(btnData.search)

        if #btn.itemIDs > 1 then
            local itemsWithCount = {}
            for _, id in ipairs(btn.itemIDs) do
                local count = 0
                if C_Item and C_Item.GetItemCount then
                    count = C_Item.GetItemCount(id, false, false, false)
                elseif GetItemCount then
                    count = GetItemCount(id)
                end

                if count > 0 then
                    local itemName = C_Item and C_Item.GetItemInfo and select(1, C_Item.GetItemInfo(id)) or ("物品"..id)
                    table.insert(itemsWithCount, {name=itemName, count=count})
                end
            end

            if #itemsWithCount > 0 then
                GameTooltip:AddLine(" ")
                for _, item in ipairs(itemsWithCount) do
                    GameTooltip:AddDoubleLine(item.name, item.count, 0.8, 0.8, 0.8, 1, 1, 0)
                end
            end
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    table.insert(allButtons, btn)
    UpdateButtonState(btn)

    return btn
end

-- ==========================================
-- 添加一个完整类别（标题栏起始X为8）
-- ==========================================
local function AddCategory(columnIdx, title, buttons)
    local col = columns[columnIdx]
    local content = col.content
    local x = 8                                    -- 标题栏起始X与按钮区域对齐
    local y = col.yOffset
    
    -- 创建标题栏
    local cat = CreateCategoryBar(content, title, x, y)
    y = y - TITLE_TO_ICONS
    
    -- 按钮区域起始X与标题栏相同
    local buttonStartX = x
    local row = {}
    for i, btnData in ipairs(buttons) do
        table.insert(row, btnData)
        if #row == ROW_ICONS or i == #buttons then
            for j, b in ipairs(row) do
                local bx = buttonStartX + (j-1) * (ICON_SIZE + HORIZONTAL_GAP)
                CreateIconButton(content, b, bx, y)
            end
            y = y - (ICON_SIZE + VERTICAL_GAP)
            row = {}
        end
    end
    
    y = y - CATEGORY_SPACING
    col.yOffset = y
    
    local height = math.abs(y) + 30
    content:SetHeight(height)
end

-- ==========================================
-- 第一列：消耗与附魔
-- ==========================================
AddCategory(1, "药水", {
    {label="红药", search="银月城生命药水", id={241304, 241305}},
    {label="蓝药", search="光注法力药水", id={241300, 241301}},
    {label="双回", search="复苏血清", id={241306, 241307}},
    {label="护盾", search="圣光之护", id={241286, 241287}},
    {label="隐身", search="虚空遮蔽酊剂", id={241302, 241303}},
    {label="主属性", search="圣光潜力", id={241308, 241309}},
    {label="主狂", search="狂放恣意饮剂", id={241292, 241293}},
    {label="绿字", search="鲁莽药水", id={241288, 241289}},
    {label="单体", search="狂热药水", id={241296, 241297}},
})

AddCategory(1, "合剂", {
    {label="暴击", search="破碎残阳合剂", id={241326, 241327}},
    {label="急速", search="血骑士合剂", id={241324, 241325}},
    {label="全能", search="萨拉斯抗性合剂", id={241320, 241321}},
    {label="精通", search="魔导师合剂", id={241322, 241323}},
})

AddCategory(1, "武器加强", {
    {label="平衡石", search="辉耀平衡石", id={237367, 237369}},
    {label="磨刀石", search="辉耀磨刀石", id={237370, 237371}},
    {label="绿字", search="萨拉斯凤凰之油", id={243734, 243733}},
    {label="治疗", search="黎明之油", id={243735, 243736}},
    {label="奥术", search="私运者的附魔之锋", id={243737, 243738}},
})

AddCategory(1, "食物/符文", {
    {label="主属性", search="异乎寻常的皇家烤肉", id=255847},
    {label="副属性", search="勇士便当", id=242274},
    {label="符文", search="虚触强化符文", id=259085},
    {label="主大餐", search="银月城浮华大餐", id=255845},
    {label="副大餐", search="盛放筵席", id=242273},
})

AddCategory(1, "其他", {
    {label="战复", search="应急灵魂链接", id={248486, 269586}},
    {label="修理", search="自动铁锤", id=132514},
    {label="开锁", search="萨拉斯万能钥匙", id=260232},
    {label="银月", search="合约：银月宫廷", id={245799, 245800}},
    {label="奇点", search="合约：奇点特勤", id={245793, 245794}},
    {label="哈籁提", search="合约：哈籁提", id={245795, 245796}},
    {label="阿曼尼", search="合约：阿曼尼部族", id={245797, 245798}},
})

-- ==========================================
-- 第二列：装备附魔
-- ==========================================
AddCategory(2, "附魔:戒指", {
    {label="暴击", search="附魔戒指 - 自然之怒", id={243986, 243987}},
    {label="急速", search="附魔戒指 - 银月城之捷", id={244014, 244015}},
    {label="精通", search="附魔戒指 - 祖尔金的精通", id={243958, 243959}},
    {label="全能", search="附魔戒指 - 银月城之韧", id={244016, 244017}},
    {label="暴伤", search="附魔戒指 - 鹰眼神视", id={243956, 243957}},
})

AddCategory(2, "附魔:武器", {
    {label="主属性", search="附魔武器 - 朗多雷之锐", id={244028, 244029}},
    {label="暴击", search="附魔武器 - 加亚莱的精准", id={243970, 243971}},
    {label="急速", search="附魔武器 - 狂战士之怒", id={243972, 243973}},
    {label="精通", search="附魔武器 - 奥术精通", id={244030, 244031}},
    {label="全能", search="附魔武器 - 世界之魂的坚韧", id={244000, 244001}},
    {label="护盾", search="附魔武器 - 世界之魂的庇护", id={243998, 243999}},
    {label="治疗", search="附魔武器 - 世界之魂的摇篮", id={243996, 243997}},
    {label="流血", search="附魔武器 - 哈尔拉兹之力", id={243968, 243969}},
    {label="AOE", search="附魔武器 - 辛多雷之焰", id={244026, 244027}},
})

AddCategory(2, "附魔:头盔", {
    {label="吸血", search="附魔头盔 - 强化吸血妖术", id={243950, 243951}},
    {label="闪避", search="附魔头盔 - 强化闪避符文", id={244006, 244007}},
    {label="加速", search="附魔头盔 - 强化加速祝福", id={243980, 243981}},
})

AddCategory(2, "附魔:胸甲", {
    {label="主属性", search="附魔胸甲 - 世界之魂印记", id={243976, 243977}},
    {label="敏捷", search="附魔胸甲 - 护根者印记", id={243974, 243975}},
    {label="力耐", search="附魔胸甲 - 纳洛拉克印记", id={243946, 243947}},
    {label="智法", search="附魔胸甲 - 魔导师印记", id={244002, 244003}},
})

AddCategory(2, "附魔:护肩", {
    {label="吸血", search="附魔护肩 - 银月城治愈", id={244020, 244021}},
    {label="闪避", search="附魔护肩 - 阿梅达希尔之赐", id={243990, 243991}},
    {label="加速", search="附魔护肩 - 埃基尔松的迅捷", id={243962, 243963}},
})

AddCategory(2, "附魔:腿部", {
    {label="力敏耐", search="森林猎手的护甲片", id={244640, 244641}},
    {label="力敏甲", search="血骑士的护甲片", id={244642, 244643}},
    {label="智法", search="奥纹魔线", id={240154, 240155}},
    {label="智耐", search="阳炎丝绸魔线", id={240094, 240133}},
})

AddCategory(2, "附魔:靴子", {
    {label="闪避耐", search="附魔靴子 - 山猫之敏", id={243952, 243953}},
    {label="吸血耐", search="附魔靴子 - 莎拉达希尔之根", id={243982, 243983}},
    {label="加速耐", search="附魔靴子 - 远行者的狩猎", id={244008, 244009}},
})

AddCategory(2, "附魔:工具", {
    {label="产能", search="附魔工具 - 哈籁尼尔产能", id={243994, 243995}},
    {label="感知", search="附魔工具 - 阿曼尼感知", id={243964, 243965}},
})

-- ==========================================
-- 第三列：公函与宝石
-- ==========================================
AddCategory(3, "萨拉斯公函", {
    {label="全 急", search="曙光之萨拉斯公函", id={245781, 245782}},
    {label="急 精", search="灼光之萨拉斯公函", id={245783, 245784}},
    {label="急 暴", search="燎火之萨拉斯公函", id={245785, 245786}},
    {label="暴 精", search="无双之萨拉斯公函", id={245789, 245790}},
    {label="暴 全", search="快刀之萨拉斯公函", id={245791, 245792}},
    {label="全 精", search="谐律之萨拉斯公函", id={245787, 245788}},
})

AddCategory(3, "美化材料", {
    {label="穿山甲", search="圣佑穿山甲护符", id={244603, 244604}},
    {label="孢子", search="原始孢子缚带", id={244607, 244608}},
    {label="吞噬", search="吞噬绑带", id={244674, 244675}},
    {label="鲜血", search="暗月徽记：鲜血", id={245871, 245872}},
    {label="狩猎", search="暗月徽记：狩猎", id={245875, 245876}},
    {label="腐烂", search="暗月徽记：腐烂", id={245877, 245878}},
    {label="虚空", search="暗月徽记：虚空", id={245873, 245874}},
    {label="幸运", search="幸运钥匙串", id=248130},
})

AddCategory(3, "永歌钻石", {
    {label="主属性", search="费解之永歌钻石", id={240982, 240983}},
    {label="暴伤", search="强能之永歌钻石", id={240966, 240967}},
    {label="法力", search="御土之永歌钻石", id={240968, 240969}},
    {label="护甲", search="坚韧之永歌钻石", id={240970, 240971}},
})

AddCategory(3, "急速/全能宝石", {
    {label="全能", search="无瑕万能榄石", id={240893, 240894}},
    {label="精通", search="无瑕精湛榄石", id={240891, 240892}},
    {label="暴击", search="无瑕致命榄石", id={240889, 240890}},
    {label="急速", search="无瑕迅捷青金石", id={240915, 240916}},
    {label="暴击", search="无瑕致命青金石", id={240913, 240914}},
    {label="精通", search="无瑕精湛青金石", id={240917, 240918}},
})

AddCategory(3, "暴击/精通宝石", {
    {label="急速", search="无瑕迅捷榴石", id={240905, 240906}},
    {label="全能", search="无瑕万能榴石", id={240909, 240910}},
    {label="精通", search="无瑕精湛榴石", id={240907, 240908}},
    {label="急速", search="无瑕迅捷紫晶", id={240899, 240900}},
    {label="暴击", search="无瑕致命紫晶", id={240897, 240898}},
    {label="全能", search="无瑕万能紫晶", id={240901, 240902}},
})

AddCategory(3, "工程齿轮", {
    {label="暴击", search="通量齿轮", id={244697, 244698}},
    {label="急速", search="滑油齿轮", id={244699, 244700}},
    {label="全能", search="吻合齿轮", id={244703, 244704}},
    {label="精通", search="完美齿轮", id={244701, 244702}},
})

-- ==========================================
-- 事件监听
-- ==========================================
frame:RegisterEvent("AUCTION_HOUSE_SHOW")
frame:RegisterEvent("AUCTION_HOUSE_CLOSED")
frame:RegisterEvent("BAG_UPDATE")
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "AUCTION_HOUSE_SHOW" then
        local ah = AuctionHouseFrame or AuctionFrame
        if ah then
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", ah, "TOPRIGHT", 5, 0)
            minimizeIcon:ClearAllPoints()
            minimizeIcon:SetPoint("TOPLEFT", ah, "TOPRIGHT", 5, 0)
            
            if isMinimized then
                minimizeIcon:Show()
                self:Hide()
            else
                self:Show()
                minimizeIcon:Hide()
            end
            
            -- 高度完全跟随拍卖行，限制最大高度为屏幕高度的90%
            local ahHeight = ah:GetHeight()
            if ahHeight and ahHeight > 100 then
                local maxHeight = GetScreenHeight() * 0.9
                self:SetHeight(math.min(ahHeight, maxHeight))
            else
                self:SetHeight(580)
            end
            
            RefreshAllButtons()
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        self:Hide()
        minimizeIcon:Hide()
    elseif event == "BAG_UPDATE" then
        RefreshAllButtons()
    elseif event == "PLAYER_LOGIN" then
        RefreshAllButtons()
    end
end)

-- ==========================================
-- 实时更新器
-- ==========================================
local updater = CreateFrame("Frame")
updater:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = (self.elapsed or 0) + elapsed
    if self.elapsed > 1.0 then
        self.elapsed = 0
        local ah = AuctionHouseFrame or AuctionFrame
        if ah and ah:IsShown() then
            if not frame:IsShown() and not minimizeIcon:IsShown() then
                if isMinimized then
                    minimizeIcon:Show()
                else
                    frame:Show()
                end
                frame:ClearAllPoints()
                frame:SetPoint("TOPLEFT", ah, "TOPRIGHT", 5, 0)
                minimizeIcon:ClearAllPoints()
                minimizeIcon:SetPoint("TOPLEFT", ah, "TOPRIGHT", 5, 0)
            end
        else
            if frame:IsShown() then
                frame:Hide()
            end
            if minimizeIcon:IsShown() then
                minimizeIcon:Hide()
            end
        end
    end
end)

end