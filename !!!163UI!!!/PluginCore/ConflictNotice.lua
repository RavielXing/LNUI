local _, U1 = ...
local LOCALE = GetLocale()

local function L(zhCN, zhTW, enUS)
    if LOCALE == "zhTW" then return zhTW end
    if type(LOCALE) == "string" and LOCALE:sub(1, 2) == "zh" then return zhCN end

    return enUS or zhCN
end

local DB_VERSION = 1
local EMPTY_TABLE = {}
local CFG = {
    list = {
        { folder = "WowKit", title = "WowKit-魔眼工坊" },
        { folder = "ExwindCore", title = "ExwindCore-插件" },
        { folder = "RurutiaSuite", title = "RurutiaSuite-露露的工具箱" },
    },
    delay = 3,
    autoReload = true,
    disableAllCharacters = true,
    repromptOnVersionChange = false,
}

local function RefreshConfigKeys()

    for _, entry in ipairs(CFG.list) do
        entry._folderKey = type(entry.folder) == "string" and entry.folder:lower() or nil
        entry._titleKey = type(entry.title) == "string" and entry.title:lower() or nil
    end
end

RefreshConfigKeys()

local function Msg(text, r, g, b)

    if type(U1Message) == "function" then
        U1Message(text, r, g, b)
    elseif DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[163UI 冲突检测]|r " .. tostring(text), r, g, b)
    end
end

local function Plain(text)
    if type(text) ~= "string" or text == "" then return nil end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")

    return text
end

local function Key(text)
    local plain = Plain(text)

    return plain and plain:lower() or nil
end

local function GetMeta(name, field)
    if not (C_AddOns and C_AddOns.GetAddOnMetadata) then return nil end
    local ok, value = pcall(C_AddOns.GetAddOnMetadata, name, field)
    if ok and type(value) == "string" then return value end

    return nil
end

local function GetPlayerGuid()
    local guid = U1PlayerGuid
    if not guid and UnitGUID then guid = UnitGUID("player") end

    return guid
end

local function GetEnableState(name)
    local api = C_AddOns and C_AddOns.GetAddOnEnableState
    if not api then return nil end
    local guid = GetPlayerGuid()

    if guid then
        local ok, state = pcall(api, name, guid)
        if ok and type(state) == "number" then return state end
    end

    local ok, state = pcall(api, name)
    if ok and type(state) == "number" then return state end

    return nil
end

local function IsLoaded(name)
    local api = C_AddOns and C_AddOns.IsAddOnLoaded
    if not api then return false end
    local ok, loaded = pcall(api, name)

    return ok and loaded and true or false
end

local function GetDB()

    if type(UI163ConflictDB) ~= "table" then
        UI163ConflictDB = {}
    end

    local db = UI163ConflictDB
    if type(db.prompted) ~= "table" then db.prompted = {} end
    if type(db.version) ~= "number" then db.version = DB_VERSION end

    return db
end

local function GetCharacterKey()
    local name, realm
    if UnitName then name = UnitName("player") end
    if GetRealmName then realm = GetRealmName() end
    if name and realm then return name .. "-" .. realm end

    return name or realm or "?"
end

local function RecordPrompt(entries, action)
    local db = GetDB()
    local now

    if date then
        now = date("%Y-%m-%d %H:%M:%S")
    else
        now = tostring(time and time() or 0)
    end

    local who = GetCharacterKey()

    for _, entry in ipairs(entries or EMPTY_TABLE) do
        if entry.key then
            db.prompted[entry.key] = {
                name = entry.folder,
                title = entry.title,
                time = now,
                action = action,
                result = entry.result,
                character = who,
                version = entry.version,
            }
        end
    end
end

local function MatchEntry(name, title)
    local nameKey, titleKey = Key(name), Key(title)

    for _, entry in ipairs(CFG.list) do
        if nameKey and entry._folderKey == nameKey then return entry end
        if titleKey and entry._titleKey == titleKey then return entry end
    end

    return nil
end

local BLOCKED_REASON = {
    MISSING = true,
    DEP_DISABLED = true,
    DEP_MISSING = true,
    INTERFACE_VERSION = true,
    DISABLED = true,
}

local function FindConflicts()
    local result = {}

    if not (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetAddOnInfo) then
        return result
    end

    local db = GetDB()
    local num = C_AddOns.GetNumAddOns()

    for i = 1, num do
        local ok, name, title, _, loadable, reason = pcall(C_AddOns.GetAddOnInfo, i)

        if ok and type(name) == "string" and name ~= "" then
            local cfg = MatchEntry(name, title)

            if cfg then
                local key = Key(name)
                local recorded = db.prompted[key]
                local needPrompt = not recorded

                if recorded and CFG.repromptOnVersionChange then
                    local version = GetMeta(name, "Version")
                    needPrompt = version ~= nil and version ~= recorded.version
                end

                if needPrompt then
                    local loaded = IsLoaded(name)
                    local active

                    if loaded then
                        active = true
                    else
                        local state = GetEnableState(name)
                        active = state ~= nil and state >= 2
                            and loadable ~= false
                            and not BLOCKED_REASON[reason or ""]
                    end

                    if active then
                        local display = Plain(cfg.title)
                        if not display then display = Plain(GetMeta(name, "Title")) end
                        if not display then display = name end
                        tinsert(result, {
                            name = name,
                            folder = name,
                            title = display,
                            key = key,
                            version = GetMeta(name, "Version"),
                            loaded = loaded,
                        })
                    end
                end
            end
        end
    end

    return result
end

local function DisableOne(entry)
    local api = C_AddOns and C_AddOns.DisableAddOn

    if not api then
        Msg(L("当前客户端没有 C_AddOns.DisableAddOn 接口，无法自动关闭插件。",
              "當前客戶端沒有 C_AddOns.DisableAddOn 介面，無法自動關閉插件。",
              "C_AddOns.DisableAddOn is not available; please disable it manually."), 1, 0.2, 0.2)

        return false
    end

    local ok, err

    if CFG.disableAllCharacters then
        ok, err = pcall(api, entry.name)
    else
        local guid = GetPlayerGuid()

        if guid then
            ok, err = pcall(api, entry.name, guid)
        else
            ok, err = pcall(api, entry.name)
        end
    end

    if not ok then
        Msg(format(L("关闭插件 %s 失败：%s", "關閉插件 %s 失敗：%s", "Failed to disable %s: %s"),
                   tostring(entry.name), tostring(err)), 1, 0.2, 0.2)

        return false
    end

    if C_AddOns.SaveAddOns then
        pcall(C_AddOns.SaveAddOns)
    end

    local state = GetEnableState(entry.name)

    if state and state >= 2 then
        Msg(format(L("插件 %s 仍处于启用状态，请在插件管理中手动关闭。",
                     "插件 %s 仍處於啟用狀態，請在插件管理中手動關閉。",
                     "Addon %s is still enabled; please disable it manually."), tostring(entry.name)), 1, 0.2, 0.2)

        return false
    end

    return true
end

local LIST_CELL_WIDTH = 186
local LIST_COL_GAP = 16
local LIST_LEFT_INSET = 8
local LIST_ROW_GAP = 4
local dialog
local dialogBody
local dialogFooter
local listHolder
local listCells = {}
local dialogList
local dialogResolved

local function EnsureDialog()
    if dialog then return dialog end
    local dlg = CreateFrame("Frame", "UI163ConflictNoticeFrame", UIParent, "BackdropTemplate")
    dlg:Hide()
    dlg:SetSize(432, 300)
    dlg:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    dlg:SetFrameStrata("DIALOG")
    dlg:SetToplevel(true)
    dlg:SetClampedToScreen(true)
    dlg:SetMovable(true)
    dlg:EnableMouse(true)
    dlg:RegisterForDrag("LeftButton")
    dlg:SetScript("OnDragStart", dlg.StartMoving)
    dlg:SetScript("OnDragStop", dlg.StopMovingOrSizing)
    dlg:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 16, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    dlg:SetBackdropColor(0.08, 0.08, 0.08, 0.95)
    dlg:SetBackdropBorderColor(1, 1, 1, 1)
    local logo = dlg:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo")
    logo:SetSize(96, 96)
    logo:SetPoint("TOPLEFT", -40, 45)
    local title = dlg:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 70, -18)
    title:SetText("|cffffd100" .. L("插件冲突提示", "插件衝突提示", "Addon Conflict Notice") .. "|r")
    dialogBody = dlg:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    dialogBody:SetJustifyH("LEFT")
    dialogBody:SetWidth(396)
    dialogBody:SetPoint("TOPLEFT", 18, -62)
    listHolder = CreateFrame("Frame", nil, dlg)
    listHolder:SetSize(396, 0)
    listHolder:SetPoint("TOPLEFT", dialogBody, "BOTTOMLEFT", 0, -6)
    dialogFooter = dlg:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    dialogFooter:SetJustifyH("LEFT")
    dialogFooter:SetWidth(396)
    dialogFooter:SetPoint("TOPLEFT", listHolder, "BOTTOMLEFT", 0, -8)
    local btnIgnore = CreateFrame("Button", nil, dlg, "UIPanelButtonTemplate")
    btnIgnore:SetSize(396, 26)
    btnIgnore:SetPoint("BOTTOM", 0, 16)
    btnIgnore:SetText(L("我知道了，就不想关", "我知道了，就不想關", "Understood, keep them enabled"))
    btnIgnore:SetScript("OnClick", function()
        local list = dialogList
        dialogResolved = true
        dlg:Hide()
        RecordPrompt(list, "ignored")
        Msg(L("已记录你的选择，这些插件以后不会再提示。",
              "已記錄你的選擇，這些插件以後不會再提示。",
              "Your choice has been saved; these addons won't be reported again."), 1, 0.82, 0)
    end)

    local btnClose = CreateFrame("Button", nil, dlg, "UIPanelButtonTemplate")
    btnClose:SetSize(396, 26)
    btnClose:SetPoint("BOTTOM", btnIgnore, "TOP", 0, 8)
    btnClose:SetText("|cffff7070" .. L("关闭冲突插件，并重载界面", "關閉衝突插件，並重載介面", "Disable these addons and reload UI") .. "|r")
    btnClose:SetScript("OnClick", function()

        if InCombatLockdown and InCombatLockdown() then
            Msg(L("战斗中无法自动关闭插件，请离开战斗后再试。",
                  "戰鬥中無法自動關閉插件，請離開戰鬥後再試。",
                  "Cannot disable addons in combat; please try again after combat."), 1, 0.2, 0.2)

            return
        end

        local list = dialogList or EMPTY_TABLE
        dialogResolved = true
        dlg:Hide()
        local okCount, failed, needReload = 0, {}, false

        for _, entry in ipairs(list) do
            local ok = DisableOne(entry)
            entry.result = ok

            if ok then
                okCount = okCount + 1
                if entry.loaded then needReload = true end
            else
                tinsert(failed, entry.title)
            end
        end

        RecordPrompt(list, "disabled")

        if okCount > 0 then
            if CFG.autoReload and ReloadUI ~= nil and not (InCombatLockdown and InCombatLockdown()) then
                U1ReloadUI()

                if C_Timer and C_Timer.After then
                    C_Timer.After(0.5, function()
                        U1ReloadUI()
                        Msg(format(L("插件已禁用（%d 个），界面未能自动重载，请输入 /reload 生效。",
                                     "插件已禁用（%d 個），介面未能自動重載，請輸入 /reload 生效。",
                                     "%d addon(s) disabled but the UI did not reload. Please type /reload."), okCount), 1, 0.2, 0.2)
                    end)
                end
            else
                Msg(format(L("插件已禁用（%d 个），请手动输入 /reload 生效。",
                             "插件已禁用（%d 個），請手動輸入 /reload 生效。",
                             "%d addon(s) disabled. Please type /reload."), okCount), 1, 0.2, 0.2)
            end
        end

        if #failed > 0 then
            Msg(L("以下插件自动关闭失败，请在插件管理里手动关闭：", "以下插件自動關閉失敗，請在插件管理裡手動關閉：",
                  "These addons could not be disabled, please disable them manually: ")
                .. table.concat(failed, "，"), 1, 0.2, 0.2)
        end
    end)

    dlg:SetScript("OnHide", function(self)

        if dialogResolved then
            dialogResolved = nil
            dialogList = nil

            return
        end

        local list = dialogList
        dialogList = nil

        if list and #list > 0 then
            RecordPrompt(list, "ignored")
        end
    end)

    tinsert(UISpecialFrames, "UI163ConflictNoticeFrame")
    dialog = dlg

    return dlg
end

local function ShowNotice(list)
    local dlg = EnsureDialog()
    dialogList = list
    dialogResolved = nil
    dialogBody:SetText(L(
        "检测到你自装的以下插件与|cff19CCF9老农整合包|r整合的插件冲突：",
        "檢測到你自裝的以下插件與|cff19CCF9老農整合包|r整合的插件衝突：",
        "The following addons conflict with the |cff19CCF9163UI|r addon pack:"
    ))
    dialogFooter:SetText(L(
        "同时启用可能出现功能重复、界面错乱或 Lua 报错。",
        "同時啟用可能出現功能重複、介面錯亂或 Lua 報錯。",
        "Running them together may cause duplicate features, broken UI or Lua errors."
    ))
    local count = #list

    for i = 1, count do
        local cell = listCells[i]

        if not cell then
            cell = listHolder:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            cell:SetJustifyH("LEFT")
            cell:SetWidth(LIST_CELL_WIDTH)
            cell:SetWordWrap(true)
            listCells[i] = cell
        end

        cell:SetText("|cffff7070- " .. tostring(list[i].title) .. "|r")
        cell:Show()
    end

    for i = count + 1, #listCells do
        listCells[i]:Hide()
    end

    local y = 0
    local i = 1

    while i <= count do
        local left = listCells[i]
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", listHolder, "TOPLEFT", LIST_LEFT_INSET, -y)
        local rowHeight = left:GetStringHeight() or 0

        if i + 1 <= count then
            local right = listCells[i + 1]
            right:ClearAllPoints()
            right:SetPoint("TOPLEFT", listHolder, "TOPLEFT",
                           LIST_LEFT_INSET + LIST_CELL_WIDTH + LIST_COL_GAP, -y)
            local rightHeight = right:GetStringHeight() or 0
            if rightHeight > rowHeight then rowHeight = rightHeight end
        end

        if rowHeight <= 0 then rowHeight = 14 end
        y = y + rowHeight + LIST_ROW_GAP
        i = i + 2
    end

    if y > 0 then y = y - LIST_ROW_GAP end
    listHolder:SetHeight(y)
    local bodyHeight = dialogBody:GetStringHeight() or 0
    if bodyHeight <= 0 then bodyHeight = 20 end
    local footerHeight = dialogFooter:GetStringHeight() or 0
    dlg:SetHeight(186 + bodyHeight + y + footerHeight)
    dlg:Show()
end

local API = {}

function API:Check(force)
    if self.checked and not force then return end

    if InCombatLockdown and InCombatLockdown() then
        self.pending = true

        return
    end

    self.checked = true
    self.pending = nil
    local ok, list = pcall(FindConflicts)
    if not ok then return end
    list = list or EMPTY_TABLE
    if #list == 0 then return end
    pcall(ShowNotice, list)
end

function API:RefreshConfig()
    RefreshConfigKeys()
end

API.config = CFG
API.FindConflicts = FindConflicts
API.ShowNotice = ShowNotice
UI163Conflict = API
local watcher = CreateFrame("Frame", "UI163ConflictWatcher", UIParent)
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
watcher:SetScript("OnEvent", function(self, event)

    if event == "PLAYER_LOGIN" then
        if C_Timer and C_Timer.After then
            C_Timer.After(CFG.delay, function() API:Check() end)
        else
            API:Check()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if API.pending then
            API.pending = nil
            API:Check()
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        end
    end
end)
