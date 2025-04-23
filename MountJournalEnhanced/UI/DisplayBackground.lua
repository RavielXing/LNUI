local _, ADDON = ...

local doStrip = false -- for ElvUI

ADDON:RegisterUISetting('displayBackground', "original", ADDON.L.SETTING_DISPLAY_BACKGROUND, function(value)
    if ADDON.initialized then
        if "original" == value and doStrip then
            MountJournal.MountDisplay:StripTextures()
        elseif "original" == value then
            MountJournal.MountDisplay.YesMountsTex:SetTexture("Interface\\PetBattles\\MountJournal-BG")
        elseif "green" == value then
            MountJournal.MountDisplay.YesMountsTex:SetColorTexture(0, 1, 0)
        elseif "blue" == value then
            MountJournal.MountDisplay.YesMountsTex:SetColorTexture(0, 0, 1)
        end
    end
end, {
    ["original"] = CHAT_DEFAULT,
    ["green"] = LOCALE_zhCN and "绿色" or "綠色",--lnui
    ["blue"] = LOCALE_zhCN and "蓝色" or "藍色",--lnui
})

ADDON.Events:RegisterCallback("loadUI", function()
    ADDON:ApplySetting('displayBackground', ADDON.settings.ui.displayBackground)
end)

ADDON.UI:RegisterUIOverhaulCallback(function(frame)
    if frame == MountJournal.MountDisplay then
        doStrip = true
    end
end)