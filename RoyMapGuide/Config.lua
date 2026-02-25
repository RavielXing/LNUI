local addonName, ns = ...
local mainCategory

-- ========================================================================================================================
-- 事件分发器
-- ========================================================================================================================
local eventFrame = CreateFrame("Frame")
local eventHandlers = {}

function ns.RegisterEventHandler(event, handler)
    if not eventHandlers[event] then
        eventHandlers[event] = {}
        eventFrame:RegisterEvent(event)
    end
    table.insert(eventHandlers[event], handler)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    local handlers = eventHandlers[event]
    if handlers then
        for _, handler in ipairs(handlers) do
            handler(...)
        end
    end
end)

-- ========================================================================================================================
-- 选项表
-- ========================================================================================================================
local subCategories = {
    ["地图增强"] = { name = "地图增强" },
}
local order = { "地图增强" }

--------------------------------------------------------------------------------
-- 选项函数
--------------------------------------------------------------------------------
local markerTypeOptions = function()
    local container = Settings.CreateControlTextContainer()
    container:Add("TEXT", "文本标记")
    container:Add("ICON", "图标标记")
    return container:GetData()
end

local textOutlineOptions = function()
    local container = Settings.CreateControlTextContainer()
    container:Add("", "无")
    container:Add("OUTLINE", "细轮廓")
    return container:GetData()
end

local iconGlowOptions = function()
    local container = Settings.CreateControlTextContainer()
    container:Add("", "无")
    container:Add("GLOW", "外发光")
    return container:GetData()
end

-- ========================================================================================================================
-- 数据表
-- ========================================================================================================================
local DB = {
    --------------------------------------------------------------------------------
    -- 地图增强模块
    --------------------------------------------------------------------------------
    -- 全地图NPC标记
    { var = "MapMarkersTitle", label = "全地图NPC标记", default = false, category = "地图增强", type = "SectionHeader" },
    { var = "enableMapMarkers", label = "启用全地图NPC标记", default = true, category = "地图增强", type = "CheckBox" },--lnui
    { var = "globalMarkerSize", label = "全局标记大小", default = 14, category = "地图增强", type = "Slider", min = 8, max = 20, step = 1 },
    { var = "mapMarkerType", label = "标记显示类型", default = "ICON", category = "地图增强", type = "DropDown", options = markerTypeOptions },--lnui
    { var = "mapMarkerTextOutline", label = "文本标记样式", default = "OUTLINE", category = "地图增强", type = "DropDown", options = textOutlineOptions },
    { var = "mapMarkerIconGlow", label = "图标标记样式", default = "GLOW", category = "地图增强", type = "DropDown", options = iconGlowOptions },--lnui
    { var = "mapMarkerTooltips", label = "鼠标提示", default = true, tooltip = "显示标记的额外提示信息", category = "地图增强", type = "CheckBox" },--lnui
    { var = "mapMarkerProfessionFilter", label = "专业过滤", default = true, tooltip = "只显示你学习的专业，钓鱼烹饪考古除外", category = "地图增强", type = "CheckBox" },--lnui
    -- 标记类型
    { var = "MapMarkersTitle", label = "标记类型", default = false, category = "地图增强", type = "SectionHeader" },
    { var = "mapMarkersPortal", label = "传送", default = true, tooltip = "传送/通道", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersInn", label = "旅店", default = true, category = "地图增强", type = "CheckBox" },
    -- 商业
    { var = "mapMarkersAuction", label = "拍卖", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersBank", label = "银行", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersBlackMarket", label = "黑市", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersProfession", label = "专业", default = true, category = "地图增强", type = "CheckBox" },
    -- 服务
    { var = "mapMarkersBarber", label = "理发", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersTransmog", label = "幻化", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersTradingPost", label = "商栈", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersUpgrade", label = "物品升级", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersWorkOrder", label = "订单", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersDelvers", label = "地下堡总部", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersStable", label = "兽栏", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersCollection", label = "藏品", default = true, tooltip = "坐骑/玩具/宠物/家宅装饰", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersVendor", label = "通用商人", default = true, tooltip = "普通商人/公会商人/外观商人/传家宝商人", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersUnique", label = "特殊商人", default = true, tooltip = "墨黑药水/焰火/礼服/要塞图纸/埃匹希斯水晶/黄金挑战/服役勋章/海岛/格里伏塔/社交名媛/冰冻宝珠/变形术/血商/橙装/古怪硬币/盟约升级/青铜锭/血腥硬币/元素涌流/可乐罐", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersSpecial", label = "特殊功能", default = true, tooltip = "马戏团专业任务/传送门训练师/克罗米/经验锁定/动画/场景战役/R币/拆解机/盟约功能/化生台/幻形讲坛", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersQuartermaster", label = "军需官", default = true, tooltip = "声望军需官/盟约军需官", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersPvp", label = "PVP相关", default = true, tooltip = "pvp商人/pvp坐骑/木桩", category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersInstance", label = "副本", default = true, category = "地图增强", type = "CheckBox" },
    { var = "mapMarkersDelve", label = "地下堡", default = true, category = "地图增强", type = "CheckBox" },
    -- 联盟
    { var = "allianceTitle", label = "联盟", default = false, category = "地图增强", type = "SectionHeader" },
    { CheckBoxvar = "showStormwind", Slidervar = "scaleStormwind", CheckBoxLabel = "暴风城", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showIronforge", Slidervar = "scaleIronforge", CheckBoxLabel = "铁炉堡", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showDarnassus", Slidervar = "scaleDarnassus", CheckBoxLabel = "达纳苏斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showExodar", Slidervar = "scaleExodar", CheckBoxLabel = "埃索达", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showGilneas", Slidervar = "scaleGilneas", CheckBoxLabel = "吉尔尼斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showStormshield", Slidervar = "scaleStormshield", CheckBoxLabel = "暴风之盾", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showBoralus", Slidervar = "scaleBoralus", CheckBoxLabel = "伯拉勒斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showBelamath", Slidervar = "scaleBelamath", CheckBoxLabel = "贝拉梅斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    -- 部落
    { var = "hordeTitle", label = "部落", default = false, category = "地图增强", type = "SectionHeader" },
    { CheckBoxvar = "showOrgrimmar", Slidervar = "scaleOrgrimmar", CheckBoxLabel = "奥格瑞玛", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.7, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showThunderBluff", Slidervar = "scaleThunderBluff", CheckBoxLabel = "雷霆崖", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showUndercity", Slidervar = "scaleUndercity", CheckBoxLabel = "幽暗城", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showWarspear", Slidervar = "scaleWarspear", CheckBoxLabel = "战争之矛", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showDazaralor", Slidervar = "scaleDazaralor", CheckBoxLabel = "达萨罗", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    -- 中立城市
    { var = "neutralTitle", label = "中立", default = false, category = "地图增强", type = "SectionHeader" },
    { CheckBoxvar = "showShattrath", Slidervar = "scaleShattrath", CheckBoxLabel = "沙塔斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showDalaranNorthrend", Slidervar = "scaleDalaranNorthrend", CheckBoxLabel = "达拉然（诺森德）", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showDalaranLegion", Slidervar = "scaleDalaranLegion", CheckBoxLabel = "达拉然（破碎群岛）", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showOribos", Slidervar = "scaleOribos", CheckBoxLabel = "奥利波斯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showSanctumofDomination", Slidervar = "scaleSanctumofDomination", CheckBoxLabel = "兵主之座", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showSinfall", Slidervar = "scaleSinfall", CheckBoxLabel = "堕罪堡", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showHeartoftheForest", Slidervar = "scaleHeartoftheForest", CheckBoxLabel = "森林之心", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showElysianHold", Slidervar = "scaleElysianHold", CheckBoxLabel = "极乐堡", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showValdrakken", Slidervar = "scaleValdrakken", CheckBoxLabel = "瓦德拉肯", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showDornogal", Slidervar = "scaleDornogal", CheckBoxLabel = "多恩诺嘉尔", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showCityofThreads", Slidervar = "scaleCityofThreads", CheckBoxLabel = "千丝之城", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showUndermine", Slidervar = "scaleUndermine", CheckBoxLabel = "安德麦", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showTazavesh", Slidervar = "scaleTazavesh", CheckBoxLabel = "塔扎维什", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.8, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    -- 地图区域
    { var = "regionsTitle", label = "区域", default = false, category = "地图增强", type = "SectionHeader" },
    { CheckBoxvar = "showDarkmoonfaire", Slidervar = "scaleDarkmoonfaire", CheckBoxLabel = "暗月马戏团", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 0.7, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showIsleofDorn", Slidervar = "scaleIsleofDorn", CheckBoxLabel = "多恩岛", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showTheRingingDeeps", Slidervar = "scaleTheRingingDeeps", CheckBoxLabel = "喧鸣深窟", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showHallowfall", Slidervar = "scaleHallowfall", CheckBoxLabel = "陨圣峪", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showAzjKahet", Slidervar = "scaleAzjKahet", CheckBoxLabel = "艾基-卡赫特", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
    { CheckBoxvar = "showKAresh", Slidervar = "scaleKAresh", CheckBoxLabel = "卡雷什", SliderLabel = "", CheckBoxDefault = true, SliderDefault = 1.2, category = "地图增强", type = "CheckBoxSlider", min = 0.5, max = 2, step = 0.1 },
}

-- ========================================================================================================================
-- 回调函数
-- ========================================================================================================================
local callbackMap = {
    --------------------------------------------------------------------------------
    -- 地图增强模块回调
    --------------------------------------------------------------------------------
    -- 全地图NPC标记回调
    ["enableMapMarkers"] = function() ns:ToggleMapMarkers() end,
    ["globalMarkerSize"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkerType"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkerTextOutline"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkerIconGlow"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkerTooltips"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkerProfessionFilter"] = function() ns:ToggleMapMarkers() end,
    -- 地图标记开关回调
    ["mapMarkersPortal"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersInn"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersAuction"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersBank"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersBlackMarket"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersProfession"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersBarber"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersTransmog"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersTradingPost"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersUpgrade"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersWorkOrder"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersDelvers"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersStable"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersCollection"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersVendor"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersUnique"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersSpecial"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersQuartermaster"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersPvp"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersInstance"] = function() ns:ToggleMapMarkers() end,
    ["mapMarkersDelve"] = function() ns:ToggleMapMarkers() end,
    -- 联盟
    ["showStormwind"] = function() ns:ToggleMapMarkers() end,
    ["scaleStormwind"] = function() ns:ToggleMapMarkers() end,
    ["showIronforge"] = function() ns:ToggleMapMarkers() end,
    ["scaleIronforge"] = function() ns:ToggleMapMarkers() end,
    ["showDarnassus"] = function() ns:ToggleMapMarkers() end,
    ["scaleDarnassus"] = function() ns:ToggleMapMarkers() end,
    ["showExodar"] = function() ns:ToggleMapMarkers() end,
    ["scaleExodar"] = function() ns:ToggleMapMarkers() end,
    ["showGilneas"] = function() ns:ToggleMapMarkers() end,
    ["scaleGilneas"] = function() ns:ToggleMapMarkers() end,
    ["showStormshield"] = function() ns:ToggleMapMarkers() end,
    ["scaleStormshield"] = function() ns:ToggleMapMarkers() end,
    ["showBoralus"] = function() ns:ToggleMapMarkers() end,
    ["scaleBoralus"] = function() ns:ToggleMapMarkers() end,
    ["showBelamath"] = function() ns:ToggleMapMarkers() end,
    ["scaleBelamath"] = function() ns:ToggleMapMarkers() end,
    -- 部落
    ["showOrgrimmar"] = function() ns:ToggleMapMarkers() end,
    ["scaleOrgrimmar"] = function() ns:ToggleMapMarkers() end,
    ["showThunderBluff"] = function() ns:ToggleMapMarkers() end,
    ["scaleThunderBluff"] = function() ns:ToggleMapMarkers() end,
    ["showUndercity"] = function() ns:ToggleMapMarkers() end,
    ["scaleUndercity"] = function() ns:ToggleMapMarkers() end,
    ["showWarspear"] = function() ns:ToggleMapMarkers() end,
    ["scaleWarspear"] = function() ns:ToggleMapMarkers() end,
    ["showDazaralor"] = function() ns:ToggleMapMarkers() end,
    ["scaleDazaralor"] = function() ns:ToggleMapMarkers() end,
    -- 中立城市
    ["showShattrath"] = function() ns:ToggleMapMarkers() end,
    ["scaleShattrath"] = function() ns:ToggleMapMarkers() end,
    ["showDalaranNorthrend"] = function() ns:ToggleMapMarkers() end,
    ["scaleDalaranNorthrend"] = function() ns:ToggleMapMarkers() end,
    ["showDalaranLegion"] = function() ns:ToggleMapMarkers() end,
    ["scaleDalaranLegion"] = function() ns:ToggleMapMarkers() end,
    ["showOribos"] = function() ns:ToggleMapMarkers() end,
    ["scaleOribos"] = function() ns:ToggleMapMarkers() end,
    ["showSanctumofDomination"] = function() ns:ToggleMapMarkers() end,
    ["scaleSanctumofDomination"] = function() ns:ToggleMapMarkers() end,
    ["showSinfall"] = function() ns:ToggleMapMarkers() end,
    ["scaleSinfall"] = function() ns:ToggleMapMarkers() end,
    ["showHeartoftheForest"] = function() ns:ToggleMapMarkers() end,
    ["scaleHeartoftheForest"] = function() ns:ToggleMapMarkers() end,
    ["showElysianHold"] = function() ns:ToggleMapMarkers() end,
    ["scaleElysianHold"] = function() ns:ToggleMapMarkers() end,
    ["showValdrakken"] = function() ns:ToggleMapMarkers() end,
    ["scaleValdrakken"] = function() ns:ToggleMapMarkers() end,
    ["showDornogal"] = function() ns:ToggleMapMarkers() end,
    ["scaleDornogal"] = function() ns:ToggleMapMarkers() end,
    ["showCityofThreads"] = function() ns:ToggleMapMarkers() end,
    ["scaleCityofThreads"] = function() ns:ToggleMapMarkers() end,
    ["showUndermine"] = function() ns:ToggleMapMarkers() end,
    ["scaleUndermine"] = function() ns:ToggleMapMarkers() end,
    ["showTazavesh"] = function() ns:ToggleMapMarkers() end,
    ["scaleTazavesh"] = function() ns:ToggleMapMarkers() end,
    -- 地图区域
    ["showDarkmoonfaire"] = function() ns:ToggleMapMarkers() end,
    ["scaleDarkmoonfaire"] = function() ns:ToggleMapMarkers() end,
    ["showIsleofDorn"] = function() ns:ToggleMapMarkers() end,
    ["scaleIsleofDorn"] = function() ns:ToggleMapMarkers() end,
    ["showTheRingingDeeps"] = function() ns:ToggleMapMarkers() end,
    ["scaleTheRingingDeeps"] = function() ns:ToggleMapMarkers() end,
    ["showHallowfall"] = function() ns:ToggleMapMarkers() end,
    ["scaleHallowfall"] = function() ns:ToggleMapMarkers() end,
    ["showAzjKahet"] = function() ns:ToggleMapMarkers() end,
    ["scaleAzjKahet"] = function() ns:ToggleMapMarkers() end,
    ["showKAresh"] = function() ns:ToggleMapMarkers() end,
    ["scaleKAresh"] = function() ns:ToggleMapMarkers() end,
}

-- ========================================================================================================================
-- 回调函数分发器
-- ========================================================================================================================
local function OnSettingChanged(setting, value)
    local variable = setting:GetVariable()
    
    -- 直接查找映射
    local callback = callbackMap[variable]
    if callback then
        callback(value)
    end
end

-- ========================================================================================================================
-- 斜杠命令
-- ========================================================================================================================
SLASH_RoyMapGuide1 = "/rmg"
SlashCmdList["RoyMapGuide"] = function()
    if Settings and mainCategory then
        Settings.OpenToCategory(mainCategory:GetID())
    end
end

-- ========================================================================================================================
-- 数据初始化
-- ========================================================================================================================
local function initializeSettings()
    -- 确保数据库存在
    RoyMapGuideDB = RoyMapGuideDB or {}
    
    -- 统一初始化所有配置变量
    for _, entry in ipairs(DB) do
        -- 处理普通变量
        if entry.var and RoyMapGuideDB[entry.var] == nil then
            RoyMapGuideDB[entry.var] = entry.default
        end
        
        -- 处理复合控件的各个部分
        if entry.CheckBoxvar and RoyMapGuideDB[entry.CheckBoxvar] == nil then
            RoyMapGuideDB[entry.CheckBoxvar] = entry.CheckBoxDefault
        end
        
        if entry.Slidervar and RoyMapGuideDB[entry.Slidervar] == nil then
            RoyMapGuideDB[entry.Slidervar] = entry.SliderDefault
        end
        
        if entry.DropDownvar and RoyMapGuideDB[entry.DropDownvar] == nil then
            RoyMapGuideDB[entry.DropDownvar] = entry.DropDownDefault
        end
    end
    
    --------------------------------------------------------------------------------
    -- 创建设置界面
    --------------------------------------------------------------------------------
    local MainSettingFrame = CreateFrame("Frame")
    
    -- 创建标题
    local header = MainSettingFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    header:SetPoint("TOP", 0, -20)
    header:SetText("RoyMapGuide")
    header:SetTextColor(1, 0.8, 0)
    
    local subtitle = MainSettingFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    subtitle:SetPoint("TOP", header, "BOTTOM", 0, -10)
    subtitle:SetText("常用功能合集")
    subtitle:SetTextColor(0.6, 0.8, 1)
    
    -- 注册主设置类别
    mainCategory = Settings.RegisterCanvasLayoutCategory(MainSettingFrame, "RoyMapGuide")
    Settings.RegisterAddOnCategory(mainCategory)
    
    -- 注册子类别
    for k, v in ipairs(order) do
        local category = subCategories[v]
        category.handle, category.layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, category.name)
    end

    --------------------------------------------------------------------------------
    -- 通用创建函数
    --------------------------------------------------------------------------------
    local function createSliderOptions(entry)
        local options = Settings.CreateSliderOptions(entry.min, entry.max, entry.step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            if entry.step and entry.step < 1 then
                return string.format("%.1f", value)
            else
                return string.format("%.0f", value)
            end
        end)
        return options
    end
    
    local function createSetting(category, variable, variableType, label, default, getFunc, setFunc)
        local setting = Settings.RegisterProxySetting(category, variable, variableType, label, default, getFunc, setFunc)
        setting:SetValueChangedCallback(OnSettingChanged)
        return setting
    end
    
    --------------------------------------------------------------------------------
    -- 创建设置项
    --------------------------------------------------------------------------------
    for _, entry in ipairs(DB) do
        local catInfo = subCategories[entry.category]
        if not catInfo then return end
        
        if entry.type == "CheckBox" then
            -- 勾选框
            local setting = createSetting(
                catInfo.handle, entry.var, type(entry.default), 
                entry.label, entry.default, 
                function() return RoyMapGuideDB[entry.var] end,
                function(value) RoyMapGuideDB[entry.var] = value end
            )
            Settings.CreateCheckbox(catInfo.handle, setting, entry.tooltip)
            
        elseif entry.type == "Slider" then
            -- 滑动条
            local setting = createSetting(
                catInfo.handle, entry.var, type(entry.default), 
                entry.label, entry.default,
                function() return RoyMapGuideDB[entry.var] end,
                function(value) RoyMapGuideDB[entry.var] = value end
            )
            local options = createSliderOptions(entry)
            Settings.CreateSlider(catInfo.handle, setting, options, entry.tooltip)
            
        elseif entry.type == "DropDown" then
            -- 下拉菜单
            local setting = createSetting(
                catInfo.handle, entry.var, type(entry.default), 
                entry.label, entry.default,
                function() return RoyMapGuideDB[entry.var] end,
                function(value) RoyMapGuideDB[entry.var] = value end
            )
            Settings.CreateDropdown(catInfo.handle, setting, entry.options, entry.tooltip)
            
        elseif entry.type == "CheckBoxSlider" then
            -- 勾选框+滑动条组合
            local cbSetting = createSetting(
                catInfo.handle, entry.CheckBoxvar, type(entry.CheckBoxDefault),
                entry.CheckBoxLabel, entry.CheckBoxDefault,
                function() return RoyMapGuideDB[entry.CheckBoxvar] end,
                function(value) RoyMapGuideDB[entry.CheckBoxvar] = value end
            )
            
            local sliderSetting = createSetting(
                catInfo.handle, entry.Slidervar, type(entry.SliderDefault),
                entry.SliderLabel, entry.SliderDefault,
                function() return RoyMapGuideDB[entry.Slidervar] end,
                function(value) RoyMapGuideDB[entry.Slidervar] = value end
            )
            
            local options = createSliderOptions(entry)
            local initializer = CreateSettingsCheckboxSliderInitializer(
                cbSetting, entry.CheckBoxLabel, entry.CheckBoxTooltip,
                sliderSetting, options, entry.SliderLabel, entry.SliderTooltip
            )
            catInfo.layout:AddInitializer(initializer)
            
        elseif entry.type == "CheckBoxDropDown" then
            -- 勾选框+下拉菜单组合
            local cbSetting = createSetting(
                catInfo.handle, entry.CheckBoxvar, type(entry.CheckBoxDefault),
                entry.CheckBoxLabel, entry.CheckBoxDefault,
                function() return RoyMapGuideDB[entry.CheckBoxvar] end,
                function(value) RoyMapGuideDB[entry.CheckBoxvar] = value end
            )
            
            local dropdownSetting = createSetting(
                catInfo.handle, entry.DropDownvar, type(entry.DropDownDefault),
                entry.DropDownLabel, entry.DropDownDefault,
                function() return RoyMapGuideDB[entry.DropDownvar] end,
                function(value) RoyMapGuideDB[entry.DropDownvar] = value end
            )
            
            local initializer = CreateSettingsCheckboxDropdownInitializer(
                cbSetting, entry.CheckBoxLabel, entry.CheckBoxTooltip,
                dropdownSetting, entry.options, entry.DropDownLabel, entry.DropDownTooltip
            )
            catInfo.layout:AddInitializer(initializer)
            
        elseif entry.type == "SectionHeader" then
            -- 分组标题
            local initializer = CreateSettingsListSectionHeaderInitializer(entry.label)
            catInfo.layout:AddInitializer(initializer)
        end
    end
end

-- ========================================================================================================================
-- 事件处理
-- ========================================================================================================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, addon)
    if addon == addonName then
        initializeSettings()
    end
end)