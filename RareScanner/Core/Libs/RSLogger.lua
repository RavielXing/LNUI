local ADDON_NAME, private = ...
local LibTime = LibStub("LibTime-1.0")
local RSLogger = private.NewLib("RareScannerLogger")
local RSConstants = private.ImportLib("RareScannerConstants")

function RSLogger:CreateChatFrame(name)

	if (self.RARESCANNER_CHAT_FRAME) then
		local curChatName = GetChatWindowInfo(self.RARESCANNER_CHAT_FRAME:GetID());

		if (curChatName ~= COMBAT_LOG and curChatName ~= COMMUNITIES_DEFAULT_CHANNEL_NAME) then
			FCF_Close(self.RARESCANNER_CHAT_FRAME);
		end
	end

	if (name) then
		local exists = false

		for i = 1, NUM_CHAT_WINDOWS do
			local chatName, _, _, _, _, _, shown, _, _, _ = GetChatWindowInfo(i);

			if (chatName == name) then
				self.RARESCANNER_CHAT_FRAME = _G["ChatFrame"..i]

				if (not shown) then
					SetChatWindowShown(i, true);
					FCF_DockFrame(self.RARESCANNER_CHAT_FRAME, i, true)

					if (ChatFrame1) then
						FCF_SelectDockFrame(ChatFrame1)
					end
				end

				exists = true
				break
			end
		end

		if (not exists) then
			self.RARESCANNER_CHAT_FRAME = FCF_OpenNewWindow(name)
			ChatFrame_RemoveAllMessageGroups(self.RARESCANNER_CHAT_FRAME)
			ChatFrame_RemoveAllChannels(self.RARESCANNER_CHAT_FRAME)

			if (ChatFrame1) then
				FCF_SelectDockFrame(ChatFrame1)
			end
		end
	else
		self.RARESCANNER_CHAT_FRAME = nil
	end
end

function RSLogger:PrintMessage(message)
	local printMessage

	if (private.db.display.displayTimestampChatMessage) then
		local timeStamp = LibTime.GetTimeString("LocalTime",true,true)
		printMessage = string.format("|cFFFFFF00%s", message)  --lnui
	else
		printMessage = string.format("|cFFFFFF00%s", message)  --lnui
	end

	if (self.RARESCANNER_CHAT_FRAME) then
		self.RARESCANNER_CHAT_FRAME:AddMessage(printMessage)
	else
		print(printMessage)
	end
end

function RSLogger:PrintDebugMessage(message)

	if (RSConstants.DEBUG_MODE) then
		local printMessage = string.format("|cFFDC143C[RareScanner]: |cFFFFFFFF%s", tostring(message))

		if (self.RARESCANNER_CHAT_FRAME) then
			self.RARESCANNER_CHAT_FRAME:AddMessage(printMessage)
		else
			print(printMessage)
		end
	end
end

function RSLogger:PrintDebugMessageEntityID(receivedEntityID, message)

	if (RSConstants.DEBUG_MODE and receivedEntityID and RSConstants.MAP_ENTITY_ID) then
		if (receivedEntityID == RSConstants.MAP_ENTITY_ID) then
			RSLogger:PrintDebugMessage(message)
		end
	end
end

function RSLogger:PrintDebugMessageItemID(receivedItemID, message)

	if (RSConstants.DEBUG_MODE and receivedItemID and RSConstants.LOOT_ITEM_ID) then
		if (receivedItemID == RSConstants.LOOT_ITEM_ID) then
			RSLogger:PrintDebugMessage(message)
		end
	end
end

function RSLogger:PrintTelemetryMessage(message)
	local printMessage = string.format("|cFFFFFF00%s", tostring(message))

	if (self.RARESCANNER_CHAT_FRAME) then
		self.RARESCANNER_CHAT_FRAME:AddMessage(printMessage)
	else
		print(printMessage)
	end
end

function RSLogger:PrintTelemetryDebugMessage(message)

	if (RSConstants.DEBUG_MODE) then
		local printMessage = string.format("|cFFDC143C[RareScanner]: |cFFFFFFFF%s", tostring(message))

		if (self.RARESCANNER_CHAT_FRAME) then
			self.RARESCANNER_CHAT_FRAME:AddMessage(printMessage)
		else
			print(printMessage)
		end
	end
end
