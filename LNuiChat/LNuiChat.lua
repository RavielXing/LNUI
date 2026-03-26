-- ========================================================================================================================
-- 功能：1. 调整聊天输入框位置 2. TAB键切换频道 3. 聊天链接鼠标提示 4. 历史聊天
-- ========================================================================================================================

-- 局部化常用全局函数/变量
local string_gsub, table_insert, table_concat, date, type, tostring, print, pcall, ipairs, pairs, select, math, strsub, time, difftime, tContains, GetUnitSpeed, IsFalling, IsFlying, IsSwimming, StaticPopupDialogs, StaticPopup_Show =
      string.gsub, table.insert, table.concat, date, type, tostring, print, pcall, ipairs, pairs, select, math, string.sub, time, difftime, tContains, GetUnitSpeed, IsFalling, IsFlying, IsSwimming, StaticPopupDialogs, StaticPopup_Show
local GetChannelName = GetChannelName
local UnitAffectingCombat = UnitAffectingCombat
local IsInInstance = IsInInstance
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsInGuild = IsInGuild
local GetCVar = GetCVar
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local ChatEdit_UpdateHeader = ChatEdit_UpdateHeader
local ChatFrame_OpenChat = ChatFrame_OpenChat
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local SELECTED_CHAT_FRAME = SELECTED_CHAT_FRAME
local C_Timer = C_Timer
local C_ChallengeMode = C_ChallengeMode
local C_Scenario = C_Scenario
local C_PartyInfo = C_PartyInfo
local C_ChatInfo = C_ChatInfo
local GetTime = GetTime
local NUM_CHAT_WINDOWS = NUM_CHAT_WINDOWS or 10

-- ========================================================================================================================
-- 第一部分：历史聊天模块，来源于：飞飞飞125 @ NGA，https://nga.178.com/read.php?tid=46409072
-- ========================================================================================================================

local ChatCopy = {}
_G.ChatCopy = ChatCopy

-- 配置常量
local MaxMessages = 1000
local SCL_Config = {
    PageSize = 100,						-- 每页显示的最大行数
    EditBoxMinHeight = 200,
    EditBoxMaxHeight = 3000,
    LineHeightMultiplier = 1.2,			-- 行高倍率
    ScrollLines = 5,					-- 鼠标滚轮每次滚动的行数
}

-- 初始化与会话分隔线
local frame = CreateFrame("Frame")
ChatCopy.eventFrame = frame
frame.sessionView = frame.sessionView or {}  
frame:RegisterEvent("PLAYER_LOGIN")

-- 更早加载的插件打印内容移到分隔线之后并加"-"前缀
local preLoginMessages = {}   
local sessionStarted = false  

local function AddSessionSeparator()
    if not frame.charDB then return end
    local timestamp = date("%Y-%m-%d %H:%M:%S")
    local sepText = "|cffA0A0A0------------------------ [ 登录会话: " .. timestamp .. " ] ------------------------|r"
    for i = 1, NUM_CHAT_WINDOWS do
        local tabName = "ChatFrame" .. i
        frame.charDB[tabName] = frame.charDB[tabName] or {}
        local logData = frame.charDB[tabName]
        if #logData > 0 then
            local lastMsg = logData[#logData]
            if lastMsg.isSeparator then
                lastMsg.t = sepText
            else
                table.insert(logData, { t = sepText, r = 1, g = 1, b = 1, isSeparator = true, dateOnly = date("%Y-%m-%d") })
            end
        else
            table.insert(logData, { t = sepText, r = 1, g = 1, b = 1, isSeparator = true, dateOnly = date("%Y-%m-%d") })
        end
    end

    for i = 1, NUM_CHAT_WINDOWS do
        local tabName = "ChatFrame" .. i
        if preLoginMessages[tabName] and #preLoginMessages[tabName] > 0 then
            local logData = frame.charDB[tabName]
            for _, msgData in ipairs(preLoginMessages[tabName]) do
                msgData.t = "- " .. msgData.t   -- 给加载前的信息加前缀标记
                table.insert(logData, msgData)
            end
            preLoginMessages[tabName] = nil
        end
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        _G.LNuiChatDB.history = _G.LNuiChatDB.history or {}
        _G.LNuiChatDB.historyPosition = _G.LNuiChatDB.historyPosition or nil
        
        local charKey = UnitName("player") .. "-" .. GetRealmName()
        _G.LNuiChatDB.history[charKey] = _G.LNuiChatDB.history[charKey] or {}
        self.charDB = _G.LNuiChatDB.history[charKey]

        AddSessionSeparator()
        sessionStarted = true 
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

-- ==========================================
-- 敏感信息处理、时间戳剥离 - 12.0安全修复版
-- ==========================================
local function SanitizeMessage(text)
    -- 12.0安全修复：首先检查字符串是否受保护，避免"attempt to perform string conversion on secret string"错误
    local isSafe, safeText = pcall(tostring, text)
    if not isSafe then
        -- 如果字符串受保护，直接返回原始值不做任何处理
        return text
    end
    
    text = safeText
    if not text then return nil end

    -- 所有字符串操作都使用pcall保护，防止taint传播
    local success, result = pcall(function()
        local temp = text
        
        if temp:find("|K.-|k") then
            temp = temp:gsub("|K.-|k", "???")
            temp = temp:gsub("|HBNplayer.-|h(.-)|h", "%1")
        end
        if temp:find("censoredmessage:") then
            temp = temp:gsub("|Hcensoredmessage:.-|h.-|h", "[内容被和谐]")
        end
        
        temp = temp:gsub("|H.-|h(.-)|h", "%1")
        temp = temp:gsub("|H[^|]+", "")
        temp = temp:gsub("|T.-|t", "") 
        temp = temp:gsub("|A.-|a", "") 
        temp = temp:gsub("%|c%x%x%x%x%x%x%x%x%|r", function(s) return s end)
        
        return temp
    end)
    
    if success then
        return result
    else
        -- 如果处理失败，返回原始文本，避免破坏聊天
        return text
    end
end

local function StripTimestamp(text)
    -- 12.0安全修复：首先检查字符串是否受保护
    local isSafe, safeText = pcall(tostring, text)
    if not isSafe then
        return text
    end
    
    text = safeText
    if not text then return text end

    local success, result = pcall(function()
        local temp = text
        temp = temp:gsub("^|c%x%x%x%x%x%x%x%x%[?%d%d?:?%d%d?:?%d*%]?|r%s*", "")
        temp = temp:gsub("^%[?%d%d?:?%d%d?:?%d*%]%s*", "")
        temp = temp:gsub("^|c%x%x%x%x%x%x%x%x%d%d?:?%d%d?:?%d*|r%s*", "")
        temp = temp:gsub("^%[?%d%d?:?%d%d?%s*[AP]M%]?%s*", "")
        temp = temp:gsub("^|c%x%x%x%x%x%x%x%x%[?%d+:%d+[:%d]*%]?|r%s*", "")
        temp = temp:gsub("^%d+:%d+[:%d]*%s*", "")
        return temp:gsub("^%s+", "")
    end)
    
    if success then
        return result
    else
        return text
    end
end

-- ==========================================
-- 存储钩子 - 12.0安全修复版
-- ==========================================
for i = 1, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame" .. i]
    if chatFrame then
        hooksecurefunc(chatFrame, "AddMessage", function(self, text, r, g, b, id)
            -- 12.0安全修复：首先检查字符串是否受保护，避免"attempt to perform string conversion on secret string"错误
            local isSafe = pcall(tostring, text)
            if not isSafe then
                -- 如果字符串受保护（secret string），直接返回，不做任何处理
                return
            end

            if IsInInstance() or UnitAffectingCombat("player") then
                return
            end

            local sanitized = SanitizeMessage(text)   
            if not sanitized or sanitized == "" then return end
            
            local stripped = StripTimestamp(sanitized)
            if not stripped or stripped == "" then return end
            
            local tabName = "ChatFrame" .. i
            local timestamp = "|cffA0A0A0[" .. date("%H:%M:%S") .. "] |r"
            local finalText = timestamp .. stripped

            local msgEntry = {
                t = finalText,
                r = r or 1, g = g or 1, b = b or 1,
                isSeparator = false,
                dateOnly = date("%Y-%m-%d")
            }
            if not sessionStarted then
                preLoginMessages[tabName] = preLoginMessages[tabName] or {}
                table.insert(preLoginMessages[tabName], msgEntry)
            else
                if not frame.charDB then return end
                frame.charDB[tabName] = frame.charDB[tabName] or {}
                local logData = frame.charDB[tabName]
                table.insert(logData, msgEntry)
                if #logData > MaxMessages then
                    table.remove(logData, 1)
                end

                -- 如果窗口已打开且正在查看当前标签，实时更新
                if SCL_MainFrame and SCL_MainFrame:IsShown() and SCL_MainFrame.currentTab == tabName then
                    local pageSize = SCL_Config.PageSize or 100
                    local totalLines = #logData
                    local totalPages = math.max(1, math.ceil(totalLines / pageSize))
                    SCL_MainFrame.totalPages = totalPages

                    if SCL_MainFrame.UpdatePageLabel then
                        SCL_MainFrame.UpdatePageLabel()
                    end

                    if SCL_MainFrame.currentPage == totalPages then
                        local sf = SCL_MainFrame.ScrollFrame
                        local eb = SCL_MainFrame.EditBox
                        local sb = SCL_MainFrame.ScrollBar
                        if sf and eb and sb then
                            local maxOffset = math.max(0, eb:GetHeight() - sf:GetHeight())
                            local curOffset = sf:GetVerticalScroll()
                            local nearBottomThreshold = 32
                            local isNearBottom = (maxOffset - curOffset) <= nearBottomThreshold

                            local prevScroll = curOffset
                            SCL_MainFrame.RenderLog(tabName)

                            C_Timer.After(0.06, function()
                                if not (sf and sb and eb) then return end
                                local newMax = math.max(0, eb:GetHeight() - sf:GetHeight())
                                sb:SetMinMaxValues(0, newMax)
                                if isNearBottom then
                                    sf:SetVerticalScroll(newMax)
                                    sb:SetValue(newMax)
                                else
                                    local restore = math.max(0, math.min(newMax, prevScroll))
                                    sf:SetVerticalScroll(restore)
                                    sb:SetValue(restore)
                                end
                            end)
                        end
                    end
                end
            end
        end)
    end
end

-- ==========================================
-- UI界面与分页
-- ==========================================
local SCL_MainFrame = nil

local function CreateUI()
    if SCL_MainFrame then
        local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
        SCL_MainFrame._justOpened = not (frame.sessionView[currentActiveTab] and frame.sessionView[currentActiveTab].page)
        SCL_MainFrame.RenderLog(currentActiveTab)
        SCL_MainFrame:Show()
        return SCL_MainFrame
    end

    local MainFrame = CreateFrame("Frame", "SCL_MainFrame", UIParent, "BasicFrameTemplateWithInset")
    MainFrame:SetSize(850, 730)
    MainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
    MainFrame:SetMovable(true)
    MainFrame:EnableMouse(true)
    MainFrame:RegisterForDrag("LeftButton")

    -- 恢复位置
    if _G.LNuiChatDB and _G.LNuiChatDB.historyPosition then
        MainFrame:ClearAllPoints()
        MainFrame:SetPoint(unpack(_G.LNuiChatDB.historyPosition))
    end

    -- 可调节参数
    local alpha_Stand_BG   = 0.55
    local alpha_Move_BG    = 0.40
    local alpha_Move_Text  = 0.75

    MainFrame.Bg:SetColorTexture(0, 0, 0, alpha_Stand_BG)
    MainFrame.InsetBg:SetColorTexture(0, 0, 0, alpha_Stand_BG + 0.08)
    MainFrame.Bg:SetAlpha(1.0)
    MainFrame.InsetBg:SetAlpha(1.0)
    MainFrame:SetAlpha(1.0)

    local isMoving = false
    local isDragging = false

    local function UpdateAlpha()
        if isDragging or isMoving then
            MainFrame.Bg:SetColorTexture(0, 0, 0, alpha_Move_BG)
            MainFrame.InsetBg:SetColorTexture(0, 0, 0, alpha_Move_BG + 0.08)
            MainFrame:SetAlpha(alpha_Move_Text)
        else
            MainFrame.Bg:SetColorTexture(0, 0, 0, alpha_Stand_BG)
            MainFrame.InsetBg:SetColorTexture(0, 0, 0, alpha_Stand_BG + 0.08)
            MainFrame:SetAlpha(1.0)
        end
    end

    -- 移动时透明度变化
    local moveChecker = CreateFrame("Frame")
    moveChecker:SetScript("OnUpdate", function(self, elapsed)
        if not MainFrame or not MainFrame:IsShown() then return end
        local currentlyMoving = (GetUnitSpeed("player") > 0) or IsFalling() or IsFlying() or IsSwimming()
        if currentlyMoving ~= isMoving then
            isMoving = currentlyMoving
            UpdateAlpha()
        end
    end)

    MainFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
        isDragging = true
        UpdateAlpha()
    end)

    MainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        isDragging = false
        UpdateAlpha()
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
        _G.LNuiChatDB.historyPosition = {point, relativeTo and relativeTo:GetName() or "UIParent", relativePoint, xOfs, yOfs}
    end)

    if not tContains(UISpecialFrames, "SCL_MainFrame") then
        table.insert(UISpecialFrames, "SCL_MainFrame")
    end

    -- 标题
    local titleText = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    titleText:SetPoint("TOP", MainFrame, "TOP", 0, -3)
    MainFrame.titleText = titleText

    -- 滚动框架
    local ScrollFrame = CreateFrame("ScrollFrame", "SCL_ScrollFrame", MainFrame, "UIPanelScrollFrameTemplate")
    ScrollFrame:SetPoint("TOPLEFT", MainFrame.InsetBg, "TOPLEFT", 10, -10)
    ScrollFrame:SetPoint("BOTTOMRIGHT", MainFrame.InsetBg, "BOTTOMRIGHT", -30, 40)

    local EditBox = CreateFrame("EditBox", "SCL_EditBox", ScrollFrame)
    EditBox:SetMultiLine(true)
    EditBox:SetMaxLetters(0)
    EditBox:EnableMouse(true)
    EditBox:SetAutoFocus(false)
    EditBox:SetFontObject(ChatFontNormal)
    EditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    EditBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    ScrollFrame:SetScrollChild(EditBox)

    local scrollBar = _G["SCL_ScrollFrameScrollBar"]
    ScrollFrame.scrollBar = scrollBar

    ScrollFrame:HookScript("OnVerticalScroll", function(self, offset)
        if MainFrame and MainFrame.currentTab then
            frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
            frame.sessionView[MainFrame.currentTab].scroll = offset
        end
    end)

    -- 鼠标滚轮滚动
    ScrollFrame:EnableMouseWheel(true)
    ScrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local scrollLines = math.max(1, tonumber(SCL_Config.ScrollLines) or 5)
        local lineHeight = 16
        local step = delta * (scrollLines * lineHeight)
        local maxScroll = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
        local new = math.max(0, math.min(maxScroll, current - step))
        self:SetVerticalScroll(new)
    end)

    EditBox:EnableMouseWheel(true)
    EditBox:SetScript("OnMouseWheel", function(self, delta)
        ScrollFrame:GetScript("OnMouseWheel")(ScrollFrame, delta)
    end)

    -- 分页按钮
    local btnPrev = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnPrev:SetSize(80, 22)
    btnPrev:SetPoint("BOTTOMLEFT", MainFrame.InsetBg, "BOTTOMLEFT", 12, 8)
    btnPrev:SetText("上一页")

    local btnNext = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNext:SetSize(80, 22)
    btnNext:SetPoint("BOTTOMLEFT", btnPrev, "BOTTOMRIGHT", 8, 0)
    btnNext:SetText("下一页")

    local btnNewest = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNewest:SetSize(100, 22)
    btnNewest:SetPoint("BOTTOMLEFT", btnNext, "BOTTOMRIGHT", 8, 0)
    btnNewest:SetText("跳转到最新")

    local pageLabel = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pageLabel:SetPoint("BOTTOMRIGHT", MainFrame.InsetBg, "BOTTOMRIGHT", -12, 12)

    MainFrame.UpdatePageLabel = function()
        local cur = MainFrame.currentPage or 1
        local tot = MainFrame.totalPages or 1
        local totalLines = MainFrame.totalLines or 0
        pageLabel:SetText(string.format("第 %d / %d 页 共 %d 条", cur, tot, totalLines))
    end

    -- 删除当前页按钮
    local btnDeletePage = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnDeletePage:SetSize(130, 22)
    btnDeletePage:SetPoint("BOTTOMLEFT", btnNewest, "BOTTOMRIGHT", 250, 0)
    btnDeletePage:SetText("删除当前页")

    btnDeletePage:SetScript("OnClick", function()
        if not MainFrame.currentTab or not frame.charDB then return end

        local logs = frame.charDB[MainFrame.currentTab]
        if not logs or #logs == 0 then 
            print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 当前所选页面没有记录可删除。")
            return 
        end

        local pageSize = SCL_Config.PageSize or 100
        local totalLines = #logs
        local currentPage = MainFrame.currentPage or math.ceil(totalLines / pageSize)
        if currentPage < 1 then currentPage = 1 end

        local startIdx = (currentPage - 1) * pageSize + 1
        local endIdx = math.min(totalLines, currentPage * pageSize)

        if startIdx > endIdx then return end

        local function ExecuteDelete()
            local tabName = MainFrame.currentTab or "未知标签页"
            local displayName = _G[tabName] and _G[tabName].name or tabName:gsub("ChatFrame", "聊天窗口")

            local startDateTime = "未知"
            local endDateTime = "未知"

            if logs[startIdx] and logs[startIdx].t then
                local dateOnly = logs[startIdx].dateOnly or ""
                local timeStr = logs[startIdx].t:match("%[(%d%d:%d%d:%d%d)%]") or ""
                if dateOnly ~= "" and timeStr ~= "" then
                    startDateTime = dateOnly .. " " .. timeStr
                else
                    startDateTime = logs[startIdx].t:match("%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d") or "未知"
                end
            end

            if logs[endIdx] and logs[endIdx].t then
                local dateOnly = logs[endIdx].dateOnly or ""
                local timeStr = logs[endIdx].t:match("%[(%d%d:%d%d:%d%d)%]") or ""
                if dateOnly ~= "" and timeStr ~= "" then
                    endDateTime = dateOnly .. " " .. timeStr
                else
                    endDateTime = logs[endIdx].t:match("%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d") or "未知"
                end
            end

            for i = endIdx, startIdx, -1 do
                table.remove(logs, i)
            end

            local newTotal = #logs
            local newTotalPages = math.max(1, math.ceil(newTotal / pageSize))

            if currentPage > newTotalPages then
                currentPage = newTotalPages
            end

            MainFrame.currentPage = currentPage
            MainFrame.totalPages = newTotalPages
            MainFrame.totalLines = newTotal

            MainFrame.RenderLog(MainFrame.currentTab)

            print(string.format("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 已删除 |cff00ff00%s|r 所选页的共 |cffff5555%d|r 条记录（%s ～ %s），剩余 %d 条。",
                displayName, (endIdx - startIdx + 1), startDateTime, endDateTime, newTotal))
        end
		
        -- 确认对话框
        StaticPopupDialogs["SCL_DELETE_PAGE"] = {
            text = "确定要删除当前页的 |cffff5555" .. (endIdx - startIdx + 1) .. "|r 条记录吗？\n此操作不可撤销！",
            button1 = "是的，删除",
            button2 = "取消",
            OnAccept = function()
                ExecuteDelete()
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
        StaticPopup_Show("SCL_DELETE_PAGE")
    end)

    btnPrev:SetScript("OnClick", function()
        if not MainFrame.currentPage then return end
        if MainFrame.currentPage > 1 then
            MainFrame.currentPage = MainFrame.currentPage - 1
            frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
            frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
            MainFrame.RenderLog(MainFrame.currentTab)
        end
    end)

    btnNext:SetScript("OnClick", function()
        if not MainFrame.currentPage or not MainFrame.totalPages then return end
        if MainFrame.currentPage < MainFrame.totalPages then
            MainFrame.currentPage = MainFrame.currentPage + 1
            frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
            frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
            MainFrame.RenderLog(MainFrame.currentTab)
        end
    end)

    btnNewest:SetScript("OnClick", function()
        if not MainFrame.totalPages then return end
        MainFrame.currentPage = MainFrame.totalPages
        frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
        frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
        MainFrame.RenderLog(MainFrame.currentTab)
    end)

    ScrollFrame:SetScript("OnSizeChanged", function(self, width, height)
        EditBox:SetWidth(math.max(100, width - 15))
        if MainFrame.currentTab then MainFrame.RenderLog(MainFrame.currentTab) end
    end)

    -- 渲染日志
    MainFrame.RenderLog = function(tabName)
        MainFrame.currentTab = tabName
        local tabTitle = _G[tabName] and _G[tabName].name or tabName
        titleText:SetText("|cffffd700历史聊天:|r " .. tabTitle)
        local logs = frame.charDB and frame.charDB[tabName] or {}
        local lines = {}
        for i = 1, #logs do
            local msgData = logs[i]
            if msgData.isSeparator then
                table.insert(lines, msgData.t)
            else
                local rr, gg, bb = math.floor((msgData.r or 1) * 255), math.floor((msgData.g or 1) * 255), math.floor((msgData.b or 1) * 255)
                table.insert(lines, string.format("|cff%02x%02x%02x%s|r", rr, gg, bb, msgData.t))
            end
        end

        local pageSize = SCL_Config.PageSize or 100
        local totalLines = #lines
        local totalPages = math.max(1, math.ceil(totalLines / pageSize))
        MainFrame.totalLines, MainFrame.totalPages = totalLines, totalPages

        local session = frame.sessionView[tabName]
        if session and session.page and session.page >= 1 and session.page <= totalPages then
            MainFrame.currentPage = session.page
        else
            MainFrame.currentPage = totalPages
        end

        if MainFrame.currentPage < 1 then MainFrame.currentPage = totalPages end
        if MainFrame.currentPage > totalPages then MainFrame.currentPage = totalPages end

        local startIdx = (MainFrame.currentPage - 1) * pageSize + 1
        local endIdx = math.min(totalLines, MainFrame.currentPage * pageSize)
        local pageLines = {}
        for i = startIdx, endIdx do table.insert(pageLines, lines[i]) end

        local fullText = table.concat(pageLines, "\n")
        EditBox:SetText(fullText)

        local lineCount = (endIdx >= startIdx) and (endIdx - startIdx + 1) or 0
        local _, fontSize = ChatFontNormal:GetFont()
        local lineHeight = (fontSize or 14) * (SCL_Config.LineHeightMultiplier or 1.2)
        local desiredHeight = math.floor(lineCount * lineHeight + 20)
        EditBox:SetHeight(1)
        local actualHeight = EditBox:GetHeight() + 60
        actualHeight = math.max(SCL_Config.EditBoxMinHeight, actualHeight)
        EditBox:SetHeight(actualHeight)

        C_Timer.After(0.05, function()
            if ScrollFrame and scrollBar then
                local maxOffset = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
                scrollBar:SetMinMaxValues(0, maxOffset)

                if MainFrame._justOpened then
                    ScrollFrame:SetVerticalScroll(maxOffset)
                    scrollBar:SetValue(maxOffset)
                    frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
                    frame.sessionView[MainFrame.currentTab].scroll = maxOffset
                    frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
                    MainFrame._justOpened = false
                else
                    local session = frame.sessionView[MainFrame.currentTab]
                    if session and session.scroll and (type(session.scroll) == "number") then
                        local new = math.max(0, math.min(maxOffset, session.scroll))
                        ScrollFrame:SetVerticalScroll(new)
                        scrollBar:SetValue(new)
                    else
                        local cur = ScrollFrame:GetVerticalScroll()
                        local new = math.max(0, math.min(maxOffset, cur))
                        ScrollFrame:SetVerticalScroll(new)
                        scrollBar:SetValue(new)
                        frame.sessionView[MainFrame.currentTab] = frame.sessionView[MainFrame.currentTab] or {}
                        frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
                        frame.sessionView[MainFrame.currentTab].scroll = new
                    end
                end
            end
        end)

        MainFrame.UpdatePageLabel()
    end

    MainFrame.ScrollFrame = ScrollFrame
    MainFrame.EditBox = EditBox
    MainFrame.ScrollBar = scrollBar

    local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
    MainFrame._justOpened = not (frame.sessionView[currentActiveTab] and frame.sessionView[currentActiveTab].page)
    MainFrame.RenderLog(currentActiveTab)
    SCL_MainFrame = MainFrame
    
    return MainFrame
end

-- 对外接口：打开复制窗口（供"复"按钮调用）
function ChatCopy:CopyFromFrame()
    -- 副本/战斗中均可使用，不再限制
    local ui = CreateUI()
    if ui then
        ui:Show()
    end
end

-- 初始化
function ChatCopy:Init()
    -- 已在事件脚本中初始化，此处保留接口
end

-- ========================================================================================================================
-- 第二部分：聊天输入框位置调整（增强版：支持依附于聊天条或聊天框）
-- ========================================================================================================================

-- 全局函数：更新聊天输入框位置
-- 支持两种模式：依附于聊天框 或 依附于聊天条
function _G.LNuiChat_UpdateInputPosition()
    local chatInput = DEFAULT_CHAT_FRAME.editBox
    if not chatInput then return end
    
    local db = _G.LNuiChatDB or {}
    local attachTo = db.inputAttachTo or "chatframe"  -- 默认依附于聊天框
    local hasMoved = db.hasMoved or false
    
    chatInput:ClearAllPoints()
    
    if attachTo == "channelbar" then
        -- 模式1：依附于聊天条下方
        local channelBar = _G.LNuiChat or _G.ChannelBar
        if channelBar and channelBar:IsShown() then
            -- 获取聊天条的位置和宽度
            local barWidth = channelBar:GetWidth()
            
            -- 设置输入框宽度匹配聊天条（留边距）
            local targetWidth = math.max(barWidth - 10, 100)
            chatInput:SetWidth(targetWidth)
            
            -- 定位到聊天条下方
            -- 如果聊天条被移动过，使用紧凑间距，否则使用标准间距
            local offsetY = hasMoved and -2 or -5
            chatInput:SetPoint("TOP", channelBar, "BOTTOM", 0, offsetY)
        else
            -- 聊天条不存在或隐藏时，回退到聊天框
            local chatFrameWidth = _G.ChatFrame1 and _G.ChatFrame1:GetWidth() or 0
            local offsetY = hasMoved and -35 or -55
            
            chatInput:SetPoint("BOTTOM", _G.ChatFrame1, "BOTTOM", -5, offsetY)
            if chatFrameWidth > 100 then
                chatInput:SetWidth(chatFrameWidth - 0)
            end
        end
    else
        -- 模式2：依附于聊天框下方（原有逻辑）
        local chatFrameWidth = _G.ChatFrame1 and _G.ChatFrame1:GetWidth() or 0
        
        local offsetY = hasMoved and -35 or -55
        chatInput:SetPoint("BOTTOM", _G.ChatFrame1, "BOTTOM", -5, offsetY)
        
        -- 根据聊天框宽度调整输入框宽度（留一些边距）
        if chatFrameWidth > 100 then
            local targetWidth = chatFrameWidth - 0
            chatInput:SetWidth(targetWidth)
        end
    end
    
    -- 保持原始高度
    local originalHeight = chatInput:GetHeight()
    chatInput:SetHeight(originalHeight)
end

-- 保持旧函数名兼容
local function AdjustChatInputPosition()
    _G.LNuiChat_UpdateInputPosition()
end

-- ========================================================================================================================
-- 第三部分：TAB频道切换功能
-- ========================================================================================================================
local tabSwitchHooked = false

-- 修正：统一 use 函数签名
local cycles = {
    {
        chatType = "SAY",
        use = function(cycleEntry, editbox) 
            return true 
        end
    },
    --大喊
    {
        chatType = "YELL",
        use = function(cycleEntry, editbox)
            return true
        end
    },
    --小队
    {
        chatType = "PARTY",
        use = function(cycleEntry, editbox)
            return IsInGroup()
        end
    },
    --团队
    {
        chatType = "RAID",
        use = function(cycleEntry, editbox)
            return IsInRaid()
        end
    },
    --战场/竞技场
    {
        chatType = "INSTANCE_CHAT",
        use = function(cycleEntry, editbox)
            local inInstance, instanceType = IsInInstance()
            return inInstance and instanceType == "pvp"
        end
    },
    --公会
    {
        chatType = "GUILD",
        use = function(cycleEntry, editbox)
            return IsInGuild()
        end
    },
    --密语（悄悄话）
    {
        chatType = "WHISPER",
        use = function(cycleEntry, editbox)
            -- 检查是否已有密语目标
            local tellTarget = editbox:GetAttribute("tellTarget")
            if tellTarget and tellTarget ~= "" then
                return true
            end
            -- 尝试使用上次密语的目标
            if ChatEdit_GetLastTellTarget then
                local lastTarget = ChatEdit_GetLastTellTarget()
                if lastTarget and lastTarget ~= "" then
                    editbox:SetAttribute("tellTarget", lastTarget)
                    return true
                end
            end
            return false
        end
    },
    --战网密语（BN）
    {
        chatType = "BN_WHISPER",
        use = function(cycleEntry, editbox)
            local tellTarget = editbox:GetAttribute("tellTarget")
            if tellTarget and tellTarget ~= "" then
                return true
            end
            if ChatEdit_GetLastBNTellTarget then
                local lastTarget = ChatEdit_GetLastBNTellTarget()
                if lastTarget and lastTarget ~= "" then
                    editbox:SetAttribute("tellTarget", lastTarget)
                    return true
                end
            end
            return false
        end
    },
    --频道（大脚世界频道）
    {
        chatType = "CHANNEL",
        use = function(cycleEntry, editbox)
            local currChatType = editbox:GetAttribute("chatType")
            local currNum
            if currChatType ~= "CHANNEL" then
                currNum = IsShiftKeyDown() and 21 or 0
            else
                currNum = editbox:GetAttribute("channelTarget")
            end
            local h, r, step = currNum + 1, 20, 1
            if IsShiftKeyDown() then
                h, r, step = currNum - 1, 1, -1
            end
            for i = h, r, step do
                local channelNum, channelName = GetChannelName(i)
                if channelNum and channelNum > 0 and channelName and channelName:find("大脚世界频道") then
                    editbox:SetAttribute("channelTarget", i)
                    return true
                end
            end
            return false
        end
    },
    { 
        chatType = "SAY",            
        use = function(cycleEntry, editbox) 
            return true 
        end 
    },  -- 循环回起始
}

local function TabSwitchFunction(self)
    local text = tostring(self:GetText() or "")
    if strsub(text, 1, 1) == "/" then return end

    local currChatType = self:GetAttribute("chatType")
    
    -- 查找当前chatType在cycles中的位置
    for i, curr in ipairs(cycles) do
        if curr.chatType == currChatType then
            -- 从下一个位置开始搜索，CHANNEL特殊处理保持索引
            local startIndex = (currChatType == "CHANNEL") and i or (i + 1)
            
            -- 向后查找
            for j = startIndex, #cycles do
                -- 修正参数传递：cycles[j] 作为第一个参数，editbox作为第二个参数
                if cycles[j].use(cycles[j], self) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
            
            -- 循环到开头继续查找
            for j = 1, i do
                if cycles[j].use(cycles[j], self) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
        end
    end
end

local function InitializeTabSwitch()
    if tabSwitchHooked then return end

    if type(ChatEdit_CustomTabPressed) == "function" or ChatEdit_CustomTabPressed == nil then
        ChatEdit_CustomTabPressed = TabSwitchFunction
        tabSwitchHooked = true
    end
end

-- 第四部分：聊天链接鼠标提示功能
-- ========================================================================================================================
local chatLinkTooltipHooked = false

local function OnHyperlinkEnter(frame, link, button)
    if not link or type(link) ~= "string" then return end

    -- 专业链接（trade:开头）不显示鼠标提示
    if link:find("^trade:") then
        return
    end
    
    GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")

    local success = pcall(function()
        -- 移除了 trade: 的检查，其他链接类型保持不变
        if link:find("^item:") or link:find("^spell:") or link:find("^enchant:") or
           link:find("^glyph:") or link:find("^instancelock:") or
           link:find("^unit:") or link:find("^achievement:") then
            GameTooltip:SetHyperlink(link)
        end
    end)
    
    if success then
        GameTooltip:Show()
    else
        GameTooltip:Hide()
    end
end

local function OnHyperlinkLeave()
    GameTooltip:Hide()
end

local function InitializeChatLinkTooltip()
    if chatLinkTooltipHooked then return end
    
    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame"..i]
        if chatFrame then
            pcall(function()
                chatFrame:SetScript("OnHyperlinkEnter", OnHyperlinkEnter)
                chatFrame:SetScript("OnHyperlinkLeave", OnHyperlinkLeave)
            end)
        end
    end
    chatLinkTooltipHooked = true
end

-- ========================================================================================================================
-- 第五部分：聊天表情模块 - 12.0安全修复版
-- ========================================================================================================================
_G.LNuiChatEmote = _G.LNuiChatEmote or {}

local emotes = {
    {"{rt1}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"},
    {"{rt2}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_2"},
    {"{rt3}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_3"},
    {"{rt4}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_4"},
    {"{rt5}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_5"},
    {"{rt6}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_6"},
    {"{rt7}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_7"},
    {"{rt8}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"},
    {"{天使}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angel"},
    {"{生气}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angry"},
    {"{大笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Biglaugh"},
    {"{鼓掌}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Clap"},
    {"{酷}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cool"},
    {"{哭}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cry"},
    {"{可爱}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cutie"},
    {"{鄙视}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Despise"},
    {"{美梦}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Dreamsmile"},
    {"{尴尬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Embarrass"},
    {"{邪恶}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Evil"},
    {"{兴奋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Excited"},
    {"{晕}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Faint"},
    {"{打架}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Fight"},
    {"{流感}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Flu"},
    {"{呆}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Freeze"},
    {"{皱眉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Frown"},
    {"{致敬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Greet"},
    {"{鬼脸}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Grimace"},
    {"{龇牙}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Growl"},
    {"{开心}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Happy"},
    {"{心}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Heart"},
    {"{恐惧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Horror"},
    {"{生病}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ill"},
    {"{无辜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Innocent"},
    {"{功夫}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Kongfu"},
    {"{花痴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Love"},
    {"{邮件}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Mail"},
    {"{化妆}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Makeup"},
    {"{沉思}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Meditate"},
    {"{可怜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Miserable"},
    {"{好}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Okay"},
    {"{漂亮}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Pretty"},
    {"{吐}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Puke"},
    {"{握手}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shake"},
    {"{喊}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shout"},
    {"{闭嘴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shuuuu"},
    {"{害羞}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shy"},
    {"{睡觉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sleep"},
    {"{微笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Smile"},
    {"{吃惊}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Suprise"},
    {"{失败}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Surrender"},
    {"{流汗}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sweat"},
    {"{流泪}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tear"},
    {"{悲剧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tears"},
    {"{想}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Think"},
    {"{偷笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Titter"},
    {"{猥琐}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ugly"},
    {"{胜利}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Victory"},
    {"{雷锋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Volunteer"},
    {"{委屈}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Wronged"},
    {"{老农}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\laonong"},
}

local EmoteTableFrame = nil
local fmtstring = nil
local customEmoteStartIndex = 1
local emotePatterns = {}

-- 构建替换表
local function BuildEmotePatterns(iconSize)
    local patterns = {}
    for i = customEmoteStartIndex, #emotes do
        patterns[emotes[i][1]] = string.format("\124T%s:%d\124t", emotes[i][2], iconSize)
    end
    return patterns
end

-- 12.0安全修复：表情过滤器函数
local function ChatEmoteFilter(self, event, msg, ...)

    local isSafe, safeMsg = pcall(tostring, msg)
    if not isSafe then
        -- 字符串受保护（secret string），直接放行不做任何处理
        return false, msg, ...
    end
    
    -- 如果转换成功，使用转换后的安全字符串
    msg = safeMsg or msg
    
    if not fmtstring or not msg then return false, msg, ... end

    -- 使用pcall包装所有字符串操作，防止taint传播
    local success, result = pcall(function()
        return string_gsub(msg, "({[^}]+})", function(match)
            return emotePatterns[match] or match
        end)
    end)
    
    if success then
        return false, result, ...
    else
        -- 如果处理失败，返回原始消息，避免破坏聊天
        return false, msg, ...
    end
end

local function EmoteIconMouseUp(frame, button)
    if button == "LeftButton" then
        local chatStyle = GetCVar("chatStyle")
        local chatFrame = chatStyle == "im" and SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
        local eb = chatFrame and chatFrame.editBox
        if eb then
            eb:Insert(frame.text)
            eb:Show()
            eb:SetFocus()
        end
    end
    _G.LNuiChatEmote.Toggle()
end

function _G.LNuiChatEmote.Init()
    if EmoteTableFrame then return end

    local iconSize = 20
    local listIconSize = 20
    local offsetX = 290
    local offsetY = 55

    local chatFrame = DEFAULT_CHAT_FRAME
    local _, fontSize = chatFrame:GetFont()
    iconSize = math.max(math.floor(fontSize or 14), iconSize)
    fmtstring = string.format("\124T%%s:%d\124t", iconSize)
    emotePatterns = BuildEmotePatterns(iconSize)

    EmoteTableFrame = CreateFrame("Frame", "LNuiChatEmoteFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    EmoteTableFrame:SetMovable(true)
    EmoteTableFrame:RegisterForDrag("LeftButton")
    EmoteTableFrame:SetScript("OnDragStart", EmoteTableFrame.StartMoving)
    EmoteTableFrame:SetScript("OnDragStop", EmoteTableFrame.StopMovingOrSizing)
    EmoteTableFrame:EnableMouse(true)
    EmoteTableFrame:SetWidth((listIconSize + 6) * 12 + 10)
    EmoteTableFrame:SetHeight((listIconSize + 6) * 5 + 10)
    EmoteTableFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = {left = 3, right = 3, top = 3, bottom = 3}
    })
    EmoteTableFrame:SetBackdropColor(0.05, 0.05, 0.05, 0.8)
    EmoteTableFrame:SetBackdropBorderColor(0.3, 0.3, 0.3)
    EmoteTableFrame:SetFrameStrata("DIALOG")
    EmoteTableFrame:Hide()

    local row, col = 1, 1
    for i = 1, #emotes do
        local text = emotes[i][1]
        local texture = emotes[i][2]
        local icon = CreateFrame("Frame", nil, EmoteTableFrame)
        icon:SetWidth(listIconSize + 6)
        icon:SetHeight(listIconSize + 6)
        icon.text = text
        icon.texture = icon:CreateTexture(nil, "ARTWORK")
        icon.texture:SetTexture(texture)
        icon.texture:SetAllPoints(icon)
        icon:Show()
        icon:SetPoint("TOPLEFT",
            5 + (col - 1) * (listIconSize + 6),
            -5 - (row - 1) * (listIconSize + 6)
        )
        icon:SetScript("OnMouseUp", EmoteIconMouseUp)
        icon:EnableMouse(true)
        col = col + 1
        if col > 12 then
            row = row + 1
            col = 1
        end
    end

    local filterEvents = {
        "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_AFK", "CHAT_MSG_DND",
        "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
        "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_COMMUNITIES_CHANNEL",
    }
    
    for _, event in ipairs(filterEvents) do
        pcall(function()
            ChatFrame_AddMessageEventFilter(event, ChatEmoteFilter)
        end)
    end
end

function _G.LNuiChatEmote.Toggle()
    if not EmoteTableFrame then
        _G.LNuiChatEmote.Init()
    end

    -- 动态调整锚点：优先依附于频道条（_G.LNuiChat）上方，否则回退到输入框下方
    EmoteTableFrame:ClearAllPoints()

    local channelBar = _G.LNuiChat or _G.ChannelBar
    if channelBar then
        EmoteTableFrame:SetPoint("BOTTOM", channelBar, "TOP", 250, 5)
    else
        local editBox = _G.ChatFrame1EditBox or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
        if editBox then
            EmoteTableFrame:SetPoint("BOTTOM", editBox, "BOTTOM", 290, 55)
        else
            EmoteTableFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end

    if EmoteTableFrame:IsShown() then
        EmoteTableFrame:Hide()
    else
        EmoteTableFrame:Show()
    end
end

-- ========================================================================================================================
-- 第六部分：密语粘性设置
-- ========================================================================================================================
local function InitializeWhisperSticky()
    -- 等待数据库初始化
    C_Timer.After(0.1, function()
        if not _G.LNuiChatDB then
            _G.LNuiChatDB = {}
        end
        
        -- 默认值为 false（取消粘性），除非用户明确启用
        local enabled = _G.LNuiChatDB.whisperStickyEnabled
        
        if enabled then
            ChatTypeInfo["WHISPER"].sticky = 1
            ChatTypeInfo["BN_WHISPER"].sticky = 1
        else
            -- 默认取消粘性
            ChatTypeInfo["WHISPER"].sticky = 0
            ChatTypeInfo["BN_WHISPER"].sticky = 0
        end
    end)
end

-- ========================================================================================================================
-- 第八部分：表情动作模块，来源于：obbbbb @ NGA，https://nga.178.com/read.php?tid=46377749
-- ========================================================================================================================
_G.LNuiChatEmoteSearch = _G.LNuiChatEmoteSearch or {}

-- 完整的表情数据库（178个表情）
local EmoteList = {
  -- 常用（优先）
  {token="wave", zh="挥手", en="wave", py="huishou hs"},
  {token="cheer", zh="欢呼", en="cheer", py="huanhu hh"},
  {token="clap", zh="鼓掌", en="clap", py="guzhang gz"},
  {token="laugh", zh="大笑", en="laugh", py="daxiao dx"},
  {token="smile", zh="微笑", en="smile", py="weixiao wx"},
  {token="hi", zh="打招呼", en="hi", py="dazhaohu dzh"},
  {token="bye", zh="再见", en="bye", py="zaijian zj"},
  {token="thanks", zh="谢谢", en="thanks", py="xiexie xx"},
  {token="thank", zh="感谢", en="thank", py="ganxie gx"},
  {token="hug", zh="拥抱", en="hug", py="yongbao yb"},
  {token="kiss", zh="飞吻", en="kiss", py="feiwen fw"},
  {token="dance", zh="跳舞", en="dance", py="tiaowu tw"},
  {token="salute", zh="敬礼", en="salute", py="jingli jl"},
  {token="flex", zh="秀肌肉", en="flex", py="xiujirou xjr"},
  {token="rofl", zh="笑翻", en="rofl", py="rofl"},
  {token="lol", zh="大笑", en="lol", py="lol"},
  {token="point", zh="指向", en="point", py="zhixiang zx"},
  {token="wait", zh="等一下", en="wait", py="dengyixia dyx"},
  {token="ready", zh="准备", en="ready", py="zhunbei zb"},
  {token="no", zh="摇头", en="no", py="yaotou yt"},
  {token="yes", zh="点头", en="yes", py="diantou dt"},
  {token="yawn", zh="打哈欠", en="yawn", py="dahaqian dhq"},
  {token="sleep", zh="睡觉", en="sleep", py="shuijiao sj"},
  {token="tired", zh="累了", en="tired", py="leilei ll"},
  {token="drink", zh="喝酒", en="drink", py="hejiu hj"},
  {token="eat", zh="吃东西", en="eat", py="chidongxi cdx"},
  {token="burp", zh="打嗝", en="burp", py="dag e dg"},
  -- 其他（保留并扩展）
  {token="agree", zh="同意", en="agree", py="tongyi ty"},
  {token="angry", zh="生气", en="angry", py="shengqi sq"},
  {token="applaud", zh="喝彩", en="applaud", py="hecai hc"},
  {token="beckon", zh="招手过来", en="beckon", py="zhaoshou zs"},
  {token="beg", zh="乞求", en="beg", py="qiuqiu qq"},
  {token="bored", zh="无聊", en="bored", py="wuliao wl"},
  {token="comfort", zh="安慰", en="comfort", py="anwei aw"},
  {token="confused", zh="困惑", en="confused", py="kunhuo kh"},
  {token="congrats", zh="祝贺", en="congrats", py="zhuhe zh"},
  {token="cough", zh="咳嗽", en="cough", py="kesou ks"},
  {token="drool", zh="流口水", en="drool", py="liukoushui lks"},
  {token="facepalm", zh="捂脸", en="facepalm", py="wulian wl2"},
  {token="gasp", zh="倒吸气", en="gasp", py="daoxiqi dxq"},
  {token="giggle", zh="咯咯笑", en="giggle", py="gegexiao ggx"},
  {token="glare", zh="瞪眼", en="glare", py="dengyan dy"},
  {token="growl", zh="低吼", en="growl", py="dihou dh"},
  {token="happy", zh="开心", en="happy", py="kaixin kx"},
  {token="kneel", zh="下跪", en="kneel", py="xiagui xg"},
  {token="lick", zh="舔", en="lick", py="tian t"},
  {token="moan", zh="呻吟", en="moan", py="shenyin sy2"},
  {token="moon", zh="露屁股", en="moon", py="lubigu lb"},
  {token="nod", zh="点头", en="nod", py="diantou dt"},
  {token="purr", zh="呼噜", en="purr", py="hulu hl"},
  {token="rasp", zh="吐舌头", en="rasp", py="tushetou tst"},
  {token="roar", zh="怒吼", en="roar", py="nuhou nh"},
  {token="rude", zh="粗鲁", en="rude", py="culu cl"},
  {token="scratch", zh="抓挠", en="scratch", py="zhuanao zn"},
  {token="shout", zh="大喊", en="shout", py="dahan dh2"},
  {token="sigh", zh="叹气", en="sigh", py="tanqi tq"},
  {token="slap", zh="扇巴掌", en="slap", py="shanbazhang sbz"},
  {token="smirk", zh="坏笑", en="smirk", py="huaixiao hx"},
  {token="snicker", zh="窃笑", en="snicker", py="qiexiao qx"},
  {token="spit", zh="吐口水", en="spit", py="tukoushui tks"},
  {token="stare", zh="盯着看", en="stare", py="dingzeka dzk"},
  {token="taunt", zh="嘲讽", en="taunt", py="chaofeng cf2"},
  {token="tease", zh="取笑", en="tease", py="quxiao qx2"},
  {token="victory", zh="胜利", en="victory", py="shengli sl"},
  {token="violin", zh="拉小提琴", en="violin", py="laxiaotiqin lxtq"},
  {token="whistle", zh="吹口哨", en="whistle", py="chuikoushao cks"},
  {token="work", zh="工作", en="work", py="gongzuo gz3"},
  -- 更多可继续加在这里...
  {token="absent", zh="走神", en="absent", py="zoushen zs"},
  {token="amaze", zh="惊叹", en="amaze", py="jingtan jt"},
  {token="mad", zh="生气", en="mad", py="shengqi sq"},
  {token="apologize", zh="道歉", en="apologize", py="daoqian dq"},
  {token="sorry", zh="抱歉", en="sorry", py="baoqian bq"},
  {token="bravo", zh="喝彩", en="bravo", py="hecai hc"},
  {token="applause", zh="鼓掌喝彩", en="applause", py="guzhanghecai gzhc"},
  {token="arm", zh="搭肩", en="arm", py="dajian dj"},
  {token="attacktarget", zh="攻击目标", en="attacktarget", py="gongjimubiao gjmb"},
  {token="awe", zh="敬畏", en="awe", py="jingwei jw"},
  {token="backpack", zh="翻背包", en="backpack", py="fanbeibao fbb"},
  {token="pack", zh="翻背包", en="pack", py="fanbeibao fbb"},
  {token="badfeeling", zh="不祥预感", en="badfeeling", py="buxiangyugan bxyg"},
  {token="bad", zh="不好感觉", en="bad", py="buhaoganjue bhgj"},
  {token="bark", zh="汪汪叫", en="bark", py="wangwangjiao wwj"},
  {token="bashful", zh="害羞", en="bashful", py="haixiu hx"},
  {token="bite", zh="咬", en="bite", py="yao y"},
  {token="blame", zh="责怪", en="blame", py="zeguai zg"},
  {token="blank", zh="发呆", en="blank", py="fadai fd"},
  {token="bleed", zh="流血", en="bleed", py="liuxue lx"},
  {token="blood", zh="流血", en="blood", py="liuxue lx"},
  {token="blink", zh="眨眼", en="blink", py="zhayan zy"},
  {token="blush", zh="脸红", en="blush", py="lianhong lh"},
  {token="boggle", zh="震惊", en="boggle", py="zhenjing zj"},
  {token="bonk", zh="敲头", en="bonk", py="qiaotou qt"},
  {token="doh", zh="敲头", en="doh", py="qiaotou qt"},
  {token="boop", zh="点鼻子", en="boop", py="dianbizi dbz"},
  {token="bounce", zh="蹦跳", en="bounce", py="bengtiao bt"},
  {token="bow", zh="鞠躬", en="bow", py="jugong jg"},
  {token="brandish", zh="挥舞武器", en="brandish", py="huiwuwuqi hwwq"},
  {token="brb", zh="马上回来", en="brb", py="mashanghuilai mshl"},
  {token="breath", zh="深呼吸", en="breath", py="shenhuxi shx"},
  {token="belch", zh="打嗝", en="belch", py="dage dg"},
  {token="goodbye", zh="再见", en="goodbye", py="zaijian zj"},
  {token="farewell", zh="告别", en="farewell", py="gaobie gb"},
  {token="cackle", zh="狂笑", en="cackle", py="kuangxiao kx"},
  {token="calm", zh="冷静", en="calm", py="lengjing lj"},
  {token="challenge", zh="挑战", en="challenge", py="tiaozhan tz"},
  {token="charge", zh="冲锋", en="charge", py="chongfeng cf"},
  {token="charm", zh="迷人", en="charm", py="miren mr"},
  {token="woot", zh="欢呼", en="woot", py="huanhu hh"},
  {token="chicken", zh="学鸡", en="chicken", py="xueji xj"},
  {token="flap", zh="学鸡", en="flap", py="xueji xj"},
  {token="strut", zh="学鸡", en="strut", py="xueji xj"},
  {token="chuckle", zh="轻笑", en="chuckle", py="qingxiao qx"},
  {token="chug", zh="豪饮", en="chug", py="haoyin hy"},
  {token="cold", zh="寒冷", en="cold", py="hanleng hl"},
  {token="commend", zh="称赞", en="commend", py="chengzan cz"},
  {token="grats", zh="祝贺", en="grats", py="zhuhe zh"},
  {token="cower", zh="畏缩", en="cower", py="weishuo ws"},
  {token="fear", zh="害怕", en="fear", py="haipa hp"},
  {token="cry", zh="哭泣", en="cry", py="kuqi kq"},
  {token="sob", zh="抽泣", en="sob", py="chouqi cq"},
  {token="weep", zh="哭", en="weep", py="ku k"},
  {token="ding", zh="升级", en="ding", py="shengji sj"},
  {token="disagree", zh="不同意", en="disagree", py="butongyi bty"},
  {token="duck", zh="躲避", en="duck", py="duobi db"},
  {token="chew", zh="咀嚼", en="chew", py="jujue jj"},
  {token="feast", zh="大吃", en="feast", py="dachi dc"},
  {token="encourage", zh="鼓励", en="encourage", py="guli gl"},
  {token="eye", zh="打量", en="eye", py="daliang dl"},
  {token="faint", zh="晕倒", en="faint", py="yundao yd"},
  {token="fart", zh="放屁", en="fart", py="fangpi fp"},
  {token="flee", zh="逃跑", en="flee", py="taopao tp"},
  {token="retreat", zh="撤退", en="retreat", py="chetui ct"},
  {token="strong", zh="强壮", en="strong", py="qiangzhuang qz"},
  {token="flirt", zh="调情", en="flirt", py="tiaoqing tq"},
  {token="followme", zh="跟我来", en="followme", py="genwolai gwl"},
  {token="frown", zh="皱眉", en="frown", py="zhoumei zm"},
  {token="gasp", zh="惊讶", en="gasp", py="jingya jy"},
  {token="grin", zh="坏笑", en="grin", py="huaixiao hx"},
  {token="groan", zh="呻吟", en="groan", py="shenyin sy"},
  {token="guffaw", zh="大笑", en="guffaw", py="daxiao dx"},
  {token="hail", zh="致意", en="hail", py="zhiyi zy"},
  {token="hello", zh="你好", en="hello", py="nihao nh"},
  {token="hungry", zh="饥饿", en="hungry", py="jie e je"},
  {token="liedown", zh="躺下", en="liedown", py="tangxia tx"},
  {token="listen", zh="听", en="listen", py="ting t"},
  {token="look", zh="看", en="look", py="kan k"},
  {token="lost", zh="迷路", en="lost", py="milu ml"},
  {token="love", zh="爱", en="love", py="ai a"},
  {token="massage", zh="按摩", en="massage", py="anmo am"},
  {token="meow", zh="喵叫", en="meow", py="miaojiao mj"},
  {token="mock", zh="嘲笑", en="mock", py="chaoxiao cx"},
  {token="moo", zh="学牛叫", en="moo", py="xueniao xn"},
  {token="mourn", zh="哀悼", en="mourn", py="aidao ad"},
  {token="nosepick", zh="挖鼻孔", en="nosepick", py="wabikong wbk"},
  {token="panic", zh="惊慌", en="panic", py="jinghuang jh"},
  {token="pat", zh="拍拍", en="pat", py="paipai pp"},
  {token="pet", zh="抚摸", en="pet", py="fumo fm"},
  {token="pity", zh="怜悯", en="pity", py="lianmin lm"},
  {token="plead", zh="恳求", en="plead", py="kenqiu kq"},
  {token="poke", zh="戳", en="poke", py="chuo c"},
  {token="ponder", zh="沉思", en="ponder", py="chensi cs"},
  {token="praise", zh="赞美", en="praise", py="zanmei zm"},
  {token="pray", zh="祈祷", en="pray", py="qidao qd"},
  {token="punch", zh="打", en="punch", py="da d"},
  {token="puzzled", zh="疑惑", en="puzzled", py="yihuo yh"},
  {token="quack", zh="鸭叫", en="quack", py="yajiao yj"},
  {token="rasp", zh="粗鲁手势", en="rasp", py="culushoushi clss"},
  {token="revenge", zh="复仇", en="revenge", py="fuchou fc"},
  {token="snort", zh="哼", en="snort", py="heng h"},
  {token="surprised", zh="惊讶", en="surprised", py="jingya jy"},
  {token="surrender", zh="投降", en="surrender", py="touxiang tx"},
  {token="think", zh="思考", en="think", py="sikao sk"},
  {token="thirsty", zh="口渴", en="thirsty", py="kouke kk"},
  {token="tickle", zh="挠痒", en="tickle", py="naoyang ny"},
  {token="train", zh="小火车", en="train", py="xiaohuoche xhc"},
  {token="welcome", zh="欢迎", en="welcome", py="huanying hy"},
  {token="whoa", zh="哇哦", en="whoa", py="wao wo"},
  {token="wink", zh="眨眼", en="wink", py="zhayan zy"},
}

-- 浅拷贝
local function copyTable(t)
  local r = {}
  for k,v in ipairs(t) do r[k] = v end
  return r
end

-- 表情动作主窗口
local EmoteSearchFrame = nil
local filteredEmotes = copyTable(EmoteList)
local MAX_BUTTONS = 200  -- 增加按钮数量以容纳更多表情
local emoteButtons = {}

-- 更新列表函数
local function UpdateEmoteList(query)
  if not query or query == "" then
    filteredEmotes = copyTable(EmoteList)
  else
    query = string.lower(query)
    filteredEmotes = {}
    local asciiQuery = string.match(query, "^[a-z0-9]+$")
    for _, e in ipairs(EmoteList) do
      local tok = string.lower(e.token or "")
      local en = string.lower(e.en or "")
      local zh = string.lower(e.zh or "")
      local py = string.lower(e.py or "")
      local matched = false

      if asciiQuery then
        if py ~= "" and string.find(py, query, 1, true) then matched = true end
        if not matched and string.find(tok, query, 1, true) then matched = true end
        if not matched and string.find(en, query, 1, true) then matched = true end
        if not matched and py ~= "" then
          for p in string.gmatch(py, "%S+") do
            if string.sub(p,1,string.len(query)) == query then
              matched = true; break
            end
          end
        end
      else
        if string.find(tok, query, 1, true) then matched = true end
        if not matched and string.find(en, query, 1, true) then matched = true end
        if not matched and zh ~= "" and string.find(zh, query, 1, true) then matched = true end
        if not matched and py ~= "" and string.find(py, query, 1, true) then matched = true end
      end

      if matched then table.insert(filteredEmotes, e) end
    end
  end

  local count = #filteredEmotes
  if EmoteSearchFrame and EmoteSearchFrame.content then
    EmoteSearchFrame.content:SetHeight(math.max(1, count * 30))
  end
  
  for i=1,MAX_BUTTONS do
    local b = emoteButtons[i]
    if i <= count then
      local e = filteredEmotes[i]
      b._emote = e
      b.text:SetText(("|cff00ff00%s|r  —  %s"):format(e.token, (e.zh and (e.zh.." ("..(e.en or "")..")") or (e.en or ""))))
      b:Show()
    else
      b:Hide()
    end
  end
end

-- 创建按钮函数
local function CreateEmoteButton(i, content)
  local b = CreateFrame("Button", "LNEmoteSearchBtn"..i, content)
  b:SetSize(290, 28)
  b:SetPoint("TOPLEFT", content, "TOPLEFT", 5, -((i-1)*30))

  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  b.text:SetPoint("LEFT", 6, 0)
  b.text:SetJustifyH("LEFT")

  b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
  b:EnableMouse(true)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")

  b:SetScript("OnClick", function(self, button)
    local e = self._emote
    if not e then return end

    if button == "LeftButton" then
      if type(DoEmote) == "function" then
        local ok = pcall(DoEmote, e.token)
        if not ok then
          pcall(DoEmote, string.upper(e.token))
        end
      else
        RunMacroText("/"..e.token)
      end
    elseif button == "RightButton" then
      local edit
      if ChatEdit_GetActiveWindow then
        edit = ChatEdit_GetActiveWindow()
      else
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox then
          edit = DEFAULT_CHAT_FRAME.editBox
        end
      end

      if edit and edit:HasFocus() and type(edit.Insert) == "function" then
        edit:Insert("/"..e.token.." ")
      else
        ChatFrame_OpenChat("/"..e.token.." ")
      end
    end
  end)

  return b
end

-- 初始化搜索窗口
local function InitEmoteSearchFrame()
  if EmoteSearchFrame then return EmoteSearchFrame end

  local frame = CreateFrame("Frame", "LNuiChatEmoteSearchFrame", UIParent, "BackdropTemplate")
  frame:SetSize(310, 350)
  frame:SetBackdrop({
    bgFile = "Interface/ChatFrame/ChatFrameBackground",
    edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
  })
  frame:SetBackdropColor(0.06,0.06,0.06,0.8)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetClampedToScreen(true)
  frame:SetFrameStrata("DIALOG")

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 12, -10)
  title:SetText("表情动作")

  local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  closeBtn:SetPoint("TOPRIGHT", -6, -6)
  closeBtn:SetScript("OnClick", function() frame:Hide() end)

  local drag = CreateFrame("Frame", nil, frame)
  drag:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  drag:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  drag:SetHeight(28)
  drag:EnableMouse(true)
  drag:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then frame:StartMoving() end
  end)
  drag:SetScript("OnMouseUp", function(self, button)
    frame:StopMovingOrSizing()
  end)

  local search = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
  search:SetSize(220, 24)
  search:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
  search:SetAutoFocus(false)
  search:SetScript("OnTextChanged", function(self)
    UpdateEmoteList(self:GetText())
  end)
  search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  search:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() UpdateEmoteList("") end)
  search:SetText("搜索表情（中/英/拼音）")
  frame.searchBox = search

  local clearBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  clearBtn:SetSize(60, 24)
  clearBtn:SetPoint("LEFT", search, "RIGHT", 8, 0)
  clearBtn:SetText("清空")
  clearBtn:SetScript("OnClick", function() 
    search:SetText("") 
    search:ClearFocus() 
    UpdateEmoteList("") 
  end)

  local help = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  help:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -6)
  help:SetText("左键执行 · 右键插入")

  -- 滚动框
  local scrollFrame = CreateFrame("ScrollFrame", "LNEmoteSearchScroll", frame, "UIPanelScrollFrameTemplate")
  scrollFrame:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -8)
  scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 12)

  local content = CreateFrame("Frame", nil, scrollFrame)
  content:SetSize(290, 1)
  scrollFrame:SetScrollChild(content)
  frame.content = content

  for i=1,MAX_BUTTONS do
    local b = CreateEmoteButton(i, content)
    b:Hide()
    emoteButtons[i] = b
  end

  UpdateEmoteList("")
  
  frame:Hide()
  EmoteSearchFrame = frame
  return frame
end

function _G.LNuiChatEmoteSearch.Toggle()
  local frame = InitEmoteSearchFrame()
  if frame:IsShown() then
    frame:Hide()
  else
    -- 动态调整锚点：优先依附于频道条（_G.LNuiChat）上方，与表情模块一致
    frame:ClearAllPoints()
    
    local channelBar = _G.LNuiChat or _G.ChannelBar
    if channelBar then
      frame:SetPoint("BOTTOM", channelBar, "TOP", 0, 5)
    else
      local editBox = _G.ChatFrame1EditBox or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
      if editBox then
        frame:SetPoint("BOTTOM", editBox, "TOP", 0, 5)
      else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
      end
    end
    
    frame:Show()
    frame.searchBox:SetText("")
    UpdateEmoteList("")
  end
end

-- ========================================================================================================================
-- 第八部分：统一初始化
-- ========================================================================================================================
local addonName = "LNuiChat"

local function InitializeAllFeatures()
    -- 12.0 安全检查：如果在限制环境中，延迟某些功能的初始化
    local inInstance = IsInInstance()
    
    -- 聊天复制已在 PLAYER_LOGIN 中自动初始化，此处只需确保其他功能
    AdjustChatInputPosition()
    InitializeTabSwitch()
    InitializeChatLinkTooltip()
    
    -- 安全地设置 Alt 箭头键模式
    if _G.ChatFrame1EditBox then
        _G.ChatFrame1EditBox:SetAltArrowKeyMode(false)
    end
    
    _G.LNuiChatEmote.Init()
    
    -- 初始化密语粘性设置
    InitializeWhisperSticky()
end

local mainFrame = CreateFrame("Frame")
mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
mainFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(2, InitializeAllFeatures)
    end
end)

-- 确保ADDON_LOADED也能触发（备用）
local loadFrame = CreateFrame("Frame")
loadFrame:RegisterEvent("ADDON_LOADED")
loadFrame:SetScript("OnEvent", function(self, event, addonNameLoaded)
    if addonNameLoaded == addonName then
        C_Timer.After(1, InitializeAllFeatures)
    end
end)

-- 保持原有功能挂钩
local chatFrameHook = CreateFrame("Frame")
chatFrameHook:RegisterEvent("CHAT_MSG_CHANNEL")
chatFrameHook:RegisterEvent("CHAT_MSG_SAY")
chatFrameHook:RegisterEvent("CHAT_MSG_YELL")
chatFrameHook:RegisterEvent("CHAT_MSG_GUILD")
chatFrameHook:RegisterEvent("CHAT_MSG_PARTY")
chatFrameHook:RegisterEvent("CHAT_MSG_RAID")
chatFrameHook:SetScript("OnEvent", function()
    if not tabSwitchHooked then 
        pcall(InitializeTabSwitch) 
    end
    if not chatLinkTooltipHooked then 
        pcall(InitializeChatLinkTooltip) 
    end
end)


