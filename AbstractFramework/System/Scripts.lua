local AF = select(2, ...)

function AF.CompileWithGlobalEnv(script, env)
    if type(script) ~= "string" or script == "" then
        return nil, "empty script"
    end

    local newEnv = setmetatable(type(env) == "table" and env or {}, {__index = _G})

    local chunk, err = loadstring(script)
    if not chunk then return nil, err end

    setfenv(chunk, newEnv)

    return chunk
end

function AF.CompileWithEnv(script, env)
    if type(script) ~= "string" or script == "" then
        return nil, "empty script"
    end

    local chunk, err = loadstring(script)
    if not chunk then return nil, err end

    if env then
        setfenv(chunk, env)
    end

    return chunk
end