








local _, addon = ...

addon.ZoneOverlay = {}

local ZoneOverlay = addon.ZoneOverlay


local COLOR_VENDOR_NAME = CreateColor(0, 0.8, 0, 1)
local COLOR_DIM = CreateColor(0.67, 0.67, 0.67, 1)
local COLOR_GOLD = CreateColor(1, 0.82, 0, 1)


local PANEL_WIDTH = 240
local PANEL_WIDTH_MINIMIZED = 170
local ITEM_ROW_HEIGHT = 22
local HEADER_HEIGHT = 24
local TITLE_BAR_HEIGHT = 28
local ICON_SIZE = 20
local PREVIEW_SIZE = 240
local PADDING = 8
local MAX_VISIBLE_ENTRIES = 10
local COLLAPSED_HEIGHT = TITLE_BAR_HEIGHT - 6
local TITLE_FONT_SIZE = 11
local ITEM_FONT_SIZE = 10
local BACKDROP_ALPHA_FACTOR = 0.95  






local OVERLAY_FRAME_LEVEL_FALLBACK = 5000
local TOPMOST_PIN_INDEX = 10000 

local function IsSecretValue(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

local IsFrameShown = addon.IsFrameShown






local function RoundMin(value)
    return math.max(1, math.floor((value or 0) + 0.5))
end










local function GetOverlayFrameLevel()
    if type(WorldMapFrame.GetPinFrameLevelsManager) ~= "function" then
        return OVERLAY_FRAME_LEVEL_FALLBACK
    end

    local manager = WorldMapFrame:GetPinFrameLevelsManager()
    if not manager or type(manager.GetValidFrameLevel) ~= "function" then
        return OVERLAY_FRAME_LEVEL_FALLBACK
    end

    
    
    local ok, topPinLevel = pcall(manager.GetValidFrameLevel, manager,
        "PIN_FRAME_LEVEL_TOPMOST", TOPMOST_PIN_INDEX)
    if not ok or type(topPinLevel) ~= "number" or IsSecretValue(topPinLevel) then
        return OVERLAY_FRAME_LEVEL_FALLBACK
    end

    return topPinLevel + 1
end


local MODEL_SCENE_ID = addon.CONSTANTS.MODEL_SCENE_ID


local ROTATION_SPEED = addon.CONSTANTS.CAMERA.ROTATION_SPEED


local ARROW_COLLAPSED = math.pi / 2        
local ARROW_EXPANDED = 3 * math.pi / 2    


local FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"


local updateTimer = nil
local ownershipTimer = nil


local currentMapID = nil
local frame = nil
local contentFrame = nil
local previewFrame = nil
local previewModelScene = nil
local expandedCategories = {}   
local lastCategoryMapID = nil   


local ANIM_EXPAND_DURATION = 0.25
local ANIM_COLLAPSE_DURATION = 0.20


local animDriver = nil
local animating = false
local animTargetW, animTargetH, animTargetTBH, animTargetCA, animTargetAA = 0, 0, 0, 0, 0

local curWidth = PANEL_WIDTH_MINIMIZED
local curHeight = COLLAPSED_HEIGHT
local curTitleBarHeight = COLLAPSED_HEIGHT
local curContentAlpha = 0
local curArrowAngle = ARROW_COLLAPSED

local lastMinimizedState = nil
local pendingShowScrollBar = false
local CancelAnimation  


local function GetPreviewSize()
    local scale = addon.db and addon.db.settings.zoneOverlayPreviewScale or 1.0
    return RoundMin(PREVIEW_SIZE * scale)
end

local function GetPreviewIconSize(size)
    return RoundMin(size - 16)
end


local function PlaceVendorWaypoint(npcId, npcName)
    local L = addon.L
    npcName = addon:GetLocalizedNPCName(npcId, npcName)
    local point, locData, errorKey = addon.VendorsTab:GetVendorTrackPoint(npcId)
    if not point then
        addon:Print(L[errorKey or "VENDOR_NO_LOCATION"])
        return
    end

    if not addon.Waypoints:Set(locData.uiMapId, locData.x / 100, locData.y / 100, npcName or L["VENDOR_FALLBACK_NAME"]) then
        return
    end

    addon:Print(string.format(L["VENDOR_WAYPOINT_SET"], npcName or L["VENDOR_FALLBACK_NAME"]))
end


local function ScheduleMapUpdate()
    local mapID = WorldMapFrame:GetMapID()
    if mapID then
        ZoneOverlay:ScheduleUpdate(mapID)
    end
end




local function CreatePreviewFrame()
    if previewFrame then return end

    local size = GetPreviewSize()
    
    
    
    
    
    
    
    
    
    
    previewFrame = CreateFrame("Frame", nil, WorldMapFrame, "BackdropTemplate")
    previewFrame:SetFrameStrata("DIALOG")
    previewFrame:SetSize(size + 8, size + 8)
    previewFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    previewFrame:SetBackdropColor(0.08, 0.08, 0.1, 0.95)
    previewFrame:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    previewFrame:Hide()

    
    local icon = previewFrame:CreateTexture(nil, "ARTWORK")
    local iconSize = GetPreviewIconSize(size)
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER")
    icon:SetTexCoord(unpack(addon.CONSTANTS.ICON_CROP_COORDS))
    previewFrame.icon = icon
end

local function ShowPreview(itemRow, recordID)
    CreatePreviewFrame()

    local record = addon:GetRecord(recordID)
    if not record then
        previewFrame:Hide()
        return
    end

    
    local size = GetPreviewSize()
    previewFrame:SetSize(size + 8, size + 8)
    local iconSize = GetPreviewIconSize(size)
    previewFrame.icon:SetSize(iconSize, iconSize)

    
    previewFrame:ClearAllPoints()
    local db = addon.db
    if db and db.settings.zoneOverlayPosition == "bottomRight" then
        previewFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", -4, 0)
    else
        previewFrame:SetPoint("TOPLEFT", frame, "TOPRIGHT", 4, 0)
    end

    
    local useModel = record.modelAsset and record.modelAsset > 0
    if useModel then
        if not previewModelScene then
            previewModelScene = CreateFrame("ModelScene", nil, previewFrame, "NonInteractableModelSceneMixinTemplate")
            previewModelScene:TransitionToModelSceneID(MODEL_SCENE_ID,
                addon.CONSTANTS.CAMERA.TRANSITION_IMMEDIATE,
                addon.CONSTANTS.CAMERA.MODIFICATION_MAINTAIN, true)

            
            local rotationDriver = CreateFrame("Frame", nil, previewModelScene)
            previewModelScene.rotationDriver = rotationDriver
            rotationDriver:SetScript("OnUpdate", function(self, elapsed)
                local actor = self.actor
                if actor then
                    local yaw = actor:GetYaw() or 0
                    actor:SetYaw(yaw + elapsed * ROTATION_SPEED)
                end
            end)
        end
        previewModelScene:ClearAllPoints()
        previewModelScene:SetPoint("TOPLEFT", 4, -4)
        previewModelScene:SetPoint("BOTTOMRIGHT", -4, 4)

        local actor = previewModelScene:GetActorByTag("decor") or previewModelScene:GetActorByTag("item")
        if actor then
            previewModelScene.rotationDriver.actor = actor
            actor:SetPreferModelCollisionBounds(true)
            actor:SetModelByFileID(record.modelAsset)
            actor:SetYaw(0)
            previewModelScene:Show()
            previewFrame.icon:Hide()
            previewFrame:Show()
            return
        end
    end

    
    if previewModelScene then previewModelScene:Hide() end
    addon:SetIcon(previewFrame.icon, record.icon or FALLBACK_ICON, record.iconType)
    previewFrame.icon:Show()
    previewFrame:Show()
end

local function HidePreview()
    if previewFrame then
        previewFrame:Hide()
    end
end




local function ToggleMinimized()
    if not addon.db then return end
    addon.db.settings.zoneOverlayMinimized = not addon.db.settings.zoneOverlayMinimized
    ZoneOverlay:RefreshLayout()
end

local function CreateOverlayFrame()
    if frame then return end

    
    
    
    
    
    
    
    frame = CreateFrame("Frame", "HousingCodexZoneOverlayFrame", WorldMapFrame, "BackdropTemplate")
    frame:SetFrameLevel(GetOverlayFrameLevel())
    frame:SetClipsChildren(true)
    frame:EnableMouse(false)  
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })

    
    local titleBar = CreateFrame("Frame", nil, frame)
    titleBar:SetHeight(TITLE_BAR_HEIGHT)
    titleBar:SetPoint("TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", 0, 0)
    frame.titleBar = titleBar

    
    titleBar:EnableMouse(true)
    titleBar:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" then
            ToggleMinimized()
        end
    end)

    titleBar:SetScript("OnEnter", function(self)
        if not addon.db or not addon.db.settings.zoneOverlayMinimized then return end
        local tooltip = HousingCodexMapTooltip
        tooltip:SetOwner(self, "ANCHOR_CURSOR_RIGHT")
        GameTooltip_SetTitle(tooltip, addon.L["ZONE_OVERLAY_BUTTON_TOOLTIP"], COLOR_GOLD)
        GameTooltip_AddNormalLine(tooltip, addon.L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"])
        tooltip:Show()
        addon:StyleMapTooltip(tooltip)
    end)

    titleBar:SetScript("OnLeave", function()
        local tooltip = HousingCodexMapTooltip
        if tooltip:GetOwner() == titleBar then
            tooltip:Hide()
        end
    end)

    
    local titleIcon = titleBar:CreateTexture(nil, "ARTWORK")
    titleIcon:SetSize(16, 16)
    titleIcon:SetPoint("LEFT", 8, 0)
    titleIcon:SetTexture("Interface\\AddOns\\HousingCodex\\HC64")
    frame.titleIcon = titleIcon

    
    local titleText = titleBar:CreateFontString(nil, "OVERLAY")
    titleText:SetPoint("LEFT", titleIcon, "RIGHT", 6, 0)
    titleText:SetPoint("RIGHT", -28, 0)
    titleText:SetJustifyH("LEFT")
    titleText:SetWordWrap(false)
    titleText:SetFont(addon:GetFontPath(), TITLE_FONT_SIZE, "")
    addon:RegisterFontStringWithSize(titleText, "GameFontNormal", TITLE_FONT_SIZE, "")
    titleText:SetTextColor(1, 0.82, 0, 1)
    frame.titleText = titleText

    
    local toggleBtn = CreateFrame("Button", nil, titleBar)
    toggleBtn:SetSize(20, 20)
    toggleBtn:SetPoint("RIGHT", -4, 0)

    local toggleArrow = toggleBtn:CreateTexture(nil, "ARTWORK")
    toggleArrow:SetSize(12, 12)
    toggleArrow:SetPoint("CENTER")
    toggleArrow:SetAtlas("bag-arrow")
    toggleArrow:SetVertexColor(1, 0.82, 0, 1)
    frame.toggleArrow = toggleArrow

    toggleBtn:SetScript("OnClick", ToggleMinimized)

    
    local toggleHighlight = toggleBtn:CreateTexture(nil, "HIGHLIGHT")
    toggleHighlight:SetAllPoints()
    toggleHighlight:SetColorTexture(1, 1, 1, 0.1)

    frame.toggleBtn = toggleBtn

    
    contentFrame = CreateFrame("Frame", nil, frame)
    contentFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    contentFrame:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)

    
    local scrollBox = CreateFrame("Frame", nil, contentFrame, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT", 0, 0)
    scrollBox:SetPoint("BOTTOMRIGHT", -10, 0)

    local scrollBar = CreateFrame("EventFrame", nil, contentFrame, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", -1, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", -1, 0)

    local view = CreateScrollBoxListLinearView()

    
    view:SetElementExtentCalculator(function(dataIndex, elementData)
        return elementData.isHeader and HEADER_HEIGHT or ITEM_ROW_HEIGHT
    end)

    
    view:SetElementInitializer("Frame", function(row, elementData)
        if not row.initialized then
            row.initialized = true

            
            local headerArrow = row:CreateTexture(nil, "ARTWORK")
            headerArrow:SetSize(10, 10)
            headerArrow:SetPoint("LEFT", PADDING, 0)
            headerArrow:SetAtlas("bag-arrow")
            headerArrow:SetVertexColor(0.7, 0.7, 0.7, 1)
            row.headerArrow = headerArrow

            local headerText = row:CreateFontString(nil, "OVERLAY")
            headerText:SetPoint("LEFT", headerArrow, "RIGHT", 4, 0)
            headerText:SetPoint("RIGHT", -PADDING, 0)
            headerText:SetJustifyH("LEFT")
            headerText:SetFont(addon:GetFontPath(), ITEM_FONT_SIZE, "")
            addon:RegisterFontStringWithSize(headerText, "GameFontNormal", ITEM_FONT_SIZE, "")
            headerText:SetTextColor(0.7, 0.7, 0.7, 1)
            row.headerText = headerText

            
            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(ICON_SIZE, ICON_SIZE)
            icon:SetPoint("LEFT", 4, 0)
            icon:SetTexCoord(unpack(addon.CONSTANTS.ICON_CROP_COORDS))
            row.icon = icon

            local name = row:CreateFontString(nil, "OVERLAY")
            name:SetPoint("LEFT", icon, "RIGHT", 4, 0)
            name:SetPoint("RIGHT", -4, 0)
            name:SetJustifyH("LEFT")
            name:SetWordWrap(false)
            name:SetFont(addon:GetFontPath(), ITEM_FONT_SIZE, "")
            addon:RegisterFontStringWithSize(name, "GameFontNormal", ITEM_FONT_SIZE, "")
            row.name = name

            local highlight = row:CreateTexture(nil, "HIGHLIGHT")
            highlight:SetAllPoints()
            highlight:SetColorTexture(1, 1, 1, 0.08)
            row.highlight = highlight

            row:EnableMouse(true)

            
            row:SetScript("OnMouseUp", function(self, button)
                if self.isHeader then
                    if button == "LeftButton" and self.categoryKey then
                        expandedCategories[self.categoryKey] = not expandedCategories[self.categoryKey]
                        ZoneOverlay:RefreshLayout()
                    end
                else
                    if self.categoryKey ~= "vendors" or not self.sourceId then return end
                    if button == "LeftButton" then
                        PlaceVendorWaypoint(self.sourceId, self.sourceName)
                    elseif button == "RightButton" then
                        if InCombatLockdown() then
                            addon:Print(addon.L["COMBAT_LOCKDOWN_MESSAGE"])
                            return
                        end
                        addon.VendorsTab:OpenToVendor(self.sourceId)
                    end
                end
            end)

            row:SetScript("OnEnter", function(self)
                if self.isHeader or not self.recordID then return end
                ShowPreview(self, self.recordID)
                local tooltip = HousingCodexMapTooltip
                tooltip:SetOwner(self, "ANCHOR_CURSOR_RIGHT")
                local L = addon.L
                if self.categoryKey == "vendors" and self.sourceName then
                    local locationLine = self.cityName
                        and string.format(L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"], self.cityName)
                        or L["ZONE_OVERLAY_SOURCE_VENDOR"]
                    GameTooltip_SetTitle(tooltip, addon:GetLocalizedNPCName(self.sourceId, self.sourceName), COLOR_VENDOR_NAME)
                    GameTooltip_AddColoredLine(tooltip, locationLine, COLOR_DIM)
                    GameTooltip_AddBlankLineToTooltip(tooltip)
                    GameTooltip_AddInstructionLine(tooltip, L["ZONE_OVERLAY_CLICK_WAYPOINT"])
                    GameTooltip_AddInstructionLine(tooltip, L["ZONE_OVERLAY_CLICK_OPEN_HC"])
                elseif self.sourceName then
                    GameTooltip_SetTitle(tooltip, self.sourceName, COLOR_DIM)
                end
                tooltip:Show()
                addon:StyleMapTooltip(tooltip)
            end)

            row:SetScript("OnLeave", function(self)
                if self.isHeader then return end
                HidePreview()
                local tooltip = HousingCodexMapTooltip
                if tooltip:GetOwner() == self then
                    tooltip:Hide()
                end
            end)
        end

        if elementData.isHeader then
            row.headerArrow:Show()
            row.headerArrow:SetRotation(elementData.isExpanded and ARROW_EXPANDED or ARROW_COLLAPSED)
            row.headerText:SetText(elementData.label)
            row.headerText:Show()
            row.icon:Hide()
            row.name:Hide()
            row.isHeader = true
            row.categoryKey = elementData.categoryKey
        else
            row.headerArrow:Hide()
            row.headerText:Hide()
            row.icon:Show()
            row.name:Show()
            row.isHeader = false

            addon:SetIcon(row.icon, elementData.icon or FALLBACK_ICON, elementData.iconType)

            row.name:SetText(elementData.decorName or "")
            if elementData.isCollected then
                row.name:SetTextColor(0.5, 0.5, 0.5, 0.7)
            else
                row.name:SetTextColor(1, 1, 1, 1)
            end

            row.recordID = elementData.recordID
            row.sourceName = elementData.sourceName
            row.sourceId = elementData.sourceId
            row.categoryKey = elementData.categoryKey
            row.cityName = elementData.cityName
        end
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    
    scrollBar:GetBackStepper():Hide()
    scrollBar:GetForwardStepper():Hide()
    local track = scrollBar:GetTrack()
    track:ClearAllPoints()
    track:SetPoint("TOP", 0, 0)
    track:SetPoint("BOTTOM", 0, 5)

    frame.scrollBox = scrollBox
    frame.scrollBar = scrollBar

    local dp = CreateDataProvider()
    scrollBox:SetDataProvider(dp)
    frame.dataProvider = dp

    
    
    
    
    frame:SetScript("OnHide", function()
        HidePreview()
        CancelAnimation()
        lastMinimizedState = nil
    end)

    
    
    frame:Hide()

    ZoneOverlay:UpdatePosition()
    ZoneOverlay:UpdateAlpha()
end




local function EaseOutQuad(t)
    return 1 - (1 - t) * (1 - t)
end

local function Lerp(a, b, t)
    return a + (b - a) * t
end


local function ApplyLayout(w, h, tbh, ca, aa)
    curWidth, curHeight, curTitleBarHeight, curContentAlpha, curArrowAngle = w, h, tbh, ca, aa
    frame:SetSize(RoundMin(w), RoundMin(h))
    frame.titleBar:SetHeight(RoundMin(tbh))
    frame.toggleArrow:SetRotation(aa)
    contentFrame:SetAlpha(ca)
end


CancelAnimation = function()
    if not animating then return end
    animating = false
    if animDriver then animDriver:SetScript("OnUpdate", nil) end
end


local function StopAnimation()
    if not animating then return end
    CancelAnimation()
    ApplyLayout(animTargetW, animTargetH, animTargetTBH, animTargetCA, animTargetAA)
    if animTargetCA == 0 then
        contentFrame:Hide()
    end
    if pendingShowScrollBar then
        frame.scrollBar:Show()
    end
    frame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateQueued)
end

local function StartAnimation(targetW, targetH, targetTBH, targetCA, targetAA, expanding)
    
    local startW, startH, startTBH = curWidth, curHeight, curTitleBarHeight
    local startCA, startAA = curContentAlpha, curArrowAngle
    animTargetW, animTargetH, animTargetTBH = targetW, targetH, targetTBH
    animTargetCA, animTargetAA = targetCA, targetAA
    local duration = expanding and ANIM_EXPAND_DURATION or ANIM_COLLAPSE_DURATION
    local elapsed = 0
    animating = true

    
    if expanding then
        contentFrame:SetAlpha(0)
        contentFrame:Show()
    end

    
    frame.scrollBar:Hide()

    
    if not animDriver then
        animDriver = CreateFrame("Frame", nil, frame)
    end

    animDriver:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        local t = math.min(elapsed / duration, 1)
        local e = EaseOutQuad(t)

        ApplyLayout(
            Lerp(startW, animTargetW, e),
            Lerp(startH, animTargetH, e),
            Lerp(startTBH, animTargetTBH, e),
            Lerp(startCA, animTargetCA, e),
            Lerp(startAA, animTargetAA, e)
        )

        if t >= 1 then
            self:SetScript("OnUpdate", nil)
            animating = false
            
            if animTargetCA == 0 then
                contentFrame:Hide()
            end
            
            if pendingShowScrollBar then
                frame.scrollBar:Show()
            end
            frame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateQueued)
        end
    end)
end








local function HideOverlay()
    if not frame then return end
    frame:Hide()
    lastMinimizedState = nil
end

function ZoneOverlay:RefreshLayout()
    if not frame or not addon.db then return end

    local db = addon.db
    local isMinimized = db.settings.zoneOverlayMinimized
    local L = addon.L

    
    self:UpdatePosition()

    
    
    if animating and isMinimized == lastMinimizedState then
        StopAnimation()
    end

    
    if not currentMapID then
        HideOverlay()
        return
    end
    local items = addon:GetZoneDecorItems(currentMapID)
    local uncollected, total = addon:GetZoneDecorProgress(currentMapID)

    if not items or total == 0 then
        HideOverlay()
        return
    end

    
    
    
    if db.settings.showZoneOverlay and IsFrameShown(WorldMapFrame) then
        frame:Show()
    end

    
    local displayCount = uncollected
    local includeCollected = db.settings.includeCollectedVendorDecor
    if includeCollected and items.vendors then
        for _, item in ipairs(items.vendors) do
            if item.isCollected then
                displayCount = displayCount + 1
            end
        end
    end

    if displayCount == 0 then
        HideOverlay()
        return
    end

    
    frame.titleText:SetText(string.format(L["ZONE_OVERLAY_COUNT"], displayCount))

    local isBottomRight = db.settings.zoneOverlayPosition == "bottomRight"

    
    if isMinimized then
        local targetArrow = isBottomRight and ARROW_EXPANDED or ARROW_COLLAPSED
        pendingShowScrollBar = false
        if lastMinimizedState == false and IsFrameShown(frame) then
            
            StartAnimation(PANEL_WIDTH_MINIMIZED, COLLAPSED_HEIGHT, COLLAPSED_HEIGHT, 0, targetArrow, false)
        else
            
            contentFrame:Hide()
            ApplyLayout(PANEL_WIDTH_MINIMIZED, COLLAPSED_HEIGHT, COLLAPSED_HEIGHT, 0, targetArrow)
        end
        lastMinimizedState = true
        return
    end

    
    if currentMapID ~= lastCategoryMapID then
        lastCategoryMapID = currentMapID
        wipe(expandedCategories)
    end

    

    
    local sections = {}
    local function PrepareSection(sourceItems, sectionLabel, categoryKey, includeCollectedItems)
        local displayItems = {}
        local uncollectedCount = 0
        local uncollectedSources = {}  
        for _, item in ipairs(sourceItems) do
            if not item.isCollected then
                uncollectedCount = uncollectedCount + 1
                if item.sourceId then
                    uncollectedSources[item.sourceId] = true
                end
                table.insert(displayItems, item)
            elseif includeCollectedItems then
                table.insert(displayItems, item)
            end
        end
        if #displayItems == 0 then return end

        
        local sourceCount = 0
        for _ in pairs(uncollectedSources) do sourceCount = sourceCount + 1 end

        table.insert(sections, {
            label = sectionLabel,
            categoryKey = categoryKey,
            items = displayItems,
            uncollectedCount = uncollectedCount,
            uncollectedSourceCount = sourceCount,
        })
    end

    PrepareSection(items.vendors, L["ZONE_OVERLAY_VENDORS"], "vendors", includeCollected)
    PrepareSection(items.quests, L["ZONE_OVERLAY_QUESTS"], "quests", false)
    PrepareSection(items.treasures, L["ZONE_OVERLAY_TREASURE"], "treasures", false)

    
    if not next(expandedCategories) and #sections == 1 then
        expandedCategories[sections[1].categoryKey] = true
    end

    
    local flatData = {}
    for _, section in ipairs(sections) do
        local isExpanded = expandedCategories[section.categoryKey] or false
        
        local headerLabel
        if section.categoryKey == "vendors" then
            headerLabel = section.uncollectedSourceCount .. " " .. section.label
        else
            headerLabel = section.label .. " (" .. section.uncollectedCount .. ")"
        end
        table.insert(flatData, {
            isHeader = true,
            label = headerLabel,
            categoryKey = section.categoryKey,
            isExpanded = isExpanded,
        })

        if isExpanded then
            for _, item in ipairs(section.items) do
                local record = addon:GetRecord(item.recordID)
                table.insert(flatData, {
                    recordID = item.recordID,
                    decorName = item.decorName,
                    sourceName = item.sourceName,
                    sourceId = item.sourceId,
                    categoryKey = section.categoryKey,
                    icon = record and record.icon or FALLBACK_ICON,
                    iconType = record and record.iconType,
                    isCollected = item.isCollected,
                    cityName = item.cityName,
                })
            end
        end
    end

    
    local visibleHeight = 0
    for i, entry in ipairs(flatData) do
        if i > MAX_VISIBLE_ENTRIES then break end
        visibleHeight = visibleHeight + (entry.isHeader and HEADER_HEIGHT or ITEM_ROW_HEIGHT)
    end

    local targetH = TITLE_BAR_HEIGHT + visibleHeight + PADDING
    local showScrollBar = #flatData > MAX_VISIBLE_ENTRIES
    pendingShowScrollBar = showScrollBar

    
    
    contentFrame:SetHeight(visibleHeight + PADDING)
    frame.dataProvider:Flush()
    frame.dataProvider:InsertTable(flatData)

    local targetArrow = isBottomRight and ARROW_COLLAPSED or ARROW_EXPANDED
    if lastMinimizedState == true and IsFrameShown(frame) then
        
        StartAnimation(PANEL_WIDTH, targetH, TITLE_BAR_HEIGHT, 1, targetArrow, true)
    else
        
        contentFrame:Show()
        ApplyLayout(PANEL_WIDTH, targetH, TITLE_BAR_HEIGHT, 1, targetArrow)
        if showScrollBar then frame.scrollBar:Show() else frame.scrollBar:Hide() end
        frame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateQueued)
    end
    lastMinimizedState = false
end




function ZoneOverlay:UpdatePosition()
    if not frame or not addon.db then return end

    frame:ClearAllPoints()
    local pos = addon.db.settings.zoneOverlayPosition
    if pos == "bottomRight" then
        frame:SetPoint("BOTTOMRIGHT", WorldMapFrame.ScrollContainer, "BOTTOMRIGHT", -35, 5)
    else
        
        local groupID = currentMapID and C_Map.GetMapGroupID(currentMapID)
        local yOffset = groupID and -31 or -6
        frame:SetPoint("TOPLEFT", WorldMapFrame.ScrollContainer, "TOPLEFT", 7, yOffset)
    end
end

function ZoneOverlay:UpdateAlpha()
    if not frame or not addon.db then return end

    local alpha = (addon.db.settings.zoneOverlayAlpha or 0.9) * BACKDROP_ALPHA_FACTOR
    frame:SetBackdropColor(0.08, 0.08, 0.1, alpha)
    frame:SetBackdropBorderColor(0.3, 0.3, 0.3, alpha)
end

function ZoneOverlay:UpdatePreviewSize()
    if not previewFrame then return end
    local size = GetPreviewSize()
    previewFrame:SetSize(size + 8, size + 8)
    local iconSize = GetPreviewIconSize(size)
    previewFrame.icon:SetSize(iconSize, iconSize)
end












function ZoneOverlay:UpdateVisibility()
    if not frame or not addon.db then return end

    if addon.db.settings.showZoneOverlay and IsFrameShown(WorldMapFrame) then
        frame:Show()
        self:RefreshLayout()
    else
        HideOverlay()
    end
end




function ZoneOverlay:ScheduleUpdate(mapID)
    
    if mapID ~= currentMapID and addon.db then
        addon.db.settings.zoneOverlayMinimized = true
    end
    currentMapID = mapID

    
    if not addon.db or not addon.db.settings.showZoneOverlay then
        if updateTimer then
            updateTimer:Cancel()
            updateTimer = nil
        end
        return
    end

    if updateTimer then
        updateTimer:Cancel()
    end

    updateTimer = C_Timer.NewTimer(0.05, function()
        updateTimer = nil
        self:RefreshLayout()
    end)
end




local initialized = false
local waitingForWorldMap = false

local function SyncWithMap()
    if addon.db and addon.db.settings.showZoneOverlay and IsFrameShown(WorldMapFrame) then
        ScheduleMapUpdate()
    end
    ZoneOverlay:UpdateVisibility()
end

local function InitializeOverlay()
    if initialized then return end
    initialized = true

    CreateOverlayFrame()

    
    hooksecurefunc(WorldMapFrame, "OnMapChanged", ScheduleMapUpdate)

    
    
    

    
    
    
    hooksecurefunc(WorldMapFrame, "Show", function()
        C_Timer.After(0, function()
            
            
            
            if frame then
                frame:SetFrameLevel(GetOverlayFrameLevel())
            end
            SyncWithMap()
        end)
    end)

    
    
    
    hooksecurefunc(WorldMapFrame, "Hide", function()
        C_Timer.After(0, function()
            HidePreview()
            HideOverlay()
        end)
    end)

    
    addon:RegisterInternalEvent("ZONE_DECOR_CACHE_INVALIDATED", function()
        
        
        
        
        if not IsFrameShown(frame) or not IsFrameShown(WorldMapFrame) then return end
        if ownershipTimer then ownershipTimer:Cancel() end
        ownershipTimer = C_Timer.NewTimer(0.05, function()
            ownershipTimer = nil
            ZoneOverlay:RefreshLayout()
        end)
    end)

    
    
    addon:RegisterWoWEvent("PLAYER_REGEN_ENABLED", function()
        ZoneOverlay:UpdateVisibility()
    end)

    
    C_Timer.After(0, SyncWithMap)

    addon:Debug("Zone overlay initialized")
end


addon:RegisterInternalEvent("DATA_LOADED", function()
    if initialized then return end

    if WorldMapFrame and WorldMapFrame.ScrollContainer then
        InitializeOverlay()
    elseif not waitingForWorldMap then
        waitingForWorldMap = true
        local function onAddonLoaded(loadedAddon)
            if loadedAddon == "Blizzard_WorldMap" then
                waitingForWorldMap = false
                InitializeOverlay()
                addon:UnregisterWoWEvent("ADDON_LOADED", onAddonLoaded)
            end
        end
        addon:RegisterWoWEvent("ADDON_LOADED", onAddonLoaded)
    end
end)
