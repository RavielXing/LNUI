local _, GF = ...

GF.MythicPlusServices = GF.MythicPlusServices or {}
local Hub = GF.MythicPlusServices

local KEYSTONE_EVENTS = {
	BAG_UPDATE = true,
	BAG_UPDATE_DELAYED = true,
	ITEM_CHANGED = true,
	CHALLENGE_MODE_KEYSTONE_RECEPTABLE_OPEN = true,
	CHALLENGE_MODE_KEYSTONE_SLOTTED = true,
	CHALLENGE_MODE_START = true,
	CHALLENGE_MODE_RESET = true,
}

local CHAT_KEYSTONE_EVENTS = {
	CHAT_MSG_PARTY = true,
	CHAT_MSG_PARTY_LEADER = true,
	CHAT_MSG_RAID = true,
	CHAT_MSG_RAID_LEADER = true,
	CHAT_MSG_INSTANCE_CHAT = true,
	CHAT_MSG_INSTANCE_CHAT_LEADER = true,
}

local KEYSTONE_INVENTORY_RECHECK_EVENTS = {
	BAG_UPDATE_DELAYED = true,
	ITEM_CHANGED = true,
}

local FULL_REFRESH_EVENTS = {
	PLAYER_ENTERING_WORLD = true,
	CHALLENGE_MODE_COMPLETED = true,
	CHALLENGE_MODE_COMPLETED_REWARDS = true,
	MYTHIC_PLUS_CURRENT_AFFIX_UPDATE = true,
	WEEKLY_REWARDS_UPDATE = true,
}

local WORLD_TRANSITION_EVENTS = {
	PLAYER_LEAVING_WORLD = true,
}

local KEYSTONE_CONTEXT_EVENTS = {
	GROUP_JOINED = true,
	GROUP_LEFT = true,
	INSTANCE_ABANDON_VOTE_FINISHED = true,
	ITEM_DATA_LOAD_RESULT = true,
	GOSSIP_CLOSED = true,
}

local COMPLETION_EVENTS = {
	CHALLENGE_MODE_COMPLETED = true,
	CHALLENGE_MODE_COMPLETED_REWARDS = true,
}

local COMPLETION_RATING_REFRESH_DELAY = 0.75

local PLAYER_RECORD_EVENTS = {
	CHALLENGE_MODE_NEW_RECORD = true,
	MYTHIC_PLUS_NEW_WEEKLY_RECORD = true,
}

local ROSTER_EVENTS = {
	GROUP_ROSTER_UPDATE = true,
	PARTY_LEADER_CHANGED = true,
	PLAYER_ROLES_ASSIGNED = true,
	UNIT_CONNECTION = true,
}

local TELEPORT_EVENTS = {
	SPELL_UPDATE_COOLDOWN = true,
	SPELLS_CHANGED = true,
}

local TELEPORT_CAST_EVENTS = {
	UNIT_SPELLCAST_START = true,
	UNIT_SPELLCAST_SUCCEEDED = true,
	UNIT_SPELLCAST_INTERRUPTED = true,
	UNIT_SPELLCAST_FAILED = true,
	UNIT_SPELLCAST_FAILED_QUIET = true,
}

local function syncCharacter(reason)
	if GF.MythicPlusCharacterStore then
		GF.MythicPlusCharacterStore:RefreshCurrent(reason)
	end
end

function Hub:QueueCompletionRatingRefresh(reason)
	local ratingCache = GF.MythicPlusRatingCache
	if not (ratingCache and ratingCache.RefreshRoster) then
		return false
	end
	if self.completionRatingTimer
		or self.completionRatingCycleConsumed
	then
		return false
	end
	self.completionRatingCycleConsumed = true
	local function run()
		self.completionRatingTimer = nil
		ratingCache:RefreshRoster(reason or "challenge-completed", true)
	end
	if C_Timer and C_Timer.NewTimer then
		self.completionRatingTimer =
			C_Timer.NewTimer(COMPLETION_RATING_REFRESH_DELAY, run)
	else
		run()
	end
	return true
end

function Hub:RequestAll(reason)
	if GF.MythicPlusCarpoolPolicy then GF.MythicPlusCarpoolPolicy:Refresh(reason) end
	syncCharacter(reason)
	if GF.MythicPlusSeason then
		GF.MythicPlusSeason:RequestRefresh(reason)
	end
	if GF.MythicPlusTeleportService then
		GF.MythicPlusTeleportService:RequestRefresh(reason)
	end
	if GF.MythicPlusKeystoneCache then
		GF.MythicPlusKeystoneCache:RequestRefresh(reason)
	end
	if GF.MythicPlusRatingCache then
		GF.MythicPlusRatingCache:RequestRoster(reason)
	end
	if GF.MythicPlusWeeklyCache then
		GF.MythicPlusWeeklyCache:RequestRefresh(reason)
	end
	if GF.MythicPlusRosterCache then
		GF.MythicPlusRosterCache:RequestRefresh(reason)
	end
	if GF.MythicPlusCurrentRoleService then
		GF.MythicPlusCurrentRoleService:RequestRefresh(reason)
	end
	if GF.MythicPlusTalentLoadoutService then
		GF.MythicPlusTalentLoadoutService:RequestRefresh(reason)
	end
	if GF.MythicPlusGroupSnapshotService
		and GF.MythicPlusGroupSnapshotService.RequestSync then
		GF.MythicPlusGroupSnapshotService:RequestSync(reason)
	end
	if GF.MythicPlusKeystoneInteropService
		and GF.MythicPlusKeystoneInteropService.RequestSync
	then
		GF.MythicPlusKeystoneInteropService:RequestSync(reason)
	end
	if GF.MythicPlusRatingCache and GF.MythicPlusRatingCache.PrimeStoredScoreColors then
		GF.MythicPlusRatingCache:PrimeStoredScoreColors()
	end
end

function Hub:RefreshRosterWorkspace(listKind, reason)
	if GF.MythicPlusRosterSort and GF.MythicPlusRosterSort.Reset then
		GF.MythicPlusRosterSort:Reset(listKind)
	end
	self:RequestAll(reason or ((listKind or "group") .. "-page"))
end

function Hub:Init()
	if self.initialized then
		return
	end
	self.initialized = true
	if GF.MythicPlusWeeklyCache and GF.MythicPlusWeeklyCache.Init then
		GF.MythicPlusWeeklyCache:Init()
	end

	if GF.MythicPlusAnnouncementIdentity then
		GF.MythicPlusAnnouncementIdentity:Init()
	end

	if GF.MythicPlusAnnouncementService
		and GF.MythicPlusAnnouncementService.Init
	then
		GF.MythicPlusAnnouncementService:Init()
	end
	if GF.MythicPlusKeystoneRotationReminderService
		and GF.MythicPlusKeystoneRotationReminderService.Init
	then
		GF.MythicPlusKeystoneRotationReminderService:Init()
	end
	if GF.MythicPlusTeleportFollowService
		and GF.MythicPlusTeleportFollowService.Init
	then
		GF.MythicPlusTeleportFollowService:Init()
	end
	if GF.MythicPlusGroupReadyTeleportService
		and GF.MythicPlusGroupReadyTeleportService.Init
	then
		GF.MythicPlusGroupReadyTeleportService:Init()
	end
	if GF.MythicPlusSeason then
		GF.MythicPlusSeason:AddListener(function()
			syncCharacter("season")
			local seasonID = GF.MythicPlusSeason.GetSeasonID
				and GF.MythicPlusSeason:GetSeasonID() or nil
			if GF.MythicPlusRatingCache
				and GF.MythicPlusRatingCache.OnSeasonChanged
			then
				GF.MythicPlusRatingCache:OnSeasonChanged("season", seasonID)
			end
			if GF.MythicPlusGroupSnapshotService
				and GF.MythicPlusGroupSnapshotService.OnSeasonChanged
			then
				GF.MythicPlusGroupSnapshotService:OnSeasonChanged(
					"season",
					seasonID)
			end
			if GF.MythicPlusKeystoneCache then
				GF.MythicPlusKeystoneCache:RequestRefresh("season")
			end
			if GF.MythicPlusTeleportService then
				GF.MythicPlusTeleportService:RequestRefresh("season")
			end
			-- The stable season roster is also the navigation identity source.
			-- Rebuild after an asynchronous Challenge Mode catalog refresh so a
			-- cold-login placeholder tree cannot outlive the data that replaces it.
			if GF.NavData and GF.NavData.ClearBuildCaches then
				GF.NavData.ClearBuildCaches()
			end
			if GF.MainFrame and GF.MainFrame.OnAvailabilityUpdate then
				GF.MainFrame:OnAvailabilityUpdate()
			end
		end)
	end
	if GF.MythicPlusKeystoneCache then
		GF.MythicPlusKeystoneCache:AddListener(function()
			syncCharacter("keystone")
		end)
	end
	if GF.MythicPlusRatingCache then
		local ratingCache = GF.MythicPlusRatingCache
		local currentRevision = ratingCache.GetCurrentRevision
			and ratingCache:GetCurrentRevision()
		GF.MythicPlusRatingCache:AddListener(function()
			local nextRevision = ratingCache.GetCurrentRevision
				and ratingCache:GetCurrentRevision()
			-- Peer ratings belong to the roster. They do not change the local
			-- character's vault/currencies or the snapshot we advertise.
			if nextRevision == nil or nextRevision ~= currentRevision then
				currentRevision = nextRevision
				syncCharacter("rating")
				if GF.MythicPlusGroupSnapshotService
					and GF.MythicPlusGroupSnapshotService.QueueBroadcast
				then
					GF.MythicPlusGroupSnapshotService:QueueBroadcast("rating")
				end
			end
			if GF.MythicPlusRosterCache then
				GF.MythicPlusRosterCache:RequestRefresh("rating")
			end
		end)
	end
	if GF.MythicPlusWeeklyCache then
		GF.MythicPlusWeeklyCache:AddListener(function()
			syncCharacter("weekly")
		end)
	end
	if GF.MythicPlusCharacterStore then
		GF.MythicPlusCharacterStore:AddListener(function(_, reason)
			if reason == "rating" or reason == "weekly" or reason == "currency" then
				return
			end
			if GF.MythicPlusRosterCache then
				GF.MythicPlusRosterCache:RequestRefresh("character")
			end
		end)
	end
	syncCharacter("service-init")
	if GF.MythicPlusCurrentRoleService and GF.MythicPlusCurrentRoleService.Init then
		GF.MythicPlusCurrentRoleService:Init()
	end
	if GF.MythicPlusTalentLoadoutService
		and GF.MythicPlusTalentLoadoutService.Init
	then
		GF.MythicPlusTalentLoadoutService:Init()
	end
	if GF.MythicPlusGroupSnapshotService and GF.MythicPlusGroupSnapshotService.Init then
		GF.MythicPlusGroupSnapshotService:Init()
	end
	if GF.MythicPlusKeystoneInteropService
		and GF.MythicPlusKeystoneInteropService.Init
	then
		GF.MythicPlusKeystoneInteropService:Init()
	end
	if GF.MythicPlusCarpoolView and GF.MythicPlusCarpoolView.Init then
		GF.MythicPlusCarpoolView:Init()
	end

	self.eventFrame = CreateFrame("Frame")
	for event in pairs(KEYSTONE_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(CHAT_KEYSTONE_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(FULL_REFRESH_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(WORLD_TRANSITION_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(KEYSTONE_CONTEXT_EVENTS) do
		if not C_EventUtils or not C_EventUtils.IsEventValid
			or C_EventUtils.IsEventValid(event) then
			pcall(self.eventFrame.RegisterEvent, self.eventFrame, event)
		end
	end
	for event in pairs(ROSTER_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(TELEPORT_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	for event in pairs(TELEPORT_CAST_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	self.eventFrame:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
	self.eventFrame:RegisterEvent("CHALLENGE_MODE_MEMBER_INFO_UPDATED")
	for event in pairs(PLAYER_RECORD_EVENTS) do
		self.eventFrame:RegisterEvent(event)
	end
	self.eventFrame:RegisterEvent("WEEKLY_REWARDS_ITEM_CHANGED")
	self.eventFrame:RegisterEvent("ADDON_LOADED")
	self.eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
	self.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
	self.eventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
	self.eventFrame:RegisterEvent("ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED")
	self.eventFrame:SetScript("OnEvent", function(_, event, ...)
		if (event == "WEEKLY_REWARDS_UPDATE" or event == "WEEKLY_REWARDS_ITEM_CHANGED")
			and GF.MythicPlusWeeklyCache and GF.MythicPlusWeeklyCache.QueueVaultStateRechecks
		then
			GF.MythicPlusWeeklyCache:QueueVaultStateRechecks(event)
		end
		-- Lifecycle and item payloads reach chat before any deferred cache read.
		if (KEYSTONE_EVENTS[event] or KEYSTONE_CONTEXT_EVENTS[event]
			or event == "GROUP_ROSTER_UPDATE")
			and GF.MythicPlusAnnouncementService
			and GF.MythicPlusAnnouncementService.HandleKeystoneEvent then
			GF.MythicPlusAnnouncementService:HandleKeystoneEvent(event, ...)
		end
		if CHAT_KEYSTONE_EVENTS[event] then
			if GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.HandleGroupChatMessage
			then
				GF.MythicPlusKeystoneInteropService:HandleGroupChatMessage(
					event, ...)
			end
		elseif event == "CURRENCY_DISPLAY_UPDATE"
			or event == "ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED" then
			local crests = GF.MythicPlusCharacterCrests
			if crests and (event == "ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED"
				or crests:IsRelevantCurrency(...)) then
				syncCharacter("currency")
			end
		elseif event == "ADDON_LOADED" then
			if GF.MythicPlusKeystoneRotationReminderService
				and GF.MythicPlusKeystoneRotationReminderService.HandleEvent
			then
				GF.MythicPlusKeystoneRotationReminderService:HandleEvent(
					event, ...)
			end
			if GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.TryAttachLibraries
			then
				local attached =
					GF.MythicPlusKeystoneInteropService:TryAttachLibraries()
				if attached then
					GF.MythicPlusKeystoneInteropService.lastRequestAt = nil
					GF.MythicPlusKeystoneInteropService:RequestSync(
						"interop-library-loaded")
				end
			end
		elseif KEYSTONE_CONTEXT_EVENTS[event] then
			if event == "INSTANCE_ABANDON_VOTE_FINISHED" and (...) == true then
				GF.MythicPlusKeystoneCache:RequestRefresh(event)
			elseif event == "GOSSIP_CLOSED" then
				GF.MythicPlusKeystoneCache:RequestRefresh(event, 0.25)
			elseif event == "ITEM_DATA_LOAD_RESULT" then
				local service = GF.MythicPlusAnnouncementService
				if service and (service.genericKeystoneTransaction
					or service.completionKeystoneTransaction
					or service.absorbingKeystoneBaseline) then
					GF.MythicPlusKeystoneCache:RequestRefresh(event)
				end
			end
		elseif WORLD_TRANSITION_EVENTS[event] then
			if GF.MythicPlusAnnouncementService
				and GF.MythicPlusAnnouncementService.HandleKeystoneEvent
			then
				GF.MythicPlusAnnouncementService:HandleKeystoneEvent(
					event, ...)
			end
		elseif KEYSTONE_EVENTS[event] then
			if GF.MythicPlusKeystoneRotationReminderService
				and GF.MythicPlusKeystoneRotationReminderService.HandleEvent
			then
				GF.MythicPlusKeystoneRotationReminderService:HandleEvent(
					event, ...)
			end
			if event == "CHALLENGE_MODE_START"
				or event == "CHALLENGE_MODE_RESET"
			then
				Hub.completionRatingCycleConsumed = nil
				if GF.MythicPlusKeystoneInteropService
					and GF.MythicPlusKeystoneInteropService.OnChallengeLifecycle
				then
					GF.MythicPlusKeystoneInteropService:OnChallengeLifecycle(
						event)
				end
			end
			if event == "CHALLENGE_MODE_START"
				and GF.MythicPlusGroupReadyTeleportService
				and GF.MythicPlusGroupReadyTeleportService.OnChallengeModeStart
			then
				GF.MythicPlusGroupReadyTeleportService:OnChallengeModeStart()
			end
			GF.MythicPlusKeystoneCache:RequestRefresh(event, 0.25)
			if KEYSTONE_INVENTORY_RECHECK_EVENTS[event]
				and GF.MythicPlusKeystoneCache.QueueInventoryRechecks
			then
				GF.MythicPlusKeystoneCache:QueueInventoryRechecks(event)
			end
			if event == "CHALLENGE_MODE_RESET"
				and GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.OnSafeToRequest
			then
				GF.MythicPlusKeystoneInteropService:OnSafeToRequest(event)
			end
		elseif event == "CHALLENGE_MODE_MEMBER_INFO_UPDATED" then
			-- Member data can arrive after the completion observation window.
			-- This response updates the roster without requesting maps again.
			if GF.MythicPlusRatingCache then
				GF.MythicPlusRatingCache:RefreshRoster(event)
			end
		elseif PLAYER_RECORD_EVENTS[event] then
			if GF.MythicPlusRatingCache then
				GF.MythicPlusRatingCache:RefreshUnit("player", event)
			end
			if GF.MythicPlusWeeklyCache then
				GF.MythicPlusWeeklyCache:RequestRefresh(event)
			end
		elseif event == "CHALLENGE_MODE_MAPS_UPDATE" then
			local needsRetry = GF.MythicPlusSeason:Refresh(event)
			if needsRetry
				and GF.MythicPlusSeason.StartReadinessRetries
			then
				GF.MythicPlusSeason:StartReadinessRetries(event)
			end
			-- This is also the response carrying the player's run history.
			-- Read it without RequestAll, which would request map data again.
			-- Rating timing retries may have ended before this response, or the
			-- completion read may still have contained the previous best run.
			if GF.MythicPlusRatingCache and GF.MythicPlusRatingCache.RefreshUnit then
				GF.MythicPlusRatingCache:RefreshUnit("player", event)
			end
			if GF.MythicPlusWeeklyCache then
				GF.MythicPlusWeeklyCache:RequestRefresh(event)
			end
		elseif FULL_REFRESH_EVENTS[event] then
			if GF.MythicPlusAnnouncementService
				and GF.MythicPlusAnnouncementService.HandleKeystoneEvent
			then
				GF.MythicPlusAnnouncementService:HandleKeystoneEvent(
					event, ...)
			end
			if GF.MythicPlusKeystoneRotationReminderService
				and GF.MythicPlusKeystoneRotationReminderService.HandleEvent
			then
				GF.MythicPlusKeystoneRotationReminderService:HandleEvent(
					event, ...)
			end
			if event == "CHALLENGE_MODE_COMPLETED"
				and GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.OnChallengeLifecycle
			then
				GF.MythicPlusKeystoneInteropService:OnChallengeLifecycle(
					event)
			end
			Hub:RequestAll(event)
			if COMPLETION_EVENTS[event]
			then
				Hub:QueueCompletionRatingRefresh(event)
				if GF.MythicPlusWeeklyCache
					and GF.MythicPlusWeeklyCache.QueueCompletionRechecks
				then
					GF.MythicPlusWeeklyCache:QueueCompletionRechecks()
				end
				if GF.MythicPlusKeystoneCache
					and GF.MythicPlusKeystoneCache.QueueCompletionRechecks
				then
					GF.MythicPlusKeystoneCache:QueueCompletionRechecks()
				end
			end
			if event == "PLAYER_ENTERING_WORLD"
				and GF.MythicPlusTeleportFollowService
				and GF.MythicPlusTeleportFollowService.OnRosterChanged
			then
				GF.MythicPlusTeleportFollowService:OnRosterChanged(event)
			end
			if event == "PLAYER_ENTERING_WORLD"
				and GF.MythicPlusGroupReadyTeleportService
				and GF.MythicPlusGroupReadyTeleportService.OnPlayerEnteringWorld
			then
				GF.MythicPlusGroupReadyTeleportService:OnPlayerEnteringWorld()
			end
		elseif ROSTER_EVENTS[event] then
			if GF.MythicPlusCarpoolPolicy then GF.MythicPlusCarpoolPolicy:Refresh(event) end
			if GF.MythicPlusKeystoneRotationReminderService
				and GF.MythicPlusKeystoneRotationReminderService.HandleEvent
			then
				GF.MythicPlusKeystoneRotationReminderService:HandleEvent(
					event, ...)
			end
			if event == "UNIT_CONNECTION"
				and GF.MythicPlusRosterCache.OnUnitConnection
			then
				GF.MythicPlusRosterCache:OnUnitConnection(...)
			else
				GF.MythicPlusRosterCache:RequestRefresh(event)
			end
			if event == "GROUP_ROSTER_UPDATE"
				and GF.MythicPlusRatingCache
				and GF.MythicPlusRatingCache.OnRosterChanged
			then
				GF.MythicPlusRatingCache:OnRosterChanged(event)
			elseif event == "UNIT_CONNECTION"
				and GF.MythicPlusRatingCache
				and GF.MythicPlusRatingCache.OnUnitConnection
			then
				local unitTarget, isConnected = ...
				GF.MythicPlusRatingCache:OnUnitConnection(
					unitTarget,
					isConnected,
					event)
			end
			if GF.MythicPlusGroupSnapshotService
				and GF.MythicPlusGroupSnapshotService.OnRosterChanged then
				GF.MythicPlusGroupSnapshotService:OnRosterChanged(event, ...)
			end
			if GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.OnRosterChanged
			then
				GF.MythicPlusKeystoneInteropService:OnRosterChanged(
					event, ...)
			end
			if GF.MythicPlusTeleportFollowService
				and GF.MythicPlusTeleportFollowService.OnRosterChanged
			then
				GF.MythicPlusTeleportFollowService:OnRosterChanged(event)
			end
		elseif TELEPORT_EVENTS[event] then
			GF.MythicPlusTeleportService:RequestRefresh(event)
		elseif TELEPORT_CAST_EVENTS[event] then
			GF.MythicPlusTeleportService:HandleUnitSpellcast(event, ...)
			if GF.MythicPlusTeleportFollowService
				and GF.MythicPlusTeleportFollowService.HandlePlayerSpellcast
			then
				GF.MythicPlusTeleportFollowService:HandlePlayerSpellcast(
					event, ...)
			end
		elseif event == "PLAYER_REGEN_ENABLED" then
			GF.MythicPlusTeleportService:FlushPending()
			GF.MythicPlusTeleportService:RequestRefresh(event)
			if GF.MythicPlusKeystoneInteropService
				and GF.MythicPlusKeystoneInteropService.OnSafeToRequest
			then
				GF.MythicPlusKeystoneInteropService:OnSafeToRequest(event)
			end
		elseif event == "PLAYER_SPECIALIZATION_CHANGED" and (...) == "player" then
			syncCharacter(event)
			if GF.MythicPlusCurrentRoleService then
				GF.MythicPlusCurrentRoleService:RequestRefresh(event)
			end
		end
	end)

	self:RequestAll("init")
end
