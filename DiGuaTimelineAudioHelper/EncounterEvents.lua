local addonName, addonTable = ...
addonTable.EventSoundData = {

    [177] = { {"ZhunBeiCaiQuan.ogg", 1} }, 
    [173] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}}, {"WuMiaoHouAOE.ogg", 2} }, 
    [174] = { {"DuoKaiChongFeng.ogg", 1} }, 

    [179] = { {"ZhunBeiAOE.ogg", 1} }, 
    [180] = { {"MuBiaoShiNi.ogg", 0} }, 
    [178] = { {"XiaoXinJiTui.ogg", 1} }, 
    
    [181] = { {"ZhuYiDianMing.ogg", 1}}, 
    [182] = { {"WuMiaoZhuYiDuoQuan.ogg", 2} }, 
    [184] = { {"ZhunBeiAOE.ogg", 1}, {"WuMiaoHouAOE.ogg", 2} }, 
    [188] = { {"JieDuanZhuanHuan.ogg", 1} }, 
    [115] = { {"TanKeChengShang.ogg", 1, {TANK = true, HEALER = true}} }, 
    [183] = { {"ZhuYiTouQian.ogg", 1} }, 

    [192] = { {"ZhunBeiChiQiu.ogg", 1} }, 
    [191] = { {"MiaoZhunXiaoGuai.ogg", 0} }, 
    [189] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [190] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}}, {"ZhunBeiDunFanSanErYiDunFan.ogg", 2, {SPEC = 73}} }, 

    [202] = { {"DuoKaiDaQuan.ogg", 1} }, 
    [122] = { {"DuoKaiTouQian.ogg", 1} }, 
    [120] = { {"DaDuanXiaoGuai.ogg", 1, {TANK = true, DAMAGER = true}} }, 

    [124] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [127] = { {"AOE.ogg", 1}, {"WuMiaoHouAOE.ogg", 2} }, 
    [193] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}}, {"ZhunBeiDunFanSanErYiDunFan.ogg", 2, {SPEC = 73}} }, 

    [30] = { {"TanKeTouQian.ogg", 1} }, 
    [32] = { {"ZhunBeiYiShang.ogg", 1} }, 
    [752] = { {"BaMaFenSan.ogg", 1} }, 

    [37] = { {"JiHeFenSan.ogg", 1} }, 
    [38] = { {"ZhaoHuanXiaoGuai.ogg", 1} }, 
    [207] = { {"ZhunBeiDianMen.ogg", 1} }, 

    [86] = { {"ZhuYiCaiQuan.ogg", 1} }, 
    [87] = { {"DuoKaiTouQian.ogg", 1} }, 
    [88] = { {"ZhunBeiAOE.ogg", 1} }, 

    [67] = { {"QuSanMoFa.ogg", 1, {HEALER = true}}, {"ZhuYiDianMing.ogg", 1, {DAMAGER = true}}, {"WuMiaoHouDianMing.ogg", 2, {DAMAGER = true, HEALER = true}} }, 
    [70] = { {"KaoJinZhongChang.ogg", 1} }, 
    [68] = { {"ZhuYiDuoFeng.ogg", 1}, {"JiHeFangFeng.ogg", 2} }, 
    [69] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 

    [92] = { {"KuaiZhaoYanTi.ogg", 1} }, 
    [90] = { {"BaMaFenSan.ogg", 1} }, 
    [91] = { {"ZuDangLingHun.ogg", 0} }, 

    [39] = { {"TanKeJiTui.ogg", 1, {TANK = true, HEALER = true}}, {"ZhunBeiDunFanSanErYiDunFan.ogg", 2, {SPEC = 73}} }, 
    [558] = { {"SheXianDianNi.ogg", 0} }, 
    [41] = { {"ZhunBeiDuoQiu.ogg", 1} }, 

    [297] = { {"ZhunBeiAOE.ogg", 1} }, 
    [46] = { {"ZhuanHuoDaGuai.ogg", 0} }, 
    [47] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [54] = { {"DuoKaiTouQian.ogg", 1} }, 
    [55] = { {"ZhuYiDuoQuan.ogg", 1} }, 

    [56] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [57] = { {"WuMaFenSan.ogg", 1} }, 
    [58] = { {"ZhuYiBaoZhu.ogg", 1} }, 
    [171] = { {"DuoKaiTouQian.ogg", 1} }, 
    [961] = { {"TanKeTouQian.ogg", 1} }, 

    [795] = { {"ZhunBeiPoDun.ogg", 2}, {"HuDunKuaiDa.ogg", 1} }, 
    [796] = { {"ZhunBeiAOE.ogg", 1} }, 
    [797] = {
        {"ZhunBeiDianMing.ogg", 1, {NOT_CLASS = "WARRIOR"}},
        {"ZhunBeiDunFanSanErYiDunFan.ogg", 2, {CLASS = "WARRIOR"}},
        {"WuMiaoHouDianMing.ogg", 2, {NOT_CLASS = "WARRIOR"}},
    },
    [798] = { {"DuoKaiTouQian.ogg", 1} }, 
    [899] = { {"ZhunBeiAOE.ogg", 1} }, 
    [901] = { {"TanKeDaiWei.ogg", 0, {TANK = true}} }, 


    [813] = { 
        {"ZhunBeiAOE.ogg", 1, {NOT_CLASS = "WARRIOR"}},
        {"FaShuFanShe.ogg", 1, {CLASS = "WARRIOR"}},
    },
    
    [814] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [815] = { {"DuoKaiChongFengSiDianLiuMiaoDuoKaiTouQian.ogg", 1} }, 
    [816] = { {"ZhunBeiLaXian.ogg", 1} }, 
    [818] = { {"JieDuanZhuanHuan.ogg", 1} }, 
    [939] = { {"DaDuanXiaoGuai.ogg", 1, {TANK = true, DAMAGER = true}} }, 

    [821] = { {"ZhuYiXiaoCeng.ogg", 1} }, 
    [822] = { {"ZhuYiDangXian.ogg", 1} }, 
    [823] = { {"ZhuYiTouQian.ogg", 1} }, 
    [824] = { {"WuMiaoHouTanKeJianCiSanErYi.ogg", 2, {TANK = true, HEALER = true}}, {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    
    [866] = { {"ZhunBeiAOESanMiaoZhuYiJiaoXia.ogg", 1} }, 
    [867] = { {"ZhuYiDianMing.ogg", 1} }, 
    [868] = { {"HuDunKuaiDa.ogg", 1} }, 
    [869] = { {"ZhaoHuanXiaoGuai.ogg", 0} }, 

    [882] = { {"ZhunBeiDaGuai.ogg", 1} }, 
    [883] = { {"DuoKaiTouQian.ogg", 1}, {"YinTouQian.ogg", 2}}, 
    [884] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 

    [885] = { {"ZhunBeiChenMo.ogg", 1} }, 
    [887] = { {"ZhunBeiChuiFeng.ogg", 1} }, 
    [889] = { {"ZhunBeiDianMing.ogg", 1} }, 
    [890] = { {"DuoKaiTouQian.ogg", 1} }, 
    [894] = { {"ZhunBeiDianMing.ogg", 1} }, 

    [689] = { {"FenTanShangHaiSanErYiDuoKaiDaQuan.ogg", 1} }, 
    [690] = { {"ShouLingQiangHua.ogg", 1, {TANK = true, HEALER = true}} }, 
    [691] = { {"ZhunBeiDianMing.ogg", 1} }, 
    [692] = { {"XiaoXinJiTui.ogg", 1}, {"LingDianWuMiaoSanErYi.ogg", 0} }, 

    [701] = { {"ZhuYiDuoBi.ogg", 0} }, 
    [702] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [703] = { {"ZhuYiDianMing.ogg", 1} }, 
    [704] = { {"ZhunBeiDaGuai.ogg", 1} }, 
    [705] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}}, {"ZhunBeiDunFanSanErYiDunFan.ogg", 2, {SPEC = 73}} }, 
    [706] = { {"XiaoXinJiTuiSanMiaoZhuYiDuoQuan.ogg", 1} }, 

    [697] = { {"ZhunBeiAOE.ogg", 1}, {"WuMiaoHouAOE.ogg", 2} }, 
    [698] = { {"ZhuYiDangXian.ogg", 1} }, 

    [827] = { {"ZhiLiaoBoss.ogg", 1} }, 
    [828] = { {"JieDuanZhuanHuan.ogg", 1} }, 

    [891] = { {"WuMiaoHouTanKeJianCiSanErYi.ogg", 2, {TANK = true}}, {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [892] = { {"ZhunBeiAOE.ogg", 1} }, 
    [893] = { {"ZhuanHuoXiaoGuai.ogg", 1} }, 

    [878] = { {"ZhuYiDianMing.ogg", 1} }, 
    [879] = { {"ZhunBeiJiuRen.ogg", 1} }, 
    [880] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [973] = { {"ZhunBeiAOE.ogg", 1} }, 
    
    [870] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [871] = { {"ZhunBeiLiuXue.ogg", 1, {HEALER = true}} }, 
    [872] = { {"FenTanShangHai.ogg", 0} }, 
    [873] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [875] = { {"DaDuanBoss.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [876] = { {"ZhuanHuoTuTeng.ogg", 1} }, 

    [831] = { {"MuBiaoShiNi.ogg", 0} }, 
    [832] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [833] = { {"ZhunBeiAOE.ogg", 1} }, 
    [834] = { {"WuMiaoDuoKaiTouQian.ogg", 2} }, 
    [835] = { {"DaDuanDaGuai.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [836] = { {"BaMaFenSan.ogg", 0} }, 
    [837] = { {"TanKeLiuXue.ogg", 1, {TANK = true, HEALER = true}} }, 



    [937] = { {"ShouLingKuangBao.ogg", 1} }, 
    [633] = { {"ShouLingKuangBao.ogg", 1} }, 

    [978] = { {"DuoKaiTouQian.ogg", 1} }, 
    [979] = { {"QuSanMoFa.ogg", 1, {HEALER = true}} }, 
    [980] = { {"TanKeJianCi.ogg", 1, {TANK = true}} }, 
    [981] = { {"DaDuanBoss.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [982] = { {"ZhunBeiDuoBo.ogg", 1} }, 
    [983] = { {"DuoKaiTouQian.ogg", 1} }, 
    [984] = { {"QuSanMoFa.ogg", 1, {HEALER = true}} }, 
    [985] = { {"TanKeJianCi.ogg", 1, {TANK = true}} }, 
    [986] = { {"DaDuanBoss.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [987] = { {"ZhunBeiDuoBo.ogg", 1} }, 

}

addonTable.RaidEventSoundData = {
    [675] = { {"TieBianFangShui.ogg", 0} }, 
    [676] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [695] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [710] = { {"TanKeTouQian.ogg", 1} }, 
    [804] = { {"ZhunBeiChenMo.ogg", 1} }, 
    [865] = { {"FenTanShangHai.ogg", 1} }, 

    [637] = { {"ZhunBeiDaGuai.ogg", 1} }, 
    [638] = { {"ZhunBeiCaiQuan.ogg", 1, {HEALER = true, DAMAGER = true}} }, 
    [639] = { {"TanKeJianCi.ogg", 1, {TANK = true}} }, 
    [640] = { {"TanKeJianCi.ogg", 1, {TANK = true}} }, 
    [641] = { {"ZhunBeiQuSan.ogg", 1, {HEALER = true}} }, 
    [643] = { {"HeBingXingZuo.ogg", 0}, {"QuanTuanFenSan.ogg", 2} }, 
    [668] = { {"ShouLingKuangBao.ogg", 1} }, 
    [673] = { {"FenTanShangHai.ogg", 1}, {"WuMiaoHouFenTanShangHai.ogg", 2} }, 
    [788] = { {"ZhuYiFenSan.ogg", 1} }, 

    [721] = { {"ZhunBeiAOE.ogg", 0} }, 
    [725] = { {"FenTanShangHai.ogg", 1} }, 
    [726] = { {"DuoBiGuiKe.ogg", 1} }, 
    [729] = { {"LiuMiaoDuoKaiMoGu.ogg", 1} }, 
    [768] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [776] = { {"BaMaFenSan.ogg", 1} }, 
    [777] = { {"BaMaFenSan.ogg", 1} }, 
    [781] = { {"WuMiaoHouDianMing.ogg", 2} }, 
    [783] = { {"JieDuanZhuanHuan.ogg", 1} }, 

    [754] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [755] = { {"ZhuYiDianMing.ogg", 1, {HEALER = true}} }, 
    [756] = { {"ZhunBeiJieQuan.ogg", 1} }, 
    [757] = { {"ZhuYiFenSan.ogg", 1, {HEALER = true, DAMAGER = true}} }, 
    [759] = { {"ZhunBeiAOE.ogg", 1} }, 

    [653] = { {"ZhunBeiDianMing.ogg", 1}, {"KuaiZhaoGuangZhu.ogg", 0} }, 
    [664] = { {"TanKeLianJi.ogg", 1} }, 
    [665] = { {"KaoJinZhongChang.ogg", 2}, {"YiShangJieDuan.ogg", 1} }, 
    [863] = { {"ShouLingKuangBao.ogg", 0} }, 

    [711] = { {"TanKeJianCi.ogg", 0, {TANK = true}}, {"ZhuYiDuoQuan.ogg", 1, {HEALER = true, DAMAGER = true}} }, 
    [739] = { {"TanKeJieQuan.ogg", 1, {TANK = true}} }, 
    [740] = { {"ZhunBeiTuXi.ogg", 1} }, 
    [743] = { {"ZhunBeiDianMing.ogg", 1} }, 
    [744] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [751] = { {"FenTanShangHai.ogg", 1}, {"WuMiaoHouFenTanShangHai.ogg", 2} }, 
    [897] = { {"SanMiaoZhuYiDuoQuan.ogg", 1} }, 
    [900] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [995] = { {"WuMiaoJieDuanZhuanHuan.ogg", 2} }, 

    [667] = { {"XiaoGuaiDingNi.ogg", 0} }, 
    [677] = { {"WuMiaoHouAOE.ogg", 2, {HEALER = true}} }, 
    [678] = { {"FenTanShangHai.ogg", 1}, {"WuMiaoHouFenTanShangHai.ogg", 2}}, 
    [679] = { {"ZhunBeiZhongDu.ogg", 1, {HEALER = true}} }, 
    [680] = { {"ZhuYiDuoQuan.ogg", 1, {HEALER = true, DAMAGER = true}} }, 
    [682] = { {"HuDunKuaiDa.ogg", 1}, {"ZhunBeiPoDun.ogg", 2} }, 
    [684] = { {"ZhuYiDianMing.ogg", 1, {HEALER = true, DAMAGER = true}} }, 
    [685] = { {"XinKongDianNi.ogg", 0}, {"ZhunBeiXinKong.ogg", 1}, {"WuMiaoHouXinKong.ogg", 2} }, 
    [686] = { {"TanKeTouQian.ogg", 1}, {"WuMiaoHouTanKeJianCiSanErYi.ogg", 2, {TANK = true}} }, 
    [687] = { {"ZhuanHuoDaGuai.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [794] = { {"WuMiaoHouAOE.ogg", 2, {HEALER = true}} }, 
    [803] = { {"FenTanShangHai.ogg", 1}, {"WuMiaoHouFenTanShangHai.ogg", 2} }, 
    [811] = { {"TanKeTouQian.ogg", 1}, {"WuMiaoHouTanKeJianCiSanErYi.ogg", 2, {TANK = true}} }, 
    [812] = { {"KaiShiYunQiu.ogg", 0, {HEALER = true, DAMAGER = true}} }, 
    [898] = { {"TanKeTouQian.ogg", 1}, {"WuMiaoHouTanKeJianCiSanErYi.ogg", 2, {TANK = true}} }, 

    [799] = { {"WeiBaChuXian.ogg", 1, {TANK = true, DAMAGER = true}} }, 
    [699] = { {"TanKeJianCi.ogg", 1, {TANK = true, HEALER = true}} }, 
    [807] = { {"FenTanShangHai.ogg", 1} }, 
    [912] = { {"DuoKaiDaQuan.ogg", 1}, {"WuMiaoHouAOE.ogg", 2, {HEALER = true}} }, 
    [719] = { {"ZhunBeiDuoBo.ogg", 1} }, 
    [825] = { {"ZhuYiDuoQuan.ogg", 1} }, 
    [700] = { {"ZhunBeiYiShang.ogg", 1}, {"YiShangJieDuan.ogg", 0} }, 
    [800] = { {"ZhunBeiXiQiu.ogg", 1} }, 
    [826] = { {"ChangDiQieHuan.ogg", 1} }, 
    [810] = { {"ShouLingKuangBao.ogg", 1} }, 
    [746] = { {"ShouLingKuangBao.ogg", 1} }, 
    [806] = { {"TanKeJianCi.ogg", 1, {TANK = true}} }, 
    [949] = { {"ChangDiQieHuan.ogg", 2} }, 
    

    [366] = { {"ZhuYiXiaoShui.ogg", 1, {TANK = true}} }, 
    [367] = { {"ZhuanHuoXiaoGuai.ogg", 0} }, 
    [369] = { {"KuaiZhaoQueKou.ogg", 1} }, 
    [370] = { {"ZhunBeiAOE.ogg", 1} }, 
    [745] = { {"ShouLingKuangBao.ogg", 1} }, 
    [976] = { {"ZhuYiDianMing.ogg", 1}, {"WuMiaoHouDianMing.ogg", 2} }, 



    [858] = { {"TanKeChengShang.ogg", 1} }, 
    [859] = { {"ZhunBeiXiaoGuai.ogg", 1} }, 
    [860] = { {"JieDuanZhuanHuan.ogg", 1} }, 
    [861] = { {"ZhunBeiChiQiu.ogg", 1} }, 
    [862] = { {"ZhuYiJiaoXia.ogg", 1} }, 
    [903] = { {"ZhunBeiDianMing.ogg", 2} }, 
    [951] = { {"JieDuanZhuanHuan.ogg", 1} }, 
    [1002] = { {"TanKeChengShang.ogg", 1} }, 
    [1003] = { {"ShouLingKuangBao.ogg", 1} }, 


}

addonTable.PersistentEventSoundData = {
    [474] = { {"KongDuanXiaoGuai.ogg", 0} }, 
    [476] = { {"ShouLingJiHuo.ogg", 0} }, 
}

addonTable.EventSoundDifficultyFilter = {
    [804] = { [16] = true }, 
}

local frame = CreateFrame("Frame")

function addonTable.ClearTimelineSounds(dataTable)
    if not dataTable then return end
    for eventID, configs in pairs(dataTable) do
        for _, config in ipairs(configs) do
            local triggerType = config[2]
            C_EncounterEvents.SetEventSound(eventID, triggerType, nil)
        end
    end
end

local function MatchClassCfg(cfg, classFile)
    if cfg == nil then return nil end
    if type(cfg) == "string" then return cfg == classFile end
    if type(cfg) == "table" then
        if cfg[classFile] ~= nil then return cfg[classFile] == true end
        for _, v in ipairs(cfg) do
            if v == classFile then return true end
        end
        return false
    end
    return false
end

function addonTable.registerTable(dataTable)
    if not dataTable then return end
    
    local currentRole = addonTable.GetPlayerRole()
    local currentSpecID = addonTable.GetPlayerSpecID()
    local currentClass = UnitClassBase("player")
    local diffFilter = addonTable.EventSoundDifficultyFilter
    
    for eventID, configs in pairs(dataTable) do
        local diffAllowed = true
        local diffCfg = diffFilter and diffFilter[eventID]
        if diffCfg then
            local _, _, difficultyID = GetInstanceInfo()
            diffAllowed = diffCfg[difficultyID] == true
        end

        for _, config in ipairs(configs) do
            local fileName = config[1]
            local triggerType = config[2]
            local roleConfig = config[3]
            
            local isMatch = false
            local specOK = true  
            local classOK = true 
            
            if roleConfig == nil then
                isMatch = true
            elseif type(roleConfig) == "table" then
                local specCfg = roleConfig.SPEC
                if specCfg ~= nil then
                    if type(specCfg) == "table" then
                        specOK = specCfg[currentSpecID] == true
                    else
                        specOK = (currentSpecID == specCfg)
                    end
                end

                local classCfg = roleConfig.CLASS
                if classCfg ~= nil and MatchClassCfg(classCfg, currentClass) ~= true then
                    classOK = false
                end
                local notClassCfg = roleConfig.NOT_CLASS
                if notClassCfg ~= nil and MatchClassCfg(notClassCfg, currentClass) == true then
                    classOK = false
                end

                local hasRoleKey = (roleConfig.TANK ~= nil) or (roleConfig.HEALER ~= nil) or (roleConfig.DAMAGER ~= nil)
                local hasOtherKey = (specCfg ~= nil) or (classCfg ~= nil) or (notClassCfg ~= nil)
                if hasRoleKey then
                    if roleConfig[currentRole] then
                        isMatch = true
                    end
                elseif hasOtherKey then
                    isMatch = true
                end
            elseif type(roleConfig) == "string" then
                if roleConfig == currentRole then
                    isMatch = true
                end
            end

            if isMatch and (not specOK or not classOK) then
                isMatch = false
            end

            if isMatch and fileName and triggerType and diffAllowed then
                C_EncounterEvents.SetEventSound(eventID, triggerType, {
                    file = addonTable.GetSoundFullPath(fileName),
                    channel = DiGuaTimelineAudioHelper.audioChannel,
                    volume = 1
                })
            end
        end
    end
end

function addonTable.ClearAllTimelineSounds()
    addonTable.ClearTimelineSounds(addonTable.EventSoundData)
    addonTable.ClearTimelineSounds(addonTable.RaidEventSoundData)
end

function addonTable.RegisterPersistentTimelineSounds()
    addonTable.ClearTimelineSounds(addonTable.PersistentEventSoundData)
    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.bossVoiceEnabled) then return end
    addonTable.registerTable(addonTable.PersistentEventSoundData)
end

function addonTable.RegisterAllTimelineSounds()
    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.bossVoiceEnabled) then return end
    addonTable.registerTable(addonTable.EventSoundData)
    if not DiGuaTimelineAudioHelper.raidVoiceDisabled then
        addonTable.registerTable(addonTable.RaidEventSoundData)
    end
end


local REGISTER_DELAY = 0.5    
local currentEncounterID = 0  

local function ShouldRegisterForEncounter(encounterID)
    return true
end

function addonTable.RegisterTimelineSoundsForEncounter(encounterID)
    addonTable.ClearAllTimelineSounds()
    if not ShouldRegisterForEncounter(encounterID) then return end
    addonTable.RegisterAllTimelineSounds()
end

local reloadPending = false
local reloadFrame = CreateFrame("Frame")
reloadFrame:SetScript("OnEvent", function(self, event)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if reloadPending then
        reloadPending = false
        addonTable.ReloadTimelineSounds()
    end
end)

function addonTable.ReloadTimelineSounds()
    if InCombatLockdown() then
        reloadPending = true
        reloadFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    reloadPending = false
    addonTable.RegisterPersistentTimelineSounds()
    addonTable.RegisterTimelineSoundsForEncounter(currentEncounterID)
end

frame:RegisterEvent("ENCOUNTER_START")
frame:RegisterEvent("ENCOUNTER_END")
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event, encounterID)
    if event == "ENCOUNTER_START" then
        currentEncounterID = encounterID or 0
        C_Timer.After(REGISTER_DELAY, function()
            if currentEncounterID == (encounterID or 0) then
                addonTable.RegisterTimelineSoundsForEncounter(encounterID)
            end
        end)

    elseif event == "ENCOUNTER_END" then
        currentEncounterID = 0

    elseif event == "PLAYER_LOGIN" then
        C_Timer.After(REGISTER_DELAY, function()
            addonTable.RegisterPersistentTimelineSounds()
            if UnitExists("boss1") then
                addonTable.RegisterTimelineSoundsForEncounter(currentEncounterID)
            end
        end)
    end
end)