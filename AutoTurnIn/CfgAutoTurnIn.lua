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
			AutoTurnInTrackerQuickSwitch:SetChecked(LibStub("AceAddon-3.0"):GetAddon("AutoTurnIn").db.profile.enabled)
			hooksecurefunc(AutoTurnIn, "SetEnabled", function(self, enabled)
				AutoTurnInTrackerQuickSwitch:SetChecked(enabled);
			end)
		end
	end,
    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("AutoTurnIn"))
        end
    }
});

-- =============================================================================
-- 【taint 安全约定，勿破坏】
-- 绝不能把任何框体挂进暴雪的目标追踪器（ObjectiveTrackerFrame），也不能往它的
-- Lua 表里写字段（旧代码写过 ObjectiveTrackerFrame.BlocksFrame）。
--
-- 12.1.x 的目标追踪器每次排版（LayoutContents）都会调用 ShouldShowMawBuffs()，
-- 而它内部直接调用 C_UnitAuras.GetAuraDataByIndex("player", 1, "MAW")。
-- 一旦追踪器的执行被插件污染，这个调用就会反复抛出
--   GetAuraDataByIndex(): Auras cannot be accessed when secret while tainted by '...'
-- 排版在 LayoutContents 里中断，任务进度不再刷新（WoWUIBugs #882）。
--
-- 所以这里只把按钮挂在 UIParent 上，再用 SetPoint 锚到追踪器头部：
-- 锚定只是"我的框体跟随它"的单向关系，不写入追踪器、不在它的框体树里创建东西。
-- =============================================================================
local trackerFrame = ObjectiveTrackerFrame
local trackerAnchor = (trackerFrame and (trackerFrame.Header or trackerFrame)) or UIParent

local checkbox = CreateFrame("CheckButton", "AutoTurnInTrackerQuickSwitch", UIParent, "UICheckButtonTemplate");
checkbox:SetChecked(false)
checkbox:SetFrameStrata("MEDIUM")
checkbox:SetFrameLevel(10)
checkbox:SetClampedToScreen(true)
checkbox:RegisterForClicks("AnyUp")
checkbox:SetWidth(22);
checkbox:SetHeight(22);
if checkbox.text == nil then
	checkbox.text = checkbox:CreateFontString(nil, "ARTWORK");
	checkbox.text:SetFont(GameFontNormal:GetFont(), 16, "");
	checkbox.text:SetPoint("LEFT", checkbox, "RIGHT", 0, 0);
end
checkbox.text:SetText("自动交接")

local function PlaceQuickSwitch(anchor, offsetX, offsetY)
	checkbox:ClearAllPoints()
	if anchor == UIParent then
		-- 兜底：追踪器不存在时贴屏幕右上角，不要把按钮丢到屏幕右下角。
		checkbox:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -140)
	else
		checkbox:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", offsetX, offsetY)
	end
end

-- 快速开关相对追踪器头部的位置：X 越负越靠左，Y 越大越靠上（Y 每 +1 = 往上 1px）。
-- 标题行高 24px、按钮 22px：Y=0 按钮底边与标题行底边齐平，Y=2 正好填满标题行，Y=4 略高出标题行。
-- 想再微调只改下面这两个数。
local QUICK_SWITCH_X, QUICK_SWITCH_Y = -160, 4
PlaceQuickSwitch(trackerAnchor, QUICK_SWITCH_X, QUICK_SWITCH_Y);

-- 旧版按钮是追踪器的子框体，追踪器隐藏时按钮自动跟着隐藏。
-- 现在挂在 UIParent 上，需要自己跟随可见性：只读 IsVisible()，不写入追踪器。
if trackerFrame then
	checkbox:Hide()
	local function SyncQuickSwitchVisibility()
		local visible = trackerFrame:IsVisible()
		if issecretvalue and issecretvalue(visible) then
			-- 读不到就当作可见，避免把入口按钮永久藏起来
			visible = true
		end
		checkbox:SetShown(visible and true or false)
	end
	SyncQuickSwitchVisibility()
	local trackerWatcher = CreateFrame("Frame")
	checkbox.trackerWatcher = trackerWatcher
	local trackerPollElapsed = 0
	trackerWatcher:SetScript("OnUpdate", function(_, elapsed)
		trackerPollElapsed = trackerPollElapsed + elapsed
		if trackerPollElapsed < 0.5 then
			return
		end
		trackerPollElapsed = 0
		SyncQuickSwitchVisibility()
	end)
end

CoreDependCall("!KalielsTracker", function()
	checkbox.text:SetText("自")
	PlaceQuickSwitch(trackerAnchor, -125, QUICK_SWITCH_Y)
end)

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
CoreUIEnableTooltip(checkbox, "自动交接", "左键：开启/关闭自动交接任务\n右键：设置选项\n\n按住热键(默认SHIFT)点击NPC，则暂时停用或启用自动交接。")
