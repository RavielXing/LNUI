local _, MCLcore = ...;
local L = MCLcore.L or {}






local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo



local function InitializeSearch()
    if not MCLcore.Search then
        
        MCLcore.Search = {}

        
        MCLcore.Search.searchResults = {}
        MCLcore.Search.currentSearchTerm = ""
        MCLcore.Search.isSearchActive = false

        
        function MCLcore.Search:PerformSearch(searchTerm)
            if not searchTerm or searchTerm == "" then
                self:ClearSearch()
                return
            end
            
            
            searchTerm = searchTerm:gsub("^%s*(.-)%s*$", "%1")
            if searchTerm == "" then
                self:ClearSearch()
                return
            end
            
            self.currentSearchTerm = searchTerm:lower()
            self.isSearchActive = true
            self.searchResults = {}
            
            
            for sectionIndex, section in ipairs(MCLcore.sectionNames) do
                if section.mounts then
                    
                    local categories = section.mounts.categories or section.mounts
                    if categories then
                        for categoryName, categoryData in pairs(categories) do
                            if type(categoryData) == "table" then
                                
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
                                
                                for _, mountId in ipairs(mountList) do
                                    local mount_Id = MCLcore.Function:GetMountID(mountId)
                                    if mount_Id then
                                        local mountName, spellID, icon = C_MountJournal.GetMountInfoByID(mount_Id)
                                        local isCollected = IsMountCollected(mount_Id)
                                        
                                        
                                        if MCL_SETTINGS.hideCollectedMounts and isCollected then
                                            
                                        else
                                            
                                            local matchFound = false
                                            local matchedName = nil
                                            local searchTerm = self.currentSearchTerm
                                            
                                            
                                            if mountName and mountName:lower():find(searchTerm, 1, true) then
                                                matchFound = true
                                                matchedName = mountName
                                            end
                                            
                                            
                                            if not matchFound and type(mountId) == "number" then
                                                local itemName = GetItemInfo(mountId)
                                                if itemName and itemName:lower():find(searchTerm, 1, true) then
                                                    matchFound = true
                                                    matchedName = itemName
                                                end
                                            end
                                            
                                            if matchFound then
                                                table.insert(self.searchResults, {
                                                    mountId = mountId,
                                                    mountID = mount_Id,
                                                    mountName = mountName,
                                                    matchedName = matchedName,
                                                    icon = icon,
                                                    spellID = spellID,
                                                    section = section.name,
                                                    category = categoryData.name or categoryName,
                                                    isCollected = isCollected
                                                })
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            
            
            self:DisplaySearchResults()
        end        function MCLcore.Search:ClearSearch()
            self.currentSearchTerm = ""
            self.isSearchActive = false
            self.searchResults = {}
            
            
            self:ClearHighlighting()
            
            
            self:HideSearchDropdown()
            
            
            if MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.searchBox then
                MCLcore.MCL_MF_Nav.searchBox:SetText("")
                if MCLcore.MCL_MF_Nav.searchPlaceholder then
                    MCLcore.MCL_MF_Nav.searchPlaceholder:Show()
                end
            end
        end

        function MCLcore.Search:ClearSearchAndGoToOverview()
            self.currentSearchTerm = ""
            self.isSearchActive = false
            self.searchResults = {}
            
            
            self:ClearHighlighting()
            
            
            self:HideSearchDropdown()
            
            
            if MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.searchBox then
                MCLcore.MCL_MF_Nav.searchBox:SetText("")
                if MCLcore.MCL_MF_Nav.searchPlaceholder then
                    MCLcore.MCL_MF_Nav.searchPlaceholder:Show()
                end
            end
        end
        function MCLcore.Search:DisplaySearchResults()
            if not MCL_mainFrame then return end

            
            self:ShowSearchDropdown()
        end

        function MCLcore.Search:HideSearchDropdown()
            if MCLcore.searchDropdown then
                MCLcore.searchDropdown:Hide()
            end
        end

        function MCLcore.Search:ShowSearchDropdown()
            local nav = MCLcore.MCL_MF_Nav
            if not nav or not nav.searchContainer then return end

            
            if not MCLcore.searchDropdown then
                local dd = CreateFrame("Frame", "MCLSearchDropdown", UIParent, "BackdropTemplate")
                dd:SetFrameStrata("TOOLTIP")  
                dd:SetFrameLevel(200)
                dd:SetClampedToScreen(true)
                dd:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                    edgeSize = MCL_PixelEdge(dd)
                })
                dd:SetBackdropColor(MCLcore.C.Surface("SURFACE_2"))
                dd:SetBackdropBorderColor(unpack(MCLcore.C.COLORS.BORDER_DEFAULT))

                
                dd.scroll = CreateFrame("ScrollFrame", nil, dd, "UIPanelScrollFrameTemplate")
                dd.scroll:SetPoint("TOPLEFT", dd, "TOPLEFT", 6, -6)
                dd.scroll:SetPoint("BOTTOMRIGHT", dd, "BOTTOMRIGHT", -24, 6)

                dd.scrollChild = CreateFrame("Frame", nil, dd.scroll)
                dd.scrollChild:SetWidth(1) 
                dd.scroll:SetScrollChild(dd.scrollChild)

                
                dd.scroll.ScrollBar:SetPoint("TOPLEFT", dd.scroll, "TOPRIGHT", 2, -16)
                dd.scroll.ScrollBar:SetPoint("BOTTOMLEFT", dd.scroll, "BOTTOMRIGHT", 2, 16)

                MCLcore.searchDropdown = dd
            end

            local dd = MCLcore.searchDropdown

            
            dd:ClearAllPoints()
            dd:SetPoint("TOPLEFT", nav.searchContainer, "BOTTOMLEFT", 0, -2)
            
            local ddWidth = 400
            local maxHeight = 420
            dd:SetSize(ddWidth, maxHeight)
            dd.scrollChild:SetWidth(ddWidth - 30)

            
            if dd.rows then
                for _, row in ipairs(dd.rows) do
                    row:Hide()
                    row:ClearAllPoints()
                    row:SetParent(nil)
                end
            end
            dd.rows = {}

            
            if dd.moreText then
                dd.moreText:Hide()
            end

            
            local headerHeight = 20
            if not dd.header then
                dd.header = dd.scrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                dd.header:SetPoint("TOPLEFT", dd.scrollChild, "TOPLEFT", 4, -2)
                dd.header:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            end
            local header = dd.header
            header:Show()

            if #self.searchResults == 0 then
                header:SetText(string.format(L["No mounts found matching '%s'"], self.currentSearchTerm))
                dd.scrollChild:SetHeight(headerHeight + 8)
                dd:SetHeight(headerHeight + 20)
                dd:Show()
                return
            end

            header:SetText(#self.searchResults == 1 and string.format(L["%d result"], #self.searchResults) or string.format(L["%d results"], #self.searchResults))

            
            local rowHeight = 24
            local yOffset = -(headerHeight + 4)
            local maxResults = 50  

            for i, result in ipairs(self.searchResults) do
                if i > maxResults then break end

                local row = CreateFrame("Button", nil, dd.scrollChild, "BackdropTemplate")
                row:SetSize(ddWidth - 32, rowHeight)
                row:SetPoint("TOPLEFT", dd.scrollChild, "TOPLEFT", 2, yOffset)

                
                row:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                })
                row:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))  
                row:SetScript("OnEnter", function(self)
                    self:SetBackdropColor(unpack(MCLcore.C.COLORS.SURFACE_RAISED))
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    if type(result.mountId) == "number" then
                        GameTooltip:SetItemByID(result.mountId)
                    else
                        GameTooltip:SetMountBySpellID(result.spellID)
                    end
                    GameTooltip:Show()

                    
                    
                    if MCLcore and MCLcore.MountCard and MCL_SETTINGS and MCL_SETTINGS.enableMountCardHover then
                        MCLcore.MountCard.ShowOnHover({
                            mountID  = result.mountID,
                            id       = result.mountID,
                            name     = result.mountName,
                            category = result.category,
                            section  = result.section,
                        }, self, 0.2)
                    end
                end)
                row:SetScript("OnLeave", function(self)
                    self:SetBackdropColor(unpack(MCL_COLORS.TRANSPARENT))
                    GameTooltip:Hide()
                end)

                
                row:SetScript("OnClick", function(_, button)
                    if button == "LeftButton" then
                        dd:Hide()
                        MCLcore.Search:NavigateToMount(result)
                    end
                end)
                row:EnableMouse(true)

                
                local icon = row:CreateTexture(nil, "ARTWORK")
                icon:SetSize(rowHeight - 4, rowHeight - 4)
                icon:SetPoint("LEFT", row, "LEFT", 4, 0)
                icon:SetTexture(result.icon)
                if not result.isCollected then
                    icon:SetDesaturated(true)
                    icon:SetAlpha(0.6)
                end

                
                local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                nameText:SetPoint("LEFT", icon, "RIGHT", 6, 0)
                nameText:SetWidth(ddWidth - 180)
                nameText:SetJustifyH("LEFT")
                nameText:SetWordWrap(false)
                if result.isCollected then
                    nameText:SetText(result.mountName or L["Unknown"])
                    nameText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
                else
                    nameText:SetText(result.mountName or L["Unknown"])
                    nameText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                end

                
                local sourceText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
                sourceText:SetPoint("RIGHT", row, "RIGHT", -4, 0)
                sourceText:SetJustifyH("RIGHT")
                sourceText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                local shortSource = (result.category and L[result.category] or result.category) or (result.section and L[result.section] or result.section) or ""
                if #shortSource > 20 then
                    shortSource = shortSource:sub(1, 18) .. ".."
                end
                sourceText:SetText(shortSource)

                
                if result.isCollected then
                    local dot = row:CreateTexture(nil, "OVERLAY")
                    dot:SetSize(8, 8)
                    dot:SetPoint("RIGHT", sourceText, "LEFT", -4, 0)
                    dot:SetColorTexture(MCL_SHADE("BORDER_SUCCESS", 1))
                end

                table.insert(dd.rows, row)
                yOffset = yOffset - rowHeight
            end

            
            if #self.searchResults > maxResults then
                if not dd.moreText then
                    dd.moreText = dd.scrollChild:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
                    dd.moreText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                end
                dd.moreText:ClearAllPoints()
                dd.moreText:SetPoint("TOPLEFT", dd.scrollChild, "TOPLEFT", 8, yOffset - 4)
                dd.moreText:SetText(string.format("...and %d more", #self.searchResults - maxResults))
                dd.moreText:Show()
                yOffset = yOffset - 20
            end

            
            local contentHeight = math.abs(yOffset) + 8
            dd.scrollChild:SetHeight(contentHeight)
            dd:SetHeight(math.min(contentHeight + 14, maxHeight))
            dd:Show()
        end
        function MCLcore.Search:NavigateToMount(result)
            
            local targetSection = result.section
            
            
            self.currentSearchTerm = ""
            self.isSearchActive = false
            self.searchResults = {}
            
            
            self:ClearHighlighting()
            
            
            self:DestroySearchResultsFrame()
            
            
            if MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.searchBox then
                MCLcore.MCL_MF_Nav.searchBox:SetText("")
                if MCLcore.MCL_MF_Nav.searchPlaceholder then
                    MCLcore.MCL_MF_Nav.searchPlaceholder:Show()
                end
            end
            
            
            self.previouslySelectedTab = nil
            
            
            if MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.tabs then
                for i, tab in ipairs(MCLcore.MCL_MF_Nav.tabs) do
                    if tab.section and tab.section.name == targetSection then
                        
                        
                        if MCLcore.HideAllTabContents then
                            MCLcore.HideAllTabContents()
                        end

                        
                        
                        
                        if MCLcore.Frames and MCLcore.Frames.ApplyTabSelection then
                            MCLcore.Frames:ApplyTabSelection(tab, MCLcore.MCL_MF_Nav.tabs)
                        end
                        if tab.content and MCL_mainFrame.ScrollFrame then
                            
                            MCL_mainFrame.ScrollFrame:SetScrollChild(MCL_mainFrame.ScrollChild)
                            tab.content:Show()
                            MCL_mainFrame.ScrollFrame:SetVerticalScroll(0)
                        end
                        
                        MCLcore.currentlySelectedTab = tab
                        break
                    end
                end
            end
            
            
            MCLcore.Search.highlightMountId = result.mountId
            
            
            C_Timer.After(0.1, function()
                MCLcore.Search:HighlightMount(result.mountId)
            end)
            
            
            print("|cff00CCFFMount Collection Log:|r " .. string.format(L["MCL_SEARCH_FOUND"], result.mountName, L[result.section] or result.section, L[result.category] or result.category))
        end

        function MCLcore.Search:ClearHighlighting()
            
            if MCLcore.highlightedMountFrame then
                if MCLcore.highlightedMountFrame.originalBorderColor then
                    MCLcore.highlightedMountFrame:SetBackdropBorderColor(
                        MCLcore.highlightedMountFrame.originalBorderColor[1],
                        MCLcore.highlightedMountFrame.originalBorderColor[2],
                        MCLcore.highlightedMountFrame.originalBorderColor[3],
                        MCLcore.highlightedMountFrame.originalBorderColor[4]
                    )
                    MCLcore.highlightedMountFrame.originalBorderColor = nil
                end
                if MCLcore.highlightedMountFrame.highlightTimer then
                    MCLcore.highlightedMountFrame.highlightTimer:Cancel()
                    MCLcore.highlightedMountFrame.highlightTimer = nil
                end
                if MCLcore.highlightedMountFrame.searchGlowFrame then
                    MCLcore.highlightedMountFrame.searchGlowFrame:Hide()
                end
                MCLcore.highlightedMountFrame = nil
            end
        end

        function MCLcore.Search:HighlightMount(mountId)
            
            self:ClearHighlighting()
            
            
            local currentContent = MCL_mainFrame.ScrollFrame:GetScrollChild()
            if not currentContent then return end
            
            
            local function FindMountFrame(parent)
                for i = 1, parent:GetNumChildren() do
                    local child = select(i, parent:GetChildren())
                    if child and child.mountID then
                        local mount_Id = MCLcore.Function:GetMountID(child.mountID)
                        local target_Id = MCLcore.Function:GetMountID(mountId)
                        if mount_Id and target_Id and mount_Id == target_Id then
                            return child
                        end
                    end
                    
                    local found = FindMountFrame(child)
                    if found then return found end
                end
            end
            
            local mountFrame = FindMountFrame(currentContent)
            if mountFrame then
                
                local r, g, b, a = mountFrame:GetBackdropBorderColor()
                mountFrame.originalBorderColor = {r, g, b, a}
                
                
                MCLcore.highlightedMountFrame = mountFrame
                
                
                if not mountFrame.searchGlowFrame then
                    mountFrame.searchGlowFrame = CreateFrame("Frame", nil, mountFrame)
                    mountFrame.searchGlowFrame:SetAllPoints(mountFrame)
                    mountFrame.searchGlowFrame:SetFrameLevel(mountFrame:GetFrameLevel() + 20)
                    mountFrame.searchGlowFrame.tex = mountFrame.searchGlowFrame:CreateTexture(nil, "OVERLAY", nil, 7)
                    mountFrame.searchGlowFrame.tex:SetAllPoints(mountFrame.searchGlowFrame)
                    mountFrame.searchGlowFrame.tex:SetColorTexture(MCL_SHADE("BORDER_GOLD", 0.5))
                end
                mountFrame.searchGlowFrame:Show()
                
                
                local pulseCount = 0
                local pulseTimer = C_Timer.NewTicker(0.35, function()
                    pulseCount = pulseCount + 1
                    if pulseCount % 2 == 1 then
                        mountFrame:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_BRIGHT))  
                        if mountFrame.searchGlowFrame then mountFrame.searchGlowFrame.tex:SetAlpha(0.5) end
                    else
                        mountFrame:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 1))  
                        if mountFrame.searchGlowFrame then mountFrame.searchGlowFrame.tex:SetAlpha(0.15) end
                    end
                end)
                
                mountFrame.highlightTimer = pulseTimer
                
                
                local function StopHighlight(srcFrame)
                    if mountFrame.highlightTimer then
                        mountFrame.highlightTimer:Cancel()
                        mountFrame.highlightTimer = nil
                    end
                    if mountFrame.searchGlowFrame then mountFrame.searchGlowFrame:Hide() end
                    if mountFrame.originalBorderColor then
                        mountFrame:SetBackdropBorderColor(
                            mountFrame.originalBorderColor[1],
                            mountFrame.originalBorderColor[2],
                            mountFrame.originalBorderColor[3],
                            mountFrame.originalBorderColor[4]
                        )
                        mountFrame.originalBorderColor = nil
                    end
                    MCLcore.highlightedMountFrame = nil
                end
                
                
                local origOnEnter = mountFrame:GetScript("OnEnter")
                mountFrame:SetScript("OnEnter", function(self, ...)
                    StopHighlight(self)
                    if origOnEnter then origOnEnter(self, ...) end
                end)
                
                
                for i = 1, mountFrame:GetNumChildren() do
                    local child = select(i, mountFrame:GetChildren())
                    if child and child:IsObjectType("Button") and child.mountID then
                        local childOrigOnEnter = child:GetScript("OnEnter")
                        child:SetScript("OnEnter", function(self, ...)
                            StopHighlight(self)
                            if childOrigOnEnter then childOrigOnEnter(self, ...) end
                        end)
                        break
                    end
                end
                
                
                local frameTop = currentContent:GetTop()
                local frameBottom = currentContent:GetBottom()
                local mountTop = mountFrame:GetTop()
                local mountBottom = mountFrame:GetBottom()
                
                if frameTop and frameBottom and mountTop and mountBottom then
                    local scrollFrame = MCL_mainFrame.ScrollFrame
                    local scrollTop = scrollFrame:GetTop()
                    local scrollBottom = scrollFrame:GetBottom()
                    
                    
                    if mountTop > scrollTop or mountBottom < scrollBottom then
                        
                        local scrollHeight = scrollFrame:GetVerticalScrollRange()
                        local contentHeight = frameTop - frameBottom
                        local mountCenter = (mountTop + mountBottom) / 2
                        local targetScroll = (frameTop - mountCenter) / contentHeight * scrollHeight
                        
                        
                        targetScroll = math.max(0, math.min(targetScroll, scrollHeight))
                        scrollFrame:SetVerticalScroll(targetScroll)
                    end
                end
            end
        end
        
        function MCLcore.Search:RecreateSearchResultsFrame()
            
        end
        
        function MCLcore.Search:DestroySearchResultsFrame()
            
            self:HideSearchDropdown()
        end
    end
end


MCLcore = MCLcore or {}
MCLcore.InitializeSearch = InitializeSearch




SLASH_MCL1 = "/mcl";

SlashCmdList["MCL"] = function(msg)
    local cmd = msg:lower()
    if cmd == "help" then
        print("|cff00CCFF" .. L["MCL_HELP_HEADER"])
        print("|cffFF0000Show:|cffFFFFFF " .. L["MCL_HELP_SHOW"])
        print("|cffFF0000Icon:|cffFFFFFF " .. L["MCL_HELP_ICON"])
        print("|cffFF0000Config:|cffFFFFFF " .. L["MCL_HELP_CONFIG"])
        print("|cffFF0000Party:|cffFFFFFF " .. L["MCL_HELP_PARTY"])
        print("|cffFF0000Compare:|cffFFFFFF " .. L["MCL_HELP_COMPARE"])
        print("|cffFF0000Compare clear:|cffFFFFFF " .. L["MCL_HELP_COMPARE_CLEAR"])
        print("|cffFF0000Help:|cffFFFFFF " .. L["MCL_HELP_HELP"])
    elseif cmd == "show" or cmd == "" then
        MCLcore.Main.Toggle();
    elseif cmd == "icon" then
        MCLcore.Function.MCL_MM();
    elseif cmd == "debug" then
        MCLcore.Function:GetCollectedMounts();
    elseif cmd == "debugmounts" then
        if MCLcore.Main then
            MCLcore.Main:Init(true)
        end
    elseif cmd == "config" or cmd == "settings" then
        MCLcore.Frames:openSettings();
    elseif cmd == "audit" then
        
        if MCLcore.Function and MCLcore.Function.AuditJournal then
            MCLcore.Function:AuditJournal()
        end
    elseif cmd == "blocked" then
        
        
        local b = MCLcore.lastBlockedAction
        if b then
            print("|cff00CCFF[MCL]|r Last blocked action: |cffFF6060" .. b.event
                .. "|r on |cffFFFFFF" .. b.func .. "|r ("
                .. string.format("%.0f", GetTime() - b.when) .. "s ago)")
        else
            print("|cff00CCFF[MCL]|r No blocked action recorded this session.")
        end
    elseif cmd == "refresh" then
        if MCLcore.Main and type(MCLcore.Main.Init) == "function" then
            MCLcore.Main:Init(true)
        end
    elseif cmd == "cleanup" or cmd == "cleanpinned" then
        if MCLcore.Function and MCLcore.Function.CleanupInvalidPinnedMounts then
            print("|cff00CCFF[MCL]|r Starting cleanup of invalid pinned mounts...")
            MCLcore.Function:CleanupInvalidPinnedMounts()
            print("|cff00CCFF[MCL]|r Cleanup complete. Try viewing the Pinned tab now.")
        else
            print("|cffFF0000[MCL]|r Cleanup function not available.")
        end
    elseif cmd == "unhide" or cmd == "unhideall" or cmd == "showhidden" then
        if MCLcore.Function and MCLcore.Function.UnhideAll then
            local n = MCLcore.Function:UnhideAll()
            print("|cff00CCFF[MCL]|r Un-hid " .. tostring(n) .. " mount(s). All mounts are visible again.")
        else
            print("|cffFF0000[MCL]|r Hidden-mount feature not available.")
        end
    elseif cmd == "party" or cmd == "group" or cmd == "raid" then
        if MCLcore.PartyCheck then
            MCLcore.PartyCheck:SendRequest()
        else
            print("|cffFF0000[MCL]|r Party check module not loaded.")
        end
    elseif cmd:sub(1, 7) == "compare" then
        if not MCLcore.Compare then
            print("|cffFF0000[MCL]|r Compare module not loaded.")
        else
            local arg = cmd:sub(9):match("^%s*(.-)%s*$") or ""
            if arg == "" then
                
                MCLcore.Compare:ScanGroup()
            elseif arg == "clear" or arg == "off" or arg == "stop" then
                MCLcore.Compare:Deactivate()
            else
                
                MCLcore.Compare:RequestCollection(arg)
            end
        end
    elseif cmd == "testmount" then
        
        local testId = 230  
        local mountName, spellID, icon = C_MountJournal.GetMountInfoByID(testId)
            
        
        if MCL_PINNED and #MCL_PINNED > 0 then
            local firstPinned = MCL_PINNED[1]
            if firstPinned and firstPinned.mountID then
                local mountId = firstPinned.mountID
                local mount_Id = nil
                if string.sub(tostring(mountId), 1, 1) == "m" then
                    mount_Id = tonumber(string.sub(tostring(mountId), 2, -1))
                end
                if mount_Id then
                    local pMountName, pSpellID, pIcon = C_MountJournal.GetMountInfoByID(mount_Id)
                end
            end
        end
    end
 end
