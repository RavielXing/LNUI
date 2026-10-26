local _, GF = ...
GF = GF.GF or GF

local BrowseScrollList = GF.BrowseScrollList or {}
GF.BrowseScrollList = BrowseScrollList

local ACTION_ELEMENT_KIND = "quick_create"
local CENSORED_DEBUG_ELEMENT_KIND = "censored_debug"
local CURRENT_GROUP_ELEMENT_KIND = "current_group"
local TEAM_LIST_DEBUG_ELEMENT_KIND = "team_list_debug"
local FREE_RESULT_ELEMENT_LIMIT = 128

local function trimFreeResultElements(cache, freeElements)
	local count = #freeElements
	if count <= FREE_RESULT_ELEMENT_LIMIT then return end
	-- Trim only after the new projection has reused every object it needs.
	-- Replacing the idle array also releases its historical array capacity.
	local retained = {}
	for index = count - FREE_RESULT_ELEMENT_LIMIT + 1, count do
		retained[#retained + 1] = freeElements[index]
	end
	cache.freeElements = retained
end

local function resultProjectionKey(resultID)
	return "result:" .. tostring(resultID)
end

function BrowseScrollList.GetResultProjectionKey(resultID)
	return resultID ~= nil and resultProjectionKey(resultID) or nil
end

local function browseRowHeight()
	if GF.GetBrowseRowH then
		return GF.GetBrowseRowH()
	end
	return GF.BROWSE_ROW_H or 34
end

local function makeResultElement(resultID, index)
	return {
		resultID = resultID,
		dataIndex = index,
		projectionKey = resultProjectionKey(resultID),
	}
end

local function clearReusableTable(values)
	values = type(values) == "table" and values or {}
	for key in pairs(values) do
		values[key] = nil
	end
	return values
end

local function isActionElement(elementData)
	return type(elementData) == "table"
		and elementData.kind == ACTION_ELEMENT_KIND
end

local function isCensoredDebugElement(elementData)
	return type(elementData) == "table"
		and elementData.kind == CENSORED_DEBUG_ELEMENT_KIND
end

local function isTeamListDebugElement(elementData)
	return type(elementData) == "table"
		and elementData.kind == TEAM_LIST_DEBUG_ELEMENT_KIND
end

local function isDebugEntryElement(elementData)
	return isCensoredDebugElement(elementData)
		or isTeamListDebugElement(elementData)
end

local function isCurrentGroupElement(elementData)
	return type(elementData) == "table"
		and elementData.kind == CURRENT_GROUP_ELEMENT_KIND
end

function BrowseScrollList.BuildCensoredDebugElements(entry, categoryID)
	return {
		{
			kind = CENSORED_DEBUG_ELEMENT_KIND,
			projectionKey = "censored-debug",
			entry = entry,
			categoryID = categoryID,
		},
	}
end

function BrowseScrollList.BuildTeamListDebugElements(entries)
	local elements = {}
	for index, entry in ipairs(entries or {}) do
		local context = entry and entry._gfTeamListTestContext
		if context and context.currentGroup == true then
			elements[#elements + 1] = {
				kind = CURRENT_GROUP_ELEMENT_KIND,
				projectionKey = "team-list-debug:" .. tostring(entry.debugCase or index),
				entry = entry,
				displayName = entry.info and entry.info.name,
				displayComment = entry.info and entry.info.comment,
				displayCommentProvided = true,
				displayVoiceChatProvided = true,
				displayVoiceShown = false,
				displayVoiceShownProvided = true,
				categoryID = entry.categoryID,
				debugPreview = true,
			}
		else
			elements[#elements + 1] = {
				kind = TEAM_LIST_DEBUG_ELEMENT_KIND,
				projectionKey = "team-list-debug:" .. tostring(entry and entry.debugCase or index),
				entry = entry,
				categoryID = entry and entry.categoryID,
				debugPreview = true,
			}
		end
	end
	return elements
end

local function actionRowMinimumHeight()
	return tonumber(GF.BROWSE_RESULT_ACTION_ROW_MIN_HEIGHT) or 36
end

function BrowseScrollList.CalculateResultActionExtent(visibleExtent, resultCount)
	local minimumHeight = actionRowMinimumHeight()
	local availableHeight = tonumber(visibleExtent) or 0
	local count = math.max(0, math.floor(tonumber(resultCount) or 0))
	if availableHeight <= 0 then
		return minimumHeight, false
	end
	local extent = math.max(
		minimumHeight,
		availableHeight - 2 * (GF.LFG_LIST_EDGE_PADDING or 2) - (count * browseRowHeight())
	)
	return extent, extent > minimumHeight
end

function BrowseScrollList.GetResultActionButtonOffsetY(rowExtent, isExpanded)
	if isExpanded == nil then
		isExpanded = (tonumber(rowExtent) or 0) > actionRowMinimumHeight()
	end
	if isExpanded == true then
		return tonumber(GF.BROWSE_RESULT_ACTION_SHORT_OFFSET_Y) or 10
	end
	return 0
end

-- Only the existing application owner decides whether an application is live.
-- Prefer its small native ID set instead of sampling every ordinary result.
function BrowseScrollList.BuildFixedApplicationSet(resultIDs)
	local fixed = {}
	local db = GF.GetDB and GF.GetDB()
	if db and db.lockApplicationList == false then return fixed end
	local apply = GF.Apply
	local service = GF.ApplicationService
	local candidates = service and service.ReadApplicationIDs
		and service:ReadApplicationIDs() or resultIDs
	local repository = GF.ResultRepository or GF.Result or {}
	if not (apply and apply.GetApplicationState) then return fixed end
	for _, resultID in ipairs(candidates or {}) do
		local entry = repository.entryCache and repository.entryCache[resultID]
		local info = entry and entry.info
			or (repository.sortInfoCache and repository.sortInfoCache[resultID])
		local state = apply:GetApplicationState(resultID, info)
		local countdownEnded = state and state.appStatus == "applied"
			and not state.pendingStatus and state.remainingSeconds ~= nil
			and state.remainingSeconds <= 0
		if state and state.isActiveApp == true
			and state.isExpiredApplication ~= true and not countdownEnded
			and state.isDepartedApplication ~= true
			and not (info and info.isDelisted == true)
		then
			fixed[resultID] = true
		end
	end
	return fixed
end

function BrowseScrollList.BuildElements(resultIDs, action, cache, currentGroupElement, fixedApplications)
	cache = type(cache) == "table" and cache or {}
	local elements = clearReusableTable(cache.elements)
	local byResultID = type(cache.byResultID) == "table"
		and cache.byResultID or {}
	local freeElements = type(cache.freeElements) == "table"
		and cache.freeElements or {}
	local currentResultIDs = clearReusableTable(cache.currentResultIDs)
	local uniqueResultIDs = clearReusableTable(cache.uniqueResultIDs)
	local diagnostics = GF.SearchMemoryDiagnostics
	local diagnosticActive = diagnostics and diagnostics.current ~= nil
	local wrappersCreated, wrappersReused, wrappersPruned = 0, 0, 0
	local generation = (tonumber(cache.generation) or 0) + 1
	cache.elements = elements
	cache.byResultID = byResultID
	cache.freeElements = freeElements
	cache.currentResultIDs = currentResultIDs
	cache.uniqueResultIDs = uniqueResultIDs
	cache.generation = generation
	local hiddenResultIDs = isCurrentGroupElement(currentGroupElement)
		and currentGroupElement.hiddenResultIDs or nil
	for index = 1, type(resultIDs) == "table" and #resultIDs or 0 do
		local resultID = resultIDs[index]
		if resultID ~= nil
			and not (hiddenResultIDs and hiddenResultIDs[resultID])
			and currentResultIDs[resultID] == nil
		then
			currentResultIDs[resultID] = index
			uniqueResultIDs[#uniqueResultIDs + 1] = resultID
		end
	end
	for resultID, element in pairs(byResultID) do
		if not currentResultIDs[resultID] then
			byResultID[resultID] = nil
			element.resultID = nil
			element.dataIndex = nil
			element.projectionKey = nil
			element._gfBrowseProjection = nil
			element.fixedApplication = nil
			freeElements[#freeElements + 1] = element
			if diagnosticActive then
				wrappersPruned = wrappersPruned + 1
			end
		end
	end
	if type(resultIDs) ~= "table" then
		trimFreeResultElements(cache, freeElements)
		if cache.actionElement then
			cache.actionElement.kind = nil
			cache.actionElement.action = nil
			cache.actionElement.resultCount = nil
		end
		if diagnosticActive and diagnostics.RecordWrappers then
			diagnostics:RecordWrappers(0, 0, wrappersPruned)
		end
		return elements, cache
	end
	local elementOffset = 0
	if isCurrentGroupElement(currentGroupElement) then
		local currentElement = cache.currentGroupElement or {}
		currentElement.kind = CURRENT_GROUP_ELEMENT_KIND
		currentElement.projectionKey = currentGroupElement.projectionKey
		currentElement.revision = currentGroupElement.revision
		currentElement.resultID = currentGroupElement.resultID
		currentElement.entry = currentGroupElement.entry
		currentElement.displayName = currentGroupElement.displayName
		currentElement.displayComment = currentGroupElement.displayComment
		currentElement.displayVoiceChat = currentGroupElement.displayVoiceChat
		currentElement.displayVoiceShown = currentGroupElement.displayVoiceShown
		currentElement.displayCommentProvided =
			currentGroupElement.displayCommentProvided
		currentElement.displayVoiceChatProvided =
			currentGroupElement.displayVoiceChatProvided
		currentElement.displayVoiceShownProvided =
			currentGroupElement.displayVoiceShownProvided
		currentElement.categoryID = currentGroupElement.categoryID
		currentElement.hiddenResultIDs = currentGroupElement.hiddenResultIDs
		currentElement._gfBrowseProjection = generation
		cache.currentGroupElement = currentElement
		elements[1] = currentElement
		elementOffset = 1
	elseif cache.currentGroupElement then
		cache.currentGroupElement.kind = nil
		cache.currentGroupElement.entry = nil
		cache.currentGroupElement.displayName = nil
		cache.currentGroupElement.displayComment = nil
		cache.currentGroupElement.displayVoiceChat = nil
		cache.currentGroupElement.displayVoiceShown = nil
		cache.currentGroupElement.displayCommentProvided = nil
		cache.currentGroupElement.displayVoiceChatProvided = nil
		cache.currentGroupElement.displayVoiceShownProvided = nil
		cache.currentGroupElement.hiddenResultIDs = nil
	end
	for index = 1, #uniqueResultIDs do
		local resultID = uniqueResultIDs[index]
		local element = byResultID[resultID]
		if not element then
			local freeIndex = #freeElements
			element = freeElements[freeIndex]
			if element then
				freeElements[freeIndex] = nil
			else
				element = makeResultElement(resultID, index)
			end
			byResultID[resultID] = element
			if diagnosticActive then
				if freeIndex > 0 then
					wrappersReused = wrappersReused + 1
				else
					wrappersCreated = wrappersCreated + 1
				end
			end
		else
			if diagnosticActive then
				wrappersReused = wrappersReused + 1
			end
		end
		element.resultID = resultID
		element.dataIndex = currentResultIDs[resultID]
		element.projectionKey = resultProjectionKey(resultID)
		element._gfBrowseProjection = generation
		element.fixedApplication = fixedApplications and fixedApplications[resultID] == true or nil
		elements[index + elementOffset] = element
	end
	if diagnosticActive and diagnostics.RecordWrappers then
		diagnostics:RecordWrappers(
			wrappersCreated, wrappersReused, wrappersPruned)
	end
	if type(action) == "table" then
		local actionElement = cache.actionElement or {}
		actionElement.kind = ACTION_ELEMENT_KIND
		actionElement.projectionKey = "action:" .. tostring(action.kind or "quick_create")
		actionElement.action = action
		actionElement.resultCount = #uniqueResultIDs
		cache.actionElement = actionElement
		elements[#elements + 1] = actionElement
	elseif cache.actionElement then
		cache.actionElement.kind = nil
		cache.actionElement.projectionKey = nil
		cache.actionElement.action = nil
		cache.actionElement.resultCount = nil
	end
	trimFreeResultElements(cache, freeElements)
	return elements, cache
end

local function ensureBrowseRow(row)
	local rowModule = GF.ListRow
	if rowModule and rowModule.EnsureRow then
		rowModule:EnsureRow(row)
	end
end

local RESULT_ROW_INTRO_SEPARATOR = "\031"

local function resultRowIntroContext(panel)
	local presenter = GF.BrowsePresenter
	if presenter and presenter.GetResultIntroContext then
		return presenter:GetResultIntroContext(panel)
	end
	return tostring(panel and panel._searchToken or "")
		.. RESULT_ROW_INTRO_SEPARATOR
		.. tostring(panel and panel.activeSearchKey or "")
end

function BrowseScrollList.ConsumeResultRowIntro(panel, resultID)
	if not panel or resultID == nil then
		return false, nil
	end
	local context = resultRowIntroContext(panel)
	if panel._gfResultRowIntroContext ~= context
		or type(panel._gfAnimatedResultIDs) ~= "table"
	then
		panel._gfResultRowIntroContext = context
		panel._gfAnimatedResultIDs = {}
	end
	local seen = panel._gfAnimatedResultIDs
	local identity = context
		.. RESULT_ROW_INTRO_SEPARATOR
		.. tostring(resultID)
	if seen[resultID] then
		return false, identity
	end
	seen[resultID] = true
	return true, identity
end

function BrowseScrollList.ResetResultRowIntro(row)
	if not row then
		return false
	end
	local hadIdentity = row._gfResultRowIntroIdentity ~= nil
	if hadIdentity and GF.GFUI and GF.GFUI.StopPopupOpenAnimation then
		GF.GFUI.StopPopupOpenAnimation(row)
	end
	row._gfResultRowIntroIdentity = nil
	return hadIdentity
end

function BrowseScrollList.PlayResultRowIntro(row, elementData, panel)
	local resultID = row and row.resultID
	if row and (row._gfExpiredRetiring == true
		or (panel and panel.IsExpiredResultRetiring
			and panel:IsExpiredResultRetiring(resultID)))
	then
		BrowseScrollList.ResetResultRowIntro(row)
		return false
	end
	if resultID == nil
		or (elementData and elementData.resultID ~= nil
			and elementData.resultID ~= resultID)
	then
		BrowseScrollList.ResetResultRowIntro(row)
		return false
	end
	local shouldPlay, identity =
		BrowseScrollList.ConsumeResultRowIntro(panel, resultID)
	if row._gfResultRowIntroIdentity ~= identity then
		BrowseScrollList.ResetResultRowIntro(row)
		row._gfResultRowIntroIdentity = identity
	end
	if not shouldPlay
		or not (GF.GFUI and GF.GFUI.PlayPopupOpenAnimation)
	then
		return false
	end
	return GF.GFUI.PlayPopupOpenAnimation(row, { preset = "resultRow" })
end

function BrowseScrollList.BindResultRow(row, elementData, panel, opts)
	opts = opts or {}
	if row then
		row._gfCensoredDebugPreview = nil
		row._gfDebugResultPreview = nil
	end
	local rowModule = GF.ListRow
	if rowModule and rowModule.BindElement then
		local bound = rowModule:BindElement(
			row, elementData, panel, { deferRoles = true })
		if bound == true then
			local presenter = GF.BrowsePresenter
			if presenter and presenter.ClearFailedResultBinding then
				presenter:ClearFailedResultBinding(
					panel,
					elementData and elementData.resultID,
					elementData
				)
			elseif panel and panel.ClearFailedResultBinding then
				panel:ClearFailedResultBinding(
					elementData and elementData.resultID, elementData)
			end
			if row and row.Show then
				row:Show()
			end
			BrowseScrollList.PlayResultRowIntro(row, elementData, panel)
			return true
		end
	end
	BrowseScrollList.ResetResultRowIntro(row)
	if rowModule and rowModule.DetachRow then
		rowModule:DetachRow(row)
	end
	if row and row.Hide then
		row:Hide()
	end
	-- The initialized frame has already consumed its fixed ScrollBox extent.
	-- Hiding stale recycled content is necessary, but leaving the element in
	-- the provider forever would expose that extent as a blank row.  Defer one
	-- authoritative retry outside the initialization callback; a persistent
	-- failure is then retired by the presenter with its identity anchor kept.
	if opts.suppressRecovery ~= true then
		local presenter = GF.BrowsePresenter
		if presenter and presenter.QueueFailedResultBinding then
			presenter:QueueFailedResultBinding(panel, row, elementData)
		elseif panel and panel.QueueFailedResultBinding then
			panel:QueueFailedResultBinding(row, elementData)
		end
	end
	return false
end

function BrowseScrollList.BindCurrentGroupRow(row, elementData, panel, opts)
	opts = opts or {}
	BrowseScrollList.ResetResultRowIntro(row)
	if row then
		row._gfCensoredDebugPreview = nil
		row._gfDebugResultPreview = nil
	end
	local rowModule = GF.ListRow
	if rowModule and rowModule.BindCurrentGroupProjection then
		local bound = rowModule:BindCurrentGroupProjection(
			row, elementData, panel, { deferRoles = true })
		if bound == true then
			if elementData and elementData.debugPreview == true then
				row._gfDebugResultPreview = true
			end
			if row and row.Show then
				row:Show()
			end
			return true
		end
	end
	if rowModule and rowModule.DetachRow then
		rowModule:DetachRow(row)
	end
	if row and row.Hide then
		row:Hide()
	end
	return false
end

local function bindDebugEntryRow(row, elementData, panel)
	BrowseScrollList.ResetResultRowIntro(row)
	local rowModule = GF.ListRow
	local entry = elementData and elementData.entry
	if not (row and rowModule and rowModule.SetData and entry and entry.info) then
		return false
	end
	local measuredWidth = panel and panel.scrollList
		and panel.scrollList:GetLayoutWidth() or 0
	local layoutW = measuredWidth > 0 and measuredWidth
		or panel and panel._lastLayoutW or 400
	if panel then
		panel._lastLayoutW = layoutW
	end
	-- Debug fixtures reuse the same physical ScrollBox rows as the live list.
	-- A row that previously represented the current-group projection must become
	-- an ordinary result before SetData paints or resolves any type/tooltip state.
	row._gfCurrentGroupProjection = nil
	row._gfCurrentGroupElement = nil
	row._gfProjectionKey = elementData.projectionKey
	row._gfCensoredDebugPreview = nil
	row._gfDebugResultPreview = nil
	row:SetWidth(layoutW)
	local bound = rowModule:SetData(
		row,
		0,
		elementData.categoryID,
		entry,
		{
			deferRoles = false,
			layoutW = layoutW,
		})
	if bound ~= true then
		if rowModule.DetachRow then
			rowModule:DetachRow(row)
		end
		row:Hide()
		return false
	end
	row.resultIndex = nil
	row.resultID = nil
	row._gfCensoredDebugPreview = isCensoredDebugElement(elementData)
		and true or nil
	row._gfDebugResultPreview = true
	row:Show()
	return true
end

function BrowseScrollList.BindCensoredDebugRow(row, elementData, panel)
	return bindDebugEntryRow(row, elementData, panel)
end

function BrowseScrollList.BindTeamListDebugRow(row, elementData, panel)
	return bindDebugEntryRow(row, elementData, panel)
end

local function layoutActionButton(row)
	local button = row and row.actionButton
	if not button then
		return
	end
	local rowExtent = row.GetHeight and row:GetHeight() or 0
	local elementData = row._gfBrowseActionElement
	local isExpanded = row._gfBrowseActionExpanded
	if type(elementData) == "table" then
		isExpanded = elementData.actionRowExpanded == true
	end
	button:ClearAllPoints()
	button:SetPoint(
		"CENTER",
		row,
		"CENTER",
		0,
		BrowseScrollList.GetResultActionButtonOffsetY(
			rowExtent,
			isExpanded
		)
	)
end

local function ensureActionRow(row)
	if row.actionButton then
		layoutActionButton(row)
		return
	end
	row._gfBrowseActionRow = true
	local button = GF.GFUI.CreatePanelButton(
		row,
		"",
		GF.BROWSE_EMPTY_ACTION_MIN_WIDTH or 120
	)
	button:SetScript("OnClick", function()
		local panel = row._gfBrowsePanel
		local presenter = GF.BrowsePresenter
		if presenter and presenter.ExecuteResultAction then
			presenter:ExecuteResultAction(panel, row._gfBrowseAction)
		elseif panel and panel.ExecuteResultAction then
			panel:ExecuteResultAction(row._gfBrowseAction)
		end
	end)
	row.actionButton = button
	row:HookScript("OnSizeChanged", layoutActionButton)
	layoutActionButton(row)
end

local function bindActionRow(row, elementData, panel)
	ensureActionRow(row)
	row._gfBrowsePanel = panel
	row._gfBrowseAction = elementData.action
	row._gfBrowseActionElement = elementData
	row._gfBrowseActionExpanded = elementData.actionRowExpanded == true
	layoutActionButton(row)
	local presenter = GF.BrowsePresenter
	if presenter and presenter.ConfigureActionButton then
		presenter:ConfigureActionButton(
			panel, row.actionButton, elementData.action)
	elseif panel and panel.ConfigureQuickCreateButton then
		panel:ConfigureQuickCreateButton(row.actionButton, elementData.action)
	end
end

local function installRowBinding(scrollList, panel)
	if not scrollList or not ScrollUtil or not ScrollUtil.AddInitializedFrameCallback then
		return
	end
	local scrollBox = scrollList:GetScrollBox()
	if not scrollBox then
		return
	end
	ScrollUtil.AddInitializedFrameCallback(scrollBox, function(_, row, elementData)
		if isActionElement(elementData) then
			bindActionRow(row, elementData, panel)
		elseif isCensoredDebugElement(elementData) then
			BrowseScrollList.BindCensoredDebugRow(row, elementData, panel)
		elseif isTeamListDebugElement(elementData) then
			BrowseScrollList.BindTeamListDebugRow(row, elementData, panel)
		elseif isCurrentGroupElement(elementData) then
			BrowseScrollList.BindCurrentGroupRow(row, elementData, panel)
		else
			BrowseScrollList.BindResultRow(row, elementData, panel)
		end
	end, panel, false)
end

local function createFixedApplicationList(panel, parent, scrollingList)
	local list = { fixedRows = {}, freeFixedRows = {}, fixedElements = {}, scrollingElements = {}, exitingRows = {} }
	local box, bar = scrollingList:GetScrollBox(), scrollingList:GetScrollBar()
	local style = GF.PLAYER_MANAGEMENT_STYLE or {}
	local motion = { inset = 0, allocatedRows = 0, capacity = 0 }

	local function restoreRowInput(row)
		for _, state in ipairs(row._gfFixedExitMouseStates or {}) do
			if state.click ~= nil then
				state.frame:SetMouseClickEnabled(state.click)
				state.frame:SetMouseMotionEnabled(state.motion)
			else
				state.frame:EnableMouse(state.enabled)
			end
		end
		row._gfFixedExitMouseStates = nil
	end
	local function disableRowInput(row)
		local states = {}
		local function visit(frame)
			if frame.SetMouseClickEnabled and frame.SetMouseMotionEnabled
				and frame.IsMouseClickEnabled and frame.IsMouseMotionEnabled
			then
				states[#states + 1] = { frame = frame, click = frame:IsMouseClickEnabled(), motion = frame:IsMouseMotionEnabled() }
				frame:SetMouseClickEnabled(false)
				frame:SetMouseMotionEnabled(false)
			elseif frame.EnableMouse and frame.IsMouseEnabled then
				states[#states + 1] = { frame = frame, enabled = frame:IsMouseEnabled() }
				frame:EnableMouse(false)
			end
			if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(frame) then GameTooltip:Hide() end
			if frame.GetChildren then
				for _, child in ipairs({ frame:GetChildren() }) do visit(child) end
			end
		end
		visit(row)
		row._gfFixedExitMouseStates = states
	end
	local function recycleRow(row)
		restoreRowInput(row)
		if GF.ListRow and GF.ListRow.DetachRow then GF.ListRow:DetachRow(row) end
		row:Hide()
		row:SetAlpha(1)
		row._gfFixedTop, row._gfFixedTargetTop = nil, nil
		list.freeFixedRows[#list.freeFixedRows + 1] = row
	end
	local function releaseExit(key)
		local exit = list.exitingRows[key]
		if not exit then return end
		list.exitingRows[key] = nil
		recycleRow(exit.row)
	end
	local function placeRow(row, top)
		row._gfFixedTop = top
		row:SetPoint("TOPLEFT", list.fixedHost, "TOPLEFT", 0, -top)
		row:SetPoint("TOPRIGHT", list.fixedHost, "TOPRIGHT", 0, -top)
	end
	local function applyInset(inset)
		-- Native ScrollBox stores a percentage: keep the actual offset when its
		-- range changes, while still accepting intervening wheel/drag input.
		local offset = motion.inset ~= inset and box.GetDerivedScrollOffset
			and box.ScrollToOffset and box:GetDerivedScrollOffset() or nil
		motion.inset = inset
		box._gfFixedApplicationLayoutApplying = true
		box:SetPoint("TOPLEFT", parent, "TOPLEFT", GF.CONTENT_SCROLL_INSET_L or 0, -inset)
		if offset ~= nil then
			box:ScrollToOffset(offset, ScrollBoxConstants and ScrollBoxConstants.NoScrollInterpolation or true)
		end
		box._gfFixedApplicationLayoutApplying = nil
		if bar and scrollingList.contentScrollParent then
			bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -(style.scrollBarRightInset or 2), -inset)
		end
		if list.fixedHost then
			list.fixedHost:SetHeight(math.max(1, inset))
			list.fixedHost:SetShown(#list.fixedElements > 0 or next(list.exitingRows) ~= nil)
		end
	end
	local function finishMotion()
		motion.transition = nil
		box._gfFixedApplicationInsetMotion = nil
		if motion.driver then motion.driver:SetScript("OnUpdate", nil) end
		for key in pairs(list.exitingRows) do releaseExit(key) end
		for _, element in ipairs(list.fixedElements) do
			local row = list.fixedRows[element.projectionKey]
			placeRow(row, row._gfFixedTargetTop)
			row:SetAlpha(1)
		end
		applyInset(motion.target or motion.inset)
	end
	local function updateMotion(_, elapsed)
		local delta = math.max(0, elapsed)
		local transition = motion.transition
		if transition then
			transition.elapsed = transition.elapsed + delta
			local progress = math.min(1, transition.elapsed / transition.duration)
			local eased = progress * progress * (3 - 2 * progress)
			applyInset(transition.from + (motion.target - transition.from) * eased)
			for _, element in ipairs(list.fixedElements) do
				local row = list.fixedRows[element.projectionKey]
				placeRow(row, row._gfFixedFromTop + (row._gfFixedTargetTop - row._gfFixedFromTop) * eased)
				row:SetAlpha(row._gfFixedFromAlpha + (1 - row._gfFixedFromAlpha) * eased)
			end
			if progress == 1 then motion.transition = nil end
		end
		for key, exit in pairs(list.exitingRows) do
			exit.elapsed = exit.elapsed + delta
			local progress = math.min(1, exit.elapsed / exit.duration)
			exit.row:SetAlpha(exit.fromAlpha * (1 - progress))
			if progress == 1 then releaseExit(key) end
		end
		if not motion.transition and not next(list.exitingRows) then finishMotion() end
	end
	local function canAnimate()
		return not motion.snap and motion.target ~= nil
			and (tonumber(style.scrollBarDuration) or 0.2) > 0
			and box.IsVisible and box:IsVisible()
	end
	if box.HookScript then
		box:HookScript("OnHide", finishMotion)
		box:HookScript("OnShow", finishMotion)
	end

	-- Exit frames have no business identity and never participate in row visits.
	function list:HasFixedApplication(resultID)
		return self.fixedRows[resultProjectionKey(resultID)] ~= nil
	end
	function list:GetTargetVisibleExtent()
		local extent = box.GetVisibleExtent and box:GetVisibleExtent() or 0
		return math.max(0, extent + motion.inset - (motion.target or motion.inset))
	end

	function list:LayoutFixedApplications()
		local count = #self.fixedElements
		local padding = GF.LFG_LIST_EDGE_PADDING or 2
		local height = count > 0 and count * browseRowHeight() + padding or 0
		local changed = motion.target ~= height
		local animate = canAnimate()
		motion.target = height
		self.fixedTopInset = height
		if self.fixedHost then self.fixedHost:SetWidth(scrollingList:GetLayoutWidth()) end
		for index, element in ipairs(self.fixedElements) do
			local row = self.fixedRows[element.projectionKey]
			local top = padding + (index - 1) * browseRowHeight()
			if row._gfFixedTargetTop ~= top then changed = true end
			row._gfFixedTargetTop = top
			row:SetHeight(browseRowHeight())
		end
		if not animate then finishMotion(); return end
		if changed then
			motion.transition = { from = motion.inset, elapsed = 0,
				duration = tonumber(style.scrollBarDuration) or 0.2 }
			for _, element in ipairs(self.fixedElements) do
				local row = self.fixedRows[element.projectionKey]
				row._gfFixedFromTop = row._gfFixedTop or row._gfFixedTargetTop
				row._gfFixedFromAlpha = row:GetAlpha()
				placeRow(row, row._gfFixedFromTop)
			end
		end
		applyInset(motion.inset)
		if motion.transition or next(self.exitingRows) then
			box._gfFixedApplicationInsetMotion = true
			if not motion.driver then motion.driver = CreateFrame("Frame", nil, box) end
			motion.driver:SetScript("OnUpdate", updateMotion)
		end
	end

	function list:SetElements(elements, options)
		local valid, reason, index = GF.BrowseVirtualListAdapter.ValidateElements(elements)
		if not valid then return nil, reason, index end
		local context = resultRowIntroContext(panel)
		motion.snap = #elements == 0 or (motion.context ~= nil and motion.context ~= context)
		if motion.snap then finishMotion() end
		motion.context = context
		local anchor = options and options.retainIdentity == true
			and scrollingList:CaptureIdentityAnchor() or nil
		clearReusableTable(self.fixedElements)
		clearReusableTable(self.scrollingElements)
		local retained = {}
		local scrollingCount = 0
		for _, element in ipairs(elements) do
			if element.fixedApplication == true then
				self.fixedElements[#self.fixedElements + 1] = element
				retained[element.projectionKey] = true
			else
				self.scrollingElements[#self.scrollingElements + 1] = element
				if not isActionElement(element) then scrollingCount = scrollingCount + 1 end
			end
		end
		motion.capacity = math.max(motion.capacity, #self.fixedElements)
		for key, row in pairs(self.fixedRows) do
			if not retained[key] then
				self.fixedRows[key] = nil
				row._gfFixedApplicationElement = nil
				local paintedAlpha = row:GetAlpha()
				BrowseScrollList.ResetResultRowIntro(row)
				row:SetAlpha(paintedAlpha)
				if canAnimate() and row:IsShown() then
					disableRowInput(row)
					if GF.ListRow and GF.ListRow.DetachRow then GF.ListRow:DetachRow(row, { retainVisuals = true }) end
					self.exitingRows[key] = { row = row, fromAlpha = row:GetAlpha(), elapsed = 0,
						duration = tonumber(style.scrollBarDuration) or 0.2 }
				else
					recycleRow(row)
				end
			end
		end
		if #self.fixedElements > 0 and not self.fixedHost then
			local host = CreateFrame("Frame", nil, parent)
			host:SetPoint("TOPLEFT", parent, "TOPLEFT", GF.CONTENT_SCROLL_INSET_L or 0, 0)
			host:SetClipsChildren(true)
			host:EnableMouseWheel(true)
			host:SetScript("OnMouseWheel", function(_, delta)
				local wheel = box:GetScript("OnMouseWheel")
				if wheel then wheel(box, delta) end
			end)
			self.fixedHost = host
		end
		for _, element in ipairs(self.fixedElements) do
			local row = self.fixedRows[element.projectionKey]
			if not row then
				local exit = self.exitingRows[element.projectionKey]
				if exit then
					row = exit.row
					self.exitingRows[element.projectionKey] = nil
					restoreRowInput(row)
					row._gfFixedTargetTop = nil
				else
					-- Bound simultaneous exits during bursts of different IDs.
					if #self.freeFixedRows == 0 and motion.allocatedRows >= 2 * motion.capacity then
						local oldestKey, oldestElapsed
						for key, pending in pairs(self.exitingRows) do
							if not oldestElapsed or pending.elapsed > oldestElapsed then
								oldestKey, oldestElapsed = key, pending.elapsed
							end
						end
						if oldestKey then releaseExit(oldestKey) end
					end
					row = table.remove(self.freeFixedRows)
					if not row then
						row = CreateFrame("Button", nil, self.fixedHost)
						motion.allocatedRows = motion.allocatedRows + 1
						ensureBrowseRow(row)
						row:Hide()
						row.GetElementData = function(frame) return frame._gfFixedApplicationElement end
					end
					row:SetAlpha(canAnimate() and 0 or 1)
				end
				self.fixedRows[element.projectionKey] = row
			end
			row._gfFixedApplicationElement = element
		end
		-- Publish once. The action extent uses the final viewport while native
		-- geometry interpolates; animation frames never rebuild this provider.
		self:LayoutFixedApplications()
		for _, element in ipairs(self.scrollingElements) do
			if isActionElement(element) then element.resultCount = scrollingCount end
		end
		local provider = scrollingList:SetElements(self.scrollingElements, options)
		if anchor then scrollingList:RestoreIdentityAnchor(anchor) end
		for _, element in ipairs(self.fixedElements) do
			BrowseScrollList.BindResultRow(self.fixedRows[element.projectionKey], element, panel)
		end
		motion.snap = nil
		return provider
	end

	function list:ForEachFrame(visitor)
		for _, element in ipairs(self.fixedElements) do
			local row = self.fixedRows[element.projectionKey]
			if row and row:IsShown() then visitor(row, element) end
		end
		scrollingList:ForEachFrame(visitor)
	end

	function list:FindFrameByPredicate(predicate)
		for _, element in ipairs(self.fixedElements) do
			local row = self.fixedRows[element.projectionKey]
			if row and row:IsShown() and predicate(row, element) then return row end
		end
		return scrollingList:FindFrameByPredicate(predicate)
	end

	function list:FindFrameByKey(key)
		return self:FindFrameByPredicate(function(_, element)
			return element and element.projectionKey == key
		end)
	end

	return setmetatable(list, {
		__index = function(owner, key)
			local value = scrollingList[key]
			if type(value) == "function" then
				local delegate = function(_, ...) return value(scrollingList, ...) end
				rawset(owner, key, delegate)
				return delegate
			end
			return value
		end,
		__newindex = function(_, key, value) scrollingList[key] = value end,
	})
end

function BrowseScrollList.Create(panel, parent, opts)
	opts = opts or {}
	local scrollList
	local listAdapter = assert(
		GF.BrowseVirtualListAdapter,
		"BrowseVirtualListAdapter must load before BrowseScrollList"
	)
	scrollList = listAdapter.Create(parent, {
		rowHeight = browseRowHeight(),
		padding = { GF.LFG_LIST_EDGE_PADDING or 2, GF.LFG_LIST_EDGE_PADDING or 2, 0, 0, 0 },
		edgeFadeLength = GF.LFG_LIST_EDGE_FADE,
		smoothWheel = true,
		extentCalculator = function(_, elementData)
			if isDebugEntryElement(elementData) then
				return browseRowHeight()
			end
			if isActionElement(elementData) then
				local scrollBox = scrollList and scrollList:GetScrollBox()
				local visibleExtent = scrollBox and scrollBox.GetVisibleExtent
					and scrollBox:GetVisibleExtent() or 0
				if scrollList and scrollList.GetTargetVisibleExtent then
					visibleExtent = scrollList:GetTargetVisibleExtent()
				end
				local extent, isExpanded =
					BrowseScrollList.CalculateResultActionExtent(
					visibleExtent,
					elementData.resultCount
				)
				elementData.actionRowExpanded = isExpanded == true
				return extent
			end
			return browseRowHeight()
		end,
		barParent = opts.barParent or parent,
		keepNativeScrollBar = true,
		elementFactory = function(factory, elementData)
			if isActionElement(elementData) then
				factory("Frame", ensureActionRow)
			else
				factory("Button", ensureBrowseRow)
			end
		end,
	})
	installRowBinding(scrollList, panel)
	return createFixedApplicationList(panel, parent, scrollList)
end

local function getLayoutWidth(panel)
	local scrollList = panel and panel.scrollList
	if not scrollList then
		return nil
	end
	local width = scrollList:GetLayoutWidth()
	if width <= 0 then
		return panel._lastLayoutW or 400
	end
	return width
end

function BrowseScrollList.RelayoutVisible(panel)
	if not panel or not panel.scrollList then
		return
	end
	local layoutW = getLayoutWidth(panel)
	if panel.scrollList.LayoutFixedApplications then panel.scrollList:LayoutFixedApplications() end
	panel._lastLayoutW = layoutW
	local rowModule = GF.ListRow
	panel.scrollList:ForEachFrame(function(row)
		if not row._gfBrowseActionRow and rowModule and rowModule.LayoutOnly then
			rowModule:LayoutOnly(row, layoutW)
		end
	end)
end
