--[[
                                ----o----(||)----oo----(||)----o----

                                       Midsummer Fire Festival

                                       v3.00 - 22nd June 2025
                                Copyright (C) Taraezor / Chris Birch
                                         All Rights Reserved

                                ----o----(||)----oo----(||)----o----
]]

local addonName, ns = ...

ns.defaults = { profile = { iconScale = 2.5, iconAlpha = 1, showCoords = true,
					remove = { true, true, true }, -- Seasonal, Daily, One Time
					removeAchieveChar = false, removeAchieveAcct = false,
					removeOneTime = true, removeSeasonal = true, removeDaily = true,
								iconHonor = 11, iconDesecrate = 14, iconThief = 13 } }
					
-- Localised
local GameTooltip = _G.GameTooltip
local GetAchievementCriteriaInfo = GetAchievementCriteriaInfo
local GetAchievementInfo = GetAchievementInfo
local GetAchievementNumCriteria = GetAchievementNumCriteria
local IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
local LibStub = _G.LibStub
local UIParent = _G.UIParent
local ipairs = _G.ipairs
local next = _G.next

-- ---------------------------------------------------------------------------------------------------------------------------------
-- Plugin handler for HandyNotes

function ns.pluginHandler:OnEnter( mapFile, coord )
	if self:GetCenter() > UIParent:GetCenter() then
		GameTooltip:SetOwner( self, "ANCHOR_LEFT" )
	else
		GameTooltip:SetOwner( self, "ANCHOR_RIGHT" )
	end

	local pin = ns.points[ mapFile ] and ns.points[ mapFile ][ coord ]
	if pin == nil then return end
	
	local overallCompleted, numCompleted, aName, completedA, description, charName, completedQ, iStart, iEnd, cType, completedC,
		assetID, qtyStr, criteriaID, eligible;
	ns.spaceLine, ns.firstOne  = "", true

	GameTooltip:SetText( ns.colour.prefix ..( ns.L[ pin.title ] or ns.L[ "EA Pandaria" ] ) )

	if pin.achievements and ( ns.version > 30002 ) and ns.PassAllChecks( pin.achievements ) then
		for _, v in ipairs( pin.achievements ) do
			if ns.PassAllChecks( v ) then
				overallCompleted, numCompleted = true, 0
				_, aName, _, completedA, _, _, _, description, _, _, _, _, _, charName = GetAchievementInfo( v.id )
				-- the 13th "completed by me" boolean is no longer useful for my AddOns due to warbanding / shared achievements
				if not pin.meta or ns.firstOne == true then
					-- Meta pins will have just the one header. Others will have a header for each achievement
					GameTooltip:AddLine( "\n" )
					GameTooltip:AddLine( ns.colour.highlight ..ns.L[ "Achievement" ] )
					ns.firstOne = false
				end
				
				ns.CompletionShow( completedA, aName, ns.colour.achieveH )
				
				if not pin.meta then
					-- Meta just want a quick summary so skip the description, which often won't make sense anyway
					GameTooltip:AddLine( ns.colour.achieveD ..description, nil, nil, nil, true )
				end
				
				if v.showAllCriteria or ( v.criteriaSummary and ( ns.aoa[ v.id ] == nil or ns.version < 100000 ) ) then
					if ns.achievementIQ[ v.id ] then						
						-- Achievements able to be indexed by quest. Might also have an index present in the data but unnecessary
						for i, c in ipairs( ns.achievementIQ[ v.id ] ) do
							if v.showAllCriteria then
								ns.CompletionFormatAndShow( { id=v.id, index=i }, 1 )
							else
								if ns.CompletionFormatAndShow( { id=v.id, index=i }, 1, true ) == false then
									overallCompleted = false
									break
								end
							end
						end
						if v.criteriaSummary then
							ns.CompletionShow( overallCompleted, ns.GetCriteriaName( v ), ns.colour.achieveI, ns.name )
						end
					else
						iStart, iEnd = v.iStart or 1, v.iEnd or GetAchievementNumCriteria( v.id )
						for i = iStart, iEnd do					
							aName, cType, completedC, _, _, charName, _, assetID, qtyStr, criteriaID, eligible =
									GetAchievementCriteriaInfo( v.id, i )
							if v.criteriaSummary then
								if completedC == false then
									overallCompleted = false
									break
								end
							elseif cType == 8 then
								-- Occurs for World Event Meta achievements. Each criteria is itself an achievement
								_, aName, _, _, _, _, _, description, _, _, _, _, _, charName = GetAchievementInfo( assetID )
								completedC = ns.CharacterCompleted( charName ) -- Hack that mostly works
								if completedC == false and description then
									GameTooltip:AddLine( ns.colour.achieveD ..description, nil, nil, nil, true )
								end
								ns.CompletionShow( completedC, aName, ns.colour.achieveH, ns.name )
							elseif cType == 27 then
								-- AssetID is a quest ID. Again, common in World Events
								if i == 1 then GameTooltip:AddLine( ns.colour.achieveH ..ns.L[ "Seasonal" ] ) end
								completedQ = IsQuestFlaggedCompleted( assetID )
								-- Quest might be daily/weekly/seasonal so a 5th parameter is needed to assist with formatting
								ns.CompletionShow( completedQ, aName, ns.colour.achieveI, ns.name, completedC )
							else
								ns.CompletionFormatAndShow( { id=v.id, index=i } )
							end
						end
						if v.criteriaSummary then
							ns.CompletionShow( overallCompleted, nil, ns.colour.achieveI, ns.CharOrAcctName( v.id ) )
						end
					end
				elseif ns.aoa[ v.id ] == nil or not v.criteriaSummary then
					ns.CompletionFormatAndShow( v )
				end
				ns.GuideTip( v )
			end
		end
	elseif pin.name then
		GameTooltip:AddLine( "\n" )
		GameTooltip:AddLine( ns.colour.highlight ..ns.L[ pin.name ] )
	end

	if ns.author and pin.author then
		GameTooltip:AddLine( ns.colour.highlight ..L[ pin.author ] )
	end
	
	ns.IterateAndShowPetStatus( pin )
	ns.IterateAndShowQuestStatus( pin, "Associated Quest" )
	ns.GuideTip( pin )
	ns.AddZidormiTip( pin, mapFile )
	ns.ShowCoordinates( pin , coord )

	GameTooltip:Show()
end

-- ---------------------------------------------------------------------------------------------------------------------------------

do	
	local function iterator( t, prev )
		if not t then return end
		local coord, pin = next( t, prev )
		while coord do
			if ns.mapID ~= 947 or ( ns.db.showAzeroth == true or pin.large ) then
				if pin and ns.PassAllChecks( pin ) and 
						( pin.alwaysShow or ns.ShowAchievements( pin ) or ns.ShowQuests( pin ) or ns.ShowAnyway( pin) ) then
					if pin.wardenKeeper then
						return coord, nil, ns.textures[ ns.db.iconHonor ],
								ns.db.iconScale * ns.scaling[ ns.db.iconHonor ] * ns.pinSizeVersionFudge, ns.db.iconAlpha
					elseif pin.extinguish then
						return coord, nil, ns.textures[ ns.db.iconDesecrate ],
								ns.db.iconScale * ns.scaling[ ns.db.iconDesecrate ] * ns.pinSizeVersionFudge, ns.db.iconAlpha
					elseif pin.king then
						return coord, nil, ns.textures[ ns.db.iconThief ],
								ns.db.iconScale * ns.scaling[ ns.db.iconThief ] * ns.pinSizeVersionFudge, ns.db.iconAlpha
					end				
				end
			end
			coord, pin = next( t, coord )
		end
	end
	function ns.pluginHandler:GetNodes2( mapID )
		ns.mapID = mapID
		return iterator, ns.points[ mapID ]
	end
end

-- ---------------------------------------------------------------------------------------------------------------------------------

ns.iconMFF = "\n11 = " .. ns.L[ "Fire Spirit" ] .."\n12 = " ..ns.L[ "Fire Flower" ] .."\n13 = " ..ns.L[ "Fire Potion" ]
				.."\n14 = " ..ns.L[ "MFF Symbol Blue" ] .."\n15 = " ..ns.L[ "MFF Symbol Brown" ]
				
-- Interface -> Addons -> Handy Notes -> Plugins -> Midsummer Fire Festival options
ns.options = {
	type = "group",
	name = ns.L[ "Midsummer Fire Festival" ],
	desc = ns.AddColouredText( "AddOn Description" ),
	get = function( info ) return ns.db[ info[ #info ] ] end,
	set = function( info, v )
		ns.db[ info[ #info ] ] = v
		ns.pluginHandler:Refresh()
	end,
	args = {
		options = {
			-- Add a " " to force this to be before the first group. HN arranges alphabetically on local language
			type = "group", name = " " ..ns.L[ "Options" ], inline = true,
			args = { iconScale = ns.setIconScale, iconAlpha = ns.setIconAlpha, showCoords = ns.setShowCoords,
				removeAchieveChar = ns.setRemoveAchieveChar,
				removeAchieveAcct = ns.setRemoveAchieveAcct, showAzeroth = ns.setShowAzeroth,
			},
		},
		icon = {
			type = "group",
			name = ns.L[ "Map Pin Selections" ],
			inline = true,
			args = {
				iconHonor = {
					type = "range", name = ns.L[ "向火焰致敬" ],
					desc = ns.iconStandard ..ns.iconMFF,
					min = 1, max = 15, step = 1, arg = "iconHonor", order = 21,
				},
				iconDesecrate = {
					type = "range", name = ns.L[ "亵渎/熄灭" ],
					desc = ns.iconStandard ..ns.iconMFF,
					min = 1, max = 15, step = 1, arg = "iconDesecrate", order = 22,
				},
				iconThief = {
					type = "range", name = ns.L[ "Thief's Reward" ],
					desc = ns.iconStandard ..ns.iconMFF,
					min = 1, max = 15, step = 1, arg = "iconThief", order = 23,
				},
			},
		},
		notes = { type = "group", name = ns.L[ "Notes" ], inline = true,
			args = ns.MakeSetChatCommands( { "/mff", "/midsummer", } ),
		},
	},
}

-- ---------------------------------------------------------------------------------------------------------------------------------

SLASH_Midsummer1, SLASH_Midsummer2 = "/mff", "/midsummer"

local function Slash( options )
	Settings.OpenToCategory( "HandyNotes" )
	LibStub( "AceConfigDialog-3.0" ):SelectGroup( "HandyNotes", "plugins", "Midsummer" )
	if ( ns.version >= 100000 ) then
		print( ns.colour.prefix ..ns.L[ "Midsummer Fire Festival" ] ..": " ..ns.colour.highlight ..ns.L[ "TryMinimapMenu" ] )
	end
end

SlashCmdList[ "Midsummer" ] = function( options ) Slash( options ) end