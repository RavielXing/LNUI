local _, GF = ...

-- GFUI is owned by GroupFinder. There is no legacy GF.UI alias or external library registry.
GF.GFUI = GF.GFUI or {}

GF.GFUI.TOOLTIP_GOLD_R = 1
GF.GFUI.TOOLTIP_GOLD_G = 0.82
GF.GFUI.TOOLTIP_GOLD_B = 0

-- Opt-in motion for addon-owned count strings only, never shared tooltip text.
-- The latest integer replaces the old one at zero alpha; no invented counts.
function GF.GFUI.CreateCountTransition(parent, onTextChanged)
	local driver = CreateFrame("Frame", nil, parent)
	driver:SetAllPoints(parent)
	local states = {}
	local fadeOut, fadeIn = GF.UI_MOTION.count.fadeOut, GF.UI_MOTION.count.fadeIn
	local function paint(text, state)
		text:SetText(state.target)
		state.value = state.target
		if onTextChanged then onTextChanged(text) end
	end
	local function refreshDriver()
		for _, state in pairs(states) do
			if state.phase then return end
		end
		driver:SetScript("OnUpdate", nil)
	end
	local function update(_, elapsed)
		for text, state in pairs(states) do
			if state.phase then
				state.elapsed = state.elapsed + math.max(0, elapsed)
				if state.phase == "out" and state.elapsed >= state.duration then
					state.elapsed = state.elapsed - state.duration
					paint(text, state)
					state.phase, state.from, state.duration = "in", 0, fadeIn
				end
				local progress = math.min(1, state.elapsed / state.duration)
				local eased = progress * progress * (3 - 2 * progress)
				local target = state.phase == "out" and 0 or 1
				text:SetAlpha(state.from + (target - state.from) * eased)
				if state.phase == "in" and progress >= 1 then state.phase = nil end
			end
		end
		refreshDriver()
	end
	function driver:SetCountText(text, value, immediate)
		local state = states[text]
		local visible = parent:IsVisible()
		if not state or immediate or not visible then
			state = state or {}
			state.target, state.phase = value, nil
			paint(text, state)
			text:SetAlpha(1)
			states[text] = visible and state or nil
			refreshDriver()
			return
		end
		if state.target == value then return end
		state.target = value
		if state.value == value then
			-- A quick reversal can keep the current glyph and recover its alpha.
			state.phase, state.from, state.elapsed = "in", text:GetAlpha(), 0
			state.duration = math.max(0.001, fadeIn * (1 - state.from))
		elseif state.phase ~= "out" then
			state.phase, state.from, state.elapsed = "out", text:GetAlpha(), 0
			state.duration = math.max(0.001, fadeOut * state.from)
		end
		driver:SetScript("OnUpdate", update)
	end
	function driver:Reset()
		self:SetScript("OnUpdate", nil)
		for text, state in pairs(states) do
			paint(text, state)
			text:SetAlpha(1)
		end
		states = {}
	end
	-- Hiding any ancestor settles pending text and prevents stale re-entry motion.
	driver:SetScript("OnHide", function(self) self:Reset() end)
	return driver
end

-- Available before either floating view initializes. This is only the shared
-- default anchor; each view remains the owner of its own saved position.
function GF.GFUI.GetDefaultFloatingButtonPosition()
	local y = GF.FLOAT_DEFAULT_TOP_OFFSET_FALLBACK or -32
	local height = UIParent and UIParent.GetHeight and tonumber(UIParent:GetHeight())
	if height and height > 0 then
		y = -math.floor(height * (GF.FLOAT_DEFAULT_TOP_OFFSET_FRACTION or 0.02) + 0.5)
	end
	return "TOP", "TOP", 0, y
end

-- Compute the launcher's default visual bottom in UIParent units without
-- requiring its late-loaded frame or reading its current/saved position.
function GF.GFUI.GetDefaultInstanceGatewayPosition()
	local point, relativePoint, x, y = GF.GFUI.GetDefaultFloatingButtonPosition()
	local scale = GF.GetFloatScale and GF.GetFloatScale() or 1
	local height = GF.FLOAT_BUTTON_HEIGHT or 40
	local visualHeight = math.max(height, GF.FLOAT_BUTTON_VISUAL_HEIGHT or 43)
	-- The visual is centered on the launcher; include its lower overhang.
	local bottomOffset = (height + visualHeight) / 2
	local gap = GF.INSTANCE_GATEWAY_DEFAULT_GAP or 12
	return point, relativePoint, x * scale, (y - bottomOffset) * scale - gap
end

local WHITE = GF.WHITE_TEXTURE
local BUTTON_VISUAL_STATE = GF.BUTTON_VISUAL_STATE
local FILTER_CHECK_ATLAS_STATES = GF.FILTER_CHECK_ATLAS_STATES
local FILTER_CHECK_ATLAS_TEXTURE = GF.FILTER_CHECK_ATLAS_TEXTURE
local FILTER_CHECK_ATLAS_WIDTH = GF.FILTER_CHECK_ATLAS_WIDTH or 128
local FILTER_CHECK_ATLAS_HEIGHT = GF.FILTER_CHECK_ATLAS_HEIGHT or 64
local FILTER_CHECK_ATLAS_REGIONS = GF.FILTER_CHECK_ATLAS_REGIONS or {}
local FILTER_CHECK_ATLAS_COORDS = GF.FILTER_CHECK_ATLAS_COORDS or {}
local FILTER_INPUT_SLICE_RATIOS = GF.FILTER_INPUT_SLICE_RATIOS
	or { 0.45, 0.55 }
local FILTER_DISABLED_ICON_TINT = GF.FILTER_DISABLED_ICON_TINT or 0.58
local OPTIONS_TAB_ATLASES = {
	up = {
		left = "Options_Tab_Left",
		middle = "Options_Tab_Middle",
		right = "Options_Tab_Right",
	},
	selected = {
		left = "Options_Tab_Active_Left",
		middle = "Options_Tab_Active_Middle",
		right = "Options_Tab_Active_Right",
	},
}

local function paint(texture, r, g, b, a)
	if not texture then
		return
	end
	if texture.SetColorTexture then
		texture:SetColorTexture(r or 0, g or 0, b or 0, a or 1)
	else
		texture:SetTexture(WHITE)
		texture:SetVertexColor(r or 0, g or 0, b or 0, a or 1)
	end
end

function GF.GFUI.GetPixelTextureCoords(region, atlasWidth, atlasHeight)
	if type(region) ~= "table" then
		return nil
	end
	atlasWidth = tonumber(atlasWidth)
	atlasHeight = tonumber(atlasHeight)
	if not (atlasWidth and atlasWidth > 0 and atlasHeight and atlasHeight > 0) then
		return nil
	end
	local x = tonumber(region[1]) or 0
	local y = tonumber(region[2]) or 0
	local width = tonumber(region[3]) or 0
	local height = tonumber(region[4]) or 0
	return x / atlasWidth,
		(x + width) / atlasWidth,
		y / atlasHeight,
		(y + height) / atlasHeight
end

function GF.GFUI.SetPixelTextureRegion(texture, texturePath, region, atlasWidth, atlasHeight)
	if not (texture and texturePath) then
		return false
	end
	local left, right, top, bottom = GF.GFUI.GetPixelTextureCoords(
		region,
		atlasWidth,
		atlasHeight)
	if not left then
		return false
	end
	texture:SetTexture(texturePath)
	texture:SetTexCoord(left, right, top, bottom)
	return true
end

local CONTROL_FRAME_BORDER_PIECES = {
	"topLeft",
	"top",
	"topRight",
	"left",
	"right",
	"bottomLeft",
	"bottom",
	"bottomRight",
}

local FILTER_INPUT_PIECES = {
	"left",
	"middle",
	"right",
}

local NATIVE_ATLAS_INFO_CACHE = {}

local function getAtlasRawSize(info)
	local rawSize = info and info.rawSize
	if rawSize and type(rawSize.GetXY) == "function" then
		local ok, width, height = pcall(rawSize.GetXY, rawSize)
		if ok and tonumber(width) and tonumber(height) then
			return tonumber(width), tonumber(height)
		end
	end
	local width = tonumber(rawSize and rawSize.x)
	local height = tonumber(rawSize and rawSize.y)
	return width, height
end

local function getNativeAtlasInfo(atlasName)
	if type(atlasName) ~= "string" or atlasName == "" then
		return nil
	end
	local cached = NATIVE_ATLAS_INFO_CACHE[atlasName]
	if cached then
		return cached
	end
	if not (C_Texture and C_Texture.GetAtlasInfo) then
		return nil
	end
	local ok, info = pcall(C_Texture.GetAtlasInfo, atlasName)
	if not (ok and type(info) == "table") then
		return nil
	end
	local left = tonumber(info.leftTexCoord)
	local right = tonumber(info.rightTexCoord)
	local top = tonumber(info.topTexCoord)
	local bottom = tonumber(info.bottomTexCoord)
	local logicalWidth = tonumber(info.width)
	local logicalHeight = tonumber(info.height)
	local texture = info.file or info.filename
	if not (
		texture
		and logicalWidth and logicalWidth > 0
		and logicalHeight and logicalHeight > 0
		and left and left >= 0
		and right and right <= 1 and right > left
		and top and top >= 0
		and bottom and bottom <= 1 and bottom > top
	) then
		return nil
	end
	local rawWidth, rawHeight = getAtlasRawSize(info)
	rawWidth = tonumber(rawWidth)
	rawHeight = tonumber(rawHeight)
	if not (rawWidth and rawWidth > 0 and rawHeight and rawHeight > 0) then
		return nil
	end
	cached = {
		name = atlasName,
		texture = texture,
		file = info.file,
		filename = info.filename,
		left = left,
		right = right,
		top = top,
		bottom = bottom,
		rawWidth = rawWidth,
		rawHeight = rawHeight,
		logicalWidth = logicalWidth,
		logicalHeight = logicalHeight,
		sliceData = info.sliceData,
	}
	NATIVE_ATLAS_INFO_CACHE[atlasName] = cached
	return cached
end

local function trySetNativeAtlasTexture(texture, atlasInfo)
	local function tryAsset(asset)
		if not asset then
			return false
		end
		local ok, result = pcall(texture.SetTexture, texture, asset)
		return ok == true and result ~= false
	end
	return tryAsset(atlasInfo and atlasInfo.file)
		or tryAsset(atlasInfo and atlasInfo.filename)
		or tryAsset(atlasInfo and atlasInfo.texture)
end

local function setNativeAtlasAbsoluteRegion(
	texture,
	atlasInfo,
	left,
	right,
	top,
	bottom
)
	if not (texture and atlasInfo) then
		return false
	end
	left = math.max(0, math.min(1, tonumber(left) or 0))
	right = math.max(0, math.min(1, tonumber(right) or 1))
	top = math.max(0, math.min(1, tonumber(top) or 0))
	bottom = math.max(0, math.min(1, tonumber(bottom) or 1))
	if right <= left or bottom <= top then
		return false
	end
	if not trySetNativeAtlasTexture(texture, atlasInfo) then
		return false
	end
	local atlasWidth = atlasInfo.right - atlasInfo.left
	local atlasHeight = atlasInfo.bottom - atlasInfo.top
	texture:SetTexCoord(
		atlasInfo.left + atlasWidth * left,
		atlasInfo.left + atlasWidth * right,
		atlasInfo.top + atlasHeight * top,
		atlasInfo.top + atlasHeight * bottom
	)
	return true
end

local function setNativeAtlasPieceRegion(
	texture,
	atlasInfo,
	left,
	right,
	top,
	bottom,
	continuousInternalUV,
	halfTexelInset
)
	if not (texture and atlasInfo) then
		return false
	end
	left = math.max(0, math.min(1, tonumber(left) or 0))
	right = math.max(0, math.min(1, tonumber(right) or 1))
	top = math.max(0, math.min(1, tonumber(top) or 0))
	bottom = math.max(0, math.min(1, tonumber(bottom) or 1))
	if right <= left or bottom <= top then
		return false
	end
	if halfTexelInset == false then
		return setNativeAtlasAbsoluteRegion(
			texture,
			atlasInfo,
			left,
			right,
			top,
			bottom
		)
	end
	-- Default to the 2.0.1 per-piece half-texel guard. Callers that own a
	-- continuous virtual slice may opt into shared internal UV boundaries.
	local halfU = math.min(
		0.5 / atlasInfo.rawWidth,
		(right - left) * 0.25
	)
	local halfV = math.min(
		0.5 / atlasInfo.rawHeight,
		(bottom - top) * 0.25
	)
	local insetLeft = halfU
	local insetRight = halfU
	local insetTop = halfV
	local insetBottom = halfV
	if continuousInternalUV == true then
		insetLeft = left == 0 and halfU or 0
		insetRight = right == 1 and halfU or 0
		insetTop = top == 0 and halfV or 0
		insetBottom = bottom == 1 and halfV or 0
	end
	return setNativeAtlasAbsoluteRegion(
		texture,
		atlasInfo,
		left + insetLeft,
		right - insetRight,
		top + insetTop,
		bottom - insetBottom
	)
end

local function setNativeAtlasSampling(texture, snapToPixelGrid)
	if texture.SetSnapToPixelGrid then
		texture:SetSnapToPixelGrid(snapToPixelGrid ~= false)
	end
	if texture.SetTexelSnappingBias then
		texture:SetTexelSnappingBias(0)
	end
end

-- Expose the validated native-atlas path to feature renderers that need to
-- preserve authored edge geometry while stretching only an atlas's center.
-- Keeping the lookup and half-texel handling here prevents each feature from
-- interpreting C_Texture.GetAtlasInfo slightly differently.
function GF.GFUI.GetNativeAtlasInfo(atlasName)
	return getNativeAtlasInfo(atlasName)
end

function GF.GFUI.SetNativeAtlasPieceRegion(
	texture,
	atlasInfo,
	left,
	right,
	top,
	bottom,
	continuousInternalUV,
	halfTexelInset
)
	return setNativeAtlasPieceRegion(
		texture,
		atlasInfo,
		left,
		right,
		top,
		bottom,
		continuousInternalUV,
		halfTexelInset
	)
end

function GF.GFUI.SetNativeAtlasSampling(texture, snapToPixelGrid)
	setNativeAtlasSampling(texture, snapToPixelGrid)
end

local function createControlFrameBorderPieces(frame, layer, subLevel)
	local pieces = {}
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		local texture = frame:CreateTexture(
			nil,
			layer or "BORDER",
			nil,
			subLevel or 0
		)
		setNativeAtlasSampling(texture, true)
		pieces[key] = texture
	end
	frame._gfControlFrameBorder = pieces
	return pieces
end

local function resolveControlFrameSliceRatios(opts, state)
	local states = opts.sliceRatios or GF.CONTROL_FRAME_SLICE_RATIOS
	if type(states) ~= "table" then
		return nil
	end
	local ratios = states.left and states
		or states[state]
		or (state ~= "normal" and states.highlighted)
		or states.normal
	if type(ratios) ~= "table" then
		return nil
	end
	local left = tonumber(ratios.left)
	local right = tonumber(ratios.right)
	local top = tonumber(ratios.top)
	local bottom = tonumber(ratios.bottom)
	if not (
		left and right and left > 0 and right < 1 and left < right
		and top and bottom and top > 0 and bottom < 1 and top < bottom
	) then
		return nil
	end
	return {
		left = left,
		right = right,
		top = top,
		bottom = bottom,
	}
end

local function resolveControlFrameDisplayMargins(opts)
	local configured = opts.displayMargins
		or opts.displayMargin
		or GF.CONTROL_FRAME_DISPLAY_MARGIN
		or 8
	local function margin(key, index)
		local value = type(configured) == "table"
			and (configured[key] or configured[index])
			or configured
		return math.max(1, tonumber(value) or 8)
	end
	return {
		left = margin("left", 1),
		top = margin("top", 2),
		right = margin("right", 3),
		bottom = margin("bottom", 4),
	}
end

local function resolveControlFrameSourceBounds(opts, atlasInfo, ratios)
	local configured = opts.sourceCrop
	local function crop(key, index, logicalSize, maximum)
		local value = type(configured) == "table"
			and (configured[key] or configured[index])
			or configured
		value = math.max(0, tonumber(value) or 0)
		local ratio = logicalSize and logicalSize > 0
			and (value / logicalSize)
			or 0
		return math.min(ratio, math.max(0, maximum - 1e-6))
	end
	return {
		left = crop("left", 1, atlasInfo.logicalWidth, ratios.left),
		top = crop("top", 2, atlasInfo.logicalHeight, ratios.top),
		right = 1 - crop(
			"right",
			3,
			atlasInfo.logicalWidth,
			1 - ratios.right
		),
		bottom = 1 - crop(
			"bottom",
			4,
			atlasInfo.logicalHeight,
			1 - ratios.bottom
		),
	}
end

function GF.GFUI.ApplyControlFrameBorder(frame, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	local states = opts.atlasStates or GF.CONTROL_FRAME_ATLAS_STATES
	local state = opts.state or "normal"
	local atlasName = opts.atlas
		or (type(states) == "table" and (states[state] or states.normal))
	local atlasInfo = type(opts.atlasInfo) == "table"
		and opts.atlasInfo
		or getNativeAtlasInfo(atlasName)
	local ratios = resolveControlFrameSliceRatios(opts, state)
	if not (atlasInfo and ratios) then
		local existing = frame._gfControlFrameBorder
		if existing then
			for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
				if existing[key] then
					existing[key]:SetTexture(nil)
					existing[key]:Hide()
				end
			end
		end
		return false
	end
	local displayMargins = resolveControlFrameDisplayMargins(opts)
	local sourceBounds = resolveControlFrameSourceBounds(
		opts,
		atlasInfo,
		ratios
	)
	local layer = opts.layer or "BORDER"
	local subLevel = tonumber(opts.subLevel) or 0
	local pieces = frame._gfControlFrameBorder
		or createControlFrameBorderPieces(frame, layer, subLevel)

	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		local texture = pieces[key]
		texture:SetDrawLayer(layer, subLevel)
		setNativeAtlasSampling(texture, opts.snapToPixelGrid)
	end

	local regions = {
		topLeft = {
			sourceBounds.left,
			ratios.left,
			sourceBounds.top,
			ratios.top,
		},
		top = {
			ratios.left,
			ratios.right,
			sourceBounds.top,
			ratios.top,
		},
		topRight = {
			ratios.right,
			sourceBounds.right,
			sourceBounds.top,
			ratios.top,
		},
		left = {
			sourceBounds.left,
			ratios.left,
			ratios.top,
			ratios.bottom,
		},
		right = {
			ratios.right,
			sourceBounds.right,
			ratios.top,
			ratios.bottom,
		},
		bottomLeft = {
			sourceBounds.left,
			ratios.left,
			ratios.bottom,
			sourceBounds.bottom,
		},
		bottom = {
			ratios.left,
			ratios.right,
			ratios.bottom,
			sourceBounds.bottom,
		},
		bottomRight = {
			ratios.right,
			sourceBounds.right,
			ratios.bottom,
			sourceBounds.bottom,
		},
	}
	local atlasApplied = true
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		local region = regions[key]
		atlasApplied = setNativeAtlasPieceRegion(
			pieces[key],
			atlasInfo,
			region[1],
			region[2],
			region[3],
			region[4],
			opts.continuousInternalUV,
			opts.halfTexelInset
		) and atlasApplied
	end
	if not atlasApplied then
		for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
			pieces[key]:SetTexture(nil)
			pieces[key]:Hide()
		end
		return false
	end

	pieces.topLeft:ClearAllPoints()
	pieces.topLeft:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
	pieces.topLeft:SetSize(displayMargins.left, displayMargins.top)
	pieces.topRight:ClearAllPoints()
	pieces.topRight:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
	pieces.topRight:SetSize(displayMargins.right, displayMargins.top)
	pieces.bottomLeft:ClearAllPoints()
	pieces.bottomLeft:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
	pieces.bottomLeft:SetSize(displayMargins.left, displayMargins.bottom)
	pieces.bottomRight:ClearAllPoints()
	pieces.bottomRight:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
	pieces.bottomRight:SetSize(displayMargins.right, displayMargins.bottom)

	pieces.top:ClearAllPoints()
	pieces.top:SetPoint("TOPLEFT", pieces.topLeft, "TOPRIGHT", 0, 0)
	pieces.top:SetPoint("BOTTOMRIGHT", pieces.topRight, "BOTTOMLEFT", 0, 0)
	pieces.bottom:ClearAllPoints()
	pieces.bottom:SetPoint(
		"TOPLEFT",
		pieces.bottomLeft,
		"TOPRIGHT",
		0,
		0
	)
	pieces.bottom:SetPoint(
		"BOTTOMRIGHT",
		pieces.bottomRight,
		"BOTTOMLEFT",
		0,
		0
	)
	pieces.left:ClearAllPoints()
	pieces.left:SetPoint("TOPLEFT", pieces.topLeft, "BOTTOMLEFT", 0, 0)
	pieces.left:SetPoint(
		"BOTTOMRIGHT",
		pieces.bottomLeft,
		"TOPRIGHT",
		0,
		0
	)
	pieces.right:ClearAllPoints()
	pieces.right:SetPoint(
		"TOPLEFT",
		pieces.topRight,
		"BOTTOMLEFT",
		0,
		0
	)
	pieces.right:SetPoint(
		"BOTTOMRIGHT",
		pieces.bottomRight,
		"TOPRIGHT",
		0,
		0
	)

	local color = type(opts.color) == "table" and opts.color or nil
	local red = tonumber(color and color[1]) or 1
	local green = tonumber(color and color[2]) or 1
	local blue = tonumber(color and color[3]) or 1
	local alpha = tonumber(color and color[4])
		or tonumber(opts.alpha)
		or 1
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		pieces[key]:SetVertexColor(red, green, blue, alpha)
		pieces[key]:SetShown(opts.shown ~= false)
	end
	pieces.state = state
	pieces.atlas = atlasName
	pieces.atlasInfo = atlasInfo
	pieces.localTexture = opts.localTexture == true
	pieces.sliceRatios = ratios
	pieces.sourceBounds = sourceBounds
	pieces.displayMargins = displayMargins
	pieces.displayMargin = displayMargins.left == displayMargins.top
		and displayMargins.left == displayMargins.right
		and displayMargins.left == displayMargins.bottom
		and displayMargins.left
		or nil
	return pieces
end

function GF.GFUI.SetControlFrameBorderShown(frame, shown)
	local pieces = frame and frame._gfControlFrameBorder
	if not pieces then
		return false
	end
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		pieces[key]:SetShown(shown == true)
	end
	return true
end

function GF.GFUI.ApplyControlCardChrome(frame, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	local existingChrome = frame._gfControlCardChrome
	if existingChrome then
		-- Clear the public references up front as well. If the requested native
		-- atlas is unavailable, a later SetControlCardChromeShown(true) must not
		-- expose the hidden renderer that this call just replaced.
		for _, key in ipairs(FILTER_INPUT_PIECES) do
			local texture = existingChrome.inputPieces
				and existingChrome.inputPieces[key]
			if texture then
				texture:SetTexture(nil)
				texture:Hide()
			end
		end
		if existingChrome.squareTexture then
			existingChrome.squareTexture:SetTexture(nil)
			existingChrome.squareTexture:Hide()
		end
		existingChrome.border = nil
		existingChrome.center = nil
		existingChrome.inputPieces = nil
		existingChrome.squareTexture = nil
		existingChrome.state = nil
		existingChrome.pixel = false
		existingChrome.localTexture = false
		existingChrome.input = false
		existingChrome.square = false
		existingChrome.centerAtlasApplied = false
		existingChrome.shown = false
	end
	local border = GF.GFUI.ApplyControlFrameBorder(frame, opts)
	if not border then
		local existingCenter = frame._gfControlCardCenter
		if existingCenter then
			existingCenter:SetTexture(nil)
			existingCenter:Hide()
		end
		return false
	end

	local ratios = border.sliceRatios
	if not ratios then
		GF.GFUI.SetControlFrameBorderShown(frame, false)
		return false
	end

	local center = frame._gfControlCardCenter
	if not center then
		center = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
		frame._gfControlCardCenter = center
	end
	setNativeAtlasSampling(center, opts.snapToPixelGrid)
	center:SetDrawLayer(
		opts.centerLayer or "BACKGROUND",
		tonumber(opts.centerSubLevel) or -7
	)
	local centerApplied = setNativeAtlasPieceRegion(
		center,
		border.atlasInfo,
		ratios.left,
		ratios.right,
		ratios.top,
		ratios.bottom,
		opts.continuousInternalUV,
		opts.halfTexelInset
	)
	if not centerApplied then
		GF.GFUI.SetControlFrameBorderShown(frame, false)
		center:SetTexture(nil)
		center:Hide()
		return false
	end
	center:ClearAllPoints()
	center:SetPoint("TOPLEFT", border.topLeft, "BOTTOMRIGHT", 0, 0)
	center:SetPoint(
		"BOTTOMRIGHT",
		border.bottomRight,
		"TOPLEFT",
		0,
		0
	)

	local color = type(opts.centerColor) == "table"
		and opts.centerColor
		or (type(opts.color) == "table" and opts.color or nil)
	center:SetVertexColor(
		tonumber(color and color[1]) or 1,
		tonumber(color and color[2]) or 1,
		tonumber(color and color[3]) or 1,
		tonumber(color and color[4])
			or tonumber(opts.centerAlpha)
			or tonumber(opts.alpha)
			or 1
	)
	center:SetShown(opts.shown ~= false)

	local chrome = existingChrome or {}
	chrome.border = border
	chrome.center = center
	chrome.inputPieces = nil
	chrome.squareTexture = nil
	chrome.state = border.state
	chrome.pixel = false
	chrome.localTexture = opts.localTexture == true
	chrome.input = false
	chrome.square = false
	chrome.centerAtlasApplied = true
	chrome.shown = opts.shown ~= false
	frame._gfControlCardChrome = chrome
	return chrome
end

local function getFrameDimension(frame, methodName)
	local method = frame and frame[methodName]
	if type(method) ~= "function" then
		return nil
	end
	local ok, value = pcall(method, frame)
	value = ok and tonumber(value) or nil
	return value and value > 0 and value or nil
end

local function getCompactControlDimensions(frame, opts)
	local width = tonumber(opts.width)
	local height = tonumber(opts.height)
	width = width and width > 0 and width
		or getFrameDimension(frame, "GetWidth")
	height = height and height > 0 and height
		or getFrameDimension(frame, "GetHeight")
	return width, height
end

local function usesFilterCheckTexture(atlasStates)
	return atlasStates == GF.COMPACT_CONTROL_ATLAS_STATES
		or atlasStates == GF.FILTER_CHECK_ATLAS_STATES
		or atlasStates == GF.FILTER_INPUT_ATLAS_STATES
end

local FILTER_CHECK_ATLAS_INFO_CACHE = {}

local function getFilterCheckAtlasInfo(regionKey)
	regionKey = type(regionKey) == "string" and regionKey or "normal"
	local cached = FILTER_CHECK_ATLAS_INFO_CACHE[regionKey]
	if cached then
		return cached
	end
	local region = FILTER_CHECK_ATLAS_REGIONS[regionKey]
	local x = tonumber(region and region[1])
	local y = tonumber(region and region[2])
	local width = tonumber(region and region[3])
	local height = tonumber(region and region[4])
	if not (
		FILTER_CHECK_ATLAS_TEXTURE
		and x and y and width and height
		and width > 0 and height > 0
		and x >= 0 and y >= 0
		and x + width <= FILTER_CHECK_ATLAS_WIDTH
		and y + height <= FILTER_CHECK_ATLAS_HEIGHT
	) then
		return nil
	end
	cached = {
		name = regionKey,
		texture = FILTER_CHECK_ATLAS_TEXTURE,
		left = x / FILTER_CHECK_ATLAS_WIDTH,
		right = (x + width) / FILTER_CHECK_ATLAS_WIDTH,
		top = y / FILTER_CHECK_ATLAS_HEIGHT,
		bottom = (y + height) / FILTER_CHECK_ATLAS_HEIGHT,
		rawWidth = width,
		rawHeight = height,
		logicalWidth = width,
		logicalHeight = height,
	}
	FILTER_CHECK_ATLAS_INFO_CACHE[regionKey] = cached
	return cached
end

local function resolveCompactControlDisplayMargins(frame, opts)
	if opts.displayMargins ~= nil or opts.displayMargin ~= nil then
		return resolveControlFrameDisplayMargins(opts)
	end
	local width, height = getCompactControlDimensions(frame, opts)
	local margin = math.max(
		1,
		tonumber(GF.FILTER_MULTILINE_INPUT_DISPLAY_MARGIN)
			or tonumber(GF.FILTER_CHECK_ATLAS_DISPLAY_MARGIN)
			or 5
	)
	if width then
		margin = math.min(margin, math.max(1, width / 2))
	end
	if height then
		margin = math.min(margin, math.max(1, height / 2))
	end
	return {
		left = margin,
		top = margin,
		right = margin,
		bottom = margin,
	}
end

function GF.GFUI.GetCompactControlDisplayMargins(frame, opts)
	opts = type(opts) == "table" and opts or {}
	return resolveCompactControlDisplayMargins(frame, opts)
end

function GF.GFUI.ApplyCompactControlChrome(frame, state, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	local resolvedState = state or "normal"
	local atlasStates = opts.atlasStates
		or GF.COMPACT_CONTROL_ATLAS_STATES
		or GF.FILTER_CHECK_ATLAS_STATES
	local localTexture = usesFilterCheckTexture(atlasStates)
	local atlasName = opts.atlas
		or (type(atlasStates) == "table"
			and (atlasStates[resolvedState] or atlasStates.normal))
	local atlasInfo = localTexture
		and getFilterCheckAtlasInfo(atlasName)
		or nil
	local shown = opts.shown
	local existingChrome = frame._gfControlCardChrome
	if shown == nil
		and localTexture
		and existingChrome
		and existingChrome.localTexture == true
	then
		shown = existingChrome.shown
	end
	local snapToPixelGrid = opts.snapToPixelGrid
	if snapToPixelGrid == nil then
		snapToPixelGrid = localTexture
	end
	local continuousInternalUV = opts.continuousInternalUV
	if continuousInternalUV == nil and localTexture then
		-- The local region already excludes the weak outer fringe. Each
		-- declared nine-slice piece then samples its own first/last source
		-- pixel centres so stretched corners and edges remain stable.
		continuousInternalUV = false
	end
	local halfTexelInset = opts.halfTexelInset
	if halfTexelInset == nil and localTexture then
		-- This inset belongs to the individual nine-slice pieces, not to the
		-- direct square/three-slice projection of the effective state region.
		halfTexelInset = true
	end
	return GF.GFUI.ApplyControlCardChrome(frame, {
		state = resolvedState,
		atlas = atlasName,
		atlasStates = atlasStates,
		atlasInfo = atlasInfo,
		localTexture = localTexture,
		sliceRatios = opts.sliceRatios or (localTexture
			and (GF.FILTER_MULTILINE_INPUT_SLICE_RATIOS
				or GF.FILTER_CHECK_ATLAS_SLICE_RATIOS)
			or GF.CONTROL_FRAME_SLICE_RATIOS),
		displayMargins = localTexture
			and resolveCompactControlDisplayMargins(frame, opts)
			or (opts.displayMargins or opts.displayMargin),
		layer = opts.layer,
		subLevel = opts.subLevel,
		centerLayer = opts.centerLayer,
		centerSubLevel = opts.centerSubLevel,
		color = opts.color,
		centerColor = opts.centerColor,
		alpha = opts.alpha,
		centerAlpha = opts.centerAlpha,
		shown = shown,
		snapToPixelGrid = snapToPixelGrid,
		continuousInternalUV = continuousInternalUV,
		halfTexelInset = halfTexelInset,
		sourceCrop = opts.sourceCrop,
	})
end

function GF.GFUI.SetControlCardChromeShown(frame, shown)
	local chrome = frame and frame._gfControlCardChrome
	if not chrome then
		return false
	end
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		if chrome.border and chrome.border[key] then
			chrome.border[key]:SetShown(shown == true)
		end
	end
	if chrome.center then
		chrome.center:SetShown(shown == true)
	end
	for _, key in ipairs(FILTER_INPUT_PIECES) do
		if chrome.inputPieces and chrome.inputPieces[key] then
			chrome.inputPieces[key]:SetShown(shown == true)
		end
	end
	if chrome.squareTexture then
		chrome.squareTexture:SetShown(shown == true)
	end
	chrome.shown = shown == true
	return true
end

function GF.GFUI.SetControlCardChromeEnabledVisual(frame, enabled, opts)
	local chrome = frame and frame._gfControlCardChrome
	if not chrome then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	enabled = enabled == true
	local disabledTint = tonumber(opts.disabledTint)
		or FILTER_DISABLED_ICON_TINT
	local alpha = tonumber(opts.alpha) or 1
	local desaturated = opts.desaturated
	if desaturated == nil then
		desaturated = not enabled
	else
		desaturated = desaturated == true
	end
	local textureAlpha = tonumber(opts.textureAlpha)
	local color = type(opts.color) == "table" and opts.color or nil
	chrome.enabledVisual = {
		enabled = enabled,
		disabledTint = disabledTint,
		alpha = alpha,
		desaturated = desaturated,
		textureAlpha = textureAlpha,
		color = color,
	}
	local function apply(texture)
		if not texture then
			return
		end
		if texture.SetDesaturated then
			texture:SetDesaturated(desaturated)
		end
		if texture.SetVertexColor then
			if enabled then
				texture:SetVertexColor(
					color and color[1] or 1,
					color and color[2] or 1,
					color and color[3] or 1,
					alpha * (color and color[4] or 1)
				)
			else
				texture:SetVertexColor(
					disabledTint,
					disabledTint,
					disabledTint,
					alpha
				)
			end
		end
		if textureAlpha and texture.SetAlpha then
			texture:SetAlpha(textureAlpha)
		end
	end
	for _, key in ipairs(CONTROL_FRAME_BORDER_PIECES) do
		apply(chrome.border and chrome.border[key])
	end
	apply(chrome.center)
	for _, key in ipairs(FILTER_INPUT_PIECES) do
		apply(chrome.inputPieces and chrome.inputPieces[key])
	end
	apply(chrome.squareTexture)
	return true
end

local function resolveFilterCheckRegionKey(state, atlasStates)
	atlasStates = type(atlasStates) == "table"
		and atlasStates
		or FILTER_CHECK_ATLAS_STATES
	return atlasStates
		and (atlasStates[state] or atlasStates.normal)
		or nil
end

local function getFilterCheckTextureCoords(regionKey)
	local coords = FILTER_CHECK_ATLAS_COORDS[regionKey]
	if type(coords) == "table"
		and coords[1] and coords[2] and coords[3] and coords[4]
	then
		return coords
	end
	local info = getFilterCheckAtlasInfo(regionKey)
	if not info then
		return nil
	end
	return { info.left, info.right, info.top, info.bottom }
end

local function applyFilterCheckTextureCoords(texture, regionKey, coords)
	local atlasInfo = getFilterCheckAtlasInfo(regionKey)
	if not (
		texture
		and atlasInfo
		and type(coords) == "table"
		and trySetNativeAtlasTexture(texture, atlasInfo)
	) then
		if texture and texture.SetTexture then
			texture:SetTexture(nil)
		end
		return false
	end
	texture:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
	return true
end

function GF.GFUI.SetFilterCheckTextureState(texture, state, atlasStates)
	local regionKey = resolveFilterCheckRegionKey(state, atlasStates)
	local coords = regionKey and getFilterCheckTextureCoords(regionKey)
	local applied = applyFilterCheckTextureCoords(
		texture,
		regionKey,
		coords
	)
	return applied
end

function GF.GFUI.ApplyFilterSquareControlChrome(frame, state, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	local layer = opts.layer or "BACKGROUND"
	local subLevel = tonumber(opts.subLevel) or -6
	local texture = frame._gfFilterSquareChromeTexture
	if not texture then
		texture = frame:CreateTexture(nil, layer, nil, subLevel)
		if not texture then
			return false
		end
		frame._gfFilterSquareChromeTexture = texture
	end
	texture:SetDrawLayer(layer, subLevel)
	setNativeAtlasSampling(texture, true)
	texture:ClearAllPoints()
	texture:SetAllPoints(frame)

	GF.GFUI.SetControlFrameBorderShown(frame, false)
	if frame._gfControlCardCenter then
		frame._gfControlCardCenter:SetTexture(nil)
		frame._gfControlCardCenter:Hide()
	end
	local existingChrome = frame._gfControlCardChrome
	if existingChrome and existingChrome.inputPieces then
		for _, key in ipairs(FILTER_INPUT_PIECES) do
			local inputTexture = existingChrome.inputPieces[key]
			if inputTexture then
				inputTexture:SetTexture(nil)
				inputTexture:Hide()
			end
		end
	end
	local shown = opts.shown
	if shown == nil and existingChrome
		and existingChrome.squareTexture == texture
	then
		shown = existingChrome.shown
	end
	if shown == nil then
		shown = true
	end
	local resolvedState = state or "normal"
	if not GF.GFUI.SetFilterCheckTextureState(
		texture,
		resolvedState,
		opts.atlasStates or FILTER_CHECK_ATLAS_STATES
	) then
		texture:Hide()
		return false
	end
	local color = type(opts.color) == "table" and opts.color or nil
	texture:SetVertexColor(
		tonumber(color and color[1]) or 1,
		tonumber(color and color[2]) or 1,
		tonumber(color and color[3]) or 1,
		tonumber(color and color[4]) or tonumber(opts.alpha) or 1
	)
	texture:SetShown(shown == true)

	local chrome = existingChrome or {}
	chrome.border = nil
	chrome.center = nil
	chrome.inputPieces = nil
	chrome.squareTexture = texture
	chrome.state = resolvedState
	chrome.pixel = false
	chrome.localTexture = true
	chrome.input = false
	chrome.square = true
	chrome.centerAtlasApplied = false
	chrome.shown = shown == true
	frame._gfControlCardChrome = chrome
	return chrome
end

function GF.GFUI.SetFilterInputTextureState(pieces, state, atlasStates)
	if not pieces then
		return false
	end
	local regionKey = resolveFilterCheckRegionKey(state, atlasStates)
	local coords = regionKey and getFilterCheckTextureCoords(regionKey)
	if not coords then
		return false
	end
	local leftRatio = tonumber(FILTER_INPUT_SLICE_RATIOS[1]) or 0.45
	local rightRatio = tonumber(FILTER_INPUT_SLICE_RATIOS[2]) or 0.55
	local sourceWidth = coords[2] - coords[1]
	local leftU = coords[1] + sourceWidth * leftRatio
	local rightU = coords[1] + sourceWidth * rightRatio
	local ranges = {
		left = { coords[1], leftU, coords[3], coords[4] },
		middle = { leftU, rightU, coords[3], coords[4] },
		right = { rightU, coords[2], coords[3], coords[4] },
	}
	local applied = true
	for _, key in ipairs(FILTER_INPUT_PIECES) do
		local texture = pieces[key]
		local range = ranges[key]
		applied = applyFilterCheckTextureCoords(
			texture,
			regionKey,
			range
		) and applied
	end
	if not applied then
		for _, key in ipairs(FILTER_INPUT_PIECES) do
			local texture = pieces[key]
			if texture then
				texture:SetTexture(nil)
				texture:Hide()
			end
		end
		return false
	end
	pieces.state = state
	pieces.region = regionKey
	return true
end

local function createFilterInputPieces(frame, layer, subLevel)
	local pieces = frame._gfFilterInputChromePieces
	if not pieces then
		pieces = {}
		for _, key in ipairs(FILTER_INPUT_PIECES) do
			local texture = frame:CreateTexture(
				nil,
				layer,
				nil,
				subLevel
			)
			if not texture then
				for _, createdKey in ipairs(FILTER_INPUT_PIECES) do
					local created = pieces[createdKey]
					if created then
						created:SetTexture(nil)
						created:Hide()
					end
				end
				return nil
			end
			setNativeAtlasSampling(texture, true)
			pieces[key] = texture
		end
		frame._gfFilterInputChromePieces = pieces
	end
	for _, key in ipairs(FILTER_INPUT_PIECES) do
		pieces[key]:SetDrawLayer(layer, subLevel)
		setNativeAtlasSampling(pieces[key], true)
	end
	return pieces
end

function GF.GFUI.ApplyFilterInputChrome(frame, state, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	local layer = opts.layer or "BACKGROUND"
	local subLevel = tonumber(opts.subLevel) or -6
	local pieces = createFilterInputPieces(frame, layer, subLevel)
	if not pieces then
		return false
	end

	-- Single-line and numeric fields use a horizontal three-slice over the
	-- measured visible-content rectangle. Internal UV boundaries stay
	-- continuous; the discarded raw-cell fringe must not be reintroduced or
	-- inset a second time here.
	GF.GFUI.SetControlFrameBorderShown(frame, false)
	if frame._gfControlCardCenter then
		frame._gfControlCardCenter:SetTexture(nil)
		frame._gfControlCardCenter:Hide()
	end
	local existingChrome = frame._gfControlCardChrome
	if existingChrome and existingChrome.squareTexture then
		existingChrome.squareTexture:SetTexture(nil)
		existingChrome.squareTexture:Hide()
	end
	local shown = opts.shown
	if shown == nil and existingChrome
		and existingChrome.inputPieces == pieces
	then
		shown = existingChrome.shown
	end
	if shown == nil then
		shown = true
	end

	local width = tonumber(opts.width)
		or getFrameDimension(frame, "GetWidth")
	local height = tonumber(opts.height)
		or getFrameDimension(frame, "GetHeight")
	local capWidth = tonumber(opts.capWidth)
	if not capWidth and height and height > 0 then
		local regionKey = resolveFilterCheckRegionKey(
			state or "normal", opts.atlasStates or GF.FILTER_INPUT_ATLAS_STATES)
		local region = regionKey and FILTER_CHECK_ATLAS_REGIONS[regionKey]
		if region then
			-- Scale the caps like the full source height so taller inputs keep
			-- the same stroke weight on the vertical and horizontal edges.
			capWidth = height * region[3] / region[4]
				* (tonumber(FILTER_INPUT_SLICE_RATIOS[1]) or 0.45)
		end
	end
	capWidth = math.max(
		1,
		capWidth
			or tonumber(GF.FILTER_INPUT_CAP_W)
			or tonumber(GF.FILTER_NUMBER_INPUT_CAP_W)
			or 9
	)
	if width and width > 0 then
		capWidth = math.min(capWidth, math.max(1, width / 2))
	end
	pieces.left:ClearAllPoints()
	pieces.left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
	pieces.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
	pieces.left:SetWidth(capWidth)
	pieces.right:ClearAllPoints()
	pieces.right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
	pieces.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
	pieces.right:SetWidth(capWidth)
	pieces.middle:ClearAllPoints()
	pieces.middle:SetPoint("TOPLEFT", pieces.left, "TOPRIGHT", 0, 0)
	pieces.middle:SetPoint(
		"BOTTOMRIGHT",
		pieces.right,
		"BOTTOMLEFT",
		0,
		0
	)

	local resolvedState = state or "normal"
	if not GF.GFUI.SetFilterInputTextureState(
		pieces,
		resolvedState,
		opts.atlasStates or GF.FILTER_INPUT_ATLAS_STATES
	) then
		return false
	end
	local color = type(opts.color) == "table" and opts.color or nil
	local red = tonumber(color and color[1]) or 1
	local green = tonumber(color and color[2]) or 1
	local blue = tonumber(color and color[3]) or 1
	local alpha = tonumber(color and color[4])
		or tonumber(opts.alpha)
		or 1
	for _, key in ipairs(FILTER_INPUT_PIECES) do
		pieces[key]:SetVertexColor(red, green, blue, alpha)
		pieces[key]:SetShown(shown == true)
	end

	local chrome = existingChrome or {}
	chrome.border = nil
	chrome.center = nil
	chrome.inputPieces = pieces
	chrome.squareTexture = nil
	chrome.state = resolvedState
	chrome.pixel = false
	chrome.localTexture = true
	chrome.input = true
	chrome.square = false
	chrome.centerAtlasApplied = false
	chrome.capWidth = capWidth
	chrome.shown = shown == true
	frame._gfControlCardChrome = chrome
	return chrome
end

function GF.GFUI.ApplyFilterMultilineInputChrome(frame, state, opts)
	if not frame then
		return false
	end
	opts = type(opts) == "table" and opts or {}
	return GF.GFUI.ApplyCompactControlChrome(frame, state, {
		atlasStates = opts.atlasStates or GF.FILTER_INPUT_ATLAS_STATES,
		sliceRatios = opts.sliceRatios
			or GF.FILTER_MULTILINE_INPUT_SLICE_RATIOS
			or GF.COMPACT_CONTROL_SLICE_RATIOS,
		displayMargins = opts.displayMargins,
		displayMargin = opts.displayMargin
			or GF.FILTER_MULTILINE_INPUT_DISPLAY_MARGIN,
		width = opts.width,
		height = opts.height,
		layer = opts.layer or "BACKGROUND",
		subLevel = tonumber(opts.subLevel) or -6,
		centerLayer = opts.centerLayer or "BACKGROUND",
		centerSubLevel = tonumber(opts.centerSubLevel) or -7,
		color = opts.color,
		centerColor = opts.centerColor,
		alpha = opts.alpha,
		centerAlpha = opts.centerAlpha,
		shown = opts.shown,
	})
end

local function createFrameWithTemplateOptions(frameType, name, parent, templates)
	for _, template in ipairs(templates or {}) do
		local ok, frame = pcall(CreateFrame, frameType, name, parent, template)
		if ok and frame then
			return frame, template
		end
	end
	return CreateFrame(frameType, name, parent), nil
end

function GF.GFUI.CreateFrameWithTemplateOptions(frameType, name, parent, templates)
	return createFrameWithTemplateOptions(frameType, name, parent, templates)
end

local function trySetAtlas(texture, atlas, useAtlasSize, ...)
	if not texture or not texture.SetAtlas then
		return false
	end
	local ok, result = pcall(
		texture.SetAtlas,
		texture,
		atlas,
		useAtlasSize,
		...
	)
	return ok == true and result ~= false
end

function GF.GFUI.TrySetAtlas(texture, atlas, useAtlasSize, ...)
	return trySetAtlas(texture, atlas, useAtlasSize, ...)
end

-- Reuse Blizzard's own FlipBook/Alpha animations; only adapt their geometry.
local function layoutPendingFX(fx)
	local style = fx._gfPendingFXStyle
	local width, height = fx:GetWidth(), fx:GetHeight()
	if fx.layoutWidth == width and fx.layoutHeight == height then return end
	local sx, sy = width / style.width, height / style.height
	for _, part in ipairs(style.parts) do
		local texture = fx[part[1]] or fx.PendingFrame[part[1]]
		texture:ClearAllPoints()
		texture:SetSize(part[2] * sx, part[3] * sy)
		texture:SetPoint("CENTER", fx, "CENTER", part[4] * sx, part[5] * sy)
	end
	fx.layoutWidth, fx.layoutHeight = width, height
end

function GF.GFUI.CreateButtonPendingFX(parent, style)
	local UI = GF.GFUI
	if not parent or not style then return nil end
	if not (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.LoadAddOn) then return nil end
	if not C_AddOns.IsAddOnLoaded(style.addon) then
		if InCombatLockdown and InCombatLockdown() then return nil end
		local ok, loaded = pcall(C_AddOns.LoadAddOn, style.addon)
		if not ok or not loaded then return nil end
	end
	local ok, fx = pcall(CreateFrame, "Button", nil, parent, style.template)
	if not ok or not fx then return nil end
	fx._gfPendingFXStyle = style
	fx:Hide()
	fx:SetAllPoints(parent)
	fx:SetFrameLevel(parent:GetFrameLevel() + 1)
	fx:EnableMouse(false)
	-- The template also contains ordinary button art and an unrelated save effect.
	fx.IconFrame:Hide()
	fx.Text:Hide()
	fx.NormalTexture:Hide()
	fx.PushedTexture:Hide()
	fx.HighlightTexture:Hide()
	fx.SavedFrame:Hide()
	fx.PendingFrame:SetFrameLevel(fx:GetFrameLevel() + 1)
	fx.PendingFrame:EnableMouse(false)
	UI.TrySetAtlas(fx.StateTexture, style.borderAtlas, false, nil, true)
	UI.SetNativeAtlasSampling(fx.StateTexture, true)
	for key, atlas in pairs(style.atlasOverrides or {}) do
		UI.TrySetAtlas(fx[key] or fx.PendingFrame[key], atlas, false, nil, true)
	end
	-- Square slots need both side strips; the same native group owns all playback.
	for _, strip in ipairs(style.additionalFlipbooks or {}) do
		local texture = fx.PendingFrame:CreateTexture(nil, "OVERLAY", nil, 1)
		fx.PendingFrame[strip.key] = texture
		UI.TrySetAtlas(texture, strip.atlas, false, nil, true)
		local animation = fx.PendingFrame.Anim:CreateAnimation("FlipBook")
		animation:SetChildKey(strip.key)
		animation:SetDuration(strip.duration)
		animation:SetOrder(1)
		animation:SetFlipBookRows(strip.rows)
		animation:SetFlipBookColumns(strip.columns)
		animation:SetFlipBookFrames(strip.frames)
		animation:SetFlipBookFrameWidth(0)
		animation:SetFlipBookFrameHeight(0)
	end
	-- Remove the baked-in purple before tinting the native effect layers.
	for _, part in ipairs(style.parts) do
		local texture = fx[part[1]] or fx.PendingFrame[part[1]]
		texture:SetDesaturated(true)
		texture:SetVertexColor(unpack(style.color))
	end
	fx.StateTexture:Show()
	fx.PendingFrame:Show()
	-- Some hosts supply their own rim; retain only their requested moving layers.
	for _, key in ipairs(style.hiddenParts or {}) do
		(fx[key] or fx.PendingFrame[key]):Hide()
	end
	fx:SetScript("OnSizeChanged", layoutPendingFX)
	fx:SetScript("OnShow", function(self)
		self.PendingFrame.PendingFX:SetAlpha(0)
		self.PendingFrame.Anim:Restart()
	end)
	fx:SetScript("OnHide", function(self) self.PendingFrame.Anim:Stop() end)
	layoutPendingFX(fx)
	return fx
end

-- Press feedback shares code, never its per-control driver or elapsed state.
local IconPressFeedback = {}
IconPressFeedback.__index = IconPressFeedback

local function resizePressFeedback(feedback, scale)
	feedback.scale = scale
	feedback.icon:SetSize(feedback.width * scale, feedback.height * scale)
end

function IconPressFeedback:SetBaseSize(width, height)
	self.width, self.height = width, height
	resizePressFeedback(self, self.pressed and self.options.pressedScale or self.scale)
end

function IconPressFeedback:Reset()
	self.driver:SetScript("OnUpdate", nil)
	self.pressed, self.active = false, false
	resizePressFeedback(self, 1)
end

local function updatePressDriver(driver, elapsed)
	local feedback = driver._gfuiPressFeedback
	feedback.elapsed = feedback.elapsed + elapsed
	local progress = math.min(1, feedback.elapsed / feedback.options.releaseDuration)
	local eased = 1 - (1 - progress) ^ 3
	resizePressFeedback(feedback, feedback.fromScale + (1 - feedback.fromScale) * eased)
	if progress == 1 then feedback:Reset() end
end

function IconPressFeedback:Release()
	if not self.pressed then return end
	self.pressed = false
	if self.options.releaseDuration <= 0 then self:Reset(); return end
	self.fromScale, self.elapsed, self.active = self.scale, 0, true
	self.driver:SetScript("OnUpdate", updatePressDriver)
end

local function pressIconOwner(button, mouseButton)
	if mouseButton ~= "LeftButton" then return end
	for _, feedback in ipairs(button._gfuiPressFeedbacks) do
		if button:IsEnabled() then
			feedback.driver:SetScript("OnUpdate", nil)
			feedback.active, feedback.pressed = false, true
			resizePressFeedback(feedback, feedback.options.pressedScale)
		end
	end
end

local function releaseIconOwner(button)
	for _, feedback in ipairs(button._gfuiPressFeedbacks) do feedback:Release() end
end

local function releaseIconMouse(button, mouseButton)
	if mouseButton == "LeftButton" then releaseIconOwner(button) end
end

local function resetIconOwner(button)
	for _, feedback in ipairs(button._gfuiPressFeedbacks) do feedback:Reset() end
end

local function hidePressDriver(driver)
	driver._gfuiPressFeedback:Reset()
end

function GF.GFUI.BindIconPressFeedback(button, icon, options)
	local width, height = icon:GetSize()
	local driver = CreateFrame("Frame", nil, button)
	local feedback = setmetatable({ scale = 1, pressed = false, active = false,
		width = width, height = height, icon = icon, options = options, driver = driver }, IconPressFeedback)
	driver._gfuiPressFeedback = feedback
	local bindings = button._gfuiPressFeedbacks
	if not bindings then
		bindings = {}; button._gfuiPressFeedbacks = bindings
		button:HookScript("OnMouseDown", pressIconOwner)
		button:HookScript("OnMouseUp", releaseIconMouse)
		button:HookScript("OnLeave", releaseIconOwner)
		button:HookScript("OnDisable", resetIconOwner)
		button:HookScript("OnHide", resetIconOwner)
	end
	bindings[#bindings + 1] = feedback
	driver:SetScript("OnHide", hidePressDriver)
	return feedback
end

-- Panel-local clock for status/whisper atlas fades only. Press feedback keeps
-- its original drivers; each transition still owns its layers and elapsed.
function GF.GFUI.CreateAtlasTransitionScheduler(parent)
	local driver = CreateFrame("Frame", nil, parent)
	local scheduler = { driver = driver }
	local active, updates, batch = {}, {}, {}
	local count, version, ticking = 0, 0, false
	function scheduler:Stop(transition)
		if not active[transition] then return end
		active[transition], updates[transition] = nil, nil
		count = count - 1
		if count == 0 then driver:SetScript("OnUpdate", nil) end
	end
	local function run(transition, update, elapsed)
		local ok, message = pcall(update, transition, elapsed)
		if not ok and type(geterrorhandler) == "function" then
			local handler = geterrorhandler()
			if type(handler) == "function" then return pcall(handler, message) end
		end
		return ok, message
	end
	local function tick(_, elapsed)
		if ticking then return end
		ticking = true
		local failed, failure = false, nil
		if count == 1 then
			local transition = next(active)
			local ok, message = run(transition, updates[transition], elapsed)
			if not ok then failed, failure = true, message end
		else
			local size = 0
			for transition, generation in pairs(active) do
				batch[size + 1], batch[size + 2] = transition, generation
				size = size + 2
			end
			for index = 1, size, 2 do
				local transition, generation = batch[index], batch[index + 1]
				batch[index], batch[index + 1] = nil, nil
				if active[transition] == generation then
					local ok, message = run(transition, updates[transition], elapsed)
					if not ok then failed, failure = true, message end
				end
			end
		end
		ticking = false
		if failed then error(failure, 0) end
	end
	function scheduler:Start(transition, update)
		local idle = count == 0
		if not active[transition] then count = count + 1 end
		version = version + 1
		active[transition], updates[transition] = version, update
		if idle then driver:SetScript("OnUpdate", tick) end
	end
	return scheduler
end

-- Cross-fade state is per icon; methods and native script handlers are shared.
local AtlasTransition = {}
AtlasTransition.__index = AtlasTransition

function AtlasTransition:Paint()
	local mainAlpha = self.alpha or 1
	local foregroundAtlas = self.foregroundAtlas
	local foreground = self.layers[foregroundAtlas]
	local foregroundAlpha = self.atlas == foregroundAtlas and mainAlpha
		or foreground and foreground.alpha or 0
	local uncovered = 1 - foregroundAlpha * (self.overlapCompensation or 0)
	local alpha = mainAlpha
	if foregroundAtlas and self.atlas ~= foregroundAtlas then
		alpha = uncovered > 0 and math.min(1, mainAlpha / uncovered) or 0
	end
	self.icon:SetAlpha(alpha)
	for atlas, layer in pairs(self.layers) do
		alpha = layer.alpha
		if foregroundAtlas and atlas ~= foregroundAtlas then
			alpha = uncovered > 0 and math.min(1, alpha / uncovered) or 0
		end
		layer.texture:SetAlpha(alpha)
		layer.texture:SetShown(alpha > 0)
	end
end

function AtlasTransition:Finish()
	if self.scheduler then self.scheduler:Stop(self) else self.driver:SetScript("OnUpdate", nil) end
	self.active = false
	self.alpha = self.targetAlpha or 1
	for _, layer in pairs(self.layers) do layer.alpha = 0 end
	self:Paint()
end

function AtlasTransition:Reset()
	self:Finish()
	self.atlas = nil
end

local function updateAtlasTransition(transition, elapsed)
	transition.elapsed = transition.elapsed + elapsed
	local progress = math.min(1, transition.elapsed / transition.duration)
	local eased = progress * progress * (3 - 2 * progress)
	transition.alpha = transition.fromAlpha
		+ (transition.targetAlpha - transition.fromAlpha) * eased
	for _, layer in pairs(transition.layers) do
		layer.alpha = layer.fromAlpha * (1 - eased)
	end
	if progress == 1 then transition:Finish() else transition:Paint() end
end

local function updateAtlasDriver(driver, elapsed)
	updateAtlasTransition(driver._gfuiTransition, elapsed)
end

local function hideAtlasDriver(driver)
	driver._gfuiTransition:Reset()
end

local function hideAtlasOwner(owner)
	for _, transition in ipairs(owner._gfuiAtlasTransitions) do transition:Reset() end
end

local function showAtlasOwner(owner)
	if not owner:IsVisible() then return end
	for _, transition in ipairs(owner._gfuiAtlasTransitions) do
		if transition.active then transition.scheduler:Start(transition, updateAtlasTransition) end
	end
end

function AtlasTransition:Set(atlas, alpha)
	if self.atlas == atlas and self.targetAlpha == alpha then
		self:Paint()
		return true
	end
	local icon, foregroundAtlas = self.icon, self.foregroundAtlas
	if not trySetAtlas(icon, atlas, false) then return false end
	if foregroundAtlas then icon:SetDrawLayer("OVERLAY", atlas == foregroundAtlas and 2 or 1) end
	if not self.atlas or not self.duration or self.duration <= 0 then
		self.atlas, self.targetAlpha = atlas, alpha
		self:Finish()
		return true
	end
	if self.atlas ~= atlas then
		local outgoing = self.layers[self.atlas]
		if not outgoing then
			local texture = self.owner:CreateTexture(nil, "OVERLAY", nil, 1)
			texture:SetAllPoints(icon)
			texture:SetVertexColor(1, 1, 1, 1)
			texture:SetDesaturated(false)
			if foregroundAtlas then
				texture:SetBlendMode("BLEND")
				texture:SetDrawLayer("OVERLAY", self.atlas == foregroundAtlas and 2 or 1)
			end
			trySetAtlas(texture, self.atlas, false)
			outgoing = { texture = texture }
			self.layers[self.atlas] = outgoing
		end
		outgoing.alpha = self.alpha
		local incoming = self.layers[atlas]
		self.alpha = incoming and incoming.alpha or 0
		if incoming then incoming.alpha = 0 end
	end
	self.atlas, self.targetAlpha = atlas, alpha
	self.fromAlpha, self.elapsed = self.alpha, 0
	for _, layer in pairs(self.layers) do layer.fromAlpha = layer.alpha end
	self.active = true
	self:Paint()
	if self.scheduler then
		if self.owner:IsVisible() then self.scheduler:Start(self, updateAtlasTransition)
		else self.scheduler:Stop(self) end
	else
		self.driver:SetScript("OnUpdate", updateAtlasDriver)
	end
	return true
end

function GF.GFUI.CreateAtlasTransition(icon, duration, foregroundAtlas, overlapCompensation, scheduler)
	local owner = icon:GetParent()
	local transition = setmetatable({ icon = icon, layers = {}, duration = duration,
		owner = owner, foregroundAtlas = foregroundAtlas, overlapCompensation = overlapCompensation,
		scheduler = scheduler }, AtlasTransition)
	local driver = scheduler and scheduler.driver or CreateFrame("Frame", nil, owner)
	transition.driver = driver
	if foregroundAtlas then icon:SetBlendMode("BLEND") end
	if scheduler then
		local transitions = owner._gfuiAtlasTransitions
		if not transitions then
			transitions = {}; owner._gfuiAtlasTransitions = transitions
			owner:HookScript("OnHide", hideAtlasOwner)
			owner:HookScript("OnShow", showAtlasOwner)
		end
		transitions[#transitions + 1] = transition
	else
		driver._gfuiTransition = transition
		driver:SetScript("OnHide", hideAtlasDriver)
	end
	return transition
end

local STATIC_POPUP_BORDER_ATLAS = "UI-DiamondDialogBox-Border"
local STATIC_POPUP_BACKGROUND_ATLAS = "UI-DialogBox-Background-Dark"
local STATIC_POPUP_BACKGROUND_INSET = 7

function GF.GFUI.ApplyStaticPopupFrameArt(frame)
	if not (frame and type(frame.CreateTexture) == "function") then
		return nil
	end
	if frame._gfStaticPopupFrameArt then
		return frame._gfStaticPopupFrameArt
	end

	-- Mirrors Blizzard_StaticPopup_Game's GameDialogBaseMixin: the dark
	-- background is inset by seven pixels and the diamond border covers the
	-- complete frame. Buttons and other dialog content remain caller-owned.
	local background = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
	background:SetPoint(
		"TOPLEFT", frame, "TOPLEFT",
		STATIC_POPUP_BACKGROUND_INSET,
		-STATIC_POPUP_BACKGROUND_INSET)
	background:SetPoint(
		"BOTTOMRIGHT", frame, "BOTTOMRIGHT",
		-STATIC_POPUP_BACKGROUND_INSET,
		STATIC_POPUP_BACKGROUND_INSET)
	trySetAtlas(background, STATIC_POPUP_BACKGROUND_ATLAS, true)

	local border = frame:CreateTexture(nil, "BACKGROUND", nil, -4)
	border:SetAllPoints(frame)
	trySetAtlas(border, STATIC_POPUP_BORDER_ATLAS, true)

	local art = {
		background = background,
		border = border,
	}
	frame._gfStaticPopupFrameArt = art
	frame.staticPopupBackground = background
	frame.staticPopupBorder = border
	return art
end

function GF.GFUI.SetAtlasFit(texture, atlas, maxWidth, maxHeight)
	maxWidth = tonumber(maxWidth)
	maxHeight = tonumber(maxHeight)
	if not (
		texture
		and maxWidth and maxWidth > 0
		and maxHeight and maxHeight > 0
		and trySetAtlas(texture, atlas, false, nil, true)
	) then
		return false
	end

	local atlasInfo = getNativeAtlasInfo(atlas)
	local sourceWidth = atlasInfo and tonumber(atlasInfo.logicalWidth)
	local sourceHeight = atlasInfo and tonumber(atlasInfo.logicalHeight)
	if not (
		sourceWidth and sourceWidth > 0
		and sourceHeight and sourceHeight > 0
	) then
		sourceWidth = maxWidth
		sourceHeight = maxHeight
	end
	local scale = math.min(maxWidth / sourceWidth, maxHeight / sourceHeight)
	local width = sourceWidth * scale
	local height = sourceHeight * scale
	texture:SetSize(width, height)
	return true, width, height
end

function GF.GFUI.SetControlTextureState(texture, state, atlasStates)
	atlasStates = type(atlasStates) == "table"
		and atlasStates
		or GF.CONTROL_FRAME_ATLAS_STATES
	local atlasName = atlasStates
		and (atlasStates[state] or atlasStates.normal)
	if not atlasName or not getNativeAtlasInfo(atlasName) then
		if texture and texture.SetTexture then
			texture:SetTexture(nil)
		end
		return false
	end
	local applied = trySetAtlas(texture, atlasName, false, nil, true)
	if not applied then
		if texture and texture.SetTexture then
			texture:SetTexture(nil)
		end
		return false
	end
	if applied and texture.ClearTextureSlice then
		texture:ClearTextureSlice()
	end
	return true
end

-- 列表行背景渲染见 RowBackground.lua。
-- 职业与专精图标渲染见 SpecializationIcon.lua。
local UI_SOUND_BY_KIND = GF.UI_SOUND_KITS

local function resolveUISoundKit(value)
	if type(value) == "number" then return value end
	if type(value) == "string" then return _G.SOUNDKIT and _G.SOUNDKIT[value] end
end

local function getUISoundKit(kind)
	local entry = UI_SOUND_BY_KIND[kind or ""]
	if type(entry) == "table" then
		for _, value in ipairs(entry) do
			local sound = resolveUISoundKit(value)
			if sound then return sound end
		end
	else
		return resolveUISoundKit(entry)
	end
end
GF.GFUI.GetUISoundKit = getUISoundKit

function GF.GFUI.PlayUISound(kind)
	if not PlaySound then
		return false
	end
	local sound = getUISoundKit(kind)
	if sound then
		local ok, played, handle = pcall(PlaySound, sound, GF.UI_SOUND_STYLE.kitChannel)
		return ok and played == true, ok and handle or nil
	end
	return false
end

-- Only addon-owned surfaces, or a currently acquired addon menu, call this.
-- Released native menu frames keep no active sound lease for later pool users.
function GF.GFUI.SetPopupSoundShown(frame, shown, options)
	if not frame then return end
	options = options or frame._gfPopupSoundOptions or {}
	if options.sound == false or frame._gfPopupSoundShown == shown then return end
	if not shown and not frame._gfPopupSoundShown then return end
	frame._gfPopupSoundShown = shown
	local kind
	if shown then kind = options.openSound else kind = options.closeSound end
	if kind ~= false then GF.GFUI.PlayUISound(kind or (shown and "open" or "close")) end
end

function GF.GFUI.InstallPopupSounds(frame, options)
	if not (frame and type(frame.HookScript) == "function") then return false end
	frame._gfPopupSoundOptions = options or {}
	if frame._gfPopupSoundsInstalled then return true end
	frame._gfPopupSoundsInstalled = true
	frame:HookScript("OnShow", function(owner)
		GF.GFUI.SetPopupSoundShown(owner, true)
	end)
	frame:HookScript("OnHide", function(owner)
		GF.GFUI.SetPopupSoundShown(owner, false)
	end)
	return true
end

function GF.GFUI.PlayCheckButtonSound(button, checked)
	if button and button.IsEnabled and not button:IsEnabled() then return false end
	if checked == nil then
		if not (button and type(button.GetChecked) == "function") then return false end
		checked = button:GetChecked()
	end
	if issecretvalue and issecretvalue(checked) then return false end
	return GF.GFUI.PlayUISound(checked and "check" or "uncheck")
end

local function playCheckButtonClickSound(button, mouseButton, down)
	if down or (mouseButton and mouseButton ~= "LeftButton") then return end
	GF.GFUI.PlayCheckButtonSound(nil, button:GetChecked())
end

-- These are addon-owned controls. Keep feedback in their final click handler:
-- a later SetScript replaces an earlier extrinsic HookScript on the client.
local function installOwnedClickSound(button, play)
	if not (button and type(button.SetScript) == "function") then return false end
	if button._gfClickSoundSetScript then return true end
	local nativeSetScript = button.SetScript
	button._gfClickSoundSetScript = nativeSetScript
	button.SetScript = function(self, event, callback, ...)
		if event == "OnClick" and callback then
			local onClick = callback
			callback = function(control, mouseButton, down, ...)
				local audible = not down
					and (not mouseButton or mouseButton == "LeftButton")
					and (not control.IsEnabled or control:IsEnabled())
				onClick(control, mouseButton, down, ...)
				if audible then play(control, mouseButton, down) end
			end
		end
		return nativeSetScript(self, event, callback, ...)
	end
	local onClick = button.GetScript and button:GetScript("OnClick")
	button:SetScript("OnClick", onClick or function() end)
	return true
end

function GF.GFUI.InstallCheckButtonSounds(button)
	return installOwnedClickSound(button, playCheckButtonClickSound)
end

local function snapCheckTexture(texture)
	if not texture then
		return
	end
	if texture.SetSnapToPixelGrid then
		texture:SetSnapToPixelGrid(true)
	end
	if texture.SetTexelSnappingBias then
		texture:SetTexelSnappingBias(0)
	end
end

local function hideCheckButtonRegion(region)
	if not region then
		return
	end
	if region.SetTexture then
		region:SetTexture(nil)
	end
	if region.Hide then
		region:Hide()
	end
	if region.SetAlpha then
		region:SetAlpha(0)
	end
end

local function hideCheckButtonChrome(cb)
	hideCheckButtonRegion(cb.GetNormalTexture and cb:GetNormalTexture())
	hideCheckButtonRegion(cb.GetPushedTexture and cb:GetPushedTexture())
	hideCheckButtonRegion(cb.GetHighlightTexture and cb:GetHighlightTexture())
	hideCheckButtonRegion(cb.GetCheckedTexture and cb:GetCheckedTexture())
	hideCheckButtonRegion(cb.GetDisabledTexture and cb:GetDisabledTexture())
	hideCheckButtonRegion(cb.GetDisabledCheckedTexture and cb:GetDisabledCheckedTexture())
end

local function updateStyledFilterCheckButton(cb)
	if not cb or not cb._gfSharedFilterCheckStyled then
		return
	end
	hideCheckButtonChrome(cb)
	local enabled = not cb.IsEnabled or cb:IsEnabled()
	local visuallyEnabled = enabled
		and cb._gfSharedFilterCheckVisualEnabled ~= false
	local checked = cb:GetChecked() == true or cb:GetChecked() == 1
	local disabledTint = tonumber(
		cb._gfSharedFilterCheckDisabledTint
	) or FILTER_DISABLED_ICON_TINT
	local disabledAlpha = tonumber(
		cb._gfSharedFilterCheckDisabledAlpha
	) or 0.45
	local visualState = "normal"
	if checked then
		visualState = "checked"
	elseif visuallyEnabled and cb._gfSharedFilterCheckHovered then
		visualState = "hover"
	end
	local atlasRequested = false
	local atlasApplied = false
	if cb._gfSharedFilterCheckAtlas then
		local atlasStates = cb._gfSharedFilterCheckAtlasStates
			or FILTER_CHECK_ATLAS_STATES
		local atlasName = type(atlasStates) == "table"
			and (atlasStates[visualState] or atlasStates.normal)
		atlasRequested = atlasName ~= nil
		local usesLocalStateCell =
			cb._gfSharedFilterCheckUsesLocalAtlas == true
		local chromeOptions = cb._gfSharedFilterCheckAtlasChrome
		local usesControlFrameChrome =
			atlasStates == GF.CONTROL_FRAME_ATLAS_STATES
				or type(chromeOptions) == "table"
		if usesLocalStateCell then
			GF.GFUI.SetControlCardChromeShown(cb, false)
			atlasApplied = atlasName
				and GF.GFUI.SetFilterCheckTextureState
				and GF.GFUI.SetFilterCheckTextureState(
					cb._gfSharedFilterCheckAtlas,
					visualState,
					atlasStates
				)
			if not atlasApplied then
				cb._gfSharedFilterCheckAtlas:SetTexture(nil)
			end
			if cb._gfSharedFilterCheckAtlas.SetDesaturated then
				cb._gfSharedFilterCheckAtlas:SetDesaturated(
					not visuallyEnabled
				)
			end
			if visuallyEnabled then
				cb._gfSharedFilterCheckAtlas:SetVertexColor(1, 1, 1, 1)
			else
				cb._gfSharedFilterCheckAtlas:SetVertexColor(
					disabledTint,
					disabledTint,
					disabledTint,
					disabledAlpha
				)
			end
		elseif usesControlFrameChrome then
			cb._gfSharedFilterCheckAtlas:SetTexture(nil)
			atlasApplied = atlasName and GF.GFUI.ApplyCompactControlChrome
				and GF.GFUI.ApplyCompactControlChrome(cb, visualState, {
					atlasStates = atlasStates,
					width = cb._gfSharedFilterCheckWidth,
					height = cb._gfSharedFilterCheckHeight,
					layer = "BORDER",
					subLevel = -6,
					centerLayer = "BACKGROUND",
					centerSubLevel = -7,
					sliceRatios = chromeOptions and chromeOptions.sliceRatios,
					displayMargin = chromeOptions and chromeOptions.displayMargin,
					continuousInternalUV = chromeOptions and chromeOptions.continuousInternalUV,
					halfTexelInset = chromeOptions and chromeOptions.halfTexelInset,
				})
			if atlasApplied then
				GF.GFUI.SetControlCardChromeEnabledVisual(cb, visuallyEnabled, {
					disabledTint = disabledTint,
					alpha = visuallyEnabled and 1 or disabledAlpha,
					desaturated = (chromeOptions and chromeOptions.desaturated)
						or not visuallyEnabled,
					color = chromeOptions and chromeOptions.color,
				})
			end
		else
			GF.GFUI.SetControlCardChromeShown(cb, false)
			if cb._gfControlCardChrome then
				cb._gfControlCardChrome.localTexture = false
			end
			atlasApplied = atlasName and GF.GFUI.SetControlTextureState
				and GF.GFUI.SetControlTextureState(
					cb._gfSharedFilterCheckAtlas,
					visualState,
					atlasStates
				)
			if not atlasApplied then
				cb._gfSharedFilterCheckAtlas:SetTexture(nil)
			end
			if cb._gfSharedFilterCheckAtlas.SetDesaturated then
				cb._gfSharedFilterCheckAtlas:SetDesaturated(
					not visuallyEnabled
				)
			end
			if visuallyEnabled then
				cb._gfSharedFilterCheckAtlas:SetVertexColor(1, 1, 1, 1)
			else
				cb._gfSharedFilterCheckAtlas:SetVertexColor(
					disabledTint,
					disabledTint,
					disabledTint,
					disabledAlpha
				)
			end
		end
	end
	if cb._gfSharedFilterCheckMark then
		local showFallbackMark = atlasRequested and not atlasApplied
		cb._gfSharedFilterCheckMark:SetShown(
			checked and (
				cb._gfSharedFilterCheckShowMark ~= false
				or showFallbackMark
			)
		)
		if cb._gfSharedFilterCheckMark.SetDesaturated then
			cb._gfSharedFilterCheckMark:SetDesaturated(
				not visuallyEnabled
			)
		end
		if visuallyEnabled then
			cb._gfSharedFilterCheckMark:SetVertexColor(1, 0.86, 0.28, 1)
		else
			cb._gfSharedFilterCheckMark:SetVertexColor(
				disabledTint,
				disabledTint,
				disabledTint,
				disabledAlpha
			)
		end
	end
	if cb._gfSharedFilterCheckUpdateLabel then
		cb._gfSharedFilterCheckUpdateLabel(
			cb._gfSharedFilterCheckLabel,
			checked,
			visuallyEnabled,
			cb
		)
	end
end

function GF.GFUI.UpdateFilterCheckButton(cb)
	updateStyledFilterCheckButton(cb)
end

function GF.GFUI.SetFilterCheckButtonHovered(cb, hovered)
	if not cb then
		return
	end
	cb._gfSharedFilterCheckHovered = hovered and true or false
	updateStyledFilterCheckButton(cb)
end

function GF.GFUI.SetFilterCheckButtonVisualEnabled(cb, enabled)
	if not cb then
		return
	end
	cb._gfSharedFilterCheckVisualEnabled = enabled ~= false
	updateStyledFilterCheckButton(cb)
end

local function syncStyledFilterCheckButtonHover(cb)
	if not cb then
		return
	end
	local enabled = not cb.IsEnabled or cb:IsEnabled()
	local hovered = enabled
		and cb.IsMouseMotionFocus
		and cb:IsMouseMotionFocus() == true
	cb._gfSharedFilterCheckHovered = hovered and true or false
	updateStyledFilterCheckButton(cb)
end

local function clearStyledFilterCheckButtonHover(cb)
	if not cb then
		return
	end
	cb._gfSharedFilterCheckHovered = false
	updateStyledFilterCheckButton(cb)
end

local function layoutStyledFilterCheckButton(cb, width, height, markSize)
	local atlas = cb and cb._gfSharedFilterCheckAtlas
	if atlas then
		atlas:ClearAllPoints()
		atlas:SetSize(
			tonumber(cb._gfSharedFilterCheckAtlasWidth) or width,
			tonumber(cb._gfSharedFilterCheckAtlasHeight) or height
		)
		atlas:SetPoint(
			"CENTER",
			cb,
			"CENTER",
			tonumber(cb._gfSharedFilterCheckAtlasOffsetX) or 0,
			tonumber(cb._gfSharedFilterCheckAtlasOffsetY) or 0
		)
	end
	local mark = cb and cb._gfSharedFilterCheckMark
	if mark then
		mark:ClearAllPoints()
		mark:SetSize(markSize, markSize)
		mark:SetPoint(
			"CENTER",
			cb,
			"CENTER",
			tonumber(cb._gfSharedFilterCheckMarkOffsetX) or 0,
			tonumber(cb._gfSharedFilterCheckMarkOffsetY) or 0
		)
	end
end

function GF.GFUI.StyleFilterCheckButton(cb, opts)
	if not cb then
		return cb
	end
	opts = opts or {}
	GF.GFUI.InstallCheckButtonSounds(cb)
	local size = opts.size or 20
	local width = opts.width or size
	local height = opts.height or size
	local markSize = opts.markSize or 16
	cb:SetSize(width, height)
	if cb.SetHitRectInsets then
		cb:SetHitRectInsets(0, 0, 0, 0)
	end
	hideCheckButtonChrome(cb)
	if not cb._gfSharedFilterCheckStyled then
		local atlas = cb:CreateTexture(nil, "BORDER", nil, -6)
		atlas:SetAllPoints(cb)
		snapCheckTexture(atlas)
		cb._gfSharedFilterCheckAtlas = atlas

		local mark = cb:CreateTexture(nil, "ARTWORK")
		mark:SetPoint("CENTER", cb, "CENTER", 0, 0)
		mark:SetSize(markSize, markSize)
		mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
		snapCheckTexture(mark)
		cb._gfSharedFilterCheckMark = mark

		cb._gfSharedFilterOrigSetChecked = cb.SetChecked
		cb.SetChecked = function(self, checked, ...)
			self:_gfSharedFilterOrigSetChecked(checked, ...)
			updateStyledFilterCheckButton(self)
		end
		cb:HookScript("OnClick", updateStyledFilterCheckButton)
		cb:HookScript("OnShow", syncStyledFilterCheckButtonHover)
		cb:HookScript("OnHide", clearStyledFilterCheckButtonHover)
		cb:HookScript("OnEnable", syncStyledFilterCheckButtonHover)
		cb:HookScript("OnDisable", clearStyledFilterCheckButtonHover)
		cb:HookScript("OnEnter", syncStyledFilterCheckButtonHover)
		cb:HookScript("OnLeave", clearStyledFilterCheckButtonHover)
		cb._gfSharedFilterCheckStyled = true
	end
	if opts.atlasStates ~= nil then
		cb._gfSharedFilterCheckAtlasStates = opts.atlasStates
	end
	if opts.atlasChrome ~= nil then
		cb._gfSharedFilterCheckAtlasChrome =
			type(opts.atlasChrome) == "table" and opts.atlasChrome or nil
	elseif opts.atlasStates ~= nil then
		cb._gfSharedFilterCheckAtlasChrome = nil
	end
	if opts.localTexture ~= nil then
		cb._gfSharedFilterCheckUsesLocalAtlas =
			opts.localTexture == true
	elseif opts.atlasStates ~= nil then
		cb._gfSharedFilterCheckUsesLocalAtlas =
			usesFilterCheckTexture(opts.atlasStates)
	elseif cb._gfSharedFilterCheckUsesLocalAtlas == nil then
		cb._gfSharedFilterCheckUsesLocalAtlas = true
	end
	if opts.showMark ~= nil then
		cb._gfSharedFilterCheckShowMark = opts.showMark ~= false
	elseif cb._gfSharedFilterCheckShowMark == nil then
		cb._gfSharedFilterCheckShowMark = true
	end
	cb._gfSharedFilterCheckAtlasWidth =
		math.max(1, tonumber(opts.atlasWidth) or width)
	cb._gfSharedFilterCheckAtlasHeight =
		math.max(1, tonumber(opts.atlasHeight) or height)
	cb._gfSharedFilterCheckWidth = width
	cb._gfSharedFilterCheckHeight = height
	if opts.atlasOffsetX ~= nil then
		cb._gfSharedFilterCheckAtlasOffsetX =
			tonumber(opts.atlasOffsetX) or 0
	elseif cb._gfSharedFilterCheckAtlasOffsetX == nil then
		cb._gfSharedFilterCheckAtlasOffsetX = 0
	end
	if opts.atlasOffsetY ~= nil then
		cb._gfSharedFilterCheckAtlasOffsetY =
			tonumber(opts.atlasOffsetY) or 0
	elseif cb._gfSharedFilterCheckAtlasOffsetY == nil then
		cb._gfSharedFilterCheckAtlasOffsetY = 0
	end
	if opts.markOffsetX ~= nil then
		cb._gfSharedFilterCheckMarkOffsetX =
			tonumber(opts.markOffsetX) or 0
	elseif cb._gfSharedFilterCheckMarkOffsetX == nil then
		cb._gfSharedFilterCheckMarkOffsetX = 0
	end
	if opts.markOffsetY ~= nil then
		cb._gfSharedFilterCheckMarkOffsetY =
			tonumber(opts.markOffsetY) or 0
	elseif cb._gfSharedFilterCheckMarkOffsetY == nil then
		cb._gfSharedFilterCheckMarkOffsetY = 0
	end
	layoutStyledFilterCheckButton(cb, width, height, markSize)
	cb._gfSharedFilterCheckLabel = opts.label
	cb._gfSharedFilterCheckUpdateLabel = opts.updateLabel
	if opts.disabledTint ~= nil then
		cb._gfSharedFilterCheckDisabledTint =
			tonumber(opts.disabledTint)
	end
	if opts.disabledAlpha ~= nil then
		cb._gfSharedFilterCheckDisabledAlpha =
			tonumber(opts.disabledAlpha)
	end
	updateStyledFilterCheckButton(cb)
	return cb
end

function GF.GFUI.CreateFilterCheckButton(parent, opts)
	opts = opts or {}
	local cb = CreateFrame("CheckButton", opts.name, parent)
	return GF.GFUI.StyleFilterCheckButton(cb, opts)
end

local function tryLoadQueueStatusFrameUI()
	if _G.EyeTemplateMixin then
		return true
	end
	if LoadAddOnWithErrorHandling then
		local ok = pcall(LoadAddOnWithErrorHandling, "Blizzard_QueueStatusFrame")
		if ok and _G.EyeTemplateMixin then
			return true
		end
	end
	if C_AddOns and C_AddOns.LoadAddOn then
		local ok = pcall(C_AddOns.LoadAddOn, "Blizzard_QueueStatusFrame")
		if ok and _G.EyeTemplateMixin then
			return true
		end
	end
	if UIParentLoadAddOn then
		local ok = pcall(UIParentLoadAddOn, "Blizzard_QueueStatusFrame")
		if ok and _G.EyeTemplateMixin then
			return true
		end
	end
	if LoadAddOn then
		local ok = pcall(LoadAddOn, "Blizzard_QueueStatusFrame")
		if ok and _G.EyeTemplateMixin then
			return true
		end
	end
	return _G.EyeTemplateMixin ~= nil
end

function GF.GFUI.TryLoadQueueStatusFrameUI()
	return tryLoadQueueStatusFrameUI()
end

local function getClassColor()
	local classTag = select(2, UnitClass("player"))
	local colors = CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
	local color = colors and classTag and colors[classTag]
	if color then
		return color.r or 1, color.g or 0.82, color.b or 0
	end
	return 1, 0.82, 0
end

function GF.GFUI.GetClassColor()
	return getClassColor()
end

local function applySystemPanelTitleStyle(fontString)
	if not fontString then
		return
	end
	if fontString.SetFontObject and _G.GameFontNormal then
		fontString:SetFontObject(_G.GameFontNormal)
	end
	if fontString.SetTextColor and _G.NORMAL_FONT_COLOR and _G.NORMAL_FONT_COLOR.GetRGB then
		fontString:SetTextColor(_G.NORMAL_FONT_COLOR:GetRGB())
	elseif fontString.SetTextColor then
		fontString:SetTextColor(1, 0.82, 0, 1)
	end
end

local function centerSystemPanelTitle(frame, fontString)
	if not frame or not fontString then
		return
	end
	fontString:ClearAllPoints()
	fontString:SetPoint("TOP", frame, "TOP", 0, GF.MAIN_WINDOW_TITLE_OFFSET_Y or -6)
	fontString:SetJustifyH("CENTER")
end

local function resolveSystemPanelTitleText(frame)
	if not frame then
		return nil
	end
	return (frame.NineSlice and frame.NineSlice.Text)
		or frame.TitleText
		or (frame.TitleContainer and frame.TitleContainer.TitleText)
		or (frame.GetName and _G[(frame:GetName() or "") .. "TitleText"])
end

-- 公共按钮皮肤与刷新图标见 ButtonSkin.lua。
function GF.GFUI.InstallMainWindowSkin(frame)
	if not frame then
		return
	end
	if not frame._gfMainWindowSkin then
		if frame.Bg and frame.Bg.Hide then
			frame.Bg:Hide()
		end
		local pieces = {}
		local shellColor = GF.MAIN_WINDOW_BACKGROUND_COLOR
			or { 0, 0, 0, 0.82 }
		for index = 1, 3 do
			local piece = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
			paint(piece,
				shellColor[1] or 0,
				shellColor[2] or 0,
				shellColor[3] or 0,
				shellColor[4] or 0.82)
			pieces[index] = piece
		end
		local cornerRadius = 1
		local inset = GF.MAIN_WINDOW_BACKGROUND_INSET or 2
		pieces[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", inset + cornerRadius, -inset)
		pieces[1]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(inset + cornerRadius), -inset)
		pieces[1]:SetHeight(cornerRadius)
		pieces[2]:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -(inset + cornerRadius))
		pieces[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset + cornerRadius)
		pieces[3]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset + cornerRadius, inset)
		pieces[3]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(inset + cornerRadius), inset)
		pieces[3]:SetHeight(cornerRadius)
		frame._gfMainWindowPieces = pieces
		frame._gfMainWindowSkin = true
	end
	if GF.GFUI.InstallMainWindowBodySkin then
		GF.GFUI.InstallMainWindowBodySkin(frame)
	end
end

local function resolvePanelSkinSpec(panelSkin)
	local defaultValue = GF.PANEL_SKIN_DEFAULT or "default"
	local defaultSpec
	for _, option in ipairs(GF.PANEL_SKIN_OPTIONS or {}) do
		if option.value == defaultValue then
			defaultSpec = option
		end
		if option.value == panelSkin then
			return option
		end
	end
	return defaultSpec or {
		value = defaultValue,
	}
end

local function isRegionShown(region)
	if not region then
		return false
	end
	if region.IsShown then
		local ok, shown = pcall(region.IsShown, region)
		if ok then
			return shown == true
		end
	end
	return true
end

local function setRegionShown(region, shown)
	if not region then
		return
	end
	if region.SetShown then
		region:SetShown(shown == true)
	elseif shown and region.Show then
		region:Show()
	elseif not shown and region.Hide then
		region:Hide()
	end
end

-- PANEL_BACKGROUND_COLOR is translucent in Blizzard's SettingsFrameTemplate.
-- Remove only the outer GroupFinder black shell while that skin is active.
-- panelBackplate/layoutHost owns independent content chrome; its background,
-- decoration, border, alpha and visibility must remain completely untouched.
local function applySystemPanelCompositing(frame, enabled)
	if not frame then
		return
	end
	local state = frame._gfSystemPanelCompositingState
	local underlays = frame._gfPanelSkinUnderlayRegions
		or frame._gfMainWindowPieces or {}
	if enabled then
		if not state then
			state = {}
			frame._gfSystemPanelCompositingState = state
		end
		if not state.underlays then
			state.underlays = {}
			for index, piece in ipairs(underlays) do
				state.underlays[index] = isRegionShown(piece)
			end
		end
		for _, piece in ipairs(underlays) do
			setRegionShown(piece, false)
		end
		return
	end

	if not state then
		return
	end
	for index, piece in ipairs(underlays) do
		setRegionShown(piece, state.underlays
			and state.underlays[index] ~= false)
	end
	frame._gfSystemPanelCompositingState = nil
end

function GF.GFUI.ApplyMainWindowBodySkin(frame, panelSkin)
	local background = frame and frame._gfMainWindowBodySkin
	if not background then
		return false
	end
	if panelSkin == nil and GF.GetPanelSkin then
		panelSkin = GF.GetPanelSkin()
	end
	local defaultValue = GF.PANEL_SKIN_DEFAULT or "default"
	local spec = resolvePanelSkinSpec(panelSkin)
	if spec.value == defaultValue then
		applySystemPanelCompositing(frame, false)
		background:Hide()
		return true, defaultValue
	end
	local solidColor = spec.color
	local colorKey = spec.colorKey
	if type(solidColor) == "table"
		or type(colorKey) == "string" and colorKey ~= ""
	then
		local color
		if type(colorKey) == "string" and colorKey ~= "" then
			color = _G and _G[colorKey]
		end
		if type(color) ~= "table" then
			color = solidColor
		end
		local ok, red, green, blue, alpha
		if type(color) == "table"
			and type(color.GetRGBA) == "function"
		then
			ok, red, green, blue, alpha = pcall(color.GetRGBA, color)
		elseif type(color) == "table" then
			red = color.r or color[1]
			green = color.g or color[2]
			blue = color.b or color[3]
			alpha = color.a or color[4]
			ok = true
		end
		if not ok or type(red) ~= "number" or type(green) ~= "number"
			or type(blue) ~= "number" or type(alpha) ~= "number"
			or not background.SetColorTexture
		then
			applySystemPanelCompositing(frame, false)
			background:Hide()
			return true, defaultValue
		end
		local painted = pcall(
			background.SetColorTexture, background, red, green, blue, alpha)
		if not painted then
			applySystemPanelCompositing(frame, false)
			background:Hide()
			return true, defaultValue
		end
		if background.SetDesaturated then
			background:SetDesaturated(false)
		end
		background:SetVertexColor(1, 1, 1, 1)
		background:SetAlpha(spec.alpha or 1)
		applySystemPanelCompositing(
			frame, spec.usesSystemPanelCompositing == true)
		background:Show()
		return true, spec.value
	end
	if type(spec.atlas) ~= "string"
		or spec.atlas == ""
	then
		applySystemPanelCompositing(frame, false)
		background:Hide()
		return true, defaultValue
	end
	local applied = trySetAtlas(
		background, spec.atlas, false, nil, true)
	if not applied then
		applySystemPanelCompositing(frame, false)
		background:Hide()
		return true, defaultValue
	end
	if background.SetDesaturated then
		background:SetDesaturated(false)
	end
	background:SetVertexColor(1, 1, 1, 1)
	background:SetAlpha(spec.alpha or 1)
	applySystemPanelCompositing(frame, false)
	background:Show()
	return true, spec.value
end

function GF.GFUI.InstallMainWindowBodySkin(frame)
	if not frame then
		return nil
	end
	if frame._gfMainWindowBodySkin then
		return frame._gfMainWindowBodySkin
	end
	-- The texture belongs to the target frame.  The main-frame installation
	-- leaves panelBackplate/layoutHost independent; registered satellite
	-- windows receive their own texture and never share the main-frame region.
	local background = frame:CreateTexture(
		nil, "BACKGROUND", nil, -7)
	local anchor = frame._gfPanelSkinAnchorRegion
	if anchor and background.SetAllPoints then
		background:SetAllPoints(anchor)
	else
		local inset = GF.MAIN_WINDOW_BACKGROUND_INSET or 2
		background:SetPoint(
			"TOPLEFT",
			frame,
			"TOPLEFT",
			inset,
			-(GF.FRAME_TITLE_TOP or 24))
		background:SetPoint(
			"BOTTOMRIGHT",
			frame,
			"BOTTOMRIGHT",
			-inset,
			inset)
	end
	background:Hide()
	frame._gfMainWindowBodySkin = background
	GF.GFUI.ApplyMainWindowBodySkin(frame)
	return background
end

local satellitePanelSkinFrames = setmetatable({}, { __mode = "k" })

function GF.GFUI.RegisterSatellitePanelSkin(frame)
	if not frame then
		return false
	end
	local bodyFill = frame.gfBodyBg and frame.gfBodyBg.fill
	if bodyFill then
		frame._gfPanelSkinAnchorRegion = bodyFill
		frame._gfPanelSkinUnderlayRegions = { bodyFill }
	end
	local background = GF.GFUI.InstallMainWindowBodySkin(frame)
	if not background then
		return false
	end
	frame._gfSatellitePanelSkinRegistered = true
	satellitePanelSkinFrames[frame] = true
	return true
end

function GF.GFUI.ApplySatellitePanelSkins(panelSkin)
	local appliedAll = true
	for frame in pairs(satellitePanelSkinFrames) do
		local applied = GF.GFUI.ApplyMainWindowBodySkin(frame, panelSkin)
		if applied ~= true then
			appliedAll = false
		end
	end
	return appliedAll
end

function GF.GFUI.InstallPanelBackplate(panel)
	if not panel or panel._gfPanelBackplate then
		return
	end
	local background = panel:CreateTexture(nil, "BACKGROUND", nil, -8)
	local decorativeBackground = panel:CreateTexture(nil, "BACKGROUND", nil, -7)
	local borderFrame = CreateFrame("Frame", nil, panel)
	local border = borderFrame:CreateTexture(nil, "ARTWORK")
	-- Atlas assignment may return before its pixels finish streaming. Load
	-- this fixed chrome during hidden construction so it cannot pop in after
	-- the rest of the window has already started its shared reveal.
	for _, texture in ipairs({ decorativeBackground, border }) do
		if type(texture.SetBlockingLoadsRequested) == "function" then
			texture:SetBlockingLoadsRequested(true)
		end
	end
	-- These stretched surfaces move together with the window. Independent
	-- pixel rounding on the thin border can blink at fractional UI positions.
	for _, texture in ipairs({ background, decorativeBackground, border }) do
		setNativeAtlasSampling(texture, false)
	end
	panel._gfPanelBackground = background
	panel._gfPanelDecorativeBackground = decorativeBackground
	panel._gfPanelBorderFrame = borderFrame
	panel._gfPanelBorder = border

	local insetL = GF.MAIN_PANEL_BACKPLATE_BG_INSET_LEFT or 5
	local insetR = GF.MAIN_PANEL_BACKPLATE_BG_INSET_RIGHT or 5
	local insetT = GF.MAIN_PANEL_BACKPLATE_BG_INSET_TOP or 2
	local insetB = GF.MAIN_PANEL_BACKPLATE_BG_INSET_BOTTOM or 10
	background:SetPoint("TOPLEFT", panel, "TOPLEFT", insetL, -insetT)
	background:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -insetR, insetB)
	local bgColor = GF.MAIN_PANEL_BACKPLATE_BG_COLOR or { 0, 0, 0, 1 }
	paint(background, bgColor[1] or 0, bgColor[2] or 0, bgColor[3] or 0, bgColor[4] or 1)

	borderFrame:SetPoint("TOPLEFT", panel, "TOPLEFT", -8, 12)
	borderFrame:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 8, GF.MAIN_PANEL_BORDER_BOTTOM_OFFSET or -6)
	borderFrame:EnableMouse(false)
	borderFrame:SetFrameLevel(panel:GetFrameLevel() + 12)

	local decorativeInsetL = GF.MAIN_PANEL_DECORATIVE_BACKGROUND_INSET_LEFT or 15
	local decorativeInsetR = GF.MAIN_PANEL_DECORATIVE_BACKGROUND_INSET_RIGHT or 15
	local decorativeInsetT = GF.MAIN_PANEL_DECORATIVE_BACKGROUND_INSET_TOP or 16
	local decorativeInsetB = GF.MAIN_PANEL_DECORATIVE_BACKGROUND_INSET_BOTTOM or 14
	decorativeBackground:SetPoint(
		"TOPLEFT",
		borderFrame,
		"TOPLEFT",
		decorativeInsetL,
		-decorativeInsetT)
	decorativeBackground:SetPoint(
		"BOTTOMRIGHT",
		borderFrame,
		"BOTTOMRIGHT",
		-decorativeInsetR,
		decorativeInsetB)
	if trySetAtlas(
		decorativeBackground,
		GF.MAIN_PANEL_DECORATIVE_BACKGROUND_ATLAS
			or "transmog-tabs-frame-bg",
		false,
		nil,
		true
	) then
		if decorativeBackground.SetDesaturated then
			decorativeBackground:SetDesaturated(false)
		end
		decorativeBackground:SetVertexColor(1, 1, 1, 1)
		decorativeBackground:SetAlpha(
			GF.MAIN_PANEL_DECORATIVE_BACKGROUND_ALPHA or 0.30)
		decorativeBackground:Show()
	else
		decorativeBackground:Hide()
	end

	border:SetAllPoints(borderFrame)
	trySetAtlas(
		border,
		GF.MAIN_PANEL_DECORATIVE_BORDER_ATLAS or "transmog-tabs-frame",
		false)
	border:SetVertexColor(1, 1, 1, 1)

	panel._gfPanelBackplate = true
end

local function isFrameEffectivelyShown(frame)
	if not frame then
		return false
	end
	if frame.IsVisible then
		return frame:IsVisible()
	end
	return frame:IsShown()
end

local function syncExternalChromeVisibility(frame, backgroundFrame, owner)
	if not frame or not backgroundFrame then
		return
	end
	local function sync()
		backgroundFrame:SetShown(isFrameEffectivelyShown(frame))
	end
	frame:HookScript("OnShow", sync)
	frame:HookScript("OnHide", sync)
	if owner and owner ~= frame and owner.HookScript then
		owner:HookScript("OnShow", sync)
		owner:HookScript("OnHide", sync)
	end
	sync()
end

local function syncExternalChromeFrameLevel(backgroundFrame, backgroundParent, opts, defaultOffset)
	local levelOwner = opts.frameLevelOwner or backgroundParent
	local offset = opts.frameLevelOffset
	if offset == nil then offset = defaultOffset end
	local function sync()
		backgroundFrame:SetFrameLevel(math.max((levelOwner:GetFrameLevel() or 1) + offset, 1))
	end
	sync()
	if opts.frameLevelOwner or levelOwner ~= backgroundParent then
		-- Explicit chrome owners also synchronize their local, clipped layers.
		backgroundFrame:HookScript("OnShow", sync)
		hooksecurefunc(levelOwner, "SetFrameLevel", sync)
	end
end

local function defaultBrowseChromeParent(owner)
	local main = GF.MainFrame
	if not main then return owner end
	local page, ancestor = main.pageContentHost, owner
	while page and ancestor do
		if ancestor == page then return page end
		ancestor = type(ancestor.GetParent) == "function" and ancestor:GetParent() or nil
	end
	return main.layoutHost or owner
end

function GF.GFUI.InstallBrowseHeaderChrome(frame, opts)
	if not frame or frame._gfBrowseHeaderChrome then
		return
	end
	opts = type(opts) == "table" and opts or {}
	frame._gfBrowseHeaderChrome = true
	local owner = frame:GetParent() or frame
	local backgroundParent = opts.backgroundParent or defaultBrowseChromeParent(owner)
	local backgroundFrame = CreateFrame("Frame", nil, backgroundParent)
	local backgroundInsetLeft = opts.backgroundInsetLeft
	if backgroundInsetLeft == nil then
		backgroundInsetLeft = GF.TABLE_HEADER_STYLE.backgroundInsetLeft or 0
	end
	backgroundFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", backgroundInsetLeft, 0)
	backgroundFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
	syncExternalChromeFrameLevel(backgroundFrame, backgroundParent, opts,
		GF.TABLE_HEADER_STYLE.backgroundFrameLevelOffset or 1)
	syncExternalChromeVisibility(frame, backgroundFrame, owner)
	local background = backgroundFrame:CreateTexture(nil, "BACKGROUND", nil, 1)
	background:SetAllPoints(backgroundFrame)
	if not trySetAtlas(background, GF.TABLE_HEADER_STYLE.backgroundAtlas or "housefinder_header-bg-gradient", false) then
		background:SetTexture(WHITE)
		if background.SetGradientAlpha then
			background:SetGradientAlpha("VERTICAL", 0.22, 0.08, 0.02, 0.95, 0.04, 0.015, 0.005, 0.95)
		else
			background:SetVertexColor(0.12, 0.05, 0.01, 0.95)
		end
	end
	frame._gfBrowseHeaderBackgroundFrame = backgroundFrame
	frame._gfBrowseHeaderBackground = background
end

local function flipTextureVertically(texture)
	if not texture or not texture.GetTexCoord or not texture.SetTexCoord then
		return
	end
	local ulx, uly, llx, lly, urx, ury, lrx, lry = texture:GetTexCoord()
	if lry ~= nil then
		texture:SetTexCoord(llx, lly, ulx, uly, lrx, lry, urx, ury)
	elseif lly ~= nil then
		texture:SetTexCoord(ulx, uly, lly, llx)
	end
end

local function createBrowseControlBackground(parent, anchor)
	local background = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
	background:SetAllPoints(anchor)
	-- Keep the continuous atlas on its geometric edge at fractional UI scales.
	if background.SetSnapToPixelGrid then background:SetSnapToPixelGrid(false) end
	if background.SetTexelSnappingBias then background:SetTexelSnappingBias(0) end
	if trySetAtlas(background, GF.BROWSE_CONTROL_BACKGROUND_ATLAS or GF.BROWSE_HEADER_BACKGROUND_ATLAS or "housefinder_header-bg-gradient", false) then
		flipTextureVertically(background)
		background:SetAlpha(GF.BROWSE_CONTROL_BACKGROUND_ALPHA or 1)
	else
		background:SetTexture(WHITE)
		if background.SetGradientAlpha then
			background:SetGradientAlpha("VERTICAL", 0.04, 0.015, 0.005, 0.95, 0.22, 0.08, 0.02, 0.95)
		else
			background:SetVertexColor(0.12, 0.05, 0.01, 0.95)
		end
	end
	return background
end

function GF.GFUI.InstallBrowseControlBarChrome(frame, opts)
	if not frame or frame._gfBrowseControlChrome then
		return
	end
	opts = opts or {}
	frame._gfBrowseControlChrome = true
	local owner = frame:GetParent() or frame
	local backgroundParent = opts.backgroundParent or defaultBrowseChromeParent(owner)
	local localParent = opts.clipWithOwner and frame or backgroundParent
	local backgroundFrame = CreateFrame("Frame", nil, localParent)
	local leftInset = opts.leftInset
	if leftInset == nil then
		leftInset = (GF.CONTENT_SCROLL_INSET_L or 0) + (GF.BROWSE_HEADER_BACKGROUND_INSET_L or 0)
	end
	local rightInset = opts.rightInset
	if rightInset == nil then
		rightInset = GF.CONTENT_SCROLL_INSET_R or 0
	end
	local y = opts.topOffset
	if y == nil then
		y = GF.BROWSE_CONTROL_BACKGROUND_OFFSET_Y or GF.SUBTITLE_CONTROL_TOP_OFFSET or 0
	end
	backgroundFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", leftInset, y)
	if opts.height then
		backgroundFrame:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -rightInset, y)
		backgroundFrame:SetHeight(opts.height)
	else
		-- A footer's atlas spans its whole control area, including any top
		-- overhang. Follow dynamic font-driven heights on management pages.
		backgroundFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -rightInset, 0)
	end
	syncExternalChromeFrameLevel(backgroundFrame, localParent, opts,
		GF.BROWSE_HEADER_BACKGROUND_FRAME_LEVEL_OFFSET or 1)
	syncExternalChromeVisibility(frame, backgroundFrame, owner)
	local background = createBrowseControlBackground(backgroundFrame, backgroundFrame)
	-- MainFrame includes the left overhang inside contentClip. Keep one
	-- texture/clip transform across the junction; a separate external strip
	-- is rasterized one pixel higher at some scales even with identical UVs.
	frame._gfBrowseControlBackgroundFrame = backgroundFrame
	frame._gfBrowseControlBackground = background
end

function GF.GFUI.CreatePanelBackplate(parent)
	local panel = createFrameWithTemplateOptions("Frame", nil, parent, { "BackdropTemplate" })
	panel:SetPoint("TOPLEFT", parent, "TOPLEFT", GF.MAIN_PANEL_INSET_LEFT or 26, -(GF.MAIN_PANEL_INSET_TOP or 64))
	panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -(GF.MAIN_PANEL_INSET_RIGHT or 26), GF.MAIN_PANEL_INSET_BOTTOM or 26)
	panel:SetFrameLevel(parent:GetFrameLevel() + 11)
	GF.GFUI.InstallPanelBackplate(panel)
	return panel
end

local function stopRecruitEyeAnimation(eye)
	if not eye then
		return
	end
	local nativeEye = eye.Eye or eye
	if nativeEye.StopAnimating then
		pcall(nativeEye.StopAnimating, nativeEye)
	elseif eye.StopAnimating then
		pcall(eye.StopAnimating, eye)
	end
	if nativeEye.texture then
		nativeEye.texture:Hide()
	end
	eye._gfRecruitEyeLooping = nil
end

local function startRecruitEyeAnimation(eye)
	if not eye then
		return false
	end
	local nativeEye = eye.Eye or eye
	if nativeEye.texture then
		nativeEye.texture:Hide()
	end
	if nativeEye.StartSearchingAnimation then
		local ok = pcall(nativeEye.StartSearchingAnimation, nativeEye)
		if ok then
			eye._gfRecruitEyeLooping = true
			return true
		end
	end
	if eye.StartSearchingAnimation then
		local ok = pcall(eye.StartSearchingAnimation, eye)
		if ok then
			eye._gfRecruitEyeLooping = true
			return true
		end
	end
	if nativeEye.StartFoundAnimationLoop then
		local ok = pcall(nativeEye.StartFoundAnimationLoop, nativeEye)
		if ok then
			eye._gfRecruitEyeLooping = true
			return true
		end
	end
	if eye.StartFoundAnimationLoop then
		local ok = pcall(eye.StartFoundAnimationLoop, eye)
		if ok then
			eye._gfRecruitEyeLooping = true
			return true
		end
	end
	return false
end

function GF.GFUI.InstallRecruitEyeLogo(frame)
	if not frame or frame._gfRecruitEyeLogo then
		return frame and frame._gfRecruitEyeLogo
	end
	local portraitContainer = frame.PortraitContainer
	local parent = portraitContainer or frame
	local anchor = portraitContainer and portraitContainer.portrait or parent
	if not parent or not anchor then
		return nil
	end
	if portraitContainer and portraitContainer.portrait then
		local portrait = portraitContainer.portrait
		portrait:SetTexture(nil)
		portrait:SetAlpha(0)
		portrait:Hide()
		portrait:ClearAllPoints()
		portrait:SetSize(63, 63)
		portrait:SetPoint("TOPLEFT", portraitContainer, "TOPLEFT", -6, 8.5)
		if portraitContainer.CircleMask then
			portraitContainer.CircleMask:ClearAllPoints()
			portraitContainer.CircleMask:SetPoint("TOPLEFT", portraitContainer, "TOPLEFT", -3, 7)
			portraitContainer.CircleMask:SetPoint("BOTTOMRIGHT", portraitContainer, "TOPLEFT", 55, -51)
		end
	end

	local host = CreateFrame("Frame", nil, parent)
	host:SetSize(GF.MAIN_WINDOW_EYE_HOST_SIZE or 68, GF.MAIN_WINDOW_EYE_HOST_SIZE or 68)
	host:SetPoint("CENTER", anchor, "CENTER", 0, 0)
	host:SetFrameLevel((parent.GetFrameLevel and parent:GetFrameLevel() or frame:GetFrameLevel()) + 30)
	host:EnableMouse(false)
	host._gfRecruitEyeLogo = true

	local blackFill = host:CreateTexture(nil, "BACKGROUND")
	blackFill:SetPoint("CENTER")
	blackFill:SetSize(GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54, GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54)
	paint(blackFill, 0, 0, 0, 1)
	if host.CreateMaskTexture and blackFill.AddMaskTexture then
		local mask = host:CreateMaskTexture()
		mask:SetTexture(GF.MAIN_WINDOW_EYE_BACKGROUND_MASK or "Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetPoint("CENTER", blackFill, "CENTER", 0, 0)
		mask:SetSize(GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54, GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54)
		pcall(blackFill.AddMaskTexture, blackFill, mask)
		host.BlackFillMask = mask
	elseif portraitContainer and portraitContainer.CircleMask and blackFill.AddMaskTexture then
		pcall(blackFill.AddMaskTexture, blackFill, portraitContainer.CircleMask)
	end
	host.BlackFill = blackFill

	local staticEye = host:CreateTexture(nil, "ARTWORK")
	staticEye:SetPoint("CENTER", host, "CENTER", 0, 1)
	staticEye:SetSize(GF.MAIN_WINDOW_LOGO_SIZE or GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54, GF.MAIN_WINDOW_LOGO_SIZE or GF.MAIN_WINDOW_EYE_BACKGROUND_SIZE or 54)
	local logoPath = GF.MAIN_WINDOW_LOGO_TEXTURE or GF.ADDON_LOGO_TEXTURE
	local logoOk = pcall(staticEye.SetTexture, staticEye, logoPath)
	if not logoOk and not trySetAtlas(staticEye, "groupfinder-eye-single", false) then
		staticEye:SetTexture(GF.ADDON_LOGO_TEXTURE)
	end
	staticEye:SetTexCoord(0, 1, 0, 1)
	staticEye:Show()
	host.StaticEye = staticEye

	if tryLoadQueueStatusFrameUI() then
		local ok, eye = pcall(CreateFrame, "Frame", nil, host, "EyeTemplate")
		if ok and eye then
			eye:SetSize(GF.MAIN_WINDOW_EYE_SIZE or 44, GF.MAIN_WINDOW_EYE_SIZE or 44)
			-- EyeTemplate's flipbook textures are fixed at 44px; scale the whole
			-- animation under the higher portrait ring, which covers its silver rim.
			eye:SetScale(GF.MAIN_WINDOW_EYE_SCALE or 1.378)
			eye:SetPoint("CENTER", host, "CENTER", 0, 0)
			eye:SetFrameLevel(host:GetFrameLevel() + 5)
			eye:Hide()
			if eye.texture then
				eye.texture:Hide()
			end
			host.Eye = eye
		end
	end

	frame._gfRecruitEyeLogo = host
	return host
end

function GF.GFUI.SetRecruitEyeLogoActive(frame, active)
	local host = GF.GFUI.InstallRecruitEyeLogo(frame)
	if not host then
		return
	end
	active = active == true
	host:Show()
	if host.BlackFill then
		host.BlackFill:Show()
	end
	if active then
		if host.StaticEye then
			host.StaticEye:Hide()
		end
		if host.Eye then
			host.Eye:SetAlpha(1)
			host.Eye:SetScale(GF.MAIN_WINDOW_EYE_SCALE or 1.378)
			host.Eye:Show()
			if not host.Eye._gfRecruitEyeLooping and not startRecruitEyeAnimation(host.Eye) then
				host.Eye:Hide()
				if host.StaticEye then
					host.StaticEye:Show()
				end
			end
		elseif host.StaticEye then
			host.StaticEye:Show()
		end
	else
		if host.Eye then
			stopRecruitEyeAnimation(host.Eye)
			host.Eye:SetAlpha(1)
			host.Eye:SetScale(GF.MAIN_WINDOW_EYE_SCALE or 1.378)
			host.Eye:Hide()
		end
		if host.StaticEye then
			host.StaticEye:Show()
		end
	end
	host._gfRecruitEyeActive = active
end

local function assignOptionsTabAtlasKeys(button)
	button.upLeftTexture = OPTIONS_TAB_ATLASES.up.left
	button.upMiddleTexture = OPTIONS_TAB_ATLASES.up.middle
	button.upRightTexture = OPTIONS_TAB_ATLASES.up.right
	button.overLeftTexture = OPTIONS_TAB_ATLASES.up.left
	button.overMiddleTexture = OPTIONS_TAB_ATLASES.up.middle
	button.overRightTexture = OPTIONS_TAB_ATLASES.up.right
	button.selectedLeftTexture = OPTIONS_TAB_ATLASES.selected.left
	button.selectedMiddleTexture = OPTIONS_TAB_ATLASES.selected.middle
	button.selectedRightTexture = OPTIONS_TAB_ATLASES.selected.right
end

local function ensureNativeTabPieces(button)
	if not button.Left then
		button.Left = button:CreateTexture(nil, "BACKGROUND")
		button.Left:SetPoint("BOTTOMLEFT")
	end
	if not button.Right then
		button.Right = button:CreateTexture(nil, "BACKGROUND")
		button.Right:SetPoint("BOTTOMRIGHT")
	end
	if not button.Middle then
		button.Middle = button:CreateTexture(nil, "BACKGROUND")
		button.Middle:SetPoint("TOPLEFT", button.Left, "TOPRIGHT")
		button.Middle:SetPoint("TOPRIGHT", button.Right, "TOPLEFT")
	end
	if not button.Text then
		button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	end
	if button._gfTopTabStyle and not button.SelectedHighlight then
		local selectedHighlight = CreateFrame("Frame", nil, button)
		selectedHighlight:SetFrameLevel(button._gfSelectedHighlightFrameLevel or (button:GetFrameLevel() + 10))
		selectedHighlight:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 2, 5)
		selectedHighlight:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 5)
		selectedHighlight:SetHeight(1)
		selectedHighlight:Hide()
		local highlight = selectedHighlight:CreateTexture(nil, "ARTWORK")
		highlight:SetAllPoints(selectedHighlight)
		trySetAtlas(highlight, "transmog-tab-hl", false)
		highlight:SetVertexColor(1, 1, 1, 1)
		selectedHighlight.Highlight = highlight
		button.SelectedHighlight = selectedHighlight
	end
end

local function updateNativeTabAtlas(button)
	if not button or button._gfTopTabStyle then
		return
	end
	local atlasSet = button._gfSelected and OPTIONS_TAB_ATLASES.selected or OPTIONS_TAB_ATLASES.up
	trySetAtlas(button.Left, atlasSet.left, true)
	trySetAtlas(button.Middle, atlasSet.middle, true)
	trySetAtlas(button.Right, atlasSet.right, true)
end

local function setNativeTabText(button, text)
	button.Text:SetText(text or "")
	button.Text:SetWidth(0)
	local textWidth = button.Text:GetStringWidth() or 0
	if button._gfTopTabStyle then
		local width = math.max(GF.MAIN_PANEL_TAB_MIN_WIDTH or 95, textWidth + 30)
		width = math.min(GF.MAIN_PANEL_TAB_MAX_WIDTH or 170, width)
		button:SetSize(width, GF.MAIN_PANEL_TAB_HEIGHT or 32)
		button.Text:SetWidth(math.max(1, width - 10))
	else
		button:SetSize(math.max(GF.MAIN_PANEL_TAB_MIN_WIDTH or 95, textWidth + 40), GF.MAIN_PANEL_TAB_HEIGHT or 32)
	end
	if GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor then
		GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor(button)
	end
end

function GF.GFUI.SetNativeTabText(button, text)
	if button and button.Text then
		setNativeTabText(button, text)
	end
end

function GF.GFUI.ShouldShowVersionedNewFeature(introducedInVersion, hideAtVersion)
	if type(introducedInVersion) ~= "string"
		or type(hideAtVersion) ~= "string"
	then
		return false
	end
	local service = GF.VersionDiscoveryService
	local compare = service and service.CompareFeatureVersions
	local getInstalledVersion = service and service.GetInstalledFeatureVersion
	if type(compare) ~= "function"
		or type(getInstalledVersion) ~= "function"
	then
		return false
	end
	local ok, currentVersion = pcall(getInstalledVersion)
	if not ok or type(currentVersion) ~= "string" then
		return false
	end
	local function compareSafe(left, right)
		local compared, result = pcall(compare, left, right)
		return compared and result or nil
	end
	local windowOrder = compareSafe(introducedInVersion, hideAtVersion)
	local fromStart = compareSafe(currentVersion, introducedInVersion)
	local beforeEnd = compareSafe(currentVersion, hideAtVersion)
	return windowOrder == -1
		and fromStart ~= nil and fromStart >= 0
		and beforeEnd ~= nil and beforeEnd < 0
end

local function readRegionNumber(region, methodName)
	local method = region and region[methodName]
	if type(method) ~= "function" then
		return nil
	end
	local ok, rawValue = pcall(method, region)
	if not ok then
		return nil
	end
	local numberOK, value = pcall(tonumber, rawValue)
	return numberOK and value or nil
end

local function getVisibleLabelSize(label)
	local width = readRegionNumber(label, "GetUnboundedStringWidth")
		or readRegionNumber(label, "GetStringWidth")
		or 0
	local height = readRegionNumber(label, "GetStringHeight") or 0
	local regionWidth = readRegionNumber(label, "GetWidth")
	local regionHeight = readRegionNumber(label, "GetHeight")
	if regionWidth and regionWidth > 0 then
		width = math.min(width, regionWidth)
	end
	if regionHeight and regionHeight > 0 then
		height = math.min(height, regionHeight)
	end
	return math.max(0, width), math.max(0, height)
end

function GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor(owner)
	local badge = owner and owner._gfVersionedNewFeatureBadge
	local anchor = badge and badge._gfTextAnchor
	local label = anchor and anchor.label
	if not (badge and label) then
		return
	end
	local textWidth, textHeight = getVisibleLabelSize(label)
	local relativePoint = tostring(anchor.relativePoint or "LEFT"):upper()
	local relativeX, relativeY = 0, 0
	if relativePoint:find("LEFT", 1, true) then
		relativeX = -textWidth / 2
	elseif relativePoint:find("RIGHT", 1, true) then
		relativeX = textWidth / 2
	end
	if relativePoint:find("TOP", 1, true) then
		relativeY = textHeight / 2
	elseif relativePoint:find("BOTTOM", 1, true) then
		relativeY = -textHeight / 2
	end
	badge:ClearAllPoints()
	badge:SetPoint(
		anchor.point or "BOTTOMRIGHT",
		label,
		"CENTER",
		(anchor.offsetX or 0) + relativeX,
		(anchor.offsetY or 0) + relativeY
	)
end

function GF.GFUI.InstallVersionedNewFeatureBadge(owner, label, options)
	options = options or {}
	if not owner or owner._gfVersionedNewFeatureBadge then
		return owner and owner._gfVersionedNewFeatureBadge or nil
	end
	if not GF.GFUI.ShouldShowVersionedNewFeature(
		options.introducedInVersion,
		options.hideAtVersion
	) then
		return nil
	end
	label = label or owner.Text
		or (owner.GetFontString and owner:GetFontString())
	if not label then
		return nil
	end
	local badge = CreateFrame(
		"Frame", nil, owner, "NewFeatureLabelTemplate")
	badge:SetSize(1, 1)
	badge:SetScale(tonumber(options.scale) or 0.8)
	badge._gfTextAnchor = {
		label = label,
		point = options.point or "BOTTOMRIGHT",
		relativePoint = options.relativePoint or "LEFT",
		offsetX = tonumber(options.offsetX) or 16,
		offsetY = tonumber(options.offsetY) or -10,
	}
	badge:SetFrameLevel((owner:GetFrameLevel() or 0) + 8)
	badge:Show()
	owner._gfVersionedNewFeatureBadge = badge
	GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor(owner)
	return badge
end

function GF.GFUI.SetNativeTabSelected(button, selected)
	if not button or not button.Text then
		return
	end
	button._gfSelected = selected == true
	if button._gfTopTabStyle and button.SetTabSelected then
		local ok = pcall(button.SetTabSelected, button, selected == true)
		if ok then
			if button.SelectedHighlight then
				button.SelectedHighlight:SetShown(selected == true)
			end
			if selected then
				button.Text:SetTextColor(1, 1, 1, 1)
			else
				button.Text:SetTextColor(1, 0.82, 0, 1)
			end
			GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor(button)
			return
		end
	end
	if button.SetSelectedState and button.OnSelected then
		button:SetSelectedState(selected == true)
		button:OnSelected(selected == true)
	else
		updateNativeTabAtlas(button)
		button.Text:ClearAllPoints()
		button.Text:SetPoint("BOTTOM", button, "BOTTOM", 0, selected and 6 or 4)
		button.Text:SetFontObject(selected and "GameFontHighlightSmall" or "GameFontNormalSmall")
	end
	GF.GFUI.RefreshVersionedNewFeatureBadgeAnchor(button)
end

local function hideNativeTabUnread(glow)
	glow.Fade:Stop()
	glow.Pulse:Stop()
	glow.targetAlpha = nil
	glow.Texture:SetAlpha(0)
	glow:Hide()
end

local function nativeTabUnreadAlpha(glow)
	if glow.Fade:IsPlaying() then
		local progress = glow.FadeAlpha:GetProgress()
		return glow.fadeFrom + (glow.targetAlpha - glow.fadeFrom) * progress
	elseif glow.Pulse:IsPlaying() then
		local phase = (glow.Pulse:GetElapsed() / GF.MAIN_PANEL_TAB_UNREAD_STYLE.fadeSeconds) % 2
		return phase < 1 and (1 - phase) or (phase - 1)
	end
	return glow.Texture:GetAlpha()
end

function GF.GFUI.SetNativeTabUnread(button, unread, clearImmediately)
	button._gfUnread = unread == true
	local glow = button.UnreadGlow
	if not glow and button._gfUnread then
		local style = GF.MAIN_PANEL_TAB_UNREAD_STYLE
		glow = CreateFrame("Frame", nil, button)
		glow:EnableMouse(false)
		-- Cap brightness on the container so every animation shares the same peak.
		glow:SetAlpha(style.peakAlpha)
		-- Main navigation keeps the panel border in front of the touching glow.
		glow:SetFrameLevel(button._gfUnreadGlowFrameLevel
			or (button._gfSelectedHighlightFrameLevel or button:GetFrameLevel() + 10) + 1)
		glow:SetPoint("TOPLEFT", button, "TOPLEFT", style.insetX, style.offsetY)
		glow:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -style.insetX, style.bottomInset + style.offsetY)
		local texture = glow:CreateTexture(nil, "OVERLAY")
		texture:SetAllPoints(glow)
		texture:SetTexture(style.texture)
		texture:SetVertexColor(style.color[1], style.color[2], style.color[3])
		texture:SetBlendMode("ADD")
		texture:SetAlpha(0)
		local pulse = texture:CreateAnimationGroup()
		pulse:SetLooping("REPEAT")
		for order = 1, 2 do
			local alpha = pulse:CreateAnimation("Alpha")
			alpha:SetOrder(order)
			alpha:SetDuration(style.fadeSeconds)
			alpha:SetFromAlpha(order == 1 and 1 or 0)
			alpha:SetToAlpha(order == 1 and 0 or 1)
		end
		local fade = texture:CreateAnimationGroup()
		fade:SetLooping("NONE")
		local fadeAlpha = fade:CreateAnimation("Alpha")
		fadeAlpha:SetDuration(style.transitionSeconds)
		glow.Texture, glow.Pulse = texture, pulse
		glow.Fade, glow.FadeAlpha = fade, fadeAlpha
		fade:SetScript("OnFinished", function()
			if button._gfUnread and button:IsVisible() and glow.targetAlpha == 1 then
				texture:SetAlpha(1)
				pulse:Play()
			else
				hideNativeTabUnread(glow)
			end
		end)
		button.UnreadGlow = glow
		button:HookScript("OnShow", function(tab)
			GF.GFUI.SetNativeTabUnread(tab, tab._gfUnread)
		end)
		button:HookScript("OnHide", function(tab)
			GF.GFUI.SetNativeTabUnread(tab, tab._gfUnread)
		end)
	end
	if not glow then return end
	-- Hidden or recycled slots must never retain an outgoing contact's glow.
	if clearImmediately or not button:IsVisible() then
		hideNativeTabUnread(glow)
		return
	end
	local target = button._gfUnread and 1 or 0
	if glow.targetAlpha == target then return end
	local alpha = nativeTabUnreadAlpha(glow)
	glow.Fade:Stop()
	glow.Pulse:Stop()
	if target == 0 and alpha == 0 then
		hideNativeTabUnread(glow)
		return
	end
	glow.fadeFrom, glow.targetAlpha = alpha, target
	glow.Texture:SetAlpha(alpha)
	glow.FadeAlpha:SetFromAlpha(alpha)
	glow.FadeAlpha:SetToAlpha(target)
	glow:Show()
	glow.Fade:Play()
end

function GF.GFUI.CreateNativeTabButton(parent, text, tabIndex)
	-- Only the main navigation needs globally named tabs; embedded bars are anonymous.
	local name = tabIndex and ("GroupFinderAddonFrameTab%d"):format(tabIndex) or nil
	local button, template = createFrameWithTemplateOptions("Button", name, parent, {
		"TabSystemTopButtonTemplate",
		"MinimalTabTemplate",
	})
	button:SetID(tabIndex or 0)
	button._gfNativeTab = true
	button._gfTopTabStyle = template == "TabSystemTopButtonTemplate" and button.LeftActive and button.MiddleActive and button.RightActive
	button._gfSelectedHighlightFrameLevel = parent and parent.selectedHighlightFrameLevel
	if button._gfTopTabStyle then
		button:SetFrameLevel(parent:GetFrameLevel() + 1)
		button.isTabOnTop = true
		button.selectedFontObject = _G[GF.MAIN_PANEL_TAB_SELECTED_FONT_OBJECT or "GameFontHighlight"]
			or GameFontHighlight
		button.unselectedFontObject = _G[GF.MAIN_PANEL_TAB_UNSELECTED_FONT_OBJECT or "GameFontNormal"]
			or GameFontNormal
		button.textOffsetY = 3
		button.textPadding = 17
		if button.HandleRotation then
			pcall(button.HandleRotation, button)
		end
	else
		assignOptionsTabAtlasKeys(button)
	end
	ensureNativeTabPieces(button)
	if tabIndex and GF.ElvUICompat then
		GF.ElvUICompat.ApplyMainTabFonts(button)
	end
	setNativeTabText(button, text)
	GF.GFUI.SetNativeTabSelected(button, false)
	if not button._gfTopTabStyle then
		button:SetScript("OnEnter", function(tabButton)
			tabButton.over = true
			if tabButton.UpdateAtlas then
				tabButton:UpdateAtlas()
			else
				updateNativeTabAtlas(tabButton)
			end
		end)
		button:SetScript("OnLeave", function(tabButton)
			tabButton.over = nil
			if tabButton.UpdateAtlas then
				tabButton:UpdateAtlas()
			else
				updateNativeTabAtlas(tabButton)
			end
		end)
	end
	return button
end

function GF.GFUI.CreateFontString(parent, layer, template)
	local constructor = parent and parent.CreateFontString
	if constructor == nil then
		return nil
	end
	local fontString = constructor(parent, nil, layer or "OVERLAY", template)
	local tracker = GF.Font and GF.Font.Track
	if tracker then
		tracker(fontString, template)
	end
	return fontString
end

function GF.GFUI.CreateOptionsTitleDivider(parent, layer, dividerColor)
	local divider = parent:CreateTexture(nil, layer or "ARTWORK")
	local style = GF.CARD_HEADER_STYLE
	local color = dividerColor or style.dividerColor or style.accentColor or style.textColor
	if GF.GFUI.TrySetAtlas(divider, style.dividerAtlas, true) then
		divider:SetVertexColor(unpack(color))
	else
		paint(divider, unpack(color))
		divider:SetHeight(1)
	end
	return divider
end

function GF.GFUI.CreateCardHeader(parent, labelText, dividerColor)
	local style = GF.CARD_HEADER_STYLE
	local header = CreateFrame("Frame", nil, parent)
	header:SetPoint("TOPLEFT", parent, "TOPLEFT", style.inset, -style.inset)
	header:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -style.inset, -style.inset)
	header:SetHeight(style.height - style.inset)
	local accent = header:CreateTexture(nil, "ARTWORK")
	accent:SetPoint("LEFT", header, "LEFT", style.accentLeft, 0)
	accent:SetSize(style.accentWidth, style.accentHeight)
	local accentColor = style.accentColor or style.textColor
	paint(accent, accentColor[1], accentColor[2], accentColor[3], style.accentAlpha)
	local title = GF.GFUI.CreateFontString(header, "OVERLAY", "GameFontNormal")
	title:SetPoint("LEFT", accent, "RIGHT", style.titleGap, 0)
	title:SetPoint("RIGHT", header, "RIGHT", -style.titleRight, 0)
	title:SetHeight(style.titleHeight)
	title:SetJustifyH("LEFT"); title:SetJustifyV("MIDDLE"); title:SetWordWrap(false)
	title:SetText(labelText or "")
	title._gfFontSizeOverride = style.textSize
	title._gfFontFlagsOverride = style.textFlags
	title:SetTextColor(unpack(style.textColor))
	if GF.Font and GF.Font.ApplyToFontString then GF.Font.ApplyToFontString(title, "GameFontNormal") end
	function header:RefreshTitleFit()
		local width = self:GetWidth() - style.fitInsets - (self.titleReservedWidth or 0)
		if width > 20 and GF.Font and GF.Font.SetFitWidth then
			GF.Font.SetFitWidth(title, width, style.minTextSize)
		end
	end
	header:HookScript("OnSizeChanged", header.RefreshTitleFit)
	header:RefreshTitleFit()
	local divider = GF.GFUI.CreateOptionsTitleDivider(header, nil, dividerColor)
	divider:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", style.dividerInset, 0)
	divider:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", -style.dividerInset, 0)
	header.title, header.accent, header.rule = title, accent, divider
	return header
end

function GF.GFUI.CreateTeamUpLoadingAnimation(parent)
	local function getLoadingCycleSeconds()
		return ((GF.BROWSE_LOADING_STEP_SECONDS or 0.28) * (GF.BROWSE_LOADING_ICON_COUNT or 3))
			+ (GF.BROWSE_LOADING_HOLD_SECONDS or 0.4)
			+ (GF.BROWSE_LOADING_FADE_OUT_SECONDS or 0.45)
	end

	local function getLoadingIconAlpha(elapsed, iconIndex)
		local stepSeconds = GF.BROWSE_LOADING_STEP_SECONDS or 0.28
		local fadeInSeconds = GF.BROWSE_LOADING_FADE_IN_SECONDS or 0.16
		local iconCount = GF.BROWSE_LOADING_ICON_COUNT or 3
		local holdSeconds = GF.BROWSE_LOADING_HOLD_SECONDS or 0.4
		local fadeOutSeconds = GF.BROWSE_LOADING_FADE_OUT_SECONDS or 0.45
		local appearAt = (iconIndex - 1) * stepSeconds
		if elapsed < appearAt then
			return 0
		end
		local fadeInEnd = appearAt + fadeInSeconds
		if elapsed < fadeInEnd then
			return math.max(0, math.min(1, (elapsed - appearAt) / fadeInSeconds))
		end
		local fadeOutStart = (stepSeconds * iconCount) + holdSeconds
		if elapsed < fadeOutStart then
			return 1
		end
		local fadeOutEnd = fadeOutStart + fadeOutSeconds
		if elapsed < fadeOutEnd then
			return math.max(0, math.min(1, 1 - ((elapsed - fadeOutStart) / fadeOutSeconds)))
		end
		return 0
	end

	local function refreshLoadingAnimation(animation)
		if not (animation and animation.icons) then
			return
		end
		local elapsed = animation.elapsed or 0
		for index, icon in ipairs(animation.icons) do
			local alpha = getLoadingIconAlpha(elapsed, index)
			icon:SetAlpha(alpha)
			if alpha > 0.02 then
				icon:Show()
			else
				icon:Hide()
			end
		end
	end

	local frame = CreateFrame("Frame", nil, parent)
	frame:SetFrameLevel((parent.GetFrameLevel and parent:GetFrameLevel() or 0) + 5)
	local iconCount = GF.BROWSE_LOADING_ICON_COUNT or 3
	local iconWidth = GF.BROWSE_LOADING_ICON_WIDTH or 25
	local iconHeight = GF.BROWSE_LOADING_ICON_HEIGHT or 25
	local iconGap = GF.BROWSE_LOADING_ICON_GAP or 6
	local width = (iconWidth * iconCount) + (iconGap * math.max(0, iconCount - 1))
	frame:SetSize(width, iconHeight)
	frame.icons = {}
	for index = 1, iconCount do
		local icon = frame:CreateTexture(nil, "ARTWORK")
		local atlas = (GF.BROWSE_LOADING_TEAMUP_ATLASES or {})[index]
		if not GF.GFUI.SetAtlasFit(icon, atlas, iconWidth, iconHeight) then
			icon:SetAtlas(atlas)
			icon:SetSize(iconWidth, iconHeight)
		end
		icon:SetPoint(
			"CENTER",
			frame,
			"LEFT",
			(iconWidth / 2) + (index - 1) * (iconWidth + iconGap),
			0
		)
		icon:SetAlpha(0)
		icon:Hide()
		frame.icons[index] = icon
	end
	local function onUpdate(animation, elapsed)
		animation.elapsed = ((animation.elapsed or 0) + (elapsed or 0)) % getLoadingCycleSeconds()
		refreshLoadingAnimation(animation)
	end
	frame:SetScript("OnShow", function(animation)
		animation.elapsed = 0
		refreshLoadingAnimation(animation)
		animation:SetScript("OnUpdate", onUpdate)
	end)
	frame:SetScript("OnHide", function(animation)
		animation:SetScript("OnUpdate", nil)
	end)
	frame:Hide()
	return frame
end

function GF.GFUI.ApplyEmptyPromptFont(fontString, template)
	if not fontString then
		return
	end
	local size = GF.EMPTY_PROMPT_TEXT_SIZE
		or GF.BROWSE_EMPTY_TEXT_SIZE
		or 14
	fontString._gfFontSizeOverride = size
	fontString._gfFontFlagsOverride = ""
	if GF.Font and GF.Font.Track then
		GF.Font.Track(fontString, template or "GameFontHighlight")
		return
	end
	if not (fontString.GetFont and fontString.SetFont) then
		return
	end
	local path = fontString:GetFont()
	if path then
		fontString:SetFont(path, size, "")
	end
end

local DEFAULT_PENDING_SPINNER_SIZE = 18
local DEFAULT_PENDING_SPINNER_DURATION = GF.UI_MOTION.spinner.rotationDuration
local pendingSpinnerSyncStartTime
local pendingSpinnerDriver
local pendingSpinnerDriverCount = 0
local activePendingSpinners = {}

local function getPendingSpinnerSharedAngle()
	if type(GetTime) ~= "function" then
		return nil
	end
	local now = GetTime()
	if type(now) ~= "number" then
		return nil
	end
	if pendingSpinnerSyncStartTime == nil then
		pendingSpinnerSyncStartTime = now
	end
	local progress = ((now - pendingSpinnerSyncStartTime)
		% DEFAULT_PENDING_SPINNER_DURATION)
		/ DEFAULT_PENDING_SPINNER_DURATION
	return -2 * math.pi * progress
end

local function applyPendingSpinnerSharedAngle(spinner, angle)
	if angle == nil or not spinner then
		return false
	end
	local ring = spinner.Ring
	local sparks = spinner.Sparks
	if not (ring and ring.SetRotation and sparks and sparks.SetRotation) then
		return false
	end
	ring:SetRotation(angle)
	sparks:SetRotation(angle)
	return true
end

local function updatePendingSpinnerDriver()
	local angle = getPendingSpinnerSharedAngle()
	if angle == nil then
		return
	end
	local removed = false
	for spinner in pairs(activePendingSpinners) do
		if spinner._gfPendingSpinnerRunning then
			applyPendingSpinnerSharedAngle(spinner, angle)
		else
			activePendingSpinners[spinner] = nil
			pendingSpinnerDriverCount = math.max(
				0, pendingSpinnerDriverCount - 1)
			removed = true
		end
	end
	if removed and pendingSpinnerDriverCount == 0
		and pendingSpinnerDriver and pendingSpinnerDriver.SetScript
	then
		pendingSpinnerDriver:SetScript("OnUpdate", nil)
	end
end

local function ensurePendingSpinnerDriver()
	if pendingSpinnerDriver then
		return pendingSpinnerDriver
	end
	local ok, driver = pcall(CreateFrame, "Frame")
	if ok and driver and driver.SetScript then
		pendingSpinnerDriver = driver
	end
	return pendingSpinnerDriver
end

local function startSharedPendingSpinner(spinner)
	local angle = getPendingSpinnerSharedAngle()
	local ring = spinner and spinner.Ring
	local sparks = spinner and spinner.Sparks
	if angle == nil
		or not (ring and ring.SetRotation and sparks and sparks.SetRotation)
	then
		return false
	end
	-- SpinnerTemplate starts its own AnimationGroup from OnShow. The shared
	-- absolute-angle driver owns motion, so stop the native time line before a
	-- rendered frame can seek or accelerate toward a phase offset.
	if spinner.Anim and spinner.Anim.Stop then
		spinner.Anim:Stop()
	end
	applyPendingSpinnerSharedAngle(spinner, angle)
	if not activePendingSpinners[spinner] then
		activePendingSpinners[spinner] = true
		pendingSpinnerDriverCount = pendingSpinnerDriverCount + 1
	end
	spinner._gfPendingSpinnerUsesSharedDriver = true
	local driver = ensurePendingSpinnerDriver()
	if driver then
		driver:SetScript("OnUpdate", updatePendingSpinnerDriver)
		return true
	end
	activePendingSpinners[spinner] = nil
	pendingSpinnerDriverCount = math.max(0, pendingSpinnerDriverCount - 1)
	spinner._gfPendingSpinnerUsesSharedDriver = nil
	return false
end

local function stopSharedPendingSpinner(spinner)
	if not (spinner and activePendingSpinners[spinner]) then
		return
	end
	activePendingSpinners[spinner] = nil
	pendingSpinnerDriverCount = math.max(0, pendingSpinnerDriverCount - 1)
	spinner._gfPendingSpinnerUsesSharedDriver = nil
	if pendingSpinnerDriverCount == 0
		and pendingSpinnerDriver and pendingSpinnerDriver.SetScript
	then
		pendingSpinnerDriver:SetScript("OnUpdate", nil)
	end
end

local function startPendingSpinnerAnimation(spinner)
	if startSharedPendingSpinner(spinner) then
		return
	end
	local anim = spinner and spinner.Anim
	if anim and anim.Play
		and (not anim.IsPlaying or not anim:IsPlaying())
	then
		anim:Play()
	end
end

local function pendingSpinnerOnShow(spinner)
	if spinner and spinner._gfPendingSpinnerRunning then
		spinner._gfPendingSpinnerHandledOnShow = true
		startPendingSpinnerAnimation(spinner)
	end
end

local function createFallbackPendingSpinner(parent)
	if not parent then
		return nil
	end
	local spinner = CreateFrame("Frame", nil, parent)
	spinner.Ring = spinner:CreateTexture(nil, "ARTWORK")
	spinner.Ring:SetAllPoints(spinner)
	spinner.Ring:SetAtlas("Spinner_Ring")
	spinner.Sparks = spinner:CreateTexture(nil, "ARTWORK")
	spinner.Sparks:SetAllPoints(spinner)
	spinner.Sparks:SetAtlas("Spinner_Sparks")
	if spinner.Sparks.SetBlendMode then
		spinner.Sparks:SetBlendMode("ADD")
	end
	if spinner.Sparks.CreateAnimationGroup then
		local ok = pcall(function()
			local group = spinner.Sparks:CreateAnimationGroup()
			local rotation = group:CreateAnimation("Rotation")
			rotation:SetDuration(DEFAULT_PENDING_SPINNER_DURATION)
			rotation:SetDegrees(-360)
			group:SetLooping("REPEAT")
			spinner.Anim = group
		end)
		if not ok then
			spinner.Anim = nil
		end
	end
	return spinner
end

function GF.GFUI.CreatePendingSpinner(parent, size)
	if not parent then
		return nil
	end
	size = size or DEFAULT_PENDING_SPINNER_SIZE
	-- Preserve Blizzard's authored spinner appearance.  The running-state lock
	-- in StartPendingSpinner owns restart policy so opening a satellite panel
	-- cannot repeatedly restart an already active native animation.
	local ok, spinner = pcall(
		CreateFrame,
		"Frame",
		nil,
		parent,
		"SpinnerTemplate"
	)
	spinner = ok and spinner or createFallbackPendingSpinner(parent)
	if spinner then
		spinner:SetSize(size, size)
		if spinner.SetFrameLevel and parent.GetFrameLevel then
			spinner:SetFrameLevel(parent:GetFrameLevel() + 2)
		end
		if spinner.HookScript then
			spinner:HookScript("OnShow", pendingSpinnerOnShow)
		end
		spinner:Hide()
	end
	return spinner
end

function GF.GFUI.StartPendingSpinner(spinner, size)
	if not spinner then
		return
	end
	size = size or DEFAULT_PENDING_SPINNER_SIZE
	spinner:SetSize(size, size)
	local wasRunning = spinner._gfPendingSpinnerRunning == true
	spinner._gfPendingSpinnerRunning = true
	spinner._gfPendingSpinnerHandledOnShow = nil
	spinner:Show()
	if wasRunning then
		if spinner._gfPendingSpinnerUsesSharedDriver
			and not activePendingSpinners[spinner]
		then
			startPendingSpinnerAnimation(spinner)
		elseif not spinner._gfPendingSpinnerUsesSharedDriver
			and spinner.Anim and spinner.Anim.IsPlaying
			and not spinner.Anim:IsPlaying()
		then
			startPendingSpinnerAnimation(spinner)
		end
		spinner._gfPendingSpinnerHandledOnShow = nil
		return
	end
	if not spinner._gfPendingSpinnerHandledOnShow then
		startPendingSpinnerAnimation(spinner)
	end
	spinner._gfPendingSpinnerHandledOnShow = nil
end

function GF.GFUI.StopPendingSpinner(spinner)
	if not spinner then
		return
	end
	local wasRunning = spinner._gfPendingSpinnerRunning == true
	spinner._gfPendingSpinnerRunning = nil
	stopSharedPendingSpinner(spinner)
	spinner:Hide()
	if wasRunning and spinner.Anim and spinner.Anim.Stop
		and (not spinner.Anim.IsPlaying or spinner.Anim:IsPlaying())
	then
		spinner.Anim:Stop()
	end
end

function GF.GFUI.SetButtonPendingSpinner(button, shown, size)
	if not button then
		return
	end
	local fs = button.GetFontString and button:GetFontString()
	if shown then
		size = size or DEFAULT_PENDING_SPINNER_SIZE
		local currentText = button.GetText and button:GetText()
		if currentText and currentText ~= "" then
			button._gfPendingSpinnerText = currentText
		elseif button._gfPendingSpinnerText == nil then
			button._gfPendingSpinnerText = currentText or ""
		end
		if not button._gfPendingSpinner then
			button._gfPendingSpinner = GF.GFUI.CreatePendingSpinner(button, size)
			if button._gfPendingSpinner then
				button._gfPendingSpinner:SetPoint("CENTER", button, "CENTER", 0, 0)
			end
		end
		if button.SetText then
			button:SetText("")
		elseif fs and fs.SetText then
			fs:SetText("")
		end
		if fs and fs.SetAlpha then
			fs:SetAlpha(0)
		end
		GF.GFUI.StartPendingSpinner(button._gfPendingSpinner, size)
	else
		local restoreText = button._gfPendingSpinnerText
		button._gfPendingSpinnerText = nil
		if restoreText ~= nil then
			if button.SetText then
				button:SetText(restoreText)
			elseif fs and fs.SetText then
				fs:SetText(restoreText)
			end
		end
		if fs and fs.SetAlpha then
			fs:SetAlpha(1)
		end
		GF.GFUI.StopPendingSpinner(button._gfPendingSpinner)
	end
end

function GF.GFUI.TrackEditBox(box, template)
	local track = GF.Font and GF.Font.TrackEditBox
	if box and track then
		track(box, template or "GameFontHighlightSmall")
	end
	return box
end

function GF.GFUI.CreateInputBox(parent, width, height)
	local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
	input:SetSize(width or 60, height or 18)
	input:SetAutoFocus(false)
	return GF.GFUI.TrackEditBox(input, "GameFontHighlightSmall")
end

local function hideInputBoxRegion(region)
	if not region then
		return
	end
	if region.Hide then
		region:Hide()
	end
	if region.SetAlpha then
		region:SetAlpha(0)
	end
end

local function hideInputBoxChrome(editBox)
	if not editBox then
		return
	end
	if GF.ElvUICompat then
		GF.ElvUICompat.SuppressInputBackdrop(editBox)
	end
	local name = editBox.GetName and editBox:GetName()
	if name then
		for _, region in ipairs({
			_G[name .. "Left"],
			_G[name .. "Middle"],
			_G[name .. "Right"],
			_G[name .. "LeftTexture"],
			_G[name .. "MiddleTexture"],
			_G[name .. "RightTexture"],
		}) do
			hideInputBoxRegion(region)
		end
	end
	hideInputBoxRegion(editBox.Left)
	hideInputBoxRegion(editBox.Middle)
	hideInputBoxRegion(editBox.Right)
	hideInputBoxRegion(editBox.LeftTexture)
	hideInputBoxRegion(editBox.MiddleTexture)
	hideInputBoxRegion(editBox.RightTexture)
end

local function applyBrowseSearchDropdownChrome(editBox)
	if not editBox then
		return nil
	end
	GF.GFUI.SetControlCardChromeShown(editBox, false)
	for _, region in pairs(editBox._gfFilterInputChromePieces or {}) do
		if region.SetTexture then
			region:SetTexture(nil)
		end
		if region.Hide then
			region:Hide()
		end
	end
	hideInputBoxChrome(editBox)
	local background = editBox._gfBrowseSearchDropdownBackground
	if not background then
		background = editBox:CreateTexture(nil, "BACKGROUND", nil, -2)
		editBox._gfBrowseSearchDropdownBackground = background
	end
	background:ClearAllPoints()
	background:SetPoint("TOPLEFT", editBox, "TOPLEFT", -8, 7)
	background:SetPoint("BOTTOMRIGHT", editBox, "BOTTOMRIGHT", 8, -9)
	GF.GFUI.TrySetAtlas(background, "common-dropdown-textholder", true)
	background:Show()
	return background
end

local function updateSharedFilterNumberBox(box)
	if not (box and box._gfSharedFilterInputStyled) then
		return
	end
	local enabled = (not box.IsEnabled or box:IsEnabled())
		and box._gfSharedFilterInputVisualEnabled ~= false
	local active = enabled and ((box.HasFocus and box:HasFocus())
		or box._gfSharedFilterInputHovered == true
	)
	local chrome = GF.GFUI.ApplyFilterInputChrome(
		box,
		active and "hover" or "normal"
	)
	if chrome then
		local tintDisabled = box._gfSharedFilterInputDisabledTint ~= nil
		local chromeEnabled = enabled
		if not tintDisabled then
			chromeEnabled = true
		end
		GF.GFUI.SetControlCardChromeEnabledVisual(
			box,
			chromeEnabled,
			{
				disabledTint = box._gfSharedFilterInputDisabledTint,
				alpha = tintDisabled and not enabled
					and (box._gfSharedFilterInputDisabledAlpha or 1)
					or 1,
			}
		)
	end
	local enabledTextColor = box._gfSharedFilterInputEnabledTextColor
		or { 1, 0.92, 0.64, 1 }
	local disabledTextColor = box._gfSharedFilterInputDisabledTextColor
		or enabledTextColor
	local textColor = enabled and enabledTextColor or disabledTextColor
	if box.SetTextColor then
		box:SetTextColor(
			textColor[1] or 1,
			textColor[2] or 1,
			textColor[3] or 1,
			textColor[4] or 1
		)
	end
end

function GF.GFUI.UpdateFilterNumberBox(box)
	updateSharedFilterNumberBox(box)
end

function GF.GFUI.SetFilterNumberBoxVisualEnabled(box, enabled)
	if not box then
		return
	end
	box._gfSharedFilterInputVisualEnabled = enabled ~= false
	updateSharedFilterNumberBox(box)
end

function GF.GFUI.StyleFilterNumberBox(box, opts)
	if not box then
		return box
	end
	opts = type(opts) == "table" and opts or {}
	local width = tonumber(opts.width)
	local height = tonumber(opts.height)
		or GF.FILTER_NUMBER_INPUT_H
		or 20
	if width and width > 0 then
		box:SetSize(width, height)
	else
		box:SetHeight(height)
	end
	box:SetJustifyH(opts.justifyH or "CENTER")
	if box.SetTextInsets then
		box:SetTextInsets(2, 2, 0, 0)
	end
	box._gfSharedFilterInputEnabledTextColor =
		opts.enabledTextColor or { 1, 0.92, 0.64, 1 }
	if box._gfSharedFilterInputVisualEnabled == nil then
		box._gfSharedFilterInputVisualEnabled = true
	end
	box._gfSharedFilterInputDisabledTextColor =
		opts.disabledTextColor
	if opts.disabledTint ~= nil then
		box._gfSharedFilterInputDisabledTint =
			tonumber(opts.disabledTint)
	end
	if opts.disabledAlpha ~= nil then
		box._gfSharedFilterInputDisabledAlpha =
			tonumber(opts.disabledAlpha)
	end
	local textColor = box._gfSharedFilterInputEnabledTextColor
	box:SetTextColor(
		textColor[1] or 1,
		textColor[2] or 0.92,
		textColor[3] or 0.64,
		textColor[4] or 1
	)
	box:SetShadowColor(0, 0, 0, 0.85)
	box:SetShadowOffset(1, -1)
	hideInputBoxChrome(box)

	if not box._gfSharedFilterInputStyled then
		box:HookScript("OnEditFocusGained", updateSharedFilterNumberBox)
		box:HookScript("OnEditFocusLost", updateSharedFilterNumberBox)
		box:HookScript("OnShow", updateSharedFilterNumberBox)
		box:HookScript("OnEnable", updateSharedFilterNumberBox)
		box:HookScript("OnDisable", updateSharedFilterNumberBox)
		box:HookScript("OnEnter", function(self)
			self._gfSharedFilterInputHovered = true
			updateSharedFilterNumberBox(self)
		end)
		box:HookScript("OnLeave", function(self)
			self._gfSharedFilterInputHovered = nil
			updateSharedFilterNumberBox(self)
		end)
		box._gfSharedFilterInputStyled = true
	end
	updateSharedFilterNumberBox(box)
	return box
end

function GF.GFUI.CreateFilterStepButton(parent, direction, opts)
	opts = type(opts) == "table" and opts or {}
	local size = tonumber(opts.size) or GF.FILTER_STEP_BUTTON_SIZE or 20
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(size, size)
	local icon = button:CreateTexture(nil, "OVERLAY", nil, 2)
	local atlas = opts.arrowAtlas or GF.NAV_FLYOUT_ARROW_ATLAS or "bag-arrow"
	GF.GFUI.TrySetAtlas(icon, atlas, false)
	if icon.SetRotation then
		icon:SetRotation(direction == "right" and math.pi or 0)
	end
	button._gfFilterStepIcon = icon
	local offsetX = (opts.arrowCenterOffsetX or GF.FILTER_STEP_ARROW_CENTER_OFFSET_X or 1)
		* (direction == "right" and 1 or -1)
	GF.GFUI.ApplyCommonSmallButtonSkin(button, icon, {
		iconWidth = opts.arrowWidth or GF.FILTER_STEP_ARROW_W or 88 / 13,
		iconHeight = opts.arrowHeight or GF.FILTER_STEP_ARROW_H or 11,
		iconOffsetX = offsetX,
	})
	installOwnedClickSound(button, function() GF.GFUI.PlayUISound("check") end)
	return button
end

function GF.GFUI.SetFilterStepButtonPreserveDisabledAlpha(button, preserve)
	local skin = button and button._gfCommonTitleButtonSkin
	if not skin then return end
	-- The enclosing disabled row can already supply the dimming.
	skin.disabledGlyphAlpha = preserve and 1 or nil
	GF.GFUI.RefreshCommonTitleActionButtonSkin(button)
end

local function setBrowseSearchTextureEnabled(texture, enabled)
	if not texture then
		return
	end
	if texture.SetDesaturated then
		texture:SetDesaturated(not enabled)
	end
	if texture.SetVertexColor then
		local _, _, _, alpha = texture:GetVertexColor()
		if enabled then
			texture:SetVertexColor(1, 1, 1, alpha or 1)
		else
			texture:SetVertexColor(
				FILTER_DISABLED_ICON_TINT,
				FILTER_DISABLED_ICON_TINT,
				FILTER_DISABLED_ICON_TINT,
				alpha or 1
			)
		end
	end
end

local function updateBrowseSearchBoxEnabledVisual(editBox)
	if not editBox then
		return
	end
	local enabled = not editBox.IsEnabled or editBox:IsEnabled()
	local background = applyBrowseSearchDropdownChrome(editBox)
	setBrowseSearchTextureEnabled(background, enabled)
	setBrowseSearchTextureEnabled(editBox.searchIcon, enabled)
	local textColor = enabled
		and editBox._gfBrowseSearchEnabledTextColor
		or editBox._gfBrowseSearchDisabledTextColor
	if textColor and editBox.SetTextColor then
		editBox:SetTextColor(
			textColor[1] or 1,
			textColor[2] or 1,
			textColor[3] or 1,
			textColor[4] or 1
		)
	end
	local placeholderColor = enabled
		and editBox._gfBrowseSearchEnabledPlaceholderColor
		or editBox._gfBrowseSearchDisabledPlaceholderColor
	if editBox.Instructions and placeholderColor then
		editBox.Instructions:SetTextColor(
			placeholderColor[1] or 1,
			placeholderColor[2] or 1,
			placeholderColor[3] or 1,
			placeholderColor[4] or 1
		)
	end

	local clearButton = editBox.clearButton
	if not clearButton then
		return
	end
	if clearButton.EnableMouse then
		clearButton:EnableMouse(enabled)
	end
	for _, texture in pairs({
		clearButton.Icon,
		clearButton.icon,
		clearButton.GetNormalTexture and clearButton:GetNormalTexture(),
		clearButton.GetPushedTexture and clearButton:GetPushedTexture(),
		clearButton.GetHighlightTexture and clearButton:GetHighlightTexture(),
		clearButton.GetDisabledTexture and clearButton:GetDisabledTexture(),
	}) do
		setBrowseSearchTextureEnabled(texture, enabled)
	end
end

function GF.GFUI.StyleBrowseSearchBox(editBox, placeholder)
	if not editBox then
		return nil
	end
	editBox:SetAutoFocus(false)
	if editBox.SetJustifyV then editBox:SetJustifyV("MIDDLE") end
	editBox._gfFontSizeOverride = GF.SUBTITLE_SEARCH_TEXT_SIZE or 12
	editBox._gfFontFlagsOverride = ""
	if GF.Font and GF.Font.TrackEditBox then
		GF.Font.TrackEditBox(editBox, "GameFontHighlightSmall")
	end
	local textColor = GF.SUBTITLE_SEARCH_TEXT_COLOR or { 1, 0.96, 0.86, 1 }
	editBox._gfBrowseSearchEnabledTextColor = textColor
	editBox._gfBrowseSearchDisabledTextColor = textColor
	editBox:SetTextColor(textColor[1] or 1, textColor[2] or 0.96, textColor[3] or 0.86, textColor[4] or 1)
	editBox:SetShadowColor(0, 0, 0, 0.8)
	editBox:SetShadowOffset(1, -1)
	if editBox.SetTextInsets then
		editBox:SetTextInsets(GF.SUBTITLE_SEARCH_TEXT_INSET_LEFT or 27, GF.SUBTITLE_SEARCH_TEXT_INSET_RIGHT or 24, 0, 0)
	end

	applyBrowseSearchDropdownChrome(editBox)

	if editBox.searchIcon then
		editBox.searchIcon:ClearAllPoints()
		editBox.searchIcon:SetPoint("LEFT", editBox, "LEFT", GF.SUBTITLE_SEARCH_ICON_INSET or 8, 0)
		editBox.searchIcon:SetSize(GF.SUBTITLE_SEARCH_ICON_SIZE or 14, GF.SUBTITLE_SEARCH_ICON_SIZE or 14)
	end
	if editBox.clearButton then
		editBox.clearButton:ClearAllPoints()
		editBox.clearButton:SetPoint("RIGHT", editBox, "RIGHT", -(GF.SUBTITLE_SEARCH_CLEAR_INSET or 6), 0)
	end
	if editBox.Instructions then
		local placeholderColor = GF.SUBTITLE_SEARCH_PLACEHOLDER_COLOR or { 0.55, 0.55, 0.55, 1 }
		editBox._gfBrowseSearchEnabledPlaceholderColor = placeholderColor
		editBox._gfBrowseSearchDisabledPlaceholderColor =
			placeholderColor
		if editBox.Instructions.SetJustifyV then editBox.Instructions:SetJustifyV("MIDDLE") end
		editBox.Instructions:ClearAllPoints()
		editBox.Instructions:SetPoint("LEFT", editBox, "LEFT", GF.SUBTITLE_SEARCH_TEXT_INSET_LEFT or 27, 0)
		editBox.Instructions:SetPoint("RIGHT", editBox, "RIGHT", -(GF.SUBTITLE_SEARCH_TEXT_INSET_RIGHT or 24), 0)
		editBox.Instructions:SetText(placeholder or "")
		editBox.Instructions:SetTextColor(
			placeholderColor[1] or 0.55,
			placeholderColor[2] or 0.55,
			placeholderColor[3] or 0.55,
			placeholderColor[4] or 1
		)
		if editBox.Instructions.SetWordWrap then
			editBox.Instructions:SetWordWrap(false)
		end
		editBox.Instructions._gfFontSizeOverride = GF.SUBTITLE_SEARCH_TEXT_SIZE or 12
		editBox.Instructions._gfFontFlagsOverride = ""
		if GF.Font and GF.Font.Track then
			GF.Font.Track(editBox.Instructions, "GameFontDisableSmall")
		end
	end
	if not editBox._gfBrowseSearchEnabledVisualHooks then
		editBox:HookScript("OnEditFocusGained", updateBrowseSearchBoxEnabledVisual)
		editBox:HookScript("OnEditFocusLost", updateBrowseSearchBoxEnabledVisual)
		editBox:HookScript("OnShow", function(box)
			local enabled = not box.IsEnabled or box:IsEnabled()
			box._gfBrowseSearchHovered = enabled
				and box.IsMouseMotionFocus
				and box:IsMouseMotionFocus() == true
			updateBrowseSearchBoxEnabledVisual(box)
		end)
		editBox:HookScript("OnHide", function(box)
			box._gfBrowseSearchHovered = false
			updateBrowseSearchBoxEnabledVisual(box)
		end)
		editBox:HookScript("OnEnter", function(box)
			box._gfBrowseSearchHovered = true
			updateBrowseSearchBoxEnabledVisual(box)
		end)
		editBox:HookScript("OnLeave", function(box)
			box._gfBrowseSearchHovered = false
			updateBrowseSearchBoxEnabledVisual(box)
		end)
		editBox:HookScript(
			"OnEnable",
			function(box)
				box._gfBrowseSearchHovered = box.IsMouseMotionFocus
					and box:IsMouseMotionFocus() == true
				updateBrowseSearchBoxEnabledVisual(box)
			end
		)
		editBox:HookScript(
			"OnDisable",
			function(box)
				box._gfBrowseSearchHovered = false
				updateBrowseSearchBoxEnabledVisual(box)
			end
		)
		editBox._gfBrowseSearchEnabledVisualHooks = true
	end
	updateBrowseSearchBoxEnabledVisual(editBox)
	return editBox
end

function GF.GFUI.SetBrowseSearchBoxEnabledColors(editBox, textColor, placeholderColor)
	if not editBox then
		return
	end
	editBox._gfBrowseSearchEnabledTextColor = textColor or GF.SUBTITLE_SEARCH_TEXT_COLOR
	editBox._gfBrowseSearchEnabledPlaceholderColor =
		placeholderColor or GF.SUBTITLE_SEARCH_PLACEHOLDER_COLOR
	updateBrowseSearchBoxEnabledVisual(editBox)
end

function GF.GFUI.SetBrowseSearchBoxDisabledColors(
	editBox,
	textColor,
	placeholderColor
)
	if not editBox then
		return
	end
	editBox._gfBrowseSearchDisabledTextColor =
		textColor or editBox._gfBrowseSearchEnabledTextColor
	editBox._gfBrowseSearchDisabledPlaceholderColor =
		placeholderColor
		or editBox._gfBrowseSearchEnabledPlaceholderColor
	updateBrowseSearchBoxEnabledVisual(editBox)
end

function GF.GFUI.CreateDropdownButton(parent)
	local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
	-- Native DropdownButton toggles on mouse-down. Sound only that gesture;
	-- hover, OpenMenu, selection refresh and automatic closure stay silent.
	if dropdown.HookScript then
		dropdown:HookScript("OnMouseDown", function(button, mouseButton)
			if mouseButton ~= "LeftButton"
				or (button.IsEnabled and not button:IsEnabled())
				or (IsShiftKeyDown and IsShiftKeyDown())
			then return end
			GF.GFUI.PlayUISound("check")
		end)
	end
	local events = DropdownButtonMixin and DropdownButtonMixin.Event
	if events and dropdown.TriggerEvent
		and dropdown.OnMenuOpened and dropdown.OnMenuClosed
	then
		-- Browsing/closing a selector is silent; selecting an item retains its
		-- own click/check feedback. Preserve the native event contract on our
		-- instance without changing the shared mixin or selection sounds.
		dropdown.OnMenuOpened = function(button)
			button:TriggerEvent(events.OnMenuOpen, button)
		end
		dropdown.OnMenuClosed = function(button, menu, reason)
			button:TriggerEvent(events.OnMenuClose, button, menu, reason)
		end
	end
	local font = GF.Font
	if font and font.TrackDropdownButton then
		font.TrackDropdownButton(dropdown)
	end
	if dropdown.SetupMenu and font and font.WrapMenuRoot then
		local nativeSetup = dropdown.SetupMenu
		dropdown.SetupMenu = function(button, generator, ...)
			local function styledGenerator(owner, rootDescription, ...)
				font.WrapMenuRoot(rootDescription)
				return generator(owner, rootDescription, ...)
			end
			return nativeSetup(button, styledGenerator, ...)
		end
	end
	return dropdown
end

function GF.GFUI.ApplyDropdownDisabledVisual(
	dropdown,
	disabled,
	visual,
	stateKey
)
	if not dropdown then
		return
	end
	visual = type(visual) == "table"
		and visual
		or GF.CREATE_MANAGER_DISABLED_VISUAL
		or {}
	stateKey = type(stateKey) == "string" and stateKey
		or "_gfDropdownDisabledVisual"
	local hadOverride = dropdown[stateKey] == true
	if dropdown.OnButtonStateChanged then
		dropdown:OnButtonStateChanged()
	end
	if disabled ~= true then
		if hadOverride then
			for _, texture in ipairs({
				dropdown.Background,
				dropdown.Arrow,
			}) do
				if texture then
					if texture.SetDesaturated then
						texture:SetDesaturated(false)
					end
					texture:SetVertexColor(1, 1, 1, 1)
					texture:SetAlpha(1)
				end
			end
			if dropdown.Text then
				dropdown.Text:SetAlpha(1)
			end
		end
		dropdown[stateKey] = nil
		return
	end

	local tint = tonumber(visual.atlasTint)
		or GF.FILTER_DISABLED_ICON_TINT
		or 0.58
	local alpha = tonumber(visual.alpha) or 1
	if dropdown.Arrow and dropdown.Arrow.SetAtlas then
		dropdown.Arrow:SetAtlas(
			GF.CREATE_MANAGER_DROPDOWN_ARROW_ATLAS
				or "common-dropdown-a-button",
			true
		)
	end
	for _, texture in ipairs({
		dropdown.Background,
		dropdown.Arrow,
	}) do
		if texture then
			if texture.SetDesaturated then
				texture:SetDesaturated(visual.desaturated ~= false)
			end
			texture:SetVertexColor(tint, tint, tint, alpha)
			texture:SetAlpha(alpha)
		end
	end
	if dropdown.Text then
		local color = visual.inputTextColor
			or { 0.78, 0.77, 0.72, 1 }
		dropdown.Text:SetTextColor(
			color[1],
			color[2],
			color[3],
			color[4]
		)
		dropdown.Text:SetAlpha(alpha)
	end
	dropdown[stateKey] = true
end

function GF.GFUI.SetHoverTooltipOwner(owner, anchor)
	local tooltip = GameTooltip
	if owner == nil or tooltip == nil or tooltip.SetOwner == nil then
		return
	end
	if anchor then
		tooltip:SetOwner(owner, anchor)
		return
	end
	local leftEdge = owner.GetLeft and owner:GetLeft()
	local automaticAnchor = leftEdge and leftEdge > 500 and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
	tooltip:SetOwner(owner, automaticAnchor)
end

function GF.GFUI.BeginGameTooltip(owner, anchor)
	local tooltip = GameTooltip
	if owner == nil or tooltip == nil then
		return
	end
	GF.GFUI.SetHoverTooltipOwner(owner, anchor)
	local applyFont = GF.Font and GF.Font.BeginTooltipFont
	if applyFont then
		applyFont(tooltip)
	end
end

function GF.GFUI.BeginGameTooltipAbove(owner, align)
	local tooltip = GameTooltip
	if owner == nil or tooltip == nil then
		return
	end
	tooltip:SetOwner(owner, "ANCHOR_NONE")
	if tooltip.ClearAllPoints then
		tooltip:ClearAllPoints()
	end
	local gap = GF.TOOLTIP_BUTTON_TOP_GAP or 4
	local tooltipPoint, ownerPoint
	if align == "RIGHT" then
		tooltipPoint, ownerPoint = "BOTTOMRIGHT", "TOPRIGHT"
	elseif align == "LEFT" then
		tooltipPoint, ownerPoint = "BOTTOMLEFT", "TOPLEFT"
	else
		tooltipPoint, ownerPoint = "BOTTOM", "TOP"
	end
	tooltip:SetPoint(tooltipPoint, owner, ownerPoint, 0, gap)
	local applyFont = GF.Font and GF.Font.BeginTooltipFont
	if applyFont then
		applyFont(tooltip)
	end
end

function GF.GFUI.ApplyGameTooltipFont(tooltip)
	local target = tooltip or GameTooltip
	local apply = GF.Font and GF.Font.ApplyTooltipFont
	if apply then
		apply(target)
	end
end

function GF.GFUI.ShowGameTooltip(tooltip)
	local target = tooltip or GameTooltip
	GF.GFUI.ApplyGameTooltipFont(target)
	if target and target.Show then
		target:Show()
	end
end

local function showPlainTooltip(owner, text, anchor, above)
	local tooltip = GameTooltip
	if owner == nil or text == nil or text == "" or tooltip == nil or tooltip.SetText == nil then
		return
	end
	if above then
		GF.GFUI.BeginGameTooltipAbove(owner, anchor)
	else
		GF.GFUI.BeginGameTooltip(owner, anchor)
	end
	tooltip.SetText(tooltip, text, nil, nil, nil, nil, true)
	local showTooltip = GF.GFUI.ShowGameTooltip
	showTooltip(tooltip)
end

function GF.GFUI.ShowSimpleTooltip(owner, text, anchor)
	showPlainTooltip(owner, text, anchor, false)
end

function GF.GFUI.ShowSimpleTooltipAbove(owner, text, align)
	showPlainTooltip(owner, text, align, true)
end

function GF.GFUI.SetTooltipText(text, r, g, b)
	local tooltip = GameTooltip
	if tooltip == nil or tooltip.SetText == nil or text == nil or text == "" then
		return
	end
	local red = r or GF.GFUI.TOOLTIP_GOLD_R
	local green = g or GF.GFUI.TOOLTIP_GOLD_G
	local blue = b or GF.GFUI.TOOLTIP_GOLD_B
	tooltip:SetText(text, red, green, blue, 1, true)
end

function GF.GFUI.ShowApplicantBlockTooltip(btn, reason)
	if btn == nil or reason == nil then
		return
	end
	local actions = GF.ApplicantActionService
	local message = actions and actions.GetBlockReasonText
		and actions:GetBlockReasonText(reason)
	if message == nil or message == "" then
		return
	end
	GF.GFUI.BeginGameTooltipAbove(btn)
	GF.GFUI.SetTooltipText(message)
	GF.GFUI.ShowGameTooltip()
end

local function beginBoundButtonTooltip(btn, placement)
	if placement == "aboveRight" then
		GF.GFUI.BeginGameTooltipAbove(btn, "RIGHT")
	elseif placement == "aboveLeft" then
		GF.GFUI.BeginGameTooltipAbove(btn, "LEFT")
	elseif placement == "above" then
		GF.GFUI.BeginGameTooltipAbove(btn)
	else
		GF.GFUI.BeginGameTooltip(btn)
	end
end

local ACTION_GUARDS = {
	listing_leader = {
		allowed = function(listing)
			return listing and listing.CanPublish and listing:CanPublish()
		end,
		message = function(listing)
			return listing and listing.GetLeaderOnlyMessage and listing:GetLeaderOnlyMessage()
		end,
		notify = function(listing)
			if listing and listing.NotifyLeaderOnly then
				listing:NotifyLeaderOnly()
			end
		end,
	},
	manage_entry = {
		allowed = function(listing)
			return listing and listing.CanManageApplicants and listing:CanManageApplicants()
		end,
		message = function()
			local actions = GF.ApplicantActionService
			return actions and actions.GetBlockReasonText
				and actions:GetBlockReasonText("unempowered")
		end,
		notify = function()
			local actions = GF.ApplicantActionService
			if actions and actions.NotifyBlocked then
				actions:NotifyBlocked("unempowered")
			end
		end,
	},
}

function GF.GFUI.AttachActionGuard(btn, spec)
	if btn == nil then
		return
	end
	local options = spec or {}
	local policy = ACTION_GUARDS[options.capability]
	if policy == nil then
		return
	end
	if btn.SetMotionScriptsWhileDisabled then
		btn:SetMotionScriptsWhileDisabled(true)
	end
	local function evaluate()
		local listing = GF.RecruitmentSession
		return policy.allowed(listing) == true, listing
	end
	local function onEnter(self)
		if GF.GFUI.SetCommonPanelButtonHovered then
			GF.GFUI.SetCommonPanelButtonHovered(self, true)
		end
		local permitted, listing = evaluate()
		if not permitted then
			local message = policy.message(listing)
			if message and message ~= "" then
				beginBoundButtonTooltip(self, options.tooltipPlacement)
				GF.GFUI.SetTooltipText(message)
				GF.GFUI.ShowGameTooltip()
			end
			return
		end
		if options.onAllowedHover then
			options.onAllowedHover(self)
		end
	end
	local function onLeave(self)
		if GF.GFUI.SetCommonPanelButtonHovered then
			GF.GFUI.SetCommonPanelButtonHovered(self, false)
		end
		if GameTooltip then
			GameTooltip:Hide()
		end
	end
	local function click(self)
		local permitted, listing = evaluate()
		if not permitted then
			policy.notify(listing)
			return
		end
		if options.onClick then
			options.onClick(self)
		end
	end
	btn:SetScript("OnEnter", onEnter)
	btn:SetScript("OnLeave", onLeave)
	btn:SetScript("OnClick", click)
end

function GF.GFUI.CreatePanelButton(parent, text, width)
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(width or GF.PANEL_BUTTON_STANDARD_W or 72, GF.PANEL_BUTTON_H or 22)
	button:SetText(text or "")
	local tracker = GF.Font and GF.Font.TrackButton
	if tracker then
		tracker(button, "GameFontNormal")
	end
	GF.GFUI.ApplyCommonPanelButtonSkin(button)
	return button
end

function GF.GFUI.CreatePlayerManagementButton(parent, text)
	local style = GF.PLAYER_MANAGEMENT_STYLE
	local button = GF.GFUI.CreatePanelButton(parent, text, style.buttonWidth)
	button:SetSize(style.buttonWidth, style.buttonHeight)
	local fontString = button:GetFontString()
	fontString:ClearAllPoints()
	fontString:SetPoint("CENTER", button, "CENTER", 0, 0)
	fontString:SetSize(style.buttonWidth, style.buttonHeight)
	fontString:SetJustifyH("CENTER")
	fontString:SetJustifyV("MIDDLE")
	fontString:SetWordWrap(false)
	fontString._gfFontSizeOverride = style.buttonFontSize
	fontString._gfFontFlagsOverride = nil
	if GF.Font and GF.Font.Track then
		GF.Font.Track(fontString, "GameFontNormal")
	elseif fontString.GetFont and fontString.SetFont then
		local path, _, flags = fontString:GetFont()
		if path then fontString:SetFont(path, style.buttonFontSize, flags or "") end
	end
	if fontString.SetDrawLayer then fontString:SetDrawLayer("OVERLAY", 7) end
	if GF.Font and GF.Font.SetFitWidth then
		GF.Font.SetFitWidth(fontString, style.buttonWidth - 4, style.buttonMinFontSize)
	end
	return button
end

function GF.GFUI.ApplyPlayerContextDialogButtonFont(button)
	if not button then
		return
	end
	local fontString = button.Label
		or (button.GetFontString and button:GetFontString())
	if not fontString then
		return
	end
	local style = GF.PLAYER_CONTEXT_DIALOG_STYLE or {}
	fontString._gfFontSizeOverride = style.BUTTON_FONT_SIZE or 15
	if GF.Font and GF.Font.ApplyToFontString then
		GF.Font.ApplyToFontString(
			fontString,
			fontString._gfFontTemplate or "GameFontNormal")
	end
end

function GF.GFUI.ApplyPlayerContextDialogTextStyle(fontString, role)
	if not fontString then
		return
	end
	local style = GF.PLAYER_CONTEXT_DIALOG_STYLE or {}
	local accent = role == "accent"
	local primary = role == "primary" or accent
	local size = accent and style.ACCENT_TEXT_FONT_SIZE
		or (primary and style.PRIMARY_TEXT_FONT_SIZE
			or style.SECONDARY_TEXT_FONT_SIZE)
	local color = accent and style.ACCENT_TEXT_COLOR
		or (primary and style.PRIMARY_TEXT_COLOR
			or style.SECONDARY_TEXT_COLOR)
	fontString._gfFontSizeOverride = size or (primary and 15 or 12)
	if GF.Font and GF.Font.ApplyToFontString then
		GF.Font.ApplyToFontString(
			fontString,
			fontString._gfFontTemplate
				or (primary and "GameFontHighlight" or "GameFontHighlightSmall"))
	end
	fontString:SetJustifyH("CENTER")
	if fontString.SetJustifyV then
		fontString:SetJustifyV("MIDDLE")
	end
	if fontString.SetWordWrap then
		fontString:SetWordWrap(false)
	end
	if fontString.SetMaxLines then
		fontString:SetMaxLines(1)
	end
	if color and fontString.SetTextColor then
		fontString:SetTextColor(
			color[1] or 1,
			color[2] or 1,
			color[3] or 1,
			color[4] or 1)
	end
end

function GF.GFUI.CreatePlayerContextDialogContentHost(parent)
	if not parent then
		return nil
	end
	local style = GF.PLAYER_CONTEXT_DIALOG_STYLE or {}
	local horizontalInset = style.CONTENT_INSET_X or 36
	local topInset = style.CONTENT_TOP_INSET or 38
	local actionTopInset = (style.CONTENT_BOTTOM_INSET or 18)
		+ (style.BUTTON_HEIGHT or GF.PANEL_BUTTON_H or 22)
		+ (style.CONTENT_ACTION_GAP or 12)
	local host = CreateFrame("Frame", nil, parent)
	host:SetPoint(
		"TOPLEFT",
		parent,
		"TOPLEFT",
		horizontalInset,
		-topInset)
	host:SetPoint(
		"BOTTOMRIGHT",
		parent,
		"BOTTOMRIGHT",
		-horizontalInset,
		actionTopInset)
	return host
end

function GF.GFUI.CreateHelpIcon(parent, tooltipText, size)
	local extent = size or 30
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(extent, extent)
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetTexture("Interface\\Common\\help-i")
	icon:SetSize(extent, extent)
	icon:SetPoint("CENTER")
	local highlight = button:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetTexture("Interface\\Common\\help-i")
	highlight:SetBlendMode("ADD")
	highlight:SetSize(extent, extent)
	highlight:SetPoint("CENTER")
	button:SetScript("OnEnter", function(self)
		local text = self._gfTooltip or tooltipText
		if text and text ~= "" then
			GF.GFUI.ShowSimpleTooltip(self, text, "ANCHOR_RIGHT")
		end
	end)
	button:SetScript("OnLeave", GameTooltip_Hide)
	button._gfTooltip = tooltipText
	return button
end

-- GF 单行文本拟合：在定宽容器中保留引擎自带的截断表现。
function GF.GFUI.SetEllipsisText(fontString, text, width)
	if fontString == nil then
		return
	end
	local availableWidth = width or fontString:GetWidth() or 0
	fontString:SetWordWrap(false)
	fontString:SetMaxLines(1)
	if availableWidth > 0 then
		fontString:SetWidth(availableWidth)
	end
	fontString:SetText(text or "")
end

-- Framed applicant actions share the close-button skin; icon-only actions stay independent.
-- Keep the view slot aligned across every member of a group, even when the
-- other two actions are hidden. Both applicant lists and seeking use this.
function GF.GFUI.LayoutApplicantActionButtons(parent, view, middle, last, centerX, threeSlots)
	local step = GF.APPLICANT_ACTION_BUTTON_SIZE + GF.APPLICANT_ACTION_BUTTON_GAP
	for index, holder in ipairs({ view, middle, last }) do
		holder:ClearAllPoints()
		holder:SetPoint("CENTER", parent, "LEFT",
			centerX + (threeSlots and index - 2 or 0) * step,
			GF.APPLICANT_ROW_CONTENT_OFFSET_Y)
	end
end

local function applyApplicantActionIconAtlas(button, state, alpha)
	local icon = button and button.icon
	local normalAtlas = button and button._gfApplicantActionNormalAtlas
	if not (icon and normalAtlas) then
		return
	end
	local atlas = state == BUTTON_VISUAL_STATE.DISABLED and button._gfApplicantActionDisabledAtlas
		or state == BUTTON_VISUAL_STATE.PRESSED and button._gfApplicantActionPressedAtlas or normalAtlas
	atlas = atlas or normalAtlas
	local transition = button._gfApplicantActionTransition
	if transition then
		local applied = transition:Set(atlas, alpha)
		if not applied and atlas ~= normalAtlas then applied = transition:Set(normalAtlas, alpha) end
		if applied then button._gfApplicantActionAppliedAtlas = transition.atlas end
		return applied
	end
	if button._gfApplicantActionAppliedAtlas == atlas then
		return
	end
	if trySetAtlas(icon, atlas, false) then
		button._gfApplicantActionAppliedAtlas = atlas
	elseif atlas ~= normalAtlas and trySetAtlas(icon, normalAtlas, false) then
		button._gfApplicantActionAppliedAtlas = normalAtlas
	end
end

local function refreshApplicantActionButtonState(button)
	if not button then
		return
	end
	if button._gfCommonSmallButton then
		GF.GFUI.RefreshCommonTitleActionButtonSkin(button)
		return
	end
	local enabled = not button.IsEnabled or button:IsEnabled()
	local state = BUTTON_VISUAL_STATE.NORMAL
	if not enabled then
		state = BUTTON_VISUAL_STATE.DISABLED
	elseif button._gfApplicantActionPressed then
		state = BUTTON_VISUAL_STATE.PRESSED
	elseif enabled and button._gfApplicantActionHovered then
		state = BUTTON_VISUAL_STATE.HOVER
	end
	local visual = GF.GFUI.GetCommonButtonVisual(state)
	local transitioning = applyApplicantActionIconAtlas(button, state, visual.iconColor[4])
	local iconR, iconG, iconB = unpack(GF.APPLICANT_ACTION_ICON_COLOR)
	local iconAlpha = visual.iconColor[4]
	if button.icon then
		-- Only recolored artwork is desaturated; native yellow atlases keep
		-- their own colors in every state, with alpha providing disabled feedback.
		local tinted = button._gfApplicantActionTintIcon == true
		button.icon:SetDesaturated(tinted)
		button.icon:SetVertexColor(tinted and iconR or 1,
			tinted and iconG or 1, tinted and iconB or 1, 1)
		if not transitioning then button.icon:SetAlpha(iconAlpha) end
	end
	if button.fallback then
		button.fallback:SetAlpha(iconAlpha)
		if button.fallback.SetTextColor then
			button.fallback:SetTextColor(iconR, iconG, iconB, 1)
		end
	end
end

local function createApplicantActionButton(parent, atlas, fallbackText, pressedAtlas, texture, tintIcon, iconOnly)
	local size = GF.APPLICANT_ACTION_BUTTON_SIZE or 24
	local holder = CreateFrame("Frame", nil, parent)
	holder:SetSize(size, size)
	local btn = CreateFrame("Button", nil, holder)
	btn._gfApplicantActionTintIcon = tintIcon == true
	btn:SetSize(size, size)
	btn:SetAllPoints(holder)
	btn:SetMotionScriptsWhileDisabled(true)
	btn:SetText("")
	GF.GFUI.ClearButtonStateTexture(btn, "Normal")
	GF.GFUI.ClearButtonStateTexture(btn, "Pushed")
	GF.GFUI.ClearButtonStateTexture(btn, "Highlight")
	GF.GFUI.ClearButtonStateTexture(btn, "Disabled")
	local label = btn.Text or (btn.GetFontString and btn:GetFontString())
	if label then
		label:SetText("")
		label:Hide()
	end
	local icon = btn:CreateTexture(nil, "OVERLAY", nil, 2)
	if texture then icon:SetTexture(texture) end
	-- A caller-specified atlas takes precedence; retain the texture fallback.
	if texture and atlas and not trySetAtlas(icon, atlas, false) then atlas = nil end
	if not texture and not trySetAtlas(icon, atlas, false) then
		icon:Hide()
		local fallback = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		fallback:SetPoint("CENTER", btn, "CENTER", 0, 0)
		fallback:SetText(fallbackText or "")
		fallback:SetJustifyH("CENTER")
		fallback:SetJustifyV("MIDDLE")
		if GF.Font and GF.Font.Track then
			fallback._gfFontSizeOverride = 18
			fallback._gfFontFlagsOverride = "OUTLINE"
			GF.Font.Track(fallback, "GameFontHighlight")
		end
		btn.fallback = fallback
	else
		local iconSize = iconOnly and GF.APPLICANT_ACTION_STANDALONE_ICON_SIZE or GF.APPLICANT_ACTION_ICON_SIZE or 12
		icon:SetSize(iconSize, iconSize)
		icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
		btn.icon = icon
		btn._gfApplicantActionNormalAtlas = atlas
		btn._gfApplicantActionPressedAtlas = pressedAtlas
		btn._gfApplicantActionAppliedAtlas = atlas
	end
	if not iconOnly then
		if btn.icon then
			btn.icon:SetDesaturated(tintIcon == true)
			if tintIcon then btn.icon:SetVertexColor(unpack(GF.APPLICANT_ACTION_ICON_COLOR))
			else btn.icon:SetVertexColor(1, 1, 1, 1) end
		elseif btn.fallback then
			btn.fallback:SetTextColor(unpack(GF.APPLICANT_ACTION_ICON_COLOR))
		end
		local skin = GF.GFUI.ApplyCommonSmallButtonSkin(btn, btn.icon or btn.fallback, {
			iconWidth = btn.icon and GF.APPLICANT_ACTION_ICON_SIZE or 18,
			iconHeight = btn.icon and GF.APPLICANT_ACTION_ICON_SIZE or 18,
		})
		btn.applicantActionBg = skin.background
		btn.RefreshApplicantActionState = refreshApplicantActionButtonState
		holder.button = btn
		return holder, btn
	end
	holder.button = btn
	btn:HookScript("OnEnter", function(self)
		self._gfApplicantActionHovered = true
		refreshApplicantActionButtonState(self)
	end)
	btn:HookScript("OnLeave", function(self)
		self._gfApplicantActionHovered = nil
		self._gfApplicantActionPressed = nil
		refreshApplicantActionButtonState(self)
	end)
	btn:HookScript("OnMouseDown", function(self, mouseButton)
		if mouseButton == "LeftButton" and (not self.IsEnabled or self:IsEnabled()) then
			self._gfApplicantActionPressed = true
			refreshApplicantActionButtonState(self)
		end
	end)
	btn:HookScript("OnMouseUp", function(self)
		self._gfApplicantActionPressed = nil
		if not (self.IsMouseOver and self:IsMouseOver()) then
			self._gfApplicantActionHovered = nil
		end
		refreshApplicantActionButtonState(self)
	end)
	btn:HookScript("OnEnable", refreshApplicantActionButtonState)
	btn:HookScript("OnDisable", refreshApplicantActionButtonState)
	btn.RefreshApplicantActionState = refreshApplicantActionButtonState
	refreshApplicantActionButtonState(btn)
	return holder, btn
end

function GF.GFUI.CreateApplicantInviteButton(parent)
	local holder, button = createApplicantActionButton(parent, GF.APPLICANT_INVITE_ICON_ATLAS, "✓")
	return holder, button
end

function GF.GFUI.CreateApplicantDeclineButton(parent)
	local holder, button = createApplicantActionButton(parent, GF.APPLICANT_DECLINE_ICON_ATLAS, "×")
	return holder, button
end

function GF.GFUI.CreateApplicantWhisperButton(parent, iconOnly, atlas, disabledAtlas, tintIcon)
	local holder, button = createApplicantActionButton(parent, atlas, nil, nil,
		GF.APPLICANT_WHISPER_ICON_TEXTURE, tintIcon ~= false, iconOnly)
	button._gfApplicantActionDisabledAtlas = disabledAtlas
	return holder, button
end

function GF.GFUI.EnableApplicantActionAtlasTransition(button, duration, overlapCompensation, scheduler)
	local transition = GF.GFUI.CreateAtlasTransition(button.icon, duration,
		overlapCompensation and button._gfApplicantActionNormalAtlas or nil, overlapCompensation, scheduler)
	button._gfApplicantActionTransition = transition
	return transition
end

function GF.GFUI.CreateApplicantViewButton(parent)
	local atlas = GF.APPLICANT_VIEW_ICON_ATLAS or "common-icon-visual"
	local pressedAtlas = GF.APPLICANT_VIEW_ICON_PRESSED_ATLAS
		or "common-icon-visual-pressed"
	local holder, button = createApplicantActionButton(
		parent,
		atlas,
		"◉",
		pressedAtlas)
	return holder, button
end

function GF.GFUI.GetCategoryTitle(categoryID, activityInfo)
	local activity = activityInfo
	if activity then
		for _, field in ipairs({ "fullName", "shortName" }) do
			local value = activity[field]
			if value and value ~= "" then
				return value
			end
		end
	end
	local category = categoryID and C_LFGList.GetLfgCategoryInfo(categoryID)
	return category and category.name or ""
end

function GF.GFUI.ApplySettingsFrameChrome(frame, title)
	if frame == nil then
		return
	end
	if frame.Bg then
		frame.Bg:Hide()
	end
	local titleText = title or "GroupFinder"
	local fontString = resolveSystemPanelTitleText(frame)
	if fontString then
		applySystemPanelTitleStyle(fontString)
		frame.systemTitleText, frame.titletext = fontString, fontString
	end
	if frame.SetTitle then
		pcall(frame.SetTitle, frame, titleText)
		fontString = frame.systemTitleText or resolveSystemPanelTitleText(frame)
	end
	if fontString then
		fontString:SetText(titleText)
		applySystemPanelTitleStyle(fontString)
		if GF.ElvUICompat then
			GF.ElvUICompat.ApplyMainWindowTitle(frame, fontString)
		end
		centerSystemPanelTitle(frame, fontString)
		frame.systemTitleText, frame.titletext = fontString, fontString
	end
	local closeButton = frame.ClosePanelButton or frame.CloseButton
	if closeButton and GF.GFUI.ApplyCommonCloseButtonSkin then
		GF.GFUI.ApplyCommonCloseButtonSkin(closeButton)
	end
end

function GF.GFUI.GetMainFrame()
	local controller = GF.MainFrame
	return controller and controller.frame or nil
end

-- Waypoint UI's selection menu uses a long ease-out tail (roughly half a
-- second) plus a small positional settle.  The opening motion here follows
-- that cadence: most of the visual change happens early, while the final few
-- pixels decelerate gently into the anchored position.
local POPUP_MOTION_PRESETS = GF.UI_MOTION.popup

local popupOpenAnimations = setmetatable({}, { __mode = "k" })
local popupMenuTweenTokens = setmetatable({}, { __mode = "k" })

local function resolvePopupMotionOptions(options)
	options = type(options) == "table" and options or {}
	local preset = POPUP_MOTION_PRESETS[options.preset or "dialog"]
		or POPUP_MOTION_PRESETS.dialog
	return {
		duration = math.max(0.01,
			tonumber(options.duration) or preset.duration),
		alphaFrom = math.max(0, math.min(1,
			tonumber(options.alphaFrom) or preset.alphaFrom)),
		scaleFrom = math.max(0.01,
			tonumber(options.scaleFrom) or preset.scaleFrom),
		translateX = tonumber(options.translateX) or preset.translateX or 0,
		translateY = tonumber(options.translateY) or preset.translateY or 0,
		origin = options.origin or preset.origin,
	}
end

local function createPopupOpenAnimation(frame, options)
	if not (frame and type(frame.CreateAnimationGroup) == "function") then
		return nil
	end
	local config = resolvePopupMotionOptions(options)
	local ok, group = pcall(frame.CreateAnimationGroup, frame)
	if not ok or not group or type(group.CreateAnimation) ~= "function" then
		return nil
	end

	local alpha = group:CreateAnimation("Alpha")
	if alpha then
		if type(alpha.SetFromAlpha) == "function" then
			alpha:SetFromAlpha(1)
		end
		if type(alpha.SetToAlpha) == "function" then
			alpha:SetToAlpha(config.alphaFrom)
		end
		if type(alpha.SetDuration) == "function" then
			alpha:SetDuration(config.duration)
		end
		if type(alpha.SetSmoothing) == "function" then
			-- The group plays in reverse. IN on the authored timeline becomes
			-- the ease-out opening curve seen on screen.
			alpha:SetSmoothing("IN")
		end
		if type(alpha.SetOrder) == "function" then
			alpha:SetOrder(1)
		end
	end

	local scale
	if config.scaleFrom ~= 1 then
		scale = group:CreateAnimation("Scale")
	end
	if scale then
		if type(scale.SetScaleFrom) == "function" then
			scale:SetScaleFrom(1, 1)
		end
		if type(scale.SetScaleTo) == "function" then
			scale:SetScaleTo(config.scaleFrom, config.scaleFrom)
		end
		if type(scale.SetOrigin) == "function" then
			scale:SetOrigin(config.origin, 0, 0)
		end
		if type(scale.SetDuration) == "function" then
			scale:SetDuration(config.duration)
		end
		if type(scale.SetSmoothing) == "function" then
			scale:SetSmoothing("IN")
		end
		if type(scale.SetOrder) == "function" then
			scale:SetOrder(1)
		end
	end

	local translation = group:CreateAnimation("Translation")
	if translation then
		if type(translation.SetOffset) == "function" then
			translation:SetOffset(config.translateX, config.translateY)
		end
		if type(translation.SetDuration) == "function" then
			translation:SetDuration(config.duration)
		end
		if type(translation.SetSmoothing) == "function" then
			translation:SetSmoothing("IN")
		end
		if type(translation.SetOrder) == "function" then
			translation:SetOrder(1)
		end
	end

	if not (alpha or scale or translation) then
		return nil
	end
	if options and type(options.onFinished) == "function" then
		group:SetScript("OnFinished", function()
			options.onFinished(frame)
		end)
	end
	popupOpenAnimations[frame] = {
		group = group,
		config = config,
	}
	return group
end

local function cancelPopupMenuTicker(ticker)
	if ticker and type(ticker.Cancel) == "function" then
		pcall(ticker.Cancel, ticker)
	end
end

local function popupExpoOut(progress)
	if progress >= 1 then
		return 1
	end
	if progress <= 0 then
		return 0
	end
	return 1 - (2 ^ (-10 * progress))
end

-- Blizzard's native Menu compositor intentionally disallows
-- CreateAnimationGroup on its pooled menu Frame. It does allow SetAlpha and
-- exposes a lifecycle-owned NewTicker, so native context menus use Waypoint's
-- Expo-out opacity curve without disabling the compositor or changing menu
-- anchors and mouse hit rectangles.
local function playNativeMenuOpenAlphaTween(frame, options)
	if not (frame and type(frame.SetAlpha) == "function") then
		return false
	end
	local config = resolvePopupMotionOptions(options)
	local token = (popupMenuTweenTokens[frame] or 0) + 1
	popupMenuTweenTokens[frame] = token
	local alphaSet = pcall(frame.SetAlpha, frame, config.alphaFrom)
	if not alphaSet then
		popupMenuTweenTokens[frame] = nil
		return false
	end

	-- Zero interval lets the compositor update once per rendered frame instead
	-- of capping the fade at 60 Hz on high-refresh displays.
	local tickSeconds = 0
	local fallbackStep = 1 / 60
	local clock = GetTimePreciseSec or GetTime
	local startedAt = type(clock) == "function" and clock() or nil
	local elapsedFallback = 0
	local function update(ticker)
		if popupMenuTweenTokens[frame] ~= token then
			cancelPopupMenuTicker(ticker)
			return
		end
		if type(frame.IsShown) == "function" and not frame:IsShown() then
			popupMenuTweenTokens[frame] = nil
			cancelPopupMenuTicker(ticker)
			return
		end
		local elapsed
		if startedAt then
			elapsed = math.max(0, clock() - startedAt)
		else
			elapsedFallback = elapsedFallback + fallbackStep
			elapsed = elapsedFallback
		end
		local progress = math.min(1, elapsed / config.duration)
		local eased = popupExpoOut(progress)
		frame:SetAlpha(config.alphaFrom
			+ ((1 - config.alphaFrom) * eased))
		if progress >= 1 then
			frame:SetAlpha(1)
			popupMenuTweenTokens[frame] = nil
			cancelPopupMenuTicker(ticker)
		end
	end

	if type(frame.NewTicker) == "function" then
		local ok = pcall(frame.NewTicker, frame, tickSeconds, update)
		if ok then
			return true
		end
	end
	if C_Timer and type(C_Timer.NewTicker) == "function" then
		local ok = pcall(C_Timer.NewTicker, tickSeconds, update)
		if ok then
			return true
		end
	end
	popupMenuTweenTokens[frame] = nil
	frame:SetAlpha(1)
	return false
end

local function playPopupAnimationGroup(group)
	if not (group and type(group.Play) == "function") then
		return false
	end
	if type(group.Restart) == "function" then
		local ok = pcall(group.Restart, group, true)
		return ok == true
	end
	if type(group.IsPlaying) == "function" and group:IsPlaying()
		and type(group.Stop) == "function"
	then
		group:Stop()
	end
	local ok = pcall(group.Play, group, true)
	return ok == true
end

local function inheritsWindowFloatMotion(frame)
	local main = GF.MainFrame and GF.MainFrame.frame
	local parent = frame and frame.GetParent and frame:GetParent()
	while parent do
		-- The main shell is published before its lazy contents and controller
		-- are built. Include that cold path without allocating child animations.
		if parent == main or parent._gfWindowMotion then
			return true
		end
		parent = parent.GetParent and parent:GetParent()
	end
	return false
end

function GF.GFUI.PlayPopupOpenAnimation(frame, options)
	if not frame then
		return false
	end
	if type(options) == "table" and options.preset == "menu" then
		-- Never affect Blizzard or another addon's menus. Only GroupFinder-owned
		-- descriptions opt into this path, and release restores the pooled frame
		-- before the compositor can reuse it.
		if options.groupFinderOwned ~= true then
			return false
		end
		-- Motion never opts a menu into window-style sounds. Only a surface
		-- with an explicit sound owner may request that separate feedback.
		if options.sound == true then
			GF.GFUI.SetPopupSoundShown(frame, true, options)
			if type(frame.HookScript) == "function" and not frame._gfMenuSoundHideInstalled then
				frame._gfMenuSoundHideInstalled = true
				frame:HookScript("OnHide", function(owner)
					GF.GFUI.SetPopupSoundShown(owner, false)
				end)
			end
		end
		return playNativeMenuOpenAlphaTween(frame, options)
	end
	if type(options) == "table" and options.preset == "flyout" and options.sound == true then
		GF.GFUI.InstallPopupSounds(frame, options)
		GF.GFUI.SetPopupSoundShown(frame, true, options)
	end
	-- Ordinary contents inherit the window's reveal. Hover flyouts open later
	-- as independent surfaces even when their parent is the main window.
	if not (type(options) == "table" and options.preset == "flyout")
		and inheritsWindowFloatMotion(frame)
	then
		return false
	end
	local state = popupOpenAnimations[frame]
	local group = state and state.group
	if not group then
		group = createPopupOpenAnimation(frame, options)
	end
	-- Author the animations from their resting state to the offset state, then
	-- reverse the group so it opens from transparent/offset back to rest. This
	-- avoids changing the frame's real anchors, which is important for nested
	-- menus and mouse hit-testing while they animate.
	return playPopupAnimationGroup(group)
end

function GF.GFUI.StopPopupOpenAnimation(frame)
	if not frame then
		return false
	end
	popupMenuTweenTokens[frame] = (popupMenuTweenTokens[frame] or 0) + 1
	local changed = false
	local state = popupOpenAnimations[frame]
	local group = state and state.group
	if group and type(group.Stop) == "function" then
		changed = pcall(group.Stop, group) or changed
	end
	if type(frame.SetAlpha) == "function" then
		changed = pcall(frame.SetAlpha, frame, 1) or changed
	end
	return changed
end

function GF.GFUI.SuppressNextPopupOpenAnimation(frame)
	if not frame then
		return false
	end
	frame._gfSuppressNextPopupOpenMotion = true
	return true
end

function GF.GFUI.InstallPopupOpenAnimation(frame, options)
	if not (frame and type(frame.HookScript) == "function") then
		return false
	end
	frame._gfPopupOpenMotionOptions = options
	if not options or (options.preset or "dialog") == "dialog" then
		GF.GFUI.InstallPopupSounds(frame, options)
	end
	if frame._gfPopupOpenMotionInstalled then
		return true
	end
	frame._gfPopupOpenMotionInstalled = true
	frame:HookScript("OnShow", function(owner)
		if owner._gfSuppressNextPopupOpenMotion == true then
			owner._gfSuppressNextPopupOpenMotion = nil
			GF.GFUI.StopPopupOpenAnimation(owner)
			return
		end
		GF.GFUI.PlayPopupOpenAnimation(
			owner,
			owner._gfPopupOpenMotionOptions)
	end)
	return true
end

function GF.GFUI.InstallMenuOpenAnimation(rootDescription, options)
	if not (type(options) == "table"
		and options.groupFinderOwned == true
		and rootDescription
		and type(rootDescription.AddMenuAcquiredCallback) == "function")
	then
		return false
	end
	rootDescription:AddMenuAcquiredCallback(function(menuFrame)
		GF.GFUI.PlayPopupOpenAnimation(menuFrame, options)
	end)
	if type(rootDescription.AddMenuReleasedCallback) == "function" then
		rootDescription:AddMenuReleasedCallback(function(menuFrame)
			if options.sound == true then GF.GFUI.SetPopupSoundShown(menuFrame, false, options) end
			GF.GFUI.StopPopupOpenAnimation(menuFrame)
		end)
	end
	return true
end

local satelliteFrames = {}

-- 返回副本，供可选调试视图枚举窗口，不暴露可修改的注册表。
function GF.GFUI.GetSatelliteFrames()
	local frames = {}
	for index, frame in ipairs(satelliteFrames) do
		frames[index] = frame
	end
	return frames
end

function GF.GFUI.RegisterSatelliteFrame(frame)
	if frame == nil then
		return
	end
	for _, registered in ipairs(satelliteFrames) do
		if registered == frame then
			return
		end
	end
	table.insert(satelliteFrames, frame)
	if frame._gfScaleWithPanel ~= false then
		if GF.ApplyPanelScale then
			GF.ApplyPanelScale()
		elseif GF.GetPanelScale and frame.SetScale then
			local desiredScale = GF.GetPanelScale()
			local current = frame.GetScale and frame:GetScale()
			if current == nil or math.abs(current - desiredScale) > 0.0001 then
				frame:SetScale(desiredScale)
			end
		end
	end
	local applyLayers = GF.GFUI.ApplySatelliteFrameLayers
	if applyLayers then applyLayers() end
end

function GF.GFUI.RaiseFrame(frame)
	if frame and frame.Raise then
		frame:Raise()
		if frame == GF.GFUI.GetMainFrame() and GF.GFUI.RaiseMainFrameSatelliteGroup then
			GF.GFUI.RaiseMainFrameSatelliteGroup()
		end
	end
end

-- UIParent 独立窗 + 跟随主框 strata/level；需要浮在主框上方的窗口可设置 levelOffset/raise。
function GF.GFUI.ApplySatelliteFrameLayers(strataOverride)
	local mainFrame = GF.GFUI.GetMainFrame()
	local strata = strataOverride
		or (mainFrame and mainFrame.GetFrameStrata and mainFrame:GetFrameStrata())
		or (GF.GetFrameStrata and GF.GetFrameStrata())
		or "MEDIUM"
	local mainLevel = mainFrame and mainFrame.GetFrameLevel and mainFrame:GetFrameLevel()
	-- A background drawer's entire content and shade belong below the main
	-- window. Reserve enough levels once, instead of fading the whole drawer.
	if mainLevel and GF.GFUI.GetPanelContentTop then
		for _, f in ipairs(satelliteFrames) do
			if (f._gfLevelOffset or 5) < 0 and f._gfPanelDimmer
				and f._gfPanelDimmer.active then
				local span = GF.GFUI.GetPanelContentTop(f) - f:GetFrameLevel() + 1
				if mainLevel < span + 3 then
					mainLevel = span + 3
					mainFrame:SetFrameLevel(mainLevel)
				end
			end
		end
	end
	local mainShadeTop = mainLevel
	if mainFrame and mainFrame._gfPanelDimmer and mainFrame._gfPanelDimmer.active then
		mainShadeTop = GF.GFUI.RefreshPanelDimmer(mainFrame)
	end
	for i = 1, #satelliteFrames do
		local f = satelliteFrames[i]
		if f and f.SetFrameStrata then
			f:SetFrameStrata(strata)
		end
		if f and f.SetFrameLevel and mainLevel then
			local offset = f._gfLevelOffset or 5
			local level = mainLevel + offset
			if offset > 0 and mainShadeTop then
				level = math.max(level, mainShadeTop + offset)
			elseif offset < 0 and f._gfPanelDimmer and f._gfPanelDimmer.active then
				local span = GF.GFUI.GetPanelContentTop(f) - f:GetFrameLevel() + 1
				level = mainLevel - span - 2
			end
			f:SetFrameLevel(level)
		end
		if f and f._gfOnSatelliteFrameLayersApplied then
			f:_gfOnSatelliteFrameLayersApplied(strata, mainLevel)
		end
		if f and GF.GFUI.RefreshPanelDimmer then GF.GFUI.RefreshPanelDimmer(f) end
	end
end

function GF.GFUI.RaiseMainFrameSatelliteGroup()
	local mainFrame = GF.GFUI.GetMainFrame()
	if not mainFrame then
		return
	end
	if mainFrame.Raise then
		mainFrame:Raise()
	end
	if GF.GFUI.ApplySatelliteFrameLayers then
		GF.GFUI.ApplySatelliteFrameLayers()
	end
	for i = 1, #satelliteFrames do
		local f = satelliteFrames[i]
		if f and f._gfFollowMainFrameRaise
			and (not f.IsShown or f:IsShown()) then
			if f.Raise then
				f:Raise()
			end
			if f._gfOnSatelliteFrameLayersApplied then
				f:_gfOnSatelliteFrameLayersApplied(
					f.GetFrameStrata and f:GetFrameStrata(),
					mainFrame.GetFrameLevel and mainFrame:GetFrameLevel()
				)
			end
		end
	end
end

function GF.GFUI.ApplySatelliteFrameScale(scale)
	scale = tonumber(scale) or (GF.GetPanelScale and GF.GetPanelScale()) or 1
	local appliedAll = true
	for i = 1, #satelliteFrames do
		local f = satelliteFrames[i]
		if f and f.SetScale and f._gfScaleWithPanel ~= false then
			if GF.TryApplyPanelScaleToFrame then
				if not GF.TryApplyPanelScaleToFrame(f, scale) then
					appliedAll = false
				end
			else
				local currentScale = f.GetScale and f:GetScale()
				if currentScale == nil or math.abs(currentScale - scale) > 0.0001 then
					local protectedInCombat = InCombatLockdown and InCombatLockdown()
						and f.IsProtected and f:IsProtected()
					if protectedInCombat then
						appliedAll = false
					else
						f:SetScale(scale)
					end
				end
			end
		end
	end
	return appliedAll
end

function GF.GFUI.InstallSatelliteFrame(frame, opts)
	if frame == nil then
		return
	end
	local options = opts or {}
	frame._gfLevelOffset = options.levelOffset or 5
	frame._gfRaiseSatelliteFrame = options.raise ~= false
	frame._gfFollowMainFrameRaise = options.followMainRaise == true
	frame._gfScaleWithPanel = options.scaleWithPanel ~= false
	if frame.SetToplevel then
		frame:SetToplevel(options.toplevel ~= false)
	end
	if options.popupMotion ~= false then
		GF.GFUI.InstallPopupOpenAnimation(frame, options.popupMotion or {
			preset = "dialog",
		})
	end
	GF.GFUI.RegisterSatelliteFrame(frame)
	if frame._gfSatelliteStackingInstalled then
		return
	end
	frame._gfSatelliteStackingInstalled = true
	local function raiseConfiguredWindow()
		if frame._gfFollowMainFrameRaise and GF.GFUI.RaiseMainFrameSatelliteGroup then
			GF.GFUI.RaiseMainFrameSatelliteGroup()
		elseif frame._gfRaiseSatelliteFrame then
			GF.GFUI.RaiseFrame(frame)
		else
			GF.GFUI.ApplySatelliteFrameLayers()
		end
	end
	local function shown()
		GF.GFUI.ApplySatelliteFrameLayers()
		if frame._gfScaleWithPanel ~= false then
			if GF.ApplyPanelScale then
				GF.ApplyPanelScale()
			else
				GF.GFUI.ApplySatelliteFrameScale()
			end
		end
		raiseConfiguredWindow()
	end
	frame:HookScript("OnShow", shown)
	frame:HookScript("OnMouseDown", raiseConfiguredWindow)
end

function GF.GFUI.CenterOnMainFrame(frame, offsetY)
	if frame == nil then
		return
	end
	local verticalOffset = offsetY or 0
	local anchor = GF.GFUI.GetMainFrame()
	frame:ClearAllPoints()
	local parent = anchor or UIParent
	local finalOffset = anchor and verticalOffset or (verticalOffset + 40)
	frame:SetPoint("CENTER", parent, "CENTER", 0, finalOffset)
end

function GF.GFUI.CenterOnUIParent(frame, offsetY)
	if frame == nil then
		return
	end
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER", 0, offsetY or 0)
end

-- Private edit handles use only addon-owned frames and existing card art. They
-- work before Blizzard_EditMode loads and never select/register a native system.
function GF.GFUI.CreateIndependentEditSelection(parent, name, selectionStyle)
	local frame = CreateFrame("Frame", name, parent)
	if selectionStyle then
		frame:SetPoint("TOPLEFT", parent, "TOPLEFT", -selectionStyle.inset, selectionStyle.inset)
		frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", selectionStyle.inset, -selectionStyle.inset)
		local hover = CreateFrame("Frame", nil, frame)
		hover:SetAllPoints(frame)
		hover:EnableMouse(false)
		NineSliceUtil.ApplyLayout(hover, selectionStyle.layout, selectionStyle.highlightKit)
		for piece in pairs(selectionStyle.layout) do hover[piece]:SetBlendMode("ADD") end
		hover:SetAlpha(selectionStyle.hoverAlpha)
		hover:Hide()
		frame.hover = hover
	else
		frame:SetAllPoints(parent)
	end
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	local function paint(self, selected)
		self.isSelected = selected
		if selectionStyle then
			local kit = selected and selectionStyle.selectedKit or selectionStyle.highlightKit
			if self.textureKit ~= kit then
				NineSliceUtil.ApplyLayout(self, selectionStyle.layout, kit)
				self.textureKit = kit
			end
			self.hover:Hide()
		else
			GF.GFUI.ApplyControlCardChrome(self, { state = selected and "highlighted" or "normal", centerAlpha = 0 })
		end
		self:Show()
	end
	function frame:ShowSelected() paint(self, true) end
	function frame:ShowHighlighted() paint(self, false) end
	frame:SetScript("OnEnter", function(self)
		if self.hover then self.hover:SetShown(not self.isSelected)
		elseif not self.isSelected then self:ShowSelected(); self.isSelected = false end
	end)
	frame:SetScript("OnLeave", function(self)
		if self.hover then self.hover:Hide()
		elseif not self.isSelected then self:ShowHighlighted() end
	end)
	frame:Hide()
	return frame
end

function GF.GFUI.CreateIndependentEditorPanel(options)
	local style = GF.INDEPENDENT_EDITOR_STYLE
	local panel = CreateFrame("Frame", nil, UIParent)
	local contentWidth = style.width - style.inset * 2
	panel:SetWidth(style.width)
	panel:SetFrameStrata("DIALOG")
	panel:SetFrameLevel(1000)
	panel:SetClampedToScreen(true)
	panel:EnableMouse(true)
	GF.GFUI.ApplyControlCardChrome(panel, { alpha = 1 })
	local function label(value, size, gold)
		local fs = panel:CreateFontString(nil, "OVERLAY")
		fs:SetFont(options.fontPath or STANDARD_TEXT_FONT, size, "")
		fs:SetTextColor(gold and 1 or 0.82, gold and 0.82 or 0.8, gold and 0 or 0.73)
		fs:SetJustifyH("LEFT"); fs:SetHeight(size + 8); fs:SetText(value)
		return fs
	end
	panel.title = label(options.title, style.titleSize, true)
	panel.title:SetHeight(style.titleHeight)
	panel.title:SetPoint("TOPLEFT", style.inset, -style.inset)
	panel.close = CreateFrame("Button", nil, panel)
	panel.close:SetSize(24, 24); panel.close:SetPoint("TOPRIGHT", -8, -8)
	GF.GFUI.ApplyCommonCloseButtonSkin(panel.close)
	panel.close:SetScript("OnClick", options.onClose)
	local y = style.inset + style.titleHeight + 6
	local function paragraph(value, size, minimumHeight)
		local fs = label(value, size)
		fs:SetPoint("TOPLEFT", style.inset, -y)
		fs:SetWidth(contentWidth)
		fs:SetWordWrap(true); fs:SetJustifyV("TOP")
		fs:SetHeight(0)
		-- Measure local copy after wrapping so other locales can add a line.
		local height = math.max(minimumHeight, math.ceil(fs:GetStringHeight()))
		fs:SetHeight(height)
		y = y + height
		return fs
	end
	panel.hint = paragraph(options.hint, style.bodySize, 18)
	y = y + style.textGap
	panel.help = paragraph(GF.L.FLOAT_APPLICANT_EDIT_COMMIT_HINT, style.noteSize, 16)
	panel.help:SetTextColor(0.65, 0.64, 0.59)
	y = y + style.contentGap
	local contentHeight = (options.rows or 1) * (style.rowHeight + style.rowGap) - style.rowGap
	panel.content = CreateFrame("Frame", nil, panel)
	panel.content:SetPoint("TOPLEFT", style.inset, -y)
	panel.content:SetSize(contentWidth, contentHeight)
	panel.positionLabel = label(GF.L.FLOAT_APPLICANT_EDIT_POSITION, style.bodySize)
	panel.positionLabel:SetPoint("TOPLEFT", panel.content, "TOPLEFT", 0, 0)
	panel.positionLabel:SetSize(style.labelWidth, style.rowHeight)
	panel.position = label("", style.bodySize)
	panel.position:SetPoint("TOPRIGHT", panel.content, "TOPRIGHT", 0, 0)
	panel.position:SetSize(contentWidth - style.labelWidth - style.columnGap, style.rowHeight)
	panel.position:SetJustifyH("RIGHT")
	panel.position:SetTextColor(0.92, 0.9, 0.82)
	local buttonWidth = (contentWidth - style.buttonGap) / 2
	panel.reset = GF.GFUI.CreatePanelButton(panel, GF.L.FLOAT_APPLICANT_EDIT_RESET, buttonWidth)
	panel.reset:SetPoint("BOTTOMLEFT", style.inset, style.inset)
	panel.reset:SetScript("OnClick", options.onReset)
	panel.save = GF.GFUI.CreatePanelButton(panel, GF.L.FLOAT_APPLICANT_EDIT_SAVE, buttonWidth)
	panel.save:SetPoint("BOTTOMRIGHT", -style.inset, style.inset)
	panel.save:SetScript("OnClick", options.onSave)
	panel:SetHeight(y + contentHeight + style.actionGap + panel.save:GetHeight() + style.inset)
	panel:Hide()
	return panel
end

function GF.GFUI.PlaceIndependentEditorPanel(panel, preview)
	if not panel:IsShown() then return end
	local style = GF.INDEPENDENT_EDITOR_STYLE
	local ratio = preview:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local left = ((preview:GetLeft() or 0) + preview:GetWidth()) * ratio + style.gap
	if left + panel:GetWidth() > UIParent:GetWidth() - style.inset then
		left = (preview:GetLeft() or 0) * ratio - panel:GetWidth() - style.gap
	end
	left = math.max(style.inset, math.min(left, UIParent:GetWidth() - panel:GetWidth() - style.inset))
	local top = math.max(panel:GetHeight() + style.inset,
		math.min((preview:GetTop() or UIParent:GetHeight()) * ratio, UIParent:GetHeight() - style.inset))
	panel:ClearAllPoints()
	panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
end

function GF.GFUI.CreateSatelliteSettingsFrame(opts)
	local options = opts or {}
	local frame = CreateFrame(
		"Frame", options.name or "GroupFinderAddonSatelliteDialog", UIParent, "SettingsFrameTemplate")
	frame:SetSize(options.width or 480, options.height or 400)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:Hide()
	GF.GFUI.InstallSatelliteFrame(frame, {
		levelOffset = options.levelOffset or 5,
		popupMotion = options.popupMotion,
	})
	GF.GFUI.InstallBodyBackground(frame, {
		layout = "main",
		color = options.backgroundColor,
	})
	GF.GFUI.ApplySettingsFrameChrome(frame, options.title or "")
	GF.GFUI.SetupTitleDragBar(frame)
	if frame.ClosePanelButton and options.onClose then
		frame.ClosePanelButton:SetScript("OnClick", options.onClose)
	end
	local name = frame.GetName and frame:GetName()
	if UISpecialFrames and name then
		tinsert(UISpecialFrames, name)
	end
	return frame
end

function GF.GFUI.PresentSatelliteFrame(frame, opts)
	if frame == nil then
		return
	end
	local options = opts or {}
	if options.title then
		GF.GFUI.ApplySettingsFrameChrome(frame, options.title)
	end
	if options.prepare then
		options.prepare(frame)
	end
	if options.refreshBackground ~= false then
		GF.GFUI.ApplyBodyBackground(frame)
	end
	if options.centerOnUIParent == true then
		GF.GFUI.CenterOnUIParent(frame, options.offsetY or 0)
	else
		GF.GFUI.CenterOnMainFrame(frame, options.offsetY or 0)
	end
	frame:Show()
	if options.onShown then
		options.onShown(frame)
	end
end

function GF.GFUI.InstallWindowFloatMotion(f, options)
	if f._gfWindowMotion then return f._gfWindowMotion end
	options = options or {}
	-- Fade the completed window image once, rather than every overlapping
	-- material separately. Otherwise the fading black backing exposes the
	-- normally occluded decoration in the middle of an entrance/exit.
	-- Configure only at installation, as in WowChat's whole-window alpha path.
	if type(f.SetFlattensRenderLayers) == "function"
		and type(f.SetIsFrameBuffer) == "function"
	then
		f:SetFlattensRenderLayers(true)
		f:SetIsFrameBuffer(true)
	end
	local style = options.style or GF.WINDOW_FLOAT_MOTION_STYLE
	local nativeHide, nativeSetAlpha = f.Hide, f.SetAlpha
	local motion = { value = 1, target = 1, active = false }
	local driver = CreateFrame("Frame", nil, f)
	motion.driver = driver
	motion.baseAlpha = options.multiplyAlpha and f:GetAlpha() or 1
	if options.multiplyAlpha then
		-- Preserve presentation dimming and first-paint gates independently of
		-- the animated visibility. Only this addon-owned frame is wrapped.
		f.SetAlpha = function(_, alpha)
			motion.baseAlpha = alpha
			nativeSetAlpha(f, alpha * motion.value)
		end
	end
	local function captureAnchor()
		motion.anchor = { f:GetPoint(1) }
	end
	local function render()
		local anchor = motion.anchor
		if anchor then
			f:SetPoint(anchor[1], anchor[2], anchor[3], anchor[4],
				anchor[5] + style.offsetY * (1 - motion.value))
		end
		nativeSetAlpha(f, motion.baseAlpha * motion.value)
	end
	function motion:Reset()
		driver:SetScript("OnUpdate", nil)
		self.active, self.value, self.target = false, 1, 1
		render()
		self.anchor = nil
		GF.GFUI.SuppressNextPopupOpenAnimation(f)
	end
	function motion:HideImmediately()
		-- Never restore opaque/resting state while the subtree is still shown.
		-- Restore only its saved anchor before native OnHide persists layout.
		driver:SetScript("OnUpdate", nil)
		self.active = false
		nativeSetAlpha(f, 0)
		local anchor = self.anchor
		if anchor then
			f:SetPoint(anchor[1], anchor[2], anchor[3], anchor[4], anchor[5])
			self.anchor = nil
		end
		nativeHide(f)
		self:Reset()
	end
	local function finish()
		driver:SetScript("OnUpdate", nil)
		motion.active = false
		if motion.target == 0 then
			-- Restore the resting anchor before native OnHide saves window layout.
			motion:HideImmediately()
		else
			motion.anchor = nil
			if options.onOpened then options.onOpened(f) end
		end
	end
	local function advance(_, elapsed)
		if not motion.active or (options.isPaused and options.isPaused()) then return end
		motion.elapsed = math.min(motion.duration, motion.elapsed + elapsed)
		local progress = motion.elapsed / motion.duration
		local eased = motion.target == 1 and (1 - (1 - progress) ^ 3) or progress ^ 2
		motion.value = motion.from + (motion.target - motion.from) * eased
		render()
		if progress >= 1 then finish() end
	end
	local function transition(target)
		if motion.active and motion.target == target then return end
		if not motion.active and not motion.anchor then captureAnchor() end
		motion.from, motion.target, motion.elapsed = motion.value, target, 0
		local duration = target == 1 and style.openDuration or style.closeDuration
		-- Like WowKit, a reversal starts from the current pose and gets the
		-- full compact duration, avoiding an abrupt near-end snap.
		motion.duration = duration
		motion.active = true
		if motion.duration == 0 then finish(); return end
		driver:SetScript("OnUpdate", advance)
	end
	function motion:Open(fresh)
		if fresh then
			self.value, self.active = 0, false
			captureAnchor()
			render()
		end
		transition(1)
	end
	function motion:Close()
		if options.hideImmediately and options.hideImmediately() then
			self:HideImmediately()
		elseif f:IsShown() then
			transition(0)
		end
	end
	function motion:IsClosing()
		return self.active and self.target == 0
	end
	-- Escape closes UISpecialFrames through frame:Hide(), just like the X.
	-- Only this addon-owned frame defers its native hide until the fade ends.
	f.Hide = function() motion:Close() end
	f:HookScript("OnHide", function() motion:Reset() end)
	f._gfWindowMotion = motion
	GF.GFUI.SuppressNextPopupOpenAnimation(f)
	return motion
end

function GF.GFUI.SetupTitleDragBar(frame, onDragStop, onDragMove)
	if frame == nil or frame.gfDragBar then
		return frame and frame.gfDragBar
	end
	frame:SetMovable(true)
	local dragTarget = CreateFrame("Frame", nil, frame)
	dragTarget:SetPoint("TOPLEFT", frame, "TOPLEFT",
		GF.MAIN_WINDOW_DRAG_HANDLE_LEFT_INSET or 76,
		GF.MAIN_WINDOW_DRAG_HANDLE_TOP_OFFSET or 0)
	dragTarget:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT",
		-(GF.MAIN_WINDOW_DRAG_HANDLE_RIGHT_INSET or 78),
		GF.MAIN_WINDOW_DRAG_HANDLE_BOTTOM_OFFSET or -40)
	dragTarget:EnableMouse(true)
	dragTarget:RegisterForDrag("LeftButton")
	local lastLeft, lastTop
	local function readPosition()
		local left = frame.GetLeft and frame:GetLeft()
		local top = frame.GetTop and frame:GetTop()
		if type(left) ~= "number" or type(top) ~= "number" then
			return nil, nil
		end
		return left, top
	end
	local function updateMove()
		if not frame._gfTitleMoving then
			dragTarget:SetScript("OnUpdate", nil)
			return
		end
		local left, top = readPosition()
		if left == nil or (left == lastLeft and top == lastTop) then
			return
		end
		lastLeft, lastTop = left, top
		if onDragMove then
			onDragMove(frame, false)
		end
	end
	local function startMove()
		if frame._gfWindowMotion then frame._gfWindowMotion:Reset() end
		GF.GFUI.RaiseFrame(frame)
		if not frame._gfTitleMoving then
			frame._gfTitleMoving = true
			lastLeft, lastTop = readPosition()
			frame:StartMoving()
			if onDragMove then
				dragTarget:SetScript("OnUpdate", updateMove)
			end
		end
	end
	local function stopMove()
		dragTarget:SetScript("OnUpdate", nil)
		if not frame._gfTitleMoving then
			return
		end
		frame._gfTitleMoving = false
		frame:StopMovingOrSizing()
		lastLeft, lastTop = nil, nil
		if onDragMove then
			onDragMove(frame, true)
		end
		if onDragStop then
			onDragStop(frame)
		end
	end
	dragTarget:SetScript("OnMouseDown", function(_, button)
		if button == "LeftButton" then
			startMove()
		else
			GF.GFUI.RaiseFrame(frame)
		end
	end)
	for _, eventName in ipairs({ "OnMouseUp", "OnDragStop", "OnHide" }) do
		dragTarget:SetScript(eventName, stopMove)
	end
	dragTarget:SetScript("OnDragStart", startMove)
	dragTarget:SetFrameLevel(frame:GetFrameLevel() + 50)
	frame.gfDragBar = dragTarget
	return dragTarget
end

function GF.GetWheelScrollRows()
	return GF.LIST_WHEEL_ROWS_DEFAULT or 3
end

function GF.GetWheelScrollPixels(rowHeight)
	local height = rowHeight or GF.LIST_ROW_H or 52
	return height * GF.GetWheelScrollRows()
end

function GF.GFUI.BindRowWheelScrolling(scroll, force)
	if not scroll then
		return
	end
	local rowHeight = scroll._gfWheelRowH or GF.LIST_ROW_H or 52
	scroll._gfWheelRowH = rowHeight
	if scroll._gfWheelInstalled and not force then
		return
	end
	scroll._gfWheelInstalled = true
	scroll:EnableMouseWheel(true)
	local initialStep = GF.GetWheelScrollPixels(rowHeight)
	if type(scroll.SetPanExtent) == "function" then
		scroll:SetPanExtent(initialStep)
	end

	local function onWheel(frame, direction)
		if type(direction) ~= "number" or direction == 0 then
			return
		end
		local allow = frame._gfWheelAllow
		if type(allow) == "function" and not allow() then
			return
		end
		local pixels = GF.GetWheelScrollPixels(frame._gfWheelRowH)
		if type(frame.SetPanExtent) == "function" then
			frame:SetPanExtent(pixels)
		end
		local current = tonumber(frame:GetVerticalScroll()) or 0
		local limit = tonumber(frame:GetVerticalScrollRange()) or 0
		local destination = current - direction * pixels
		destination = math.min(limit, math.max(0, destination))
		frame:SetVerticalScroll(destination)
		if type(frame._gfOnWheelScrolled) == "function" then
			frame._gfOnWheelScrolled(frame, destination, direction)
		end
	end
	scroll:SetScript("OnMouseWheel", onWheel)
end

function GF.GFUI.CreateScrollFrame(parent, opts)
	local options = opts or {}
	local frame = CreateFrame("ScrollFrame", nil, parent)
	frame._gfWheelRowH = options.rowHeight or GF.LIST_ROW_H or 52
	frame:SetClipsChildren(true)
	GF.GFUI.BindRowWheelScrolling(frame)
	return frame
end

function GF.GFUI.HideLegacyScrollBar(scroll)
	if scroll == nil then
		return
	end
	local attachedBar = scroll.ScrollBar
	if attachedBar and attachedBar.Hide then
		attachedBar:Hide()
	end
	local frameName = scroll.GetName and scroll:GetName()
	if frameName then
		local namedBar = _G[frameName .. "ScrollBar"]
		if namedBar and namedBar.Hide then
			namedBar:Hide()
		end
	end
end

function GF.GFUI.CommitRelayoutSig(panel)
	local signatureProvider = panel and panel.GetRelayoutSig
	if signatureProvider == nil then
		return
	end
	local signature = signatureProvider(panel)
	if signature then
		panel._relayoutSig = signature
	end
end

function GF.GFUI.RefreshListLayoutIfReady(panel, pass)
	local attempt = tonumber(pass) or 0
	if panel == nil or attempt > 5 then
		return
	end
	local list = panel.scrollList
	if list == nil or type(panel.GetRelayoutSig) ~= "function"
		or type(panel.Relayout) ~= "function" then
		return
	end
	local mainWindow = GF.MainFrame and GF.MainFrame.frame
	if mainWindow == nil or not mainWindow:IsShown() then
		return
	end
	local parent = panel.parent
	if parent and not parent:IsShown() then
		return
	end
	if panel._frameResizing or GF._frameResizing then
		return
	end
	if type(panel.UpdateScrollWidth) == "function" then
		panel:UpdateScrollWidth()
	end
	local width = tonumber(list:GetLayoutWidth()) or 0
	if width <= 1 then
		local controller = GF.MainFrame
		if controller and type(controller.ScheduleWhenShown) == "function" then
			controller:ScheduleWhenShown(0, function()
				GF.GFUI.RefreshListLayoutIfReady(panel, attempt + 1)
			end)
		end
		return
	end
	local signature = panel:GetRelayoutSig()
	if signature ~= nil and signature == panel._relayoutSig then
		if type(list.RetainScrollPosition) == "function" then
			list:RetainScrollPosition()
		end
		return
	end
	panel:Relayout({ force = true })
end

local function setTextureColor(texture, color)
	if not texture or not color then
		return
	end
	texture:SetVertexColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
end

local function setNavDividerGradient(texture, startAlpha, endAlpha, color)
	if not texture then
		return
	end
	color = color or GF.NAV_DIVIDER_CENTER_ACCENT_COLOR or { 0.62, 0.55, 0.38 }
	local r, g, b = color[1] or 0.62, color[2] or 0.55, color[3] or 0.38
	if texture.SetGradient and CreateColor then
		local ok = pcall(texture.SetGradient, texture, "VERTICAL", CreateColor(r, g, b, startAlpha), CreateColor(r, g, b, endAlpha))
		if ok then
			return
		end
	end
	if texture.SetGradientAlpha then
		texture:SetGradientAlpha("VERTICAL", r, g, b, startAlpha, r, g, b, endAlpha)
	else
		texture:SetVertexColor(r, g, b, math.max(startAlpha or 0, endAlpha or 0))
	end
end

local function createBrowseDividerCenterAccent(parent)
	local accent = CreateFrame("Frame", nil, parent)
	accent:SetPoint("TOP", parent, "TOP", 0, 0)
	accent:SetPoint("BOTTOM", parent, "BOTTOM", 0, 0)
	accent:SetPoint("CENTER", parent, "CENTER", 0, 0)
	accent:SetWidth(GF.NAV_DIVIDER_CENTER_ACCENT_W or 1)

	local top = accent:CreateTexture(nil, "OVERLAY")
	top:SetTexture(WHITE)
	top:SetPoint("TOPLEFT", accent, "TOPLEFT", 0, 0)
	top:SetPoint("BOTTOMRIGHT", accent, "RIGHT", 0, 0)
	setNavDividerGradient(top, 1, 0)

	local bottom = accent:CreateTexture(nil, "OVERLAY")
	bottom:SetTexture(WHITE)
	bottom:SetPoint("TOPLEFT", accent, "LEFT", 0, 0)
	bottom:SetPoint("BOTTOMRIGHT", accent, "BOTTOMRIGHT", 0, 0)
	setNavDividerGradient(bottom, 0, 1)

	accent.Top = top
	accent.Bottom = bottom
	return accent
end

-- Keep the original body textures on the page-owned divider. An opaque
-- backing isolates their translucent colors from header/footer atlas edges.
-- The same bounds keep the backing and endpoint bridges from overlapping.
local function createNavDividerBase(owner, bounds)
	local function addLine(layer, subLevel, color)
		local texture = owner:CreateTexture(nil, layer, nil, subLevel)
		texture:SetTexture(WHITE)
		setTextureColor(texture, color)
		return texture
	end
	local backing = addLine("ARTWORK", 0, GF.NAV_DIVIDER_BACKING_COLOR)
	backing:SetAllPoints(bounds)

	local leftShadow = addLine("ARTWORK", 1, GF.NAV_DIVIDER_SHADOW_COLOR)
	leftShadow:SetPoint("TOPLEFT", bounds, "TOPLEFT", 0, 0)
	leftShadow:SetPoint("BOTTOMLEFT", bounds, "BOTTOMLEFT", 0, 0)
	leftShadow:SetWidth(2)

	local center = addLine("ARTWORK", 2, GF.NAV_DIVIDER_COLOR)
	center:SetPoint("TOPLEFT", leftShadow, "TOPRIGHT", 0, 0)
	center:SetPoint("BOTTOMRIGHT", bounds, "BOTTOMRIGHT", -2, 0)

	local highlight = addLine("ARTWORK", 3, GF.NAV_DIVIDER_HIGHLIGHT_COLOR)
	highlight:SetPoint("TOPLEFT", center, "TOPLEFT", 0, 0)
	highlight:SetPoint("BOTTOMLEFT", center, "BOTTOMLEFT", 0, 0)
	highlight:SetWidth(1)

	local rightShadow = addLine("ARTWORK", 1, GF.NAV_DIVIDER_SHADOW_COLOR)
	rightShadow:SetPoint("TOPRIGHT", bounds, "TOPRIGHT", 0, 0)
	rightShadow:SetPoint("BOTTOMRIGHT", bounds, "BOTTOMRIGHT", 0, 0)
	rightShadow:SetWidth(2)
	return { backing = backing, center = center, leftShadow = leftShadow,
		highlight = highlight, rightShadow = rightShadow }
end

-- Only the portions outside the content clip belong to the backplate.
-- They meet, but never overlap, the original page-owned body.
local function createNavDividerEndBridges(host)
	local panel = host:GetParent()
	while panel and not panel._gfPanelBorderFrame do panel = panel:GetParent() end
	if not panel then return host end

	local border = panel._gfPanelBorderFrame
	local bounds = CreateFrame("Frame", nil, host)
	bounds:EnableMouse(false)
	bounds:SetAllPoints(host)
	local function createBridge()
		local bridge = CreateFrame("Frame", nil, panel)
		bridge:EnableMouse(false)
		bridge:SetFrameLevel(border:GetFrameLevel() - 1)
		bridge:SetShown(false)
		bridge.parts = createNavDividerBase(bridge, bridge)
		return bridge
	end
	local bridges = { top = createBridge(), bottom = createBridge() }
	local function projectEdge(fraction, height, info, nearMargin, farMargin)
		local sourceHeight = info.logicalHeight
		local inset = fraction * sourceHeight
		if not nearMargin or not farMargin then return fraction * height end
		local scale = math.min(1, height / math.max(1, nearMargin + farMargin))
		if inset <= nearMargin then return inset * scale end
		return nearMargin * scale + (inset - nearMargin)
			* math.max(0, height - (nearMargin + farMargin) * scale)
			/ math.max(1, sourceHeight - nearMargin - farMargin)
	end
	local function hideBridges()
		bridges.top:SetShown(false)
		bridges.bottom:SetShown(false)
	end
	local function layout()
		local top, bottom = border:GetTop(), border:GetBottom()
		local hostTop, hostBottom = host:GetTop(), host:GetBottom()
		local info = GF.GFUI.GetNativeAtlasInfo(GF.MAIN_PANEL_DECORATIVE_BORDER_ATLAS)
		if not top or not bottom or not hostTop or not hostBottom or not info then
			bounds:ClearAllPoints()
			bounds:SetAllPoints(host)
			hideBridges()
			return
		end
		local slice = info.sliceData or {}
		local topInset = projectEdge(GF.NAV_DIVIDER_BORDER_TOP_EDGE or 16 / 171,
			top - bottom, info, slice.marginTop, slice.marginBottom)
		local bottomInset = projectEdge(GF.NAV_DIVIDER_BORDER_BOTTOM_EDGE or 15 / 171,
			top - bottom, info, slice.marginBottom, slice.marginTop)
		local borderScale, hostScale = border:GetEffectiveScale(), host:GetEffectiveScale()
		top, bottom = (top - topInset) * borderScale, (bottom + bottomInset) * borderScale
		hostTop, hostBottom = hostTop * hostScale, hostBottom * hostScale
		local bodyTop, bodyBottom = math.min(top, hostTop), math.max(bottom, hostBottom)
		if bodyTop <= bodyBottom then
			bounds:ClearAllPoints()
			bounds:SetAllPoints(host)
			hideBridges()
			return
		end
		local function anchor(region, from, to)
			local scale = region:GetEffectiveScale()
			region:ClearAllPoints()
			region:SetPoint("TOPLEFT", host, "TOPLEFT", 0, (from - hostTop) / scale)
			region:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, (to - hostBottom) / scale)
		end
		anchor(bounds, bodyTop, bodyBottom)
		local function placeBridge(bridge, from, to)
			bridge:SetFrameLevel(border:GetFrameLevel() - 1)
			if from > to then anchor(bridge, from, to) end
			bridge:SetShown(from > to and host:IsVisible())
		end
		placeBridge(bridges.top, top, hostTop)
		placeBridge(bridges.bottom, hostBottom, bottom)
	end
	host:HookScript("OnShow", layout)
	host:HookScript("OnHide", hideBridges)
	host:HookScript("OnSizeChanged", layout)
	host._gfLayoutNavDividerEnds = layout
	layout()
	return bounds, bridges
end

function GF.GFUI.InstallNavColumnDivider(host)
	if not host or host._gfMeetingStoneDivider then return end
	host:SetWidth(GF.NAV_DIVIDER_W or 3)
	local bounds, bridges = createNavDividerEndBridges(host)
	local parts = createNavDividerBase(host, bounds)
	local centerAccent = createBrowseDividerCenterAccent(host)
	host.CenterAccent = centerAccent
	parts.baseHost = host
	parts.baseBounds = bounds
	parts.endBridges = bridges
	parts.centerAccent = centerAccent
	host._gfMeetingStoneDivider = parts
end

function GF.GFUI.LayoutNavColumnDivider(host)
	local leftPanel = host and host:GetParent()
	if not host or not leftPanel then
		return
	end
	host:ClearAllPoints()
	host:SetPoint("TOP", leftPanel, "TOPRIGHT", GF.NAV_DIVIDER_OFFSET_X or -3, -(GF.NAV_DIVIDER_TOP_OFFSET or 0))
	host:SetPoint("BOTTOM", leftPanel, "BOTTOMRIGHT", GF.NAV_DIVIDER_OFFSET_X or -3, GF.NAV_DIVIDER_BOTTOM_OFFSET or 0)
	host:SetWidth(GF.NAV_DIVIDER_W or 3)
	host:SetFrameLevel((leftPanel:GetFrameLevel() or 1) + 6)
	if host._gfLayoutNavDividerEnds then host._gfLayoutNavDividerEnds() end
end

local function ResetBodyBgTexState(fill)
	fill:SetHorizTile(false)
	fill:SetVertTile(false)
	fill:SetTexCoord(0, 1, 0, 1)
end

function GF.GFUI.LayoutBodyBackground(frame)
	local background = frame and frame.gfBodyBg
	local fill = background and background.fill
	if fill == nil then
		return
	end
	local options = frame._gfBodyBgOpts or {}
	fill:ClearAllPoints()
	if options.layout == "fill" then
		fill:SetAllPoints(frame)
	else
		fill:SetPoint("TOPLEFT", frame, "TOPLEFT",
			GF.FRAME_BG_INSET_LEFT or 7, GF.FRAME_BG_INSET_TOP or -18)
		fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT",
			GF.FRAME_BG_INSET_RIGHT or -2, GF.FRAME_BG_INSET_BOTTOM or 3)
	end
end

local function bodyBackgroundCacheKey(prefix, color, defaults)
	return string.format(
		prefix .. ":%.4f:%.4f:%.4f:%.4f",
		color[1] or defaults[1], color[2] or defaults[2],
		color[3] or defaults[3], color[4] or defaults[4])
end

local function renderBodyBackgroundFill(fill, cacheKey, color, defaults)
	if fill._gfBodyBgCache == cacheKey then
		fill:Show()
		return
	end
	fill._gfBodyBgCache = cacheKey
	fill:SetAtlas(nil)
	fill:SetTexture(nil)
	ResetBodyBgTexState(fill)
	fill:SetColorTexture(
		color[1] or defaults[1], color[2] or defaults[2],
		color[3] or defaults[3], color[4] or defaults[4])
	fill:Show()
end

function GF.GFUI.ApplyBodyBackground(frame)
	local background = frame and frame.gfBodyBg
	local options = frame and frame._gfBodyBgOpts
	local fill = background and background.fill
	if fill == nil or options == nil then
		return
	end
	if frame.Bg then
		frame.Bg:Hide()
	end
	GF.GFUI.LayoutBodyBackground(frame)
	local panelStyle = options.style == "panelBackplate"
	local defaults = panelStyle and { 0, 0, 0, 1 } or { 0.05, 0.05, 0.08, 0.75 }
	local color = options.color
		or (panelStyle and (GF.MAIN_PANEL_BACKPLATE_BG_COLOR or defaults)
			or (GF.BODY_BACKGROUND_COLOR or defaults))
	local prefix = panelStyle and "panelBackplate" or "body"
	renderBodyBackgroundFill(fill, bodyBackgroundCacheKey(prefix, color, defaults), color, defaults)
	if frame._gfSatellitePanelSkinRegistered
		and GF.GFUI.ApplyMainWindowBodySkin
	then
		GF.GFUI.ApplyMainWindowBodySkin(frame)
	end
end

function GF.GFUI.InstallBodyBackground(frame, opts)
	if frame == nil then
		return
	end
	frame._gfBodyBgOpts = opts or {}
	if frame.gfBodyBg == nil then
		local fill = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
		frame.gfBodyBg = { fill = fill }
	end
	GF.GFUI.ApplyBodyBackground(frame)
end

function GF.GFUI.CreateContentPanel(parent)
	local panel = CreateFrame("Frame", nil, parent)
	return panel
end

local function installResizeHandleStyle(handle, frame)
	local style = GF.FRAME_RESIZE_HANDLE_STYLE
	handle:SetSize(style.size, style.size)
	handle:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", style.offsetX, style.offsetY)
	handle:SetNormalAtlas(style.normalAtlas)
	handle:SetHighlightAtlas(style.highlightAtlas)
	handle:SetPushedAtlas(style.pushedAtlas)
	handle:SetAlpha(0)

	-- Match DamageMeterSourceWindow's linear reveal and visibility conditions.
	-- Keep the current alpha on reversal, and stop polling after fading out.
	local function updateVisibility(self, elapsed)
		local visible = frame:IsMouseOver() or self:IsMouseOver() or self:IsActive()
		local alpha = self:GetAlpha()
		local step = elapsed / style.fadeDuration
		alpha = visible and math.min(1, alpha + step) or math.max(0, alpha - step)
		self:SetAlpha(alpha)
		if not visible and alpha == 0 then
			self:SetScript("OnUpdate", nil)
		end
	end
	local function watchVisibility()
		handle:SetScript("OnUpdate", updateVisibility)
	end
	local function resetPressedState()
		handle:SetButtonState("NORMAL", false)
		handle:GetHighlightTexture():Show()
	end

	frame:HookScript("OnEnter", watchVisibility)
	handle:HookScript("OnShow", watchVisibility)
	handle:HookScript("OnEnter", watchVisibility)
	handle:HookScript("OnLeave", watchVisibility)
	handle:HookScript("OnMouseDown", function(self)
		if self:IsActive() then
			self:SetButtonState("PUSHED", true)
			self:GetHighlightTexture():Hide()
			watchVisibility()
		end
	end)
	handle:HookScript("OnMouseUp", function()
		resetPressedState()
		watchVisibility()
	end)
	handle:HookScript("OnHide", function(self)
		-- End a drag through the template so layout/save callbacks still run.
		if self:IsActive() then
			self:OnMouseUp()
		end
		resetPressedState()
		self:SetScript("OnUpdate", nil)
		self:SetAlpha(0)
	end)
	if handle:IsShown() then
		watchVisibility()
	end
end

function GF.GFUI.AttachResizeController(frame, opts)
	if frame == nil then
		return nil
	end
	if frame._gfResizeController then
		return frame._gfResizeController
	end
	local options = opts or {}
	local controller = {
		target = frame,
		onProgress = options.onResize,
		onStopped = options.onResizeStopped,
	}
	frame:SetResizable(true)
	local handle = CreateFrame("Button", nil, frame, "PanelResizeButtonTemplate")
	handle:SetFrameLevel(frame:GetFrameLevel() + 30)
	if handle.Init then
		handle:Init(
			frame,
			options.minW or GF.FRAME_MIN_W,
			options.minH or GF.FRAME_MIN_H,
			nil,
			nil
		)
	end
	if controller.onProgress then
		handle:SetOnResizeCallback(function(_, width, height, isActive)
			controller.onProgress(controller.target, width, height, isActive)
		end)
	end
	if controller.onStopped then
		handle:SetOnResizeStoppedCallback(function()
			controller.onStopped(controller.target)
		end)
	end
	local nativeMouseDown = handle:GetScript("OnMouseDown")
	if nativeMouseDown then
		handle:SetScript("OnMouseDown", function(button, ...)
			if frame._gfWindowMotion then frame._gfWindowMotion:Reset() end
			return nativeMouseDown(button, ...)
		end)
	end
	installResizeHandleStyle(handle, frame)
	controller.handle = handle
	frame._gfResizeController = controller
	return controller
end

-- Main-window-only viewport policy. Keep the content's logical minimum size;
-- on a smaller display cap its rendered scale instead of crushing its layout.
function GF.GFUI.InstallMainWindowScreenBounds(frame)
	if frame._gfScreenBounds then return frame._gfScreenBounds end
	local controller = {}
	local driver = CreateFrame("Frame")
	controller.driver = driver
	frame._gfScreenBounds = controller
	local function number(value)
		if issecretvalue and issecretvalue(value) then return nil end
		if canaccessvalue and not canaccessvalue(value) then return nil end
		if type(value) ~= "number" or value ~= value
			or value == math.huge or value == -math.huge then return nil end
		return value
	end
	local function positive(value)
		value = number(value)
		return value and value > 0 and value or nil
	end
	local function protectedInCombat()
		return InCombatLockdown and InCombatLockdown()
			and frame.IsProtected and frame:IsProtected()
	end
	function controller:Queue(scale)
		self.pendingScale = scale
		-- Coalesce display events and wait until UIParent has its new dimensions.
		-- The driver has no hidden parent, so a closed main window also updates.
		driver:SetScript("OnUpdate", function()
			driver:SetScript("OnUpdate", nil)
			local pending = self.pendingScale
			self.pendingScale = nil
			self:Apply(pending)
		end)
	end
	function controller:Apply(requestedScale)
		if self.applying then return true end
		local scale = positive(requestedScale or (GF.GetPanelScale and GF.GetPanelScale()) or 1)
		if not scale or (frame.IsForbidden and frame:IsForbidden()) then return false end
		if protectedInCombat() then
			self.pendingScale = scale
			driver:RegisterEvent("PLAYER_REGEN_ENABLED")
			return false
		end
		-- An entrance/exit animation owns its temporary anchor. Let it finish so
		-- fitting cannot cancel a close or save an animated offset as a position.
		if frame._gfWindowMotion and frame._gfWindowMotion.active then
			self:Queue(scale)
			return false
		end
		if self.pendingLayout then
			self.pendingLayout = nil
			GF.ApplyFrameLayout(frame)
			return true
		end
		local parent = frame:GetParent()
		if not (UIParent and parent) then return false end
		local screenW, screenH = positive(UIParent:GetWidth()), positive(UIParent:GetHeight())
		local rootScale = positive(UIParent:GetEffectiveScale())
		local parentScale = positive(parent:GetEffectiveScale())
		local width, height = positive(frame:GetWidth()), positive(frame:GetHeight())
		local currentScale = positive(frame:GetScale())
		if not (screenW and screenH and rootScale and parentScale and width and height and currentScale) then
			return false
		end
		local insets = GF.FRAME_SCREEN_INSETS
		local minW, minH = GF.FRAME_MIN_W, GF.FRAME_MIN_H
		local horizontal = insets.left + insets.right
		local vertical = insets.top + insets.bottom
		local availableW = positive(screenW * rootScale / parentScale)
		local availableH = positive(screenH * rootScale / parentScale)
		if not (availableW and availableH) then return false end
		scale = math.min(scale, availableW / (minW + horizontal), availableH / (minH + vertical))
		if not positive(scale) then return false end
		local maxW = positive(availableW / scale - horizontal)
		local maxH = positive(availableH / scale - vertical)
		if not (maxW and maxH) then return false end
		maxW, maxH = math.max(minW, maxW), math.max(minH, maxH)
		local newW = math.max(minW, math.min(width, maxW))
		local newH = math.max(minH, math.min(height, maxH))
		self.applying = true
		-- Offset signs match EditModeSystemMixin: enlarge the native clamp rect
		-- to include the portrait and the entire bottom-right resize handle.
		frame:SetClampRectInsets(-insets.left, insets.right, insets.top, -insets.bottom)
		frame:SetClampedToScreen(true)
		local resized = math.abs(width - newW) > 0.001 or math.abs(height - newH) > 0.001
		-- Expand/remove old bounds before setting a new size, then install the
		-- current bounds in both the native frame and PanelResizeButtonMixin.
		frame:SetResizeBounds(minW, minH)
		if math.abs(currentScale - scale) > 0.00001 then frame:SetScale(scale) end
		if resized then frame:SetSize(newW, newH) end
		frame:SetResizeBounds(minW, minH, maxW, maxH)
		local handle = frame._gfResizeController and frame._gfResizeController.handle
		if handle then
			handle:SetMaxWidth(maxW)
			handle:SetMaxHeight(maxH)
		end
		if resized and GF.SaveFrameLayout then GF.SaveFrameLayout(frame) end
		self.applying = nil
		self.pendingScale = nil
		driver:UnregisterEvent("PLAYER_REGEN_ENABLED")
		return true
	end
	for _, event in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED", "PLAYER_ENTERING_WORLD" }) do
		driver:RegisterEvent(event)
	end
	driver:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_REGEN_ENABLED" then
			driver:UnregisterEvent(event)
			controller:Queue(controller.pendingScale)
		else
			controller:Queue()
		end
	end)
	frame:HookScript("OnShow", function() controller:Apply() end)
	controller:Apply()
	return controller
end
