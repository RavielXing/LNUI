local addonName, addon = ...

addon.panel = CreateFrame('Frame', addonName .. 'Panel')
addon.panel:Hide()
addon.panel.name = addonName

local panel = addon.panel

local title = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLargeLeft')
title:SetPoint('TOPLEFT', 16, -16)
title:SetText(addonName)

local subTitle = panel:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmallLeft')
subTitle:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -8)
subTitle:SetText(addon.version)

panel:SetScript('OnShow', function(self)
	local loaded, reason = C_AddOns.LoadAddOn(addonName .. '_Config')

	if not loaded then
		if not self.errorText then
			self.errorText = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightLeft')
			self.errorText:SetPoint('TOPLEFT', 16, -76)
		end
		self.errorText:SetText('Unable to load ' .. addonName .. '_Config: ' .. (_G['ADDON_' .. reason] or '?'):lower())
	end
end)

local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
Settings.RegisterAddOnCategory(category)
