local IsAddOnLoaded = IsAddOnLoaded or C_AddOns.IsAddOnLoaded
U1RegisterAddon("AutoTurnIn", {
	title = "自动交接任务",
    defaultEnable = 1,
    tags = { TAG_MAPQUEST, },
	icon = [[Interface\AddOns\AutoTurnIn\icon]],
	desc = "说明``自动交接任务，并在任务奖励处直接显示物品售价(此功能来自Abin的QuestPrice)",
	nopic = 1,
	runBeforeLoad = function(info, name)
		local AutoTurnIn = AutoTurnIn;

		if AutoTurnIn then
			local _CinematickHooks = AutoTurnIn.CinematickHooks;

			function AutoTurnIn:CinematickHooks(...)
				local _Print = self.Print;
				self.Print = function() end
				local ret = { _CinematickHooks(self, ...) };
				self.Print = _Print;

				return unpack(ret);
			end

			local _DEPRECATED_CinematickHooks = AutoTurnIn.DEPRECATED_CinematickHooks;

			function AutoTurnIn:DEPRECATED_CinematickHooks(...)
				local _Print = self.Print;
				self.Print = function() end
				local ret = { _DEPRECATED_CinematickHooks(self, ...) };
				self.Print = _Print;

				return unpack(ret);
			end
		end
	end,

	toggle = function(name, info, enable, justload)

		if ( justload ) then
			local addon = LibStub("AceAddon-3.0", true) and LibStub("AceAddon-3.0"):GetAddon("AutoTurnIn", true)
			local profile = addon and addon.db and addon.db.profile

			if AutoTurnInTrackerQuickSwitch then
				AutoTurnInTrackerQuickSwitch:SetChecked(profile and profile.enabled or false)
			end

			if addon then
				hooksecurefunc(addon, "SetEnabled", function(self, enabled)

					if AutoTurnInTrackerQuickSwitch then
						AutoTurnInTrackerQuickSwitch:SetChecked(enabled and true or false)
					end
				end)
			end
		end
	end,

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("AutoTurnIn"))
        end
    },
    {
        text = LOCALE_zhCN and "已忽略的NPC" or "已忽略的NPC",
        callback = function(cfg, v, loading)
			local dialog = LibStub and LibStub("AceConfigDialog-3.0", true)

			if not dialog then
				return
			end

			-- 第一个参数必须是注册名，子页用后面的路径参数；"AutoTurnIn/ignored_npcs" 这种写法会被当成未注册的表名
			dialog:Open("AutoTurnIn", "ignored_npcs")
        end
    }
});

local QUICK_SWITCH_X, QUICK_SWITCH_Y = -140, -2
local QUICK_SWITCH_HINT = "自动交接\n左键：开关\n右键：设置\nShift+点NPC：临时关闭"

local checkbox = CreateFrame("CheckButton", "AutoTurnInTrackerQuickSwitch", UIParent, "UICheckButtonTemplate")
checkbox:Hide()
checkbox:SetSize(22, 22)
checkbox:SetFrameStrata("MEDIUM")
checkbox:SetFrameLevel(10)
checkbox:RegisterForClicks("AnyUp")
checkbox:SetChecked(false)

if not checkbox.text then
	checkbox.text = checkbox:CreateFontString(nil, "ARTWORK")
	checkbox.text:SetFont(GameFontNormal:GetFont(), 16, "")
	checkbox.text:SetPoint("RIGHT", checkbox, "LEFT", -2, 0)
	checkbox.text:SetJustifyH("RIGHT")
end

checkbox.text:SetText("自动交接")

local function IsCfgVisible()
	return checkbox.cfgVisible ~= false
end

local function IsTrackerShown()
	local anchorFrame = checkbox.anchorFrame

	if not anchorFrame then
		return false
	end

	local shown = anchorFrame:IsShown()

	if issecretvalue and issecretvalue(shown) then
		return true
	end

	return shown and true or false
end

local function ApplyQuickSwitchVisibility()
	checkbox:SetShown(checkbox.anchored and IsCfgVisible() and IsTrackerShown())
end

function checkbox:SetCfgVisible(show)
	self.cfgVisible = show and true or false
	ApplyQuickSwitchVisibility()
end

-- 位置只靠锚点跟着追踪器标题栏走：不再每 0.5 秒读暴雪框体的 GetLeft/GetRight/GetBottom
-- 再换算成 UIParent 绝对坐标重设一遍，也不加 SetClampedToScreen（屏幕钳制会让引擎
-- 反复回头改自己的锚点）。框体一动、一显一隐，锚点和 OnShow/OnHide 钩子自己就跟上了
local function AnchorQuickSwitch()

	if checkbox.anchored then
		return true
	end

	local trackerFrame = _G.ObjectiveTrackerFrame

	if not trackerFrame then
		return false
	end

	local header = trackerFrame.Header
	local anchorFrame = (header and header.MinimizeButton) or header or trackerFrame
	local anchorTo = header or trackerFrame

	checkbox:ClearAllPoints()

	if header then
		checkbox:SetPoint("BOTTOMRIGHT", anchorFrame, "BOTTOMLEFT", QUICK_SWITCH_X, QUICK_SWITCH_Y)
	else
		checkbox:SetPoint("TOPRIGHT", anchorFrame, "TOPLEFT", -8, -8)
	end

	checkbox.anchorFrame = anchorTo
	checkbox.anchored = true

	anchorTo:HookScript("OnShow", ApplyQuickSwitchVisibility)
	anchorTo:HookScript("OnHide", function()
		checkbox:Hide()
	end)

	ApplyQuickSwitchVisibility()

	return true
end

local function ResolveCfgVisible()

	if checkbox.cfgVisible ~= nil then
		return
	end

	if not U1GetCfgValue then
		return
	end

	local ok, v = pcall(U1GetCfgValue, "!!!163UI!!!", "showTrackerButton", true)

	if ok and v ~= nil then
		checkbox.cfgVisible = (v ~= false)
	end
end

-- 只挂事件、不做每帧/每半秒轮询：标题栏一显一隐有 OnShow/OnHide 钩子兜着，
-- 这里再用任务事件补一次，防止登录时追踪器本来没显示、后来才出来的情况
local quickSwitchWatcher = CreateFrame("Frame")
quickSwitchWatcher:RegisterEvent("ADDON_LOADED")
quickSwitchWatcher:RegisterEvent("PLAYER_LOGIN")
quickSwitchWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
quickSwitchWatcher:RegisterEvent("QUEST_LOG_UPDATE")
quickSwitchWatcher:SetScript("OnEvent", function()
	ResolveCfgVisible()

	if AnchorQuickSwitch() then
		ApplyQuickSwitchVisibility()
	end
end)

ResolveCfgVisible()
AnchorQuickSwitch()

checkbox:SetScript("OnClick", function(self, button)
	if( not IsAddOnLoaded("AutoTurnIn") ) then U1LoadAddOn("AutoTurnIn") end
	if( not IsAddOnLoaded("AutoTurnIn") ) then U1Message("请安装AutoTurnIn插件") return end

	if(button == "RightButton") then
		local categoryID = U1GetSettingCategoryIDByName("AutoTurnIn")

		if categoryID then
			Settings.OpenToCategory(categoryID)
		else
			local dialog = LibStub and LibStub("AceConfigDialog-3.0", true)

			if dialog then
				dialog:Open("AutoTurnIn")
			end
		end

		self:SetChecked(not self:GetChecked())
	else
		if( self:GetChecked() ) then
			AutoTurnIn:SetEnabled(true)
		else
			AutoTurnIn:SetEnabled(false)
		end
	end
end);

checkbox:EnableMouse(true)
checkbox:SetScript("OnEnter", function(self)

	if AutoTurnIn and AutoTurnIn.ShowHintTooltip then
		AutoTurnIn:ShowHintTooltip(self, QUICK_SWITCH_HINT, "BELOW")
	end
end)

checkbox:SetScript("OnLeave", function()

	if AutoTurnIn and AutoTurnIn.HideHintTooltip then
		AutoTurnIn:HideHintTooltip()
	end
end)

CoreDependCall("!KalielsTracker", function()
	checkbox.text:SetText("自")
end)
