
local GUI = LibStub('NetEaseGUI-2.0')
local View = GUI:NewEmbed('Select', 1)
if not View then
    return
end

local function donothing() return nil end
local _SelectModes = {
    NONE = {
        SetSelected = donothing,
        GetSelected = donothing,
        IsSelected = donothing,
        SelectAll = donothing,
        GetSelectedItem = donothing,
        SetSelectedItem = donothing,
        _Select_Relocate = donothing,
    },
    RADIO = {
        SetSelected = function(self, index)
            if index ~= self.selected or self.selectedItem ~= self:GetItem(index) then
                self.selected = index
                self.selectedItem = self:GetItem(index)
                self:Refresh()
                self:Fire('OnSelectChanged', index, self.selectedItem)
            end
        end,
        GetSelected = function(self)
            return self.selected
        end,
        IsSelected = function(self, index)
            return self.selected == index
        end,
        SelectAll = donothing,
        GetSelectedItem = function(self)
            return self.selected and self:GetItem(self.selected) or nil
        end,
        SetSelectedItem = function(self, item)
            for i = 1, self:GetItemCount() do
                if self:GetItem(i) == item then
                    self:SetSelected(i)
                    return
                end
            end
            self:SetSelected(nil)
        end,
        -- 重排或过滤后选中的还是那支队伍，只是下标变了。在排序完、摆行前就把下标对上，摆行时SetChecked就是对的，
        -- _Select_OnRefresh也就不用再SetSelected补一次；留给它补的话一次刷新要跑两遍，还会有一帧高亮画错行。
        -- 通知照发（跟SetSelected一致），但别调Refresh：这次刷新本来就在跑。
        _Select_Relocate = function(self)
            local item = self.selectedItem
            if not item then
                return
            end
            if self:GetItem(self.selected) == item then
                return
            end
            for i = 1, self:GetItemCount() do
                if self:GetItem(i) == item then
                    self.selected = i
                    self:Fire('OnSelectChanged', i, item)
                    return
                end
            end
            -- 找不到（被过滤掉或已移除）就不动，留给_Select_OnRefresh清空选中。
        end,
        _Select_OnRefresh = function(self)
            if self.selectedItem then
                self:SetSelectedItem(self.selectedItem)
            end
        end
    },
    MULTI = {
        SetSelected = function(self, index)
            self.selected[index] = not self.selected[index] or nil
            self:Refresh()
        end,
        GetSelected = function(self)
            return self.selected
        end,
        IsSelected = function(self, index)
            return self.selected[index]
        end,
        SelectAll = function(self, flag)
            if flag then
                for i = 1 + self:GetExcludeCount(), self:GetItemCount() + self:GetExcludeCount() do
                    self.selected[i] = true
                end
            else
                wipe(self.selected)
            end
            self:Refresh()
        end,
        GetSelectedItem = donothing,
        SetSelectedItem = donothing,
        _Select_Relocate = donothing,
    }
}

function View:SetSelectMode(mode)
    mode = mode:upper()

    if not (mode == 'NONE' or mode == 'MULTI' or mode == 'RADIO') then
        error(([[Cannot set select mode to '%s']]):format(mode), 2)
    end
    self.selectMode = mode

    for k, v in pairs(_SelectModes[mode]) do
        self[k] = v
    end

    if mode == 'MULTI' then
        self.selected = {}
    else
        self.selected = nil
    end
end

function View:GetSelectMode()
    return self.selectMode or 'NONE'
end
