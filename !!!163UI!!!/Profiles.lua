local _, _NS = ...
local L = _NS.L
U1Profiles = {}
local P = U1Profiles
local format = format
local wipe = wipe
local pairs = pairs

local function copyTable(src, dest)
	if (type(dest) ~= "table") or (src == dest) then dest = {} end

	if type(src) == "table" then
        wipe(dest);

		for k,v in pairs(src) do
			if type(v) == "table" then
				v = copyTable(v, dest[k])
			end

			dest[k] = v
		end
	end

	return dest
end

local function checkNCreate(tbl, key)

    if(not tbl[key]) then
        tbl[key] = {}
    end

    return tbl[key]
end

local function upgradeProfile(prof)
end

local function sortByDate(a, b)
    return a.savedate > b.savedate
end

function P:Initialize()
    U1DBG.profiles = U1DBG.profiles or {}
    checkNCreate(U1DBG, 'profiles')
    self.db = U1DBG.profiles
    checkNCreate(self.db, 'auto')
    checkNCreate(self.db, 'manual')

    for _, k in next, { 'auto', 'manual' } do
        for _,  v in next, self.db[k] do
            upgradeProfile(v)
        end
    end

    P.Initialize = nil
    -- lnui: 修复空转 bug — 初始化完成后立即下发共享配置
    if U1DB and U1DB.shareAddonEnable then
        U1.sharedSyncReady = false
        self:ApplySharedToCurrent()
    end
end

function P:Show()

    if(not self.Frame) then
        self.Frame = self:CreateFrame()
    else
        self.Frame:Show()
    end
end

function P:GetProfileByIndex(index ,ptype)
    return self.db[ptype] and self.db[ptype][index]
end

function P:GetProfileByName(name, ptype)

    for index, prof in self:IterateProfiles(ptype) do
        if(prof.name == name) then
            return prof, index
        end
    end
end

function P:GetProfile(name, ptype)

    if(type(name) == 'number') then
        return self:GetProfileByIndex(name, ptype)
    else
        return self:GetProfileByName(name, ptype)
    end
end

function P:IterateProfiles(ptype)
    return next, self.db and self.db[ptype] or _empty_table
end

function P:GetNumProfiles(ptype)
    return self.db and #self.db[ptype]
end

function P:CreateProfile(name, ptype)
    assert(ptype, 'must give a type')
    assert(name, 'must give a name')
    local prof = self:NewProfile()
    prof.name = name
    prof.ptype = ptype
    prof.config = {
    }
    table.insert(self.db[ptype], prof)

    return prof, #self.db[ptype]
end

function P:NewProfile()
    return {
    }
end

function P:EditProfileOption(prof, opts)

    for k, v in next, opts do
        prof.config[k] = v
    end
end

function P:RemoveProfile(index, ptype)
    assert(type(index) == 'number', 'index is not numeric.')
    table.remove(self.db[ptype], index or index)
end

function P:SaveProfile(prof)

    if(prof.config.u1dbconfigs) then
        prof.u1dbconfigs = copyTable(U1DB.configs, prof.u1dbconfigs)
        prof.u1dbframes = copyTable(U1DB.frames, prof.u1dbframes)
        prof.u1dbignoreList = copyTable(U1DB.ignoreList, prof.u1dbignoreList)
        prof.u1dbcollectList = copyTable(U1DB.collectList, prof.u1dbcollectList)
    else
        prof.u1dbconfigs = nil
        prof.u1dbframes = nil
        prof.u1dbignoreList = nil
        prof.u1dbcollectList = nil
    end

    if(prof.config.u1dbaddons) then
        prof.u1dbaddons = copyTable(U1DB.addons, prof.u1dbaddons)
    else
        prof.u1dbaddons = nil
    end

    prof.savedate = time()
    prof.class = select(2, UnitClass'player')
    prof.user = UnitName'player'
    prof.realm = GetRealmName()
    table.sort(self.db.auto, sortByDate)
    table.sort(self.db.manual, sortByDate)
end

function P:LoadProfile(prof, opts, revert)
    assert(prof and opts, "[U1Profiles:LoadProfile] usage: prof, opts")
    local backupName = L["Before Load Profile"]

    if prof.name == backupName then
        backupName = backupName .. "-2"
    end

    self:BackupSession(backupName)

    if(opts.u1dbconfigs and prof.u1dbconfigs) then
        U1DB.configs = copyTable(prof.u1dbconfigs, U1DB.configs)
        U1DB.frames = copyTable(prof.u1dbframes, U1DB.frames)
        U1DB.ignoreList = copyTable(prof.u1dbignoreList, U1DB.ignoreList)
        U1DB.collectList = copyTable(prof.u1dbcollectList, U1DB.collectList)
    end

    if(opts.u1dbaddons and prof.u1dbaddons) then
        if revert then
            local revertProf = {}

            for addon, state in pairs(prof.u1dbaddons) do
                if state == 1 then
                    if U1DB.addons[addon] == 0 then
                        revertProf[addon] = 1
                    else
                        if addon ~= "!!!163ui!!!" and addon ~= "wowlua" and addon ~= "!warbaby" then
                            revertProf[addon] = 0
                        end
                    end
                else
                    revertProf[addon] = 0
                end
            end

            U1DB.addons = copyTable(revertProf, U1DB.addons)
            self:EnableOrDisableAddOn(U1DB.addons)
        else
            U1DB.addons = copyTable(prof.u1dbaddons, U1DB.addons)
        end

        self:EnableOrDisableAddOn(U1DB.addons)
    end
end

function P:EnableOrDisableAddOn(addons)

    if(addons) then
        for k, v in pairs(addons) do
            -- lnui: 受保护插件不允许被方案关闭
            if not U1KeepProtectedEnabled(k) then
                local origin = C_AddOns.GetAddOnEnableState(k, U1PlayerGuid)>=2

                if v==1 then
                    if not origin then U1EnableAddOn(k) end
                else
                    if origin then U1DisableAddOn(k) end
                end
            end
        end
    end
end

function P:GetSharedProfileName()
    return L["Shared Profile"] or "Shared Profile"
end

function P:IsSharedProfile(prof)
    if not prof then return false end

    return prof.name == self:GetSharedProfileName()
end

function P:EnsureSharedProfile()
    if not self.db then return nil end
    checkNCreate(self.db, 'manual')
    local name = self:GetSharedProfileName()

    for i = 1, #self.db.manual do
        if self.db.manual[i] and self.db.manual[i].name == name then
            if i ~= 1 then
                local prof = table.remove(self.db.manual, i)
                table.insert(self.db.manual, 1, prof)
            end

            local prof1 = self.db.manual[1]
            -- lnui: 方案B升级 —— 旧方案只共享插件启停(u1dbconfigs=false)，
            if not (prof1.config and prof1.config.u1dbconfigs) then
                prof1.config = prof1.config or {}
                prof1.config.u1dbconfigs = true
                prof1.u1dbconfigs = prof1.u1dbconfigs or {}

                if U1DB and U1DB.configs then
                    prof1.u1dbconfigs = copyTable(U1DB.configs, prof1.u1dbconfigs)
                end

                prof1.savedate = time()
            end

            return prof1
        end
    end

    local prof = self:NewProfile()
    prof.name = name
    prof.ptype = 'manual'
    prof.config = { u1dbaddons = true, u1dbconfigs = true }
    prof.savedate = time()

    if U1DB and U1DB.addons then
        prof.u1dbaddons = copyTable(U1DB.addons, prof.u1dbaddons)
    end

    if U1DB and U1DB.configs then
        prof.u1dbconfigs = copyTable(U1DB.configs, prof.u1dbconfigs)
    end

    table.insert(self.db.manual, 1, prof)

    return prof
end

function P:GetSharedProfile()
    if not self.db or not self.db.manual then return nil end
    local name = self:GetSharedProfileName()

    for i = 1, #self.db.manual do
        if self.db.manual[i] and self.db.manual[i].name == name then
            return self.db.manual[i]
        end
    end

    return nil
end

function P:ApplySharedToCurrent()
    if not (U1DB and U1DB.shareAddonEnable) then return end
    if not U1DB or not U1DB.addons then return end
    local prof = self:EnsureSharedProfile()
    if not prof or not prof.u1dbaddons then return end
    local applied = 0

    for k, v in pairs(prof.u1dbaddons) do
        if type(k) == "string" and (v == 0 or v == 1) then
            U1DB.addons[k] = v
            -- lnui: 修复"开启共享后 LATER 插件位置无法保存/恢复"——
            local info = U1GetAddonInfo and U1GetAddonInfo(k)

            if U1KeepProtectedEnabled(k) then
                -- lnui: 受保护插件不允许被共享启停关掉
            elseif info and info.load and info.load ~= "NORMAL" then
            else
                local curEnabled = C_AddOns.GetAddOnEnableState(k, U1PlayerGuid) >= 2
                local wantEnabled = v == 1

                if curEnabled ~= wantEnabled then
                    if wantEnabled then
                        U1EnableAddOn(k)
                    else
                        U1DisableAddOn(k)
                    end

                    applied = applied + 1
                end
            end
        end
    end

    if applied > 0 then
        U1Message(format(LOCALE_zhCN and "[共享启停]已应用 %d 个插件的启停状态" or "[共用啟停]已套用 %d 個插件的啟停狀態", applied))
    end

    -- lnui: 方案B —— 同步共享插件设置(仅覆盖共享方案中存在的键,保留角色独有设置)
    if prof.u1dbconfigs then
        U1DB.configs = U1DB.configs or {}
        local synced = 0

        for k, v in pairs(prof.u1dbconfigs) do
            if U1DB.configs[k] ~= v then
                U1DB.configs[k] = v
                synced = synced + 1
            end
        end

        if synced > 0 then
            U1Message(format(LOCALE_zhCN and "[共享启停]已同步 %d 项插件设置" or "[共用啟停]已同步 %d 項插件設定", synced))
        end
    end
end

function P:SyncToSharedProfile(name, value)
    if not (U1DB and U1DB.shareAddonEnable) then return end
    -- lnui: 启动期抑制标志 — ApplySharedToCurrent 下发期间不反向写,避免登录时
    if U1.sharedSyncReady == false then return end
    if not name or type(name) ~= "string" then return end
    local prof = self:EnsureSharedProfile()

    if prof then
        prof.u1dbaddons = prof.u1dbaddons or {}
        local key = name:lower()
        local newVal = (value == 1 or value == true) and 1 or 0

        if prof.u1dbaddons[key] ~= newVal then
            prof.u1dbaddons[key] = newVal
            -- lnui: 修复 savedate 不更新 — 方案列表永远显示创建时间,玩家以为改不了
            prof.savedate = time()
            table.sort(self.db.manual, sortByDate)
        end
    end
end

-- lnui: 方案B —— 单条设置变更同步到 sharedProfile(供 U1SaveDBValue 调用)
function P:SyncConfigToSharedProfile(cfg, value)
    if not (U1DB and U1DB.shareAddonEnable) then return end
    if U1.sharedSyncReady == false then return end
    if not cfg or not cfg._path then return end
    local prof = self:EnsureSharedProfile()

    if prof and prof.config and prof.config.u1dbconfigs then
        prof.u1dbconfigs = prof.u1dbconfigs or {}

        if prof.u1dbconfigs[cfg._path] ~= value then
            if value == nil then
                prof.u1dbconfigs[cfg._path] = nil
            else
                prof.u1dbconfigs[cfg._path] = value
            end

            prof.savedate = time()
            table.sort(self.db.manual, sortByDate)
        end
    end
end

local _origRemoveProfile = P.RemoveProfile

function P:RemoveProfile(index, ptype)

    if ptype == 'manual' and self.db.manual[index] and self:IsSharedProfile(self.db.manual[index]) then
        U1Message(LOCALE_zhCN and "[共享启停]全局通用配置受保护,不能删除。" or "[共用啟停]全帳號通用配置受保護,不能刪除。")

        return
    end

    return _origRemoveProfile(self, index, ptype)
end

local function _u1GetCharKey()
    return (UnitName'player' or '?') .. '-' .. (GetRealmName() or '?')
end

function P:BackupPreSharedAddons()
    if not U1DB or not U1DB.addons then return end
    U1DBG = U1DBG or {}
    U1DBG.preSharedBackup = U1DBG.preSharedBackup or {}
    local key = _u1GetCharKey()

    if not U1DBG.preSharedBackup[key] then
        U1DBG.preSharedBackup[key] = copyTable(U1DB.addons, U1DBG.preSharedBackup[key])
        -- lnui: 方案B —— 同时备份插件设置,关闭共享时能完整回到开启前状态
        if U1DB.configs then
            U1DBG.preSharedBackup[key].configs = copyTable(U1DB.configs, U1DBG.preSharedBackup[key].configs)
        end
    end
end

function P:RestorePreSharedAddons()
    if not U1DB then return end
    U1DBG = U1DBG or {}
    U1DBG.preSharedBackup = U1DBG.preSharedBackup or {}
    local key = _u1GetCharKey()

    if U1DBG.preSharedBackup[key] then
        U1DB.addons = copyTable(U1DBG.preSharedBackup[key], U1DB.addons)
        -- lnui: 方案B —— 同时恢复插件设置(与 addons 一致,回到开启前状态)
        if U1DBG.preSharedBackup[key].configs then
            U1DB.configs = U1DB.configs or {}
            U1DB.configs = copyTable(U1DBG.preSharedBackup[key].configs, U1DB.configs)
        end

        self:EnableOrDisableAddOn(U1DB.addons)
        local n = 0
        for k in pairs(U1DBG.preSharedBackup[key]) do if k ~= "configs" then n = n + 1 end end
        U1DBG.preSharedBackup[key] = nil
        U1Message(format(LOCALE_zhCN and "[共享启停]已恢复本角色原始启停配置(%d 个插件)。" or "[共用啟停]已恢復本角色原始啟停配置(%d 個插件)。", n))
    end
end

local backup_type = 'auto'
local backup_opts = {
    u1dbaddons = true,
    u1dbconfigs = true,
}
local _has_backed_up = false
local _player, _realm = (UnitName'player'), GetRealmName()

function P:BackupSession(key)

    if(not _has_backed_up) then
        _has_backed_up = true
    else
        return
    end

    local prof

    for index, profile in self:IterateProfiles(backup_type) do
        if(profile.name == key and profile.user == _player and profile.realm == _realm) then
            prof = profile
            break
        end
    end

    if(not prof) then
        prof = self:CreateProfile(key, backup_type)
        self:EditProfileOption(prof, backup_opts)
    end

    prof.num_addons = nil
    self:SaveProfile(prof)
end

local eventFrame = CreateFrame'Frame'
P.eventFrame = eventFrame
local reloading
eventFrame:SetScript('OnEvent', function(self, event)

    if(event == 'VARIABLES_LOADED') then
        if P.Initialize then P:Initialize() end
    elseif event == 'PLAYER_LOGIN' then
        if P.Initialize then
            self:UnregisterEvent("VARIABLES_LOADED")
            P:Initialize()
        end

        -- lnui: 启动完全结束,解除 sharedSyncReady 抑制标志
        U1.sharedSyncReady = true
        local last_time = U1DB.last_logout_time

        if last_time ~= "reload" and (last_time == nil or time() - last_time > 60 * 60) then
            if(UnitLevel("player") >= 10) then
                P:BackupSession(L["After Login"])
            end
        end
    elseif event == 'PLAYER_LOGOUT' then
        U1DB.last_logout_time = reloading and "reload" or time()
        if not reloading then U1DBG.lastReloadTime = nil end

        if(not reloading and UnitLevel("player") >= 10) then
            P:BackupSession(L["Before Logout"])
        end
    end
end)

eventFrame:RegisterEvent'VARIABLES_LOADED'
eventFrame:RegisterEvent'PLAYER_LOGOUT'
eventFrame:RegisterEvent'PLAYER_LOGIN'

local function U1MarkReloading()
    U1DBG.lastReloadTime = GetTime()
    reloading = true
end

hooksecurefunc("ReloadUI", U1MarkReloading)
-- lnui: 12.1.7 起重载走 UIReload()，这里一并挂上，否则区分不出“重载”和“登出”
if type(UIReload) == "function" then pcall(hooksecurefunc, "UIReload", U1MarkReloading) end
