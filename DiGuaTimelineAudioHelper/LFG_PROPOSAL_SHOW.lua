
local addonName, addonTable = ...

local frame = CreateFrame("Frame")
frame:RegisterEvent("LFG_PROPOSAL_SHOW")

frame:SetScript("OnEvent", function(self, event, ...)
    local MEDIA_PATH = addonTable.GetMediaPath and addonTable.GetMediaPath() or ""

    if not DiGuaTimelineAudioHelper.lfgProposalSound then return end

    PlaySoundFile(MEDIA_PATH .. "ZuDuiJiuXu.ogg", DiGuaTimelineAudioHelper.audioChannel)
end)
