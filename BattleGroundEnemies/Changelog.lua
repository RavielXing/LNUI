---@type string
local AddonName = ...
---@class Data
local Data = select(2, ...)


Data.changelog = {
	{
		Version = "11.0.5.9",
		General = "This version fixes errors and bugs",
		Sections = {
			{
				Header = "Bugfix",
				Entries = {
					"Fixed bug leading to allies not being updated correctly after teammates changed, mostly noticable in solo shuffle.",
					"Fixed error/bug when using test or editmode in arena.",
					"Fixed respawn timer not resetting."
				}
			},
		}
	}
}
