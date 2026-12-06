












local _, addon = ...
local C = addon.Constants
local MCE = LibStub("AceAddon-3.0"):GetAddon(C.Addon.AceName)
local Adapter = MCE:NewModule("ShackledAdapter")

local type = type
local GetParentSafe = addon.GetParentSafe

local CATEGORY = C.Categories
local SHACKLED = C.Adapter.Shackled

local Registry







local function GetShackledIcon(cooldown)
    local icon = GetParentSafe(cooldown)
    if not icon then return nil end

    local bar = GetParentSafe(icon)
    if not bar or MCE:GetFrameName(bar) ~= SHACKLED.BarFrameName then
        return nil
    end

    return icon
end





function Adapter:OnEnable()
    Registry = MCE:GetModule("TargetRegistry")
    Registry:RegisterAdapter(CATEGORY.Shackled, self)
end




function Adapter:Rebuild()
    if not MCE:IsShackledAvailable() then return end

    local bar = _G[SHACKLED.BarFrameName]
    if not bar or MCE:IsForbidden(bar) or type(bar.GetChildren) ~= "function" then
        return
    end

    local children = { bar:GetChildren() }
    for i = 1, #children do
        local icon = children[i]
        local cooldown = icon and MCE:SafeTableGet(icon, "cd")
        if MCE:CanUseFrameAsTableKey(cooldown) then
            Registry:Register(cooldown, CATEGORY.Shackled)
        end
    end
end

function Adapter:TryClaim(cooldown)
    if not MCE:IsShackledAvailable() or not MCE:CanUseFrameAsTableKey(cooldown) then
        return nil
    end

    if not GetShackledIcon(cooldown) then return nil end

    return CATEGORY.Shackled
end





function Adapter:ResolveDurationText(cooldown)
    local icon = GetShackledIcon(cooldown)
    if not icon then return nil end

    local timeText = MCE:SafeTableGet(icon, "timeText")
    if type(MCE:SafeTableGet(timeText, "SetText")) ~= "function" then
        return nil
    end

    return timeText
end
