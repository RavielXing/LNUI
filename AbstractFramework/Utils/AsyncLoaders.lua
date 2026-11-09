local AF = select(2, ...)

local DEFAULT_TIMEOUT = 2

local Spell = Spell
local IsSpellCached = C_Spell.IsSpellDataCached
local IsItemCached = C_Item.IsItemDataCachedByID
local NewTimer = C_Timer.NewTimer
local pcall = pcall

local function HandleGeneric(mixinObj, isCached, continueWithCancel, resolve, callback)
    local called = false

    local function TryResolveOnce()
        if called then return end
        called = true
        local ok, result = pcall(resolve, mixinObj)
        callback(ok and result or nil)
    end

    if isCached then
        TryResolveOnce()
        return
    end

    local timer
    local cancel = AF.noop 

    timer = NewTimer(DEFAULT_TIMEOUT, function()
        cancel()
        if not called then
            called = true
            callback(nil)
        end
    end)

    cancel = continueWithCancel(mixinObj, function()
        timer:Cancel()
        TryResolveOnce()
    end)
end

local function ContinueWithCancel_Spell(spell, onLoad)
    if spell:IsSpellEmpty() then
        pcall(onLoad)
        return AF.noop
    else
        return spell:ContinueWithCancelOnSpellLoad(onLoad)
    end
end

local function HandleSpell(id, resolve, callback)
    HandleGeneric(
        Spell:CreateFromSpellID(id),
        IsSpellCached(id),
        ContinueWithCancel_Spell,
        resolve,
        callback
    )
end

local function ContinueWithCancel_Item(item, onLoad)
    if item:IsItemEmpty() then
        pcall(onLoad)
        return AF.noop
    else
        return item:ContinueWithCancelOnItemLoad(onLoad)
    end
end

local function HandleItem(id, resolve, callback)
    HandleGeneric(
        Item:CreateFromItemID(id),
        IsItemCached(id),
        ContinueWithCancel_Item,
        resolve,
        callback
    )
end


function AF.LoadSpellAsync(spellID, callback)
    HandleSpell(spellID, function(spell) return spell end, callback)
end

function AF.LoadItemAsync(itemID, callback)
    HandleItem(itemID, function(item) return item end, callback)
end


function AF.LoadSpellNameAsync(spellID, callback)
    HandleSpell(spellID, function(spell) return spell:GetSpellName() end, callback)
end

function AF.LoadItemNameAsync(itemID, callback)
    HandleItem(itemID, function(item) return item:GetItemName() end, callback)
end



function AF.LoadSpellIconAsync(spellID, callback)
    HandleSpell(spellID, function(spell) return spell:GetSpellTexture() end, callback)
end

function AF.LoadItemIconAsync(itemID, callback)
    HandleItem(itemID, function(item) return item:GetItemIcon() end, callback)
end


function AF.LoadItemQualityAsync(itemID, callback)
    HandleItem(itemID, function(item) return item:GetItemQuality() end, callback)
end