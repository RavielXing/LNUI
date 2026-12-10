local addonName = ...
local addon = CreateFrame("Frame")
local BUTTON_SIZE = 48
local BUTTON_GAP = 6
local GROUP_SPACER = 14
local PAD_X = 9
local PAD_Y = 7
local CONTAINER_WIDTH = BUTTON_SIZE + 18
local MAX_SLOTS = 5
local defaults = {
    showArchaeology = false,
    showFishing = true,
    showCooking = true,
    showSkillLevel = false,
    offsetX = -1,
    offsetY = -74,
    scale = 1,
}
local SECONDARY_KEYS = {
    [3] = "showArchaeology",
    [4] = "showFishing",
    [5] = "showCooking",
}

local function EnsureDB()

    if type(ProfessionSideTabsDB) ~= "table" then
        ProfessionSideTabsDB = {}
    end

    for key, value in pairs(defaults) do
        if ProfessionSideTabsDB[key] == nil then
            ProfessionSideTabsDB[key] = value
        end
    end
end

local localeStrings = {
    enUS = {
        skill = "Skill",
        click = "Click to open",
        current = " |cff1eff00(current)|r",
        shown = "%s shown",
        hidden = "%s hidden",
        allShown = "all secondary professions shown",
        allHidden = "all secondary professions hidden",
        badArg = "usage: /pst %s show|hide",
        badPos = "usage: /pst pos <x> <y>",
        badScale = "usage: /pst scale <0.5-2>",
        resetDone = "position and scale reset",
        helpTitle = "commands:",
        help = {
            "/pst archy|fishing|cooking show|hide",
            "/pst secondary show|hide",
            "/pst level show|hide",
            "/pst pos <x> <y>",
            "/pst scale <0.5-2>",
            "/pst reset",
        },
    },
    zhCN = {
        skill = "技能",
        click = "点击打开",
        current = " |cff1eff00(当前)|r",
        shown = "%s 已显示",
        hidden = "%s 已隐藏",
        allShown = "所有次要专业已显示",
        allHidden = "所有次要专业已隐藏",
        badArg = "用法：/pst %s show|hide",
        badPos = "用法：/pst pos <x> <y>",
        badScale = "用法：/pst scale <0.5-2>",
        resetDone = "位置与缩放已重置",
        helpTitle = "命令：",
        help = {
            "/pst archy|fishing|cooking show|hide",
            "/pst secondary show|hide",
            "/pst level show|hide",
            "/pst pos <x> <y>",
            "/pst scale <0.5-2>",
            "/pst reset",
        },
    },
    zhTW = {
        skill = "技能",
        click = "點擊打開",
        current = " |cff1eff00(目前)|r",
        shown = "%s 已顯示",
        hidden = "%s 已隱藏",
        allShown = "所有次要專業已顯示",
        allHidden = "所有次要專業已隱藏",
        badArg = "用法：/pst %s show|hide",
        badPos = "用法：/pst pos <x> <y>",
        badScale = "用法：/pst scale <0.5-2>",
        resetDone = "位置與縮放已重置",
        helpTitle = "指令：",
        help = {
            "/pst archy|fishing|cooking show|hide",
            "/pst secondary show|hide",
            "/pst level show|hide",
            "/pst pos <x> <y>",
            "/pst scale <0.5-2>",
            "/pst reset",
        },
    },
}
local L = setmetatable(localeStrings[GetLocale()] or {}, { __index = localeStrings.enUS })
local container
local buttons = {}
local professionSlots = {}
local cacheDirty = true
local hooked = false

local function Print(text)
    print(("|cff00ff98PST|r %s"):format(text))
end

local function IsSlotEnabled(slot)
    local key = SECONDARY_KEYS[slot]

    return key == nil or ProfessionSideTabsDB[key] ~= false
end

local function SetSlotEnabled(slot, value)
    local key = SECONDARY_KEYS[slot]

    if key then
        ProfessionSideTabsDB[key] = value and true or false
    end
end

local function RefreshProfessions()
    wipe(professionSlots)
    cacheDirty = false

    if type(GetProfessions) ~= "function" or type(GetProfessionInfo) ~= "function" then
        return
    end

    local indices = {}
    local first = GetProfessions()
    -- 兼容 GetProfessions 返回多返回值或返回表两种形态
    if type(first) == "table" then
        for slot, index in ipairs(first) do
            indices[slot] = index
        end
    else
        for slot = 1, 6 do
            indices[slot] = select(slot, GetProfessions())
        end
    end

    for slot = 1, MAX_SLOTS do
        local index = indices[slot]

        if index then
            local name, icon, level, maxLevel, _, _, skillLine, modifier = GetProfessionInfo(index)

            if skillLine then
                professionSlots[slot] = {
                    slot = slot,
                    name = name,
                    icon = icon,
                    level = level,
                    maxLevel = maxLevel,
                    skillLine = skillLine,
                    modifier = modifier or 0,
                }
            end
        end
    end
end

local function GetCurrentSkillLine()
    local api = C_TradeSkillUI

    if not api or not api.GetBaseProfessionInfo then
        return nil
    end

    local info = api.GetBaseProfessionInfo()

    if info then
        return info.professionID or info.skillLineID
    end

    return nil
end

local function UpdateButtonTooltip(button)
    local data = button.professionData

    if not data then
        return
    end

    local title = data.name or UNKNOWN

    if data.skillLine == GetCurrentSkillLine() then
        title = title .. L.current
    end

    GameTooltip:SetOwner(button, "ANCHOR_RIGHT", 12, 0)
    GameTooltip:AddLine(title, 1, 0.82, 0)

    if data.level and data.maxLevel then
        local text = ("%s: %d/%d"):format(L.skill, data.level, data.maxLevel)

        if data.modifier > 0 then
            text = text .. (" |cff20ff20(+%d)|r"):format(data.modifier)
        elseif data.modifier < 0 then
            text = text .. (" |cffff4040(%d)|r"):format(data.modifier)
        end

        GameTooltip:AddLine(text, 1, 1, 1)
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.click, 0, 1, 0)
    GameTooltip:Show()
end

local function UpdateButtonState(button, isSelected)

    if isSelected then
        button.selectedGlow:Show()
    else
        button.selectedGlow:Hide()
    end

    button.leftFlair:SetAlpha(isSelected and 1 or 0.35)
    button.icon:SetDesaturated(not isSelected)
    button.icon:SetAlpha(isSelected and 1 or 0.92)
end

local function UpdateLevelText(button)
    local data = button.professionData

    if not ProfessionSideTabsDB.showSkillLevel or not data or not data.level then
        button.levelText:Hide()

        return
    end

    if data.maxLevel and data.level >= data.maxLevel then
        button.levelText:SetTextColor(0.2, 1, 0.2)
    else
        button.levelText:SetTextColor(1, 0.92, 0.4)
    end

    button.levelText:SetText(data.level)
    button.levelText:Show()
end

local function CreateTabButton(parent)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.10, 0.09, 0.08, 0.95)
    button.bg = bg
    local border = button:CreateTexture(nil, "BORDER")
    border:SetAllPoints()
    border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    button.border = border
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 5, -5)
    icon:SetPoint("BOTTOMRIGHT", -5, 5)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.icon = icon
    local levelText = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    levelText:SetPoint("BOTTOMRIGHT", -6, 6)
    levelText:SetJustifyH("RIGHT")
    levelText:Hide()
    button.levelText = levelText
    local hoverGlow = button:CreateTexture(nil, "OVERLAY")
    hoverGlow:SetAllPoints()
    hoverGlow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    hoverGlow:SetBlendMode("ADD")
    hoverGlow:SetAlpha(0.55)
    hoverGlow:Hide()
    button.hoverGlow = hoverGlow
    local selectedGlow = button:CreateTexture(nil, "OVERLAY")
    selectedGlow:SetTexture("Interface\\Buttons\\CheckButtonGlow")
    selectedGlow:SetBlendMode("ADD")
    selectedGlow:SetAlpha(0.85)
    selectedGlow:SetPoint("TOPLEFT", icon, -20, 20)
    selectedGlow:SetPoint("BOTTOMRIGHT", icon, 20, -20)
    selectedGlow:Hide()
    button.selectedGlow = selectedGlow
    local leftFlair = button:CreateTexture(nil, "OVERLAY")
    leftFlair:SetWidth(10)
    leftFlair:SetPoint("TOPLEFT", -4, 0)
    leftFlair:SetPoint("BOTTOMLEFT", -4, 0)
    leftFlair:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    leftFlair:SetTexCoord(0.05, 0.18, 0.2, 0.8)
    leftFlair:SetBlendMode("ADD")
    leftFlair:SetAlpha(0.35)
    button.leftFlair = leftFlair
    local pushedShade = button:CreateTexture(nil, "OVERLAY")
    pushedShade:SetAllPoints()
    pushedShade:SetColorTexture(0, 0, 0, 0.2)
    pushedShade:Hide()
    button.pushedShade = pushedShade
    button:SetScript("OnClick", function(self)
        local data = self.professionData

        if not data or not C_TradeSkillUI or not C_TradeSkillUI.OpenTradeSkill then
            return
        end

        C_TradeSkillUI.OpenTradeSkill(data.skillLine)

        for slot = 1, MAX_SLOTS do
            local other = buttons[slot]

            if other and other.professionData then
                UpdateButtonState(other, other.professionData.skillLine == data.skillLine)
            end
        end
    end)

    button:SetScript("OnEnter", function(self)

        if not self.professionData then
            return
        end

        self.hoverGlow:Show()
        UpdateButtonTooltip(self)
    end)

    button:SetScript("OnLeave", function(self)
        self.hoverGlow:Hide()
        GameTooltip:Hide()
    end)

    button:SetScript("OnMouseDown", function(self)
        self.pushedShade:Show()
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", 6, -6)
        self.icon:SetPoint("BOTTOMRIGHT", -4, 4)
    end)

    button:SetScript("OnMouseUp", function(self)
        self.pushedShade:Hide()
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", 5, -5)
        self.icon:SetPoint("BOTTOMRIGHT", -5, 5)
    end)

    return button
end

local function EnsureUI()

    if container or not ProfessionsFrame then
        return
    end

    EnsureDB()
    container = CreateFrame("Frame", nil, ProfessionsFrame)
    container:SetSize(CONTAINER_WIDTH, BUTTON_SIZE)
    container:SetPoint(
        "TOPLEFT",
        ProfessionsFrame,
        "TOPRIGHT",
        ProfessionSideTabsDB.offsetX,
        ProfessionSideTabsDB.offsetY
    )

    container:SetScale(ProfessionSideTabsDB.scale)
    container.bg = container:CreateTexture(nil, "BACKGROUND")
    container.bg:SetAllPoints()
    container.bg:SetColorTexture(0.14, 0.12, 0.10, 0.94)
    container.top = container:CreateTexture(nil, "BORDER")
    container.top:SetPoint("TOPLEFT")
    container.top:SetPoint("TOPRIGHT")
    container.top:SetHeight(2)
    container.top:SetColorTexture(0.6, 0.6, 0.6, 0.8)
    container.right = container:CreateTexture(nil, "BORDER")
    container.right:SetPoint("TOPRIGHT")
    container.right:SetPoint("BOTTOMRIGHT")
    container.right:SetWidth(2)
    container.right:SetColorTexture(0.6, 0.6, 0.6, 0.8)
    container.bottom = container:CreateTexture(nil, "BORDER")
    container.bottom:SetPoint("BOTTOMLEFT")
    container.bottom:SetPoint("BOTTOMRIGHT")
    container.bottom:SetHeight(2)
    container.bottom:SetColorTexture(0.6, 0.6, 0.6, 0.8)
    container.divider = container:CreateTexture(nil, "ARTWORK")
    container.divider:SetHeight(8)
    container.divider:SetTexture("Interface\\Common\\UI-TooltipDivider-Transparent")
    container.divider:SetAlpha(0.9)
    container.divider:Hide()

    for slot = 1, MAX_SLOTS do
        buttons[slot] = CreateTabButton(container)
    end

    container:Hide()
end

local function ApplyAnchor()

    if not container then
        return
    end

    container:ClearAllPoints()
    container:SetPoint(
        "TOPLEFT",
        ProfessionsFrame,
        "TOPRIGHT",
        ProfessionSideTabsDB.offsetX,
        ProfessionSideTabsDB.offsetY
    )

    container:SetScale(ProfessionSideTabsDB.scale)
end

local function LayoutButtons()

    if not container then
        return
    end

    local visible = {}

    for slot = 1, MAX_SLOTS do
        local button = buttons[slot]

        if button and button:IsShown() then
            visible[#visible + 1] = slot
        end
    end

    local key = table.concat(visible, ",")

    if container.layoutKey == key then
        return
    end

    container.layoutKey = key
    container.divider:Hide()
    local lastPrimary
    local hasSecondary = false

    for _, slot in ipairs(visible) do
        if slot <= 2 then
            lastPrimary = slot
        else
            hasSecondary = true
        end
    end

    local dividerAfter = (lastPrimary and hasSecondary) and lastPrimary or nil
    local y = 0

    for _, slot in ipairs(visible) do
        local button = buttons[slot]
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", container, "TOPLEFT", PAD_X, -PAD_Y - y)
        y = y + BUTTON_SIZE + BUTTON_GAP

        if slot == dividerAfter then
            container.divider:ClearAllPoints()
            container.divider:SetPoint("TOPLEFT", container, "TOPLEFT", PAD_X - 1, -y - 4)
            container.divider:SetPoint("TOPRIGHT", container, "TOPRIGHT", -(PAD_X - 1), -y - 4)
            container.divider:Show()
            y = y + GROUP_SPACER
        end
    end

    container:SetHeight(y - BUTTON_GAP + PAD_Y * 2)
end

local function UpdateButtons()
    EnsureDB()
    EnsureUI()

    if not container then
        return
    end

    if not ProfessionsFrame:IsShown() then
        container:Hide()

        return
    end

    if cacheDirty then
        RefreshProfessions()
    end

    local currentSkillLine = GetCurrentSkillLine()
    local visible = {}
    local count = 0

    for slot = 1, MAX_SLOTS do
        if IsSlotEnabled(slot) and professionSlots[slot] then
            visible[slot] = true
            count = count + 1
        end
    end

    local anyVisible = count > 1

    for slot = 1, MAX_SLOTS do
        local button = buttons[slot]
        local data = anyVisible and visible[slot] and professionSlots[slot] or nil

        if data then
            button.professionData = data
            button.icon:SetTexture(data.icon or QUESTION_MARK_ICON)
            button:Show()
            UpdateButtonState(button, currentSkillLine and currentSkillLine == data.skillLine)
            UpdateLevelText(button)
        else
            button.professionData = nil
            button.hoverGlow:Hide()
            button:Hide()
        end
    end

    LayoutButtons()
    container:SetShown(anyVisible)
end

local function OnProfessionWindowShown()
    UpdateButtons()
end

local function OnProfessionWindowHidden()

    if container then
        container:Hide()
    end
end

local function TryHookProfessionFrame()

    if hooked or not ProfessionsFrame then
        return
    end

    EnsureUI()
    ProfessionsFrame:HookScript("OnShow", OnProfessionWindowShown)
    ProfessionsFrame:HookScript("OnHide", OnProfessionWindowHidden)
    hooked = true
end

local function MarkDirty()
    cacheDirty = true
end

addon:SetScript("OnEvent", function(_, event, arg1)

    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        EnsureDB()
        TryHookProfessionFrame()
        MarkDirty()

        return
    end

    if event == "TRADE_SKILL_SHOW" then
        TryHookProfessionFrame()
        MarkDirty()
        UpdateButtons()

        return
    end

    if event == "TRADE_SKILL_CLOSE" then
        OnProfessionWindowHidden()

        return
    end

    if event == "ADDON_LOADED" then
        if arg1 == "Blizzard_Professions" or arg1 == "Blizzard_ProfessionsFrame" then
            TryHookProfessionFrame()
        end

        return
    end

    if event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_NAME_UPDATE" then
        MarkDirty()
        UpdateButtons()

        return
    end

    MarkDirty()
    UpdateButtons()
end)

local EVENTS = {
    "PLAYER_LOGIN",
    "PLAYER_ENTERING_WORLD",
    "ADDON_LOADED",
    "TRADE_SKILL_SHOW",
    "TRADE_SKILL_CLOSE",
    "TRADE_SKILL_LIST_UPDATE",
    "TRADE_SKILL_NAME_UPDATE",
    "SKILL_LINES_CHANGED",
    "SPELLS_CHANGED",
    "CHAT_MSG_SKILL",
}
-- 事件名随版本变更，注册前过滤掉当前客户端不存在的，避免主块中断
for _, event in ipairs(EVENTS) do
    if not C_EventUtils or not C_EventUtils.IsEventValid or C_EventUtils.IsEventValid(event) then
        addon:RegisterEvent(event)
    end
end

SLASH_PROFESSIONSIDETABS1 = "/pst"
local SLOT_ALIASES = {
    archy = 3,
    arch = 3,
    archaeology = 3,
    fishing = 4,
    cooking = 5,
}

SlashCmdList["PROFESSIONSIDETABS"] = function(msg)
    EnsureDB()
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    local slot = SLOT_ALIASES[cmd]

    if slot then
        if arg == "show" or arg == "hide" then
            SetSlotEnabled(slot, arg == "show")
            UpdateButtons()
            Print(L[arg == "show" and "shown" or "hidden"]:format((professionSlots[slot] and professionSlots[slot].name) or cmd))
        else
            Print(L.badArg:format(cmd))
        end

        return
    end

    if cmd == "secondary" then
        if arg == "show" or arg == "hide" then
            for slotIndex = 3, 5 do
                SetSlotEnabled(slotIndex, arg == "show")
            end

            UpdateButtons()
            Print(arg == "show" and L.allShown or L.allHidden)
        else
            Print(L.badArg:format("secondary"))
        end

        return
    end

    if cmd == "level" then
        if arg == "show" or arg == "hide" then
            ProfessionSideTabsDB.showSkillLevel = arg == "show"
            UpdateButtons()
        else
            Print(L.badArg:format("level"))
        end

        return
    end

    if cmd == "pos" then
        local xText, yText = arg:match("(%S+)%s*(%S*)")
        local x = tonumber(xText)
        local y = tonumber(yText)

        if not x or (yText ~= "" and not y) then
            Print(L.badPos)

            return
        end

        ProfessionSideTabsDB.offsetX = x

        if y then
            ProfessionSideTabsDB.offsetY = y
        end

        ApplyAnchor()

        return
    end

    if cmd == "scale" then
        local value = tonumber(arg)

        if not value or value < 0.5 or value > 2 then
            Print(L.badScale)

            return
        end

        ProfessionSideTabsDB.scale = value
        ApplyAnchor()

        return
    end

    if cmd == "reset" then
        ProfessionSideTabsDB.offsetX = defaults.offsetX
        ProfessionSideTabsDB.offsetY = defaults.offsetY
        ProfessionSideTabsDB.scale = defaults.scale
        ApplyAnchor()
        Print(L.resetDone)

        return
    end

    Print(L.helpTitle)

    for _, line in ipairs(L.help) do
        print("  " .. line)
    end
end
