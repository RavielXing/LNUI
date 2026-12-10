local AddOnFolderName = ...
local private = select(2, ...)
local D = DLAPI

local function EmptyFunc()
end

local function Debug(...)
    local msg = ""

    for i = 1, select("#", ...) do
        local arg = select(i, ...)
        msg = msg .. tostring(arg) .. " "
    end

    D.DebugLog(AddOnFolderName, "%s", msg)
end

local function Trace()
    D.DebugLog(AddOnFolderName, "%s", "======== Trace ==")
    local stack = debugstack(2)

    for i, v in ipairs(strsplittable("\n", stack)) do
        if v ~= "" then
            D.DebugLog(AddOnFolderName, "%d: %s", i, v)
        end
    end

    D.DebugLog(AddOnFolderName, "%s", "-----------------")
end

if D then
    private.Debug = Debug
    private.Trace = Trace
    SetCVar("fstack_preferParentKeys", 0)
    Debug("DebugLog setup complete")
else
    private.Debug = EmptyFunc
    private.Trace = EmptyFunc
end
