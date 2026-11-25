------------------------------------------------------------
-- Settings.lua
--
-- Abin
-- 2011/11/13
--
-- 用户设置读写: 布局/行为选项、缩放、间距、框体位置
------------------------------------------------------------

local type = type
local InCombatLockdown = InCombatLockdown

local _, addon = ...

-- 用户设置: 正本永远在插件自己的存档里, 面板(163UI/原生)只是入口
-- 键 -> 存哪个表 + 对应DEFAULTS里的位置
local SETTINGS = {
	growh        = { store = "db",     path = "layout.growh" },
	gap          = { store = "db",     path = "layout.gap" },
	alertMissing = { store = "db",     path = "alerts.alertMissing" },
	missingLock  = { store = "db",     path = "alerts.missingLock" },
	lock         = { store = "chardb", path = "behavior.lock" },
}

-- 读设置: 存档里有记录听存档, 没记录落到默认值
-- 别直接LoadData: 那样默认值只在"nil恰好等于false"时才碰巧对
function addon:GetSetting(key)
	local info = SETTINGS[key]
	if not info then return end
	local saved = self:LoadData(info.store, key)
	if saved ~= nil then
		return saved
	end
	local group, name = info.path:match("^(%a+)%.(%a+)$")
	local defaults = group and self.DEFAULTS[group]
	return defaults and defaults[name]
end

-- 写设置: 只落插件存档, 表现由调用方自己刷新
function addon:SetSetting(key, value)
	local info = SETTINGS[key]
	if info then
		self:SaveData(info.store, key, value)
	end
end

-- 缩放: 存档里是百分比(80=80%), 面板上显示倍数
function addon:GetScale()
	local scale = self:LoadData("db", "scale")
	if type(scale) ~= "number" or scale < self.TUNING.scaleMin or scale > self.TUNING.scaleMax then
		return self.DEFAULTS.layout.scale
	end
	return scale
end

function addon:SetScale(scale)
	if type(scale) ~= "number" or scale < self.TUNING.scaleMin or scale > self.TUNING.scaleMax then
		scale = self.DEFAULTS.layout.scale
	end
	self:SaveData("db", "scale", scale)
	-- 主框是安全框体, 战斗中改缩放会被拦: 先记下, 脱战由ApplyPendingButtonStates补上(同间距)
	if InCombatLockdown() then
		self.pendingScale = scale
		return
	end
	self.pendingScale = nil
	self:ApplyScale(scale)
end

-- 只把缩放应用到框体, 不动存档(首装落地用它, 这样没动过的项一直"跟随默认")
function addon:ApplyScale(scale)
	if CoreUISetScale then
		-- 163UI在的时候用它那个: 缩放时保持左上角位置不变
		CoreUISetScale(self.frame, scale / 100)
	else
		self.frame:SetScale(scale / 100)
	end
end

function addon:GetSpacing()
	local spacing = self:LoadData("db", "spacing")
	if type(spacing) ~= "number" or spacing < 0 then
		return self.DEFAULTS.layout.spacing
	end
	return spacing
end

-- 位置存档(主框framePos、缺失提示missingAlertPos)一律按角色存;
-- (or addon.db只是兜底: 两份存档在同一次ADDON_LOADED里一起建好)
function addon:PositionDB()
	return addon.chardb or addon.db
end

function addon:SavePosition(key, point, relativePoint, x, y)
	local pdb = addon:PositionDB()
	if pdb then
		pdb[key] = { point = point, relativePoint = relativePoint, x = x, y = y }
		return 1
	end
end

function addon:LoadPosition(key)
	local pdb = addon:PositionDB()
	local pos = pdb and pdb[key]
	if not pos and pdb ~= addon.db and addon.db then
		pos = addon.db[key]	-- 角色档没记录: 用账号档里的老共用位置当起点(只读不搬)
	end
	return pos
end

-- 主框位置只认插件存档: 有记录就摆过去, 没记录摆回默认锚点。
-- 163UI的方案换了位置会由SyncFromCfgMirror抄进存档, 这里不直接听它的。
function addon:SettleFramePosition()
	local frame = self.frame
	if not frame then return end

	local saved = self:LoadPosition("framePos")
	frame:ClearAllPoints()
	if saved then
		frame:SetPoint(saved.point or "BOTTOM", UIParent, saved.relativePoint or "BOTTOM",
			saved.x or 0, saved.y or 0)
	else
		local anchor = self.DEFAULTS.layout.anchor
		frame:SetPoint(anchor[1], UIParent, anchor[1], anchor[2], anchor[3])
	end
end

-- 老版本的选项值存在163UI自己的存档里(litebuff/xxx), 这一版起正本收到插件存档,
-- 那份老值一律不管: 插件这边没记录就是默认值, 谁也不许从163UI往回抄(不然"删存档=回默认"就不成立)
function addon:ApplyDefaults()
	addon:ApplyScale(addon:GetScale())
	addon:SetButtonSpacing(addon:GetSpacing())
end