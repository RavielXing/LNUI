local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.odTable = {}
local lookup, startTable, stopTable
local allTables = {}

function rematch.odTable:Create(fillFunc,isPersistent,expireTime)
    local odTable = {}
    allTables[odTable] = {
        isActive = false,
        fillFunc = fillFunc,
        isPersistent = isPersistent,
        expireTime = expireTime or C.ODTABLE_EXPIRE_TIME,
        start = function(self) startTable(odTable) end,
        stop = function(self) stopTable(odTable) end
    }
    setmetatable(odTable,{__index=lookup})

    return odTable
end

function lookup(self,key)
    local thisTable = allTables[self]

    if key=="Start" then
        return thisTable.start
    elseif key=="Stop" then
        return thisTable.stop
    end

    if not thisTable.isActive then
        thisTable.start(self)
    end

    return rawget(self,key)
end

function startTable(self)
    local thisTable = allTables[self]

    if not thisTable.isActive then
        thisTable.isActive = true

        if thisTable.fillFunc then
            thisTable.fillFunc(self)
        end
    end

    if not thisTable.isPersistent then
        rematch.timer:Start(thisTable.expireTime,thisTable.stop)
    end

    return self
end

function stopTable(self)
    local thisTable = allTables[self]
    wipe(self)
    thisTable.isActive = false
    rematch.timer:Stop(thisTable.stop)

    return self
end
