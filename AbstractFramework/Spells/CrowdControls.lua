local AF = select(2, ...)

local CHARM = 1 
local FEAR = 2 
local STUN = 3 
local INCAPACITATE = 4 
local SLEEP = 5 
local DISORIENT = 6 
local POLYMORPH = 7 
local BANISH = 8 
local HORROR = 9 
local SILENCE = 10 
local DISARM = 11 

local ROOT = 12 
local MODAGGRORANGE = 13 
local DAZE = 14 
local SNARE = 15 

local OTHER = 99

local CC_DATA = {
    [45524] = SNARE, 
    [47476] = SILENCE, 
    [108194] = STUN, 
    [111673] = CHARM, 
    [200646] = SNARE, 
    [204085] = ROOT, 
    [204206] = SNARE, 
    [207167] = DISORIENT, 
    [221562] = STUN, 
    [233395] = ROOT, 
    [273977] = SNARE, 
    [279303] = SNARE, 

    [179057] = STUN, 
    [198813] = SNARE, 
    [200166] = STUN, 
    [204490] = SILENCE, 
    [204843] = SNARE, 
    [205630] = STUN, 
    [207685] = DISORIENT, 
    [208618] = STUN, 
    [211881] = STUN, 
    [213405] = SNARE, 
    [217832] = INCAPACITATE, 
    [221527] = INCAPACITATE, 

    [99] = INCAPACITATE, 
    [339] = ROOT, 
    [2637] = SLEEP, 
    [5211] = STUN, 
    [33786] = BANISH, 
    [45334] = SLEEP, 
    [50259] = SLEEP, 
    [61391] = DAZE, 
    [81261] = SILENCE, 
    [102359] = ROOT, 
    [127797] = DAZE, 
    [163505] = STUN, 
    [202244] = INCAPACITATE, 
    [203123] = STUN, 
    [209749] = DISARM, 

    [351338] = SILENCE, 
    [355689] = ROOT, 
    [357210] = STUN, 
    [360806] = SLEEP, 
    [370898] = SNARE, 
    [372048] = OTHER, 
    [378441] = SNARE, 
    [378441] = STUN, 
    [383005] = CHARM, 

    [3355] = INCAPACITATE, 
    [5116] = DAZE, 
    [24394] = STUN, 
    [117405] = ROOT, 
    [117526] = ROOT, 
    [135299] = SNARE, 
    [162480] = INCAPACITATE, 
    [186387] = SNARE, 
    [190927] = ROOT, 
    [195645] = SNARE, 
    [202914] = SILENCE, 
    [203337] = INCAPACITATE, 
    [212638] = ROOT, 
    [213691] = INCAPACITATE, 

    [118] = POLYMORPH, 
    [122] = ROOT, 
    [2120] = SNARE, 
    [28271] = POLYMORPH, 
    [28272] = POLYMORPH, 
    [31589] = SNARE, 
    [31661] = DISORIENT, 
    [33395] = ROOT, 
    [61305] = POLYMORPH, 
    [61721] = POLYMORPH, 
    [61780] = POLYMORPH, 
    [82691] = STUN, 
    [126819] = POLYMORPH, 
    [157981] = SNARE, 
    [157997] = ROOT, 
    [161353] = POLYMORPH, 
    [161354] = POLYMORPH, 
    [161355] = POLYMORPH, 
    [161372] = POLYMORPH, 
    [212792] = SNARE, 
    [228600] = ROOT, 
    [236299] = SNARE, 
    [277787] = POLYMORPH, 
    [277792] = POLYMORPH, 
    [321395] = POLYMORPH, 
    [391622] = POLYMORPH, 

    [115078] = INCAPACITATE, 
    [116095] = SNARE, 
    [119381] = STUN, 
    [123586] = SNARE, 
    [198909] = DISORIENT, 
    [202274] = DISORIENT, 
    [202346] = STUN, 
    [233759] = DISARM, 
    [324382] = ROOT, 

    [853] = STUN, 
    [10326] = FEAR, 
    [20066] = INCAPACITATE, 
    [31935] = SILENCE, 
    [105421] = DISORIENT, 
    [183218] = SNARE, 
    [217824] = SILENCE, 
    [255937] = SNARE, 
    [439632] = SNARE, 

    [453] = MODAGGRORANGE, 
    [605] = CHARM, 
    [8122] = FEAR, 
    [9484] = POLYMORPH, 
    [15487] = SILENCE, 
    [64044] = STUN, 
    [87204] = FEAR, 
    [114404] = ROOT, 
    [200196] = INCAPACITATE, 
    [200200] = STUN, 
    [204263] = SNARE, 

    [408] = STUN, 
    [1330] = SILENCE, 
    [1776] = STUN, 
    [1833] = STUN, 
    [2094] = DISORIENT, 
    [6770] = STUN, 
    [185763] = SNARE, 
    [206760] = SNARE, 
    [207777] = DISARM, 
    [212183] = STUN, 

    [3600] = SNARE, 
    [51490] = SNARE, 
    [51514] = POLYMORPH, 
    [64695] = ROOT, 
    [118905] = STUN, 
    [196840] = SNARE, 
    [197214] = INCAPACITATE, 
    [204399] = STUN, 
    [204437] = STUN, 
    [210873] = POLYMORPH, 
    [211004] = POLYMORPH, 
    [211010] = POLYMORPH, 
    [211015] = POLYMORPH, 
    [269352] = POLYMORPH, 
    [277778] = POLYMORPH, 
    [277784] = POLYMORPH, 
    [305485] = STUN, 

    [710] = BANISH, 
    [1098] = CHARM, 
    [5484] = FEAR, 
    [6358] = DISORIENT, 
    [6789] = INCAPACITATE, 
    [19647] = STUN, 
    [22703] = STUN, 
    [30283] = STUN, 
    [89766] = STUN, 
    [118699] = FEAR, 
    [196364] = SILENCE, 
    [213688] = STUN, 
    [233582] = SNARE, 
    [278350] = SNARE, 

    [1715] = SNARE, 
    [5246] = FEAR, 
    [12323] = SNARE, 
    [105771] = ROOT, 
    [118000] = STUN, 
    [132168] = STUN, 
    [132169] = STUN, 
    [199085] = STUN, 
    [236077] = DISARM, 
    [385954] = STUN, 

    [20549] = STUN 
}

function AF.GetCrowdControlType(auraData)
    if auraData.isHelpful then return end
    return CC_DATA[auraData.spellId]
end