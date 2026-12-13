BuildEnv(...)

-- 被标记玩家提醒：队伍里有名单上的人时只在本机提醒，不发聊天频道。
-- 每行是“区域,项目ID,角色GUID后缀,通缉等级,备注”。项目ID等于当前WOW_PROJECT_ID才生效（1是正式服）；
-- GUID后缀是Player-服务器-后面那段十六进制，改名转服都不变，比名字可靠；通缉等级小于3才提醒。
-- 数据从NGA风纪区封神榜帖（tid=26097056）抽取，跟原有条目合并去重，只留国服正式服。
-- 备注只留警告类型，举报人、审核人、曾用名都去掉了，对提醒没用，也免得牵扯第三方姓名。
MarkedPlayers = {}

local roster = {
    "CN,1,01CA505E,0,致命妖妖-主宰之剑",
    "CN,1,0294C311,1,Hasanmage-无尽之海/@nickname:哈三",
    "CN,1,02B002E4,1,沐春丰-无尽之海/无故跳车/@nga-tid:26739424",
    "CN,1,02B27CE3,1,Hasandruid-无尽之海/@nickname:哈三",
    "CN,1,03EF9D45,1,Bigtailwolf-燃烧之刃/@nickname:大土亢",
    "CN,1,03F5F27F,1,尛萨丶-燃烧之刃/模仿黑社会/@nga-tid:28532819",
    "CN,1,03F7C7E3,1,亢土大-燃烧之刃/@nickname:大土亢",
    "CN,1,03F98190,1,黑暗大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,040BB0E3,1,小悦-凤凰之神/@nickname:大土亢",
    "CN,1,04127CA6,1,酷酷万人迷-凤凰之神/@nickname:大土亢",
    "CN,1,0415F526,0,马可波洛-凤凰之神/@nickname:大土亢",
    "CN,1,04163525,1,大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,042A0A8D,1,浮现丶-凤凰之神/故意引怪/@nga-tid:26223668",
    "CN,1,042CA3DC,0,无法传递-凤凰之神/@nickname:大土亢",
    "CN,1,042DE12A,0,Kayn-烈焰峰",
    "CN,1,04364940,1,亢之哀伤-燃烧之刃/@nickname:大土亢",
    "CN,1,044BC116,1,可爱攻强卷轴-凤凰之神/转嫁矛盾/@nga-tid:28250885",
    "CN,1,044DE512,1,雨落丶忧殇-燃烧之刃/无故跳车/@nga-tid:28504146",
    "CN,1,04578715,2,丨怪盗基德丨-狂热之刃/报复秒退/@nga-tid:32103838",
    "CN,1,0457B352,1,Leego-布兰卡德/模仿黑社会/@nga-tid:28532819",
    "CN,1,045BB8BA,0,卡奈-凤凰之神/@nickname:大土亢",
    "CN,1,045E39E9,0,你打不到我-伊森利恩/@nickname:打哥",
    "CN,1,0462C1FD,0,超级大土亢-布兰卡德/模仿大土亢",
    "CN,1,04653CBD,0,扯花花-凤凰之神/模仿大土亢",
    "CN,1,04653F20,1,风姚-凤凰之神/@nickname:大土亢",
    "CN,1,046ADC96,0,闪闪咖喱棒-凤凰之神/@nickname:大土亢",
    "CN,1,047AB777,0,我打不到你-伊森利恩/@nickname:打哥",
    "CN,1,04B703C2,1,冰风灬-希尔瓦娜斯/@nga-tid:26713652",
    "CN,1,04BF2CAD,1,无敌大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,04D7286E,1,Yy-破碎岭/无故跳车/@nga-tid:31831678",
    "CN,1,04D81C83,0,千奇百变怪-凤凰之神/@nickname:大土亢",
    "CN,1,04E478D7,1,怪化猫-凤凰之神/@nickname:大土亢",
    "CN,1,04F1FBD7,1,火焰面包機-凤凰之神/@nickname:大土亢",
    "CN,1,04F40222,0,狙神大土亢-凤凰之神/@nickname:大土亢",
    "CN,1,04F4CC78,0,纯纯爱你-巨龙之吼",
    "CN,1,04F59AE5,0,凤凰之神/狐人/牧师/@nickname:大土亢/@warn:频繁更名幻化伪装/熊貓饲养员",
    "CN,1,0502238E,1,超级大土亢-凤凰之神/@nickname:大土亢",
    "CN,1,05075B5C,1,潘先森-凤凰之神/无故跳车/@nga-tid:26979932",
    "CN,1,0512178F,0,熊牧灬-凤凰之神/@nickname:大土亢/@battle-tag:熊灬玖#5260",
    "CN,1,05141060,1,笨拙的爱慕者-凤凰之神/模仿大土亢",
    "CN,1,05183CC6,2,香草味的风-凤凰之神/无故跳车/@nga-tid:29897126",
    "CN,1,052F53AE,0,NGA风纪区标记:大土亢",
    "CN,1,0541F0B4,1,变形大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,05463B37,1,神圣大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,05509AFC,1,橘右-燃烧之刃/@nickname:大土亢",
    "CN,1,055B4C32,1,子不语怪乱德-血色十字军/@nga-tid:26511465",
    "CN,1,055BEBED,1,我是真的厉害-格瑞姆巴托",
    "CN,1,056081F0,0,燃烧之刃/血精灵/恶魔猎手/斗鱼8215741/@nickname:周雨杰/@warn:频繁更名/张博为",
    "CN,1,0564FB96,0,超级大土亢-燃烧之刃/@nickname:大土亢",
    "CN,1,0567B34D,0,凤凰之神/狐人/法师/@nickname:大土亢/@warn:频繁更名/狐火火",
    "CN,1,05689799,1,乄訫瞳-萨尔/无故跳车/@nga-tid:28197522",
    "CN,1,057747E4,1,小熊猫酱-燃烧之刃/模仿哈三/@nga-tid:28219977",
    "CN,1,058787CD,1,小白酱-血色十字军/@nga-tid:28357086",
    "CN,1,05E1532E,0,笨拙的爱慕者-死亡之翼/@nickname:大土亢",
    "CN,1,0634EC61,2,灬国境天感灬-白银之手/报复秒退/@nga-tid:28996341",
    "CN,1,0644925A,1,playerxmq-白银之手/@nga-tid:27957586",
    "CN,1,064E29FC,0,血玫瑰辛西娅-安苏",
    "CN,1,077A5825,2,放电的托尼-安苏/心态差/@nga-tid:29718138",
    "CN,1,0BDA2016,1,菜虚鲲-影之哀伤/经济纠纷/@nga-tid:26349543",
    "CN,1,0E40071B,1,小仙女爱晚睡-克尔苏加德/仙女/@nga-tid:27892682",
}

-- 加载时解析一遍：entries是整张名单，给名单窗看，一行不少；
-- wantedByGUID只收区域、项目、等级都对得上的，查人时只查它。GUID后缀只在同一个区域里不重复，别的区域的客户端不能拿来对。
local wantedByGUID = {}
local entries = {}

-- 备注开头是“名字-服务器”或只有“服务器”，后面跟/分开的说明；认不出来的两样都留空。
local function ParseRemark(remark)
    local name, realm = remark:match('^([^/]+)%-([^/]+)')
    if name and realm then
        return name, realm
    end
    local first = remark:match('^([^/]+)')
    if first and not first:find(':', 1, true) then
        return nil, first
    end
    return nil, nil
end

do
    local region, projectID = GetCurrentRegionName(), WOW_PROJECT_ID
    for _, line in ipairs(roster) do
        local lineRegion, lineProject, guidSuffix, wantedLevel, remark = line:match('^([^,]*),([^,]*),([^,]*),([^,]*),(.*)$')
        if guidSuffix then
            local name, realm = ParseRemark(remark)
            entries[#entries + 1] = { id = guidSuffix, name = name, realm = realm }
            if lineRegion == region and tonumber(lineProject) == projectID and tonumber(wantedLevel) < 3 then
                wantedByGUID[guidSuffix] = remark
            end
        end
    end
end

function MarkedPlayers:GetList()
    return entries
end

function MarkedPlayers:IsEnabled()
    -- 非国服/非正式服客户端整项不显示，也不参与过滤。
    return GetCurrentRegionName() == 'CN' and WOW_PROJECT_ID == 1 and Profile:GetExtra('NGA_MARKED_PLAYERS') ~= false
end

-- 本次上线已经提醒过的，免得每次队伍变动都刷一遍。
local notified = {}

local function CheckGroupMembers()
    if not MarkedPlayers:IsEnabled() then
        return
    end
    local prefix = IsInRaid() and 'raid' or 'party'
    local count = GetNumGroupMembers()
    if not count or count < 1 then
        return
    end

    -- 名单里有自己时别提醒自己；取不到就当空，不比较。
    local myGUID = UnitGUID('player')
    if issecretvalue and issecretvalue(myGUID) then
        myGUID = nil
    end

    for i = 1, count do
        local unit = prefix .. i
        if UnitExists(unit) then
            local guid = UnitGUID(unit)
            -- 受限环境（副本、战斗）里可能是secret，读不到就跳过。先判secret再判真假，对secret判真假本身就会报错。
            if not (issecretvalue and issecretvalue(guid)) and guid then
                local suffix = guid:match('^Player%-.-%-(%x+)$')
                local remark = suffix and wantedByGUID[suffix]
                if remark and guid ~= myGUID and not notified[guid] then
                    notified[guid] = true

                    local name = UnitName(unit)
                    if issecretvalue and issecretvalue(name) then
                        name = nil
                    end

                    local text = format('%s  %s', name or UNKNOWN or '?', remark)
                    -- 只在本机提醒：屏幕中间的红字加本地聊天框一行，不发给别人。
                    -- 12.1里RaidNotice_AddMessage只是兼容层补的，转调的就是RaidWarningUtil.AddMessage。
                    RaidWarningUtil.AddMessage('集合石提醒: ' .. text, ChatTypeInfo['RAID_WARNING'])
                    DEFAULT_CHAT_FRAME:AddMessage('|cffffd100集合石提醒:|r ' .. text)
                end
            end
        end
    end
end

-- 队伍变动经常一连触发好几次，合成一帧跑一次。
local pending = false
local watcher = CreateFrame('Frame')
watcher:SetScript('OnEvent', function()
    if pending then
        return
    end
    pending = true
    C_Timer.After(0, function()
        pending = false
        CheckGroupMembers()
    end)
end)
watcher:RegisterEvent('GROUP_ROSTER_UPDATE')

function MarkedPlayers:Refresh()
    CheckGroupMembers()
end
