-- To update a translation please use the localization utility at:
-- http://wow.curseforge.com/addons/spellflashcore/localization/

local AddonName, a = ...
a.Localize = setmetatable({}, {__index = function(_, key) return key end})
local L = a.Localize

-- Example:
L["English text goes here."] = "Translated text goes here."

if GetLocale() == "enUS" then -- Brazilian Portuguese
L["<SPELL> has not been defined in a table!"] = "<SPELL> não foi definido em uma função!"
L["Asleep"] = "Adormecido"
L["Blink Spells"] = "Piscar das Magias"
L["Configure Class Module"] = "Configure o módulo de classe"
L["Default Proc Highlighting"] = "Padrão Destacar Proc"
L["Error loading:"] = "Erro ao carregar"
L["Flash Brightness:"] = "Intensidade do Brilho:"
L["Flash Macros"] = "Macros de Brilho"
L["Flash Size:"] = "Tamanho do Brilho:"
L["In Combat Only"] = "Somente em Combate"
L["Movement Check"] = "Verifique movimento"
L["Range Check"] = "Verifique o Alcance"
L["Selected Class Module:"] = "Módulo de classe selecionada:"
L["Shields"] = "Escudo"
L["Spell Flashing"] = "Brilho do Feitiço"
L["SpellFlash settings have been reset for all players"] = "Brilho do Feitiço foram redefinidas para todos os jogadores"
L["This module has not been updated to work with the latest expansion:"] = "Este módulo não foi atualizado para trabalhar com a mais recente expansão:"
L["Use All Class Modules"] = "Use todos os módulos de classe"

elseif GetLocale() == "zhCN" then -- Simplified Chinese
L["<SPELL> has not been defined in a table!"] = "<SPELL> 还没有定义在函数式中"
L["Asleep"] = "睡眠"
L["Blink Spells"] = "闪动法术"
L["Configure Class Module"] = "设置职业分类"
L["Default Proc Highlighting"] = "默认Proc闪动"
L["Error loading:"] = "加载错误:"
L["Flash Brightness:"] = "闪动亮度"
L["Flash Macros"] = "闪动集合"
L["Flash Size:"] = "闪动尺寸"
L["In Combat Only"] = "只在战斗中"
L["Movement Check"] = "移动确定"
L["Range Check"] = "距离确定"
L["Selected Class Module:"] = "选定职业分类"
L["Shields"] = "盾牌"
L["Spell Flashing"] = "法术闪动"
L["SpellFlash settings have been reset for all players"] = "重置所有角色的SpellFlash设定"
L["This module has not been updated to work with the latest expansion:"] = "这个模组没有升级至最新版本,可能无法正常工作:"
L["Use All Class Modules"] = "使用所有职业分类"

elseif GetLocale() == "zhTW" then -- Traditional Chinese
L["<SPELL> has not been defined in a table!"] = "<SPELL> 還沒有定義在函式中"
L["Asleep"] = "睡眠"
L["Blink Spells"] = "閃爍的法術"
L["Configure Class Module"] = "設定職業模組"
L["Default Proc Highlighting"] = "預設Proc顏色"
L["Error loading:"] = "載入錯誤:"
L["Flash Brightness:"] = "閃爍亮度"
L["Flash Macros"] = "閃爍巨集"
L["Flash Size:"] = "閃爍尺寸"
L["In Combat Only"] = "只用於戰門中"
L["Movement Check"] = "移動確認"
L["Range Check"] = "距離確認"
L["Selected Class Module:"] = "選定職業模組"
L["Shields"] = "盾牌"
L["Spell Flashing"] = "法術閃爍"
L["SpellFlash settings have been reset for all players"] = "重設所有角色的法術閃爍設定"
L["This module has not been updated to work with the latest expansion:"] = "這個模組沒有升級至最新版本,可能無法正常使用:"
L["Use All Class Modules"] = "使用所有職業模組"

end