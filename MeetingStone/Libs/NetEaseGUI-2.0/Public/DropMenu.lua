
local DropMenu = LibStub:NewLibrary('NetEaseGUI-2.0.DropMenu', 1)
if not DropMenu then
    return
end

local GUI = LibStub('NetEaseGUI-2.0')

if DropMenu.PublicDropMenu then
    DropMenu.PublicDropMenu:Hide()
end

-- 父级必须是UIParent：不写父级时菜单的GetEffectiveScale()就是它自己的缩放，而面板是自身缩放乘UIParent缩放，
-- 菜单会比面板大一圈。挂到UIParent下两边同一条链，同一个uiscale出来就一样大。
DropMenu.PublicDropMenu = GUI:GetClass('DropMenu'):New(UIParent, 'MENU')

function GUI:OpenMenu(owner, menuTable, ...)
    DropMenu.PublicDropMenu:Open(1, menuTable, owner, ...)
end

function GUI:ToggleMenu(owner, menuTable, ...)
    DropMenu.PublicDropMenu:Toggle(1, menuTable, owner, ...)
end

function GUI:CloseMenu()
    DropMenu.PublicDropMenu:Close(1)
end

function GUI:RefreshMenu(level)
    DropMenu.PublicDropMenu:RefreshMenu(level)
end
