






local _, MCLcore = ...

MCLcore.Widgets = {}
local W = MCLcore.Widgets
local C = MCLcore.C
local L   


local function GetL()
    if not L then L = MCLcore.L or {} end
    return L
end





function W:GetStatusBarTexture()
    local tex = C.TEXTURES.STATUS_BAR
    
    
    if not MCLcore.media then
        local ok, media = pcall(LibStub, "LibSharedMedia-3.0", true)
        if ok and media then MCLcore.media = media end
    end
    if MCL_SETTINGS and MCL_SETTINGS.statusBarTexture and MCLcore.media then
        local custom = MCLcore.media:Fetch("statusbar", MCL_SETTINGS.statusBarTexture)
        if custom then tex = custom end
    end
    return tex
end



















function W:CreateCheckbox(opts)
    local parent = opts.parent
    local cb = CreateFrame("CheckButton", nil, parent)
    cb:SetSize(C.DIMS.CB_SIZE, C.DIMS.CB_SIZE)

    
    if opts.anchorPoint then
        cb:SetPoint(unpack(opts.anchorPoint))
    else
        local x = opts.x or 12
        local y = opts.y or 0
        cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    end

    
    local settingKey = opts.settingKey
    local defaultOn = opts.defaultOn
    if defaultOn == nil then defaultOn = true end
    local invertLogic = opts.invertLogic or false

    if settingKey then
        local raw = MCL_SETTINGS[settingKey]
        if raw == nil then
            cb:SetChecked(defaultOn)
        else
            cb:SetChecked(invertLogic and not raw or raw)
        end
    else
        cb:SetChecked(defaultOn)
    end

    
    cb.originalOnClick = function(self)
        local checked = self:GetChecked()
        if settingKey then
            MCL_SETTINGS[settingKey] = invertLogic and not checked or checked
        end
        if opts.onClick then opts.onClick(self, checked) end
    end

    
    self:StyleCheckbox(cb)

    
    local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    lbl:SetPoint("LEFT", cb, "RIGHT", C.DIMS.CB_LABEL_OFFSET, 0)
    lbl:SetText(GetL()[opts.label] or opts.label or "")
    lbl:SetTextColor(unpack(opts.labelColor or C.COLORS.LABEL))

    return cb, lbl
end






function W:StyleCheckbox(checkbox)
    checkbox:SetNormalTexture("")
    checkbox:SetPushedTexture("")
    checkbox:SetHighlightTexture("")
    checkbox:SetCheckedTexture("")

    local bg = checkbox:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(unpack(C.COLORS.CB_BG_OFF))

    local border = CreateFrame("Frame", nil, checkbox, "BackdropTemplate")
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:SetBackdrop(MCL_PixelBackdrop(border, C.BACKDROP.BORDER_ONLY))
    border:SetBackdropBorderColor(unpack(C.COLORS.CB_BORDER_OFF))
    checkbox.borderFrame = border

    local check = checkbox:CreateTexture(nil, "OVERLAY")
    check:SetSize(C.DIMS.CB_CHECK_SIZE, C.DIMS.CB_CHECK_SIZE)
    check:SetPoint("CENTER")
    check:SetTexture(C.TEXTURES.CHECKBOX)
    check:SetDesaturated(true)
    check:SetVertexColor(unpack(C.COLORS.ACCENT_BLUE))
    check:Hide()
    checkbox.checkMark = check

    local function updateVisuals()
        if checkbox:GetChecked() then
            bg:SetColorTexture(unpack(C.COLORS.CB_BG_ON))
            border:SetBackdropBorderColor(unpack(C.COLORS.CB_BORDER_ON))
            check:Show()
        else
            bg:SetColorTexture(unpack(C.COLORS.CB_BG_OFF))
            border:SetBackdropBorderColor(unpack(C.COLORS.CB_BORDER_OFF))
            check:Hide()
        end
    end

    checkbox:SetScript("OnClick", function(self)
        updateVisuals()
        if self.originalOnClick then self.originalOnClick(self) end
    end)
    checkbox:SetScript("OnEnter", function()
        border:SetBackdropBorderColor(unpack(C.COLORS.CB_BORDER_HOVER))
    end)
    checkbox:SetScript("OnLeave", function()
        updateVisuals()
    end)

    updateVisuals()
    return updateVisuals
end
















function W:CreateProgressBar(opts)
    local parent = opts.parent
    local pBar = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")

    
    pBar:SetBackdrop(MCL_PixelBackdrop(pBar, C.BACKDROP.PANEL))
    pBar:SetBackdropColor(unpack(C.COLORS.PB_BG))
    pBar:SetBackdropBorderColor(unpack(C.COLORS.PB_BORDER))

    
    local tex = self:GetStatusBarTexture()
    pBar:SetStatusBarTexture(tex)
    local barTex = pBar:GetStatusBarTexture()
    if barTex then
        barTex:SetHorizTile(false)
        barTex:SetVertTile(false)
    end

    pBar:SetMinMaxValues(0, 100)
    pBar:SetValue(0)

    
    if opts.width then
        pBar:SetWidth(opts.width)
    end
    pBar:SetHeight(opts.height or C.DIMS.PB_HEIGHT)

    if opts.anchor then
        pBar:SetPoint(unpack(opts.anchor))
    elseif not opts.width then
        
        pBar:SetAllPoints(parent)
    end

    
    if opts.showText ~= false then
        pBar.Text = pBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        pBar.Text:SetPoint("CENTER", pBar, "CENTER", 0, 0)
        pBar.Text:SetTextColor(unpack(C.COLORS.PB_TEXT))
    end

    
    if opts.registerGlobal ~= false then
        MCLcore.statusBarFrames = MCLcore.statusBarFrames or {}
        table.insert(MCLcore.statusBarFrames, pBar)
    end

    
    if opts.total and opts.collected then
        self:UpdateProgressBar(pBar, opts.total, opts.collected)
    end

    return pBar
end





function W:UpdateProgressBar(frame, total, collected)
    if not frame then return frame end
    if total == nil and collected == nil then return frame end

    if total == 0 then
        if MCLcore.Anim then MCLcore.Anim:Cancel(frame, "barvalue") end
        frame.val = nil
        frame:SetValue(0)
        if frame.Text then frame.Text:SetText("0/0 (0%)") end
        frame:SetStatusBarColor(unpack(C.COLORS.PB_GRAY))
        return frame
    end

    local previousPct = frame.val
    frame.collected = collected
    frame.total     = total
    local pct = (collected / total) * 100
    frame.val = pct

    
    
    
    if MCLcore.Anim and previousPct ~= nil and MCLcore.Anim:CanAnimateBar(frame) then
        MCLcore.Anim:BarTo(frame, pct)
        if pct > previousPct + 0.01 then
            MCLcore.Anim:BarSweep(frame)
        end
    else
        if MCLcore.Anim then MCLcore.Anim:Cancel(frame, "barvalue") end
        frame:SetValue(pct)
    end

    if frame.Text then
        frame.Text:SetText(collected .. "/" .. total .. " (" .. math.floor(pct) .. "%)")
    end

    
    local colors = MCL_SETTINGS and MCL_SETTINGS.progressColors
    if not colors then
        
        if pct < C.PROGRESS_THRESHOLDS.LOW then
            frame:SetStatusBarColor(unpack(C.PROGRESS_FALLBACK.LOW))
        elseif pct < C.PROGRESS_THRESHOLDS.MEDIUM then
            frame:SetStatusBarColor(unpack(C.PROGRESS_FALLBACK.MEDIUM))
        elseif pct < C.PROGRESS_THRESHOLDS.HIGH then
            frame:SetStatusBarColor(unpack(C.PROGRESS_FALLBACK.HIGH))
        else
            frame:SetStatusBarColor(unpack(C.PROGRESS_FALLBACK.COMPLETE))
        end
    else
        if pct < C.PROGRESS_THRESHOLDS.LOW then
            frame:SetStatusBarColor(colors.low.r, colors.low.g, colors.low.b)
        elseif pct < C.PROGRESS_THRESHOLDS.MEDIUM then
            frame:SetStatusBarColor(colors.medium.r, colors.medium.g, colors.medium.b)
        elseif pct < C.PROGRESS_THRESHOLDS.HIGH then
            frame:SetStatusBarColor(colors.high.r, colors.high.g, colors.high.b)
        else
            frame:SetStatusBarColor(colors.complete.r, colors.complete.g, colors.complete.b)
        end
    end

    
    local tex = self:GetStatusBarTexture()
    frame:SetStatusBarTexture(tex)
    local barTex = frame:GetStatusBarTexture()
    if barTex then
        barTex:SetHorizTile(false)
        barTex:SetVertTile(false)
    end

    return frame
end




















function W:CreateWaypointButton(opts)
    local parent = opts.parent
    local mapID  = opts.mapID
    local wx     = opts.x
    local wy     = opts.y
    local title  = opts.title or "Mount"
    local style  = opts.style or "blue"

    
    local borderColor, borderHover, iconColor, textColor, textFlash
    if style == "quest" then
        borderColor = C.COLORS.WP_QUEST_BORDER
        borderHover = C.COLORS.WP_QUEST_BORDER_HOVER
        iconColor   = C.COLORS.WP_QUEST_ICON
        textColor   = C.COLORS.WP_QUEST_TEXT
        textFlash   = C.COLORS.GREEN_FLASH
    else
        borderColor = C.COLORS.WP_BORDER
        borderHover = C.COLORS.WP_BORDER_HOVER
        iconColor   = C.COLORS.WP_ICON
        textColor   = C.COLORS.WP_TEXT
        textFlash   = C.COLORS.GREEN_FLASH
    end

    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(opts.width or C.DIMS.WP_BUTTON_WIDTH, C.DIMS.WP_BUTTON_HEIGHT)
    btn:SetBackdrop(MCL_PixelBackdrop(btn, C.BACKDROP.PANEL))
    btn:SetBackdropColor(unpack(C.COLORS.WP_BG))
    btn:SetBackdropBorderColor(unpack(borderColor))

    
    if opts.anchor then
        btn:SetPoint(unpack(opts.anchor))
    end

    
    if opts.showIcon ~= false then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(C.DIMS.WP_ICON_SIZE, C.DIMS.WP_ICON_SIZE)
        icon:SetPoint("LEFT", btn, "LEFT", 4, 0)
        icon:SetTexture(C.TEXTURES.PIN_ICON)
        icon:SetVertexColor(unpack(iconColor))
        btn.icon = icon
    end

    
    local wpText = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    if btn.icon then
        wpText:SetPoint("LEFT", btn.icon, "RIGHT", 3, 0)
    else
        wpText:SetPoint("CENTER")
    end
    wpText:SetText(GetL()["Waypoint"] or "Waypoint")
    wpText:SetTextColor(unpack(textColor))
    btn.label = wpText

    
    btn:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(unpack(borderHover))
        self:SetBackdropColor(unpack(C.COLORS.WP_BG_HOVER))
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(unpack(borderColor))
        self:SetBackdropColor(unpack(C.COLORS.WP_BG))
    end)

    
    btn:SetScript("OnClick", function()
        local normX = wx / 100
        local normY = wy / 100
        if TomTom and TomTom.AddWaypoint then
            TomTom:AddWaypoint(mapID, normX, normY, {
                title      = title,
                persistent = false,
                minimap    = true,
                world      = true,
            })
        else
            local vector = CreateVector2D(normX, normY)
            C_Map.SetUserWaypoint(UiMapPoint.CreateFromVector2D(mapID, vector))
            C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
        OpenWorldMap(mapID)
        
        wpText:SetTextColor(unpack(textFlash))
        wpText:SetText(GetL()["Set!"] or "Set!")
        C_Timer.After(C.TIMING.WAYPOINT_FLASH, function()
            if wpText then
                wpText:SetTextColor(unpack(textColor))
                wpText:SetText(GetL()["Waypoint"] or "Waypoint")
            end
        end)
    end)

    return btn
end













function W:CreateSettingsCard(opts)
    local parent = opts.parent
    local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    card:SetHeight(opts.height or 120)
    card:SetBackdrop(MCL_PixelBackdrop(card, C.BACKDROP.PANEL))
    card:SetBackdropColor(unpack(C.COLORS.CARD_BG))
    card:SetBackdropBorderColor(unpack(C.COLORS.BORDER_DIM))

    if opts.width then
        card:SetWidth(opts.width)
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, opts.yOffset or 0)
    else
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, opts.yOffset or 0)
        card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -15, opts.yOffset or 0)
    end

    
    local header = card:CreateTexture(nil, "ARTWORK")
    header:SetColorTexture(unpack(C.COLORS.HEADER_BG))
    header:SetHeight(24)
    header:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -1)

    local titleText = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleText:SetPoint("LEFT", header, "LEFT", 10, 0)
    titleText:SetText(GetL()[opts.title] or opts.title or "")
    titleText:SetTextColor(unpack(C.COLORS.ACCENT_BLUE))
    card.titleText = titleText

    return card
end
