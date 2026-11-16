
local _, ADDONSELF = ...

local t = {

{
   ["types"]={2},
},

{
   {3},
   {4},
   {5},
   {6},
   {7},
   {38},
   {46},
   ["Bind"]={6},
   ["Slot"]={4},
   ["Macro"]={5},
   ["Charactor"]={3},
   ["Key"]={7},
   ["ClickBinding"]={38},
   ["CVar"]={46},
},

{
   ["fields"]={8},
   ["name"]="Charactor",
   [".type"]="message",
},

{
   ["fields"]={9},
   ["name"]="Slot",
   [".type"]="message",
   ["types"]={10},
},

{
   ["fields"]={11},
   ["name"]="Macro",
   [".type"]="message",
},

{
   ["fields"]={12},
   ["name"]="Bind",
   [".type"]="message",
},

{
   ["fields"]={13},
   ["name"]="Key",
   [".type"]="message",
},

{
   {14},
   {15},
   {16},
   {17},
   {18},
   {40},
   {48},
   {19},
   {20},
   ["ver"]={19},
   ["bind"]={15},
   ["slot"]={14},
   ["macro"]={16},
   ["petslot"]={17},
   ["name"]={20},
   ["cooldownManager"]={18},
   ["clickBinding"]={40},
   ["cvar"]={48},
},

{
   {21},
   {22},
   {23},
   {24},
   ["id"]={21},
   ["type"]={22},
   ["index"]={23},
   ["strindex"]={24},
},

{
   {25},
   ["SlotType"]={25},
},

{
   {26},
   {27},
   {28},
   {29},
   ["id"]={28},
   ["icon"]={29},
   ["name"]={26},
   ["body"]={27},
},

{
   {30},
   {31},
   {32},
   {33},
   {45},
   ["command"]={33},
   ["key1"]={31},
   ["id"]={30},
   ["key2"]={32},
   ["keys"]={45},
},

{
   {34},
   {35},
   {36},
   {51},
   ["mod"]={35},
   ["key"]={34},
   ["keycode"]={36},
   ["modmask"]={51},
},

{
   ["ftype"]="Slot",
   ["name"]="slot",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=1,
},

{
   ["ftype"]="Bind",
   ["name"]="bind",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=2,
},

{
   ["ftype"]="Macro",
   ["name"]="macro",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=3,
},

{
   ["ftype"]="Slot",
   ["name"]="petslot",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=4,
},

{
   ["ftype"]="string",
   ["name"]="cooldownManager",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=5,
},

{
   ["ftype"]="uint32",
   ["name"]="ver",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=14,
},

{
   ["ftype"]="string",
   ["name"]="name",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=15,
},

{
   ["ftype"]="uint32",
   ["name"]="id",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=1,
},

{
   ["ftype"]="SlotType",
   ["name"]="type",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=2,
},

{
   ["ftype"]="uint32",
   ["name"]="index",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=3,
},

{
   ["ftype"]="string",
   ["name"]="strindex",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=4,
},

{
   [".type"]="enum",
   ["name"]="SlotType",
   ["values"]={37},
},

{
   ["ftype"]="string",
   ["name"]="name",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=1,
},

{
   ["ftype"]="string",
   ["name"]="body",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=2,
},

{
   ["ftype"]="uint32",
   ["name"]="id",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=3,
},

{
   ["ftype"]="string",
   ["name"]="icon",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=4,
},

{
   ["ftype"]="uint32",
   ["name"]="id",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=1,
},

{
   ["ftype"]="Key",
   ["name"]="key1",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=2,
},

{
   ["ftype"]="Key",
   ["name"]="key2",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=3,
},

{
   ["ftype"]="string",
   ["name"]="command",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=15,
},

{
   ["ftype"]="uint32",
   ["name"]="key",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=1,
},

{
   ["ftype"]="uint32",
   ["name"]="mod",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=2,
},

{
   ["ftype"]="string",
   ["name"]="keycode",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=15,
},

{
   "SPELL",
   "ITEM",
   "MACRO",
   "FLYOUT",
   "EMPTY",
   "EQUIPMENTSET",
   "SUMMONPET",
   "COMPANION",
   "SUMMONMOUNT",
   "OUTFIT",
   ["EMPTY"]=5,
   ["FLYOUT"]=4,
   ["SPELL"]=1,
   ["OUTFIT"]=10,
   ["ITEM"]=2,
   ["SUMMONMOUNT"]=9,
   ["SUMMONPET"]=7,
   ["MACRO"]=3,
   ["COMPANION"]=8,
   ["EQUIPMENTSET"]=6,
},

{
   ["fields"]={39},
   ["name"]="ClickBinding",
   [".type"]="message",
},

{
   {41},
   {42},
   {43},
   {44},
   ["type"]={41},
   ["actionID"]={42},
   ["button"]={43},
   ["modifiers"]={44},
},

{
   ["ftype"]="ClickBinding",
   ["name"]="clickBinding",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=6,
},

{
   ["ftype"]="uint32",
   ["name"]="type",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=1,
},

{
   ["ftype"]="uint32",
   ["name"]="actionID",
   [".type"]="field",
   ["rule"]="required",
   ["tag"]=2,
},

{
   ["ftype"]="string",
   ["name"]="button",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=3,
},

{
   ["ftype"]="uint32",
   ["name"]="modifiers",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=4,
},

{
   ["ftype"]="Key",
   ["name"]="keys",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=4,
},

{
   ["fields"]={47},
   ["name"]="CVar",
   [".type"]="message",
},

{
   {49},
   {50},
   ["name"]={49},
   ["value"]={50},
},

{
   ["ftype"]="CVar",
   ["name"]="cvar",
   [".type"]="field",
   ["rule"]="repeated",
   ["tag"]=7,
},

{
   ["ftype"]="string",
   ["name"]="name",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=1,
},

{
   ["ftype"]="string",
   ["name"]="value",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=2,
},

{
   ["ftype"]="uint32",
   ["name"]="modmask",
   [".type"]="field",
   ["rule"]="optional",
   ["tag"]=3,
},
}
   local function loadast()
      local tables = t
      for idx = 1,#tables do
         local tolinki = {}
         for i,v in pairs( tables[idx] ) do
            if type( v ) == "table" then
               tables[idx][i] = tables[v[1]]
            end
            if type( i ) == "table" and tables[i[1]] then
               table.insert( tolinki,{ i,tables[i[1]] } )
            end
         end

         for _,v in ipairs( tolinki ) do
            tables[idx][v[2]],tables[idx][v[1]] =  tables[idx][v[1]],nil
         end
      end
      return tables[1]
   end

ADDONSELF.ast = loadast()