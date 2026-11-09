
local addonName, addonTable = ...

local isNormalAuraRegistered = false
local registeredNormalAuraIDs = {} 

local function AreAurasSecret()
    local fn = C_Secrets and C_Secrets.ShouldAurasBeSecret
    if type(fn) ~= "function" then return false end
    local ok, res = pcall(fn)
    if not ok then return false end
    if issecretvalue and issecretvalue(res) then return true end
    return res == true
end

local function CanChangeAuraSoundRegistrations()
    if InCombatLockdown() then return false end
    if AreAurasSecret() then return false end
    return true
end

local JINGBAO_SOUND_FILE = "jingbao"
local function IsJingBaoSoundEntry(soundFile)
    return type(soundFile) == "string" and soundFile:lower() == JINGBAO_SOUND_FILE
end

local function IsJingBaoSoundDisabled()
    return DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.jingBaoSoundEnabled == false
end

local function DoRegisterNormalAuras()
    if isNormalAuraRegistered then return true end
    if not (C_UnitAuras and C_UnitAuras.AddAuraSound) then return true end
    if not addonTable.NormalAura then return true end
    if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.normalAuraSoundEnabled == false then
        return true
    end

    if not CanChangeAuraSoundRegistrations() then return false end

    for i = #registeredNormalAuraIDs, 1, -1 do
        pcall(C_UnitAuras.RemoveAuraSound, registeredNormalAuraIDs[i])
        table.remove(registeredNormalAuraIDs, i)
    end

    local appliedEnum   = (Enum.AuraSoundTrigger and Enum.AuraSoundTrigger.Applied) or 0
    local refreshedEnum = (Enum.AuraSoundTrigger and Enum.AuraSoundTrigger.Refreshed) or 1
    local removedEnum   = (Enum.AuraSoundTrigger and Enum.AuraSoundTrigger.Removed) or 2

    local raidVoiceMuted = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.raidVoiceDisabled

    local function BuildAuraList(parts, raidList)
        local merged = {}
        for _, part in ipairs(parts) do
            if part then
                for k, v in pairs(part) do merged[k] = v end
            end
        end
        if not raidVoiceMuted and raidList then
            for k, v in pairs(raidList) do merged[k] = v end
        end
        return merged
    end

    local normalAura = addonTable.NormalAura
    local triggers = {
        [appliedEnum]   = BuildAuraList({ normalAura.appliedList, normalAura.appliedListCommon }, normalAura.raidAppliedList),
        [refreshedEnum] = BuildAuraList({ normalAura.refreshedList }, normalAura.raidRefreshedList),
        [removedEnum]   = BuildAuraList({ normalAura.removedList }, normalAura.raidRemovedList),
    }

    local expandMap = {
        nameplate = 40,
        party     = 5,
        raid      = 40,
        boss      = 5,
        arena     = 5,
    }
    local function GetUnitTokenList(token)
        local count = expandMap[token]
        if count then
            local tokens = {}
            for i = 1, count do
                tokens[i] = token .. i
            end
            return tokens
        end
        return { token }
    end

    local function RegisterAuraValue(triggerEnum, spellID, value)
        for subValue in string.gmatch(value, "[^|]+") do
            local soundFile, unitToken, roleFilter = strsplit(":", subValue)
            if not soundFile or soundFile == "" then soundFile = subValue end
            if not unitToken or unitToken == "" then unitToken = "player" end

            local isRoleMatch = true
            if roleFilter and roleFilter ~= "" then
                local getRole = addonTable.GetPlayerRole
                local currentRole = getRole and getRole()
                if currentRole then
                    isRoleMatch = false
                    for role in string.gmatch(roleFilter, "[^,]+") do
                        if role == currentRole then
                            isRoleMatch = true
                            break
                        end
                    end
                end
            end

            local skipJingBao = IsJingBaoSoundDisabled() and IsJingBaoSoundEntry(soundFile)

            if isRoleMatch and not skipJingBao then
                local soundInfo = {
                    unitToken = unitToken,
                    spellID = tonumber(spellID),
                    soundFileName = addonTable.GetSoundFullPath(soundFile .. ".ogg"),
                    outputChannel = DiGuaTimelineAudioHelper.audioChannel,
                }

                for _, token in ipairs(GetUnitTokenList(unitToken)) do
                    soundInfo.unitToken = token
                    if not CanChangeAuraSoundRegistrations() then return true end
                    local ok, auraSoundID = pcall(C_UnitAuras.AddAuraSound, triggerEnum, soundInfo)
                    if ok and auraSoundID then
                        table.insert(registeredNormalAuraIDs, auraSoundID)
                    end
                end
            end
        end
    end

    local aborted = false
    for triggerEnum, list in pairs(triggers) do
        if list then
            for spellID, value in pairs(list) do
                if value and value ~= "" then
                    if RegisterAuraValue(triggerEnum, spellID, value) then
                        aborted = true
                        break
                    end
                end
            end
        end
        if aborted then break end
    end

    if aborted then
        return false
    end

    isNormalAuraRegistered = true
    return true
end

addonTable.NormalAura = {
    appliedList = {

        [1294557] = "JiSuJiangDi", 
        [1294569] = "YouBu:player:DAMAGER,TANK|QuSanMoFasmall:player:HEALER|QuSanMoFasmall:party:HEALER", 
        [1294845] = "NiBeiYiShang", 
        [1294934] = "JingBao", 
        [1294958] = "JingBao", 
        [1296069] = "YouBu", 
        [1297876] = "WuMaFenSan", 
        [1299189] = "alarmbeep", 
        [1300885] = "alarmbeep", 
        [1301231] = "JingBao", 
        [1301508] = "KuaiKaiJianShang", 
        [1305368] = "ZhongDu", 
        [1306232] = "JingBao", 
        [1306550] = "XiNaiDun", 
        [1306669] = "JingBao", 
        [1307531] = "JingBao", 
        [1307571] = "ZhongDu", 
        [1307915] = "alarmbeep", 
        [1308518] = "alarmbeep", 
        [1308865] = "JiHeFangQuan", 
        [1309416] = "JingBao", 
        [1309980] = "ZuZhou", 
        [1310974] = "ShangHaiJiangDi", 


        [458835]  = "JingBao", 
        [1222103] = "KuaiKaiJianShang", 
        [1222642] = "alarmbeep", 
        [1222692] = "KuaiKaiJianShang", 
        [1226031] = "JingBao", 
        [1227247] = "JingBao", 
        [1233398] = "LouDuan", 
        [1233535] = "TanKeYiShang", 
        [1234833] = "JingBao", 
        [1249621] = "YouBu", 
        [1249712] = "JingBao", 
        [1250023] = "NiBeiQiangHua", 
        [1250043] = "QuSanMoFa:party:HEALER|HuJiaJiangDi:player:TANK", 
        [1252406] = "alarmbeep", 
        [1263971] = "JingBao", 
        [1263983] = "MuBiaoShiNi", 
        [1267894] = "alarmbeep", 
        [1282892] = "YuanLiDaGuai", 
        [1283506] = "DaGuaiZhuiNi", 
        [1287450] = "XiaoGuaiDingNi", 
        [1289258] = "ZhongDu", 
        [1296967] = "JingBao", 
        [1298899] = "ShangHaiJiangDi", 
        [1298902] = "JingTongTiGao", 
        [1298903] = "QuanNengTiGao", 
        [1298933] = "alarmbeep", 
        [1299133] = "alarmbeep", 
        [1299210] = "JingBao", 
        [1299905] = "YiMiaoMuBiaoShiNi", 
        [1299913] = "alarmbeep", 
        [1300243] = "KuaiKaiJianShang", 
        [1300372] = "alarmbeep", 
        [1310026] = "JingBao", 
        [1310309] = "YiMiaoMuBiaoShiNi", 
        [1228127] = "JianRenFengBao:nameplate", 
        [1311730] = "JiSuJiangDi", 
        [1311778] = "KuaiKaiJianShang", 
        [1300248] = "ZhuanHuoXiaoGuai:nameplate:DAMAGER,TANK", 
        

        [473898]  = "NiBeiJianLiao", 
        [474234]  = "JingBao", 
        [474515]  = "ZhongDu", 
        [474545]  = "KuaiZhaoYanTi", 
        [474740]  = "KuaiKaiJianShang", 
        [1201554] = "NiBeiMeiHuo:player:HEALER,DAMAGER,TANK|QuSanMoFa:party:HEALER", 
        [1214352] = "QuanZhuLvTong", 
        [1214637] = "MuBiaoShiNi", 
        [1215985] = "JingBao", 
        [1216074] = "JingBao", 
        [1216300] = "LiuXue", 
        [1216529] = "NiBeiYiShang", 
        [1216571] = "KuaiKaiJianShang", 
        [1216590] = "ZhongDu:player:TANK|TanKeZhongDu:party:HEALER", 
        [1216954] = "JingBao", 
        [1217384] = "NiBeiYiShang", 
        [1217633] = "alarmbeep", 
        [1217973] = "ZuZhouDianNi", 
        [1218187] = "JiGuangZhuiNi", 
        [1218465] = "TiGongShiWu", 
        [1218466] = "DaSaoDiMian", 
        [1218467] = "HuoDeWeiZhuang", 
        [1218468] = "TiZouGuKe", 
        [1218508] = "HuoDeWeiZhuang", 
        [1223553] = "HuoDeZengYi", 
        [1223585] = "NiBeiQiangHua", 
        [1223613] = "JiSuTiGao", 
        [1224863] = "NiBeiQiangHua", 
        [1228198] = "alarmbeep", 
        [1253813] = "JingBao", 
        [1256736] = "ZhunBeiGanHuo", 
        [1257877] = "DaDuanXiaoGuai", 
        [1270638] = "HuoDeShuiJing", 
        [1294870] = "JingBao", 
        [1295035] = "LiuXue", 
        [1295427] = "alarmbeep", 
        [1295455] = "alarmbeep", 
        [1297682] = "KuaiKaiJianShang", 
        [1302010] = "AOE", 
        [1311136] = "LiuXue", 
        [1294824] = "ZhuYiDuoQuan:nameplate", 



        [1234802] = "JingBao", 
        [1235574] = "alarmbeep", 
        [1235828] = "JingBao", 
        [1235865] = "LiuXue", 
        [1236747] = "JiHeFangQuan", 
        [1237091] = "KuaiPao", 
        [1237267] = "LiuXue", 
        [1237858] = "JingBao", 
        [1238076] = "LiuXue", 
        [1238084] = "alarmbeep", 
        [1238294] = "MiHuo", 
        [1239825] = "MuBiaoShiNi", 
        [1239919] = "JingBao", 
        [1241058] = "LiuXue", 
        [1242135] = "LiuXue", 
        [1246751] = "JingBao", 
        [1246753] = "JingBao", 
        [1247052] = "NiBeiQiangHua", 
        [1247746] = "LiuXue", 
        [1250937] = "ZhongDu", 
        [1251345] = "JingBao", 
        [1257094] = "NiBeiYiShang", 
        [1259365] = "DingShen", 
        [1276586] = "KuaiKaiJianShang", 
        [1303039] = "alarmbeep", 
        [1237073] = "ShouLingQiangHua:boss", 

        
        [1297696] = "LouDuan:target", 
        [1234681] = "KuaiKaiJianShang", 
        [1234846] = "ZhongDu", 
        [1235125] = "KuaiKaiJianShang", 
        [1235405] = "JingBao", 
        [1235549] = "alarmbeep", 
        [1235829] = "alarmbeep", 
        [1235841] = "AnQuan", 
        [1236289] = "JingBao", 
        [1238439] = "LiuXue", 
        [1238687] = "AOE", 
        [1238801] = "ZuZhou", 
        [1239428] = "HuoDeDaoJu", 
        [1239860] = "WuMaFenSan", 
        [1240280] = "MeiYouDuoQuan", 
        [1241464] = "DingShen", 
        [1242869] = "BaMaFenSan", 
        [1243018] = "HunMi", 
        [1243078] = "NiBeiYiShang", 
        [1243273] = "alarmbeep", 
        [1246882] = "MuBiaoShiNi", 
        [1247233] = "YiMiaoTieBianFangShui", 
        [1247367] = "JingBao", 
        [1252825] = "JingBao", 
        [1255577] = "KuaiKaiJianShang", 
        [1261781] = "AnQuan", 
        [1262253] = "NiBeiYiShang", 
        [1263597] = "MeiYouJieQuan", 
        [1266193] = "AnQuan", 
        [1271545] = "QuanNengTiGao", 
        [1297701] = "JingBao", 
        [1297749] = "JingBao", 
        [1297792] = "ZhunBeiJiFei", 
        [1297796] = "HunMi", 
        [1297797] = "KuaiKaiJianShang", 
        [1309919] = "YouBu", 
        [1309964] = "JingBao", 
        [1311695] = "HuJiaJiangDi", 


        [264206]  = "alarmbeep", 
        [266923]  = "alarmbeep", 
        [267027]  = "ZhongDu", 
        [272655]  = "alarmbeep", 
        [1225638] = "HunMi", 
        [1263342] = "ChenMo", 
        [1288457] = "alarmbeep", 
        [1288885] = "ChenMo", 
        [1289109] = "YiMiaoMuBiaoShiNi", 
        [1289588] = "ZhuYiJiaoXia", 
        [1289589] = "JingBao", 
        [1289754] = "TieBianFangShui|[2]321.ogg", 
        [1291399] = "LiuXue", 
        [1291468] = "NiBeiYiShang", 
        [1291815] = "JingBao", 
        [1293048] = "alarmbeep", 
        [1293133] = "JingBao", 
        [1293307] = "MiHuo", 
        [1295635] = "alarmbeep", 
        [1296052] = "QuSanMoFa:party:HEALER|QuSanMoFa:player:HEALER|alarmbeep:player:DAMAGER", 
        [1297034] = "JingBao", 
        [1300227] = "DuoKaiDaQuan", 
        [1300666] = "BaMaFenSan", 
        [1300684] = "JingBao", 
        [1300714] = "NiBeiJianLiao", 
        [1300877] = "KuaiKaiJianShang", 
        [1302153] = "BaMaFenSan", 
        [1302158] = "KuaiKaiJianShang", 
        [1302618] = "KuaiKaiJianShang", 
        [1302826] = "KuaiKaiJianShang", 
        [1303446] = "KuaiKaiJianShang", 
        [1303486] = "KuaiKaiJianShang", 
        [1308100] = "alarmbeep", 
        [1308113] = "alarmbeep", 
        [1308148] = "ZhongDu", 
        [1308546] = "KuaiKaiJianShang", 
        [1308838] = "KuaiKaiJianShang", 

        [1297763]  = "JiNusmall:nameplate", 
        [265914]  = "JingBao", 
        [266191]  = "LiuXue", 
        [266231]  = "LiuXue", 
        [266238]  = "NiBeiYiShang", 
        [267273]  = "KuaiKaiJianShang", 
        [267618]  = "KuaiKaiJianShang", 
        [267626]  = "ShuaManXueLiang:party:HEALER|ShuaManXueLiang:player:HEALER", 
        [267702]  = "TeShuAnNiu", 
        [267763]  = "KuaiKaiJianShang", 
        [267874]  = "JingBao", 
        [269936]  = "XiaoGuaiDingNi", 
        [269972]  = "KuaiKaiJianShang", 
        [270003]  = "HunMi", 
        [270292]  = "JingBao", 
        [270492]  = "ZuZhouDianNi", 
        [270499]  = "YouBu", 
        [270927]  = "YiMiaoMuBiaoShiNi", 
        [270931]  = "JingBao", 
        [271555]  = "TeShuAnNiu", 
        [271564]  = "ZhongDu", 
        [272021]  = "NiBeiYiShang", 
        [274387]  = "alarmbeep", 
        [276031]  = "KongJu", 
        [1255856] = "JingTongJiangDi", 
        [1255857] = "JingTongJiangDi", 
        [1294815] = "YouBu", 
        [1297781] = "LiuXue", 
        [1297918] = "LiuXue", 
        [1298104] = "ZhongDu", 
        [1298304] = "ShiMaFenSan", 
        [1301851] = "LiuXue", 
        [1302028] = "HuJiaJiangDi", 
        [1302945] = "JingBao", 
        [1303267] = "KuaiKaiJianShang", 
        [1303399] = "JingBao", 
        [1303490] = "LiuXue", 
        [1306736] = "TieBianFangShui", 
        [1306763] = "ZhongDu", 
        [1311956] = "YiMiaoTieBianFangShui", 
        [1312569] = "KuaiKaiJianShang", 
        
    
        [373972]  = "DuoQuan:nameplate", 
        [372047]  = "alarmbeep", 
        [372820]  = "JingBao", 
        [372858]  = "KuaiKaiJianShang", 
        [372860]  = "KuaiKaiJianShang", 
        [372865]  = "YiMiaoMuBiaoShiNi", 
        [372963]  = "JingBao", 
        [373593]  = "CengShuGuoGao", 
        [373693]  = "QuSanMoFa:player:HEALER|QuSanMoFa:party:HEALER|WuMaFenSan:player:TANK,DAMAGER", 
        [381515]  = "NiBeiYiShang:player:TANK|QuSanTanKe:party:HEALER", 
        [381526]  = "JingBao", 
        [381862]  = "TieBianFangShui", 
        [384024]  = "JiSuJiangDi", 
        [384773]  = "JingBao", 
        [384823]  = "alarmbeep", 
        [385536]  = "KuaiKaiJianShang", 
        [392641]  = "KuaiKaiJianShang", 
        [395292]  = "alarmbeep", 
        [1305201] = "alarmbeep", 
        [1305225] = "NiBeiYiShang", 
        [1305234] = "alarmbeep", 
        [1307205] = "GeRenJianShang:player:DAMAGER,HEALER|alarmbeep:player:TANK", 
        [1307372] = "JingBao", 
        [1310361] = "alarmbeep", 
        [1310599] = "alarmbeep", 
        [392569]  = "HuanJingAOE:nameplate:HEALER", 
    },

    raidAppliedList = {
        [1285623] = "JingBao", 
        [1287434] = "TieBianQuSan", 
        [1288554] = "JingBao", 
        [1307939] = "alarmbeep", 
        [1293214] = "KaiShiLaRen", 
        [1300239] = "alarmbeep", 
        [1294933] = "QuanZhuShiTi", 
        [1292751] = "ZhunBeiNeiChang", 


        [1284947] = "KuaiKaiJianShang", 
        [1284491] = "alarmbeep", 
        [1288260] = "YiMiaoMuBiaoShiNi:player", 
        [1288297] = "TieBianFangShui", 
        [1284471] = "alarmbeep", 
        [1284210] = "JingBao", 
        [1296880] = "KaoJinDuiYou", 
        
        
        [1296025] = "YuanLiRenQun:player", 
        [1291918] = "alarmbeep", 
        [1286922] = "KuaiKaiJianShang", 
        [1295954] = "CaiHuoXiaoCeng", 
        [1295928] = "CaiBingXiaoCeng", 
        [1308853] = "LiuXue", 
        [1297625] = "ZhaDanDianNi", 
        [1299854] = "MarioJump", 
        [1297648] = "JingBao", 
        [1297649] = "JingBao", 
        [1297650] = "JingBao", 
        [1310500] = "JingBao", 
        [1296092] = "YiMiaoMuBiaoShiNi", 
        

        [1280935] = "NiBeiYiShang", 
        [1294994] = "ZhuYiJiaoXia", 
        [1295224] = "KaoJinDuiYou", 
        [1295380] = "alarmbeep", 
        [1295173] = "YiMiaoKuaiKaiJianShang", 
        

        [1297707] = "WuMaFenSan", 
        [1299899] = "WuMaFenSan", 
        [1277051] = "alarmbeep", 
        [1285425] = "XiaoXinJiFei", 
        [1285453] = "XiaoXinJiFei", 
        [1296667] = "JingBao", 
        [1287205] = "alarmbeep", 
        [1287083] = "ZhongDu", 
        [1305621] = "MuBiaoShiNi", 


        [1289192] = "KuaiKaiJianShang", 
        [1288484] = "alarmbeep", 
        [1294293] = "JingBao", 
        [1294921] = "JingBao", 
        [1292807] = "JingBao", 
        [1290809] = "TieBianFangShui", 
        [1290814] = "TieBianFangShui", 
        [1310096] = "alarmbeep", 
        [1309471] = "JingBao", 
        [1293979] = "SheXianDianNi", 
        [1291478] = "SheXianDianNi", 
        [1292552] = "JingBao", 
        [1306925] = "JingBao", 


        [1285911] = "XiaoGuaiDingNi", 
        [1286399] = "LouDuan", 
        [1285017] = "JingBao", 
        [1283290] = "JingBao", 
        [1286837] = "ZhuYiChiHun", 
        [1307425] = "KuaiPao", 
        [1283485] = "YiMiaoMuBiaoShiNi", 
        [1310881] = "PaoKaiRenQun", 
        [1286901] = "PaoKaiRenQun", 
        [1297445] = "NiBeiMeiHuo", 
        [1310744] = "alarmbeep", 
        [1301690] = "alarmbeep", 
        [1299838] = "alarmbeep", 
        [1306906] = "ZhongDu", 
        [1282419] = "alarmbeep|WuSiSanErYi", 
        [1310498] = "alarmbeep|WuSiSanErYi", 
        [1286912] = "YiMiaoKuaiKaiJianShang:nameplate", 

        

        [1311609] = "alarmbeep", 
        [1311600] = "alarmbeep", 
        [1300312] = "alarmbeep", 
        [1298417] = "alarmbeep", 
        [1295360] = "alarmbeep", 
        [1311611] = "LianXianDianNi", 
        [1312967] = "WuMaFenSan", 
        [1293046] = "YiMiaoMuBiaoShiNi", 
        [1292403] = "JingBao", 
        [1297338] = "JingBao", 
        [1298367] = "alarmbeep", 
        [1306119] = "HunMi", 
        [1296301] = "alarmbeep", 
        [1295995] = "JingBao", 
        [1305709] = "alarmbeep", 
        

        [1268562] = "ZhuYiXiaoShui", 
        [1313393] = "NiBeiDianMing", 
        [1258668] = "JingBao", 
        [1281393] = "alarmbeep", 
        [1282537] = "alarmbeep", 
        [1257654] = "JingBao", 
        [1258154] = "alarmbeep", 
        [1266340] = "alarmbeep", 
        [1258677] = "JingBao", 
        [1271458] = "ZhuYiXiaoShui", 
        [1281341] = "JingBao", 


        [1303406] = "MuBiaoShiNi", 
        [1304948] = "NiBeiYiShang", 
        [1302319] = "alarmbeep", 
        [1308674] = "alarmbeep", 
        [1304526] = "AnQuan", 
        [1305428] = "NiBeiQiangHua", 
        [1318467] = "QuanZhuXiaoQiu", 
        [1308873] = "JiHeFangQuan", 
        [1308875] = "alarmbeep", 
        [1304046] = "KongJu", 
        [1301110] = "JieDuanZhuanHuan", 
        [1303257] = "JingBao", 
        [1304045] = "TieBianQuSan", 
        [1302334] = "alarmbeep", 
    },

    appliedListCommon = {

        [1298887] = "JingBao", 


        [204018] = "PoZhouZhuFu", 
        [406789] = "YiDongShiFa", 
    },

    refreshedList = {
        [1311730] = "alarmbeep", 
        [1282892] = "alarmbeep", 
        [1238801] = "alarmbeep", 
        [272021]  = "alarmbeep", 
        [1219631] = "alarmbeep", 
        [1308875] = "alarmbeep", 
    },

    raidRefreshedList = {
        [1311609] = "alarmbeep", 
    },

    raidRemovedList = {
        [1311609] = "AnQuan", 
        [1286837] = "AnQuan", 
        [1281910] = "ZhuYiDuoBo", 
        [1281913] = "ZhuYiDuoBo", 
        [1295954] = "AnQuan", 
        [1295928] = "AnQuan", 
        [1218187] = "AnQuan", 
        [1313393] = "AnQuan", 
    },

    removedList = {
        [1310309] = "AnQuan", 
        [270927]  = "AnQuan", 
        [204018] = "PoZhouJieShu", 
    },

}

local function DoUnregisterNormalAuras()
    if not isNormalAuraRegistered then return true end
    if not (C_UnitAuras and C_UnitAuras.RemoveAuraSound) then return true end
    if not CanChangeAuraSoundRegistrations() then return false end

    for i = #registeredNormalAuraIDs, 1, -1 do
        local auraSoundID = registeredNormalAuraIDs[i]
        if not CanChangeAuraSoundRegistrations() then return false end
        pcall(C_UnitAuras.RemoveAuraSound, auraSoundID)
        table.remove(registeredNormalAuraIDs, i)
    end

    isNormalAuraRegistered = false
    return true
end


local pendingNormalAuraAction = nil   

local RegenFrame
local ExecuteNormalAuraAction
local ScheduleRetry

local RETRY_EVENTS = {
    "PLAYER_REGEN_ENABLED",   
    "ENCOUNTER_END",          
    "PLAYER_ENTERING_WORLD",  
    "ZONE_CHANGED_NEW_AREA",  
}

RegenFrame = CreateFrame("Frame")
RegenFrame:SetScript("OnEvent", function(self)
    if not pendingNormalAuraAction then
        for _, e in ipairs(RETRY_EVENTS) do self:UnregisterEvent(e) end
        return
    end
    local action = pendingNormalAuraAction
    pendingNormalAuraAction = nil
    ExecuteNormalAuraAction(action)
    if not pendingNormalAuraAction then
        for _, e in ipairs(RETRY_EVENTS) do self:UnregisterEvent(e) end
    end
end)

ScheduleRetry = function()
    for _, e in ipairs(RETRY_EVENTS) do RegenFrame:RegisterEvent(e) end
end

ExecuteNormalAuraAction = function(action)
    if action == "register" then
        if not DoRegisterNormalAuras() then
            pendingNormalAuraAction = "register"
            ScheduleRetry()
        end
    elseif action == "unregister" then
        if not DoUnregisterNormalAuras() then
            pendingNormalAuraAction = "unregister"
            ScheduleRetry()
        end
    elseif action == "reload" then
        if not DoUnregisterNormalAuras() then
            pendingNormalAuraAction = "reload"
            ScheduleRetry()
        elseif not DoRegisterNormalAuras() then
            pendingNormalAuraAction = "register"
            ScheduleRetry()
        end
    end
end

local function RunNormalAuraAction(action)
    if not CanChangeAuraSoundRegistrations() then
        pendingNormalAuraAction = action
        ScheduleRetry()
        return
    end
    ExecuteNormalAuraAction(action)
end

addonTable.RegisterNormalAuras   = function() RunNormalAuraAction("register") end
addonTable.UnregisterNormalAuras = function() RunNormalAuraAction("unregister") end
addonTable.ReloadNormalAuras     = function() RunNormalAuraAction("reload") end


local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        local versionStr = GetBuildInfo()
        local major, minor = strsplit(".", versionStr)
        major, minor = tonumber(major) or 0, tonumber(minor) or 0

        if major > 12 or (major == 12 and minor >= 1) then
            C_Timer.After(0.5, function()
                RunNormalAuraAction("register")
            end)
        end

        self:UnregisterEvent("PLAYER_LOGIN")

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        C_Timer.After(1, function()
            RunNormalAuraAction("reload")
        end)

    end
end)
