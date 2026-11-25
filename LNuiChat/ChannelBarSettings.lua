local L = _G.LNuiL or function(key) return key end
local addonName = "LNuiChat"

local NAMES = {
    newbie="新", say="说", yell="喊", party="队", raid="团", instance="副", guild="会",
    general="综", lfg="寻", trade="交", world="世", ready="就", countdown="倒",
    roll="骰", copy="复", emote="表", reload="重",
    stats="属",
}

local print, format, C_Timer = print, string.format, C_Timer
local UnitName, GetRealmName = UnitName, GetRealmName
local GetCVar, SetCVar = GetCVar, SetCVar
local InterfaceOptions_AddCategory = InterfaceOptions_AddCategory
local ChatTypeInfo = ChatTypeInfo
local CreateFrame = CreateFrame
local ipairs = ipairs
local pairs = pairs
local type = type
local math = math

local LN_ICON = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r "

-- 功能门控：客户端检测与开关集中由 LNuiChatCompat 管理（详见 LNuiCompat.lua），
local Compat = _G.LNuiChatCompat
local function FeatureAvailable(featureId)
    return not Compat or Compat:IsFeatureAvailable(featureId)
end

local function Print(msg)
    print(LN_ICON .. msg)
end

local function GetGlobalDB()
    if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
    if not _G.LNuiChatDB.global then _G.LNuiChatDB.global = {} end
    return _G.LNuiChatDB.global
end

local function GetCharDB()
    if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
    local charKey = UnitName("player") .. "-" .. GetRealmName()
    if not _G.LNuiChatDB[charKey] then _G.LNuiChatDB[charKey] = {} end
    return _G.LNuiChatDB[charKey]
end

local cbRef = nil
local function GetChannelBar()
    if cbRef then return cbRef end
    cbRef = _G.ChannelBar or _G.LNuiChat
    return cbRef
end

-- 聊天记录条数统计：仅用于“立即清理聊天记录”前后对比提示，不依赖其它模块
local LOG_NON_CHAR_KEYS = { global = true, Memo = true, compat = true, buttonOrder = true }

local function CountChatLogEntries()
    local db = _G.LNuiChatDB
    if type(db) ~= "table" then return 0 end
    local total = 0
    for key, value in pairs(db) do
        if type(key) == "string" and not LOG_NON_CHAR_KEYS[key] and type(value) == "table" then
            for tabKey, tabData in pairs(value) do
                if type(tabKey) == "string" and tabKey:match("^ChatFrame%d+$") and type(tabData) == "table" then
                    total = total + #tabData
                end
            end
        end
    end
    return total
end

local function CleanChatLogs()
    local maintain = _G.LNuiChat_CL_MaintainLogs
    if type(maintain) ~= "function" then
        Print(L("|cffff0000聊天记录清理未就绪（BDChatLog 未加载）|r"))
        return
    end

    local before = CountChatLogEntries()
    local charKey = tostring(UnitName("player") or "?") .. "-" .. tostring(GetRealmName() or "?")
    local ok, err = pcall(maintain, charKey)
    if not ok then
        Print(format(L("|cffff0000清理失败：%s|r"), tostring(err)))
        return
    end

    local after = CountChatLogEntries()
    Print(format(L("清理完成：%d → %d 条，释放 %d 条"), before, after, before - after))
    if after == before then
        Print(L("当前没有可清理的记录（未超天数、未超其他角色上限）"))
    end
end

local function ResetAllChatBarSettings()
    local db = _G.LNuiChatDB
    if not db then return end

    db.global = {}

    db.pos               = nil
    db.hasMoved          = false
    db.visible           = {}
    db.iconMode          = true
    db.layout            = "horizontal"
    db.scale             = 1
    db.skinStyle         = "BLIZZARD"
    db.colorScheme       = "DEFAULT"
    db.buttonOrder       = nil
    db.altArrowMode      = true
    db.worldBlockEnabled = false
    db.inputAttachTo     = nil
end

local initConfirmFrame

local function HideInitConfirm()
    if initConfirmFrame then
        initConfirmFrame:Hide()
    end
end

local function ShowInitConfirm(onConfirm)
    if initConfirmFrame and initConfirmFrame:IsShown() then
        HideInitConfirm()
        return
    end

    if not initConfirmFrame then
        local f = CreateFrame("Frame", "LNuiChatInitConfirmFrame", UIParent, "BackdropTemplate")
        initConfirmFrame = f
        f:SetSize(440, 300)
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
        f:SetFrameStrata("DIALOG")
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        f:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 8, right = 8, top = 8, bottom = 8 },
        })
        f:SetBackdropColor(0.05, 0.05, 0.05, 1)
        f:SetBackdropBorderColor(0.8, 0.65, 0.2, 1)

        local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOP", 0, -20)
        title:SetText(L("初始化聊天条"))
        title:SetTextColor(1, 0.82, 0.2, 1)
        title:SetShadowColor(0, 0, 0, 1)
        title:SetShadowOffset(1, -1)

        local body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        body:SetPoint("TOPLEFT", 30, -55)
        body:SetPoint("BOTTOMRIGHT", -30, 70)
        body:SetJustifyH("LEFT")
        body:SetJustifyV("TOP")
        body:SetShadowColor(0, 0, 0, 1)
        body:SetShadowOffset(1, -1)
        body:SetText(
            "确定要初始化老农聊天条的所有设置吗？\n\n" ..
            "|cffffd700以下内容会恢复为默认值：|r\n" ..
            "  · 聊天条位置和大小\n" ..
            "  · 按钮显示与按钮顺序\n" ..
            "  · 图标模式 / 排列方向 / 缩放比例\n" ..
            "  · 配色方案 / 皮肤风格\n" ..
            "  · 输入框位置 / 密语粘性\n" ..
            "  · 时间戳点击复制 / 小地图按钮\n" ..
            "  · 免 ALT 键查看输入记录\n" ..
            "  · 大脚世界频道屏蔽状态\n\n" ..
            "|cff00ff00（不会影响聊天记录和备忘笔记）|r\n" ..
            "|cffff6666此操作不可撤销，是否继续？|r"
        )

        local yesBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        yesBtn:SetSize(140, 24)
        yesBtn:SetPoint("BOTTOMLEFT", 40, 25)
        yesBtn:SetText(L("确定初始化"))

        local noBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        noBtn:SetSize(140, 24)
        noBtn:SetPoint("BOTTOMRIGHT", -40, 25)
        noBtn:SetText(L("取消"))

        noBtn:SetScript("OnClick", HideInitConfirm)

        local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)
        closeBtn:SetScript("OnClick", HideInitConfirm)

        yesBtn:SetScript("OnClick", function()
            HideInitConfirm()
            if onConfirm then onConfirm() end
        end)

        tinsert(UISpecialFrames, "LNuiChatInitConfirmFrame")
    end

    initConfirmFrame:Show()
end

function _G.LNuiChatSettings_Update()
    local panel = _G.LNuiChatSettingsPanel
    if not panel or not panel.boxes then return end

    local cb = GetChannelBar()
    if not cb then return end

    local vis = cb.GetButtonVisibility and cb:GetButtonVisibility() or {}
    for key, box in pairs(panel.boxes) do
        if box and box.SetChecked then
            local v = vis[key]
            if v == nil then
                v = (key ~= "newbie" and key ~= "trade" and key ~= "lfg")
            end
            box:SetChecked(v)
        end
    end

    local globalDB = GetGlobalDB()
    local charDB = GetCharDB()

    local scheme = globalDB.colorScheme or "DEFAULT"
    if panel.colorDefault then panel.colorDefault:SetChecked(scheme == "DEFAULT") end
    if panel.colorColorful then panel.colorColorful:SetChecked(scheme == "COLORFUL") end

    if panel.whisperStickyCheck then
        panel.whisperStickyCheck:SetChecked(globalDB.whisperStickyEnabled or false)
    end

    if panel.iconModeCheck then
        local iconMode = globalDB.iconMode
        if iconMode == nil then iconMode = true end
        panel.iconModeCheck:SetChecked(iconMode)
    end

    local layout = globalDB.layout or "horizontal"
    if panel.layoutHorizontal then panel.layoutHorizontal:SetChecked(layout == "horizontal") end
    if panel.layoutVertical then panel.layoutVertical:SetChecked(layout == "vertical") end

    local skin = globalDB.skinStyle or "BLIZZARD"
    if panel.skinBlizzard then panel.skinBlizzard:SetChecked(skin == "BLIZZARD") end
    if panel.skinElvui then panel.skinElvui:SetChecked(skin == "ELVUI") end
    if panel.skinTransparent then panel.skinTransparent:SetChecked(skin == "TRANSPARENT") end
    if panel.skinDropdown then panel.skinDropdown:SetChecked(skin == "DROPDOWN") end

    if panel.inputAttachChatFrame and panel.inputAttachChannelBar then
        local attachTo = globalDB.inputAttachTo or "chatframe"
        panel.inputAttachChatFrame:SetChecked(attachTo == "chatframe")
        panel.inputAttachChannelBar:SetChecked(attachTo == "channelbar")
    end

    -- Chattynator 接管输入框位置时，本插件的输入框位置选项置灰并提示（--lnui）
    if panel.inputAttachHint then
        local external = _G.LNuiChatCompat and _G.LNuiChatCompat:IsChatFrameOwnedExternally()
        local alpha = external and 0.5 or 1
        panel.inputAttachChatFrame:SetEnabled(not external)
        panel.inputAttachChannelBar:SetEnabled(not external)
        panel.inputAttachChatFrameLabel:SetAlpha(alpha)
        panel.inputAttachChannelBarLabel:SetAlpha(alpha)
        if external then
            panel.inputAttachHint:SetText(L("提示：检测到 Chattynator，输入框位置由它接管，本项暂不生效"))
        else
            panel.inputAttachHint:SetText(L("提示：选择\"依附于聊天条\"后，输入框将跟随聊天条移动，宽度也会与聊天条保持一致"))
        end
    end

    local scale = globalDB.scale or 1
    if panel.scaleSlider then
        panel.scaleSlider:SetValue(scale)
        if panel.scaleValueLabel then
            panel.scaleValueLabel:SetText(format("%.0f", scale * 100) .. "%")
        end
    end

    if panel.timestampCopyCheck then
        local timestampCopyEnabled = false
        if FeatureAvailable("TimestampCopy") then
            timestampCopyEnabled = globalDB.timestampCopyEnabled
            if timestampCopyEnabled == nil then timestampCopyEnabled = true end
        end
        panel.timestampCopyCheck:SetChecked(timestampCopyEnabled)
    end

    if panel.minimapCheck then
        local showMinimap = globalDB.showMinimapButton
        if showMinimap == nil then showMinimap = true end
        panel.minimapCheck:SetChecked(showMinimap)
    end

    if panel.altArrowCheck then
        local altArrowEnabled = true
        if _G.LNuiChat_GetAltArrowMode then
            altArrowEnabled = _G.LNuiChat_GetAltArrowMode()
        end
        panel.altArrowCheck:SetChecked(altArrowEnabled)
    end

    if panel.glowIndicatorCheck then
        local glowEnabled = globalDB.glowIndicatorEnabled
        if glowEnabled == nil then glowEnabled = true end
        panel.glowIndicatorCheck:SetChecked(glowEnabled)
    end

    if panel.smartDefaultCheck then
        local smartDefaultEnabled = globalDB.smartDefaultEnabled
        if smartDefaultEnabled == nil then smartDefaultEnabled = true end
        panel.smartDefaultCheck:SetChecked(smartDefaultEnabled)
    end

    if panel.communityCheck then
        local communityEnabled = false
        if FeatureAvailable("CommunityButtons") then
            communityEnabled = globalDB.communityButtonsEnabled
            if communityEnabled == nil then communityEnabled = false end
        end
        panel.communityCheck:SetChecked(communityEnabled)
    end

    -- 大脚世界频道总开关（仅繁体客户端有控件）
    if panel.dajiaoCheck then
        panel.dajiaoCheck:SetChecked(globalDB.dajiaoWorldEnabled == true)
    end

    -- 未开启总开关时（繁体客户端），“世”按钮的显示项禁用，避免勾选后找不到按钮
    local worldBox = panel.boxes.world
    if worldBox then
        local worldSupported = true
        if _G.LNuiChat_IsWorldChannelSupported then
            worldSupported = _G.LNuiChat_IsWorldChannelSupported() and true or false
        end
        if worldSupported then
            worldBox:Enable()
            if worldBox.label then worldBox.label:SetAlpha(1) end
        else
            worldBox:Disable()
            worldBox:SetChecked(false)
            if worldBox.label then worldBox.label:SetAlpha(0.5) end
        end
    end
end

local function CreatePanel()
    local f = CreateFrame("Frame")
    f.name = addonName
    _G.LNuiChatSettingsPanel = f

    f:SetSize(600, 480)

    local scrollFrame = CreateFrame("ScrollFrame", "LNuiChatSettingsScrollFrame", f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -5)
    scrollFrame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -25, 5)

    local content = CreateFrame("Frame")
    content:SetSize(570, 1260)
    content:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, 0)
    scrollFrame:SetScrollChild(content)
    f.content = content
    f.boxes = {}

    local t = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t:SetPoint("TOPLEFT", 16, -16)
    t:SetText(L("|cff19CCF9[老农聊天条]:|r 设置"))

    local st = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    st:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
    st:SetText(L("1、勾选要显示的按钮（Ctrl+左键拖动移动聊天条，Ctrl+右键拖动按钮可排序）"))

    local all = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    all:SetSize(80, 22)
    all:SetPoint("TOPRIGHT", -20, -20)
    all:SetText(L("全选"))

    local none = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    none:SetSize(80, 22)
    none:SetPoint("RIGHT", all, "LEFT", -5, 0)
    none:SetText(L("全不选"))

    f:SetScript("OnShow", function()
        if f.created then
            _G.LNuiChatSettings_Update()
            return
        end

        local cb = GetChannelBar()
        if not cb then return end
        f.created = true

        local configs = cb.GetAllButtonConfigs and cb:GetAllButtonConfigs() or {}
        local y, col = -70, 0

        -- 英文客户端没有大脚世界频道：列表不显示该行，全选/全不选也不写这个键
        -- 繁体客户端保留该行，但需先在「19、大脚世界频道」中开启总开关
        local worldUnavailable = _G.LNuiChat_IsWorldChannelCapable
            and not _G.LNuiChat_IsWorldChannelCapable()

        all:SetScript("OnClick", function()
            for _, cfg in ipairs(configs) do
                if cfg.key ~= "world" or not worldUnavailable then
                    if cb.SetButtonVisible then cb:SetButtonVisible(cfg.key, true) end
                end
            end
            for _, box in pairs(f.boxes) do
                if box and box.SetChecked and box:IsEnabled() then box:SetChecked(true) end
            end
        end)

        none:SetScript("OnClick", function()
            for _, cfg in ipairs(configs) do
                if cfg.key ~= "world" or not worldUnavailable then
                    if cb.SetButtonVisible then cb:SetButtonVisible(cfg.key, false) end
                end
            end
            for _, box in pairs(f.boxes) do
                if box and box.SetChecked and box:IsEnabled() then box:SetChecked(false) end
            end
        end)

        local colWidth = 130
        local rowHeight = 26

        for _, cfg in ipairs(configs) do
            if cfg.key ~= "world" or not worldUnavailable then
                local x = 20 + col * colWidth

                local box = CreateFrame("CheckButton", "LNSet_"..cfg.key, content, "InterfaceOptionsCheckButtonTemplate")
                box:SetPoint("TOPLEFT", x, y)
                box:SetSize(22, 22)

                local lbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                lbl:SetPoint("LEFT", box, "RIGHT", 3, 0)
                lbl:SetText(L(NAMES[cfg.key] or cfg.text) .. " (" .. cfg.key .. ")")
                lbl:SetFontObject("GameFontHighlightSmall")

                box.key = cfg.key
                box.label = lbl
                box:SetScript("OnClick", function(self)
                    local checked = self:GetChecked()
                    local bar = GetChannelBar()
                    if bar and bar.SetButtonVisible then bar:SetButtonVisible(self.key, checked) end
                end)

                f.boxes[cfg.key] = box

                col = col + 1
                if col >= 4 then col = 0; y = y - rowHeight end
            end
        end

        if col > 0 then y = y - rowHeight end
        y = y - 15

        -- 频道按钮快捷键提示（--lnui）
        local hotkeyHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        hotkeyHint:SetPoint("TOPLEFT", 20, y)
        hotkeyHint:SetText(L("提示：频道按钮可绑定快捷键：ESC → 选项 → 按键设置 →「老农聊天条」独立分类"))
        y = y - 18

        -- 繁体客户端“世”按钮依赖底部第 19 项总开关，这里补一行说明，避免勾选后找不到按钮
        if _G.LNuiChat_IsTraditionalClient and _G.LNuiChat_IsTraditionalClient() then
            local worldRowHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
            worldRowHint:SetPoint("TOPLEFT", 20, y)
            worldRowHint:SetText(L("提示：“世”按钮需先在设置底部「18、大脚世界频道」中开启"))
            y = y - 18
        end

        local timestampCopyTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        timestampCopyTitle:SetPoint("TOPLEFT", 16, y)
        timestampCopyTitle:SetText(L("|cffffd7002、时间戳点击复制功能|r"))
        y = y - 25

        local globalDB = GetGlobalDB()
        if globalDB.timestampCopyEnabled == nil then globalDB.timestampCopyEnabled = true end

        local timestampCopyCheck = CreateFrame("CheckButton", "LNTimestampCopy", content, "InterfaceOptionsCheckButtonTemplate")
        timestampCopyCheck:SetPoint("TOPLEFT", 20, y)
        timestampCopyCheck:SetSize(24, 24)
        f.timestampCopyCheck = timestampCopyCheck

        local timestampCopyLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        timestampCopyLbl:SetPoint("LEFT", timestampCopyCheck, "RIGHT", 5, 0)
        timestampCopyLbl:SetText(L("启用时间戳点击复制功能"))

        timestampCopyCheck:SetChecked(globalDB.timestampCopyEnabled)

        if not FeatureAvailable("TimestampCopy") then
            timestampCopyCheck:Disable()
            timestampCopyCheck:SetChecked(false)
            timestampCopyLbl:SetText(L("启用时间戳点击复制功能（当前客户端不可用）"))
        end

        timestampCopyCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().timestampCopyEnabled = enabled
            if _G.ChatTimestampCopy then
                if enabled then _G.ChatTimestampCopy.Enable()
                else _G.ChatTimestampCopy.Disable() end
            end
            if enabled then
                local cvalue = GetCVar("showTimestamps")
                if cvalue == "none" then
                    local defaultFormat = TIMESTAMP_FORMAT_HHMM_24HR or "%H:%M"
                    SetCVar("showTimestamps", defaultFormat)
                end
                Print(L("时间戳点击复制功能已|cff00ff00启用|r！"))
            else
                Print(L("时间戳点击复制功能已|cffff0000关闭|r！"))
            end
        end)

        y = y - 25
        local timestampCopyHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        timestampCopyHint:SetPoint("TOPLEFT", 20, y)
        timestampCopyHint:SetText(L("提示：此设置对所有角色生效，关闭后时间戳将恢复为暴雪原生样式"))

        y = y - 30
        local skinTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        skinTitle:SetPoint("TOPLEFT", 16, y)
        skinTitle:SetText(L("|cffffd7003、皮肤风格|r"))
        y = y - 25

        local currentSkin = GetGlobalDB().skinStyle or "BLIZZARD"

        local blizzardBtn = CreateFrame("CheckButton", "LNSkinBlizzard", content, "InterfaceOptionsCheckButtonTemplate")
        blizzardBtn:SetPoint("TOPLEFT", 20, y)
        blizzardBtn:SetSize(24, 24)
        f.skinBlizzard = blizzardBtn

        local blizzardLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        blizzardLbl:SetPoint("LEFT", blizzardBtn, "RIGHT", 5, 0)
        blizzardLbl:SetText(L("暴雪经典"))

        local elvuiBtn = CreateFrame("CheckButton", "LNSkinElvui", content, "InterfaceOptionsCheckButtonTemplate")
        elvuiBtn:SetPoint("TOPLEFT", 220, y)
        elvuiBtn:SetSize(24, 24)
        f.skinElvui = elvuiBtn

        local elvuiLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        elvuiLbl:SetPoint("LEFT", elvuiBtn, "RIGHT", 5, 0)
        elvuiLbl:SetText(L("ELVUI扁平风格"))

        local transparentBtn = CreateFrame("CheckButton", "LNSkinTransparent", content, "InterfaceOptionsCheckButtonTemplate")
        transparentBtn:SetPoint("TOPLEFT", 20, y - 25)
        transparentBtn:SetSize(24, 24)
        f.skinTransparent = transparentBtn

        local transparentLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        transparentLbl:SetPoint("LEFT", transparentBtn, "RIGHT", 5, 0)
        transparentLbl:SetText(L("透明风格"))

        local dropdownBtn = CreateFrame("CheckButton", "LNSkinDropdown", content, "InterfaceOptionsCheckButtonTemplate")
        dropdownBtn:SetPoint("TOPLEFT", 220, y - 25)
        dropdownBtn:SetSize(24, 24)
        f.skinDropdown = dropdownBtn

        local dropdownLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        dropdownLbl:SetPoint("LEFT", dropdownBtn, "RIGHT", 5, 0)
        dropdownLbl:SetText(L("现代亮黑风格（推荐）"))

        blizzardBtn:SetChecked(currentSkin == "BLIZZARD")
        elvuiBtn:SetChecked(currentSkin == "ELVUI")
        transparentBtn:SetChecked(currentSkin == "TRANSPARENT")
        dropdownBtn:SetChecked(currentSkin == "DROPDOWN")

        local function SetSkinStyle(style, selfBtn, otherBtns)
            if selfBtn:GetChecked() then
                for _, btn in ipairs(otherBtns) do btn:SetChecked(false) end
                GetGlobalDB().skinStyle = style
                local bar = GetChannelBar()
                if bar and bar.SetSkinStyle then bar:SetSkinStyle(style) end
            else
                selfBtn:SetChecked(true)
            end
        end

        blizzardBtn:SetScript("OnClick", function(self) SetSkinStyle("BLIZZARD", self, {elvuiBtn, transparentBtn, dropdownBtn}) end)
        elvuiBtn:SetScript("OnClick", function(self) SetSkinStyle("ELVUI", self, {blizzardBtn, transparentBtn, dropdownBtn}) end)
        transparentBtn:SetScript("OnClick", function(self) SetSkinStyle("TRANSPARENT", self, {blizzardBtn, elvuiBtn, dropdownBtn}) end)
        dropdownBtn:SetScript("OnClick", function(self) SetSkinStyle("DROPDOWN", self, {blizzardBtn, elvuiBtn, transparentBtn}) end)

        y = y - 25 - 25
        local skinHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        skinHint:SetPoint("TOPLEFT", 20, y)
        skinHint:SetText(L("提示：透明风格完全隐藏背景和边框，仅显示图标/文字，悬停时有轻微高亮效果。现代亮黑风格使用现代UI纹理，悬停显示箭头指示。"))

        y = y - 30
        local layoutTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        layoutTitle:SetPoint("TOPLEFT", 16, y)
        layoutTitle:SetText(L("|cffffd7004、排列方向|r"))
        y = y - 25

        local currentLayout = GetGlobalDB().layout or "horizontal"

        local horizontalBtn = CreateFrame("CheckButton", "LNLayoutHorizontal", content, "InterfaceOptionsCheckButtonTemplate")
        horizontalBtn:SetPoint("TOPLEFT", 20, y)
        horizontalBtn:SetSize(24, 24)
        f.layoutHorizontal = horizontalBtn

        local horizontalLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        horizontalLbl:SetPoint("LEFT", horizontalBtn, "RIGHT", 5, 0)
        horizontalLbl:SetText(L("横向排列（默认）"))

        local verticalBtn = CreateFrame("CheckButton", "LNLayoutVertical", content, "InterfaceOptionsCheckButtonTemplate")
        verticalBtn:SetPoint("TOPLEFT", 220, y)
        verticalBtn:SetSize(24, 24)
        f.layoutVertical = verticalBtn

        local verticalLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        verticalLbl:SetPoint("LEFT", verticalBtn, "RIGHT", 5, 0)
        verticalLbl:SetText(L("竖向排列"))

        horizontalBtn:SetChecked(currentLayout == "horizontal")
        verticalBtn:SetChecked(currentLayout == "vertical")

        horizontalBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                verticalBtn:SetChecked(false)
                GetGlobalDB().layout = "horizontal"
                local bar = GetChannelBar()
                if bar and bar.SetLayout then bar:SetLayout("horizontal") end
            else self:SetChecked(true) end
        end)

        verticalBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                horizontalBtn:SetChecked(false)
                GetGlobalDB().layout = "vertical"
                local bar = GetChannelBar()
                if bar and bar.SetLayout then bar:SetLayout("vertical") end
            else self:SetChecked(true) end
        end)

        y = y - 25
        local layoutHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        layoutHint:SetPoint("TOPLEFT", 20, y)
        layoutHint:SetText(L("提示：竖向排列时聊天条将垂直显示，适合放在屏幕两侧"))

        y = y - 30
        local inputAttachTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        inputAttachTitle:SetPoint("TOPLEFT", 16, y)
        inputAttachTitle:SetText(L("|cffffd7005、输入框位置|r"))
        y = y - 25

        local currentAttach = GetGlobalDB().inputAttachTo or "chatframe"

        local attachChatFrameBtn = CreateFrame("CheckButton", "LNInputAttachChatFrame", content, "InterfaceOptionsCheckButtonTemplate")
        attachChatFrameBtn:SetPoint("TOPLEFT", 20, y)
        attachChatFrameBtn:SetSize(24, 24)
        f.inputAttachChatFrame = attachChatFrameBtn

        local attachChatFrameLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        attachChatFrameLbl:SetPoint("LEFT", attachChatFrameBtn, "RIGHT", 5, 0)
        attachChatFrameLbl:SetText(L("依附于聊天框（默认）"))

        local attachChannelBarBtn = CreateFrame("CheckButton", "LNInputAttachChannelBar", content, "InterfaceOptionsCheckButtonTemplate")
        attachChannelBarBtn:SetPoint("TOPLEFT", 220, y)
        attachChannelBarBtn:SetSize(24, 24)
        f.inputAttachChannelBar = attachChannelBarBtn

        local attachChannelBarLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        attachChannelBarLbl:SetPoint("LEFT", attachChannelBarBtn, "RIGHT", 5, 0)
        attachChannelBarLbl:SetText(L("依附于聊天条"))
        f.inputAttachChatFrameLabel = attachChatFrameLbl
        f.inputAttachChannelBarLabel = attachChannelBarLbl

        attachChatFrameBtn:SetChecked(currentAttach == "chatframe")
        attachChannelBarBtn:SetChecked(currentAttach == "channelbar")

        attachChatFrameBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                attachChannelBarBtn:SetChecked(false)
                GetGlobalDB().inputAttachTo = "chatframe"
                if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end
                Print(L("输入框已设置为依附于聊天框！"))
            else self:SetChecked(true) end
        end)

        attachChannelBarBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                attachChatFrameBtn:SetChecked(false)
                GetGlobalDB().inputAttachTo = "channelbar"
                if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end
                Print(L("输入框已设置为依附于聊天条！"))
            else self:SetChecked(true) end
        end)

        y = y - 25
        local inputAttachHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        inputAttachHint:SetPoint("TOPLEFT", 20, y)
        inputAttachHint:SetText(L("提示：选择\"依附于聊天条\"后，输入框将跟随聊天条移动，宽度也会与聊天条保持一致"))
        f.inputAttachHint = inputAttachHint

        y = y - 30
        local scaleTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        scaleTitle:SetPoint("TOPLEFT", 16, y)
        scaleTitle:SetText(L("|cffffd7006、聊天条缩放|r"))
        y = y - 30

        local currentScale = GetGlobalDB().scale or 1

        local scaleSlider = CreateFrame("Slider", "LNScaleSlider", content, "OptionsSliderTemplate")
        scaleSlider:SetPoint("TOPLEFT", 20, y)
        scaleSlider:SetSize(300, 20)
        scaleSlider:SetMinMaxValues(0.7, 2.0)
        scaleSlider:SetValueStep(0.1)
        scaleSlider:SetValue(currentScale)
        scaleSlider:SetObeyStepOnDrag(true)

        local sliderName = scaleSlider:GetName()
        if _G[sliderName .. "Text"] then _G[sliderName .. "Text"]:SetText("") end
        if _G[sliderName .. "Low"] then
            _G[sliderName .. "Low"]:SetText("70%")
            _G[sliderName .. "Low"]:SetPoint("BOTTOMLEFT", scaleSlider, "BOTTOMLEFT", 0, -10)
        end
        if _G[sliderName .. "High"] then
            _G[sliderName .. "High"]:SetText("200%")
            _G[sliderName .. "High"]:SetPoint("BOTTOMRIGHT", scaleSlider, "BOTTOMRIGHT", 0, -10)
        end

        local scaleValueLabel = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        scaleValueLabel:SetPoint("LEFT", scaleSlider, "RIGHT", 10, 0)
        scaleValueLabel:SetText(format("%.0f", currentScale * 100) .. "%")
        f.scaleValueLabel = scaleValueLabel

        scaleSlider:SetScript("OnValueChanged", function(self, value)
            value = math.floor(value * 10 + 0.5) / 10
            self:SetValue(value)
            if f.scaleValueLabel then f.scaleValueLabel:SetText(format("%.0f", value * 100) .. "%") end
            GetGlobalDB().scale = value
            local bar = GetChannelBar()
            if bar and bar.SetBarScale then bar:SetBarScale(value) end
        end)

        f.scaleSlider = scaleSlider

        y = y - 35
        local scaleHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        scaleHint:SetPoint("TOPLEFT", 20, y)
        scaleHint:SetText(L("提示：拖动滑块调整缩放比例（70%-200%）。建议缩放后选择\"依附于聊天条\"以同步宽度。"))

        y = y - 30
        local colorTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        colorTitle:SetPoint("TOPLEFT", 16, y)
        colorTitle:SetText(L("|cffffd7007、配色方案|r"))
        y = y - 25

        local currentScheme = GetGlobalDB().colorScheme or "DEFAULT"

        local defaultBtn = CreateFrame("CheckButton", "LNColorDefault", content, "InterfaceOptionsCheckButtonTemplate")
        defaultBtn:SetPoint("TOPLEFT", 20, y)
        defaultBtn:SetSize(24, 24)
        f.colorDefault = defaultBtn

        local defaultLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        defaultLbl:SetPoint("LEFT", defaultBtn, "RIGHT", 5, 0)
        defaultLbl:SetText(L("默认金色（推荐）"))

        local colorfulBtn = CreateFrame("CheckButton", "LNColorColorful", content, "InterfaceOptionsCheckButtonTemplate")
        colorfulBtn:SetPoint("TOPLEFT", 220, y)
        colorfulBtn:SetSize(24, 24)
        f.colorColorful = colorfulBtn

        local colorfulLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        colorfulLbl:SetPoint("LEFT", colorfulBtn, "RIGHT", 5, 0)
        colorfulLbl:SetText(L("彩色方案（各频道不同色）"))

        defaultBtn:SetChecked(currentScheme == "DEFAULT")
        colorfulBtn:SetChecked(currentScheme == "COLORFUL")

        defaultBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                colorfulBtn:SetChecked(false)
                GetGlobalDB().colorScheme = "DEFAULT"
                local bar = GetChannelBar()
                if bar and bar.UpdateColors then bar:UpdateColors() end
            else self:SetChecked(true) end
        end)

        colorfulBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                defaultBtn:SetChecked(false)
                GetGlobalDB().colorScheme = "COLORFUL"
                local bar = GetChannelBar()
                if bar and bar.UpdateColors then bar:UpdateColors() end
            else self:SetChecked(true) end
        end)

        y = y - 25
        local hint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        hint:SetPoint("TOPLEFT", 20, y)
        hint:SetText(L("提示：默认金色方案显示效果最佳，彩色方案各频道按钮显示不同颜色"))

        y = y - 30
        local whisperTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        whisperTitle:SetPoint("TOPLEFT", 16, y)
        whisperTitle:SetText(L("|cffffd7008、密语设置|r"))
        y = y - 25

        if GetGlobalDB().whisperStickyEnabled == nil then GetGlobalDB().whisperStickyEnabled = false end
        local stickyEnabled = GetGlobalDB().whisperStickyEnabled

        local stickyCheck = CreateFrame("CheckButton", "LNWhisperSticky", content, "InterfaceOptionsCheckButtonTemplate")
        stickyCheck:SetPoint("TOPLEFT", 20, y)
        stickyCheck:SetSize(24, 24)
        f.whisperStickyCheck = stickyCheck

        local stickyLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        stickyLbl:SetPoint("LEFT", stickyCheck, "RIGHT", 5, 0)
        stickyLbl:SetText(L("启用密语粘性（保持上次密语目标）"))

        stickyCheck:SetChecked(stickyEnabled)

        local function ApplyWhisperSticky(enabled)
            local sticky = enabled and 1 or 0
            if ChatTypeInfo and ChatTypeInfo["WHISPER"] then ChatTypeInfo["WHISPER"].sticky = sticky end
            if ChatTypeInfo and ChatTypeInfo["BN_WHISPER"] then ChatTypeInfo["BN_WHISPER"].sticky = sticky end
        end

        ApplyWhisperSticky(stickyEnabled)

        stickyCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().whisperStickyEnabled = enabled
            ApplyWhisperSticky(enabled)
            Print(format(L("密语粘性%s"), enabled and L("已启用!") or L("已取消!")))
        end)

        y = y - 20
        local whisperHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        whisperHint:SetPoint("TOPLEFT", 20, y)
        whisperHint:SetText(L("提示：取消粘性后，每次发送密语后输入框会自动切换回普通频道"))

        y = y - 30
        local iconModeTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        iconModeTitle:SetPoint("TOPLEFT", 16, y)
        iconModeTitle:SetText(L("|cffffd7009、显示模式设置|r"))
        y = y - 25

        local iconModeEnabled = true
        if GetGlobalDB().iconMode ~= nil then iconModeEnabled = GetGlobalDB().iconMode end

        local iconModeCheck = CreateFrame("CheckButton", "LNIconMode", content, "InterfaceOptionsCheckButtonTemplate")
        iconModeCheck:SetPoint("TOPLEFT", 20, y)
        iconModeCheck:SetSize(24, 24)
        f.iconModeCheck = iconModeCheck

        local iconModeLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        iconModeLbl:SetPoint("LEFT", iconModeCheck, "RIGHT", 5, 0)
        iconModeLbl:SetText(L("使用图标模式（推荐）"))

        iconModeCheck:SetChecked(iconModeEnabled)

        iconModeCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().iconMode = enabled
            local bar = GetChannelBar()
            if bar and bar.SetIconMode then bar:SetIconMode(enabled) end
            Print(format(L("已切换为%s"), enabled and L("图标版!") or L("纯文字版!")))
        end)

        y = y - 20
        local iconModeHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        iconModeHint:SetPoint("TOPLEFT", 20, y)
        iconModeHint:SetText(L("提示：关闭后，聊天条将显示纯文字按钮（骰、世、重等将显示为文字）"))

        y = y - 30
        local minimapTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        minimapTitle:SetPoint("TOPLEFT", 16, y)
        minimapTitle:SetText(L("|cffffd70010、小地图按钮|r"))
        y = y - 25

        local minimapCheck = CreateFrame("CheckButton", "LNMinimapBtn", content, "InterfaceOptionsCheckButtonTemplate")
        minimapCheck:SetPoint("TOPLEFT", 20, y)
        minimapCheck:SetSize(24, 24)
        f.minimapCheck = minimapCheck

        local minimapLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        minimapLbl:SetPoint("LEFT", minimapCheck, "RIGHT", 5, 0)
        minimapLbl:SetText(L("显示小地图设置按钮"))

        minimapCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().showMinimapButton = enabled
            if _G.LNuiChatMinimapBtn then
                if enabled then _G.LNuiChatMinimapBtn:Show()
                else _G.LNuiChatMinimapBtn:Hide() end
            end
            Print(format(L("小地图按钮已%s"), enabled and L("|cff00ff00显示|r") or L("|cffff0000隐藏|r")))
        end)

        y = y - 20
        local minimapHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        minimapHint:SetPoint("TOPLEFT", 20, y)
        minimapHint:SetText(L("提示：隐藏后可通过命令 /lnset 或 /lnsettings 打开设置"))

        y = y - 30
        local altArrowTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        altArrowTitle:SetPoint("TOPLEFT", 16, y)
        altArrowTitle:SetText(L("|cffffd70011、免ALT键查看输入记录|r"))
        y = y - 25

        local altArrowCheck = CreateFrame("CheckButton", "LNAltArrow", content, "InterfaceOptionsCheckButtonTemplate")
        altArrowCheck:SetPoint("TOPLEFT", 20, y)
        altArrowCheck:SetSize(24, 24)
        f.altArrowCheck = altArrowCheck

        local altArrowLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        altArrowLbl:SetPoint("LEFT", altArrowCheck, "RIGHT", 5, 0)
        altArrowLbl:SetText(L("开启免ALT键查看输入记录"))

        local altArrowEnabled = true
        if _G.LNuiChat_GetAltArrowMode then altArrowEnabled = _G.LNuiChat_GetAltArrowMode() end
        altArrowCheck:SetChecked(altArrowEnabled)

        altArrowCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            if _G.LNuiChat_SetAltArrowMode then _G.LNuiChat_SetAltArrowMode(enabled) end
            Print(format(L("免ALT键查看输入记录%s"), enabled and L("已启用!") or L("已关闭!")))
        end)

        y = y - 20
        local altArrowHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        altArrowHint:SetPoint("TOPLEFT", 20, y)
        altArrowHint:SetText(L("提示：开启后，聊天输入框无需按住Alt键即可用方向键移动光标和浏览历史记录"))

        y = y - 30
        local glowTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        glowTitle:SetPoint("TOPLEFT", 16, y)
        glowTitle:SetText(L("|cffffd70012、金色流光提示框|r"))
        y = y - 25

        if GetGlobalDB().glowIndicatorEnabled == nil then GetGlobalDB().glowIndicatorEnabled = true end

        local glowCheck = CreateFrame("CheckButton", "LNGlowIndicator", content, "InterfaceOptionsCheckButtonTemplate")
        glowCheck:SetPoint("TOPLEFT", 20, y)
        glowCheck:SetSize(24, 24)
        f.glowIndicatorCheck = glowCheck

        local glowLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        glowLbl:SetPoint("LEFT", glowCheck, "RIGHT", 5, 0)
        glowLbl:SetText(L("启用默认频道金色流光提示（默认开启）"))

        glowCheck:SetChecked(GetGlobalDB().glowIndicatorEnabled)

        glowCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().glowIndicatorEnabled = enabled
            local bar = GetChannelBar()
            if bar and bar.UpdateDefaultIndicator then bar:UpdateDefaultIndicator() end
            Print(format(L("金色流光提示框%s"), enabled and L("已|cff00ff00开启|r！") or L("已|cffff0000关闭|r！")))
        end)

        y = y - 20
        local glowHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        glowHint:SetPoint("TOPLEFT", 20, y)
        glowHint:SetText(L("提示：回车进入的默认频道按钮会以金色流光高亮，关闭后将不再显示"))

        y = y - 30
        local communityTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        communityTitle:SetPoint("TOPLEFT", 16, y)
        communityTitle:SetText(L("|cffffd70013、社区频道快捷按钮|r"))
        y = y - 25

        if GetGlobalDB().communityButtonsEnabled == nil then GetGlobalDB().communityButtonsEnabled = false end

        local communityCheck = CreateFrame("CheckButton", "LNCommunityButtons", content, "InterfaceOptionsCheckButtonTemplate")
        communityCheck:SetPoint("TOPLEFT", 20, y)
        communityCheck:SetSize(24, 24)
        f.communityCheck = communityCheck

        local communityLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        communityLbl:SetPoint("LEFT", communityCheck, "RIGHT", 5, 0)
        communityLbl:SetText(L("启用社区频道快捷按钮（默认关闭）"))

        communityCheck:SetChecked(GetGlobalDB().communityButtonsEnabled)

        if not FeatureAvailable("CommunityButtons") then
            communityCheck:Disable()
            communityCheck:SetChecked(false)
            communityLbl:SetText(L("启用社区频道快捷按钮（当前客户端不可用）"))
        end

        communityCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().communityButtonsEnabled = enabled
            local bar = GetChannelBar()
            if bar and bar.Rebuild then bar:Rebuild() end
            Print(format(L("社区频道快捷按钮%s"), enabled and L("已|cff00ff00开启|r！") or L("已|cffff0000关闭|r！")))
        end)

        y = y - 20
        local communityHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        communityHint:SetPoint("TOPLEFT", 20, y)
        communityHint:SetText(L("提示：开启后，聊天条将显示已加入社区频道的快捷按钮"))

        y = y - 30
        local smartDefaultTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        smartDefaultTitle:SetPoint("TOPLEFT", 16, y)
        smartDefaultTitle:SetText(L("|cffffd70014、自动切换频道|r"))
        y = y - 25

        if GetGlobalDB().smartDefaultEnabled == nil then GetGlobalDB().smartDefaultEnabled = true end

        local smartDefaultCheck = CreateFrame("CheckButton", "LNSmartDefault", content, "InterfaceOptionsCheckButtonTemplate")
        smartDefaultCheck:SetPoint("TOPLEFT", 20, y)
        smartDefaultCheck:SetSize(24, 24)
        f.smartDefaultCheck = smartDefaultCheck

        local smartDefaultLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        smartDefaultLbl:SetPoint("LEFT", smartDefaultCheck, "RIGHT", 5, 0)
        smartDefaultLbl:SetText(L("启用自动切换频道（默认开启）"))

        smartDefaultCheck:SetChecked(GetGlobalDB().smartDefaultEnabled)

        smartDefaultCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            GetGlobalDB().smartDefaultEnabled = enabled
            if _G.LNuiChat_OnSmartDefaultToggled then
                _G.LNuiChat_OnSmartDefaultToggled(enabled)
            end
            Print(format(L("自动切换频道%s"), enabled and L("已|cff00ff00开启|r！") or L("已|cffff0000关闭|r！")))
        end)

        y = y - 20
        local smartDefaultHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        smartDefaultHint:SetPoint("TOPLEFT", 20, y)
        smartDefaultHint:SetText(L("提示：关闭后，按回车打开聊天框将不再自动切换到记忆频道/小队/团队"))

        y = y - 30
        local logTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        logTitle:SetPoint("TOPLEFT", 16, y)
        logTitle:SetText(L("|cffffd70015、聊天记录保留|r"))
        y = y - 30

        local logCfg = _G.LNuiChat_CL_Config
        local keepDays = logCfg and tonumber(logCfg.LogKeepDays) or 30
        local keepDaysText = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        keepDaysText:SetPoint("TOPLEFT", 200, y + 4)
        keepDaysText:SetText(keepDays > 0 and format(L("%d 天"), keepDays) or L("不清理"))

        local keepDaysSlider = CreateFrame("Slider", "LNLogKeepDaysSlider", content, "OptionsSliderTemplate")
        keepDaysSlider:SetPoint("TOPLEFT", 20, y)
        keepDaysSlider:SetSize(160, 16)
        keepDaysSlider:SetMinMaxValues(0, 180)
        keepDaysSlider:SetValueStep(30)
        keepDaysSlider:SetObeyStepOnDrag(true)
        keepDaysSlider:SetValue(keepDays)

        local keepDaysName = keepDaysSlider:GetName()
        if _G[keepDaysName .. "Low"] then _G[keepDaysName .. "Low"]:SetText("0") end
        if _G[keepDaysName .. "High"] then _G[keepDaysName .. "High"]:SetText("180") end

        keepDaysSlider:SetScript("OnValueChanged", function(self, value)
            value = math.floor(((tonumber(value) or 0) / 30) + 0.5) * 30
            keepDaysText:SetText(value > 0 and format(L("%d 天"), value) or L("不清理"))
            if logCfg and _G.LNuiChatDB then
                if not _G.LNuiChatDB.global then _G.LNuiChatDB.global = {} end
                _G.LNuiChatDB.global.logKeepDays = value
                logCfg.LogKeepDays = value
            end
        end)

        y = y - 24
        local logHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        logHint:SetPoint("TOPLEFT", 20, y)
        logHint:SetText(L("提示：超出保留天数的聊天记录在下次登录时清理；其他角色的记录每窗口最多保留 200 条"))

        y = y - 25
        local cleanLogBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        cleanLogBtn:SetSize(160, 22)
        cleanLogBtn:SetPoint("TOPLEFT", 20, y)
        cleanLogBtn:SetText(L("立即清理聊天记录"))
        cleanLogBtn:SetScript("OnClick", function()
            CleanChatLogs()
        end)

        y = y - 22
        local cleanLogHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        cleanLogHint:SetPoint("TOPLEFT", 20, y)
        cleanLogHint:SetText(L("提示：按当前保留规则立即清理一次，并在聊天框提示释放了多少条"))

        y = y - 30
        local resetOrderTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        resetOrderTitle:SetPoint("TOPLEFT", 16, y)
        resetOrderTitle:SetText(L("|cffffd70016、重置按钮顺序|r"))
        y = y - 25

        local resetOrderBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        resetOrderBtn:SetSize(120, 22)
        resetOrderBtn:SetPoint("TOPLEFT", 20, y)
        resetOrderBtn:SetText(L("重置按钮顺序"))

        resetOrderBtn:SetScript("OnClick", function()
            if _G.LNuiChatDB then
                _G.LNuiChatDB.buttonOrder = nil
            end
            local bar = GetChannelBar()
            if bar and bar.Rebuild then
                bar:Rebuild()
            end
            Print(L("按钮顺序已|cff00ff00重置|r为默认顺序！"))
        end)

        y = y - 25
        local resetOrderHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        resetOrderHint:SetPoint("TOPLEFT", 20, y)
        resetOrderHint:SetText(L("提示：按住 Ctrl + 鼠标右键拖动按钮即可排序，点击此按钮可恢复默认顺序"))

        y = y - 30
        local initTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        initTitle:SetPoint("TOPLEFT", 16, y)
        initTitle:SetText(L("|cffffd70017、初始化聊天条|r"))
        y = y - 25

        local initBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        initBtn:SetSize(160, 22)
        initBtn:SetPoint("TOPLEFT", 20, y)
        initBtn:SetText(L("初始化聊天条"))

        initBtn:SetScript("OnClick", function()
            ShowInitConfirm(function()
                ResetAllChatBarSettings()
                ReloadUI()
            end)
        end)

        y = y - 25
        local initHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        initHint:SetPoint("TOPLEFT", 20, y)
        initHint:SetText(L("提示：将老农聊天条的全部设置恢复为默认值（不影响聊天记录和备忘录）"))

        -- 仅繁体客户端显示：大脚世界频道总开关
        if _G.LNuiChat_IsTraditionalClient and _G.LNuiChat_IsTraditionalClient() then
            y = y - 30
            local dajiaoTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            dajiaoTitle:SetPoint("TOPLEFT", 16, y)
            dajiaoTitle:SetText(L("|cffffd70018、大脚世界频道（繁体客户端）|r"))
            y = y - 25

            local dajiaoCheck = CreateFrame("CheckButton", "LNDajiaoWorldCheck", content, "InterfaceOptionsCheckButtonTemplate")
            dajiaoCheck:SetPoint("TOPLEFT", 20, y)
            dajiaoCheck:SetSize(24, 24)
            f.dajiaoCheck = dajiaoCheck

            local dajiaoLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            dajiaoLbl:SetPoint("LEFT", dajiaoCheck, "RIGHT", 5, 0)
            dajiaoLbl:SetText(L("开启大脚世界频道（自动加入并显示“世”按钮）"))

            dajiaoCheck:SetChecked(GetGlobalDB().dajiaoWorldEnabled == true)
            dajiaoCheck:SetScript("OnClick", function(self)
                local enabled = self:GetChecked()
                GetGlobalDB().dajiaoWorldEnabled = enabled
                if _G.LNuiChat_SetDajiaoWorldEnabled then
                    _G.LNuiChat_SetDajiaoWorldEnabled(enabled)
                end
                _G.LNuiChatSettings_Update()
            end)

            y = y - 22
            local dajiaoHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
            dajiaoHint:SetPoint("TOPLEFT", 20, y)
            dajiaoHint:SetText(L("提示：频道名固定为简体“大脚世界频道”，加入后聊天条显示“世”按钮，可用 Tab 循环切换"))
        end

        content:SetHeight(math.max(1260, -y + 30))
        _G.LNuiChatSettings_Update()
    end)

    return f
end

local function CreateMinimapButton()
    if _G.LNuiChatMinimapBtn then return end

    local btn = CreateFrame("Button", "LNuiChatMinimapBtn", Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 2)
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(25, 25)
    bg:SetPoint("CENTER", 0, 0)
    bg:SetVertexColor(0, 0, 0, 0.6)

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(54, 54)
    border:SetPoint("CENTER", 11, -12)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface/AddOns/LNuiChat/Media/LNuiChat")
    icon:SetSize(22, 22)
    icon:SetPoint("CENTER", 0, -2)
    btn.icon = icon

    local function UpdatePosition()
        local db = GetGlobalDB()
        local angle = db.minimapAngle or 0.5
        local radius = Minimap:GetWidth() / 2
        local x = math.cos(angle) * radius
        local y = math.sin(angle) * radius
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
    end

    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = UIParent:GetEffectiveScale()
            local dx = (cx / scale) - mx
            local dy = (cy / scale) - my
            local angle = math.atan2(dy, dx)
            GetGlobalDB().minimapAngle = angle
            UpdatePosition()
        end)
    end)
    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            if _G.LNuiChatSettingsCategory and Settings and Settings.OpenToCategory then
                Settings.OpenToCategory(_G.LNuiChatSettingsCategory)
            elseif _G.LNuiChatSettingsPanel and InterfaceOptionsFrame_OpenToCategory then
                InterfaceOptionsFrame_OpenToCategory(_G.LNuiChatSettingsPanel)
            end
        end
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L("|TInterface/AddOns/LNuiChat/Media/LNuiChat:16|t |cff19CCF9老农聊天条|r"))
        GameTooltip:AddLine(L("左键：打开设置界面"), 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine(L("拖拽：移动按钮位置"), 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    UpdatePosition()
end

local function Init()
    if _G.LNuiChat_SettingsDone then return end
    _G.LNuiChat_SettingsDone = true

    if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
    if not _G.LNuiChatDB.global then _G.LNuiChatDB.global = {} end

    local globalDB = _G.LNuiChatDB.global

    if globalDB.colorScheme == nil then globalDB.colorScheme = "DEFAULT" end
    if globalDB.whisperStickyEnabled == nil then globalDB.whisperStickyEnabled = false end
    if globalDB.iconMode == nil then globalDB.iconMode = true end
    if globalDB.layout == nil then globalDB.layout = "horizontal" end
    if globalDB.skinStyle == nil then globalDB.skinStyle = "BLIZZARD" end
    if globalDB.inputAttachTo == nil then globalDB.inputAttachTo = "chatframe" end
    if globalDB.scale == nil then globalDB.scale = 1 end
    if globalDB.timestampCopyEnabled == nil then globalDB.timestampCopyEnabled = true end
    if globalDB.showMinimapButton == nil then globalDB.showMinimapButton = true end
    if globalDB.smartDefaultEnabled == nil then globalDB.smartDefaultEnabled = true end
    if globalDB.minimapAngle == nil then globalDB.minimapAngle = 0.5 end
    if _G.LNuiChatDB.altArrowMode == nil then _G.LNuiChatDB.altArrowMode = true end

    local panel = CreatePanel()
    local categoryID = addonName

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local cat = Settings.RegisterCanvasLayoutCategory(panel, addonName)
        Settings.RegisterAddOnCategory(cat)
        _G.LNuiChatSettingsCategory = cat.ID
        if _G.U1CfgFrames then _G.U1CfgFrames[addonName] = cat end
    else
        InterfaceOptions_AddCategory(panel)
        _G.LNuiChatSettingsPanel = panel
    end

    _G.U1GetSettingCategoryIDByName = _G.U1GetSettingCategoryIDByName or function(name)
        if name == addonName then return _G.LNuiChatSettingsCategory or categoryID end
        return nil
    end

    CreateMinimapButton()
    if globalDB.showMinimapButton == false and _G.LNuiChatMinimapBtn then
        _G.LNuiChatMinimapBtn:Hide()
    end

    SLASH_LNUISET1 = "/lnset"
    SLASH_LNUISET2 = "/lnsettings"
    SlashCmdList["LNUISET"] = function()
        if _G.LNuiChatSettingsCategory and Settings and Settings.OpenToCategory then
            Settings.OpenToCategory(_G.LNuiChatSettingsCategory)
        elseif _G.LNuiChatSettingsPanel and InterfaceOptionsFrame_OpenToCategory then
            InterfaceOptionsFrame_OpenToCategory(_G.LNuiChatSettingsPanel)
        end
    end
end

local initFrame = _G.LNuiChat_SettingsInitFrame or CreateFrame("Frame")
_G.LNuiChat_SettingsInitFrame = initFrame
if not initFrame.lnuiRegistered then
    initFrame.lnuiRegistered = true
    initFrame:RegisterEvent("PLAYER_LOGIN")
    initFrame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_LOGIN" then
            Init()
            self:UnregisterEvent("PLAYER_LOGIN")
            self:SetScript("OnEvent", nil)
        end
    end)
end