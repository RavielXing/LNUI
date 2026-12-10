local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.layout = {}
local allLayouts = {}
local knownPanels = {}
local defaultLayouts = {}
rematch.events:Register(rematch.layout,"PLAYER_LOGIN",function(self)

    for _,layout in ipairs(rematch.layout.definitions) do
        rematch.layout:Register(layout)
    end

    rematch.layout.definitions = nil
end)

function rematch.layout:Register(layout)
    assert(type(layout)=="table","Layout format: {mode=[number], view=[string], panels=[table]}")
    assert(layout.mode and layout.mode>=0 and layout.mode<=3,"A layout mode must be 0-3.")
    assert(type(layout.view)=="string","A layout must have a named view, like 'pets'.")
    assert(type(layout.width)=="number" and type(layout.height)=="number","A layout must have a width and height.")
    assert(type(layout.panels)=="table" and #layout.panels>0,"A layout must have at least one panel defined.")
    local layoutName = layout.mode.."-"..layout.view..(layout.subview and "-"..layout.subview or "")

    for _,info in ipairs(layout.panels) do
        for i=1,11 do
            assert(info[i] and true,"Layout panel format: {parentKey, anchorPoint1, relativeTo1, relativePoint1, xoff1, yoff1, anchorPoint2, relativeTo2, relativePoint2, xoff2, yoff2}")
        end

        assert(info[1] and rematch.frame[info[1]],"Layout panel nil parentKey in "..layoutName)
        assert(info[3] and rematch.frame[info[3]],"Layout panel nil relativeTo1 in "..layoutName)
        assert(info[8] and rematch.frame[info[8]],"Layout panel nil relativeTo2 in "..layoutName)
    end

    allLayouts[layoutName] = CopyTable(layout)
    allLayouts[layoutName].layoutName = layoutName
    allLayouts[layoutName].panelsUsed = {}

    for _,info in ipairs(layout.panels) do
        knownPanels[rematch.frame[info[1]]] = true
        allLayouts[layoutName].panelsUsed[rematch.frame[info[1]]] = true
    end

    rematch.panelTabs:Register(layoutName)

    if not defaultLayouts[layout.mode] then
        defaultLayouts[layout.mode] = layoutName
    end

    return layoutName
end

function rematch.layout:GetLayout(layout)
    local layoutName = layout

    if not layout or layout==C.CURRENT then
        layoutName = settings.CurrentLayout
    elseif layout==C.STANDALONE then
        layoutName = settings.StandaloneLayout
    elseif layout==C.MAXIMIZED then
        layoutName = settings.MaximizedLayout
    elseif layout==C.JOURNAL then
        layoutName = settings.JournalLayout

        if not layoutName or (layoutName and layoutName:sub(1,1)~="3") then
            layoutName = C.DEFAULT_JOURNAL_LAYOUT
        end
    else
        layoutName = layout
    end

    if type(layoutName)=="string" then
        if allLayouts[layoutName] then
            return layoutName
        else
            local mode = tonumber(layoutName:sub(1,1))

            if mode then
                return defaultLayouts[mode]
            end
        end
    end

    assert(false,"Layout "..(layoutName or "nil").." doesn't exist.")
end

function rematch.layout:GetDefinition(layout)
    return allLayouts[rematch.layout:GetLayout(layout)]
end

function rematch.layout:GetMode(layout)
    return rematch.layout:GetDefinition(layout).mode
end

function rematch.layout:GetView(layout)
    return rematch.layout:GetDefinition(layout).view
end

function rematch.layout:GetSubview(layout)
    return rematch.layout:GetDefinition(layout).subview
end

function rematch.layout:ChangeMode(mode)
    local def = rematch.layout:GetDefinition(C.CURRENT)

    if def.mode==mode then
        return true
    end

    if def.view and mode then
        rematch.frame:Configure(rematch.layout:GetLayout(mode.."-"..def.view))
    end
end

function rematch.layout:ChangeView(view)
    local def = rematch.layout:GetDefinition(C.CURRENT)

    if def.view==view then
        return
    end

    if def.mode and view then
        rematch.frame:Configure(rematch.layout:GetLayout(def.mode.."-"..view))
    end
end

function rematch.layout:ChangeSubview(subview)
    local def = rematch.layout:GetDefinition(C.CURRENT)

    if def.subview==subview then
        return
    end

    if not subview then
        rematch.frame:Configure(rematch.layout:GetLayout(def.mode.."-"..def.view))
    else
        rematch.frame:Configure(rematch.layout:GetLayout(def.mode.."-"..def.view.."-"..subview))
    end
end

function rematch.layout:HidePanels(def)

    for panel in pairs(knownPanels) do
        if not def.panelsUsed[panel] then
            panel:Hide()
        end
    end
end

function rematch.layout:SummonView(view)

    if not rematch.frame:IsVisible() then
        if settings.LastOpenJournal then
            ToggleCollectionsJournal(COLLECTIONS_JOURNAL_TAB_INDEX_PETS)
        else
            rematch.frame:Toggle()
        end
    end

    local panel = view.."Panel"

    if rematch[panel] and not rematch[panel]:IsVisible() then
        if rematch.layout:GetMode()==0 then
            local mode = rematch.layout:GetMode(C.MAXIMIZED)
            rematch.frame:Configure(mode.."-"..view)
        else
            rematch.layout:ChangeView(view)
        end
    end
end
