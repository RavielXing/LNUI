
local type = type

local _, addon = ...

local SETTINGS = {
	growh        = { store = "db",     path = "layout.growh" },
	gap          = { store = "db",     path = "layout.gap" },
	alertMissing = { store = "db",     path = "alerts.alertMissing" },
	missingLock  = { store = "db",     path = "alerts.missingLock" },
	lock         = { store = "chardb", path = "behavior.lock" },
}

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

function addon:SetSetting(key, value)
	local info = SETTINGS[key]
	if info then
		self:SaveData(info.store, key, value)
	end
end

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
	self:ApplyScale(scale)
end

function addon:ApplyScale(scale)
	if CoreUISetScale then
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
		pos = addon.db[key]	
	end
	return pos
end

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

function addon:ApplyDefaults()
	addon:ApplyScale(addon:GetScale())
	addon:SetButtonSpacing(addon:GetSpacing())
end