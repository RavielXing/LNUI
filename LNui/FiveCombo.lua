U1PLUG["FiveCombo"] = function()
--------------------------------------------------------------------------------
-- FiveCombo.lua
-- 作者：盒子哥
-- 日期：2012-05-07
-- 描述：盗贼、德鲁伊的5星技能提示
-- 版权所有（c）多玩游戏网
-- 优化更新：2024-05-20
--------------------------------------------------------------------------------
local _, class = UnitClass("player")
if not (class == "ROGUE" or class == "DRUID") then return end

local OverlayedSpellIDs = {
    -- 盗贼技能
    ROGUE = {
        2098,       -- 斩击
        315496,     -- 切割
        196819,     -- 刺骨
        -- 狂徒
        408,        -- 肾击
        315341,     -- 正中眉心
        -- 奇袭
        1943,       -- 割裂
        32645,      -- 毒伤
        121411,     -- 猩红风暴
        -- 敏锐
        319175,     -- 黑火药
        280719,     -- 影分身
    },
    -- 德鲁伊技能
    DRUID = {
        52610,      -- 野蛮咆哮，天赋
        285381,     -- 原始之怒，天赋
        1079,       -- 割裂
        22568,      -- 凶猛撕咬
        22570,      -- 割碎
    }
}

local glowSpells = {}
for _, spellID in ipairs(OverlayedSpellIDs[class]) do
    glowSpells[spellID] = true
end

-- 创建主事件帧
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("UNIT_POWER_UPDATE")
eventFrame:RegisterEvent("UNIT_POWER_FREQUENT")
eventFrame:RegisterEvent("UNIT_MAXPOWER")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")

-- 缓存已处理的按钮
local processedButtons = {}

local function UpdateButtonGlow(button)
    if not button or not button.action then return end
    
    local spellId
    local actionType, id, subType = GetActionInfo(button.action)
    
    if actionType == "spell" then
        spellId = id
    elseif actionType == "macro" then
        spellId = GetMacroSpell(id)
    end
    
    if spellId and glowSpells[spellId] and not IsSpellOverlayed(spellId) then
        local points = UnitPower("player", 4)
        local maxPoints = UnitPowerMax("player", 4)
        
        if points == maxPoints then
            CoreUIShowOverlayGlow(button)
        else
            CoreUIHideOverlayGlow(button)
        end
    else
        CoreUIHideOverlayGlow(button)
    end
end

local function SetupButton(button)
    if not button or processedButtons[button] then return end
    
    processedButtons[button] = true
    UpdateButtonGlow(button)
end

local function UpdateAllButtons()
    for i = 1, 12 do
        local button = _G["ActionButton"..i]
        SetupButton(button)
        
        button = _G["MultiBarBottomLeftButton"..i]
        SetupButton(button)
        
        button = _G["MultiBarBottomRightButton"..i]
        SetupButton(button)
        
        button = _G["MultiBarRightButton"..i]
        SetupButton(button)
        
        button = _G["MultiBarLeftButton"..i]
        SetupButton(button)
    end
end

eventFrame:SetScript("OnEvent", function(self, event, unit, powerType)
    if (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT" or event == "UNIT_MAXPOWER") then
        if unit == "player" and (not powerType or powerType == "COMBO_POINTS") then
            for button in pairs(processedButtons) do
                UpdateButtonGlow(button)
            end
        end
    elseif event == "PLAYER_LOGIN" or event == "ACTIONBAR_SLOT_CHANGED" then
        UpdateAllButtons()
    end
end)

-- 初始设置
if IsLoggedIn() then
    UpdateAllButtons()
else
    eventFrame:RegisterEvent("PLAYER_LOGIN")
end
end