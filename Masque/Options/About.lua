
local _, Core = ...


local table_concat, tostring = table.concat, tostring


local Setup = Core.Setup


local COLOR_2 = "|cffa335ee" 
local COLOR_3 = "|cff0070dd" 

local Supporters = {
	COLOR_2.."ElectricPulse|r",
	COLOR_2.."Qissi|r",
	COLOR_2.."SandTrout|r",
	COLOR_3.."Aevari|r",
	COLOR_3.."Amenitra|r",
	COLOR_3.."Mayron|r",
	COLOR_3.."S9th|r",
	COLOR_3.."Stormseer|r",
}


function Setup.About(self)
	local L = self.Locale

	local CRLF = Core.CRLF

	local Desc = L["Masque is a skinning engine for button-based add-ons."].." "..
		L["You must have an add-on that supports Masque installed to use it."].." "..
		L["For more information, please visit one of the sites listed below."]..CRLF

	local Options = {
		type = "group",
		name = L["About Masque"],
		desc = "|cffffffff"..L["Select to view."].."|r",
		order = 3,
		args = {
			Head = {
				type = "header",
				name = L["About Masque"],
				order = 1,
				disabled = true,
				dialogControl = "SFX-Header",
			},
			Desc = {
				type = "description",
				name = Desc,
				order = 2,
				fontSize = "medium",
			},
			Info = {
				type = "group",
				name = "",
				order = 3,
				inline = true,
				get  = self.GetArg,
				set  = self.NoOp,
				args = {
					Version = {
						type = "input",
						name = L["Version"],
						arg  = tostring(self.Version),
						order = 1,
						disabled = true,
						dialogControl = "SFX-Info",
					},
					API = {
						type = "input",
						name = L["API"],
						arg  = tostring(self.API_VERSION),
						order = 2,
						disabled = true,
						dialogControl = "SFX-Info",
					},
					SPC0 = {
						type = "description",
						name = " ",
						order = 3,
					},
				},
			},
		},
	}

	local args = Options.args.Info.args

	local Authors = self.Authors
	local Websites = self.Websites

	local Order = 4
	local Count

	Count = #Authors
	if Count > 0 then
		for i = 1, Count do
			local Name = (i == 1 and L["Authors"]) or ""
			local Key = "Author"..i
			args[Key] = {
				type = "input",
				name = Name,
				arg  = Authors[i],
				order = Order,
				disabled = true,
				dialogControl = "SFX-Info",
			}
			Order = Order + 1
		end
		args["SPC"..Order] = {
			type = "description",
			name = " ",
			order = Order,
		}
		Order = Order + 1
	end

	args.Discord = {
		type = "input",
		name = L["Discord"],
		arg  = self.Discord,
		order = Order,
		dialogControl = "SFX-Info-URL",
	}
	Order = Order + 1

	args["SPC"..Order] = {
		type = "description",
		name = " ",
		order = Order,
	}
	Order = Order + 1

	Count = #Websites
	if Count > 0 then
		for i = 1, Count do
			local Name = (i == 1 and L["Websites"]) or ""
			local Key = "Website"..i
			args[Key] = {
				type = "input",
				name = Name,
				arg  = Websites[i],
				order = Order,
				dialogControl = "SFX-Info-URL",
			}
			Order = Order + 1
		end
		args["SPC"..Order] = {
			type = "description",
			name = " ",
			order = Order,
		}
		Order = Order + 1
	end

	args.Supporters = {
		type = "input",
		name = L["Supporters"],
		arg  = table_concat(Supporters, ", "),
		order = Order,
		disabled = true,
		dialogControl = "SFX-Info",
	}

	self.Options.args.Core.args.About = Options

	Setup.About = nil
end
