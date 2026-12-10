select( 2, ... ).L = setmetatable({
	["ENHANCED_MENU"] = "Enhanced Menu",
	["PRESS_TO_COPY"] = "Press CTRL + C to copy",
	["COPIED_TO_CLIP"] = "Copied to clipboard",
	["TARGET_UNAVAILABLE"] = "Character info is unavailable",
	["GUILD_INVITE"] = "Guild Invite",
	["COPY_NAME"] = "Copy Name",
	["SEND_WHO"] = "Who",
	["ARMORY_URL"] = "Armory",
	["WCL_URL"] = "WCL",
	["RAIDER_IO"] = "Raider.IO",
}, {
	__index = function(self, Key)

		if (Key ~= nil) then
			rawset(self, Key, Key)

			return Key
		end
	end
})
