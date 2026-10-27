
local GUI = LibStub('NetEaseGUI-2.0')
local View = GUI:NewEmbed('Refresh', 1)
if not View then
    return
end

local function Refresh(self)
    self:SetScript('OnUpdate', nil)
    self:Update()

    if type(self.Fire) == 'function' then
    	self:Fire('OnRefresh')
    end
    if type(self._Select_OnRefresh) == 'function' then
        self:_Select_OnRefresh()
    end
end

function View:Refresh()
    if self.notRefreshOnShow and not self:IsVisible() then
        return
    end

    -- Refresh()的意思是马上刷一次：先把变化令牌作废，免得Update()因为令牌没变直接返回。
    -- 调用方调Refresh多半是因为发生了Update()看不见的事（切换选中、换皮肤、数据被就地改了）。
    self.lastChangeToken = nil

    if type(self.Update) == 'function' then
        self:SetScript('OnUpdate', Refresh)
    end
end

function View:EnableRefreshOnShow(flag)
    self.notRefreshOnShow = not flag or nil
    self:SetScript('OnUpdate', nil)
end
