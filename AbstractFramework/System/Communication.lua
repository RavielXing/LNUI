local AF = _G.AbstractFramework

local Comm = AF.Libs.Comm
local GetChannelName = GetChannelName
local JoinTemporaryChannel = JoinTemporaryChannel
local LeaveChannelByName = LeaveChannelByName
local InCombatLockdown = InCombatLockdown
local IsInGuild = IsInGuild
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local ChatFrame_RemoveChannel = ChatFrame_RemoveChannel

function AF.RegisterComm(prefix, callback)
    Comm:RegisterComm(prefix, function(prefix, encoded, channel, sender)
        local data = AF.Deserialize(encoded, true)
        callback(data, sender, channel)
    end)
end

function AF.UnregisterComm(prefix)
    Comm:UnregisterComm(prefix)
end

function AF.SendCommMessage_Whisper(prefix, data, target, priority, callbackFn, callbackArg, isSerializedData)
    local encoded = isSerializedData and data or AF.Serialize(data, true)
    Comm:SendCommMessage(prefix, encoded, "WHISPER", target, priority, callbackFn, callbackArg)
end

function AF.SendCommMessage_Group(prefix, data, priority, callbackFn, callbackArg, isSerializedData)
    local channel
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        channel = "INSTANCE_CHAT"
    elseif IsInRaid() then
        channel = "RAID"
    elseif IsInGroup(LE_PARTY_CATEGORY_HOME) then
        channel = "PARTY"
    end
    if not channel then
        AF.Debug(AF.GetColorStr("lightred") .. "SendCommMessage_Group, not in a group")
    else
        local encoded = isSerializedData and data or AF.Serialize(data, true)
        Comm:SendCommMessage(prefix, encoded, channel, nil, priority, callbackFn, callbackArg)
    end
end

function AF.SendCommMessage_Guild(prefix, data, isOfficer, priority, callbackFn, callbackArg, isSerializedData)
    if not IsInGuild() then
        AF.Debug(AF.GetColorStr("lightred") .. "SendCommMessage_Guild, not in a guild")
    else
        local encoded = isSerializedData and data or AF.Serialize(data, true)
        Comm:SendCommMessage(prefix, encoded, isOfficer and "OFFICER" or "GUILD", nil, priority, callbackFn, callbackArg)
    end
end

function AF.SendCommMessage_Channel(prefix, data, channelName, priority, callbackFn, callbackArg, isSerializedData)
    local channelId = GetChannelName(channelName)
    if channelId == 0 then
        AF.Debug(AF.GetColorStr("lightred") .. "SendCommMessage_Channel, channel not found: " .. channelName)
    else
        local encoded = isSerializedData and data or AF.Serialize(data, true)
        Comm:SendCommMessage(prefix, encoded, "CHANNEL", channelId, priority, callbackFn, callbackArg)
    end
end

local registeredChannels = {

}
AF.registeredChannels = registeredChannels

local function DoJoin(channelName)
    local channelID = GetChannelName(channelName)
    if channelID == 0 then
        JoinTemporaryChannel(channelName)
        C_Timer.After(1, function()
            DoJoin(channelName) -- check if joined
        end)
    elseif registeredChannels[channelName] ~= channelID then
        registeredChannels[channelName] = channelID
        AF.Fire("AF_JOIN_TEMP_CHANNEL", channelName, channelID)

        for i = 1, 10 do
            if _G["ChatFrame" .. i] then
                ChatFrame_RemoveChannel(_G["ChatFrame" .. i], channelName)
            end
        end
    end
end

function AF.RegisterTemporaryChannel(channelName, joinNow)
    assert(type(channelName) == "string", "channelName must be a string")
    if not registeredChannels[channelName] or registeredChannels[channelName] == -1 then
        registeredChannels[channelName] = 0
    end
    if joinNow then
        DoJoin(channelName)
    end
end

-- leave
local function DoLeave(channelName)
    local channelID = GetChannelName(channelName)
    if channelID ~= 0 then
        LeaveChannelByName(channelName)
        C_Timer.After(1, function()
            DoLeave(channelName) -- check if left
        end)
    else
        registeredChannels[channelName] = nil
        AF.Fire("AF_LEAVE_TEMP_CHANNEL", channelName)
    end
end

function AF.UnregisterChannel(channelName, leaveNow)
    assert(type(channelName) == "string", "channelName must be a string")
    registeredChannels[channelName] = -1
    if leaveNow then
        DoLeave(channelName)
    end
end

local function CheckAllRegisteredChannels()
    if InCombatLockdown() then return end
    for name, id in pairs(registeredChannels) do
        if id == -1 then
            DoLeave(name)
        else
            DoJoin(name)
        end
    end
end

AF.CreateBasicEventHandler(AF.GetDelayedInvoker(9, CheckAllRegisteredChannels), "PLAYER_ENTERING_WORLD")

local blockedChannels = {}

local tip = CHAT_CONFIG_CHANNEL_SETTINGS_TITLE_WITH_DRAG_INSTRUCTIONS
tip = tip:gsub("（", "(")
tip = tip:gsub("）", ")")
tip = tip:match("%((.+)%)")

hooksecurefunc("ChatConfig_CreateCheckboxes", function(frame, checkBoxTable, checkBoxTemplate, title)
    local name = frame:GetName()
    if name == "ChatConfigChannelSettingsLeft" then
        for i = 1, #checkBoxTable do
            local checkBox = _G[name .. "Checkbox" .. i]
            if checkBoxTable[i].channelName and blockedChannels[checkBoxTable[i].channelName] then
                AF.ShowMask(checkBox, AF.WrapTextInColor(tip, "firebrick"))
                if not checkBox._dragHooked then
                    checkBox._dragHooked = true
                    AF.ClearPoints(checkBox.mask.text)
                    checkBox.mask.text:SetPoint("RIGHT", checkBox.CloseChannel, "LEFT", -5, 0)
                    checkBox.mask:RegisterForDrag("LeftButton")
                    checkBox.mask:SetScript("OnDragStart", function()
                        checkBox:GetScript("OnDragStart")(checkBox)
                    end)
                end
            else
                AF.HideMask(checkBox)
            end
        end
    end
end)

function AF.BlockChatConfigFrameInteractionForChannel(channelName)
    blockedChannels[channelName] = true
end