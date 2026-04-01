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

local MaxMessages = 2000				-- 每个角色每个标签页保存的消息条数
local BNNameCache = {}
local AddonName = ...

-- ==========================================
-- 【配置表】
-- ==========================================
local SCL_Config = {

    PageSize = 100,				    -- 日志面板每页显示的最大行数

    EditBoxMinHeight = 200,
    EditBoxMaxHeight = 3000,

    LineHeightMultiplier = 1.2,				    -- 行高倍率，影响 EditBox 自动高度计算
    ScrollLines = 5,				    		-- 鼠标滚轮每次滚动的行数

    -- 【黑名单】指定不保存聊天记录的标签页名称
    IgnoredTabs = {
        ["战斗记录"] = true,		--不保存战斗记录聊天内容
    },

    -- 【角色切换器排序】定义角色顺序,不在列表里的角色会按字节值排（英文名会按字母顺序，汉字会看起来随机）
    CharOrder = {
        --"角色A-服务器", "角色B-服务器", "角色C-服务器",
		--按上面格式随意添加。。。别忘了,逗号
    },
}

-- ==========================================
-- 第一部分：初始化 & 会话分隔线
-- ==========================================

-- 主事件监听框架，用于接收 PLAYER_LOGIN 事件
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")

-- 会话内临时记忆：记录每个标签页的当前页码与滚动位置（仅内存，不存档）
frame.sessionView = frame.sessionView or {}

-- 登录前（DB尚未初始化时）产生的消息，先缓存在这里
local preLoginMessages = {}

-- 标记会话是否已正式开始（PLAYER_LOGIN 触发后置为 true）
local sessionStarted = false

-- 当前登录角色的 key（格式："角色名-服务器"）
local currentCharKey = ""

-- ── 分割线与登陆前消息缓冲 ───────────────────────────────────
local function AddSessionSeparator()
    if not frame.charDB then return end

    local timestamp = date("%Y-%m-%d %H:%M:%S")
    local sepText = "|cffA0A0A0------------------------ [ 登录会话: " .. timestamp .. " ] ------------------------|r"

    -- 向各标签页插入分隔线（黑名单标签页跳过）
    for i = 1, NUM_CHAT_WINDOWS do
        local tabName = "ChatFrame" .. i
        local tabDisplayName = _G[tabName] and _G[tabName].name

        if not (tabDisplayName and SCL_Config.IgnoredTabs[tabDisplayName]) then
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
    end

    -- 将登录前缓冲的消息合并进DB（黑名单标签页跳过）
    for i = 1, NUM_CHAT_WINDOWS do
        local tabName = "ChatFrame" .. i
        local tabDisplayName = _G[tabName] and _G[tabName].name

        if not (tabDisplayName and SCL_Config.IgnoredTabs[tabDisplayName]) then
            if preLoginMessages[tabName] and #preLoginMessages[tabName] > 0 then
                local logData = frame.charDB[tabName]
                for _, msgData in ipairs(preLoginMessages[tabName]) do
                    msgData.t = "- " .. msgData.t  -- 加"-"前缀标记为登录前消息
                    table.insert(logData, msgData)
                end
            end
        end

        preLoginMessages[tabName] = nil
    end
end

-- PLAYER_LOGIN 事件处理
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then

        -- 初始化全局存档表
        LNuiChatDB = LNuiChatDB or {}
        currentCharKey = UnitName("player") .. "-" .. GetRealmName()
        LNuiChatDB[currentCharKey] = LNuiChatDB[currentCharKey] or {}

        self.charDB = LNuiChatDB[currentCharKey]				--当前查看用的DB（切换角色时会指向其他角色）
        self.currentCharDB = self.charDB				        --永久指向当前登录角色的DB，用于写入新消息

        -- 记录当前角色的标签页名称与数量（跳过黑名单中的标签页）
        self.charDB["_tabs"] = {}
        for i = 1, NUM_CHAT_WINDOWS do
            local tabLabel = _G["ChatFrame" .. i .. "Tab"]
            if tabLabel and tabLabel:IsShown() then
                local tabName = _G["ChatFrame" .. i].name or ("频道" .. i)
                -- 跳过黑名单中的标签页
                if not SCL_Config.IgnoredTabs[tabName] then
                    self.charDB["_tabs"][i] = tabName
                end
            end
        end

        -- 记录当前角色的职业标识（用于头像切换时显示对应职业图标）
        local _, classTag = UnitClass("player")
        self.charDB["_class"] = classTag

        AddSessionSeparator()

        -- 标记会话正式开始，后续 AddMessage 走正常存储路径
        sessionStarted = true
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

-- 战网好友名字缓存,提前监听BN事件
local bnCacheFrame = CreateFrame("Frame")
bnCacheFrame:RegisterEvent("CHAT_MSG_BN_WHISPER")
bnCacheFrame:RegisterEvent("CHAT_MSG_BN_WHISPER_INFORM")
bnCacheFrame:SetScript("OnEvent", function(self, event, arg1, arg2, _,_,_,_,_,_,_,_,_, arg12, arg13)
    if not arg13 or arg13 <= 0 then return end

    local bninfo = C_BattleNet.GetAccountInfoByID(arg13)
    if not bninfo then return end

    -- 优先取 battleTag，去掉#后面的数字部分，只保留昵称
    --local displayName = bninfo.battleTag or bninfo.accountName or arg2 or "战网好友"
    local battleTag = bninfo.battleTag or arg2 or "战网好友"
    local displayName = battleTag:match("^(.-)#") or battleTag

    -- 缓存结果，附带时间戳用于过期判断（5秒内有效）
    BNNameCache[arg13] = { name = displayName, time = GetTime() }
end)

-- ==========================================
-- 第二部分：消息净化 & 时间戳剥离
-- ==========================================

-- 对消息文本进行净化处理：
local function SanitizeMessage(text)
    if not text then return nil end

    -- 检测 secret string，避免后续操作报错
    local isSafe = pcall(function() return text:find("") end)
    if not isSafe then
        return "[???]"
    end
    if type(issecretvalue) == "function" and issecretvalue(text) then
        return "[???]"
    end

    -- 还原战网隐藏名
    if text:find("|K.-|k") then
        local resolvedName = nil
        local now = GetTime()
        for id, info in pairs(BNNameCache) do
            if (now - info.time) < 5 then
                resolvedName = info.name
                break
            end
        end
        text = text:gsub("|K.-|k", resolvedName or "战网好友")
        text = text:gsub("|HBNplayer.-|h(.-)|h", "%1")
    end

    -- 替换被暴雪屏蔽的消息
    if text:find("censoredmessage:") then
        text = text:gsub("|Hcensoredmessage:.-|h.-|h", "[内容被和谐]")
    end

    -- 提取超链接显示文字，清理残留坏链接
    text = text:gsub("|H.-|h(.-)|h", "%1")
    text = text:gsub("|H[^|]+", "")

    -- 移除纹理/图标/atlas 标签
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|A.-|a", "")

    -- 保留颜色标签本身（此行为原样替换，实际无修改效果，保留备用）
    text = text:gsub("%|c%x%x%x%x%x%x%x%x%|r", function(s) return s end)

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

-- ==========================================
-- 第三部分：消息拦截与存储
-- ==========================================
for i = 1, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame" .. i]
    if chatFrame then
        hooksecurefunc(chatFrame, "AddMessage", function(self, text, r, g, b, id)

            -- 黑名单标签页：直接跳过，不存储
            local tabDisplayName = _G["ChatFrame" .. i].name
            if tabDisplayName and SCL_Config.IgnoredTabs[tabDisplayName] then
                return
            end

            -- 净化消息文本（移除链接标签、还原战网名等）
            text = SanitizeMessage(text)
            if not text or text == "" then return end

            -- 剥离其他插件（如时间戳插件）添加的时间戳前缀
            text = StripTimestamp(text)

            -- 拼接本插件自己的时间戳前缀（灰色）
            local tabName = "ChatFrame" .. i
            local timestamp = "|cffA0A0A0[" .. date("%H:%M:%S") .. "] |r"
            local finalText = timestamp .. text

            -- 构建消息条目
            local msgEntry = {
                t         = finalText,
                r         = r or 1,
                g         = g or 1,
                b         = b or 1,
                isSeparator = false,
                dateOnly  = date("%Y-%m-%d"),
            }

            if not sessionStarted then
                -- DB尚未初始化（PLAYER_LOGIN前）：先缓冲到 preLoginMessages
                preLoginMessages[tabName] = preLoginMessages[tabName] or {}
                table.insert(preLoginMessages[tabName], msgEntry)
            else
                -- 正常登录后：写入当前登录角色的DB（始终写入 currentCharDB，不跟随切换）
                if not frame.currentCharDB then return end
                frame.currentCharDB[tabName] = frame.currentCharDB[tabName] or {}
                local logData = frame.currentCharDB[tabName]

                table.insert(logData, msgEntry)

                -- 超过最大条数时，删除最早的一条
                if #logData > MaxMessages then
                    table.remove(logData, 1)
                end

                -- 若日志面板正在显示且当前标签页与新消息一致，则同步更新面板
                if SCL_MainFrame and SCL_MainFrame:IsShown() and SCL_MainFrame.currentTab == tabName then
                    local pageSize   = SCL_Config.PageSize or 30
                    local totalLines = #logData
                    local totalPages = math.max(1, math.ceil(totalLines / pageSize))
                    SCL_MainFrame.totalPages = totalPages

                    if SCL_MainFrame.UpdatePageLabel then
                        SCL_MainFrame.UpdatePageLabel()
                    end

                    if SCL_MainFrame.currentPage == totalPages then
                        -- 用户正在查看最新页：重新渲染，并尽量保持滚动位置
                        local sf = SCL_MainFrame.ScrollFrame
                        local eb = SCL_MainFrame.EditBox
                        local sb = SCL_MainFrame.ScrollBar

                        if sf and eb and sb then
                            local maxOffset         = math.max(0, eb:GetHeight() - sf:GetHeight())
                            local curOffset         = sf:GetVerticalScroll()
                            local nearBottomThreshold = 32
                            local isNearBottom      = (maxOffset - curOffset) <= nearBottomThreshold
                            local prevScroll        = curOffset

                            SCL_MainFrame.RenderLog(tabName)

                            -- 渲染完成后恢复滚动位置（若原本在底部则自动滚到最新）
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
                        else
                            if SCL_MainFrame.UpdatePageLabel then SCL_MainFrame.UpdatePageLabel() end
                        end
                    else
                        -- 用户正在查看历史页：只更新页码显示，不重新渲染（避免打断阅读）
                        if SCL_MainFrame.UpdatePageLabel then SCL_MainFrame.UpdatePageLabel() end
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

    -- 若面板已存在，直接显示并刷新内容
    if SCL_MainFrame then
        local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
        SCL_MainFrame._justOpened = not (frame.sessionView[currentActiveTab] and frame.sessionView[currentActiveTab].page)
        SCL_MainFrame.RenderLog(currentActiveTab)
        SCL_MainFrame:Show()
        return
    end

    -- 主框架
    local MainFrame = CreateFrame("Frame", "SCL_MainFrame", UIParent, "ButtonFrameTemplate")
    MainFrame:SetSize(850, 730)
    MainFrame:SetMovable(true)
    MainFrame:EnableMouse(true)
    MainFrame:RegisterForDrag("LeftButton")

    -- 设置左上角头像为当前角色的职业图标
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

    -- 恢复上次关闭时保存的窗口位置，否则居中显示
    if LNuiChatDB and LNuiChatDB.chatLogPosition then
        MainFrame:ClearAllPoints()
        MainFrame:SetPoint(unpack(LNuiChatDB.chatLogPosition))
    else
        MainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end

    -- ── 透明度动态控制 ───────────────────────────────────
    local alpha_Stand_BG  = 1.0  -- 静止时背景透明度
    local alpha_Move_Text = 0.7  -- 移动时文字透明度
    local alpha_Move_BG   = 0.3  -- 移动时背景透明度

    local isMoving  = false
    local isDragging = false

    -- 收集需要控制透明度的背景纹理
    local BackgroundTextures = { MainFrame.Bg, MainFrame.Inset.Bg }

    -- 设置背景材质
    for _, tex in pairs(BackgroundTextures) do
        if tex then
            tex:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background")
        end
    end

    -- 根据当前状态（移动/拖动/静止）更新透明度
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

    UpdateAlpha()

    -- 每帧检测角色是否在移动（奔跑/飞行/游泳/坠落），动态调整透明度
    frame:SetScript("OnUpdate", function(self, elapsed)
        if not MainFrame or not MainFrame:IsShown() then return end
        local currentlyMoving = (GetUnitSpeed("player") > 0) or IsFalling() or IsFlying() or IsSwimming()
        if currentlyMoving ~= isMoving then
            isMoving = currentlyMoving
            UpdateAlpha()
        end
    end)

    -- 开始拖动：设置拖动标记并更新透明度
    MainFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
        isDragging = true
        UpdateAlpha()
    end)

    -- 停止拖动：还原透明度并将窗口位置写入存档
    MainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        isDragging = false
        UpdateAlpha()
        if not LNuiChatDB.chatLogPosition then LNuiChatDB.chatLogPosition = {} end
        local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
        LNuiChatDB.chatLogPosition = { point, relativeTo and relativeTo:GetName() or "UIParent", relativePoint, xOfs, yOfs }
    end)

    -- 注册到 UISpecialFrames，使 ESC 键可以关闭此面板
    if not tContains(UISpecialFrames, "SCL_MainFrame") then
        table.insert(UISpecialFrames, "SCL_MainFrame")
    end

    -- 显示当前查看的标签页名称（由 RenderLog 动态更新）
    local titleText = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    titleText:SetPoint("TOP", MainFrame, "TOP", 0, -35)


    -- ── 角色切换器 ───────────────────────────────────────
    -- 角色切换器按钮（带圆角金边框）
    local btnSwitchChar = CreateFrame("Button", "SCL_SwitchCharBtn", MainFrame, "BackdropTemplate")
    btnSwitchChar:SetSize(160, 25)
    btnSwitchChar:SetPoint("TOPLEFT", MainFrame, "TOPLEFT", 60, -30)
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

    -- 按钮内的角色名文字
    local switchLabel = btnSwitchChar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    switchLabel:SetPoint("CENTER", 0, 0)

    -- 更新角色切换按钮的文字与颜色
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

    -- 初始显示当前登录角色
    UpdateSwitchLabel(currentCharKey)

    -- 角色列表下拉菜单框
    local charMenu = CreateFrame("Frame", "SCL_CharMenu", MainFrame, "BackdropTemplate")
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

    -- 点击角色切换器：展开/收起下拉菜单
    btnSwitchChar:SetScript("OnClick", function()
        if charMenu:IsShown() then
            charMenu:Hide()
            return
        end

        -- 收集 DB 中所有角色（排除非角色key，如配置项）
        local chars = {}
        for k in pairs(LNuiChatDB) do
            -- 角色键格式为 "名字-服务器"，包含"-"且对应值为table
            if type(LNuiChatDB[k]) == "table" and k:find("-") then
                table.insert(chars, k)
            end
        end

        -- 按 CharOrder 配置排序，未配置的角色排在末尾按字母顺序
        table.sort(chars, function(a, b)
            local order = SCL_Config.CharOrder or {}
            local ia, ib = 999, 999
            for i, v in ipairs(order) do
                if v == a then ia = i end
                if v == b then ib = i end
            end
            if ia ~= ib then return ia < ib end
            return a < b
        end)

        -- 清空旧菜单行
        for _, r in ipairs(charMenu.rows) do r:Hide() end
        charMenu.rows = {}

        -- 动态生成每个角色对应的菜单行
        local rowH = 22
        for idx, charKey in ipairs(chars) do
            local key = charKey
            local row = CreateFrame("Button", nil, charMenu, "BackdropTemplate")

            -- 鼠标悬停高亮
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

            -- 点击菜单行：切换查看角色、刷新面板、更新头像
            row:SetScript("OnClick", function()
                frame.charDB = LNuiChatDB[key]
                MainFrame._justOpened = true
                MainFrame.RenderLog(MainFrame.currentTab or "ChatFrame1")
                UpdateSwitchLabel(key)
                charMenu:Hide()

                -- 更新左上角职业头像：当前角色彩色，其他角色黑白
                local portrait = MainFrame.PortraitContainer and MainFrame.PortraitContainer.portrait
                if portrait then
                    local isCurrentChar = (key == currentCharKey)
                    local targetClass   = isCurrentChar and (select(2, UnitClass("player"))) or LNuiChatDB[key]["_class"]
                    local coords        = targetClass and CLASS_ICON_TCOORDS[targetClass]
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


    -- ── 标签页切换按钮 ───────────────────────────────────
    local function GetNextValidTab(startNum, direction)
        local tabs = frame.charDB and frame.charDB["_tabs"] or {}
        local nextNum = startNum
        for i = 1, NUM_CHAT_WINDOWS do
            nextNum = nextNum + direction
            if nextNum > NUM_CHAT_WINDOWS then nextNum = 1 end
            if nextNum < 1 then nextNum = NUM_CHAT_WINDOWS end
            
            -- 检查是否是有效标签页（在_tabs中且不是战斗记录）
            if tabs[nextNum] then
                return nextNum
            end
        end
        return startNum -- 如果没有找到，返回原值
    end

    local btnTabPrev = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnTabPrev:SetFrameLevel(MainFrame:GetFrameLevel() + 10)
    btnTabPrev:SetSize(35, 25)
    btnTabPrev:SetText("<")
    btnTabPrev:SetPoint("TOPLEFT", MainFrame, "TOPLEFT", 300, -30)

    btnTabPrev:SetScript("OnClick", function()
        local curNum = tonumber(MainFrame.currentTab:match("%d+")) or 1
        local nextNum = GetNextValidTab(curNum, -1)
        MainFrame.RenderLog("ChatFrame" .. nextNum)
    end)

    local btnTabNext = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnTabNext:SetFrameLevel(MainFrame:GetFrameLevel() + 10)
    btnTabNext:SetSize(35, 25)
    btnTabNext:SetText(">")
    btnTabNext:SetPoint("TOPRIGHT", MainFrame, "TOPRIGHT", -300, -30)

    btnTabNext:SetScript("OnClick", function()
        local curNum = tonumber(MainFrame.currentTab:match("%d+")) or 1
        local nextNum = GetNextValidTab(curNum, 1)
        MainFrame.RenderLog("ChatFrame" .. nextNum)
    end)


    -- ── 滚动区域 ─────────────────────────────────────────
    local ScrollFrame = CreateFrame("ScrollFrame", "SCL_ScrollFrame", MainFrame, "UIPanelScrollFrameTemplate")
    ScrollFrame:SetPoint("TOPLEFT",     MainFrame, "TOPLEFT",     15,  -70)
    ScrollFrame:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -35,  35)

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

    -- 滚动时记录当前位置到 sessionView，切换标签页后可恢复
    ScrollFrame:HookScript("OnVerticalScroll", function(self, offset)
        if SCL_MainFrame and SCL_MainFrame.currentTab then
            frame.sessionView[SCL_MainFrame.currentTab] = frame.sessionView[SCL_MainFrame.currentTab] or {}
            frame.sessionView[SCL_MainFrame.currentTab].scroll = offset
        end
    end)

    -- 鼠标滚轮滚动
    ScrollFrame:EnableMouseWheel(true)
    ScrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current    = self:GetVerticalScroll()
        local scrollLines = math.max(1, tonumber(SCL_Config.ScrollLines) or 5)
        local lineHeight = 16
        local step       = delta * (scrollLines * lineHeight)
        local maxScroll  = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
        local new        = math.max(0, math.min(maxScroll, current - step))
        self:SetVerticalScroll(new)
    end)

    EditBox:EnableMouseWheel(true)
    EditBox:SetScript("OnMouseWheel", function(self, delta)
        ScrollFrame:GetScript("OnMouseWheel")(ScrollFrame, delta)
    end)


    -- ── 分页按钮 ─────────────────────────────────────────
    local btnPrev = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnPrev:SetSize(80, 22)
    btnPrev:SetPoint("BOTTOMLEFT", MainFrame, "BOTTOMLEFT", 10, 4)
    btnPrev:SetText("上一页")

    local btnNext = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNext:SetSize(80, 22)
    btnNext:SetPoint("LEFT", btnPrev, "RIGHT", 6, 0)
    btnNext:SetText("下一页")

    local btnNewest = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnNewest:SetSize(100, 22)
    btnNewest:SetPoint("LEFT", btnNext, "RIGHT", 6, 0)
    btnNewest:SetText("跳转到最新")

    local pageLabel = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pageLabel:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -15, 8)

    MainFrame.UpdatePageLabel = function()
        local cur        = MainFrame.currentPage or 1
        local tot        = MainFrame.totalPages  or 1
        local totalLines = MainFrame.totalLines  or 0
        pageLabel:SetText(string.format("%d / %d 页 (共 %d 条)", cur, tot, totalLines))
    end

    -- ── 删除当前页按钮 ───────────────────────────────────
    local btnDeletePage = CreateFrame("Button", nil, MainFrame, "UIPanelButtonTemplate")
    btnDeletePage:SetSize(100, 22)
    btnDeletePage:SetPoint("BOTTOMRIGHT", MainFrame, "BOTTOMRIGHT", -180, 4)
    btnDeletePage:SetText("删除当前页")

    btnDeletePage:SetScript("OnClick", function()
        if not MainFrame.currentTab or not frame.charDB then return end
        local logs = frame.charDB[MainFrame.currentTab]
        if not logs or #logs == 0 then return end

        local pageSize    = SCL_Config.PageSize or 30
        local totalLines  = #logs
        local currentPage = MainFrame.currentPage or math.ceil(totalLines / pageSize)
        local startIdx    = (currentPage - 1) * pageSize + 1
        local endIdx      = math.min(totalLines, currentPage * pageSize)

        if startIdx > endIdx then return end

        local function ExecuteDelete()
            local tabName    = MainFrame.currentTab or "未知标签页"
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

            for i = endIdx, startIdx, -1 do table.remove(logs, i) end

            local newTotal     = #logs
            local newTotalPages = math.max(1, math.ceil(newTotal / pageSize))
            if currentPage > newTotalPages then currentPage = newTotalPages end

            MainFrame.currentPage = currentPage
            MainFrame.totalPages  = newTotalPages
            MainFrame.totalLines  = newTotal
            MainFrame.RenderLog(MainFrame.currentTab)

			local viewingChar = switchLabel:GetText() or "未知角色"
            local viewingClass = frame.charDB and frame.charDB["_class"]
            local classColor = viewingClass and RAID_CLASS_COLORS and RAID_CLASS_COLORS[viewingClass]
            local charColorHex = classColor and string.format("|cff%02x%02x%02x", classColor.r*255, classColor.g*255, classColor.b*255) or "|cffffff00"

            print(string.format(
				"%s已删除 %s%s|r 日志中 |cff00ff00%s|r 所选页的共 |cffff5555%d|r 条记录（%s ～ %s），剩余 %d 条。",
				"|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r ",charColorHex,viewingChar,displayName,(endIdx - startIdx + 1),startDateTime,endDateTime,newTotal
			))
        end

        ExecuteDelete()
    end)

    -- 分页按钮点击逻辑
    btnPrev:SetScript("OnClick", function()
        if MainFrame.currentPage and MainFrame.currentPage > 1 then
            MainFrame.currentPage = MainFrame.currentPage - 1
            frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
            MainFrame.RenderLog(MainFrame.currentTab)
        end
    end)

    btnNext:SetScript("OnClick", function()
        if MainFrame.currentPage and MainFrame.currentPage < MainFrame.totalPages then
            MainFrame.currentPage = MainFrame.currentPage + 1
            frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
            MainFrame.RenderLog(MainFrame.currentTab)
        end
    end)

    btnNewest:SetScript("OnClick", function()
        if MainFrame.totalPages then
            MainFrame.currentPage = MainFrame.totalPages
            frame.sessionView[MainFrame.currentTab].page = MainFrame.currentPage
            MainFrame.RenderLog(MainFrame.currentTab)
        end
    end)

    ScrollFrame:SetScript("OnSizeChanged", function(self, width, height)
        EditBox:SetWidth(math.max(100, width - 15))
        if MainFrame.currentTab then MainFrame.RenderLog(MainFrame.currentTab) end
    end)


    -- ── 渲染函数 ─────────────────────────────────────────
    MainFrame.RenderLog = function(tabName)
        MainFrame.currentTab = tabName

        local tabNum   = tonumber(tabName:match("%d+"))
        local tabTitle = (frame.charDB and frame.charDB["_tabs"] and frame.charDB["_tabs"][tabNum])
            or (_G[tabName] and _G[tabName].name)
            or tabName
        titleText:SetText(tabTitle)

        local logs  = frame.charDB and frame.charDB[tabName] or {}
        local lines = {}
        for i = 1, #logs do
            local msgData = logs[i]
            if msgData.isSeparator then
                table.insert(lines, msgData.t)
            else
                local rr = math.floor((msgData.r or 1) * 255)
                local gg = math.floor((msgData.g or 1) * 255)
                local bb = math.floor((msgData.b or 1) * 255)
                table.insert(lines, string.format("|cff%02x%02x%02x%s|r", rr, gg, bb, msgData.t))
            end
        end

        local pageSize   = SCL_Config.PageSize or 30
        local totalLines = #lines
        local totalPages = math.max(1, math.ceil(totalLines / pageSize))
        MainFrame.totalLines, MainFrame.totalPages = totalLines, totalPages

        local session = frame.sessionView[tabName]
        if session and session.page and session.page >= 1 and session.page <= totalPages then
            MainFrame.currentPage = session.page
        else
            MainFrame.currentPage = totalPages
        end

        local startIdx = (MainFrame.currentPage - 1) * pageSize + 1
        local endIdx   = math.min(totalLines, MainFrame.currentPage * pageSize)
        local pageLines = {}
        for i = startIdx, endIdx do table.insert(pageLines, lines[i]) end
        EditBox:SetText(table.concat(pageLines, "\n"))
		
        EditBox:SetHeight(1)
        local actualHeight = math.max(SCL_Config.EditBoxMinHeight, EditBox:GetHeight() + 60)
        EditBox:SetHeight(actualHeight)

        C_Timer.After(0.05, function()
            if ScrollFrame and scrollBar then
                local maxOffset = math.max(0, EditBox:GetHeight() - ScrollFrame:GetHeight())
                scrollBar:SetMinMaxValues(0, maxOffset)

                if MainFrame._justOpened then
                    ScrollFrame:SetVerticalScroll(maxOffset)
                    scrollBar:SetValue(maxOffset)
                    frame.sessionView[MainFrame.currentTab] = { page = MainFrame.currentPage, scroll = maxOffset }
                    MainFrame._justOpened = false
                else
                    local sessionScroll = frame.sessionView[MainFrame.currentTab] and frame.sessionView[MainFrame.currentTab].scroll or 0
                    local new = math.max(0, math.min(maxOffset, sessionScroll))
                    ScrollFrame:SetVerticalScroll(new)
                    scrollBar:SetValue(new)
                end
            end
        end)

        MainFrame.UpdatePageLabel()
    end

    MainFrame.ScrollFrame = ScrollFrame
    MainFrame.EditBox     = EditBox
    MainFrame.ScrollBar   = scrollBar

    local currentActiveTab = SELECTED_CHAT_FRAME and SELECTED_CHAT_FRAME:GetName() or "ChatFrame1"
    MainFrame._justOpened = not (frame.sessionView[currentActiveTab] and frame.sessionView[currentActiveTab].page)
    MainFrame.RenderLog(currentActiveTab)

    SCL_MainFrame = MainFrame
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

-- ========================================================================================================================
-- 第二部分：聊天输入框位置调整
-- ========================================================================================================================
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

-- ========================================================================================================================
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
-- 第五部分：聊天表情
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
-- 第八部分：表情动作，来源于：obbbbb @ NGA，https://nga.178.com/read.php?tid=46377749
-- ========================================================================================================================
_G.LNuiChatEmoteSearch = _G.LNuiChatEmoteSearch or {}

local EmoteList = {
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


