local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
local updates = {}
local preClicks = {}
local tooltips = {}

local function isAnyPetInjured()

    for petID in rematch.roster:AllOwnedPets() do
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.isDead or petInfo.isInjured then
            return true
        end
    end

    return false
end

local function itemUpdate(self)
    local count = C_Item.GetItemCount(self:GetAttribute("item"))
    self.Count:SetText(count)

    if count==0 then
        self.Icon:SetVertexColor(0.5,0.5,0.5)
    else
        self.Icon:SetVertexColor(1,1,1)
    end
end

local function repeatTooltip(self)

    if type(tooltips[self.button])=="function" then
        tooltips[self.button](self)
    end
end

local function stopTooltip()
    rematch.timer:Stop(repeatTooltip)
end

local function preTooltip(self)
    stopTooltip()

    if settings.HideToolbarTooltips then
        rematch.tooltip:Hide()

        return false
    else
        rematch.tooltip:SetOwner(self)

        return true
    end
end

local function postTooltip(self,repeatDelay)

    if rematch.tooltip:GetNumLines()>0 then
        local corner,opposite = rematch.utils:GetCorner(rematch.frame,UIParent)
        rematch.tooltip:SetPoint(corner,self,opposite)
        rematch.tooltip:Show()

        if repeatDelay then
            rematch.timer:Start(repeatDelay,repeatTooltip,self)
        end
    end
end

function updates:SafariHatButton()
    local buffName = rematch.utils:GetItemBuff(C.SAFARI_HAT_ITEM_ID)

    if buffName then
        self.Cancel:Show()
        self:SetAttribute("type","cancelaura")
        self:SetAttribute("unit","player")
        self:SetAttribute("spell",buffName)
    else
        self.Cancel:Hide()
        self:SetAttribute("type","item")
        self:SetAttribute("item","item:"..C.SAFARI_HAT_ITEM_ID)
    end

    local hasHat = PlayerHasToy(C.SAFARI_HAT_ITEM_ID)

    if not hasHat then
        self.Icon:SetVertexColor(0.5,0.5,0.5)
    else
        self.Icon:SetVertexColor(1,1,1)
    end

    if settings.SafariHatShine and hasHat and not buffName and rematch.loadouts:NotAllMaxLevel() then
        self.Shine:Show()
    else
        self.Shine:Hide()
    end
end

updates.BandageButton = itemUpdate
updates.LesserPetTreatButton = itemUpdate
updates.PetTreatButton = itemUpdate

function updates:SummonPetButton()
    local petID = C_PetJournal.GetSummonedPetGUID()

    if self.petID~=petID then
        self.petID = petID
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.isValid then
            self.Icon:SetTexture(petInfo.icon)
            self.Cancel:Show()
        else
            self.Icon:SetTexture(C.SUMMON_RANDOM_ICON)
            self.Cancel:Hide()
        end
    end
end

function updates:RandomTeamButton()
end

function updates:FindBattleButton()
    self.Cancel:SetShown(C_PetBattles.GetPVPMatchmakingInfo() and true)
end

function updates:LevelingStoneButton()
    local itemID = rematch.toolbar:PickBestStone(C.LEVELING_STONES,C.DEFAULT_LEVELING_STONE_ITEM_ID)
    self.Icon:SetTexture((select(5,C_Item.GetItemInfoInstant(itemID))))
    self:SetAttribute("item","item:"..itemID)
    itemUpdate(self)
end

function updates:RarityStoneButton()
    local itemID = rematch.toolbar:PickBestStone(C.RARITY_STONES,C.DEFAULT_RARITY_STONE_ITEM_ID)
    self.Icon:SetTexture((select(5,C_Item.GetItemInfoInstant(itemID))))
    self:SetAttribute("item","item:"..itemID)
    itemUpdate(self)
end

function preClicks:PetSatchelButton(button)
    settings.PetSatchelIndex = settings.PetSatchelIndex%#rematch.toolbar.petSatchelButtons + 1
    rematch.toolbar:Configure()
    rematch.toolbar:Update()
    PlaySound(C.SOUND_SATCHEL)
end

function preClicks:SummonPetButton(button)
    local petID = C_PetJournal.GetSummonedPetGUID()

    if petID then
        C_PetJournal.SummonPetByGUID(petID)
    else
        C_PetJournal.SummonRandomPet(settings.ToolbarDismiss or button~="RightButton")
    end
end

function preClicks:HealButton(button)

    if isAnyPetInjured() then
        self:SetAttribute("type","spell")
    else
        self:SetAttribute("type",nil)
        self.tooltipNotice = L["All pets are at full health."]
        tooltips.HealButton(self)
    end
end

function preClicks:BandageButton(button)

    if isAnyPetInjured() then
        self:SetAttribute("type","item")
    else
        self:SetAttribute("type",nil)
        self.tooltipNotice = L["All pets are at full health."]
        tooltips.BandageButton(self)
    end
end

function preClicks:FindBattleButton(button)
    local queueState = C_PetBattles.GetPVPMatchmakingInfo()

    if queueState=="proposal" then
        C_PetBattles.DeclineQueuedPVPMatch()
    elseif queueState then
        C_PetBattles.StopPVPMatchmaking()
    else
        C_PetBattles.StartPVPMatchmaking()
    end
end

function preClicks:RandomTeamButton(button)
    rematch.randomPets:BuildCounterTeam(rematch.targetInfo.recentTarget)
    rematch.loadTeam:LoadTeamID("counter")
    PlaySound(C.SOUND_TEAM_LOAD)
end

function preClicks:SaveAsButton(button)
    rematch.bottombar.SaveAsButton:OnClick()
end

function preClicks:ExportTeamButton(button)
    rematch.saveDialog:SidelineLoadouts(newTeam)
    rematch.dialog:ShowDialog("ExportSingleTeam",{teamID="sideline"})
end

function preClicks:ImportTeamButton(button)
    rematch.dialog:ShowDialog("ImportTeams")
end

function tooltips:SummonPetButton()

    if preTooltip(self) then
        local tooltipTitle,tooltipBody
        local petInfo = rematch.petInfo:Fetch(C_PetJournal.GetSummonedPetGUID())

        if petInfo.isValid then
            rematch.tooltip:AddLine(petInfo.name,petInfo.color.r,petInfo.color.g,petInfo.color.b)

            if petInfo.customName then
                rematch.tooltip:AddLine(petInfo.speciesName,1,1,1)
            end

            rematch.tooltip:AddLine(format(L["Pet Level %d %s"],petInfo.level,petInfo.petTypeName),1,1,1)
            rematch.tooltip:AddLine(format(L["%s Dismiss Pet"],C.LMB_TEXT_ICON))
        else
            rematch.tooltip:AddLine(L["Summon Random Pet"])

            if settings.ToolbarDismiss then
                rematch.tooltip:AddLine(format("%s %s",C.LMB_TEXT_ICON,L["Random favorite pet"]))
            else
                rematch.tooltip:AddLine(format("%s %s\n%s %s",C.LMB_TEXT_ICON,L["Random favorite pet"],C.RMB_TEXT_ICON,L["Random from all pets"]))
            end
        end

        postTooltip(self)
    end
end

function tooltips:SimpleTooltip()

    if preTooltip(self) then
        rematch.tooltip:AddLine(_G[self.tooltipTitle] or L[self.tooltipTitle])
        rematch.tooltip:AddLine(_G[self.tooltipBody] or L[self.tooltipBody])
        postTooltip(self)
    end
end

tooltips.FindBattleButton = tooltips.SimpleTooltip
tooltips.ImportTeamButton = tooltips.SimpleTooltip
tooltips.ExportTeamButton = tooltips.SimpleTooltip
tooltips.PetSatchelButton = tooltips.SimpleTooltip
tooltips.RandomTeamButton = tooltips.SimpleTooltip
tooltips.SaveAsButton = tooltips.SimpleTooltip

function tooltips:HealButton()

    if preTooltip(self) then
        local spellID = self:GetAttribute("spell")
        rematch.tooltip:SetSpellByID(spellID)

        if self.tooltipNotice then
            rematch.tooltip:AddLine(format(L["%s%s"],C.HEX_BLUE,self.tooltipNotice))
        end

        local cooldown = C_Spell.GetSpellCooldown(C.REVIVE_SPELL_ID)
        local repeatDelay = (cooldown and cooldown.startTime and cooldown.startTime>0) and 1 or nil
        postTooltip(self,repeatDelay)
    end
end

function tooltips:SafariHatButton()

    if preTooltip(self) then
        local _,spellID = rematch.utils:GetItemBuff(C.SAFARI_HAT_ITEM_ID)

        if spellID then
            rematch.tooltip:SetUnitBuff("player",rematch.utils:GetBuffIndex(spellID))
        else
            rematch.tooltip:SetToyByItemID(C.SAFARI_HAT_ITEM_ID)
        end

        postTooltip(self)
    end
end

function tooltips:ItemTooltip()

    if preTooltip(self) then
        local repeatDelay
        local itemID = self:GetAttribute("item")
        local _,spellID = rematch.utils:GetItemBuff(itemID)

        if spellID then
            rematch.tooltip:SetUnitBuff("player",rematch.utils:GetBuffIndex(spellID))
            repeatDelay = 1
        else
            rematch.tooltip:SetItemByID(itemID)

            if not C_Item.IsItemDataCachedByID(itemID) or rematch.tooltip:GetNumLines()<=2 then
                repeatDelay = 0.2
            end
        end

        if self.tooltipNotice then
            rematch.tooltip:AddLine(format(L["%s%s"],C.HEX_BLUE,self.tooltipNotice))
        end

        postTooltip(self,repeatDelay)
    end
end

tooltips.BandageButton = tooltips.ItemTooltip
tooltips.PetTreatButton = tooltips.ItemTooltip
tooltips.LesserPetTreatButton = tooltips.ItemTooltip
tooltips.LevelingStoneButton = tooltips.ItemTooltip
tooltips.RarityStoneButton = tooltips.ItemTooltip
RematchToolbarButtonMixin = {}

function RematchToolbarButtonMixin:OnLoad()

    if self.icon then
        self.Icon:SetTexture(self.icon)
    end

    self.Cooldown:SetHideCountdownNumbers(true)
end

function RematchToolbarButtonMixin:OnEnter()
    rematch.textureHighlight:Show(self.Icon)
    local button = self.button

    if button and rematch.toolbar[button] and tooltips[button] then
        tooltips[button](rematch.toolbar[button])
    end
end

function RematchToolbarButtonMixin:OnLeave()
    stopTooltip()
    rematch.textureHighlight:Hide()
    rematch.tooltip:Hide()
    self.tooltipNotice = nil
end

function RematchToolbarButtonMixin:OnMouseDown()
    rematch.textureHighlight:Hide()
end

function RematchToolbarButtonMixin:OnMouseUp()

    if self:IsMouseMotionFocus() then
        rematch.textureHighlight:Show(self.Icon)
    end
end

function RematchToolbarButtonMixin:PreClick(mouseButton,down)
    local button = self.button

    if button and rematch.toolbar[button] and preClicks[button] and GetCVarBool("ActionButtonUseKeyDown")==down then
        preClicks[button](rematch.toolbar[button],mouseButton,down)
    end
end

function RematchToolbarButtonMixin:PostClick(mouseButton,down)

    if mouseButton=="RightButton" and settings.ToolbarDismiss and rematch.frame:IsVisible() then
        rematch.frame:Toggle()
    end
end

function RematchToolbarButtonMixin:OnDragStart()

    if self:GetAttribute("item") then
        C_Item.PickupItem(self:GetAttribute("item"))
    elseif self:GetAttribute("spell") then
        C_Spell.PickupSpell(self:GetAttribute("spell"))
    end
end

function RematchToolbarButtonMixin:Update(fromEvent)
    local button = self.button

    if (not fromEvent or self.needsUpdate or self.alwaysUpdate) and button and rematch.toolbar[button] and updates[button] then
        updates[button](rematch.toolbar[button])
        self.needsUpdate = nil
    end
end
