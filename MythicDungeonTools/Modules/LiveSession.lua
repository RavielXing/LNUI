local _, MDT = ...
local L = MDT.L
local MDTcommsObject = MDT.commsObject
local twipe, tinsert = table.wipe, table.insert
local timer
local requestTimer

function MDT:LiveSession_Enable()
  if self.liveSessionActive then return end
  self.liveSessionActive = true
  self:LiveSession_RequestSession()
  self:SetUniqueID(self:GetCurrentPreset())
  self:EnsurePresetCreatedBy(self:GetCurrentPreset())
  self.livePresetUID = self:GetCurrentPreset().uid
  self:RefreshSidebar()
  timer = C_Timer.NewTimer(2, function()
    local callback = function()
      self.liveSessionRequested = false
      local distribution = self:IsPlayerInGroup()
      local preset = self:GetCurrentPreset()
      local prefix = "[MDTLive: "
      local dungeon = self:GetDungeonName(preset.value.currentDungeonIdx)
      local presetName = preset.text
      local name, realm = UnitFullName("player")
      local fullName = name.."+"..realm
      C_ChatInfo.SendChatMessage(prefix..fullName.." - "..dungeon..": "..presetName.."]", distribution)
    end

    local cancelCallback = function()
      MDT:LiveSession_Disable()
    end

    MDT:CheckPresetSize(callback, cancelCallback)
  end)
end

function MDT:LiveSession_Disable()
  self.liveSessionActive = false
  self.liveSessionAcceptingPreset = false
  self:RefreshSidebar()
  if timer then timer:Cancel() end
  self.liveSessionRequested = false
  self.main_frame.SendingStatusBar:Hide()

  if self.main_frame.LoadingSpinner then
    self.main_frame.LoadingSpinner:Hide()
    self.main_frame.LoadingSpinner.Anim:Stop()
  end
end

function MDT:ToggleLiveSession()
  if self:IsInRestrictedEnvironment(true) then return end

  if self.liveSessionActive then
    self:LiveSession_Disable()
  else
    self:LiveSession_Enable()
  end
end

local lastNotify

function MDT:LiveSession_NotifyEnabled()
  local now = GetTime()

  if not lastNotify or lastNotify < now - 0.2 then
    lastNotify = now
    local distribution = self:IsPlayerInGroup()
    if (not distribution) or (not self.liveSessionActive) then return end
    local uid = self.livePresetUID
    MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.enabled, uid, distribution, nil, "ALERT")
  end
end

function MDT:LiveSession_RequestSession()
  local distribution = self:IsPlayerInGroup()
  if (not distribution) or (not self.liveSessionActive) then return end
  self.liveSessionRequested = true
  self.liveSessionActiveSessions = self.liveSessionActiveSessions or {}
  twipe(self.liveSessionActiveSessions)
  MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.request, "0", distribution, nil, "ALERT")
end

function MDT:LiveSession_SessionFound(fullName, uid)
  local fullNamePlayer, realm = UnitFullName("player")
  fullNamePlayer = fullNamePlayer.."-"..realm

  if (not self.liveSessionAcceptingPreset) and fullNamePlayer ~= fullName then
    if timer then timer:Cancel() end
    self.liveSessionAcceptingPreset = true
    requestTimer = C_Timer.NewTimer(0.5, function()

      if self.liveSessionActiveSessions[1][1] ~= fullNamePlayer then
        self.main_frame.SendingStatusBar:Show()
        self.main_frame.SendingStatusBar:SetValue(0 / 1)
        self.main_frame.SendingStatusBar.value:SetText(L["Receiving: ..."])

        if not self.main_frame.LoadingSpinner then
          self.main_frame.LoadingSpinner = CreateFrame("Button", "MDTLoadingSpinner", self.main_frame,
            "LoadingSpinnerTemplate")
          self.main_frame.LoadingSpinner:SetPoint("CENTER", self.main_frame, "CENTER")
          self.main_frame.LoadingSpinner:SetSize(60, 60)
        end

        self.main_frame.LoadingSpinner:Show()
        self.main_frame.LoadingSpinner.Anim:Play()
        self:RefreshSidebar()
        self.liveSessionRequested = false
        self:LiveSession_RequestPreset(self.liveSessionActiveSessions[1][1])
        self.livePresetUID = self.liveSessionActiveSessions[1][2]
      else
        self.liveSessionAcceptingPreset = false
        self.liveSessionRequested = false
      end
    end)
  end

  tinsert(self.liveSessionActiveSessions, { fullName, uid })
end

function MDT:LiveSession_RequestPreset(fullName)
  local distribution = self:IsPlayerInGroup()
  if (not distribution) or (not self.liveSessionActive) then return end
  MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.reqPre, fullName, distribution, nil, "ALERT")
end

function MDT:LiveSession_SendPing(x, y, sublevel)

  if self:GetCurrentPreset().uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      local scale = self:GetScale()
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.ping, x * (1 / scale)..":"..y * (1 / scale)..
        ":"..sublevel, distribution, nil, "ALERT")
    end
  end
end

function MDT:LiveSession_SendObject(obj, preset)

  if (preset or self:GetCurrentPreset()).uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      local export = MDT:TableToString(obj)
      local silent = true
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.obj, export, distribution, nil, "BULK", MDT.displaySendingProgress,
        { distribution, nil, silent })
    end
  end
end

function MDT:LiveSession_SendObjectOffsets(objIdx, x, y)

  if self:GetCurrentPreset().uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.objOff, objIdx..":"..x..":"..y, distribution, nil,
        "ALERT")
    end
  end
end

function MDT:LiveSession_SendUpdatedObjects(changedObjects, preset)

  if (preset or self:GetCurrentPreset()).uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      local export = MDT:TableToString(changedObjects)
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.objChg, export, distribution, nil, "ALERT")
    end
  end
end

function MDT:LiveSession_SendCommand(cmd)

  if self:GetCurrentPreset().uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.cmd, cmd, distribution, nil, "ALERT")
    end
  end
end

function MDT:LiveSession_SendNoteCommand(cmd, noteIdx, text, y, preset)

  if (preset or self:GetCurrentPreset()).uid == self.livePresetUID then
    local distribution = self:IsPlayerInGroup()

    if distribution then
      text = text..":"..(y or "0")
      MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.note, cmd..":"..noteIdx..":"..text, distribution,
        nil, "ALERT")
    end
  end
end

function MDT:LiveSession_SendPreset(preset)
  local distribution = self:IsPlayerInGroup()

  if distribution then
    local db = self:GetDB()
    self:SetUniqueID(preset)
    self:EnsurePresetCreatedBy(preset)
    preset.difficulty = db.currentDifficulty
    local export = MDT:TableToString(preset)
    local silent = true
    MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.preset, export, distribution, nil, "BULK", MDT.displaySendingProgress,
      { distribution, preset, silent })
  end
end

function MDT:LiveSession_SendPulls(pulls)
  local distribution = self:IsPlayerInGroup()

  if distribution then
    local msg = MDT:TableToString(pulls)
    MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.pull, msg, distribution, nil, "ALERT")
  end
end

function MDT:LiveSession_SendDifficulty()
  local distribution = self:IsPlayerInGroup()

  if distribution then
    local export = self:GetDB().currentDifficulty
    MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.difficulty, export.."", distribution, nil, "ALERT")
  end
end

function MDT:LiveSession_SendPOIAssignment(sublevel, poiIdx, value)
  local distribution = self:IsPlayerInGroup()

  if distribution then
    local export = MDT:TableToString({ sublevel, poiIdx, value })
    MDTcommsObject:SendCommMessage(self.liveSessionPrefixes.poiAssignment, export, distribution, nil, "ALERT")
  end
end
