


local LibStub = _G.LibStub
local ADDON_NAME, private = ...

local RSDragonGlyphPOI = private.NewLib("RareScannerDragonGlyphPOI")


local AL = LibStub("AceLocale-3.0"):GetLocale("RareScanner");


local RSDragonGlyphDB = private.ImportLib("RareScannerDragonGlyphDB")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSDragonGlyphDB = private.ImportLib("RareScannerDragonGlyphDB")
local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")


local RSConstants = private.ImportLib("RareScannerConstants")
local RSLogger = private.ImportLib("RareScannerLogger")
local RSTimeUtils = private.ImportLib("RareScannerTimeUtils")
local RSUtils = private.ImportLib("RareScannerUtils")






function RSDragonGlyphPOI.GetDragonGlyphPOI(glyphID, mapID, glyphInfo)
	local POI = {}
	POI.entityID = glyphID
	POI.isDragonGlyph = true
	POI.grouping = false
	POI.name = RSDragonGlyphDB.GetDragonGlyphName(glyphID) or AL["DRAGON_GLYPH"]
	POI.mapID = mapID
	POI.x, POI.y = RSDragonGlyphDB.GetInternalDragonGlyphCoordinates(glyphID, mapID)
	POI.achievementLink = GetAchievementLink(glyphID)
	
	
	POI.Texture = RSConstants.DRAGON_GLYPH_TEXTURE
	return POI
end

function RSDragonGlyphPOI.GetDragonGlyphPOIs(mapID)
	
	if (not RSConfigDB.IsShowingDragonGlyphs()) then
		return
	end

	local POIs = {}
	for glyphID, glyphInfo in pairs(RSDragonGlyphDB.GetAllInternalDragonGlyphInfo()) do
		local filtered = false

		
		if (RSDragonGlyphDB.isDragonGlyphCollected(glyphID) and not RSConstants.DEBUG_SHOW_COMPLETED_GLYPHS) then
			RSLogger:PrintDebugMessageEntityID(glyphID, string.format("Saltado Glifo [%s]: Ya completado.", glyphID))
			filtered = true
		end

		
		if (not filtered and not RSDragonGlyphDB.IsInternalDragonGlyphInMap(glyphID, mapID)) then
			RSLogger:PrintDebugMessageEntityID(glyphID, string.format("Saltado Glifo [%s]: En distinta zona.", glyphID))
			filtered = true
		end
	
		
		local name = RSDragonGlyphDB.GetDragonGlyphName(glyphID)
		if (name and RSGeneralDB.GetWorldMapTextFilter() and not RSUtils.Contains(name, RSGeneralDB.GetWorldMapTextFilter())) then
			RSLogger:PrintDebugMessageEntityID(glyphID, string.format("Saltado Glifo [%s]: Filtrado por nombre [%s][%s].", glyphID, name, RSGeneralDB.GetWorldMapTextFilter()))
			filtered = true
		end

		
		if (not filtered) then
			tinsert(POIs, RSDragonGlyphPOI.GetDragonGlyphPOI(glyphID, mapID, glyphInfo))
		end
	end

	return POIs
end