U1PLUG["QuickAuctionBuyer"] = function()
local WINDOW_WIDTH       = 330
local WINDOW_HEIGHT      = 540
local ICON_SIZE          = 37
local ICON_HGAP          = 14
local ICON_VGAP          = 26
local LABEL_GAP          = 4
local SECTION_HEADER_H   = 22
local SECTION_V_SPACING    = 16
local FRAME_INSET_MARGIN = 12
local CONTENT_MARGIN     = 22
local SCROLLBAR_WIDTH    = 28
local CONTENT_WIDTH = WINDOW_WIDTH - 2 * FRAME_INSET_MARGIN - CONTENT_MARGIN - SCROLLBAR_WIDTH
local COLOR_TEXT_NORMAL    = {1.0, 0.82, 0.0}
local COLOR_TEXT_LIGHT     = {1.0, 1.0, 1.0}
local COLOR_TEXT_DIM       = {0.5, 0.5, 0.5}
local COLOR_COUNT          = {0.1, 1.0, 0.1}

local function FontDownOne(fs)
    if not fs or not fs.GetFont then return end
    local fontFile, size, flags = fs:GetFont()

    if fontFile and size then
        fs:SetFont(fontFile, math.max(8, math.floor(size + 0.5) - 1), flags or "")
    end
end

local DATA = {
    {
        name = "增益",
        bgColor = "CC6600",
        rows = {
            {
                { id = {241320, 241321}, tag = "全能" },
                { id = {241326, 241327}, tag = "爆击" },
                { id = {241322, 241323}, tag = "精通" },
                { id = {241324, 241325}, tag = "急速" },
                { id = {259085}, tag = "符文" },
                { id = {272194, 272195}, tag = "团本" },
            },
            {
                { id = {243735, 243736}, tag = "治疗" },
                { id = {243733, 243734}, tag = "属性" },
                { id = {243737, 243738}, tag = "伤害" },
                { id = {237369, 237367}, tag = "钝器" },
                { id = {237371, 237370}, tag = "利刃" },
                { id = {237373, 237372}, tag = "精细" },
            }
        }
    },
    {
        name = "食物",
        bgColor = "339933",
        rows = {
            {
                { id = 255845, tag = "主属" },
                { id = 255846, tag = "主属" },
                { id = 242272, tag = "副属" },
                { id = 242273, tag = "副属" },
            },
            {
                { id = 242275, tag = "主属" },
                { id = 255848, tag = "副属" },
                { id = 242274, tag = "副属" },
                { id = 242277, tag = "急速" },
                { id = 242286, tag = "急速" },
                { id = 242278, tag = "爆击" },
                { id = 242283, tag = "爆击" },
                { id = 242287, tag = "爆击" },
            },
            {
                { id = 242276, tag = "全能" },
                { id = 242280, tag = "全能" },
                { id = 242284, tag = "全能" },
                { id = 242281, tag = "精通" },
                { id = 242285, tag = "精通" },
                { id = 242299, tag = "加速" },
                { id = 242298, tag = "加速" },
                { id = 242289, tag = "肉柳" },
            }
        }
    },
    {
        name = "药水",
        bgColor = "8E44AD",
        rows = {
            {
                { id = { 241308, 241309 }, tag = "主属" },
                { id = { 241288, 241289 }, tag = "副属" },
                { id = { 271887, 271886 }, tag = "全能" },
                { id = { 271890, 271889 }, tag = "暗伤" },
                { id = { 241296, 241297 }, tag = "伤害" },
                { id = { 241286, 241287 }, tag = "护盾" },
                { id = { 241292, 241293 }, tag = "主属" },
            },
            {
                { id = { 271884, 271883 }, tag = "生命" },
                { id = { 241304, 241305 }, tag = "生命" },
                { id = 241299, tag = "生命" },
                { id = { 241300, 241301 }, tag = "法力" },
                { id = { 241294, 241295 }, tag = "法力" },
                { id = { 241306, 241307 }, tag = "血清" },
                { id = { 241338, 241339 }, tag = "缓落" },
                { id = { 241302, 241303 }, tag = "隐形" },
            }
        }
    },
    {
        name = "钻石",
        bgColor = "2266AA",
        rows = {
            {
                { id = {240968, 240969}, tag = "法力" },
                { id = {240970, 240971}, tag = "护甲" },
                { id = {240966, 240967}, tag = "爆效" },
                { id = {240982, 240983}, tag = "主属" },
            }
        }
    },
    {
        name = "血石",
        bgColor = "CC3333",
        rows = {
            {
                { id = 241142, tag = "决心" },
                { id = 241143, tag = "感知" },
                { id = 241144, tag = "坚韧" },
            }
        }
    },
    {
        name = "高级宝石",
        bgColor = "CC6600",
        rows = {
            {
                { id = {240903,240904}, tag = "爆击" },
                { id = {240907,240908}, tag = "爆精" },
                { id = {240905,240906}, tag = "爆急" },
                { id = {240909,240910}, tag = "爆全" },
                { id = {240895,240896}, tag = "精通" },
                { id = {240897,240898}, tag = "精爆" },
                { id = {240899,240900}, tag = "精急" },
                { id = {240901,240902}, tag = "精全" },
            },
            {
                { id = {240887,240888}, tag = "急速" },
                { id = {240889,240890}, tag = "急爆" },
                { id = {240891,240892}, tag = "急精" },
                { id = {240893,240894}, tag = "急全" },
                { id = {240911,240912}, tag = "全能" },
                { id = {240913,240914}, tag = "全爆" },
                { id = {240917,240918}, tag = "全精" },
                { id = {240915,240916}, tag = "全急" },
            },
        }
    },
    {
        name = "初级宝石",
        bgColor = "339933",
        rows = {
            {
                { id = {240871,240872}, tag = "爆击" },
                { id = {240875,240876}, tag = "爆精" },
                { id = {240873,240874}, tag = "爆急" },
                { id = {240877,240878}, tag = "爆全" },
                { id = {240863,240864}, tag = "精通" },
                { id = {240865,240866}, tag = "精爆" },
                { id = {240867,240868}, tag = "精急" },
                { id = {240869,240870}, tag = "精全" },
            },
            {
                { id = {240855,240856}, tag = "急速" },
                { id = {240857,240858}, tag = "急爆" },
                { id = {240859,240860}, tag = "急精" },
                { id = {240861,240862}, tag = "急全" },
                { id = {240879,240880}, tag = "全能" },
                { id = {240881,240882}, tag = "全爆" },
                { id = {240885,240886}, tag = "全精" },
                { id = {240883,240884}, tag = "全急" },
            },
        }
    },
    {
        name = "附魔 - 武器",
        bgColor = "9933CC",
        rows = {
            {
                { id = {244028, 244029}, tag = "主属" },
                { id = {273072, 273071}, tag = "副属" },
                { id = {243970, 243971}, tag = "爆击" },
                { id = {244030, 244031}, tag = "精通" },
                { id = {243972, 243973}, tag = "急速" },
                { id = {244001, 244000}, tag = "全能" },
                { id = {243998, 243999}, tag = "伤害" },
                { id = {243996, 243997}, tag = "治疗" },
            },
            {
                { id = {243968, 243969}, tag = "流血" },
                { id = {244026, 244027}, tag = "火焰" },
                { id = {257745, 257746}, tag = "鹰眼" },
                { id = {257747, 257748}, tag = "猫眼" },
                { id = {257749, 257750}, tag = "毒弹" },
                { id = {257751, 257752}, tag = "轰弹" },
            }
        }
    },
    {
        name = "附魔 - 头盔",
        bgColor = "9933CC",
        rows = {
            {
                { id = {243980, 243981}, tag = "加速" },
                { id = {243950, 243951}, tag = "吸血" },
                { id = {244006, 244007}, tag = "闪避" },
                { id = {243978, 243979}, tag = "加速" },
                { id = {243948, 243949}, tag = "吸血" },
                { id = {244004, 244005}, tag = "闪避" },
            }
        }
    },
    {
        name = "附魔 - 护肩",
        bgColor = "9933CC",
        rows = {
            {
                { id = {243962, 243963}, tag = "加速" },
                { id = {244020, 244021}, tag = "吸血" },
                { id = {243990, 243991}, tag = "闪避" },
                { id = {243960, 243961}, tag = "加速" },
                { id = {244018, 244019}, tag = "吸血" },
                { id = {243988, 243989}, tag = "闪避" },
            }
        }
    },
    {
        name = "附魔 - 胸甲",
        bgColor = "9933CC",
        rows = {
            {
                { id = {243976, 243977}, tag = "主属" },
                { id = {243974, 243975}, tag = "敏捷" },
                { id = {243946, 243947}, tag = "力量" },
                { id = {244002, 244003}, tag = "智力" },
            }
        }
    },
    {
        name = "附魔 - 腿甲",
        bgColor = "9933CC",
        rows = {
            {
                { id = {244642, 244643}, tag = "护甲" },
                { id = {244640, 244641}, tag = "耐力" },
                { id = {244644, 244645}, tag = "弱效" },
                { id = {240154, 240155}, tag = "法力" },
                { id = {240094, 240095}, tag = "耐力" },
                { id = {240156, 240157}, tag = "弱效" },
            }
        }
    },
    {
        name = "附魔 - 靴子",
        bgColor = "9933CC",
        rows = {
            {
                { id = {244008, 244009}, tag = "加速" },
                { id = {243982, 243983}, tag = "吸血" },
                { id = {243952, 243953}, tag = "闪避" },
            }
        }
    },
    {
        name = "附魔 - 手套",
        bgColor = "9933CC",
        rows = {
            {
                { id = 34330, tag = "耐力" },
            }
        }
    },
    {
        name = "附魔 - 戒指",
        bgColor = "9933CC",
        rows = {
            {
                { id = {243986, 243987}, tag = "爆击" },
                { id = {243958, 243959}, tag = "精通" },
                { id = {244014, 244015}, tag = "急速" },
                { id = {244016, 244017}, tag = "全能" },
                { id = {243956, 243957}, tag = "爆效" },
            },
            {
                { id = {243984, 243985}, tag = "爆击" },
                { id = {243954, 243955}, tag = "精通" },
                { id = {244010, 244011}, tag = "急速" },
                { id = {244012, 244013}, tag = "全能" },
            }
        }
    },
    {
        name = "附魔 - 工具",
        bgColor = "9933CC",
        rows = {
            {
                { id = {244024, 244025}, tag = "奇思" },
                { id = {243966, 243967}, tag = "充裕" },
                { id = {243994, 243995}, tag = "产能" },
                { id = {243964, 243965}, tag = "感知" },
                { id = {244022, 244023}, tag = "熟练" },
                { id = {243992, 243993}, tag = "精细" },
            }
        }
    },
    {
        name = "其他",
        bgColor = "607D8B",
        rows = {
            {
                { id = 244639, tag = "嗜血" },
                { id = {248486, 269586}, tag = "战复" },
                { id = 132514, tag = "修理" },
                { id = 260232, tag = "钥匙"},
                { id = {245799, 245800}, tag = "银月" },
                { id = {245793, 245794}, tag = "奇点"},
                { id = {245795, 245796}, tag = "哈籁" },
                { id = {245797, 245798}, tag = "阿曼" },
            }
        }
    },
    {
        name = "公函 - 武器护甲",
        bgColor = "339933",
        rows = {
            {
                { id = {245789, 245790}, tag = "爆精" },
                { id = {245785, 245786}, tag = "爆急" },
                { id = {245791, 245792}, tag = "爆全" },
                { id = {245783, 245784}, tag = "急精" },
                { id = {245781, 245782}, tag = "急全" },
                { id = {245787, 245788}, tag = "精全" },
            }
        }
    },
    {
        name = "公函 - 专业工具",
        bgColor = "008B8B",
        rows = {
            {
                { id = {245820, 245821}, tag = "加速" },
                { id = {245818, 245819}, tag = "产能" },
                { id = {245814, 245815}, tag = "奇思" },
                { id = {245826, 245827}, tag = "熟练" },
                { id = {245816, 245817}, tag = "充裕" },
                { id = {245824, 245825}, tag = "感知" },
                { id = {245822, 245823}, tag = "精细" },
            }
        }
    },
    {
        name = "美化材料",
        bgColor = "8E44AD",
        rows = {
            {
                { id = {244603, 244604}, tag = "穿山" },
                { id = {244607, 244608}, tag = "孢子" },
                { id = {244674, 244675}, tag = "吞噬" },
                { id = {240166, 240167}, tag = "奥纹" },
                { id = {240164, 240165}, tag = "阳炎" },
                { id = {251489, 251490}, tag = "珠宝" },
            },
            {
                { id = {245871, 245872}, tag = "鲜血" },
                { id = {245875, 245876}, tag = "狩猎" },
                { id = {245877, 245878}, tag = "腐烂" },
                { id = {245873, 245874}, tag = "虚空" },
                { id = {248130}, tag = "清除" },
                { id = {273060, 273059}, tag = "猎人" },
            }
        }
    },
    {
        name = "工程齿轮",
        bgColor = "2266AA",
        rows = {
            {
                { id = {244697, 244698}, tag = "爆击" },
                { id = {244699, 244700}, tag = "急速" },
                { id = {244703, 244704}, tag = "全能" },
                { id = {244701, 244702}, tag = "精通" },
            }
        }
    },
}
local TABS = {
    { name = "消耗品", categories = {"增益", "食物", "药水", "其他"} },
    { name = "宝石", categories = {"钻石", "血石", "高级宝石", "初级宝石"} },
    { name = "附魔", categories = {"附魔 - 武器", "附魔 - 头盔", "附魔 - 护肩", "附魔 - 胸甲", "附魔 - 腿甲", "附魔 - 靴子", "附魔 - 戒指", "附魔 - 工具"} },
    { name = "制造", categories = {"公函 - 武器护甲", "公函 - 专业工具", "美化材料", "工程齿轮"} },
}
local tabData = {}

for _, tabInfo in ipairs(TABS) do
    local sections = {}

    for _, catName in ipairs(tabInfo.categories) do
        for _, d in ipairs(DATA) do
            if d.name == catName then
                table.insert(sections, d)
                break
            end
        end
    end

    tabData[tabInfo.name] = sections
end

local buttonPool = {}
local buttonPoolSize = 0
local MAX_BUTTON_POOL = 50
local createdButtons = 0

local function AcquireButton(parent)

    if buttonPoolSize > 0 then
        local btn = table.remove(buttonPool)
        buttonPoolSize = buttonPoolSize - 1
        btn:SetParent(parent)
        btn:Show()

        return btn
    end

    return nil
end

local function ReleaseButton(btn)

    if buttonPoolSize >= MAX_BUTTON_POOL then
        btn:Hide()
        btn:SetParent(nil)

        return
    end

    btn:Hide()
    btn:SetParent(nil)
    table.insert(buttonPool, btn)
    buttonPoolSize = buttonPoolSize + 1
end

local itemNameCache = {}

local function GetItemCountSafe(itemID)

    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, false, false, false) or 0
    elseif GetItemCount then
        return GetItemCount(itemID) or 0
    end

    return 0
end

local function GetItemInfoSafe(itemID)
    if not (C_Item and C_Item.GetItemInfo) then return nil end
    local itemName, _, itemQuality, itemLevel = C_Item.GetItemInfo(itemID)

    if type(itemName) == "table" then
        local info = itemName

        return info.itemName, info.itemQuality, info.itemLevel
    end

    return itemName, itemQuality, itemLevel
end

local function GetItemNameSafe(itemID)
    local itemName = GetItemInfoSafe(itemID)

    return itemName or ("物品" .. tostring(itemID))
end

local function GetItemIconSafe(itemID)
    if not itemID then return nil end

    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    end

    if GetItemIcon then
        return GetItemIcon(itemID)
    end

    return nil
end

local function GetItemQualitySafe(itemID)

    if C_Item and C_Item.GetItemQualityByID then
        local q = C_Item.GetItemQualityByID(itemID)
        if q ~= nil then return q end
    end

    local _, itemQuality = GetItemInfoSafe(itemID)

    return itemQuality or 0
end

local function GetItemLevelSafe(itemID)
    local _, _, itemLevel = GetItemInfoSafe(itemID)

    return itemLevel or 0
end

local COLOR_TIP_COUNT_HIGH = {0.72, 0.54, 0.18}
local COLOR_TIP_COUNT_LOW  = {0.78, 0.78, 0.82}

local function GetItemSearchName(itemID)
    local cached = itemNameCache[itemID]
    if cached then return cached end
    local name = GetItemInfoSafe(itemID)

    if name and name ~= "" then
        itemNameCache[itemID] = name

        return name
    end

    return nil
end

local function EnsureItemName(itemID, callback)
    if not itemID or not callback then return end
    local name = GetItemSearchName(itemID)

    if name then
        callback(name)

        return
    end

    local done = false

    local function Finish(n)
        if done then return end
        done = true

        if n then
            itemNameCache[itemID] = n
            callback(n)
        end
    end

    if Item and Item.CreateFromItemID then
        local item = Item:CreateFromItemID(itemID)

        if item and item.ContinueOnItemLoad then
            item:ContinueOnItemLoad(function()
                local n = item:GetItemName()
                if n and n ~= "" then Finish(n) end
            end)
        end
    end

    if C_Item and C_Item.RequestLoadItemDataByID then
        C_Item.RequestLoadItemDataByID(itemID)
    end

    C_Timer.After(4, function() Finish() end)
end

local function SearchItem(itemName)
    local ah = AuctionHouseFrame or AuctionFrame
    if not ah or not ah:IsShown() then return false end
    local sb = ah.SearchBar
    if not sb or not sb.SearchBox then return false end
    sb.SearchBox:SetText(itemName)

    if sb.StartSearch then
        pcall(function() sb:StartSearch() end)

        return true
    end

    if sb.SearchButton then
        pcall(function() sb.SearchButton:Click() end)

        return true
    end

    return false
end

local frame = CreateFrame("Frame", "QuickAuctionBuyerFrame", UIParent, "ButtonFrameTemplate")
frame:SetSize(WINDOW_WIDTH, WINDOW_HEIGHT)
frame:SetPoint("CENTER")
frame:SetFrameStrata("LOW")
frame:Hide()
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

if frame.SetTitle then
    frame:SetTitle("购物助手")
elseif frame.TitleText then
    frame.TitleText:SetText("购物助手")
elseif _G[frame:GetName() .. "TitleText"] then
    _G[frame:GetName() .. "TitleText"]:SetText("购物助手")
end

local function ScrubElement(r)
    if not r then return end
    if r.SetAlpha then r:SetAlpha(0) end
    if r.SetTexture then pcall(r.SetTexture, r, nil) end
    if r.Hide then r:Hide() end
end

if ButtonFrameTemplate_HidePortrait then
    ButtonFrameTemplate_HidePortrait(frame)
end

if frame.PortraitContainer then
    frame.PortraitContainer:Hide()

    local function ScrubPortraitSubtree(f)
        if not f then return end

        for i = 1, f:GetNumRegions() do
            ScrubElement(select(i, f:GetRegions()))
        end

        for i = 1, f:GetNumChildren() do
            ScrubPortraitSubtree(select(i, f:GetChildren()))
        end
    end

    ScrubPortraitSubtree(frame.PortraitContainer)
end

for _, name in ipairs({
    "PortraitFrame", "portraitFrame", "PortraitFrameBg", "Portrait", "portrait",
}) do
    ScrubElement(frame[name])
end

for i = 1, frame:GetNumRegions() do
    local region = select(i, frame:GetRegions())
    local rname = region.GetName and region:GetName()

    if rname and rname:lower():find("portrait") then
        ScrubElement(region)
    end
end

local titleText = frame.TitleText
    or (frame.TitleContainer and frame.TitleContainer.TitleText)
    or _G[(frame:GetName() or "") .. "TitleText"]

if titleText then
    titleText:ClearAllPoints()
    titleText:SetPoint("TOP", frame, "TOP", 0, -6)
    FontDownOne(titleText)
end

if frame.Inset then
    frame.Inset:ClearAllPoints()
    frame.Inset:SetPoint("TOPLEFT", frame, "TOPLEFT", FRAME_INSET_MARGIN, -18)
    frame.Inset:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -FRAME_INSET_MARGIN, FRAME_INSET_MARGIN)

    if not frame.Inset.Bg then
        frame.Inset.Bg = frame.Inset:CreateTexture(nil, "BACKGROUND")
        frame.Inset.Bg:SetAllPoints(frame.Inset)
    end

    frame.Inset.Bg:SetTexture("Interface\\AuctionFrame\\AuctionHouseFrameBg")
    frame.Inset.Bg:SetTexCoord(0, 1, 0, 1)
end

local allButtons = {}

local function UpdateButtonState(btn)
    if not btn or not btn.itemIDs then return end
    local total = 0

    for _, itemID in ipairs(btn.itemIDs) do
        total = total + GetItemCountSafe(itemID)
    end

    if total > 0 then
        btn.icon:SetDesaturated(false)
        btn.icon:SetVertexColor(1, 1, 1, 1)
        btn.label:SetText(btn.tag or "")
        btn.label:SetTextColor(unpack(COLOR_TEXT_LIGHT))
        btn.Count:SetText(total)
        btn.Count:SetTextColor(unpack(COLOR_COUNT))
        btn.Count:Show()
    else
        btn.icon:SetDesaturated(false)
        btn.icon:SetVertexColor(0.5, 0.5, 0.5, 0.5)
        btn.label:SetText(btn.tag or "")
        btn.label:SetTextColor(unpack(COLOR_TEXT_DIM))
        btn.Count:Hide()
    end
end

local function RefreshAllButtons()

    for _, btn in ipairs(allButtons) do
        UpdateButtonState(btn)
    end
end

local function CreateIconButton(parent, itemData)
    local btn = AcquireButton(parent)
    local isNew = false

    if not btn then
        isNew = true
        btn = CreateFrame("Button", nil, parent)
        btn:SetSize(ICON_SIZE, ICON_SIZE)
        createdButtons = createdButtons + 1
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 1)
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints()
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        btn.icon = icon

        local function MakeEdge()
            local t = btn:CreateTexture(nil, "BORDER")
            t:SetColorTexture(0, 0, 0, 0.9)

            return t
        end

        local eT, eB, eL, eR = MakeEdge(), MakeEdge(), MakeEdge(), MakeEdge()
        eT:SetPoint("TOPLEFT");     eT:SetPoint("TOPRIGHT");    eT:SetHeight(1)
        eB:SetPoint("BOTTOMLEFT");  eB:SetPoint("BOTTOMRIGHT"); eB:SetHeight(1)
        eL:SetPoint("TOPLEFT");     eL:SetPoint("BOTTOMLEFT");  eL:SetWidth(1)
        eR:SetPoint("TOPRIGHT");    eR:SetPoint("BOTTOMRIGHT"); eR:SetWidth(1)
        btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        local hl = btn:GetHighlightTexture()
        if hl then hl:SetAllPoints() end
        btn:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
        local pushed = btn:GetPushedTexture()
        if pushed then pushed:SetAllPoints() end
        local count = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        count:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 1)
        count:Hide()
        FontDownOne(count)
        btn.Count = count
        local label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("TOP", btn, "BOTTOM", 0, -LABEL_GAP)
        label:SetTextColor(unpack(COLOR_TEXT_LIGHT))
        FontDownOne(label)
        btn.label = label
    end

    local itemIDs

    if type(itemData.id) == "table" then
        itemIDs = itemData.id
    elseif itemData.id then
        itemIDs = {itemData.id}
    else
        itemIDs = {}
    end

    btn.itemIDs = itemIDs
    btn.tag = itemData.tag or ""
    local iconPath = "Interface\\Icons\\INV_Misc_QuestionMark"

    for _, id in ipairs(itemIDs) do
        local p = GetItemIconSafe(id)
        if p then iconPath = p; break end
    end

    btn.icon:SetTexture(iconPath)

    if itemIDs[1] then
        EnsureItemName(itemIDs[1], function() end)
    end

    btn:RegisterForClicks("LeftButtonUp")
    btn:SetScript("OnClick", function()
        local itemIDs = btn.itemIDs

        for _, id in ipairs(itemIDs) do
            local searchName = GetItemSearchName(id)

            if searchName then
                SearchItem(searchName)
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)

                return
            end
        end

        local firstID = itemIDs[1]

        if firstID then
            EnsureItemName(firstID, function(name)

                if name then
                    SearchItem(name)
                    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
                end
            end)
        end
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local firstName = nil

        for _, id in ipairs(self.itemIDs) do
            firstName = GetItemSearchName(id)
            if firstName then break end
        end

        if not firstName and self.itemIDs[1] then
            EnsureItemName(self.itemIDs[1], function() end)
        end

        GameTooltip:SetText(firstName or self.tag, 1, 1, 1)
        GameTooltip:AddLine("点击在拍卖行搜索此物品", 0.7, 0.7, 0.7)

        if #self.itemIDs > 1 then
            local rows = {}

            for _, id in ipairs(self.itemIDs) do
                local count = GetItemCountSafe(id)

                if count > 0 then
                    table.insert(rows, {
                        name    = GetItemNameSafe(id),
                        count   = count,
                        quality = GetItemQualitySafe(id),
                        ilvl    = GetItemLevelSafe(id),
                    })
                end
            end

            if #rows > 0 then
                GameTooltip:AddLine(" ")
                local bestIdx = 1

                if #rows > 1 then
                    for i = 2, #rows do
                        if rows[i].quality > rows[bestIdx].quality then
                            bestIdx = i
                        elseif rows[i].quality == rows[bestIdx].quality
                            and rows[i].ilvl > rows[bestIdx].ilvl then
                            bestIdx = i
                        end
                    end
                end

                for i, r in ipairs(rows) do
                    local cr, cg, cb

                    if #rows == 1 then
                        if r.quality >= 3 then
                            cr, cg, cb = unpack(COLOR_TIP_COUNT_HIGH)
                        else
                            cr, cg, cb = unpack(COLOR_TIP_COUNT_LOW)
                        end
                    else
                        if i == bestIdx then
                            cr, cg, cb = unpack(COLOR_TIP_COUNT_HIGH)
                        else
                            cr, cg, cb = unpack(COLOR_TIP_COUNT_LOW)
                        end
                    end

                    GameTooltip:AddDoubleLine(r.name, tostring(r.count), cr, cg, cb, cr, cg, cb)
                end
            end
        end

        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", GameTooltip_Hide)
    table.insert(allButtons, btn)
    UpdateButtonState(btn)

    return btn
end

local function CreateSectionHeader(parent, text)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(SECTION_HEADER_H)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", f, "LEFT", 0, 0)
    label:SetText(text)
    label:SetTextColor(unpack(COLOR_TEXT_NORMAL))
    FontDownOne(label)
    local line = f:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("LEFT", label, "RIGHT", 8, 0)
    line:SetPoint("RIGHT", f, "RIGHT", 0, 0)
    line:SetColorTexture(0.6, 0.5, 0.3, 0.6)

    return f
end

local function CreateScrollContent(parent)
    local sf = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", parent, "TOPLEFT", CONTENT_MARGIN, -CONTENT_MARGIN)
    sf:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -SCROLLBAR_WIDTH, CONTENT_MARGIN)

    if sf.ScrollBar then
        sf.ScrollBar:ClearAllPoints()
        sf.ScrollBar:SetPoint("TOPLEFT", sf, "TOPRIGHT", 0, -CONTENT_MARGIN)
        sf.ScrollBar:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 0, CONTENT_MARGIN)

        if not sf.ScrollBar.trackBg then
            sf.ScrollBar.trackBg = sf.ScrollBar:CreateTexture(nil, "BACKGROUND")
            sf.ScrollBar.trackBg:SetAllPoints(sf.ScrollBar)
        end

        sf.ScrollBar.trackBg:SetColorTexture(0.14, 0.14, 0.14, 0.7)
    end

    local content = CreateFrame("Frame", nil, sf)
    sf:SetScrollChild(content)
    content:SetSize(CONTENT_WIDTH, 10)

    return sf, content
end

local function BuildCategoryContent(content, sections)
    local rowStartX = 0
    local y = 0
    local numSections = #sections
    local ITEMS_PER_ROW = 5

    for secIdx, section in ipairs(sections) do
        local header = CreateSectionHeader(content, section.name)
        header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        header:SetPoint("RIGHT", content, "RIGHT", 0, 0)
        y = y - SECTION_HEADER_H - SECTION_V_SPACING

        for _, row in ipairs(section.rows) do
            local numButtons = #row
            local numRows = math.ceil(numButtons / ITEMS_PER_ROW)

            for i, item in ipairs(row) do
                local btn = CreateIconButton(content, item)
                local col = (i - 1) % ITEMS_PER_ROW
                local rowNum = math.floor((i - 1) / ITEMS_PER_ROW)
                local x = rowStartX + col * (ICON_SIZE + ICON_HGAP)
                local btnY = y - rowNum * (ICON_SIZE + ICON_VGAP)
                btn:SetPoint("TOPLEFT", content, "TOPLEFT", x, btnY)
            end

            y = y - (numRows * (ICON_SIZE + ICON_VGAP))
        end

        if secIdx < numSections then
            y = y - SECTION_V_SPACING
        end
    end

    content:SetHeight(math.max(10, math.abs(y) + CONTENT_MARGIN))
end

local tabContents = {}
local tabBuilt = {}
local TAB_DEFS = TABS
local insetParent = frame.Inset or frame.inset or frame

local function BuildTab(tabID)
    if tabBuilt[tabID] then return tabContents[tabID] end
    tabBuilt[tabID] = true
    local info = TAB_DEFS[tabID]
    if not info then return nil end
    local container = CreateFrame("Frame", nil, insetParent)
    container:SetAllPoints(insetParent)
    container:Hide()
    local _, content = CreateScrollContent(container)
    BuildCategoryContent(content, tabData[info.name])
    tabContents[tabID] = container

    return container
end

local function ShowTab(tabID)
    PanelTemplates_SetTab(frame, tabID)

    for i = 1, #TAB_DEFS do
        local c = tabContents[i]
        if c and i ~= tabID then c:Hide() end
    end

    local selected = BuildTab(tabID)
    if selected then selected:Show() end
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
end

BuildTab(1)
local prevTab

for i, info in ipairs(TAB_DEFS) do
    local tab = CreateFrame("Button", "QuickAuctionBuyerFrameTab" .. i, frame, "PanelTabButtonTemplate")
    tab:SetID(i)
    tab:SetText(info.name)
    PanelTemplates_TabResize(tab, 24, nil, 64)
    tab:SetScript("OnClick", function(self)
        ShowTab(self:GetID())
    end)

    local tabFs = tab.Text or tab.FontString
    if tabFs then FontDownOne(tabFs) end

    if i == 1 then
        tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 6, 2)
    else
        tab:SetPoint("LEFT", prevTab, "RIGHT", 4, 0)
    end

    prevTab = tab
end

frame.numTabs = #TAB_DEFS
ShowTab(1)
local minimizeIcon = CreateFrame("Button", "QuickAuctionBuyerMinimizeIcon", UIParent)
minimizeIcon:SetSize(40, 40)
minimizeIcon:SetFrameStrata("HIGH")
minimizeIcon:Hide()
local miBg = minimizeIcon:CreateTexture(nil, "BACKGROUND")
miBg:SetAllPoints()
miBg:SetColorTexture(0, 0, 0, 1)
local miIcon = minimizeIcon:CreateTexture(nil, "ARTWORK")
miIcon:SetPoint("TOPLEFT", 1, -1)
miIcon:SetPoint("BOTTOMRIGHT", -1, 1)
miIcon:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
miIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

for _, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
    local t = minimizeIcon:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0, 0, 0, 1)

    if side == "TOP" or side == "BOTTOM" then
        t:SetHeight(1)
        t:SetPoint(side .. "LEFT")
        t:SetPoint(side .. "RIGHT")
    else
        t:SetWidth(1)
        t:SetPoint("TOP" .. side)
        t:SetPoint("BOTTOM" .. side)
    end
end

minimizeIcon:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
local miHL = minimizeIcon:GetHighlightTexture()
if miHL then miHL:SetAllPoints() end
minimizeIcon:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("购物助手", 1, 1, 1)
    GameTooltip:AddLine("点击展开", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)

minimizeIcon:HookScript("OnLeave", GameTooltip_Hide)
local isMinimized = false

local function PositionByAuctionHouse()
    local ah = AuctionHouseFrame or AuctionFrame
    if not ah then return end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", ah, "TOPRIGHT", 0, 0)
    minimizeIcon:ClearAllPoints()
    minimizeIcon:SetPoint("TOPLEFT", ah, "TOPRIGHT", 5, -2)
end

local function ShowMain()
    isMinimized = false
    minimizeIcon:Hide()
    PositionByAuctionHouse()
    frame:Show()
end

local function ShowMinimized()
    isMinimized = true
    frame:Hide()
    PositionByAuctionHouse()
    minimizeIcon:Show()
end

local function HideAll()
    frame:Hide()
    minimizeIcon:Hide()
end

if frame.CloseButton then
    frame.CloseButton:SetScript("OnClick", function()
        ShowMinimized()
        PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
    end)
end

minimizeIcon:SetScript("OnClick", function()
    ShowMain()
    PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
end)

local watcherTimer = nil

local function WatcherTick()
    local ah = AuctionHouseFrame or AuctionFrame

    if ah and ah:IsShown() then
        if not frame:IsShown() and not minimizeIcon:IsShown() then
            if isMinimized then ShowMinimized() else ShowMain() end
        end
    else
        HideAll()
    end
end

local function StartWatcher()
    if watcherTimer then return end
    watcherTimer = C_Timer.NewTicker(2, WatcherTick)
end

local function StopWatcher()

    if watcherTimer then
        watcherTimer:Cancel()
        watcherTimer = nil
    end
end

frame:RegisterEvent("AUCTION_HOUSE_SHOW")
frame:RegisterEvent("AUCTION_HOUSE_CLOSED")
frame:RegisterEvent("BAG_UPDATE")
frame:RegisterEvent("PLAYER_LOGIN")
local bagRefreshTimer = nil

local function ScheduleRefreshButtons()
    if bagRefreshTimer then return end
    bagRefreshTimer = C_Timer.NewTimer(0.3, function()
        bagRefreshTimer = nil

        if frame:IsShown() or minimizeIcon:IsShown() then
            RefreshAllButtons()
        end
    end)
end

frame:SetScript("OnEvent", function(self, event)

    if event == "AUCTION_HOUSE_SHOW" then
        StartWatcher()

        if isMinimized then
            ShowMinimized()
        else
            ShowMain()
        end

        RefreshAllButtons()
    elseif event == "AUCTION_HOUSE_CLOSED" then
        StopWatcher()
        HideAll()
    elseif event == "BAG_UPDATE" then
        if frame:IsShown() or minimizeIcon:IsShown() then
            ScheduleRefreshButtons()
        end
    elseif event == "PLAYER_LOGIN" then
        RefreshAllButtons()
    end
end)
end
