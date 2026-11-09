
local addonName, addonTable = ...

local ICON_SIZE = 48            
local ICON_SPACING = 10         
local MAX_ICONS = 5             
local ONLY_FOREIGN_DEBUFFS = true 
local SHOW_STACKS = true        
local SHOW_DISPEL_BORDER = true 
local SHOW_SPELL_NAME = true    
local REQUIRE_PLAYER_TANK = true 

local JUNK_SPELL_IDS = {    [57723] = true,  
    [80354] = true,  
    [57724] = true,  
    [390435] = true, 
    [264689] = true, 
    [160455] = true, 
    [95809] = true,  
    [124255] = true, 
    [71041] = true,  
    [206151] = true,  
}

local container
local HostFrame 
local HOST_BASE_SIZE = 55 
local MIN_SIZE_STEP = -2 
local MAX_SIZE_STEP = 9  
local coTankSizeStep = tonumber((DiGuaTimelineAudioHelper or {}).coTankSize) or 0
if coTankSizeStep < MIN_SIZE_STEP then coTankSizeStep = MIN_SIZE_STEP
elseif coTankSizeStep > MAX_SIZE_STEP then coTankSizeStep = MAX_SIZE_STEP end

local function SizeFactor()
    return 1 + coTankSizeStep * 0.1 
end

local function ApplyCoTankSize()
    local factor = SizeFactor()
    if container then
        container:SetScale(factor)
    end
    if HostFrame then
        HostFrame:SetSize(HOST_BASE_SIZE * factor, HOST_BASE_SIZE * factor)
    end
end

function addonTable.SetCoTankAuraSize(step)
    step = tonumber(step) or 0
    if step < MIN_SIZE_STEP then step = MIN_SIZE_STEP
    elseif step > MAX_SIZE_STEP then step = MAX_SIZE_STEP end
    coTankSizeStep = math.floor(step + 0.5)
    ApplyCoTankSize()
end

local growLeft = false

local function ApplyCoTankLayout()
    local c = container
    if not c then return end
    local fd = AnchorUtil and AnchorUtil.FlowDirection
    if not fd then return end

    pcall(c.ClearAllPoints, c)
    if growLeft then
        pcall(c.SetPoint, c, "RIGHT", HostFrame, "RIGHT", 0, 0)
        pcall(c.SetFlowLayoutGrowthDirection, c, fd.Left, fd.Down)
        pcall(c.SetFlowLayoutAnchorPoint, c, "TOPRIGHT")
    else
        pcall(c.SetPoint, c, "LEFT", HostFrame, "LEFT", 0, 0)
        pcall(c.SetFlowLayoutGrowthDirection, c, fd.Right, fd.Down)
        pcall(c.SetFlowLayoutAnchorPoint, c, "TOPLEFT")
    end
    if c.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
end

function addonTable.SetCoTankGrowLeft(enabled)
    growLeft = enabled and true or false
    if DiGuaTimelineAudioHelper then DiGuaTimelineAudioHelper.coTankGrowLeft = growLeft end
    ApplyCoTankLayout()
end

HostFrame = CreateFrame("Frame", nil, UIParent)
HostFrame:SetSize(HOST_BASE_SIZE, HOST_BASE_SIZE) 
HostFrame:SetPoint("CENTER", UIParent, "CENTER", -400, 350) 

HostFrame:EnableMouse(false)
HostFrame:SetMovable(false)
HostFrame:SetClampedToScreen(true)

HostFrame.bg = HostFrame:CreateTexture(nil, "BACKGROUND")
HostFrame.bg:SetAllPoints(HostFrame)
HostFrame.bg:SetColorTexture(0, 1, 0, 0.4)
HostFrame.bg:Hide() 

HostFrame.text = HostFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
HostFrame.text:SetPoint("CENTER", HostFrame, "CENTER", 0, 0)
HostFrame.text:SetText("副坦\n减益")
HostFrame.text:SetTextColor(1, 1, 1, 0.9)
HostFrame.text:SetJustifyH("CENTER")
HostFrame.text:SetSpacing(2)
HostFrame.text:Hide()

local lastUnit 

local function Warn(msg)
    print("|cffff4444[DiGua/副坦]|r " .. tostring(msg))
end

local function Try(what, fn)
    local ok, err = pcall(fn)
    if not ok then
        Warn("✘ " .. what .. " → " .. tostring(err))
    end
    return ok
end

local function IsAuraContainerAvailable()
    return type(AuraContainerSortMethod) == "table"
        and type(AuraContainerSortDirection) == "table"
        and type(AnchorUtil) == "table"
        and type(AnchorUtil.FlowDirection) == "table"
end

local function BuildContainer()
    if container then return container end
    if not IsAuraContainerAvailable() then
        Warn("客户端不支持 AuraContainer（12.1 才有）→ 功能跳过")
        return nil
    end

    local ok, c = pcall(CreateFrame, "AuraContainer", nil, HostFrame, "CustomAuraContainerTemplate")
    if not ok or not c then
        Warn("CreateFrame(AuraContainer) 失败 → " .. tostring(c))
        return nil
    end
    c:Hide()

    local opts = {
        initializeFrame = function(button)
            local okInit, errInit = pcall(function()
                button:EnableMouse(false)
                button:SetSize(ICON_SIZE, ICON_SIZE)

                local icon = button:CreateTexture(nil, "BACKGROUND")
                icon:SetAllPoints(button)
                icon:SetTexCoord(0.07, 0.93, 0.07, 0.93) 
                button:SetIcon(icon)

                local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
                cd:SetAllPoints(button)
                cd:SetDrawEdge(false)
                cd:SetReverse(true)
                button:SetDurationCooldown(cd)

                if SHOW_DISPEL_BORDER then
                    local borderHost = CreateFrame("Frame", nil, button)
                    borderHost:SetAllPoints(button)
                    borderHost:SetFrameLevel(button:GetFrameLevel() + 4)
                    local border = borderHost:CreateTexture(nil, "OVERLAY")
                    border:SetPoint("TOPLEFT", borderHost, "TOPLEFT", -9, 9)
                    border:SetPoint("BOTTOMRIGHT", borderHost, "BOTTOMRIGHT", 9, -9)
                    local style = Enum.CustomAuraButtonDispelTypeTextureStyle
                    pcall(button.AddDispelTypeTexture, button, border, {
                        style = style and style.BorderWithIcon or nil,
                        showWhenHarmful = true,
                        showWhenHelpful = false,
                    })
                end

                if SHOW_STACKS then
                    local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
                    count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
                    count:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
                    count:SetTextColor(1, 0.9, 0.6, 1)
                    button:SetApplicationCount(count)
                end

                if SHOW_SPELL_NAME then
                    local name = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    name:SetFont(STANDARD_TEXT_FONT, 11)
                    name:SetPoint("TOP", button, "BOTTOM", 0, -3)
                    name:SetWidth(ICON_SIZE + 24)
                    name:SetWordWrap(false)
                    name:SetTextColor(1, 1, 1)
                    button:SetSpellName(name)
                end
            end)
            if not okInit then Warn("initializeFrame 内部出错 → " .. tostring(errInit)) end
        end,
        maxFrameCount = MAX_ICONS,
        sortMethod = AuraContainerSortMethod.Expiration,
        sortDirection = AuraContainerSortDirection.Normal,
    }

    Try("AddAuraGroup(debuffs, HARMFUL)", function() c:AddAuraGroup("debuffs", "HARMFUL", opts) end)

    local filters = { excludeSpellIDs = JUNK_SPELL_IDS }
    if ONLY_FOREIGN_DEBUFFS then
        filters.isFromPlayerOrPlayerPet = false
    end
    Try("SetAuraGroupCandidateFilters(debuffs)", function() c:SetAuraGroupCandidateFilters("debuffs", filters) end)

    Try("SetAuraGroupMaxFrameCount(debuffs, " .. MAX_ICONS .. ")", function()
        c:SetAuraGroupMaxFrameCount("debuffs", MAX_ICONS)
    end)
    Try("SetAuraGroupSortMethod(debuffs)", function()
        c:SetAuraGroupSortMethod("debuffs",
            AuraContainerSortMethod.Expiration, AuraContainerSortDirection.Normal)
    end)

    Try("SetFlowLayoutPadding(4,4,4,4)", function() c:SetFlowLayoutPadding(4, 4, 4, 4) end)
    Try("SetFlowLayoutMaximumLineSize", function()
        c:SetFlowLayoutMaximumLineSize(MAX_ICONS * (ICON_SIZE + ICON_SPACING))
    end)
    Try("SetAuraGroupLayout(debuffs)", function()
        c:SetAuraGroupLayout("debuffs", { elementSpacing = ICON_SPACING, lineSpacing = ICON_SPACING })
    end)

    container = c
    ApplyCoTankSize() 
    ApplyCoTankLayout() 
    return c
end


local function FindCoTankUnit()
    if not IsInGroup() then return nil end
    if REQUIRE_PLAYER_TANK and UnitGroupRolesAssigned("player") ~= "TANK" then return nil end

    local prefix, count
    if IsInRaid() then
        prefix, count = "raid", GetNumGroupMembers()
    else
        prefix, count = "party", GetNumGroupMembers() - 1
    end

    for i = 1, count do
        local unit = prefix .. i
        if UnitExists(unit)
            and not UnitIsUnit("player", unit)
            and UnitGroupRolesAssigned(unit) == "TANK" then
            return unit
        end
    end
    return nil
end

local pendingCoTankRefresh = false
local CoTankRegenFrame = CreateFrame("Frame")
CoTankRegenFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if pendingCoTankRefresh then
        pendingCoTankRefresh = false
        addonTable.UpdateRaidTankAuras()
    end
end)

local function HideContainer()
    if container then
        container:SetEnabled(false)
        container:Hide()
    end
    lastUnit = nil
end

function addonTable.UpdateRaidTankAuras()
    if InCombatLockdown() then
        pendingCoTankRefresh = true
        CoTankRegenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end

    coTankSizeStep = tonumber((DiGuaTimelineAudioHelper or {}).coTankSize) or coTankSizeStep
    growLeft = (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.coTankGrowLeft) and true or false

    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.coTankAuraEnabled) then
        HideContainer()
        return
    end

    local unit = FindCoTankUnit()
    if not unit then
        HideContainer()
        return
    end

    local c = BuildContainer()
    if not c then return end

    if unit ~= lastUnit then
        Try("SetUnit(" .. unit .. ")", function() c:SetUnit(unit) end)
        lastUnit = unit
    end

    ApplyCoTankSize()

    c:Show()
    c:SetEnabled(true)
    if c.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
end

function addonTable.RefreshAnchorState(isConsoleShown)
    if not DiGuaTimelineAudioHelper then return end

    if addonTable.SetCenterCountdownDragEnabled then
        addonTable.SetCenterCountdownDragEnabled(isConsoleShown)
    end

    if isConsoleShown and DiGuaTimelineAudioHelper.coTankAuraEnabled then
        HostFrame.bg:Show()
        HostFrame.text:Show()
        HostFrame:EnableMouse(true)
        HostFrame:SetMovable(true)
    else
        HostFrame.bg:Hide()
        HostFrame.text:Hide()
        HostFrame:EnableMouse(false)
        HostFrame:SetMovable(false)
    end
end

HostFrame:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.isMoving = true
    end
end)

HostFrame:SetScript("OnMouseUp", function(self, button)
    if self.isMoving then
        self:StopMovingOrSizing()
        self.isMoving = false

        local xOfs, yOfs = addonTable.NormalizeFrameToUIParentCenter(self)

        if DiGuaTimelineAudioHelper then
            DiGuaTimelineAudioHelper.coTankX = xOfs
            DiGuaTimelineAudioHelper.coTankY = yOfs
            print(string.format("|cff00ff00[DiGua]|r 副坦减益新位置已保存 (X: %d, Y: %d)", xOfs, yOfs))
        end
    end
end)

local EventListener = CreateFrame("Frame")
EventListener:RegisterEvent("PLAYER_LOGIN")
EventListener:RegisterEvent("GROUP_ROSTER_UPDATE")   
EventListener:RegisterEvent("PLAYER_ROLES_ASSIGNED") 
EventListener:RegisterEvent("ZONE_CHANGED_NEW_AREA")
EventListener:RegisterEvent("PLAYER_ENTERING_WORLD") 

EventListener:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.coTankX and DiGuaTimelineAudioHelper.coTankY then
            HostFrame:ClearAllPoints()
            HostFrame:SetPoint("CENTER", UIParent, "CENTER",
                DiGuaTimelineAudioHelper.coTankX, DiGuaTimelineAudioHelper.coTankY)
        end

        if addonTable.RefreshAnchorState then
            local isConsoleShown = DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown() or false
            addonTable.RefreshAnchorState(isConsoleShown)
        end

        addonTable.UpdateRaidTankAuras()
    else
        addonTable.UpdateRaidTankAuras()
    end
end)
