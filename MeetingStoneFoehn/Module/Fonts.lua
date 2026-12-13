BuildEnv(...)

-- 设置页“界面”的“使用其他字体”：集合石自己的界面换成玩家选的字体。换字体的活儿在Libs/FoehnFont-1.0，这里只管：
-- 读写存档（账号根上的CUSTOM_FONT_ENABLED、CUSTOM_FONT_PATH）、登记集合石的几棵树、给设置页的下拉出列表、选了以后怎么存。
-- 登记的树：主窗（各页签切过去、主窗打开时补一遍）、悬浮窗、说明模板小窗，界面库自己挂在UIParent下的菜单、提示框、弹窗，
-- 副本模块的小窗经扩展接口登记进来。暴雪的框、别的插件不碰，全局的GameFontXXX不改。
-- 没开时：不扫字体、不建Font对象（库那边保证），下拉没点开之前也不扫。

Fonts = Addon:NewModule('Fonts', 'AceEvent-3.0')

local OWNER_NAME = 'MeetingStone'
-- 下拉里两项特殊值：跟随游戏（等于不换）、自定义字体（弹输入框）。字体项的值是库给的路径键（小写），不会撞上这两个。
Fonts.FOLLOW = ''
Fonts.CUSTOM = '*custom'

-- 自定义路径输入框最多能填的字数。
local PATH_MAX_LETTERS = 200

local owner
-- 库还没起来之前就要登记的树（说明模板窗不会这么早，扩展插件有可能）。
local pendingRoots = {}
-- 同一个路径这次登录只在聊天框提示一次。
local warned = {}

local function Lib()
    return _G.FoehnFont
end

local function GetConfig()
    return Profile:GetExtra('CUSTOM_FONT_ENABLED') == true, Profile:GetExtra('CUSTOM_FONT_PATH')
end

-- 库给的原因代码翻成给玩家看的话。
local REASONS = {
    empty = L['没填路径'],
    extension = L['只支持ttf或otf字体文件'],
    unreadable = L['游戏读不到这个字体文件，检查路径和文件有没有放好'],
}

function Fonts:Reason(why)
    return REASONS[why] or REASONS.unreadable
end

local function OnFailed(_, path, why)
    path = tostring(path)
    if warned[path] then
        return
    end
    warned[path] = true
    print('|cffff2020[' .. L['集合石'] .. ']|r ' .. format(L['字体用不了，先用游戏字体：%s（%s）'], path, Fonts:Reason(why)))
end

-- 列表变了（字体包后注册、手填了新路径）：设置页开着就重画，下拉里马上有。
local function OnListChanged()
    if SettingPanel and SettingPanel:IsVisible() and SettingPanel.RefreshNative then
        SettingPanel:RefreshNative()
    end
end

-- 主窗显示、切页签时补一遍当前页：有的页面内容是第一次显示才建的。没开字体时库那边直接返回。
local function ApplySelectedPage(panel)
    local page = panel.selectedPage
    if owner and page and page.panel then
        owner:Apply(page.panel)
    end
end

function Fonts:Setup()
    local lib = Lib()
    if not lib or owner then
        return
    end
    owner = lib:NewOwner(OWNER_NAME, { getConfig = GetConfig, onChanged = OnListChanged, onFailed = OnFailed })
    -- 浏览页、创建页借了暴雪预创建队伍的几个控件摆进来，用完还回去；这些保持游戏字体，免得还回暴雪界面后还是自定义字体。
    local lfg = _G.LFGListFrame
    if lfg and owner.Exclude then
        local creation, search = lfg.EntryCreation, lfg.SearchPanel
        if creation then
            owner:Exclude(creation.Name)
            owner:Exclude(creation.Description)
            owner:Exclude(creation.VoiceChat)
        end
        if search then
            owner:Exclude(search.SearchBox)
        end
    end
    owner:AddRoot(MainPanel)
    MainPanel:HookScript('OnShow', ApplySelectedPage)
    hooksecurefunc(MainPanel, 'SelectTab', ApplySelectedPage)
    if DataBroker and DataBroker.BrokerPanel then
        owner:AddRoot(DataBroker.BrokerPanel)
    end
    -- 设置页的控件是切分类、搜索时才建的，每次摆完补一遍。
    hooksecurefunc(SettingPanel, 'EndNativeLayout', function(panel)
        owner:Apply(panel.nativeContent)
    end)
    UI:SetFontApplier(function(frame, standalone)
        if standalone then
            owner:AddRoot(frame)
        else
            owner:Apply(frame)
        end
    end)
    for i = 1, #pendingRoots do
        owner:AddRoot(pendingRoots[i][1], pendingRoots[i][2])
    end
    wipe(pendingRoots)
    self:RegisterMessage('MEETINGSTONE_EXTRA_CHANGED')
    self:Update()
end

function Fonts:MEETINGSTONE_EXTRA_CHANGED(_, key)
    if key == 'CUSTOM_FONT_ENABLED' or key == 'CUSTOM_FONT_PATH' then
        self:Update()
    end
end

-- 按存档重新算，变了就发MEETINGSTONE_FONT_CHANGED（在用没在用、路径），扩展插件收它。
function Fonts:Update()
    if not owner then
        return
    end
    local wasActive, wasPath = owner:IsActive(), owner:GetPath()
    local active, path = owner:Update()
    if active ~= wasActive or path ~= wasPath then
        self:SendMessage('MEETINGSTONE_FONT_CHANGED', active, path)
    end
end

-- 现在真在用的字体：开着且字体能用才返回true和路径；没开、跟随游戏、退回了都是false。
function Fonts:GetCurrent()
    if owner and owner:IsActive() then
        return true, owner:GetPath()
    end
    return false, nil
end

-- 集合石或扩展插件自己挂在UIParent下的窗：登记成一棵树。onShow=true时每次显示补一遍（内容显示时才建的窗）。
function Fonts:AddRoot(frame, onShow)
    if owner then
        return owner:AddRoot(frame, onShow)
    end
    pendingRoots[#pendingRoots + 1] = { frame, onShow }
    return true
end

-- 已登记的树里后建的控件：开着就换，没开什么都不做。
function Fonts:Apply(frame)
    if owner then
        owner:Apply(frame)
    end
end

-- 设置页下拉

-- 下拉点开时才建字体列表（库会扫GetFonts、LSM、校验内置字体）。建过就不再建，返回true让设置页重画一次。
function Fonts:LoadList()
    local lib = Lib()
    if not lib or lib:CachedList() then
        return false
    end
    lib:List()
    return true
end

-- 存着的路径和它的比较键；没存（跟随游戏）键是nil。
local function SavedKey()
    local lib = Lib()
    local path = Profile:GetExtra('CUSTOM_FONT_PATH')
    if not lib then
        return nil, path
    end
    local _, key = lib.Normalize(path)
    return key, path
end

-- 下拉的值和顺序：跟随游戏、列表里的字体（按名字）、存着但列表里没有的那个、自定义字体…。列表没建时只有头尾和存着的那个。
function Fonts:MenuValues()
    local lib = Lib()
    local values, order = { [self.FOLLOW] = L['跟随游戏'] }, { self.FOLLOW }
    local savedKey, savedPath = SavedKey()
    local list = lib and lib:CachedList()
    if list then
        for _, entry in ipairs(list) do
            values[entry.id] = entry.name
            order[#order + 1] = entry.id
        end
    end
    if savedKey and not values[savedKey] then
        local name = lib.FileLabel(savedPath)
        if lib:Checked(savedPath) == false then
            name = name .. L['（不可用）']
        end
        values[savedKey] = name
        order[#order + 1] = savedKey
    end
    values[self.CUSTOM] = L['自定义字体…']
    order[#order + 1] = self.CUSTOM
    return values, order
end

function Fonts:SelectedValue()
    return SavedKey() or self.FOLLOW
end

local function SavePath(path)
    Profile:SetExtra('CUSTOM_FONT_PATH', path)
end

local function Refuse(why)
    UI:CallWarningDialog(format(L['字体没换：%s'], Fonts:Reason(why)))
end

local function AskCustomPath()
    local _, current = SavedKey()
    UI:CallInputDialog(L['自定义字体\n填字体文件路径，比如Fonts\\xxx.ttf，或者插件目录里的Interface\\AddOns\\插件名\\xxx.ttf。'],
        function(accepted, text)
            if not accepted then
                return
            end
            local lib = Lib()
            local ok, raw, why = lib:AddCustom(text)
            if not ok then
                Refuse(why)
                return
            end
            SavePath(raw)
            if SettingPanel.RefreshNative then
                SettingPanel:RefreshNative()
            end
        end, 'MEETINGSTONE_CUSTOM_FONT', current, PATH_MAX_LETTERS)
end

-- 下拉选了一项。字体项先校验，读不到就提示、不存；自定义字体弹输入框，取消什么都不改。
function Fonts:Choose(value)
    local lib = Lib()
    if not lib then
        return
    end
    if value == self.CUSTOM then
        AskCustomPath()
        return
    end
    if value == self.FOLLOW then
        SavePath('')
        return
    end
    local entry = lib:Find(value)
    local savedKey, savedPath = SavedKey()
    local path = entry and entry.path or (value == savedKey and savedPath)
    if not path then
        return
    end
    local ok, _, why = lib:Validate(path)
    if not ok then
        Refuse(why)
        return
    end
    SavePath(path)
end

Addon:OnReady(function()
    Fonts:Setup()
end)
