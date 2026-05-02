local ADDON_NAME = "ChatTimestampCopy"
local LINK_NAME = 'chattscopy'
local LINK_LEN = #LINK_NAME

-- 从 LNuiChatDB.global 读取全局设置（跨角色）
local function GetDB()
    -- 确保 LNuiChatDB 存在
    if not _G.LNuiChatDB then
        _G.LNuiChatDB = {}
    end
    -- 确保 global 表存在
    if not _G.LNuiChatDB.global then
        _G.LNuiChatDB.global = {}
    end
    
    local globalDB = _G.LNuiChatDB.global
    
    -- 初始化默认值
    if globalDB.timestampCopyEnabled == nil then
        globalDB.timestampCopyEnabled = true  -- 默认为开启
    end
    
    return globalDB
end

-- 兼容旧版独立数据库（迁移用）
local function MigrateOldSettings()
    if _G.ChatTimestampCopyDB and _G.ChatTimestampCopyDB.enabled ~= nil then
        local globalDB = GetDB()
        -- 如果全局设置未明确设置，则使用旧版设置
        if globalDB.timestampCopyEnabled == nil then
            globalDB.timestampCopyEnabled = _G.ChatTimestampCopyDB.enabled
        end
    end
end

-- 清理文本用于复制（操作已清洗的字符串）
local function CleanTextForCopy(text)
    local clean = text
	
    clean = gsub(clean, "|H.-|h", "")
	clean = gsub(clean, "|c%x%x%x%x%x%x%x%x", "");
	clean = gsub(clean, "|[Hhr]", "");
    clean = clean:gsub('||', '\124')
    clean = clean:gsub('|T.-|t', '')
    clean = clean:gsub('|K.-|k', '*')
    clean = clean:gsub('|c%x%x%x%x%x%x%x%x|H(item:.-)|h.-|h%s-|r', function(link)
        local name = GetItemInfo(link)
        return name or "[物品]"
    end)
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(spell:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(achievement:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(quest:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(trade:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(battlepet:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(worldmap:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(pvptal:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(talent:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c(%x%x%x%x%x%x%x%x)|H(clubTicket:.-)|h(.-)|h%s-|r', "%3")
    clean = clean:gsub('|c%x%x%x%x%x%x%x%x(.-)|r', '%1')
    clean = clean:gsub('|H.-|h(.-)|h', '%1')
    clean = clean:gsub('|U.-|u', '')
    clean = clean:gsub('|u', '')
    
    return clean
end

local function IsAllowedEnvironment()
    return not IsInInstance()
end

-- 检查功能是否启用（读取全局设置）
local function IsEnabled()
    local db = GetDB()
    return db.timestampCopyEnabled ~= false
end

local function ChatEdit_Insert(text)
    if not text or text == "" then return end
    
    local editBox = ChatEdit_GetActiveWindow()
    if not editBox then
        ChatFrame_OpenChat(text)
    else
        editBox:Insert(text)
    end
end

local function newSetItemRef(link, text, button, ...)
    if not link or link:sub(1, LINK_LEN) ~= LINK_NAME then
        return
    end
    
    if not IsAllowedEnvironment() then
        return
    end
    
	local focus = GetMouseFoci()[1];
	if not focus:IsObjectType("FontString") then
		focus = focus:GetParent();
		if not focus:IsObjectType("FontString") then
			return
		end
	end
	local tx = focus:GetText()
	if tx == nil or tx == "" then
		return;
	end
	ChatEdit_Insert(CleanTextForCopy(tx))
    return true
end

local NChat_SetHyperlink_Origin = ItemRefTooltip.SetHyperlink
ItemRefTooltip.SetHyperlink = function(self, link)
    if link and strsub(link, 1, LINK_LEN) == LINK_NAME then
        self:Hide()
        return
    end
    return NChat_SetHyperlink_Origin(self, link)
end

hooksecurefunc("SetItemRef", newSetItemRef)

local showTimestampsOld
local function showTimestampsCvar()
    local db = GetDB()
    if not db.timestampCopyEnabled then
        if showTimestampsOld ~= nil then
            SetCVar("showTimestamps", showTimestampsOld)
            showTimestampsOld = nil
        end
        return
    end
    local cvalue = GetCVar("showTimestamps")
    cvalue = CleanTextForCopy(cvalue)
    if cvalue == showTimestampsOld then
        return
    end
    showTimestampsOld = cvalue
    
    -- 关键修复：当玩家选择不显示时间戳时，直接恢复为 "none"，不包装成链接
    if cvalue == "none" then
        SetCVar("showTimestamps", "none")
        return
    end
    
    SetCVar("showTimestamps", format("|cff959697|H%s:-1|h%s|h|r", LINK_NAME, cvalue))
end

local function Initialize()
    -- 迁移旧版设置
    MigrateOldSettings()
    
    if not IsEnabled() then
        return
    end
    
    local db = GetDB()
    
    -- 自动启用时间戳（仅在功能启用时）
    if db.timestampCopyEnabled then
		showTimestampsCvar()
		CVarCallbackRegistry:RegisterCallback("showTimestamps", function(...)
			showTimestampsCvar()
		end)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        Initialize()
    end
end)

_G.ChatTimestampCopy = {
    Enable = function()
        local db = GetDB()
        db.timestampCopyEnabled = true
        Initialize()
    end,
    Disable = function()
        local db = GetDB()
        db.timestampCopyEnabled = false
		if showTimestampsOld ~= nil then
			SetCVar("showTimestamps", showTimestampsOld)
		end
    end,
    IsEnabled = function()
        return IsEnabled()
    end,
    SetAutoEnableTimestamp = function(value)
        local db = GetDB()
        db.autoEnableTimestamp = value
    end,
    GetCacheSize = function()
        local count = 0
        for _ in pairs(messageCache) do
            count = count + 1
        end
        return count
    end,
    ClearCache = function()
        wipe(messageCache)
        wipe(cacheIds)
        cacheWriteIdx = 0
    end
}