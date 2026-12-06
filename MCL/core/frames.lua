local MCL, MCLcore = ...;

local MCL_Load = MCLcore.Main;

MCLcore.Frames = {};
local MCL_frames = MCLcore.Frames;

MCLcore.TabTable = {}
MCLcore.statusBarFrames  = {}

local C = MCLcore.C
local COLORS = C.COLORS
local Surface = C.Surface
local ApplyType = C.ApplyType

MCLcore.nav_width = 180
local nav_width = MCLcore.nav_width


local main_frame_width = 900
local main_frame_height = 600















local NAV_TOP_OFFSET = 70   
local NAV_BOTTOM_PAD = 12
local NAV_GRID_GAP   = 10   

local NAV_FULL = { itemH = C.DIMS.NAV_ITEM_H, gap = C.DIMS.NAV_ITEM_GAP, iconSize = 36, iconPad = 8 }


local NAV_MIN  = { itemH = 20, gap = 1, iconSize = 24, iconPad = 3 }

local function NavRequiredHeight(m, itemCount, gridRows)
    return itemCount * (m.itemH + m.gap)
         + gridRows * (m.iconSize + m.iconPad)
         + (gridRows > 0 and NAV_GRID_GAP or 0)
end




local function NavMetricsFor(itemH, columns, gridRows)
    local span = NAV_FULL.itemH - NAV_MIN.itemH
    local t = (span > 0) and ((NAV_FULL.itemH - itemH) / span) or 0
    local function lerp(a, b) return math.floor(a + (b - a) * t + 0.5) end
    local m = {
        itemH    = itemH,
        gap      = lerp(NAV_FULL.gap,      NAV_MIN.gap),
        iconSize = lerp(NAV_FULL.iconSize, NAV_MIN.iconSize),
        iconPad  = lerp(NAV_FULL.iconPad,  NAV_MIN.iconPad),
        gridCols = columns,
        gridRows = gridRows,
    }
    m.stride = m.itemH + m.gap
    return m
end

function MCL_frames:ComputeNavMetrics(itemCount, expansionCount)
    local _, frameHeight = MCL_frames:GetCurrentFrameDimensions()
    local available = (frameHeight or 600) - NAV_TOP_OFFSET - NAV_BOTTOM_PAD
    expansionCount = expansionCount or 0

    
    local function bestFor(columns)
        local gridRows = math.ceil(expansionCount / columns)
        for itemH = NAV_FULL.itemH, NAV_MIN.itemH, -1 do
            local m = NavMetricsFor(itemH, columns, gridRows)
            if available <= 0 or NavRequiredHeight(m, itemCount, gridRows) <= available then
                return m
            end
        end
        return nil
    end

    
    
    
    
    local NAV_COMFORT_H = 26
    local best = bestFor(3)
    if not best or best.itemH < NAV_COMFORT_H then
        local wide = bestFor(4)
        if wide and (not best or wide.itemH > best.itemH) then
            best = wide
        end
    end

    
    
    if not best then
        best = NavMetricsFor(NAV_MIN.itemH, 4, math.ceil(expansionCount / 4))
    end
    return best
end


local SORT_MODES


local function ResolveMountSortInfo(mountId)
    local mount_Id = MCLcore.Function and MCLcore.Function.GetMountID and MCLcore.Function:GetMountID(mountId)
    if not mount_Id or mount_Id <= 0 then
        return tostring(mountId), false
    end
    local mountName = C_MountJournal.GetMountInfoByID(mount_Id)
    local collected = IsMountCollected(mount_Id)
    return mountName or tostring(mountId), collected or false
end


local function SortMountList(list, mode)
    if not mode or mode == "default" or not list or #list < 2 then return end
    
    local cache = {}
    for i, id in ipairs(list) do
        local name, collected = ResolveMountSortInfo(id)
        cache[i] = { idx = i, name = name, collected = collected }
    end
    table.sort(cache, function(a, b)
        if mode == "name_asc" then
            return a.name < b.name
        elseif mode == "name_desc" then
            return a.name > b.name
        elseif mode == "collected" then
            if a.collected ~= b.collected then return a.collected end
            return a.name < b.name
        elseif mode == "uncollected" then
            if a.collected ~= b.collected then return not a.collected end
            return a.name < b.name
        end
        return a.idx < b.idx
    end)
    
    local sorted = {}
    for _, entry in ipairs(cache) do
        table.insert(sorted, list[entry.idx])
    end
    for i, v in ipairs(sorted) do
        list[i] = v
    end
end

local r,g,b,a

local L = MCLcore.L

SORT_MODES = {
    { key = "default",     label = L["Default"] },
    { key = "name_asc",    label = L["Name A-Z"] },
    { key = "name_desc",   label = L["Name Z-A"] },
    { key = "collected",   label = L["Collected First"] },
    { key = "uncollected", label = L["Uncollected First"] },
}





local function ReleaseFrameChildren(frame)
    if not frame then return end
    local children = {frame:GetChildren()}
    for _, child in ipairs(children) do
        ReleaseFrameChildren(child) 
        
        
        if MCLcore.Anim then
            MCLcore.Anim:Release(child)
        end
        child:Hide()
        child:ClearAllPoints()
        
        
        for _, script in ipairs({"OnClick","OnEnter","OnLeave","OnMouseDown","OnMouseUp"}) do
            pcall(child.SetScript, child, script, nil)
        end
        child:SetParent(nil)
    end
end


local function ThrottledFrameCreation(categoryData, callback)
    if not categoryData or type(categoryData) ~= "table" then
        return
    end
    
    
    local dataArray = {}
    for k, v in pairs(categoryData) do
        if type(v) == "table" then
            table.insert(dataArray, {key = k, data = v})
        end
    end
    
    if #dataArray == 0 then
        return
    end
    
    local index = 1
    local batchSize = 5  
    local batchDelay = 0.02  
    
    local function processNextBatch()
        local processed = 0
        while index <= #dataArray and processed < batchSize do
            local success, error = pcall(callback, dataArray[index].key, dataArray[index].data)
            if not success then
                print("MCL Error processing category:", error)
            end
            index = index + 1
            processed = processed + 1
        end
        
        if index <= #dataArray then
            C_Timer.After(batchDelay, processNextBatch)
        end
    end
    
    processNextBatch()
end











local function MountHoverBorder()
    return MCL_COLORS.BORDER_HOVER or MCL_COLORS.BORDER_ACCENT_BRIGHT
end

local function AttachMountHover(backdropFrame, mountFrame)
    
    
    mountFrame:SetScript("OnEnter", function()
        backdropFrame:SetBackdropBorderColor(unpack(MountHoverBorder()))
    end)

    mountFrame:SetScript("OnLeave", function()
        local rest = backdropFrame.restBorder or { 0.27, 0.28, 0.34, 0.6 }
        backdropFrame:SetBackdropBorderColor(unpack(rest))
    end)
end


local function ThrottledMountCreation(mountList, categoryFrame, config, callback)
    
    local function isDebugCategory()
        if not (MCL_SETTINGS and MCL_SETTINGS.debugRender) then
            return false
        end
        local name = tostring(config and config.categoryName or ""):lower()
        return (name == "quest" or name == "dungeon drop" or name == "dungeondrop" or name == "dungeon")
    end

    local debugCategory = isDebugCategory()
    if debugCategory then
        print(string.format("MCL DEBUG: Rendering category '%s' (%s mounts in data)", tostring(config and config.categoryName or "?"), tostring(mountList and #mountList or 0)))
    end

    if not mountList or #mountList == 0 then
        if callback then callback() end
        return
    end
    
    
    if not categoryFrame or not config then
        print("MCL Error: Invalid parameters passed to ThrottledMountCreation")
        if callback then callback() end
        return
    end
    
    
    local requiredConfigFields = {"maxDisplayMounts", "mountsPerRow", "mountSize", "actualSpacing", "rowSpacing", "mountStartX", "mountStartY"}
    for _, field in ipairs(requiredConfigFields) do
        if not config[field] then
            print("MCL Error: Missing config field: " .. field)
            if callback then callback() end
            return
        end
    end
    
    local index = 1
    local displayedIndex = 0
    local batchSize = 20  
    local batchDelay = 0.05  
    local processedCount = 0
    local maxMounts = 2000  
    
    local function processNextBatch()
        local processed = 0
        local startIndex = index
        
        while index <= #mountList and processed < batchSize and processedCount < maxMounts do
            local mountId = mountList[index]
            local shouldProcess = true
            local skipReason = nil
            
            
            if not mountId or (type(mountId) ~= "number" and type(mountId) ~= "string") then
                print("MCL Warning: Invalid mount ID at index " .. index .. ": " .. tostring(mountId))
                shouldProcess = false
                skipReason = "invalid mountId type"
            end
            
            local mount_Id = nil
            if shouldProcess then
                mount_Id = MCLcore.Function and MCLcore.Function.GetMountID and MCLcore.Function:GetMountID(mountId)
                
                
                if not mount_Id or type(mount_Id) ~= "number" or mount_Id <= 0 then
                    shouldProcess = false
                    skipReason = "GetMountID returned nil/invalid"
                end
            end
            
            if shouldProcess then
                
                local allowed = false
                if MCLcore.Function and MCLcore.Function.IsMountFactionSpecific then
                    local faction, faction_specific = MCLcore.Function.IsMountFactionSpecific(mountId)
                    local playerFaction = UnitFactionGroup("player")
                    if faction_specific == false then
                        allowed = true
                    elseif faction_specific == true then
                        if faction == 0 then faction = "Horde" elseif faction == 1 then faction = "Alliance" end
                        allowed = (faction == playerFaction)
                    end
                else
                    allowed = true  
                end
                
                if allowed and not (mount_Id and MCL_SETTINGS.hideCollectedMounts and IsMountCollected(mount_Id)) then
                displayedIndex = displayedIndex + 1
                if displayedIndex <= config.maxDisplayMounts then
                    if debugCategory then
                        local collected = (mount_Id and IsMountCollected(mount_Id)) and "collected" or "uncollected"
                        print(string.format(
                            "MCL DEBUG: show mountId=%s -> mountID=%s (%s) [%d/%d]",
                            tostring(mountId),
                            tostring(mount_Id),
                            collected,
                            displayedIndex,
                            config.maxDisplayMounts
                        ))
                    end
                    
                    local success, error = pcall(function()
                        local col = ((displayedIndex-1) % config.mountsPerRow)
                        local row = math.floor((displayedIndex-1) / config.mountsPerRow)
                        
                        local iconX = config.mountStartX + col * (config.mountSize + config.actualSpacing)
                        local iconY = config.mountStartY - row * (config.mountSize + config.rowSpacing)
                        
                        
                        local backdropSize = config.mountSize + 2
                        local backdropFrame = CreateFrame("Frame", nil, categoryFrame, "BackdropTemplate")
                        backdropFrame:SetSize(backdropSize, backdropSize)
                        backdropFrame:SetPoint("TOPLEFT", categoryFrame, "TOPLEFT", iconX - 1, iconY + 1)
                        backdropFrame.mountID = mountId
                        
                        
                        
                        backdropFrame.__mclRevealIndex = displayedIndex
                        
                        
                        local mountFrame = CreateFrame("Button", nil, backdropFrame)
                        mountFrame:SetSize(config.mountSize, config.mountSize)
                        mountFrame:SetPoint("CENTER", backdropFrame, "CENTER", 0, 0)
                        mountFrame.mountID = mountId
                        mountFrame.category = config.categoryName
                        mountFrame.section = config.sectionName
                        
                        
                        if mount_Id and type(mount_Id) == "number" and mount_Id > 0 then
                            local mountName, spellID, icon = C_MountJournal.GetMountInfoByID(mount_Id)
                            if icon then
                                mountFrame.tex = mountFrame:CreateTexture(nil, "ARTWORK")
                                mountFrame.tex:SetAllPoints(mountFrame)
                                mountFrame.tex:SetTexture(icon)
                                
                                mountFrame.pin = mountFrame:CreateTexture(nil, "OVERLAY")
                                mountFrame.pin:SetWidth(16)
                                mountFrame.pin:SetHeight(16)
                                mountFrame.pin:SetTexture("Interface\\AddOns\\MCL\\icons\\pin.blp")
                                mountFrame.pin:SetPoint("TOPRIGHT", mountFrame, "TOPRIGHT", 6, 6)
                                
                                local pin_check = MCLcore.Function and MCLcore.Function.CheckIfPinned and MCLcore.Function:CheckIfPinned("m"..mount_Id)
                                mountFrame.pin:SetAlpha(pin_check and 1 or 0)
                                
                                backdropFrame:SetBackdrop({
                                    bgFile = "Interface\\Buttons\\WHITE8x8",
                                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                                    edgeSize = MCL_PixelEdge(backdropFrame)
                                })

                                local collected = IsMountCollected(mount_Id)
                                backdropFrame.collected = collected
                                if collected then
                                    mountFrame.tex:SetVertexColor(unpack(MCL_COLORS.TINT_NONE))
                                    backdropFrame.restBg     = { 0.12, 0.18, 0.12, 0.5 }
                                    backdropFrame.restBorder = { 0.25, 0.65, 0.25, 0.8 }
                                else
                                    
                                    
                                    
                                    mountFrame.tex:SetDesaturated(true)
                                    mountFrame.tex:SetVertexColor(MCL_SHADE("TINT_DIM", 0.85))
                                    backdropFrame.restBg     = { 0.078, 0.082, 0.098, 0.5 }
                                    backdropFrame.restBorder = { 0.27, 0.28, 0.34, 0.6 }
                                end
                                backdropFrame:SetBackdropColor(unpack(backdropFrame.restBg))
                                backdropFrame:SetBackdropBorderColor(unpack(backdropFrame.restBorder))

                                
                                
                                
                                
                                
                                AttachMountHover(backdropFrame, mountFrame)

                                if MCLcore.Function and MCLcore.Function.LinkMountItem then
                                    MCLcore.Function:LinkMountItem(mountId, mountFrame, false, false)
                                end
                            end
                        end
                    end)
                    
                    if not success then
                        print("MCL Error creating mount frame for ID " .. tostring(mountId) .. ": " .. tostring(error))
                    end
                end
            end
            end 

                if debugCategory and (not shouldProcess) then
                    print(string.format(
                        "MCL DEBUG: skip mountId=%s (reason=%s)",
                        tostring(mountId),
                        tostring(skipReason or "filtered")
                    ))
                end
            
            index = index + 1
            processed = processed + 1
            processedCount = processedCount + 1
        end
        
        
        if processedCount >= maxMounts then
            print("MCL Warning: Reached maximum mount processing limit (" .. maxMounts .. "), stopping to prevent performance issues")
            if callback then callback() end
            return
        end
        
        
        if index <= #mountList then
            C_Timer.After(batchDelay, processNextBatch)
        else
            
            if callback then callback() end
        end
    end
    
    processNextBatch()
end















local NAV_TOKENS = {
    normal   = { bg = "SURFACE_RAISED",   border = "BORDER_SUBTLE", text = "TEXT_BODY" },
    hover    = { bg = "SURFACE_HOVER",    border = "BORDER_ACCENT", text = "TEXT_PRIMARY" },
    selected = { bg = "SURFACE_SELECTED", border = "BORDER_ACCENT", text = "TEXT_ACCENT_BRIGHT" },
}
local NAV_STATE = { normal = {}, hover = {}, selected = {} }

local function RefreshNavState()
    for name, tokens in pairs(NAV_TOKENS) do
        local state = NAV_STATE[name]
        state.bg     = MCL_COLORS[tokens.bg]
        state.border = MCL_COLORS[tokens.border]
        state.text   = MCL_COLORS[tokens.text]
    end
end
RefreshNavState()




local function NavGlide(button, stateName)
    local state = NAV_STATE[stateName]
    if not (button and state) then return end
    local isRest = (stateName ~= "hover")
    local duration = isRest and 0.16 or 0.10
    local ease = isRest and "inOutQuad" or "outQuad"
    if MCLcore.Anim then
        MCLcore.Anim:GlideTo(button, state, duration, ease)
    else
        button:SetBackdropColor(unpack(state.bg))
        button:SetBackdropBorderColor(unpack(state.border))
        if button.text then button.text:SetTextColor(unpack(state.text)) end
    end
end

local function StyleNavButton(button, isExpansionIcon)
    if not button then return end

    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(button),
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button:SetBackdropColor(unpack(NAV_STATE.normal.bg))
    button:SetBackdropBorderColor(unpack(NAV_STATE.normal.border))

    if not isExpansionIcon and button.text then
        button.text:SetTextColor(unpack(NAV_STATE.normal.text))
    end
end


local function ScrollFrame_OnMouseWheel(self, delta)
	local newValue = self:GetVerticalScroll() - (delta * 50);
	
	if (newValue < 0) then
		newValue = 0;
	elseif (newValue > self:GetVerticalScrollRange()) then
		newValue = self:GetVerticalScrollRange();
	end
	
	self:SetVerticalScroll(newValue);
end














function MCL_frames:ApplyTabSelection(tab, tabs)
	tabs = tabs or (MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.tabs)
	if not (tab and tabs) then return end

	for _, t in ipairs(tabs) do
		if t.SetBackdropBorderColor then
			NavGlide(t, "normal")
		end
	end
	NavGlide(tab, "selected")
	MCLcore.currentlySelectedTab = tab
	MCL_frames:MoveNavSelector(tab)
end

function MCL_frames:openSettings()
	
	
	
	MCL_frames:OpenMainFrame()
	
	local navFrame = MCLcore.MCL_MF_Nav
	if navFrame and navFrame.tabs then
		for _, tab in ipairs(navFrame.tabs) do
			if tab.section and tab.section.name == "Settings" then
				for _, t in ipairs(navFrame.tabs) do
					if t.content then t.content:Hide() end
				end
				MCL_frames:ApplyTabSelection(tab, navFrame.tabs)
				if MCL_mainFrame and MCL_mainFrame.ScrollFrame then
					MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
					if tab.content then tab.content:Show() end
					MCL_mainFrame.ScrollFrame:SetVerticalScroll(0)
				end
				break
			end
		end
	end
end














function MCL_frames:CloseMainFrame()
    local frame = MCLcore.MCL_MF or MCL_mainFrame
    if not frame or not frame:IsShown() then return end
    
    frame:Hide()
end













local REVEAL_STEP   = 0.014   
local REVEAL_CAP    = 0.45    
local REVEAL_BUDGET = 96      

function MCL_frames:RevealGrid(content)
    if not content then return end

    
    
    if content.__mclRevealed then return end
    content.__mclRevealed = true

    local anim = MCLcore.Anim
    local window = MCLcore.MCL_MF
    
    
    
    local canAnimate = anim and anim:IsEnabled() and window and window:IsShown()
    if not canAnimate then return end

    local revealed = {}
    local index = 0
    for _, categoryFrame in ipairs({ content:GetChildren() }) do
        
        
        
        
        
        if categoryFrame:IsShown() then
            for _, child in ipairs({ categoryFrame:GetChildren() }) do
                if child.__mclRevealIndex and child:IsShown() then
                    index = index + 1
                    if index <= REVEAL_BUDGET then
                        anim:PopIn(child, math.min((index - 1) * REVEAL_STEP, REVEAL_CAP), 0.16)
                        revealed[#revealed + 1] = child
                    end
                end
            end
        end
    end

    if #revealed == 0 then return end

    
    
    
    C_Timer.After(REVEAL_CAP + 0.4, function()
        for _, child in ipairs(revealed) do
            if child.SetAlpha then child:SetAlpha(1) end
        end
    end)
end













function MCL_frames:MoveNavSelector(tab, attempt)
    local nav = MCLcore.MCL_MF_Nav
    if not (nav and tab) then return end
    
    
    
    
    attempt = (attempt or 0) + 1
    if attempt > 8 then return end

    local marker = nav.__mclSelector
    if not marker then
        marker = nav:CreateTexture(nil, "OVERLAY")
        marker:SetColorTexture(unpack(COLORS.ACCENT))
        marker:SetWidth(3)
        marker:Hide()
        nav.__mclSelector = marker
    end

    local navLeft, navTop = nav:GetLeft(), nav:GetTop()
    local tabLeft, tabTop = tab:GetLeft(), tab:GetTop()
    
    
    if not (navLeft and navTop and tabLeft and tabTop) then
        C_Timer.After(0, function()
            if MCLcore.currentlySelectedTab == tab then
                MCL_frames:MoveNavSelector(tab, attempt)
            end
        end)
        return
    end

    
    
    
    local toX = math.max(0, tabLeft - navLeft - 3)
    local toY = tabTop - navTop
    local toH = tab:GetHeight()

    local function place(_, x, y, h)
        marker:SetHeight(h)
        marker:ClearAllPoints()
        marker:SetPoint("TOPLEFT", nav, "TOPLEFT", x, y)
        marker.__x, marker.__y, marker.__h = x, y, h
    end

    local animate = MCLcore.Anim and MCLcore.Anim:IsEnabled()
    if not animate or not marker:IsShown() or marker.__x == nil then
        place(nil, toX, toY, toH)
        marker:Show()
        return
    end

    marker:Show()
    MCLcore.Anim:Tween(marker, "navsel", 0.20,
        { marker.__x, marker.__y, marker.__h },
        { toX, toY, toH },
        place, "outCubic")
end

function MCL_frames:HideNavSelector()
    local nav = MCLcore.MCL_MF_Nav
    local marker = nav and nav.__mclSelector
    if not marker then return end
    if MCLcore.Anim then MCLcore.Anim:Cancel(marker, "navsel") end
    marker.__x, marker.__y, marker.__h = nil, nil, nil
    marker:Hide()
end



function MCL_frames:OpenMainFrame()
    local frame = MCLcore.MCL_MF or MCL_mainFrame
    if not frame then return end
    frame:Show()
end

function MCL_frames:CreateMainFrame()
    
    RefreshNavState()
    MCL_mainFrame = CreateFrame("Frame", "MCLFrame", UIParent, "MCLCleanFrameTemplate");
    MCL_mainFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(MCL_mainFrame),
    })
    
    
    
    
    MCL_mainFrame:SetBackdropColor(Surface("SURFACE_1"))
    MCL_mainFrame:SetBackdropBorderColor(unpack(COLORS.BORDER_STRONG))
    
    
    
    
    local HEADER_HEIGHT = 34
    
    
    MCL_mainFrame.headerBar = CreateFrame("Frame", nil, MCL_mainFrame, "BackdropTemplate")
    MCL_mainFrame.headerBar:SetPoint("TOPLEFT", MCL_mainFrame, "TOPLEFT", 0, 0)
    MCL_mainFrame.headerBar:SetPoint("TOPRIGHT", MCL_mainFrame, "TOPRIGHT", 0, 0)
    MCL_mainFrame.headerBar:SetHeight(HEADER_HEIGHT)
    
    
    
    
    MCL_mainFrame.headerBar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(MCL_mainFrame.headerBar),
    })
    MCL_mainFrame.headerBar:SetBackdropColor(Surface("CHROME_BAR"))
    MCL_mainFrame.headerBar:SetBackdropBorderColor(unpack(COLORS.BORDER_STRONG))
    MCL_mainFrame.headerBar:SetFrameLevel(MCL_mainFrame:GetFrameLevel() + 3)

    
    MCL_mainFrame.headerAccent = MCL_mainFrame.headerBar:CreateTexture(nil, "OVERLAY")
    MCL_mainFrame.headerAccent:SetHeight(1)
    MCL_mainFrame.headerAccent:SetPoint("BOTTOMLEFT", MCL_mainFrame.headerBar, "BOTTOMLEFT", 0, 0)
    MCL_mainFrame.headerAccent:SetPoint("BOTTOMRIGHT", MCL_mainFrame.headerBar, "BOTTOMRIGHT", 0, 0)
    MCL_mainFrame.headerAccent:SetColorTexture(unpack(COLORS.ACCENT_RULE))
    
    
    MCL_mainFrame.headerBar:EnableMouse(true)
    MCL_mainFrame.headerBar:RegisterForDrag("LeftButton")
    MCL_mainFrame.headerBar:SetScript("OnDragStart", function() MCL_mainFrame:StartMoving() end)
    MCL_mainFrame.headerBar:SetScript("OnDragStop", function() MCL_mainFrame:StopMovingOrSizing() end)
    
    
    MCL_mainFrame.title = MCL_mainFrame.headerBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    MCL_mainFrame.title:SetPoint("LEFT", MCL_mainFrame.headerBar, "LEFT", 10, 0)
    MCL_mainFrame.title:SetText(L["Mount Collection Log"])
    MCL_mainFrame.title:SetTextColor(unpack(COLORS.ACCENT))
    
    
    ApplyType(MCL_mainFrame.title, C.TYPE.DISPLAY, true)
    
    
    local TBAR_BTN_HEIGHT = 20
    local TBAR_BTN_PADDING = 5
    
    local function CreateHeaderButton(parent, width, labelText, tooltipTitle, tooltipBody, onClick)
        local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        btn:SetSize(width, TBAR_BTN_HEIGHT)
        btn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(btn),
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        
        
        
        
        btn.stateNormal = {
            bg     = MCL_COLORS.SURFACE_RAISED,
            border = MCL_COLORS.BORDER_DEFAULT,
            text   = MCL_COLORS.TEXT_BODY,
        }
        btn.stateHover = {
            bg     = MCL_COLORS.SURFACE_HOVER,
            border = MCL_COLORS.BORDER_ACCENT,
            text   = MCL_COLORS.TEXT_ACCENT_BRIGHT,
        }

        btn:SetBackdropColor(unpack(btn.stateNormal.bg))
        btn:SetBackdropBorderColor(unpack(btn.stateNormal.border))

        btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        btn.text:SetPoint("CENTER", 0, 0)
        btn.text:SetText(labelText)
        btn.text:SetTextColor(unpack(btn.stateNormal.text))

        btn:SetScript("OnEnter", function(self)
            MCLcore.Anim:GlideTo(self, self.stateHover, 0.10, "outQuad")
            if tooltipTitle then
                GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
                GameTooltip:SetText(tooltipTitle, 1, 1, 1)
                if tooltipBody then
                    GameTooltip:AddLine(tooltipBody, 0.7, 0.7, 0.7, true)
                end
                GameTooltip:Show()
            end
        end)
        btn:SetScript("OnLeave", function(self)
            MCLcore.Anim:GlideTo(self, self.stateNormal, 0.16, "inOutQuad")
            GameTooltip:Hide()
        end)
        btn:SetScript("OnClick", onClick)

        return btn
    end
    
    
    MCL_mainFrame.customClose = CreateHeaderButton(
        MCL_mainFrame.headerBar, 22, "X",
        nil, nil,
        function() MCL_frames:CloseMainFrame() end
    )
    MCL_mainFrame.customClose:SetPoint("RIGHT", MCL_mainFrame.headerBar, "RIGHT", -TBAR_BTN_PADDING, 0)
    
    
    
    MCL_mainFrame.customClose.stateHover = {
        bg     = { MCL_SHADE("BORDER_DANGER", 1) },
        border = MCL_COLORS.TEXT_DANGER,
        text   = MCL_COLORS.TEXT_PRIMARY,
    }
    
    
    MCL_mainFrame.refresh = CreateHeaderButton(
        MCL_mainFrame.headerBar, 22, "",
        L["Refresh Layout"], L["Refreshes the mount collection display"],
        function()
            if MCL_frames and MCL_frames.RefreshLayout then
                MCL_frames:RefreshLayout()
            end
        end
    )
    MCL_mainFrame.refresh:SetPoint("RIGHT", MCL_mainFrame.customClose, "LEFT", -3, 0)
    
    MCL_mainFrame.refresh.text:Hide()
    MCL_mainFrame.refresh.icon = MCL_mainFrame.refresh:CreateTexture(nil, "OVERLAY")
    MCL_mainFrame.refresh.icon:SetSize(12, 12)
    MCL_mainFrame.refresh.icon:SetPoint("CENTER", 0, 0)
    MCL_mainFrame.refresh.icon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    MCL_mainFrame.refresh.icon:SetDesaturated(true)
    MCL_mainFrame.refresh.icon:SetVertexColor(unpack(MCL_COLORS.TINT_ACCENT))
    
    
    MCL_mainFrame.refresh.stateNormal.icon = MCL_COLORS.TEXT_BODY
    MCL_mainFrame.refresh.stateHover.icon  = MCL_COLORS.TEXT_ACCENT_BRIGHT
    
    
    
    
    
    
    
    
    
    
    local headerAnchor = MCL_mainFrame.refresh

    if not (MCLcore.C and MCLcore.C.IsForever and MCLcore.C.IsForever()) then
        
        MCL_mainFrame.sa = CreateHeaderButton(
            MCL_mainFrame.headerBar, 30, "SA",
            L["Simple Armory"],
            L["Copy your Simple Armory profile link"],
            function()
                if MCLcore.Function and MCLcore.Function.simplearmoryLink then
                    MCLcore.Function:simplearmoryLink()
                end
            end
        )
        MCL_mainFrame.sa:SetPoint("RIGHT", MCL_mainFrame.refresh, "LEFT", -3, 0)

        
        MCL_mainFrame.dfa = CreateHeaderButton(
            MCL_mainFrame.headerBar, 30, "DFA",
            L["Data for Azeroth"],
            L["Copy your Data for Azeroth profile link"],
            function()
                if MCLcore.Function and MCLcore.Function.dfaLink then
                    MCLcore.Function:dfaLink()
                end
            end
        )
        MCL_mainFrame.dfa:SetPoint("RIGHT", MCL_mainFrame.sa, "LEFT", -3, 0)

        headerAnchor = MCL_mainFrame.dfa
    end

    
    MCL_mainFrame.report = CreateHeaderButton(
        MCL_mainFrame.headerBar, 22, "",
        L["Report Issue"],
        L["Report a missing or incorrect mount"],
        function()
            if MCLcore.Function and MCLcore.Function.reportLink then
                MCLcore.Function:reportLink()
            end
        end
    )
    MCL_mainFrame.report:SetPoint("RIGHT", headerAnchor, "LEFT", -3, 0)
    
    MCL_mainFrame.report.text:Hide()
    MCL_mainFrame.report.icon = MCL_mainFrame.report:CreateTexture(nil, "OVERLAY")
    MCL_mainFrame.report.icon:SetSize(12, 12)
    MCL_mainFrame.report.icon:SetPoint("CENTER", 0, 0)
    MCL_mainFrame.report.icon:SetTexture("Interface\\HELPFRAME\\HelpIcon-Bug")
    MCL_mainFrame.report.icon:SetDesaturated(true)
    MCL_mainFrame.report.icon:SetVertexColor(unpack(MCL_COLORS.TEXT_DANGER))
    MCL_mainFrame.report.stateNormal.icon = { MCL_SHADE("TEXT_DANGER", 0.85) }
    MCL_mainFrame.report.stateHover.border = MCL_COLORS.TEXT_DANGER
    MCL_mainFrame.report.stateHover.icon   = MCL_COLORS.TEXT_DANGER

    
    MCL_mainFrame.compare = CreateHeaderButton(
        MCL_mainFrame.headerBar, 60, L["Compare"],
        L["Compare Collections"],
        L["Compare your mount collection with a party or raid member"],
        function()
            if MCLcore.Compare and MCLcore.Compare.ShowUserPicker then
                MCLcore.Compare:ShowUserPicker()
            end
        end
    )
    MCL_mainFrame.compare:SetPoint("RIGHT", MCL_mainFrame.report, "LEFT", -3, 0)


	
	MCL_mainFrame:SetSize(main_frame_width, main_frame_height); 
	MCL_mainFrame:ClearAllPoints()
	MCL_mainFrame:SetPoint("CENTER", UIParent, "CENTER"); 
	MCL_mainFrame:Show()
	MCL_mainFrame:SetHyperlinksEnabled(true)
	MCL_mainFrame:SetScript("OnHyperlinkClick", ChatFrame_OnHyperlinkShow)
	
	
	MCL_frames:RestoreFrameSize()

	MCL_mainFrame:SetMovable(true)
	MCL_mainFrame:EnableMouse(true)
	MCL_mainFrame:RegisterForDrag("LeftButton")
	MCL_mainFrame:SetScript("OnDragStart", MCL_mainFrame.StartMoving)
	MCL_mainFrame:SetScript("OnDragStop", MCL_mainFrame.StopMovingOrSizing)
	
	
	MCL_mainFrame:SetResizable(true)
	MCL_mainFrame:SetResizeBounds(900, 600, 1600, 1000)  
	
	
	MCL_mainFrame.resizeGrip = CreateFrame("Button", nil, MCL_mainFrame)
	MCL_mainFrame.resizeGrip:SetSize(16, 16)
	MCL_mainFrame.resizeGrip:SetPoint("BOTTOMRIGHT", MCL_mainFrame, "BOTTOMRIGHT", -2, 2)
	
	
	
	
	
	MCL_mainFrame.resizeGrip.dots = {}
	for row = 1, 3 do
		for col = 1, row do
			local dot = MCL_mainFrame.resizeGrip:CreateTexture(nil, "OVERLAY")
			dot:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 1))
			dot:SetVertexColor(unpack(COLORS.BORDER_STRONG))
			dot:SetSize(2, 2)
			dot:SetPoint("BOTTOMRIGHT", MCL_mainFrame.resizeGrip, "BOTTOMRIGHT",
				-2 - (col - 1) * 4, 2 + (row - col) * 4)
			table.insert(MCL_mainFrame.resizeGrip.dots, dot)
		end
	end
	MCL_mainFrame.resizeGrip:SetScript("OnEnter", function(self)
		for _, dot in ipairs(self.dots) do
			MCLcore.Anim:VertexColor(dot, COLORS.ACCENT_BRIGHT, 0.12)
		end
	end)
	MCL_mainFrame.resizeGrip:SetScript("OnLeave", function(self)
		for _, dot in ipairs(self.dots) do
			MCLcore.Anim:VertexColor(dot, COLORS.BORDER_STRONG, 0.16, "inOutQuad")
		end
	end)
	MCL_mainFrame.resizeGrip:SetScript("OnMouseDown", function(self)
		MCL_mainFrame:StartSizing("BOTTOMRIGHT")
	end)
	MCL_mainFrame.resizeGrip:SetScript("OnMouseUp", function(self)
		MCL_mainFrame:StopMovingOrSizing()
		
		MCL_frames:SaveFrameSize()
		MCL_frames:RefreshLayout()
	end)    
    
    
	MCL_mainFrame.ScrollFrame = CreateFrame("ScrollFrame", nil, MCL_mainFrame, "MinimalScrollFrameTemplate");
	
    MCL_mainFrame.ScrollFrame:ClearAllPoints()
    MCL_mainFrame.ScrollFrame:SetPoint("TOPLEFT", MCL_mainFrame, "TOPLEFT", 10, -44)
    MCL_mainFrame.ScrollFrame:SetPoint("BOTTOMRIGHT", MCL_mainFrame, "BOTTOMRIGHT", -10, 10)
	MCL_mainFrame.ScrollFrame:SetClipsChildren(true);
	MCL_mainFrame.ScrollFrame:SetScript("OnMouseWheel", ScrollFrame_OnMouseWheel);
	MCL_mainFrame.ScrollFrame:EnableMouse(true)
    
	
	MCL_mainFrame.ScrollFrame.ScrollBar:ClearAllPoints();
	MCL_mainFrame.ScrollFrame.ScrollBar:SetPoint("TOPLEFT", MCL_mainFrame.ScrollFrame, "TOPRIGHT", 2, -2);
	MCL_mainFrame.ScrollFrame.ScrollBar:SetPoint("BOTTOMRIGHT", MCL_mainFrame.ScrollFrame, "BOTTOMRIGHT", 6, 2);
	MCL_mainFrame.ScrollFrame.ScrollBar:SetWidth(6)

	
	local scrollThumb = MCL_mainFrame.ScrollFrame.ScrollBar:GetThumbTexture()
	if scrollThumb then
		
		
		
		
		scrollThumb:SetColorTexture(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
		scrollThumb:SetWidth(6)
	end
	
	local scrollUp = MCL_mainFrame.ScrollFrame.ScrollBar.ScrollUpButton or MCL_mainFrame.ScrollFrame.ScrollBar.Back
	local scrollDown = MCL_mainFrame.ScrollFrame.ScrollBar.ScrollDownButton or MCL_mainFrame.ScrollFrame.ScrollBar.Forward
	if scrollUp then scrollUp:Hide() end
	if scrollDown then scrollDown:Hide() end

    
    if not MCL_mainFrame.ScrollChild then
        local actualWidth, actualHeight = MCL_frames:GetCurrentFrameDimensions()
        MCL_mainFrame.ScrollChild = CreateFrame("Frame", nil, MCL_mainFrame.ScrollFrame)
        MCL_mainFrame.ScrollChild:SetSize(actualWidth - 20, actualHeight)
        MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
    end

	MCL_mainFrame:SetFrameStrata("HIGH")

    
    
    
    C.ApplyUIScale()

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    local function ArmEscape()
        if InCombatLockdown() then return false end
        MCL_mainFrame:EnableKeyboard(true)
        MCL_mainFrame:SetPropagateKeyboardInput(true)
        return true
    end

    if not ArmEscape() then
        local waitForPeace = CreateFrame("Frame")
        waitForPeace:RegisterEvent("PLAYER_REGEN_ENABLED")
        waitForPeace:SetScript("OnEvent", function(self)
            if ArmEscape() then
                self:UnregisterAllEvents()
                self:SetScript("OnEvent", nil)
            end
        end)
    end

    MCL_mainFrame:SetScript("OnKeyDown", function(self, key)
        if key == "ESCAPE" then
            
            
            
            if not InCombatLockdown() then
                self:SetPropagateKeyboardInput(false)
            end
            MCL_frames:CloseMainFrame()
        elseif not InCombatLockdown() then
            self:SetPropagateKeyboardInput(true)
        end
    end)
    
    MCL_mainFrame:SetScript("OnShow", function(self)
        
        
        if not InCombatLockdown() then
            self:SetPropagateKeyboardInput(true)
        end
        if MCLcore.MCL_MF_Nav then
            MCLcore.MCL_MF_Nav:Show()
        end
    end)
    
    
    MCL_mainFrame:SetScript("OnHide", function()
        if MCLcore.MCL_MF_Nav then
            MCLcore.MCL_MF_Nav:Hide()
        end
        
        if MCLcore.Search and MCLcore.Search.HideSearchDropdown then
            MCLcore.Search:HideSearchDropdown()
        end
        
        if MCL_MountCard and MCL_MountCard:IsShown() then
            MCL_MountCard:Hide()
        end
    end)
    
    return MCL_mainFrame
end


local function Tab_OnClick(self)
	
	if MCLcore.Function and MCLcore.Function.CheckAndRefreshAfterPinnedChanges then
		local newSectionName = self.section and self.section.name or "Unknown"
		MCLcore.Function:CheckAndRefreshAfterPinnedChanges(newSectionName)
	end
	
	PanelTemplates_SetTab(self:GetParent(), self:GetID());

	local scrollChild = MCL_mainFrame.ScrollFrame:GetScrollChild();
	if(scrollChild) then
		scrollChild:Hide();
	end

	MCL_mainFrame.ScrollFrame:SetScrollChild(self.content);
	self.content:Show();
	MCL_mainFrame.ScrollFrame:SetVerticalScroll(0);
end



function MCLcore:BuildSectionsOrdered()
    local pinned, overview, hidden, expansions, others = nil, nil, nil, {}, {}
    local playerFaction = UnitFactionGroup("player")
    for i = 1, #MCLcore.sectionNames do
        local v = MCLcore.sectionNames[i]
        if v.name == "Pinned" then
            pinned = v
        elseif v.name == "Hidden" then
            hidden = v
        elseif v.name == "Horde" and playerFaction == "Alliance" then
            
        elseif v.name == "Alliance" and playerFaction == "Horde" then
            
        elseif v.name == "Overview" then
            overview = v
        elseif v.isExpansion then
            table.insert(expansions, v)
        else
            table.insert(others, v)
        end
    end
    local ordered = {}
    if overview then table.insert(ordered, overview) end
    for _, v in ipairs(expansions) do table.insert(ordered, v) end
    for _, v in ipairs(others) do table.insert(ordered, v) end
    if pinned then table.insert(ordered, pinned) end
    if hidden and MCL_SETTINGS and MCL_SETTINGS.enableHiddenMounts then table.insert(ordered, hidden) end
    MCLcore.sectionsOrdered = ordered
end

function MCL_frames:SetTabs()
    
    
    
    MCLcore.rebuilding = true
    
    MCL_frames:HideNavSelector()

    
    if MCLcore.Function and MCLcore.Function.UpdateCollection then
        MCLcore.Function:UpdateCollection()
    end
    if MCLcore.BuildSectionsOrdered then
        MCLcore:BuildSectionsOrdered()
    end
    if MCLcore.Function and MCLcore.Function.CalculateSectionStats then
        MCLcore.Function:CalculateSectionStats()
    end
    
    
    if MCLcore.overviewFrames then
        local grandTotal = 0
        local grandCollected = 0

        for _, overviewFrame in ipairs(MCLcore.overviewFrames) do
            local sectionName = overviewFrame.name
            local pBar = overviewFrame.frame
            local sectionStats = MCLcore.stats and MCLcore.stats[sectionName]
            
            if sectionStats and sectionStats.collected and sectionStats.total then
                UpdateProgressBar(pBar, sectionStats.total, sectionStats.collected)
                grandTotal     = grandTotal     + sectionStats.total
                grandCollected = grandCollected + sectionStats.collected
            end
        end

        
        if MCLcore.overviewTotalBar then
            UpdateProgressBar(MCLcore.overviewTotalBar, grandTotal, grandCollected)
        end
        if MCLcore.overviewTotalCount then
            if grandTotal > 0 then
                local pct = math.floor((grandCollected / grandTotal) * 100)
                MCLcore.overviewTotalCount:SetText(
                    string.format("|cffffffff%d|r / |cff888888%d|r  |cff66ccff(%d%%)|r",
                        grandCollected, grandTotal, pct))
            else
                MCLcore.overviewTotalCount:SetText("|cff8888880 / 0|r")
            end
        end
    end

    local tabFrame = MCLcore.MCL_MF_Nav

    
    if not tabFrame.tabs then
        tabFrame.tabs = {}
    end

    local sections = MCLcore.sectionsOrdered or MCLcore.sections
    
    local overviewSection, pinnedSection, hiddenSection, expansionSections, otherSections = nil, nil, nil, {}, {}
    for _, v in ipairs(sections) do
        if v.name == "Overview" then
            overviewSection = v
        elseif v.name == "Pinned" then
            pinnedSection = v
        elseif v.name == "Hidden" then
            hiddenSection = v
        elseif v.isExpansion then
            table.insert(expansionSections, v)
        else
            table.insert(otherSections, v)
        end
    end

    
    
    
    local navItemCount = (overviewSection and 1 or 0)
        + #otherSections
        + (pinnedSection and 1 or 0)
        + ((hiddenSection and MCL_SETTINGS and MCL_SETTINGS.enableHiddenMounts) and 1 or 0)
        + 2  
    local NAV = MCL_frames:ComputeNavMetrics(navItemCount, #expansionSections)

    if tabFrame.tabs then
        for _, tab in ipairs(tabFrame.tabs) do
            
            if tab.content then
                ReleaseFrameChildren(tab.content)
                tab.content:Hide()
                
                if tab.content ~= MCLcore.overview then
                    tab.content:ClearAllPoints()
                    tab.content:SetParent(nil)
                end
                tab.content = nil
            end
            tab:Hide()
            tab:ClearAllPoints()
            tab:SetScript("OnClick", nil)
            tab:SetParent(nil)
        end
    end
    tabFrame.tabs = {}
    MCLcore.sectionFrames = {}
    
    MCLcore.statusBarFrames = {}

    local navYOffset = -NAV_TOP_OFFSET  
    local tabIndex = 1
    local selectedTab = nil

    local function HideAllTabContents()
        
        for _, t in ipairs(tabFrame.tabs) do
            if t.content then 
                t.content:Hide() 
            end
        end
        
        
        if MCLcore.sectionFrames then
            for _, contentFrame in ipairs(MCLcore.sectionFrames) do
                if contentFrame and contentFrame.Hide then
                    contentFrame:Hide()
                end
            end
        end
        
        
        if MCLcore.overview then
            MCLcore.overview:Hide()
        end
        
        
        if MCLcore.Search and MCLcore.Search.DestroySearchResultsFrame then
            MCLcore.Search:DestroySearchResultsFrame()
        end
    end
    
    
    MCLcore.HideAllTabContents = HideAllTabContents
    local function SelectTab(tab)
        
        if MCLcore.Function and MCLcore.Function.CheckAndRefreshAfterPinnedChanges then
            local newSectionName = tab.section and tab.section.name or "Unknown"
            MCLcore.Function:CheckAndRefreshAfterPinnedChanges(newSectionName)
        end
        
        HideAllTabContents()
        
        
        if MCLcore.Search then
            MCLcore.Search:HideSearchDropdown()
            MCLcore.Search.isSearchActive = false
            MCLcore.Search.searchResults = {}
            if MCLcore.Search.ClearHighlighting then
                MCLcore.Search:ClearHighlighting()
            end
            
            if MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.searchBox then
                MCLcore.MCL_MF_Nav.searchBox:SetText("")
                if MCLcore.MCL_MF_Nav.searchPlaceholder then
                    MCLcore.MCL_MF_Nav.searchPlaceholder:Show()
                end
            end
        end
        
        MCL_frames:ApplyTabSelection(tab, tabFrame.tabs)

        
        if MCL_mainFrame.ScrollChild then
            MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
        end
        
        
        if tab.content then
            tab.content:Show()
            
            
            
            
            
            
            if MCLcore.Anim then
                MCLcore.Anim:EnterFrom(tab.content, 0, -6, 0.16)
            end
            MCL_frames:RevealGrid(tab.content)
        end

        MCL_mainFrame.ScrollFrame:SetVerticalScroll(0)
        
        MCLcore.currentlySelectedTab = tab
    end

    
    if overviewSection then
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        tab:SetSize(nav_width + 8, NAV.itemH)  
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)  
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        tab.text:SetText(L[overviewSection.name] or overviewSection.name)
        tab.section = overviewSection
        tab.content = MCLcore.overview
        if tab.content then
            
            tab.content:ClearAllPoints()
            tab.content:SetParent(MCL_mainFrame.ScrollChild)
            local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
            tab.content:SetSize(currentWidth - 40, 550)
            tab.content:SetPoint("TOPLEFT", MCL_mainFrame.ScrollChild, "TOPLEFT", 10, 0)
            tab.content:Hide()
        end
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        
        if MCLcore.MCL_MF_Nav and not MCLcore.MCL_MF_Nav.tabs then
            MCLcore.MCL_MF_Nav.tabs = {}
        end
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
        selectedTab = tab
        
        MCLcore.currentlySelectedTab = tab
    end
    
    local gridCols, iconSize, iconPad = NAV.gridCols, NAV.iconSize, NAV.iconPad
    local gridStartY = navYOffset
    
    
    local totalGridWidth = gridCols * iconSize + (gridCols - 1) * iconPad
    local navFrameWidth = nav_width + 10  
    local gridStartX = (navFrameWidth - totalGridWidth) / 2  
    
    for i, v in ipairs(expansionSections) do
        local col = ((i-1) % gridCols)
        local row = math.floor((i-1) / gridCols)
        local btn = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        btn:SetSize(iconSize, iconSize)
        btn:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", gridStartX + col * (iconSize + iconPad), gridStartY - row * (iconSize + iconPad))
        StyleNavButton(btn, true)  
        btn.icon = btn:CreateTexture(nil, "ARTWORK")
        btn.icon:SetAllPoints(btn)
        btn.icon:SetTexture(v.icon)
        btn.section = v
        
        local btnStats = MCLcore.stats and MCLcore.stats[v.name]
        if btnStats and btnStats.collected and btnStats.total and btnStats.collected >= btnStats.total and btnStats.total > 0 then
            
            
            local tickSize = math.max(10, math.floor(iconSize * 0.4))
            btn.checkmark = btn:CreateTexture(nil, "OVERLAY")
            btn.checkmark:SetSize(tickSize, tickSize)
            btn.checkmark:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 3, -3)
            btn.checkmark:SetTexture(C.TEXTURES.CHECKBOX)
            btn.checkmark:SetDesaturated(true)
            btn.checkmark:SetVertexColor(unpack(COLORS.STATUS_HIGH))
        end
        
        btn:SetScript("OnEnter", function(self)
            
            if MCLcore.currentlySelectedTab ~= self then
                NavGlide(self, "hover")
            end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local sectionStats = MCLcore.stats and MCLcore.stats[v.name]
            if sectionStats and sectionStats.collected and sectionStats.total then
                GameTooltip:SetText((L[v.name] or v.name) .. string.format(" (%d/%d)", sectionStats.collected, sectionStats.total), 1, 1, 1)
            else
                GameTooltip:SetText(L[v.name] or v.name, 1, 1, 1)
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function(self)
            if MCLcore.currentlySelectedTab ~= self then
                NavGlide(self, "normal")
            end
            GameTooltip:Hide()
        end)
        btn.content = MCLcore.Frames:createContentFrame(MCL_mainFrame.ScrollChild, v.name, v.icon)
        
        if v.mounts then
            local cats = v.mounts.categories or v.mounts
            if v.name == "Trading Post" then
                MCLcore.Frames:createTimelineCategoryFrame(cats, btn.content, v.name)
            else
                MCLcore.Frames:createCategoryFrame(cats, btn.content, v.name)
            end
        end
        btn.content:Hide()
        btn:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        btn:EnableMouse(true)
        btn:SetFrameStrata("HIGH")
        btn:SetFrameLevel(100)
        btn:Show()
        table.insert(tabFrame.tabs, btn)
        
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, btn)
        end
        table.insert(MCLcore.sectionFrames, btn.content)
        tabIndex = tabIndex + 1
    end
    navYOffset = gridStartY - math.ceil(#expansionSections / gridCols) * (iconSize + iconPad) - NAV_GRID_GAP
    
    for _, v in ipairs(otherSections) do
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        tab:SetSize(nav_width + 8, NAV.itemH)  
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)  
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        local displayName = L[v.name] or v.name
        tab.text:SetText(displayName)
        
        tab.checkmark = tab:CreateTexture(nil, "OVERLAY")
        tab.checkmark:SetSize(12, 12)
        tab.checkmark:SetPoint("RIGHT", tab, "RIGHT", -6, 0)
        tab.checkmark:SetTexture(C.TEXTURES.CHECKBOX)
        tab.checkmark:SetDesaturated(true)
        tab.checkmark:SetVertexColor(unpack(COLORS.STATUS_HIGH))
        tab.checkmark:Hide()  

        
        tab.countText = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        tab.countText:SetPoint("RIGHT", tab.checkmark, "LEFT", -2, 0)
        tab.countText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local sectionStats = MCLcore.stats and MCLcore.stats[v.name]
        if sectionStats and sectionStats.collected and sectionStats.total then
            tab.countText:SetText(string.format("%d/%d", sectionStats.collected, sectionStats.total))
            
            if sectionStats.collected >= sectionStats.total and sectionStats.total > 0 then
                tab.checkmark:Show()
            end
        end
        tab.section = v
        tab.content = MCLcore.Frames:createContentFrame(MCL_mainFrame.ScrollChild, v.name, v.icon)
        
        if v.mounts then
            local cats = v.mounts.categories or v.mounts
            if v.name == "Trading Post" then
                MCLcore.Frames:createTimelineCategoryFrame(cats, tab.content, v.name)
            else
                MCLcore.Frames:createCategoryFrame(cats, tab.content, v.name)
            end
        end
        tab.content:Hide()
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
    end
    
    if pinnedSection then
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        tab:SetSize(nav_width + 8, NAV.itemH)  
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)  
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        local pinnedLabel = L[pinnedSection.name] or pinnedSection.name
        tab.text:SetText(pinnedLabel)
        
        tab.checkmark = tab:CreateTexture(nil, "OVERLAY")
        tab.checkmark:SetSize(12, 12)
        tab.checkmark:SetPoint("RIGHT", tab, "RIGHT", -6, 0)
        tab.checkmark:SetTexture(C.TEXTURES.CHECKBOX)
        tab.checkmark:SetDesaturated(true)
        tab.checkmark:SetVertexColor(unpack(COLORS.STATUS_HIGH))
        tab.checkmark:Hide()

        
        tab.countText = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        tab.countText:SetPoint("RIGHT", tab.checkmark, "LEFT", -2, 0)
        tab.countText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local pinnedCount = MCL_PINNED and #MCL_PINNED or 0
        if pinnedCount > 0 then
            tab.countText:SetText(tostring(pinnedCount))
        end
        tab.section = pinnedSection
        tab.content = MCLcore.Frames:createContentFrame(MCL_mainFrame.ScrollChild, pinnedSection.name, pinnedSection.icon)
                
        
        MCLcore.pinnedFrame = tab.content
        MCLcore.pinnedTab = tab
        
        
        
        if not MCL_PINNED then
            MCL_PINNED = {}
        end
        
        
        if MCLcore.Function and MCLcore.Function.CleanupInvalidPinnedMounts then
            MCLcore.Function:CleanupInvalidPinnedMounts()
        end
        
        if MCL_PINNED and next(MCL_PINNED) then
            
            if MCLcore.mountFrames[1] then
                MCLcore.mountFrames[1] = {}
            end
            
            if MCLcore.Function and MCLcore.Function.CreateMountsForCategory then
                local overflow, mountFrame = MCLcore.Function:CreateMountsForCategory(MCL_PINNED, MCLcore.pinnedFrame, 30, MCLcore.pinnedTab, true, true)
                MCLcore.mountFrames[1] = mountFrame
            end
        end
        
        tab.content:Hide()
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
    end

    
    if hiddenSection and MCL_SETTINGS and MCL_SETTINGS.enableHiddenMounts then
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        tab:SetSize(nav_width + 8, NAV.itemH)
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        local hiddenLabel = L[hiddenSection.name] or hiddenSection.name
        tab.text:SetText(hiddenLabel)
        tab.checkmark = tab:CreateTexture(nil, "OVERLAY")
        tab.checkmark:SetSize(12, 12)
        tab.checkmark:SetPoint("RIGHT", tab, "RIGHT", -6, 0)
        tab.checkmark:SetTexture(C.TEXTURES.CHECKBOX)
        tab.checkmark:SetDesaturated(true)
        tab.checkmark:SetVertexColor(unpack(COLORS.STATUS_HIGH))
        tab.checkmark:Hide()
        tab.countText = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        tab.countText:SetPoint("RIGHT", tab.checkmark, "LEFT", -2, 0)
        tab.countText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local hiddenCount = MCL_HIDDEN and #MCL_HIDDEN or 0
        if hiddenCount > 0 then
            tab.countText:SetText(tostring(hiddenCount))
        end
        tab.section = hiddenSection
        tab.content = MCLcore.Frames:createContentFrame(MCL_mainFrame.ScrollChild, hiddenSection.name, hiddenSection.icon)

        
        MCLcore.hiddenFrame = tab.content
        MCLcore.hiddenTab = tab

        if not MCL_HIDDEN then
            MCL_HIDDEN = {}
        end

        MCLcore.mountFrames = MCLcore.mountFrames or {}
        if MCL_HIDDEN and next(MCL_HIDDEN) then
            MCLcore.mountFrames[2] = {}
            if MCLcore.Function and MCLcore.Function.CreateMountsForCategory then
                local overflow, mountFrame = MCLcore.Function:CreateMountsForCategory(MCL_HIDDEN, MCLcore.hiddenFrame, 30, MCLcore.hiddenTab, true, true)
                MCLcore.mountFrames[2] = mountFrame
            end
        end

        tab.content:Hide()
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
    end

    
    do
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        tab:SetSize(nav_width + 8, NAV.itemH)  
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)  
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        tab.text:SetText(L["Settings"])
        tab.section = {name = "Settings"}
        tab.content = MCLcore.Frames:createSettingsFrame(MCL_mainFrame.ScrollChild)
        tab.content:Hide()
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
    end

    
    do
        local tab = CreateFrame("Button", nil, tabFrame, "BackdropTemplate")
        local aboutText = L["About"]
        tab:SetSize(nav_width + 8, NAV.itemH)
        tab:SetPoint("TOPLEFT", tabFrame, "TOPLEFT", 1, navYOffset)
        StyleNavButton(tab, false)
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tab.text:SetPoint("LEFT", 10, 0)
        tab.text:SetText(aboutText)
        tab.section = {name = aboutText}
        tab.content = MCLcore.Frames:createAboutFrame(MCL_mainFrame.ScrollChild)
        tab.content:Hide()
        tab:SetScript("OnClick", function(self)
            SelectTab(self)
        end)
        tab:EnableMouse(true)
        tab:SetFrameStrata("HIGH")
        tab:SetFrameLevel(100)
        tab:Show()
        table.insert(tabFrame.tabs, tab)
        if MCLcore.MCL_MF_Nav then
            table.insert(MCLcore.MCL_MF_Nav.tabs, tab)
        end
        table.insert(MCLcore.sectionFrames, tab.content)
        tabIndex = tabIndex + 1
        navYOffset = navYOffset - NAV.stride
    end
    
    
    
    
    
    
    local labelSize = (NAV.itemH <= 24) and C.TYPE.CAPTION or C.TYPE.BODY
    for _, t in ipairs(tabFrame.tabs) do
        if t.text then ApplyType(t.text, labelSize) end
        if t.countText then ApplyType(t.countText, C.TYPE.CAPTION) end
        if not t.__mclHoverWired then
            t.__mclHoverWired = true
            
            
            StyleNavButton(t, t.icon ~= nil)
            t:HookScript("OnEnter", function(self)
                if MCLcore.currentlySelectedTab ~= self then
                    NavGlide(self, "hover")
                end
            end)
            t:HookScript("OnLeave", function(self)
                if MCLcore.currentlySelectedTab ~= self then
                    NavGlide(self, "normal")
                end
            end)
        end
    end

    MCLcore.rebuilding = nil

    
    if selectedTab then
        SelectTab(selectedTab)
    elseif tabFrame.tabs[1] then
        SelectTab(tabFrame.tabs[1])
    end
    return MCLcore.sectionFrames, #tabFrame.tabs
end


function MCL_frames:createNavFrame(relativeFrame, title)
    local frame = CreateFrame("Frame", "Nav", relativeFrame, "BackdropTemplate");
    frame:SetWidth(nav_width + 10)
    
    
    local _, currentHeight = MCL_frames:GetCurrentFrameDimensions()
    frame:SetHeight(currentHeight)
    
    frame:ClearAllPoints()
    frame:SetPoint("TOPRIGHT", relativeFrame, "TOPLEFT", 1, 0)
    
    
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(frame),
        })
        frame:SetBackdropColor(Surface("SURFACE_0"))
        frame:SetBackdropBorderColor(unpack(COLORS.BORDER_STRONG))
    end
    
    
    frame.headerBar = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    frame.headerBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.headerBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 1, 0)  
    frame.headerBar:SetHeight(34)
    
    
    
    frame.headerBar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(frame.headerBar),
    })
    frame.headerBar:SetBackdropColor(Surface("CHROME_BAR"))
    frame.headerBar:SetBackdropBorderColor(unpack(COLORS.BORDER_STRONG))
    frame.headerBar:SetFrameLevel(frame:GetFrameLevel() + 5)  
    
    frame.title = frame.headerBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.title:SetPoint("CENTER", frame.headerBar, "CENTER", 0, 0)
    frame.title:SetText(title or "")
    frame.title:SetTextColor(unpack(COLORS.ACCENT))
    ApplyType(frame.title, C.TYPE.HEADING, true)
    
    
    frame.titleAccent = frame.headerBar:CreateTexture(nil, "OVERLAY")
    frame.titleAccent:SetHeight(1)
    frame.titleAccent:SetPoint("BOTTOMLEFT", frame.headerBar, "BOTTOMLEFT", 0, 0)
    frame.titleAccent:SetPoint("BOTTOMRIGHT", frame.headerBar, "BOTTOMRIGHT", 0, 0)
    frame.titleAccent:SetColorTexture(unpack(COLORS.ACCENT_RULE))
    
    
    frame.searchContainer = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    frame.searchContainer:SetHeight(26)
    frame.searchContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -38)
    frame.searchContainer:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -38)
    frame.searchContainer:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(frame.searchContainer),
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame.searchContainer:SetBackdropColor(unpack(COLORS.SURFACE_3))
    frame.searchContainer:SetBackdropBorderColor(unpack(COLORS.BORDER_DEFAULT))

    
    frame.searchIcon = frame.searchContainer:CreateTexture(nil, "OVERLAY")
    frame.searchIcon:SetSize(14, 14)
    frame.searchIcon:SetPoint("LEFT", frame.searchContainer, "LEFT", 6, 0)
    frame.searchIcon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    frame.searchIcon:SetVertexColor(unpack(COLORS.TEXT_MUTED))

    
    frame.searchBox = CreateFrame("EditBox", nil, frame.searchContainer)
    frame.searchBox:SetHeight(20)
    frame.searchBox:SetPoint("LEFT", frame.searchIcon, "RIGHT", 3, 0)
    frame.searchBox:SetPoint("RIGHT", frame.searchContainer, "RIGHT", -6, 0)
    frame.searchBox:SetFontObject("GameFontHighlightSmall")
    frame.searchBox:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
    frame.searchBox:SetAutoFocus(false)
    frame.searchBox:SetMaxLetters(50)
    frame.searchBox:EnableMouse(true)
    frame.searchBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        
        if self.searchTimer then
            self.searchTimer:Cancel()
            self.searchTimer = nil
        end
        MCLcore.Search:PerformSearch(self:GetText())
    end)
    frame.searchBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        self:SetText("")
        if self.searchTimer then
            self.searchTimer:Cancel()
            self.searchTimer = nil
        end
        MCLcore.Search:ClearSearch()
        if frame.searchPlaceholder then frame.searchPlaceholder:Show() end
    end)
    frame.searchBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            local text = self:GetText()
            
            if self.searchTimer then
                self.searchTimer:Cancel()
                self.searchTimer = nil
            end
            if text == "" then
                MCLcore.Search:HideSearchDropdown()
                MCLcore.Search.isSearchActive = false
                MCLcore.Search.searchResults = {}
                if frame.searchPlaceholder then frame.searchPlaceholder:Show() end
            elseif #text >= 2 then
                
                self.searchTimer = C_Timer.NewTimer(0.3, function()
                    self.searchTimer = nil
                    MCLcore.Search:PerformSearch(text)
                end)
            else
                
                MCLcore.Search:HideSearchDropdown()
            end
        end
    end)

    
    frame.searchPlaceholder = frame.searchContainer:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.searchPlaceholder:SetPoint("LEFT", frame.searchIcon, "RIGHT", 5, 0)
    frame.searchPlaceholder:SetText(L["Search mounts..."])
    frame.searchPlaceholder:SetTextColor(unpack(COLORS.TEXT_DISABLED))

    
    frame.searchBox:SetScript("OnEditFocusGained", function(self)
        frame.searchPlaceholder:Hide()
        MCLcore.Anim:BorderColor(frame.searchContainer, COLORS.BORDER_ACCENT, 0.12)
        MCLcore.Anim:VertexColor(frame.searchIcon, COLORS.ACCENT, 0.12)
    end)
    frame.searchBox:SetScript("OnEditFocusLost", function(self)
        if self:GetText() == "" then
            frame.searchPlaceholder:Show()
        end
        MCLcore.Anim:BorderColor(frame.searchContainer, COLORS.BORDER_DEFAULT, 0.16, "inOutQuad")
        MCLcore.Anim:VertexColor(frame.searchIcon, COLORS.TEXT_MUTED, 0.16, "inOutQuad")
    end)
    
    
    frame.clearButton = CreateFrame("Button", nil, frame.searchContainer)
    frame.clearButton:SetSize(16, 16)
    frame.clearButton:SetPoint("RIGHT", frame.searchContainer, "RIGHT", -3, 0)
    frame.clearButton:SetNormalTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")
    
    
    
    local clearTex = frame.clearButton:GetNormalTexture()
    if clearTex then
        clearTex:SetDesaturated(true)
        clearTex:SetVertexColor(unpack(COLORS.TEXT_MUTED))
    end
    frame.clearButton:SetScript("OnClick", function()
        frame.searchBox:SetText("")
        frame.searchBox:ClearFocus()
        MCLcore.Search:ClearSearch()
        frame.searchPlaceholder:Show()
    end)
    frame.clearButton:SetScript("OnEnter", function(self)
        MCLcore.Anim:VertexColor(self:GetNormalTexture(), COLORS.TEXT_PRIMARY, 0.12)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Clear Search"], 1, 1, 1)
        GameTooltip:Show()
    end)
    frame.clearButton:SetScript("OnLeave", function(self)
        MCLcore.Anim:VertexColor(self:GetNormalTexture(), COLORS.TEXT_MUTED, 0.16, "inOutQuad")
        GameTooltip:Hide()
    end)
    
    
    frame:SetFrameStrata("HIGH")
    frame:Show()
    
    return frame;
end















function MCL_frames:createContentFrame(relativeFrame, title, sectionIcon)
    
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth = currentWidth - 40  
    
    local frame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
    frame:SetWidth(availableWidth)  
    frame:SetHeight(50)  
    frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, 0)  
    
    
    if title == "Search Results" then
        frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(frame)
        })
        frame:SetBackdropColor(Surface("SURFACE_2"))
        frame:SetBackdropBorderColor(unpack(COLORS.BORDER_SUBTLE))
    else
        frame:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))  
    end
    
    
    local titleAnchorX = 0
    if sectionIcon then
        titleAnchorX = 24  
    end
    
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", titleAnchorX, -10)
    frame.title:SetText(L[title]) 
    frame.title:SetTextColor(unpack(COLORS.ACCENT))
    ApplyType(frame.title, C.TYPE.DISPLAY, true)
    
    
    if sectionIcon then
        frame.sectionIcon = frame:CreateTexture(nil, "ARTWORK")
        frame.sectionIcon:SetSize(20, 20)
        frame.sectionIcon:SetPoint("RIGHT", frame.title, "LEFT", -4, 0)
        frame.sectionIcon:SetTexture(sectionIcon)
    end
    frame.name = title 

    
    if title == "Pinned" or title == "Hidden" then
        local instructionsFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        instructionsFrame:SetSize(availableWidth - 30, 20)  
        instructionsFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -30)  
        instructionsFrame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(instructionsFrame)
        })
        instructionsFrame:SetBackdropColor(Surface("SURFACE_2", 0.7))
        instructionsFrame:SetBackdropBorderColor(unpack(COLORS.ACCENT_RULE))
        
        
        local instructionsText = instructionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        instructionsText:SetPoint("LEFT", instructionsFrame, "LEFT", 10, 0)
        
        instructionsText:SetText(title == "Hidden" and L["Hide Instructions Text"] or L["Pin Instructions Text"])
        instructionsText:SetTextColor(unpack(COLORS.TEXT_BODY))
        
        
        frame:SetHeight(85)  
    end

    
    
    
    
    
    
    

    
    if title ~= "Overview" and title ~= "Pinned" and title ~= "Settings" then
        if not MCL_SETTINGS.mountSortMode then
            MCL_SETTINGS.mountSortMode = "default"
        end

        
        local sortLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        sortLabel:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -15, -10)
        sortLabel:SetText(L["Sort:"])
        sortLabel:SetTextColor(unpack(COLORS.TEXT_MUTED))

        local sortBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
        sortBtn:SetSize(120, 20)
        sortBtn:SetPoint("RIGHT", sortLabel, "LEFT", -4, 0)
        sortBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(sortBtn)
        })
        sortBtn:SetBackdropColor(unpack(NAV_STATE.normal.bg))
        sortBtn:SetBackdropBorderColor(unpack(NAV_STATE.normal.border))

        sortBtn.text = sortBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        sortBtn.text:SetPoint("CENTER")
        
        local currentLabel = "Default"
        for _, m in ipairs(SORT_MODES) do
            if m.key == MCL_SETTINGS.mountSortMode then
                currentLabel = m.label
                break
            end
        end
        sortBtn.text:SetText(currentLabel)
        sortBtn.text:SetTextColor(unpack(NAV_STATE.normal.text))

        sortBtn:SetScript("OnEnter", function(self)
            NavGlide(self, "hover")
        end)
        sortBtn:SetScript("OnLeave", function(self)
            NavGlide(self, "normal")
        end)
        sortBtn:SetScript("OnClick", function(self)
            
            local curIdx = 1
            for i, m in ipairs(SORT_MODES) do
                if m.key == MCL_SETTINGS.mountSortMode then
                    curIdx = i
                    break
                end
            end
            curIdx = (curIdx % #SORT_MODES) + 1
            MCL_SETTINGS.mountSortMode = SORT_MODES[curIdx].key
            self.text:SetText(SORT_MODES[curIdx].label)
            
            C_Timer.After(0.05, function()
                if MCLcore.Frames and MCLcore.Frames.RefreshLayout then
                    MCLcore.Frames:RefreshLayout()
                end
            end)
        end)

        
        local filterBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
        filterBtn:SetSize(130, 20)
        filterBtn:SetPoint("RIGHT", sortBtn, "LEFT", -12, 0)
        filterBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(filterBtn)
        })
        filterBtn:SetBackdropColor(unpack(NAV_STATE.normal.bg))

        local function updateFilterBtnState(btn)
            if MCL_SETTINGS.hideCollectedMounts then
                btn:SetBackdropBorderColor(unpack(COLORS.BORDER_ACCENT))
                btn.text:SetText(L["Uncollected Only"])
                btn.text:SetTextColor(unpack(COLORS.ACCENT_BRIGHT))
            else
                btn:SetBackdropBorderColor(unpack(NAV_STATE.normal.border))
                btn.text:SetText(L["Show All"])
                btn.text:SetTextColor(unpack(NAV_STATE.normal.text))
            end
        end

        filterBtn.text = filterBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        filterBtn.text:SetPoint("CENTER")
        updateFilterBtnState(filterBtn)

        filterBtn:SetScript("OnEnter", function(self)
            if not MCL_SETTINGS.hideCollectedMounts then
                MCLcore.Anim:BorderColor(self, COLORS.BORDER_ACCENT, 0.10)
            end
            MCLcore.Anim:BackdropColor(self, NAV_STATE.hover.bg, 0.10)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L["Filter Collected"], 1, 1, 1)
            if MCL_SETTINGS.hideCollectedMounts then
                GameTooltip:AddLine(L["Currently hiding collected mounts.\nClick to show all mounts."], 0.7, 0.7, 0.7, true)
            else
                GameTooltip:AddLine(L["Currently showing all mounts.\nClick to hide collected mounts."], 0.7, 0.7, 0.7, true)
            end
            GameTooltip:Show()
        end)
        filterBtn:SetScript("OnLeave", function(self)
            if not MCL_SETTINGS.hideCollectedMounts then
                MCLcore.Anim:BorderColor(self, NAV_STATE.normal.border, 0.16, "inOutQuad")
            end
            MCLcore.Anim:BackdropColor(self, NAV_STATE.normal.bg, 0.16, "inOutQuad")
            GameTooltip:Hide()
        end)
        filterBtn:SetScript("OnClick", function(self)
            MCL_SETTINGS.hideCollectedMounts = not MCL_SETTINGS.hideCollectedMounts
            updateFilterBtnState(self)
            C_Timer.After(0.05, function()
                if MCLcore.Frames and MCLcore.Frames.RefreshLayout then
                    MCLcore.Frames:RefreshLayout()
                end
            end)
        end)
    end

    return frame
end





function MCL_frames:createZoneDropsFrame(relativeFrame)
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth   = currentWidth - 40

    local frame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
    frame:SetWidth(availableWidth)
    frame:SetHeight(50)
    frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, 0)
    frame:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))
    frame.name = "Current Zone"

    
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -10)
    frame.title:SetText(L["Current Zone"])
    frame.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    frame.mapIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.mapIcon:SetSize(20, 20)
    frame.mapIcon:SetPoint("RIGHT", frame.title, "LEFT", -4, 0)
    frame.mapIcon:SetTexture("Interface\\Minimap\\Tracking\\None")

    
    frame.zoneLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.zoneLabel:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -4)
    frame.zoneLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    frame.mountContainer = CreateFrame("Frame", nil, frame)
    frame.mountContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -55)
    frame.mountContainer:SetWidth(availableWidth)
    frame.mountContainer:SetHeight(1) 

    
    MCLcore._zoneDropsFrame = frame

    
    local zoneWatcher = CreateFrame("Frame")
    zoneWatcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    zoneWatcher:RegisterEvent("ZONE_CHANGED")
    zoneWatcher:RegisterEvent("ZONE_CHANGED_INDOORS")
    zoneWatcher:SetScript("OnEvent", function()
        if frame:IsVisible() and MCLcore.Frames.RefreshZoneDrops then
            MCLcore.Frames:RefreshZoneDrops()
        end
    end)

    return frame
end




function MCL_frames:RefreshZoneDrops()
    local frame = MCLcore._zoneDropsFrame
    if not frame then return end

    local container = frame.mountContainer
    
    if container.rows then
        for _, row in ipairs(container.rows) do
            row:Hide()
            row:SetParent(nil)
        end
    end
    container.rows = {}

    
    local mapID = C_Map.GetBestMapForUnit("player")
    local mapInfo = mapID and C_Map.GetMapInfo(mapID)
    local zoneName = mapInfo and mapInfo.name or "Unknown"
    frame.zoneLabel:SetText(zoneName)

    
    local guideZones = MCL_GUIDE and MCL_GUIDE.zoneMounts
    local spellIds = guideZones and guideZones[mapID]
    if not spellIds or #spellIds == 0 then
        
        if mapInfo and mapInfo.parentMapID and mapInfo.parentMapID > 0 then
            spellIds = guideZones and guideZones[mapInfo.parentMapID]
        end
    end

    if not spellIds or #spellIds == 0 then
        
        local noData = container:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        noData:SetPoint("TOPLEFT", container, "TOPLEFT", 15, 0)
        noData:SetText(L["No drop mounts found for this zone."])
        noData:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local dummyRow = CreateFrame("Frame", nil, container)
        dummyRow:SetSize(1, 30)
        dummyRow.fontStr = noData
        table.insert(container.rows, dummyRow)
        frame:SetHeight(100)
        return
    end

    
    local guideLookup = MCL_GUIDE and MCL_GUIDE.mountLookup or {}
    local sorted = {}
    for _, sid in ipairs(spellIds) do
        local info = guideLookup[sid]
        if info then
            table.insert(sorted, info)
        end
    end
    table.sort(sorted, function(a, b)
        return (a.chance or 0) > (b.chance or 0)
    end)

    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local rowWidth = currentWidth - 70
    local yOffset = 0
    local uncollectedCount = 0
    local collectedCount = 0

    for _, info in ipairs(sorted) do
        local mountID = info.mountID
        if not mountID then
            
        else
            local mountName, spellID, icon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mountID)
            if mountName then
                
                local show = true
                if MCL_SETTINGS.hideCollectedMounts and isCollected then
                    show = false
                end

                if isCollected then
                    collectedCount = collectedCount + 1
                else
                    uncollectedCount = uncollectedCount + 1
                end

                if show then
                    local row = CreateFrame("Button", nil, container, "BackdropTemplate")
                    row:SetSize(rowWidth, 44)
                    row:SetPoint("TOPLEFT", container, "TOPLEFT", 10, yOffset)
                    row:SetBackdrop({
                        bgFile   = "Interface\\Buttons\\WHITE8x8",
                        edgeFile = "Interface\\Buttons\\WHITE8x8",
                        edgeSize = MCL_PixelEdge(row),
                    })

                    if isCollected then
                        row:SetBackdropColor(MCL_SHADE("SURFACE_SUCCESS", 0.6))
                        row:SetBackdropBorderColor(MCL_SHADE("BORDER_SUCCESS", 0.5))
                    else
                        row:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.8))
                        row:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
                    end

                    
                    row.icon = row:CreateTexture(nil, "ARTWORK")
                    row.icon:SetSize(32, 32)
                    row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
                    row.icon:SetTexture(icon)
                    if not isCollected then
                        row.icon:SetVertexColor(MCL_SHADE("TINT_DIM", 0.9))
                    end

                    
                    if isCollected then
                        row.check = row:CreateTexture(nil, "OVERLAY")
                        row.check:SetSize(14, 14)
                        row.check:SetPoint("BOTTOMRIGHT", row.icon, "BOTTOMRIGHT", 2, -2)
                        row.check:SetTexture(C.TEXTURES.CHECKBOX)
                        row.check:SetDesaturated(true)
                        row.check:SetVertexColor(unpack(COLORS.STATUS_HIGH))
                    end

                    
                    row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 8, 4)
                    row.nameText:SetText(mountName)
                    if isCollected then
                        row.nameText:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                    else
                        row.nameText:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
                    end

                    
                    row.sourceText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    row.sourceText:SetPoint("TOPLEFT", row.nameText, "BOTTOMLEFT", 0, -1)
                    local methodText = (MCL_GUIDE and MCL_GUIDE.GetMethodText) and MCL_GUIDE:GetMethodText(info.method) or info.method or "Unknown"
                    row.sourceText:SetText(methodText)
                    row.sourceText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                    
                    if info.chance and info.chance > 0 then
                        local pct = 100 / info.chance
                        local r, g, b
                        if pct >= 10 then
                            r, g, b = 0.3, 0.9, 0.3
                        elseif pct >= 1 then
                            r, g, b = 1, 0.85, 0.2
                        elseif pct >= 0.1 then
                            r, g, b = 1, 0.5, 0.15
                        else
                            r, g, b = 1, 0.25, 0.25
                        end
                        row.chanceText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                        row.chanceText:SetPoint("RIGHT", row, "RIGHT", -10, 4)
                        local pctStr = pct >= 1 and string.format("%d", pct) or (pct >= 0.1 and string.format("%.1f", pct) or string.format("%.2f", pct))
                        row.chanceText:SetText(string.format("1/%d (%s%%)", info.chance, pctStr))
                        row.chanceText:SetTextColor(r, g, b, 1)
                    end

                    
                    local npcName = info.lockBossName or (info.coords and info.coords[1] and info.coords[1].n)
                    if npcName then
                        row.npcText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                        row.npcText:SetPoint("TOPRIGHT", row.chanceText or row, row.chanceText and "BOTTOMRIGHT" or "RIGHT", 0, row.chanceText and -1 or -4)
                        row.npcText:SetText(npcName)
                        row.npcText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                    end

                    
                    if info.coords then
                        local bestCoord
                        for _, c in ipairs(info.coords) do
                            if c.m == mapID then
                                bestCoord = c
                                break
                            end
                        end
                        if bestCoord and bestCoord.x and bestCoord.y then
                            row.wpBtn = MCLcore.Widgets:CreateWaypointButton({
                                parent = row,
                                mapID  = bestCoord.m,
                                x      = bestCoord.x,
                                y      = bestCoord.y,
                                title  = mountName,
                                width  = 60,
                                anchor = { "RIGHT", row, "RIGHT", -10, -12 },
                                showIcon = false,
                            })
                        end
                    end

                    
                    row:SetScript("OnEnter", function(self)
                        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_HOVER))
                        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
                        
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        if spellID then
                            GameTooltip:SetSpellByID(spellID)
                        end
                        GameTooltip:Show()
                        
                        if MCLcore and MCLcore.MountCard and MCL_SETTINGS.enableMountCardHover then
                            local mountData = {
                                mountID = mountID,
                                id = mountID,
                                name = mountName,
                                category = "Current Zone",
                                section = zoneName
                            }
                            MCLcore.MountCard.ShowOnHover(mountData, self, 0.2)
                        end
                    end)
                    row:SetScript("OnLeave", function(self)
                        if isCollected then
                            self:SetBackdropColor(MCL_SHADE("SURFACE_SUCCESS", 0.6))
                            self:SetBackdropBorderColor(MCL_SHADE("BORDER_SUCCESS", 0.5))
                        else
                            self:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.8))
                            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
                        end
                        GameTooltip:Hide()
                    end)
                    row:SetScript("OnClick", function(self, button)
                        if button == "RightButton" then
                            if MCLcore and MCLcore.MountCard then
                                local mountData = {
                                    mountID = mountID,
                                    id = mountID,
                                    name = mountName,
                                    category = "Current Zone",
                                    section = zoneName
                                }
                                MCLcore.MountCard.Toggle(mountData, self)
                            end
                        elseif button == "MiddleButton" then
                            if isCollected then
                                CastSpellByName(mountName)
                            end
                        end
                    end)
                    row:RegisterForClicks("AnyUp")

                    table.insert(container.rows, row)
                    yOffset = yOffset - 50
                end
            end
        end
    end

    
    local totalInZone = uncollectedCount + collectedCount
    if totalInZone > 0 then
        frame.zoneLabel:SetText(string.format("%s  —  %d/%d " .. (L["collected"]),
            zoneName, collectedCount, totalInZone))
    end

    
    local totalHeight = math.abs(yOffset) + 70
    frame:SetHeight(math.max(totalHeight, 100))
    container:SetHeight(math.abs(yOffset) + 10)
end




function MCL_frames:createRepFilterFrame(relativeFrame)
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth   = currentWidth - 40

    local frame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
    frame:SetWidth(availableWidth)
    frame:SetHeight(50)
    frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, 0)
    frame:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))
    frame.name = "Reputation"

    
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -10)
    frame.title:SetText(L["Reputation Mounts"])
    frame.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    frame.repIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.repIcon:SetSize(20, 20)
    frame.repIcon:SetPoint("RIGHT", frame.title, "LEFT", -4, 0)
    frame.repIcon:SetTexture("Interface\\Icons\\Achievement_Reputation_08")

    
    frame.subLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.subLabel:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -4)
    frame.subLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    frame.canAfford = false
    frame.affordCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    frame.affordCheck:SetSize(24, 24)
    frame.affordCheck:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -8)
    frame.affordCheck:SetChecked(false)
    frame.affordCheck.text = frame.affordCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.affordCheck.text:SetPoint("RIGHT", frame.affordCheck, "LEFT", -4, 0)
    frame.affordCheck.text:SetText(L["Can Afford"])
    frame.affordCheck.text:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    frame.affordCheck:SetScript("OnClick", function(self)
        frame.canAfford = self:GetChecked()
        MCLcore.Frames:RefreshRepFilter()
    end)
    frame.affordCheck:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(L["Can Afford"], 1, 1, 1)
        GameTooltip:AddLine(L["Only show mounts you have the currency/gold to purchase right now."], 0.7, 0.78, 0.88, true)
        GameTooltip:Show()
    end)
    frame.affordCheck:SetScript("OnLeave", function() GameTooltip:Hide() end)

    
    frame.mountContainer = CreateFrame("Frame", nil, frame)
    frame.mountContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -55)
    frame.mountContainer:SetWidth(availableWidth)
    frame.mountContainer:SetHeight(1)

    MCLcore._repFilterFrame = frame
    return frame
end





function MCL_frames:RefreshRepFilter()
    local frame = MCLcore._repFilterFrame
    if not frame then return end

    local container = frame.mountContainer
    
    if container.rows then
        for _, row in ipairs(container.rows) do
            row:Hide()
            row:ClearAllPoints()
            row:SetParent(nil)
        end
    end
    container.rows = {}
    
    if container._noDataText then
        container._noDataText:Hide()
        container._noDataText:SetText("")
        container._noDataText = nil
    end

    
    if not MCL_GUIDE_REP_DATA then
        local noData = container:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        noData:SetPoint("TOPLEFT", container, "TOPLEFT", 15, 0)
        noData:SetText("MCL_Guide reputation data not loaded.")
        noData:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        container._noDataText = noData
        local dummyRow = CreateFrame("Frame", nil, container)
        dummyRow:SetSize(1, 30)
        table.insert(container.rows, dummyRow)
        frame:SetHeight(100)
        return
    end

    
    local STANDING_IDS = {
        Hated = 1, Hostile = 2, Unfriendly = 3, Neutral = 4,
        Friendly = 5, Honored = 6, Revered = 7, Exalted = 8,
    }
    local STANDING_LABELS = {
        [1]="Hated",[2]="Hostile",[3]="Unfriendly",[4]="Neutral",
        [5]="Friendly",[6]="Honored",[7]="Revered",[8]="Exalted",
    }

    
    local function GetRepStatus(repInfo)
        if not repInfo or not repInfo.factionId then return nil end
        local result = {
            factionName  = repInfo.factionName or L["Unknown"],
            isRenown     = repInfo.renown or false,
            isMet        = false,
            currentText  = L["Unknown"],
            requiredText = L["Unknown"],
        }
        if repInfo.renown then
            local required = repInfo.level or 0
            result.requiredText = L["Renown"] .. " " .. required
            if C_MajorFactions and C_MajorFactions.GetMajorFactionData then
                local data = C_MajorFactions.GetMajorFactionData(repInfo.factionId)
                if data then
                    local current = data.renownLevel or 0
                    result.currentText = L["Renown"] .. " " .. current
                    result.isMet = current >= required
                end
            end
        else
            local reqId = STANDING_IDS[repInfo.levelName] or 8
            result.requiredText = repInfo.levelName or L["Exalted"]
            if C_Reputation and C_Reputation.GetFactionDataByID then
                local data = C_Reputation.GetFactionDataByID(repInfo.factionId)
                if data then
                    local standingName = STANDING_LABELS[data.reaction] or (L["Standing"] .. " " .. (data.reaction or "?"))
                    local progressText = ""
                    if data.nextReactionThreshold and data.nextReactionThreshold > 0 then
                        progressText = " (" .. (data.currentStanding or 0) .. "/" .. data.nextReactionThreshold .. ")"
                    end
                    result.currentText = standingName .. progressText
                    result.isMet = (data.reaction or 0) >= reqId
                end
            elseif GetFactionInfoByID then
                local name, _, standingId = GetFactionInfoByID(repInfo.factionId)
                if name then
                    result.currentText = STANDING_LABELS[standingId] or "Unknown"
                    result.isMet = (standingId or 0) >= reqId
                end
            end
        end
        return result
    end

    
    local function CanAffordMount(spellId)
        local costs = MCL_GUIDE_CURRENCY_DATA and MCL_GUIDE_CURRENCY_DATA[spellId]
        
        if not costs and MCL_GUIDE_DATA and MCL_GUIDE_DATA.mounts and MCL_GUIDE_DATA.mounts[spellId] then
            local itemId = MCL_GUIDE_DATA.mounts[spellId].itemId
            if itemId then
                costs = MCL_GUIDE_CURRENCY_DATA[itemId]
            end
        end
        if not costs and MCL_GUIDE and MCL_GUIDE.mountLookup and MCL_GUIDE.mountLookup[spellId] then
            local guideEntry = MCL_GUIDE.mountLookup[spellId]
            if guideEntry.itemId then
                costs = MCL_GUIDE_CURRENCY_DATA[guideEntry.itemId]
            end
        end
        if not costs then return true end  
        for _, cost in ipairs(costs) do
            if cost.type == "gold" then
                local playerGold = GetMoney() or 0
                local needed = (cost.amount or 0) * 10000  
                if playerGold < needed then return false end
            elseif cost.type == "currency" then
                if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
                    local info = C_CurrencyInfo.GetCurrencyInfo(cost.id)
                    if info then
                        if (info.quantity or 0) < (cost.amount or 0) then return false end
                    else
                        return false
                    end
                end
            elseif cost.type == "item" then
                local count = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(cost.id, true) or GetItemCount(cost.id, true) or 0
                if count < (cost.amount or 0) then return false end
            end
        end
        return true
    end

    
    local mounts = {}
    local playerFaction = UnitFactionGroup("player")
    for spellId, repInfo in pairs(MCL_GUIDE_REP_DATA) do
        local mountID = C_MountJournal.GetMountFromSpell(spellId)
        if mountID and mountID > 0 then
            local mountName, mountSpellID, icon, _, _, _, _, _, isFactionSpecific, faction, _, isCollected = C_MountJournal.GetMountInfoByID(mountID)
            if mountName then
                local show = true
                if isFactionSpecific then
                    if (faction == 0 and playerFaction ~= "Horde") or (faction == 1 and playerFaction ~= "Alliance") then
                        show = false
                    end
                end
                if show then
                    local repStatus = GetRepStatus(repInfo)
                    local isMet = repStatus and repStatus.isMet or false
                    
                    if isMet and not isCollected then
                        table.insert(mounts, {
                            spellId     = spellId,
                            mountID     = mountID,
                            mountName   = mountName,
                            icon        = icon,
                            isCollected = isCollected,
                            repInfo     = repInfo,
                            repStatus   = repStatus,
                            factionName = repInfo.factionName or "Unknown",
                            isRenown    = repInfo.renown or false,
                            canAfford   = CanAffordMount(spellId),
                        })
                    end
                end
            end
        end
    end

    
    table.sort(mounts, function(a, b)
        if a.factionName ~= b.factionName then
            return a.factionName < b.factionName
        end
        return a.mountName < b.mountName
    end)

    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local rowWidth = currentWidth - 70
    local yOffset = 0
    local shownCount = 0
    local lastFaction = nil

    for _, m in ipairs(mounts) do
        
        if frame.canAfford and not m.canAfford then
            
        else
            
            if m.factionName ~= lastFaction then
                lastFaction = m.factionName
                local header = CreateFrame("Frame", nil, container)
                header:SetSize(rowWidth, 24)
                header:SetPoint("TOPLEFT", container, "TOPLEFT", 10, yOffset - 6)
                header.text = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                header.text:SetPoint("LEFT", header, "LEFT", 0, 0)
                local headerLabel = m.factionName
                if m.isRenown then
                    headerLabel = headerLabel .. "  |cFF1FB7EB(Renown)|r"
                end
                header.text:SetText(headerLabel)
                header.text:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
                header.line = header:CreateTexture(nil, "ARTWORK")
                header.line:SetHeight(1)
                header.line:SetPoint("LEFT", header.text, "RIGHT", 8, 0)
                header.line:SetPoint("RIGHT", header, "RIGHT", 0, 0)
                header.line:SetColorTexture(MCL_SHADE("BORDER_DEFAULT", 0.5))
                table.insert(container.rows, header)
                yOffset = yOffset - 30
            end

            
            local row = CreateFrame("Button", nil, container, "BackdropTemplate")
            row:SetSize(rowWidth, 44)
            row:SetPoint("TOPLEFT", container, "TOPLEFT", 10, yOffset)
            row:SetBackdrop({
                bgFile   = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = MCL_PixelEdge(row),
            })
            row:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.8))
            row:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))

            
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(32, 32)
            row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
            row.icon:SetTexture(m.icon)
            row.icon:SetVertexColor(MCL_SHADE("TINT_DIM", 0.9))

            
            row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 8, 4)
            row.nameText:SetText(m.mountName)
            row.nameText:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))

            
            local reqLabel
            if m.isRenown then
                reqLabel = L["Renown"] .. " " .. (m.repInfo.level or "?")
            else
                reqLabel = m.repInfo.levelName or L["Exalted"]
            end
            row.reqText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.reqText:SetPoint("TOPLEFT", row.nameText, "BOTTOMLEFT", 0, -1)
            row.reqText:SetText(m.factionName .. " — " .. reqLabel)
            row.reqText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            
            local costs = MCL_GUIDE_CURRENCY_DATA and MCL_GUIDE_CURRENCY_DATA[m.spellId]
            if costs then
                local costParts = {}
                for _, cost in ipairs(costs) do
                    if cost.type == "gold" then
                        table.insert(costParts, string.format("%dg", cost.amount))
                    elseif cost.type == "currency" then
                        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(cost.id)
                        local cname = info and info.name or (L["Currency"] .. " " .. cost.id)
                        local have = info and info.quantity or 0
                        table.insert(costParts, string.format("%d/%d %s", have, cost.amount, cname))
                    elseif cost.type == "item" then
                        local iname = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(cost.id) or (L["Item"] .. " " .. cost.id)
                        local have = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(cost.id, true) or GetItemCount(cost.id, true) or 0
                        table.insert(costParts, string.format("%d/%d %s", have, cost.amount, iname))
                    end
                end
                if #costParts > 0 then
                    row.costText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    row.costText:SetPoint("RIGHT", row, "RIGHT", -10, 0)
                    row.costText:SetText(table.concat(costParts, "  "))
                    if m.canAfford then
                        row.costText:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                    else
                        row.costText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
                    end
                end
            end

            
            local spellId = m.spellId
            local mountID = m.mountID
            local mountName = m.mountName
            row:SetScript("OnEnter", function(self)
                self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_HOVER))
                self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if spellId then GameTooltip:SetSpellByID(spellId) end
                GameTooltip:Show()
                if MCLcore and MCLcore.MountCard and MCL_SETTINGS.enableMountCardHover then
                    MCLcore.MountCard.ShowOnHover({
                        mountID = mountID, id = mountID, name = mountName,
                        category = "Reputation", section = "Reputation"
                    }, self, 0.2)
                end
            end)
            row:SetScript("OnLeave", function(self)
                self:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.8))
                self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
                GameTooltip:Hide()
            end)
            row:SetScript("OnClick", function(self, button)
                if button == "RightButton" then
                    if MCLcore and MCLcore.MountCard then
                        MCLcore.MountCard.Toggle({
                            mountID = mountID, id = mountID, name = mountName,
                            category = "Reputation", section = "Reputation"
                        }, self)
                    end
                end
            end)
            row:RegisterForClicks("AnyUp")

            table.insert(container.rows, row)
            yOffset = yOffset - 50
            shownCount = shownCount + 1
        end
    end

    
    local totalUnlocked = #mounts
    frame.subLabel:SetText(string.format(L["%d unlocked uncollected"], totalUnlocked) ..
        (frame.canAfford and string.format("  —  " .. L["%d affordable"], shownCount) or ""))

    if shownCount == 0 then
        local noData = container:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        noData:SetPoint("TOPLEFT", container, "TOPLEFT", 15, 0)
        if frame.canAfford then
            noData:SetText(L["No affordable mounts found. Uncheck 'Can Afford' to see all unlocked mounts."])
        elseif totalUnlocked == 0 then
            noData:SetText(L["No unlocked uncollected reputation mounts found."])
        end
        noData:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        container._noDataText = noData
        local dummyRow = CreateFrame("Frame", nil, container)
        dummyRow:SetSize(1, 30)
        table.insert(container.rows, dummyRow)
    end

    
    local totalHeight = math.abs(yOffset) + 70
    frame:SetHeight(math.max(totalHeight, 100))
    container:SetHeight(math.abs(yOffset) + 10)
end




function MCL_frames:createAboutFrame(relativeFrame)
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth   = currentWidth - 40

    local frame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
    frame:SetWidth(availableWidth)
    frame:SetHeight(700)
    frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, 0)
    frame:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))
    frame.name = "About"

    
    local function createCard(parent, title, yOffset, height)
        local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        card:SetWidth(availableWidth)
        card:SetHeight(height)
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset)
        card:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(card),
        })
        card:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.9))
        card:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))

        local header = CreateFrame("Frame", nil, card, "BackdropTemplate")
        header:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
        header:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -1)
        header:SetHeight(26)
        header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        header:SetBackdropColor(unpack(MCL_COLORS.SURFACE_WINDOW))

        local headerText = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        headerText:SetPoint("LEFT", header, "LEFT", 10, 0)
        headerText:SetText(title)
        headerText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        local accent = card:CreateTexture(nil, "ARTWORK")
        accent:SetHeight(1)
        accent:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
        accent:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
        accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.3))

        return card
    end

    
    local function createLinkRow(parent, yOff, label, url)
        local row = CreateFrame("Frame", nil, parent)
        row:SetHeight(22)
        row:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOff)
        row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -12, yOff)

        local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        lbl:SetPoint("LEFT", row, "LEFT", 0, 0)
        lbl:SetText(label)
        lbl:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        local link = CreateFrame("Button", nil, row)
        link:SetPoint("LEFT", lbl, "RIGHT", 6, 0)
        link:SetSize(math.min(400, availableWidth - 160), 18)
        link.text = link:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        link.text:SetPoint("LEFT")
        link.text:SetText("|cFF1FB7EB" .. url .. "|r")
        link.text:SetJustifyH("LEFT")
        link:SetScript("OnClick", function()
            if KethoEditBox_Show then
                KethoEditBox_Show(url)
            end
        end)
        link:SetScript("OnEnter", function(self)
            self.text:SetText("|cFF66DDFF" .. url .. "|r")
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(L["Click to copy link"], 1, 1, 1)
            GameTooltip:Show()
        end)
        link:SetScript("OnLeave", function(self)
            self.text:SetText("|cFF1FB7EB" .. url .. "|r")
            GameTooltip:Hide()
        end)

        return row
    end

    local yOffset = -10

    
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, yOffset)
    frame.title:SetText(L["About MCL"])
    frame.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    frame.aboutIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.aboutIcon:SetSize(20, 20)
    frame.aboutIcon:SetPoint("RIGHT", frame.title, "LEFT", -4, 0)
    frame.aboutIcon:SetTexture("Interface\\AddOns\\MCL\\mcl-logo-32")

    
    local versionText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    versionText:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -4)
    versionText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    local tocVersion = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("MCL", "Version")
    versionText:SetText(L["Version:"] .. " " .. (tocVersion or "unknown"))

    yOffset = -50

    
    
    
    local disclaimerCard = createCard(frame, L["Data Disclaimer"], yOffset, 150)

    local disclaimerText = L["DATA_DISCLAIMER"]
    local disclaimerLines = {}
    for line in disclaimerText:gmatch("([^\n]*)\n?") do
        table.insert(disclaimerLines, line)
    end

    local textY = -34
    for _, line in ipairs(disclaimerLines) do
        local fs = disclaimerCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("TOPLEFT", disclaimerCard, "TOPLEFT", 12, textY)
        fs:SetPoint("RIGHT", disclaimerCard, "RIGHT", -12, 0)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        fs:SetSpacing(2)
        if line == "" then
            textY = textY - 6
        else
            fs:SetText(line)
            fs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            textY = textY - 16
        end
    end

    disclaimerCard:SetHeight(math.abs(textY) + 10)
    yOffset = yOffset - disclaimerCard:GetHeight() - 12

    
    
    
    local helpCard = createCard(frame, L["Help Improve MCL"], yOffset, 180)

    local helpText = L["HELP_IMPROVE_BODY"]
    local helpLines = {}
    for line in helpText:gmatch("([^\n]*)\n?") do
        table.insert(helpLines, line)
    end

    textY = -34
    for _, line in ipairs(helpLines) do
        local fs = helpCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("TOPLEFT", helpCard, "TOPLEFT", 12, textY)
        fs:SetPoint("RIGHT", helpCard, "RIGHT", -12, 0)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        fs:SetSpacing(2)
        if line == "" then
            textY = textY - 6
        else
            fs:SetText(line)
            fs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            textY = textY - 16
        end
    end

    textY = textY - 8

    
    createLinkRow(helpCard, textY, "|cFF5865F2\226\151\143|r  Discord:", "https://discord.gg/ak2gma8enk")
    textY = textY - 26

    
    createLinkRow(helpCard, textY, "|cFFF16436\226\151\143|r  CurseForge:", "https://www.curseforge.com/wow/addons/mount-collection-log-mcl")
    textY = textY - 26

    textY = textY - 0

    helpCard:SetHeight(math.abs(textY) + 10)
    yOffset = yOffset - helpCard:GetHeight() - 12

    
    
    
    local creditsCard = createCard(frame, L["Credits"], yOffset, 100)

    local creditsText = L["CREDITS_BODY"]
    local creditsLines = {}
    for line in creditsText:gmatch("([^\n]*)\n?") do
        table.insert(creditsLines, line)
    end

    textY = -34
    for _, line in ipairs(creditsLines) do
        local fs = creditsCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("TOPLEFT", creditsCard, "TOPLEFT", 12, textY)
        fs:SetPoint("RIGHT", creditsCard, "RIGHT", -12, 0)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        fs:SetSpacing(2)
        if line == "" then
            textY = textY - 6
        else
            fs:SetText(line)
            fs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            textY = textY - 16
        end
    end

    creditsCard:SetHeight(math.abs(textY) + 10)
    yOffset = yOffset - creditsCard:GetHeight() - 12

    
    frame:SetHeight(math.abs(yOffset) + 20)

    return frame
end


function MCL_frames:createSettingsFrame(relativeFrame)
    
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth = currentWidth - 40  
    
    local frame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
    frame:SetWidth(availableWidth)
    frame:SetHeight(750)
    frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, 0)
    frame:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))
    
    
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -10)
    frame.title:SetText(L["Settings"])
    frame.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    frame.name = "Settings"
    
    
    frame.sectionIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.sectionIcon:SetSize(20, 20)
    frame.sectionIcon:SetPoint("RIGHT", frame.title, "LEFT", -4, 0)
    frame.sectionIcon:SetTexture("Interface\\AddOns\\MCL\\icons\\settings.blp")
    
    
    
    
    local function createCard(parent, title, yOffset, height)
        local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        card:SetWidth(availableWidth)
        card:SetHeight(height)
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset)
        card:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(card)
        })
        card:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.9))
        card:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
        
        
        local header = CreateFrame("Frame", nil, card, "BackdropTemplate")
        header:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
        header:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -1)
        header:SetHeight(26)
        header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        header:SetBackdropColor(unpack(MCL_COLORS.SURFACE_WINDOW))
        
        local headerText = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        headerText:SetPoint("LEFT", header, "LEFT", 10, 0)
        headerText:SetText(title)
        headerText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        
        
        local accent = card:CreateTexture(nil, "ARTWORK")
        accent:SetHeight(1)
        accent:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
        accent:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
        accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.3))
        
        return card
    end
    
    
    
    
    local function styleCheckbox(checkbox)
        checkbox:SetNormalTexture("")
        checkbox:SetPushedTexture("")
        checkbox:SetHighlightTexture("")
        checkbox:SetCheckedTexture("")
        
        local bg = checkbox:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(MCL_SHADE("SURFACE_WINDOW", 0.8))
        
        local border = CreateFrame("Frame", nil, checkbox, "BackdropTemplate")
        border:SetPoint("TOPLEFT", -1, 1)
        border:SetPoint("BOTTOMRIGHT", 1, -1)
        border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = MCL_PixelEdge(border) })
        border:SetBackdropBorderColor(MCL_SHADE("BORDER_DEFAULT", 1))
        checkbox.borderFrame = border
        
        
        local check = checkbox:CreateTexture(nil, "OVERLAY")
        check:SetSize(14, 14)
        check:SetPoint("CENTER")
        check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        check:SetDesaturated(true)
        check:SetVertexColor(unpack(MCL_COLORS.TINT_ACCENT))
        check:Hide()
        checkbox.checkMark = check
        
        local function updateVisuals()
            if checkbox:GetChecked() then
                bg:SetColorTexture(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
                border:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
                check:Show()
            else
                bg:SetColorTexture(MCL_SHADE("SURFACE_WINDOW", 0.8))
                border:SetBackdropBorderColor(MCL_SHADE("BORDER_DEFAULT", 1))
                check:Hide()
            end
        end
        
        checkbox:SetScript("OnClick", function(self)
            updateVisuals()
            if self.originalOnClick then self.originalOnClick(self) end
        end)
        checkbox:SetScript("OnEnter", function(self)
            border:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
        end)
        checkbox:SetScript("OnLeave", function(self)
            updateVisuals()
        end)
        
        updateVisuals()
        return updateVisuals
    end
    
    
    
    
    local function styleSlider(slider, showInputBox, isPercentage)
        local thumb = slider:GetThumbTexture()
        if thumb then
            thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
            thumb:SetSize(12, 16)
            thumb:SetVertexColor(unpack(MCL_COLORS.TINT_ACCENT))
        end
        
        slider:EnableMouse(true)
        slider:EnableMouseWheel(true)
        
        
        local trackBg = slider:CreateTexture(nil, "BACKGROUND")
        trackBg:SetColorTexture(unpack(MCL_COLORS.SURFACE_WINDOW))
        trackBg:SetHeight(4)
        trackBg:SetPoint("LEFT", slider, "LEFT", 10, 0)
        trackBg:SetPoint("RIGHT", slider, "RIGHT", -10, 0)
        
        
        local trackBorder = CreateFrame("Frame", nil, slider, "BackdropTemplate")
        trackBorder:SetPoint("TOPLEFT", trackBg, "TOPLEFT", -1, 1)
        trackBorder:SetPoint("BOTTOMRIGHT", trackBg, "BOTTOMRIGHT", 1, -1)
        trackBorder:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = MCL_PixelEdge(trackBorder) })
        trackBorder:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
        
        
        local progress = slider:CreateTexture(nil, "ARTWORK")
        progress:SetColorTexture(MCL_SHADE("SURFACE_ACCENT_STRONG", 0.8))
        progress:SetHeight(4)
        progress:SetPoint("LEFT", trackBg, "LEFT")
        
        local function updateProgress()
            local value = slider:GetValue()
            local min, max = slider:GetMinMaxValues()
            if max > min then
                local pct = (value - min) / (max - min)
                local w = trackBg:GetWidth() * pct
                if w < 1 then w = 1 end
                progress:SetWidth(w)
            end
        end
        
        
        if showInputBox then
            local inputBox = CreateFrame("EditBox", nil, slider:GetParent(), "BackdropTemplate")
            inputBox:SetSize(50, 22)
            inputBox:SetPoint("LEFT", slider, "RIGHT", 10, 0)
            inputBox:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = MCL_PixelEdge(inputBox)
            })
            inputBox:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.9))
            inputBox:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
            inputBox:SetFontObject(GameFontHighlightSmall)
            inputBox:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            inputBox:SetJustifyH("CENTER")
            inputBox:SetAutoFocus(false)
            inputBox:SetNumeric(true)
            
            local function getDisplayValue(v)
                return isPercentage and tostring(math.floor(v * 100)) or tostring(math.floor(v))
            end
            local function getSliderValue(d)
                local n = tonumber(d)
                if not n then return nil end
                return isPercentage and n / 100 or n
            end
            
            inputBox:SetText(getDisplayValue(slider:GetValue()))
            inputBox:SetScript("OnEnterPressed", function(self)
                local sv = getSliderValue(self:GetText())
                if sv then
                    local mn, mx = slider:GetMinMaxValues()
                    slider:SetValue(math.max(mn, math.min(mx, sv)))
                    self:SetText(getDisplayValue(slider:GetValue()))
                end
                self:ClearFocus()
            end)
            inputBox:SetScript("OnEscapePressed", function(self)
                self:SetText(getDisplayValue(slider:GetValue())); self:ClearFocus()
            end)
            inputBox:SetScript("OnEditFocusLost", function(self)
                self:SetText(getDisplayValue(slider:GetValue()))
            end)
            
            
            inputBox:SetScript("OnEditFocusGained", function(self)
                self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
            end)
            
            slider.inputBox = inputBox
            slider.getDisplayValue = getDisplayValue
        end
        
        slider:SetScript("OnValueChanged", function(self, value)
            updateProgress()
            if self.inputBox and self.getDisplayValue then
                self.inputBox:SetText(self.getDisplayValue(value))
            end
            if self.originalOnValueChanged then self.originalOnValueChanged(self, value) end
        end)
        slider:SetScript("OnMouseWheel", function(self, delta)
            local step = self:GetValueStep()
            local mn, mx = self:GetMinMaxValues()
            self:SetValue(math.max(mn, math.min(mx, self:GetValue() + delta * step)))
        end)
        
        updateProgress()
    end
    
    local yPos = -45

    
    
    
    
    
    
    local styleCard = createCard(frame, L["Art Style"], yPos, 90)

    local styleNow = styleCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    styleNow:SetPoint("TOPLEFT", styleCard, "TOPLEFT", 12, -38)
    local function refreshStyleLabel()
        local C = MCLcore.C
        local theme = C and C.ActiveTheme and C.ActiveTheme()
        local name = theme and (L[theme.name] or theme.name) or "?"
        styleNow:SetText((L["Art Style"] or "Art Style") .. ": |cFFFFFFFF" .. name .. "|r")
    end
    refreshStyleLabel()
    styleNow:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

    local styleBtn = CreateFrame("Button", nil, styleCard, "BackdropTemplate")
    styleBtn:SetSize(130, 24)
    styleBtn:SetPoint("TOPRIGHT", styleCard, "TOPRIGHT", -12, -34)
    styleBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(styleBtn)
    })
    styleBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_RAISED))
    styleBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
    local styleBtnText = styleBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    styleBtnText:SetPoint("CENTER")
    styleBtnText:SetText(L["Change Style"] or "Change Style...")
    styleBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    styleBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_HOVER))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
    end)
    styleBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_RAISED))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
    end)
    styleBtn:SetScript("OnClick", function()
        if MCLcore.StylePicker then
            MCLcore.StylePicker:Show(true)
        end
    end)

    local styleHint = styleCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    styleHint:SetPoint("TOPLEFT", styleCard, "TOPLEFT", 12, -60)
    styleHint:SetText(L["Art Style Desc"] or "Choose how MCL is drawn.")
    styleHint:SetTextColor(unpack(MCL_COLORS.TEXT_MUTED))

    yPos = yPos - 100

    
    
    
    
    
    local displayCard = createCard(frame, L["Display Options"], yPos, 350)
    
    local displayY = -34
    
    
    local hideCheck = CreateFrame("CheckButton", nil, displayCard)
    hideCheck:SetSize(18, 18)
    hideCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    hideCheck:SetChecked(MCL_SETTINGS.hideCollectedMounts or false)
    hideCheck.originalOnClick = function(self) MCL_SETTINGS.hideCollectedMounts = self:GetChecked() end
    styleCheckbox(hideCheck)
    local hideLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    hideLabel:SetPoint("LEFT", hideCheck, "RIGHT", 8, 0)
    hideLabel:SetText(L["Hide Collected Mounts"])
    hideLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30
    
    
    local unobtCheck = CreateFrame("CheckButton", nil, displayCard)
    unobtCheck:SetSize(18, 18)
    unobtCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    unobtCheck:SetChecked(not MCL_SETTINGS.unobtainable)
    unobtCheck.originalOnClick = function(self) MCL_SETTINGS.unobtainable = not self:GetChecked() end
    styleCheckbox(unobtCheck)
    local unobtLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    unobtLabel:SetPoint("LEFT", unobtCheck, "RIGHT", 8, 0)
    unobtLabel:SetText(L["Show Unobtainable Mounts"])
    unobtLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30
    
    
    local hoverCheck = CreateFrame("CheckButton", nil, displayCard)
    hoverCheck:SetSize(18, 18)
    hoverCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    hoverCheck:SetChecked(not (MCL_SETTINGS.enableMountCardHover == false))
    hoverCheck.originalOnClick = function(self) MCL_SETTINGS.enableMountCardHover = self:GetChecked() end
    styleCheckbox(hoverCheck)
    local hoverLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    hoverLabel:SetPoint("LEFT", hoverCheck, "RIGHT", 8, 0)
    hoverLabel:SetText(L["Enable Mount Card on Hover"])
    hoverLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30

    
    
    
    
    
    local animCheck = CreateFrame("CheckButton", nil, displayCard)
    animCheck:SetSize(18, 18)
    animCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    animCheck:SetChecked(not (MCL_SETTINGS.enableAnimations == false))
    animCheck.originalOnClick = function(self)
        MCL_SETTINGS.enableAnimations = self:GetChecked()
        
        if not MCL_SETTINGS.enableAnimations and MCLcore.Anim then
            MCLcore.Anim:StopAll()
        end
    end
    styleCheckbox(animCheck)
    local animLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    animLabel:SetPoint("LEFT", animCheck, "RIGHT", 8, 0)
    animLabel:SetText(L["Enable Animations"])
    animLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30

    
    local readyCheck = CreateFrame("CheckButton", nil, displayCard)
    readyCheck:SetSize(18, 18)
    readyCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    readyCheck:SetChecked(MCL_SETTINGS.showReadyToast and true or false)
    readyCheck.originalOnClick = function(self)
        MCL_SETTINGS.showReadyToast = self:GetChecked() and true or false
        
        
        if MCL_SETTINGS.showReadyToast and MCLcore.Toast and MCLcore.Toast.ShowReady then
            MCLcore.Toast:ShowReady()
        end
    end
    styleCheckbox(readyCheck)
    local readyLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    readyLabel:SetPoint("LEFT", readyCheck, "RIGHT", 8, 0)
    readyLabel:SetText(L["Show a message when MCL is ready"])
    readyLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 34

    
    
    
    
    
    
    local scaleLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    scaleLabel:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    scaleLabel:SetText((L["Window Scale"]) .. ": "
        .. math.floor((MCL_SETTINGS.uiScale or 1) * 100 + 0.5) .. "%")
    scaleLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

    local uiScaleSlider = CreateFrame("Slider", nil, displayCard)
    uiScaleSlider:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY - 24)
    uiScaleSlider:SetOrientation("HORIZONTAL")
    uiScaleSlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
    uiScaleSlider:SetMinMaxValues(C.UI_SCALE_MIN, C.UI_SCALE_MAX)
    uiScaleSlider:SetValue(MCL_SETTINGS.uiScale or 1)
    uiScaleSlider:SetValueStep(0.05)
    uiScaleSlider:SetObeyStepOnDrag(true)
    uiScaleSlider:SetWidth(200)
    uiScaleSlider:SetHeight(20)

    local scaleMinLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    scaleMinLabel:SetPoint("LEFT", uiScaleSlider, "LEFT", 0, -15)
    scaleMinLabel:SetText(math.floor(C.UI_SCALE_MIN * 100) .. "%")
    scaleMinLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    local scaleMaxLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    scaleMaxLabel:SetPoint("RIGHT", uiScaleSlider, "RIGHT", 0, -15)
    scaleMaxLabel:SetText(math.floor(C.UI_SCALE_MAX * 100) .. "%")
    scaleMaxLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    
    
    
    
    
    local function ApplyPendingScale()
        local pending = uiScaleSlider.pendingScale
        if not pending then return end
        uiScaleSlider.pendingScale = nil
        MCL_SETTINGS.uiScale = pending
        C.ApplyUIScale(pending)
    end

    uiScaleSlider.originalOnValueChanged = function(self, value)
        value = math.floor(value * 20 + 0.5) / 20
        self.pendingScale = value
        scaleLabel:SetText((L["Window Scale"]) .. ": "
            .. math.floor(value * 100 + 0.5) .. "%")

        self.applyToken = (self.applyToken or 0) + 1
        local token = self.applyToken
        C_Timer.After(0.5, function()
            if self.applyToken == token then ApplyPendingScale() end
        end)
    end
    styleSlider(uiScaleSlider, true)
    uiScaleSlider:HookScript("OnMouseUp", ApplyPendingScale)

    displayY = displayY - 76

    
    local mmIcon = MCLcore.minimapIcon
    local mmAddon = MCLcore.minimapAddon
    local minimapCheck = CreateFrame("CheckButton", nil, displayCard)
    minimapCheck:SetSize(18, 18)
    minimapCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    minimapCheck:SetChecked(mmAddon and mmAddon.db and not mmAddon.db.profile.minimap.hide or false)
    minimapCheck.originalOnClick = function(self)
        if mmAddon and mmAddon.db then
            mmAddon.db.profile.minimap.hide = not self:GetChecked()
            if self:GetChecked() then
                if mmIcon then mmIcon:Show("MCL!") end
            else
                if mmIcon then mmIcon:Hide("MCL!") end
            end
        end
    end
    styleCheckbox(minimapCheck)
    local minimapLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    minimapLabel:SetPoint("LEFT", minimapCheck, "RIGHT", 8, 0)
    minimapLabel:SetText(L["Show Minimap Icon"])
    minimapLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30

    
    local totalBarCheck = CreateFrame("CheckButton", nil, displayCard)
    totalBarCheck:SetSize(18, 18)
    totalBarCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    totalBarCheck:SetChecked(MCL_SETTINGS.hideTotalMounts or false)
    totalBarCheck.originalOnClick = function(self)
        MCL_SETTINGS.hideTotalMounts = self:GetChecked()
        if not self.reloadNote then
            self.reloadNote = displayCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            self.reloadNote:SetPoint("LEFT", self, "RIGHT", 180, 0)
            self.reloadNote:SetText("|cFFFF6B6BReload UI required (/reload)|r")
        end
        self.reloadNote:Show()
    end
    styleCheckbox(totalBarCheck)
    local totalBarLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    totalBarLabel:SetPoint("LEFT", totalBarCheck, "RIGHT", 8, 0)
    totalBarLabel:SetText(L["Hide Total Mounts Bar"])
    totalBarLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    displayY = displayY - 30

    
    local hiddenCheck = CreateFrame("CheckButton", nil, displayCard)
    hiddenCheck:SetSize(18, 18)
    hiddenCheck:SetPoint("TOPLEFT", displayCard, "TOPLEFT", 12, displayY)
    hiddenCheck:SetChecked(MCL_SETTINGS.enableHiddenMounts or false)
    hiddenCheck.originalOnClick = function(self)
        MCL_SETTINGS.enableHiddenMounts = self:GetChecked()
        
        C_Timer.After(0, function()
            if MCLcore.Frames and MCLcore.Frames.RefreshLayout then
                MCLcore.Frames:RefreshLayout()
            end
        end)
    end
    styleCheckbox(hiddenCheck)
    local hiddenSettingLabel = displayCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    hiddenSettingLabel:SetPoint("LEFT", hiddenCheck, "RIGHT", 8, 0)
    hiddenSettingLabel:SetText(L["Enable Hidden Mounts"])
    hiddenSettingLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

    yPos = yPos - 360
    
    
    
    
    local layoutCard = createCard(frame, L["Layout Options"], yPos, 120)
    
    local mountsLabel = layoutCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    mountsLabel:SetPoint("TOPLEFT", layoutCard, "TOPLEFT", 12, -34)
    mountsLabel:SetText((L["Mounts Per Row"]) .. ": " .. (MCL_SETTINGS.mountsPerRow or 12))
    mountsLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    
    local mountsSlider = CreateFrame("Slider", nil, layoutCard)
    mountsSlider:SetPoint("TOPLEFT", layoutCard, "TOPLEFT", 12, -58)
    mountsSlider:SetOrientation("HORIZONTAL")
    mountsSlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
    mountsSlider:SetMinMaxValues(6, 24)
    mountsSlider:SetValue(MCL_SETTINGS.mountsPerRow or 12)
    mountsSlider:SetValueStep(1)
    mountsSlider:SetObeyStepOnDrag(true)
    mountsSlider:SetWidth(200)
    mountsSlider:SetHeight(20)
    
    
    local mprMin = layoutCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mprMin:SetPoint("LEFT", mountsSlider, "LEFT", 0, -15)
    mprMin:SetText("6")
    mprMin:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    local mprMax = layoutCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mprMax:SetPoint("RIGHT", mountsSlider, "RIGHT", 0, -15)
    mprMax:SetText("24")
    mprMax:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    
    mountsSlider.originalOnValueChanged = function(self, value)
        MCL_SETTINGS.mountsPerRow = math.floor(value)
        mountsLabel:SetText((L["Mounts Per Row"]) .. ": " .. MCL_SETTINGS.mountsPerRow)
        if not self.reloadNote then
            self.reloadNote = layoutCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            self.reloadNote:SetPoint("TOPLEFT", mountsSlider, "BOTTOMLEFT", 0, -20)
            self.reloadNote:SetText("|cFFFF6B6BReload UI required (/reload)|r")
        end
        self.reloadNote:Show()
    end
    styleSlider(mountsSlider, true)
    
    yPos = yPos - 130
    
    
    
    
    local progressCard = createCard(frame, L["Progress Bar Options"], yPos, 240)
    
    
    if not MCLcore.media then
        local success, media = pcall(LibStub, "LibSharedMedia-3.0")
        if success and media then MCLcore.media = media end
    end
    
    if MCLcore.media then
        local texLabel = progressCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        texLabel:SetPoint("TOPLEFT", progressCard, "TOPLEFT", 12, -34)
        texLabel:SetText(L["Progress Bar Texture"])
        texLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        
        
        local ddBtn = CreateFrame("Button", nil, progressCard, "BackdropTemplate")
        ddBtn:SetSize(220, 30)
        ddBtn:SetPoint("TOPLEFT", progressCard, "TOPLEFT", 12, -54)
        ddBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(ddBtn)
        })
        ddBtn:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.9))
        ddBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
        
        
        local ddPreview = ddBtn:CreateTexture(nil, "ARTWORK")
        ddPreview:SetSize(190, 14)
        ddPreview:SetPoint("LEFT", ddBtn, "LEFT", 8, 0)
        
        local ddText = ddBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ddText:SetPoint("CENTER", ddPreview, "CENTER")
        ddText:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
        
        
        local ddShadow = ddBtn:CreateFontString(nil, "BACKGROUND", "GameFontHighlightSmall")
        ddShadow:SetPoint("CENTER", ddPreview, "CENTER", 1, -1)
        ddShadow:SetTextColor(MCL_SHADE("TEXT_INVERSE", 0.8))
        
        
        local ddArrow = ddBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ddArrow:SetPoint("RIGHT", ddBtn, "RIGHT", -8, 0)
        ddArrow:SetText("\226\150\188")  
        ddArrow:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        
        
        local curTex = MCL_SETTINGS.statusBarTexture or "Blizzard"
        ddText:SetText(curTex)
        ddShadow:SetText(curTex)
        local curFile = MCLcore.media:Fetch("statusbar", curTex)
        if curFile then ddPreview:SetTexture(curFile) end
        
        
        local ddList = CreateFrame("Frame", nil, progressCard, "BackdropTemplate")
        ddList:SetSize(220, 250)
        ddList:SetPoint("TOPLEFT", ddBtn, "BOTTOMLEFT", 0, -2)
        ddList:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(ddList)
        })
        ddList:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.98))
        ddList:SetBackdropBorderColor(MCL_SHADE("BORDER_SUBTLE", 0.8))
        ddList:SetFrameStrata("DIALOG")
        ddList:Hide()
        
        local ddScroll = CreateFrame("ScrollFrame", nil, ddList)
        ddScroll:SetSize(200, 230)
        ddScroll:SetPoint("TOPLEFT", ddList, "TOPLEFT", 10, -10)
        
        local ddScrollChild = CreateFrame("Frame", nil, ddScroll)
        ddScroll:SetScrollChild(ddScrollChild)
        
        local textures = MCLcore.media:List("statusbar") or {}
        table.sort(textures)
        
        local btnHeight = 28
        ddScrollChild:SetSize(200, math.max(#textures * btnHeight + 10, 230))
        
        ddScroll:EnableMouseWheel(true)
        ddScroll:SetScript("OnMouseWheel", function(self, delta)
            local cur = self:GetVerticalScroll()
            local maxS = math.max(0, ddScrollChild:GetHeight() - self:GetHeight())
            self:SetVerticalScroll(math.max(0, math.min(maxS, cur - delta * 30)))
        end)
        
        local texBtns = {}
        for i, tName in ipairs(textures) do
            local btn = CreateFrame("Button", nil, ddScrollChild, "BackdropTemplate")
            btn:SetSize(180, btnHeight - 2)
            btn:SetPoint("TOPLEFT", ddScrollChild, "TOPLEFT", 5, -(i-1) * btnHeight - 5)
            btn:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background" })
            btn:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.3))
            
            local prev = btn:CreateTexture(nil, "ARTWORK")
            prev:SetSize(170, 16)
            prev:SetPoint("CENTER")
            local tFile = MCLcore.media:Fetch("statusbar", tName)
            if tFile then prev:SetTexture(tFile) end
            
            local nText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            nText:SetPoint("CENTER", prev, "CENTER")
            nText:SetText(tName)
            nText:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
            
            local nShadow = btn:CreateFontString(nil, "BACKGROUND", "GameFontHighlightSmall")
            nShadow:SetPoint("CENTER", prev, "CENTER", 1, -1)
            nShadow:SetText(tName)
            nShadow:SetTextColor(MCL_SHADE("TEXT_INVERSE", 0.8))
            
            btn:SetScript("OnEnter", function(self) self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT_STRONG", 0.6)) end)
            btn:SetScript("OnLeave", function(self)
                self:SetBackdropColor(MCL_SETTINGS.statusBarTexture == tName and 0.15 or 0.08, MCL_SETTINGS.statusBarTexture == tName and 0.3 or 0.08, MCL_SETTINGS.statusBarTexture == tName and 0.5 or 0.1, MCL_SETTINGS.statusBarTexture == tName and 0.5 or 0.3)
            end)
            btn:SetScript("OnClick", function()
                MCL_SETTINGS.statusBarTexture = tName
                ddText:SetText(tName); ddShadow:SetText(tName)
                if tFile then ddPreview:SetTexture(tFile) end
                ddList:Hide()
                for _, b in ipairs(texBtns) do
                    b:SetBackdropColor(b.texName == tName and 0.15 or 0.08, b.texName == tName and 0.3 or 0.08, b.texName == tName and 0.5 or 0.1, b.texName == tName and 0.5 or 0.3)
                end
            end)
            btn.texName = tName
            table.insert(texBtns, btn)
            if MCL_SETTINGS.statusBarTexture == tName then btn:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT_STRONG", 0.5)) end
        end
        
        ddBtn:SetScript("OnClick", function() if ddList:IsShown() then ddList:Hide() else ddList:Show() end end)
        ddBtn:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT)) end)
        ddBtn:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE)) end)
        frame:SetScript("OnMouseDown", function() ddList:Hide() end)
    else
        local texNote = progressCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        texNote:SetPoint("TOPLEFT", progressCard, "TOPLEFT", 12, -34)
        texNote:SetText(L["LibSharedMedia not available"])
        texNote:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    end
    
    
    
    
    local colorLabel = progressCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    colorLabel:SetPoint("TOPLEFT", progressCard, "TOPLEFT", 12, -100)
    colorLabel:SetText(L["Progress Colors"])
    colorLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    
    
    local function createColorSwatch(parent, xOff, yOff, colorKey, labelText)
        local c = MCL_SETTINGS.progressColors[colorKey]
        
        local swatch = CreateFrame("Button", nil, parent, "BackdropTemplate")
        swatch:SetSize(22, 22)
        swatch:SetPoint("TOPLEFT", parent, "TOPLEFT", xOff, yOff)
        swatch:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(swatch),
        })
        swatch:SetBackdropColor(c.r, c.g, c.b, 1)
        swatch:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_STRONG))
        
        local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", swatch, "RIGHT", 6, 0)
        lbl:SetText(labelText)
        lbl:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        
        swatch:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1)) end)
        swatch:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_STRONG)) end)
        swatch:SetScript("OnClick", function()
            local cur = MCL_SETTINGS.progressColors[colorKey]
            local info = {
                r = cur.r, g = cur.g, b = cur.b,
                hasOpacity = false,
                swatchFunc = function()
                    local r, g, b = ColorPickerFrame:GetColorRGB()
                    MCL_SETTINGS.progressColors[colorKey].r = r
                    MCL_SETTINGS.progressColors[colorKey].g = g
                    MCL_SETTINGS.progressColors[colorKey].b = b
                    swatch:SetBackdropColor(r, g, b, 1)
                    MCLcore.Function:updateFromSettings("progressColor")
                end,
                cancelFunc = function(prev)
                    MCL_SETTINGS.progressColors[colorKey].r = prev.r
                    MCL_SETTINGS.progressColors[colorKey].g = prev.g
                    MCL_SETTINGS.progressColors[colorKey].b = prev.b
                    swatch:SetBackdropColor(prev.r, prev.g, prev.b, 1)
                    MCLcore.Function:updateFromSettings("progressColor")
                end,
            }
            ColorPickerFrame:SetupColorPickerAndShow(info)
        end)
        
        return swatch
    end
    
    local swatchY = -120
    local sw1 = createColorSwatch(progressCard,  12, swatchY, "low",      L["< 33%"])
    local sw2 = createColorSwatch(progressCard, 110, swatchY, "medium",   L["< 66%"])
    local sw3 = createColorSwatch(progressCard, 208, swatchY, "high",     L["< 100%"])
    local sw4 = createColorSwatch(progressCard, 306, swatchY, "complete", L["100%"])
    
    
    local resetColorsBtn = CreateFrame("Button", nil, progressCard, "BackdropTemplate")
    resetColorsBtn:SetSize(100, 22)
    resetColorsBtn:SetPoint("TOPLEFT", progressCard, "TOPLEFT", 12, swatchY - 34)
    resetColorsBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(resetColorsBtn),
    })
    resetColorsBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    resetColorsBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    local rcText = resetColorsBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rcText:SetPoint("CENTER")
    rcText:SetText(L["Reset Colors"])
    rcText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    resetColorsBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG)); self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    resetColorsBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT)); self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    resetColorsBtn:SetScript("OnClick", function()
        MCLcore.Function:updateFromDefaults("Colors")
        
        local cols = MCL_SETTINGS.progressColors
        sw1:SetBackdropColor(cols.low.r, cols.low.g, cols.low.b, 1)
        sw2:SetBackdropColor(cols.medium.r, cols.medium.g, cols.medium.b, 1)
        sw3:SetBackdropColor(cols.high.r, cols.high.g, cols.high.b, 1)
        sw4:SetBackdropColor(cols.complete.r, cols.complete.g, cols.complete.b, 1)
    end)
    
    
    local resetTexBtn = CreateFrame("Button", nil, progressCard, "BackdropTemplate")
    resetTexBtn:SetSize(110, 22)
    resetTexBtn:SetPoint("LEFT", resetColorsBtn, "RIGHT", 8, 0)
    resetTexBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(resetTexBtn),
    })
    resetTexBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    resetTexBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    local rtText = resetTexBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rtText:SetPoint("CENTER")
    rtText:SetText(L["Reset Texture"])
    rtText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    resetTexBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG)); self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    resetTexBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT)); self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    resetTexBtn:SetScript("OnClick", function()
        MCLcore.Function:updateFromDefaults("Texture")
    end)
    
    yPos = yPos - 250
    
    
    
    
    local opacityCard = createCard(frame, L["Window Opacity"], yPos, 110)
    
    local opacityValue = MCL_SETTINGS.opacity or 0.94
    local opacityLabel = opacityCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    opacityLabel:SetPoint("TOPLEFT", opacityCard, "TOPLEFT", 12, -34)
    opacityLabel:SetText((L["Opacity"]) .. ": " .. math.floor(opacityValue * 100) .. "%")
    opacityLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    
    local opacitySlider = CreateFrame("Slider", nil, opacityCard)
    opacitySlider:SetPoint("TOPLEFT", opacityCard, "TOPLEFT", 12, -56)
    opacitySlider:SetOrientation("HORIZONTAL")
    opacitySlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
    opacitySlider:SetMinMaxValues(0.1, 1.0)
    opacitySlider:SetValue(opacityValue)
    opacitySlider:SetValueStep(0.05)
    opacitySlider:SetObeyStepOnDrag(true)
    opacitySlider:SetWidth(200)
    opacitySlider:SetHeight(20)
    
    
    local opMin = opacityCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    opMin:SetPoint("LEFT", opacitySlider, "LEFT", 0, -15)
    opMin:SetText("10%"); opMin:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    local opMax = opacityCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    opMax:SetPoint("RIGHT", opacitySlider, "RIGHT", 0, -15)
    opMax:SetText("100%"); opMax:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    
    opacitySlider.originalOnValueChanged = function(self, value)
        MCL_SETTINGS.opacity = value
        opacityLabel:SetText((L["Opacity"]) .. ": " .. math.floor(value * 100) .. "%")
        
        if MCL_mainFrame and MCL_mainFrame.SetBackdropColor then
            MCL_mainFrame:SetBackdropColor(MCL_SHADE("SURFACE_PANEL", value))
        end
        
        if MCL_mainFrame and MCL_mainFrame.headerBar then
            MCL_mainFrame.headerBar:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", value))
        end
        
        if MCLcore.MCL_MF_Nav then
            MCLcore.MCL_MF_Nav:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", value))
            
            if MCLcore.MCL_MF_Nav.headerBar then
                MCLcore.MCL_MF_Nav.headerBar:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", value))
            end
        end
    end
    styleSlider(opacitySlider, true, true)
    
    
    local resetOpBtn = CreateFrame("Button", nil, opacityCard, "BackdropTemplate")
    resetOpBtn:SetSize(110, 22)
    resetOpBtn:SetPoint("LEFT", opacitySlider, "RIGHT", 80, 0)
    resetOpBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(resetOpBtn),
    })
    resetOpBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    resetOpBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    local roText = resetOpBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    roText:SetPoint("CENTER")
    roText:SetText(L["Reset Opacity"])
    roText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    resetOpBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG)); self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    resetOpBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT)); self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    resetOpBtn:SetScript("OnClick", function()
        MCLcore.Function:updateFromDefaults("Opacity")
        local def = 0.85
        opacitySlider:SetValue(def)
        opacityLabel:SetText((L["Opacity"]) .. ": " .. math.floor(def * 100) .. "%")
    end)
    
    yPos = yPos - 120
    
    
    
    
    local toastCardHeight = (MCL_GUIDE_DATA and MCL_GUIDE_DATA.zones) and 400 or 350
    local toastCard = createCard(frame, L["Collection Toast"], yPos, toastCardHeight)
    
    local toastY = -34
    local toastXInput, toastYInput  
    
    
    local function addToastCheckbox(parent, yOff, settingKey, labelKey, labelColor, defaultOn)
        if defaultOn == nil then defaultOn = true end
        local cb = CreateFrame("CheckButton", nil, parent)
        cb:SetSize(18, 18)
        cb:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOff)
        cb:SetChecked(defaultOn and MCL_SETTINGS[settingKey] ~= false or MCL_SETTINGS[settingKey] == true)
        cb.originalOnClick = function(self) MCL_SETTINGS[settingKey] = self:GetChecked() end
        styleCheckbox(cb)
        local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        lbl:SetPoint("LEFT", cb, "RIGHT", 8, 0)
        lbl:SetText(L[labelKey] or labelKey)
        lbl:SetTextColor(unpack(labelColor or {0.7, 0.78, 0.88, 1}))
        return cb
    end
    
    
    local mountHeader = toastCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mountHeader:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
    mountHeader:SetText("|cFF33AAEE" .. (L["Mount Collected"]) .. "|r")
    toastY = toastY - 20
    
    addToastCheckbox(toastCard, toastY, "enableCollectedToast", "Collection Toast", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 24
    addToastCheckbox(toastCard, toastY, "enableCollectedSound", "Toast Sound", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 30
    
    
    local catHeader = toastCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    catHeader:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
    catHeader:SetText("|cFFAA55FF" .. (L["Category Complete"]) .. "|r")
    toastY = toastY - 20
    
    addToastCheckbox(toastCard, toastY, "enableCategoryCompleteToast", "Category Complete Toast", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 24
    addToastCheckbox(toastCard, toastY, "enableCategoryCompleteSound", "Category Complete Sound", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 30
    
    
    local secHeader = toastCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    secHeader:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
    secHeader:SetText("|cFFFF8800" .. (L["Section Complete"]) .. "|r")
    toastY = toastY - 20
    
    addToastCheckbox(toastCard, toastY, "enableSectionCompleteToast", "Section Complete Toast", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 24
    addToastCheckbox(toastCard, toastY, "enableSectionCompleteSound", "Section Complete Sound", {0.7, 0.78, 0.88, 1})
    toastY = toastY - 30
    
    
    if MCL_GUIDE_DATA and MCL_GUIDE_DATA.zones then
        local zoneHeader = toastCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        zoneHeader:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
        zoneHeader:SetText("|cFF33CCAA" .. (L["Zone Alert"]) .. "|r")
        toastY = toastY - 20
        
        addToastCheckbox(toastCard, toastY, "enableZoneToast", "Zone Alert Toast", {0.7, 0.78, 0.88, 1}, false)
        toastY = toastY - 30
    end
    
    
    local unlockBtn = CreateFrame("Button", nil, toastCard, "BackdropTemplate")
    unlockBtn:SetSize(160, 26)
    unlockBtn:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
    unlockBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(unlockBtn)
    })
    unlockBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    unlockBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    
    local unlockText = unlockBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    unlockText:SetPoint("CENTER")
    unlockText:SetText(L["Unlock Toast Position"])
    unlockText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    
    unlockBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    unlockBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    unlockBtn:SetScript("OnClick", function()
        if MCLcore.Toast then
            local isUnlocked = MCLcore.Toast:ToggleUnlock()
            if isUnlocked then
                unlockText:SetText(L["Lock Toast Position"])
                unlockBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_WARNING))
                unlockBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_GOLD))
            else
                unlockText:SetText(L["Unlock Toast Position"])
                unlockBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
                unlockBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
                
                if toastXInput and toastYInput and MCLcore.Toast.GetPosition then
                    local cx, cy = MCLcore.Toast:GetPosition()
                    toastXInput:SetText(tostring(math.floor(cx)))
                    toastYInput:SetText(tostring(math.floor(cy)))
                end
            end
        end
    end)
    
    
    local resetPosBtn = CreateFrame("Button", nil, toastCard, "BackdropTemplate")
    resetPosBtn:SetSize(100, 26)
    resetPosBtn:SetPoint("LEFT", unlockBtn, "RIGHT", 8, 0)
    resetPosBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(resetPosBtn)
    })
    resetPosBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    resetPosBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    local resetPosText = resetPosBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    resetPosText:SetPoint("CENTER")
    resetPosText:SetText(L["Reset Position"])
    resetPosText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    resetPosBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    resetPosBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    resetPosBtn:SetScript("OnClick", function()
        if MCLcore.Toast then
            MCLcore.Toast:ResetPosition()
            if toastXInput then toastXInput:SetText("0") end
            if toastYInput then toastYInput:SetText("-120") end
        end
    end)
    
    toastY = toastY - 36
    
    
    local coordLabel = toastCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    coordLabel:SetPoint("TOPLEFT", toastCard, "TOPLEFT", 12, toastY)
    coordLabel:SetText(L["Toast Position"])
    coordLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    toastY = toastY - 22
    
    
    local curX, curY = 0, -120
    if MCLcore.Toast and MCLcore.Toast.GetPosition then
        curX, curY = MCLcore.Toast:GetPosition()
    end
    
    
    local function createCoordInput(parent, labelText, defaultVal, yOff)
        local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOff)
        lbl:SetText(labelText)
        lbl:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        
        local input = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
        input:SetSize(60, 22)
        input:SetPoint("LEFT", lbl, "RIGHT", 6, 0)
        input:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(input)
        })
        input:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.9))
        input:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
        input:SetFontObject(GameFontHighlightSmall)
        input:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        input:SetJustifyH("CENTER")
        input:SetAutoFocus(false)
        input:SetText(tostring(math.floor(defaultVal)))
        
        input:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
        end)
        input:SetScript("OnLeave", function(self)
            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_SUBTLE))
        end)
        
        return input
    end
    
    toastXInput = createCoordInput(toastCard, "X:", curX, toastY)
    toastYInput = createCoordInput(toastCard, "Y:", curY, toastY)
    toastYInput:ClearAllPoints()
    local yLbl = toastCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    yLbl:SetPoint("LEFT", toastXInput, "RIGHT", 16, 0)
    yLbl:SetText("Y:")
    yLbl:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    toastYInput:SetPoint("LEFT", yLbl, "RIGHT", 6, 0)
    
    
    local applyBtn = CreateFrame("Button", nil, toastCard, "BackdropTemplate")
    applyBtn:SetSize(60, 22)
    applyBtn:SetPoint("LEFT", toastYInput, "RIGHT", 12, 0)
    applyBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(applyBtn)
    })
    applyBtn:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
    applyBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    local applyText = applyBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    applyText:SetPoint("CENTER")
    applyText:SetText(L["Apply"])
    applyText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    applyBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    applyBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
    end)
    applyBtn:SetScript("OnClick", function()
        if MCLcore.Toast then
            local x = tonumber(toastXInput:GetText()) or 0
            local y = tonumber(toastYInput:GetText()) or -120
            MCLcore.Toast:SetPosition(x, y)
        end
    end)
    
    
    local function onEnterPressed(self)
        if MCLcore.Toast then
            local x = tonumber(toastXInput:GetText()) or 0
            local y = tonumber(toastYInput:GetText()) or -120
            MCLcore.Toast:SetPosition(x, y)
        end
        self:ClearFocus()
    end
    toastXInput:SetScript("OnEnterPressed", onEnterPressed)
    toastYInput:SetScript("OnEnterPressed", onEnterPressed)
    toastXInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    toastYInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    
    yPos = yPos - (toastCardHeight + 20)
    
    
    
    
    if MCL_GUIDE_DATA and MCL_GUIDE_DATA.zones then
        local pinCard = createCard(frame, L["Map Pin Options"], yPos, 290)
        
        local pinY = -34
        
        
        local showPinsCheck = CreateFrame("CheckButton", nil, pinCard)
        showPinsCheck:SetSize(18, 18)
        showPinsCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        showPinsCheck:SetChecked(MCL_GUIDE_SETTINGS.showMapPins ~= false)
        showPinsCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showMapPins = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
        end
        styleCheckbox(showPinsCheck)
        local showPinsLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        showPinsLabel:SetPoint("LEFT", showPinsCheck, "RIGHT", 8, 0)
        showPinsLabel:SetText(L["Show Map Icons"])
        showPinsLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30
        
        
        local showPanelCheck = CreateFrame("CheckButton", nil, pinCard)
        showPanelCheck:SetSize(18, 18)
        showPanelCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        showPanelCheck:SetChecked(MCL_GUIDE_SETTINGS.showZonePanel ~= false)
        showPanelCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showZonePanel = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.ZonePanel then
                if self:GetChecked() then
                    MCL_GUIDE.ZonePanel:Refresh()
                else
                    MCL_GUIDE.ZonePanel:OnMapHide()
                end
            end
        end
        styleCheckbox(showPanelCheck)
        local showPanelLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        showPanelLabel:SetPoint("LEFT", showPanelCheck, "RIGHT", 8, 0)
        showPanelLabel:SetText(L["Show Mount List on Map"])
        showPanelLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30

        
        local showLegendCheck = CreateFrame("CheckButton", nil, pinCard)
        showLegendCheck:SetSize(18, 18)
        showLegendCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        showLegendCheck:SetChecked(MCL_GUIDE_SETTINGS.showLegendTab ~= false)
        showLegendCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showLegendTab = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPanel and MCL_GUIDE.MapPanel.UpdateLegendTabVisibility then
                MCL_GUIDE.MapPanel:UpdateLegendTabVisibility()
            end
        end
        styleCheckbox(showLegendCheck)
        local showLegendLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        showLegendLabel:SetPoint("LEFT", showLegendCheck, "RIGHT", 8, 0)
        showLegendLabel:SetText(L["Show Map Legend Tab"])
        showLegendLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30

        
        local showChildCheck = CreateFrame("CheckButton", nil, pinCard)
        showChildCheck:SetSize(18, 18)
        showChildCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        showChildCheck:SetChecked(MCL_GUIDE_SETTINGS.showChildMapPins == true)
        showChildCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showChildMapPins = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
            if MCL_GUIDE and MCL_GUIDE.ZonePanel then
                MCL_GUIDE.ZonePanel:Refresh()
            end
        end
        styleCheckbox(showChildCheck)
        local showChildLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        showChildLabel:SetPoint("LEFT", showChildCheck, "RIGHT", 8, 0)
        showChildLabel:SetText(L["Show Child-Map Mounts"])
        showChildLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30
        
        
        local rarePinsCheck = CreateFrame("CheckButton", nil, pinCard)
        rarePinsCheck:SetSize(18, 18)
        rarePinsCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        rarePinsCheck:SetChecked(MCL_GUIDE_SETTINGS.showRarePins ~= false)
        rarePinsCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showRarePins = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
        end
        styleCheckbox(rarePinsCheck)
        local rarePinsLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        rarePinsLabel:SetPoint("LEFT", rarePinsCheck, "RIGHT", 8, 0)
        rarePinsLabel:SetText(L["Show Rare Pins"])
        rarePinsLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30

        
        local starCheck = CreateFrame("CheckButton", nil, pinCard)
        starCheck:SetSize(18, 18)
        starCheck:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        starCheck:SetChecked(MCL_GUIDE_SETTINGS.showGuideStar ~= false)
        starCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showGuideStar = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
        end
        styleCheckbox(starCheck)
        local starLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        starLabel:SetPoint("LEFT", starCheck, "RIGHT", 8, 0)
        starLabel:SetText(L["Star pins with a guide"])
        starLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        pinY = pinY - 30

        
        local pinScaleValue = (MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.mapPinScale) or 2.0
        local mapPinSizePrefix = L["Map Pin Size:"]
        local pinLabel = pinCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        pinLabel:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY)
        pinLabel:SetText(mapPinSizePrefix .. " " .. string.format("%.1fx", pinScaleValue))
        pinLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        
        local pinSlider = CreateFrame("Slider", nil, pinCard)
        pinSlider:SetPoint("TOPLEFT", pinCard, "TOPLEFT", 12, pinY - 22)
        pinSlider:SetOrientation("HORIZONTAL")
        pinSlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
        pinSlider:SetMinMaxValues(0.5, 4.0)
        pinSlider:SetValue(pinScaleValue)
        pinSlider:SetValueStep(0.1)
        pinSlider:SetObeyStepOnDrag(true)
        pinSlider:SetWidth(200)
        pinSlider:SetHeight(20)
        
        local pinMin = pinCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        pinMin:SetPoint("LEFT", pinSlider, "LEFT", 0, -15)
        pinMin:SetText("0.5x"); pinMin:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local pinMax = pinCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        pinMax:SetPoint("RIGHT", pinSlider, "RIGHT", 0, -15)
        pinMax:SetText("4.0x"); pinMax:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        
        pinSlider.originalOnValueChanged = function(self, value)
            value = math.floor(value * 10 + 0.5) / 10  
            if MCL_GUIDE_SETTINGS then
                MCL_GUIDE_SETTINGS.mapPinScale = value
            end
            pinLabel:SetText(mapPinSizePrefix .. " " .. string.format("%.1fx", value))
            
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
        end
        styleSlider(pinSlider, false)

        yPos = yPos - 300
    end

    
    
    
    do
        local guideCardHeight = 260
        local guideCard = createCard(frame, L["Guide Window"], yPos, guideCardHeight)
        local gY = -34

        
        local markersCheck = CreateFrame("CheckButton", nil, guideCard)
        markersCheck:SetSize(18, 18)
        markersCheck:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        markersCheck:SetChecked(MCL_GUIDE_SETTINGS.showStepMarkers ~= false)
        markersCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showStepMarkers = self:GetChecked()
        end
        styleCheckbox(markersCheck)
        local markersLabel = guideCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        markersLabel:SetPoint("LEFT", markersCheck, "RIGHT", 8, 0)
        markersLabel:SetText(L["Show numbered step markers"])
        markersLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        gY = gY - 30

        
        local autoAdvCheck = CreateFrame("CheckButton", nil, guideCard)
        autoAdvCheck:SetSize(18, 18)
        autoAdvCheck:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        autoAdvCheck:SetChecked(MCL_GUIDE_SETTINGS.routeAutoAdvance ~= false)
        autoAdvCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.routeAutoAdvance = self:GetChecked()
        end
        styleCheckbox(autoAdvCheck)
        local autoAdvLabel = guideCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        autoAdvLabel:SetPoint("LEFT", autoAdvCheck, "RIGHT", 8, 0)
        autoAdvLabel:SetText(L["Advance the route on arrival"])
        autoAdvLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        gY = gY - 30

        
        local routePathCheck = CreateFrame("CheckButton", nil, guideCard)
        routePathCheck:SetSize(18, 18)
        routePathCheck:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        routePathCheck:SetChecked(MCL_GUIDE_SETTINGS.showRoutePath ~= false)
        routePathCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showRoutePath = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.MapPins then
                MCL_GUIDE.MapPins:RefreshRoutePath()
            end
        end
        styleCheckbox(routePathCheck)
        local routePathLabel = guideCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        routePathLabel:SetPoint("LEFT", routePathCheck, "RIGHT", 8, 0)
        routePathLabel:SetText(L["Draw the route on the map"])
        routePathLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        gY = gY - 30

        
        local miniRouteCheck = CreateFrame("CheckButton", nil, guideCard)
        miniRouteCheck:SetSize(18, 18)
        miniRouteCheck:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        miniRouteCheck:SetChecked(MCL_GUIDE_SETTINGS.showMinimapRoute ~= false)
        miniRouteCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.showMinimapRoute = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.RouteCompass then
                MCL_GUIDE.RouteCompass:Refresh()
            end
        end
        styleCheckbox(miniRouteCheck)
        local miniRouteLabel = guideCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        miniRouteLabel:SetPoint("LEFT", miniRouteCheck, "RIGHT", 8, 0)
        miniRouteLabel:SetText(L["Point to the next stop on the minimap"])
        miniRouteLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        gY = gY - 30

        
        local guideScale = (MCL_GUIDE and MCL_GUIDE.StepTracker and MCL_GUIDE.StepTracker:GetScale())
            or (MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.guideWindowScale) or 1.0
        local guidePrefix = L["Window Size:"]
        local guideLabel = guideCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        guideLabel:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        guideLabel:SetText(guidePrefix .. " " .. string.format("%.2fx", guideScale))
        guideLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        local guideSlider = CreateFrame("Slider", nil, guideCard)
        guideSlider:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY - 22)
        guideSlider:SetOrientation("HORIZONTAL")
        guideSlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
        guideSlider:SetMinMaxValues(0.5, 2.0)
        guideSlider:SetValue(guideScale)
        guideSlider:SetValueStep(0.05)
        guideSlider:SetObeyStepOnDrag(true)
        guideSlider:SetWidth(200)
        guideSlider:SetHeight(20)

        local guideMin = guideCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        guideMin:SetPoint("LEFT", guideSlider, "LEFT", 0, -15)
        guideMin:SetText("0.5x"); guideMin:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local guideMax = guideCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        guideMax:SetPoint("RIGHT", guideSlider, "RIGHT", 0, -15)
        guideMax:SetText("2.0x"); guideMax:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        guideSlider.originalOnValueChanged = function(self, value)
            value = math.floor(value * 20 + 0.5) / 20
            if MCL_GUIDE and MCL_GUIDE.StepTracker then
                value = MCL_GUIDE.StepTracker:SetScale(value)
            elseif MCL_GUIDE_SETTINGS then
                MCL_GUIDE_SETTINGS.guideWindowScale = value
            end
            guideLabel:SetText(guidePrefix .. " " .. string.format("%.2fx", value))
        end
        styleSlider(guideSlider, false)
        gY = gY - 62

        local guideResetBtn = CreateFrame("Button", nil, guideCard, "BackdropTemplate")
        guideResetBtn:SetSize(130, 26)
        guideResetBtn:SetPoint("TOPLEFT", guideCard, "TOPLEFT", 12, gY)
        guideResetBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(guideResetBtn)
        })
        guideResetBtn:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.7))
        guideResetBtn:SetBackdropBorderColor(MCL_SHADE("BORDER_STRONG", 0.8))

        local guideResetText = guideResetBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        guideResetText:SetPoint("CENTER")
        guideResetText:SetText(L["Reset Position"])
        guideResetText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        guideResetBtn:SetScript("OnEnter", function(self) self:SetBackdropColor(MCL_SHADE("SURFACE_HOVER", 0.9)) end)
        guideResetBtn:SetScript("OnLeave", function(self) self:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.7)) end)
        guideResetBtn:SetScript("OnClick", function()
            if MCL_GUIDE and MCL_GUIDE.StepTracker then
                MCL_GUIDE.StepTracker:ResetPosition()
            end
        end)

        yPos = yPos - (guideCardHeight + 10)
    end

    
    
    
    do
        local alertCardHeight = 290
        local alertCard = createCard(frame, L["Rare Mount Alerts"], yPos, alertCardHeight)
        local aY = -34

        
        local alertCheck = CreateFrame("CheckButton", nil, alertCard)
        alertCheck:SetSize(18, 18)
        alertCheck:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY)
        alertCheck:SetChecked(MCL_GUIDE_SETTINGS.rareMountAlerts ~= false)
        alertCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.rareMountAlerts = self:GetChecked()
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:Refresh()
            end
        end
        styleCheckbox(alertCheck)

        local alertLabel = alertCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        alertLabel:SetPoint("LEFT", alertCheck, "RIGHT", 8, 0)
        alertLabel:SetText(L["Alert on rares that drop a mount"])
        alertLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        aY = aY - 30

        
        local alertSoundCheck = CreateFrame("CheckButton", nil, alertCard)
        alertSoundCheck:SetSize(18, 18)
        alertSoundCheck:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY)
        alertSoundCheck:SetChecked(MCL_GUIDE_SETTINGS.rareAlertSound ~= false)
        alertSoundCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.rareAlertSound = self:GetChecked()
            if self:GetChecked() and MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:PlayCue()   
            end
        end
        styleCheckbox(alertSoundCheck)
        local alertSoundLabel = alertCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        alertSoundLabel:SetPoint("LEFT", alertSoundCheck, "RIGHT", 8, 0)
        alertSoundLabel:SetText(L["Play a sound"])
        alertSoundLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        
        local soundBtn = CreateFrame("Button", nil, alertCard, "BackdropTemplate")
        soundBtn:SetSize(150, 22)
        soundBtn:SetPoint("LEFT", alertSoundLabel, "RIGHT", 10, 0)
        soundBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(soundBtn)
        })
        soundBtn:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.7))
        soundBtn:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT_DIM", 0.8))

        local soundText = soundBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        soundText:SetPoint("CENTER")
        soundText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        local function RefreshSoundText()
            local s = MCL_GUIDE and MCL_GUIDE.RareAlert and MCL_GUIDE.RareAlert:GetSound()
            soundText:SetText((s and s.label or "-") .. "  >")
        end
        RefreshSoundText()

        soundBtn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L["Click to hear the next sound"], 1, 1, 1)
            GameTooltip:Show()
        end)
        soundBtn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.7))
            GameTooltip:Hide()
        end)
        soundBtn:SetScript("OnClick", function()
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:CycleSound()
                RefreshSoundText()
            end
        end)
        aY = aY - 30

        
        local ignoredLabel = alertCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        ignoredLabel:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY - 4)
        ignoredLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        
        
        local ignoredNames = alertCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        ignoredNames:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY - 22)
        ignoredNames:SetWidth(300)
        ignoredNames:SetJustifyH("LEFT")
        ignoredNames:SetWordWrap(true)
        ignoredNames:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        local function RefreshIgnoredText()
            local list = (MCL_GUIDE and MCL_GUIDE.RareAlert
                and MCL_GUIDE.RareAlert:ListIgnored()) or {}
            ignoredLabel:SetText(string.format(L["Ignored rares: %d"], #list))

            if #list == 0 then
                ignoredNames:SetText("|cFF6A6A6A" .. L["Not ignoring any rares."] .. "|r")
                return
            end

            
            
            local shown = {}
            for i = 1, math.min(#list, 6) do shown[i] = list[i] end
            local text = table.concat(shown, ", ")
            if #list > 6 then
                text = text .. ", " .. string.format(L["and %d more"], #list - 6)
            end
            ignoredNames:SetText(text)
        end
        RefreshIgnoredText()

        
        
        if MCL_GUIDE and MCL_GUIDE.RareAlert then
            MCL_GUIDE.RareAlert.OnIgnoreChanged = RefreshIgnoredText
        end
        alertCard:SetScript("OnShow", RefreshIgnoredText)

        local clearIgnored = CreateFrame("Button", nil, alertCard, "BackdropTemplate")
        clearIgnored:SetSize(90, 22)
        clearIgnored:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 190, aY)
        clearIgnored:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(clearIgnored)
        })
        clearIgnored:SetBackdropColor(unpack(MCL_COLORS.SURFACE_RAISED))
        clearIgnored:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_STRONG))
        local clearText = clearIgnored:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        clearText:SetPoint("CENTER")
        clearText:SetText(L["Clear"])
        clearText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        clearIgnored:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_BRIGHT))
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L["Shift-right-click an alert to ignore that rare"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        clearIgnored:SetScript("OnLeave", function(self)
            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_STRONG))
            GameTooltip:Hide()
        end)
        clearIgnored:SetScript("OnClick", function()
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:ClearIgnored()
                RefreshIgnoredText()
            end
        end)
        aY = aY - 62

        
        local clearWpCheck = CreateFrame("CheckButton", nil, alertCard)
        clearWpCheck:SetSize(18, 18)
        clearWpCheck:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY)
        clearWpCheck:SetChecked(MCL_GUIDE_SETTINGS.rareClearWaypoint ~= false)
        clearWpCheck.originalOnClick = function(self)
            MCL_GUIDE_SETTINGS.rareClearWaypoint = self:GetChecked()
        end
        styleCheckbox(clearWpCheck)
        local clearWpLabel = alertCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        clearWpLabel:SetPoint("LEFT", clearWpCheck, "RIGHT", 8, 0)
        clearWpLabel:SetText(L["Clear the waypoint on arrival"])
        clearWpLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        aY = aY - 30

        
        local alertScale = (MCL_GUIDE and MCL_GUIDE.RareAlert and MCL_GUIDE.RareAlert:GetScale())
            or (MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.rareAlertScale) or 0.7
        local scalePrefix = L["Alert Size:"]
        local scaleLabel = alertCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        scaleLabel:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY)
        scaleLabel:SetText(scalePrefix .. " " .. string.format("%.2fx", alertScale))
        scaleLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        local scaleSlider = CreateFrame("Slider", nil, alertCard)
        scaleSlider:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY - 22)
        scaleSlider:SetOrientation("HORIZONTAL")
        scaleSlider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")
        scaleSlider:SetMinMaxValues(0.4, 1.5)
        scaleSlider:SetValue(alertScale)
        scaleSlider:SetValueStep(0.05)
        scaleSlider:SetObeyStepOnDrag(true)
        scaleSlider:SetWidth(200)
        scaleSlider:SetHeight(20)

        local scaleMin = alertCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        scaleMin:SetPoint("LEFT", scaleSlider, "LEFT", 0, -15)
        scaleMin:SetText("0.4x"); scaleMin:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        local scaleMax = alertCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        scaleMax:SetPoint("RIGHT", scaleSlider, "RIGHT", 0, -15)
        scaleMax:SetText("1.5x"); scaleMax:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        scaleSlider.originalOnValueChanged = function(self, value)
            value = math.floor(value * 20 + 0.5) / 20   
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                value = MCL_GUIDE.RareAlert:SetScale(value)
            elseif MCL_GUIDE_SETTINGS then
                MCL_GUIDE_SETTINGS.rareAlertScale = value
            end
            scaleLabel:SetText(scalePrefix .. " " .. string.format("%.2fx", value))
        end
        styleSlider(scaleSlider, false)
        aY = aY - 62

        
        local moveBtn = CreateFrame("Button", nil, alertCard, "BackdropTemplate")
        moveBtn:SetSize(130, 26)
        moveBtn:SetPoint("TOPLEFT", alertCard, "TOPLEFT", 12, aY)
        moveBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(moveBtn)
        })
        moveBtn:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.7))
        moveBtn:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT_DIM", 0.8))

        local moveText = moveBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        moveText:SetPoint("CENTER")
        moveText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        local function RefreshMoveText()
            local on = MCL_GUIDE and MCL_GUIDE.RareAlert and MCL_GUIDE.RareAlert:IsUnlocked()
            moveText:SetText(on and L["Lock"] or L["Move Alert"])
        end
        RefreshMoveText()

        moveBtn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_ACCENT_STRONG))
        end)
        moveBtn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.7))
        end)
        moveBtn:SetScript("OnClick", function()
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:ToggleUnlock()
                RefreshMoveText()
            end
        end)

        local resetPosBtn = CreateFrame("Button", nil, alertCard, "BackdropTemplate")
        resetPosBtn:SetSize(130, 26)
        resetPosBtn:SetPoint("LEFT", moveBtn, "RIGHT", 8, 0)
        resetPosBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(resetPosBtn)
        })
        resetPosBtn:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.7))
        resetPosBtn:SetBackdropBorderColor(MCL_SHADE("BORDER_STRONG", 0.8))

        local resetPosText = resetPosBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        resetPosText:SetPoint("CENTER")
        resetPosText:SetText(L["Reset Position"])
        resetPosText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        resetPosBtn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(MCL_SHADE("SURFACE_HOVER", 0.9))
        end)
        resetPosBtn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.7))
        end)
        resetPosBtn:SetScript("OnClick", function()
            if MCL_GUIDE and MCL_GUIDE.RareAlert then
                MCL_GUIDE.RareAlert:ResetPosition()
            end
        end)

        
        
        yPos = yPos - (alertCardHeight + 10)
    end

    
    
    
    local resetCard = createCard(frame, L["Danger Zone"], yPos, 60)
    
    local dangerAccent = resetCard:CreateTexture(nil, "ARTWORK", nil, 2)
    dangerAccent:SetHeight(1)
    dangerAccent:SetPoint("TOPLEFT", resetCard, "TOPLEFT", 1, -27)
    dangerAccent:SetPoint("TOPRIGHT", resetCard, "TOPRIGHT", -1, -27)
    dangerAccent:SetColorTexture(MCL_SHADE("SURFACE_DANGER", 0.5))
    
    local resetBtn = CreateFrame("Button", nil, resetCard, "BackdropTemplate")
    resetBtn:SetSize(130, 26)
    resetBtn:SetPoint("TOPLEFT", resetCard, "TOPLEFT", 12, -32)
    resetBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(resetBtn)
    })
    resetBtn:SetBackdropColor(MCL_SHADE("SURFACE_DANGER", 0.7))
    resetBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DANGER))
    
    local resetText = resetBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    resetText:SetPoint("CENTER")
    resetText:SetText(L["Reset Settings"])
    resetText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    
    resetBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(MCL_COLORS.SURFACE_DANGER))
        self:SetBackdropBorderColor(MCL_SHADE("BORDER_DANGER", 1))
        resetText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    end)
    resetBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(MCL_SHADE("SURFACE_DANGER", 0.7))
        self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DANGER))
        resetText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    end)
    resetBtn:SetScript("OnClick", function() StaticPopup_Show("MCL_RESET_SETTINGS") end)
    
    
    StaticPopupDialogs["MCL_RESET_SETTINGS"] = {
        text = L["Are you sure you want to reset all MCL settings?"],
        button1 = L["YES"],
        button2 = L["NO"],
        OnAccept = function()
            MCL_SETTINGS.hideCollectedMounts = false
            MCL_SETTINGS.unobtainable = false
            MCL_SETTINGS.mountsPerRow = 12
            MCL_SETTINGS.statusBarTexture = "Blizzard"
            MCL_SETTINGS.opacity = 0.94
            MCL_SETTINGS.enableMountCardHover = true
            MCL_SETTINGS.enableCollectedToast = true
            MCL_SETTINGS.enableCollectedSound = true
            MCL_SETTINGS.enableCategoryCompleteToast = true
            MCL_SETTINGS.enableCategoryCompleteSound = true
            MCL_SETTINGS.enableSectionCompleteToast = true
            MCL_SETTINGS.enableSectionCompleteSound = true
            MCL_SETTINGS.enableZoneToast = false
            MCL_SETTINGS.toastPosition = nil
            ReloadUI()
        end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    StaticPopupDialogs["MCL_RELOAD_WARNING"] = {
        text = L["This setting requires a UI reload to take effect. Reload now?"],
        button1 = L["Reload Now"],
        button2 = L["Later"],
        OnAccept = function() ReloadUI() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    
    return frame
end


function MCL_frames:createOverviewCategory(set, relativeFrame)
    if not set or not relativeFrame then
        return
    end

    
    
    
    
    
    
    
    
    ReleaseFrameChildren(relativeFrame)
    MCLcore.overviewFrames = {}
    MCLcore.overviewTotalBar = nil

    
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local contentWidth = currentWidth - 40   
    local availableWidth = contentWidth - 20 
    local columnSpacing = 25  
    local numColumns = 2
    local columnWidth = math.floor((availableWidth - columnSpacing * (numColumns - 1)) / numColumns)

    
    
    
    local grandTotal = 0
    local grandCollected = 0
    for _, v in pairs(set) do
        if v.name ~= "Overview" and v.name ~= "Pinned" and not v.hiddenFromOverview then
            local s = MCLcore.stats and MCLcore.stats[v.name]
            if s then
                grandTotal     = grandTotal     + (s.total     or 0)
                grandCollected = grandCollected + (s.collected or 0)
            end
        end
    end

    local hideTotalBar = MCL_SETTINGS and MCL_SETTINGS.hideTotalMounts

    if not hideTotalBar then
        
        local totalFrame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
        totalFrame:SetHeight(56)
        totalFrame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 10, -10)
        totalFrame:SetPoint("TOPRIGHT", relativeFrame, "TOPRIGHT", -10, -10)
        totalFrame:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(totalFrame),
        })
        totalFrame:SetBackdropColor(Surface("SURFACE_2"))
        totalFrame:SetBackdropBorderColor(unpack(COLORS.BORDER_ACCENT))

        
        local totalTitle = totalFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        totalTitle:SetPoint("TOPLEFT", totalFrame, "TOPLEFT", 8, -6)
        totalTitle:SetText(L["Total Mounts"])
        totalTitle:SetTextColor(unpack(COLORS.ACCENT_BRIGHT))
        ApplyType(totalTitle, C.TYPE.HEADING, true)

        
        local totalCount = totalFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        totalCount:SetPoint("TOPRIGHT", totalFrame, "TOPRIGHT", -8, -8)
        if grandTotal > 0 then
            local pct = math.floor((grandCollected / grandTotal) * 100)
            totalCount:SetText(string.format("|cffffffff%d|r / |cff888888%d|r  |cff66ccff(%d%%)|r", grandCollected, grandTotal, pct))
        else
            totalCount:SetText("|cff8888880 / 0|r")
        end

        
        local totalBarContainer = CreateFrame("Frame", nil, totalFrame)
        totalBarContainer:SetHeight(18)
        totalBarContainer:SetPoint("TOPLEFT", totalFrame, "TOPLEFT", 8, -28)
        totalBarContainer:SetPoint("TOPRIGHT", totalFrame, "TOPRIGHT", -8, -28)

        local totalBar = MCLcore.Widgets:CreateProgressBar({
            parent    = totalBarContainer,
            total     = grandTotal,
            collected = grandCollected,
        })

        
        MCLcore.overviewTotalBar   = totalBar
        MCLcore.overviewTotalCount = totalCount
    else
        MCLcore.overviewTotalBar   = nil
        MCLcore.overviewTotalCount = nil
    end
    MCLcore.overviewTotalGrand = { total = grandTotal, collected = grandCollected }

    
    
    
    local leftColumnX = 10  
    local rightColumnX = leftColumnX + columnWidth + columnSpacing
    
    local leftColumnY = hideTotalBar and -10 or -76  
    local rightColumnY = leftColumnY
    local sectionIndex = 0

    
    for k, v in pairs(set) do
        if (v.name ~= "Overview") and (v.name ~= "Pinned") and (not v.hiddenFromOverview) then
            sectionIndex = sectionIndex + 1
            
            
            local isLeftColumn = (sectionIndex % 2 == 1)
            local xPos = isLeftColumn and leftColumnX or rightColumnX
            local yPos = isLeftColumn and leftColumnY or rightColumnY
            
            
            local sectionStats = MCLcore.stats and MCLcore.stats[v.name]
            local totalMounts = (sectionStats and sectionStats.total) or 0
            local collectedMounts = (sectionStats and sectionStats.collected) or 0
            
            
            local sectionFrame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
            sectionFrame:SetWidth(columnWidth)
            sectionFrame:SetHeight(52)
            sectionFrame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", xPos, yPos)
            sectionFrame:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = MCL_PixelEdge(sectionFrame)
            })
            sectionFrame:SetBackdropColor(Surface("SURFACE_2"))
            sectionFrame:SetBackdropBorderColor(unpack(COLORS.BORDER_SUBTLE))

            
            local iconXOffset = 5
            if v.icon then
                sectionFrame.icon = sectionFrame:CreateTexture(nil, "ARTWORK")
                sectionFrame.icon:SetSize(16, 16)
                sectionFrame.icon:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", 6, -4)
                sectionFrame.icon:SetTexture(v.icon)
                iconXOffset = 26  
            end

            
            sectionFrame.title = sectionFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            sectionFrame.title:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", iconXOffset, -4)
            sectionFrame.title:SetText(L[v.name] or v.name)
            sectionFrame.title:SetTextColor(unpack(COLORS.TEXT_BODY))
            ApplyType(sectionFrame.title, C.TYPE.SUBHEAD)
            
            
            local progressContainer = CreateFrame("Frame", nil, sectionFrame)
            progressContainer:SetWidth(columnWidth - 14)
            progressContainer:SetHeight(18)
            progressContainer:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", 6, -22)
            
            
            local pBar = MCLcore.Widgets:CreateProgressBar({
                parent    = progressContainer,
                total     = totalMounts,
                collected = collectedMounts,
            })
            
            
            pBar:HookScript("OnEnter", function()
                
                local r, g, b, a = pBar:GetStatusBarColor()
                pBar.originalR = r
                pBar.originalG = g
                pBar.originalB = b
                
                
                pBar:SetStatusBarColor(unpack(COLORS.ACCENT_BRIGHT))
            end)
            pBar:HookScript("OnLeave", function()
                
                if pBar.originalR and pBar.originalG and pBar.originalB then
                    pBar:SetStatusBarColor(pBar.originalR, pBar.originalG, pBar.originalB)
                else
                    
                    if totalMounts > 0 then
                        local percentage = (collectedMounts / totalMounts) * 100
                        if percentage < 33 then
                            pBar:SetStatusBarColor(MCL_SETTINGS.progressColors.low.r, MCL_SETTINGS.progressColors.low.g, MCL_SETTINGS.progressColors.low.b)
                        elseif percentage < 66 then
                            pBar:SetStatusBarColor(MCL_SETTINGS.progressColors.medium.r, MCL_SETTINGS.progressColors.medium.g, MCL_SETTINGS.progressColors.medium.b)
                        elseif percentage < 100 then
                            pBar:SetStatusBarColor(MCL_SETTINGS.progressColors.high.r, MCL_SETTINGS.progressColors.high.g, MCL_SETTINGS.progressColors.high.b)
                        else
                            pBar:SetStatusBarColor(MCL_SETTINGS.progressColors.complete.r, MCL_SETTINGS.progressColors.complete.g, MCL_SETTINGS.progressColors.complete.b)
                        end
                    else
                        pBar:SetStatusBarColor(unpack(COLORS.STATUS_NEUTRAL))
                    end
                end
            end)
            
            
            if v.name == "Unobtainable" then
                pBar.unobtainable = MCL_SETTINGS.unobtainable
                if MCL_SETTINGS.unobtainable == true then
                    sectionFrame:Hide()
                end
            end

            
            pBar:SetScript("OnMouseDown", function(self, button)
                if button == 'LeftButton' then
                    
                    local navFrame = MCLcore.MCL_MF_Nav
                    if navFrame and navFrame.tabs then
                        for _, tab in ipairs(navFrame.tabs) do
                            if tab.section and tab.section.name == v.name then
                                
                                for _, t in ipairs(navFrame.tabs) do
                                    if t.content then t.content:Hide() end
                                end
                                MCL_frames:ApplyTabSelection(tab, navFrame.tabs)
                                if MCL_mainFrame and MCL_mainFrame.ScrollFrame then
                                    
                                    MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
                                    if tab.content then
                                        tab.content:Show()
                                    end
                                    MCL_mainFrame.ScrollFrame:SetVerticalScroll(0)
                                end
                                break
                            end
                        end
                    end
                end
            end)
            
            
            local t = {
                name = v.name, 
                frame = pBar
            }
            
            
            if not MCLcore.overviewFrames then
                MCLcore.overviewFrames = {}
            end
            
            
            local alreadyExists = false
            for _, existingFrame in ipairs(MCLcore.overviewFrames) do
                if existingFrame.name == v.name then
                    alreadyExists = true
                    break
                end
            end
            
            if not alreadyExists then
                table.insert(MCLcore.overviewFrames, t)
            end
            
            
            if isLeftColumn then
                leftColumnY = leftColumnY - 58  
            else
                rightColumnY = rightColumnY - 58
            end
        end
    end
    
    
    local maxY = math.min(leftColumnY, rightColumnY)
    local requiredHeight = math.abs(maxY) + 40  
    relativeFrame:SetHeight(requiredHeight)
end






function MCL_frames:createCategoryFrame(set, relativeFrame, sectionName)
    if not set then
        return
    end

    
    local hasData = false
    for k, v in pairs(set) do
        hasData = true
        break
    end
    
    if not hasData then
        return
    end

    
    local debugCounter = 0
    local maxIterations = 10000  
    local maxCategories = 50     
    
    local function safeLoopCheck(operation)
        debugCounter = debugCounter + 1
        if debugCounter > maxIterations then
            error("MCL: Infinite loop detected in createCategoryFrame during " .. (operation or "unknown operation"))
        end
    end

    
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local availableWidth = currentWidth - 40  
    local columnSpacing = 25  
    local numColumns = 2
    local columnWidth = math.floor((availableWidth - columnSpacing * (numColumns - 1)) / numColumns)
    
    local leftColumnX = 0
    local rightColumnX = leftColumnX + columnWidth + columnSpacing
    
    local leftColumnY = -50
    local rightColumnY = -50
    local categoryIndex = 0

    
local sortedCategoryNames = {}
for k, v in pairs(set) do
    safeLoopCheck("building category list")
    if type(v) == "table" then
        table.insert(sortedCategoryNames, k)
    end
end


if #sortedCategoryNames > maxCategories then
    print("MCL Warning: Too many categories (" .. #sortedCategoryNames .. "), limiting to " .. maxCategories)
    local truncatedList = {}
    for i = 1, maxCategories do
        table.insert(truncatedList, sortedCategoryNames[i])
    end
    sortedCategoryNames = truncatedList
end

table.sort(sortedCategoryNames)



if sectionName == "Trading Post" then
    local monthOrder = {Jan=1, Feb=2, Mar=3, Apr=4, May=5, Jun=6, Jul=7, Aug=8, Sep=9, Oct=10, Nov=11, Dec=12}
    local function parseDateKey(key)
        local mon, year = key:match("^(%a+)(%d+)$")
        if mon and year and monthOrder[mon] then
            return tonumber(year) * 100 + monthOrder[mon]
        end
        return nil
    end
    table.sort(sortedCategoryNames, function(a, b)
        
        if a == "CurrentTradingPost" then return true end
        if b == "CurrentTradingPost" then return false end
        
        local aSpecial = (a == "TradingPostTBA" or a == "BonusRewards")
        local bSpecial = (b == "TradingPostTBA" or b == "BonusRewards")
        if aSpecial and not bSpecial then return false end
        if bSpecial and not aSpecial then return true end
        if aSpecial and bSpecial then return a < b end
        
        local aDate = parseDateKey(a)
        local bDate = parseDateKey(b)
        if aDate and bDate then return aDate > bDate end
        if aDate then return true end
        if bDate then return false end
        return a < b
    end)
end


if not MCL_SETTINGS.collapsedCategories then
    MCL_SETTINGS.collapsedCategories = {}
end



if not MCL_SETTINGS.hiddenCategories then
    MCL_SETTINGS.hiddenCategories = {}
end


local categoryFramesList = {}
local COLLAPSED_HEIGHT = 30




local EYE_ATLAS_SHOWN = "UI_Editor_Eye_Icon"
local EYE_TEXTURE_HIDDEN = "Interface\\AddOns\\MCL\\icons\\unobtainable.blp"

local leftColumnY = -50
local rightColumnY = -50
local categoryIndex = 0

for _, categoryName in ipairs(sortedCategoryNames) do
    safeLoopCheck("processing category: " .. tostring(categoryName))
    local categoryData = set[categoryName]
    
    local totalMounts = 0
    local collectedMounts = 0
    local displayedMounts = 0  
    
    
    
    
    
    local oppositeFactionMounts = 0
    local unknownFactionMounts = 0
    
    
    
    
    
    local notInJournalMounts = 0
    local journalReady = C_MountJournal.GetNumMounts
        and (C_MountJournal.GetNumMounts() or 0) > 0 or false
    
    
    local mountList = {}
    if categoryData.mounts then
        for _, mount in ipairs(categoryData.mounts) do
            table.insert(mountList, mount)
        end
    end
    if categoryData.mountID then
        for _, mount in ipairs(categoryData.mountID) do
            table.insert(mountList, mount)
        end
    end

    
    
    local fullMountList = {}
    for _, mount in ipairs(mountList) do
        fullMountList[#fullMountList + 1] = mount
    end

    
    
    if MCLcore.Function.CheckIfHidden then
        local visibleList = {}
        for _, mount in ipairs(mountList) do
            local mid = MCLcore.Function:GetMountID(mount)
            if not (mid and MCLcore.Function:CheckIfHidden("m" .. mid)) then
                table.insert(visibleList, mount)
            end
        end
        mountList = visibleList
    end

    for _, mountId in ipairs(mountList) do
        safeLoopCheck("counting mounts in category: " .. tostring(categoryName))
        local mount_Id = MCLcore.Function:GetMountID(mountId)
        if mount_Id then
            
            local faction, faction_specific = MCLcore.Function.IsMountFactionSpecific(mountId)
            local playerFaction = UnitFactionGroup("player")
            local allowed = false
            if faction_specific == false then
                allowed = true
            elseif faction_specific == true then
                if faction == 0 then faction = "Horde" elseif faction == 1 then faction = "Alliance" end
                allowed = (faction == playerFaction)
                if not allowed then
                    oppositeFactionMounts = oppositeFactionMounts + 1
                end
            elseif journalReady then
                notInJournalMounts = notInJournalMounts + 1
            else
                unknownFactionMounts = unknownFactionMounts + 1
            end
            if allowed then
                local isCollected = IsMountCollected(mount_Id)
                totalMounts = totalMounts + 1
                if isCollected then
                    collectedMounts = collectedMounts + 1
                end
                if not (MCL_SETTINGS.hideCollectedMounts and isCollected) then
                    displayedMounts = displayedMounts + 1
                end
                
            end
        end
    end

    
    
    
    
    
    
    
    
    local onlyOtherFaction = (totalMounts == 0
                              and (oppositeFactionMounts + notInJournalMounts) > 0
                              and unknownFactionMounts == 0)

    if MCL_SETTINGS.hideCollectedMounts and totalMounts > 0 and displayedMounts == 0 then
        
    elseif onlyOtherFaction then
        
    else

    
    SortMountList(mountList, MCL_SETTINGS.mountSortMode)

    
    
    
    
    local eyeKey = (sectionName or "Unknown") .. ":" .. (categoryData.name or categoryName)
    local eyeHidden = MCL_SETTINGS.hiddenCategories
        and MCL_SETTINGS.hiddenCategories[eyeKey] and true or false

    if #mountList > 0 or eyeHidden then
        categoryIndex = categoryIndex + 1
        
        local isLeftColumn = (categoryIndex % 2 == 1)
        local xPos = isLeftColumn and leftColumnX or rightColumnX
        local yPos = isLeftColumn and leftColumnY or rightColumnY
        
        
        local categoryPadding = 20  
        local availableMountWidth = columnWidth - categoryPadding
        
        
        local mountsPerRow = MCL_SETTINGS.mountsPerRow or 12  
        
        mountsPerRow = math.max(6, math.min(mountsPerRow, 24))
        
        
        local desiredSpacing = 4  
        local minMountSize = 24  
        local maxMountSize = 48  
        
        
        local totalSpacingWidth = desiredSpacing * (mountsPerRow - 1)
        local availableForMounts = availableMountWidth - totalSpacingWidth
        local mountSize = math.floor(availableForMounts / mountsPerRow)
        
        
        while mountSize < minMountSize and mountsPerRow > 6 do
            mountsPerRow = mountsPerRow - 1
            totalSpacingWidth = desiredSpacing * (mountsPerRow - 1)
            availableForMounts = availableMountWidth - totalSpacingWidth
            mountSize = math.floor(availableForMounts / mountsPerRow)
        end
        
        
        mountSize = math.max(minMountSize, math.min(mountSize, maxMountSize))
        
        
        local actualMountWidth = mountSize * mountsPerRow
        local actualSpacing = mountsPerRow > 1 and math.floor((availableMountWidth - actualMountWidth) / (mountsPerRow - 1)) or 0
        actualSpacing = math.max(3, actualSpacing)  
        
        
        
        
        local mountCountForLayout = displayedMounts
        if mountCountForLayout == 0 and #mountList > 0 then
            mountCountForLayout = math.min(#mountList, mountsPerRow)
        end
        local numRows = math.ceil(mountCountForLayout / mountsPerRow)
        local baseHeight = 80  
        local rowSpacing = 4  
        local rowHeight = mountSize + rowSpacing  
        local categoryHeight = baseHeight + (numRows * rowHeight) + 10  
        
        
        local categoryFrame = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")

        categoryFrame:SetWidth(columnWidth)
        categoryFrame:SetHeight(categoryHeight)  
        categoryFrame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", xPos, yPos)
        
        
        categoryFrame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(categoryFrame),
        })
        categoryFrame:SetBackdropColor(Surface("SURFACE_2"))
        categoryFrame:SetBackdropBorderColor(unpack(COLORS.BORDER_SUBTLE))

        
        categoryFrame.title = categoryFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
        
        ApplyType(categoryFrame.title, C.TYPE.SUBHEAD)
        
        categoryFrame.title:SetPoint("TOPLEFT", categoryFrame, "TOPLEFT", 27, -8)
        categoryFrame.title:SetText(L[categoryData.name] or L[categoryName] or categoryData.name or categoryName)
        categoryFrame.title:SetTextColor(unpack(COLORS.TEXT_BODY))

        
        local collapseKey = (sectionName or "Unknown") .. ":" .. (categoryData.name or categoryName)
        categoryFrame.collapseKey = collapseKey
        categoryFrame.expandedHeight = categoryHeight
        categoryFrame.isCollapsed = MCL_SETTINGS.collapsedCategories[collapseKey] or false
        categoryFrame.columnIndex = categoryIndex

        
        categoryFrame.toggleBtn = CreateFrame("Frame", nil, categoryFrame, "BackdropTemplate")
        categoryFrame.toggleBtn:SetSize(16, 16)
        
        categoryFrame.toggleBtn:SetPoint("TOPLEFT", categoryFrame, "TOPLEFT", 9, -6)
        categoryFrame.toggleBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(categoryFrame.toggleBtn),
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        categoryFrame.toggleBtn:SetBackdropColor(unpack(COLORS.SURFACE_3))
        categoryFrame.toggleBtn:SetBackdropBorderColor(unpack(COLORS.BORDER_DEFAULT))
        categoryFrame.toggleLabel = categoryFrame.toggleBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        categoryFrame.toggleLabel:SetPoint("CENTER", 0, 1)
        categoryFrame.toggleLabel:SetTextColor(unpack(COLORS.TEXT_MUTED))
        if categoryFrame.isCollapsed then
            categoryFrame.toggleLabel:SetText("+")
        else
            categoryFrame.toggleLabel:SetText("\226\136\146")  
        end

        
        
        
        
        
        
        categoryFrame.hideKey = collapseKey
        categoryFrame.eyeBtn = CreateFrame("Button", nil, categoryFrame)
        categoryFrame.eyeBtn:SetSize(16, 16)
        categoryFrame.eyeBtn:SetPoint("TOPRIGHT", categoryFrame, "TOPRIGHT", -9, -6)
        
        
        categoryFrame.eyeBtn:SetFrameLevel(categoryFrame:GetFrameLevel() + 6)
        categoryFrame.eyeIcon = categoryFrame.eyeBtn:CreateTexture(nil, "ARTWORK")
        categoryFrame.eyeIcon:SetAllPoints()

        local function SetCategoryMapHidden(cf, hidden)
            cf.mapHidden = hidden and true or false
            MCL_SETTINGS.hiddenCategories[cf.hideKey] = hidden or nil
            if hidden then
                cf.eyeIcon:SetTexture(EYE_TEXTURE_HIDDEN)
                cf.eyeIcon:SetDesaturated(false)
                cf.eyeIcon:SetAlpha(1)
            else
                
                
                
                if C_Texture and C_Texture.GetAtlasInfo
                    and C_Texture.GetAtlasInfo(EYE_ATLAS_SHOWN) then
                    cf.eyeIcon:SetAtlas(EYE_ATLAS_SHOWN)
                else
                    cf.eyeIcon:SetTexture(EYE_TEXTURE_HIDDEN)
                end
                cf.eyeIcon:SetDesaturated(true)
                cf.eyeIcon:SetAlpha(0.45)
            end
            cf.title:SetTextColor(unpack(hidden and COLORS.TEXT_MUTED or COLORS.TEXT_BODY))
        end
        categoryFrame.SetMapHidden = SetCategoryMapHidden
        SetCategoryMapHidden(categoryFrame, eyeHidden)

        categoryFrame.eyeBtn:SetScript("OnClick", function()
            local hide = not categoryFrame.mapHidden
            
            
            SetCategoryMapHidden(categoryFrame, hide)

            local ids = {}
            for _, raw in ipairs(fullMountList) do
                local mid = MCLcore.Function:GetMountID(raw)
                if mid then ids[#ids + 1] = mid end
            end
            MCLcore.Function:SetCategoryHidden(ids, sectionName,
                categoryData.name or categoryName, hide)

            
            if MCL_GUIDE and MCL_GUIDE.MapPins and MCL_GUIDE.MapPins.RefreshPins then
                MCL_GUIDE.MapPins:RefreshPins()
            end
        end)

        categoryFrame.eyeBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(categoryFrame.mapHidden
                and L["Show this category"] or L["Hide this category"], 1, 1, 1)
            GameTooltip:AddLine(L["Moves this category's mounts to the Hidden tab: out of your collection counts and off the map. Click again to bring them back."],
                0.7, 0.7, 0.7, true)
            GameTooltip:Show()
        end)
        categoryFrame.eyeBtn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        
        categoryFrame.titleBtn = CreateFrame("Button", nil, categoryFrame)
        categoryFrame.titleBtn:SetPoint("TOPLEFT", categoryFrame, "TOPLEFT", 0, 0)
        categoryFrame.titleBtn:SetPoint("TOPRIGHT", categoryFrame, "TOPRIGHT", 0, 0)
        categoryFrame.titleBtn:SetHeight(28)
        categoryFrame.titleBtn:SetFrameLevel(categoryFrame:GetFrameLevel() + 5)

        
        
        
        
        
        
        
        
        
        local function SetCardHover(on)
            if categoryFrame.__mclHover == on then return end
            categoryFrame.__mclHover = on
            local A = MCLcore.Anim
            if on then
                A:TextColor(categoryFrame.title, COLORS.ACCENT, 0.10)
                A:BorderColor(categoryFrame, COLORS.BORDER_ACCENT, 0.10)
                A:BorderColor(categoryFrame.toggleBtn, COLORS.BORDER_ACCENT, 0.10)
                A:TextColor(categoryFrame.toggleLabel, COLORS.ACCENT, 0.10)
            else
                A:TextColor(categoryFrame.title,
                    categoryFrame.mapHidden and COLORS.TEXT_MUTED or COLORS.TEXT_BODY,
                    0.16, "inOutQuad")
                A:BorderColor(categoryFrame, COLORS.BORDER_SUBTLE, 0.16, "inOutQuad")
                A:BorderColor(categoryFrame.toggleBtn, COLORS.BORDER_DEFAULT, 0.16, "inOutQuad")
                A:TextColor(categoryFrame.toggleLabel, COLORS.TEXT_MUTED, 0.16, "inOutQuad")
            end
        end

        local function WatchCardHover()
            if not categoryFrame:IsMouseOver() then
                categoryFrame:SetScript("OnUpdate", nil)
                SetCardHover(false)
                return
            end
            SetCardHover(true)
            categoryFrame:SetScript("OnUpdate", function(self)
                if not self:IsMouseOver() then
                    self:SetScript("OnUpdate", nil)
                    SetCardHover(false)
                end
            end)
        end

        categoryFrame:EnableMouse(true)
        categoryFrame:SetScript("OnEnter", WatchCardHover)
        categoryFrame:SetScript("OnLeave", WatchCardHover)
        categoryFrame:SetScript("OnHide", function(self)
            self:SetScript("OnUpdate", nil)
            SetCardHover(false)
        end)
        categoryFrame.titleBtn:SetScript("OnEnter", WatchCardHover)
        categoryFrame.titleBtn:SetScript("OnLeave", WatchCardHover)

        
        table.insert(categoryFramesList, categoryFrame)
        
        
        
        local effectiveHeight = categoryFrame.isCollapsed and COLLAPSED_HEIGHT or categoryHeight
        if isLeftColumn then
            leftColumnY = leftColumnY - (effectiveHeight + 8)
        else
            rightColumnY = rightColumnY - (effectiveHeight + 8)
        end

        
        local progressContainer = CreateFrame("Frame", nil, categoryFrame)
        progressContainer:SetHeight(18)
        
        
        progressContainer:SetPoint("TOPLEFT", categoryFrame, "TOPLEFT", 9, -30)
        progressContainer:SetPoint("TOPRIGHT", categoryFrame, "TOPRIGHT", -10, -30)
        categoryFrame.progressContainer = progressContainer
        
        
        local pBar = MCLcore.Widgets:CreateProgressBar({
            parent    = progressContainer,
            total     = totalMounts,
            collected = collectedMounts,
        })
        
        
        local mountStartY = -60  
        
        
        local categoryPadding = 20  
        local availableMountWidth = columnWidth - categoryPadding
        
        
        local mountsPerRow = MCL_SETTINGS.mountsPerRow or 12  
        
        mountsPerRow = math.max(6, math.min(mountsPerRow, 24))
        
        
        local desiredSpacing = 4  
        local minMountSize = 24  
        local maxMountSize = 48  
        
        
        local totalSpacingWidth = desiredSpacing * (mountsPerRow - 1)
        local availableForMounts = availableMountWidth - totalSpacingWidth
        local mountSize = math.floor(availableForMounts / mountsPerRow)
        
        
        while mountSize < minMountSize and mountsPerRow > 6 do
            mountsPerRow = mountsPerRow - 1
            totalSpacingWidth = desiredSpacing * (mountsPerRow - 1)
            availableForMounts = availableMountWidth - totalSpacingWidth
            mountSize = math.floor(availableForMounts / mountsPerRow)
        end
        
        
        mountSize = math.max(minMountSize, math.min(mountSize, maxMountSize))
        
        
        local actualMountWidth = mountSize * mountsPerRow
        local actualSpacing = mountsPerRow > 1 and math.floor((availableMountWidth - actualMountWidth) / (mountsPerRow - 1)) or 0
        actualSpacing = math.max(3, actualSpacing)  
        
        
        local rowSpacing = 4  
        
        
        
        local maxDisplayMounts = #mountList
        local mountStartX = 10
        
        
        local mountConfig = {
            maxDisplayMounts = maxDisplayMounts,
            mountsPerRow = mountsPerRow,
            mountSize = mountSize,
            actualSpacing = actualSpacing,
            rowSpacing = rowSpacing,
            mountStartX = mountStartX,
            mountStartY = mountStartY,
            categoryName = categoryData.name or categoryName,
            sectionName = sectionName or "Unknown"
        }
        
        
        ThrottledMountCreation(mountList, categoryFrame, mountConfig, function() end)

        
        categoryFrame.inlineCount = categoryFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        categoryFrame.inlineCount:SetPoint("LEFT", categoryFrame.title, "RIGHT", 6, 0)
        categoryFrame.inlineCount:SetText(string.format("|cff888888(%d/%d)|r", collectedMounts, totalMounts))
        categoryFrame.inlineCount:SetTextColor(unpack(MCL_COLORS.TEXT_MUTED))

        
        local function SetCategoryCollapsed(cf, collapsed)
            cf.isCollapsed = collapsed
            if collapsed then
                cf:SetHeight(COLLAPSED_HEIGHT)
                cf.toggleLabel:SetText("+")
                
                for _, child in ipairs({cf:GetChildren()}) do
                    if child ~= cf.titleBtn and child ~= cf.toggleBtn
                        and child ~= cf.eyeBtn then
                        child:Hide()
                    end
                end
            else
                cf:SetHeight(cf.expandedHeight)
                cf.toggleLabel:SetText("\226\136\146")  
                
                for _, child in ipairs({cf:GetChildren()}) do
                    child:Show()
                end
            end
        end
        categoryFrame.SetCollapsed = SetCategoryCollapsed

        if categoryFrame.isCollapsed then
            SetCategoryCollapsed(categoryFrame, true)
        end

        
        categoryFrame.titleBtn:SetScript("OnClick", function()
            local newState = not categoryFrame.isCollapsed
            MCL_SETTINGS.collapsedCategories[categoryFrame.collapseKey] = newState or nil
            SetCategoryCollapsed(categoryFrame, newState)
            
            local leftY = -50
            local rightY = -50
            for idx, cf in ipairs(categoryFramesList) do
                local isLeft = (idx % 2 == 1)
                local x = isLeft and leftColumnX or rightColumnX
                local y = isLeft and leftY or rightY
                cf:ClearAllPoints()
                cf:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", x, y)
                local h = cf.isCollapsed and COLLAPSED_HEIGHT or cf.expandedHeight
                if isLeft then
                    leftY = leftY - (h + 8)
                else
                    rightY = rightY - (h + 8)
                end
            end
            
            local maxY = math.min(leftY, rightY)
            relativeFrame:SetHeight(math.abs(maxY) + 20)
        end)
        
    end
    end 
end
    
    
    local maxY = math.min(leftColumnY, rightColumnY)
    local requiredHeight = math.abs(maxY) + 20  
    relativeFrame:SetHeight(requiredHeight)
end





function MCL_frames:createTimelineCategoryFrame(set, relativeFrame, sectionName)
    if not set then return end

    
    local monthOrder = {Jan=1, Feb=2, Mar=3, Apr=4, May=5, Jun=6, Jul=7, Aug=8, Sep=9, Oct=10, Nov=11, Dec=12}
    local function parseDateKey(key)
        local mon, year = key:match("^(%a+)(%d+)$")
        if mon and year and monthOrder[mon] then
            return tonumber(year) * 100 + monthOrder[mon]
        end
        return nil
    end

    local sortedKeys = {}
    for k, v in pairs(set) do
        if type(v) == "table" then
            table.insert(sortedKeys, k)
        end
    end

    table.sort(sortedKeys, function(a, b)
        if a == "CurrentTradingPost" then return true end
        if b == "CurrentTradingPost" then return false end
        local aSpecial = (a == "TradingPostTBA" or a == "BonusRewards")
        local bSpecial = (b == "TradingPostTBA" or b == "BonusRewards")
        if aSpecial and not bSpecial then return false end
        if bSpecial and not aSpecial then return true end
        if aSpecial and bSpecial then return a < b end
        local aDate = parseDateKey(a)
        local bDate = parseDateKey(b)
        if aDate and bDate then return aDate > bDate end
        if aDate then return true end
        if bDate then return false end
        return a < b
    end)

    
    if not MCL_SETTINGS.collapsedCategories then
        MCL_SETTINGS.collapsedCategories = {}
    end

    
    local currentWidth, _ = MCL_frames:GetCurrentFrameDimensions()
    local rowWidth = currentWidth - 40
    local yOffset = -50
    local ROW_PADDING = 6
    local MOUNT_SIZE = 36
    local MOUNT_SPACING = 4
    local LABEL_WIDTH = 160
    local MOUNT_AREA_START = 280
    local ROW_COLLAPSED_HEIGHT = 28
    local allRowFrames = {}
    local layoutOrder = {}  

    
    local function getYear(key)
        local _, year = key:match("^(%a+)(%d+)$")
        return year and tonumber(year) or nil
    end

    local lastYear = nil

    for _, categoryName in ipairs(sortedKeys) do
        local categoryData = set[categoryName]

        
        local thisYear = getYear(categoryName)
        local isDateCategory = (thisYear ~= nil)
        if isDateCategory and thisYear ~= lastYear then
            lastYear = thisYear
            local divider = CreateFrame("Frame", nil, relativeFrame)
            divider:SetSize(rowWidth, 22)
            divider:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 0, yOffset)
            divider.isYearDivider = true
            local yearText = divider:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            yearText:SetPoint("LEFT", 6, 0)
            yearText:SetText(tostring(thisYear))
            yearText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            local line = divider:CreateTexture(nil, "ARTWORK")
            line:SetHeight(1)
            line:SetPoint("LEFT", yearText, "RIGHT", 8, 0)
            line:SetPoint("RIGHT", divider, "RIGHT", -4, 0)
            line:SetColorTexture(MCL_SHADE("BORDER_DEFAULT", 0.6))
            table.insert(layoutOrder, {type = "divider", frame = divider})
            yOffset = yOffset - 26
        end

        
        local mountList = {}
        if categoryData.mounts then
            for _, m in ipairs(categoryData.mounts) do table.insert(mountList, m) end
        end
        if categoryData.mountID then
            for _, m in ipairs(categoryData.mountID) do table.insert(mountList, m) end
        end

        
        if MCLcore.Function.CheckIfHidden then
            local visibleList = {}
            for _, m in ipairs(mountList) do
                local mid = MCLcore.Function:GetMountID(m)
                if not (mid and MCLcore.Function:CheckIfHidden("m" .. mid)) then
                    table.insert(visibleList, m)
                end
            end
            mountList = visibleList
        end

        local totalMounts, collectedMounts, displayedMounts = 0, 0, 0
        for _, mountId in ipairs(mountList) do
            local mount_Id = MCLcore.Function:GetMountID(mountId)
            if mount_Id then
                local faction, faction_specific = MCLcore.Function.IsMountFactionSpecific(mountId)
                local playerFaction = UnitFactionGroup("player")
                local allowed = not faction_specific
                if faction_specific then
                    if faction == 0 then faction = "Horde" elseif faction == 1 then faction = "Alliance" end
                    allowed = (faction == playerFaction)
                end
                if allowed then
                    totalMounts = totalMounts + 1
                    if IsMountCollected(mount_Id) then collectedMounts = collectedMounts + 1 end
                    if not (MCL_SETTINGS.hideCollectedMounts and IsMountCollected(mount_Id)) then
                        displayedMounts = displayedMounts + 1
                    end
                end
            end
        end

        
        
        
        
        
        
        
        
        
        local nothingToShow = (displayedMounts == 0 and #mountList == 0)
        local allCollectedAndHidden =
            MCL_SETTINGS.hideCollectedMounts and totalMounts > 0 and displayedMounts == 0

        if nothingToShow or allCollectedAndHidden then
            
        else

        SortMountList(mountList, MCL_SETTINGS.mountSortMode)

        local mountCountForLayout = displayedMounts
        if mountCountForLayout == 0 and #mountList > 0 then
            mountCountForLayout = #mountList
        end

        
        local mountsPerRow = math.floor((rowWidth - MOUNT_AREA_START - 10) / (MOUNT_SIZE + MOUNT_SPACING))
        mountsPerRow = math.max(2, mountsPerRow)
        local numRows = math.ceil(mountCountForLayout / mountsPerRow)
        local expandedHeight = math.max(ROW_COLLAPSED_HEIGHT, 10 + numRows * (MOUNT_SIZE + MOUNT_SPACING) + 6)

        
        local collapseKey = (sectionName or "Trading Post") .. ":" .. (categoryData.name or categoryName)
        local isCollapsed = MCL_SETTINGS.collapsedCategories[collapseKey] or false

        local row = CreateFrame("Frame", nil, relativeFrame, "BackdropTemplate")
        row:SetWidth(rowWidth)
        row:SetHeight(isCollapsed and ROW_COLLAPSED_HEIGHT or expandedHeight)
        row:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 0, yOffset)
        row:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(row),
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        row:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.9))
        row:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
        row.collapseKey = collapseKey
        row.expandedHeight = expandedHeight
        row.isCollapsed = isCollapsed

        
        row.toggleBtn = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.toggleBtn:SetSize(14, 14)
        row.toggleBtn:SetPoint("LEFT", row, "LEFT", 4, 0)
        row.toggleBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(row.toggleBtn),
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        row.toggleBtn:SetBackdropColor(MCL_SHADE("SURFACE_PANEL", 0.9))
        row.toggleBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
        row.toggleLabel = row.toggleBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.toggleLabel:SetPoint("CENTER", 0, 1)
        row.toggleLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        row.toggleLabel:SetText(isCollapsed and "+" or "\226\136\146")

        
        row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.title:SetPoint("LEFT", row, "LEFT", 22, 0)
        row.title:SetWidth(LABEL_WIDTH - 26)
        row.title:SetJustifyH("LEFT")
        
        local displayName = categoryData.name or categoryName
        local month, year = (displayName):match("^(%a+)%s+(%d+)$")
        if month and year and L[month] then
            displayName = L[month] .. " " .. year
        else
            displayName = L[displayName] or displayName
        end
        row.title:SetText(displayName)
        row.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))

        
        row.inlineCount = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.inlineCount:SetPoint("LEFT", row.title, "RIGHT", 4, 0)
        row.inlineCount:SetText(string.format("|cff888888(%d/%d)|r", collectedMounts, totalMounts))

        
        if totalMounts > 0 then
            local pipWidth = 60
            local pipHeight = 4
            local pip = CreateFrame("Frame", nil, row, "BackdropTemplate")
            pip:SetSize(pipWidth, pipHeight)
            pip:SetPoint("LEFT", row.inlineCount, "RIGHT", 6, 0)
            pip:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8x8"})
            pip:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.8))
            local fill = pip:CreateTexture(nil, "OVERLAY")
            fill:SetHeight(pipHeight)
            fill:SetPoint("LEFT", pip, "LEFT", 0, 0)
            fill:SetWidth(math.max(1, pipWidth * (collectedMounts / totalMounts)))
            local percentage = (collectedMounts / totalMounts) * 100
            local cols = MCL_SETTINGS.progressColors
            if cols then
                if percentage >= 100 then
                    fill:SetColorTexture(cols.complete.r, cols.complete.g, cols.complete.b, 1)
                elseif percentage >= 66 then
                    fill:SetColorTexture(cols.high.r, cols.high.g, cols.high.b, 1)
                elseif percentage >= 33 then
                    fill:SetColorTexture(cols.medium.r, cols.medium.g, cols.medium.b, 1)
                else
                    fill:SetColorTexture(cols.low.r, cols.low.g, cols.low.b, 1)
                end
            else
                fill:SetColorTexture(unpack(MCL_COLORS.BORDER_STRONG))
            end
            row.pip = pip
        end

        
        local mountGridHeight = numRows * (MOUNT_SIZE + MOUNT_SPACING)
        local mountStartX = MOUNT_AREA_START
        local mountStartY = -math.max(4, (expandedHeight - mountGridHeight) / 2)
        local mountConfig = {
            maxDisplayMounts = #mountList,
            mountsPerRow = mountsPerRow,
            mountSize = MOUNT_SIZE,
            actualSpacing = MOUNT_SPACING,
            rowSpacing = MOUNT_SPACING,
            mountStartX = mountStartX,
            mountStartY = mountStartY,
            categoryName = categoryData.name or categoryName,
            sectionName = sectionName or "Trading Post",
        }
        ThrottledMountCreation(mountList, row, mountConfig, function() end)

        
        local function SetRowCollapsed(r, collapsed)
            r.isCollapsed = collapsed
            r:SetHeight(collapsed and ROW_COLLAPSED_HEIGHT or r.expandedHeight)
            r.toggleLabel:SetText(collapsed and "+" or "\226\136\146")
            for _, child in ipairs({r:GetChildren()}) do
                if child ~= r.titleBtn and child ~= r.toggleBtn and child ~= r.pip then
                    if collapsed then child:Hide() else child:Show() end
                end
            end
        end

        if isCollapsed then SetRowCollapsed(row, true) end

        
        row.titleBtn = CreateFrame("Button", nil, row)
        row.titleBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        row.titleBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
        row.titleBtn:SetHeight(ROW_COLLAPSED_HEIGHT)
        row.titleBtn:SetFrameLevel(row:GetFrameLevel() + 5)
        row.titleBtn:SetScript("OnEnter", function()
            row.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            row:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
            row.toggleBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
            row.toggleLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        end)
        row.titleBtn:SetScript("OnLeave", function()
            row.title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            row:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
            row.toggleBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_DEFAULT))
            row.toggleLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        end)

        table.insert(allRowFrames, row)
        table.insert(layoutOrder, {type = "row", frame = row})

        
        local effectiveH = isCollapsed and ROW_COLLAPSED_HEIGHT or expandedHeight
        yOffset = yOffset - (effectiveH + ROW_PADDING)

        
        row.titleBtn:SetScript("OnClick", function()
            local newState = not row.isCollapsed
            MCL_SETTINGS.collapsedCategories[row.collapseKey] = newState or nil
            SetRowCollapsed(row, newState)
            
            local y = -50
            for _, entry in ipairs(layoutOrder) do
                entry.frame:ClearAllPoints()
                entry.frame:SetPoint("TOPLEFT", relativeFrame, "TOPLEFT", 0, y)
                if entry.type == "divider" then
                    y = y - 26
                else
                    local h = entry.frame.isCollapsed and ROW_COLLAPSED_HEIGHT or entry.frame.expandedHeight
                    y = y - (h + ROW_PADDING)
                end
            end
            relativeFrame:SetHeight(math.abs(y) + 20)
        end)

        end 
    end

    relativeFrame:SetHeight(math.abs(yOffset) + 20)
end


function MCL_frames:GetCurrentFrameDimensions()
    if MCL_mainFrame then
        local width = MCL_mainFrame:GetWidth()
        local height = MCL_mainFrame:GetHeight()
        return width, height
    end
    return main_frame_width, main_frame_height  
end


function MCL_frames:RefreshLayout()
    if not MCL_mainFrame then return end
    
    
    local selectedTabName = nil
    local navFrame = MCLcore.MCL_MF_Nav
    if navFrame and navFrame.tabs then
        for _, tab in ipairs(navFrame.tabs) do
            if tab.content and tab.content:IsShown() then
                selectedTabName = tab.section and tab.section.name
                break
            end
        end
    end
    
    
    if MCLcore.Search and MCLcore.Search.HideSearchDropdown then
        MCLcore.Search:HideSearchDropdown()
    end
    
    
    MCL_mainFrame.ScrollFrame:ClearAllPoints()
    MCL_mainFrame.ScrollFrame:SetPoint("TOPLEFT", MCL_mainFrame, "TOPLEFT", 10, -44)
    MCL_mainFrame.ScrollFrame:SetPoint("BOTTOMRIGHT", MCL_mainFrame, "BOTTOMRIGHT", -10, 10)
    
    
    if MCL_mainFrame.ScrollChild then
        local currentWidth, currentHeight = MCL_frames:GetCurrentFrameDimensions()
        MCL_mainFrame.ScrollChild:SetSize(currentWidth - 20, currentHeight)
    end
    
    
    if MCLcore.MCL_MF_Nav then
        local _, currentHeight = MCL_frames:GetCurrentFrameDimensions()
        MCLcore.MCL_MF_Nav:SetHeight(currentHeight)
    end
    
    
    if MCL_frames.SetTabs then
        MCL_frames:SetTabs()
        
        
        
        
        
        if MCLcore.overview then
            
            ReleaseFrameChildren(MCLcore.overview)
            
            
            if MCLcore.overviewFrames then
                MCLcore.overviewFrames = {}
            end
            MCLcore.overviewTotalBar   = nil
            MCLcore.overviewTotalCount = nil
            
            
            if MCLcore.sections and MCL_frames.createOverviewCategory then
                MCL_frames:createOverviewCategory(MCLcore.sections, MCLcore.overview)
            end
        end
        
        
        if selectedTabName and navFrame and navFrame.tabs then
            for _, tab in ipairs(navFrame.tabs) do
                if tab.section and tab.section.name == selectedTabName then
                    
                    
                    
                    for _, t in ipairs(navFrame.tabs) do
                        if t.content then t.content:Hide() end
                    end
                    MCL_frames:ApplyTabSelection(tab, navFrame.tabs)
                    if MCL_mainFrame and MCL_mainFrame.ScrollFrame then
                        
                        MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
                        if tab.content then
                            tab.content:Show()
                        end
                        MCL_mainFrame.ScrollFrame:SetVerticalScroll(0)
                    end
                    break
                end
            end
        end
    end
    
    
    if MCLcore.MountCard and MCLcore.MountCard.Resize then
        MCLcore.MountCard.Resize()
    end
    
    collectgarbage("collect")    
end




function MCL_frames:SaveFrameSize()
    if MCL_mainFrame and MCL_SETTINGS then
        MCL_SETTINGS.frameWidth = MCL_mainFrame:GetWidth()
        MCL_SETTINGS.frameHeight = MCL_mainFrame:GetHeight()
        
        
        if MCLcore.MountCard and MCLcore.MountCard.Resize then
            MCLcore.MountCard.Resize()
        end
    end
end


function MCL_frames:RestoreFrameSize()
    if MCL_mainFrame and MCL_SETTINGS then
        local width = MCL_SETTINGS.frameWidth or main_frame_width
        local height = MCL_SETTINGS.frameHeight or main_frame_height

        
        
        
        width  = math.max(900, math.min(width, 1600))
        height = math.max(600, math.min(height, 1000))

        MCL_mainFrame:SetSize(width, height)
    end
end

