local BFC = select(2, ...)
local AF = _G.AbstractFramework
local GetTradeSkillDisplayName = C_TradeSkillUI.GetTradeSkillDisplayName
BFC.validSkillLines = {
    [164] = true,
    [165] = true,
    [171] = true,
    [197] = true,
    [202] = true,
    [333] = true,
    [773] = true,
    [755] = true,
}
BFC.validChildSkillLines = {
    [2823] = true,
    [2871] = true,
    [2906] = true,
    [2822] = true,
    [2872] = true,
    [2907] = true,
    [2825] = true,
    [2874] = true,
    [2909] = true,
    [2827] = true,
    [2875] = true,
    [2910] = true,
    [2828] = true,
    [2878] = true,
    [2913] = true,
    [2829] = true,
    [2879] = true,
    [2914] = true,
    [2830] = true,
    [2880] = true,
    [2915] = true,
    [2831] = true,
    [2883] = true,
    [2918] = true,
}

function BFC.GetProfessionList()
    local ret = {}

    for id in pairs(BFC.validSkillLines) do
        local name = GetTradeSkillDisplayName(id)
        tinsert(ret, {id, name})
    end

    sort(ret, function(a, b)
        return a[2] < b[2]
    end)

    return ret
end

local professionOrder = {164, 165, 171, 197, 202, 333, 773, 755}

function BFC.GetProfessionString(profs, size)
    local text = ""

    if type(profs) == "table" then
        for _, id in pairs(professionOrder) do
            if profs[id] ~= nil then
                local icon = AF.GetProfessionIcon(id)
                text = text .. AF.EscapeIcon(icon, size)
            end
        end
    end

    return text
end

BFC.learnedProfessions = {}

local function Update(prof, name, class, faction)

    if prof.enabled and BFC.validSkillLines[prof.id] then
        if not BFC.learnedProfessions[prof.id] then
            BFC.learnedProfessions[prof.id] = {}
        end

        tinsert(BFC.learnedProfessions[prof.id], {name, class, faction})
    end
end

function BFC.UpdateLearnedProfessions()
    wipe(BFC.learnedProfessions)

    for _, t in pairs(BFC_DB.publish.characters) do
        if not BFC_DB.publish.currentServerOnly or AF.IsConnectedRealm(t.name) then
            if not t.faction and AF.player.fullName == t.name then
                t.faction = AF.player.faction
            end

            Update(t.prof1, t.name, t.class, t.faction)
            Update(t.prof2, t.name, t.class, t.faction)
        end
    end
end