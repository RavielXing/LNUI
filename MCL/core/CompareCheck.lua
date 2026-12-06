





local _, MCLcore = ...

MCLcore.Compare = {}
local Compare = MCLcore.Compare
local L = MCLcore.L or {}




local S = {
    
    mainBg          = { 0.10, 0.10, 0.18 },
    headerBg        = { 0.08, 0.08, 0.12 },
    cardBg          = { 0.06, 0.06, 0.09, 0.9 },
    rowBg           = { 0.08, 0.08, 0.12, 0.6 },
    rowHoverBg      = { 0.14, 0.14, 0.22, 1 },
    btnBg           = { 0.12, 0.12, 0.16, 0.9 },
    btnHoverBg      = { 0.18, 0.22, 0.30, 1 },
    btnCloseBg      = { 0.6, 0.1, 0.1, 1 },
    
    mainBorder      = { 0.20, 0.20, 0.25, 0.8 },
    cardBorder      = { 0.20, 0.20, 0.25, 0.6 },
    btnBorder       = { 0.30, 0.30, 0.35, 0.8 },
    accentBorder    = { 0.30, 0.60, 0.90, 1.0 },
    btnCloseHover   = { 0.8, 0.2, 0.2, 1 },
    
    accentLine      = { 0.20, 0.60, 0.90, 0.6 },
    
    titleText       = { 0.40, 0.78, 0.95, 1 },
    normalText      = { 0.70, 0.78, 0.88, 1 },
    hoverText       = { 0.50, 0.85, 1.00, 1 },
    mutedText       = { 0.50, 0.55, 0.65, 1 },
    btnText         = { 0.65, 0.75, 0.85, 1 },
    greenText       = { 0.30, 0.85, 0.40, 1 },
    redText         = { 0.90, 0.40, 0.40, 1 },
    
    greenDot        = { 0.10, 0.90, 0.10, 0.9 },
    redDot          = { 0.90, 0.15, 0.15, 0.9 },
    
    backdrop = {
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    },
    backdropInset = {
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets   = { left = 1, right = 1, top = 1, bottom = 1 },
    },
}




local PREFIX       = "MCL_CMP"
local MSG_SCAN     = "SCAN"
local MSG_HERE     = "HERE"
local MSG_REQDATA  = "REQD"
local MSG_CHUNK    = "CHK"
local MSG_DECLINE  = "DECL"
local CHUNK_SIZE   = 230




local scanResponses   = {}
local scanPending     = false
local scanTimer       = nil

local incomingChunks  = {}
local requestPending  = false
local requestTarget   = nil
local requestTimer    = nil

Compare.active        = false
Compare.targetName    = nil
Compare.collectedSet  = {}
Compare.bannerFrame   = nil
Compare.pickerFrame   = nil
Compare.consentFrame  = nil
local pendingConsent  = nil  





local function GetGroupChannel()
    if IsInRaid() then return "RAID"
    elseif IsInGroup() then return "PARTY"
    end
    return nil
end

local function GetMyFullName()
    local name, realm = UnitFullName("player")
    if not realm or realm == "" then realm = GetNormalizedRealmName() end
    if realm and realm ~= "" then return name .. "-" .. realm end
    return name
end

local function ShortName(fullName)
    if not fullName then return "?" end
    local myRealm = GetNormalizedRealmName()
    local n, r = fullName:match("^(.+)-(.+)$")
    if n and r and r == myRealm then return n end
    return fullName
end


local function GetClassColorForPlayer(fullName)
    
    local prefix, count
    if IsInRaid() then prefix, count = "raid", GetNumGroupMembers()
    elseif IsInGroup() then prefix, count = "party", GetNumGroupMembers() - 1
    else return RAID_CLASS_COLORS["PRIEST"] end 

    for i = 1, count do
        local unit = prefix .. i
        local unitName, unitRealm = UnitName(unit)
        if unitName then
            local full = unitName
            if unitRealm and unitRealm ~= "" then full = unitName .. "-" .. unitRealm end
            if full == fullName or unitName == fullName then
                local _, cls = UnitClass(unit)
                if cls and RAID_CLASS_COLORS[cls] then
                    return RAID_CLASS_COLORS[cls]
                end
            end
        end
    end
    return RAID_CLASS_COLORS["PRIEST"]
end


local function CombatGuard(action)
    if InCombatLockdown() or UnitAffectingCombat("player") then
        print("|cff00CCFF[MCL]|r " .. string.format(L["Cannot %s during combat."], action or L["do that"]))
        return false
    end
    return true
end





local function SerializeMyCollection()
    local ids = {}
    local allMounts = C_MountJournal.GetMountIDs()
    if allMounts then
        for _, id in ipairs(allMounts) do
            local _, _, _, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(id)
            if isCollected then
                ids[#ids + 1] = id
            end
        end
    end
    
    
    table.sort(ids)
    local parts = {}
    local prev = 0
    for _, id in ipairs(ids) do
        parts[#parts + 1] = tostring(id - prev)
        prev = id
    end
    return "D" .. table.concat(parts, ",")  
end

local function DeserializeCollection(str)
    local set = {}
    if not str or str == "" then return set end

    
    if str:sub(1, 1) == "D" then
        local current = 0
        for deltaStr in str:sub(2):gmatch("([^,]+)") do
            local delta = tonumber(deltaStr)
            if delta then
                current = current + delta
                set[current] = true
            end
        end
    else
        
        for idStr in str:gmatch("([^,]+)") do
            local id = tonumber(idStr)
            if id then set[id] = true end
        end
    end
    return set
end





local function SendChunked(target, payload, channel)
    local chunks = {}
    for i = 1, #payload, CHUNK_SIZE do
        chunks[#chunks + 1] = payload:sub(i, i + CHUNK_SIZE - 1)
    end
    
    
    
    local function SendNext(idx)
        if idx > #chunks then return end
        local msg = MSG_CHUNK .. "|" .. idx .. "|" .. #chunks .. "|" .. chunks[idx]

        local function TrySend(attempt)
            local ok = C_ChatInfo.SendAddonMessage(PREFIX, msg, channel)
            if not ok and attempt < 3 then
                
                C_Timer.After(0.5 * attempt, function() TrySend(attempt + 1) end)
            else
                
                if idx < #chunks then
                    C_Timer.After(0.4, function() SendNext(idx + 1) end)
                end
            end
        end
        TrySend(1)
    end
    SendNext(1)
end






local function CreateHeader(parent, height, text)
    local header = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    header:SetHeight(height)
    header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    header:SetBackdropColor(unpack(S.headerBg))

    
    local accent = parent:CreateTexture(nil, "OVERLAY")
    accent:SetHeight(1)
    accent:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    accent:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    accent:SetColorTexture(unpack(S.accentLine))

    
    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", header, "LEFT", 10, 0)
    title:SetTextColor(unpack(S.titleText))
    title:SetText(text or "")
    header.title = title

    return header
end


local function CreateCloseButton(parent, onClick)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(22, 18)
    btn:SetPoint("RIGHT", parent, "RIGHT", -6, 0)
    btn:SetBackdrop(MCL_PixelBackdrop(btn, S.backdropInset))
    btn:SetBackdropColor(unpack(S.btnBg))
    btn:SetBackdropBorderColor(unpack(S.btnBorder))

    btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    btn.text:SetPoint("CENTER")
    btn.text:SetText("X")
    btn.text:SetTextColor(unpack(S.btnText))

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(S.btnCloseBg))
        self:SetBackdropBorderColor(unpack(S.btnCloseHover))
        self.text:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(S.btnBg))
        self:SetBackdropBorderColor(unpack(S.btnBorder))
        self.text:SetTextColor(unpack(S.btnText))
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end


local function CreateActionButton(parent, width, text, onClick)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(width, 26)
    btn:SetBackdrop(MCL_PixelBackdrop(btn, S.backdropInset))
    btn:SetBackdropColor(unpack(S.btnBg))
    btn:SetBackdropBorderColor(unpack(S.btnBorder))

    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    btn.label:SetPoint("CENTER")
    btn.label:SetText(text)
    btn.label:SetTextColor(unpack(S.btnText))

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(S.btnHoverBg))
        self:SetBackdropBorderColor(unpack(S.accentBorder))
        self.label:SetTextColor(unpack(S.hoverText))
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(S.btnBg))
        self:SetBackdropBorderColor(unpack(S.btnBorder))
        self.label:SetTextColor(unpack(S.btnText))
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end





local function CreateConsentFrame()
    if Compare.consentFrame then return Compare.consentFrame end

    local f = CreateFrame("Frame", "MCLCompareConsentFrame", UIParent, "BackdropTemplate")
    f:SetSize(300, 150)
    f:SetPoint("TOP", UIParent, "TOP", 0, -120)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(250)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:SetBackdrop(MCL_PixelBackdrop(f, S.backdrop))
    f:SetBackdropColor(S.mainBg[1], S.mainBg[2], S.mainBg[3], 0.97)
    f:SetBackdropBorderColor(unpack(S.mainBorder))

    
    local header = CreateHeader(f, 28, L["Compare Request"])
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() f:StartMoving() end)
    header:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    
    local logo = header:CreateTexture(nil, "OVERLAY")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", header, "LEFT", 8, 0)
    logo:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    header.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)

    
    CreateCloseButton(header, function() Compare:DeclineConsent() end)

    
    f.bodyText = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.bodyText:SetPoint("TOP", f, "TOP", 0, -48)
    f.bodyText:SetWidth(260)
    f.bodyText:SetJustifyH("CENTER")
    f.bodyText:SetTextColor(unpack(S.normalText))
    f.bodyText:SetText("")

    
    f.timerText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.timerText:SetPoint("TOP", f.bodyText, "BOTTOM", 0, -6)
    f.timerText:SetTextColor(unpack(S.mutedText))

    
    local acceptBtn = CreateActionButton(f, 100, "Accept", function()
        Compare:AcceptConsent()
    end)
    acceptBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 30, 14)
    acceptBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(MCL_SHADE("SURFACE_SUCCESS", 1))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_SUCCESS", 1))
        self.label:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
    end)
    acceptBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(S.btnBg))
        self:SetBackdropBorderColor(unpack(S.btnBorder))
        self.label:SetTextColor(unpack(S.btnText))
    end)
    f.acceptBtn = acceptBtn

    
    local declineBtn = CreateActionButton(f, 100, "Decline", function()
        Compare:DeclineConsent()
    end)
    declineBtn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -30, 14)
    declineBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(MCL_SHADE("SURFACE_DANGER", 1))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_DANGER", 1))
        self.label:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    end)
    declineBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(S.btnBg))
        self:SetBackdropBorderColor(unpack(S.btnBorder))
        self.label:SetTextColor(unpack(S.btnText))
    end)
    f.declineBtn = declineBtn

    f.consentTimer = nil
    Compare.consentFrame = f
    f:Hide()
    return f
end

function Compare:ShowConsentPopup(requester, channel)
    
    if InCombatLockdown() or UnitAffectingCombat("player") then
        C_ChatInfo.SendAddonMessage(PREFIX, MSG_DECLINE, channel)
        return
    end

    pendingConsent = { requester = requester, channel = channel }

    local f = CreateConsentFrame()
    local cc = GetClassColorForPlayer(requester)
    local colorHex = string.format("|cFF%02x%02x%02x", cc.r * 255, cc.g * 255, cc.b * 255)
    f.bodyText:SetText(string.format(L["%s\nwants to compare mount collections."], colorHex .. ShortName(requester) .. "|r"))

    
    local remaining = 30
    f.timerText:SetText(string.format(L["Auto-declining in %ds"], remaining))
    if f.consentTimer then f.consentTimer:Cancel() end
    f.consentTimer = C_Timer.NewTicker(1, function()
        remaining = remaining - 1
        if remaining <= 0 then
            Compare:DeclineConsent()
        else
            f.timerText:SetText(string.format(L["Auto-declining in %ds"], remaining))
        end
    end, 30)

    f:Show()
end

function Compare:AcceptConsent()
    if not pendingConsent then return end
    local req = pendingConsent
    pendingConsent = nil

    local f = Compare.consentFrame
    if f then
        if f.consentTimer then f.consentTimer:Cancel(); f.consentTimer = nil end
        f:Hide()
    end

    
    local channel = GetGroupChannel()
    if channel then
        SendChunked(req.requester, SerializeMyCollection(), channel)
    end
end

function Compare:DeclineConsent()
    if not pendingConsent then return end
    local req = pendingConsent
    pendingConsent = nil

    local f = Compare.consentFrame
    if f then
        if f.consentTimer then f.consentTimer:Cancel(); f.consentTimer = nil end
        f:Hide()
    end

    
    local channel = GetGroupChannel()
    if channel then
        C_ChatInfo.SendAddonMessage(PREFIX, MSG_DECLINE, channel)
    end
end





local PICKER_W, PICKER_H = 320, 340
local HEADER_H = 30
local ROW_H    = 36

local function CreatePickerFrame()
    if Compare.pickerFrame then return Compare.pickerFrame end

    
    local f = CreateFrame("Frame", "MCLComparePickerFrame", UIParent, "BackdropTemplate")
    f:SetSize(PICKER_W, PICKER_H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(200)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:SetBackdrop(MCL_PixelBackdrop(f, S.backdrop))
    f:SetBackdropColor(S.mainBg[1], S.mainBg[2], S.mainBg[3], 0.97)
    f:SetBackdropBorderColor(unpack(S.mainBorder))

    
    local header = CreateHeader(f, HEADER_H, L["Compare Collections"])

    
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() f:StartMoving() end)
    header:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    
    CreateCloseButton(header, function() f:Hide() end)

    
    local logo = header:CreateTexture(nil, "OVERLAY")
    logo:SetSize(18, 18)
    logo:SetPoint("LEFT", header, "LEFT", 8, 0)
    logo:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    header.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)

    
    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -(HEADER_H + 8))
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    f.content = content

    
    local statusPanel = CreateFrame("Frame", nil, content)
    statusPanel:SetAllPoints(content)
    f.statusPanel = statusPanel

    
    local statusText = statusPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    statusText:SetPoint("CENTER", statusPanel, "CENTER", 0, 16)
    statusText:SetTextColor(unpack(S.titleText))
    f.statusText = statusText

    local statusSub = statusPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusSub:SetPoint("TOP", statusText, "BOTTOM", 0, -8)
    statusSub:SetTextColor(unpack(S.mutedText))
    f.statusSub = statusSub

    
    local spinnerDots = { ".", "..", "...", "....", "....." }
    local spinIdx = 0
    f.spinTimer = nil

    function f:StartSpinner(mainText, subText)
        self.statusPanel:Show()
        self.playerList:Hide()
        self.statusText:SetText(mainText or "")
        self.statusSub:SetText(subText or "")
        spinIdx = 0
        if self.spinTimer then self.spinTimer:Cancel() end
        self.spinTimer = C_Timer.NewTicker(0.35, function()
            spinIdx = (spinIdx % #spinnerDots) + 1
            self.statusText:SetText((mainText or "") .. spinnerDots[spinIdx])
        end)
    end

    function f:StopSpinner()
        if self.spinTimer then self.spinTimer:Cancel(); self.spinTimer = nil end
    end

    
    local listFrame = CreateFrame("Frame", nil, content)
    listFrame:SetAllPoints(content)
    listFrame:Hide()
    f.playerList = listFrame

    
    local listHeader = listFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    listHeader:SetPoint("TOPLEFT", listFrame, "TOPLEFT", 4, 0)
    listHeader:SetTextColor(unpack(S.mutedText))
    listHeader:SetText(L["Select a player to compare with:"])
    f.listHeader = listHeader

    
    local sf = CreateFrame("ScrollFrame", nil, listFrame, "MinimalScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", listHeader, "BOTTOMLEFT", -4, -8)
    sf:SetPoint("BOTTOMRIGHT", listFrame, "BOTTOMRIGHT", -6, 36)
    sf:SetClipsChildren(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local newVal = self:GetVerticalScroll() - (delta * 50)
        newVal = math.max(0, math.min(newVal, self:GetVerticalScrollRange()))
        self:SetVerticalScroll(newVal)
    end)

    
    if sf.ScrollBar then
        sf.ScrollBar:ClearAllPoints()
        sf.ScrollBar:SetPoint("TOPLEFT", sf, "TOPRIGHT", 2, -2)
        sf.ScrollBar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", 6, 2)
        sf.ScrollBar:SetWidth(4)
        local thumb = sf.ScrollBar:GetThumbTexture()
        if thumb then
            thumb:SetColorTexture(MCL_SHADE("SURFACE_ACCENT_STRONG", 0.7))
            thumb:SetWidth(4)
            thumb:SetHeight(40)
        end
        for _, child in pairs({sf.ScrollBar:GetChildren()}) do
            if child:IsObjectType("Button") then
                child:SetAlpha(0); child:SetSize(1, 1)
            end
        end
    end

    local scrollChild = CreateFrame("Frame", nil, sf)
    scrollChild:SetWidth(PICKER_W - 36)
    scrollChild:SetHeight(1)
    sf:SetScrollChild(scrollChild)
    f.scrollChild = scrollChild

    
    local rescanBtn = CreateActionButton(listFrame, 120, L["Rescan Group"], function()
        Compare:ScanGroup()
    end)
    rescanBtn:SetPoint("BOTTOM", listFrame, "BOTTOM", 0, 0)
    f.rescanBtn = rescanBtn

    
    f.rows = {}

    Compare.pickerFrame = f
    f:Hide()
    return f
end


local function PopulatePlayerRows(users)
    local f = Compare.pickerFrame
    if not f then return end

    
    for _, row in ipairs(f.rows) do
        row:Hide()
        row:SetParent(nil)
    end
    wipe(f.rows)

    if #users == 0 then
        f:StopSpinner()
        f.statusPanel:Show()
        f.playerList:Hide()
        f.statusText:SetText(L["No MCL users found"])
        f.statusSub:SetText(L["No other group members have MCL installed."])
        return
    end

    f:StopSpinner()
    f.statusPanel:Hide()
    f.playerList:Show()

    local yOff = 0
    for i, fullName in ipairs(users) do
        local row = CreateFrame("Button", nil, f.scrollChild, "BackdropTemplate")
        row:SetSize(PICKER_W - 40, ROW_H)
        row:SetPoint("TOPLEFT", f.scrollChild, "TOPLEFT", 0, -yOff)
        row:SetBackdrop(MCL_PixelBackdrop(row, S.backdrop))
        row:SetBackdropColor(unpack(S.rowBg))
        row:SetBackdropBorderColor(S.cardBorder[1], S.cardBorder[2], S.cardBorder[3], 0.3)

        
        local cc = GetClassColorForPlayer(fullName)
        local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        nameText:SetPoint("LEFT", row, "LEFT", 38, 1)
        nameText:SetTextColor(cc.r, cc.g, cc.b, 1)
        nameText:SetText(ShortName(fullName))

        
        local _, realm = fullName:match("^(.+)-(.+)$")
        if realm then
            local realmText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            realmText:SetPoint("TOPLEFT", nameText, "BOTTOMLEFT", 0, -1)
            realmText:SetTextColor(unpack(S.mutedText))
            realmText:SetText(realm)
        end

        
        local _, cls
        local prefix, count
        if IsInRaid() then prefix, count = "raid", GetNumGroupMembers()
        elseif IsInGroup() then prefix, count = "party", GetNumGroupMembers() - 1 end
        if prefix then
            for j = 1, count do
                local unit = prefix .. j
                local uName, uRealm = UnitName(unit)
                local full = uName
                if uRealm and uRealm ~= "" then full = uName .. "-" .. uRealm end
                if full == fullName or uName == fullName then
                    _, cls = UnitClass(unit)
                    break
                end
            end
        end

        local iconBg = CreateFrame("Frame", nil, row, "BackdropTemplate")
        iconBg:SetSize(28, 28)
        iconBg:SetPoint("LEFT", row, "LEFT", 4, 0)
        iconBg:SetBackdrop(MCL_PixelBackdrop(iconBg, S.backdrop))
        iconBg:SetBackdropColor(MCL_SHADE("OVERLAY_SCRIM", 0.4))
        iconBg:SetBackdropBorderColor(cc.r, cc.g, cc.b, 0.6)

        local icon = iconBg:CreateTexture(nil, "ARTWORK")
        icon:SetSize(24, 24)
        icon:SetPoint("CENTER")
        if cls then
            local coords = CLASS_ICON_TCOORDS[cls]
            icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
            if coords then
                icon:SetTexCoord(unpack(coords))
            end
        else
            icon:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end

        
        local arrow = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        arrow:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        arrow:SetTextColor(unpack(S.mutedText))
        arrow:SetText(">")

        
        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(unpack(S.rowHoverBg))
            self:SetBackdropBorderColor(unpack(S.accentBorder))
            arrow:SetTextColor(unpack(S.hoverText))
        end)
        row:SetScript("OnLeave", function(self)
            self:SetBackdropColor(unpack(S.rowBg))
            self:SetBackdropBorderColor(S.cardBorder[1], S.cardBorder[2], S.cardBorder[3], 0.3)
            arrow:SetTextColor(unpack(S.mutedText))
        end)

        
        row:SetScript("OnClick", function()
            Compare:RequestCollection(fullName)
        end)

        table.insert(f.rows, row)
        yOff = yOff + ROW_H + 4
    end

    
    f.scrollChild:SetHeight(math.max(1, yOff))
end





function Compare:ScanGroup()
    if not CombatGuard("compare") then return end
    local channel = GetGroupChannel()
    if not channel then
        print("|cff00CCFF[MCL]|r " .. L["You are not in a party or raid."])
        return
    end

    local f = CreatePickerFrame()
    f:Show()
    f:StartSpinner(L["Scanning"], L["Looking for MCL users in your group"])

    scanPending   = true
    scanResponses = {}
    C_ChatInfo.SendAddonMessage(PREFIX, MSG_SCAN, channel)

    if scanTimer then scanTimer:Cancel() end
    scanTimer = C_Timer.NewTimer(4, function()
        scanPending = false
        scanTimer = nil

        
        local myName = GetMyFullName()
        local users = {}
        for name in pairs(scanResponses) do
            if name ~= myName then
                users[#users + 1] = name
            end
        end
        table.sort(users)
        Compare._lastScanUsers = users
        PopulatePlayerRows(users)
    end)
end





function Compare:ShowUserPicker()
    Compare:ScanGroup()
end





function Compare:RequestCollection(nameOrIndex)
    if not CombatGuard("compare") then return end
    local target

    
    local idx = tonumber(nameOrIndex)
    if idx and Compare._lastScanUsers and Compare._lastScanUsers[idx] then
        target = Compare._lastScanUsers[idx]
    else
        if Compare._lastScanUsers then
            local search = tostring(nameOrIndex):lower()
            for _, fullName in ipairs(Compare._lastScanUsers) do
                if fullName:lower() == search or ShortName(fullName):lower() == search then
                    target = fullName
                    break
                end
            end
        end
        if not target then target = tostring(nameOrIndex) end
    end

    local channel = GetGroupChannel()
    if not channel then
        print("|cff00CCFF[MCL]|r " .. L["You are not in a party or raid."])
        return
    end

    requestPending = true
    requestTarget  = target
    incomingChunks[target] = { chunks = {}, expected = 0 }

    
    local f = Compare.pickerFrame
    if f and f:IsShown() then
        f:StartSpinner(L["Requesting"], string.format(L["Waiting for %s to respond"], ShortName(target)))
    end

    C_ChatInfo.SendAddonMessage(PREFIX, MSG_REQDATA .. "|" .. target, channel)

    
    
    local function StartOrResetTimeout()
        if requestTimer then requestTimer:Cancel() end
        requestTimer = C_Timer.NewTimer(12, function()
            if requestPending then
                requestPending = false
                if f and f:IsShown() then
                    f:StopSpinner()
                    f.statusPanel:Show()
                    f.playerList:Hide()
                    f.statusText:SetText(L["No Response"])
                    f.statusText:SetTextColor(unpack(S.redText))
                    f.statusSub:SetText(string.format(L["%s did not respond.\nThey may not have the compare feature."], ShortName(target)))
                    C_Timer.After(3, function()
                        if f.statusText then f.statusText:SetTextColor(unpack(S.titleText)) end
                    end)
                end
            end
            requestTimer = nil
        end)
    end
    Compare._resetTimeout = StartOrResetTimeout
    StartOrResetTimeout()
end





function Compare:Activate(playerName, collectionSet)
    Compare.active       = true
    Compare.targetName   = playerName
    Compare.collectedSet = collectionSet

    
    local count = 0
    for _ in pairs(collectionSet) do count = count + 1 end

    
    local f = Compare.pickerFrame
    if f and f:IsShown() then
        f:StopSpinner()
        f.statusPanel:Show()
        f.playerList:Hide()
        f.statusText:SetText(L["Connected!"])
        f.statusText:SetTextColor(unpack(S.greenText))
        f.statusSub:SetText(string.format(L["Received %d mounts from %s"], count, ShortName(playerName)))
        C_Timer.After(1.5, function()
            if f and f:IsShown() then f:Hide() end
            if f.statusText then f.statusText:SetTextColor(unpack(S.titleText)) end
        end)
    end

    
    
    Compare:RefreshAllFrames()
    Compare:ShowBanner()
end

function Compare:Deactivate()
    Compare.active       = false
    Compare.targetName   = nil
    Compare.collectedSet = {}
    Compare:RemoveOverlay()
    Compare:HideBanner()
    if Compare.pickerFrame and Compare.pickerFrame:IsShown() then
        Compare.pickerFrame:Hide()
    end

    
    Compare:RefreshAllFrames()
end





local function ResolveMountJournalID(mountId)
    if not mountId then return nil end
    local str = tostring(mountId)
    if str:sub(1,1) == "m" then
        return tonumber(str:sub(2))
    else
        return C_MountJournal.GetMountFromItem(mountId)
    end
end

local function SetCompareIndicator(mountFrame, theyHaveIt)
    if not mountFrame then return end
    if not mountFrame.compareIndicator then
        
        local border = mountFrame:CreateTexture(nil, "OVERLAY", nil, 6)
        border:SetSize(14, 14)
        border:SetPoint("BOTTOMLEFT", mountFrame, "BOTTOMLEFT", 1, 1)
        border:SetColorTexture(MCL_SHADE("OVERLAY_SCRIM", 0.9))
        mountFrame.compareBorder = border

        
        local indicator = mountFrame:CreateTexture(nil, "OVERLAY", nil, 7)
        indicator:SetSize(10, 10)
        indicator:SetPoint("CENTER", border, "CENTER")
        indicator:SetTexture("Interface\\Buttons\\WHITE8x8")
        mountFrame.compareIndicator = indicator
    end

    mountFrame.compareBorder:Show()
    local dot = mountFrame.compareIndicator
    dot:Show()
    if theyHaveIt then
        dot:SetColorTexture(MCL_SHADE("BORDER_SUCCESS", 1))
    else
        dot:SetColorTexture(MCL_SHADE("BORDER_DANGER", 1))
    end
end

local function ClearCompareIndicator(mountFrame)
    if mountFrame then
        if mountFrame.compareIndicator then mountFrame.compareIndicator:Hide() end
        if mountFrame.compareBorder then mountFrame.compareBorder:Hide() end
    end
end

function Compare:ApplyOverlay()
    if not Compare.active then return end

    
    if MCLcore.mounts then
        for _, entry in pairs(MCLcore.mounts) do
            if entry.id and entry.frame then
                SetCompareIndicator(entry.frame, Compare.collectedSet[entry.id] or false)
            end
        end
    end

    
    if MCLcore.MCL_MF and MCLcore.MCL_MF.ScrollFrame then
        local sc = MCLcore.MCL_MF.ScrollFrame:GetScrollChild()
        if sc then Compare:WalkFrameTree(sc) end
    end
    if MCL_mainFrame and MCL_mainFrame.ScrollChild then
        Compare:WalkFrameTree(MCL_mainFrame.ScrollChild)
    end
end

function Compare:WalkFrameTree(parent)
    if not parent then return end
    for i = 1, parent:GetNumChildren() do
        local child = select(i, parent:GetChildren())
        if child then
            if child.mountID then
                local jid = ResolveMountJournalID(child.mountID)
                if jid then
                    SetCompareIndicator(child, Compare.collectedSet[jid] or false)
                end
                for j = 1, child:GetNumChildren() do
                    local inner = select(j, child:GetChildren())
                    if inner and inner.mountID then
                        local iid = ResolveMountJournalID(inner.mountID)
                        if iid then
                            SetCompareIndicator(inner, Compare.collectedSet[iid] or false)
                        end
                    end
                end
            else
                Compare:WalkFrameTree(child)
            end
        end
    end
end

function Compare:RemoveOverlay()
    if MCLcore.mounts then
        for _, entry in pairs(MCLcore.mounts) do
            if entry.frame then ClearCompareIndicator(entry.frame) end
        end
    end
    if MCL_mainFrame and MCL_mainFrame.ScrollChild then
        Compare:ClearFrameTree(MCL_mainFrame.ScrollChild)
    end
    if MCLcore.MCL_MF and MCLcore.MCL_MF.ScrollFrame then
        local sc = MCLcore.MCL_MF.ScrollFrame:GetScrollChild()
        if sc then Compare:ClearFrameTree(sc) end
    end
end

function Compare:ClearFrameTree(parent)
    if not parent then return end
    for i = 1, parent:GetNumChildren() do
        local child = select(i, parent:GetChildren())
        if child then
            ClearCompareIndicator(child)
            if child:GetNumChildren() > 0 then
                Compare:ClearFrameTree(child)
            end
        end
    end
end






function Compare:RefreshAllFrames()
    
    
    if MCLcore.Function and MCLcore.Function.UpdateCollection then
        MCLcore.Function:UpdateCollection()
    end

    
    if MCLcore.Function and MCLcore.Function.CalculateSectionStats then
        MCLcore.Function:CalculateSectionStats()
    end

    
    
    if Compare.active then
        Compare:ApplyOverlay()
    end

    
    
    if MCLcore.Frames and MCLcore.Frames.RefreshLayout then
        MCLcore.Frames:RefreshLayout()
        
        
        if Compare.active then
            C_Timer.After(0.15, function()
                Compare:ApplyOverlay()
            end)
        end
    end
end





function Compare:ShowBanner()
    if not MCLcore.MCL_MF then return end

    if not Compare.bannerFrame then
        local banner = CreateFrame("Frame", nil, MCLcore.MCL_MF, "BackdropTemplate")
        banner:SetHeight(28)
        banner:SetPoint("TOPLEFT", MCLcore.MCL_MF, "TOPLEFT", 0, -30) 
        banner:SetPoint("TOPRIGHT", MCLcore.MCL_MF, "TOPRIGHT", 0, -30)
        banner:SetFrameLevel(MCLcore.MCL_MF:GetFrameLevel() + 50)
        banner:SetBackdrop(MCL_PixelBackdrop(banner, S.backdrop))
        banner:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.97))
        banner:SetBackdropBorderColor(unpack(S.accentBorder))

        
        local accent = banner:CreateTexture(nil, "OVERLAY")
        accent:SetHeight(1)
        accent:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT")
        accent:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT")
        accent:SetColorTexture(unpack(S.accentLine))

        
        banner.text = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        banner.text:SetPoint("CENTER", banner, "CENTER", 0, 0)

        
        local closeBtn = CreateFrame("Button", nil, banner, "BackdropTemplate")
        closeBtn:SetSize(22, 18)
        closeBtn:SetPoint("RIGHT", banner, "RIGHT", -6, 0)
        closeBtn:SetBackdrop(MCL_PixelBackdrop(closeBtn, S.backdropInset))
        closeBtn:SetBackdropColor(unpack(S.btnBg))
        closeBtn:SetBackdropBorderColor(unpack(S.btnBorder))

        closeBtn.text = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        closeBtn.text:SetPoint("CENTER")
        closeBtn.text:SetText("X")
        closeBtn.text:SetTextColor(unpack(S.btnText))

        closeBtn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(unpack(S.btnCloseBg))
            self:SetBackdropBorderColor(unpack(S.btnCloseHover))
            self.text:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L["Exit comparison mode"])
            GameTooltip:Show()
        end)
        closeBtn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(unpack(S.btnBg))
            self:SetBackdropBorderColor(unpack(S.btnBorder))
            self.text:SetTextColor(unpack(S.btnText))
            GameTooltip:Hide()
        end)
        closeBtn:SetScript("OnClick", function() Compare:Deactivate() end)

        
        local legendAnchor = banner.text

        local greenDot = banner:CreateTexture(nil, "OVERLAY")
        greenDot:SetSize(8, 8)
        greenDot:SetPoint("LEFT", legendAnchor, "RIGHT", 14, 0)
        greenDot:SetColorTexture(unpack(S.greenDot))

        local greenLabel = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        greenLabel:SetPoint("LEFT", greenDot, "RIGHT", 3, 0)
        greenLabel:SetText(L["Has"])
        greenLabel:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))

        local redDot = banner:CreateTexture(nil, "OVERLAY")
        redDot:SetSize(8, 8)
        redDot:SetPoint("LEFT", greenLabel, "RIGHT", 10, 0)
        redDot:SetColorTexture(unpack(S.redDot))

        local redLabel = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        redLabel:SetPoint("LEFT", redDot, "RIGHT", 3, 0)
        redLabel:SetText(L["Missing"])
        redLabel:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))

        Compare.bannerFrame = banner
    end

    local cc = GetClassColorForPlayer(Compare.targetName)
    local colorCode = string.format("|cFF%02x%02x%02x", cc.r * 255, cc.g * 255, cc.b * 255)

    Compare.bannerFrame.text:SetText(
        "|cFF66C7F2" .. string.format(L["Comparing with  %s"], colorCode .. ShortName(Compare.targetName) .. "|r")
    )
    Compare.bannerFrame:Show()
end

function Compare:HideBanner()
    if Compare.bannerFrame then
        Compare.bannerFrame:Hide()
    end
end





local function OnAddonMessage(prefix, message, distribution, sender)
    if prefix ~= PREFIX then return end

    if message == MSG_SCAN then
        local channel = GetGroupChannel()
        if channel then
            C_ChatInfo.SendAddonMessage(PREFIX, MSG_HERE, channel)
        end
        return
    end

    if message == MSG_HERE and scanPending then
        scanResponses[sender] = true
        return
    end

    if message:sub(1, #MSG_REQDATA) == MSG_REQDATA then
        local _, target = strsplit("|", message)
        if target and (target == GetMyFullName() or target == UnitName("player")) then
            local channel = GetGroupChannel()
            if channel then
                Compare:ShowConsentPopup(sender, channel)
            end
        end
        return
    end

    if message == MSG_DECLINE then
        
        local matchesTarget = false
        if requestTarget then
            if sender == requestTarget then
                matchesTarget = true
            elseif ShortName(sender) == ShortName(requestTarget) then
                matchesTarget = true
            end
        end
        if requestPending and matchesTarget then
            requestPending = false
            Compare._resetTimeout = nil
            if requestTimer then requestTimer:Cancel(); requestTimer = nil end

            local f = Compare.pickerFrame
            if f and f:IsShown() then
                f:StopSpinner()
                f.statusPanel:Show()
                f.playerList:Hide()
                f.statusText:SetText(L["Declined"])
                f.statusText:SetTextColor(unpack(S.redText))
                f.statusSub:SetText(string.format(L["%s declined the compare request."], ShortName(sender)))
                C_Timer.After(3, function()
                    if f.statusText then f.statusText:SetTextColor(unpack(S.titleText)) end
                    PopulatePlayerRows(Compare._lastScanUsers or {})
                end)
            end
        end
        return
    end

    if message:sub(1, #MSG_CHUNK) == MSG_CHUNK then
        
        
        
        if not requestPending then return end

        local _, seqStr, totalStr, data = strsplit("|", message, 4)
        local seq   = tonumber(seqStr) or 0
        local total = tonumber(totalStr) or 0

        
        
        local key = sender
        if requestTarget and not incomingChunks[sender] and incomingChunks[requestTarget] then
            key = requestTarget
        end

        if not incomingChunks[key] then
            incomingChunks[key] = { chunks = {}, expected = total }
        end
        local entry = incomingChunks[key]
        entry.expected = total
        entry.chunks[seq] = data

        
        if Compare._resetTimeout then Compare._resetTimeout() end

        
        local f = Compare.pickerFrame
        if f and f:IsShown() and f.statusSub then
            local received = 0
            for ii = 1, total do
                if entry.chunks[ii] then received = received + 1 end
            end
            f.statusSub:SetText(
                string.format(L["Receiving data from %s (%s)"], ShortName(sender), received .. "/" .. total .. " chunks")
            )
        end

        local complete = true
        for i = 1, total do
            if not entry.chunks[i] then complete = false; break end
        end

        if complete then
            local parts = {}
            for i = 1, total do parts[#parts + 1] = entry.chunks[i] end
            local collectionSet = DeserializeCollection(table.concat(parts))

            requestPending = false
            Compare._resetTimeout = nil
            if requestTimer then requestTimer:Cancel(); requestTimer = nil end
            incomingChunks[key] = nil

            Compare:Activate(sender, collectionSet)
        end
        return
    end
end





local originalUpdateCollection
local function HookUpdateCollection()
    if MCLcore.Function and MCLcore.Function.UpdateCollection and not originalUpdateCollection then
        originalUpdateCollection = MCLcore.Function.UpdateCollection
        MCLcore.Function.UpdateCollection = function(self, ...)
            originalUpdateCollection(self, ...)
            if Compare.active then
                C_Timer.After(0.1, function() Compare:ApplyOverlay() end)
            end
        end
    end
end

local originalSetTabs
local function HookSetTabs()
    if MCLcore.Frames and MCLcore.Frames.SetTabs and not originalSetTabs then
        originalSetTabs = MCLcore.Frames.SetTabs
        MCLcore.Frames.SetTabs = function(self, ...)
            local r1, r2 = originalSetTabs(self, ...)
            if Compare.active then
                C_Timer.After(0.2, function() Compare:ApplyOverlay() end)
            end
            return r1, r2
        end
    end
end





local eventFrame = CreateFrame("Frame")
C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
eventFrame:RegisterEvent("CHAT_MSG_ADDON")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "CHAT_MSG_ADDON" then
        OnAddonMessage(...)
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(2, function()
            HookUpdateCollection()
            HookSetTabs()
        end)
    elseif event == "PLAYER_REGEN_DISABLED" then
        
        if Compare.pickerFrame and Compare.pickerFrame:IsShown() then
            Compare.pickerFrame:StopSpinner()
            Compare.pickerFrame:Hide()
        end
        if pendingConsent then
            Compare:DeclineConsent()
        end
        if Compare.active then
            Compare:Deactivate()
        end
        if scanPending then
            scanPending = false
            if scanTimer then scanTimer:Cancel(); scanTimer = nil end
        end
        if requestPending then
            requestPending = false
            Compare._resetTimeout = nil
            if requestTimer then requestTimer:Cancel(); requestTimer = nil end
        end
    end
end)
