local AceGUI = LibStub("AceGUI-3.0")
do
	local Type = "Aura_EditBox"
	local Version = 1
	local filterCache = {}

	local function spellFilter(self, spellID)
		if( filterCache[spellID] ~= nil ) then return filterCache[spellID] end

		if( select(9, GetSpellInfo(spellID)) > 100 ) then
			filterCache[spellID] = true

			return false
		end

		self.tooltip:SetHyperlink("spell:" .. spellID)

		for i=1, self.tooltip:NumLines() do
			local text = self.tooltip["TextLeft" .. i]

			if( text ) then
				local r, g, b = text:GetTextColor()
				r = math.floor(r + 0.10)
				g = math.floor(g + 0.10)
				b = math.floor(b + 0.10)

				if( i == 1 and ( r ~= 1 or g ~= 1 or g ~= 1 ) ) then
					filterCache[spellID] = false

					return false
				elseif( r ~= 1 or g ~= 1 or b ~= 1 ) then
					filterCache[spellID] = true

					return true
				end
			end
		end

		filterCache[spellID] = false

		return false
	end

	local function Constructor()
		local self = AceGUI:Create("Predictor_Base")
		self.spellFilter = spellFilter

		return self
	end

	AceGUI:RegisterWidgetType(Type, Constructor, Version)
end
