local AceGUI = LibStub("AceGUI-3.0")
do
	local Type = "Spell_EditBox"
	local Version = 3

	local function Constructor()
		return AceGUI:Create("Predictor_Base")
	end
	
	AceGUI:RegisterWidgetType(Type, Constructor, Version)
end
