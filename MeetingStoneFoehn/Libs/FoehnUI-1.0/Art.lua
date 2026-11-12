-- 外观资源清单：FoehnUI用到的暴雪模板、图集、文件，每件写清用在哪、从哪来、缺了怎么办。
-- 第一次有人问（主窗建窗时，也就是登录/重载那一下）对着清单查一遍，结果只放内存；之后再问只查表。
-- 缺了的件由用它的控件按“兜底”换成纯色或藏起来；聊天框那一行由业务在登录后报（UI:GetMissingArt，可只报一组）。
-- 离线检查拿同一张表对代码：代码里引用的都要在表里，表里的都要有人用。暴雪改名时先看这里。
--
-- 列：
--   use      用途，报缺时显示的就是它
--   kind     template（XML模板）/ atlas（图集）/ file（贴图文件）
--   name     暴雪的名字或路径
--   atlas    纹理模板背后的图集，模板和图集都要查
--   via      不是我们直接写的，是这个暴雪模板带进来的
--   where    我们哪个文件用（相对FoehnUI-1.0/）
--   origin   12.1.5里的出处（文件:行），贴图文件没有
--   fallback缺了怎么办：
--     panel       老主窗整个换纯色（Panel.lua）
--     panelNative新主窗缺件，整窗回老UI（MainPanel.lua建窗前问）
--     box         老候选框的底和框换纯色（AutoComplete.lua）
--     boxNative   新版候选框缺件，铺纯色（AutoComplete.lua）
--     tabNative   新版底部页签缺件，回老页签（Panel.lua）
--     dialogNative新版对话框缺件，回StaticPopup（Dialog.lua）
--     checkNative  勾选框用的老图（Widget/CheckBox.lua）；原生皮肤已回退，没有代码再问这个组（组名和清单行留着）
--     scrollNative原生滚动条皮肤已回退，没有代码再问这个组（组名留着）
--     menuNative   新版菜单高亮缺件，回老高亮（Menu/DropMenuItem.lua）
--     inputNative  原生输入框皮肤已回退，没有代码再问这个组（组名留着）
--     buttonNative原生按钮皮肤已回退，Widget/Button.lua已删，没有代码再问这个组（组名留着）
--     select      候选框的选中条换纯色（AutoComplete.lua）
--     blank       不用管：贴图文件或图集缺了，引擎那一块什么都不画，不会花
--     none        暴雪自己的界面也离不开的核心模板，缺了没法单独兜底，只报
local UI = LibStub('FoehnUI-1.0')

local SHARED = 'Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml:'
local BASIC = 'BasicFrameTemplate'
local NATIVE = 'PortraitFrameTemplate'
local NINESLICE = 'NineSlicePanelTemplate'
local INSET = 'InsetFrameTemplate'
local CLOSE = 'UIPanelCloseButton'
local CLOSE_DEFAULT = 'UIPanelCloseButtonDefaultAnchors'

local ART = {
    -- 主窗（Panel/Panel.xml）：外框整个是暴雪的BasicFrameTemplate，内嵌底是InsetFrameTemplate
    { use = '主窗边框', kind = 'template', name = BASIC, where = 'Panel/Panel.xml', origin = 'Blizzard_UIPanelTemplates/Mainline/UIPanelTemplates.xml:575', fallback = 'panel' },
    { use = '主窗边框', kind = 'file', name = [[Interface\FrameGeneral\UI-Background-Rock]], via = BASIC, fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-TitleTileBg', via = BASIC, origin = SHARED .. '70', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-TopTileStreaks', via = BASIC, origin = SHARED .. '76', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-TopLeftCornerNoPortrait', via = BASIC, origin = SHARED .. '97', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-TopCornerRight', via = BASIC, origin = SHARED .. '88', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-TitleTile', via = BASIC, origin = SHARED .. '73', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-BotCornerLeft', via = BASIC, origin = SHARED .. '109', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = 'UI-Frame-BotCornerRight', via = BASIC, origin = SHARED .. '118', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '_UI-Frame-Bot', via = BASIC, origin = SHARED .. '61', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '!UI-Frame-LeftTile', via = BASIC, origin = SHARED .. '47', fallback = 'panel' },
    { use = '主窗边框', kind = 'atlas', name = '!UI-Frame-RightTile', via = BASIC, origin = SHARED .. '44', fallback = 'panel' },
    { use = '主窗关闭钮', kind = 'template', name = CLOSE, via = BASIC, origin = SHARED .. '148', fallback = 'panel' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Exit', via = CLOSE, origin = SHARED .. '137', fallback = 'panel' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-exit-pressed', via = CLOSE, origin = SHARED .. '138', fallback = 'panel' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Highlight', via = CLOSE, origin = SHARED .. '139', fallback = 'panel' },
    { use = '主窗关闭钮', kind = 'atlas', name = 'RedButton-Exit-Disabled', via = CLOSE, origin = SHARED .. '136', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'template', name = INSET, where = 'Panel/Panel.xml', origin = SHARED .. '389', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'file', name = [[Interface\FrameGeneral\UI-Background-Marble]], via = INSET, fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerTopLeft', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:83', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerTopRight', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:84', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerBotLeftCorner', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:85', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = 'UI-Frame-InnerBotRight', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:86', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = '_UI-Frame-InnerTopTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:87', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = '_UI-Frame-InnerBotTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:88', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = '!UI-Frame-InnerLeftTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:89', fallback = 'panel' },
    { use = '主窗内嵌底', kind = 'atlas', name = '!UI-Frame-InnerRightTile', via = INSET, origin = 'Blizzard_SharedXML/Mainline/NineSliceLayouts.lua:90', fallback = 'panel' },

    -- 新版主窗（PortraitFrameTemplate）：金属角、九宫格边、头像位、暴雪默认关闭钮。
    -- 这套缺一件就整窗回老UI，不在这儿做纯色兜底（Panel.lua只给老模板铺纯色）。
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
    -- 内嵌底两套模板共用；新版缺了也同样回老UI。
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

    -- 搜索候选框（Widget/AutoComplete.xml、.lua）：金边是暴雪的纹理模板，平铺由模板自己带
    { use = '候选框边框', kind = 'file', name = [[Interface\FrameGeneral\UI-Background-Marble]], where = 'Widget/AutoComplete.xml', fallback = 'box' },
    { use = '候选框边框', kind = 'template', name = 'UI-Frame-BotCornerLeft', atlas = 'UI-Frame-BotCornerLeft', where = 'Widget/AutoComplete.xml', origin = SHARED .. '109', fallback = 'box' },
    { use = '候选框边框', kind = 'template', name = 'UI-Frame-BotCornerRight', atlas = 'UI-Frame-BotCornerRight', where = 'Widget/AutoComplete.xml', origin = SHARED .. '118', fallback = 'box' },
    { use = '候选框边框', kind = 'template', name = '_UI-Frame-Bot', atlas = '_UI-Frame-Bot', where = 'Widget/AutoComplete.xml', origin = SHARED .. '61', fallback = 'box' },
    { use = '候选框边框', kind = 'template', name = '!UI-Frame-LeftTile', atlas = '!UI-Frame-LeftTile', where = 'Widget/AutoComplete.xml', origin = SHARED .. '47', fallback = 'box' },
    { use = '候选框边框', kind = 'template', name = '!UI-Frame-RightTile', atlas = '!UI-Frame-RightTile', where = 'Widget/AutoComplete.xml', origin = SHARED .. '44', fallback = 'box' },

    -- 新版候选框（Widget/AutoComplete.lua）：跟下拉菜单同一套深色九宫格，缺件铺纯色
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

    -- 底部页签（Panel/TabButton.lua）
    { use = '底部页签', kind = 'file', name = [[Interface\PaperDollInfoFrame\UI-Character-InActiveTab]], where = 'Panel/TabButton.lua', fallback = 'blank' },
    { use = '底部页签', kind = 'file', name = [[Interface\PaperDollInfoFrame\UI-Character-ActiveTab]], where = 'Panel/TabButton.lua', fallback = 'blank' },
    { use = '底部页签', kind = 'file', name = [[Interface\PaperDollInfoFrame\UI-Character-Tab-RealHighlight]], where = 'Panel/TabButton.lua', fallback = 'blank' },

    -- 新版底部页签（Panel/TabButtonNative.lua）：暴雪整颗页签模板，缺件回老页签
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
    { use = '菜单项', kind = 'file', name = [[Interface\Common\UI-DropDownRadioChecks]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '菜单项', kind = 'file', name = [[Interface\Buttons\WHITE8X8]], where = 'Menu/DropMenuItem.lua', fallback = 'menuNative' },
    { use = '菜单项', kind = 'file', name = [[Interface\ChatFrame\ChatFrameExpandArrow]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '菜单项', kind = 'file', name = [[Interface\Common\UI-TooltipDivider-Transparent]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '菜单项', kind = 'file', name = [[Interface\QuestFrame\UI-QuestTitleHighlight]], where = 'Menu/DropMenuItem.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'file', name = [[Interface\Glues\CharacterCreate\CharacterCreate-LabelFrame]], where = 'Menu/Dropdown.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'file', name = [[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Up]], where = 'Menu/Dropdown.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'file', name = [[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Down]], where = 'Menu/Dropdown.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'file', name = [[Interface\ChatFrame\UI-ChatIcon-ScrollDown-Disabled]], where = 'Menu/Dropdown.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'file', name = [[Interface\Buttons\UI-Common-MouseHilight]], where = 'Menu/Dropdown.lua', fallback = 'blank' },
    { use = '下拉框', kind = 'template', name = 'UIMenuButtonStretchTemplate', where = 'Menu/Dropdown.lua', fallback = 'none' },

    -- 小控件（Widget/）
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Up]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Down]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check-Disabled]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Highlight]], where = 'Widget/CheckBox.lua', fallback = 'blank' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check]], where = 'Widget/CheckBox.lua', fallback = 'checkNative' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\UI-CheckBox-Check-Disabled]], where = 'Widget/CheckBox.lua', fallback = 'checkNative' },
    { use = '勾选框', kind = 'file', name = [[Interface\Buttons\WHITE8X8]], where = 'Widget/CheckBox.lua', fallback = 'checkNative' },
    { use = '输入框', kind = 'file', name = [[Interface\Common\Common-Input-Border]], where = 'Widget/InputBox.lua', fallback = 'blank' },
    { use = '搜索框', kind = 'template', name = 'SearchBoxTemplate', where = 'Widget/InputBox.lua', fallback = 'none' },
    { use = '输入框', kind = 'file', name = [[Interface\Buttons\WHITE8X8]], where = 'Widget/InputBox.lua', fallback = 'inputNative' },
    { use = '输入框', kind = 'file', name = [[Interface\Common\UI-Searchbox-Icon]], where = 'Widget/InputBox.lua', fallback = 'blank' },
    { use = '输入框', kind = 'file', name = [[Interface\FriendsFrame\ClearBroadcastIcon]], where = 'Widget/InputBox.lua', fallback = 'blank' },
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
-- 同一个用途按兜底组再存一份：老UI和新UI报各自缺的那几件，别混在一起。
local missingUsesByGroup

local function Check()
    missingGroups, missingUses, missingUsesByGroup = {}, {}, {}
    for _, group in ipairs({ 'panel', 'panelNative', 'box', 'boxNative', 'tabNative', 'dialogNative', 'checkNative', 'scrollNative', 'menuNative', 'inputNative', 'buttonNative', 'select', 'blank', 'none' }) do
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
