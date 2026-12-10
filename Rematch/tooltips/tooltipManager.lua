local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.tooltipManager = {}
local tooltipInfo = {}

function rematch.tooltipManager:AddBehavior(tooltip)
    tooltipInfo[tooltip] = {
        oldShow = tooltip.Show,
        oldHide = tooltip.Hide,
        timer = function(self)
            tooltipInfo[tooltip].oldShow(tooltip)
        end,
    }
    tooltip.Show = function(self,now)
        local timer = tooltipInfo[self].timer

        if rematch.timer:IsRunning(timer) then
            rematch.timer:Stop(timer)
        end

        if now then
            tooltipInfo[self].oldShow(self)
            self.fadeWait = C.TOOLTIP_FADE_WAIT
            self.fadeAlpha = C.TOOLTIP_FADE_ALPHA
        elseif settings.TooltipBehavior==C.MOUSE_SPEED_SLOW then
            rematch.timer:Start(C.CARD_MANAGER_DELAY_SLOW,timer)
        elseif settings.TooltipBehavior==C.MOUSE_SPEED_NORMAL then
            rematch.timer:Start(C.CARD_MANAGER_DELAY_NORMAL,timer)
        else
            tooltipInfo[self].oldShow(self)
        end

        self:SetAlpha(1)

        if self.RedBorder then
            self.RedBorder:SetShown(now and true or false)
        end
    end

    tooltip.Hide = function(self)
        local timer = tooltipInfo[self].timer

        if rematch.timer:IsRunning(timer) then
            rematch.timer:Stop(timer)
        end

        tooltipInfo[self].oldHide(self)
        self:SetScript("OnUpdate",nil)

        if self.RedBorder then
            self.RedBorder:Hide()
        end
    end
end
