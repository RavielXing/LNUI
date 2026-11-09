
local addonName, addonTable = ...

local container
local HostFrame 
local HOST_BASE_SIZE = 55 
local MIN_SIZE_STEP = -2
local MAX_SIZE_STEP = 9
local sizeStep = 0
local function SizeFactor()
    return 1 + sizeStep * 0.1 
end
local function ApplyDebuffSize()
    local factor = SizeFactor()
    if container then container:SetScale(factor) end
    if HostFrame then HostFrame:SetSize(HOST_BASE_SIZE * factor, HOST_BASE_SIZE * factor) end
end

local growLeft = false

local function ApplyDebuffLayout()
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

HostFrame = CreateFrame("Frame", nil, UIParent)
HostFrame:SetSize(HOST_BASE_SIZE, HOST_BASE_SIZE)
HostFrame:SetPoint("CENTER", UIParent, "CENTER", 150, 60)
HostFrame:EnableMouse(false)
HostFrame:SetMovable(false)
HostFrame:SetClampedToScreen(true)

HostFrame.bg = HostFrame:CreateTexture(nil, "BACKGROUND")
HostFrame.bg:SetAllPoints(HostFrame)
HostFrame.bg:SetColorTexture(0.8, 0.3, 0.6, 0.4) 
HostFrame.bg:Hide()

HostFrame.text = HostFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
HostFrame.text:SetPoint("CENTER", HostFrame, "CENTER", 0, 0)
HostFrame.text:SetText("玩家减益\n图标")
HostFrame.text:SetTextColor(1, 1, 1, 0.9)
HostFrame.text:SetJustifyH("CENTER")
HostFrame.text:SetSpacing(2)
HostFrame.text:Hide()

local function IsAuraContainerAvailable()
    return type(AuraContainerSortMethod) == "table"
        and type(AuraContainerSortDirection) == "table"
        and type(AnchorUtil) == "table"
        and type(AnchorUtil.FlowDirection) == "table"
end

local function BuildContainer()
    if container then return container end
    if not IsAuraContainerAvailable() then return nil end

    local ok, c = pcall(CreateFrame, "AuraContainer", nil, HostFrame, "CustomAuraContainerTemplate")
    if not ok or not c then return nil end
    c:Hide()

    c:SetPoint("LEFT", HostFrame, "LEFT", 0, 0)

    local ICON_SIZE = 48
    local opts = {
        initializeFrame = function(button)
            button:SetSize(ICON_SIZE, ICON_SIZE)

            button:EnableMouse(false)

            local icon = button:CreateTexture(nil, "BACKGROUND")
            icon:SetAllPoints(button)
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            button:SetIcon(icon)

            local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
            cd:SetAllPoints(button)
            cd:SetDrawEdge(false)
            button:SetDurationCooldown(cd)
            cd:SetReverse(true)

            local borderHost = CreateFrame("Frame", nil, button)
            borderHost:SetAllPoints(button)
            borderHost:SetFrameLevel(cd:GetFrameLevel() + 2)
            local border = borderHost:CreateTexture(nil, "OVERLAY")
            border:SetPoint("TOPLEFT", borderHost, "TOPLEFT", -9, 9)
            border:SetPoint("BOTTOMRIGHT", borderHost, "BOTTOMRIGHT", 9, -9)

            local style = Enum.CustomAuraButtonDispelTypeTextureStyle
            pcall(button.AddDispelTypeTexture, button, border, {
                style = style and style.BorderWithIcon or nil,
                showWhenHarmful = true,
                showWhenHelpful = false,
            })

            local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
            count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
            count:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
            count:SetTextColor(1, 0.9, 0.6, 1)
            button:SetApplicationCount(count)

            local name = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            name:SetFont(STANDARD_TEXT_FONT, 11)
            name:SetPoint("TOP", button, "BOTTOM", 0, -3)
            name:SetWidth(ICON_SIZE + 24)
            name:SetWordWrap(false)
            name:SetTextColor(1, 1, 1) 
            button:SetSpellName(name)
        end,
        maxFrameCount = math.huge,
        sortMethod = AuraContainerSortMethod.Expiration,
        sortDirection = AuraContainerSortDirection.Normal,
    }

    c:AddAuraGroup("debuffs", "HARMFUL", opts)
    c:SetUnit("player")

    c:SetAuraGroupCandidateFilters("debuffs", { isFromPlayerOrPlayerPet = false })

    local maxCount = 3
    c:SetAuraGroupMaxFrameCount("debuffs", maxCount)
    c:SetAuraGroupSortMethod("debuffs",
        AuraContainerSortMethod.Expiration, AuraContainerSortDirection.Normal)

    pcall(c.SetFlowLayoutPadding, c, 4, 4, 4, 4)
    pcall(c.SetFlowLayoutMaximumLineSize, c, maxCount * (ICON_SIZE + 9))
    pcall(c.SetAuraGroupLayout, c, "debuffs", { elementSpacing = 9, lineSpacing = 9 })

    container = c
    c:SetScale(SizeFactor()) 
    ApplyDebuffLayout() 
    return c
end

HostFrame:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.isMoving = true
    end
end)

HostFrame:SetScript("OnMouseUp", function(self)
    if self.isMoving then
        self:StopMovingOrSizing()
        self.isMoving = false
        local xOfs, yOfs = addonTable.NormalizeFrameToUIParentCenter(self)
        if DiGuaTimelineAudioHelper then
            DiGuaTimelineAudioHelper.playerDebuffX = xOfs
            DiGuaTimelineAudioHelper.playerDebuffY = yOfs
            print(string.format("|cff00ff00[DiGua]|r 玩家减益新位置已保存 (X: %d, Y: %d)", xOfs, yOfs))
        end
    end
end)

function addonTable.RefreshPlayerDebuffAnchor(isConsoleShown)
    if not DiGuaTimelineAudioHelper then return end
    if isConsoleShown and DiGuaTimelineAudioHelper.playerDebuffEnabled then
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

function addonTable.SetPlayerDebuffEnabled(enabled)
    if enabled then
        local c = BuildContainer()
        if c then
            c:SetEnabled(true)
            c:Show()
        end
    elseif container then
        container:SetEnabled(false)
        container:Hide()
    end
    local shown = DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown() or false
    addonTable.RefreshPlayerDebuffAnchor(shown)
end

function addonTable.SetPlayerDebuffSize(step)
    step = tonumber(step) or 0
    if step < MIN_SIZE_STEP then step = MIN_SIZE_STEP
    elseif step > MAX_SIZE_STEP then step = MAX_SIZE_STEP end
    if DiGuaTimelineAudioHelper then DiGuaTimelineAudioHelper.playerDebuffSize = step end
    sizeStep = step
    ApplyDebuffSize()
end

function addonTable.SetPlayerDebuffGrowLeft(enabled)
    growLeft = enabled and true or false
    if DiGuaTimelineAudioHelper then DiGuaTimelineAudioHelper.playerDebuffGrowLeft = growLeft end
    ApplyDebuffLayout()
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterUnitEvent("UNIT_AURA", "player")

f:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_LOGIN" then
        if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.playerDebuffX and DiGuaTimelineAudioHelper.playerDebuffY then
            HostFrame:ClearAllPoints()
            HostFrame:SetPoint("CENTER", UIParent, "CENTER",
                DiGuaTimelineAudioHelper.playerDebuffX, DiGuaTimelineAudioHelper.playerDebuffY)
        end
        if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.playerDebuffSize then
            sizeStep = tonumber(DiGuaTimelineAudioHelper.playerDebuffSize) or 0
            if sizeStep < MIN_SIZE_STEP then sizeStep = MIN_SIZE_STEP
            elseif sizeStep > MAX_SIZE_STEP then sizeStep = MAX_SIZE_STEP end
        end
        if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.playerDebuffGrowLeft ~= nil then
            growLeft = DiGuaTimelineAudioHelper.playerDebuffGrowLeft and true or false
        end
        addonTable.SetPlayerDebuffEnabled(DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.playerDebuffEnabled)
    elseif event == "UNIT_AURA" and unit == "player" then
        if container and container:IsShown() then
            pcall(container.UpdateAllAuras, container)
        end
    end
end)
