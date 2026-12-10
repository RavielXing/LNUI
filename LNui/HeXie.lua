local CVar = CreateFrame("Frame")
CVar:RegisterEvent("PLAYER_ENTERING_WORLD")
CVar:SetScript("OnEvent", function(_, event, isInitialLogin, isReloadingUi)
    if not (isInitialLogin or isReloadingUi) then return end
    C_CVar.SetCVar("displayFreeBagSlots",0)
    C_CVar.SetCVar("xpBarText",1)
    C_CVar.SetCVar("screenshotQuality",10)
    C_CVar.SetCVar("screenshotFormat", "jpg")
    C_CVar.SetCVar("cameraTerrainTilt",0)
    C_CVar.SetCVar("minimapTrackingShowAll",1)
end)

if ReputationParagonFrame_SetupParagonTooltip then
hooksecurefunc("ReputationParagonFrame_SetupParagonTooltip", function(frame)
   local currentValue, threshold = C_Reputation.GetFactionParagonInfo(frame.factionID);

   if currentValue == nil or threshold == nil then
        GameTooltip:Hide();
   end
end)
end

MAX_EQUIPMENT_SETS_PER_PLAYER = 100

if PaperDollFrame_SetItemLevel then
hooksecurefunc('PaperDollFrame_SetItemLevel', function(self, unit)
   if (unit ~= 'player') then return end
   local total, equip = GetAverageItemLevel()
   if (total > 0) then total = string.format('%.1f', total) end
   if (equip > 0) then equip = string.format('%.1f', equip) end
   local ilvl = equip

   if (equip ~= total) then
      ilvl = equip .. ' / ' .. total
   end

   CharacterStatsPane.ItemLevelFrame.Value:SetText(ilvl)
   self.tooltip =  "|cffffffff".. STAT_AVERAGE_ITEM_LEVEL .. ' ' .. ilvl
end)
end

local WayPointPositionButton = CreateFrame("Button", "WayPointPositionButton",
                                           WorldMapFrame.BorderFrame.TitleContainer,
                                           "UIPanelButtonTemplate")
WayPointPositionButton:SetWidth(65)
WayPointPositionButton:SetHeight(18)
WayPointPositionButton:SetText(LOCALE_zhCN and "定位" or "定位")
WayPointPositionButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

function WayPointPositionButton:OnShow()
    WayPointPositionButton:ClearAllPoints()

    if MapsterOptionsButton and MapsterOptionsButton:IsShown() then
        WayPointPositionButton:SetPoint('RIGHT', MapsterOptionsButton, 'LEFT',
                                        0, 0)
    else
        WayPointPositionButton:SetPoint('RIGHT', WorldMapFrame.BorderFrame.MaximizeMinimizeFrame.MaximizeButton, 'RIGHT', -25, 1)
    end

    WayPointContainer:Close()
end

WayPointPositionButton:SetScript("OnShow", WayPointPositionButton.OnShow)

function WayPointPositionButton:SetWayPoint(desX, desY)
    local currentViewMapID = WorldMapFrame:GetMapID()

    if C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
        local point = UiMapPoint.CreateFromCoordinates(currentViewMapID,
                                                       desX / 100, desY / 100)
        C_Map.SetUserWaypoint(point)
        C_SuperTrack.SetSuperTrackedUserWaypoint(true);
    else
        print(LOCALE_zhCN and "|cFFFF0000当前地图无法标记！|r" or "|cFFFF0000当前地图无法标记！|r")
    end
end

function WayPointPositionButton.OnClick(widget, button, down)

    if button == "RightButton" then
        C_Map.ClearUserWaypoint()
        C_SuperTrack.SetSuperTrackedUserWaypoint(false);

        return
    end

    local currentViewMapID = WorldMapFrame:GetMapID()

    if not C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
        print(LOCALE_zhCN and "|cFFFF0000当前地图无法标记！|r" or "|cFFFF0000当前地图无法标记！|r")

        return
    end

    if WayPointContainer then
        if WayPointContainer:IsShown() then
            local xl = WayPointContainer.CoordX:GetText():len()
            local yl = WayPointContainer.CoordY:GetText():len()

            if xl ~= 0 and yl ~= 0 then
                local x = tonumber(WayPointContainer.CoordX:GetText())
                local y = tonumber(WayPointContainer.CoordY:GetText())

                if x and y then
                    WayPointPositionButton:SetWayPoint(x, y)
                else
                    print(LOCALE_zhCN and "|cFFFF0000请输入有效的坐标数字！|r" or "|cFFFF0000请输入有效的坐标数字！|r")
                end
            end

            WayPointContainer:Close()
        else
            WayPointContainer:Show()
            WayPointContainer.CoordX:SetFocus()
        end
    end
end

WayPointPositionButton:SetScript("OnClick", WayPointPositionButton.OnClick)

function WayPointPositionButton:OnMapChanged()
    local currentViewMapID = WorldMapFrame:GetMapID()

    if C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
        WayPointPositionButton:Enable()
    else
        WayPointPositionButton:Disable()
    end
end

hooksecurefunc(WorldMapFrame, "OnMapChanged",
               WayPointPositionButton.OnMapChanged)

function WayPointPositionButton:ShowTooltip(event)

    if event == "OnEnter" then
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(LOCALE_zhCN and "左键显示输入框，右键取消位置标记" or "左键显示输入框，右键取消位置标记")
        GameTooltip:Show()
    else
        GameTooltip_SetDefaultAnchor(GameTooltip, UIParent)
        GameTooltip:Hide()
    end
end

WayPointPositionButton:SetScript("OnEnter", function(self)
    WayPointPositionButton:ShowTooltip("OnEnter")
end)

WayPointPositionButton:SetScript("OnLeave", function(self)
    WayPointPositionButton:ShowTooltip("OnLeave")
end)

local WayPointContainer = CreateFrame("Frame", "WayPointContainer",
                                      WorldMapFrame)
WayPointContainer:SetFrameStrata("DIALOG")
WayPointContainer:SetWidth(120)
WayPointContainer:SetHeight(25)

function WayPointContainer:ChangePointWithWorldMapFrameSize()
    WayPointContainer:ClearAllPoints()

    if WorldMapFrame:IsMaximized() then
        WayPointContainer:SetPoint("RIGHT", WayPointPositionButton, "LEFT", -1, 0)
    else
        WayPointContainer:SetPoint("BOTTOM", WayPointPositionButton, "TOP", 0, 5)
    end
end

hooksecurefunc(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame,"Minimize",WayPointContainer.ChangePointWithWorldMapFrameSize)
hooksecurefunc(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame,"Maximize",WayPointContainer.ChangePointWithWorldMapFrameSize)

function WayPointContainer:Close()
    WayPointContainer.CoordX:SetText("")
    WayPointContainer.CoordX:ClearFocus()
    WayPointContainer.CoordY:SetText("")
    WayPointContainer.CoordY:ClearFocus()
    WayPointContainer:Hide()
end

local function OnCoordTabPressed(editBox)

    if editBox == WayPointContainer.CoordX then
        WayPointContainer.CoordX:ClearFocus()
        WayPointContainer.CoordY:SetFocus()
    else
        WayPointContainer.CoordY:ClearFocus()
        WayPointContainer.CoordX:SetFocus()
    end
end

local function OnCoordEnterPressed(editBox)

    if editBox == WayPointContainer.CoordX then
        if editBox:GetText():len() ~= 0 then
            WayPointContainer.CoordX:ClearFocus()
            WayPointContainer.CoordY:SetFocus()
        end
    else
        local xText = WayPointContainer.CoordX:GetText()
        local yText = WayPointContainer.CoordY:GetText()

        if xText:len() ~= 0 and yText:len() ~= 0 then
            local x = tonumber(xText)
            local y = tonumber(yText)

            if x and y then
                WayPointPositionButton:SetWayPoint(x, y)
                WayPointContainer:Close()
            else
                print(LOCALE_zhCN and "|cFFFF0000请输入有效的坐标数字！|r" or "|cFFFF0000请输入有效的坐标数字！|r")
            end
        elseif yText:len() ~= 0 and xText:len() == 0 then
            WayPointContainer.CoordY:ClearFocus()
            WayPointContainer.CoordX:SetFocus()
        end
    end
end

WayPointContainer.CoordY = CreateFrame("EditBox", "WayPointCoordY",
                                       WayPointContainer, "InputBoxTemplate")
WayPointContainer.CoordY:SetAutoFocus(false)
WayPointContainer.CoordY:SetSize(45, 20)
WayPointContainer.CoordY:SetNumeric(false)
WayPointContainer.CoordY:SetMaxLetters(7)
WayPointContainer.CoordY:SetPoint("LEFT", WayPointContainer, "CENTER", 5, 0)
WayPointContainer.CoordY:SetScript("OnTabPressed", OnCoordTabPressed)
WayPointContainer.CoordY:SetScript("OnEnterPressed", OnCoordEnterPressed)

local function SanitizeCoordInput(self)
    local text = self:GetText()
    local newText = text:gsub("[^0-9.]", "")
    local firstDot = newText:find("%.")

    if firstDot then
        local before = newText:sub(1, firstDot)
        local after = newText:sub(firstDot+1):gsub("%.", "")
        after = after:sub(1, 2)
        newText = before .. after
    end

    local numPart = newText:match("(%d+)") or ""

    if #numPart > 3 then
        newText = newText:sub(1, 3) .. (newText:match("%..*") or "")
    end

    if text ~= newText then
        self:SetText(newText)
    end
end

WayPointContainer.CoordY:SetScript("OnTextChanged", SanitizeCoordInput)
WayPointContainer.CoordX = CreateFrame("EditBox", "WayPointCoordX",
                                       WayPointContainer, "InputBoxTemplate")
WayPointContainer.CoordX:SetAutoFocus(false)
WayPointContainer.CoordX:SetSize(45, 20)
WayPointContainer.CoordX:SetNumeric(false)
WayPointContainer.CoordX:SetMaxLetters(7)
WayPointContainer.CoordX:SetPoint("RIGHT", WayPointContainer, "CENTER", -10, 0)
WayPointContainer.CoordX:SetScript("OnTabPressed", OnCoordTabPressed)
WayPointContainer.CoordX:SetScript("OnEnterPressed", OnCoordEnterPressed)
WayPointContainer.CoordX:SetScript("OnTextChanged", SanitizeCoordInput)
WayPointContainer:Hide()
AddonCompartmentFrame:HookScript("OnShow", AddonCompartmentFrame.Hide)
AddonCompartmentFrame:Hide()

if UnitFrame_UpdateTooltip then
hooksecurefunc("UnitFrame_UpdateTooltip", function(self)
	GameTooltip_SetDefaultAnchor(GameTooltip, self);

	if ( GameTooltip:SetUnit(self.unit, self.hideStatusOnTooltip) ) then
		self.UpdateTooltip = UnitFrame_UpdateTooltip;
	else
		self.UpdateTooltip = nil;
	end
end)
end

local resizeMacroFrame = CreateFrame("FRAME", nil)
resizeMacroFrame:RegisterEvent("ADDON_LOADED")
resizeMacroFrame:SetScript("OnEvent", function (self, event, a1, ...)

    if event == "ADDON_LOADED" and a1 == "Blizzard_MacroUI" then
        MacroFrame:SetSize(535,600)
        MacroHorizontalBarLeft:SetSize(452,16)
        MacroHorizontalBarLeft:ClearAllPoints()
        MacroHorizontalBarLeft:SetPoint("TOPLEFT", 2, -340)
        MacroFrameSelectedMacroBackground:ClearAllPoints()
        MacroFrameSelectedMacroBackground:SetPoint("TOPLEFT", 5, -348)
        MacroFrame.MacroSelector:SetSize(520,276)
        local MacroSelectorUpdated = false
        hooksecurefunc(MacroFrame, "Update", function(self, ...)

            if not MacroSelectorUpdated then
                self.MacroSelector:SetCustomStride(10);
                self.MacroSelector:Init();
                MacroSelectorUpdated = true
            end
        end)

        MacroFrameScrollFrame:SetSize(484,130)
        MacroFrameText:SetSize(484,85)
        MacroFrameTextBackground:SetSize(520,140)
        MacroFrameTextBackground:ClearAllPoints()
        MacroFrameTextBackground:SetPoint("TOPLEFT", MacroFrame, 6, -419)
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
do
    local ENABLE_REPAIR_COST_ROW = true
    local STAT_KEY = "LNUI_REPAIR_COST"
    local COIN_ICON_SIZE = 12
    local LABEL_TEXT = "修理"
    local TIP_TITLE = "修理费"
    local TIP_DETAIL = "全身已装备物品全部修理所需总费用 %s（%d 件装备需要修理，不含声望折扣）"
    local TIP_OK = "当前已装备物品完好，无需修理"
    local TIP_UNKNOWN = "有 %d 件装备需要修理，但当前客户端读不到修理价格"

    local function GetCoinString(copper)
        copper = copper or 0

        if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then
            return C_CurrencyInfo.GetCoinTextureString(copper, COIN_ICON_SIZE)
        elseif GetCoinTextureString then
            return GetCoinTextureString(copper, COIN_ICON_SIZE)
        end

        return tostring(copper)
    end

    local function GetSlotRepairCost(slot)

        if not (C_TooltipInfo and C_TooltipInfo.GetInventoryItem) then
            return 0
        end

        local ok, data = pcall(C_TooltipInfo.GetInventoryItem, "player", slot)

        if not ok or type(data) ~= "table" then
            return 0
        end

        local cost = data.repairCost

        if type(cost) == "number" then
            local okCompare, positive = pcall(function() return cost > 0 end)

            if okCompare and positive then
                return cost
            end
        end

        return 0
    end

    local function GetSlotDurability(slot)
        local getDurability = (C_Item and C_Item.GetInventoryItemDurability) or GetInventoryItemDurability

        if not getDurability then
            return nil, nil
        end

        local ok, cur, max = pcall(getDurability, slot)

        if not ok then
            return nil, nil
        end

        return cur, max
    end

    local function GetTotalRepairCost()
        local total, damaged, costed = 0, 0, 0

        for slot = 1, 19 do
            local cost = GetSlotRepairCost(slot)

            if cost > 0 then
                total = total + cost
                costed = costed + 1
            end

            local cur, max = GetSlotDurability(slot)

            if cur and max and cur < max then
                damaged = damaged + 1
            end
        end

        if damaged == 0 then
            damaged = costed
        end

        return total, damaged
    end

    local function UpdateRepairCostStat(statFrame, unit)

        if unit ~= "player" then
            statFrame:Hide()

            return
        end

        local ok, total, damaged = pcall(GetTotalRepairCost)

        if not ok or type(total) ~= "number" then
            total, damaged = 0, 0
        end

        damaged = damaged or 0
        local moneyText = GetCoinString(total)
        PaperDollFrame_SetLabelAndText(statFrame, LABEL_TEXT, moneyText, false, total)
        statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE .. TIP_TITLE .. FONT_COLOR_CODE_CLOSE

        if total > 0 then
            statFrame.tooltip2 = string.format(TIP_DETAIL, moneyText, damaged)
        elseif damaged > 0 then
            statFrame.tooltip2 = string.format(TIP_UNKNOWN, damaged)
        else
            statFrame.tooltip2 = TIP_OK
        end

        statFrame.tooltip3 = nil
        statFrame:Show()
    end

    local inserted = false

    local function InsertRepairCostStat()
        if inserted then return true end

        if type(PAPERDOLL_STATINFO) ~= "table" or type(PAPERDOLL_STATCATEGORIES) ~= "table" then
            return false
        end

        PAPERDOLL_STATINFO[STAT_KEY] = { updateFunc = UpdateRepairCostStat }

        for _, category in ipairs(PAPERDOLL_STATCATEGORIES) do
            if category.categoryFrame == "EnhancementsCategory" and type(category.stats) == "table" then
                table.insert(category.stats, { stat = STAT_KEY })
                inserted = true

                return true
            end
        end

        return false
    end

    if ENABLE_REPAIR_COST_ROW then
        InsertRepairCostStat()
        local loader = CreateFrame("Frame")
        loader:RegisterEvent("ADDON_LOADED")
        loader:RegisterEvent("PLAYER_LOGIN")
        loader:SetScript("OnEvent", function(self)

            if InsertRepairCostStat() then
                self:UnregisterAllEvents()

                if CharacterFrame and CharacterFrame:IsShown() and CharacterStatsPane and PaperDollFrame_UpdateStats then
                    PaperDollFrame_UpdateStats()
                end
            end
        end)

        local refresher = CreateFrame("Frame")
        refresher:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
        refresher:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
        refresher:SetScript("OnEvent", function()

            if CharacterFrame and CharacterFrame:IsShown() and CharacterStatsPane and PaperDollFrame_UpdateStats then
                PaperDollFrame_UpdateStats()
            end
        end)
    end
end

--lnui，隐藏小地图活动按钮
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function()
    local btn = MinimapBackdrop and MinimapBackdrop.ExternalEventURLButton

    if btn then
        btn:Hide()
        btn:SetScript("OnShow", function(s) s:Hide() end)
    end
end)