








PawnCore = {}


local BuildNumber = select(4, GetBuildInfo())
PawnCore.IsMainline = BuildNumber >= 90000 
PawnCore.IsClassic = (WOW_PROJECT_ID == WOW_PROJECT_CLASSIC) 
PawnCore.IsForever = BuildNumber > 16000 and BuildNumber < 20000
PawnCore.IsBurningCrusade = (WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC and LE_EXPANSION_LEVEL_CURRENT == LE_EXPANSION_BURNING_CRUSADE) 
PawnCore.IsWrath = (WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC and LE_EXPANSION_WRATH_OF_THE_LICH_KING and LE_EXPANSION_LEVEL_CURRENT >= LE_EXPANSION_WRATH_OF_THE_LICH_KING) or (WOW_PROJECT_WRATH_CLASSIC and WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC) 
PawnCore.IsCataclysm = (WOW_PROJECT_CATACLYSM_CLASSIC and WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC) 
PawnCore.IsMists = (WOW_PROJECT_MISTS_CLASSIC and WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC) 
PawnCore.IsDraenor = BuildNumber >= 60000 and BuildNumber < 70000
PawnCore.IsDraenorOrLater = BuildNumber >= 60000
PawnCore.IsLegion = BuildNumber >= 70000 and BuildNumber < 80000
PawnCore.IsLegionOrLater = BuildNumber >= 70000
PawnCore.IsBattle = BuildNumber >= 80000 and BuildNumber < 90000
PawnCore.IsBattleOrLater = BuildNumber >= 80000
PawnCore.IsShadowlands = BuildNumber >= 90000 and BuildNumber < 100000
PawnCore.IsShadowlandsOrLater = BuildNumber >= 90000
PawnCore.IsDragonflight = BuildNumber >= 100000 and BuildNumber < 110000
PawnCore.IsDragonflightOrLater = BuildNumber >= 100000
PawnCore.IsWarWithin = BuildNumber >= 110000 and BuildNumber < 120000
PawnCore.IsWarWithinOrLater = BuildNumber >= 110000
PawnCore.IsMidnight = BuildNumber >= 120000 and BuildNumber < 130000
PawnCore.IsMidnightOrLater = BuildNumber >= 120000

PawnCore.SecretRestrictions = PawnCore.IsMidnightOrLater or PawnCore.IsForever
PawnCore.DeathKnightsExist = PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater
PawnCore.MonksExist = PawnCore.IsMists or PawnCore.IsDraenorOrLater
PawnCore.DemonHuntersExist = PawnCore.IsLegionOrLater
PawnCore.EvokersExist = PawnCore.IsDragonflightOrLater
PawnCore.SpecsExist = PawnCore.IsMists or PawnCore.IsDraenorOrLater
PawnCore.RangedSlotExists = PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm
PawnCore.ArtifactsExist = PawnCore.IsLegionOrLater
PawnCore.EquipmentSetsExist = PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater
PawnCore.ReforgingExists = PawnCore.IsCataclysm or PawnCore.IsMists


if PawnCore.IsLegionOrLater then
	
	PawnBestArmorMinimumLevel = 0
else
	
	PawnBestArmorMinimumLevel = 40
end

if PawnCore.IsShadowlandsOrLater then
	
	PawnArmorSpecializationLevel = 27
elseif PawnCore.IsCataclysm or PawnCore.IsMists or PawnCore.IsDraenorOrLater then
	PawnArmorSpecializationLevel = 50
else
	PawnArmorSpecializationLevel = nil
end


PawnCore.Color = {}

PawnCore.Color.Reset = "|r"

PawnCore.Color.Blue = "|cff8ec3e6"
PawnCore.Color.BlueR = 142 / 255
PawnCore.Color.BlueG = 195 / 255
PawnCore.Color.BlueB = 230 / 255

PawnCore.Color.DarkBlue = "|cff6a92ac"
PawnCore.Color.DarkBlueR = 106 / 255
PawnCore.Color.DarkBlueG = 146 / 255
PawnCore.Color.DarkBlueB = 172 / 255

PawnCore.Color.Green = "|cffb4fe2c"
PawnCore.Color.GreenR = 180 / 255
PawnCore.Color.GreenG = 255 / 255
PawnCore.Color.GreenB = 44 / 255

PawnCore.Color.Orange = "|cfffecf38"
PawnCore.Color.OrangeR = 255 / 255
PawnCore.Color.OrangeG = 207 / 255
PawnCore.Color.OrangeB = 56 / 255

PawnCore.Color.Lemon = "|cfffffdd0"
PawnCore.Color.LemonR = 255 / 255
PawnCore.Color.LemonG = 253 / 255
PawnCore.Color.LemonB = 208 / 255

PawnCore.Color.Salmon = "|cfffe8460"
PawnCore.Color.SalmonR = 255 / 255
PawnCore.Color.SalmonG = 132 / 255
PawnCore.Color.SalmonB = 96 / 255

PawnCore.Color.Beige = "|cffe0dec8"
PawnCore.Color.BeigeR = 224 / 255
PawnCore.Color.BeigeG = 222 / 255
PawnCore.Color.BeigeB = 200 / 255

PawnCore.Color.White = "|cffffffff"
PawnCore.Color.WhiteR = 255 / 255
PawnCore.Color.WhiteG = 255 / 255
PawnCore.Color.WhiteB = 255 / 255

PawnCore.Color.Grey = "|cff909090"
PawnCore.Color.GreyR = 144 / 255
PawnCore.Color.GreyG = 144 / 255
PawnCore.Color.GreyB = 144 / 255

PawnCore.Color.Silver = "|cffc0c0c0"
PawnCore.Color.SilverR = 192 / 255
PawnCore.Color.SilverG = 192 / 255
PawnCore.Color.SilverB = 192 / 255

PawnCore.Color.Black= "|cff000000"
PawnCore.Color.BlackR = 0 / 255
PawnCore.Color.BlackG = 0 / 255
PawnCore.Color.BlackB = 0 / 255

PawnCore.MoneyColor = {}
PawnCore.MoneyColor.Gold = "|cffecda90"
PawnCore.MoneyColor.Silver = "|cffd7d5d8"
PawnCore.MoneyColor.Copper = "|cffe2ad8e"



function PawnCore.Message(Text)
	if DEFAULT_CHAT_FRAME then
		DEFAULT_CHAT_FRAME:AddMessage(PawnCore.Color.Orange .. tostring(Text))
	elseif SetBasicMessageDialogText then
		SetBasicMessageDialogText(PawnCore.Color.Orange .. tostring(Text))
	end
end






function PawnCore.MultilineMessage(Text, Color)
	local ColorString = Color
	if not ColorString then ColorString = "" end
	for Line in string.gmatch(Text, "[^\r\n]+") do
		PawnCore.Message(ColorString .. Line)
	end
end


function PawnCore.Assert(Condition, Message)
	
	if not Condition then PawnCore.Fail(Message) end
end


function PawnCore.Fail(Message)
	PawnCore.Message(PawnCore.Color.Salmon .. "ERROR:  " .. PawnCore.Color.White .. tostring(Message))
end






function PawnCore.HookInsecureFunction(arg1, arg2, arg3, arg4)
	local TypeOfObject = type(arg1)
	local OldFunction
	if TypeOfObject == "table" then 
		OldFunction = arg1[arg2]
		if OldFunction then
			arg1[arg2] = PawnCore.CreateHookFunction(OldFunction, arg3, arg4)
		else
			PawnCore.Fail("PawnCore.HookInsecureFunction: could not find member function '" .. arg2 .. "'.")
		end
	elseif TypeOfObject == "string" then 
		OldFunction = getglobal(arg1)
		if OldFunction then
			local Environment = getfenv()
			Environment[arg1] = PawnCore.CreateHookFunction(OldFunction, arg2, arg3)
		else
			PawnCore.Fail("PawnCore.HookInsecureFunction: could not find function '" .. arg1 .. "'.")
		end
	else
		PawnCore.Fail("PawnCore.HookInsecureFunction argument 1 must be table or string, not " .. TypeOfObject .. ".")
	end
end



function PawnCore.HookInsecureScript(Object, ScriptName, Hook, Pre)
	local OldFunction = Object:GetScript(ScriptName)
	if OldFunction then
		Object:SetScript(ScriptName, PawnCore.CreateHookFunction(OldFunction, Hook, Pre))
	else
		Object:SetScript(ScriptName, Hook)
	end
end


function PawnCore.CreateHookFunction(OldFunction, Hook, Pre)
	if Pre then
		return function(...)
			Hook(...)
			return OldFunction(...)
		end
	else
		return function(...)
			local ReturnValue = OldFunction(...)
			Hook(...)
			return ReturnValue
		end
	end
end


function PawnCore.CaseInsensitiveComparer(a, b)
	return strlower(a) < strlower(b)
end


function PawnCore.RGBToHex(r, g, b)
	r = r <= 1 and r >= 0 and r or 0
	g = g <= 1 and g >= 0 and g or 0
	b = b <= 1 and b >= 0 and b or 0
	return format("%02x%02x%02x", r * 255, g * 255, b * 255)
end


function PawnCore.HexToRGB(hex)
	if not hex or strlen(hex) ~= 6 then return end
	local r, g, b = strsub(hex, 1, 2), strsub(hex, 3, 4), strsub(hex, 5, 6)
	r, g, b = r or 0, g or 0, b or 0
	return tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
end



function PawnCore.StringFindReverse(str, find)
	local FindLen = strlen(find)
	PawnCore.Assert(FindLen == 1 or FindLen == 2, "The substring to find must be one or two characters in length.")
	local FindByte, FindByte2 = strbyte(find, 1, 2)
	local StringLength = strlen(str)
	local i
	for i = StringLength, 1, -1 do
		if strbyte(str, i) == FindByte and (FindByte2 == nil or strbyte(str, i + 1) == FindByte2) then return i end
	end
	return nil
end


function PawnCore.FormatShortDecimal(Number)
	if Number == nil then
		return nil
	elseif Number >= 1000 then
		return BreakUpLargeNumbers(floor(Number + .5))
	elseif abs(Number - floor(Number)) < .0001 then
		return tostring(Number)
	else
		return format("%.1f", Number)
	end
end



function PawnCore.FormatCompactDecimal(Number)
	if Number == nil then
		return nil
	elseif Number >= 1000000000 then
		return format("%.1fb", Number / 1000000000)
	elseif Number >= 1000000 then
		return format("%.1fm", Number / 1000000)
	elseif Number >= 10000 then
		return format("%.1fk", Number / 1000)
	elseif Number >= 1000 then
		return BreakUpLargeNumbers(floor(Number + .5))
	elseif abs(Number - floor(Number)) < .0001 then
		return tostring(Number)
	else
		return format("%.1f", Number)
	end
end


function PawnCore.FormatInteger(Number)
	if Number == nil then
		return nil
	else
		return BreakUpLargeNumbers(floor(Number + .5))
	end
end

function PawnCore.ThrottleDelayCore(Duration, Immediate, Func, arg1)
	if arg1 ~= nil then
		PawnCore.Fail("Throttle and Delay don't support functions with arguments!")
	end
	local ThrottleUntil, WasThrottled
	local TimerCallback = function()
		Func()
		ThrottleUntil = nil
		WasThrottled = nil
	end
	local Throttled = function()
		if (not Immediate) or (ThrottleUntil ~= nil and GetTime() < ThrottleUntil) then
			
			
			if not WasThrottled then
				if ThrottleUntil == nil then ThrottleUntil = GetTime() + Duration end
				C_Timer.After(Duration, TimerCallback)
				WasThrottled = true
			end
		else
			
			ThrottleUntil = GetTime() + Duration
			Func()
		end
	end
	return Throttled
end


function PawnCore.Throttle(Duration, Func, arg1)
	return PawnCore.ThrottleDelayCore(Duration, true, Func, arg1)
end



function PawnCore.Delay(Duration, Func, arg1)
	return PawnCore.ThrottleDelayCore(Duration, false, Func, arg1)
end



function PawnCore.IndexOf(Table, Item)
	
	if not Item then
		PawnCore.Fail("Can't find the index of nothing.")
	end
	for ThisIndex, ThisItem in pairs(Table) do
		if ThisItem == Item then return ThisIndex end
	end
end



function PawnCore.ShallowCopy(Table)
	if type(Table) ~= "table" then return Table end
	local Copy = { }
	for Key, Value in pairs(Table) do
		Copy[Key] = Value
	end
	return Copy
end

local function DeepCopyCore(Table)
	if type(Table) ~= "table" then return Table end
	local Copy = { }
	for Key, Value in pairs(Table) do
		Copy[Key] = PawnCore.DeepCopy(Value)
	end
	return Copy
end



function PawnCore.DeepCopy(Table)
	return DeepCopyCore(Table)
end
