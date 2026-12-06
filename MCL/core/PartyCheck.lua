




local _, MCLcore = ...
local L = MCLcore.L or {}

MCLcore.PartyCheck= {}
local PartyCheck = MCLcore.PartyCheck


local PREFIX = "MCL_PARTY"


local MSG_REQUEST  = "REQ"   
local MSG_RESPONSE = "RSP"   


local pendingRequest   = false
local requestTimeout   = 8        
local responses        = {}       
local timerHandle      = nil






local function GetGroupChannel()
    if IsInRaid() then
        return "RAID"
    elseif IsInGroup() then
        return "PARTY"
    end
    return nil
end


local function GetMyFullName()
    local name, realm = UnitFullName("player")
    if not realm or realm == "" then
        realm = GetNormalizedRealmName()
    end
    if realm and realm ~= "" then
        return name .. "-" .. realm
    end
    return name
end


local function ShortName(fullName)
    if not fullName then return "?" end
    local myRealm = GetNormalizedRealmName()
    local name, realm = fullName:match("^(.+)-(.+)$")
    if name and realm and realm == myRealm then
        return name
    end
    return fullName
end


local function GetMyMountCounts()
    
    local collected = MCLcore.collected or 0
    local total     = MCLcore.total or 0
    if total > 0 then
        return collected, total
    end

    
    if MCLcore.stats then
        for _, sectionData in pairs(MCLcore.stats) do
            if type(sectionData) == "table" then
                if sectionData.collected and sectionData.total then
                    collected = collected + sectionData.collected
                    total     = total + sectionData.total
                end
            end
        end
        if total > 0 then
            return collected, total
        end
    end

    
    if MCLcore.mountList then
        local region = GetCVar("portal")
        for _, section in pairs(MCLcore.mountList) do
            if type(section) == "table" then
                local categories = section.categories or section
                for fieldKey, field in pairs(categories) do
                    if type(field) == "table" and field.mounts then
                        for _, mountEntry in pairs(field.mounts) do
                            
                            local mountID
                            local entryStr = tostring(mountEntry)
                            if entryStr:sub(1, 1) == "m" then
                                mountID = tonumber(entryStr:sub(2))
                            else
                                mountID = C_MountJournal.GetMountFromItem(mountEntry)
                            end
                            if mountID then
                                total = total + 1
                                if IsMountCollected(mountID) then
                                    collected = collected + 1
                                end
                            end
                        end
                    end
                end
            end
        end
        if total > 0 then
            return collected, total
        end
    end

    
    local mountIDs = C_MountJournal.GetMountIDs()
    if mountIDs then
        total = #mountIDs
        collected = 0
        for _, id in ipairs(mountIDs) do
            local _, _, _, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(id)
            if isCollected then
                collected = collected + 1
            end
        end
    end

    return collected, total
end





local function PrintHeader()
    print("|cff00CCFF[MCL]|r |cFFFFFFFF" .. L["Mount Collection – Party Check"] .. "|r")
end

local function PrintResults()
    PrintHeader()

    if not next(responses) then
        print("|cff00CCFF[MCL]|r " .. L["No other MCL users responded."])
        return
    end

    
    local sorted = {}
    for name, data in pairs(responses) do
        table.insert(sorted, { name = name, collected = data.collected, total = data.total })
    end
    table.sort(sorted, function(a, b) return a.collected > b.collected end)

    for i, entry in ipairs(sorted) do
        local pct = 0
        if entry.total > 0 then
            pct = math.floor((entry.collected / entry.total) * 100)
        end
        
        local colour
        if pct >= 75 then
            colour = "|cFF00FF00"
        elseif pct >= 40 then
            colour = "|cFFFFFF00"
        else
            colour = "|cFFFF4444"
        end
        print(string.format("  |cFFFFFFFF%d.|r %s – %s%d/%d (%d%%)|r",
            i, ShortName(entry.name), colour, entry.collected, entry.total, pct))
    end
end






function PartyCheck:SendRequest()
    local channel = GetGroupChannel()
    if not channel then
        print("|cff00CCFF[MCL]|r " .. L["You are not in a party or raid."])
        return
    end

    
    pendingRequest = true
    responses = {}

    
    local myCollected, myTotal = GetMyMountCounts()
    responses[GetMyFullName()] = { collected = myCollected, total = myTotal }

    
    C_ChatInfo.SendAddonMessage(PREFIX, MSG_REQUEST, channel)

    print("|cff00CCFF[MCL]|r " .. L["Scanning group for MCL users..."])

    
    if timerHandle then
        timerHandle:Cancel()
    end
    timerHandle = C_Timer.NewTimer(requestTimeout, function()
        pendingRequest = false
        PrintResults()
        timerHandle = nil
    end)
end





local function OnAddonMessage(prefix, message, distribution, sender)
    if prefix ~= PREFIX then return end

    if message == MSG_REQUEST then
        
        local channel = GetGroupChannel()
        if not channel then return end
        local collected, total = GetMyMountCounts()
        local payload = MSG_RESPONSE .. "|" .. collected .. "|" .. total
        C_ChatInfo.SendAddonMessage(PREFIX, payload, channel)

    elseif message:sub(1, #MSG_RESPONSE) == MSG_RESPONSE and pendingRequest then
        
        local _, colStr, totStr = strsplit("|", message)
        local collected = tonumber(colStr) or 0
        local total     = tonumber(totStr) or 0
        responses[sender] = { collected = collected, total = total }
    end
end





local eventFrame = CreateFrame("Frame")
C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
eventFrame:RegisterEvent("CHAT_MSG_ADDON")
eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "CHAT_MSG_ADDON" then
        OnAddonMessage(...)
    end
end)
