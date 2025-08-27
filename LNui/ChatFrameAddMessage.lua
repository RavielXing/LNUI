-- 简写大脚世界频道的名字

-- 存储原始函数
local originalFunctions = {}

-- 消息替换函数
local function AddMessageReplacement(self, message, ...)
    if type(message) == "string" then
        message = message:gsub("(%[%d+%. )大脚世界频道(%])", "%1世界%2")
    end
    
    return originalFunctions[self](self, message, ...)
end

-- 更新聊天框头部显示
hooksecurefunc("ChatEdit_UpdateHeader", function(editBox)
    local chatType = editBox:GetAttribute("chatType")
    if not chatType or chatType ~= "CHANNEL" then
        return
    end
    
    local headerName = editBox:GetName() .. "Header"
    local header = _G[headerName]
    
    if header then
        local text = header:GetText()
        if text then
            header:SetText(text:gsub("(%[%d+%. )大脚世界频道(%])", "%1世界%2"))
            editBox:SetTextInsets(8 + header:GetWidth(), 13, 0, 0)
        end
    end
end)

-- 处理所有聊天框
local function ProcessChatFrame(chatFrame)
    if not chatFrame or not chatFrame.AddMessage then
        return
    end
    
    local chatFrameId = chatFrame:GetID()
    
    -- 跳过2号聊天框
    if chatFrameId == 2 then
        return
    end
    
    -- 保存原始函数并替换
    if not originalFunctions[chatFrame] then
        originalFunctions[chatFrame] = chatFrame.AddMessage
        chatFrame.AddMessage = AddMessageReplacement
    end
end

-- 处理所有现有和未来的聊天框
if WithAllAndFutureChatFrames then
    WithAllAndFutureChatFrames(ProcessChatFrame)
else
    -- 回退方案：处理默认聊天框
    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame" .. i]
        ProcessChatFrame(chatFrame)
    end
end