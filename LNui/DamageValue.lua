U1PLUG["DamageValue"] = function()
--by:简繁,伤害统计始终简化数值

local NumberData = {
	config = CreateAbbreviateConfig({
		{
			breakpoint = 1e10,--123.46亿
			abbreviation = LOCALE_zhCN and "亿" or "億",
			significandDivisor = 1e6,
			fractionDivisor = 100,
			abbreviationIsGlobal = false
		},
		{
			breakpoint = 1e9,--12.35亿
			abbreviation = LOCALE_zhCN and "亿" or "億",
			significandDivisor = 1e6,
			fractionDivisor = 100,
			abbreviationIsGlobal = false
		},
		{
			breakpoint = 1e8,--1.23亿
			abbreviation = LOCALE_zhCN and "亿" or "億",
			significandDivisor = 1e6,
			fractionDivisor = 100,
			abbreviationIsGlobal = false
		},
		{
			breakpoint = 1e6,--123.46万
			abbreviation = LOCALE_zhCN and "万" or "萬",
			significandDivisor = 1e2,
			fractionDivisor = 100,
			abbreviationIsGlobal = false
		},
		{
			breakpoint = 1e4,--1.23万
			abbreviation = LOCALE_zhCN and "万" or "萬",
			significandDivisor = 1e2,
			fractionDivisor = 100,
			abbreviationIsGlobal = false
		},
		{
			breakpoint = 1,
			abbreviation = "",
			significandDivisor = 1,
			fractionDivisor = 1,
			abbreviationIsGlobal = false
		},
	}),
}

local METER_KEY = "meter"
local VALUE_FONT_SIZE, VALUE_FONT_FLAGS = 13, "OUTLINE"

-- 公共小工具

local function IsCombat()
	return InCombatLockdown and InCombatLockdown() or false
end

local function Abbrev(value)
	local ok, text = pcall(AbbreviateNumbers, value or 0, NumberData)
	if ok then
		return text
	end
	return nil
end

-- 1. 数值文本接管

local function GetMainValue(entry)
	if entry.valuePerSecond and entry:ShowsValuePerSecondAsPrimary() then
		return entry.valuePerSecond
	end

	if entry.value then
		return entry.value
	end

	return 0
end

local function GetParentheticalValue(entry)
	if entry.value and entry:ShowsValuePerSecondAsPrimary() then
		return entry.value
	end

	if entry.valuePerSecond then
		return entry.valuePerSecond
	end

	return 0
end

local function GetEntryValueText(value, parentheticalValue)
	local mainText = Abbrev(value)
	if not mainText then return nil end
	if parentheticalValue and DAMAGE_METER_ENTRY_FORMAT_COMPACT then
		return DAMAGE_METER_ENTRY_FORMAT_COMPACT:format(mainText, Abbrev(parentheticalValue) or mainText)
	elseif DAMAGE_METER_ENTRY_FORMAT_MINIMAL then
		return DAMAGE_METER_ENTRY_FORMAT_MINIMAL:format(mainText)
	end
	return nil
end

local formattersByType
local function BuildFormatters()
	if formattersByType then return formattersByType end
	local numbers = Enum and Enum.DamageMeterNumbers
	if not numbers then return nil end
	formattersByType = {
		[numbers.Minimal] = function(entry) return GetEntryValueText(GetMainValue(entry)) end,
		[numbers.Compact] = function(entry) return GetEntryValueText(GetMainValue(entry), GetParentheticalValue(entry)) end,
		[numbers.Complete] = function() return nil end,
	}
	return formattersByType
end

local function GetValueText(entry)
	local formatters = BuildFormatters()
	if not formatters then return nil end
	local formatter = formatters[entry:GetNumberDisplayType()]
	if not formatter then return nil end
	return formatter(entry)
end

local function IsFontString(obj)
	if not obj then return false end
	local ok, objectType = pcall(function() return obj:GetObjectType() end)
	return ok and objectType == "FontString"
end

local function ResolveValueFontString(entry)
	if entry.GetValue then
		local ok, obj = pcall(entry.GetValue, entry)
		if ok and IsFontString(obj) then return obj end
	end
	local keys = { "ValueText", "Value", "valueText" }
	for i = 1, #keys do
		local obj = entry[keys[i]]
		if IsFontString(obj) then return obj end
	end
	return nil
end

local function PrepareEntry(entry)
	local ctx = entry.U1DamageValueCtx
	if not ctx then
		ctx = { tries = 0, font = false }
		entry.U1DamageValueCtx = ctx
	end
	if ctx.fs or ctx.giveUp then return ctx end

	ctx.tries = ctx.tries + 1
	local fs = ResolveValueFontString(entry)
	if fs then
		ctx.fs = fs
		ctx.font = pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, VALUE_FONT_SIZE, VALUE_FONT_FLAGS) and true or false
	elseif ctx.tries >= 3 then
		ctx.giveUp = true
	end
	return ctx
end

local function RenderEntry(entry)
	local ctx = PrepareEntry(entry)
	local fs = ctx.fs
	if not fs then return end

	local numbers = Enum and Enum.DamageMeterNumbers
	if numbers and entry:GetNumberDisplayType() == numbers.Complete then
		return
	end

	local text = GetValueText(entry)
	if not text then return end

	fs:SetText(text)

	if not ctx.font then
		ctx.font = pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, VALUE_FONT_SIZE, VALUE_FONT_FLAGS) and true or false
	end
end

local entryHooked = false

local function HookEntry(entry)
	if entry.U1DamageValueHooked then return end
	if not entry.UpdateValue then return end
	local ok = pcall(hooksecurefunc, entry, "UpdateValue", function(bar)
		RenderEntry(bar)
	end)
	entry.U1DamageValueHooked = ok and true or nil
end

local function InstallEntryHook()
	if entryHooked then return end
	local mixin = _G.DamageMeterEntryMixin
	if not mixin or not mixin.Init then return end
	local ok = pcall(hooksecurefunc, mixin, "Init", function(self)
		pcall(HookEntry, self)
	end)
	if ok then entryHooked = true end
end

-- 2. 位置 / 尺寸
--    位置：交给暴雪"编辑模式"数据。原生伤害统计主窗口(DamageMeter 帧)继承
--          EditModeDamageMeterSystemTemplate，它的位置权威来自 Edit Mode 布局，
--          不是 SavedVariables。所以普通拖动结束后，我们走和编辑模式拖动
--          完全相同的链路(OnSystemPositionChange + C_EditMode.SaveLayouts)，
--          把锚点写进 edit-mode-cache，退出游戏/删 WTF 记录都不会丢位置。
--    尺寸：编辑模式不负责尺寸，仍由本插件记 (w/h)。
--    所有框架动作只在脱战执行，战斗中一律挂起。

local pendingContainers = {}
local pendingSetup = false

local function IsEditModeOpen()
	local f = _G.EditModeManagerFrame
	return f and f:IsShown() or false
end

local function GetSaveTable()
	local db = _G.DamageMeterPerCharacterSettings
	if type(db) ~= "table" then return nil end
	if type(db.U1WindowPosV2) ~= "table" then db.U1WindowPosV2 = {} end
	return db.U1WindowPosV2
end

local function BuildPos(frame)
	local pos = { points = {} }
	local w, h = frame:GetSize()
	pos.w, pos.h = w, h
	for i = 1, frame:GetNumPoints() do
		local point, relTo, relPoint, x, y = frame:GetPoint(i)
		local rel
		if relTo == frame then
			rel = false
		elseif relTo and relTo.GetName then
			rel = relTo:GetName()
		end
		pos.points[i] = {
			point = point,
			rel = rel,
			relPoint = relPoint,
			x = x,
			y = y,
		}
	end
	return pos
end

local function AnchorPoints(frame, points)
	for _, p in ipairs(points) do
		local target
		if p.rel == false then
			target = frame
		elseif p.rel then
			target = _G[p.rel]
		end
		if p.relPoint then
			frame:SetPoint(p.point, target or UIParent, p.relPoint, p.x or 0, p.y or 0)
		else
			frame:SetPoint(p.point, p.x or 0, p.y or 0)
		end
	end
end

local function SetPos(frame, pos)
	if not pos or not pos.points or #pos.points == 0 then return end
	if IsCombat() then
		pendingContainers[frame] = true
		return
	end
	-- 只用一个锚点还原位置，尺寸单独给：
	-- 记录里若残留第二个锚点(右下角)，会把窗口拽回旧坐标，这里一律只取第一个
	local first = pos.points[1]
	-- 先留一份当前锚点：万一设点失败，恢复原样，绝不能让窗口变成"无锚点"(会被丢到左上角)
	local backup = BuildPos(frame).points

	frame.U1ApplyingPos = true
	local ok = pcall(function()
		frame:ClearAllPoints()
		if pos.w and pos.h then frame:SetSize(pos.w, pos.h) end
		AnchorPoints(frame, { first })
	end)
	if (not ok or frame:GetNumPoints() == 0) and #backup > 0 then
		pcall(function()
			frame:ClearAllPoints()
			AnchorPoints(frame, backup)
		end)
	end
	frame.U1ApplyingPos = nil
end

-- 用 securecall 调暴雪自己的方法：既拿得到它需要的东西，也不会把
-- EditModeManagerFrame 连带污染(taint)，进而影响它之后移动动作条等受保护框架。
local function SecureCall(func, ...)
	if not func then return false end
	if _G.securecall then
		local ok = pcall(securecall, func, ...)
		if ok then return true end
	end
	return (pcall(func, ...))
end

-- 把窗口当前锚点写进暴雪"编辑模式"的布局数据并立即落盘。
-- 这正是编辑模式拖动结束时走的链路：

--   -> EditModeManagerFrame:UpdateSystemAnchorInfo(写入 systemInfo.anchorInfo)

-- 所以普通拖动和编辑模式拖动写的是同一份数据，删掉 SavedVariables 也不会丢位置。
local function SavePositionToEditMode(container)
	local manager = _G.EditModeManagerFrame
	if not (manager and container and container.system and container.OnSystemPositionChange) then return false end
	if not (_G.C_EditMode and C_EditMode.SaveLayouts and manager.layoutInfo) then return false end

	-- 预设布局(Preset)下暴雪自己都不保存——它的 SaveLayoutChanges 会弹"新建布局"对话框，
	-- 因为写进预设布局的改动只存在内存里，重载就被丢掉。遇到这种情况别假装成功，
	-- 直接返回 false，让调用方保留本插件自建的坐标记录（至少重载、重进游戏还在原位）。
	if manager.IsActiveLayoutPreset then
		local isPreset
		pcall(function() isPreset = manager:IsActiveLayoutPreset() end)
		if isPreset then return false end
	end

	if not SecureCall(container.OnSystemPositionChange, container) then return false end
	-- 走暴雪"编辑模式保存"按钮用的同一个入口：

	--     -> PrepareSystemsForSave()(断开吸附/把锚点落成 UIParent 相对锚点)

	--     -> 触发 EditMode.SavedLayouts 事件
	-- 之前只调 C_EditMode.SaveLayouts，少了 PrepareSystemsForSave 和那个事件，
	-- 数据在本机内存里变了、但没真正按"已保存的布局"落盘，重载就回到旧位置。
	local saved = manager.SaveLayouts and SecureCall(manager.SaveLayouts, manager) or false
	if not saved then
		if not pcall(C_EditMode.SaveLayouts, manager.layoutInfo) then return false end
		if manager.ClearActiveChangesFlags then
			SecureCall(manager.ClearActiveChangesFlags, manager)
		end
	end

	-- 回读校验：布局里确实有这个系统的锚点，且和窗口当前位置一致
	-- （避免布局里没有该系统 / 写盘失败时误判成功，把自建记录丢掉）
	local info
	pcall(function()
		info = manager:GetActiveLayoutSystemInfo(container.system, container.systemIndex)
	end)
	local anchor = info and info.anchorInfo
	if not anchor then return false end

	local point, _, _, x, y = container:GetPoint(1)
	if not point or anchor.point ~= point then return false end
	local scale = container:GetScale() or 1
	if math.abs((anchor.offsetX or 0) - (x or 0) * scale) > 1.5 then return false end
	if math.abs((anchor.offsetY or 0) - (y or 0) * scale) > 1.5 then return false end
	return true
end

-- 修复历史遗留：之前"记住尺寸"的尝试往编辑模式数据里写过第二个锚点(anchorInfo2)。
-- 只要它还在，拖动时只有第一个锚点会更新，右下角那个锚点仍指着旧坐标，
-- 于是重载 / 重进游戏后，窗口被这对锚点拽回拖动之前的位置。
-- 这里把它彻底清掉：布局数据里删掉 anchorInfo2，窗口本身也恢复成"单锚点 + 当前尺寸"。
local function CollapseSecondAnchor(container)
	local manager = _G.EditModeManagerFrame
	if not (manager and container and container.system) then return false end
	if IsCombat() then return false end

	local changed = false
	if container:GetNumPoints() > 1 then
		local point, relTo, relPoint, x, y = container:GetPoint(1)
		if point then	-- 没有第一个锚点就别动，免得把窗口清成"无锚点"
			local w, h = container:GetSize()
			local ok = pcall(function()
				container:ClearAllPoints()
				container:SetPoint(point, relTo or UIParent, relPoint or point, x or 0, y or 0)
				container:SetSize(w, h)
			end)
			if ok and container:GetNumPoints() == 1 then
				changed = true
			end
		end
	end

	local info
	pcall(function()
		info = manager:GetActiveLayoutSystemInfo(container.system, container.systemIndex)
	end)
	if info and info.anchorInfo2 ~= nil then
		info.anchorInfo2 = nil
		changed = true
	end

	return changed
end

-- 位置交给编辑模式数据以后，本插件这边只留尺寸
local function KeepSizeOnly(container)
	local save = GetSaveTable()
	if not save then return end
	local w, h = container:GetSize()
	save[METER_KEY] = { w = w, h = h, }
end

local function ApplyPosition(container)
	if not container then return end
	if IsCombat() then
		pendingContainers[container] = true
		return
	end

	-- 0. 先清掉历史遗留的第二个锚点，它会把窗口拽回拖动前的位置。
	--    清完立刻按当前位置回写一遍并落盘，这样重载/重进游戏都不会再被拽回去。
	if CollapseSecondAnchor(container) then
		SavePositionToEditMode(container)
	end

	local save = GetSaveTable()
	local pos = save and save[METER_KEY]
	if not pos then return end

	if pos.points and #pos.points > 0 then
		-- 旧记录（本插件自建坐标）：先还原，再一次性升级进编辑模式数据，
		-- 升级成功后自建记录降级为只存尺寸，位置从此由编辑模式负责。
		SetPos(container, pos)
		if SavePositionToEditMode(container) then
			KeepSizeOnly(container)
		end
		return
	end

	if pos.w and pos.h then
		local w, h = container:GetSize()
		if math.abs(w - pos.w) > 0.5 or math.abs(h - pos.h) > 0.5 then
			pcall(container.SetSize, container, pos.w, pos.h)
		end
	end
end

local function FlushPendingPositions()
	if IsCombat() then return end
	local list = pendingContainers
	if not next(list) then return end
	pendingContainers = {}
	for container in pairs(list) do
		ApplyPosition(container)
	end
end

local function GetContainer(window)
	if window.U1MeterContainer then return window.U1MeterContainer end
	local c = _G.DamageMeterFrame or _G.DamageMeter
	if not (c and c.IsObjectType and c:IsObjectType("Frame")) then
		c = window:GetParent()
		local pname = (c and c.GetName and c:GetName()) or ""
		if not c or c == UIParent or not pname:find("DamageMeter") then
			c = window
		end
	end
	window.U1MeterContainer = c
	return c
end

local function FindTitleBar(window)
	if window.TitleBar and window.TitleBar.RegisterForDrag then
		return window.TitleBar
	end
	local queue = { window }
	while #queue > 0 do
		local f = table.remove(queue, 1)
		for _, child in ipairs({ f:GetChildren() }) do
			local debugName = child.GetDebugName and child:GetDebugName() or ""
			if debugName:lower():find("titlebar") and child.RegisterForDrag then
				return child
			end
			queue[#queue + 1] = child
		end
	end
	return nil
end

local function RaiseAbove(frame, level)
	for _, child in ipairs({ frame:GetChildren() }) do
		if child.GetObjectType and child:GetObjectType() == "Button" and child.SetFrameLevel then
			child:SetFrameLevel(level)
			RaiseAbove(child, level)
		end
	end
end

local function IsSameConfig(frame, pos)
	if not pos or not pos.points or #pos.points == 0 then return true end
	local w, h = frame:GetSize()
	if pos.w and (math.abs(w - pos.w) > 0.5 or math.abs(h - (pos.h or h)) > 0.5) then return false end
	if frame:GetNumPoints() ~= #pos.points then return false end
	local p1, _, _, x1, y1 = frame:GetPoint(1)
	local sp = pos.points[1]
	if not p1 or not sp then return true end
	if p1 ~= sp.point then return false end
	if math.abs((x1 or 0) - (sp.x or 0)) > 0.5 then return false end
	if math.abs((y1 or 0) - (sp.y or 0)) > 0.5 then return false end
	return true
end

local foundWindows = {}

local function AttachDrag(dragFrame, window, container)
	dragFrame:RegisterForDrag("LeftButton")
	dragFrame:HookScript("OnDragStart", function()
		if IsCombat() or IsEditModeOpen() then return end
		if container.U1ApplyingPos then return end
		if container.SetMovable then container:SetMovable(true) end
		local info = { points = BuildPos(container).points }
		info.w, info.h = container:GetSize()
		info.left, info.top = container:GetLeft() or 0, container:GetTop() or 0
		window.U1DragInfo = info
		container:StartMoving()
	end)
	dragFrame:HookScript("OnDragStop", function()
		pcall(container.StopMovingOrSizing, container)
		local info = window.U1DragInfo
		window.U1DragInfo = nil
		if not info then return end

		-- 普通拖动 = 编辑模式拖动：位置写进编辑模式布局数据并落盘
		pcall(container.SetUserPlaced, container, false)
		-- 先清掉第二个锚点，保证写进去的是一条干净的"单锚点位置"
		CollapseSecondAnchor(container)
		if SavePositionToEditMode(container) then
			KeepSizeOnly(container)
			return
		end

		-- 编辑模式数据不可用（布局里没有这个系统）时才退回自建坐标记录
		local save = GetSaveTable()
		if not save then return end
		if info.points and #info.points > 1 then
			local dx = (container:GetLeft() or 0) - info.left
			local dy = (container:GetTop() or 0) - info.top
			local pos = { points = {}, w = info.w, h = info.h }
			for i, p in ipairs(info.points) do
				pos.points[i] = {
					point = p.point, rel = p.rel, relPoint = p.relPoint,
					x = (p.x or 0) + dx, y = (p.y or 0) + dy,
				}
			end
			save[METER_KEY] = pos
		else
			save[METER_KEY] = BuildPos(container)
		end
	end)
end

local function CreateResizeHandle(window, container)
	if window.U1ResizeHandle then return window.U1ResizeHandle end
	local base = window:GetFrameLevel()

	local zone = CreateFrame("Frame", nil, window)
	zone:SetSize(60, 60)
	zone:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", 10, -10)
	zone:SetFrameLevel(base + 40)
	zone:EnableMouse(true)

	local handle = CreateFrame("Button", nil, window)
	handle:SetSize(60, 60)
	handle:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", 10, -10)
	handle:SetFrameLevel(base + 41)
	handle:SetNormalAtlas("damagemeters-scalehandle")
	handle:SetHighlightAtlas("damagemeters-scalehandle-hover")
	handle:SetPushedAtlas("damagemeters-scalehandle-pressed")
	handle:Hide()

	local hideTimer
	local function RefreshHandleVisibility()
		if window.U1Resizing then return end
		if hideTimer then hideTimer:Cancel() end
		hideTimer = C_Timer.NewTimer(0.15, function()
			hideTimer = nil
			if IsEditModeOpen() then return end
			if zone:IsMouseOver() or handle:IsMouseOver() then return end
			handle:Hide()
		end)
	end

	zone:SetScript("OnEnter", function()
		if hideTimer then hideTimer:Cancel() hideTimer = nil end
		if IsEditModeOpen() then return end
		handle:Show()
	end)
	zone:SetScript("OnLeave", RefreshHandleVisibility)
	handle:SetScript("OnEnter", function()
		if hideTimer then hideTimer:Cancel() hideTimer = nil end
	end)
	handle:SetScript("OnLeave", RefreshHandleVisibility)

	handle:SetScript("OnMouseDown", function(_, btn)
		if btn ~= "LeftButton" or IsEditModeOpen() or IsCombat() then return end
		if container.SetResizable then container:SetResizable(true) end
		window.U1Resizing = true
		local highlight = handle:GetHighlightTexture()
		if highlight then highlight:Hide() end
		container:StartSizing("BOTTOMRIGHT")
	end)
	handle:SetScript("OnMouseUp", function(_, btn)
		if btn ~= "LeftButton" or not window.U1Resizing then return end
		pcall(container.StopMovingOrSizing, container)
		window.U1Resizing = nil
		local highlight = handle:GetHighlightTexture()
		if highlight then highlight:Show() end
		if IsCombat() then
			pendingContainers[container] = true
		else
			pcall(container.SetUserPlaced, container, false)
			-- 缩放手柄不改位置；位置同步进编辑模式数据，我们只记尺寸
			-- （同样先清掉第二个锚点，否则下次登录位置会被它拽回旧坐标）
			CollapseSecondAnchor(container)
			if SavePositionToEditMode(container) then
				KeepSizeOnly(container)
			else
				local save = GetSaveTable()
				if save then save[METER_KEY] = BuildPos(container) end
			end
		end
		RefreshHandleVisibility()
	end)

	window.U1ResizeZone = zone
	window.U1ResizeHandle = handle
	return handle
end

local function SetupContainer(container)
	if container.U1MeterHooked then return end
	container.U1MeterHooked = true

	-- 这里不再 hooksecurefunc(SetPoint) 去"抢回"窗口位置：
	-- 窗口位置的权威是编辑模式数据，暴雪重新锚定就是它该做的事，
	-- 插件再插一手只会和编辑模式互相拉锯。

	container:HookScript("OnShow", function()
		if IsEditModeOpen() then return end
		ApplyPosition(container)
	end)
end

local function IsPrimaryWindow(window)
	local owner = window.GetDamageMeterOwner and window:GetDamageMeterOwner()
	if owner and owner.GetPrimarySessionWindow then
		return owner:GetPrimarySessionWindow() == window
	end
	local name = (window.GetName and window:GetName()) or ""
	local n = tonumber(name:match("(%d+)$"))
	return n == nil or n == 1
end

local function SetupWindow(window, index)
	if not window or window.U1DragHooked then return end
	if IsCombat() then
		pendingSetup = true
		return
	end
	window.U1DragHooked = true

	local container = GetContainer(window)
	SetupContainer(container)

	if not IsPrimaryWindow(window) then
		return
	end

	local titleBar = FindTitleBar(window)
	if titleBar then
		AttachDrag(titleBar, window, container)
	else
		local base = window:GetFrameLevel()
		local strip = CreateFrame("Frame", nil, window)
		strip:SetPoint("TOPLEFT", window, "TOPLEFT", 0, 0)
		strip:SetPoint("TOPRIGHT", window, "TOPRIGHT", 0, 0)
		strip:SetHeight(26)
		strip:SetFrameLevel(base + 10)
		strip:EnableMouse(true)
		window.U1DragStrip = strip
		RaiseAbove(window, base + 20)
		AttachDrag(strip, window, container)
	end

	CreateResizeHandle(window, container)

	window:HookScript("OnShow", function()
		if IsEditModeOpen() then return end
		ApplyPosition(container)
	end)

	ApplyPosition(container)
end

local scanDone = false

local function CollectWindows()
	for i = 1, 5 do
		local w = _G["DamageMeterSessionWindow" .. i]
		if w then foundWindows[w] = i end
	end
	if scanDone then return end
	for name, obj in pairs(_G) do
		if type(name) == "string" and name:find("^DamageMeterSessionWindow%d+$")
			and type(obj) == "table" and obj.GetObjectType and obj:GetObjectType() == "Frame" then
			local n = tonumber(name:match("%d+"))
			if n then foundWindows[obj] = foundWindows[obj] or n end
		end
	end
	scanDone = true
end

local editModeHooked = false

local function HookEditMode()
	if editModeHooked then return end
	local em = _G.EditModeManagerFrame
	if not em then return end
	editModeHooked = true

	em:HookScript("OnShow", function()
		if IsCombat() then return end
		for w in pairs(foundWindows) do
			if w.U1DragStrip then w.U1DragStrip:EnableMouse(false) end
			if w.U1ResizeHandle then w.U1ResizeHandle:Hide() end
			if w.U1ResizeZone then w.U1ResizeZone:Hide() end
			local c = w.U1MeterContainer
			if c then c.U1EditBaseline = BuildPos(c) end
		end
	end)

	em:HookScript("OnHide", function()
		if IsCombat() then
			pendingSetup = true
			return
		end
		for w in pairs(foundWindows) do
			if w.U1DragStrip then w.U1DragStrip:EnableMouse(true) end
			if w.U1ResizeZone then w.U1ResizeZone:Show() end
			if w.U1ResizeHandle and w.U1ResizeZone and w.U1ResizeZone:IsMouseOver() then
				w.U1ResizeHandle:Show()
			end
			local c = w.U1MeterContainer
			if c then
				local baseline = c.U1EditBaseline
				c.U1EditBaseline = nil
				if baseline and not IsSameConfig(c, baseline) then
					-- 玩家在编辑模式里动过窗口：位置已由编辑模式自己写好并保存，
					-- 本插件不再存第二份坐标，只保留尺寸
					KeepSizeOnly(c)
				elseif baseline then
					ApplyPosition(c)
				else
					pendingContainers[c] = true
				end
			end
		end
		FlushPendingPositions()
	end)
end

local function SetupAllWindows()
	if IsCombat() then
		pendingSetup = true
		return
	end
	pendingSetup = false

	InstallEntryHook()
	CollectWindows()
	HookEditMode()
	for w, i in pairs(foundWindows) do
		pcall(SetupWindow, w, i)
	end
	FlushPendingPositions()
end

local function ReapplyAll()
	if IsCombat() then
		for w in pairs(foundWindows) do
			if w.U1MeterContainer then pendingContainers[w.U1MeterContainer] = true end
		end
		return
	end
	for w in pairs(foundWindows) do
		if w.U1MeterContainer then ApplyPosition(w.U1MeterContainer) end
	end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("UI_SCALE_CHANGED")
eventFrame:RegisterEvent("DISPLAY_SIZE_CHANGED")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= "Blizzard_DamageMeter" then return end
		C_Timer.After(0.5, SetupAllWindows)
	elseif event == "PLAYER_LOGIN" then
		C_Timer.After(3, SetupAllWindows)
		eventFrame:UnregisterEvent("PLAYER_LOGIN")
	elseif event == "PLAYER_ENTERING_WORLD" then
		C_Timer.After(1, SetupAllWindows)
	elseif event == "PLAYER_REGEN_ENABLED" then
		if pendingSetup then
			SetupAllWindows()
		else
			FlushPendingPositions()
		end
	else
		C_Timer.After(0.2, ReapplyAll)
	end
end)

C_Timer.NewTicker(5, function()
	if IsCombat() then
		pendingSetup = true
		return
	end
	SetupAllWindows()
end)

SetupAllWindows()

end
