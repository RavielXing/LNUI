 GladiatorlosSA = LibStub("AceAddon-3.0"):NewAddon("GladiatorlosSA", "AceEvent-3.0","AceConsole-3.0","AceTimer-3.0")

 local AceConfigDialog = LibStub("AceConfigDialog-3.0")
 local AceConfig = LibStub("AceConfig-3.0")
 local L = LibStub("AceLocale-3.0"):GetLocale("GladiatorlosSA")
 local LSM = LibStub("LibSharedMedia-3.0")
 local self, GSA, PlaySoundFile = GladiatorlosSA, GladiatorlosSA, PlaySoundFile
 local GSA_VERSION = C_AddOns.GetAddOnMetadata("GladiatorlosSA2", "Version")
 local GSA_GAME_VERSION = "11.0.5"
 local GSA_EXPANSION = ""
 local gsadb
 local soundz,sourcetype,sourceuid,desttype,destuid = {},{},{},{},{}
 local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
 local canSpeakHere = false
 local playerCurrentZone = ""
 local opponentName = ""
 local duelingOn = false

--lnui
 local LSM_GSA_SOUNDFILES = {
	["GSA-Demo"] = "Interface\\AddOns\\GladiatorlosSA2\\Voice_Custom\\Will-Demo.ogg",
 }

 local GSA_LOCALEPATH = {
	zhCN = "GladiatorlosSA_zhCN\\Voice_zhCN",
 }
 self.GSA_LOCALEPATH = GSA_LOCALEPATH

 local GSA_LANGUAGE = {
	["GladiatorlosSA_zhCN\\Voice_zhCN"] = "中文(夏一可)",
 }
 self.GSA_LANGUAGE = GSA_LANGUAGE
--lnui
 local GSA_EVENT = {
	SPELL_CAST_SUCCESS = L["Spell_CastSuccess"],
	SPELL_CAST_START = L["Spell_CastStart"],
	SPELL_AURA_APPLIED = L["Spell_AuraApplied"],
	SPELL_AURA_REMOVED = L["Spell_AuraRemoved"],
	SPELL_INTERRUPT = L["Spell_Interrupt"],
	SPELL_SUMMON = L["Spell_Summon"],
	SPELL_EMPOWER_START = L["Spell_EmpowerStart"],
	UNIT_DIED = L["Unit_Died"],
 }
 self.GSA_EVENT = GSA_EVENT

 local GSA_UNIT = {
	any = L["Any"],
	player = L["Player"],
	target = L["Target"],
	focus = L["Focus"],
	mouseover = L["Mouseover"],
	custom = L["Custom"], 
 }
 self.GSA_UNIT = GSA_UNIT

 local GSA_TYPE = {
	[COMBATLOG_FILTER_EVERYTHING] = L["Any"],
	[COMBATLOG_FILTER_FRIENDLY_UNITS] = L["Friendly"],
	[COMBATLOG_FILTER_HOSTILE_PLAYERS] = L["Hostile player"],
	[COMBATLOG_FILTER_HOSTILE_UNITS] = L["Hostile unit"],
	[COMBATLOG_FILTER_NEUTRAL_UNITS] = L["Neutral"],
	[COMBATLOG_FILTER_ME] = L["Myself"],
	[COMBATLOG_FILTER_MINE] = L["Mine"],
	[COMBATLOG_FILTER_MY_PET] = L["My pet"],
	[COMBATLOG_FILTER_UNKNOWN_UNITS] = "Unknown unit",
 }
 self.GSA_TYPE = GSA_TYPE

 local TrackedFriendlyDebuffs = {
	 87204, 	-- Vampiric Touch Horrify
	 196364, 	-- Unstable Affliction Silence
	 1330, 		-- Garrote Silence
	 1833, 		-- Cheap Shot
	 6770, 		-- Sap
	 3355, 		-- Freezing Trap
	 212332, 	-- Smash (DK Abomination)
	 212337,  	-- Powerful Smash (DK Abomination)
	 91800,  	-- Gnaw (DK Ghoul)
	 91797,  	-- Monstrous Claw (DK Ghoul)
	 163505, 	-- Rake Stun
	 199086, 	-- Warpath Stun
	 202335, 	-- Double Barrel Stun
	 215652, 	-- Shield of Virtue silence (Paladin)
	 287254,	-- Remorseless Winter (Death Knight)
	 357021,	-- Consecutive Concussion (Hunter)
	 356727,	-- Spider Sting (Hunter)
	 353084, 	-- Ring of Fire (Burning)
	 389831,	-- Snowdrift (Frost Mage)

	 -- Polymorph
	 118, -- Sheep
	 28271,-- Turtle
	 28272, -- Pig
	 61305, -- Black Cat
	 61721, -- Rabbit
	 61025, -- Serpent
	 61780, -- Turkey
	 161372, -- Peacock
	 161355, -- Penguin
	 161353, -- Polar Bear Cub
	 161354, -- Monkey
	 126819, -- Porcupine
	 277787, -- Direhorn
	 277792, -- Bumblebee
	 391631, -- Duck
	 383121, -- Mass Poly

	 --Hex (Shaman)
	 51514, -- Frog
	 210873, -- Compy
	 211004, -- Spider
	 211015, -- Cockroach
	 211010, -- Snake
	 269352, -- Skeletal Hatchling
	 277778, -- Zandalari Tendonripper
	 277784, -- Wicker Mongrel
	 309328, -- Living Honey
	 --
	 82691, -- Ring of Frost (Debuff)
	 5782, -- Fear (Warlock)
	 118699, -- Fear (Warlock) for whatever reason the debuff ID is different
	 33786, -- Cyclone (Druid)
	 --[209753] = "success", -- Cyclone (Druid)
	 19386, --Wyvern Sting (Hunter)
	 20066, -- Repentence (Paladin)
	 605, -- Mind Control (Priest)
	 2637, -- Hibernate (Druid)/leave/lea
	 1513, -- Scare Beast (Hunter)

	 339, -- Entangling Roots
	 235963, -- Entangling Roots PvP Talent
	 360806, -- Sleepwalk
	 389794, -- Snowdrift
	 117526, -- Binding Shot (Stun)
 }

 local EpicBGs = {
	2118,	-- Wintergrasp [Epic]
	30,		-- Alterac Valley
	628,	-- Isle of Conquest
	1280,	-- Southshore vs Tarren Mill
	1191,	-- Ashran
	2197	-- Korrak's Revenge
 }

 local alwaysExcludedMaps = {
	-- Time Rifts
	2586,	-- Azmerloth
	2587,	-- A.Z.E.R.O.T.H.
	2593,	-- Azq'roth
	2594,	-- Argus apparently
	2595,	-- Azewrath
	2634,	-- The Warlands
	2635,	-- Ulderoth
	2639	-- Azmourne
 }

 local dbDefaults = {
	profile = {
		all = false,
		arena = true,
		battleground = true,
		epicbattleground = false,
		field = false,
		path = GSA_LOCALEPATH[GetLocale()] or "GladiatorlosSA_zhCN\\Voice_zhCN",--lnui
		path_menu = GSA_LOCALEPATH[GetLocale()] or "GladiatorlosSA_zhCN\\Voice_zhCN",--lnui
		throttle = 0,
		smartDisable = false,
		outputUnlock = false,
		output_menu = "MASTER",
		seenExperimentalWarning = false;
		
		aruaApplied = false,
		aruaRemoved = false,
		castStart = false,
		castSuccess = false,
		interrupt = false,

		aonlyTF = false,
		conlyTF= false,
		sonlyTF = false,
		ronlyTF = false,
		drinking = false,
		class = false,
		connected = false,
		interruptedfriendly = true,
		ShatteringThrowSuccess = false,
		penance = false,
		groveGuardians = false,
		totemOfWrath = false,
		
		custom = {},
	}	
 }

 GSA.log = function(msg) DEFAULT_CHAT_FRAME:AddMessage("|cFF33FF22GladiatorlosSA|r: "..msg) end

 local function RegisterSound(soundName, soundPath)
	if (type(soundName) ~= "string" or type(soundPath) ~= "string") then return end
	if (soundName == "" or soundPath == "") then return end

	soundz[soundName] = soundPath
	LSM:Register("sound", soundName, soundPath)
 end

 for soundName, soundPath in pairs(LSM_GSA_SOUNDFILES) do RegisterSound(soundName, soundPath) end
 for index, soundName in pairs(LSM:List("sound")) do soundz[soundName] = LSM:Fetch("sound", soundName) end

 local function LSMRegistered(event, mediaType, name)
	if (mediaType == "sound") then
		soundz[name] = LSM:Fetch(mediaType, name)
	end
 end

 function GladiatorlosSA:OnInitialize()
	self:SetExpansion()

	for _,v in pairs(self.spellList) do
		for _,spell in pairs(v) do
			if dbDefaults.profile[spell] == nil then dbDefaults.profile[spell] = true end
		end
	end
	
	self.db1 = LibStub("AceDB-3.0"):New("GladiatorlosSADB",dbDefaults, "Default");
	-- DEFAULT_CHAT_FRAME:AddMessage("|cff69CCF0 " .. L["GladiatorlosSA2"] ..  "|cffFF7D0A " .. GSA_VERSION .." |r(|cff9482C9" .. GSA_GAME_VERSION .. " "  .. GSA_EXPANSION .. "|r)");--lnui
	self.db1.RegisterCallback(self, "OnProfileChanged", "ChangeProfile")
	self.db1.RegisterCallback(self, "OnProfileCopied", "ChangeProfile")
	self.db1.RegisterCallback(self, "OnProfileReset", "ChangeProfile")
	gsadb = self.db1.profile
	local options = {
		name = "GladiatorlosSA2",
		desc = L["PVP Voice Alert"],
		type = 'group',
		args = {
			creditdesc = {
			order = 1,
			type = "description",
			name = L["GladiatorlosSACredits"].."\n\n",
			cmdHidden = true
			},
			gsavers = {
			order = 2,
			type = "description",
			name = GSA_VERSION,
			cmdHidden = true
			},
		},
	}
	local bliz_options = CopyTable(options)
	LibStub("AceConfig-3.0"):RegisterOptionsTable("GladiatorlosSA_bliz", bliz_options)
	AceConfigDialog:AddToBlizOptions("GladiatorlosSA_bliz", "GladiatorlosSA")
	LSM.RegisterCallback(LSM_GSA_SOUNDFILES, "LibSharedMedia_Registered", LSMRegistered)
	self:OnOptionCreate()
 end

 function GladiatorlosSA:OnEnable()
	GladiatorlosSA:RegisterEvent("PLAYER_ENTERING_WORLD")
	GladiatorlosSA:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
	GladiatorlosSA:RegisterEvent("UNIT_AURA")
	if not GSA_LANGUAGE[gsadb.path] then gsadb.path = GSA_LOCALEPATH[GetLocale()] end
	self.throttled = {}
	self.smarter = 0
 end

 function GladiatorlosSA:OnDisable()
 end

 function GSA:PlaySound(fileName)
	 PlaySoundFile("Interface\\Addons\\" ..gsadb.path.. "\\"..fileName .. ".ogg", gsadb.output_menu)
 end

 function GladiatorlosSA:ArenaClass(id)
	for i = 1 , 5 do
		if id == UnitGUID("arena"..i) then
			return select(2, UnitClass ("arena"..i))
		end
	end
 end

 function GladiatorlosSA:PLAYER_ENTERING_WORLD()
	 self:CanTalkHere()
 end

 function GladiatorlosSA:PlaySpell(listName, spellID, sourceGUID, destGUID, ...)
	local list = self.spellList[listName]
	if not list[spellID] then return end
	if not gsadb[list[spellID]] then return	end
	if gsadb.throttle ~= 0 and self:Throttle("playspell",gsadb.throttle) then return end
	if gsadb.smartDisable then
		if (GetNumGroupMembers() or 0) > 20 then return end
		if self:Throttle("smarter",20) then
			self.smarter = self.smarter + 1
			if self.smarter > 30 then return end
		else 
			self.smarter = 0
		end
	end

		self:PlaySound(list[spellID])

 end

 function GSA:CheckFriendlyDebuffs(spellID)
	 for k in pairs(TrackedFriendlyDebuffs) do
		 if (TrackedFriendlyDebuffs[k] == spellID) then
			 return true
		 end
	 end
end

function GSA:CheckForEpicBG(instanceMapID)
	for k in pairs(EpicBGs) do
		if (EpicBGs[k] == instanceMapID) then
			return true
		end
	end
end

function GSA:IsExcludedMap(instanceMapID)
	for k in pairs(alwaysExcludedMaps) do
		if (alwaysExcludedMaps[k] == instanceMapID) then
			return true
		end
	end
end

function GSA:CanTalkHere()
	local _,currentZoneType = IsInInstance()
	local _,_,_,_,_,_,_,instanceMapID = GetInstanceInfo()
	playerCurrentZone = currentZoneType
	duelingOn = false;

	if (self:IsExcludedMap(instanceMapID)) then
		canSpeakHere = false
		return
	end

	if (not ((currentZoneType == "none" and gsadb.field) or
		(currentZoneType == "pvp" and gsadb.battleground and not self:CheckForEpicBG(instanceMapID)) or
		(currentZoneType == "pvp" and gsadb.epicbattleground and self:CheckForEpicBG(instanceMapID)) or
		(currentZoneType == "arena" and gsadb.arena) or
		(currentZoneType == "scenario" and gsadb.arena) or
		gsadb.all)) then
		canSpeakHere = false
	else
		canSpeakHere = true
	end
end

 function GSA:SpammyDebug()
	 print(sourceName,sourceGUID,destName,destGUID,destFlags,"|cffFF7D0A" .. event.. "|r",spellName,"|cffFF7D0A" .. spellID.. "|r")
	 print("|cffff0000timestamp|r",timestamp,"|cffff0000event|r",event,"|cffff0000hideCaster|r",hideCaster,"|cffff0000sourceGUID|r",sourceGUID,"|cffff0000sourceName|r",sourceName,"|cffff0000sourceFlags|r",sourceFlags,"|cffff0000sourceFlags2|r",sourceFlags2,"|cffff0000destGUID|r",destGUID,"|cffff0000destName|r",destName,"|cffff0000destFlags|r",destFlags,"|cffff0000destFlags2|r",destFlags2,"|cffff0000spellID|r",spellID,"|cffff0000spellName|r",spellName)
 end
	

 function GladiatorlosSA:COMBAT_LOG_EVENT_UNFILTERED(event , ...)

	 local isSanctuary = GetZonePVPInfo()
	 local _,currentZoneType = IsInInstance()
	 if (isSanctuary == "sanctuary") then return end
	 if (not canSpeakHere) then return end

	 local timestamp,event,hideCaster,sourceGUID,sourceName,sourceFlags,sourceFlags2,destGUID,destName,destFlags,destFlags2,spellID = CombatLogGetCurrentEventInfo()
	 if not GSA_EVENT[event] then return end

	 if (destFlags) then
		 for k in pairs(GSA_TYPE) do
			 desttype[k] = CombatLog_Object_IsA(destFlags,k)
		 end
	 else
		 for k in pairs(GSA_TYPE) do
			 desttype[k] = nil
		 end
	 end
	 if (destGUID) then
		 for k in pairs(GSA_UNIT) do
			 destuid[k] = (UnitGUID(k) == destGUID)
		 end
	 else
		 for k in pairs(GSA_UNIT) do
			 destuid[k] = nil
		 end
	 end
	 destuid.any = true
	 if (sourceFlags) then
		 for k in pairs(GSA_TYPE) do
			 sourcetype[k] = CombatLog_Object_IsA(sourceFlags,k)
		 end
	 else
		 for k in pairs(GSA_TYPE) do
			 sourcetype[k] = nil
		 end
	 end
	 if (sourceGUID) then
		 for k in pairs(GSA_UNIT) do
			 sourceuid[k] = (UnitGUID(k) == sourceGUID)
		 end
	 else
		 for k in pairs(GSA_UNIT) do
			 sourceuid[k] = nil
		 end
	 end
	 sourceuid.any = true

	 if (event == "SPELL_AURA_APPLIED" and desttype[COMBATLOG_FILTER_HOSTILE_PLAYERS] and (not gsadb.aonlyTF or destuid.target or destuid.focus) and not gsadb.aruaApplied) then
		 if self:CheckFriendlyDebuffs(spellID) then
			 return
		 end
		 self:PlaySpell("auraApplied", spellID, sourceGUID, destGUID)
		 return
	 elseif (event == "SPELL_AURA_APPLIED" and (desttype[COMBATLOG_FILTER_FRIENDLY_UNITS] or desttype[COMBATLOG_FILTER_ME]) and (not gsadb.aonlyTF or destuid.target or destuid.focus) and not gsadb.aruaApplied) then
		 if self:CheckFriendlyDebuffs(spellID) then
			 self:PlaySpell("auraApplied", spellID, sourceGUID, destGUID)
			 return
		 end
	 elseif (event == "SPELL_AURA_REMOVED" and desttype[COMBATLOG_FILTER_HOSTILE_PLAYERS] and (not gsadb.ronlyTF or destuid.target or destuid.focus) and not gsadb.aruaRemoved) then
		 self:PlaySpell("auraRemoved", spellID, sourceGUID, destGUID)
		 return
	 elseif ((event == "SPELL_CAST_START" or event == "SPELL_EMPOWER_START") and sourcetype[COMBATLOG_FILTER_HOSTILE_PLAYERS] and (not gsadb.conlyTF or sourceuid.target or sourceuid.focus) and not gsadb.castStart) then
		 self:PlaySpell("castStart", spellID, sourceGUID, destGUID)
		 return
	 elseif ((event == "SPELL_CAST_SUCCESS" or event == "SPELL_SUMMON") and sourcetype[COMBATLOG_FILTER_HOSTILE_PLAYERS] and (not gsadb.sonlyTF or sourceuid.target or sourceuid.focus) and not gsadb.castSuccess) then
		 if self:Throttle(tostring(spellID).."default", 0.05) then return end
		 if gsadb.class and playerCurrentZone == "arena" then
			 if spellID == 42292 or spellID == 208683 or spellID == 195710 or spellID == 336126 then
				 local c = self:ArenaClass(sourceGUID)
				 if c then
					 self:PlaySound(c);
					 return
				 end
			 else
				 self:PlaySpell("castSuccess", spellID, sourceGUID, destGUID)
				 return
			 end
		 else
			 self:PlaySpell("castSuccess", spellID, sourceGUID, destGUID)
			 return
		 end
	 elseif (event == "SPELL_INTERRUPT" and desttype[COMBATLOG_FILTER_HOSTILE_PLAYERS] and not gsadb.interrupt) then
		 self:PlaySpell ("friendlyInterrupt", spellID, sourceGUID, destGUID)
		 return
	 elseif (event == "SPELL_INTERRUPT" and (desttype[COMBATLOG_FILTER_FRIENDLY_UNITS] or desttype[COMBATLOG_FILTER_ME]) and not gsadb.interruptedfriendly) then
		 self:PlaySpell ("friendlyInterrupted", spellID, sourceGUID, destGUID)
		 return
	 elseif (event == "UNIT_DIED") then
	 end


	 for k, css in pairs (gsadb.custom) do
		 if css.destuidfilter == "custom" and destName == css.destcustomname then
			 destuid.custom = true
		 else
			 destuid.custom = false
		 end
		 if css.sourceuidfilter == "custom" and sourceName == css.sourcecustomname then
			 sourceuid.custom = true
		 else
			 sourceuid.custom = false
		 end

		 if css.eventtype[event] and destuid[css.destuidfilter] and desttype[css.desttypefilter] and sourceuid[css.sourceuidfilter] and sourcetype[css.sourcetypefilter] and spellID == tonumber(css.spellid) then
			 if self:Throttle(tostring(spellID)..css.name, 0.1) then return end

			 if css.existingsound then
				 if (css.existinglist ~= nil and css.existinglist ~= ('')) then
					 local soundz = LSM:Fetch('sound', css.existinglist)
					 PlaySoundFile(soundz, gsadb.output_menu)
					 return
				 else
					 GSA.log (L["No sound selected for the Custom alert : |cffC41F4B"] .. css.name .. "|r.")
				 end
			 else
				 PlaySoundFile(css.soundfilepath, gsadb.output_menu)
			 end
		 end
	 end
 end

 function GladiatorlosSA:UNIT_AURA(event,uid)
 	local _,currentZoneType = IsInInstance()

		if gsadb.drinking then
			if (AuraUtil.FindAuraByName("Drinking",uid) or AuraUtil.FindAuraByName("Food",uid) or AuraUtil.FindAuraByName("Refreshment",uid) or AuraUtil.FindAuraByName("Drink",uid)) and currentZoneType == "arena" then
				if self:Throttle(tostring(104270) .. uid, 4) then return end
			self:PlaySound("drinking")
			end
		end
 end


 function GladiatorlosSA:Throttle(key,throttle)
	if (not self.throttled) then
		self.throttled = {}
	end
	if (not self.throttled[key]) then
		self.throttled[key] = GetTime()+throttle
		return false
	elseif (self.throttled[key] < GetTime()) then
		self.throttled[key] = GetTime()+throttle
		return false
	else
		return true
	end
 end

 function GladiatorlosSA:SetExpansion()
	 local _,_,_,interfaceNumber = GetBuildInfo()

	 if not self.spellList then
		if (interfaceNumber >= 20000 and interfaceNumber <= 29999) then
			GSA_EXPANSION = L["EXPAC_TBC"]
			self.spellList = self:GetSpellList_TBC()
		elseif (interfaceNumber >= 30000 and interfaceNumber <= 39999) then
			GSA_EXPANSION = L["EXPAC_WotLK"]
			self.spellList = self:GetSpellList_WLK()
		elseif (interfaceNumber >= 90000 and interfaceNumber <= 99999) then
			GSA_EXPANSION = L["EXPAC_SL"]
			self.spellList = self:GetSpellList_SL()
		elseif (interfaceNumber >= 100000 and interfaceNumber <= 109999) then
			GSA_EXPANSION = L["EXPAC_DF"]
			self.spellList = self:GetSpellList()	-- TODO: Move this to DF options
		elseif (interfaceNumber >= 110000 and interfaceNumber <= 119999) then
			GSA_EXPANSION = L["EXPAC_TWW"]
			self.spellList = self:GetSpellList()
		else
			GSA_EXPANSION = L["EXPAC_UnknownExpac"]
			self.spellList = self:GetSpellList()
		end
	end



 end