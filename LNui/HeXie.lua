local addonName = "HeXie"
local HeXie = CreateFrame("Frame", addonName, UIParent)
HeXie:RegisterEvent("PLAYER_ENTERING_WORLD")
HeXie:RegisterEvent("ADDON_LOADED")

-- 本地化文本
local L = {
    POSITION = "定位",
    CANNOT_MARK = "|cFFFF0000当前地图无法标记！|r",
    TOOLTIP_LEFT = "左键显示输入框，右键取消位置标记",
    TOOLTIP_RIGHT = "左键显示输入框，右键取消位置标记"
}

-- 配置项
local CONFIG = {
    displayFreeBagSlots = 0,
    xpBarText = 1,
    statusText = 1,
    screenshotQuality = 10,
    screenshotFormat = "jpg",
    cameraTerrainTilt = 0,
    minimapTrackingShowAll = 1,
    MAX_EQUIPMENT_SETS_PER_PLAYER = 100
}

-- 初始化CVar设置
local function InitializeCVars()
    SetCVar("displayFreeBagSlots", CONFIG.displayFreeBagSlots)
    SetCVar("xpBarText", CONFIG.xpBarText)
    SetCVar("statusText", CONFIG.statusText)
    SetCVar("screenshotQuality", CONFIG.screenshotQuality)
    SetCVar("screenshotFormat", CONFIG.screenshotFormat)
    SetCVar("cameraTerrainTilt", CONFIG.cameraTerrainTilt)
    SetCVar("minimapTrackingShowAll", CONFIG.minimapTrackingShowAll)
end

-- 修复声望条错误
local function FixReputationParagonTooltip()
    local original_ReputationParagonFrame_SetupParagonTooltip = ReputationParagonFrame_SetupParagonTooltip
    
    ReputationParagonFrame_SetupParagonTooltip = function(frame)
        local currentValue, threshold = C_Reputation.GetFactionParagonInfo(frame.factionID)
        if currentValue and threshold then
            original_ReputationParagonFrame_SetupParagonTooltip(frame)
        end
    end
end

-- 扩展装备套装数量
local function ExtendEquipmentSets()
    setglobal("MAX_EQUIPMENT_SETS_PER_PLAYER", CONFIG.MAX_EQUIPMENT_SETS_PER_PLAYER)
end

-- 改进装备面板显示
local function EnhancePaperDollFrame()
    -- 显示当前和最高物品等级
    hooksecurefunc('PaperDollFrame_SetItemLevel', function(self, unit)
        if unit ~= 'player' then return end
        
        local total, equip = GetAverageItemLevel()
        if total > 0 then total = string.format('%.1f', total) end
        if equip > 0 then equip = string.format('%.1f', equip) end
        
        local ilvl = equip
        if equip ~= total then
            ilvl = equip .. ' / ' .. total
        end
        
        CharacterStatsPane.ItemLevelFrame.Value:SetText(ilvl)
        self.tooltip = "|cffffffff".. STAT_AVERAGE_ITEM_LEVEL .. ' ' .. ilvl
    end)
    
    -- 添加移动速度显示
    table.insert(PAPERDOLL_STATCATEGORIES[1].stats, {stat = "MOVESPEED"})
    
    -- 修复移动速度显示
    local tempstatFrame
    hooksecurefunc("PaperDollFrame_SetMovementSpeed", function(statFrame, unit)
        if tempstatFrame and tempstatFrame ~= statFrame then
            tempstatFrame:SetScript("OnUpdate", nil)
        end
        
        statFrame:SetScript("OnUpdate", MovementSpeed_OnUpdate)
        tempstatFrame = statFrame
        statFrame:Show()
    end)
end

-- 始终显示额外能量条数值
local function ShowExtraPowerBarValues()
    hooksecurefunc("UnitPowerBarAlt_SetUp", function(self)
        local statusFrame = self.statusFrame
        if statusFrame.enabled then
            statusFrame:Show()
            statusFrame.Hide = statusFrame.Show
        end
    end)
end

-- 坐标标记功能
local function SetupWaypointSystem()
    local WayPointPositionButton = CreateFrame("Button", "WayPointPositionButton", 
                                              WorldMapFrame.BorderFrame.TitleContainer, 
                                              "UIPanelButtonTemplate")
    WayPointPositionButton:SetSize(65, 18)
    WayPointPositionButton:SetText(L.POSITION)
    WayPointPositionButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    
    local WayPointContainer = CreateFrame("Frame", "WayPointContainer", WorldMapFrame)
    WayPointContainer:SetFrameStrata("DIALOG")
    WayPointContainer:SetSize(100, 25)
    
    -- 设置路径点
    local function SetWayPoint(desX, desY)
        local currentViewMapID = WorldMapFrame:GetMapID()
        if C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
            local point = UiMapPoint.CreateFromCoordinates(currentViewMapID, desX / 100, desY / 100)
            C_Map.SetUserWaypoint(point)
            C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        else
            print(L.CANNOT_MARK)
        end
    end
    
    -- 按钮点击处理
    local function OnButtonClick(_, button)
        if button == "RightButton" then
            C_Map.ClearUserWaypoint()
            C_SuperTrack.SetSuperTrackedUserWaypoint(false)
            return
        end
        
        local currentViewMapID = WorldMapFrame:GetMapID()
        if not C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
            print(L.CANNOT_MARK)
            return
        end
        
        if WayPointContainer:IsShown() then
            local xText, yText = WayPointContainer.CoordX:GetText(), WayPointContainer.CoordY:GetText()
            if xText ~= "" and yText ~= "" then
                local x, y = tonumber(xText), tonumber(yText)
                if x and y then
                    SetWayPoint(x, y)
                end
            end
            WayPointContainer:Hide()
        else
            WayPointContainer:Show()
            WayPointContainer.CoordX:SetFocus()
        end
    end
    
    -- 地图变化处理
    local function OnMapChanged()
        local currentViewMapID = WorldMapFrame:GetMapID()
        if C_Map.CanSetUserWaypointOnMap(currentViewMapID) then
            WayPointPositionButton:Enable()
        else
            WayPointPositionButton:Disable()
        end
    end
    
    -- 输入框Tab键处理
    local function OnCoordTabPressed(editBox)
        if editBox == WayPointContainer.CoordX then
            WayPointContainer.CoordX:ClearFocus()
            WayPointContainer.CoordY:SetFocus()
        else
            WayPointContainer.CoordY:ClearFocus()
            WayPointContainer.CoordX:SetFocus()
        end
    end
    
    -- 输入框回车键处理
    local function OnCoordEnterPressed(editBox)
        if editBox == WayPointContainer.CoordX then
            if WayPointContainer.CoordX:GetText() ~= "" then
                WayPointContainer.CoordX:ClearFocus()
                WayPointContainer.CoordY:SetFocus()
            end
        else
            local xText, yText = WayPointContainer.CoordX:GetText(), WayPointContainer.CoordY:GetText()
            if xText ~= "" and yText ~= "" then
                local x, y = tonumber(xText), tonumber(yText)
                if x and y then
                    SetWayPoint(x, y)
                    WayPointContainer:Hide()
                end
            elseif yText ~= "" and xText == "" then
                WayPointContainer.CoordY:ClearFocus()
                WayPointContainer.CoordX:SetFocus()
            end
        end
    end
    
    -- 按钮显示时定位
    local function OnButtonShow()
        WayPointPositionButton:ClearAllPoints()
        if MapsterOptionsButton and MapsterOptionsButton:IsShown() then
            WayPointPositionButton:SetPoint('RIGHT', MapsterOptionsButton, 'LEFT', 0, 0)
        else
            WayPointPositionButton:SetPoint('RIGHT', WorldMapFrame.BorderFrame.MaximizeMinimizeFrame.MaximizeButton, 'RIGHT', -25, 1)
        end
        WayPointContainer:Hide()
    end
    
    -- 容器位置调整
    local function ChangeContainerPosition()
        WayPointContainer:ClearAllPoints()
        if WorldMapFrame:IsMaximized() then
            WayPointContainer:SetPoint("RIGHT", WayPointPositionButton, "LEFT", -1, 0)
        else
            WayPointContainer:SetPoint("BOTTOM", WayPointPositionButton, "TOP", 0, 5)
        end
    end
    
    -- 创建输入框
    local function CreateCoordInputBox(name, point, relativePoint, xOffset)
        local editBox = CreateFrame("EditBox", name, WayPointContainer, "InputBoxTemplate")
        editBox:SetAutoFocus(false)
        editBox:SetSize(30, 20)
        editBox:SetNumeric(true)
        editBox:SetMaxLetters(2)
        editBox:SetPoint(point, WayPointContainer, relativePoint, xOffset, 0)
        editBox:SetScript("OnTabPressed", OnCoordTabPressed)
        editBox:SetScript("OnEnterPressed", OnCoordEnterPressed)
        return editBox
    end
    
    -- 设置按钮脚本
    WayPointPositionButton:SetScript("OnShow", OnButtonShow)
    WayPointPositionButton:SetScript("OnClick", OnButtonClick)
    WayPointPositionButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.TOOLTIP_LEFT)
        GameTooltip:Show()
    end)
    WayPointPositionButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    
    -- 设置容器脚本
    WayPointContainer.CoordX = CreateCoordInputBox("WayPointCoordX", "RIGHT", "CENTER", -10)
    WayPointContainer.CoordY = CreateCoordInputBox("WayPointCoordY", "LEFT", "CENTER", 0)
    WayPointContainer:Hide()
    
    -- 挂钩地图变化事件
    hooksecurefunc(WorldMapFrame, "OnMapChanged", OnMapChanged)
    hooksecurefunc(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame, "Minimize", ChangeContainerPosition)
    hooksecurefunc(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame, "Maximize", ChangeContainerPosition)
end

-- 屏蔽小地图插件数字
local function HideAddonCompartmentFrame()
    AddonCompartmentFrame:HookScript("OnShow", AddonCompartmentFrame.Hide)
    AddonCompartmentFrame:Hide()
end

-- 屏蔽右键点击设置框体
local function FixUnitFrameTooltip()
    function UnitFrame_UpdateTooltip(self)
        GameTooltip_SetDefaultAnchor(GameTooltip, self)
        if GameTooltip:SetUnit(self.unit, self.hideStatusOnTooltip) then
            self.UpdateTooltip = UnitFrame_UpdateTooltip
        else
            self.UpdateTooltip = nil
        end
    end
end

-- 扩展宏界面
local function ResizeMacroFrame()
    local resizeMacroFrame = CreateFrame("Frame")
    resizeMacroFrame:RegisterEvent("ADDON_LOADED")
    
    resizeMacroFrame:SetScript("OnEvent", function(self, event, addonName)
        if event == "ADDON_LOADED" and addonName == "Blizzard_MacroUI" then
            MacroFrame:SetSize(535, 600)
            MacroHorizontalBarLeft:SetSize(452, 16)
            MacroHorizontalBarLeft:ClearAllPoints()
            MacroHorizontalBarLeft:SetPoint("TOPLEFT", 2, -340)
            
            MacroFrameSelectedMacroBackground:ClearAllPoints()
            MacroFrameSelectedMacroBackground:SetPoint("TOPLEFT", 5, -348)
            
            MacroFrame.MacroSelector:SetSize(520, 276)
            
            local MacroSelectorUpdated = false
            hooksecurefunc(MacroFrame, "Update", function(self)
                if not MacroSelectorUpdated then
                    self.MacroSelector:SetCustomStride(10)
                    self.MacroSelector:Init()
                    MacroSelectorUpdated = true
                end
            end)
            
            MacroFrameScrollFrame:SetSize(484, 130)
            MacroFrameText:SetSize(484, 85)
            MacroFrameTextBackground:SetSize(520, 140)
            MacroFrameTextBackground:ClearAllPoints()
            MacroFrameTextBackground:SetPoint("TOPLEFT", MacroFrame, 6, -419)
            
            self:UnregisterEvent("ADDON_LOADED")
        end
    end)
end

-- 主事件处理
HeXie:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        InitializeCVars()
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    elseif event == "ADDON_LOADED" and ... == "Blizzard_MacroUI" then
        ResizeMacroFrame()
    end
end)

-- 初始化所有功能
local function InitializeAddon()
    FixReputationParagonTooltip()
    ExtendEquipmentSets()
    EnhancePaperDollFrame()
    ShowExtraPowerBarValues()
    SetupWaypointSystem()
    HideAddonCompartmentFrame()
    FixUnitFrameTooltip()
end

-- 延迟初始化以确保所有游戏框架已加载
C_Timer.After(1, InitializeAddon)