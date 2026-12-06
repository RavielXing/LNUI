





local _, addon = ...
local C = addon.Constants
local MCE = LibStub("AceAddon-3.0"):GetAddon(C.Addon.AceName)
local BatchProcessor = MCE:NewModule("BatchProcessor")

local RunNextFrame = addon.RunNextFrame
local wipe = wipe
local min = math.min






local CHUNK_SIZE = 40

local dirtyFrames = {}
local dirtyCount = 0
local batchScheduled = false


local snapshotFrames = {}
local snapshotForced = {}
local snapshotTotal = 0
local snapshotIndex = 0


local styleCallback = nil

function BatchProcessor:SetStyleCallback(fn)
    styleCallback = fn
end

local function ApplySnapshotChunk()
    local stop = min(snapshotIndex + CHUNK_SIZE - 1, snapshotTotal)
    for i = snapshotIndex, stop do
        local frame = snapshotFrames[i]
        local forcedCategory = snapshotForced[i]
        snapshotFrames[i] = nil
        snapshotForced[i] = nil
        snapshotIndex = i + 1
        if frame and not MCE:IsForbiddenCached(frame) then
            styleCallback(frame, forcedCategory ~= true and forcedCategory or nil)
        end
    end
end

local function ProcessDirtyFrames()
    if snapshotIndex == 0 then
        if dirtyCount == 0 or not styleCallback then
            batchScheduled = false
            return
        end

        
        
        
        snapshotTotal = 0
        for frame, forcedCategory in pairs(dirtyFrames) do
            snapshotTotal = snapshotTotal + 1
            snapshotFrames[snapshotTotal] = frame
            snapshotForced[snapshotTotal] = forcedCategory
        end
        wipe(dirtyFrames)
        dirtyCount = 0
        snapshotIndex = 1
    end

    
    
    xpcall(ApplySnapshotChunk, geterrorhandler())
    if snapshotIndex > snapshotTotal then
        snapshotIndex = 0
        snapshotTotal = 0
        if dirtyCount > 0 then
            RunNextFrame(ProcessDirtyFrames)
        else
            batchScheduled = false
        end
    else
        RunNextFrame(ProcessDirtyFrames)
    end
end

function BatchProcessor:QueueUpdate(frame, forcedCategory)
    if not frame or MCE:IsForbiddenCached(frame) then return end

    local existing = dirtyFrames[frame]
    if existing == nil then
        dirtyCount = dirtyCount + 1
    end

    if forcedCategory then
        dirtyFrames[frame] = forcedCategory
    elseif existing == nil then
        dirtyFrames[frame] = true
    end

    if not batchScheduled then
        batchScheduled = true
        RunNextFrame(ProcessDirtyFrames)
    end
end

function BatchProcessor:Reset()
    wipe(dirtyFrames)
    dirtyCount = 0
    batchScheduled = false
    wipe(snapshotFrames)
    wipe(snapshotForced)
    snapshotTotal = 0
    snapshotIndex = 0
end
