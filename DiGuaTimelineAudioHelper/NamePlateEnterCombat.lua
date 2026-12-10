local addonName, addonTable = ...
addonTable.UnitTargetTriggered = addonTable.UnitTargetTriggered or {}
addonTable.UnitTargetTickers = addonTable.UnitTargetTickers or {}
local frame = CreateFrame("Frame")
frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frame:SetScript("OnEvent", function(self, event, unitTarget)
    if event ~= "NAME_PLATE_UNIT_ADDED" then return end
    if not unitTarget then return end

    local function CheckThisUnit()
        if addonTable.UnitTargetTriggered[unitTarget] then return end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.XuChuFaShi == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(613397, 20.3, "雷鸣风暴", unitTarget)
            addonTable.CustomEncounterBar(237589, 10.8, "瓦解宝珠", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.XuChuFaShi == false
            and C_ChallengeMode.GetActiveKeystoneInfo()
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(4914670, 15.9, "注意点名", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.LuMangJianDuZhe == false
            and C_ChallengeMode.GetActiveKeystoneInfo()
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132340, 7.4, "护盾快打", unitTarget)
            addonTable.CustomEncounterBar(236251, 20.8, "剑刃风暴", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.LuMangJianDuZhe == true
            and C_ChallengeMode.GetActiveKeystoneInfo()
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(236171, 7.6, "注意点名", unitTarget)
            addonTable.CustomEncounterBar(6035322, 22, "准备拉人", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.JiDingGaoSi == nil
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.JiDingGaoSi = true
            addonTable.CustomEncounterBar(840194, 17.1, "险恶光环", unitTarget)

            return
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2923
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and addonTable.JiDingGaoSi == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.JiDingGaoSi = nil
            addonTable.CustomEncounterBar(1127958, 26.8, "粉碎冲锋", unitTarget)
            addonTable.CustomEncounterBar(1127958, 47.4, "头槌重击", unitTarget)

            return
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2993
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and select(2, UnitCreatureFamily(unitTarget))
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132274, 6.5, "准备诱捕", unitTarget)
            addonTable.CustomEncounterBar(135798, 14.9, "躲开头前", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2993
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2588 or (C_Map.GetBestMapForUnit("player") or 0) == 2590)
            and IsIndoors() == false
            and not select(2, UnitCreatureFamily(unitTarget))
        then
            addonTable.UnitTargetTriggered[unitTarget] = true

            if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                addonTable.CustomEncounterBar(132109, 5.8, "坦克尖刺", unitTarget)
            end

            addonTable.CustomEncounterBar(132334, 11.7, "准备吸奶盾", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2993
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_Map.GetBestMapForUnit("player") or 0) == 2589
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(6238561, 11.6, "准备AOE", unitTarget)

            if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                addonTable.CustomEncounterBar(136067, 5.5, "坦克尖刺", unitTarget)
            end
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2993
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_Map.GetBestMapForUnit("player") or 0) == 2590
            and IsIndoors() == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132211, 3.8, "准备小怪", unitTarget)
            addonTable.CustomEncounterBar(5764921, 21, "注意躲圈", unitTarget)
            addonTable.CustomEncounterBar(5764918, 29.5, "坦克头前", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2993
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_Map.GetBestMapForUnit("player") or 0) == 2590
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(5764925, 17.5, "注意射线", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2825
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(2101983, 4.4, "转火图腾", unitTarget)
            addonTable.CustomEncounterBar(3154546, 8, "准备AOE", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2825
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132318, 13.4, "近战大圈", unitTarget)
            addonTable.CustomEncounterBar(236209, 7.3, "准备定身", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2825
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(451165, 5.2, "注意点名", unitTarget)
            addonTable.CustomEncounterBar(135829, 12.5, "准备小怪", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2825
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(463283, 4.2, "准备AOE", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2521
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(460698, 8.4, "准备AOE", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1877
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132358, 18.6, "小心击退", unitTarget)
            addonTable.CustomEncounterBar(132318, 4, "坦克尖刺", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1877
            and (C_Map.GetBestMapForUnit("player") or 0) == 1043
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132287, 3.1, "坦克尖刺", unitTarget)
            addonTable.CustomEncounterBar(5764923, 11.8, "准备AOE", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1877
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(796637, 7.1, "躲开头前", unitTarget)
            addonTable.CustomEncounterBar(2011146, 18.5, "召唤小怪", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2859
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true

            if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                addonTable.CustomEncounterBar(252175, 3.6, "坦克击飞", unitTarget)
            end

            addonTable.CustomEncounterBar(236999, 8.6, "召唤小怪", unitTarget)
            addonTable.CustomEncounterBar(136016, 16.8, "准备中毒", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1762
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004
            and (GetSubZoneText() == "荣耀亡者大厅" or GetSubZoneText() == "先王之堂")
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(451169, 1.9, "准备AOE", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1762
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004
            and (GetSubZoneText() == "不朽肉身密室" or GetSubZoneText() == "永存之室")
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
            and addonTable.GetEncounterID() == 0
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(236399, 15.7, "准备救人", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1762
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
            and UnitGroupRolesAssigned("player") ~= "HEALER"
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(615099, 12.8, "打断大怪", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 1762
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004
            and IsIndoors() == true
            and UnitLevel(unitTarget) == -1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(1022945, 5.1, "注意点名", unitTarget)
            addonTable.CustomEncounterBar(1386548, 12.6, "注意踩圈", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2813
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(132357, 13.1, "坦克尖刺", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2813
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(7301939, 14.6, "召唤小怪", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2813
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false
            and UnitIsLieutenant(unitTarget) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(1305149, 6, "准备AOE", unitTarget)
            addonTable.CustomEncounterBar(1305156, 11, "注意射线", unitTarget)
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2813
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434
            and IsIndoors() == false
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite"
            and UnitAffectingCombat(unitTarget) == true
            and not select(2, UnitCreatureFamily(unitTarget))
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
        then
            addonTable.UnitTargetTriggered[unitTarget] = true
            addonTable.CustomEncounterBar(136122, 13.4, "厄运诅咒", unitTarget)
            addonTable.CustomEncounterBar(136169, 7.1, "吸取生命", unitTarget)
        end
    end

    CheckThisUnit()

    if not addonTable.UnitTargetTriggered[unitTarget] then
        if addonTable.UnitTargetTickers[unitTarget] then
            addonTable.UnitTargetTickers[unitTarget]:Cancel()
        end

        local ticker
        ticker = C_Timer.NewTicker(1, function()
            CheckThisUnit()

            if addonTable.UnitTargetTriggered[unitTarget] or not UnitExists(unitTarget) then
                ticker:Cancel()
                addonTable.UnitTargetTickers[unitTarget] = nil
            end
        end)

        addonTable.UnitTargetTickers[unitTarget] = ticker
    end
end)
