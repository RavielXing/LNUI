if select(2, UnitClass("player")) ~= "MAGE" then return end

local _, addon = ...
local L = addon.L

local hordeSpells = {
    {tele = 3567,   portal = 11417},    
    {tele = 3563,   portal = 11418},    
    {tele = 3566,   portal = 11420},    
    {tele = 32272,  portal = 32267},    
    {tele = 49358,  portal = 49361},    
    {tele = 35715,  portal = 35717},    
    {tele = 53140,  portal = 53142},    
    {tele = 88344,  portal = 88346},    
    {tele = 132627, portal = 132626},   
    {tele = 176242, portal = 176244},   
    {tele = 193759, portal = nil},      
    {tele = 224869, portal = 224871},   
    {tele = 281404, portal = 281402},   
    {tele = 344587, portal = 344597},   
    {tele = 395277, portal = 395289},   
    {tele = 446540, portal = 446534},   
    {tele = 1259190, portal = 1259194}, 
}

local allianceSpells = {
    {tele = 3561,   portal = 10059},    
    {tele = 3562,   portal = 11416},    
    {tele = 3565,   portal = 11419},    
    {tele = 32271,  portal = 32266},    
    {tele = 49359,  portal = 49360},    
    {tele = 33690,  portal = 33691},    
    {tele = 53140,  portal = 53142},    
    {tele = 88342,  portal = 88345},    
    {tele = 132621, portal = 132620},   
    {tele = 176248, portal = 176246},   
    {tele = 193759, portal = nil},      
    {tele = 224869, portal = 224871},   
    {tele = 281403, portal = 281400},   
    {tele = 344587, portal = 344597},   
    {tele = 395277, portal = 395289},   
    {tele = 446540, portal = 446534},   
    {tele = 1259190, portal = 1259194}, 
}

local button = addon:CreateActionButton('MagePortal', '传送门', nil, nil, 'DUAL')

local _scrollSnippet = [[
    local spell2 = self:GetAttribute('spell2List'..index)
    self:SetAttribute('spell2', spell2)
    self:CallMethod('SetSpell2', spell2)
]]

button:SetFlyProtect()
local spellList = {}
local spellList2 = {}

local update = function()
    wipe(spellList)
    wipe(spellList2)

    local faction = UnitFactionGroup("player")
    local spellPairs = (faction == "Alliance") and allianceSpells or hordeSpells
    local knownPairs = {}

    for _, pair in ipairs(spellPairs) do
        local teleId = pair.tele
        local portalId = pair.portal

        if IsSpellKnown(teleId) then
            local knownPortalId = portalId
            if knownPortalId and not IsSpellKnown(knownPortalId) then
                knownPortalId = nil
            end
            table.insert(knownPairs, {
                tele = teleId,
                portal = knownPortalId or teleId
            })
        end
    end

    table.sort(knownPairs, function(a, b) return a.tele > b.tele end)

    for _, pair in ipairs(knownPairs) do
        addon:BuildSpellList(spellList, pair.tele)
        addon:BuildSpellList(spellList2, pair.portal)
    end

    if(#spellList > 0) then
        for count, tbl in next, spellList2 do
            button:SetAttribute('spell2List'..count, tbl.spell)
        end

        if(not button:IsShown()) then button:Show() end
        button:SetScrollable(spellList, 'spell1', _scrollSnippet)
        button.spellList2 = spellList2
        button:__163_UpdateButton()
        button:__UpdateScrollAttr_163()
        button:InvokeMethod'OnTalentSwitch'
    else
        if(button:IsShown()) then button:Hide() end
    end
end

addon:__163_OnSpellChanged(update)