local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.panelTabs = rematch.frame.PanelTabs
rematch.frame:Register("panelTabs")

local knownTabs = {}

local anchors = {
    BOTTOMLEFT = {"TOPLEFT",rematch.frame,"BOTTOMLEFT",6,2},
    BOTTOM = {"TOP",rematch.frame,"BOTTOM",-1,2},
    BOTTOMRIGHT = {"TOPRIGHT",rematch.frame,"BOTTOMRIGHT",-8,2},
    TOPRIGHT = {"BOTTOMRIGHT",rematch.frame,"TOPRIGHT",-8,-2},
    TOP = {"BOTTOM",rematch.frame,"TOP",-1,-2},
    TOPLEFT = {"BOTTOMLEFT",rematch.frame,"TOPLEFT",6,-2},
}

function rematch.panelTabs:Register(layoutName)
    local def = rematch.layout:GetDefinition(layoutName)
    if not def or not def.tab then
        return 
    end
    for _,tab in ipairs(knownTabs) do
        if def.view==tab.view then
            tab.modes[def.mode] = true
            return
        end
    end
    local tab = CreateFrame("Button",nil,rematch.panelTabs,"RematchPanelTabTemplate")
    tab.Text:SetText(def.tab)
    tab.view = def.view
    tab.modes = {}
    tab.modes[def.mode] = true
    tab:SetScript("OnClick",self.TabOnClick)
    tinsert(knownTabs,tab)
end

function rematch.panelTabs:Configure()
    self:ClearAllPoints()
    local anchor = rematch.journal:IsActive() and "BOTTOMRIGHT" or settings.PanelTabAnchor
    self.tabsAtTop = anchor:match("^TOP") and true
    if anchors[anchor] then
        self:SetPoint(anchors[anchor][1],anchors[anchor][2],anchors[anchor][3],anchors[anchor][4],anchors[anchor][5])
    else
        assert(false,"Invalid anchor setting: "..tostring(settings.Anchor))
    end
    local mode = rematch.layout:GetMode(C.CURRENT)
    local maximizedMode = rematch.layout:GetMode(C.MAXIMIZED)
    local xoffset = 0
    for i,tab in ipairs(knownTabs) do
        local showTab = false
        tab.isTopTab = self.tabsAtTop 
        if tab.modes[mode] and xoffset+C.PANEL_TAB_SPACING < rematch.frame:GetWidth() then 
            showTab = true
        elseif mode==0 then 
            if tab.view=="teams" or tab.view=="queue" or tab.view=="options" then 
                showTab = true
            elseif tab.view=="pets" and maximizedMode==3 then 
                showTab = false
            elseif tab.view=="targets" and maximizedMode==3 then 
                showTab = true
            elseif tab.view=="pets" and settings.PreferPetsTab then 
                showTab = true
            elseif tab.view=="targets" then 
                showTab = not settings.PreferPetsTab
            end
        end
        if showTab then
            tab:SetPoint("TOPLEFT",self,"TOPLEFT",xoffset,0)
            xoffset = xoffset + C.PANEL_TAB_SPACING
            tab:Show()
        else
            tab:Hide()
        end
    end
    if xoffset>0 then 
        self:SetWidth(xoffset)
        self:Show()
    else
        self:Hide()
    end
end

function rematch.panelTabs:Update()
    local view = rematch.layout:GetView(C.CURRENT) 
    for _,tab in ipairs(knownTabs) do
        tab.isSelected = view==tab.view
        tab:Update()
    end
end

function rematch.panelTabs:TabOnClick()
    if rematch.layout:GetMode(C.CURRENT)==0 then 
        rematch.frame:ToggleMinimized(rematch.layout:GetMode(C.MAXIMIZED).."-"..self.view) 
    elseif rematch.layout:GetView(C.CURRENT)==self.view and not rematch.journal:IsActive() then 
        if not settings.DontMinTabToggle then
            rematch.frame:ToggleMinimized()
        end
    elseif rematch.layout:GetView(C.CURRENT)~=self.view then 
        rematch.layout:ChangeView(self.view)
        PlaySound(C.SOUND_PANEL_TAB)
    end
end
