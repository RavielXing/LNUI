-- 列表的行基类。一行是一个CheckButton：勾选态画"选中"，高亮画"指着"。
-- 引擎对行只用这几样：New(parent, highlightWithoutChecked)、SetOwner/GetOwner、SetID、SetHeight、SetChecked、
-- Show/Hide、FireFormat、SetSelectable、Group。业务行类都继承这个。
-- 行上的鼠标事件一律转给列表：列表:Fire(事件名, 行, 这一行的数据, ...)，数据按GetID()现取。
local UI = LibStub('FoehnUI-1.0')
local Row = UI:NewClass('ListRow', 'CheckButton')
-- 这几个脚本挂的是同名方法，子类覆盖了就用子类的。
local ROW_SCRIPTS = { 'OnClick', 'OnEnter', 'OnLeave', 'OnDoubleClick', 'OnMouseDown' }
-- highlightWithoutChecked：单选列表点完不留悬停高亮（选中色已经够显眼），浏览页、黑白名单用。
function Row:Constructor(parent, highlightWithoutChecked)
    self.highlightWithoutChecked = highlightWithoutChecked
    self:SetFrameLevel(parent:GetFrameLevel() + 1)
    self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
    -- 禁用的行指上去也要出提示框。
    self:SetMotionScriptsWhileDisabled(true)

    for _, script in ipairs(ROW_SCRIPTS) do
        self:SetScript(script, self[script])
    end
end

function Row:SetOwner(list)
    self.ownerList = list
end

function Row:GetOwner()
    return self.ownerList
end

-- 刚造出来、还没认主人的行不发。
function Row:FireHandler(event, ...)
    local list = self.ownerList

    if not list then
        return
    end

    list:Fire(event, self, list:GetItem(self:GetID()), ...)
end

local function HideHoverHighlight(row)
    row:UnlockHighlight()
    local texture = row:GetHighlightTexture()

    if texture then
        texture:Hide()
    end
end

-- 进到这里时客户端已经把勾选态翻过了，先翻回去：勾选态只按“选没选中”画，单选列表下一帧按选中重画。
-- 左键不带修饰键才选中（Ctrl/Shift点留给业务，比如浏览页的屏蔽快捷键）。
function Row:OnClick(button)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)

    if not self.ownerList then
        return
    end

    self:SetChecked(not self:GetChecked())

    if button == 'RightButton' then
        self:FireHandler('OnItemMenu')

        return
    elseif button ~= 'LeftButton' then
        return
    end

    local selectable = not self.noSelectable

    if selectable and not IsModifierKeyDown() then
        self.ownerList:SetSelected(self:GetID())
    end

    self:FireHandler('OnItemClick')

    if selectable and self.highlightWithoutChecked then
        HideHoverHighlight(self)
    end
end

-- 按下、双击只认左键。按下那一刻就发：OnClick要等抬起，按住期间列表刷新过的话，抬起时这一行可能已经换成别的条目了，
-- 浏览页的双击报名靠它认"按下时看到的是哪条"。
local LEFT_BUTTON_EVENTS = { OnMouseDown = 'OnItemMouseDown', OnDoubleClick = 'OnItemDoubleClick' }

for script, event in pairs(LEFT_BUTTON_EVENTS) do
    Row[script] = function(self, button)

        if button == 'LeftButton' then
            self:FireHandler(event)
        end
    end
end

-- isEntered给延迟弹的提示框用（Tooltips.lua）：等到时鼠标已经离开这一行就不弹。
function Row:OnEnter()
    self.isEntered = true

    if self.highlightWithoutChecked and self:GetChecked() then
        self:UnlockHighlight()
    else
        local texture = self:GetHighlightTexture()

        if texture then
            texture:Show()
        end
    end

    -- 平滑滑行途中先不建提示框，停下由引擎补一次（U-1 c）。
    if self.ownerList and self.ownerList.drawTop then
        return
    end

    self:FireHandler('OnItemEnter')
end

function Row:OnLeave()
    self.isEntered = nil
    self:FireHandler('OnItemLeave')
end

-- 不可选的行（已申请、已下架的队伍，冻结行）点了只发事件、不改选中。
function Row:SetSelectable(selectable)

    if selectable then
        self.noSelectable = nil
    else
        self.noSelectable = true
    end
end

-- 分组通知，参数见引擎的ApplyGroups，原样转给列表的OnItemGrouped。
function Row:Group(...)
    self:FireHandler('OnItemGrouped', ...)
end

-- 引擎每次摆完行调：让业务按数据把格子画一遍。鼠标正停在这一行上时，数据换了提示框也要跟着换。
function Row:FireFormat()
    self:FireHandler('OnItemFormatted')

    if self.isEntered and not (self.ownerList and self.ownerList.drawTop) then
        self:FireHandler('OnItemEnter')
    end
end
