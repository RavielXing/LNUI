
local _, addon = ...

local FLASK_ENTRIES = {
    { id = 241321, quality = "silver" }, 
    { id = 241320, quality = "gold" },   
    { id = 241327, quality = "silver" }, 
    { id = 241326, quality = "gold" },   
    { id = 241323, quality = "silver" }, 
    { id = 241322, quality = "gold" },   
    { id = 241325, quality = "silver" }, 
    { id = 241324, quality = "gold" },   
}

local OIL_STONE_ENTRIES = {
    { id = 243735, quality = "silver" }, 
    { id = 243736, quality = "gold" },   
    { id = 243733, quality = "silver" }, 
    { id = 243734, quality = "gold" },   
    { id = 243737, quality = "silver" }, 
    { id = 243738, quality = "gold" },   
    { id = 237367, quality = "silver" }, 
    { id = 237369, quality = "gold" },   
    { id = 237370, quality = "silver" }, 
    { id = 237371, quality = "gold" },   
}

local function GetQualityAtlas(itemID)
    if C_TradeSkillUI and C_TradeSkillUI.GetItemReagentQualityInfo then
        local info = C_TradeSkillUI.GetItemReagentQualityInfo(itemID)
        if info and info.iconInventory then
            return info.iconInventory
        end
    end
    local link = select(2, C_Item.GetItemInfo(itemID))
    if link then
        local fullAtlas = link:match("|A:([^|]+)|a")
        if fullAtlas then
            return fullAtlas:match("^[^:]+")
        end
    end
    return nil
end

local function UpdateQualityMark(btn, entry)
    if not btn.icon.qualityTex then
        local tex = btn.icon:CreateTexture(nil, "OVERLAY")
        tex:SetSize(36, 36)
        tex:SetPoint("TOPLEFT", btn.icon, "TOPLEFT", -5, 5)
        tex:SetDrawLayer("OVERLAY", 7)
        btn.icon.qualityTex = tex
    end
    local tex = btn.icon.qualityTex
    local atlas = GetQualityAtlas(entry.id)
    if atlas then
        tex:SetAtlas(atlas, false)
        tex:Show()
    else
        tex:Hide()
    end
end

addon.CreateConsumableWheelButton("CommonAlchemyFlask", "合剂", FLASK_ENTRIES, UpdateQualityMark)
addon.CreateConsumableWheelButton("CommonAlchemyStoneOil", "磨刀石与油", OIL_STONE_ENTRIES, UpdateQualityMark)
