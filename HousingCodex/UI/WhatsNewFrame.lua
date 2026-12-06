




local _, addon = ...

local L = addon.L
local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS
local WN = CONSTS.WHATSNEW

local BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
}

addon.WhatsNew = {}
local WhatsNew = addon.WhatsNew


WhatsNew.frame = nil
WhatsNew.currentVariant = nil  
WhatsNew.featureEntries = {}
WhatsNew.selectedIndex = nil
WhatsNew.checkboxChecked = false


local twDriver          
local twFullText = ""   
local twDescFS          
local twElapsed = 0     
local twActive = false  
local TW_CHARS_PER_SEC = 40
local StopTypewriter    
local StartTypewriter






local function ParseVersion(versionStr)
    if not versionStr then return nil end
    local parts = {}
    for num in versionStr:gmatch("(%d+)") do
        parts[#parts + 1] = tonumber(num)
    end
    if #parts < 3 then return nil end
    return parts
end


local function IsNewerVersion(verA, verB)
    local a = ParseVersion(verA)
    local b = ParseVersion(verB)
    if not a or not b then return false end
    for i = 1, 3 do
        if a[i] > b[i] then return true end
        if a[i] < b[i] then return false end
    end
    return false
end


local function GetFeaturesForUpdate(lastSeenVersion)
    local features = {}

    for _, versionData in ipairs(addon.WhatsNewVersions) do
        if not lastSeenVersion or IsNewerVersion(versionData.version, lastSeenVersion) then
            for _, feature in ipairs(versionData.features) do
                features[#features + 1] = feature
            end
        end
    end

    return features
end








function WhatsNew:ShouldShow()
    local wn = addon.db and addon.db.whatsNew
    if wn and not wn.hasSeenWelcome then
        return "welcome"
    end
    return nil
end





function WhatsNew:EnsureFrame()
    if self.frame then return self.frame end

    local frame = CreateFrame("Frame", "HousingCodexWhatsNewFrame", UIParent, "BackdropTemplate")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:Hide()

    frame:SetBackdrop(BACKDROP)
    frame:SetBackdropColor(0, 0, 0, 0.95)
    frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)

    
    frame:SetScript("OnKeyDown", function(f, key)
        if key == "ESCAPE" then
            f:SetPropagateKeyboardInput(false)
            WhatsNew:Close()
        else
            f:SetPropagateKeyboardInput(true)
        end
    end)
    frame:EnableKeyboard(true)

    
    
    frame:SetScript("OnHide", function()
        StopTypewriter()
        if WhatsNew.currentVariant == "welcome" and addon.db and addon.db.whatsNew then
            addon.db.whatsNew.hasSeenWelcome = true
        end
    end)

    tinsert(UISpecialFrames, "HousingCodexWhatsNewFrame")

    self.frame = frame
    return frame
end





local function CreateHeader(frame)
    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 3, -3)
    header:SetPoint("TOPRIGHT", -3, -3)
    header:SetHeight(WN.HEADER_HEIGHT)

    
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    local bg = header:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.08, 0.08, 0.1, 0.95)

    
    local icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(48, 48)
    icon:SetPoint("LEFT", 14, 0)
    icon:SetTexture("Interface\\AddOns\\HousingCodex\\HC")
    frame.headerIcon = icon

    
    local title = addon:CreateFontString(header, "OVERLAY", "GameFont_Gigantic") 
    title:SetPoint("LEFT", icon, "RIGHT", 14, 0)
    title:SetTextColor(0.9, 0.85, 0.5, 1)
    frame.headerTitle = title

    
    local closeBtn = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", header, "TOPRIGHT", 0, 0)
    closeBtn:SetScript("OnClick", function()
        WhatsNew:Close()
    end)

    
    local subtitle = addon:CreateFontString(header, "OVERLAY", "GameFontNormalLarge")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
    subtitle:SetPoint("RIGHT", header, "RIGHT", -12, 0)
    subtitle:SetJustifyH("RIGHT")
    subtitle:SetTextColor(0.7, 0.7, 0.7, 1)
    subtitle:Hide()
    frame.headerSubtitle = subtitle

    return header
end





local function CreateFeatureEntry(parent, index, feature)
    local entry = CreateFrame("Frame", nil, parent)
    entry:SetHeight(1)  

    
    local accent = entry:CreateTexture(nil, "ARTWORK")
    accent:SetWidth(WN.ACCENT_BAR_WIDTH)
    accent:SetPoint("TOPLEFT", 0, 0)
    accent:SetPoint("BOTTOMLEFT", 0, 0)
    accent:SetColorTexture(unpack(COLORS.GOLD))
    accent:Hide()
    entry.accent = accent

    
    local hoverBg = entry:CreateTexture(nil, "BACKGROUND")
    hoverBg:SetAllPoints()
    hoverBg:SetColorTexture(0.1, 0.1, 0.12, 0)
    entry.hoverBg = hoverBg

    
    local title = addon:CreateFontString(entry, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", WN.ACCENT_BAR_WIDTH + WN.ENTRY_PADDING, -WN.ENTRY_PADDING)
    title:SetPoint("RIGHT", -WN.ENTRY_PADDING, 0)
    title:SetJustifyH("LEFT")
    title:SetText(L[feature.titleKey] or feature.titleKey)
    title:SetTextColor(unpack(COLORS.GOLD))
    entry.title = title

    
    local desc = addon:CreateFontString(entry, "OVERLAY", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    desc:SetPoint("RIGHT", -WN.ENTRY_PADDING, 0)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    local descText = L[feature.descKey] or feature.descKey
    desc:SetText(descText)
    desc:SetTextColor(0.9, 0.9, 0.9, 1)
    entry.desc = desc
    entry.descText = descText

    
    entry:EnableMouse(true)
    entry:SetScript("OnEnter", function()
        if WhatsNew.selectedIndex ~= index then
            hoverBg:SetColorTexture(0.1, 0.1, 0.12, 0.6)
        end
        WhatsNew:SelectFeature(index)
    end)

    entry:SetScript("OnLeave", function()
        if WhatsNew.selectedIndex ~= index then
            hoverBg:SetColorTexture(0.1, 0.1, 0.12, 0)
        end
    end)

    return entry
end


local function LayoutFeatureEntry(entry)
    local titleH = entry.title:GetStringHeight() or 14
    local descH = entry.desc:GetStringHeight() or 14
    local totalH = WN.ENTRY_PADDING + titleH + 4 + descH + WN.ENTRY_PADDING
    entry:SetHeight(totalH)
    return totalH
end





local function CreateWelcomeFeatureGrid(parent)
    local features = addon.WelcomeFeatures
    if not features then return end

    local entries = {}
    local COLUMNS = 3
    local ROWS = 2

    
    local parentWidth = WN.WELCOME_WIDTH - 12 
    local cardGap = 16
    local colWidth = (parentWidth - (cardGap * (COLUMNS + 1))) / COLUMNS
    local cardHeight = 139

    
    local startY = -32
    local startX = cardGap

    for i, feature in ipairs(features) do
        if i > COLUMNS * ROWS then break end

        local col = (i - 1) % COLUMNS
        local row = math.floor((i - 1) / COLUMNS)

        local colX = startX + (col * (colWidth + cardGap))
        local rowY = startY - (row * (cardHeight + cardGap))

        local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        card:SetSize(colWidth, cardHeight)
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", colX, rowY)

        card:SetBackdrop(CONSTS.PANEL_BACKDROP)
        card:SetBackdropColor(0.12, 0.12, 0.14, 0.95)
        card:SetBackdropBorderColor(0.25, 0.25, 0.25, 1)

        
        local accent = card:CreateTexture(nil, "OVERLAY")
        accent:SetPoint("TOPLEFT", 4, -4)
        accent:SetPoint("TOPRIGHT", -4, -4)
        accent:SetHeight(4)
        accent:SetColorTexture(unpack(COLORS.GOLD))
        accent:SetAlpha(0.15)
        card.accent = accent

        
        local title = addon:CreateFontString(card, "OVERLAY", "GameFontNormalLarge")
        addon:SetFontSize(title, 17)
        title:SetPoint("TOPLEFT", 14, -16)
        title:SetPoint("RIGHT", -14, 0)
        title:SetJustifyH("LEFT")
        title:SetText(L[feature.titleKey] or feature.titleKey)
        title:SetTextColor(unpack(COLORS.GOLD))

        
        local desc = addon:CreateFontString(card, "OVERLAY", "GameFontHighlight")
        addon:SetFontSize(desc, 15)
        desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
        desc:SetPoint("BOTTOMRIGHT", -14, 10)
        desc:SetJustifyH("LEFT")
        desc:SetJustifyV("TOP")
        desc:SetWordWrap(true)
        local descText = L[feature.descKey] or feature.descKey
        desc:SetText(descText)
        desc:SetTextColor(0.75, 0.75, 0.75, 1)
        card.desc = desc
        card.descText = descText

        card:EnableMouse(true)
        card:SetScript("OnEnter", function()
            card:SetBackdropColor(0.18, 0.18, 0.20, 1)
            card:SetBackdropBorderColor(unpack(COLORS.GOLD))
            StartTypewriter(card.desc, card.descText)
        end)
        card:SetScript("OnLeave", function()
            card:SetBackdropColor(0.12, 0.12, 0.14, 0.95)
            card:SetBackdropBorderColor(0.25, 0.25, 0.25, 1)
            
            StopTypewriter()
        end)

        entries[#entries + 1] = card
    end

    
    
    local SWEEP_DURATION = 4.0   
    local SWEEP_PAUSE = 1.5      
    local SWEEP_TOTAL = SWEEP_DURATION + SWEEP_PAUSE
    local CARD_COUNT = #entries
    local MIN_ALPHA = 0.15
    local MAX_ALPHA = 0.9

    local sweepDriver = CreateFrame("Frame", nil, parent)
    sweepDriver.elapsed = 0
    sweepDriver:SetScript("OnUpdate", function(_, dt)
        sweepDriver.elapsed = sweepDriver.elapsed + dt
        local t = sweepDriver.elapsed % SWEEP_TOTAL
        if t > SWEEP_DURATION then
            
            for _, card in ipairs(entries) do
                card.accent:SetAlpha(MIN_ALPHA)
            end
            return
        end

        
        local sweepPos = (t / SWEEP_DURATION) * CARD_COUNT

        for idx, card in ipairs(entries) do
            
            local cardCenter = (idx - 1) + 0.5
            local dist = math.abs(sweepPos - cardCenter)
            
            local glow
            if dist < 0.6 then
                glow = 1.0
            elseif dist < 1.2 then
                glow = 1.0 - ((dist - 0.6) / 0.6)
            else
                glow = 0
            end
            card.accent:SetAlpha(MIN_ALPHA + (MAX_ALPHA - MIN_ALPHA) * glow)
        end
    end)

    return sweepDriver
end





local function CreateFooter(frame, variant)
    local footer = CreateFrame("Frame", nil, frame)
    footer:SetPoint("BOTTOMLEFT", 3, 3)
    footer:SetPoint("BOTTOMRIGHT", -3, 3)
    footer:SetHeight(WN.FOOTER_HEIGHT)

    local bg = footer:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.06, 0.08, 0.95)

    
    local border = footer:CreateTexture(nil, "ARTWORK")
    border:SetHeight(1)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetPoint("TOPRIGHT", 0, 0)
    border:SetColorTexture(0.25, 0.25, 0.25, 1)

    if variant == "whatsnew" then
        
        local check = CreateFrame("CheckButton", nil, footer, "UICheckButtonTemplate")
        check:SetPoint("LEFT", 12, 0)
        check:SetSize(22, 22)
        check.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
        addon:RegisterFontString(check.Text, "GameFontNormalSmall")
        check.Text:SetText(string.format(L["WHATSNEW_DONT_SHOW"], addon.version))
        check.Text:SetTextColor(0.7, 0.7, 0.7, 1)
        check:SetScript("OnClick", function(self)
            WhatsNew.checkboxChecked = self:GetChecked()
        end)

        
        local btn = CreateFrame("Button", nil, footer, "UIPanelButtonTemplate")
        btn:SetPoint("RIGHT", -14, 0)
        btn:SetSize(180, 28)
        btn:SetText(L["WHATSNEW_EXPLORE"])
        addon:RegisterButtonFont(btn, "GameFontNormal")
        btn:SetScript("OnClick", function()
            WhatsNew:OnExploreClick()
        end)
    else
        
        local btn = CreateFrame("Button", nil, footer, "UIPanelButtonTemplate")
        btn:SetPoint("CENTER", 0, 0)
        btn:SetSize(180, 32)
        btn:SetText(L["WELCOME_START"])
        addon:RegisterButtonFont(btn, "GameFontNormal")
        btn:SetScript("OnClick", function()
            WhatsNew:OnStartExploringClick()
        end)
    end

    return footer
end





local function CreateQuickSetupRow(contentArea)
    local setupRow = CreateFrame("Frame", nil, contentArea, "BackdropTemplate")
    setupRow:SetPoint("BOTTOMLEFT", 12, 10)
    setupRow:SetPoint("BOTTOMRIGHT", -12, 10)
    setupRow:SetHeight(60)

    
    setupRow:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    setupRow:SetBackdropColor(unpack(COLORS.ROW_BG))
    setupRow:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.5)

    
    local centerHarness = CreateFrame("Frame", nil, setupRow)
    centerHarness:SetSize(WN.WELCOME_WIDTH - 60, 40)
    centerHarness:SetPoint("CENTER", 0, 0)

    
    local gearIcon = centerHarness:CreateTexture(nil, "ARTWORK")
    gearIcon:SetSize(22, 22)
    gearIcon:SetPoint("LEFT", 0, 0)
    gearIcon:SetAtlas("QuestNormal")
    gearIcon:SetVertexColor(unpack(COLORS.GOLD))

    local label = addon:CreateFontString(centerHarness, "OVERLAY", "GameFontNormalLarge")
    label:SetPoint("LEFT", gearIcon, "RIGHT", 6, 0)
    label:SetText(L["WELCOME_QUICK_SETUP"])
    label:SetTextColor(unpack(COLORS.GOLD))

    
    local div1 = centerHarness:CreateTexture(nil, "ARTWORK")
    div1:SetSize(1, 40)
    div1:SetPoint("LEFT", label, "RIGHT", 20, 0)
    div1:SetColorTexture(0.3, 0.3, 0.3, 1)

    
    local instruction = addon:CreateFontString(centerHarness, "OVERLAY", "GameFontHighlight")
    instruction:SetPoint("LEFT", div1, "RIGHT", 20, 0)
    instruction:SetPoint("RIGHT", centerHarness, "RIGHT", 0, 0)
    instruction:SetJustifyH("LEFT")
    instruction:SetText(string.format(
        L["WELCOME_OPEN_INSTRUCTION"],
        "|cFFFFD100/hc|r",
        "|cFFFFD100" .. L["WELCOME_KEYBIND_LABEL"] .. "|r"
    ))
    instruction:SetTextColor(0.8, 0.8, 0.8, 1)

    return setupRow
end






local function ReleaseChild(child)
    addon:UnregisterFontStrings(child)
    child:Hide()
    child:SetParent(nil)
end


local function GetWhatsNewXOffset()
    return -(GetScreenWidth() * 0.12)
end

function WhatsNew:Build(variant)
    local frame = self:EnsureFrame()
    frame:Hide()

    
    if self.header then ReleaseChild(self.header); self.header = nil end
    if self.footer then ReleaseChild(self.footer); self.footer = nil end
    if self.sweepDriver then
        self.sweepDriver:SetScript("OnUpdate", nil)
        self.sweepDriver = nil
    end
    StopTypewriter()
    if self.contentArea then ReleaseChild(self.contentArea); self.contentArea = nil end

    
    self.currentVariant = variant
    self.featureEntries = {}
    self.selectedIndex = nil
    self.checkboxChecked = false

    
    frame:ClearAllPoints()
    if variant == "welcome" then
        frame:SetSize(WN.WELCOME_WIDTH, WN.WELCOME_HEIGHT)
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    else
        frame:SetSize(WN.WIDTH, WN.HEIGHT)
        local offset = GetWhatsNewXOffset()
        frame:SetPoint("CENTER", UIParent, "CENTER", offset, 30)
    end

    
    local header = CreateHeader(frame)
    self.header = header

    if variant == "welcome" then
        header:SetHeight(82)
        frame.headerIcon:SetPoint("LEFT", 14, 12)
        frame.headerTitle:SetPoint("LEFT", frame.headerIcon, "RIGHT", 14, 0)
        frame.headerTitle:SetText(L["WELCOME_TITLE"])
        frame.headerSubtitle:SetText(L["WELCOME_SUBTITLE"])
        frame.headerSubtitle:Show()
    else
        frame.headerTitle:SetText(L["WHATSNEW_TITLE"])
        frame.headerSubtitle:Hide()
    end

    
    self.footer = CreateFooter(frame, variant)

    
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -8)
    content:SetPoint("BOTTOMRIGHT", -3, 3 + WN.FOOTER_HEIGHT)
    self.contentArea = content

    if variant == "whatsnew" then
        self:BuildWhatsNewContent(content)
    else
        self:BuildWelcomeContent(content)
    end
end

function WhatsNew:BuildWhatsNewContent(content)
    local features = GetFeaturesForUpdate(
        addon.db and addon.db.whatsNew and addon.db.whatsNew.lastSeenVersion
    )

    
    if #features == 0 and addon.WhatsNewVersions[1] then
        features = addon.WhatsNewVersions[1].features
    end

    
    local featureList = CreateFrame("Frame", nil, content)
    featureList:SetPoint("TOPLEFT", 0, 0)
    featureList:SetPoint("BOTTOMRIGHT", 0, 0)

    
    local yOffset = -8

    for i, feature in ipairs(features) do
        local entry = CreateFeatureEntry(featureList, i, feature)
        entry:SetPoint("TOPLEFT", WN.ENTRY_PADDING, yOffset)
        entry:SetPoint("RIGHT", featureList, "RIGHT", -WN.ENTRY_PADDING, 0)

        
        self.featureEntries[i] = { entry = entry }
    end

    
    
    C_Timer.After(0, function()
        if not self.frame or not self.frame:IsShown() then return end
        local y = -8
        for i, data in ipairs(self.featureEntries) do
            data.entry:ClearAllPoints()
            data.entry:SetPoint("TOPLEFT", featureList, "TOPLEFT", WN.ENTRY_PADDING, y)
            data.entry:SetPoint("RIGHT", featureList, "RIGHT", -WN.ENTRY_PADDING, 0)
            local h = LayoutFeatureEntry(data.entry)
            y = y - h - WN.ENTRY_SPACING
        end

        
        if #self.featureEntries > 0 then
            self:SelectFeature(1)
        end
    end)

end

function WhatsNew:BuildWelcomeContent(content)
    
    self.sweepDriver = CreateWelcomeFeatureGrid(content)

    
    CreateQuickSetupRow(content)
end





StopTypewriter = function()
    if twDriver then
        twDriver:SetScript("OnUpdate", nil)
    end
    if twActive and twDescFS then
        twDescFS:SetText(twFullText)
    end
    twActive = false
    twDescFS = nil
    twFullText = ""
    twElapsed = 0
end

local function TypewriterOnUpdate(_, dt)
    if not twActive or not twDescFS then
        StopTypewriter()
        return
    end

    twElapsed = twElapsed + dt
    local charCount = math.floor(twElapsed * TW_CHARS_PER_SEC)

    if charCount >= #twFullText then
        twDescFS:SetText(twFullText)
        twActive = false
        twDriver:SetScript("OnUpdate", nil)
        return
    end

    twDescFS:SetText(twFullText:sub(1, charCount))
end

StartTypewriter = function(descFontString, fullText)
    StopTypewriter()

    if not fullText or fullText == "" then return end

    
    if not twDriver then
        twDriver = CreateFrame("Frame", nil, UIParent)
    end

    twDescFS = descFontString
    twFullText = fullText
    twElapsed = 0
    twActive = true

    
    twDescFS:SetText("")
    twDriver:SetScript("OnUpdate", TypewriterOnUpdate)
end





function WhatsNew:SelectFeature(index)
    
    if self.selectedIndex == index then return end

    if self.selectedIndex and self.featureEntries[self.selectedIndex] then
        local prev = self.featureEntries[self.selectedIndex].entry
        prev.accent:Hide()
        prev.hoverBg:SetColorTexture(0.1, 0.1, 0.12, 0)
        prev.desc:SetText(prev.descText)
    end

    self.selectedIndex = index

    
    if index and self.featureEntries[index] then
        local current = self.featureEntries[index].entry
        current.accent:Show()
        current.hoverBg:SetColorTexture(0.1, 0.1, 0.12, 0.6)

        
        StartTypewriter(current.desc, current.descText)
    end
end





local function CreateFadeInAnimation(frame)
    local ag = frame:CreateAnimationGroup()

    local alpha = ag:CreateAnimation("Alpha")
    alpha:SetFromAlpha(0)
    alpha:SetToAlpha(1)
    alpha:SetDuration(WN.ANIM_FADE_IN)
    alpha:SetSmoothing("OUT")

    local translate = ag:CreateAnimation("Translation")
    translate:SetOffset(0, -WN.ANIM_SLIDE_OFFSET)
    translate:SetDuration(WN.ANIM_FADE_IN)
    translate:SetSmoothing("OUT")

    ag:SetToFinalAlpha(true)

    
    
    ag:SetScript("OnFinished", function()
        frame:ClearAllPoints()
        if WhatsNew.currentVariant == "welcome" then
            frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        else
            local xOff = GetWhatsNewXOffset()
            frame:SetPoint("CENTER", UIParent, "CENTER", xOff, 0)
        end
    end)

    return ag
end

local function CreateFadeOutAnimation(frame)
    local ag = frame:CreateAnimationGroup()

    local alpha = ag:CreateAnimation("Alpha")
    alpha:SetFromAlpha(1)
    alpha:SetToAlpha(0)
    alpha:SetDuration(WN.ANIM_FADE_OUT)
    alpha:SetSmoothing("IN")

    ag:SetToFinalAlpha(true)
    ag:SetScript("OnFinished", function()
        frame:Hide()
    end)

    return ag
end





local combatDeferFrame = CreateFrame("Frame")
combatDeferFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    local pending = WhatsNew.pendingShow
    WhatsNew.pendingShow = nil
    WhatsNew:Show(pending)
end)

function WhatsNew:Show(variant)
    variant = variant or "whatsnew"

    if InCombatLockdown() then
        self.pendingShow = variant
        combatDeferFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        addon:Debug("WhatsNew deferred until combat ends: " .. variant)
        return
    end

    
    if variant == self.currentVariant and self.header then
        self.checkboxChecked = false
    else
        self:Build(variant)
    end

    
    self.frame:SetAlpha(0)
    self.frame:Show()

    
    if not self.frame.fadeIn then
        self.frame.fadeIn = CreateFadeInAnimation(self.frame)
    end
    self.frame.fadeIn:Stop()
    self.frame.fadeIn:Play()

    addon:Debug("WhatsNew shown: " .. variant)
end

function WhatsNew:Close()
    if not self.frame or not self.frame:IsShown() then return end

    StopTypewriter()

    
    self:SaveDismissState()

    
    if not self.frame.fadeOut then
        self.frame.fadeOut = CreateFadeOutAnimation(self.frame)
    end
    self.frame.fadeOut:Stop()
    self.frame.fadeOut:Play()
end

function WhatsNew:SaveDismissState()
    if not addon.db or not addon.db.whatsNew then return end
    local wn = addon.db.whatsNew

    if self.currentVariant == "welcome" then
        
        wn.hasSeenWelcome = true
        wn.lastSeenVersion = addon.version
        wn.dismissCount = 0
        wn.dontShowForVersion = nil
        return
    end

    
    if self.checkboxChecked then
        
        wn.dontShowForVersion = addon.version
        wn.lastSeenVersion = addon.version
    else
        
        wn.dismissCount = (wn.dismissCount or 0) + 1
        if wn.dismissCount >= WN.MAX_DISMISS_COUNT then
            
            wn.lastSeenVersion = addon.version
        end
    end
end

function WhatsNew:OnExploreClick()
    if not addon.db or not addon.db.whatsNew then return end

    
    addon.db.whatsNew.lastSeenVersion = addon.version
    addon.db.whatsNew.dontShowForVersion = addon.version

    
    if self.frame then
        self.frame:Hide()
    end

    
    if addon.MainFrame then
        addon.MainFrame:Show()
        if addon.Tabs then
            addon.Tabs:SelectTab("PROGRESS")
        end
    end
end

function WhatsNew:OnStartExploringClick()
    if not addon.db or not addon.db.whatsNew then return end

    
    addon.db.whatsNew.hasSeenWelcome = true
    addon.db.whatsNew.lastSeenVersion = addon.version

    
    if self.frame then
        self.frame:Hide()
    end

    
    if addon.MainFrame then
        addon.MainFrame:Show()
    end
end

function WhatsNew:ForceShow(variant)
    
    self:Show(variant or "whatsnew")
end

function WhatsNew:DismissIfShowing()
    self:Close()
end





local autoShowScheduled = false

addon:RegisterInternalEvent("DATA_LOADED", function()
    
    if addon.db and addon.db.whatsNew then
        local wn = addon.db.whatsNew
        if wn.lastSeenVersion and wn.lastSeenVersion ~= addon.version then
            wn.dismissCount = 0
            wn.dontShowForVersion = nil
        end
    end

    if autoShowScheduled then return end
    autoShowScheduled = true

    C_Timer.After(WN.SHOW_DELAY, function()
        local variant = WhatsNew:ShouldShow()
        if variant then
            WhatsNew:Show(variant)
        end
    end)
end)
