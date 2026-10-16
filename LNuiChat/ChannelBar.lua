local addonName = ...
-- 【12.1防护】复用已创建的频道条框体；读条重复执行插件代码时不再新建，
-- 避免出现第二套频道条与重复注册事件（旧框体挂 UIParent 会永久泄漏）
local ChannelBar = _G.ChannelBar
if not ChannelBar then
    ChannelBar = CreateFrame("Frame", addonName, UIParent)
    _G.ChannelBar = ChannelBar
end

-- 局部化函数
local CreateFrame, tinsert, wipe, pairs, ipairs, print, pcall, type, tostring, select, unpack, math, string = 
      CreateFrame, table.insert, table.wipe, pairs, ipairs, print, pcall, type, tostring, select, unpack, math, string
local GetChannelName, JoinPermanentChannel, LeaveChannelByName = GetChannelName, JoinPermanentChannel, LeaveChannelByName
local UnitAffectingCombat, IsInGroup = UnitAffectingCombat, IsInGroup
local C_PartyInfo, C_Timer, C_ChatInfo = C_PartyInfo, C_Timer, C_ChatInfo
local IsControlKeyDown, ReloadUI, ResetInstances = IsControlKeyDown, ReloadUI, ResetInstances
local RandomRoll, ChatFrame_OpenChat = RandomRoll, ChatFrame_OpenChat
local ChatEdit_ChooseBoxForSend, ChatEdit_SendText = ChatEdit_ChooseBoxForSend, ChatEdit_SendText
local SELECTED_DOCK_FRAME, DEFAULT_CHAT_FRAME = SELECTED_DOCK_FRAME, DEFAULT_CHAT_FRAME
local GetTime, IsInInstance = GetTime, IsInInstance
local C_ChallengeMode, C_Scenario = C_ChallengeMode, C_Scenario
local GameTooltip = GameTooltip
local str_gsub, str_find, str_upper, str_len = string.gsub, string.find, string.upper, string.len
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local LNicon = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t"
local CreateColor, C_ColorUtil_WrapTextInColor = CreateColor, C_ColorUtil and C_ColorUtil.WrapTextInColor

-- ==========================================
-- 【12.0 Taint防护】安全调用包装器
-- ==========================================
local function SafeChatFrameOpenChat(text)
    if ChatFrame_OpenChat then
        C_Timer.After(0, function()
            ChatFrame_OpenChat(text)
        end)
    end
end

local function SafeChatEditSendText(editBox, chatType)
    if ChatEdit_SendText then
        securecall(ChatEdit_SendText, editBox, chatType)
    end
end

-- 【12.1修复】与 LNuiChat.lua 同款双保险：调用时动态解析全局函数
--（本文件本就在调用期解析，不持有加载期引用），随后直接按 ChatTypeInfo
-- 同步输入框头部前缀颜色，避免 12.x 重构后的输入框上内部刷新路径失效导致
-- 频道已切换、颜色不跟随的问题。
local function SafeChatEditUpdateHeader(editBox)
    if not editBox then return end
    if ChatEdit_UpdateHeader then
        securecall(ChatEdit_UpdateHeader, editBox)
    end
    pcall(function()
        local chatType = editBox:GetAttribute("chatType")
        local info = chatType and ChatTypeInfo and ChatTypeInfo[chatType]
        if info and editBox.header then
            editBox.header:SetTextColor(info.r, info.g, info.b)
        end
    end)
end

local function SafeCopy(str)
    if type(str) ~= "string" then return str end
    if str_len(str) > 2000 then return str end
    local ok = pcall(function() str:gsub("", "") end)
    if ok then return str end
    return "[Protected]"
end

local BUTTON_SIZE = 24
local BUTTON_GAP = 1

local SKIN_STYLES = {
    BLIZZARD = {
        template = "UIMenuButtonStretchTemplate",
        backdrop = nil,
        borderColor = {0.5, 0.5, 0.5, 1},
        bgColor = {0, 0, 0, 0.8},
        hoverColor = {1, 1, 1, 0.3},
        font = "GameFontNormalSmall",
        useHighlightTexture = true,
        flat = false,
    },
    ELVUI = {
        template = nil,
        backdrop = {
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8", 
            tile = false, tileSize = 0, edgeSize = 1,
            insets = {left = 0, right = 0, top = 0, bottom = 0}
        },
        borderColor = {0.2, 0.2, 0.2, 1},
        bgColor = {0.1, 0.1, 0.1, 0.8},
        hoverColor = {0.25, 0.25, 0.25, 0.9},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = true,
    },
    TRANSPARENT = {
        template = nil,
        backdrop = {
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8", 
            tile = false, tileSize = 0, edgeSize = 1,
            insets = {left = 0, right = 0, top = 0, bottom = 0}
        },
        borderColor = {1, 1, 1, 0},
        bgColor = {0, 0, 0, 0},
        hoverColor = {1, 1, 1, 0.15},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = true,
        transparent = true,
    },
    DROPDOWN = {
        template = nil,
        backdrop = nil,
        borderColor = {0.5, 0.5, 0.5, 1},
        bgColor = {0, 0, 0, 0},
        hoverColor = {1, 1, 1, 0.3},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = false,
        dropdown = true,
    }
}

local DEFAULT_SKIN = "BLIZZARD"
local DB = nil
-- worldBlockEnabled 已迁移为 ChannelBar.worldBlockEnabled（跨读条执行存活）
-- 【12.1防护】activeButtons/buttonDragState 用“共享表”方式挂在频道条对象上：
-- 读条重复执行时新闭包复用它，旧闭包引用的也是同一张表，重建/拖拽不脱节
local activeButtons = ChannelBar.activeButtons or {}
ChannelBar.activeButtons = activeButtons
local countdownState = {isCounting = false, timerHandle = nil, trigger = nil}
local rebuildDebounce = nil   -- 防抖定时器（见 ScheduleRebuild，读写 ChannelBar.rebuildDebounce）

local ICONS = {
    ["骰"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\roll", offset = 8},
    ["世"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\shijie", offset = 8},
    ["重"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\chongzhi", offset = 4},
    ["倒"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\daojishi", offset = 6},
    ["就"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\jiuwei", offset = 8},
    ["复"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\fuzhi", offset = 6},
    ["表"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\biaoqing", offset = -1},
    ["属"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\shuxing", offset = 0},
}

local COLORFUL_COLORS = {
    ["新"]={0.4,0.8,1}, ["说"]={1,1,1}, ["喊"]={1,0.25,0.25}, ["队"]={0.67,0.67,1},
    ["团"]={1,0.5,0}, ["副"]={1,1,0}, ["会"]={0.25,1,0.25},
    ["世"]={1,0.75,0.75}, ["交"]={0.15,0.7,0}, ["就"]={0.75,0.75,0},
    ["倒"]={0.8,0.3,0}, ["骰"]={1,1,1}, ["重"]={0,0.8,1},
    ["综"]={0.5,0.5,1}, ["寻"]={1,0.3,0.75}, ["复"]={1,0.82,0}, ["表"]={1,0.82,0},
    ["属"]={0.5,0.8,1},
}
local DEFAULT_COLOR = {1, 0.82, 0}

local REPLACE_PATTERNS = {
    {pattern = '|h%[(%d+)%. 大脚世界频道%]|h', replace = '|h%[世界]|h'},
    {pattern = '|h%[(%d+)%. 新手聊天%]|h', replace = '|h%[新手]|h'},
    {pattern = '|h%[(%d+)%. 综合.-%]|h', replace = '|h%[综合]|h'},
    {pattern = '|h%[(%d+)%. 交易.-%]|h', replace = '|h%[交易]|h'},
    {pattern = '|h%[(%d+)%. 寻求组队.-%]|h', replace = '|h%[组队]|h'},
    {pattern = '|h%[(%d+)%. 本地防务.-%]|h', replace = '|h%[防务]|h'},
    {pattern = '|h%[(%d+)%. 预创建队伍%]|h', replace = '|h%[预建]|h'},
    {pattern = '|h%[(%d+)%. 公会招募%]|h', replace = '|h%[招募]|h'},
}

local function Print(msg, color)
    color = color or "19CCF9"
    print(LNicon .. "|cff" .. color .. "[老农聊天条]:|r " .. msg)
end

local function GetDB()
    if DB then return DB end
    if not _G.LNuiChatDB then
        _G.LNuiChatDB = {visible = {}, pos = nil, colorScheme = "DEFAULT", hasMoved = false, iconMode = true, layout = "horizontal"}
    end
    local db = _G.LNuiChatDB
    if not db.visible then db.visible = {} end
    if not db.colorScheme then db.colorScheme = "DEFAULT" end
    if db.hasMoved == nil then db.hasMoved = false end
    if db.iconMode == nil then db.iconMode = true end
    if db.layout == nil then db.layout = "horizontal" end
    if db.worldBlockEnabled ~= nil then ChannelBar.worldBlockEnabled = db.worldBlockEnabled end
    if db.scale == nil then db.scale = 1 end
    if db.skinStyle == nil then db.skinStyle = DEFAULT_SKIN end
    DB = db
    return db
end

local function FindChannelByKeyword(keyword)
    for i = 1, 20 do
        local id, name = GetChannelName(i)
        if id and id > 0 and name and str_find(name, keyword) then
            return id, name
        end
    end
    return nil, nil
end

-- colorScheme 已迁移为 ChannelBar.colorScheme（跨读条执行存活）
local function RefreshColorScheme()
    local db = GetDB()
    ChannelBar.colorScheme = db.global and db.global.colorScheme or db.colorScheme or "DEFAULT"
end

local function GetColorForText(text)
    if not ChannelBar.colorScheme then RefreshColorScheme() end
    if ChannelBar.colorScheme == "COLORFUL" then
        return COLORFUL_COLORS[text] or DEFAULT_COLOR
    end
    return DEFAULT_COLOR
end

local function GetLayout()
    local db = GetDB()
    return db.global and db.global.layout or db.layout or "horizontal"
end

local function GetSkinStyle()
    local db = GetDB()
    return db.global and db.global.skinStyle or db.skinStyle or DEFAULT_SKIN
end

local function IsRestrictedEnvironment()
    if IsInInstance() then return true end
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then return true end
    if C_Scenario and C_Scenario.IsInScenario and C_Scenario.IsInScenario() then return true end
    return false
end

local function IsVisible(key)
    local db = GetDB()
    if db.visible[key] == nil then
        if key == "newbie" or key == "trade" or key == "lfg" then return false end
        return true
    end
    return db.visible[key]
end

-- ==========================================
-- 现代亮黑风格
-- ==========================================
local function wowStyle2PickAtlas(btn)
    if btn._wow2Muted then return "common-dropdown-c-button-disabled" end
    -- 【12.1新增】智能默认频道：常显现代亮黑悬浮态底图
    if btn._wow2Default then return "common-dropdown-c-button-hover-1" end
    local over = btn:IsMouseOver()
    local down = btn._wow2Down
    if down and over then return "common-dropdown-c-button-pressedhover-1"
    elseif over then return "common-dropdown-c-button-hover-1"
    elseif down then return "common-dropdown-c-button-pressed-1" end
    return "common-dropdown-c-button"
end

local function wowStyle2Refresh(btn)
    if not btn.wow2bg then return end
    btn.wow2bg:SetAtlas(wowStyle2PickAtlas(btn), false)
    if btn.wow2arrow then
        local show = not btn._wow2Muted and btn:IsMouseOver()
        btn.wow2arrow:SetShown(show)
        btn.wow2arrow:SetDesaturated(btn._wow2Muted)
    end
end

function ChannelBar:UpdateWorldButtonVisual(btn)
    if not btn or btn.cfgKey ~= "world" then return end
    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isElvUI = skinKey == "ELVUI"
    local isTransparent = skinKey == "TRANSPARENT"
    local isDropdown = skinKey == "DROPDOWN"
    local fs = btn:GetFontString()
    if fs then
        if ChannelBar.worldBlockEnabled then
            fs:SetTextColor(1, 0.2, 0.2)
        else
            local color = GetColorForText(btn.cfgText)
            fs:SetTextColor(unpack(color))
        end
    end
    if btn.iconTexture then btn.iconTexture:SetDesaturated(ChannelBar.worldBlockEnabled) end
    if (isElvUI or isTransparent) and btn.SetBackdropColor then
        if ChannelBar.worldBlockEnabled then
            if isTransparent then btn:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            else btn:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        else
            btn:SetBackdropColor(unpack(skin.bgColor))
        end
    end
    if isDropdown then
        btn._wow2Muted = ChannelBar.worldBlockEnabled
        wowStyle2Refresh(btn)
        if btn.fs then btn.fs:SetAlpha(ChannelBar.worldBlockEnabled and 0.45 or 1) end
    end
end

local function ToggleWorldBlock(btn)
    ChannelBar.worldBlockEnabled = not ChannelBar.worldBlockEnabled
    local db = GetDB()
    db.worldBlockEnabled = ChannelBar.worldBlockEnabled
    if btn then
        ChannelBar:UpdateWorldButtonVisual(btn)
    else
        for _, button in ipairs(activeButtons) do
            if button and button.cfgKey == "world" then
                ChannelBar:UpdateWorldButtonVisual(button)
                break
            end
        end
    end
    local statusText = ChannelBar.worldBlockEnabled and "|cffff0000【已屏蔽】|r" or "|cff00ff00【未屏蔽】|r"
    local actionText = ChannelBar.worldBlockEnabled and "不再接收大脚世界频道消息！" or "恢复接收大脚世界频道消息！"
    print(LNicon .. "|cff19CCF9[老农聊天条]:|r 大脚世界频道 " .. statusText .. " - " .. actionText)
end

-- 所有按钮配置
local ALL_BUTTONS = {
    {key="newbie", text="新", isNewbie=true, tooltip="左键：新手频道发言\n右键：加入/离开新手频道"},
    {key="say", text="说", cmd="/s ", chatType="SAY"},
    {key="yell", text="喊", cmd="/y ", chatType="YELL"},
    {key="party", text="队", cmd="/p ", chatType="PARTY"},
    {key="raid", text="团", cmd="/ra ", chatType="RAID"},
    {key="instance", text="副", cmd="/i ", chatType="INSTANCE_CHAT"},
    {key="guild", text="会", cmd="/g ", chatType="GUILD"},
    {key="general", text="综", isGeneral=true, tooltip="左键：综合频道发言"},
    {key="lfg", text="寻", isLFG=true, tooltip="左键：寻求组队发言\n右键：加入/离开频道"},
    {key="trade", text="交", isTrade=true, tooltip="左键：交易频道发言\n右键：加入/离开频道"},
    {key="world", text="世", isWorld=true, tooltip="左键单击：频道发言\nShift+左键：屏蔽/恢复\n右键：加入/离开"},
    {key="ready", text="就", func=function()
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoReadyCheck then C_PartyInfo.DoReadyCheck()
            elseif DoReadyCheck then DoReadyCheck() end
        end)
        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 就位确认失败") end
    end, rightFunc=function() 
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(10, "Right") end
        end)
        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败") end
    end, tooltip="左键：就位确认\n右键双击：离开队伍"},
    {key="countdown", text="倒", func=function() 
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(5, "Left") end
        end)
        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败") end
    end, rightFunc=function() 
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(10, "Right") end
        end)
        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败") end
    end, tooltip="左键：5秒倒计时\n右键：10秒倒计时"},
    {key="roll", text="骰", func=function() RandomRoll(1,100) end, rightFunc=function() if GroupLootHistoryFrame then GroupLootHistoryFrame:Show() end end, tooltip="左键：Roll点\n右键：掷骰记录"},
    {key="copy", text="复", func=function() 
        if BDCL_MainFrame and BDCL_MainFrame:IsShown() then BDCL_MainFrame:Hide()
        else if ChatCopy then ChatCopy:CopyFromFrame() end end
    end, rightFunc=function()
        if _G.LNuiChat_ToggleMemo then _G.LNuiChat_ToggleMemo()
        else print(LNicon .. "|cff19CCF9[老农聊天条]:|r 备忘笔记模块未加载！") end
    end, tooltip="左键：历史聊天\n右键：备忘笔记"},
    {key="emote", text="表", func=function() if LNuiChatEmote then LNuiChatEmote.Toggle() end end, rightFunc=function() if _G.LNuiChatEmoteSearch then _G.LNuiChatEmoteSearch.Toggle() end end, tooltip="左键：表情图标\n右键：表情动作"},
    {key="stats", text="属", isStats=true, func=function()
        if _G.LNuiChat_StatsReport then _G.LNuiChat_StatsReport.InsertToCurrentChat() end
    end, rightFunc=function()
        if _G.LNuiChat_StatsReport then _G.LNuiChat_StatsReport.Report("PARTY") end
    end, tooltip="左键：属性通报到当前频道\n右键：属性通报到小队\nShift+左键：通报到团队\nShift+右键：通报到公会\nAlt+左键：密语当前目标\n中键：通报到大脚世界频道"},
    {key="reload", text="重", func=function() ReloadUI() end, rightFunc=function() 
        if not IsInInstance() then ResetInstances() 
        else print(LNicon .. "|cff19CCF9[老农聊天条]:|r 副本中无法重置副本！") end
    end, tooltip="左键双击：重载\n右键：重置副本"},
}

-- ==========================================
-- 按钮顺序管理 & 拖拽排序
-- ==========================================
local function GetCfgByKey(key)
    for _, cfg in ipairs(ALL_BUTTONS) do
        if cfg.key == key then return cfg end
    end
end

-- 取得（或初始化）按钮顺序表；自动补齐新按钮、剔除废弃键
local function GetButtonOrder()
    local db = GetDB()
    if not db.buttonOrder then
        db.buttonOrder = {}
        for i, cfg in ipairs(ALL_BUTTONS) do
            db.buttonOrder[i] = cfg.key
        end
        return db.buttonOrder
    end
    local known = {}
    for _, k in ipairs(db.buttonOrder) do known[k] = true end
    for _, cfg in ipairs(ALL_BUTTONS) do
        if not known[cfg.key] then
            db.buttonOrder[#db.buttonOrder + 1] = cfg.key
        end
    end
    for i = #db.buttonOrder, 1, -1 do
        if not GetCfgByKey(db.buttonOrder[i]) then
            table.remove(db.buttonOrder, i)
        end
    end
    return db.buttonOrder
end

-- 按当前 activeButtons 的可见顺序，写回 db.buttonOrder
-- （隐藏按钮保留在旧位置，可见按钮按拖拽后的新顺序填充）
local function SaveButtonOrder()
    local db = GetDB()
    local visibleOrder = {}
    for _, btn in ipairs(activeButtons) do
        visibleOrder[#visibleOrder + 1] = btn.cfgKey
    end
    local newOrder = {}
    local vi = 1
    local oldOrder = db.buttonOrder or {}
    for _, key in ipairs(oldOrder) do
        if IsVisible(key) then
            if vi <= #visibleOrder then
                newOrder[#newOrder + 1] = visibleOrder[vi]
                vi = vi + 1
            end
        else
            newOrder[#newOrder + 1] = key
        end
    end
    for i = vi, #visibleOrder do
        newOrder[#newOrder + 1] = visibleOrder[i]
    end
    db.buttonOrder = newOrder
end

-- 仅重排 activeButtons 中按钮的位置（不重建）
local function RelayoutButtons()
    local layout = GetLayout()
    for i, btn in ipairs(activeButtons) do
        btn:ClearAllPoints()
        if i == 1 then
            if layout == "vertical" then
                btn:SetPoint("TOP", ChannelBar, "TOP", 0, 0)
            else
                btn:SetPoint("LEFT", ChannelBar, "LEFT", 0, 0)
            end
        else
            local prev = activeButtons[i - 1]
            if layout == "vertical" then
                btn:SetPoint("TOP", prev, "BOTTOM", 0, -BUTTON_GAP)
            else
                btn:SetPoint("LEFT", prev, "RIGHT", BUTTON_GAP, 0)
            end
        end
    end
end

-- 拖拽状态（【12.1防护】共享表，跨读条重复执行存活）
local buttonDragState = ChannelBar.buttonDragState or {
    active = false,    -- Ctrl + 右键按下
    dragging = false,  -- 已越过阈值进入拖拽
    btn = nil,
    startX = 0,
    startY = 0,
}
ChannelBar.buttonDragState = buttonDragState

-- 只在 Ctrl + 右键拖拽排序期间显示并运行，避免空闲时每帧执行检测。
local buttonDragFrame

-- 结束拖拽（finish=true 时保存顺序）
local function StopButtonDrag(finish)
    local st = buttonDragState
    if not st.active then return end
    local wasDragging = st.dragging
    local btn = st.btn
    st.active = false
    st.dragging = false
    st.btn = nil
    if buttonDragFrame then buttonDragFrame:Hide() end
    if btn then
        btn._isDragging = false
        btn:SetAlpha(1)
        -- 恢复边框颜色
        local skinKey = GetSkinStyle()
        local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
        if btn.SetBackdropBorderColor and skin.borderColor then
            btn:SetBackdropBorderColor(unpack(skin.borderColor))
        end
        if wasDragging then
            if finish then SaveButtonOrder() end
            -- 抑制本次 OnClick（同一帧内 OnMouseUp → OnClick）
            btn._justDragged = true
            C_Timer.After(0, function() btn._justDragged = false end)
        end
    end
end

-- 共用一个 OnUpdate 帧检测拖拽（右键按住）
-- 【12.1防护】拖拽帧存于频道条对象上，读条重复执行时复用
buttonDragFrame = ChannelBar.lnuiDragFrame
if not buttonDragFrame then
    buttonDragFrame = CreateFrame("Frame", nil, ChannelBar)
    ChannelBar.lnuiDragFrame = buttonDragFrame
    buttonDragFrame:SetSize(1, 1)
    buttonDragFrame:SetPoint("TOPLEFT", ChannelBar, "TOPLEFT", 0, 0)
    buttonDragFrame:Hide()
    buttonDragFrame:SetScript("OnUpdate", function()
    local st = buttonDragState
    if not st.active or not st.btn then return end

    -- 防御：右键已松开但没有触发 OnMouseUp（鼠标拖出按钮）
    if not IsMouseButtonDown("RightButton") then
        StopButtonDrag(true)
        return
    end

    -- 防御：拖拽途中松开 Ctrl，则视为取消拖拽（恢复原样，不保存）
    if not IsControlKeyDown() then
        StopButtonDrag(false)
        return
    end

    local scale = UIParent:GetEffectiveScale()
    local x, y = GetCursorPosition()
    x, y = x / scale, y / scale

    if not st.dragging then
        local dx = (x - st.startX) * scale
        local dy = (y - st.startY) * scale
        if dx * dx + dy * dy > 64 then   -- 8px 阈值
            st.dragging = true
            st.btn._isDragging = true
            st.btn:SetAlpha(0.4)
            if st.btn.SetBackdropBorderColor then
                st.btn:SetBackdropBorderColor(1, 0.82, 0, 1)
            end
        end
    end

    if st.dragging then
        -- 找鼠标下的目标按钮
        local target
        for _, b in ipairs(activeButtons) do
            if b ~= st.btn and b:IsShown() then
                local l, bo = b:GetLeft(), b:GetBottom()
                if l and bo then
                    local r = l + b:GetWidth()
                    local t = bo + b:GetHeight()
                    if x >= l and x <= r and y >= bo and y <= t then
                        target = b
                        break
                    end
                end
            end
        end
        if target then
            local ia, ib
            for i, b in ipairs(activeButtons) do
                if b == st.btn then ia = i end
                if b == target then ib = i end
            end
            if ia and ib and ia ~= ib then
                activeButtons[ia], activeButtons[ib] = activeButtons[ib], activeButtons[ia]
                RelayoutButtons()
            end
        end
    end
    end)
end

function ChannelBar:SetButtonVisible(key, show)
    local db = GetDB()
    db.visible[key] = show
    self:ScheduleRebuild()
end

function ChannelBar:GetAllButtonConfigs() return ALL_BUTTONS end
function ChannelBar:GetButtonVisibility() return GetDB().visible end

function ChannelBar:UpdateColors()
    RefreshColorScheme()
    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgText then
            if btn.cfgKey == "world" then
                self:UpdateWorldButtonVisual(btn)
            else
                local color = GetColorForText(btn.cfgText)
                local fs = btn:GetFontString()
                if fs then fs:SetTextColor(unpack(color)) end
            end
        end
    end
    local schemeName = ChannelBar.colorScheme == "COLORFUL" and "彩色" or "默认金色"
    Print("已切换到" .. schemeName .. "方案！")
end

function ChannelBar:SetIconMode(enabled)
    local db = GetDB()
    db.iconMode = enabled
    self:ScheduleRebuild()
end

function ChannelBar:GetIconMode()
    local db = GetDB()
    return db.iconMode ~= false
end

function ChannelBar:SetLayout(layout)
    local db = GetDB()
    db.layout = layout
    self:ScheduleRebuild()
    Print("已切换到" .. (layout == "vertical" and "竖向" or "横向") .. "排列！")
end

function ChannelBar:GetLayout() return GetLayout() end

function ChannelBar:SetBarScale(scale)
    local db = GetDB()
    db.scale = scale
    self:SetScale(scale)
end

function ChannelBar:GetBarScale()
    local db = GetDB()
    return db.scale or 1
end

function ChannelBar:SetSkinStyle(style)
    local db = GetDB()
    db.skinStyle = style or DEFAULT_SKIN
    self:ScheduleRebuild()
    local styleName = style == "ELVUI" and "ELVUI扁平" or (style == "TRANSPARENT" and "透明风格" or (style == "DROPDOWN" and "现代亮黑" or "暴雪经典"))
    Print("已切换到" .. styleName .. "皮肤风格！")
end

function ChannelBar:GetSkinStyle() return GetSkinStyle() end

-- 防抖重建：多次连续调用只重建一次
-- 【12.1防护】防抖计时器存于频道条对象，读条重复执行时新旧代码共享同一把锁
function ChannelBar:ScheduleRebuild()
    if ChannelBar.rebuildDebounce then ChannelBar.rebuildDebounce:Cancel() end
    ChannelBar.rebuildDebounce = C_Timer.NewTimer(0.1, function()
        ChannelBar.rebuildDebounce = nil
        self:Rebuild()
    end)
end

function HandleCountdown(seconds, trigger)
    if not C_PartyInfo or not C_PartyInfo.DoCountdown then return end
    local cd = countdownState
    if cd.isCounting and cd.trigger == trigger then
        if cd.timerHandle then cd.timerHandle:Cancel() end
        C_PartyInfo.DoCountdown(0)
        cd.isCounting = false; cd.timerHandle = nil; cd.trigger = nil
        Print("倒计时已取消！")
    else
        if cd.isCounting then
            if cd.timerHandle then cd.timerHandle:Cancel() end
            C_PartyInfo.DoCountdown(0)
        end
        cd.isCounting = true; cd.trigger = trigger
        C_PartyInfo.DoCountdown(seconds)
        cd.timerHandle = C_Timer.NewTimer(seconds, function()
            cd.isCounting = false; cd.timerHandle = nil; cd.trigger = nil
        end)
    end
end

-- ==========================================
-- 切换频道保留输入文字 【12.0修复：安全调用包装】
-- ==========================================
local function SafeSetChatType(editBox, chatType, channelTarget)
    local success = pcall(function()
        if chatType == "CHANNEL" and channelTarget then
            editBox:SetAttribute("chatType", "CHANNEL")
            editBox:SetAttribute("channelTarget", channelTarget)
        else
            editBox:SetAttribute("chatType", chatType)
        end
        SafeChatEditUpdateHeader(editBox)
    end)
    return success
end

local function EnsureEditBoxFocus(editBox)
    if not editBox then return end
    pcall(function()
        if not editBox:IsVisible() then editBox:Show() end
        editBox:SetFocus()
        SafeChatEditActivateChat(editBox)
    end)
end

local function StripCmdPrefix(text)
    if text:sub(1, 1) == "/" then
        local firstSpace = text:find(" ", 1)
        if firstSpace then return text:sub(firstSpace + 1) end
        return ""
    end
    return text
end

local cachedEditBox = nil
local function GetCachedEditBox()
    local eb = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    if not eb and DEFAULT_CHAT_FRAME then eb = DEFAULT_CHAT_FRAME.editBox end
    cachedEditBox = eb
    return eb
end

-- 【12.0修复】使用延迟执行避免在事件处理中直接打开聊天框
local function OpenChatPreserveText(cmd, chatType, channelTarget)
    local inCombat = UnitAffectingCombat("player")
    local editBox = GetCachedEditBox()
    local savedText = ""
    if editBox and editBox:IsVisible() then savedText = editBox:GetText() or "" end

    if inCombat and editBox and editBox:IsVisible() then
        local messageBody = StripCmdPrefix(savedText)
        local success = SafeSetChatType(editBox, chatType or "SAY", channelTarget)
        if success then
            if messageBody ~= "" then
                pcall(function()
                    editBox:SetText(messageBody)
                    editBox:SetCursorPosition(#messageBody)
                end)
            else
                pcall(function() editBox:SetText("") end)
            end
            EnsureEditBoxFocus(editBox)
            return
        end
    end

    -- 延迟打开聊天框，避免在当前事件处理中污染调用栈
    C_Timer.After(0, function()
        ChatFrame_OpenChat(cmd)
        if savedText ~= "" then
            C_Timer.After(0, function()
                local newEditBox = GetCachedEditBox()
                if newEditBox then
                    local newPrefix = newEditBox:GetText() or ""
                    local messageBody = StripCmdPrefix(savedText)
                    if messageBody ~= "" then
                        newEditBox:SetText(newPrefix .. messageBody)
                        newEditBox:SetCursorPosition(#(newPrefix .. messageBody))
                    end
                    EnsureEditBoxFocus(newEditBox)
                end
            end)
        else
            C_Timer.After(0, function()
                local newEditBox = GetCachedEditBox()
                if newEditBox then EnsureEditBoxFocus(newEditBox) end
            end)
        end
    end)
end

-- ==========================================
-- 按钮脚本函数（全局函数，减少闭包）
-- ==========================================
local function BtnOnEnter_Dropdown(self)
    local cfg = self.cfg
    if cfg and cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
        GameTooltip:Show()
    end
    wowStyle2Refresh(self)
end

local function BtnOnLeave_Dropdown(self)
    GameTooltip:Hide()
    self._wow2Down = false
    wowStyle2Refresh(self)
end

local function BtnOnEnter_Flat(self, cfg, skin, isTransparent)
    if self.SetBackdropBorderColor then
        if isTransparent then self:SetBackdropBorderColor(1, 1, 1, 0.5)
        else self:SetBackdropBorderColor(0.8, 0.6, 0.1, 1) end
    end
    if cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
        GameTooltip:Show()
    end
end

local function BtnOnLeave_Flat(self, skin, isTransparent)
    if self.SetBackdropBorderColor then
        self:SetBackdropBorderColor(unpack(skin.borderColor))
        if ChannelBar.worldBlockEnabled and self.cfgKey == "world" then
            if isTransparent then self:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            else self:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        end
    end
    GameTooltip:Hide()
end

local function BtnOnEnter_Blizzard(self, cfg)
    if cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
        GameTooltip:Show()
    end
end

local function BtnOnLeave_Blizzard() GameTooltip:Hide() end

local function WorldBtnOnEnter(self, skin, isElvUI, isTransparent, isDropdown)
    GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
    local status = ChannelBar.worldBlockEnabled and "|cffff0000【已屏蔽】|r" or "|cff00ff00【未屏蔽】|r"
    GameTooltip:SetText("左键单击：世界频道发言\nShift+左键：切换屏蔽/接收\n右键单击：加入/离开频道\n\n当前状态：" .. status .. "\n注意：屏蔽时消息不会保留", 1,1,1,1,true)
    if isElvUI or isTransparent then
        if self.SetBackdropBorderColor then self:SetBackdropBorderColor(0.8, 0.6, 0.1, 1) end
    end
    if isDropdown then wowStyle2Refresh(self) end
    GameTooltip:Show()
end

local function WorldBtnOnLeave(self, skin, isElvUI, isTransparent, isDropdown)
    GameTooltip:Hide()
    if self.SetBackdropBorderColor then
        self:SetBackdropBorderColor(unpack(skin.borderColor))
        if ChannelBar.worldBlockEnabled then
            if isTransparent then self:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            elseif isElvUI then self:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        end
    end
    if isDropdown then
        self._wow2Down = false
        wowStyle2Refresh(self)
    end
end

-- 按钮点击处理
-- ==========================================
-- 大秘境环境检测
-- ==========================================
local function IsInMythicPlus()
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true
    end
    return false
end

local function HandleWorldButtonClick(btn, button, cfg)
    if button == "LeftButton" then
        if IsShiftKeyDown() then
            ToggleWorldBlock(btn)
        else
            local id = GetChannelName("大脚世界频道")
            if id and id > 0 then
                -- 【12.1新增】点击频道按钮即记录默认频道
                if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
                OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
            else Print("未加入大脚世界频道，右键点击加入！") end
        end
    elseif button == "RightButton" then
        -- 【大秘境限制】右键禁止加入/离开频道
        if IsInMythicPlus() then
            Print("史诗钥匙地下城中无法加入/离开频道！")
            return
        end

        local id, name = GetChannelName("大脚世界频道")
        local editBox = ChatEdit_ChooseBoxForSend()
        if not editBox then
            Print("无法获取聊天输入框！")
            return
        end

        if not name then
            -- 【修复】使用 /join 命令加入频道，立即生效且自动关联聊天窗口
            editBox:SetText("/join 大脚世界频道")
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已加入大脚世界频道！")
        else
            -- 【修复】使用 /leave 命令离开频道，立即生效
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave 大脚世界频道")
            end
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已离开大脚世界频道！")
        end
    end
end

local function HandleNewbieButtonClick(button, cfg)
    -- 【大秘境限制】右键禁止加入/离开频道
    if button == "RightButton" and IsInMythicPlus() then
        Print("史诗钥匙地下城中无法加入/离开频道！")
        return
    end

    local id, name = FindChannelByKeyword("新手聊天")
    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()
        if not editBox then
            Print("无法获取聊天输入框！")
            return
        end

        if not id then 
            -- 【修复】使用 /join 命令加入频道，立即生效
            editBox:SetText("/join 新手聊天")
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已加入新手聊天频道！")
        else 
            -- 【修复】使用 /leave 命令离开频道，立即生效
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave 新手聊天")
            end
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已离开新手聊天频道！")
        end
    else
        if id and id > 0 then
            -- 【12.1新增】点击频道按钮即记录默认频道
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print("未加入新手聊天频道，右键点击加入！") end
    end
end

local function HandleTradeButtonClick(button)
    -- 【大秘境限制】右键禁止加入/离开频道
    if button == "RightButton" and IsInMythicPlus() then
        Print("史诗钥匙地下城中无法加入/离开频道！")
        return
    end

    local id, name = FindChannelByKeyword("交易")
    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()
        if not editBox then
            Print("无法获取聊天输入框！")
            return
        end

        if not id then 
            -- 【修复】使用 /join 命令加入频道，立即生效
            editBox:SetText("/join 交易")
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已加入交易频道！")
        else 
            -- 【修复】使用 /leave 命令离开频道，立即生效
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave 交易")
            end
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已离开交易频道！")
        end
    else
        if id and id > 0 then
            -- 【12.1新增】点击频道按钮即记录默认频道
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print("未加入交易频道，右键点击加入！") end
    end
end

local function HandleLFGButtonClick(button)
    -- 【大秘境限制】右键禁止加入/离开频道
    if button == "RightButton" and IsInMythicPlus() then
        Print("史诗钥匙地下城中无法加入/离开频道！")
        return
    end

    local id, name = FindChannelByKeyword("寻求组队")
    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()
        if not editBox then
            Print("无法获取聊天输入框！")
            return
        end

        if not id then 
            -- 【修复】使用 /join 命令加入频道，立即生效
            editBox:SetText("/join 寻求组队")
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已加入寻求组队频道！")
        else 
            -- 【修复】使用 /leave 命令离开频道，立即生效
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave 寻求组队")
            end
            securecall(ChatEdit_SendText, editBox, 1)
            Print("已离开寻求组队频道！")
        end
    else
        if id and id > 0 then
            -- 【12.1新增】点击频道按钮即记录默认频道
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print("未加入寻求组队频道，右键点击加入！") end
    end
end

-- ==========================================
-- 【修复】补充缺失的 HandleGeneralButtonClick 函数
-- ==========================================
local function HandleGeneralButtonClick(button)
    local id, name = FindChannelByKeyword("综合")
    if id and id > 0 then
        -- 【12.1新增】点击频道按钮即记录默认频道
        if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
        OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
    else
        Print("未加入综合频道！")
    end
end

local function HandleCountdownButtonClick(button)
    local seconds = button == "RightButton" and 10 or 5
    local trigger = button == "RightButton" and "Right" or "Left"
    local ok = pcall(function()
        if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(seconds, trigger) end
    end)
    if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败") end
end

local function HandleReadyButtonClick(btn, button)
    if button == "RightButton" then
        local now = GetTime()
        if now - btn.lastRightClickTime <= 0.3 then
            btn.lastRightClickTime = 0
            if btn.rightClickTimer then btn.rightClickTimer:Cancel(); btn.rightClickTimer = nil end
            local ok = pcall(function()
                if IsInGroup() then 
                    if C_PartyInfo and C_PartyInfo.LeaveParty then C_PartyInfo.LeaveParty()
                    elseif LeaveParty then LeaveParty() end
                else print(LNicon .. "|cff19CCF9[老农聊天条]:|r 不在队伍中！") end
            end)
            if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 离开队伍失败") end
        else
            btn.lastRightClickTime = now
            if btn.rightClickTimer then btn.rightClickTimer:Cancel() end
            btn.rightClickTimer = C_Timer.NewTimer(0.3, function()
                btn.lastRightClickTime = 0; btn.rightClickTimer = nil
            end)
        end
    elseif button == "LeftButton" then
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoReadyCheck then C_PartyInfo.DoReadyCheck()
            elseif DoReadyCheck then DoReadyCheck() end
        end)
        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r 就位确认失败") end
    end
end

local function HandleStatsButtonClick(button)
    local report = _G.LNuiChat_StatsReport
    if not report then return end
    if button == "RightButton" then
        if IsShiftKeyDown() then report.Report("GUILD")
        else report.Report("PARTY") end
    elseif button == "MiddleButton" then
        report.Report("CHANNEL")
    elseif button == "LeftButton" then
        if IsShiftKeyDown() then report.Report("RAID")
        elseif IsAltKeyDown() then report.Report("WHISPER")
        else report.InsertToCurrentChat() end
    end
end

-- 创建单个按钮
local function CreateButton(cfg, prevBtn)
    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isTransparent = skin.transparent or false
    local isDropdown = skin.dropdown or false
    local isElvUI = skinKey == "ELVUI"

    local btn
    if skin.template then
        btn = CreateFrame("Button", "LNBtn_"..cfg.key, ChannelBar, skin.template)
    else
        btn = CreateFrame("Button", "LNBtn_"..cfg.key, ChannelBar, "BackdropTemplate")
        if btn.SetBackdrop and skin.backdrop then
            btn:SetBackdrop(skin.backdrop)
            btn:SetBackdropColor(unpack(skin.bgColor))
            btn:SetBackdropBorderColor(unpack(skin.borderColor))
        end
    end

    btn:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    btn.cfgKey = cfg.key
    btn.cfgText = cfg.text
    btn.cfg = cfg

    local iconData = ICONS[cfg.text]
    local db = GetDB()
    local useIconMode = db.iconMode ~= false

    if iconData and useIconMode then
        btn:SetText("")
        local icon = btn:CreateTexture(nil, "OVERLAY")
        icon:SetTexture(iconData.path)
        local size = BUTTON_SIZE - iconData.offset
        icon:SetSize(size, size)
        icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
        btn.iconTexture = icon
        btn.isIconMode = true
    else
        btn:SetText(cfg.text)
        btn:SetNormalFontObject(skin.font)
        btn:SetHighlightFontObject(skin.font)
        local color = GetColorForText(cfg.text)
        local fs = btn:GetFontString()
        if fs then fs:SetTextColor(unpack(color)) end
        btn.isIconMode = false
    end

    local layout = GetLayout()
    if prevBtn then
        if layout == "vertical" then btn:SetPoint("TOP", prevBtn, "BOTTOM", 0, -BUTTON_GAP)
        else btn:SetPoint("LEFT", prevBtn, "RIGHT", BUTTON_GAP, 0) end
    else
        if layout == "vertical" then btn:SetPoint("TOP", ChannelBar, "TOP", 0, 0)
        else btn:SetPoint("LEFT", ChannelBar, "LEFT", 0, 0) end
    end

    -- 现代亮黑风格初始化
    if isDropdown then
        if not btn.wow2bg then
            btn.wow2bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.wow2bg:SetPoint("TOPLEFT", btn, "TOPLEFT", -6, 6)
            btn.wow2bg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 6, -6)
            btn.wow2arrow = btn:CreateTexture(nil, "OVERLAY")
            btn.wow2arrow:SetAtlas("common-dropdown-c-button-hover-arrow", true)
            btn.wow2arrow:SetPoint("BOTTOM", btn, "BOTTOM", 0, -8)
            btn.wow2arrow:SetSize(12, 8)
            btn.wow2arrow:SetTexCoord(1, 0, 1, 0)
            btn.wow2arrow:Hide()
        end
        btn._wow2Muted = false
        btn._wow2Down = false
        local fs2 = btn:GetFontString()
        if fs2 then fs2:ClearAllPoints(); fs2:SetPoint("CENTER", btn, "CENTER", 0, 0) end
        wowStyle2Refresh(btn)

        btn:SetScript("OnHide", function(self)
            self._wow2Down = false
            if self.wow2arrow then self.wow2arrow:Hide() end
            wowStyle2Refresh(self)
        end)
    end

    -- 悬停效果处理
    if isDropdown then
        if not cfg.isWorld then
            btn:SetScript("OnEnter", BtnOnEnter_Dropdown)
            btn:SetScript("OnLeave", BtnOnLeave_Dropdown)
            btn:HookScript("OnMouseDown", function(self, button)
                if button == "LeftButton" then self._wow2Down = true; wowStyle2Refresh(self) end
            end)
            btn:HookScript("OnMouseUp", function(self, button)
                if button == "LeftButton" then self._wow2Down = false; wowStyle2Refresh(self) end
            end)
        end
    elseif skin.flat and not skin.useHighlightTexture then
        btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
        local hl = btn:GetHighlightTexture()
        if hl then hl:SetVertexColor(unpack(skin.hoverColor)) end
        if not cfg.isWorld then
            btn:SetScript("OnEnter", function(self) BtnOnEnter_Flat(self, cfg, skin, isTransparent) end)
            btn:SetScript("OnLeave", function(self) BtnOnLeave_Flat(self, skin, isTransparent) end)
        end
    else
        if skin.useHighlightTexture then
            btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8", "ADD")
            local hl = btn:GetHighlightTexture()
            if hl then
                hl:ClearAllPoints()
                hl:SetSize(BUTTON_SIZE - 6, BUTTON_SIZE - 6)
                hl:SetPoint("CENTER", btn, "CENTER", 0, 0)
                hl:SetBlendMode("ADD")
                hl:SetVertexColor(0.2, 0.5, 1, 0.7)
            end
        end
        if cfg.tooltip then
            btn:SetScript("OnEnter", function(self) BtnOnEnter_Blizzard(self, cfg) end)
            btn:SetScript("OnLeave", BtnOnLeave_Blizzard)
        end
    end

    -- 世界频道按钮特殊脚本
    if cfg.isWorld then
        btn:SetScript("OnEnter", function(self) WorldBtnOnEnter(self, skin, isElvUI, isTransparent, isDropdown) end)
        btn:SetScript("OnLeave", function(self) WorldBtnOnLeave(self, skin, isElvUI, isTransparent, isDropdown) end)
    end

    -- 点击处理
    if cfg.key == "stats" then btn:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
    else btn:RegisterForClicks("LeftButtonUp", "RightButtonUp") end

    if cfg.text == "重" then btn.lastClickTime = 0; btn.clickTimer = nil end
    if cfg.key == "ready" then btn.lastRightClickTime = 0; btn.rightClickTimer = nil end

    btn:SetScript("OnClick", function(self, button)
        if self._justDragged then return end        -- 拖拽后抑制本次点击
        if IsControlKeyDown() then return end       -- Ctrl 组合键不触发按钮功能
        if cfg.text == "重" and button == "LeftButton" then
            local now = GetTime()
            if now - self.lastClickTime <= 0.3 then self.lastClickTime = 0; ReloadUI()
            else self.lastClickTime = now end
            return
        end
        if cfg.isWorld then HandleWorldButtonClick(self, button, cfg); return end
        if cfg.isNewbie then HandleNewbieButtonClick(button, cfg); return end
        if cfg.isGeneral then HandleGeneralButtonClick(button); return end
        if cfg.isTrade then HandleTradeButtonClick(button); return end
        if cfg.isLFG then HandleLFGButtonClick(button); return end
        if cfg.text == "倒" then HandleCountdownButtonClick(button); return end
        if cfg.key == "ready" then HandleReadyButtonClick(self, button); return end
        if cfg.key == "stats" then HandleStatsButtonClick(button); return end
        if button == "RightButton" and cfg.rightFunc then cfg.rightFunc()
        elseif cfg.func then cfg.func()
        elseif cfg.cmd and cfg.chatType then
            -- 【12.1新增】点击频道按钮即记录默认频道
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType(cfg.chatType, nil, nil) end
            OpenChatPreserveText(cfg.cmd, cfg.chatType)
        elseif cfg.cmd then OpenChatPreserveText(cfg.cmd, "SAY") end
    end)

    -- 拖动 / 拖拽排序
    --   Ctrl + 左键  → 拖动整条
    --   Ctrl + 右键  → 进入按钮拖拽排序
    btn:SetScript("OnMouseDown", function(self, btn2)
        -- Ctrl + 左键：拖动整条
        if btn2 == "LeftButton" and IsControlKeyDown() then
            ChannelBar:StartMoving()
            ChannelBar.isDrag = true
            return
        end

        -- Ctrl + 右键：进入按钮拖拽排序状态
        if btn2 == "RightButton" and IsControlKeyDown() then
            local scale = UIParent:GetEffectiveScale()
            local cx, cy = GetCursorPosition()
            buttonDragState.active   = true
            buttonDragState.dragging = false
            buttonDragState.btn      = self
            buttonDragState.startX   = cx / scale
            buttonDragState.startY   = cy / scale
            self._isDragging = false
            buttonDragFrame:Show()
        end
    end)

    btn:SetScript("OnMouseUp", function(self, btn2)
        -- 整条拖动结束
        if btn2 == "LeftButton" and ChannelBar.isDrag then
            ChannelBar:StopMovingOrSizing()
            ChannelBar.isDrag = false
            local db = GetDB()
            db.pos = {x=ChannelBar:GetLeft(), y=ChannelBar:GetBottom()}
            db.hasMoved = true
            Print("位置已保存！")
            if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end
            return
        end

        -- 按钮拖拽结束（右键松开）
        if btn2 == "RightButton" then
            StopButtonDrag(true)
        end
    end)

    return btn
end

-- ==========================================
-- 【12.1新增】智能默认频道金色幻化流光指示器
-- 玩家按回车进入的默认频道，以系统幻化界面同款的待应用流光高亮。
-- ==========================================
-- common-dropdown-c-button-hover-1 的 2x 图块是 78 × 78，而不是可见框体。
-- 金边顶端位于第 15 行、底端位于第 62 行；两条直边分别覆盖 x=19..58、20..57。
-- 左右直边位于 x=14、63，分别覆盖 y=21..56、20..56（以上均为从 0 开始的像素坐标）。
-- 以像素中心定位，并相对 wow2bg 的实际尺寸换算，避免把 atlas 透明留白算进外框。
local DROPDOWN_HOVER_EDGE = {
    size = 78,
    top = 15.5,
    bottom = 62.5,
    topWidth = 40,
    bottomWidth = 38,
    left = 14.5,
    right = 63.5,
    leftCenterY = 39,
    rightCenterY = 38.5,
    leftHeight = 36,
    rightHeight = 37,
}
local PENDING_FX_GLOW_SCALE = 1.8

local function AttachTransmogPendingFX(button)
    if button.TransmogPendingFX then
        return button.TransmogPendingFX
    end

    local fx = CreateFrame("Frame", nil, button)
    fx:SetAllPoints(button)
    fx:SetFrameLevel(button:GetFrameLevel() + 1)
    fx:EnableMouse(false)
    fx:Hide()

    local parts = {}

    -- 复用原生幻化 PendingFrame 的四边 FlipBook，不叠加另一套静态框体。
    local function AddPart(key, atlas, rows, columns)
        local texture = fx:CreateTexture(nil, "OVERLAY", nil, 1)
        texture:SetAtlas(atlas, false)
        texture:SetDesaturated(true)
        texture:SetVertexColor(1, 0.82, 0.18, 1)
        -- 加色叠加使流动的亮部显现；不改变下方按钮自身的金边。
        texture:SetBlendMode("ADD")

        fx[key] = texture
        parts[#parts + 1] = {texture = texture, rows = rows, columns = columns}
    end

    AddPart("Top", "transmog-itemSlot-flipbook-loop-Top", 7, 10)
    AddPart("Bottom", "transmog-itemSlot-flipbook-loop-Bottom", 7, 10)
    AddPart("Left", "transmog-itemSlot-flipbook-loop-Left", 3, 30)
    AddPart("Right", "transmog-itemSlot-flipbook-loop-Right", 3, 30)

    local function Layout()
        local reference = button.wow2bg or button
        local width, height = reference:GetWidth(), reference:GetHeight()
        if width <= 0 or height <= 0 then return end

        local topWidth, bottomWidth, topY, bottomY
        local leftHeight, rightHeight, leftX, rightX, leftY, rightY
        if button.wow2bg then
            local edge = DROPDOWN_HOVER_EDGE
            topWidth = width * edge.topWidth / edge.size
            bottomWidth = width * edge.bottomWidth / edge.size
            topY = -height * edge.top / edge.size
            bottomY = -height * edge.bottom / edge.size
            leftHeight = height * edge.leftHeight / edge.size
            rightHeight = height * edge.rightHeight / edge.size
            leftX = width * edge.left / edge.size
            rightX = width * edge.right / edge.size
            leftY = -height * edge.leftCenterY / edge.size
            rightY = -height * edge.rightCenterY / edge.size
        else
            -- 平直皮肤的边线就在按钮区域内；不套用亮黑 atlas 的透明边距。
            topWidth, bottomWidth = width - 1, width - 1
            topY, bottomY = -0.5, -height + 0.5
            leftHeight, rightHeight = height - 1, height - 1
            leftX, rightX = 0.5, width - 0.5
            leftY, rightY = -height / 2, -height / 2
        end

        -- 原生长按钮的 14px 厚度随流光长度等比缩放，不能再按按钮高度 / 36 拉伸。
        -- 只增强光晕厚度，不扩大金边路径；四边用同一厚度，避免竖边被拉成粗光柱。
        local thickness = topWidth * 14 / 160 * PENDING_FX_GLOW_SCALE
        -- 70 帧纹理的亮线位于单帧高度的 16/34 处，而非矩形正中。
        local ridgeOffset = thickness * (0.5 - 16 / 34)
        fx.Top:ClearAllPoints()
        fx.Top:SetSize(topWidth, thickness)
        fx.Top:SetPoint("CENTER", reference, "TOPLEFT", width / 2, topY - ridgeOffset)
        fx.Bottom:ClearAllPoints()
        fx.Bottom:SetSize(bottomWidth, thickness)
        fx.Bottom:SetPoint("CENTER", reference, "TOPLEFT", width / 2, bottomY - ridgeOffset)
        -- 左右图集的亮线分别在 17.5/34、16.5/34 处，补偿后与金边像素中心重合。
        fx.Left:ClearAllPoints()
        fx.Left:SetSize(thickness, leftHeight)
        fx.Left:SetPoint("CENTER", reference, "TOPLEFT", leftX - thickness * (17.5 / 34 - 0.5), leftY)
        fx.Right:ClearAllPoints()
        fx.Right:SetSize(thickness, rightHeight)
        fx.Right:SetPoint("CENTER", reference, "TOPLEFT", rightX - thickness * (16.5 / 34 - 0.5), rightY)
    end

    fx:SetScript("OnSizeChanged", Layout)
    Layout()

    local anim = fx:CreateAnimationGroup()
    anim:SetLooping("REPEAT")
    anim:SetToFinalAlpha(true)
    fx.Anim = anim

    -- 上下 7×10、左右 3×30，均按原生的 70 帧 / 2.33 秒一起循环。
    local function AddFlipBook(part)
        local animation = anim:CreateAnimation("FlipBook")
        animation:SetTarget(part.texture)
        animation:SetOrder(1)
        animation:SetDuration(2.33)
        animation:SetFlipBookRows(part.rows)
        animation:SetFlipBookColumns(part.columns)
        animation:SetFlipBookFrames(70)
        animation:SetFlipBookFrameWidth(0)
        animation:SetFlipBookFrameHeight(0)
    end

    for _, part in ipairs(parts) do AddFlipBook(part) end

    fx:SetScript("OnShow", function(self)
        Layout()
        self.Anim:Restart()
    end)

    fx:SetScript("OnHide", function(self)
        self.Anim:Stop()
    end)

    button.TransmogPendingFX = fx
    return fx
end

function ChannelBar:UpdateDefaultIndicator()
    local key = _G.LNuiChat_GetSmartDefault and _G.LNuiChat_GetSmartDefault() or nil
    local isDropdown = GetSkinStyle() == "DROPDOWN"

    for _, btn in ipairs(activeButtons) do
        if btn.TransmogPendingFX then
            btn.TransmogPendingFX:Hide()
        end
        if btn._wow2Default then
            btn._wow2Default = false
            if isDropdown then wowStyle2Refresh(btn) end
        end
    end

    -- 【新增】设置界面可关闭金色流光提示框（默认开启）
    do
        local db = _G.LNuiChatDB
        local globalDB = db and db.global or {}
        local glowEnabled = globalDB.glowIndicatorEnabled
        if glowEnabled == nil then glowEnabled = true end
        if not glowEnabled then return end
    end

    if not key then return end

    for _, btn in ipairs(activeButtons) do
        if btn.cfgKey == key then
            local selectedFX = AttachTransmogPendingFX(btn)
            selectedFX:Show()
            if isDropdown then
                btn._wow2Default = true
                wowStyle2Refresh(btn)
            end
            break
        end
    end
end

-- 重建所有按钮
function ChannelBar:Rebuild()
    for _, btn in ipairs(activeButtons) do
        if btn then btn:Hide(); btn:SetParent(nil) end
    end
    wipe(activeButtons)

    local prev = nil
    local count = 0
    local layout = GetLayout()
    local order = GetButtonOrder()   -- 改用存档顺序

    for _, key in ipairs(order) do
        local cfg = GetCfgByKey(key)
        if cfg and IsVisible(cfg.key) then
            local btn = CreateButton(cfg, prev)
            tinsert(activeButtons, btn)
            prev = btn
            count = count + 1
        end
    end

    if layout == "vertical" then
        local h = math.max(10, count * BUTTON_SIZE + (count-1) * BUTTON_GAP)
        self:SetSize(BUTTON_SIZE, h)
    else
        local w = math.max(10, count * BUTTON_SIZE + (count-1) * BUTTON_GAP)
        self:SetSize(w, BUTTON_SIZE)
    end

    if count == 0 then
        self:Hide()
        Print("所有按钮已隐藏！")
    else
        self:Show()
    end

    if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end

    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgKey == "world" then
            self:UpdateWorldButtonVisual(btn)
            break
        end
    end

    self:UpdateDefaultIndicator()
end

-- 频道缩写
local channelAbbreviations = {
    {"大脚世界频道", "世界"},
    {"综合", "综合"},
    {"交易", "交易"},
    {"本地防务", "防务"},
    {"寻求组队", "组队"},
    {"新手聊天", "新手"},
    {"预创建队伍", "预建"},
}

-- 【内存优化】频道缩写替换用颜色缓存（读条刷屏时不逐条 CreateColor）
local channelColorCache = {}

local function shortenChannelName(chatFrame, event, msg, playerName, languageName, channelName, playerName2, specialFlags, zoneChannelID, channelIndex, channelBaseName, unused1, unused2, lineID, senderGUID, ...)
    -- 【12.1.5修复】secret string 内容不可读，跳过过滤避免索引报错
    if type(issecretvalue) == "function" then
        if type(channelName) == "string" then
            local ok, secret = pcall(issecretvalue, channelName)
            if not ok or secret then return false end
        end
        if type(channelBaseName) == "string" then
            local ok, secret = pcall(issecretvalue, channelBaseName)
            if not ok or secret then return false end
        end
    end
    if ChannelBar.worldBlockEnabled then
        -- 【修复】分开检查 channelName 和 channelBaseName，避免 nil 导致报错
        -- 同时支持 CHAT_MSG_CHANNEL 和 CHAT_MSG_COMMUNITIES_CHANNEL 两种事件
        if channelName and type(channelName) == "string" then
            if str_find(channelName, "大脚世界频道") or str_find(channelName, "BigFootWorldChannel") or str_find(channelName, "BigFoot") then
                return true
            end
        end
        if channelBaseName and type(channelBaseName) == "string" then
            if str_find(channelBaseName, "大脚世界频道") or str_find(channelBaseName, "BigFootWorldChannel") or str_find(channelBaseName, "BigFoot") then
                return true
            end
        end
    end

    if not channelName or type(channelName) ~= "string" then return false end

    -- 【内存优化】频道颜色对象按 infoType 缓存，读条刷屏时不逐条 CreateColor
    local baseUpper = channelBaseName and type(channelBaseName) == "string" and str_upper(channelBaseName)
    local modified = false
    local channelList = chatFrame and chatFrame.channelList
    local zoneChannelList = chatFrame and chatFrame.zoneChannelList
    for i = 1, #channelAbbreviations do
        local full, short = channelAbbreviations[i][1], channelAbbreviations[i][2]
        if channelName and str_find(channelName, full) then
            if channelList then
                local channelLength = str_len(channelName)
                local prefix = channelName:match("^(%d+%. )") or ""
                for index, value in ipairs(channelList) do
                    if type(value) == "string" and channelLength > str_len(value) then
                        local matchesZone = zoneChannelID and zoneChannelID > 0 and zoneChannelList and zoneChannelList[index] == zoneChannelID
                        local matchesBase = baseUpper and str_upper(value) == baseUpper
                        if matchesZone or matchesBase then
                            local infoType = "CHANNEL"..channelIndex
                            local info = ChatTypeInfo[infoType]
                            if info and C_ColorUtil_WrapTextInColor then
                                local color = channelColorCache[infoType]
                                if not color then
                                    color = CreateColor(info.r, info.g, info.b)
                                    channelColorCache[infoType] = color
                                end
                                channelName = prefix..C_ColorUtil_WrapTextInColor(short, color)
                            else
                                channelName = prefix..short
                            end
                            modified = true
                            break
                        end
                    end
                end
            end
            break
        end
    end

    if modified then
        return false, msg, playerName, languageName, channelName, playerName2, specialFlags, zoneChannelID, channelIndex, channelBaseName, unused1, unused2, lineID, senderGUID, ...
    end
    return false
end

-- 初始化
-- 【12.1防护】事件与过滤器仅注册一次；读条重复执行插件代码时跳过，
-- 避免 ChatFrame_AddMessageEventFilter 同函数重复注册导致每条消息被处理两遍
if not ChannelBar.lnuiEventsSet then
    ChannelBar.lnuiEventsSet = true
    ChannelBar:RegisterEvent("ADDON_LOADED")
    ChannelBar:RegisterEvent("PLAYER_LOGIN")

    ChannelBar:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        GetDB()
        if DB.worldBlockEnabled ~= nil then ChannelBar.worldBlockEnabled = DB.worldBlockEnabled end
        local db = GetDB()
        self:ClearAllPoints()
        if db.pos then
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.pos.x, db.pos.y)
        else
            self:SetPoint("TOPLEFT", _G.ChatFrame1, "BOTTOMLEFT", 0, -5)
        end
        self:SetMovable(true)
        self:EnableMouse(true)
        self:SetClampedToScreen(true)
        self:Rebuild()
        local scale = db.scale or 1
        self:SetScale(scale)
    elseif event == "PLAYER_LOGIN" then
        -- 【修复】使用更标准的 ChatFrame_AddMessageEventFilter，并增加社区频道事件
        -- 大秘境中可能通过 CHAT_MSG_COMMUNITIES_CHANNEL 转发世界频道消息
        local events = {"CHAT_MSG_CHANNEL", "CHAT_MSG_COMMUNITIES_CHANNEL"}
        for _, e in ipairs(events) do
            ChatFrame_AddMessageEventFilter(e, shortenChannelName)
        end
    end
    end)
end

_G.LNuiChat = ChannelBar
