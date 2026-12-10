local AnimatingFrames = {};
local AnimUpdateFrame = CreateFrame("Frame");

local function Animation_UpdateFrame(self, animElapsed, animTable)
    local totalTime = animTable.totalTime

    if ( animElapsed and (animElapsed < totalTime)) then
        local elapsedFraction = self._aby_animReverse and (1-animElapsed/totalTime) or (animElapsed/totalTime);
        animTable.updateFunc(self, animTable.getPosFunc(self, elapsedFraction));
    else
        animTable.updateFunc(self, animTable.getPosFunc(self, self._aby_animReverse and 0 or 1));
        self._aby_animating = false;
        AnimatingFrames[self][animTable.updateFunc] = 0;

        if ( self._aby_animPostFunc ) then
            self._aby_animPostFunc(self);
        end
    end
end

local totalElapsed = 0;

local function Animation_OnUpdate(self, elapsed)
    totalElapsed = totalElapsed + elapsed;
    local isAnyFrameAnimating = false;

    for frame, frameTable in pairs(AnimatingFrames) do
        for frameTable, animTable in pairs(frameTable) do
            if ( animTable ~= 0 ) then
                Animation_UpdateFrame(frame, totalElapsed - frame._aby_animStartTime, animTable);
                isAnyFrameAnimating = true;
            end
        end
    end

    if ( not isAnyFrameAnimating ) then
        wipe(AnimatingFrames);
        AnimUpdateFrame:SetScript("OnUpdate", nil);
    end
end

function SetUpAnimation2(frame, animTable, postFunc, reverse)

    if ( type(animTable.updateFunc) == "string" ) then
        animTable.updateFunc = frame[animTable.updateFunc];
    end

    if ( not AnimatingFrames[frame] ) then
        AnimatingFrames[frame] = {};
    end

    AnimatingFrames[frame][animTable.updateFunc] = animTable;
    frame._aby_animStartTime = totalElapsed;
    frame._aby_animReverse = reverse;
    frame._aby_animPostFunc = postFunc;
    frame._aby_animating = true;
    animTable.updateFunc(frame, animTable.getPosFunc(frame, frame._aby_animReverse and 1 or 0));
    AnimUpdateFrame:SetScript("OnUpdate", Animation_OnUpdate);
end

function CancelAnimations2(frame)
    local anims = AnimatingFrames[frame];

    if ( anims ) then
        for k, v in pairs(anims) do
            anims[k] = 0;
        end
    end
end