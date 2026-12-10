local addonName, ns = ...
if not DoesTemplateExist("CustomAuraContainerTemplate") then return end
ns.Debug = false
local SPELL_ALIAS = {
	[1277420] = 263725,
	[1277421] = 263725,
	[1277422] = 263725,
	[126084]  = 44544,
	[361519]  = { 369299, 392268 ,359618},
	[1256579] = false,
	[128654] = 114255,
	[458213] = 54149,
}
local EXCLUSIVE_PAIRS = {
	{ "114255-1-1", "198069-1-1" },
	{ "128654-2-1", "198069-2-1" },
}
local RESTORE_BY_SPELL = {}

for _, pair in ipairs(EXCLUSIVE_PAIRS) do
	local a, b = pair[1], pair[2]
	local aSpell = tonumber(a:match("^(%d+)"))
	local bSpell = tonumber(b:match("^(%d+)"))

	if aSpell then
		RESTORE_BY_SPELL[aSpell] = RESTORE_BY_SPELL[aSpell] or {}
		table.insert(RESTORE_BY_SPELL[aSpell], b)
	end

	if bSpell then
		RESTORE_BY_SPELL[bSpell] = RESTORE_BY_SPELL[bSpell] or {}
		table.insert(RESTORE_BY_SPELL[bSpell], a)
	end
end

ns.cdTexts = {}
local slots = {}
local size = SpellActivationOverlayFrame:GetSize()
local SIDE_DIR = {
	[1] = -1,
	[7] = -1,
	[2] = 1,
	[8] = 1,
}
local VERT_DIR = {
	[3] = 1,
	[4] = -1,
}

local function GetSideOffset(position)
	local dir = SIDE_DIR[position]
	if not dir then return 0 end

	return dir * (SpellAlertTimerDB.hOffset or 5)
end

local function GetVertOffset(position)
	local dir = VERT_DIR[position]
	if not dir then return 0 end

	return dir * (SpellAlertTimerDB.vOffset or 5)
end

local function GetOrCreateContainer(spellID, position, scale, overlay)
	local key = spellID .. "-" .. position .. "-" .. scale
	if ns.Debug then print(key) end
	local container = slots[key]

	if not container then
		local filter = SPELL_ALIAS[spellID]

		if filter == false then
			return
		end

		local includeSet

		if type(filter) == "table" then
			includeSet = {}
			for _, id in pairs(filter) do includeSet[id] = true end
		else
			includeSet = { [filter or spellID] = true }
		end

		container = CreateFrame("AuraContainer", nil, SpellActivationOverlayFrame, "CustomAuraContainerTemplate")
		container.overlaySpellID = spellID
		container.overlayRef = overlay
		container.position = position
		container.scale = scale
		container:AddAuraGroup("cd", "HELPFUL|PLAYER", {
			maxFrameCount = 1,
			candidateFilters = { includeSpellIDs = includeSet },
			initializeFrame = function(btn)
				btn:SetSize(size, size)
				btn:SetMouseMotionEnabled(false)
				local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
				cd:SetAllPoints(btn)
				cd:SetDrawSwipe(false)
				cd:SetDrawBling(false)
				cd:SetDrawEdge(false)
				cd:SetHideCountdownNumbers(false)
				cd:SetCountdownMillisecondsThreshold(10)
				local cdText = cd:GetCountdownFontString()

				if cdText then
					local fontFile = (ns.GetEffectiveFont and ns.GetEffectiveFont()) or STANDARD_TEXT_FONT
					btn.fontFile = fontFile
					cdText:SetFont(fontFile, SpellAlertTimerDB.scale * scale, SpellAlertTimerDB.outline or "OUTLINE")
					btn.overlayScale = scale
					ns.cdTexts[btn] = cdText
				end

				btn:SetDurationCooldown(cd)
			end,
		})
		container:SetUnit("player")
		slots[key] = container
	end

	local sideOffset = GetSideOffset(position)
	local vertOffset = GetVertOffset(position)
	container:SetPoint("CENTER", overlay, "CENTER", sideOffset * scale, vertOffset * scale)
	container:Show()

	for _, pair in ipairs(EXCLUSIVE_PAIRS) do
		local a, b = pair[1], pair[2]

		if key == a then
			if slots[b] then slots[b]:Hide() end
		elseif key == b then
			if slots[a] then slots[a]:Hide() end
		end
	end
end

hooksecurefunc(SpellActivationOverlayFrame, "ShowOverlay", function(self, spellID, texturePath, position, scale, r, g, b)
	if not spellID then return end
	local overlay = self:GetOverlay(spellID, position)
	if not overlay then return end
	GetOrCreateContainer(spellID, position, scale, overlay)
end)

hooksecurefunc(SpellActivationOverlayFrame, "HideOverlays", function(self, spellID)

	for _, container in pairs(slots) do
		if container.overlaySpellID == spellID then
			container:Hide()
			container:ClearAllPoints()
		end
	end

	for _, rivalKey in ipairs(RESTORE_BY_SPELL[spellID] or {}) do
		if slots[rivalKey] then slots[rivalKey]:Show() end
	end
end)

hooksecurefunc(SpellActivationOverlayFrame, "HideAllOverlays", function(self)

	for _, container in pairs(slots) do
		container:Hide()
	end
end)

local styleHandle

function ns.ApplyCDStyle()
	local failed = false
	local warnText = GetLocale():match("^zh") and "修改失败，环境受限" or "Modification failed, environment restricted"

	for btn, cdText in pairs(ns.cdTexts) do
		local ok = pcall(function()
			cdText:SetFont(
				(ns.GetEffectiveFont and ns.GetEffectiveFont()) or STANDARD_TEXT_FONT,
				SpellAlertTimerDB.scale * (btn.overlayScale or 1),
				SpellAlertTimerDB.outline or "OUTLINE"
			)
		end)

		if not ok then
			failed = true
			UIErrorsFrame:AddExternalWarningMessage(warnText)
		end
	end

	if failed and not styleHandle then
		styleHandle = EventRegistry:RegisterFrameEventAndCallbackWithHandle("ADDON_RESTRICTION_STATE_CHANGED", function(_, _, state)
			if state ~= Enum.AddOnRestrictionState.Inactive then return end

			if ns.ApplyCDStyle() then
				styleHandle:Unregister()
				styleHandle = nil
			end
		end)
	end

	return not failed
end

function ns.UpdateOffset(value)

	for _, container in pairs(slots) do
		if container.overlayRef and container.overlayRef:IsShown() then
			local sideOffset = GetSideOffset(container.position)
			local vertOffset = GetVertOffset(container.position)
			container:ClearAllPoints()
			container:SetPoint("CENTER", container.overlayRef, "CENTER", sideOffset * container.scale, vertOffset * container.scale)
		end
	end
end