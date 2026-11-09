BuildEnv(...)

ApplicantFilterPanel = {}

local PANEL_MIN_WIDTH = 300
local ROW_HEIGHT = 20
local CLASS_GAP = 10
local SPEC_GAP = 8
local ROLE_COLUMN_WIDTH = 90
local ROLES = { 'TANK', 'HEALER', 'DAMAGER' }
local ROLE_TEXT = { TANK = L['坦克'], HEALER = L['治疗'], DAMAGER = L['输出'] }

local function CreateRadio(parent, text)
    local radio = CreateFrame('CheckButton', nil, parent)
    radio:SetSize(16, 16)
    radio:SetNormalTexture([[Interface\Buttons\UI-RadioButton]])
    radio:GetNormalTexture():SetTexCoord(0, 0.25, 0, 1)
    radio:SetCheckedTexture([[Interface\Buttons\UI-RadioButton]])
    radio:GetCheckedTexture():SetTexCoord(0.25, 0.5, 0, 1)
    radio:SetHighlightTexture([[Interface\Buttons\UI-RadioButton]], 'ADD')
    radio:GetHighlightTexture():SetTexCoord(0.5, 0.75, 0, 1)
    if false then
        radio:GetNormalTexture():SetVertexColor(0.45, 0.45, 0.5, 1)
        radio:GetCheckedTexture():SetVertexColor(1, 0.82, 0, 1)
        radio:GetHighlightTexture():SetVertexColor(1, 1, 1, 0.08)
    end

    local label = radio:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    label:SetPoint('LEFT', radio, 'RIGHT', 3, 0)
    label:SetText(text or '')
    radio:SetHitRectInsets(0, -(label:GetStringWidth() + 3), 0, 0)
    radio.label = label
    return radio
end
ApplicantFilterPanel.CreateRadio = CreateRadio

local function RadioWidth(radio)
    return 19 + math.ceil(radio.label:GetStringWidth())
end

local function PlaceSeparator(line, y)
    line:ClearAllPoints()
    line:SetPoint('TOPLEFT', 8, y)
    line:SetPoint('TOPRIGHT', -8, y)
end
ApplicantFilterPanel.PlaceSeparator = PlaceSeparator

local function CreateSeparator(parent, y)
    local line = parent:CreateTexture(nil, 'ARTWORK')
    line:SetColorTexture(1, 1, 1, 0.15)
    line:SetHeight(1)
    PlaceSeparator(line, y)
    return line
end
ApplicantFilterPanel.CreateSeparator = CreateSeparator

local function CreateScoreBox(parent)
    local box = CreateFrame('EditBox', nil, parent, 'InputBoxTemplate')
    box:SetSize(50, 20)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(5)
    box:SetJustifyH('CENTER')
    box:SetScript('OnEnterPressed', box.ClearFocus)
    box:SetScript('OnEscapePressed', function(self)
        self.cancelled = true
        self:ClearFocus()
    end)
    return box
end

local function ListingShowsTimedLevel()
    local entry = C_LFGList.GetActiveEntryInfo()
    if type(entry) ~= 'table' or issecrettable(entry) or type(entry.activityIDs) ~= 'table' then
        return true
    end
    local activityID = entry.activityIDs[1]
    if issecretvalue(activityID) or type(activityID) ~= 'number' then
        return true
    end
    local info = C_LFGList.GetActivityInfoTable(activityID)
    if type(info) ~= 'table' or issecrettable(info) or issecretvalue(info.categoryID) then
        return true
    end
    return info.categoryID == 2
end
ApplicantFilterPanel.ListingShowsTimedLevel = ListingShowsTimedLevel

local TIMED_LEVEL_BOX_WIDTH = 30

function ApplicantFilterPanel:Create()
    local t = ApplicantFilter.GetSpecTable()
    local config = ApplicantFilter.GetConfig()

    if next(t.specInfo) then
        for specID in pairs(config.specs) do
            if not t.specInfo[specID] then
                config.specs[specID] = nil
            end
        end
    end

    local panel = CreateFrame('Frame', nil, ManagerPanel, 'SimplePanelTemplate')
    panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, -5)
    panel:SetFrameLevel(ManagerPanel:GetFrameLevel() + 20)
    panel:EnableMouse(true)
    panel:Hide()

    local closeButton = CreateFrame('Button', nil, panel, 'UIPanelCloseButton')
    closeButton:SetPoint('TOPRIGHT', 0, -1)

    local title = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    title:SetPoint('TOPLEFT', 5, -10)
    title:SetText(L['申请人过滤'])

    local inset = panel.Inset
    local y = -8

    local needRadio = CreateRadio(inset, L['需要'])
    needRadio:SetPoint('TOPLEFT', 10, y)
    needRadio:SetScript('OnClick', function()
        self:Update(function(c) c.mode = 'need' end)
    end)
    local avoidRadio = CreateRadio(inset, L['不要'])
    avoidRadio:SetPoint('TOPLEFT', 10 + RadioWidth(needRadio) + SPEC_GAP, y)
    avoidRadio:SetScript('OnClick', function()
        self:Update(function(c) c.mode = 'avoid' end)
    end)
    y = y - 26
    CreateSeparator(inset, y)
    y = y - 8

    local roleRadios = {}
    for i, role in ipairs(ROLES) do
        local radio = CreateRadio(inset, ROLE_TEXT[role])
        radio:SetPoint('TOPLEFT', 10 + (i - 1) * ROLE_COLUMN_WIDTH, y)
        radio:SetScript('OnClick', function()
            self:Update(function(c) ApplicantFilter.ToggleSpecs(c.specs, t.roleSpecs[role]) end)
        end)
        roleRadios[role] = radio
    end
    y = y - 24
    CreateSeparator(inset, y)
    y = y - 8

    local classRadios, specRadios = {}, {}
    local classWidth, contentWidth = 0, 0
    local classRows = {}
    for _, class in ipairs(t.classes) do
        local color = RAID_CLASS_COLORS[class.classFile]
        local name = color and format('|c%s%s|r', color.colorStr, class.name) or class.name
        local radio = CreateRadio(inset, name)
        radio:SetScript('OnClick', function()
            self:Update(function(c) ApplicantFilter.ToggleSpecs(c.specs, class.specs) end)
        end)
        classRadios[class] = radio
        classWidth = math.max(classWidth, RadioWidth(radio))
        local row = { radio = radio, specs = {}, widths = {} }
        for i, specID in ipairs(class.specs) do
            local specRadio = CreateRadio(inset, t.specInfo[specID].name)
            specRadio:SetScript('OnClick', function()
                self:Update(function(c) c.specs[specID] = not c.specs[specID] or nil end)
            end)
            specRadios[specID] = specRadio
            row.specs[i] = specRadio
            row.widths[i] = RadioWidth(specRadio)
        end
        classRows[#classRows + 1] = row
    end
    for _, row in ipairs(classRows) do
        row.radio:SetPoint('TOPLEFT', 10, y)
        local x = 10 + classWidth + CLASS_GAP
        for i, specRadio in ipairs(row.specs) do
            specRadio:SetPoint('TOPLEFT', x, y)
            x = x + row.widths[i] + SPEC_GAP
        end
        contentWidth = math.max(contentWidth, x - SPEC_GAP)
        y = y - ROW_HEIGHT
    end
    y = y - 4
    CreateSeparator(inset, y)
    y = y - 8

    local function CreateRangeRow(text, prefix)
        local radio = CreateRadio(inset, text)
        radio:SetPoint('TOPLEFT', 10, y)
        radio:SetScript('OnClick', function()
            self:Update(function(c) c[prefix .. 'On'] = not c[prefix .. 'On'] end)
        end)
        local minBox = CreateScoreBox(inset)
        minBox:SetPoint('LEFT', radio, 'LEFT', 115, 0)
        local dash = inset:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
        dash:SetPoint('LEFT', minBox, 'RIGHT', 6, 0)
        dash:SetText('-')
        local maxBox = CreateScoreBox(inset)
        maxBox:SetPoint('LEFT', dash, 'RIGHT', 10, 0)
        local function Commit(box)
            local cancelled = box.cancelled
            box.cancelled = nil
            local low, high = tonumber(minBox:GetText()), tonumber(maxBox:GetText())
            if cancelled or not low or not high then
                self:RefreshChecks()
                return
            end
            if low > high then
                low, high = high, low
            end
            local config = ApplicantFilter.GetConfig()
            if config[prefix .. 'Min'] == low and config[prefix .. 'Max'] == high then
                self:RefreshChecks()
                return
            end
            self:Update(function(c) c[prefix .. 'Min'], c[prefix .. 'Max'] = low, high end)
        end
        minBox:SetScript('OnEditFocusLost', Commit)
        maxBox:SetScript('OnEditFocusLost', Commit)
        y = y - 24
        return radio, minBox, maxBox, dash
    end

    local itemLevelRadio, itemLevelMinBox, itemLevelMaxBox = CreateRangeRow(L['装等过滤'], 'itemLevel')
    local scoreRadio, minBox, maxBox, dash = CreateRangeRow(L['分数过滤'], 'score')

    local timedRow = CreateFrame('Frame', nil, inset)
    timedRow:SetSize(1, 20)
    timedRow:SetPoint('TOPLEFT', 10, y + 2)
    local timedRadio = CreateRadio(timedRow, L['本副本最高限时层数需≥'])
    timedRadio:SetPoint('LEFT', 0, 0)
    timedRadio:SetScript('OnClick', function()
        if ApplicantFilter.TimedLevelMin(ApplicantFilter.GetConfig()) then
            self:Update(function(c) c.timedLevelMin = 0 end)
        else
            local value = self.lastTimedLevel or ApplicantFilter.TIMED_LEVEL_FLOOR
            self:Update(function(c) c.timedLevelMin = value end)
        end
    end)
    local timedBox = CreateScoreBox(timedRow)
    timedBox:SetWidth(TIMED_LEVEL_BOX_WIDTH)
    timedBox:SetMaxLetters(2)
    timedBox:SetPoint('LEFT', timedRadio.label, 'RIGHT', 8, 0)
    local function ShowTimedTip(owner)
        GameTooltip:SetOwner(owner, 'ANCHOR_RIGHT')
        GameTooltip:SetText(L['副本最高限时层数过滤'])
        GameTooltip:AddLine(L['只显示当前选择副本最高限时层数大于等于该层数的申请人。最低为2。'],
            1, 1, 1, true)
        GameTooltip:Show()
    end
    timedRadio:SetScript('OnEnter', ShowTimedTip)
    timedRadio:SetScript('OnLeave', GameTooltip_Hide)
    timedBox:SetScript('OnEnter', ShowTimedTip)
    timedBox:SetScript('OnLeave', GameTooltip_Hide)
    timedBox:SetScript('OnEditFocusLost', function(box)
        local cancelled = box.cancelled
        box.cancelled = nil
        local text = box:GetText()
        local value = text == '' and 0 or tonumber(text)
        if value then
            value = ApplicantFilter.TimedLevelMin({ timedLevelMin = value }) or 0
        end
        if cancelled or not value or (ApplicantFilter.TimedLevelMin(ApplicantFilter.GetConfig()) or 0) == value then
            self:RefreshChecks()
            return
        end
        self:Update(function(c) c.timedLevelMin = value end)
    end)
    local timedRowY = y
    y = y - 24

    local autoRadio = CreateRadio(inset, L['自动拒绝被过滤的申请人（好友与公会除外）'])
    autoRadio:SetPoint('TOPLEFT', 10, y)
    local autoY = y
    autoRadio:SetScript('OnClick', function()
        if ApplicantFilter.GetConfig().autoDecline then
            self:Update(function(c) c.autoDecline = false end, true)
        else
            self.conditionChanged = nil
            self:Update(function(c) c.autoDecline = true end, true)
        end
    end)
    y = y - 24

    local resetButton = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
    resetButton:SetSize(160, 22)
    resetButton:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
    resetButton:SetText(L['重置'])
    resetButton:SetScript('OnClick', function()
        self:Update(function(c)
            wipe(c.specs)
            c.scoreOn = false
            c.itemLevelOn = false
            c.timedLevelMin = 0
            c.autoDecline = false
        end)
    end)

    local roleWidth = 10 + (#ROLES - 1) * ROLE_COLUMN_WIDTH + RadioWidth(roleRadios.DAMAGER)
    local modeWidth = 10 + RadioWidth(needRadio) + SPEC_GAP + RadioWidth(avoidRadio)
    local scoreWidth = 10 + 115 + 50 + 6 + math.ceil(dash:GetStringWidth()) + 10 + 50
    local autoWidth = 10 + RadioWidth(autoRadio)
    local timedWidth = 10 + RadioWidth(timedRadio) + 8 + TIMED_LEVEL_BOX_WIDTH
    contentWidth = math.max(contentWidth, roleWidth, modeWidth, scoreWidth, autoWidth, timedWidth)
    panel:SetSize(math.max(PANEL_MIN_WIDTH, contentWidth + 10), 26 + (-y) + 6 + 26)
    self.timedRow, self.timedRadio, self.timedBox = timedRow, timedRadio, timedBox
    self.timedRowY, self.autoY, self.panelHeight = timedRowY, autoY, panel:GetHeight()

    self.panel = panel
    self.specTable = t
    self.needRadio, self.avoidRadio = needRadio, avoidRadio
    self.roleRadios, self.classRadios, self.specRadios = roleRadios, classRadios, specRadios
    self.scoreRadio, self.minBox, self.maxBox, self.autoRadio = scoreRadio, minBox, maxBox, autoRadio
    self.itemLevelRadio, self.itemLevelMinBox, self.itemLevelMaxBox = itemLevelRadio, itemLevelMinBox, itemLevelMaxBox

    panel:HookScript('OnShow', function()
        self:RefreshChecks()
    end)
    panel:HookScript('OnHide', function()
        itemLevelMinBox:ClearFocus()
        itemLevelMaxBox:ClearFocus()
        minBox:ClearFocus()
        maxBox:ClearFocus()
        timedBox:ClearFocus()
        local config = ApplicantFilter.GetConfig()
        if not (config.autoDecline and self.conditionChanged) then
            self.conditionChanged = nil
            ApplicantFilter.Changed()
            return
        end
        self.confirming = true
        local count = ApplicantAuto:FindDeclineTargets(false)
        UI:CallMessageDialog(format(L['过滤条件改过了。按新条件继续自动拒绝的话，现在会拒绝 %d 人，确定吗？（取消会关掉自动拒绝）'], count),
            function(accepted)
                self.confirming = nil
                self.conditionChanged = nil
                if not accepted then
                    config.autoDecline = false
                    self:RefreshChecks()
                end
                ApplicantFilter.Changed()
            end)
    end)
end

function ApplicantFilterPanel:Update(change, isAutoSwitch)
    change(ApplicantFilter.GetConfig())
    if not isAutoSwitch then
        self.conditionChanged = true
    end
    self:RefreshChecks()
    ApplicantFilter.Changed()
end

function ApplicantFilterPanel:IsHoldingAutoDecline()
    return self.confirming or (self.panel ~= nil and self.panel:IsVisible()) or false
end

function ApplicantFilterPanel:RefreshChecks()
    local config = ApplicantFilter.GetConfig()
    local specs = config.specs
    local t = self.specTable

    self.needRadio:SetChecked(config.mode == 'need')
    self.avoidRadio:SetChecked(config.mode == 'avoid')
    for role, radio in pairs(self.roleRadios) do
        radio:SetChecked(ApplicantFilter.AllSelected(specs, t.roleSpecs[role]))
    end
    for class, radio in pairs(self.classRadios) do
        radio:SetChecked(ApplicantFilter.AllSelected(specs, class.specs))
    end
    for specID, radio in pairs(self.specRadios) do
        radio:SetChecked(specs[specID] == true)
    end
    self.itemLevelRadio:SetChecked(config.itemLevelOn == true)
    if not self.itemLevelMinBox:HasFocus() then
        self.itemLevelMinBox:SetText(tostring(config.itemLevelMin))
    end
    if not self.itemLevelMaxBox:HasFocus() then
        self.itemLevelMaxBox:SetText(tostring(config.itemLevelMax))
    end
    self.scoreRadio:SetChecked(config.scoreOn == true)
    if not self.minBox:HasFocus() then
        self.minBox:SetText(tostring(config.scoreMin))
    end
    if not self.maxBox:HasFocus() then
        self.maxBox:SetText(tostring(config.scoreMax))
    end
    local timedLevel = ApplicantFilter.TimedLevelMin(config)
    if timedLevel then
        self.lastTimedLevel = timedLevel
    end
    self.timedRadio:SetChecked(timedLevel ~= nil)
    if not self.timedBox:HasFocus() then
        self.timedBox:SetText(tostring(timedLevel or 0))
    end
    self.autoRadio:SetChecked(config.autoDecline == true)
    self:LayoutTimedRow()
end

function ApplicantFilterPanel:LayoutTimedRow()
    local shown = ListingShowsTimedLevel()
    self.timedRow:SetShown(shown)
    self.autoRadio:ClearAllPoints()
    self.autoRadio:SetPoint('TOPLEFT', 10, shown and self.autoY or self.timedRowY)
    self.panel:SetHeight(shown and self.panelHeight or self.panelHeight - 24)
end

function ApplicantFilterPanel:Toggle()
    if self.panel and #self.specTable.classes == 0 then
        self.panel:Hide()
        self.panel = nil
    end
    if not self.panel then
        self:Create()
    end
    self.panel:SetShown(not self.panel:IsShown())
end
