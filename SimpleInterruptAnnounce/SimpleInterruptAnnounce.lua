local addonName, addon = ...
addon.version = C_AddOns.GetAddOnMetadata(addonName, 'Version')

_G[addonName] = addon

addon.cfg = {
	cfgversion = 1,
	isEnabled = true,
	soundOwn = '',
	soundOther = '',
	solo = { own = 'self', other = 'off' },
	instance = { own = 'self', other = 'self' },
	party = { own = 'self', other = 'self' },
	raid = { own = 'say', other = 'self' },
}

addon.frame = CreateFrame('Frame', addonName .. 'Frame')
addon.frame:Hide()

local cfg = addon.cfg
local frame = addon.frame

function addon:Enable()
	if not self.cfg.isEnabled then
		self.cfg.isEnabled = true
		self.frame:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	end
end

function addon:Disable()
	if self.cfg.isEnabled then
		self.cfg.isEnabled = false
		self.frame:UnregisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	end
end

local raidIconLookup = {
	[COMBATLOG_OBJECT_RAIDTARGET1]=1,
	[COMBATLOG_OBJECT_RAIDTARGET2]=2,
	[COMBATLOG_OBJECT_RAIDTARGET3]=3,
	[COMBATLOG_OBJECT_RAIDTARGET4]=4,
	[COMBATLOG_OBJECT_RAIDTARGET5]=5,
	[COMBATLOG_OBJECT_RAIDTARGET6]=6,
	[COMBATLOG_OBJECT_RAIDTARGET7]=7,
	[COMBATLOG_OBJECT_RAIDTARGET8]=8,
}

local raidIconMsgStrings = {
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_2.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_3.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_4.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_5.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_6.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_7.blp:0|t',
	'|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8.blp:0|t',
}

local raidIconChatStrings = {
	'{rt1}', '{rt2}', '{rt3}', '{rt4}',
	'{rt5}', '{rt6}', '{rt7}', '{rt8}',
}

local compactModeLookup = {
	o='off',
	m='self',
	s='say',
	p='party',
	r='raid',
	i='instance',
}

local lastTime, lastSpellID

local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
local GetSpellLink = C_Spell.GetSpellLink
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local PlaySoundFile = PlaySoundFile
local UnitClass = UnitClass
local UnitCreatureFamily = UnitCreatureFamily
local UnitName = UnitName

local function UpdateCfg(dst, src)
	for k, v in pairs(src) do
		if type(v) == 'table' then
			if type(dst[k]) == 'table' then
				UpdateCfg(dst[k], v)
			else
				dst[k] = UpdateCfg({}, v)
			end
		elseif type(dst[k]) ~= 'table' then
			dst[k] = v
		end
	end
	return dst
end

local function SplitString(s)
	local t = {}
	for w in s:gmatch('%S+') do
		t[#t + 1] = w
	end
	return unpack(t)
end

local function StringOwns(s)
	if s:sub(-1):find('[sxzSXZ]') then
		return s .. '\''
	else
		return s .. '\'s'
	end
end

local GetPlayerName
do
	local playerName

	function GetPlayerName()
		if not playerName then
			local a = UnitName('player')
			if a and a ~= UNKNOWNOBJECT then
				playerName = a
			end
		end
		return playerName
	end
end

local GetSpellLinkCached
do
	local spellLinkCache = {}

	function GetSpellLinkCached(spellID)
		local a = spellLinkCache[spellID]
		if not a then
			a = GetSpellLink(spellID)
			spellLinkCache[spellID] = a
		end
		return a
	end
end

local function GetRaidIconString(raidIcon, mode)
	local s = ''

	if raidIcon then
		if mode == 'self' then
			s = raidIconMsgStrings[raidIcon]
		else
			s = raidIconChatStrings[raidIcon]
		end
	end

	return s
end

frame:SetScript('OnEvent', function(self, event, ...)
	local a = self[event]
	if a then
		a(self, ...)
	end
end)

function frame:ADDON_LOADED(name)
	if name ~= addonName then return end

	self:UnregisterEvent('ADDON_LOADED')

	if not SIACFG then SIACFG = {} end
	UpdateCfg(cfg, SIACFG)

	if cfg.isEnabled then
		self:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	end
end

function frame:PLAYER_LOGIN()
	SLASH_SIA1 = '/sia'
	SlashCmdList['SIA'] = function(msg)
		self:OnSlashCmd(SplitString((msg or ''):lower()))
	end
end

function frame:PLAYER_LOGOUT()
	UpdateCfg(SIACFG, cfg)
end

function frame:COMBAT_LOG_EVENT_UNFILTERED()
	local timeStamp, subEvent, _, _, sourceName, sourceFlags, _, _, destName, _, destRaidFlags, spellID, _, _, extraSpellID = CombatLogGetCurrentEventInfo()

	if subEvent ~= 'SPELL_INTERRUPT' then return end

	if timeStamp == lastTime and spellID == lastSpellID then return end

	lastTime, lastSpellID = timeStamp, spellID

	local inInstanceGroup = IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
	local inGroup, inRaid = IsInGroup(), IsInRaid()
	local inInstance = IsInInstance()

	local config

	if inInstanceGroup then
		config = inInstance and cfg.instance or cfg.solo
	elseif inRaid then
		config = cfg.raid
	elseif inGroup then
		config = cfg.party
	else
		config = cfg.solo
	end

	local raidIcon = raidIconLookup[bit.band(destRaidFlags, COMBATLOG_OBJECT_RAIDTARGET_MASK)]

	if sourceName == GetPlayerName() then
		local mode = config.own

		if mode == 'off' then return end

		if not inInstance and mode == 'say' then mode = 'self' end

		self:AnnounceInterrupt(mode, string.format('已打断 %s%s %s', GetRaidIconString(raidIcon, mode), StringOwns(destName or '?'), GetSpellLinkCached(extraSpellID)), cfg.soundOwn)
	elseif bit.band(sourceFlags, COMBATLOG_OBJECT_AFFILIATION_MINE) ~= 0 then
		local mode = config.own

		if mode == 'off' then return end

		if not inInstance and mode == 'say' then mode = 'self' end

		self:AnnounceInterrupt(mode, string.format('My %s 已打断 %s%s %s', sourceName or '?', GetRaidIconString(raidIcon, mode), StringOwns(destName or '?'), GetSpellLinkCached(extraSpellID)), cfg.soundOwn)
	else
		local mode = config.other

		if mode == 'off' then return end

		if not inInstance and mode == 'say' then mode = 'self' end

		if (inRaid and bit.band(sourceFlags, COMBATLOG_OBJECT_AFFILIATION_RAID) ~= 0) or (inGroup and bit.band(sourceFlags, COMBATLOG_OBJECT_AFFILIATION_PARTY) ~= 0) then
			local name = sourceName or '?'

			if mode == 'self' and bit.band(sourceFlags, COMBATLOG_OBJECT_TYPE_PLAYER) ~= 0 then
				local _, classFileName = UnitClass(name)
				name = '|c' .. RAID_CLASS_COLORS[classFileName or 'PRIEST'].colorStr .. name .. '|r'
			end

			self:AnnounceInterrupt(mode, string.format('%s 已打断 %s%s %s', name, GetRaidIconString(raidIcon, mode), StringOwns(destName or '?'), GetSpellLinkCached(extraSpellID)), cfg.soundOther)  --lnui
		end
	end
end

frame:RegisterEvent('ADDON_LOADED')
frame:RegisterEvent('PLAYER_LOGIN')
frame:RegisterEvent('PLAYER_LOGOUT')

function frame:Print(...)
	return print(LOCALE_zhCN and '|c00fffc01提醒|r:' or '|c00fffc01提醒|r:', ...)  --lnui
end

function frame:Printf(s, ...)
	return print(LOCALE_zhCN and '|c00fffc01提醒|r:' or '|c00fffc01提醒|r:', string.format(s, ...))  --lnui
end

function frame:AnnounceInterrupt(mode, msg, sound)
	if mode == 'self' then
		self:Print(msg)
	else
		if (mode == 'instance') then mode = 'INSTANCE_CHAT' end

		SendChatMessage(msg, mode:upper())
	end
	if sound ~= '' then
		PlaySoundFile(sound, 'MASTER')
	end
end

function frame:PrintMode(mode, config)
	self:Printf('|cFF20E020%s|r modes: own -> |cFF20E020%s|r, other -> |cFF20E020%s|r', mode, config.own, config.other)
end

function frame:ParseCmdModes(cmd, config, own, other)
	if own then
		if own == 'off' then
			config.own = 'off'
		elseif own == 'self' then
			config.own = 'self'
		elseif own == 'say' then
			config.own = 'say'
		elseif own == 'instance' and cmd == 'instance' then
			config.own = 'instance'
		elseif own == 'party' and (cmd == 'party' or cmd == 'raid') then
			config.own = 'party'
		elseif own == 'raid' and cmd == 'raid' then
			config.own = 'raid'
		else
			self:Print('invalid mode for |cFF20E020' .. cmd .. '|r own:', own)
			return
		end
	end

	if other then
		if other == 'off' then
			config.other = 'off'
		elseif other == 'self' then
			config.other = 'self'
		elseif other == 'say' then
			config.other = 'say'
		elseif other == 'instance' and cmd == 'instance' then
			config.other = 'instance'
		elseif other == 'party' and (cmd == 'party' or cmd == 'raid') then
			config.other = 'party'
		elseif other == 'raid' and cmd == 'raid' then
			config.other = 'raid'
		else
			self:Print('invalid mode for |cFF20E020' .. cmd .. '|r other:', other)
			return
		end
	end
end

function frame:ParseCompactCmdModes(cmd)
	if cmd:len() ~= 9 then
		self:Print('compact mode must contain 8 characters')
		return
	end
	self:ParseCmdModes('solo', cfg.solo, compactModeLookup[cmd:sub(2, 2)], compactModeLookup[cmd:sub(3, 3)])
	self:ParseCmdModes('instance', cfg.instance, compactModeLookup[cmd:sub(4, 4)], compactModeLookup[cmd:sub(5, 5)])
	self:ParseCmdModes('party', cfg.party, compactModeLookup[cmd:sub(6, 6)], compactModeLookup[cmd:sub(7, 7)])
	self:ParseCmdModes('raid', cfg.raid, compactModeLookup[cmd:sub(8, 8)], compactModeLookup[cmd:sub(9, 9)])
end

function frame:OnSlashCmd(cmd, ...)
	if cmd == 'on' then
		self:Print('Announce turned |cFF20E020on|r')
		addon:Enable()
	elseif cmd == 'off' then
		self:Print('Announce turned |cFFE02020off|r')
		addon:Disable()
	elseif cmd == 'solo' then
		self:ParseCmdModes(cmd, cfg.solo, ...)
		self:PrintMode(cmd, cfg.solo)
	elseif cmd == 'instance' then
		self:ParseCmdModes(cmd, cfg.instance, ...)
		self:PrintMode(cmd, cfg.instance)
	elseif cmd == 'party' then
		self:ParseCmdModes(cmd, cfg.party, ...)
		self:PrintMode(cmd, cfg.party)
	elseif cmd == 'raid' then
		self:ParseCmdModes(cmd, cfg.raid, ...)
		self:PrintMode(cmd, cfg.raid)
	elseif cmd and cmd:sub(1, 1) == '!' then
		self:ParseCompactCmdModes(cmd)
	elseif cmd == 'info' then
		UpdateAddOnMemoryUsage()
		local usedKB = GetAddOnMemoryUsage(addonName)
		self:Printf('Mem usage %.2f KB', usedKB)
		if GetCVar('scriptProfile') == '1' then
			UpdateAddOnCPUUsage()
			local addOnTime = GetAddOnCPUUsage(addonName)
			self:Printf('AddOn CPU usage %.2f (%.2f%%)', addOnTime, (100 * addOnTime) / GetScriptCPUUsage())
			local frameTime, frameCount = GetFrameCPUUsage(frame)
			self:Printf('Frame CPU usage %.2f in %d calls (%.4f per call)', frameTime, frameCount, frameTime / frameCount)
		end
	elseif cmd == 'help' then
		self:Print('For each status (|cFF20E020solo instance party|r and |cFF20E020raid|r), own and')
		self:Print('other mode can be set to |cFF20E020off self say instance party|r or |cFF20E020raid|r.')
		self:Print('Own covers interrupts made by you or your pet, other covers')
		self:Print('interrupts made by any player or pet in your party/raid.')
		self:Print('Examples:')
		self:Print('  |cFF20E020/sia party|r - print current party modes')
		self:Print('  |cFF20E020/sia solo self|r - when solo, own interrupts to yourself')
		self:Print('  |cFF20E020/sia raid say self|r - when raid, own to say, others to self')
	else
		self:Print(addonName, addon.version)
		self:Print('Syntax: /sia <command> [options]')
		self:Print('  |cFF20E020on/off|r - turn announcing on/off')
		self:Print('  |cFF20E020solo/instance/party/raid [own [other]]|r - set mode')
		self:Print('  |cFF20E020help|r - show more help')
		if cfg.isEnabled then
			self:Print('Announcing is |cFF20E020on|r')
		else
			self:Print('Announcing is |cFFE02020off|r')
		end
	end
end
