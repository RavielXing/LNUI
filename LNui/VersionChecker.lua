U1PLUG["VersionChecker"] = function()

local addonName = "VersionChecker"
local VC = CreateFrame("Frame")
local prefix = "VC_VER"
local version = 321
local minVersion = 1.0

-- 存储数据库
VC_DB = VC_DB or { lastNotify = 0 }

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
    
    -- 设置一次性定时器：只在上线后5分钟广播一次
    C_Timer.After(300, function()
        self:BroadcastVersion()
    end)
    
    -- 注册接收处理
    self:RegisterEvent("CHAT_MSG_ADDON")
    self:SetScript("OnEvent", function(_, event, ...)
        self:OnChatMessage(event, ...)
    end)
end

-- 版本广播函数
function VC:BroadcastVersion()
    -- 向频道发送（使用"CHANNEL"类型，通常为1-通用频道）
    C_ChatInfo.SendAddonMessage(prefix, tostring(version), "CHANNEL", 1)
    
    -- 向公会发送
    if IsInGuild() then
        C_ChatInfo.SendAddonMessage(prefix, tostring(version), "GUILD")
    end
    
    -- 向队伍发送
    local inGroup = IsInGroup() or IsInRaid()
    if inGroup then
        local channel = IsInRaid() and "RAID" or "PARTY"
        C_ChatInfo.SendAddonMessage(prefix, tostring(version), channel)
    end
end

-- 消息接收处理
function VC:OnChatMessage(event, addonPrefix, message, channelType, sender)
    if event ~= "CHAT_MSG_ADDON" then return end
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
        print("|cff19CCF9老农整合包:|r "..format("发现新版本 (%s版) 可用！请及时更新。", remoteVersion))
    end
end

-- 手动触发版本检查
-- SLASH_VERSIONCHECK1 = "/vc"
-- SlashCmdList["VERSIONCHECK"] = function()
    -- VC:BroadcastVersion()
    -- print("|cff19CCF9老农整合包:|r 已广播版本信息。")
-- end

end