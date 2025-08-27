--------------------------
-- 錢幣圖標和修理裝備提示
--------------------------
local function AddMoneyIcon(self, event, message)
    local goldPattern = gsub(GOLD_AMOUNT, "%%d*%s*", "")
    local silverPattern = gsub(SILVER_AMOUNT, "%%d*%s*", "")
    local copperPattern = gsub(COPPER_AMOUNT, "%%d*%s*", "")
    
    local goldMatch = strmatch(message, "%d+%s*"..goldPattern)
    local silverMatch = strmatch(message, "%d+%s*"..silverPattern)
    local copperMatch = strmatch(message, "%d+%s*"..copperPattern)
    
    if goldMatch or silverMatch or copperMatch then
        local formattedMessage = message
        formattedMessage = gsub(formattedMessage, goldPattern, "|TInterface\\MoneyFrame\\UI-GoldIcon:%d:%d:2:0|t")
        formattedMessage = gsub(formattedMessage, silverPattern, "|TInterface\\MoneyFrame\\UI-SilverIcon:%d:%d:2:0|t")
        formattedMessage = gsub(formattedMessage, copperPattern, "|TInterface\\MoneyFrame\\UI-CopperIcon:%d:%d:2:0|t")
        
        self:AddMessage(format("|cFFFFFF00%s|r", formattedMessage))
        return true
    end
end

ChatFrame_AddMessageEventFilter("CHAT_MSG_MONEY", AddMoneyIcon)
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", AddMoneyIcon)

--================================修理裝備提示================================--
local repairFrame = CreateFrame("Frame", nil, UIParent)
repairFrame:SetSize(1200, 40)
repairFrame:SetPoint("CENTER", 0, 400)
repairFrame:SetScale(1)
repairFrame:EnableMouse(true)
repairFrame:Hide()

local locale = GetLocale()
local warningText = (locale == "zhCN") and "装备都红了，还不滚去修！" or "裝備都紅了，還不滾去修！"

local frameText = repairFrame:CreateFontString(nil, "ARTWORK")
frameText:SetFontObject(GameFontNormal)
frameText:SetFont(SystemFont_Outline_Small:GetFont(), 40, "OUTLINE")
frameText:SetTextColor(0.8, 0, 0, 1)
frameText:SetPoint("CENTER")
frameText:SetText(warningText)

local function CheckDurability()
    for slot = 0, 19 do  -- 0-19 对应所有装备栏位
        local current, maximum = GetInventoryItemDurability(slot)
        if current and maximum and (current / maximum) <= 0.1 then
            repairFrame:Show()
            return
        end
    end
    repairFrame:Hide()
end

repairFrame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
repairFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
repairFrame:SetScript("OnEvent", CheckDurability)

repairFrame:SetScript("OnMouseUp", function(self, button)
    if button == "RightButton" then
        repairFrame:Hide()
    end
end)