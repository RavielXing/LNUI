


local LibStub = _G.LibStub
local ADDON_NAME, private = ...


local AL = LibStub("AceLocale-3.0"):GetLocale("RareScanner");

local RSMacro = private.NewLib("RareScannerMacro")


local RSConfigDB = private.ImportLib("RareScannerConfigDB")
local RSNpcDB = private.ImportLib("RareScannerNpcDB")
local RSMapDB = private.ImportLib("RareScannerMapDB")


local RSMap = private.ImportLib("RareScannerMap")


local RSConstants = private.ImportLib("RareScannerConstants")
local RSUtils = private.ImportLib("RareScannerUtils")
local RSLogger = private.ImportLib("RareScannerLogger")





local lastPlayerMapID, lastPlayerX, lastPlayerY
local nearbyNpcIDs
local macroTooLong = true
local macro
local isMoving = false
local lastMacroBody = nil

function RSMacro.SetIsMoving(value)
	isMoving = value
end

function RSMacro.IsAvailableMacroSlot()
	local numAccount, numCharacter = GetNumMacros()
	if (RSConfigDB.IsScanningWithMacroPerChar()) then
		return numCharacter < (_G.MAX_CHARACTER_MACROS or 30)
	else
		return numAccount < (_G.MAX_ACCOUNT_MACROS or 120)
	end
end

function RSMacro.CreateMacro()
	if (not RSConfigDB.IsScanningWithMacro()) then
		return
	end
	
	if (InCombatLockdown()) then
		return
	end
	
	if (not GetMacroInfo(RSConstants.RARESCANNER_MACRO_NAME)) then
		local perChar = RSConfigDB.IsScanningWithMacroPerChar()
		CreateMacro(RSConstants.RARESCANNER_MACRO_NAME, GetFileIDFromPath(RSConstants.RARESCANNER_MACRO_ICON), "", perChar)
		RSLogger:PrintMessage(string.format(AL["ENABLE_SCAN_MACRO_CREATED"], RSConstants.RARESCANNER_MACRO_NAME, string.format("|T%s:14|t", RSConstants.RARESCANNER_MACRO_ICON)))
	end
end

function RSMacro.DeleteMacro()	
	if (not InCombatLockdown()) then
		while (GetMacroInfo(RSConstants.RARESCANNER_MACRO_NAME)) do
			DeleteMacro(RSConstants.RARESCANNER_MACRO_NAME)
		end
	end
end





local function RefreshNpcIDs(mapID)
	lastPlayerMapID = mapID
	
	
	if (not RSMapDB.IsZoneWithoutVignette(mapID)) then
		nearbyNpcIDs = RSNpcDB.GetNpcIDsByMapID(mapID, true)
	
	else
		nearbyNpcIDs = RSNpcDB.GetNpcIDsByMapID(mapID)
	end
end

local function GetNotFilteredNpcName(npcID)
	
	if (RSConfigDB.IsNpcFiltered(npcID) or RSConfigDB.IsNpcFilteredOnlyAlerts(npcID)) then
		return nil
	end
	
	
	if (RSNpcDB.IsDisabledEvent(npcID)) then
		return nil
	end
	
	return RSNpcDB.GetNpcName(npcID)
end

local function IsNpcNearby(npcID, mapID, playerx, playery)
	if (playerx and playery) then
		local npcInfo = RSNpcDB.GetInternalNpcInfoByMapID(npcID, mapID)
		if (not npcInfo) then
			return false
		end
		
		if (npcInfo.overlay) then
			for _, coordinates in ipairs (npcInfo.overlay) do
				local xo, yo = strsplit("-", coordinates)
				local distanceYards = RSUtils.GetDistanceInYards(mapID, playerx, playery, RSUtils.FixCoord(xo), RSUtils.FixCoord(yo))
				if (distanceYards > 0 and distanceYards <= RSConstants.RARESCANNER_MACRO_TARGET_DISTANCE_YARDS) then
					return true
				end
			end
		else
			local distanceYards = RSUtils.GetDistanceInYards(mapID, playerx, playery, npcInfo.x, npcInfo.y)
			if (distanceYards > 0 and distanceYards <= RSConstants.RARESCANNER_MACRO_TARGET_DISTANCE_YARDS) then
				return true
			end
		end
	end
	
	return false
end

local function RefreshMacro(forced)
	if (not RSConfigDB.IsScanningWithMacro()) then
		return
	end
	
	
	if (MacroFrame and MacroFrame:IsVisible()) then
		RSLogger:PrintDebugMessage("No se refresca macro por tener la ventana de macro abierta")
		return
	end
	
	
	if (not GetMacroInfo(RSConstants.RARESCANNER_MACRO_NAME)) then
		if (RSMacro.IsAvailableMacroSlot()) then
			RSMacro.CreateMacro()
		end
		
		
		forced = true
	end
	
	
	local playerMapID = C_Map.GetBestMapForUnit("player")
	if (not playerMapID) then
		return
	end
	
	
	if (forced or not lastPlayerMapID or lastPlayerMapID ~= playerMapID) then
		RefreshNpcIDs(playerMapID)
	
	elseif (not macroTooLong) then
		
		return
	
	elseif (not isMoving) then
		
		return
	
	elseif (lastPlayerX and lastPlayerY) then
		local playerMapPosition = C_Map.GetPlayerMapPosition(playerMapID, "player")
		local playerx, playery
		if (playerMapPosition) then
			playerx, playery = playerMapPosition:GetXY()
		end
		
		if (playerx and playery) then
			local movedYards = RSUtils.GetDistanceInYards(playerMapID, playerx, playery, lastPlayerX, lastPlayerY)
			
			if (movedYards < RSConstants.RARESCANNER_MACRO_UPDATE_NPCS_DISTANCE_YARDS) then
				RSLogger:PrintDebugMessage(string.format("No se refresca macro pues el usuario se ha movido solo [%s yardas]", math.floor(movedYards)))
				return
			end
		end
	
	else
		return
	end
	
	
	macro = nil
	if (RSUtils.GetTableLength(nearbyNpcIDs) > 0) then
		macroTooLong = false
		
		
		for _, npcID in ipairs(nearbyNpcIDs) do
			local npcName = GetNotFilteredNpcName(npcID)
			if (npcName) then
				if (macro) then
	                macro = string.format('%s\n/targetexact %s', macro, npcName)
	            else
	                macro = string.format('/targetexact %s', npcName)
	            end
	            
	            if (#macro > 255) then
	            	macro = nil
	            	macroTooLong = true
	            	break
	            end
	    	end
		end
		
		
		if (macroTooLong) then
			local playerMapPosition = C_Map.GetPlayerMapPosition(playerMapID, "player")
			local playerx, playery
			if (playerMapPosition) then
				playerx, playery = playerMapPosition:GetXY()
			end
			
			if (playerx and playery) then			
				
				lastPlayerX = playerx
				lastPlayerY = playery
				
				for _, npcID in ipairs(nearbyNpcIDs) do
					local npcName = GetNotFilteredNpcName(npcID)
					if (npcName and IsNpcNearby(npcID, playerMapID, playerx, playery)) then
						RSLogger:PrintDebugMessage(string.format("Añadiendo a la macro [%s]", npcName))
						if (macro) then
			                macro = string.format('%s\n/targetexact %s', macro, npcName)
			            else
			                macro = string.format('/targetexact %s', npcName)
			            end
			
						
						if (#macro > 255) then
			                macro = macro:gsub("\n[^\\n]*$", "")
							RSLogger:PrintDebugMessage(string.format("Macro demasiado larga, se recorta [%s]", macro))
			                break
			            end
			    	end
				end
			end
		end
	end
	
	if ((not lastMacroBody and not macro) or (lastMacroBody and macro == lastMacroBody)) then
        
        return
    end
		
	
	if (not InCombatLockdown()) then
		RSLogger:PrintDebugMessage(string.format("Macro actualizada [%s]", macro or ""))
		EditMacro(RSConstants.RARESCANNER_MACRO_NAME, RSConstants.RARESCANNER_MACRO_NAME, nil, macro or "")
		lastMacroBody = macro
	end
end

function RSMacro.UpdateMacro(forced)
	RefreshMacro(forced)
	RSMacro.UpdateGlow()
end







local isGlowing = false

local function IsMacroButton(button)
	if (not button.action) then
		return false
	end
	
	local actionType, macroIndex = GetActionInfo(button.action)
	return actionType == "macro" and macroIndex and GetMacroInfo(macroIndex) == RSConstants.RARESCANNER_MACRO_NAME
end


local glowFrames = {}

local function SetButtonGlow(button, show)
	local glowFrame = glowFrames[button]
	if (show) then
		if (not glowFrame) then
			glowFrame = CreateFrame("Frame", nil, button, "ActionButtonSpellAlertTemplate")
			glowFrame:SetSize(button:GetWidth() * 1.4, button:GetHeight() * 1.4)
			glowFrame:SetPoint("CENTER", button, "CENTER", 0, 0)
			glowFrames[button] = glowFrame
		end
		
		if (not glowFrame:IsShown()) then
			glowFrame:Show()
			glowFrame.ProcStartAnim:Play()
		end
	elseif (glowFrame and glowFrame:IsShown()) then
		glowFrame.ProcStartAnim:Stop()
		glowFrame:Hide()
	end
end

local function RefreshGlowButtons()
	if (not ActionBarButtonEventsFrame) then
		return
	end
	
	ActionBarButtonEventsFrame:ForEachFrame(function(button)
		SetButtonGlow(button, isGlowing and IsMacroButton(button))
	end)
end

local function IsAnyNpcNearby()
	local playerMapID = C_Map.GetBestMapForUnit("player")
	if (not playerMapID or playerMapID ~= lastPlayerMapID or not nearbyNpcIDs) then
		return false
	end
	
	local playerMapPosition = C_Map.GetPlayerMapPosition(playerMapID, "player")
	if (not playerMapPosition) then
		return false
	end
	
	local playerx, playery = playerMapPosition:GetXY()
	for _, npcID in ipairs(nearbyNpcIDs) do
		if (GetNotFilteredNpcName(npcID) and IsNpcNearby(npcID, playerMapID, playerx, playery)) then
			return true
		end
	end
	
	return false
end

function RSMacro.UpdateGlow()
	local show = RSConfigDB.IsScanningWithMacro() and RSConfigDB.IsMacroGlowEnabled() and IsAnyNpcNearby()
	if (show ~= isGlowing) then
		isGlowing = show
		RefreshGlowButtons()
	end
end


local glowEventFrame = CreateFrame("Frame")
glowEventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
glowEventFrame:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
glowEventFrame:SetScript("OnEvent", function()
	
	C_Timer.After(0, RefreshGlowButtons)
end)
