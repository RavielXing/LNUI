local _, Addon = ...
local Style = {}
Style.STRATA = 'DIALOG'
Style.HIDDEN_STRATA_LEVELS = { BACKGROUND = 0, LOW = 200, MEDIUM = 400, HIGH = 600 }
Style.SHOWN_STRATA_LEVELS = { BACKGROUND = 1000, LOW = 2000, MEDIUM = 3000, HIGH = 4000 }
Style.RAISED_LEVEL = 5000
Style.SNAP_LEVEL = Style.RAISED_LEVEL + 1

function Style:GetBaseFrameLevel(barSnapshot)
    local strataLevels = barSnapshot.shown and self.SHOWN_STRATA_LEVELS or self.HIDDEN_STRATA_LEVELS

    return strataLevels[barSnapshot.strata] + barSnapshot.level
end

Addon.Style = Style
