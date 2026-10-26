local _, GF = ...

GF.GFUI = GF.GFUI or {}
local WHITE = GF.WHITE_TEXTURE
local EMPTY_OPTIONS = {}

-- 共享三段式列表行背景渲染。

local ROW_BACKGROUND_ATLAS = GF.ROW_BACKGROUND_ATLAS or "UI-QuestTracker-Secondary-Objective-Header"
local ROW_BACKGROUND_STATE_COLORS = GF.ROW_BACKGROUND_STATE_COLORS or {
	red = { 1, 0.16, 0.12, 1 },
	blue = { 0.36, 0.68, 1, 1 },
	green = { 0.14, 0.95, 0.24, 1 },
	grey = { 0.52, 0.52, 0.52, 1 },
}

function GF.GFUI.CreateRowBackgroundPieces(parent, layer, subLevel)
	local pieces = {}
	if not (parent and parent.CreateTexture) then
		return pieces
	end
	for _, key in ipairs({ "left", "middle", "right" }) do
		local tex = parent:CreateTexture(nil, layer or "BACKGROUND", nil, subLevel or -2)
		pieces[key] = tex
	end
	return pieces
end

local function setRowBackgroundPiecesShown(pieces, shown)
	for _, piece in pairs(pieces or {}) do
		if piece.SetShown then
			piece:SetShown(shown == true)
		end
	end
end

function GF.GFUI.SetRowBackgroundPiecesShown(pieces, shown)
	setRowBackgroundPiecesShown(pieces, shown)
end

local function getRowBackgroundProfile(opts)
	if type(opts) == "table" and type(opts.profile) == "table" then
		return opts.profile
	end
	if type(opts) == "table" and opts.useGlobalProfile == false then
		return EMPTY_OPTIONS
	end
	return type(GF.ROW_BACKGROUND_PROFILE) == "table"
		and GF.ROW_BACKGROUND_PROFILE
		or EMPTY_OPTIONS
end

local function getRowBackgroundOption(opts, profile, key, fallback)
	if type(opts) == "table" and opts[key] ~= nil then
		return opts[key]
	end
	if type(profile) == "table" and profile[key] ~= nil then
		return profile[key]
	end
	return fallback
end

local function getRowBackgroundMetrics(opts)
	opts = type(opts) == "table" and opts or EMPTY_OPTIONS
	local profile = getRowBackgroundProfile(opts)
	local sourceW = math.max(
		1,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"sourceWidth",
			GF.ROW_BACKGROUND_SOURCE_WIDTH or 564)) or 564)
	local sourceH = math.max(
		1,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"sourceHeight",
			GF.ROW_BACKGROUND_SOURCE_HEIGHT or 52)) or 52)
	local sourceCapW = math.max(
		0,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"sourceCapWidth",
			GF.ROW_BACKGROUND_SOURCE_CAP_WIDTH or 18)) or 18)
	local topSourceH = math.max(
		0,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"topSourceHeight",
			GF.ROW_BACKGROUND_TOP_SOURCE_HEIGHT or 8)) or 8)
	local cropTop = math.max(
		0,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"cropTopPixels",
			0)) or 0)
	local cropBottom = math.max(
		0,
		tonumber(getRowBackgroundOption(
			opts,
			profile,
			"cropBottomPixels",
			0)) or 0)
	cropTop = math.min(cropTop, math.max(sourceH - 1, 0))
	cropBottom = math.min(
		cropBottom,
		math.max(sourceH - cropTop - 1, 0))

	local visibleTop = cropTop
	local visibleBottom = sourceH - cropBottom
	local effectiveSourceH = math.max(1, visibleBottom - visibleTop)
	local split = math.max(
		visibleTop,
		math.min(visibleTop + topSourceH, visibleBottom))
	-- Scalars stay local to this paint, including during synchronous reentry.
	return profile, sourceW, sourceH, sourceCapW,
		visibleTop, visibleBottom, effectiveSourceH, split
end

local function getRowBackgroundAtlasInfo(atlas)
	atlas = atlas or ROW_BACKGROUND_ATLAS
	if C_Texture and C_Texture.GetAtlasInfo then
		local info = C_Texture.GetAtlasInfo(atlas)
		if info
			and type(info.leftTexCoord) == "number"
			and type(info.rightTexCoord) == "number"
			and type(info.topTexCoord) == "number"
			and type(info.bottomTexCoord) == "number" then
			return info
		end
	end
	return nil
end

local function setRowBackgroundPieceTexture(piece, atlas, atlasInfo)
	if not piece then
		return false
	end
	if atlasInfo then
		local file = atlasInfo.file or atlasInfo.filename
		if file then
			piece:SetTexture(file)
			return true
		end
	end
	return atlasInfo ~= nil and GF.GFUI.TrySetAtlas(piece, atlas or ROW_BACKGROUND_ATLAS, false)
end

local function setRowBackgroundPieceCoords(piece, texLeft, texRight, texTop, texBottom, opts, atlas, atlasInfo)
	if setRowBackgroundPieceTexture(piece, atlas, atlasInfo) then
		local left = atlasInfo and atlasInfo.leftTexCoord or 0
		local right = atlasInfo and atlasInfo.rightTexCoord or 1
		local top = atlasInfo and atlasInfo.topTexCoord or 0
		local bottom = atlasInfo and atlasInfo.bottomTexCoord or 1
		local atlasW = right - left
		local atlasH = bottom - top
		piece:SetTexCoord(
			left + (atlasW * texLeft),
			left + (atlasW * texRight),
			top + (atlasH * texTop),
			top + (atlasH * texBottom)
		)
		return true
	end
	local fallbackTexture = opts and opts.fallbackTexture
	if fallbackTexture then
		piece:SetTexture(fallbackTexture)
		piece:SetTexCoord(texLeft, texRight, texTop, texBottom)
		return false
	end
	piece:SetTexture(WHITE)
	piece:SetTexCoord(0, 1, 0, 1)
	return false
end

local function applyRowBackgroundTint(piece, state, alpha, atlasApplied, opts)
	if not piece then
		return
	end
	opts = type(opts) == "table" and opts or EMPTY_OPTIONS
	alpha = tonumber(alpha) or 1
	local preserveAtlasColor = opts.preserveAtlasColor == true
	local vertexColor = preserveAtlasColor and nil or opts.vertexColor
	if not preserveAtlasColor
		and type(vertexColor) ~= "table"
		and GF.GetListBackgroundColor
	then
		vertexColor = GF.GetListBackgroundColor(state)
	end
	if preserveAtlasColor then
		if piece.SetDesaturated then
			piece:SetDesaturated(false)
		end
		-- Textures are recycled between rows, so explicitly clear any tint left
		-- by their previous owner. A neutral multiplier reveals the atlas's own
		-- authored color; it is not a caller-selected white style.
		piece:SetVertexColor(1, 1, 1, 1)
	elseif type(vertexColor) == "table" then
		if atlasApplied and piece.SetDesaturated then
			local desaturated = opts.desaturated
			if desaturated == nil then
				-- Configured colors, including normal/white, tint a neutral atlas.
				desaturated = true
			end
			piece:SetDesaturated(desaturated == true)
		elseif piece.SetDesaturated then
			piece:SetDesaturated(false)
		end
		piece:SetVertexColor(vertexColor[1] or 1, vertexColor[2] or 1, vertexColor[3] or 1, vertexColor[4] or 1)
	elseif atlasApplied and state and state ~= "normal" then
		local color = ROW_BACKGROUND_STATE_COLORS[state]
		if color then
			if piece.SetDesaturated then
				piece:SetDesaturated(true)
			end
			piece:SetVertexColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
		else
			if piece.SetDesaturated then
				piece:SetDesaturated(false)
			end
			piece:SetVertexColor(1, 1, 1, 1)
		end
	else
		if piece.SetDesaturated then
			piece:SetDesaturated(false)
		end
		piece:SetVertexColor(1, 1, 1, 1)
	end
	piece:SetAlpha(alpha)
end

local function resolveRowBackgroundLayout(row, opts, profile, effectiveSourceHeight, previous)
	opts = type(opts) == "table" and opts or EMPTY_OPTIONS
	local rowH = row and row.GetHeight and row:GetHeight() or 0
	if rowH <= 0 then
		rowH = tonumber(opts and opts.defaultHeight) or GF.LIST_ROW_H_DEFAULT or GF.LIST_ROW_H or 32
	end
	local insetTop = tonumber(getRowBackgroundOption(opts, profile, "insetTop", 0)) or 0
	local insetBottom = tonumber(getRowBackgroundOption(opts, profile, "insetBottom", 0)) or 0
	local pixelAligned = getRowBackgroundOption(
		opts,
		profile,
		"pixelAligned",
		false) == true
	if pixelAligned then
		rowH = math.max(1, math.floor(rowH + 0.5))
		insetTop = math.max(0, math.floor(insetTop + 0.5))
		insetBottom = math.max(0, math.floor(insetBottom + 0.5))
		local maxInsetTotal = math.max(0, rowH - 1)
		if insetTop + insetBottom > maxInsetTotal then
			insetBottom = math.max(0, maxInsetTotal - insetTop)
			insetTop = math.min(insetTop, maxInsetTotal)
		end
	end
	local availableH = math.max(1, rowH - insetTop - insetBottom)
	local maxDisplayHeight = getRowBackgroundOption(
		opts,
		profile,
		"maxDisplayHeight",
		nil)
	if maxDisplayHeight == false then
		maxDisplayHeight = nil
	else
		maxDisplayHeight = tonumber(maxDisplayHeight)
	end
	local displayH = maxDisplayHeight and math.min(availableH, maxDisplayHeight)
		or availableH
	local cropReferenceSourceHeight = tonumber(getRowBackgroundOption(
		opts, profile, "cropReferenceSourceHeight", nil))
	if cropReferenceSourceHeight and cropReferenceSourceHeight > 0 then
		-- Crop the screen rectangle along with its UVs; do not magnify the
		-- remaining artwork back to the pre-crop height. Other rows opt out.
		displayH = displayH * math.min(1,
			effectiveSourceHeight / cropReferenceSourceHeight)
	end
	if pixelAligned then
		displayH = math.max(1, math.floor(displayH + 0.5))
	end
	local extraH = math.max(0, availableH - displayH)
	local verticalAlign = tostring(getRowBackgroundOption(
		opts,
		profile,
		"verticalAlign",
		"CENTER")):upper()
	local extraTop
	local extraBottom
	if verticalAlign == "TOP" then
		extraTop = 0
		extraBottom = extraH
	elseif verticalAlign == "BOTTOM" then
		extraTop = extraH
		extraBottom = 0
	elseif pixelAligned then
		extraTop = math.floor(extraH / 2)
		extraBottom = extraH - extraTop
		local oddPixelBias = tostring(getRowBackgroundOption(
			opts,
			profile,
			"oddPixelBias",
			"UP")):upper()
		if oddPixelBias == "DOWN" and extraTop ~= extraBottom then
			extraTop, extraBottom = extraBottom, extraTop
		end
	else
		extraTop = extraH / 2
		extraBottom = extraH - extraTop
	end
	local left = tonumber(opts.insetLeft) or 0
	local right = tonumber(opts.insetRight) or left
	local top, bottom = insetTop + extraTop, insetBottom + extraBottom
	if previous and previous.displayHeight == displayH and previous.insetTop == top
		and previous.insetBottom == bottom and previous.insetLeft == left
		and previous.insetRight == right then return previous end
	-- Returned layouts are snapshots: never mutate an earlier caller's result.
	return { displayHeight = displayH, insetTop = top, insetBottom = bottom,
		insetLeft = left, insetRight = right }
end

local function getRowBackgroundDisplayHeights(layout, splitPixels, visibleTopPixels, effectiveSourceHeight)
	local displayH = layout.displayHeight
	local visibleTopHeight = math.max(
		0,
		splitPixels - visibleTopPixels)
	local topH = math.floor(
		(displayH * visibleTopHeight / effectiveSourceHeight)
		+ 0.5)
	if displayH > 1 then
		topH = math.max(1, math.min(displayH - 1, topH))
	else
		topH = 1
	end
	local bottomH = math.max(0, displayH - topH)
	return displayH, topH, bottomH
end

local function getRowBackgroundCapWidth(layout, sourceCapWidth, effectiveSourceHeight)
	return math.max(
		1,
		math.floor(
			(layout.displayHeight
				* sourceCapWidth
				/ effectiveSourceHeight)
			+ 0.5))
end

-- Read actual geometry so external relayout, reparenting and row reuse are
-- corrected even when the requested layout has not changed. No hook or cache
-- of native anchor state is needed; adapters without getters always repaint.
local function matchesPoint(piece, index, point, relative, relativePoint, x, y)
	local p, r, rp, px, py = piece:GetPoint(index)
	return p == point and r == relative and rp == relativePoint and px == x and py == y
end

local function geometryMatches(piece, row, pieces, key, point, y, height, capWidth, layout)
	if not (piece.GetNumPoints and piece.GetPoint and piece.GetHeight) then return false end
	-- These native getters become secret when the texture's anchors are secret.
	-- Keep the original setter path instead of comparing restricted geometry.
	if piece.IsAnchoringSecret then
		local secret = piece:IsAnchoringSecret()
		if (issecretvalue and issecretvalue(secret)) or secret then return false end
	end
	if piece:GetHeight() ~= height then return false end
	if key == "middle" then
		return piece:GetNumPoints() == 3
			and matchesPoint(piece, 1, "LEFT", pieces.left, "RIGHT", 0, 0)
			and matchesPoint(piece, 2, "RIGHT", pieces.right, "LEFT", 0, 0)
			and matchesPoint(piece, 3, point, row, point, 0, y)
	end
	local x = key == "left" and layout.insetLeft or -layout.insetRight
	return piece.GetWidth and piece:GetWidth() == capWidth
		and piece:GetNumPoints() == 1
		and matchesPoint(piece, 1, point, row, point, x, y)
end

local function layoutRowBackgroundPiece(row, pieces, piece, key, height, texLeft, texRight, texTop, texBottom, verticalMode, opts, layout, capWidth, atlas, atlasInfo)
	if not (row and pieces and piece) then return end
	local bottom = verticalMode == "bottom"
	local point = key == "left" and (bottom and "BOTTOMLEFT" or "TOPLEFT")
		or key == "right" and (bottom and "BOTTOMRIGHT" or "TOPRIGHT")
		or (bottom and "BOTTOM" or "TOP")
	local y = verticalMode == "bottom" and layout.insetBottom or -layout.insetTop
	if not geometryMatches(piece, row, pieces, key, point, y, height, capWidth, layout) then
		piece:ClearAllPoints()
		if key == "left" then
			piece:SetPoint(point, row, point, layout.insetLeft, y)
			piece:SetSize(capWidth, height)
		elseif key == "right" then
			piece:SetPoint(point, row, point, -layout.insetRight, y)
			piece:SetSize(capWidth, height)
		else
			piece:SetPoint("LEFT", pieces.left, "RIGHT", 0, 0)
			piece:SetPoint("RIGHT", pieces.right, "LEFT", 0, 0)
			piece:SetPoint(point, row, point, 0, y)
			piece:SetHeight(height)
		end
	end
	local atlasApplied = setRowBackgroundPieceCoords(piece, texLeft, texRight, texTop, texBottom, opts, atlas, atlasInfo)
	applyRowBackgroundTint(piece, opts and opts.state or "normal", opts and opts.alpha or 1, atlasApplied, opts)
	piece:Show()
end

function GF.GFUI.ApplyRowBackgroundPieces(row, pieces, opts)
	if not pieces then
		return false
	end
	opts = type(opts) == "table" and opts or EMPTY_OPTIONS
	local mode = opts.mode or "full"
	if mode == "hidden" then
		setRowBackgroundPiecesShown(pieces, false)
		return true
	end
	local profile, sourceWidth, sourceHeight, sourceCapWidth,
		visibleTopPixels, visibleBottomPixels, effectiveSourceHeight, splitPixels = getRowBackgroundMetrics(opts)
	-- Keep metadata off the pieces table: callers enumerate it as textures.
	local cacheOwner = pieces.left or pieces.middle or pieces.right
	local layout = resolveRowBackgroundLayout(row, opts, profile, effectiveSourceHeight,
		cacheOwner and cacheOwner._gfRowBackgroundLayout)
	if cacheOwner then cacheOwner._gfRowBackgroundLayout = layout end
	local leftTexCoord = sourceCapWidth / sourceWidth
	local rightTexCoord = 1 - leftTexCoord
	local visibleTexTop = visibleTopPixels / sourceHeight
	local visibleTexBottom = visibleBottomPixels / sourceHeight
	local splitTexCoord = splitPixels / sourceHeight
	local displayH, topH, bottomH = getRowBackgroundDisplayHeights(
		layout, splitPixels, visibleTopPixels, effectiveSourceHeight)
	local capWidth = getRowBackgroundCapWidth(layout, sourceCapWidth, effectiveSourceHeight)
	-- Query once per paint, not once per piece. A missing or changed atlas is
	-- still retried on the next paint; no permanent positive/negative cache.
	local atlas = opts.atlas or ROW_BACKGROUND_ATLAS
	local atlasInfo = getRowBackgroundAtlasInfo(atlas)
	if mode == "top" then
		layoutRowBackgroundPiece(row, pieces, pieces.left, "left", topH, 0, leftTexCoord, visibleTexTop, splitTexCoord, "top", opts, layout, capWidth, atlas, atlasInfo)
		layoutRowBackgroundPiece(row, pieces, pieces.middle, "middle", topH, leftTexCoord, rightTexCoord, visibleTexTop, splitTexCoord, "top", opts, layout, capWidth, atlas, atlasInfo)
		layoutRowBackgroundPiece(row, pieces, pieces.right, "right", topH, rightTexCoord, 1, visibleTexTop, splitTexCoord, "top", opts, layout, capWidth, atlas, atlasInfo)
		return true
	end
	if mode == "bottom" then
		layoutRowBackgroundPiece(row, pieces, pieces.left, "left", bottomH, 0, leftTexCoord, splitTexCoord, visibleTexBottom, "bottom", opts, layout, capWidth, atlas, atlasInfo)
		layoutRowBackgroundPiece(row, pieces, pieces.middle, "middle", bottomH, leftTexCoord, rightTexCoord, splitTexCoord, visibleTexBottom, "bottom", opts, layout, capWidth, atlas, atlasInfo)
		layoutRowBackgroundPiece(row, pieces, pieces.right, "right", bottomH, rightTexCoord, 1, splitTexCoord, visibleTexBottom, "bottom", opts, layout, capWidth, atlas, atlasInfo)
		return true
	end
	layoutRowBackgroundPiece(row, pieces, pieces.left, "left", displayH, 0, leftTexCoord, visibleTexTop, visibleTexBottom, "top", opts, layout, capWidth, atlas, atlasInfo)
	layoutRowBackgroundPiece(row, pieces, pieces.middle, "middle", displayH, leftTexCoord, rightTexCoord, visibleTexTop, visibleTexBottom, "top", opts, layout, capWidth, atlas, atlasInfo)
	layoutRowBackgroundPiece(row, pieces, pieces.right, "right", displayH, rightTexCoord, 1, visibleTexTop, visibleTexBottom, "top", opts, layout, capWidth, atlas, atlasInfo)
	-- Full-row consumers can align their content to the same rounded geometry.
	return true, layout
end
