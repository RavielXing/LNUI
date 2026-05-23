local addonName = ...
_G.ChannelBar = CreateFrame("Frame", addonName, UIParent)
local ChannelBar = _G.ChannelBar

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
local str_gsub = string.gsub
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local LNicon = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t"
local string_find = string.find

local function SafeCopy(str)
    if type(str) ~= "string" then return str end
    local ok = pcall(function() str:gsub("", "") end)
    if ok then return str end
    return "[Protected]"
end

-- 配置
local BUTTON_SIZE = 24
local BUTTON_GAP = 1

-- 皮肤方案常量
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
        template = nil, -- 不使用模板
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
        template = nil, -- 不使用模板
        backdrop = {
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8", 
            tile = false, tileSize = 0, edgeSize = 1,
            insets = {left = 0, right = 0, top = 0, bottom = 0}
        },
        borderColor = {1, 1, 1, 0}, -- 完全透明边框
        bgColor = {0, 0, 0, 0}, -- 完全透明背景
        hoverColor = {1, 1, 1, 0.15}, -- 悬停时轻微白色高亮
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = true,
        transparent = true, -- 标记为透明风格
    },
    DROPDOWN = {
        template = nil, -- 不使用模板
        backdrop = nil,
        borderColor = {0.5, 0.5, 0.5, 1},
        bgColor = {0, 0, 0, 0},
        hoverColor = {1, 1, 1, 0.3},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = false,
        dropdown = true, -- 标记为现代亮黑风格
    }
}

-- 默认皮肤
local DEFAULT_SKIN = "BLIZZARD"

-- 数据库
local DB = nil

-- 屏蔽状态标志（默认关闭）
local worldBlockEnabled = false

-- 图标映射
local ICONS = {
    ["骰"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\roll", offset = 8},
    ["世"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\shijie", offset = 8},
    ["重"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\chongzhi", offset = 4},
    ["倒"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\daojishi", offset = 6},
    ["就"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\jiuwei", offset = 8},
    ["复"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\fuzhi", offset = 6},
    ["表"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\biaoqing", offset = 0},
}

-- 彩色方案颜色表
local COLORFUL_COLORS = {
    ["新"]={0.4,0.8,1}, ["说"]={1,1,1}, ["喊"]={1,0.25,0.25}, ["队"]={0.67,0.67,1},
    ["团"]={1,0.5,0}, ["副"]={1,1,0}, ["会"]={0.25,1,0.25},
    ["世"]={1,0.75,0.75}, ["交"]={0.15,0.7,0}, ["就"]={0.75,0.75,0},
    ["倒"]={0.8,0.3,0}, ["骰"]={1,1,1}, ["重"]={0,0.8,1},
    ["综"]={0.5,0.5,1}, ["寻"]={1,0.3,0.75}, ["复"]={1,0.82,0}, ["表"]={1,0.82,0},
}

-- 默认金色
local DEFAULT_COLOR = {1, 0.82, 0}

-- 频道简化规则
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

-- 工具函数（提前定义，供后续使用）
local function Print(msg, color)
    color = color or "19CCF9"
    print(LNicon .. "|cff" .. color .. "[老农聊天条]:|r " .. msg)
end

-- 数据库操作（提前定义）
local function GetDB()
    if not DB then
        if not _G.LNuiChatDB then
            _G.LNuiChatDB = {visible = {}, pos = nil, colorScheme = "DEFAULT", hasMoved = false, iconMode = true, layout = "horizontal"}
        end
        if not _G.LNuiChatDB.visible then
            _G.LNuiChatDB.visible = {}
        end
        if not _G.LNuiChatDB.colorScheme then
            _G.LNuiChatDB.colorScheme = "DEFAULT"
        end
        if _G.LNuiChatDB.hasMoved == nil then
            _G.LNuiChatDB.hasMoved = false
        end
        -- 图标模式默认为true（图标版）
        if _G.LNuiChatDB.iconMode == nil then
            _G.LNuiChatDB.iconMode = true
        end
        -- 布局方向默认为横向
        if _G.LNuiChatDB.layout == nil then
            _G.LNuiChatDB.layout = "horizontal"
        end
        -- 加载屏蔽状态
        if _G.LNuiChatDB.worldBlockEnabled ~= nil then
            worldBlockEnabled = _G.LNuiChatDB.worldBlockEnabled
        end
        -- 缩放默认为1（100%）
        if _G.LNuiChatDB.scale == nil then
            _G.LNuiChatDB.scale = 1
        end
        -- 皮肤风格默认为暴雪
        if _G.LNuiChatDB.skinStyle == nil then
            _G.LNuiChatDB.skinStyle = DEFAULT_SKIN
        end
        DB = _G.LNuiChatDB
    end
    return DB
end

-- 通过关键词查找频道ID（支持模糊匹配，解决频道号错乱问题）
local function FindChannelByKeyword(keyword)
    for i = 1, 20 do
        local id, name = GetChannelName(i)
        if id and id > 0 and name and name:find(keyword) then
            return id, name
        end
    end
    return nil, nil
end

-- 获取当前颜色方案
local function GetColorForText(text)
    local db = GetDB()
    local scheme = db.global and db.global.colorScheme or db.colorScheme or "DEFAULT"
    if scheme == "COLORFUL" then
        return COLORFUL_COLORS[text] or DEFAULT_COLOR
    else
        return DEFAULT_COLOR
    end
end

-- 获取当前布局方向
local function GetLayout()
    local db = GetDB()
    return db.global and db.global.layout or db.layout or "horizontal"
end

-- 获取当前皮肤风格
local function GetSkinStyle()
    local db = GetDB()
    return db.global and db.global.skinStyle or db.skinStyle or DEFAULT_SKIN
end

-- 检查是否在限制环境（副本/大秘境/场景战役）
local function IsRestrictedEnvironment()
    if IsInInstance() then
        return true
    end
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true
    end
    if C_Scenario and C_Scenario.IsInScenario and C_Scenario.IsInScenario() then
        return true
    end
    return false
end

-- 检查按钮可见性
local function IsVisible(key)
    local db = GetDB()
    if db.visible[key] == nil then
        -- 默认隐藏"新"(新手频道)、"交"(交易)和"寻"(寻求组队)按钮
        if key == "newbie" or key == "trade" or key == "lfg" then
            return false
        end
        return true
    end
    return db.visible[key]
end

-- ==========================================
-- 现代亮黑风格
-- ==========================================
local function wowStyle2PickAtlas(btn)
    if btn._wow2Muted then
        return "common-dropdown-c-button-disabled"
    end
    local over = btn:IsMouseOver()
    local down = btn._wow2Down
    if down and over then
        return "common-dropdown-c-button-pressedhover-1"
    elseif over then
        return "common-dropdown-c-button-hover-1"
    elseif down then
        return "common-dropdown-c-button-pressed-1"
    end
    return "common-dropdown-c-button"
end

local function wowStyle2Refresh(btn)
    if not btn.wow2bg then
        return
    end
    btn.wow2bg:SetAtlas(wowStyle2PickAtlas(btn), false)
    if btn.wow2arrow then
        local show = not btn._wow2Muted and btn:IsMouseOver()
        btn.wow2arrow:SetShown(show)
        btn.wow2arrow:SetDesaturated(btn._wow2Muted)
    end
end

-- 更新世界频道按钮视觉状态
function ChannelBar:UpdateWorldButtonVisual(btn)
    if not btn or btn.cfgKey ~= "world" then return end

    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isElvUI = skinKey == "ELVUI"
    local isTransparent = skinKey == "TRANSPARENT"
    local isDropdown = skinKey == "DROPDOWN"

    local fs = btn:GetFontString()
    if fs then
        if worldBlockEnabled then
            -- 开启屏蔽时：红色显示
            fs:SetTextColor(1, 0.2, 0.2)
        else
            -- 关闭屏蔽时：正常金色或彩色
            local color = GetColorForText(btn.cfgText)
            fs:SetTextColor(unpack(color))
        end
    end

    -- 图标变灰处理
    if btn.iconTexture then
        btn.iconTexture:SetDesaturated(worldBlockEnabled)
    end

    -- ELVUI风格或透明风格：屏蔽状态下改变背景色作为视觉提示
    if (isElvUI or isTransparent) and btn.SetBackdropColor then
        if worldBlockEnabled then
            if isTransparent then
                btn:SetBackdropColor(0.3, 0.05, 0.05, 0.4) -- 透明风格下暗红色背景
            else
                btn:SetBackdropColor(0.2, 0.05, 0.05, 0.9) -- ELVUI暗红色背景
            end
        else
            btn:SetBackdropColor(unpack(skin.bgColor))
        end
    end

    -- 现代亮黑风格：屏蔽状态下使用禁用纹理和降低透明度
    if isDropdown then
        btn._wow2Muted = worldBlockEnabled
        wowStyle2Refresh(btn)
        if btn.fs then
            btn.fs:SetAlpha(worldBlockEnabled and 0.45 or 1)
        end
    end

    -- 更新提示文本（始终显示当前状态）
    btn:SetScript("OnEnter", function()
        GameTooltip:SetOwner(btn, "ANCHOR_TOPRIGHT", 0, 5)
        local status = worldBlockEnabled and "|cffff0000【已屏蔽】|r" or "|cff00ff00【未屏蔽】|r"
        GameTooltip:SetText("左键单击：世界频道发言\n左键双击：切换屏蔽/接收\n右键单击：加入/离开频道\n\n当前状态：" .. status .. "\n注意：屏蔽时消息不会保留", 1,1,1,1,true)
        if isElvUI or isTransparent then
            -- ELVUI或透明风格下额外高亮边框
            if btn.SetBackdropBorderColor then
                btn:SetBackdropBorderColor(0.8, 0.6, 0.1, 1)
            end
        end
        if isDropdown then
            wowStyle2Refresh(btn)
        end
        GameTooltip:Show()
    end)

    -- ELVUI、透明或现代亮黑风格需要在OnLeave中恢复视觉
    if isElvUI or isTransparent or isDropdown then
        btn:SetScript("OnLeave", function()
            GameTooltip:Hide()
            if btn.SetBackdropBorderColor then
                btn:SetBackdropBorderColor(unpack(skin.borderColor))
                -- 如果处于屏蔽状态，保持暗红背景
                if worldBlockEnabled then
                    if isTransparent then
                        btn:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
                    elseif isElvUI then
                        btn:SetBackdropColor(0.2, 0.05, 0.05, 0.9)
                    end
                end
            end
            if isDropdown then
                btn._wow2Down = false
                wowStyle2Refresh(btn)
            end
        end)
    end
end

-- 切换屏蔽状态
local function ToggleWorldBlock(btn)
    worldBlockEnabled = not worldBlockEnabled
    
    -- 保存到数据库
    local db = GetDB()
    db.worldBlockEnabled = worldBlockEnabled
    
    -- 更新按钮外观
    if btn then
        ChannelBar:UpdateWorldButtonVisual(btn)
    else
        -- 查找并更新所有"世"按钮
        for _, button in ipairs(activeButtons) do
            if button and button.cfgKey == "world" then
                ChannelBar:UpdateWorldButtonVisual(button)
                break
            end
        end
    end
    
    -- 提示用户（增加已屏蔽/未屏蔽标识）
    local statusText = worldBlockEnabled and "|cffff0000【已屏蔽】|r" or "|cff00ff00【未屏蔽】|r"
    local actionText = worldBlockEnabled and "不再接收大脚世界频道消息！" or "恢复接收大脚世界频道消息！"
    print(LNicon .. "|cff19CCF9[老农聊天条]:|r 大脚世界频道 " .. statusText .. " - " .. actionText)
end

-- 当前显示的按钮表
local activeButtons = {}
local countdownState = {
    isCounting = false,
    timerHandle = nil,
    trigger = nil,
}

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
    {key="world", text="世", isWorld=true, tooltip="左键双击：屏蔽/恢复\n左键单击：频道发言\n右键：加入/离开"},
    {key="ready", text="就", func=function()
        local ok, err = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoReadyCheck then
                C_PartyInfo.DoReadyCheck()
            elseif DoReadyCheck then
                DoReadyCheck()
            else
            end
        end)
        if not ok then
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 就位确认失败, " .. tostring(err))
        end
    end, rightFunc=function() 
        local ok, err = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then
                HandleCountdown(10, "Right")
            else
            end
        end)
        if not ok then
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败, " .. tostring(err))
        end
    end, tooltip="左键：就位确认\n右键双击：离开队伍"},
    {key="countdown", text="倒", func=function() 
        local ok, err = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then
                HandleCountdown(5, "Left")
            else
            end
        end)
        if not ok then
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败, " .. tostring(err))
        end
    end, rightFunc=function() 
        local ok, err = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then
                HandleCountdown(10, "Right")
            else
            end
        end)
        if not ok then
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败, " .. tostring(err))
        end
    end, tooltip="左键：5秒倒计时\n右键：10秒倒计时"},
    {key="roll", text="骰", func=function() RandomRoll(1,100) end, rightFunc=function() if GroupLootHistoryFrame then GroupLootHistoryFrame:Show() end end, tooltip="左键：Roll点\n右键：掷骰记录"},
    {key="copy", text="复", func=function() 
        if BDCL_MainFrame and BDCL_MainFrame:IsShown() then
            BDCL_MainFrame:Hide()
        else
            if ChatCopy then ChatCopy:CopyFromFrame() end 
        end
    end, rightFunc=function()
        if _G.LNuiChat_ToggleMemo then
            _G.LNuiChat_ToggleMemo()
        else
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 备忘笔记模块未加载！")
        end
    end, tooltip="左键：历史聊天\n右键：备忘笔记"},
    {key="emote", text="表", func=function() if LNuiChatEmote then LNuiChatEmote.Toggle() end end, rightFunc=function() if _G.LNuiChatEmoteSearch then _G.LNuiChatEmoteSearch.Toggle() end end, tooltip="左键：表情图标\n右键：表情动作"},
    {key="reload", text="重", func=function() ReloadUI() end, rightFunc=function() 
        if not IsInInstance() then 
            ResetInstances() 
        else
            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 副本中无法重置副本！")
        end
    end, tooltip="左键双击：重载\n右键：重置副本"},
}

-- 设置按钮可见性
function ChannelBar:SetButtonVisible(key, show)
    local db = GetDB()
    db.visible[key] = show
    self:Rebuild()
    if _G.LNuiChatSettings_Update then
        _G.LNuiChatSettings_Update()
    end
end

function ChannelBar:GetAllButtonConfigs()
    return ALL_BUTTONS
end

function ChannelBar:GetButtonVisibility()
    return GetDB().visible
end

-- 更新所有按钮颜色
function ChannelBar:UpdateColors()
    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgText then
            if btn.cfgKey == "world" then
                -- 世界频道按钮单独处理（检查屏蔽状态）
                self:UpdateWorldButtonVisual(btn)
            else
                local color = GetColorForText(btn.cfgText)
                local fs = btn:GetFontString()
                if fs then
                    fs:SetTextColor(unpack(color))
                end
            end
        end
    end
    
    local db = GetDB()
    local schemeName = db.colorScheme == "COLORFUL" and "彩色" or "默认金色"
    Print("已切换到" .. schemeName .. "方案！")
end

-- 切换图标模式
function ChannelBar:SetIconMode(enabled)
    local db = GetDB()
    db.iconMode = enabled
    self:Rebuild()
    local modeName = enabled and "图标版" or "纯文字版"
end

-- 获取当前图标模式状态
function ChannelBar:GetIconMode()
    local db = GetDB()
    return db.iconMode ~= false  -- 默认为true
end

-- 切换布局方向
function ChannelBar:SetLayout(layout)
    local db = GetDB()
    db.layout = layout
    self:Rebuild()
    local layoutName = layout == "vertical" and "竖向" or "横向"
    Print("已切换到" .. layoutName .. "排列！")
end

-- 获取当前布局
function ChannelBar:GetLayout()
    return GetLayout()
end

-- 设置聊天条缩放
function ChannelBar:SetBarScale(scale)
    local db = GetDB()
    db.scale = scale
    self:SetScale(scale)
end

-- 获取当前缩放
function ChannelBar:GetBarScale()
    local db = GetDB()
    return db.scale or 1
end

-- 设置聊天条皮肤风格
function ChannelBar:SetSkinStyle(style)
    local db = GetDB()
    db.skinStyle = style or DEFAULT_SKIN
    self:Rebuild()  -- 重建按钮以应用新皮肤
    
    local styleName = style == "ELVUI" and "ELVUI扁平" or (style == "TRANSPARENT" and "透明风格" or (style == "DROPDOWN" and "现代亮黑" or "暴雪默认"))
    Print("已切换到" .. styleName .. "皮肤风格！")
end

-- 获取当前皮肤风格
function ChannelBar:GetSkinStyle()
    return GetSkinStyle()
end

-- 倒计时处理（支持取消）
function HandleCountdown(seconds, trigger)
    if not C_PartyInfo or not C_PartyInfo.DoCountdown then
        return
    end
    
    local cd = countdownState
    
    if cd.isCounting and cd.trigger == trigger then
        -- 取消倒计时
        if cd.timerHandle then
            cd.timerHandle:Cancel()
        end
        C_PartyInfo.DoCountdown(0)
        cd.isCounting = false
        cd.timerHandle = nil
        cd.trigger = nil
        Print("倒计时已取消！")
    else
        -- 开始新的倒计时
        if cd.isCounting then
            if cd.timerHandle then
                cd.timerHandle:Cancel()
            end
            C_PartyInfo.DoCountdown(0)
        end
        
        cd.isCounting = true
        cd.trigger = trigger
        C_PartyInfo.DoCountdown(seconds)
        cd.timerHandle = C_Timer.NewTimer(seconds, function()
            cd.isCounting = false
            cd.timerHandle = nil
            cd.trigger = nil
        end)
    end
end

-- ==========================================
-- 切换频道保留输入文字
-- ==========================================
local function SafeSetChatType(editBox, chatType, channelTarget)

    local success = pcall(function()
        if chatType == "CHANNEL" and channelTarget then
            editBox:SetAttribute("chatType", "CHANNEL")
            editBox:SetAttribute("channelTarget", channelTarget)
        else
            editBox:SetAttribute("chatType", chatType)
        end

        if ChatEdit_UpdateHeader then
            ChatEdit_UpdateHeader(editBox)
        end
    end)
    return success
end

local function EnsureEditBoxFocus(editBox)
    if not editBox then return end
    
    pcall(function()
        -- 确保输入框显示
        if not editBox:IsVisible() then
            editBox:Show()
        end
        
        -- 关键：设置焦点，使光标出现
        editBox:SetFocus()
        
        -- 如果是安全的，也尝试激活聊天编辑框
        if ChatEdit_ActivateChat then
            ChatEdit_ActivateChat(editBox)
        end
    end)
end

local function OpenChatPreserveText(cmd, chatType, channelTarget)
    -- 检查是否在战斗中
    local inCombat = UnitAffectingCombat("player")
    
    -- 获取当前活动的聊天输入框
    local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    if not editBox and DEFAULT_CHAT_FRAME then
        editBox = DEFAULT_CHAT_FRAME.editBox
    end
    
    -- 保存当前文本（仅当输入框存在且可见时）
    local savedText = ""
    if editBox and editBox:IsVisible() then
        savedText = editBox:GetText() or ""
    end
    
    -- 如果在战斗中且输入框已经打开，使用安全方式切换频道（避免污染）
    if inCombat and editBox and editBox:IsVisible() then
        -- 剥离旧频道前缀
        local messageBody = savedText
        if messageBody:sub(1, 1) == "/" then
            local firstSpace = messageBody:find(" ", 1)
            if firstSpace then
                messageBody = messageBody:sub(firstSpace + 1)
            else
                messageBody = ""
            end
        end
        
        -- 安全地切换频道类型
        local success = SafeSetChatType(editBox, chatType or "SAY", channelTarget)
        
        if success then
            -- 恢复消息内容（如果剥离后还有内容）
            if messageBody and messageBody ~= "" then
                pcall(function()
                    editBox:SetText(messageBody)
                    editBox:SetCursorPosition(#messageBody)
                end)
            else
                pcall(function()
                    editBox:SetText("")
                end)
            end

            EnsureEditBoxFocus(editBox)
            
            return
        end
    end

    ChatFrame_OpenChat(cmd)
    
    -- 如果有保存的文本，恢复它（排除频道前缀）
    if savedText and savedText ~= "" then
        C_Timer.After(0, function()
            local newEditBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
            if not newEditBox and DEFAULT_CHAT_FRAME then
                newEditBox = DEFAULT_CHAT_FRAME.editBox
            end
            
            if newEditBox then
                local newPrefix = newEditBox:GetText() or "" -- 例如 "/y "
                local messageBody = savedText
                
                -- 如果保存的文本以 "/" 开头，说明包含旧频道命令，需要剥离
                if messageBody:sub(1, 1) == "/" then
                    -- 找到第一个空格，其后的内容才是用户输入的消息
                    local firstSpace = messageBody:find(" ", 1)
                    if firstSpace then
                        messageBody = messageBody:sub(firstSpace + 1)
                    else
                        messageBody = "" -- 只有命令，没有消息内容
                    end
                end
                
                -- 如果剥离后还有内容，追加到新前缀
                if messageBody and messageBody ~= "" then
                    newEditBox:SetText(newPrefix .. messageBody)
                    newEditBox:SetCursorPosition(#(newPrefix .. messageBody))
                end
                EnsureEditBoxFocus(newEditBox)
            end
        end)
    else

        C_Timer.After(0, function()
            local newEditBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
            if not newEditBox and DEFAULT_CHAT_FRAME then
                newEditBox = DEFAULT_CHAT_FRAME.editBox
            end
            if newEditBox then
                EnsureEditBoxFocus(newEditBox)
            end
        end)
    end
end

-- 创建单个按钮
local function CreateButton(cfg, prevBtn)
    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isTransparent = skin.transparent or false
    local isDropdown = skin.dropdown or false
    
    local btn
    if skin.template then
        -- 暴雪风格：使用模板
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
    
    -- 检查是否有图标
    local iconData = ICONS[cfg.text]
    local db = GetDB()
    local useIconMode = db.iconMode ~= false  -- 默认为true
    
    if iconData and useIconMode then
        -- 图标模式：显示图标
        btn:SetText("")
        local icon = btn:CreateTexture(nil, "OVERLAY")
        icon:SetTexture(iconData.path)
        local size = BUTTON_SIZE - iconData.offset
        icon:SetSize(size, size)
        icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
        btn.iconTexture = icon
        btn.isIconMode = true
    else
        -- 文字模式：显示文字（包括没有图标的按钮或关闭图标模式时）
        btn:SetText(cfg.text)
        btn:SetNormalFontObject(skin.font)
        btn:SetHighlightFontObject(skin.font)
        
        local color = GetColorForText(cfg.text)
        local fs = btn:GetFontString()
        if fs then
            fs:SetTextColor(unpack(color))
        end
        btn.isIconMode = false
    end
    
    -- 定位（根据布局方向）
    local layout = GetLayout()
    if prevBtn then
        if layout == "vertical" then
            btn:SetPoint("TOP", prevBtn, "BOTTOM", 0, -BUTTON_GAP)
        else
            btn:SetPoint("LEFT", prevBtn, "RIGHT", BUTTON_GAP, 0)
        end
    else
        if layout == "vertical" then
            btn:SetPoint("TOP", ChannelBar, "TOP", 0, 0)
        else
            btn:SetPoint("LEFT", ChannelBar, "LEFT", 0, 0)
        end
    end

    -- 现代亮黑风格初始化
    if skin.dropdown then
        if not btn.wow2bg then
            btn.wow2bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.wow2bg:SetPoint("TOPLEFT", btn, "TOPLEFT", -6, 6)
            btn.wow2bg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 6, -6)
            btn.wow2arrow = btn:CreateTexture(nil, "OVERLAY")
            btn.wow2arrow:SetAtlas("common-dropdown-c-button-hover-arrow", true)
            btn.wow2arrow:SetPoint("BOTTOM", btn, "BOTTOM", 0, -8)
            btn.wow2arrow:SetSize(12, 8)
            btn.wow2arrow:SetTexCoord(1, 0, 1, 0)  -- 180度翻转
            btn.wow2arrow:Hide()
        end
        btn._wow2Muted = false
        btn._wow2Down = false
        -- 字体居中
        local fs2 = btn:GetFontString()
        if fs2 then
            fs2:ClearAllPoints()
            fs2:SetPoint("CENTER", btn, "CENTER", 0, 0)
        end
        wowStyle2Refresh(btn)
        
        -- ===== 修复箭头卡住：OnUpdate 后备同步 =====
        btn:SetScript("OnUpdate", function(self)
            if self.wow2arrow then
                local shouldShow = not self._wow2Muted and self:IsMouseOver()
                -- 只有状态不一致时才刷新，避免无意义调用
                if self.wow2arrow:IsShown() ~= shouldShow then
                    wowStyle2Refresh(self)
                end
            end
        end)
        
        -- 修复箭头卡住：按钮隐藏时强制清理
        btn:SetScript("OnHide", function(self)
            self._wow2Down = false
            if self.wow2arrow then
                self.wow2arrow:Hide()
            end
            wowStyle2Refresh(self)
        end)
        -- ==============================================
    end

    -- 悬停效果处理
    if skin.dropdown then
        -- 现代亮黑：使用Atlas纹理和箭头，世界频道按钮在UpdateWorldButtonVisual中单独处理
        if not cfg.isWorld then
            btn:SetScript("OnEnter", function(self)
                if cfg.tooltip then
                    GameTooltip:SetOwner(btn, "ANCHOR_TOPRIGHT", 0, 5)
                    GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
                    GameTooltip:Show()
                end
                wowStyle2Refresh(self)
            end)
            btn:SetScript("OnLeave", function(self)
                GameTooltip:Hide()
                self._wow2Down = false
                wowStyle2Refresh(self)
            end)
            -- 鼠标按下/释放刷新视觉（与拖动共存）
            btn:HookScript("OnMouseDown", function(self, button)
                if button == "LeftButton" then
                    self._wow2Down = true
                    wowStyle2Refresh(self)
                end
            end)
            btn:HookScript("OnMouseUp", function(self, button)
                if button == "LeftButton" then
                    self._wow2Down = false
                    wowStyle2Refresh(self)
                end
            end)
        end
    elseif skin.flat and not skin.useHighlightTexture then
        btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
        local hl = btn:GetHighlightTexture()
        if hl then
            hl:SetVertexColor(unpack(skin.hoverColor))
        end
        
        -- ELVUI风格或透明风格的鼠标事件处理
        if not cfg.isWorld then -- 世界频道按钮有特殊处理
            btn:SetScript("OnEnter", function(self)
                if self.SetBackdropBorderColor then
                    if isTransparent then
                        self:SetBackdropBorderColor(1, 1, 1, 0.5) -- 透明风格下白色半透明边框
                    else
                        self:SetBackdropBorderColor(0.8, 0.6, 0.1, 1) -- ELVUI金色边框
                    end
                end
                if cfg.tooltip then
                    GameTooltip:SetOwner(btn, "ANCHOR_TOPRIGHT", 0, 5)
                    GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
                    GameTooltip:Show()
                end
            end)
            
            btn:SetScript("OnLeave", function(self)
                if self.SetBackdropBorderColor then
                    self:SetBackdropBorderColor(unpack(skin.borderColor))
                end
                GameTooltip:Hide()
            end)
        end
    else
        -- 暴雪风格：全按钮蓝色高亮
        if skin.useHighlightTexture then
            btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8", "ADD")
            local hl = btn:GetHighlightTexture()
            if hl then
                hl:ClearAllPoints()
                hl:SetSize(BUTTON_SIZE - 6, BUTTON_SIZE - 6)
                hl:SetPoint("CENTER", btn, "CENTER", 0, 0)
                hl:SetBlendMode("ADD")
                hl:SetVertexColor(0.2, 0.5, 1, 0.7)  -- 蓝色半透明，覆盖整个按钮
            end
        end

        -- 暴雪风格原有提示处理
        if cfg.tooltip then
            btn:SetScript("OnEnter", function()
                GameTooltip:SetOwner(btn, "ANCHOR_TOPRIGHT", 0, 5)
                GameTooltip:SetText(cfg.tooltip, 1,1,1,1,true)
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
    end
    
    -- 点击处理
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    
    -- 双击检测（"重"按钮和世界频道按钮）
    if cfg.text == "重" or cfg.isWorld then
        btn.lastClickTime = 0
        btn.clickTimer = nil
    end
    
    -- 右键双击检测（"就"按钮离开队伍）
    if cfg.key == "ready" then
        btn.lastRightClickTime = 0
        btn.rightClickTimer = nil
    end
    
    btn:SetScript("OnClick", function(_, button)
        if IsControlKeyDown() then return end
        
        -- 双击检测（"重"按钮）
        if cfg.text == "重" and button == "LeftButton" then
            local now = GetTime()
            if now - btn.lastClickTime <= 0.3 then
                btn.lastClickTime = 0
                ReloadUI()
            else
                btn.lastClickTime = now
            end
            return
        end
        
        if cfg.isWorld then
            -- 世界频道：支持双击屏蔽/恢复
            if button == "LeftButton" then
                local now = GetTime()
                if now - (btn.lastClickTime or 0) <= 0.3 then
                    -- 双击：切换屏蔽状态
                    if btn.clickTimer then
                        btn.clickTimer:Cancel()
                        btn.clickTimer = nil
                    end
                    ToggleWorldBlock(btn)
                    btn.lastClickTime = 0
                else
                    -- 第一次点击：延迟执行单击操作（打开聊天），如果在0.3秒内再次点击则取消
                    btn.lastClickTime = now
                    if btn.clickTimer then
                        btn.clickTimer:Cancel()
                    end
                    btn.clickTimer = C_Timer.NewTimer(0.3, function()
                        -- 执行单击操作：打开世界频道聊天（保留输入文字，战斗安全）
                        local id = GetChannelName("大脚世界频道")
                        if id and id > 0 then 
                            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
                        else 
                            Print("未加入大脚世界频道，右键点击加入！") 
                        end
                        btn.lastClickTime = 0
                        btn.clickTimer = nil
                    end)
                end
                
            elseif button == "RightButton" then
                local id, name = GetChannelName("大脚世界频道")
                if not name then
                    -- 加入频道
                    local editBox = ChatEdit_ChooseBoxForSend()
                    editBox:SetText("/join 大脚世界频道")
                    ChatEdit_SendText(editBox, 1)
                    C_Timer.After(2, function()
                        local newId, newName = GetChannelName("大脚世界频道")
                        if newName and JoinPermanentChannel then
                            JoinPermanentChannel("大脚世界频道", nil, 1, 1)
                        end
                        -- 加入成功提示
                        if newName then
                            Print("已加入大脚世界频道！")
                        end
                    end)
                else
                    -- 离开频道
                    LeaveChannelByName("大脚世界频道")
                    local editBox = ChatEdit_ChooseBoxForSend()
                    editBox:SetText("/leave " .. id)
                    ChatEdit_SendText(editBox, 1)
                    Print("已离开大脚世界频道！")
                end
            end
            
        elseif cfg.isNewbie then
            -- 新手频道（使用模糊匹配，避免频道号错乱）
            local id, name = FindChannelByKeyword("新手聊天")
            if button == "RightButton" then
                if not id then 
                    if JoinPermanentChannel then
                        JoinPermanentChannel("新手聊天", nil, 1, 1)
                    end
                    C_Timer.After(0.1, function()
                        local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
                        if C_ChatInfo and C_ChatInfo.AddChannelToChatWindow then
                            C_ChatInfo.AddChannelToChatWindow(chatFrame:GetID() or 1, "新手聊天")
                        end
                    end)
                    Print("已加入新手聊天频道！")
                else 
                    LeaveChannelByName(name) 
                    Print("已离开新手聊天频道！")
                end
            else
                if id and id > 0 then 
                    OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
                else 
                    Print("未加入新手聊天频道，右键点击加入！") 
                end
            end
            
        elseif cfg.isGeneral then
            -- 综合频道（动态查找，解决新手聊天占用频道1的问题）
            local id, name = FindChannelByKeyword("综合")
            if button == "RightButton" then
                -- 综合频道是本地防务频道，通常自动管理，不需要手动加入/离开
                Print("综合频道由系统自动管理")
            else
                if id and id > 0 then 
                    OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
                else 
                    Print("未找到综合频道！请确保已加入该频道。") 
                end
            end
            
        elseif cfg.isTrade then
            -- 交易频道（动态查找，避免频道号错乱）
            local id, name = FindChannelByKeyword("交易")
            if button == "RightButton" then
                if not id then 
                    -- 尝试加入
                    if JoinPermanentChannel then
                        JoinPermanentChannel("交易", nil, 1, 1)
                    end
                    C_Timer.After(0.5, function()
                        local newId, newName = FindChannelByKeyword("交易")
                        if newId then
                            local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
                            if C_ChatInfo and C_ChatInfo.AddChannelToChatWindow then
                                C_ChatInfo.AddChannelToChatWindow(chatFrame:GetID() or 1, newName)
                            end
                            Print("已加入交易频道！")
                        end
                    end)
                else 
                    LeaveChannelByName(name) 
                    Print("已离开交易频道！")
                end
            else
                if id and id > 0 then 
                    OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
                else 
                    Print("未加入交易频道，右键点击加入！") 
                end
            end
            
        elseif cfg.isLFG then
            -- 寻求组队频道（动态查找，避免频道号错乱）
            local id, name = FindChannelByKeyword("寻求组队")
            if button == "RightButton" then
                if not id then 
                    -- 尝试加入
                    if JoinPermanentChannel then
                        JoinPermanentChannel("寻求组队", nil, 1, 1)
                    end
                    C_Timer.After(0.5, function()
                        local newId, newName = FindChannelByKeyword("寻求组队")
                        if newId then
                            local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
                            if C_ChatInfo and C_ChatInfo.AddChannelToChatWindow then
                                C_ChatInfo.AddChannelToChatWindow(chatFrame:GetID() or 1, newName)
                            end
                            Print("已加入寻求组队频道！")
                        end
                    end)
                else 
                    LeaveChannelByName(name) 
                    Print("已离开寻求组队频道！")
                end
            else
                if id and id > 0 then 
                    OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
                else 
                    Print("未加入寻求组队频道，右键点击加入！") 
                end
            end
            
        elseif cfg.text == "倒" then
            -- 倒计时按钮特殊处理
            if button == "RightButton" then
                local ok, err = pcall(function()
                    if C_PartyInfo and C_PartyInfo.DoCountdown then
                        HandleCountdown(10, "Right")
                    else
                    end
                end)
                if not ok then
                    print(LNicon .. "|cff19CCF9[老农聊天条];|r 倒计时失败, " .. tostring(err))
                end
            else
                local ok, err = pcall(function()
                    if C_PartyInfo and C_PartyInfo.DoCountdown then
                        HandleCountdown(5, "Left")
                    else
                    end
                end)
                if not ok then
                    print(LNicon .. "|cff19CCF9[老农聊天条]:|r 倒计时失败, " .. tostring(err))
                end
            end
            
        elseif cfg.key == "ready" then
            -- "就"按钮：右键双击离开队伍
            if button == "RightButton" then
                local now = GetTime()
                if now - btn.lastRightClickTime <= 0.3 then
                    -- 双击检测成功，执行离开队伍
                    btn.lastRightClickTime = 0
                    if btn.rightClickTimer then
                        btn.rightClickTimer:Cancel()
                        btn.rightClickTimer = nil
                    end
                    
                    local ok, err = pcall(function()
                        if IsInGroup() then 
                            if C_PartyInfo and C_PartyInfo.LeaveParty then
                                C_PartyInfo.LeaveParty()
                            elseif LeaveParty then
                                LeaveParty()
                            else
                            end
                        else 
                            print(LNicon .. "|cff19CCF9[老农聊天条]:|r 不在队伍中！") 
                        end
                    end)
                    if not ok then
                        print(LNicon .. "|cff19CCF9[老农聊天条]:|r 离开队伍失败, " .. tostring(err))
                    end
                else
                    btn.lastRightClickTime = now
                    if btn.rightClickTimer then
                        btn.rightClickTimer:Cancel()
                    end
                    btn.rightClickTimer = C_Timer.NewTimer(0.3, function()
                        btn.lastRightClickTime = 0
                        btn.rightClickTimer = nil
                    end)
                end
            elseif button == "LeftButton" then
                -- 左键：就位确认
                if cfg.func then
                    cfg.func()
                end
            end
            
        else
            -- 普通按钮（说、喊、队、团、副、会等，保留输入文字，战斗安全）
            if button == "RightButton" and cfg.rightFunc then
                cfg.rightFunc()
            elseif cfg.func then
                cfg.func()
            elseif cfg.cmd and cfg.chatType then
                OpenChatPreserveText(cfg.cmd, cfg.chatType)
            elseif cfg.cmd then
                OpenChatPreserveText(cfg.cmd, "SAY")
            end
        end
    end)
    
    -- 拖动
    btn:SetScript("OnMouseDown", function(_, btn2)
        if btn2 == "LeftButton" and IsControlKeyDown() then
            ChannelBar:StartMoving()
            ChannelBar.isDrag = true
        end
    end)
    btn:SetScript("OnMouseUp", function(_, btn2)
        if btn2 == "LeftButton" and ChannelBar.isDrag then
            ChannelBar:StopMovingOrSizing()
            ChannelBar.isDrag = false
            GetDB().pos = {x=ChannelBar:GetLeft(), y=ChannelBar:GetBottom()}
            -- 标记位置已改变，通知聊天输入框更新位置
            GetDB().hasMoved = true
            Print("位置已保存！")
            -- 触发聊天输入框位置更新
            if _G.LNuiChat_UpdateInputPosition then
                _G.LNuiChat_UpdateInputPosition()
            end
        end
    end)
    
    return btn
end

-- 重建所有按钮
function ChannelBar:Rebuild()
    for _, btn in ipairs(activeButtons) do
        if btn then
            btn:Hide()
            btn:SetParent(nil)
        end
    end
    wipe(activeButtons)
    
    local prev = nil
    local count = 0
    local layout = GetLayout()
    
    for _, cfg in ipairs(ALL_BUTTONS) do
        if IsVisible(cfg.key) then
            local btn = CreateButton(cfg, prev)
            tinsert(activeButtons, btn)
            prev = btn
            count = count + 1
        end
    end
    
    -- 根据布局设置尺寸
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
    
    -- 重建按钮后，同步更新聊天输入框位置
    if _G.LNuiChat_UpdateInputPosition then
        _G.LNuiChat_UpdateInputPosition()
    end

    -- 无论是否开启屏蔽，都更新按钮状态，使【已屏蔽/未屏蔽】标识始终显示
    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgKey == "world" then
            self:UpdateWorldButtonVisual(btn)
            break
        end
    end
end

local channelAbbreviations = {
    ["大脚世界频道"] = "世界",
    ["综合"] = "综合",
    ["交易"] = "交易",
    ["本地防务"] = "防务",
    ["寻求组队"] = "组队",
    ["新手聊天"] = "新手",
    ["预创建队伍"] = "预建",
}
local function shortenChannelName(chatFrame, event, ...)
    local args = {...}
    for i = 1, #args do
        if type(args[i]) == "string" then
            args[i] = SafeCopy(args[i])
        end
    end
	
	local channelName = args[4] or ""
    local zoneChannelID = args[7] or 0
    local channelIndex = args[8] or 0
    local channelBaseName = args[9] or ""
	
	if worldBlockEnabled then
        if channelName:find("大脚世界频道") or channelBaseName:find("大脚世界频道") or
			channelName:find("BigFootWorldChannel") or channelBaseName:find("BigFootWorldChannel") or
			channelName:find("BigFoot") or channelBaseName:find("BigFoot") then
			return true
		end
    end
	
    for full, short in pairs(channelAbbreviations) do
        if channelName:find(full) then
            local channelLength = strlen(channelName)
			local prefix, communityChannel = channelName:match("(%d+. )(.*)");
            for index, value in pairs(chatFrame.channelList) do
				if channelLength > strlen(value) then
					if ( ((zoneChannelID > 0) and (chatFrame.zoneChannelList[index] == zoneChannelID)) or (strupper(value) == strupper(channelBaseName)) ) then
						local infoType = "CHANNEL"..channelIndex
						local info = ChatTypeInfo[infoType]
                        local color = CreateColor(info.r, info.g, info.b)
                        args[4] = prefix..C_ColorUtil.WrapTextInColor(short, color)
						break
					end
				end
			end
            break
        end
    end
	return false, unpack(args)
end

-- 初始化
ChannelBar:RegisterEvent("ADDON_LOADED")
ChannelBar:RegisterEvent("PLAYER_LOGIN")

ChannelBar:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        
        GetDB()
        
        -- 加载屏蔽状态
        if DB.worldBlockEnabled ~= nil then
            worldBlockEnabled = DB.worldBlockEnabled
        end

        -- 定位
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
        
        -- 创建按钮
        self:Rebuild()
        
        -- 应用缩放设置
        local scale = db.scale or 1
        self:SetScale(scale)
    elseif event == "PLAYER_LOGIN" then
        -- 注册需要过滤的聊天事件
        local events = {
            "CHAT_MSG_CHANNEL",      -- 公共频道 (1.综合, 2.交易等)
        }
        for _, e in ipairs(events) do
            ChatFrameUtil.AddMessageEventFilter(e, shortenChannelName)
        end
    end
end)

_G.LNuiChat = ChannelBar