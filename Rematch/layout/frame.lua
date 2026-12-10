local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.frame = RematchFrame
local modules = {}
local showAfterCombat = false
local chromeModules = {"titlebar","toolbar","bottombar","panelTabs","teamTabs"}
local frameFuncEvents = {
    Configure = "REMATCH_UI_CONFIGURE",
    Resize = "REMATCH_UI_RESIZE",
    Update = "REMATCH_UI_UPDATE"
}

function rematch.frame:Register(module)
    assert(type(module)=="string" and rematch[module] and type(rematch[module])=="table","Attempt to register an invalid module: "..tostring(module))
    tinsert(modules,rematch[module])
end

rematch.events:Register(rematch.frame,"PLAYER_LOGIN",function(self)
    rematch.events:Register(self,"PLAYER_ENTERING_WORLD",self.PLAYER_ENTERING_WORLD)
    rematch.events:Register(self,"PET_BATTLE_OPENING_START",self.PET_BATTLE_OPENING_START)
    rematch.events:Register(self,"REMATCH_PETS_LOADED",self.REMATCH_PETS_LOADED)
    rematch.events:Register(self,"PLAYER_LOGOUT",self.PLAYER_LOGOUT)
    self.CloseButton:Hide()
end)

function rematch.frame:OnMouseDown()

    if not rematch.journal:IsActive() and (not settings.LockPosition or IsShiftKeyDown()) then
        self:StartMoving()
    end
end

function rematch.frame:OnMouseUp()

    if not rematch.journal:IsActive() then
        self:StopMovingOrSizing()
        self:SetUserPlaced(false)
        self:SavePosition()
    end
end

function rematch.frame:OnShow()
    rematch.events:Register(self,"PLAYER_TARGET_CHANGED",self.PLAYER_TARGET_CHANGED)
    rematch.events:Register(rematch.frame,"PLAYER_REGEN_DISABLED",rematch.frame.PLAYER_REGEN_DISABLED)
    rematch.events:Register(rematch.frame,"PET_JOURNAL_LIST_UPDATE",rematch.frame.PET_JOURNAL_LIST_UPDATE)

    if not rematch.journal:IsActive() then
        PlaySound(C.SOUND_REMATCH_OPEN)
    end
end

function rematch.frame:OnHide()
    rematch.events:Unregister(self,"PLAYER_TARGET_CHANGED")
    rematch.events:Unregister(rematch.frame,"PLAYER_REGEN_DISABLED")
    rematch.events:Unregister(rematch.frame,"PET_JOURNAL_LIST_UPDATE")
    rematch.utils:HideWidgets()
    rematch.dialog:HideDialog()

    if rematch.sort:ClearStickiedPetIDs() then
        rematch.filters:ForceUpdate()
    end

    rematch.timer:Start(0.1,rematch.teamStrings.CheckForBackup)

    if not rematch.journal:IsActive() then
        PlaySound(C.SOUND_REMATCH_CLOSE)
    end
end

function rematch.frame:Toggle(auto)

    if rematch.frame:IsVisible() then
        if rematch.journal:IsActive() then
            ToggleCollectionsJournal()
        else
            rematch.frame:Hide()
        end
    elseif not InCombatLockdown() then
        rematch.frame:Show()
        rematch.frame:Configure((auto and settings.PreferMinimized) and "0-minimized" or rematch.layout:GetLayout(C.STANDALONE))
    else
        rematch.utils:Write(L["Rematch can't be summoned during combat. Try again later"])
    end
end

RematchToggleWindow = rematch.frame.Toggle

function rematch.frame:ToggleMinimized(layoutName)

    if rematch.journal:IsActive() then
        return
    elseif rematch.layout:GetMode(C.CURRENT)==0 then
        PlaySound(C.SOUND_PANEL_TAB)
        rematch.frame:Configure(layoutName or rematch.layout:GetLayout(C.MAXIMIZED))
    else
        PlaySound(C.SOUND_PANEL_TAB)
        rematch.frame:Configure("0-minimized")
    end
end

function rematch.frame:PLAYER_TARGET_CHANGED()
    local def = rematch.layout:GetDefinition(C.CURRENT)

    if def and def.hasTempTarget then
        local shouldShowTarget = rematch.loadedTargetPanel:ShouldShowTarget()

        if shouldShowTarget and not def.subview then
            rematch.frame:Configure(format("%d-%s-target",def.mode,def.view))
        elseif not shouldShowTarget and def.subview=="target" then
            rematch.frame:Configure(format("%d-%s",def.mode,def.view))
        end
    end
end

function rematch.frame:PLAYER_ENTERING_WORLD()

    if not settings.LockWindow and not rematch.journal:IsActive() then
        self:Hide()
    end
end

local lastNotedTeamID

function rematch.frame:PET_BATTLE_OPENING_START()

    if (not settings.LockWindow or not settings.StayForBattle) and not rematch.journal:IsActive() then
        self:Hide()
    end

    local teamID = settings.currentTeamID

    if teamID and rematch.savedTeams[teamID] and rematch.savedTeams[teamID].notes and settings.ShowNotesInBattle then
        if not settings.ShowNotesOnce or lastNotedTeamID~=teamID then
            rematch.cardManager:ShowCard(rematch.notes,teamID)
        end
    end

    lastNotedTeamID = teamID
end

function rematch.frame:REMATCH_PETS_LOADED()

    if settings.LockWindow and settings.StayOnLogout and not rematch.frame:IsVisible() and settings.WasShownOnLogout then
        self:Toggle()
    end
end

function rematch.frame:PLAYER_LOGOUT()
    settings.WasShownOnLogout = rematch.frame:IsVisible()
end

function rematch.frame:PLAYER_REGEN_DISABLED()

    if rematch.frame:IsVisible() and not rematch.journal:IsActive() then
        rematch.frame:Hide()
        showAfterCombat = true
        rematch.events:Register(rematch.frame,"PLAYER_REGEN_ENABLED",rematch.frame.PLAYER_REGEN_ENABLED)
    end
end

function rematch.frame:PLAYER_REGEN_ENABLED()

    if showAfterCombat then
        showAfterCombat = false
        rematch.events:Unregister(rematch.frame,"PLAYER_REGEN_ENABLED")
        rematch.frame:Toggle()
    end
end

function rematch.frame:PET_JOURNAL_LIST_UPDATE()

    if not rematch.filters:IsAllClear() then
        rematch.filters:ForceUpdate()
    end

    rematch.timer:Start(0,self.Update)
end

local function negotiateLayout(layoutName)
    layoutName = rematch.layout:GetLayout(layoutName)
    local def = rematch.layout:GetDefinition(layoutName)

    if def and def.hasTempTarget then
        local shouldShowTarget = rematch.loadedTargetPanel:ShouldShowTarget()

        if shouldShowTarget and not def.subview then
            layoutName = rematch.layout:GetLayout(format("%d-%s-target",def.mode,def.view))
            def = rematch.layout:GetDefinition(layoutName)
        elseif not shouldShowTarget and def.subview=="target" then
            layoutName = rematch.layout:GetLayout(format("%d-%s",def.mode,def.view))
            def = rematch.layout:GetDefinition(layoutName)
        end
    end

    return layoutName,def
end

local function anchorChrome(layoutName,def)
    local chromeHeight,chromeYOffset

    if def.mode==0 then
        chromeHeight = C.TOOLBAR_HEIGHT + 5
        chromeYOffset = C.TOOLBAR_HEIGHT + 5
        rematch.toolbar:SetPoint("TOPLEFT",rematch.frame.Canvas,"BOTTOMLEFT",0,-2)
        rematch.toolbar:SetPoint("BOTTOMRIGHT",rematch.frame.Canvas,"BOTTOMRIGHT",0,-C.TOOLBAR_HEIGHT-2)
        rematch.bottombar:Hide()
    else
        chromeHeight = C.TOOLBAR_HEIGHT + 2 + C.BOTTOMBAR_HEIGHT + 2
        chromeYOffset = C.BOTTOMBAR_HEIGHT + 2
        rematch.toolbar:SetPoint("TOPLEFT",rematch.frame.Canvas,"TOPLEFT",0,C.TOOLBAR_HEIGHT+2)
        rematch.toolbar:SetPoint("BOTTOMRIGHT",rematch.frame.Canvas,"TOPRIGHT",0,2)
        rematch.bottombar:SetPoint("TOPLEFT",rematch.frame.Canvas,"BOTTOMLEFT",0,-2)
        rematch.bottombar:SetPoint("BOTTOMRIGHT",rematch.frame.Canvas,"BOTTOMRIGHT",0,-C.BOTTOMBAR_HEIGHT-2)
        rematch.bottombar:Show()
    end

    return chromeHeight,chromeYOffset
end

local function applyLayout(layoutName,def)
    rematch.layout:HidePanels(def)
    rematch.frame.Canvas:SetSize(def.width,def.height)

    for _,info in ipairs(def.panels) do
        local panel = rematch.frame[info[1]]

        if panel then
            panel:SetPoint(info[2],rematch.frame[info[3]],info[4],info[5],info[6])
            panel:SetPoint(info[7],rematch.frame[info[8]],info[9],info[10],info[11])
            panel:Show()
        end
    end

    settings.CurrentLayout = def.layoutName

    if rematch.journal:IsActive() then
        settings.JournalLayout = def.layoutName
        settings.LastOpenLayout = def.layoutName
        settings.LastOpenJournal = true
    else
        settings.StandaloneLayout = def.layoutName

        if def.mode~=0 then
            settings.MaximizedLayout = def.layoutName
            settings.LastOpenLayout = def.layoutName
            settings.LastOpenJournal = false
        end
    end
end

local function runFrameFuncs(func,def)

    for _,chrome in ipairs(chromeModules) do
        if rematch[chrome] and type(rematch[chrome][func])=="function" then
            rematch[chrome][func](rematch[chrome])
        end
    end

    for _,module in ipairs(modules) do
        if def.panelsUsed[module] then
            if type(module[func])=="function" then
                module[func](module)
            end
        end
    end

    if frameFuncEvents[func] then
        rematch.events:Fire(frameFuncEvents[func])
    end
end

function rematch.frame:Configure(newLayoutName)
    local layoutName,def = negotiateLayout(newLayoutName)

    if layoutName and def then
        rematch.utils:HideWidgets()
        local chromeHeight,chromeYOffset = anchorChrome(layoutName,def)
        rematch.frame:SetSize(def.width + C.FRAME_LEFT_MARGIN + C.FRAME_RIGHT_MARGIN, def.height + C.FRAME_TOP_MARGIN + C.FRAME_BOTTOM_MARGIN + chromeHeight)
        rematch.frame.Canvas:SetPoint("BOTTOMLEFT",rematch.frame,"BOTTOMLEFT",C.FRAME_LEFT_MARGIN,3+chromeYOffset)
        applyLayout(layoutName,def)
        runFrameFuncs("Configure",def)
        runFrameFuncs("Resize",def)
        runFrameFuncs("Update",def)

        if rematch.journal:IsActive() then
            rematch.frame:ClearAllPoints()
            rematch.frame:SetPoint("BOTTOMLEFT",CollectionsJournal,"BOTTOMLEFT",-1,0)
        else
            rematch.frame:RestorePosition()
            rematch.frame:SetFrameStrata(settings.LowerStrata and "LOW" or "MEDIUM")
        end
    else
        assert(false,"Layout "..(newLayoutName or "nil").." can't resolve to valid layout.")
    end

    rematch.frame:UpdateScale()
    self:EnableMouse(not rematch.journal:IsActive())
end

function rematch.frame:Resize()
    local def = rematch.layout:GetDefinition(C.CURRENT)
    runFrameFuncs("Resize",def)
    runFrameFuncs("Update",def)
end

function rematch.frame:Update()
    local def = rematch.layout:GetDefinition(C.CURRENT)
    runFrameFuncs("Update",def)

    if rematch.petCard:IsVisible() then
        rematch.petCard:Update()
    end
end

function rematch.frame:SavePosition()

    if not self:IsVisible() or not self:GetLeft() or rematch.journal:IsActive() then
        return
    end

    local anchor = settings.Anchor

    if anchor=="BOTTOMLEFT" then
        settings.XPos,settings.YPos = self:GetLeft(),self:GetBottom()
    elseif anchor=="TOPLEFT" then
        settings.XPos,settings.YPos = self:GetLeft(),self:GetTop()
    elseif anchor=="TOP" then
        settings.XPos,settings.YPos = (self:GetCenter()),self:GetTop()
    elseif anchor=="TOPRIGHT" then
        settings.XPos,settings.YPos = self:GetRight(),self:GetTop()
    elseif anchor=="BOTTOMRIGHT" then
        settings.XPos,settings.YPos = self:GetRight(),self:GetBottom()
    elseif anchor=="BOTTOM" then
        settings.XPos,settings.YPos = (self:GetCenter()),self:GetBottom()
    end
end

function rematch.frame:RestorePosition()

    if settings.XPos and settings.YPos then
        self:ClearAllPoints()
        self:SetPoint(settings.Anchor,UIParent,"BOTTOMLEFT",settings.XPos,settings.YPos)
    else
        self:SavePosition()
    end
end

function rematch.frame:ChangeAnchor(anchor)
    assert(anchor=="BOTTOMLEFT" or anchor=="TOPLEFT" or anchor=="TOP" or anchor=="TOPRIGHT" or anchor=="BOTTOMRIGHT" or anchor=="BOTTOM","Anchor "..(anchor or nil).." is invalid.")
    rematch.settings.Anchor = anchor
    rematch.settings.PanelTabAnchor = anchor

    if rematch.frame:IsVisible() and not rematch.journal:IsActive() then
        rematch.frame:SavePosition()
        rematch.frame:Configure(C.CURRENT)
    end
end

function rematch.frame:UpdateScale()

    if settings.CustomScale and not rematch.journal:IsActive() then
        local scale = max(50,min(tonumber(settings.CustomScaleValue) or 100,200))/100
        rematch.frame:SetScale(scale)
    else
        rematch.frame:SetScale(1)
    end

    if rematch.frame:IsVisible() then
        rematch.frame:SavePosition()
    end
end
