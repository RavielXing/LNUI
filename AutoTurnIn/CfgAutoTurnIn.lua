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

local function GetTrackerFrame()
	return _G.ObjectiveTrackerFrame
end

local function IsReadableNumber(value)
	return not (issecretvalue and issecretvalue(value)) and type(value) == "number"
end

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
	checkbox.text:SetPoint("RIGHT", checkbox, "LEFT", -2, 0);
	checkbox.text:SetJustifyH("RIGHT");
end

checkbox.text:SetText("自动交接")
local QUICK_SWITCH_X, QUICK_SWITCH_Y = -140, 4
local FALLBACK_X, FALLBACK_Y = -20, -140

local function ToUIParentCoords(physicalX, physicalY)
	local scale = UIParent:GetEffectiveScale()
	local uiLeft, uiBottom = UIParent:GetLeft(), UIParent:GetBottom()

	if not (IsReadableNumber(scale) and scale > 0 and IsReadableNumber(uiLeft) and IsReadableNumber(uiBottom)) then
		return nil
	end

	return (physicalX - uiLeft * scale) / scale, (physicalY - uiBottom * scale) / scale
end

local function GetHeaderAnchor()
	local trackerFrame = GetTrackerFrame()

	if not trackerFrame then
		return nil
	end

	local header = trackerFrame.Header or trackerFrame

	if not header then
		return nil
	end

	local scale = header:GetEffectiveScale()

	if not IsReadableNumber(scale) or scale <= 0 then
		return nil
	end

	local anchorLeft
	local minimizeButton = header.MinimizeButton

	if minimizeButton and minimizeButton.GetLeft then
		anchorLeft = minimizeButton:GetLeft()
	end

	if not IsReadableNumber(anchorLeft) then
		anchorLeft = header:GetRight()

		if IsReadableNumber(anchorLeft) then
			anchorLeft = anchorLeft - 22
		end
	end

	local anchorBottom = header:GetBottom()

	if not (IsReadableNumber(anchorLeft) and IsReadableNumber(anchorBottom)) then
		return nil
	end

	return anchorLeft * scale, anchorBottom * scale, scale
end

local function PlaceQuickSwitch()
	checkbox:ClearAllPoints()
	local left, bottom, scale = GetHeaderAnchor()

	if left then
		local x, y = ToUIParentCoords(left + QUICK_SWITCH_X * scale, bottom + QUICK_SWITCH_Y * scale)

		if x then
			checkbox:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", x, y)
			checkbox.lastX, checkbox.lastY = x, y

			return true
		end
	end

	checkbox:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", FALLBACK_X, FALLBACK_Y)
	checkbox.lastX, checkbox.lastY = nil, nil

	return false
end

local function FollowTrackerPosition()

	if not checkbox:IsShown() then
		return
	end

	local left, bottom, scale = GetHeaderAnchor()

	if not left then
		return
	end

	local x, y = ToUIParentCoords(left + QUICK_SWITCH_X * scale, bottom + QUICK_SWITCH_Y * scale)

	if not x then
		return
	end

	if checkbox.lastX and math.abs(x - checkbox.lastX) < 0.5 and math.abs(y - checkbox.lastY) < 0.5 then
		return
	end

	checkbox:ClearAllPoints()
	checkbox:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", x, y)
	checkbox.lastX, checkbox.lastY = x, y
end

PlaceQuickSwitch();
checkbox.cfgVisible = nil

local function ResolveCfgVisible()
	if checkbox.cfgVisible ~= nil then return checkbox.cfgVisible end

	if U1GetCfgValue then
		local ok, v, cfg = pcall(U1GetCfgValue, "!!!163UI!!!", "showTrackerButton", true)

		if ok and cfg then
			checkbox.cfgVisible = (v ~= false)

			return checkbox.cfgVisible
		end
	end

	return true
end

local function SyncQuickSwitchVisibility()

	if not ResolveCfgVisible() then
		if checkbox:IsShown() then checkbox:Hide() end

		return
	end

	local trackerFrame = GetTrackerFrame()

	if not trackerFrame then
		checkbox:SetShown(true)

		return
	end

	local visible = trackerFrame:IsVisible()

	if issecretvalue and issecretvalue(visible) then
		visible = true
	end

	checkbox:SetShown(visible and true or false)
end

function checkbox:SetCfgVisible(show)
	self.cfgVisible = show and true or false
	SyncQuickSwitchVisibility()
end

checkbox.trackerWatcher = CreateFrame("Frame")
local trackerPollElapsed = 0
checkbox.trackerWatcher:SetScript("OnUpdate", function(_, elapsed)
	trackerPollElapsed = trackerPollElapsed + elapsed

	if trackerPollElapsed < 0.5 then
		return
	end

	trackerPollElapsed = 0
	SyncQuickSwitchVisibility()

	if checkbox:IsShown() then
		FollowTrackerPosition()
	end
end)

SyncQuickSwitchVisibility()
CoreDependCall("!KalielsTracker", function()
	checkbox.text:SetText("自")
	PlaceQuickSwitch()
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

local QUICK_SWITCH_HINT = "自动交接\n左键：开关\n右键：设置\nShift+点NPC：临时关闭"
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
