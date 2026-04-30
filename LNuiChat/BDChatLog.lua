-- ==========================================
-- 历史聊天，BDChatLog
-- LengKu
-- https://nga.178.com/read.php?tid=46478931
-- 内存优化版：紧凑数组存储、复用临时表、缓存清理
-- ==========================================
local addonName = ...
local BNNameCache = {}
local suppressMsgState = {}

-- ==========================================
-- 【配置表】
-- ==========================================
local BDCL_Config = {
    MaxMessages         = 1200,   -- 每个标签保存的消息条数
    PageSize            = 100,    -- 日志面板每页显示的行数

    EditBoxMinHeight    = 100, 

    LineSpacing         = 0,      -- 额外行间距，默认0。单位：像素
    ScrollLines         = 5,      -- 鼠标滚轮每次滚动的行数

    -- 【黑名单】指定不保存聊天记录的标签页名称
    IgnoredTabs = {
        --["大脚交易"] = true,
        ["战斗记录"] = true, ["战记"] = true, ["战斗"] = true, ["战"] = true,
    },

    -- 【角色切换器排序】定义角色顺序，不在列表里的角色按字节值排在末尾
    CharOrder = {
        --角色名A-服务器, 角色名B-服务器,
    },
}


-- ==========================================
-- 第一部分：初始化 & 会话分隔线 
-- ==========================================

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame.sessionView = frame.sessionView or {}
local preLoginMessages = {}
local sessionStarted = false

-- ── 分割线与登陆前消息缓冲 ───────────────────────────────────────────────
local function AddSessionSeparator()
    if not frame.charDB then return end

    local timestamp = date("%Y-%m-%d %H:%M:%S")
    local sepText   = "|cffA0A0A0------------------------ [ 登录会话: " .. timestamp .. " ] ------------------------|r"

    -- 先插分隔线，再追加登录前消息，最后清空缓冲
    for i = 1, NUM_CHAT_WINDOWS do
        local tabName        = "ChatFrame" .. i
        local tabDisplayName = _G[tabName] and _G[tabName].name

        if not (tabDisplayName and BDCL_Config.IgnoredTabs[tabDisplayName]) then
            frame.charDB[tabName] = frame.charDB[tabName] or {}
            local logData = frame.charDB[tabName]

            -- 插入分隔线
            local lastMsg = logData[#logData]
            if lastMsg and lastMsg.isSeparator then
                lastMsg.t = sepText
            else
                table.insert(logData, { t=sepText, r=1, g=1, b=1, isSeparator=true, dateOnly=date("%Y-%m-%d") })
            end

            -- 追加登录前缓冲的消息
            if preLoginMessages[tabName] and #preLoginMessages[tabName] > 0 then
                for _, msgData in ipairs(preLoginMessages[tabName]) do
                    msgData.t = "- " .. msgData.t
                    table.insert(logData, msgData)
                end
            end
        end

        -- 无论是否黑名单，都清空缓冲
        preLoginMessages[tabName] = nil
    end
end


-- ── PLAYER_LOGIN 事件处理 ─────────────────────────────────────────────────
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then

        -- 初始化全局存档表
        LNuiChatDB = LNuiChatDB or {}
        local charKey = UnitName("player") .. "-" .. GetRealmName()
        LNuiChatDB[charKey] = LNuiChatDB[charKey] or {}

        self.charDB      = LNuiChatDB[charKey]   -- 当前查看用的 DB
        self.currentCharDB = self.charDB          -- 永久指向当前登录角色的 DB

        -- 记录当前角色的标签页名称与数量
        self.charDB["_tabs"] = {}
        for i = 1, NUM_CHAT_WINDOWS do
            local tabLabel = _G["ChatFrame" .. i .. "Tab"]
            if tabLabel and tabLabel:IsShown() then
                self.charDB["_tabs"][i] = _G["ChatFrame" .. i].name or ("频道" .. i)
            end
        end

        -- 记录当前角色的职业标识
        local _, classTag = UnitClass("player")
        self.charDB["_class"] = classTag

        AddSessionSeparator()

        sessionStarted = true
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)


-- ── 检测标签页是否为战斗记录 ──────────
local function IsCombatLogFrame(frame)
    return frame == ChatFrame2
end


-- ── 战网好友名字解析 / 缓存 ──────────────
local function IsSecretValue(v)
    if type(issecretvalue) == "function" then
        local ok, isSecret = pcall(issecretvalue, v)
        if ok and isSecret then
            return true
        end
    end
    return false
end

local function ResolveBNDisplayName(bnID)
    if not bnID then return nil end

    -- 先防 C_BattleNet 或函数本身不存在；否则 pcall 前就可能报错
    if not (C_BattleNet and C_BattleNet.GetAccountInfoByID) then
        return nil
    end

    local ok, bninfo = pcall(C_BattleNet.GetAccountInfoByID, bnID)
    if not ok or type(bninfo) ~= "table" then
        return nil
    end

    local displayName

    -- 优先用 BattleTag；日志里一般只保存 # 前昵称，避免太长
    if type(bninfo.battleTag) == "string" and bninfo.battleTag ~= "" then
        displayName = bninfo.battleTag:match("^(.-)#") or bninfo.battleTag
    end
    -- 兜底：accountName 有时是 |K...|k 保护串，不能直接保存
    if not displayName
        and type(bninfo.accountName) == "string"
        and bninfo.accountName ~= ""
        and not IsSecretValue(bninfo.accountName)
        and not bninfo.accountName:find("|K.-|k")
    then
        displayName = bninfo.accountName
    end

    local gameInfo = bninfo.gameAccountInfo
    local toonName = gameInfo and gameInfo.characterName
    local realmName = gameInfo and (gameInfo.realmDisplayName or gameInfo.realmName)

    return displayName, bninfo.battleTag, toonName, realmName
end

local function CacheBNDisplayName(bnID)
    if not bnID then return nil end

    local cached = BNNameCache[bnID]
    if cached and cached.name then
        cached.time = GetTime()
        return cached.name
    end

    local name, battleTag, toonName, realmName = ResolveBNDisplayName(bnID)
    if name then
        BNNameCache[bnID] = {
            name      = name,
            battleTag = battleTag,
            toonName  = toonName,
            realmName = realmName,
            time      = GetTime(),
        }
    end

    return name
end

-- 通过原生 BN 私聊事件提前缓存名字。AddMessage，优先读缓存
local BNEventFrame = CreateFrame("Frame")
BNEventFrame:RegisterEvent("CHAT_MSG_BN_WHISPER")
BNEventFrame:RegisterEvent("CHAT_MSG_BN_WHISPER_INFORM")
BNEventFrame:SetScript("OnEvent", function(_, event, ...)
    local bnSenderID = select(13, ...)
    if bnSenderID then
        CacheBNDisplayName(bnSenderID)
    end
end)


-- ==========================================
-- 第二部分：消息净化
-- ==========================================

-- ── 对消息文本进行净化处理 ──────────────────────
local function SanitizeMessage(text)
    if not text then return nil end

    local isSafe = pcall(function() return text:find("") end)
    if not isSafe then return "[???]" end
    if type(issecretvalue) == "function" and issecretvalue(text) then return "[???]" end

    -- 还原战网隐藏名
    if text:find("|K.-|k") then
        local isBNMessage = text:find("|HBNplayer") ~= nil
        if isBNMessage then
            local resolvedName = nil
            -- 兜底从原生战网链接中提取 bnetAccountID。
            local realBnIDStr = text:match("|HBNplayer:[^:]*:(%d+)")
            local realBnID = tonumber(realBnIDStr)
            if realBnID then
                resolvedName = CacheBNDisplayName(realBnID)
            end
            -- 只替换 |K...|k 这个隐藏名本体。
            text = text:gsub("|K.-|k", resolvedName or "战网好友")
            text = text:gsub("|HBNplayer.-|h(.-)|h", "%1")
        else
            -- 非 BN 私聊消息中的 |K...|k 可能是其他受保护内容，不强行解析
            text = text:gsub("|K.-|k", "[?]")
        end
    end

    -- 替换被暴雪屏蔽的消息
    if text:find("censoredmessage:") then
        text = text:gsub("|Hcensoredmessage:.-|h.-|h", "[内容被和谐]")
    end

    -- 提取超链接显示文字，清理残留坏链接
    text = text:gsub("|H.-|h(.-)|h", "%1")
    text = text:gsub("|H[^|]+", "")
    -- 移除纹理 / 图标 / atlas 标签
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|A.-|a", "")

    return text
end

-- 剥离消息开头的时间戳
local function StripTimestamp(text)
    if not text then return text end

    text = text:gsub("^|c%x%x%x%x%x%x%x%x%[?%d%d?:?%d%d?:?%d*%]?|r%s*", "")
    text = text:gsub("^%[?%d%d?:?%d%d?:?%d*%]%s*", "")
    text = text:gsub("^|c%x%x%x%x%x%x%x%x%d%d?:?%d%d?:?%d*|r%s*", "")
    text = text:gsub("^%[?%d%d?:?%d%d?%s*[AP]M%]?%s*", "")
    text = text:gsub("^|c%x%x%x%x%x%x%x%x%[?%d+:%d+[:%d]*%]?|r%s*", "")
    text = text:gsub("^%d+:%d+[:%d]*%s*", "")

    return text:gsub("^%s+", "")
end

-- 缩短颜色小数位
local function BDCL_RoundColor(v)
    v = tonumber(v) or 1
    if v < 0 then v = 0 end
    if v > 1 then v = 1 end
    return math.floor(v * 10000 + 0.5) / 10000
end

-- ── 关键词过滤：右框只管是否写入存档 ─────────────
local function BDCL_ColorlessText(text)
    text = tostring(text or "")
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|cn[%w_]+:", "")
    text = text:gsub("|r", "")
    return text
end

-- 把输入框里的关键词拆成列表；支持中文分号；自动去掉首尾空格和重复项
local function BDCL_CollectFilterKeywords(raw)
    raw = tostring(raw or ""):gsub("；", ";")
    local list = {}
    local seen = {}

    for word in raw:gmatch("[^;]+") do
        word = word:gsub("^%s+", ""):gsub("%s+$", "")
        if word ~= "" then
            local key = word:lower()
            if not seen[key] then
                seen[key] = true
                table.insert(list, word)
            end
        end
    end

    return list
end

local function BDCL_NormalizeKeywordFilterText(raw)
    local list = BDCL_CollectFilterKeywords(raw)
    if #list == 0 then return "" end
    return table.concat(list, ";") .. ";"
end

-- 右框：只负责新消息是否写入存档
local function BDCL_GetKeywordFilterSaveText()
    return (LNuiChatDB and LNuiChatDB.KeywordFilterSaveText) or ""
end

-- 判断一条消息是否命中指定关键词组
local function BDCL_MessageMatchesKeywords(text, raw)
    local list = BDCL_CollectFilterKeywords(raw)
    if #list == 0 then return false end

    local plain = BDCL_ColorlessText(text):lower()

    for _, word in ipairs(list) do
        if plain:find(word:lower(), 1, true) then
            return true
        end
    end

    return false
end

local function BDCL_SaveKeywordFilterText(key, raw)
    LNuiChatDB = LNuiChatDB or {}

    local normalized = BDCL_NormalizeKeywordFilterText(raw)
    LNuiChatDB[key] = normalized

    return normalized
end


-- ==========================================
-- 第三部分：消息拦截与存储
-- ==========================================
for i = 1, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame" .. i]
    if chatFrame then
        hooksecurefunc(chatFrame, "AddMessage", function(self, text, r, g, b)

            -- 黑名单 + 战斗记录过滤
            local tabDisplayName = self.name or GetChatWindowInfo(self:GetID())
            if (tabDisplayName and BDCL_Config.IgnoredTabs[tabDisplayName]) or IsCombatLogFrame(self) then
                return
            end
			
            -- 净化消息文本
            text = SanitizeMessage(text)
            if not text or text == "" then return end

            -- 重建时间戳前缀
            text = StripTimestamp(text)
            local tabName  = "ChatFrame" .. i
            local timestamp = "|cffA0A0A0[" .. date("%H:%M:%S") .. "] |r"

			-- 连续相同消息存档刷屏抑制：[???] 和普通重复消息共用
            local state = suppressMsgState[tabName]
            if state and state.text == text then
                state.count = state.count + 1
            else
                state = { text = text, count = 1 }
                suppressMsgState[tabName] = state
            end
            if state.count > 4 then
                return
            elseif state.count == 4 then
                if text == "[???]" then
                    text = "|cffffff00[BDChatLog]：检测到连续多条受保护信息，疑似当前环境暂时限制了信息获取，已自动抑制后续[???]，防止存档刷屏。|r"
                else
                    text = "|cffffff00[BDChatLog]：检测到连续多条相同信息，已自动抑制后续重复“|r".. text ..
                    "|cffffff00”，防止存档刷屏。|r"
                end
            end

            -- 关键词过滤：命中右侧“不写入存档”关键词时，不进入 BDChatLog 存档。
            local blockSaveByKeyword = BDCL_MessageMatchesKeywords(text, BDCL_GetKeywordFilterSaveText())

            local finalText = timestamp .. text

            -- 构建消息条目
            local msgEntry = {
                t           = finalText,
                r           = BDCL_RoundColor(r),
                g           = BDCL_RoundColor(g),
                b           = BDCL_RoundColor(b),
                dateOnly    = date("%Y-%m-%d"),
            }

            -- 右框命中：不写入存档
            if blockSaveByKeyword then
                return
            end

            if not sessionStarted then
                preLoginMessages[tabName] = preLoginMessages[tabName] or {}
                table.insert(preLoginMessages[tabName], msgEntry)
            else

                if not frame.currentCharDB then return end
                frame.currentCharDB[tabName] = frame.currentCharDB[tabName] or {}
                local logData = frame.currentCharDB[tabName]

                -- 刷新判断用：如果玩家原本就在最新页，且没有刻意往上翻，才允许新消息把视图带到最新。
                local pageSizeForRefresh = BDCL_Config.PageSize or 100
                local oldTotalPagesForRefresh = math.max(1, math.ceil(#logData / pageSizeForRefresh))

                table.insert(logData, msgEntry)

                -- 超过上限时，批量裁剪：一次删掉 50 条
                if #logData > BDCL_Config.MaxMessages + 50 then
                    local excess = #logData - BDCL_Config.MaxMessages 
                    for i = 1, #logData - excess do
                        logData[i] = logData[i + excess]
                    end
                    for i = #logData - excess + 1, #logData do
                        logData[i] = nil  
                    end
                end

                -- 新消息刷新策略：
                if BDCL_MainFrame and BDCL_MainFrame:IsShown() and BDCL_MainFrame.currentTab == tabName then

                    if frame.charDB ~= frame.currentCharDB then return end

                    local pageSize   = BDCL_Config.PageSize or 100
                    local totalLines = #logData
                    local totalPages = math.max(1, math.ceil(totalLines / pageSize))
                    local oldTotalPages = oldTotalPagesForRefresh or totalPages

                    BDCL_MainFrame.totalLines = totalLines
                    BDCL_MainFrame.totalPages = totalPages

                    local curPage = BDCL_MainFrame.currentPage or totalPages
                    local wasOnLatestPage = (curPage >= oldTotalPages)

                    if wasOnLatestPage then
                        local sf = BDCL_MainFrame.ScrollFrame
                        local eb = BDCL_MainFrame.EditBox
                        local sb = BDCL_MainFrame.ScrollBar

                        if sf and eb and sb then
                            local maxOffset = math.max(0, eb:GetHeight() - sf:GetHeight())
                            local curOffset = sf:GetVerticalScroll()
                            local nearBottomThreshold = 32
                            local isNearBottom = (maxOffset - curOffset) <= nearBottomThreshold

                            if isNearBottom then
                                -- 原本就在底部：新消息到来后继续追踪最新页。
                                BDCL_MainFrame.currentPage = totalPages
                                BDCL_MainFrame.RenderLog(tabName, "bottom")
                            elseif totalPages == oldTotalPages then
                                -- 没有翻出新页，但当前页内容增加：刷新文字，保留滚动位置。
                                BDCL_MainFrame.RenderLog(tabName, "preserve")
                            else
                                -- 新消息开出新页，但玩家不是在底部：不拉走，只更新页码。
                                if BDCL_MainFrame.UpdatePageLabel then
                                    BDCL_MainFrame.UpdatePageLabel()
                                end
                            end
                        else
                            if BDCL_MainFrame.UpdatePageLabel then
                                BDCL_MainFrame.UpdatePageLabel()
                            end
                        end
                    else
                        -- 正在翻旧页：不要被新消息拉走。
                        if BDCL_MainFrame.UpdatePageLabel then
                            BDCL_MainFrame.UpdatePageLabel()
                        end
                    end
                end
            end
        end)
    end
end


-- ==========================================
-- 第四部分：UI 面板
-- ==========================================
local function CreateUI()

    if BDCL_MainFrame then
        local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
        BDCL_MainFrame.RenderLog(currentActiveTab, "bottom")
        BDCL_MainFrame:Show()
        return
    end

    -- ── 主框架 ───────────────────────────────────────────────────────────────
    local MainFrame = CreateFrame("Frame", "BDCL_MainFrame", UIParent, "ButtonFrameTemplate")
    MainFrame:SetSize(850, 730)
    MainFrame:HookScript("OnHide", function()
        if BDCL_UpdateOpenButtonStyle then BDCL_UpdateOpenButtonStyle() end
    end)
    MainFrame:SetMovable(true)
    MainFrame:EnableMouse(true)
    MainFrame:RegisterForDrag("LeftButton")

    -- 恢复上次关闭时保存的窗口位置，否则居中显示
    if LNuiChatDB and LNuiChatDB.position then
        MainFrame:ClearAllPoints()
        MainFrame:SetPoint(unpack(LNuiChatDB.position))
    else
        MainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end

    -- 恢复上次保存的窗口尺寸
    if LNuiChatDB.size then
        MainFrame:SetSize(LNuiChatDB.size[1], LNuiChatDB.size[2])
    end

    if not tContains(UISpecialFrames, "BDCL_MainFrame") then
        table.insert(UISpecialFrames, "BDCL_MainFrame")
    end


    -- ── 左上角职业头像 ───────────────────────────────────────────────────────
    local _, classTag = UnitClass("player")
    local classIcon   = "Interface\\TargetingFrame\\UI-Classes-Circles"
    local classCoords = CLASS_ICON_TCOORDS[classTag]
    if classCoords then
        if MainFrame.PortraitContainer and MainFrame.PortraitContainer.portrait then
            MainFrame.PortraitContainer.portrait:SetTexture(classIcon)
            MainFrame.PortraitContainer.portrait:SetTexCoord(unpack(classCoords))
            MainFrame.PortraitContainer.portrait:SetIgnoreParentAlpha(true)
            MainFrame.PortraitContainer.portrait:SetAlpha(1)
        end
    end


    -- ── 透明度动态控制 ──────────────────────────────────────────────────────
    local alpha_Stand_BG  = 1.0     --静止时背景透明度
    local alpha_Move_Text = 0.7     --移动时文字透明度
    local alpha_Move_BG   = 0.3     --移动时背景透明度

    local isMoving   = false
    local isDragging = false

    local BackgroundTextures = { MainFrame.Bg, MainFrame.Inset.Bg }
    for _, tex in pairs(BackgroundTextures) do
        if tex then
            tex:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background")
        end
    end

    local function UpdateAlpha()
        if isDragging or isMoving then
            for _, tex in pairs(BackgroundTextures) do
                if tex then tex:SetAlpha(alpha_Move_BG) end
            end
            MainFrame:SetAlpha(alpha_Move_Text)
        else
            for _, tex in pairs(BackgroundTextures) do
                if tex then tex:SetAlpha(alpha_Stand_BG) end
            end
            MainFrame:SetAlpha(1.0)
        end
    end

    local function CheckMoving()
        if IsPlayerMoving() then return true end
        --if IsFalling() then return true end       --地面跳跃是否透明再说吧。。
        if IsFlying() or IsSwimming() then
            local keys = { GetBindingKey("JUMP") }
            for _, k in ipairs(keys) do
                if k and IsKeyDown(k) then return true end
            end
        end
        return false
    end

    local moveTicker = nil
    local function StartMoveTicker()
        if not moveTicker then
            moveTicker = C_Timer.NewTicker(0.1, function()
                local moving = CheckMoving()
                if moving ~= isMoving then
                    isMoving = moving
                    UpdateAlpha()
                end
            end)
        end
    end
    local function StopMoveTicker()
        if moveTicker then
            moveTicker:Cancel()
            moveTicker = nil
        end
    end

    UpdateAlpha()
    MainFrame:HookScript("OnShow", StartMoveTicker)
    MainFrame:HookScript("OnHide", StopMoveTicker)
    StartMoveTicker()
    MainFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
        isDragging = true
        UpdateAlpha()
    end)
    MainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        isDragging = false
        UpdateAlpha()
        if not LNuiChatDB.position then LNuiChatDB.position = {} end
        local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
        LNuiChatDB.position = {
            point, relativeTo and relativeTo:GetName() or "UIParent", relativePoint,
            math.floor(xOfs * 1000 + 0.5) / 1000,
            math.floor(yOfs * 1000 + 0.5) / 1000,
        }
    end)


    -- ── 右下角拖拽缩放按钮 ───────────────────────────────────────────────────
    local resizeBtn = CreateFrame("Button", nil, MainFrame)
    resizeBtn:SetSize(16, 16)
    resizeBtn:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -4, 4)
    resizeBtn:SetFrameLevel(MainFrame:GetFrameLevel() + 20)

    -- 绘制右下角三角形缩放图标
    local resizeTex = resizeBtn:CreateTexture(nil, "OVERLAY")
    resizeTex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeTex:SetAllPoints(resizeBtn)
    resizeBtn:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeBtn:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    -- 缩放尺寸
    local minW, minH = 670, 120
    local maxW, maxH
    local startMouseX, startMouseY, startW, startH

    resizeBtn:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end

        -- 每次拖拽前动态获取屏幕上限（兼容中途改 UI 缩放）
        maxW = math.floor(UIParent:GetWidth()  * 0.9)
        maxH = math.floor(UIParent:GetHeight() * 0.9)

        startMouseX, startMouseY = GetCursorPosition()
        startW = MainFrame:GetWidth()
        startH = MainFrame:GetHeight()

        -- 固定左上角锚点，防止窗口乱，乘以相对缩放比
        local scale = MainFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local left  = MainFrame:GetLeft() * scale
        local top   = MainFrame:GetTop()  * scale
        MainFrame:ClearAllPoints()
        MainFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)

        isDragging = true
        UpdateAlpha()

        -- 按下时动态开启 OnUpdate 监听
        self:SetScript("OnUpdate", function()
            local curX, curY = GetCursorPosition()
            local frameScale = MainFrame:GetEffectiveScale()
            local dx = (curX - startMouseX) / frameScale
            local dy = (startMouseY - curY) / frameScale  -- Y 轴方向相反（向下拖是变大）
            local newW = math.max(minW, math.min(maxW, startW + dx))
            local newH = math.max(minH, math.min(maxH, startH + dy))
            MainFrame:SetSize(newW, newH)

            if MainFrame.EditBox and MainFrame.ScrollFrame then
                MainFrame.EditBox:SetWidth(math.max(100, MainFrame.ScrollFrame:GetWidth() - 8))
            end
            if MainFrame.UpdateTabBtnLayout then MainFrame.UpdateTabBtnLayout() end
        end)
    end)

    resizeBtn:SetScript("OnMouseUp", function(self, button)
        if button ~= "LeftButton" then return end

        -- 松开鼠标，立刻停掉 OnUpdate
        self:SetScript("OnUpdate", nil)
        isDragging = false
        UpdateAlpha()

        local w = MainFrame:GetWidth()
        local h = MainFrame:GetHeight()
        LNuiChatDB.size = {
            math.floor(w * 1000 + 0.5) / 1000,
            math.floor(h * 1000 + 0.5) / 1000,
        }

        local point, relativeTo, relativePoint, xOfs, yOfs = MainFrame:GetPoint()
        LNuiChatDB.position = {
            point,
            relativeTo and relativeTo:GetName() or "UIParent",
            relativePoint,
            math.floor(xOfs * 1000 + 0.5) / 1000,
            math.floor(yOfs * 1000 + 0.5) / 1000,
        }

        -- 刷新内部布局
        if MainFrame.EditBox and MainFrame.ScrollFrame then
            MainFrame.EditBox:SetWidth(math.max(100, MainFrame.ScrollFrame:GetWidth() - 8))
            if MainFrame.currentTab then
                MainFrame.RenderLog(MainFrame.currentTab, "preserve")
            end
            if MainFrame.UpdateTabBtnLayout then MainFrame.UpdateTabBtnLayout() end
        end
    end)


    -- ── 标题：当前标签页名称（由 RenderLog 动态更新）─────────────────────────
    local titleText = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    titleText:SetPoint("TOP", MainFrame, "TOP", 17, -33)


    -- ── 角色切换器 ───────────────────────────────────────────────────────────
    local currentCharKey = UnitName("player") .. "-" .. GetRealmName()

    -- 角色切换器按钮（带圆角金边框）
    local btnSwitchChar = CreateFrame("Button", "BDCL_SwitchCharBtn", MainFrame, "BackdropTemplate")
    btnSwitchChar:SetSize(200, 25)
    btnSwitchChar:SetPoint("TOPLEFT", MainFrame, "TOPLEFT", 58, -30)
    btnSwitchChar:SetFrameLevel(MainFrame:GetFrameLevel() + 10)
    btnSwitchChar:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 8,
        edgeSize = 10,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    btnSwitchChar:SetBackdropColor(0, 0, 0, 0)
    btnSwitchChar:SetBackdropBorderColor(0.8, 0.65, 0.2, 1)
    
    -- 按钮内的角色名
    local switchLabel = btnSwitchChar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    switchLabel:SetPoint("CENTER", 0, 0)

    local function UpdateSwitchLabel(charKey)
        if charKey == currentCharKey then
            local _, classTag = UnitClass("player")
            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classTag]
            if color then
                switchLabel:SetTextColor(color.r, color.g, color.b)
            else
                switchLabel:SetTextColor(1, 1, 1)
            end
        else
            switchLabel:SetTextColor(0.6, 0.6, 0.6)
        end
        switchLabel:SetText(charKey)
    end

    UpdateSwitchLabel(currentCharKey)

    -- 角色列表下拉菜单框
    local charMenu = CreateFrame("Frame", "BDCL_CharMenu", MainFrame, "BackdropTemplate")
    charMenu:SetFrameStrata("DIALOG")
    charMenu:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = true,
        tileSize = 16,
        edgeSize = 12,
        insets   = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    charMenu:SetBackdropColor(0.05, 0.05, 0.05, 0.95)
    charMenu:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
    charMenu:Hide()
    charMenu.rows = {}

    btnSwitchChar:SetScript("OnClick", function()
        if charMenu:IsShown() then
            charMenu:Hide()
            return
        end

        local chars = {}
        for k in pairs(LNuiChatDB) do
            if type(LNuiChatDB[k]) == "table" and k:find("-") then
                table.insert(chars, k)
            end
        end

        table.sort(chars, function(a, b)
            local order = BDCL_Config.CharOrder or {}
            local ia, ib = 999, 999
            for i, v in ipairs(order) do
                if v == a then ia = i end
                if v == b then ib = i end
            end
            if ia ~= ib then return ia < ib end
            return a < b
        end)

        for _, r in ipairs(charMenu.rows) do r:Hide() end
        charMenu.rows = {}

        local rowH = 22
        for idx, charKey in ipairs(chars) do
            local key = charKey
            local row = CreateFrame("Button", nil, charMenu, "BackdropTemplate")

            row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight", "ADD")
            row:GetHighlightTexture():SetAlpha(0.15)

            row:SetSize(160, rowH)
            row:SetPoint("TOPLEFT", charMenu, "TOPLEFT", 6, -(6 + (idx - 1) * rowH))

            -- 角色名标签：当前角色职业色，其他灰色
            local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            lbl:SetPoint("LEFT", 4, 0)
            lbl:SetText(charKey)
            if charKey == currentCharKey then
                local _, classTag = UnitClass("player")
                local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classTag]
                if color then
                    lbl:SetTextColor(color.r, color.g, color.b)
                else
                    lbl:SetTextColor(1, 1, 1)
                end
            else
                lbl:SetTextColor(0.6, 0.6, 0.6)
            end

            row:SetScript("OnClick", function()
                frame.charDB = LNuiChatDB[key]
                MainFrame.RenderLog(MainFrame.currentTab or "ChatFrame1", "bottom")
                UpdateSwitchLabel(key)
                charMenu:Hide()

                -- 更新左上角职业头像：当前角色彩色，其他角色黑白
                local portrait = MainFrame.PortraitContainer and MainFrame.PortraitContainer.portrait
                if portrait then
                    local isCurrentChar = (key == currentCharKey)
                    local targetClass   = isCurrentChar
                        and (select(2, UnitClass("player")))
                        or  LNuiChatDB[key]["_class"]
                    local coords = targetClass and CLASS_ICON_TCOORDS[targetClass]
                    if coords then
                        portrait:SetTexture(classIcon)
                        portrait:SetTexCoord(unpack(coords))
                        portrait:SetDesaturated(not isCurrentChar)
                    end
                end
            end)

            table.insert(charMenu.rows, row)
        end

        -- 调整菜单高度并定位到按钮正下方
        charMenu:SetSize(172, 12 + #chars * rowH)
        charMenu:SetPoint("TOPLEFT", btnSwitchChar, "BOTTOMLEFT", 0, -2)
        charMenu:Show()
    end)


    -- ── 标签页切换按钮（< / >）──────────────────────────────────────────────
    local btnTabPrev = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnTabPrev:SetFrameLevel(MainFrame:GetFrameLevel() + 10)  -- 强行提到顶层，防止被遮挡
    btnTabPrev:SetSize(40, 25)
    btnTabPrev:SetText("<")
    btnTabPrev:SetPoint("RIGHT", titleText, "CENTER", -120, 0)

    btnTabPrev:SetScript("OnClick", function()
        local curNum  = tonumber(MainFrame.currentTab:match("%d+")) or 1
        local nextNum = curNum
        local tabs    = frame.charDB and frame.charDB["_tabs"] or {}
        for i = 1, NUM_CHAT_WINDOWS do
            nextNum = nextNum - 1
            if nextNum < 1 then nextNum = NUM_CHAT_WINDOWS end
            if tabs[nextNum] then break end
        end
        MainFrame.RenderLog("ChatFrame" .. nextNum)
    end)

    local btnTabNext = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnTabNext:SetFrameLevel(MainFrame:GetFrameLevel() + 10)  -- 强行提到顶层，防止被遮挡
    btnTabNext:SetSize(40, 25)
    btnTabNext:SetText(">")
    btnTabNext:SetPoint("LEFT", titleText, "CENTER", 120, 0)

    btnTabNext:SetScript("OnClick", function()
        local curNum  = tonumber(MainFrame.currentTab:match("%d+")) or 1
        local nextNum = curNum
        local tabs    = frame.charDB and frame.charDB["_tabs"] or {}
        for i = 1, NUM_CHAT_WINDOWS do
            nextNum = nextNum + 1
            if nextNum > NUM_CHAT_WINDOWS then nextNum = 1 end
            if tabs[nextNum] then break end
        end
        MainFrame.RenderLog("ChatFrame" .. nextNum)
    end)

    -- ── 搜索框 ───────────────────────────────────────────────────────────────
    MainFrame.searchResults = nil

    local searchBox = CreateFrame("EditBox", "BDCL_SearchBox", MainFrame, "SearchBoxTemplate")
    searchBox:SetSize(190, 23)
    searchBox:SetPoint("RIGHT", MainFrame, "TOPRIGHT", -30, -42)
    searchBox:SetFrameLevel(MainFrame:GetFrameLevel() + 10)
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject(ChatFontNormal)
    searchBox:SetMaxLetters(100)
    searchBox.Instructions:SetText("搜索当前标签")

    -- 搜索按钮文字刷新
    local UpdatePagingButtonsState

    local function SetButtonEnabledVisual(btn, enabled)
        if not btn then return end
        btn:SetEnabled(enabled)
        if enabled then
            btn:SetAlpha(1)
        else
            btn:SetAlpha(0.35)
        end
    end

    UpdatePagingButtonsState = function()
        local inSearchMode = MainFrame.searchResults ~= nil
        SetButtonEnabledVisual(MainFrame.PrevPageButton, not inSearchMode)
        SetButtonEnabledVisual(MainFrame.NextPageButton, not inSearchMode)
        SetButtonEnabledVisual(MainFrame.NewestPageButton, not inSearchMode)
    end

    local function UpdateDeleteButtonText()
        if MainFrame.DeletePageButton then
            if MainFrame.searchResults then
                MainFrame.DeletePageButton:SetText("删除所有搜索结果")
            else
                MainFrame.DeletePageButton:SetText("删除当前页")
            end
        end
        UpdatePagingButtonsState()
    end

    -- 渲染搜索结果：搜索模式下不分页，所有结果放在一页
    local function RenderSearchResults()
        local sr = MainFrame.searchResults
        if not sr then return end
        local entries = sr.entries or {}
        local keyword = sr.keyword or ""
        local pageLines = {}
        local resultHeader = string.format(
            "|cff00CCFF── 搜索 |cffFF6600>>|r|cffffffff%s|r|cffFF6600<<|r" ..
            "|cff00CCFF 共找到 |cffFF8C00%d|r|cff00CCFF 条结果 ──|r",
            keyword, #entries
        )
        table.insert(pageLines, resultHeader)
        for _, entry in ipairs(entries) do
            table.insert(pageLines, entry.line)
        end
        -- 搜索模式强制只有 1 页
        MainFrame.totalLines = #entries
        MainFrame.totalPages = 1
        MainFrame.currentPage = 1
        local eb = MainFrame.EditBox
        if eb then
            eb:SetText(table.concat(pageLines, "\n"))
            eb:SetHeight(1)
            local actualHeight = math.max(BDCL_Config.EditBoxMinHeight, eb:GetHeight() + 60)
            eb:SetHeight(actualHeight)
        end
        -- 搜索结果固定从顶部开始显示；这里不延迟，避免二次跳动。
        local sf  = MainFrame.ScrollFrame
        local sb  = MainFrame.ScrollBar
        local ebr = MainFrame.EditBox
        if sf and sb and ebr then
            local maxOffset = math.max(0, ebr:GetHeight() - sf:GetHeight())
            sb:SetMinMaxValues(0, maxOffset)
            sf:SetVerticalScroll(0)
            sb:SetValue(0)
        end
        if MainFrame.UpdatePageLabel then
            MainFrame.UpdatePageLabel()
        end
    end

    -- 搜索核心：遍历当前角色 + 当前标签页的全量日志
    local function DoSearch(keyword)
        if not keyword or keyword == "" then
            MainFrame.searchResults = nil
            UpdateDeleteButtonText()
            MainFrame.RenderLog(MainFrame.currentTab or "ChatFrame1", "restore")
            return
        end
        local tabName = MainFrame.currentTab or "ChatFrame1"
        local logs    = frame.charDB and frame.charDB[tabName] or {}
        local lowerKw = keyword:lower()
        local matched = {}

        local escapedKw = keyword:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        local casePattern = escapedKw:gsub("([%a])", function(c)
            return "[" .. c:upper() .. c:lower() .. "]"
        end)
        for logIndex, msgData in ipairs(logs) do
            local raw = msgData.t or ""
            local plain = raw:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            if plain:lower():find(lowerKw, 1, true) then
                -- 转义码
                local parts = {}
                local function protect(s)
                    parts[#parts + 1] = s
                    return "\1" .. string.char(#parts) .. "\2"
                end
                local safe = raw
                    :gsub("|c%x%x%x%x%x%x%x%x", protect)
                    :gsub("|cn[%w_]+:", protect)
                    :gsub("|[rRhHkK]", protect)
                local highlighted = safe:gsub("(" .. casePattern .. ")", "|cffFF6600>>|r%1|cffFF6600<<|r")
                highlighted = highlighted:gsub("\1(.)\2", function(ch)
                    return parts[string.byte(ch)]
                end)
                -- 时间戳加盖完整日期
                if msgData.dateOnly then
                    highlighted = highlighted:gsub(
                        "|cffA0A0A0%[(%d%d:%d%d:%d%d)%]",
                        "|cffA0A0A0[" .. msgData.dateOnly:sub(6) .. " %1]"
                    )
                end
                local line
                if msgData.isSeparator then
                    line = msgData.t
                else
                    local rr = math.floor((msgData.r or 1) * 255)
                    local gg = math.floor((msgData.g or 1) * 255)
                    local bb = math.floor((msgData.b or 1) * 255)
                    line = string.format("|cff%02x%02x%02x%s|r", rr, gg, bb, highlighted)
                end
                -- 记住原始日志的索引，方便删除
                table.insert(matched, {
                    line     = line,
                    logIndex = logIndex,
                    ref      = msgData,
                })
            end
        end
        MainFrame.searchResults = {
            entries = matched,
            keyword = keyword,
            tabName = tabName,
        }
        UpdateDeleteButtonText()
        RenderSearchResults()
    end

    -- 删除当前搜索页
    local function DeleteSearchResults()
        local sr = MainFrame.searchResults
        if not sr or not sr.entries then return end
        local tabName = sr.tabName or MainFrame.currentTab
        local logs = frame.charDB and frame.charDB[tabName]
        if not logs then return end
        local indexMap = {}
        for _, entry in ipairs(sr.entries) do
            local idx = entry.logIndex
            -- 如果搜索之后日志发生过变化，用 ref 重新定位
            if not idx or logs[idx] ~= entry.ref then
                idx = nil
                for j = #logs, 1, -1 do
                    if logs[j] == entry.ref then
                        idx = j
                        break
                    end
                end
            end
            if idx then
                indexMap[idx] = true
            end
        end
        local toDelete = {}
        for idx in pairs(indexMap) do
            table.insert(toDelete, idx)
        end
        table.sort(toDelete, function(a, b) return a > b end)
        for _, idx in ipairs(toDelete) do
            table.remove(logs, idx)
        end
        local deleted = #toDelete
        local keyword = sr.keyword or ""
        print(string.format(
            "|cffff9900[BDChatLog]|r 已删除搜索命中 |cffFF6600>>|r|cffffffff%s|r|cffFF6600<<|r 的共 |cffff5555%d|r 条日志。",
            keyword,
            deleted
        ))
        -- 删除后重新搜索一次，刷新显示
        DoSearch(keyword)
    end

    -- OnTextChanged：实时防抖搜索
    local searchDebounce = nil
    searchBox:HookScript("OnTextChanged", function(self)
        local text = self:GetText()
        if searchDebounce then
            searchDebounce:Cancel()
            searchDebounce = nil
        end
        if text ~= "" then
            searchDebounce = C_Timer.NewTimer(0.1, function()
                DoSearch(text)
            end)
        else
            MainFrame.searchResults = nil
            UpdateDeleteButtonText()
            MainFrame.RenderLog(MainFrame.currentTab or "ChatFrame1", "restore")
        end
    end)

    -- ESC：清空搜索框并还原日志视图
    searchBox:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
        MainFrame.searchResults = nil
        UpdateDeleteButtonText()
        MainFrame.RenderLog(MainFrame.currentTab or "ChatFrame1", "restore")
    end)

    -- 回车：立即触发搜索
    searchBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        DoSearch(self:GetText())
    end)


    -- ── 简单暴力：面板宽度过小时截断标签页名 ─────────────────────────────
    local TAB_COMPACT_WIDTH  = 820
    local TAB_NORMAL_OFFSET  = 120
    local TAB_COMPACT_OFFSET = 52
    local TAB_COMPACT_CHARS  = 5

    local function TruncateTabName(name, maxChars)
        name = name or ""
        local byteIdx, charCount = 1, 0
        while byteIdx <= #name do
            local b = name:byte(byteIdx)
            local step = (b >= 0xF0) and 4 or (b >= 0xE0) and 3 or (b >= 0xC0) and 2 or 1
            charCount = charCount + 1
            if charCount > maxChars then
                return name:sub(1, byteIdx - 1) .. ".."
            end
            byteIdx = byteIdx + step
        end
        return name
    end

    local function UpdateTabBtnLayout()
        local compact = MainFrame:GetWidth() <= TAB_COMPACT_WIDTH
        local offset  = compact and TAB_COMPACT_OFFSET or TAB_NORMAL_OFFSET
        local title   = MainFrame._currentTabTitle or ""
        btnTabPrev:ClearAllPoints()
        btnTabPrev:SetPoint("RIGHT", titleText, "CENTER", -offset, 0)
        btnTabNext:ClearAllPoints()
        btnTabNext:SetPoint("LEFT", titleText, "CENTER", offset, 0)
        titleText:SetText(compact and TruncateTabName(title, TAB_COMPACT_CHARS) or title)
    end

    MainFrame.UpdateTabBtnLayout = UpdateTabBtnLayout


    -- ── 滚动区域 ─────────────────────────────────────────────────────────────
    local ScrollFrame = CreateFrame("ScrollFrame", "BDCL_ScrollFrame", MainFrame, "UIPanelScrollFrameTemplate")
    ScrollFrame:SetPoint("TOPLEFT",     MainFrame, "TOPLEFT",     15,  -70)
    ScrollFrame:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -35,  35)

    local EditBox = CreateFrame("EditBox", "BDCL_EditBox", ScrollFrame)
    EditBox:SetMultiLine(true)
    EditBox:SetMaxLetters(0)
    EditBox:EnableMouse(true)
    EditBox:SetAutoFocus(false)
    EditBox:SetFontObject(ChatFontNormal)
    -- 设置真正显示出来的行间距
    if EditBox.SetSpacing then
        EditBox:SetSpacing(tonumber(BDCL_Config.LineSpacing) or 0)
    end
    EditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    EditBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    ScrollFrame:SetScrollChild(EditBox)

    local scrollBar = _G["BDCL_ScrollFrameScrollBar"]
    ScrollFrame.scrollBar = scrollBar

    -- 只记住“同一标签页、同一页”的滚动位置。同一标签页内翻页再翻回来，滚动位置仍可恢复。
    ScrollFrame:HookScript("OnVerticalScroll", function(self, offset)
        if BDCL_MainFrame and BDCL_MainFrame.currentTab and BDCL_MainFrame.currentPage then
            local tabName = BDCL_MainFrame.currentTab
            local page    = BDCL_MainFrame.currentPage

            frame.sessionView[tabName] = frame.sessionView[tabName] or {}
            frame.sessionView[tabName].pageScroll = frame.sessionView[tabName].pageScroll or {}
            frame.sessionView[tabName].pageScroll[page] = offset
        end
    end)

    -- 鼠标滚轮滚动（自动读取字体大小和行间距）
    ScrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current     = self:GetVerticalScroll()
        local scrollLines = math.max(1, tonumber(BDCL_Config.ScrollLines) or 5)
        local _, fontSize = EditBox:GetFont()
        local lineSpacing = tonumber(BDCL_Config.LineSpacing) or 0
        local lineHeight  = (tonumber(fontSize) or 16) + lineSpacing
        local step        = delta * (scrollLines * lineHeight)
        local maxScroll   = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
        local new         = math.max(0, math.min(maxScroll, current - step))
        self:SetVerticalScroll(new)
    end)

    EditBox:EnableMouseWheel(true)
    EditBox:SetScript("OnMouseWheel", function(self, delta)
        ScrollFrame:GetScript("OnMouseWheel")(ScrollFrame, delta)
    end)

    -- ScrollFrame 尺寸变化时，同步调整 EditBox 宽度并重新渲染
    ScrollFrame:SetScript("OnSizeChanged", function(self, width, height)
        EditBox:SetWidth(math.max(100, width - 8))

        if MainFrame.currentTab then
            if MainFrame.searchResults then
                RenderSearchResults()
            else
                MainFrame.RenderLog(MainFrame.currentTab, "preserve")
            end
        end
    end)


    -- ── 底部控制区：分页按钮 ─────────────────────────────────────────────────────────────
    local btnPrev = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnPrev:SetSize(80, 22)
    btnPrev:SetPoint("BOTTOMLEFT", MainFrame, "BOTTOMLEFT", 10, 4)
    btnPrev:SetText("上一页")

    local btnNext = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNext:SetSize(80, 22)
    btnNext:SetPoint("LEFT", btnPrev, "RIGHT", 6, 0)
    btnNext:SetText("下一页")

    local btnNewest = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNewest:SetSize(110, 22)
    btnNewest:SetPoint("LEFT", btnNext, "RIGHT", 6, 0)
    btnNewest:SetText("跳转到最新")
    
    MainFrame.PrevPageButton   = btnPrev
    MainFrame.NextPageButton   = btnNext
    MainFrame.NewestPageButton = btnNewest

    UpdatePagingButtonsState()
    
    -- 分页按钮点击逻辑 
    btnPrev:SetScript("OnClick", function()
        if MainFrame.currentPage and MainFrame.currentPage > 1 then
            MainFrame.currentPage = MainFrame.currentPage - 1
            MainFrame.RenderLog(MainFrame.currentTab, "restore")
        end
    end)

    btnNext:SetScript("OnClick", function()
        if MainFrame.currentPage and MainFrame.currentPage < MainFrame.totalPages then
            MainFrame.currentPage = MainFrame.currentPage + 1
            MainFrame.RenderLog(MainFrame.currentTab, "restore")
        end
    end)

    btnNewest:SetScript("OnClick", function()
        if MainFrame.totalPages then
            MainFrame.currentPage = MainFrame.totalPages
            MainFrame.RenderLog(MainFrame.currentTab, "bottom")
        end
    end)
    

    -- ── 底部控制区：页码状态 ───────────────────────────────────────────────
    local pageLabel = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pageLabel:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -30, 8)

    MainFrame.UpdatePageLabel = function()
        local cur        = MainFrame.currentPage or 1
        local tot        = MainFrame.totalPages  or 1
        local totalLines = MainFrame.totalLines  or 0
        pageLabel:SetText(string.format("%d / %d 页 (共 %d 条)", cur, tot, totalLines))
    end


    -- ── 底部控制区：删除当前 ─────────────────────────────────
    local btnDeletePage = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnDeletePage:SetSize(150, 22)
    btnDeletePage:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -180, 4)
    btnDeletePage:SetText("删除当前页")

    MainFrame.DeletePageButton = btnDeletePage
    UpdateDeleteButtonText()

    -- 通用删除确认弹窗
    local function BDCL_ConfirmDelete(text, func)
        if type(func) ~= "function" then return end

        StaticPopupDialogs["BDCL_DELETE_CONFIRM"] = {
            text         = text or "确定要删除吗？",
            button1      = "删除",
            button2      = "取消",
            OnAccept     = function()
                func()
            end,
            timeout      = 0,
            whileDead    = true,
            hideOnEscape = true,
        }

        StaticPopup_Show("BDCL_DELETE_CONFIRM")
    end

    btnDeletePage:SetScript("OnClick", function()
        if MainFrame.searchResults then
            BDCL_ConfirmDelete("确定要删除所有搜索结果吗？", DeleteSearchResults)        --弹确认窗
            --DeleteSearchResults()     --不弹确认窗
            return
        end

        if not MainFrame.currentTab or not frame.charDB then return end
        local logs = frame.charDB[MainFrame.currentTab]
        if not logs or #logs == 0 then return end

        local pageSize    = BDCL_Config.PageSize or 100
        local totalLines  = #logs
        local currentPage = MainFrame.currentPage or math.ceil(totalLines / pageSize)
        local startIdx    = (currentPage - 1) * pageSize + 1
        local endIdx      = math.min(totalLines, currentPage * pageSize)

        if startIdx > endIdx then return end

        -- 执行删除操作，并打印删除结果
        local function ExecuteDelete()
            local tabName     = MainFrame.currentTab or "未知标签页"
            local displayName = _G[tabName] and _G[tabName].name or tabName:gsub("ChatFrame", "聊天窗口")

            local startDateTime = "未知"
            local endDateTime   = "未知"
            if logs[startIdx] and logs[startIdx].t then
                local dateOnly = logs[startIdx].dateOnly or ""
                local timeStr  = logs[startIdx].t:match("%[(%d%d:%d%d:%d%d)%]") or ""
                startDateTime  = (dateOnly ~= "" and timeStr ~= "") and (dateOnly .. " " .. timeStr) or "未知"
            end
            if logs[endIdx] and logs[endIdx].t then
                local dateOnly = logs[endIdx].dateOnly or ""
                local timeStr  = logs[endIdx].t:match("%[(%d%d:%d%d:%d%d)%]") or ""
                endDateTime    = (dateOnly ~= "" and timeStr ~= "") and (dateOnly .. " " .. timeStr) or "未知"
            end

            -- 从后往前删除，避免索引错位
            for i = endIdx, startIdx, -1 do table.remove(logs, i) end
            local newTotal      = #logs
            local newTotalPages = math.max(1, math.ceil(newTotal / pageSize))
            if currentPage > newTotalPages then currentPage = newTotalPages end
            MainFrame.currentPage = currentPage
            MainFrame.totalPages  = newTotalPages
            MainFrame.totalLines  = newTotal
            MainFrame.RenderLog(MainFrame.currentTab)
            local viewingChar  = switchLabel:GetText() or "未知角色"
            local viewingClass = frame.charDB and frame.charDB["_class"]
            local classColor   = viewingClass and RAID_CLASS_COLORS and RAID_CLASS_COLORS[viewingClass]
            local charColorHex = classColor
                and string.format("|cff%02x%02x%02x", classColor.r*255, classColor.g*255, classColor.b*255)
                or  "|cffffff00"
            
            print(string.format(
                "%s已删除 %s%s|r 日志中 |cff00ff00%s|r 所选页的共 |cffff5555%d|r 条记录（%s ～ %s），剩余 %d 条。",
                "|cffff9900[BDChatLog]|r ", charColorHex, viewingChar,
                displayName, (endIdx - startIdx + 1), startDateTime, endDateTime, newTotal
            ))
        end
        ExecuteDelete()     --不弹确认窗
        --BDCL_ConfirmDelete("确定要删除当前页吗？", ExecuteDelete)     --弹确认窗
    end)


    -- ── 底部控制区：关键词过滤（右框：只阻止命中的新消息写入存档）────────────
    local saveKeywordBox = CreateFrame("EditBox", "BDCL_KeywordFilterSaveBox", MainFrame, "InputBoxTemplate")
    saveKeywordBox:SetHeight(23)
    saveKeywordBox:SetPoint("TOPLEFT", MainFrame, "BOTTOMLEFT", 10, 0)
    saveKeywordBox:SetPoint("TOPRIGHT", MainFrame, "BOTTOMRIGHT", -20, 0)
    saveKeywordBox:SetFrameLevel(MainFrame:GetFrameLevel() + 10)
    saveKeywordBox:SetAutoFocus(false)
    saveKeywordBox:SetFontObject(ChatFontNormal)
    saveKeywordBox:SetTextColor(0.76, 0.71, 0.60, 1)
    saveKeywordBox:SetMaxLetters(500)

    local saveText = BDCL_GetKeywordFilterSaveText()
    saveKeywordBox:SetText(saveText)
    saveKeywordBox:SetCursorPosition(#saveText)

    local function ApplyKeywordFilters()
        local normalizedSave = BDCL_SaveKeywordFilterText("KeywordFilterSaveText", saveKeywordBox:GetText())
        saveKeywordBox:SetText(normalizedSave)
        saveKeywordBox:SetCursorPosition(#normalizedSave)
        saveKeywordBox:ClearFocus()
    end

    saveKeywordBox:SetScript("OnEnterPressed", ApplyKeywordFilters)
    saveKeywordBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    MainFrame.KeywordFilterSaveBox = saveKeywordBox
    

    -- ── 核心渲染：日志分页 / 滚动 / 页码刷新 ──────────────────────────────
    MainFrame.RenderLog = function(tabName, scrollMode)
        local oldTab = MainFrame.currentTab
        local isTabSwitch = oldTab and oldTab ~= tabName

        if isTabSwitch then
            MainFrame.searchResults = nil
            UpdateDeleteButtonText()
        end

        MainFrame.currentTab = tabName
        -- 标题：优先用被查看角色自己存的标签页名
        local tabNum   = tonumber(tabName:match("%d+"))
        local tabTitle = (frame.charDB and frame.charDB["_tabs"] and frame.charDB["_tabs"][tabNum])
            or (_G[tabName] and _G[tabName].name)
            or tabName
        MainFrame._currentTabTitle = tabTitle
        UpdateTabBtnLayout()

        -- 读取当前标签页日志
        local logs = frame.charDB and frame.charDB[tabName] or {}

        -- 切换标签页时永远跳到最新页；同一标签内翻页时保留按钮刚设置的 currentPage。
        local pageSize   = BDCL_Config.PageSize or 100
        local totalLines = #logs
        local totalPages = math.max(1, math.ceil(totalLines / pageSize))
        MainFrame.totalLines, MainFrame.totalPages = totalLines, totalPages

        if scrollMode == "bottom" or isTabSwitch then
            MainFrame.currentPage = totalPages
            scrollMode = "bottom"
        else
            MainFrame.currentPage = math.max(1, math.min(totalPages, MainFrame.currentPage or totalPages))
        end

        -- 只构造当前页内容，不全量重建所有日志
        local startIdx  = (MainFrame.currentPage - 1) * pageSize + 1
        local endIdx    = math.min(totalLines, MainFrame.currentPage * pageSize)
        local pageLines = {}

        for i = startIdx, endIdx do
            local msgData = logs[i]
            if msgData then
                if msgData.isSeparator then
                    table.insert(pageLines, msgData.t)
                else
                    local rr = math.floor((msgData.r or 1) * 255)
                    local gg = math.floor((msgData.g or 1) * 255)
                    local bb = math.floor((msgData.b or 1) * 255)
                    table.insert(pageLines, string.format("|cff%02x%02x%02x%s|r", rr, gg, bb, msgData.t))
                end
            end
        end

        -- preserve 模式要在 SetText 前先记录当前滚动偏移
        local preserveScroll = ScrollFrame and ScrollFrame:GetVerticalScroll() or 0

        EditBox:SetText(table.concat(pageLines, "\n"))

        -- 自动高度。直接同步更新滚动条，不再 C_Timer.After，减少跳跃感。
        EditBox:SetHeight(1)
        local actualHeight = math.max(BDCL_Config.EditBoxMinHeight, EditBox:GetHeight() + 60)
        EditBox:SetHeight(actualHeight)

        -- 防止快速切标签/翻页时，旧的下一帧滚动覆盖新的渲染结果
        MainFrame._renderToken = (MainFrame._renderToken or 0) + 1
        local renderToken = MainFrame._renderToken
        local renderTab   = tabName
        local renderPage  = MainFrame.currentPage
        local renderMode  = scrollMode

        C_Timer.After(0, function()
            if renderToken ~= MainFrame._renderToken then return end
            if MainFrame.currentTab ~= renderTab or MainFrame.currentPage ~= renderPage then return end
            if not (ScrollFrame and scrollBar and EditBox) then return end

            local maxOffset = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
            scrollBar:SetMinMaxValues(0, maxOffset)

            local targetOffset
            if renderMode == "preserve" then
                -- 新消息来了但玩家不在底部：保留当前阅读位置
                targetOffset = preserveScroll
            elseif renderMode == "restore" then
                -- 同一标签内翻页：恢复这一页上次滚动位置；没有记录则默认底部
                local view = frame.sessionView[renderTab]
                targetOffset = view and view.pageScroll and view.pageScroll[renderPage]
                if targetOffset == nil then
                    targetOffset = maxOffset
                end
            else
                -- 切换标签页 / 跳转最新 / 原本就在底部：显示当前页底部
                targetOffset = maxOffset
            end

            targetOffset = math.max(0, math.min(maxOffset, targetOffset))
            ScrollFrame:SetVerticalScroll(targetOffset)
            scrollBar:SetValue(targetOffset)
        end)

        MainFrame.UpdatePageLabel()
    end

    MainFrame.ScrollFrame = ScrollFrame
    MainFrame.EditBox     = EditBox
    MainFrame.ScrollBar   = scrollBar

    -- 首次创建面板时，自动显示当前激活的聊天标签页，并直接定位到最新底部
    local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
    MainFrame.RenderLog(currentActiveTab, "bottom")

    BDCL_MainFrame = MainFrame
end

-- ==========================================
-- 第五部分：入口按钮
-- ==========================================
_G.LNuiChat_ToggleHistory = CreateUI

_G.ChatCopy = { 
    CopyFromFrame = function() 
        if _G.LNuiChat_ToggleHistory then 
            _G.LNuiChat_ToggleHistory() 
        end 
    end 
}