U1PLUG["na"] = function()

local function BuffMaster_81244f624fe0b105f47a78834d1c8775(buffIcon)

    if buffIcon.buttonInfo.expirationTime then
        local duration = buffIcon.Duration
        duration:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
        duration:SetText("|cff00ff00N/A|r");
        duration:Show();
    end
end

if BuffFrame.auraFrames then
    for _, Bufficon in ipairs(BuffFrame.auraFrames) do
        hooksecurefunc(Bufficon, "Update", BuffMaster_81244f624fe0b105f47a78834d1c8775);
    end
end

if DebuffFrame.auraFrames then
    for _, DeBufficon in ipairs(DebuffFrame.auraFrames) do
        if DeBufficon.OnUpdate then
            hooksecurefunc(DeBufficon, "Update", BuffMaster_81244f624fe0b105f47a78834d1c8775);
        end
    end
end
end
