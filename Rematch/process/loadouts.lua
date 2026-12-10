local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.loadouts = {}
local keptCompanion

function rematch.loadouts:SlotPet(slot,petID,specialPetID,stableSlots)

    if rematch.loadouts:CantSwapPets() then
        return
    end

    rematch.main:StopPostBattleTimer()
    local petInfo = rematch.petInfo:Fetch(petID)

    if settings.KeepCompanion then
        if not rematch.timer:IsRunning(rematch.loadouts.RestoreKeptCompanion) then
            keptCompanion = C_PetJournal.GetSummonedPetGUID()
        end

        rematch.timer:Start(0.5,rematch.loadouts.RestoreKeptCompanion)
    end

    if petInfo.isSpecialType then
        settings.SpecialSlots[slot] = petID
    else
        if not stableSlots then
            local priorSlot

            for i=1,3 do
                if i~=slot and C_PetJournal.GetPetLoadOutInfo(i)==petID then
                    priorSlot = i
                end
            end

            if priorSlot then
                local temp = settings.SpecialSlots[slot]
                settings.SpecialSlots[slot] = settings.SpecialSlots[priorSlot]
                settings.SpecialSlots[priorSlot] = temp
            else
                settings.SpecialSlots[slot] = nil
            end
        end

        if specialPetID and rematch.loadouts:IsPetIDSpecial(specialPetID) then
            settings.SpecialSlots[slot] = specialPetID
        end

        C_PetJournal.SetPetLoadOutInfo(slot,petID)
    end

    for i=1,3 do
        if settings.SpecialSlots[i]==0 then
            rematch.queue:Process()
        end
    end
end

function rematch.loadouts:SetSlotPetID(slot,petID)
    local petInfo = rematch.petInfo:Fetch(petID)

    if petInfo.isSpecialType then
        settings.SpecialSlots[slot] = petID
    else
        settings.SpecialSlots[slot] = nil
    end
end

function rematch.loadouts:RestoreKeptCompanion()
    local info = C_Spell.GetSpellCooldown(C.GCD_SPELL_ID)

    if info.startTime~=0 or InCombatLockdown() then
        rematch.timer:Start(0.5,rematch.loadouts.RestoreKeptCompanion)
    else
        local petID = C_PetJournal.GetSummonedPetGUID()

        if petID ~= keptCompanion then
            C_PetJournal.SummonPetByGUID(keptCompanion or petID)
            rematch.timer:Start(0.5,rematch.loadouts.RestoreKeptCompanion)
        end
    end
end

function rematch.loadouts:IsSlotSpecial(slot)
    return settings.SpecialSlots[slot] and true or false
end

function rematch.loadouts:IsPetIDSpecial(petID)
    return petID==0 or petID=="ignored" or (type(petID)=="string" and petID:match("^random"))
end

function rematch.loadouts:GetSlotInfo(slot)

    if settings.SpecialSlots[slot] then
        return settings.SpecialSlots[slot]
    else
        return self:GetLoadoutInfo(slot)
    end
end

function rematch.loadouts:GetSpecialSlotType(slot)

    if settings.SpecialSlots[slot] then
        local petID = self:GetSlotInfo(slot)

        return rematch.loadouts:GetSpecialPetIDType(petID)
    end
end

function rematch.loadouts:GetSpecialPetIDType(petID)

    if petID==0 then
        return "leveling"
    elseif type(petID)=="string" and petID:match("^random") then
        return "random"
    elseif petID=="ignored" then
        return "ignored"
    else
        return nil
    end
end

function rematch.loadouts:GetLoadoutInfo(slot)

    if type(slot)=="number" and slot>0 and slot<4 then
        return C_PetJournal.GetPetLoadOutInfo(slot)
    end
end

function rematch.loadouts:GetOtherPetIDs(slot)

    if type(slot)=="number" and slot>0 and slot<4 then
        local other1 = C_PetJournal.GetPetLoadOutInfo(slot%3+1)
        local other2 = C_PetJournal.GetPetLoadOutInfo((slot+1)%3+1)

        return other1,other2
    end
end

function rematch.loadouts:IsSlotLocked(slot)

    if type(slot)=="number" and slot>0 and slot<4 then
        local _,_,_,_,locked = C_PetJournal.GetPetLoadOutInfo(slot)

        return locked
    end
end

function rematch.loadouts:GetSlotLockedDetails(slot)
    local text = slot and _G["BATTLE_PET_UNLOCK_HELP_"..slot]
    local link, spellID, achievementID

    if text then
        text = text:gsub("\n"," ")
        spellID = slot==1 and 119467
        achievementID = (slot==2 and 7433) or (slot==3 and 6566)
        link = (spellID and C_Spell.GetSpellLink(spellID)) or (achievementID and GetAchievementLink(achievementID))
    end

    return text, link, spellID, achievementID
end

function rematch.loadouts:CantSwapPets()
    return (rematch.utils:IsJournalLocked() or C_PetBattles.IsInBattle() or InCombatLockdown() or not rematch.main:IsPlayerInWorld()) and true or false
end

function rematch.loadouts:NotAllMaxLevel()

    for i=1,3 do
        local petInfo = rematch.petInfo:Fetch((rematch.loadouts:GetLoadoutInfo(i)))

        if petInfo.level and petInfo.level>0 and petInfo.level<25 then
            return true
        end
    end

    return false
end
