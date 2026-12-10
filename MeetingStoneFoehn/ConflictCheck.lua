-- 旧包冲突提醒：AddOns里还有MeetingStone或MeetingStoneEX时，登录进世界后弹一次窗，让玩家自己删掉旧目录再重载。
-- 只提醒：不禁用、不删文件、不改插件列表。旧包装着但没启用也提醒，下次启用照样冲突。
-- 放在Load.xml最前面，不用任何库、不进本插件的命名空间：旧包要是先加载了，本包NewAddon('MeetingStone')会报错，
-- 后面靠Addon的文件跟着出错，这里得照样跑起来。
-- 本插件自己叫MeetingStoneFoehn，只按全名查下面两个，不按前缀匹配。
local OLD_ADDONS = { 'MeetingStone', 'MeetingStoneEX' }
local DIALOG_NAME = 'MSFoehn_ConflictWarning'
-- 进世界后等一会儿再查，避开加载期
local CHECK_DELAY = 1.5
local TEXTS = {
    zhCN = {
        title = '集合石冲突警告',
        body = [[检测到冲突插件！请删除World of Warcraft\_retail_\Interface\AddOns目录下的MeetingStone、MeetingStoneEX这两个旧文件夹（只删这两个，MeetingStoneFoehn和它的扩展插件留着）

如果您是焚风版集合石的老用户并希望可以继承插件配置，请将World of Warcraft\_retail_\WTF\Account\（账号ID）\SavedVariables目录下的MeetingStone.lua文件名改为MeetingStoneFoehn.lua

角色存档在World of Warcraft\_retail_\WTF\Account\（账号ID）\（服务器）\（角色）\SavedVariables目录下，那个MeetingStone.lua也要同样改名]],
        ok = '我知道了',
        reload = '重载界面',
    },
    zhTW = {
        title = '集合石衝突警告',
        body = [[偵測到衝突插件！請刪除World of Warcraft\_retail_\Interface\AddOns目錄下的MeetingStone、MeetingStoneEX這兩個舊資料夾（只刪這兩個，MeetingStoneFoehn和它的擴充插件留著）

如果您是焚風版集合石的老用戶並希望可以繼承插件設定，請將World of Warcraft\_retail_\WTF\Account\（帳號ID）\SavedVariables目錄下的MeetingStone.lua檔名改為MeetingStoneFoehn.lua

角色存檔在World of Warcraft\_retail_\WTF\Account\（帳號ID）\（伺服器）\（角色）\SavedVariables目錄下，那個MeetingStone.lua也要同樣改名]],
        ok = '我知道了',
        reload = '重新載入介面',
    },
    enUS = {
        title = 'MeetingStone conflict',
        body = [[Conflicting addons found! Please delete the old MeetingStone and MeetingStoneEX folders under World of Warcraft\_retail_\Interface\AddOns (only these two; keep MeetingStoneFoehn and its extension addons)

If you used MeetingStone - Foehn before and want to keep its settings, rename MeetingStone.lua to MeetingStoneFoehn.lua under World of Warcraft\_retail_\WTF\Account\(account ID)\SavedVariables

The character-level MeetingStone.lua under World of Warcraft\_retail_\WTF\Account\(account ID)\(realm)\(character)\SavedVariables must be renamed the same way]],
        ok = 'OK',
        reload = 'Reload UI',
    },
}
local text = TEXTS[GetLocale()] or TEXTS.enUS
-- 暴雪弹窗没有标题栏，标题放正文第一行
StaticPopupDialogs[DIALOG_NAME] = {
    text = '|cffff2020' .. text.title .. '|r\n\n' .. text.body,
    -- 回车不会点到这个：enterClicksFirstButton没开
    button1 = text.reload,
    -- “我知道了”和Esc一样只关窗，所以不挂OnCancel（Esc也会调OnCancel）
    button2 = text.ok,
    OnAccept = function()
        ReloadUI()
    end,

    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
}
-- 装了就算（启用没启用、加载没加载都算）。GetAddOnInfo对没装的名字也照样返回名字和标题，不能拿它的返回值判有没有装。
local function HasOldAddon()

    for _, name in ipairs(OLD_ADDONS) do
        if C_AddOns.DoesAddOnExist(name) or C_AddOns.IsAddOnLoaded(name) then
            return true
        end
    end

    return false
end

local function Check()
    -- 163UI的Cfg会接管冲突提示；独立版没有Cfg，仍走这里。
    if _G.MEETINGSTONE_CFG_CONFLICT then
        return
    end

    if not HasOldAddon() then
        return
    end

    local UI = LibStub and LibStub('FoehnUI-1.0', true)

    if UI and UI.CallMessageDialog then
        UI:CallMessageDialog('|cffff2020' .. text.title .. '|r\n\n' .. text.body, function(accepted)

            if accepted then
                ReloadUI()
            end
        end)
    else
        StaticPopup_Show(DIALOG_NAME)
    end
end

-- 本次界面只查一次：换地图、进出副本再收到进世界事件也不重复弹。重载界面算新的一次。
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

-- 整合包里本插件由AddonLoader在登录后才加载，那时第一次进世界的事件早就过了，不会再来
if IsLoggedIn() then
    Schedule()
end
