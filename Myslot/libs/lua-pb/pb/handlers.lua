
local _, ADDONSELF = ...
ADDONSELF.luapb.handlers = {}

local _M = ADDONSELF.luapb.handlers

local setmetatable = setmetatable
local rawset = rawset
local error = error
local unpack = unpack
local print = print

local handler_registry = setmetatable({
}, {
__index = function(reg, _type)

	local list = {}
	rawset(reg, _type, list)
	return list
end,
})

function _M.new(_type, ...)
	local params = {...}

	local list = handler_registry[_type]
	return setmetatable({}, {
	__index = function(handlers, format)

		local cb = list[format]
		if not cb then return nil end

		local handler = cb(unpack(params))
		rawset(handlers, format, handler)
		return handler
	end,
	})
end

function _M.register(_type, format, callback)

	local list = handler_registry[_type]
	list[format] = callback
end

