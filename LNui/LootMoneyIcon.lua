local GOLD_PATTERN = gsub(GOLD_AMOUNT, "%%d*%s*", "")
local SILVER_PATTERN = gsub(SILVER_AMOUNT, "%%d*%s*", "")
local COPPER_PATTERN = gsub(COPPER_AMOUNT, "%%d*%s*", "")

local function AddMoneyIcon(self, event, message)
	local gm = strmatch(message, "%d+%s*"..GOLD_PATTERN)
	local sm = strmatch(message, "%d+%s*"..SILVER_PATTERN)
	local cm = strmatch(message, "%d+%s*"..COPPER_PATTERN)

	if gm or sm or cm then
		self:AddMessage(format('|cFFFFFF00%s|r', gsub(gsub(gsub(message, GOLD_PATTERN, "\124TInterface\\MoneyFrame\\UI-GoldIcon:%d:%d:2:0\124t"), SILVER_PATTERN, "\124TInterface\\MoneyFrame\\UI-SilverIcon:%d:%d:2:0\124t"), COPPER_PATTERN, "\124TInterface\\MoneyFrame\\UI-CopperIcon:%d:%d:2:0\124t")))

		return true
	end
end

ChatFrame_AddMessageEventFilter("CHAT_MSG_MONEY", AddMoneyIcon)
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", AddMoneyIcon)
local frame = CreateFrame("Frame", nil, UIParent)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 400)
frame:SetWidth(1200)
frame:SetHeight(40)
frame:Hide()
frame:SetScale(1)
frame:EnableMouse(true)
local FrameText = frame:CreateFontString(nil,"ARTWORK");
FrameText:SetFontObject(GameFontNormal);
FrameText:SetFont(SystemFont_Outline_Small:GetFont(), 40,"outline")
FrameText:SetTextColor(0.8,0,0,1)
FrameText:SetPoint("CENTER")
FrameText:SetText(LOCALE_zhCN and "装备都红了，还不滚去修！" or "裝備都紅了，還不滾去修！")
local getDurability = (C_Item and C_Item.GetInventoryItemDurability) or GetInventoryItemDurability
frame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self)
    if not getDurability then return end

    for id=20,1,-1  do
        local cur, max = getDurability(id)

        if cur and max and cur/max <= 0.1 then
            frame:Show()

            return
        end
    end

    frame:Hide()
end)

frame:SetScript("OnMouseUp", function(self, btn)

    if btn == "RightButton" then
        frame:Hide()
    end
end)
