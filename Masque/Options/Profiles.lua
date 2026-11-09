
local MASQUE, Core = ...


local pairs = pairs


local Setup = Core.Setup


function Setup.Profiles(self)
	local L = self.Locale

	local Options = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
	Options.name = L["Profile Settings"]
	Options.order = -1

	if Core.db.profile.Interface.ProfileFontFix then
		local args = Options.args
		for _, arg in pairs(args) do
			local type = arg.type
			if type and type == "description" then
				arg.fontSize = "medium"
			end
		end
	end

	local LIB_LDS = self.LIB_LDS

	if LIB_LDS then
		LIB_LDS:EnhanceOptions(Options, self.db)
	end

	self.Options.args.Profiles = Options

	local Path = "Profiles"
	self:AddOptionsPanel(Path, self.LIB_ACD:AddToBlizOptions(MASQUE, L["Profile Settings"], MASQUE, Path))

	Setup.Profiles = nil
end
