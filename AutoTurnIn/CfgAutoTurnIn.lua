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
			-- AutoTurnIn 可能还没载入（163UI 是按需加载的），这里一律做空值保护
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
    }
});

-- 【taint 安全约定，勿破坏】
-- 绝不能把任何框体挂进暴雪的目标追踪器（ObjectiveTrackerFrame），也不能往它的
-- Lua 表里写字段（旧代码写过 ObjectiveTrackerFrame.BlocksFrame）。

-- 12.1.x 的目标追踪器每次排版（LayoutContents）都会调用 ShouldShowMawBuffs()，
-- 而它内部直接调用 C_UnitAuras.GetAuraDataByIndex("player", 1, "MAW")。
-- 一旦追踪器的执行被插件污染，这个调用就会反复抛出

-- 排版在 LayoutContents 里中断，任务进度不再刷新（WoWUIBugs #882）。

-- 所以这里对追踪器只做「纯读」：不去锚它的框体，也不读它的 Lua 表去写东西，
-- 而是读它头部框体的右下角坐标，换算成 UIParent 的锚点坐标后把按钮锚在 UIParent 上。
-- 引擎里不存在「追踪器 -> 我的按钮」这条锚点依赖（12.1 里以追踪器框体为锚点同样算
-- 修改事件宿主），按钮也不是它的子框体。

-- 追踪器不一定在本文件加载时就建好了（暴雪模块是按需载入的），所以每次现取。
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
	-- 文字放在按钮左边：整个"自动交接 ▢"从折叠按钮往左排，不会顶到屏幕外
	checkbox.text:SetPoint("RIGHT", checkbox, "LEFT", -2, 0);
	checkbox.text:SetJustifyH("RIGHT");
end
checkbox.text:SetText("自动交接")

-- 位置以标题行右侧的"折叠按钮"左边缘为基准，整个"自动交接 ▢"按下面的 X 往左排。
--   QUICK_SWITCH_X：负值＝往左。折成像素算：折叠按钮左边缘约在标题栏右边缘左边 22px，
--                   所以 -140 ≈ 离标题栏右边缘 160px，基本就是旧版那个位置的观感。
--                    想更靠左就继续减（-190、-240…），别小于 -(标题栏宽度) 就不会出屏幕。
--   QUICK_SWITCH_Y：相对标题行底边的上移量（标题行高 24px、按钮 22px，4 ≈ 正好填满标题行）。
local QUICK_SWITCH_X, QUICK_SWITCH_Y = -140, 4

-- 追踪器还没建好、或者坐标读不到（secret）时的兜底位置：屏幕右上角。
local FALLBACK_X, FALLBACK_Y = -20, -140

-- 把"物理像素"坐标换算成 UIParent 的锚点坐标。
-- 注意：GetLeft/GetBottom 返回的是各自缩放下的坐标，必须先用各自的 effectiveScale 乘回
-- 物理像素再换算；少乘这一步，追踪器一旦不是 1 倍缩放（整体缩放/编辑模式缩放）就整体错位。
local function ToUIParentCoords(physicalX, physicalY)
	local scale = UIParent:GetEffectiveScale()
	local uiLeft, uiBottom = UIParent:GetLeft(), UIParent:GetBottom()
	if not (IsReadableNumber(scale) and scale > 0 and IsReadableNumber(uiLeft) and IsReadableNumber(uiBottom)) then
		return nil
	end
	return (physicalX - uiLeft * scale) / scale, (physicalY - uiBottom * scale) / scale
end

-- 只读追踪器标题行（优先用它右侧的折叠按钮）的位置，统一换算成物理像素返回：
--   anchorLeft   = 折叠按钮左边缘（拿不到就退回标题行右边缘，并扣掉按钮宽度）
--   anchorBottom = 标题行底边
-- 全程只读：不锚它的框体、不写它的 Lua 表、不把按钮挂进追踪器（见文件头 12.1.x 污染说明）。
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
			anchorLeft = anchorLeft - 22   -- 没有折叠按钮时，留出它原本占的那一格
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
		-- left/bottom 已是物理像素；QUICK_SWITCH_X / QUICK_SWITCH_Y 是追踪器自己的缩放单位，乘 scale 才是物理像素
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

-- 追踪器排版后位置/宽度会变，跟随它挪按钮。只有坐标真的变了（>0.5px）才重设锚点，
-- 避免每 0.5 秒无意义地写一次我们自己的框体。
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

-- 旧版按钮是追踪器的子框体，追踪器隐藏时按钮自动跟着隐藏。
-- 现在挂在 UIParent 上，需要自己跟随可见性：只读 IsVisible()，不写入追踪器。

-- 用户总闸：!!!163UI!!! 的“显示任务通报和自动交接”(showTrackerButton)。
-- 那个选项只发一次 Hide()/Show()，而下面的轮询每 0.5 秒会重新 SetShown，
-- 所以用户设置必须做成轮询也遵守的条件，否则隐藏结果立刻被覆盖回去。
-- 初值置为未知（SavedVariables 可能还没读进来），首次用到时再惰性读取。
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
	-- 读不到就当作开启，避免把入口按钮永久藏起来
	return true
end

local function SyncQuickSwitchVisibility()
	if not ResolveCfgVisible() then
		-- 用户在 !!!163UI!!! 设置里关掉了：不论追踪器是否可见都不显示
		if checkbox:IsShown() then checkbox:Hide() end
		return
	end
	local trackerFrame = GetTrackerFrame()
	if not trackerFrame then
		checkbox:SetShown(true)
		return
	end
	-- 只读 IsVisible()，12.1.x 里这个返回值可能是 secret 值，读不到就按"可见"处理。
	-- 这里不做任何写入，也不会触发追踪器排版。
	local visible = trackerFrame:IsVisible()
	if issecretvalue and issecretvalue(visible) then
		-- 读不到就当作可见，避免把入口按钮永久藏起来
		visible = true
	end
	checkbox:SetShown(visible and true or false)
end

-- 供 !!!163UI!!! 的配置回调调用：写入总闸并立刻同步
function checkbox:SetCfgVisible(show)
	self.cfgVisible = show and true or false
	SyncQuickSwitchVisibility()
end

-- 追踪器排版后位置/宽度会变，跟着它挪按钮。始终建轮询：追踪器可能比本文件晚建好。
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

-- 首次同步：即使追踪器还没建（GetTrackerFrame() 为 nil），也要先把用户设置应用上
SyncQuickSwitchVisibility()

CoreDependCall("!KalielsTracker", function()
	checkbox.text:SetText("自")
	-- KalielsTracker 的标题行同样有 MinimizeButton，基准点一致，直接重排即可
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

-- 【不要再用 163UI 的 CoreUIEnableTooltip】
-- 它的实现是 CoreUIShowTooltip 里的 GameTooltip:SetOwner(self)，而传进去的 self 是我们
-- 在 AutoTurnIn 里创建的按钮（带插件写入的脚本，属于被污染对象），这会把全游戏共用的
-- GameTooltip 记成 tainted by 'AutoTurnIn'。之后暴雪拿这个 GameTooltip 给地图兴趣点挂
-- UIWidget 时，widget 里的 secret 值一参与算术就抛

-- 所以这里改成我们自己的私有提示框（AutoTurnIn:ShowHintTooltip，不碰 GameTooltip）。

local QUICK_SWITCH_HINT = "自动交接\n左键：开启/关闭自动交接任务\n右键：设置选项\n\n按住热键(默认SHIFT)点击NPC，则暂时停用或启用自动交接。"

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
