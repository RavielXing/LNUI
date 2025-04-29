
local detailsFramework = _G["DetailsFramework"]
if (not detailsFramework or not DetailsFrameworkCanLoad) then
	return
end

function detailsFramework.table.pack(table)
    local tableSize = #table
    local newString = "" .. tableSize .. ","
    for i = 1, tableSize do
        newString = newString .. table[i] .. ","
    end

    newString = newString:gsub(",$", "")
    return newString
end

function detailsFramework.table.packsub(table)
    local newString = ""
    for i = 1, #table do
        newString = newString .. detailsFramework.table.pack(table[i]) .. ","
    end

    newString = newString:gsub(",$", "")
    return newString
end

function detailsFramework.table.packsubmerge(table)
    local totalSize = 0
    local subTablesAmount = #table

    for i = 1, subTablesAmount do
        totalSize = totalSize + #table[i]
    end

    --set the first index to be the total size of the subtables
    local newString = "" .. totalSize .. ","

    for i = 1, subTablesAmount do
        local subTable = table[i]
        for subIndex = 1, #subTable do
            newString = newString .. subTable[subIndex] .. ","
        end
    end

    newString = newString:gsub(",$", "")
    return newString
end

function detailsFramework.table.packhash(table)
    local newString = ""
    for key, value in pairs(table) do
        newString = newString .. key .. "," .. value .. ","
    end

    newString = newString:gsub(",$", "")
    return newString
end

function detailsFramework.table.packhashsubtable(table)
    local newString = ""
    for key, value in pairs(table) do
        newString = newString .. key .. "," .. #value .. ","
        for i = 1, #value do
            newString = newString .. value[i] .. ","
        end
    end

    newString = newString:gsub(",$", "")
    return newString
end

function detailsFramework.table.unpack(data, startIndex)
    local splittedTable

    if (type(data) == "table") then
        splittedTable = data
    else
        splittedTable = {}
        for value in data:gmatch("[^,]+") do
            splittedTable[#splittedTable+1] = value
        end
    end

    local currentIndex = startIndex or 1
    local currentTableSize = tonumber(splittedTable[currentIndex])
    if (not currentTableSize) then
        error("Details! Framework: table.unpack: invalid table size.")
    end

    startIndex = (startIndex and startIndex + 1) or 2
    local endIndex = currentIndex + currentTableSize
    local result = {}

    for i = startIndex, endIndex do
        local value = splittedTable[i]
        local asNumber = tonumber(value)
        if (asNumber) then
            table.insert(result, asNumber)
        else
            table.insert(result, value)
        end
    end

    local nextIndex = endIndex + 1
    if (not splittedTable[nextIndex]) then
        return result, 0
    end

    return result, endIndex + 1 --return the position of the last index plus 1 to account for the table size index
end


function detailsFramework.table.unpacksub(data, startIndex)
    startIndex = startIndex or 1

    local splittedTable = {}
    local bIsRunning = true
    local result = {}

    for value in data:gmatch("[^,]+") do
        splittedTable[#splittedTable+1] = value
    end

    while (bIsRunning) do
        local unpackTable, nextIndex = detailsFramework.table.unpack(splittedTable, startIndex)
        table.insert(result, unpackTable)

        if (nextIndex == 0) then
            bIsRunning = false
            break
        else
            startIndex = nextIndex
        end
    end

    return result
end

function detailsFramework.table.unpackhash(data)
    local splittedTable = {}
    for value in data:gmatch("[^,]+") do
        splittedTable[#splittedTable+1] = value
    end

    local result = {}
    for i = 1, #splittedTable, 2 do
        result[splittedTable[i]] = splittedTable[i+1]
    end

    return result
end

function detailsFramework.table.unpackhashsubtable(data)
    local splittedTable = {}
    for value in data:gmatch("[^,]+") do
        splittedTable[#splittedTable+1] = value
    end

    local result = {}
    local currentIndex = 1
    while (splittedTable[currentIndex]) do
        local key = splittedTable[currentIndex]
        local tableSize = tonumber(splittedTable[currentIndex+1])
        if (not tableSize) then
            error("Details! Framework: table.unpackhashsubtable: invalid table size.")
        end

        local subTable = {}
        for i = 1, tableSize do
            subTable[#subTable+1] = splittedTable[currentIndex+1+i]
        end

        result[key] = subTable
        currentIndex = currentIndex + tableSize + 2
    end

    return result
end