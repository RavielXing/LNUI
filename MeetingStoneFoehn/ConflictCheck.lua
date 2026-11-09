local OLD_ADDONS = { 'MeetingStone', 'MeetingStoneEX' }
local DIALOG_NAME = 'MSFoehn_ConflictWarning'
local CHECK_DELAY = 1.5

local TEXTS = {
    zhCN = {
        title = '集合石冲突警告',
        body = [[检测到冲突插件！请删除World of Warcraft\_retail_\Interface\AddOns目录下除了MeetingStoneFoehn以外的MeetingStone系列文件夹

如果您是焚风版集合石的老用户并希望可以继承插件配置，请将World of Warcraft\_retail_\WTF\Account\（账号ID）\SavedVariables目录下的MeetingStone.lua文件名改为MeetingStoneFoehn.lua

角色存档在World of Warcraft\_retail_\WTF\Account\（账号ID）\（服务器）\（角色）\SavedVariables目录下，那个MeetingStone.lua也要同样改名]],
        ok = '我知道了',
        reload = '重载界面',
    },
    zhTW = {
        title = '集合石衝突警告',
        body = [[偵測到衝突插件！請刪除World of Warcraft\_retail_\Interface\AddOns目錄下除了MeetingStoneFoehn以外的MeetingStone系列資料夾

如果您是焚風版集合石的老用戶並希望可以繼承插件設定，請將World of Warcraft\_retail_\WTF\Account\（帳號ID）\SavedVariables目錄下的MeetingStone.lua檔名改為MeetingStoneFoehn.lua

角色存檔在World of Warcraft\_retail_\WTF\Account\（帳號ID）\（伺服器）\（角色）\SavedVariables目錄下，那個MeetingStone.lua也要同樣改名]],
        ok = '我知道了',
        reload = '重新載入介面',
    },
    enUS = {
        title = 'MeetingStone conflict',
        body = [[Conflicting addons found! Please delete every MeetingStone folder except MeetingStoneFoehn under World of Warcraft\_retail_\Interface\AddOns

If you used MeetingStone - Foehn before and want to keep its settings, rename MeetingStone.lua to MeetingStoneFoehn.lua under World of Warcraft\_retail_\WTF\Account\(account ID)\SavedVariables

The character-level MeetingStone.lua under World of Warcraft\_retail_\WTF\Account\(account ID)\(realm)\(character)\SavedVariables must be renamed the same way]],
        ok = 'OK',
        reload = 'Reload UI',
    },
}

local text = TEXTS[GetLocale()] or TEXTS.enUS

StaticPopupDialogs[DIALOG_NAME] = {
    text = '|cffff2020' .. text.title .. '|r\n\n' .. text.body,
    button1 = text.reload,
    button2 = text.ok,
    OnAccept = function()
        ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
}

local function HasOldAddon()
    for _, name in ipairs(OLD_ADDONS) do
        if C_AddOns.DoesAddOnExist(name) or C_AddOns.IsAddOnLoaded(name) then
            return true
        end
    end
    return false
end

local function Check()
    if _G.MEETINGSTONE_CFG_CONFLICT then
        return
    end
    if not HasOldAddon() then
        return
    end

    local UI = LibStub and LibStub('FoehnUI-1.0', true)
    if UI and UI.native and UI.CallMessageDialog then
        UI:CallMessageDialog('|cffff2020' .. text.title .. '|r\n\n' .. text.body, function(accepted)
            if accepted then
                ReloadUI()
            end
        end)
    else
        StaticPopup_Show(DIALOG_NAME)
    end
end

local scheduled = false
local function Schedule()
    if scheduled then
        return
    end
    scheduled = true
    C_Timer.After(CHECK_DELAY, Check)
end

local watcher = CreateFrame('Frame')
watcher:RegisterEvent('PLAYER_ENTERING_WORLD')
watcher:SetScript('OnEvent', function(frame)
    frame:UnregisterEvent('PLAYER_ENTERING_WORLD')
    Schedule()
end)
if IsLoggedIn() then
    Schedule()
end
