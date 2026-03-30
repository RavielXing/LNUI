local _, T = ...

-- See https://www.townlong-yak.com/addons/poff/localization
local C, z, V, K = GetLocale(), nil
V =
    C == "deDE" and { -- 8/8 (100%)
      "Verfügbar", "Keine passenden Aufträge von Auftraggebern verfügbar.", "Auftraggeber / Verbleibende Zeit:", "Mit verfügbaren Reagenzien:", "Mit den besten verfügbaren Materialien:", "Mit den besten Materialien:", "Du stellst her / stellst Materialien bereit:", "Du erhältst:",
    }
    or C == "esES" and { -- 8/8 (100%)
      "Disponible:", "No se han encontrado pedidos.", "Cliente/Tiempo restante:", "Con los materiales actuales:", "Con los mejores materiales disponibles:", "Con materiales de máxima calidad:", "Tú creas/aportas:", "Recibes:",
    }
    or C == "frFR" and { -- 5/8 (62%)
      "Disponible:", "Aucune commande correspondante disponible.", "Commanditaire/Temps restant:", z, z, z, "Vous fabriquez/fournissez:", "Vous recevez:",
    }
    or C == "ruRU" and { -- 5/8 (62%)
      "В наличии:", "Нет доступных заказов", "Заказчик / Осталось времени:", z, z, z, "Ваши реагенты:", "Награда:",
    }
    or C == "zhCN" and { -- 8/8 (100%)
      "可用：", "未找到匹配的订单。", "发布人/剩余时间：", "使用现有材料品质：", "使用当前最佳材料品质：", "使用最佳材料品质：", "你制造/提供：", "你获得：",
    }
    or C == "zhTW" and { -- 5/8 (62%)
      "可用", "未找到匹配的訂單", "委託人/剩餘時間", z, z, z, "你製作/提供", "你獲得：",
    } or nil

K = V and {
      "Available:", "No matching patron orders available.", "Patron / Time remaining:", "With available reagents:", "With best available materials:", "With best materials:", "You craft/provide:", "You receive:",
}

local L = K and {}
for i=1,K and #K or 0 do
	L[K[i]] = V[i]
end

T.L = L or nil