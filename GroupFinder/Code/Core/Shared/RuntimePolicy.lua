local _, GF = ...
local Lib = LibStub and LibStub:GetLibrary("LibGaicasAccessPolicy-1.0", true)
if Lib and (type(Lib.CODE_VERSION) ~= "number" or Lib.CODE_VERSION < 2) then Lib = nil end
local Policy = {}
GF.RuntimePolicy = Policy

function Policy:EvaluateCurrentPlayer()
    if not Lib then return "invalid", "missing-shared-policy" end
    return Lib:GetStatus("GroupFinder")
end

function Policy:GetStatus() return self:EvaluateCurrentPlayer() end
function Policy:IsAllowed() return self:GetStatus() == "allowed" end
function Policy:GetSummary()
    return Lib and Lib:GetSummary("GroupFinder") or {status = "invalid", reason = "missing-shared-policy"}
end

function Policy:Attach()
    if not Lib then return end
    Lib:RegisterAddon("GroupFinder", {
        title = GF.L and GF.L.ADDON_NAME or "魔兽集合石",
        icon = GF.ADDON_MENU_LOGO_TEXTURE or "Interface\\AddOns\\GroupFinder\\Art\\Logo\\GroupFinder.tga",
        outOfCombat = true,
        onReady = function()
            GF.RuntimeLifecycle:HandleEvent("PLAYER_LOGIN")
        end,
    })
end
