local _, ADDON = ...

local function fixInitialRiderBlend()
    local playerActor = MountJournal.MountDisplay.ModelScene:GetPlayerActor("player-rider")

    if playerActor then
        playerActor:SetAnimationBlendOperation(Enum.ModelBlendOperation.None)
    end
end

local function keepCameraValuesInBound()
    local two_pi = 2 * math.pi
    local keepValueInBound = function(self, newValue, index, interpolatedIndex)

        if newValue < -two_pi then
            self[index] = newValue + two_pi

            if nil ~= self[interpolatedIndex] then
                self[interpolatedIndex] = self[interpolatedIndex] + two_pi
            end
        elseif newValue > two_pi then
            self[index] = newValue - two_pi

            if nil ~= self[interpolatedIndex] then
                self[interpolatedIndex] = self[interpolatedIndex] - two_pi
            end
        end
    end

    hooksecurefunc(MountJournal.MountDisplay.ModelScene.activeCamera, "SetYaw", function(self, yaw)
        keepValueInBound(self, yaw, "yaw", "interpolatedYaw")
    end)

    hooksecurefunc(MountJournal.MountDisplay.ModelScene.activeCamera, "SetPitch", function(self, pitch)
        keepValueInBound(self, pitch, "pitch", "interpolatedPitch")
    end)
end

ADDON.Events:RegisterCallback("loadUI", function()
    fixInitialRiderBlend()
    keepCameraValuesInBound()
end, "blizz plz fix")