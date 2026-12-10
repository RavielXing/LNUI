local _, Cell = ...
local F = Cell.funcs
local hiddenParent = CreateFrame("Frame", nil, _G.UIParent)
hiddenParent:SetAllPoints()
hiddenParent:Hide()

local function HideFrame(frame)
    if not frame then return end
    frame:UnregisterAllEvents()
    frame:Hide()
    frame:SetParent(hiddenParent)
    local health = frame.healthBar or frame.healthbar

    if health then
        health:UnregisterAllEvents()
    end

    local power = frame.manabar

    if power then
        power:UnregisterAllEvents()
    end

    local spell = frame.castBar or frame.spellbar

    if spell then
        spell:UnregisterAllEvents()
    end

    local altpowerbar = frame.powerBarAlt

    if altpowerbar then
        altpowerbar:UnregisterAllEvents()
    end

    local buffFrame = frame.BuffFrame

    if buffFrame then
        buffFrame:UnregisterAllEvents()
    end

    local petFrame = frame.PetFrame

    if petFrame then
        petFrame:UnregisterAllEvents()
    end
end

local function HideSUFParty()

    if _G.SUFHeaderparty then
        _G.SUFHeaderparty:UnregisterAllEvents()
        _G.SUFHeaderparty:SetParent(hiddenParent)
    end
end

local function HideSUFRaid()

    if _G.SUFHeaderraid then
        _G.SUFHeaderraid:UnregisterAllEvents()
        _G.SUFHeaderraid:SetParent(hiddenParent)
    end
end

local function ApplySUFHide()
    if not CellDB or not CellDB["general"] then return end
    if CellDB["general"]["hideBlizzardParty"] then HideSUFParty() end
    if CellDB["general"]["hideBlizzardRaid"]  then HideSUFRaid()  end
end

local sufFrame = CreateFrame("Frame")
sufFrame:RegisterEvent("ADDON_LOADED")
sufFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
sufFrame:SetScript("OnEvent", function(self, event, addonName)

    if event == "ADDON_LOADED" and addonName == "ShadowedUnitFrames" then
        self:UnregisterEvent("ADDON_LOADED")
        ApplySUFHide()
        C_Timer.After(1, ApplySUFHide)
        C_Timer.After(3, ApplySUFHide)
    elseif event == "PLAYER_ENTERING_WORLD" then
        ApplySUFHide()
    end
end)

function F.HideBlizzardParty()
    HideSUFParty()

    if _G.CompactPartyFrame then
        _G.CompactPartyFrame:UnregisterAllEvents()
        _G.CompactPartyFrame:SetParent(hiddenParent)
    end

    if _G.PartyFrame then
        _G.PartyFrame:UnregisterAllEvents()
        _G.PartyFrame:SetScript("OnShow", nil)

        if _G.PartyFrame.PartyMemberFramePool then
            for frame in _G.PartyFrame.PartyMemberFramePool:EnumerateActive() do
                HideFrame(frame)
            end
        end

        HideFrame(_G.PartyFrame)
    else
        for i = 1, 4 do
            HideFrame(_G["PartyMemberFrame"..i])
            HideFrame(_G["CompactPartyMemberFrame"..i])
        end

        if _G.PartyMemberBackground then
            HideFrame(_G.PartyMemberBackground)
        end
    end
end

function F.HideBlizzardRaid()
    HideSUFRaid()

    if _G.CompactRaidFrameContainer then
        _G.CompactRaidFrameContainer:UnregisterAllEvents()
        _G.CompactRaidFrameContainer:SetParent(hiddenParent)
    end
end

function F.HideBlizzardRaidManager()

    if CompactRaidFrameManager_SetSetting then
        CompactRaidFrameManager_SetSetting("IsShown", "0")
    end

    if _G.CompactRaidFrameManager then
        _G.CompactRaidFrameManager:UnregisterAllEvents()
        _G.CompactRaidFrameManager:SetParent(hiddenParent)
    end
end