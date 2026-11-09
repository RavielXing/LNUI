local _, Cell = ...
local F = Cell.funcs


if not Cell.isRetail then return end

local PET_MENUS = {PET = true, OTHERPET = true, OTHERBATTLEPET = true}

local FIX_TOKENS = {
    target = true, targettarget = true, focus = true, focustarget = true,
}

local function MenuWhichFor(lu, guid)
    if strfind(lu, "^raid%d+$") then return "RAID_PLAYER" end
    if strfind(lu, "^party%d+$") then return "PARTY" end
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            if F.Desecret(UnitGUID("raid"..i)) == guid then return "RAID_PLAYER" end
        end
    elseif IsInGroup() then
        for i = 1, 4 do
            if F.Desecret(UnitGUID("party"..i)) == guid then return "PARTY" end
        end
    end
    return "PLAYER"
end

local reopenUnit

local COPY_POPUP = "CELL_COPY_CHARACTER_NAME"
StaticPopupDialogs[COPY_POPUP] = {
    text = COPY_CHARACTER_NAME,
    button1 = OKAY,
    hasEditBox = true,
    editBoxWidth = 260,
    OnShow = function(self, data)
        local eb = self.EditBox or self.editBox
        if not eb then return end
        eb:SetText(data or "")
        eb:HighlightText()
        eb:SetFocus()
    end,
    EditBoxOnTextChanged = function(self)
        local data = self:GetParent().data
        if self:GetText() ~= (data or "") then
            self:SetText(data or "")
            self:HighlightText()
        end
    end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
    EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function GreyBrokenItems(desc)
    for _, d in desc:EnumerateElementDescriptions() do
        if d.SetEnabled then
            local ok, text = pcall(MenuUtil.GetElementText, d)
            if ok and text and (text == SET_FOCUS or text == FOLLOW
                    or text == RAID_TARGET_ICON or text == UNIT_VIEW_HOUSES
                    or text == COPY_CHARACTER_NAME or text == WHISPER) then
                d:SetEnabled(false)
            end
        end
        if d.EnumerateElementDescriptions then
            GreyBrokenItems(d)
        end
    end
end

local function ModifyReopenedMenu(owner, rootDescription, contextData)
    if not reopenUnit then return end
    if not contextData or contextData.unit ~= reopenUnit then return end
    GreyBrokenItems(rootDescription)
    local name = contextData.name
    if name and rootDescription.CreateButton then
        rootDescription:CreateButton(COPY_CHARACTER_NAME, function()
            StaticPopup_Show(COPY_POPUP, nil, nil, name)
        end)
    end
end

local installed = false
local function InstallMenuClassifierFix()
    if installed or type(UnitPopup_OpenMenu) ~= "function" then return end
    installed = true

    if Menu and Menu.ModifyMenu and MenuUtil and MenuUtil.GetElementText then
        Menu.ModifyMenu("MENU_UNIT_PLAYER", ModifyReopenedMenu)
        Menu.ModifyMenu("MENU_UNIT_PARTY", ModifyReopenedMenu)
        Menu.ModifyMenu("MENU_UNIT_RAID_PLAYER", ModifyReopenedMenu)
    end

    local reopening = false
    hooksecurefunc("UnitPopup_OpenMenu", function(which, contextData)
        if reopening then return end
        if not PET_MENUS[which] then return end
        local unit = contextData and contextData.unit
        if type(unit) ~= "string" then return end

        local lu = strlower(unit)
        if not (FIX_TOKENS[lu] or strfind(lu, "^raid%d+$") or strfind(lu, "^party%d+$")) then
            return
        end

        local guid = UnitGUID(unit)
        if not F.IsValueNonSecret(guid) then return end
        if type(guid) ~= "string" or not strfind(guid, "^Player%-") then return end

        local ctx = {unit = unit}
        local name, realm = (UnitNameUnmodified or UnitName)(unit)
        name = F.Desecret(name)
        if name then
            realm = F.Desecret(realm)
            ctx.name = (realm and realm ~= "" and (name.."-"..realm)) or name
        end

        reopening = true
        reopenUnit = unit
        UnitPopup_OpenMenu(MenuWhichFor(lu, guid), ctx)
        reopenUnit = nil
        reopening = false
    end)

    _G.CellUnitPopupClassifierFix = true
end

InstallMenuClassifierFix()
if not installed then
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:SetScript("OnEvent", function(self)
        InstallMenuClassifierFix()
        self:UnregisterAllEvents()
    end)
end
