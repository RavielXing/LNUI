------------------------------------------------------------
-- CfgSync.lua
--
-- Abin
-- 2011/11/13
--
-- 与163UI方案的对账: 它那边的方案换过, 就把那套值抄进插件存档
------------------------------------------------------------

local type = type
local pairs = pairs

local _, addon = ...

-- 163UI那边的选项名(插件这边的键 -> 面板里的var)
local CFG_VARS = {
	growh        = { var = "growh" },
	gap          = { var = "gap" },
	alertMissing = { var = "alertMissing" },
	missingLock  = { var = "missingLock" },
	lock         = { var = "locked" },
}

-- 读163UI那边存的选项值; 没有163UI(单体环境)或没有这个选项就nil
local function ReadCfgVar(var)
	if not U1GetCfgValue then return nil end
	return U1GetCfgValue("LiteBuff", var, true)
end

-- 163UI记的主框位置(数组:1=left 2=top 3=宽 4=高, 6..10=锚点);
-- 它的frames机制在插件加载时会恢复一次, 但这里只拿它当"方案换过位置"的信号
local function ReadCfgFramePos()
	local frames = U1DB and U1DB.frames
	return frames and frames["LiteBuffFrame"]
end

local function CopyFlat(t)
	local out = {}
	if type(t) == "table" then
		for k, v in pairs(t) do out[k] = v end
	end
	return out
end

local function SameFlat(a, b)
	local na, nb = 0, 0
	for k, v in pairs(a) do
		na = na + 1
		if b[k] ~= v then return false end
	end
	for _ in pairs(b) do nb = nb + 1 end
	return na == nb
end

-- 跟163UI那边的对账: 它的方案(配置文件)换过, 就把它那套值抄进插件存档。
-- 正本始终是插件存档, 这里只认"163UI那边变过"这个信号。
-- 快照存在db.u1mirror: 没有快照(新装/刚删过存档)一律不抄, 这样"删存档=回默认"永远成立。
function addon:SyncFromCfgMirror()
	if not U1GetCfgValue or type(addon.db) ~= "table" then return end

	local mirror = addon.db.u1mirror
	if type(mirror) ~= "table" then
		-- 第一次见: 只记快照, 一个字都不抄
		mirror = {}
		addon.db.u1mirror = mirror
		for key, data in pairs(CFG_VARS) do
			mirror[key] = ReadCfgVar(data.var)
		end
		local scale = ReadCfgVar("scale")
		mirror.scale = type(scale) == "number" and scale or nil
		mirror.enabled = CopyFlat(ReadCfgVar("enabled"))
		return
	end

	local changed = false
	for key, data in pairs(CFG_VARS) do
		local now = ReadCfgVar(data.var)
		if now ~= mirror[key] then
			mirror[key] = now
			-- 对面清成默认(nil)时就把记录也清掉, 跟着默认走
			addon:SetSetting(key, now)
			changed = true
		end
	end

	local scale = ReadCfgVar("scale")
	if type(scale) == "number" and scale ~= mirror.scale then
		mirror.scale = scale
		addon:SetScale(scale * 100)
	end

	-- 每个按钮的开关是一张表, 逐项对
	-- 163UI那边的var从disabled改成了enabled: 升级后头一回还没有enabled快照, 只记快照不抄,
	-- 正本(角色档里刚迁移好的enabled)优先; mirror.disabled留着不动, 退回旧版时旧版还能对上
	local nowTable = CopyFlat(ReadCfgVar("enabled"))
	local oldTable = mirror.enabled
	if type(oldTable) ~= "table" then
		mirror.enabled = nowTable
	elseif not SameFlat(nowTable, oldTable) then
		mirror.enabled = nowTable
		for key, checked in pairs(nowTable) do
			if (checked and true or false) ~= addon:IsButtonEnabled(key) then
				addon:SetButtonEnabled(key, checked)
				changed = true
			end
		end
		for key in pairs(oldTable) do
			if nowTable[key] == nil then
				-- 对面这项没了(退回默认): 我们的记录也清掉
				addon:SetButtonEnabled(key, nil)
				changed = true
			end
		end
	end

	-- 主框位置: 163UI那边记的是left/top, 抄成我们那套锚点
	local nowPos = CopyFlat(ReadCfgFramePos())
	if not SameFlat(nowPos, mirror.frames or {}) then
		mirror.frames = nowPos
		if type(nowPos[1]) == "number" and type(nowPos[2]) == "number" then
			addon:SavePosition("framePos", "TOPLEFT", "BOTTOMLEFT", nowPos[1], nowPos[2])
		end
	end

	if changed and addon.RefreshLiteBuffs then
		addon:RefreshLiteBuffs()
	end
end