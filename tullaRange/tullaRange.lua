
local AddonName, Addon = ...

Addon.Name = AddonName


EventUtil.ContinueOnAddOnLoaded(AddonName, GenerateClosure(function(self, addonName)
    self.frame = CreateFrame("Frame", nil, SettingsPanel)
    self.frame.owner = self

    self.frame:SetScript("OnShow", function(frame)
        C_AddOns.LoadAddOn(addonName .. "_Config")
        frame:SetScript("OnShow", nil)
    end)

    self.frame:SetScript('OnEvent', function(_, event, ...)
        self[event](self, event, ...)
    end)

    self.sets = self:GetOrCreateSettings()

    EventUtil.RegisterOnceFrameEventAndCallback("PLAYER_LOGOUT", function()
        self:TrimSettings()
    end)

    local function showOptions()
        if C_AddOns.LoadAddOn(addonName .. '_Config') then
            self:OpenOptionsMenu()
        end
    end

    if AddonCompartmentFrame then
        AddonCompartmentFrame:RegisterAddon {
            text = C_AddOns.GetAddOnMetadata(addonName, "Title"),
            icon = C_AddOns.GetAddOnMetadata(addonName, "IconTexture"),
            func = showOptions,
        }
    end

    SlashCmdList[addonName] = showOptions
    _G['SLASH_' .. addonName .. '1'] = '/' .. addonName:lower()

    if type(self.Enable) == "function" then
        self:Enable()
        self.Enable = nil
    else
        print(addonName, " - Unable to enable for World of Warcraft version", (GetBuildInfo()))
    end
end, Addon))


local DB_KEY = "TULLARANGE_COLORS"

local function copyDefaults(tbl, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            tbl[k] = copyDefaults(tbl[k] or {}, v)
        elseif tbl[k] == nil then
            tbl[k] = v
        end
    end

    return tbl
end

local function removeDefaults(tbl, defaults)
    for k, v in pairs(defaults) do
        if type(tbl[k]) == "table" and type(v) == "table" then
            removeDefaults(tbl[k], v)
            if next(tbl[k]) == nil then
                tbl[k] = nil
            end
        elseif tbl[k] == v then
            tbl[k] = nil
        end
    end

    return tbl
end

function Addon:GetOrCreateSettings()
    local sets = _G[DB_KEY]

    if not sets then
        sets = {}

        _G[DB_KEY] = sets
    end

    return copyDefaults(sets, self:GetDefaultSettings())
end

function Addon:TrimSettings()
    local db = _G[DB_KEY]
    if db then
        removeDefaults(db, self:GetDefaultSettings())
    end
end

function Addon:GetDefaultSettings()
    return {
        updateDelay = TOOLTIP_UPDATE_TIME,

        petActions = true,

        flashAnimations = true,
        flashDuration = ATTACK_BUTTON_FLASH_TIME * 2,

        normal = { 1, 1, 1, 1, desaturate = false },
        oor = { 1, 0.3, 0.1, 1, desaturate = true },
        oom = { 0.1, 0.3, 1, 1, desaturate = true },
        unusable = { 0.4, 0.4, 0.4, 1, desaturate = false }
    }
end


function Addon:GetUpdateDelay()
    return self.sets.updateDelay
end

function Addon:GetFlashDuration()
    return self.sets.flashDuration
end

function Addon:HandlePetActions()
    return self.sets.petActions
end

function Addon:HandleAttackAnimations()
    return self.sets.flashAnimations
end

function Addon:GetColor(state)
    local color = self.sets[state]
    if color then
        return color[1], color[2], color[3], color[4], color.desaturate
    end
end

_G[AddonName] = Addon
