local _, SELFAQ = ...

local L = SELFAQ.L
local clone = SELFAQ.clone
local initSV = SELFAQ.initSV

for k, v in pairs(SELFAQ.gearSlots) do
    _G["BINDING_NAME_GEARBAR_BUTTON"..v] = SELFAQ.slotToName[v]
end

_G.BINDING_HEADER_GEARBAR_INVENTORYBAR_BUTTON = L["Equipment Bar Button"]

_G.BINDING_HEADER_GEARBAR = "GearBar"

local bagUpdatePending = false

local function queueBagUpdate()
    if bagUpdatePending then
        return
    end

    bagUpdatePending = true

    C_Timer.After(0, function()
        bagUpdatePending = false

        if AQSV then
            SELFAQ.updateAllItems()
        end
    end)
end

local function validateSavedVariables()
    for key, value in pairs(SELFAQ.defaults) do
        AQSV[key] = initSV(AQSV[key], value)
    end

    if type(AQSV.enableItemBarSlot) ~= "table" then
        AQSV.enableItemBarSlot = clone(SELFAQ.defaults.enableItemBarSlot)
    end

    if type(AQSV.point) ~= "string" then
        AQSV.point = SELFAQ.defaults.point
    end

    AQSV.x = tonumber(AQSV.x) or SELFAQ.defaults.x
    AQSV.y = tonumber(AQSV.y) or SELFAQ.defaults.y
    AQSV.barZoom = tonumber(AQSV.barZoom) or 1
    AQSV.buttonSpacingNew = tonumber(AQSV.buttonSpacingNew) or 5
    AQSV.hotkeyFontSize = tonumber(AQSV.hotkeyFontSize) or 8
end

SELFAQ.main = CreateFrame("Frame")

SELFAQ.main:RegisterEvent("ADDON_LOADED")
SELFAQ.main:RegisterEvent("UNIT_INVENTORY_CHANGED")
SELFAQ.main:RegisterEvent("UPDATE_BINDINGS")
SELFAQ.main:RegisterEvent("BAG_UPDATE_DELAYED")
SELFAQ.main:RegisterEvent("BAG_UPDATE_COOLDOWN")
SELFAQ.main:RegisterEvent("SPELL_UPDATE_COOLDOWN")
SELFAQ.main:RegisterEvent("PLAYER_REGEN_ENABLED")

SELFAQ.main:SetScript("OnEvent", function(self, event, arg1)

    if event == "ADDON_LOADED" then
        if arg1 ~= "GearBar" then
            return
        end

        AQSV = AQSV or {}
        validateSavedVariables()

        SELFAQ.settingInit()
        SELFAQ.createItemBar()
        SELFAQ.updateAllItems()

        SLASH_GEARBARCMD1 = "/gearbar"
        SlashCmdList.GEARBARCMD = function()
            SELFAQ.openSettings()
        end

        -- SELFAQ.chatInfo(L["GearBar "]..SELFAQ.version.." "..L["Loaded"])--lnui

        return
    end

    if not AQSV or not SELFAQ.bar then
        return
    end

    if event == "UNIT_INVENTORY_CHANGED" then
        if arg1 ~= "player" then
            return
        end

        for _, slot in ipairs(SELFAQ.slots) do
            SELFAQ.updateItemButton(slot)
        end

        SELFAQ.updateSlotCooldowns()
    elseif event == "UPDATE_BINDINGS" then
        SELFAQ.bindingSlot()
    elseif event == "BAG_UPDATE_DELAYED" then
        queueBagUpdate()
    elseif event == "BAG_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_COOLDOWN" then
        if SELFAQ.bar:IsShown() then
            SELFAQ.updateSlotCooldowns()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if SELFAQ.pendingRebuild then
            SELFAQ.pendingRebuild = nil
            SELFAQ.rebuildBar()
        end
    end

end)
