U1PLUG["Focuser"] = function()
    -- Configuration
    local MODIFIER = "shift"  -- shift, alt or ctrl
    local MOUSE_BUTTON = "1"  -- 1 = left, 2 = right, 3 = middle, 4 and 5 = thumb buttons
    
    -- Local functions
    local function SetFocusHotkey(frame)
        if frame and frame.SetAttribute then
            frame:SetAttribute(MODIFIER.."-type"..MOUSE_BUTTON, "focus")
        end
    end
    
    local function CreateFrame_Hook(type, name, parent, template)
        if template and template == "SecureUnitButtonTemplate" then
            local frame = name and _G[name] or nil
            if frame then
                SetFocusHotkey(frame)
            end
        end
    end
    
    -- Hook CreateFrame to handle new unit frames
    hooksecurefunc("CreateFrame", CreateFrame_Hook)
    
    -- Keybinding override for models and other non-unit frame elements
    local focusButton = CreateFrame("CheckButton", "FocuserButton", UIParent, "SecureActionButtonTemplate")
    focusButton:SetAttribute("type1", "macro")
    focusButton:SetAttribute("macrotext", "/focus mouseover")
    focusButton:RegisterForClicks("AnyDown", "AnyUp")
    
    -- Set up the override binding
    SetOverrideBindingClick(focusButton, true, MODIFIER.."-BUTTON"..MOUSE_BUTTON, "FocuserButton")
    
    -- Default unit frames list (Blizzard frames)
    local defaultUnitFrames = {
        "PlayerFrame",
        "PetFrame",
        "TargetFrame",
        "TargetofTargetFrame",
        "FocusFrame",
        "FocusFrameToT",
    }
    
    -- Party frames
    for i = 1, 4 do
        table.insert(defaultUnitFrames, "PartyMemberFrame"..i)
        table.insert(defaultUnitFrames, "PartyMemberFrame"..i.."PetFrame")
    end
    
    -- ElvUI unit frames (if present)
    local elvUIFrames = {
        "ElvUF_Player",
        "ElvUF_Target",
        "ElvUF_TargetTarget",
        "ElvUF_Focus",
        "ElvUF_FocusTarget",
    }
    
    -- Party frames for ElvUI
    for i = 1, 5 do
        table.insert(elvUIFrames, "ElvUF_PartyGroup1UnitButton"..i)
    end
    
    -- Raid frames for ElvUI (up to 8 groups of 5)
    for group = 1, 8 do
        for unit = 1, 5 do
            table.insert(elvUIFrames, "ElvUF_Raid40Group"..group.."UnitButton"..unit)
        end
    end
    
    -- Apply focus hotkey to all frames
    local function InitializeFrames()
        -- Process default unit frames
        for _, frameName in ipairs(defaultUnitFrames) do
            local frame = _G[frameName]
            SetFocusHotkey(frame)
        end
        
        -- Process ElvUI frames only if ElvUI is loaded
        if ElvUI then
            for _, frameName in ipairs(elvUIFrames) do
                local frame = _G[frameName]
                SetFocusHotkey(frame)
            end
        end
    end
    
    -- Run initialization when player logs in
    local function OnEvent(self, event, ...)
        if event == "PLAYER_LOGIN" then
            InitializeFrames()
            self:UnregisterEvent("PLAYER_LOGIN")
        end
    end
    
    -- Create event frame for PLAYER_LOGIN
    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("PLAYER_LOGIN")
    eventFrame:SetScript("OnEvent", OnEvent)
end