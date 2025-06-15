U1PLUG["VersionChecker"] = function()

local addonName = "VersionChecker"
local VC = CreateFrame("Frame")
local prefix = "LNui_Version"
local version = 325
local minVersion = 1.0

-- 存储数据库
VC_DB = VC_DB or { 
    lastNotify = 0,
}

-- 初始化
VC:RegisterEvent("PLAYER_LOGIN")
VC:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        self:Initialize()
    end
end)

function VC:Initialize()
    -- 注册版本检测通信
    C_ChatInfo.RegisterAddonMessagePrefix(prefix)
    
    -- 上线后5分钟向公会广播一次
    C_Timer.After(300, function()
        self:BroadcastToGuild()
    end)
    
    -- 注册接收处理和队伍变化事件
    self:RegisterEvent("CHAT_MSG_ADDON")
    self:RegisterEvent("GROUP_ROSTER_UPDATE")
    self:SetScript("OnEvent", function(_, event, ...)
        if event == "CHAT_MSG_ADDON" then
            self:OnChatMessage(...)
        elseif event == "GROUP_ROSTER_UPDATE" then
            self:OnGroupUpdate()
        end
    end)
end

-- 向公会广播
function VC:BroadcastToGuild()
    if IsInGuild() then
        C_ChatInfo.SendAddonMessage(prefix, tostring(version), "GUILD")
        -- print(|cff19CCF9[{老农}老农整合包]|r: 已向公会广播版本信息。")
    end
end

-- 向队伍广播（支持副本频道）
function VC:BroadcastToGroup()
    local inGroup = IsInGroup() or IsInRaid()
    if inGroup then
        -- 检测是否在副本环境中
        local _, instanceType = IsInInstance()
        local channel
        
        if instanceType == "pvp" or instanceType == "arena" then
            -- 战场/竞技场使用战场频道
            channel = "BATTLEGROUND"
        elseif instanceType == "party" or instanceType == "raid" then
            -- 5人本/团队本使用副本频道
            channel = "INSTANCE_CHAT"
        else
            -- 野外队伍使用队伍/团队频道
            channel = IsInRaid() and "RAID" or "PARTY"
        end
        
        C_ChatInfo.SendAddonMessage(prefix, tostring(version), channel)
        -- print("|cff19CCF9[{老农}老农整合包]|r: 已向"..channel.."广播版本信息。")
    end
end

-- 队伍更新处理
function VC:OnGroupUpdate()
    -- 检查是否新加入队伍（之前不在队伍，现在在队伍）
    if not self.wasInGroup and (IsInGroup() or IsInRaid()) then
        self:BroadcastToGroup()
    end
    -- 更新队伍状态
    self.wasInGroup = IsInGroup() or IsInRaid()
end

-- 消息接收处理
function VC:OnChatMessage(addonPrefix, message, channelType, sender)
    if addonPrefix ~= prefix then return end
    
    -- 忽略自己发送的消息
    if sender == UnitName("player") then return end
    
    local remoteVersion = tonumber(message)
    if not remoteVersion then return end
    
    -- 版本兼容性检查
    if remoteVersion < minVersion then return end
    
    -- 新版本检测：12小时内只提醒一次
    if remoteVersion > version and (time() - (VC_DB.lastNotify or 0) >= 43200) then
        VC_DB.lastNotify = time()
        
        -- 文本提醒
        print("|cff19CCF9[{老农}老农整合包]|r: "..format("发现新版本 |c00fffc01(%s版|r)|r 可用！请及时更新。", remoteVersion))
        
        -- 语音提醒
        self:PlayUpdateAlert()
    end
end

-- 播放更新提示音效
function VC:PlayUpdateAlert()
    -- 使用游戏内置的"ReadyCheck"音效（准备检查音效）
    PlaySound(8959, "Master")
end

-- 手动触发版本检查
-- SLASH_VERSIONCHECK1 = "/vc"
-- SlashCmdList["VERSIONCHECK"] = function()
    -- VC:BroadcastToGuild()
    -- VC:BroadcastToGroup()
    -- print("|cff19CCF9老农整合包:|r 已广播版本信息。")
-- end

end