local _, ns = ...

-- Localisations
local GetAchievementCriteriaInfo = GetAchievementCriteriaInfo
local GetAchievementInfo = GetAchievementInfo
local GetItemNameByID = C_Item.GetItemNameByID
local GetMapChildrenInfo = C_Map.GetMapChildrenInfo
local GetNumCollectedInfo = C_PetJournal.GetNumCollectedInfo
local GetTime = GetTime
local IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
local UnitAura = C_UnitAuras.GetAuraDataByIndex

local format = _G.format
local gsub = string.gsub
local ipairs = _G.ipairs

local HandyNotes = _G.HandyNotes

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.PassAllChecks( pin )
	-- Class
	if ( pin.class == nil) or ( pin.class == ns.class ) then
	else
		return false
	end
	-- Faction
	if ( pin.faction == nil ) or ( ( pin.faction == "Horde" ) and ( ns.faction == "Horde" ) ) or
								( ( pin.faction == "Alliance" ) and ( ns.faction == "Alliance" ) ) then
	else
		return false
	end
	-- Game Version
	if pin.version and pin.versionUnder then
		if ( ns.version >= pin.version ) and ( ns.version < pin.versionUnder ) then
			return true
		end
	elseif pin.version then
		if ( ns.version >= pin.version ) then
			return true
		end
	elseif pin.versionUnder then
		if ( ns.version < pin.versionUnder ) then
			return true
		end
	else	
 		return true
	end
	return false
end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.CompletionShow( completed, whatever, colour, name, completionS ) -- Last two parms are optional
	GameTooltip:AddDoubleLine( ( whatever and ( colour ..whatever ) or " " ), 
		( ( completed == true ) and ( ns.colour.completeG ..ns.L[ "Completed" ] ) or ( ns.colour.completeR
		..ns.L[ "Not Completed" ] ) ) .." (" ..( ( ( completionS == nil ) or ( ns.version >= 100000 ) ) and "" or
		( ( completionS == true ) and ns.colour.completeG or ns.colour.completeR ) ) ..( name or ns.L[ "Account" ] )
		..( ( completed == true ) and ns.colour.completeG or ns.colour.completeR ) ..")" )
end

function ns.GetCriteriaName( source )
	-- The item ID is preferred as the result will be localised but watch for no data being returned from the server as
	-- the item may be unknown to the player (still an issue in 2025?)
	-- For my WE series of AddOns the return will normally be nil. But I added .name for extra future utility
	return GetItemNameByID( source.item or 0 ) or source.iName or source.object or source.npc or source.name
end

function ns.CharOrAcctName( id )
	-- The ns.aoa[] table is a list of Account Only Achievements, i.e., achievements impossible to report "per character" in Retail
	return ( ns.aoa[ id ] == nil or ns.version < 100000 ) and ns.name or nil
end

local function GetQuestCompletion( qt, targetCompleted )
	-- This routine is only invoked for AddOns with an ns.achievementIQ[] table, i.e., for each achievement member there is entries
	-- for each achievement criteria that is listed by quest ID, as there is no useful index available or the index is ignored
	if type( qt.aQuest ) == "table" then
		local target = ( targetCompleted == nil ) and #qt.aQuest or targetCompleted
		local numCompleted = 0
		for i, q in ipairs( qt.aQuest ) do
			completedQ = IsQuestFlaggedCompleted( q )
			if completedQ == true then
				numCompleted = numCompleted + 1
				if numCompleted >= target then
					return true
				end
			elseif ( i - numCompleted ) > ( #qt.aQuest - target ) then
				return false
			end
		end
	else
		return IsQuestFlaggedCompleted( qt.aQuest )
	end
	return true
end

function ns.CompletionFormatAndShow( v, targetCompleted, completionOnly )

	-- This routine aims to assemble enough completion data to add to the tooltip. Ideally there will be a quest to query.
	-- Achievement id might have a aQuest and/or an index. The aQuest might have an achievementIQ entry.
	-- The achievementIQ entry can be referenced by id/index or searching for the id/aQuest.
	-- The aQuest in the achievementIQ entry might be within an array in that achievementIQ entry.
	-- We will need to search for iName within the achievementIQ entry but the iName is never an array.
	-- targetCompleted is optional. Used for achievementIQ quest arrays. If missing assume #array.
	-- Failing to reach the target results on false for quest completion
	-- completionOnly is optional. It will result in only the completion status being returned and nothing displayed
	
	local iName, completedQ, target, completedC;
	
	if ns.achievementIQ[ v.id ] then
		if v.index then
			iName = ns.GetCriteriaName( ns.achievementIQ[ v.id ][ v.index ] )
			completedQ = GetQuestCompletion( ns.achievementIQ[ v.id ][ v.index ], targetCompleted )
		elseif not v.aQuest then
			iName = ns.GetCriteriaName( v ) or select( 2, GetAchievementInfo( v.id ) )
			for i, _ in ipairs( ns.achievementIQ[ v.id ] ) do
				completedQ = GetQuestCompletion( ns.achievementIQ[ v.id ][ i ], targetCompleted )
				if completedQ == false then break end
			end
		else
			for _, q in ipairs( ns.achievementIQ[ v.id ] ) do
				if q.aQuest == v.aQuest then
					iName = ns.GetCriteriaName( q )
					break
				end
			end
			completedQ = IsQuestFlaggedCompleted( v.aQuest )
		end
	else
		-- I don't necessarily record the qName in points coord field. We'll use the indexed achieve name if present.
		-- Obtaining the qName would only work if it was in the quest log anyway. The official qName is often "Flag..." etc
		iName = ns.GetCriteriaName( v ) or ( v.index and select( 1, GetAchievementCriteriaInfo( v.id, v.index ) ) ) or ""
		if v.aQuest then
			completedQ = IsQuestFlaggedCompleted( v.aQuest )
		elseif v.index then
			completedC = select( 3, GetAchievementCriteriaInfo( v.id, v.index ) )
		end
	end

	if not completionOnly then
		if completedQ ~= nil then
			if v.qType and v.qType ~= "One Time" then
				ns.CompletionShow( completedQ, ( iName .." (" ..ns.L[ v.qType ] ..")" ), ns.colour.achieveI, ns.name )
			else
				ns.CompletionShow( completedQ, iName, ns.colour.achieveI, ns.name )
			end
		elseif completedC ~= nil then
			-- Due to shared achievements and warbanding the character completion is most likely account completion in Retail
			ns.CompletionShow( completedC, iName, ns.colour.achieveI, ns.CharOrAcctName( v.id ) )
		end
		if v.quantity then
			GameTooltip:AddLine( ns.colour.achieveI ..( select( 9, GetAchievementCriteriaInfo( v.id, 1 ) ) ) )
		end
	end
	
	return completedQ
end

local function GetCompletionStatus( v )
	return ns.CompletionFormatAndShow( v, nil, true )
end

-- ---------------------------------------------------------------------------------------------------------------------------------

local function Tip( tip )
	if tip then
		GameTooltip:AddLine( ns.spaceLine ..ns.colour.plaintext ..ns.L[ tip ], nil, nil, nil, true )
		ns.spaceLine = ""
	end
end

function ns.GuideTip( pin )
	-- Guides preceed Tips. Guides and Tips are not shown for completed Quests/Achievements
	-- A Guide will be extensive, way beyond the scope of a Google Translate, for example.
	-- A tip should be quite short, perhaps finessing a generic guide. A tip often should be translated
	if pin.guide then
		GameTooltip:AddLine( ns.spaceLine ..ns.colour.Guide ..pin.guide, nil, nil, nil, true )
		ns.spaceLine = ""
	end
	if pin.tip then
		Tip( pin.tip )
	end
	return ( pin.tip or pin.guide ) and true or false
end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.IterateAndShowPetStatus( pin )
	if pin.pets then
		ns.firstOne = true
		local numColl, limitColl;
		for _, p in ipairs( pin.pets ) do
			if ns.PassAllChecks( p ) then
				if ns.firstOne == true then GameTooltip:AddLine( "\n" ) end
				numColl, limitColl = GetNumCollectedInfo( p.speciesID )
				GameTooltip:AddDoubleLine( ns.colour.achieveH ..ns.L[ p.name ],
					( ( numColl == nil or numColl == nil ) and "" or
						ns.colour.achieveI .."Collected: " ..ns.colour.achieveD ..numColl .."/" ..limitColl ) )			
				ns.GuideTip( p )
				ns.firstOne = false
			end
		end
		if ns.firstOne == false then ns.spaceLine = "\n" end
	end
end

local function ShowQuestStatus( quest, colour, backupName )
	if ns.firstOne == true then
		GameTooltip:AddLine( ns.colour.highlight .."\n" ..ns.L[ quest.qType ] )
		ns.firstOne = false
	end
	local level = quest.level and ( ns.colour.plaintext .." (" ..ns.L[ "Level" ] .." " ..quest.level ..")" ) or ""
	local questName = ( ( quest.name == nil ) or ( quest.name == "" ) ) and
							( ( backupName == nil ) and ns.L[ "Try again" ] or ( backupName ..level ) ) or ( quest.name ..level )
	local completed = IsQuestFlaggedCompleted( quest.id )
	ns.CompletionShow( completed, questName, colour, ns.name )
	if completed == false then ns.GuideTip( quest ) end
end

function ns.IterateAndShowQuestStatus( pin, backupText )
	if pin.quests and ns.PassAllChecks( pin.quests ) then
		for i, v in ipairs( ns.questTypes ) do
			ns.firstOne = true
			for _, q in ipairs( pin.quests ) do
				if ns.PassAllChecks( q ) and ( q.qType == v ) then
					ShowQuestStatus( q, ns.questColours[ i ], backupText )
				end
			end
		end
		if ns.GuideTip( pin.quests ) == true then ns.spaceLine = "\n" end
		if ns.firstOne == false then ns.spaceLine = "\n" end
	end
end

local function CorrectMapPhase( mapID, old )

	if ( ns.version < 60000 ) then return true end -- Safe to drop through the code but more efficient to just exit

	if ( mapID == 17 ) or ( mapID == 18 ) or ( mapID == 2070 ) or -- Blasted Lands, 2 x Tirisfal Glades
			( mapID == 14 ) or ( mapID == 57 ) or ( mapID == 62 ) or -- Arathi Highlands, Teldrassil, Darkshore
			( mapID == 70 ) or ( mapID == 81 ) or -- Theramore (Dustwallow Marsh), Silithus, (Darnassus 89 not necessary)
			( mapID == 249 ) or ( mapID == 1527 ) then -- Uldum
		for i = 1, 40 do -- 40 is rather arbitrary these days I think
			local auraData = UnitAura( "player", i, "HELPFUL" )
			if auraData == nil then break end
			if auraData.spellId then -- Look for Time Travelling buff
				if ( auraData.spellId == 372329 ) or ( auraData.spellId == 276827 ) or -- Blasted Lands, Tirisfal Glades
						( auraData.spellId == 276950 ) or ( auraData.spellId == 276954 ) or -- Arathi. Two possible values :(
						( auraData.spellId == 290246 ) or ( auraData.spellId == 123979 ) or -- Darkshore/Teldrassil/Darn, Theramore
						( auraData.spellId == 255152 ) or ( auraData.spellId == 317785 ) then -- Silithus, Uldum
					return old
				end
			end
		end
		return not old
	else
		return true
	end
end

function ns.AddZidormiTip( pin, mapID )
	if ( pin.noZidormi == nil ) and ( CorrectMapPhase( mapID, true ) == false ) then -- True = old
		ns.spaceLine = "\n"
		Tip( ns.L[ "ZidormiWrongPhase" ] )
	end
end

function ns.ShowCoordinates( pin, coord )
	if ( ns.db.showCoords == true ) and not pin.noCoords then
		local mX, mY = HandyNotes:getXY( coord )
		mX, mY = mX*100, mY*100
		GameTooltip:AddLine( "\n" ..ns.colour.highlight .."(" ..format( "%.02f", mX ) .."," ..format( "%.02f", mY ) ..")" )
	end
end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.CharacterCompleted( character )
	-- This routine attempts to skirt around Warbands and other in-game sharing of achievements across characters. Perhaps to track
	-- progress per character due to good XP rewards or because the player is old school. The API no longer supports per character.
	-- This routine uses whatever hacks/quirks are available at the time. It is an evolving situation. Likely API calls are:
	-- _, _, _, completedA, _, _, _, _, _, _, _, _, earnedByMe, charName = GetAchievementInfo( v.id )
	-- _, _, completedC, _,  _, charName, _, _, _, _, eligible = GetAchievementCriteriaInfo( v.id, v.index )
	-- Pass parm #14 from GetAchievementInfo(). Returns if the character has really completed the achievement. Note the test for
	-- nil as 22/4/25 testing in Cata Classic revealed that nil is returned. Retail returns "" in that situation.
	-- Late March 2025 retail 11.1.0: Eligible is always true (at least outside of LF event), completedA is account wide,
	-- completedC is always false / charName is always nil except if the character has actually (for real) completed all of the
	-- (criteria of the) achievement. Unknown-use parameters also tested. EarnedByMe is account wide.
	-- The above testing outcomes indicate that the Wow Wiki GG website's API data is incorrect / not up to date as of March 2025.
	-- Going with CharName rather than CompletedC purely on a hunch that it'll need less maintenance over time lol
	if not character or character == "" then
		return false
	elseif character == ns.name then
		return true
	else
		return false
	end
end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.ShowAchievements( pin )
	if not pin.achievements then return false end
	if ns.version < 30002 then return false end -- Achievements began with WotLK patch 3.0.2
	if ns.PassAllChecks( pin.achievements ) == false then return false end

	local completed, charName;
	local possibleShow = false
	
	local acctCompleted, charCompleted = true, true
	for _,v in ipairs( pin.achievements ) do			
		if ns.PassAllChecks( v ) then
			possibleShow = true
			if v.index and ns.version < 100000 then
				-- Pre Warbands / account sharing this would be a definite per character result
				completed = select( 3, GetAchievementCriteriaInfo( v.id, v.index )	)				
				if completed == false then charCompleted = false end
			elseif v.aQuest then
				-- This gives definitive "per character" results, whether an indexed achievement or not
				completed = IsQuestFlaggedCompleted( v.aQuest )
				if completed == false then charCompleted = false end
			elseif ns.achievementIQ[ v.id ] then
				-- a table of achievements that have quests for each criteria. Any indexing is therefore irrelevant
				completed = GetCompletionStatus( v )
				if completed == false then charCompleted = false end
			elseif ns.aoa[ v.id ] and ns.version >= 100000 then
				-- Err on the side of caution. This is a table of achievements for which we'll never have character completion data
				-- Assume not completed for character so that the pins are not always suppressed by the account wide status
				charCompleted = false
			elseif v.index then
				-- This might give per character results, depending upon the API implementation in Retail for that achievement
				aName, _, completed, _, _, _, _, _ = GetAchievementCriteriaInfo( v.id, v.index )					
				if completed == false then charCompleted = false end
				-- The key understanding here is that we can only know for sure if NOT completed for a character
			end
			_, _, _, completed, _, _, _, _, _, _, _, _, _, charName = GetAchievementInfo( v.id )
			-- Must still do this test for a definitive account based result (at least since Cata and up. WotLK I'm not sure)
			if completed == false then acctCompleted = false end
		end
	end
	
	-- We tested all of the pin's achievements. We know for sure if some part of it was not completed by account / character
	-- In terms of whole completion, we can't be certain if it is wholly completed by character due to the account wide credit
	-- system as well as the more recent warbands. We've done our best.
	-- The reason per character is so important is that I'm trying to help the player to not show/check a pin unnecessarily
	-- and indeed an NPC/object might never show if it has been completed by a character for real

	if ( ns.db.removeAchieveAcct == true ) and ( acctCompleted == true ) then
		return false
	end
	if ( ns.db.removeAchieveChar == true ) and ( charCompleted == true ) then
		return false
	end

	-- The pin wasn't rejected on the basis of acct/char display.
	-- But PassAllChecks may have failed from within the pin's achievement table
	return ( ( possibleShow == true ) and true or false )
end

function ns.ShowQuests( pin )
	if not pin.quests then return false end
	if ns.PassAllChecks( pin.quests ) == true then
		for i, v in ipairs( ns.questTypes ) do
			for _, q in ipairs( pin.quests ) do
				if ns.PassAllChecks( q ) and ( q.qType == v ) then
					if ns.db[ ns.questTypesDB[ i ] ] == false then return true end
					if IsQuestFlaggedCompleted( q.id ) == false then return true end
				end
			end
		end
	end
	return false
end

function ns.ShowAnyway( pin)
	if pin.achievements or pin.quests then return false end
	return true
end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.AddColouredText( inputText )
	local hash = gsub( ns.L[ inputText ], "%%e", ns.colour.highlight )
	return gsub( hash, "%%s", ns.colour.prefix )
end

-- ---------------------------------------------------------------------------------------------------------------------------------

local function FillContinentsWithPins( useHBD )
	-- true = use HBD, false = use DTL. Dragons Tread Lightly is my emergency backup for when HDB is not working
	-- (last time it was due to Blizzard not setting coordinate translation tables correctly - not the fault of HBD)
	-- This was early Classic Mists drama. Resolved but I pass this flag nevertheless and I'm ready with DTL in the future
end

-- ---------------------------------------------------------------------------------------------------------------------------------

ns.pluginHandler = {}
ns.eventFrame = CreateFrame( "Frame" )

local function OnUpdate()
	if GetTime() > ( ns.saveTime or 0 ) then
		ns.saveTime = GetTime() + 10
		ns.pluginHandler:Refresh()
	end
end

ns.eventFrame:SetScript( "OnUpdate", OnUpdate )

local function OnEventHandler( self, event, ... )
	if ( event == "PLAYER_ENTERING_WORLD" ) or ( event == "PLAYER_LEAVING_WORLD" ) then
		ns.delay = GetTime() + 60 -- Some arbitrary large amount
	elseif ( event == "SPELLS_CHANGED" ) then
		ns.delay = GetTime() + 10 -- Allow a 10 second safety buffer before we resume refreshes
	end
end

ns.eventFrame:RegisterEvent( "PLAYER_ENTERING_WORLD" )
ns.eventFrame:RegisterEvent( "PLAYER_LEAVING_WORLD" )
ns.eventFrame:RegisterEvent( "SPELLS_CHANGED" )
ns.eventFrame:SetScript( "OnEvent", OnEventHandler )

-- ---------------------------------------------------------------------------------------------------------------------------------

function HandyNotes_MidsummerFireFestival_OnAddonCompartmentClick( addonName, buttonName )
	Settings.OpenToCategory( "HandyNotes" )
	LibStub( "AceConfigDialog-3.0" ):SelectGroup( "HandyNotes", "plugins", ns.addOnName )
 end

-- ---------------------------------------------------------------------------------------------------------------------------------

function ns.pluginHandler:OnEnable()
	local HereBeDragons = LibStub( "HereBeDragons-2.0", true )
	if not HereBeDragons then return end
	for continentMapID in next, ns.continents do
		local children = GetMapChildrenInfo( continentMapID, nil, true )
		for _, map in next, children do
			if ns.points[ map.mapID ] then
				for coord, v in next, ns.points[ map.mapID ] do
					if ( v.noContinent == nil ) and ns.PassAllChecks( v ) then
						if ns.version > 50000 and ns.version < 60000 then
							local newCoord = ns.DragonsTreadLightlyCoords( coord, map.mapID, continentMapID )
							if newCoord then
								ns.points[ continentMapID ] = ns.points[ continentMapID ] or {}
								ns.points[ continentMapID ][ newCoord ] = v
							end
						elseif map.mapID == 207 then
							local newCoord = ns.DragonsTreadLightlyCoords( coord, map.mapID, continentMapID )
							if newCoord then
								ns.points[ continentMapID ] = ns.points[ continentMapID ] or {}
								ns.points[ continentMapID ][ newCoord ] = v
							end
						else
							local mx, my = HandyNotes:getXY( coord )
							local cx, cy = HereBeDragons:TranslateZoneCoordinates( mx, my, map.mapID, continentMapID )
							if cx and cy then
								ns.points[ continentMapID ] = ns.points[ continentMapID ] or {}
								ns.points[ continentMapID ][ HandyNotes:getCoord( cx, cy ) ] = v
							end
						end
					end
				end
			end
		end
	end
	HandyNotes:RegisterPluginDB( ns.addOnName, ns.pluginHandler, ns.options )
	ns.db = LibStub( "AceDB-3.0" ):New( "HandyNotes_" ..ns.addOnName .."DB", ns.defaults, "Default" ).profile
	ns.pluginHandler:Refresh()
end

function ns.pluginHandler:Refresh()
	if GetTime() > ( ns.delay or 0 ) then
		ns.delay = nil
		self:SendMessage( "HandyNotes_NotifyUpdate", ns.addOnName )
	end
end

function ns.pluginHandler:OnLeave()
	GameTooltip:Hide()
end

LibStub( "AceAddon-3.0" ):NewAddon( ns.pluginHandler, "HandyNotes_" ..ns.addOnName .."DB", "AceEvent-3.0" )
