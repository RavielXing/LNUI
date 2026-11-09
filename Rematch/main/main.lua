local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.main = {}

local inWorld 

rematch.events:Register(rematch.main,"PLAYER_LOGIN",function(self)

    rematch.convert:ConversionCheck()

    hooksecurefunc(C_PetJournal,"SetAbility",function(slotIndex,spellIndex,petSpellID)
        rematch.timer:Start(0,rematch.main.FireAbilitiesChanged)
    end)

    hooksecurefunc(C_PetJournal,"SetPetLoadOutInfo",function(slotIndex,petID)
        rematch.timer:Start(0,rematch.main.FireLoadoutsChanged)
    end)

    hooksecurefunc(C_PetJournal,"PickupPet",function(petID)
        rematch.events:Fire("REMATCH_PET_PICKED_UP_ON_CURSOR",petID)
        rematch.events:Register(rematch.main,"CURSOR_CHANGED",rematch.main.CURSOR_CHANGED)
    end)

    rematch.events:Register(self,"PLAYER_LEAVING_WORLD",self.PLAYER_LEAVING_WORLD)
    rematch.events:Register(self,"PLAYER_ENTERING_WORLD",self.PLAYER_ENTERING_WORLD)
    rematch.events:Register(self,"PET_BATTLE_CLOSE",self.PET_BATTLE_CLOSE)
    rematch.events:Register(self,"UNIT_SPELLCAST_SUCCEEDED",self.UNIT_SPELLCAST_SUCCEEDED)

	local ldb = LibStub and LibStub:GetLibrary("LibDataBroker-1.1",true)
	if ldb then
	  ldb:NewDataObject("Rematch",{ type="launcher", icon="Interface\\Icons\\PetJournalPortrait", iconCoords={0.075,0.925,0.075,0.925}, tooltiptext=L["Toggle Rematch"], OnClick=rematch.frame.Toggle	})
	end

end)

function rematch.main:CURSOR_CHANGED()
    if not rematch.utils:IsPetOnCursor() then
        rematch.events:Fire("REMATCH_PET_DROPPED_FROM_CURSOR")
        rematch.events:Unregister(rematch.main,"CURSOR_CHANGED")
    end
end

function rematch.main:FireAbilitiesChanged()
    rematch.events:Fire("REMATCH_ABILITIES_CHANGED")
end

function rematch.main:FireLoadoutsChanged()
    rematch.events:Fire("REMATCH_LOADOUTS_CHANGED")
end

function rematch.main:IsPlayerInWorld()
    return inWorld
end

function rematch.main:PLAYER_ENTERING_WORLD()
    inWorld = true
end

function rematch.main:PLAYER_LEAVING_WORLD()
    inWorld = false
end

function rematch.main:ProcessHealthChange()
    rematch.main:StopPostBattleTimer()
    if rematch.settings.LoadHealthiest and rematch.settings.LoadHealthiestAfterBattle then
        rematch.loadTeam:AssertHealthiestPet()
    end
    rematch.queue:Process()
end

function rematch.main:PET_BATTLE_CLOSE()
    rematch.events:Register(self,"PET_JOURNAL_LIST_UPDATE",self.PET_JOURNAL_LIST_UPDATE)
    rematch.timer:Start(C.POST_BATTLE_TIMER,self.StopPostBattleTimer,self)
end

function rematch.main:PET_JOURNAL_LIST_UPDATE()
    rematch.events:Unregister(self,"PET_JOURNAL_LIST_UPDATE")
    rematch.timer:Start(C.QUEUE_PROCESS_WAIT,rematch.main.ProcessHealthChange)
end

function rematch.main:StopPostBattleTimer()
    rematch.events:Unregister(self,"PET_JOURNAL_LIST_UPDATE")
end

function rematch.main:UNIT_SPELLCAST_SUCCEEDED(unit,cast,spellID)
    if unit=="player" and (spellID==C.REVIVE_SPELL_ID or spellID==C.BANDAGE_SPELL_ID) then
        rematch.timer:Start(C.QUEUE_PROCESS_WAIT,rematch.main.ProcessHealthChange)
    end
end
