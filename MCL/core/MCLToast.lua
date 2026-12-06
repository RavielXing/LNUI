






local _, MCLcore = ...

MCLcore.Toast = {}
local Toast = MCLcore.Toast
local L = MCLcore.L or {}




local TOAST_WIDTH      = 300
local TOAST_HEIGHT     = 80
local TOAST_DURATION   = 6      
local TOAST_FADE_IN    = 0.4
local TOAST_FADE_OUT   = 0.8


local SOUND_COLLECTED       = "Interface\\AddOns\\MCL\\collected.ogg"
local SOUND_CATEGORY_DONE   = "Interface\\AddOns\\MCL\\category_complete.ogg"
local SOUND_SECTION_DONE    = "Interface\\AddOns\\MCL\\section_complete.ogg"


local THEME = {
    collected = {
        border      = { 0.2, 0.6, 0.9, 0.8 },
        glow        = { 0.2, 0.6, 0.9, 0.15 },
        accent      = { 0.2, 0.6, 0.9, 0.6 },
        iconBorder  = { 0.3, 0.6, 0.9, 0.8 },
        titleColor  = { 0.3, 0.85, 0.4, 1 },
        sound       = SOUND_COLLECTED,
        soundSetting = "enableCollectedSound",
    },
    category = {
        border      = { 0.55, 0.3, 0.85, 0.9 },
        glow        = { 0.5, 0.2, 0.8, 0.2 },
        accent      = { 0.55, 0.3, 0.85, 0.7 },
        iconBorder  = { 0.6, 0.35, 0.9, 0.9 },
        titleColor  = { 0.7, 0.5, 1, 1 },
        sound       = SOUND_CATEGORY_DONE,
        soundSetting = "enableCategoryCompleteSound",
    },
    section = {
        border      = { 0.9, 0.55, 0.1, 0.9 },
        glow        = { 0.9, 0.5, 0.1, 0.25 },
        accent      = { 0.9, 0.55, 0.1, 0.8 },
        iconBorder  = { 1.0, 0.6, 0.1, 1.0 },
        titleColor  = { 1.0, 0.7, 0.2, 1 },
        sound       = SOUND_SECTION_DONE,
        soundSetting = "enableSectionCompleteSound",
    },
}




local function FindMountInfo(mountID)
    
    if not MCLcore.sectionNames then return nil end

    for _, section in ipairs(MCLcore.sectionNames) do
        if section.mounts and section.mounts.categories then
            for catKey, catData in pairs(section.mounts.categories) do
                
                local lists = { catData.mounts, catData.mountID }
                for _, list in ipairs(lists) do
                    if list then
                        for _, entry in ipairs(list) do
                            local resolvedID
                            if type(entry) == "string" and entry:sub(1,1) == "m" then
                                resolvedID = tonumber(entry:sub(2))
                            else
                                
                                if MCLcore.Function and MCLcore.Function.GetMountID then
                                    resolvedID = MCLcore.Function:GetMountID(entry)
                                end
                            end
                            if resolvedID and resolvedID == mountID then
                                return section, catData
                            end
                        end
                    end
                end
            end
        end
    end
    return nil, nil
end

local function CountCategoryProgress(catData)
    if not catData then return 0, 0 end
    local total, collected = 0, 0
    local lists = { catData.mounts, catData.mountID }
    for _, list in ipairs(lists) do
        if list then
            for _, entry in ipairs(list) do
                local mId
                if type(entry) == "string" and entry:sub(1,1) == "m" then
                    mId = tonumber(entry:sub(2))
                elseif MCLcore.Function and MCLcore.Function.GetMountID then
                    mId = MCLcore.Function:GetMountID(entry)
                end
                if mId and mId > 0 then
                    
                    local faction, factionSpecific
                    if MCLcore.Function and MCLcore.Function.IsMountFactionSpecific then
                        faction, factionSpecific = MCLcore.Function.IsMountFactionSpecific(entry)
                    end
                    local allowed = true
                    if factionSpecific then
                        local pf = UnitFactionGroup("player")
                        if faction == 0 then faction = "Horde" elseif faction == 1 then faction = "Alliance" end
                        allowed = (faction == pf)
                    end
                    if allowed then
                        total = total + 1
                        if IsMountCollected and IsMountCollected(mId) then
                            collected = collected + 1
                        end
                    end
                end
            end
        end
    end
    return collected, total
end




local toastFrame

local function EnsureToastFrame()
    if toastFrame then return toastFrame end

    toastFrame = CreateFrame("Frame", "MCLToastFrame", UIParent, "BackdropTemplate")
    toastFrame:SetSize(TOAST_WIDTH, TOAST_HEIGHT)
    toastFrame:SetFrameStrata("DIALOG")
    toastFrame:SetFrameLevel(500)
    toastFrame:SetClampedToScreen(true)

    
    local pos = MCL_SETTINGS and MCL_SETTINGS.toastPosition
    if pos then
        toastFrame:ClearAllPoints()
        toastFrame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    else
        toastFrame:SetPoint("TOP", UIParent, "TOP", 0, -120)
    end

    
    toastFrame:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(toastFrame),
    })
    toastFrame:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.95))
    toastFrame:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))

    
    toastFrame.glow = toastFrame:CreateTexture(nil, "BACKGROUND", nil, -1)
    toastFrame.glow:SetPoint("TOPLEFT", -3, 3)
    toastFrame.glow:SetPoint("BOTTOMRIGHT", 3, -3)
    toastFrame.glow:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.15))

    
    toastFrame.header = CreateFrame("Frame", nil, toastFrame, "BackdropTemplate")
    toastFrame.header:SetPoint("TOPLEFT", 1, -1)
    toastFrame.header:SetPoint("TOPRIGHT", -1, -1)
    toastFrame.header:SetHeight(22)
    toastFrame.header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    toastFrame.header:SetBackdropColor(unpack(MCL_COLORS.SURFACE_WINDOW))

    
    toastFrame.accent = toastFrame:CreateTexture(nil, "OVERLAY")
    toastFrame.accent:SetHeight(1)
    toastFrame.accent:SetPoint("TOPLEFT", toastFrame.header, "BOTTOMLEFT", 0, 0)
    toastFrame.accent:SetPoint("TOPRIGHT", toastFrame.header, "BOTTOMRIGHT", 0, 0)
    toastFrame.accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.6))

    
    toastFrame.label = toastFrame.header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    toastFrame.label:SetPoint("LEFT", toastFrame.header, "LEFT", 8, 0)
    toastFrame.label:SetText("MCL")
    toastFrame.label:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    toastFrame.headerRight = toastFrame.header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    toastFrame.headerRight:SetPoint("RIGHT", toastFrame.header, "RIGHT", -8, 0)
    toastFrame.headerRight:SetText(L["Mount Collected!"])
    toastFrame.headerRight:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))

    
    toastFrame.icon = toastFrame:CreateTexture(nil, "ARTWORK")
    toastFrame.icon:SetSize(36, 36)
    toastFrame.icon:SetPoint("LEFT", toastFrame, "LEFT", 10, -12)
    toastFrame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    
    toastFrame.iconBorder = CreateFrame("Frame", nil, toastFrame, "BackdropTemplate")
    toastFrame.iconBorder:SetPoint("TOPLEFT", toastFrame.icon, "TOPLEFT", -1, 1)
    toastFrame.iconBorder:SetPoint("BOTTOMRIGHT", toastFrame.icon, "BOTTOMRIGHT", 1, -1)
    toastFrame.iconBorder:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = MCL_PixelEdge(toastFrame.iconBorder) })
    toastFrame.iconBorder:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))

    
    toastFrame.mountName = toastFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    toastFrame.mountName:SetPoint("TOPLEFT", toastFrame.icon, "TOPRIGHT", 8, 2)
    toastFrame.mountName:SetPoint("RIGHT", toastFrame, "RIGHT", -10, 0)
    toastFrame.mountName:SetJustifyH("LEFT")
    toastFrame.mountName:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))

    
    toastFrame.categoryText = toastFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    toastFrame.categoryText:SetPoint("TOPLEFT", toastFrame.mountName, "BOTTOMLEFT", 0, -3)
    toastFrame.categoryText:SetPoint("RIGHT", toastFrame, "RIGHT", -10, 0)
    toastFrame.categoryText:SetJustifyH("LEFT")
    toastFrame.categoryText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

    
    toastFrame.sectionText = toastFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    toastFrame.sectionText:SetPoint("TOPLEFT", toastFrame.categoryText, "BOTTOMLEFT", 0, -2)
    toastFrame.sectionText:SetPoint("RIGHT", toastFrame, "RIGHT", -10, 0)
    toastFrame.sectionText:SetJustifyH("LEFT")
    toastFrame.sectionText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    toastFrame:SetAlpha(0)
    toastFrame:Hide()

    
    toastFrame:EnableMouse(true)
    toastFrame:SetScript("OnMouseUp", function(self, button)
        
        if unlocked then return end

        if button == "RightButton" then
            
            Toast:DismissToast()
        elseif button == "LeftButton" then
            
            Toast:DismissToast()
            Toast:NavigateToSection(self.toastSectionName)
        end
    end)

    
    
    toastFrame.fadeIn = toastFrame:CreateAnimationGroup()
    local fadeInAlpha = toastFrame.fadeIn:CreateAnimation("Alpha")
    fadeInAlpha:SetFromAlpha(0)
    fadeInAlpha:SetToAlpha(1)
    fadeInAlpha:SetDuration(TOAST_FADE_IN)
    fadeInAlpha:SetSmoothing("OUT")
    toastFrame.fadeIn:SetScript("OnFinished", function()
        toastFrame:SetAlpha(1)
    end)

    
    toastFrame.fadeOut = toastFrame:CreateAnimationGroup()
    local fadeOutAlpha = toastFrame.fadeOut:CreateAnimation("Alpha")
    fadeOutAlpha:SetFromAlpha(1)
    fadeOutAlpha:SetToAlpha(0)
    fadeOutAlpha:SetDuration(TOAST_FADE_OUT)
    fadeOutAlpha:SetSmoothing("IN")
    toastFrame.fadeOut:SetScript("OnFinished", function()
        toastFrame:SetAlpha(0)
        toastFrame:Hide()
    end)

    return toastFrame
end




local function ApplyTheme(frame, theme)
    local t = THEME[theme] or THEME.collected
    frame:SetBackdropBorderColor(unpack(t.border))
    frame.glow:SetColorTexture(unpack(t.glow))
    frame.accent:SetColorTexture(unpack(t.accent))
    frame.iconBorder:SetBackdropBorderColor(unpack(t.iconBorder))
    frame.headerRight:SetTextColor(unpack(t.titleColor))
end




local hideTimer
local toastQueue = {}
local isShowingToast = false

local function ShowNextInQueue()
    if #toastQueue == 0 then
        isShowingToast = false
        return
    end
    isShowingToast = true
    local next = table.remove(toastQueue, 1)
    next()
end

local function DisplayToast(theme, headerText, iconTex, iconCoords, line1, line2, line3, sectionName)
    local frame = EnsureToastFrame()

    
    frame.toastSectionName = sectionName or nil

    
    ApplyTheme(frame, theme)

    
    frame.headerRight:SetText(headerText)
    frame.icon:SetTexture(iconTex or "Interface\\Icons\\INV_Misc_QuestionMark")
    if iconCoords then
        frame.icon:SetTexCoord(unpack(iconCoords))
    else
        frame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    frame.mountName:SetText(line1 or "")
    frame.categoryText:SetText(line2 or "")
    frame.sectionText:SetText(line3 or "")

    
    if frame.fadeOut:IsPlaying() then frame.fadeOut:Stop() end
    if frame.fadeIn:IsPlaying() then frame.fadeIn:Stop() end
    if hideTimer then hideTimer:Cancel(); hideTimer = nil end

    
    frame:Show()
    frame:SetAlpha(0)
    frame.fadeIn:Play()

    
    local t = THEME[theme] or THEME.collected
    if t.sound and (not MCL_SETTINGS or MCL_SETTINGS[t.soundSetting] ~= false) then
        PlaySoundFile(t.sound, "Master")
    end

    
    hideTimer = C_Timer.NewTimer(TOAST_DURATION, function()
        if frame:IsShown() and not unlocked then
            frame.fadeOut:Play()
        end
        hideTimer = nil
        
        C_Timer.After(TOAST_FADE_OUT + 0.2, ShowNextInQueue)
    end)
end

local function QueueToast(fn)
    if isShowingToast then
        table.insert(toastQueue, fn)
    else
        isShowingToast = true
        fn()
    end
end

function Toast:ShowToast(mountID)
    
    if MCL_SETTINGS and MCL_SETTINGS.enableCollectedToast == false then return end

    
    local mountName, spellID, icon = C_MountJournal.GetMountInfoByID(mountID)
    if not mountName then return end

    
    local section, catData = FindMountInfo(mountID)

    
    local catLine = ""
    local sectionLine = ""
    local catCollected, catTotal = 0, 0

    if catData then
        catCollected, catTotal = CountCategoryProgress(catData)
        local catName = catData.name or "Unknown"
        catLine = catName .. ": " .. catCollected .. "/" .. catTotal
    end

    if section then
        local stats = MCLcore.stats and MCLcore.stats[section.name]
        if stats then
            sectionLine = section.name .. ": " .. stats.collected .. "/" .. stats.total
        else
            sectionLine = section.name
        end
    end

    
    local sectionName = section and section.name or nil

    
    QueueToast(function()
        DisplayToast("collected",
            L["Mount Collected!"],
            icon, nil, mountName, catLine, sectionLine, sectionName)
    end)

    
    if catData and catTotal > 0 and catCollected >= catTotal then
        if not MCL_SETTINGS or MCL_SETTINGS.enableCategoryCompleteToast ~= false then
            local catName = catData.name or "Unknown"
            local secName = section and section.name or ""
            local secIcon = section and section.icon or nil
            QueueToast(function()
                DisplayToast("category",
                    L["Category Complete!"],
                    secIcon, { 0, 1, 0, 1 },
                    catName,
                    catTotal .. "/" .. catTotal .. " " .. (L["mounts collected"]),
                    secName, secName)
            end)
        end
    end

    
    if section then
        local stats = MCLcore.stats and MCLcore.stats[section.name]
        if stats and stats.total > 0 and stats.collected >= stats.total then
            if not MCL_SETTINGS or MCL_SETTINGS.enableSectionCompleteToast ~= false then
                local secIcon = section.icon or nil
                QueueToast(function()
                    DisplayToast("section",
                        L["Section Complete!"],
                        secIcon, { 0, 1, 0, 1 },
                        section.name,
                        stats.total .. "/" .. stats.total .. " " .. (L["mounts collected"]),
                        L["Legendary!"], section.name)
                end)
            end
        end
    end
end




local unlocked = false

function Toast:ToggleUnlock()
    local frame = EnsureToastFrame()
    unlocked = not unlocked

    if unlocked then
        
        if frame.fadeOut:IsPlaying() then frame.fadeOut:Stop() end
        if frame.fadeIn:IsPlaying() then frame.fadeIn:Stop() end
        if hideTimer then hideTimer:Cancel(); hideTimer = nil end

        frame:Show()
        frame:SetAlpha(1)
        frame.mountName:SetText(L["Drag to reposition"])
        frame.categoryText:SetText(L["Click 'Lock Toast' when done"])
        frame.sectionText:SetText("")
        frame.icon:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")
        frame.icon:SetTexCoord(0, 1, 0, 1)
        frame:SetBackdropBorderColor(MCL_SHADE("BORDER_GOLD", 1))

        
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
        frame:SetScript("OnDragStop", function(self)
            self:StopMovingOrSizing()
            
            local point, _, relPoint, x, y = self:GetPoint()
            if not MCL_SETTINGS then MCL_SETTINGS = {} end
            MCL_SETTINGS.toastPosition = { point = point, relPoint = relPoint, x = x, y = y }
        end)
    else
        
        frame:SetMovable(false)
        frame:SetScript("OnDragStart", nil)
        frame:SetScript("OnDragStop", nil)
        frame:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))

        
        local point, _, relPoint, x, y = frame:GetPoint()
        if not MCL_SETTINGS then MCL_SETTINGS = {} end
        MCL_SETTINGS.toastPosition = { point = point, relPoint = relPoint, x = x, y = y }

        
        C_Timer.After(0.5, function()
            frame.fadeOut:Play()
        end)
    end

    return unlocked
end

function Toast:IsUnlocked()
    return unlocked
end




function Toast:DismissToast()
    local frame = EnsureToastFrame()
    if frame.fadeOut:IsPlaying() then frame.fadeOut:Stop() end
    if frame.fadeIn:IsPlaying() then frame.fadeIn:Stop() end
    if hideTimer then hideTimer:Cancel(); hideTimer = nil end
    frame:SetAlpha(0)
    frame:Hide()
    
    C_Timer.After(0.15, ShowNextInQueue)
end




function Toast:NavigateToSection(sectionName)
    if not sectionName then return end

    
    
    
    if MCLcore.Frames and MCLcore.Frames.OpenMainFrame then
        MCLcore.Frames:OpenMainFrame()
    elseif MCL_mainFrame and not MCL_mainFrame:IsShown() then
        MCL_mainFrame:Show()
    end

    
    local tabs = MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.tabs
    if tabs then
        for _, tab in ipairs(tabs) do
            if tab.section and tab.section.name == sectionName then
                
                if tab:GetScript("OnClick") then
                    tab:GetScript("OnClick")(tab)
                end
                return
            end
        end
    end
end




function Toast:SetPosition(x, y)
    local frame = EnsureToastFrame()
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "TOP", x, y)
    if not MCL_SETTINGS then MCL_SETTINGS = {} end
    MCL_SETTINGS.toastPosition = { point = "TOP", relPoint = "TOP", x = x, y = y }
end

function Toast:ResetPosition()
    self:SetPosition(0, -120)
end

function Toast:CenterPosition()
    self:SetPosition(0, -120)
end

function Toast:GetPosition()
    local pos = MCL_SETTINGS and MCL_SETTINGS.toastPosition
    if pos then
        return pos.x or 0, pos.y or -120
    end
    return 0, -120
end




local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("NEW_MOUNT_ADDED")
eventFrame:SetScript("OnEvent", function(self, event, newMountID)
    if event == "NEW_MOUNT_ADDED" then
        
        C_Timer.After(0.5, function()
            
            if MCLcore.Function and MCLcore.Function.CalculateSectionStats then
                MCLcore.Function:CalculateSectionStats()
            end
            Toast:ShowToast(newMountID)
        end)
    end
end)





local ZONE_TOAST_WIDTH     = 280
local ZONE_TOAST_ROW_H     = 18
local ZONE_TOAST_PADDING   = 8
local ZONE_TOAST_DURATION  = 8
local ZONE_TOAST_FADE_IN   = 0.35
local ZONE_TOAST_FADE_OUT  = 0.6

local zoneToastFrame
local zoneToastHideTimer
local lastAlertedMapID     




local function EnsureZoneToastFrame()
    if zoneToastFrame then return zoneToastFrame end

    local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    f:SetSize(ZONE_TOAST_WIDTH, 60)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(450)
    f:SetClampedToScreen(true)

    
    local pos = MCL_SETTINGS and MCL_SETTINGS.toastPosition
    if pos then
        f:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    else
        f:SetPoint("TOP", UIParent, "TOP", 0, -120)
    end

    f:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f),
    })
    f:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.95))
    f:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))

    
    f.header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.header:SetPoint("TOPLEFT", 1, -1)
    f.header:SetPoint("TOPRIGHT", -1, -1)
    f.header:SetHeight(20)
    f.header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    f.header:SetBackdropColor(unpack(MCL_COLORS.SURFACE_WINDOW))

    
    f.accent = f:CreateTexture(nil, "OVERLAY")
    f.accent:SetHeight(1)
    f.accent:SetPoint("TOPLEFT", f.header, "BOTTOMLEFT")
    f.accent:SetPoint("TOPRIGHT", f.header, "BOTTOMRIGHT")
    f.accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.6))

    
    f.label = f.header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.label:SetPoint("LEFT", f.header, "LEFT", 8, 0)
    f.label:SetText("MCL")
    f.label:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    f.zoneName = f.header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.zoneName:SetPoint("RIGHT", f.header, "RIGHT", -8, 0)
    f.zoneName:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    f.rows = {}

    
    f.fadeIn = f:CreateAnimationGroup()
    local fin = f.fadeIn:CreateAnimation("Alpha")
    fin:SetFromAlpha(0); fin:SetToAlpha(1); fin:SetDuration(ZONE_TOAST_FADE_IN); fin:SetSmoothing("OUT")
    f.fadeIn:SetScript("OnFinished", function() f:SetAlpha(1) end)

    f.fadeOut = f:CreateAnimationGroup()
    local fout = f.fadeOut:CreateAnimation("Alpha")
    fout:SetFromAlpha(1); fout:SetToAlpha(0); fout:SetDuration(ZONE_TOAST_FADE_OUT); fout:SetSmoothing("IN")
    f.fadeOut:SetScript("OnFinished", function() f:SetAlpha(0); f:Hide() end)

    
    f:EnableMouse(true)
    f:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            Toast:DismissZoneToast()
        elseif button == "LeftButton" then
            
            Toast:DismissZoneToast()
            Toast:NavigateToSection("Current Zone")
        end
    end)

    f:SetAlpha(0)
    f:Hide()
    zoneToastFrame = f
    return f
end




function Toast:DismissZoneToast()
    if not zoneToastFrame then return end
    if zoneToastFrame.fadeOut:IsPlaying() then zoneToastFrame.fadeOut:Stop() end
    if zoneToastFrame.fadeIn:IsPlaying() then zoneToastFrame.fadeIn:Stop() end
    if zoneToastHideTimer then zoneToastHideTimer:Cancel(); zoneToastHideTimer = nil end
    zoneToastFrame:SetAlpha(0)
    zoneToastFrame:Hide()
end




function Toast:ShowZoneAlert(mapID)
    if not MCL_SETTINGS or MCL_SETTINGS.enableZoneToast ~= true then return end
    if not MCL_GUIDE or not MCL_GUIDE.zoneMounts then return end

    local spellIds = MCL_GUIDE.zoneMounts[mapID]
    if not spellIds or #spellIds == 0 then return end

    
    local guideLookup = MCL_GUIDE.mountLookup or {}
    local uncollected = {}
    local unobtainable = MCL_GUIDE.unobtainableSpells or {}
    for _, sid in ipairs(spellIds) do
        local info = guideLookup[sid]
        if info and info.mountID then
            local mName, _, mIcon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(info.mountID)
            
            
            
            
            local unavailable = MCL_GUIDE.IsUnavailableOnChar
                and MCL_GUIDE:IsUnavailableOnChar(info.mountID)
            if mName and not isCollected and not unobtainable[sid] and not unavailable then
                local methodText = (MCL_GUIDE.GetMethodText and MCL_GUIDE:GetMethodText(info.method)) or info.method or "Unknown"
                table.insert(uncollected, {
                    name   = mName,
                    icon   = mIcon,
                    chance = info.chance,
                    method = methodText,
                })
            end
        end
    end

    if #uncollected == 0 then return end

    
    table.sort(uncollected, function(a, b) return (a.chance or 0) > (b.chance or 0) end)

    
    local displayMax = 5
    local overflow = #uncollected - displayMax

    local f = EnsureZoneToastFrame()

    
    for _, row in ipairs(f.rows) do row:Hide(); row:SetParent(nil) end
    f.rows = {}

    
    local mapInfo = C_Map.GetMapInfo(mapID)
    f.zoneName:SetText(mapInfo and mapInfo.name or "")

    
    local yOff = -24  
    for i = 1, math.min(#uncollected, displayMax) do
        local m = uncollected[i]

        local row = CreateFrame("Frame", nil, f)
        row:SetSize(ZONE_TOAST_WIDTH - 16, ZONE_TOAST_ROW_H)
        row:SetPoint("TOPLEFT", f, "TOPLEFT", 8, yOff)

        
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(14, 14)
        row.icon:SetPoint("LEFT", 0, 0)
        row.icon:SetTexture(m.icon)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
        row.name:SetText(m.name)
        row.name:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))

        
        if m.chance and m.chance > 0 then
            local pct = 100 / m.chance
            local pctStr
            if pct >= 1 then
                pctStr = string.format("1/%d", m.chance)
            elseif pct >= 0.1 then
                pctStr = string.format("1/%d (%.1f%%)", m.chance, pct)
            else
                pctStr = string.format("1/%d (%.2f%%)", m.chance, pct)
            end
            row.chance = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.chance:SetPoint("RIGHT", row, "RIGHT", 0, 0)
            
            local r, g, b
            if pct >= 10 then r, g, b = 0.3, 0.9, 0.3
            elseif pct >= 1 then r, g, b = 1, 0.85, 0.2
            elseif pct >= 0.1 then r, g, b = 1, 0.5, 0.15
            else r, g, b = 1, 0.25, 0.25 end
            row.chance:SetTextColor(r, g, b, 1)
            row.chance:SetText(pctStr)
            
            row.name:SetPoint("RIGHT", row.chance, "LEFT", -4, 0)
        end

        table.insert(f.rows, row)
        yOff = yOff - ZONE_TOAST_ROW_H
    end

    
    if overflow > 0 then
        local moreRow = CreateFrame("Frame", nil, f)
        moreRow:SetSize(ZONE_TOAST_WIDTH - 16, ZONE_TOAST_ROW_H)
        moreRow:SetPoint("TOPLEFT", f, "TOPLEFT", 8, yOff)
        moreRow.text = moreRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        moreRow.text:SetPoint("LEFT", 0, 0)
        moreRow.text:SetText(string.format("... +%d %s", overflow, L["more"]))
        moreRow.text:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        table.insert(f.rows, moreRow)
        yOff = yOff - ZONE_TOAST_ROW_H
    end

    
    local totalH = math.abs(yOff) + ZONE_TOAST_PADDING
    f:SetHeight(totalH)

    
    if f.fadeOut:IsPlaying() then f.fadeOut:Stop() end
    if f.fadeIn:IsPlaying() then f.fadeIn:Stop() end
    if zoneToastHideTimer then zoneToastHideTimer:Cancel(); zoneToastHideTimer = nil end

    
    f:Show()
    f:SetAlpha(0)
    f.fadeIn:Play()

    
    zoneToastHideTimer = C_Timer.NewTimer(ZONE_TOAST_DURATION, function()
        if f:IsShown() then f.fadeOut:Play() end
        zoneToastHideTimer = nil
    end)
end




local zoneAlertFrame = CreateFrame("Frame")
zoneAlertFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
zoneAlertFrame:SetScript("OnEvent", function()
    
    C_Timer.After(0.8, function()
        local mapID = C_Map.GetBestMapForUnit("player")
        if not mapID or mapID == lastAlertedMapID then return end
        lastAlertedMapID = mapID
        Toast:ShowZoneAlert(mapID)
    end)
end)














local READY_HEIGHT = 24
local READY_DWELL  = 3       
local readyFrame

local function EnsureReadyFrame()
    if readyFrame then return readyFrame end

    local f = CreateFrame("Button", "MCL_ReadyToast", UIParent)
    f:SetHeight(READY_HEIGHT)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -16)
    f:SetFrameStrata("HIGH")
    f:SetAlpha(0)
    f:Hide()

    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(14, 14)
    f.icon:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.icon:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")
    f.icon:SetAlpha(0.8)

    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.text:SetPoint("LEFT", f.icon, "RIGHT", 6, 0)
    f.text:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    f.fadeOut = f:CreateAnimationGroup()
    local ao = f.fadeOut:CreateAnimation("Alpha")
    ao:SetFromAlpha(1); ao:SetToAlpha(0); ao:SetDuration(0.6)
    f.fadeOut:SetScript("OnFinished", function()
        f:SetAlpha(0)
        f:Hide()
    end)

    
    
    f:SetScript("OnEnter", function(self)
        self.text:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    end)
    f:SetScript("OnLeave", function(self)
        self.text:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    end)

    f:RegisterForClicks("AnyUp")
    f:SetScript("OnClick", function(self)
        self.dwell = nil
        self:Hide()
        if MCLcore.Frames and MCLcore.Frames.OpenMainFrame then
            MCLcore.Frames:OpenMainFrame()
        end
    end)

    readyFrame = f
    return f
end

function Toast:ShowReady()
    
    if not (MCL_SETTINGS and MCL_SETTINGS.showReadyToast) then return end

    local f = EnsureReadyFrame()
    f.text:SetText(L["MCL is ready"])
    
    
    f:SetWidth(14 + 6 + f.text:GetStringWidth())

    if f.fadeOut:IsPlaying() then f.fadeOut:Stop() end
    f:SetAlpha(1)
    f:Show()

    
    
    f.dwell = (f.dwell or 0) + 1
    local mine = f.dwell
    C_Timer.After(READY_DWELL, function()
        if f.dwell ~= mine or not f:IsShown() then return end
        if MCLcore.Anim and MCLcore.Anim.IsEnabled and not MCLcore.Anim:IsEnabled() then
            f:SetAlpha(0)
            f:Hide()
        else
            f.fadeOut:Play()
        end
    end)
end
