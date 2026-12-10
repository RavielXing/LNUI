local type = type
local pairs = pairs
local _, addon = ...
local CFG_VARS = {
	growh        = { var = "growh" },
	gap          = { var = "gap" },
	alertMissing = { var = "alertMissing" },
	missingLock  = { var = "missingLock" },
	lock         = { var = "locked" },
}

local function ReadCfgVar(var)
	if not U1GetCfgValue then return nil end

	return U1GetCfgValue("LiteBuff", var, true)
end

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

function addon:SyncFromCfgMirror()
	if not U1GetCfgValue or type(addon.db) ~= "table" then return end
	local mirror = addon.db.u1mirror

	if type(mirror) ~= "table" then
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
			addon:SetSetting(key, now)
			changed = true
		end
	end

	local scale = ReadCfgVar("scale")

	if type(scale) == "number" and scale ~= mirror.scale then
		mirror.scale = scale
		addon:SetScale(scale * 100)
	end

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
				addon:SetButtonEnabled(key, nil)
				changed = true
			end
		end
	end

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