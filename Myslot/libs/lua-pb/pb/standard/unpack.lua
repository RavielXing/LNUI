local _, ADDONSELF = ...
local require = ADDONSELF.luapb.require
ADDONSELF.luapb.unpack = {}
local _M = ADDONSELF.luapb.unpack
local assert = assert
local pairs = pairs
local print = print
local error = error
local tostring = tostring
local setmetatable = setmetatable
local sformat = string.format
local char = string.char
local type = type
local pcall = pcall
local rawset = rawset
local floor = math.floor
local mod_path = string.match(...,".*%.") or ''
local unknown = require(mod_path .. "unknown")
local new_unknown = unknown.new
local zigzag = require(mod_path .. "zigzag")
local unzigzag64 = zigzag.unzigzag64
local unzigzag32 = zigzag.unzigzag32
local pack = require(mod_path .. "pack")
local encode_field_tag = pack.encode_field_tag
local wire_types = pack.wire_types
local sunpack = {}
local bit = require"bit"
local band = bit.band
local rshift = bit.rshift
local make_int64 = char
local LNumMaxOff = 128 ^ 6

local function unpack_varint64_raw(num, data, off, max_off, signed)
	b1 = band(num, 0xFF)
	num = floor(num / 256)
	b2 = band(num, 0xFF)
	num = floor(num / 256)
	b3 = band(num, 0xFF)
	num = floor(num / 256)
	b4 = band(num, 0xFF)
	num = floor(num / 256)
	b5 = band(num, 0xFF)
	num = floor(num / 256)
	b6 = band(num, 0xFF)
	num = floor(num / 256)
	local b = data:byte(off)
	local boff = 2
	num = num + (band(b, 0x7F) * boff)

	while b >= 128 do
		boff = boff * 128
		off = off + 1

		if off > max_off then
			error(sformat("Malformed varint64, truncated (off:%d > max_off:%d)", off, max_off))
		end

		b = data:byte(off)
		num = num + (band(b, 0x7F) * boff)
	end

	b7 = band(num, 0xFF)
	num = floor(num / 256)
	b8 = band(num, 0xFF)

	return make_int64(b8,b7,b6,b5,b4,b3,b2,b1, signed), off + 1
end

local function unpack_varint64(data, off, max_off, signed)
	local b = data:byte(off)
	local num = band(b, 0x7F)
	local boff = 128

	while b >= 128 do
		off = off + 1

		if off > max_off then
			error(sformat("Malformed varint64, truncated (off:%d > max_off:%d)", off, max_off))
		end

		b = data:byte(off)

		if boff > LNumMaxOff and b > 0x1F then
			return unpack_varint64_raw(num, data, off, max_off, signed)
		end

		num = num + (band(b, 0x7F) * boff)
		boff = boff * 128
	end

	return num, off + 1
end

local function unpack_varint32(data, off, max_off)
	local b = data:byte(off)
	local num = band(b, 0x7F)
	local boff = 128

	while b >= 128 do
		off = off + 1

		if off > max_off then
			error(sformat("Malformed varint32, truncated (off:%d > max_off:%d)", off, max_off))
		end

		b = data:byte(off)
		num = num + (band(b, 0x7F) * boff)
		boff = boff * 128
	end

	return num, off + 1
end

local basic = {
varint64 = function(data, off, max_off)
	return unpack_varint64(data, off, max_off, true)
end,

varuint64 = function(data, off, max_off)
	return unpack_varint64(data, off, max_off, false)
end,

varint32 = unpack_varint32,
varuint32 = unpack_varint32,
svarint64 = function(data, off, max_off)
	local num
	num, off = unpack_varint64(data, off, max_off)

	return unzigzag64(num), off
end,

svarint32 = function(data, off, max_off)
	local num
	num, off = unpack_varint32(data, off, max_off)

	return unzigzag32(num), off
end,

bool = function(data, off, max_off)
	local num
	num, off = unpack_varint32(data, off, max_off)

	return num ~= 0, off
end,

fixed64 = function(data, off, max_off)

	if (off + 7) > max_off then
		error(sformat("Malformed fixed64, truncated ((off:%d + 7) > max_off:%d)", off, max_off))
	end

	if data:byte(off + 7) == 0 and data:byte(off + 6) <= 0x1F then
		return sunpack('<I8', data, off)
	end

	local b1,b2,b3,b4,b5,b6,b7,b8 = data:byte(off, off + 7)

	return make_int64(b8,b7,b6,b5,b4,b3,b2,b1, false), off + 8
end,

sfixed64 = function(data, off, max_off)

	if (off + 7) > max_off then
		error(sformat("Malformed sfixed64, truncated ((off:%d + 7) > max_off:%d)", off, max_off))
	end

	if data:byte(off + 7) == 0 and data:byte(off + 6) <= 0x1F then
		return sunpack('<i8', data, off)
	end

	local b1,b2,b3,b4,b5,b6,b7,b8 = data:byte(off, off + 7)

	return make_int64(b8,b7,b6,b5,b4,b3,b2,b1, true), off + 8
end,

double = function(data, off, max_off)

	if (off + 7) > max_off then
		error(sformat("Malformed double, truncated ((off:%d + 7) > max_off:%d)", off, max_off))
	end

	return sunpack('<d', data, off)
end,

fixed32 = function(data, off, max_off)

	if (off + 3) > max_off then
		error(sformat("Malformed fixed32, truncated ((off:%d + 3) > max_off:%d)", off, max_off))
	end

	return sunpack('<I4', data, off)
end,

sfixed32 = function(data, off, max_off)

	if (off + 3) > max_off then
		error(sformat("Malformed sfixed32, truncated ((off:%d + 3) > max_off:%d)", off, max_off))
	end

	return sunpack('<i4', data, off)
end,

float = function(data, off, max_off)

	if (off + 3) > max_off then
		error(sformat("Malformed float, truncated ((off:%d + 3) > max_off:%d)", off, max_off))
	end

	return sunpack('<f', data, off)
end,

string = function(data, off, max_off)
	return data:sub(off, max_off), max_off + 1
end,
}

local function decode_field_tag(data, off, max_off)
	local tag_type
	tag_type, off = unpack_varint32(data, off, max_off)
	local tag = rshift(tag_type, 3)
	local wire_type = band(tag_type, 7)

	return tag, wire_type, off
end

local unpack_unknown_field

local function try_unpack_unknown_message(data, off, max_off)
	local tag, wire_type, val
	local msg = new_unknown()

	while (off <= max_off) do
		tag, wire_type, off = decode_field_tag(data, off, max_off)
		val, off = unpack_unknown_field(data, off, max_off, tag, wire_type, msg)
	end

	if (off - 1) ~= max_off then
		error(sformat("Malformed Message, truncated (off:%d ~= max_off:%d): %s",
			off - 1, max_off, tostring(msg)))
	end

	return msg, off
end

local fixed64 = basic.fixed64
local fixed32 = basic.fixed32
local wire_unpack = {
[0] = function(data, off, max_off, tag, unknowns)
	local val
	val, off = unpack_varint32(data, off, max_off)
	unknowns:addField(tag, 0, val)

	return val, off
end,

[1] = function(data, off, max_off, tag, unknowns)
	local val
	val, off = fixed64(data, off, max_off)
	unknowns:addField(tag, 1, val)

	return val, off
end,

[2] = function(data, off, max_off, tag, unknowns)
	local field_end, val
	local len, off = unpack_varint32(data, off, max_off)
	field_end = off + len - 1

	if field_end > max_off then
		error(sformat("Malformed Message, truncated length-delimited field (field_end:%d) > (max_off:%d)",
			field_end, max_off))
	end

	local status

	if len > 1 then
		status, val = pcall(try_unpack_unknown_message, data, off, field_end)
	end

	if not status then
		val = data:sub(off, field_end)
	end

	unknowns:addField(tag, 2, val)

	return val, field_end + 1
end,

[3] = function(data, off, max_off, group_tag, unknowns)
	local tag, wire_type, val
	local group = unknowns:addGroup(group_tag)

	while (off <= max_off) do
		tag, wire_type, off = decode_field_tag(data, off, max_off)

		if wire_type == 4 then
			if tag ~= group_tag then
				error("Malformed Group, invalid 'End group' tag")
			end

			return group, off
		end

		val, off = unpack_unknown_field(data, off, max_off, tag, wire_type, group)
	end

	error("Malformed Group, missing 'End group' tag")
end,

[4] = nil,
[5] = function(data, off, max_off, tag, unknowns)
	local val
	val, off = fixed32(data, off, max_off)
	unknowns:addField(tag, 5, val)

	return val, off
end,
}

function unpack_unknown_field(data, off, max_off, tag, wire_type, unknowns)
	local funpack = wire_unpack[wire_type]

	if funpack then
		return funpack(data, off, max_off, tag, unknowns)
	end

	error(sformat("Invalid wire_type=%d, for unknown field=%d, off=%d, max_off=%d",
		wire_type, tag, off, max_off))
end

local function unpack_field(data, off, max_off, field, mdata, wire_type)
	local name = field.name
	local val
	local field_end = max_off
	local funpack = field.unpack

	if wire_type == 2 then
		local len
		len, off  = unpack_varint32(data, off, max_off)
		field_end = off + len - 1

		if field_end > max_off then
			error(sformat("Malformed Field, truncated field_end:%d > max_off:%d): %s",
				field_end, max_off, field.name))
		end
	end

	if field.is_repeated then
		local arr = mdata[name]

		if not arr then
			arr = field.new()
			mdata[name] = arr
		end

		if wire_type == 2 and field.wire_type ~= 2 then
			local i=#arr

			while (off <= field_end) do
				i = i + 1
				arr[i], off = funpack(data, off, field_end)
			end

			return arr, off
		end

		arr[#arr + 1], off = funpack(data, off, field_end)

		return arr, off
	end

	if field.wire_type ~= wire_type then
		error(sformat("Malformed Message, wire_type of field doesn't match (%d ~= %d)!",
			field.wire_type, wire_type))
	end

	val, off = funpack(data, off, field_end)
	mdata[name] = val

	return val, off
end

local function unpack_fields(data, off, max_off, msg, tags, is_group)
	local tag, wire_type, field, val
	local mdata = msg['.data']
	local unknowns

	while (off <= max_off) do
		tag, wire_type, off = decode_field_tag(data, off, max_off)

		if wire_type == 4 then
			if not is_group then
				error("Malformed Message, found extra 'End group' tag: " .. tostring(msg))
			end

			return msg, off
		end

		field = tags[tag]

		if field then
			val, off = unpack_field(data, off, max_off, field, mdata, wire_type)
		else
			if not unknowns then
				unknowns = mdata.unknown_fields

				if not unknowns then
					unknowns = new_unknown()
					mdata.unknown_fields = unknowns
				end
			end

			val, off = unpack_unknown_field(data, off, max_off, tag, wire_type, unknowns)
		end
	end

	if is_group then
		error("Malformed Group, truncated, missing 'End group' tag: " .. tostring(msg))
	end

	if (off - 1) ~= max_off then
		error(sformat("Malformed Message, truncated ((off:%d) - 1) ~= max_off:%d): %s",
			off, max_off, tostring(msg)))
	end

	return msg, off
end

local function group(data, off, max_off, msg, tags, end_tag)
	msg, off = unpack_fields(data, off, max_off, msg, tags, true)

	if data:sub(off - #end_tag, off - 1) ~= end_tag then
		error("Malformed Group, invalid 'End group' tag: " .. tostring(msg))
	end

	return msg, off
end

local function message(data, off, max_off, msg, tags)
	return unpack_fields(data, off, max_off, msg, tags, false)
end

local map_types = {
int32  = "varint32",
uint32 = "varuint32",
enum   = "varint32",
int64  = "varint64",
uint64 = "varuint64",
sint32 = "svarint32",
sint64 = "svarint64",
bytes  = "string",
}

for k,v in pairs(map_types) do
	basic[k] = basic[v]
end

local register_fields

local function get_type_unpack(mt)
	local unpack = mt.unpack

	if not unpack then
		if mt.is_enum then
			local unpack_enum = basic.enum
			local values = mt.values
			unpack = function(data, off, max_off, enum)
				local enum
				enum, off = unpack_enum(data, off, max_off)

				return values[enum], off
			end
		elseif mt.is_message then
			local tags = mt.tags
			local new = mt.new
			unpack = function(data, off, max_off, msg)

				if not msg then
					msg = new()
				end

				return message(data, off, max_off, msg, tags)
			end

			register_fields(mt, unpack)
		elseif mt.is_group then
			local tags = mt.tags
			local new = mt.new
			local end_tag = encode_field_tag(mt.tag, wire_types.group_end)
			unpack = function(data, off, max_off, msg)

				if not msg then
					msg = new()
				end

				return group(data, off, max_off, msg, tags, end_tag)
			end

			register_fields(mt, unpack)
		end

		mt.unpack = unpack
	end

	return unpack
end

function register_fields(mt, unpack)
	if mt.unpack then return end
	mt.unpack = unpack
	local fields = mt.fields

	for i=1,#fields do
		local field = fields[i]
		local tag = field.tag
		local ftype = field.ftype
		local wire_type = wire_types[ftype]
		local user_type_mt = field.user_type_mt

		if user_type_mt then
			field.unpack = get_type_unpack(user_type_mt)

			if field.is_group then
				wire_type = wire_types.group_start
			elseif user_type_mt.is_enum then
				wire_type = wire_types.enum
			else
				wire_type = wire_types.message
			end
		else
			field.unpack = basic[ftype]
		end

		local tag_type = encode_field_tag(tag, wire_type)
		field.tag_type = tag_type
		field.wire_type = wire_type
	end
end

function _M.register_msg(mt)
	local tags = mt.tags
	get_type_unpack(mt)

	return function(msg, data, off, len)
		return message(data, off, off + (len or #data) - 1, msg, tags)
	end
end

function set_make_int64(func)
	make_int64 = func
end
