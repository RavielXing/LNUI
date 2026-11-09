BuildEnv(...)

local WHITE8X8 = [[Interface\Buttons\WHITE8X8]]
local SEARCH_PIECES = { 'Left', 'Right', 'Middle' }

local function SetSearchBoxHeight(box, height)
    box:SetHeight(height)
    for _, key in ipairs(SEARCH_PIECES) do
        local piece = box[key]
        if piece then
            piece:SetHeight(height)
        end
    end
end

local function MoveAutoCompleteSelection(frame, delta)
    local count = frame:GetItemCount()
    if not count or count < 1 then
        return
    end
    local index = frame:GetSelected()
    if not index then
        index = delta == 1 and 1 or count
    else
        index = (index + delta - 1) % count + 1
    end

    local offset = frame:GetOffset()
    local maxCount = frame:GetMaxCount()
    if index < offset then
        offset = index
    elseif index >= offset + maxCount then
        offset = index - maxCount + 1
    end

    frame:SetOffset(offset)
    frame:SetSelected(index)
end

local menuValueSet, menuValueSetFor = {}, nil
local function CollectMenuValues(menuTable, set)
    for _, v in ipairs(menuTable) do
        if v.value then
            set[v.value] = true
        end
        if v.menuTable then
            CollectMenuValues(v.menuTable, set)
        end
    end
end
local function MenuHasValue(menuTable, value)
    if not menuTable then
        return false
    end
    if menuValueSetFor ~= menuTable then
        menuValueSet = {}
        CollectMenuValues(menuTable, menuValueSet)
        menuValueSetFor = menuTable
    end
    return menuValueSet[value] == true
end

function BrowsePanel:CreateSearchAutoComplete()
    local SearchBox = LFGListFrame.SearchPanel.SearchBox

    local AutoCompleteFrame = UI:GetClass('AutoCompleteFrame'):New(self)

    local function ChooseAutoCompleteItem(item)
        AutoCompleteFrame:Hide()
        SearchBox:ClearFocus()
        if not item then
            return
        end
        if self.ActivityDropdown:GetValue() == item.code then
            C_LFGList.SetSearchToActivity(item.activityId)
            self:DoSearch()
        else
            self.ActivityDropdown:SetValue(item.code)
        end
    end

    do
        AutoCompleteFrame:Hide()
        AutoCompleteFrame:SetPoint('TOPLEFT', SearchBox, 'BOTTOMLEFT', 5, 0)
        AutoCompleteFrame:SetPoint('TOPRIGHT', SearchBox, 'BOTTOMRIGHT', -10, 0)
        AutoCompleteFrame:SetHeight(1)
        AutoCompleteFrame:SetColumnCount(1)
        AutoCompleteFrame:SetRowCount(10)
        AutoCompleteFrame:SetScrollStep(9)
        AutoCompleteFrame:SetSelectMode('RADIO')
        AutoCompleteFrame:SetCallback('OnItemFormatted', function(_, button, item)
            button:SetText(item.name)
        end)
        AutoCompleteFrame:SetCallback('OnItemClick', function(_, _, item)
            ChooseAutoCompleteItem(item)
        end)
        AutoCompleteFrame:SetFrameLevel(self:GetFrameLevel() + 50)
    end
    return SearchBox, AutoCompleteFrame, ChooseAutoCompleteItem
end

function BrowsePanel:HookSearchBoxScripts(SearchBox, ChooseAutoCompleteItem)
    local blizzScripts = {}
    for _, script in ipairs({ 'OnEnterPressed', 'OnTextChanged', 'OnEditFocusGained', 'OnEditFocusLost', 'OnArrowPressed', 'OnTabPressed' }) do
        blizzScripts[script] = SearchBox:GetScript(script)
    end
    local blizzClear = SearchBox.clearButton:GetScript('OnClick')
    local function Borrowed()
        return SearchBox:GetParent() == self
    end
    local function callBlizz(f, ...)
        if f then
            return f(...)
        end
    end

    local function UpdateSearchAutoComplete()
        if not Borrowed() then
            return
        end
        SearchBoxTemplate_OnTextChanged(SearchBox)

        local text = SearchBox:GetText():trim()
        local list = SearchBox:HasFocus() and text ~= ''
            and C_LFGList.GetAvailableActivities(nil, nil, nil, text)
        if not list or #list == 0 then
            self.AutoCompleteFrame:Hide()
            return
        end
        local menuTable = self.ActivityDropdown:GetMenuTable()
        local items = {}
        for _, v in ipairs(list) do
            local item = GetAutoCompleteItem(v)
            if item and MenuHasValue(menuTable, item.code) then
                items[#items + 1] = item
            end
        end
        table.sort(items, function(lhs, rhs)
            return lhs.order < rhs.order
        end)
        if #items == 0 then
            self.AutoCompleteFrame:Hide()
            return
        end
        local selectedItem = self.AutoCompleteFrame.selectedItem
        self.AutoCompleteFrame:SetOffset(1)
        self.AutoCompleteFrame:SetItemList(items)
        self.AutoCompleteFrame:SetSelectedItem(selectedItem)
        local selected = self.AutoCompleteFrame:GetSelected()
        if selected and selected > self.AutoCompleteFrame:GetMaxCount() then
            self.AutoCompleteFrame:SetSelected(nil)
        end
        self.AutoCompleteFrame:Refresh()
        self.AutoCompleteFrame:Show()
    end

    self.SearchBox:SetScript('OnEnterPressed', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnEnterPressed, SearchBox, ...)
        end
        local item = self.AutoCompleteFrame:IsShown() and self.AutoCompleteFrame:GetSelectedItem()
        if item then
            ChooseAutoCompleteItem(item)
        else
            SearchBox:ClearFocus()
            self:DoSearch()
        end
    end)
    self.SearchBox:SetScript('OnTextChanged', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnTextChanged, SearchBox, ...)
        end
        UpdateSearchAutoComplete()
    end)
    self.SearchBox:SetScript('OnEditFocusGained', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnEditFocusGained, SearchBox, ...)
        end
        UpdateSearchAutoComplete()
    end)
    self.SearchBox:SetScript('OnEditFocusLost', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnEditFocusLost, SearchBox, ...)
        end
        UpdateSearchAutoComplete()
    end)
    EventRegistry:RegisterCallback('UI.QueryStickyFocusFrames', function(_, request)
        if Borrowed() then
            request:AddFrame(self.AutoCompleteFrame)
        end
    end, self)
    self.SearchBox:SetScript('OnArrowPressed', function(SearchBox, key, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnArrowPressed, SearchBox, key, ...)
        end
        if not self.AutoCompleteFrame:IsShown() then
            return
        end
        local delta = key == 'UP' and -1 or key == 'DOWN' and 1
        if not delta then
            return
        end
        MoveAutoCompleteSelection(self.AutoCompleteFrame, delta)
    end)
    self.SearchBox:SetScript('OnTabPressed', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnTabPressed, SearchBox, ...)
        end
        if not self.AutoCompleteFrame:IsShown() then
            return
        end
        MoveAutoCompleteSelection(self.AutoCompleteFrame, IsShiftKeyDown() and -1 or 1)
    end)

    self.SearchBox.clearButton:SetScript('OnClick', function(btn, ...)
        if not Borrowed() then
            return callBlizz(blizzClear, btn, ...)
        end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        C_LFGList.ClearSearchTextFields()
        btn:GetParent():ClearFocus()
        local dropdown = self.ActivityDropdown
        local item = dropdown:GetItem()
        if item and item.activityId and item.categoryId then
            local code = GetActivityCode(nil, nil, item.categoryId)
            dropdown:SetValue(code)
            if dropdown:GetValue() == code then
                return
            end
        end
        self:DoSearch()
    end)

    LFGListFrame.SearchPanel.AutoCompleteFrame:Hide()
end

function BrowsePanel:ReclaimSearchBox()

    LFGListFrame.SearchPanel.AutoCompleteFrame:Hide()

    self.SearchBox:ClearAllPoints()
    self.SearchBox:SetParent(self)
    self.SearchBox:SetPoint('LEFT', self.ActivityDropdown, 'RIGHT', 20, 0)
    self.SearchBox:SetWidth(220)
    if UI.native then
        if not self.SearchBoxNativeHeight or self.SearchBoxNativeHeight <= 0 then
            local height = self.SearchBox:GetHeight()
            self.SearchBoxNativeHeight = height and height > 0 and height or 20
            self.SearchBoxPieceHeights = {}
            for _, key in ipairs(SEARCH_PIECES) do
                local piece = self.SearchBox[key]
                if piece then
                    self.SearchBoxPieceHeights[key] = piece:GetHeight()
                end
            end
        end
        SetSearchBoxHeight(self.SearchBox, 26)
    end
end

function BrowsePanel:ReleaseSearchBox()
    self.AutoCompleteFrame:Hide()
    if UI.native and self.SearchBoxNativeHeight then
        self.SearchBox:SetHeight(self.SearchBoxNativeHeight)
        for _, key in ipairs(SEARCH_PIECES) do
            local piece = self.SearchBox[key]
            if piece then
                piece:SetHeight((self.SearchBoxPieceHeights and self.SearchBoxPieceHeights[key]) or 20)
            end
        end
    end

    self.SearchBox:ClearAllPoints();
    self.SearchBox:SetParent(LFGListFrame.SearchPanel)
    self.SearchBox:SetPoint('TOPLEFT', LFGListFrame.SearchPanel.CategoryName, 'BOTTOMLEFT', 4, -7)
    self.SearchBox:SetPoint('RIGHT', LFGListFrame.SearchPanel.FilterButton, 'LEFT', -42, 0)
end
