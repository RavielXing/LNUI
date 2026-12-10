local _, addon = ...
local L = addon.L
local AURA_NAME
local CONFLICTS
local itemName, itemLink
local RUNE_ITEMS = {
    TIDAL = 274797,
    SOUL_EATING = 259085,
}
local RUNE_SPELLS = {
    [RUNE_ITEMS.TIDAL] = 1295329,
    [RUNE_ITEMS.SOUL_EATING] = 1264426,
}
local currentItemId = RUNE_ITEMS.TIDAL
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

local function GetSafeItemCount(itemId)
	local count = GetItemCount(itemId) or 0

	if issecretvalue and issecretvalue(count) then
		return nil
	end

	return count
end

local lastBagScan = 0
local cachedPreferredRune = nil

local function GetPreferredRuneItem()
    local now = GetTime()

    if now - lastBagScan < 3 and cachedPreferredRune then
        return cachedPreferredRune
    end

    lastBagScan = now
    local tidalCount = GetSafeItemCount(RUNE_ITEMS.TIDAL)
    local soulCount = GetSafeItemCount(RUNE_ITEMS.SOUL_EATING)

    if tidalCount == nil or soulCount == nil then
        return cachedPreferredRune or currentItemId
    end

    local preferred = RUNE_ITEMS.TIDAL

    if tidalCount > 0 then
        preferred = RUNE_ITEMS.TIDAL
    elseif soulCount > 0 then
        preferred = RUNE_ITEMS.SOUL_EATING
    end

    cachedPreferredRune = preferred

    return preferred
end

local function UpdateRuneSpellInfo(itemId)
    local spellId = RUNE_SPELLS[itemId]

    if spellId then
        local spellInfo = C_Spell.GetSpellInfo(spellId)
        AURA_NAME = spellInfo and spellInfo.name
        local conflictsData = addon:BuildSpellList(nil, spellId, 347901)
        CONFLICTS = conflictsData and conflictsData.conflicts
    end
end

local button = addon:CreateActionButton("LightforgedRune", "符文", nil, 3600, "PLAYER_AURA", "ITEM")

local function SetupRuneItem()
    local preferredItem = GetPreferredRuneItem()

    if InCombatLockdown() then
        button.deferredRuneItem = preferredItem

        return
    end

    button.deferredRuneItem = nil
    currentItemId = preferredItem
    button:SetItem(preferredItem)
    button:RequireItem(preferredItem)
    LibItemQuery:QueryItem(preferredItem, button, 1)
    UpdateRuneSpellInfo(preferredItem)
end

SetupRuneItem()
button:HookMethod("OnLeaveCombat", function(self)

    if self.deferredRuneItem then
        SetupRuneItem()
    end
end)

button:SetFlyProtect("type", "item")
button.icon.text:Hide()

function button:OnItemInfoReceived(itemId, name, link, quality, iLevel, reqLevel, class, subclass, maxStack, equipSlot, texture)
    self:SetAttribute("item", name)
    itemName = name
    itemLink = "|cff0070dd"..name.."|r"
    self.icon:SetIcon(texture)
end

function button:OnTooltipTitle(tooltip)

    if itemLink then
        tooltip:AddLine(itemLink)
    end
end

function button:OnTooltipLeftText(tooltip)

    if itemLink then
        tooltip:AddLine(L["left click"]..L["use"].. itemLink, 1, 1, 1, 1)
    end
end

local cachedItemCount = 0
local lastCountUpdate = 0

local function UpdateCountText(frame, count)

    if not frame.icon.countText then
        frame.icon.countText = frame.icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        frame.icon.countText:SetPoint("BOTTOMRIGHT", frame.icon, "BOTTOMRIGHT", -1, 1)
        frame.icon.countText:SetJustifyH("RIGHT")
        frame.icon.countText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
        frame.icon.countText:SetTextColor(0, 1, 0, 1)
    end

    if count and count > 0 then
        frame.icon.countText:SetText(count)
        frame.icon.countText:Show()
    else
        frame.icon.countText:Hide()
    end
end

function button:OnUpdateTimer(spell)
    local preferredItem = GetPreferredRuneItem()

    if currentItemId ~= preferredItem or (self.deferredRuneItem and not InCombatLockdown()) then
        SetupRuneItem()
    end

    local now = GetTime()

    if now - lastCountUpdate >= 1 then
        cachedItemCount = GetSafeItemCount(currentItemId) or cachedItemCount
        lastCountUpdate = now
    end

    self.itemCount = cachedItemCount
    UpdateCountText(self, cachedItemCount)
    local conflict
    local expires = addon:GetUnitBuffTimer("player", AURA_NAME)

    if expires then
        self.icon.text:Hide()

        return "G", expires
    end

    if CONFLICTS then
        local other, icon

        for other, icon in pairs(CONFLICTS) do
            expires = addon:GetUnitBuffTimer("player", other)

            if expires then
                conflict = icon
                break
            end
        end
    end

    self:SetConflictIcon(conflict)

    if expires or conflict then
        self.icon.text:Hide()

        return "NONE", expires
    else
        if cachedItemCount > 0 then
            return "G", self.itemCooldownExpires
        else
            self.icon.text:Hide()

            return "R", self.itemCooldownExpires
        end
    end
end

local scan = addon.ConsumableScan

if scan then
    local ids = { RUNE_ITEMS.TIDAL, RUNE_ITEMS.SOUL_EATING }
    scan:AddItems(ids)
    scan:AddCallback(function(counts)

        if not button or button:GetAttribute("disabled") then
            return
        end

        local hasAny = (counts[RUNE_ITEMS.TIDAL] or 0) > 0 or (counts[RUNE_ITEMS.SOUL_EATING] or 0) > 0

        if hasAny then
            if not button:IsShown() then
                button:Show()
            end

            local preferredItem = GetPreferredRuneItem()

            if currentItemId ~= preferredItem then
                SetupRuneItem()
            end

            button:UpdateTimer()
        else
            if button:IsShown() then
                button:Hide()
            end
        end
    end)
end
