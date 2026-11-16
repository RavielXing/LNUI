local _, MDT = ...
local L = MDT.L

local candidates = {
  ["DungeonTools"] = {
    name = "Dungeon Tools",
    detected = false,
    onDetect = function()
      SLASH_DUNGEONTOOLS1 = "/mplus"
      SLASH_DUNGEONTOOLS2 = "/mdt"
      SLASH_DUNGEONTOOLS3 = "/dungeontools"
      function SlashCmdList.DUNGEONTOOLS(cmd, editbox)
        MDT:Async(function() MDT:ShowInterfaceInternal() end, "showInterface")
      end

      local ldb = LibStub("LibDBIcon-1.0")
      ldb.objects["DungeonTools"]:SetScript("OnClick", function() MDT:Async(function() MDT:ShowInterfaceInternal() end, "showInterface") end)
    end
  },
  ["MDTGuide"] = {
    name = "MDTGuide",
    version = 209,
    detected = false,
    onDetect = function()

    end,
    note = L["MDTGuideNote"]
  },
  ["MethodDungeonTools"] = {
    name = "MethodDungeonTools",
    detected = false,
    onDetect = function()

    end,
  },
  ["ChatCopyPaste"] = {
    name = "ChatCopyPaste",
    version = 122,
    detected = false,
    onDetect = function()

    end,
  },
  ["MDT_Legacy"] = {
    name = "MDT_Legacy",
    version = 112,
    detected = false,
    onDetect = function()

    end,
  },
  ["WowauditInviteTool"] = {
    name = "WowauditInviteTool",
    version = 117,
    detected = false,
    onDetect = function()

    end,
  },
  ["PetJournalEnhanced"] = {
    name = "PetJournalEnhanced",
    detected = false,
    onDetect = function()

    end,
  },
}

local conflictCheckFrame = CreateFrame("Frame")
conflictCheckFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
conflictCheckFrame:SetScript("OnEvent", function(self, event, ...)
  if event == "PLAYER_ENTERING_WORLD" then

    for _, candidate in pairs(candidates) do
      if candidate.detected then
        candidate.onDetect()
      end
    end
    conflictCheckFrame:UnregisterEvent("ADDON_LOADED")
    conflictCheckFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
  end
end)

function MDT:CheckAddonConflicts()
  for i = 1, C_AddOns.GetNumAddOns() do
    local name = C_AddOns.GetAddOnInfo(i)
    local loaded = C_AddOns.IsAddOnLoaded(i)
    local candidate = candidates[name]
    if loaded and candidate then
      if candidate.version then

        local version = C_AddOns.GetAddOnMetadata(i, "Version"):gsub("%.", "")
        local versionNum = tonumber(version)
        candidate.detected = versionNum ~= nil and versionNum <= candidate.version
      else
        candidate.detected = true
      end
    end
  end

  for _, candidate in pairs(candidates) do
    if candidate.detected then
      return true
    end
  end
  return false
end

function MDT:ShowConflictFrame()
  local labelText = L["conflictPrompt"]

  for _, candidate in pairs(candidates) do
    if candidate.detected then
      local updateNote = "\n- |cFFFF0000"..candidate.name.."|r"
      if candidate.note then
        updateNote = updateNote.." "..candidate.note
      end
      labelText = labelText..updateNote
    end
  end

  MDT.UI.Dialogs.Open({
    key = "addonConflict",
    title = L["Addon Conflict"],
    width = 580,
    parent = MDT.UI.Root,
    build = function(content)
      MDT.UI.Text(content, { text = labelText, font = "title" })
    end,
  })
end
