local _, Addon = ...
local BackdropMixin = {}

function BackdropMixin:FadeIn()

    if self:IsShown() and not self.FadeOutAnim:IsPlaying() then
        return
    end

    self.FadeOutAnim:Stop()
    self:Show()
    self.FadeInAnim:Play()
end

function BackdropMixin:FadeOut()

    if not self:IsShown() or self.FadeOutAnim:IsPlaying() then
        return
    end

    self.FadeInAnim:Stop()
    self.FadeOutAnim:Play()
end

Addon.BackdropMixin = BackdropMixin
DominosConfigModeBackdropMixin = BackdropMixin
