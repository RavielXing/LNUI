local AF = select(2, ...)

function AF.CreateGlow(parent, color, size)
    size = size or 4
    parent.glow = parent.glow or CreateFrame("Frame", nil, parent, "BackdropTemplate")
    AF.SetBackdrop(parent.glow, {edgeFile = AF.GetTexture("StaticGlow"), edgeSize = size})
    AF.SetOutside(parent.glow, parent, size)
    color = color or AF.GetAddonAccentColorName()

    if type(color) == "string" then
        parent.glow:SetBackdropBorderColor(AF.GetColorRGB(color))
    elseif type(color) == "table" then
        parent.glow:SetBackdropBorderColor(AF.UnpackColor(color))
    end

    return parent.glow
end

function AF.ShowNormalGlow(parent, color, size, autoHide)

    if not parent.normalGlow then
        parent.normalGlow = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        AF.SetFrameLevel(parent.normalGlow, -1)

        if autoHide then
            parent.normalGlow:SetScript("OnHide", function() parent.normalGlow:Hide() end)
        end

        AF.AddToPixelUpdater_OnShow(parent.normalGlow)
    end

    parent.normalGlow.size = size or parent.normalGlow.size or 5
    parent.normalGlow.color = color or parent.normalGlow.color or "accent"
    AF.SetBackdrop(parent.normalGlow, {edgeFile = AF.GetTexture("StaticGlow"), edgeSize = parent.normalGlow.size})
        AF.SetOutside(parent.normalGlow, parent, parent.normalGlow.size)

    if type(parent.normalGlow.color) == "string" then
        parent.normalGlow:SetBackdropBorderColor(AF.GetColorRGB(parent.normalGlow.color))
    elseif type(parent.normalGlow.color) == "table" then
        parent.normalGlow:SetBackdropBorderColor(AF.UnpackColor(parent.normalGlow.color))
    end

    parent.normalGlow:Show()
end

function AF.HideNormalGlow(parent)

    if parent.normalGlow then
        parent.normalGlow:Hide()
    end
end

function AF.ShowCalloutGlow(parent, blink, autoHide, relativeFrameLevel)

    if not parent.calloutGlow then
        parent.calloutGlow = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        AF.SetBackdrop(parent.calloutGlow, {edgeFile = AF.GetTexture("CalloutGlow"), edgeSize = 7})
        parent.calloutGlow:SetBorderBlendMode("ADD")
        AF.SetOutside(parent.calloutGlow, parent, 4)
        AF.SetFrameLevel(parent.calloutGlow, relativeFrameLevel or -1)

        if autoHide then
            parent.calloutGlow:SetScript("OnHide", function() parent.calloutGlow:Hide() end)
        end

        if blink then
            AF.CreateBlinkAnimation(parent.calloutGlow, 0.5)
        end

        AF.AddToPixelUpdater_OnShow(parent.calloutGlow)
    end

    parent.calloutGlow:Show()
end

function AF.HideCalloutGlow(parent)

    if parent.calloutGlow then
        parent.calloutGlow:Hide()
    end
end