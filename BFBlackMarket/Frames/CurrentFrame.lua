local BFBM = select(2, ...)
local L = BFBM.L
local AF = _G.AbstractFramework
local LRI = LibStub("LibRealmInfoCN")
local BAG_ITEM_QUALITY_COLORS = BAG_ITEM_QUALITY_COLORS
local BIDS = BIDS
local DressUpLink = DressUpLink
local ChatEdit_ChooseBoxForSend = ChatEdit_ChooseBoxForSend
local IsControlKeyDown = IsControlKeyDown
local IsShiftKeyDown = IsShiftKeyDown
local currentFrame
local serverDropdown, itemList, noDataText, lastUpdateText
local updateRequired, LoadItems, LoadServerDropdown
local selectedServer

local function CreateCurrentFrame()
    currentFrame = AF.CreateFrame(BFBMMainFrame, "BFBMCurrentFrame")
    AF.SetPoint(currentFrame, "TOPLEFT", BFBMMainFrame, 10, -40)
    AF.SetPoint(currentFrame, "BOTTOMRIGHT", BFBMMainFrame, -10, 7)
    currentFrame:SetOnShow(function()

        if updateRequired then
            LoadServerDropdown()
            LoadItems(selectedServer)
        end
    end)

    serverDropdown = AF.CreateDropdown(currentFrame)
    serverDropdown:SetPoint("TOPLEFT")
    serverDropdown:SetPoint("TOPRIGHT")

    if not BFBM_DB.serverSwitchHelpViewed then
        AF.ShowHelpTip({
            widget = serverDropdown.button,
            position = "RIGHT",
            glow = true,
            text = L["Click here to switch servers"],
            callback = function()
                BFBM_DB.serverSwitchHelpViewed = true
            end
        })
    end

    local servers = AF.GetKeys(BFBM_DB.data.servers)
    serverDropdown:SetOnClick(function(v)
        LoadItems(v)
    end)

    itemList = AF.CreateScrollList(currentFrame, nil, 5, 5, 6, 40, 5)
    AF.SetPoint(itemList, "TOPLEFT", serverDropdown, "BOTTOMLEFT", 0, -10)
    AF.SetPoint(itemList, "TOPRIGHT", serverDropdown, "BOTTOMRIGHT", 0, -10)
    noDataText = AF.CreateFontString(itemList, AF.UpperEachWord(L["No data"]), "firebrick", "AF_FONT_TITLE")
    noDataText:SetPoint("CENTER")
    noDataText:Hide()
    local tips = AF.CreateTipsButton(currentFrame)
    tips:SetPoint("BOTTOMRIGHT")
    tips:SetTips(L["Last Update"], L["Only update time when data changes"])
    lastUpdateText = AF.CreateFontString(currentFrame, nil, "gray")
    lastUpdateText:SetPoint("RIGHT", tips, "LEFT")
end

local TIME_LEFT = "AUCTION_TIME_LEFT%d"
local TIME_LEFT_DETAIL = "AUCTION_TIME_LEFT%d_DETAIL"

local function GetTimeLeftColor(timeLeft)

    if timeLeft == 0 then
        return "darkgray"
    elseif timeLeft == 1 then
        return "firebrick"
    elseif timeLeft == 2 then
        return "orange"
    elseif timeLeft == 3 then
        return "sand"
    else
        return "white"
    end
end

local function Pane_OnEnter(self)
    self:SetBackdropColor(AF.GetColorRGB("sheet_highlight"))

    if BFBM_DB.config.requireCtrlForItemTooltips then
        AF.Tooltip:RequireModifier("ctrl")
    end

    AF.Tooltip:SetOwner(self, "ANCHOR_NONE")
    AF.Tooltip:SetPoint("TOPRIGHT", self, "TOPLEFT", -5, 0)
    AF.Tooltip:SetItem(self.itemID)

    if self.t.timeLeft then
        AF.Tooltip2:SetOwner(self, "ANCHOR_NONE")
        AF.Tooltip2:SetPoint("TOPLEFT", self, "TOPRIGHT", 5, 0)
        AF.Tooltip2:AddLine(AF.WrapTextInColor(_G[TIME_LEFT:format(self.t.timeLeft)], "accent"))
        AF.Tooltip2:AddLine(AF.GetIconString("Clock_Round") .. " " .. AF.WrapTextInColor(_G[TIME_LEFT_DETAIL:format(self.t.timeLeft)], GetTimeLeftColor(self.t.timeLeft)))
        AF.Tooltip2:Show()
    end

    self.favorite:Show()
end

local function Pane_OnLeave(self)
    self:SetBackdropColor(AF.GetColorRGB("sheet_normal"))
    AF.Tooltip:Hide()
    AF.Tooltip2:Hide()

    if not self:IsMouseOver() and not BFBM_DB.favorites[self.itemID] then
        self.favorite:Hide()
    end
end

local function Pane_OnMouseUp(self)

    if IsControlKeyDown() then
        DressUpLink(self.t.link)
    elseif IsShiftKeyDown() then
        local editBox = ChatEdit_ChooseBoxForSend()

        if editBox:HasFocus() then
            editBox:Insert(self.t.link)
        end
    else
        BFBM.ShowDetailFrame(self.itemID)
    end
end

local function Pane_Load(self, itemID, t)
    self.itemID = itemID
    self.t = t
    self.icon:SetTexture(t.texture)
    self.name:SetText(t.name)
    self.type:SetText(t.itemType)
    local currBid = AF.FormatMoney(t.currBid, nil, true, true)
    local numBids = AF.WrapTextInColor(t.numBids == 0 and "" or (t.numBids .. " " .. BIDS), "gray")
    self.bid:SetText((t.currBid >= BFBM.MAX_BID and AF.WrapTextInColor(currBid, "firebrick") or currBid) .. " " .. numBids)

    if t.quality then
        local r, g, b = AF.GetItemQualityColor(t.quality)
        self.iconBG:SetVertexColor(r, g, b)
        self.name:SetTextColor(r, g, b)
    else
        self.iconBG:SetVertexColor(0, 0, 0)
        self.name:SetTextColor(1.0, 0.82, 0)
    end

    if t.quantity and t.quantity > 1 then
        self.quantity:SetText(t.quantity)
    else
        self.quantity:SetText("")
    end

    if BFBM_DB.favorites[itemID] then
        self.favorite:SetIcon(AF.GetIcon("Star_Filled"))
        self.favorite:SetColor(AF.GetColorTable("gold", 0.7))
        self.favorite:SetHoverColor("gold")
        self.favorite:Show()
    else
        self.favorite:SetIcon(AF.GetIcon("Star"))
        self.favorite:SetColor("darkgray")
        self.favorite:SetHoverColor("white")

        if not self:IsMouseOver() then
            self.favorite:Hide()
        end
    end

    self.timeLeft:SetColor(GetTimeLeftColor(t.timeLeft))
end

local itemPanePool = AF.CreateObjectPool(function()
    local pane = AF.CreateBorderedFrame(itemList.slotFrame, nil, nil, nil, "sheet_normal")
    pane:SetOnEnter(Pane_OnEnter)
    pane:SetOnLeave(Pane_OnLeave)
    pane:SetOnMouseUp(Pane_OnMouseUp)
    pane.iconBG = AF.CreateTexture(pane, AF.GetPlainTexture(), "black", "BORDER")
    AF.SetPoint(pane.iconBG, "TOPLEFT", 5, -5)
    AF.SetPoint(pane.iconBG, "BOTTOMRIGHT", pane, "BOTTOMLEFT", 35, 5)
    pane.icon = AF.CreateTexture(pane)
    AF.SetOnePixelInside(pane.icon, pane.iconBG)
    AF.ApplyDefaultTexCoord(pane.icon)
    pane.timeLeft = AF.CreateTexture(pane, AF.GetIcon("Clock_Round"), nil, "OVERLAY", nil, nil, nil, "TRILINEAR")
    pane.timeLeft:SetPoint("TOPLEFT")
    AF.SetSize(pane.timeLeft, 14, 14)
    pane.favorite = AF.CreateIconButton(pane, nil, 15, 15, 0, "darkgray", "darkgray")
    AF.SetPoint(pane.favorite, "TOPRIGHT", -4, -4)
    pane.favorite:Hide()
    pane.favorite:HookOnEnter(pane:GetOnEnter())
    pane.favorite:HookOnLeave(pane:GetOnLeave())
    pane.favorite:SetOnClick(function()

        if BFBM_DB.favorites[pane.itemID] then
            BFBM_DB.favorites[pane.itemID] = nil
            pane.favorite:SetIcon(AF.GetIcon("Star"))
            pane.favorite:SetColor("darkgray")
            pane.favorite:SetHoverColor("white")
        else
            BFBM_DB.favorites[pane.itemID] = true
            pane.favorite:SetIcon(AF.GetIcon("Star_Filled"))
            pane.favorite:SetColor(AF.GetColorTable("gold", 0.7))
            pane.favorite:SetHoverColor("gold")
        end

        LoadItems(selectedServer)
        BFBM.UpdateHistoryItems()
    end)

    pane.name = AF.CreateFontString(pane)
    pane.name:SetJustifyH("LEFT")
    pane.name:SetWordWrap(false)
    AF.SetPoint(pane.name, "TOPLEFT", pane.iconBG, "TOPRIGHT", 5, 0)
    AF.SetPoint(pane.name, "RIGHT", pane.favorite, "LEFT", -5, 0)
    pane.quantity = AF.CreateFontString(pane, nil, "white", "AF_FONT_OUTLINE")
    pane.quantity:SetPoint("BOTTOMRIGHT", pane.icon, 1, 1)
    pane.type = AF.CreateFontString(pane, nil, "gray")
    AF.SetPoint(pane.type, "BOTTOMRIGHT", -5, 5)
    pane.bid = AF.CreateFontString(pane)
    AF.SetPoint(pane.bid, "BOTTOMLEFT", pane.iconBG, "BOTTOMRIGHT", 5, 0)
    pane.Load = Pane_Load

    return pane
end)

local function ServerComparator(a, b)

    if a[2] ~= b[2] then
        return a[2]
    end

    if a[3] ~= b[3] then
        return a[3] > b[3]
    end

    return a[1] < b[1]
end

function LoadServerDropdown()
    local servers = {}
    local items = {}

    for server, t in pairs(BFBM_DB.data.servers) do
        table.insert(servers, {server, server == AF.player.realm, t.lastUpdate or 0})
    end

    table.sort(servers, ServerComparator)

    for i, v in ipairs(servers) do
        local text

        if AF.portal == "CN" then
            local connected = LRI.GetConnectedRealmName(v[1], nil, true)

            if connected then
                if connected[1] == AF.player.realm then
                    connected[1] = AF.WrapTextInColor(v[1], "softlime")
                end

                text = table.concat(connected, ",")
            elseif v[2] then
                text = AF.WrapTextInColor(v[1], "softlime")
            else
                text = v[1]
            end
        end

        tinsert(items, {
            text = text,
            value = v[1],
        })
    end

    serverDropdown:SetItems(items)
end

local function Comparator(a, b)

    if BFBM_DB.favorites[a.itemID] ~= BFBM_DB.favorites[b.itemID] then
        return BFBM_DB.favorites[a.itemID]
    end

    if a.t.timeLeft ~= b.t.timeLeft then
        if a.t.timeLeft == 0 then
            return false
        elseif b.t.timeLeft == 0 then
            return true
        end

        return a.t.timeLeft < b.t.timeLeft
    end

    if a.t.numBids ~= b.t.numBids then
        return a.t.numBids > b.t.numBids
    end

    if a.t.currBid ~= b.t.currBid then
        return a.t.currBid > b.t.currBid
    end

    if a.t.name ~= b.t.name then
        return a.t.name < b.t.name
    end
end

LoadItems = function(server)
    selectedServer = server or selectedServer or AF.player.realm
    serverDropdown:SetSelectedValue(selectedServer)
    local data = BFBM_DB.data.servers[selectedServer]
    itemPanePool:ReleaseAll()

    for itemID, t in pairs(data.items) do
        local pane = itemPanePool:Acquire()
        pane:Load(itemID, t)
    end

    local widgets = itemPanePool:GetAllActives()
    sort(widgets, Comparator)
    itemList:SetWidgets(widgets)

    if data.lastUpdate then
        if AF.IsToday(data.lastUpdate, true) then
            lastUpdateText:SetText(AF.FormatTime(data.lastUpdate))
        else
            lastUpdateText:SetText(AF.WrapTextInColor(AF.FormatRelativeTime(data.lastUpdate), "firebrick"))
        end

        noDataText:Hide()
    else
        lastUpdateText:SetText(L["No data"])
        noDataText:Show()
    end
end

function BFBM.UpdateCurrentItems(server, force)

    if currentFrame and currentFrame:IsShown() then
        LoadServerDropdown()
    end

    if selectedServer ~= server and not force then
        updateRequired = true

        return
    end

    selectedServer = server or selectedServer

    if currentFrame and currentFrame:IsShown() then
        local scroll = itemList:GetScroll()
        LoadItems(selectedServer)
        itemList:SetScroll(scroll)
    else
        updateRequired = true
    end
end

function BFBM.OpenCurrentFrame(_, _, server, itemID)
    if not server then return end

    if not BFBMMainFrame:IsShown() then
        BFBM.ToggleMainFrame()
    end

    if not BFBM_DB.data.servers[server] then
        BFBMMainFrame:Hide()

        return
    end

    BFBMMainFrame.switch:SetSelectedValue("current")
    LoadItems(server)

    if itemID then
        for i, pane in pairs(itemList.widgets) do
            if pane.itemID == itemID then
                itemList:SetScroll(i)
                break
            end
        end
    else
        itemList:SetScroll(1)
    end
end

AF.RegisterCallback("BFBM_ShowFrame", function(_, which)

    if which == "current" then
        if not currentFrame then
            CreateCurrentFrame()
            LoadServerDropdown()
            LoadItems()
        end

        currentFrame:Show()
    else
        if currentFrame then
            currentFrame:Hide()
        end
    end
end)