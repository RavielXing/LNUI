





local _, addon = ...
local C = addon.Constants
local MCE = LibStub("AceAddon-3.0"):GetAddon(C.Addon.AceName)
local Styler = MCE:NewModule("Styler")

local wipe = wipe
local RunAfter = addon.RunAfter


local Registry, BatchProcessor, StyleEngine, DurationColor, Classifier





function Styler:OnEnable()
    Registry       = MCE:GetModule("TargetRegistry")
    BatchProcessor = MCE:GetModule("BatchProcessor")
    StyleEngine    = MCE:GetModule("StyleEngine")
    DurationColor  = MCE:GetModule("DurationColorController")
    Classifier     = MCE:GetModule("Classifier")

    
    BatchProcessor:SetStyleCallback(function(cdFrame, forcedCategory)
        StyleEngine:ApplyStyle(cdFrame, forcedCategory)
    end)

    
    RunAfter(2, function()
        self:ForceUpdateAll(true)
    end)
end

function Styler:OnDisable()
    DurationColor:Reset()
    BatchProcessor:Reset()
    StyleEngine:WipeState()
    Registry:WipeAll()
end





function Styler:QueueUpdate(frame, forcedCategory)
    if not frame or MCE:IsForbiddenCached(frame) then return end
    local state = addon.frameState[frame]
    if not (state and state.allowBlacklisted == true)
       and Classifier and Classifier:IsBlacklisted(frame) then
        return
    end
    BatchProcessor:QueueUpdate(frame, forcedCategory)
end

function Styler:StyleStackCount(cdFrame, config, category)
    StyleEngine:StyleStackCount(cdFrame, config, category)
end





function Styler:ForceUpdateAll(fullScan)
    
    DurationColor:Reset()
    StyleEngine:WipeState()
    BatchProcessor:Reset()

    if fullScan then
        
        Registry:WipeAll()
        Registry:RebuildAll()
    end

    
    for cd in Registry:IterateAll() do
        if cd and not MCE:IsForbiddenCached(cd) then
            BatchProcessor:QueueUpdate(cd)
        end
    end
end
