





local _, addon = ...

local DEBOUNCE_DELAY = addon.CONSTANTS.TIMER.SEARCH_DEBOUNCE

addon.SearchBox = {}
local SearchBox = addon.SearchBox

SearchBox.frame = nil
SearchBox.debounceTimer = nil
SearchBox.lastSearchText = nil
SearchBox.pendingSearchText = nil  


local function NormalizeSearchText(text)
    if not text then return nil end

    local trimmed = strtrim(text)
    if trimmed == "" then
        return nil
    end

    return trimmed
end

function SearchBox:Create(parent)
    if self.frame then return self.frame end

    
    local frame = CreateFrame("EditBox", "HousingCodexSearchBox", parent, "SearchBoxTemplate")
    frame:SetHeight(22)  
    frame:SetAutoFocus(false)
    self.frame = frame

    
    if frame.Instructions then
        frame.Instructions:SetText(addon.L["SEARCH_PLACEHOLDER"])
        frame.Instructions:SetWordWrap(false)
    end

    
    frame:HookScript("OnTextChanged", function(editBox, userInput)
        if userInput then
            self:OnTextChanged(editBox:GetText())
        end
    end)

    
    if frame.clearButton then
        frame.clearButton:HookScript("OnClick", function()
            self:CancelDebounce()
            self:ApplySearch(nil)
        end)
    end

    
    frame:SetScript("OnEnterPressed", function(editBox)
        self:CancelDebounce()
        self:ApplySearch(editBox:GetText())
        editBox:ClearFocus()
    end)

    
    frame:SetScript("OnEscapePressed", function(editBox)
        self:CancelDebounce()
        editBox:SetText("")
        self:ApplySearch(nil)
        editBox:ClearFocus()
    end)

    
    frame:HookScript("OnHide", function()
        if self.debounceTimer then
            self.pendingSearchText = frame:GetText()
        end
        self:CancelDebounce()
    end)

    
    frame:HookScript("OnShow", function()
        if self.pendingSearchText == nil then return end

        local pendingText = self.pendingSearchText
        self.pendingSearchText = nil
        self:ApplySearch(pendingText, true)
    end)

    return frame
end

function SearchBox:OnTextChanged(text)
    self:CancelDebounce()

    
    self.debounceTimer = C_Timer.NewTimer(DEBOUNCE_DELAY, function()
        self.debounceTimer = nil
        self:ApplySearch(text)
    end)
end

function SearchBox:CancelDebounce()
    if self.debounceTimer then
        self.debounceTimer:Cancel()
        self.debounceTimer = nil
    end
end

function SearchBox:ApplySearch(text, force)
    local searchText = NormalizeSearchText(text)

    
    
    
    if not addon.catalogSearcher then
        addon:Debug("SearchBox: Searcher not available, saving pending search")
        self.pendingSearchText = searchText
        self.lastSearchText = nil
        return
    end

    
    if not force and searchText == self.lastSearchText then return end

    
    self.lastSearchText = searchText
    self.pendingSearchText = nil

    addon:Debug("SearchBox: Applying search: " .. tostring(searchText))

    
    addon:WithSearcherBatchUpdate("ApplySearch", function()
        addon.catalogSearcher:SetSearchText(searchText)

        
        if searchText then
            if addon.Categories then
                addon.Categories:ClearFocusOnly()
            end
            addon.catalogSearcher:SetFilteredCategoryID(nil)
            addon.catalogSearcher:SetFilteredSubcategoryID(nil)
        end
    end)

    addon:FireEvent("SEARCH_TEXT_CHANGED", searchText)

    
    if addon.Filters then
        addon.Filters:SaveState()
    end
end

function SearchBox:Clear()
    if self.frame then
        self.frame:SetText("")
    end
    self:CancelDebounce()
    self.lastSearchText = nil
    self.pendingSearchText = nil
end

function SearchBox:GetText()
    return self.frame and self.frame:GetText() or ""
end


addon:RegisterInternalEvent("DATA_LOADED", function()
    if SearchBox.pendingSearchText ~= nil then
        addon:Debug("SearchBox: Re-applying pending search after data load")
        SearchBox:ApplySearch(SearchBox.pendingSearchText, true)
        return
    end

    local visibleText = SearchBox:GetText()
    if visibleText and visibleText ~= "" then
        addon:Debug("SearchBox: Re-applying visible search after data load")
        SearchBox:ApplySearch(visibleText, true)
    end
end)
