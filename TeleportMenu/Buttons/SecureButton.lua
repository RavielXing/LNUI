local _, tpm = ...
local SecureButton = {}
tpm.SecureButton = SecureButton
local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])
local DEFAULT_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local secureButtons = {}
local secureButtonsPool = {}

function SecureButton:SetTextureByItemId(frame, itemId)
	frame.icon:SetTexture(DEFAULT_ICON)
	local id = tonumber(itemId)
	local cachedIcon = C_Item.GetItemIconByID(id)

	if cachedIcon and cachedIcon ~= "" then
		frame.pendingIconItem = nil
		frame.icon:SetTexture(cachedIcon)

		return
	end

	local item = Item:CreateFromItemID(id)
	frame.pendingIconItem = item
	item:ContinueOnItemLoad(function()

		if frame.pendingIconItem ~= item then
			return
		end

		frame.pendingIconItem = nil
		local icon = item:GetItemIcon()
		frame.icon:SetTexture(icon)
	end)
end

local function createCooldownFrame(frame)

	if frame.cooldownFrame then
		return frame.cooldownFrame
	end

	local cooldownFrame = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
	cooldownFrame:SetAllPoints()

	function cooldownFrame:CheckCooldown(id, type)

		if type ~= "housing" and not id then
			return
		end

		local start, duration, enabled

		if type == "toy" or type == "item" then
			if not C_Item.IsItemDataCachedByID(id) then
				Item:CreateFromItemID(tonumber(id)):ContinueOnItemLoad(function()

					if self:GetParent().id == id then
						self:CheckCooldown(id, type)
					end
				end)
			end

			start, duration, enabled = C_Item.GetItemCooldown(id)
		elseif type == "housing" then
			local cdInfo = C_Housing.GetVisitCooldownInfo()
			start = cdInfo.startTime
			duration = cdInfo.duration
			enabled = cdInfo.isEnabled
		else
			local cooldown = C_Spell.GetSpellCooldown(id)
			start = cooldown.startTime
			duration = cooldown.duration
			enabled = true
		end

		if enabled and not tpm:IsSecret(duration) and duration > 0 then
			self:SetCooldown(start, duration)
		else
			self:Clear()
		end
	end

	return cooldownFrame
end

local function IsItemEquipped(id)
	return C_Item.IsEquippableItem(id) and C_Item.IsEquippedItem(id)
end

function SecureButton:UpdateEquippedHighlights()

	for _, button in ipairs(secureButtons) do
		button:UpdateEquipped()
	end
end

function SecureButton:UpdateCooldowns()

	for _, button in ipairs(secureButtons) do
		if button:IsVisible() then
			button:CheckCooldown()
		end
	end
end

local buttonEvents = CreateFrame("Frame")
buttonEvents:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
buttonEvents:RegisterEvent("SPELL_UPDATE_COOLDOWN")
buttonEvents:RegisterEvent("BAG_UPDATE_COOLDOWN")
buttonEvents:SetScript("OnEvent", function(_, event)

	if event == "PLAYER_EQUIPMENT_CHANGED" then
		SecureButton:UpdateEquippedHighlights()
	else
		SecureButton:UpdateCooldowns()
	end
end)

function SecureButton:Create(frame, buttonType, text, id, hearthstone)
	local db = tpm:GetOptions()
	local globalWidth, globalHeight = tpm:GetButtonSize()
	local button

	if next(secureButtonsPool) then
		button = table.remove(secureButtonsPool)
	else
		button = CreateFrame("Button", nil, nil, "SecureActionButtonTemplate")

		function button:Recycle()
			self.buttonType = nil
			self.id = nil
			self.hearthstone = nil
			self.pendingIconItem = nil
			self.equippedBorder:Hide()
			self:SetParent(nil)
			self:ClearAllPoints()
			self:Hide()
			table.insert(secureButtonsPool, self)

			if MasqueGroup then
				MasqueGroup:RemoveButton(self)
			end
		end

		button.icon = button:CreateTexture(nil, "BACKGROUND")
		button.icon:SetAllPoints()
		button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
		button.cooldownFrame = createCooldownFrame(button)

		function button:CheckCooldown()
			self.cooldownFrame:CheckCooldown(self.id, self.buttonType)
		end

		button.text = button:CreateFontString(nil, "OVERLAY")
		button.text:SetPoint("BOTTOM", button, "BOTTOM", 0, 5)
		button.text:SetTextColor(1, 1, 1, 1)
		button.equippedBorder = button:CreateTexture(nil, "OVERLAY")
		button.equippedBorder:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
		button.equippedBorder:SetBlendMode("ADD")
		button.equippedBorder:SetVertexColor(0, 1, 0, 0.7)
		button.equippedBorder:SetPoint("CENTER")
		button.equippedBorder:Hide()

		function button:UpdateEquipped()
			self.equippedBorder:SetShown(self.buttonType == "item" and self.id ~= nil and IsItemEquipped(self.id))
		end

		button:EnableMouse(true)
		button:RegisterForClicks("AnyDown", "AnyUp")
		button:SetAttribute("useOnKeyDown", true)
		button:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
		end)

		button:SetScript("PreClick", function(self)
			self.equipsOnClick = self.buttonType == "item" and C_Item.IsEquippableItem(self.id) and not C_Item.IsEquippedItem(self.id)
		end)

		button:SetScript("PostClick", function(self)

			if not self.equipsOnClick then
				tpm:CloseMainMenu()
			end
		end)

		button:SetScript("OnEnter", function(self)
			tpm.Tooltip:Set(self, self.buttonType, self.id, self.hearthstone)
		end)

		button:SetScript("OnShow", function(self)
			self:CheckCooldown()
		end)

		table.insert(secureButtons, button)
	end

	button.buttonType = buttonType
	button.id = id
	button.hearthstone = hearthstone
	button.text:Hide()

	if db["Button:Text:Show"] == true and text then
		button.text:SetFont(STANDARD_TEXT_FONT, db["Button:Text:Size"], "OUTLINE")
		button.text:SetText(text)
		button.text:Show()
	end

	button:CheckCooldown()

	if buttonType == "spell" then
		local spellTexture = C_Spell.GetSpellTexture(id)
		button.icon:SetTexture(spellTexture)
	else
		self:SetTextureByItemId(button, id)
	end

	local zoomFactor = tpm.TEXTURE_SCALE
	local offset = zoomFactor / 2
	button.icon:SetTexCoord(offset, 1-offset, offset, 1-offset)
	button:SetAttribute("type", buttonType)

	if buttonType == "item" then
		button:SetAttribute(buttonType, "item:" .. id)
	else
		button:SetAttribute(buttonType, id)
	end

	button:SetParent(frame)
	button:SetSize(globalWidth, globalHeight)
	button.equippedBorder:SetSize(globalWidth * 62 / 36, globalHeight * 62 / 36)
	button:UpdateEquipped()
	button:SetFrameStrata("HIGH")
	button:SetFrameLevel(102)

	if MasqueGroup then
		MasqueGroup:AddButton(button, { Icon = button.icon, Cooldown = button.cooldownFrame, Highlight = button:GetHighlightTexture() })
	end

	button:Show()

	return button
end

function SecureButton:RecycleAll()

	for _, secureButton in ipairs(secureButtons) do
		secureButton:Recycle()
	end
end
