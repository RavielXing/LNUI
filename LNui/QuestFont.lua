-- QuestFont.lua - 任务字体缩放插件
-- 优化版本，保持原有功能的同时提高代码质量和可维护性

local function InitializeQuestFont()
    -- 确保全局变量存在
    U1DBG = U1DBG or {}
    U1DBG.quest_font_height = U1DBG.quest_font_height or 15
    U1DBG.quest_font_modify = U1DBG.quest_font_modify or false
    
    -- 保存原始字体设置
    local origin_font, origin_size, origin_style = QuestFont:GetFont()
    
    -- 本地化文本
    local LOCALE_TEXT = {
        button_text = LOCALE_zhCN and "字体缩放" or "字體縮放",
        tooltip_title = LOCALE_zhCN and "说明" or "說明",
        tooltip_text = LOCALE_zhCN and 
            "简单的改变任务说明字体功能\n鼠标滚轮在此滚动可缩放字体" or 
            "簡單的改變任務說明字體功能\n鼠標滾輪在此滾動可縮放字體"
    }
    
    -- 字体切换函数
    local function ToggleFont(self, button)
        if button == "LeftButton" then
            if not self:GetChecked() then
                -- 恢复原始字体
                QuestFont:SetFont(origin_font, origin_size, origin_style)
            else
                -- 应用修改后的字体
                local chatFont, chatHeight, chatFlags = ChatFontNormal:GetFont()
                QuestFont:SetFont(chatFont, U1DBG.quest_font_height, "")
            end
        elseif button == -1 or button == 1 then
            -- 鼠标滚轮调整字体大小
            U1DBG.quest_font_height = U1DBG.quest_font_height + (-1 * button)
            -- 限制字体大小在合理范围内 (8-30)
            U1DBG.quest_font_height = math.max(8, math.min(30, U1DBG.quest_font_height))
            
            local chatFont, chatHeight, chatFlags = ChatFontNormal:GetFont()
            QuestFont:SetFont(chatFont, U1DBG.quest_font_height, "")
            self:SetChecked(true)
        end
        
        U1DBG.quest_font_modify = self:GetChecked()
    end
    
    -- 按钮显示时的回调
    local function OnShow(self)
        self:SetChecked(U1DBG.quest_font_modify)
    end
    
    -- 创建按钮的函数
    local function CreateFontButton(name, parentFrame)
        local button = WW:CheckButton(name, parentFrame, "UICheckButtonTemplate")
        button:SetFrameStrata("HIGH")
        button:SetScript("OnShow", OnShow)
        button:RegisterForClicks("AnyUp")
        button:SetSize(22, 22)
        button:SetPoint("TOPRIGHT", parentFrame, "TOPRIGHT", -80, 0)
        button:SetScript("OnClick", ToggleFont)
        button:SetScript("OnMouseWheel", ToggleFont)
        
        button.text:SetText(LOCALE_TEXT.button_text)
        CoreUIEnableTooltip(button, LOCALE_TEXT.tooltip_title, LOCALE_TEXT.tooltip_text)
        
        return button
    end
    
    -- 为三个界面创建按钮
    local btn1 = CreateFontButton(nil, QuestLogPopupDetailFrame)
    local btn2 = CreateFontButton("QuestFrameFB", QuestFrame)
    local btn3 = CreateFontButton(nil, GossipFrame)
    
    -- 如果之前已启用字体修改，应用设置
    if U1DBG.quest_font_modify then
        btn1:SetChecked(true)
        btn2:SetChecked(true)
        btn3:SetChecked(true)
        ToggleFont(btn1, "LeftButton")
    end
end

-- 安全地注册事件处理器
if CoreOnEvent then
    CoreOnEvent("PLAYER_LOGIN", InitializeQuestFont)
else
    -- 备用初始化方法，以防CoreOnEvent不可用
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_LOGIN" then
            InitializeQuestFont()
            self:UnregisterEvent("PLAYER_LOGIN")
        end
    end)
end