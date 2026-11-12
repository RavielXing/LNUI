------------------------------------------------------------
-- WhisperPop.lua
--
-- Abin
-- 2015-9-16
------------------------------------------------------------

local addon = WhisperPop
local L = addon.L

local GRAY_NONE = "|cff9d9d9d"..NONE.."|r"

local plugin
local ticker
local lastUnreadDisplayName
local registered

local function RegisterBroker()
	if registered then
		return true
	end
	local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
	if not LDB then
		return false
	end

	plugin = LDB:NewDataObject("LDB_WhisperPop", {
		type 		= "data source",
		category	= "Chat/Communication",
		icon 		= addon.ICON_FILE,
		label		= "WhisperPop",
		text		= GRAY_NONE,
		OnClick 	= function() addon:ToggleFrame() end
	})
	if not plugin then
		return false
	end

	registered = true
	ticker = addon:EmbedEventObject()

	function ticker:OnTick()
		self.hidden = not self.hidden
		if self.hidden then
			plugin.icon = ""
		else
			plugin.icon = addon.ICON_FILE
		end
	end

	function plugin.OnTooltipShow(tooltip)
		tooltip:AddLine(L["title"])
		addon:AddTooltipText(tooltip)
	end

	addon:RegisterEventCallback("OnListUpdate", function()
		local newName = addon:GetNewMessage()
		if newName and newName == lastUnreadDisplayName then
			return
		end
		plugin.displayName = newName and "|cff00ff00"..newName.."|r" or GRAY_NONE
		plugin.text = plugin.displayName

		if newName then
			if newName ~= lastUnreadDisplayName then
				lastUnreadDisplayName = newName
				ticker.hidden = true
				ticker:RegisterTick(0.6)
			end
		else
			lastUnreadDisplayName = nil
			ticker:UnregisterTick()
			plugin.icon = addon.ICON_FILE
		end
	end)

	return true
end

if not RegisterBroker() then
	local waiter = CreateFrame("Frame")
	waiter:RegisterEvent("PLAYER_LOGIN")
	waiter:SetScript("OnEvent", function(self)
		self:UnregisterAllEvents()
		self:SetScript("OnEvent", nil)
		RegisterBroker()
	end)
end
