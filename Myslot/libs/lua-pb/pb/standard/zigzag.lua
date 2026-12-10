local _, ADDONSELF = ...
local require = ADDONSELF.luapb.require
ADDONSELF.luapb.zigzag = {}
local _M = ADDONSELF.luapb.zigzag
local assert = assert
local print = print
local type = type
local mod_path = string.match(...,".*%.") or ''
local struct = require"struct"
local sunpack = struct.unpack
local spack = struct.pack
local bit = require"bit"
local band = bit.band
local bxor = bit.bxor
local lshift = bit.lshift
local arshift = bit.arshift
local fmts = {
	'>I1', '>I2', '>I3',
	'>I4', '>I5', '>I6',
}

local function normalize_number(num)
	local t = type(num)

	if t ~= 'string' then
		return num, t
	end

	local len = #num

	if len < 8 then
		if len <= 6 then
			if len == 0 then return 0 end

			return sunpack(fmts[len], num), 'number'
		end

		num = '\0' .. num
	end

	return num, 'string'
end

local function zigzag_raw64(num)
	local h,l = sunpack('>i4i4', num)
	h = h * 2

	if l < 0 then
		h = h + 0x01
	end

	l = l * 2

	if h < 0 then
		h = 0xFFFFFFFF - h
		l = 0xFFFFFFFF - l
	end

	return spack('>i4i4', h, l)
end

local function zigzag64(num)
	local num, t = normalize_number(num)

	if t == 'string' then
		return zigzag_raw64(num)
	end

	num = num * 2

	if num < 0 then
		num = (-num) - 1
	end

	return num
end

local function zigzag32(num)
	return bxor(lshift(num, 1), arshift(num, 31))
end

local function unzigzag_raw64(num)
	local h,l = sunpack('>I4I4', num)

	if l % 2 == 1 then
		if l == 0xFFFFFFFF then
			h = h + 1
			l = 0
		end

		l = 0xFFFFFFFF - l

		if h == 0 then
			h = -1
		else
			h = -h
		end
	end

	l = l / 2

	if h % 2 == 1 then
		l = l + 0x80000000
	end

	if h ~= -1 then
		h = h / 2
	end

	return spack('>i4i4', h, l)
end

local function unzigzag_cdata64(num)
	local high_bit = false

	if num < 0 then
		high_bit = true
		num = 0x8000000000000000 + num
	end

	if num % 2 == 1 then
		num = -(num + 1)
	end

	if high_bit then
		return (num / 2) + 0x4000000000000000
	end

	return num / 2
end

local function unzigzag64(num)
	local num, t = normalize_number(num)

	if t ~= 'number' then
		if t == 'string' then
			return unzigzag_raw64(num)
		else
			return unzigzag_cdata64(num)
		end
	end

	if num % 2 == 1 then
		num = -(num + 1)
	end

	return num / 2
end

local function unzigzag32(num)
	return bxor(arshift(num, 1), -band(num, 1))
end

_M.normalize_number = normalize_number
_M.zigzag64 = zigzag64
_M.zigzag32 = zigzag32
_M.unzigzag64 = unzigzag64
_M.unzigzag32 = unzigzag32
