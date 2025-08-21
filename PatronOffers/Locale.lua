local _, T = ...

-- See https://www.townlong-yak.com/addons/poff/localization

local C, z, V, K = GetLocale(), nil
V =
    C == "deDE" and { -- 5/5 (100%)
      "Verfügbar", "Keine passenden Aufträge von Auftraggebern verfügbar.", "Auftraggeber / Verbleibende Zeit:", "Du stellst her / stellst Materialien bereit:", "Du erhältst:",
    }
    or C == "frFR" and { -- 5/5 (100%)
      "Disponible:", "Aucune commande correspondante disponible.", "Commanditaire/Temps restant:", "Vous fabriquez/fournissez:", "Vous recevez:",
    }
    or C == "ruRU" and { -- 5/5 (100%)
      "В наличии:", "Нет доступных заказов", "Заказчик / Осталось времени:", "Ваши реагенты:", "Награда:",
    }
    or C == "zhCN" and { -- 5/5 (100%)
      "可用：", "未找到匹配的订单。", "发布人/剩余时间：", "你制造/提供：", "你获得：",
    }
    or C == "zhTW" and { -- 5/5 (100%)
      "可用", "未找到匹配的訂單", "委託人/剩餘時間", "你製作/提供", "你獲得：",
    } or nil

K = V and {
      "Available:", "No matching patron orders available.", "Patron / Time remaining:", "You craft/provide:", "You receive:",
}

local L = K and {}
for i=1,K and #K or 0 do
	L[K[i]] = V[i]
end

T.L = L or nil