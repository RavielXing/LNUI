
local _, Addon = ...

local controlTypes = {}
local freeWidgets = {}

function Addon:RegisterControlType(name, controlType)
    assert(not controlTypes[name], ('Control type %q is already registered'):format(name))
    assert(controlType.Create, ('Control type %q needs Create'):format(name))
    assert(controlType.Bind, ('Control type %q needs Bind'):format(name))
    assert(controlType.Refresh, ('Control type %q needs Refresh'):format(name))

    controlTypes[name] = controlType
    freeWidgets[name] = {}
end

function Addon:GetControlType(name)
    return controlTypes[name]
end

function Addon:AcquireControl(def, parent, menu)
    local name = def.type
    local controlType = controlTypes[name]
    assert(controlType, ('Unknown control type %q'):format(tostring(name)))

    local free = freeWidgets[name]
    local widget = table.remove(free)

    if widget then
        widget.inPool = nil
        widget:SetParent(parent)
    else
        widget = controlType.Create(parent)
        widget.controlType = name
    end

    widget:SetFrameLevel(parent:GetFrameLevel() + 1)

    widget.def = def
    widget.menu = menu

    local ok, err = pcall(controlType.Bind, widget)

    if not ok then
        Addon:ReleaseControl(widget)
        error(err, 0)
    end

    widget:Show()

    return widget
end

function Addon:ReleaseControl(widget)
    assert(widget.controlType, 'Not a control widget')
    assert(not widget.inPool, 'Control widget was already released')

    local release = controlTypes[widget.controlType].Release
    if release then
        release(widget)
    end

    widget.def = nil
    widget.menu = nil
    widget.layoutIndex = nil
    widget.inPool = true

    widget:Hide()
    widget:ClearAllPoints()
    widget:SetParent(nil)

    table.insert(freeWidgets[widget.controlType], widget)
end

function Addon:GetControlEditBox(widget)
    local getEditBox = controlTypes[widget.controlType].GetEditBox

    return getEditBox and getEditBox(widget)
end

function Addon:RefreshControl(widget)
    controlTypes[widget.controlType].Refresh(widget)
end

function Addon:ShowControlTooltip(control)
    local def = control.def

    if def and def.tooltip then
        local menu = control.menu

        GameTooltip:SetOwner(control, 'ANCHOR_RIGHT')
        GameTooltip_SetTitle(GameTooltip, menu:Localize(def.name, def.locale))
        GameTooltip_AddNormalLine(GameTooltip, menu:Localize(def.tooltip, def.locale))
        GameTooltip:Show()
    end
end

function Addon:HideControlTooltip(control)
    if GameTooltip:IsOwned(control) then
        GameTooltip:Hide()
    end
end
