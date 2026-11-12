BuildEnv(...)

-- 浏览页借用暴雪预创建队伍页的搜索框：我们自己的候选框、借用期间接管的几个脚本，以及借和还。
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

-- 候选框上下移一格，箭头键和Tab共用，delta为1向下、-1向上。
-- 别换成暴雪的LFGListSearchPanel_AutoCompleteAdvance：它读搜索框父面板上的AutoCompleteFrame.Results，
-- 借用期间那是我们的候选框，没有Results。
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

-- 活动下拉菜单里选得上的value，候选只留这些。
-- 菜单每次重建都是新表（GetActivitesMenuTable），按表本身缓存一份就够。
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

    -- 回车和点击共用。先收候选、放焦点：锁定活动时暴雪会把全名填进搜索框，焦点还在的话候选框会按全名再弹出来。
    -- 别往搜索框SetText：暴雪的安全搜索框（securityDisableSetText）插件写不进去，框里的字靠SetSearchToActivity填，
    -- Search()拿GetText()和全名比，靠的就是这个。
    local function ChooseAutoCompleteItem(item)
        AutoCompleteFrame:Hide()
        SearchBox:ClearFocus()
        if not item then
            return
        end
        if self.ActivityDropdown:GetValue() == item.code then
            -- 下拉框已经是这一项时SetValue不会再发OnSelectChanged，锁定和搜索得自己补。
            C_LFGList.SetSearchToActivity(item.activityId)
            self:DoSearch()
        else
            -- 走下拉框：OnSelectChanged里SetSearchToActivity，EndSet里DoSearch。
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
    -- 这个搜索框是从暴雪预创建队伍页借来的，面板关着时还回去（见OnHide）。
    -- 还回去以后得走暴雪自己的脚本，不然在暴雪页里回车、清空都不搜。
    local blizzScripts = {}
    for _, script in ipairs({ 'OnEnterPressed', 'OnTextChanged', 'OnEditFocusGained', 'OnEditFocusLost', 'OnArrowPressed', 'OnTabPressed' }) do
        blizzScripts[script] = SearchBox:GetScript(script)
    end
    local blizzClear = SearchBox.clearButton:GetScript('OnClick')
    local function Borrowed()
        return SearchBox:GetParent() == self
    end
    -- 暴雪那边某个脚本没挂（以后版本改了）也别让我们跟着崩。
    local function callBlizz(f, ...)
        if f then
            return f(...)
        end
    end

    -- 按当前文字重刷候选，输入变化和点进搜索框都走这里。
    local function UpdateSearchAutoComplete()
        if not Borrowed() then
            return
        end
        SearchBoxTemplate_OnTextChanged(SearchBox)

        local text = SearchBox:GetText():trim()
        -- 焦点不在搜索框上就直接收起；失焦也走这里，顺带收掉文字正好等于候选名的残留。
        local list = SearchBox:HasFocus() and text ~= ''
            and C_LFGList.GetAvailableActivities(nil, nil, nil, text)
        if not list or #list == 0 then
            self.AutoCompleteFrame:Hide()
            return
        end
        -- GetAutoCompleteItem对下架活动返回nil，直接塞进数组会留洞，table.sort读lhs.order就报错，所以先收拢再排。
        -- 只留活动类型菜单里选得上的：这里按全部分类查（暴雪只查当前分类），菜单不收的活动（比如PvE下的自定义分类）
        -- 选了SetValue也找不到，回车和点击都会落空。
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
        -- 换列表时按同一个活动把选中项找回来（找不到就清掉），别留旧下标：SetItemList不动下标，按项重定位要等下一帧，
        -- 这一帧里回车会选中新列表同位置的别的活动。按表比较是成立的：GetAutoCompleteItem按activityId缓存，同一活动总是同一张表。
        local selectedItem = self.AutoCompleteFrame.selectedItem
        -- 滚动位置也回到顶：它跨换列表、收起再弹出一直留着（OnHide只清选中），按一次上箭头滚到底以后，最前面的候选就一直看不见。
        self.AutoCompleteFrame:SetOffset(1)
        self.AutoCompleteFrame:SetItemList(items)
        self.AutoCompleteFrame:SetSelectedItem(selectedItem)
        -- 滚回顶以后，找回的选中项可能在第一屏外，看不见的高亮也会被回车选中。
        -- 跟暴雪一样（LFGListSearchPanel_UpdateAutoComplete），只在显示出来的那几条里找回，找不到就清。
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
        -- 点进搜索框刷一次候选，不然框里已经有字也不弹。
        UpdateSearchAutoComplete()
    end)
    self.SearchBox:SetScript('OnEditFocusLost', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnEditFocusLost, SearchBox, ...)
        end
        -- 点候选时不会走到这里：候选框登记成了粘焦点框（见下面UI.QueryStickyFocusFrames），鼠标按下时暴雪不清搜索框焦点。
        -- 走到这里就是真失焦，按没焦点直接收起。
        UpdateSearchAutoComplete()
    end)
    -- 鼠标按下时暴雪会清掉输入框焦点（ClearCurrentKeyboardFocus），只放过输入框自己和登记过的候选框。
    -- 借用期间得把我们的候选框登记上，不然点候选时焦点先丢、候选框先收起，点击落空。
    -- 还回去以后不登记，暴雪那页有它自己的候选框。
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
        -- 只认上下，左右是挪光标的（暴雪LFGListSearchPanelSearchBox_OnArrowPressed也只认UP/DOWN）。
        -- 把左右也当成往下选一格的话，回车会锁上一个没想选的活动。
        local delta = key == 'UP' and -1 or key == 'DOWN' and 1
        if not delta then
            return
        end
        MoveAutoCompleteSelection(self.AutoCompleteFrame, delta)
    end)
    -- 搜索框在暴雪那边时Tab由暴雪管，它导航的是自己的候选框。
    -- 归我们时别让它进LFGListSearchPanel_AutoCompleteAdvance：那个函数读panel.AutoCompleteFrame.Results，
    -- 借用期间那是我们的候选框，没有Results，会报nil。
    self.SearchBox:SetScript('OnTabPressed', function(SearchBox, ...)
        if not Borrowed() then
            return callBlizz(blizzScripts.OnTabPressed, SearchBox, ...)
        end
        if not self.AutoCompleteFrame:IsShown() then
            return
        end
        -- 跟暴雪同向：Tab向下，Shift+Tab向上。
        MoveAutoCompleteSelection(self.AutoCompleteFrame, IsShiftKeyDown() and -1 or 1)
    end)

    self.SearchBox.clearButton:SetScript('OnClick', function(btn, ...)
        if not Borrowed() then
            return callBlizz(blizzClear, btn, ...)
        end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        C_LFGList.ClearSearchTextFields()
        btn:GetParent():ClearFocus()
        -- 下拉框选着具体活动时，退回到它所在的分类：搜索框一清，搜的本来就是整个分类，下拉框得跟着变。
        -- 不退的话，再从菜单选同一个活动时下拉框的值没变，不发OnSelectChanged，搜索框锁不回去，也不搜。
        -- 换成分类会走OnSelectChanged的分类那一支（记上次选择、清搜索框、DoSearch），这里就不再搜第二次。
        -- 菜单里找不到这个分类时选中项不变，照旧只搜一次。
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

    -- 暴雪的候选框锚在搜索框上（LFGList.xml里relativeKey="$parent.SearchBox"），还开着的话会跟着搬过来，
    -- 点它走的是暴雪自己的搜索。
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
    -- 候选框是面板的子框，面板一藏就看不见，但显示标记还在，下次打开面板会带着上次的候选冒出来。
    -- 失焦那条路不一定赶在还回去之前跑（还回去以后失焦走暴雪脚本），所以这里直接收。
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
    -- 两个锚点照LFGList.xml放回：左上挂CategoryName，右边挂筛选按钮左侧-42（空出的32+10是刷新按钮的位置）。
    -- 暴雪那边的宽度靠这两个锚点撑，LFGListSearchPanel_OnShow里的SetWidth在左右都有锚点时不起作用；
    -- 只补左上再SetWidth的话，刷新按钮（锚在搜索框右边）会压到筛选按钮上或伸出面板。
    self.SearchBox:SetPoint('TOPLEFT', LFGListFrame.SearchPanel.CategoryName, 'BOTTOMLEFT', 4, -7)
    self.SearchBox:SetPoint('RIGHT', LFGListFrame.SearchPanel.FilterButton, 'LEFT', -42, 0)
end
