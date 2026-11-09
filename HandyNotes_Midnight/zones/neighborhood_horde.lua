local ADDON_NAME, ns = ...
local Class = ns.Class
local Map = ns.Map
local L = ns.locale

local Riddle = ns.node.Riddle
local Souvenir = ns.node.Souvenir

local Achievement = ns.reward.Achievement

local Entrance = ns.poi.Entrance
local POI = ns.poi.POI


local map = Map({id = 2351, settings = true})


map.nodes[53695737] = ns.node.NPC({
    id = 253596,
    icon = 'peg_bl',
    scale = 2,
    note = L['last_architect_note'],
    quest = {
        93073, 93074, 93075, 93077, 93078, 93079, 93080, 93081, 93082, 93083,
        93084, 93085, 93087, 93088, 93091, 93097, 93098, 93099, 93100, 93101,
        93102, 93103, 93104, 93105, 93106, 93107, 93108, 93109, 93110, 93111,
        93115, 93131, 93132, 93133, 93134, 93135, 93136, 93137, 93138, 93139,
        93140, 93141, 93142, 93143, 93147, 93148, 93149, 93150, 93151, 93152
    },
    questCount = true
})

local _Riddle_ = Class('_Riddle_', Riddle,
    {devnote = 'Wowhead data, please confirm coordinates'})


map.nodes[53735023] = Riddle({quest = 93073, item = 236654})
map.nodes[55574979] = Riddle({quest = 93074, item = 236655})
map.nodes[56404802] = Riddle({quest = 93075, item = 236666})
map.nodes[57994891] = Riddle({quest = 93077, item = 244532})
map.nodes[63604481] = Riddle({
    quest = 93078,
    item = 244533,
    location = L['in_water']
})
map.nodes[62294891] = Riddle({quest = 93079, item = 244534})
map.nodes[62665166] = Riddle({quest = 93080, item = 245266})
map.nodes[72294979] = Riddle({quest = 93081, item = 245266})
map.nodes[68925248] = Riddle({quest = 93082, item = 245533})
map.nodes[72114165] = Riddle({quest = 93083, item = 245545})
map.nodes[60726463] = Riddle({quest = 93084, item = 245546})
map.nodes[38648026] = Riddle({quest = 93085, item = 246259})
map.nodes[55575240] = Riddle({quest = 93087, item = 246260})
map.nodes[63735623] = Riddle({quest = 93088, item = 246261})
map.nodes[64655805] = Riddle({quest = 93091, item = 246036})
map.nodes[57756345] = Riddle({quest = 93097, item = 246217})
map.nodes[68276895] = Riddle({quest = 93098, item = 246218})
map.nodes[68167574] = Riddle({quest = 93099, item = 246224})
map.nodes[64817304] = Riddle({quest = 93100, item = 246587})
map.nodes[61877867] = Riddle({quest = 93101, item = 246687})
map.nodes[62048870] = Riddle({
    quest = 93102,
    item = 250920,
    note = L['in_water']
})
map.nodes[57938627] = Riddle({quest = 93103, item = 246241})
map.nodes[58017995] = Riddle({quest = 93104, item = 246880})
map.nodes[53808204] = Riddle({quest = 93105, item = 246883})
map.nodes[52178180] = Riddle({quest = 93106, item = 247221})
map.nodes[53448464] = Riddle({quest = 93107, item = 248246})
map.nodes[50418303] = Riddle({quest = 93108, item = 251973})
map.nodes[47778839] = Riddle({quest = 93109, item = 245680})
map.nodes[44228676] = Riddle({quest = 93110, item = 245398})
map.nodes[39507014] = Riddle({
    quest = 93111,
    item = 245555,
    note = L['in_cave'],
    pois = {Entrance({39967294})}
})
map.nodes[42176631] = Riddle({quest = 93115, item = 246614})
map.nodes[44766636] = Riddle({quest = 93131, item = 246868})
map.nodes[42635039] = Riddle({
    quest = 93132,
    item = 246869,
    note = L['in_water']
})
map.nodes[51758004] = Riddle({
    quest = 93133,
    item = 246882,
    note = L['in_water']
})
map.nodes[45245631] = Riddle({quest = 93134, item = 248760})
map.nodes[45545793] = Riddle({
    quest = 93135,
    item = 245581,
    note = L['in_small_cave'],
    pois = {Entrance({45435738})}
})
map.nodes[47185971] = Riddle({quest = 93136, item = 245583})
map.nodes[51787266] = Riddle({quest = 93137, item = 245649})
map.nodes[59057366] = Riddle({quest = 93138, item = 246250})
map.nodes[64536921] = Riddle({quest = 93139, item = 246253})
map.nodes[57145826] = Riddle({quest = 93140, item = 246249})
map.nodes[50367680] = Riddle({quest = 93141, item = 251981})
map.nodes[50976155] = Riddle({quest = 93142, item = 257691})
map.nodes[49546003] = Riddle({quest = 93143, item = 241617})
map.nodes[50908960] = _Riddle_({quest = 93147, item = 253493})
map.nodes[43246945] = Riddle({quest = 93148, item = 244169})
map.nodes[39207400] = _Riddle_({quest = 93149, item = 243495})
map.nodes[39335760] = Riddle({
    quest = 93150,
    item = 241620,
    note = L['in_small_cave'],
    pois = {Entrance({39795785})}
})
map.nodes[40037850] = Riddle({quest = 93151, item = 257692})
map.nodes[58676949] = Riddle({quest = 93152, item = 241621})



map.nodes[54205690] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117974})}
})

map.nodes[54805750] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117975})}
})

map.nodes[53305660] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117976})}
})

map.nodes[52705270] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117977})}
})

map.nodes[53804900] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117978})}
})

map.nodes[58504950] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117979})}
})

map.nodes[51505870] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117980})}
})

map.nodes[63604420] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117981})}
})

map.nodes[62405210] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117982})}
})

map.nodes[64305830] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117983})}
})

map.nodes[69007600] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117984})}
})

map.nodes[62209020] = Souvenir({
    note = string.format(L['souvenir_guide_note'], '{spell:1297643}'),
    rewards = {Achievement({id = 63441, criteria = 117985})},
    pois = {POI({62109020, color = 'Red'})}
})

map.nodes[61508990] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117986})}
})

map.nodes[54508160] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117987})}
})

map.nodes[52107240] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117988})}
})

map.nodes[51106950] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117989})}
})

map.nodes[52606440] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117990})}
})

map.nodes[44605450] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117991})}
})

map.nodes[43705070] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117992})}
})

map.nodes[39305780] = Souvenir({
    note = L['in_waterfall_cave'],
    pois = {Entrance({39905790})},
    rewards = {Achievement({id = 63441, criteria = 117993})}
})

map.nodes[41606690] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117994})}
})

map.nodes[42706990] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117995})}
})

map.nodes[44806610] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117996})}
})

map.nodes[46707530] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117997})}
})

map.nodes[40807860] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117998})}
})

map.nodes[38708030] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 117999})}
})

map.nodes[44008730] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118000})}
})

map.nodes[51108990] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118001})}
})

map.nodes[64106950] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118002})}
})

map.nodes[62106330] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118003})}
})

map.nodes[59706470] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118004})}
})

map.nodes[58006360] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118005})}
})

map.nodes[57906980] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118006})}
})

map.nodes[50506260] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118007})}
})

map.nodes[51006500] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118008})}
})

map.nodes[47606220] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118009})}
})

map.nodes[48406180] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118010})}
})

map.nodes[48205850] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118011})}
})

map.nodes[48705410] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118012})}
})

map.nodes[55905050] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118013})}
})

map.nodes[56404840] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118014})}
})

map.nodes[55506080] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118015})}
})

map.nodes[57205810] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118016})}
})

map.nodes[79904050] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118017})}
})

map.nodes[41902450] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118018})}
})

map.nodes[22904260] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118019})}
})

map.nodes[75508870] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118020})}
})

map.nodes[58805540] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118021})}
})

map.nodes[51505400] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118022})}
})

map.nodes[53505450] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118023})}
})

map.nodes[54904280] = Souvenir({
    fgroup = 'souvenir_waterfall',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_waterfall_note'],
    rewards = {Achievement({id = 63441, criteria = 118024})}
})

map.nodes[56005110] = Souvenir({
    fgroup = 'souvenir_waterfall',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_waterfall_note'],
    rewards = {Achievement({id = 63441, criteria = 118024})}
})

map.nodes[62405750] = Souvenir({
    fgroup = 'souvenir_waterfall',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_waterfall_note'],
    rewards = {Achievement({id = 63441, criteria = 118024})}
})

map.nodes[63906330] = Souvenir({
    fgroup = 'souvenir_waterfall',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_waterfall_note'],
    rewards = {Achievement({id = 63441, criteria = 118024})}
})

map.nodes[47205970] = Souvenir({
    note = L['souvenir_soil_note'],
    rewards = {Achievement({id = 63441, criteria = 118025})}
})

map.nodes[55306150] = Souvenir({
    fgroup = 'souvenir_cart',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_cart_note'],
    rewards = {Achievement({id = 63441, criteria = 118026})}
})

map.nodes[50607270] = Souvenir({
    fgroup = 'souvenir_cart',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_cart_note'],
    rewards = {Achievement({id = 63441, criteria = 118026})}
})

map.nodes[63707140] = Souvenir({
    fgroup = 'souvenir_cart',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_cart_note'],
    rewards = {Achievement({id = 63441, criteria = 118026})}
})

map.nodes[67805550] = Souvenir({
    fgroup = 'souvenir_turtle',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_turtle_note'],
    rewards = {Achievement({id = 63441, criteria = 118027})}
})

map.nodes[59905440] = Souvenir({
    fgroup = 'souvenir_turtle',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_turtle_note'],
    rewards = {Achievement({id = 63441, criteria = 118027})}
})

map.nodes[68705960] = Souvenir({
    fgroup = 'souvenir_turtle',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_turtle_note'],
    rewards = {Achievement({id = 63441, criteria = 118027})}
})

map.nodes[65905310] = Souvenir({
    fgroup = 'souvenir_turtle',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_turtle_note'],
    rewards = {Achievement({id = 63441, criteria = 118027})}
})

map.nodes[62604770] = Souvenir({
    fgroup = 'souvenir_turtle',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_turtle_note'],
    rewards = {Achievement({id = 63441, criteria = 118027})}
})

map.nodes[52607310] = Souvenir({
    note = L['souvenir_beach_note'],
    rewards = {Achievement({id = 63441, criteria = 118028})}
})

map.nodes[55206180] = Souvenir({
    fgroup = 'souvenir_kite',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_kite_note'],
    rewards = {Achievement({id = 63441, criteria = 118029})}
})

map.nodes[57005700] = Souvenir({
    fgroup = 'souvenir_kite',
    note = L['multiple_spawns'] .. '\n' .. L['souvenir_kite_note'],
    rewards = {Achievement({id = 63441, criteria = 118029})}
})

map.nodes[39207380] = Souvenir({
    rewards = {Achievement({id = 63441, criteria = 118030})}
})

map.nodes[75204840] = Souvenir({
    note = string.format(L['souvenir_scroll_note'], '{item:276747}'),
    rewards = {Achievement({id = 63441, criteria = 118031})},
    pois = {POI({54205790, label = '{npc:268110}', color = 'Red'})}
})

map.nodes[26303330] = Souvenir({
    note = string.format(L['souvenir_scroll_note'], '{item:276748}'),
    rewards = {Achievement({id = 63441, criteria = 118032})},
    pois = {POI({54205790, label = '{npc:268110}', color = 'Red'})}
})

map.nodes[56109500] = Souvenir({
    note = string.format(L['souvenir_scroll_note'], '{item:276749}'),
    rewards = {Achievement({id = 63441, criteria = 118033})},
    pois = {POI({54205790, label = '{npc:268110}', color = 'Red'})}
})
