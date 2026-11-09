local _, ns = ...
local HandyNotes = LibStub("AceAddon-3.0"):GetAddon("HandyNotes", true)
if not HandyNotes then return end
local L = LibStub("AceLocale-3.0"):GetLocale("HandyNotes_DungeonLocations")
local version, build, date, tocversion = GetBuildInfo() 

icons = { }
icons["Dungeon"] = "Interface\\MINIMAP\\Dungeon"
icons["Raid"] = "Interface\\MINIMAP\\Raid"
icons["Mixed"] = "Interface\\Addons\\HandyNotes_DungeonLocations\\images\\merged.tga"
icons["Locked"] = "Interface\\Addons\\HandyNotes_DungeonLocations\\images\\gray.tga"

local db
local nodes = { }
local minimap = { } 
local alterName = { }
local extraInfo = { }
local legionInstancesDiscovered = { } 

local LOCKOUTS = { }
local function updateLockouts()
 table.wipe(LOCKOUTS)
 for i=1,GetNumSavedInstances() do
  local name, _, _, _, locked, _, _, _, _, difficultyName, numEncounters, encounterProgress = GetSavedInstanceInfo(i)
  if (locked) then
   if (not LOCKOUTS[name]) then
    LOCKOUTS[name] = { }
   end
   LOCKOUTS[name][difficultyName] = encounterProgress .. "/" .. numEncounters
  end
 end
end

local pluginHandler = { }
function pluginHandler:OnEnter(uiMapId, coord)
    local nodeData = nil

	if (minimap[uiMapId] and minimap[uiMapId][coord]) then
	 nodeData = minimap[uiMapId][coord]
	end
	if (nodes[uiMapId] and nodes[uiMapId][coord]) then
	 nodeData = nodes[uiMapId][coord]
	end
	
	if (not nodeData) then return end
	
	local tooltip = self:GetParent() == WorldMapButton and WorldMapTooltip or GameTooltip
	if ( self:GetCenter() > UIParent:GetCenter() ) then 
		tooltip:SetOwner(self, "ANCHOR_LEFT")
	else
		tooltip:SetOwner(self, "ANCHOR_RIGHT")
	end

    if (not nodeData.name) then return end

	local instances = { strsplit("\n", nodeData.name) }
	

	updateLockouts()
	
	for i, v in pairs(instances) do
	 if (db.lockouts and (LOCKOUTS[v] or (alterName[v] and LOCKOUTS[alterName[v]]))) then
 	  if (LOCKOUTS[v]) then
	   for a,b in pairs(LOCKOUTS[v]) do
		tooltip:AddDoubleLine(v, a .. " " .. b, 1, 1, 1, 1, 1, 1)
 	   end
	  end
	  if (alterName[v] and LOCKOUTS[alterName[v]]) then
	   for a,b in pairs(LOCKOUTS[alterName[v]]) do
		tooltip:AddDoubleLine(v, a .. " " .. b, 1, 1, 1, 1, 1, 1)
 	   end
	  end
	 else
	  tooltip:AddLine(v, nil, nil, nil, false)
	 end
	end
	tooltip:Show()
end

function pluginHandler:OnLeave(mapFile, coord)
 if self:GetParent() == WorldMapButton then
  WorldMapTooltip:Hide()
 else
  GameTooltip:Hide()
 end
end

do
	local tablepool = setmetatable({}, {__mode = 'k'})
	
	local function deepCopy(object)
		local lookup_table = {}
		local function _copy(object)
			if type(object) ~= "table" then
				return object
			elseif lookup_table[object] then
				return lookup_table[object]
			end
			local new_table = {}
			lookup_table[object] = new_table
			for index, value in pairs(object) do
				new_table[_copy(index)] = _copy(value)
			end
			return setmetatable(new_table, getmetatable(object))
		end
			return _copy(object)
	end

	local function iter(t, prestate)
		if not t then return end
		local data = t.data

		local state, value = next(data, prestate)

		while value do
			local alpha
			
			local allLocked = true
			local anyLocked = false
			if value.name == nil then value.name = value.id end
			local instances = { strsplit("\n", value.name) }
			for i, v in pairs(instances) do
				if (not LOCKOUTS[v] and not LOCKOUTS[alterName[v]]) then
					allLocked = false
				else
					anyLocked = true
				end
			end
			local icon = icons[value.type]
			if ((anyLocked and db.invertlockout) or (allLocked and not db.invertlockout) and db.lockoutgray) then   
				icon = icons["Locked"]
			end
			if ((anyLocked and db.invertlockout) or (allLocked and not db.invertlockout) and db.uselockoutalpha) then
				alpha = db.lockoutalpha
			else
				alpha = db.zoneAlpha
			end
			
			if t.minimapUpdate or value.showInZone then
			 return state, nil, icon, db.zoneScale, alpha
			end
			state, value = next(data, state)
		end
		wipe(t)
		tablepool[t] = true
	end


	local function iterCont(t, prestate)
		if not t then return end
		if not db.continent then return end
		local zone = t.C[t.Z]
		local data = nodes[zone]
		local state, value
		while zone do
			if data then 
				state, value = next(data, prestate)
				while state do 
					local icon, alpha

					icon = icons[value.type]
					local allLocked = true
					local anyLocked = false
					local instances = { strsplit("\n", value.name) }
					for i, v in pairs(instances) do
						if (not LOCKOUTS[v] and not LOCKOUTS[alterName[v]]) then
							allLocked = false
						else
							anyLocked = true
						end
					end

					if ((anyLocked and db.invertlockout) or (allLocked and not db.invertlockout) and db.lockoutgray) then   
						icon = icons["Locked"]
					end
					if ((anyLocked and db.invertlockout) or (allLocked and not db.invertlockout) and db.uselockoutalpha) then
						alpha = db.lockoutalpha
					else
						alpha = db.continentAlpha
					end
					if not value.hideOnContinent and db.continent and db.show[value.type] then 
						return state, zone, icon, db.continentScale, alpha
					end
					state, value = next(data, state) 
				end
			end
			t.Z = next(t.C, t.Z)
			zone = t.C[t.Z]
			data = nodes[zone]
			prestate = nil
		end
		wipe(t)
		tablepool[t] = true
	end

	function pluginHandler:GetNodes2(uiMapId, isMinimapUpdate)
		local C = deepCopy(HandyNotes:GetContinentZoneList(uiMapId)) 
		if C then
			table.insert(C, uiMapId)
			local tbl = next(tablepool) or {}
			tablepool[tbl] = nil
			tbl.C = C
			tbl.Z = next(C)
			tbl.contId = uiMapId
			return iterCont, tbl, nil
		else 
			if (nodes[uiMapId] == nil) then return iter end 
			local tbl = next(tablepool) or {}
			tablepool[tbl] = nil
			tbl.minimapUpdate = isMinimapUpdate
			if (isMinimapUpdate and minimap[uiMapId]) then
				tbl.data = minimap[uiMapId]
			else
				tbl.data = nodes[uiMapId]
			end
			return iter, tbl, nil
		end
	end
end

local waypoints = {}
local function setWaypoint(mapFile, coord)
	local dungeon = nodes[mapFile][coord]

	local waypoint = nodes[dungeon]
	if waypoint and TomTom:IsValidWaypoint(waypoint) then
		return
	end

	local title = dungeon.name
	local x, y = HandyNotes:getXY(coord)
	waypoints[dungeon] = TomTom:AddWaypoint(mapFile, x, y, {
		title = dungeon.name,
		persistent = nil,
		minimap = true,
		world = true
	})
end

function pluginHandler:OnClick(button, pressed, uiMapId, coord)
 if (not pressed) then return end

 if (button == "RightButton" and db.tomtom and TomTom) then
  setWaypoint(uiMapId, coord)
  return
 end
 if (button == "LeftButton" and db.journal) then
  if (not EncounterJournal_OpenJournal) then
   C_AddOns.LoadAddOn("Blizzard_EncounterJournal")
  end
  local dungeonID
  if (type(nodes[uiMapId][coord].id) == "table") then
   dungeonID = nodes[uiMapId][coord].id[1]
  else
   dungeonID = nodes[uiMapId][coord].id
  end
  
  if (not dungeonID) then return end

  local name, _, _, _, _, _, _, link = EJ_GetInstanceInfo(dungeonID)
  if not link then return end
  local difficulty = string.match(link, 'journal:.-:.-:(.-)|h') 
  if (not dungeonID or not difficulty) then return end
  EncounterJournal_OpenJournal(difficulty, dungeonID)
  _G.EncounterJournal:SetScript("OnShow", FixEncounterJournal_OnShow) 
 end
end

local defaults = {
 profile = {
  zoneScale = 3,
  zoneAlpha = 1,
  continentScale = 3,
  continentAlpha = 1,
  continent = true,
  Zone = false,
  tomtom = true,
  journal = true,
  checkForPOI = false,
  lockouts = true,
  lockoutgray = true,
  uselockoutalpha = false,
  lockoutalpha = 1,
  invertlockout = false,
  hideVanilla = false,
  hideOutland = false,
  hideNorthrend = false,
  hideCata = false,
  hidePandaria = false,
  hideDraenor = false,
  hideBrokenIsles = false,
  hideBfa = false,
  hideSL = false,
  hideDF = false,
  hideTWW = false,
  show = {
   Dungeon = true,
   Raid = true,
   Mixed = true,
  },
 },
}

local Addon = CreateFrame("Frame")
Addon:RegisterEvent("PLAYER_LOGIN")
Addon:SetScript("OnEvent", function(self, event, ...) return self[event](self, ...) end)

local function updateStuff()
 updateLockouts()
 HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations")
end

function Addon:PLAYER_ENTERING_WORLD()
 if (not self.faction) then
  self.faction = UnitFactionGroup("player")
  self:PopulateTable()
  self:PopulateMinimap()
  self:ProcessTable()
 end
 
 updateLockouts()
 self:CheckForPOIs()
 updateStuff()
end

function Addon:PLAYER_LOGIN()
ns.Addon = Addon
 local options = {
 type = "group",
 name = "DungeonLocations",
 desc = "Locations of dungeon and raid entrances.",
 get = function(info) return db[info[#info]] end,
 set = function(info, v) db[info[#info]] = v HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
 args = {
  desc = {
   name = L["These settings control the look and feel of the icon."],
   type = "description",
   order = 0,
  },
  zoneScale = {
   type = "range",
   name = L["Zone Scale"],
   desc = L["The scale of the icons shown on the zone map"],
   min = 0.2, max = 12, step = 0.1,
   order = 10,
  },
  zoneAlpha = {
   type = "range",
   name = L["Zone Alpha"],
   desc = L["The alpha of the icons shown on the zone map"],
   min = 0, max = 1, step = 0.01,
   order = 20,
  },
  continentScale = {
   type = "range",
   name = L["Continent Scale"],
   desc = L["The scale of the icons shown on the continent map"],
   min = 0.2, max = 12, step = 0.1,
   order = 10,
  },
  continentAlpha = {
   type = "range",
   name = L["Continent Alpha"],
   desc = L["The alpha of the icons shown on the continent map"],
   min = 0, max = 1, step = 0.01,
   order = 20,
  },
  continent = {
   type = "toggle",
   name = L["Show on Continent"],
   desc = L["Show icons on continent map"],
   order = 1,
  },
  Zone = {
   type = "toggle",
   name = L["Show on Zone"],
   desc = L["Show icons on zone map"],
   order = 1,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  tomtom = {
   type = "toggle",
   name = L["Enable TomTom integration"],
   desc = L["Allow right click to create waypoints with TomTom"],
   order = 2,
  },
  journal = {
   type = "toggle",
   name = L["Journal Integration"],
   desc = L["Allow left click to open journal to dungeon or raid"],
   order = 2,
  },
  checkForPOI = {
   type = "toggle",
   name = L["Don't show discovered dungeons"],
   desc = L["This will check for legion and bfa dungeons that have already been discovered. THIS IS KNOWN TO CAUSE TAINT, ENABLE AT OWN RISK."],
   order = 2.1,
  },
  showheader = {
   type = "header",
   name = L["Filter Options"],
   order = 24,
  },
  showDungeons = {
   type = "toggle",
   name = L["Show Dungeons"],
   desc = L["Show dungeon locations on the map"],
   order = 24.1,
   get = function() return db.show["Dungeon"] end,
   set = function(info, v) db.show["Dungeon"] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  showRaids = {
   type = "toggle",
   name = L["Show Raids"],
   desc = L["Show raid locations on the map"],
   order = 24.2,
   get = function() return db.show["Raid"] end,
   set = function(info, v) db.show["Raid"] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  showMixed = {
   type = "toggle",
   name = L["Show Mixed"],
   desc = L["Show mixed (dungeons + raids) locations on the map"],
   order = 24.2,
   get = function() return db.show["Mixed"] end,
   set = function(info, v) db.show["Mixed"] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  lockoutheader = {
   type = "header",
   name = L["Lockout Options"],
   order = 25,
  },
  lockouts = {
   type = "toggle",
   name = L["Lockout Tooltip"],
   desc = L["Show lockout information on tooltips"],
   order = 25.1,
  },
  lockoutgray = {
   type = "toggle",
   name = L["Lockout Gray Icon"],
   desc = L["Use gray icon for dungeons and raids that are locked to any extent"],
   order = 25.11,
  },
  uselockoutalpha = {
   type = "toggle",
   name = L["Use Lockout Alpha"],
   desc = L["Use a different alpha for dungeons and raids that are locked to any extent"],
   order = 25.2,
  },
  lockoutalpha = {
   type = "range",
   name = L["Lockout Alpha"],
   desc = L["The alpha of dungeons and raids that are locked to any extent"],
   min = 0, max = 1, step = 0.01,
   order = 25.3,
  },
  invertlockout = {
   type = "toggle",
   name = L["Invert Lockout"],
   desc = L["Turn mixed icons grey when ANY dungeon or raid listed is locked"],
   order = 25.4,
  },
  hideheader = {
   type = "header",
   name = L["Hide Instances"],
   order = 26,
  },
  hideVanilla = {
   type = "toggle",
   name = L["Hide Vanilla"],
   desc = L["Hide all Vanilla nodes from the map"],
   order = 26.1,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideOutland = {
   type = "toggle",
   name = L["Hide Outland"],
   desc = L["Hide all Outland nodes from the map"],
   order = 26.2,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideNorthrend = {
   type = "toggle",
   name = L["Hide Northrend"],
   desc = L["Hide all Northrend nodes from the map"],
   order = 26.3,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideCata = {
   type = "toggle",
   name = L["Hide Cataclysm"],
   desc = L["Hide all Cataclysm nodes from the map"],
   order = 26.4,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hidePandaria = {
   type = "toggle",
   name = L["Hide Pandaria"],
   desc = L["Hide all Pandaria nodes from the map"],
   order = 26.5,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideDraenor = {
   type = "toggle",
   name = L["Hide Draenor"],
   desc = L["Hide all Draenor nodes from the map"],
   order = 26.6,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideBrokenIsles = {
   type = "toggle",
   name = L["Hide Broken Isles"],
   desc = L["Hide all Broken Isle nodes from the map"],
   order = 26.7,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideBfA = {
   type = "toggle",
   name = L["Hide Battle for Azeroth"],
   desc = L["Hide all BfA nodes from the map"],
   order = 26.7,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideSL = {
   type = "toggle",
   name = L["Hide Shadowlands"],
   desc = L["Hide all Shadowlands nodes from the map"],
   order = 26.8,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
  hideDF = {
   type = "toggle",
   name = L["Hide Dragonflight"],
   desc = L["Hide all Dragonflight nodes from the map"],
   order = 26.9,
   set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
  },
   hideTWW = {
    type = "toggle",
    name = L["Hide Khaz Algar"],
    desc = L["Hide all Khaz Algar nodes from the map"],
    order = 27.0,
    set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
   },
   hideMN = {
    type = "toggle",
    name = L["Hide Quel'Thalas"],
    desc = L["Hide all Quel'Thalas nodes from the map"],
    order = 27.1,
    set = function(info, v) db[info[#info]] = v self:FullUpdate() HandyNotes:SendMessage("HandyNotes_NotifyUpdate", "DungeonLocations") end,
   },
 },
}


 HandyNotes:RegisterPluginDB("DungeonLocations", pluginHandler, options)
 self.db = LibStub("AceDB-3.0"):New("HandyNotes_DungeonLocationsDB", defaults, true)
 db = self.db.profile
 
 Addon:RegisterEvent("PLAYER_ENTERING_WORLD") 
end

function Addon:PopulateMinimap() 
 local temp = { }
 for k,v in pairs(nodes) do
  if (minimap[k]) then
   for a,b in pairs(minimap[k]) do 
	temp[a] = true
   end
   for c,d in pairs(v) do 
    if (not temp[c] and not d.hideOnMinimap) then
	 minimap[k][c] = d
	end
   end
  end
 end
end

function Addon:PopulateTable()
table.wipe(nodes)
table.wipe(minimap)

    

if (not self.db.profile.hideVanilla) then

nodes[12] = { 
   [58324232] = { id = 226, type = "Dungeon" }, 
   [43913301] = { id = 227, type = "Dungeon" }, 
   [52215315] = { id = 240, type = "Dungeon" }, 
   [38395594] = { id = 232, type = "Dungeon" }, 
   [44006850] = { id = 230, type = "Dungeon" }, 
   [45929663] = { id = 74, type = "Raid" }, 
   [54243397] = { id = 78, type = "Raid" }, 
   [56526946] = { id = 760, type = "Raid" }, 
   [42068358] = { id = 743, type = "Raid" },
   [40678358] = { id = 744, type = "Raid" }, 
   [53146914] = { id = 233, type = "Dungeon" }, 
   [42726722] = { id = 230, lfgid = 36, type = "Dungeon" }, 
   [54187774] = { id = 241, type = "Dungeon" }, 
   [50916837] = { id = 234, type = "Dungeon" }, 
   [52519670] = { id = 68, type = "Dungeon" }, 
   [49699341] = { id = 69, type = "Dungeon" }, 
   [51579122] = { id = 70, type = "Dungeon" }, 
   [51102882] = { id = 67, type = "Dungeon" }, 
   [59228331] = { id = { 187, 750, 279, 255, 251, 184, 185, 186 }, type = "Mixed" }
}

nodes[13] = { 
   [55223303] = { id = 1292, type = "Dungeon" }, 
   [56740242] = { id = 249, type = "Dungeon" }, 
   [58882853] = { id = 77, type = "Dungeon" }, 
   [32616515] = { id = 65, type = "Dungeon" }, 
   [48458754] = { id = 76, type = "Dungeon" }, 
   [41724548] = { id = 64, type = "Dungeon" }, 
   [51704002] = { id = 246, type = "Dungeon" }, 
   [53643238] = { id = 236, lfgid = 40, type = "Dungeon" }, 
   [53815924] = { id = 71, type = "Dungeon" }, 
   [43547624] = { id = 238, type = "Dungeon" }, 
   [55160370] = { id = 752, type = "Raid" }, 
   [55696223] = { id = 72, type = "Raid"  }, 
   [36695446] = { id = 75, type = "Raid"  }, 
   [54708221] = { id = 237, type = "Dungeon" }, 
   [41868451] = { id = 63, type = "Dungeon"  }, 
   [44086328] = { id = 231, type = "Dungeon" }, 
   [48367175] = { id = { 73, 741, 742, 66, 228, 229, 559 }, type = "Mixed"   }, 
   [50338464] = { id = { 745, 860 }, type = "Mixed" }, 
   [47173426] = { id = { 311, 316 }, type = "Mixed" }, 
   [53166646] = { id = { 1197, 239 }, type = "Mixed" }, 

   [58260280] = { id = 1300, type = "Dungeon" }, 
   [53132565] = { id = 1299, type = "Dungeon" }, 
   [57591336] = { id = 1304, type = "Dungeon" }, 
   [63622304] = { id = 1315, type = "Dungeon" }, 
   [66390419] = { id = 1313, type = "Dungeon" }, 
   [67291205] = { id = 1316, type = "Dungeon" }, 
   [72881155] = { id = 1309, type = "Dungeon" }, 
   [61503275] = { id = 1311, type = "Dungeon" }, 
   [56560795] = { id = 1308, type = "Raid" }, 
   [64941164] = { id = 1307, type = "Raid" }, 
   [74890897] = { id = 1314, type = "Raid" }, 
   [76371281] = { id = 1305, type = "Raid" }, 
   [71302560] = { id = { 1320, 1322 }, type = "Mixed" }, 
}

if self.db.profile.Zone then

nodes[327] = { 
 [59001430] = {
  id = 743,
  type = "Raid",
  hideOnContinent = true,
  showInZone = true,
 }, 
 [46800750] = { id = 744,
  type = "Raid",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[63] = { 
 [14001310] = {
  id = 227,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[15] = { 
 [41801130] = { 
  id = 1197,
  type = "Dungeon",
  hideOnMinimap = true,
  showInZone = true,
  hideOnContinent = true,
 }, 
 [58463690] = { 
  id = 239,
  name = "Uldaman back entrance",
  type = "Dungeon",
  hideOnMinimap = true,
  showInZone = true,
  hideOnContinent = true,
 }, 
}
minimap[15] = { 
 [60683744] = {
  id = 239,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[10] = { 
[42106660] = {
 id = 240,
 type = "Dungeon",
 hideOnContinent = true,
 showInZone = true,
 }, 
}
nodes[36] = { 
 [20303260] = {
  id = { 66, 228, 229, 559, 741, 742 },
  type = "Mixed", 
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [23202630] = {
  id = 73,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[42] = { 
 [46907470] = {
  id = 745,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [46707020] = {
  id = 860,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[66] = { 
 [29106250] = {
  id = 232,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[27] = { 
 [29903560] = {
  id = 231,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[70] = { 
 [52117581] = {
  id = 760,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[23] = { 
 [27201160] = {
  id = 236,
  lfgid = 40,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [43401940] = {
  id = 236,
  lfgid = 274,
  type = "Dungeon", 
  hideOnContinent = true, 
  showInZone = true,
 }
}
nodes[69] = { 
 [65503530] = {
  id = 230,
  lfgid = 34,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [60403070] = {
  id = 230,
  lfgid = 36,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [62502490] = {
  id = 230,
  lfgid = 38,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
 [77053693] = {
  id = 230,
  lfgid = 34,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}

nodes[85] = { 
 [51685848] = {
  id = 226,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[32] = { 
 [41708580] = {
  id = { 66, 228, 229, 559, 741, 742 },
  type = "Mixed",
  hideOnContinent = true, 
  showInZone = true,
 },
 [43508120] = {
  id = 73,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

nodes[81] = { 
 [36509380] = {
  id = 743,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [24108698] =  {
  id = 744,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[21] = { 
 [44806780] = {
  id = 64,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[199] = { 
 [40909450] = {
  id = 234,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[84] = { 
 [50406640] = {
  id = 238,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[50] = { 
 [72203290] = {
  id = 76,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[224] = { 
 [63402180] = {
  id = 76,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[51] = { 
 [69505250] = {
  id = 237,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[71] = { 
 [65604870] = {
  id = { 279, 255, 251, 750, 184, 185, 186, 187 },
  type = "Mixed",
  hideOnContinent = true,
  showInZone = true,
 },
 
 [39202130] = {
  id = 241,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[18] = { 
 [85303220] = {
  id = 311,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [84903060] = {
  id = 316,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[64] = { 
 [47402360] = {
  id = 233,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[22] = { 
 [69007290] = { 
  id = 246,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[52] = { 
 [43107390] = {
  id = 63,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

 minimap[69] = { 
  [65503530] = {
   id = 230,
   lfgid = 34,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  }, 
  [62502490] = {
   id = 230,
   lfgid = 38,
   type = "Dungeon",
   hideOnContinent = true, showInZone = true,
  }, 
  [60303130] = {
   id = 230,
   lfgid = 36,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  }, 
  [60303010] = {
   id = 230,
   lfgid = 36,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  }, 
 }

nodes[33] = { 
 [71305340] = {
  id = 66,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [38701880] = {
  id = 228,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [80504080] = {
  id = 229,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
 }, 
 [79003350] = {
  id = 559,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [54208330] = {
  id = 741,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [64207110] = {
  id = 742,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[75] = { 
 [57608260] = {
  id = 279,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [36008400] = {
  id = 255,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [26703540] = {
  id = 251,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [35601540] = {
  id = 750,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [57302920] = {
  id = 184,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [22406430] = {
  id = 185,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [67202930] = {
  id = 186,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [61702640] = {
  id = 187,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}


nodes[55] = { 
 [25505090] = {
  id = 63,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[67] = { 
 [78605600] = {
  id = 232,
  lfgid = 272,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[68] = { 
 [52102390] = {
  id = 232,
  lfgid = 26,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 

 [44307680] = {
  id = 232,
  lfgid = 273,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 },  
}
nodes[469] = { 
 [31703450] = {
  id = 231,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[30] = { 
 [30167457] = {
  id = 231,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [44631377] = {
  id = 231,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[19] = { 
 [68802420] = {
  id = 316,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [78905920] = {
  id = 311,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[11] = {
 [55106640] = {
  id = 240,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

end

end

if (not self.db.profile.hideOutland) then

nodes[101] = { 
   [44487857] = { id = 247, type = "Dungeon" }, 
   [46027626] = { id = 250, type = "Dungeon" }, 
   [47577861] = { id = 252, type = "Dungeon" }, 
   [46028099] = { id = 253, type = "Dungeon" }, 
   [65842044] = { id = 257, type = "Dungeon" }, 
   [65542528] = { id = 258, type = "Dungeon" }, 
   [66722143] = { id = 254, type = "Dungeon" }, 
   [66452335] = { id = 749, type = "Raid" }, 
   [72298069] = { id = 751, type = "Raid" }, 
   [45131901] = { id = 746, type = "Raid" }, 
   [56695240] = { id = { 747, 248, 256, 259 }, type = "Mixed" }, 
   [34624490] = { id = { 748, 260, 261, 262 }, type = "Mixed" }, 
}

if self.db.profile.Zone then
nodes[105] = { 
 [69302370] = {
  id = 746,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[95] = { 
 [85206430] = {
  id = 77,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[100] = { 
 [47205220] = {
  id = { 248, 256, 259, 747 },
  type = "Mixed",
  hideOnMinimap = true,
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[109] = { 
 [71705500] = {
  id = 257,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [70606980] = {
  id = 258,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [74405770] = {
  id = 254,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [73806380] = {
  id = 749,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[108] = { 
 [34306560] = {
  id = 247,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [39705770] = {
  id = 250,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [44906560] = {
  id = 252,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [39607360] = {
  id = 253,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[104] = { 
 [71004660] = {
  id = 751,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[122] = { 
 [61303090] = {
  id = 249,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [44304570] = {
  id = 752,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[102] = { 
 [50204100] = {
  id = { 260, 261, 262, 748 },
  type = "Mixed",
  hideOnMinimap = true,
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
minimap[100] = { 
 [47605360] = {
  id = 248,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [46005180] = {
  id = 256,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [48405180] = {
  id = 259,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [46405290] = {
  id = 747,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
minimap[102] = { 
 [48903570] = {
  id = 260,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [50303330] = {
  id = 261,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [54203450] = {
  id = 262,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [51903280] = {
  id = 748,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
end
end

if (not self.db.profile.hideNorthrend) then

nodes[113] = { 
   [77707945] = { id = 285, type = "Dungeon" }, 
   [77557824] = { id = 286, type = "Dungeon" }, 
   [59091507] = { id = 275, type = "Dungeon" }, 
   [56911729] = { id = 277, type = "Dungeon" }, 
   [62405001] = { id = 273, type = "Dungeon" }, 
   [75113259] = { id = 274, type = "Dungeon" }, 
   [76533471] = { id = 274, type = "Dungeon" }, 
   [49134292] = { id = 283, type = "Dungeon" }, 
   [58415888] = { id = 754, type = "Raid" }, 
   [40794199] = { id = 758, type = "Raid" }, 
   [57721389] = { id = 759, type = "Raid" }, 
   [36624457] = { id = 753, type = "Raid" }, 
   [40595892] = { mnID = 115, id = { 271, 272 }, type = "Mixed" }, 
   [41154408] = { mnID = 118, id = { 276, 278, 280 }, type = "Mixed" }, 
   [47652029] = { mnID = 118, id = { 757, 284 }, type = "Mixed" }, 
   [14725757] = { mnID = 114, id = { 756, 282, 281 }, type = "Mixed" }, 
   [50346038] = { mnID = 115, id = { 755, 761 }, type = "Mixed" }, 
}

if self.db.profile.Zone then
nodes[114] = { 
 [27602660] = {
  id = { 282, 756, 281 },
  type = "Mixed",
  hideOnContinent = true, 
  showInZone = true,
 },
}
nodes[125] = {
 [66726812] = {
  id = 283,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[127] = {
 [28203640] = {
  id = 283,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[115] = { 
 [28505170] = {
  id = 271,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [26005090] = {
  id = 272,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [87305100] = {
  id = 754,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [61305260] = {
  id = 761,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [60005690] = {
  id = 755,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[117] = { 
 [58005000] = {
  id = 285,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [57204660] = {
  id = 286,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[118] = { 
 [54409070] = {
  id = { 276, 278, 280 },
  type = "Dungeon",
  hideOnMinimap = true,
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [74202040] = {
  id = 284,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [75202180] = {
  id = 757,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [53808720] = {
  id = 758,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[123] = { 
 [50001160] = {
  id = 753,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[120] = { 
 [45302140] = {
  id = 275,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [39602690] = {
  id = 277,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [41601770] = {
  id = 759,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[121] = { 
 [28508700] = {
  id = 273,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
}, 
[76202110] = {
 id = 274,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
 }, 
 [81302900] = {
  id = 274,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

minimap[118] = { 
 [54908980] = {
  id = 280,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [55409080] = {
  id = 276,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [54809180] = {
  id = 278,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

end
end

if (not self.db.profile.hideCata) then

if self.db.profile.Zone then

nodes[948] = { 
 [51102835] = {
  id = 67,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

nodes[207] = { 
 [47405210] = {
  id = 67,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[198] = { 
 [47307810] = {
  id = 78,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[244] = { 
 [46104790] = {
  id = 75,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[241] = { 
 [19105390] = {
  id = 71,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [34007800] = {
  id = 72,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[249] = { 
 [76808450] = {
  id = 68,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [60506430] = {
  id = 69,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [69105290] = {
  id = 70,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [38308060] = {
  id = 74,
  type = "Raid",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[1527] = { 
 [76808450] = {
  id = 68,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [60506430] = {
  id = 69,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [69105290] = {
  id = 70,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
[38308060] = {
  id = 74,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[203] = { 
 [48204040] =  {
  id = 65,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[204] = { 
 [69302550] = {
  id = 65,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

end
end

if (not self.db.profile.hidePandaria) then

nodes[424] = { 
   [72275515] = { id = 313, type = "Dungeon" }, 
   [48117132] = { id = 302, type = "Dungeon" }, 
   [40002920] = { id = 312, type = "Dungeon" }, 
   [23575057] = { id = 324, type = "Dungeon" }, 
   [42975779] = { id = 303, type = "Dungeon" }, 
   [53745257] = { id = 321, type = "Dungeon" }, 
   [49152606] = { id = 317, type = "Raid" }, 
   [52355265] = { id = 369, type = "Raid" }, 
   [30076296] = { id = 330, type = "Raid" }, 
   [23100860] = { id = 362, type = "Raid" }, 
   [56685529] = { id = 320, type = "Raid" }, 
   [47015340] = { id = 1180, type = "Raid" } 
}

if self.db.profile.Zone then

nodes[422] = { 
 [38803500] = {
  id = 330,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[504] = { 
 [63603230] = {
  id = 362,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[379] = { 
 [59503920] = {
  id = 317,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [36704740] = {
  id = 312,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[433] = { 
 [48306130] = {
  id = 320,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[371] = { 
 [56205790] = {
  id = 313,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
nodes[388] = { 
 [34708150] = {
  id = 324,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[390] = { 
 [15907410] = {
  id = 303,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [80803270] = {
  id = 321,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [74104200] = {
  id = 369,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[1530] = { 
 [15907410] = {
  id = 303,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
 [80803270] = {
  id = 321,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 
}
nodes[376] = { 
 [36106920] = {
  id = 302,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

end
end

if (not self.db.profile.hideDraenor) then

nodes[572] = { 
   [34102566] = { id = 385, type = "Dungeon" }, 
   [51322183] = { id = 536, type = "Dungeon" }, 
   [52932678] = { id = 556, type = "Dungeon" }, 
   [47961477] = { id = 558, type = "Dungeon" }, 
   [53196866] = { id = 537, type = "Dungeon" }, 
   [42607342] = { id = 476, type = "Dungeon" }, 
   [40256374] = { id = 547, type = "Dungeon" }, 
   [56854685] = { id = 669, type = "Raid" }, 
   [49992014] = { id = 457, type = "Raid" }, 
   [21125032] = { id = 477, type = "Raid" }, 
}

if self.db.profile.Zone then

nodes[525] = { 
 [49902470] = {
  id = 385,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[543] = { 
 [51502730] = {
  id = 457,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [55103160] = {
  id = 536,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [59604560] = {
  id = 556,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
 [45401350] = {
  id = 558,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[550] = { 
 [32903840] = {
  id = 477,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[539] = { 
 [31904260] = {
  id = 537,
  type = "Dungeon",
  hideOnContinent = true,
   showInZone = true,
 }, 
}
nodes[542] = { 
 [35603360] = {
  id = 476,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[535] = { 
 [46307390] = {
  id = 547,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
nodes[534] = { 
 [45605360] = {
  id = 669,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

end
end

if (not self.db.profile.hideBrokenIsles) then 

nodes[619] = { 
   [47076690] = { id = 777, type = "Dungeon" }, 
   [38805780] = { id = 716, type = "Dungeon" }, 
   [34207210] = { id = 707, type = "Dungeon" }, 
   [89551352] = { id = 945, type = "Dungeon" }, 
   [29403300] = { id = 740, type = "Dungeon" }, 
   [59003060] = { id = 727, type = "Dungeon" }, 
   [47302810] = { id = 767, type = "Dungeon" }, 
   [49104970] = { id = 800, type = "Dungeon" }, 
   [46004883] = { id = 726, type = "Dungeon" }, 
   [56416109] = { id = 900, type = "Dungeon" }, 
   [65573821] = { id = 721, type = "Dungeon" }, 
   [35792725] = { id = 762, type = "Dungeon" }, 
   [86262011] = { id = 946, type = "Raid" }, 
   [46864732] = { id = 786, type = "Raid" }, 
   [56506240] = { id = 875, type = "Raid" }, 
   [64553903] = { id = 861, type = "Raid" }, 
   [34982901] = { id = 768, type = "Raid" }, 
}

nodes[905] = { 
   [32896084] = { id = 946, type = "Raid" }, 
   [52513071] = { id = 945, type = "Dungeon" }, 
}


if self.db.profile.Zone then 

nodes[627] = { 
 [66406850] = {
  id = 777,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}

if (not legionInstancesDiscovered[946]) then
nodes[885] = { 
 [54786241] = {
  id = 946,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
else
 minimap[885] = {
  [54786241] = {
   id = 946,
   type = "Raid",
   hideOnContinent = true,
    showInZone = true,
  }, 
 }
end
if (not legionInstancesDiscovered[945]) then
nodes[882] = { 
 [22205584] = {
  id = 945,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }, 
}
else
minimap[882] = {
 [22205584] = {
  id = 945,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }, 
}
end
if (not legionInstancesDiscovered[716]) then
 nodes[630] = { } 
 nodes[630][61204110] = {
  id = 716,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }
else
 minimap[630] = { }
 minimap[630][61204110] = {
  id = 716,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[707]) then
 if (not nodes[630]) then 
  nodes[630] = { }
 end
 nodes[630][48308030] = {
  id = 707,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 if (not minimap[630]) then
  minimap[630] = { }
 end
 minimap[630][48308030] = {
  id = 707,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end

 nodes[646] = { }
 nodes[646][64602070] = {
  id = 875,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }
 minimap[619] = {
  [64602070] = {
   id = 875,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
  },
 }

if (not legionInstancesDiscovered[900]) then
 if (not nodes[646]) then 
  nodes[646] = { }
 end
 nodes[646][64701660] = {
  id = 900,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 if (not minimap[646]) then
  minimap[646] = { }
 end
 minimap[646][64701660] = {
  id = 900,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[767]) then
 nodes[650] = { 
  [49606860] = {
   id = 767,
   type = "Dungeon",
   hideOnContinent = true,
   showInZone = true,
  },
 }
else
 minimap[650] = {
  [49606860] = {
   id = 767,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
end
if (not legionInstancesDiscovered[861]) then
 nodes[634] = { } 
 nodes[634][71107280] = {
  id = 861,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 minimap[634] = {
  [71107280] = {
   id = 861,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
end
if (not legionInstancesDiscovered[721]) then
 if (not nodes[634]) then
  nodes[634] = { }
 end
 nodes[634][72707050] = {
  id = 721,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 if (not minimap[634]) then
  minimap[634] = { }
 end
 minimap[634][72707050] = {
  id = 721,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[727]) then
 if (not nodes[634]) then
  nodes[634] = { }
 end
 nodes[634][52504530] = {
  id = 727,
  type = "Dungeon",
  hideOnContinent = true,
  showInZone = true,
 }
else
 if (not minimap[634]) then
  minimap[634] = { }
 end
 minimap[634][52504530] = {
  id = 727,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[726]) then
 nodes[680] = { 
  [41106170] = {
   id = 726,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
else
 minimap[680] = {
  [41106170] = {
   id = 726,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
end
if (not legionInstancesDiscovered[800]) then
 if (not nodes[680]) then
  nodes[680] = { }
 end
 nodes[680][50806550] = {
  id = 800,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 if (not minimap[680]) then
  minimap[680] = { }
 end
 minimap[680][50806550] = {
  id = 800,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[786]) then
 if (not nodes[680]) then
  nodes[680] = { }
 end
 nodes[680][44105980] = {
  id = 786,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }
else
 if (not minimap[680]) then
  minimap[680] = { }
 end
 minimap[680][44105980] = {
  id = 786,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }
end
if (not legionInstancesDiscovered[740]) then
 nodes[641] = { 
  [37205020] = {
   id = 740,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
else
 minimap[641] = {
  [37205020] = {
   id = 740,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  },
 }
end
if (not legionInstancesDiscovered[762]) then
 if (not nodes[641]) then
  nodes[641] = { }
 end
 nodes[641][59143135] = {
  id = 762,
  type = "Dungeon",
  hideOnContinent = true,
   showInZone = true,
 }
else
 if (not minimap[641]) then
  minimap[641] = { }
 end
 minimap[641][59143135] = {
  id = 762,
  type = "Dungeon",
  hideOnContinent = true, 
  showInZone = true,
 }

end
if (not legionInstancesDiscovered[768]) then
 if (not nodes[641]) then
  nodes[641] = { }
 end
 nodes[641][56673746] = {
  id = 768,
  type = "Raid",
  hideOnContinent = true,
   showInZone = true,
 }
else
if (not minimap[641]) then
  minimap[641] = { }
 end
 minimap[641][56673746] = {
  id = 768,
  type = "Raid",
  hideOnContinent = true, 
  showInZone = true,
 }

end
end
end

if (not self.db.profile.hideBfA) then
nodes[862] = { } 
nodes[863] = { } 
nodes[864] = { } 
nodes[895] = { } 
nodes[896] = { } 
nodes[942] = { } 
nodes[1165] = { } 
nodes[1169] = { } 
nodes[875] = { } 
nodes[876] = { } 
nodes[1355] = {} 


nodes[875] = { 
   [45457850] = { name = "ALLIANCE", id = 1012, type = "Dungeon" }, 
   [57757046] = { name = "HORDE", id = 1012, type = "Dungeon" }, 
   [56005350] = { id = 1176, type = "Raid" }, 
   [48865880] = { id = 968, type = "Dungeon" }, 
   [45205880] = { id = 1041, type = "Dungeon" }, 
   [58243603] = { id = 1022, type = "Dungeon" }, 
   [40781425] = { id = 1030, type = "Dungeon" }, 
   [59413469] = { id = 1031, type = "Raid" }, 
   [86731430] = {  id = 1179, type = "Raid" }, 
}

nodes[876] = { 
   [70406468] = { id = 1023, type = "Dungeon" }, 
   [61865000] = { id = 1023, type = "Dungeon" }, 
   [61645308] = { id = 1176, type = "Raid" }, 
   [19872697] = { id = 1178, type = "Dungeon" }, 
   [67018056] = { id = 1001, type = "Dungeon" }, 
   [31675333] = { id = 1021, type = "Dungeon" }, 
   [66051501] = { id = 1036, type = "Dungeon" }, 
   [77566206] = { id = 1002, type = "Dungeon" }, 
   [68262354] = { id = 1177, type = "Raid" }, 
   [86261171] = { id = 1179, type = "Raid" }, 
}

if self.db.profile.Zone then

nodes[875][86261305] = { 
	id = 1179,
	type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1355][50431199] = { 
	id = 1179,
	type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[862][43323947] = {
 id = 968,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
}

if (self.faction == "Alliance") then
nodes[862][39227137] = {
 id = 1012,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 
end

if (self.faction == "Horde") then
nodes[862][55995989] = {
 id = 1012,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 
end

nodes[862][37463948] = {
 id = 1041,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
}

nodes[862][54242984] = {
   id = 1176,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[863][51386483] = {
 id = 1022,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[863][53886268] = {
 id = 1031,
 type = "Raid",
 hideOnContinent = true, 
 showInZone = true,
} 

if (self.faction == "Horde") then
nodes[1165][38920289] = {
   id = 1176,
   type = "Raid",
   hideOnContinent = true,
   showInZone = true,
} 
end

nodes[864][51932484] = {
 id = 1030,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[895][84457887] = {
 id = 1001,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[1165][44049256] = {
 id = 1012,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[1169][39576833] = {
 id = 1002,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[896][33681233] = {
 id = 1021,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 


nodes[942][78932647] = {
 id = 1036,
 type = "Dungeon",
 hideOnContinent = true, 
 showInZone = true,
} 

nodes[942][83934677] = {
 id = 1177,
 type = "Raid",
 hideOnContinent = true, 
 showInZone = true,
} 
	if (self.faction == "Alliance") then
		nodes[895][74752350] = {
		 id = 1023, 
		 type = "Dungeon",
       hideOnContinent = true, 
       showInZone = true,
		} 
	end
	if (self.faction == "Horde") then
		nodes[895][88305105] = {
		 id = 1023,
		 type = "Dungeon",
       hideOnContinent = true, 
       showInZone = true,
		} 
		nodes[875][56005350] = {
		 id = 1176,
		 type = "Raid",
       hideOnContinent = true, 
       showInZone = true,
		} 
   end

end

nodes[1161] = { } 
nodes[1161][71961540] = {
		 id = 1023, 
		 type = "Dungeon",
       showInZone = true,
		} 
end

if (not self.db.profile.hideSL) then
nodes[1533] = { } 
nodes[1536] = { } 
nodes[1565] = { } 
nodes[1525] = { } 
nodes[1533] = { } 
nodes[1565] = { } 
nodes[1543] = { } 
nodes[1550] = { } 

nodes[1550]= { 
   [69025977] = { id = 1182, type = "Dungeon" }, 
   [74085251] = { id = 1186, type = "Dungeon" }, 
   [64912620] = { id = 1183, type = "Dungeon" }, 
   [63372312] = { id = 1187, type = "Dungeon" }, 
   [44698228] = { id = 1184, type = "Dungeon" }, 
   [54378591] = { id = 1188, type = "Dungeon" }, 
   [31335274] = { id = 1185, type = "Dungeon" }, 
   [24984833] = { id = 1189, type = "Dungeon" }, 
   [31957638] = { id = 1194, type = "Dungeon" }, 
   [89067983] = { id = 1195, type = "Raid" }, 
   [27081359] = { id = 1193, type = "Raid" }, 
   [23795072] = { id = 1190, type = "Raid" }, 
}

if self.db.profile.Zone then
 
nodes[1533][40145521] = {
   id = 1182,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 
   
nodes[1533][58472870] = {
   id = 1186,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
  } 
   
nodes[1536][59306484] = {
   id = 1183,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1536][53215314] = {
   id = 1187,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1565][35715421] = {
   id = 1184,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1565][68606598] = {
   id = 1188,
   type = "Dungeon",
   hideOnContinent = true,
   showInZone = true,
} 

nodes[1525][77964852] = {
   id = 1185,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
 } 

nodes[1525][51093007] = {
   id = 1189,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1565][00003200] = {
   id = 1194,
   type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1533][99999999] = {
   id = 1195,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1525][45764149] = {
   id = 1190,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1543][68688540] = {
   id = 1193,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 
   end
end

if (not self.db.profile.hideDF) then

nodes[2022] = { } 
nodes[2023] = { } 
nodes[2024] = { } 
nodes[2025] = { } 
nodes[2026] = { } 
nodes[2133] = { } 
nodes[1978] = { } 
nodes[2200] = { } 

nodes[1978] = { 
   [52884168] = { id = 1202, type = "Dungeon" }, 
   [42163601] = { id = 1199, type = "Dungeon" }, 
   [43635285] = { id = 1198, type = "Dungeon" }, 
   [35407585] = { id = 1196, type = "Dungeon" }, 
   [47408261] = { id = 1203, type = "Dungeon" }, 
   [63114151] = { id = 1201, type = "Dungeon" }, 
   [63614887] = { id = 1204, type = "Dungeon" }, 
   [64415841] = { id = 1209, type = "Dungeon" }, 
   [69074677] = { id = 1200, type = "Raid" }, 
   [86737309] = { id = 1208, type = "Raid" }, 
}

if self.db.profile.Zone then

nodes[2022][60007577] = {
	id = 1202,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2022][25735629] = {
   id = 1199,
   type = "Dungeon",
   hideOnContinent = true,
   showInZone = true,
} 

nodes[2023][60853900] = {
	id = 1198,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2024][11574878] = {
	id = 1196,
	type = "Dungeon",
   hideOnContinent = true,
   showInZone = true,
} 

nodes[2024][38896476] = {
	id = 1203,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2025][58284235] = {
	id = 1201,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2025][59246064] = {
	id = 1204,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2025][61118443] = {
	id = 1209,
	type = "Dungeon",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2025][73145560] = {
	id = 1200,
	type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2133][48461004] = {
	id = 1208,
	type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1978][87047386] = {
	id = 1208,
	type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[2200][27243078] = {
   id = 1207,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

nodes[1978][31015550] = {
   id = 1207,
   type = "Raid",
   hideOnContinent = true, 
   showInZone = true,
} 

   end

end

if (not self.db.profile.hideTWW) then

nodes[2339] = { } 
nodes[2248] = { } 
nodes[2274] = { } 
nodes[2255] = { } 
nodes[2256] = { } 
nodes[2215] = { } 
nodes[2213] = { } 
nodes[2216] = { } 
nodes[2214] = { } 
nodes[2346] = { } 
nodes[2371] = { } 
nodes[2472] = { } 

   nodes[2274] = {
      [56904935] = { id = 1210, type = "Dungeon" }, 
      [35095289] = { id = 1267, type = "Dungeon" }, 
      [40465803] = { id = 1270, type = "Dungeon" }, 
      [52514448] = { id = 1269, type = "Dungeon" }, 
      [52655545] = { id = 1298, type = "Dungeon" }, 
      [70301908] = { id = 1268, type = "Dungeon" }, 
      [84362059] = { id = 1272, type = "Dungeon" }, 
      [43337984] = { id = 1274, type = "Dungeon" }, 
      [44338372] = { id = 1271, type = "Dungeon" }, 
      [42188673] = { id = 1273, type = "Raid" },  
      [82357267] = { id = 1296, type = "Raid" },  
      [14632798] = { id = 1303, type = "Dungeon" },  
      [20372798] = { id = 1194, type = "Dungeon" },  
      [17361571] = { id = 1302, type = "Raid" },  
   }

if self.db.profile.Zone then

   nodes[2216] = {
      [52164580] = { 
      id = 1271, type = "Dungeon", 
      showInZone = true, 
      hideOnContinent = true, 
   }, 
   [35047242] = { 
      id = 1273, 
      type = "Raid", 
      showInZone = true, 
      hideOnContinent = true, 
   } 
   }

   nodes[2214] = {
      [42700856] = { 
      id = 1269, type = "Dungeon", 
      showInZone = true, 
      hideOnContinent = true, 
   }, 
   [55452162] = { 
      id = 1210, 
      type = "Dungeon", 
      showInZone = true,
      hideOnContinent = true,
   }, 
   [42083948] = { 
      id = 1298, 
      type = "Dungeon", 
      showInZone = true, 
      hideOnContinent = true,
   }, 
   }

   nodes[2215] = { 
      [41324933] = { 
         id = 1267, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [54906313] = { 
         id = 1270, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
   }

   nodes[2248] = {
      [45234108] = { 
         id = 1268, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [76584378] = { 
         id = 1272, type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
   }

   nodes[2255] = {
      [46746917] = { 
         id = 1274, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [49538100] = { 
         id = 1271, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [43559029] = { 
         id = 1273, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true
       } 
   }

   nodes[2256] = {
      [46746917] = { 
         id = 1274, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [49538100] = { 
         id = 1271, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true 
      }, 
      [43559029] = { 
         id = 1273, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
         showOnMinimap = false 
      } 
   }

   nodes[2213] = { 
      [52164580] = { id = 1271, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true
   }, 
      [35047242] = { id = 1273, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true
    } 
   }

   nodes[2346] = {
      [42045031] = { 
         id = 1296, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true,
       }, 
   }

   nodes[2472] = {
      [43840407] = { 
         id = 1303, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true,
       }, 
      [36481206] = { 
         id = 1194, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true,
      }, 
   }

   nodes[2371] = {
      [65246841] = { 
         id = 1303, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true,
      }, 
      [63587021] = { 
         id = 1194, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true,
      }, 
      [41662151] = { 
         id = 1302, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true,
      } 
   }

end

end


if (not self.db.profile.hideMN) then
nodes[2537] = { } 
nodes[2395] = { } 
nodes[2437] = { } 
nodes[2424] = { } 
nodes[2405] = { } 
nodes[2413] = { } 
nodes[2536] = { } 
nodes[2393] = { } 
nodes[2444] = { } 
nodes[2576] = { } 
nodes[2512] = { } 

   nodes[2537] = {
      [29240810] = { id = 1300, type = "Dungeon" }, 
      [17817053] = { id = 1299, type = "Dungeon" }, 
      [29093727] = { id = 1304, type = "Dungeon" }, 
      [46086345] = { id = 1315, type = "Dungeon" }, 
      [53541263] = { id = 1313, type = "Dungeon" }, 
      [56112716] = { id = 1316, type = "Dungeon" }, 
      [77562414] = { id = 1309, type = "Dungeon" }, 
      [38008953] = { id = 1311, type = "Dungeon" }, 
      [27022260] = { id = 1308, type = "Raid" }, 
      [52812948] = { id = 1307, type = "Raid" }, 
      [86572200] = { id = 1305, type = "Raid" }, 
      [83141931] = { id = 1314, type = "Raid" }, 
      [70017231] = { id = { 1320, 1322 }, type = "Mixed" }, 
   }

   if self.db.profile.Zone then

      nodes[2393] = {
      [57226104] = { 
         id = 1304,
         type = "Dungeon",
         showInZone = true,
         hideOnContinent = true,
      }, 
      }

      nodes[2395] = {
      [35457882] = { 
         id = 1299, 
         type = "Dungeon",
         showInZone = true,
         hideOnContinent = true,
      }, 
      [54002432] = { 
         id = 1304, 
         type = "Dungeon",
         showInZone = true,
         hideOnContinent = true,
      } 
      }

      nodes[2424] = {
      [63461538] = { 
         id = 1300, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [52608529] = { 
         id = 1308, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
      } 
      }

      nodes[2437] = {
      [43833950] = { 
         id = 1315, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [29838450] = { 
         id = 1311, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      } 
      }

      nodes[2405] = {
      [64976178] = { 
         id = 1316, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [51661874] = { 
         id = 1313, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [45246483] = { 
         id = 1307, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
      } 
      }

      nodes[2444] = {
      [53653339] = { 
         id = 1313, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      }

      nodes[2413] = {
      [26467804] = { 
         id = 1309, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [61386289] = { 
         id = 1314, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [73556635] = { 
         id = 1305, 
         type = "Raid", 
         showInZone = true, 
         hideOnContinent = true, 
      } 
      }

      nodes[2512] = {
      [88818020] = { 
         id = 1320,
         type = "Raid",
         showInZone = true,
         hideOnContinent = true,
      }, 
      [88678730] = { 
         id = 1322, 
         type = "Dungeon", 
         showInZone = true, 
         hideOnContinent = true, 
      }, 
      [46866487] = {
        id = { 1322, 1320 },
        type = "Mixed",
        hideOnContinent = true, 
        showInZone = true,
      }, 
      [30206475] = {
        id = { 1322, 1320 },
        type = "Mixed",
        hideOnContinent = true, 
        showInZone = true,
      }, 
      [44374421] = {
        id = { 1322, 1320 },
        type = "Mixed",
        hideOnContinent = true, 
        showInZone = true,
      }, 
      }

   end

end
end



function Addon:ProcessTable()
table.wipe(alterName)

alterName[321] = 1467 
alterName[758] = 280 
alterName[476] = 1010 
alterName[233] = 20 
alterName[751] = 196 
alterName[536] = 1006 
alterName[861] = 1439 
alterName[756] = 1423 
alterName[716] = 1175 
alterName[76] = 334 
alterName[77] = 340 
alterName[757] = 248 
alterName[236] = 1458 
alterName[745] = 175 
alterName[271] = 1016 
alterName[330] = 534 
alterName[186] = 439 
alterName[229] = 32 
alterName[279] = 210 
alterName[385] = 1005 
alterName[253] = 181 
alterName[276] = 256 
alterName[69] = 1151 
alterName[187] = 448 
alterName[274] = 1017 
alterName[252] = 180 
alterName[65] = 1150 
alterName[70] = 321 
alterName[707] = 1044 
alterName[283] = 221 
alterName[875] = 1527 
alterName[75] = 329 
alterName[800] = 1319 
alterName[64] = 327 
alterName[760] = 257 
alterName[777] = 1209 
alterName[311] = 473 
alterName[755] = 238 
alterName[726] = 1190 
alterName[275] = 1018 
alterName[277] = 213 
alterName[241] = 24 
alterName[762] = 1202 
alterName[786] = 1353 
alterName[727] = 1192 
alterName[362] = 634 
alterName[759] = 244 
alterName[317] = 532 
alterName[272] = 241 
alterName[558] = 1007 
alterName[247] = 178 
alterName[273] = 215 
alterName[324] = 1465 
alterName[754] = 227 
alterName[753] = 240 
alterName[286] = 1020 
alterName[280] = 252 
alterName[67] = 1148 
alterName[747] = 176 
alterName[258] = 192 
alterName[281] = 1019 
alterName[369] = 766 
alterName[184] = 1152 
alterName[740] = 1205 
alterName[742] = 50 
alterName[457] = 900 
alterName[313] = 1469 
alterName[556] = 1003 
alterName[248] = 188 
alterName[768] = 1350 
alterName[721] = 1473 
alterName[231] = 14 
alterName[900] = 1488 
alterName[257] = 191 
alterName[302] = 1466 
alterName[669] = 989 
alterName[559] = 1004 
alterName[741] = 48 
alterName[78] = 362 
alterName[547] = 1008 
alterName[537] = 1009 
alterName[477] = 897 
alterName[261] = 185 
alterName[746] = 177 
alterName[303] = 1464 
alterName[66] = 323 
alterName[249] = 1154 
alterName[278] = 1153 
alterName[73] = 314 
alterName[316] = 474 
alterName[246] = 472 
alterName[226] = 4 
alterName[63] = 326 
alterName[227] = 10 
alterName[285] = 242 
alterName[185] = 437 
alterName[250] = 1013 
alterName[312] = 1468 
alterName[748] = 194 
alterName[320] = 834 
alterName[284] = 249 
alterName[234] = 16 
alterName[240] = 1 
alterName[68] = 1147 
alterName[74] = 318 
alterName[767] = 1207 
alterName[72] = 316 
alterName[239] = 22 
alterName[282] = 1296 
alterName[71] = 1149 
alterName[254] = 1011 

alterName[743] = 160 
alterName[749] = 193 

alterName[761] = 1502 
alterName[744] = 161 

for i,v in pairs(nodes) do
  for j,u in pairs(v) do
   self:UpdateInstanceNames(u)
  end
 end
 
 for i,v in pairs(minimap) do
  for j,u in pairs(v) do
   if (not u.name) then 
	self:UpdateInstanceNames(u)
   end
  end
 end
end

function Addon:UpdateInstanceNames(node)
 local dungeonInfo = EJ_GetInstanceInfo
 local id = node.id
 
 if (node.uiMapID) then
   id = node.uiMapID
 end
 
 if (type(id) == "table") then
  for i,v in pairs(node.id) do
   local name = dungeonInfo(v)
   self:UpdateAlter(v, name)
   if (node.name) then
	node.name = node.name .. "\n" .. name
   else
    node.name = name
   end
  end
 elseif (id) then
  node.name = dungeonInfo(id)
  self:UpdateAlter(id, node.name)
 end
end


function Addon:UpdateAlter(id, name)
 if (alterName[id]) then
  local alternativeName, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, alternativeName2 = GetLFGDungeonInfo(alterName[id])
  if (alternativeName2 and alternativeName == name) then
	alternativeName = alternativeName2
  end
  if (alternativeName) then
   if (alternativeName == name) then
   else
    alterName[id] = nil
    alterName[name] = alternativeName
   end
  end
 end
end

function Addon:ProcessExtraInfo() 
 table.wipe(extraInfo)
 if (true) then return end
end

function Addon:FullUpdate()
 self:PopulateTable()
 self:PopulateMinimap()
 self:ProcessTable()
end

function Addon:CheckForPOIs()
 if (not db.checkForPOI) then return end 
 if (WorldMapFrame:IsVisible()) then return end 
 local needsUpdate = false
 local LegionBfaInstanceMapIDs = { 627, 630, 634, 641, 646, 650, 680, 862, 863, 864, 895, 896, 942, 1169 }
 for k,v in pairs(LegionBfaInstanceMapIDs) do
  WorldMapFrame:SetMapID(v)
  for pin in WorldMapFrame:EnumeratePinsByTemplate("DungeonEntrancePinTemplate") do
   local instanceId = pin.journalInstanceID
   if not legionInstancesDiscovered[instanceId] then
    legionInstancesDiscovered[instanceId] = true
    needsUpdate = true
  end
 end
end 
 
 if (needsUpdate) then self:FullUpdate() end
end