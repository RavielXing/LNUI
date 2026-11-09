
local addonName, addonTable = ...

local SOULWELL_MSG_PREFIX = "DIGUA_SOULWELL" 
local SOULWELL_SPELL_ID = 29893 
local WARLOCK_CLASS = "WARLOCK" 
local SOULWELL_MSG_VERSION = "DIGUA3" 

local DEBOUNCE_INTERVAL = 10 
local lastSendTime = 0 

C_ChatInfo.RegisterAddonMessagePrefix(SOULWELL_MSG_PREFIX)

local function GetMyInstanceSignature()
    local _, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType == "none" then return nil end
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    return instanceID or 0, mapID or 0
end

local castFrame = CreateFrame("Frame")
castFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
castFrame:SetScript("OnEvent", function(self, event, unitTarget, castGUID, spellID)
    if event ~= "UNIT_SPELLCAST_SUCCEEDED" then return end
    if InCombatLockdown() then return end 
    if unitTarget ~= "player" then return end 
    if spellID ~= SOULWELL_SPELL_ID then return end 
    if UnitClassBase("player") ~= WARLOCK_CLASS then return end 

    local channel
    if IsInRaid() then
        channel = "RAID"
    elseif IsInGroup() then
        channel = "PARTY"
    end
    local instanceID, mapID = GetMyInstanceSignature()
    if channel and instanceID and GetTime() - lastSendTime >= DEBOUNCE_INTERVAL then
        lastSendTime = GetTime()
        local msg = table.concat({ SOULWELL_MSG_VERSION, instanceID, mapID }, ":")
        C_ChatInfo.SendAddonMessage(SOULWELL_MSG_PREFIX, msg, channel) 
    end
end)

local function FindGroupUnit(bare, sender)
    if IsInRaid() then
        for i = 1, 40 do
            local unit = "raid" .. i
            local n = UnitName(unit)
            if n and (n == bare or n == sender) then return unit end
        end
    elseif IsInGroup() then
        for i = 1, 4 do
            local unit = "party" .. i
            local n = UnitName(unit)
            if n and (n == bare or n == sender) then return unit end
        end
    end
    return nil
end

local msgFrame = CreateFrame("Frame")
local lastPlayTime = 0 
msgFrame:RegisterEvent("CHAT_MSG_ADDON")
msgFrame:SetScript("OnEvent", function(self, event, prefix, message, channel, sender)
    if InCombatLockdown() then return end

    if issecretvalue and (issecretvalue(prefix) or issecretvalue(message) or issecretvalue(sender)) then return end
    if issecrettable and (issecrettable(prefix) or issecrettable(message) or issecrettable(sender)) then return end

    if prefix ~= SOULWELL_MSG_PREFIX then return end 
    if not sender or not message then return end

    local bare = strsplit("-", sender)
    if bare == UnitName("player") then return end 

    local unit = FindGroupUnit(bare, sender)
    if not unit then return end

    local ver, sInstanceID, sMapID = strsplit(":", message)
    if ver ~= SOULWELL_MSG_VERSION then return end 
    sInstanceID = tonumber(sInstanceID)
    sMapID = tonumber(sMapID)
    if not sInstanceID or not sMapID then return end 

    local myInstanceID, myMapID = GetMyInstanceSignature()
    if not myInstanceID then return end 
    if sInstanceID ~= myInstanceID then return end 
    if sMapID ~= myMapID then return end 

    if GetTime() - lastPlayTime >= DEBOUNCE_INTERVAL then
        lastPlayTime = GetTime()
        PlaySoundFile(addonTable.GetMediaPath() .. "NaTang.ogg", DiGuaTimelineAudioHelper.audioChannel)
    end
end)

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")

frame:SetScript("OnEvent", function(self, event, text, playerName)
    if InCombatLockdown() then return end

    if issecretvalue and issecretvalue(text) then return end
    if issecrettable and issecrettable(text) then return end

    if not text or not playerName then return end

    if not UnitInParty(playerName) and not UnitInRaid(playerName) then
        return
    end

    if string.find(text, "供大家享用") then
        PlaySoundFile(addonTable.GetMediaPath() .. "QuChiDaCan.ogg", DiGuaTimelineAudioHelper.audioChannel)
    end
end)