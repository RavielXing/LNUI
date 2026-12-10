local addonName, U1 = ...
local L = U1.L
U1ProfilesIO = U1ProfilesIO or {}
local W = U1ProfilesIO
local format = format or string.format
local tinsert = tinsert or table.insert
local date = date or os.date
local wipe = wipe or function(tbl) for k in pairs(tbl) do tbl[k] = nil end return tbl end
local pairs, next, type, select, pcall = pairs, next, type, select, pcall
local tostring, tonumber = tostring, tonumber
local unpack = unpack or table.unpack
local strlower = strlower or string.lower
local strfind = strfind or string.find
local strsub = strsub or string.sub
local strbyte, strchar = string.byte, string.char
local gsub, gmatch, tconcat = string.gsub, string.gmatch, table.concat
local math_huge = math.huge

local function nowMs()
	return debugprofilestop and debugprofilestop() or 0
end

local LOCALE_zhCN, LOCALE_zhTW = LOCALE_zhCN, LOCALE_zhTW
local C_ACE_CHAR_KEY_SEP = " - "
local C_KEY_ADDITIONAL = "____LNui_ProfilesIO_AdditionalData"
local C_KEY_ADDITIONAL_OLD = {
	"____LNui_ProfileIO_AdditionalData",
	"____LNui_ExternProfile_AdditionalData",
}
local C_IMPORT_PREFIXES = { "导入-", "導入-", "Imp-", }
local C_IMPORT_PREFIX = LOCALE_zhCN and "导入-" or (LOCALE_zhTW and "導入-" or "Imp-")
local C_DATA_VERSION = 2

local function getAdditionalMarker(tbl)
	local v = tbl[C_KEY_ADDITIONAL]
	if v ~= nil then return v end

	for i = 1, #C_KEY_ADDITIONAL_OLD do
		v = tbl[C_KEY_ADDITIONAL_OLD[i]]
		if v ~= nil then return v end
	end
end

local function clearAdditionalMarker(tbl)
	tbl[C_KEY_ADDITIONAL] = nil

	for i = 1, #C_KEY_ADDITIONAL_OLD do
		tbl[C_KEY_ADDITIONAL_OLD[i]] = nil
	end
end

local cvarGet = (C_CVar and C_CVar.GetCVar) or GetCVar
local cvarSet = (C_CVar and C_CVar.SetCVar) or SetCVar

local function escapeStringChar(c)
	local b = strbyte(c)

	if b <= 33 then
		return "!" .. strchar(b + 90)
	elseif b == 124 then
		return '!"'
	elseif b == 126 then
		return "!#"
	elseif b == 127 then
		return "!$"
	end

	return c
end

local function unescapeStringChar(c)

	if c >= "!Z" then
		return strchar(strbyte(c, 2, 2) - 90)
	elseif c == '!"' then
		return "|"
	elseif c == "!#" then
		return "~"
	elseif c == "!$" then
		return "\127"
	end

	error("Invalid escape: " .. tostring(c))
end

local encodeInto

function encodeInto(val, out, seen)
	local t = type(val)

	if t == "string" then
		out[#out + 1] = "~S"
		out[#out + 1] = gsub(val, "[%c !~|]", escapeStringChar)

		return true
	elseif t == "number" then
		out[#out + 1] = "~N"

		if val == math_huge then
			out[#out + 1] = "inf"
		elseif val == -math_huge then
			out[#out + 1] = "-inf"
		else
			out[#out + 1] = tostring(val)
		end

		return true
	elseif t == "boolean" then
		out[#out + 1] = val and "~B" or "~b"

		return true
	elseif t == "table" then
		if seen[val] then return false end
		seen[val] = true
		out[#out + 1] = "~T"

		for k, v in next, val do
			local mark = #out
			local okk = encodeInto(k, out, seen)
			local okv = okk and encodeInto(v, out, seen)

			if not (okk and okv) then
				for i = #out, mark + 1, -1 do out[i] = nil end
			end
		end

		out[#out + 1] = "~t"
		seen[val] = nil

		return true
	end

	return false
end

local function serialize(...)
	local out = { "~a" }

	for i = 1, select("#", ...) do
		encodeInto((select(i, ...)), out, {})
	end

	out[#out + 1] = "~~"

	return tconcat(out)
end

local function decodeOne(iter, token, data)

	if token == "~S" then
		return gsub(data, "!.", unescapeStringChar)
	elseif token == "~N" then
		local n

		if data == "inf" then
			n = math_huge
		elseif data == "-inf" then
			n = -math_huge
		else
			n = tonumber(data)
		end

		if n == nil then error("Invalid number: " .. tostring(data)) end

		return n
	elseif token == "~B" then
		return true
	elseif token == "~b" then
		return false
	elseif token == "~T" then
		local tbl = {}

		while true do
			local kt, kd = iter()
			if kt == nil then error("Incomplete string") end
			if kt == "~t" then return tbl end
			local key = decodeOne(iter, kt, kd)
			local vt, vd = iter()
			if vt == nil then error("Incomplete string") end
			if vt == "~~" or vt == "~t" then error("Invalid table value") end
			local val = decodeOne(iter, vt, vd)
			if key == nil or val == nil then error("Invalid table entry") end
			tbl[key] = val
		end
	elseif token == "~Z" then
		return nil
	end

	error("Invalid token: " .. tostring(token))
end

local function deserialize(str)
	if type(str) ~= "string" then return false end
	str = gsub(str, "[%c ]", "")
	if str == "" then return false end
	local iter = gmatch(str, "(~.)([^~]*)")
	local head = iter()
	if head ~= "~a" then return false end
	local token, data = iter()
	if token == nil or token == "~~" then return false end
	local ok, value = pcall(decodeOne, iter, token, data)
	if not ok or type(value) ~= "table" then return false end

	return true, value
end

local C_BLZ_OPTION_KEYS = {
	"useUIScale",
	"uiscale",
	"deselectOnClick",
	"autoDismountFlying",
	"autoClearAFK",
	"autoLootDefault",
	{ GetModifiedClick, SetModifiedClick, "AUTOLOOTTOGGLE", },
	"interactOnLeftClick",
	"lootUnderMouse",
	"showTargetOfTarget",
	"doNotFlashLowHealthWarning",
	{ GetModifiedClick, SetModifiedClick, "FOCUSCAST", },
	{ GetModifiedClick, SetModifiedClick, "SELFCAST", },
	"lossOfControl",
	"enableFloatingCombatText",
	"spellActivationOverlayOpacity",
	"displaySpellActivationOverlays",
	"Outline",
	"OutlineEngineMode",
	"RaidOutlineEngineMode",
	"findYourselfMode",
	"rotateMinimap",
	"hideAdventureJournalAlerts",
	"showInGameNavigation",
	"showTutorials",
	"closedInfoFrames",
	"closedInfoFramesAccountWide",
	"showNPETutorials",
	"statusTextDisplay",
	"statusText",
	"chatBubbles",
	"chatBubblesParty",
	"profanityFilter",
	"spamFilter",
	"guildMemberNotify",
	"blockTrades",
	{ GetAutoDeclineGuildInvites, SetAutoDeclineGuildInvites, },
	"blockChannelInvites",
	{ AreAccountAchievementsHidden, ShowAccountAchievements, },
	"showToastOnline",
	"showToastOffline",
	"showToastBroadcast",
	"autoAcceptQuickJoinRequests",
	"showToastFriendRequest",
	"showToastWindow",
	"chatStyle",
	"showTimestamps",
	"whisperMode",
	{ GetActionBarToggles, SetActionBarToggles, },
	"multiBarRightVerticalLayout",
	"lockActionBars",
	{ GetModifiedClick, SetModifiedClick, "PICKUPACTION", },
	"alwaysShowActionBars",
	"countdownForCooldowns",
	"UnitNameOwn",
	"UnitNameNPC",
	"UnitNameFriendlySpecialNPCName",
	"UnitNameHostleNPC",
	"UnitNameInteractiveNPC",
	"ShowQuestUnitCircles",
	"UnitNameNonCombatCreatureName",
	"UnitNameFriendlyPlayerName",
	"UnitNameFriendlyMinionName",
	"UnitNameEnemyPlayerName",
	"UnitNameEnemyMinionName",
	"nameplateShowSelf",
	"nameplateResourceOnTarget",
	"NamePlateHorizontalScale",
	"NamePlateVerticalScale",
	"NamePlateClassificationScale",
	"ShowNamePlateLoseAggroFlash",
	"nameplateShowAll",
	"nameplateShowEnemies",
	"nameplateShowEnemyMinions",
	"nameplateShowEnemyMinus",
	"nameplateShowFriends",
	"nameplateShowFriendlyMinions",
	"nameplateMotion",
	"cameraWaterCollision",
	"cameraYawSmoothSpeed",
	"cameraSmoothStyle",
	"mouseInvertPitch",
	"cameraYawMoveSpeed",
	"enableMouseSpeed",
	"mouseSpeed",
	"ClipCursor",
	"autointeract",
	"cameraSmoothTrackingStyle",
	"enableMovePad",
	"movieSubtitle",
	"overrideScreenFlash",
	"CameraKeepCharacterCentered",
	"CameraReduceUnexpectedMovement",
	"ShakeStrengthCamera",
	"ShakeStrengthUI",
	"colorblindMode",
	"colorblindSimulator",
	"colorblindWeaknessFactor",
}

local function callOptionGetter(func, arg)
	local ok, a, b, c, d, e = pcall(func, arg)
	if not ok or a == nil then return nil end
	local rec = { a, b, c, d, e }
	local n = 5
	while n > 0 and rec[n] == nil do n = n - 1 end
	rec.n = n

	return rec
end

local function collectBlzVariable()
	local tbl = {}
	if cvarGet == nil then return tbl end

	for i = 1, #C_BLZ_OPTION_KEYS do
		local key = C_BLZ_OPTION_KEYS[i]

		if type(key) == "string" then
			local ok, value = pcall(cvarGet, key)

			if ok and value ~= nil then
				tbl[i] = tostring(value)
			end
		elseif type(key) == "table" and type(key[1]) == "function" then
			local rec = callOptionGetter(key[1], key[3])
			if rec then tbl[i] = rec end
		end
	end

	if next(tbl) == nil then return nil end

	return tbl
end

local function applyBlzVariable(tbl)
	local count, skipped = 0, 0
	if type(tbl) ~= "table" then return count, skipped end

	for i = 1, #C_BLZ_OPTION_KEYS do
		local key = C_BLZ_OPTION_KEYS[i]
		local val = tbl[i]

		if val ~= nil then
			if type(key) == "string" then
				if cvarSet and type(val) ~= "table" then
					if pcall(cvarSet, key, tostring(val)) then
						count = count + 1
					else
						skipped = skipped + 1
					end
				else
					skipped = skipped + 1
				end
			elseif type(key) == "table" and type(key[2]) == "function" and type(val) == "table" then
				local n = val.n or #val
				if n < 1 then n = #val end
				local ok

				if key[3] ~= nil then
					ok = pcall(key[2], key[3], unpack(val, 1, n))
				else
					ok = pcall(key[2], unpack(val, 1, n))
				end

				if ok then count = count + 1 else skipped = skipped + 1 end
			else
				skipped = skipped + 1
			end
		end
	end

	return count, skipped
end

local CENCODENIL = "__163ui_WProfilesIO_nil"
local CENCODENIL_OLD = { "__163ui_WProfileIO_nil", "__163ui_WExtern_nil" }

local function isEncodeNil(v)
	if v == CENCODENIL then return true end

	for i = 1, #CENCODENIL_OLD do
		if v == CENCODENIL_OLD[i] then return true end
	end

	return false
end

local TBlzLayoutMeta = {
	['chatframe'] = {
		FGet = function()
			local tbl = {}
			local num = NUM_CHAT_WINDOWS or 10

			for id = 1, num do
				local ok, name, fontSize, r, g, b, alpha, shown, locked, docked, uninteractable = pcall(GetChatWindowInfo, id)

				if ok and name ~= nil then
					local val = {
						info = { name, fontSize, r, g, b, alpha, shown, locked, docked, uninteractable },
					}
					local ok2, list = pcall(function() return { GetChatWindowMessages(id) } end)

					if ok2 and type(list) == "table" and #list > 0 then
						local hash = {}

						for i = 1, #list do
							if list[i] ~= nil then hash[list[i]] = 1 end
						end

						val.chatTypeHash = hash
					end

					local ok3, chans = pcall(function() return { GetChatWindowChannels(id) } end)

					if ok3 and type(chans) == "table" and #chans > 1 then
						local hash = {}

						for i = 1, #chans, 2 do
							if chans[i] ~= nil then hash[chans[i]] = chans[i + 1] end
						end

						val.channelHash = hash
					end

					local ok4, w, h = pcall(GetChatWindowSavedDimensions, id)

					if ok4 and w ~= nil and h ~= nil then
						val.Dimensions = { w, h }
					end

					local ok5, point, x, y = pcall(GetChatWindowSavedPosition, id)

					if ok5 and point ~= nil and x ~= nil and y ~= nil then
						val.Position = { point, x, y }
					end

					tbl[id] = val
				end
			end

			if type(ChatTypeInfo) == "table" then
				local colors = {}

				for chatType, info in pairs(ChatTypeInfo) do
					if type(chatType) == "string" and type(info) == "table" and info.r ~= nil then
						colors[chatType] = { info.r, info.g, info.b }
					end
				end

				if next(colors) ~= nil then tbl.chatColor = colors end
			end

			if next(tbl) == nil then return nil end

			return tbl
		end,

		FSet = function(tbl)
			if type(tbl) ~= "table" then return 0, 0 end
			local count, skipped = 0, 0
			local chatColor = tbl.chatColor

			if type(chatColor) == "table" and type(ChangeChatColor) == "function" then
				for chatType, color in pairs(chatColor) do
					if type(chatType) == "string" and type(color) == "table" then
						if pcall(ChangeChatColor, chatType, color[1], color[2], color[3]) then
							count = count + 1
						else
							skipped = skipped + 1
						end
					end
				end
			end

			local num = NUM_CHAT_WINDOWS or 10

			for id = 1, num do
				local val = tbl[id]

				if type(val) == "table" then
					local info = val.info

					if type(info) == "table" and info[1] ~= nil then
						pcall(SetChatWindowShown, id, info[7])
						pcall(SetChatWindowName, id, info[1])
						pcall(SetChatWindowDocked, id, info[9])
						pcall(SetChatWindowSize, id, info[2])
						pcall(SetChatWindowColor, id, info[3], info[4], info[5])
						pcall(SetChatWindowAlpha, id, info[6])
						pcall(SetChatWindowLocked, id, info[8])
						pcall(SetChatWindowUninteractable, id, info[10])
						count = count + 1
					else
						skipped = skipped + 1
					end

					local chatTypeHash = val.chatTypeHash

					if type(chatTypeHash) == "table" then
						local ok, old = pcall(function() return { GetChatWindowMessages(id) } end)

						if ok and type(old) == "table" then
							for i = 1, #old do
								local t = old[i]

								if t ~= nil and chatTypeHash[t] == nil then
									pcall(RemoveChatWindowMessages, id, t)
								end
							end
						end

						for t, _ in pairs(chatTypeHash) do
							pcall(AddChatWindowMessages, id, t)
						end
					end

					local channelHash = val.channelHash

					if type(channelHash) == "table" then
						local ok, old = pcall(function() return { GetChatWindowChannels(id) } end)

						if ok and type(old) == "table" then
							for i = 1, #old, 2 do
								local ch = old[i]

								if ch ~= nil and channelHash[ch] == nil then
									pcall(RemoveChatWindowChannel, id, ch)
								end
							end
						end

						for ch, _ in pairs(channelHash) do
							if type(ch) == "string" then
								pcall(JoinPermanentChannel, ch)
								pcall(AddChatWindowChannel, id, ch)
							end
						end
					end

					local dim = val.Dimensions

					if type(dim) == "table" and dim[1] ~= nil and dim[2] ~= nil then
						pcall(SetChatWindowSavedDimensions, id, dim[1], dim[2])
					end

					local pos = val.Position

					if type(pos) == "table" and pos[1] ~= nil and pos[2] ~= nil and pos[3] ~= nil then
						pcall(SetChatWindowSavedPosition, id, pos[1], pos[2], pos[3])
					end
				end
			end

			return count, skipped
		end,
	},
	['unitframe'] = {
		FGet = function()
			local tbl = {}
			local frames = { "PlayerFrame", "TargetFrame", "FocusFrame" }

			for i = 1, #frames do
				local f = _G[frames[i]]

				if f ~= nil and f.GetPoint ~= nil then
					local ok, point, relTo, relPoint, x, y = pcall(f.GetPoint, f)

					if ok and point ~= nil then
						local relName = CENCODENIL

						if relTo ~= nil and relTo.GetName ~= nil then
							relName = relTo:GetName() or CENCODENIL
						end

						tbl[frames[i]] = { point, relName, relPoint, x, y }
					end
				end
			end

			if next(tbl) == nil then return nil end

			return tbl
		end,

		FSet = function(tbl)
			if type(tbl) ~= "table" then return 0, 0 end
			local count = 0

			for key, val in pairs(tbl) do
				if type(key) == "string" and type(val) == "table" and val[1] ~= nil and val[3] ~= nil then
					local frame = _G[key]

					if frame ~= nil and frame.SetPoint ~= nil then
						pcall(function()
							if frame.SetUserPlaced then frame:SetUserPlaced(true) end
							if frame.ClearAllPoints then frame:ClearAllPoints() end

							if val[4] == nil then
								frame:SetPoint(val[1], not isEncodeNil(val[2]) and val[2] or nil, val[3])
							else
								frame:SetPoint(val[1], not isEncodeNil(val[2]) and val[2] or nil, val[3], val[4], val[5])
							end
						end)

						count = count + 1
					end
				end
			end

			return count, 0
		end,
	},
}

local function collectLayout()
	local tbl = {}

	for key, meta in next, TBlzLayoutMeta do
		if meta.FGet then
			local ok, value = pcall(meta.FGet)
			if ok and value ~= nil then tbl[key] = value end
		end
	end

	if next(tbl) == nil then return nil end

	return tbl
end

local function applyLayout(tbl)
	if type(tbl) ~= "table" then return 0, 0 end
	local count, skipped = 0, 0

	for key, meta in next, TBlzLayoutMeta do
		if meta.FSet and type(tbl[key]) == "table" then
			local ok, c, s = pcall(meta.FSet, tbl[key])

			if ok then
				count = count + (c or 0)
				skipped = skipped + (s or 0)
			else
				skipped = skipped + 1
			end
		end
	end

	return count, skipped
end

local function collectU1DB()
	if type(U1DB) ~= "table" then return nil end
	local tbl = {}
	if type(U1DB.addons) == "table" then tbl.addons = U1DB.addons end
	if type(U1DB.configs) == "table" then tbl.configs = U1DB.configs end
	if type(U1DB.frames) == "table" then tbl.frames = U1DB.frames end
	if next(tbl) == nil then return nil end

	return tbl
end

local function applyU1Addons(states)
	local count, skipped = 0, 0
	if type(states) ~= "table" or not U1DB then return count, skipped end
	U1DB.addons = U1DB.addons or {}

	for name, state in pairs(states) do
		if type(name) == "string" and (state == 0 or state == 1) then
			local aname = strlower(name)
			local info = U1GetAddonInfo and U1GetAddonInfo(aname)

			if info and not info.temporarilyForceDisable then
				if info.protected then
					-- lnui: 受保护插件不允许被导入的配置关掉
					state = 1
					U1KeepProtectedEnabled(aname)
				end

				if info.dummy then
					U1DB.addons[aname] = state
					count = count + 1
				elseif info.installed then
					U1DB.addons[aname] = state

					if state == 1 and info.protected then
						count = count + 1
					else
						local ok = pcall(state == 1 and U1EnableAddOn or U1DisableAddOn, aname)
						if ok then count = count + 1 else skipped = skipped + 1 end
					end
				else
					skipped = skipped + 1
				end
			else
				skipped = skipped + 1
			end
		end
	end

	return count, skipped
end

local function applyU1Configs(configs, frames)
	local count = 0

	if type(configs) == "table" and U1DB then
		local new = {}

		for k, v in pairs(configs) do
			if type(k) == "string" then
				new[k] = v
				count = count + 1
			end
		end

		U1DB.configs = new
	end

	if type(frames) == "table" and U1DB then
		local new = {}

		for k, v in pairs(frames) do
			if type(k) == "string" and type(v) == "table" then
				new[k] = v
				count = count + 1
			end
		end

		U1DB.frames = new
	end

	return count
end

local TAddonVariableMeta = {
	['dominos'] = { type = "AceDB", var = "DominosDB" },
	['masque'] = { type = "AceDB", var = "MasqueDB" },
	['shadowedunitframes'] = { type = "AceDB", var = "ShadowedUFDB" },
	['postal'] = { type = "AceDB", var = "Postal3DB" },
	['rangedisplay'] = { type = "AceDB", var = "RangeDisplayDB3" },
	['tiptac'] = { type = "AceDB", var = "TipTac_Config" },
	['decursive'] = { type = "AceDB", var = "DecursiveDB" },
	['mapster'] = { type = "AceDB", var = "MapsterDB" },
	['targetnameplateindicator'] = { type = "AceDB", var = "TargetNameplateIndicatorDB" },
	['blizzmove'] = { type = "simple", var = "BlizzMoveDB" },
	['myslot'] = { type = "simple", var = "MyslotSettings" },
	['tullarange'] = { type = "simple", var = "TULLARANGE_COLORS" },
	['afks'] = { type = "AceDB", var = "AFKS_DB" },
	['autoturnin'] = { type = "AceDB", var = "AutoTurnInDB" },
	['battlegroundenemiesfixed'] = { type = "AceDB", var = "BattleGroundEnemiesDB" },
	['canimogit'] = { type = "AceDB", var = "CanIMogItOptions" },
	['cooldowndone'] = { type = "AceDB", var = "CooldownDoneDB" },
	['coolinator'] = { type = "AceDB", var = "COOLINATOR_CONFIG" },
	['diguatimelineaudiohelper'] = { type = "AceDB", var = "DiGuaTimelineAudioHelper" },
	['gearbar'] = { type = "AceDB", var = "AQSV" },
	['gearmanagerex'] = { type = "AceDB", var = "GearManagerExDB" },
	['homebound'] = { type = "AceDB", var = "hb_settings" },
	['iteminfooverlay'] = { type = "AceDB", var = "ItemInfoOverlayDB" },
	['itemupgradetip'] = { type = "AceDB", var = "ItemUpgradeTipDB" },
	['krowi_extendedvendorui'] = { type = "AceDB", var = "Krowi_ExtendedVendorUIDB" },
	['litebuff'] = { type = "AceDB", var = "LiteBuffDB" },
	['meetingstonefoehn'] = { type = "AceDB", var = "MEETINGSTONE_UI_DB" },
	['merchantex'] = { type = "AceDB", var = "MerchantExDB" },
	['minimalistcooldownedge'] = { type = "AceDB", var = "MinimalistCooldownEdgeDB_v2" },
	['mountjournalenhanced'] = { type = "AceDB", var = "MJEGlobalSettings" },
	['murlokexport'] = { type = "AceDB", var = "MurlokExportConfig" },
	['professionsidetabs'] = { type = "AceDB", var = "ProfessionSideTabsDB" },
	['spellalerttimer'] = { type = "AceDB", var = "SpellAlertTimerDB" },
	['statdiminishing'] = { type = "AceDB", var = "StatDiminishingDB" },
	['teleportannouncer'] = { type = "AceDB", var = "TeleportAnnouncerDB" },
	['teleportmenu'] = { type = "AceDB", var = "TeleportMenuDB" },
	['windchatfilter'] = { type = "AceDB", var = "WindChatFilterDB" },
	['worldquesttab'] = { type = "AceDB", var = "BWQDB" },
}

local function getAceCharKey()
	local name = (UnitNameUnmodified and UnitNameUnmodified("player")) or UnitName("player") or "?"

	return name .. C_ACE_CHAR_KEY_SEP .. (GetRealmName() or "?")
end

local function findAceProfileKey(db)
	local keys = db.profileKeys
	local key = keys[getAceCharKey()]
	if type(key) == "string" then return key end
	local name = UnitName("player")
	if type(name) ~= "string" then return nil end

	for k, v in pairs(keys) do
		if type(k) == "string" and type(v) == "string" and strfind(k, name, 1, true) then
			return v
		end
	end
end

local function stripImportPrefix(name)
	if type(name) ~= "string" then return nil end

	for i = 1, #C_IMPORT_PREFIXES do
		local p = C_IMPORT_PREFIXES[i]

		if #name >= #p and strsub(name, 1, #p) == p then
			return strsub(name, #p + 1)
		end
	end

	return name
end

local TAddonVariableTypeMethod = {
	simple = {
		FGet = function(var)
			local val = _G[var]
			if type(val) == "table" then return val end
		end,

		FSet = function(var, val)
			if type(val) ~= "table" then return false end
			_G[var] = val

			return true
		end,
	},
	AceDB = {
		FGet = function(var)
			local db = _G[var]

			if type(db) ~= "table" or type(db.profileKeys) ~= "table" or type(db.profiles) ~= "table" then
				return nil
			end

			local key = findAceProfileKey(db)
			if type(key) ~= "string" then return nil end
			local p = db.profiles[key]
			if type(p) ~= "table" then return nil end
			local copy = {}
			for k, v in next, p do copy[k] = v end
			copy[C_KEY_ADDITIONAL] = stripImportPrefix(key) or key

			return copy
		end,

		FSet = function(var, val)
			if type(val) ~= "table" then return false end
			local name = getAdditionalMarker(val)
			clearAdditionalMarker(val)
			if type(name) ~= "string" or name == "" then name = L["导入的设置"] end
			local db = _G[var]

			if type(db) == "table" and next(db) ~= nil and type(db.profileKeys) ~= "table" then
				_G[var] = val

				return true
			end

			if type(db) ~= "table" then
				db = {}
				_G[var] = db
			end

			if type(db.profileKeys) ~= "table" then db.profileKeys = {} end
			if type(db.profiles) ~= "table" then db.profiles = {} end
			local key = C_IMPORT_PREFIX .. name
			db.profileKeys[getAceCharKey()] = key
			db.profiles[key] = val

			return true
		end,
	},
}

local function resolveVariableType(meta)

	if meta.type == "AceDB" then
		local db = _G[meta.var]

		if type(db) == "table" and type(db.profileKeys) == "table" and type(db.profiles) == "table" then
			return "AceDB"
		end

		return "simple"
	end

	return meta.type or "simple"
end

-- 导出时跳过的插件：SavedVariables 体积太大，整段导出会把字符串撑到几十万字符。
-- ShadowedUFDB 单家就占 17.2 万字符（全部插件导出 36.6 万 → 19.4 万），界面必然卡。
-- 需要导出它时，把对应的键删掉即可。
local C_EXPORT_SKIP_ADDONS = {
	shadowedunitframes = true,
}
-- 单家插件的设置超过这个字符数就不导出（Coolinator 6.3 万、BattlegroundEnemies 3.1 万都属这类）。
local C_EXPORT_MAX_ADDON_CHARS = 10000

local function collectAddonVariables()
	local tbl = {}

	for addon, meta in next, TAddonVariableMeta do
		if not C_EXPORT_SKIP_ADDONS[addon] then
			local method = TAddonVariableTypeMethod[resolveVariableType(meta)]

			if method and method.FGet then
				local ok, val = pcall(method.FGet, meta.var)

				if ok and type(val) == "table" and next(val) ~= nil then
					-- 先量一下这家的编码长度，超上限的不放进导出串
					local okSize, s = pcall(serialize, val)

					if not okSize or #s <= C_EXPORT_MAX_ADDON_CHARS then
						tbl[addon] = val
					end
				end
			end
		end
	end

	if next(tbl) == nil then return nil end

	return tbl
end

local function applyAddonVariables(tbl, blacklist)
	local count, skipped = 0, 0
	if type(tbl) ~= "table" then return count, skipped end

	for addon, val in pairs(tbl) do
		local meta = type(addon) == "string" and TAddonVariableMeta[addon]

		if meta and type(val) == "table" and (blacklist == nil or blacklist[addon] ~= false) then
			local writeTarget = _G[meta.var]
			local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded and select(2, pcall(C_AddOns.IsAddOnLoaded, addon)))

			if writeTarget == nil and loaded ~= true then
				skipped = skipped + 1
			else
				local method = TAddonVariableTypeMethod[getAdditionalMarker(val) ~= nil and "AceDB" or resolveVariableType(meta)]

				if method and method.FSet and pcall(method.FSet, meta.var, val) then
					count = count + 1
				else
					skipped = skipped + 1
				end
			end
		else
			skipped = skipped + 1
		end
	end

	return count, skipped
end

function W:Collect()
	local data = {}
	data.version = C_DATA_VERSION
	data.u1db = collectU1DB()
	data.blz_variable = collectBlzVariable()
	data.blzlayout = collectLayout()
	data.addon_variable = collectAddonVariables()

	return data
end

local function backupBeforeImport()
	if not U1Profiles or not U1Profiles.db or not U1Profiles.db.manual then return nil end
	local name = L["导入前备份"] .. " " .. date("%m-%d %H:%M")
	local exists = false

	for _, prof in next, U1Profiles.db.manual do
		if prof and prof.name == name then exists = true break end
	end

	if exists then name = name .. " #" .. date("%S") end
	local prof = U1Profiles:CreateProfile(name, "manual")
	U1Profiles:EditProfileOption(prof, { u1dbaddons = true, u1dbconfigs = true })
	U1Profiles:SaveProfile(prof)

	return name
end

local pendingAddonVariables
local evFrame = CreateFrame("Frame")
evFrame:SetScript("OnEvent", function()
	if pendingAddonVariables == nil then return end
	local data = pendingAddonVariables
	pendingAddonVariables = nil
	evFrame:UnregisterEvent("PLAYER_LOGOUT")
	local count, skipped = applyAddonVariables(data.data, data.blacklist)

	if type(data.report) == "table" then
		data.report.vars, data.report.varsSkipped = count, skipped
	end
end)

-- lnui: 导入完成后的重载确认。暴雪 StaticPopup 的按钮回调在 12.1.7 里是唯一能成功调起重载的地方，
-- 所以重载固定走这个框，而不是在插件自己的按钮里硬调。
StaticPopupDialogs["U1PIO_RELOAD"] = {
	text = L["配置已应用，需要重载界面才会生效。\n是否现在重载？"] or "配置已应用，需要重载界面才会生效。\n是否现在重载？",
	button1 = L["立即重载"] or YES,
	button2 = L["稍后"] or NO,
	OnAccept = function() U1ReloadUI() end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
	exclusive = 1,
	preferredIndex = 3,
}

function W:Apply(data, options, noReload)
	local report = { addons = 0, addonsSkipped = 0, configs = 0, blz = 0, blzSkipped = 0,
		layout = 0, layoutSkipped = 0, vars = 0, varsSkipped = 0 }
	U1.PROFILE_CHANGED = true
	-- 每一步单独 pcall：某一步出错也要走完整个导入并落到重载询问，不能半路停住
	local function stage(name, fn, ...)
		local ok, a, b = pcall(fn, ...)

		if not ok then
			report.errors = report.errors or {}
			report.errors[#report.errors + 1] = name .. "：" .. tostring(a)
			print("|cffff5555[配置分享导入] " .. name .. " 出错：|r" .. tostring(a))

			return nil, nil
		end

		return a, b
	end

	local t0 = nowMs()
	local backupName = stage("备份", backupBeforeImport)
	report.backup = backupName
	local tBackup = nowMs() - t0
	local oldSyncReady = U1.sharedSyncReady
	U1.sharedSyncReady = false

	if options.configs and type(data.u1db) == "table" then
		report.configs = stage("插件中心设置", applyU1Configs, data.u1db.configs, data.u1db.frames) or 0
	end

	local tConfigs = nowMs() - t0 - tBackup

	if options.addons and type(data.u1db) == "table" then
		local done, skipped = stage("插件启停", applyU1Addons, data.u1db.addons)
		report.addons, report.addonsSkipped = done or 0, skipped or 0
		-- lnui: 启停状态立刻写盘，重载后读到的才是刚导入的状态
		if C_AddOns and C_AddOns.SaveAddOns then pcall(C_AddOns.SaveAddOns) end
	end

	local tAddons = nowMs() - t0 - tBackup - tConfigs

	if options.blz then
		local done, skipped = stage("暴雪设置", applyBlzVariable, data.blz_variable)
		report.blz, report.blzSkipped = done or 0, skipped or 0
	end

	local tBlz = nowMs() - t0 - tBackup - tConfigs - tAddons

	if options.layout then
		local done, skipped = stage("暴雪布局", applyLayout, data.blzlayout)
		report.layout, report.layoutSkipped = done or 0, skipped or 0
	end

	local tLayout = nowMs() - t0 - tBackup - tConfigs - tAddons - tBlz

	if options.vars and type(data.addon_variable) == "table" then
		pendingAddonVariables = { data = data.addon_variable, blacklist = self.blacklist, report = report }
		evFrame:RegisterEvent("PLAYER_LOGOUT")
	end

	U1.sharedSyncReady = oldSyncReady
	U1DBG = U1DBG or {}
	U1DBG.profilesIOReport = report

	if self.debugPrint or nowMs() - t0 > 200 then
		print(format("[配置分享导入] 备份 %.0f｜设置 %.0f｜启停 %.0f｜暴雪 %.0f｜布局 %.0f｜合计 %.0fms",
			tBackup, tConfigs, tAddons, tBlz, tLayout, nowMs() - t0))
	end

	if noReload then
		-- 重载不在这里做：由确定按钮弹出暴雪确认框，点“立即重载”时由暴雪的代码去重载
		return
	end

	-- 其他入口（非导入流程）直接重载
	U1ReloadUI()
end

-- 导入完成后，用暴雪的 StaticPopup 询问是否立即重载：
-- 它的按钮回调走的是暴雪自己的代码，12.1.7 里只有这条路径能调起重载。
function W:ShowReloadPrompt()

	if StaticPopup_Show and StaticPopupDialogs and StaticPopupDialogs["U1PIO_RELOAD"] then
		pcall(StaticPopup_Show, "U1PIO_RELOAD")
	else
		U1Message(L["配置已导入，请手动输入 /reload 重载界面。"] or "配置已导入，请手动输入 /reload 重载界面。")
	end
end

local C_MAIN_FRAME = "U1ProfilesIOFrame"
local C_CONFIRM_FRAME = "U1ProfilesIOConfirmFrame"
local C_PICK_FRAME = "U1ProfilesIOPickFrame"

local function getParentFrame()
	return UIParent
end

local function makeDialogDraggable(f)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
end

function W:Message(text, isError)
	local f = self.Frame
	if not f then return end
	f.msg:SetText(text or "")

	if isError then
		f.msg:SetTextColor(1, 0.25, 0.2)
	else
		f.msg:SetTextColor(0.4, 1, 0.4)
	end
end

-- 折行显示：多行 EditBox 对一条超长的“单行”文本做整段 word-wrap 会卡到界面无响应，
-- 这里按固定列数预先插入换行。插入的换行符不影响导入：deserialize 会先
-- gsub(str, "[%c ]", "") 去掉所有控制字符和空格。
local C_WRAP_COLUMNS = 64
local C_WRAP_MIN_LENGTH = 300

local function wrapForDisplay(str)
	if type(str) ~= "string" or #str < C_WRAP_MIN_LENGTH then return str end
	-- 必须按 UTF-8 字符边界切：字符串里含中文（角色名、配置名），按字节切会切出非法 UTF-8，
	-- 而客户端遇到含非法 UTF-8 的 SetText 会把输入框直接清空。
	local out, n, i = {}, #str, 1

	while i <= n do
		local stop, cols = i - 1, 0

		while cols < C_WRAP_COLUMNS and stop < n do
			local b = strbyte(str, stop + 1)
			local step = 1
			if b >= 240 then step = 4
			elseif b >= 224 then step = 3
			elseif b >= 192 then step = 2
			end

			if stop + step > n then step = 1 end
			stop = stop + step
			-- 中文等宽字符按两列算，避免含中文的行在框里横向溢出
			cols = cols + (step > 1 and 2 or 1)
		end

		if stop >= n then
			out[#out + 1] = strsub(str, i, n)
			break
		end

		-- 不要把 "!x" 转义对或 "~S"/"~N" 这类标记从中间切开
		while stop > i do
			local b = strbyte(str, stop)
			if b == 33 or b == 126 then stop = stop - 1 else break end
		end

		out[#out + 1] = strsub(str, i, stop)
		i = stop + 1
	end

	return tconcat(out, "\n")
end

function W:CreateMainFrame()
	local f = WW:Frame(C_MAIN_FRAME, getParentFrame(), "BasicFrameTemplateWithInset")
		:Size(560, 520):CENTER(0, 40):SetToplevel(1):SetFrameStrata("DIALOG"):Hide():un()
	f.TitleText:SetText(L["配置分享"])
	makeDialogDraggable(f)
	f:SetScript("OnHide", function(self)
		tDeleteItem(UISpecialFrames, self:GetName())
		if self.edit then self.edit:ClearFocus() end
	end)

	local label = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	label:SetPoint("TOPLEFT", 14, -36)
	label:SetTextColor(1, 0.82, 0)
	label:SetText(L["配置字符串"])
	-- 输入框外框：参考 Myslot 的做法，用描边的容器把输入区域框出来
	local box = CreateFrame("Frame", C_MAIN_FRAME .. "Box", f, "BackdropTemplate")
	box:SetPoint("TOPLEFT", 10, -54)
	box:SetPoint("BOTTOMRIGHT", -30, 102)
	box:SetBackdrop({
		bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
		edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
		tile = true, tileEdge = true, tileSize = 16,
		insets = { left = 2, right = 2, top = 2, bottom = 2 },
	})
	box:SetBackdropColor(0, 0, 0, 0.85)
	box:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)
	box:EnableMouse(true)
	local scroll = CreateFrame("ScrollFrame", C_MAIN_FRAME .. "Scroll", box, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 8, -8)
	scroll:SetPoint("BOTTOMRIGHT", -34, 8)
	-- 多行 EditBox 必须显式给高度，否则高度为 0，文字写进去也看不见。
	-- 这里只数换行符（折行是我们自己插入的，行数已知），不做任何 word-wrap 计算。
	local edit = CreateFrame("EditBox", C_MAIN_FRAME .. "EditBox", scroll)
	edit:SetAutoFocus(false)
	edit:EnableMouse(true)
	edit:SetMultiLine(true)
	edit:SetMaxLetters(0)
	edit:SetFontObject(ChatFontNormal)
	edit:SetTextInsets(6, 6, 4, 4)
	edit:SetWidth(math.max((scroll:GetWidth() or 470) - 12, 120))
	scroll:SetScrollChild(edit)
	edit:SetScript("OnEscapePressed", edit.ClearFocus)
	edit:SetScript("OnTabPressed", edit.ClearFocus)
	local C_LINE_HEIGHT = 14

	local function updateEditHeight()
		local text = edit:GetText() or ""
		local _, breaks = gsub(text, "\n", "")
		local h = (breaks + 1) * C_LINE_HEIGHT + 12
		if h < (scroll:GetHeight() or 0) then h = scroll:GetHeight() or h end
		edit:SetHeight(h)
	end

	edit.UpdateHeight = updateEditHeight
	edit.LineHeight = C_LINE_HEIGHT
	local placeholder = box:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	placeholder:SetPoint("TOPLEFT", 18, -16)
	placeholder:SetPoint("TOPRIGHT", -36, -16)
	placeholder:SetJustifyH("LEFT")
	placeholder:SetWordWrap(true)
	placeholder:SetTextColor(0.55, 0.55, 0.55)
	placeholder:SetText(L["在这里粘贴配置字符串，或点下面的“导出”生成。"])

	local function updatePlaceholder(self)
		local empty = (self:GetText() or "") == ""
		placeholder:SetShown(empty and not self:HasFocus())
	end

	-- 获得焦点时高亮边框，让“光标在哪个框里”一眼可见
	edit:SetScript("OnEditFocusGained", function(self)
		box:SetBackdropBorderColor(1, 0.82, 0, 1)
		updatePlaceholder(self)
	end)

	edit:SetScript("OnEditFocusLost", function(self)
		box:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)
		updatePlaceholder(self)
	end)

	edit:HookScript("OnTextChanged", function(self, userInput)
		updatePlaceholder(self)
		updateEditHeight()
		-- 粘进来一整段超长单行时立刻折行：客户端会对整段超长单行做一遍 word-wrap，那正是卡死的根源
		if self.rewrapping then return end
		local text = self:GetText() or ""

		if #text >= C_WRAP_MIN_LENGTH and not strfind(text, "\n", 1, true) then
			-- 万一客户端把折行结果又还原成单行，最多重试 4 次，避免反复 SetText 死循环
			self.wrapTries = (self.wrapTries or 0) + 1
			if self.wrapTries > 4 then return end
			self.rewrapping = true
			self:SetText(wrapForDisplay(text))
			self.rewrapping = false
		else
			self.wrapTries = 0
		end
	end)

	-- 点外框空白处也能直接落到输入框里
	box:SetScript("OnMouseDown", function(self) edit:SetFocus() end)

	local function onWheel(self, delta)
		local maxScroll = math.max(0, (edit:GetHeight() or 0) - (scroll:GetHeight() or 0))
		local v = (scroll:GetVerticalScroll() or 0) - (delta or 0) * 24
		if v < 0 then v = 0 elseif v > maxScroll then v = maxScroll end
		scroll:SetVerticalScroll(v)
	end

	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", onWheel)
	edit:EnableMouseWheel(true)
	edit:SetScript("OnMouseWheel", onWheel)
	scroll:HookScript("OnSizeChanged", function(self)
		edit:SetWidth(math.max((self:GetWidth() or 470) - 12, 120))
		updateEditHeight()
	end)

	updateEditHeight()
	f.box = box
	f.scroll = scroll
	f.edit = edit
	local exportBtn = TplPanelButton(f):SetText(L["导出"]):Size(80, 22):BOTTOM(f, "BOTTOM", -180, 14):un()
	exportBtn:SetScript("OnClick", function() W:DoExport() end)
	local importBtn = TplPanelButton(f):SetText(L["导入"]):Size(80, 22):BOTTOM(f, "BOTTOM", -90, 14):un()
	importBtn:SetScript("OnClick", function() W:DoImport() end)
	local selectBtn = TplPanelButton(f):SetText(L["全选"]):Size(80, 22):BOTTOM(f, "BOTTOM", 0, 14):un()
	selectBtn:SetScript("OnClick", function()
		edit:SetFocus()
		edit:HighlightText()
	end)

	local clearBtn = TplPanelButton(f):SetText(L["清空"]):Size(80, 22):BOTTOM(f, "BOTTOM", 90, 14):un()
	clearBtn:SetScript("OnClick", function()
		edit:SetText("")
		edit:ClearFocus()
		updatePlaceholder(edit)
		W:Message("")
	end)

	local closeBtn = TplPanelButton(f):SetText(L["关闭"]):Size(80, 22):BOTTOM(f, "BOTTOM", 180, 14):un()
	closeBtn:SetScript("OnClick", function() f:Hide() end)
	f.msg = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	f.msg:SetPoint("BOTTOM", f, "BOTTOM", 0, 38)
	f.msg:SetJustifyH("CENTER")
	f.msg:SetText("")
	f.hint = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	f.hint:SetPoint("BOTTOM", f, "BOTTOM", 0, 58)
	f.hint:SetWidth(500)
	f.hint:SetJustifyH("CENTER")
	f.hint:SetTextColor(0.72, 0.72, 0.72)
	f.hint:SetText(L["点一下输入框出现光标；导出后字符串已自动全选，按 Ctrl+C 复制。"])
	self.Frame = f

	return f
end

function W:ShowGUI()
	local f = self.Frame or self:CreateMainFrame()
	f:Show()
	f:Raise()

	if not tContains(UISpecialFrames, C_MAIN_FRAME) then
		tinsert(UISpecialFrames, C_MAIN_FRAME)
	end
end

function W:ToggleGUI()

	if self.Frame and self.Frame:IsShown() then
		self.Frame:Hide()
	else
		self:ShowGUI()
	end
end

-- 体积报告：列出每家插件设置的编码长度，标出哪些会被跳过。用法：/u1pio size
function W:RunAddonSizeReport()
	local list, total = {}, 0

	for addon, meta in next, TAddonVariableMeta do
		local method = TAddonVariableTypeMethod[resolveVariableType(meta)]

		if method and method.FGet then
			local ok, val = pcall(method.FGet, meta.var)

			if ok and type(val) == "table" and next(val) ~= nil then
				local okSize, s = pcall(serialize, val)
				local n = okSize and #s or 0
				total = total + n
				list[#list + 1] = {
					addon = addon,
					n = n,
					skipped = C_EXPORT_SKIP_ADDONS[addon] or n > C_EXPORT_MAX_ADDON_CHARS,
				}
			end
		end
	end

	table.sort(list, function(a, b) return a.n > b.n end)
	print(format("[配置分享体积] 插件设置合计 %d 字符，单家上限 %d 字符，共 %d 家", total, C_EXPORT_MAX_ADDON_CHARS, #list))

	for i = 1, #list do
		print(format("  %s %s = %d 字符", list[i].skipped and "跳过" or "导出", list[i].addon, list[i].n))
	end
end

-- 自检：把不同长度的文本塞进导入/导出用的那个 EditBox，看客户端实际接受了多少字符。
-- 用法：/u1pio test
function W:RunSelfTest()
	local f = self.Frame or self:CreateMainFrame()
	local e = f.edit

	local function probe(label, text)
		local t0 = nowMs()
		e:SetText(text)
		local got = #((e:GetText()) or "")
		print(format("[配置分享自检] %s：期望 %d，实际 %d，耗时 %.0fms", label, #text, got, nowMs() - t0))
	end

	print("[配置分享自检] 开始，最后一行是 320K，可能长时间卡住，卡住就 /reload")
	e:SetMaxLetters(0)
	probe("短串", "abcdefg")
	probe("含换行", "ab\ncd\nef")
	probe("20K 单行", string.rep("x", 20480))
	probe("40K 单行", string.rep("x", 40960))
	probe("80K 单行", string.rep("x", 81920))
	probe("160K 单行", string.rep("x", 163840))
	probe("160K 折行", wrapForDisplay(string.rep("x", 163840)))
	probe("320K 单行(可能卡)", string.rep("x", 327680))
	probe("320K 折行", wrapForDisplay(string.rep("x", 327680)))
	-- 粘贴走的是 Insert，不是 SetText，这里单独量一遍
	local function probeInsert(label, text)
		e:SetText("")
		e:SetFocus()
		local t0 = nowMs()
		e:Insert(text)
		local got = #((e:GetText()) or "")
		print(format("[配置分享自检] %s：Insert 期望 %d，实际 %d，耗时 %.0fms", label, #text, got, nowMs() - t0))
	end

	probeInsert("Insert 80K 单行", string.rep("x", 81920))
	probeInsert("Insert 160K 折行", wrapForDisplay(string.rep("x", 163840)))
	e:SetText("")
	U1Message(L["自检结果已输出到聊天框。"])
end

local function setTextAndMeasure(edit, text)
	edit.rewrapping = true
	edit:SetText(text)
	edit.rewrapping = false
	local got = edit:GetText() or ""

	return #got
end

function W:DoExport()
	local f = self.Frame or self:CreateMainFrame()
	local data = self:Collect()
	local ok, str = pcall(serialize, data)

	if not ok or type(str) ~= "string" then
		self:Message(format(L["导出失败：数据编码出错（%s）"], tostring(str)), true)

		return
	end

	-- 先试折行版（每 C_WRAP_COLUMNS 字符一个换行），避免 EditBox 对超长单行整段 word-wrap
	local wrapped = wrapForDisplay(str)
	local gotWrapped = setTextAndMeasure(f.edit, wrapped)
	local gotRaw = 0

	if gotWrapped < #str then
		-- 折行版被客户端丢掉时，退回原始单行（旧版行为），并记录两者实际写入长度用于定位
		gotRaw = setTextAndMeasure(f.edit, str)

		if gotRaw >= #str then
			-- 单行没有换行符，按宽度估算行数撑高，否则只有一行高
			local lh = f.edit.LineHeight or 14
			local cpl = math.max(20, math.floor((f.edit:GetWidth() or 466) / 6))
			f.edit:SetHeight(math.ceil(#str / cpl) * lh + 12)
			if f.scroll and f.scroll.SetVerticalScroll then f.scroll:SetVerticalScroll(0) end
			f.edit:SetFocus()
			f.edit:HighlightText()
			self:Message(format(L["已生成配置字符串（%d 字符，折行后被客户端丢弃，已改用单行），已全选。"], #str), true)

			return
		end

		self:Message(format(L["导出失败：字符串写不进输入框（原串 %d 字符，折行后 %d 字符，实际写入 %d / %d）"],
			#str, #wrapped, gotWrapped, gotRaw), true)

		return
	end

	if f.edit.UpdateHeight then f.edit.UpdateHeight() end
	if f.scroll and f.scroll.SetVerticalScroll then f.scroll:SetVerticalScroll(0) end
	f.edit:SetFocus()
	f.edit:HighlightText()
	self:Message(format(L["已生成配置字符串（%d 字符），已全选，直接 Ctrl+C 即可。"], #str))
end

function W:DoImport()
	local f = self.Frame or self:CreateMainFrame()
	local t0 = nowMs()
	local text = f.edit:GetText()
	local t1 = nowMs()

	if not text or text == "" then
		self:Message(L["请先把配置字符串粘贴到上面的输入框。"], true)

		return
	end

	local ok, data = deserialize(text)
	local t2 = nowMs()

	if not ok or type(data) ~= "table" then
		self:Message(L["不是正确的字符串，请检查是否复制完整。"], true)

		return
	end

	data.u1db = type(data.u1db) == "table" and data.u1db or nil
	data.blz_variable = type(data.blz_variable) == "table" and data.blz_variable or nil
	data.blzlayout = type(data.blzlayout) == "table" and data.blzlayout or nil
	data.addon_variable = type(data.addon_variable) == "table" and data.addon_variable or nil

	if data.u1db == nil and data.blz_variable == nil and data.blzlayout == nil and data.addon_variable == nil then
		self:Message(L["字符串里没有可导入的设置。"], true)

		return
	end

	if InCombatLockdown() then
		self:Message(L["战斗中无法导入，请脱离战斗后再试。"], true)

		return
	end

	self:Message("")
	self:ShowConfirm(data)

	if self.debugPrint or nowMs() - t0 > 200 then
		print(format("[配置分享导入] 取文本 %d 字符 %.0fms｜解析 %.0fms｜确认框 %.0fms",
			#text, t1 - t0, t2 - t1, nowMs() - t2))
	end
end

local function newSectionCheck(dialog, index, text, tooltip)
	local cb = TplCheckButton(dialog):SetText(text):TL(26, -44 - (index - 1) * 26):un()
	if tooltip then CoreUIEnableTooltip(cb, text, tooltip) end

	return cb
end

function W:CreateConfirmFrame()
	local d = WW:Frame(C_CONFIRM_FRAME, getParentFrame(), "BasicFrameTemplateWithInset")
		:Size(420, 272):CENTER(0, -20):SetToplevel(1):SetFrameStrata("DIALOG"):Hide():un()
	d.TitleText:SetText(L["导入配置"])
	makeDialogDraggable(d)
	d:SetScript("OnHide", function()
		if W.Picker then W.Picker:Hide() end
	end)

	d.cbAddons = newSectionCheck(d, 1, L["老农插件中心插件启停状态"], L["启用/停用哪些插件。"])
	d.cbConfigs = newSectionCheck(d, 2, L["老农插件中心设置"], L["控制台里的所有选项以及窗口位置（会覆盖当前角色的设置）。"])
	d.cbBlz = newSectionCheck(d, 3, L["暴雪界面设置"], L["ESC-界面里的选项，例如自动拾取、镜头、姓名板等。"])
	d.cbLayout = newSectionCheck(d, 4, L["暴雪界面布局"], L["聊天框设置、玩家/目标/焦点头像的位置。"])
	d.cbVars = newSectionCheck(d, 5, L["插件设置状态"], L["常见界面类插件的配置（AceDB 按方案导入，不影响本角色其它方案）。"])
	d.cbAddons.func = function(cb) W.optAddons = cb:GetChecked() and true or false end
	d.cbConfigs.func = function(cb) W.optConfigs = cb:GetChecked() and true or false end
	d.cbBlz.func = function(cb) W.optBlz = cb:GetChecked() and true or false end
	d.cbLayout.func = function(cb) W.optLayout = cb:GetChecked() and true or false end
	d.cbVars.func = function(cb) W.optVars = cb:GetChecked() and true or false end
	d.pick = TplPanelButton(d):SetText(L["选择插件"]):Size(84, 20):TL(266, -152):un()
	d.pick:SetScript("OnClick", function() W:ShowPicker() end)
	d.note = d:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	d.note:SetPoint("TOPLEFT", 26, -188)
	d.note:SetWidth(368)
	d.note:SetJustifyH("LEFT")
	d.note:SetTextColor(0.85, 0.85, 0.85)
	d.note:SetText(L["确定后立即应用配置，随后会询问是否立即重载；导入前的配置会自动保存成“导入前备份”方案。"])
	local cancel = TplPanelButton(d):SetText(L["取消"]):Size(84, 22):BOTTOM(d, "BOTTOM", 60, 20):un()
	cancel:SetScript("OnClick", function() d:Hide() end)
	local okay = TplPanelButton(d):SetText(L["确定"]):Size(84, 22):BOTTOM(d, "BOTTOM", -60, 20):un()

	okay:SetScript("OnClick", function()
		local data = W.pending
		d:Hide()
		if not data then return end
		W.pending = nil
		W:Apply(data, W:GetOptions(), true)
		W:ShowReloadPrompt()
	end)

	self.Confirm = d

	return d
end

function W:GetOptions()
	return {
		addons = self.optAddons,
		configs = self.optConfigs,
		blz = self.optBlz,
		layout = self.optLayout,
		vars = self.optVars,
	}
end

function W:EnableSection(cb, enabled)
	CoreUIEnableOrDisable(cb, enabled)
	cb:SetChecked(enabled and true or false)
	local fs = cb:GetFontString()

	if fs then
		if enabled then
			fs:SetTextColor(1, 1, 1)
		else
			fs:SetTextColor(0.5, 0.5, 0.5)
		end
	end
end

function W:ShowConfirm(data)
	local d = self.Confirm or self:CreateConfirmFrame()
	self.pending = data
	self.blacklist = {}
	local u1 = data.u1db
	local hasAddons = type(u1) == "table" and type(u1.addons) == "table" and next(u1.addons) ~= nil
	local hasConfigs = type(u1) == "table" and ((type(u1.configs) == "table" and next(u1.configs) ~= nil) or (type(u1.frames) == "table" and next(u1.frames) ~= nil))
	local hasBlz = type(data.blz_variable) == "table" and next(data.blz_variable) ~= nil
	local hasLayout = type(data.blzlayout) == "table" and next(data.blzlayout) ~= nil
	local hasVars = type(data.addon_variable) == "table" and next(data.addon_variable) ~= nil
	self.optAddons, self.optConfigs = hasAddons, hasConfigs
	self.optBlz, self.optLayout = hasBlz, hasLayout
	self.optVars = hasVars
	self:EnableSection(d.cbAddons, hasAddons)
	self:EnableSection(d.cbConfigs, hasConfigs)
	self:EnableSection(d.cbBlz, hasBlz)
	self:EnableSection(d.cbLayout, hasLayout)
	self:EnableSection(d.cbVars, hasVars)
	CoreUIShowOrHide(d.pick, hasVars)

	if U1DB and U1DB.shareAddonEnable then
		d.note:SetText(L["注意：当前开启了“共享启停”，导入的插件状态可能会在下次登录时被共享方案覆盖。"])
		d.note:SetTextColor(1, 0.6, 0.2)
	else
		d.note:SetText(L["确定后立即应用配置，随后会询问是否立即重载；导入前的配置会自动保存成“导入前备份”方案。"])
		d.note:SetTextColor(0.85, 0.85, 0.85)
	end

	d:Show()
	d:Raise()
	self.pending = data
end

function W:GetAddonVarTitle(addon)
	local info = U1GetAddonInfo and U1GetAddonInfo(addon)
	local title = info and (info.title or info.name)

	if type(title) ~= "string" or title == "" then
		if C_AddOns and C_AddOns.GetAddOnMetadata then
			title = C_AddOns.GetAddOnMetadata(addon, "Title")
		end
	end

	if type(title) ~= "string" or title == "" then return addon end
	if strlower(title) == strlower(addon) then return title end
	local label = format("%s (%s)", title, addon)
	if #label <= 34 then return label end

	return title
end

function W:CreatePicker()
	local p = WW:Frame(C_PICK_FRAME, getParentFrame(), "BasicFrameTemplateWithInset")
		:Size(300, 200):TOP(C_CONFIRM_FRAME, "TOPRIGHT", -8, 0):SetToplevel(1):SetFrameStrata("DIALOG"):Hide():un()
	p.TitleText:SetText(L["选择要导入的插件设置"])
	makeDialogDraggable(p)
	local sf = WW:ScrollFrame(nil, p, "MinimalScrollFrameTemplate"):TL(14, -30):BR(-30, 44):un()
	local content = CreateFrame("Frame", nil, sf)
	content:SetSize(236, 1)
	sf:SetScrollChild(content)

	local function onWheel(self, delta)
		if not sf then return end
		local maxScroll = math.max(0, content:GetHeight() - sf:GetHeight())
		sf:SetVerticalScroll(math.min(maxScroll, math.max(0, sf:GetVerticalScroll() - delta * 24)))
	end

	sf:SetScript("OnMouseWheel", onWheel)
	p:EnableMouseWheel(true)
	p:SetScript("OnMouseWheel", onWheel)
	p.scroll = sf
	p.content = content
	p.list = {}
	local close = TplPanelButton(p):SetText(L["关闭"]):Size(84, 22):BOTTOM(p, "BOTTOM", 0, 12):un()
	close:SetScript("OnClick", function() p:Hide() end)
	self.Picker = p

	return p
end

function W:ShowPicker()
	if not self.pending then return end
	local vars = self.pending.addon_variable
	if type(vars) ~= "table" then return end
	local p = self.Picker or self:CreatePicker()
	local keys = {}

	for addon, val in pairs(vars) do
		if type(addon) == "string" and type(val) == "table" then
			keys[#keys + 1] = addon
		end
	end

	table.sort(keys)
	local index = 0

	for i = 1, #keys do
		local addon = keys[i]
		index = index + 1
		local cb = p.list[index]

		if not cb then
			cb = TplCheckButton(p.content):TL(4, -4 - (index - 1) * 24):un()
			cb.func = function(self) W.blacklist[self.addonKey] = not self:GetChecked() and true or false end
			p.list[index] = cb
		end

		cb.addonKey = addon
		cb:SetText(self:GetAddonVarTitle(addon))
		cb:Show()
		cb:SetChecked(self.blacklist[addon] ~= false)
	end

	for i = index + 1, #p.list do
		p.list[i]:Hide()
	end

	p.content:SetHeight(math.max(1, index * 24 + 8))
	p.scroll:SetVerticalScroll(0)
	p:SetHeight(math.max(240, math.min(560, 128 + index * 24)))
	p:Show()
	p:Raise()
end

function W:OnFileLoad()
	CoreUIRegisterSlash("U1PROFILESIO", "/u1ep", "/u1pio", function(msg)
		msg = type(msg) == "string" and strlower(msg) or ""

		if msg == "test" then
			W:RunSelfTest()

			return
		elseif msg == "size" then
			W:RunAddonSizeReport()

			return
		elseif msg == "debug" then
			W.debugPrint = not W.debugPrint
			print("[配置分享] 导入计时输出已" .. (W.debugPrint and "开启" or "关闭"))

			return
		end

		W:ToggleGUI()
	end)

	local f = CreateFrame("Frame")
	f:RegisterEvent("PLAYER_LOGIN")
	f:SetScript("OnEvent", function()
		f:UnregisterEvent("PLAYER_LOGIN")
		local r = U1DBG and U1DBG.profilesIOReport
		if type(r) ~= "table" then return end
		U1DBG.profilesIOReport = nil
		local parts = {}

		if r.backup then
			parts[#parts + 1] = format(L["已保存备份方案：%s"], r.backup)
		end

		if r.addons > 0 or r.addonsSkipped > 0 then
			parts[#parts + 1] = format(L["插件启停状态 %d 项"], r.addons)
		end

		if r.configs > 0 then
			parts[#parts + 1] = format(L["插件中心设置 %d 项"], r.configs)
		end

		if r.blz > 0 then
			parts[#parts + 1] = format(L["暴雪设置 %d 项"], r.blz)
		end

		if r.layout > 0 then
			parts[#parts + 1] = L["暴雪布局"]
		end

		if r.vars > 0 then
			parts[#parts + 1] = format(L["插件设置 %d 项"], r.vars)
		end

		if #parts > 0 then
			U1Message(format(L["导入完成：%s"], table.concat(parts, "，")))
		else
			U1Message(L["导入完成，但没有写入任何设置，请检查字符串内容。"])
		end

		if (r.addonsSkipped + r.blzSkipped + r.layoutSkipped + r.varsSkipped) > 0 then
			U1Message(format(L["有 %d 项设置因插件缺失或被保护而跳过。"],
				r.addonsSkipped + r.blzSkipped + r.layoutSkipped + r.varsSkipped))
		end

		if type(r.errors) == "table" then
			for i = 1, #r.errors do
				U1Message("|cffff5555导入步骤出错：" .. tostring(r.errors[i]) .. "|r")
			end
		end
	end)
end

W:OnFileLoad()

if DEBUG_MODE then
	function W:DevSerialize() return serialize(W:Collect()) end

	function W:DevDeserialize(str) return deserialize(str) end

	function W:DevApplyVars(tbl, blacklist) return applyAddonVariables(tbl, blacklist) end
end
