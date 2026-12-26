-- 外观资源清单：FoehnUI用到的暴雪模板、图集、文件，每件写清用在哪、从哪来、缺了怎么办。
-- 第一次有人问（主窗建窗时，也就是登录/重载那一下）对着清单查一遍，结果只放内存；之后再问只查表。
-- 缺了的件由用它的控件按“兜底”换成纯色或藏起来；聊天框那一行由业务在登录后报（UI:GetMissingArt，可只报一组）。
-- 用同一张表对代码：代码里引用的都要在表里，表里的都要有人用。暴雪改名时先看这里。
-- 列：
--   use      用途，报缺时显示的就是它
--   kind     template（XML模板）/ atlas（图集）/ file（贴图文件）
--   name     暴雪的名字或路径
--   atlas    纹理模板背后的图集，模板和图集都要查
--   via      不是我们直接写的，是这个暴雪模板带进来的
--   where    我们哪个文件用（相对FoehnUI-1.0/）
--   origin   12.1.5里的出处（文件:行），贴图文件没有
--   fallback缺了怎么办：
--     panelNative主窗缺件，整窗换纯色（Panel.lua建窗时问）
--     boxNative   候选框缺件铺纯色（AutoComplete.lua）；弹出菜单缺件换暴雪Backdrop文件底（Menu/DropMenu.lua）
--     tabNative   底部页签缺件，换纯色（Panel/TabButtonNative.lua）
--     dialogNative对话框缺件，回StaticPopup（Dialog.lua）
--     menuNative   整行高亮缺件，UI:NewRowArt（本文件末尾）返回nil，用它的地方各自退回原来的高亮
--     select      候选框的选中条换纯色（AutoComplete.lua）
--     blank       不用管：贴图文件或图集缺了，引擎那一块什么都不画，不会花
--     none        暴雪自己的界面也离不开的核心模板，缺了没法单独兜底，只报
local UI = LibStub('FoehnUI-1.0')

local SHARED = 'Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml:'
local NATIVE = 'PortraitFrameTemplate'
local NINESLICE = 'NineSlicePanelTemplate'
local INSET = 'InsetFrameTemplate'
local CLOSE = 'UIPanelCloseButton'
local CLOSE_DEFAULT = 'UIPanelCloseButtonDefaultAnchors'

local ART = {
    -- 主窗（Panel/Panel.xml）：PortraitFrameTemplate，金属角、九宫格边、头像位、暴雪默认关闭钮；内嵌底是InsetFrameTemplate。
    -- 这套缺一件就整窗换纯色（Panel.lua建窗时问）。
    { use = '主窗边框', kind = 'template', name = NATIVE, where = 'Panel/Panel.xml', origin = SHARED .. '631', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'template', name = NINESLICE, via = NATIVE, origin = SHARED .. '381', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-PortraitMetal-CornerTopLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:20', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-Metal-CornerTopRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:21', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-Metal-CornerBottomLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:22', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-Metal-CornerBottomRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:23', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-Metal-EdgeTop', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:24', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-Metal-EdgeBottom', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:25', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = '!UI-Frame-Metal-EdgeLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:26', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = '!UI-Frame-Metal-EdgeRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:27', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'file', name = [[Interface\FrameGeneral\UI-Background-Rock]], via = NATIVE, fallback = 'panelNative' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-TopTileStreaks', via = NATIVE, origin = SHARED .. '76', fallback = 'panelNative' },
    { use = '主窗边框', kind = 'file', name = [[Interface\CharacterFrame\TempPortraitAlphaMask]], via = NATIVE, fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'template', name = CLOSE_DEFAULT, via = NATIVE, origin = SHARED .. '153', fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'template', name = CLOSE, via = CLOSE_DEFAULT, origin = SHARED .. '148', fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Exit', via = CLOSE, origin = SHARED .. '137', fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-exit-pressed', via = CLOSE, origin = SHARED .. '138', fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Highlight', via = CLOSE, origin = SHARED .. '139', fallback = 'panelNative' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Exit-Disabled', via = CLOSE, origin = SHARED .. '136', fallback = 'panelNative' },
    -- 内嵌底缺了也同样整窗换纯色。
    { use = '主窗内嵌底', kind = 'template', name = INSET, where = 'Panel/Panel.xml', origin = SHARED .. '389', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'file', name = [[Interface\FrameGeneral\UI-Background-Marble]], via = INSET, fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerTopLeft', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:83', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerTopRight', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:84', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerBotLeftCorner', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:85', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerBotRight', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:86', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = '_UI-Frame-InnerTopTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:87', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = '_UI-Frame-InnerBotTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:88', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = '!UI-Frame-InnerLeftTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:89', fallback = 'panelNative' },
    { use = '主窗内嵌底', kind = 'atlas', name = '!UI-Frame-InnerRightTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:90', fallback = 'panelNative' },

    -- 搜索候选框（Widget/AutoComplete.lua）：跟下拉菜单同一套深色九宫格，缺件铺纯色
    { use = '候选框边框', kind = 'template', name = 'TooltipBackdropTemplate', where = 'Widget/AutoComplete.lua', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'template', name = NINESLICE, via = 'TooltipBackdropTemplate', origin = SHARED .. '381', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = 'Tooltip-NineSlice-CornerTopLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:273', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = 'Tooltip-NineSlice-CornerTopRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:272', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = 'Tooltip-NineSlice-CornerBottomLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:274', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = 'Tooltip-NineSlice-CornerBottomRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:275', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = '_Tooltip-NineSlice-EdgeTop', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:276', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = '_Tooltip-NineSlice-EdgeBottom', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:277', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = '!Tooltip-NineSlice-EdgeLeft', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:278', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = '!Tooltip-NineSlice-EdgeRight', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:279', fallback = 'boxNative' },
    { use = '候选框边框', kind = 'atlas', name = 'Tooltip-Azerite-NineSlice-Center', via = NINESLICE, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:280', fallback = 'boxNative' },
    { use = '候选框选中条', kind = 'atlas', name = 'search-select', where = 'Widget/AutoComplete.lua', origin = 'Blizzard_GroupFinder/Mainline/LFGList.xml:133', fallback = 'select' },
    -- 选中条先要有个贴图才建得出纹理对象，随后换成图集；图集缺了这张也会被纯色盖掉
    { use = '候选框选中条', kind = 'file', name = [[Interface\Common\Search]], where = 'Widget/AutoComplete.lua', fallback = 'select' },
    { use = '候选框行', kind = 'atlas', name = 'search-highlight', where = 'Widget/AutoComplete.lua', origin = 'Blizzard_GroupFinder/Mainline/LFGList.xml:138', fallback = 'blank' },
    { use = '候选框行', kind = 'atlas', name = '_search-rowbg', where = 'Widget/AutoComplete.lua', origin = 'Blizzard_GroupFinder/Mainline/LFGList.xml:136', fallback = 'blank' },

    -- 底部页签（Panel/TabButtonNative.lua）：暴雪整颗页签模板，缺件换纯色
    { use = '底部页签', kind = 'template', name = 'PanelTabButtonTemplate', where = 'Panel/Panel.xml', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = 'uiframe-activetab-left', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = 'uiframe-activetab-right', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = '_uiframe-activetab-center', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = 'uiframe-tab-left', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = 'uiframe-tab-right', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'atlas', name = '_uiframe-tab-center', via = 'PanelTabButtonTemplate', fallback = 'tabNative' },
    { use = '底部页签', kind = 'file', name = [[Interface\Buttons\WHITE8X8]], where = 'Panel/TabButtonNative.lua', fallback = 'tabNative' },

    -- 新版对话框（DialogBox.xml、DialogBox.lua）：直接用暴雪安全对话框边框，缺件回StaticPopup
    { use = '对话框边框', kind = 'template', name = 'SecureDialogBorderDarkTemplate', where = 'DialogBox.xml', fallback = 'dialogNative' },
    { use = '小窗边框', kind = 'template', name = 'SecureDialogBorderDarkTemplate', where = 'Panel/Window.lua', fallback = 'none' },
    { use = '小窗关闭钮', kind = 'template', name = 'UIPanelCloseButtonNoScripts', where = 'Panel/Window.lua', fallback = 'none' },
    { use = '对话框边框', kind = 'atlas', name = 'UI-Frame-DiamondMetal-CornerTopLeft', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:139', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = 'UI-Frame-DiamondMetal-CornerTopRight', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:144', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = 'UI-Frame-DiamondMetal-CornerBottomLeft', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:149', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = 'UI-Frame-DiamondMetal-CornerBottomRight', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:154', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = '_UI-Frame-DiamondMetal-EdgeTop', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:159', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = '_UI-Frame-DiamondMetal-EdgeBottom', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:165', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = '!UI-Frame-DiamondMetal-EdgeLeft', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:171', fallback = 'dialogNative' },
    { use = '对话框边框', kind = 'atlas', name = '!UI-Frame-DiamondMetal-EdgeRight', via = 'SecureDialogBorderDarkTemplate', origin = 'Blizzard_SharedXML/SecureUIPanelTemplates.xml:177', fallback = 'dialogNative' },
    { use = '对话框警告图标', kind = 'file', name = [[Interface\DialogFrame\UI-Dialog-Icon-AlertNew]], where = 'DialogBox.lua', fallback = 'blank' },
    { use = '对话框按钮', kind = 'template', name = 'UIPanelButtonTemplate', where = 'DialogBox.lua', fallback = 'none' },
    { use = '对话框输入框', kind = 'template', name = 'InputScrollFrameTemplate', where = 'DialogBox.lua', fallback = 'dialogNative' },

    -- 列表（List/）
    { use = '表头', kind = 'file', name = [[Interface\FriendsFrame\WhoFrame-ColumnTabs]], where = 'List/Grid.lua', fallback = 'blank' },
    { use = '表头', kind = 'file', name = [[Interface\Buttons\UI-SortArrow]], where = 'List/Grid.lua', fallback = 'blank' },
    { use = '表头', kind = 'file', name = [[Interface\PaperDollInfoFrame\UI-Character-Tab-Highlight]], where = 'List/Grid.lua', fallback = 'blank' },
    { use = '滚动条', kind = 'template', name = 'UIPanelScrollBarTemplate', where = 'List/ScrollBar.lua', origin = 'Blizzard_SharedXML/SecureScrollTemplates.xml:7', fallback = 'none' },
    { use = '弹出列表', kind = 'template', name = 'BackdropTemplate', where = 'List/MenuList.lua', origin = 'Blizzard_SharedXML/Backdrop.xml:5', fallback = 'none' },

    -- 菜单（Menu/）；菜单底经暴雪Backdrop平铺，按平铺规则放行、在这里登记
    { use = '菜单底', kind = 'file', name = [[Interface\Tooltips\UI-Tooltip-Background]], where = 'Menu/DropMenu.lua', fallback = 'blank' },
    { use = '菜单底', kind = 'file', name = [[Interface\Tooltips\UI-Tooltip-Border]], where = 'Menu/DropMenu.lua', fallback = 'blank' },
    { use = '菜单底', kind = 'file', name = [[Interface\DialogFrame\UI-DialogBox-Background-Dark]], where = 'Menu/DropMenu.lua', fallback = 'blank' },
    { use = '菜单底', kind = 'file', name = [[Interface\DialogFrame\UI-DialogBox-Border]], where = 'Menu/DropMenu.lua', fallback = 'blank' },
    { use = '弹出菜单边框', kind = 'template', name = 'TooltipBackdropTemplate', where = 'Menu/DropMenu.lua', fallback = 'boxNative' },
    { use = '多列菜单边框', kind = 'template', name = 'TooltipBackdropTemplate', where = 'Menu/ColumnMenu.lua', fallback = 'none' },
    { use = '整行高亮', kind = 'atlas', name = 'Options_List_Active', where = 'Art.lua', origin = 'Blizzard_Settings_Shared/Blizzard_CategoryList.lua:49', fallback = 'menuNative' },
    { use = '菜单项', kind = 'file', name = [[Interface\ChatFrame\ChatFrameExpandArrow]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '菜单项', kind = 'file', name = [[Interface\Common\UI-TooltipDivider-Transparent]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '菜单项', kind = 'file', name = [[Interface\QuestFrame\UI-QuestTitleHighlight]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },

    -- 小控件（Widget/）
    { use = '按压按钮', kind = 'template', name = 'UIMenuButtonStretchTemplate', where = 'Widget/PressButton.lua', fallback = 'none' },
    { use = '按压按钮', kind = 'file', name = [[Interface\Buttons\UI-Silver-Button-Up]], where = 'Widget/PressButton.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Up]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Down]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check-Disabled]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Highlight]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '菜单圆点', kind = 'file', name = [[Interface\Buttons\UI-RadioButton]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '输入框', kind = 'file', name = [[Interface\Common\Common-Input-Border]], where = 'Widget/InputBox.lua', fallback = 'blank' },
    { use = '搜索框', kind = 'template', name = 'SearchBoxTemplate', where = 'Widget/InputBox.lua', fallback = 'none' },
    { use = '竖线', kind = 'file', name = [[Interface\FriendsFrame\UI-ChannelFrame-VerticalBar]], where = 'Widget/VerticalLine.lua', fallback = 'blank' },
    { use = '提示框', kind = 'template', name = 'GameTooltipTemplate', where = 'Widget/Tooltip.lua', origin = 'Blizzard_GameTooltip/Mainline/GameTooltip.xml:4', fallback = 'none' },
}
UI.ART = ART

-- 查一件：模板问C_XMLUtil，图集问C_Texture，文件问GetFileIDFromPath。哪个接口这个版本没有，就当这件在（不误报）。
local function Exists(row)
    local kind = row.kind
    if kind == 'file' then
        if not GetFileIDFromPath then
            return true
        end
        -- 没把握引擎认不认不带扩展名的路径，查不到就带上.blp再查一次；两次都没有才算缺，免得每次登录误报整窗纯色。
        local id = GetFileIDFromPath(row.name)
        if id == nil or id == 0 then
            id = GetFileIDFromPath(row.name .. '.blp')
        end
        return id ~= nil and id ~= 0
    end
    if kind == 'template' and C_XMLUtil and C_XMLUtil.GetTemplateInfo and not C_XMLUtil.GetTemplateInfo(row.name) then
        return false
    end
    local atlas = kind == 'atlas' and row.name or row.atlas
    if atlas and C_Texture and C_Texture.GetAtlasInfo then
        return C_Texture.GetAtlasInfo(atlas) ~= nil
    end
    return true
end

-- 兜底组 -> 这一组有没有缺件；nil表示还没查过
local missingGroups
-- 缺件的用途，按清单顺序、去重，报缺时用
local missingUses
-- 同一个用途按兜底组再存一份，可以只报某一组缺的那几件。
local missingUsesByGroup

local function Check()
    missingGroups, missingUses, missingUsesByGroup = {}, {}, {}
    for _, group in ipairs({ 'panelNative', 'boxNative', 'tabNative', 'dialogNative', 'menuNative', 'select', 'blank', 'none' }) do
        missingGroups[group] = false
    end
    local seenUse, seenGroupUse = {}, {}
    for i = 1, #ART do
        local row = ART[i]
        if not Exists(row) then
            local group = row.fallback
            missingGroups[group] = true
            local groupKey = group .. '\0' .. row.use
            if not seenGroupUse[groupKey] then
                seenGroupUse[groupKey] = true
                local list = missingUsesByGroup[group]
                if not list then
                    list = {}
                    missingUsesByGroup[group] = list
                end
                list[#list + 1] = row.use
            end
            if not seenUse[row.use] then
                seenUse[row.use] = true
                missingUses[#missingUses + 1] = row.use
            end
        end
    end
end

-- 某个兜底组里有没有缺件（控件建出来时问一次，决定要不要换纯色）。
function UI:IsArtMissing(group)
    if not missingGroups then
        Check()
    end
    local missing = missingGroups[group]
    if missing == nil then
        error(('FoehnUI: no art fallback group "%s"'):format(tostring(group)), 2)
    end
    return missing
end

-- 缺件的用途（“、”隔开），没缺返回nil。传组名就只报那一组；业务在登录后报一行。
function UI:GetMissingArt(group)
    if not missingGroups then
        Check()
    end
    local uses = group and missingUsesByGroup[group] or missingUses
    if uses and #uses > 0 then
        return table.concat(uses, '、')
    end
end

-- 整行高亮：下拉菜单项、设置页左侧分类、副本模块的子页导航和装等菜单共用。
-- 图是系统设置左栏选中那张：纯金色，正中最浓，往两头淡到没有。整张拉满一行，两头的渐隐留着；
-- 它自己很淡（正中不到四分之一不透明），所以同一张叠几层：选中近三层（再浓白字就看不清了），悬停一层半、叠加着画。选中比悬停浓，都是金色。
-- 系统自己的悬停图是米白色、更淡，不用。
local ROW_ATLAS = 'Options_List_Active'
-- 每层的不透明度
local ACTIVE_LAYERS, HOVER_LAYERS = { 1, 1, 0.8 }, { 1, 0.5 }

-- 叠在一起的几张图当一张用：显隐、透明度一起变。
local RowArt = {}
RowArt.__index = RowArt

function RowArt:SetShown(shown)
    for _, texture in ipairs(self.textures) do
        texture:SetShown(shown)
    end
end

function RowArt:IsShown()
    return self.textures[1]:IsShown()
end

function RowArt:SetAlpha(alpha)
    self.alpha = alpha
    for i, texture in ipairs(self.textures) do
        texture:SetAlpha(alpha * self.layers[i])
    end
end

function RowArt:GetAlpha()
    return self.alpha
end

local function NewLayers(button, layer, layers, blend)
    local art = setmetatable({ textures = {}, layers = layers }, RowArt)
    for i = 1, #layers do
        local texture = button:CreateTexture(nil, layer)
        texture:SetAtlas(ROW_ATLAS)
        texture:SetBlendMode(blend)
        art.textures[i] = texture
    end
    art:SetAlpha(1)
    return art
end

-- 整行底的位置：高跟行一样，左右各多铺出去left、right像素。
function UI:PlaceRowArt(art, button, left, right)
    for _, texture in ipairs(art.textures) do
        texture:ClearAllPoints()
        texture:SetPoint('TOPLEFT', button, 'TOPLEFT', -left, 0)
        texture:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', right, 0)
    end
end

-- 给一行按钮建选中底和悬停高亮，返回active, hover，两个都有SetShown/IsShown/SetAlpha。选中底默认藏着，显隐由调用方管；
-- 悬停在按钮的高亮层，鼠标指上去客户端自己显示。选中的行、点不了的行不要悬停就把hover的透明度设成0。
-- 图缺了返回nil，什么都不建。
-- spread：左右各多铺出去几像素，菜单里的行两边有内边距，铺到菜单边框内侧才算满；不给就正好是这一行。
function UI:NewRowArt(button, spread)
    if self:IsArtMissing('menuNative') then
        return nil
    end
    spread = spread or 0
    local active = NewLayers(button, 'BACKGROUND', ACTIVE_LAYERS, 'BLEND')
    active:SetShown(false)
    local hover = NewLayers(button, 'HIGHLIGHT', HOVER_LAYERS, 'ADD')
    self:PlaceRowArt(active, button, spread, spread)
    self:PlaceRowArt(hover, button, spread, spread)
    return active, hover
end
