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

-- local origs = {}

-- -- 消息缓存（环形缓冲区设计，减少 table 移动开销）
-- local MAX_CACHE = 200
-- local messageCache = {}
-- local cacheIds = {}      -- 环形数组，存储 id
-- local cacheWriteIdx = 0  -- 写入位置指针

-- local function StoreMessage(cleanText)
    -- cacheWriteIdx = cacheWriteIdx + 1
    -- local slot = (cacheWriteIdx - 1) % MAX_CACHE + 1
    -- local oldId = cacheIds[slot]
    -- if oldId then
        -- messageCache[oldId] = nil
    -- end
    -- local id = tostring(time()) .. "_" .. cacheWriteIdx
    -- cacheIds[slot] = id
    -- messageCache[id] = cleanText
    -- return id
-- end

-- -- 核心：通过字节重建彻底切断字符串污染（工业级清洗）
-- -- 优化：复用单个 table，避免 bytes + chars 双表分配
-- local reusableByteTable = {}
-- local function DetaintString(str)
    -- if not str or type(str) ~= "string" then return "" end
    -- local success, result = pcall(function()
        -- -- 转为字节数组（读取操作，对secret安全）
        -- -- 复用 table 减少分配，但 pcall 内每次仍需清理
        -- local t = reusableByteTable
        -- wipe(t)
        -- local bytes = {str:byte(1, -1)}
        -- for i = 1, #bytes do
            -- t[i] = string.char(bytes[i])
        -- end
        -- -- 重建为全新字符串，与原始tainted字符串无引用关系
        -- return table.concat(t)
    -- end)
    -- return success and result or ""
-- end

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

-- -- 包装AddMessage，使用pcall实现100%防崩溃
-- local function AddMessage(self, text, ...)
    -- if not IsEnabled() or not IsAllowedEnvironment() then
        -- return origs[self](self, text, ...)
    -- end
    
    -- -- 关键：pcall包裹所有可能污染的操作
    -- local success, newText = pcall(function()
        -- local cvalue = GetCVar("showTimestamps")
        -- if cvalue == "none" then return text end
        
        -- local dateStr = BetterDate(cvalue, time())
        
        -- -- 步骤1：彻底清洗输入文本（切断污染）
        -- local safeText = DetaintString(text)
        -- if safeText == "" then return text end
        
        -- -- 步骤2：处理时间戳前缀
        -- if safeText:sub(1, #dateStr) == dateStr then
            -- local messageContent = safeText:sub(#dateStr + 1)
            -- local fullText = dateStr .. " " .. messageContent
            
            -- -- 步骤3：准备复制文本（从已清洗的字符串操作）
            -- local cleanText = CleanTextForCopy(fullText)
            -- local messageId = StoreMessage(cleanText)
            
            -- -- 步骤4：构造带链接的时间戳（使用format创建新字符串）
            -- local linkedTimestamp = format("|cFFFFFF00|H%s:%s|h%s|h|r", 
                -- LINK_NAME, messageId, dateStr)
            
            -- return linkedTimestamp .. " " .. messageContent
        -- else
            -- -- 没有时间戳前缀的情况
            -- local cleanText = CleanTextForCopy(dateStr .. " " .. safeText)
            -- local messageId = StoreMessage(cleanText)
            -- local linkedTimestamp = format("|cFFFFFF00|H%s:%s|h%s|h|r", 
                -- LINK_NAME, messageId, dateStr)
            -- return linkedTimestamp .. " " .. safeText
        -- end
    -- end)
    
    -- if success and newText then
        -- -- 成功：输出修改后的消息
        -- return origs[self](self, newText, ...)
    -- else
        -- -- 失败（污染）：静默原样输出，不报错
        -- return origs[self](self, text, ...)
    -- end
-- end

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
    
    -- local id = link:sub(LINK_LEN + 2)
    
    -- if id and id ~= "" then
        -- local copyText = messageCache[id]
        -- if copyText then
            -- ChatEdit_Insert(copyText)
        -- end
    -- end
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
    if cvalue == "none" then
        local cvalue = TIMESTAMP_FORMAT_HHMM_24HR or "%H:%M"
    end
    SetCVar("showTimestamps", format("|cFFFFFF00|H%s:-1|h%s|h|r", LINK_NAME, cvalue))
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
    -- for i = 1, NUM_CHAT_WINDOWS do
        -- local cf = _G['ChatFrame' .. i]
        -- if cf and not origs[cf] then
            -- origs[cf] = cf.AddMessage
            -- cf.AddMessage = AddMessage
        -- end
    -- end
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
        -- -- 恢复原始AddMessage
        -- for cf, orig in pairs(origs) do
            -- if cf and cf.AddMessage then
                -- cf.AddMessage = orig
            -- end
        -- end
        -- wipe(origs)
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
