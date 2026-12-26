local _, tpm = ...

local L = LibStub("AceLocale-3.0"):GetLocale("TeleportMenu")
local MSQ = LibStub("Masque", true)
local MasqueGroup = MSQ and MSQ:Group(L["ADDON_NAME"])

local db = {}
local APPEND = L["AddonNamePrint"]
local globalWidth, globalHeight = 40, 40
tpm.TEXTURE_SCALE = 0

function tpm:GetButtonSize()
	return globalWidth, globalHeight
end

local IsSpellKnown = C_SpellBook.IsSpellKnown

local issecretvalue = issecretvalue or function() return false end
function tpm:IsSecret(value)
	return issecretvalue(value)
end

tpm.AvailableSeasonalTeleports = {}

local shortNames = {
	[410080] = L["The Vortex Pinnacle"],
	[424142] = L["Throne of the Tides"],
	[445424] = L["Grim Batol"],
	[1254555] = L["Pit of Saron"],
	[131204] = L["Temple of the Jade Serpent"],
	[131205] = L["Stormstout Brewery"],
	[131206] = L["Shado-Pan Monastery"],
	[131222] = L["Mogu'shan Palace"],
	[131225] = L["Gate of the Setting Sun"],
	[131228] = L["Siege of Niuzao Temple"],
	[131229] = L["Scarlet Monastery"],
	[131231] = L["Scarlet Halls"],
	[131232] = L["Scholomance"],
	[159901] = L["The Everbloom"],
	[159899] = L["Shadowmoon Burial Grounds"],
	[159900] = L["Grimrail Depot"],
	[159896] = L["Iron Docks"],
	[159895] = L["Bloodmaul Slag Mines"],
	[159897] = L["Auchindoun"],
	[159898] = L["Skyreach"],
	[159902] = L["Upper Blackrock Spire"],
	[1254557] = L["Skyreach"],
	[393764] = L["Halls of Valor"],
	[410078] = L["Neltharion's Lair"],
	[393766] = L["Court of Stars"],
	[373262] = L["Karazhan"],
	[424153] = L["Black Rook Hold"],
	[424163] = L["Darkheart Thicket"],
	[1254551] = L["Seat of the Triumvirate"],
	[410071] = L["Freehold"],
	[410074] = L["The Underrot"],
	[373274] = L["Mechagon"],
	[424167] = L["Waycrest Manor"],
	[424187] = L["Atal'Dazar"],
	[445418] = L["Siege of Boralus"],
	[464256] = L["Siege of Boralus"],
	[467553] = L["The MOTHERLODE!!"],
	[467555] = L["The MOTHERLODE!!"],
	[1286828] = L["Temple of Sethraliss"],
	[1286831] = L["Kings' Rest"],
	[354462] = L["The Necrotic Wake"],
	[354463] = L["Plaguefall"],
	[354464] = L["Mists of Tirna Scithe"],
	[354465] = L["Halls of Atonement"],
	[354466] = L["Bastion"],
	[354467] = L["Theater of Pain"],
	[354468] = L["De Other Side"],
	[354469] = L["Sanguine Depths"],
	[367416] = L["Tazavesh, the Veiled Market"],
	[373190] = L["Castle Nathria"],
	[373191] = L["Sanctum of Domination"],
	[373192] = L["Sepulcher of the First Ones"],
	[393256] = L["Ruby Life Pools"],
	[393262] = L["The Nokhud Offensive"],
	[393267] = L["Brackenhide Hollow"],
	[393273] = L["Algeth'ar Academy"],
	[393276] = L["Neltharus"],
	[393279] = L["The Azure Vault"],
	[393283] = L["Halls of Infusion"],
	[393222] = L["Uldaman"],
	[424197] = L["Dawn of the Infinite"],
	[432254] = L["Vault of the Incarnates"],
	[432257] = L["Aberrus, the Shadowed Crucible"],
	[432258] = L["Amirdrassil, the Dream's Hope"],
	[445416] = L["City of Threads"],
	[445414] = L["The Dawnbreaker"],
	[445269] = L["The Stonevault"],
	[445443] = L["The Rookery"],
	[445440] = L["Cinderbrew Meadery"],
	[445444] = L["Priory of the Sacred Flame"],
	[445417] = L["Ara-Kara, City of Echoes"],
	[445441] = L["Darkflame Cleft"],
	[1216786] = L["Operation: Floodgate"],
	[1237215] = L["Eco-Dome Al'dani"],
	[1226482] = L["Liberation of Undermine"],
	[1239155] = L["Manaforge Omega"],
	[1254400] = L["Windrunner Spire"],
	[1254559] = L["Maisara Caverns"],
	[1254563] = L["Nexus-Point Xenas"],
	[1254572] = L["Magisters' Terrace"],
	[1286801] = L["The Blinding Vale"],
	[1286804] = L["Voidscar Arena"],
	[1286807] = L["Den of Nalorakk"],
	[1286809] = L["Murder Row"],
	[1286812] = L["Altar of Fangs"],
	[3561] = L["Stormwind"],
	[3562] = L["Ironforge"],
	[3563] = L["Undercity"],
	[3565] = L["Darnassus"],
	[3566] = L["Thunder Bluff"],
	[3567] = L["Orgrimmar"],
	[32271] = L["Exodar"],
	[32272] = L["Silvermoon"],
	[33690] = L["Shattrath"],
	[35715] = L["Shattrath"],
	[49358] = L["Stonard"],
	[49359] = L["Theramore"],
	[53140] = L["Dalaran - Northrend"],
	[88342] = L["Tol Barad"],
	[88344] = L["Tol Barad"],
	[120145] = L["Dalaran - Ancient"],
	[132621] = L["Vale of Eternal Blossoms"],
	[132627] = L["Vale of Eternal Blossoms"],
	[176242] = L["Warspear"],
	[176248] = L["Stormshield"],
	[193759] = L["Hall of the Guardian"],
	[224869] = L["Dalaran - Broken Isles"],
	[281403] = L["Boralus"],
	[281404] = L["Dazar'alor"],
	[344587] = L["Oribos"],
	[395277] = L["Valdrakken"],
	[446540] = L["Dornogal"],
	[1259190] = L["Silvermoon City"],
	[10059] = L["Stormwind"],
	[11416] = L["Ironforge"],
	[11417] = L["Orgrimmar"],
	[11418] = L["Undercity"],
	[11419] = L["Darnassus"],
	[11420] = L["Thunder Bluff"],
	[32266] = L["Exodar"],
	[32267] = L["Silvermoon"],
	[33691] = L["Shattrath"],
	[35717] = L["Shattrath"],
	[49360] = L["Theramore"],
	[49361] = L["Stonard"],
	[53142] = L["Dalaran - Northrend"],
	[88345] = L["Tol Barad"],
	[88346] = L["Tol Barad"],
	[120146] = L["Dalaran - Ancient"],
	[132620] = L["Vale of Eternal Blossoms"],
	[132626] = L["Vale of Eternal Blossoms"],
	[176244] = L["Warspear"],
	[176246] = L["Stormshield"],
	[224871] = L["Dalaran - Broken Isles"],
	[281400] = L["Boralus"],
	[281402] = L["Dazar'alor"],
	[344597] = L["Oribos"],
	[395289] = L["Valdrakken"],
	[446534] = L["Dornogal"],
	[1259194] = L["Silvermoon City"],
}

local tpTable = {
	{ id = 6948, type = "item", hearthstone = true },
	{ id = 1233637, type = "housing", faction = "Alliance"},
	{ id = 1233637, type = "housing", faction = "Horde"},
	{ id = 556, type = "spell" },
	{ id = 110560, type = "toy", quest = { 34378, 34586 } },
	{ id = 140192, type = "toy", quest = { 44184, 44663 } },
	{ type = "wormholes", iconId = 4620673 },
	{ type = "item_teleports", iconId = 133655 },
	{ id = 1, type = "flyout", iconId = 237509, subtype = "mage" },
	{ id = 8, type = "flyout", iconId = 237509, subtype = "mage" },
	{ id = 11, type = "flyout", iconId = 135744, subtype = "mage" },
	{ id = 12, type = "flyout", iconId = 135748, subtype = "mage" },
	{ id = 126892, type = "spell" },
	{ id = 50977, type = "spell" },
	{ id = 18960, type = "spell" },
	{ id = 193753, type = "spell" },
	{ id = 312370, type = "spell" },
	{ id = 312372, type = "spell" },
	{ id = 265225, type = "spell" },
	{ id = 1238686, type = "spell" },

	{ id = 274, type = "flyout", iconId = 236798, name = L["Wrath of the Lich King"], subtype = "path" },
	{ id = 230, type = "flyout", iconId = 574788, name = L["Cataclysm"], subtype = "path" },
	{ id = 84, type = "flyout", iconId = 328269, name = L["Mists of Pandaria"], subtype = "path" },
	{ id = 96, type = "flyout", iconId = 1413856, name = L["Warlords of Draenor"], subtype = "path" },
	{ id = 224, type = "flyout", iconId = 1260827, name = L["Legion"], subtype = "path" },
	{ id = 223, type = "flyout", iconId = 1869493, name = L["Battle for Azeroth"], subtype = "path" },
	{ id = 220, type = "flyout", iconId = 3257863, name = L["Shadowlands"], subtype = "path" },
	{ id = 222, type = "flyout", iconId = 4062765, name = L["Shadowlands Raids"], subtype = "path" },
	{ id = 227, type = "flyout", iconId = 4640496, name = L["Dragonflight"], subtype = "path" },
	{ id = 231, type = "flyout", iconId = 5342925, name = L["Dragonflight Raids"], subtype = "path" },
	{ id = 232, type = "flyout", iconId = 5872031, name = L["The War Within"], subtype = "path" },
	{ id = 242, type = "flyout", iconId = 6997112, name = L["The War Within Raids"], subtype = "path" },
	{ id = 246, type = "flyout", iconId = 7266215, name = L["Midnight"], subtype = "path", currentExpansion = true },
}

function tpm:GetShortName(spellId)
	return shortNames[spellId]
end

function tpm:GetIconText(spellId)
	local text = shortNames[spellId]
	if text then
		return text
	end
	print(APPEND .. "No short name found for spellID " .. spellId .. ", please report this on GitHub")
end

function tpm:UpdateAvailableSeasonalTeleports()
	local availableSeasonalTeleports = {}

	local factionTeleports = {
		Alliance = { siegeOfBoralus = 445418, motherlode = 467553 },
		Horde = { siegeOfBoralus = 464256, motherlode = 467555 }
	}
	local playerFaction = UnitFactionGroup("player")
	local factionData = factionTeleports[playerFaction] or {}
	local siegeOfBoralus = factionData.siegeOfBoralus
	local motherlode = factionData.motherlode

	local seasonalTeleports = {
		[1] = {
			[161] = 159898,
			[402] = 393273,
			[556] = 1254555,
			[557] = 1254400,
			[558] = 1254572,
			[559] = 1254563,
			[560] = 1254559,
			[239] = 1254551,
		},
		[2] = {
			[249] = 1286831,
			[250] = 1286828,
			[399] = 393256,
			[584] = 1286801,
			[585] = 1286804,
			[586] = 1286807,
			[587] = 1286809,
			[588] = 1286812,
		},
	}

	for _, mapId in ipairs(C_ChallengeMode.GetMapTable()) do
		local spellID = seasonalTeleports[tpm.settings.current_season][mapId]
		if spellID and IsSpellKnown(spellID) then
			table.insert(availableSeasonalTeleports, spellID)
		end
	end
	tpm.AvailableSeasonalTeleports = availableSeasonalTeleports
end

function tpm:checkQuestCompletion(quest)
	if type(quest) == "table" then
		for _, questID in ipairs(quest) do
			if C_QuestLog.IsQuestFlaggedCompleted(questID) then
				return true
			end
		end
	else
		return C_QuestLog.IsQuestFlaggedCompleted(quest)
	end
end

function tpm:SetRandomHearthstoneOnButton(button)
	local randomHearthstone = tpm:GetRandomHearthstone()
	button.id = randomHearthstone
	button:SetAttribute("toy", randomHearthstone)
	button:CheckCooldown()
end

function tpm:updateHearthstone()
	local hearthstoneButton = TeleportMeButtonsFrameLeft.hearthstoneButton
	if MasqueGroup then
		MasqueGroup:RemoveButton(hearthstoneButton)
	end
	if not hearthstoneButton then
		return
	end

	if db["Teleports:Hearthstone"] == "rng" then
		hearthstoneButton.pendingIconItem = nil
		hearthstoneButton.icon:SetTexture(1669494)
		hearthstoneButton:SetAttribute("type", "toy")
		tpm:SetRandomHearthstoneOnButton(hearthstoneButton)
	elseif db["Teleports:Hearthstone"] == "disabled" then
		hearthstoneButton:Hide()
		return
	elseif db["Teleports:Hearthstone"] ~= "none" then
		tpm.SecureButton:SetTextureByItemId(hearthstoneButton, db["Teleports:Hearthstone"])
		hearthstoneButton:SetAttribute("type", "toy")
		hearthstoneButton:SetAttribute("toy", db["Teleports:Hearthstone"])
		hearthstoneButton:SetScript("OnEnter", function(s)
			tpm.Tooltip:Set(s, "toy", db["Teleports:Hearthstone"], true)
		end)
	else
		if C_Item.GetItemCount(6948) == 0 then
			print(APPEND .. L["No Hearthtone In Bags"])
			hearthstoneButton:Hide()
			return
		end
		tpm.SecureButton:SetTextureByItemId(hearthstoneButton, 6948)
		hearthstoneButton:SetAttribute("type", "item")
		hearthstoneButton:SetAttribute("item", "item:6948")
		hearthstoneButton:SetScript("OnEnter", function(s)
			tpm.Tooltip:Set(s, "item", 6948, true)
		end)
	end

	local zoomFactor = tpm.TEXTURE_SCALE
	local offset = zoomFactor / 2
	hearthstoneButton.icon:SetTexCoord(offset, 1-offset, offset, 1-offset)

	if MasqueGroup then
		MasqueGroup:AddButton(hearthstoneButton, { Icon = hearthstoneButton.icon, Cooldown = hearthstoneButton.cooldownFrame, Highlight = hearthstoneButton:GetHighlightTexture() })
	end

	hearthstoneButton:Show()
end

local function anchorInit(side)
	local frameName = side == "LEFT" and "TeleportMeButtonsFrameLeft" or "TeleportMeButtonsFrameRight"
	local buttonsFrame = CreateFrame("Frame", frameName, GameMenuFrame)
	buttonsFrame.reload = nil
	buttonsFrame:SetSize(1, 1)

	buttonsFrame.buttonAmount = 0
	function buttonsFrame:IncrementButtons()
		self.buttonAmount = self.buttonAmount + 1
	end

	function buttonsFrame:GetButtonAmount()
		return self.buttonAmount
	end

	return buttonsFrame
end

local function createAnchors()
	if TeleportMeButtonsFrameRight and not TeleportMeButtonsFrameRight.reload then
		if not db["Enabled"] then
			TeleportMeButtonsFrameRight:Hide()
			TeleportMeButtonsFrameLeft:Hide()
			return
		end
		if TeleportMeButtonsFrameLeft:IsVisible() and db["Teleports:Hearthstone"] == "rng" and TeleportMeButtonsFrameLeft.hearthstoneButton then
			tpm:SetRandomHearthstoneOnButton(TeleportMeButtonsFrameLeft.hearthstoneButton)
		end
		tpm.SecureButton:UpdateEquippedHighlights()
		return
	end
	if not db["Enabled"] then
		return
	end

	local buttonsFrameRight = TeleportMeButtonsFrameRight or anchorInit("RIGHT")
	local buttonsFrameLeft = TeleportMeButtonsFrameLeft or anchorInit("LEFT")
	buttonsFrameRight.buttonAmount = 0
	buttonsFrameLeft.buttonAmount = 0
	local buttonFrameYOffset = globalHeight / 2
	buttonsFrameLeft:SetPoint("TOPRIGHT", GameMenuFrame,  "TOPLEFT", -globalHeight + 1, -buttonFrameYOffset - 35)--lnui
	buttonsFrameRight:SetPoint("TOPLEFT", GameMenuFrame.mmbct, "TOPRIGHT", 0, -buttonFrameYOffset - 35)--lnui

	buttonsFrameLeft.hearthstoneButton = nil

	for _, teleport in ipairs(tpTable) do
		local showHearthstone = db["Teleports:Hearthstone"] ~= "disabled"
		local texture
		local known

		if showHearthstone and teleport.hearthstone and db["Teleports:Hearthstone"] ~= "none" then
			tpm:DebugPrint("Overwriting main HS with user set HS")
			teleport.type = "toy"
			known = true
			if db["Teleports:Hearthstone"] == "rng" then
				texture = 1669494
				teleport.id = tpm:GetRandomHearthstone()
				known = teleport.id ~= nil
			else
				teleport.id = db["Teleports:Hearthstone"]
			end
			tpm:DebugPrint("Overwrite Info:", known, teleport.id, teleport.type, texture)
		elseif teleport.type == "item" and C_Item.GetItemCount(teleport.id) > 0 then
			known = true
		elseif
			teleport.type == "toy" and PlayerHasToy(teleport.id )
		then
			if teleport.quest then
				known = tpm:checkQuestCompletion(teleport.quest)
			else
				known = true
			end
		elseif
			teleport.type == "spell" and IsSpellKnown(teleport.id )
		then
			known = true
		end

		if showHearthstone and not known and teleport.hearthstone and db["Teleports:Hearthstone"] == "none" then
			print(APPEND .. L["No Hearthtone In Bags"])
		end

		if known and (teleport.type == "toy" or teleport.type == "item" or teleport.type == "spell" or (showHearthstone and teleport.hearthstone)) then
			tpm:DebugPrint(teleport.hearthstone)
			local button = tpm.SecureButton:Create(buttonsFrameLeft, teleport.type, nil, teleport.id , teleport.hearthstone)
			local yOffset = -globalHeight * buttonsFrameLeft:GetButtonAmount()
			button:SetPoint("LEFT", buttonsFrameLeft, "TOPRIGHT", 0, yOffset)
			if teleport.hearthstone then
				buttonsFrameLeft.hearthstoneButton = button
			end
			buttonsFrameLeft:IncrementButtons()
		elseif teleport.type == "housing" and C_Housing and C_Housing.HasHousingExpansionAccess() then
			local playerFaction = UnitFactionGroup("player")
			if tpm.Housing:HasAPlot() and tpm.Housing:GetActiveHousingButtons() == 0 and (#houseData == 1 or playerFaction == teleport.faction) then
				local button = tpm.Housing:CreateSecureHousingButton(teleport.faction)
				button:SetParent(buttonsFrameLeft)
				local yOffset = -globalHeight * buttonsFrameLeft:GetButtonAmount()
				button:SetPoint("LEFT", buttonsFrameLeft, "TOPRIGHT", 0, yOffset)
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "wormholes" then
			local created = tpm.Flyout:CreateWormholes(teleport)
			if created then
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "item_teleports" then
			local created = tpm.Flyout:CreateItemTeleports(teleport)
			if created then
				buttonsFrameLeft:IncrementButtons()
			end
		elseif teleport.type == "flyout" then
			local created = tpm.Flyout:Create(teleport, teleport.subtype == "mage" and "LEFT")
			if created then
				local frameAdded = teleport.subtype == "mage" and buttonsFrameLeft or buttonsFrameRight
				frameAdded:IncrementButtons()
			end
		end
	end

	local function CreateCurrentSeasonTeleports()
		local created = tpm.Flyout:CreateSeasonal()
		if created then
			buttonsFrameRight:IncrementButtons()
		end
	end

	CreateCurrentSeasonTeleports()
	tpm:updateHearthstone()
end

function tpm:ReloadFrames()
	if not GameMenuFrame:IsShown() then
		return
	end
	if InCombatLockdown() then
		return
	end
	if db["Button:Size"] then
		globalWidth = db["Button:Size"]
		globalHeight = db["Button:Size"]
	end

	tpm.TEXTURE_SCALE = db["Button:Texture:Zoom"] or 0

	local openFlyoutKey = tpm.Flyout:GetOpenFlyoutKey()

	tpm.Flyout:RecycleAll()
	tpm.SecureButton:RecycleAll()
	tpm.Housing:RecycleHousingButtons()

	if TeleportMeButtonsFrameRight then
		TeleportMeButtonsFrameRight.reload = true
	end

	createAnchors()
	tpm.Flyout:ReopenFlyout(openFlyoutKey)
end

function tpm:CloseMainMenu()
	local db = tpm:GetOptions()
	if db["General:AutoClose"] and GameMenuFrame:IsShown() then
		HideUIPanel(GameMenuFrame)
	end
end

SLASH_TPMENU1 = "/tpm"
SLASH_TPMENU2 = "/tpmenu"
SlashCmdList["TPMENU"] = function(msg)
	local args = { (" "):split(msg:lower()) }
	msg = args[1]

	if msg == "" then
		Settings.OpenToCategory(tpm:GetOptionsCategory())
	elseif msg == "filters" then
		Settings.OpenToCategory(tpm:GetOptionsCategory(msg))
	elseif msg == "housing" then
		tpm.Housing:DumpHouseData()
	else
		print(APPEND .. " unknown command: " .. msg)
	end
end

local function checkItemsLoaded(self)
	if self.continuableContainer then
		self.continuableContainer:Cancel()
	end

	self.continuableContainer = ContinuableContainer:Create()

	local function LoadItems(itemTable)
		for id, _ in ipairs(itemTable) do
			self.continuableContainer:AddContinuable(Item:CreateFromItemID(id))
		end
	end

	LoadItems(tpm.Wormholes)
	LoadItems(tpm.Hearthstones)
	LoadItems(tpm.ItemTeleports)

	local allLoaded = true
	local function OnItemsLoaded()
		if allLoaded then
			tpm:Setup()
			tpm:LoadOptions()
			self:UnregisterEvent("ADDON_LOADED")
		else
			checkItemsLoaded(self)
		end
	end

	allLoaded = self.continuableContainer:ContinueOnLoad(OnItemsLoaded)
end

function tpm:RefreshAvailableTeleports()
	tpm:UpdateAvailableHearthstones()
	tpm:UpdateAvailableWormholes()
	tpm:UpdateAvailableItemTeleports()
	if tpm.RefreshHearthstoneOptions then
		tpm:RefreshHearthstoneOptions()
	end
	tpm:ReloadFrames()
end

function tpm:Setup()
	if db["Button:Size"] then
		globalWidth = db["Button:Size"]
		globalHeight = db["Button:Size"]
	end

	tpm:RefreshAvailableTeleports()
	tpm:UpdateAvailableSeasonalTeleports()
	tpm:LoadHouses()

	if
		db["Teleports:Hearthstone"]
		and db["Teleports:Hearthstone"] ~= "rng"
		and db["Teleports:Hearthstone"] ~= "none"
		and db["Teleports:Hearthstone"] ~= "disabled"
		and not PlayerHasToy(db["Teleports:Hearthstone"] )
	then
		print(APPEND .. L["Hearthone Reset Error"]:format(db["Teleports:Hearthstone"]))
		db["Teleports:Hearthstone"] = "none"
		tpm:updateHearthstone()
	end

	hooksecurefunc("ToggleGameMenu", tpm.ReloadFrames)
end

local events = {}
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("BAG_UPDATE_DELAYED")
f:RegisterEvent("TOYS_UPDATED")
f:SetScript("OnEvent", function(self, event, ...)
	events[event](self, ...)
end)

function events:ADDON_LOADED(...)
	local addOnName = ...

	if addOnName == "TeleportMenu" then
		db = tpm:GetOptions()
		tpm.settings.current_season = 2

		db.debug = false
		f:UnregisterEvent("ADDON_LOADED")
	end
end

function events:PLAYER_LOGIN()
	checkItemsLoaded(f)
	f:UnregisterEvent("PLAYER_LOGIN")
end

function events:TOYS_UPDATED()
	tpm:SyncItemPossession()
	tpm:RefreshAvailableTeleports()
end

function events:BAG_UPDATE_DELAYED()
	tpm:SyncItemPossession()
	tpm:RefreshAvailableTeleports()
end

function tpm:DebugPrint(...)
	if not db.debug then
		return
	end
	print(APPEND, ...)
end
