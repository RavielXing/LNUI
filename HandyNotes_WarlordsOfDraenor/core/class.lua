
local _, ns = ...

ns.Class = function(name, parent, attrs)
    if type(name) ~= 'string' then error('name param must be a string') end
    if parent and not ns.IsClass(parent) then
        error('parent param must be a class')
    end

    local Class = attrs or {}
    Class.getters = Class.getters or {}
    Class.setters = Class.setters or {}

    local instance_metatable = {
        __tostring = function(self)
            return '<' .. name .. ' instance at ' .. self.__address .. '>'
        end,

        __index = function(self, index)

            local _Class = Class
            repeat

                local value = rawget(_Class, index)
                if value ~= nil then return value end
                local getter = _Class.getters[index]
                if getter then return getter(self) end
                _Class = _Class.__parent
            until _Class == nil
        end,

        __newindex = function(self, index, value)
            local setter = Class.setters[index]
            if setter then
                setter(self, value)
            else
                rawset(self, index, value)
            end
        end
    }

    setmetatable(Class, {
        __call = function(self, ...)
            local instance = {}
            instance.__class = Class
            instance.__address = tostring(instance):gsub('table: ', '', 1)
            setmetatable(instance, instance_metatable)
            instance:Initialize(...)
            return instance
        end,

        __tostring = function() return '<class "' .. name .. '">' end,

        __index = parent
    })

    if parent then

        Class.__parent = parent
        setmetatable(Class.setters, {__index = parent.setters})
    elseif not Class.Initialize then

        Class.Initialize = function(self) end
    end

    return Class
end

ns.IsClass = function(class)
    return type(class) == 'table' and class.getters and class.setters
end

ns.IsInstance = function(instance, class)
    if type(instance) ~= 'table' then return false end
    local function compare(c1, c2)
        if c2 == nil then return false end
        if c1 == c2 then return true end
        return compare(c1, c2.__parent)
    end
    return compare(class, instance.__class)
end

ns.Clone = function(instance, newattrs)
    local clone = {}
    for k, v in pairs(instance) do clone[k] = v end
    if newattrs then for k, v in pairs(newattrs) do clone[k] = v end end
    return instance.__class(clone)
end
