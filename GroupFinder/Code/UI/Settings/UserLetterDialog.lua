local _, GF = ...

GF.UserLetterDialog = {}
local Dialog = GF.UserLetterDialog

function Dialog:Hide()
	if self.frame then self.frame:Hide() end
end

function Dialog:RefreshLocale()
	if self.frame then
		GF.UsageGuideDialog:RefreshUserLetterFrame(self.frame)
	end
end

function Dialog:Show()
	if GF.EnsureBlizzardAddons and not GF.EnsureBlizzardAddons() then return false end
	local about = GF.UsageGuideDialog
	if not about or not about.CreateUserLetterFrame then return false end
	local f = self.frame
	if not f then
		f = about:CreateUserLetterFrame(function() self:Hide() end)
		self.frame = f
		f.readButton:SetScript("OnClick", function()
			if GF.UserLetter:MarkRead() then self:Hide() end
		end)
		f:HookScript("OnShow", function()
			if not self._shown then
				self._shown = true
				GF.GFUI.PlayUISound("open")
			end
		end)
		f:HookScript("OnHide", function()
			if self._shown then
				self._shown = nil
				GF.GFUI.PlayUISound("close")
			end
			if GF.GFUI.CancelSmoothWheelScrolling then
				GF.GFUI.CancelSmoothWheelScrolling(f.noticeScroll)
			end
		end)
	end
	if f:IsShown() then
		if f.letterMotion:IsClosing() then f.letterMotion:Open(false) end
		GF.GFUI.RaiseFrame(f)
		return true
	end
	about:RefreshUserLetterFrame(f)
	if GF.GFUI.CancelSmoothWheelScrolling then
		GF.GFUI.CancelSmoothWheelScrolling(f.noticeScroll)
	end
	f.noticeScroll:SetVerticalScroll(0)
	GF.GFUI.CenterOnUIParent(f, 0)
	GF.GFUI.SuppressNextPopupOpenAnimation(f)
	f:Show()
	GF.GFUI.RaiseFrame(f)
	f.letterMotion:Open(true)
	return true
end
